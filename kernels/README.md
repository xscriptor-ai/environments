# Kernels Pack — agents, skills, dossiers and docs (December 2026)

Environment pack for OpenCode covering **Kavrion / X Linux** and prior art from
kernels written in Rust (or mostly Rust) with Linux userspace ABI compatibility
and/or Wayland/X11 desktops. Snapshot date: **2026-12-18**.

Designed to live in `xscriptor-ai/environments/kernels/` with one folder per
kernel and flat `agents/` + `skills/` at the environment root (the convention
used by the other environment packs).

## Contents

| Path | What it is |
|---|---|
| [`kavrion/`](kavrion/README.md) | Project dossier for Kavrion/X Linux (workspace `/home/x/Documents/kernel`) |
| [`prior-art/`](prior-art/README.md) | Research pack overview, methodology, refresh procedure |
| [`ferrix/`](ferrix/README.md) | Ferrix dossier (own Wayland compositor `hyprix`, ring-3 drivers, MIT) |
| [`ferrite/`](ferrite/README.md) | Ferrite dossier (Linux x86_64 ABI `no_std`, labwc/Wayland, DRM/KMS/GEM, Arch PKGBUILDs, MIT) |
| [`rux/`](rux/README.md) | Rux dossier (Linux ABI as spec, Ubuntu GNOME Wayland, verification culture, MIT) |
| [`zinnia/`](zinnia/README.md) | Zinnia dossier (Rust `main` branch, Weston/XFCE, C23 rewrite, BSD-3) |
| [`asterinas/`](asterinas/README.md) | Asterinas dossier (framekernel/OSTD, `aster-drm`, Wayland status, MPL-2.0) |
| [`scarlet/`](scarlet/README.md) | Scarlet dossier (multi-ABI, SWS + Wayland bridge, MIT) |
| [`justos/`](justos/README.md) | justOS dossier (Linux ABI translation, Debian userland, Wayland client test, GPL-3.0) |
| [`starryos/`](starryos/README.md) | StarryOS dossier (ArceOS components, X11 via fbdev+evdev, Apache-2.0) |
| [`saeos/`](saeos/README.md) | SaeOS dossier (Sway + foot software Wayland desktop, AGPL-3.0-only) |
| [`dragonos/`](dragonos/README.md) | DragonOS dossier (Linux ABI, Ubuntu rootfs, containers/cloud, fbdev only, GPL-2.0) |
| [`kontsnoros/`](kontsnoros/README.md) | KontsnorOS dossier (Arch/Alpine rootfs, self-hosting, framebuffer, GPL-3.0) |
| [`ochraos/`](ochraos/README.md) | OchraOS dossier (framekernel roadmap with planned Wayland compositor, GPL-2.0-only) |
| [`freetnu/`](freetnu/README.md) | FreeTNU dossier (X11 works; detailed Plasma Wayland kernel gap table, BSD-2) |
| [`moss/`](moss/README.md) | Moss dossier (AArch64 async Rust kernel, Arch binaries, MIT) |
| [`kerla-ftl/`](kerla-ftl/README.md) | Kerla (historical Linux-ABI Rust kernel) and FTL (cloud OS) |
| [`redox/`](redox/README.md) | Redox OS dossier (microkernel Rust OS, Orbital, own ABI, MIT) |
| [`vibeos/`](vibeos/README.md) | vibeOS dossier (arm64 zero-dep Rust OS, own compositor, handle model, MIT) |
| [`nyx/`](nyx/README.md) | Nyx dossier (real Intel laptop, own GPU/Wi-Fi/desktop, Apache-2.0) |
| [`otros/`](otros/README.md) | Lynux, rukernel, FluOS, IRON OS, Rabbit, qunix, Trames runtime, CottonOS and non-Rust benchmarks |
| [`_shared/`](_shared/README.md) | Cross-kernel matrix, **kernel structures**, **design patterns**, Wayland requirements, Kavrion adoption, sources, research log, TSV, refresh script |
| `agents/` | 7 installable OpenCode subagents (6 Kavrion + prior-art scout) |
| `skills/` | 2 installable skills (`kavrion-kernel`, `rust-kernel-prior-art`) with references and scripts |

## Agents (flat, as OpenCode expects)

| Agent | Purpose |
|---|---|
| `kavrion-kernel-engineer` | General Kavrion kernel work across the workspace; routes to specialists |
| `kavrion-abi-syscalls` | Linux x86_64 ABI, syscalls, identity, ENOSYS triage, caps/seccomp/namespaces/cgroup2 |
| `kavrion-fs-net` | VFS/ext4/tmpfs/devfs/procfs/sysfs/mount, page cache, TCP/IP, AF_UNIX, netlink, NetworkManager |
| `kavrion-boot-packaging` | UEFI stub, initramfs, xtask, KBI/systemd-boot, PKGBUILD/policy, xinstall, ISO, xpm/xpkg |
| `kavrion-wayland-graphics` | DRM/KMS, virtio-gpu, evdev, Mesa llvmpipe, generic Wayland session smokes, policy guardrails |
| `kavrion-qemu-validator` | Local validation/evidence: tests, clippy, release image, QEMU smokes, E2E installs |
| `rust-kernel-prior-art-scout` | Researches/compares Rust kernels, verifies licenses/claims, recommends for Kavrion |

## Skills

- `kavrion-kernel` — Kavrion workspace reference: architecture, ABI/syscalls,
  fs/net, boot/packaging/installer/ISO, DRM/Wayland, validation, standards/DoD,
  status snapshot, `scripts/current-handoff.sh`.
- `rust-kernel-prior-art` — prior-art research pack: sources, matrix, dossiers
  (Ferrix/Ferrite/Rux/Zinnia/Asterinas/others), Wayland kernel requirements,
  Kavrion adoption backlog, research log, `scripts/refresh-sources.sh`.

## Install

```bash
# From this kernels/ folder
cp agents/*.md ~/.config/opencode/agents/
cp -r skills/* ~/.config/opencode/skills/
# Optional: make scripts executable
chmod +x skills/kavrion-kernel/scripts/current-handoff.sh \
         skills/rust-kernel-prior-art/scripts/refresh-sources.sh
```

Restart OpenCode afterwards. The agents ship with `edit: allow` and
`bash: "*": allow` plus `ask` rules for destructive/system commands.

## Add this pack to xscriptor-ai/environments

1. Copy this `kernels/` folder to the root of the `environments` repo.
2. Add a row to the table in `environments/README.md`:

   ```markdown
   | [kernels](kernels/) | Rust kernels for Linux ABI + desktop (December 2026): Kavrion/X Linux project layer (6 agents, `kavrion-kernel` skill) and prior-art research on Ferrix, Ferrite, Rux, Zinnia, Asterinas, Scarlet, justOS and others (`rust-kernel-prior-art` skill + scout agent), with per-kernel dossiers, cross-kernel matrix, Wayland requirements, license notes and refresh scripts. |
   ```

3. Keep relative internal links. Third-party projects referenced here keep
   their own licenses; only facts/links and summaries are included, no
   third-party code is copied.

## Licensing

Inside `xscriptor-ai/environments`: code/scripts are GPL-3.0-or-later and
documentation/content is CC-BY-SA-4.0, per the repository LICENSE/NOTICE
(`license: MIT` was removed from the staged SKILL.md frontmatter). When
copying any code from the referenced kernels, check their licenses:
MIT/BSD/Apache-2.0 are attribution-friendly; MPL-2.0 is file-level copyleft;
GPL-2.0-only, AGPL-3.0 and unclear/no-license projects require care (see
`_shared/matrix.md` and `_shared/sources.md`). Kavrion itself is dual
GPL-3.0-or-later / commercial `Kavrion - X - Xscriptor`.

## Scope note (honesty)

Dossiers for Ferrix, Ferrite, Rux, Zinnia, Asterinas, Scarlet, justOS and the
other Tier A/B projects are based on public READMEs, docs, issue/PR trackers
and some source-tree/file checks fetched on 2026-12-18; they are not a
line-by-line code audit. Claims that are self-reported by projects are
identified as such in the dossiers and `_shared/research-log.md`. Re-verify
stars/status/credits before quoting externally, and refresh with
`_shared/refresh-sources.sh` (GitHub API unauthenticated limit: 60 requests/h;
raw README fetches are not API-limited).
