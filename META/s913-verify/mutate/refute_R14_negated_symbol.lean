import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded
open MeasureTheory PhysProof PhysProof.BorelPVM
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- m14's mutated statement (`RepresentsBW T hsa E → T = ∫ (−λ) dE`) is FALSE on every
nontrivial `H`: at `T = idOp`, `E = dirac 1` (the landed positive instance) it would give
`x = −x` for every `x`. Mirrors the landed negative control `idOp_ne_unbOperatorB_dirac_neg`. -/
theorem m14_mutant_false [Nontrivial H] :
    ¬ (∀ (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) (E : BorelPVM H),
        BoundedTransformLift.RepresentsBW T hsa E →
        T = unbOperatorB E (fun t => -idℂ t) idℂ_measurable.neg) := by
  intro hmut
  have h := hmut _ _ _ BoundedTransformLift.representsBW_dirac_one_idOp
  obtain ⟨x, hx0⟩ := exists_ne (0 : H)
  have hxI : x ∈ (UnboundedOperator.idOp (H := H)).domain := by
    simp [UnboundedOperator.idOp, UnboundedOperator.ofContinuousLinearMap]
  have hg : ((x, x) : H × H) ∈ (UnboundedOperator.idOp (H := H)).graph := ⟨⟨x, hxI⟩, rfl⟩
  rw [h] at hg
  obtain ⟨⟨z, hz⟩, hzx⟩ := hg
  have hz1 : z = x := congrArg Prod.fst hzx
  have hval : unbOpB (dirac 1) (fun t => -idℂ t) idℂ_measurable.neg z = x :=
    congrArg Prod.snd hzx
  have hin := inner_unbOpB (dirac 1) (fun t => -idℂ t) idℂ_measurable.neg hz hz
  rw [hval, offDiagIntegralB_dirac, hz1] at hin
  have h0 : @inner ℂ H _ x x = 0 := by
    have hm : -idℂ 1 = -1 := by simp [idℂ]
    simp only [hm] at hin
    linear_combination hin / 2
  exact hx0 (inner_self_eq_zero.mp h0)

#print axioms m14_mutant_false
