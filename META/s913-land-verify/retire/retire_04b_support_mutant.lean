import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded

/-! R4b — PLANTED MUTANT (δ → δ/2 at the pointwise band bound, propagated): copies (suffix `_m`) of the three §10 lemmas of
    BorelGradeUnbounded.lean (460a785f1, lines 1638-1764). Expected: FAIL at the planted `|t - r| ≤ δ/2` line; sorryAx in the closure of every dependent. -/

open MeasureTheory Filter

namespace PhysProof
namespace BorelPVM

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

open ProjectionValuedMeasure (symTrunc symTrunc_measurable symTrunc_norm_le symTrunc_eq_of_le
  symBddSet symBddSet_measurable)

theorem norm_unbOpB_idℂ_sub_smul_le_of_band_m (E : BorelPVM H) (r δ : ℝ) (hδ : 0 < δ) (w : H) :
    ‖unbOpB E idℂ idℂ_measurable ((E.proj (Set.Ioo (r - δ) (r + δ)) measurableSet_Ioo).toClm w)
        - (r : ℂ) • (E.proj (Set.Ioo (r - δ) (r + δ)) measurableSet_Ioo).toClm w‖
      ≤ δ / 2 * ‖(E.proj (Set.Ioo (r - δ) (r + δ)) measurableSet_Ioo).toClm w‖ := by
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
  have hpt : ∀ t ∈ B, ‖g t‖ ^ 2 ≤ (δ / 2) ^ 2 := by
    intro t ht
    have htn : ‖idℂ t‖ ≤ (n : ℝ) := hBn ht
    have hg : g t = ((t - r : ℝ) : ℂ) := by
      show symTrunc idℂ n t - (r : ℂ) = _
      rw [symTrunc_eq_of_le htn]
      simp [idℂ]
    rw [hg, Complex.norm_real, Real.norm_eq_abs]
    have : |t - r| ≤ δ / 2 := by  -- PLANTED MUTANT (false)
      rw [abs_le]; constructor <;> linarith [ht.1, ht.2]
    exact pow_le_pow_left₀ (abs_nonneg _) this 2
  have hint : ∫ t, ‖g t‖ ^ 2 ∂((scalarPVMMeasureB E w).restrict B)
      ≤ ∫ _t, (δ / 2) ^ 2 ∂((scalarPVMMeasureB E w).restrict B) := by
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
  have hfinal : ‖unbOpB E idℂ idℂ_measurable x - (r : ℂ) • x‖ ^ 2 ≤ (δ / 2 * ‖x‖) ^ 2 := by
    rw [hval, hsq]
    calc _ ≤ ‖x‖ ^ 2 * (δ / 2) ^ 2 := hint
      _ = (δ / 2 * ‖x‖) ^ 2 := by ring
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
      ≤ δ / 2 * ‖x‖ := by
    show ‖unbOpB E idℂ idℂ_measurable x - (r : ℂ) • x‖ ≤ δ / 2 * ‖x‖
    exact norm_unbOpB_idℂ_sub_smul_le_of_band_m E r δ hδ w
  have h3 : ‖x‖ ≤ C * (δ / 2) * ‖x‖ := by
    calc ‖x‖ ≤ C * ‖(unbOperatorB E idℂ idℂ_measurable).shiftByScalar (r : ℂ) ⟨x, hx⟩‖ := h1
      _ ≤ C * (δ / 2 * ‖x‖) := by gcongr
      _ = C * (δ / 2) * ‖x‖ := by ring
  have h4 : ‖x‖ ≤ 0 := by nlinarith [norm_nonneg x, hδ, hC0]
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

theorem proj_Ioo_eq_zero_of_forall_mem_resolventSet_m (E : BorelPVM H) (a b : ℝ)
    (h : ∀ r ∈ Set.Ioo a b, (r : ℂ) ∈ (unbOperatorB E idℂ idℂ_measurable).resolventSet) :
    E.proj (Set.Ioo a b) measurableSet_Ioo = OrthogonalProjection.zero :=
  proj_Ioo_eq_zero_of_forall_band_m E a b
    (fun r hr => exists_band_proj_zero_of_mem_resolventSet_m E r (h r hr))

#print axioms norm_unbOpB_idℂ_sub_smul_le_of_band_m
#print axioms exists_band_proj_zero_of_mem_resolventSet_m
#print axioms proj_Ioo_eq_zero_of_forall_band_m
#print axioms proj_Ioo_eq_zero_of_forall_mem_resolventSet_m

end BorelPVM
end PhysProof
