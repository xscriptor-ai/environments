# Campaign architecture

## Principles

1. Structure follows the decision you need to make: budget, geography, objective,
   audience or reporting. Do not split for its own sake.
2. Every active optimization unit needs enough conversion volume and budget to
   learn and deliver. Consolidate when volume is thin.
3. Naming must allow querying performance by offer, audience, placement, angle
   and date without opening the platform.
4. One conversion event family per optimization goal; avoid optimizing for
   conflicting events in the same campaign.

## Naming convention

Pattern: `<objective>_<geo>_<audience>_<offer>_<theme>_<yyyymm>`

Example: `conv_us_prospecting_core-guide_angle-time-saved_202612`

- Lowercase, hyphens inside tokens, underscores between fields.
- Keep a registry of allowed values for objective, offer and theme.
- UTMs should map to the same campaign names: `utm_campaign` equals campaign ID
  or campaign name.

## Hierarchy planning

| Level | Decide | Avoid |
|---|---|---|
| Campaign | Objective, budget strategy, optimization goal, geography | Mixing incompatible objectives |
| Ad set / ad group | Audience, placement, schedule, bid controls | Slicing the same audience into many duplicates |
| Ad | Creative, copy, landing URL, angle | Inconsistent promise vs landing |

## Consolidation vs segmentation

Segment when:

- Budgets must be controlled separately by geography/line of business.
- Audiences are mutually exclusive with distinct intent (e.g., brand vs
  prospecting vs retargeting).
- Language/offer differs materially.

Consolidate when:

- Each segment gets too little budget or conversions to learn.
- Audiences overlap heavily (self-competition/auction overlap).
- Only minor creative differences exist.

## Account hygiene checklist

- [ ] Naming registry applied.
- [ ] Conversion events mapped to campaigns; no duplicate counting.
- [ ] Landing URLs include UTMs and are checked for 200 status and mobile speed.
- [ ] Exclusions applied (existing customers, converters, employees, wrong geo).
- [ ] Redundant/duplicate campaigns paused or documented.
- [ ] Budgets and bid strategies written in the campaign plan.
- [ ] Change log started.
- [ ] Creative matrix maps angle to audience and funnel stage.

## Search-specific structure

- Group keywords/queries by intent and landing match.
- Separate brand and non-brand; measure brand incrementality separately.
- Use negative keyword lists for irrelevant and low-intent queries; review
  search terms regularly without harvesting personal data.
- Match ad copy to query intent and landing page.
- Don't over-segment match types or duplicate exact keywords across campaigns
  unless you understand auction overlap.

## Social-specific structure

- Prospecting and retargeting separated with exclusions.
- Creative-led testing: fewer ad sets, more creative variation within them.
- Placements can be automated; exclude placements only with evidence.
- Lead forms vs landing pages: test explicit quality/guardrails; native forms
  may lower quality.

## Launch checklist

- [ ] Objective and conversion event aligned to economics
- [ ] Budget, schedule, bid strategy, geo and language set
- [ ] Tracking verified (test conversion in platform and backend)
- [ ] UTM and landing page URL verified
- [ ] Audiences and exclusions verified
- [ ] Creative matrix covers at least 2-3 angles
- [ ] Compliance review of claims/offer
- [ ] Decision rules and change log documented
