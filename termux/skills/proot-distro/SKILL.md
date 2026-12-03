---
name: proot-distro
description: Use when running a Linux distribution inside Termux without root: installing, logging into, running commands in, backing up, restoring and removing proot-distro containers; the v5 CLI (search, run, build, push, ps, kill, copy, sync, backup, restore, reset, rename, remove); images, aliases vs OCI refs, shared home/tmp/X11, users, binds, detach and port redirection; and proot limitations.
---

# Skill: proot-distro

proot-distro runs a Linux rootfs inside Termux using `proot`. It provides a
distribution userland without root, namespaces or a VM.

Baseline: proot-distro **v5.11.0** (December 2026). v5 is a Python rewrite with
the `v4` layout still readable. Expect ~80% compatibility with v4 workflows.

## What proot is

`proot` intercepts filesystem and UID syscalls with `ptrace`. It fakes `chroot`
and UID 0 by rewriting paths and credentials. It does **not** create namespaces
or isolate the kernel. Processes inside a container are still Android processes
under the Termux app UID.

Consequences:

- Root inside the container is fake. `apt` works because it writes to the fake
  root, but `mount`, kernel modules and privileged syscalls fail.
- No `systemd`; use the distribution's userspace or a light supervisor.
- No cgroups, no network namespaces, no `iptables` control of the host.
- Performance overhead from `ptrace` on syscall-heavy workloads.

## Install a container

```sh
pkg install proot-distro

proot-distro search ubuntu
proot-distro install ubuntu:24.04 --name ubuntu24
```

`--name` sets the local name. Without it, the name derives from the image
reference.

v5 image references:

- Official distro images: `ubuntu:24.04`, `debian:12`, `alpine:3.21`,
  `fedora:44`, `opensuse/leap:15`.
- `archlinux/archlinux` and `termux/termux-docker`.
- ARM variants such as `danhunsaker/archlinuxarm:20260517`.

Pin a tag or digest for reproducibility. `latest` changes.

## Enter and run

```sh
# Interactive login as root inside the container.
proot-distro login ubuntu24

# Login as a specific user.
proot-distro login ubuntu24 --user user

# Run one command.
proot-distro run ubuntu24 -- apt update

# Run with a command through login() semantics in some versions.
proot-distro login ubuntu24 -- bash -lc 'uname -a'
```

The `--` separates proot-distro flags from the command.

## Common login flags

| Flag | Effect |
|---|---|
| `--user <name>` | Log in as a container user. |
| `--shared-home` | Bind the Termux `$HOME` into the container. |
| `--shared-tmp` | Share `$TMPDIR` with the container. |
| `--shared-x11` | Share the X11 socket (use with `termux-x11`). |
| `--bind <src>:<dst>` | Bind a host path into the container. |
| `--work-dir <path>` | Set the working directory. |
| `--env <K=V>` | Set an environment variable. |
| `--detach` | Start in the background (where supported). |
| `--isolated` | Do not inherit the Termux environment. |
| `--minimal` | Minimal environment and mounts. |
| `--redirect-ports` | Forward container ports to the host network. |
| `--architecture <arch>` | Target architecture. |
| `--emulator <name>` | Use a CPU emulator for cross-architecture. |
| `--get-proot-cmd` | Print the underlying proot command. |

## v5 command set

| Command | Purpose |
|---|---|
| `search [query]` | Search images. |
| `install <image>` | Install an image. |
| `login <name>` | Interactive shell. |
| `run <name> -- <cmd>` | Execute a command. |
| `build -t tag .` | Build an image from a Dockerfile. |
| `push` | Push an image to a registry. |
| `ps` | List running containers/processes. |
| `kill <name>` | Kill a container's processes. |
| `copy` | Copy files between host and container. |
| `sync` | Synchronise files. |
| `backup <name> -o file` | Export a container. |
| `restore <name> -i file` | Import a container. |
| `reset <name>` | Reset a container to a clean state. |
| `rename <old> <new>` | Rename a container. |
| `remove <name>` | Delete a container. |
| `clear-cache` | Remove cached downloads. |

`proot-distro list` (or `ps`) shows installed containers.

## Storage layout

v5 runtime data lives under:

```
$PREFIX/var/lib/proot-distro/
  containers/           # container rootfs (v5)
  cache/                # downloaded images
```

Legacy v4 `installed-rootfs/` is auto-migrated on upgrade. Do not edit the
rootfs from the host while the container runs.

Environment variables:

| Variable | Purpose |
|---|---|
| `PD_DOCKER_AUTH` | Registry auth for private images. |
| `PD_PROOT_BIN` | Override the proot binary. |
| `PD_IMAGE` | Default image for some operations. |
| `PD_IMAGE_ID` | Image identifier override. |

## Users

Inside the container:

```sh
proot-distro login ubuntu24
adduser user
usermod -aG sudo user
passwd user
exit
proot-distro login ubuntu24 --user user
```

`sudo` inside proot is unreliable because it needs setuid. Prefer logging in as
the target user directly, or configure `sudo` knowing it may need `--user root`
workarounds.

## Home and file sharing

By default the container has its own `/root` and `/home`. Options:

- `--shared-home` mounts the Termux home into the container, mixing Android and
  Linux config.
- `--bind ~/projects:/projects` mounts a specific directory.
- `proot-distro copy` moves files explicitly.

Avoid `--shared-home` for distro work; it can overwrite Termux dotfiles and
pollute the container.

## Backups

```sh
proot-distro backup ubuntu24 -o ~/ubuntu24.tar.xz
proot-distro restore ubuntu24 -i ~/ubuntu24.tar.xz
```

`backup` produces a compressed archive of the container. `restore` expects a
matching archive and can overwrite the named container. Test restores.

For incremental data, back up bind-mounted project directories separately.

## Removing

```sh
proot-distro remove ubuntu24
proot-distro clear-cache
```

`remove` deletes the rootfs. It does not touch bind-mounted host directories.

## Limitations to design around

1. No systemd. Use sysvinit-style service scripts, s6, OpenRC in Alpine, or run
   daemons manually.
2. No real root. Privileged operations fail.
3. No namespaces or isolation. A container can read and modify anything the
   Termux UID can.
4. No kernel modules or `/dev` control.
5. `ptrace` overhead.
6. Some syscalls return `ENOSYS`; applications may need patches or runtime flags.
7. Nested proot and nested containers are unsupported.
8. Android may kill the whole container under memory pressure.

## References

- `references/cli-reference.md`: command and flag detail, environment variables,
  migration from v4.
- `references/storage-and-env.md`: layout, bind mounts, users, shared home/tmp,
  port redirection and lifecycle.
- `references/limitations.md`: syscall, service, networking and performance limits
  with workarounds.
