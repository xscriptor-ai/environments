# Kerla and FTL dossier

Snapshot: 2026-12-18.

## Kerla — historical Linux-ABI Rust kernel

- Repo: https://github.com/nuta/kerla · License metadata: NOASSERTION
  (check LICENSE before any reuse) · Stars: 3,473 · Last push 2026-02-23 ·
  **explicitly no longer maintained**; author moved to FTL.
- Monolithic operating-system kernel written from scratch in Rust aiming for
  **Linux ABI compatibility** (runs Linux binaries unmodified):
  - *NIX process concepts: context switching, signals, `fork(2)`, `execve(2)`,
    `wait4(2)`, etc.; common syscalls `write`, `stat`, `mmap`, `pipe`, `poll`.
  - No disk support: initramfs mounted as root; tmpfs and devfs pseudo-fs.
  - `smoltcp`-based TCP/IP; tty and pseudo-terminal (pty); QEMU and Firecracker
    (virtio-net) support; x86_64.
  - Docker-based initramfs build; experiment running a Docker image as root
    (not container).
  - SSH demo launched a dedicated Firecracker microVM per TCP connection.
- Motivation/thoughts: https://seiya.me/writing-linux-clone-in-rust
- Relevance to Kavrion: classic early example of Rust Linux-ABI kernel; shows
  the limits of initramfs-only/no-disk designs and Rust-in-kernel patterns;
  no graphics/Wayland. Useful for historical context and syscall-layer design
  comparisons only.

## FTL — cloud OS (active successor)

- Repo: https://github.com/nuta/ftl · License metadata: NOASSERTION (check
  LICENSE) · Stars: 328 · Active (pushed 2026-12-18) · Language: Rust.
- Tagline: "A new operating system for clouds", alternative to Linux/BSDs/
  Illumos in cloud environments.
- Architecture diagram: containers each have a VM space with either Linux
  processes (Linux ABI implemented by a **Linux compat library** — Process,
  VFS, TCP, etc.) or a custom OS/unikernel (FTL native unikernel) running on
  a **small kernel** that provides minimalistic hypervisor-shaped syscalls
  (memory, vCPU, network multiplexing). User faults/syscalls go to the
  userspace OS library; "write your OS like a unikernel by patching the
  library".
- Goals: secure (small kernel), programmable (OS features in userspace
  library), Linux compatibility in containers.
- Relevance to Kavrion: alternative architecture (small kernel + userspace
  Linux-compat library per workload) — not a desktop target, no graphics.
  Interesting long-term reference for moving ABI/complex services out of the
  TCB (compare Ferrix ring-3 drivers, Scarlet multi-ABI, Asterinas secure
  containers). License unclear: do not copy.

## Sources

- https://github.com/nuta/kerla
- https://github.com/nuta/ftl
- https://seiya.me/writing-linux-clone-in-rust

## Source structure and patterns

Full map: [`../_shared/kernel-structures.md`](../_shared/kernel-structures.md); cross-kernel catalog: [`../_shared/design-patterns.md`](../_shared/design-patterns.md).

- Kerla: monolithic Rust x86_64 Linux-ABI kernel, initramfs root, tmpfs/devfs, smoltcp TCP/IP, tty/pty, QEMU/Firecracker; no disk; unmaintained.
- FTL: small kernel (memory, vCPU, network multiplexing) + userspace OS library implementing Linux compat (Process/VFS/TCP) per container/unikernel; active cloud OS. Patterns: kernel keeps only hypervisor-shaped mechanisms; OS features live in a patchable userspace library; not a desktop reference; licenses unclear/check LICENSE.
