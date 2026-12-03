# termux-api command reference

All commands live in `$PREFIX/bin`. Run `<command> -h` for exact flags. Output is
JSON unless noted.

## Audio and speech

| Command | Purpose | Key flags |
|---|---|---|
| `termux-audio-info` | Audio device info | |
| `termux-microphone-record` | Record audio | `-f file`, `-l seconds`, `-r rate`, `-c channels`, `-e encoder`, `-b bitrate` |
| `termux-tts-engines` | List TTS engines | `-h` |
| `termux-tts-speak` | Speak text | `-e engine`, `-l language`, `-n pitch`, `-r rate`, `-s stream`, `-f file`, `-p` |
| `termux-speech-to-text` | Dictate | `-l language`, `-p` |
| `termux-media-player` | Play media | `play <file>`, `info`, `pause`, `stop`, `status` |

`termux-speech-to-text -p` prints partial results.

## Camera

| Command | Purpose | Key flags |
|---|---|---|
| `termux-camera-info` | List cameras and capabilities | |
| `termux-camera-photo` | Capture a photo | `-c camera-id`, output path |

Camera IDs come from `termux-camera-info`. Photo capture writes to the given path
and prints a status line.

## Clipboard and UI

| Command | Purpose | Key flags |
|---|---|---|
| `termux-clipboard-get` | Read clipboard | |
| `termux-clipboard-set` | Set clipboard | text argument or stdin |
| `termux-toast` | Short toast | `-b` bottom, `-c` center, `-g` gravity, `-s` short |
| `termux-dialog` | Dialog UI | subcommands: `text`, `confirm`, `checkbox`, `radio`, `spinner`, `date`, `time`, `sheet`, `counter`; `-t title`, `-i hint`, `-v value` |
| `termux-vibrate` | Vibrate | `-d ms`, `-f` force |
| `termux-fingerprint` | Fingerprint auth | |
| `termux-keystore` | Hardware-backed key storage | `list`, `generate`, `delete`, `sign`, `verify` |

## Device and system

| Command | Purpose | Key flags |
|---|---|---|
| `termux-battery-status` | Battery JSON | |
| `termux-brightness` | Set brightness | `0-255` or `auto` |
| `termux-torch` | Toggle torch | `on` / `off` |
| `termux-volume` | Volume control | `-s music 10`, `-s call 5` |
| `termux-wallpaper` | Set wallpaper | `-f file`, `-l` lock screen |
| `termux-wifi-connectioninfo` | Current Wi-Fi JSON | |
| `termux-wifi-scaninfo` | Scan results | |
| `termux-wifi-enable` | Toggle Wi-Fi | `true` / `false` |
| `termux-telephony-deviceinfo` | Telephony info | |
| `termux-telephony-cellinfo` | Cell towers | |
| `termux-telephony-call` | Place a call | phone number |
| `termux-usb` | List or request USB access | `-l`, `-r`, `-e` |
| `termux-job-scheduler` | Schedule a script | `--script`, `--period-ms`, `--persisted`, `--network`, `--battery-not-low` |

## Location and sensors

| Command | Purpose | Key flags |
|---|---|---|
| `termux-location` | Location JSON | `-p gps|network|passive`, `-r once|last|updates`, `-i interval` |
| `termux-sensor` | Sensor data | `-l`, `-s name`, `-n count`, `-d delay` |

`termux-location -r updates` streams until interrupted.

## Communication

| Command | Purpose | Key flags |
|---|---|---|
| `termux-sms-list` | Read recent SMS | `-l limit`, `-t inbox|sent|draft`, `-f` full |
| `termux-sms-inbox` | Inbox JSON | `-l limit` |
| `termux-sms-send` | Send SMS | `-n number`, `-s slot`, text |
| `termux-call-log` | Call history | `-l limit`, `-t incoming|outgoing|missed` |
| `termux-contact-list` | Contacts JSON | |

SMS and call commands require the corresponding Android permissions held by the
Termux:API app. Sending may require the default-SMS-role on some Android
versions.

## Notifications

| Command | Purpose | Key flags |
|---|---|---|
| `termux-notification` | Post a notification | `--id`, `--title`, `--content`, `--priority`, `--channel`, `--button1`, `--button1-action`, `--ongoing`, `--alert-once`, `--image-path`, `--icon` |
| `termux-notification-list` | List active notifications | |
| `termux-notification-remove` | Remove by id | id argument |
| `termux-notification-channel` | Create a channel | `--id`, `--name`, `--importance` |

## Files and sharing

| Command | Purpose | Key flags |
|---|---|---|
| `termux-storage-get` | Pick a file and copy it | destination path |
| `termux-download` | Download via Android DownloadManager | `-d description`, `-t title`, URL |
| `termux-share` | Share a file | `-a send|view|edit`, `-c content-type`, `-d`, file |
| `termux-open` | Open a file | `--chooser`, `--send`, `--view`, file |
| `termux-open-url` | Open a URL | URL |
| `termux-media-scan` | Notify MediaStore | file path |
| `termux-saf-ls` | SAF list | URI |
| `termux-saf-stat` | SAF stat | URI |
| `termux-saf-read` | SAF read | URI |
| `termux-saf-write` | SAF write | URI |
| `termux-saf-mkdir` | SAF mkdir | URI, name |
| `termux-saf-rm` | SAF remove | URI |
| `termux-saf-create` | SAF create | URI, name, mime |
| `termux-saf-dirs` | SAF standard dirs | |
| `termux-saf-managedir` | SAF manage tree | URI |

## Clipboard/UI JSON shapes

`termux-dialog` returns:

```json
{"code": 0, "text": "entered value"}
```

`code` values indicate cancel vs confirm depending on dialog type. Always check
`code` before using `text`.

`termux-fingerprint` returns:

```json
{"auth_result": "AUTH_RESULT_SUCCESS", "errors": []}
```

## Service control

| Command | Purpose |
|---|---|
| `termux-api-start` | Start the API service manually. |
| `termux-api-stop` | Stop it. |
| `termux-api-package` helper scripts | Internal. |

The API service normally starts on demand. Manual start/stop is for debugging.

## Notes on output

- Binary outputs are written to paths, not stdout.
- Large lists (SMS, contacts, call log) can be big; limit with `-l`.
- Percent-encode SAF URIs; `%3A` is `:`, `%2F` is `/`.
- `termux-sensor -n` limits samples; without it the stream runs until killed.
