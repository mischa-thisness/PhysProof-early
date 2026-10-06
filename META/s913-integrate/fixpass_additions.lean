import PhysProof.Targets.ItFromBitBridge
import PhysProof.Analysis.UnboundedOperator.StonesTheorem

/-! Fix-pass additions (s913 stone-verify fleet), final names, checked lock-free before landing. -/

namespace PhysProof

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-! ### ItFromBitBridge additions (support lens S3-b, S4c) -/

open UnboundedOperator in
/-- `1` is in the spectrum of `N_max` (`σ(N_max) = ℕ`). -/
theorem numberOperatorMax_one_mem_spectrum : ((1 : ℝ) : ℂ) ∈ numberOperatorMax.spectrum := by
  rw [numberOperatorMax_spectrum_eq]
  exact ⟨1, by norm_num⟩

open UnboundedOperator in
/-- The support half on `N_max`: every band around the eigenvalue `1` carries spectral mass. -/
theorem numberOperatorMax_spectralMeasure_band_one_ne_zero (ε : ℝ) (hε : 0 < ε) :
    (diagOpMaxSpectralMeasure (fun n : ℕ => (n : ℝ))
      (diagOpMax_isSelfAdjoint_direct _)).pvm.proj (Set.Ioo (1 - ε) (1 + ε))
      ≠ OrthogonalProjection.zero :=
  spectralMeasure_supportsSpectrum
    (diagOpMaxSpectralMeasure (fun n : ℕ => (n : ℝ)) (diagOpMax_isSelfAdjoint_direct _))
    1 numberOperatorMax_one_mem_spectrum ε hε

/-- `mathlib_debt_spectralMeasure_Ici_nonzero_of_excited` without `hE_support`. -/
theorem spectralMeasure_Ici_nonzero_of_excited (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) (E : SpectralMeasure T hsa) (Δ r : ℝ) (hΔ_pos : 0 < Δ)
    (hr_ge : Δ ≤ r) (hr_spec : (↑r : ℂ) ∈ T.spectrum)
    (hgap_below : ∀ S : Set ℝ, S ⊆ Set.Ioo 0 Δ →
      E.pvm.proj S = OrthogonalProjection.zero)
    (hzero : E.pvm.proj (Set.Ici Δ) = OrthogonalProjection.zero) : False :=
  mathlib_debt_spectralMeasure_Ici_nonzero_of_excited T hsa E Δ r hΔ_pos hr_ge hr_spec
    (spectralMeasure_supportsSpectrum E) hgap_below hzero

/-! ### StonesTheorem additions (identify lens F-I2) -/

section
variable {A : UnboundedOperator H} {hsa : A.IsSelfAdjoint}

/-- The Borel-grade Stone group of the restriction of any legacy spectral measure of `A` IS
Stone's bijection at `A`. -/
theorem stoneGroupB_toBorelPVM_eq_stonesEquivB [Nontrivial H] (E : SpectralMeasure A hsa) :
    BorelPVM.stoneGroupB E.pvm.toBorelPVM = stonesEquivB ⟨A, hsa⟩ :=
  StronglyContUnitaryGroup.eq_of_generator_eq _ _ (by
    rw [BorelPVM.generator_stoneGroupB, stonesEquivB_generator]
    exact (eq_unbOperatorB_of_spectralMeasure A hsa E).symm)

/-- Any group carried by the all-sets spectral unitaries of a legacy spectral measure of `A`
(in particular the forward group of `stones_theorem_forward_borel_unconditional`) IS
`stonesEquivB ⟨A, hsa⟩`. -/
theorem eq_stonesEquivB_of_spectralUnitaryGroup [Nontrivial H] (E : SpectralMeasure A hsa)
    (G : StronglyContUnitaryGroup H) (hG : ∀ t, G.U t = spectralUnitaryGroup E t) :
    G = stonesEquivB ⟨A, hsa⟩ := by
  rw [← stoneGroupB_toBorelPVM_eq_stonesEquivB E]
  apply StronglyContUnitaryGroup.ext_of_U
  funext t
  rw [hG t, spectralUnitaryGroup_eq_stoneUnitaryB]
  rfl
end

/-! ### BorelGradeUnbounded §11b additions (identify lens F-I3) -/

namespace BoundedTransformLift

theorem resolventSymbol_I_measurable : Measurable fun t : ℝ => ((t : ℂ) - Complex.I)⁻¹ :=
  (resolventSymbol_uniformContinuous (z := Complex.I) (by simp)).continuous.measurable

theorem norm_resolventSymbol_I_le_one (t : ℝ) : ‖((t : ℂ) - Complex.I)⁻¹‖ ≤ 1 := by
  have h := resolventSymbol_norm_le (z := Complex.I) (by simp) t
  simpa using h

/-- **`resolventAtI` IS `∫ (t − i)⁻¹ dE_T`.** -/
theorem resolventAtI_eq_offDiagOpB [Nontrivial H] (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) :
    resolventAtI T hsa
      = BorelPVM.offDiagOpB (spectralBorelPVMUnbounded T hsa)
          (fun t : ℝ => ((t : ℂ) - Complex.I)⁻¹) resolventSymbol_I_measurable
          norm_resolventSymbol_I_le_one := by
  unfold resolventAtI
  rw [resolvent_eq_offDiagOpB_spectralBorelPVMUnbounded T hsa Complex.I (by simp)]
  exact BorelPVM.offDiagOpB_bound_irrel _ _ _ _ _ _

theorem gramSymbol_measurable :
    Measurable fun t : ℝ => (((‖((t : ℂ) - Complex.I)⁻¹‖ ^ 2 : ℝ)) : ℂ) :=
  Complex.continuous_ofReal.measurable.comp ((resolventSymbol_I_measurable.norm).pow_const 2)

theorem norm_gramSymbol_le_one (t : ℝ) :
    ‖(((‖((t : ℂ) - Complex.I)⁻¹‖ ^ 2 : ℝ)) : ℂ)‖ ≤ 1 := by
  rw [Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg (by positivity)]
  exact pow_le_one₀ (norm_nonneg _) (norm_resolventSymbol_I_le_one t)

/-- **`gramResolvent = R(i)† R(i)` IS `∫ |t − i|⁻² dE_T`.** -/
theorem gramResolvent_eq_offDiagOpB [Nontrivial H] (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) :
    gramResolvent T hsa
      = BorelPVM.offDiagOpB (spectralBorelPVMUnbounded T hsa)
          (fun t : ℝ => (((‖((t : ℂ) - Complex.I)⁻¹‖ ^ 2 : ℝ)) : ℂ))
          gramSymbol_measurable norm_gramSymbol_le_one := by
  unfold gramResolvent
  rw [resolventAtI_eq_offDiagOpB, ContinuousLinearMap.star_eq_adjoint]
  exact BorelPVM.offDiagOpB_adjoint_comp_self _ _ _ _ _ _

theorem tcgSymbol_measurable :
    Measurable fun t : ℝ => ((t : ℂ) - Complex.I)⁻¹
      - Complex.I • (((‖((t : ℂ) - Complex.I)⁻¹‖ ^ 2 : ℝ)) : ℂ) :=
  resolventSymbol_I_measurable.sub (gramSymbol_measurable.const_smul Complex.I)

theorem norm_tcgSymbol_le_two (t : ℝ) :
    ‖((t : ℂ) - Complex.I)⁻¹ - Complex.I • (((‖((t : ℂ) - Complex.I)⁻¹‖ ^ 2 : ℝ)) : ℂ)‖ ≤ 2 := by
  calc ‖((t : ℂ) - Complex.I)⁻¹ - Complex.I • (((‖((t : ℂ) - Complex.I)⁻¹‖ ^ 2 : ℝ)) : ℂ)‖
      ≤ ‖((t : ℂ) - Complex.I)⁻¹‖
          + ‖Complex.I • (((‖((t : ℂ) - Complex.I)⁻¹‖ ^ 2 : ℝ)) : ℂ)‖ := norm_sub_le _ _
    _ ≤ 1 + 1 := by
        refine add_le_add (norm_resolventSymbol_I_le_one t) ?_
        rw [norm_smul, Complex.norm_I, one_mul]
        exact norm_gramSymbol_le_one t
    _ = 2 := by norm_num

/-- **`T_comp_gramResolvent_clm = R(i) − i·gram` IS `∫ ((t − i)⁻¹ − i|t − i|⁻²) dE_T`.** -/
theorem T_comp_gramResolvent_clm_eq_offDiagOpB [Nontrivial H] (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) :
    T_comp_gramResolvent_clm T hsa
      = BorelPVM.offDiagOpB (spectralBorelPVMUnbounded T hsa)
          (fun t : ℝ => ((t : ℂ) - Complex.I)⁻¹
            - Complex.I • (((‖((t : ℂ) - Complex.I)⁻¹‖ ^ 2 : ℝ)) : ℂ))
          tcgSymbol_measurable norm_tcgSymbol_le_two := by
  unfold T_comp_gramResolvent_clm
  rw [resolventAtI_eq_offDiagOpB, gramResolvent_eq_offDiagOpB,
    ← BorelPVM.offDiagOpB_const_smul _ Complex.I _ gramSymbol_measurable norm_gramSymbol_le_one
      (gramSymbol_measurable.const_smul Complex.I)
      (fun t => by rw [norm_smul, Complex.norm_I, one_mul]; exact norm_gramSymbol_le_one t),
    ← BorelPVM.offDiagOpB_sub _ _ _ resolventSymbol_I_measurable norm_resolventSymbol_I_le_one _ _
      tcgSymbol_measurable norm_tcgSymbol_le_two]

end BoundedTransformLift

end PhysProof

#print axioms PhysProof.numberOperatorMax_spectralMeasure_band_one_ne_zero
#print axioms PhysProof.spectralMeasure_Ici_nonzero_of_excited
#print axioms PhysProof.stoneGroupB_toBorelPVM_eq_stonesEquivB
#print axioms PhysProof.eq_stonesEquivB_of_spectralUnitaryGroup
#print axioms PhysProof.BoundedTransformLift.resolventAtI_eq_offDiagOpB
#print axioms PhysProof.BoundedTransformLift.gramResolvent_eq_offDiagOpB
#print axioms PhysProof.BoundedTransformLift.T_comp_gramResolvent_clm_eq_offDiagOpB
