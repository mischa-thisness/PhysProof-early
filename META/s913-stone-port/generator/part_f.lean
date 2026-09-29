/-! ## (f) The generator of the Borel-grade Stone group (unit "generator")

The generator of `stoneGroupB E` is the Borel unbounded calculus at the identity symbol:
`(stoneGroupB E).generator = unbOperatorB E idℂ`. Route:

* the difference quotient `(it)⁻¹ (U(t)x − x)` IS the bounded calculus at the Stone
  quotient symbol `q_t = (it)⁻¹ (e^{itλ} − 1)` (`stoneGroupB_diffQuot_eq_offDiagOpB`,
  pure symbol linearity);
* **(⊇)** on `D_id = {x | ∫ λ² dμ_x < ∞}` the quotient converges to `T_id x`, because
  `‖T_{q_t} x − T_id x‖² = ∫ ‖q_t − λ‖² dμ_x` (unit "group", (a)) and the right side
  `→ 0` by dominated convergence with dominator `4λ²` (`stoneQuotFun_L2_tendsto`);
* **(⊆)** if the quotient converges at `x`, its norms are eventually bounded along
  `t_n = 1/(n+1)`, so `∫ ‖q_{t_n}‖² dμ_x` is bounded while `‖q_{t_n}(λ)‖² → λ²`
  pointwise; Fatou (`integrable_of_tendsto`) puts `λ²` in `L¹(μ_x)`;
* values agree by uniqueness of limits; graph equality via `UnboundedOperator.ext`.
-/

/-- The Stone quotient symbol in the `smul` form that `offDiagOpB_const_smul` produces. -/
theorem stoneQuotFun_eq_smul_sub (t s : ℝ) :
    stoneQuotFun t s = ((t : ℂ) * Complex.I)⁻¹ • (expFun t s - 1) := by
  simp only [stoneQuotFun, smul_eq_mul]

theorem stoneQuotFun_measurable (t : ℝ) : Measurable (stoneQuotFun t) :=
  (stoneQuotFun_continuous t).measurable

/-- A concrete (`t`-dependent) bound for the quotient symbol: `‖q_t(s)‖ ≤ 2‖(it)⁻¹‖`
(the tree's `stoneQuotFun_bdd` is existential). -/
theorem stoneQuotFun_norm_le_two_mul (t s : ℝ) :
    ‖stoneQuotFun t s‖ ≤ 2 * ‖((t : ℂ) * Complex.I)⁻¹‖ := by
  unfold stoneQuotFun
  rw [norm_mul, mul_comm]
  refine mul_le_mul_of_nonneg_right ?_ (norm_nonneg _)
  calc ‖expFun t s - 1‖ ≤ ‖expFun t s‖ + ‖(1 : ℂ)‖ := norm_sub_le _ _
    _ = 2 := by rw [expFun_norm_one, norm_one]; norm_num

/-- `‖e^{itλ} − 1‖ ≤ 2`. -/
theorem expFun_sub_one_norm_le (t s : ℝ) : ‖expFun t s - 1‖ ≤ 2 := by
  calc ‖expFun t s - 1‖ ≤ ‖expFun t s‖ + ‖(1 : ℂ)‖ := norm_sub_le _ _
    _ = 2 := by rw [expFun_norm_one, norm_one]; norm_num

/-- **The difference quotient of the group is the bounded calculus at the quotient
symbol**: `(it)⁻¹ (U_E(t) x − x) = (∫ q_t dE) x`. Symbol linearity only
(`offDiagOpB_sub`, `offDiagOpB_one`, `offDiagOpB_const_smul`). -/
theorem stoneGroupB_diffQuot_eq_offDiagOpB (E : BorelPVM H) (t : ℝ) (x : H) :
    ((t : ℂ) * Complex.I)⁻¹ • (((stoneGroupB E).U t).toClm x - x)
      = offDiagOpB E (stoneQuotFun t) (stoneQuotFun_measurable t)
          (stoneQuotFun_norm_le_two_mul t) x := by
  have hms : Measurable fun s => expFun t s - 1 := (expFun_measurable t).sub measurable_const
  have hbs : ∀ s, ‖expFun t s - 1‖ ≤ 2 := expFun_sub_one_norm_le t
  have hmc : Measurable fun s => ((t : ℂ) * Complex.I)⁻¹ • (expFun t s - 1) := by
    simpa only [smul_eq_mul] using measurable_const.mul hms
  have hbc : ∀ s, ‖((t : ℂ) * Complex.I)⁻¹ • (expFun t s - 1)‖
      ≤ 2 * ‖((t : ℂ) * Complex.I)⁻¹‖ := fun s => by
    rw [norm_smul, mul_comm]
    exact mul_le_mul_of_nonneg_right (hbs s) (norm_nonneg _)
  have h1 : ((stoneGroupB E).U t).toClm x - x = offDiagOpB E (fun s => expFun t s - 1) hms hbs x := by
    rw [stoneGroupB_U_toClm_eq_offDiagOpB,
      offDiagOpB_sub E (expFun t) (fun _ => (1 : ℂ)) (expFun_measurable t) (expFun_bdd_one t)
        measurable_const (Cg := 1) (fun _ => norm_one.le) hms hbs,
      offDiagOpB_one, ContinuousLinearMap.sub_apply, ContinuousLinearMap.one_apply]
  rw [h1, ← ContinuousLinearMap.smul_apply,
    ← offDiagOpB_const_smul E (((t : ℂ) * Complex.I)⁻¹) (fun s => expFun t s - 1) hms hbs hmc hbc]
  exact congrArg (fun T : H →L[ℂ] H => T x)
    (offDiagOpB_congr E (funext fun s => (stoneQuotFun_eq_smul_sub t s).symm) hmc hbc
      (stoneQuotFun_measurable t) (stoneQuotFun_norm_le_two_mul t))

/-- **`L²(μ)` convergence of the quotient symbol, for any measure with finite second
moment**: `∫ ‖q_t − λ‖² dμ → 0` as `t → 0` through nonzero times. Dominated convergence
along the countably generated punctured filter; dominator `(2|λ|)² = 4λ²`, from
`stoneQuotFun_norm_le_abs`; pointwise limit `stoneQuotFun_tendsto`. This is the
measure-generic form of the tree's `stone_quotient_L2_convergence`. -/
theorem stoneQuotFun_L2_tendsto (μ : Measure ℝ)
    (hint : Integrable (fun s : ℝ => s ^ 2) μ) :
    Tendsto (fun t : ℝ => ∫ s, ‖stoneQuotFun t s - idℂ s‖ ^ 2 ∂μ)
      (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhds 0) := by
  have hb : ∀ (t s : ℝ), ‖stoneQuotFun t s - idℂ s‖ ≤ 2 * |s| := by
    intro t s
    calc ‖stoneQuotFun t s - idℂ s‖
        ≤ ‖stoneQuotFun t s‖ + ‖idℂ s‖ := norm_sub_le _ _
      _ ≤ |s| + |s| := by
          refine add_le_add (stoneQuotFun_norm_le_abs t s) ?_
          simp only [idℂ, Complex.norm_real, Real.norm_eq_abs, le_refl]
      _ = 2 * |s| := by ring
  have h := MeasureTheory.tendsto_integral_filter_of_dominated_convergence
    (μ := μ) (l := nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ)
    (F := fun (t : ℝ) (s : ℝ) => ‖stoneQuotFun t s - idℂ s‖ ^ 2)
    (f := fun _ : ℝ => (0 : ℝ))
    (bound := fun s : ℝ => (2 * |s|) ^ 2)
    (Eventually.of_forall fun t =>
      ((((stoneQuotFun_measurable t).sub idℂ_measurable).norm.pow_const 2).aestronglyMeasurable))
    (Eventually.of_forall fun t => Eventually.of_forall fun s => by
      show ‖‖stoneQuotFun t s - idℂ s‖ ^ 2‖ ≤ (2 * |s|) ^ 2
      rw [Real.norm_eq_abs, abs_of_nonneg (sq_nonneg _)]
      exact pow_le_pow_left₀ (norm_nonneg _) (hb t s) 2)
    (by
      have heq : (fun s : ℝ => (2 * |s|) ^ 2) = fun s : ℝ => 4 * s ^ 2 := by
        funext s
        rw [mul_pow, sq_abs]
        norm_num
      rw [heq]
      exact hint.const_mul 4)
    (Eventually.of_forall fun s => by
      have hg : Continuous (fun z : ℂ => ‖z - idℂ s‖ ^ 2) :=
        ((continuous_id.sub continuous_const).norm.pow 2)
      have h3 := (hg.tendsto (idℂ s)).comp (stoneQuotFun_tendsto s)
      simpa [idℂ] using h3)
  simpa using h

/-- The second moment of `μ_x` is finite exactly on `D_id`. -/
theorem mem_unbDomainB_idℂ_iff (E : BorelPVM H) (x : H) :
    x ∈ unbDomainB E idℂ ↔ Integrable (fun s : ℝ => s ^ 2) (scalarPVMMeasureB E x) := by
  rw [mem_unbDomainB]
  simp only [norm_idℂ_sq]

/-- **The quotient converges on `D_id`** to `T_id x = (∫ λ dE) x`. -/
theorem tendsto_stoneGroupB_diffQuot (E : BorelPVM H) {x : H} (hx : x ∈ unbDomainB E idℂ) :
    Tendsto (fun t : ℝ => ((t : ℂ) * Complex.I)⁻¹ • (((stoneGroupB E).U t).toClm x - x))
      (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhds (unbOpB E idℂ idℂ_measurable x)) := by
  rw [tendsto_iff_norm_sub_tendsto_zero]
  have hsq : Tendsto (fun t : ℝ =>
      ‖((t : ℂ) * Complex.I)⁻¹ • (((stoneGroupB E).U t).toClm x - x)
        - unbOpB E idℂ idℂ_measurable x‖ ^ 2)
      (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) (nhds 0) := by
    have heq : ∀ t : ℝ, ‖((t : ℂ) * Complex.I)⁻¹ • (((stoneGroupB E).U t).toClm x - x)
        - unbOpB E idℂ idℂ_measurable x‖ ^ 2
        = ∫ s, ‖stoneQuotFun t s - idℂ s‖ ^ 2 ∂(scalarPVMMeasureB E x) := fun t => by
      rw [stoneGroupB_diffQuot_eq_offDiagOpB,
        norm_offDiagOpB_sub_unbOpB_sq E idℂ (stoneQuotFun t) idℂ_measurable
          (stoneQuotFun_measurable t) (stoneQuotFun_norm_le_two_mul t) hx]
    simp only [heq]
    exact stoneQuotFun_L2_tendsto _ ((mem_unbDomainB_idℂ_iff E x).mp hx)
  have hsqrt := hsq.sqrt
  rw [Real.sqrt_zero] at hsqrt
  refine hsqrt.congr fun t => ?_
  exact Real.sqrt_sq (norm_nonneg _)

/-- **(⊇)** `D_id ⊆ D(A)`. -/
theorem mem_generator_domain_of_mem_unbDomainB (E : BorelPVM H) {x : H}
    (hx : x ∈ unbDomainB E idℂ) : x ∈ (stoneGroupB E).generator.domain :=
  ⟨unbOpB E idℂ idℂ_measurable x, tendsto_stoneGroupB_diffQuot E hx⟩

/-- On `D_id` the generator's value is the calculus value (uniqueness of limits). -/
theorem generator_stoneGroupB_apply (E : BorelPVM H) {x : H}
    (hx : x ∈ (stoneGroupB E).generator.domain) (hx' : x ∈ unbDomainB E idℂ) :
    (stoneGroupB E).generator.toFun ⟨x, hx⟩ = unbOpB E idℂ idℂ_measurable x :=
  tendsto_nhds_unique hx.choose_spec (tendsto_stoneGroupB_diffQuot E hx')

/-- The sequence `t_n = 1/(n+1)` tends to `0` through nonzero times. -/
theorem tendsto_one_div_add_one_nhdsWithin :
    Tendsto (fun n : ℕ => (1 : ℝ) / ((n : ℝ) + 1)) atTop (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) :=
  tendsto_nhdsWithin_iff.mpr ⟨tendsto_one_div_add_atTop_nhds_zero_nat,
    Eventually.of_forall fun n => by
      simp only [Set.mem_compl_iff, Set.mem_singleton_iff]
      positivity⟩

/-- **(⊆)** `D(A) ⊆ D_id`: Fatou along `t_n = 1/(n+1)`. If the quotient converges to
`y`, then `‖q_{t_n} x‖² = ∫ ‖q_{t_n}‖² dμ_x → ‖y‖²`, so these integrals are eventually
`≤ ‖y‖² + 1`, while `‖q_{t_n}(λ)‖² → λ²` pointwise; `integrable_of_tendsto` gives
`λ² ∈ L¹(μ_x)`. -/
theorem mem_unbDomainB_idℂ_of_mem_generator_domain (E : BorelPVM H) {x : H}
    (hx : x ∈ (stoneGroupB E).generator.domain) : x ∈ unbDomainB E idℂ := by
  obtain ⟨y, hy⟩ := hx
  set tn : ℕ → ℝ := fun n => (1 : ℝ) / ((n : ℝ) + 1) with htn_def
  have htn : Tendsto tn atTop (nhdsWithin (0 : ℝ) {(0 : ℝ)}ᶜ) :=
    tendsto_one_div_add_one_nhdsWithin
  -- the quotient along the sequence converges to `y`, so its squared norms converge
  have hyn : Tendsto (fun n : ℕ =>
      ‖((tn n : ℂ) * Complex.I)⁻¹ • (((stoneGroupB E).U (tn n)).toClm x - x)‖ ^ 2)
      atTop (nhds (‖y‖ ^ 2)) :=
    ((hy.comp htn).norm).pow 2
  -- the squared norms are the integrals of the squared symbols
  have hnorm : ∀ n : ℕ,
      ‖((tn n : ℂ) * Complex.I)⁻¹ • (((stoneGroupB E).U (tn n)).toClm x - x)‖ ^ 2
        = ∫ s, ‖stoneQuotFun (tn n) s‖ ^ 2 ∂(scalarPVMMeasureB E x) := fun n => by
    rw [stoneGroupB_diffQuot_eq_offDiagOpB, norm_offDiagOpB_apply_sq]
  simp only [hnorm] at hyn
  -- integrability of each squared symbol (bounded symbol, finite measure)
  have hGint : ∀ n : ℕ,
      Integrable (fun s => ‖stoneQuotFun (tn n) s‖ ^ 2) (scalarPVMMeasureB E x) :=
    fun n => mem_unbDomainB_of_bounded E (stoneQuotFun_measurable (tn n))
      (stoneQuotFun_norm_le_two_mul (tn n)) x
  -- eventually bounded by `‖y‖² + 1`
  have hev : ∀ᶠ n : ℕ in atTop,
      ∫ s, ‖stoneQuotFun (tn n) s‖ ^ 2 ∂(scalarPVMMeasureB E x) ≤ ‖y‖ ^ 2 + 1 :=
    hyn.eventually (eventually_le_nhds (lt_add_one _))
  rw [mem_unbDomainB_idℂ_iff]
  refine integrable_of_tendsto (G := fun n s => ‖stoneQuotFun (tn n) s‖ ^ 2) ?_
    (fun n => (hGint n).aestronglyMeasurable) ?_
  · exact Eventually.of_forall fun s => by
      have h := ((stoneQuotFun_tendsto s).comp htn).norm.pow 2
      simpa [Complex.norm_real, Real.norm_eq_abs, sq_abs] using h
  · have hle : ∀ᶠ n : ℕ in atTop,
        ∫⁻ s, ‖‖stoneQuotFun (tn n) s‖ ^ 2‖ₑ ∂(scalarPVMMeasureB E x)
          ≤ ENNReal.ofReal (‖y‖ ^ 2 + 1) := by
      filter_upwards [hev] with n hn
      rw [← ofReal_integral_norm_eq_lintegral_enorm (hGint n)]
      refine ENNReal.ofReal_le_ofReal ?_
      have : (fun s => ‖‖stoneQuotFun (tn n) s‖ ^ 2‖)
          = fun s => ‖stoneQuotFun (tn n) s‖ ^ 2 := by
        funext s; rw [Real.norm_eq_abs, abs_of_nonneg (by positivity)]
      rw [this]
      exact hn
    exact ne_top_of_le_ne_top ENNReal.ofReal_ne_top
      (Filter.liminf_le_of_frequently_le' hle.frequently)

/-- **The generator of the Borel-grade Stone group is the Borel unbounded calculus at
the identity symbol**: `(stoneGroupB E).generator = ∫ λ dE(λ)`, as unbounded operators
(graph equality). Domains: `mem_generator_domain_of_mem_unbDomainB` (⊇, dominated
convergence) and `mem_unbDomainB_idℂ_of_mem_generator_domain` (⊆, Fatou); values:
`generator_stoneGroupB_apply` (uniqueness of limits). -/
theorem generator_stoneGroupB (E : BorelPVM H) :
    (stoneGroupB E).generator = unbOperatorB E idℂ idℂ_measurable := by
  apply UnboundedOperator.ext
  ext ⟨a, b⟩
  constructor
  · rintro ⟨⟨x, hx⟩, hxy⟩
    refine ⟨⟨x, mem_unbDomainB_idℂ_of_mem_generator_domain E hx⟩, ?_⟩
    rw [← hxy]
    show (x, unbOpB E idℂ idℂ_measurable x) = (x, (stoneGroupB E).generator.toFun ⟨x, hx⟩)
    rw [generator_stoneGroupB_apply E hx (mem_unbDomainB_idℂ_of_mem_generator_domain E hx)]
  · rintro ⟨⟨x, hx⟩, hxy⟩
    refine ⟨⟨x, mem_generator_domain_of_mem_unbDomainB E hx⟩, ?_⟩
    rw [← hxy]
    show (x, (stoneGroupB E).generator.toFun ⟨x, mem_generator_domain_of_mem_unbDomainB E hx⟩)
      = (x, unbOpB E idℂ idℂ_measurable x)
    rw [generator_stoneGroupB_apply E _ hx]

/-- The generator's domain is exactly the finite-second-moment states. -/
theorem generator_stoneGroupB_domain (E : BorelPVM H) (x : H) :
    x ∈ (stoneGroupB E).generator.domain ↔
      Integrable (fun s : ℝ => s ^ 2) (scalarPVMMeasureB E x) :=
  ⟨fun hx => (mem_unbDomainB_idℂ_iff E x).mp (mem_unbDomainB_idℂ_of_mem_generator_domain E hx),
   fun hx => mem_generator_domain_of_mem_unbDomainB E ((mem_unbDomainB_idℂ_iff E x).mpr hx)⟩

/-- The generator of the Borel-grade Stone group is self-adjoint (via the identification
and `unbOperatorB_isSelfAdjoint` at the real symbol `idℂ`). -/
theorem generator_stoneGroupB_isSelfAdjoint (E : BorelPVM H) :
    (stoneGroupB E).generator.IsSelfAdjoint := by
  rw [generator_stoneGroupB]
  exact unbOperatorB_isSelfAdjoint E idℂ idℂ_measurable idℂ_real

/-! ## Inline checks for (f) -/

/-- The domains coincide as submodules, read off the identification. -/
example (E : BorelPVM H) : (stoneGroupB E).generator.domain = unbDomainB E idℂ := by
  rw [generator_stoneGroupB]; rfl

/-- The generator commutes with the group (tree lemma) — consistent with the
identification: at the group's own generator the tree's intertwining law applies. -/
example (E : BorelPVM H) (s : ℝ) (x : (stoneGroupB E).generator.domain) :
    (stoneGroupB E).generator.toFun
        ⟨((stoneGroupB E).U s).toClm ↑x, (stoneGroupB E).generator_domain_invariant s ↑x x.property⟩
      = ((stoneGroupB E).U s).toClm ((stoneGroupB E).generator.toFun x) :=
  (stoneGroupB E).generator_commutes_value s x
