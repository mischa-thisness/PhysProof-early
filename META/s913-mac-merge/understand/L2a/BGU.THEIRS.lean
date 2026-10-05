import PhysProof.Analysis.UnboundedOperator.BorelGradeCalculus
import PhysProof.Analysis.SpectralTheory.SpectralUniqueness

/-!
# Unbounded spectral calculus for Borel projection-valued measures

Constructs the calculus on the genuine square-integrability domain by bounded
spectral truncation. Real measurable symbols give self-adjoint operators. At the
identity symbol this recovers the operator-form spectral theorem and its unique
Borel spectral measure. The all-sets truncation and clamp constructions are
identified with this calculus, including their domains and values.

No all-sets spectral-existence axiom is used or retired by these identifications.
The module stays below `StonesTheorem`; the diagonal model is in `DiagonalRepresents`.
-/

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

/-! ### (5) self-adjointness for a real symbol, arbitrary E -/

/-- K: on a sublevel band the unbounded calculus IS the truncated bounded one. -/
theorem unbOpB_proj_symBddSet (E : BorelPVM H) (f : ℝ → ℂ) (hf : Measurable f) (n : ℕ)
    (w : H) :
    unbOpB E f hf ((E.proj (symBddSet f n) (symBddSet_measurable hf n)).toClm w)
      = offDiagOpB E (symTrunc f n) (symTrunc_measurable hf n) (symTrunc_norm_le f n) w := by
  refine tendsto_nhds_unique (tendsto_unbOpB E f hf (proj_mem_unbDomainB E f hf n w)) ?_
  refine tendsto_atTop_of_eventually_const (i₀ := n) (fun m hm => ?_)
  have hS := symBddSet_measurable hf n
  have hms : Measurable (fun t => (symBddSet f n).indicator (fun _ => (1 : ℂ)) t
      * symTrunc f m t) :=
    (measurable_const.indicator hS).mul (symTrunc_measurable hf m)
  have hbs : ∀ t, ‖(symBddSet f n).indicator (fun _ => (1 : ℂ)) t * symTrunc f m t‖
      ≤ (m : ℝ) := by
    intro t
    by_cases ht : t ∈ symBddSet f n
    · rw [Set.indicator_of_mem ht, one_mul]; exact symTrunc_norm_le f m t
    · rw [Set.indicator_of_notMem ht, zero_mul, norm_zero]; positivity
  have hcomp := offDiagOpB_proj_right_of E (symTrunc f m) (symTrunc_measurable hf m)
    (symTrunc_norm_le f m) hS hms hbs
  have happ := congrArg (fun L : H →L[ℂ] H => L w) hcomp
  simp only [ContinuousLinearMap.comp_apply] at happ
  rw [happ]
  have heq : (fun t => (symBddSet f n).indicator (fun _ => (1 : ℂ)) t * symTrunc f m t)
      = symTrunc f n := by
    funext t
    by_cases ht : t ∈ symBddSet f n
    · have ht' : ‖f t‖ ≤ (n : ℝ) := ht
      rw [Set.indicator_of_mem ht, one_mul,
        symTrunc_eq_of_le (le_trans ht' (Nat.cast_le.mpr hm)), symTrunc_eq_of_le ht']
    · have ht' : ¬ ‖f t‖ ≤ (n : ℝ) := ht
      rw [Set.indicator_of_notMem ht, zero_mul]
      simp [symTrunc, ht']
  rw [offDiagOpB_congr E heq hms hbs (symTrunc_measurable hf n) (symTrunc_norm_le f n)]

/-- The adjoint domain is contained in the domain, for a real symbol. -/
theorem mem_unbDomainB_of_adjoint (E : BorelPVM H) (f : ℝ → ℂ) (hf : Measurable f)
    (hreal : ∀ t, (starRingEnd ℂ) (f t) = f t) {y z : H}
    (hz : ∀ x : H, x ∈ unbDomainB E f →
      @inner ℂ H _ y (unbOpB E f hf x) = @inner ℂ H _ z x) :
    y ∈ unbDomainB E f := by
  -- T_n y = E(A_n) z
  have hTn : ∀ n : ℕ, offDiagOpB E (symTrunc f n) (symTrunc_measurable hf n)
      (symTrunc_norm_le f n) y
      = (E.proj (symBddSet f n) (symBddSet_measurable hf n)).toClm z := by
    intro n
    set Tn := offDiagOpB E (symTrunc f n) (symTrunc_measurable hf n) (symTrunc_norm_le f n)
    set P := E.proj (symBddSet f n) (symBddSet_measurable hf n)
    have hsa : IsSelfAdjoint Tn :=
      offDiagOpB_isSelfAdjoint E _ (symTrunc_measurable hf n) (symTrunc_norm_le f n)
        (symTrunc_conj hreal n)
    refine ext_inner_right ℂ (fun w => ?_)
    have h1 : @inner ℂ H _ (Tn y) w = @inner ℂ H _ y (Tn w) := by
      have := ContinuousLinearMap.adjoint_inner_left Tn w y
      rw [ContinuousLinearMap.isSelfAdjoint_iff'.mp hsa] at this
      exact this
    rw [h1, ← unbOpB_proj_symBddSet E f hf n w,
      hz _ (proj_mem_unbDomainB E f hf n w), P.self_adjoint]
  have hbound : ∀ n : ℕ, ∫ t, ‖symTrunc f n t‖ ^ 2 ∂(scalarPVMMeasureB E y) ≤ ‖z‖ ^ 2 := by
    intro n
    rw [← norm_offDiagOpB_apply_sq E _ (symTrunc_measurable hf n) (symTrunc_norm_le f n) y,
      hTn n]
    exact pow_le_pow_left₀ (norm_nonneg _)
      (OrthogonalProjection.norm_apply_le _ z) 2
  have hGint : ∀ n : ℕ, Integrable (fun t => ‖symTrunc f n t‖ ^ 2) (scalarPVMMeasureB E y) :=
    fun n => (integrable_const ((n : ℝ) ^ 2)).mono'
      ((symTrunc_measurable hf n).norm.pow_const 2).aestronglyMeasurable
      (Eventually.of_forall fun t => by
        rw [Real.norm_eq_abs, abs_of_nonneg (by positivity)]
        exact pow_le_pow_left₀ (norm_nonneg _) (symTrunc_norm_le f n t) 2)
  refine integrable_of_tendsto (G := fun n t => ‖symTrunc f n t‖ ^ 2) ?_
    (fun n => (hGint n).aestronglyMeasurable) ?_
  · exact Eventually.of_forall fun t =>
      ((continuous_norm.tendsto _).comp (symTrunc_tendsto f t)).pow 2
  · have hle : ∀ n : ℕ, ∫⁻ t, ‖‖symTrunc f n t‖ ^ 2‖ₑ ∂(scalarPVMMeasureB E y)
        ≤ ENNReal.ofReal (‖z‖ ^ 2) := by
      intro n
      rw [← ofReal_integral_norm_eq_lintegral_enorm (hGint n)]
      refine ENNReal.ofReal_le_ofReal ?_
      have : (fun t => ‖‖symTrunc f n t‖ ^ 2‖) = fun t => ‖symTrunc f n t‖ ^ 2 := by
        funext t; rw [Real.norm_eq_abs, abs_of_nonneg (by positivity)]
      rw [this]
      exact hbound n
    exact ne_top_of_le_ne_top ENNReal.ofReal_ne_top
      (Filter.liminf_le_of_frequently_le' (Frequently.of_forall hle))

/-- **(5) The unbounded calculus of a real symbol is self-adjoint**, for EVERY Borel PVM. -/
theorem unbOperatorB_isSelfAdjoint (E : BorelPVM H) (f : ℝ → ℂ) (hf : Measurable f)
    (hreal : ∀ t, (starRingEnd ℂ) (f t) = f t) :
    (unbOperatorB E f hf).IsSelfAdjoint := by
  set T := unbOperatorB E f hf
  have hsymm : ∀ {x y : H}, x ∈ unbDomainB E f → y ∈ unbDomainB E f →
      @inner ℂ H _ (unbOpB E f hf x) y = @inner ℂ H _ x (unbOpB E f hf y) :=
    fun hx hy => unbOpB_symmetric E f hf hreal hx hy
  refine ⟨?_, ?_⟩
  · ext y
    constructor
    · intro hy
      refine ⟨unbOpB E f hf y, fun x => ?_⟩
      exact (hsymm hy x.2).symm
    · rintro ⟨z, hz⟩
      exact mem_unbDomainB_of_adjoint E f hf hreal (fun x hx => hz ⟨x, hx⟩)
  · intro x hmem
    have hspec := (⟨↑x, hmem⟩ : T.adjointDomain).property.choose_spec
    refine (unbDomainB_dense E f hf).eq_of_inner_left ℂ (fun v hv => ?_)
    rw [← hspec ⟨v, hv⟩]
    exact (hsymm x.2 hv).symm

/-! ### (6) the converse, and the spectral correspondence -/

/-- Unbounded isometry: `‖T_f x‖² = ∫ ‖f‖² dμ_x` on the domain. -/
theorem norm_unbOpB_sq (E : BorelPVM H) (f : ℝ → ℂ) (hf : Measurable f)
    {x : H} (hx : x ∈ unbDomainB E f) :
    ‖unbOpB E f hf x‖ ^ 2 = ∫ t, ‖f t‖ ^ 2 ∂(scalarPVMMeasureB E x) := by
  have hL : Tendsto (fun n : ℕ => ‖(offDiagOpB E (symTrunc f n) (symTrunc_measurable hf n)
      (symTrunc_norm_le f n)) x‖ ^ 2) atTop (nhds (‖unbOpB E f hf x‖ ^ 2)) :=
    ((continuous_norm.tendsto _).comp (tendsto_unbOpB E f hf hx)).pow 2
  refine tendsto_nhds_unique hL ?_
  simp only [norm_offDiagOpB_apply_sq]
  have hint : Integrable (fun t => ‖f t‖ ^ 2) (scalarPVMMeasureB E x) := hx
  refine tendsto_integral_of_dominated_convergence (fun t => ‖f t‖ ^ 2)
    (fun n => ((symTrunc_measurable hf n).norm.pow_const 2).aestronglyMeasurable) hint
    (fun n => Eventually.of_forall fun t => ?_)
    (Eventually.of_forall fun t => ((continuous_norm.tendsto _).comp (symTrunc_tendsto f t)).pow 2)
  rw [Real.norm_eq_abs, abs_of_nonneg (by positivity)]
  exact pow_le_pow_left₀ (norm_nonneg _) (norm_symTrunc_le f n t) 2

/-- The spectral isometry also compares a bounded symbol with an unbounded one
on its full square-integrability domain. Passing bounded truncations to the
limit identifies the actual vector distance, not merely weak convergence. -/
theorem norm_offDiagOpB_sub_unbOpB_sq (E : BorelPVM H) (g f : ℝ → ℂ) {C : ℝ}
    (hg : Measurable g) (hgb : ∀ t, ‖g t‖ ≤ C) (hf : Measurable f)
    {x : H} (hx : x ∈ unbDomainB E f) :
    ‖offDiagOpB E g hg hgb x - unbOpB E f hf x‖ ^ 2 =
      ∫ t, ‖g t - f t‖ ^ 2 ∂(scalarPVMMeasureB E x) := by
  have hd (n : ℕ) : ∀ t, ‖g t - symTrunc f n t‖ ≤ C + (n : ℝ) := fun t =>
    (norm_sub_le _ _).trans (add_le_add (hgb t) (symTrunc_norm_le f n t))
  have heq (n : ℕ) :
      ‖offDiagOpB E g hg hgb x -
        offDiagOpB E (symTrunc f n) (symTrunc_measurable hf n) (symTrunc_norm_le f n) x‖ ^ 2 =
      ∫ t, ‖g t - symTrunc f n t‖ ^ 2 ∂(scalarPVMMeasureB E x) := by
    have h := congrArg (fun T : H →L[ℂ] H => T x)
      (offDiagOpB_sub E g (symTrunc f n) hg hgb
        (symTrunc_measurable hf n) (symTrunc_norm_le f n)
        (hg.sub (symTrunc_measurable hf n)) (hd n))
    simp only [ContinuousLinearMap.sub_apply] at h
    rw [← h, norm_offDiagOpB_apply_sq]
  have hL : Tendsto (fun n : ℕ => ‖offDiagOpB E g hg hgb x -
      offDiagOpB E (symTrunc f n) (symTrunc_measurable hf n) (symTrunc_norm_le f n) x‖ ^ 2)
      atTop (nhds (‖offDiagOpB E g hg hgb x - unbOpB E f hf x‖ ^ 2)) :=
    ((tendsto_const_nhds.sub (tendsto_unbOpB E f hf hx)).norm).pow 2
  have hint : Integrable (fun t => 2 * (‖g t‖ ^ 2 + ‖f t‖ ^ 2))
      (scalarPVMMeasureB E x) :=
    ((mem_unbDomainB_of_bounded E hg hgb x : Integrable _ _).add hx).const_mul 2
  have hR := tendsto_integral_of_dominated_convergence
    (μ := scalarPVMMeasureB E x)
    (F := fun n t => ‖g t - symTrunc f n t‖ ^ 2)
    (f := fun t => ‖g t - f t‖ ^ 2)
    (fun t => 2 * (‖g t‖ ^ 2 + ‖f t‖ ^ 2))
    (fun n => ((hg.sub (symTrunc_measurable hf n)).norm.pow_const 2).aestronglyMeasurable)
    hint (fun n => Eventually.of_forall fun t => by
      rw [Real.norm_eq_abs, abs_of_nonneg (sq_nonneg _)]
      have hb : ‖g t - symTrunc f n t‖ ≤ ‖g t‖ + ‖f t‖ :=
        (norm_sub_le _ _).trans (add_le_add le_rfl (norm_symTrunc_le f n t))
      have hs := pow_le_pow_left₀ (norm_nonneg _) hb 2
      nlinarith [sq_nonneg (‖g t‖ - ‖f t‖)])
    (Eventually.of_forall fun t =>
      ((tendsto_const_nhds.sub (symTrunc_tendsto f t)).norm).pow 2)
  exact tendsto_nhds_unique (hL.congr heq) hR

/-- Scalar `L²` convergence to a possibly unbounded symbol gives strong
convergence of the bounded spectral integrals on the symbol's domain. -/
theorem offDiagOpB_tendsto_unbOpB_of_L2 (E : BorelPVM H)
    {ι : Type*} {l : Filter ι} (g : ι → ℝ → ℂ) (C : ι → ℝ)
    (hg : ∀ i, Measurable (g i)) (hgb : ∀ i t, ‖g i t‖ ≤ C i)
    (f : ℝ → ℂ) (hf : Measurable f) {x : H} (hx : x ∈ unbDomainB E f)
    (hL2 : Tendsto (fun i => ∫ t, ‖g i t - f t‖ ^ 2 ∂(scalarPVMMeasureB E x))
      l (nhds 0)) :
    Tendsto (fun i => offDiagOpB E (g i) (hg i) (hgb i) x) l
      (nhds (unbOpB E f hf x)) := by
  rw [tendsto_iff_norm_sub_tendsto_zero]
  have h := (Real.continuous_sqrt.tendsto 0).comp hL2
  simp only [Real.sqrt_zero] at h
  convert h using 1
  funext i
  dsimp only [Function.comp_apply]
  rw [← norm_offDiagOpB_sub_unbOpB_sq E (g i) f (hg i) (hgb i) hf hx,
    Real.sqrt_sq (norm_nonneg _)]

#check @norm_offDiagOpB_sub_unbOpB_sq
#check @offDiagOpB_tendsto_unbOpB_of_L2
assert_pure_kernel PhysProof.BorelPVM.norm_offDiagOpB_sub_unbOpB_sq
assert_pure_kernel PhysProof.BorelPVM.offDiagOpB_tendsto_unbOpB_of_L2

/-- **(6) Every Borel PVM is the spectral measure of its own `∫ λ dE`.** -/
theorem representsBW_unbOperatorB (E : BorelPVM H) :
    BoundedTransformLift.RepresentsBW (unbOperatorB E idℂ idℂ_measurable)
      (unbOperatorB_isSelfAdjoint E idℂ idℂ_measurable idℂ_real) E := by
  refine ⟨⟨fun x => ?_, fun x => ?_⟩, fun x y => ?_⟩
  · show x ∈ unbDomainB E idℂ ↔ _
    rw [mem_unbDomainB]
    simp only [norm_idℂ_sq]
  · show _ = ‖unbOpB E idℂ idℂ_measurable (x : H)‖ ^ 2
    rw [norm_unbOpB_sq E idℂ idℂ_measurable x.2]
    simp only [norm_idℂ_sq]
  · show @inner ℂ H _ (unbOpB E idℂ idℂ_measurable (x : H)) (y : H) = _
    rw [unbOpB_symmetric E idℂ idℂ_measurable idℂ_real x.2 y.2,
      inner_unbOpB E idℂ idℂ_measurable y.2 x.2]
    rfl

theorem representsBW_of_eq_unbOperatorB (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : BorelPVM H) (h : T = unbOperatorB E idℂ idℂ_measurable) :
    BoundedTransformLift.RepresentsBW T hsa E := by
  subst h
  exact representsBW_unbOperatorB E

/-- **The spectral correspondence at Borel grade**: `E ↦ ∫ λ dE(λ)` is a bijection from
Borel PVMs onto self-adjoint operators. -/
theorem spectral_correspondenceB [Nontrivial H] :
    Function.Bijective (fun E : BorelPVM H =>
      (⟨unbOperatorB E idℂ idℂ_measurable,
        unbOperatorB_isSelfAdjoint E idℂ idℂ_measurable idℂ_real⟩ :
        {T : UnboundedOperator H // T.IsSelfAdjoint})) := by
  refine ⟨fun E₁ E₂ h => ?_, fun ⟨T, hsa⟩ => ?_⟩
  · have hT := congrArg Subtype.val h
    simp only at hT
    have r₁ := representsBW_unbOperatorB E₁
    have r₂ := representsBW_of_eq_unbOperatorB _
      (unbOperatorB_isSelfAdjoint E₁ idℂ idℂ_measurable idℂ_real) E₂ hT
    exact (BoundedTransformLift.spectral_theoremB _ _).unique r₁ r₂
  · obtain ⟨E, hE, -⟩ := BoundedTransformLift.spectral_theoremB T hsa
    exact ⟨E, Subtype.ext (eq_unbOperatorB_of_representsBW T hsa E hE).symm⟩

end BorelPVM

namespace ProjectionValuedMeasure

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

theorem scalarPVMMeasure_eq_toBorelPVM (E : ProjectionValuedMeasure H) (x : H) :
    scalarPVMMeasure E x = BorelPVM.scalarPVMMeasureB E.toBorelPVM x := by
  refine Measure.ext (fun S hS => ?_)
  rw [scalarPVMMeasure_apply E x S hS, BorelPVM.scalarPVMMeasureB_apply _ x S hS]
  rfl

theorem offDiagIntegral_eq_toBorelPVM (E : ProjectionValuedMeasure H) (f : ℝ → ℂ) (x y : H) :
    offDiagIntegral E f x y = BorelPVM.offDiagIntegralB E.toBorelPVM f x y := by
  simp only [offDiagIntegral, BorelPVM.offDiagIntegralB, scalarPVMMeasure_eq_toBorelPVM]

theorem pvmBorelOp_eq_offDiagOpB (E : ProjectionValuedMeasure H) (f : ℝ → ℂ) {C : ℝ}
    (hm : Measurable f) (hb : ∀ t, ‖f t‖ ≤ C) :
    pvmBorelOp E f hm hb = BorelPVM.offDiagOpB E.toBorelPVM f hm hb :=
  BorelPVM.eq_offDiagOpB_of_inner _ f hm hb _ (fun x y => by
    rw [inner_pvmBorelOp, offDiagIntegral_eq_toBorelPVM])

theorem pvmUnbDomain_eq_unbDomainB (E : ProjectionValuedMeasure H) (f : ℝ → ℂ) :
    pvmUnbDomain E f = BorelPVM.unbDomainB E.toBorelPVM f := by
  ext x
  show Integrable _ (scalarPVMMeasure E x) ↔ Integrable _ (BorelPVM.scalarPVMMeasureB _ x)
  rw [scalarPVMMeasure_eq_toBorelPVM]

theorem pvmUnbOp_eq_unbOpB (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    (hf : Measurable f) (x : H) :
    pvmUnbOp E f hf x = BorelPVM.unbOpB E.toBorelPVM f hf x := by
  unfold pvmUnbOp BorelPVM.unbOpB
  simp only [pvmBorelOp_eq_offDiagOpB]

/-- **The all-sets unbounded calculus IS the Borel one of the restriction.** -/
theorem pvmUnbOperator_eq_unbOperatorB (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    (hf : Measurable f) :
    pvmUnbOperator E f hf = BorelPVM.unbOperatorB E.toBorelPVM f hf := by
  have hD := pvmUnbDomain_eq_unbDomainB E f
  apply UnboundedOperator.ext
  ext ⟨a, b⟩
  constructor
  · rintro ⟨⟨x, hx⟩, hxy⟩
    have hx' : x ∈ BorelPVM.unbDomainB E.toBorelPVM f := by
      rw [← hD]; exact hx
    refine ⟨⟨x, hx'⟩, ?_⟩
    rw [← hxy]
    show (x, BorelPVM.unbOpB E.toBorelPVM f hf x) = (x, pvmUnbOp E f hf x)
    rw [pvmUnbOp_eq_unbOpB]
  · rintro ⟨⟨x, hx⟩, hxy⟩
    have hx' : x ∈ pvmUnbDomain E f := by
      rw [hD]; exact hx
    refine ⟨⟨x, hx'⟩, ?_⟩
    rw [← hxy]
    show (x, pvmUnbOp E f hf x) = (x, BorelPVM.unbOpB E.toBorelPVM f hf x)
    rw [pvmUnbOp_eq_unbOpB]

/-- The s902 open item (a), all-sets grade, closed by transfer. -/
theorem pvmUnbOperator_isSelfAdjoint (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    (hf : Measurable f) (hreal : ∀ t, (starRingEnd ℂ) (f t) = f t) :
    (pvmUnbOperator E f hf).IsSelfAdjoint := by
  rw [pvmUnbOperator_eq_unbOperatorB]
  exact BorelPVM.unbOperatorB_isSelfAdjoint _ f hf hreal

end ProjectionValuedMeasure
end PhysProof

/-! ## Identifying the clamp and truncation constructions
`clampedIntegralUnbounded` (the calculus the all-sets `SpectralMeasure.represents` field
carries) versus `pvmUnbOperator _ idℂ` (s902). If they are one operator, `PVMRepresentsC`
and `PVMRepresentsBorel` are one predicate, and every legacy `SpectralMeasure T hsa`
restricts to a `RepresentsBW` witness -- i.e. to THE Borel spectral measure. -/

open MeasureTheory Filter

namespace PhysProof
namespace ProjectionValuedMeasure

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

theorem clampIntegral_eq_pvmBorelOp (E : ProjectionValuedMeasure H) (N : ℕ) :
    clampIntegral E N
      = pvmBorelOp E (clampId N) (clampId_continuous N).measurable (norm_clampId_le N) :=
  (pvmBorelOp_eq_integralBoundedContinuous E (clampId N) (Nat.cast_nonneg N)
    (norm_clampId_le N) (clampId_continuous N) (clampId_bdd N)).symm

theorem norm_clampIntegral_apply_sq (E : ProjectionValuedMeasure H) (N : ℕ) (x : H) :
    ‖clampIntegral E N x‖ ^ 2 = ∫ t, ‖clampId N t‖ ^ 2 ∂(scalarPVMMeasure E x) := by
  rw [clampIntegral_eq_pvmBorelOp, norm_pvmBorelOp_apply_sq]

end ProjectionValuedMeasure

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

open ProjectionValuedMeasure in
/-- **Second-moment integrability on the clamp domain**: if the clamped
integrals stay norm-bounded at `x` — i.e. `x` lies in the domain of the
clamp calculus, which through the s771 `SpectralMeasure.represents` field
IS `D(A)` — then `s ↦ s²` is integrable against the scalar spectral
measure `μ_x`. The clamped energies
`∫ ‖clampId N‖² dμ_x = ‖(∫ clampId N dE) x‖²` are uniformly bounded
(isometry + hypothesis) and `‖clampId N s‖² → s²` pointwise, so Fatou
bounds the second moment. -/
theorem integrable_sq_of_bddAbove_clampIntegrals
    (E : ProjectionValuedMeasure H) (x : H)
    (hx : BddAbove (Set.range (fun N : ℕ => ‖clampIntegral E N x‖))) :
    Integrable (fun s : ℝ => s ^ 2)
      (BorelPVM.scalarPVMMeasureB E.toBorelPVM x) := by
  obtain ⟨B, hB⟩ := hx
  have henergy : ∀ N : ℕ,
      ∫ s, ‖clampId N s‖ ^ 2 ∂(BorelPVM.scalarPVMMeasureB E.toBorelPVM x)
        ≤ B ^ 2 := by
    intro N
    rw [← scalarPVMMeasure_eq_toBorelPVM,
      ← norm_clampIntegral_apply_sq]
    exact pow_le_pow_left₀ (norm_nonneg _) (hB ⟨N, rfl⟩) 2
  have hclamp_int : ∀ N : ℕ,
      Integrable (fun s : ℝ => ‖clampId N s‖ ^ 2)
        (BorelPVM.scalarPVMMeasureB E.toBorelPVM x) := by
    intro N
    refine (integrable_const ((N : ℝ) ^ 2)).mono'
      (((clampId_continuous N).norm.pow 2).aestronglyMeasurable) ?_
    refine Filter.Eventually.of_forall fun s => ?_
    rw [Real.norm_eq_abs, abs_of_nonneg (sq_nonneg _)]
    exact pow_le_pow_left₀ (norm_nonneg _) (norm_clampId_le N s) 2
  have hlin : ∀ N : ℕ,
      ∫⁻ s, ENNReal.ofReal (‖clampId N s‖ ^ 2)
          ∂(BorelPVM.scalarPVMMeasureB E.toBorelPVM x)
        ≤ ENNReal.ofReal (B ^ 2) := by
    intro N
    rw [← ofReal_integral_eq_lintegral_ofReal (hclamp_int N)
      (Filter.Eventually.of_forall fun s => by positivity)]
    exact ENNReal.ofReal_le_ofReal (henergy N)
  have hpt : ∀ s : ℝ, Filter.Tendsto
      (fun N : ℕ => ENNReal.ofReal (‖clampId N s‖ ^ 2)) Filter.atTop
      (nhds (ENNReal.ofReal (s ^ 2))) := by
    intro s
    apply tendsto_atTop_of_eventually_const (i₀ := ⌈|s|⌉₊)
    intro N hN
    have habs : |s| ≤ (N : ℝ) :=
      le_trans (Nat.le_ceil _) (Nat.cast_le.mpr hN)
    rw [clampId_of_abs_le N habs, Complex.norm_real, Real.norm_eq_abs,
      sq_abs]
  have hmeas : ∀ N : ℕ, Measurable
      (fun s : ℝ => ENNReal.ofReal (‖clampId N s‖ ^ 2)) := fun N =>
    (((clampId_continuous N).norm.pow 2).measurable).ennreal_ofReal
  have hfatou := MeasureTheory.lintegral_liminf_le
    (μ := BorelPVM.scalarPVMMeasureB E.toBorelPVM x) hmeas
  have hliminf_pt : (fun s : ℝ => Filter.liminf
      (fun N : ℕ => ENNReal.ofReal (‖clampId N s‖ ^ 2)) Filter.atTop)
      = fun s : ℝ => ENNReal.ofReal (s ^ 2) := by
    funext s
    exact (hpt s).liminf_eq
  have hbnd : Filter.liminf (fun N : ℕ =>
      ∫⁻ s, ENNReal.ofReal (‖clampId N s‖ ^ 2)
        ∂(BorelPVM.scalarPVMMeasureB E.toBorelPVM x)) Filter.atTop
      ≤ ENNReal.ofReal (B ^ 2) := by
    calc Filter.liminf (fun N : ℕ =>
        ∫⁻ s, ENNReal.ofReal (‖clampId N s‖ ^ 2)
          ∂(BorelPVM.scalarPVMMeasureB E.toBorelPVM x)) Filter.atTop
        ≤ Filter.liminf (fun _ : ℕ => ENNReal.ofReal (B ^ 2))
            Filter.atTop :=
          Filter.liminf_le_liminf (Filter.Eventually.of_forall hlin)
      _ = ENNReal.ofReal (B ^ 2) := Filter.liminf_const _
  have hfin : ∫⁻ s, ENNReal.ofReal (s ^ 2)
      ∂(BorelPVM.scalarPVMMeasureB E.toBorelPVM x) < ⊤ := by
    calc ∫⁻ s, ENNReal.ofReal (s ^ 2)
        ∂(BorelPVM.scalarPVMMeasureB E.toBorelPVM x)
        = ∫⁻ s, Filter.liminf
            (fun N : ℕ => ENNReal.ofReal (‖clampId N s‖ ^ 2))
            Filter.atTop
            ∂(BorelPVM.scalarPVMMeasureB E.toBorelPVM x) := by
          rw [hliminf_pt]
      _ ≤ Filter.liminf (fun N : ℕ =>
            ∫⁻ s, ENNReal.ofReal (‖clampId N s‖ ^ 2)
              ∂(BorelPVM.scalarPVMMeasureB E.toBorelPVM x))
            Filter.atTop := hfatou
      _ ≤ ENNReal.ofReal (B ^ 2) := hbnd
      _ < ⊤ := ENNReal.ofReal_lt_top
  refine ⟨(continuous_pow 2).aestronglyMeasurable, ?_⟩
  rw [MeasureTheory.hasFiniteIntegral_iff_ofReal
    (Filter.Eventually.of_forall fun s => by positivity)]
  exact hfin

namespace ProjectionValuedMeasure

/-- Domain half: bounded clamps iff finite second moment (both directions). -/
theorem mem_clampDomain_iff_integrable (E : ProjectionValuedMeasure H) (x : H) :
    x ∈ clampDomain E ↔ Integrable (fun t : ℝ => t ^ 2) (scalarPVMMeasure E x) := by
  constructor
  · intro hx
    have h := integrable_sq_of_bddAbove_clampIntegrals E x hx
    rwa [← scalarPVMMeasure_eq_toBorelPVM] at h
  · intro hint
    show BddAbove (Set.range (fun N : ℕ => ‖clampIntegral E N x‖))
    refine ⟨Real.sqrt (∫ t, t ^ 2 ∂(scalarPVMMeasure E x)), ?_⟩
    rintro r ⟨N, rfl⟩
    have hle : ‖clampIntegral E N x‖ ^ 2 ≤ ∫ t, t ^ 2 ∂(scalarPVMMeasure E x) := by
      rw [norm_clampIntegral_apply_sq]
      refine integral_mono ?_ hint (fun t => ?_)
      · refine (integrable_const ((N : ℝ) ^ 2)).mono'
          (((clampId_continuous N).measurable.norm.pow_const 2).aestronglyMeasurable)
          (Eventually.of_forall (fun t => ?_))
        rw [Real.norm_eq_abs, abs_of_nonneg (by positivity)]
        exact pow_le_pow_left₀ (norm_nonneg _) (norm_clampId_le N t) 2
      · calc ‖clampId N t‖ ^ 2 ≤ |t| ^ 2 :=
            pow_le_pow_left₀ (norm_nonneg _) (norm_clampId_le_abs N t) 2
          _ = t ^ 2 := sq_abs t
    exact le_trans (le_abs_self _) (Real.abs_le_sqrt hle)

theorem norm_clampId_sub_symTrunc_le (N : ℕ) (t : ℝ) :
    ‖clampId N t - symTrunc idℂ N t‖ ≤ ‖idℂ t‖ := by
  by_cases ht : ‖idℂ t‖ ≤ (N : ℝ)
  · have habs : |t| ≤ (N : ℝ) := by
      simpa [idℂ, Complex.norm_real, Real.norm_eq_abs] using ht
    rw [symTrunc_eq_of_le ht, clampId_of_abs_le N habs]
    simp [idℂ]
  · have h0 : symTrunc idℂ N t = 0 := if_neg ht
    rw [h0, sub_zero]
    simpa [idℂ, Complex.norm_real, Real.norm_eq_abs] using norm_clampId_le_abs N t

/-- Value half: on the domain the clamps converge to the s902 truncation limit. -/
theorem tendsto_clampIntegral_pvmUnbOp (E : ProjectionValuedMeasure H) {x : H}
    (hx : x ∈ pvmUnbDomain E idℂ) :
    Tendsto (fun N : ℕ => clampIntegral E N x) atTop
      (nhds (pvmUnbOp E idℂ idℂ_measurable x)) := by
  have hT := tendsto_pvmUnbOp E idℂ idℂ_measurable hx
  have hint : Integrable (fun t => ‖idℂ t‖ ^ 2) (scalarPVMMeasure E x) := hx
  have hmd : ∀ N : ℕ, Measurable (fun t => clampId N t - symTrunc idℂ N t) := fun N =>
    (clampId_continuous N).measurable.sub (symTrunc_measurable idℂ_measurable N)
  have hbd : ∀ (N : ℕ) (t : ℝ), ‖clampId N t - symTrunc idℂ N t‖ ≤ (N : ℝ) + N :=
    fun N t => (norm_sub_le _ _).trans
      (add_le_add (norm_clampId_le N t) (symTrunc_norm_le idℂ N t))
  have hsq : ∀ N : ℕ, ‖clampIntegral E N x - (pvmBorelOp E (symTrunc idℂ N)
      (symTrunc_measurable idℂ_measurable N) (symTrunc_norm_le idℂ N)) x‖ ^ 2
      = ∫ t, ‖clampId N t - symTrunc idℂ N t‖ ^ 2 ∂(scalarPVMMeasure E x) := by
    intro N
    rw [clampIntegral_eq_pvmBorelOp, ← ContinuousLinearMap.sub_apply,
      ← pvmBorelOp_sub E (clampId N) (symTrunc idℂ N) _ (norm_clampId_le N) _
        (symTrunc_norm_le idℂ N) (hmd N) (hbd N),
      norm_pvmBorelOp_apply_sq]
  have hlim : ∀ᵐ t ∂(scalarPVMMeasure E x), Tendsto
      (fun N : ℕ => ‖clampId N t - symTrunc idℂ N t‖ ^ 2) atTop (nhds 0) := by
    refine Eventually.of_forall (fun t => ?_)
    obtain ⟨N₀, hN₀⟩ := exists_nat_ge ‖idℂ t‖
    refine tendsto_atTop_of_eventually_const (i₀ := N₀) (fun N hN => ?_)
    have ht : ‖idℂ t‖ ≤ (N : ℝ) := le_trans hN₀ (Nat.cast_le.mpr hN)
    have habs : |t| ≤ (N : ℝ) := by
      simpa [idℂ, Complex.norm_real, Real.norm_eq_abs] using ht
    rw [symTrunc_eq_of_le ht, clampId_of_abs_le N habs]
    simp [idℂ]
  have hint0 : Tendsto (fun N : ℕ =>
      ∫ t, ‖clampId N t - symTrunc idℂ N t‖ ^ 2 ∂(scalarPVMMeasure E x)) atTop (nhds 0) := by
    have := tendsto_integral_of_dominated_convergence (fun t => ‖idℂ t‖ ^ 2)
      (fun N => ((hmd N).norm.pow_const 2).aestronglyMeasurable) hint
      (fun N => Eventually.of_forall (fun t => by
        rw [Real.norm_eq_abs, abs_of_nonneg (by positivity)]
        exact pow_le_pow_left₀ (norm_nonneg _) (norm_clampId_sub_symTrunc_le N t) 2))
      hlim
    simpa using this
  have hnorm : Tendsto (fun N : ℕ => ‖clampIntegral E N x - (pvmBorelOp E (symTrunc idℂ N)
      (symTrunc_measurable idℂ_measurable N) (symTrunc_norm_le idℂ N)) x‖) atTop (nhds 0) := by
    have h3 := (Real.continuous_sqrt.tendsto 0).comp hint0
    rw [Real.sqrt_zero] at h3
    refine h3.congr (fun N => ?_)
    simp only [Function.comp_apply]
    rw [← hsq N, Real.sqrt_sq (norm_nonneg _)]
  have hdiff := tendsto_zero_iff_norm_tendsto_zero.mpr hnorm
  simpa using hdiff.add hT

/-- **The clamp calculus IS the s902 truncation calculus at `idℂ`** (hence, by the Borel restriction
bridge, the Borel calculus of the restriction). -/
theorem clampedIntegralUnbounded_eq_pvmUnbOperator (E : ProjectionValuedMeasure H) :
    clampedIntegralUnbounded E = pvmUnbOperator E idℂ idℂ_measurable := by
  have hD : ∀ x : H, x ∈ clampDomain E ↔ x ∈ pvmUnbDomain E idℂ := by
    intro x
    rw [mem_clampDomain_iff_integrable, mem_pvmUnbDomain]
    simp only [BorelPVM.norm_idℂ_sq]
  apply UnboundedOperator.ext
  ext ⟨a, b⟩
  constructor
  · rintro ⟨⟨x, hx⟩, hxy⟩
    have hx' : x ∈ pvmUnbDomain E idℂ := (hD x).mp hx
    refine ⟨⟨x, hx'⟩, ?_⟩
    rw [← hxy]
    show (x, pvmUnbOp E idℂ idℂ_measurable x) = (x, (clampedIntegralUnbounded E).toFun ⟨x, hx⟩)
    rw [clampedIntegralUnbounded_apply_eq_of_tendsto E x hx (tendsto_clampIntegral_pvmUnbOp E hx')]
  · rintro ⟨⟨x, hx⟩, hxy⟩
    have hx' : x ∈ clampDomain E := (hD x).mpr hx
    refine ⟨⟨x, hx'⟩, ?_⟩
    rw [← hxy]
    show (x, (clampedIntegralUnbounded E).toFun ⟨x, hx'⟩) = (x, pvmUnbOp E idℂ idℂ_measurable x)
    rw [clampedIntegralUnbounded_apply_eq_of_tendsto E x hx' (tendsto_clampIntegral_pvmUnbOp E hx)]

end ProjectionValuedMeasure

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- The two all-sets representing predicates are ONE predicate. -/
theorem pvmRepresentsC_iff_pvmRepresentsBorel (T : UnboundedOperator H)
    (pvm : ProjectionValuedMeasure H) :
    PVMRepresentsC T pvm ↔ PVMRepresentsBorel T pvm := by
  unfold PVMRepresentsC PVMRepresentsBorel
  rw [ProjectionValuedMeasure.clampedIntegralUnbounded_eq_pvmUnbOperator]

/-- A weak-form tie with a genuine operator pins the operator (graph equality). -/
theorem eq_of_pvmRepresentsBorel (T : UnboundedOperator H) (pvm : ProjectionValuedMeasure H)
    (h : PVMRepresentsBorel T pvm) :
    T = pvm.pvmUnbOperator idℂ idℂ_measurable := by
  obtain ⟨hdom, hval⟩ := h
  have hmem : ∀ x : H, x ∈ T.domain ↔ x ∈ (pvm.pvmUnbOperator idℂ idℂ_measurable).domain :=
    fun x => by rw [← SetLike.mem_coe, hdom]; rfl
  have hv : ∀ (x : H) (hx : x ∈ T.domain), T.toFun ⟨x, hx⟩
      = (pvm.pvmUnbOperator idℂ idℂ_measurable).toFun ⟨x, (hmem x).mp hx⟩ :=
    fun x hx => ext_inner_right ℂ (fun y => hval x hx ((hmem x).mp hx) y)
  apply UnboundedOperator.ext
  ext ⟨a, b⟩
  constructor
  · rintro ⟨⟨x, hx⟩, hxy⟩
    exact ⟨⟨x, (hmem x).mp hx⟩, by rw [← hxy, hv x hx]⟩
  · rintro ⟨⟨x, hx⟩, hxy⟩
    exact ⟨⟨x, (hmem x).mpr hx⟩, by rw [← hxy, hv x ((hmem x).mpr hx)]⟩

/-- **Every legacy all-sets `SpectralMeasure` restricts to a `RepresentsBW` witness.** -/
theorem SpectralMeasure.representsBW_toBorelPVM (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) (E : SpectralMeasure T hsa) :
    BoundedTransformLift.RepresentsBW T hsa E.pvm.toBorelPVM := by
  have hB := (pvmRepresentsC_iff_pvmRepresentsBorel T E.pvm).mp E.represents
  have hT := (eq_of_pvmRepresentsBorel T E.pvm hB).trans
    (ProjectionValuedMeasure.pvmUnbOperator_eq_unbOperatorB E.pvm idℂ idℂ_measurable)
  exact BorelPVM.representsBW_of_eq_unbOperatorB T hsa _ hT

/-- ... hence the legacy structure's PVM is pinned: it restricts to THE Borel spectral
measure of `spectral_theoremB`. -/
theorem SpectralMeasure.toBorelPVM_eq_lift (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    [Nontrivial H] (E : SpectralMeasure T hsa) :
    E.pvm.toBorelPVM = BoundedTransformLift.spectralBorelPVMUnbounded T hsa :=
  (BoundedTransformLift.spectral_theoremB T hsa).unique
    (SpectralMeasure.representsBW_toBorelPVM T hsa E)
    (BoundedTransformLift.representsBW_lift T hsa)

end PhysProof


namespace PhysProof
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- Package the all-sets unbounded calculus with its self-adjointness and clamp tie. -/
noncomputable def SpectralMeasure.ofBorelCalculus (E : ProjectionValuedMeasure H) :
    SpectralMeasure (E.pvmUnbOperator idℂ idℂ_measurable)
      (ProjectionValuedMeasure.pvmUnbOperator_isSelfAdjoint E idℂ idℂ_measurable
        BorelPVM.idℂ_real) :=
  ⟨E, (pvmRepresentsC_iff_pvmRepresentsBorel _ E).mpr (pvmRepresentsBorel_self E)⟩

/-- The Stone `_borel` twins' `hE : E.RepresentsBorel T hsa` binder is a THEOREM of the
structure: every `SpectralMeasure` satisfies it. -/
theorem SpectralMeasure.representsBorel_of_structure (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) (E : SpectralMeasure T hsa) : E.RepresentsBorel T hsa :=
  (pvmRepresentsC_iff_pvmRepresentsBorel T E.pvm).mp E.represents

end PhysProof

-- Repeated in PhysProof.lean to check the complete imported environment.
assert_pure_kernel PhysProof.BorelPVM.unbOperatorB
assert_pure_kernel PhysProof.BorelPVM.inner_unbOpB
assert_pure_kernel PhysProof.BorelPVM.eq_unbOperatorB_of_representsBW
assert_pure_kernel PhysProof.BorelPVM.spectral_theoremB_operator
assert_pure_kernel PhysProof.BorelPVM.unbOperatorB_isSelfAdjoint
assert_pure_kernel PhysProof.BorelPVM.norm_unbOpB_sq
assert_pure_kernel PhysProof.BorelPVM.spectral_correspondenceB
assert_pure_kernel PhysProof.BorelPVM.idOp_eq_unbOperatorB_dirac_one
assert_pure_kernel PhysProof.BorelPVM.idOp_ne_unbOperatorB_dirac_neg
assert_pure_kernel PhysProof.ProjectionValuedMeasure.pvmUnbOperator_eq_unbOperatorB
assert_pure_kernel PhysProof.ProjectionValuedMeasure.pvmUnbOperator_isSelfAdjoint
assert_pure_kernel PhysProof.integrable_sq_of_bddAbove_clampIntegrals
assert_pure_kernel PhysProof.ProjectionValuedMeasure.clampedIntegralUnbounded_eq_pvmUnbOperator
assert_pure_kernel PhysProof.pvmRepresentsC_iff_pvmRepresentsBorel
assert_pure_kernel PhysProof.SpectralMeasure.representsBW_toBorelPVM
assert_pure_kernel PhysProof.SpectralMeasure.toBorelPVM_eq_lift
assert_pure_kernel PhysProof.SpectralMeasure.ofBorelCalculus
assert_pure_kernel PhysProof.SpectralMeasure.representsBorel_of_structure

/- @dashboard
id: borel_grade_unbounded
label: Unbounded Borel spectral calculus
phase: 1
difficulty: hard
blocks:
blockedBy: borel_grade_calculus
desc: Constructs unbounded spectral operators on their genuine square-integrability domains and proves self-adjointness for real measurable symbols, identifying the Borel, all-sets truncation and clamp constructions.
relevance: Gives the operator-form spectral theorem and a bijection between Borel PVMs and self-adjoint operators on nontrivial Hilbert spaces. It does not prove the Stone group correspondence or retire the all-sets spectral-existence axiom.
-/

/- PLAIN
An energy filter may amplify high energies without any fixed ceiling. It acts
only on states whose amplified output still has finite norm. Increasing finite cutoffs
converge to that operator, and the clamp and truncation recipes give the same
answer on exactly the same states. Self-adjointness also verifies that the
adjoint has no extra states hidden outside this domain.
confidence: 94
-/
