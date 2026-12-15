# KPI and unit-economics cheatsheet

All numbered examples are `HYPOTHETICAL`.

## Core formulas

| Metric | Formula |
|---|---|
| CTR | clicks / impressions |
| CPC | spend / clicks |
| CPM | spend / impressions x 1000 |
| CVR | conversions / denominator (state sessions, clicks or users) |
| CPA | spend / conversions |
| CAC | acquisition cost / new customers (state media-only or fully loaded) |
| AOV | revenue / orders |
| Gross margin | (revenue - COGS) / revenue |
| Contribution per order | revenue - COGS - payment fees - fulfillment - refunds |
| Contribution margin ratio | contribution per order / revenue |
| Break-even ROAS | 1 / contribution margin ratio (attributed revenue basis) |
| Break-even CPA | contribution per conversion (media-only) |
| Target CPA | contribution per conversion - target profit per conversion |
| ROAS | attributed revenue / ad spend |
| MER | total revenue / total marketing spend |
| LTV (simple) | ARPU x gross margin / churn (periods must match) |
| Payback (months) | CAC / monthly gross profit per customer |
| Churn | churned customers / starting customers |
| NRR | (start MRR + expansion - contraction - churn) / start MRR |
| Refund rate | refunded revenue / gross revenue |
| Repeat rate | repeat buyers / buyers in defined cohort window |

## KPI tree

```
Profit / cash
  |-- Revenue = qualified traffic x CVR x AOV x repeat factor
  |     |-- Traffic sources
  |     |-- Funnel steps (landing, lead/cart, checkout, sales close)
  |     |-- AOV (price, mix, bundles, upsells, discounts)
  |     `-- Refunds/retention
  `-- Cost
        |-- Media spend, creative, tools, agency
        `-- COGS, fees, fulfillment, support
```

Primary metric per stage:

| Stage | Primary | Guardrails |
|---|---|---|
| Validation | paid pre-orders / qualified conversations | refund intent, quality |
| Landing page | qualified conversion rate | lead quality, performance |
| Paid acquisition | contribution after ad spend or payback | CPA/ROAS, refund rate, CVR |
| Scale | marginal contribution / payback | MER, frequency, margin |
| Retention | repeat rate / NRR | discount dependence, support cost |
| Launch | net revenue after refunds | refunds, list unsubscribes, completion |

## Worked example (HYPOTHETICAL)

- AOV: $100
- COGS + payment fees + fulfillment: $35/order
- Refund rate: 5% of revenue = $5/order
- Contribution/order: $100 - $35 - $5 = $60 (60%)
- Target profit after marketing: $20/order
- Max media CPA: $60 - $20 = $40
- Break-even ROAS: 1 / 0.60 = 1.67

Campaign check (HYPOTHETICAL):

- Spend $2,000; 40 purchases; reported ROAS 2.0 ($4,000 / $2,000)
- Expected refunds $200; net revenue $3,800
- COGS/fees/fulfillment 35% of gross = $1,400
- Contribution after ads = $3,800 - $1,400 - $2,000 = $400
- Fully loaded MER = $3,800 / $2,000 = 1.9

The campaign is profitable but thin; verify platform conversions against
backend orders before scaling.

## Test sample planning approximation

For two equal variants, 80% power, 5% two-sided alpha:

`n per variant ~= 16 x p(1-p) / MDE^2`

Example (HYPOTHETICAL): baseline p = 3% (0.03), absolute MDE = 0.9 points
(0.009) -> n ~= 16 x 0.03 x 0.97 / 0.009^2 ~= 5,750 per variant. Confirm with
a proper power calculator; run full business cycles; do not peek and stop early.

## Reporting rules

- Label measured / reported / estimated / assumption / HYPOTHETICAL.
- State window, currency, timezone and source of truth.
- Compare like with like; segment before concluding.
- Reconcile platform, analytics and backend; never sum cross-platform
  conversions into unique customers.
- Lead with the decision; end with actions and owners.
