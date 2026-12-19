# Redox OS dossier

Snapshot: 2026-12-18. Build system repo: https://github.com/redox-os/redox ·
Upstream GitLab: https://gitlab.redox-os.org/redox-os · Site:
https://www.redox-os.org · Book: https://doc.redox-os.org/book/ · License:
MIT · Architecture: x86_64 (aarch64 work; verify current status).

## What it is

An open-source operating system written in Rust using a **microkernel**
architecture, aiming to be reliable, secure, usable, correct and free;
inspired by seL4, MINIX, Plan 9, Linux and BSD. It is not just a kernel: a
full OS with components (filesystem, display server, core utilities) and
**source code compatibility** with many Rust, Linux and BSD programs (not
Linux binary ABI).

## Components (README ecosystem table)

| Component | Notes |
|---|---|
| Kernel (`redox-os/kernel`) | Microkernel written in Rust |
| `base` | Essential system components and **drivers in userspace** |
| RedoxFS | Default filesystem |
| **relibc** | C POSIX library written in Rust, source compatibility layer |
| Ion | Default shell |
| pkgutils | Package manager |
| **Orbital** | Display server and window manager (own protocol, not Wayland) |
| Redoxer | Tool to develop/run Redox from Linux |
| Cosmic apps | Redox uses COSMIC desktop apps (ported/source-built) |

Docs: book covers Podman build, hardware support, QEMU/real hardware,
trying out, build system reference, developer FAQ. Screenshots show Orbital
visuals and COSMIC programs (cosmic-term, cosmic-edit, image viewer).

## Wayland / graphics status

- Display server is **Orbital** (its own protocol and window manager);
  no Wayland support found in the README/ecosystem overview at snapshot.
  COSMIC apps are used as applications, not evidence of Wayland compositor
  support. (If Wayland work exists in separate repos/branches, verify before
  citing.)
- Not a Linux ABI target (relibc + source compatibility); binary Linux
  programs do not run unmodified.

## Lessons for Kavrion

1. **Microkernel + userspace drivers** is the opposite tradeoff to Kavrion's
   framekernel: strong isolation but IPC overhead and large ecosystem effort;
   Kavrion's KMA + (long-term) IOMMU-isolated ring-3 drivers (Ferrix model)
   is a middle ground.
2. **relibc** shows the cost of not being Linux-ABI compatible: an entire C
   library/userland port is needed; Kavrion's decision to implement Linux ABI
   at the syscall boundary is validated by the ecosystem size difference.
3. Redoxer / Podman build and book docs are a good model for developer
   ergonomics and documentation around a Rust OS.
4. MIT license: attribution-friendly, but code is written for a different ABI
   and kernel model; study designs rather than porting.

## Sources

- https://github.com/redox-os/redox (`README.md`)
- https://www.redox-os.org · https://doc.redox-os.org/book/
- https://gitlab.redox-os.org/redox-os/kernel (+ `base`, `relibc`, `orbital`)

## Source structure and patterns

Full map: [`../_shared/kernel-structures.md`](../_shared/kernel-structures.md); cross-kernel catalog: [`../_shared/design-patterns.md`](../_shared/design-patterns.md).

- Microkernel Rust OS with userspace drivers (`base`), RedoxFS, relibc (C POSIX lib in Rust), Ion shell, pkgutils, Orbital display server, COSMIC apps; build system repo + GitLab upstream. Own ABI/source compatibility, not Linux binary ABI.
- Patterns: minimal kernel + userspace drivers/services via IPC; source-level POSIX compatibility via relibc; own display server protocol; long-lived ecosystem example of microkernel tradeoffs.
