# Rust kernel prior art — research pack

Snapshot: 2026-12-18. This folder indexes the research on kernels written in
Rust (or mostly Rust) that implement a Linux-like userspace ABI and/or run
Wayland/X11 desktops, and what Kavrion can learn from them.

## What lives where

| Path | Content |
|---|---|
| [`../skills/rust-kernel-prior-art/SKILL.md`](../skills/rust-kernel-prior-art/SKILL.md) | Entry-point skill: headline findings, quick comparison, how to use the pack |
| `../skills/rust-kernel-prior-art/references/` | Full reference set: sources, matrix, Ferrix/Ferrite/Rux/Zinnia/Asterinas dossiers, other projects, Wayland kernel requirements, Kavrion adoption, research log, `prior-art.tsv` |
| `../agents/rust-kernel-prior-art-scout.md` | Research scout agent: searches/verifies licenses/claims and turns findings into recommendations |
| [`../_shared/matrix.md`](../_shared/matrix.md) | Cross-kernel comparison, tiers, selection guidance, opportunities |
| [`../_shared/kernel-structures.md`](../_shared/kernel-structures.md) | Source trees, crate/workspace maps and module boundaries per kernel |
| [`../_shared/design-patterns.md`](../_shared/design-patterns.md) | Programming/design pattern catalog across kernels with concrete paths and adoption notes |
| [`../_shared/wayland-kernel-requirements.md`](../_shared/wayland-kernel-requirements.md) | Audit checklist: what a non-Linux kernel needs for Wayland/X11 (with Kavrion status) |
| [`../_shared/kavrion-adoption.md`](../_shared/kavrion-adoption.md) | Concrete backlog mapping prior-art ideas to Kavrion gaps |
| [`../_shared/sources.md`](../_shared/sources.md) | Primary URLs, search queries used, caveats, refresh procedure |
| [`../_shared/research-log.md`](../_shared/research-log.md) | Chronology of discoveries and open questions |
| [`../_shared/prior-art.tsv`](../_shared/prior-art.tsv) | Machine-readable project matrix (29 rows) |
| [`../_shared/refresh-sources.sh`](../_shared/refresh-sources.sh) | Curls repo metadata + READMEs into a cache dir and prints a TSV summary |

Per-kernel dossiers live in sibling folders: [`ferrix`](../ferrix/README.md),
[`ferrite`](../ferrite/README.md), [`rux`](../rux/README.md),
[`zinnia`](../zinnia/README.md), [`asterinas`](../asterinas/README.md),
[`scarlet`](../scarlet/README.md), [`justos`](../justos/README.md),
[`starryos`](../starryos/README.md), [`saeos`](../saeos/README.md),
[`dragonos`](../dragonos/README.md), [`kontsnoros`](../kontsnoros/README.md),
[`ochraos`](../ochraos/README.md), [`freetnu`](../freetnu/README.md),
[`moss`](../moss/README.md), [`kerla-ftl`](../kerla-ftl/README.md),
[`redox`](../redox/README.md), [`vibeos`](../vibeos/README.md),
[`nyx`](../nyx/README.md), [`otros`](../otros/README.md).

## Headline answers

1. **Zinnia is real and independent** (`zinnia-os/zinnia`, BSD-3, Marvin
   Friedrich): modular 64-bit Unix-like kernel, nearly 100% Rust on `main`,
   POSIX + Linux/BSD extensions, DRM + evdev + fbcon, modules as ELF shared
   libs loaded from initrd, UEFI, ran Weston (Wayland) and XFCE (X11) on QEMU
   and a ThinkPad E14 G7. On 2026-10-21 the author announced a C23 rewrite on
   the `rewrite` branch. It is not a Kavrion project.
2. **Rust kernels running Wayland desktops (Dec 2026):** Ferrix (own Wayland
   compositor `hyprix` reading `hyprland.conf`), Ferrite (labwc/wlroots
   Wayland desktop, DRM/KMS/GEM, Arch-style PKGBUILDs), Rux (unmodified
   Ubuntu 22.04 GNOME Shell on Wayland; Ubuntu 24.04 systemd 255 graphical),
   Scarlet (Wayland bridge into own SWS desktop), justOS (Wayland client
   compatibility + Linux DRM on its own desktop), SaeOS (Sway + foot software
   rendering), plus Zinnia-Rust (Weston) historically.
3. **Asterinas 0.19** is the closest architecture reference (framekernel/OSTD,
   `aster-drm` GEM dumb/KMS + Xorg modesetting/Mesa) but native Wayland is
   still open (issue #4070; dma-buf/PRIME PR #4518 open).
4. **Kavrion is already ahead on generic Wayland smoke** (logind/seat/weston-
   headless/wl_shm green with shims off) while peers use stock compositors or
   their own desktop; best next additions are stock-client smoke, DRM/KMS
   completeness, differential ABI tests, stock compositor matrix (optional).

## Refresh

Run `../_shared/refresh-sources.sh [outdir]` (default
`/tmp/opencode/rust-kernel-prior-art-cache`). GitHub unauthenticated API limit
is 60 requests/hour; the script falls back to raw README fetch on API failure
and prints `?` for metadata it could not fetch. Re-verify stars, branches and
licenses before quoting externally; the `zinnia` default branch may show the
C23 `rewrite` tree while the Rust code remains on `main`.
