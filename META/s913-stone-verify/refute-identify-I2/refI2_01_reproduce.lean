import PhysProof.Analysis.UnboundedOperator.StonesTheorem

/-! refute-identify-I2, probe 01.

Independent reproduction of F-I2 (own proofs, same statements), plus two checks the
finding did not make:

(a) the E-FREE strengthening: any `G` satisfying the ACTUAL conclusion of
    `stones_theorem_forward_borel_unconditional` (two-sided graph inclusion) is
    `stonesEquivB ⟨A, hsa⟩` — no `E`, no `hE`, no `hG`; and the conclusion is an iff, so the
    s904 existential has a unique witness (`∃!`);
(b) the finding's "corollary" `stoneGroupB E.pvm.toBorelPVM = stoneGroupB (stoneSpectralPVMB ⟨A,hsa⟩)`
    is a `congrArg` of the tree's PVM-level `SpectralMeasure.toBorelPVM_eq_lift`
    (BorelGradeUnbounded.lean:1291), and the whole identification also follows from that
    theorem + `spectralUnitaryGroup_eq_stoneUnitaryB` WITHOUT generator uniqueness. -/

namespace PhysProof

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
variable {A : UnboundedOperator H} {hsa : A.IsSelfAdjoint}

/-- (reproduction) `G.generator = A` from the two s904 `_borel_unconditional` inclusions. -/
theorem refI2_generator_eq_of_spectral (E : SpectralMeasure A hsa) (hE : E.RepresentsBorel A hsa)
    (G : StronglyContUnitaryGroup H) (hG : ∀ t, G.U t = spectralUnitaryGroup E t) :
    G.generator = A :=
  UnboundedOperator.ext (Set.Subset.antisymm
    (spectralGenerator_restriction_borel_unconditional E hE G hG)
    (spectralGenerator_extends_borel_unconditional E hE G hG))

/-- (reproduction) the forward group is `stonesEquivB`'s group. -/
theorem refI2_forward_group_eq_stonesEquivB [Nontrivial H] (E : SpectralMeasure A hsa)
    (hE : E.RepresentsBorel A hsa)
    (G : StronglyContUnitaryGroup H) (hG : ∀ t, G.U t = spectralUnitaryGroup E t) :
    G = stonesEquivB ⟨A, hsa⟩ :=
  StronglyContUnitaryGroup.generator_injective
    ((refI2_generator_eq_of_spectral E hE G hG).trans (stonesEquivB_generator ⟨A, hsa⟩).symm)

/-- (reproduction, hE-free) via `representsBorel_of_structure`. -/
theorem refI2_forward_group_eq_stonesEquivB' [Nontrivial H] (E : SpectralMeasure A hsa)
    (G : StronglyContUnitaryGroup H) (hG : ∀ t, G.U t = spectralUnitaryGroup E t) :
    G = stonesEquivB ⟨A, hsa⟩ :=
  refI2_forward_group_eq_stonesEquivB E (SpectralMeasure.representsBorel_of_structure A hsa E) G hG

/-- (a) E-FREE strengthening: any `G` satisfying the actual conclusion of
`stones_theorem_forward_borel_unconditional` is `stonesEquivB ⟨A, hsa⟩`. -/
theorem refI2_eq_stonesEquivB_of_two_sided [Nontrivial H] (G : StronglyContUnitaryGroup H)
    (h1 : G.generator.IsExtensionOf A) (h2 : A.IsExtensionOf G.generator) :
    G = stonesEquivB ⟨A, hsa⟩ :=
  StronglyContUnitaryGroup.generator_injective
    ((UnboundedOperator.ext (Set.Subset.antisymm h2 h1)).trans
      (stonesEquivB_generator ⟨A, hsa⟩).symm)

/-- (a) iff form: the s904 conclusion characterises `stonesEquivB ⟨A, hsa⟩`. -/
theorem refI2_two_sided_iff [Nontrivial H] (G : StronglyContUnitaryGroup H) :
    (G.generator.IsExtensionOf A ∧ A.IsExtensionOf G.generator) ↔ G = stonesEquivB ⟨A, hsa⟩ :=
  ⟨fun h => refI2_eq_stonesEquivB_of_two_sided G h.1 h.2,
   fun h => by
     subst h
     rw [stonesEquivB_generator]
     exact ⟨fun _ h => h, fun _ h => h⟩⟩

/-- (a) the s904 existential has a UNIQUE witness. -/
theorem refI2_forward_exists_unique [Nontrivial H] (A : UnboundedOperator H)
    (hsa : A.IsSelfAdjoint) :
    ∃! G : StronglyContUnitaryGroup H,
      G.generator.IsExtensionOf A ∧ A.IsExtensionOf G.generator :=
  ⟨stonesEquivB ⟨A, hsa⟩, (refI2_two_sided_iff (hsa := hsa) _).mpr rfl,
   fun G h => (refI2_two_sided_iff G).mp h⟩

/-- (b) The finding's corollary is a `congrArg` of the tree's PVM-level pin. -/
theorem refI2_stoneGroupB_restriction_eq_lift_congr [Nontrivial H] (E : SpectralMeasure A hsa) :
    BorelPVM.stoneGroupB E.pvm.toBorelPVM
      = BorelPVM.stoneGroupB (stoneSpectralPVMB ⟨A, hsa⟩) :=
  congrArg BorelPVM.stoneGroupB (SpectralMeasure.toBorelPVM_eq_lift A hsa E)

/-- The packaged forward literal of `stones_theorem_forward_borel`, named. -/
noncomputable def refI2_packaged (E : SpectralMeasure A hsa) : StronglyContUnitaryGroup H where
  U := spectralUnitaryGroup E
  map_zero := spectralUnitaryGroup_map_zero E
  map_add := spectralUnitaryGroup_map_add E
  strong_continuity := spectralUnitaryGroup_strong_continuity E

/-- (b') step 1: the packaged group is `stoneGroupB` of the restriction (tree :3673, lifted
from per-`t` to the group by `ext_of_U`). -/
theorem refI2_packaged_eq_stoneGroupB (E : SpectralMeasure A hsa) :
    refI2_packaged E = BorelPVM.stoneGroupB E.pvm.toBorelPVM := by
  apply StronglyContUnitaryGroup.ext_of_U
  funext t
  exact spectralUnitaryGroup_eq_stoneUnitaryB E t

/-- (b') The packaged forward literal is `stonesEquivB ⟨A, hsa⟩` WITHOUT generator
uniqueness: per-`t` identification (StonesTheorem.lean:3673) + PVM pin (:1291). -/
theorem refI2_packaged_eq_stonesEquivB_via_pvm [Nontrivial H] (E : SpectralMeasure A hsa) :
    ({ U := spectralUnitaryGroup E
       map_zero := spectralUnitaryGroup_map_zero E
       map_add := spectralUnitaryGroup_map_add E
       strong_continuity := spectralUnitaryGroup_strong_continuity E } :
        StronglyContUnitaryGroup H)
      = stonesEquivB ⟨A, hsa⟩ :=
  (refI2_packaged_eq_stoneGroupB E).trans (refI2_stoneGroupB_restriction_eq_lift_congr E)

#print axioms refI2_generator_eq_of_spectral
#print axioms refI2_forward_group_eq_stonesEquivB
#print axioms refI2_forward_group_eq_stonesEquivB'
#print axioms refI2_eq_stonesEquivB_of_two_sided
#print axioms refI2_two_sided_iff
#print axioms refI2_forward_exists_unique
#print axioms refI2_stoneGroupB_restriction_eq_lift_congr
#print axioms refI2_packaged_eq_stonesEquivB_via_pvm

end PhysProof
