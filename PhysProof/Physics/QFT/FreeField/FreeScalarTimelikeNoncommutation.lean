import PhysProof.Physics.QFT.FreeField.ScalarField
import PhysProof.Physics.QFT.FreeField.PauliJordanTimeEvolution
import Mathlib.Analysis.Calculus.BumpFunction.Basic
import Mathlib.Analysis.Calculus.Deriv.Slope
import PhysProof.Util.AssertPureKernel

/-!
# Free Segal fields with disjoint, causally connected supports need not commute

For every mass `m > 0` this module constructs two compactly supported real
spacetime tests `f` and `g` with disjoint closed supports, `g` lying strictly
later than `f` in the actual time coordinate, such that
`Im ⟨f̃, g̃⟩ > 0` on the mass shell. By the in-tree commutation criterion
`segalFieldFn_commute_iff_im_inner_eq_zero`, the smeared Segal fields `φ(f)`
and `φ(g)` then fail to commute on the finite-particle domain; their commutator
is the nonzero scalar `2 i Im ⟨f̃, g̃⟩` there. Hence "smeared Segal fields commute
whenever the supports are disjoint" is false for the free field on the
finite-particle domain, and the spacelike clause of field locality is doing real
work at the level of the smeared fields. The statement is existential: some
disjoint, causally connected pair fails to commute, not every such pair.

The mechanism uses only analytic facts already built for the locality proof.
The tests are products `a(x₀) b(x⃗)` of a time bump and one fixed spatial bump.
Their four-dimensional correlation factors as a time correlation times the
spatial autocorrelation `B = b ⋆ b̃`, so the Pauli–Jordan distribution of the
correlation becomes `∫ A(τ) K(τ) dτ`, with `K(τ)` the actual time kernel paired
with `B`. Since `K 0 = 0` and `K' 0 = 2π B(0) > 0`, `K` is positive on some
window `(0, s₀)`. The time bumps sit at times `0` and `s₀/2` with radius `s₀/8`,
so `A ≥ 0` lives inside the window and is positive at `s₀/2`.

Scope and limits, stated plainly:
* The supports are disjoint and contain one strictly timelike-separated pair of
  nonzero points; they are not shown to be entirely timelike separated. `s₀`
  has no computed bound. The support radii give a time gap above `s₀/4` and a
  spatial separation below `4`, so for `s₀ ≥ 16` this construction would be
  entirely timelike separated (an arithmetic remark, not a theorem here); for
  the `s₀` actually chosen the question is open. Non-commutation for any pair of
  entirely timelike-separated regions (even one) is not proved here.
* The window `s₀` is existential, read off from `K' 0 > 0`; no explicit size is
  computed, and nothing is claimed about the sign of `K` beyond the window.
  The premise `0 < h 0` is load-bearing: `exists_timeKernel_neg` gives the
  opposite sign when `h 0 < 0`, and `not_forall_exists_timeKernel_pos` refutes
  the variant without it.
* The statement concerns the unbounded smeared fields on the finite-particle
  domain. Nothing is proved about Weyl operators or bounded local algebras, and
  `HaagKastler.lean` and the HK/LCQFT restatements are untouched. In particular
  no algebra-level locality statement keyed on mere disjointness is refuted
  here: that would also need the converse Weyl relation (Weyl unitaries
  `W(f)`, `W(g)` fail to commute when `Im ⟨f̃, g̃⟩` is suitably nonzero), and the
  tree has only the commuting direction (`segalUnitaryGroup_commute`, for
  `Im = 0`). This is a control and decision evidence at the smeared-field level,
  not a theorem about those structures.
* The sign `Im ⟨f̃, g̃⟩ > 0` is for `g` later than `f`; with the order swapped
  the sign flips (`im_inner_swap_neg_of_window`).

Reference: Streater–Wightman, *PCT, Spin and Statistics*, §3.3 (the commutator
function of the free field is nonzero inside the light cone).
Charter layers 2 and 9.
-/

noncomputable section

open MeasureTheory Set Filter
open scoped Topology ContDiff

namespace PhysProof.FreeScalarTimelikeNoncommutation

open PauliJordan

/-! ### Spatial autocorrelation as a real spatial Schwartz test -/

/-- Reflection of the three spatial coordinates on real spatial tests. -/
def spatialReflect : SpatialSchwartz →L[ℝ] SpatialSchwartz :=
  SchwartzMap.compCLMOfContinuousLinearEquiv ℝ
    (LinearIsometryEquiv.neg ℝ (E := Momentum)).toContinuousLinearEquiv

@[simp] theorem spatialReflect_apply (b : SpatialSchwartz) (y : Momentum) :
    spatialReflect b y = b (-y) := by
  simp [spatialReflect]

/-- Complexification of a real spatial test. -/
def spatialComplexify : SpatialSchwartz →L[ℝ] SchwartzMap Momentum ℂ :=
  SchwartzMap.postcompCLM Complex.ofRealCLM

@[simp] theorem spatialComplexify_apply (b : SpatialSchwartz) (y : Momentum) :
    spatialComplexify b y = (b y : ℂ) := rfl

/-- The real spatial correlation `ξ ↦ ∫ b(-y) c(ξ - y) dy`, as a Schwartz test.
It is the three-dimensional analogue of the spacetime `correlation`. -/
def spatialCorrelation (b c : SpatialSchwartz) : SpatialSchwartz :=
  SchwartzMap.postcompCLM Complex.reCLM
    (SchwartzMap.convolution (ContinuousLinearMap.mul ℂ ℂ)
      (spatialComplexify (spatialReflect b)) (spatialComplexify c))

/-- The spatial correlation is the stated absolutely convergent integral. -/
theorem spatialCorrelation_apply (b c : SpatialSchwartz) (ξ : Momentum) :
    spatialCorrelation b c ξ = ∫ y, b (-y) * c (ξ - y) := by
  change (SchwartzMap.convolution (ContinuousLinearMap.mul ℂ ℂ)
      (spatialComplexify (spatialReflect b)) (spatialComplexify c) ξ).re = _
  rw [SchwartzMap.convolution_apply, convolution_def]
  have hc : (∫ y, (ContinuousLinearMap.mul ℂ ℂ) (spatialComplexify (spatialReflect b) y)
      (spatialComplexify c (ξ - y))) = ((∫ y, b (-y) * c (ξ - y) : ℝ) : ℂ) := by
    rw [← integral_complex_ofReal]
    apply integral_congr_ae
    filter_upwards with y
    simp
  rw [hc, Complex.ofReal_re]

/-! ### Product tests in the actual time/space split -/

/-- The time/space product function `x ↦ a(x₀) b(x⃗)`, in the coordinates of
`massShellCoordinates`. -/
def productFn (a : ℝ → ℝ) (b : Momentum → ℝ) (x : Position) : ℝ :=
  a (massShellCoordinates x).1 * b (massShellCoordinates x).2

@[simp] theorem productFn_symm (a : ℝ → ℝ) (b : Momentum → ℝ) (t : ℝ) (y : Momentum) :
    productFn a b (massShellCoordinates.symm (t, y)) = a t * b y := by
  simp [productFn]

theorem contDiff_productFn {a : ℝ → ℝ} {b : Momentum → ℝ} (ha : ContDiff ℝ ∞ a)
    (hb : ContDiff ℝ ∞ b) : ContDiff ℝ ∞ (productFn a b) := by
  have hΦ : ContDiff ℝ ∞ (massShellCoordinates : Position → ℝ × Momentum) :=
    massShellCoordinates.contDiff
  exact (ha.comp (contDiff_fst.comp hΦ)).mul (hb.comp (contDiff_snd.comp hΦ))

theorem hasCompactSupport_productFn {a : ℝ → ℝ} {b : Momentum → ℝ}
    (ha : HasCompactSupport a) (hb : HasCompactSupport b) :
    HasCompactSupport (productFn a b) := by
  have hprod : HasCompactSupport (fun z : ℝ × Momentum => a z.1 * b z.2) := by
    refine HasCompactSupport.intro (ha.isCompact.prod hb.isCompact) ?_
    intro z hz
    rcases not_and_or.1 (show ¬ (z.1 ∈ tsupport a ∧ z.2 ∈ tsupport b) from hz) with h | h
    · rw [image_eq_zero_of_notMem_tsupport h, zero_mul]
    · rw [image_eq_zero_of_notMem_tsupport h, mul_zero]
  exact hprod.comp_homeomorph massShellCoordinates.toHomeomorph

/-- The real Schwartz product test `a(x₀) b(x⃗)` of a compactly supported time
test and a compactly supported spatial test. -/
def productTest (a : SchwartzMap ℝ ℝ) (b : SpatialSchwartz)
    (ha : HasCompactSupport (a : ℝ → ℝ)) (hb : HasCompactSupport (b : Momentum → ℝ)) :
    SchwartzSpace4 :=
  (hasCompactSupport_productFn ha hb).toSchwartzMap (contDiff_productFn a.smooth' b.smooth')

@[simp] theorem productTest_apply (a : SchwartzMap ℝ ℝ) (b : SpatialSchwartz)
    (ha : HasCompactSupport (a : ℝ → ℝ)) (hb : HasCompactSupport (b : Momentum → ℝ))
    (x : Position) :
    productTest a b ha hb x = productFn a b x := rfl

/-- The time correlation `τ ↦ ∫ a₁(-s) a₂(τ - s) ds`. -/
def timeCorrelation (a₁ a₂ : ℝ → ℝ) (τ : ℝ) : ℝ :=
  ∫ s, a₁ (-s) * a₂ (τ - s)

/-- The spacetime correlation of two product tests factorizes into the time
correlation times the spatial correlation. Fubini is supplied by the
measure-preserving time/space split and `integral_prod_mul`. -/
theorem correlation_productTest (a₁ a₂ : SchwartzMap ℝ ℝ) (b₁ b₂ : SpatialSchwartz)
    (ha₁ : HasCompactSupport (a₁ : ℝ → ℝ)) (ha₂ : HasCompactSupport (a₂ : ℝ → ℝ))
    (hb₁ : HasCompactSupport (b₁ : Momentum → ℝ)) (hb₂ : HasCompactSupport (b₂ : Momentum → ℝ))
    (τ : ℝ) (ξ : Momentum) :
    correlation (productTest a₁ b₁ ha₁ hb₁) (productTest a₂ b₂ ha₂ hb₂)
        (massShellCoordinates.symm (τ, ξ)) =
      timeCorrelation a₁ a₂ τ * spatialCorrelation b₁ b₂ ξ := by
  rw [correlation_apply, spatialCorrelation_apply, timeCorrelation]
  rw [← massShellCoordinates_symm_measurePreserving.integral_comp
    massShellCoordinates.symm.toHomeomorph.measurableEmbedding]
  rw [Measure.volume_eq_prod, ← integral_prod_mul]
  apply integral_congr_ae
  filter_upwards with w
  have h1 : -(massShellCoordinates.symm w) = massShellCoordinates.symm (-w.1, -w.2) := by
    rw [← map_neg]
    rfl
  have h2 : massShellCoordinates.symm (τ, ξ) - massShellCoordinates.symm w =
      massShellCoordinates.symm (τ - w.1, ξ - w.2) := by
    rw [← map_sub]
    rfl
  simp only [productTest_apply]
  rw [h1, h2, productFn_symm, productFn_symm]
  ring

/-- Every spatial slice of the product correlation is a multiple of one fixed
spatial test, the spatial correlation of the spatial factors. -/
theorem spatialSlice_correlation_productTest (a₁ a₂ : SchwartzMap ℝ ℝ)
    (b₁ b₂ : SpatialSchwartz)
    (ha₁ : HasCompactSupport (a₁ : ℝ → ℝ)) (ha₂ : HasCompactSupport (a₂ : ℝ → ℝ))
    (hb₁ : HasCompactSupport (b₁ : Momentum → ℝ)) (hb₂ : HasCompactSupport (b₂ : Momentum → ℝ))
    (τ : ℝ) :
    spatialSlice (correlation (productTest a₁ b₁ ha₁ hb₁) (productTest a₂ b₂ ha₂ hb₂)) τ =
      timeCorrelation a₁ a₂ τ • spatialCorrelation b₁ b₂ := by
  ext ξ
  rw [spatialSlice_apply, correlation_productTest, smul_apply, smul_eq_mul]

/-- The Pauli–Jordan distribution on a product correlation is a one-dimensional
time integral against the actual time kernel paired with the spatial correlation. -/
theorem distribution_correlation_productTest (m : ℝ) (hm : 0 < m)
    (a₁ a₂ : SchwartzMap ℝ ℝ) (b₁ b₂ : SpatialSchwartz)
    (ha₁ : HasCompactSupport (a₁ : ℝ → ℝ)) (ha₂ : HasCompactSupport (a₂ : ℝ → ℝ))
    (hb₁ : HasCompactSupport (b₁ : Momentum → ℝ)) (hb₂ : HasCompactSupport (b₂ : Momentum → ℝ)) :
    distribution m hm
        (correlation (productTest a₁ b₁ ha₁ hb₁) (productTest a₂ b₂ ha₂ hb₂)) =
      ∫ τ, timeCorrelation a₁ a₂ τ * timeKernel m hm τ (spatialCorrelation b₁ b₂) := by
  rw [distribution_eq_integral_timeKernel]
  apply integral_congr_ae
  filter_upwards with τ
  rw [spatialSlice_correlation_productTest, map_smul, smul_eq_mul]

/-! ### The time kernel is positive just after time zero -/

/-- If the spatial test is positive at the origin, the actual time kernel is
strictly positive on a short interval after time zero. Only `K 0 = 0`
(`timeKernel_zero`) and `K' 0 = 2π h 0` (`hasDerivAt_timeKernel_zero`) are used;
the window length is existential. -/
theorem exists_timeKernel_pos (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz) (h0 : 0 < h 0) :
    ∃ s₀ : ℝ, 0 < s₀ ∧ ∀ τ ∈ Ioo 0 s₀, 0 < timeKernel m hm τ h := by
  have hd := (hasDerivAt_timeKernel_zero m hm h).tendsto_slope_zero_right
  have hpos : 0 < 2 * Real.pi * h 0 := by positivity
  have hev : ∀ᶠ t in 𝓝[>] (0 : ℝ),
      0 < t⁻¹ • (timeKernel m hm (0 + t) h - timeKernel m hm 0 h) :=
    hd.eventually (lt_mem_nhds hpos)
  have hev2 : ∀ᶠ t in 𝓝[>] (0 : ℝ), 0 < timeKernel m hm t h := by
    filter_upwards [hev, self_mem_nhdsWithin] with t ht htpos
    rw [timeKernel_zero, zero_add, zero_apply, sub_zero,
      smul_eq_mul] at ht
    exact (pos_iff_pos_of_mul_pos ht).1 (inv_pos.2 htpos)
  obtain ⟨u, hu, hsub⟩ := mem_nhdsGT_iff_exists_Ioo_subset.1 hev2
  exact ⟨u, hu, fun τ hτ => hsub hτ⟩

/-- Sign control for `exists_timeKernel_pos`: if the spatial test is negative at
the origin, the time kernel is strictly negative just after time zero. So the
sign of `h 0`, not only its nonvanishing, decides the sign of `K` near `0⁺`.
Proved by applying `exists_timeKernel_pos` to `-h` and linearity of `K`. -/
theorem exists_timeKernel_neg (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz) (h0 : h 0 < 0) :
    ∃ s₀ : ℝ, 0 < s₀ ∧ ∀ τ ∈ Ioo 0 s₀, timeKernel m hm τ h < 0 := by
  obtain ⟨s₀, hs₀, hK⟩ := exists_timeKernel_pos m hm (-h) (by simpa using h0)
  refine ⟨s₀, hs₀, fun τ hτ => ?_⟩
  have hτK := hK τ hτ
  rw [map_neg] at hτK
  linarith

/-- The scalar time kernel is continuous, being differentiable at every time. -/
theorem continuous_timeKernel_apply (m : ℝ) (hm : 0 < m) (h : SpatialSchwartz) :
    Continuous (fun τ => timeKernel m hm τ h) :=
  continuous_iff_continuousAt.2 fun τ => (hasDerivAt_timeKernel m hm h τ).continuousAt

/-! ### Bump tests and their correlations -/

/-- A smooth bump as a real Schwartz test. -/
def bumpSchwartz {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [HasContDiffBump E]
    [FiniteDimensional ℝ E] {c : E} (b : ContDiffBump c) : SchwartzMap E ℝ :=
  b.hasCompactSupport.toSchwartzMap b.contDiff

@[simp] theorem bumpSchwartz_apply {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    [HasContDiffBump E] [FiniteDimensional ℝ E] {c : E} (b : ContDiffBump c) (x : E) :
    bumpSchwartz b x = b x := rfl

theorem hasCompactSupport_bumpSchwartz {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    [HasContDiffBump E] [FiniteDimensional ℝ E] {c : E} (b : ContDiffBump c) :
    HasCompactSupport (bumpSchwartz b : E → ℝ) :=
  b.hasCompactSupport

theorem timeCorrelation_nonneg {c₁ c₂ : ℝ} (a₁ : ContDiffBump c₁) (a₂ : ContDiffBump c₂)
    (τ : ℝ) : 0 ≤ timeCorrelation a₁ a₂ τ :=
  integral_nonneg fun _ => mul_nonneg a₁.nonneg a₂.nonneg

/-- Two time bumps correlate only at lags within the sum of their outer radii
of the difference of their centres. -/
theorem timeCorrelation_eq_zero_of_far {c₁ c₂ : ℝ} (a₁ : ContDiffBump c₁)
    (a₂ : ContDiffBump c₂) {τ : ℝ} (hτ : a₁.rOut + a₂.rOut ≤ |τ - (c₂ - c₁)|) :
    timeCorrelation a₁ a₂ τ = 0 := by
  unfold timeCorrelation
  apply integral_eq_zero_of_ae
  filter_upwards with s
  change a₁ (-s) * a₂ (τ - s) = 0
  by_contra hne
  have h1 : (-s) ∈ Function.support a₁ := left_ne_zero_of_mul hne
  have h2 : (τ - s) ∈ Function.support a₂ := right_ne_zero_of_mul hne
  rw [a₁.support_eq, Metric.mem_ball, Real.dist_eq] at h1
  rw [a₂.support_eq, Metric.mem_ball, Real.dist_eq] at h2
  have hlt : |τ - (c₂ - c₁)| < a₁.rOut + a₂.rOut := by
    calc |τ - (c₂ - c₁)| = |(τ - s - c₂) - (-s - c₁)| := by ring_nf
      _ ≤ |τ - s - c₂| + |-s - c₁| := abs_sub _ _
      _ < a₁.rOut + a₂.rOut := by linarith
  linarith

/-- At the lag equal to the difference of centres the time correlation is positive. -/
theorem timeCorrelation_pos {c₁ c₂ : ℝ} (a₁ : ContDiffBump c₁) (a₂ : ContDiffBump c₂) :
    0 < timeCorrelation a₁ a₂ (c₂ - c₁) := by
  unfold timeCorrelation
  have hcont : Continuous (fun s : ℝ => a₁ (-s) * a₂ ((c₂ - c₁) - s)) :=
    (a₁.continuous.comp continuous_neg).mul
      (a₂.continuous.comp (continuous_const.sub continuous_id))
  have hcs : HasCompactSupport (fun s : ℝ => a₁ (-s) * a₂ ((c₂ - c₁) - s)) :=
    (a₁.hasCompactSupport.comp_homeomorph (Homeomorph.neg ℝ)).mul_right
  refine hcont.integral_pos_of_hasCompactSupport_nonneg_ne_zero (x := -c₁) hcs
    (fun s => mul_nonneg a₁.nonneg a₂.nonneg) ?_
  have h1 : a₁ (-(-c₁)) = 1 := by
    rw [neg_neg]; exact a₁.one_of_mem_closedBall (Metric.mem_closedBall_self a₁.rIn_pos.le)
  have h2 : a₂ ((c₂ - c₁) - (-c₁)) = 1 := by
    rw [show (c₂ - c₁) - (-c₁) = c₂ by ring]
    exact a₂.one_of_mem_closedBall (Metric.mem_closedBall_self a₂.rIn_pos.le)
  simp only [h1, h2, mul_one]
  exact one_ne_zero

/-- The spatial autocorrelation of a bump centred at the origin is positive there. -/
theorem spatialCorrelation_bump_pos (b : ContDiffBump (0 : Momentum)) :
    0 < spatialCorrelation (bumpSchwartz b) (bumpSchwartz b) 0 := by
  rw [spatialCorrelation_apply]
  have hcont : Continuous (fun y : Momentum => bumpSchwartz b (-y) * bumpSchwartz b (0 - y)) :=
    (b.continuous.comp continuous_neg).mul (b.continuous.comp (continuous_const.sub continuous_id))
  have hcs : HasCompactSupport
      (fun y : Momentum => bumpSchwartz b (-y) * bumpSchwartz b (0 - y)) :=
    (b.hasCompactSupport.comp_homeomorph (Homeomorph.neg Momentum)).mul_right
  refine hcont.integral_pos_of_hasCompactSupport_nonneg_ne_zero (x := 0) hcs
    (fun y => mul_nonneg b.nonneg b.nonneg) ?_
  have h1 : b 0 = 1 := b.one_of_mem_closedBall (Metric.mem_closedBall_self b.rIn_pos.le)
  simp [h1]

/-! ### Supports of product tests -/

theorem support_productFn_subset (a : ℝ → ℝ) (b : Momentum → ℝ) :
    Function.support (productFn a b) ⊆
      (fun x => (massShellCoordinates x).1) ⁻¹' Function.support a :=
  fun _ hx => left_ne_zero_of_mul hx

theorem tsupport_productFn_subset (a : ℝ → ℝ) (b : Momentum → ℝ) :
    tsupport (productFn a b) ⊆ (fun x => (massShellCoordinates x).1) ⁻¹' tsupport a := by
  refine closure_minimal (fun x hx => subset_tsupport a (left_ne_zero_of_mul hx)) ?_
  exact (isClosed_tsupport a).preimage (continuous_fst.comp massShellCoordinates.continuous)

/-! ### The concrete pair -/

/-- The fixed spatial bump: one on the closed unit ball, supported in the open
ball of radius two. -/
def spaceBump : ContDiffBump (0 : Momentum) := ⟨1, 2, one_pos, one_lt_two⟩

/-- The real spatial test shared by both members of the pair. -/
def spaceTest : SpatialSchwartz := bumpSchwartz spaceBump

theorem hasCompactSupport_spaceTest : HasCompactSupport (spaceTest : Momentum → ℝ) :=
  spaceBump.hasCompactSupport

/-- The fixed spatial test whose time kernel sets the positivity window. -/
def spaceAutocorrelation : SpatialSchwartz := spatialCorrelation spaceTest spaceTest

theorem spaceAutocorrelation_pos : 0 < spaceAutocorrelation 0 :=
  spatialCorrelation_bump_pos spaceBump

/-- Negative control for `exists_timeKernel_pos`: with the premise `0 < h 0`
dropped, the statement is false. The negated spatial autocorrelation has a
time kernel that is negative, not positive, just after time zero. -/
theorem not_forall_exists_timeKernel_pos (m : ℝ) (hm : 0 < m) :
    ¬ ∀ h : SpatialSchwartz,
      ∃ s₀ : ℝ, 0 < s₀ ∧ ∀ τ ∈ Ioo 0 s₀, 0 < timeKernel m hm τ h := by
  intro hall
  obtain ⟨s₁, hs₁, hpos⟩ := hall (-spaceAutocorrelation)
  obtain ⟨s₂, hs₂, hneg⟩ := exists_timeKernel_neg m hm (-spaceAutocorrelation)
    (by simpa using spaceAutocorrelation_pos)
  have hmin : 0 < min s₁ s₂ := lt_min hs₁ hs₂
  have h1 : min s₁ s₂ / 2 ∈ Ioo 0 s₁ :=
    ⟨half_pos hmin, by linarith [min_le_left s₁ s₂]⟩
  have h2 : min s₁ s₂ / 2 ∈ Ioo 0 s₂ :=
    ⟨half_pos hmin, by linarith [min_le_right s₁ s₂]⟩
  exact lt_asymm (hpos _ h1) (hneg _ h2)

/-- The early time bump: centred at time `0`, outer radius `s₀ / 8`. -/
def earlyBump {s₀ : ℝ} (hs₀ : 0 < s₀) : ContDiffBump (0 : ℝ) :=
  ⟨s₀ / 16, s₀ / 8, by positivity, by linarith⟩

/-- The late time bump: centred at time `s₀ / 2`, outer radius `s₀ / 8`. -/
def lateBump {s₀ : ℝ} (hs₀ : 0 < s₀) : ContDiffBump (s₀ / 2) :=
  ⟨s₀ / 16, s₀ / 8, by positivity, by linarith⟩

/-- The early spacetime test `earlyBump(x₀) · spaceBump(x⃗)`. -/
def earlyTest {s₀ : ℝ} (hs₀ : 0 < s₀) : SchwartzSpace4 :=
  productTest (bumpSchwartz (earlyBump hs₀)) spaceTest
    (hasCompactSupport_bumpSchwartz _) hasCompactSupport_spaceTest

/-- The late spacetime test `lateBump(x₀) · spaceBump(x⃗)`. -/
def lateTest {s₀ : ℝ} (hs₀ : 0 < s₀) : SchwartzSpace4 :=
  productTest (bumpSchwartz (lateBump hs₀)) spaceTest
    (hasCompactSupport_bumpSchwartz _) hasCompactSupport_spaceTest

theorem earlyTest_apply {s₀ : ℝ} (hs₀ : 0 < s₀) (x : Position) :
    earlyTest hs₀ x = earlyBump hs₀ (massShellCoordinates x).1 *
      spaceBump (massShellCoordinates x).2 := rfl

theorem lateTest_apply {s₀ : ℝ} (hs₀ : 0 < s₀) (x : Position) :
    lateTest hs₀ x = lateBump hs₀ (massShellCoordinates x).1 *
      spaceBump (massShellCoordinates x).2 := rfl

/-- The time correlation of the concrete pair. -/
def pairTimeCorrelation {s₀ : ℝ} (hs₀ : 0 < s₀) : ℝ → ℝ :=
  timeCorrelation (earlyBump hs₀) (lateBump hs₀)

/-- The pair's time correlation vanishes outside the lags `(s₀/4, 3s₀/4)`. -/
theorem pairTimeCorrelation_support {s₀ : ℝ} (hs₀ : 0 < s₀) {τ : ℝ}
    (hτ : pairTimeCorrelation hs₀ τ ≠ 0) : τ ∈ Ioo (s₀ / 4) (3 * s₀ / 4) := by
  by_contra hout
  apply hτ
  apply timeCorrelation_eq_zero_of_far
  change s₀ / 8 + s₀ / 8 ≤ |τ - (s₀ / 2 - 0)|
  rw [sub_zero]
  rcases not_and_or.1 (show ¬ (s₀ / 4 < τ ∧ τ < 3 * s₀ / 4) from hout) with h | h
  · rw [abs_of_nonpos (by linarith)]; linarith
  · rw [abs_of_nonneg (by linarith)]; linarith

theorem pairTimeCorrelation_center_pos {s₀ : ℝ} (hs₀ : 0 < s₀) :
    0 < pairTimeCorrelation hs₀ (s₀ / 2) := by
  have h := timeCorrelation_pos (earlyBump hs₀) (lateBump hs₀)
  rwa [sub_zero] at h

/-- The Pauli–Jordan distribution of the pair's correlation is the one-dimensional
integral of the pair's time correlation against the actual time kernel of the
fixed spatial autocorrelation. -/
theorem distribution_correlation_pair (m : ℝ) (hm : 0 < m) {s₀ : ℝ} (hs₀ : 0 < s₀) :
    distribution m hm (correlation (earlyTest hs₀) (lateTest hs₀)) =
      ∫ τ, pairTimeCorrelation hs₀ τ * timeKernel m hm τ spaceAutocorrelation :=
  distribution_correlation_productTest m hm _ _ _ _ _ _ _ _

/-- Continuity of the pair's time correlation, read off from continuity of the
Schwartz correlation itself along the time axis. -/
theorem continuous_pairTimeCorrelation {s₀ : ℝ} (hs₀ : 0 < s₀) :
    Continuous (pairTimeCorrelation hs₀) := by
  have heq : pairTimeCorrelation hs₀ = fun τ =>
      correlation (earlyTest hs₀) (lateTest hs₀) (massShellCoordinates.symm (τ, 0)) /
        spaceAutocorrelation 0 := by
    funext τ
    have h := correlation_productTest (bumpSchwartz (earlyBump hs₀))
      (bumpSchwartz (lateBump hs₀)) spaceTest spaceTest (hasCompactSupport_bumpSchwartz _)
      (hasCompactSupport_bumpSchwartz _) hasCompactSupport_spaceTest hasCompactSupport_spaceTest
      τ 0
    change correlation (earlyTest hs₀) (lateTest hs₀) (massShellCoordinates.symm (τ, 0)) =
      pairTimeCorrelation hs₀ τ * spaceAutocorrelation 0 at h
    rw [h, mul_div_assoc, div_self spaceAutocorrelation_pos.ne', mul_one]
  rw [heq]
  exact ((correlation (earlyTest hs₀) (lateTest hs₀)).continuous.comp
    (massShellCoordinates.symm.continuous.comp
      (continuous_id.prodMk continuous_const))).div_const _

/-- Given a window `(0, s₀)` on which the time kernel of the fixed spatial
autocorrelation is positive, the late test's mass-shell wave function has
positive imaginary overlap with the early one's. The window hypothesis is
discharged unconditionally by `exists_timeKernel_pos` in the main theorem. -/
theorem im_inner_pos_of_window (m : ℝ) (hm : 0 < m) {s₀ : ℝ} (hs₀ : 0 < s₀)
    (hK : ∀ τ ∈ Ioo 0 s₀, 0 < timeKernel m hm τ spaceAutocorrelation) :
    0 < (@inner ℂ (OneParticleSpace m hm) _
      (massShellRestriction m hm (earlyTest hs₀))
      (massShellRestriction m hm (lateTest hs₀))).im := by
  have hdist := distribution_correlation m hm (earlyTest hs₀) (lateTest hs₀)
  rw [distribution_correlation_pair] at hdist
  set A := pairTimeCorrelation hs₀ with hAdef
  have hAc : HasCompactSupport A := by
    refine HasCompactSupport.intro (isCompact_Icc (a := s₀ / 4) (b := 3 * s₀ / 4)) ?_
    intro τ hτ
    by_contra h
    exact hτ (Ioo_subset_Icc_self (pairTimeCorrelation_support hs₀ h))
  have hpos : 0 < ∫ τ, A τ * timeKernel m hm τ spaceAutocorrelation := by
    refine ((continuous_pairTimeCorrelation hs₀).mul
      (continuous_timeKernel_apply m hm spaceAutocorrelation)).integral_pos_of_hasCompactSupport_nonneg_ne_zero
        (x := s₀ / 2) hAc.mul_right ?_ ?_
    · intro τ
      by_cases h : A τ = 0
      · simp [h]
      · have hτ := pairTimeCorrelation_support hs₀ h
        exact mul_nonneg (timeCorrelation_nonneg _ _ τ)
          (hK τ ⟨by linarith [hτ.1], by linarith [hτ.2]⟩).le
    · exact (mul_pos (pairTimeCorrelation_center_pos hs₀)
        (hK (s₀ / 2) ⟨by linarith, by linarith⟩)).ne'
  linarith

/-- Order matters: with the early and late tests swapped, the imaginary overlap
is negative. Only `≠ 0` is needed for non-commutation, but the sign is fixed. -/
theorem im_inner_swap_neg_of_window (m : ℝ) (hm : 0 < m) {s₀ : ℝ} (hs₀ : 0 < s₀)
    (hK : ∀ τ ∈ Ioo 0 s₀, 0 < timeKernel m hm τ spaceAutocorrelation) :
    (@inner ℂ (OneParticleSpace m hm) _
      (massShellRestriction m hm (lateTest hs₀))
      (massShellRestriction m hm (earlyTest hs₀))).im < 0 := by
  have h := im_inner_pos_of_window m hm hs₀ hK
  have hc : @inner ℂ (OneParticleSpace m hm) _
        (massShellRestriction m hm (lateTest hs₀)) (massShellRestriction m hm (earlyTest hs₀)) =
      starRingEnd ℂ (@inner ℂ (OneParticleSpace m hm) _
        (massShellRestriction m hm (earlyTest hs₀)) (massShellRestriction m hm (lateTest hs₀))) :=
    (inner_conj_symm (𝕜 := ℂ) (massShellRestriction m hm (lateTest hs₀))
      (massShellRestriction m hm (earlyTest hs₀))).symm
  have hi := congrArg Complex.im hc
  rw [Complex.conj_im] at hi
  linarith

/-! ### Geometry of the pair -/

/-- The closed supports of the two tests are disjoint: they lie in the time slabs
`|x₀| ≤ s₀/8` and `|x₀ - s₀/2| ≤ s₀/8`. -/
theorem disjoint_tsupport_pair {s₀ : ℝ} (hs₀ : 0 < s₀) :
    Disjoint (tsupport (earlyTest hs₀ : Position → ℝ))
      (tsupport (lateTest hs₀ : Position → ℝ)) := by
  rw [Set.disjoint_left]
  intro x hx hy
  have hx' := tsupport_productFn_subset (earlyBump hs₀) spaceBump hx
  have hy' := tsupport_productFn_subset (lateBump hs₀) spaceBump hy
  simp only [Set.mem_preimage, ContDiffBump.tsupport_eq, Metric.mem_closedBall,
    Real.dist_eq] at hx' hy'
  change |(massShellCoordinates x).1 - 0| ≤ s₀ / 8 at hx'
  change |(massShellCoordinates x).1 - s₀ / 2| ≤ s₀ / 8 at hy'
  rw [abs_le] at hx' hy'
  linarith [hx'.2, hy'.1]

/-- Every point where the early test is nonzero is strictly earlier, in the
actual time coordinate, than every point where the late test is nonzero. -/
theorem time_lt_of_pair {s₀ : ℝ} (hs₀ : 0 < s₀) (x y : Position)
    (hx : earlyTest hs₀ x ≠ 0) (hy : lateTest hs₀ y ≠ 0) : x 0 < y 0 := by
  have hx' := support_productFn_subset (earlyBump hs₀) spaceBump hx
  have hy' := support_productFn_subset (lateBump hs₀) spaceBump hy
  simp only [Set.mem_preimage, ContDiffBump.support_eq, Metric.mem_ball,
    Real.dist_eq] at hx' hy'
  change |x 0 - 0| < s₀ / 8 at hx'
  change |y 0 - s₀ / 2| < s₀ / 8 at hy'
  rw [abs_lt] at hx' hy'
  linarith [hx'.2, hy'.1]

/-- The two tests are nonzero at a pair of strictly timelike-separated points:
the spatial origin at time `0` and at time `s₀ / 2`. Nothing is shown here about
the other support pairs. For `s₀ ≥ 16` the support radii would make every pair
timelike separated (an arithmetic remark, not a theorem here), and the `s₀` used
in `exists_disjoint_timelike_noncommuting` has no computed bound. -/
theorem exists_timelike_pair {s₀ : ℝ} (hs₀ : 0 < s₀) :
    ∃ x y : Position, earlyTest hs₀ x ≠ 0 ∧ lateTest hs₀ y ≠ 0 ∧
      lorentzInner (WithLp.ofLp x - WithLp.ofLp y) (WithLp.ofLp x - WithLp.ofLp y) < 0 := by
  refine ⟨massShellCoordinates.symm (0, 0), massShellCoordinates.symm (s₀ / 2, 0), ?_, ?_, ?_⟩
  · rw [earlyTest_apply, ContinuousLinearEquiv.apply_symm_apply]
    rw [(earlyBump hs₀).one_of_mem_closedBall (Metric.mem_closedBall_self (by
        change (0 : ℝ) ≤ s₀ / 16; positivity)),
      spaceBump.one_of_mem_closedBall (Metric.mem_closedBall_self zero_le_one)]
    norm_num
  · rw [lateTest_apply, ContinuousLinearEquiv.apply_symm_apply]
    rw [(lateBump hs₀).one_of_mem_closedBall (Metric.mem_closedBall_self (by
        change (0 : ℝ) ≤ s₀ / 16; positivity)),
      spaceBump.one_of_mem_closedBall (Metric.mem_closedBall_self zero_le_one)]
    norm_num
  · have hv : WithLp.ofLp (massShellCoordinates.symm ((0 : ℝ), (0 : Momentum))) -
        WithLp.ofLp (massShellCoordinates.symm (s₀ / 2, (0 : Momentum))) =
        (Fin.cons (-(s₀ / 2)) 0 : Fin 4 → ℝ) := by
      ext i
      refine Fin.cases ?_ (fun j => ?_) i
      · change (0 : ℝ) - s₀ / 2 = -(s₀ / 2)
        ring
      · change (0 : ℝ) - 0 = 0
        ring
    rw [hv]
    simp [lorentzInner, minkowskiMetric, Matrix.mulVec_diagonal, dotProduct, Fin.sum_univ_succ]
    positivity

/-! ### Non-commutation of the free Segal fields -/

/-- **Free Segal fields with disjoint, causally connected supports need not commute.**
For every mass `m > 0` there are compactly supported real tests `f, g` with
disjoint closed supports, `g` entirely later than `f` in the actual time
coordinate, nonzero at a pair of strictly timelike-separated points, such that
`Im ⟨f̃, g̃⟩ > 0`; hence `φ(f)` and `φ(g)` fail to commute on the finite-particle
domain. The statement is existential (one such pair, not every such pair), and
the supports are not claimed to be entirely timelike separated. -/
theorem exists_disjoint_timelike_noncommuting (m : ℝ) (hm : 0 < m) :
    ∃ f g : SchwartzSpace4,
      HasCompactSupport (f : Position → ℝ) ∧ HasCompactSupport (g : Position → ℝ) ∧
      Disjoint (tsupport (f : Position → ℝ)) (tsupport (g : Position → ℝ)) ∧
      (∀ x y : Position, f x ≠ 0 → g y ≠ 0 → x 0 < y 0) ∧
      (∃ x y : Position, f x ≠ 0 ∧ g y ≠ 0 ∧
        lorentzInner (WithLp.ofLp x - WithLp.ofLp y) (WithLp.ofLp x - WithLp.ofLp y) < 0) ∧
      0 < (@inner ℂ (OneParticleSpace m hm) _
        (massShellRestriction m hm f) (massShellRestriction m hm g)).im ∧
      ¬ ∀ Ψ ∈ scalarFPDomain m hm,
        segalFieldFn m hm f (segalFieldFn m hm g Ψ) =
          segalFieldFn m hm g (segalFieldFn m hm f Ψ) := by
  obtain ⟨s₀, hs₀, hK⟩ := exists_timeKernel_pos m hm spaceAutocorrelation
    spaceAutocorrelation_pos
  have him := im_inner_pos_of_window m hm hs₀ hK
  refine ⟨earlyTest hs₀, lateTest hs₀,
    hasCompactSupport_productFn (earlyBump hs₀).hasCompactSupport spaceBump.hasCompactSupport,
    hasCompactSupport_productFn (lateBump hs₀).hasCompactSupport spaceBump.hasCompactSupport,
    disjoint_tsupport_pair hs₀, time_lt_of_pair hs₀, exists_timelike_pair hs₀, him, ?_⟩
  rw [segalFieldFn_commute_iff_im_inner_eq_zero]
  exact him.ne'

/-- The target form: free Segal fields smeared with disjointly supported real
tests need not commute on the finite-particle domain. Despite the name (fixed by
the work item), this form carries only support-disjointness: the time order,
the strictly timelike-separated pair of support points and `Im ⟨f̃, g̃⟩ > 0` are
proved in `exists_disjoint_timelike_noncommuting` and deliberately dropped here. -/
theorem freeScalar_noncommuting_of_disjoint_timelike (m : ℝ) (hm : 0 < m) :
    ∃ f g : SchwartzSpace4,
      Disjoint (Function.support (f : Position → ℝ)) (Function.support (g : Position → ℝ)) ∧
      ¬ ∀ Ψ ∈ scalarFPDomain m hm,
        segalFieldFn m hm f (segalFieldFn m hm g Ψ) =
          segalFieldFn m hm g (segalFieldFn m hm f Ψ) := by
  obtain ⟨f, g, -, -, hdisj, -, -, -, hnc⟩ := exists_disjoint_timelike_noncommuting m hm
  exact ⟨f, g, hdisj.mono (subset_tsupport _) (subset_tsupport _), hnc⟩

/-- "Smeared Segal fields commute whenever the supports are disjoint" is false
for the free field on the finite-particle domain: at the level of the smeared
fields, the spacelike clause of locality cannot be weakened to mere
disjointness. Nothing is refuted here about Weyl operators, bounded local
algebras or an HK/LCQFT locality axiom keyed on disjointness (see the module
header). -/
theorem not_forall_disjoint_support_commute (m : ℝ) (hm : 0 < m) :
    ¬ ∀ f g : SchwartzSpace4,
      Disjoint (Function.support (f : Position → ℝ)) (Function.support (g : Position → ℝ)) →
      ∀ Ψ ∈ scalarFPDomain m hm,
        segalFieldFn m hm f (segalFieldFn m hm g Ψ) =
          segalFieldFn m hm g (segalFieldFn m hm f Ψ) := by
  intro h
  obtain ⟨f, g, hdisj, hnc⟩ := freeScalar_noncommuting_of_disjoint_timelike m hm
  exact hnc (h f g hdisj)

/-- The commutator of such a pair is the nonzero scalar `2 i c` on every
finite-particle state, with `c = Im ⟨f̃, g̃⟩ > 0`. -/
theorem exists_disjoint_commutator_eq_pos_smul (m : ℝ) (hm : 0 < m) :
    ∃ f g : SchwartzSpace4,
      Disjoint (tsupport (f : Position → ℝ)) (tsupport (g : Position → ℝ)) ∧
      ∃ c : ℝ, 0 < c ∧ ∀ Ψ ∈ scalarFPDomain m hm,
        segalFieldFn m hm f (segalFieldFn m hm g Ψ) -
          segalFieldFn m hm g (segalFieldFn m hm f Ψ) =
        ((2 : ℂ) * Complex.I * (c : ℂ)) • Ψ := by
  obtain ⟨f, g, -, -, hdisj, -, -, him, -⟩ := exists_disjoint_timelike_noncommuting m hm
  exact ⟨f, g, hdisj, _, him, fun Ψ hΨ => segalFieldFn_commutator_eq_two_I_im_smul m hm f g hΨ⟩

#check @exists_timeKernel_pos
#check @exists_timeKernel_neg
#check @not_forall_exists_timeKernel_pos
#check @correlation_productTest
#check @distribution_correlation_productTest
#check @im_inner_pos_of_window
#check @exists_disjoint_timelike_noncommuting
#check @freeScalar_noncommuting_of_disjoint_timelike
#check @not_forall_disjoint_support_commute

/-- Instantiation at mass one. -/
example : ∃ f g : SchwartzSpace4,
    Disjoint (Function.support (f : Position → ℝ)) (Function.support (g : Position → ℝ)) ∧
    ¬ ∀ Ψ ∈ scalarFPDomain 1 one_pos,
      segalFieldFn 1 one_pos f (segalFieldFn 1 one_pos g Ψ) =
        segalFieldFn 1 one_pos g (segalFieldFn 1 one_pos f Ψ) :=
  freeScalar_noncommuting_of_disjoint_timelike 1 one_pos

/-- The concrete spatial autocorrelation is positive at the origin. -/
example : 0 < spaceAutocorrelation 0 := spaceAutocorrelation_pos

/-- A concrete positivity window at mass two. -/
example : ∃ s₀ : ℝ, 0 < s₀ ∧ ∀ τ ∈ Ioo 0 s₀, 0 < timeKernel 2 two_pos τ spaceAutocorrelation :=
  exists_timeKernel_pos 2 two_pos spaceAutocorrelation spaceAutocorrelation_pos

/-- Semantic control for the sign of `K' 0`: the flipped initial velocity
`-2π h(0)` is false for the concrete spatial autocorrelation, by uniqueness of
derivatives against `hasDerivAt_timeKernel_zero`. -/
example (m : ℝ) (hm : 0 < m) :
    ¬ HasDerivAt (fun t : ℝ => timeKernel m hm t spaceAutocorrelation)
      (-(2 * Real.pi * spaceAutocorrelation 0)) 0 := by
  intro hd
  have heq := hd.unique (hasDerivAt_timeKernel_zero m hm spaceAutocorrelation)
  nlinarith [mul_pos Real.pi_pos spaceAutocorrelation_pos]

/-- Semantic control for the premise `0 < h 0`, at mass one: without it the
positivity window fails (`not_forall_exists_timeKernel_pos`). -/
example : ¬ ∀ h : SpatialSchwartz,
    ∃ s₀ : ℝ, 0 < s₀ ∧ ∀ τ ∈ Ioo 0 s₀, 0 < timeKernel 1 one_pos τ h :=
  not_forall_exists_timeKernel_pos 1 one_pos

/-- Concrete geometry at `s₀ = 1`: the early and late tests have disjoint closed supports. -/
example : Disjoint (tsupport (earlyTest one_pos : Position → ℝ))
    (tsupport (lateTest one_pos : Position → ℝ)) :=
  disjoint_tsupport_pair one_pos

/-- Degenerate control: a test always commutes with itself, consistent with
`Im ⟨f̃, f̃⟩ = 0`; non-commutation genuinely needs two different tests. -/
example (m : ℝ) (hm : 0 < m) (f : SchwartzSpace4) :
    (@inner ℂ (OneParticleSpace m hm) _
      (massShellRestriction m hm f) (massShellRestriction m hm f)).im = 0 := by
  rw [← segalFieldFn_commute_iff_im_inner_eq_zero]
  intro Ψ _
  rfl

/-- Cross-check against the in-tree spacelike locality theorem: a non-commuting
disjoint pair cannot be spacelike separated, independently of the explicit
timelike pair above. -/
example (m : ℝ) (hm : 0 < m) : ∃ f g : SchwartzSpace4,
    Disjoint (Function.support (f : Position → ℝ)) (Function.support (g : Position → ℝ)) ∧
    ¬ ∀ x y : Position, f x ≠ 0 → g y ≠ 0 →
      lorentzInner (WithLp.ofLp x - WithLp.ofLp y) (WithLp.ofLp x - WithLp.ofLp y) > 0 := by
  obtain ⟨f, g, -, -, hdisj, -, -, him, -⟩ := exists_disjoint_timelike_noncommuting m hm
  exact ⟨f, g, hdisj.mono (subset_tsupport _) (subset_tsupport _), fun hsep =>
    him.ne' (im_massShell_inner_eq_zero_of_spacelike m hm f g hsep)⟩

assert_pure_kernel spatialCorrelation
assert_pure_kernel spatialCorrelation_apply
assert_pure_kernel productTest
assert_pure_kernel correlation_productTest
assert_pure_kernel spatialSlice_correlation_productTest
assert_pure_kernel distribution_correlation_productTest
assert_pure_kernel exists_timeKernel_pos
assert_pure_kernel exists_timeKernel_neg
assert_pure_kernel not_forall_exists_timeKernel_pos
assert_pure_kernel continuous_timeKernel_apply
assert_pure_kernel timeCorrelation_nonneg
assert_pure_kernel timeCorrelation_eq_zero_of_far
assert_pure_kernel timeCorrelation_pos
assert_pure_kernel spatialCorrelation_bump_pos
assert_pure_kernel tsupport_productFn_subset
assert_pure_kernel spaceAutocorrelation_pos
assert_pure_kernel pairTimeCorrelation_support
assert_pure_kernel pairTimeCorrelation_center_pos
assert_pure_kernel distribution_correlation_pair
assert_pure_kernel continuous_pairTimeCorrelation
assert_pure_kernel im_inner_pos_of_window
assert_pure_kernel im_inner_swap_neg_of_window
assert_pure_kernel disjoint_tsupport_pair
assert_pure_kernel time_lt_of_pair
assert_pure_kernel exists_timelike_pair
assert_pure_kernel exists_disjoint_timelike_noncommuting
assert_pure_kernel freeScalar_noncommuting_of_disjoint_timelike
assert_pure_kernel not_forall_disjoint_support_commute
assert_pure_kernel exists_disjoint_commutator_eq_pos_smul

#print axioms correlation_productTest
#print axioms exists_timeKernel_pos
#print axioms exists_timeKernel_neg
#print axioms not_forall_exists_timeKernel_pos
#print axioms im_inner_pos_of_window
#print axioms exists_disjoint_timelike_noncommuting
#print axioms freeScalar_noncommuting_of_disjoint_timelike
#print axioms not_forall_disjoint_support_commute
#print axioms exists_disjoint_commutator_eq_pos_smul

end PhysProof.FreeScalarTimelikeNoncommutation
