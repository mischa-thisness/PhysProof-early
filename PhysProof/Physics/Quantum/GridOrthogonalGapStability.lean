import PhysProof.Physics.Quantum.GridBellGapStability

/-!
# Gap separation from a target with an orthogonal equal-energy partner

For a normalized target and an actual normalized orthogonal partner with the
same real energy expectation, an exact normalized eigenvector satisfying the
full-system gap inequality has a quantitative vector-distance lower bound.
The expectation variation estimate is reused from `GridBellGapStability`.

This helper does not assert that arbitrary targets possess such partners.
Its callers must construct them and prove their energy equality. The norm is
ordinary vector distance; no residual, trace-distance or entropy-continuity
estimate is supplied, and the constants are not asserted optimal.
-/
set_option autoImplicit false
noncomputable section
namespace PhysProof.GridQuantumState

variable {L q : ℕ}

private theorem orthogonal_overlap_le_distance (Ω Ξ Ψ : State L q)
    (hΞ : ‖Ξ‖ = 1) (horth : inner ℂ Ω Ξ = 0) :
    ‖inner ℂ Ψ Ξ‖ ≤ ‖Ψ - Ω‖ := by
  simpa only [inner_sub_left, horth, sub_zero, hΞ, mul_one] using
    norm_inner_le_norm (𝕜 := ℂ) (Ψ - Ω) Ξ

/-- An undivided separation estimate, valid also at the zero-gap endpoint.
The comparison vector is an exact eigenvector; the partner's equal energy is
a separate geometric or operator fact to be established by the caller. -/
theorem gap_le_distance_mul_of_orthogonal_equal_energy {E₀ Δ : ℝ}
    (H : Operator L q) (Ω Ξ Ψ : State L q)
    (hΩ : ‖Ω‖ = 1) (hΞ : ‖Ξ‖ = 1) (hΨ : ‖Ψ‖ = 1)
    (horth : inner ℂ Ω Ξ = 0)
    (hequal : (inner ℂ Ω (asMap H Ω)).re = (inner ℂ Ξ (asMap H Ξ)).re)
    (hΔ : 0 ≤ Δ) (heigen : asMap H Ψ = (E₀ : ℂ) • Ψ)
    (hgap : FullSystemGap H Ψ E₀ Δ) :
    Δ ≤ (2 * opNorm H + Δ) * ‖Ψ - Ω‖ := by
  have henergy : (inner ℂ Ψ (asMap H Ψ)).re = E₀ := by
    rw [heigen, inner_smul_right, inner_self_eq_norm_sq_to_K, hΨ]
    simp
  have hvariation := abs_expectation_sub_le_opNorm_mul_distance H Ω Ψ hΩ hΨ
  rw [norm_sub_rev, henergy] at hvariation
  have hupper := (le_abs_self ((inner ℂ Ω (asMap H Ω)).re - E₀)).trans hvariation
  have htest := hgap Ξ
  rw [hΞ, ← hequal] at htest
  have hover := orthogonal_overlap_le_distance Ω Ξ Ψ hΞ horth
  have ho0 := norm_nonneg (inner ℂ Ψ Ξ)
  have hd0 := norm_nonneg (Ψ - Ω)
  have hsq : ‖inner ℂ Ψ Ξ‖ ^ 2 ≤ ‖Ψ - Ω‖ ^ 2 := by nlinarith
  have hmul := mul_le_mul_of_nonneg_left hsq hΔ
  have hquadratic : Δ * (1 - ‖Ψ - Ω‖ ^ 2) ≤ 2 * opNorm H * ‖Ψ - Ω‖ := by
    norm_num at htest
    nlinarith
  have hM0 : 0 ≤ opNorm H := norm_nonneg _
  rcases le_total ‖Ψ - Ω‖ 1 with hd1 | h1d
  · have hd2 : ‖Ψ - Ω‖ ^ 2 ≤ ‖Ψ - Ω‖ := by nlinarith
    have hscaled := mul_le_mul_of_nonneg_left hd2 hΔ
    nlinarith
  · have hscaled := mul_le_mul_of_nonneg_left h1d hΔ
    have hpositive := mul_nonneg (mul_nonneg (by norm_num : (0 : ℝ) ≤ 2) hM0) hd0
    nlinarith

/-- Positive gap makes the denominator positive and yields an explicit error floor. -/
theorem distance_lower_bound_of_orthogonal_equal_energy {E₀ Δ : ℝ}
    (H : Operator L q) (Ω Ξ Ψ : State L q)
    (hΩ : ‖Ω‖ = 1) (hΞ : ‖Ξ‖ = 1) (hΨ : ‖Ψ‖ = 1)
    (horth : inner ℂ Ω Ξ = 0)
    (hequal : (inner ℂ Ω (asMap H Ω)).re = (inner ℂ Ξ (asMap H Ξ)).re)
    (hΔ : 0 < Δ) (heigen : asMap H Ψ = (E₀ : ℂ) • Ψ)
    (hgap : FullSystemGap H Ψ E₀ Δ) :
    Δ / (2 * opNorm H + Δ) ≤ ‖Ψ - Ω‖ := by
  have hM0 : 0 ≤ opNorm H := norm_nonneg _
  have hden : 0 < 2 * opNorm H + Δ := by positivity
  apply (div_le_iff₀ hden).2
  simpa [mul_comm] using gap_le_distance_mul_of_orthogonal_equal_energy H Ω Ξ Ψ
    hΩ hΞ hΨ horth hequal hΔ.le heigen hgap

-- An existing adjacent Bell ground state instantiates the generic helper with
-- the actual opposite-corner target and its proved orthogonal equal-energy partner.
example : (1 : ℝ) / (2 * opNorm (Hamiltonian bellOnsite bellInteraction) + 1) ≤
    ‖bellGridState - oppositeCornerBell‖ := by
  have hg := bellGrid_ground_gap
  exact distance_lower_bound_of_orthogonal_equal_energy
    (Hamiltonian bellOnsite bellInteraction) oppositeCornerBell oppositeCornerBellMinus
    bellGridState oppositeCornerBell_norm oppositeCornerBellMinus_norm bellGridState_norm
    oppositeCornerBell_inner_minus (oppositeCornerBell_expectation_eq_minus hg.1)
    (by norm_num) hg.2.1.2.1 hg.2.2

#check gap_le_distance_mul_of_orthogonal_equal_energy
#check distance_lower_bound_of_orthogonal_equal_energy
assert_pure_kernel gap_le_distance_mul_of_orthogonal_equal_energy
assert_pure_kernel distance_lower_bound_of_orthogonal_equal_energy
#print axioms gap_le_distance_mul_of_orthogonal_equal_energy
end PhysProof.GridQuantumState
