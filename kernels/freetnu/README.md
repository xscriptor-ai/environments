# FreeTNU dossier

Snapshot: 2026-12-18. Repo: https://github.com/tnuproject/freetnu · Package
repo: https://github.com/tnuproject/universev2 · License: BSD-2-Clause ·
Stars: 0 · Active (pushed 2026-12-18) · Release: 0.1.0 "Genesis" (0.2 in
development) · Architecture: x86_64 (Limine, BIOS/UEFI hybrid ISO).

## What it is

A Unix-like x86_64 kernel and base system written in Rust (`no_std`), **not**
a Linux ABI project: own base system — init `bootd`, login prompt, bash-like
shell `tsh`, full coreutils set, package manager `tpkg`, OTA updater
`tnu-update`, snapshots `tnusnap`, TUI installer `sysinstall`, WiFi/mail docs.
Boots from Limine BIOS/UEFI ISO; `make universe` clones `universev2` package
repo, `make iso`, `make run` (BIOS) or `run-uefi` (OVMF). Uses Linux build
tools (Zig cross C compiler for Limine/doomgeneric; pinned Limine v9.6.7).
Releases: ISO images + OTA bundles via GitHub Actions from `vX.Y.Z` tags.

## Desktop status (valuable gap analysis)

- **X11 works** with lightweight window managers (only `/dev/fb0` framebuffer
  + evdev; docs/x11.md).
- **KDE Plasma / SDDM on Wayland: not possible yet** (`docs/desktop-kde-wayland.md`).
  The doc lists exactly what is missing and why, in order:

| Needed | Used by | FreeTNU today |
|---|---|---|
| DRM/KMS `/dev/dri/card0` (modeset, dumb buffers, page flips, DRM master) | KWin, SDDM greeter | missing; only `/dev/fb0` |
| render node `/dev/dri/renderD128` + GBM (Mesa llvmpipe/GPU, KWin OpenGL) | Mesa, KWin | missing |
| evdev input devices | libinput | done |
| udev: sysfs input/drm + `NETLINK_KOBJECT_UEVENT` (or libudev-zero) | libinput, KWin, Solid | partial (static sysfs, no uevents) |
| seat/VT management (seatd or elogind; `VT_SETMODE`, `KDSKBMODE`) | KWin, SDDM | stubs only |
| `memfd_create` + file sealing | Wayland shared-memory buffers | sealing yes, memfd_create missing |
| `timerfd`, `signalfd`, `eventfd` | Qt, KWin, wayland-server | eventfd yes; timerfd/signalfd missing |
| `inotify` | KDE frameworks, Qt file watching | missing |
| AF_UNIX `SCM_RIGHTS`, `SO_PEERCRED` | Wayland protocol, D-Bus | done |
| threads, futexes, multi-core | Qt/KDE | yes, but single CPU (slow) |
| audio (PipeWire), NetworkManager | Plasma applets | none |

- Recommended first step (their doc): a `simpledrm`-style driver exposing the
  firmware framebuffer as KMS with dumb buffers so KWin can compose in
  software; then memfd/timerfd/signalfd/inotify, uevents, seat backend.
  Userland: Alpine Plasma 6 packages (~400 packages, 1.5 GB) with SDDM/KWin/
  Mesa/GBM/libinput/seatd/dbus/elogind/xwayland.

## Lessons for Kavrion

1. **Use this table as an audit script** for Kavrion: convert each row into
   an assertion in the generic Wayland smoke or a stock client test (DRM/KMS
   master/page flips, render node/GBM, udev uevents, seat/VT, memfd seals,
   timerfd/signalfd, inotify, AF_UNIX creds/fd passing, SMP/futex, audio/
   NetworkManager userspace).
2. `simpledrm`-style KMS driver is a cheap portable DRM backend candidate for
   QEMU/real firmware framebuffer (compare Kavrion's virtio-gpu 2D + GOP).
3. Shows X11-on-fbdev is much easier than Wayland; generic Wayland needs the
   DRM + session stack together — reinforces Kavrion's policy.
4. BSD-2-Clause is attribution-friendly/compatible; docs are high-value
   reference material (cite if reused).

## Sources

- https://github.com/tnuproject/freetnu
- `docs/desktop-kde-wayland.md`, `docs/x11.md`, `docs/testing.md`,
  `docs/wifi.md`, `docs/mail.md`, `docs/ota.md`
- https://github.com/tnuproject/universev2

## Source structure and patterns

Full map: [`../_shared/kernel-structures.md`](../_shared/kernel-structures.md); cross-kernel catalog: [`../_shared/design-patterns.md`](../_shared/design-patterns.md).

- Root + `kernel/src/{arch,drivers,fs,mm,net,proc,syscall}` (~94 files), `userland/`, `rootfs/{etc,home,root,usr,var}`, `boot/limine.conf`, `tools/{build_rootfs.py,ed25519.py,fetch_universe.py,ci/}`, `ROADMAP.md`.
- Patterns: own Unix-like base system with own package manager (`tpkg`), OTA updater, snapshots (`tnusnap`), TUI installer (`sysinstall`); Limine BIOS/UEFI ISO built on host; X11 works over fbdev+evdev; Plasma/Wayland gap doc as requirement table; Ed25519 tooling for OTA.
