# Service authoring and runit details

## runit model

runit is a small supervisor:

- `runsv` supervises one service directory.
- `runsvdir` scans a directory of service directories and starts a `runsv` for
  each.
- A service process is expected to run in the foreground; runit restarts it when
  it exits.
- Control is through the `sv` command, which signals the supervisor.

`termux-services` starts `service-daemon`, which runs `runsvdir` against
`$PREFIX/var/service`.

## Directory contents

| Entry | Required | Meaning |
|---|---|---|
| `run` | Yes | Executable script that starts the service. |
| `finish` | No | Executable script run after the service exits; receives exit code and signal as `$1` and `$2`. |
| `log/run` | No | Log service; normally `exec svlogd`. |
| `down` | No | Marker file; service is not started automatically until `sv up`. |
| `check` | No | Health-check script (rarely used). |

## Writing `run`

Rules:

1. Use an absolute Termux shebang.
2. `exec` the daemon.
3. Keep the process in the foreground (`-D`, `--no-daemon`, `-F` as required).
4. Set environment explicitly if it is needed.
5. Redirect stderr to stdout so logs capture both streams.

Template:

```sh
#!/data/data/com.termux/files/usr/bin/sh
exec 2>&1
export HOME=/data/data/com.termux/files/home
export PATH=/data/data/com.termux/files/usr/bin
cd /data/data/com.termux/files/home
exec /data/data/com.termux/files/usr/bin/mydaemon --foreground
```

## Logging with svlogd

`svlogd` reads stdin and writes a `current` file, rotating based on size.
termux-services ships `svlogger` at
`$PREFIX/share/termux-services/svlogger`, which derives the service name from
the path and calls `svlogd -tt`. Minimal `log/run`:

```sh
#!/data/data/com.termux/files/usr/bin/sh
export LOGDIR=/data/data/com.termux/files/usr/var/log
exec /data/data/com.termux/files/usr/share/termux-services/svlogger
```

This logs to `$LOGDIR/sv/<service>/`, where `$LOGDIR` defaults to
`$PREFIX/var/log`. Note that `svlogger` uses `$LOGDIR`, so a boot script or
shell that starts services should have it set; `start-services.sh` exports both
`$SVDIR` and `$LOGDIR`.

`-tt` adds timestamps in TAI64N format (human-readable after conversion with
`tai64nlocal`).

Rotation can be tuned with a `config` file in the log directory:

```
s1000000
n10
```

`svlogd` configuration lines include size (`s`), number of rotated files (`n`),
and timestamp options. Keep total log size bounded on a phone.

## Controlling services

```sh
sv status <svc>
sv up <svc>
sv down <svc>
sv restart <svc>
sv reload <svc>        # sends SIGHUP
sv once <svc>
sv term <svc>          # SIGTERM
sv kill <svc>          # SIGKILL
```

`sv-enable` links the packaged service and starts it. For a custom service, you
normally create the directory directly and then `sv up <name>`.

## Enablement vs definition

Two things matter:

- `$PREFIX/var/service/<service>/` is the live supervised definition.
- A `down` file in that directory disables autostart.

`sv-enable` removes `down` and runs `sv up`. It does not copy or link a
definition; the package must have installed the service directory first.
`sv-disable` stops the service and creates `down`.

To create a custom service, create the directory yourself (as in the examples)
and run `sv up <service>`. With no `down` file it autostarts whenever
`service-daemon` starts.

To disable a service permanently without deleting it:

```sh
sv-disable <svc>
# equivalent to: touch "$PREFIX/var/service/<svc>/down"; sv down <svc>
```

Remove the `down` file (`sv-enable`) to re-enable.

## Boot integration

Termux:Boot runs `~/.termux/boot/*` after the app starts. To bring up runit
services:

```sh
#!/data/data/com.termux/files/usr/bin/sh
termux-wake-lock
. /data/data/com.termux/files/usr/etc/profile.d/start-services.sh
```

`start-services.sh` starts `service-daemon` if it is not running. Services with a
`down` file stay down.

Termux:Boot has a short execution window; long-running work should be started
detached or supervised, not run inline.

## Practical services

### sshd

```sh
pkg install openssh
passwd
sv-enable sshd
```

Default port is 8022. Verify with `ss -ltn` (if available) or by connecting.

### crond

```sh
pkg install cronie
sv-enable crond
```

`cronie` needs `sv-enable crond`; a crontab alone does not start the daemon.

### tmux or a detached session

tmux is not a service; start it inside a normal shell. For a persistent shell
across app restarts, combine tmux with a wake lock. runit supervises daemons,
not interactive sessions.

## Failure diagnosis

| Symptom | Cause | Action |
|---|---|---|
| `sv: fatal: unable to lock supervise` | `service-daemon` not running | Restart the Termux session. |
| `sv: warning: ...: unable to change to service directory` | Wrong name or missing directory | Check `$PREFIX/var/service`. |
| Service restarts in a loop | `run` exits quickly or backgrounds | Read `$PREFIX/var/log/sv/<svc>/current`. |
| `run: exec format error` | FHS shebang or wrong architecture | Use Termux shebang and correct binary. |
| Logs empty | No `log/run` or wrong path | Add `log/run`, create the log dir. |
| Service dies with the app | Android killed the process | Wake lock, battery exemption, phantom-process fix. |

## Relation to proot

Services manage host Termux processes. A proot container is not a service by
default. To keep a container service running, supervise a wrapper script that
execs `proot-distro login <name> -- <command>` in the foreground. Do not expect
the container's own init to be supervised by runit.
