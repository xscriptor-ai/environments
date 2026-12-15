---
name: landing-page-creation
description: Landing page creation system — briefs, message match, page architecture, conversion copy, accessible responsive build, tracking and consent, QA and A/B experiments. Use to plan, write, build or improve a single-offer landing page.
---

# Landing page creation

A landing page has one job: move a specific visitor from a specific traffic
source to one primary conversion with truthful clarity.

## Brief

Collect or infer, marking assumptions:

- Offer and price/fees; what exactly the buyer gets.
- ICP and awareness level; main objection/risk.
- Traffic source(s) and the promise that brought them (ad, email, referrer).
- Primary conversion and secondary action.
- Proof available (and permission status).
- Brand constraints; existing stack/repo; page URL.
- Legal/compliance constraints (regulated category, disclosures).

Template: `templates/landing-page-brief.md` in the pack root.

## Message match and five-second test

- Headline continues the ad/email promise; no bait-and-switch.
- A visitor can tell within five seconds: what it is, who it is for, why believe
  it, what to do next.
- One offer, one audience, one primary CTA repeated; minimize competing links
  and navigation for paid traffic.

## Page architecture

Order by decision logic, not a fixed template. Typical flow:

1. **Hero**: outcome headline, clarifying subhead, primary CTA, compact proof.
2. **Problem/desired state**: articulate the buyer's situation in their words.
3. **Mechanism/solution**: how it works, what makes it different, demo/visual.
4. **Benefits with proof**: outcome-led bullets, each backed by evidence.
5. **Offer/stack**: deliverables, price/fees, billing, guarantee/terms.
6. **Proof**: testimonials with context, case studies, data, logos (with
   permission), credentials.
7. **Objections/FAQ**: top doubts with honest answers.
8. **Risk reversal**: true guarantee, trial, cancellation clarity.
9. **Final CTA**: recap promise and next step; what happens after click.
10. **Footer**: legal, privacy, terms, contact, disclosures.

Not every page needs every section; every section must earn its place. See
`references/01-page-architecture.md`.

## Copy rules

- Clarity over cleverness; buyer language from research.
- Outcome first; feature as proof of capability.
- Specific and concrete: real numbers with sources, real scenarios.
- One idea per section; scannable headings; short paragraphs.
- Active voice; direct "you"; define jargon.
- CTAs say what happens next ("Start free trial", "Get the checklist").
- No unverifiable superlatives, guarantees, fake urgency/scarcity or
  manufactured testimonials.
- Mark facts to verify with `[VERIFY]` and never publish unresolved ones.

Guide: `references/02-copywriting.md`.

## Design and build

- Mobile-first responsive layout; clear visual hierarchy; generous spacing.
- Accessible contrast (WCAG AA: 4.5:1 normal text, 3:1 large); readable type
  scale; visible focus states; keyboard-operable forms with labels and errors.
- Performance targets (75th percentile, mobile): LCP <= 2.5s, INP <= 200ms,
  CLS <= 0.1. Optimize images, fonts, third-party scripts; lazy-load below-fold
  media; reserve dimensions to avoid layout shift.
- Respect `prefers-reduced-motion`; no autoplaying sound; captions if video.
- Use the project's existing stack; if standalone, minimal semantic HTML/CSS/JS.
- Forms: minimal fields, clear labels, inline validation, success state and
  next-step expectation; never lose UTM/source data.

Guide: `references/03-design-and-build.md`.

## Tracking and consent

- Define conversion event(s); verify they fire once with correct values.
- Preserve UTMs/source through the page, forms and redirects via hidden fields
  or first-party storage where consent allows.
- No PII in URLs or analytics properties.
- Consent handling before tags fire where required.
- Define experiment IDs/variant exposure if testing.
- Test events before traffic: form submit, purchase/booking, thank-you state.

Guide: `references/04-tracking-and-experiments.md`.

## QA

Run `docs/qa-checklist.md` from the pack root. Minimum:

- Content typo/claim check; prices/terms match checkout.
- Links (internal/external/legal), forms, validation, success/error states.
- Mobile and desktop browsers; keyboard-only path; screen-reader names/labels.
- Performance check on throttled mobile; images/fonts optimized.
- Tracking events in debug tool; consent behavior.
- 404/500 handling, redirects, canonical/noindex decision.

Checklist with detail: `references/05-qa-checklist.md`.

## Experiments

- Hypothesis: "Changing hero proof from X to Y increases qualified conversion
  by Z%."
- One variable per test; primary metric = qualified conversion rate or CPA;
  guardrails = lead quality, bounce/engagement, performance.
- Predefine sample size and minimum run time (use planning formula in
  `metrics-reading`), cover full weeks; do not peek and stop.
- Document winner/loser and what changed; only implement winners after
  replicating or reaching planned confidence.
- Common mistakes: testing copy without matching traffic mix, changing two
  variables, running during holidays, judging by clicks rather than conversions.

## Hard rules

1. No fake proof, fake reviews, fake counts, fake scarcity or fake urgency.
2. Show total price, billing cadence, renewal, fees, cancellation and refund
   terms before purchase; no hidden charges.
3. No dark patterns: pre-checked consent, confirmshaming, obstructed close/cancel,
   misleading buttons or countdowns.
4. Accessibility and performance are launch requirements.
5. Never put secrets or personal data in URLs or client-side code.
6. Keep ad, page, checkout and email claims consistent.
7. If proof does not exist, change the claim instead of inventing support.

## Reference index

- `references/01-page-architecture.md` — page types, section logic, wireframe
  skeletons.
- `references/02-copywriting.md` — research inputs, headlines, offer/proof
  copy, objections and editing checklist.
- `references/03-design-and-build.md` — visual system, responsive build,
  performance, HTML skeleton, accessible forms.
- `references/04-tracking-and-experiments.md` — events, UTMs, consent, test
  design and documentation.
- `references/05-qa-checklist.md` — pre-launch and post-launch checks.
