# Kernel programming and design patterns across Rust kernels

Snapshot: 2026-12-18. Synthesized from source trees, architecture docs and
source comments of Ferrix, Ferrite, Rux, Zinnia, Asterinas, Scarlet, justOS,
Moss, StarryOS, SaeOS, DragonOS, vibeOS, OchraOS, FreeTNU and Kavrion itself.
Use as a pattern catalog for Kavrion design reviews and implementation; code
paths show where to read a real implementation. Mirrored in the installable
skill as `references/12-design-patterns.md`.

## Pattern matrix (who uses what)

| Pattern | Ferrix | Ferrite | Rux | Zinnia (Rust) | Asterinas | Scarlet | justOS | Moss | Kavrion |
|---|---|---|---|---|---|---|---|---|---|
| Framekernel / small unsafe TCB | certified core rings + checks | no framed split, differential tests | 21 audited `unsafe.rs` + forbid gate, 1.16% | minimal unsafe goal, shared-lib kernel | **framekernel/OSTD** (TCB ~14%) | `hosted`/features, safe APIs, shield | `ochra`-like? own kernel, less formal | zero-ish unsafe core? | **framekernel: unsafe only kernel-core/arch** |
| Handle/capability object model | **9 kernel objects + handles** (Vmo, Channel, Port, Job...) | fds + typed UAPI, no native handle ABI | Linux fds; fd-ops capability-checked declarations | POSIX fds | fds/file tables | **handles + resource capabilities** (`object/`) | own fd model | task/process, fds | design handles/rights (vibeOS/Asterinas-inspired); POSIX fds implemented |
| Multi-ABI translation over shared objects | Linux ABI + native (`0x1000+`) | Linux ABI only | Linux ABI + asm-generic | POSIX + Linux/BSD extensions | Linux ABI | **native + Linux + Android + xv6** (`abi/`) | Linux ABI translation + native | Linux ABI | Linux ABI only (no native ABI needed) |
| Userspace drivers + IOMMU | **yes** (ring-3, sealed Jobs, VT-d/SMMUv3, device-access gate) | no (in-kernel; NVIDIA feature stack) | in-kernel virtio/gpu/input | **ELF shared-lib modules loaded from initrd** | in-kernel comps (`aster-device` typed model) | in-kernel device/drivers + loadable modules (`lsm/`) | drivers as crates/processes from boot pack | in-kernel async drivers | KMA modules (own ABI) + in-kernel drivers; ring-3 drivers long-term idea |
| Typed device model / registries | `Driver` derive, `Resources`, `register_map!`, `bitfields!`, `run::<D>()` | ad-hoc per-driver modules | capability-checked file-ops | `devctl`, device trait | **aster-device**: `Driver<B>`, `ClassDevice<C>`, `Attr<D>` | `initcall`, device manager/lifecycle, traits | dev/driver API crates | device traits | sysfs/uevent/devtmpfs; less typed |
| Typed uaccess boundary | `src/lib/proto`, `uaccess` | `uapi/` typed Linux structs | `arch/uaccess_safe.rs` `copy_in/out` constructs | `uapi/` modules, memory/user | `uaccess` + safe APIs | `abi` + typed syscall table | `linux/*` translators | `libkernel` UA type | `kernel-core/src/user_space`, `copy_from_user` |
| Compile-time invariant encoding | crate layering gate; no `#[path]`; device-access gate | lockdep (runtime) | **typed lock keys (D-11)**, typed timers (D-19), `CpuLocal` (D-7) | minimal | OSTD sound APIs, rights macros | `syscall_table!`, feature gates | A/B slot/format | **async no lock across `.await`**, feature-gated `libkernel` | module/dependency limits, 600/800 line rule, `#[repr(C)]` tests |
| Async kernel core | no (preemptive EEVDF/RT domains) | no (synchronous, tickless) | no (synchronous) | no | no | no | no | **yes** (`async fn` syscalls, `.interruptable()`) | no |
| Scheduler design | **domains Throughput/SoftRt/HardRt**, EEVDF/EDF+CBS, runtime switch | per-CPU EEVDF + work steal, P/E-core placement, tickless | **single global run queue**, 5 classes incl. EDF+CBS, no migration | sched module, per-arch executor | OSDK kernel sched | run queues, placement, accounting | arch/smp | EEVDF UP+SMP + IPIs | UP focus (`-smp 1`), fair preemptive |
| Lock-free / lock-light VFS | VFS + btrfs ring-3? FS in kernel (`src/lib/fs`) | dcache, callback epoll, per-process futex | **lockless path walk** with typed `WalkClaim`, reader banks, negative memo | `vfs` module | VFS/fs_impls | `vfs_v2` | own fs | async VFS | ext4 dir cache + weak inode cache |
| Verification/formal/testing culture | certification aim, per-claim boot gates, negative controls, fuzz, Miri | differential ABI vs Linux, Loom/Kani, 9-suite sweep, lockdep soak | **LTP 1139/1869**, 2706 in-kernel tests, Kani 164, loom, SPIN, Miri, perf gates | smoke tests, bootstrap distro | USENIX ATC'25 paper, xfstests, OSDK ktest, 0.19 CI | guest_tests, tests/, hosted mode | scripts/ tests, GUI screenshots | host unit tests, usertest QEMU | 940+ host tests, QEMU smokes, release matrix |
| Packaging/userland strategy | own userland + Debian/glibc binaries, A/B slots, live ISO | **Arch-style PKGBUILDs** (`ferrite-userland`), labwc desktop | Ubuntu 22.04/24.04 images, musl cross toolchain | own bootstrap distro (xbps-like) | **AsterNixOS** (NixOS) | **bundles** base/desktop/debian/android/containers | Debian packages on JustFS | Arch AArch64 binaries, Alpine test rootfs | **xpm + kavrion-kernel-policy + xinstall + ISO**, Arch offline repo |
| Agent workflow encoded in repo | `.claude/skills`, `AGENTS.md`, `CLAUDE.md`, `docs/CONVENTIONS.md`, gate pool, landing lock | `AGENTS.md`, docs/research | `AGENTS.md`, docs/architecture/development, probe policy | author-led | `.agents/skills` 57 files, `aster-code-review`, guidelines/personas | — | — | — | workspace `AGENTS.md`, HANDOFF, docs, local-only CI |

## 1. Framekernel / TCB / unsafe governance

- **Asterinas (reference implementation)**: the kernel is split into the *OS
  Framework* (OSTD, only place with `unsafe`, small, high-level safe APIs) and
  *OS Services* (safe Rust: syscalls, filesystems, drivers). Four requirements:
  soundness of framework APIs, expressiveness (safe device drivers), minimalism
  (nothing in framework if outside is possible), efficiency (zero-cost). TCB
  ~14% (ATC'25 paper). Kavrion adapts this as `kernel-core`/arch TCB vs safe
  services across its component crates (ADR-0002).
- **Rux**: defines the memory-safety TCB as *every line inside an `unsafe`
  region*; consolidates all of it into 21 audited per-subsystem `unsafe.rs` +
  `mm/vmap_stack.rs` (7 lines) + tests; other 412 files carry
  `#![forbid(unsafe_code)]`; **machine gate** `scripts/gate_unsafe_mainline.py`
  fails the build if `unsafe` appears outside the audited set; per-statement
  granularity (only statements the compiler requires, guided by E0133); every
  block carries an `INV-*` precondition contract registered in
  `docs/architecture/safety-and-performance.md`; machine census 4,427 lines =
  1.16% (down from 22,881 lines / 5.76% at campaign start); 164 Kani harnesses
  + proptest + loom/SPIN models; ~412 forbid files. Defect taxonomy from 35
  adjudicated memory-corruption bugs: 24 in unsafe/asm, 11 in safe code (all
  ownership/refcount/lock/stack classes; zero pointer-expression bugs in safe
  code).
- **Ferrix**: four kernel crates along the certified item's rings
  (`ferrix-kernel-core`, `ferrix-kernel-item`, `ferrix-kernel-load` Linux
  personality, `ferrix-kernel-raised-checks`); every file maps to a ring in
  `tools/common/data/certification-item.json`; `check-crate-layering.sh`
  enforces `#[cfg(target_arch)]` only under `src/kernel/src/arch/` and no
  `#[path]`; fuzz/Miri reachable logic forced into `src/lib/` (no lib may
  depend on kernel/loader); device-register accesses gated by
  `tools/common/check/check-device-access.py` against an allowlist with
  per-file budgets (a new register access must be named and justified).
- **OchraOS**: `frame/` is the single unsafe crate (`ochra-frame`), rest safe
  Rust enforced by CI; KASLR/SMEP/SMAP/UMIP/W^X from boot.
- **vibeOS**: `CLAUDE.md` contract: no third-party crates, stable Rust, no
  busy-waiting, `unsafe` confined and justified; security-sensitive core
  changes reviewed by a second adversarial agent.
- **Kavrion**: `unsafe` only in `kernel-core`/arch with `// SAFETY:`; debt in
  `kernel/src` loader/user copies/init documented; adopt Rux/Asterinas ideas:
  `#![forbid(unsafe_code)]` on all safe crates, an allowlist gate, Kani/loom
  for sync/unsafe primitives, audited-file headers with invariants, an
  explicit TCB census in docs/HANDOFF.

## 2. Object and capability models

- **vibeOS**: handle-based objects (processes, threads, memory objects,
  channels, files, sockets) with **rights on every handle**; the model cited
  by Kavrion's architecture doc (`03-arquitectura.md` §5).
- **Ferrix**: nine typed, ref-counted kernel objects reached through
  per-process handle tables: `Vmo` (pageable memory: anon, page cache, DMA
  buffers unified), `AddressSpace` (page tables + interval tree of `Vma`s over
  VMOs), `Channel` (datagram pipe carrying bytes **and handles**), `Port`
  (event queue), `Interrupt` (bindable hardware IRQ), `IoMapping` (MMIO
  aperture + IOMMU domain), `Task`, `Process`, `Job` (process container +
  resource limits + kill authority). `Vmo` unification means a block driver
  fills the exact VMO the page cache holds (no extra copy) and `Job`s make a
  wedged driver killable as a unit.
- **Scarlet**: `kernel/src/object/` (29 files) handles/resource capabilities;
  ABIs translate syscalls into shared kernel objects.
- **Asterinas**: fd/file tables + `aster-rights` / `aster-rights-proc`
  capability-style right checks and macros; `keyable-arc`, `sparse-id-alloc`,
  `xarray` helper crates.
- **Kavrion**: design object table (`Process`, `Thread`, `VmObject`,
  `Channel`, `File`, `Socket`, `Device`, `Secret` with rights) documented in
  `03-arquitectura.md`; POSIX fd table in `kernel/src/fd`. Adoption options:
  unify memory objects VMO-style for page cache/shm/DMA; capability handles for
  KMA/ring-3 services; sealed `Job`-like groups for future driver isolation.

## 3. Crate/workspace decomposition and layered boundaries

Common axis: separate **freestanding/kernel** from **architecture-neutral
host-testable logic** and from **userland/tools**.

- **Kavrion**: 13 independent component repos + `libs/ext4-ro`,
  `libs/free-list-alloc`; root workspace composes 14 members; explicit
  dependency DAG (`kernel-abi/boot -> nothing`; `core -> abi,boot`;
  `fs/net/drivers -> abi,core`; `gfx/libs -> nothing`; `user -> abi`;
  `tools -> std`; only `kernel` composes). Pure logic extracted to `libs/*`
  with host tests; 600/800-line file limits.
- **Ferrix**: root workspace for boot/kernel/lib/native/xtask; Linux userland
  and tests as separate workspaces built by xtask; `src/lib/` grouped by
  layer (`proto`, `kernel`, `platform`, `fs`, `network`, `drivers`, `init`,
  `log`, `crypto`), each crate assigned to exactly one group; "choose a group
  by what the crate *is*, not who uses it first"; drivers come in pairs
  (`src/lib/drivers/<fn>/<name>` logic + `src/user/system/native/drivers/...`
  process); filesystems by format with common VFS/block/partition.
- **Ferrite**: root workspace `kernel`, `loader`, `vdso`, `tests`,
  `tools/ferrite-model`; userland separate repo; docs/research per subsystem;
  typed `uapi/`; PVH entry removes UEFI from kernel.
- **Rux**: single big kernel crate (557 files / ~413k lines) organized by
  subsystem with longest-prefix-match layering doc; helper/verification dirs
  `kernel/verify` (Kani/loom), `kernel/safety-tests`, `vendor/minicov`; guest
  probes archived as tarball (`userspace/probes/probes.tar.gz` + extract.sh) so
  loose C sources are never committed; toolchain self-built under `toolchain/`.
- **Asterinas**: `kernel/core` + `kernel/comps/*` + `kernel/libs/*` (~20
  reusable crates), managed by OSDK; `distro/` and `book/` separate top dirs.
- **Scarlet**: kernel is a `no_std` **library crate**; per-board BSP packages
  in `projects/*` link kernel + static modules via `cargo-scarlet` SDK;
  features select ABI (`abi-linux/android/xv6`), hypervisor, hosted,
  unikernel; common code calls unified `crate::arch` (no arch `cfg` scattered).
- **justOS**: `boot/{bios,uefi}`, `system/{kernel,drivers,libs,apps,store,
  linux}`, `rootfs`, `tools`; each driver its own crate; Linux compat isolated
  in `system/kernel/src/linux/*`.
- **Moss**: root crate + `libkernel` feature-gated architecture-independent
  library (`sync`, `alloc`, `paging`, `address_space`, `proc`, `fs`, `proc_vm`,
  `kbuf`, `all`) generic over `CpuOps`; host tests validate AArch64 logic on
  x86; `moss-macros`; `usertest` guest suite.
- **vibeOS**: kernel + 22 pure libraries under `libs/*` (host-testable) +
  `user/*` apps + `boot/efi` + `xtask`; zero external crates.
- **Zinnia (Rust)**: kernel crate builds as shared library; driver crates
  under `drivers/*` linked via `module.ld`; `bindings/uacpi`; custom target
  JSONs per arch; syscall/uapi split by area.
- Lesson: Kavrion's repo DAG is healthy; borrow Ferrix's rule that
  "host-testable logic cannot depend on kernel/hardware", Rux's layering doc
  + machine gates, and Scarlet's "kernel as library + BSP project" for future
  multiple boards/architectures.

## 4. ABI surfaces and typed boundaries

- **Ferrite**: `uapi/` "strongly typed Linux x86_64 ABI structs and constants
  shared across syscall handlers", reducing magic-number casting; typed
  `TrapFrame` unified for syscalls/exceptions/interrupts; `SYSRET` fast return
  with per-thread pending-work flags word, `IRET` fallback for `execve`/
  signals; vDSO backed by shared TSC scale page; explicit decision to return
  `ENOSYS` for `io_uring` and rely on epoll (documented in research note).
- **Rux**: `syscall/` = dispatch table + implementations (349 asm-generic
  numbers, x86_64 native numbers translated first, typed `copy_in/copy_out`);
  `arch/uaccess_safe.rs` centralizes validation/translation (`INV-UACCESS-1`);
  result-typed internal error API (`Errno`, negative errno mapped once per call
  chain, D-10); 38-entry **design-divergence register**
  (`docs/architecture/design-divergences.md`): each entry must keep external
  compatibility, pass affected LTP families, zero upstream breakage, never
  deleted, IDs/history kept; semantic divergences found by diffing Linux tree
  and fixed by adopting Linux behavior (execve ETXTBSY, SysV IPC per namespace,
  shared-futex keys, tmpfs `MAP_SHARED` coherence through page cache, binder
  poll triple-condition, O_DIRECT flush, SYSRET TF|RF fallback, UTF-8 validation
  on user-writable strings).
- **Zinnia**: syscall table split `syscall/{numbers,memory,process,signal,
  socket,system,vfs,module}.rs`; `uapi/{access,archctl,drm/{mod,virtgpu},
  input,...}` mirror kernel/user boundary structs; `posix/` errno/resource/
  utsname.
- **Scarlet**: `abi/{linux,android,scarlet,xv6}` modules translate over shared
  objects; `syscall_table!` generates typed entries for unikernel direct calls;
  ABI features independently selectable (`abi-linux` required by android).
- **justOS**: `system/kernel/src/linux/*` clean-room translation of Linux
  syscalls to native calls; explicit `docs/compat.md` table of what Linux
  programs see; tests in `scripts/linux/*`.
- **OchraOS**: `uname` reports Linux 6.12 ABI target with `-ochra` suffix so
  glibc version checks pass; unimplemented syscalls honest ENOSYS; per-syscall
  differential test programs whose output must match host Linux.
- **Kavrion**: numbers/structs/errno in `kernel-abi`; identity in
  `kernel-abi/src/identity.rs` (`sysname=Linux`, `0.1.0-kavrion`, owner
  decision to keep benign old-kernel taint); `#[repr(C)]` + size/offset tests;
  `copy_from_user` in TCB; honest ENOSYS register in HANDOFF. Borrow: typed
  `uapi` crate/structs for DRM/ioctls, differential host-vs-guest test
  harness, permitted divergence register with evidence.

## 5. Driver patterns

Four models appear:

1. **In-kernel drivers, feature-separated** (Ferrite): `nvme/`, `net/`,
   `usb/`, `sound/`, `drm/`, `nvidia/` gated by features; separate standalone
   UEFI loader; hardware safety policies baked in (`PCI_BLOCKLIST`,
   `nvme/policy.rs` read-only unless explicit grant after verifying both GPT
   headers; admin command allowlist; normal NVMe shutdown on panic/poweroff).
   Driver backends behind traits (e.g. `pcm::Backend` for virtio-sound/HDA/USB;
   `net/nic.rs`; `drm/simpledrm`).
2. **Userspace drivers with kernel mediation** (Ferrix, Redox, qunix plan):
   kernel enumerates buses (ACPI/FDT/PCI), creates device nodes and passes
   handles to `devmgr`; `devmgr` matches driver, spawns it in a `Job`, gives
   `IoMapping` per BAR/MMIO, `Interrupt` bound to `Port`, `Vmo` for DMA with
   an IOMMU domain scoped to the device, `Channel` to kernel subsystem;
   data path uses **shared descriptor rings in a VMO + doorbell** (batched,
   not per-request IPC); bootstrap via initramfs containing devmgr + virtio-blk
   (same reason Linux does it); restart policy with device pins kept until
   next driver resets; IOMMU non-optional (VT-d/AMD-Vi x86-64, SMMUv3 AArch64),
   degraded trusted mode printed loudly where absent; device-register access
   allowlist gate.
3. **Loadable modules with own ABI** (Zinnia ELF shared-library drivers from
   initrd; Kavrion KMA; Scarlet loadable LSM modules; Rux module stub; Ferrix
   optional crates in `extensions/`): per-driver ELF crates, module linker
   script, kernel module loader/syscall; Zinnia's modules forced nightly
   custom shared target (a pitfall Kavrion avoids with in-tree crates + KMA).
4. **Typed device model / registries** (Asterinas `aster-device`:
   `Driver<B>` only on bus B, `BusDevice<B>`, `ClassDevice<C>`,
   `ClassObserver<C>`, typed sysfs `Attr<D>`; one call registers device →
   probe → `/sys` + devtmpfs; `kernel/src/device/model.rs` + `registry/`;
   Scarlet `device/{manager,lifecycle,events}` + `initcall/`; Ferrix driver
   derive macros `Driver`, `#[derive(Resources)]`, `register_map!`,
   `bitfields!`, `run::<D>()`; Kavrion `kernel-drivers` + sysfs/uevent).
- Adoption for Kavrion: keep in-kernel drivers for MVP; adopt Ferrite
  block-device safety defaults and PCI blocklist for real hardware; consider
  typed device attributes and Ferrix `drivers/<fn>/<name>` pairing; evaluate
  ring-3 drivers + IOMMU + sealed jobs post-MVP.

## 6. Concurrency, synchronization and scheduler patterns

- **Rux type-driven invariants**:
  - `D-11` typed lock keys: zero-sized lock-class marker types + trait-impl
    permitted nesting; held guard mints proof token consumed by nested
    acquisition; reverse order fails to compile, zero runtime cost (used by
    global run queue, futex buckets, wait slots).
  - `D-19` typed timer wheel: clock domains cannot mix, periodic requires
    `NonZeroU64`, `WakeArmed`/`WakeSpent` scope guards; six historical bug
    classes became compile errors (arm lock 924→697 ns).
  - `D-7` typed per-CPU `CpuLocal<T,N>` accessible only via `with(f)`;
    guard lifetime = IRQ-off window.
  - Single global run queue (`D-1`, five classes: stop, EDF+CBS deadline,
    RT FIFO/RR, fair, idle; no per-CPU queues/load balancer/migration;
    measured pick 89–98 ns, lock hold 241–273 ns); handoff mutex with bounded
    anti-starvation; `rt_mutex` PI chains; seqlock; tree RCU; 16 KiB vmalloc
    kernel stacks with guard page (`D-2`); `D-38` single owner for current
    task identity.
  - Concurrency models: Loom 8 scenarios (handoff mutex, PI chain, timers),
    4 SPIN models (futex, irq/preempt, lock ordering, scheduler), Miri nightly.
- **Moss async core**: all non-trivial syscalls `async fn`; sleepable ops
  `.await`; compiler rejects spinlock held across sleep; `.interruptable()`
  combinator lets signals interrupt waiting futures; EEVDF UP+SMP with IPIs.
- **Ferrite**: per-CPU EEVDF run queues + work stealing, tickless TSC-deadline
  preemption, hybrid P/E-core wake placement (Intel ITMT), MWAIT idle polling,
  lock-free remote wake queues; optional runtime **lockdep** hierarchy graph
  validated under 8-CPU SMP stress/24-vCPU desktop soak; callback-driven
  epoll; per-process futex hash tables (avoid global futex lock); vDSO time.
- **Ferrix**: scheduling **domains** selectable at runtime per CPU partition:
  `Throughput` (EEVDF+idle, preemption points), `SoftRt` (FIFO/RR then EEVDF,
  fully preemptible, PI mutexes, threaded IRQs), `HardRt` (EDF+CBS admission
  control, no dynamic alloc, reserved IRQ bandwidth); switching takes domain
  through quiescent point (stop admitting, RCU grace period, migrate
  unrepresentable tasks or demote with errno, swap class stack, resume);
  per-CPU runqueues; work stealing only in Throughput.
- **vibeOS**: tickless preemptive SMP with per-CPU run queues, fair-share
  virtual runtime, work stealing; nothing polls/spins (idle `wfi`, interrupt/
  event-driven I/O); kernel stack/timer designs.
- **SaeOS/others**: boot self-tests `smp`, `smp_stress`, `iommu`, `dma_msi`;
  Kani tool crates for ring/mapping/buddy.
- **Kavrion**: TSC calibrated against PIT readable with `IF=0`; `ITIMER_REAL`
  + deadlines in ns converted to ticks; pending completions/deadlines keyed by
  leader slot (`resource_slot_for` fixed thread wake bug); UP focus with
  `-smp 1`; polling/epoll edge epoch; `Epoll`/`eventfd`/`timerfd` done. Borrow:
  lockdep-like debug checks, typed lock keys/timers for new core code, Kani/loom
  for TCB sync/page-table primitives, zero-panic desktop soak gates.

## 7. Memory management patterns

- **Ferrite**: direct map at `0xffff_8000_0000_0000` (1 GiB/2 MiB pages,
  skipping MMIO holes), buddy `MAX_ORDER=15`, Bonwick two-sheaf per-CPU slab
  allocator, per-page refcounts; 4-level page tables with PCID/INVPCID;
  B-tree VMAs with demand paging, lock-split SMP page-fault zeroing, shared zero
  page, COW fork, `mmap/munmap/mprotect/mremap`, fault-table-protected
  `rep movsb` (FSRM) user copies; `XSAVES/XRSTORS` lazy FPU with
  `TIF_NEED_FPU_LOAD`.
- **Rux**: zones + buddy + per-CPU pagesets; slab/magazine; per-mm address
  spaces with ASIDs; global LRU page cache with reverse mappings; kswapd/vmscan;
  swap entries in PTE; 2 MiB/1 GiB huge pages; OOM killer; memory cgroup;
  per-inode `BTreeMap` page cache (`D-24`, safe std, zero unsafe);
  writer-side dirty-writeback watermark on free-fraction (`D-20`); deferred
  page-table frees by epoch with fire-and-forget TLB shootdown IPI.
- **Ferrix**: `Vmo` unifies page cache/anon/shm/DMA; interval tree of VMAs;
  two-list LRU active/inactive with shrinker interface; OOM kill scoped by Job
  and cgroup; per-CPU magazines in buddy; object type slabs; direct map never
  executable except read-only alias of kernel image text/rodata; `overlaps_image`
  rejects new mappings touching image; KASLR regions with `--mitigations on`.
- **vibeOS**: W^X everywhere, buddy + slab with per-CPU caches, VMO handles,
  ASID per address space, kpage/kstack/kframe modules.
- **Kavrion**: page cache global LRU O(log n) `BTreeSet<(last_used, Key)>`,
  4096 pages (16 MiB), large-read bypass >=128 KiB; ext4 dir cache 16384 LRU
  + weak inode refs; `brk` shrink frees frames; 1 GiB high user region,
  `MAX_VMAS=1024`; `MAP_SHARED|PROT_WRITE` tmpfs with pins/PTE SHARED/
  writeback. Borrow: VMO-style unification for future shm/DMA, LRU/shrinker
  metrics, per-image mapping guard, KASLR/certification discipline.

## 8. VFS and filesystem patterns

- **Rux**: lockless dcache path walk using per-component reads behind a typed
  `WalkClaim` on per-CPU reader banks (writers publish other bank, retire via
  deferred-free ring; negative dentry memo against parent mutation generation);
  `D-25` adaptive lock-free child memo (4-slot inline → seqlock table → lock;
  stat 0.28 µs); ext4 extent trees, htree dirs, metadata checksums, jbd2;
  batched metadata publication/discard-on-free (`D-13`); ext4 read-miss window
  batch fill (`D-12`); `D-8` direct-write jbd2 commit; `D-23` byte-snapshot
  settle guard for shared metadata blocks; procfile! formatter macro (`D-4`)
  with byte-identical shape tests; per-inode page cache on `BTreeMap`.
- **Ferrite**: in-kernel ext4 extent trees 0..=5 + JBD2 replay + RW FAT32,
  dentry/path-lookup dcache, devtmpfs/procfs/sysfs/hwmon; `no_io_uring` (`ENOSYS`)
  decision; direct persistent-disk root boot.
- **Ferrix**: VFS + btrfs in kernel while disk driver is ring-3; btrfs
  read/write with log-tree fsync replay, verified with host `btrfs check` and
  249 QEMU mid-write kill seeds; pseudo-fs text in pure `src/lib/fs/common`
  (`procfs`, `sysfs`, `cgroupfs`); on-disk format crates per format.
- **Asterinas**: `fs_impls` 164 files (ext4, overlayfs, procfs, sysfs, tmpfs,
  virtio-fs, fuse...); overlayfs reworked; mount propagation shared/slave/
  private/unbindable; new mount API (`fsopen` family); xfstests in CI.
- **Kavrion**: `kernel-fs` + `libs/ext4-ro` extract; ext4 RW no journal;
  mount table/namespace; cgroup2 synthetic events; inotify per `(fs_id, ino)`;
  devfs symlinks. Borrow: Rux/Ferrite ext4 tests/crash recovery ideas (JBD2
  later), Asterinas overlayfs/mount-propagation/xfstests, Ferrix btrfs
  power-cut verification pattern if filesystem changes.

## 9. Boot/firmware and image composition patterns

- **Kavrion**: UEFI stub (vendored `uefi`, LoadOptions -> `/proc/cmdline`),
  own official initramfs (root=/UUID/LABEL or scan ext4), KBI + systemd-boot
  (UKI discarded), xinstall GPT ESP+ext4, ISO profile, xpm/policy.
- **Ferrite**: standalone UEFI loader (`uefi-rs` + `ruzstd`) -> PVH trampoline
  so QEMU and bare metal share one entry path with zero UEFI code in kernel;
  vDSO; `kexec_file_load` hot reload.
- **Ferrix**: UEFI loader for x86-64/AArch64/ARMv7-A, boot authority checks,
  boot checks stages 0–12; A/B slots with fallback; installer/live ISO; Pixel 7
  second-stage loader; initramfs bootstrap cycle for root block driver.
- **Rux**: multiboot1 + bzImage boot protocol + PVH? (docs boot flow), UEFI;
  self-built musl cross toolchains; test images.
- **Asterinas**: PVH/Firecracker, Intel TDX acceptance parallelization, OSDK
  build/run, AsterNixOS ISO installer, self-host build on AsterNixOS.
- **Scarlet**: Limine -> `BootInfo`; BSP projects + `cargo-scarlet` SDK
  composing bundles; `hosted` build runs kernel as user process; unikernel
  feature links app with kernel components; SHV hypervisor `/dev/kvm`.
- **justOS**: dual BIOS/UEFI loaders both producing identical `#[repr(C)]
  BootInfo` (mirrored in asm); A/B slots (24 MiB) with SHA-256 header +
  `BOOT.CTL` + fallback; boot pack of drivers as read-only JustFS volume so
  kernel needs no built-in disk driver for root; live CD loads system image.
- **Zinnia**: Limine + initgraph; modules loaded from initrd.
- **vibeOS**: tight boot (`-kernel` or UEFI loader on GPT); image 10.8 MiB.
- Adoption for Kavrion: keep UEFI->own-stub simplicity; consider PVH as cheap
  alternate path; adopt Ferrite/justOS/Ferrix boot safety (slot checksums,
  fallback, blocklist) for hardware/ISO work; OSDK-like xtask commands already
  present.

## 10. Build, tooling and developer workflow patterns

- **xtask/custom tooling**: Ferrite `cargo xtask`; vibeOS `xtask` with
  `run --headless --smp/--mem/--res/--bus --uefi --tcg`, `screenshot`, `test`,
  `e2e`, `fstest`; Kavrion `cargo xtask uefi/image/run/screenshot/dist`.
- **SDK/OSDK**: Asterinas OSDK + `ktest`; Scarlet `cargo-scarlet` + SDK;
  Ferrix `tools/common/{xtask,check,gate,batch}` with gate pool/landing lock;
  Rux `Makefile` -> `build/Makefile`, `Kernel.toml` generated config,
  `scripts/perf-gate.sh`, `unsafe-meter`.
- **Containers/Nix**: Asterinas Docker dev image + Nix flake; Ferrix Nix? (uses
  Rust toolchain, Dependencies via vendor); Moss Nix flake; SaeOS Nix flake +
  SBuild/reuse; Scarlet Nix + Dockerfile; Rux dev container.
- **Reproducible toolchains**: Rux self-built musl cross toolchains; Zinnia
  custom kernel target JSONs (nightly); Kavrion pinned 1.100.0 + vendored
  `vendor/` offline.
- **Agent-governance docs**: Ferrix `AGENTS.md`/`CLAUDE.md`/`docs/CONVENTIONS.md`
  with roles, landing lock, batch gates, flake policy, certification review;
  Rux `AGENTS.md`/docs "AI and Large Projects" pipeline; vibeOS `CLAUDE.md`
  contract + coordinator/worker/adversarial reviewer; Kavrion workspace
  `AGENTS.md` + HANDOFF + internal docs + local-only CI. Borrow: explicit
  merge-gate commands per subsystem, negative controls, one-worktree-per-task,
  evidence logs, guidelines as review personas (Asterinas `aster-code-review`
  with 81 guidelines/5 personas/benchmark of 58 problems).

## 11. Verification, testing and evidence patterns

| Pattern | Real examples | Kavrion use |
|---|---|---|
| Differential ABI against host Linux | Ferrite `tests/abi` + `scripts/compare.sh`; Lynux `make test-abi` + reference kernel; OchraOS per-syscall tests | Add compact host-vs-Kavrion-guest ABI suite in `kernel-tests`; extend to new syscalls |
| In-guest kernel/unit suites | Rux 2,706 cases; Moss `usertest`; Kavrion host 940+ tests; Asterinas ktest | Keep host unit tests; consider in-guest suite for syscall semantics |
| LTP/xfstests/systemd-tests | Rux LTP 1,139/1,869; Asterinas xfstests; Kavrion F6/systemd/NetworkManager smokes | Local-only subset/matrix; LTP later |
| Formal methods/concurrency models | Rux 164 Kani, loom 8, SPIN 4, Miri; Ferrite Loom + Kani/CBMC + parser proofs; SaeOS Kani crates; rukernel Verus plan | Add Kani/loom for TCB sync/refcount/page tables; Miri on host-testable libs |
| Runtime lock/safety checks | Ferrite `--features lockdep` (SMP chaos + soak); Rux machine unsafe gate; Ferrix device-access and crate-layering gates | Add unsafe allowlist gate + lockdep-style debug checks |
| Boot self-test stages + per-claim evidence | Ferrix stages 0–12 logs `FERRIX-BOOT-OK`, negative controls; Kavrion smokes/HANDOFF logs; Asterinas/OSDK tests | Keep per-smoke logs; add negative controls and zero-panic desktop soak |
| GUI e2e pixel + input | justOS `test-wayland.sh` (wl-test + screenshots); vibeOS e2e; Kavrion wayland/mesa/screenshot smokes; Ferrix hyprix tests | Add stock Wayland client smoke + optional compositor pixel/input test |
| Filesystem power-cut/crash tests | vibeOS `fstest` random power cuts; Ferrix btrfs 249 QEMU kill seeds + host `btrfs check`; Ferrite ext4/JBD2 crash + e2fsck | Use for ext4/journal/snapshot changes |
| Self-hosting | Ferrix builds own image in guest; Ferrite `selfhost.sh`; Asterinas self-host on AsterNixOS; Kontsnor claims rustc in OS | Long-term ABI stress gate after full profile/ISO |
| Benchmark/performance gates | Rux per-subsystem bands + in-tree tools; Ferrite benchmarks vs tuned Linux; Ferrix certified evidence | Define boot/stat/network guard bands; keep `cache` timing logs |

## 12. Packaging and userland integration patterns

- **Kavrion**: xpm + `kavrion-kernel-policy` TOML (`kavrion` default,
  `arch-compat`), xinstall, `kavrion-kernel` provides `linux`, KBI, local repo
  `kavrion.db`, core/full profiles, optional desktop; no pacman backend.
- **Ferrite**: `ferrite-userland` repo with standard Arch PKGBUILDs for
  patched wlroots/labwc, settings app, dictation daemon, theme/desktop;
  `make packages`, `makepkg -si` inside Ferrite.
- **Ferrix**: own `ferrousli` libc, `zinc` zsh-compatible shell, uutils, own
  apps + ports; Debian/glibc binaries; A/B slots + installer.
- **Asterinas**: AsterNixOS (NixOS-based, explicit disclaimer not official
  NixOS), ISO installer; self-host.
- **Scarlet**: bundles (`base`, `desktop` 542 files, `debian`, `android`,
  `buildroot`, `containers`, `full*`) composed by SDK; unikernel builds;
  containers `scbox`.
- **justOS**: Debian package extraction into JustFS system volume; own Store;
  own JustScript apps; dpkg compatibility.
- **Rux**: stock Ubuntu 22.04/24.04 images (GNOME Wayland), OpenHarmony, Alpine
  minimal; self-built musl sysroot.
- **Zinnia**: own bootstrap repo with xbps/Void-like `jinx` package system,
  prebuilt packages; live image.
- **SaeOS**: own `userspace/*` crates + initramfs; Sway/foot ports for desktop.
- Lesson: Kavrion's Arch-native xpm/policy stack is ahead in distro integration;
  Ferrite userland PKGBUILDs and justOS/Ferrix test patterns are the most
  reusable implementation references.

## 13. Agent and development-governance patterns

- **Ferrix**: customer -> product owner -> worker agents in separate git
  worktrees -> shared gate pool -> fast-forward-only landing lock -> promotion
  -> certification consultant with negative controls; decisions recorded dated
  in `docs/backlog/DECISIONS.md`; quality roles for CI/flakes/docs/perf;
  `docs/CONVENTIONS.md` rules derived from real mistakes; batch gate runs.
- **Rux**: autonomous agents produce code/docs/tests; people set goals/review
  architecture/merge gate; one worktree per task; merge gate = 3-arch build +
  boot regression + in-kernel suite + performance bands; guarded bands for 6
  hot subsystems; docs pipeline ("test first", "gates instead of trust",
  "every bug leaves a rule", incident record).
- **vibeOS**: coordinator writes briefs, worker agents in worktrees, full QEMU
  matrix (HVF/TCG, debug/release, 1–8 CPUs, boot paths/buses) before merge;
  independent adversarial reviewer for safety-critical changes; `CLAUDE.md`
  contract.
- **Asterinas**: `.agents/skills/aster-code-review` — 81 coding guidelines
  organized around 5 reviewer personas with stable short names; benchmark 58
  problems / 138 defects from project history; one pass per persona + refute
  each finding before keeping; misses drive guideline/skill changes.
- **Kavrion**: workspace `AGENTS.md` + HANDOFF last "Punto de corte actual" +
  repo docs authority layers; no remote CI; no git ops unasked; DoD block with
  fmt/tests/clippy host+UEFI/smokes/docs; security checklist per delivery.
  Borrow: code-review guideline/persona benchmark, negative controls for
  security checks, per-subsystem guard bands, "every bug leaves a rule".

## 14. Anti-patterns and lessons (what not to do)

- **Zinnia Rust->C rewrite pitfalls**: shared-library kernel modules forced
  custom nightly target + `-Zbuild-std`; userspace `alloc` lacks fallible
  allocations and placement new -> huge kernel stacks (>=28 KiB, 128 KiB
  debug) and opt-level >=1 even for debug; huge single crate compile times;
  `dyn Trait` vtables awkward for VFS/DRM. Kavrion mitigations: fixed stable
  toolchain, in-tree crates, no external crates, strict module split, simple
  owned data structures, watch stack sizes, keep vtables explicit/rare.
- **Unsafe outside a real boundary**: Zinnia author notes few `unsafe` blocks
  don't equal safety; sync/sched/VM/DMA still need audits. Rux defect taxonomy
  shows 11/35 memory-corruption bugs were in safe code (ownership/refcount/
  lock/stack). Use forbid gates + formal proofs + adversarial tests.
- **No graphics = not a desktop** (DragonOS, KontsnorOS, FreeTNU, FluOS);
  **own GUI = ecosystem loss** (justOS, vibeOS, Redox/Orbital, IRON OS); Linux
  ABI + generic DRM/Wayland is the combination that runs stock distros.
- **No LinuxKPI/in-kernel NVIDIA for MVP**: Ferrite's NVIDIA/OpenRM stack is
  huge; Asterinas DRM/Xorg is still without native Wayland; keep GPUs out of
  TCB.
- **AI-generated volume without gates**: many 2026 repos are AI-built; verify
  tests/releases/logs; Rux/Ferrix publish evidence, many others have 0-20
  stars and unverified claims. Never treat README as proof.
- **License hygiene**: check before reusing (GPL-2.0-only DragonOS/OchraOS
  kernel/rukernel/Rabbit; AGPL SaeOS/Trames; unclear Kerla/FTL; none Lynux;
  MPL-2.0 Asterinas file-level; MIT/BSD/Apache attribution-friendly). Kavrion
  is dual GPL-3.0-or-later/commercial.
- **Do not fake ABI/identity**: OchraOS reports 6.12 to silence glibc; Kavrion
  owner chose `0.1.0-kavrion` with benign old-kernel taint; document identity
  policy and never break `sysname=Linux`.
- **Retrofitting namespaces/global tables**: Ferrix designed all eight
  namespaces in from the start (`NsSet` on every task) because retrofitting
  means finding every global table years later; Kavrion already has mount/UTS
  and will add others — evaluate global tables before adding new subsystems.
