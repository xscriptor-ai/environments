---
name: termux-services
description: Use when running long-lived processes or daemons in Termux under runit via termux-services: installing and enabling services, sv commands, creating custom service directories (run and log/run), logs under $PREFIX/var/log/sv, starting services at boot, and why systemd/OpenRC are unavailable.
---

# Skill: termux-services

Termux has no init system. `termux-services` provides runit for supervision of
daemons such as `sshd`, `crond` and custom processes.

## Install and activate

```sh
pkg install termux-services
```

Restart the Termux session (or the app) so `service-daemon` starts. Without a
restart, `sv` commands fail or report an unconfigured supervisor.

```sh
sv-enable sshd
sv status sshd
```

## Control commands

| Command | Purpose |
|---|---|
| `sv-enable <service>` | Remove the `down` marker and start the service, so it autostarts. |
| `sv-disable <service>` | Mark the service `down` and stop it. |
| `sv up <service>` | Start. |
| `sv down <service>` | Stop. |
| `sv restart <service>` | Restart. |
| `sv status <service>` | Show state and uptime. |
| `sv once <service>` | Run once without restart supervision. |

`sv-enable` does not create a service directory. The package supplies it under
`$PREFIX/var/service/`; `sv-enable` removes the `down` file and runs `sv up`.
Custom services are directories you create yourself, and they autostart when
`runsvdir` scans them unless a `down` file is present.

## Service directory contract

A runit service is a directory containing:

```
$PREFIX/var/service/myservice/
  run            # required, executable
  finish         # optional, runs after the process exits
  log/
    run          # optional, log collector
  down           # optional marker: do not start automatically
```

`run` must `exec` the process in the foreground. runit supervises the PID and
restarts it when it exits. Do not daemonise inside `run`.

Example `run`:

```sh
#!/data/data/com.termux/files/usr/bin/sh
exec 2>&1
exec /data/data/com.termux/files/usr/bin/sshd -D
```

Example `log/run` (uses the `svlogger` helper that ships with termux-services):

```sh
#!/data/data/com.termux/files/usr/bin/sh
export LOGDIR=/data/data/com.termux/files/usr/var/log
exec /data/data/com.termux/files/usr/share/termux-services/svlogger
```

`svlogger` derives the service name from the path and logs to
`$PREFIX/var/log/sv/<service>/`.

Make both executable:

```sh
chmod 700 "$PREFIX/var/service/myservice/run"
chmod 700 "$PREFIX/var/service/myservice/log/run"
```

## Logs

- Service logs live under `$PREFIX/var/log/sv/<service>/current`.
- `tail -f` the `current` file for live output.
- Rotated logs are timestamped files in the same directory.
- `svlogd` handles rotation; configure size and count in `log/run` if needed.
- Services without `log/run` send output to the Termux notification or nowhere,
  depending on how they were started.

## Starting services at boot

`termux-services` ships `$PREFIX/etc/profile.d/start-services.sh`. Termux:Boot
does not start services automatically. Add a boot script:

```sh
mkdir -p ~/.termux/boot
cat > ~/.termux/boot/10-services <<'EOF'
#!/data/data/com.termux/files/usr/bin/sh
termux-wake-lock
source /data/data/com.termux/files/usr/etc/profile.d/start-services.sh
EOF
chmod 700 ~/.termux/boot/10-services
```

Services with a `down` file stay stopped; use this to keep a service disabled
without removing its definition.

## Examples

### SSH server

```sh
pkg install openssh
passwd
sv-enable sshd
sv status sshd
```

### Cron

```sh
pkg install cronie termux-services
sv-enable crond
crontab -e
```

### Custom HTTP server

```sh
mkdir -p "$PREFIX/var/service/hello/log"
cat > "$PREFIX/var/service/hello/run" <<'EOF'
#!/data/data/com.termux/files/usr/bin/sh
exec 2>&1
exec /data/data/com.termux/files/usr/bin/python -m http.server 8080 --directory /data/data/com.termux/files/home/public
EOF
cat > "$PREFIX/var/service/hello/log/run" <<'EOF'
#!/data/data/com.termux/files/usr/bin/sh
export LOGDIR=/data/data/com.termux/files/usr/var/log
exec /data/data/com.termux/files/usr/share/termux-services/svlogger
EOF
chmod 700 "$PREFIX/var/service/hello/run" "$PREFIX/var/service/hello/log/run"
sv up hello
```

The service autostarts on the next `service-daemon` start because there is no
`down` file. Use `sv-disable hello` to mark it down.

## Why not systemd

systemd requires PID 1 on a Linux system, cgroups, namespaces and a writable
`/run` and `/etc`. Android is not a systemd distribution, and Termux runs as an
unprivileged app. Inside a proot container systemd can start partially, but
proot cannot provide real cgroups or kernel isolation, so it is unsupported and
fragile. Use runit in Termux and, if a container needs init-like behaviour, the
container's own supervisor (s6, OpenRC in Alpine, or plain runit) rather than
systemd.

## Supervision pitfalls

- If `run` backgrounds the process with `&`, runit sees the shell exit and
  restart-loops. Always `exec`.
- If `run` exits immediately, `sv status` shows a rapid restart loop. Read the
  log to find the error.
- A service that needs Termux environment variables must set them in `run`; the
  boot environment is minimal.
- Services stop when the Android process is killed. Wake lock and battery
  settings reduce, but do not eliminate, this.
- Do not put service directories on shared storage; runit requires exec.
