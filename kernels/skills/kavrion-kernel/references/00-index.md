# 00 — Authority map and document index

Three layers of documentation; do not mix them.

| Layer | Location | Authority |
|---|---|---|
| Design/roadmap/ADRs | `kernel/.local/kernel-meta/docs/` | intent: scope, requirements, phases, decisions |
| Operational state | `kernel/.local/kernel-meta/HANDOFF.md` (last "Punto de corte actual") | what is green, what is missing, gotchas, next step |
| Implementation | `repos/<repo>/README.md`, `docs/{README,tecnica,estructura}.md` (+ `docs/tecnica/NN-*.md`) | real modules, APIs, limits, file tree |
| Workspace orchestration | `kernel/docs/` | build, toolchain, tests, status, license |
| Rules | `/home/x/Documents/AGENTS.md`, `kernel/.local/kernel-meta/AGENTS.md` | normative for agents |

If code and design disagree: behavior + tests describe what exists; fix
status docs (`README`/`docs`, `HANDOFF`); if the design changes, add or
supersede an ADR in `17-adrs.md` and update affected docs. Never copy
`kernel-meta` content into `repos/`.

## kernel-meta/docs map (25 documents)

| Doc | Topic |
|---|---|
| `01-vision-y-alcance.md` | Vision, scope, non-goals |
| `02-requisitos.md` | Requirements (ABI, NFR, drivers, GPU, security) |
| `03-arquitectura.md` | Framekernel, layers, components, trust boundaries, object model, address space |
| `04-boot-y-firmware.md` | UEFI, ACPI, boot info, initrd |
| `05-memoria.md` | Physical/virtual memory, allocators, VMAs, page cache |
| `06-cpu-scheduler-ipc.md` | Tasks/threads, scheduler, signals, futex, IPC |
| `07-abi-syscalls.md` | Linux x86_64 ABI surface, syscall strategy, errno/ENOSYS policy |
| `08-vfs-filesystems.md` | VFS, tmpfs, devtmpfs, procfs/sysfs, ext4, overlay, 9p |
| `09-red-y-ipc.md` | Sockets, IPv4/TCP/UDP, DHCP, netlink, AF_UNIX |
| `10-drivers-y-hardware.md` | PCIe, virtio, NVMe, xHCI, NIC, ACPI/AML, IOMMU |
| `11-graficos.md` | GOP, DRM/KMS dumb, virtio-gpu, evdev, compositor, Mesa, NVIDIA out of kernel |
| `12-seguridad.md` | Capabilities, seccomp, namespaces, W^X, DMA/IOMMU, fuzzing/LTP |
| `13-testing-y-calidad.md` | Host tests, smokes, QEMU, LTP/syzkaller direction |
| `14-build-tooling-y-packaging.md` | Toolchain, xtask, packaging, repo layout |
| `15-integracion-arch-y-x.md` | Arch/xpm integration and X Linux relationship |
| `16-roadmap-y-hitos.md` | Phases F0–F6 and milestones |
| `17-adrs.md` | All ADRs (see below for key ones) |
| `18-glosario-y-referencias.md` | Glossary and references |
| `19-estandares-desarrollo.md` | Security checklist, modularization, Definition of Done |
| `20-plan-f4-graficos.md` | F4 graphics plan (history/detail) |
| `21-xpm-requisitos-kernel.md` | Kernel requirements from xpm |
| `22-f2-dinamico-mmap-ldso.md` | Dynamic loader/mmap plan (history/detail) |
| `23-integracion-arch-xpm.md` | Arch compatibility boundary, xpm official manager |
| `24-abi-modulos-kavrion.md` | Kavrion module ABI (KMA), not Linux KABI |
| `25-kavrion-kernel-policy.md` | kavrion-kernel-policy TOML schema, profiles, xpm consumption |

Key ADRs: 0001 Linux userspace ABI, no Linux modules; 0002 framekernel with
confined `unsafe`; 0003 monorepo workspace; 0004 x86_64 first, aarch64 later;
0005 own PE UEFI stub + Limine/PVH fallback; 0006 ext4 RO + overlay, btrfs RO;
0007 GOP + DRM/KMS dumb + virtio-gpu, no NVIDIA in kernel; 0008/0022 license;
0010 own init first, systemd in F6; 0011 IPv4 minimal (no netfilter/eBPF);
0014 stub UEFI with vendored `uefi`; 0020 Mesa deferred to F5/F6; 0021 UP in
F4 (`-smp 1`); 0023 kernel provider/policy/profiles; 0024 KMA own module ABI;
0025 policy schema; 0026 KBI instead of UKI.

## Workspace docs map

- `kernel/docs/estructura.md` — tree, what is versioned/generated, workspace
  member composition (14 members), repo layout requirement.
- `kernel/docs/build-y-pruebas.md` — full commands for host checks, bare-metal,
  UEFI, image/QEMU, dist, smokes, packaging, xpm/xpkg, local release matrix.
- `kernel/docs/entorno-y-toolchain.md` — Rust 1.100.0, targets, `vendor/`,
  host requirements (QEMU/OVMF/mkarchiso).
- `kernel/docs/estado-y-roadmap.md` — last validated status and pending.
- `kernel/docs/tecnica.md` — index of per-repo technical docs.
- `kernel/docs/licencia.md` — dual license details.
- `kernel/scripts/README.md` — env, sync, repo-cargo, matrix.

## Per-repo docs to read before edits

Each of the 13 component repos (and `libs/ext4-ro`, `libs/free-list-alloc`)
keeps `README.md`, `docs/README.md`, `docs/tecnica.md`, `docs/estructura.md`.
`kernel-packaging` also has `docs/instalador-y-iso.md` and
`docs/build-e-instalacion.md`. `kernel-tests` has `qemu/README.md` (smoke
variables and markers) and docs for its fixtures.

## Refresh procedure

1. Run `scripts/current-handoff.sh` and read the latest section fully.
2. Re-read `kernel/docs/estado-y-roadmap.md` if it is newer than HANDOFF.
3. Check `git -C ... log -1` only if the user explicitly asks about git state.
4. When closing work, update `HANDOFF.md` (+ `SESSION-LOG.md` if the task
   asks) and the affected repo docs; do not commit without permission.
