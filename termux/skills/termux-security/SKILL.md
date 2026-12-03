---
name: termux-security
description: Use when hardening Termux or assessing its risks: app signature and source trust, allow-external-apps and RUN_COMMAND exposure, SSH hardening, secrets and keystore, backups and encryption, proot as a non-boundary, Termux:API privacy, storage permissions, supply-chain checks for packages and scripts, and a practical hardening checklist.
---

# Skill: termux-security

Termux is a powerful userland on a personal device. Security work here is about
reducing exposure and protecting data, not about isolation, because proot is not
a sandbox.

## Threat model

| Threat | Relevance |
|---|---|
| Malicious app invoking Termux | `RUN_COMMAND`, plugins, `allow-external-apps` |
| Network attacker | Exposed sshd/services, weak keys |
| Lost or stolen device | Unencrypted backups, saved keys |
| Malicious package or script | Third-party repos, `curl | sh` |
| Over-broad API permissions | SMS, contacts, location, camera |
| Container escape | Not applicable; there is no boundary |
| Data exfiltration by apps | Shared storage, clipboard, notifications |

## App signing and sources

- Install Termux and every plugin from one source: F-Droid or GitHub.
- All `com.termux` apps must share a signing key or they cannot cooperate.
- Mixed sources fail to install or silently break plugin communication.
- Google Play Termux is deprecated; do not use it.
- Verify the APK source before installing; avoid mirror sites.

## `allow-external-apps`

Setting `allow-external-apps=true` in `~/.termux/termux.properties` lets
`RUN_COMMAND` execute paths outside `~/.termux/tasker/`.

Risks:

- Any app holding `com.termux.permission.RUN_COMMAND` can execute commands.
- The permission is a normal permission granted at install on many versions;
  review which apps have it.

Guidance:

- Leave it `false` unless Tasker/automation needs it.
- If enabled, keep runnable scripts minimal and audited.
- Prefer scripts in `~/.termux/tasker/` which are scoped by the plugin.
- Reload with `termux-reload-settings`; audit after changes.

## SSH hardening

- Keys only: `PasswordAuthentication no`.
- Ed25519 keys.
- `PermitRootLogin no`.
- Restrict `AllowUsers`.
- Do not expose port 8022 to the internet.
- Use a VPN or a tunnel to a hardened server.
- Rotate keys if the device is lost.
- Review `authorized_keys` periodically.

## Secrets

- Do not store secrets in world-readable files.
- Use `$HOME` with `chmod 600`, not shared storage.
- Prefer `termux-keystore` for keys that should stay in Android Keystore.
- Do not put secrets in shell history; use `read -s` or an env file with `600`.
- Clear the clipboard after copying secrets:
  `termux-clipboard-set ""`.
- Avoid secrets in notifications; they show on the lock screen.

## Backups

- `termux-backup` covers `$PREFIX`; back up `$HOME` separately.
- Back up proot containers with `proot-distro backup`.
- Encrypt backups that leave the device:
  ```sh
  tar -C ~ -cJf - . | age -p > backup.tar.xz.age
  ```
  or `gpg -c`.
- Test restores.
- Store backups off-device, not only on the same phone.
- `termux-restore` is destructive; keep the current prefix until the restore is
  verified.

## Proot is not a security boundary

A proot container:

- Runs as the Termux app UID.
- Shares the host network.
- Can read bind-mounted paths.
- Is affected by `--shared-tmp` and `--shared-x11`.

Do not run untrusted code in a container and assume it is contained. For real
isolation you need a VM, a separate device, or a remote host.

## Termux:API privacy

API commands can read SMS, contacts, call logs and location, and can use the
camera and microphone.

- Grant only the permissions a workflow needs.
- Review scripts that call these commands.
- Keep API output out of logs and shared storage.
- Revoke permissions when not in use.
- Treat any `RUN_COMMAND` sender as potentially able to invoke these commands if
  scripts call them.

## Storage permissions

- `termux-setup-storage` grants broad shared-storage access.
- Other apps with storage access can read files there.
- Keep keys, configs and repositories in `$HOME`, not `/sdcard`.
- Revoke the permission if you rarely exchange files.

## Supply chain

- Install from official repositories or TUR, and understand that TUR is
  community-maintained.
- Avoid `curl | sh`; download, inspect, then run.
- Pin versions for reproducible setups.
- Review package build scripts for packages you rely on.
- Check `.deb` metadata before installing a downloaded package:
  `dpkg-deb -I file.deb`.
- Prefer signed repositories.

## Hardening checklist

```text
[ ] Termux and plugins from one source
[ ] allow-external-apps=false unless required
[ ] Review apps with RUN_COMMAND permission
[ ] Battery optimisation disabled (availability, not security)
[ ] SSH key-only, non-public exposure
[ ] Secrets in $HOME with 600, or termux-keystore
[ ] Clipboard cleared after secrets
[ ] Backups encrypted and tested
[ ] API permissions reviewed
[ ] No untrusted code in proot
[ ] Shared storage free of keys and repositories
[ ] Device lock screen enabled
[ ] OS and Termux updated
```

## Device-level controls

Termux cannot protect a compromised device. Rely on:

- A strong screen lock.
- Full-disk encryption (default on modern Android).
- OS updates.
- Play Protect or equivalent, and app review.
- Not rooting unless necessary; rooting weakens the platform security model.

## Reference

See `references/hardening-checklist.md` for the expanded checklist with commands
and verification steps.
