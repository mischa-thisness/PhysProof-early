import PhysProof.Algebra.LieGroup.CompactSimple

/-! s918 ym-closure-audit: kernel-check the s647 caveat "lieDim is group-independent". -/
open PhysProof

universe u v in
theorem s918_lieDim_group_independent (G : Type u) (H : Type v)
    [TopologicalSpace G] [Group G] [CompactSimpleLieGroup G]
    [TopologicalSpace H] [Group H] [CompactSimpleLieGroup H] :
    lieDim G = lieDim H := by
  unfold lieDim
  rfl

#print axioms s918_lieDim_group_independent
