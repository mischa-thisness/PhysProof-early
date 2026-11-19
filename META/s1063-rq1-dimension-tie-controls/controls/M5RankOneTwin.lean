import «META».«s1063-rq1-dimension-tie-controls».DynkinDimensionTie

/-! **TWIN of M5 (must compile).** The same script as `M5RankOnlySU3.lean` at rank 1, where
A₁ is the only type (`B`, `C`, `D` start at ranks 2, 3, 4). -/

namespace PhysProof.S1063RQ1.Controls
open PhysProof PhysProof.S1063RQ1

set_option linter.unusedTactic false in
set_option linter.unreachableTactic false in
theorem twin_rank_picks_A1 (τ : DynkinType) (h : τ.rank = 1) :
    τ = .A 1 le_rfl := by
  cases τ with
  | A n hn => simp only [DynkinType.rank] at h; subst h; (try rfl); (try omega)
  | B n hn => simp only [DynkinType.rank] at h; subst h; (try rfl); (try omega)
  | C n hn => simp only [DynkinType.rank] at h; subst h; (try rfl); (try omega)
  | D n hn => simp only [DynkinType.rank] at h; subst h; (try rfl); (try omega)
  | E₆ => (try rfl); (try simp [DynkinType.rank] at h)
  | E₇ => (try rfl); (try simp [DynkinType.rank] at h)
  | E₈ => (try rfl); (try simp [DynkinType.rank] at h)
  | F₄ => (try rfl); (try simp [DynkinType.rank] at h)
  | G₂ => (try rfl); (try simp [DynkinType.rank] at h)

#print axioms twin_rank_picks_A1

end PhysProof.S1063RQ1.Controls
