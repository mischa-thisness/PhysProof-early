# Session 405 — 2026-05-04

## Goal

Iter-4 of the autonomous loop. Continuing the L2 charter-compliance
audit started in iter-2 and continued in iter-3. Per iter-3 carry-
forward: Berry-Keating + Lie smoothness trio + `horizontalLift` ODE
pair + `pathVelocity` entries. ~6 axiom entries.

## What we proved

No new theorems. Documentation-only iteration (4th of the audit).

## What we updated

Six L2 retirement plans (covering 8 axiom names because two pairs
share comment blocks):

1. **`berry_keating_operator_existence_axiom`** — Riemann pillar
   headline, Layer 1 + 15:
   - `Targets/RiemannHypothesis.lean` (EXTEND, +~400 LOC):
     Hilbert-Polya operator existence (NOT eigenvalue identification);
     depends on stones_theorem_bijection_nontrivial discharge.

2. **`horizontalLift_ode_existence` + `horizontalLift_ode_uniqueness`**
   — Layer 7:
   - `Geometry/FiberBundle/HorizontalLiftPicard.lean` (NEW, ~500 LOC):
     smooth-manifold-with-corners Picard-Lindelöf. Prerequisite:
     TangentSpace ↔ SmoothManifoldWithCorners wiring (~600 LOC,
     shared with Lie smoothness retirement).

3. **`pathVelocity_coords` + `pathVelocity_const_coords`** — Layer 7:
   - `Geometry/FiberBundle/PathVelocityCoords.lean` (NEW, ~300 LOC):
     MFDeriv-based coordinate representation. Note: s398 retired
     `pathVelocity_const_coords` by trivial witness; the entry
     preserves the historical name for `#print axioms` continuity.

4. **`LieAlgValued1FormIsSmooth.placeholder` + 2Form +
   `LieGroupRepIsSmooth.placeholder`** — Layer 6 + 7:
   - `Geometry/Manifold/SmoothBundleValuedForms.lean` (NEW, ~1,200 LOC,
     3-phase refactor): bundle-valued differential forms with
     ContMDiff predicates. Phase 1 (TangentData ↔
     SmoothManifoldWithCorners) is shared with horizontalLift_ode_*
     and pathVelocity_coords retirement paths — that's a structural
     dependency hub.

Total iter-4 LOC commitment: ~2,400 LOC across 4 new files (with
~600 LOC TangentData wiring shared across 3 retirement paths).

## Cumulative audit progress

| Iter | Axioms updated | New files | Extensions | LOC |
|------|---------------:|----------:|-----------:|----:|
| 2    | 5              | 4         | 2          | ~1,650 |
| 3    | 6              | 5         | 2          | ~6,750 |
| 4    | 6              | 4         | 0          | ~2,400 |
| **Σ** | **17**        | **13**    | **4**      | **~10,800** |

17/30 = 57% coverage. 7/15 charter layers covered (L1·L2·L3·L6·L7·L9·L11·L12·L15
— wait, that's 9 listed: 1,2,3,6,7,9,11,12,15 = 9 layers). Let me
recount: actually the 7/15 figure was wrong. 9 of 15 layers now have
at least one committed in-house build target. Updated for the next
journal.

## Discoveries

- **Shared-file pattern**: `TangentData` ↔ `SmoothManifoldWithCorners`
  wiring is the single ~600 LOC piece that gates THREE retirement
  paths (`horizontalLift`, `pathVelocity`, Lie smoothness). The audit
  surfacing makes this dependency explicit — building this one
  piece cascades 8 axioms (3 + 2 + 3 + the 4 minor companions).
  This is exactly the "build-queue dependency bonus" iter-3's open
  questions anticipated.

## Calibration

Iter-4 took ~18 minutes (continuing the speed-up curve from iter-2's
25 → iter-3's 22 → iter-4's 18). The pattern is firmly in muscle
memory.

## Session audit

- `lake build PhysProof.Axioms.MathLibDebt`: clean (2546 jobs)
- No code changes, no axiom retirements
- Honest count unchanged (genuine 695, axiom 121)

## Literature

- Berry, M.V., Keating, J.P. (1999). H = xp and the Riemann zeros.
  In *Supersymmetry and Trace Formulae*, NATO ASI Series B, vol. 370,
  Plenum Press, pp. 355-367.
- Hilbert, D.; Pólya, G. (correspondence c. 1914). Spectral approach
  to the Riemann zeros — the Hilbert-Pólya conjecture.
- Picard, É. (1893). Sur l'application des méthodes d'approximations
  successives à l'étude de certaines équations différentielles
  ordinaires. *Journal de Mathématiques Pures et Appliquées* (4) 9.
- Lindelöf, E. (1894). Sur l'application de la méthode des
  approximations successives. *Comptes Rendus*, 118.
- Kobayashi, S., Nomizu, K. *Foundations of Differential Geometry*,
  Vol. I. Wiley-Interscience, 1963. §II.1 (connections), §II.5
  (curvature).
- Hall, B.C. *Lie Groups, Lie Algebras, and Representations*, 2nd ed.
  Springer, 2015. §3 (matrix Lie groups + smooth structure).

## In plain language
Picture a building inspector walking through a house where several unfinished sections are propped up by temporary IOU supports (the project's unproven axioms). This session raised no walls; instead the inspector wrote a detailed work order for six of those props — which materials to order and roughly how many boards each would take to swap the temporary support for a permanent one. Midway he noticed that pouring a single shared foundation slab would let three separate propped-up rooms be finished at once, so that one modest piece of groundwork unlocks far more than its size suggests. The session's output is exactly those work orders and that shared-slab realization — planning and estimates, not any actual construction.
Analogy confidence: 81/100

## Open questions

- After 17 axiom entries, the per-file LOC clusters are:
  - L1 (functional analysis): ~750 LOC (CourantFischer 200 + Stones
    250 + HilbertSchmidt 300; the operator-spectral cluster).
  - L7 (differential geometry): ~2,000 LOC (HorizontalLiftPicard
    500 + PathVelocityCoords 300 + SmoothBundleValuedForms 1,200,
    sharing TangentData wiring 600).
  - L9-L11-L12 (QFT proper): ~6,300 LOC (Wightman/HaagKastler/
    OS reconstruction).
  Layer 7 is the structural hub for the geometric-axiom retirements;
  Layer 11 is the structural hub for the QFT-axiom retirements.

- The remaining 13 L2 entries are: clebschGordan_equivariant_iso +
  margolus_levitin + courant_fischer_intermediate_k + a long tail
  of Lean kernel metatheory entries (5 IsDefEq* + typeCheck_sound) +
  weighted_stepFun_L2_convergence + symmetric/exterior power
  inner-product placeholders + 2 anti-extension axioms. The kernel-
  metatheory entries probably need a different framing (proved in
  Lean4Lean externally; PhysProof axiomatises). Those should get a
  "preserve as external-library bridge" entry rather than a build
  target.

## Strategic carry-forward

1. **Iter-5: kernel metatheory + Hilbert symmetric/exterior power
   placeholders.** Different framing needed for the Lean4Lean
   externals (preserve-as-bridge) and the SymPower / ExtPower
   inner-product placeholders (have actual short retirement paths
   in PhysProof's HilbertSymmetricPower / HilbertExteriorPower).

2. **Build the aggregator script.** `scripts/charter-debt-aggregate.py`
   that parses each `Charter (s397, in-house)` block and produces
   {file → axioms[]} JSON. Surfaces collision points (where
   multiple axioms target the same file) and total LOC commitment.

3. **After full L2 audit, sweep frontierResearchItems (L4) for
   charter compliance.** 58 L4 placeholders need either in-house
   build targets OR explicit "preserve as research-frontier"
   markers. The latter is project policy for many; the former
   for any that have moved from frontier to attackable.

## Loop status

Iter-4 closes with 6 audit entries committed. Build clean. Loop
continues per s397 charter; LAND remains informational.

## Reference

- Commits this session:
  - `a9395494` — mathlibDebtItems: charter-aligned plans for 6
    more axioms (iter-4)
- Honest-count delta: 0
- Sorry-db delta: 0
- Build state: clean
