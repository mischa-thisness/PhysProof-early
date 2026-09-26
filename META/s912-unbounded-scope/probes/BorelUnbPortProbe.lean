import PhysProof
open PhysProof MeasureTheory
open PhysProof.ProjectionValuedMeasure (symTrunc symTrunc_measurable symTrunc_norm_le
  symTrunc_eq_of_le norm_symTrunc_sub_le_of_ge)

namespace PhysProof.BorelPVM
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

-- missing at B grade (all-sets twin: scalarPVMMeasure_zero)
theorem scalarPVMMeasureB_zero' (E : BorelPVM H) : scalarPVMMeasureB E 0 = 0 := by
  have h := scalarPVMMeasureB_smul_measure E 0 (0 : H)
  rw [zero_smul] at h
  rw [h]; simp

theorem tendsto_tail_integralB (E : BorelPVM H) (f : ℝ → ℂ)
    (hf : Measurable f) (x : H)
    (hint : Integrable (fun t => ‖f t‖ ^ 2) (scalarPVMMeasureB E x)) :
    Filter.Tendsto
      (fun N : ℕ => ∫ t, ({s : ℝ | (N : ℝ) < ‖f s‖}.indicator (fun s => ‖f s‖ ^ 2)) t
        ∂(scalarPVMMeasureB E x))
      Filter.atTop (nhds 0) := by
  have hmeasN : ∀ N : ℕ, MeasurableSet {s : ℝ | (N : ℝ) < ‖f s‖} := fun N =>
    measurableSet_lt measurable_const hf.norm
  have hAE : ∀ N : ℕ, AEStronglyMeasurable
      (fun t => ({s : ℝ | (N : ℝ) < ‖f s‖}.indicator (fun s => ‖f s‖ ^ 2)) t)
      (scalarPVMMeasureB E x) := fun N =>
    ((hf.norm.pow_const 2).indicator (hmeasN N)).aestronglyMeasurable
  have hdom : ∀ N : ℕ, ∀ᵐ t ∂(scalarPVMMeasureB E x),
      ‖({s : ℝ | (N : ℝ) < ‖f s‖}.indicator (fun s => ‖f s‖ ^ 2)) t‖ ≤ ‖f t‖ ^ 2 := by
    intro N
    refine Filter.Eventually.of_forall (fun t => ?_)
    by_cases h : t ∈ {s : ℝ | (N : ℝ) < ‖f s‖}
    · rw [Set.indicator_of_mem h]
      rw [Real.norm_eq_abs, abs_of_nonneg (by positivity)]
    · rw [Set.indicator_of_notMem h, norm_zero]
      positivity
  have hlim : ∀ᵐ t ∂(scalarPVMMeasureB E x), Filter.Tendsto
      (fun N : ℕ => ({s : ℝ | (N : ℝ) < ‖f s‖}.indicator (fun s => ‖f s‖ ^ 2)) t)
      Filter.atTop (nhds 0) := by
    refine Filter.Eventually.of_forall (fun t => ?_)
    obtain ⟨N₀, hN₀⟩ := exists_nat_ge ‖f t‖
    refine tendsto_atTop_of_eventually_const (i₀ := N₀) (fun N hN => ?_)
    have : t ∉ {s : ℝ | (N : ℝ) < ‖f s‖} := by
      simp only [Set.mem_setOf_eq, not_lt]
      exact le_trans hN₀ (Nat.cast_le.mpr hN)
    rw [Set.indicator_of_notMem this]
  have := tendsto_integral_of_dominated_convergence (fun t => ‖f t‖ ^ 2) hAE hint hdom hlim
  simpa using this

theorem cauchySeq_offDiagOpB_symTrunc (E : BorelPVM H) (f : ℝ → ℂ)
    (hf : Measurable f) (x : H)
    (hint : Integrable (fun t => ‖f t‖ ^ 2) (scalarPVMMeasureB E x)) :
    CauchySeq (fun n : ℕ => (offDiagOpB E (symTrunc f n) (symTrunc_measurable hf n)
      (symTrunc_norm_le f n)) x) := by
  have hmeasN : ∀ N : ℕ, MeasurableSet {s : ℝ | (N : ℝ) < ‖f s‖} := fun N =>
    measurableSet_lt measurable_const hf.norm
  set tail : ℕ → ℝ := fun N =>
    ∫ t, ({s : ℝ | (N : ℝ) < ‖f s‖}.indicator (fun s => ‖f s‖ ^ 2)) t
      ∂(scalarPVMMeasureB E x) with htail
  have htail0 : Filter.Tendsto tail Filter.atTop (nhds 0) :=
    tendsto_tail_integralB E f hf x hint
  refine cauchySeq_of_le_tendsto_0 (fun N => Real.sqrt (tail N)) (fun n m N hn hm => ?_) ?_
  · set Tn := offDiagOpB E (symTrunc f n) (symTrunc_measurable hf n) (symTrunc_norm_le f n)
    set Tm := offDiagOpB E (symTrunc f m) (symTrunc_measurable hf m) (symTrunc_norm_le f m)
    have hmd : Measurable (fun t => symTrunc f n t - symTrunc f m t) :=
      (symTrunc_measurable hf n).sub (symTrunc_measurable hf m)
    have hbd : ∀ t, ‖symTrunc f n t - symTrunc f m t‖ ≤ (n : ℝ) + (m : ℝ) := by
      intro t
      calc ‖symTrunc f n t - symTrunc f m t‖
          ≤ ‖symTrunc f n t‖ + ‖symTrunc f m t‖ := norm_sub_le _ _
        _ ≤ (n : ℝ) + (m : ℝ) := by
            gcongr
            · exact symTrunc_norm_le f n t
            · exact symTrunc_norm_le f m t
    have hsub := offDiagOpB_sub E (symTrunc f n) (symTrunc f m)
      (symTrunc_measurable hf n) (symTrunc_norm_le f n)
      (symTrunc_measurable hf m) (symTrunc_norm_le f m) hmd hbd
    have hsq : ‖Tn x - Tm x‖ ^ 2
        = ∫ t, ‖symTrunc f n t - symTrunc f m t‖ ^ 2 ∂(scalarPVMMeasureB E x) := by
      have := norm_offDiagOpB_apply_sq E (fun t => symTrunc f n t - symTrunc f m t) hmd hbd x
      rw [← this, hsub]
      rfl
    have hptwise : ∀ t, ‖symTrunc f n t - symTrunc f m t‖ ^ 2
        ≤ ({s : ℝ | (N : ℝ) < ‖f s‖}.indicator (fun s => ‖f s‖ ^ 2)) t := by
      intro t
      have h := norm_symTrunc_sub_le_of_ge f hn hm t
      by_cases hmem : t ∈ {s : ℝ | (N : ℝ) < ‖f s‖}
      · rw [Set.indicator_of_mem hmem] at h ⊢
        exact pow_le_pow_left₀ (norm_nonneg _) h 2
      · rw [Set.indicator_of_notMem hmem] at h ⊢
        have : ‖symTrunc f n t - symTrunc f m t‖ = 0 := le_antisymm h (norm_nonneg _)
        rw [this]; norm_num
    have hint1 : Integrable (fun t => ‖symTrunc f n t - symTrunc f m t‖ ^ 2)
        (scalarPVMMeasureB E x) := by
      refine (integrable_const (((n : ℝ) + m) ^ 2)).mono'
        ((hmd.norm.pow_const 2).aestronglyMeasurable)
        (Filter.Eventually.of_forall (fun t => ?_))
      rw [Real.norm_eq_abs, abs_of_nonneg (by positivity)]
      exact pow_le_pow_left₀ (norm_nonneg _) (hbd t) 2
    have hint2 : Integrable
        (fun t => ({s : ℝ | (N : ℝ) < ‖f s‖}.indicator (fun s => ‖f s‖ ^ 2)) t)
        (scalarPVMMeasureB E x) := hint.indicator (hmeasN N)
    have hle : ‖Tn x - Tm x‖ ^ 2 ≤ tail N := by
      rw [hsq, htail]
      exact integral_mono hint1 hint2 hptwise
    rw [dist_eq_norm]
    calc ‖Tn x - Tm x‖ = Real.sqrt (‖Tn x - Tm x‖ ^ 2) := (Real.sqrt_sq (norm_nonneg _)).symm
      _ ≤ Real.sqrt (tail N) := Real.sqrt_le_sqrt hle
  · have : Filter.Tendsto (fun N => Real.sqrt (tail N)) Filter.atTop (nhds (Real.sqrt 0)) :=
      (Real.continuous_sqrt.tendsto 0).comp htail0
    simpa using this

/-- B-grade domain submodule (port of pvmUnbDomain). -/
noncomputable def unbDomainB (E : BorelPVM H) (f : ℝ → ℂ) : Submodule ℂ H where
  carrier := {x : H | Integrable (fun t => ‖f t‖ ^ 2) (scalarPVMMeasureB E x)}
  zero_mem' := by
    show Integrable _ (scalarPVMMeasureB E 0)
    rw [scalarPVMMeasureB_zero']
    exact integrable_zero_measure
  add_mem' := by
    intro x y hx hy
    show Integrable _ (scalarPVMMeasureB E (x + y))
    have hle : scalarPVMMeasureB E (x + y) ≤ (2 : ENNReal) • (scalarPVMMeasureB E x + scalarPVMMeasureB E y) := by
      rw [← scalarPVMMeasureB_parallelogram_measure E x y]
      exact MeasureTheory.Measure.le_add_right le_rfl
    refine Integrable.mono_measure ?_ hle
    exact ((hx.add_measure hy)).smul_measure (by simp)
  smul_mem' := by
    intro c x hx
    show Integrable _ (scalarPVMMeasureB E (c • x))
    rw [scalarPVMMeasureB_smul_measure]
    exact hx.smul_measure ENNReal.ofReal_ne_top

/-- IDENTIFICATION probe: for the identity symbol the B-grade domain IS RepresentsB clause 1. -/
theorem mem_unbDomainB_id_iff (E : BorelPVM H) (x : H) :
    x ∈ unbDomainB E (fun t => (t : ℂ)) ↔
      Integrable (fun t : ℝ => t ^ 2) (scalarPVMMeasureB E x) := by
  show Integrable _ _ ↔ _
  have : (fun t : ℝ => ‖((t : ℝ) : ℂ)‖ ^ 2) = fun t : ℝ => t ^ 2 := by
    funext t; rw [Complex.norm_real, Real.norm_eq_abs, sq_abs]
  rw [this]

end PhysProof.BorelPVM

#print axioms PhysProof.BorelPVM.cauchySeq_offDiagOpB_symTrunc
#print axioms PhysProof.BorelPVM.unbDomainB
#print axioms PhysProof.BorelPVM.mem_unbDomainB_id_iff
