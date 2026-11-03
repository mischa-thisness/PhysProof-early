import PhysProof.Physics.Quantum.GridBellGapObstruction

/-!
# Quantitative separation from the opposite-corner Bell state

At fixed positive gap and bounded local-term norm, exact normalized eigenvectors
of local two-by-two grid Hamiltonians stay separated from the fixed
opposite-corner Bell state. The ordinary vector-norm distance is at least
`Δ / (2 * opNorm H + Δ)`, and hence at least `Δ / (16 * J + Δ)` when each
of the four onsite and four forward-edge terms has norm at most `J`.

The comparison uses the actual orthogonal Bell-minus partner and the equality
of its local energy with Bell-plus. The eigenvector equation is exact: there
is no claim about an approximate eigen-equation or a residual tolerance. The
constants are not asserted optimal, and the result is a finite-state norm
estimate, not an asymptotic family or a gapped area-law theorem.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators ComplexOrder
namespace PhysProof.GridQuantumState

/-- Normalized vector expectations vary by at most twice the global operator
norm times the vector distance. Hermiticity is not needed for this estimate. -/
theorem abs_expectation_sub_le_opNorm_mul_distance {L q : ℕ} (H : Operator L q)
    (u v : State L q) (hu : ‖u‖ = 1) (hv : ‖v‖ = 1) :
    |(inner ℂ u (asMap H u)).re - (inner ℂ v (asMap H v)).re| ≤
      2 * opNorm H * ‖u - v‖ := by
  have heq : inner ℂ u (asMap H u) - inner ℂ v (asMap H v) =
      inner ℂ (u - v) (asMap H u) + inner ℂ v (asMap H (u - v)) := by
    rw [map_sub, inner_sub_left, inner_sub_right]
    ring
  have hHu : ‖asMap H u‖ ≤ opNorm H := by
    simpa [opNorm, hu] using (asMap H).le_opNorm u
  have hdiff : ‖asMap H (u - v)‖ ≤ opNorm H * ‖u - v‖ :=
    (asMap H).le_opNorm _
  have hfirst : ‖inner ℂ (u - v) (asMap H u)‖ ≤ ‖u - v‖ * opNorm H :=
    (norm_inner_le_norm _ _).trans
      (mul_le_mul_of_nonneg_left hHu (norm_nonneg _))
  have hsecond : ‖inner ℂ v (asMap H (u - v))‖ ≤ opNorm H * ‖u - v‖ := by
    have h := norm_inner_le_norm (𝕜 := ℂ) v (asMap H (u - v))
    rw [hv, one_mul] at h
    exact h.trans hdiff
  calc
    _ = |(inner ℂ (u - v) (asMap H u) + inner ℂ v (asMap H (u - v))).re| := by
      rw [← Complex.sub_re, heq]
    _ ≤ ‖inner ℂ (u - v) (asMap H u) + inner ℂ v (asMap H (u - v))‖ :=
      Complex.abs_re_le_norm _
    _ ≤ ‖inner ℂ (u - v) (asMap H u)‖ + ‖inner ℂ v (asMap H (u - v))‖ :=
      norm_add_le _ _
    _ ≤ ‖u - v‖ * opNorm H + opNorm H * ‖u - v‖ := add_le_add hfirst hsecond
    _ = _ := by ring

/-- The fixed Bell-minus partner is orthogonal to the target, so any overlap
with it is controlled by distance to that target. No norm premise is needed. -/
theorem oppositeCornerBellMinus_overlap_le_distance (Ψ : State 2 2) :
    ‖inner ℂ Ψ oppositeCornerBellMinus‖ ≤ ‖Ψ - oppositeCornerBell‖ := by
  have hi : inner ℂ Ψ oppositeCornerBellMinus =
      inner ℂ (Ψ - oppositeCornerBell) oppositeCornerBellMinus := by
    rw [inner_sub_left, oppositeCornerBell_inner_minus, sub_zero]
  rw [hi]
  simpa [oppositeCornerBellMinus_norm] using
    norm_inner_le_norm (𝕜 := ℂ) (Ψ - oppositeCornerBell) oppositeCornerBellMinus

/-- The undivided separation estimate remains meaningful at zero gap. The
supplied vector is an exact eigenvector, approximating the fixed Bell target. -/
theorem oppositeCornerBell_gap_le_distance_mul {J E₀ Δ : ℝ}
    {hv : Vertex 2 → Operator 2 2} {he : Edge 2 → Operator 2 2}
    (hlocal : IsGridHamiltonian J hv he) (Ψ : State 2 2) (hΨ : ‖Ψ‖ = 1)
    (hΔ : 0 ≤ Δ)
    (heigen : asMap (Hamiltonian hv he) Ψ = (E₀ : ℂ) • Ψ)
    (hgap : FullSystemGap (Hamiltonian hv he) Ψ E₀ Δ) :
    Δ ≤ (2 * opNorm (Hamiltonian hv he) + Δ) * ‖Ψ - oppositeCornerBell‖ := by
  have henergy : (inner ℂ Ψ (asMap (Hamiltonian hv he) Ψ)).re = E₀ := by
    rw [heigen, inner_smul_right, inner_self_eq_norm_sq_to_K, hΨ]
    simp
  have hvariation := abs_expectation_sub_le_opNorm_mul_distance
    (Hamiltonian hv he) oppositeCornerBell Ψ oppositeCornerBell_norm hΨ
  rw [norm_sub_rev, henergy] at hvariation
  have hupper := (le_abs_self
    ((inner ℂ oppositeCornerBell (asMap (Hamiltonian hv he) oppositeCornerBell)).re - E₀)).trans
      hvariation
  have htest := hgap oppositeCornerBellMinus
  rw [oppositeCornerBellMinus_norm, ← oppositeCornerBell_expectation_eq_minus hlocal] at htest
  have hover := oppositeCornerBellMinus_overlap_le_distance Ψ
  have ho0 := norm_nonneg (inner ℂ Ψ oppositeCornerBellMinus)
  have hd0 := norm_nonneg (Ψ - oppositeCornerBell)
  have hsq : ‖inner ℂ Ψ oppositeCornerBellMinus‖ ^ 2 ≤ ‖Ψ - oppositeCornerBell‖ ^ 2 := by
    nlinarith
  have hmul := mul_le_mul_of_nonneg_left hsq hΔ
  have hquadratic : Δ * (1 - ‖Ψ - oppositeCornerBell‖ ^ 2) ≤
      2 * opNorm (Hamiltonian hv he) * ‖Ψ - oppositeCornerBell‖ := by
    norm_num at htest
    nlinarith
  have hM0 : 0 ≤ opNorm (Hamiltonian hv he) := norm_nonneg _
  rcases le_total ‖Ψ - oppositeCornerBell‖ 1 with hd1 | h1d
  · have hd2 : ‖Ψ - oppositeCornerBell‖ ^ 2 ≤ ‖Ψ - oppositeCornerBell‖ := by nlinarith
    have hscaled := mul_le_mul_of_nonneg_left hd2 hΔ
    nlinarith
  · have hscaled := mul_le_mul_of_nonneg_left h1d hΔ
    have hpositive := mul_nonneg (mul_nonneg (by norm_num : (0 : ℝ) ≤ 2) hM0) hd0
    nlinarith

/-- A positive gap yields an explicit lower bound on ordinary vector distance. -/
theorem oppositeCornerBell_distance_lower_bound {J E₀ Δ : ℝ}
    {hv : Vertex 2 → Operator 2 2} {he : Edge 2 → Operator 2 2}
    (hlocal : IsGridHamiltonian J hv he) (Ψ : State 2 2) (hΨ : ‖Ψ‖ = 1)
    (hΔ : 0 < Δ)
    (heigen : asMap (Hamiltonian hv he) Ψ = (E₀ : ℂ) • Ψ)
    (hgap : FullSystemGap (Hamiltonian hv he) Ψ E₀ Δ) :
    Δ / (2 * opNorm (Hamiltonian hv he) + Δ) ≤ ‖Ψ - oppositeCornerBell‖ := by
  have hM0 : 0 ≤ opNorm (Hamiltonian hv he) := norm_nonneg _
  have hden : 0 < 2 * opNorm (Hamiltonian hv he) + Δ := by positivity
  apply (div_le_iff₀ hden).2
  simpa [mul_comm] using oppositeCornerBell_gap_le_distance_mul hlocal Ψ hΨ hΔ.le heigen hgap

/-- There are four forward edges in the actual open two-by-two grid. -/
theorem card_edge_two : Fintype.card (Edge 2) = 4 := by
  classical
  change Fintype.card {e : Vertex 2 × Vertex 2 // ForwardAdjacent e.1 e.2} = 4
  rw [Fintype.card_subtype, Finset.card_filter]
  norm_num [ForwardAdjacent, Vertex, Fintype.sum_prod_type, Fin.sum_univ_two]

/-- Four onsite and four forward-edge terms bound the global operator norm. -/
theorem IsGridHamiltonian.opNorm_le_eight_mul {q : ℕ} {J : ℝ}
    {hv : Vertex 2 → Operator 2 q} {he : Edge 2 → Operator 2 q}
    (hlocal : IsGridHamiltonian J hv he) : opNorm (Hamiltonian hv he) ≤ 8 * J := by
  have hsite : opNorm (∑ v, hv v) ≤ 4 * J := by
    calc
      _ ≤ ∑ v, opNorm (hv v) := by simpa using opNorm_sum_le Finset.univ hv
      _ ≤ ∑ _v : Vertex 2, J := Finset.sum_le_sum (fun v _ => (hlocal.1 v).2)
      _ = _ := by norm_num [Vertex]
  have hedge : opNorm (∑ e, he e) ≤ 4 * J := by
    calc
      _ ≤ ∑ e, opNorm (he e) := by simpa using opNorm_sum_le Finset.univ he
      _ ≤ ∑ _e : Edge 2, J := Finset.sum_le_sum (fun e _ => (hlocal.2.1 e).2)
      _ = _ := by simp [card_edge_two]
  calc
    _ ≤ opNorm (∑ v, hv v) + opNorm (∑ e, he e) := by
      simp only [Hamiltonian, opNorm, asMap, map_add]
      exact norm_add_le _ _
    _ ≤ 4 * J + 4 * J := add_le_add hsite hedge
    _ = _ := by ring

/-- The local term bound gives a concrete denominator. Nonnegativity of `J`
follows from the actual onsite norm bound, so no extra sign premise is added. -/
theorem oppositeCornerBell_distance_lower_bound_of_grid {J E₀ Δ : ℝ}
    {hv : Vertex 2 → Operator 2 2} {he : Edge 2 → Operator 2 2}
    (hlocal : IsGridHamiltonian J hv he) (Ψ : State 2 2) (hΨ : ‖Ψ‖ = 1)
    (hΔ : 0 < Δ)
    (heigen : asMap (Hamiltonian hv he) Ψ = (E₀ : ℂ) • Ψ)
    (hgap : FullSystemGap (Hamiltonian hv he) Ψ E₀ Δ) :
    Δ / (16 * J + Δ) ≤ ‖Ψ - oppositeCornerBell‖ := by
  have hJ : 0 ≤ J := (norm_nonneg (asMap (hv (0, 0)))).trans (hlocal.1 (0, 0)).2
  have hden : 0 < 16 * J + Δ := by positivity
  apply (div_le_iff₀ hden).2
  calc
    Δ ≤ (2 * opNorm (Hamiltonian hv he) + Δ) * ‖Ψ - oppositeCornerBell‖ :=
      oppositeCornerBell_gap_le_distance_mul hlocal Ψ hΨ hΔ.le heigen hgap
    _ ≤ (16 * J + Δ) * ‖Ψ - oppositeCornerBell‖ :=
      mul_le_mul_of_nonneg_right (by linarith [hlocal.opNorm_le_eight_mul]) (norm_nonneg _)
    _ = _ := mul_comm _ _

-- Unit-gap models with local term bound two give the concrete constant 1/33.
example {E₀ : ℝ} {hv : Vertex 2 → Operator 2 2} {he : Edge 2 → Operator 2 2}
    (hlocal : IsGridHamiltonian 2 hv he) (Ψ : State 2 2) (hΨ : ‖Ψ‖ = 1)
    (heigen : asMap (Hamiltonian hv he) Ψ = (E₀ : ℂ) • Ψ)
    (hgap : FullSystemGap (Hamiltonian hv he) Ψ E₀ 1) :
    (1 : ℝ) / 33 ≤ ‖Ψ - oppositeCornerBell‖ := by
  have h := oppositeCornerBell_distance_lower_bound_of_grid
    hlocal Ψ hΨ (by norm_num : (0 : ℝ) < 1) heigen hgap
  norm_num at h
  exact h

-- The zero-gap endpoint permits distance zero; its undivided estimate still applies.
example : (0 : ℝ) ≤ (2 * opNorm (0 : Operator 2 2) + 0) *
    ‖oppositeCornerBell - oppositeCornerBell‖ := by
  have hlocal : IsGridHamiltonian 1
      (fun _ : Vertex 2 => (0 : Operator 2 2)) (fun _ => 0) := by
    refine ⟨fun _ => ⟨SupportedOn.zero _, ?_⟩, fun _ => ⟨SupportedOn.zero _, ?_⟩, ?_⟩
    · norm_num [opNorm, asMap]
    · norm_num [opNorm, asMap]
    · simp [Hamiltonian]
  have heigen : asMap (Hamiltonian (fun _ : Vertex 2 => (0 : Operator 2 2))
      (fun _ => 0)) oppositeCornerBell = (0 : ℂ) • oppositeCornerBell := by
    simp [Hamiltonian, asMap]
  have hgap : FullSystemGap (Hamiltonian (fun _ : Vertex 2 => (0 : Operator 2 2))
      (fun _ => 0)) oppositeCornerBell 0 0 := by
    intro ψ
    simp [Hamiltonian, asMap]
  have h := oppositeCornerBell_gap_le_distance_mul
    hlocal oppositeCornerBell oppositeCornerBell_norm (le_refl (0 : ℝ)) heigen hgap
  simp only [Hamiltonian, Finset.sum_const_zero, add_zero] at h
  simpa only [add_zero] using h

-- An actual adjacent Bell state has the required local unique ground and unit gap.
example : (1 : ℝ) / 33 ≤ ‖bellGridState - oppositeCornerBell‖ := by
  have hg := bellGrid_ground_gap
  have h := oppositeCornerBell_distance_lower_bound_of_grid hg.1
    bellGridState bellGridState_norm (by norm_num : (0 : ℝ) < 1) hg.2.1.2.1 hg.2.2
  norm_num at h
  exact h

#check abs_expectation_sub_le_opNorm_mul_distance
#check oppositeCornerBell_distance_lower_bound_of_grid
assert_pure_kernel abs_expectation_sub_le_opNorm_mul_distance
assert_pure_kernel oppositeCornerBellMinus_overlap_le_distance
assert_pure_kernel oppositeCornerBell_gap_le_distance_mul
assert_pure_kernel oppositeCornerBell_distance_lower_bound
assert_pure_kernel card_edge_two
assert_pure_kernel IsGridHamiltonian.opNorm_le_eight_mul
assert_pure_kernel oppositeCornerBell_distance_lower_bound_of_grid
#print axioms abs_expectation_sub_le_opNorm_mul_distance
#print axioms oppositeCornerBell_gap_le_distance_mul
#print axioms oppositeCornerBell_distance_lower_bound_of_grid
end PhysProof.GridQuantumState
