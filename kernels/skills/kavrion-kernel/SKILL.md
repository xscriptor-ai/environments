---
name: kavrion-kernel
description: "Kavrion/X Linux kernel workspace reference (snapshot 2026-12-17/18): Rust framekernel with Linux x86_64 userspace ABI, UEFI stub, own initramfs, ext4/systemd 262, DRM/KMS + generic Wayland desktop, KBI/systemd-boot, kavrion-kernel-policy, xpm/xpkg, xinstall and ISO. Use when working in /home/x/Documents/kernel (any repos/kernel-* crate, libs/, scripts/, kernel-packaging, kernel-tests), when diagnosing boot/QEMU/smoke/systemd/NetworkManager/Wayland issues, when implementing or reviewing ABI/fs/net/DRM changes, or when planning and validating the next Kavrion milestone."
metadata:
  kind: project-reference
  domain: os-kernel
  updated: "2026-12-18"
  workspace: "/home/x/Documents/kernel"
  entrypoint: "SKILL.md"
---

# Kavrion kernel workspace skill

Project skill for the Kavrion kernel (public org `kavrion`, internal namespace
`kernel` / `kernel-*`, distro X Linux). Snapshot date: 2026-12-18. The
authoritative design is `kernel/.local/kernel-meta/docs/`, the authoritative
current state is the last "Punto de corte actual" section of
`kernel/.local/kernel-meta/HANDOFF.md`, and the authoritative code docs are
each repo's `docs/tecnica.md` and `docs/estructura.md`.

## First action in any session

1. Read `/home/x/Documents/AGENTS.md`, then
   `kernel/.local/kernel-meta/AGENTS.md` and the last section of
   `kernel/.local/kernel-meta/HANDOFF.md` (or run
   `scripts/current-handoff.sh`).
2. Before touching a repo, read its `README.md`, `docs/README.md`,
   `docs/tecnica.md` and `docs/estructura.md`, plus its `AGENTS.md` if present.
3. Check current state; do not trust the status snapshot in this skill if it
   conflicts with HANDOFF or the code.

## Hard rules (never violate)

- **No git operations without explicit user request**: no `status`, `diff`,
  `add`, `commit`, `push`, `PR`, branch changes. This applies to all repos and
  the workspace.
- **No remote CI**: everything runs locally. Workflows stay `workflow_dispatch`
  only; never create/trigger/depend on remote CI. Local matrix:
  `scripts/ci-release-matrix.sh`.
- **Stay in scope**: do not edit files outside the repo/area assigned; do not
  modify `kernel/.local/` unless the task asks for it.
- **Language**: documentation in Spanish; code, identifiers, comments and
  `// SAFETY:` in English. No emojis in files.
- **No external crates** in `kernel-abi`, `kernel-boot`, `kernel-core`,
  `kernel`, `kernel-fs`, `kernel-net`, `kernel-drivers`, `kernel-gfx`,
  `kernel-libs`, `kernel-user`, or `libs/*`. `kernel-tools` may use `std`.
  Sole exception: the UEFI stub may use `uefi = "=0.42.0"`, vendored in
  `vendor/`.
- **`no_std` + `alloc`** in kernel/protected crates; `std` only in host tools
  and tests (`#![cfg_attr(not(test), no_std)]`). Targets:
  `x86_64-unknown-none`, `x86_64-unknown-uefi`; Rust edition 2024, toolchain
  pinned to 1.100.0 in `rust-toolchain.toml`.
- **`unsafe` only in the TCB** (`kernel-core`/`arch`) with `// SAFETY:` and a
  safe API around it. Exceptions in `kernel/src` (loader, user copies, init)
  are documented debt; do not add more.
- **No `unwrap()`/`expect()`** in kernel code (tests allowed). No `todo!()` /
  `unimplemented!()` in public APIs; return typed errors (`NotSupported`, etc.).
- **Licensing**: dual GPL-3.0-or-later / commercial `Kavrion - X - Xscriptor
  <x@xscriptor.com>` (ADR-0022). Never add MIT or incompatible code.
  Public product name: Kavrion; distro: X Linux.
- **Kernel is generic Linux ABI**: no Hyprland/equisdots/compositor-specific
  code in the kernel or base image. Hyprland is not a dependency or target.
- Do not put agent conversations, local paths, secrets or internal notes into
  `repos/`; internal information belongs in `kernel-meta` only.
- Never use `--all-features` on the workspace (it enables the UEFI stub on the
  host). Build the stub explicitly for `x86_64-unknown-uefi --features uefi`.

## Workspace map

```text
/home/x/Documents/kernel/            repo kavrion/workspace (branch main)
  AGENTS.md (parent /home/x/Documents/AGENTS.md)
  Cargo.toml, Cargo.lock, rust-toolchain.toml, .cargo/config.toml (vendor offline)
  scripts/{env.sh,repo-cargo.sh,sync-repos.sh,repos.list,ci-release-matrix.sh}
  docs/{README,estructura,entorno-y-toolchain,build-y-pruebas,estado-y-roadmap,tecnica,licencia}.md
  .local/kernel-meta/{AGENTS.md,HANDOFF.md,SESSION-LOG.md,docs/,decisions/,agent-notes/}
  repos/   13 component repos + optional xpm/ xpkg/ (feature/kavrion-kernel)
  libs/    kavrion/libs: ext4-ro, free-list-alloc
  vendor/  kavrion/vendor (offline crates; uefi 0.42.0)
  cache/   local lab: f6/, vm/, live-test/, offline-repo/, live-root (ignored)
  esp/ dist/ target/                   generated artifacts (ignored)
```

Components: `kernel` (composition, syscall glue, loaders, drm/, input/,
process/, fd/, vfs/, drivers), `kernel-abi` (numbers, structs, errno, flags,
`identity.rs`), `kernel-boot` (boot info, cmdline), `kernel-core` (TCB: arch
x86_64, MMU, paging, IRQ, timers/clock, KMA loader, user_space copies),
`kernel-drivers` (PCIe, virtio, NVMe, xHCI, NIC, ACPI/AML), `kernel-fs` (VFS,
ext4, tmpfs, devfs, devpts, procfs, sysfs, cgroup2, overlay, 9p, mount),
`kernel-net` (TCP/IP stack, AF_UNIX, netlink route/generic), `kernel-gfx`
(DRM core/uapi/compositor), `kernel-libs` (KMA module support), `kernel-user`
(ABI), `kernel-tools` (std host tools), `kernel-packaging` (initramfs, PKGBUILD,
policy, scripts/x CLI, installer, iso, tools, tests), `kernel-tests` (host
tests, userland fixtures, QEMU smokes).

Dependency rules (no cycles; `kernel` is the only composer):

```text
kernel-abi, kernel-boot -> nothing
kernel-core       -> kernel-abi, kernel-boot
kernel-fs/net/drivers -> kernel-abi, kernel-core
kernel-gfx        -> nothing (future kernel-abi/kernel-core)
kernel-libs       -> nothing
kernel-user       -> kernel-abi
kernel-tools      -> std
kernel            -> abi, boot, core, fs, net, drivers, gfx, libs (+ optional vendored uefi stub)
```

## Where to add what

| Task | Repo / path |
|---|---|
| Syscall numbers/structs/errno/flags, uname identity | `repos/kernel-abi` (`src/identity.rs` for identity) |
| Syscall dispatch and glue, most services | `repos/kernel/src/syscall/` (+ `fs/`, `fs_extra/`, `misc_extra/`, `net/`, `time/`, `xattr/`, `namespace/`) |
| Process/thread, signals, pending ops, creds, seccomp, file caps, mm, VMAs | `repos/kernel/src/process/` (`pending/`, `cred/`, `seccomp/`, `file_caps/`, `mm/`, `vma/`, `wait/`, `uts/`) |
| FD table, char devices, mount fds, ops | `repos/kernel/src/fd/` |
| VFS in the composing crate, namespaces, permissions | `repos/kernel/src/vfs/` |
| Filesystems and cgroup2 | `repos/kernel-fs/src/{vfs,ext4_fs,mount,tmpfs,devfs,devpts,procfs,sysfs,cgroup2,overlay,ninep}` |
| ext4 on-disk library | `libs/ext4-ro` |
| Sockets, TCP/IP, AF_UNIX, netlink | `repos/kernel-net/src/{stack,stack/tcp,unix,netlink,netlink/route}`, glue `repos/kernel/src/net`, `syscall/net` |
| DRM/KMS, virtio-gpu, input/evdev, gfx compositor | `repos/kernel/src/drm/` (`backend/`, `file/`, `ioctl/`, `virtio/`), `src/virtio_gpu/`, `src/input/`, `src/gfx/`, `repos/kernel-gfx/src/{drm,compositor}` |
| TCB, arch, paging, IRQ, clock, KMA, UEFI stub | `repos/kernel-core/src/{arch/x86_64,kma,user_space}`, `repos/kernel-boot`, `repos/kernel/src/bin/uefi.rs` (`--features uefi`) |
| Drivers (virtio-blk/net/gpu, NVMe, xHCI, e1000e/igc, IOMMU, TPM) | `repos/kernel/src/{virtio_blk,virtio_net,nvme,virtio_gpu,tpm}`, `repos/kernel-drivers` |
| Packaging, initramfs, xinstall, ISO, x/kavrion scripts | `repos/kernel-packaging/` (`initramfs/`, `installer/`, `iso/`, `scripts/`, `tools/`, `PKGBUILD`, policy) |
| Tests, userland fixtures, QEMU smokes | `repos/kernel-tests/` (`qemu/`, `userland/`), workspace `scripts/ci-release-matrix.sh` |
| Subsystem docs | `repos/<repo>/docs/{README,tecnica,estructura}.md`; workspace `docs/` |
| Design decisions and roadmap | `kernel/.local/kernel-meta/docs/` (ADRs in `17-adrs.md`, phases in `16-roadmap-y-hitos.md`, standards in `19-estandares-desarrollo.md`) |

## Build and validate (run from workspace root)

```bash
source scripts/env.sh
cargo test --workspace --offline
cargo clippy --workspace --all-targets --offline -- -D warnings
cargo clippy -p kernel --target x86_64-unknown-uefi --features uefi --bin kernel-uefi --offline -- -D warnings
cargo fmt --check
cargo check -p kernel --target x86_64-unknown-none
cargo xtask image --release --offline       # bootable ESP (use release for F6)
cargo xtask uefi --release --offline
cargo xtask dist [--release] [--with-kbi]
bash repos/kernel-packaging/tests/run.sh
bash repos/kernel-packaging/tools/build-packages.sh
# xpm/xpkg checkouts are not workspace members:
scripts/repo-cargo.sh xpm test -p xpm-core -p xpm --offline
scripts/repo-cargo.sh xpkg test --offline
```

Key gotchas:

- **F6 (systemd 262 to multi-user/login) must be validated with the release
  image**: `cargo xtask image --release --offline`. Debug boots are ~3x slower
  and do not fit the 900 s lab timeout.
- If fixtures under `repos/kernel-tests/userland/` change, rebuild
  `userland/build/initramfs.cpio` with
  `bash repos/kernel-tests/userland/build.sh` before `cargo xtask image`.
- `xtask uefi` does not copy to `esp/`; use `xtask image` to prepare ESP.
  After rebuilding, update `cache/vm/esp/EFI/BOOT/BOOTX64.EFI` for the
  interactive VM (`cache/vm/run-vm.sh`).
- `repos/xpm` and `repos/xpkg` have their own workspaces; plain `cargo` inside
  them picks up the root vendor substitution and breaks deps. Use
  `scripts/repo-cargo.sh`.
- Internal state is in `HANDOFF.md`; do not duplicate it into repos. Refresh
  docs at close of a block (`README`, `docs/README`, `docs/tecnica`,
  `docs/estructura`, workspace docs, `HANDOFF.md`).
- No remote CI. Logs live under `cache/f6/logs/` and `cache/live-test/`.
- Smoke and E2E recipes: `references/06-testing-validation.md`.

## Current state snapshot (2026-12-17, verify against HANDOFF)

- Closed in VM: F0–F6, Mesa llvmpipe, generic Wayland session smoke with shim
  off (`WAYLAND_SMOKE_SHIM=0`), sandbox (namespaces, seccomp, file caps, VFS
  permissions), KMA-M3, TPM2/Secure Boot in QEMU, systemd 262 to
  multi-user/login, NetworkManager + DHCP, official initramfs + KBI +
  systemd-boot, identity `0.1.0-kavrion` (`SYSNAME=Linux`, `PRODUCT=Kavrion`),
  boot ~28 s (ext4 dir cache), xinstall with post-install validation.
- Likely pending (recheck): PR/merge `dev->main` is owner-only; real ISO build
  with `mkarchiso` as root; full profile/desktops E2E offline; xpm/xpkg
  integration on `feature/kavrion-kernel` and signed `[x]` repo; physical
  UEFI hardware + real Secure Boot/TPM; SMP scheduler; DMA isolation; optional
  equisdots layer last.
- Known limits: no ICMP `SOCK_DGRAM/RAW` (`ping` fails); external DNS not
  verified on host; no LUKS/btrfs in MVP; benign `old-kernel` taint from
  `0.1.0`; polkit/journal ACL limits; benign `kernel: enosys 467`
  (`open_tree_attr`) if still present.

## References

| File | Use |
|---|---|
| `references/00-index.md` | Authority map and document index |
| `references/01-architecture.md` | Framekernel, layers, object model, boot flow, identity |
| `references/02-abi-and-syscalls.md` | Linux ABI surface, syscall triage, security primitives |
| `references/03-fs-net.md` | VFS/filesystems/mount API, page cache, network stack |
| `references/04-boot-packaging-installer.md` | UEFI/initramfs/KBI, xtask, packaging, xinstall, ISO, xpm/xpkg |
| `references/05-graphics-wayland.md` | DRM/KMS, input, Mesa, generic Wayland desktop rules and smokes |
| `references/06-testing-validation.md` | Full local validation matrix, artifacts, debugging |
| `references/07-standards-dod.md` | Security checklist, modularization limits, Definition of Done |
| `references/08-status-roadmap.md` | Snapshot of phases, decisions, open debt, how to refresh |
| `scripts/current-handoff.sh` | Print the last "Punto de corte actual" from HANDOFF |

External packs worth loading alongside: `linux-rust-kernel` (Linux 7.x/Arch
ABI/GPU/NVIDIA context) and `rust-kernel-prior-art` (Ferrix, Ferrite, Rux,
Zinnia, Asterinas and other Rust kernels with Wayland).
