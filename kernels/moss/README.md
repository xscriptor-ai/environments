# Moss dossier

Snapshot: 2026-12-18. Repo: https://github.com/hexagonal-sun/moss-kernel ·
License: MIT · Stars: 1,973 · Active (pushed 2026-12-16) · Architecture:
AArch64 (Rust + AArch64 asm; HAL designed for other arches, e.g. x86_64/
RISC-V).

## What it is

A Unix-like, Linux-compatible kernel written in Rust featuring an
**asynchronous kernel core**, modular architecture abstraction layer and
binary compatibility with Linux userspace. Runs dynamically linked **Arch
Linux AArch64 userspace**: bash, BusyBox, coreutils, ps, top, strace.
Implements **109 Linux syscalls** (aarch64 list in
`etc/syscalls_linux_aarch64.md`); experimental kernel exploring async design
and Linux ABI compatibility. Not production-hardened; roadmap includes TCP/IP,
fully read-write filesystem, more syscalls, systemd bringup.

## Architecture highlights

- **Async core**: all non-trivial system calls are `async fn`; sleepable
  operations `.await`. A function that holds a spinlock across a sleep point
  **does not compile** (compiler enforces no spinlock held over `.await`),
  eliminating a class of deadlocks. Futures can be wrapped in
  `.interruptable()` so signals interrupt waiting and take appropriate action.
- Memory: full MMU/page tables, CoW pages, safe async copy to/from userspace,
  kernel+user page fault management, kernel stack-overflow detection, shared
  library mapping/relocation, `/proc/self/maps`, buddy allocator for physical
  pages, `smalloc` for boot allocations/tracking, full slab allocator with
  per-CPU object cache.
- Scheduler: task management, UP + SMP via **EEVDF** and task migration via
  IPIs. Capable of running dynamic ELF binaries from Arch Linux.
- Processes: `fork`, `execve`, `clone`, full lifecycle, job control (process
  groups, waitpid, background), signal delivery/masking/propagation (SIGTERM,
  SIGSTOP, SIGCONT, SIGCHLD...), ptrace sufficient for strace on Arch
  binaries.
- VFS + drivers: ramdisk block device, FAT32 (RO), ext2/3/4 (read + partial
  write), `devfs`, `tmpfs` (RW), `procfs`. Async VFS abstractions.
- **`libkernel`** architecture-agnostic utility library: strongly typed
  `VA`/`PA`/`UA` addresses, VMA management, page-based ring buffer `kbuf`,
  waker sets, sync primitives (spinlock, mutex, condvar, per_cpu), and 230+
  host unit tests (can validate AArch64 page-table logic on x86 host).
- `usertest`: dedicated userspace suite validating syscall behavior in QEMU
  (`just test-userspace`, `cargo run -r -- /bin/usertest`).
- Build/run: QEMU AArch64; `just run` (Alpine rootfs image `moss.img`, custom
  `usertest` at `/bin/usertest`); `scripts/create-image.sh`; requires
  aarch64-none-elf toolchain, qemu-system-aarch64, e2fsprogs, jq; Nix flake
  available. Non-goals for now: binary compat beyond AArch64, production
  hardening.

## Graphics / Wayland

**None yet**: no display/DRM/input drivers in the documented features;
roadmap focuses on TCP/IP, RW FS, syscall coverage, systemd bringup. A
Linux-compatible kernel in the same family (Rust, Linux ABI), but not a
Wayland reference.

## Lessons for Kavrion

1. **Async kernel core** is a compelling alternative pattern for
   filesystem/network/driver I/O and signal-interruptible waits; Rust's
   Send/borrow rules + `async` enforce no locks across sleep. Worth studying
   for future `kernel-fs`/`kernel-net` waits, though Kavrion's synchronous
   blocking model is already validated with systemd/NetworkManager.
2. **Host-testable arch-independent library** (`libkernel`) with typed
   addresses and pure-logic tests matches Kavrion's `libs/*` principle; their
   230+ tests validating AArch64 page tables on x86 host are a good model.
3. **Compile-time invariant enforcement** (spinlock across `.await`) is the
   same spirit as Rux's typed locks and Asterinas's safe APIs: encode
   invariants in Rust types where possible.
4. AArch64-only Linux ABI with Arch userland + ptrace/strace shows how much
   can run with ~109 syscalls and a narrow architecture target.
5. MIT license: attribution-friendly.

## Sources

- https://github.com/hexagonal-sun/moss-kernel (`README.md`)
- `etc/syscalls_linux_aarch64.md`, `./etc/moss_demo.gif`
- IRC `#moss` on OFTC (per README)

## Source structure and patterns

Full map: [`../_shared/kernel-structures.md`](../_shared/kernel-structures.md); cross-kernel catalog: [`../_shared/design-patterns.md`](../_shared/design-patterns.md).

- Workspace: kernel root crate + `libkernel` + `moss-macros` + `usertest`; kernel `src/{arch,clock,console,drivers,fs,interrupts,kernel,memory,net,process,sched,sync,testing}`; `libkernel/src/{arch,error,fs,memory,proc,sync}` with feature gates (`sync`, `alloc`, `paging`, `address_space`, `proc`, `fs`, `proc_vm`, `kbuf`, `all`).
- Patterns: **async kernel core** — non-trivial syscalls are `async fn`, sleepable ops `.await`, compiler prevents holding spinlocks across await points, `.interruptable()` combinator allows signals to interrupt wait futures; `libkernel` is `no_std` and architecture-independent, generic over a `CpuOps` trait for core id/interrupt mask/halt, with strongly typed `VA`/`PA`/`UA` addresses, VMAs, async-aware `kbuf` ring buffers, wakers, and host tests that validate AArch64 page-table logic on x86; `moss-macros` proc macros; `usertest` guest syscall suite; EEVDF UP+SMP scheduler with IPIs.
