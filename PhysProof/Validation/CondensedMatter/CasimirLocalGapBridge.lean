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

/-- At equilibrium separation `z = 2`, the ideal sphere-plane force `inverseCube 1`
has value `-1/8`, gradient `3/16`, second derivative `-3/8`, and worst-case slab
curvature `inverseCubeCurvature 1 (2 - |1| * (1/5)) = 12500/19683` bounding the
potential error at `q = 1/10`. -/
theorem cas_loc_w1_inverse_cube_derivatives_and_curvature_matches_derived :
    inverseCube 1 2 = -1 / 8 ∧
    deriv (inverseCube 1) 2 = 3 / 16 ∧
    deriv (deriv (inverseCube 1)) 2 = -3 / 8 ∧
    inverseCubeCurvature 1 (2 - |1| * (1 / 5)) = 12500 / 19683 ∧
    |potential (51 / 16) 1 2 (inverseCube 1) (1 / 10) -
      stiffness (51 / 16) 1 (3 * 1 / 2 ^ 4) * (1 / 10) ^ 2 / 2| ≤
      2 * |1| * |1| ^ 3 * |1 / 10| ^ 3 / (2 - |1| * (1 / 5)) ^ 5 := by
  have hd := (inverseCube_derivative 1 2 (by norm_num)).deriv
  have hdd := inverseCube_second 1 2 (by norm_num)
  have hpe := inverseCube_potential_error 1 (51 / 16) 1 2 (1 / 5) (1 / 10)
    (by norm_num) (by norm_num)
  exact ⟨by norm_num [inverseCube], by linarith, by linarith,
    by norm_num [inverseCubeCurvature], hpe⟩

/-- At both excursion endpoints `q = ±1/5`, the inverse-cube potential is enclosed
in `[22/375, 46/750]`, while the initial energy at `(1/10, 1/10)` is bounded above
by `121/6000` with positive barrier safety margin `77/2000`. -/
theorem cas_loc_w1_barrier_endpoint_enclosure_matches_derived :
    potential (51 / 16) 1 2 (inverseCube 1) (1 / 5) ∈
      Set.Icc (22 / 375 : ℝ) (46 / 750) ∧
    potential (51 / 16) 1 2 (inverseCube 1) (-(1 / 5)) ∈
      Set.Icc (22 / 375 : ℝ) (46 / 750) ∧
    energy 1 (51 / 16) 1 2 (inverseCube 1) (1 / 10) (1 / 10) ≤ 121 / 6000 ∧
    (22 / 375 : ℝ) - 121 / 6000 = 77 / 2000 := by
  have hp_pos := abs_le.mp (potential_error_bound (inverseCube 1) (51 / 16) 1 2 (1 / 5) 1 (1 / 5)
    (inverseCube_regular 1) local_uniform populated_local_criterion.1 (by norm_num))
  have hp_neg := abs_le.mp (potential_error_bound (inverseCube 1) (51 / 16) 1 2 (1 / 5) 1 (-(1 / 5))
    (inverseCube_regular 1) local_uniform populated_local_criterion.1 (by norm_num))
  have hp_init := (abs_le.mp (potential_error_bound (inverseCube 1) (51 / 16) 1 2 (1 / 5) 1 (1 / 10)
    (inverseCube_regular 1) local_uniform populated_local_criterion.1 (by norm_num))).2
  rw [local_stiffness] at hp_pos hp_neg hp_init
  have hb1 : budget 1 1 (1 / 5) = 1 / 750 := by norm_num [budget]
  have hb2 : budget 1 1 (-(1 / 5)) = 1 / 750 := by norm_num [budget]
  have hb3 : budget 1 1 (1 / 10) = 1 / 6000 := by norm_num [budget]
  rw [hb1] at hp_pos
  rw [hb2] at hp_neg
  rw [hb3] at hp_init
  refine ⟨⟨by linarith [hp_pos.1], by linarith [hp_pos.2]⟩,
    ⟨by linarith [hp_neg.1], by linarith [hp_neg.2]⟩, ?_, by norm_num⟩
  unfold energy
  linarith

/-- Session 991 Wave 13: The Casimir inverse-cube force `F(d) = γ / d³` satisfies
    exact Euler homogeneity identities `d · F'(d) = -3 · F(d)` and
    `d² · F''(d) = 12 · F(d)` for every positive separation `d > 0`, while the
    slab curvature majorant `inverseCubeCurvature 1 (9/5) = 2500 / 3969` exceeds
    the equilibrium curvature `|F''(2)| = 3/8` by the exact fifth-power amplification
    ratio `(10 / 9)^5 = 100000 / 59049` and lies in `[3/5, 2/3]`. -/
theorem cas_loc_s991_inverse_cube_euler_homogeneity_and_slab_ratio_matches_derived :
    (∀ γ d : ℝ, 0 < d →
      d * deriv (inverseCube γ) d = -3 * inverseCube γ d ∧
      d ^ 2 * deriv (deriv (inverseCube γ)) d = 12 * inverseCube γ d) ∧
    inverseCubeCurvature 1 (9 / 5) / |deriv (deriv (inverseCube 1)) 2| = (10 / 9 : ℝ) ^ 5 ∧
    inverseCubeCurvature 1 (9 / 5) ∈ Set.Icc (3 / 5 : ℝ) (2 / 3) := by
  refine ⟨?_, ?_, ?_⟩
  · intro γ d hd
    have hne : d ≠ 0 := ne_of_gt hd
    have hd1 : deriv (inverseCube γ) d = 3 * γ / d ^ 4 := (inverseCube_derivative γ d hne).deriv
    have hd2 : deriv (deriv (inverseCube γ)) d = -12 * γ / d ^ 5 := inverseCube_second γ d hd
    rw [hd1, hd2, inverseCube]
    constructor
    · field_simp [hne]
    · field_simp [hne]
  · have hc2 : deriv (deriv (inverseCube 1)) 2 = (-3 / 8 : ℝ) := by
      have h2 := inverseCube_second 1 2 (by norm_num)
      linarith
    rw [hc2, inverseCubeCurvature]
    norm_num
  · rw [inverseCubeCurvature]
    constructor <;> norm_num

/-- Session 991 Wave 13: Tightening the local slab radius to `δ = 1/5` around `g = 2`
    yields slab curvature `inverseCubeCurvature 1 (2 - 1/5) = 12500 / 19683`, so at
    displacement `x = 1/10` the cubic Taylor remainder of the nonlinear Casimir
    potential is bounded by `budget (inverseCubeCurvature 1 (2 - 1/5)) 1 (1/10) = 25 / 236196`,
    enclosing `potential (51/16) 1 2 (inverseCube 1) (1/10)` within
    `[3/200 - 25/236196, 3/200 + 25/236196]` strictly tighter than `budget 1 1 (1/10) = 1/6000`. -/
theorem cas_loc_s991_sharp_slab_budget_and_potential_enclosure_matches_derived :
    budget (inverseCubeCurvature 1 (2 - 1 / 5)) 1 (1 / 10) = (25 / 236196 : ℝ) ∧
    |potential (51 / 16) 1 2 (inverseCube 1) (1 / 10) - 3 / 200| ≤ 25 / 236196 ∧
    potential (51 / 16) 1 2 (inverseCube 1) (1 / 10) ∈
      Set.Icc (3 / 200 - 25 / 236196 : ℝ) (3 / 200 + 25 / 236196) ∧
    (25 / 236196 : ℝ) < budget 1 1 (1 / 10) := by
  have hbud : budget (inverseCubeCurvature 1 (2 - 1 / 5)) 1 (1 / 10) = (25 / 236196 : ℝ) := by
    norm_num [budget, inverseCubeCurvature]
  have herr := inverseCube_potential_error 1 (51 / 16) 1 2 (1 / 5) (1 / 10)
    (by norm_num) (by norm_num)
  have hlin : stiffness (51 / 16) 1 (3 * 1 / 2 ^ 4) * (1 / 10) ^ 2 / 2 = (3 / 200 : ℝ) := by
    norm_num [stiffness]
  have hrhs : 2 * |(1 : ℝ)| * |(1 : ℝ)| ^ 3 * |1 / 10| ^ 3 / (2 - |1| * (1 / 5)) ^ 5 =
      (25 / 236196 : ℝ) := by
    norm_num
  rw [hlin, hrhs] at herr
  have hbounds := abs_le.mp herr
  refine ⟨hbud, herr, ⟨by linarith [hbounds.1], by linarith [hbounds.2]⟩, ?_⟩
  norm_num [budget]

#check certified_inverse_cube_solution
#check center_curvature_fails
#check casimir_inverse_cube_barrier_matches_derived
#check casimir_inverse_cube_confinement_matches_derived
#check cas_loc_w7_energy_below_potential_barriers_matches_derived
#check cas_loc_w7_potential_error_and_center_curvature_matches_derived
#check cas_loc_w1_inverse_cube_derivatives_and_curvature_matches_derived
#check cas_loc_w1_barrier_endpoint_enclosure_matches_derived
#check cas_loc_s991_inverse_cube_euler_homogeneity_and_slab_ratio_matches_derived
#check cas_loc_s991_sharp_slab_budget_and_potential_enclosure_matches_derived
assert_pure_kernel populated_local_criterion
assert_pure_kernel certified_inverse_cube_solution
assert_pure_kernel center_curvature_fails
assert_pure_kernel contact_excluded
assert_pure_kernel casimir_inverse_cube_barrier_matches_derived
assert_pure_kernel casimir_inverse_cube_confinement_matches_derived
assert_pure_kernel cas_loc_w7_energy_below_potential_barriers_matches_derived
assert_pure_kernel cas_loc_w7_potential_error_and_center_curvature_matches_derived
assert_pure_kernel cas_loc_w1_inverse_cube_derivatives_and_curvature_matches_derived
assert_pure_kernel cas_loc_w1_barrier_endpoint_enclosure_matches_derived
assert_pure_kernel cas_loc_s991_inverse_cube_euler_homogeneity_and_slab_ratio_matches_derived
assert_pure_kernel cas_loc_s991_sharp_slab_budget_and_potential_enclosure_matches_derived

end PhysProof.CasimirLocalGapBridge
