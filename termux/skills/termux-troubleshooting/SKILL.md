---
name: termux-troubleshooting
description: Use when Termux misbehaves: "Process completed (signal 9)", phantom process killer, app killed in background, package install and signature errors, broken shebangs, proot failures, X11 black screens, audio problems, permission errors, storage issues, or a container that will not start. Provides a systematic diagnosis order and fixes.
---

# Skill: termux-troubleshooting

Diagnose in this order: device state, app state, environment, network, then the
specific subsystem. Collect evidence before changing anything.

## First response triage

```sh
termux-info
date
whoami
echo "$PREFIX $HOME $TMPDIR"
df -h "$HOME"
pkg policy termux-tools
```

Check:

- Free storage (below ~500 MB breaks installs).
- Correct date and time (breaks TLS and package signatures).
- The expected prefix and home.
- Whether the app is the official build.

## "Process completed (signal 9) - press Enter"

This is Android killing the process, most often the **phantom process killer** on
Android 12, 12L and 13.

Immediate mitigation: acquire a wake lock before heavy work:

```sh
termux-wake-lock
```

Persistent fixes:

- Android 12L and 13: Developer options, "Disable child process restrictions".
- Android 14: Developer options, "Disable child process restrictions".
- Android 12: no UI toggle; use adb:
  ```sh
  adb shell device_config put activity_manager max_phantom_processes 2147483647
  adb shell device_config set_sync_disabled_for_tests persistent
  ```
  or root equivalents. These may reset on reboot; reapply.
- Reduce the number of concurrent processes, especially Java/Node/Rust builds.
- Disable battery optimisation for Termux: Settings, Apps, Termux, Battery,
  Unrestricted.

Signal 9 also appears on genuine OOM. Check memory and avoid parallel heavy
builds.

## App killed in background

Symptom: daemons die when the screen is off or after a while.

Fixes:

1. Battery optimisation off for Termux.
2. Wake lock held for the duration of critical work.
3. Foreground notification visible.
4. Linux daemons supervised by runit but they still die with the app.
5. On OEM ROMs, disable additional "sleep" or "app freeze" features.

No combination guarantees the app never dies; design for restart.

## Package errors

| Error | Cause | Fix |
|---|---|---|
| `Release file ... no longer has a Release file` | Mirror stale | `termux-change-repo`, `pkg update` |
| `Unable to locate package` | Repo disabled or stale | Enable `x11-repo`/`tur-repo`, update |
| `Signature verification failed` | Clock, corruption, mixed source | Fix date, `pkg clean`, reinstall |
| `INSTALL_FAILED_UPDATE_INCOMPATIBLE` | Different signing key | Uninstall all Termux apps, reinstall from one source |
| `INSTALL_FAILED_SHARED_USER_INCOMPATIBLE` | Mixed plugin sources | Same as above |
| `No space left on device` | Full storage or cache | `pkg clean`, free space |
| `CANNOT LINK EXECUTABLE` | glibc binary or missing lib | Reinstall the Termux package |
| `bad interpreter` | FHS shebang | `termux-fix-shebang` |
| `... is not a valid DEB` | Corrupt download | Re-download |

Never run `pkg`/`apt` as root. Root-owned files in `$PREFIX` cause permission
errors that persist after the command.

## Shebang problems

```sh
termux-fix-shebang script.sh
```

Use `#!/data/data/com.termux/files/usr/bin/bash`. Plugin launches lack
`termux-exec`, so absolute shebangs are required there.

## proot failures

| Symptom | Cause | Fix |
|---|---|---|
| `proot: Permission denied` | Host path unreadable or SELinux | Check path, avoid restricted storage |
| `exec format error` | Wrong architecture | Use native arch or `--emulator` |
| Container login hangs | Broken rootfs or killed process | `proot-distro reset` or reinstall |
| `Function not implemented` | Unsupported syscall | Use compatible runtime, avoid io_uring |
| `No space left` | Rootfs and cache | `clear-cache`, remove containers |
| Network unreachable inside | DNS or binding | Check `resolv.conf`, bind address |
| Backup fails | Disk or permissions | Free space, target in `$HOME` |

## X11 black screen

1. Is `termux-x11 :0` running? Check `ps`.
2. Is a window manager or desktop started?
3. Is `DISPLAY=:0` set in the client?
4. For proot: were `--shared-tmp --shared-x11` passed?
5. Is the APK signature compatible with Termux?
6. Run a simple client (`xterm`, `xeyes`) to isolate the desktop from the server.

## Audio problems

1. Is PulseAudio running? `pactl info`.
2. Is `PULSE_SERVER` set in the client?
3. Does the container have a PulseAudio client?
4. Is the sink unmuted? `pactl list short sinks`.
5. Is Android routing to the intended device?

## Permission errors

- Files copied as root remain inaccessible. Fix ownership to the Termux UID:
  `chown -R $(id -u):$(id -g) <path>` (only possible if you have the ability).
- SELinux can block access to unusual paths; stay in app-private storage.
- Shared storage is noexec; move executables into the prefix.

## SSH problems

- Default port is 8022.
- `sshd` must be started; `sv-enable sshd` for persistence.
- Key permissions: `.ssh` 700, `authorized_keys` 600.
- Host key changes after reinstall.

## Diagnose with logs

```sh
logcat -d | grep -iE 'termux|proot|phantom' | tail -n 100
tail -n 100 "$PREFIX/var/log/sv/"*/current
dmesg | tail   # often restricted without root
```

`logcat` is the window into Android's decisions, including why a process was
killed (look for `lowmemorykiller`, `lmkd`, `phantom`).

## Recovery

- `termux-reset` resets the installation (destructive).
- Reinstall Termux and plugins from one source after backing up.
- `termux-backup` then `termux-restore` for the prefix; `tar` for `$HOME`;
  `proot-distro backup` for containers.

## Reference

- `references/signal-9.md`: process-killer tuning per Android version.
- `references/proot-and-x11.md`: container and graphical debugging matrices.
