import «META».«s1063-rq1-dimension-tie-controls».DynkinDimensionTie

/-! **MUTANT M5 (must fail).** "A rank-only tie picks A₂ at SU(3)": `τ.rank = 2 → τ = A₂`.
False (`rank_two_not_unique`, `rank_two_B2`): the script must leave the `B 2` and `G₂` cases
open, each as an unsolved `… = DynkinType.A 2 ⋯`. The dimension tie does pick A₂
(`eq_A2_of_dim_eight`). Twin: `M5RankOneTwin.lean` (same script at rank 1, compiles). -/

namespace PhysProof.S1063RQ1.Controls
open PhysProof PhysProof.S1063RQ1

set_option linter.unusedTactic false in
set_option linter.unreachableTactic false in
theorem mutant_rank_picks_A2 (τ : DynkinType) (h : τ.rank = 2) :
    τ = .A 2 (by norm_num) := by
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

end PhysProof.S1063RQ1.Controls
