---
description: Audit marketing metrics or a CSV export and diagnose the funnel bottleneck with formulas and caveats
agent: metrics-analyst
---

Produce a metrics audit using the `metrics-reading` skill and
`templates/metrics-scorecard.md`.

1. Ask for or extract: data source, time window, comparison baseline, currency,
   timezone and metric definitions. Read any attached CSV files directly.
2. Run data-quality checks first: missing events, duplicates, consent loss,
   timezone/currency mismatch, refunds, internal traffic.
3. Compute the core metrics with explicit formulas and label each as measured,
   reported, estimated or assumption.
4. Decompose the change by KPI tree drivers, funnel step and key segments.
5. Evaluate noise and sample sizes; do not declare significance prematurely.
6. Produce the one-page scorecard: headline, guardrails, drivers, channel table,
   anomalies, actions with owners.
7. List measurement fixes and what to instrument next.

Stay concise and evidence-based. Never invent missing numbers.

$ARGUMENTS
