import «META».«s1063-rq1-dimension-tie-controls».DynkinDimensionTie

/-! **MUTANT M3 (must fail).** "A rank-only tie separates `B_n` from `C_n`": equal rank would
force `B n = C n`. False for every `n ≥ 3` (`rank_tie_not_separate_BC`). The failure must be
the constructor mismatch, left as `⊢ False` after the ranks are seen to agree. Twin:
`M3RankOnlyBBTwin.lean` (same script, `B` against `B`, compiles). -/

namespace PhysProof.S1063RQ1.Controls
open PhysProof PhysProof.S1063RQ1

theorem mutant_rank_separates_BC (n : ℕ) (h₁ : 2 ≤ n) (h₂ : 3 ≤ n)
    (hr : (DynkinType.B n h₁).rank = (DynkinType.C n h₂).rank) :
    DynkinType.B n h₁ = DynkinType.C n h₂ := by
  simp_all [DynkinType.rank]

end PhysProof.S1063RQ1.Controls
