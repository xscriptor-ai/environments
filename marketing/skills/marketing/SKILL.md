---
name: marketing
description: Marketing operating model — the lifecycle from metrics and product truth to market validation, offer, paid acquisition, landing pages and iteration; KPI tree, unit economics, evidence rules, routing and quality gates. Use as the entry point for marketing tasks and when coordinating specialist agents.
---

# Marketing operating model (December 2026)

A marketing decision is only as good as the evidence behind it and the economics
it must satisfy. This pack turns goals into artifacts that can be executed and
measured: metrics, product truth, research, offers, ads and pages.

## Pack map

| Area | Agent | Skill | Template |
|---|---|---|---|
| Orchestration | `marketing-director` | `marketing` | `templates/marketing-brief.md` |
| Metrics | `metrics-analyst` | `metrics-reading` | `templates/metrics-scorecard.md` |
| Product info | `product-information-manager` | `product-information` | `templates/product-truth-sheet.md` |
| Market research | `market-researcher` | `market-research` | `templates/research-plan.md` |
| Paid ads | `ads-manager` | `ads-management` | `templates/campaign-plan.md` |
| Infoproduct | `infoproduct-creator` | `infoproduct-creation` | `templates/infoproduct-blueprint.md` |
| Landing page | `landing-page-creator` | `landing-page-creation` | `templates/landing-page-brief.md` |
| Review | `marketing-reviewer` | `marketing` + `docs/qa-checklist.md` | `docs/qa-checklist.md` |

## The operating loop

```
Diagnose -> Position -> Validate -> Package -> Acquire -> Measure -> Iterate
```

| Stage | Question | Output | Gate to leave stage |
|---|---|---|---|
| Diagnose | Where is the bottleneck and what is the baseline? | KPI snapshot, tracking gaps | Definitions, windows and source of truth agreed |
| Position | What is the product, for whom, and why believe it? | Product truth sheet, messaging hierarchy | Claims labeled; proof inventory exists |
| Validate | Is there real demand and at what price? | Research plan and findings, validation test | Evidence threshold met or stop |
| Package | What exactly is sold and does the math work? | Offer, price, deliverables, guarantee terms | Contribution margin and CAC ceiling viable |
| Acquire | Which messages and channels bring the right traffic? | Campaign plan, landing page, tracking plan | Tracking verified; page QA passed |
| Measure | What happened and why? | Scorecard, diagnostics, test readouts | Decision made against pre-agreed thresholds |
| Iterate | What is the next highest-leverage change? | Experiment queue, updated brief | Learning recorded and shared |

## KPI tree

```
Business result
  |-- New customer revenue = qualified traffic x conversion rate x AOV x (1 - refund rate)
  |     |-- Traffic: organic, paid, owned audience, referrals, partnerships
  |     |-- Conversion: landing CVR, checkout/booking completion, sales close rate
  |     |-- AOV: price, mix, bundles, upsells, discounts
  |     `-- Refunds/cancellations: delivery fit, expectation quality, support
  |-- Existing customer revenue = active customers x repeat rate x AOV
  |     `-- Retention: churn, repeat purchase, NRR
  `-- Cost and efficiency
        |-- CAC = acquisition cost / new customers
        |-- Contribution margin = revenue - COGS - fees - fulfillment - refunds
        |-- Payback = CAC / monthly gross profit per customer
        `-- MER = total revenue / total marketing spend
```

Pick one primary metric for the current stage and 1-3 guardrails. Examples:

- Early validation: qualified conversations or pre-sales, not impressions.
- New landing page: conversion rate (or cost per qualified lead) with lead
  quality guardrail.
- Paid acquisition: contribution after ad spend or payback, with CPA/ROAS and
  refund rate as guardrails.
- Infoproduct launch: net revenue and completion/refund rate, with list health
  as guardrail.
- Retention stage: repeat rate or NRR, with CAC and margin as guardrails.

## Evidence hierarchy and labels

Order of trust: backend truth (payments/CRM/orders/server events) > consented
first-party analytics > platform-reported data > modeled data > estimates >
assumptions. Reconcile, do not blindly average.

Label every number:

- `measured` — observed in a system you can inspect.
- `reported` — platform claim not yet reconciled.
- `estimated` — calculated from a stated model or sample.
- `assumption` — no data; needs testing.
- `HYPOTHETICAL` — illustrative example, never presented as real.

## Unit economics in one screen

Use `docs/kpi-cheatsheet.md` for formulas and a worked example. The minimum
questions before scaling any channel:

1. What is contribution per order or per customer after COGS, fees, fulfillment
   and refunds?
2. What is the break-even CPA/ROAS (or payback target)?
3. What CAC still leaves the target profit?
4. What realistic conversion rate and AOV make that CAC achievable?
5. Does cash flow support the payback period?

If the answer to 5 is no, growth spend is a financing decision, not a marketing
optimization.

## Routing rules

- Ambiguous goal or multiple domains: `marketing-director`.
- "Why did the numbers move?": `metrics-analyst` before touching campaigns.
- Copy or ads without documented product truth: `product-information-manager`
  first.
- New niche/offer/price: `market-researcher` first.
- Infoproduct without demand evidence: validate before building.
- Page or ads launch without tracking QA: stop and fix measurement.
- Any pre-launch audit: `marketing-reviewer`.

## Cross-channel consistency

One promise, one ICP and one primary conversion event must be shared across ad,
landing page, checkout, email and sales. Write them once in the product truth
sheet and reference them; do not let each channel invent its own.

## Quality gates

See `references/quality-gates.md` for the full checklist and
`references/unit-economics.md` for formulas, worked examples and channel
economics. Both are indexed quick references.

## Hard rules

1. No invented data, benchmarks, testimonials, platform limits or citations.
2. No guarantees of revenue, results, rankings or income.
3. No spend before tracking and consent verification.
4. No dark patterns, fake urgency/scarcity or hidden pricing.
5. No personal data in URLs, UTMs or analytics properties.
6. Accessibility and performance are conversion requirements.
7. Verify platform specifics in the account or official help center; see
   `docs/sources.md`.
8. Deliverables are in English unless the user requests otherwise.
