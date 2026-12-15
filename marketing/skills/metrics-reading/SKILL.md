---
name: metrics-reading
description: Read and diagnose marketing metrics — definitions, KPI trees, funnel decomposition, cohorts, attribution caveats, data-quality checks, scorecards and weekly reporting across analytics, ad platforms, backend revenue and CSV exports. Use when interpreting performance or defining measurement.
---

# Reading marketing metrics

Metrics exist to support a decision. Before calculating anything, define the
decision, the metric, the denominator, the window and the comparison baseline.

## Principles

1. **Decision first.** "Is this campaign profitable?" needs contribution after
   refunds; "is the landing page working?" needs a qualified conversion rate.
2. **One source of truth per metric.** Backend/payments for revenue and orders;
   ad platforms for spend; analytics for on-site behavior; CRM for pipeline.
3. **Show the formula.** `numerator / denominator` plus window and currency.
4. **Compare like with like.** Same definition, currency, timezone, window
   length, seasonality context and business mix. Use previous period, same
   period last year, plan or forecast explicitly.
5. **Segment before concluding.** Aggregate changes hide opposite movements.
6. **Separate measurement problems from performance problems.** Check tracking
   gaps and data quality first.
7. **No false precision.** Round to decision-relevant digits and report sample
   size, run time and uncertainty.
8. **Label every number** as measured, reported, estimated, assumption or
   `HYPOTHETICAL`.

## Core metric set

| Metric | Formula | Watch out for |
|---|---|---|
| Sessions / users | raw counts | Bot/internal traffic, consent loss |
| Leads | count of defined lead action | Lead definition changes |
| MQL/SQL | qualified leads by agreed rule | Sales-marketing definition drift |
| Conversion rate | conversions / denominator | Denominator changes (sessions vs clicks) |
| CTR | clicks / impressions | Platform viewability and click definitions |
| CPC / CPM | spend / clicks; spend / impressions x 1000 | Currency, placements, volume mix |
| CPA / CAC | spend / conversions; cost / new customers | Media-only vs fully loaded cost |
| AOV | revenue / orders | Discounts, bundles, tax, shipping |
| Revenue | sum of net revenue | Refunds, currency, timezone |
| Contribution margin | revenue - COGS - fees - fulfillment - refunds | What is included |
| ROAS | attributed revenue / ad spend | Attribution window, modeled data |
| MER | total revenue / total marketing spend | Blended, includes all channels |
| Break-even ROAS | 1 / contribution margin ratio | Uses margin, not markup |
| LTV | ARPU x gross margin / churn (simple) | Constant-churn assumption |
| Payback | CAC / monthly gross profit per customer | Cash timing |
| Churn / NRR | churned / starting; (start + expansion - contraction - churn) / start | Cohort and period definitions |
| Refund rate | refunded revenue / gross revenue | Lag between sale and refund |

Full definitions with examples: `references/01-metric-definitions.md`.

## KPI tree

Build the tree before picking a dashboard:

```
Business goal (profit / cash / growth)
  |-- Revenue = qualified traffic x conversion rate x AOV x repeat factor
  |     |-- Traffic components (channel, campaign, organic, owned)
  |     |-- Conversion components (landing CVR, checkout, sales close)
  |     |-- AOV components (price, mix, bundles, upsell, discount)
  |     `-- Repeat components (retention, reorder, subscription)
  `-- Cost components
        |-- Ad spend, tools, agency, creative production
        |-- COGS, fees, fulfillment, refunds, support
```

For ecommerce, SaaS, lead generation and infoproducts, the same tree changes
weights: infoproducts add refund/completion; SaaS adds MRR/NRR/churn; lead gen
adds lead quality and sales close rate. Details and decomposition formulas:
`references/02-kpi-tree-and-funnels.md`.

## Diagnostic order

1. **Data quality** — missing events, tracking outage, duplicate orders, bot
   traffic, consent changes, currency/timezone errors, refund timing.
2. **Tracking/attribution** — tags firing, conversion definitions, UTM changes,
   platform discrepancies, iOS/privacy effects.
3. **Traffic mix** — paid vs organic vs email, campaign, audience, geography.
4. **Funnel step** — impression -> click -> landing -> lead/cart -> checkout ->
   purchase. Find the first broken step.
5. **Segments** — device, new vs returning, campaign, product/variant, cohort.
6. **Cohorts and retention** — repeat behavior, churn, payback.
7. **Margin and cash** — contribution after refunds, CAC payback, MER.

Detailed playbook: `references/04-diagnostics-playbook.md`.

## Funnel math

For a funnel with steps `s0 -> s1 -> ... -> sn`:

- Step conversion `c_i = s_i / s_(i-1)`.
- Overall conversion `C = s_n / s_0 = product(c_i)`.
- A 20% relative improvement at any step multiplies overall CVR by 1.20.
- Biggest absolute lift usually comes from the step with the lowest conversion
  and high traffic, not necessarily the lowest funnel position.

Revenue decomposition (bridge):

`R1 - R0 = (T1 - T0) x C0 x A0 + T1 x (C1 - C0) x A0 + T1 x C1 x (A1 - A0)`

Where `T` = traffic, `C` = conversion rate, `A` = AOV. The three terms isolate
volume, conversion and value effects. Show the exact formula used.

## Attribution reality

- Platform-reported conversions can double count across channels and include
  modeled/view-through conversions.
- Last-click gives credit to the last touch and understates assist channels;
  first-click does the reverse; data-driven or multi-touch models are still
  models.
- Consent restrictions and browser privacy reduce observability; server-side
  events and first-party data help but do not make attribution exact.
- Use platform metrics for within-channel optimization and MER/backend
  contribution for budget decisions. Use incrementality tests (holdout, geo,
  pre/post) for causal claims.
- Never sum conversions across platforms and call them unique customers without
  deduplication.

Tracking details and UTM taxonomy: `references/03-attribution-and-tracking.md`.

## Weekly scorecard

Produce one page:

1. Primary metric vs target/baseline with trend and window.
2. Guardrail metrics and any breached thresholds.
3. KPI tree drivers: traffic, CVR, AOV, refunds, spend, contribution.
4. Segment and channel table with meaningful deltas.
5. Experiment status: running, read out, decisions.
6. What changed, why, confidence and next actions with owners.

Templates and chart hygiene: `references/05-dashboards-and-reports.md` and
`templates/metrics-scorecard.md`.

## Statistical caution

- Do not declare winners on partial-day or tiny samples; predefine sample size
  and run time.
- Planning approximation for two equal variants at 80% power and 5% two-sided
  alpha: `n per variant ~= 16 x p(1-p) / MDE^2`, where `p` is baseline rate and
  `MDE` is absolute lift in percentage points (e.g. 0.02 for 2 points). Verify
  with a proper calculator before committing budget.
- Distinguish practical significance (worth the change) from statistical
  significance. Report confidence intervals when possible.
- Watch novelty effects and seasonality; compare full weeks when possible.

## Reporting rules

- Lead with the answer and the decision; put tables after.
- Include formulas or source notes next to derived metrics.
- State windows and timezones; do not compare 7 days to 30 days as if equal.
- Explain anomalies; do not hide them.
- End with actions, owners, dates and the metric that will prove success.

## Reference index

- `references/01-metric-definitions.md` — full formulas, worked examples and
  interpretation by business model.
- `references/02-kpi-tree-and-funnels.md` — KPI tree construction, funnel math,
  mix vs rate decomposition and model-specific trees.
- `references/03-attribution-and-tracking.md` — event schema, UTM taxonomy,
  pixels/server-side, consent, attribution models and incrementality.
- `references/04-diagnostics-playbook.md` — symptom -> checks -> causes -> fixes
  for common metric movements.
- `references/05-dashboards-and-reports.md` — scorecard design, cadence and
  executive reporting.
