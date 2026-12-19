# Ferrix dossier

> Snapshot: 2026-12-18. Shared context: [`_shared/matrix.md`](../_shared/matrix.md), [`_shared/wayland-kernel-requirements.md`](../_shared/wayland-kernel-requirements.md).

# 02 — Ferrix deep dive

Repo: https://github.com/ferrix-os/ferrix · site: https://ferrix-os.org ·
License: MIT · Stars 2026-12-18: 14 · Active (pushed 2026-12-17) · Tagline:
"Linux apps without Linux".

## Why it matters for Kavrion

Ferrix is the closest existing demonstration that a from-scratch Rust kernel
can run an unmodified Linux desktop stack (Wayland compositor, X11 apps,
GTK4/libadwaita, Chrome, Steam/Proton, rustc self-host) on real hardware,
while pushing drivers out of the kernel. It validates the architectural
direction Kavrion chose (small kernel, ABI compatibility, no Linux modules)
and offers concrete patterns for:

- where to draw the Wayland compositor/kernel boundary;
- restartable userspace drivers behind an IOMMU (long-term KMA evolution);
- boot/test evidence discipline (every claim proved by a boot test);
- multi-architecture and bare-metal testing (x86_64, AArch64, ARMv7-A).

## Architecture (from README + docs/GUIDE.md)

- Kernel stages 0–12 in boot test on x86_64, AArch64, ARMv7-A:
  UEFI handoff, buddy allocator + kernel heap, higher-half VM with W^X, traps/
  interrupts/timers, SMP with TLB shootdown + grace periods, preemptive tasks
  under EEVDF fair class, user mode.
- **Linux programs unchanged**: Linux syscall ABI with threads, futexes,
  signals, fork/execve/wait4, epoll, PTYs/job control; VFS with initramfs
  root, tmpfs, /proc, /dev; dynamic linking (`PT_INTERP`, PIE, glibc's own
  `ld-linux`) — enough to run `rustc` (5 programs deep, ~350 MiB shared libs
  mapped from disk) and self-build Ferrix (`cargo xtask build` inside guest,
  booted image produced by guest).
- **Native ABI + ring-3 drivers**: handles, channels, ports, VMOs, jobs
  (stage 9); userspace drivers behind IOMMU — VT-d on x86-64, SMMUv3 on
  AArch64; virtio-blk, virtio-net, virtio-gpu, virtio-input, virtio-console
  are ring-3 programs started by `devmgr`; disk, network, graphics, input,
  sound, console and power drivers run as processes; killing a job kills its
  drivers; a crashed driver is restartable; driver job is sealed.
- **Storage**: btrfs read/write from a ring-3 disk driver, log tree fsync
  replay, verified by host `btrfs check` incl. 249 QEMU kill-mid-write seeds;
  persistent `/` on btrfs. A/B system slots with fallback.
- **Networking**: sockets, net core, ring-3 virtio-net driver; curl over
  HTTPS, git clone in guest, sshd serves SSH; own network driver for
  Motorcomm YT6801 on the N150.
- **Userland**: `ferrousli` C library written in Rust; `zinc` zsh-compatible
  shell (oh-my-zsh works, `/bin/sh` emulation); uutils family; own apps and
  ports in `ferrix-os/apps` (foot, btop, curl, git, vkgears).
- **Users/containers**: full desktop runs as user `ferrix` (not root),
  `authd` checks passwords; pid/user/mount/net/UTS/IPC/cgroup namespaces,
  cgroup v2 limits, seccomp; unprivileged container test under memory limit
  on all 3 arch.
- **Microkernel path**: `fast` profile (x86-64 + AArch64) moves Linux
  syscalls, btrfs and network switch to processes (`linuxd`, `btrfsd`,
  `netd`) over kernel handle objects; `max` profile builds AArch64 + x86-64
  dev build; `linux_abi=off` removes Linux layer (1.4 MB vs 7.4 MB code).
  Releases still ship the monolithic kernel.

## Wayland desktop: hyprix + Yoru

- **hyprix** (`src/user/system/linux/compositor/`): a Hyprland-shaped
  Wayland compositor written from scratch, reads a real `hyprland.conf`,
  tiles windows, GNOME-like floating layout option with snapping, maximize,
  minimize, activities overview, title bars, multi-monitor hotplug, own
  themes, compositor in userspace (Linux process), composites on host GPU
  through virgl (docs/GPU.md).
- **Yoru**: default desktop adding dock and sidebars on hyprix.
- **X11**: `yserver`, an X server in Rust, on Ferrix's rootless Wayland
  backend; Steam client and Proton games draw through it.
- GTK4/libadwaita programs from Debian 13 run; fullscreen buffers can
  bypass composition (direct scanout path); display drivers report modes on
  Intel/NVIDIA/virtio GPUs and modeset at runtime.
- App suspend: SUPER+Z freezes a program in RAM (all processes) and thaws.

## Validation culture (worth copying)

- Every boot proves claims: memory map checked against loader allocations,
  direct map aliases physical memory, allocators must return every frame,
  etc.; boot test ends in `FERRIX-BOOT-OK stages 1-12` on all architectures.
- `cargo xtask test-rustc`, `test-selfhost`, `test-container`,
  `hg-p1-*` gate logs; certification consultant reviews core kernel changes
  and demands negative controls (break the check, watch it fail).
- Working rules in `docs/CONVENTIONS.md` come from real mistakes; fleet of
  Claude Code sessions with roles (customer, product owner, worker agents,
  gate pool, landing lock, certification consultant, quality roles). The
  model: one worktree per task, build+boot in QEMU, shared gate pool,
  fast-forward-only landing, promotion to main after CI/certification.

## Limits and caveats

- Self-described experimental, not everyday OS; most tests in QEMU; real
  hardware limited (Intel N150 mini PC, Pixel 7, STM32MP157D-DK1); NVIDIA
  driver runs as a process in a VM (RTX 3060 passthrough).
- Certification is an *aim* (Common Criteria EAL5+, DO-178C DAL C, IEC 62304
  Class C, EN 50716 SIL 2), no external assessor; internal consultant review.
- Own C library/ported apps (not full Arch repo); Linux ABI breadth is
  driven by tested programs, not a stated syscall count.
- AI-generated codebase with unusual governance; read tests and evidence
  rather than README adjectives.

## Lessons / adoptable ideas for Kavrion

1. **Compositor in userspace, kernel generic** matches Kavrion's Wayland
   policy; hyprix proves a stock `hyprland.conf`-compatible compositor is a
   userspace concern.
2. **IOMMU-constrained ring-3 drivers with sealed jobs and restart** is a
   strong direction for KMA/Kavrion beyond MVP; the `git log`/design docs
   show how to structure devmgr + driver lifecycle.
3. **Proof-per-claim boot tests** and negative controls are a model for
   Kavrion's smokes/HANDOFF evidence style.
4. **A/B slots + fallback** and installer/live ISO experience align with
   Kavrion's pending ISO/install validation.
5. **Self-host rustc/cargo inside guest** is an excellent long-term stress
   test for Kavrion ABI (already a pending "self-hosting" idea in Asterinas
   and Rux; Ferrix shows minimal requirements: glibc dynamic linking, PTYs,
   futex, mmap of shared libs, btrfs/ext4 RW).
6. `linux_abi=off` contrast shows how to keep the Linux layer separable;
   Kavrion already separates `kernel-abi`/glue, could keep syscall dispatch
   and Linux-specific tables modular.

## Source structure and patterns

Full map: [`../_shared/kernel-structures.md`](../_shared/kernel-structures.md); cross-kernel catalog: [`../_shared/design-patterns.md`](../_shared/design-patterns.md).

- Top level `src/`, `tools/`, `docs/`, `assets/`; root Cargo workspace holds `src/boot/`, `src/kernel/`, `src/lib/`, `src/user/system/native/` and `tools/common/xtask/`; Linux-ABI userland and `src/tests/*` are their own workspaces.
- Kernel split into four crates along the certified item's rings (`ferrix-kernel-core`, `ferrix-kernel-item`, `ferrix-kernel-load` Linux personality under `extensions/personality/linux/`, `ferrix-kernel-raised-checks`); every file maps to a ring; `check-crate-layering.sh` enforces `#[cfg(target_arch)]` only under `src/kernel/src/arch/` and bans `#[path]`.
- `src/lib/` is architecture-neutral, host-testable logic (Miri/fuzz target) grouped by layer: `proto/` (linux-abi, bootinfo, rings, devmgr protocols), `kernel/` (frame, heap, paging, vma, sched, sync, objects, seccomp, ustack, vdso), `platform/` (acpi, fdt, pci, elf), `fs/{btrfs,common}`, `network/`, `drivers/<function>/<name>`, `init/`, `log/`, `crypto/`. No lib may depend on kernel/loader.
- Patterns: nine handle/refcounted kernel objects with unified `Vmo` (page cache, anon, shm, DMA) and `Job` kill domains; userspace drivers with IOMMU domains, shared descriptor rings in VMOs, sealed jobs and a device-register access allowlist gate; runtime-selectable scheduling domains (Throughput EEVDF / SoftRt / HardRt EDF+CBS); all eight namespaces designed in; seccomp interpreter as pure fuzzable function; bootstrap initramfs with devmgr + virtio-blk; btrfs RW in kernel with ring-3 block driver; agent governance in `AGENTS.md`, `CLAUDE.md`, `docs/CONVENTIONS.md` and gate/landing scripts.
