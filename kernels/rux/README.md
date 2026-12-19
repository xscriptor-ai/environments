# Rux dossier

> Snapshot: 2026-12-18. Shared context: [`_shared/matrix.md`](../_shared/matrix.md), [`_shared/wayland-kernel-requirements.md`](../_shared/wayland-kernel-requirements.md).

# 04 — Rux deep dive

Repo: https://github.com/topkernel/Rux · docs:
https://topkernel.github.io/Rux/en/ · License: MIT · Stars 2026-12-18: 18 ·
Active (pushed 2026-12-18). "Every line written by autonomous AI agents"
(people set goals/review/merge gate).

## Why it matters for Kavrion

Rux is the strongest public evidence of **unmodified Linux distributions
booting to a graphical desktop on a from-scratch Rust kernel**: Ubuntu 22.04
GNOME Shell desktop on x86_64 and riscv64 (Wayland session) and Ubuntu 24.04
systemd 255 to multi-user and graphical targets; OpenHarmony reaches its
launcher. It also exposes rigorous engineering practices: ABI as a
specification, divergence register, unsafe budget with formal methods, typed
kernel invariants, measured performance gates, and tracefs-based debugging.

## Scope and architecture (README, 2026-12-18)

- 454k lines, 784 files in `kernel/`, 453,501 lines, 97% Rust; one tree for
  x86_64 (q35), riscv64 (`virt`), aarch64 (`virt`); 85% arch-independent.
- **349 system calls** on the asm-generic table; LTP 1,139 / 1,869; 2,706-case
  in-kernel suite green at every merge.
- Scheduler: single global run queue with 5 classes (stop, deadline EDF+CBS,
  RT FIFO/RR, fair, idle); no per-CPU queues/load balancer/migration; entities
  embed rb-tree node so lock covers no allocation; 16 KiB kernel stacks behind
  guard page. pick 89–98 ns, lock hold 241–273 ns, context switch 1.23 µs.
- Memory: zones + buddy with per-CPU pagesets, slab/magazine allocators,
  per-mm address spaces with ASIDs, global LRU page cache + reverse mappings,
  kswapd reclaim, swap entries in PTE, 2 MiB/1 GiB pages, OOM killer, memory
  cgroup; page fault 0.025 µs.
- Filesystems: lock-free-ish path walk (per-component reads behind typed
  claims on per-CPU reader banks, writers publish other bank, deferred-free
  ring, negative dentry memo against parent mutation generation); ext4 with
  extent trees, htree directories, metadata checksums, jbd2 journal.
- IPC: full binder implementation (10,704 lines, OpenHarmony service mesh),
  unix stream/dgram/seqpacket, netlink, pipes, SysV IPC, epoll level+edge,
  io_uring, splice. Net: in-tree TCP/IP (retransmission, congestion control,
  UDP, ICMP, ARP, IPv4 defrag, minimal IPv6) over virtio-net/loopback.
- Processes: fork, clone3, exec COW, queued signals with siginfo, ptrace,
  UTS/mount/PID namespaces, cgroup v2 (cpu/mem/pids), capabilities, LSM
  framework, seccomp.
- Sync: spinlocks, rwlocks, handoff mutex with bounded anti-starvation,
  `rt_mutex` PI chains, seqlocks, tree RCU; verified with 8 loom models and
  4 SPIN models (futex, interrupt/preempt, lock ordering, scheduler).
- Boot: PVH, Linux boot protocol, UEFI; tracefs (100 events, 17 groups),
  sysrq, kallsyms, pstore, per-task stacks/wchan, NMI hard-lockup detector,
  validated panic call chains; kprobes/kretprobes/function tracer with
  breakpoint patching; hung-task/soft-lockup detectors, lock-owner stamps.

## Wayland / desktop evidence

- Ubuntu 22.04: GNOME Shell desktop boots on x86_64 and riscv64; boot chain
  passes a 2,100 s, 4-CPU, zero-panic gate.
- Ubuntu 24.04: systemd 255 reaches multi-user and graphical targets.
- OpenHarmony: 135+ services to an interactive launcher and apps.
- Run targets: `make ubuntu-run` (Ubuntu 24.04 desktop x86_64 + KVM),
  `make oh-run`; GNOME with
  `UBUNTU_IMG=work/gnome-x86.img UBUNTU_INIT=/sbin/runit make ubuntu-run`.
- Note: Wayland is provided by the stock Ubuntu GNOME stack, i.e. the kernel
  passes the Linux DRM/KMS + sysfs/udev + logind + D-Bus + GBM/Mesa
  requirements well enough; check the docs for GPU stack used (software
  rendering/llvmpipe likely; verify before citing hardware acceleration).

## Safety / verification practices (very relevant to Kavrion TCB rules)

- `unsafe` is 1.16% of kernel (4,427 of 382,803 lines outside tests); all but
  7 lines in 21 audited files, one per subsystem; 412 files carry
  `#![forbid(unsafe_code)]`; repository gate checks where the keyword may
  appear; statement-granular `unsafe` with `SAFETY:` invariants.
- Checked four ways: 164 Kani proofs on core unsafe primitives, 1,190 host
  tests (118 property suites), loom (8 scenarios incl. handoff mutex, PI
  chain, timers), 4 SPIN models, nightly Miri.
- Defect record: of 35 memory-corruption bugs, 24 in audited unsafe blocks/
  asm/unsafe interior, 11 in safe code (ownership/refcount/lock/stack
  decisions); no pointer-expression defect in safe code.
- Design invariants encoded in types:
  - **Lock ordering as types (D-11)**: lock class zero-sized marker; permitted
    nesting is a trait impl; held guard mints proof token consumed by nested
    acquisition — reverse order doesn't compile at zero runtime cost.
  - **Typed timers (D-19)**: one-shot vs periodic constructors, deadlines
    typed by clock domain, scoped guards own timer ids.
  - **One timekeeping anchor**: vDSO data page + kernel clock share sequence
    protocol; `clock_gettime` needs no syscall; 480k adjacent pairs agreed.
  - **Deferred page-table frees by epoch**: fire-and-forget TLB shootdown
    IPI; per-CPU counter advanced at end of flush handler; freed table waits
    on two atomic loads and no extra IPI.
  - **NMI hard-lockup detector under `#![forbid(unsafe_code)]`** except one
    arch thunk (D-35).
- 38 registered departures from Linux design with evidence ("divergence
  register"); ABI changes only when compatibility intact + tests pass.

## AI-agent development and merge gate

- Every line (design, code, tests, docs, debugging, performance) produced by
  autonomous agents; people set goals, review architecture, hold merge gate.
- One worktree per task; merge judged on correctness + performance: build on
  3 archs, boot regression, full in-kernel suite, performance gate measured
  with in-tree tools vs accepted baselines; guarded performance bands for 6
  subsystems (alloc/reclaim, scheduling, fs hot paths, interrupt paths, IPC,
  binder).
- Useful model for Kavrion agents: explicit merge-gate commands, evidence
  per claim, performance bands, keep a changelog/roadmap.

## Limits (README "Not finished")

- File metadata paths, several hundred LTP cases, direct I/O 0.83x, KASLR
  absent, no IOMMU, no netfilter, working network/IPC/user namespaces not
  all complete.
- AI-generated code volume is huge (454k lines) — do not copy blindly;
  inspect specific subsystems and tests.
- Single global run queue design may limit scalability compared to Kavrion's
  future SMP plans; deliberate design choice documented with measurements.

## Adoptable ideas for Kavrion

1. **ABI conformance harness**: run LTP subset + in-kernel suite + boot
   unmodified distro image as acceptance; maintain a divergence/ENOSYS
   register with reasons and tests.
2. **Unsafe governance**: `forbid(unsafe_code)` on safe crates, audited file
   allowlist per subsystem, statement-granular `// SAFETY:`, Kani/loom for
   sync/unsafe primitives, Miri for host-testable code (Kavrion already has
   `unsafe` confined to `kernel-core`/arch; these tools strengthen it).
3. **Typed lock ordering/timers** for `kernel-core`/`kernel-fs` where
   practical; even just documented lock classes + debug assertions help.
4. **Tracefs/kallsyms/kprobes** as debugging surface later; sysrq + wchan
   under `/proc` are cheap high-value additions.
5. **Performance gate per subsystem** with in-tree measurement tools.
6. **Zero-panic soak gate** for graphical boots (e.g. long GNOME/wayland
   smoke with 4 CPUs) as Kavrion moves beyond UP/simple smokes.
7. vDSO timekeeping anchor pattern (Kavrion already has vDSO? verify; clock
   calibration via TSC against PIT exists in `kernel-core/src/arch/x86_64/clock.rs`).

## Source structure and patterns

Full map: [`../_shared/kernel-structures.md`](../_shared/kernel-structures.md); cross-kernel catalog: [`../_shared/design-patterns.md`](../_shared/design-patterns.md).

- Top level `kernel/` (kernel crate + `safety-tests`, `verify`, `vendor/minicov`, `configs`), `userspace/`, `test/`, `scripts/`, `toolchain/`, `build/`, `docs/`, `AGENTS.md`, `Kernel.toml`, `Makefile`.
- `kernel/src` (557 files, ~413k lines): `fs/` 20.1% (ext4 12 files + jbd2/VFS/dcache/page cache/procfs/sysfs/tracefs/inotify...), `arch/` 12.8% (x86_64/riscv64/aarch64), `syscall/` 9.8% (349 asm-generic calls, typed copy_in/out), `drivers/` 6.4% (virtio, DRM/GPU, input, intc, ashmem), `tests/` 6.2%, `mm/` 5.5%, `sync/` 5.4%, `net/` 5.3%, `debug/` 4.7%, `ipc/` 4.6% (binder), `process/` 4.5%, `sched/` 4.0%, `trace/`, `bpf/`, `interrupt/`, `perf/`, `timer/`, `io_uring/`, `security/`, `percpu/`.
- Patterns: **typed lock keys** (D-11: reverse acquisition does not compile), **typed timers** (D-19: clock-domain mixing/periodic misuse become compile errors), `CpuLocal` IRQ-scope guard (D-7), single global run queue (D-1) with five classes, 16 KiB guard-paged vmalloc stacks, typed `WalkClaim` lockless dcache path walk with per-CPU reader banks, per-inode `BTreeMap` page cache, deferred page-table frees by epoch, compile-time symbol table and `procfile!`/`tracepoint!` declaration macros, 38-entry design-divergence register with compatibility gates, layered unsafe ledger (21 audited `unsafe.rs`, 412 forbid files, machine gate, INV contracts, Kani/loom/SPIN/Miri), autonomous-agent pipeline with measurable merge gates.
