# Dockerfile builds under proot

## Supported subset

proot-distro implements a Dockerfile builder that runs instructions under proot.
It is intentionally small.

Supported (typical):

- `FROM`
- `RUN`
- `COPY`
- `ADD` (local files)
- `WORKDIR`
- `ENV`
- `ARG`
- `EXPOSE`
- `CMD`
- `ENTRYPOINT`
- `LABEL`
- `USER` (with limitations)

Unsupported or unreliable:

- `RUN --mount=...`
- `COPY --link`
- `RUN --network=...`
- Heredocs (`<<EOF`) in some versions
- Advanced multi-stage patterns
- `HEALTHCHECK` (metadata only)
- `SHELL` changes
- BuildKit frontend instructions

## Example: Python service

```dockerfile
FROM debian:12

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      python3 python3-pip ca-certificates \
 && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY requirements.txt .
RUN pip3 install --no-cache-dir -r requirements.txt
COPY . .

EXPOSE 8000
CMD ["python3", "-m", "http.server", "8000"]
```

Build and run:

```sh
proot-distro build -t pyapp:1.0 --install-as pyapp .
proot-distro run pyapp
```

## Example: Alpine web server

```dockerfile
FROM alpine:3.21
RUN apk add --no-cache nginx
COPY nginx.conf /etc/nginx/nginx.conf
CMD ["nginx", "-g", "daemon off;"]
```

## Build context

`proot-distro build -t tag .` uses the current directory as context. `COPY`
paths are relative to it. Do not include large irrelevant trees; there is no
`.dockerignore` guarantee.

## Layer and cache behaviour

- Reorder instructions so expensive steps change least often.
- Combine package install and cache cleanup in one `RUN`.
- Pin base images.
- Clean caches to keep layers small.

## Privileged steps

These fail under proot:

- `mount`, `umount`
- `mknod`
- kernel module operations
- `systemctl enable` (no systemd)
- changing sysctl
- `iptables`

Design images that do not need them. For services, run in the foreground.

## Multi-stage limitations

Multi-stage may work for simple cases but is unreliable with BuildKit features.
If you need robust multi-stage builds, build the image on a PC with Docker and
transfer the resulting rootfs, or build a single-stage image.

## Reproducibility checklist

- Pinned `FROM` tag or digest.
- `--no-install-recommends` (Debian/Ubuntu).
- Deterministic package versions where possible.
- Clean caches in the same layer.
- No secrets in `ENV` or `RUN`.
- Stable `WORKDIR` and `CMD`.
- Test `proot-distro run` after build.

## Debugging a build

```sh
proot-distro build -t debug:latest --install-as debug . 
proot-distro login debug
```

Run the failing instruction manually inside the container to see the real error.
Use `--` to pass a shell:

```sh
proot-distro login debug -- bash -lc 'apt-get update'
```

If `RUN` exits non-zero, the builder reports the command; reproduce it in a
container.

## Pushing images

```sh
export PD_DOCKER_AUTH='...'
proot-distro push app:1.0
```

Pushing uses the registry configured by the image reference. Authenticate first;
do not embed credentials in the image.
