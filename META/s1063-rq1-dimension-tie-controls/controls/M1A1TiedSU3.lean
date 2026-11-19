import «META».«s1063-rq1-dimension-tie-controls».DynkinDimensionTie

/-! **MUTANT M1 (must fail).** The s919 A₁ witness tied at SU(3). The untied conjunct is the
s919 witness (accepted, see `s919_A1_untied_SU3`); the failure must come from the dimension
conjunct, `3 ^ 2 - 1 = (A 1).dim`, i.e. `8 = 3`. Twin: `M1A1TiedSU2Twin.lean` (same script
at `n = 2`, compiles). -/

namespace PhysProof.S1063RQ1.Controls
open PhysProof PhysProof.S1063RQ1

theorem mutant_A1_tied_SU3 : TiedSU 3 (by norm_num) (.A 1 le_rfl) :=
  ⟨@s919_A1_hasDynkinType _ _ _ (instCompactSimpleLieGroupSU 3 (by norm_num)),
    by rw [SpecialUnitaryRealKilling.finrank_suLie 3 (by norm_num)]; norm_num [DynkinType.dim]⟩

end PhysProof.S1063RQ1.Controls
