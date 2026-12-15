# Tracking and experiments for landing pages

## Conversion definitions

Write these down before launch:

- **Primary conversion**: exact action (purchase, booking, qualified lead,
  trial start) and where it is confirmed (server-side or thank-you page).
- **Secondary actions**: link clicks, scroll depth, video views only if used for
  diagnosis, not as success metric.
- **Qualification rules** for leads (company size, intent, region) if applicable.
- **Value and currency** for purchase events; dedupe logic.

## Event checklist

- [ ] Event fires exactly once per conversion (idempotent; guard thank-you page
      refresh).
- [ ] Form submission includes source/UTM/campaign data as hidden fields or via
      API; no PII in event names/properties sent to unauthorized tools.
- [ ] Payment/booking confirmation verified in backend and analytics.
- [ ] Test submission and real low-value test purchase completed.
- [ ] Consent state respected before analytics/ad tags load where required.
- [ ] Cross-domain redirects preserve attribution parameters.

## UTM handling

- Document the taxonomy (source, medium, campaign, content, term) and use
  lowercase-hyphenated values.
- Never put emails, names or customer identifiers in URLs.
- Preserve UTMs through redirects, multi-step forms and cross-domain checkout;
  store in first-party cookie/localStorage only where consent permits.
- For paid traffic, verify ad URLs pass UTMs and the platform's click IDs are
  captured if needed for server-side conversion APIs.

## Experiment design

1. **Hypothesis**: "Replacing the hero proof with a dated case result will raise
   qualified conversion rate by X%."
2. **One variable**: change hero only; keep traffic mix, offer, price and
   tracking identical.
3. **Primary metric**: qualified conversion rate or cost per qualified
   conversion; guardrails: lead quality, performance, refunds.
4. **Sample/time**: compute required sample per variant; run full weeks; avoid
   holidays or overlapping campaigns that change traffic mix.
5. **Decision rule**: ship if lift meets threshold and guardrails hold; document
   result even if flat or negative.
6. **Traffic split**: deterministic or random assignment per visitor; ensure the
   variant stays consistent across sessions where possible.

## Common experiment mistakes

- Declaring a winner after a few hours or when one variant is momentarily ahead.
- Running on too little traffic to detect a realistic effect.
- Changing headline and price in the same test.
- Comparing paid vs email traffic without accounting for source mix.
- Ignoring novelty effects; rerun if results are surprising and cheap.
- Counting pageviews rather than sessions/qualified conversions inconsistently.

## Documentation

Keep an experiment log: ID, dates, hypothesis, variant details, traffic source,
sample achieved, primary result, guardrails, decision, owner. Link to the
dashboard/export. Avoid p-hacking and post-hoc metric switching.
