# 08 — What a non-Linux kernel needs to run Wayland/X11

Synthesized from FreeTNU `docs/desktop-kde-wayland.md`, Zinnia (Weston/XFCE),
Ferrite (labwc/wlroots), Rux (Ubuntu GNOME Wayland), Ferrix (hyprix/Yoru),
Scarlet (wayland-bridge), justOS (wl-test), SaeOS (Sway/foot), Asterinas DRM
docs/PRs, and Kavrion's own Wayland smoke criteria. Use as an audit checklist
for Kavrion; items already implemented in Kavrion are marked per HANDOFF
snapshot 2026-12-17 (verify in code before claiming).

## Layer 0 — Linux ABI plumbing Wayland clients rely on

| Requirement | Used by | Kavrion status (verify) |
|---|---|---|
| ELF64 loader, dynamic `ld.so`, `PT_INTERP`, static-PIE, auxv | glibc/musl apps, libwayland client | done (dynamic loader, static-PIE for ldconfig) |
| `memfd_create` + `F_ADD_SEALS`/sealing, `shm_open` (`/dev/shm` tmpfs) | `wl_shm` buffers, Wayland pools | implemented (check sealing edge cases) |
| `mmap` `MAP_SHARED` (anon + file), writable tmpfs shared maps, `msync`, `mprotect`, `munmap` rounding, `mremap` | Mesa/LLVM, Wayland shm, GBM | `MAP_SHARED|PROT_WRITE` tmpfs fixed; `mremap` done (needed by Mesa) |
| `epoll`/`poll` + `eventfd`/`timerfd`/`signalfd`, edge/oneshot semantics | libwayland, compositors, Qt, GLib | implemented; EPOLLET precision/EPOLLONESHOT status per HANDOFF |
| `futex` (PI/robust), threads (`clone`/`clone3`), TLS, signals (`siginfo`, `SA_RESTART`, altstack) | toolkits, Mesa, compositors | implemented broadly; `rseq`/robust-list debt per F2.2 notes (verify) |
| AF_UNIX stream/dgram/seqpacket, `SCM_RIGHTS` fd passing, `SO_PEERCRED`/`SO_PASSCRED`, abstract sockets | Wayland socket, D-Bus, logind | implemented incl. seqpacket, cross-slot FdObject |
| `inotify` (per `(fs_id, ino)`), `fanotify` not required | Qt/KDE, GLib file watching, udev alternatives | real inotify implemented (shim removed); check CLOSE_WRITE/ftruncate edge cases |
| `openat2`, `faccessat2`, `statx`, `readlink`, `/proc/self/fd`, memfd seals via fcntl | glibc, libwayland, Mesa | mostly implemented; `openat2` accepts known RESOLVE_* |
| `prctl`, creds, capabilities, seccomp (compositors sandbox clients) | compositors, systemd services | implemented (seccomp BPF, file caps) |
| `unix` socket names in `$XDG_RUNTIME_DIR`, permissions/ownership checks | Wayland session security | VFS perms implemented; check directory umask/ownership semantics |

## Layer 1 — DRM/KMS (the big one)

| Requirement | Used by | Notes / prior art |
|---|---|---|
| `/dev/dri/card0` DRM device node, `DRM_IOCTL_VERSION`/`GET_CAP`/`SET_CLIENT_CAP`/`SET_MASTER`/`DROP_MASTER` | libdrm, GBM, compositors | Zinnia has full DRM mod.rs/plainfb; Asterinas `aster-drm`; Ferrite DRM/KMS/GEM; justOS `linux/drm.rs` |
| Resource enumeration: `GETRESOURCES`, `GETCRTC`, `GETENCODER`, `GETCONNECTOR`, properties (`GETPROPERTY`, `GETPROPBLOB`, atomic props) | modesetting, KWin, wlroots | Kavrion plan lists these; verify atomic property coverage |
| Framebuffer/GEM: `ADDFB2`, `RMFB`, `CREATE_DUMB`, `MAP_DUMB`, `DESTROY_DUMB`, GEM close/handle ops, mmap offsets | compositors software rendering | `aster-drm` GEM dumb; Ferrite GEM/syncobj |
| Modeset: legacy `SETCRTC`/`PAGE_FLIP` + atomic `ATOMIC` commit (props, fences) | KWin/wlroots/sway/Weston | Atomic is required by many modern compositors; legacy only may be enough for simple ones — test stock compositors |
| DRM master + VT switching semantics (`VT_SETMODE`, `KDSKBMODE`, VT_ACTIVATE), drop/master on session switch | logind/KWin/SDDM/seatd/libseat | FreeTNU lists seat/VT as missing; Kavrion needs `syscall/ioctl` tty VT support + logind integration; check `EPOLL`/vt events `VT_EVENT` |
| `renderD128` render node + GBM/EGL for Mesa; `dma-buf`/PRIME (`PRIME_HANDLE_TO_FD`, `FD_TO_HANDLE`), syncobj timelines/eventfd | hardware GL, Wayland `linux-dmabuf`, DMA-BUF protocol | Asterinas PR #4518 (open) — foundation for Wayland hardware buffers; Ferrite has syncobj timelines; **not required for llvmpipe/wl_shm software sessions** |
| EGL/GLES on llvmpipe via DRM dumb/surfaceless/GBM? Mesa software EGL can run with `EGL_PLATFORM=surfaceless` or GBM+llvmpipe depending on client (`wl_shm` doesn't need EGL at all) | apps, compositors | Kavrion `mesa-smoke.py` green (llvmpipe LLVM 23.1.5); check GBM fallback paths |
| Dumb-buffer mmap write-combining / page flip vblank events | compositor presentation | Kavrion virtio-gpu 2D + DRM dumb validated; real GPU drivers out of MVP |

Minimal software Wayland path: DRM/KMS dumb buffers (or even `wl_shm` + a
compositor backend using DRM dumb) + evdev + memfd/shm + epoll/timerfd +
logind/seat (or direct VT) + D-Bus. Hardware acceleration adds render nodes,
GBM, PRIME/dma-buf, syncobj, GPU drivers.

## Layer 2 — Input, seat, udev

| Requirement | Used by | Kavrion status (verify) |
|---|---|---|
| evdev `/dev/input/event*`, `EVIOCG*` ioctls (id, name, abs/rel/key bits), `poll`/epoll readability, LED/FF optional | libinput, compositors | virtio-input + evdev implemented (F4.2); verify ioctl breadth and timestamps |
| udev/sysfs: `/sys/class/input`, `/sys/class/drm`, `/sys/class/tty`, `uevent`, `NETLINK_KOBJECT_UEVENT`, devtmpfs nodes, `ID_INPUT`/`ID_PATH` properties computed by udev userspace | libinput, KWin/SDDM, logind | uevent/netlink + sysfs implemented; udev identifies interfaces; DRM sysfs entries may need expansion |
| `libudev-zero`/eudev/udev compatibility: `inotify` on `/sys`/`/dev`, `stat`, `readlink` | udev in rootfs | inotify real; check `/sys` inotify/uevent delivery |
| Seat/VT: `logind` (systemd) or `seatd`/`elogind`; `/dev/tty*` + `VT_*` ioctls; `TIOCCONS` maybe; `uaccess` ACLs for `/dev/dri/*`, `/dev/input/*`; `XDG_RUNTIME_DIR` perms | compositors via libseat | logind/seat checks green in `wayland-smoke`; polkit/journal ACL known limits; ACL support on VFS? verify `setfacl`/xattr acl semantics for logind `uaccess` |
| `xkbcommon` (pure userspace, needs `mmap`/locale files), keymap from evdev codes | compositors, toolkits | userspace only; justOS/Scarlet provide US keymap patterns if compositor needs it |

## Layer 3 — Session/services

- systemd user session (`systemd --user`), D-Bus user + system bus
  (dbus-broker), `XDG_RUNTIME_DIR`, `XDG_SESSION_TYPE=wayland`,
  `/run/user/1000`, PAM/logind, journald; D-Bus needs AF_UNIX SCM_RIGHTS,
  creds, `SO_PEERCRED`, `epoll`, timers.
- Portal/xdg-desktop-portal optional for sandboxed apps; PipeWire/WirePlumber
  for audio (userspace but needs timerfd/eventfd/inotify/memfd/uevent).
- XWayland optional for legacy X11 apps (needs DRM + wayland + shm).

## Testing layers (recommended for Kavrion)

1. **Kernel unit/ABI tests** (host) for structs, ioctl encode/decode, VFS,
   socket semantics.
2. **Generic wayland smoke** (already green): systemd --user, logind, seat,
   D-Bus, weston-headless, wayland-info, wl_shm.
3. **Stock client smoke** (justOS pattern): compile a tiny C/Rust Wayland
   client against real `libwayland-client` + `libxkbcommon` + xdg-shell,
   render a patterned wl_shm surface, verify log + screenshot pixels (no
   compositor coupling).
4. **Real compositor matrix** (optional, installable via xpm): sway (wlroots),
   Weston, labwc, KDE Plasma, GNOME; verify `WAYLAND_DEBUG`, screenshots,
   input injection. Keep optional per policy; failures become generic ABI
   fixes, not compositor hacks.
5. **Hardware/modeset matrix**: QEMU virtio-gpu, bochs/simpledrm, OVMF GOP on
   real hardware; atomic modeset checks; VT switch tests; XWayland optional.

## Common failure signatures to watch

- `DRM_IOCTL_MODE_*` returns ENOTTY/EINVAL → missing ioctl/property in DRM.
- Compositor exits on `GBM`/`EGL`/`renderD128` missing → expected for hardware
  GL without render node; ensure software path works and document.
- `libinput` sees no devices → evdev ioctl/sysfs/uevent gap.
- `logind` refuses session/seat → D-Bus creds, `/proc` info, VT ioctls,
  cgroup/device ACLs.
- `inotify` misses writes → watch key `(fs_id, ino)` and CLOSE_WRITE semantics.
- `Timerfd`/`eventfd` wakeups lag or lost → timer delivery with `IF=0` or
  epoll wake edge bugs; verify clock/timers.
- D-Bus/GLib crashes → AF_UNIX creds/fd passing/SCM_RIGHTS or poll completion
  slot bugs (Kavrion hit this; fixed with `resource_slot_for`).
