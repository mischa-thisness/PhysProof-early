import PhysProof.Physics.QFT.FreeField.FreeScalarFiniteTubeGeometry

/-!
# Exact conditional incompatibility for finite-tube approximation

The coefficient error is controlled by one forward vacuum image. A fixed
operator-norm bound in the thin-tube approximation would therefore conflict
with the original uniform positive-rate bounded-region majorant for an actual
nonzero separated coefficient. That approximation remains an explicit unproved
premise. No timelike-envelope theorem or unconditional HK refutation is claimed.
-/

noncomputable section
open Set Filter
open scoped Topology
namespace PhysProof.FreeScalarFiniteTubeCovarianceReduction
open BoseFockSpace FreeScalarVacuumAlgebraNet FreeScalarNormControlledApproximation
open FreeScalarUniformCovarianceTransfer FreeScalarFiniteTubeGeometry
open FreeScalarCompactLocalMode FreeScalarSeparatedCovarianceNonzero

variable (m : ℝ) (hm : 0 < m)

/-- The actual vector-state covariance needs only the right operator's forward
vacuum image; the coefficient is the explicit constant two. -/
theorem covariance_error_le (A B D : Op m hm) :
    ‖vacuumCovariance m hm A B - vacuumCovariance m hm A D‖ ≤
      2 * ‖A‖ * ‖(B - D) (vacuum (OneParticleSpace m hm))‖ := by
  let Ω : ScalarFockSpace m hm := vacuum (OneParticleSpace m hm)
  let E := (B - D) Ω
  have hΩ : ‖Ω‖ = 1 := vacuum_norm _
  have hA : ‖A Ω‖ ≤ ‖A‖ := by simpa only [hΩ, mul_one] using A.le_opNorm Ω
  have hAs : ‖star A Ω‖ ≤ ‖A‖ := by
    simpa only [norm_star, hΩ, mul_one] using (star A).le_opNorm Ω
  have he : vacuumCovariance m hm A B - vacuumCovariance m hm A D =
      inner ℂ (star A Ω) E - inner ℂ Ω (A Ω) * inner ℂ Ω E := by
    have hsub (x y z : ScalarFockSpace m hm) :
        inner ℂ x (y - z) = inner ℂ x y - inner ℂ x z := inner_sub_right x y z
    simp only [vacuumCovariance_eq_inner_star, E, ContinuousLinearMap.sub_apply, Ω]
    rw [hsub, hsub (vacuum (OneParticleSpace m hm))]
    ring
  have hleft : ‖inner ℂ (star A Ω) E‖ ≤ ‖A‖ * ‖E‖ :=
    (norm_inner_le_norm _ _).trans (mul_le_mul_of_nonneg_right hAs (norm_nonneg _))
  have hmean : ‖inner ℂ Ω (A Ω)‖ ≤ ‖A‖ := by
    exact (norm_inner_le_norm _ _).trans (by simpa only [hΩ, one_mul] using hA)
  have hright : ‖inner ℂ Ω E‖ ≤ ‖E‖ := by
    simpa only [hΩ, one_mul] using! norm_inner_le_norm Ω E
  rw [he]
  calc
    _ ≤ ‖inner ℂ (star A Ω) E‖ + ‖inner ℂ Ω (A Ω) * inner ℂ Ω E‖ := norm_sub_le _ _
    _ = ‖inner ℂ (star A Ω) E‖ + ‖inner ℂ Ω (A Ω)‖ * ‖inner ℂ Ω E‖ := by rw [norm_mul]
    _ ≤ ‖A‖ * ‖E‖ + ‖A‖ * ‖E‖ := add_le_add hleft
      (mul_le_mul hmean hright (norm_nonneg _) (norm_nonneg _))
    _ = _ := by dsimp only [E, Ω]; ring

/-- An explicit open obligation, not an axiom: one fixed finite norm bound works
for every tube index and every forward-vacuum approximation tolerance. -/
def TubeVacuumApproximation (D : Op m hm) (K : ℝ) : Prop :=
  ∀ n : ℕ, ∀ ε : ℝ, 0 < ε →
    ∃ Dn : regionAlgebra m hm (tubeSequence n), ‖(Dn : Op m hm)‖ ≤ K ∧
      ‖((Dn : Op m hm) - D) (vacuum (OneParticleSpace m hm))‖ < ε

/-- This is an incompatibility between distinct properties. The actual fixed-K
approximation is explicitly assumed and is not asserted by this theorem. -/
theorem no_bounded_estimate_of_tube_approximation
    (A : regionAlgebra m hm box) (D : regionAlgebra m hm separatedBox)
    (hne : vacuumCovariance m hm A D ≠ 0) (K : ℝ) (hK : 0 ≤ K)
    (happrox : TubeVacuumApproximation m hm D K)
    (Δ C : ℝ) (hΔ : 0 < Δ) (hC : 0 ≤ C) :
    ¬ BoundedCovarianceEstimate m hm Δ C := by
  intro hbounded
  have happ (n : ℕ) := happrox n ((1 : ℝ) / (n + 1)) (by positivity)
  choose Dn hDn hclose using happ
  have heps : Tendsto (fun n : ℕ => (1 : ℝ) / (n + 1)) atTop (𝓝 0) :=
    tendsto_one_div_add_atTop_nhds_zero_nat
  have hlimit : Tendsto (fun n => vacuumCovariance m hm A (Dn n)) atTop
      (𝓝 (vacuumCovariance m hm A D)) := by
    apply Metric.tendsto_nhds.mpr
    intro ε hε
    have ht : Tendsto (fun n : ℕ => 2 * ‖(A : Op m hm)‖ * ((1 : ℝ) / (n + 1)))
        atTop (𝓝 0) := by simpa only [mul_zero] using heps.const_mul (2 * ‖(A : Op m hm)‖)
    filter_upwards [Metric.tendsto_nhds.mp ht ε hε] with n hn
    rw [dist_eq_norm]
    have hb := covariance_error_le m hm A (Dn n) D
    have hh : ‖vacuumCovariance m hm A (Dn n) - vacuumCovariance m hm A D‖ ≤
        2 * ‖(A : Op m hm)‖ * ((1 : ℝ) / (n + 1)) :=
      hb.trans (mul_le_mul_of_nonneg_left (hclose n).le (by positivity))
    have hn' : 2 * ‖(A : Op m hm)‖ * ((1 : ℝ) / (n + 1)) < ε := by
      simpa only [Real.dist_eq, sub_zero, abs_of_nonneg (by positivity :
        0 ≤ 2 * ‖(A : Op m hm)‖ * ((1 : ℝ) / (n + 1)))] using hn
    exact hh.trans_lt hn'
  have hb (n : ℕ) : ‖vacuumCovariance m hm A (Dn n)‖ ≤
      C * ‖(A : Op m hm)‖ * K * Real.exp (-Δ * separation n) := by
    have hn : 8 ≤ (n : ℝ) + 8 := by have := Nat.cast_nonneg (α := ℝ) n; linarith
    have hh := hbounded box (tubeSequence n) box_bounded (tube_bounded hn)
      A (Dn n) (tube_locality hn) (separation n) (separation_pos n) (sequence_separation n)
    exact hh.trans (by gcongr; exact hDn n)
  have hzero : Tendsto (fun n => vacuumCovariance m hm A (Dn n)) atTop (𝓝 0) :=
    squeeze_zero_norm hb (by simpa only [abs_of_nonneg hK, mul_zero] using
      (rate_tendsto_zero hΔ).const_mul (C * ‖(A : Op m hm)‖ * |K|))
  exact hne (tendsto_nhds_unique hlimit hzero)

/-- The zero operator has exact zero approximants, but no nonzero covariance.
This control cannot discharge the approximation premise for the nonzero witness. -/
theorem zero_approximation_control : TubeVacuumApproximation m hm 0 0 := by
  intro n ε hε
  refine ⟨0, ?_, ?_⟩
  · change ‖(0 : Op m hm)‖ ≤ 0
    simp
  · change ‖((0 : Op m hm) - 0) (vacuum (OneParticleSpace m hm))‖ < ε
    rw [sub_self]
    change ‖(0 : ScalarFockSpace m hm)‖ < ε
    simpa using hε

/-- Exact approximation of zero coexists with zero covariance, in contrast to
 the genuinely nonzero actual pair in the following theorem. -/
theorem zero_control (A : Op m hm) :
    TubeVacuumApproximation m hm 0 0 ∧ vacuumCovariance m hm A 0 = 0 :=
  ⟨zero_approximation_control m hm,
    (FreeScalarUniformCovarianceTransfer.zero_covariance_control m hm A).2⟩

/-- The nonzero pair is earned in the actual fixed separated box algebras.
Only its tube approximation remains conditional in the incompatibility conclusion. -/
theorem actual_pair_incompatibility_control :
    ∃ A : regionAlgebra m hm box, ∃ D : regionAlgebra m hm separatedBox,
      vacuumCovariance m hm A D ≠ 0 ∧
      ∀ K : ℝ, 0 ≤ K → TubeVacuumApproximation m hm D K →
        ∀ Δ C : ℝ, 0 < Δ → 0 ≤ C → ¬ BoundedCovarianceEstimate m hm Δ C := by
  obtain ⟨C, _, _, _, x, hx, D, he, _, hne⟩ := separated_box_nonzero_control m hm
  have hn : vacuumCovariance m hm (star C) D ≠ 0 := by
    simpa only [vacuumCovariance_eq_public, FreeScalarSubregionClustering.localCovariance] using! hne
  exact ⟨star C, D, hn, fun K hK happ Δ C₀ hΔ hC =>
    no_bounded_estimate_of_tube_approximation m hm (star C) D hn K hK happ Δ C₀ hΔ hC⟩

#check covariance_error_le
#check TubeVacuumApproximation
#check actual_pair_incompatibility_control
assert_pure_kernel covariance_error_le
assert_pure_kernel TubeVacuumApproximation
assert_pure_kernel no_bounded_estimate_of_tube_approximation
assert_pure_kernel zero_approximation_control
assert_pure_kernel zero_control
assert_pure_kernel actual_pair_incompatibility_control
#print axioms covariance_error_le
#print axioms no_bounded_estimate_of_tube_approximation
#print axioms zero_approximation_control
#print axioms zero_control
#print axioms actual_pair_incompatibility_control
end PhysProof.FreeScalarFiniteTubeCovarianceReduction
