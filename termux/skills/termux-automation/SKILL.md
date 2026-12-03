---
name: termux-automation
description: Use when automating Termux with Android events and scheduling: Termux:Boot, Termux:Widget shortcuts and tasks, Termux:Tasker and RUN_COMMAND intents, termux-job-scheduler vs cron, termux-services daemons, inotify triggers, notification actions, and reliable background scripting patterns on Android.
---

# Skill: termux-automation

Ways to trigger scripts on Android and to keep them running. Android is
aggressive about background work, so automation needs the right mechanism, not
just a loop.

## Trigger mechanisms

| Mechanism | Trigger | Best for |
|---|---|---|
| Termux:Boot | Device boot / app start | Starting daemons, one-time setup |
| Termux:Widget | User tap | Manual actions, shortcuts |
| Termux:Tasker | Tasker/profile events | Event-driven automation |
| `RUN_COMMAND` intent | Any app holding the permission | Integration from other apps |
| `termux-job-scheduler` | Android JobScheduler | Periodic work that can be deferred |
| `crond` (cronie) | Time schedule | Classic cron while the app is alive |
| termux-services (runit) | Supervision | Long-running daemons |
| inotify | Filesystem change | Watchers |
| Notification actions | User tap on notification | Confirmations, quick actions |

## Termux:Boot

- Scripts in `~/.termux/boot/`, executed in sorted order.
- Reduced environment: use absolute shebangs and absolute paths.
- Short execution window; start daemons, do not run long jobs inline.
- Requires launching the Termux:Boot app once after install.

Example:

```sh
#!/data/data/com.termux/files/usr/bin/sh
termux-wake-lock
. /data/data/com.termux/files/usr/etc/profile.d/start-services.sh
```

## Termux:Widget

- `~/.shortcuts/`: foreground scripts (a terminal opens).
- `~/.shortcuts/tasks/`: background scripts (appear in the notification).
- `~/.shortcuts/icons/`: optional `<script>.png` icons.
- `~/.termux/widget/dynamic_shortcuts/`: dynamic shortcuts.

```sh
mkdir -p ~/.shortcuts/tasks
cat > ~/.shortcuts/tasks/sync <<'EOF'
#!/data/data/com.termux/files/usr/bin/bash
rsync -az ~/notes/ user@server:~/notes/
termux-notification --title "Sync" --content "Done" --id 7
EOF
chmod 700 ~/.shortcuts/tasks/sync
```

## Termux:Tasker and RUN_COMMAND

Requirements:

- `com.termux.permission.RUN_COMMAND` granted to the calling app.
- `allow-external-apps=true` in `~/.termux/termux.properties` for paths outside
  `~/.termux/tasker/`.
- The target executable is readable and executable.
- Battery optimisation disabled for reliable background runs.

`am` example:

```sh
am startservice --user 0 -n com.termux/com.termux.app.RunCommandService \
  -a com.termux.RUN_COMMAND \
  --es com.termux.RUN_COMMAND_PATH '/data/data/com.termux/files/usr/bin/bash' \
  --esa com.termux.RUN_COMMAND_ARGUMENTS '-lc,termux-notification --title Hi --content There' \
  --es com.termux.RUN_COMMAND_WORKDIR '/data/data/com.termux/files/home' \
  --ez com.termux.RUN_COMMAND_BACKGROUND 'true'
```

Limits: intent extras and results are bounded; use files for large payloads.
`LD_PRELOAD` from `termux-exec` is absent, so use absolute shebangs.

## Job scheduler

```sh
termux-job-scheduler \
  --script ~/bin/nightly.sh \
  --period-ms 86400000 \
  --persisted true \
  --network any \
  --battery-not-low true
```

Inspect and cancel:

```sh
termux-job-scheduler --list
termux-job-scheduler --cancel <id>
```

JobScheduler respects Doze, so timing is approximate. Use it for deferrable work,
not precise schedules.

## Cron

```sh
pkg install cronie termux-services
sv-enable crond
crontab -e
```

Cron works while the Termux app process and `crond` are alive. Android may kill
them. Combine with `termux-wake-lock` and battery exemption; for guaranteed
periodic work, prefer `termux-job-scheduler`.

## Watchers with inotify

```sh
pkg install inotify-tools
inotifywait -m -e modify,create -r ~/notes |
while read -r dir events file; do
  printf '%s %s/%s\n' "$events" "$dir" "$file"
done
```

Long-lived watchers need a supervisor (runit) and a wake lock. They end when the
app is killed.

## Notification actions

```sh
termux-notification \
  --id 11 \
  --title "Backup ready" \
  --content "Upload now?" \
  --button1 "Upload" --button1-action "~/bin/upload.sh" \
  --button2 "Later"
```

Actions run through Termux; ensure the script has an absolute shebang and is
executable.

## Reliable background patterns

1. Acquire `termux-wake-lock` for active work.
2. Disable battery optimisation for Termux.
3. Address the phantom process killer on Android 12-13; use the Android 14
   child-process toggle.
4. Supervise daemons with runit.
5. Use JobScheduler for periodic work.
6. Write state to files, not memory, so a restart can resume.
7. Log to `$PREFIX/var/log` and notify on failure.
8. Keep work idempotent.

## Avoiding double runs

Use a lock file:

```sh
#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
exec 9>"$PREFIX/var/run/mytask.lock"
flock -n 9 || { echo "already running"; exit 0; }
# work here
```

`flock` is available in `util-linux`. This prevents cron, widget and boot triggers
from overlapping.

## Failures and observability

```sh
termux-notification --id 99 --title "Task failed" --content "$(tail -n1 ~/logs/task.log)"
```

- Write logs under `$PREFIX/var/log/` or `$HOME/logs`.
- Keep the last error line in the notification.
- Avoid dumping secrets or personal data into notifications.

## Reference

See `references/boot-cron-services.md` and
`references/intents-and-widgets.md` for exact directory contracts, intent
extras, scheduling limits and worked examples.
