# 00 — Sources, methods and refresh

Snapshot date: **2026-12-18**. Everything below was fetched/verified on that
date via web fetch and GitHub API (curl) from this machine. Stars/status
change fast; re-verify before quoting numbers.

## Primary sources (verified)

| Project | URLs |
|---|---|
| Ferrix | https://github.com/ferrix-os/ferrix · https://ferrix-os.org · docs: `README.md`, `docs/GUIDE.md`, `docs/DESKTOP.md`, `docs/GPU.md`, `docs/STEAM.md` · org repos: `ferrousli`, `zinc`, `apps`, `yserver` |
| Ferrite | https://github.com/lxe/ferrite · https://github.com/lxe/ferrite-userland · docs `ARCHITECTURE.md`, `ROADMAP.md`, `TESTING.md`, `BENCHMARKS.md`, `research/` |
| Rux | https://github.com/topkernel/Rux · https://topkernel.github.io/Rux/en/ (architecture/design, security/unsafe, testing/ltp, progress/roadmap) |
| Zinnia | https://zinnia-os.org · https://github.com/zinnia-os/zinnia (Rust `main`; C23 `rewrite` branch) · https://github.com/zinnia-os/bootstrap · blog 2026-10-21 `/blog/20261021-rewriting/` · HN story 2026-06-14 (53 pts) · OSNews story |
| Asterinas | https://github.com/asterinas/asterinas · https://asterinas.github.io/book/ · 0.19.0 announcement 2026-10-13 `/2026/10/13/announcing-asterinas-0.19.0.html` · issues #2938 (GPU/DRM), #3126 (DRM), #4070 (Wayland support), PR #4518 (dma-buf/DRM PRIME) · OSDK docs |
| Scarlet | https://github.com/petitstrawberry/Scarlet · http://scarlet-os.org · `docs/graphics/wayland-bridge.md`, `docs/abi/README.md`, `docs/kernel/README.md`, `docs/architecture/distro-model.md` |
| justOS | https://github.com/justapps-it/justOS · https://justos.dev · `docs/architettura.md`, `docs/compat.md`, `scripts/test-wayland.sh`, `scripts/linux/wl-test.c`, `system/kernel/src/linux/drm.rs` |
| StarryOS | https://github.com/Starry-OS/StarryOS · https://github.com/arceos-org/starry-next · `docs/x11.md` · org repos `starry-process`, `starry-signal`, `starry-vm`, etc. |
| SaeOS | https://github.com/sae-os/saeos · https://saeos.dev · `docs/sway.md`, `docs/README.md` |
| DragonOS | https://github.com/DragonOS-Community/DragonOS · https://dragonos.org · https://docs.dragonos.org.cn |
| KontsnorOS | https://github.com/Kontsnor/KontsnorOS · https://www.kontsnor.com |
| OchraOS | https://github.com/Kocurowy96/OchraOS · docs `architecture.md`, `roadmap.md`, `security.md`, `decisions.md` |
| FreeTNU | https://github.com/tnuproject/freetnu · `docs/desktop-kde-wayland.md`, `docs/x11.md`, `docs/testing.md` |
| Moss | https://github.com/hexagonal-sun/moss-kernel (AArch64, MIT) |
| Kerla / FTL | https://github.com/nuta/kerla (unmaintained, 3.5k stars) · https://github.com/nuta/ftl (cloud OS, active) |
| Redox | https://github.com/redox-os/redox (build system; upstream GitLab gitlab.redox-os.org/redox-os) · https://www.redox-os.org |
| vibeOS | https://github.com/DimitriFourny/vibeOS (arm64, MIT, zero deps, LLM-authored) |
| Nyx | https://github.com/Asmodeus14/Nyx (Apache-2.0, real Intel laptop, own GPU/Wi-Fi, own desktop) |
| Others | Lynux `Lyncredible/lynux`; rukernel `tamnd/rukernel`; FluOS `RodolfoBonis/FluOS`; IRON OS `macorredor270/iron-os`; Rabbit `NicolasBecasAzagra/Rabbit`; qunix `quinnjr/qunix`; Trames `project-trames/trames-runtime`; CottonOS `aryansrao/CottonOS`; Rust-for-Linux; Asterinas NixOS; ferrite-userland |

## Discovery queries used (GitHub API search, HN Algolia, Bing)

GitHub repository search (sort stars, per_page up to 30):

```text
q=rust kernel linux abi compatible
q=linux userspace rust kernel in:description
q=wayland kernel language:Rust
q=kernel rust wayland desktop in:description,readme
q=wayland in:readme linux abi kernel language:Rust
q=linux abi compatible wayland in:description
q=rust kernel desktop in:description stars:>10
q=rust os kernel linux apps in:description stars:>10
q=kernel rust linux abi stars:>20
q=starry in:name language:Rust
q=lzc? (skip); q=furios in:name (FuriLabs is not a Rust kernel)
```

GitHub issue/PR search: `repo:asterinas/asterinas wayland`. HN Algolia:
`query=zinnia kernel`, `query=rust linux abi kernel`, `query=asterinas`,
`query=justOS rust`, `query=rust kernel wayland`. Bing web queries for
"Wayland Rust kernel Linux ABI" (noisy; GitHub API + READMEs were more
productive). DuckDuckGo HTML hit captcha after first queries — avoid.

Useful raw README pattern:
`curl -sL https://raw.githubusercontent.com/<owner>/<repo>/HEAD/README.md`
(use explicit branch when `HEAD` fails, e.g. Scarlet `dev`, Moss `master`).

## Caveats / verification notes

- Stars measured 2026-12-18: Asterinas 5218, Kerla 3473, Moss 1973,
  DragonOS 1244, vibeOS 1062, FTL 328, Ferrite 162, Scarlet 89, justOS 59,
  Zinnia 388, Rux 18, Ferrix 14, Nyx 12, Kontsnor 0, OchraOS 2, FreeTNU 0,
  SaeOS 2, StarryOS 65, Lynux 0, rukernel 3. Projects launched late 2026 with
  low stars can still be highly relevant (Ferrix, Ferrite, Rux, Scarlet).
- Several 2026 projects are explicitly AI-agent-built (Ferrix, Rux, vibeOS,
  KontsnorOS, justOS partly, Nyx?) — treat README claims as self-reported;
  check tests/logs/releases. Rux/Ferrix publish boot/test evidence; Ferrite
  publishes differential test scripts and hardware safeguards.
- Zinnia repository default view shows `rewrite` (C23) branch content in
  GitHub UI; the Rust code is on `main` (tree still contains Rust kernel,
  drivers as modular crates, `kernel/src/syscall/*`, DRM/evdev/fbcon).
- License checks (GitHub API `license.spdx_id` + LICENSE files):
  MIT: Ferrix, Ferrite, Rux, Moss, Scarlet, vibeOS, Nyx;
  BSD-3-Clause: Zinnia; BSD-2-Clause: FreeTNU; Apache-2.0: StarryOS, qunix,
  FluOS, Trames? (API said GPL-3.0 for trames); MPL-2.0: Asterinas;
  GPL-3.0: justOS, KontsnorOS, IRON OS, Trames;
  GPL-2.0(-only): DragonOS (GPL-2.0), OchraOS kernel (GPL-2.0-only, mixed
  SPDX), rukernel (GPL-2.0), Rabbit; AGPL-3.0(-only): SaeOS;
  NOASSERTION/unclear: Kerla, FTL, OchraOS repo metadata; no license:
  Lynux (do not copy), alireza-da/rustos empty README.
- FuriLabs ("FuriOS") is a mobile Linux distro effort with wlroots forks, not
  a Rust kernel; excluded.

## Refresh script

`scripts/refresh-sources.sh [outdir]` curls each tracked repo's metadata and
README into `outdir` (default `/tmp/opencode/rust-kernel-prior-art-cache`),
prints a compact TSV summary, and never modifies the skill. GitHub
unauthenticated API limit is 60 requests/hour; the script uses one request
per repo for metadata plus one raw README fetch (raw is not API-limited).

## Structural / design-pattern sources (fetched 2026-12-18)

Trees via GitHub API `git/trees/<branch>?recursive=1`: ferrix-os/ferrix@main,
lxe/ferrite@master, topkernel/Rux@main, zinnia-os/zinnia@main,
asterinas/asterinas@main, petitstrawberry/Scarlet@dev, justapps-it/justOS@main,
hexagonal-sun/moss-kernel@master, Starry-OS/StarryOS@main, sae-os/saeos@main,
tnuproject/freetnu@main, Kocurowy96/OchraOS@main,
DragonOS-Community/DragonOS@master, DimitriFourny/vibeOS@main.
Design docs read: Ferrix `docs/LAYOUT.md`, `docs/ARCHITECTURE.md`,
`AGENTS.md`, `docs/CONVENTIONS.md`; Ferrite `docs/ARCHITECTURE.md`;
Rux docs pages `architecture/structure.html`, `architecture/design.html`
(including the 38-entry divergence register), `security/unsafe.html`
(layered unsafe ledger), `architecture/kernel-layers.md`; Asterinas book
"the-framekernel-architecture"; Scarlet `docs/kernel/README.md`,
`docs/architecture/user-mode-kernel.md`, `docs/graphics/wayland-bridge.md`;
justOS `docs/architettura.md`, `docs/compat.md`; Moss `libkernel/README.md`;
OchraOS `docs/decisions.md`, `docs/architecture.md`; SaeOS
`docs/display-api.md`; FreeTNU `docs/desktop-kde-wayland.md`. Combined into
`_shared/kernel-structures.md` and `_shared/design-patterns.md` (skill
references 11 and 12).
