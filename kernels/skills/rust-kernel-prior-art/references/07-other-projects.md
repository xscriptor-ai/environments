# 07 — Other projects (notes and lessons)

Snapshot 2026-12-18. Stars/licenses in `prior-art.tsv`.

## Scarlet (petitstrawberry/Scarlet, MIT, 89 stars)

- Rust kernel + reference distribution: native userland, graphical desktop,
  drivers, bundles composed into bootable images. Versions: 1.0.1 "Akane".
- **Multi-ABI over shared kernel objects**: binary format detection selects
  ABI (native, Linux partial on AArch64/RISC-V, xv6); each ABI translates
  syscalls to shared kernel primitives; all share one VFS/network/desktop.
  Linux ABI: partial but actively used for Buildroot/BusyBox, GUI and service
  workloads; `full` AArch64 image carries Debian userland. `/dev/kvm`
  compatibility layer backed by own SHV hypervisor (Firecracker/crosvm/kvmtool
  run on Scarlet).
- **Desktop/Wayland**: own Scarlet Window System (SWS) + native apps
  (ScarletUI). A userspace **wayland-bridge** presents an ordinary Wayland
  socket to Linux Wayland clients and translates surfaces/xdg-shell/wl_shm/
  input/output/xdg-output/xdg-decoration into SWS IPC; bridge and SWS remain
  separate processes (protocol translation/untrusted parsing in bridge;
  workspace policy/input/composition/display scheduling in SWS); per-client
  state isolation; double-buffered surface model, commit serials, buffer
  release lifecycle, reusable SHM buffer views; US XKB keymap from evdev
  keycodes. Wine clients work through it.
- Also: loadable modules, user-mode kernel (runs on macOS/iOS/AArch64 Linux
  as a process), unikernels, OCI containers (`scbox`), real hardware projects
  (Apple Silicon, Chromebook SC7180, Nintendo Switch Tegra210), AArch64 +
  RISC-V.
- Lesson for Kavrion: if a native compositor ever exists, a userspace
  Wayland bridge isolates protocol complexity from the privileged display
  server; ABI translation into shared kernel objects is a clean model. For
  now Kavrion runs stock compositors, which is simpler.

## justOS (justapps-it/justOS, GPL-3.0, 59 stars)

- Two 16-year-old students + AI; from-scratch Rust OS (bootloader, kernel,
  JustFS, drivers, apps, own UI/desktop drawn on CPU), x86_64; BIOS/UEFI/
  Secure Boot; A/B updates with rollback; installer; live CD; Windows
  alongside.
- **Linux compatibility**: parses Linux ELF x86_64 (static musl or dynamic
  glibc via `/lib64/ld-linux-x86-64.so.2`), serves Linux syscalls by
  translating to own calls; Debian packages unpacked to a system volume
  (`libc6` 2.41, `libwayland-client0`, `libxkbcommon0`, GTK3, Firefox,
  dpkg/tar/coreutils); a Store offers Linux GUI apps (LibreOffice, GIMP,
  Audacity, Blender); Wine runs Windows apps.
- **Wayland**: `scripts/test-wayland.sh` builds `scripts/linux/wl-test.c`
  against Debian `libwayland-client` + `libxkbcommon` + wayland-protocols
  (xdg-shell, xdg-decoration), runs it on justOS's desktop, verifies log
  lines and screenshot colours (window/subsurface, clicks, typing with
  Italian layout, fullscreen). Kernel has `system/kernel/src/linux/drm.rs`
  and related Linux compat. Its own desktop is not Wayland-native; it provides
  Wayland client compatibility + DRM for Linux GUI programs.
- Lesson: a minimal, automated **stock Wayland client** test (xdg-shell +
  shm + xkbcommon) is an excellent generic conformance smoke for Kavrion,
  independent of any compositor; Debian package rootfs tooling is another
  model for lab images (Kavrion uses Arch/xpm).

## StarryOS (Starry-OS/StarryOS, Apache-2.0, 65 stars)

- Monolithic OS on ArceOS components (org has `starry-process`,
  `starry-signal`, `starry-vm`, etc.); Rust; RISC-V 64, LoongArch64, AArch64,
  x86_64 WIP; Alpine rootfs via musl cross toolchain.
- GUI documented via **X11**: `xorg-server`, `xf86-video-fbdev`,
  `xf86-input-evdev`, `xcalc`, `dwm` (`docs/x11.md`). No Wayland docs found.
- Lesson: component crates by subsystem (process/signal/vm) match Kavrion's
  repo split; fbdev+evdev X11 path is a useful fallback smoke.

## SaeOS (sae-os/saeos, AGPL-3.0-only, 2 stars)

- Experimental Rust x86_64 OS (BIOS/UEFI via Limine, Nix run); interactive
  shell.
- **Opt-in software-rendered desktop**: `make dev IMAGE=sway` builds a UEFI
  initramfs with Sway + foot on VirtIO GPU, VGA text console separate; two
  VTs each start a session (Ctrl+Alt+F1/F2), full sway keybinds; uses LLVM/
  libc++/wayland-scanner build ports; screenshots in docs.
- Lesson: a minimal Sway+foot software session is a compact target for
  validating generic Wayland on virtio-gpu with no GPU acceleration; AGPL
  license means designs/tests only, don't copy code into GPL-3.0/commercial
  Kavrion without legal review.

## DragonOS (DragonOS-Community/DragonOS, GPL-2.0, 1,244 stars)

- Rust kernel, Linux ABI, cloud/agent-sandbox focus; Ubuntu 24.04 rootfs with
  apt, glibc/musl dynamic/static, mainstream languages; MySQL/ClickHouse/
  Redis run unmodified; Cube Sandbox + Docker; **namespaces, cgroup v2,
  seccomp, eBPF/kprobes/uprobes/tracepoints/perf_event_open, netns/veth/
  bridges, nftables/conntrack, virtio-vsock, overlayfs, virtio-fs, FUSE, ext4,
  tmpfs, procfs/sysfs/cgroup2, virtio-balloon, OOM killer**; eBPF/observability.
- Graphics: only `driver/video/fbdev` + fbcon + virtio-gpu driver; **no
  DRM/Wayland**. Strong reference for cloud-native/kernel feature breadth,
  not desktop.
- License GPL-2.0 (not GPL-2.0-or-later per GitHub; check before reusing code
  with GPL-3.0-or-later/commercial Kavrion).

## KontsnorOS (Kontsnor/KontsnorOS, GPL-3.0, 0 stars)

- Rust POSIX + Linux ABI kernel (150+ syscalls: clone3, epoll, timerfd, ...)
  with self-hosting native Rust toolchain; boots stock Arch and Alpine rootfs
  (glibc & musl), GNU bash/Python/coreutils; container runtime; Wine
  primitives; VRAM mmap + framebuffer (fbdoom). No Wayland/graphics stack.
- Lesson: stock Arch rootfs can boot with ~150 syscalls; framebuffer-only
  graphics. Early/experimental, verify claims.

## OchraOS (Kocurowy96/OchraOS, kernel GPL-2.0-only mixed SPDX, 2 stars)

- Almost a Kavrion twin in goals: from-scratch Rust kernel, Linux ABI
  (target Linux 6.12, `uname` reports Linux 6.12.0-ochra for glibc),
  framekernel with `unsafe` in `ochra-frame`, safe Rust rest enforced by CI;
  SMEP/SMAP/UMIP/NX/W^X/KASLR, SMP; x86_64 UEFI (Limine then own
  `ochra-boot`); Arch-based userspace plan with merged `/usr`, pacman in
  container (A/B EROFS system + ext4 data) or classic, own Wayland compositor
  **OchraWM** planned (stage 6), Wine/Proton/Steam goal, LinuxKPI-style driver
  layer at stage 8.
- State: stage 3/9 (QEMU boot, BusyBox, NVMe/SATA; no graphics/installer/
  releases). Honest roadmap and decisions docs; compare kernels' TCB crate
  approach and A/B installer plans. Kernel GPL-2.0-only needs license care.

## FreeTNU (tnuproject/freetnu, BSD-2-Clause, 0 stars)

- Rust x86_64 Unix-like kernel + own base system (init `bootd`, bash-like
  `tsh`, coreutils, `tpkg`, OTA, snapshots, TUI installer), Limine BIOS/UEFI
  ISO, 0.1.0 release. Not Linux ABI (own userland, universev2 packages).
- **docs/desktop-kde-wayland.md is a gift to Kavrion**: status "KDE Plasma on
  Wayland not possible yet" with a table of kernel requirements: DRM/KMS
  `/dev/dri/card0` (modeset, dumb buffers, page flips, DRM master) used by
  KWin/SDDM; render node `/dev/dri/renderD128` + GBM for Mesa; evdev (done);
  udev sysfs + `NETLINK_KOBJECT_UEVENT` for libinput/KWin; seat/VT management
  (`VT_SETMODE`, `KDSKBMODE`; seatd/elogind); `memfd_create` + sealing;
  `timerfd`/`signalfd`/`eventfd`; `inotify`; AF_UNIX `SCM_RIGHTS` +
  `SO_PEERCRED`; threads/futex/SMP; audio/NetworkManager userspace. X11 with
  lightweight WMs works today (only `/dev/fb0`).
- Use this table to audit Kavrion gaps; see
  `08-wayland-kernel-requirements.md`.

## Moss (hexagonal-sun/moss-kernel, MIT, 1,973 stars)

- AArch64 Async Rust Unix-like Linux-compatible kernel: all non-trivial
  syscalls are `async fn`; sleepable functions `.await`; compiler enforces
  no spinlock held across sleep (deadlock class eliminated); futures wrap in
  `.interruptable()` for signals. EEVDF UP+SMP with IPIs, CoW, async VFS,
  ext2/3/4 read + partial write, FAT32 RO, tmpfs, devfs, procfs; 109 Linux
  syscalls; runs dynamically linked Arch Linux AArch64 userspace (bash,
  busybox, coreutils, ps, top, strace via ptrace); `libkernel` host unit tests
  (230+) decoupled from arch; `usertest` guest suite; roadmap TCP/IP, RW FS,
  systemd bringup.
- Lesson: async-in-kernel design is a serious alternative for avoiding
  blocking/lock bugs in drivers/fs/net; Rust's Send/borrow rules enforce it.
  No graphics. Strong reference for scheduler/IPC design and host-testable
  arch-independent library split.

## Kerla & FTL (nuta/, Kerla 3,473 stars, FTL 328 stars)

- **Kerla**: monolithic Rust x86_64 kernel aiming Linux binary compatibility;
  process concepts, common syscalls, initramfs root, tmpfs/devfs, smoltcp
  TCP/IP, tty/pty, QEMU/Firecracker; no disk; Docker-image rootfs experiment;
  SSH demo. Explicitly no longer maintained; author moved to **FTL**.
- **FTL**: new OS for clouds: small kernel (memory, vCPU, network
  multiplexing) + userspace "OS library" implementing Linux compat
  (process, VFS, TCP) per container/unikernel; hypervisor-shaped syscalls.
- Lesson: Kerla's early Linux-ABI Rust kernel is a classic reference (and
  shows limits of initramfs-only), FTL shows userspace-OS libraries; neither
  targets desktop.

## OchraOS/FreeTNU/Kontsnor/Lynux/rukernel/FluOS/IRON/Rabbit/qunix/Nyx

- **Lynux** (Lyncredible/lynux, no license): Rust x86_64 Linux ABI kernel;
  runs Ubuntu zsh/coreutils/git/curl, ext4 on virtio-blk, SMP, server image
  (sshd/gcc/python/node/rust); differential ABI tests against Linux reference
  kernel; no graphics. No license — do not copy; useful test ideas only.
- **rukernel** (tamnd/rukernel, GPL-2.0): R0 spec-only; ambitious Linux 7.3
  ABI generated from Linux source via `rk-abigen`, differential Linux oracle,
  `rk-frame` single unsafe crate budget 25k lines + Verus proofs, upstream
  cadence 63 days, Wine/Proton/Darwin goals, roadmap R5 systemd / R10 desktop.
  Pure design reference; verify feasibility claims.
- **FluOS** (Apache-2.0): Rust x86_64 Linux syscall ABI for static musl
  binaries (~100 syscalls), zsh/oh-my-zsh/starship; Limine UEFI; framebuffer
  console; Flutter shell planned. Small ABI surface proof.
- **IRON OS** (GPL-3.0): Rust x86_64/x86-32/AArch64, Linux ABI for binaries,
  own desktop (`iron-desktop`) and browser, own bootloader; not Wayland.
- **Rabbit** (GPL-2.0): Rust x86_64 kernel running Linux binaries, AI agent
  policy enforcement + inference runtime; not a desktop reference.
- **qunix** (Apache-2.0, M0): monolith Rust; Linux drivers in isolated
  userspace with IOMMU-constrained DMA; source-level Linux compatibility via
  qunix headers + DKMS-like M6; too early.
- **Nyx** (Apache-2.0, 12 stars): Rust x86_64 OS on real Intel laptop; own
  kernel/userland, Intel Gen9 3D GPU engine, Wi-Fi, HTTPS via rustls,
  Meridian desktop, quantum terminal experiments; not Linux ABI/Wayland.
  Shows real-hardware driver cost.
- **Trames runtime** (GPL-3.0): userspace Linux kernel/execution layer on
  Apple/Linux/Windows/Android hosts, with Wayland compositor/Vulkan/media
  services; adjacent architecture, not bare metal.

## Non-Rust benchmarks (for context, not prior art to copy)

- **Managarm** (C++), **Tilck** (C), **FreeBSD/LinuxKPI** (C, DRM drivers via
  LinuxKPI), **WSL1** (syscall translation), **gVisor** (userspace kernel).
  Useful comparisons for ABI translation/userland kernels; not Rust.

## Cross-cutting lessons

1. ABI breadth ≠ desktop: DragonOS/Kontsnor/FreeTNU run lots of Linux
   software but lack DRM/KMS; Zinnia/Ferrite/Rux/Ferrix/Scarlet/justOS/SaeOS
   crossed the graphics/session gap. Kavrion already crossed generic Wayland
   but must keep DRM/dma-buf/udev/seat/inotify semantics complete.
2. Componentization by subsystem (StarryOS, Ferrix, Kavrion) and host-testable
   arch-independent libraries (Moss `libkernel`, Kavrion `libs/*`) pay off.
3. Honest stage tables, ENOSYS registers, and evidence-per-claim are standard
   among the credible projects (FreeTNU, OchraOS, Rux, Ferrix, Asterinas,
   Kavrion HANDOFF).
4. Licenses vary; keep provenance notes when borrowing.
