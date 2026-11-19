import «META».«s1063-rq1-dimension-tie-controls».DynkinDimensionTie

/-! **TWIN of M1 (must compile).** The same script as `M1A1TiedSU3.lean` at `n = 2`, where
`2 ^ 2 - 1 = 3 = (A 1).dim`. So the M1 failure is the false dimension claim, not the script. -/

namespace PhysProof.S1063RQ1.Controls
open PhysProof PhysProof.S1063RQ1

theorem twin_A1_tied_SU2 : TiedSU 2 le_rfl (.A 1 le_rfl) :=
  ⟨@s919_A1_hasDynkinType _ _ _ (instCompactSimpleLieGroupSU 2 le_rfl),
    by rw [SpecialUnitaryRealKilling.finrank_suLie 2 (by norm_num)]; norm_num [DynkinType.dim]⟩

#print axioms twin_A1_tied_SU2

end PhysProof.S1063RQ1.Controls
