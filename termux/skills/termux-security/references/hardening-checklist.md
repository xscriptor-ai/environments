# Hardening checklist with verification

Work top to bottom. Each item has a check.

## 1. Trusted source

```sh
termux-info
```

- Confirm Termux and every plugin are installed from the same source.
- If a plugin fails to communicate, signatures likely differ.
- Uninstall all `com.termux` apps before switching sources.

## 2. External app execution

```sh
grep allow-external-apps ~/.termux/termux.properties
```

- Expected: `false` unless automation requires it.
- After changing: `termux-reload-settings`.
- Audit scripts in `~/.termux/tasker/` for anything that fetches or executes
  remote content.

## 3. Apps with RUN_COMMAND

Settings, Apps, Special access, or the permission manager. List apps holding
`com.termux.permission.RUN_COMMAND`. Remove grants from apps you do not trust.

## 4. SSH

```sh
grep -E 'PasswordAuthentication|PermitRootLogin|AllowUsers' \
  "$PREFIX/etc/ssh/sshd_config"
```

- `PasswordAuthentication no`
- `PermitRootLogin no`
- `AllowUsers <you>`
- Keys in `~/.ssh/authorized_keys`, `600`.
- `sshd` not forwarded to the internet.

## 5. Secrets

```sh
ls -l ~/.ssh ~/.config 2>/dev/null
```

- Private keys `600`, directories `700`.
- No secrets in `/sdcard`.
- Clear clipboard after use:
  `termux-clipboard-set ""`.

Use `termux-keystore` for keys that should be hardware-backed.

## 6. Backups

```sh
termux-backup ~/prefix-$(date +%F).tar.xz
tar -C ~ -cJf ~/home-$(date +%F).tar.xz .
proot-distro backup <name> -o ~/container-$(date +%F).tar.xz
```

- Encrypt before copying off-device:
  `age -p` or `gpg -c`.
- Test restore on a spare device or after a reset.
- Store one copy off-device.

## 7. Termux:API permissions

Settings, Apps, Termux:API, Permissions. Grant only what you use:

- Camera
- Microphone
- Location
- Contacts
- SMS
- Phone
- Storage

Review scripts that call `termux-sms-*`, `termux-location`,
`termux-camera-photo`, `termux-microphone-record`.

## 8. Storage

- Keys, repositories and configs live in `$HOME`.
- `/sdcard` holds media and exports only.
- Consider revoking storage permission if unused:
  `termux-setup-storage` re-grants.

## 9. Packages and scripts

- Install from official repos or TUR.
- Do not run `curl ... | sh` blindly.
- Inspect downloaded debs:
  ```sh
  dpkg-deb -I package.deb
  dpkg-deb -c package.deb
  ```
- Pin versions; keep `pkg upgrade` regular.

## 10. Proot

- Treat containers as trusted code.
- Do not bind sensitive directories unnecessarily.
- Use `--isolated`/`--minimal` when possible.
- Do not share tmp or X11 with untrusted containers.

## 11. Device

- Screen lock and full-disk encryption enabled.
- OS updated.
- No unnecessary root.
- Vendor battery settings do not compromise other security controls.

## 12. Monitoring

```sh
logcat -d | grep -i termux | tail -n 50
```

Review unexpected executions, permission prompts and API calls. Keep an eye on
notifications for actions you did not trigger.

## Incident response

If compromise is suspected:

1. Revoke `RUN_COMMAND` grants.
2. Set `allow-external-apps=false`.
3. Stop `sshd`; remove unknown `authorized_keys`.
4. Rotate keys and passwords.
5. Inspect `~/.termux/boot`, `~/.shortcuts`, `$PREFIX/var/service` for unknown
   scripts.
6. Back up data, then reset Termux and reinstall from a trusted source.
7. Change credentials used from the device.
