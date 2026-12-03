---
description: Diagnose a broken Termux install, killed processes, package errors or proot/X11 failures with evidence from termux-info and logcat.
agent: termux-troubleshooting
---

# Termux Diagnostics

Collect evidence before changing anything.

Reported symptom if provided: `$ARGUMENTS`

## Steps

1. Baseline.

   ```sh
   termux-info
   date
   df -h "$HOME"
   pgrep -af 'sshd|runsv|termux-x11|proot|pulseaudio'
   ```

2. Kill analysis.

   ```sh
   logcat -d | grep -iE 'lmkd|lowmemorykiller|phantom|kill' | tail -n 100
   ```

3. Package state if relevant.

   ```sh
   pkg policy termux-tools
   termux-change-repo --help
   ```

4. Subsystem checks:
   - proot: `proot-distro list`, login a shell.
   - X11: `pgrep -af termux-x11`, `ls /tmp/.X11-unix`, `DISPLAY`.
   - SSH: `ss -ltn | grep 8022`, config.
   - Audio: `pactl info`.

5. State the root cause and apply one fix at a time.

6. Write a report to `~/termux-report.txt` if the issue needs escalation.

## Rules

- Do not suggest SELinux permissive.
- Do not reinstall before backup.
- Distinguish app kill from command failure.
- Separate agent actions from required Android settings.
