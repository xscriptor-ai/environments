---
name: termux-api
description: Use when accessing Android hardware or UI from Termux scripts: battery, camera, clipboard, contacts, SMS, location, sensors, notifications, toasts, TTS, speech-to-text, microphone, torch, vibration, volume, Wi-Fi, USB, Storage Access Framework and job scheduler. Covers installing Termux:API, the termux-api package, permissions, JSON output and reliable scripting patterns.
---

# Skill: termux-api

Termux:API exposes Android features to the shell. The `termux-api` package
provides client commands; the Termux:API app provides the Android-side service
and permissions.

Baseline: Termux:API app **v0.53.0**; `termux-api` package rolling.

## Install and wire up

1. Install the **Termux:API** app from the same source as Termux (F-Droid or
   GitHub, matching signatures).
2. Install the client package:
   ```sh
   pkg install termux-api
   ```
3. Grant runtime permissions through the API app settings or when prompted.
4. Verify:
   ```sh
   termux-battery-status
   termux-toast "hello"
   ```

If commands return errors, the app is missing, the signatures differ, or the
specific permission was denied.

## Command families

| Family | Examples |
|---|---|
| Device | `termux-battery-status`, `termux-telephony-deviceinfo`, `termux-telephony-cellinfo` |
| Notifications | `termux-notification`, `termux-notification-list`, `termux-notification-remove`, `termux-notification-channel` |
| UI | `termux-toast`, `termux-dialog`, `termux-vibrate` |
| Clipboard | `termux-clipboard-get`, `termux-clipboard-set` |
| Media | `termux-camera-info`, `termux-camera-photo`, `termux-microphone-record`, `termux-media-player`, `termux-media-scan` |
| Speech | `termux-tts-engines`, `termux-tts-speak`, `termux-speech-to-text` |
| Location and sensors | `termux-location`, `termux-sensor` |
| Communication | `termux-sms-list`, `termux-sms-send`, `termux-sms-inbox`, `termux-call-log`, `termux-telephony-call` |
| Network | `termux-wifi-connectioninfo`, `termux-wifi-scaninfo`, `termux-wifi-enable` |
| Files | `termux-storage-get`, `termux-saf-*`, `termux-download` |
| System | `termux-torch`, `termux-brightness`, `termux-volume`, `termux-wallpaper`, `termux-fingerprint`, `termux-keystore`, `termux-usb`, `termux-job-scheduler` |
| Sharing | `termux-share`, `termux-open`, `termux-open-url` |

Each command supports `-h` for its own flags.

## Output and errors

Most commands print JSON. Parse with `jq`:

```sh
termux-battery-status | jq -r '.percentage, .status, .temperature'
termux-location -p network | jq -r '.latitude, .longitude'
```

Exit status is non-zero on failure. A typical failure prints nothing or a short
error; check the Termux notification for the API side. Scripts should validate
JSON before indexing fields.

## Permissions

Permissions are Android runtime permissions held by the **Termux:API** app, not
by the `termux-api` package. Grant them in Android Settings, Apps, Termux:API,
Permissions, or in the app's own settings screen.

Common permissions:

- Camera
- Microphone
- Location (foreground and background)
- Contacts
- SMS (read and send)
- Phone / call log
- Notifications (Android 13+)
- Storage / media

Some commands require the screen to be unlocked. `termux-fingerprint` and
`termux-keystore` depend on the device lock screen.

## Reliable scripting patterns

```sh
#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail

notify() {
  termux-notification --id 1001 --title "$1" --content "$2" >/dev/null
}

if ! termux-battery-status >/tmp/battery.json 2>/dev/null; then
  notify "Battery check failed" "Termux:API unavailable or permission denied"
  exit 1
fi

level=$(jq -r '.percentage' /tmp/battery.json)
if [ "$level" -lt 15 ]; then
  notify "Battery low" "${level}% remaining"
fi
```

Rules:

- Do not assume the API app is present; handle failure.
- Prefer stable `--id` values so notifications are replaced, not stacked.
- Use files for binary outputs (camera, recording), not stdout.
- Keep sensitive data out of notification bodies and logs.
- Long-running `termux-job-scheduler` jobs run without a terminal; write output
  to files.

## Notifications

```sh
termux-notification \
  --id 42 \
  --title "Backup" \
  --content "Finished at $(date +%H:%M)" \
  --priority high \
  --button1 "Open" --button1-action "termux-open ~/backup.log"
```

Channels (Android 8+):

```sh
termux-notification-channel --id backups --name "Backups"
termux-notification --channel backups --title "Backup" --content "Done"
```

Remove:

```sh
termux-notification-remove 42
termux-notification-list | jq
```

## Media and sensors

```sh
termux-camera-photo -c 0 ~/storage/dcim/photo.jpg
termux-microphone-record -f ~/storage/music/note.m4a -l 10
termux-sensor -l
termux-sensor -s ACCELEROMETER -n 5
```

Recording needs the microphone permission and may be limited in the background by
Android. Test on the target Android version.

## Dialogs

```sh
termux-dialog text -t "Name" -i "default"
termux-dialog confirm -t "Proceed?"
```

Dialog output is JSON (`{"code":..,"text":..}`). It requires a foreground
activity; it fails from background jobs.

## Reference

See `references/command-reference.md` for the full command list with key flags,
and `references/permissions.md` for the permission-to-command mapping, Android
version behaviour and privacy notes.
