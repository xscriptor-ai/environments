# 01 — Comparison matrix and selection

Snapshot 2026-12-18. Machine-readable version: `references/prior-art.tsv`.
Stars and activity are from GitHub API on that date.

## Tiers

- **Tier A — directly comparable**: Rust kernel + Linux userspace ABI +
  desktop/Wayland on real or full-system images. Study deeply.
  Ferrix, Ferrite, Rux, Zinnia (Rust branch), Asterinas, Scarlet, justOS.
- **Tier B — same goals, partial overlap or earlier stage**: StarryOS, SaeOS,
  DragonOS, KontsnorOS, OchraOS, FreeTNU, Moss, Kerla/FTL.
- **Adjacent — different ABI or different layer**: Redox, vibeOS, Nyx,
  Lynux, rukernel, FluOS, IRON OS, Rabbit, qunix, Trames runtime, CottonOS,
  Starry-next.

## Comparison table (details in the deep-dive files)

| Project | License | Kernel style | ABI | Distro/userland | Wayland/desktop | Evidence strength | Kavrion relevance |
|---|---|---|---|---|---|---|---|
| **Ferrix** | MIT | Monolithic Rust with ring-3 userspace drivers behind IOMMU; path to microkernel profile | Linux syscall subset for tested programs; own libc + dynamic glibc | Own userland (`ferrousli`, `zinc`, uutils), Debian binaries, btrfs root, A/B updates | Own Wayland compositor **hyprix** (tiling + GNOME-like floating, reads `hyprland.conf`), Yoru desktop, X server **yserver**, GPU drivers in ring 3 (Intel/NVIDIA/virtio), GTK4/libadwaita apps | Boots Chrome, rustc, Steam, Proton game; self-host build; real Intel N150, Pixel 7, STM32MP157; qemu on 3 archs | Architecture for compositor vs kernel boundary, driver isolation, self-host and real-HW validation; AI fleet workflow |
| **Ferrite** | MIT | `#![no_std]` x86_64 Rust kernel + UEFI loader + vDSO | Direct Linux x86_64 ABI (glibc/musl dynamic, static) | Arch/AUR-style `PKGBUILD` userland (`ferrite-userland`), labwc desktop | Wayland desktop: patched `labwc` + wlroots 0.20, foot, fuzzel, thunar, Chromium/Helium, btop; DRM/KMS/GEM, syncobj, NVIDIA OpenRM/nvdriver | Differential ABI suite vs host Linux, 9-suite test sweep, Loom/Kani, self-host, RTX 5090 | Best concrete DRM/KMS/GEM + Wayland userland recipe; Arch package integration; safety gates (PCI blocklist, NVMe RO default) |
| **Rux** | MIT | Monolithic Rust, 3 arch (x86_64/riscv64/aarch64), 454k lines, AI-written | Linux ABI as specification: 349 syscalls, ext4, proc/sys/tracefs, binder, io_uring | Unmodified Ubuntu 22.04 (GNOME Shell desktop on Wayland on x86_64+riscv64) and 24.04 (systemd 255 to graphical); OpenHarmony | GNOME Shell Wayland desktop (Ubuntu 22.04) | LTP 1139/1869, 2706-case in-kernel suite, Geekbench/lmbench, zero-panic 2100 s GNOME boot gate | ABI conformance method, typed lock ordering/timers, unsafe budget (~1.16%, 21 audited files), Kani/loom/Miri, divergence register, benchmarks |
| **Zinnia** (Rust main) | BSD-3 | Modular monolithic Rust; drivers as ELF shared libs loaded from initrd | POSIX + Linux/BSD extensions (epoll, timerfd); full ABI compat preserved into C rewrite | Own bootstrap distro (xbps/Void-style packages), Weston/XFCE sessions | Weston Wayland + XFCE X11 in QEMU and on real ThinkPad E14 G7; DRM, evdev, fbcon, virtio-gpu | Ran modern Wayland/X11 desktop on multiple real x86_64 boxes; author rewrote to C23 (Oct 2026) | Direct proof a Rust kernel can run Wayland; modular driver loader; Rust pain points (build-std, alloc, placement new, compile time, vtables) |
| **Asterinas** | MPL-2.0 | Framekernel: OSTD unsafe TCB + safe Rust services | Linux ABI 240+ syscalls; no Linux modules | Asterinas NixOS (Nix-based experimental distro), self-hosted build | `aster-drm`: DRM core, `/dev/dri`, GEM dumb buffers, KMS; Xorg modesetting + Mesa llvmpipe; Wayland issue open, dma-buf/PRIME in progress | 4 arch, 250k+ LOC, TDX, Firecracker/PVH, CI, benchmarks | Closest architecture model (framekernel/TCB), device model (`aster-device`), mount API/overlayfs/virtio-fs, OSDK, distro packaging |
| **Scarlet** | MIT | Rust kernel, multi-ABI over shared kernel objects; loadable modules; hypervisor | Native + partial Linux (AArch64/RISC-V) + xv6 | Full AArch64 Debian userspace and native userland; OCI containers | Native SWS desktop + userland **wayland-bridge** compositor translating Wayland to SWS IPC | Runs Linux GUI apps via bridge alongside native windows; QEMU images; macOS/Linux user-mode kernel | Bridge design if Kavrion ever wants native compositor; protocol isolation; multi-ABI object model |
| **justOS** | GPL-3.0 | Rust monolithic from scratch, own FS, own GUI | Linux ABI translation (static + glibc dynamic via ld.so), Wine | Debian packages over JustFS (glibc 2.41, libwayland, libxkbcommon, GTK3, Firefox, Wine, dpkg) | Own CPU-drawn desktop; tested stock Wayland client (xdg-shell/xdg-decoration) via Linux DRM compat; Linux GUI programs | Runs Firefox, LibreOffice/GIMP/Blender store apps, Wine; UEFI/BIOS/Secure Boot; A/B updates | Minimal Linux DRM + Wayland client integration test pattern; Debian package rootfs tooling |
| **StarryOS** | Apache-2.0 | Monolithic on ArceOS components (process/vm/signal crates) | Linux-compatible via ArceOS/Starry | Alpine rootfs | X11: Xorg + fbdev + evdev + dwm | Builds/runs X11 on RISC-V/LoongArch/AArch64; x86_64 WIP | Component split by subsystem; Alpine userland |
| **SaeOS** | AGPL-3.0-only | Experimental Rust x86_64 OS | Linux-ish enough for Sway/foot | own image (libc++, Sway, foot) | Sway + foot on virtio-gpu, software rendering, multi-VT | Docs + scripted QEMU run | Minimal software Wayland stack recipe |
| **DragonOS** | GPL-2.0 | Rust kernel, cloud/agent-sandbox focus | Linux ABI, Ubuntu 24.04 rootfs/apt | Ubuntu 24.04, Docker/Cube Sandbox | framebuffer console only | CI dashboard, 0.4.0, production-ish cloud features | Container/kernel feature list (namespaces, cgroup2, seccomp, eBPF, netns, veth, nftables) |
| **KontsnorOS** | GPL-3.0 | Rust POSIX/Linux ABI kernel, self-hosting | 150+ syscalls, Arch/Alpine rootfs, Wine primitives | Arch/Alpine rootfs, native Rust tools, containers | VRAM mmap/fbdoom framebuffer only | Self-hosting rustc/cargo claim; early | Proof Arch userland runs with a modest syscall set + framebuffer |
| **OchraOS** | GPL-2.0-only kernel (mixed SPDX) | Framekernel Rust, x86_64 UEFI, SMP, KASLR/W^X | Linux 6.12 ABI target | planned Arch-based userspace (pacman), A/B EROFS, containers | Own Wayland compositor (OchraWM) planned; none yet | Stage 3/9: BusyBox, NVMe/SATA; honest roadmap | Nearly identical goals to Kavrion; compare decisions/roadmap (GPL-2.0-only kernel is incompatible with GPL-3.0-only, but Kavrion is GPL-3.0-or-later so code may still be compatible; verify) |
| **FreeTNU** | BSD-2 | Rust Unix-like x86_64, own base system | Own ABI + own userland; X11 works | own tsh/coreutils/tpkg/sysinstall | X11 works; Plasma Wayland blocked with explicit kernel gap list | 0.1.0 release ISO/OTA | Excellent Wayland readiness checklist |
| **Moss** | MIT | Async Rust kernel core (AArch64) | Linux AArch64 109 syscalls | Arch Linux AArch64 binaries, Alpine rootfs | none | EEVDF SMP, ptrace/strace, 230+ tests, usertest in QEMU | Async/await kernel design: interruptible futures, no spinlocks across `.await` |
| **Kerla / FTL** | unclear | Kerla: Rust Linux-ABI kernel (unmaintained); FTL: small kernel + userspace Linux-compat OS | Kerla Linux compat; FTL Linux compat in userspace | Kerla initramfs/Docker; FTL containers/unikernels | none (cloud) | Kerla HN 471 pts; FTL active | Historical lessons on Linux-ABI Rust kernel; FTL library-OS idea |
| **Redox** | MIT | Microkernel Rust OS | own ABI + relibc (source compat) | own OS, COSMIC apps, pkgutils | Orbital display server (not Wayland) | Long-running Rust OS | Userspace drivers/microkernel costs; Rust OS ecosystem |
| **vibeOS** | MIT | arm64 monolithic Rust, zero third-party crates | own ABI with handle/rights | own userland (LLM-authored, 259k LOC) | own userspace compositor (shm, damage), virtio-gpu/input | Boots to desktop 10 ms, 739 KiB kernel, tests incl. pixel/input e2e | Handle/rights object model, zero-dep/unsafe rules, compositor damage design, agent coordination |
| **Nyx** | Apache-2.0 | Rust x86_64 real-laptop OS | own ABI/userland | own std port, apps | own Meridian desktop + own Intel Gen9 3D GPU engine | Real HW photos/videos, HTTPs, quantum terminal | Real hardware GPU/Wi-Fi driver effort scale |
| **Lynux** | none | Rust x86_64 Linux ABI kernel | Linux ABI, Ubuntu binaries, ext4, SMP | Ubuntu binaries, server image | none found | tests vs Linux reference | Do not copy (no license) |
| **rukernel** | GPL-2.0 | Rust x86_64 planned framekernel | Linux 7.3 ABI spec, generated from Linux source | not yet | roadmap | spec only (R0) | Design vision: ABI-as-data, differential Linux oracle, Verus proofs, upstream cadence |
| **Trames runtime** | GPL-3.0 | userspace kernel/OS layer on hosts | Linux syscalls aarch64/amd64 | shared runtime | Wayland compositor/Vulkan/media services in userspace | CI docs | Alternative architecture (not bare metal); useful LSP/severance? mostly skip |

## Selection guidance for Kavrion tasks

- **"How do we make Wayland work / find DRM gaps?"** → Ferrite (labwc/wlroots
  + DRM/KMS/GEM; Arch PKGBUILDs), Rux (Ubuntu GNOME Wayland), Zinnia (Weston),
  SaeOS (minimal Sway), FreeTNU gap table, Ferrix (compositor/kernel split).
- **"Who already runs a real distro's desktop?"** → Rux (Ubuntu 22.04 GNOME
  Shell Wayland; Ubuntu 24.04 systemd 255 graphical), Ferrix (Debian GTK4
  apps + X11 via yserver + Steam/Proton), Ferrite (Arch labwc desktop +
  rustc self-host), Zinnia (Void-like bootstrap + Weston/XFCE), Scarlet
  (Debian userland + Wayland bridge).
- **"Arch packaging/policy/installer ideas?"** → Ferrite userland PKGBUILDs,
  Ferrix A/B + installer, OchraOS A/B modes, Kavrion's own `xpm`/policy is
  already more Arch-native (xpm is the package manager, no pacman on root).
- **"How to test ABI/conformance?"** → Rux (LTP, in-kernel suite,
  divergence register), Ferrite (differential ABI suite vs host Linux),
  Ferrix (boot evidence per claim), Asterinas (CI + xfstests), Kavrion smokes.
- **"How to keep unsafe/TCB small and sound?"** → Rux unsafe budget/audit/
  Kani/loom, Asterinas OSTD, rukernel `rk-frame` + Verus, vibeOS rules.
- **"How to structure components/TCB?"** → Asterinas framekernel/OSTD,
  Kavrion already tracks it; StarryOS component crates; vibeOS object model.
- **"How to run drivers outside the kernel?"** → Ferrix ring-3 drivers with
  IOMMU; Redox userspace drivers; qunix design; FTL userspace OS. Longer-term
  option for KMA/Kavrion, not MVP.

## What no one has solved well yet (opportunity for Kavrion)

- Native Wayland in a **framekernel with a small audited TCB** similar to
  Asterinas: Asterinas has DRM and Xorg but Wayland is still open; Kavrion
  already has generic Wayland smoke green.
- Arch-native installable desktop sessions on a clean-slate Rust kernel:
  Ferrite uses Arch-style PKGBUILDs on a lab rootfs; Kavrion has xpm + policy
  + xinstall + KMA; no competitor has a complete signed repo + installer +
  generic session entry yet.
- Reproducible generic session validation (start stock Wayland clients from
  Arch packages without per-compositor coupling): Kavrion's wayland-smoke is
  a good base to extend with real compositors.
- Honest ENOSYS accounting with automated systemd/udev/NetworkManager log
  triage: Rux/LTP and Ferrite differential suites are the closest.
