import PhysProof.Physics.QFT.FreeField.PauliJordanInitialData
import Mathlib.Analysis.SpecialFunctions.ImproperIntegrals
import Mathlib.MeasureTheory.Constructions.Pi

/-!
# Time slicing of the actual Pauli–Jordan distribution

Real spacetime Schwartz tests admit spatial Schwartz slices. A weighted bound
on their seminorms controls the spatial inverse Fourier transforms in the
actual mass-shell L¹ space. This supplies the joint integrability needed to
identify the four-dimensional distribution with the time integral of the
spatial kernel. Every Fourier factor has the existing positive `2π` sign.

This is a time-slicing bridge, not a finite-propagation or locality theorem.
The causal-support and Schwartz boundary/tail arguments remain separate.
Charter layers 2 and 9; no field, support, or differential-equation premise is used.
-/

noncomputable section

open MeasureTheory FourierTransform
open scoped Topology ContDiff

namespace PhysProof.PauliJordan

/-- Real Schwartz tests in separated time and spatial coordinates. -/
abbrev SplitSchwartz := SchwartzMap (ℝ × Momentum) ℝ

/-- Express an actual spacetime test in its time and spatial coordinates. -/
def splitTest : SchwartzSpace4 →L[ℝ] SplitSchwartz :=
  SchwartzMap.compCLMOfContinuousLinearEquiv ℝ massShellCoordinates.symm

@[simp] theorem splitTest_apply (f : SchwartzSpace4) (t : ℝ) (x : Momentum) :
    splitTest f (t, x) = f (massShellCoordinates.symm (t, x)) := rfl

private def spatialInclusion : Momentum →ₗᵢ[ℝ] ℝ × Momentum where
  toLinearMap := (ContinuousLinearMap.inr ℝ ℝ Momentum).toLinearMap
  norm_map' x := by simp

private theorem sliceEmbedding_temperate (t : ℝ) :
    Function.HasTemperateGrowth (fun x : Momentum => (t, x)) := by
  have h := spatialInclusion.toContinuousLinearMap.hasTemperateGrowth.add
    (Function.HasTemperateGrowth.const (t, (0 : Momentum)))
  convert h using 1
  funext x
  simp [spatialInclusion]

/-- Spatial evaluation of a product Schwartz test at a fixed time. -/
def sliceProduct (t : ℝ) : SplitSchwartz →L[ℝ] SpatialSchwartz :=
  SchwartzMap.compCLM ℝ (sliceEmbedding_temperate t) ⟨1, 1, fun x => by
    simp only [one_mul, pow_one, Prod.norm_def]
    exact (le_max_right ‖t‖ ‖x‖).trans (by linarith)⟩

@[simp] theorem sliceProduct_apply (t : ℝ) (F : SplitSchwartz) (x : Momentum) :
    sliceProduct t F x = F (t, x) := rfl

/-- The actual spatial slice of a real spacetime test. -/
def spatialSlice (f : SchwartzSpace4) (t : ℝ) : SpatialSchwartz :=
  sliceProduct t (splitTest f)

@[simp] theorem spatialSlice_apply (f : SchwartzSpace4) (t : ℝ) (x : Momentum) :
    spatialSlice f t x = f (massShellCoordinates.symm (t, x)) := rfl

/-- Restricting derivatives along the norm-one spatial inclusion cannot increase their norm. -/
theorem norm_iteratedFDeriv_sliceProduct_le (F : SplitSchwartz)
    (t : ℝ) (n : ℕ) (x : Momentum) :
    ‖iteratedFDeriv ℝ n (sliceProduct t F) x‖ ≤ ‖iteratedFDeriv ℝ n F (t, x)‖ := by
  have hs : ContDiff ℝ n (fun z : ℝ × Momentum => F ((t, 0) + z)) :=
    (F.smooth n).comp (contDiff_const.add contDiff_id)
  have hfun : (⇑(sliceProduct t F) : Momentum → ℝ) =
      (fun z : ℝ × Momentum => F ((t, 0) + z)) ∘
        spatialInclusion.toContinuousLinearMap := by
    funext y
    simp [spatialInclusion]
  rw [hfun, spatialInclusion.toContinuousLinearMap.iteratedFDeriv_comp_right hs x le_rfl,
    iteratedFDeriv_comp_add_left]
  have hpoint : (t, (0 : Momentum)) + spatialInclusion.toContinuousLinearMap x =
      (t, x) := by
    change (t, (0 : Momentum)) + (0, x) = (t, x)
    simp
  rw [hpoint]
  exact (iteratedFDeriv ℝ n F (t, x)).norm_compContinuous_linearIsometry_le
    (fun _ => spatialInclusion)

/-- Time decay survives restriction to spatial slices, uniformly in every Schwartz seminorm. -/
theorem weighted_sliceProduct_seminorm_le (F : SplitSchwartz) (t : ℝ) (k n : ℕ) :
    (1 + t ^ 2) * SchwartzMap.seminorm ℝ k n (sliceProduct t F) ≤
      SchwartzMap.seminorm ℝ k n F + SchwartzMap.seminorm ℝ (k + 2) n F := by
  have ht : 0 < 1 + t ^ 2 := by positivity
  rw [mul_comm, ← le_div_iff₀ ht]
  apply SchwartzMap.seminorm_le_bound ℝ k n _ (by positivity)
  intro x
  rw [le_div_iff₀ ht, mul_comm]
  have hx : ‖x‖ ≤ ‖(t, x)‖ := le_max_right _ _
  have ht2 : t ^ 2 ≤ ‖(t, x)‖ ^ 2 := by
    have h := pow_le_pow_left₀ (norm_nonneg t) (show ‖t‖ ≤ ‖(t, x)‖ from le_max_left ‖t‖ ‖x‖) 2
    rwa [Real.norm_eq_abs, sq_abs] at h
  have hD := norm_iteratedFDeriv_sliceProduct_le F t n x
  have hk : ‖x‖ ^ k * ‖iteratedFDeriv ℝ n (sliceProduct t F) x‖ ≤
      SchwartzMap.seminorm ℝ k n F := by
    calc
      _ ≤ ‖(t, x)‖ ^ k * ‖iteratedFDeriv ℝ n F (t, x)‖ := by gcongr
      _ ≤ _ := SchwartzMap.le_seminorm ℝ k n F (t, x)
  have hk2 : t ^ 2 * (‖x‖ ^ k * ‖iteratedFDeriv ℝ n (sliceProduct t F) x‖) ≤
      SchwartzMap.seminorm ℝ (k + 2) n F := by
    calc
      _ ≤ ‖(t, x)‖ ^ 2 * (‖(t, x)‖ ^ k * ‖iteratedFDeriv ℝ n F (t, x)‖) := by
        gcongr
      _ = ‖(t, x)‖ ^ (k + 2) * ‖iteratedFDeriv ℝ n F (t, x)‖ := by
        rw [pow_add]
        ring
      _ ≤ _ := SchwartzMap.le_seminorm ℝ (k + 2) n F (t, x)
  nlinarith

private def spatialFourierL1 (m : ℝ) (hm : 0 < m) :
    SpatialSchwartz →L[ℝ] Lp ℂ 1 (massShellMeasure m hm) :=
  (SchwartzMap.toLpCLM ℝ ℂ 1 (massShellMeasure m hm)).comp spatialInverseFourier

/-- The partial spatial Fourier transform is uniformly mass-shell integrable,
with an integrable `1 / (1 + t²)` time majorant derived from Schwartz decay. -/
theorem exists_spatialInverseFourier_slice_bound (m : ℝ) (hm : 0 < m) (F : SplitSchwartz) :
    ∃ C : ℝ, 0 ≤ C ∧ ∀ t : ℝ,
      (∫ p, ‖spatialInverseFourier (sliceProduct t F) p‖ ∂massShellMeasure m hm) ≤
        C / (1 + t ^ 2) := by
  let T := spatialFourierL1 m hm
  let q : Seminorm ℝ SpatialSchwartz :=
    (normSeminorm ℝ (Lp ℂ 1 (massShellMeasure m hm))).comp T.toLinearMap
  have hq : Continuous q := continuous_norm.comp T.continuous
  obtain ⟨s, C, -, hC⟩ :=
    Seminorm.bound_of_continuous (schwartz_withSeminorms ℝ Momentum ℝ) q hq
  let B : ℝ := ∑ i ∈ s,
    (SchwartzMap.seminorm ℝ i.1 i.2 F + SchwartzMap.seminorm ℝ (i.1 + 2) i.2 F)
  have hB : 0 ≤ B := Finset.sum_nonneg fun i _ => add_nonneg (apply_nonneg _ _) (apply_nonneg _ _)
  refine ⟨C * B, by positivity, fun t => ?_⟩
  have ht : 0 < 1 + t ^ 2 := by positivity
  have hsemi : s.sup (schwartzSeminormFamily ℝ Momentum ℝ) (sliceProduct t F) ≤
      B / (1 + t ^ 2) := by
    apply Seminorm.finset_sup_apply_le (div_nonneg hB ht.le)
    intro i hi
    rw [le_div_iff₀ ht, mul_comm]
    exact (weighted_sliceProduct_seminorm_le F t i.1 i.2).trans
      (show SchwartzMap.seminorm ℝ i.1 i.2 F +
          SchwartzMap.seminorm ℝ (i.1 + 2) i.2 F ≤ B from
        Finset.single_le_sum (f := fun j : ℕ × ℕ =>
          SchwartzMap.seminorm ℝ j.1 j.2 F +
            SchwartzMap.seminorm ℝ (j.1 + 2) j.2 F)
          (fun j _ => add_nonneg (apply_nonneg _ _) (apply_nonneg _ _)) hi)
  have hbound := hC (sliceProduct t F)
  change ‖T (sliceProduct t F)‖ ≤ C *
    s.sup (schwartzSeminormFamily ℝ Momentum ℝ) (sliceProduct t F) at hbound
  calc
    _ = ‖T (sliceProduct t F)‖ := by
      change _ = ‖(spatialInverseFourier (sliceProduct t F)).toLp 1 (massShellMeasure m hm)‖
      rw [SchwartzMap.norm_toLp_one]
    _ ≤ C * (B / (1 + t ^ 2)) := hbound.trans (mul_le_mul_of_nonneg_left hsemi C.coe_nonneg)
    _ = _ := by ring

/-- The partial inverse Fourier transform in the spatial variables only. -/
def partialInverseFourier (F : SplitSchwartz) (z : ℝ × Momentum) : ℂ :=
  spatialInverseFourier (sliceProduct z.1 F) z.2

theorem partialInverseFourier_eq_integral (F : SplitSchwartz) (t : ℝ) (p : Momentum) :
    partialInverseFourier F (t, p) =
      ∫ x : Momentum, Complex.exp ((2 * Real.pi * inner ℝ x p : ℝ) * Complex.I) *
        (F (t, x) : ℂ) := by
  change fourierInv (SchwartzMap.postcompCLM Complex.ofRealCLM (sliceProduct t F)) p = _
  rw [SchwartzMap.fourierInv_coe, Real.fourierInv_eq']
  rfl

/-- Measurability follows from the actual spatial Fourier integral, without assuming
continuity of a Schwartz-space-valued slicing map. -/
theorem partialInverseFourier_stronglyMeasurable (F : SplitSchwartz) :
    StronglyMeasurable (partialInverseFourier F) := by
  have h : StronglyMeasurable (fun z : (ℝ × Momentum) × Momentum =>
      Complex.exp ((2 * Real.pi * inner ℝ z.2 z.1.2 : ℝ) * Complex.I) *
        (F (z.1.1, z.2) : ℂ)) := by
    apply Continuous.stronglyMeasurable
    fun_prop
  have hi := h.integral_prod_right' (ν := (volume : Measure Momentum))
  convert hi using 1
  funext z
  exact partialInverseFourier_eq_integral F z.1 z.2

/-- The integrand whose time integral reconstructs the actual mass-shell restriction. -/
def oscillatorySlice (m : ℝ) (hm : 0 < m) (F : SplitSchwartz)
    (z : ℝ × Momentum) : ℂ :=
  timePhase m hm z.1 z.2 * partialInverseFourier F z

theorem oscillatorySlice_stronglyMeasurable (m : ℝ) (hm : 0 < m) (F : SplitSchwartz) :
    StronglyMeasurable (oscillatorySlice m hm F) := by
  have hω := (onShellEnergy_contDiff m hm).continuous
  have hp : Continuous (fun z : ℝ × Momentum => timePhase m hm z.1 z.2) := by
    unfold timePhase
    fun_prop
  exact hp.stronglyMeasurable.mul (partialInverseFourier_stronglyMeasurable F)

/-- Joint time/mass-shell integrability is proved before exchanging the two integrals. -/
theorem oscillatorySlice_integrable (m : ℝ) (hm : 0 < m) (F : SplitSchwartz) :
    Integrable (oscillatorySlice m hm F) (volume.prod (massShellMeasure m hm)) := by
  have hmeas := oscillatorySlice_stronglyMeasurable m hm F
  apply (integrable_prod_iff hmeas.aestronglyMeasurable).2
  refine ⟨Filter.Eventually.of_forall (fun t =>
    timePhase_mul_integrable m hm t (spatialInverseFourier (sliceProduct t F))), ?_⟩
  obtain ⟨C, hC, hbound⟩ := exists_spatialInverseFourier_slice_bound m hm F
  have hnormmeas := hmeas.norm.integral_prod_right' (ν := massShellMeasure m hm)
  apply (integrable_inv_one_add_sq.const_mul C).mono' hnormmeas.aestronglyMeasurable
  filter_upwards [] with t
  rw [Real.norm_eq_abs, abs_of_nonneg (integral_nonneg fun _ => norm_nonneg _)]
  calc
    _ = ∫ p, ‖spatialInverseFourier (sliceProduct t F) p‖ ∂massShellMeasure m hm := by
      simp only [oscillatorySlice, partialInverseFourier, norm_mul, norm_timePhase, one_mul]
    _ ≤ C / (1 + t ^ 2) := hbound t
    _ = _ := div_eq_mul_inv _ _

/-- The real kernel paired with arbitrary spacetime slices is time integrable. -/
theorem integrable_timeKernel_spatialSlice (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4) :
    Integrable (fun t : ℝ => timeKernel m hm t (spatialSlice f t)) := by
  have h := (oscillatorySlice_integrable m hm (splitTest f)).integral_prod_left
  have hi := (Complex.imCLM.integrable_comp h).const_mul 2
  exact hi

/-- The time/spatial coordinate split preserves the standard Lebesgue volumes. -/
theorem massShellCoordinates_measurePreserving : MeasurePreserving massShellCoordinates := by
  have h₁ := PiLp.volume_preserving_ofLp (Fin 4)
  have h₂ := volume_preserving_piFinSuccAbove (fun _ : Fin 4 => ℝ) 0
  have h₃ := (MeasurePreserving.id (volume : Measure ℝ)).prod
    (PiLp.volume_preserving_toLp (Fin 3))
  convert h₃.comp (h₂.comp h₁) using 1
  ext x <;> rfl

/-- The inverse coordinate split also preserves the standard Lebesgue volumes. -/
theorem massShellCoordinates_symm_measurePreserving :
    MeasurePreserving massShellCoordinates.symm := by
  exact MeasurePreserving.symm massShellCoordinates.toHomeomorph.toMeasurableEquiv
    massShellCoordinates_measurePreserving

private theorem inner_split_shell (m : ℝ) (hm : 0 < m) (t : ℝ) (x p : Momentum) :
    inner ℝ (massShellCoordinates.symm (t, x)) (massShellEmbed m hm p) =
      t * onShellEnergy m hm p + inner ℝ x p := by
  change inner ℝ (WithLp.toLp 2 (Fin.cons t x.ofLp)) (massShellEmbed m hm p) =
    t * onShellEnergy m hm p + inner ℝ x p
  simp [PiLp.inner_apply, Fin.sum_univ_succ, massShellEmbed]
  ring

/-- Pointwise identification with the full inverse Fourier transform on the shell.
The time/spatial exchange here is justified by four-dimensional Schwartz integrability. -/
theorem restriction_eq_integral_oscillatorySlice (m : ℝ) (hm : 0 < m)
    (f : SchwartzSpace4) (p : Momentum) :
    massShellRestrictionFn m hm f p =
      ∫ t : ℝ, oscillatorySlice m hm (splitTest f) (t, p) := by
  let H : ℝ × Momentum → ℂ := fun z =>
    Complex.exp ((2 * Real.pi * (z.1 * onShellEnergy m hm p + inner ℝ z.2 p) : ℝ) *
      Complex.I) * (splitTest f z : ℂ)
  have hphase : Continuous (fun z : ℝ × Momentum =>
      Complex.exp ((2 * Real.pi * (z.1 * onShellEnergy m hm p + inner ℝ z.2 p) : ℝ) *
        Complex.I)) := by fun_prop
  have hF : Integrable (fun z : ℝ × Momentum => (splitTest f z : ℂ)) :=
    massShellCoordinates_symm_measurePreserving.integrable_comp_of_integrable
      (SchwartzMap.postcompCLM Complex.ofRealCLM f).integrable
  have hH : Integrable H := hF.bdd_mul
      hphase.aestronglyMeasurable
      (Filter.Eventually.of_forall fun z => by
        simpa only [Complex.norm_exp_ofReal_mul_I] using (le_refl (1 : ℝ)))
  have hsplit : massShellRestrictionFn m hm f p = ∫ z : ℝ × Momentum, H z := by
    unfold massShellRestrictionFn
    rw [SchwartzMap.fourierInv_coe, Real.fourierInv_eq']
    rw [← massShellCoordinates_symm_measurePreserving.integral_comp
      massShellCoordinates.symm.toHomeomorph.measurableEmbedding]
    apply integral_congr_ae
    filter_upwards [] with z
    rw [inner_split_shell]
    rfl
  rw [hsplit]
  rw [Measure.volume_eq_prod] at hH ⊢
  rw [integral_prod H hH]
  apply integral_congr_ae
  filter_upwards [] with t
  rw [oscillatorySlice, partialInverseFourier_eq_integral]
  change (∫ y : Momentum, H (t, y)) = timePhase m hm t p •
    (∫ x : Momentum, Complex.exp ((2 * Real.pi * inner ℝ x p : ℝ) * Complex.I) *
      (splitTest f (t, x) : ℂ))
  rw [← integral_smul]
  apply integral_congr_ae
  filter_upwards [] with x
  change Complex.exp _ * _ = timePhase m hm t p * (Complex.exp _ * _)
  rw [timePhase, ← mul_assoc, ← Complex.exp_add]
  congr 2
  push_cast
  ring

/-- The positive-frequency shell functional equals the time integral
of its actual spatial pairings. -/
theorem positiveFrequency_eq_integral_timePhaseIntegral (m : ℝ) (hm : 0 < m)
    (f : SchwartzSpace4) :
    positiveFrequency m hm f =
      ∫ t : ℝ, timePhaseIntegral m hm t (spatialInverseFourier (spatialSlice f t)) := by
  rw [positiveFrequency_apply]
  simp_rw [restriction_eq_integral_oscillatorySlice]
  exact (integral_integral_swap (f := fun t p =>
    oscillatorySlice m hm (splitTest f) (t, p))
    (oscillatorySlice_integrable m hm (splitTest f))).symm

/-- The arbitrary-test time-slicing bridge for the concrete Pauli–Jordan distribution.
Absolute convergence is supplied above; this theorem assumes no support or PDE assertion. -/
theorem distribution_eq_integral_timeKernel (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4) :
    distribution m hm f = ∫ t : ℝ, timeKernel m hm t (spatialSlice f t) := by
  change 2 * (positiveFrequency m hm f).im = _
  rw [positiveFrequency_eq_integral_timePhaseIntegral]
  have h := (oscillatorySlice_integrable m hm (splitTest f)).integral_prod_left
  have he := Complex.imCLM.integral_comp_comm h
  change (∫ t : ℝ, (timePhaseIntegral m hm t
      (spatialInverseFourier (spatialSlice f t))).im) =
    (∫ t : ℝ, timePhaseIntegral m hm t
      (spatialInverseFourier (spatialSlice f t))).im at he
  rw [← he, ← integral_const_mul]
  rfl

#check weighted_sliceProduct_seminorm_le
#check oscillatorySlice_integrable
#check distribution_eq_integral_timeKernel

example (m : ℝ) (hm : 0 < m) :
    distribution m hm (0 : SchwartzSpace4) =
      ∫ t : ℝ, timeKernel m hm t (spatialSlice 0 t) :=
  distribution_eq_integral_timeKernel m hm 0

assert_pure_kernel weighted_sliceProduct_seminorm_le
assert_pure_kernel exists_spatialInverseFourier_slice_bound
assert_pure_kernel oscillatorySlice_integrable
assert_pure_kernel integrable_timeKernel_spatialSlice
assert_pure_kernel massShellCoordinates_measurePreserving
assert_pure_kernel restriction_eq_integral_oscillatorySlice
assert_pure_kernel positiveFrequency_eq_integral_timePhaseIntegral
assert_pure_kernel distribution_eq_integral_timeKernel

#print axioms weighted_sliceProduct_seminorm_le
#print axioms oscillatorySlice_integrable
#print axioms distribution_eq_integral_timeKernel

end PhysProof.PauliJordan
