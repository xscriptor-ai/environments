# Intents, widgets and Tasker

## RUN_COMMAND intent contract

Action: `com.termux.RUN_COMMAND`
Component: `com.termux/com.termux.app.RunCommandService`

Extras:

| Extra | Type | Meaning |
|---|---|---|
| `com.termux.RUN_COMMAND_PATH` | string | Absolute path to the executable. |
| `com.termux.RUN_COMMAND_ARGUMENTS` | string array | Arguments passed to the executable. |
| `com.termux.RUN_COMMAND_WORKDIR` | string | Working directory. |
| `com.termux.RUN_COMMAND_BACKGROUND` | boolean | Run without a visible session. |
| `com.termux.RUN_COMMAND_SESSION_ACTION` | string | Session handling in some versions. |
| `com.termux.RUN_COMMAND_COMMAND_LABEL` | string | Session label. |
| `com.termux.RUN_COMMAND_PENDING_INTENT` | parcelable | Callback with result. |

Permission: `com.termux.permission.RUN_COMMAND` granted to the caller.

`allow-external-apps=true` is required for executables outside
`~/.termux/tasker/`.

## Invocation with `am`

```sh
am startservice --user 0 -n com.termux/com.termux.app.RunCommandService \
  -a com.termux.RUN_COMMAND \
  --es com.termux.RUN_COMMAND_PATH '/data/data/com.termux/files/usr/bin/bash' \
  --esa com.termux.RUN_COMMAND_ARGUMENTS '-lc,echo hello >> ~/hello.log' \
  --es com.termux.RUN_COMMAND_WORKDIR '/data/data/com.termux/files/home' \
  --ez com.termux.RUN_COMMAND_BACKGROUND 'true'
```

Notes:

- `--esa` splits on commas; escape commas inside arguments.
- The reduced environment lacks `LD_PRELOAD`; use absolute shebangs in scripts.
- Output is limited to roughly 100 KB; write large results to files.
- Only one command should be sent per intent.
- Run `am` from Termux or an app with the permission.

## Result callbacks

The optional pending intent receives a result with stdout, stderr and exit code
as extras. Exact extra keys follow the Termux source; check the current
`RunCommandService` for names. Prefer file-based results for reliability.

## Termux:Tasker

The plugin exposes RUN_COMMAND as a Tasker action:

1. Add action, Plugin, Termux.
2. Configure executable path, arguments, workdir, background.
3. Grant Tasker the `com.termux.permission.RUN_COMMAND` permission.

Tasker profiles provide event triggers (time, location, Wi-Fi, app launch) that
Termux lacks natively. Keep the actual logic in a Termux script so it is testable.

## Termux:Widget

Directories:

| Path | Behaviour |
|---|---|
| `~/.shortcuts/` | Foreground; opens a terminal session. |
| `~/.shortcuts/tasks/` | Background; shows in the Termux notification. |
| `~/.shortcuts/icons/<name>.png` | Icon for the shortcut. |
| `~/.termux/widget/dynamic_shortcuts/` | Dynamic shortcuts. |

Rules:

- Scripts must be executable (`chmod 700`).
- The first line must be a valid Termux shebang.
- Keep foreground scripts short; background tasks can run longer.
- Add a notification to signal completion for background tasks.

Example task:

```sh
#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
termux-wake-lock
rsync -az ~/notes/ user@server:~/notes/
termux-notification --id 7 --title "Notes" --content "Synced"
termux-wake-unlock
```

## Notification actions

`--button1-action` and `--button2-action` run commands through Termux. Use them
for confirmation flows:

```sh
termux-notification \
  --id 21 \
  --title "New file" \
  --content "Process incoming.zip?" \
  --button1 "Process" --button1-action "~/bin/process.sh" \
  --button2 "Ignore"
```

## Android intents from the shell

`am` and `termux-open` cover most needs:

```sh
am start -a android.intent.action.VIEW -d "https://example.com"
termux-open ~/file.pdf
termux-share -a send ~/file.zip
```

Starting arbitrary activities requires the target to be exported; many are not.

## Security considerations

- `allow-external-apps=true` widens what other apps can run. Enable only when
  required.
- Treat `RUN_COMMAND` as remote code execution for any app holding the
  permission. Review which apps have it.
- Scripts in `~/.termux/tasker/` are implicitly runnable by the plugin; keep them
  reviewed and minimal.
- Notification actions show on the lock screen; do not encode secrets.

## Debugging

| Symptom | Check |
|---|---|
| Intent does nothing | Permission granted? Component name correct? |
| `Permission denied` | `allow-external-apps`, file mode, target path. |
| Script runs in shell but not via intent | Absolute shebang, reduced env. |
| Widget shows no scripts | Directory location and `chmod +x`. |
| Truncated output | Use a file, output limits apply. |
| Tasker action fails | Plugin permission and Termux version. |
