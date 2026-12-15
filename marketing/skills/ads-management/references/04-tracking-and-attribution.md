# Tracking and attribution for paid ads

For general event schema, UTM rules and privacy basics see the `metrics-reading`
skill references (`references/03-attribution-and-tracking.md`). This file focuses
on ad operations.

## Pre-launch tracking QA

- [ ] Conversion event fires on the real thank-you/checkout event, not on page
      load or button click.
- [ ] One conversion per order/lead; dedupe browser and server events with a
      shared event ID.
- [ ] Value and currency match backend; taxes/shipping treatment consistent.
- [ ] Refund/cancellation handling documented (platform may not retroactively
      adjust reported conversions).
- [ ] Test transaction verified in ad platform test events/debug tools and in
      backend.
- [ ] UTM parameters present on all ad URLs; no PII; channel mapping correct.
- [ ] Consent state respected before tags fire; consent settings verified for
      target regions.
- [ ] Cross-domain/checkout domains tracked; mobile app events mapped if used.

## Attribution setup

- Record which view/click windows and attribution model each platform uses; do
  not compare ROAS across platforms with different windows.
- Platform-reported conversions include modeled/view-through and can overlap
  across channels; deduplicate and reconcile with backend orders/leads.
- Compare totals weekly: spend, platform conversions, analytics conversions,
  backend orders/leads. Investigate material gaps (> agreed tolerance).
- For lead gen, send qualified/CRM outcomes back to platforms when feasible
  (offline conversions/lead quality events) rather than optimizing only raw leads.
- When values vary, pass contribution margin or order value rules consistently;
  do not put gross revenue if refunds/COGS vary sharply unless documented.

## Incrementality testing

Use when spend is material or platform attribution is suspicious:

| Test | Design | Notes |
|---|---|---|
| Geo holdout | Pause ads in matched control regions; compare contribution vs baseline and exposed regions | Account for spillover, differing markets; pre-register analysis |
| User holdout | Randomly withhold ads from eligible users | Platform support varies |
| Pre/post with control | Compare before/after in exposed region vs control | Check parallel trends; seasonality |
| Lift studies | Platform or third-party studies | Understand methodology and limitations |

Define primary metric (usually net contribution), minimum detectable effect,
duration and decision rule in advance. Incrementality is about causal lift, not
last-click attribution.

## Common measurement traps

- **Double counting**: summing platform conversions gives more "sales" than
  actual orders.
- **Tracking loss**: consent banners, ITP/ETP, ad blockers, missing server-side
  events undercount; changes over time look like performance changes.
- **Conversion definition drift**: someone edits the event or counts a different
  action; keep a versioned tracking plan.
- **Value inflation**: passing gross value while margins differ by product;
  optimize profit instead.
- **UTC vs local day**: causes apparent day-boundary discrepancies and
  Monday/Sunday anomalies.
- **Landing page redirects**: strip UTMs or break attribution; test the full
  chain.
- **Test orders**: forgot to exclude internal/test purchases from reports.

## Privacy and consent

- Do not upload raw emails/phones to ad platforms; use platforms' permitted
  hashed-data mechanisms with a valid legal basis.
- Do not send health, financial or other sensitive data in event parameters.
- Maintain consent records and honor opt-outs.
- Keep audiences refreshed and remove people on request per platform process.
