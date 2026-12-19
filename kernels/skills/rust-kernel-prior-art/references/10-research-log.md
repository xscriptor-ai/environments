# 10 — Research log (2026-12-18)

What was searched, what was found, what was excluded. Keeps future refreshes
fast and auditable.

## Scope requested

Find Rust (or mostly Rust) kernels with a similar purpose to Kavrion (Linux
userspace ABI, run distro packages/apps, desktop) that have implemented
Wayland or equivalent desktop support; also clarify "Zinnia" (suggested by
the user as something seen online, unsure of relation to Kavrion). Produce
resources (skill + references + scripts + agents) to accelerate Kavrion.

## Tools and data sources

1. Local workspace review: `/home/x/Documents/AGENTS.md`,
   `kernel/.local/kernel-meta/{AGENTS,HANDOFF}.md`, `docs/README.md`,
   `docs/{build-y-pruebas,estructura,estado-y-roadmap}.md`,
   `kernel-meta/docs/{03,11,16,17,19,25}*.md`, repo trees of kernel/
   kernel-fs/kernel-net/kernel-core/kernel-gfx, agent/skill formats in
   `/home/x/.config/opencode/`.
2. Web: zinnia-os.org (home + rewrite blog), GitHub raw READMEs and API
   metadata for ~25 candidate repos, docs pages (Ferrix GUIDE/DESKTOP,
   Ferrite README/userland, Rux README/site links, Asterinas 0.19
   announcement + issues/PRs via API, Scarlet wayland-bridge/abi, justOS
   compat/test-wayland, StarryOS x11, SaeOS sway, FreeTNU KDE/Wayland,
   Moss, Kerla/FTL, Nyx, vibeOS, DragonOS, Kontsnor, OchraOS, Lynux,
   rukernel, FluOS/trames, etc.).
3. Discovery: DuckDuckGo HTML (worked for first two queries, then captcha),
   Bing web (noisy generic results; low value), GitHub search API
   (repositories + issues/PRs; most productive), HN Algolia API (story
   discovery: Zinnia, Asterinas, Kerla high points; JustOS small), Reddit
   JSON (returned nothing/blocked in this environment), curl/raw READMEs.

## Chronology of key findings

- Confirmed **Zinnia** is real: zinnia-os.org + github zinnia-os/zinnia
  (Rust `main`; BSD-3; 388 stars; started 2024; Weston/XFCE screenshots real
  ThinkPad E14 G7). Blog 2026-10-21 announces rewrite to C23 (`rewrite`
  branch); Rust branch preserved. Not affiliated with Kavrion.
- GitHub search exposed 2026 wave of Rust Linux-ABI kernels: lxe/ferrite,
  ferrix-os/ferrix, topkernel/Rux, justapps-it/justOS, DragonOS-Community/
  DragonOS (older, 1244 stars), KontsnorOS, OchraOS, FreeTNU, Lynux,
  rukernel, FluOS, IRON OS, Rabbit, qunix, Trames runtime, plus classical
  Asterinas/StarryOS/Moss/Kerla/Redox/vibeOS.
- Deep-checked which ones actually implement Wayland or equivalent:
  - Ferrix: own Wayland compositor hyprix reading hyprland.conf; Yoru
    desktop; X server yserver; ring-3 drivers + IOMMU; Steam/Proton/Chrome/
    rustc; real HW; MIT; 14 stars (AI fleet-built). Closest full Wayland
    example.
  - Ferrite: labwc/wlroots Wayland desktop, DRM/KMS/GEM + NVIDIA, Arch-style
    PKGBUILDs in ferrite-userland, differential ABI tests, hardware safety
    defaults; MIT; 162 stars.
  - Rux: Ubuntu 22.04 GNOME Shell Wayland desktop x86_64+riscv64; Ubuntu
    24.04 systemd 255 graphical; 349 syscalls, LTP/bench; MIT; 18 stars;
    AI-built with rigorous gates.
  - Asterinas 0.19: aster-drm (GEM dumb, KMS, /dev/dri), Xorg modesetting +
    Mesa; Wayland issue #4070 open 2026-10-24; dma-buf/PRIME PR #4518 open
    2026-12-17. MPL-2.0; 5218 stars.
  - Zinnia-Rust: Weston Wayland + XFCE X11; modular ELF-shared-lib drivers;
    DRM/evdev/fbcon; bootstrap via xbps-like packages; C rewrite insights.
  - Scarlet: native SWS desktop + userspace wayland-bridge for Linux Wayland
    clients; partial Linux ABI; Debian userland; containers/hypervisor; MIT;
    89 stars.
  - justOS: own desktop + Linux ABI translation + Debian userland (glibc,
    libwayland, GTK3, Firefox, Wine); test-wayland.sh with xdg-shell client;
    kernel linux/drm.rs; GPL-3.0; 59 stars.
  - SaeOS: Sway + foot software desktop on virtio-gpu; AGPL-3.0-only; 2 stars.
  - StarryOS: X11 only (Xorg fbdev+evdev); Apache-2.0; 65 stars.
  - DragonOS/KontsnorOS/FreeTNU/OchraOS: no Wayland yet; FreeTNU has detailed
    missing list; OchraOS plans own Wayland compositor.
  - Redox (Orbital), vibeOS (own compositor), Nyx (own Meridian desktop),
    IRON OS (own desktop), justOS (own desktop + client compat) — own
    display stacks, not Wayland; useful for object models/compositors.
- Excluded as non-Rust/no-desktop: FuriLabs FuriOS (mobile Linux/wlroots
  effort, not Rust kernel), Managarm/Tilck (C++/C), Linux + Rust userspace
  projects (AetherOS, KalangoOS, Thir, Nilix, etc. from search noise),
  WSL/container tools, AI-generated unrelated "kernel" repos.
- Checked licenses via GitHub API + LICENSE files; noted unclear (Kerla/FTL),
  no-license (Lynux), GPL-2.0-only (DragonOS, OchraOS kernel, rukernel,
  Rabbit), AGPL-3.0-only (SaeOS), GPL-3.0 (justOS, KontsnorOS, IRON,
  Trames), MIT (Ferrix, Ferrite, Rux, Moss, Scarlet, vibeOS, Nyx, etc.),
  BSD-3 (Zinnia), BSD-2 (FreeTNU), Apache-2.0 (StarryOS, qunix, FluOS).
- Checked Asterinas source-level status for Wayland (issues/PRs) to avoid
  overstating; confirmed open.

## Open questions for future refresh

- Does OchraOS reach a Wayland compositor stage? (watch roadmap/stage 6)
- Does Asterinas merge dma-buf/PRIME (#4518) and progress #4070 Wayland?
- Ferrix/Ferrite/Rux trajectory: releases, real-HW validation, license/notice
  changes, whether claims hold under third-party tests.
- Any new 2026-2027 Rust kernel crossing the Wayland threshold (search again
  with queries in `00-sources.md`; sort by updated/created).
- Kavrion-specific: re-read HANDOFF to update `09-kavrion-adoption.md` when
  items land (ISO, full profile, xpm/xpkg, hardware, SMP).

## Structural / design-pattern pass (2026-12-18)

Fetched recursive repository trees for 14 kernels plus design docs (Ferrix
LAYOUT/ARCHITECTURE/AGENTS/CONVENTIONS, Ferrite ARCHITECTURE, Rux structure/
design/unsafe pages, Asterinas framekernel book, Scarlet kernel map/user-mode,
justOS architettura/compat, Moss libkernel README, OchraOS decisions, SaeOS
display API). Produced `_shared/kernel-structures.md` and
`_shared/design-patterns.md`: crate/workspace layouts, domain boundaries,
driver models (in-kernel, userspace+IOMMU, loadable modules, typed device
model), typed ABI/invariant patterns (Rux lock keys/timers/CpuLocal, typed
uaccess), VFS/memory patterns (VMO unification, lockless path walk, per-inode
page cache), boot/slot patterns (PVH trampoline, A/B SHA-256 slots, boot pack),
verification/agent-governance practices, and anti-patterns (Zinnia Rust
pitfalls, LinuxKPI/NVIDIA scope, license/claim hygiene).
