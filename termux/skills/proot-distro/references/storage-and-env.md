# Storage, users and environment

## Layout

```
$PREFIX/var/lib/proot-distro/
  containers/<name>/            # rootfs
  cache/                        # downloaded archives and layers
```

v4 used `$PREFIX/var/lib/proot-distro/installed-rootfs/`; v5 renames and migrates.
Do not modify a running container's rootfs from the host.

Inspect sizes:

```sh
du -sh "$PREFIX"/var/lib/proot-distro/containers/*
du -sh "$PREFIX"/var/lib/proot-distro/cache
```

## Environment inheritance

By default, proot-distro passes a controlled environment and mounts:

- `/dev`, `/proc`, `/sys` (limited)
- `$PREFIX` as `/usr`-adjacent helper paths where needed
- DNS and basic configuration

`--isolated` stops inheritance of the Termux environment. `--minimal` reduces
mounts and environment further. Use them to reproduce clean container behaviour.

Set variables explicitly:

```sh
proot-distro login desk --env DISPLAY=:0 --env PULSE_SERVER=127.0.0.1
```

## Shared home

`--shared-home` binds the Termux `$HOME` as the container home. Effects:

- The same files appear on both sides.
- Dotfiles collide (`.bashrc`, `.config`, `.ssh`).
- File ownership shows as the fake UID and may confuse tools.
- Cross-distro configs can break host tools.

Prefer `--bind` for specific project directories:

```sh
proot-distro login debian:12 --bind ~/projects:/projects
```

## Shared tmp and X11

- `--shared-tmp` binds `$TMPDIR` to the container's `/tmp`.
- `--shared-x11` exposes the X11 socket so `DISPLAY=:0` works with Termux:X11.
- Use both for graphical sessions.

Security: sharing tmp lets the container read host temp files and sockets.
Sharing X11 lets the container inject input into the session. Only do this with
containers you trust.

## Users and ownership

Create users inside the container:

```sh
proot-distro login ubuntu24
adduser user
usermod -aG sudo user
passwd user
exit
```

Then:

```sh
proot-distro login ubuntu24 --user user
```

Notes:

- UIDs are remapped by proot; host ownership is the Termux app UID.
- `sudo` may fail due to setuid restrictions; log in directly as the target user
  or run `--user root` for administrative tasks.
- Files created via bind mounts get the fake UID and may appear owned oddly on
  the host. Keep shared directories group/world readable where appropriate.

## Port redirection

`--redirect-ports` forwards ports so container services can be reached from the
host. Exact behaviour depends on the build and network mode. For most uses:

- Run the service on a loopback address inside the container.
- Access it from Termux via `127.0.0.1` if the redirect is active.
- Or bind to `0.0.0.0` and use the device's LAN address if Android permits.

There is no real network namespace, so a service binding to `0.0.0.0` inside the
container may already be reachable on the host network. Test with `ss -ltn` and
`curl`.

## Services inside a container

proot has no init. Options:

1. Run the daemon in the foreground and let it be the container process.
2. Use the distribution's lightweight supervisor (OpenRC in Alpine, s6, runit).
3. Start services manually after login.
4. Supervise a wrapper from Termux's runit.

systemd does not work reliably. Do not enable it.

## Running detached

```sh
proot-distro login debian:12 --detach -- <daemon>
```

Detached processes still die if Android kills the Termux app. Combine with a wake
lock and battery exemption.

## Backup strategy

| Data | Method |
|---|---|
| Container rootfs | `proot-distro backup <name> -o file` |
| Bind-mounted projects | Back up the host directory |
| Termux prefix | `termux-backup` |
| Termux home | `tar -C ~ -cJf` |

Restore in the same order: prefix, home, then containers.

## Performance notes

- `ptrace` adds overhead on syscall-heavy work.
- File I/O through the proot path is slower than native.
- Keep the rootfs on app-private storage, not shared storage.
- Avoid huge dependency trees; prefer prebuilt packages.

## Cleaning up

```sh
proot-distro remove <name>
proot-distro clear-cache
du -sh "$PREFIX"/var/lib/proot-distro/*
```

Removing a container does not remove bind-mounted host data.
