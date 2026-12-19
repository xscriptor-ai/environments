# Kavrion / X Linux — project folder

Snapshot: 2026-12-18 (HANDOFF 2026-12-17). Workspace on this machine:
`/home/x/Documents/kernel` (repo `kavrion/workspace`, branch `main`).

Kavrion is a Rust framekernel with Linux x86_64 userspace ABI, own UEFI stub,
own initramfs, ext4 root, systemd 262, DRM/KMS + generic Wayland desktop, KMA
module ABI, KBI/systemd-boot, `kavrion-kernel-policy`, xpm/xpkg integration,
`xinstall`, branding and ISO profile. Distro: X Linux. License: dual
GPL-3.0-or-later / commercial `Kavrion - X - Xscriptor` (ADR-0022). Public
org: `kavrion`. Internal namespace: `kernel` / `kernel-*`.

## Contents of this folder

- The full project skill lives in [`../skills/kavrion-kernel/SKILL.md`](../skills/kavrion-kernel/SKILL.md)
  with 9 references and `scripts/current-handoff.sh`.
- The six Kavrion agents live in [`../agents/`](../agents/):
  `kavrion-kernel-engineer`, `kavrion-abi-syscalls`, `kavrion-fs-net`,
  `kavrion-boot-packaging`, `kavrion-wayland-graphics`,
  `kavrion-qemu-validator`.

## What the skill covers

| Reference | Topic |
|---|---|
| `references/00-index.md` | Authority map (kernel-meta docs vs repo docs vs HANDOFF) and document index |
| `references/01-architecture.md` | Framekernel/TCB, dependency limits, identity, trust boundaries, boot flow, address space, performance baseline |
| `references/02-abi-and-syscalls.md` | Linux ABI contract, ENOSYS policy, syscall map, semantics traps, testing |
| `references/03-fs-net.md` | VFS/ext4/tmpfs/devfs/procfs/sysfs/cgroup2/overlay/9p/mount, page cache, TCP/IP, AF_UNIX, netlink |
| `references/04-boot-packaging-installer.md` | UEFI stub, initramfs, xtask, KBI/systemd-boot, kernel-packaging, xinstall, ISO, xpm/xpkg |
| `references/05-graphics-wayland.md` | DRM/KMS, input, Mesa llvmpipe, generic Wayland policy/smokes, gaps |
| `references/06-testing-validation.md` | Host checks, QEMU smokes, F6/systemd/login release recipes, E2E, packaging, debugging |
| `references/07-standards-dod.md` | Security checklist, modularization 600/800, `unsafe`/TCB, docs, Definition of Done |
| `references/08-status-roadmap.md` | Phases, validated state, pending items, limits, artifacts (refresh from HANDOFF) |

## Hard rules (summary; full text in the skill and workspace AGENTS.md)

- No git operations (`status`, `diff`, `add`, `commit`, `push`, `PR`) without
  explicit user request. No remote CI; local validation only.
- Docs Spanish; code, identifiers, comments and `// SAFETY:` English. No
  emojis. No secrets/local absolute paths/internal notes in `repos/`.
- No external crates in kernel/protected crates or `libs/*`; only exception
  `uefi = "=0.42.0"` vendored for the UEFI stub. `kernel-tools` may use `std`.
- `no_std` + `alloc`; edition 2024, Rust 1.100.0 pinned; targets
  `x86_64-unknown-none` and `x86_64-unknown-uefi`.
- `unsafe` only in TCB (`kernel-core`/arch) with `// SAFETY:` and safe APIs;
  no `unwrap`/`expect`/`todo!`/`unimplemented!` outside tests; typed errors;
  `#[repr(C)]` ABI structs with size/offset tests.
- Soft 600 / hard 800 lines per file; split by domain into folders; extract
  reusable complex code to `libs/<name>`.
- Kernel stays generic Linux ABI; no Hyprland/equisdots/compositor-specific
  code in kernel or base image.
- Kernel validated with release image for F6/systemd (`cargo xtask image
  --release --offline`); debug is ~3x slower and misses timeouts.

## Current state snapshot (verify against HANDOFF before work)

- Closed in VM: F0–F6, Mesa llvmpipe, generic Wayland session smoke
  (`WAYLAND_SMOKE_SHIM=0`), sandbox (namespaces/seccomp/file caps/VFS perms),
  KMA-M3, TPM2/Secure Boot in QEMU, systemd 262 to multi-user/login,
  NetworkManager + DHCP, official initramfs + KBI + systemd-boot, identity
  `Linux 0.1.0-kavrion` / `PRODUCT=Kavrion`, boot ~28 s wall, xinstall with
  post-install validation (`validate.sh`).
- Pending likely: PR/merge `dev->main` (owner), real ISO build with
  `mkarchiso` as root, full profile/desktops E2E offline, xpm/xpkg integration
  on `feature/kavrion-kernel` + signed `[x]` repo, physical hardware/Secure
  Boot/TPM real, SMP scheduler, DMA isolation, optional equisdots layer last.
- Known limits: no ICMP `SOCK_DGRAM/RAW` (`ping`), external DNS unverified on
  host, no LUKS/btrfs in MVP, benign systemd `old-kernel` taint from 0.1.0,
  polkit/journal ACL limits, benign `kernel: enosys 467` if still logged.

## Pairing with prior art

Use [`../prior-art/README.md`](../prior-art/README.md) and
[`../_shared/kavrion-adoption.md`](../_shared/kavrion-adoption.md) for
concrete ideas from Ferrix, Ferrite, Rux, Zinnia, Asterinas, Scarlet, justOS
and others (ABI conformance harness, DRM completeness, dma-buf/PRIME, stock
Wayland client smoke, typed device model, ring-3 drivers, self-host tests,
safety defaults, AI-agent merge gates).
