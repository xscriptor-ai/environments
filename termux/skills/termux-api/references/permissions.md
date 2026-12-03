# Termux:API permissions and privacy

## Permission owner

Permissions belong to the **Termux:API** app. The `termux-api` command is only a
client. Granting permission to Termux itself does not grant API commands.

Paths to grant:

- Android Settings, Apps, Termux:API, Permissions.
- The Termux:API app's own settings entry where present.
- Runtime prompts shown by the API app on first use.

If a command reports an error, check the Termux:API app is installed, signed with
the same key as Termux, and has the relevant permission.

## Permission matrix

| Permission | Used by |
|---|---|
| Camera | `termux-camera-info`, `termux-camera-photo` |
| Microphone | `termux-microphone-record`, `termux-speech-to-text` |
| Location | `termux-location` |
| Contacts | `termux-contact-list` |
| SMS | `termux-sms-list`, `termux-sms-inbox`, `termux-sms-send` |
| Phone | `termux-telephony-call`, `termux-call-log`, `termux-telephony-cellinfo`, `termux-telephony-deviceinfo` |
| Notifications (Android 13+) | `termux-notification` |
| Storage / media | `termux-storage-get`, `termux-saf-*`, `termux-media-scan`, `termux-download` |
| Nearby Wi-Fi | `termux-wifi-scaninfo`, `termux-wifi-connectioninfo` on newer Android |
| Body sensors (Android 13+) | `termux-sensor` |

`termux-clipboard-get`, `termux-toast`, `termux-dialog`, `termux-vibrate`,
`termux-brightness`, `termux-volume`, `termux-torch` and `termux-wallpaper`
generally need no dangerous permission but may require the app to be in the
foreground.

## Android version behaviour

| Version | Change affecting API |
|---|---|
| 8 | Notification channels; use `termux-notification-channel`. |
| 10 | Background location requires additional permission; clipboard access restricted to focused apps. |
| 11 | Scoped storage; direct `/sdcard` paths limited; SAF preferred. |
| 12 | Microphone and camera background access restricted; phantom process killer affects long API streams. |
| 12L/13 | Notification permission must be granted; body sensors permission; phantom-process setting exposed. |
| 14 | More explicit runtime permission prompts; foreground service restrictions tightened. |

## Foreground requirements

These commands need an activity and fail from a background context:

- `termux-dialog`
- `termux-fingerprint`
- Some `termux-storage-get` flows

`termux-toast` and `termux-notification` work from background scripts if the
notification permission is granted.

## Background restrictions

- `termux-location` with `-r updates` and `termux-sensor` streams consume battery
  and may be killed under Doze or the phantom-process limit.
- `termux-microphone-record` in the background can be blocked on Android 12+.
- Use `termux-wake-lock` for active long-running API work.
- Use `termux-job-scheduler` for deferrable work; it does not keep the app awake
  continuously.

## Security and privacy

- API commands can read personal data (SMS, contacts, call log, location).
  Scripts and logs should not print this data to shared storage or notifications.
- `termux-notification` bodies are visible on the lock screen by default. Do not
  put secrets there.
- Clipboard history is readable by other apps on some ROMs. Clear the clipboard
  after using secrets: `termux-clipboard-set ""`.
- `termux-keystore` uses Android Keystore; keys do not leave the device. Prefer it
  over storing private keys as plain files.
- `termux-share` and `termux-open` hand a content URI to another app. Only share
  files you intend to expose.
- Camera, microphone and location indicators are shown by Android; scripts cannot
  hide them.

## Debugging checklist

1. Is the Termux:API app installed?
2. Is its signature identical to Termux (same source)?
3. Is the specific permission granted?
4. Is the script running in the foreground when required?
5. Is the app battery-optimised or restricted?
6. Does the command work interactively but fail in a boot or Tasker script
   (reduced environment, no activity)?
7. Check `logcat` for the API app if all else fails:
   `logcat -s TermuxApiReceiver:*`.

## Trust boundary

The API surface is powerful. Treat any script that can call `termux-sms-send`,
`termux-camera-photo` or `termux-location` as sensitive. Do not execute
unreviewed scripts from the internet, and review `RUN_COMMAND` senders.
