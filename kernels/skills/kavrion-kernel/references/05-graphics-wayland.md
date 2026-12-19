# 05 — Graphics, DRM/KMS and generic Wayland desktop

Sources: `kernel-meta/docs/11-graficos.md`, `20-plan-f4-graficos.md`, the
"criterio de escritorio Wayland" section of `HANDOFF.md`, repo docs of
`kernel-gfx`, `kernel/src/drm`, `kernel/src/input`, `kernel-tests` smokes.

## Policy: generic Wayland/Linux, not a compositor-specific kernel

Owner decision (2026-12-15, recorded in HANDOFF):

- **Hyprland is neither a dependency nor an integration target.** The goal is
  that generic Wayland/Linux is installable and that any Wayland desktop
  (Hyprland, Sway, Plasma Wayland, GNOME, etc.) installs via xpm and starts as
  a standard session.
- The kernel exposes **only generic interfaces**: DRM/KMS, evdev, memfd/shm
  (writable shm), epoll/eventfd/timerfd, futex, D-Bus/logind/seat via systemd.
  Nothing specific to Hyprland, wlroots, or a particular compositor in kernel
  or base image.
- Compatibility layer is the standard Linux stack: DRM/KMS + libdrm + GBM +
  EGL/GLES (Mesa llvmpipe) + libinput/libseat + Wayland + systemd/logind +
  xkbcommon/fontconfig; the user chooses the compositor.
- Graphical smokes validate a **generic Wayland session**; Hyprland is at most
  an optional compatibility test, never a required build/boot dependency.
- No default desktop is integrated or preinstalled in X Linux; packages and
  sessions are installable via xpm and a standard session entry is offered.
- **equisdots** is an optional later layer (package/profile/session/scripts
  outside kernel/base image). Any kernel shortcoming found by integrating it
  is fixed in the kernel as a generic ABI/interface, never with equisdots
  code in the kernel or base image.
- Same principle for NVIDIA: no `nvidia.ko`, no LinuxKPI in kernel; GOP
  framebuffer or passthrough for real NVIDIA hardware is the documented path
  (ADR-0007/0011/0020). Real GPU acceleration is outside the MVP.

## Implemented pieces (verify exact status in HANDOFF/code)

- **Framebuffer/GOP console**: `kernel/src/gfx/` + `kernel/src/virtio_gpu`?
  GOP framebuffer from UEFI, text console output to serial + framebuffer;
  `fbcon` equivalent in kernel/drivers.
- **DRM/KMS**: `repos/kernel/src/drm/` (`backend/`, `file/`, `ioctl/`,
  `virtio/`), `repos/kernel/src/virtio_gpu/`, `repos/kernel/src/uapi/drm`
  (in `kernel-abi`? check), `repos/kernel-gfx/src/drm/` (`uapi/`, `mock/`),
  `/dev/dri/card0` via virtio-gpu 2D; DRM dumb buffers, mmap, GETRESOURCES/
  GETCRTC/GETENCODER/GETCONNECTOR/ADDFB2/RMFB/CREATE_DUMB/MAP_DUMB/
  DESTROY_DUMB/SETCRTC/PAGE_FLIP/ATOMIC props/GETCAP/GETVERSION as per
  plan; GEM handles -> mmap; render node `/dev/dri/renderD128` status per
  docs (was future; DRM PRIME/dma-buf is a known gap vs Mesa/hardware).
- **virtio-gpu**: 2D commands (GET_DISPLAY_INFO, RESOURCE_CREATE_2D,
  TRANSFER_TO_HOST_2D, RESOURCE_FLUSH, SET_SCANOUT); virgl/venus 3D not in
  scope.
- **Input**: `kernel/src/input/` (`queue/`), virtio-input + evdev
  `/dev/input/event*`, EVIOCG* ioctls, timestamps/sync events, keys/mods;
  PS/2/xHCI HID paths where present; libinput is userspace (no libinput in
  kernel).
- **Mesa llvmpipe / EGL / GLES**: validated in lab (`mesa-smoke.py` green:
  llvmpipe LLVM 23.1.5, pixel 0,128,255,255). Mesa requires `mremap` (now
  implemented for Mesa/LLVM), writable shared memory, epoll/eventfd/timerfd,
  futex, etc.
- **Generic Wayland session**: `wayland-smoke.py` with
  `WAYLAND_SMOKE_SHIM=0` (shim no longer needed by default) green for
  logind, seat, user-manager, user-bus, weston-headless, wayland-info,
  wl-shm, etc. `F6_SYSTEMD_SHIM=0` also default in F6 smokes. This checks the
  standard stack rather than a particular desktop.
- **systemd user session**: `systemd --user`, `logind`/seat, D-Bus user bus,
  `XDG_RUNTIME_DIR`, `wl_shm`/memfd/mmap shared; D-Bus broker, dm-event,
  systemd-coredump sockets, `/dev/log` symlink, console lock, ldconfig
  static-PIE validated in earlier waves.

## What is still missing / fragile for real desktops

- Full DRM atomic/properties coverage, GEM/GBM, render node, DRM master/VT
  semantics, dma-buf/PRIME for hardware acceleration; current lab runs
  software rendering (llvmpipe) and virtio-gpu 2D.
- Real hardware GPU drivers (Intel/AMD/NVIDIA) are out of MVP; firmware GOP
  fallback works on real UEFI hardware in principle. Real hardware validation
  is pending.
- `EPOLLET` precision (per-fd generation vs global activity epoch) and
  `EPOLLONESHOT` were open items; check code before relying.
- Input stack completeness for libinput/libseat (udev uevents, sysfs input
  attributes, VT/SIGTTOU semantics, tty/seat management) — verify via
  wayland-smoke and compositor trials; seatd/elogind alternatives should be
  possible as pure userspace.
- `ping`/ICMP sockets missing (not graphics, but affects network desktop
  applets).
- polkit and journal ACL limitations; `shadow.service` ioprio fixed; monitor
  polkit errors as known limit in minimal `core` profile.
- Audio (PipeWire) and Bluetooth are userspace concerns but need kernel
  sockets/timers/uevents/inotify correctly; treat failures as ABI bugs, not
  desktop bugs.

## Rules for implementing graphics/desktop changes

1. Any new ioctl/syscall must be a **generic Linux ABI** addition with a
   minimal userland reproducer (C/Rust fixture against Linux headers where
   possible), not tailored to one compositor or toolkit.
2. Keep `kernel-gfx` free of compositor policy; compositor code in
   `kernel-gfx/src/compositor` is the minimal software compositor used by
   tests, not a product desktop.
3. Prefer validating with stock userland tools from Arch packages
   (`libdrm`, `mesa`, `libinput`, `libseat`, `weston`/`sway`/etc. installed
   via xpm in a lab rootfs) and keep compositor choices optional.
4. Record evidence: serial log + smoke markers (`mesa`, `wayland`, `WLCHK`,
   pixel checks). See `references/06-testing-validation.md`.
5. Update `kernel-gfx/docs`, `kernel/docs/tecnica`, and HANDOFF; note gaps
   (dma-buf/PRIME, render nodes, hardware) honestly.
6. If integrating equisdots/Hyprland later as an optional test, do it in a
   separate profile/package layer, never in kernel/base image. See
   `rust-kernel-prior-art` references for how other Rust kernels solve wayland
   (Ferrix hyprix, Ferrite labwc/DRM, Rux Ubuntu GNOME, Scarlet bridge, SaeOS
   Sway, Zinnia Weston).

## Hardware notes

- virtio-gpu 2D is the QEMU target; vkms/simpledrm style fallback may be
  simpler for portable Wayland; `ferrite`/`freeTNU` experience shows the
  minimum set: DRM/KMS + dumb buffers + evdev + memfd + timerfd/signalfd +
  inotify + AF_UNIX SCM_RIGHTS + uevents/VT seat.
- NVIDIA native acceleration is explicitly out (only firmware GOP or VM
  passthrough); do not introduce LinuxKPI or `nvidia.ko` support.
