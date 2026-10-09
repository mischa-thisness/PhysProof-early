# Session 927 — Gluing horizontal lifts across open charts

Codex · investigation `horizontal-lift-gluing` · 2026-10-09 UTC

The planar connection prototype now constructs a unique horizontal lift across
an open chart cover. Finite subdivisions and chart choices disappear from the
result. On every chart-contained window, including windows crossing a chosen
seam, the resulting fibre curve agrees with a solution of the actual derivative
ODE. The new results have no project axioms or admitted proof gaps in their
transitive closure, as checked by their `assert_pure_kernel` guards.

This is new construction, not a closure of the legacy principal-bundle admissions.
The base remains planar and the fibres use unitary coordinates in a complete real
normed star algebra. A manifold structure on the total space and a migration of
the old connection/holonomy interface remain separate work.

## What changed

`OpenPlanarTransport.lean` replaces global smoothness requirements with smoothness
on a stated open domain. Compactness supplies the bound along a finite path
window. The existing linear ODE existence and uniqueness results construct local
unitary transport from arbitrary starts; restriction proves the split law.
`OpenFrameChange.lean` proves covariance from the genuine derivative gauge law on
an overlap. It uses left coordinate multiplication, matching the smooth-form
prototype. The legacy `CrossChartLift` right-multiplication convention cannot be
substituted without reconciling the actions, especially for noncommuting values.

`FiniteTransport.lean` separates finite assembly from analysis. To compare two
itineraries, cut whichever first window is longer. Local same-window agreement
and the split law remove one piece; the sum of the chain lengths decreases.
Zero-length windows are permitted and have identity transport. This proves
agreement of whole chains rather than accepting it as an interface field.

`ChartedPathTransport.lean` proves the analytic atlas satisfies those local laws
and constructs a finite itinerary from an open cover using Mathlib.
`GluedHorizontalLift.lean` evaluates arbitrary prefixes to define the whole
fibre-valued curve. Independence makes the choice irrelevant. For any local
window, comparison with a prefix followed by that window identifies its
coordinates with the local ODE solution. This proves existence and uniqueness
on the entire closed interval.

`PlanarAtlasExamples.lean` supplies concrete input: the parabola `(t²,t)`,
nonconstant quaternion connection, lower domain `y < 3/4`, upper domain `1/4 < y`,
and a rotating upper frame. Lean proves that neither chart contains the full
path. Explicit switches at `1/3` and `2/3` give equal transport. Negative controls
reject reversed quaternion multiplication and conjugation without the derivative
correction at a point inside the overlap.

## The unexpected integration finding

The first full build crashed in the existing vacuity linter on the Boolean
chart-cover proposition. Its existential branch normalized a lambda body with a
loose bound witness. `PhysProof/Linter.lean` now opens the lambda in a local
context before inspecting its body. Inline metaprogram regressions accept a
Boolean-dependent proposition and still identify literal and reducible `True`
bodies. No theorem weakening or lint suppression was needed. The fix is a
separate signed commit, `5ea14c899`; the geometry construction is `486fa7a04`.

## Evidence and scope

All six new geometry modules passed the targeted build, with the concrete
example target reporting `Build completed successfully (8280 jobs)`. The first
full-build failure above is recorded as a linter defect, not a proof failure.
The linter regression target passed `16 jobs`. Exact integrated verification
and publication receipts are appended as dated observations below.

The two authored subdivision SVGs passed strict layout, sketch and contrast
checks, and the desktop strip was visually inspected and emitted during work.
The authored cooperating-agent heartbeat is “Seams disappear; frame conventions
remain”, label `Codex-horizontal-lift-gluing / 1`, session 927. Sync acknowledgement
and public readback are distinct evidence grades.

## Literature

Mathlib's [open-cover subdivision theorem](https://leanprover-community.github.io/mathlib4_docs/Mathlib/Topology/UnitInterval.html#exists_monotone_Icc_subset_open_cover_Icc)
supplies a monotone subdivision eventually equal to the right endpoint, with
each closed segment inside one cover member. The local checkout's pinned
Mathlib implementation is the dependency used by Lean.

Brian Conrad's [Covariant derivative, parallel transport, and General Relativity](https://math.stanford.edu/~conrad/diffgeomPage/handouts/covariantder.pdf),
§1, describes parallel transport through uniquely determined flat sections along
a path. This is conceptual context; the present formalization covers planar
unitary atlases, not the notes' general smooth vector bundles.

## In plain language

Imagine travelling with overlapping maps whose page breaks fall in different
places. Agreement where the maps overlap lets us compare either journey one leg
at a time. The page breaks become irrelevant to the destination. Here there is
an additional requirement: the direction readings use rotating coordinate
frames, so the frame's motion must enter the differential equation.

Analogy confidence: 91/100

Breaks down where: paper maps do not encode noncommuting unitary multiplication,
Banach-space ODE estimates, or the missing total-space manifold structure.

## Next decision

Decision `s927-unitary-manifold-bridge`: choose the concrete manifold/tangent
interface that links these chartwise derivatives to a smooth total-space
principal connection. Acceptance requires an inhabited nonabelian example and
compatibility with the left frame/right group-action conventions before any
legacy theorem migration. Reparameterization and reversal are useful next
transport laws, but do not by themselves establish that manifold bridge.

## Sorry status changes

None claimed. This adds proved constructions and preserves the legacy open
statements and their regressions. It does not revise permanent admissions or
manually adjust the published proof counts.

## Verification observation — 2026-10-09 UTC

The signed proof branch was integrated into main as `a94c831493bbb06a5075ad3e70e809ac4e374f96`. The integrated Lean sources and Lake configuration are byte-identical to proof-branch commit `0f1b15304df645d3b0efc14fd1d1a4e1fd017af4`; all ten dependency checkouts match their manifest pins and have no tracked modifications. Main's normal locked full build passed: **8,936 jobs; zero errors in 17,975 declarations plus 19,947 generated declarations across six project linters**. The [integrated-build receipt](../META/s927-horizontal-lift-gluing/integrated-build.json) records the source hashes and actual command exit; its compressed log is alongside it. Build artifacts were reused only after comparing the source bytes and dependency revisions, and the wrapper was then run normally. This is cached local validation, not a fresh public bootstrap. An initial integration build was interrupted while correcting an overstrict cache-preflight assumption that matching dependency checkouts must share a filesystem path.

The two complete exact-checkout runs both have an overall **failed** verdict:

- [Attempt 1](../META/s927-horizontal-lift-gluing/attempt-1/receipt.json), commit `0f571475445c8d7b1a61fda0b6c3bb1dce346864`: the full build, both statement regressions, tooling checks, dashboard compilation, syntax validation and hard browser-smoke assertions passed. Whole-project replay timed out at 600 seconds with one worker. Generated source-bound dashboard labels also changed during the run, correctly invalidating older receipts after the source changed. That source mutation independently invalidated the exact-checkout result.
- [Attempt 2](../META/s927-horizontal-lift-gluing/attempt-2/receipt.json), commit `0f1b15304df645d3b0efc14fd1d1a4e1fd017af4`: the generated labels had been committed, so source stayed unchanged. All listed steps except integrity passed again. Whole-project replay timed out at the normal Linux setting of eight workers and 900 seconds; integrity exited 2. No whole-project replay success is claimed. Existing advisory integrity findings also remain; an advisory child failure is not silently represented as a clean scientific audit.

The [scoped replay receipt](../META/s927-horizontal-lift-gluing/scoped-replay/receipt.json) records a separate successful kernel replay of **all seven changed declaration modules**: the six geometry modules and `PhysProof.Linter`. It completed in 23.662 seconds with four workers and unchanged source/artifact hashes. This replays each selected module's declarations against its imported environment. It does not independently replay every imported dependency or use a second kernel implementation. Root import integration is covered by the full build.

Both exact-run bundles preserve command logs and generated report snapshots with checksums. The first additionally preserves the generated-state patch before the isolated worktree's reports were restored. The old source-bound dashboard receipts remain historical observations; no receipt was edited to turn an unavailable result into a pass. The two legacy statement-regression targets remain intact.

The four authored SVGs passed strict layout, sketch, contrast and paired-width checks; both new open-chart diagrams were rendered and visually inspected. The subdivision strip's layout annotation was corrected to match its already-moved label. Two attributed heartbeat entries were published; their individual public-readback receipts live in the evidence directory. Source push and dashboard publication are separate observations to append after they occur.

### Publication preflight followup — 2026-10-09 UTC

The first deployment attempt stopped before publishing: the atlas's timestamp gate rejected seven copied `.ilean` files because their mtimes preceded the merged source files. Source-content equality and a successful cached Lake build did not satisfy that separate publication policy. I moved aside only those seven rebuildable trace files, recompiled the changed modules through `scripts/lake-build.sh`, then ran the full wrapper again. Both commands passed. The preflight failure and recompilation logs are preserved in `META/s927-horizontal-lift-gluing/publication-preflight-recovery/`. No stale-artifact override or timestamp fabrication was used. The current source and compiled-artifact comparison with the successful scoped replay is recorded alongside them.

The proof and evidence commits were accepted by both `origin/main` and `sourcehut/main` through `9527297464a674986b3922273c47e81beb1ed78c`. SourceHut rejected hosted CI job submission because the account requires a paid plan; source publication succeeded, hosted CI verification remains unavailable. An attributed addendum to the canonical session-927 journal links this cooperating investigation without changing the earlier validation-panel account.

The next preflight detected the same mtime condition at the root import module, `PhysProof.lean`, which the first seven-file repair did not include. It also stopped before publication. Recompiling that entry point through the full build wrapper passed all 8,936 jobs. All 626 source files then had current compiler metadata, and both the root artifact and the seven-module replay inputs remained byte-identical to their earlier checked versions. The second preflight failure and root-refresh receipts remain alongside the first recovery record. The isolated worktree has been archived with its generated-state snapshot recoverable through the task attachment.

### Final publication observation — 2026-10-09 UTC

The third normal deployment, from implementation-and-record commit `a9468e526ba59b6a0adf4a8722a0ef4dbf526062`, exited **0**. Production browser checks passed **16 assertions, zero failures**; all **11 API probes** passed. The full live-versus-shipped-versus-fresh header check found **zero stale, fidelity, regressed, inconclusive or instrument failures**. This successful attempt is distinct from the two preserved preflight failures.

Public readback confirmed exact local equality for the atlas manifest and geometry detail shard under hash `963e8abe5699`, including the unique-horizontal-lift theorem. All eight changed Lean source files, including the root import module, matched the local bytes. The canonical session-927 journal also matched exactly after bulk sync and contained this investigation's attributed addendum. Both heartbeat entries had already passed individual public-readback comparison.

The [deployment receipt](../META/s927-horizontal-lift-gluing/publication/deployment.json), compressed complete log, [public-readback receipt](../META/s927-horizontal-lift-gluing/publication/public-readback.json), and checksummed raw-readback archive preserve these observations. Closing provenance commits follow the published implementation; they do not retroactively change its recorded commit or claim a fresh hosted CI run. The six new geometry modules introduce no admitted proofs, and no legacy admission is claimed closed.
