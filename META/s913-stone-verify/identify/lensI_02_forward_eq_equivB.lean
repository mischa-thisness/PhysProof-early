import PhysProof.Analysis.UnboundedOperator.StonesTheorem

/-! identify lens, probe 02 (I2): the group of `stones_theorem_forward_borel(_unconditional)`
(any `G` with `G.U t = spectralUnitaryGroup E t`, `E` a legacy `SpectralMeasure` with
`RepresentsBorel`) IS `stonesEquivB ⟨A, hsa⟩`, hence `stoneGroupB` of the lifted Borel PVM.
No spectral uniqueness needed: generator agreement + `eq_of_generator_eq`. -/

namespace PhysProof

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
variable {A : UnboundedOperator H} {hsa : A.IsSelfAdjoint}

/-- Two-sided extension is equality (graphs antisymmetric). -/
theorem lensI_eq_of_isExtensionOf_both {S T : UnboundedOperator H}
    (h1 : T.IsExtensionOf S) (h2 : S.IsExtensionOf T) : S = T :=
  UnboundedOperator.ext (Set.Subset.antisymm h1 h2)

/-- The generator of any group carried by the all-sets spectral unitaries is `A` itself. -/
theorem lensI_generator_eq_of_spectral (E : SpectralMeasure A hsa) (hE : E.RepresentsBorel A hsa)
    (G : StronglyContUnitaryGroup H) (hG : ∀ t, G.U t = spectralUnitaryGroup E t) :
    G.generator = A :=
  lensI_eq_of_isExtensionOf_both
    (spectralGenerator_restriction_borel_unconditional E hE G hG)
    (spectralGenerator_extends_borel_unconditional E hE G hG)

/-- **I2.** The forward group of `stones_theorem_forward_borel` is `stonesEquivB ⟨A, hsa⟩`. -/
theorem lensI_forward_group_eq_stonesEquivB [Nontrivial H] (E : SpectralMeasure A hsa)
    (hE : E.RepresentsBorel A hsa)
    (G : StronglyContUnitaryGroup H) (hG : ∀ t, G.U t = spectralUnitaryGroup E t) :
    G = stonesEquivB ⟨A, hsa⟩ :=
  StronglyContUnitaryGroup.eq_of_generator_eq G _ (by
    rw [lensI_generator_eq_of_spectral E hE G hG, stonesEquivB_generator])

/-- The packaged literal of `stones_theorem_forward_borel` is `stonesEquivB ⟨A, hsa⟩`. -/
theorem lensI_packaged_eq_stonesEquivB [Nontrivial H] (E : SpectralMeasure A hsa)
    (hE : E.RepresentsBorel A hsa) :
    ({ U := spectralUnitaryGroup E
       map_zero := spectralUnitaryGroup_map_zero E
       map_add := spectralUnitaryGroup_map_add E
       strong_continuity := spectralUnitaryGroup_strong_continuity E } :
        StronglyContUnitaryGroup H)
      = stonesEquivB ⟨A, hsa⟩ :=
  lensI_forward_group_eq_stonesEquivB E hE _ (fun _ => rfl)

/-- The packaged literal is `stoneGroupB` of the restriction (probe 01, restated). -/
theorem lensI_packaged_eq_stoneGroupB (E : SpectralMeasure A hsa) :
    ({ U := spectralUnitaryGroup E,
       map_zero := spectralUnitaryGroup_map_zero E,
       map_add := spectralUnitaryGroup_map_add E,
       strong_continuity := spectralUnitaryGroup_strong_continuity E } :
        StronglyContUnitaryGroup H)
      = BorelPVM.stoneGroupB E.pvm.toBorelPVM := by
  apply StronglyContUnitaryGroup.ext_of_U
  funext t
  exact spectralUnitaryGroup_eq_stoneUnitaryB E t

/-- Corollary: the Borel Stone groups of the restriction and of the lifted PVM coincide. -/
theorem lensI_stoneGroupB_restriction_eq_lift [Nontrivial H] (E : SpectralMeasure A hsa)
    (hE : E.RepresentsBorel A hsa) :
    BorelPVM.stoneGroupB E.pvm.toBorelPVM
      = BorelPVM.stoneGroupB (stoneSpectralPVMB ⟨A, hsa⟩) := by
  rw [← lensI_packaged_eq_stoneGroupB E, lensI_packaged_eq_stonesEquivB E hE, stonesEquivB_apply]

/-- With the s913 `representsBorel_of_structure`, `hE` is free: every legacy spectral
measure's group is the Stone bijection's group. -/
theorem lensI_packaged_eq_stonesEquivB' [Nontrivial H] (E : SpectralMeasure A hsa) :
    ({ U := spectralUnitaryGroup E
       map_zero := spectralUnitaryGroup_map_zero E
       map_add := spectralUnitaryGroup_map_add E
       strong_continuity := spectralUnitaryGroup_strong_continuity E } :
        StronglyContUnitaryGroup H)
      = stonesEquivB ⟨A, hsa⟩ :=
  lensI_packaged_eq_stonesEquivB E (SpectralMeasure.representsBorel_of_structure A hsa E)

#print axioms lensI_forward_group_eq_stonesEquivB
#print axioms lensI_packaged_eq_stonesEquivB
#print axioms lensI_stoneGroupB_restriction_eq_lift
#print axioms lensI_packaged_eq_stonesEquivB'

end PhysProof
