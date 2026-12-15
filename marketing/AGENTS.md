# AGENTS.md — How to use the Marketing pack

This directory is a working marketing environment for AI coding assistants. It
covers six connected practices: reading metrics, product information, market
research, paid ads, infoproduct creation and landing pages. Every run produces
an English deliverable unless the user explicitly asks for another language.

## Lookup order

1. **Start with the router** — read `skills/marketing/SKILL.md` for the
   operating loop, KPI tree, unit economics and routing.
2. **Load the specialist skill** before producing specialist work:
   `metrics-reading`, `product-information`, `market-research`,
   `ads-management`, `infoproduct-creation`, `landing-page-creation`.
3. **Open the matching reference** listed at the end of the skill for formulas,
   templates, checklists and playbooks. Read only what the task needs.
4. **Copy a template** from `templates/` for briefs, scorecards, plans and
   blueprints so output structure stays stable across sessions.
5. **Use `docs/`** for quick formulas, compliance and the launch checklist.
6. **Route or audit with an agent** in `agents/`. Use `marketing-reviewer`
   before any launch.

## Invariants you must never break

- **Evidence over assertion.** Label every figure as `measured`, `reported`,
  `estimated` or `assumption`. Never invent benchmarks, testimonials, results
  or citations.
- **Show the math.** State formula, inputs, currency, time window and
  comparison baseline for every derived metric.
- **One primary metric per stage** with explicit guardrail metrics. Do not
  optimize a proxy without checking the business outcome.
- **Tracking before spend.** No paid campaign, funnel or page launches without
  a verified conversion event and consent handling.
- **Claims need proof.** Every product promise, statistic, comparison or
  testimonial must be substantiated, dated and permitted for use. No medical,
  financial or earnings guarantees.
- **No dark patterns.** No fake urgency, fake scarcity, hidden fees,
  pre-checked consent, obstructed cancellation or confirmshaming.
- **Privacy by default.** No personal data in URLs, UTMs or event properties;
  respect consent, platform terms and local law.
- **Positioning before copy.** Product truth and market evidence come before
  ads and landing pages.
- **English by default.** All agents, skills, commands and deliverables are in
  English unless the task specifies otherwise.

## Evidence hierarchy

Use the strongest available source and reconcile differences, do not average
them by default:

1. Backend truth (payments, CRM, orders, warehouse, server-side events).
2. First-party analytics with accepted consent.
3. Platform-reported conversions and spend.
4. Modeled or extrapolated figures.
5. Expert estimates and assumptions.

Record known gaps (consent loss, ITP/ETP, view-through, duplicates, currency
conversion, timezone) next to the number they affect.

## Quick decision tree

| Question | Go to |
|---|---|
| Which metric should lead the plan? | `skills/metrics-reading` + `docs/kpi-cheatsheet.md` |
| Is this campaign profitable? | `docs/kpi-cheatsheet.md` + `skills/metrics-reading/references/01-metric-definitions.md` |
| What is the product and how do we describe it? | `skills/product-information` + `templates/product-truth-sheet.md` |
| Is this market worth entering? What price? | `skills/market-research` + `templates/research-plan.md` |
| How do we structure and optimize paid ads? | `skills/ads-management` + `templates/campaign-plan.md` |
| How do we build and launch an infoproduct? | `skills/infoproduct-creation` + `templates/infoproduct-blueprint.md` |
| How do we write and build the page? | `skills/landing-page-creation` + `templates/landing-page-brief.md` |
| Is this ready to publish? | `docs/qa-checklist.md` + `agents/marketing-reviewer.md` |
| What changed on a platform? | `docs/sources.md` then verify in the account/help center |

## Minimum verification before saying "done"

1. Sources, dates and time windows are stated for every metric.
2. Calculations were recomputed and tie to a defined denominator.
3. Assumptions are separated from observed facts.
4. Claims are linked to proof or flagged as unverified.
5. Tracking, consent and UTM definitions are documented.
6. Page work passes `docs/qa-checklist.md` (links, forms, mobile, accessibility,
   performance, tracking, legal disclosures).
7. The deliverable has a clear next action, owner and success metric.

## Anti-hallucination

- Do not invent platform limits, UI labels, prices, ad policies or algorithm
  behavior. Say "verify in the account or current help center" and use
  `docs/sources.md`.
- Do not present hypothetical examples as real data. Mark them `HYPOTHETICAL`.
- Do not fabricate customer quotes, logos, ratings, case studies or results.
- Do not guarantee revenue, ROAS, rankings, weight loss, income or any outcome.
- Do not claim a test is significant without the sample, duration and method.
- If required data is missing, state the gap and either ask a decision-changing
  question or proceed with clearly labeled assumptions.
