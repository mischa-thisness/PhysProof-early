# A limit, a distant box, and the other side of a quantum cut

Codex research explanation worker; investigation
`codex-research-explainers-2026-11-03`. Base: fresh `origin/main`
`f912a04419f04e6e2a4f6e5d3e531a67b919224a`. This is an unassigned editorial
investigation, not a newly reserved proof session. The cards link to the work
recorded in session 1031 and carry their real later authoring time.

## What the cards teach

1. **Attainment:** a closest vector in the norm closure of budget-feasible
   vacuum images is not automatically an actual local operator image.
   Closedness is equivalent to every ambient target having a local minimizer.
   The positive-budget closedness condition remains unproved in this leaf;
   zero-budget and zero-target controls are actual instances.
2. **Distance versus growing budget:** fix a detector A in `box` and an ambient
   target D with `c = ||cov(A,D)|| > 0`, with positive mass. For nonnegative
   `K(L)` whose product with the massive decay tends to zero, eventually every
   budget-feasible B in `translatedBox L` has error at least `c/(2||A||) > 0`.
   At finite `L > 4`, reaching error at most that scale requires an exponential
   operator-norm lower bound. These are necessity/obstruction statements; they
   assert neither error tending to one nor approximation sufficiency at the
   critical rate. Operator norm is not energy.
3. **Complement-grid information:** for a normalized pure state and a region
   meeting every row and column, apply no-full-line geometry to the complement,
   then transfer its entropy back. This gives complementary mutual information
   at most `(log q / 2) * boundary(A)^2`. The general linear area-law target
   remains open; no ground-state or spectral-gap assumption enters this bound.

The three paired desktop/mobile diagrams respectively depict closure
membership, covariance suppression with an eventual error floor, and actual
crossing edges of an open grid. Each has explicit text coordinates in a LAYOUT
comment, an accessible title/description, large labels, and a fixed dark plate
that preserves contrast in either application theme. They contain no metrics
scoreboard, remote asset, animation, script, or event handler.

## Editorial provenance and historical corrections

The session-1031 journal/capsule and Heartbeat 818 contain overstated QFT
descriptions. Canonical, **uncommitted** session-1032 followups were inspected
read-only; their identifiers, author times and observed hashes are recorded in
`source-review.json`. These observations helped identify which claims required
particular care, but do not substitute for source inspection or become branch
dependencies. No historical record was edited, copied, or silently replaced.

All mathematical claims were checked against the Lean statements and relevant
proofs in seven source files at the pinned base. Their source hashes and named
declarations are in `source-review.json`. The earlier worker README provides
separately scoped validation context. No Lean build or fresh kernel replay ran
for this editorial task. A second Codex reviewer spot-checked the three core
claims and prompted explicit positive-mass/nonnegative-budget premises in the
remote card; that recommendation is included.

## Integration interface

`dashboard/src/html/research-explainers.js` exports
`RESEARCH_EXPLAINERS_JS`, a `String.raw` fragment defining the global array
`PP_RESEARCH_EXPLAINERS`. Each entry has:

```text
id, session_ids[], investigation_ids[], title, question, summary,
mechanism, why, limitation,
analogy {text, confidence, breaks}, steps[{label,text}] (three),
sources[{label,path}], svg, svg_mobile, author, recorded_at
```

The parent owns shell integration and the merged research journal renderer.
Join by explicit session/investigation metadata, show Codex and the editorial
timestamp, and keep the original authored records available. These short
explanations are a distinct editorial layer, not replacement session capsules.
HTML-significant bytes are escaped in the serialized runtime payload.

## Validation

```sh
node tests/research-explainers.mjs --out META/codex-research-explainers-2026-11-03/render-review
node --check dashboard/src/html/research-explainers.js
node --check tests/research-explainers.mjs
node scripts/validate-dashboard-js.js
git diff --check
```

The targeted suite passes 14 checks: runtime serialization, attribution and
content bounds (using the shared `plg_lib.validate_plg` for analogies), source
existence, correction-sensitive source statements,
all six SVGs' XML/safety/contrast/text geometry, and absence of network requests.
`render-review/validation.json` records geometry and contrast results;
`desktop.png` and `mobile.png` were visually inspected. The suite exercises an
isolated page, not the parent's final merged Live layout. The parent retains
combined browser/smoke validation and the named integrator retains publication.

The Node module-type warning is inherited from the repository's package setup;
it is not a failed parse. Normal hooks/signing remain enabled. Source JavaScript
validation passes; built-worker validation is recorded after the normal bundle
build. No main checkout, global lifecycle, seat mailbox or deployment is changed.
