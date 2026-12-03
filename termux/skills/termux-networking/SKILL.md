---
name: termux-networking
description: Use when networking Termux or proot containers on Android: OpenSSH server and client, port 8022, reverse tunnels and autossh, sshfs, tmux over SSH, socat and port forwarding, local HTTP services, mDNS, DNS and VPN caveats, Wi-Fi info via Termux:API, and why raw sockets, iptables and packet capture are restricted.
---

# Skill: termux-networking

Networking from Termux: sshd, tunnels, local services and the Android network
model.

## Android network model

Termux shares the device's network stack. There are no network namespaces and no
NFQUEUE/iptables control without root. This means:

- Services bind to the device's interfaces directly.
- Ports below 1024 require per-app capabilities; Termux cannot generally bind
  them.
- `ping` may work through a capability or may fail with permission errors.
- Packet capture (`tcpdump`) and raw sockets usually need root.
- VPN apps install a tun interface; Termux traffic follows Android routing.

## SSH server

```sh
pkg install openssh
passwd
sshd
```

- Default port is **8022**, not 22.
- The UNIX user name is the Termux user, shown by `whoami`.
- Host keys live under `$PREFIX/etc/ssh/`.
- `sshd` runs in the foreground by default; background it with `-D &` or use
  termux-services.

Connect:

```sh
ssh -p 8022 user@192.0.2.10
```

Keys:

```sh
mkdir -p ~/.ssh && chmod 700 ~/.ssh
ssh-keygen -t ed25519 -C "phone"
cat ~/.ssh/id_ed25519.pub >> ~/.ssh/authorized_keys
chmod 600 ~/.ssh/authorized_keys
```

Disable password auth in `$PREFIX/etc/ssh/sshd_config` for exposed use:

```
PasswordAuthentication no
PubkeyAuthentication yes
```

Restart `sshd` after changes.

## SSH client and tunnels

```sh
pkg install openssh

# Local forward: local 8080 -> remote server's 80.
ssh -L 8080:localhost:80 user@server

# Remote forward: server's 2222 -> phone's sshd.
ssh -R 2222:localhost:8022 user@server

# Dynamic SOCKS proxy.
ssh -D 1080 user@server
```

Keep the connection alive:

```sh
autossh -M 0 -N -o ExitOnForwardFailure=yes \
  -R 2222:localhost:8022 user@server
```

## tmux over SSH

Install tmux on both ends. Use a persistent session on the phone so the SSH
connection can drop:

```sh
tmux new -s work
tmux attach -t work
```

## Local services

Any service can bind to `127.0.0.1` or `0.0.0.0`:

```sh
python -m http.server 8080 --bind 0.0.0.0
```

Access from another device with `http://<device-ip>:8080` if Android permits the
LAN binding. Use Termux:API for the IP:

```sh
termux-wifi-connectioninfo | jq -r '.ip'
```

Do not expose unauthenticated services on untrusted networks.

## socat and port forwarding

`socat` handles simple relays:

```sh
pkg install socat
socat TCP-LISTEN:8080,fork,reuseaddr TCP:127.0.0.1:3000
```

For HTTP path routing, use a reverse proxy such as `caddy` or `nginx` (if
available) rather than socat.

## SSHFS

Mount a remote directory in Termux:

```sh
pkg install sshfs
mkdir -p ~/remote
sshfs user@server:/path ~/remote
fusermount -u ~/remote
```

sshfs needs FUSE support that Termux provides; some Android kernels restrict it.
If it fails, use `rsync` over SSH instead.

## DNS and VPN

- DNS follows Android settings; `$PREFIX/etc/resolv.conf` is managed and may be
  overwritten.
- A VPN app routes all traffic, including Termux, through its tun interface.
- Split tunnelling depends on the VPN app.
- `dig`/`nslookup` from Termux may use a different resolver than Android apps.

Check:

```sh
getprop | grep -i dns
cat $PREFIX/etc/resolv.conf
```

## mDNS and discovery

`avahi` and mDNS are not part of the default stack. For simple LAN discovery:

- Use explicit IP addresses.
- Use `nmap` (if installed) or `arp`-style scans via Termux:API/Android tools.
- With a PC on the same LAN, use `avahi-browse` from the PC.

## Wi-Fi and telephony info

```sh
termux-wifi-connectioninfo | jq
termux-wifi-scaninfo | jq
termux-telephony-cellinfo | jq
```

Scans may be rate-limited or require location permission on newer Android.

## Reverse proxying and public access

Never expose Termux SSH or services directly to the internet without:

- Key-only SSH.
- fail2ban-equivalent throttling (not natively available; use a tunnel).
- A tunnel to a hardened server, or a VPN.
- Authentication on every service.

Safer options: Tailscale/WireGuard-style VPN, Cloudflare Tunnel, or SSH reverse
tunnels to a server you control.

## Reference

See `references/ssh-and-tunnels.md` for sshd configuration, key management,
autossh, tunnel patterns, sshfs and troubleshooting.
