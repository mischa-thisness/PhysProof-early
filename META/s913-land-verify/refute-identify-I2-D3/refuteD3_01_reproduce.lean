/-
refuteD3_01_reproduce.lean — refute-identify-I2-D3 (s913-land-verify).
Independent reproduction of identify finding I2-D3 and a kernel check of its SUGGESTED FIX.
Run: cd /home/mischa/projects/PhysProof && timeout 300 lake env lean -DmaxHeartbeats=500000 META/s913-land-verify/refute-identify-I2-D3/refuteD3_01_reproduce.lean
Imports only BorelGradeUnbounded (the smallest module holding the wrapper, the
all-sets `proj_subset_zero`, and everything the ItFromBitBridge discharge uses).
-/
import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded

namespace PhysProof

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-! ### (a) The defeq the finding relies on, three ways -/

-- default-transparency rfl (the identify probe's example, re-run)
example (E : ProjectionValuedMeasure H) (a b : ℝ) :
    E.toBorelPVM.proj (Set.Ioo a b) measurableSet_Ioo = E.proj (Set.Ioo a b) := rfl

-- the tree ALREADY states this as a @[simp] rfl lemma (BorelPVM.lean:1165-1167)
example (E : ProjectionValuedMeasure H) (a b : ℝ) :
    E.toBorelPVM.proj (Set.Ioo a b) measurableSet_Ioo = E.proj (Set.Ioo a b) :=
  ProjectionValuedMeasure.toBorelPVM_proj E _ _

-- and simp closes it from that lemma
example (E : ProjectionValuedMeasure H) (a b : ℝ) :
    E.toBorelPVM.proj (Set.Ioo a b) measurableSet_Ioo = E.proj (Set.Ioo a b) := by simp

/-! ### (b) The two derivations, re-done independently -/

theorem refuteD3_wrapper_from_old (E : ProjectionValuedMeasure H) (a b : ℝ)
    (h : E.toBorelPVM.proj (Set.Ioo a b) measurableSet_Ioo = OrthogonalProjection.zero)
    (S : Set ℝ) (hS : S ⊆ Set.Ioo a b) : E.proj S = OrthogonalProjection.zero :=
  E.proj_subset_zero S (Set.Ioo a b) hS h

-- the Ioo-SPECIALISATION of proj_subset_zero from the wrapper (this is all the wrapper
-- gives back; the general-T lemma is strictly more)
theorem refuteD3_old_Ioo_from_wrapper (E : ProjectionValuedMeasure H) (a b : ℝ)
    (S : Set ℝ) (hS : S ⊆ Set.Ioo a b) (h : E.proj (Set.Ioo a b) = OrthogonalProjection.zero) :
    E.proj S = OrthogonalProjection.zero :=
  ProjectionValuedMeasure.proj_eq_zero_of_subset_of_toBorelPVM E a b h S hS

-- the two statements are propositionally equivalent, packaged as an iff over all E a b S hS
theorem refuteD3_iff (E : ProjectionValuedMeasure H) (a b : ℝ) (S : Set ℝ)
    (hS : S ⊆ Set.Ioo a b) :
    (E.toBorelPVM.proj (Set.Ioo a b) measurableSet_Ioo = OrthogonalProjection.zero →
        E.proj S = OrthogonalProjection.zero) ↔
    (E.proj (Set.Ioo a b) = OrthogonalProjection.zero → E.proj S = OrthogonalProjection.zero) :=
  Iff.rfl

/-! ### (c) The SUGGESTED FIX, kernel-checked at the discharge site: the retired axiom's
statement, character for character (copied from ItFromBitBridge.lean:483-498), with the
wrapper call replaced by the finding's proposed inline `E.pvm.proj_subset_zero S _ hS hIoo`. -/

theorem refuteD3_vanishes_off_spectrum_inlined
    (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) (a b : ℝ) (_hab : a < b)
    (_hspec_empty : ∀ r : ℝ, r ∈ Set.Ioo a b → (↑r : ℂ) ∉ T.spectrum) :
    ∀ S : Set ℝ, S ⊆ Set.Ioo a b → E.pvm.proj S = OrthogonalProjection.zero := by
  have hT : T = BorelPVM.unbOperatorB E.pvm.toBorelPVM idℂ idℂ_measurable :=
    eq_unbOperatorB_of_spectralMeasure T hsa E
  have hres : ∀ r ∈ Set.Ioo a b,
      (r : ℂ) ∈ (BorelPVM.unbOperatorB E.pvm.toBorelPVM idℂ idℂ_measurable).resolventSet := by
    intro r hr
    have hnot := _hspec_empty r hr
    rw [hT] at hnot
    simpa [UnboundedOperator.spectrum] using hnot
  have hIoo :=
    BorelPVM.proj_Ioo_eq_zero_of_forall_mem_resolventSet E.pvm.toBorelPVM a b hres
  exact fun S hS => E.pvm.proj_subset_zero S _ hS hIoo

-- (d) statement identity against the LIVE theorem is checked in refuteD3_02_statement.lean
-- (that needs ItFromBitBridge in the import closure; kept separate to keep this probe small).

#print axioms refuteD3_wrapper_from_old
#print axioms refuteD3_old_Ioo_from_wrapper
#print axioms refuteD3_iff
#print axioms refuteD3_vanishes_off_spectrum_inlined
#print axioms PhysProof.ProjectionValuedMeasure.proj_eq_zero_of_subset_of_toBorelPVM
#print axioms PhysProof.ProjectionValuedMeasure.proj_subset_zero

end PhysProof
