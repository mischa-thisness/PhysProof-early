import «META».«s1063-rq1-dimension-tie-controls».DynkinDimensionTie

/-! **TWIN of M2 (must compile).** The same dimension script as `M2A1TiedE8.lean` with the
transported E₈ root system and `τ = E₈`, where `248 = E₈.dim`. -/

namespace PhysProof.S1063RQ1.Controls
open PhysProof PhysProof.S1063RQ1

theorem twin_E8_tied_E8 : TiedE8 .E₈ :=
  ⟨E8Roots.hasDynkinType_E8 _, by rw [finrank_compactE8]; norm_num [DynkinType.dim]⟩

#print axioms twin_E8_tied_E8

end PhysProof.S1063RQ1.Controls
