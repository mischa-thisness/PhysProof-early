# U18 — PhysProof/Combinatorics (1 file, 387 lines) — COMPLETE

## DONE
- PhysProof/Combinatorics/MoserSpindle.lean — read in full (387/387 lines: dashboard header,
  NARRATIVE, PLAIN+SVG, REFERENCES, imports/options, module doc, combinatorial half,
  geometric half, bound, inline tests, guard block).

## Verification performed
- Geometry recomputed exactly in python3: all 7 points are the claimed rotation image
  (cosθ=5/6, sinθ=√11/6); all 11 edges have squared distance exactly 1; both far
  vertices at squared distance 3 from the apex; all 21 pairwise distances computed —
  the 11 edges are exactly the unit-distance pairs. Mathematics of the file: SOUND.
- Docstring arithmetic checked: (9+33+3+99)/144 = 1 (sq_dist_36 expansion) ✓;
  cosθ = 1 − 2·(1/12) = 5/6 ✓; 3^7 = 2187 ✓; 4^7 = 16384 ✓; 11 edges ✓.
- Lean probes (agents/U18/probe1.lean, probe2.lean, run under flock):
  * #print axioms on all headline theorems → [propext, Classical.choice, Quot.sound];
    recorded_bounds_are_not_tight → NO axioms, term = of_decide_eq_true rfl.
  * plane_ge_four_real PROVED in 6 lines, pure kernel (finding 002).
  * ℝ × ℝ carries Mathlib's SUP metric: dist (0,0) (1,1) = 1 while sqDist = 2 (finding 003).
- .axiom-closure-census.json: zero entries for this module (pure kernel confirmed).
- .sorry-db: zero records for this file — correct (file has no sorrys). No orphans.
- .kernel-trust-report.json: "kernel-pure" ✓. .construction-tautology-report.json:
  3 low-severity "undisclosed decide" entries, all with the search visible in the statement — not defects.
- mechanical-baseline.txt: NO leads for this unit (all 8 findings are detector-invisible).
- Mathlib (pinned): no moser/hadwiger-nelson/unit-distance; SimpleGraph.chromaticNumber
  + chromaticNumber_eq_iff_colorable_not_colorable present (finding 007 bridge).
- Peers physlib/OSforGFF/gaussian-field/bochner: no overlap.
- Cross-refs verified to exist: Papers/proof-indigestion/, PhysProof/Util/AssertPureKernel.lean,
  PhysProof.lean:376 import. No fabricated paths.

## FINDINGS: 8 (2 major, 4 minor, 2 enhancement) — all in U18__audit.jsonl

## OPEN QUESTIONS
- Finding 001's replacement sorrys need a `.sorry-db` policy call: are the de Grey /
  hexagonal-tiling bounds "permanent-by-design" or build-queue items? The NARRATIVE
  calls the upper bound "an in-house build-queue item", which argues for tracked-open.
- Finding 003: choosing (a) EuclideanSpace restatement vs (b) bridge lemma is a
  taste call that touches the paper's Lean anchors (Proof Indigestion, Compiled).
