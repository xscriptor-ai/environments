# Ferrite dossier

> Snapshot: 2026-12-18. Shared context: [`_shared/matrix.md`](../_shared/matrix.md), [`_shared/wayland-kernel-requirements.md`](../_shared/wayland-kernel-requirements.md).

# 03 — Ferrite deep dive

Repo: https://github.com/lxe/ferrite · userland:
https://github.com/lxe/ferrite-userland · License: MIT · Stars 2026-12-18:
162 · Active (pushed 2026-12-14).

## Why it matters for Kavrion

Ferrite is the most complete open recipe of **an Arch/AUR-style Wayland
desktop on a from-scratch `no_std` Rust x86_64 kernel with direct Linux ABI**:
DRM/KMS/GEM + labwc/wlroots + PKGBUILDs + glibc/musl dynamic binaries +
self-hosted rustc. Its docs also document hardware safety (NVMe read-only
default, PCI blocklist) and differential ABI testing.

## Architecture (README + docs/ARCHITECTURE.md)

- `#![no_std]` x86_64 kernel (~60k lines Rust across kernel, UEFI loader,
  vDSO). Targets modern `x86-64-v3` machines: x2APIC, invariant TSC,
  TSC-deadline timers, SYSCALL/SYSRET, FSGSBASE, PCID/INVPCID, XSAVES,
  hybrid P/E-core topology; omits 8259 PIC, PIT ticks, i386 compat, a.out.
- Kernel/VM/SMP: tested up to 24 CPUs with per-CPU run queues, work
  stealing, tickless TSC-deadline scheduling, demand-paged B-tree VMAs, COW
  fork, buddy + Bonwick sheaf slab allocators, futexes, POSIX signals,
  epoll, eventfd, timerfd, signalfd, memfd, UNIX domain sockets, dynamic
  glibc/musl ELF loading, 2,048 recycled UNIX98 PTYs.
- Storage/FS: native PCIe NVMe driver with per-CPU submission/completion
  queues, strict LBA write-grant policy; GPT/MBR; read-write extent-based
  ext4 (multi-depth extent trees 0..=5, JBD2 journal replay, direct
  persistent root boot); read-write FAT32; tmpfs, procfs, sysfs, devtmpfs.
- Graphics/GPU: UEFI GOP / Bochs VBE framebuffer (`fbcon`), `simpledrm` for
  QEMU; native Rust OS layer for NVIDIA OpenRM (`--features nvidia`) with
  DRM/KMS/GEM, syncobj timelines, OpenGL ES, Vulkan, NVDEC, CUDA on bare-metal
  RTX 5090; also `#![no_std]` adapter for `nvdriver` (`--features nvdriver`).
- Audio/USB/input/sensors: native ALSA char devices `/dev/snd/*` + kernel
  mixer `FerriteMix`, virtio-sound-pci, Intel HDA, USB Audio Class 1.0/2.0;
  xHCI 1.1 with hubs, HID keyboards/mice (evdev), USB Mass Storage, UVC
  webcams; `/sys/class/hwmon`, thermal, powercap (coretemp, RAPL, NVMe SMART,
  NCT6687 fans/voltages).
- Networking: virtio-net + Intel I225-V 2.5GbE (`net/igc.rs`) over a
  `smoltcp` fork (IPv4, TCP, UDP, DHCPv4, loopback fast path, `AF_NETLINK`),
  optional UDP netconsole.
- Loader: standalone `x86_64-unknown-uefi` bootloader (`uefi-rs`) handing off
  to PVH; vDSO (`clock_gettime`, `gettimeofday`, `time`, `getcpu`,
  `getrandom`).

## Wayland desktop and Arch-style userland

`lxe/ferrite-userland` (MIT) is a cohesive Wayland desktop built around a
patched **`labwc` 0.20.3 + wlroots 0.20.2** stack (squircle corners, shadows,
obsidian OKLCH Ferrite-Dark theme), a Rust GTK3 settings app, a push-to-talk
dictation daemon, bar/tray, shims, theme, config, rootfs builder. Every
component ships as an **Arch `PKGBUILD`** buildable with `makepkg -si`
inside Ferrite or via `make packages` (`ferrite-wlroots`, `ferrite-labwc`,
`ferrite-settings`, `ferrite-yapyap`, `ferrite-desktop`). The README shows
the system booting a Wayland desktop with `labwc`, `foot`, `fuzzel`,
`thunar`, Chromium/Helium, `btop`, and self-compiling rustc/cargo.

This is the closest analogue to Kavrion's goal of an **Arch-like package
repo + standard packages + installable Wayland session**.

## Testing and ABI discipline

- Linux-differential ABI suite: `./scripts/compare.sh` runs the suite on
  Ferrite and host Linux and compares.
- `./scripts/test-all.sh`: 9 suites (differential, audio, net, ext4/JBD2,
  USB, CUDA, SMP lockdep, parsers, Loom/Kani).
- `tools/ferrite-model`: host Loom concurrency models + Kani/CBMC proofs.
- `./scripts/ferrite-vm.sh --test`: DRM syncobj eventfd regression in
  QEMU; `soak-desktop.sh`, fuzzers, OVMF UEFI boot, `selfhost.sh`,
  netconsole logging documented in `docs/TESTING.md`.
- Benchmarks vs tuned mainline Linux in `docs/BENCHMARKS.md`.

## Hardware-safety practices worth copying

- `kernel/src/pci.rs` enforces a PCI vendor/device blocklist so the OS will
  not touch specified host drives or platform flash controllers.
- `kernel/src/nvme/policy.rs` mounts NVMe read-only by default; writes only
  when explicitly granted on cmdline (`nvme.rw=PARTUUID=...` after verifying
  both GPT header copies, or `nvme.rw=SERIAL=...`).
- Self-described experimental: no side-channel mitigations (no KPTI, no
  Spectre/Meltdown), no multi-user security isolation yet.

## Limits

- Single-user/security isolation incomplete; no side-channel mitigations.
- NVIDIA path is a large custom stack (OpenRM/nvdriver) far beyond Kavrion
  MVP; model it only as long-term userland-driver/GPU direction.
- Modern x86-64-v3 only; no legacy hardware.
- Still a research OS with 0 external stars on userland repo; verify claims
  from scripts/tests.

## Adoptable ideas for Kavrion

1. **Wayland desktop recipe**: patched wlroots/labwc + Arch PKGBUILDs is
   exactly what Kavrion's `xpm` repo + optional desktop profile could offer
   (Kavrion policy: no default desktop, installable via xpm; a Ferrite-like
   package set would be an optional profile).
2. **DRM/KMS/GEM implementation details**: syncobj timelines, GEM, dumb
   buffers, simpledrm-style fallback; check `kernel/src/drm` layout for
   ioctl coverage and eventfd-based sync.
3. **Differential ABI tests** against host Linux (Kavrion already compares
   in some smokes; generalize with `compare.sh`-style harness).
4. **Read-only-by-default block-device policy and PCI blocklist** suit
   Kavrion's lab/real-hardware safety posture.
5. **JBD2 journal replay** for ext4: Kavrion MVP is ext4 without journal;
   Ferrite shows the scope of adding journal replay when needed.
6. **Self-host rustc/cargo + `selfhost.sh`** as a stress test.
7. Keep Kavrion's kernel generic and smaller; do not import the massive
   NVIDIA stack into the kernel.

## Source structure and patterns

Full map: [`../_shared/kernel-structures.md`](../_shared/kernel-structures.md); cross-kernel catalog: [`../_shared/design-patterns.md`](../_shared/design-patterns.md).

- Root workspace `kernel/`, `loader/` (`x86_64-unknown-uefi` using `uefi-rs` + `ruzstd`), `vdso/`, `tests/{abi,sound,bench,shell,cuda,nvrs,kexec,glibc,py}`, `tools/ferrite-model` (Loom + Kani/CBMC), `third_party/smoltcp`, `scripts/`, `docs/{ARCHITECTURE,ROADMAP,TESTING,BENCHMARKS}.md` + `docs/research/` (26 notes).
- `kernel/src/`: `arch/{boot,cpu,gdt,smp,syscall,trap}.rs`, `mm/{frame,heap,paging,uaccess,vm,vmalloc}`, `task/`, `syscall/`, `uapi/` (strongly typed Linux structs/constants), `fs/{ext4,jbd2,tmpfs,proc,fat32,fuse,inotify,locks,pipe}`, `net/{inet,netlink,nic,igc,virtio_net,netconsole}`, `nvme/{mod,policy}`, `drm/{mod,simpledrm}` + syncobj, `sound/`, `usb/`, `sync/`, `nvidia/` (OpenRM/NVKMS OS layer), `nv_rs/` (clean-room nvdriver adapter).
- Patterns: standalone loader enters a unified PVH entry so QEMU and bare metal share one path and the kernel has zero UEFI runtime code; typed `TrapFrame` and typed Linux UAPI; fast `SYSRET` with pending-work flags, `IRET` fallback; vDSO shared TSC scale page; separate userland repo with Arch-style PKGBUILDs; hardware safety policies (`PCI_BLOCKLIST`, NVMe read-only unless explicit `nvme.rw` grant after GPT verification); optional runtime `lockdep` under SMP/desktop soak; differential ABI suite vs host Linux; Loom/Kani models and parser proofs; explicit `ENOSYS` for `io_uring` with epoll fallback decision.
