# Shared cross-kernel material

Snapshot: 2026-12-18.

| File | Purpose |
|---|---|
| [`matrix.md`](matrix.md) | Tiers, comparison table, selection guidance by task, what no one has solved yet |
| [`wayland-kernel-requirements.md`](wayland-kernel-requirements.md) | Layer-by-layer checklist for running Wayland/X11 on a non-Linux kernel, with Kavrion status hints |
| [`kavrion-adoption.md`](kavrion-adoption.md) | Ranked ideas from prior art mapped to Kavrion's current gaps and repos |
| [`kernel-structures.md`](kernel-structures.md) | Per-kernel source trees, crate/workspace maps, module boundaries and where pure/testable logic lives |
| [`design-patterns.md`](design-patterns.md) | Cross-kernel catalog of kernel programming/design patterns: TCB/unsafe gates, handles/capabilities, crate layering, typed ABI/invariants, drivers, async/sched, VFS, boot, build/tooling, verification, agent governance, anti-patterns |
| [`sources.md`](sources.md) | Primary URLs, discovery queries, licenses/caveats, refresh method |
| [`research-log.md`](research-log.md) | What was searched, key findings, exclusions, open questions |
| [`prior-art.tsv`](prior-art.tsv) | Machine-readable comparison table (29 rows) |
| [`refresh-sources.sh`](refresh-sources.sh) | Refresh metadata + README cache and print TSV |

Per-kernel dossiers are in the sibling folders (`ferrix`, `ferrite`, `rux`,
`zinnia`, `asterinas`, `scarlet`, `justos`, `starryos`, `saeos`, `dragonos`,
`kontsnoros`, `ochraos`, `freetnu`, `moss`, `kerla-ftl`, `redox`, `vibeos`,
`nyx`, `otros`). Kavrion's own project dossier is [`../kavrion/README.md`](../kavrion/README.md).

These files mirror the deeper reference set inside the installed skill
(`skills/rust-kernel-prior-art/references/`) so the environment folder is
self-contained even if only dossiers are browsed.
