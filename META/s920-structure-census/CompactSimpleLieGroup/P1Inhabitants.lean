import PhysProof.Algebra.LieGroup.SOConnectivity
set_option autoImplicit false

/-! s920 structure census, CompactSimpleLieGroup, probe 1:
    the class is inhabited, by non-isomorphic groups. -/

namespace PhysProof.S920CSLG
open PhysProof

open private so_connected so3_no_proper_normal_subgroup matrix_noSmallSubgroups_real
  from PhysProof.Algebra.LieGroup.SOConnectivity

/-! ### Inhabitants already in the tree -/
#print axioms SU2_is_compact_simple
#print axioms SU3_is_compact_simple

/-- SO(3), built directly so that the n ≥ 5 branch (`son_simple_axiom`) is not in the term. -/
theorem so3_cslg : CompactSimpleLieGroup (SpecialOrthogonalGroup 3) where
  topGroup := instIsTopologicalGroupSO 3
  compact := inferInstance
  t2 := instT2SpaceSubtype
  connected := so_connected 3 (by norm_num)
  non_abelian := so_non_abelian 3 le_rfl
  simple := by
    intro N hN _ _
    by_cases hbot : N = ⊥
    · exact Or.inl hbot
    · exact Or.inr (so3_no_proper_normal_subgroup N hN hbot)
  noSmallSubgroups := (SOSimple 3 le_rfl (by norm_num)).noSmallSubgroups
#print axioms so3_cslg

/-! ### SU(2) and SO(3) are both inhabitants and are NOT isomorphic (centres differ). -/

/-- `-1 ∈ SU(2)`. -/
def su2NegOne : SpecialUnitaryGroup 2 :=
  ⟨-1, by simp, by simp [Matrix.det_neg]⟩

theorem su2NegOne_ne_one : su2NegOne ≠ 1 := by
  intro h
  have h00 := congr_fun (congr_fun (congr_arg Subtype.val h) 0) 0
  have : (-1 : ℂ) = 1 := by
    simpa [su2NegOne] using h00
  norm_num at this

theorem su2NegOne_central (g : SpecialUnitaryGroup 2) : su2NegOne * g = g * su2NegOne := by
  apply Subtype.ext
  change (-1 : Matrix (Fin 2) (Fin 2) ℂ) * g.val = g.val * (-1)
  simp

/-- The centre of SO(3) is trivial (from the in-tree pure SO(3) simplicity lemma). -/
theorem so3_center_bot : Subgroup.center (SpecialOrthogonalGroup 3) = ⊥ := by
  by_contra hne
  have htop := so3_no_proper_normal_subgroup _ (Subgroup.center (SpecialOrthogonalGroup 3)).normal_of_characteristic hne
  apply so_non_abelian 3 le_rfl
  intro g h
  have hg : g ∈ Subgroup.center (SpecialOrthogonalGroup 3) := htop ▸ Subgroup.mem_top g
  exact (Subgroup.mem_center_iff.mp hg h).symm

/-- **SU(2) ≄ SO(3)** as groups: the class admits two non-isomorphic inhabitants. -/
theorem su2_not_iso_so3 : ¬ Nonempty (SpecialUnitaryGroup 2 ≃* SpecialOrthogonalGroup 3) := by
  rintro ⟨e⟩
  have hc : e su2NegOne ∈ Subgroup.center (SpecialOrthogonalGroup 3) := by
    rw [Subgroup.mem_center_iff]
    intro y
    have := su2NegOne_central (e.symm y)
    have h2 := congr_arg e this
    simp only [map_mul, MulEquiv.apply_symm_apply] at h2
    exact h2.symm
  rw [so3_center_bot, Subgroup.mem_bot] at hc
  apply su2NegOne_ne_one
  apply e.injective
  rw [hc, map_one]
#print axioms su2_not_iso_so3

/-- Both together: two compact-simple inhabitants that are non-isomorphic. -/
theorem cslg_two_noniso_inhabitants :
    CompactSimpleLieGroup (SpecialUnitaryGroup 2) ∧
    CompactSimpleLieGroup (SpecialOrthogonalGroup 3) ∧
    ¬ Nonempty (SpecialUnitaryGroup 2 ≃* SpecialOrthogonalGroup 3) :=
  ⟨SU2_is_compact_simple, so3_cslg, su2_not_iso_so3⟩
#print axioms cslg_two_noniso_inhabitants

end PhysProof.S920CSLG
