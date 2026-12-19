# StarryOS dossier

Snapshot: 2026-12-18. Repo: https://github.com/Starry-OS/StarryOS · License:
Apache-2.0 · Stars: 65 · Last push 2026-05-28 · Architectures: RISC-V 64,
LoongArch64, AArch64; x86_64 work in progress.

## What it is

"An experimental monolithic OS based on ArceOS": Rust kernel assembled from
ArceOS/Starry component crates; org also hosts `starry-process`,
`starry-signal`, `starry-vm`, etc. (per-subsystem crates). Alpine rootfs
(prebuilt rootfs images downloaded by `make rootfs` per arch); musl cross
toolchain; Docker build image (`ghcr.io/arceos-org/arceos-build`); `make build`
/ `make run ARCH=riscv64|loongarch64`; rootfs disk persists between runs.

## Graphics / desktop

- Documented GUI path is **X11** (`docs/x11.md`): run with
  `make run ARCH=riscv64 GRAPHIC=y INPUT=y`, then inside:
  `apk add xorg-server xf86-video-fbdev xf86-input-evdev`, start `X &`,
  `export DISPLAY=:0`, run `xcalc` or `dwm`.
- Uses Xorg fbdev + evdev drivers (framebuffer console + input events), not
  DRM/KMS or Wayland. No Wayland documentation found at snapshot.
- Note `arceos-org/starry-next` (13 stars, last push 2025-05) is the older
  monolithic kernel based on ArceOS; superseded by Starry-OS/StarryOS.

## Lessons for Kavrion

- **Component crates by subsystem** (process/signal/vm/fs) mirrors Kavrion's
  `kernel-*` repo split; useful reference for crate boundaries and APIs.
- fbdev+evdev X11 path is a useful fallback/compat smoke for Kavrion
  (keeps X11 legacy apps working without DRM atomic complexity), though
  Kavrion's DRM/KMS + Wayland path is ahead.
- Alpine rootfs image workflow + persistent disk between QEMU runs is a
  simple lab pattern.
- Apache-2.0 license is GPLv3-compatible; include NOTICE/attribution if code
  is ever reused.

## Sources

- https://github.com/Starry-OS/StarryOS
- `docs/x11.md`, `README.md`
- https://github.com/arceos-org/starry-next
- Org component repos: https://github.com/orgs/Starry-OS/repositories

## Source structure and patterns

Full map: [`../_shared/kernel-structures.md`](../_shared/kernel-structures.md); cross-kernel catalog: [`../_shared/design-patterns.md`](../_shared/design-patterns.md).

- Root + `kernel/` crate + `make/{Makefile,build,cargo,config,deps,features,platform,qemu}.mk` + `scripts/{ci-test.py,test.sh,flash.sh}` + `src/{main.rs,init.sh}` + `docs/x11.md`.
- `kernel/src/{config,file,mm,pseudofs,syscall (47 files),task}`; subsystem crates in org (`starry-process`, `starry-signal`, `starry-vm`, ...); ArceOS components underneath; Alpine rootfs and musl cross toolchain; `make rootfs/build/run ARCH=... GRAPHIC=y INPUT=y`.
- Patterns: thin kernel crate over ArceOS component crates; syscall split per file; Makefile feature/platform matrix; X11 via Xorg fbdev+evdev drivers; persistent Alpine rootfs disk across QEMU runs.
