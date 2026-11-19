import «META».«s1063-rq1-dimension-tie-controls».DynkinDimensionTie

/-! **MUTANT M4 (must fail).** "Rank and dimension together separate `B_n` from `C_n`", i.e.
adding this file's dimension tie to a rank tie fixes the dual pair. False for every `n ≥ 3`
(`rank_tie_not_separate_BC`; in-tree `dynkinType_dimCollision_sound`). Twin:
`M4RankDimBBTwin.lean` (same script, `B` against `B`, compiles). -/

namespace PhysProof.S1063RQ1.Controls
open PhysProof PhysProof.S1063RQ1

theorem mutant_rank_dim_separates_BC (n : ℕ) (h₁ : 2 ≤ n) (h₂ : 3 ≤ n)
    (hr : (DynkinType.B n h₁).rank = (DynkinType.C n h₂).rank)
    (hd : (DynkinType.B n h₁).dim = (DynkinType.C n h₂).dim) :
    DynkinType.B n h₁ = DynkinType.C n h₂ := by
  simp_all [DynkinType.rank, DynkinType.dim]

end PhysProof.S1063RQ1.Controls
