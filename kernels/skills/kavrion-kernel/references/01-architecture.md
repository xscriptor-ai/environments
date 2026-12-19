# 01 — Architecture essentials

Sources: `kernel-meta/docs/03-arquitectura.md`, `01-vision-y-alcance.md`,
`16-roadmap-y-hitos.md`, `24-abi-modulos-kavrion.md`, `kernel-abi/src/identity.rs`,
and current repo docs. Design docs may lag implementation; verify in code.

## Product and identity

- Product: **Kavrion**; distro: **X Linux**; org `kavrion`; internal namespace
  `kernel` / `kernel-*`; repo layout `repos/<repo>` is required by the build.
- Dual license: GPL-3.0-or-later / commercial `Kavrion - X - Xscriptor`.
- Linux ABI compatibility at the userspace boundary, **no Linux KABI**: the
  kernel never loads Linux modules (`nvidia.ko`, DKMS). Own loadable module
  ABI: KMA (see `24-abi-modulos-kavrion.md`, `kernel-core/src/kma`,
  `kernel-libs/kma`).
- Identity lives in `kernel-abi/src/identity.rs`:
  `SYSNAME="Linux"` (needed by glibc/systemd/NetworkManager/iproute2),
  `PRODUCT="Kavrion"`, `PRODUCT_VERSION="0.1.0"`,
  `RELEASE="0.1.0-kavrion"`, `VERSION="#1 Kavrion 0.1.0"`,
  `MACHINE="x86_64"`, plus `VERSION_LINE`, `OS_RELEASE`, `VERSION_SYSCTL`.
  `uname(2)`, `/proc/version`, `/proc/sys/kernel/{ostype,osrelease,version}`
  consume these. systemd warns/taints `old-kernel` because 0.1.0 < 5.14:
  benign, do not fake a Linux version to silence it without owner decision.

## Framekernel style

Monolithic address space with intra-kernel separation (adapted from
Asterinas/OSTD):

- **kernel-core (TCB)**: MMU/page tables, IRQ, DMA, context switch,
  synchronization, MMIO, CPU primitives, timers/clock, KMA loader, user
  copies (`user_space`). **Only place with `unsafe`** (plus approved arch
  modules), every block with `// SAFETY:`.
- **kernel services (safe Rust)**: syscalls, VFS/filesystems, net, drivers,
  DRM, scheduler policy, security, composed by crate `kernel`.
- Design components (some map to current crates/dirs): `kernel-abi`,
  `kernel-core`, `kernel-boot`, `kernel-fs` (+ VFS), `kernel-net`,
  `kernel-drivers`, `kernel-gfx` (DRM/compositor), `kernel-libs` (KMA),
  `kernel-user`, `kernel-tools`, `kernel` (glue, process/fd/vfs/drm/input,
  virtio drivers), `libs/*` (pure reusable libraries: `ext4-ro`,
  `free-list-alloc`).

## Dependency limits (hard)

```text
kernel-abi      -> (nothing)
kernel-boot     -> (nothing)
kernel-core     -> kernel-abi, kernel-boot
kernel-fs       -> kernel-abi, kernel-core
kernel-net      -> kernel-abi, kernel-core
kernel-drivers  -> kernel-abi, kernel-core
kernel-gfx      -> (nothing for now; future kernel-abi/kernel-core)
kernel-libs     -> (nothing)
kernel-user     -> kernel-abi
kernel-tools    -> std
kernel          -> kernel-abi, kernel-boot, kernel-core, kernel-fs, kernel-net,
                   kernel-drivers, kernel-gfx, kernel-libs
                   (optional stub: uefi = "=0.42.0", vendored)
```

No cycles. Only `kernel` composes services. Do not add external crates;
`libs/*` are independent `no_std` crates with host tests and no dependency on
kernel/hardware.

## Trust boundaries and security model

| Boundary | Trust | Control |
|---|---|---|
| userland -> kernel | untrusted | pointer validation, `copy_from_user`/`copy_to_user`, EFAULT, user page-fault recovery |
| kernel -> hardware | untrusted DMA | IOMMU/VT-d domains per BDF, descriptor validation; strict DMA isolation still open |
| network -> kernel | untrusted | bounded parsers, no trusting lengths |
| firmware -> kernel | semi-trusted | validate ACPI tables/checksums |
| build -> artifact | trusted if signed | pinned toolchain, vendored deps, SBOM/signing pending for release |
| modules | own KMA only | no Linux KABI, no Linux modules |

Implemented security primitives in `kernel/src`: `process/seccomp` (BPF),
`process/file_caps`, `process/cred`, `vfs/permissions`, `syscall/namespace`
(mount + UTS real; other namespaces honest `EINVAL`/`ENOSYS` until needed),
cgroup2 (`kernel-fs/src/cgroup2`), capabilities (`capget`/`capset`),
SMEP/SMAP/UMIP/NX/W^X, guard pages, KASLR/ASLR/higher-half status per roadmap
(check code/docs; higher-half and KASLR were still open/debt earlier in
design). TCB-friendly object model: handles/capabilities, not raw global
pointers (inspired by vibeOS/Asterinas).

## Boot flow (current)

UEFI firmware -> `BOOTX64.EFI` stub (`kernel/src/bin/uefi.rs`, feature
`uefi`, vendored `uefi = "=0.42.0"`) captures LoadOptions (UTF-16LE/ASCII) and
exits to kernel -> kernel boot (`kernel-boot`, `kernel-core/src/arch/x86_64`)
-> `/proc/cmdline` from `kernel/src/init.rs` -> optional initramfs
(`repos/kernel-packaging/initramfs/init.c`, freestanding) resolves
`root=`/UUID/LABEL or scans ext4 block devices, mounts root RW + pseudo-fs,
sets up resolv.conf, execs `/usr/lib/systemd/systemd` -> systemd 262 ->
`multi-user.target` / login.

Installed-boot path: GPT ESP (FAT32) + ext4 root; KBI (Kavrion Boot Image)
deployed via `systemd-boot` with `root=UUID=...`; UKI was evaluated and
discarded (ADR-0026). LUKS and btrfs are out of the MVP; root is ext4.

## Address space and memory (design + practice)

- Kernel virtual layout (design): userland low half; direct map at
  `0xffff_8000_0000_0000`; vmalloc/heap `0xffff_a000_...`; kernel text/data
  RO/W^X `0xffff_c000_...`; per-CPU `0xffff_ff00_...`.
- Implementation notes: earlier docs mention 256 MiB high user region and
  `MAX_VMAS=256`; **code uses 1 GiB and `MAX_VMAS=1024`** (docs were being
  synchronized; trust `docs/estructura.md`/code).
- Page cache: LRU `O(log n)` via `BTreeSet<(last_used, Key)>` in
  `kernel/src/page_cache`, `DEFAULT_CAPACITY=4096` pages (16 MiB), bypass
  for reads >= 128 KiB; `brk` shrink releases fully unused frames; ext4 has
  inode and directory caches (`dir_cache.rs`, LRU 16384 entries).
- KMA: `kernel-core/src/kma` loader with real module loading, audit/test
  fixtures; KMA-M3 closed in VM; keep module ABI separate from Linux.

## Performance baseline

- Boot (release KVM, installed image): ~28 s wall; `Startup finished in
  250ms (kernel) + 24.897s (userspace) = 25.148s`. Phases: firmware 0.5 s,
  UEFI stub 0.6 s, kernel -> userland 0.8 s, systemd start 1.2 s, local-fs
  11.8 s, sysinit 22.4 s, basic 22.9 s, multi-user 25.9 s, login 26.3 s.
- Ext4 dir cache effect: `stat /usr/bin/ls` 1.004 ms -> 0.068 ms;
  `scandir+stat /usr/bin` 1365.6 ms -> 186.7 ms.
- Kernel time is tiny; userspace dominates boot. Optimize with measurements
  and preserve tests. Cache expiry is O(1)-style LRU now; keep it that way.
