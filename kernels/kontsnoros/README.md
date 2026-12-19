# KontsnorOS dossier

Snapshot: 2026-12-18. Repo: https://github.com/Kontsnor/KontsnorOS · Site:
https://www.kontsnor.com · License: GPL-3.0 · Stars: 0 · Last push
2026-10-17 · Architecture: x86_64.

## What it is

Highly experimental (self-described) Rust Unix & Linux ABI-compatible OS
kernel, created as an escalation of an AI-assisted experiment (Antigravity
IDE + Gemini 3.5 Flash). Claims:

- Custom POSIX & Linux ABI-compatible hybrid OS kernel with **150+ implemented
  system calls** (incl. `clone3`, `epoll`, `timerfd`, etc.), multi-core SMP,
  container-ready.
- **Boots dynamic glibc & musl user-spaces**, runs stock **Arch Linux and
  Alpine Linux root filesystems**, GNU Bash, Python, Coreutils; custom
  container runtime.
- **Native self-hosting**: native Rust toolchain (`cargo`, `rustc`, `rust-lld`)
  compiles KontsnorOS inside KontsnorOS on top of the OS (claim).
- Wine compatibility primitives enabling Windows PE execution through Wine
  (e.g. `AddVectoredExceptionHandler` etc. per README).
- Graphics: direct physical VRAM `mmap` backing, stock `fbdoom` runs inside an
  Arch Linux container; **no DRM/KMS or Wayland found** (framebuffer-only).

## Limits / caveats

- README includes joke warning ("machine starts playing Doom, becomes
  sentient..."); treat claims as self-reported and unverified until you run
  the tests/release. Stars 0, no external validation found.
- Architecture/ABI breadth is interesting as an existence proof that a
  comparatively small Rust kernel can boot stock Arch/Alpine rootfs and
  self-host Rust, but do not rely on it as production or desktop reference.
- License GPL-3.0 (compatible with Kavrion's GPL side; still verify LICENSE
  and notices; commercial dual-license reuse needs care).

## Lessons for Kavrion

- **Arch rootfs + glibc/musl + 150+ syscalls** is another data point on the
  minimal syscall set to get `bash`/Python/Arch working (compare Kavrion's
  own 940-test snapshot and systemd/NetworkManager triage).
- Self-hosting Rust toolchain is the same stress test proposed by Ferrix/
  Asterinas/Ferrite; consider adopting it after ISO/full profile.
- Framebuffer-only graphics confirmed insufficient for a modern desktop;
  reinforces Kavrion's DRM/KMS + Wayland investment.

## Sources

- https://github.com/Kontsnor/KontsnorOS (`README.md`)
- https://www.kontsnor.com

## Source structure and patterns

Full map: [`../_shared/kernel-structures.md`](../_shared/kernel-structures.md); cross-kernel catalog: [`../_shared/design-patterns.md`](../_shared/design-patterns.md).

- Rust kernel + native tools; runs stock Arch/Alpine rootfs; self-hosting Rust toolchain (`cargo`, `rustc`, `rust-lld`); container runtime; Wine primitives; direct physical VRAM mmap for fbdoom. Source tree not audited line-by-line; treat structure claims as self-reported until verified.
- Patterns (as claimed): hybrid POSIX/Linux ABI kernel with 150+ syscalls, SMP, glibc/musl dynamic userlands; useful existence proof for Arch rootfs with a modest syscall set, not a desktop/Wayland reference.
