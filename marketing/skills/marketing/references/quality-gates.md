# Quality gates

Use these gates before advancing from one stage to the next. A gate is binary:
either the required artifact exists and is verified, or the next stage waits.

## Gate 0 — Data and definitions

- [ ] Primary metric, guardrails, time window and comparison baseline defined.
- [ ] Source of truth named per metric (backend, analytics, platform).
- [ ] Currency, timezone and tax/refund treatment stated.
- [ ] Tracking QA completed for any conversion event used in decisions.
- [ ] Consent handling verified; no personal data in URLs or event properties.

## Gate 1 — Product truth

- [ ] Product truth sheet completed with facts/claims/assumptions labeled.
- [ ] ICP and jobs-to-be-done written in the customer's language.
- [ ] Proof inventory exists; claims without proof flagged or removed.
- [ ] Pricing, billing cadence, fees, guarantee and refund terms explicit.
- [ ] Positioning statement and messaging hierarchy approved.

## Gate 2 — Market evidence

- [ ] Decision question and evidence threshold written before research.
- [ ] Sources dated with method and limitations recorded.
- [ ] Direct, indirect and status-quo alternatives considered.
- [ ] Demand evidence reaches the pre-agreed threshold, or project narrows/stops.
- [ ] Pricing tested or triangulated with a stated confidence level.

## Gate 3 — Offer and economics

- [ ] Deliverables, exclusions, prerequisites and success criteria defined.
- [ ] Contribution margin, break-even CPA/ROAS/CAC and payback computed.
- [ ] Realistic CVR/AOV path to target CAC shown; assumptions labeled.
- [ ] Refund/cancellation and support model defined.
- [ ] Legal/licensing/privacy risks reviewed.

## Gate 4 — Acquisition readiness

- [ ] One core promise shared by ad, landing page, checkout and email.
- [ ] Landing page passes `docs/qa-checklist.md`.
- [ ] Conversion events, UTM taxonomy and hidden source fields tested end to end.
- [ ] Creative claims substantiated and consistent with the page.
- [ ] Predefined test hypotheses, budgets, run time and decision rules exist.
- [ ] Change log started.

## Gate 5 — Launch and post-launch review

- [ ] `marketing-reviewer` reports no blockers.
- [ ] Rollback/fix plan exists for broken checkout, form or tracking.
- [ ] Daily health check and weekly scorecard owner assigned.
- [ ] Experiment readouts scheduled; no early winner calls.
- [ ] Customer support and refund process briefed.

## Gate 6 — Scale or stop

- [ ] Result sustained over sufficient volume/time, not a single day.
- [ ] Incremental contribution and payback acceptable after refunds.
- [ ] Creative fatigue, policy or tracking risks monitored.
- [ ] Decision and learning documented for the next cycle.
