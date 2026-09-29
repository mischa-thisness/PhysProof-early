import PhysProof.Targets.ItFromBitBridge

/-!
refute-prose-F-P1-06: independent reproduction.

R-A. The binder `_hab : a < b` is EXPLICIT in the landed theorem, so every consumer
     must supply it (the `#check` prints the signature).
R-B. The landed proof body, copied verbatim with the `_hab` binder DELETED, still
     compiles: the proof route (transfer + §10 support lemma + all-sets return) never
     touches `a < b`. This is the direct kernel witness that "`_hab` is not used" is
     true OF THE PROOF, independent of any consumer.
R-C. Independent re-derivation of the prose lens's probe: the statement without the
     binder follows from the landed theorem plus `proj_empty` for `a ≥ b`.
-/

open PhysProof

#check @PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum

-- R-B: same body as ItFromBitBridge.lean:487-500, binder `_hab` removed.
theorem vanishes_off_spectrum_same_route_no_hab
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) (a b : ℝ)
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
  exact fun S hS =>
    ProjectionValuedMeasure.proj_eq_zero_of_subset_of_toBorelPVM E.pvm a b hIoo S hS

#print axioms vanishes_off_spectrum_same_route_no_hab

-- R-C: the prose lens's route, re-derived independently.
theorem vanishes_off_spectrum_no_hab_via_empty
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) (a b : ℝ)
    (hspec_empty : ∀ r : ℝ, r ∈ Set.Ioo a b → (↑r : ℂ) ∉ T.spectrum) :
    ∀ S : Set ℝ, S ⊆ Set.Ioo a b → E.pvm.proj S = OrthogonalProjection.zero := by
  intro S hS
  rcases lt_or_ge a b with hab | hab
  · exact mathlib_debt_spectralMeasure_vanishes_off_spectrum T hsa E a b hab hspec_empty S hS
  · have hempty : Set.Ioo a b = ∅ := Set.Ioo_eq_empty (not_lt.mpr hab)
    rw [hempty, Set.subset_empty_iff] at hS
    rw [hS]
    exact E.pvm.proj_empty

#print axioms vanishes_off_spectrum_no_hab_via_empty

-- The all-sets `proj_empty` the suggested fix cites: confirm its spelling and type.
#check @PhysProof.ProjectionValuedMeasure.proj_empty
