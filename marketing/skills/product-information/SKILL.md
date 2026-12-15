---
name: product-information
description: Product information and positioning system — product truth sheets, positioning statements, messaging hierarchies, feature-benefit-proof maps, objection libraries, catalog/PIM fields, comparison matrices and pricing presentation. Use to document and describe products consistently.
---

# Product information and positioning

Everything a customer reads — ad, landing page, email, checkout, sales call,
catalog — must describe the same product with the same truth. Write it down
once, label what is proven and what is assumed, then reuse it.

## Product truth sheet

The single source of truth for what is sold. Fields:

- **Identity**: name, offer ID/SKU, category, version, date, owner.
- **Buyer**: ICP, triggering situation, jobs to be done, pains, desired
  outcomes, disqualifiers.
- **Product**: what it is, what it does, how it works, delivery model,
  prerequisites, constraints, integrations, limitations.
- **Alternatives**: main direct competitor, indirect alternative, status quo/DIY.
- **Differentiators**: what is materially different and why it matters to the
  ICP.
- **Proof**: data, demos, third-party verification, credentials, case studies,
  testimonials with permission and context, guarantees.
- **Commercial**: price, currency, billing cadence, fees, discounts, guarantee,
  refund/cancellation terms, availability.
- **Claims**: approved claim list with proof and date; banned claims.
- **Open questions**: facts to verify, missing proof.

Template: `templates/product-truth-sheet.md` in the pack root. Field-by-field
guide: `references/01-product-truth-sheet.md`.

## Positioning

Template:

> For `[ICP]` who `[situation or trigger]`, `[product]` is a `[category]` that
> `[primary outcome]`. Unlike `[main alternative]`, it `[key differentiator]`.
> Proof: `[evidence]`.

Rules:

- Category must be recognizable; inventing a category needs explanation budget.
- Outcome belongs to the buyer, not the product feature list.
- Alternative is what the buyer would actually do, including "do nothing".
- Differentiation must be provable and relevant; "better service" is not proof.
- If a slot has no evidence, mark it as an assumption and test it.

Deep guide: `references/02-positioning-and-messaging.md`.

## Messaging hierarchy

```
Promise (one sentence, outcome for ICP)
  |-- Pillar 1: outcome -> proof
  |-- Pillar 2: outcome -> proof
  `-- Pillar 3: outcome -> proof
Objections -> answers -> proof
Channel variants: ad hook, landing hero, email subject, sales one-liner
```

One promise per audience. Pillars should be distinct, not three synonyms. Every
pillar carries proof (fact, demo, number with source, quote with permission,
guarantee or credential).

## Feature -> benefit -> proof map

| Feature / capability | Benefit (outcome) | Who cares (segment/JTBD) | Proof | Objection it answers |
|---|---|---|---|---|
| `[capability]` | `[outcome in buyer terms]` | `[segment]` | `[evidence/date]` | `[doubt]` |

Only features that influence purchase belong in customer copy; put the rest in
spec tables or documentation.

## Claim classification

Label every statement:

- **Fact** — observable or verifiable specification.
- **Substantiated claim** — comparative or outcome claim with dated evidence,
  fair comparison and required context.
- **Assumption** — needs validation; never publish as fact.
- **Banned** — unverifiable superlative, guaranteed outcome, medical/financial
  claim without evidence/qualification, invented statistic.

Rules: substantiate before publishing; avoid absolute guarantees; make
disclosures clear; keep comparisons fair and dated. See
`docs/marketing-compliance.md`.

## Catalog and PIM fields

Minimum shared fields across channels:

- Identity: product name, offer ID/SKU, variant IDs, brand, category.
- Description: short description, long description, bullet benefits, specs.
- Commercial: price, currency, billing period, compare-at price only if
  truthful, taxes/fees note, availability, guarantee/refund terms.
- Media: images with alt text, video, demo, dimensions, usage rights.
- Metadata: SEO title/description, slug, canonical, structured data fields.
- Governance: owner, source, last verified date, locale/region, version.

Guide: `references/04-catalog-and-comparisons.md`.

## Pricing presentation

- State price, currency, billing cadence, fees, renewal and cancellation terms
  before purchase.
- Use comparison offers only when anchor prices are genuine.
- Tiers should map to real differences in outcome/volume/support.
- Frame value with total outcome and alternatives; no fake scarcity or
  countdowns.
- Keep discount policy consistent across channels; disclose end date truthfully.

Details: `references/05-pricing-presentation.md`.

## Objection library

Categories: price/value, trust/credibility, effort/time, fit/qualification,
timing, switching cost, risk/security, support. Each entry: objection in
customer words, short answer, proof, placement (page/ad/sales/FAQ), and
disqualifying case.

Guide: `references/03-objections-and-proof.md`.

## Hard rules

1. Never fabricate specs, testimonials, logos, customer counts, awards or
   results.
2. Never use a claim you cannot substantiate; mark unverified items clearly.
3. Keep product naming, pricing and specs consistent across every channel.
4. Do not use competitor trademarks unfairly or misrepresent competitors;
   date comparisons.
5. Flag regulated categories (health, finance, education, employment, housing,
   legal) for compliance review.
6. Write in plain English, define jargon and avoid empty superlatives.

## Reference index

- `references/01-product-truth-sheet.md` — field-by-field truth sheet and
  evidence collection.
- `references/02-positioning-and-messaging.md` — positioning, ICP/JTBD,
  messaging hierarchy and channel adaptation.
- `references/03-objections-and-proof.md` — objection taxonomy, proof types and
  claim substantiation.
- `references/04-catalog-and-comparisons.md` — catalog schema, naming, variants,
  metadata and comparison matrices.
- `references/05-pricing-presentation.md` — packaging, tiers, fee transparency,
  anchors and discount policy.
