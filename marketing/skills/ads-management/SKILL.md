---
name: ads-management
description: Paid advertising management — objectives and unit economics, campaign architecture, budgets and bidding, audiences, creative testing, tracking/consent QA, optimization cadence, diagnostics and reporting for Google, Meta, TikTok, LinkedIn and YouTube. Use to plan, launch, audit or optimize paid campaigns.
---

# Ads management

Platform features, limits and policies change often. This skill teaches durable
mechanics; always verify current numbers, labels and policies in the ad account
or official help center before acting.

## Pre-flight

Do not launch without all of these:

1. **Conversion event** defined and verified end to end (pixel/tag/server-side,
   deduplication, value and currency).
2. **Economics**: contribution per conversion, max CPA or target ROAS/payback,
   budget and time horizon. Show formulas; see `docs/kpi-cheatsheet.md`.
3. **Offer and message**: product truth, positioning and proof exist; the landing
   page matches the ad promise and passes QA.
4. **Tracking and privacy**: UTM taxonomy, consent handling, no PII in URLs,
   platform terms respected.
5. **Decision rules**: what result triggers scale, iterate, pause or fix.

If tracking is broken or economics cannot work at realistic conversion rates,
do not spend. Fix the foundation first.

## Account architecture

```
Account
  |-- Campaign (objective, budget strategy, optimization goal)
  |     |-- Ad set / ad group (audience, placement, schedule, bid)
  |     |     `-- Ad(s) (creative + copy + landing URL)
  |     `-- ...
  `-- Naming: platform_objective_geo_audience_offer_yyyymm
```

Rules:

- Consolidate unless there is a real reason to split (budget, geography,
  objective, reporting, compliance).
- Too many tiny ad sets/budgets starve delivery and learning.
- Keep enough conversion volume per optimization unit to exit learning;
  verify current platform requirements in help center.
- Use consistent naming for analysis: `source_medium_campaign_content` UTMs and
  campaign/adset/ad names.
- Separate prospecting and retargeting; exclude existing customers when the
  objective is acquisition unless business rules say otherwise.

Guide: `references/01-campaign-architecture.md`.

## Budgets and bidding

- Choose the optimization goal closest to the business outcome you can measure
  with enough volume (purchase, qualified lead, trial start, booking).
- Bid strategies are a trade-off between control and automation; pick one,
  give it enough budget and conversion volume, and avoid resetting strategy
  during learning.
- Lifetime budgets require a flight date; daily budgets suit steady programs.
- Scale in controlled steps and judge on marginal contribution/payback, not a
  single good day.
- Budget constraints can force platforms to spend on cheaper, lower-value
  inventory; watch quality metrics, not just CPA.

Guide: `references/02-bidding-budgets.md`.

## Audiences

- First-party data (consented customer lists, site visitors) is the most durable
  audience base; respect platform upload rules and consent.
- Broad/automated targeting can outperform heavy manual segmentation when the
  conversion event and creative are strong.
- Lookalike/similar audiences require sufficient seed quality and size; refresh
  seeds.
- Interest and demographic targeting vary by market and privacy rules.
- Exclusions: existing customers, converters, irrelevant regions, employees.
- Never use sensitive categories or discriminatory targeting in restricted
  verticals (housing, employment, credit, etc.).

## Creative system

Think in **angles x hooks x formats**:

- Angle: the core reason to care (time saved, cost avoided, status, simplicity).
- Hook: the first line/frame that earns attention.
- Format: static, video, carousel, UGC-style, demo, testimonial, comparison,
  search asset group.
- Message match: ad promise equals landing hero and offer.
- Test one variable at a time when feasible; define primary metric (CPA/ROAS or
  qualified CVR), guardrails and planned sample/time.
- Refresh when fatigue signals appear (frequency, rising CPA, falling CTR at
  stable targeting); replace with new angles, not just minor edits.
- Substantiate claims in ads and landing pages; keep them consistent.

Guide: `references/03-creative-and-testing.md`.

## Tracking and attribution

- Use a documented tracking plan: events, values, currency, dedupe IDs, consent.
- Browser pixel/tag + server-side events where appropriate; verify both and
  deduplicate.
- UTM rules: lowercase, hyphenated, no PII; map to analytics channel groups.
- Reconcile platform conversions with backend orders/leads; explain gaps rather
  than ignoring them.
- Use platform attribution for in-platform optimization, blended MER and
  contribution for budget allocation, and incrementality tests for causal
  claims.

Guide: `references/04-tracking-and-attribution.md`.

## Optimization cadence

| Cadence | Tasks |
|---|---|
| Daily (10 min) | Spend pacing, delivery anomalies, tracking health, policy flags, severe issues |
| Weekly | Funnel diagnostics, creative/audience readouts, budget shifts, test decisions, page fixes |
| Monthly | Contribution/MER, payback, channel mix, creative strategy, next tests |

Do not over-edit during learning or react to daily noise. Use a change log so
changes can be attributed. Optimization details and diagnostics:
`references/05-optimization-playbook.md`.

## Funnel diagnostic order

Impressions -> CTR -> CPC -> landing page CVR -> CPA/CAC -> ROAS/contribution ->
refund/retention. Fix the first broken step with evidence.

## Reporting

Report spend, conversions, CPA/CAC, ROAS, contribution or MER, test status,
decisions and next steps. State attribution windows, currencies and source of
truth. Distinguish platform-reported from backend-reconciled figures.

## Platform notes

High-level differences and verification checklist:
`references/06-platform-notes.md`. Do not hard-code UI labels, limits, audience
minimums, learning-phase numbers or policy details; verify in the account and
official help center.

## Hard rules

1. No guarantees of results; no promising ROAS, CPA, reach or revenue.
2. No policy evasion: cloaking, misleading claims, fake urgency/scarcity,
   prohibited content, restricted targeting.
3. No personal data in URLs/UTMs; respect consent and platform terms.
4. No scaling on a single strong day or platform-reported conversion without
   reconciliation.
5. No launching claim-heavy or regulated campaigns without review.
6. Keep a change log and document test hypotheses and decision rules.

## Reference index

- `references/01-campaign-architecture.md` — hierarchy, naming, structure.
- `references/02-bidding-budgets.md` — bid strategies, pacing, scaling/cutting.
- `references/03-creative-and-testing.md` — angles, hooks, formats, test design.
- `references/04-tracking-and-attribution.md` — events, UTMs, consent,
  incrementality.
- `references/05-optimization-playbook.md` — cadence, diagnostics, reporting.
- `references/06-platform-notes.md` — Google, Meta, TikTok, LinkedIn, YouTube
  orientation and verify checklist.
