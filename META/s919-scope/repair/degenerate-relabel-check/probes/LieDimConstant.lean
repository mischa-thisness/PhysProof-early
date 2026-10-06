import PhysProof.Algebra.LieGroup.CompactSimple
set_option autoImplicit false

/-! degenerate-relabel-check: the CompactSimple banner says "`lieDim` is one number for
    every group". Check it by `rfl`, within one universe and across universes. -/

namespace DegenerateRelabelCheck
open PhysProof

theorem lieDim_const_same_universe (G H : Type) [TopologicalSpace G] [Group G]
    [CompactSimpleLieGroup G] [TopologicalSpace H] [Group H] [CompactSimpleLieGroup H] :
    lieDim G = lieDim H := rfl

universe u v
theorem lieDim_const_cross_universe (G : Type u) (H : Type v) [TopologicalSpace G] [Group G]
    [CompactSimpleLieGroup G] [TopologicalSpace H] [Group H] [CompactSimpleLieGroup H] :
    lieDim G = lieDim H := rfl

end DegenerateRelabelCheck

#print axioms DegenerateRelabelCheck.lieDim_const_same_universe
#print axioms DegenerateRelabelCheck.lieDim_const_cross_universe
