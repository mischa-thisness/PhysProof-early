import PhysProof.Physics.QFT.HKClustering.FredenhagenCore
import PhysProof.Physics.QFT.FreeField.FreeScalarComplexTimeCorrelation

/-!
# Fredenhagen's 1985 cluster theorem, abstract form

Commun. Math. Phys. 97, 461-463. No regions and no net: a Hilbert space, a self-adjoint generator
with spectrum in `{0} ∪ [m, ∞)`, a unique normalized zero eigenvector `Ω`, bounded `A`, `B`, and
commutation of the time translate of `A` with `B` on `|t| ≤ τ`. Conclusion:
`|⟪Ω,ABΩ⟫ - ⟪Ω,AΩ⟫⟪Ω,BΩ⟫| ≤ e^{-mτ} (‖A*Ω‖ ‖BΩ‖ ‖AΩ‖ ‖B*Ω‖)^{1/2}`.

The generator is represented by the repo's `BorelPVM`, its proved spectral-theorem grade:
`U t = E.expOp t = ∫ e^{itλ} dE`, a strongly continuous unitary group by `expOp_strong_continuity`.
`SpectralMeasureB T hsa` attaches such a PVM to any self-adjoint `T` (corollary below).

The only inputs specific to the free net in `FreeScalarComplexTimeCorrelation` were the gap and the
rank-one zero projection. Both are hypotheses here.
-/

noncomputable section
open MeasureTheory Set Filter
open scoped Topology

namespace PhysProof.Fredenhagen
open RealAxisGluing FreeScalarComplexTimeCorrelation

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- The measurability witness for the complement of `{0} ∪ [m, ∞)`. -/
theorem measurableSet_offSpectrum (m : ℝ) : MeasurableSet ({0} ∪ Ici m : Set ℝ)ᶜ :=
  ((measurableSet_singleton 0).union measurableSet_Ici).compl

/-- Fredenhagen's spectral hypotheses on a PVM `E` and a vector `Ω`: positive `m`, no spectrum off
`{0} ∪ [m, ∞)`, unit `Ω`, and zero-energy projection exactly the projection onto the line of `Ω`
(this last clause is the nondegeneracy). -/
structure GappedVacuum (E : BorelPVM H) (m : ℝ) (Ω : H) : Prop where
  mass_pos : 0 < m
  support : E.proj ({0} ∪ Ici m)ᶜ (measurableSet_offSpectrum m) = OrthogonalProjection.zero
  unit : ‖Ω‖ = 1
  zero_eq : (E.proj {0} (measurableSet_singleton 0)).toClm = InnerProductSpace.rankOne ℂ Ω Ω

/-- Remove the component along `Ω`. -/
def centered (Ω v : H) : H := v - inner ℂ Ω v • Ω

namespace GappedVacuum

variable {E : BorelPVM H} {m : ℝ} {Ω : H}

theorem inner_self_eq_one (h : GappedVacuum E m Ω) : inner ℂ Ω Ω = (1 : ℂ) := by
  rw [inner_self_eq_norm_sq_to_K, h.unit]
  simp

theorem proj_zero_apply (h : GappedVacuum E m Ω) (v : H) :
    (E.proj {0} (measurableSet_singleton 0)).toClm v = inner ℂ Ω v • Ω := by
  rw [h.zero_eq]
  rfl

theorem proj_zero_vacuum (h : GappedVacuum E m Ω) :
    (E.proj {0} (measurableSet_singleton 0)).toClm Ω = Ω := by
  rw [h.proj_zero_apply, h.inner_self_eq_one, one_smul]

theorem neg_zero (h : GappedVacuum E m Ω) :
    E.proj (Iio 0) measurableSet_Iio = OrthogonalProjection.zero := by
  apply BorelPVM.proj_subset_zero E measurableSet_Iio (measurableSet_offSpectrum m) _ h.support
  intro x hx hmem
  have hx' : x < 0 := hx
  rcases hmem with h0 | hm
  · exact absurd h0 (ne_of_lt hx')
  · exact absurd (lt_of_lt_of_le h.mass_pos hm) (not_lt_of_gt hx')

theorem gap_zero (h : GappedVacuum E m Ω) :
    E.proj (Ioo 0 m) measurableSet_Ioo = OrthogonalProjection.zero := by
  apply BorelPVM.proj_subset_zero E measurableSet_Ioo (measurableSet_offSpectrum m) _ h.support
  intro x hx hmem
  rcases hmem with h0 | hm
  · exact absurd h0 (ne_of_gt hx.1)
  · exact absurd hx.2 (not_lt_of_ge hm)

theorem spectral_centered_eq (h : GappedVacuum E m Ω) (v : H) :
    SpectralCorrelationDecay.centered E v = centered Ω v := by
  change v - (E.proj {0} (measurableSet_singleton 0)).toClm v = _
  rw [h.proj_zero_apply]
  rfl

/-- A centered vector lies in the band above the gap. -/
theorem above_centered (h : GappedVacuum E m Ω) (v : H) :
    (E.proj (Ici m) measurableSet_Ici).toClm (centered Ω v) = centered Ω v := by
  rw [← h.spectral_centered_eq]
  exact SpectralCorrelationDecay.centered_supported E h.mass_pos h.neg_zero h.gap_zero v

theorem norm_centered_le (h : GappedVacuum E m Ω) (v : H) : ‖centered Ω v‖ ≤ ‖v‖ := by
  have he : (E.proj ({0} : Set ℝ)ᶜ (measurableSet_singleton 0).compl).toClm v = centered Ω v := by
    rw [BorelPVM.proj_compl E (measurableSet_singleton 0) v, h.proj_zero_apply]
    rfl
  rw [← he]
  exact (E.proj _ _).norm_apply_le v

/-- The vacuum is invariant under the group. -/
theorem expOp_vacuum (h : GappedVacuum E m Ω) (t : ℝ) : E.expOp t Ω = Ω := by
  let s : Set ℝ := {0}
  have hs : MeasurableSet s := measurableSet_singleton 0
  have hm' : Measurable (fun x => s.indicator (fun _ => (1 : ℂ)) x * expFun t x) :=
    (BorelPVM.indicatorB_one_measurable hs).mul (expFun_measurable t)
  have heq : (fun x => s.indicator (fun _ => (1 : ℂ)) x * expFun t x) =
      fun x => s.indicator (fun _ => (1 : ℂ)) x := by
    funext x
    by_cases hx : x ∈ s
    · have hx0 : x = 0 := hx
      simp [hx0, expFun]
    · simp [indicator_of_notMem hx]
  have hb : ∀ x, ‖s.indicator (fun _ => (1 : ℂ)) x * expFun t x‖ ≤ 1 := by
    intro x
    rw [congrFun heq x]
    exact BorelPVM.indicatorB_one_bdd s x
  have hc := BorelPVM.offDiagOpB_proj_right_of E (expFun t) (expFun_measurable t)
    (fun x => (BorelPVM.expFun_norm t x).le) hs hm' hb
  rw [BorelPVM.offDiagOpB_congr E heq hm' hb (BorelPVM.indicatorB_one_measurable hs)
    (BorelPVM.indicatorB_one_bdd s), BorelPVM.offDiagOpB_indicator E hs] at hc
  have ha := congrArg (fun T : H →L[ℂ] H => T Ω) hc
  simp only [ContinuousLinearMap.comp_apply] at ha
  rw [show (E.proj s hs).toClm Ω = Ω from h.proj_zero_vacuum] at ha
  exact ha

/-- The group preserves the coefficient against the vacuum. -/
theorem inner_vacuum_expOp (h : GappedVacuum E m Ω) (t : ℝ) (x : H) :
    inner ℂ Ω (E.expOp t x) = inner ℂ Ω x := by
  have := BorelPVM.expOp_inner_preserving E t Ω x
  rwa [h.expOp_vacuum] at this

/-- The connected coefficient, as a centered matrix element of the group. -/
theorem centered_coefficient (h : GappedVacuum E m Ω) (t : ℝ) (u v : H) :
    inner ℂ (centered Ω u) (E.expOp t (centered Ω v)) =
      inner ℂ u (E.expOp t v) - inner ℂ u Ω * inner ℂ Ω v := by
  have h1 : inner ℂ Ω (centered Ω v) = (0 : ℂ) := by
    simp only [centered, inner_sub_right, inner_smul_right, h.inner_self_eq_one, mul_one, sub_self]
  have h2 : inner ℂ Ω (E.expOp t (centered Ω v)) = (0 : ℂ) := by
    rw [h.inner_vacuum_expOp, h1]
  have h3 : E.expOp t (centered Ω v) = E.expOp t v - inner ℂ Ω v • Ω := by
    simp only [centered, map_sub, map_smul, h.expOp_vacuum]
  have h4 : inner ℂ (centered Ω u) (E.expOp t (centered Ω v)) =
      inner ℂ u (E.expOp t (centered Ω v)) := by
    conv_lhs => rw [centered, inner_sub_left, inner_smul_left, h2, mul_zero, sub_zero]
  rw [h4, h3, inner_sub_right, inner_smul_right, mul_comm]

end GappedVacuum

/-- The positive-energy spectral continuation of a matrix element. -/
def cont (E : BorelPVM H) (Δ : ℝ) (u v : H) (z : ℂ) : ℂ :=
  BorelPVM.offDiagIntegralB E (symbol Δ z) u v

theorem norm_cont_le (E : BorelPVM H) (Δ : ℝ) (u v : H) {z : ℂ} (hz : 0 ≤ z.im) :
    ‖cont E Δ u v z‖ ≤ Real.exp (-Δ * z.im) * ‖u‖ * ‖v‖ :=
  BorelPVM.norm_offDiagIntegralB_le_sharp E (symbol_measurable Δ z) (symbol_bound Δ hz) u v

theorem continuousOn_cont (E : BorelPVM H) {Δ : ℝ} (hΔ : 0 ≤ Δ) (u v : H) :
    ContinuousOn (cont E Δ u v) {z : ℂ | 0 ≤ z.im} := by
  unfold cont BorelPVM.offDiagIntegralB
  exact (((continuousOn_integral_symbol hΔ _).sub (continuousOn_integral_symbol hΔ _)).add
    (((continuousOn_integral_symbol hΔ _).sub (continuousOn_integral_symbol hΔ _)).mul
      continuousOn_const)).div_const 4

theorem differentiableAt_cont (E : BorelPVM H) {Δ : ℝ} (hΔ : 0 ≤ Δ) (u v : H)
    {z : ℂ} (hz : 0 < z.im) : DifferentiableAt ℂ (cont E Δ u v) z := by
  unfold cont BorelPVM.offDiagIntegralB
  exact ((((hasDerivAt_integral_symbol hΔ _ hz).sub
      (hasDerivAt_integral_symbol hΔ _ hz)).add
    (((hasDerivAt_integral_symbol hΔ _ hz).sub (hasDerivAt_integral_symbol hΔ _ hz)).mul_const
      Complex.I)).div_const 4).differentiableAt

theorem analyticOnNhd_cont (E : BorelPVM H) {Δ : ℝ} (hΔ : 0 ≤ Δ) (u v : H) :
    AnalyticOnNhd ℂ (cont E Δ u v) {z : ℂ | 0 < z.im} :=
  (show DifferentiableOn ℂ (cont E Δ u v) {z : ℂ | 0 < z.im} from
    fun _ hz => (differentiableAt_cont E hΔ u v hz).differentiableWithinAt).analyticOnNhd
      (isOpen_lt continuous_const Complex.continuous_im)

/-- On a vector above the gap the real boundary is the group matrix element. -/
theorem cont_real (E : BorelPVM H) {Δ : ℝ} (hΔ : 0 ≤ Δ) (u : H) {v : H}
    (hv : (E.proj (Ici Δ) measurableSet_Ici).toClm v = v) (t : ℝ) :
    cont E Δ u v (t : ℂ) = inner ℂ u (E.expOp t v) := by
  have hb : ∀ x, ‖symbol Δ (t : ℂ) x‖ ≤ 1 := symbol_le_one hΔ (by simp)
  exact cutoff_integral_of_fixed E (expFun t) (expFun_measurable t)
    (fun x => (BorelPVM.expFun_norm t x).le) measurableSet_Ici
    (symbol_measurable Δ (t : ℂ)) hb u v hv

/-- **Vector form.** Four vectors whose connected coefficients match on `|t| < τ`. No operators
appear; this is the abstract content of the analytic-continuation argument. -/
theorem vector_form {E : BorelPVM H} {m : ℝ} {Ω : H} (h : GappedVacuum E m Ω)
    {τ : ℝ} (hτ : 0 < τ) (a b c d : H)
    (hmatch : ∀ t : ℝ, |t| < τ →
      inner ℂ a (E.expOp t b) - inner ℂ a Ω * inner ℂ Ω b =
        inner ℂ c (E.expOp (-t) d) - inner ℂ c Ω * inner ℂ Ω d) :
    ‖inner ℂ a b - inner ℂ a Ω * inner ℂ Ω b‖ ≤
      Real.exp (-m * τ) * Real.sqrt
        ((‖centered Ω a‖ * ‖centered Ω b‖) * (‖centered Ω c‖ * ‖centered Ω d‖)) := by
  have hm0 : 0 ≤ m := h.mass_pos.le
  let fp : ℂ → ℂ := cont E m (centered Ω a) (centered Ω b)
  let fm : ℂ → ℂ := fun z => cont E m (centered Ω c) (centered Ω d) (-z)
  have hreal_p (t : ℝ) : fp (t : ℂ) =
      inner ℂ a (E.expOp t b) - inner ℂ a Ω * inner ℂ Ω b := by
    rw [← h.centered_coefficient]
    exact cont_real E hm0 _ (h.above_centered b) t
  have hreal_m (t : ℝ) : fm (t : ℂ) =
      inner ℂ c (E.expOp (-t) d) - inner ℂ c Ω * inner ℂ Ω d := by
    rw [← h.centered_coefficient]
    change cont E m (centered Ω c) (centered Ω d) (-(t : ℂ)) = _
    rw [← Complex.ofReal_neg]
    exact cont_real E hm0 _ (h.above_centered d) (-t)
  have hcp : ContinuousOn fp {z : ℂ | 0 ≤ z.im} := continuousOn_cont E hm0 _ _
  have hcm : ContinuousOn fm {z : ℂ | z.im ≤ 0} := by
    apply (continuousOn_cont E hm0 (centered Ω c) (centered Ω d)).comp continuous_neg.continuousOn
    intro z hz
    change 0 ≤ (-z).im
    rw [Complex.neg_im]
    exact neg_nonneg.mpr hz
  have hap : AnalyticOnNhd ℂ fp {z : ℂ | 0 < z.im} := analyticOnNhd_cont E hm0 _ _
  have ham : AnalyticOnNhd ℂ fm {z : ℂ | z.im < 0} := by
    apply (analyticOnNhd_cont E hm0 (centered Ω c) (centered Ω d)).comp analyticOnNhd_id.neg
    intro z hz
    change 0 < (-z).im
    rw [Complex.neg_im]
    exact neg_pos.mpr hz
  have hglue := analyticOnNhd_glue τ hcp hcm hap ham (fun t ht => by
    rw [hreal_p, hreal_m]
    exact hmatch t ht)
  have hup : ∀ z ∈ collarDomain τ, 0 ≤ z.im →
      ‖glue fp fm z‖ ≤ (‖centered Ω a‖ * ‖centered Ω b‖) * Real.exp (-m * z.im) := by
    intro z _ hz
    rw [glue_upper _ _ z hz]
    have := norm_cont_le E m (centered Ω a) (centered Ω b) hz
    calc _ ≤ _ := this
      _ = _ := by ring
  have hlo : ∀ z ∈ collarDomain τ, z.im < 0 →
      ‖glue fp fm z‖ ≤ (‖centered Ω c‖ * ‖centered Ω d‖) * Real.exp (m * z.im) := by
    intro z _ hz
    rw [glue_lower _ _ z hz]
    have := norm_cont_le E m (centered Ω c) (centered Ω d) (z := -z)
      (by simpa using hz.le)
    calc ‖fm z‖ ≤ _ := this
      _ = _ := by
        rw [Complex.neg_im, show -m * -z.im = m * z.im by ring]
        ring
  have hcore := FredenhagenCore.collar_decay_geom hτ hm0
    (mul_nonneg (norm_nonneg _) (norm_nonneg _)) (mul_nonneg (norm_nonneg _) (norm_nonneg _))
    hglue hup hlo
  have hzero : glue fp fm 0 = inner ℂ a b - inner ℂ a Ω * inner ℂ Ω b := by
    rw [glue_upper _ _ 0 (by simp)]
    have := hreal_p 0
    rw [Complex.ofReal_zero, BorelPVM.expOp_zero] at this
    exact this
  rwa [hzero] at hcore

/-- The connected coefficient of two bounded operators, in the order Fredenhagen writes it. -/
def covariance (Ω : H) (A B : H →L[ℂ] H) : ℂ :=
  inner ℂ Ω (A (B Ω)) - inner ℂ Ω (A Ω) * inner ℂ Ω (B Ω)

/-- Commutation of the time translate of `A` with `B` on the open interval `|t| < τ`. -/
def CommutesOnCollar (E : BorelPVM H) (τ : ℝ) (A B : H →L[ℂ] H) : Prop :=
  ∀ t : ℝ, |t| < τ → Commute ((E.expOp t).comp (A.comp (E.expOp (-t)))) B

/-- Commutation on the interval gives equality of the two vacuum boundary values. -/
theorem boundary_match {E : BorelPVM H} {m : ℝ} {Ω : H} (h : GappedVacuum E m Ω)
    {τ : ℝ} {A B : H →L[ℂ] H} (hc : CommutesOnCollar E τ A B) (t : ℝ) (ht : |t| < τ) :
    inner ℂ Ω (A (E.expOp t (B Ω))) = inner ℂ Ω (B (E.expOp (-t) (A Ω))) := by
  have hc' := hc (-t) (by rwa [abs_neg])
  have he := congrArg (fun T : H →L[ℂ] H => inner ℂ Ω (T Ω)) hc'.eq
  simp only [mul_apply_eq_comp, ContinuousLinearMap.comp_apply, neg_neg] at he
  rw [h.inner_vacuum_expOp, h.expOp_vacuum] at he
  exact he

/-- **Sharper form.** Exact `e^{-mτ}`, with the vectors centered, and with commutation only on the
open interval. -/
theorem fredenhagen_centered {E : BorelPVM H} {m : ℝ} {Ω : H} (h : GappedVacuum E m Ω)
    {τ : ℝ} (hτ : 0 < τ) {A B : H →L[ℂ] H} (hc : CommutesOnCollar E τ A B) :
    ‖covariance Ω A B‖ ≤ Real.exp (-m * τ) * Real.sqrt
      ((‖centered Ω (A.adjoint Ω)‖ * ‖centered Ω (B Ω)‖) *
        (‖centered Ω (B.adjoint Ω)‖ * ‖centered Ω (A Ω)‖)) := by
  have hmatch : ∀ t : ℝ, |t| < τ →
      inner ℂ (A.adjoint Ω) (E.expOp t (B Ω)) - inner ℂ (A.adjoint Ω) Ω * inner ℂ Ω (B Ω) =
        inner ℂ (B.adjoint Ω) (E.expOp (-t) (A Ω)) -
          inner ℂ (B.adjoint Ω) Ω * inner ℂ Ω (A Ω) := by
    intro t ht
    simp only [ContinuousLinearMap.adjoint_inner_left]
    rw [boundary_match h hc t ht, mul_comm]
  have hv := vector_form h hτ (A.adjoint Ω) (B Ω) (B.adjoint Ω) (A Ω) hmatch
  simp only [ContinuousLinearMap.adjoint_inner_left] at hv
  exact hv

/-- **Fredenhagen 1985, abstract form, on the open interval.** -/
theorem fredenhagen_open {E : BorelPVM H} {m : ℝ} {Ω : H} (h : GappedVacuum E m Ω)
    {τ : ℝ} (hτ : 0 < τ) {A B : H →L[ℂ] H} (hc : CommutesOnCollar E τ A B) :
    ‖covariance Ω A B‖ ≤ Real.exp (-m * τ) *
      Real.sqrt (‖A.adjoint Ω‖ * ‖B Ω‖ * ‖A Ω‖ * ‖B.adjoint Ω‖) := by
  refine (fredenhagen_centered h hτ hc).trans ?_
  apply mul_le_mul_of_nonneg_left _ (Real.exp_pos _).le
  apply Real.sqrt_le_sqrt
  have h1 := h.norm_centered_le (A.adjoint Ω)
  have h2 := h.norm_centered_le (B Ω)
  have h3 := h.norm_centered_le (B.adjoint Ω)
  have h4 := h.norm_centered_le (A Ω)
  calc _ ≤ (‖A.adjoint Ω‖ * ‖B Ω‖) * (‖B.adjoint Ω‖ * ‖A Ω‖) :=
        mul_le_mul (mul_le_mul h1 h2 (norm_nonneg _) (norm_nonneg _))
          (mul_le_mul h3 h4 (norm_nonneg _) (norm_nonneg _))
          (mul_nonneg (norm_nonneg _) (norm_nonneg _))
          (mul_nonneg (norm_nonneg _) (norm_nonneg _))
    _ = _ := by ring

/-- **Fredenhagen's theorem as he states it**, hypotheses unbundled: spectrum in `{0} ∪ [m, ∞)`,
`m > 0`, `Ω` a unit vector with `E{0}` the projection onto its line, `A` and `B` bounded, and
`[e^{itH} A e^{-itH}, B] = 0` for `|t| ≤ τ`, `τ > 0`. -/
theorem fredenhagen_1985 (E : BorelPVM H) {m τ : ℝ} (hm : 0 < m) (hτ : 0 < τ)
    (hsupp : E.proj ({0} ∪ Ici m)ᶜ (measurableSet_offSpectrum m) = OrthogonalProjection.zero)
    (Ω : H) (hΩ : ‖Ω‖ = 1)
    (hzero : (E.proj {0} (measurableSet_singleton 0)).toClm = InnerProductSpace.rankOne ℂ Ω Ω)
    (A B : H →L[ℂ] H)
    (hcomm : ∀ t : ℝ, |t| ≤ τ →
      (E.expOp t).comp (A.comp (E.expOp (-t))) * B = B * (E.expOp t).comp (A.comp (E.expOp (-t)))) :
    ‖inner ℂ Ω (A (B Ω)) - inner ℂ Ω (A Ω) * inner ℂ Ω (B Ω)‖ ≤
      Real.exp (-m * τ) *
        (‖A.adjoint Ω‖ * ‖B Ω‖ * ‖A Ω‖ * ‖B.adjoint Ω‖) ^ (1 / 2 : ℝ) := by
  rw [← Real.sqrt_eq_rpow]
  exact fredenhagen_open ⟨hm, hsupp, hΩ, hzero⟩ hτ (fun t ht => hcomm t ht.le)

/-- The same for a self-adjoint operator `T`, with `E` the Borel spectral measure of `T`. The
generator is then `T` by `RepresentsBW`, and `spectral_theoremB` makes `E` unique. -/
theorem fredenhagen_1985_selfAdjoint (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (S : SpectralMeasureB T hsa) {m τ : ℝ} (hm : 0 < m) (hτ : 0 < τ)
    (hsupp : S.pvm.proj ({0} ∪ Ici m)ᶜ (measurableSet_offSpectrum m) = OrthogonalProjection.zero)
    (Ω : H) (hΩ : ‖Ω‖ = 1)
    (hzero : (S.pvm.proj {0} (measurableSet_singleton 0)).toClm =
      InnerProductSpace.rankOne ℂ Ω Ω)
    (A B : H →L[ℂ] H)
    (hcomm : ∀ t : ℝ, |t| ≤ τ →
      (S.pvm.expOp t).comp (A.comp (S.pvm.expOp (-t))) * B =
        B * (S.pvm.expOp t).comp (A.comp (S.pvm.expOp (-t)))) :
    ‖inner ℂ Ω (A (B Ω)) - inner ℂ Ω (A Ω) * inner ℂ Ω (B Ω)‖ ≤
      Real.exp (-m * τ) *
        (‖A.adjoint Ω‖ * ‖B Ω‖ * ‖A Ω‖ * ‖B.adjoint Ω‖) ^ (1 / 2 : ℝ) :=
  fredenhagen_1985 S.pvm hm hτ hsupp Ω hΩ hzero A B hcomm

/-- The leg product under the square root is at most the product of operator norms. -/
theorem sqrt_legs_le_norms {Ω : H} (hΩ : ‖Ω‖ = 1) (A B : H →L[ℂ] H) :
    Real.sqrt (‖A.adjoint Ω‖ * ‖B Ω‖ * ‖A Ω‖ * ‖B.adjoint Ω‖) ≤ ‖A‖ * ‖B‖ := by
  have hA : ‖A Ω‖ ≤ ‖A‖ := by
    simpa [hΩ] using A.le_opNorm Ω
  have hB : ‖B Ω‖ ≤ ‖B‖ := by
    simpa [hΩ] using B.le_opNorm Ω
  have hA' : ‖A.adjoint Ω‖ ≤ ‖A‖ := by
    simpa [hΩ] using A.adjoint.le_opNorm Ω
  have hB' : ‖B.adjoint Ω‖ ≤ ‖B‖ := by
    simpa [hΩ] using B.adjoint.le_opNorm Ω
  apply Real.sqrt_le_iff.mpr
  refine ⟨mul_nonneg (norm_nonneg _) (norm_nonneg _), ?_⟩
  calc _ = (‖A.adjoint Ω‖ * ‖A Ω‖) * (‖B Ω‖ * ‖B.adjoint Ω‖) := by ring
    _ ≤ (‖A‖ * ‖A‖) * (‖B‖ * ‖B‖) :=
        mul_le_mul (mul_le_mul hA' hA (norm_nonneg _) (norm_nonneg _))
          (mul_le_mul hB hB' (norm_nonneg _) (norm_nonneg _))
          (mul_nonneg (norm_nonneg _) (norm_nonneg _))
          (mul_nonneg (norm_nonneg _) (norm_nonneg _))
    _ = _ := by ring

/-- Operator-norm corollary, the form the collar predicate of the review uses. -/
theorem fredenhagen_norms {E : BorelPVM H} {m : ℝ} {Ω : H} (h : GappedVacuum E m Ω)
    {τ : ℝ} (hτ : 0 < τ) {A B : H →L[ℂ] H} (hc : CommutesOnCollar E τ A B) :
    ‖covariance Ω A B‖ ≤ ‖A‖ * ‖B‖ * Real.exp (-m * τ) := by
  refine (fredenhagen_open h hτ hc).trans ?_
  rw [mul_comm]
  exact mul_le_mul_of_nonneg_right (sqrt_legs_le_norms h.unit A B) (Real.exp_pos _).le

/-- The geometric mean of the two leg products beats their maximum, which is the older repo form. -/
theorem sqrt_mul_le_max {x y : ℝ} (hx : 0 ≤ x) (hy : 0 ≤ y) :
    Real.sqrt (x * y) ≤ max x y := by
  apply Real.sqrt_le_iff.mpr
  refine ⟨le_max_of_le_left hx, ?_⟩
  rw [sq]
  exact mul_le_mul (le_max_left _ _) (le_max_right _ _) hy (le_max_of_le_left hx)

/-- Commutation for every time forces zero covariance (let `τ → ∞`). -/
theorem covariance_eq_zero_of_forall_commute {E : BorelPVM H} {m : ℝ} {Ω : H}
    (h : GappedVacuum E m Ω) {A B : H →L[ℂ] H}
    (hc : ∀ t : ℝ, Commute ((E.expOp t).comp (A.comp (E.expOp (-t)))) B) :
    covariance Ω A B = 0 := by
  set K := Real.sqrt (‖A.adjoint Ω‖ * ‖B Ω‖ * ‖A Ω‖ * ‖B.adjoint Ω‖) with hK
  have hb : ∀ τ : ℝ, 0 < τ → ‖covariance Ω A B‖ ≤ Real.exp (-m * τ) * K :=
    fun τ hτ => fredenhagen_open h hτ (fun t _ => hc t)
  have hlim : Tendsto (fun τ : ℝ => Real.exp (-m * τ) * K) atTop (𝓝 (0 * K)) := by
    apply Tendsto.mul_const
    apply Real.tendsto_exp_atBot.comp
    apply Tendsto.const_mul_atTop_of_neg (neg_lt_zero.mpr h.mass_pos) tendsto_id
  rw [zero_mul] at hlim
  have hle : ‖covariance Ω A B‖ ≤ 0 := by
    apply ge_of_tendsto hlim
    filter_upwards [eventually_gt_atTop 0] with τ hτ using hb τ hτ
  exact norm_le_zero_iff.mp hle

#print axioms vector_form
#print axioms fredenhagen_centered
#print axioms fredenhagen_open
#print axioms fredenhagen_1985
#print axioms fredenhagen_1985_selfAdjoint
#print axioms covariance_eq_zero_of_forall_commute
#print axioms fredenhagen_norms
#print axioms sqrt_mul_le_max

end PhysProof.Fredenhagen
