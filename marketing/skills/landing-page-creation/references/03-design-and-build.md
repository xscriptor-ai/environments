# Design and build

## Visual system

Define small tokens before building:

- **Color roles**: background, surface, text, muted text, primary accent, link,
  success, error. Check contrast against actual backgrounds.
  - WCAG AA targets: 4.5:1 normal text, 3:1 large text (>=24px or >=18.66px
    bold) and UI components/focus indicators.
- **Type scale**: 5-7 sizes max; body >=16px desktop/mobile; line-height 1.4-1.6
  for body; readable measure (45-75 characters).
- **Spacing**: 4/8px scale or consistent tokens; generous section spacing;
  consistent alignment.
- **Components**: button (primary/secondary/disabled/loading/focus), field,
  label, error, card, FAQ accordion, sticky CTA (if used), modal (avoid for
  critical info).
- **Imagery**: real product/demo/people when possible; optimize; alt text;
  avoid decorative stock clichés that reduce trust.

## Responsive layout

- Mobile-first CSS; single column under ~640px; max-width container ~1100-1200px.
- Tap targets >=44px; no horizontal scroll; test at 320px wide.
- Hero content and CTA visible without huge scroll on mobile.
- Avoid layout shift from late fonts/images; use `width`/`height` or aspect-ratio.
- Sticky CTA must not overlap fields/content or trap focus; ensure it can be
  dismissed if it covers content.

## Performance budget

Core Web Vitals targets at 75th percentile on mobile:

- LCP <= 2.5s
- INP <= 200ms
- CLS <= 0.1

Practices:

- Compress/resize images; use modern formats (AVIF/WebP) with fallbacks; set
  dimensions; preload only the LCP image; lazy-load below-fold media.
- Limit web fonts (1-2 families, subset, `font-display: swap`, preload critical).
- Defer non-critical JS; avoid heavy chat/widgets before consent or interaction;
  remove unused CSS.
- No render-blocking third-party scripts; load analytics/tags after consent as
  required.
- Test with throttled mobile network/CPU and real devices; check Lighthouse and
  WebPageTest/field data if available.

## Semantic HTML skeleton

```html
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Offer — Outcome</title>
  <meta name="description" content="Concrete page summary.">
  <link rel="canonical" href="https://example.com/offer">
</head>
<body>
  <main>
    <section aria-labelledby="hero-title">
      <h1 id="hero-title">Outcome headline</h1>
      <p>Clarifying subhead.</p>
      <a class="btn" href="#offer">Primary CTA</a>
    </section>
    <!-- problem, mechanism, benefits, offer, proof, FAQ, final CTA -->
  </main>
  <footer><!-- legal, privacy, contact --></footer>
</body>
</html>
```

Use headings in order (`h1` once, then `h2`/`h3`), landmarks (`header`, `main`,
`footer`, `nav` where needed), lists for lists, buttons for actions, links for
navigation.

## Accessible forms

```html
<form id="lead" novalidate>
  <label for="email">Work email</label>
  <input id="email" name="email" type="email" autocomplete="email"
         required aria-describedby="email-hint">
  <p id="email-hint">We'll send the guide and occasional tips. Unsubscribe anytime.</p>
  <button type="submit">Get the guide</button>
  <p role="status" aria-live="polite"></p>
</form>
```

Rules:

- Visible label (placeholder is not a label).
- `autocomplete` attributes for common fields.
- Inline errors with text and `aria-describedby`; never color only.
- Focus moves to error summary or first invalid field; success state announced
  and clearly visible.
- No pre-checked consent; explain data use and link privacy policy.
- Preserve source/UTM in hidden fields or first-party storage when consent allows.

## Implementation notes

- Use the project's stack if it exists; otherwise static semantic HTML + minimal
  CSS/JS keeps it fast and portable.
- Avoid adding third-party dependencies unless necessary; every script affects
  conversion through speed and bugs.
- Provide visible focus styles; respect `prefers-reduced-motion`.
- Legal links, contact and disclosures must exist and be reachable.
- Add `noindex` for paid-only test pages if appropriate; otherwise set clean
  canonical/title/meta and structured data where truthful.
