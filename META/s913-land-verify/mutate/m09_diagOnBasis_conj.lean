/- mutate lens, M0 base: `_m` copies of the NEW declarations of 460a785f1 with their
   proofs copied verbatim. Every mutant below is a single semantic edit of this file. -/
import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded

open MeasureTheory Filter

namespace PhysProof

namespace UnboundedOperator

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

theorem norm_le_of_mem_resolventSet_m (T : UnboundedOperator H) (z : ℂ)
    (hz : z ∈ T.resolventSet) :
    ∃ C : ℝ, 0 ≤ C ∧ ∀ x : T.domain, ‖(x : H)‖ ≤ C * ‖T.shiftByScalar z x‖ := by
  obtain ⟨hbij, R, hR⟩ := hz
  refine ⟨‖R‖, norm_nonneg _, fun x => ?_⟩
  obtain ⟨x', hx'1, hx'2⟩ := hR (T.shiftByScalar z x)
  have hxx : x' = x := hbij.1 hx'1
  rw [hxx] at hx'2
  rw [← hx'2]
  exact R.le_opNorm _

end UnboundedOperator

namespace BorelPVM

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

open ProjectionValuedMeasure (symTrunc symTrunc_measurable symTrunc_norm_le symTrunc_eq_of_le
  symTrunc_tendsto norm_symTrunc_sub_le_of_ge norm_symTrunc_le symTrunc_conj
  symBddSet symBddSet_measurable symBddSet_monotone symBddSet_iUnion)

theorem unbOperatorB_eq_ofContinuousLinearMap_m (E : BorelPVM H) (f : ℝ → ℂ) {C : ℝ}
    (hf : Measurable f) (hb : ∀ t, ‖f t‖ ≤ C) :
    unbOperatorB E f hf = UnboundedOperator.ofContinuousLinearMap (offDiagOpB E f hf hb) := by
  apply UnboundedOperator.ext
  ext ⟨a, b⟩
  constructor
  · rintro ⟨⟨x, hx⟩, hxy⟩
    refine ⟨⟨x, Submodule.mem_top⟩, ?_⟩
    rw [← hxy]
    show (x, offDiagOpB E f hf hb x) = (x, unbOpB E f hf x)
    rw [unbOpB_eq_offDiagOpB E f hf hb x]
  · rintro ⟨⟨x, hx⟩, hxy⟩
    refine ⟨⟨x, mem_unbDomainB_of_bounded E hf hb x⟩, ?_⟩
    rw [← hxy]
    show (x, unbOpB E f hf x) = (x, offDiagOpB E f hf hb x)
    rw [unbOpB_eq_offDiagOpB E f hf hb x]

theorem eq_unbOperatorB_of_dom_tie_m (T : UnboundedOperator H) (E : BorelPVM H)
    (hdom : ∀ x : H, x ∈ (T.domain : Set H)
      ↔ Integrable (fun lam : ℝ => lam ^ 2) (scalarPVMMeasureB E x))
    (htie : ∀ (x y : T.domain),
      @inner ℂ H _ (T.toFun x) (↑y : H)
        = offDiagIntegralB E (fun lam => (lam : ℂ)) (↑x : H) (↑y : H)) :
    T = unbOperatorB E idℂ idℂ_measurable := by
  have hmem : ∀ x : H, x ∈ T.domain ↔ x ∈ unbDomainB E idℂ := by
    intro x
    rw [mem_unbDomainB]
    simp only [norm_idℂ_sq]
    exact hdom x
  have hval : ∀ (x : H) (hx : x ∈ T.domain),
      T.toFun ⟨x, hx⟩ = unbOpB E idℂ idℂ_measurable x := by
    intro x hx
    refine T.domain_dense.eq_of_inner_left ℂ (fun y hy => ?_)
    have h1 := htie ⟨x, hx⟩ ⟨y, hy⟩
    have h2 := inner_unbOpB E idℂ idℂ_measurable ((hmem y).mp hy) ((hmem x).mp hx)
    have h3 := unbOpB_symmetric E idℂ idℂ_measurable idℂ_real ((hmem x).mp hx) ((hmem y).mp hy)
    rw [h3, h2]
    exact h1
  apply UnboundedOperator.ext
  ext ⟨a, b⟩
  constructor
  · rintro ⟨⟨x, hx⟩, hxy⟩
    refine ⟨⟨x, (hmem x).mp hx⟩, ?_⟩
    rw [← hxy]
    show (x, unbOpB E idℂ idℂ_measurable x) = (x, T.toFun ⟨x, hx⟩)
    rw [hval x hx]
  · rintro ⟨⟨x, hx⟩, hxy⟩
    refine ⟨⟨x, (hmem x).mpr hx⟩, ?_⟩
    rw [← hxy]
    show (x, T.toFun ⟨x, (hmem x).mpr hx⟩) = (x, unbOpB E idℂ idℂ_measurable x)
    rw [hval x]

theorem unbOperatorB_dirac_iIdℂ_not_selfAdjoint_m [Nontrivial H] :
    ¬ (unbOperatorB (dirac (H := H) 1) iIdℂ iIdℂ_measurable).IsSelfAdjoint := by
  intro hsa
  obtain ⟨x, hx0⟩ := exists_ne (0 : H)
  set T := unbOperatorB (dirac (H := H) 1) iIdℂ iIdℂ_measurable with hT
  have hxdom : x ∈ T.domain := mem_unbDomainB_dirac_iIdℂ 1 x
  have hmem : x ∈ T.adjointDomain := by
    have h := hsa.1
    rw [← SetLike.mem_coe, ← h]
    exact hxdom
  have hval := hsa.2 ⟨x, hxdom⟩ hmem
  have hspec := (⟨x, hmem⟩ : T.adjointDomain).property.choose_spec ⟨x, hxdom⟩
  rw [hval] at hspec
  have hTx : T.toFun ⟨x, hxdom⟩ = unbOpB (dirac 1) iIdℂ iIdℂ_measurable x := rfl
  rw [hTx] at hspec
  have h1 : @inner ℂ H _ x (unbOpB (dirac 1) iIdℂ iIdℂ_measurable x)
      = Complex.I * @inner ℂ H _ x x := inner_unbOpB_dirac_iIdℂ x x
  have h2 : @inner ℂ H _ (unbOpB (dirac 1) iIdℂ iIdℂ_measurable x) x
      = -Complex.I * @inner ℂ H _ x x := by
    rw [← inner_conj_symm, h1, map_mul, Complex.conj_I, inner_conj_symm]
  rw [h1, h2] at hspec
  have h0 : @inner ℂ H _ x x = 0 := by
    have h2I : (2 * Complex.I) * @inner ℂ H _ x x = 0 := by linear_combination hspec
    exact (mul_eq_zero.mp h2I).resolve_left (mul_ne_zero two_ne_zero Complex.I_ne_zero)
  exact hx0 (inner_self_eq_zero.mp h0)

theorem representsBW_iff_dom_tie_m (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : BorelPVM H) :
    BoundedTransformLift.RepresentsBW T hsa E ↔
      ((∀ x : H, x ∈ (T.domain : Set H)
          ↔ Integrable (fun lam : ℝ => lam ^ 2) (scalarPVMMeasureB E x)) ∧
       ∀ (x y : T.domain),
         @inner ℂ H _ (T.toFun x) (↑y : H)
           = offDiagIntegralB E (fun lam => (lam : ℂ)) (↑x : H) (↑y : H)) := by
  constructor
  · rintro ⟨⟨hdom, -⟩, htie⟩
    exact ⟨hdom, htie⟩
  · rintro ⟨hdom, htie⟩
    exact representsBW_of_eq_unbOperatorB T hsa E (eq_unbOperatorB_of_dom_tie T E hdom htie)

open BothSlotsControl UnboundedOperator in
theorem inner_unbOpB_y_arbitrary_false_m :
    ¬ (∀ (E : BorelPVM DiagH) (f : ℝ → ℂ) (hf : Measurable f) (x y : DiagH),
        x ∈ unbDomainB E f →
        @inner ℂ DiagH _ y (unbOpB E f hf x) = offDiagIntegralB E f y x) := by
  intro h
  have := h EC fsq fsq_measurable x0 yC x0_mem
  rw [unbOpB_EC_x0, inner_yC_x0, offDiagIntegralB_EC_yC_x0] at this
  exact one_ne_zero this

theorem norm_unbOpB_idℂ_sub_smul_le_of_band_m (E : BorelPVM H) (r δ : ℝ) (hδ : 0 < δ) (w : H) :
    ‖unbOpB E idℂ idℂ_measurable ((E.proj (Set.Ioo (r - δ) (r + δ)) measurableSet_Ioo).toClm w)
        - (r : ℂ) • (E.proj (Set.Ioo (r - δ) (r + δ)) measurableSet_Ioo).toClm w‖
      ≤ δ * ‖(E.proj (Set.Ioo (r - δ) (r + δ)) measurableSet_Ioo).toClm w‖ := by
  set B := Set.Ioo (r - δ) (r + δ) with hBdef
  set n : ℕ := ⌈|r| + δ⌉₊ with hndef
  have hBn : B ⊆ symBddSet idℂ n := Ioo_subset_symBddSet_idℂ r δ
  set x := (E.proj B measurableSet_Ioo).toClm w with hxdef
  have hAx : (E.proj (symBddSet idℂ n) (symBddSet_measurable idℂ_measurable n)).toClm x = x :=
    proj_symBddSet_proj_of_subset E idℂ idℂ_measurable n measurableSet_Ioo hBn w
  have hTx : unbOpB E idℂ idℂ_measurable x
      = offDiagOpB E (symTrunc idℂ n) (symTrunc_measurable idℂ_measurable n)
          (symTrunc_norm_le idℂ n) x := by
    conv_lhs => rw [← hAx]
    exact unbOpB_proj_symBddSet E idℂ idℂ_measurable n x
  set g : ℝ → ℂ := fun t => symTrunc idℂ n t - (r : ℂ) with hgdef
  have hgm : Measurable g := (symTrunc_measurable idℂ_measurable n).sub measurable_const
  have hgb : ∀ t, ‖g t‖ ≤ (n : ℝ) + ‖(r : ℂ)‖ := fun t =>
    (norm_sub_le _ _).trans (add_le_add (symTrunc_norm_le idℂ n t) le_rfl)
  have hrc : ∀ _t : ℝ, ‖(r : ℂ)‖ ≤ ‖(r : ℂ)‖ := fun _ => le_rfl
  have hval : unbOpB E idℂ idℂ_measurable x - (r : ℂ) • x = offDiagOpB E g hgm hgb x := by
    rw [hTx]
    have h1 : offDiagOpB E g hgm hgb
        = offDiagOpB E (symTrunc idℂ n) (symTrunc_measurable idℂ_measurable n)
            (symTrunc_norm_le idℂ n) - (r : ℂ) • (1 : H →L[ℂ] H) := by
      rw [← offDiagOpB_const E (r : ℂ) measurable_const hrc]
      exact offDiagOpB_sub E (symTrunc idℂ n) (fun _ => (r : ℂ))
        (symTrunc_measurable idℂ_measurable n) (symTrunc_norm_le idℂ n)
        measurable_const hrc hgm hgb
    rw [h1]
    simp
  have hsq : ‖offDiagOpB E g hgm hgb x‖ ^ 2
      = ∫ t, ‖g t‖ ^ 2 ∂((scalarPVMMeasureB E w).restrict B) := by
    rw [norm_offDiagOpB_apply_sq, hxdef, scalarPVMMeasureB_proj E w measurableSet_Ioo]
  have hpt : ∀ t ∈ B, ‖g t‖ ^ 2 ≤ δ ^ 2 := by
    intro t ht
    have htn : ‖idℂ t‖ ≤ (n : ℝ) := hBn ht
    have hg : g t = ((t - r : ℝ) : ℂ) := by
      show symTrunc idℂ n t - (r : ℂ) = _
      rw [symTrunc_eq_of_le htn]
      simp [idℂ]
    rw [hg, Complex.norm_real, Real.norm_eq_abs]
    have : |t - r| ≤ δ := by
      rw [abs_le]; constructor <;> linarith [ht.1, ht.2]
    exact pow_le_pow_left₀ (abs_nonneg _) this 2
  have hint : ∫ t, ‖g t‖ ^ 2 ∂((scalarPVMMeasureB E w).restrict B)
      ≤ ∫ _t, δ ^ 2 ∂((scalarPVMMeasureB E w).restrict B) := by
    refine integral_mono_ae ?_ (integrable_const _) ?_
    · refine (integrable_const (((n : ℝ) + ‖(r : ℂ)‖) ^ 2)).mono'
        (hgm.norm.pow_const 2).aestronglyMeasurable (Eventually.of_forall fun t => ?_)
      rw [Real.norm_eq_abs, abs_of_nonneg (by positivity)]
      exact pow_le_pow_left₀ (norm_nonneg _) (hgb t) 2
    · exact (ae_restrict_iff' measurableSet_Ioo).mpr (Eventually.of_forall hpt)
  rw [integral_const, measureReal_restrict_apply_univ] at hint
  have hreal : (scalarPVMMeasureB E w).real B = ‖x‖ ^ 2 := by
    rw [measureReal_def, scalarPVMMeasureB_apply E w B measurableSet_Ioo,
      ENNReal.toReal_ofReal (mul_self_nonneg _), sq]
  rw [hreal, smul_eq_mul] at hint
  have hfinal : ‖unbOpB E idℂ idℂ_measurable x - (r : ℂ) • x‖ ^ 2 ≤ (δ * ‖x‖) ^ 2 := by
    rw [hval, hsq]
    calc _ ≤ ‖x‖ ^ 2 * δ ^ 2 := hint
      _ = (δ * ‖x‖) ^ 2 := by ring
  exact (pow_le_pow_iff_left₀ (norm_nonneg _) (by positivity) two_ne_zero).mp hfinal

theorem exists_band_proj_zero_of_mem_resolventSet_m (E : BorelPVM H) (r : ℝ)
    (hr : (r : ℂ) ∈ (unbOperatorB E idℂ idℂ_measurable).resolventSet) :
    ∃ δ : ℝ, 0 < δ ∧
      E.proj (Set.Ioo (r - δ) (r + δ)) measurableSet_Ioo = OrthogonalProjection.zero := by
  obtain ⟨C, hC0, hC⟩ := UnboundedOperator.norm_le_of_mem_resolventSet _ _ hr
  set δ : ℝ := 1 / (2 * (C + 1)) with hδdef
  have hδ : 0 < δ := by positivity
  have hCδ : C * δ < 1 := by
    rw [hδdef, mul_one_div, div_lt_one (by positivity)]
    linarith
  refine ⟨δ, hδ, proj_eq_zero_of_forall_apply E measurableSet_Ioo (fun w => ?_)⟩
  set x := (E.proj (Set.Ioo (r - δ) (r + δ)) measurableSet_Ioo).toClm w with hxdef
  have hx : x ∈ (unbOperatorB E idℂ idℂ_measurable).domain :=
    proj_mem_unbDomainB_of_subset E idℂ idℂ_measurable _ measurableSet_Ioo
      (Ioo_subset_symBddSet_idℂ r δ) w
  have h1 := hC ⟨x, hx⟩
  have h2 : ‖(unbOperatorB E idℂ idℂ_measurable).shiftByScalar (r : ℂ) ⟨x, hx⟩‖
      ≤ δ * ‖x‖ := by
    show ‖unbOpB E idℂ idℂ_measurable x - (r : ℂ) • x‖ ≤ δ * ‖x‖
    exact norm_unbOpB_idℂ_sub_smul_le_of_band E r δ hδ w
  have h3 : ‖x‖ ≤ C * δ * ‖x‖ := by
    calc ‖x‖ ≤ C * ‖(unbOperatorB E idℂ idℂ_measurable).shiftByScalar (r : ℂ) ⟨x, hx⟩‖ := h1
      _ ≤ C * (δ * ‖x‖) := by gcongr
      _ = C * δ * ‖x‖ := by ring
  have h4 : ‖x‖ ≤ 0 := by nlinarith [norm_nonneg x]
  exact norm_le_zero_iff.mp h4

theorem proj_Ioo_eq_zero_of_forall_band_m (E : BorelPVM H) (a b : ℝ)
    (h : ∀ r ∈ Set.Ioo a b, ∃ δ : ℝ, 0 < δ ∧
      E.proj (Set.Ioo (r - δ) (r + δ)) measurableSet_Ioo = OrthogonalProjection.zero) :
    E.proj (Set.Ioo a b) measurableSet_Ioo = OrthogonalProjection.zero := by
  have h' : ∀ r : ℝ, ∃ δ : ℝ, 0 < δ ∧ (r ∈ Set.Ioo a b →
      E.proj (Set.Ioo (r - δ) (r + δ)) measurableSet_Ioo = OrthogonalProjection.zero) := by
    intro r
    by_cases hr : r ∈ Set.Ioo a b
    · obtain ⟨δ, hδ, hz⟩ := h r hr
      exact ⟨δ, hδ, fun _ => hz⟩
    · exact ⟨1, one_pos, fun hr' => absurd hr' hr⟩
  choose δ hδpos hδzero using h'
  have hnhds : ∀ r ∈ Set.Ioo a b,
      (fun r => Set.Ioo (r - δ r) (r + δ r)) r ∈ nhdsWithin r (Set.Ioo a b) := by
    intro r _
    exact mem_nhdsWithin_of_mem_nhds
      (Ioo_mem_nhds (by linarith [hδpos r]) (by linarith [hδpos r]))
  obtain ⟨t, hts, htc, hcover⟩ :=
    TopologicalSpace.countable_cover_nhdsWithin (f := fun r => Set.Ioo (r - δ r) (r + δ r)) hnhds
  refine proj_eq_zero_of_forall_measure_zero E measurableSet_Ioo (fun x => ?_)
  refine measure_mono_null hcover ?_
  refine (measure_biUnion_null_iff htc).mpr (fun r hr => ?_)
  exact scalarPVMMeasureB_eq_zero_of_proj_zero E measurableSet_Ioo (hδzero r (hts hr)) x

open ProjectionValuedMeasure (simpleSymbol simpleSymbol_measurable simpleSymbol_norm_le
  stepSymbol) in
theorem stepApprox_eq_offDiagOpB_m (E : BorelPVM H) (f : ℝ → ℂ) (n : ℕ) :
    stepApprox E f n
      = offDiagOpB E (stepSymbol f n)
          (simpleSymbol_measurable _ _ _ (fun _ => measurableSet_Ico))
          (simpleSymbol_norm_le _ _ _) := by
  unfold stepSymbol
  rw [offDiagOpB_simpleSymbol]
  rfl

end BorelPVM

section DiagonalOnBasis

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
variable {ι : Type*} [Nonempty ι]

open UnboundedOperator in
theorem diagGapOperator_eq_unbOperatorB_m (b : HilbertBasis ι ℂ H) (lam : ι → ℝ)
    (M : ℝ) (hM : ∀ i, ‖(lam i : ℂ)‖ ≤ M) :
    diagGapOperator b lam M hM
      = BorelPVM.unbOperatorB (diagPVM b lam).toBorelPVM idℂ idℂ_measurable :=
  eq_unbOperatorB_of_spectralMeasure _ _ (diagSpectralMeasure b lam M hM)

open UnboundedOperator ProjectionValuedMeasure in
theorem diagOnBasis_eq_offDiagOpB_m (b : HilbertBasis ι ℂ H) (lam : ι → ℝ) (f : ℝ → ℂ)
    (C : ℝ) (hC : 0 ≤ C) (hf : ∀ t, ‖f t‖ ≤ C) (hfc : Continuous f) :
    diagOnBasis b (fun i => (starRingEnd ℂ) (f (lam i))) C (fun i => by rw [Complex.norm_conj]; exact hf (lam i))
      = BorelPVM.offDiagOpB (diagPVM b lam).toBorelPVM f hfc.measurable hf := by
  rw [← integralBoundedContinuous_diagPVM b lam f C hf hfc,
    ← pvmBorelOp_eq_integralBoundedContinuous (diagPVM b lam) f hC hf hfc ⟨C, hf⟩,
    pvmBorelOp_eq_offDiagOpB]

end DiagonalOnBasis

namespace BorelPVM

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

open RMKSpectral in
theorem cfcApply_eq_offDiagOpB_spectralBorelPVM_m (T : BoundedSelfAdjoint H) [Nontrivial H]
    (g : C(ℝ, ℝ)) {C : ℝ} (hb : ∀ t, ‖((g t : ℝ) : ℂ)‖ ≤ C) :
    (T.cfcApply ⇑g).toClm
      = offDiagOpB (spectralBorelPVM T) (fun t => ((g t : ℝ) : ℂ))
          (Complex.continuous_ofReal.comp g.continuous).measurable hb := by
  refine eq_offDiagOpB_of_inner _ _ _ hb _
    (inner_eq_offDiagIntegralB_of_diag _ _ _ (fun v => ?_))
  rw [scalarPVMMeasureB_spectralBorelPVM, integral_complex_ofReal]
  have hcut : ∀ t ∈ Metric.closedBall (0 : ℝ) (specRadius T), g t = (g • cutoff T) t := by
    intro t ht
    simp [cutoff_eqOn_ball T ht]
  rw [diagMeasure_integral_congr_ball T v hcut, diagMeasure_integral T v (g • cutoff T)]
  have hop : (T.cfcApply ⇑g).toClm = (T.cfcApply ⇑(g • cutoff T)).toClm := by
    rw [T.cfcApply_congr (g := ⇑(g • cutoff T))
      (fun t ht => hcut t (spectrum_subset_closedBall T ht))]
  rw [hop]
  exact (Complex.conj_eq_iff_re.mp (inner_cfc_conj T _ v v).symm).symm

end BorelPVM

end PhysProof

#print axioms PhysProof.UnboundedOperator.norm_le_of_mem_resolventSet_m
#print axioms PhysProof.BorelPVM.unbOperatorB_eq_ofContinuousLinearMap_m
#print axioms PhysProof.BorelPVM.eq_unbOperatorB_of_dom_tie_m
#print axioms PhysProof.BorelPVM.unbOperatorB_dirac_iIdℂ_not_selfAdjoint_m
#print axioms PhysProof.BorelPVM.representsBW_iff_dom_tie_m
#print axioms PhysProof.BorelPVM.inner_unbOpB_y_arbitrary_false_m
#print axioms PhysProof.BorelPVM.norm_unbOpB_idℂ_sub_smul_le_of_band_m
#print axioms PhysProof.BorelPVM.exists_band_proj_zero_of_mem_resolventSet_m
#print axioms PhysProof.BorelPVM.proj_Ioo_eq_zero_of_forall_band_m
#print axioms PhysProof.BorelPVM.stepApprox_eq_offDiagOpB_m
#print axioms PhysProof.diagGapOperator_eq_unbOperatorB_m
#print axioms PhysProof.diagOnBasis_eq_offDiagOpB_m
#print axioms PhysProof.BorelPVM.cfcApply_eq_offDiagOpB_spectralBorelPVM_m
