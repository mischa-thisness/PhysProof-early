import PhysProof.Physics.QFT.HKClustering.Fredenhagen
/-!
# A bounded generator admits no nonzero instance

If the energy is bounded and the premises hold for some `τ > 0`, the covariance is zero. In particular
no finite-dimensional diagonal `H` can witness a nonzero covariance, so a non-vacuity control with
nonzero covariance must have an unbounded generator. Reason: both matrix elements extend to entire
functions of complex time, so matching on an interval is matching for all times, and then `τ → ∞`.
-/

noncomputable section
open MeasureTheory Set Filter
open scoped Topology

namespace PhysProof.FredenhagenBounded
open Fredenhagen BorelPVM

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- The energy band `[m, M]` times the exponential at complex time `z`. -/
def bandSymbol (m M : ℝ) (z : ℂ) (x : ℝ) : ℂ :=
  (Icc m M).indicator (fun _ => (1 : ℂ)) x * Complex.exp (Complex.I * z * (x : ℂ))

def bandDerivative (m M : ℝ) (z : ℂ) (x : ℝ) : ℂ := (Complex.I * (x : ℂ)) * bandSymbol m M z x

theorem bandSymbol_measurable (m M : ℝ) (z : ℂ) : Measurable (bandSymbol m M z) := by
  unfold bandSymbol
  exact (measurable_const.indicator measurableSet_Icc).mul (by fun_prop)

theorem bandDerivative_measurable (m M : ℝ) (z : ℂ) : Measurable (bandDerivative m M z) :=
  (measurable_const.mul Complex.measurable_ofReal).mul (bandSymbol_measurable m M z)

theorem bandSymbol_hasDerivAt (m M x : ℝ) (z : ℂ) :
    HasDerivAt (fun w => bandSymbol m M w x) (bandDerivative m M z x) z := by
  have h := ((((hasDerivAt_id z).const_mul Complex.I).mul_const (x : ℂ)).cexp).const_mul
    ((Icc m M).indicator (fun _ => (1 : ℂ)) x)
  refine h.congr_deriv ?_
  dsimp only [bandSymbol, bandDerivative, id_eq]
  ring

/-- The radius of the band. -/
def radius (m M : ℝ) : ℝ := max |m| |M|

theorem abs_le_radius {m M x : ℝ} (hx : x ∈ Icc m M) : |x| ≤ radius m M := by
  rw [abs_le]
  constructor
  · have := neg_le_neg (le_trans (le_abs_self (-m)) (by rw [abs_neg]; exact le_max_left _ _) :
      -m ≤ radius m M)
    have h1 : -radius m M ≤ m := by simpa using this
    exact h1.trans hx.1
  · exact hx.2.trans ((le_abs_self M).trans (le_max_right _ _))

theorem radius_nonneg (m M : ℝ) : 0 ≤ radius m M := (abs_nonneg m).trans (le_max_left _ _)

theorem norm_bandSymbol_le (m M : ℝ) (z : ℂ) (x : ℝ) :
    ‖bandSymbol m M z x‖ ≤ Real.exp (‖z‖ * radius m M) := by
  by_cases hx : x ∈ Icc m M
  · rw [bandSymbol, indicator_of_mem hx, one_mul, Complex.norm_exp]
    apply Real.exp_le_exp.mpr
    have he : (Complex.I * z * (x : ℂ)).re = -z.im * x := by
      simp [Complex.mul_re, Complex.mul_im]
    rw [he]
    calc -z.im * x ≤ |(-z.im) * x| := le_abs_self _
      _ = |z.im| * |x| := by rw [abs_mul, abs_neg]
      _ ≤ ‖z‖ * radius m M :=
        mul_le_mul (Complex.abs_im_le_norm z) (abs_le_radius hx) (abs_nonneg _) (norm_nonneg _)
  · rw [bandSymbol, indicator_of_notMem hx, zero_mul, norm_zero]
    exact (Real.exp_pos _).le

theorem norm_bandDerivative_le (m M : ℝ) (z : ℂ) (x : ℝ) :
    ‖bandDerivative m M z x‖ ≤ radius m M * Real.exp (‖z‖ * radius m M) := by
  by_cases hx : x ∈ Icc m M
  · rw [bandDerivative, norm_mul, norm_mul, Complex.norm_I, one_mul, Complex.norm_real,
      Real.norm_eq_abs]
    exact mul_le_mul (abs_le_radius hx) (norm_bandSymbol_le m M z x) (norm_nonneg _)
      (radius_nonneg m M)
  · simp only [bandDerivative, bandSymbol, indicator_of_notMem hx, zero_mul, mul_zero, norm_zero]
    exact mul_nonneg (radius_nonneg m M) (Real.exp_pos _).le

theorem differentiable_integral_band (m M : ℝ) (μ : Measure ℝ) [IsFiniteMeasure μ] :
    Differentiable ℂ (fun z : ℂ => ∫ x, bandSymbol m M z x ∂μ) := by
  intro z
  have hs : Metric.ball z 1 ∈ 𝓝 z := Metric.ball_mem_nhds z one_pos
  have hi : Integrable (bandSymbol m M z) μ :=
    (integrable_const (Real.exp (‖z‖ * radius m M))).mono'
      (bandSymbol_measurable m M z).aestronglyMeasurable
      (ae_of_all _ (norm_bandSymbol_le m M z))
  have hbound : ∀ᵐ x ∂μ, ∀ w ∈ Metric.ball z 1, ‖bandDerivative m M w x‖ ≤
      radius m M * Real.exp ((‖z‖ + 1) * radius m M) := by
    refine ae_of_all _ (fun x w hw => (norm_bandDerivative_le m M w x).trans ?_)
    apply mul_le_mul_of_nonneg_left _ (radius_nonneg m M)
    apply Real.exp_le_exp.mpr
    apply mul_le_mul_of_nonneg_right _ (radius_nonneg m M)
    have : ‖w - z‖ < 1 := by simpa [dist_eq_norm] using hw
    have := norm_le_norm_add_norm_sub z w
    have h2 := norm_sub_rev z w
    have h3 : ‖w - z‖ < 1 := by simpa [dist_eq_norm] using hw
    linarith
  exact (hasDerivAt_integral_of_dominated_loc_of_deriv_le hs
    (Eventually.of_forall (fun w => (bandSymbol_measurable m M w).aestronglyMeasurable)) hi
    (bandDerivative_measurable m M z).aestronglyMeasurable hbound
    (integrable_const _)
    (ae_of_all _ (fun x w _ => bandSymbol_hasDerivAt m M x w))).2.differentiableAt

/-- The band matrix element, entire in complex time. -/
def bandCont (E : BorelPVM H) (m M : ℝ) (u v : H) (z : ℂ) : ℂ :=
  offDiagIntegralB E (bandSymbol m M z) u v

theorem differentiable_bandCont (E : BorelPVM H) (m M : ℝ) (u v : H) :
    Differentiable ℂ (bandCont E m M u v) := by
  unfold bandCont offDiagIntegralB
  have hd := fun w => differentiable_integral_band m M (scalarPVMMeasureB E w)
  exact (((hd _).sub (hd _)).add (((hd _).sub (hd _)).mul_const Complex.I)).div_const 4

/-- On a band vector the real boundary is the group matrix element. -/
theorem bandCont_real (E : BorelPVM H) {m M : ℝ} (u : H) {v : H}
    (hv : (E.proj (Icc m M) measurableSet_Icc).toClm v = v) (t : ℝ) :
    bandCont E m M u v (t : ℂ) = inner ℂ u (E.expOp t v) := by
  have hb : ∀ x, ‖(Icc m M).indicator (fun _ => (1 : ℂ)) x * expFun t x‖ ≤ 1 := by
    intro x
    by_cases hx : x ∈ Icc m M
    · simpa only [indicator_of_mem hx, one_mul] using (BorelPVM.expFun_norm t x).le
    · simp [indicator_of_notMem hx]
  exact FreeScalarComplexTimeCorrelation.cutoff_integral_of_fixed E (expFun t) (expFun_measurable t)
    (fun x => (BorelPVM.expFun_norm t x).le) measurableSet_Icc
    (bandSymbol_measurable m M (t : ℂ)) hb u v hv

/-- A centered vector lies in the band when the energy is bounded by `M`. -/
theorem band_centered {E : BorelPVM H} {m M : ℝ} {Ω : H} (h : GappedVacuum E m Ω)
    (hbdd : E.proj (Ioi M) measurableSet_Ioi = OrthogonalProjection.zero) (v : H) :
    (E.proj (Icc m M) measurableSet_Icc).toClm (centered Ω v) = centered Ω v := by
  have hset : Icc m M = Ici m ∩ Iic M := by
    ext x
    simp [mem_Icc, mem_Ici, mem_Iic]
  rw [E.proj_congr hset measurableSet_Icc (measurableSet_Ici.inter measurableSet_Iic)]
  rw [E.proj_inter _ _ measurableSet_Ici measurableSet_Iic]
  have hc : (Ioi M)ᶜ = Iic M := by
    ext x
    simp
  have h1 : (E.proj (Iic M) measurableSet_Iic).toClm (centered Ω v) = centered Ω v := by
    rw [E.proj_congr hc.symm measurableSet_Iic (measurableSet_Ioi.compl)]
    exact BorelPVM.proj_compl_apply_of_proj_eq_zero E measurableSet_Ioi hbdd _
  rw [ContinuousLinearMap.comp_apply, h1]
  exact h.above_centered v

/-- Matching on an interval is matching for all times when the energy is bounded. -/
theorem match_all {E : BorelPVM H} {m M : ℝ} {Ω : H} (h : GappedVacuum E m Ω)
    (hbdd : E.proj (Ioi M) measurableSet_Ioi = OrthogonalProjection.zero)
    {τ : ℝ} (hτ : 0 < τ) (a b c d : H)
    (hmatch : ∀ t : ℝ, |t| < τ →
      inner ℂ a (E.expOp t b) - inner ℂ a Ω * inner ℂ Ω b =
        inner ℂ c (E.expOp (-t) d) - inner ℂ c Ω * inner ℂ Ω d) (t : ℝ) :
    inner ℂ a (E.expOp t b) - inner ℂ a Ω * inner ℂ Ω b =
      inner ℂ c (E.expOp (-t) d) - inner ℂ c Ω * inner ℂ Ω d := by
  let f : ℂ → ℂ := bandCont E m M (centered Ω a) (centered Ω b)
  let g : ℂ → ℂ := fun z => bandCont E m M (centered Ω c) (centered Ω d) (-z)
  have hreal_f (t : ℝ) : f (t : ℂ) = inner ℂ a (E.expOp t b) - inner ℂ a Ω * inner ℂ Ω b := by
    rw [← h.centered_coefficient]
    exact bandCont_real E _ (band_centered h hbdd b) t
  have hreal_g (t : ℝ) : g (t : ℂ) = inner ℂ c (E.expOp (-t) d) - inner ℂ c Ω * inner ℂ Ω d := by
    rw [← h.centered_coefficient]
    change bandCont E m M (centered Ω c) (centered Ω d) (-(t : ℂ)) = _
    rw [← Complex.ofReal_neg]
    exact bandCont_real E _ (band_centered h hbdd d) (-t)
  have hf : Differentiable ℂ f := differentiable_bandCont E m M _ _
  have hg : Differentiable ℂ g :=
    (differentiable_bandCont E m M (centered Ω c) (centered Ω d)).comp differentiable_neg
  have hfa : AnalyticOnNhd ℂ f univ := hf.differentiableOn.analyticOnNhd isOpen_univ
  have hga : AnalyticOnNhd ℂ g univ := hg.differentiableOn.analyticOnNhd isOpen_univ
  have hfreq : ∃ᶠ z in 𝓝[≠] (0 : ℂ), f z = g z := by
    have htend : Tendsto (fun t : ℝ => (t : ℂ)) (𝓝[≠] 0) (𝓝[≠] 0) := by
      apply tendsto_nhdsWithin_of_tendsto_nhds_of_eventually_within
      · exact (Complex.continuous_ofReal.tendsto 0).mono_left nhdsWithin_le_nhds
      · filter_upwards [self_mem_nhdsWithin] with t ht
        simpa using ht
    apply htend.frequently
    apply Eventually.frequently
    have hmem : Ioo (-τ) τ ∈ 𝓝 (0 : ℝ) := Ioo_mem_nhds (by linarith) hτ
    filter_upwards [nhdsWithin_le_nhds hmem] with t ht
    rw [hreal_f, hreal_g]
    exact hmatch t (abs_lt.mpr ht)
  have heq := hfa.eqOn_of_preconnected_of_frequently_eq hga isPreconnected_univ (mem_univ 0) hfreq
  have := heq (mem_univ (t : ℂ))
  rwa [hreal_f, hreal_g] at this

/-- **A bounded generator forces zero covariance.** -/
theorem bounded_generator_forces_zero {E : BorelPVM H} {m M : ℝ} {Ω : H} (h : GappedVacuum E m Ω)
    (hbdd : E.proj (Ioi M) measurableSet_Ioi = OrthogonalProjection.zero)
    {τ : ℝ} (hτ : 0 < τ) {A B : H →L[ℂ] H} (hc : CommutesOnCollar E τ A B) :
    covariance Ω A B = 0 := by
  have hmatch : ∀ t : ℝ, |t| < τ →
      inner ℂ (A.adjoint Ω) (E.expOp t (B Ω)) - inner ℂ (A.adjoint Ω) Ω * inner ℂ Ω (B Ω) =
        inner ℂ (B.adjoint Ω) (E.expOp (-t) (A Ω)) -
          inner ℂ (B.adjoint Ω) Ω * inner ℂ Ω (A Ω) := by
    intro t ht
    simp only [ContinuousLinearMap.adjoint_inner_left]
    rw [boundary_match h hc t ht, mul_comm]
  have hall := match_all h hbdd hτ _ _ _ _ hmatch
  set K := Real.sqrt ((‖centered Ω (A.adjoint Ω)‖ * ‖centered Ω (B Ω)‖) *
    (‖centered Ω (B.adjoint Ω)‖ * ‖centered Ω (A Ω)‖)) with hK
  have hb : ∀ σ : ℝ, 0 < σ → ‖covariance Ω A B‖ ≤ Real.exp (-m * σ) * K := by
    intro σ hσ
    have hv := vector_form h hσ (A.adjoint Ω) (B Ω) (B.adjoint Ω) (A Ω) (fun t _ => hall t)
    simp only [ContinuousLinearMap.adjoint_inner_left] at hv
    exact hv
  have hlim : Tendsto (fun σ : ℝ => Real.exp (-m * σ) * K) atTop (𝓝 (0 * K)) := by
    apply Tendsto.mul_const
    apply Real.tendsto_exp_atBot.comp
    exact Tendsto.const_mul_atTop_of_neg (neg_lt_zero.mpr h.mass_pos) tendsto_id
  rw [zero_mul] at hlim
  have hle : ‖covariance Ω A B‖ ≤ 0 := by
    apply ge_of_tendsto hlim
    filter_upwards [eventually_gt_atTop 0] with σ hσ using hb σ hσ
  exact norm_le_zero_iff.mp hle

#print axioms differentiable_bandCont
#print axioms match_all
#print axioms bounded_generator_forces_zero

end PhysProof.FredenhagenBounded
