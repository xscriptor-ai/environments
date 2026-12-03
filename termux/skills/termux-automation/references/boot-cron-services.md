# Boot, cron and services

## Boot pipeline

```
Android boot
  -> Termux:Boot receives BOOT_COMPLETED
    -> starts Termux
      -> runs ~/.termux/boot/* in lexicographic order
        -> optional: start-services.sh starts runit
          -> sv-enable'd services come up
```

Requirements:

- Termux and Termux:Boot installed from the same source.
- Termux:Boot opened once after installation so the receiver is registered.
- Battery optimisation disabled for Termux for reliability.
- Boot scripts use absolute Termux paths.

## Boot script rules

1. Shebang: `#!/data/data/com.termux/files/usr/bin/sh` (or bash).
2. Mode `0700`.
3. No interactive prompts.
4. Fast: start daemons, do not run long jobs inline.
5. Log to a file for diagnosis.
6. Absolute paths for every command.

Example:

```sh
#!/data/data/com.termux/files/usr/bin/sh
exec >>/data/data/com.termux/files/home/logs/boot.log 2>&1
echo "boot $(date -Iseconds)"
termux-wake-lock
. /data/data/com.termux/files/usr/etc/profile.d/start-services.sh
```

## Cron

Cronie provides `crond` and `crontab`.

```sh
pkg install cronie termux-services
sv-enable crond
```

Crontab example:

```cron
SHELL=/data/data/com.termux/files/usr/bin/bash
PATH=/data/data/com.termux/files/usr/bin
0 3 * * * /data/data/com.termux/files/home/bin/nightly.sh >> /data/data/com.termux/files/home/logs/nightly.log 2>&1
```

Notes:

- Cron jobs run with a minimal environment; set `SHELL` and `PATH`.
- The device must be awake; use a wake lock for critical jobs.
- Android may kill `crond`. Use `termux-job-scheduler` for mission-critical work.
- `@reboot` in cron does not survive Android boot reliably; use Termux:Boot.

## JobScheduler versus cron

| Aspect | `termux-job-scheduler` | `crond` |
|---|---|---|
| Survives app restart | Yes (persisted jobs) | No |
| Respects Doze | Yes | No |
| Timing precision | Approximate | Exact while running |
| Requires app alive | No for scheduling; job starts app | Yes |
| Best for | Daily sync, cleanup | Frequent in-session tasks |

## Services with runit

```sh
pkg install termux-services
# restart shell
sv-enable myservice
```

See the `termux-services` skill for `run` and `log/run` contracts.

Services stop when Android kills the app. A boot script that starts
`service-daemon` plus a wake lock is the durable combination.

## Combining triggers safely

Use one lock per logical task:

```sh
exec 9>"$PREFIX/var/run/sync.lock"
flock -n 9 || exit 0
```

This prevents a boot script, a cron job and a widget tap from running the same
work twice.

## Diagnostics

```sh
ls -la ~/.termux/boot/
ps -ef | grep -E 'crond|runsv|sshd'
sv status <service>
tail -n 50 ~/logs/boot.log
logcat -d | grep -i termux | tail -n 50
```

If boot scripts do not run:

1. Confirm Termux:Boot is installed and opened.
2. Confirm battery optimisation is off for Termux and Termux:Boot.
3. Check the script's shebang and permissions.
4. Check `logcat` for the boot receiver.
5. Reboot and inspect logs.
