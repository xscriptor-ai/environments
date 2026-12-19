# SaeOS dossier

Snapshot: 2026-12-18. Repo: https://github.com/sae-os/saeos · Site:
https://saeos.dev · License: AGPL-3.0-only · Stars: 2 · Active (pushed
2026-12-17) · Architecture: x86_64 (BIOS and UEFI via Limine, QEMU/Nix).

## What it is

Small experimental x86_64 operating system written in Rust; explores the whole
stack from boot and memory management to scheduling, userspace and
filesystems. `nix run` boots UEFI, `nix run .#bios` BIOS; creates persistent
`target/disk.img` (`DISK=none` to skip). Normal boot opens an interactive
shell; run `help`.

## Wayland desktop recipe (docs/sway.md)

- Opt-in **software-rendered desktop**: `make dev IMAGE=sway` builds a
  separate UEFI initramfs and boots QEMU with 1 vCPU, 2 GiB RAM, E1000
  networking (`SMP=2 NET=none` for isolated 2-CPU setup).
- First build downloads LLVM sources to build SaeOS compiler builtins and
  libc++ headers; target desktop ports build Clang, LLD, LLVM tools, CMake,
  Meson, Ninja, pkg-config, patch, gperf, wayland-scanner, glib-mkenums,
  Python 3, ncurses tic, tar/xz/bzip2.
- QEMU VGA text console vs VirtIO GPU are separate displays: log in as
  `sae`/`1234`, type `sway`, select VirtIO GPU in View menu to see the dark
  blue workspace; Super+Enter spawns a native `/bin/sh` `foot` terminal;
  `swaymsg -t get_tree` works.
- Multiple VTs: Ctrl+Alt+F1/F2 switch consoles; each VT can run its own sway
  session (second user `guest`, password `1234`); Super+Shift+E exits the
  compositor. VTs, input, seat, wayland-scanner/glib-mkenums builds, Sway
  keybindings all working. Docs include screenshots of two foot terminals
  and guest session.
- Uses Sway + foot on virtio-gpu with **software rendering** (llvmpipe-like
  stack), no GPU acceleration; image keeps dev passwords public — lab only.

## Lessons for Kavrion

1. Sway+foot is the smallest realistic stock Wayland compositor target for a
   software-rendered session; a great first optional compositor smoke after
   the generic Wayland smoke and stock-client test.
2. It validates multi-VT + seat/VT switching with independent Wayland
   sessions — relevant to Kavrion's seat/VT and input audit.
3. Build recipe for the userland stack (Clang/LLVM/libc++/wayland-scanner/
   glib-mkenums/Meson) is a checklist for lab image dependencies.
4. **AGPL-3.0-only**: designs and tests are reference only; do not copy code
   into GPL-3.0-or-later/commercial Kavrion without legal review.

## Sources

- https://github.com/sae-os/saeos
- `docs/sway.md`, `docs/README.md`, `docs/build.md`, `docs/kernel-roadmap.md`
- https://saeos.dev

## Source structure and patterns

Full map: [`../_shared/kernel-structures.md`](../_shared/kernel-structures.md); cross-kernel catalog: [`../_shared/design-patterns.md`](../_shared/design-patterns.md).

- Workspace: `kernel/`, `shared/{crypto,elf,vdso-abi}`, `tools/{c-api-core,c-api-macros,mkheaders,host-tests,kani-buddy,kani-mapping,kani-ring,mkinitramfs,ratconf}`, `userspace/{init,getty,login,sh,coreutils,ldso,libcrypto,libopenssl,libsaeos,sshd,hello}`, `initramfs/`, `configs/*.toml`.
- `kernel/src/{arch/x86_64 (39), boot, boot_test/{dma_msi,iommu,pci,smp,smp_stress,user}, collections, crypto, drivers/{virtio*,pci,fb,font,hda,ac97,seat,vt,tty,xhci,vfio,vga,keyboard,mouse,serial,console}, exec/{elf,stack}, fs/{cache,dcache,credentials,devfs,event_fds,...}}`.
- Patterns: shared crates for crypto/ELF/vDSO between kernel and userspace; Kani tooling crates for ring/mapping/buddy; boot self-test suite (`boot_test/*`) run under QEMU; native display API documented as adapters/permissions, Rust API, raw ioctl record ABI, GPU-wide modesetting, async presentation, graphical VTs, local client buffers; C ABI header generation (`mkheaders`, `c-api-*`); coreutils/ldso/sh/sshd own userland.
