---
name: market-research
description: Market research system — research plans, market sizing, demand validation, competitor and alternative teardowns, voice-of-customer interviews, surveys, pricing research and decision-ready synthesis. Use when evaluating a market, niche, concept, competitor or price.
---

# Market research

Research exists to reduce uncertainty around a decision. Write the decision and
the evidence threshold first; otherwise you will produce a report nobody acts on.

## Research plan

Before collecting data, write:

1. **Decision** — what changes depending on the answer (build, narrow, price,
   channel, stop).
2. **Questions** — 3-5 answerable questions, not "understand the market".
3. **Evidence threshold** — what result means go / narrow / stop.
4. **Methods** — desk research, teardown, interviews, survey, pricing test,
   validation experiment.
5. **Sample and sources** — who, how many, recruitment method.
6. **Timeline and budget** — smallest credible plan; prefer speed and
   triangulation over one expensive study.
7. **Ethics and consent** — recording permission, anonymization, privacy.
8. **Deliverable** — decision memo with evidence table.

Template: `templates/research-plan.md`. Guide:
`references/01-research-plan.md`.

## Source hierarchy

- Primary behavioral evidence: pre-sales, paid pilots, usage, paid conversion.
- Primary attitudinal evidence: interviews and surveys with the target segment.
- Official/primary market data: regulators, filings, trade associations,
  government statistics.
- Competitor public pages, pricing pages, ad libraries, reviews, job posts,
  changelogs.
- Secondary reports and analyst estimates: useful for orientation only; record
  method and date, never treat as ground truth.

Record source, date, method, geography and bias in an evidence table. Prefer
multiple independent sources over one confident number.

## Market sizing

Prefer bottom-up:

```
SAM = reachable buyers x share who buy annually x average annual spend
SOM = SAM x realistic obtainable share in the plan period
```

Example (HYPOTHETICAL): 20,000 target businesses x 15% buy a solution each year
x $600 annual price = $1.8M SAM. A realistic 3% share in year one = $54k SOM.
Top-down reports can cross-check magnitude but rarely deserve precision.

Full method, common errors and top-down vs bottom-up:
`references/02-market-sizing.md`.

## Competitor and alternative teardown

Include three layers:

1. **Direct competitors** — same solution, same buyer.
2. **Indirect alternatives** — different solution, same job (spreadsheets,
   agencies, hiring).
3. **Status quo / DIY** — do nothing or cobble together free tools.

For each: ICP, promise, offer, pricing, proof, funnel, channels, strengths,
weaknesses, recent moves. Use public information only; do not misrepresent or
bypass access controls.

Guide: `references/03-competitor-analysis.md`.

## Voice of customer

- Interview problem-first; do not pitch (a pitch contaminates the data).
- Recruit from the target segment, not friends or existing fans only.
- For qualitative discovery, 5-12 interviews per segment often reveal patterns;
  continue until themes repeat and new interviews add no new themes (saturation).
- Record and code themes; distinguish frequency from intensity; segment
  differences matter more than average enthusiasm.
- Use surveys for prevalence and ranking, not for discovering options you did
  not list; avoid leading and double-barreled questions.
- Keep quotes anonymous or get permission; never invent or misattribute quotes.

Interview guide, coding and surveys: `references/04-customer-research.md`.

## Pricing research

Triangulate methods rather than trusting one:

- **Willingness-to-pay interviews** — past purchases, current spend, switching
  triggers, trade-offs.
- **Van Westendorp** — four price questions give a range; hypothetical bias.
- **Gabor-Granger** — purchase intent across price points; hypothetical bias.
- **Packaging/feature tests** — which bundles and tiers buyers choose.
- **Behavioral tests** — pre-sale, small paid pilot, smoke test with real
  payment intent; strongest evidence.

Guide: `references/05-pricing-research.md`.

## Validation experiments

Every test defines beforehand: hypothesis, audience, offer, primary metric,
success threshold, minimum sample/time, budget cap and kill criteria.

Examples: waitlist with concrete promise and price hint; landing page with
pre-order/reserve; small ad test measuring qualified actions; paid pilot with
real money; email outreach measuring reply quality.

Synthesis and validation scoring: `references/06-synthesis-and-validation.md`.

## Evidence grading

- **Strong** — real commitment: payment, pre-order, repeated usage, or rigorous
  primary data with adequate sample.
- **Moderate** — multiple independent sources agree; or qualitative saturation
  with a relevant sample.
- **Weak** — one source, small convenience sample, analyst estimate without
  method, hypothetical survey intent.
- **Assumption** — no data; test before betting the build on it.

## Output contract

1. Decision and recommendation with confidence.
2. Questions, methods, sample, dates.
3. Findings with evidence table (source, date, method, grade).
4. Market model with assumptions (if relevant).
5. Competitor/alternative matrix.
6. VOC themes with context and segment.
7. Pricing evidence and caveats.
8. Validation plan and kill criteria.
9. Limitations and what could change the conclusion.

## Hard rules

1. Never fabricate sources, quotes, sample sizes, statistics or market sizes.
2. Do not generalize from tiny or skewed samples; state recruitment method.
3. Separate stated intent from observed behavior; discount enthusiasm.
4. Avoid leading questions, confirmation bias and cherry-picked quotes.
5. Respect consent, privacy and platform terms; anonymize participant data.
6. Record dates; markets and competitor facts change.
7. State limitations and disconfirming evidence plainly.

## Reference index

- `references/01-research-plan.md` — scoping, questions, thresholds, ethics.
- `references/02-market-sizing.md` — bottom-up and top-down sizing, errors.
- `references/03-competitor-analysis.md` — layers, teardown checklist, sources.
- `references/04-customer-research.md` — interviews, coding, surveys, bias.
- `references/05-pricing-research.md` — methods, limits and triangulation.
- `references/06-synthesis-and-validation.md` — evidence grading, decision memo,
  validation experiments and kill criteria.
