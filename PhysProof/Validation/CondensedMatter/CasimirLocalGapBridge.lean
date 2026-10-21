/- @dashboard
id: casimir_local_gap_bridge
label: Inverse-cube nonlinear confinement control
domain: validation
phase: 10
difficulty: hard
blocks:
blockedBy: torsional_local_potential
desc: Constructs moving singular-force dynamics on a positive gap and rejects center-only curvature.
relevance: The local theorem has populated nonlinear witnesses without any smooth contact extension.
ref: Decca et al. (2003), ideal sphere-plane force shape
url: https://arxiv.org/html/quant-ph/0306136v2
-/

/- PLAIN
A force that grows sharply near contact still admits a safe, moving solution
when the separation stays positive. The explicit energy budget certifies one
such case. Another positive-gap example shows that curvature measured only
at the center can underestimate the force error across an excursion.
confidence: 90
breaks: Synthetic rational controls of a supplied ideal force; no calibration or escape claim.
-/

import PhysProof.Physics.CondensedMatter.TorsionalLocalPotential

/-!
These constants are synthetic rational units. The ideal inverse-cube shape is
motivated by the sphere-plane source model, not identified with the material
response or pressure. A positive minimum gap excludes contact even though Lean
assigns a totalized value there. Old observations and global-C² statements are
unchanged. No period, global lifetime, fitted frequency or escape is inferred.
-/

set_option autoImplicit false
noncomputable section
namespace PhysProof.CasimirLocalGapBridge
open Set TorsionalResonance TorsionalFiniteMotion TorsionalEnergy TorsionalPotentialError
open TorsionalLocalPotential

lemma local_uniform : UniformCurvature (inverseCube 1) 1 2 (1/5) 1 := by
  have h := inverseCube_uniform 1 1 2 (1/5) (by norm_num)
  refine ⟨by norm_num,fun d hd => (h.2 d hd).trans ?_⟩
  norm_num [inverseCubeCurvature]

lemma local_stiffness : stiffness (51/16) 1 (deriv (inverseCube 1) 2) = 3 := by
  rw [(inverseCube_derivative 1 2 (by norm_num)).deriv]
  norm_num [stiffness]

/-- Explicit positive gap and actual upper/lower energy certificate. -/
theorem populated_local_criterion :
    (0 : ℝ) < 2-|1| *(1/5) ∧
    BarrierCriterion 1 3 1 1 (1/5) (1/10) (1/10) ∧
    (1 : ℝ)*(1/10)^2/2 + 3*(1/10)^2/2 + budget 1 1 (1/10) = 121/6000 ∧
    3*(1/5 : ℝ)^2/2 - budget 1 1 (1/5) = 22/375 := by
  norm_num [BarrierCriterion,budget]

/-- A moving inverse-cube solution is constructed and its energy and confinement are derived. -/
theorem certified_inverse_cube_solution :
    ∃ ε > 0, ∃ q v : ℝ → ℝ, q 0 = 1/10 ∧ v 0 = 1/10 ∧
      ∀ t ∈ Ioo (-ε) ε, q t ∈ GapDomain 1 2 ∧
        Dynamics 1 (51/16) 1 2 (inverseCube 1) q v t ∧
        energy 1 (51/16) 1 2 (inverseCube 1) (q t) (v t) =
          energy 1 (51/16) 1 2 (inverseCube 1) (1/10) (1/10) ∧ |q t| < 1/5 := by
  exact TorsionalLocalPotential.exists_confined_trajectory (inverseCube 1)
    1 (51/16) 1 2 (1/5) 1 (1/10) (1/10) (by norm_num)
    (inverseCube_regular 1) local_uniform populated_local_criterion.1
    (by rw [local_stiffness]; exact populated_local_criterion.2.1)

/-- Positive separation alone does not turn center curvature into a slab bound. -/
theorem center_curvature_fails :
    (0 : ℝ) < 1+(-1/2) ∧
    |deriv (deriv (inverseCube 1)) 1| = 12 ∧
    |forceRemainder (inverseCube 1) 1 (-1/2)| = 11/2 ∧
    ¬ |forceRemainder (inverseCube 1) 1 (-1/2)| ≤ 12*(-1/2 : ℝ)^2/2 := by
  have hd := (inverseCube_derivative 1 1 (by norm_num)).deriv
  have hdd := inverseCube_second 1 1 (by norm_num)
  norm_num [forceRemainder,hd,hdd,inverseCube]

/-- The totalized algebraic value at contact is explicitly outside the physical domain. -/
theorem contact_excluded : inverseCube 1 0 = 0 ∧ ¬ (2 : ℝ) ∈ GapDomain 1 2 := by
  norm_num [inverseCube,GapDomain]

/-- The derived inverse-cube derivative and local energy budget satisfy the
barrier criterion at equilibrium separation 2. -/
theorem casimir_inverse_cube_barrier_matches_derived :
    BarrierCriterion 1 3 1 1 (1/5) (1/10) (1/10) ∧
    stiffness (51/16) 1 (deriv (inverseCube 1) 2) = 3 :=
  ⟨populated_local_criterion.2.1, local_stiffness⟩

/-- The local Picard-Lindelöf and potential-barrier derivation produces a
confined positive-gap trajectory for the singular inverse-cube force. -/
theorem casimir_inverse_cube_confinement_matches_derived :
    ∃ ε > 0, ∃ q v : ℝ → ℝ, q 0 = 1/10 ∧ v 0 = 1/10 ∧
      ∀ t ∈ Ioo (-ε) ε, q t ∈ GapDomain 1 2 ∧
        Dynamics 1 (51/16) 1 2 (inverseCube 1) q v t ∧ |q t| < 1/5 := by
  obtain ⟨ε, hε, q, v, hq, hv, hd⟩ := certified_inverse_cube_solution
  exact ⟨ε, hε, q, v, hq, hv, fun t ht => ⟨(hd t ht).1, (hd t ht).2.1, (hd t ht).2.2.2⟩⟩

/-- At the initial state `(q₀, v₀) = (1/10, 1/10)`, the exact inverse-cube mechanical energy lies
strictly below both potential barriers at `±1/5`, with certified upper energy bound `121/6000`
and lower barrier bound `22/375`. -/
theorem cas_loc_w7_energy_below_potential_barriers_matches_derived :
    energy 1 (51/16) 1 2 (inverseCube 1) (1/10) (1/10) <
      potential (51/16) 1 2 (inverseCube 1) (-(1/5)) ∧
    energy 1 (51/16) 1 2 (inverseCube 1) (1/10) (1/10) <
      potential (51/16) 1 2 (inverseCube 1) (1/5) ∧
    (1 : ℝ)*(1/10)^2/2 + 3*(1/10)^2/2 + budget 1 1 (1/10) = 121/6000 ∧
    3*(1/5 : ℝ)^2/2 - budget 1 1 (1/5) = 22/375 := by
  have hb := actual_barriers (inverseCube 1) 1 (51/16) 1 2 (1/5) 1 (1/10) (1/10)
    (inverseCube_regular 1) local_uniform populated_local_criterion.1
    (by rw [local_stiffness]; exact populated_local_criterion.2.1)
  exact ⟨hb.1, hb.2, populated_local_criterion.2.2.1, populated_local_criterion.2.2.2⟩

/-- The cubic potential-error bound at `q = 1/10` confines the deviation from the harmonic
approximation `3/200` within `1/6000`, whereas center-only curvature at `z = 1, h = -1/2`
underestimates the actual force remainder `11/2`. -/
theorem cas_loc_w7_potential_error_and_center_curvature_matches_derived :
    |potential (51/16) 1 2 (inverseCube 1) (1/10) - (3 / 200 : ℝ)| ≤ 1 / 6000 ∧
    |forceRemainder (inverseCube 1) 1 (-1/2)| = 11 / 2 ∧
    ¬ |forceRemainder (inverseCube 1) 1 (-1/2)| ≤ 12 * (-1/2 : ℝ)^2 / 2 := by
  have hp := potential_error_bound (inverseCube 1) (51/16) 1 2 (1/5) 1 (1/10)
    (inverseCube_regular 1) local_uniform populated_local_criterion.1 (by norm_num)
  rw [local_stiffness] at hp
  have h1 : (3 : ℝ) * (1 / 10) ^ 2 / 2 = 3 / 200 := by norm_num
  have h2 : budget 1 1 (1 / 10) = 1 / 6000 := by norm_num [budget]
  rw [h1, h2] at hp
  exact ⟨hp, center_curvature_fails.2.2.1, center_curvature_fails.2.2.2⟩

#check certified_inverse_cube_solution
#check center_curvature_fails
#check casimir_inverse_cube_barrier_matches_derived
#check casimir_inverse_cube_confinement_matches_derived
#check cas_loc_w7_energy_below_potential_barriers_matches_derived
#check cas_loc_w7_potential_error_and_center_curvature_matches_derived
assert_pure_kernel populated_local_criterion
assert_pure_kernel certified_inverse_cube_solution
assert_pure_kernel center_curvature_fails
assert_pure_kernel contact_excluded
assert_pure_kernel casimir_inverse_cube_barrier_matches_derived
assert_pure_kernel casimir_inverse_cube_confinement_matches_derived
assert_pure_kernel cas_loc_w7_energy_below_potential_barriers_matches_derived
assert_pure_kernel cas_loc_w7_potential_error_and_center_curvature_matches_derived

end PhysProof.CasimirLocalGapBridge
