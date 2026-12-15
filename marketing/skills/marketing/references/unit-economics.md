# Unit economics for marketing decisions

All examples are `HYPOTHETICAL` unless the user supplies real inputs. Show every
formula and input so the user can replace assumptions with their own numbers.

## Basic definitions

| Term | Formula | Notes |
|---|---|---|
| Revenue | orders x AOV | Net of discounts if stated |
| Gross margin | (revenue - COGS) / revenue | COGS excludes marketing |
| Contribution margin | revenue - COGS - payment fees - fulfillment - refunds | Define inclusions explicitly |
| Contribution margin ratio | contribution / revenue | Use for break-even ROAS |
| AOV | revenue / orders | State currency and tax treatment |
| CAC | acquisition cost / new customers | State media-only vs fully loaded |
| CPA | spend / conversions | Conversion must be defined |
| Break-even ROAS | 1 / contribution margin ratio | Applies to attributed revenue |
| Break-even CPA | contribution per conversion | Media-only breakeven |
| Target CPA | max CPA that leaves desired profit | contribution - target profit per conversion |
| LTV (simple) | ARPU x gross margin / churn | Churn monthly => monthly LTV; state assumptions |
| Payback | CAC / monthly gross profit per customer | Months to recover acquisition cost |
| MER | total revenue / total marketing spend | Blended, includes all channels |

Refunds and chargebacks belong in contribution, not as an afterthought. For
subscriptions, use net revenue after discounts and expected refunds.

## Worked example (HYPOTHETICAL)

Inputs:

- AOV: $100
- COGS + payment fees + fulfillment: $35 per order
- Refund rate: 5% of revenue ($5 expected per order)
- Contribution per order: $100 - $35 - $5 = $60 (60% of revenue)
- Target profit after marketing: 20% of revenue ($20 per order)
- Maximum media CPA: $60 - $20 = $40
- Break-even ROAS (media-only): 1 / 0.60 = 1.67

Interpretation:

- A campaign reporting ROAS 2.0 is profitable on a media-only basis.
- A campaign reporting ROAS 1.5 loses contribution per order before fixed costs.
- If CAC is fully loaded (includes tools/agency), keep those in the denominator.

Now test realism: if landing CVR is 2% and AOV $100, revenue per 100 sessions is
$200. At max CPA $40, allowed cost per session = 2% x $40 = $0.80, i.e. max
CPC roughly $0.80 before considering lead quality or repeat purchases. If market
CPCs are higher, fix CVR, AOV, pricing or channel choice before scaling.

## Subscription example (HYPOTHETICAL)

- Monthly price: $50
- Gross margin: 80% => $40 gross profit per active month
- Monthly churn: 5% => simple LTV = $40 / 0.05 = $800
- CAC: $240 => payback = $240 / $40 = 6 months
- LTV/CAC = 3.3

Cautions: churn is rarely constant; use cohort retention when available. Cash
payback matters more than LTV/CAC ratio for small businesses.

## Channel allocation logic

1. Rank channels by marginal contribution, not average ROAS.
2. Increase budget in steps; watch marginal CPA/ROAS as spend rises.
3. Keep a floor of controlled experiments (minimum viable budget x enough time
   for a read).
4. Do not compare platform-reported ROAS across channels without reconciling
   attribution windows, modeled conversions and backend revenue.
5. When incrementality is uncertain and spend is material, run a holdout, geo
   test or pre/post with control; use blended MER as a sanity check.

## Break-even questions

- Is the offer priced to support paid acquisition at realistic CVR?
- Can the page or sales conversation raise CVR/AOV more cheaply than raising
  ad budgets?
- Does retention or repeat purchase justify a higher first-order CAC?
- What is the cost of a failed test vs the cost of not testing?
