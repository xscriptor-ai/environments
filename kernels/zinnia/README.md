# Zinnia dossier

> Snapshot: 2026-12-18. Shared context: [`_shared/matrix.md`](../_shared/matrix.md), [`_shared/wayland-kernel-requirements.md`](../_shared/wayland-kernel-requirements.md).

# 05 — Zinnia deep dive

Site: https://zinnia-os.org · Repo: https://github.com/zinnia-os/zinnia ·
Bootstrap: https://github.com/zinnia-os/bootstrap · Author: Marvin Friedrich ·
License: BSD-3-Clause · Stars 2026-12-18: 388 · Started 2024.

## Clarification: what Zinnia is and is not

- Zinnia is an independent hobby kernel project, **not a Kavrion project**.
- It is a modular, general-purpose, 64-bit Unix-like kernel for a wide range
  of devices; boots from any UEFI x86_64 system; supports many real machines;
  aarch64 and riscv64 were planned (riscv64 port was partially defunct in the
  Rust codebase).
- The **Rust version lives on the `main` branch**: a modular kernel written
  in Rust that implements most POSIX interfaces plus BSD/Linux extensions
  (epoll, timerfd) and DRM + evdev drivers. This allowed "a somewhat modern
  desktop using Wayland and X11 sessions": screenshots show **Weston in QEMU**
  and **XFCE in QEMU and on a real ThinkPad E14 G7**.
- On **2026-10-21** the author published "Rewriting" announcing the entire
  codebase is being ported to **C23** on the `rewrite` branch (now default UI
  view), preserving userspace ABI (and hopefully API) compatibility with the
  Rust version. So current development is C, while the Rust branch remains
  the Rust implementation and the subject of this deep dive.

## Rust architecture (from `main` tree + bootstrap)

Kernel (`kernel/`):
- `kernel/src/syscall/{mod,numbers,memory,process,signal,socket,system,vfs,module}.rs`
  — POSIX + Linux/BSD extensions incl. epoll, timerfd.
- `kernel/src/device/drm/{mod,modes,object,plainfb}.rs` (~59k lines in
  `mod.rs`!) — DRM/KMS core + plain framebuffer driver; `kernel/src/uapi/drm/
  {mod,virtgpu}.rs` — DRM uapi and virtio-gpu definitions.
- `kernel/src/device/input/mod.rs` — input subsystem (evdev).
- `kernel/src/device/fbcon/` — framebuffer console with font, parser, ANSI
  term, unicode, color tables.
- `kernel/src/device/{acpi,block,dt,memfiles,mod,net,...}` — device core:
  ACPI MCFG/uACPI bindings, block layer (`bio`, `gpt`, `partition`, `ram`),
  device tree, memfiles; `kernel/src/arch/x86_64` (APIC, GDT, IDT, hpet,
  PS/2, rtc, serial, SMP, tsc, fred, virt) and `arch/riscv64` (SBI, virt).
- `kernel/src/boot/{initgraph,limine,mod}.rs` — Limine boot protocol and
  initgraph; `kernel/src/module.rs` + `syscall/module.rs` + drivers linked by
  `drivers/module.ld`: **most drivers are ELF shared libraries loaded and
  linked at boot from an initrd**, like Linux modules — this is how modular
  drivers work (NVMe, virtio_blk, ext2, e1000/igc, virtio_net, xhci,
  virtio_gpu are separate driver crates under `drivers/`).
- `kernel/src/{clock,cmdline,kmsg,sched,vfs,exec,...}`; drivers as crates:
  `drivers/block/{nvme,virtio_blk}`, `drivers/fs/ext2`,
  `drivers/net/{igc,virtio_net}`, `drivers/usb/xhci`,
  `drivers/video/virtio_gpu`, `drivers/common/virtio`.

Bootstrap/distro (`zinnia-os/bootstrap`):
- Builds a fully bootable distribution for the Zinnia kernel, including ports
  of popular programs/tools. Package system resembles **Void Linux xbps**
  (build deps for xbps; `jinx` init; packages recipes; prebuilt packages from
  Buildbot; `jinx download '*'`, `jinx build`, `jinx install -f sysroot`).
  Target packages include Weston/XFCE-era desktop stack enabling Wayland and
  X11 sessions; `make` builds a small subset and creates `zinnia.img`;
  `scripts/vm-util.py run [--live]` runs QEMU with OVMF; live install medium
  exists (`zinnia-live.img` + blank target).
- `make remake-kernel image` fast iteration; GDB stub/KVM-off debugging with
  CodeLLDB `launch.json`.

## Why Zinnia matters as evidence

- Proves a Rust kernel can run a full modern Linux-style desktop: **Weston
  (Wayland) and XFCE (X11)** in QEMU and on real x86_64 hardware, with DRM,
  evdev and software rendering, no GPU acceleration required.
- Demonstrates modular drivers as ELF shared libraries loaded from initrd in
  Rust, with separate driver crates — relevant to Kavrion KMA/module design
  (though Kavrion's KMA has its own ABI).
- Shows an Arch/Void-like package bootstrap + live image + VM tooling around
  a Rust kernel.

## Author's Rust critique (2026-10-21 "Rewriting") and what to learn

Reasons given for moving to C23:

1. **Cargo/rustc inflexibility**: complex setups need a second build system;
   features/linking don't fit modular drivers; out-of-tree packaging for
   distros was historically bad; porting toolchain/programs to new targets
   annoying; limited flags for code layout (EFISTUB/PicoEFI-style linker
   tricks not realistically doable).
2. **Unstable build**: kernel built as shared library for modular drivers →
   build `core`, `alloc`, `compiler-rt` with custom target (freestanding
   soft-float with shared-lib support) → nightly required; `-Zbuild-std`
   unstable for years; many desired features nightly-only.
3. **`alloc` lacks real fallible allocations**: collections designed for
   userspace; `allocator_api` stabilization felt like bandaid; fallible
   `Vec`/`Arc` still unstable; dropping `alloc` loses `Arc` and crates.
4. **No direct heap allocations / placement new**: non-`'static` objects are
   constructed on stack then moved; kernel threads have small stacks, so
   Zinnia needed stacks >= 28 KiB (up to 128 KiB debug); LLVM optimizes
   stack allocs at higher opt-levels so even debug must build with opt-level
   >= 1 to boot.
5. **Compile times and sizes**: most core code forced into a single crate;
   release build finished in 14.60 s on Threadripper 9960X and removed 7390
   files / 4.0 GiB — "not lightweight".
6. **No OOP/vtables ergonomics**: `dyn Trait` vs C-style struct of ops
   pointers; workarounds in VFS/DRM awkward, especially interior mutability.
7. **Fewer `unsafe` blocks doesn't automatically make the system safer**:
   Rust still easy to trigger UB in sync/scheduler/VM/DMA; benefits real in
   network stack/VFS where buffer overruns are common CVEs.

Lessons for Kavrion (Rust, no_std, custom target):
- These are real risks for any Rust kernel, but Kavrion's constraints are
  different: fixed workspace of crates with no external crates, single image
  (no shared-lib modules needing soft-float shared target), pinned stable
  1.100.0, already builds (`x86_64-unknown-none` + UEFI stub) with vendored
  `uefi` only, and 940+ host tests. Zinnia's pain came largely from shared
  library driver modules + nightly target + userspace `alloc` assumptions.
- Mitigations already in Kavrion rules map well: split crates/domains
  (600/800-line rule, no cycles), keep `no_std` + owned simple structures,
  avoid huge stack objects (watch large arrays/enums by value; prefer
  `Box`/arena or explicit constructors in place via `Box::new_uninit`-style
  patterns carefully within TCB if ever needed), monitor build size/times,
  keep kernel stack sizes tested, confine `unsafe` and test it (Miri/loom/
  Kani ideas from Rux), keep vtables rare and explicit via function tables
  or enums in safe hot paths.
- Do **not** use Zinnia's switch to C as an argument to abandon Rust; it is
  one author's tradeoff for modular shared-lib drivers. Use it as a list of
  pitfalls to design around.
- If investigating Zinnia beyond this pack: study `main` branch (Rust) rather
  than `rewrite`; check `zinnia-os/bootstrap` package list for the Weston/
  XFCE desktop recipe; license BSD-3-Clause is GPL-compatible (attribution
  required if any code is reused).

## Source structure and patterns

Full map: [`../_shared/kernel-structures.md`](../_shared/kernel-structures.md); cross-kernel catalog: [`../_shared/design-patterns.md`](../_shared/design-patterns.md).

- Rust `main` workspace: `kernel/`, `drivers/` (nvme, virtio_blk, ext2, igc, virtio_net, xhci, virtio_gpu, common/virtio), `bindings/uacpi`, `toolchain/*.json` custom targets, `.cargo/`.
- `kernel/src`: `arch/{x86_64,riscv64}`, `boot/{limine,initgraph}`, `device/{drm/{mod,modes,object,plainfb},fbcon,input,block,net,pci,tty,usb,vt,acpi,dt,memfiles}`, `memory/{bump,cache,iovec,pmm,slab,stack,user,view,virt}`, `posix/`, `process/{itimer,signal,task}`, `sched/`, `syscall/{numbers,memory,process,signal,socket,system,vfs,module}`, `uapi/{access,archctl,drm,input}`, `module.rs`.
- Patterns: kernel built as a shared library so most drivers are **ELF shared-library modules loaded and linked at boot from initrd** (`drivers/module.ld`); syscall dispatch split by area with separate `uapi` structs; Limine boot with initgraph; DRM/KMS + fbcon + evdev implemented directly in kernel; custom target specs + nightly `-Z build-std` were the main reason for the C23 rewrite (see dossier); useful source for Linux-ABI POSIX syscall layout and modular-driver tradeoffs.
