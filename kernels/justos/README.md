# justOS dossier

Snapshot: 2026-12-18. Repo: https://github.com/justapps-it/justOS · Site:
https://justos.dev · License: GPL-3.0 (or later) · Stars: 59 · Active (pushed
2026-12-18) · Architecture: x86_64.

## What it is

A from-scratch desktop OS written in Rust by two Italian students with
explicit AI assistance (README discloses AI wrote much of the code; design/
graphics hand-made): own bootloader, kernel, JustFS filesystem, drivers, own
CPU-drawn desktop/UI, system apps, own language `justScript` apps. Works:
BIOS/UEFI/Secure Boot boot, desktop and system apps, USB sticks and Windows
disks, Firefox, Linux programs from the Store (LibreOffice, GIMP, Audacity,
Blender), Wine (Word/Excel from Microsoft 365), A/B updates with automatic
rollback, installation alongside Windows. Partly: Windows programs, Bluetooth,
touch screens, multiple monitors. Not yet: graphics acceleration (CPU
rendering only); most drivers tested in QEMU.

## Linux ABI and userland

- Loads Linux x86_64 ELF directly in ring 3 in its own address space; serves
  Linux syscalls by translating requests to justOS calls ("same idea as
  Wine/WSL, in small; no Linux/Microsoft code copied": System V Linux ABI,
  x64 calling convention, Win system DLLs written clean-room).
- Dynamic glibc binaries supported (loads `/lib64/ld-linux-x86-64.so.2`,
  ld.so finds program in auxv, maps shared libs with `mmap`) as well as static
  musl/Go/Rust binaries.
- Debian packages unpacked to a system volume in Debian layout (`/usr`,
  symlinks `/bin`, `/sbin`, `/lib`, `/lib64` inside `/usr`; JustFS supports
  symlinks): `libc6` glibc 2.41 + locales, `libwayland-client0`,
  `libxkbcommon0`, GTK3, Firefox, `dpkg`/`tar`/`coreutils`/`diffutils`/`grep`/
  `sed`, Wine packages. Tooling `tools/linux/debroot.py` downloads Debian
  packages with SHA-256 index verification and extracts to
  `build/winelinux` / `build/linux` (`make WINE=0` without Wine); `LINUX_PKGS`
  in Makefile; live CD omits the Debian tree to save space.
- Kernel compat code: `system/kernel/src/linux/{calls,mm,fd,drm,inotify,
  itimer,binder,ashmem}.rs` etc.; scripts/linux tests cover ashmem, binder,
  avx, bindmount, dyn, fdtimer, go, jobctl, locale, mapshared, mremap,
  mtexec, pimutex, preadv, pvm, rust, threads-net, wl-test.

## Wayland / graphics

- Own desktop is **not** Wayland-native (CPU-drawn GUI); it provides Linux
  DRM compatibility (`system/kernel/src/linux/drm.rs`) and Wayland client
  compatibility for Linux programs with windows.
- `scripts/test-wayland.sh` is a strong test pattern: builds
  `scripts/linux/wl-test.c` against Debian `libwayland-client`,
  `libxkbcommon` and wayland-protocols (xdg-shell + xdg-decoration generated
  by `wayland-scanner`), installs the binary into the justOS image
  (`justtool fs put`), boots the GUI, drives setup/clicks/right-click popup/
  Italian-layout typing/fullscreen via screenshots, and verifies client log
  lines and screenshot colours (green window, magenta subsurface) — fully
  automated Wayland client conformance independent of any compositor.
- Known: graphics acceleration not yet; everything CPU-rendered.

## Build / test

Requires Rust (`rustup`), `nasm`, `qemu-system-x86_64`:
`make` builds `build/justos.img`; `make run` boots QEMU; `make check` runs
library tests. Technical docs in Italian under `docs/` (start
`docs/architettura.md`, `docs/compat.md`).

## Lessons for Kavrion

1. **Stock Wayland client smoke pattern** (libwayland-client + libxkbcommon +
   xdg-shell, patterned wl_shm window, log + pixel checks) is directly
   reusable as a generic Kavrion smoke addition; no compositor coupling.
2. Debian package extraction tooling shows how another OS builds a lab rootfs
   from stock distro packages; Kavrion already has Arch/xpm offline repo
   (`cache/offline-repo`) and xpm, so borrow the test approach rather than
   the tooling.
3. Their `docs/compat.md` table of what Linux programs see (memfd/sealing,
   shm_open, MAP_SHARED, AF_UNIX fd passing, etc.) is a useful checklist
   cross-reference for `_shared/wayland-kernel-requirements.md`.
4. GPL-3.0-or-later is compatible with Kavrion's GPL-3.0-or-later side;
   commercial dual-license reuse needs separate consideration. Do not copy
   code without checking.

## Sources

- https://github.com/justapps-it/justOS
- `docs/architettura.md`, `docs/compat.md`, `scripts/test-wayland.sh`,
  `scripts/linux/wl-test.c`, `system/kernel/src/linux/drm.rs`
- https://justos.dev

## Source structure and patterns

Full map: [`../_shared/kernel-structures.md`](../_shared/kernel-structures.md); cross-kernel catalog: [`../_shared/design-patterns.md`](../_shared/design-patterns.md).

- `boot/{bios,uefi}`, `system/{kernel,drivers,libs,apps,store,linux}`, `apps/`, `rootfs/{etc,home,store,system,usr}`, `scripts/linux/*` ABI tests + `test-wayland.sh`, `tools/{justtool,linux/debroot.py}`, `docs/{architettura,compat,gui,driver,design}`.
- `system/kernel/src`: `arch/{apic,cpu,gdt,idt,pic,pit,smp,syscall}`, `acpi/{aml,ec,gpe,i2c,power,sleep}`, `bt/*`, `console/*`, `dev/*`, `driver/{api,elf}`, `fs`, `gui/{apps,desktop,...}`, `linux/{calls,mm,fd,drm,inotify,itimer,binder,ashmem,...}`, `sysupdate`.
- `system/drivers/*`: 30+ independent crates (virtio*, nvme, ahci/ata, e1000/igb/rtl*, iwlwifi, rtw8852be, usb*, audio, display). `system/libs` (259 files), `system/apps`, `rootfs` built from Debian packages via `tools/linux/debroot.py`.
- Patterns: dual BIOS/UEFI loaders producing identical `#[repr(C)] BootInfo` (mirrored in asm); A/B 24 MiB system slots with SHA-256 headers, `BOOT.CTL` selector and fallback; **boot pack** read-only JustFS volume exporting boot-time drivers as normal processes so kernel needs no disk driver for root; Linux ABI translation isolated in `linux/*` with per-feature test binaries; own CPU-drawn GUI; `justtool` image/iso/fs tooling.
