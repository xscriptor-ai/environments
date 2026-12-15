# Platform notes and verification checklist

Platform UI names, limits, policies, minimum audiences and learning-phase rules
change frequently. Treat this as an orientation map, not a specification. Verify
current details in the official help center and your account before launch.

## Google Ads

- **Search**: intent-driven text ads; structure by theme/intent with tight
  keyword groups and matching landing pages. Use negative keyword lists, manage
  brand vs non-brand separately, review search terms for intent, not just
  clicks.
- **Performance Max / automated campaigns**: asset groups, audience signals,
  conversion goals and value rules drive results. Feed quality and conversion
  signal accuracy matter; use brand exclusions where appropriate to avoid
  cannibalizing brand search.
- **YouTube**: video placements, audience targeting, creative is the lever;
  measure view-through vs click-driven conversions carefully.
- **PMax/Search/Display overlap**: watch auction overlap, brand traffic and
  attribution double counting; verify with backend and experiments.

## Meta (Facebook/Instagram)

- **Campaign structure**: objective -> ad set (audience, placements, budget) ->
  ad (creative). Advance/automated budget and Advantage-style placements can
  deliver well when conversion signal and creative are strong.
- **Audiences**: broad, lookalike/similar, custom/first-party, interest; seed
  quality matters. Refresh seeds; exclude converters/customers as needed.
- **Creative**: diverse angles and formats (static, video, carousel, UGC) are
  the main lever; creative fatigue appears as frequency rises and CTR/CPA
  worsen.
- **Measurement**: Pixel + Conversions API/server-side events with dedupe;
  attribution windows vary; reconcile with backend.
- **Policy**: health/weight, finance, housing/employment/credit and other
  categories have special rules and targeting restrictions; verify.

## TikTok Ads

- **Creative-first**: native-feeling short video, fast hook, captions, clear
  product/offer; spark ads/creator content where allowed and permissioned.
- **Targeting**: broad and interest audiences; dynamic show products/automated
  placement options; verify current specs and ad formats.
- **Tracking**: pixel/events API; ensure event values and dedupe; watch
  post-click CVR quality (native vs landing).
- **Moderation**: strict creative guidelines; avoid misleading demos or
  prohibited product claims.

## LinkedIn Ads

- **B2B**: job title/seniority/company/industry targeting, professional context.
- **Formats**: sponsored content, text/image/video ads, lead gen forms, document
  ads, message ads; match format to intent and sales motion.
- **Costs**: CPCs can be high; ensure offer value and lead quality justify CAC.
  Track lead-to-qualified conversion, not just leads.
- **Privacy/policies**: targeted advertising restrictions in some categories and
  regions; verify current ad policies.

## YouTube (in Google Ads)

- Video action/performance campaigns, reach/awareness campaigns; creative
  hook and first 5 seconds critical; captions and audio clarity.
- Conversions measured via site events/Google Ads tags; be cautious attributing
  conversions to view-through without incrementality checks.

## Cross-platform checklist

- [ ] Conversion event definitions and values consistent where possible.
- [ ] Platform-specific dedupe and consent settings configured.
- [ ] UTM taxonomy applied uniformly; channel groups map correctly in analytics.
- [ ] Attribution windows and models recorded per platform.
- [ ] Ad policies checked for your vertical; claim substantiation reviewed.
- [ ] Current specs, limits and feature availability checked in account/help.

## Official help centers (entry points)

- Google Ads Help: https://support.google.com/google-ads
- Google Analytics Help: https://support.google.com/analytics
- Meta Business Help Center: https://www.facebook.com/business/help
- TikTok Ads Help: https://ads.tiktok.com/help
- LinkedIn Marketing Solutions Help: https://www.linkedin.com/help/lms
- YouTube Help (ads): https://support.google.com/youtube

Links are entry points; content and URLs may change. See `docs/sources.md` in
the pack root for the broader source list.
