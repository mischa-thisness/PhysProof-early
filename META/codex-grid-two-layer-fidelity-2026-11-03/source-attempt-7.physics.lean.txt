import PhysProof.Physics.Quantum.GridOrthogonalGapStability

/-!
# Infidelity forced by an orthogonal equal-energy partner

For a Hermitian operator, a normalized target with a normalized orthogonal
partner of equal energy cannot have arbitrarily high overlap with an exact
normalized eigenvector at fixed positive full-system gap and bounded operator
norm. The bound concerns squared overlap, so it is insensitive to global phase.
A squared-distance consequence holds for every complex multiple of the target.

The caller must construct the partner and prove equal energy. These results do
not construct a partner for an arbitrary target, estimate eigenvector residuals,
or assert optimal constants.
-/
set_option autoImplicit false
noncomputable section
namespace PhysProof.GridQuantumState

variable {L q : ℕ}

private theorem projection_residual_norm (u v : State L q) (hu : ‖u‖ = 1) :
    ‖v - (inner ℂ u v) • u‖ ^ 2 = ‖v‖ ^ 2 - ‖inner ℂ u v‖ ^ 2 := by
  have hcross : RCLike.re (inner ℂ v ((inner ℂ u v) • u)) =
      ‖inner ℂ u v‖ ^ 2 := by
    rw [inner_smul_right, show inner ℂ v u = starRingEnd ℂ (inner ℂ u v) from
      (inner_conj_symm v u).symm, RCLike.mul_conj]
    norm_cast
  rw [norm_sub_sq (𝕜 := ℂ), hcross, norm_smul, hu]
  ring

private theorem orthogonal_two_overlap_le (Ω Ξ Ψ : State L q)
    (hΩ : ‖Ω‖ = 1) (hΞ : ‖Ξ‖ = 1) (hΨ : ‖Ψ‖ = 1)
    (horth : inner ℂ Ω Ξ = 0) :
    ‖inner ℂ Ψ Ω‖ ^ 2 + ‖inner ℂ Ψ Ξ‖ ^ 2 ≤ 1 := by
  have hcs := norm_inner_le_norm (𝕜 := ℂ) (Ψ - (inner ℂ Ω Ψ) • Ω) Ξ
  simp only [inner_sub_left, inner_smul_left, horth, mul_zero, sub_zero, hΞ,
    mul_one] at hcs
  have hr := projection_residual_norm Ω Ψ hΩ
  rw [hΨ, norm_inner_symm Ω Ψ] at hr
  nlinarith [norm_nonneg (inner ℂ Ψ Ξ), norm_nonneg (Ψ - (inner ℂ Ω Ψ) • Ω)]

private theorem expectation_le_opNorm_mul_sq (H : Operator L q) (v : State L q) :
    (inner ℂ v (asMap H v)).re ≤ opNorm H * ‖v‖ ^ 2 := by
  calc
    _ ≤ ‖inner ℂ v (asMap H v)‖ := Complex.re_le_norm _
    _ ≤ ‖v‖ * ‖asMap H v‖ := norm_inner_le_norm _ _
    _ ≤ ‖v‖ * (opNorm H * ‖v‖) :=
      mul_le_mul_of_nonneg_left ((asMap H).le_opNorm v) (norm_nonneg _)
    _ = _ := by ring

private theorem eigen_energy_excess_le {E₀ : ℝ} (H : Operator L q)
    (hH : H.IsHermitian) (Ω Ψ : State L q) (hΩ : ‖Ω‖ = 1) (hΨ : ‖Ψ‖ = 1)
    (heigen : asMap H Ψ = (E₀ : ℂ) • Ψ) :
    (inner ℂ Ω (asMap H Ω)).re - E₀ ≤
      2 * opNorm H * (1 - ‖inner ℂ Ψ Ω‖ ^ 2) := by
  let a := inner ℂ Ψ Ω
  let r := Ω - a • Ψ
  have hsym : (asMap H).toLinearMap.IsSymmetric := by
    simpa only [asMap, Matrix.coe_toEuclideanCLM_eq_toEuclideanLin] using
      (Matrix.isSymmetric_toEuclideanLin_iff.mpr hH)
  have hconj : inner ℂ Ω Ψ = starRingEnd ℂ a := (inner_conj_symm Ω Ψ).symm
  have hself : inner ℂ Ψ (asMap H Ψ) = (E₀ : ℂ) := by
    rw [heigen, inner_smul_right, inner_self_eq_norm_sq_to_K, hΨ]
    simp
  have hleft : inner ℂ Ω (asMap H Ψ) = (E₀ : ℂ) * starRingEnd ℂ a := by
    rw [heigen, inner_smul_right, hconj]
  have hright : inner ℂ Ψ (asMap H Ω) = (E₀ : ℂ) * a := by
    rw [← hsym.apply_clm Ψ Ω, heigen, inner_smul_left, Complex.conj_ofReal]
  have hrenergy : inner ℂ r (asMap H r) =
      inner ℂ Ω (asMap H Ω) - (E₀ : ℂ) * (‖a‖ : ℂ) ^ 2 := by
    dsimp [r]
    simp only [map_sub, map_smul, inner_sub_left, inner_sub_right,
      inner_smul_left, inner_smul_right, hleft, hright, hself]
    calc
      _ = inner ℂ Ω (asMap H Ω) - (E₀ : ℂ) * (starRingEnd ℂ a * a) := by ring
      _ = _ := by
        have ha : starRingEnd ℂ a * a = (‖a‖ : ℂ) ^ 2 := by
          exact Complex.conj_mul' a
        rw [ha]
  have hrnorm : ‖r‖ ^ 2 = 1 - ‖a‖ ^ 2 := by
    simpa only [r, a, hΩ, one_pow] using projection_residual_norm Ψ Ω hΨ
  have hrenergy_re := congrArg Complex.re hrenergy
  simp only [← Complex.ofReal_pow, ← Complex.ofReal_mul, Complex.sub_re,
    Complex.ofReal_re] at hrenergy_re
  have heigennorm := (asMap H).le_opNorm Ψ
  rw [heigen, norm_smul, hΨ, mul_one, mul_one, Complex.norm_real, Real.norm_eq_abs] at heigennorm
  change |E₀| ≤ opNorm H at heigennorm
  have hlower : -opNorm H ≤ E₀ := by linarith [neg_abs_le E₀]
  have hres0 : 0 ≤ 1 - ‖a‖ ^ 2 := by rw [← hrnorm]; positivity
  have hscaled := mul_nonneg (by linarith : 0 ≤ opNorm H + E₀) hres0
  have hupper := expectation_le_opNorm_mul_sq H r
  rw [hrnorm] at hupper
  change (inner ℂ Ω (asMap H Ω)).re - E₀ ≤ 2 * opNorm H * (1 - ‖a‖ ^ 2)
  nlinarith

/-- Squared overlap with an exact eigenvector is limited by the gap and norm.
This undivided form includes the zero-gap endpoint. -/
theorem gap_mul_overlap_sq_le_of_orthogonal_equal_energy {E₀ Δ : ℝ}
    (H : Operator L q) (hH : H.IsHermitian) (Ω Ξ Ψ : State L q)
    (hΩ : ‖Ω‖ = 1) (hΞ : ‖Ξ‖ = 1) (hΨ : ‖Ψ‖ = 1)
    (horth : inner ℂ Ω Ξ = 0)
    (hequal : (inner ℂ Ω (asMap H Ω)).re = (inner ℂ Ξ (asMap H Ξ)).re)
    (hΔ : 0 ≤ Δ) (heigen : asMap H Ψ = (E₀ : ℂ) • Ψ)
    (hgap : FullSystemGap H Ψ E₀ Δ) :
    Δ * ‖inner ℂ Ψ Ω‖ ^ 2 ≤ 2 * opNorm H * (1 - ‖inner ℂ Ψ Ω‖ ^ 2) := by
  have hb := orthogonal_two_overlap_le Ω Ξ Ψ hΩ hΞ hΨ horth
  have hscaled := mul_le_mul_of_nonneg_left hb hΔ
  have hg := hgap Ξ
  rw [hΞ, ← hequal] at hg
  have he := eigen_energy_excess_le H hH Ω Ψ hΩ hΨ heigen
  norm_num only [one_pow, mul_one] at hg
  nlinarith

/-- Positive gap gives a phase-insensitive lower bound on infidelity. -/
theorem infidelity_lower_bound_of_orthogonal_equal_energy {E₀ Δ : ℝ}
    (H : Operator L q) (hH : H.IsHermitian) (Ω Ξ Ψ : State L q)
    (hΩ : ‖Ω‖ = 1) (hΞ : ‖Ξ‖ = 1) (hΨ : ‖Ψ‖ = 1)
    (horth : inner ℂ Ω Ξ = 0)
    (hequal : (inner ℂ Ω (asMap H Ω)).re = (inner ℂ Ξ (asMap H Ξ)).re)
    (hΔ : 0 < Δ) (heigen : asMap H Ψ = (E₀ : ℂ) • Ψ)
    (hgap : FullSystemGap H Ψ E₀ Δ) :
    Δ / (2 * opNorm H + Δ) ≤ 1 - ‖inner ℂ Ψ Ω‖ ^ 2 := by
  have hM : 0 ≤ opNorm H := norm_nonneg _
  apply (div_le_iff₀ (by positivity : 0 < 2 * opNorm H + Δ)).2
  have h := gap_mul_overlap_sq_le_of_orthogonal_equal_energy H hH Ω Ξ Ψ hΩ hΞ hΨ
    horth hequal hΔ.le heigen hgap
  nlinarith

private theorem infidelity_le_sq_distance_smul (Ω Ψ : State L q)
    (hΩ : ‖Ω‖ = 1) (hΨ : ‖Ψ‖ = 1) (z : ℂ) :
    1 - ‖inner ℂ Ψ Ω‖ ^ 2 ≤ ‖Ψ - z • Ω‖ ^ 2 := by
  have hc : (inner ℂ Ψ (z • Ω)).re ≤ ‖z‖ * ‖inner ℂ Ψ Ω‖ := by
    rw [inner_smul_right]
    simpa only [norm_mul] using Complex.re_le_norm (z * inner ℂ Ψ Ω)
  rw [norm_sub_sq (𝕜 := ℂ), norm_smul, hΩ, hΨ, one_pow]
  change 1 - ‖inner ℂ Ψ Ω‖ ^ 2 ≤ 1 - 2 * (inner ℂ Ψ (z • Ω)).re + (‖z‖ * 1) ^ 2
  nlinarith [sq_nonneg (‖z‖ - ‖inner ℂ Ψ Ω‖)]

/-- Every complex multiple obeys the squared-distance floor. In particular this
holds for every unit global phase, without choosing or minimizing over phases. -/
theorem sq_distance_smul_lower_bound_of_orthogonal_equal_energy {E₀ Δ : ℝ}
    (H : Operator L q) (hH : H.IsHermitian) (Ω Ξ Ψ : State L q)
    (hΩ : ‖Ω‖ = 1) (hΞ : ‖Ξ‖ = 1) (hΨ : ‖Ψ‖ = 1)
    (horth : inner ℂ Ω Ξ = 0)
    (hequal : (inner ℂ Ω (asMap H Ω)).re = (inner ℂ Ξ (asMap H Ξ)).re)
    (hΔ : 0 < Δ) (heigen : asMap H Ψ = (E₀ : ℂ) • Ψ)
    (hgap : FullSystemGap H Ψ E₀ Δ) (z : ℂ) :
    Δ / (2 * opNorm H + Δ) ≤ ‖Ψ - z • Ω‖ ^ 2 :=
  (infidelity_lower_bound_of_orthogonal_equal_energy H hH Ω Ξ Ψ hΩ hΞ hΨ
    horth hequal hΔ heigen hgap).trans (infidelity_le_sq_distance_smul Ω Ψ hΩ hΨ z)

#check gap_mul_overlap_sq_le_of_orthogonal_equal_energy
#check infidelity_lower_bound_of_orthogonal_equal_energy
#check sq_distance_smul_lower_bound_of_orthogonal_equal_energy
assert_pure_kernel gap_mul_overlap_sq_le_of_orthogonal_equal_energy
assert_pure_kernel infidelity_lower_bound_of_orthogonal_equal_energy
assert_pure_kernel sq_distance_smul_lower_bound_of_orthogonal_equal_energy
#print axioms gap_mul_overlap_sq_le_of_orthogonal_equal_energy
end PhysProof.GridQuantumState
