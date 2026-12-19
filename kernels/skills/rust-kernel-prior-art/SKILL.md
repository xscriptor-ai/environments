---
name: rust-kernel-prior-art
description: "Prior-art research pack (snapshot 2026-12-18) on kernels written in Rust or mostly in Rust that aim at Linux userspace ABI compatibility and/or run Wayland/X11 desktops: Ferrix, Ferrite, Rux, Zinnia, Asterinas, Scarlet, justOS, StarryOS, SaeOS, DragonOS, KontsnorOS, OchraOS, FreeTNU, Moss, Kerla/FTL, Redox, vibeOS, Nyx and others. Use when designing architecture, Linux ABI/Wayland/DRM/input layers, boot/init/packaging, or when looking for reference implementations, test strategies, licensing limits and concrete ideas to adopt or reject for Kavrion."
metadata:
  kind: reference-pack
  domain: os-kernel
  updated: "2026-12-18"
  entrypoint: "SKILL.md"
  consumers: "kavrion-kernel-engineer,kavrion-wayland-graphics,kavrion-abi-syscalls,rust-kernel-prior-art-scout"
---

# Rust kernel prior art (Linux ABI + Wayland focus)

Research pack answering one question: **which kernels written in Rust (or
mostly Rust) implement a Linux-like userspace ABI and run a real desktop,
especially Wayland, and what can Kavrion reuse or avoid?** Snapshot:
2026-12-18. Sources, exact URLs, stars and caveats are in
`references/00-sources.md` and `references/prior-art.tsv`.

## Headline findings

1. **Zinnia is real and independent.** `zinnia-os/zinnia` (Marvin Friedrich,
   BSD-3-Clause) is a modular 64-bit Unix-like kernel written almost 100%
   Rust, POSIX + Linux/BSD extensions (epoll, timerfd), DRM + evdev + fbcon,
   modules as ELF shared libs loaded from initrd, UEFI, ran Weston (Wayland)
   and XFCE (X11) on real x86_64 hardware (ThinkPad E14 G7). On 2026-10-21
   the author announced a rewrite to C23 (`rewrite` branch; `main` still
   holds the Rust code). It is **not a Kavrion project**.
2. **The projects that actually run Wayland desktops in Rust kernels today**
   (Dec 2026): **Ferrix** (own Wayland compositor `hyprix`, reads
   `hyprland.conf`, ring-3 drivers), **Ferrite** (`labwc` + wlroots Wayland
   desktop, DRM/KMS/GEM, NVIDIA), **Rux** (unmodified Ubuntu 22.04 GNOME
   Shell on Wayland, systemd 255 to graphical target), **Scarlet** (Wayland
   bridge into its own SWS desktop), **justOS** (Wayland client
   compatibility on its own desktop, Linux DRM), **SaeOS** (software-rendered
   Sway + foot), plus **Zinnia-Rust** (Weston semantics) historically.
3. **Asterinas 0.19** (MPL-2.0) is the strongest architecture reference for
   Kavrion's framekernel: OSTD unsafe TCB, 240+ syscalls, new `aster-drm` with
   GEM dumb buffers + KMS (Xorg `modesetting` + Mesa llvmpipe), Rust-native
   `aster-device`, mount API, overlayfs, virtio-fs, PVH/Firecracker, NixOS
   distro, OSDK tooling. Native Wayland is still open (issue #4070,
   2026-10-24; dma-buf/PRIME PR #4518, 2026-12-17).
4. **The gap between "runs Linux CLI" and "runs a Wayland desktop"** is well
   documented by FreeTNU's KDE/Plasma Wayland page: DRM/KMS (`/dev/dri/card0`,
   dumb buffers, page flips, master), render node/GBM, evdev, udev/uevents,
   seat/VT, `memfd_create` + sealing, `timerfd`/`signalfd`/`eventfd`,
   `inotify`, AF_UNIX `SCM_RIGHTS`/`SO_PEERCRED`, threads/futex, plus
   userspace stack (Mesa, libinput, logind/seatd, D-Bus, xkbcommon). See
   `references/08-wayland-kernel-requirements.md`.
5. **Kavrion is already ahead of several peers** on generic Wayland:
   Mesa llvmpipe + `wayland-smoke.py` (logind/seat/weston-headless/wl_shm)
   green with shims off, DRM/KMS + virtio-gpu + evdev, systemd 262,
   NetworkManager, sandbox, KMA, TPM/Secure Boot in QEMU, installer + ISO
   profile. The most valuable additions from prior art are concrete:
   differential ABI testing, DRM completeness (syncobj, dma-buf/PRIME,
   render node), safer restarts/userland-driver ideas, Arch package/desktop
   integration patterns, and verification/unsafe-discipline techniques.

## Quick comparison (details in `references/01-matrix.md`)

| Project | License | ABI | Wayland/graphics | Best thing to study for Kavrion |
|---|---|---|---|---|
| Ferrix | MIT | Linux syscalls; own libc + Debian binaries | Own Wayland compositor `hyprix`; X server `yserver`; ring-3 drivers + IOMMU | Wayland compositor/kernel split, userland drivers, self-host/Steam/Proton evidence, certification discipline |
| Ferrite | MIT | Linux x86_64 ABI directly (glibc/musl) | `labwc` Wayland desktop; DRM/KMS/GEM + NVIDIA OpenRM/nvdriver | DRM/KMS/GEM details, Arch-style PKGBUILD userland, differential ABI suite, NVMe/ext4-JBD2, hardware safeguards |
| Rux | MIT | Linux ABI as spec; Ubuntu 22.04/24.04 + OpenHarmony | GNOME Shell on Wayland (Ubuntu 22.04), graphical target on 24.04 | Linux ABI conformance/LTP approach, typed locks, unsafe budget, AI-agent merge gates |
| Zinnia (Rust) | BSD-3 | POSIX + Linux/BSD extensions | Weston Wayland + XFCE X11 (real HW) | Modular ELF-shared-lib drivers, DRM/evdev/fbcon layout, Rust-vs-C lessons |
| Asterinas | MPL-2.0 | Linux ABI 240+ syscalls | DRM/KMS via `aster-drm` (Xorg modesetting + Mesa); Wayland open | Framekernel/OSTD TCB, `aster-device`, mount API, overlayfs, distro (NixOS), OSDK |
| Scarlet | MIT | Native + Linux partial + xv6 | Wayland bridge -> own SWS desktop | ABI-translation-to-shared-objects model, userspace bridge isolation |
| justOS | GPL-3.0 | Linux ABI translation + Wine | Own desktop + tested Wayland clients; Linux DRM | Practical Wayland client test + Debian rootfs tooling |
| StarryOS | Apache-2.0 | Linux via ArceOS components | X11 (Xorg fbdev + evdev) | Componentized kernel (process/vm/signal crates), Alpine rootfs |
| SaeOS | AGPL-3.0 | Linux-ish (runs Sway/foot) | Sway + foot software rendering | Minimal software Wayland stack recipe |
| DragonOS | GPL-2.0 | Linux ABI, Ubuntu rootfs, containers | fbdev only, no Wayland | Cloud-native/container feature matrix (namespaces, cgroup2, seccomp, eBPF, netns) |
| Moss | MIT | Linux AArch64, Arch userland | none yet | Async kernel core (`async`/`.await`, interruptible futures), EEVDF SMP |
| OchraOS | mixed (kernel GPL-2.0-only) | Linux 6.12 ABI target | Own Wayland compositor planned | Kavrion-like framekernel + Arch userspace roadmap; honest stage table |
| FreeTNU | BSD-2 | Own Unix-like, X11 works | Plasma Wayland blocked, detailed gap list | Concrete Wayland kernel requirements checklist |
| Redox / vibeOS | MIT | Own ABI (libc/source compat) | Orbital / own compositor | Microkernel tradeoffs; handle/rights object model; zero-dep Rust OS discipline |

## How to use this pack

- Start with `references/01-matrix.md` and `references/prior-art.tsv` for a
  broad map.
- Read deep dives before borrowing an idea:
  `02-ferrix.md`, `03-ferrite.md`, `04-rux.md`, `05-zinnia.md`,
  `06-asterinas.md`, `07-other-projects.md`.
- For source/crate maps and design patterns across all projects read
  `11-kernel-structures.md` (where each kernel lives and how it is composed)
  and `12-design-patterns.md` (TCB/unsafe gates, handle models, typed
  invariants, driver/VFS/scheduler patterns, verification, agent governance,
  anti-patterns).
- For graphics/Wayland work read
  `08-wayland-kernel-requirements.md`, then `09-kavrion-adoption.md` for the
  concrete backlog mapping to Kavrion's current state.
- To refresh or extend research: `scripts/refresh-sources.sh` and
  `references/00-sources.md` (GitHub API queries, HN Algolia, direct READMEs
  via `raw.githubusercontent.com`).
- Licenses matter: Kavrion is GPL-3.0-or-later + commercial. MIT/BSD/Apache-2.0
  code can be studied and, with attribution/notices, reused compatibly;
  MPL-2.0 is file-level copyleft; GPL-2.0-only (DragonOS, OchraOS kernel,
  rukernel) and AGPL-3.0 (SaeOS, Trames) need care — prefer reading designs
  and reimplementing cleanly; Lynux has no license (do not copy). Never copy
  code without checking LICENSE/NOTICE and recording provenance.

## Anti-goals confirmed by prior art

- No Linux kernel module/KABI emulation (Asterinas, Zinnia, Ferrite, Ferrix
  all avoid it or sandbox drivers separately).
- No GPU driver inside the kernel for the MVP (use linux drm simplified /
  virtio-gpu / llvmpipe; NVIDIA via OpenRM-like userland stack only if ever
  needed, as Ferrite does with `nvdriver`/OpenRM at large cost).
- No compositor-specific kernel code: Ferrite/Zinnia/Ferrix run stock Wayland
  clients; Kavrion policy is stricter and correct (generic Linux interfaces).
- Do not chase full Linux syscall parity blindly: Rux/Asterinas show a
  conformance-driven subset plus honest ENOSYS and LTP/differential tests is
  what boots real distros.
