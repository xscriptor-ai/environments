---
name: termux
description: Use when working inside Termux on Android: understanding the app sandbox, prefix and home paths, plugin apps, termux-tools commands, wake locks, termux.properties, execution and shebang rules, backup, and the practical differences from a normal Linux distribution. Entry point for all Termux work; points to the focused termux-* and proot-distro skills.
---

# Skill: termux

Orientation for the Termux platform: what it is, where files live, which tools
ship with it, and which Linux assumptions do not hold. Read this before any
other Termux skill.

Baseline: Termux app **v0.118.3** stable and **v0.119.0-beta.3** beta, Android 7
or newer. Termux packages and proot-distro are rolling; check `pkg list-installed`
and `proot-distro --version` on the device.

## What Termux is

Termux is an Android terminal emulator plus a package ecosystem. It is not a
distribution, does not replace Android, and does not require root. The app
installs a bootstrap into a private directory and runs every process under the
Android app UID assigned at installation time.

Implications:

- The only writable system-like tree is the Termux prefix.
- There is no `systemd`, `OpenRC`, `launchd` or init. Services are supervised by
  `termux-services` (runit) or started as ordinary background processes.
- There is no real `root`. `su` works only on a rooted device; inside proot,
  UID 0 is faked and privileged syscalls fail.
- Kernel modules, custom network namespaces, cgroup control and raw device
  access are unavailable.
- Android may kill background processes (see the phantom process killer in
  `termux-troubleshooting`).

## Installation and sources

Install Termux from **F-Droid** or the official **GitHub releases**. Google Play
builds are deprecated and missing functionality.

Every Termux app and plugin shares the `com.termux` signing identity. All of them
must come from the same source:

- F-Droid builds are signed with the F-Droid key.
- GitHub builds are signed with a public test key.
- Mixing sources fails with `INSTALL_FAILED_UPDATE_INCOMPATIBLE`,
  `INSTALL_FAILED_SHARED_USER_INCOMPATIBLE` or "signatures do not match".

To switch sources, uninstall Termux and every plugin, then reinstall all of them
from the new source. Back up first.

The APK itself is not the environment. On first launch Termux extracts a
bootstrap of packages; that bootstrap is what provides `bash`, `pkg` and
`termux-tools`. An internet connection is needed for the first `pkg update` if
the bootstrap does not include current metadata.

## Plugin apps

| Plugin | Purpose | Required companion package |
|---|---|---|
| Termux:API | Android hardware and UI APIs | `termux-api` |
| Termux:Boot | Run scripts at boot | none |
| Termux:Float | Floating terminal window | none |
| Termux:Styling | Fonts and colors | none |
| Termux:Tasker | Tasker and plugin-host integration | none |
| Termux:Widget | Launcher shortcuts and widgets | none |
| Termux:X11 | X server display | `termux-x11-nightly` |

The API, Boot, Tasker and Widget plugins do not execute commands themselves;
they send intents to the Termux app. That means their scripts run in a reduced
environment and need absolute Termux shebangs (see below).

## First commands

```sh
pkg update -y && pkg upgrade -y
termux-setup-storage
termux-info
termux-wake-lock
```

- `pkg` is the recommended wrapper over `apt`.
- `termux-setup-storage` asks Android for storage permission and creates
  `~/storage/` symlinks.
- `termux-info` prints version, architecture, prefix and active mirrors.
- `termux-wake-lock` takes an Android wake lock so the CPU and network stay
  alive; `termux-wake-unlock` releases it. The lock is per app, not per shell.

## Paths that matter

| Path | Meaning |
|---|---|
| `$PREFIX` | `/data/data/com.termux/files/usr`; the package tree. |
| `$HOME` | `/data/data/com.termux/files/home`; user files. |
| `$TMPDIR` | `$PREFIX/tmp`; wiped when the Termux app restarts. |
| `~/storage/shared` | `/sdcard` or `/storage/emulated/0`, shared storage. |
| `$PREFIX/var/service` | runit service definitions. |
| `$PREFIX/var/log/sv` | runit service logs. |
| `$PREFIX/var/lib/proot-distro` | proot-distro containers and cache. |
| `~/.termux/boot` | Termux:Boot scripts. |
| `~/.termux/tasker` | Termux:Tasker scripts. |
| `~/.shortcuts` | Termux:Widget foreground scripts. |
| `~/.shortcuts/tasks` | Termux:Widget background scripts. |

Do not confuse `$PREFIX` with `/usr`. Termux never installs into the Android
`/usr`, and Android's `/bin`, `/sbin` and `/system/bin` must not be added to
`PATH` ahead of Termux tools.

## Execution and shebangs

Termux is an app inside Android. Scripts that start with `#!/bin/bash` fail
because Android has no `/bin/bash`. Use the Termux path:

```sh
#!/data/data/com.termux/files/usr/bin/bash
```

or fix an existing file:

```sh
termux-fix-shebang script.sh
```

`termux-exec` uses `LD_PRELOAD` to rewrite common `/bin` and `/usr/bin` lookups
inside Termux-managed shells. It does not apply to external plugin launches or
`RUN_COMMAND` intents because `LD_PRELOAD` is not loaded there. Absolute
shebangs are the portable answer.

The Termux filesystem path is long; UNIX sockets and shebangs have length
limits. Keep deep project paths short, and rely on `termux-exec` for the raised
shebang limit.

## Shell and configuration

- Default shell is `bash`; `chsh` can change the login shell to another
  installed shell.
- `~/.termux/termux.properties` configures the app (for example
  `allow-external-apps=true`, extra keys, cursor, bell). After editing, run
  `termux-reload-settings` or restart the app.
- `termux.properties` is read by plugins too; `allow-external-apps=true` lets
  Tasker and `RUN_COMMAND` execute paths outside `~/.termux/tasker`, and is a
  security-relevant setting.
- Environment variables persist through `~/.bashrc`, `~/.profile` and
  `$PREFIX/etc/profile.d/`. Do not put secrets in world-readable files.

## Services

There is no init system. Install `termux-services` for runit:

```sh
pkg install termux-services
# restart the shell so service-daemon starts
sv-enable sshd
sv status sshd
```

See `termux-services` for authoring service directories and logs.

## Storage and backups

- Shared storage is for user documents and media, not executables, symlinks or
  a proot rootfs.
- `termux-backup` archives **only `$PREFIX`**; it does not back up `$HOME`.
  Back up `$HOME` separately with `tar`.
- `termux-restore` replaces the prefix and is destructive.
- Proot containers need `proot-distro backup`.
- See `termux-storage` and `termux-security`.

## Differences from Linux to state up front

1. No root, no setuid, no FHS.
2. No systemd or other init.
3. Android storage rules, SAF and scoped storage.
4. Single UID; all files owned by the app UID.
5. Processes can be killed by Android at any time.
6. No kernel modules, iptables, raw devices or namespaces.
7. `/proc/net` and some kernel interfaces are restricted.
8. Package builds are cross-compiled against Android's bionic libc, not glibc.
9. External storage is not executable and is poor for symlinks.
10. The device may be 32-bit or 64-bit; packages are architecture-specific.

## Plugins and tools reference

See `references/plugins-and-tools.md` for the plugin matrix, `termux-tools`
commands, wake-lock semantics, boot and widget directories, and the
`RUN_COMMAND` contract.

See `references/paths-and-android.md` for the filesystem layout, Android UID and
SELinux model, storage boundaries, process limits and execution restrictions.

## Related skills

- `termux-packages`: repositories, mirrors, TUR and building `.deb` files.
- `termux-storage`: shared storage and SAF.
- `termux-services`: runit supervision.
- `termux-api`: Android APIs from the shell.
- `termux-x11` and `termux-desktop`: graphical sessions.
- `proot-distro` and `proot-distro-images`: rootless Linux containers.
- `termux-networking`, `termux-development`, `termux-automation`,
  `termux-troubleshooting`, `termux-security`.
