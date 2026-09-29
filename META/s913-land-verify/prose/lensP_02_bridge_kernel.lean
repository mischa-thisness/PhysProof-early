import PhysProof.Targets.ItFromBitBridge

open PhysProof

-- P4: the retired theorem and its consumer are pure kernel.
#print axioms PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum
#print axioms PhysProof.bit_implies_it_unconditional
#print axioms PhysProof.eq_unbOperatorB_of_spectralMeasure
#print axioms PhysProof.BorelPVM.proj_Ioo_eq_zero_of_forall_mem_resolventSet
#print axioms PhysProof.ProjectionValuedMeasure.proj_eq_zero_of_subset_of_toBorelPVM
#print axioms PhysProof.UnboundedOperator.norm_le_of_mem_resolventSet

-- P4: `_hab` is dispensable — the same conclusion holds with the binder dropped.
theorem vanishes_off_spectrum_no_hab
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) (a b : ℝ)
    (hspec_empty : ∀ r : ℝ, r ∈ Set.Ioo a b → (↑r : ℂ) ∉ T.spectrum) :
    ∀ S : Set ℝ, S ⊆ Set.Ioo a b → E.pvm.proj S = OrthogonalProjection.zero := by
  by_cases hab : a < b
  · exact mathlib_debt_spectralMeasure_vanishes_off_spectrum T hsa E a b hab hspec_empty
  · intro S hS
    have hempty : Set.Ioo a b = ∅ := Set.Ioo_eq_empty hab
    rw [hempty, Set.subset_empty_iff] at hS
    subst hS
    exact E.pvm.proj_empty

#print axioms vanishes_off_spectrum_no_hab

-- the "s906 gate-blind-spot" claim: which of the root pins' targets exist here
open Lean in
#eval show CoreM Unit from do
  let env ← getEnv
  IO.println s!"axiom? {(env.find? `PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum).map (fun c => match c with | .axiomInfo _ => "AXIOM" | .thmInfo _ => "THEOREM" | _ => "other")}"
