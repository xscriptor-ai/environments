# Paths, Android model and execution rules

## Android UID and app sandbox

Termux is an ordinary Android application. Android assigns it:

- A private data directory: `/data/data/com.termux` (or
  `/data/user/0/com.termux`).
- A UID such as `u0_a160`. All Termux processes run as that UID.
- An SELinux domain for the app. Termux processes cannot act as system services.

The app's private directory is protected by DAC, SELinux MCS categories and (for
apps targeting API 30+) mount-namespace isolation. Other apps cannot read it
unless they share the `com.termux` UID (same signature), or the user grants
access through SAF or an intent API.

Consequences for scripts:

- `id -u` is a large app UID, not 0.
- `chown` to another user fails.
- `su` only works on a rooted device, and mixing root-owned files into `$PREFIX`
  or `$HOME` can break Termux because the app UID may lose access.
- proot's fake root is a UID remap; it does not grant Android privileges.

## Termux paths

| Path | Description |
|---|---|
| `/data/data/com.termux` | App private data directory. |
| `/data/data/com.termux/files` | Termux rootfs directory. |
| `/data/data/com.termux/files/home` | `$HOME`. |
| `/data/data/com.termux/files/usr` | `$PREFIX`; packages, config, logs, services. |
| `$PREFIX/bin` | Executables; combines `/bin`, `/sbin`, `/usr/bin`, `/usr/sbin`. |
| `$PREFIX/etc` | Configuration, including `apt` sources and `profile.d`. |
| `$PREFIX/lib` | Shared libraries and development files. |
| `$PREFIX/opt` | Side-loaded trees. |
| `$PREFIX/share` | Data and documentation. |
| `$PREFIX/tmp` | `$TMPDIR`; erased when the app restarts. |
| `$PREFIX/var` | Persistent variable data. |
| `$PREFIX/var/run` | PID files, sockets and lock files. |
| `$PREFIX/var/service` | runit service directories. |
| `$PREFIX/var/log/sv` | runit logs. |
| `$PREFIX/var/lib/proot-distro` | proot-distro runtime data. |
| `/sdcard`, `/storage/emulated/0` | Shared storage. |
| `~/storage` | Symlink farm created by `termux-setup-storage`. |

`$PREFIX` is not `/usr`. Hardcoded FHS paths are patched at package build time.
Do not add `/system/bin` or `/sbin` to `PATH`; doing so shadows Termux tools with
Android's toybox versions.

## Why Termux cannot be FHS-compliant

Android does not grant apps write access to `/bin`, `/lib`, `/usr`, `/etc` or
`/system`. Even with root, replacing those files can break Android and Termux.
The prefix exists to keep an isolated userland. Packages must not install
outside `$PREFIX`.

## Path length limits

Termux rootfs paths are long, and Linux interfaces assume a short root:

- UNIX domain socket paths are limited to about 108 bytes including the null
  terminator. Sockets live under `$PREFIX/var/run` or `$TMPDIR`.
- The `execve` shebang buffer is 128 bytes on Linux < 5.1 and 256 bytes on
  newer kernels. `termux-exec` raises the effective limit to about 340 bytes by
  reading the shebang itself.
- Absolute shebangs like `/data/data/com.termux/files/usr/bin/bash` already
  consume a large part of the limit.

Keep project directories shallow. Use `termux-fix-shebang` rather than editing
shebangs by hand.

## Executables and mounted storage

Shared storage is emulated and effectively `noexec`, even if a mount option
appears permissive. It also has poor support for symlinks and hard links and is
case-insensitive in practice for many paths. Do not:

- Run binaries from `/sdcard`.
- Put a proot rootfs or `$PREFIX` on shared storage.
- Use shared storage for git repositories that need executable hooks or
  symlinks.

Use `$HOME` or app-private storage for real work, and copy media to shared
storage only at the edges.

## `termux-exec` and `LD_PRELOAD`

Termux ships `termux-exec`, a `LD_PRELOAD` library that rewrites FHS paths during
`execve`. It makes many upstream scripts work without patching. It applies only
when `LD_PRELOAD` is present in the environment, which is true for normal Termux
shell sessions and false for:

- Commands launched by Termux:Boot, Termux:Widget or Termux:Tasker.
- `RUN_COMMAND` intents.
- Some plugin-driven executions.

Those contexts need absolute shebangs or a wrapper that loads the Termux
environment. `termux-fix-shebang` rewrites scripts to the prefix path.

## Android versions

- Android 7.0 is the minimum supported version for apps and packages.
- Android 10 introduced execution restrictions from writable app storage and
  restricted `/proc/net`.
- Android 11 introduced scoped storage and enforced SAF workflows.
- Android 12 introduced the phantom process killer.
- Android 12L and 13 expose a setting to disable phantom and excessive-CPU
  killing.
- Android 14 exposes a Developer options toggle, "Disable child process
  restrictions".

Android 5 and 6 are not supported for packages. The app may run from GitHub
builds without package updates, but this is a legacy path.

## Kernel and namespace limits

Without root or namespaces, Termux cannot:

- Mount filesystems.
- Create network or PID namespaces.
- Use `iptables` or `nftables` to manage the Android network stack.
- Load kernel modules.
- Use `systemd`, `cgroups` or container runtimes.
- Access most `/dev` nodes directly.

proot works around path and UID issues with `ptrace`, not namespaces, so it
cannot provide isolation. It is a compatibility layer.

## SELinux

SELinux enforces app domains. Rooted devices may set SELinux permissive to work
around restrictions, but that weakens the whole phone and can break file
contexts that Termux depends on. The supported path is to stay within the app
sandbox and use SAF, proot and Termux APIs.
