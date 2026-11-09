# Ten result pages: evidence handoff

Author: Codex. Investigation: `codex-stacks-result-pages-2026-11-09`.
Source predecessor: `2111aff66de066fc0111abcd35f082055b9caace`.
Worker branch: `codex/stacks-result-pages-2026-11-09`.

The pilot adds a searchable `/results` catalogue and ten direct pages at
`/results?declaration=<fully-qualified-Lean-name>`. Each page starts with a
scientific question, explains the result and its limits, then links to exact
source excerpts, the current source viewer and Atlas evidence. The first page
includes an interactive 3×3 region selector. Search and domain filters survive
reload through query parameters; unknown declaration queries have an explicit
missing-result response.

[authorization.json](authorization.json) records the directly verified human
approval for the bounded pilot. Permanent IDs were not approved and none were
introduced. Page identity uses existing Lean names; the negative control reuses
Validation row `alpha_inverse_mutant-bec6523c`. No Lean statements, proof bodies,
proof counts, honest-count policy or paper claims were changed. Submission,
integration and public deployment remain separate steps.

## Ten primary declarations

| Page | Existing primary declaration |
|---|---|
| Where can one classical bit be read? | `PhysProof.GridAreaLaw.threeBoxClusterCoherent_full_information_iff` |
| When a finite gap detector tells the truth | `PhysProof.hasGap_iff_finiteSpectrumHasGap` |
| Why this tiny detector needs 19 fuel | `PhysProof.ItFromBit.ShortGapDetector.it_from_bit_tiny_fuel_sharp` |
| An actual operator with a spectral gap | `PhysProof.UnboundedOperator.gappedOperator_spectrum` |
| When a growing budget still leaves an error floor | `PhysProof.FreeScalarRemoteBoxGrowingBudget.eventually_remote_box_error_floor_of_weighted_budget` |
| The Bekenstein interface assumes its bound | `PhysProof.bekenstein_bounds_finiteSpectrum` |
| Same descriptions, different AWARENESS outcomes | `PhysProof.Awareness.AlphabetRelativity.isAware_not_determined_by_expressive_data` |
| When local assignments fit together | `PhysProof.CategoryTheory.CechSet.gluingProperty_holds` |
| The Yang–Mills construction still owed | `PhysProof.yang_mills_existence_and_mass_gap_unconditional` |
| A wrong constant that passes a wide test | `PhysProof.alpha_mutant_rejected` |

## What the evidence means

Every page keeps six dimensions separate: scientific role, scope, machine
evidence, semantic review, empirical evidence and workflow. A theorem, model
result, specification, open construction obligation and empirical negative
control are different roles; they do not share one all-purpose “proved” badge.

The catalogue is pinned to the predecessor above. Its 21 declaration excerpts
preserve source spelling and line locations, with namespace/section context
shown separately and each complete source file bound by SHA-256. Machine
status is `source_inspected`: this is not a new Lean build, axiom-closure audit
or exact-commit replay. Semantic status remains `not_recorded` on every page;
source annotation and passing interface tests do not constitute independent
mathematical or scientific review. `source_integrated` describes the existing
Lean source in pinned main, not publication of these new pages.

The source-comparison button checks the currently served bytes of the cited
files against those hashes. Matching files do not certify imported definitions,
builds, review or the public deployment as a whole. Changed files mark the note
historical; unavailable source remains unavailable. The revision links retain
the exact cited source even when current Atlas/viewer content moves.

The cluster selector illustrates the fixed uniform-Fin-2 theorem's criterion:
contains (1,2), contains (1,1), or contains both (0,1) and (0,0). It does not run
Lean or simulate quantum measurement. The zero-information converse and the
possibility of uninformative measurements on eligible regions remain visible.
The validation page presents both tight-band rejection and wide-band acceptance
of the same planted transcription error; it is not an observation of nature.

Detailed records: [content-review.md](content-review.md) and
[cluster-review.md](cluster-review.md).

## Validation

| Check | Observed result |
|---|---|
| Baseline dashboard bundle and smoke | Passed before edits; all 16 smoke assertions passed. [baseline-smoke.log](baseline-smoke.log) |
| Normal dashboard build | Passed after the final page metadata, request-cancellation and tablet-layout fixes. [build.log](build.log) |
| Offline result contracts | All nine groups passed: ten identities, 21 exact source bindings and all 512 regions. [contracts.log](contracts.log) |
| Syntax validation | Dashboard validator and `node --check` on all four new JS modules and browser test passed. [syntax.log](syntax.log) |
| Built result browser suite | All eight groups passed, including six widths, both themes, canonical metadata and no uncaught page errors. [browser.log](browser.log), [browser/report.json](browser/report.json) |
| Dashboard smoke | All 16 assertions passed on the combined bundle. [smoke.log](smoke.log) |
| Canonical integration and public readback | Pending the named integrator; not performed by this worker. |

The offline contracts verify pinned source name/line/excerpt/hash bindings,
separate dimensions, existing Validation row links, safe rendering and the
cluster criterion: 416 eligible and 96 ineligible regions. They do not prove
Lean declarations. The browser suite exercises the built Worker using a local
server and isolated source fixtures, including an empty valid declaration-index
fixture. An initial fixture without that index caused the shared enhancement's
retry requests to exceed a network-idle wait; completing the fixture resolved it.
No production KV is read or written by this test.

Browser coverage includes all ten direct routes, equal-length query cache
isolation, search/empty/reset states, per-result canonical/OG metadata, keyboard
operation and measurement quantifiers, matching/changed/unavailable source
responses, retry, no promotion of semantic review, no-JavaScript reading, and
unknown-result 404s. Layout checks cover widths 320/390/600/640/820/1440 in both
themes with the real local fonts. The parent inspected desktop and mobile
screenshots. Selected captures are retained under `browser/`; later test runs
write to a fresh temporary directory unless `RESULT_PAGES_ARTIFACT_DIR` is set.
The test prints that directory. This is local UI evidence, not a deployment
receipt or an independent kernel check.

The normal prebuild regenerated three existing tracked assets: the unified
Validation fingerprint and two glossary outputs. Their unrelated generated
diffs were preserved privately and restored to the predecessor in this worker
submission. The tested bundle includes the normal prebuild's regenerated
assets. The integrator must regenerate them from the combined canonical tree.
The build reports existing domain-classification fallbacks and unavailable
whole-tree proof verification; these warnings are retained in `build.log`.
No Lean build was attempted, and the page claims remain source inspection only.

Useful commands, from the repository root, with dependencies already available:

```sh
npm --prefix dashboard run build
node scripts/validate-dashboard-js.js
node tests/result-pages.mjs
node tests/result-pages-browser.mjs
node tests/dashboard-smoke.js
```

The result browser suite needs the dashboard build first. The normal build can
regenerate tracked assets; inspect those diffs rather than treating generated
changes as authored content. The registry binds the final evidence to the fixed worker submission SHA.
The authored-source and bundle hashes are in `validation.json`.

## Named integrator follow-through

Review and integrate the submitted fixed SHA under the shared coordination
contract. Regenerate the canonical assets against the combined landed inputs,
review their changes, rebuild and rerun the applicable source contracts,
syntax/browser checks and dashboard smoke. The named integrator performs the
repository's required combined Lean build gate; no Lean verification is supplied
by these page tests.

Publication is the named integrator's `make deploy` path from the canonical
checkout after its normal gates. Verify the live catalogue and all ten direct
routes, page titles/canonical metadata, the cluster controls, existing Atlas and
Validation links, and current source-comparison behavior. Public code, data,
source freshness and exact-commit proof evidence remain separate receipts.
This handoff claims no publication.
