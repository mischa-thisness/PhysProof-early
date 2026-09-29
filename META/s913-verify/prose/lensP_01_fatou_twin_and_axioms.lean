import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded
import PhysProof.Analysis.UnboundedOperator.StonesTheorem

/-!
Prose-lens probe (s913 verify).

(1) The header claim "StonesTheorem's `integrable_sq_of_bddAbove_clampIntegrals` states the
    same fact at the restricted measure": each of the two lemmas is derived from the other
    by rewriting along `scalarPVMMeasure_eq_toBorelPVM`.
(2) The claim "every declaration's closure is propext, Classical.choice, Quot.sound":
    `#print axioms` for the declarations of the new leaf that are NOT pinned by
    `assert_pure_kernel` in the file itself.
-/

open MeasureTheory PhysProof PhysProof.ProjectionValuedMeasure

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

theorem lensP_stones_from_leaf (E : ProjectionValuedMeasure H) (x : H)
    (hx : BddAbove (Set.range (fun N : ℕ => ‖clampIntegral E N x‖))) :
    Integrable (fun s : ℝ => s ^ 2) (BorelPVM.scalarPVMMeasureB E.toBorelPVM x) := by
  rw [← scalarPVMMeasure_eq_toBorelPVM]
  exact integrable_sq_of_mem_clampDomain E hx

theorem lensP_leaf_from_stones (E : ProjectionValuedMeasure H) {x : H}
    (hx : x ∈ clampDomain E) :
    Integrable (fun t : ℝ => t ^ 2) (scalarPVMMeasure E x) := by
  rw [scalarPVMMeasure_eq_toBorelPVM]
  exact integrable_sq_of_bddAbove_clampIntegrals E x hx

#print axioms lensP_stones_from_leaf
#print axioms lensP_leaf_from_stones

-- unpinned declarations of the leaf
#print axioms PhysProof.BorelPVM.scalarPVMMeasureB_add_le
#print axioms PhysProof.BorelPVM.scalarPVMMeasureB_zero_state
#print axioms PhysProof.BorelPVM.mem_unbDomainB
#print axioms PhysProof.BorelPVM.unbOpB_add
#print axioms PhysProof.BorelPVM.unbOpB_smul
#print axioms PhysProof.BorelPVM.mem_unbDomainB_of_bounded
#print axioms PhysProof.BorelPVM.integrable_of_mem_unbDomainB
#print axioms PhysProof.BorelPVM.tendsto_integral_symTruncB
#print axioms PhysProof.BorelPVM.proj_mem_unbDomainB
#print axioms PhysProof.BorelPVM.norm_idℂ_sq
#print axioms PhysProof.BorelPVM.idℂ_real
#print axioms PhysProof.ProjectionValuedMeasure.norm_clampIntegral_apply_sq
#print axioms PhysProof.ProjectionValuedMeasure.norm_clampId_sub_symTrunc_le
#print axioms PhysProof.SpectralMeasure.ofBorelCalculus_pvm
-- the s913 block of BorelGradeCalculus
#print axioms PhysProof.BorelPVM.integralBoundedB_eq_offDiagOpB
#print axioms PhysProof.BorelPVM.inner_integralBoundedB_self
#print axioms PhysProof.BorelPVM.inner_eq_offDiagIntegralB_of_diag
-- headline
#print axioms PhysProof.BorelPVM.spectral_correspondenceB
#print axioms PhysProof.diagOpMax_eq_unbOperatorB
