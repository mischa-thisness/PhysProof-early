import «META».«s1063-rq1-dimension-tie-controls».DynkinDimensionTie

/-! **MUTANT M2 (must fail).** The s919 A₁ witness tied at E₈. The untied conjunct is accepted
(`s919_A1_untied_E8`); the failure must come from the dimension conjunct,
`248 = (A 1).dim = 3`. Twin: `M2E8TiedE8Twin.lean` (same dimension script with the E₈
witness, compiles). -/

namespace PhysProof.S1063RQ1.Controls
open PhysProof PhysProof.S1063RQ1

theorem mutant_A1_tied_E8 : TiedE8 (.A 1 le_rfl) :=
  ⟨s919_A1_hasDynkinType _, by rw [finrank_compactE8]; norm_num [DynkinType.dim]⟩

end PhysProof.S1063RQ1.Controls
