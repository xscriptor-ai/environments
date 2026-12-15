# Marketing Pack — agents, skills, commands, docs and templates (December 2026)

A self-contained marketing environment for AI coding assistants. It connects
six practices into one evidence-based operating loop: reading metrics, product
information, market research, paid ads management, infoproduct creation and
landing pages. All deliverables are in English.

## Scope

- **Metrics reading** — definitions, KPI trees, funnel and cohort diagnostics,
  attribution caveats, dashboards and weekly scorecards.
- **Product information** — product truth sheets, positioning, messaging
  hierarchy, feature-benefit-proof maps, objections, catalog data and
  comparison matrices.
- **Market research** — research plans, market sizing, competitor and
  alternative teardowns, voice-of-customer interviews, surveys, pricing
  research and validation experiments.
- **Ads management** — campaign architecture, budgets and bidding, audiences,
  creative testing, tracking and consent QA, optimization cadence, diagnostics
  and reporting across Google, Meta, TikTok, LinkedIn and YouTube.
- **Infoproduct creation** — validation, outcome maps, curriculum, formats,
  MVP scoping, production QA, pricing, launch and operations for courses,
  ebooks, templates, toolkits, cohorts and memberships.
- **Landing pages** — briefs, message match, page architecture, conversion
  copy, accessible and fast builds, tracking, QA and experiments.

It is not a substitute for legal, tax or accounting advice. Compliance notes in
`docs/marketing-compliance.md` are operating guidance; verify jurisdiction-specific
requirements with a qualified professional.

## Contents

See [AGENTS.md](AGENTS.md) for the lookup order and invariants.

- `agents/` — 8 subagents with OpenCode frontmatter and the pack permission
  policy:
  - `marketing-director` — router and orchestrator for multi-step marketing
    plans, sequencing, unit economics and handoffs.
  - `metrics-analyst` — reads analytics, ad, email, checkout and CSV data;
    builds KPI trees, diagnoses funnels and writes scorecards.
  - `product-information-manager` — product truth, positioning, messaging,
    objections, catalog fields and comparisons.
  - `market-researcher` — market sizing, competitors, voice of customer,
    pricing research and validation experiments.
  - `ads-manager` — paid acquisition architecture, budgets, creative testing,
    tracking QA, optimization and reporting.
  - `infoproduct-creator` — validated outcomes, curriculum, formats, MVP,
    production, pricing, launch and operations.
  - `landing-page-creator` — brief to launch-ready page: copy, structure,
    accessible build, tracking, QA and experiments.
  - `marketing-reviewer` — pre-launch audit for claims, offer ethics, dark
    patterns, measurement rigor, accessibility, privacy and policy risk.
- `skills/` — 7 deep-reference skills with indexed `references/`:
  - `marketing` — operating loop, KPI tree, unit economics, evidence rules,
    routing table and quality gates.
  - `metrics-reading` — metric definitions, KPI trees and funnels, attribution
    and tracking, diagnostic playbooks, dashboards and reporting.
  - `product-information` — truth sheet, positioning and messaging, objections
    and proof, catalog and comparisons, pricing presentation.
  - `market-research` — research plans, market sizing, competitor analysis,
    customer research, pricing research, synthesis and validation.
  - `ads-management` — campaign architecture, bidding and budgets, creative and
    testing, tracking and attribution, optimization playbook, platform notes.
  - `infoproduct-creation` — offer and outcomes, curriculum and formats,
    production QA, pricing and launch, operations and legal.
  - `landing-page-creation` — page architecture, copywriting, design and build,
    tracking and experiments, QA checklist.
- `commands/` — 8 slash commands:
  - `/marketing-brief` — full operating brief for a goal or launch.
  - `/metrics-audit` — diagnose a metrics snapshot or CSV export.
  - `/product-profile` — build a product truth sheet and messaging hierarchy.
  - `/market-research` — turn a market question into a research plan and findings.
  - `/ads-plan` — build or audit a paid campaign plan.
  - `/infoproduct-blueprint` — blueprint a validated infoproduct.
  - `/landing-page` — brief, outline, copy and implementation plan for a page.
  - `/marketing-review` — audit any marketing deliverable before launch.
- `docs/` — condensed quick-reference docs:
  - `docs/marketing-operating-model-2026.md` — how the six practices connect.
  - `docs/kpi-cheatsheet.md` — formulas, KPI tree and worked (hypothetical) example.
  - `docs/marketing-compliance.md` — claims, disclosures, privacy, dark patterns.
  - `docs/qa-checklist.md` — launch checklist across campaigns, pages and products.
  - `docs/sources.md` — official entry points to verify current platform rules.
- `templates/` — copy-ready Markdown templates:
  - `marketing-brief.md`, `metrics-scorecard.md`, `product-truth-sheet.md`,
    `research-plan.md`, `campaign-plan.md`, `infoproduct-blueprint.md`,
    `landing-page-brief.md`.

## Operating loop

```
Diagnose  ->  Position  ->  Validate  ->  Package  ->  Acquire  ->  Measure  ->  Iterate
metrics       product       market        offer /     ads +       KPI tree     experiments
reading       information   research      infoproduct landing     scorecards   + reviews
```

Gates:

1. **Measurement baseline** exists before spending or testing.
2. **Product truth** is documented before writing copy or ads.
3. **Market and demand evidence** exists before building an infoproduct.
4. **Offer economics** are viable (contribution margin, CAC ceiling, payback).
5. **Tracking and consent** are verified before traffic.
6. **Page QA and compliance review** pass before launch.
7. **Post-launch cadence** is scheduled (daily health, weekly scorecard,
   monthly synthesis).

## Install

```bash
# Agents (flat copy, as OpenCode expects)
cp agents/*.md ~/.config/opencode/agents/
# Skills (one folder per skill)
cp -r skills/* ~/.config/opencode/skills/
# Commands
cp commands/*.md ~/.config/opencode/commands/
```

Restart OpenCode afterward. Agents ship with the repository's permission
policy: edits allowed, `bash` allowed except destructive commands, which ask for
confirmation.

## Recommended flow

1. `marketing-director` frames the goal, constraints and unit economics.
2. `metrics-analyst` establishes the baseline, definitions and tracking gaps.
3. `market-researcher` validates demand, alternatives and pricing assumptions.
4. `product-information-manager` writes the product truth and messaging.
5. `infoproduct-creator` turns the validated outcome into a scoped offer (when
   the product is an infoproduct).
6. `ads-manager` designs acquisition and `landing-page-creator` builds the
   destination; both share the same promise, proof and conversion event.
7. `marketing-reviewer` audits claims, tracking, accessibility and policy risk
   before launch.
8. `metrics-analyst` runs the weekly scorecard and feeds decisions back.

## Pack rules

1. Label every number as measured, reported, estimated or assumption.
2. Never invent testimonials, benchmarks, platform limits or results.
3. No outcome guarantees; substantiate every claim and disclose material terms.
4. No dark patterns: no fake urgency, hidden fees, pre-checked consent or
   obstructed cancellation.
5. No personal data in URLs, UTMs or analytics event properties.
6. Accessibility and page performance are part of conversion quality.
7. Verify platform-specific limits, UI labels and policies in the account or
   official help center before acting.
8. Everything is written in English unless the user asks otherwise.

## License

- Code and tooling: [GPL-3.0-or-later](../LICENSE)
- Documentation, agents, skills and templates: [CC-BY-SA 4.0](../LICENSE-CONTENT)
