# Asterinas dossier

> Snapshot: 2026-12-18. Shared context: [`_shared/matrix.md`](../_shared/matrix.md), [`_shared/kavrion-adoption.md`](../_shared/kavrion-adoption.md).

# 06 — Asterinas deep dive

Repo: https://github.com/asterinas/asterinas · Book:
https://asterinas.github.io/book/ · License: MPL-2.0 · Stars 2026-12-18:
5,218 · Latest release 0.19.0 (2026-10-13), main active (pushed 2026-12-18).

## Why it matters for Kavrion

Asterinas is the most mature open **framekernel** written in Rust with Linux
ABI compatibility, and its architecture (OSTD unsafe TCB + safe Rust kernel)
is the model Kavrion explicitly adopted in `03-arquitectura.md` / ADR-0002.
It has crossed the same milestones Kavrion faces (DRM/KMS, mount API,
overlayfs, distro integration, self-hosting) and its choices are a direct
comparison point.

## Architecture

- **Framekernel**: monolithic kernel performance with microkernel-inspired
  intra-kernel privilege separation; unsafe Rust confined to a small auditable
  framework **OSTD**; rest of kernel (including device drivers) in safe Rust;
  TCB ~14% of codebase in the USENIX ATC'25 paper ("ASTERINAS: A Linux
  ABI-Compatible, Rust-Based Framekernel OS with a Minimized TCB").
- **OSDK**: toolkit to build/run/test Rust kernels and components; powered by
  OSTD; `ktest` unit test framework; Docker dev image (`asterinas/dev:0.19.0-...`)
  and Nix flake/dev shell.
- Deployment architectures: x86-64 Tier 1, Intel TDX Tier 2, ARM64 Tier 2,
  RISC-V 64 Tier 2, LoongArch 64 Tier 3. 250k+ lines, ~200k Rust, 100+
  contributors, 240+ Linux syscalls.
- **CortenMM**: CPU-scalable memory management subsystem (paper at SOSP'25).
- **aster-device** (0.19): Rust-native device model — typed buses/classes/
  drivers/devices (`Driver<B>`, `BusDevice<B>`, `ClassDevice<C>`,
  `ClassObserver<C>`, typed sysfs `Attr<D>`), one call registers device →
  driver matching/probe → `/sys` entries + devtmpfs node. Linux driver-core
  analogue in safe Rust with type-level guarantees; no downcasts.

## Graphics: aster-drm (0.19.0)

- New `aster-drm` component: DRM core, `/dev/dri` nodes, **GEM dumb buffers**
  (CPU-drawn framebuffers user space can `mmap`), **KMS** objects (CRTC/
  encoder/connector/plane/framebuffer) to configure the display.
- Asterinas NixOS runs **Xorg with standard `modesetting` driver** + Mesa
  software OpenGL (instead of legacy fbdev); demo shows 3D games running.
- Relevant PRs/issues: #1807 virtio-gpu driver (closed 2025), #2938 GPU
  subsystem/initial DRM/KMS tracking, #3126 introduce DRM subsystem/migrate
  from fbdev, #3787/#3925/#3888/#3941 DRM core/GEM dumb/KMS, #4070 **Wayland
  support** (open, 2026-10-24: asks for native Wayland sessions on Asterinas
  NixOS, notes desktop remains Xorg-based; maintainers/community suggest
  COSMIC/XWayland; "no idea" on implementation), **PR #4518** dma-buf + DRM
  PRIME (`PRIME_HANDLE_TO_FD`/`FD_TO_HANDLE`, dma-buf shared mappings) open
  2026-12-17 as foundation for `linux-dmabuf`/EGL sharing.
- So: **Asterinas has DRM/KMS + Xorg/Mesa, Wayland is still not there**
  (as of 2026-12-18) — Kavrion's generic Wayland smoke is ahead in that
  specific sense, but Asterinas's DRM/device-model implementation is more
  mature.

## Other 0.19.0 features (selection relevant to Kavrion)

- Overlayfs reimplemented (doubled xfstests cases), mount propagation
  (shared/slave/private/unbindable), new mount API (`fsopen` family),
  matured virtio-fs (mmap, O_DIRECT, rename, symlinks, faster multi-page IO,
  xfstests in CI).
- PVH boot (QEMU/Cloud Hypervisor/Firecracker), Firecracker guest kernel,
  TDX boot parallelization, hypervisor support in OSTD (Intel VMX lifecycle,
  VMCS, EPT guest memory, guest CPU state, VM exits; ~2k lines unsafe in
  OSTD virtualization module; RFC-0003).
- AArch64 port: GICv3, generic timer, PL031 RTC, PL011 UART, virtio-mmio,
  BusyBox + vDSO; Arm hosts for Docker/Nix dev.
- **AsterNixOS**: experimental NixOS-based distribution; self-hosted build
  of Asterinas on Asterinas NixOS (Nix, Cargo, rustc, QEMU in guest; nested
  QEMU); ISO installer available; community project, not official NixOS.
- `aster-code-review` agent skill: 81 coding guidelines, 5 reviewer personas,
  benchmark of 58 problems/138 defects from project history — a useful
  pattern for Kavrion review agents/rules.
- License: MPL-2.0 (file-level copyleft; compatible reuse with care, keep
  notices); some components more permissive (`.licenserc.yaml`).

## Comparison with Kavrion (as of 2026-12-17)

| Aspect | Asterinas 0.19 | Kavrion snapshot |
|---|---|---|
| Architecture | Framekernel via OSTD/OSDK | Framekernel-inspired, `unsafe` in `kernel-core`/arch, workspace of crates |
| Boot | UEFI/PVH, Firecracker, TDX | own UEFI stub (`uefi` vendored), initramfs, KBI + systemd-boot |
| Distro | AsterNixOS (NixOS) | X Linux: Arch packages via xpm, policy, xinstall, ISO profile |
| Syscalls | 240+ | broad Linux ABI subset driven by systemd/Arch/xpm validation; many smokes |
| DRM | `aster-drm` DRM core/GEM dumb/KMS + Xorg modesetting/Mesa | DRM/KMS + virtio-gpu 2D + evdev; Mesa llvmpipe; generic Wayland smoke green |
| Wayland | Not yet (#4070 open; dma-buf PR open) | Generic Wayland session smoke (`logind`/`seat`/`weston-headless`/`wl_shm`) green without shims |
| Mount/FS | overlayfs, mount propagation, new mount API, virtio-fs, xfstests | ext4 RW no journal, tmpfs/devfs/proc/sysfs/cgroup2/overlay/9p, new mount API partial, UTS+mnt namespaces |
| Device model | `aster-device` typed buses/classes/attrs | `kernel-drivers` + sysfs/uevent/devtmpfs; less typed model |
| Modules | no Linux modules | KMA own module ABI + loader (M3) |
| Isolation | guest kernel for Kata/Firecracker, TDX | sandbox: namespaces/seccomp/file caps/VFS perms; TPM/Secure Boot QEMU |
| Tooling | OSDK, Docker/Nix dev env, ktest, CI | xtask, local smokes, workspace tests, xinstall E2E, no remote CI |

## Adoptable ideas for Kavrion

1. **Typed device model** (aster-device): encode bus/class/device type
   relations and typed sysfs attributes to eliminate downcasts and wrong-class
   attributes; could fit `kernel-drivers`/sysfs over time.
2. **dma-buf/DRM PRIME design** (PR #4518): when moving beyond software
   Wayland, shared buffer fds through Unix sockets + `linux-dmabuf`/EGL.
3. **Mount propagation + overlayfs/xfstests** experience for container/systemd
   sandbox features; Kavrion's overlay and mount API can borrow test strategy.
4. **Self-hosting as milestone** (build kernel in guest/nested QEMU) — strong
   test for ABI completeness; Ferrix and Asterinas both use it.
5. **Code review guideline/persona benchmark** practice for agent workflows.
6. **PVH/Firecracker support** could be a cheap alternate boot path later
   (Kavrion has UEFI now; kernel-boot abstraction exists).
7. Careful with OSDK/OSTD: Kavrion has no external crates rule and its own
   architecture; borrow concepts, not dependencies.

## Source structure and patterns

Full map: [`../_shared/kernel-structures.md`](../_shared/kernel-structures.md); cross-kernel catalog: [`../_shared/design-patterns.md`](../_shared/design-patterns.md).

- Workspace: `kernel/{core,comps,libs,src}`, `distro/{aster_nixos_installer,etc_nixos,iso_image,nixpkgs.nix}`, `book/src`, `.agents/skills` (57 files) + `aster-code-review`, `Components.toml`, `OSDK.toml`.
- `kernel/core/src`: `arch/{x86,arm,riscv,loongarch}`, `device/{evdev,fb,mem,misc,model,pty,registry,tty}`, `driver/`, `events/{epoll,observer,subject,io_events}`, `fs/{fs_impls (164), vfs, file, pipe, initramfs, rootfs}`, `ipc/`, `net/{socket (103), route, iface}`, `process/{credentials,namespace,posix_thread,process,process_vm,program_loader,signal,...}`.
- `kernel/comps`: `drm` (32), `i8042`, `simpledrm`, `uart`. `kernel/libs` (~20 crates): `aster-bigtcp`, `aster-fuse`, `aster-rights` + `aster-rights-proc`, `aster-util`, `comp-sys`, `dma-pool`, `keyable-arc`, `ring-buffer`, `sparse-id-alloc`, `typeflags` + `typeflags-util`, `xarray`, etc.
- Patterns: framekernel OSTD (unsafe TCB, safe services) with soundness/expressiveness/minimalism/efficiency requirements; typed `aster-device` model (`Driver<B>`, `BusDevice<B>`, `ClassDevice<C>`, `ClassObserver<C>`, `Attr<D>`); observer/subject events layer; rights macros crate; OSDK build/test toolkit (`ktest`); `aster-code-review` skill (81 guidelines, 5 reviewer personas, 58-problem benchmark); NixOS-based distro and installer; 4 architectures Tiered; modern mount API/overlayfs/virtio-fs tested with xfstests.
