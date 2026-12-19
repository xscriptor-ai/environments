# DragonOS dossier

Snapshot: 2026-12-18. Repo: https://github.com/DragonOS-Community/DragonOS ·
Site: https://dragonos.org · Docs: https://docs.dragonos.org.cn · License:
GPL-2.0 · Stars: 1,244 · Active (pushed 2026-12-18) · Architecture: x86_64.

## What it is

A lightweight 64-bit operating system with an independent kernel built from
scratch in Rust for the "Agent Native" era, providing **Linux binary (ABI)
compatibility**. Purpose-built as a streamlined **Guest OS** for AI agent
sandboxes and cloud-native services. Releases: 0.4.0 (2025-12-22) focused on
Linux semantic alignment and container/cloud-native foundations (I/O
multiplexing, POSIX timers, tmpfs, mount propagation, procfs, overlayfs
case coverage); 0.3.0 (2025-11-20) added running Go programs directly.
Playground / nightly builds available.

## Strengths: Linux ABI + cloud-native features

- Default rootfs **Ubuntu 24.04** on x86_64 with direct `apt` package
  management; dynamic and static linking (glibc/musl); mainstream languages
  C/C++, Go, Python, Rust; MySQL, ClickHouse, Redis run unmodified.
- Compatibility with **Cube Sandbox** (~10% memory savings vs Linux in
  high-density deployments) and **Docker**; full kernel support for Linux
  namespaces, **cgroup v2**, **seccomp**.
- Storage/FS: unified VFS, page cache, **overlayfs**, **virtio-fs**, **FUSE**,
  ext4, tmpfs, procfs/sysfs/cgroup2.
- Networking/guest-host: independent IPv4/IPv6 stack, **netns**, **veth**,
  software bridges, **nftables/conntrack**, **virtio-vsock**.
- Observability/elasticity: **eBPF**, kprobes, uprobes, tracepoints,
  `perf_event_open`, virtio-balloon, OOM killer/reaper.
- CI compatibility dashboard (ci-dashboard.dragonos.org) tracks Linux
  compatibility.

## Graphics / Wayland status

Tree search found only `kernel/src/driver/video/fbdev` (fbcon framebuffer
console) + `virtio-drivers` GPU device code; **no DRM/KMS, no compositor, no
Wayland/X11 docs**. Not a desktop reference; it is a cloud/container kernel
reference. (If a Wayland path exists outside the searched tree, verify before
claiming.)

## Lessons for Kavrion

- **Feature matrix to compare for containers/sandboxes**: namespaces, cgroup2,
  seccomp, eBPF/perf, netns/veth/bridge/nftables/conntrack, virtio-vsock,
  overlayfs, virtio-fs, FUSE, balloon/OOM reaper. Kavrion has sandbox basics
  and cgroup2; DragonOS shows the full cloud-native surface expected by
  container runtimes and why (Cube/Docker compatibility).
- **Ubuntu rootfs + apt** is an alternate test target to Kavrion's Arch/xpm
  rootfs; useful as an independent ABI conformance image if lab space allows.
- Observability (eBPF, kprobes, tracepoints, perf) is a long-term direction
  Kavrion's ADR-0011 excludes today; treat as post-MVP.
- **License GPL-2.0** (per GitHub, likely GPL-2.0-only): check LICENSE before
  reusing code with GPL-3.0-or-later/commercial Kavrion; design facts only.

## Sources

- https://github.com/DragonOS-Community/DragonOS (`README.md`)
- https://docs.dragonos.org.cn/introduction/features.html
- https://ci-dashboard.dragonos.org
- 0.4.0 / 0.3.0 changelogs via docs.dragonos.org.cn

## Source structure and patterns

Full map: [`../_shared/kernel-structures.md`](../_shared/kernel-structures.md); cross-kernel catalog: [`../_shared/design-patterns.md`](../_shared/design-patterns.md).

- Root + `kernel/src` (domains `arch/{x86_64(128),riscv64(51),loongarch64(37)}`, `bpf/{classic,helper,map,prog,sys_bpf,verify}`, `cgroup/{controllers,cpu,cpuset,freezer,memory,pids_account,threaded,file_permissions}`, `debug/{kprobe,klog,jump_label,rcu,task_dump,tracing,traceback}`, `driver/{acpi,base,block,char,clocksource,disk,firmware,input,...}`, `fs`, `mm`, `net`, `process`, `sched`, `syscall`, `ipc`, `time`) + `kernel/crates` (~24 helper crates: another_ext4, smoltcp fork, rust-slabmalloc, kprobe, kdepends, kcmdline_macros, asm_macros, rbtree, ida, napi-state, net-gso, pvm-bootstrap...) + `build-scripts/{kernel_build,gen_kallsyms}` + `config/{app-blocklist.toml,rootfs-manifests}`.
- Patterns: many small internal crates for reusable kernel logic; `kdepends`/`kcmdline_macros`/`asm_macros` procedural helpers; kprobe/trace/bpf/observability subsystems in-tree; per-arch directories; Linux-compat CI dashboard; container/cloud kernel feature scope.
