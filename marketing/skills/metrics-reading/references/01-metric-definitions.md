# Metric definitions and worked examples

All numbers in examples are `HYPOTHETICAL` for illustration only.

## Acquisition and traffic

| Metric | Formula | Notes |
|---|---|---|
| Impressions | count | Platform-reported; definitions vary by platform |
| Reach | unique accounts/users reached | Deduplicated within platform, not across |
| CPM | spend / impressions x 1000 | Report currency |
| Clicks | platform-defined | Link clicks vs all clicks differ |
| CTR | clicks / impressions | Use platform-matching definitions |
| CPC | spend / clicks | Currency and mix dependent |
| Sessions | analytics sessions | A session can contain multiple conversions |
| Users | unique users/devices | Consent gaps undercount |
| Bounce rate / engagement | platform-defined | Compare only within the same tool |
| Traffic source mix | sessions by channel / total sessions | Fix UTM and channel definitions first |

## Conversion and funnel

| Metric | Formula | Notes |
|---|---|---|
| Lead CVR | leads / sessions (or visitors) | Define lead action precisely |
| Landing CVR | primary conversions / landing page sessions | Exclude internal/bot traffic |
| Cart/checkout CVR | purchases / checkout starts | Abandonment often dominated by fees/trust |
| Trial start rate | trial starts / eligible visitors | Define eligibility |
| Trial-to-paid | paid / trial starts | Cohort by trial start date |
| Lead-to-customer | closed won / leads | State sales cycle window |
| Overall funnel CVR | final conversions / first-step sessions | Product of step rates |
| Step conversion | step_i / step_(i-1) | Locate first broken step |

## Revenue and unit economics

| Metric | Formula | Notes |
|---|---|---|
| Gross revenue | orders x AOV | State taxes/discounts treatment |
| Net revenue | gross revenue - refunds - discounts - chargebacks | Use for contribution |
| AOV | revenue / orders | Same currency and period |
| ARPU | revenue / active customers | State period |
| MRR/ARR | subscription revenue normalized to month/year | Exclude one-off setup |
| Gross margin | (revenue - COGS) / revenue | COGS excludes marketing |
| Contribution | revenue - COGS - payment fees - fulfillment - refunds | Define inclusions |
| Contribution margin ratio | contribution / revenue | Used for break-even ROAS |
| CAC | acquisition cost / new customers | State media-only or fully loaded |
| CPA | spend / conversions | Same definition as the conversion |
| ROAS | attributed revenue / ad spend | State attribution window |
| MER | total revenue / total marketing spend | Blended, no attribution |
| Break-even ROAS | 1 / contribution margin ratio | Attributed revenue basis |
| LTV (simple) | ARPU x gross margin / churn | Churn period matches ARPU period |
| Payback (months) | CAC / monthly gross profit per customer | Cash payback |
| Refund rate | refunded revenue / gross revenue | Watch lag and seasonality |
| Churn | churned customers / starting customers | State period and definition |
| NRR | (start MRR + expansion - contraction - churn) / start MRR | Net revenue retention |
| Repeat rate | repeat buyers / total buyers (cohort) | Use cohort windows |

## Worked example: campaign profitability

Inputs (HYPOTHETICAL):

- Spend: $2,000
- Reported purchases: 40
- AOV: $100
- Refund rate: 5%
- COGS + fees + fulfillment: 35% of gross revenue

Calculations:

- Reported revenue: 40 x $100 = $4,000
- Reported ROAS: $4,000 / $2,000 = 2.0
- CPA: $2,000 / 40 = $50
- Expected refunds: 5% x $4,000 = $200
- Net revenue: $3,800
- Costs excluding ads: 35% x $4,000 = $1,400
- Contribution before ads: $3,800 - $1,400 = $2,400
- Contribution after ads: $2,400 - $2,000 = $400
- Contribution margin ratio before ads (contribution / gross attributed revenue): $2,400 / $4,000 = 0.60
- Break-even ROAS on gross attributed revenue: 1 / 0.60 = 1.67
- Fully loaded MER (net revenue / total marketing spend): $3,800 / $2,000 = 1.9

Interpretation: the campaign is profitable before overheads but thin; any
tracking over-reporting of purchases or refund spike turns it negative.
Verify the conversions against backend orders before scaling.

## Worked example: landing page test

Inputs (HYPOTHETICAL):

- Baseline CVR 3.0%; target detectable lift 0.9 points (to 3.9%)
- p = 0.03, MDE = 0.009
- Planning n per variant ~= 16 x 0.03 x 0.97 / 0.009^2 ~= 5,750 sessions
- At 500 sessions/day split evenly, ~23 days for both variants

Caution: verify with a proper power calculator; account for weekly seasonality
and wait at least one full business cycle. Do not stop early because one variant
leads.

## Business-model notes

- **Ecommerce:** track refunds, discount depth, shipping fees, new vs returning
  cohorts, product mix.
- **SaaS:** cohort retention, MRR movements (new, expansion, contraction,
  churn), trial-to-paid, CAC payback.
- **Lead generation / services:** lead quality, speed-to-lead, close rate,
  sales cycle, cost per qualified opportunity.
- **Infoproducts:** refunds, completion/engagement, payment plans, list growth
  and purchase conversion; separate launch spikes from evergreen baseline.
