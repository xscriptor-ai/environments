# KPI trees, funnels and decomposition

## Build a KPI tree

1. Start from the business outcome: contribution profit, cash, MRR or new
   customers.
2. Decompose into multiplicative drivers until each leaf is a metric a team can
   influence directly.
3. Mark ownership (who can move it) and instrumentation (where it is measured).
4. Limit the live tree to 5-9 metrics; push the rest to diagnostic views.
5. Choose one primary metric per stage; list guardrails that prevent harmful
   optimization.

Example tree (ecommerce):

```
Contribution profit
  |-- New customer revenue
  |     |-- Qualified sessions
  |     |     |-- Paid sessions (spend / CPC)
  |     |     `-- Organic/owned/referral sessions
  |     |-- Site conversion rate
  |     |     |-- PDP -> cart
  |     |     `-- Cart -> purchase
  |     |-- AOV (price x units x mix x discounts)
  |     `-- Refund/cancellation rate
  `-- Cost
        |-- Ad spend, creative, tools
        `-- COGS, payment fees, fulfillment, support
```

Example tree (SaaS):

```
Net new MRR
  |-- New customers = qualified trials x trial-to-paid
  |-- Expansion MRR = active accounts x expansion rate
  `-- Churned MRR = active MRR x logo/revenue churn
CAC payback = CAC / (ARPA x gross margin)
```

Example tree (infoproduct / service):

```
Net revenue after refunds
  |-- Qualified audience reach (owned + paid + partners)
  |-- Offer conversion rate (sales page / checkout)
  |-- AOV (tiers, bundles, payment plans)
  |-- Refund and chargeback rate
  `-- Delivery/operations cost
```

## Funnel math

For steps `s0 > s1 > ... > sn`:

- `c_i = s_i / s_(i-1)`
- `C = s_n / s_0 = product(c_i)`
- Relative improvement `r` at step `i` multiplies overall conversion by `(1+r)`.

Find the bottleneck by combining:

- Step conversion vs its own baseline/historical range.
- Traffic volume through the step.
- Potential lift feasibility (what a fix can realistically change).
- Downstream economics (a higher lead CVR can hurt quality; check guardrails).

Example (HYPOTHETICAL): 10,000 sessions -> 1,000 cart actions (10%) -> 250
checkout starts (25%) -> 50 purchases (20%). Overall CVR = 0.5%. Cart -> checkout
is the weakest relative step (25%) and has 1,000 units, so it is likely the
first test target; verify with qualitative checks (shipping, fees, trust).
Improving cart-to-checkout from 25% to 30% gives 1,000 x 0.30 = 300 checkout
starts -> x 0.20 = 60 purchases (+20%), raising overall CVR from 0.5% to 0.6%.

## Mix vs rate decomposition

When a metric like CPA or CVR changes, separate rate changes from mix changes.

- Overall CVR = sum over segments of `(share_i x CVR_i)`.
- Mix effect = sum of change in share_i x old CVR_i.
- Rate effect = sum of share_i x change in CVR_i (plus interaction term if
  shares changed); report the exact method used.
- Example: overall CPA rises because budget shifted to a higher-CPA channel even
  if every channel's CPA improved. Report both channel CPAs and mix shift.

Revenue bridge with traffic `T`, conversion `C`, AOV `A`:

`R1 - R0 = dT x C0 x A0 + T1 x dC x A0 + T1 x C1 x dA`

This identity assigns changes sequentially; state the order. Use it to show
whether a revenue change is volume, conversion or value driven.

## Cohort and retention views

- Group by first purchase / signup / trial start period.
- Track retention (active %) and cumulative revenue per cohort.
- Compare cohorts at equal maturity (e.g., month 3), not calendar month.
- For subscriptions, show start MRR, expansion, contraction, churn, ending MRR.
- For ecommerce, show repeat purchase rate within defined windows (30/60/90/180
  days) and time to second purchase.
- Watch cohort mix changes (campaign, discount) before declaring improvement.

## Choosing a primary metric by stage

| Stage | Primary metric | Guardrails |
|---|---|---|
| Idea validation | qualified conversations or pre-sales | refund intent, lead quality |
| Landing page | primary conversion rate | lead quality, load performance |
| First paid channel | contribution after ad spend / CPA vs ceiling | ROAS, refunds, CVR |
| Scale | payback or incremental contribution | MER, frequency, margin |
| Retention | repeat rate / NRR | discount dependence, support cost |
| Launch (infoproduct) | net revenue after refunds | refunds, list unsubscribes, completion |
