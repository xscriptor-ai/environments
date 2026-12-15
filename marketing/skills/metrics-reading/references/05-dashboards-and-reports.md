# Dashboards, scorecards and reporting

## One-page weekly scorecard

Order matters: answer first, evidence second.

1. **Headline** — primary metric, actual vs target/baseline, trend arrow with
   period, and a one-sentence interpretation.
2. **Guardrails** — 1-3 metrics that must stay healthy (refund rate, lead
   quality, contribution, page performance).
3. **KPI tree drivers** — traffic, CVR, AOV/ARPU, spend, contribution, refunds,
   with comparison values.
4. **Channel/segment table** — spend, conversions, CPA/ROAS, contribution, share
   of total, period-over-period change.
5. **Experiments** — running tests with start date, current sample vs plan,
   status; readouts with decision.
6. **Anomalies and notes** — tracking issues, launches, outages, seasonality,
   definition changes.
7. **Actions** — decision, owner, due date, metric that proves success.

Every metric includes: definition (or link), value, comparison baseline, window,
currency. Label data quality issues inline.

## Chart and table hygiene

- Choose the right chart: trends over time (line), comparisons across categories
  (bar), composition (stacked bar sparingly), funnel (funnel table), retention
  (cohort heatmap), correlation (scatter with caution).
- Start bar axes at zero; show units; label dates; avoid dual axes unless
  absolutely necessary.
- Show raw counts alongside percentages for small segments.
- Do not mix definitions in one chart; separate platform-reported and backend
  metrics.
- Use consistent colors for the same metric across dashboards; do not rely on
  color alone for status.
- Annotate major events (launch, outage, price change, tracking change) directly
  on timelines.

## Reporting cadence

| Cadence | Scope | Output |
|---|---|---|
| Daily (10 min) | Tracking health, spend pacing, delivery anomalies, severe bugs | Health note or alert |
| Weekly | Scorecard, funnel/channel diagnostics, experiment status | One-page scorecard + decisions |
| Monthly | Contribution/MER, payback, cohort retention, channel mix, plan | Strategy memo + next tests |
| Quarterly | Offer/pricing/market review, channel bets, reset targets | Roadmap and budget plan |

Avoid daily optimization based on incomplete data unless a hard guardrail is
breached (broken tracking, runaway spend, checkout failure).

## Executive summary format

1. Result vs goal in one sentence.
2. Why: top two drivers with evidence and confidence.
3. What we are doing: decisions, tests, budget shifts.
4. What we need: approvals, data, dependencies.
5. Risks and unknowns.

Keep it under half a page; link to the detailed scorecard.

## Common reporting mistakes

- Presenting platform ROAS as profit without contribution or refunds.
- Summing attributed conversions across platforms.
- Mixing 7-day and 28-day windows in the same comparison.
- Reporting only positive tests and hiding failures.
- Changing definitions mid-period without noting it.
- No owner or decision attached to insights.
