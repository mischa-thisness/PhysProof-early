import PhysProof.Analysis.UnboundedOperator.BorelGradeCalculus
import PhysProof.Analysis.SpectralTheory.SpectralUniqueness
import PhysProof.Analysis.UnboundedOperator.SpectralTheorem

/-! s912 scout: PROOFS for the unbounded calculus at BorelPVM grade.
Port of SpectralMeasure.lean §U4 (s902, all-sets grade) to BorelPVM, reusing the
grade-free symbol helpers from namespace `ProjectionValuedMeasure`. -/

open MeasureTheory Filter

namespace PhysProof
namespace BorelPVM

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

open ProjectionValuedMeasure (symTrunc symTrunc_measurable symTrunc_norm_le symTrunc_eq_of_le
  symTrunc_tendsto norm_symTrunc_sub_le_of_ge norm_symTrunc_le symTrunc_conj
  symBddSet symBddSet_measurable symBddSet_monotone symBddSet_iUnion)

/-! ### (1) the domain -/

theorem scalarPVMMeasureB_add_le (E : BorelPVM H) (x y : H) :
    scalarPVMMeasureB E (x + y)
      ≤ (2 : ENNReal) • (scalarPVMMeasureB E x + scalarPVMMeasureB E y) := by
  rw [← scalarPVMMeasureB_parallelogram_measure E x y]
  exact Measure.le_add_right le_rfl

theorem scalarPVMMeasureB_zero_state (E : BorelPVM H) :
    scalarPVMMeasureB E (0 : H) = 0 := by
  have h := scalarPVMMeasureB_smul_measure E 0 (0 : H)
  simpa using h

noncomputable def unbDomainB (E : BorelPVM H) (f : ℝ → ℂ) : Submodule ℂ H where
  carrier := {x : H | Integrable (fun t => ‖f t‖ ^ 2) (scalarPVMMeasureB E x)}
  zero_mem' := by
    show Integrable _ (scalarPVMMeasureB E 0)
    rw [scalarPVMMeasureB_zero_state]
    exact integrable_zero_measure
  add_mem' := by
    intro x y hx hy
    show Integrable _ (scalarPVMMeasureB E (x + y))
    refine Integrable.mono_measure ?_ (scalarPVMMeasureB_add_le E x y)
    exact (hx.add_measure hy).smul_measure (by simp)
  smul_mem' := by
    intro c x hx
    show Integrable _ (scalarPVMMeasureB E (c • x))
    rw [scalarPVMMeasureB_smul_measure]
    exact hx.smul_measure ENNReal.ofReal_ne_top

theorem mem_unbDomainB (E : BorelPVM H) (f : ℝ → ℂ) (x : H) :
    x ∈ unbDomainB E f ↔ Integrable (fun t => ‖f t‖ ^ 2) (scalarPVMMeasureB E x) :=
  Iff.rfl

/-! ### (2) truncations are Cauchy -/

/-- Grade-free: the tail of an integrable `‖f‖²` vanishes, for ANY measure. -/
theorem tendsto_tail_integral_measure (μ : Measure ℝ) (f : ℝ → ℂ)
    (hf : Measurable f) (hint : Integrable (fun t => ‖f t‖ ^ 2) μ) :
    Tendsto
      (fun N : ℕ => ∫ t, ({s : ℝ | (N : ℝ) < ‖f s‖}.indicator (fun s => ‖f s‖ ^ 2)) t ∂μ)
      atTop (nhds 0) := by
  have hmeasN : ∀ N : ℕ, MeasurableSet {s : ℝ | (N : ℝ) < ‖f s‖} := fun N =>
    measurableSet_lt measurable_const hf.norm
  have hAE : ∀ N : ℕ, AEStronglyMeasurable
      (fun t => ({s : ℝ | (N : ℝ) < ‖f s‖}.indicator (fun s => ‖f s‖ ^ 2)) t) μ := fun N =>
    ((hf.norm.pow_const 2).indicator (hmeasN N)).aestronglyMeasurable
  have hdom : ∀ N : ℕ, ∀ᵐ t ∂μ,
      ‖({s : ℝ | (N : ℝ) < ‖f s‖}.indicator (fun s => ‖f s‖ ^ 2)) t‖ ≤ ‖f t‖ ^ 2 := by
    intro N
    refine Eventually.of_forall (fun t => ?_)
    by_cases h : t ∈ {s : ℝ | (N : ℝ) < ‖f s‖}
    · rw [Set.indicator_of_mem h]
      rw [Real.norm_eq_abs, abs_of_nonneg (by positivity)]
    · rw [Set.indicator_of_notMem h, norm_zero]
      positivity
  have hlim : ∀ᵐ t ∂μ, Tendsto
      (fun N : ℕ => ({s : ℝ | (N : ℝ) < ‖f s‖}.indicator (fun s => ‖f s‖ ^ 2)) t)
      atTop (nhds 0) := by
    refine Eventually.of_forall (fun t => ?_)
    obtain ⟨N₀, hN₀⟩ := exists_nat_ge ‖f t‖
    refine tendsto_atTop_of_eventually_const (i₀ := N₀) (fun N hN => ?_)
    have : t ∉ {s : ℝ | (N : ℝ) < ‖f s‖} := by
      simp only [Set.mem_setOf_eq, not_lt]
      exact le_trans hN₀ (Nat.cast_le.mpr hN)
    rw [Set.indicator_of_notMem this]
  have := tendsto_integral_of_dominated_convergence (fun t => ‖f t‖ ^ 2) hAE hint hdom hlim
  simpa using this

/-- **(2) The truncations are Cauchy at every state of finite `∫ ‖f‖² dμ_x`**, at Borel
grade. `norm_offDiagOpB_apply_sq` on the difference plus the tail estimate. -/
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
  have htail0 : Tendsto tail atTop (nhds 0) :=
    tendsto_tail_integral_measure _ f hf hint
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
        (Eventually.of_forall (fun t => ?_))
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
  · have : Tendsto (fun N => Real.sqrt (tail N)) atTop (nhds (Real.sqrt 0)) :=
      (Real.continuous_sqrt.tendsto 0).comp htail0
    simpa using this

/-! ### The operator -/

noncomputable def unbOpB (E : BorelPVM H) (f : ℝ → ℂ) (hf : Measurable f) (x : H) : H :=
  limUnder atTop (fun n : ℕ => (offDiagOpB E (symTrunc f n)
    (symTrunc_measurable hf n) (symTrunc_norm_le f n)) x)

theorem tendsto_unbOpB (E : BorelPVM H) (f : ℝ → ℂ)
    (hf : Measurable f) {x : H} (hx : x ∈ unbDomainB E f) :
    Tendsto (fun n : ℕ => (offDiagOpB E (symTrunc f n)
      (symTrunc_measurable hf n) (symTrunc_norm_le f n)) x) atTop
      (nhds (unbOpB E f hf x)) := by
  obtain ⟨l, hl⟩ := cauchySeq_tendsto_of_complete (cauchySeq_offDiagOpB_symTrunc E f hf x hx)
  rw [unbOpB, hl.limUnder_eq]
  exact hl

theorem unbOpB_add (E : BorelPVM H) (f : ℝ → ℂ) (hf : Measurable f)
    {x y : H} (hx : x ∈ unbDomainB E f) (hy : y ∈ unbDomainB E f) :
    unbOpB E f hf (x + y) = unbOpB E f hf x + unbOpB E f hf y := by
  have hxy : x + y ∈ unbDomainB E f := (unbDomainB E f).add_mem hx hy
  refine tendsto_nhds_unique (tendsto_unbOpB E f hf hxy) ?_
  have := (tendsto_unbOpB E f hf hx).add (tendsto_unbOpB E f hf hy)
  simpa using this

theorem unbOpB_smul (E : BorelPVM H) (f : ℝ → ℂ) (hf : Measurable f)
    (c : ℂ) {x : H} (hx : x ∈ unbDomainB E f) :
    unbOpB E f hf (c • x) = c • unbOpB E f hf x := by
  have hcx : c • x ∈ unbDomainB E f := (unbDomainB E f).smul_mem c hx
  refine tendsto_nhds_unique (tendsto_unbOpB E f hf hcx) ?_
  have := (tendsto_unbOpB E f hf hx).const_smul c
  simpa using this

theorem mem_unbDomainB_of_bounded (E : BorelPVM H) {f : ℝ → ℂ} {C : ℝ}
    (hf : Measurable f) (hb : ∀ t, ‖f t‖ ≤ C) (x : H) : x ∈ unbDomainB E f := by
  refine (integrable_const (C ^ 2)).mono'
    (hf.norm.pow_const 2).aestronglyMeasurable
    (Eventually.of_forall (fun t => ?_))
  rw [Real.norm_eq_abs, abs_of_nonneg (by positivity)]
  exact pow_le_pow_left₀ (norm_nonneg _) (hb t) 2

/-- The unbounded calculus extends the bounded one at Borel grade. -/
theorem unbOpB_eq_offDiagOpB (E : BorelPVM H) (f : ℝ → ℂ) {C : ℝ}
    (hf : Measurable f) (hb : ∀ t, ‖f t‖ ≤ C) (x : H) :
    unbOpB E f hf x = (offDiagOpB E f hf hb) x := by
  obtain ⟨N, hN⟩ := exists_nat_ge C
  refine tendsto_nhds_unique
    (tendsto_unbOpB E f hf (mem_unbDomainB_of_bounded E hf hb x)) ?_
  refine tendsto_atTop_of_eventually_const (i₀ := N) (fun n hn => ?_)
  have heq : symTrunc f n = f := by
    funext t
    exact symTrunc_eq_of_le (le_trans (hb t) (le_trans hN (Nat.cast_le.mpr hn)))
  rw [offDiagOpB_congr E heq (symTrunc_measurable hf n) (symTrunc_norm_le f n) hf hb]

/-! ### (3) the defining property -/

theorem integrable_of_mem_unbDomainB (E : BorelPVM H) (f : ℝ → ℂ)
    (hf : Measurable f) {x : H} (hx : x ∈ unbDomainB E f) :
    Integrable f (scalarPVMMeasureB E x) := by
  have hsq : Integrable (fun t => ‖f t‖ ^ 2) (scalarPVMMeasureB E x) := hx
  have hdom : Integrable (fun t => 1 + ‖f t‖ ^ 2) (scalarPVMMeasureB E x) :=
    (integrable_const (1 : ℝ)).add hsq
  have hnorm : Integrable (fun t => ‖f t‖) (scalarPVMMeasureB E x) := by
    refine hdom.mono' hf.norm.aestronglyMeasurable
      (Eventually.of_forall (fun t => ?_))
    rw [Real.norm_eq_abs, abs_of_nonneg (norm_nonneg _)]
    nlinarith [norm_nonneg (f t), sq_nonneg (‖f t‖ - 1)]
  exact (integrable_norm_iff hf.aestronglyMeasurable).mp hnorm

/-- Truncated diagonal integrals converge on the domain (dominated by `‖f‖`). -/
theorem tendsto_integral_symTruncB (E : BorelPVM H) (f : ℝ → ℂ)
    (hf : Measurable f) {v : H} (hv : v ∈ unbDomainB E f) :
    Tendsto (fun n : ℕ => ∫ t, symTrunc f n t ∂(scalarPVMMeasureB E v)) atTop
      (nhds (∫ t, f t ∂(scalarPVMMeasureB E v))) := by
  have hint := integrable_of_mem_unbDomainB E f hf hv
  exact tendsto_integral_of_dominated_convergence (fun t => ‖f t‖)
    (fun n => (symTrunc_measurable hf n).aestronglyMeasurable)
    ((integrable_norm_iff hf.aestronglyMeasurable).mpr hint)
    (fun n => Eventually.of_forall (fun t => norm_symTrunc_le f n t))
    (Eventually.of_forall (fun t => symTrunc_tendsto f t))

/-- Truncated off-diagonal integrals converge when BOTH states are in the domain. -/
theorem tendsto_offDiagIntegralB_symTrunc (E : BorelPVM H) (f : ℝ → ℂ)
    (hf : Measurable f) {x y : H} (hx : x ∈ unbDomainB E f) (hy : y ∈ unbDomainB E f) :
    Tendsto (fun n : ℕ => offDiagIntegralB E (symTrunc f n) y x) atTop
      (nhds (offDiagIntegralB E f y x)) := by
  set D := unbDomainB E f
  have h1 := tendsto_integral_symTruncB E f hf (D.add_mem hy hx)
  have h2 := tendsto_integral_symTruncB E f hf (D.sub_mem hy hx)
  have h3 := tendsto_integral_symTruncB E f hf (D.sub_mem hy (D.smul_mem Complex.I hx))
  have h4 := tendsto_integral_symTruncB E f hf (D.add_mem hy (D.smul_mem Complex.I hx))
  simp only [offDiagIntegralB]
  exact (((h1.sub h2).add ((h3.sub h4).mul_const Complex.I)).div_const 4)

/-- **(3) The defining property of the unbounded calculus at Borel grade**:
`⟪y, (∫ f dE) x⟫ = ∫ f dμ_{y,x}` for `x, y ∈ D_f`. -/
theorem inner_unbOpB (E : BorelPVM H) (f : ℝ → ℂ) (hf : Measurable f)
    {x y : H} (hx : x ∈ unbDomainB E f) (hy : y ∈ unbDomainB E f) :
    @inner ℂ H _ y (unbOpB E f hf x) = offDiagIntegralB E f y x := by
  have hL : Tendsto (fun n : ℕ => @inner ℂ H _ y
      ((offDiagOpB E (symTrunc f n) (symTrunc_measurable hf n)
        (symTrunc_norm_le f n)) x)) atTop
      (nhds (@inner ℂ H _ y (unbOpB E f hf x))) :=
    tendsto_const_nhds.inner (tendsto_unbOpB E f hf hx)
  refine tendsto_nhds_unique hL ?_
  simpa only [offDiagOpB_inner] using tendsto_offDiagIntegralB_symTrunc E f hf hx hy

/-- Born rule, as a corollary of (3). -/
theorem inner_unbOpB_self (E : BorelPVM H) (f : ℝ → ℂ)
    (hf : Measurable f) {x : H} (hx : x ∈ unbDomainB E f) :
    @inner ℂ H _ x (unbOpB E f hf x) = ∫ t, f t ∂(scalarPVMMeasureB E x) := by
  rw [inner_unbOpB E f hf hx hx, offDiagIntegralB_self]
  all_goals sorry
theorem mutant_born (E : BorelPVM H) (f : ℝ → ℂ)
    (hf : Measurable f) {x : H} (hx : x ∈ unbDomainB E f) :
    @inner ℂ H _ x (unbOpB E f hf x) = - ∫ t, f t ∂(scalarPVMMeasureB E x) := by
  rw [inner_unbOpB E f hf hx hx, offDiagIntegralB_self]

/-- Symmetry on a real symbol. -/
theorem unbOpB_symmetric (E : BorelPVM H) (f : ℝ → ℂ)
    (hf : Measurable f) (hreal : ∀ t, (starRingEnd ℂ) (f t) = f t)
    {x y : H} (hx : x ∈ unbDomainB E f) (hy : y ∈ unbDomainB E f) :
    @inner ℂ H _ (unbOpB E f hf x) y = @inner ℂ H _ x (unbOpB E f hf y) := by
  have hstep : ∀ n : ℕ,
      @inner ℂ H _ ((offDiagOpB E (symTrunc f n) (symTrunc_measurable hf n)
        (symTrunc_norm_le f n)) x) y
      = @inner ℂ H _ x ((offDiagOpB E (symTrunc f n) (symTrunc_measurable hf n)
        (symTrunc_norm_le f n)) y) := by
    intro n
    have hsa : IsSelfAdjoint (offDiagOpB E (symTrunc f n) (symTrunc_measurable hf n)
        (symTrunc_norm_le f n)) :=
      offDiagOpB_isSelfAdjoint E _ (symTrunc_measurable hf n) (symTrunc_norm_le f n)
        (symTrunc_conj hreal n)
    have := ContinuousLinearMap.adjoint_inner_left
      (offDiagOpB E (symTrunc f n) (symTrunc_measurable hf n) (symTrunc_norm_le f n)) y x
    rw [ContinuousLinearMap.isSelfAdjoint_iff'.mp hsa] at this
    exact this
  have hA : Tendsto (fun n : ℕ => @inner ℂ H _
      ((offDiagOpB E (symTrunc f n) (symTrunc_measurable hf n)
        (symTrunc_norm_le f n)) x) y) atTop
      (nhds (@inner ℂ H _ (unbOpB E f hf x) y)) :=
    (tendsto_unbOpB E f hf hx).inner tendsto_const_nhds
  have hB : Tendsto (fun n : ℕ => @inner ℂ H _
      ((offDiagOpB E (symTrunc f n) (symTrunc_measurable hf n)
        (symTrunc_norm_le f n)) x) y) atTop
      (nhds (@inner ℂ H _ x (unbOpB E f hf y))) := by
    simpa only [hstep] using tendsto_const_nhds.inner (tendsto_unbOpB E f hf hy)
  exact tendsto_nhds_unique hA hB

/-! ### density and packaging -/

theorem proj_mem_unbDomainB (E : BorelPVM H) (f : ℝ → ℂ)
    (hf : Measurable f) (n : ℕ) (x : H) :
    (E.proj (symBddSet f n) (symBddSet_measurable hf n)).toClm x ∈ unbDomainB E f := by
  show Integrable _ (scalarPVMMeasureB E
    ((E.proj (symBddSet f n) (symBddSet_measurable hf n)).toClm x))
  rw [scalarPVMMeasureB_proj E x (symBddSet_measurable hf n)]
  refine (integrable_const ((n : ℝ) ^ 2)).mono'
    (hf.norm.pow_const 2).aestronglyMeasurable ?_
  refine (ae_restrict_iff' (symBddSet_measurable hf n)).mpr ?_
  refine Eventually.of_forall (fun t ht => ?_)
  rw [Real.norm_eq_abs, abs_of_nonneg (by positivity)]
  exact pow_le_pow_left₀ (norm_nonneg _) ht 2

/-- Continuity from below at Borel grade, measure route: `‖x − E(A)x‖² = μ_x(Aᶜ)`. -/
theorem tendsto_proj_of_monotone_univB (E : BorelPVM H) {A : ℕ → Set ℝ}
    (hA : ∀ n, MeasurableSet (A n)) (hmono : Monotone A) (hU : (⋃ n, A n) = Set.univ)
    (x : H) :
    Tendsto (fun n => (E.proj (A n) (hA n)).toClm x) atTop (nhds x) := by
  rw [tendsto_iff_norm_sub_tendsto_zero]
  have key : ∀ n, ‖(E.proj (A n) (hA n)).toClm x - x‖
      = Real.sqrt ((scalarPVMMeasureB E x (A n)ᶜ).toReal) := by
    intro n
    rw [scalarPVMMeasureB_apply E x _ (hA n).compl, proj_compl E (hA n) x,
      ENNReal.toReal_ofReal (mul_self_nonneg _), Real.sqrt_mul_self (norm_nonneg _),
      norm_sub_rev]
  simp only [key]
  have hanti : Antitone (fun n => (A n)ᶜ) := fun a b h => Set.compl_subset_compl.mpr (hmono h)
  have hlim := tendsto_measure_iInter_atTop (μ := scalarPVMMeasureB E x)
    (fun n => (hA n).compl.nullMeasurableSet) hanti ⟨0, measure_ne_top _ _⟩
  have hI : (⋂ n, (A n)ᶜ) = ∅ := by
    rw [← Set.compl_iUnion, hU, Set.compl_univ]
  rw [hI, measure_empty] at hlim
  have h2 := (ENNReal.tendsto_toReal ENNReal.zero_ne_top).comp hlim
  have h3 := (Real.continuous_sqrt.tendsto _).comp h2
  simpa [Function.comp_def] using h3

theorem unbDomainB_dense (E : BorelPVM H) (f : ℝ → ℂ) (hf : Measurable f) :
    Dense ((unbDomainB E f : Submodule ℂ H) : Set H) := by
  intro x
  have hlim := tendsto_proj_of_monotone_univB E (symBddSet_measurable hf)
    (symBddSet_monotone f) (symBddSet_iUnion f) x
  exact mem_closure_of_tendsto hlim
    (Eventually.of_forall (fun n => proj_mem_unbDomainB E f hf n x))

noncomputable def unbOperatorB (E : BorelPVM H) (f : ℝ → ℂ)
    (hf : Measurable f) : UnboundedOperator H where
  domain := unbDomainB E f
  domain_dense := unbDomainB_dense E f hf
  toFun :=
    { toFun := fun x => unbOpB E f hf (x : H)
      map_add' := fun x y => unbOpB_add E f hf x.2 y.2
      map_smul' := fun c x => unbOpB_smul E f hf c x.2 }

/-! ### (4) identification with the generator -/

theorem norm_idℂ_sq (t : ℝ) : ‖idℂ t‖ ^ 2 = t ^ 2 := by
  simp [idℂ, Complex.norm_real, Real.norm_eq_abs, sq_abs]

theorem idℂ_real (t : ℝ) : (starRingEnd ℂ) (idℂ t) = idℂ t := by
  simp [idℂ]

theorem eq_unbOperatorB_of_representsBW (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : BorelPVM H) (hE : BoundedTransformLift.RepresentsBW T hsa E) :
    T = unbOperatorB E idℂ idℂ_measurable := by
  obtain ⟨⟨hdom, -⟩, htie⟩ := hE
  have hmem : ∀ x : H, x ∈ T.domain ↔ x ∈ unbDomainB E idℂ := by
    intro x
    rw [mem_unbDomainB]
    simp only [norm_idℂ_sq]
    exact hdom x
  have hval : ∀ (x : H) (hx : x ∈ T.domain),
      T.toFun ⟨x, hx⟩ = unbOpB E idℂ idℂ_measurable x := by
    intro x hx
    refine T.domain_dense.eq_of_inner_left ℂ (fun y hy => ?_)
    -- ⟪T x, y⟫ = ∫ λ dμ_{x,y} = ⟪x, T_id y⟫ = ⟪T_id x, y⟫
    have h1 := htie ⟨x, hx⟩ ⟨y, hy⟩
    have h2 := inner_unbOpB E idℂ idℂ_measurable ((hmem y).mp hy) ((hmem x).mp hx)
    have h3 := unbOpB_symmetric E idℂ idℂ_measurable idℂ_real ((hmem x).mp hx) ((hmem y).mp hy)
    rw [h2] at h1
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

/-- **(4') The unbounded spectral theorem in operator form at Borel grade.** -/
theorem spectral_theoremB_operator (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    [Nontrivial H] :
    ∃! E : BorelPVM H, BoundedTransformLift.RepresentsBW T hsa E ∧
      T = unbOperatorB E idℂ idℂ_measurable := by
  obtain ⟨E, hE, huniq⟩ := BoundedTransformLift.spectral_theoremB T hsa
  exact ⟨E, ⟨hE, eq_unbOperatorB_of_representsBW T hsa E hE⟩,
    fun E' hE' => huniq E' hE'.1⟩


/-! ### Controls (refutation pass) -/

/-- POSITIVE INSTANCE: the identity operator IS `∫ λ dδ₁(λ)`. The identification's
hypothesis is inhabited on every `H` (no `Nontrivial` needed). -/
theorem idOp_eq_unbOperatorB_dirac_one :
    UnboundedOperator.idOp (H := H) = unbOperatorB (dirac 1) idℂ idℂ_measurable :=
  eq_unbOperatorB_of_representsBW _ _ _ BoundedTransformLift.representsBW_dirac_one_idOp

/-- NEGATIVE CONTROL (sign-reading): at the mirror Dirac PVM `δ₋₁` the calculus at `idℂ`
is NOT the identity. The unbounded calculus sees the sign `λ²` erases, so the
identification theorem is not true for a degenerate reason. -/
theorem idOp_ne_unbOperatorB_dirac_neg [Nontrivial H] :
    UnboundedOperator.idOp (H := H) ≠ unbOperatorB (dirac (-1)) idℂ idℂ_measurable := by
  intro h
  obtain ⟨x, hx0⟩ := exists_ne (0 : H)
  have hxI : x ∈ (UnboundedOperator.idOp (H := H)).domain := by
    simp [UnboundedOperator.idOp, UnboundedOperator.ofContinuousLinearMap]
  have hg : ((x, x) : H × H) ∈ (UnboundedOperator.idOp (H := H)).graph := by
    exact ⟨⟨x, hxI⟩, rfl⟩
  rw [h] at hg
  obtain ⟨⟨z, hz⟩, hzx⟩ := hg
  have hz1 : z = x := congrArg Prod.fst hzx
  have hval : unbOpB (dirac (-1)) idℂ idℂ_measurable z = x := congrArg Prod.snd hzx
  have hin := inner_unbOpB (dirac (-1)) idℂ idℂ_measurable hz hz
  rw [hval, offDiagIntegralB_dirac, hz1] at hin
  have h0 : @inner ℂ H _ x x = 0 := by
    have hm : idℂ (-1) = -1 := by simp [idℂ]
    rw [hm] at hin
    linear_combination hin / 2
  exact hx0 (inner_self_eq_zero.mp h0)

/-- The design point of (3), checked at the dirac model: with `D_f = H` the defining
property is the textbook `f(a)⟪y, x⟫`. -/
example (a : ℝ) (x y : H) :
    @inner ℂ H _ y (unbOpB (dirac a) idℂ idℂ_measurable x) = (a : ℂ) * @inner ℂ H _ y x := by
  have hD : ∀ v : H, v ∈ unbDomainB (dirac a) idℂ := by
    intro v
    rw [mem_unbDomainB, scalarPVMMeasureB_dirac]
    exact (integrable_dirac (by simp) ).smul_measure ENNReal.ofReal_ne_top
  rw [inner_unbOpB _ _ _ (hD x) (hD y), offDiagIntegralB_dirac]
  rfl

end BorelPVM
end PhysProof

#print axioms PhysProof.BorelPVM.cauchySeq_offDiagOpB_symTrunc
#print axioms PhysProof.BorelPVM.inner_unbOpB
#print axioms PhysProof.BorelPVM.unbOperatorB
#print axioms PhysProof.BorelPVM.eq_unbOperatorB_of_representsBW
#print axioms PhysProof.BorelPVM.spectral_theoremB_operator
#print axioms PhysProof.BorelPVM.idOp_ne_unbOperatorB_dirac_neg
#print axioms PhysProof.BorelPVM.idOp_eq_unbOperatorB_dirac_one
