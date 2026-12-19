# OchraOS dossier

Snapshot: 2026-12-18. Repo: https://github.com/Kocurowy96/OchraOS · Site:
https://kocurowy96.github.io/OchraOS/ · License: mixed SPDX; kernel
**GPL-2.0-only** (repo metadata NOASSERTION; LICENSE per-file, kernel GPL-2.0-
only) · Stars: 2 · Active (pushed 2026-12-14) · Architecture: x86_64 (UEFI,
minimum x86-64-v2).

## What it is

A hobby OS written from scratch in Rust whose kernel speaks the Linux syscall
ABI, aiming at a beautiful/light/safe desktop: **Arch-based userspace**, an
own **Wayland compositor (OchraWM, Material 3 Expressive)**, and Wine/Proton
for Windows/Steam games. Status: **early development, stage 3 of 9** — boots
QEMU, runs BusyBox (musl), reads/writes NVMe and SATA disks; **no installer,
no graphics, no releases yet**.

## Design (docs/architecture.md, roadmap.md, security.md)

- **Framekernel** as in Asterinas: all low-level `unsafe` confined to one
  small crate (`ochra-frame`); rest of kernel safe Rust, CI-enforced.
- Security by default: SMEP, SMAP, UMIP, NX, W^X, KASLR from first boot;
  "Ochra Guard", USB protection, supply-chain plans.
- Built for **multicore from the start**: every CPU schedules tasks, no
  unsynchronised global state.
- Boot: Limine first; later own UEFI bootloader `ochra-boot` (Material 3
  Expressive look) speaking Limine protocol; dual boot via chain-loading
  `bootmgfw.efi`.
- **ABI target**: one Linux release, currently **Linux 6.12 (LTS)**. `uname`
  reports `sysname=Linux`, `release=6.12.0-ochra`, `version=OchraOS <kver>`,
  machine x86_64. This makes glibc version checks pass (Kavrion instead keeps
  Linux-compatible sysname and `0.1.0-kavrion` release + accepts benign
  old-kernel taint; compare tradeoffs).
- Syscalls not yet implemented return `ENOSYS` as Linux does for missing
  calls; target moves only when kernel implements what programs need.
- Filesystem plan: Linux FHS with merged `/usr` (as Arch) because Linux
  binaries hardcode paths. `/usr` EROFS image RO; `/etc` defaults + data
  partition; `/var` logs/caches/db/containers; `/home` data partition.
- Install modes: Stable A/B (EROFS system image + ext4 data, new image on
  other slot, automatic fallback; pacman in default Arch container with apps
  exported to menu), Classic ext4 writable `/` with pacman directly, Btrfs
  snapshots after stage 8. Flatpak every mode; apk/apt only in containers
  (`ochra-box`). Live ISO + installer (Try/Install).
- LinuxKPI-style driver compatibility layer at stage 8; planned hardware:
  ThinkPad T440p → ProDesk 600 G4/T460s → gaming laptop RTX 4060.
- Roadmap: stage 0–6 Arch rootfs; stage 6 graphics/session (Wayland
  compositor shows a window); stage 7 desktop apps (Wine, audio, USB,
  installer); stage 8 real hardware/GPU Steam with Proton.
- Test philosophy: every syscall has a small test whose output must match
  the host Linux; self-tests, crash reports, ABI comparison, QEMU runs.

## Lessons for Kavrion

1. **Closest twin in goals** (Rust framekernel + Linux ABI + Arch userspace +
   own Wayland compositor + Wine/Proton), but ~1 year behind Kavrion on
   actual desktop/boot/installer/ISO. Useful to compare decisions: TCB crate
   isolation, `uname`/ABI target approach, merged `/usr` FHS, A/B EROFS +
   ext4 mode, containerized pacman, per-syscall differential tests against
   Linux.
2. Their **ABI target release** trick (report 6.12 with suffix) avoids systemd
   `old-kernel` taint; Kavrion's owner explicitly chose identity
   `0.1.0-kavrion` and accepted the taint — do not change without owner
   decision.
3. **Per-syscall tests compared with host Linux** aligns with the
   differential harness recommended in `_shared/kavrion-adoption.md`.
4. License caution: kernel **GPL-2.0-only** is incompatible with
   GPL-3.0-only; Kavrion is GPL-3.0-**or-later**, which is compatible with
   GPL-2.0-only? (GPLv2-only code can be combined into GPLv3 projects only if
   the project is GPLv3-or-later and the GPLv2-only code is not; verify with
   counsel). Simplest: read designs, reimplement cleanly, don't copy files.
5. Follow their roadmap docs for what a staged path from BusyBox to Wayland
   looks like; Kavrion has already passed those stages in VM.

## Sources

- https://github.com/Kocurowy96/OchraOS
- `README.md`, `docs/architecture.md`, `docs/roadmap.md`, `docs/security.md`,
  `docs/decisions.md`, `CHANGELOG.md`
- https://kocurowy96.github.io/OchraOS/

## Source structure and patterns

Full map: [`../_shared/kernel-structures.md`](../_shared/kernel-structures.md); cross-kernel catalog: [`../_shared/design-patterns.md`](../_shared/design-patterns.md).

- Workspace: `frame/` (unsafe TCB crate `ochra-frame`: `src/{arch,mm}`), `kernel/` (`src/{block/{buffer,cache,crc32,file,gpt}, fs/{ext4,procfs,root,synthetic,sysfs,tmpfs}, selftest/{ext4,locks,root,storage}, syscall/{credentials,files,memory,mounts,names,paths,poll,process,signal,system}, tty/{pty,serial,termios}, vfs/{file,inode,page_cache,path,permission}}`), `fs/ext4` + fuzz, `journal/`, `userspace/`, `xtask/`, `LICENSES/` per-file SPDX, docs `architecture/decisions/ext4/memory/security/storage/vfs/roadmap`.
- Patterns: framekernel with single unsafe crate; per-file SPDX license headers; syscall split by concern; VFS split inode/page_cache/path/permission; in-kernel selftests; ext4 fuzz target; explicit decision log; A/B EROFS + ext4 plan, merged `/usr` Arch FHS; Linux 6.12 ABI target via `uname` suffix.
