import «META».«s1063-rq1-dimension-tie-controls».DynkinDimensionTie

/-! **TWIN of M6 (must compile).** The same script as `M6DimOnly120.lean` at dimension 8 (the
SU(3) value), where A₂ is the only type. -/

namespace PhysProof.S1063RQ1.Controls
open PhysProof PhysProof.S1063RQ1

set_option linter.unusedTactic false in
set_option linter.unreachableTactic false in
theorem twin_dim_picks_A2 (τ : DynkinType) (h : τ.dim = 8) :
    τ = .A 2 (by norm_num) := by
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

#print axioms twin_dim_picks_A2

end PhysProof.S1063RQ1.Controls
