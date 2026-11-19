import «META».«s1063-rq1-dimension-tie-controls».DynkinDimensionTie

/-! **TWIN of M4 (must compile).** The same script as `M4RankDimBC.lean` within one family. -/

namespace PhysProof.S1063RQ1.Controls
open PhysProof PhysProof.S1063RQ1

theorem twin_rank_dim_separates_BB (n m : ℕ) (h₁ : 2 ≤ n) (h₂ : 2 ≤ m)
    (hr : (DynkinType.B n h₁).rank = (DynkinType.B m h₂).rank)
    (hd : (DynkinType.B n h₁).dim = (DynkinType.B m h₂).dim) :
    DynkinType.B n h₁ = DynkinType.B m h₂ := by
  simp_all [DynkinType.rank, DynkinType.dim]

#print axioms twin_rank_dim_separates_BB

end PhysProof.S1063RQ1.Controls
