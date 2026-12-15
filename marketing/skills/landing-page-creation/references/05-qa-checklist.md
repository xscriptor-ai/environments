# Landing page QA checklist

Run every item before sending traffic. Mark `N/A` only with a reason.

## Content and offer

- [ ] Headline passes five-second test and matches traffic promise.
- [ ] ICP and main outcome are explicit; jargon defined.
- [ ] Every claim is substantiated or removed; `[VERIFY]` placeholders resolved.
- [ ] Testimonials, logos, ratings and case results real, permitted, contextual.
- [ ] Price, currency, billing cadence, renewal, fees, cancellation and refund
      terms match checkout.
- [ ] Offer deliverables and exclusions match product truth sheet.
- [ ] No fake urgency, fake scarcity, confirmshaming or misleading buttons.
- [ ] FAQ answers the top objections; legal links and contact visible.
- [ ] No placeholder text, broken formatting, lorem ipsum or typos.

## Links and forms

- [ ] All internal/external links and CTAs work on mobile and desktop.
- [ ] Primary CTA repeated at expected scroll points; anchor links scroll
      correctly.
- [ ] Form labels visible; required fields minimal; validation errors clear.
- [ ] Form submission works; success state shown; no silent failures.
- [ ] Autoresponder/confirmation delivers and includes next steps.
- [ ] Payment/booking flow tested end to end with a real test transaction.
- [ ] UTM/source fields preserved after submit/redirect.
- [ ] File downloads open/work on mobile.

## Mobile and browsers

- [ ] Tested at 320px, 375px, 768px, 1280px widths.
- [ ] No horizontal scroll; tap targets adequate; sticky elements don't overlap.
- [ ] Tested in current Chrome, Firefox, Safari (and iOS/Android where relevant).
- [ ] Zoom at 200% usable; text not clipped.
- [ ] No broken images, layout shifts or console-blocking errors.

## Accessibility

- [ ] Logical heading order; semantic landmarks; descriptive link text.
- [ ] Color contrast meets WCAG AA (4.5:1 normal, 3:1 large/UI).
- [ ] Keyboard-only path reaches CTAs/forms with visible focus.
- [ ] Form labels, error messages, autocomplete and accessibility attributes set.
- [ ] Images have alt text (decorative images skipped).
- [ ] Video has captions; audio not autoplaying; reduced-motion respected.
- [ ] Screen reader spot-check on key sections and form submission.

## Performance

- [ ] LCP <= 2.5s, INP <= 200ms, CLS <= 0.1 at 75th percentile mobile target
      (or project budget) — verify with Lighthouse/field data where possible.
- [ ] Images sized/compressed with modern formats; above-fold images prioritized.
- [ ] Fonts subset/limited; no heavy unused CSS/JS; third-party scripts deferred.
- [ ] Tested on throttled mobile and a real device.

## Tracking and privacy

- [ ] Primary conversion event fires once with correct value/currency.
- [ ] UTM parameters and click IDs captured; channel grouping maps correctly.
- [ ] No PII in URLs, event names/properties or client-side logs.
- [ ] Consent banner/mode behaves; tags respect consent.
- [ ] Experiment IDs/variants assigned and recorded (if testing).
- [ ] Test purchase/form excluded from production reporting or annotated.

## Legal and security

- [ ] Privacy policy, terms, refund/cancellation, contact and required
      disclosures present and linked.
- [ ] Claims reviewed for regulated-category rules.
- [ ] No secrets/API keys in client code or repository.
- [ ] HTTPS everywhere; no mixed content.
- [ ] Canonical, title, meta description, and index/noindex set intentionally.
- [ ] Structured data (if any) matches visible content.

## Post-launch checks

- [ ] Uptime/error monitoring or manual check schedule for launch day.
- [ ] Conversion event visible in analytics/ad platform after first real action.
- [ ] Rollback or fast-fix path for broken page/checkout.
- [ ] Experiment monitoring stops at planned sample/time; no early winner calls.
