# Diagnostics playbook

Use the order: data quality first, then tracking, then performance. Fix
measurement ghosts before changing bids or creative.

## First response checklist

1. Did the definition of the metric change (event, filter, date range)?
2. Is there a tracking outage, tag failure, consent change or site deploy?
3. Is the comparison period distorted (promo, holiday, payday, outage)?
4. Is the window complete and timezone consistent?
5. Are refunds/cancellations applied consistently?
6. Is the change concentrated in one segment/channel/campaign?

## Symptom -> checks -> likely causes -> fixes

### Traffic drop

- Checks: analytics vs ad platform impressions/clicks; organic vs paid vs
  email; landing availability and redirects; robots/index changes; ad
  disapprovals; seasonality; UTM changes.
- Causes: campaign pause/budget/learning, tracking failure, site downtime,
  ranking change, consent banner bug, seasonality.
- Fixes: restore tracking/uptime, fix disapprovals, check changes log, inspect
  segment data before budget changes.

### CTR drop (ads)

- Checks: impressions/placement mix, frequency, creative fatigue, audience
  changes, auction competition, ad format, feed quality.
- Causes: repeat exposure, broader/low-intent targeting, creative decay,
  stronger competitor.
- Fixes: refresh creative angles, check message match, tighten or test
  audiences, validate with sufficient impressions before conclusions.

### CPC spike

- Checks: auction/competition, quality/relevance diagnostics, placement mix,
  bid strategy change, budget constraints, seasonality.
- Fixes: adjust targeting/creative relevance, test bid strategy, exclude poor
  placements, check landing relevance.

### Landing conversion drop

- Checks: page error/deploy, mobile rendering, slow load, form failure, tracking
  event failure, traffic source mix, message match, price/offer changes,
  out-of-stock, checkout errors.
- Fixes: rollback/fix page, restore form, improve speed, align promise and
  proof, test with sufficient traffic.

### CAC/CPA rise

- Checks: CPM/CPC and CVR components; conversion definition; spend mix;
  attribution window; refunds; lead quality.
- Causes: auction cost, creative fatigue, page CVR drop, broader audience,
  reporting change, mix shift toward expensive segment.
- Fixes: address the dominant component; use decomposition; do not cut budget
  blindly when the issue is tracking or CVR.

### ROAS drop with stable CPA

- Check attribution window/model, AOV/mix, discounts, refunds, conversion
  value, currency. Platform ROAS can fall while backend contribution is stable
  if reporting changed.
- Reconcile with backend and contribution; compare MER.

### Revenue drop with stable orders

- AOV/mix change: price, discount, product mix, currency, bundle. Check
  refunds and returns.
- Segment by product, cohort and acquisition channel.

### Refund/chargeback spike

- Check promises vs delivery, onboarding friction, failed expectations, shipping
  delays, subscription clarity, payment descriptor, fraud patterns.
- Fix upstream expectation and onboarding; monitor customer support themes.

### Churn / retention decline

- Use cohorts by start month and channel; separate logo churn from revenue
  churn; check onboarding completion, time-to-value, support tickets, pricing
  changes, seasonality.
- Compare cohorts at equal maturity; identify a leading indicator (activation
  event) and operational fix.

### Leads up, sales down

- Lead quality issue: check lead source, form copy, incentive, sales follow-up
  speed, qualification definition. Add qualification filters or better lead
  scoring; align sales and marketing definitions.

### Test shows no difference

- Check sample size/power, run time, randomization, tracking, novelty effects.
- A "no result" is a valid finding if the test was properly powered; document
  it and avoid repeating the same test.

## Queries and cuts to use

- Period comparison with matched days and timezone.
- Segment breakdown by channel, campaign, device, geo, new/returning.
- Funnel step table with counts and conversion rates.
- Cohort table by first-touch or first-purchase month at equal maturity.
- Contribution/MER view alongside platform-reported ROAS.
- Before/after anchored to release/deploy/campaign change log.

## Cautions

- Small samples produce dramatic percentages; show raw counts next to rates.
- Multiple comparisons increase false positives; predefine primary metric.
- Regression to the mean makes extremes look like changes; use baselines.
- Correlation is not causation; check changes log and run controlled tests.
