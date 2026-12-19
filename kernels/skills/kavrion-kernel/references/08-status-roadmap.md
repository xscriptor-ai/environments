# 08 — Status and roadmap snapshot (2026-12-17/18)

**This is a snapshot, not authority.** Always re-read the latest
`### Punto de corte actual` in `kernel/.local/kernel-meta/HANDOFF.md` and
`kernel/docs/estado-y-roadmap.md`; if they disagree with this file, they win.

## Phases (design intent)

- F0: UEFI boot, ACPI, memory, framebuffer, serial console.
- F1: kernel core, tasks/threads, scheduler, timers, ELF loader, initramfs,
  tmpfs/devtmpfs, virtio-blk/rng/9p.
- F2/F2.1: dynamic glibc/bash/coreutils, signals, futex, poll/epoll,
  eventfd, mmap, dynamic loader, PTY, /proc.
- F3: ext4 RO/RW (no journal), overlay/persist, 9p, network client/server,
  DHCP, xpm local/HTTP/TLS/gpg, xpm-aur level 0.
- F4: software desktop (GOP console, virtio-gpu 2D + DRM dumb, evdev,
  software compositor); F4.4 Mesa llvmpipe/EGL deferred to F5/F6.
- F5: NVMe, xHCI/HID, e1000e, MSI-X, VT-d/IOMMU, AML/poweroff, APs online,
  KMA-M1/M2, release xtask dist; hardware physical pending.
- F6: Arch rootfs + systemd 262 multi-user/login, dbus-broker, udev,
  NetworkManager, Mesa, Wayland generic, sandbox, cgroup2/inotify/react
  netlink, KMA-M3, TPM2/Secure Boot in QEMU, packaging/xinstall/ISO profile,
  E2E install/autoinstall.

## Closed / validated by 2026-12-17 (release KVM unless noted)

- F0–F5 and F6 green in VM; F6 container ~42 s wall earlier, ~19 s after later
  optimizations; no-container + login verified; installed image boots in
  ~28 s (`Startup finished in 250ms + 24.897s = 25.148s`).
- Identity: `kernel-abi/src/identity.rs`; `uname -a` ->
  `Linux kavrion 0.1.0-kavrion #1 Kavrion 0.1.0 x86_64 GNU/Linux`;
  `hostnamectl` shows Kavrion/Linux 0.1.0-kavrion; sysname remains Linux;
  systemd taint `old-kernel` benign.
- Boot performance: ext4 dir cache + inode weak cache; stat/scandir times
  improved ~15x/7x; boot ~41 s -> ~28 s.
- Installer: `xinstall` validation strict, NetworkManager default, autoinstall
  strict, E2E `core` offline + `cidata` autoinstall green.
- Network: complete netlink ROUTE + GENERIC, sysfs/uevent with IFINDEX,
  NetworkManager connected (`lo`/`eth0`), DHCP + HTTP/TCP validated.
- Thread/poll completion fix (`resource_slot_for`) eliminated GLib/
  NetworkManager crash.
- Sysfs/devfs/tmpfs/procfs/cgroup2/overlay/9p present; new mount API
  (`fsopen` etc.) partly implemented; UTS + mount namespaces, seccomp, file
  caps, VFS permissions in sandbox work.
- Graphics: Mesa llvmpipe green; generic Wayland smoke green with shims off;
  DRM/KMS + virtio-gpu 2D + evdev + GOP console; vm launch script exists.
- Security/hardware in QEMU: KMA-M3, TPM2, Secure Boot (OVMF + swtpm) smokes
  green; sandbox/high smokes green.
- Packaging: `kavrion-kernel` / policy / scripts / xpm / xpkg built by
  `tools/build-packages.sh`; local `kavrion.db` repo; tests green.
- Docs synchronized across repos and workspace for 1 GiB high region /
  `MAX_VMAS=1024`, TPM, KMA-M3, sandbox, smokes, caches, boot cmdline,
  installer/ISO docs.

## Pending / open (owner decisions marked)

1. **Git**: pushes to `dev` done per owner; PR/merge `dev->main` is
   owner-only. Never run git ops unasked.
2. **ISO**: build real ISO with `mkarchiso` as root; validate interactive and
   autoinstall from medium; validate `full` profile and desktops (offline repo
   only covers `core`).
3. **xpm/xpkg**: integrate/commit `feature/kavrion-kernel`; publish signed
   `[x]` repo; decide release signing keys; `XPM_KAVRION=1` opt-in.
4. **Hardware**: physical UEFI hardware, real Secure Boot/TPM; SMP scheduler
   real (currently `-smp 1` focus/UP design debt), strict DMA isolation,
   real GPU drivers out of MVP.
5. **equisdots**: optional layer last, never coupled into kernel/base.
6. **Known limitations**: no ICMP `SOCK_DGRAM/RAW` (`ping`); external DNS not
   verified (host issue); LUKS/btrfs out of MVP; `old-kernel` taint 0.1.0;
   polkit/journal ACL limits; benign `kernel: enosys 467` (`open_tree_attr`)
   if still logged; page cache/cgroup/inotify/netlink fine semantics and
   fuzzing/LTP debt; xpm/xpkg publication.

## Useful historical artifacts

- HANDOFF sections: 2026-12-15 waves (performance/clock, services, DRM/Mesa/
  Wayland, sandbox/cgroup/inotify/netlink, KMA/TPM/SB/CI), 2026-12-16
  (packaging/initramfs/installer/ISO, network/UTS/syscalls, boot tuning),
  2026-12-17 (branding/login, identity/boot/xinstall, net/boot/integration).
- SESSION-LOG.md: chronological narrative (large; search by keyword).
- Logs: `cache/f6/logs/` (F6, mesa, wayland, sandbox, high, kma, tpm,
  secureboot, login), `cache/live-test/` (install/autoinstall/boot),
  `target/kernel-tests/` (smokes).
- Decisions: ADRs in `kernel-meta/docs/17-adrs.md`; internal non-public
  decisions index in `kernel-meta/decisions/`.

## How to refresh this snapshot

Run `scripts/current-handoff.sh`, then update this file only if asked to
maintain the skill. For routine work, cite HANDOFF directly instead of
copying dates/numbers.
