# SSH, tunnels and remote access

## sshd configuration

Defaults:

- Port: 8022
- Config: `$PREFIX/etc/ssh/sshd_config`
- Host keys: `$PREFIX/etc/ssh/ssh_host_*`
- User: the Termux app's UNIX user name (`whoami`)

Start:

```sh
sshd                 # foreground
sshd -D &            # background
sv-enable sshd       # runit
```

Common `sshd_config` hardening:

```
Port 8022
PasswordAuthentication no
PubkeyAuthentication yes
PermitRootLogin no
AllowUsers <your-user>
```

`PermitRootLogin` is mostly irrelevant without root, but keep it off.

Restart after edits. Verify:

```sh
ss -ltn | grep 8022
```

## Client keys

Generate on the client or the phone:

```sh
ssh-keygen -t ed25519 -a 100 -C "termux"
```

Copy the public key to the target:

```sh
ssh-copy-id -p 8022 user@phone
```

or append to `~/.ssh/authorized_keys` and set `chmod 700 ~/.ssh`,
`chmod 600 ~/.ssh/authorized_keys`.

## Known-hosts churn

Phones change IPs and host keys after reinstall. If you see a host key warning:

```sh
ssh-keygen -R '[192.0.2.10]:8022'
```

Reinstall changes the host key; verify the fingerprint out of band before
trusting a new one.

## Tunnel patterns

### Local forward

```sh
ssh -L 8080:localhost:80 user@server
```

Browser on the phone hits `localhost:8080`, traffic goes through `server` to its
`localhost:80`.

### Remote forward

```sh
ssh -R 2222:localhost:8022 user@server
```

Connections to `server:2222` reach the phone's sshd. On the server:
`ssh -p 2222 localhost`.

### Dynamic SOCKS

```sh
ssh -D 1080 user@server
```

Configure apps to use a SOCKS5 proxy at `127.0.0.1:1080`.

## autossh

```sh
pkg install autossh

autossh -M 0 -N \
  -o ServerAliveInterval=30 \
  -o ServerAliveCountMax=3 \
  -o ExitOnForwardFailure=yes \
  -R 2222:localhost:8022 user@server
```

`-M 0` disables the legacy monitoring port and relies on keepalives. Run it under
runit or `nohup` with a wake lock.

## Persistent sessions

Use tmux on the phone:

```sh
pkg install tmux
tmux new -s main
```

Detach with `Ctrl-b d`, reattach with `tmux attach -t main`. This survives SSH
disconnects but not Android killing the Termux process.

## sshfs

```sh
pkg install sshfs
mkdir -p ~/mnt/server
sshfs -p 22 user@server:/srv/data ~/mnt/server
```

Unmount:

```sh
fusermount -u ~/mnt/server
```

If FUSE is blocked, fall back to `rsync -av` or `scp`.

## SCP and rsync

```sh
scp -P 8022 file user@phone:~/
rsync -avz -e 'ssh -p 8022' ~/dir user@phone:~/dir
```

rsync over SSH is more reliable than sshfs for bulk transfers.

## SSH into a proot container

The container has no sshd by default and no separate network identity. Options:

1. Run sshd inside the container and expose its port; it shares the host network.
2. SSH to Termux and use `proot-distro login`.
3. Use `--redirect-ports` if required by your build.

The simplest is to SSH to Termux and then enter the container.

## Troubleshooting

| Symptom | Check |
|---|---|
| Connection refused | Is `sshd` running? Correct port 8022? |
| Permission denied (publickey) | `authorized_keys` perms, `AllowUsers`, key type. |
| Host key changed | Reinstall or IP reuse; verify fingerprint. |
| Tunnel closes | `ExitOnForwardFailure`, server `AllowTcpForwarding`. |
| Remote port in use | Pick another port; check server config. |
| Drops when screen off | Wake lock, battery exemption, keepalives. |
| Slow transfers | Wi-Fi vs mobile data, encryption, CPU. |

## Security checklist

- Keys only; disable password auth.
- Non-default port reduces noise but is not security.
- Do not expose 8022 directly to the internet.
- Prefer a VPN or a tunnel to a hardened host.
- Rotate keys when a device is lost.
- `authorized_keys` should contain only keys you recognise.
