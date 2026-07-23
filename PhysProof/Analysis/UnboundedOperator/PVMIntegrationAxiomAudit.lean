/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: pvm_continuous_axiom_audit
label: Continuous-f route axiom certificate
phase: 1
difficulty: easy
blocks:
blockedBy: pvm_integration
desc: A build-gated certificate that the continuous-f bounded-functional-calculus chain in PVMIntegration is free of the weighted_stepFun_L2_convergence axiom. ST-A6's fail-closed witness.
relevance: ST-A6 retires weighted_stepFun_L2_convergence along the continuous-f route. The agreement-theorem bridge (s498) made the continuous-f *algebra* theorems silently inherit the axiom; session 573 re-proved them directly off the axiom-free continuous tendsto. This file pins that result mechanically: every continuous-f operator-algebra result is asserted free of the axiom, so a regression breaks the build instead of passing silently.
ref: PVMIntegration.lean, PhysProof/Util/AssertNotAxiom.lean
integrity: 100
findings: 0
contagion: 0
links:
  - Reed & Simon, Methods of Modern Mathematical Physics Vol. I, Ch. VII | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | source
---
# Continuous-f route axiom certificate (ST-A6)

A build-gated certificate that the continuous-f bounded functional calculus
is free of the `weighted_stepFun_L2_convergence` axiom.
-/

/- NARRATIVE
ST-A6 retires `weighted_stepFun_L2_convergence` along the *continuous-f route*:
for continuous `f`, the dyadic step approximations converge by Heine-Cantor
uniform continuity alone, with no Lebesgue-differentiation input. Session 498
built nine continuous-f "artifacts" but proved seven of them by *bridging*
through `integralBoundedContinuous_eq_integralBounded` — an agreement theorem
whose statement names the measurable `integralBounded`, which is the
axiom-backed object. `Lean.collectAxioms` follows that reference, so those
seven theorems silently re-acquired the very axiom the route was meant to
avoid: the "axiom-free" docstrings overclaimed.

Session 573 discovered this with the `assert_not_axiom` command (a
`collectAxioms`-based analogue of Mathlib's `assert_no_sorry`), then re-proved
the seven directly on the axiom-free continuous tendsto
(`integralBoundedContinuous_tendsto_stepApprox`) and limit uniqueness — the
same skeleton the measurable theorems use, but pointed at the Heine-Cantor
Cauchy lemma instead of the axiom. This file is the resulting fail-closed
certificate. Every assertion below is a compile error if the named
declaration ever transitively re-acquires `weighted_stepFun_L2_convergence`.

`integralBoundedContinuous_eq_integralBounded` is deliberately NOT asserted:
its conclusion equates the continuous CLM to the measurable `integralBounded`,
so it MUST carry the axiom. It is a bridge for callers who already hold the
measurable object, not a continuous-route result.
-/

/- PLAIN
Think of a factory conveyor with a scanner gate stamping each product "contains no peanuts." This file is the automated allergen check that re-runs every time the line moves: every certified item passes the gate with a green check, but if a peanut-containing ingredient ever sneaks back into the recipe, the whole line **halts** instead of shipping a false label. It guards one specific claim — that a particular way of doing the calculation never secretly leans on a shortcut assumption it claims to avoid — and deliberately leaves one honestly-labeled "does contain it" item flagged and untouched.
confidence: 77
breaks: The factory/allergen picture captures the fail-closed audit mechanism but not the actual math — projection-valued-measure integration, continuous functional calculus, and what the weighted_stepFun_L2_convergence axiom is — which the "peanut" stands in for opaquely.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="6" y1="58" x2="74" y2="58" stroke="var(--text2)"/>
  <circle cx="11" cy="62" r="3" stroke="var(--text2)"/>
  <circle cx="69" cy="62" r="3" stroke="var(--text2)"/>
  <path d="M26 58 L26 16 L54 16 L54 58" stroke="var(--text2)"/>
  <circle cx="40" cy="11" r="3" stroke="var(--red)"/>
  <line x1="28" y1="34" x2="52" y2="34" stroke="var(--green)" stroke-width="2.4"/>
  <rect x="33" y="42" width="14" height="12" rx="1.5" stroke="var(--green)"/>
  <polyline points="36 48 39 51 44 44" stroke="var(--green)" stroke-width="2.2"/>
  <rect x="9" y="43" width="12" height="11" rx="1.5" stroke="var(--amber)"/>
  <line x1="15" y1="46" x2="15" y2="50" stroke="var(--amber)" stroke-width="2.2"/>
  <circle cx="15" cy="52.5" r="0.7" fill="var(--amber)" stroke="var(--amber)"/>
</svg>
-/

import PhysProof.Analysis.UnboundedOperator.PVMIntegration
import PhysProof.Analysis.UnboundedOperator.StonesTheorem
import PhysProof.Util.AssertNotAxiom

open PhysProof ProjectionValuedMeasure

-- The two foundations: the axiom-free convergence and the CLM it builds.
assert_not_axiom stepApprox_convergence_continuous uses weighted_stepFun_L2_convergence
assert_not_axiom integralBoundedContinuous uses weighted_stepFun_L2_convergence

-- The bridge to the abstract operator and the convergence API (s573 direct proofs).
assert_not_axiom integralBoundedContinuous_eq_pvmIntegralOp uses weighted_stepFun_L2_convergence
assert_not_axiom integralBoundedContinuous_tendsto_stepApprox uses weighted_stepFun_L2_convergence

-- The continuous-f operator *-algebra: unit, sum, composition (= product),
-- adjoint, and zero — all re-proved off the axiom-free tendsto in s573.
assert_not_axiom integralBoundedContinuous_one uses weighted_stepFun_L2_convergence
assert_not_axiom integralBoundedContinuous_add uses weighted_stepFun_L2_convergence
assert_not_axiom integralBoundedContinuous_comp uses weighted_stepFun_L2_convergence
assert_not_axiom integralBoundedContinuous_adjoint uses weighted_stepFun_L2_convergence
assert_not_axiom integralBoundedContinuous_zero uses weighted_stepFun_L2_convergence

-- Sanity: the command actually fires. The agreement theorem genuinely DOES
-- depend on the axiom (its type names the measurable `integralBounded`), so
-- asserting the negation here would (correctly) fail the build. We instead
-- record its true status with `#print axioms` for the audit trail.
#print axioms integralBoundedContinuous_eq_integralBounded

-- ============================================================
-- Stage 1 of ST-A7 path-b (s729, META/st-a7-path-b-program-2026-07-23.md):
-- `spectralUnitaryOp` swapped its body from the measurable `integralBounded`
-- to the axiom-free `integralBoundedContinuous` (witness `expFun_continuous`),
-- and the five unitary-group algebra proofs were re-pointed onto the
-- continuous twins above. These pins certify that U(t)'s calculus no longer
-- rides `weighted_stepFun_L2_convergence`. The generator half of Stone's
-- theorem still statement-inherits the axiom via `Represents` — untouched,
-- and deliberately NOT asserted here (same policy as the agreement theorem).
assert_not_axiom expFun_continuous uses weighted_stepFun_L2_convergence
assert_not_axiom spectralUnitaryOp uses weighted_stepFun_L2_convergence
assert_not_axiom spectralUnitaryOp_inner_preserving uses weighted_stepFun_L2_convergence
assert_not_axiom spectralUnitaryOp_surjective uses weighted_stepFun_L2_convergence
assert_not_axiom spectralUnitaryGroup uses weighted_stepFun_L2_convergence
assert_not_axiom spectralUnitaryGroup_map_add uses weighted_stepFun_L2_convergence
assert_not_axiom spectralUnitaryGroup_map_zero uses weighted_stepFun_L2_convergence
-- `spectralUnitaryGroup_strong_continuity` closes axiom-free too: its proof
-- rides `integralBoundedContinuous_tendsto_stepApprox` + `tendsto_proj_Ico_to_id`
-- (both axiom-free) after the s729 re-plumbing, so it is pinned as well.
assert_not_axiom spectralUnitaryGroup_strong_continuity uses weighted_stepFun_L2_convergence

-- ============================================================
-- Stage 0 of ST-A7 path-b (META/st-a7-path-b-program-2026-07-23.md):
-- three axiom-free API lemmas on the continuous calculus — positivity of
-- the diagonal, operator-norm bound, and the windowed uniform bound (with
-- the window-localization helpers extracted from the private proof
-- `cauchySeq_stepApprox_fixed`). Prerequisites for the Stage-2 clamp
-- unbounded calculus. Each is proved off the axiom-free continuous
-- tendsto; these pins are the fail-closed certificate.
assert_not_axiom integralBoundedContinuous_re_inner_nonneg uses weighted_stepFun_L2_convergence
assert_not_axiom norm_integralBoundedContinuous_le uses weighted_stepFun_L2_convergence
assert_not_axiom norm_integralBoundedContinuous_apply_le uses weighted_stepFun_L2_convergence
assert_not_axiom proj_apply_eq_zero_of_disjoint uses weighted_stepFun_L2_convergence
assert_not_axiom proj_dyadic_cell_window_eq_zero uses weighted_stepFun_L2_convergence
assert_not_axiom norm_stepApprox_proj_window_le uses weighted_stepFun_L2_convergence
assert_not_axiom norm_integralBoundedContinuous_proj_window_le uses weighted_stepFun_L2_convergence
assert_not_axiom norm_integralBoundedContinuous_window_clamp_le uses weighted_stepFun_L2_convergence
