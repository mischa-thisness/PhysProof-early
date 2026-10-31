import PhysProof.Physics.QFT.FreeField.FreeScalarSpatialClustering
import Mathlib.Analysis.Calculus.ParametricIntegral
import Mathlib.Analysis.Complex.CauchyIntegral

/-!
# Complex-time correlations of the actual free scalar field

The same energy PVM that generates the public Poincare representation supplies
a holomorphic continuation of its vacuum-subtracted coefficients to the upper
half-plane. The actual spectral gap is 2πm. Continuity includes the real boundary;
the positive imaginary axis is the already constructed Euclidean evolution.

These are one-complex-time correlation theorems. Uniform exponential spatial
clustering, locality gluing, and generic OS reconstruction remain separate.
-/

noncomputable section
open MeasureTheory Filter Set
open scoped Topology

namespace PhysProof.FreeScalarComplexTimeCorrelation
open BoseFockSpace BorelPVM FreeScalarEuclideanDecay FockAntiunitary

set_option allowUnsafeReducibility true in
attribute [local reducible] BoseFockSpace ScalarFockSpace

/-- The positive-energy band times the actual positive-phase exponential. -/
def symbol (Δ : ℝ) (z : ℂ) (x : ℝ) : ℂ :=
  (Ici Δ).indicator (fun _ => (1 : ℂ)) x * Complex.exp (Complex.I * z * (x : ℂ))

/-- The complex derivative of the same spectral symbol. -/
def derivativeSymbol (Δ : ℝ) (z : ℂ) (x : ℝ) : ℂ :=
  (Complex.I * (x : ℂ)) * symbol Δ z x

theorem symbol_measurable (Δ : ℝ) (z : ℂ) : Measurable (symbol Δ z) := by
  unfold symbol
  exact (measurable_const.indicator measurableSet_Ici).mul
    (by fun_prop)

theorem derivativeSymbol_measurable (Δ : ℝ) (z : ℂ) :
    Measurable (derivativeSymbol Δ z) := by
  exact (measurable_const.mul Complex.measurable_ofReal).mul (symbol_measurable Δ z)

theorem norm_exponential (z : ℂ) (x : ℝ) :
    ‖Complex.exp (Complex.I * z * (x : ℂ))‖ = Real.exp (-z.im * x) := by
  simp [Complex.norm_exp, Complex.mul_re, Complex.mul_im]

/-- The sharp gap bound is proved at the symbol level. -/
theorem symbol_bound (Δ : ℝ) {z : ℂ} (hz : 0 ≤ z.im) (x : ℝ) :
    ‖symbol Δ z x‖ ≤ Real.exp (-Δ * z.im) := by
  by_cases hx : x ∈ Ici Δ
  · rw [symbol, indicator_of_mem hx, one_mul, norm_exponential]
    apply Real.exp_le_exp.mpr
    have hx' : Δ ≤ x := hx
    nlinarith
  · rw [symbol, indicator_of_notMem hx, zero_mul, norm_zero]
    exact (Real.exp_pos _).le

theorem symbol_le_one {Δ : ℝ} (hΔ : 0 ≤ Δ) {z : ℂ} (hz : 0 ≤ z.im) (x : ℝ) :
    ‖symbol Δ z x‖ ≤ 1 :=
  (symbol_bound Δ hz x).trans (Real.exp_le_one_iff.mpr (by nlinarith))

/-- Every fixed energy gives an entire scalar symbol, including off-band zeros. -/
theorem symbol_hasDerivAt (Δ : ℝ) (x : ℝ) (z : ℂ) :
    HasDerivAt (fun w => symbol Δ w x) (derivativeSymbol Δ z x) z := by
  have h := ((((hasDerivAt_id z).const_mul Complex.I).mul_const (x : ℂ)).cexp).const_mul
    ((Ici Δ).indicator (fun _ => (1 : ℂ)) x)
  refine h.congr_deriv ?_
  dsimp only [symbol, derivativeSymbol, id_eq]
  ring

/-- The derivative is uniformly bounded on every strictly positive-height half-plane.
This bound supplies dominated differentiation; no energy moment of the states is assumed. -/
theorem derivativeSymbol_bound {Δ a : ℝ} (hΔ : 0 ≤ Δ) (ha : 0 < a)
    {z : ℂ} (hz : a ≤ z.im) (x : ℝ) :
    ‖derivativeSymbol Δ z x‖ ≤ 1 / a := by
  by_cases hx : x ∈ Ici Δ
  · have hx0 : 0 ≤ x := hΔ.trans hx
    rw [derivativeSymbol, symbol, indicator_of_mem hx, one_mul,
      norm_mul, norm_mul, Complex.norm_I, one_mul, Complex.norm_real,
      Real.norm_eq_abs, abs_of_nonneg hx0, norm_exponential]
    have hm : x * Real.exp (-z.im * x) ≤ x * Real.exp (-a * x) :=
      mul_le_mul_of_nonneg_left (Real.exp_le_exp.mpr (by nlinarith)) hx0
    have he : (a * x) * Real.exp (-(a * x)) ≤ 1 :=
      (Real.mul_exp_neg_le_exp_neg_one _).trans
        (Real.exp_le_one_iff.mpr (by norm_num))
    apply hm.trans
    apply (le_div_iff₀ ha).mpr
    rw [neg_mul]
    nlinarith
  · simp only [derivativeSymbol, symbol, indicator_of_notMem hx, zero_mul,
      mul_zero, norm_zero]
    positivity

/-- Closed-half-plane continuity for any finite positive scalar spectral measure. -/
theorem continuousOn_integral_symbol {Δ : ℝ} (hΔ : 0 ≤ Δ)
    (μ : Measure ℝ) [IsFiniteMeasure μ] :
    ContinuousOn (fun z : ℂ => ∫ x, symbol Δ z x ∂μ) {z | 0 ≤ z.im} := by
  intro z hz
  apply tendsto_integral_filter_of_dominated_convergence (fun _ => (1 : ℝ))
  · exact Eventually.of_forall (fun w => (symbol_measurable Δ w).aestronglyMeasurable)
  · filter_upwards [self_mem_nhdsWithin] with w hw
    exact ae_of_all _ (symbol_le_one hΔ hw)
  · exact integrable_const 1
  · exact ae_of_all _ (fun x => (symbol_hasDerivAt Δ x z).continuousAt.continuousWithinAt)

/-- The derivative under the integral is earned using a positive-height neighborhood. -/
theorem hasDerivAt_integral_symbol {Δ : ℝ} (hΔ : 0 ≤ Δ)
    (μ : Measure ℝ) [IsFiniteMeasure μ] {z : ℂ} (hz : 0 < z.im) :
    HasDerivAt (fun w : ℂ => ∫ x, symbol Δ w x ∂μ)
      (∫ x, derivativeSymbol Δ z x ∂μ) z := by
  let a := z.im / 2
  have ha : 0 < a := by dsimp [a]; positivity
  have hs : {w : ℂ | a < w.im} ∈ 𝓝 z :=
    (isOpen_lt continuous_const Complex.continuous_im).mem_nhds (by dsimp [a]; linarith)
  have hi : Integrable (symbol Δ z) μ :=
    (integrable_const (1 : ℝ)).mono' (symbol_measurable Δ z).aestronglyMeasurable
      (ae_of_all _ (symbol_le_one hΔ hz.le))
  exact (hasDerivAt_integral_of_dominated_loc_of_deriv_le hs
    (Eventually.of_forall (fun w => (symbol_measurable Δ w).aestronglyMeasurable)) hi
    (derivativeSymbol_measurable Δ z).aestronglyMeasurable
    (ae_of_all _ (fun x w hw => derivativeSymbol_bound hΔ ha hw.le x))
    (integrable_const (1 / a))
    (ae_of_all _ (fun x w _ => symbol_hasDerivAt Δ x w))).2

/-- A bounded spectral symbol may be cut to a band fixing the right state. -/
theorem cutoff_integral_of_fixed {H : Type*} [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [CompleteSpace H] (E : BorelPVM H)
    (g : ℝ → ℂ) (hg : Measurable g) (hb : ∀ x, ‖g x‖ ≤ 1)
    {S : Set ℝ} (hS : MeasurableSet S)
    (hms : Measurable (fun x => S.indicator (fun _ => (1 : ℂ)) x * g x))
    (hbs : ∀ x, ‖S.indicator (fun _ => (1 : ℂ)) x * g x‖ ≤ 1)
    (u v : H) (hv : (E.proj S hS).toClm v = v) :
    offDiagIntegralB E (fun x => S.indicator (fun _ => (1 : ℂ)) x * g x) u v =
      inner ℂ u (offDiagOpB E g hg hb v) := by
  rw [← offDiagOpB_inner E _ hms hbs]
  have he := offDiagOpB_proj_right_of E g hg hb hS hms hbs
  have he' := congrArg (fun T : H →L[ℂ] H => T v) he
  change offDiagOpB E g hg hb ((E.proj S hS).toClm v) =
    offDiagOpB E _ hms hbs v at he'
  rw [hv] at he'
  exact congrArg (inner ℂ u) he'.symm

variable (m : ℝ) (hm : 0 < m)

/-- Polarization against the actual energy PVM, with the actual vacuum removed in both slots. -/
def correlation (u v : BoseFockSpace (OneParticleSpace m hm)) (z : ℂ) : ℂ :=
  offDiagIntegralB ((FreeScalarTranslationSpectrum.momentumPVM m hm).marginalPVMB 0)
    (symbol (2 * Real.pi * m) z) (centered m hm u) (centered m hm v)

/-- The sharp mass-gap estimate on the whole closed upper half-plane. -/
theorem norm_correlation_le (u v : BoseFockSpace (OneParticleSpace m hm))
    {z : ℂ} (hz : 0 ≤ z.im) :
    ‖correlation m hm u v z‖ ≤ Real.exp (-(2 * Real.pi * m) * z.im) *
      ‖centered m hm u‖ * ‖centered m hm v‖ :=
  norm_offDiagIntegralB_le_sharp _ (symbol_measurable _ z) (symbol_bound _ hz) _ _

theorem continuousOn_correlation (u v : BoseFockSpace (OneParticleSpace m hm)) :
    ContinuousOn (correlation m hm u v) {z : ℂ | 0 ≤ z.im} := by
  have hΔ : 0 ≤ 2 * Real.pi * m := by positivity
  unfold correlation offDiagIntegralB
  exact (((continuousOn_integral_symbol hΔ _).sub (continuousOn_integral_symbol hΔ _)).add
    (((continuousOn_integral_symbol hΔ _).sub (continuousOn_integral_symbol hΔ _)).mul
      continuousOn_const)).div_const 4

/-- Complex differentiability is proved for every completed Fock-space pair. -/
theorem differentiableAt_correlation (u v : BoseFockSpace (OneParticleSpace m hm))
    {z : ℂ} (hz : 0 < z.im) : DifferentiableAt ℂ (correlation m hm u v) z := by
  have hΔ : 0 ≤ 2 * Real.pi * m := by positivity
  unfold correlation offDiagIntegralB
  exact ((((hasDerivAt_integral_symbol hΔ _ hz).sub
      (hasDerivAt_integral_symbol hΔ _ hz)).add
    (((hasDerivAt_integral_symbol hΔ _ hz).sub (hasDerivAt_integral_symbol hΔ _ hz)).mul_const
      Complex.I)).div_const 4).differentiableAt

/-- Holomorphy of the actual connected coefficient on the open upper half-plane. -/
theorem analyticOnNhd_correlation (u v : BoseFockSpace (OneParticleSpace m hm)) :
    AnalyticOnNhd ℂ (correlation m hm u v) {z : ℂ | 0 < z.im} :=
  (show DifferentiableOn ℂ (correlation m hm u v) {z : ℂ | 0 < z.im} from
    fun _ hz => (differentiableAt_correlation m hm u v hz).differentiableWithinAt).analyticOnNhd
      (isOpen_lt continuous_const Complex.continuous_im)


/-- The real boundary is exactly the centered coefficient of the energy PVM's group. -/
theorem correlation_real_centered (u v : BoseFockSpace (OneParticleSpace m hm)) (t : ℝ) :
    correlation m hm u v (t : ℂ) =
      inner ℂ (centered m hm u)
        (((FreeScalarTranslationSpectrum.momentumPVM m hm).marginalPVMB 0).expOp t
          (centered m hm v)) := by
  let E := (FreeScalarTranslationSpectrum.momentumPVM m hm).marginalPVMB 0
  have hΔ : 0 ≤ 2 * Real.pi * m := by positivity
  have hb : ∀ x, ‖symbol (2 * Real.pi * m) (t : ℂ) x‖ ≤ 1 :=
    symbol_le_one hΔ (by simp)
  exact cutoff_integral_of_fixed E (expFun t) (expFun_measurable t)
    (fun x => (expFun_norm t x).le) measurableSet_Ici
    (symbol_measurable (2 * Real.pi * m) (t : ℂ)) hb
    (centered m hm u) (centered m hm v) (above_threshold_centered m hm v)

/-- The real boundary subtracts the actual normalized vacuum coefficient from
the public Poincare time translation, with its established positive phase. -/
theorem correlation_real (u v : BoseFockSpace (OneParticleSpace m hm)) (t : ℝ) :
    correlation m hm u v (t : ℂ) =
      inner ℂ u (poincare m hm ((Pi.single 0 t : MinkowskiSpace), (1 : SL2C)) v) -
        inner ℂ u (vacuum (OneParticleSpace m hm)) *
          inner ℂ (vacuum (OneParticleSpace m hm)) v := by
  let E := (FreeScalarTranslationSpectrum.momentumPVM m hm).marginalPVMB 0
  let T : BoseFockSpace (OneParticleSpace m hm) →L[ℂ]
      BoseFockSpace (OneParticleSpace m hm) := E.expOp t
  let Ω := vacuum (OneParticleSpace m hm)
  have hfix : T Ω = Ω := (FreeScalarTranslationSpectrum.vacuum_control m hm).2.1 0 t
  have hΩ1 : inner ℂ Ω Ω = 1 := vacuum_inner_self
  have hv : inner ℂ Ω (centered m hm v) = 0 := by
    change inner ℂ Ω (v - inner ℂ Ω v • Ω) = 0
    simp only [inner_sub_right, inner_smul_right, hΩ1, mul_one, sub_self]
  have htv : inner ℂ Ω (T (centered m hm v)) = 0 := by
    rw [← hfix]
    exact (expOp_inner_preserving E t Ω (centered m hm v)).trans hv
  have hl : inner ℂ (centered m hm u) (T (centered m hm v)) =
      inner ℂ u (T (centered m hm v)) := by
    change inner ℂ (u - inner ℂ Ω u • Ω) _ = _
    rw [inner_sub_left, inner_smul_left, htv, mul_zero, sub_zero]
  have he : T (centered m hm v) =
      T v - inner ℂ Ω v • Ω := by
    change T (v - inner ℂ Ω v • Ω) = _
    rw [map_sub, map_smul, hfix]
  rw [correlation_real_centered]
  change inner ℂ (centered m hm u) (T (centered m hm v)) = _
  rw [hl, he, inner_sub_right, inner_smul_right]
  change inner ℂ u (E.expOp t v) - _ = _
  rw [FreeScalarTranslationSpectrum.coordinate_expOp_eq_poincare]
  ring

/-- The upper-half-plane limit has the exact public real-time boundary value. -/
theorem correlation_boundary_value (u v : BoseFockSpace (OneParticleSpace m hm)) (t : ℝ) :
    Tendsto (correlation m hm u v) (𝓝[{z : ℂ | 0 ≤ z.im}] (t : ℂ))
      (𝓝 (inner ℂ u (poincare m hm ((Pi.single 0 t : MinkowskiSpace), (1 : SL2C)) v) -
        inner ℂ u (vacuum (OneParticleSpace m hm)) *
          inner ℂ (vacuum (OneParticleSpace m hm)) v)) := by
  rw [← correlation_real]
  exact continuousOn_correlation m hm u v (t : ℂ) (by simp)

/-- On the positive energy band the imaginary-time symbol is the existing Laplace symbol. -/
theorem symbol_imaginary {Δ : ℝ} (hΔ : 0 ≤ Δ) (τ : ℝ) :
    symbol Δ ((τ : ℂ) * Complex.I) =
      fun x => (Ici Δ).indicator (fun _ => (1 : ℂ)) x *
        ProjectionValuedMeasure.laplaceKernelC τ x := by
  funext x
  by_cases hx : x ∈ Ici Δ
  · have hx0 : 0 ≤ x := hΔ.trans hx
    rw [symbol, indicator_of_mem hx, one_mul, one_mul,
      ProjectionValuedMeasure.laplaceKernelC_of_nonneg τ hx0]
    have he : Complex.I * ((τ : ℂ) * Complex.I) * (x : ℂ) = ((-τ * x : ℝ) : ℂ) := by
      push_cast
      linear_combination τ * x * Complex.I_sq
    rw [he, Complex.ofReal_exp]
  · simp [symbol, indicator_of_notMem hx]

/-- The positive imaginary axis equals the already constructed Euclidean connected correlation. -/
theorem correlation_imaginary (u v : BoseFockSpace (OneParticleSpace m hm))
    (τ : ℝ) (hτ : 0 ≤ τ) :
    correlation m hm u v ((τ : ℂ) * Complex.I) = connected m hm u v τ hτ := by
  let E := (FreeScalarTranslationSpectrum.momentumPVM m hm).marginalPVMB 0
  have hΔ : 0 ≤ 2 * Real.pi * m := by positivity
  let g := ProjectionValuedMeasure.laplaceKernelC τ
  have hmG : Measurable g := (ProjectionValuedMeasure.laplaceKernelC_continuous τ).measurable
  have hbG : ∀ x, ‖g x‖ ≤ 1 := norm_laplaceKernelC_le_one hτ
  have hmS : Measurable (fun x => (Ici (2 * Real.pi * m)).indicator
      (fun _ => (1 : ℂ)) x * g x) :=
    (measurable_const.indicator measurableSet_Ici).mul hmG
  have hbS : ∀ x, ‖(Ici (2 * Real.pi * m)).indicator
      (fun _ => (1 : ℂ)) x * g x‖ ≤ 1 := by
    intro x
    by_cases hx : x ∈ Ici (2 * Real.pi * m)
    · simpa only [indicator_of_mem hx, one_mul] using hbG x
    · simp only [indicator_of_notMem hx, zero_mul, norm_zero, zero_le_one]
  rw [connected_eq_centered]
  change offDiagIntegralB E _ _ _ = _
  rw [symbol_imaginary hΔ]
  exact cutoff_integral_of_fixed E g hmG hbG measurableSet_Ici hmS hbS
    (centered m hm u) (centered m hm v) (above_threshold_centered m hm v)

/-- At zero the continuation is the actual centered inner product. -/
theorem correlation_zero (u v : BoseFockSpace (OneParticleSpace m hm)) :
    correlation m hm u v 0 = inner ℂ (centered m hm u) (centered m hm v) := by
  have h := correlation_imaginary m hm u v 0 (le_refl 0)
  simpa only [Complex.ofReal_zero, zero_mul, connected_eq_centered, evolution_zero,
    ContinuousLinearMap.id_apply] using h

/-- The actual vacuum contributes no connected coefficient anywhere in the domain. -/
theorem vacuum_control (z : ℂ) (v : BoseFockSpace (OneParticleSpace m hm)) :
    correlation m hm (vacuum (OneParticleSpace m hm)) v z = 0 ∧
      correlation m hm v (vacuum (OneParticleSpace m hm)) z = 0 := by
  have hΩ : centered m hm (vacuum (OneParticleSpace m hm)) = 0 := by
    rw [centered_eq_above_threshold]
    exact (FreeScalarTranslationSpectrum.vacuum_control m hm).2.2
  simp only [correlation, hΩ]
  exact ⟨offDiagIntegralB_zero_left _ _ _, offDiagIntegralB_zero_right _ _ _⟩

open FreeScalarVacuumAlgebraNet

/-- The continuation for actual bounded observables uses the existing vacuum representation. -/
def observableCorrelation (A B : globalAlgebra m hm) (z : ℂ) : ℂ :=
  correlation m hm
    ((A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm).adjoint
      (vacuum (OneParticleSpace m hm)))
    ((B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)
      (vacuum (OneParticleSpace m hm))) z

theorem observableCorrelation_real (A B : globalAlgebra m hm) (t : ℝ) :
    observableCorrelation m hm A B (t : ℂ) =
      vacuumState m hm
        (A * action m hm ((Pi.single 0 t : MinkowskiSpace), (1 : SL2C)) B) -
        vacuumState m hm A * vacuumState m hm B := by
  rw [observableCorrelation, correlation_real]
  let Ω := vacuum (OneParticleSpace m hm)
  let A₁ : BoseFockSpace (OneParticleSpace m hm) →L[ℂ]
      BoseFockSpace (OneParticleSpace m hm) :=
    (A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)
  let B₁ : BoseFockSpace (OneParticleSpace m hm) →L[ℂ]
      BoseFockSpace (OneParticleSpace m hm) :=
    (B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)
  have he : vacuumState m hm
      (A * action m hm ((Pi.single 0 t : MinkowskiSpace), (1 : SL2C)) B) =
      inner ℂ (A₁.adjoint Ω)
        (poincare m hm ((Pi.single 0 t : MinkowskiSpace), (1 : SL2C)) (B₁ Ω)) := by
    change inner ℂ Ω (A₁ (poincare m hm ((Pi.single 0 t : MinkowskiSpace), (1 : SL2C))
      (B₁ (poincare m hm ((Pi.single 0 t : MinkowskiSpace), (1 : SL2C))⁻¹ Ω)))) = _
    have hΩ : poincare m hm ((Pi.single 0 t : MinkowskiSpace), (1 : SL2C))⁻¹ Ω = Ω :=
      secondQuantization_vacuum _ _
    rw [hΩ, ContinuousLinearMap.adjoint_inner_left]
  change inner ℂ (A₁.adjoint Ω)
    (poincare m hm ((Pi.single 0 t : MinkowskiSpace), (1 : SL2C)) (B₁ Ω)) -
    inner ℂ (A₁.adjoint Ω) Ω * inner ℂ Ω (B₁ Ω) = _
  rw [he]
  simp only [ContinuousLinearMap.adjoint_inner_left]
  rfl

theorem analyticOnNhd_observableCorrelation (A B : globalAlgebra m hm) :
    AnalyticOnNhd ℂ (observableCorrelation m hm A B) {z : ℂ | 0 < z.im} :=
  analyticOnNhd_correlation m hm _ _

theorem continuousOn_observableCorrelation (A B : globalAlgebra m hm) :
    ContinuousOn (observableCorrelation m hm A B) {z : ℂ | 0 ≤ z.im} :=
  continuousOn_correlation m hm _ _

/-- Actual bounded-observable vacuum coefficients occur as the continuous boundary. -/
theorem observableCorrelation_boundary_value (A B : globalAlgebra m hm) (t : ℝ) :
    Tendsto (observableCorrelation m hm A B) (𝓝[{z : ℂ | 0 ≤ z.im}] (t : ℂ))
      (𝓝 (vacuumState m hm
        (A * action m hm ((Pi.single 0 t : MinkowskiSpace), (1 : SL2C)) B) -
          vacuumState m hm A * vacuumState m hm B)) := by
  rw [← observableCorrelation_real]
  exact continuousOn_observableCorrelation m hm A B (t : ℂ) (by simp)

/-- A nonscalar bounded observable has a strictly positive continued coefficient at zero. -/
theorem positive_observable_control :
    ∃ B : globalAlgebra m hm, vacuumState m hm B = 0 ∧
      0 < (observableCorrelation m hm (star B) B 0).re ∧
      ∀ c : ℂ, (B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) ≠
        c • ContinuousLinearMap.id ℂ (ScalarFockSpace m hm) := by
  obtain ⟨B, hB, hp, hn, _⟩ := FreeScalarSpatialClustering.positive_clustering_control m hm
  refine ⟨B, hB, ?_, hn⟩
  have he := observableCorrelation_real m hm (star B) B 0
  simp only [Complex.ofReal_zero, hB, mul_zero, sub_zero] at he
  rw [he]
  simpa only [FreeScalarSpatialClustering.spatialVector_zero, Pi.single_zero] using hp

/-- A genuine one-particle excitation has nonzero boundary value and strictly
smaller coefficient norm at every positive imaginary time. -/
theorem oneParticle_control :
    ∃ f : SchwartzSpace4, massShellRestriction m hm f ≠ 0 ∧
      let Ψ := oneParticleEmbedding (OneParticleSpace m hm) (massShellRestriction m hm f)
      Ψ ≠ 0 ∧ Ψ ∈ finiteParticle (OneParticleSpace m hm) ∧ centered m hm Ψ = Ψ ∧
      correlation m hm Ψ Ψ 0 ≠ 0 ∧
      ∀ τ : ℝ, 0 < τ →
        ‖correlation m hm Ψ Ψ ((τ : ℂ) * Complex.I)‖ < ‖correlation m hm Ψ Ψ 0‖ := by
  obtain ⟨f, hf, hΨ, hfin, hc, hzero, _⟩ := FreeScalarEuclideanDecay.oneParticle_control m hm
  let Ψ := oneParticleEmbedding (OneParticleSpace m hm) (massShellRestriction m hm f)
  refine ⟨f, hf, hΨ, hfin, hc, ?_, ?_⟩
  · have h := correlation_imaginary m hm Ψ Ψ 0 (le_refl 0)
    simp only [Complex.ofReal_zero, zero_mul] at h
    exact h.symm ▸ hzero
  · intro τ hτ
    have hb := norm_correlation_le m hm Ψ Ψ
      (z := (τ : ℂ) * Complex.I) (by simpa using hτ.le)
    simp only [Complex.mul_im, Complex.ofReal_re, Complex.I_im, mul_one,
      Complex.ofReal_im, Complex.I_re, mul_zero, add_zero] at hb
    change ‖correlation m hm Ψ Ψ ((τ : ℂ) * Complex.I)‖ ≤
      Real.exp (-(2 * Real.pi * m) * τ) * ‖centered m hm Ψ‖ * ‖centered m hm Ψ‖ at hb
    have hc' : centered m hm Ψ = Ψ := hc
    rw [hc'] at hb
    have he : Real.exp (-(2 * Real.pi * m) * τ) < 1 := by
      apply Real.exp_lt_one_iff.mpr
      have hp : 0 < 2 * Real.pi * m * τ := by positivity
      nlinarith
    rw [correlation_zero, hc, inner_self_eq_norm_sq_to_K, norm_pow, RCLike.norm_ofReal,
      abs_of_nonneg (norm_nonneg _)]
    apply hb.trans_lt
    change Real.exp (-(2 * Real.pi * m) * τ) * ‖Ψ‖ * ‖Ψ‖ < ‖Ψ‖ ^ 2
    have hnorm : 0 < ‖Ψ‖ := norm_pos_iff.mpr hΨ
    have hlt := mul_lt_mul_of_pos_right (mul_lt_mul_of_pos_right he hnorm) hnorm
    simpa only [one_mul, pow_two] using hlt

example (u v : BoseFockSpace (OneParticleSpace 1 one_pos)) :
    AnalyticOnNhd ℂ (correlation 1 one_pos u v) {z : ℂ | 0 < z.im} :=
  analyticOnNhd_correlation 1 one_pos u v

example (A B : globalAlgebra 1 one_pos) (t : ℝ) :
    observableCorrelation 1 one_pos A B (t : ℂ) =
      vacuumState 1 one_pos
        (A * action 1 one_pos ((Pi.single 0 t : MinkowskiSpace), (1 : SL2C)) B) -
        vacuumState 1 one_pos A * vacuumState 1 one_pos B :=
  observableCorrelation_real 1 one_pos A B t

#check symbol_hasDerivAt
#check hasDerivAt_integral_symbol
#check analyticOnNhd_correlation
#check observableCorrelation_boundary_value

assert_pure_kernel symbol
assert_pure_kernel derivativeSymbol
assert_pure_kernel symbol_measurable
assert_pure_kernel derivativeSymbol_measurable
assert_pure_kernel norm_exponential
assert_pure_kernel symbol_bound
assert_pure_kernel symbol_le_one
assert_pure_kernel symbol_hasDerivAt
assert_pure_kernel derivativeSymbol_bound
assert_pure_kernel continuousOn_integral_symbol
assert_pure_kernel hasDerivAt_integral_symbol
assert_pure_kernel cutoff_integral_of_fixed
assert_pure_kernel correlation
assert_pure_kernel norm_correlation_le
assert_pure_kernel continuousOn_correlation
assert_pure_kernel differentiableAt_correlation
assert_pure_kernel analyticOnNhd_correlation
assert_pure_kernel correlation_real_centered
assert_pure_kernel correlation_real
assert_pure_kernel correlation_boundary_value
assert_pure_kernel symbol_imaginary
assert_pure_kernel correlation_imaginary
assert_pure_kernel correlation_zero
assert_pure_kernel vacuum_control
assert_pure_kernel observableCorrelation
assert_pure_kernel observableCorrelation_real
assert_pure_kernel analyticOnNhd_observableCorrelation
assert_pure_kernel continuousOn_observableCorrelation
assert_pure_kernel observableCorrelation_boundary_value
assert_pure_kernel positive_observable_control
assert_pure_kernel oneParticle_control

#print axioms analyticOnNhd_correlation
#print axioms norm_correlation_le
#print axioms correlation_boundary_value
#print axioms correlation_imaginary
#print axioms observableCorrelation_boundary_value
#print axioms positive_observable_control
#print axioms oneParticle_control

end PhysProof.FreeScalarComplexTimeCorrelation
