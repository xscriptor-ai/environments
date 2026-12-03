---
name: termux-storage
description: Use when moving files between Termux and Android, granting storage access, using termux-setup-storage, shared storage and ~/storage symlinks, SAF/content URIs, termux-storage-get and termux-saf-* commands, scoped storage on Android 11+, or deciding where to keep projects, media, backups and proot containers.
---

# Skill: termux-storage

How storage works on Android and where to put each kind of file.

## Three storage domains

| Domain | Path | Characteristics |
|---|---|---|
| App-private | `/data/data/com.termux/...` | Fast, executable, supports symlinks, protected by the app sandbox. Use for `$PREFIX`, `$HOME`, git repositories and proot containers. |
| Shared | `/sdcard`, `/storage/emulated/0`, `~/storage/shared` | Visible to other apps, emulated, effectively `noexec`, poor symlink support, scoped on Android 11+. Use for media and documents. |
| Removable | `/mnt/media_rw`, adoptable storage | Depends on how the volume is formatted and mounted. Not reliable for execution or containers. |

## Granting access

```sh
termux-setup-storage
```

This requests the Android storage permission and creates symlinks under
`~/storage/`:

| Link | Target |
|---|---|
| `~/storage/shared` | `/sdcard` or `/storage/emulated/0` |
| `~/storage/downloads` | Download directory |
| `~/storage/dcim` | Camera directory |
| `~/storage/pictures` | Pictures |
| `~/storage/music` | Music |
| `~/storage/movies` | Movies |

On Android 11+, the permission dialog is for "Files and media" and may offer
"Allowed management of all files". If a permission is granted but access still
fails, revoke and re-grant, then restart Termux.

The permission can be changed later in Android Settings, Apps, Termux,
Permissions. Revoking it does not delete the symlinks but they stop resolving.

## What not to put on shared storage

- Executables and scripts you intend to run: shared storage is mounted in a way
  that prevents execution for apps.
- Symlinks and hard links: the emulated filesystem does not preserve them
  reliably.
- A proot rootfs or `$PREFIX`: slow, noexec, and unsafe.
- Git repositories with executable hooks.
- SSH private keys or other secrets: other apps with storage access can read
  them.

Put media and exported documents there; keep working data in `$HOME`.

## Android 11+ scoped storage

Android 11 restricted broad access to shared storage. Apps use:

- Media collections (images, video, audio) through MediaStore.
- The Storage Access Framework (SAF) for documents and arbitrary files.
- App-specific directories on external storage, which are removed on uninstall.

Termux targets API 28 for compatibility with its own storage model, which is why
`termux-setup-storage` still creates broad links, but Android still applies
scoped-storage rules to other apps. Files under `Android/data` and
`Android/obb` are generally not reachable from Termux.

## SAF from the shell

Termux:API provides SAF helpers:

| Command | Purpose |
|---|---|
| `termux-storage-get` | Ask the user to pick a file and copy it to a destination. |
| `termux-saf-ls` | List a directory via a content URI. |
| `termux-saf-stat` | Stat a document. |
| `termux-saf-read` | Read a document. |
| `termux-saf-write` | Write to a document. |
| `termux-saf-mkdir` | Create a directory. |
| `termux-saf-rm` | Remove a document. |
| `termux-saf-create` | Create a document. |
| `termux-saf-dirs` | List standard directories. |
| `termux-saf-managedir` | Manage a directory tree. |

Typical use:

```sh
termux-storage-get ~/incoming.pdf
termux-saf-read content://com.android.externalstorage.documents/document/primary%3ADocuments%2Fnotes.txt
```

These require the Termux:API app and its permissions.

## Opening and sharing files

```sh
termux-open file.pdf
termux-open-url https://example.com
termux-share -a send file.zip
```

`termux-open` hands the file to an Android app via a content URI. The target app
must be able to read it; Termux provides a file provider for `$HOME`, but
`$PREFIX` is not exposed to other apps.

## Backups

- `termux-backup` archives only `$PREFIX`.
- Back up `$HOME` separately:
  `tar -C "$HOME" -cJf ~/termux-home.tar.xz .`
- Back up proot containers with `proot-distro backup`.
- Store backups in app-private storage first; copy to shared storage or another
  device afterwards.
- Encrypt backups that contain secrets before copying them off-device.

## File execution restrictions

Android disallows executing files from writable app home directories on
Android 10+ for apps targeting new SDK levels, and shared storage is not
executable. Termux works because it targets API 28 and installs executables
under `$PREFIX`, which is part of the app's private data. Do not move binaries
out of the prefix and expect them to run.

## External SD cards

Adoptable storage can hold data, but performance and mount semantics vary. Avoid
putting `$PREFIX`, `$HOME` or proot containers on removable media. If a
container must live on an SD card, expect slow I/O and possible permission
problems.

## Space management

```sh
df -h "$HOME"
du -sh "$HOME"/* | sort -h
du -sh "$PREFIX"/var/lib/proot-distro/*
pkg clean
proot-distro clear-cache
```

Android deletes app cache aggressively when storage is low. Keep free space
above the low-storage threshold before large upgrades or container installs.
