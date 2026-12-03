---
name: proot-distro-images
description: Use when choosing, building or running proot-distro images: supported distro references and tags, Dockerfile builds with proot-distro build, private registries and push, cross-architecture images and emulators, server images, minimal images, and image size/performance trade-offs. Complements proot-distro.
---

# Skill: proot-distro-images

Image selection, construction and distribution for proot-distro v5.

## Supported image families

| Family | Reference pattern | Notes |
|---|---|---|
| Ubuntu | `ubuntu:24.04`, `ubuntu:22.04` | Large; broad package availability. |
| Debian | `debian:12`, `debian:11` | Stable; good default. |
| Alpine | `alpine:3.21` | Tiny; musl; OpenRC; fast. |
| Fedora | `fedora:44` | Newer packages; larger. |
| Arch Linux | `archlinux/archlinux` | Rolling; pacman. |
| openSUSE | `opensuse/leap:15` | zypper; larger. |
| Termux Docker | `termux/termux-docker` | Termux-like userland in a container. |
| Arch Linux ARM | `danhunsaker/archlinuxarm:...` | ARM-specific builds. |

Always check `proot-distro search <term>` for the current catalog; tags change.

## Choosing an image

| Priority | Choose |
|---|---|
| Smallest footprint | Alpine |
| Broadest software compatibility | Debian or Ubuntu |
| Newest packages | Arch or Fedora |
| Rolling with simple packages | Arch |
| Enterprise-style | openSUSE Leap |
| Reproduce Termux behaviour | `termux/termux-docker` |
| ARM device with arch constraints | native arch image or `archlinuxarm` |

Musl (Alpine) vs glibc (Debian, Ubuntu, Fedora): some prebuilt binaries assume
glibc. Alpine is fast and small but needs musl-compatible packages.

## Install and pin

```sh
proot-distro search debian
proot-distro install debian:12 --name deb12
```

Pin tags or digests. Avoid `latest` in anything you need to reproduce.

## Building from a Dockerfile

```sh
mkdir -p ~/images/app && cd ~/images/app
cat > Dockerfile <<'EOF'
FROM debian:12
RUN apt-get update && apt-get install -y --no-install-recommends \
    python3 python3-pip ca-certificates && rm -rf /var/lib/apt/lists/*
COPY . /app
WORKDIR /app
CMD ["python3", "main.py"]
EOF
proot-distro build -t app:1.0 --install-as app .
```

Rules:

- `RUN` runs under proot, so privileged steps fail.
- BuildKit features (`RUN --mount`, `COPY --link`, `RUN --network`) are not
  supported.
- Multi-stage builds are limited; keep Dockerfiles simple.
- Do not use `--privileged`, `--cap-add`, or system-service steps.
- Keep the image reproducible: pin base tags, pass `--no-install-recommends`,
  clean caches in the same layer.

Useful patterns:

- Install `ca-certificates` early for HTTPS.
- Use `apt-get update && apt-get install -y ... && rm -rf /var/lib/apt/lists/*`
  in one `RUN`.
- Copy application files late to maximise cache reuse.
- Use `CMD`/`ENTRYPOINT` for `proot-distro run`.

## Cross-architecture

```sh
proot-distro install almalinux:9 --architecture aarch64
proot-distro login <name> --architecture aarch64 --emulator qemu-aarch64
```

Notes:

- Native architecture is always faster.
- Emulation needs the matching QEMU user binary compiled for Termux.
- Not every image has an emulator-friendly set of syscalls.
- Use emulation for tooling checks, not for long-running services.

## Private registries

```sh
export PD_DOCKER_AUTH='{"registry.example.com":{"auth":"<base64>"}}'
proot-distro search registry.example.com/team/app
proot-distro install registry.example.com/team/app:1.0
```

`PD_DOCKER_AUTH` follows Docker config auth format. Do not store it in shell
history; put it in a protected env file.

Push:

```sh
proot-distro push app:1.0
```

## Server images

A "server" container runs a foreground process:

```dockerfile
FROM alpine:3.21
RUN apk add --no-cache nginx
COPY nginx.conf /etc/nginx/nginx.conf
EXPOSE 8080
CMD ["nginx", "-g", "daemon off;"]
```

Run:

```sh
proot-distro run webserver -- nginx -g 'daemon off;'
```

Keep the process in the foreground so output and lifecycle are visible. There is
no init; if the process forks into the background, supervision is lost.

## Minimal images

- Alpine is the smallest practical base.
- Use `--no-install-recommends` on Debian/Ubuntu.
- Remove package caches in the same layer.
- Do not install build tools in the runtime image; build elsewhere.
- Static binaries reduce dependencies.
- Check size with `du -sh "$PREFIX"/var/lib/proot-distro/containers/<name>`.

## Image lifecycle

```sh
proot-distro backup app -o ~/app-image.tar.xz
proot-distro restore app-copy -i ~/app-image.tar.xz
proot-distro remove app
proot-distro clear-cache
```

Images are also containers; backup/restore works on them.

## Anti-patterns

| Anti-pattern | Problem | Alternative |
|---|---|---|
| `FROM ubuntu:latest` | Non-reproducible | Pin a tag/digest |
| Installing systemd | Does not work | Foreground process or light supervisor |
| `RUN apt upgrade` | Slow, non-deterministic | Start from a pinned base |
| Building huge toolchains in image | Slow, large | Build outside, copy artifacts |
| Storing secrets in layers | Leaks | Pass at runtime via env or mounts |
| Relying on nested Docker | Unsupported | Build on a PC |
| Expecting isolation | None | Treat as trusted code |
