# Servers, cross-arch and distribution

## Running a server

proot has no init. A server container must run the service in the foreground.

```sh
proot-distro login webserver -- nginx -g 'daemon off;'
```

Or via `run`:

```sh
proot-distro run webserver -- nginx -g 'daemon off;'
```

Supervision options:

1. Termux runit wrapping the `proot-distro login` command.
2. The container's own supervisor (OpenRC in Alpine, s6).
3. `--detach` plus an Android wake lock.

Do not install systemd.

### Example: runit wrapping a container

`$PREFIX/var/service/web/run`:

```sh
#!/data/data/com.termux/files/usr/bin/sh
exec 2>&1
exec /data/data/com.termux/files/usr/bin/proot-distro run webserver -- \
  nginx -g 'daemon off;'
```

This keeps the container service alive as long as runit and the Termux app live.

## Ports

Because there is no network namespace:

- Inside-container binds on `0.0.0.0` may be reachable on the host network.
- Use `--redirect-ports` when the implementation requires it.
- Check from Termux: `curl http://127.0.0.1:<port>`.
- Check from LAN: `curl http://<device-ip>:<port>`.

Do not expose services to untrusted networks without authentication.

## Cross-architecture

Determine the host:

```sh
uname -m
getprop ro.product.cpu.abi
```

Install for another architecture:

```sh
proot-distro install debian:12 --name arm64 --architecture aarch64
proot-distro login arm64 --architecture aarch64 --emulator qemu-aarch64
```

Requirements:

- A QEMU user-mode binary for the target architecture, available to Termux.
- The image must have an entry point compatible with emulation.
- Expect significant slowdown and higher battery use.

Use native architecture whenever possible.

## Distribution and registries

- `PD_DOCKER_AUTH` carries registry credentials.
- `proot-distro push <image>` publishes.
- Private registries are referenced by full image name.
- Treat built images as deployable artifacts and version them.

## Image size and performance trade-offs

| Base | Size | Startup | Package availability |
|---|---|---|---|
| Alpine | Smallest | Fast | musl-compatible only |
| Debian slim | Small-medium | Medium | Broad |
| Ubuntu | Medium-large | Medium | Very broad |
| Fedora | Large | Slower | Broad, newer |
| Arch | Medium | Medium | Rolling, simple packages |
| openSUSE | Large | Slower | Broad |

Smaller images start faster and use less storage, but may force source builds.

## Minimal server recipe

```dockerfile
FROM alpine:3.21
RUN apk add --no-cache python3 py3-pip
RUN pip3 install --no-cache-dir --break-system-packages flask
COPY app.py /app/app.py
WORKDIR /app
EXPOSE 5000
CMD ["python3", "app.py"]
```

Run with a wake lock and, optionally, runit.

## Persisting data

- Keep application data in a bind-mounted host directory, not only in the
  container.
- Back up the container for reproducibility, and the data directory for state.
- Do not store databases only inside a rootfs you might reset.

## Security

proot is not a security boundary. Server containers:

- Run as the Termux UID on the host.
- Can read bound paths and shared tmp.
- Should not hold secrets in image layers.
- Should bind to loopback unless LAN access is intended.

## Failure modes

| Symptom | Cause | Fix |
|---|---|---|
| Service exits immediately | Daemonised or error | Run in foreground, read output. |
| Port unreachable | Bound inside container only | Bind `0.0.0.0`, check redirect. |
| Cross-arch `exec format error` | Missing emulator | Pass `--architecture`/`--emulator`. |
| Build fails on `RUN --mount` | Unsupported | Rewrite Dockerfile. |
| Push denied | Auth missing | Set `PD_DOCKER_AUTH`. |
| Service dies periodically | Android killed app | Wake lock, battery exemption. |
