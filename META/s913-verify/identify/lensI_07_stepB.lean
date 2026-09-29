import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded

/-! B-grade twin of `pvmBorelOp_stepSymbol` (SpectralMeasure.lean:4360): the dyadic
sampling operator `BorelPVM.stepApprox E f n` (BorelPVM.lean:918) IS the Borel calculus
`offDiagOpB` at the step symbol. The all-sets tree has this; the B grade does not. -/

open MeasureTheory PhysProof PhysProof.BorelPVM
open PhysProof.ProjectionValuedMeasure (simpleSymbol simpleSymbol_measurable
  simpleSymbol_norm_le stepSymbol)

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

theorem offDiagOpB_simpleSymbol {ι : Type*} [DecidableEq ι] (E : BorelPVM H)
    (s : Finset ι) (c : ι → ℂ) (S : ι → Set ℝ) (hS : ∀ i, MeasurableSet (S i)) :
    offDiagOpB E (simpleSymbol s c S) (simpleSymbol_measurable s c S hS)
        (simpleSymbol_norm_le s c S)
      = ∑ i ∈ s, c i • (E.proj (S i) (hS i)).toClm := by
  classical
  induction s using Finset.induction with
  | empty =>
      simp only [Finset.sum_empty]
      have hz : simpleSymbol (∅ : Finset ι) c S = fun _ => (0 : ℂ) := by
        funext t; simp [simpleSymbol]
      rw [offDiagOpB_congr E hz _ _ measurable_const
        (fun t => by simp : ∀ t : ℝ, ‖(0 : ℂ)‖ ≤ (0 : ℝ))]
      exact offDiagOpB_zero E _ _
  | insert a s ha ih =>
      have hmI : Measurable (fun t => (S a).indicator (fun _ => (1 : ℂ)) t) :=
        measurable_const.indicator (hS a)
      have hbI : ∀ t, ‖(S a).indicator (fun _ => (1 : ℂ)) t‖ ≤ 1 := indicatorB_one_bdd (S a)
      have hm1 : Measurable (fun t => c a • (S a).indicator (fun _ => (1 : ℂ)) t) :=
        hmI.const_smul (c a)
      have hb1 : ∀ t : ℝ, ‖c a • (S a).indicator (fun _ => (1 : ℂ)) t‖ ≤ ‖c a‖ := fun t => by
        rw [norm_smul]
        simpa using mul_le_mul_of_nonneg_left (hbI t) (norm_nonneg (c a))
      have hms : Measurable (fun t => c a • (S a).indicator (fun _ => (1 : ℂ)) t
          + simpleSymbol s c S t) := hm1.add (simpleSymbol_measurable s c S hS)
      have hbs : ∀ t : ℝ, ‖c a • (S a).indicator (fun _ => (1 : ℂ)) t + simpleSymbol s c S t‖
          ≤ ‖c a‖ + ∑ i ∈ s, ‖c i‖ := fun t =>
        (norm_add_le _ _).trans (add_le_add (hb1 t) (simpleSymbol_norm_le s c S t))
      have hsplit : simpleSymbol (insert a s) c S
          = fun t => c a • (S a).indicator (fun _ => (1 : ℂ)) t + simpleSymbol s c S t := by
        funext t; simp [simpleSymbol, Finset.sum_insert ha]
      rw [offDiagOpB_congr E hsplit _ _ hms hbs,
        offDiagOpB_add E _ _ hm1 hb1 (simpleSymbol_measurable s c S hS)
          (simpleSymbol_norm_le s c S),
        offDiagOpB_const_smul E (c a) _ hmI hbI, offDiagOpB_indicator E (hS a), ih,
        Finset.sum_insert ha]

/-- **The Borel-grade sampling operator is the Borel calculus at the step symbol.** -/
theorem stepApprox_eq_offDiagOpB (E : BorelPVM H) (f : ℝ → ℂ) (n : ℕ) :
    stepApprox E f n
      = offDiagOpB E (stepSymbol f n)
          (simpleSymbol_measurable _ _ _ (fun _ => measurableSet_Ico))
          (simpleSymbol_norm_le _ _ _) := by
  unfold stepSymbol
  rw [offDiagOpB_simpleSymbol]
  rfl

#print axioms offDiagOpB_simpleSymbol
#print axioms stepApprox_eq_offDiagOpB
