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
through `integralBoundedContinuous_eq_integralBounded` (deleted s905) — an agreement theorem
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

`integralBoundedContinuous_eq_integralBounded` was deliberately NOT asserted:
its conclusion equated the continuous CLM to the measurable `integralBounded`,
so it HAD to carry the axiom. It was a bridge for callers who already held the
measurable object, not a continuous-route result. Deleted s905 (road-001
step C) with zero code consumers.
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
import PhysProof.Analysis.UnboundedOperator.ClampedIntegral
import PhysProof.Analysis.UnboundedOperator.StonesTheorem
import PhysProof.Analysis.UnboundedOperator.DiagonalRepresents
import PhysProof.Targets.RiemannHypothesis
import PhysProof.Util.AssertNotAxiom
import PhysProof.Util.AssertPureKernel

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

-- (The `#print axioms integralBoundedContinuous_eq_integralBounded` sanity probe
-- that sat here was removed with its subject at s905, road-001 step C. The
-- positive controls below still show the command fires.)

-- ============================================================
-- Stage 1 of ST-A7 path-b (s729, META/st-a7-path-b-program-2026-07-23.md):
-- `spectralUnitaryOp` swapped its body from the measurable `integralBounded`
-- to the axiom-free `integralBoundedContinuous` (witness `expFun_continuous`),
-- and the five unitary-group algebra proofs were re-pointed onto the
-- continuous twins above. These pins certify that U(t)'s calculus no longer
-- rides `weighted_stepFun_L2_convergence`. The generator half of Stone's
-- theorem statement-inherited the axiom via `Represents` until s905, when the
-- `Represents`-quantified sites were deleted (road-001 step A).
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

-- ============================================================
-- Stage 2 of ST-A7 path-b (s731, META/st-a7-path-b-program-2026-07-23.md):
-- the clamp-based unbounded functional calculus (ClampedIntegral.lean) —
-- an ADDITIVE parallel to the measurable integralUnbounded chain (deleted s905), with
-- every declaration certified free of BOTH kernel-refuted PVM axioms (.refuted-axioms.json):
--
--   (1) `weighted_stepFun_L2_convergence` — pinned with the ident-resolving
--       `assert_not_axiom` (the axiom is public);
--   (2) `integralBounded_indicatorBdd_tendsto_axiom` — declared PRIVATE in
--       PVMIntegration.lean, invisible to cross-module name resolution, so
--       it is pinned with the string-matching `assert_not_axiom_matching`
--       (exact-or-private-suffix match on the fully-qualified logical name).
--       DELETED s905 (road-001 step D) once its last consumer went with the
--       `integralUnbounded` bloc, so every (2)-pin below is now vacuously green
--       BY DESIGN — deletion, not rename (the s797 `spectral_theorem_axiom`
--       precedent). No positive control for (2) can exist any more.
--
-- POSITIVE CONTROL first, for (1): the measurable `integralBounded` is known to
-- carry it (definition → stepApprox_convergence → (1)). Until s905 the control
-- sat on `integralUnbounded` and covered (2) as well; that bloc was deleted at
-- road-001 step D. If this line ever fails, the axiom was renamed/retired and
-- every matching pin below must be re-audited — this is what keeps string pins
-- from rotting into vacuous truths.
assert_uses_axiom_matching integralBounded uses
  "PhysProof.ProjectionValuedMeasure.weighted_stepFun_L2_convergence"

-- Leg 1-2: the clamp symbol, its pointwise facts, the clamped integrals.
assert_not_axiom clampId uses weighted_stepFun_L2_convergence
assert_not_axiom_matching clampId uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_not_axiom clampId_continuous uses weighted_stepFun_L2_convergence
assert_not_axiom_matching clampId_continuous uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_not_axiom norm_clampId_le uses weighted_stepFun_L2_convergence
assert_not_axiom_matching norm_clampId_le uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_not_axiom clampId_bdd uses weighted_stepFun_L2_convergence
assert_not_axiom_matching clampId_bdd uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_not_axiom norm_clampId_le_abs uses weighted_stepFun_L2_convergence
assert_not_axiom_matching norm_clampId_le_abs uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_not_axiom clampId_of_abs_le uses weighted_stepFun_L2_convergence
assert_not_axiom_matching clampId_of_abs_le uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_not_axiom clampId_conj_mul_re_nonneg uses weighted_stepFun_L2_convergence
assert_not_axiom_matching clampId_conj_mul_re_nonneg uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_not_axiom clampId_normSq_le_conj_mul_re uses weighted_stepFun_L2_convergence
assert_not_axiom_matching clampId_normSq_le_conj_mul_re uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_not_axiom clampId_conj_mul_sub_re_nonneg uses weighted_stepFun_L2_convergence
assert_not_axiom_matching clampId_conj_mul_sub_re_nonneg uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_not_axiom clampIntegral uses weighted_stepFun_L2_convergence
assert_not_axiom_matching clampIntegral uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"

-- Leg 3: the Cauchy leg (surviving-Pythagoras inequality route).
assert_not_axiom norm_sq_le_re_inner_clampIntegral uses weighted_stepFun_L2_convergence
assert_not_axiom_matching norm_sq_le_re_inner_clampIntegral uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_not_axiom norm_clampIntegral_mono uses weighted_stepFun_L2_convergence
assert_not_axiom_matching norm_clampIntegral_mono uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_not_axiom cauchySeq_clampIntegrals uses weighted_stepFun_L2_convergence
assert_not_axiom_matching cauchySeq_clampIntegrals uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"

-- Leg 4: the clamp domain and the replacement (window-projection) density
-- leg — the step where the measurable route pays axiom (2) and the clamp
-- route provably does not.
assert_not_axiom clampDomain uses weighted_stepFun_L2_convergence
assert_not_axiom_matching clampDomain uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_not_axiom proj_window_mem_clampDomain uses weighted_stepFun_L2_convergence
assert_not_axiom_matching proj_window_mem_clampDomain uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_not_axiom clampDomain_dense uses weighted_stepFun_L2_convergence
assert_not_axiom_matching clampDomain_dense uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"

-- Leg 5: the unbounded operator and its public characterizations.
assert_not_axiom clampLinearMap uses weighted_stepFun_L2_convergence
assert_not_axiom_matching clampLinearMap uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_not_axiom clampedIntegralUnbounded uses weighted_stepFun_L2_convergence
assert_not_axiom_matching clampedIntegralUnbounded uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_not_axiom mem_clampDomain_iff uses weighted_stepFun_L2_convergence
assert_not_axiom_matching mem_clampDomain_iff uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"
assert_not_axiom clampedIntegralUnbounded_apply_eq_of_tendsto uses weighted_stepFun_L2_convergence
assert_not_axiom_matching clampedIntegralUnbounded_apply_eq_of_tendsto uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"

-- ============================================================
-- Stage 3 of ST-A7 path-b (s732, META/st-a7-path-b-program-2026-07-23.md):
-- the Berry-Keating endgame — Nelson-only at s732, PURE KERNEL since s808
-- (see the positive-control note below). `RepresentsC` (the clamp-calculus
-- sibling of `SpectralMeasure.Represents`, deleted s905), the diagonal domain-equality /
-- value-agreement legs, the first `RepresentsC` instance, and the BK
-- witness restatement — every link dual-pinned against BOTH PVM
-- kernel-refuted axioms. The measurable `Represents` chain kept both axioms
-- BY STATEMENT (its predicate named `integralUnbounded`; deleted s905); these pins
-- certify the parallel chain never re-acquires them.

-- The clamp-deficit pointwise bound (Stage-3 division-form deficit engine).
assert_not_axiom norm_sub_clampId_le_abs uses weighted_stepFun_L2_convergence
assert_not_axiom_matching norm_sub_clampId_le_abs uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"

-- The predicate itself: statement-clean of both axioms (the design goal —
-- `Represents` could not be pinned this way, its statement carried them; deleted s905).
assert_not_axiom SpectralMeasure.RepresentsC uses weighted_stepFun_L2_convergence
assert_not_axiom_matching SpectralMeasure.RepresentsC uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"

-- The diagonal evaluation lemma (axiom-free continuous tie instance).
assert_not_axiom UnboundedOperator.clampIntegral_diagPVM uses weighted_stepFun_L2_convergence
assert_not_axiom_matching UnboundedOperator.clampIntegral_diagPVM uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"

-- The domain-equality leg: maxDomain = clampDomain on the diagonal.
assert_not_axiom UnboundedOperator.diagOpMax_domain_eq_clampedIntegralUnbounded_domain uses
  weighted_stepFun_L2_convergence
assert_not_axiom_matching UnboundedOperator.diagOpMax_domain_eq_clampedIntegralUnbounded_domain uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"

-- The value-agreement leg: clamped integrals converge to the maximal action.
assert_not_axiom UnboundedOperator.tendsto_clampIntegrals_diagOpMax uses
  weighted_stepFun_L2_convergence
assert_not_axiom_matching UnboundedOperator.tendsto_clampIntegrals_diagOpMax uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"

-- The first RepresentsC instance: the constructive diagonal bridge.
assert_not_axiom UnboundedOperator.diagPVM_representsC_diagOpMax uses
  weighted_stepFun_L2_convergence
assert_not_axiom_matching UnboundedOperator.diagPVM_representsC_diagOpMax uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"

-- The endgame: the Berry-Keating witness statement, free of BOTH PVM axioms.
assert_not_axiom RiemannHypothesis.diagonalBKSpectralMeasure_representsC uses
  weighted_stepFun_L2_convergence
assert_not_axiom_matching RiemannHypothesis.diagonalBKSpectralMeasure_representsC uses
  "PhysProof.ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom"

-- THE ABOVE FIRED, AS DESIGNED (s808). The line here used to be a POSITIVE
-- CONTROL asserting Nelson PRESENCE, with the standing note: "If Nelson is
-- ever retired from `diagOpMax_isSelfAdjoint`, this line fails and the endgame
-- claim upgrades to 'kernel set only' — update the docstrings when it fires."
--
-- It fired. s808 proved `diagOpMax_isSelfAdjoint` by the direct Riesz route
-- (`diagOpMax_isSelfAdjoint_direct`, DiagonalOperatorMaximal.lean): symmetry
-- plus `D(D_max*) ⊆ D(D_max)`, the latter read off one coordinate at a time
-- against the basis vectors. No analytic vectors, no essential
-- self-adjointness, no Nelson. So the Berry-Keating endgame closure is now the
-- kernel set ONLY, and the assertion is inverted to match the fact: Nelson is
-- ABSENT, and `assert_pure_kernel` states the stronger claim directly.
--
-- Keeping the inverted pin (rather than deleting the line) is the point: it
-- fails again if anything re-introduces an axiom on this chain.
assert_not_axiom_matching RiemannHypothesis.diagonalBKSpectralMeasure_representsC uses
  "PhysProof.UnboundedOperator.nelson_analytic_vector_ess_self_adjoint_axiom"
assert_pure_kernel RiemannHypothesis.diagonalBKSpectralMeasure_representsC

-- RETIRED s888: the POSITIVE CONTROL pair on the measurable twin
-- (`assert_uses_axiom_matching RiemannHypothesis.diagonalBKSpectralMeasure_represents
-- uses …` for both PVM axioms) is GONE because the twin it pinned is gone —
-- deleted with the DiagonalRepresents measurable bloc under
-- prop-2026-08-12-009 (the predicate swap). This is the pin's designed end
-- state: it existed to state, machine-checked, WHY `RepresentsC` exists;
-- with the measurable statement deleted there is nothing left to contrast
-- against, and the `assert_pure_kernel` line above carries the surviving
-- claim directly.
