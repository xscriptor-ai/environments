# Attribution, tracking and consent

Platform interfaces and limits change; verify current settings in the account
and official help center. This document covers durable practice.

## Source-of-truth hierarchy

1. **Backend / payments / CRM**: orders, revenue, refunds, cancellations, lead
   status. This is truth for money and customer state.
2. **Server-side conversion events**: reliable when implemented with consent and
   deduplication; still incomplete without identifiers.
3. **First-party analytics with consent**: behavior, funnel, segments, landing
   attribution.
4. **Ad platform reporting**: spend and delivery truth; conversion attribution
   may be modeled or inflated.
5. **Estimates/models**: use for planning; label as estimated.

Reconciliation routine: compare orders/conversions between platform, analytics
and backend for the same window and timezone. Investigate gaps > agreed
tolerance before changing campaigns.

## Event schema

Define a small, stable set of events with a naming convention:

- Format: `object_action` in snake_case or consistent lower camelCase; choose
  one and keep it.
- Required properties: timestamp, currency, value (if monetary), channel/source,
  campaign, page/variant, consent state as allowed.
- Forbidden properties: email, phone, name, address, government IDs, session
  replay content or any PII/secret.
- Conversion events: exact definition, trigger, deduplication key, whether a
  value is attached, and whether counted once per order or per session.
- Version the schema; document changes and dates in a tracking plan.

## UTM taxonomy

Keep a registry and generate URLs from it. Lowercase, hyphenated values, no
spaces, no PII.

| Parameter | Rule | Example |
|---|---|---|
| utm_source | platform or property | `google`, `meta`, `newsletter` |
| utm_medium | channel type | `cpc`, `email`, `social`, `affiliate` |
| utm_campaign | campaign or offer ID | `q1-launch-pro` |
| utm_content | creative or variant | `hero-a-v2` |
| utm_term | keyword or audience (no PII) | `brand-core` |

Rules:

- Never put email addresses, names, order IDs with customer info, or dynamic
  personal data in URLs.
- Preserve parameters through redirects and forms via hidden fields or
  first-party cookies when consent allows.
- Decide one canonical capitalization; analytics tools are often case-sensitive.
- Map UTMs to your analytics channel grouping deliberately and document it;
  untagged paid traffic falls into referral/direct and corrupts reports.
- Avoid dynamic keyword insertion tags that can leak user queries containing PII.

## Conversion tracking QA

- Tag/pixel fires once per event; no duplicates from thank-you page refresh.
- Server-side events deduplicated against browser events using event IDs.
- Test purchase in test mode or with a controlled transaction; confirm value
  and currency.
- Consent: tags do not fire or send personal/identifying data before allowed
  consent where required; consent mode/signals configured per region.
- Cross-domain tracking configured for checkout/landing domains.
- Mobile/app events mapped separately from web where relevant.
- Attribution windows documented per platform; do not compare across windows
  naively.
- Post-purchase survey or "how did you hear about us" as a lightweight check,
  with caveats.

## Attribution models (conceptual)

| Model | Behavior | Risk |
|---|---|---|
| Last click | Full credit to final touch | Ignores discovery/assist |
| First click | Full credit to first touch | Ignores closing channels |
| Linear / position-based | Splits credit across touches | Arbitrary; depends on tracking |
| Data-driven | Modeled from conversion paths | Opaque, coverage dependent |
| Blended MER | Total revenue / total spend | No channel granularity |
| Incrementality test | Controlled comparison | Requires budget/design |

Use platform attribution for in-platform optimization, MER/backend for budget
allocation, and incrementality tests for causal claims. Never sum attributed
conversions across channels to compute unique customers.

## Incrementality testing

- **Geo holdout**: withhold one or more comparable regions; compare net revenue
  or contribution versus control with pre-period baseline.
- **User-level holdout**: random split for eligible audience; best when
  platform supports and sample is sufficient.
- **Pre/post with control**: compare exposed vs unexposed markets; check
  parallel trends before.
- Define primary metric, analysis window, minimum detectable effect and decision
  rule in advance. Account for organic cannibalization and spillover.

## Privacy and legal basics

- Follow applicable privacy law (e.g., GDPR/UK GDPR, ePrivacy, CCPA/CPRA and
  local equivalents) and platform terms.
- Collect only necessary data; store consent records; honor opt-outs and
  deletion requests.
- Do not send hashed identifiers unless your legal basis and platform
  configuration allow it; never send unhashed PII.
- Review data retention and processor agreements; restrict access to raw exports
  containing customer data.
- This is operational guidance, not legal advice.
