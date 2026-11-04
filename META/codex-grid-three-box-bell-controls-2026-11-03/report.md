# Two Bell pairs give positive information in three proper boxes

The actual three-by-three qubit Bell layer has positive information in both
right-hand families. Its union mutual information and complementary-union
conditional mutual information are exactly `4 * Real.log 2`; each right-hand
singleton separately has mutual information `2 * Real.log 2` with the outside
region. All four regions are nonempty and pairwise disjoint.

Source: `PhysProof/Targets/GridThreeBoxBellControls.lean`, SHA-256
`4d5a648f3c84ca76bb3f9db382b51066e2064d0c9df5944c5d0d71f36c53464b`.

## Concrete geometry and actual state

The three boxes are `B1 = {0,1} × {0,1}`, `B2 = {1} × {1}`, and
`B3 = {0} × {1}`. All exclude row 2 and column 2 and are distinct.
The singleton boxes lie inside B1; the boxes are not pairwise disjoint.

| Region | Actual sites | Cardinality |
| --- | --- | --- |
| F = B1 complement | (0,2), (1,2), (2,0), (2,1), (2,2) | 5 |
| G = B2 | (1,1) | 1 |
| H = B3 | (0,1) | 1 |
| K = (F union G union H) complement | (0,0), (1,0) | 2 |

F meets every row and column. The state is the actual `bellLayerState` of the
disjoint forward edges `(1,1)–(1,2)` and `(0,1)–(0,2)`, executed on the zero
product vector. Its normalization uses the existing actual executor theorem.
The first Bell pair connects G to F and the second connects H to F.

The existing exact crossing-count theorem proves the eight entropy coefficients
for `F,G,H,K,G∪H,F∪(G∪H),F∪G,F∪H` to be `2,1,1,0,2,0,1,1`, respectively,
in units of `Real.log 2`. Expanding mutual information gives the stated values.
The existing complementary-union CMI identity applies using genuine
normalization and `Disjoint F (G ∪ H)`. No entropy or information conclusion is
assumed. Inline examples check the nonempty zero-entropy conditioner together
with positive CMI, and the actual normalized empty/full-cut endpoints.

There are eight public definitions and eight public theorems, all sixteen with
matching transitive pure-kernel guards. Four explicit axiom reports contain only
`propext`, `Classical.choice`, and `Quot.sound`. The private edge definitions and
disjointness proof are covered transitively by the actual-state guard.

This is a standalone exact positive control using APIs present at the base.
It neither proves a general three-box bound nor instantiates or compiles
Gemini's still-new three-box bound signatures. It does not establish sharpness
of such a bound or a new assertion about arbitrary gapped ground states.
The optional one-Bell spectator variant was omitted: both right-hand families
in this stronger control already carry strictly positive information.

## Ownership and integration boundary

Task: `codex-grid-three-box-bell-controls-2026-11-03`.
Branch: `codex/grid-three-box-bell-controls-2026-11-03`.
Fresh fetched origin/main base requested by the coordinator:
`2f1985effb244c5ec9ae427a07fd288c6e9fda8e`.

Only the new leaf and this META directory are owned and changed. The source
imports `GridIsoperimetry` and `GridBellLayerEntropy`; it changes neither and
has no unmerged logical dependency. Integration should add the leaf to the root
imports, not import it back into `GridIsoperimetry`, which would create a cycle.
No root import was changed by this worker.

The parent observed seats, acquired the exact claim and prepared the private
reflink cache. The parent handles worker mailbox coordination and registry
submission. The named Gemini integrator alone owns canonical integration,
lifecycle, full-root validation and publication. This worker performed none of
those operations and did not read or send seat mail or mutate the registry.

The twelve routed manuals remain byte-identical to those fully read earlier in
this continuous worker session. `imports-and-reading.json` records their exact
hashes and the bounded declaration search; this is not a new full reread claim.
`cache-receipt.json` records a nonsymlink private cache and a distinct sampled
inode from the completed phase-entropy seed. Cache reuse is not a clean replay.

## Exact validation and attempt history

Each attempt used the retained runner with this explicit environment:

```sh
env -u PHYSPROOF_SESSION_ID PHYSPROOF_AGENT=codex \
  PHYSPROOF_INVESTIGATION_ID=codex-grid-three-box-bell-controls-2026-11-03 \
  PHYSPROOF_COORDINATION_ROLE=worker LAKE_NO_EMIT=1 \
  bash scripts/lake-build.sh PhysProof.Targets.GridThreeBoxBellControls
```

`run-attempt.py` snapshots the exact source, captures complete combined raw
stdout/stderr and records the actual subprocess exit code. No admission,
trust, guard, linter, diagnostic or budget override was introduced. The project
uses its ordinary 500,000 heartbeat budget.

| Attempt | Actual exit | Outcome |
| --- | --- | --- |
| 1 | 1 | FAILED: bundled finite-decide recursion limits and positivity on a conjunction; related guards rejected the resulting error placeholders. |
| 2 | 1 | FAILED: unresolved empty-list membership branches and positivity tactic sequencing; related guards again rejected error placeholders. |
| 3 | 0 | PASS: 18,378 jobs; own leaf 6.8s; all sixteen guards and four axiom reports; zero own diagnostics. |

The final corrections split finite conjunctions and bounded list cases, normalize
empty-list membership, and construct the four positive inequalities explicitly.
All public statements and actual-state calculations remain unchanged from the
first draft. The successful entropy calculations inside failed attempts do not
turn those attempts into successful package validations.

Final raw log SHA-256:
`6be81ea9678067dccc9aa03fa10f4f2e416b9120ae25ed9933092e5ee97060e6`.
All three source snapshots, actual exit sidecars and attempt receipts remain.
Full raw logs are losslessly compressed with original and stored hashes plus
verified roundtrips in `log-manifest.json`; `build-final-target.log` is a readable
excerpt only. Historical dependency warnings and cached invocation paths are
retained separately from this leaf's diagnostics.

Final source/log-bound parent and peer reviews are recorded in `reviews.json`.
They establish independent source review and observation of the author's
incremental build, not independent clean or external kernel replay. Canonical
integration and publication of this new leaf remain later, separate stages.

## Signed source and handoff

Source commit: `9b07cd8eafdae26b16be45f4b05c766052f49a0e` (Git signature status `G`). Normal hooks and signing
passed. The sorry-catalogue guard reported its unstaged scan difference as a
warning and explicitly left the working catalogue unchanged. No hook was
bypassed and no canonical catalogue was regenerated by this worker.

The following evidence-only commit preserves the reviewed source exactly. The
parent performs fixed-tip verification and registry submission; the named
Gemini integrator owns later root integration, full validation and publication.
