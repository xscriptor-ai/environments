# proot-distro CLI reference (v5)

## Version check

```sh
proot-distro --version
proot-distro --help
proot-distro <command> --help
```

v5 is a Python application. v5.0.0 was a major rewrite; v5.11.0 is the current
baseline. v4 commands are partially supported; the biggest change is image
naming and the new Dockerfile/image workflow.

## Image references

v5 uses OCI/Docker-style references instead of v4 aliases:

```
ubuntu:24.04
debian:12
alpine:3.21
fedora:44
archlinux/archlinux
termux/termux-docker
opensuse/leap:15
danhunsaker/archlinuxarm:20260517
```

`proot-distro search <query>` queries the supported image catalog.

Pinning:

- Tag: `debian:12`
- Digest: `debian@sha256:<digest>` (where supported)
- Local name: `--name mydebian`

Prefer explicit tags. `latest` moves.

## Lifecycle

### Install

```sh
proot-distro install <image> [--name <name>]
```

Downloads layers or a rootfs, unpacks into `containers/<name>`, and runs the
distribution's post-install steps.

### Login

```sh
proot-distro login <name> [flags] [-- <command>]
```

Without a command, starts the login shell. With `--`, runs the command.

### Run

```sh
proot-distro run <name> -- <command> [args...]
```

Non-interactive execution. Useful in scripts and cron.

### List

```sh
proot-distro list
```

Shows installed containers and sizes. `ps` shows running processes.

### Remove

```sh
proot-distro remove <name>
```

Deletes the rootfs. Cannot be undone except from a backup.

### Rename

```sh
proot-distro rename old new
```

### Reset

```sh
proot-distro reset <name>
```

Returns the container to its post-install state, discarding changes.

## Backup and restore

```sh
proot-distro backup <name> -o <file>
proot-distro restore <name> -i <file>
```

- `backup` supports compression based on the output extension.
- `restore` creates or replaces the named container.
- Backups contain the rootfs, not bind-mounted host paths.

## Copy and sync

```sh
proot-distro copy <name> <src> <dst>
proot-distro copy <name> --reverse <src> <dst>
proot-distro sync <name> <src> <dst>
```

Exact argument order follows `proot-distro copy --help`. `--reverse` copies from
container to host. `sync` mirrors a directory.

## Build and push

```sh
proot-distro build -t myimage:1.0 --install-as myimage .
proot-distro push myimage:1.0
```

`build` reads a Dockerfile from the given context. `--install-as` also installs
the built image as a container. `push` sends an image to a registry configured
with `PD_DOCKER_AUTH`.

BuildKit-specific Dockerfile features are not supported: `RUN --mount`,
`COPY --link`, `RUN --network`, heredocs may fail, and multi-stage builds are
limited. `RUN` executes under proot, so privileged steps fail.

## Login flags

| Flag | Effect |
|---|---|
| `--user <name>` | Log in as a user. |
| `--shared-home` | Bind Termux `$HOME` to the container home. |
| `--shared-tmp` | Share `$TMPDIR`. |
| `--shared-x11` | Share the X11 socket. |
| `--bind src:dst` | Extra bind mount; repeatable. |
| `--work-dir <dir>` | Working directory. |
| `--env K=V` | Environment variable; repeatable. |
| `--detach` | Background execution where supported. |
| `--isolated` | Do not inherit host environment. |
| `--minimal` | Minimal mounts and environment. |
| `--redirect-ports` | Forward ports. |
| `--architecture <arch>` | Target arch. |
| `--emulator <name>` | Emulator for cross-arch. |
| `--get-proot-cmd` | Print the generated proot command. |

## Environment variables

| Variable | Purpose |
|---|---|
| `PD_DOCKER_AUTH` | Registry credentials for private images. |
| `PD_PROOT_BIN` | Path to a custom proot binary. |
| `PD_IMAGE` | Default image reference. |
| `PD_IMAGE_ID` | Image identifier override. |

Set them in the calling environment; do not bake secrets into images.

## v4 to v5 migration

Changed:

- Distro aliases were replaced by OCI references.
- Plugin system was removed.
- New commands: `search`, `run`, `build`, `push`, `ps`, `kill`, `copy`, `sync`,
  `backup`, `restore`, `reset`, `rename`, `remove`, `clear-cache`.
- Runtime data moved to `$PREFIX/var/lib/proot-distro/`.
- Legacy `installed-rootfs/` is migrated automatically.

Still familiar:

- `install`, `login`, `list`, `remove`, `backup`, `restore`.
- Most `login` flags.
- Rootfs contents and the proot execution model.

Migrating a v4 container: install v5, let it migrate, then verify with
`proot-distro list` and a login. Back up v4 rootfs directories before upgrading
if they matter.

## Exit codes and errors

| Error | Cause |
|---|---|
| `unknown image` | Reference not in the catalog; check `search`. |
| `container already exists` | Use another `--name` or `remove` first. |
| `container not found` | Wrong name; see `list`. |
| `failed to download` | Network, DNS, registry auth or disk space. |
| `proot: Permission denied` | Host path not readable, or SELinux. |
| `exec format error` | Wrong architecture; use `--architecture`/emulator. |
| `No space left on device` | Rootfs and cache exceed free storage. |
