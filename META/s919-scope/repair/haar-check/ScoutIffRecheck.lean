import PhysProof.Targets.MassGapFromLattice

set_option autoImplicit false

open private transferMatrix_contraction_axiom from PhysProof.Targets.MassGapFromLattice

open MeasureTheory

namespace S919ContractionNorm

open PhysProof

/-- Step 1: the temporal action vanishes for `β = 1`, `trace ≡ 1`, `n = 1`. -/
theorem action_zero {G : Type*} [TopologicalSpace G] [Group G] [IsTopologicalGroup G]
    [CompactSpace G] [CompactSimpleLieGroup G]
    (U U' : SpatialGaugeConfig G 1) (V : SpatialSite 1 → G) :
    temporalPlaquetteAction (N := 1) (1 : ℝ) (fun _ : G => (1 : ℝ)) 1 U U' V = 0 := by
  simp [temporalPlaquetteAction]

theorem integral_one_complex {α : Type*} [MeasurableSpace α] (μ : Measure α) :
    ∫ _ : α, (1 : ℂ) ∂μ = (μ.real Set.univ : ℂ) := by
  rw [integral_const]
  exact (Complex.real_smul (x := μ.real Set.univ) (z := 1)).trans (mul_one _)

variable {G : Type*} [TopologicalSpace G] [Group G] [IsTopologicalGroup G]
    [CompactSpace G] [MeasurableSpace G] [BorelSpace G] [CompactSimpleLieGroup G]
    [SecondCountableTopology G]

instance finSp (N : ℕ) : IsFiniteMeasure (spatialHaarMeasure G N) := by
  unfold spatialHaarMeasure
  exact Measure.pi.instIsFiniteMeasure _

/-- the constant state `1` -/
noncomputable def one : TimesliceHilbert G 1 :=
  (memLp_const (1 : ℂ) : MemLp (fun _ : SpatialGaugeConfig G 1 => (1 : ℂ)) 2
    (spatialHaarMeasure G 1)).toLp (fun _ => (1 : ℂ))

theorem one_ae : (one (G := G)).toFun =ᵐ[spatialHaarMeasure G 1] fun _ => (1 : ℂ) :=
  MemLp.coeFn_toLp _

theorem fun_eq :
    transferMatrixFun (N := 1) (1 : ℝ) (fun _ : G => (1 : ℝ)) 1 (one (G := G)).toFun =
      fun _ => (((Measure.pi (fun _ : SpatialSite 1 => (Measure.haar : Measure G))).real Set.univ
        * (spatialHaarMeasure G 1).real Set.univ : ℝ) : ℂ) := by
  funext U
  unfold transferMatrixFun
  simp only [action_zero, Complex.ofReal_zero, mul_zero, neg_zero, Complex.exp_zero]
  have h1 : ∫ U', (one (G := G)).toFun U' ∂(spatialHaarMeasure G 1) =
      (((spatialHaarMeasure G 1).real Set.univ : ℝ) : ℂ) := by
    rw [integral_congr_ae (one_ae (G := G))]
    exact integral_one_complex _
  rw [integral_one_complex]
  refine (integral_const_mul (μ := spatialHaarMeasure G 1) _ (one (G := G)).toFun).trans ?_
  erw [h1]
  push_cast
  rfl

omit [SecondCountableTopology G] [CompactSimpleLieGroup G] in
/-- `Measure.haar` always has total mass `≥ 1` (it normalises SOME positive compact to 1). -/
theorem one_le_haar_univ : 1 ≤ (Measure.haar : Measure G) Set.univ := by
  unfold Measure.haar
  calc (1 : ENNReal) = Measure.haarMeasure (Classical.arbitrary _) _ :=
        Measure.haarMeasure_self.symm
    _ ≤ _ := measure_mono (Set.subset_univ _)

omit [SecondCountableTopology G] [CompactSimpleLieGroup G] in
theorem haar_le_pi_univ (ι : Type*) [Fintype ι] (i0 : ι) :
    (Measure.haar : Measure G) Set.univ ≤
      (Measure.pi (fun _ : ι => (Measure.haar : Measure G))) Set.univ := by
  rw [Measure.pi_univ]
  exact Finset.single_le_prod' (fun _ _ => one_le_haar_univ) (Finset.mem_univ i0)

/-- **Main lemma.** If the contraction bound holds for the single state `1`
    at `N = 1, β = 1, trace ≡ 1, n = 1`, then `Measure.haar` is a probability measure. -/
theorem haar_univ_le_one_of_contraction
    (hax : ‖transferMatrix (N := 1) (1 : ℝ) (fun _ : G => (1 : ℝ)) 1 continuous_const
        (one (G := G))‖ ≤ ‖(one (G := G))‖) :
    (Measure.haar : Measure G) Set.univ ≤ 1 := by
  set μs := spatialHaarMeasure G 1 with hμs
  set mt := (Measure.pi (fun _ : SpatialSite 1 => (Measure.haar : Measure G))) Set.univ
    with hmt
  set ms := μs Set.univ with hms
  set h := (Measure.haar : Measure G) Set.univ with hh
  have hT : ‖transferMatrix (N := 1) (1 : ℝ) (fun _ : G => (1 : ℝ)) 1 continuous_const
        (one (G := G))‖ =
      (eLpNorm (transferMatrixFun (N := 1) (1 : ℝ) (fun _ : G => (1 : ℝ)) 1
        (one (G := G)).toFun) 2 μs).toReal :=
    Lp.norm_toLp _ _
  have hO : ‖(one (G := G))‖ = (eLpNorm (fun _ : SpatialGaugeConfig G 1 => (1 : ℂ)) 2 μs).toReal :=
    Lp.norm_toLp _ _
  have h1h : 1 ≤ h := one_le_haar_univ
  have hmt_ge : h ≤ mt := haar_le_pi_univ (SpatialSite 1) (fun _ => 0)
  have hms_ge : h ≤ ms := haar_le_pi_univ (SpatialLink 1) ⟨fun _ => 0, 0⟩
  have hμs0 : μs ≠ 0 := by
    intro h0
    have : ms = 0 := by rw [hms, h0]; rfl
    have : (1 : ENNReal) ≤ 0 := this ▸ (h1h.trans hms_ge)
    exact absurd this (by norm_num)
  have hfinh : h ≠ ⊤ := measure_ne_top _ _
  have hfint : mt ≠ ⊤ := measure_ne_top _ _
  have hfins : ms ≠ ⊤ := measure_ne_top _ _
  rw [hT, hO, fun_eq, eLpNorm_const _ (by norm_num) hμs0,
    eLpNorm_const _ (by norm_num) hμs0] at hax
  set a := μs Set.univ ^ (1 / (2 : ENNReal).toReal) with ha
  have ha_pos : 0 < a.toReal := by
    apply ENNReal.toReal_pos
    · rw [ha]
      exact (ENNReal.rpow_pos (pos_iff_ne_zero.2 (by
        intro h0; apply hμs0; exact Measure.measure_univ_eq_zero.1 h0)) (measure_ne_top _ _)).ne'
    · rw [ha]
      exact ENNReal.rpow_ne_top_of_nonneg (by norm_num) (measure_ne_top _ _)
  rw [ENNReal.toReal_mul, ENNReal.toReal_mul, toReal_enorm, toReal_enorm, norm_one, one_mul]
    at hax
  have hc0 := (mul_le_iff_le_one_left ha_pos).1 hax
  rw [Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg (by positivity)] at hc0
  have hc : mt.toReal * ms.toReal ≤ 1 := hc0
  have hmt1 : h.toReal ≤ mt.toReal := ENNReal.toReal_mono hfint hmt_ge
  have hms1 : 1 ≤ ms.toReal := by
    have := ENNReal.toReal_mono hfins (h1h.trans hms_ge)
    simpa using this
  have hh0 : 0 ≤ h.toReal := ENNReal.toReal_nonneg
  have : h.toReal ≤ 1 := by nlinarith
  calc h = ENNReal.ofReal h.toReal := (ENNReal.ofReal_toReal hfinh).symm
    _ ≤ ENNReal.ofReal 1 := ENNReal.ofReal_le_ofReal this
    _ = 1 := ENNReal.ofReal_one

omit [SecondCountableTopology G] [CompactSimpleLieGroup G] in
theorem haar_univ_eq_one_of_le (hle : (Measure.haar : Measure G) Set.univ ≤ 1) :
    (Measure.haar : Measure G) Set.univ = 1 :=
  le_antisymm hle one_le_haar_univ

/-! ### Converse: with a probability Haar measure the contraction IS a theorem -/

omit [MeasurableSpace G] [BorelSpace G] [SecondCountableTopology G] in
theorem action_nonneg {β : ℝ} (hβ : 0 < β) (trace : G → ℝ) (n : ℕ)
    (hb : ∀ g, trace g ≤ (n : ℝ)) {N : ℕ} (U U' : SpatialGaugeConfig G N)
    (V : SpatialSite N → G) :
    0 ≤ temporalPlaquetteAction (N := N) β trace n U U' V := by
  unfold temporalPlaquetteAction
  apply mul_nonneg hβ.le
  apply Finset.sum_nonneg
  intro x _
  apply Finset.sum_nonneg
  intro i _
  rcases Nat.eq_zero_or_pos n with hn | hn
  · subst hn
    simp
  · have hnR : (0 : ℝ) < n := by exact_mod_cast hn
    have := hb (temporalPlaquetteHolonomy U U' V x i)
    rw [sub_nonneg, one_div, inv_mul_le_iff₀ hnR, mul_one]
    exact this

theorem kernel_norm_le_one {β : ℝ} (hβ : 0 < β) {S : ℝ} (hS : 0 ≤ S) :
    ‖Complex.exp (-((β : ℂ) * (S : ℂ)))‖ ≤ 1 := by
  rw [Complex.norm_exp]
  have : (-((β : ℂ) * (S : ℂ))).re = -(β * S) := by simp
  rw [this, Real.exp_le_one_iff]
  nlinarith [mul_nonneg hβ.le hS]

theorem contraction_of_probability [IsProbabilityMeasure (Measure.haar : Measure G)]
    {N : ℕ} (β : ℝ) (trace : G → ℝ) (n : ℕ) (htrace : Continuous trace)
    (hb : ∀ g, trace g ≤ (n : ℝ)) (hβ : 0 < β) (ψ : TimesliceHilbert G N) :
    ‖transferMatrix (N := N) β trace n htrace ψ‖ ≤ ‖ψ‖ := by
  haveI hPs : IsProbabilityMeasure (spatialHaarMeasure G N) := by
    unfold spatialHaarMeasure
    exact Measure.pi.instIsProbabilityMeasure _
  haveI hPt : IsProbabilityMeasure
      (Measure.pi fun _ : SpatialSite N => (Measure.haar : Measure G)) := inferInstance
  have hK : ∀ U U' : SpatialGaugeConfig G N,
      ‖∫ V : SpatialSite N → G,
        Complex.exp (-((β : ℂ) * ↑(temporalPlaquetteAction β trace n U U' V)))
        ∂(Measure.pi fun _ : SpatialSite N => (Measure.haar : Measure G))‖ ≤ 1 := by
    intro U U'
    have := norm_integral_le_of_norm_le_const
      (μ := Measure.pi fun _ : SpatialSite N => (Measure.haar : Measure G)) (C := 1)
      (Filter.Eventually.of_forall fun V =>
        kernel_norm_le_one hβ (action_nonneg hβ trace n hb U U' V))
    rwa [probReal_univ, mul_one] at this
  have hψmeas : AEStronglyMeasurable ψ.toFun (spatialHaarMeasure G N) :=
    (Lp.memLp (show Lp ℂ 2 (spatialHaarMeasure G N) from ψ)).aestronglyMeasurable
  have hψint : Integrable ψ.toFun (spatialHaarMeasure G N) :=
    (Lp.memLp (show Lp ℂ 2 (spatialHaarMeasure G N) from ψ)).integrable one_le_two
  have hpt : ∀ U, ‖transferMatrixFun β trace n ψ.toFun U‖ ≤
      ∫ U', ‖ψ.toFun U'‖ ∂(spatialHaarMeasure G N) := by
    intro U
    unfold transferMatrixFun
    refine norm_integral_le_of_norm_le hψint.norm (Filter.Eventually.of_forall fun U' => ?_)
    refine (norm_mul_le _ _).trans ?_
    calc _ ≤ 1 * ‖ψ.toFun U'‖ := mul_le_mul_of_nonneg_right (hK U U') (norm_nonneg _)
      _ = ‖ψ.toFun U'‖ := one_mul _
  have hL1L2 : ∫ U', ‖ψ.toFun U'‖ ∂(spatialHaarMeasure G N) ≤ ‖ψ‖ := by
    rw [integral_norm_eq_lintegral_enorm hψmeas, ← eLpNorm_one_eq_lintegral_enorm]
    have h12 := eLpNorm_le_eLpNorm_of_exponent_le (μ := spatialHaarMeasure G N)
      (p := 1) (q := 2) (by norm_num) hψmeas
    have hψnorm : ‖ψ‖ = (eLpNorm ψ.toFun 2 (spatialHaarMeasure G N)).toReal :=
      Lp.norm_def _
    rw [hψnorm]
    exact ENNReal.toReal_mono (Lp.eLpNorm_ne_top _) h12
  have hT : ‖transferMatrix (N := N) β trace n htrace ψ‖ =
      (eLpNorm (transferMatrixFun β trace n ψ.toFun) 2 (spatialHaarMeasure G N)).toReal :=
    Lp.norm_toLp _ _
  rw [hT]
  have hb2 := eLpNorm_le_of_ae_bound (p := 2) (μ := spatialHaarMeasure G N)
    (Filter.Eventually.of_forall fun U => (hpt U).trans hL1L2)
  rw [measure_univ, ENNReal.one_rpow, one_mul] at hb2
  calc _ ≤ (ENNReal.ofReal ‖ψ‖).toReal := ENNReal.toReal_mono ENNReal.ofReal_ne_top hb2
    _ = ‖ψ‖ := ENNReal.toReal_ofReal (norm_nonneg _)

end S919ContractionNorm

namespace PhysProof

universe u

/-- **Hypothesis form.** The statement of `transferMatrix_contraction_axiom`, copied verbatim,
    forces `Measure.haar` to be a probability measure on every group in its instance stack. -/
theorem transferMatrix_contraction_statement_forces_probability_haar
    (hstmt : ∀ {G : Type u}
      [TopologicalSpace G] [Group G] [IsTopologicalGroup G]
      [CompactSpace G] [MeasurableSpace G] [BorelSpace G] [CompactSimpleLieGroup G]
      [SecondCountableTopology G]
      {N : ℕ} (β : ℝ) (trace : G → ℝ) (n : ℕ)
      (htrace : Continuous trace)
      (_htrace_bound : ∀ g, trace g ≤ (n : ℝ))
      (_hβ : 0 < β)
      (ψ : TimesliceHilbert G N),
      ‖transferMatrix (N := N) β trace n htrace ψ‖ ≤ ‖ψ‖)
    (G : Type u) [TopologicalSpace G] [Group G] [IsTopologicalGroup G]
    [CompactSpace G] [MeasurableSpace G] [BorelSpace G] [CompactSimpleLieGroup G]
    [SecondCountableTopology G] :
    (MeasureTheory.Measure.haar : MeasureTheory.Measure G) Set.univ = 1 :=
  S919ContractionNorm.haar_univ_eq_one_of_le
    (S919ContractionNorm.haar_univ_le_one_of_contraction
      (hstmt (N := 1) (1 : ℝ) (fun _ : G => (1 : ℝ)) 1 continuous_const
        (fun _ => by norm_num) one_pos S919ContractionNorm.one))

/-- The verbatim copy above IS the statement of the private axiom (checked by the kernel). -/
theorem contraction_copy_is_axiom : ∀ {G : Type u}
      [TopologicalSpace G] [Group G] [IsTopologicalGroup G]
      [CompactSpace G] [MeasurableSpace G] [BorelSpace G] [CompactSimpleLieGroup G]
      [SecondCountableTopology G]
      {N : ℕ} (β : ℝ) (trace : G → ℝ) (n : ℕ)
      (htrace : Continuous trace)
      (_htrace_bound : ∀ g, trace g ≤ (n : ℝ))
      (_hβ : 0 < β)
      (ψ : TimesliceHilbert G N),
      ‖transferMatrix (N := N) β trace n htrace ψ‖ ≤ ‖ψ‖ :=
  @transferMatrix_contraction_axiom

/-- ... and of its public wrapper `transferMatrix_contraction`. -/
theorem contraction_copy_is_public : ∀ {G : Type u}
      [TopologicalSpace G] [Group G] [IsTopologicalGroup G]
      [CompactSpace G] [MeasurableSpace G] [BorelSpace G] [CompactSimpleLieGroup G]
      [SecondCountableTopology G]
      {N : ℕ} (β : ℝ) (trace : G → ℝ) (n : ℕ)
      (htrace : Continuous trace)
      (_htrace_bound : ∀ g, trace g ≤ (n : ℝ))
      (_hβ : 0 < β)
      (ψ : TimesliceHilbert G N),
      ‖transferMatrix (N := N) β trace n htrace ψ‖ ≤ ‖ψ‖ :=
  @PhysProof.transferMatrix_contraction

/-- **Live form.** The axiom itself pins down the arbitrary normalisation of `Measure.haar`:
    `Measure.haar = haarMeasure (Classical.arbitrary _)` must have total mass 1, i.e. the
    `Classical.choice`-selected positive compact must have full measure. -/
theorem transferMatrix_contraction_axiom_forces_probability_haar
    (G : Type u) [TopologicalSpace G] [Group G] [IsTopologicalGroup G]
    [CompactSpace G] [MeasurableSpace G] [BorelSpace G] [CompactSimpleLieGroup G]
    [SecondCountableTopology G] :
    (MeasureTheory.Measure.haar : MeasureTheory.Measure G) Set.univ = 1 :=
  transferMatrix_contraction_statement_forces_probability_haar
    (@transferMatrix_contraction_axiom) G

/-- **Exact characterisation.** The axiom's statement holds iff `Measure.haar` is a probability
    measure on every group carrying the instance stack. -/
theorem transferMatrix_contraction_statement_iff_probability_haar :
    (∀ {G : Type u}
      [TopologicalSpace G] [Group G] [IsTopologicalGroup G]
      [CompactSpace G] [MeasurableSpace G] [BorelSpace G] [CompactSimpleLieGroup G]
      [SecondCountableTopology G]
      {N : ℕ} (β : ℝ) (trace : G → ℝ) (n : ℕ)
      (htrace : Continuous trace)
      (_htrace_bound : ∀ g, trace g ≤ (n : ℝ))
      (_hβ : 0 < β)
      (ψ : TimesliceHilbert G N),
      ‖transferMatrix (N := N) β trace n htrace ψ‖ ≤ ‖ψ‖) ↔
    (∀ (G : Type u) [TopologicalSpace G] [Group G] [IsTopologicalGroup G]
      [CompactSpace G] [MeasurableSpace G] [BorelSpace G] [CompactSimpleLieGroup G]
      [SecondCountableTopology G],
      (MeasureTheory.Measure.haar : MeasureTheory.Measure G) Set.univ = 1) := by
  constructor
  · intro hstmt G _ _ _ _ _ _ _ _
    exact transferMatrix_contraction_statement_forces_probability_haar hstmt G
  · intro hP G _ _ _ _ _ _ _ _ N β trace n htrace hb hβ ψ
    haveI : MeasureTheory.IsProbabilityMeasure (MeasureTheory.Measure.haar : MeasureTheory.Measure G) :=
      ⟨hP G⟩
    exact S919ContractionNorm.contraction_of_probability β trace n htrace hb hβ ψ

end PhysProof

#print axioms S919ContractionNorm.contraction_of_probability
#print axioms PhysProof.transferMatrix_contraction_statement_iff_probability_haar
#print axioms S919ContractionNorm.haar_univ_le_one_of_contraction
#print axioms PhysProof.transferMatrix_contraction_statement_forces_probability_haar
#print axioms PhysProof.contraction_copy_is_axiom
#print axioms PhysProof.transferMatrix_contraction_axiom_forces_probability_haar
