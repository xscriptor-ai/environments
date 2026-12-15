# Optimization playbook

## Cadence

| Frequency | Check | Action |
|---|---|---|
| Daily | Spend pacing, delivery stopped/limited, tracking health, policy rejections, anomalies | Fix hard issues only; log everything |
| Weekly | Funnel metrics by campaign/creative, tests due, landing CVR, search terms/placements | Decide tests, budget shifts, creative refresh |
| Monthly | Contribution/MER, payback, channel mix, refunds, creative backlog | Strategy and budget plan |

Avoid changing bids/budgets daily without reason; record every change with date
and rationale.

## Weekly review sequence

1. Confirm data integrity (events fired, no duplicate purchases, timezone).
2. Compare spend, conversions, CPA/CAC, ROAS/contribution vs plan and prior
   period, with matching windows.
3. Break down by funnel step: impressions, CTR, CPC, landing CVR, conversion
   rate to sale, AOV, refunds.
4. Segment: campaign, audience, placement, creative, device, geography.
5. Check test status: sample vs plan, decision rules, early anomalies.
6. Decide: scale, keep, fix, pause; write next actions and owners.

## Diagnostic map

| Symptom | Check first | Common causes | Fixes |
|---|---|---|---|
| Low impressions/delivery | Budget, bid/target, audience size, learning status, policy | Overtargeting, low bid, rejected ad, insufficient budget | Consolidate, adjust target/budget, fix policy |
| Low CTR | Placement, creative fatigue, audience relevance | Weak hook, wrong audience, repeated exposure | New angles/hooks, test audience, exclude poor placements |
| High CPC | Competition, relevance, placement mix | Poor creative relevance, expensive auction | Improve relevance/creative, test placements, refine audience |
| High landing bounce / low CVR | Load speed, mobile rendering, message match, price | Ad-page mismatch, slow page, unclear offer | Fix page speed/hero/offer, align promise, test page |
| High CPA / low ROAS | Components above; tracking; refunds | Weak offer, wrong audience, CVR drop, tracking bug | Fix first broken step; verify tracking; adjust economics |
| Good CTR, bad conversion | Landing page, form, checkout | Mismatch, friction, trust, price | Landing page QA, proof, friction reduction |
| Conversion quality drop | Lead definition, source, qualification | Broad targeting, incentive-heavy ad | Qualify copy, feedback signals, adjust audience |
| Spend spikes | Budget/bid change, platform pacing, dayparting | Recent edits, automated strategy | Cap budgets, review change log, monitor |
| Policy rejection | Ad copy/creative/landing | Claims, before/after, prohibited content | Fix claims/creative; do not evade |

## Test monitoring rules

- Wait for planned sample/time; do not peek and stop early. If you check
  periodically, use sequential testing guidance or wait for completion.
- Evaluate primary metric and guardrails together.
- A losing test is a learning; record why and avoid repeating.
- Refresh creative proactively based on fatigue trends and pipeline, not only
  after severe decline.

## Change log format

| Date | Campaign/ad | Change | Reason | Result/decision |
|---|---|---|---|---|
| YYYY-MM-DD | `conv_us_meta...` | Budget 100 -> 130 | Scale winner | Review in 5 days |

## Monthly strategy review

- Reconcile platform vs backend revenue/leads and contribution/MER.
- Compare channels by marginal contribution and payback, not last-click ROAS.
- Check creative pipeline capacity and production costs.
- Review policy/compliance changes and tracking/privacy updates.
- Set next month's primary metric, test queue and budget caps.
