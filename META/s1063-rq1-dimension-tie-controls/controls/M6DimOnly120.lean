import «META».«s1063-rq1-dimension-tie-controls».DynkinDimensionTie

/-! **MUTANT M6 (must fail).** "Dimension picks the type at SU(11)": `τ.dim = 120 → τ = A₁₀`.
False (`dim_120_not_unique`): `dim D₈ = 8 · 15 = 120`. The script is the one that proves
`eq_A1_of_dim_three`, `eq_A2_of_dim_eight` and `eq_E8_of_dim_248` in the main file; it must
leave exactly the case `D 8` open, as an unsolved `DynkinType.D 8 ⋯ = DynkinType.A 10 ⋯`.
Twin: `M6DimEightTwin.lean` (same script at dimension 8, compiles). -/

namespace PhysProof.S1063RQ1.Controls
open PhysProof PhysProof.S1063RQ1

set_option linter.unusedTactic false in
set_option linter.unreachableTactic false in
theorem mutant_dim_picks_A10 (τ : DynkinType) (h : τ.dim = 120) :
    τ = .A 10 (by norm_num) := by
  cases τ with
  | A n hn =>
    simp only [DynkinType.dim] at h
    have hb : n ≤ 20 := by nlinarith
    interval_cases n <;> (try rfl) <;> (try omega)
  | B n hn =>
    simp only [DynkinType.dim] at h
    have hb : n ≤ 20 := by nlinarith
    interval_cases n <;> (try rfl) <;> (try omega)
  | C n hn =>
    simp only [DynkinType.dim] at h
    have hb : n ≤ 20 := by nlinarith
    interval_cases n <;> (try rfl) <;> (try omega)
  | D n hn =>
    simp only [DynkinType.dim] at h
    have h2 : n * (n + 3) ≤ n * (2 * n - 1) := Nat.mul_le_mul_left n (by omega)
    have hb : n ≤ 20 := by nlinarith
    interval_cases n <;> (try rfl) <;> (try omega)
  | E₆ => (try rfl); (try simp [DynkinType.dim] at h)
  | E₇ => (try rfl); (try simp [DynkinType.dim] at h)
  | E₈ => (try rfl); (try simp [DynkinType.dim] at h)
  | F₄ => (try rfl); (try simp [DynkinType.dim] at h)
  | G₂ => (try rfl); (try simp [DynkinType.dim] at h)

end PhysProof.S1063RQ1.Controls
