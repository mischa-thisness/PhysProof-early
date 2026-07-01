# Session 667 — 2026-06-16

> _A green check tells you the check passed, not that the thing is right._

Regime: HOUSEKEEPING · user-directed · scope: audit + refactor of the dashboard
node-inspect detail panel (all node inspect details, including linked papers and
sources) — ensure up-to-date, accurate, informative; major refactor + taste pass.

## Goal

Mischa asked for a deep audit and refactor of the node inspect panel — the detail
view that opens when you click a graph node (`renderDetail()` in
`dashboard/src/html/shell.js`, a ~1,540-line monolith with ~40 sections). Three
threads: (1) correctness/accuracy of what the panel shows, (2) the linked papers
and sources, (3) a major refactor + taste improvement. Grounded in three prior
audits (`META/graph-view-audit-2026-06-04`, `META/honesty-validation-audit-2026-06-16`,
`reports/papers-coverage-20260608`) plus a fresh read of the live code.

## What we did

Shipped in five verified commits, each gated by `npm run build` +
`scripts/validate-dashboard-js.js` + `tests/dashboard-smoke.js`, and deployed +
verified live (code **and** KV data) at physproof.thisness.us:

- **Two real HTML bugs fixed.** The `Hawking radiation` and `Confinement index`
  section titles had `title=` placed *after* the closing `>`, so the tooltip was
  dead and the literal text `Hawking radiation" title="…"` rendered to users on
  every clean build. (Live page now: zero occurrences.)
- **Reference dedup hardened.** `_refKey` gained an *additive* volume discriminator
  so distinct volumes of one multi-volume work (Reed & Simon Vol I–IV) stop
  collapsing into a single entry — volume-less keys stay byte-identical, so zero
  regression to existing cross-source merges.
- **Honest blank-modal fallback.** `/api/paper` 404 (no generated paper, 27 nodes)
  now renders the module narrative + references inline via `_renderPaperFallback`
  instead of the "Paper not yet generated" dead-end.
- **Pillar links data-driven.** Five hardcoded prefix arrays + five near-identical
  HTML blocks (~98 lines) became one module-scope `PILLAR_LINKS` table +
  `matchPillars()` + `pillarLinkHtml()`, guarded by a new `scripts/check-pillar-links.py`.
- **Information-architecture taste pass.** The deep-diagnostics block (Kolmogorov,
  physics metrics, integrity, audit, Mathlib) now collapses under one
  "Diagnostics & metrics" disclosure (`wrapDiagnostics`), so the panel opens to a
  scannable core.
- **Content freshness.** Regenerated the 19-day-stale `.module-import-graph.json`
  (238→296 modules, 454→576 edges); added 11 verified primary-literature links to
  `@dashboard` blocks (KL 1951, Shannon 1948, Yang–Mills 1954, Wheeler 1990 ×8).
  Narrow paper-link coverage 253/283 → 266/285.

## What worked

- **Incremental, gated, byte-identical-where-possible.** The pillar refactor copied
  prefixes verbatim and the IA change is a string-wrap with an empty guard — so each
  step was provably non-regressive and shippable on its own. Two background research
  agents found the link citations in parallel while I refactored shell.js (no overlap).
- **The keystone audit finding was a non-finding.** The "stale-done reconciliation"
  workstream turned out to be already done at the data level: `.sorry-db` already
  carries `done:677` (vs `done_historical:812`), a `provenance_census`, and a
  `proof_kind:'stale'` bucket, and the dashboard already reads the honest 677. The
  honest move was to *verify the panel surfaces it* (it does, confirmed in live
  `/api/state`) rather than re-derive it.

## Patterns discovered

- **Green is not the same as correct** (the session's through-line, → Heartbeat 370).
  Three instances: the malformed `title=` compiled and rendered fine for sessions; a
  backtick I put in a *code comment* terminated the `HTML_BODY` template literal and
  broke esbuild, yet `validate-dashboard-js.js` stayed green (it checks brace/escape
  balance + known patterns, not "is this a backtick inside the served string"); and a
  research agent's confident Zenodo DOI for Wheeler 1990 would have passed any
  link-count metric while pointing at the wrong record. The build is the real parser;
  the validator is necessary-not-sufficient; a metric counts a link without reading it.
- **Additive discriminators give zero-regression dedup.** Appending a volume token
  only when present leaves all volume-less keys identical — strictly separates the
  failure case without touching the working cases.
- **Honest LEAVE beats forced coverage.** Internal-tooling nodes (gap_corr_*, bf_*,
  assert_*, audit certificates) have no genuine primary paper; forcing a link to lift
  a coverage number would be dishonest, so they were left link-less on purpose.

## Difficulty calibration

- Pillar data-drive: rated LOW-RISK byte-identical, actually low-risk — *except* the
  self-inflicted backtick-in-comment build break (over-confidence in "it's just a
  comment"). One rebuild to fix; calibration: comments inside a template literal are
  not free text.
- IA tiering: rated LOW, actually LOW — one helper + one reassembly line.
- Link-filling: rated mechanical, actually mostly mechanical (existing in-file DOIs)
  plus one judgment call (refusing the unverified Wheeler DOI, using PhilPapers).

## Formalization / engineering insights

- `PILLAR_LINKS` (the UI "which paper to surface" set) and
  `docs/pillar-criteria.json` `scope_paths` (the release-audit scope) had already
  *diverged into different truths* — signed-riesz is a theorem-short with no pillar
  entry; awareness/cyclic-universe have entries but no panel link. The correct fix is
  a reconciliation guard with an allow-list, NOT a merge. `check-pillar-links.py`
  encodes exactly that.
- The "frozen empirical constants" concern was a non-issue: zero undated raw-constant
  fragments in the narratives (empirical values live in `/api/data` + Validation
  tests, which carry their own provenance). Confirming the absence was the work.

## In plain language
This is housekeeping on the museum's exhibit placards rather than the artifacts themselves. It straightens labels whose text had been mounted past the edge of the frame so the description spilled out unreadable, gives each volume of a multi-volume encyclopedia its own catalog card instead of filing them all under one, swaps the "exhibit coming soon" signs on empty display cases for the real description already on file, consolidates five near-identical "see also" signposts into one master template, and folds the dense technical footnotes into a single pull-out flap so a visitor sees the main display first. The guiding rule throughout: a freshly painted sign is not the same as a correct one, so every label was checked against what the case actually holds before being hung.
Analogy confidence: 81/100

## How this connects to the larger project

The node inspect panel is the project's most information-dense public surface and the
place its honesty discipline is most visible to a reader — every per-node count, every
"linked paper," every citation. Making it tell the truth (honest count surfaced, dead
tooltips fixed, blank modals replaced with real source material, links verified not
invented) is the same discipline the honest-count framework applies to the proofs,
applied to the dashboard that reports them.

## What should happen next

1. **Full `renderDetail` section-registry decomposition** — replace the
   substring-snapshot grouping with a declarative `DETAIL_SECTIONS` registry +
   `buildDetailCtx`. Design captured in the plan file + memory. Large
   byte-identical-must-verify migration; do it group-by-group.
2. **Real-paper generation** for the 27 blank-modal nodes via
   `generate-papers.py --file` (the "queue" half; the honest fallback covers them now).
3. The 4 Wightman-axiom nodes + `hardware_in_the_loop` could gain a primary-lit link
   (Wightman 1956 / Osterwalder–Schrader 1973 / Deutsch 1985) — they currently have
   no `links:` block, so it's a more invasive add than the 11 done here.

## What we did NOT land (the honest scope)

The *full* section-registry decomposition and the style-token CSS layer are
**deferred**, not done. In this single-template-literal file a half-finished registry
is worse than a clean partial refactor, so I shipped the high-value, lower-risk pieces
(pillar data-drive + IA + bug fixes) and staged the rest as a tracked follow-up. Real
per-module paper generation for the 27 blank-modal nodes was not run (it uses the
nested `claude` CLI; the inline fallback substitutes for it now).

## Sorry status changes

Open-sorry count **unchanged at 20**. No Lean proofs were touched — the only Lean
edits were comment-only `@dashboard links:` additions in 11 files (which the scanner
re-parses into node metadata). No sorrys opened, no statements weakened.

## Session audit

- **Honesty:** refused an unverified DOI in favour of a verified bibliographic record;
  left internal-tooling nodes honestly link-less; replaced a blank modal with real
  source material (not a vacuous placeholder); flagged the deferred registry openly
  rather than implying the refactor was complete.
- **Scope:** delivered all four confirmed workstreams except the full registry, which
  is explicitly deferred with a captured design.
- **Risk:** dashboard-JS edits in a fragile single-template-literal file; mitigated by
  build + validate + smoke after every step and a live post-deploy verification
  (Puppeteer 10/0). One self-inflicted build break (backtick in comment), caught and
  fixed before commit.

## Literature

The primary sources surfaced as new `| paper` links this session, each verified:

- **C. E. Shannon (1948)**, *A Mathematical Theory of Communication* — the
  source-coding theorem behind `source_coding`.
- **S. Kullback & R. A. Leibler (1951)**, *On Information and Sufficiency* — the
  KL-divergence origin behind `cross_entropy_kl`.
- **C. N. Yang & R. L. Mills (1954)**, *Conservation of Isotopic Spin and Isotopic
  Gauge Invariance* — surfaced on `ym_equations`.
- **J. A. Wheeler (1990)**, *Information, Physics, Quantum: The Search for Links* (in
  Zurek, ed., *Complexity, Entropy, and the Physics of Information*) — a book chapter
  with no journal DOI, so linked via the canonical PhilPapers record across all 8
  Wheeler nodes.

Sources:
- [Shannon 1948 (doi:10.1002/j.1538-7305.1948.tb01338.x)](https://doi.org/10.1002/j.1538-7305.1948.tb01338.x)
- [Kullback & Leibler 1951 (doi:10.1214/aoms/1177729694)](https://doi.org/10.1214/aoms/1177729694)
- [Yang & Mills 1954 (doi:10.1103/PhysRev.96.191)](https://doi.org/10.1103/PhysRev.96.191)
- [Wheeler 1990 — Information, Physics, Quantum (PhilPapers WHEIPQ)](https://philpapers.org/rec/WHEIPQ)
