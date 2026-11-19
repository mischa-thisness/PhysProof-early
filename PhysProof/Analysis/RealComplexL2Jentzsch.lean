import PhysProof.Analysis.JentzschSimplicity
import PhysProof.Analysis.ContinuousKernelCompact
import Mathlib.MeasureTheory.Function.L2Space
import Mathlib.MeasureTheory.Function.LpSpace.Basic
import Mathlib.MeasureTheory.Integral.Bochner.ContinuousLinearMap
import Mathlib.Analysis.Normed.Operator.Compact.Basic
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

/-!
# Complexifying Jentzsch: from real `L²` to complex `L²`

`PhysProof.Analysis.jentzsch_uniformGap_of_positivityImproving` (`JentzschSimplicity.lean`) is
stated on REAL `L²(X, μ)`: positivity improvement only makes sense for real functions. The
tree's integral operators also live on COMPLEX `L²` (for example `WilsonTransferL2.transfer`).
This module is the bridge. For an arbitrary measurable space `X` and an arbitrary measure `μ`
it proves that the conclusion of Jentzsch's theorem for a real operator `Tr` (a simple top
eigenvector, the norm, a uniform gap below it) holds verbatim for its complexification `Tc`.

## The plumbing

* `reL2`, `imL2 : Lp ℂ 2 μ →L[ℝ] Lp ℝ 2 μ` and `ofRealL2 : Lp ℝ 2 μ →L[ℝ] Lp ℂ 2 μ` are
  `Complex.reCLM`, `Complex.imCLM` and `Complex.ofRealCLM` composed pointwise
  (`ContinuousLinearMap.compLpL`). Write `ι = ofRealL2 μ`.
* `ofRealL2_add_I_smul`: every `f` is `ι (re f) + i • ι (im f)`; `reL2_ofRealL2_add_I_smul`,
  `imL2_ofRealL2_add_I_smul`: the decomposition is unique.
* `norm_sq_eq_re_add_im`: `‖f‖² = ‖re f‖² + ‖im f‖²`; `norm_ofRealL2`: `ι` is an isometry.
* `inner_ofRealL2`: `⟪ι u, f⟫_ℂ = ⟪u, re f⟫_ℝ + i ⟪u, im f⟫_ℝ`.

## The complexification

* `IsComplexificationOf Tc Tr : Prop` means `Tc (ι u) = ι (Tr u)` for every real `u`.
* `complexify μ Tr`, `f ↦ ι (Tr (re f)) + i • ι (Tr (im f))`, is a complexification of every
  bounded real `Tr` (`isComplexificationOf_complexify`), and it is the only one
  (`IsComplexificationOf.eq_complexify`, `IsComplexificationOf.unique`).
* `IsComplexificationOf.norm_eq` (also `norm_eq_of_isComplexificationOf`): `‖Tc‖ = ‖Tr‖`.
  This needs no self-adjointness: `‖Tc f‖² = ‖Tr (re f)‖² + ‖Tr (im f)‖²`.
* `IsComplexificationOf.apply_eq_smul_iff`: for real `r`, `Tc w = r • w` iff `Tr (re w) = r • re w`
  and `Tr (im w) = r • im w`.
* `IsComplexificationOf.isCompactOperator` and `IsComplexificationOf.inner_apply_left`: a compact
  (resp. symmetric) `Tr` has a compact (resp. symmetric) complexification.
* `complexified_topEigenspace_simple`: if every real eigenvector of `Tr` for `‖Tr‖` is a real
  multiple of `v₀`, every complex eigenvector of `Tc` for `‖Tc‖` is a complex multiple of `ι v₀`.
* `complexified_uniformGap`: if `‖Tr w‖ ≤ δ ‖w‖` for every real `w ⊥ v₀`, then
  `‖Tc w‖ ≤ δ ‖w‖` for every complex `w` with `⟪ι v₀, w⟫_ℂ = 0`. No sign condition on `δ` is
  needed.
* `complexified_jentzsch_uniformGap`: the composite. For compact, self-adjoint, nonzero,
  positivity-improving `Tr` and ANY complexification `Tc` of it, there is a unit,
  a.e. strictly positive real `v₀` with `‖Tc‖ = ‖Tr‖`, `Tc (ι v₀) = ‖Tc‖ • ι v₀`, the complex
  eigenspace of `‖Tc‖` equal to `ℂ · ι v₀`, and some `0 ≤ δ < ‖Tc‖` bounding `Tc` on
  `(ι v₀)ᗮ`. It consumes exactly the conclusion of
  `jentzsch_uniformGap_of_positivityImproving`.

Eigenvalue equations on complex `L²` are written with the complex scalar `(‖Tc‖ : ℂ)`. The
action of `ℝ` on `Lp ℂ 2 μ` that instance search finds for `r • f` is the one `reL2` is linear
for (`reL2_real_smul` is `map_smul` with no conversion), and it agrees with the action of
`(r : ℂ)` by `rfl` (`real_smul_eq_ofReal_smul`). So the restricted-scalars diamond flagged for
this item does not split these structures, and no statement here depends on it. No real inner
product on complex `L²` is used: orthogonality is always `⟪·, ·⟫_ℂ`.

## Integral operators with a real kernel

On a compact Hausdorff space with a finite Borel measure (`ContinuousKernelCompact`):

* `kernelOperator_ofReal_isComplexificationOf`: if `Kc p = (K p : ℂ)` for every `p`, the
  complex integral operator of `Kc` is the complexification of the real one of `K`.
  `ofRealKernel K` is such a `Kc`; `isComplexificationOf_of_coeFn` states the same for any
  two bounded operators with these integral actions, however they were constructed.
* `kernelOperator_ofReal_jentzsch_uniformGap`: with `X` also second countable, a symmetric real
  continuous kernel whose real operator is nonzero and positivity-improving gives the complex
  operator of `Kc` the full complexified Jentzsch conclusion. Compactness and symmetry are
  discharged by `kernelOperator_isCompactOperator` and `kernelOperator_isSymmetric`;
  positivity improvement and `T ≠ 0` stay hypotheses (they depend on the kernel).

## Controls (`RealComplexL2.Controls`)

* Positive: the two-point kernel `[[2,1],[1,2]]` of `JentzschControls`, complexified, meets
  every hypothesis of the composite (`twoPoint_complexified_jentzsch`); the constant kernel
  `1` on `[0, 1]` with Lebesgue measure is positivity-improving
  (`constKernel_isPositivityImproving`), so the kernel composite applies unconditionally on an
  infinite-dimensional space (`unitInterval_constKernel_complexJentzsch`, a rank-one toy).
* Negative, each refuted in the kernel:
  - the naive variant "complex top eigenvectors are REAL multiples of `ι v₀`" is false:
    `i • ι v₀` is a top eigenvector and not a real multiple (`I_smul_topEigenvector`, and
    `twoPoint_not_real_multiples` on two points);
  - dropping orthogonality from the complex gap is false (`uniformGap_needs_orthogonality`,
    `twoPoint_uniformGap_needs_orthogonality`);
  - the predicate is not vacuous: `i • id` is the complexification of no real operator on a
    nonzero space (`not_isComplexificationOf_I_smul_id`), and without the predicate the norms
    differ (`twoPoint_norm_needs_predicate`: `‖0‖ ≠ ‖[[2,1],[1,2]]‖`);
  - the kernel hypothesis `Kc p = (K p : ℂ)` cannot be dropped
    (`unitInterval_kernel_needs_ofReal`: the zero kernel does not complexify the kernel `1`).

## What is not proved

* No physical operator is instantiated here. The Wilson glued-kernel corollaries are
  compositions left to integration: `WilsonTransferL2Compact.transfer_eq_kernelOperator`
  identifies the complex `WilsonTransferL2.transfer` with the integral operator of
  `kernelCMComplex`, whose values are `(kernel : ℂ)` of the real `kernelCM`, so
  `kernelOperator_ofReal_isComplexificationOf _ _ _ fun _ => rfl` applies; the real side is
  `WilsonTransferL2Real.realTransfer` via `eq_realTransfer_of_coeFn`. Those modules are in
  the `Physics` layer and are not imported by this `Analysis` module.
* Positivity improvement and `T ≠ 0` of a real kernel operator are not derived here from the
  kernel, except for the constant kernel in the controls.
* Nothing about the spectrum of `Tc` beyond the top eigenvalue and the norm bound on
  `(ι v₀)ᗮ`; in particular nothing about square roots or the continuous functional calculus.
  The size of the gap `‖Tc‖ - δ` is not estimated: it is inherited unchanged from the real
  theorem, which does not estimate it either.
* Nothing here asserts a Yang-Mills or Wilson mass gap: this is operator theory on one
  measure space.

## References

* M. Reed and B. Simon, *Methods of Modern Mathematical Physics IV*, Thm XIII.43-44
  (Jentzsch / Perron-Frobenius on `L²`).
* The complexification of a real Hilbert space and of a bounded real operator, with
  `‖T_ℂ‖ = ‖T‖`, is textbook material; the norm identity is proved here directly from
  `‖f‖² = ‖re f‖² + ‖im f‖²`, so no external statement is relied on.
-/

noncomputable section

open MeasureTheory
open scoped InnerProductSpace ENNReal

namespace PhysProof.Analysis.RealComplexL2

variable {X : Type*} [MeasurableSpace X]

/-! ### Real and imaginary parts, and the inclusion -/

section Plumbing

variable (μ : Measure X)

/-- The real part of a complex `L²` class, `f ↦ (x ↦ (f x).re)`, as a bounded `ℝ`-linear map. -/
def reL2 : Lp ℂ 2 μ →L[ℝ] Lp ℝ 2 μ := Complex.reCLM.compLpL 2 μ

/-- The imaginary part of a complex `L²` class, as a bounded `ℝ`-linear map. -/
def imL2 : Lp ℂ 2 μ →L[ℝ] Lp ℝ 2 μ := Complex.imCLM.compLpL 2 μ

/-- The inclusion `ι : u ↦ (x ↦ (u x : ℂ))` of real `L²` into complex `L²`, `ℝ`-linear. -/
def ofRealL2 : Lp ℝ 2 μ →L[ℝ] Lp ℂ 2 μ := Complex.ofRealCLM.compLpL 2 μ

variable {μ}

theorem coeFn_reL2 (f : Lp ℂ 2 μ) : reL2 μ f =ᵐ[μ] fun x => (f x).re :=
  Complex.reCLM.coeFn_compLpL f

theorem coeFn_imL2 (f : Lp ℂ 2 μ) : imL2 μ f =ᵐ[μ] fun x => (f x).im :=
  Complex.imCLM.coeFn_compLpL f

theorem coeFn_ofRealL2 (u : Lp ℝ 2 μ) : ofRealL2 μ u =ᵐ[μ] fun x => ((u x : ℝ) : ℂ) :=
  Complex.ofRealCLM.coeFn_compLpL u

/-- The two actions of a real scalar on complex `L²` agree definitionally: the one instance
search finds for `r • f`, and multiplication by `(r : ℂ)`. -/
theorem real_smul_eq_ofReal_smul (r : ℝ) (f : Lp ℂ 2 μ) : r • f = (r : ℂ) • f := rfl

/-- The real action found by instance search for `r • f` is the one `reL2` is linear for:
this is `map_smul` with no conversion. -/
theorem reL2_real_smul (r : ℝ) (f : Lp ℂ 2 μ) : reL2 μ (r • f) = r • reL2 μ f :=
  map_smul (reL2 μ) r f

theorem reL2_ofRealL2_add_I_smul (a b : Lp ℝ 2 μ) :
    reL2 μ (ofRealL2 μ a + Complex.I • ofRealL2 μ b) = a := by
  apply Lp.ext
  filter_upwards [coeFn_reL2 (ofRealL2 μ a + Complex.I • ofRealL2 μ b),
    Lp.coeFn_add (ofRealL2 μ a) (Complex.I • ofRealL2 μ b),
    Lp.coeFn_smul Complex.I (ofRealL2 μ b), coeFn_ofRealL2 a, coeFn_ofRealL2 b]
    with x h1 h2 h3 h4 h5
  rw [h1, h2, Pi.add_apply, h3, Pi.smul_apply, h4, h5, smul_eq_mul]
  simp

theorem imL2_ofRealL2_add_I_smul (a b : Lp ℝ 2 μ) :
    imL2 μ (ofRealL2 μ a + Complex.I • ofRealL2 μ b) = b := by
  apply Lp.ext
  filter_upwards [coeFn_imL2 (ofRealL2 μ a + Complex.I • ofRealL2 μ b),
    Lp.coeFn_add (ofRealL2 μ a) (Complex.I • ofRealL2 μ b),
    Lp.coeFn_smul Complex.I (ofRealL2 μ b), coeFn_ofRealL2 a, coeFn_ofRealL2 b]
    with x h1 h2 h3 h4 h5
  rw [h1, h2, Pi.add_apply, h3, Pi.smul_apply, h4, h5, smul_eq_mul]
  simp

/-- Every complex `L²` class is `ι (re f) + i • ι (im f)`. -/
theorem ofRealL2_add_I_smul (f : Lp ℂ 2 μ) :
    ofRealL2 μ (reL2 μ f) + Complex.I • ofRealL2 μ (imL2 μ f) = f := by
  apply Lp.ext
  filter_upwards [Lp.coeFn_add (ofRealL2 μ (reL2 μ f)) (Complex.I • ofRealL2 μ (imL2 μ f)),
    Lp.coeFn_smul Complex.I (ofRealL2 μ (imL2 μ f)), coeFn_ofRealL2 (reL2 μ f),
    coeFn_ofRealL2 (imL2 μ f), coeFn_reL2 f, coeFn_imL2 f] with x h1 h2 h3 h4 h5 h6
  rw [h1, Pi.add_apply, h2, Pi.smul_apply, h3, h4, h5, h6, smul_eq_mul, mul_comm]
  exact Complex.re_add_im (f x)

theorem reL2_ofRealL2 (u : Lp ℝ 2 μ) : reL2 μ (ofRealL2 μ u) = u := by
  simpa using reL2_ofRealL2_add_I_smul u 0

theorem imL2_ofRealL2 (u : Lp ℝ 2 μ) : imL2 μ (ofRealL2 μ u) = 0 := by
  simpa using imL2_ofRealL2_add_I_smul u 0

theorem imL2_I_smul_ofRealL2 (u : Lp ℝ 2 μ) : imL2 μ (Complex.I • ofRealL2 μ u) = u := by
  simpa using imL2_ofRealL2_add_I_smul 0 u

theorem ofRealL2_injective : Function.Injective (ofRealL2 μ) := fun u v h => by
  rw [← reL2_ofRealL2 u, h, reL2_ofRealL2]

/-- `ι (c • u) = (c : ℂ) • ι u`, with the complex scalar on the right. -/
theorem ofRealL2_smul (c : ℝ) (u : Lp ℝ 2 μ) :
    ofRealL2 μ (c • u) = (c : ℂ) • ofRealL2 μ u := by
  apply Lp.ext
  filter_upwards [coeFn_ofRealL2 (c • u), Lp.coeFn_smul c u,
    Lp.coeFn_smul (c : ℂ) (ofRealL2 μ u), coeFn_ofRealL2 u] with x h1 h2 h3 h4
  rw [h1, h3, h2, Pi.smul_apply, Pi.smul_apply, h4, smul_eq_mul, smul_eq_mul]
  push_cast
  rfl

theorem reL2_ofReal_smul (r : ℝ) (f : Lp ℂ 2 μ) : reL2 μ ((r : ℂ) • f) = r • reL2 μ f := by
  apply Lp.ext
  filter_upwards [coeFn_reL2 ((r : ℂ) • f), Lp.coeFn_smul (r : ℂ) f, Lp.coeFn_smul r (reL2 μ f),
    coeFn_reL2 f] with x h1 h2 h3 h4
  rw [h1, h2, h3, Pi.smul_apply, Pi.smul_apply, h4, smul_eq_mul, smul_eq_mul]
  simp

theorem imL2_ofReal_smul (r : ℝ) (f : Lp ℂ 2 μ) : imL2 μ ((r : ℂ) • f) = r • imL2 μ f := by
  apply Lp.ext
  filter_upwards [coeFn_imL2 ((r : ℂ) • f), Lp.coeFn_smul (r : ℂ) f, Lp.coeFn_smul r (imL2 μ f),
    coeFn_imL2 f] with x h1 h2 h3 h4
  rw [h1, h2, h3, Pi.smul_apply, Pi.smul_apply, h4, smul_eq_mul, smul_eq_mul]
  simp

/-- Real part of a complex multiple: `re (c f) = (re c) (re f) - (im c) (im f)`. -/
theorem reL2_smul (c : ℂ) (f : Lp ℂ 2 μ) :
    reL2 μ (c • f) = c.re • reL2 μ f - c.im • imL2 μ f := by
  apply Lp.ext
  filter_upwards [coeFn_reL2 (c • f), Lp.coeFn_smul c f, Lp.coeFn_sub (c.re • reL2 μ f)
    (c.im • imL2 μ f), Lp.coeFn_smul c.re (reL2 μ f), Lp.coeFn_smul c.im (imL2 μ f),
    coeFn_reL2 f, coeFn_imL2 f] with x h1 h2 h3 h4 h5 h6 h7
  rw [h1, h2, h3, Pi.sub_apply, h4, h5, Pi.smul_apply, Pi.smul_apply, Pi.smul_apply, h6, h7,
    smul_eq_mul, smul_eq_mul, smul_eq_mul, Complex.mul_re]

/-- Imaginary part of a complex multiple: `im (c f) = (im c) (re f) + (re c) (im f)`. -/
theorem imL2_smul (c : ℂ) (f : Lp ℂ 2 μ) :
    imL2 μ (c • f) = c.im • reL2 μ f + c.re • imL2 μ f := by
  apply Lp.ext
  filter_upwards [coeFn_imL2 (c • f), Lp.coeFn_smul c f, Lp.coeFn_add (c.im • reL2 μ f)
    (c.re • imL2 μ f), Lp.coeFn_smul c.im (reL2 μ f), Lp.coeFn_smul c.re (imL2 μ f),
    coeFn_reL2 f, coeFn_imL2 f] with x h1 h2 h3 h4 h5 h6 h7
  rw [h1, h2, h3, Pi.add_apply, h4, h5, Pi.smul_apply, Pi.smul_apply, Pi.smul_apply, h6, h7,
    smul_eq_mul, smul_eq_mul, smul_eq_mul, Complex.mul_im]
  ring

/-- **Pythagoras for real and imaginary parts**: `‖f‖² = ‖re f‖² + ‖im f‖²` in `L²`. -/
theorem norm_sq_eq_re_add_im (f : Lp ℂ 2 μ) :
    ‖f‖ ^ 2 = ‖reL2 μ f‖ ^ 2 + ‖imL2 μ f‖ ^ 2 := by
  have hc : ‖f‖ ^ 2 = ∫ x, RCLike.re ⟪f x, f x⟫_ℂ ∂μ := by
    rw [@norm_sq_eq_re_inner ℂ, L2.inner_def, integral_re (L2.integrable_inner f f)]
  have hr : ‖reL2 μ f‖ ^ 2 = ∫ x, ⟪(reL2 μ f) x, (reL2 μ f) x⟫_ℝ ∂μ := by
    rw [← real_inner_self_eq_norm_sq, L2.inner_def]
  have hi : ‖imL2 μ f‖ ^ 2 = ∫ x, ⟪(imL2 μ f) x, (imL2 μ f) x⟫_ℝ ∂μ := by
    rw [← real_inner_self_eq_norm_sq, L2.inner_def]
  rw [hc, hr, hi, ← integral_add (L2.integrable_inner _ _) (L2.integrable_inner _ _)]
  apply integral_congr_ae
  filter_upwards [coeFn_reL2 f, coeFn_imL2 f] with x h1 h2
  rw [h1, h2]
  rw [real_inner_self_eq_norm_sq, real_inner_self_eq_norm_sq, inner_self_eq_norm_sq (𝕜 := ℂ),
    Complex.sq_norm, Complex.normSq_apply, Real.norm_eq_abs, Real.norm_eq_abs, sq_abs, sq_abs]
  ring

theorem norm_ofRealL2_add_I_smul_sq (a b : Lp ℝ 2 μ) :
    ‖ofRealL2 μ a + Complex.I • ofRealL2 μ b‖ ^ 2 = ‖a‖ ^ 2 + ‖b‖ ^ 2 := by
  rw [norm_sq_eq_re_add_im, reL2_ofRealL2_add_I_smul, imL2_ofRealL2_add_I_smul]

/-- The inclusion of real `L²` into complex `L²` is an isometry. -/
theorem norm_ofRealL2 (u : Lp ℝ 2 μ) : ‖ofRealL2 μ u‖ = ‖u‖ := by
  have h := norm_sq_eq_re_add_im (ofRealL2 μ u)
  rw [reL2_ofRealL2, imL2_ofRealL2, norm_zero] at h
  nlinarith [norm_nonneg (ofRealL2 μ u), norm_nonneg u, sq_nonneg (‖ofRealL2 μ u‖ - ‖u‖),
    sq_nonneg (‖ofRealL2 μ u‖ + ‖u‖)]

/-- **Pairing with a real vector**: `⟪ι u, f⟫_ℂ = ⟪u, re f⟫_ℝ + i ⟪u, im f⟫_ℝ`. -/
theorem inner_ofRealL2 (u : Lp ℝ 2 μ) (f : Lp ℂ 2 μ) :
    ⟪ofRealL2 μ u, f⟫_ℂ =
      ((⟪u, reL2 μ f⟫_ℝ : ℝ) : ℂ) + Complex.I * ((⟪u, imL2 μ f⟫_ℝ : ℝ) : ℂ) := by
  rw [L2.inner_def, L2.inner_def, L2.inner_def, ← integral_complex_ofReal,
    ← integral_complex_ofReal, ← integral_const_mul,
    ← integral_add (L2.integrable_inner _ _).ofReal
      ((L2.integrable_inner _ _).ofReal.const_mul _)]
  apply integral_congr_ae
  filter_upwards [coeFn_ofRealL2 u, coeFn_reL2 f, coeFn_imL2 f] with x h1 h2 h3
  rw [h1, h2, h3]
  apply Complex.ext <;> simp [RCLike.inner_apply]

/-- Orthogonality to a real vector splits into two real orthogonality conditions. -/
theorem inner_ofRealL2_eq_zero_iff (u : Lp ℝ 2 μ) (f : Lp ℂ 2 μ) :
    ⟪ofRealL2 μ u, f⟫_ℂ = 0 ↔ ⟪u, reL2 μ f⟫_ℝ = 0 ∧ ⟪u, imL2 μ f⟫_ℝ = 0 := by
  rw [inner_ofRealL2]
  constructor
  · intro h
    exact ⟨by simpa using congrArg Complex.re h, by simpa using congrArg Complex.im h⟩
  · rintro ⟨h1, h2⟩
    rw [h1, h2]
    simp

end Plumbing

/-! ### The complexification of a real operator -/

variable {μ : Measure X}

/-- `Tc` is the complexification of `Tr`: `Tc (ι u) = ι (Tr u)` for every real `u`. Since
`Tc` is `ℂ`-linear and `ι (re f) + i • ι (im f) = f`, this determines `Tc`
(`IsComplexificationOf.eq_complexify`). -/
def IsComplexificationOf (Tc : Lp ℂ 2 μ →L[ℂ] Lp ℂ 2 μ) (Tr : Lp ℝ 2 μ →L[ℝ] Lp ℝ 2 μ) :
    Prop :=
  ∀ u : Lp ℝ 2 μ, Tc (ofRealL2 μ u) = ofRealL2 μ (Tr u)

namespace IsComplexificationOf

variable {Tc : Lp ℂ 2 μ →L[ℂ] Lp ℂ 2 μ} {Tr : Lp ℝ 2 μ →L[ℝ] Lp ℝ 2 μ}

/-- `Tc f = ι (Tr (re f)) + i • ι (Tr (im f))`. -/
theorem apply_eq (h : IsComplexificationOf Tc Tr) (f : Lp ℂ 2 μ) :
    Tc f = ofRealL2 μ (Tr (reL2 μ f)) + Complex.I • ofRealL2 μ (Tr (imL2 μ f)) := by
  conv_lhs => rw [← ofRealL2_add_I_smul f]
  rw [map_add, map_smul, h, h]

theorem reL2_apply (h : IsComplexificationOf Tc Tr) (f : Lp ℂ 2 μ) :
    reL2 μ (Tc f) = Tr (reL2 μ f) := by
  rw [h.apply_eq, reL2_ofRealL2_add_I_smul]

theorem imL2_apply (h : IsComplexificationOf Tc Tr) (f : Lp ℂ 2 μ) :
    imL2 μ (Tc f) = Tr (imL2 μ f) := by
  rw [h.apply_eq, imL2_ofRealL2_add_I_smul]

theorem norm_apply_sq (h : IsComplexificationOf Tc Tr) (f : Lp ℂ 2 μ) :
    ‖Tc f‖ ^ 2 = ‖Tr (reL2 μ f)‖ ^ 2 + ‖Tr (imL2 μ f)‖ ^ 2 := by
  rw [norm_sq_eq_re_add_im, h.reL2_apply, h.imL2_apply]

/-- A bound `‖Tr w‖ ≤ δ ‖w‖` on the real and imaginary parts of `f` gives `‖Tc f‖ ≤ δ ‖f‖`.
No sign condition on `δ`: for `δ < 0` the two hypotheses force `re f = im f = 0`. -/
theorem norm_apply_le (h : IsComplexificationOf Tc Tr) {δ : ℝ} (f : Lp ℂ 2 μ)
    (hre : ‖Tr (reL2 μ f)‖ ≤ δ * ‖reL2 μ f‖) (him : ‖Tr (imL2 μ f)‖ ≤ δ * ‖imL2 μ f‖) :
    ‖Tc f‖ ≤ δ * ‖f‖ := by
  have h1 := h.norm_apply_sq f
  have h2 := norm_sq_eq_re_add_im f
  have p0 := norm_nonneg (Tr (reL2 μ f))
  have q0 := norm_nonneg (Tr (imL2 μ f))
  have s0 := norm_nonneg (reL2 μ f)
  have t0 := norm_nonneg (imL2 μ f)
  have x0 := norm_nonneg (Tc f)
  have y0 := norm_nonneg f
  rcases le_or_gt 0 δ with hδ | hδ
  · have hsq : ‖Tc f‖ ^ 2 ≤ (δ * ‖f‖) ^ 2 := by
      rw [h1, mul_pow, h2, mul_add, ← mul_pow, ← mul_pow]
      exact add_le_add (pow_le_pow_left₀ p0 hre 2) (pow_le_pow_left₀ q0 him 2)
    nlinarith [mul_nonneg hδ y0]
  · have hs : ‖reL2 μ f‖ = 0 := by nlinarith
    have ht : ‖imL2 μ f‖ = 0 := by nlinarith
    have hp : ‖Tr (reL2 μ f)‖ = 0 := by nlinarith
    have hq : ‖Tr (imL2 μ f)‖ = 0 := by nlinarith
    rw [hs, ht] at h2
    rw [hp, hq] at h1
    have hx : ‖Tc f‖ = 0 := by nlinarith
    have hy : ‖f‖ = 0 := by nlinarith
    rw [hx, hy, mul_zero]

/-- **The complexification has the same operator norm**, `‖Tc‖ = ‖Tr‖`. No self-adjointness
or positivity is assumed. -/
theorem norm_eq (h : IsComplexificationOf Tc Tr) : ‖Tc‖ = ‖Tr‖ := by
  apply le_antisymm
  · exact ContinuousLinearMap.opNorm_le_bound _ (norm_nonneg _) fun f =>
      h.norm_apply_le f (Tr.le_opNorm _) (Tr.le_opNorm _)
  · refine ContinuousLinearMap.opNorm_le_bound _ (norm_nonneg _) fun u => ?_
    calc ‖Tr u‖ = ‖Tc (ofRealL2 μ u)‖ := by rw [h, norm_ofRealL2]
      _ ≤ ‖Tc‖ * ‖ofRealL2 μ u‖ := Tc.le_opNorm _
      _ = ‖Tc‖ * ‖u‖ := by rw [norm_ofRealL2]

/-- For a real scalar `r`, `w` is an eigenvector of `Tc` for `r` iff its real and imaginary
parts are eigenvectors of `Tr` for `r` (or zero). -/
theorem apply_eq_smul_iff (h : IsComplexificationOf Tc Tr) (r : ℝ) (w : Lp ℂ 2 μ) :
    Tc w = (r : ℂ) • w ↔
      Tr (reL2 μ w) = r • reL2 μ w ∧ Tr (imL2 μ w) = r • imL2 μ w := by
  constructor
  · intro hw
    exact ⟨by rw [← h.reL2_apply, hw, reL2_ofReal_smul],
      by rw [← h.imL2_apply, hw, imL2_ofReal_smul]⟩
  · rintro ⟨h1, h2⟩
    rw [h.apply_eq, h1, h2, ofRealL2_smul, ofRealL2_smul, smul_comm Complex.I, ← smul_add,
      ofRealL2_add_I_smul]

theorem apply_ofRealL2_eq_smul_iff (h : IsComplexificationOf Tc Tr) (r : ℝ) (v : Lp ℝ 2 μ) :
    Tc (ofRealL2 μ v) = (r : ℂ) • ofRealL2 μ v ↔ Tr v = r • v := by
  rw [h, ← ofRealL2_smul]
  exact ofRealL2_injective.eq_iff

/-- A compact real operator has a compact complexification. -/
theorem isCompactOperator (h : IsComplexificationOf Tc Tr) (hTr : IsCompactOperator Tr) :
    IsCompactOperator Tc := by
  have hfun : (Tc : Lp ℂ 2 μ → Lp ℂ 2 μ) =
      (fun f => ofRealL2 μ (Tr (reL2 μ f))) +
        Complex.I • (fun f => ofRealL2 μ (Tr (imL2 μ f))) := by
    funext f
    rw [h.apply_eq]
    rfl
  rw [hfun]
  exact ((hTr.comp_clm (reL2 μ)).clm_comp (ofRealL2 μ)).add
    (((hTr.comp_clm (imL2 μ)).clm_comp (ofRealL2 μ)).smul Complex.I)

/-- A symmetric real operator has a symmetric complexification. -/
theorem inner_apply_left (h : IsComplexificationOf Tc Tr)
    (hsa : ∀ f g : Lp ℝ 2 μ, ⟪Tr f, g⟫_ℝ = ⟪f, Tr g⟫_ℝ) (f g : Lp ℂ 2 μ) :
    ⟪Tc f, g⟫_ℂ = ⟪f, Tc g⟫_ℂ := by
  have hf := ofRealL2_add_I_smul f
  rw [h.apply_eq f]
  conv_rhs => rw [← hf]
  simp only [inner_add_left, inner_smul_left, inner_ofRealL2, Complex.conj_I, h.reL2_apply,
    h.imL2_apply, hsa]

end IsComplexificationOf

/-! ### Existence and uniqueness of the complexification -/

variable (μ) in
/-- The complexification as a `ℂ`-linear map (before the bound). -/
def complexifyₗ (Tr : Lp ℝ 2 μ →L[ℝ] Lp ℝ 2 μ) : Lp ℂ 2 μ →ₗ[ℂ] Lp ℂ 2 μ where
  toFun f := ofRealL2 μ (Tr (reL2 μ f)) + Complex.I • ofRealL2 μ (Tr (imL2 μ f))
  map_add' f g := by
    simp only [map_add, smul_add]
    abel
  map_smul' c f := by
    rw [RingHom.id_apply, reL2_smul, imL2_smul, map_sub Tr, map_add Tr, map_smul Tr, map_smul Tr,
      map_smul Tr, map_smul Tr, map_sub (ofRealL2 μ), map_add (ofRealL2 μ), ofRealL2_smul,
      ofRealL2_smul, ofRealL2_smul, ofRealL2_smul]
    conv_rhs => rw [← Complex.re_add_im c]
    match_scalars <;> first | ring1 | linear_combination (-(c.im : ℂ)) * Complex.I_sq

variable (μ) in
/-- **The complexification** `f ↦ ι (Tr (re f)) + i • ι (Tr (im f))` of a bounded real
operator, with the bound `‖complexify μ Tr f‖ ≤ ‖Tr‖ ‖f‖`. -/
def complexify (Tr : Lp ℝ 2 μ →L[ℝ] Lp ℝ 2 μ) : Lp ℂ 2 μ →L[ℂ] Lp ℂ 2 μ :=
  (complexifyₗ μ Tr).mkContinuous ‖Tr‖ fun f => by
    change ‖ofRealL2 μ (Tr (reL2 μ f)) + Complex.I • ofRealL2 μ (Tr (imL2 μ f))‖ ≤ ‖Tr‖ * ‖f‖
    have h1 := norm_ofRealL2_add_I_smul_sq (Tr (reL2 μ f)) (Tr (imL2 μ f))
    have h2 := norm_sq_eq_re_add_im f
    have hsq : ‖ofRealL2 μ (Tr (reL2 μ f)) + Complex.I • ofRealL2 μ (Tr (imL2 μ f))‖ ^ 2 ≤
        (‖Tr‖ * ‖f‖) ^ 2 := by
      rw [h1, mul_pow, h2, mul_add, ← mul_pow, ← mul_pow]
      exact add_le_add (pow_le_pow_left₀ (norm_nonneg _) (Tr.le_opNorm _) 2)
        (pow_le_pow_left₀ (norm_nonneg _) (Tr.le_opNorm _) 2)
    exact le_of_pow_le_pow_left₀ two_ne_zero (by positivity) hsq

theorem complexify_apply (Tr : Lp ℝ 2 μ →L[ℝ] Lp ℝ 2 μ) (f : Lp ℂ 2 μ) :
    complexify μ Tr f = ofRealL2 μ (Tr (reL2 μ f)) + Complex.I • ofRealL2 μ (Tr (imL2 μ f)) :=
  rfl

/-- **Existence**: every bounded real operator has a complexification. -/
theorem isComplexificationOf_complexify (Tr : Lp ℝ 2 μ →L[ℝ] Lp ℝ 2 μ) :
    IsComplexificationOf (complexify μ Tr) Tr := fun u => by
  rw [complexify_apply, reL2_ofRealL2, imL2_ofRealL2, map_zero, map_zero, smul_zero, add_zero]

namespace IsComplexificationOf

variable {Tc : Lp ℂ 2 μ →L[ℂ] Lp ℂ 2 μ} {Tr : Lp ℝ 2 μ →L[ℝ] Lp ℝ 2 μ}

/-- **Uniqueness**: a complexification of `Tr` is `complexify μ Tr`. -/
theorem eq_complexify (h : IsComplexificationOf Tc Tr) : Tc = complexify μ Tr := by
  ext1 f
  rw [h.apply_eq, complexify_apply]

theorem unique {Tc' : Lp ℂ 2 μ →L[ℂ] Lp ℂ 2 μ} (h : IsComplexificationOf Tc Tr)
    (h' : IsComplexificationOf Tc' Tr) : Tc = Tc' := by
  rw [h.eq_complexify, h'.eq_complexify]

end IsComplexificationOf

/-! ### Transfer of Jentzsch's conclusion -/

/-- **The complexification preserves the operator norm**, `‖Tc‖ = ‖Tr‖`. -/
theorem norm_eq_of_isComplexificationOf {Tc : Lp ℂ 2 μ →L[ℂ] Lp ℂ 2 μ}
    {Tr : Lp ℝ 2 μ →L[ℝ] Lp ℝ 2 μ} (h : IsComplexificationOf Tc Tr) : ‖Tc‖ = ‖Tr‖ :=
  h.norm_eq

/-- **Simplicity of the top eigenvalue survives complexification.** If every real eigenvector of
`Tr` for `‖Tr‖` is a real multiple of `v₀`, then every complex eigenvector of `Tc` for
`‖Tc‖` is a complex multiple of `ι v₀`. The real hypothesis is what
`IsPositivityImproving.topEigenspace_simple` provides; it is not assumed in complex form. -/
theorem complexified_topEigenspace_simple {Tc : Lp ℂ 2 μ →L[ℂ] Lp ℂ 2 μ}
    {Tr : Lp ℝ 2 μ →L[ℝ] Lp ℝ 2 μ} (h : IsComplexificationOf Tc Tr) {v₀ : Lp ℝ 2 μ}
    (hsimple : ∀ w : Lp ℝ 2 μ, Tr w = ‖Tr‖ • w → ∃ c : ℝ, w = c • v₀)
    (w : Lp ℂ 2 μ) (hw : Tc w = (‖Tc‖ : ℂ) • w) : ∃ c : ℂ, w = c • ofRealL2 μ v₀ := by
  rw [h.norm_eq] at hw
  obtain ⟨hre, him⟩ := (h.apply_eq_smul_iff _ w).1 hw
  obtain ⟨a, ha⟩ := hsimple _ hre
  obtain ⟨b, hb⟩ := hsimple _ him
  refine ⟨(a : ℂ) + (b : ℂ) * Complex.I, ?_⟩
  conv_lhs => rw [← ofRealL2_add_I_smul w]
  rw [ha, hb, ofRealL2_smul, ofRealL2_smul, smul_smul, ← add_smul]
  congr 1
  ring

/-- **The uniform gap survives complexification.** If `‖Tr w‖ ≤ δ ‖w‖` for every real
`w ⊥ v₀`, then `‖Tc w‖ ≤ δ ‖w‖` for every complex `w` with `⟪ι v₀, w⟫_ℂ = 0`, with the same
`δ`. -/
theorem complexified_uniformGap {Tc : Lp ℂ 2 μ →L[ℂ] Lp ℂ 2 μ}
    {Tr : Lp ℝ 2 μ →L[ℝ] Lp ℝ 2 μ} (h : IsComplexificationOf Tc Tr) {v₀ : Lp ℝ 2 μ} {δ : ℝ}
    (hgap : ∀ w : Lp ℝ 2 μ, ⟪v₀, w⟫_ℝ = 0 → ‖Tr w‖ ≤ δ * ‖w‖)
    (w : Lp ℂ 2 μ) (hw : ⟪ofRealL2 μ v₀, w⟫_ℂ = 0) : ‖Tc w‖ ≤ δ * ‖w‖ := by
  obtain ⟨hre, him⟩ := (inner_ofRealL2_eq_zero_iff v₀ w).1 hw
  exact h.norm_apply_le w (hgap _ hre) (hgap _ him)

open PhysProof.Analysis in
/-- **Jentzsch's theorem on complex `L²`, with a uniform gap.**

Let `Tr` be a compact, self-adjoint, nonzero, positivity-improving operator on real
`L²(X, μ)` and `Tc` any complexification of it (one exists and is unique:
`isComplexificationOf_complexify`, `IsComplexificationOf.unique`). Then there is a real `v₀`
with

* `‖v₀‖ = 1`, `v₀ > 0` μ-a.e., and `‖ι v₀‖ = 1`;
* `‖Tc‖ = ‖Tr‖` and `Tc (ι v₀) = ‖Tc‖ • ι v₀`;
* every complex eigenvector of `Tc` for `‖Tc‖` is a complex multiple of `ι v₀`;
* some `δ` with `0 ≤ δ < ‖Tc‖` bounds `‖Tc w‖ ≤ δ ‖w‖` for every `w` with `⟪ι v₀, w⟫_ℂ = 0`.

Everything is obtained from `jentzsch_uniformGap_of_positivityImproving` on the real side. The
size of `‖Tc‖ - δ` is not estimated, and no operator here is shown to satisfy the hypotheses
except in the controls. -/
theorem complexified_jentzsch_uniformGap
    (Tr : Lp ℝ 2 μ →L[ℝ] Lp ℝ 2 μ) (hcompact : IsCompactOperator Tr)
    (hsa : ∀ f g : Lp ℝ 2 μ, ⟪Tr f, g⟫_ℝ = ⟪f, Tr g⟫_ℝ)
    (hnonzero : Tr ≠ 0) (hPI : IsPositivityImproving μ Tr)
    (Tc : Lp ℂ 2 μ →L[ℂ] Lp ℂ 2 μ) (hc : IsComplexificationOf Tc Tr) :
    ∃ v₀ : Lp ℝ 2 μ, ‖v₀‖ = 1 ∧ (∀ᵐ x ∂μ, 0 < v₀ x) ∧
      ‖Tc‖ = ‖Tr‖ ∧ ‖ofRealL2 μ v₀‖ = 1 ∧
      Tc (ofRealL2 μ v₀) = (‖Tc‖ : ℂ) • ofRealL2 μ v₀ ∧
      (∀ w : Lp ℂ 2 μ, Tc w = (‖Tc‖ : ℂ) • w → ∃ c : ℂ, w = c • ofRealL2 μ v₀) ∧
      ∃ δ : ℝ, 0 ≤ δ ∧ δ < ‖Tc‖ ∧
        ∀ w : Lp ℂ 2 μ, ⟪ofRealL2 μ v₀, w⟫_ℂ = 0 → ‖Tc w‖ ≤ δ * ‖w‖ := by
  obtain ⟨v₀, hv₀1, hv₀T, hv₀pos, hsimple, δ, hδ0, hδlt, hgap⟩ :=
    jentzsch_uniformGap_of_positivityImproving Tr hcompact hsa hnonzero hPI
  refine ⟨v₀, hv₀1, hv₀pos, hc.norm_eq, by rw [norm_ofRealL2, hv₀1], ?_,
    complexified_topEigenspace_simple hc hsimple, δ, hδ0, by rw [hc.norm_eq]; exact hδlt,
    complexified_uniformGap hc hgap⟩
  rw [hc.norm_eq, hc.apply_ofRealL2_eq_smul_iff]
  exact hv₀T

/-! ### Integral operators with a real continuous kernel -/

section Kernel

open PhysProof.ContinuousKernelCompact

variable {Y : Type*} [TopologicalSpace Y] [CompactSpace Y] [MeasurableSpace Y] [BorelSpace Y]
  (ν : Measure Y) [IsFiniteMeasure ν]

/-- A real continuous kernel with complex values, `p ↦ (K p : ℂ)`. -/
def ofRealKernel (K : C(Y × Y, ℝ)) : C(Y × Y, ℂ) :=
  ⟨fun p => (K p : ℂ), Complex.continuous_ofReal.comp K.continuous⟩

/-- **A real kernel acts on complex `L²` as the complexification of its real action.** If
`Kc p = (K p : ℂ)` for every `p`, the complex integral operator of `Kc` is the
complexification of the real integral operator of `K`. -/
theorem kernelOperator_ofReal_isComplexificationOf (K : C(Y × Y, ℝ)) (Kc : C(Y × Y, ℂ))
    (hK : ∀ p, Kc p = (K p : ℂ)) :
    IsComplexificationOf (kernelOperator ν Kc) (kernelOperator ν K) := by
  intro u
  apply Lp.ext
  filter_upwards [kernelOperator_coeFn ν Kc (ofRealL2 ν u),
    coeFn_ofRealL2 (kernelOperator ν K u), kernelOperator_coeFn ν K u] with x h1 h2 h3
  rw [h1, h2, h3, ← integral_complex_ofReal]
  apply integral_congr_ae
  filter_upwards [coeFn_ofRealL2 u] with y hy
  rw [hy, hK]
  push_cast
  rfl

theorem kernelOperator_ofRealKernel_isComplexificationOf (K : C(Y × Y, ℝ)) :
    IsComplexificationOf (kernelOperator ν (ofRealKernel K)) (kernelOperator ν K) :=
  kernelOperator_ofReal_isComplexificationOf ν K _ fun _ => rfl

/-- The same for any two bounded operators with these integral actions, however they were
constructed (`eq_kernelOperator_of_coeFn` identifies each with `kernelOperator`). -/
theorem isComplexificationOf_of_coeFn (K : C(Y × Y, ℝ)) (Kc : C(Y × Y, ℂ))
    (hK : ∀ p, Kc p = (K p : ℂ)) (Tc : Lp ℂ 2 ν →L[ℂ] Lp ℂ 2 ν)
    (Tr : Lp ℝ 2 ν →L[ℝ] Lp ℝ 2 ν)
    (hTc : ∀ f : Lp ℂ 2 ν, Tc f =ᵐ[ν] fun x => ∫ y, Kc (x, y) * f y ∂ν)
    (hTr : ∀ u : Lp ℝ 2 ν, Tr u =ᵐ[ν] fun x => ∫ y, K (x, y) * u y ∂ν) :
    IsComplexificationOf Tc Tr := by
  rw [eq_kernelOperator_of_coeFn ν Kc Tc hTc, eq_kernelOperator_of_coeFn ν K Tr hTr]
  exact kernelOperator_ofReal_isComplexificationOf ν K Kc hK

open PhysProof.Analysis in
/-- **Complexified Jentzsch for a real continuous kernel.** On a compact Hausdorff second
countable `Y` with a finite Borel measure, let `K` be a symmetric real continuous kernel whose
real integral operator is nonzero and positivity-improving, and `Kc p = (K p : ℂ)`. Then the
complex integral operator of `Kc` has the conclusion of `complexified_jentzsch_uniformGap`.
Compactness and symmetry are discharged from the kernel; positivity improvement and `T ≠ 0`
are hypotheses. -/
theorem kernelOperator_ofReal_jentzsch_uniformGap [T2Space Y] [SecondCountableTopology Y]
    (K : C(Y × Y, ℝ)) (Kc : C(Y × Y, ℂ)) (hK : ∀ p, Kc p = (K p : ℂ))
    (hsym : ∀ x y, K (y, x) = K (x, y))
    (hne : kernelOperator ν K ≠ 0) (hPI : IsPositivityImproving ν (kernelOperator ν K)) :
    ∃ v₀ : Lp ℝ 2 ν, ‖v₀‖ = 1 ∧ (∀ᵐ x ∂ν, 0 < v₀ x) ∧
      ‖kernelOperator ν Kc‖ = ‖kernelOperator ν K‖ ∧ ‖ofRealL2 ν v₀‖ = 1 ∧
      kernelOperator ν Kc (ofRealL2 ν v₀) = (‖kernelOperator ν Kc‖ : ℂ) • ofRealL2 ν v₀ ∧
      (∀ w : Lp ℂ 2 ν, kernelOperator ν Kc w = (‖kernelOperator ν Kc‖ : ℂ) • w →
        ∃ c : ℂ, w = c • ofRealL2 ν v₀) ∧
      ∃ δ : ℝ, 0 ≤ δ ∧ δ < ‖kernelOperator ν Kc‖ ∧
        ∀ w : Lp ℂ 2 ν, ⟪ofRealL2 ν v₀, w⟫_ℂ = 0 → ‖kernelOperator ν Kc w‖ ≤ δ * ‖w‖ :=
  complexified_jentzsch_uniformGap (kernelOperator ν K) (kernelOperator_isCompactOperator ν K)
    (kernelOperator_isSymmetric ν K fun x y => by simpa using hsym x y) hne hPI
    (kernelOperator ν Kc) (kernelOperator_ofReal_isComplexificationOf ν K Kc hK)

end Kernel

#check @reL2
#check @ofRealL2
#check @norm_sq_eq_re_add_im
#check @inner_ofRealL2
#check @IsComplexificationOf
#check @norm_eq_of_isComplexificationOf
#check @complexified_topEigenspace_simple
#check @complexified_uniformGap
#check @complexified_jentzsch_uniformGap
#check @kernelOperator_ofReal_isComplexificationOf
#check @kernelOperator_ofReal_jentzsch_uniformGap

end PhysProof.Analysis.RealComplexL2

/-! ## Controls -/

namespace PhysProof.Analysis.RealComplexL2.Controls

open PhysProof.Analysis PhysProof.Analysis.JentzschControls PhysProof.ContinuousKernelCompact

section General

variable {X : Type*} [MeasurableSpace X] {μ : Measure X}
variable {Tc : Lp ℂ 2 μ →L[ℂ] Lp ℂ 2 μ} {Tr : Lp ℝ 2 μ →L[ℝ] Lp ℝ 2 μ}

/-- **Negative control for the naive simplicity variant.** If `v₀ ≠ 0` is a real top
eigenvector, then `i • ι v₀` is a complex top eigenvector that is NOT a real multiple of `ι v₀`.
So "the complex top eigenspace is `ℝ · ι v₀`" is false; the complex multiples in
`complexified_topEigenspace_simple` are needed. -/
theorem I_smul_topEigenvector (h : IsComplexificationOf Tc Tr) {v₀ : Lp ℝ 2 μ}
    (hv : Tr v₀ = ‖Tr‖ • v₀) (hv0 : v₀ ≠ 0) :
    Tc (Complex.I • ofRealL2 μ v₀) = (‖Tc‖ : ℂ) • (Complex.I • ofRealL2 μ v₀) ∧
      ¬ ∃ c : ℝ, Complex.I • ofRealL2 μ v₀ = (c : ℂ) • ofRealL2 μ v₀ := by
  refine ⟨?_, ?_⟩
  · rw [map_smul, (h.apply_ofRealL2_eq_smul_iff ‖Tc‖ v₀).2 (by rw [h.norm_eq]; exact hv),
      smul_comm]
  · rintro ⟨c, hc⟩
    have := congrArg (imL2 μ) hc
    rw [imL2_I_smul_ofRealL2, imL2_ofReal_smul, imL2_ofRealL2, smul_zero] at this
    exact hv0 this

/-- **Negative control: orthogonality cannot be dropped from the complex gap.** For `δ < ‖Tc‖`
and a nonzero real top eigenvector `v₀`, the vector `ι v₀` violates `‖Tc w‖ ≤ δ ‖w‖`. -/
theorem uniformGap_needs_orthogonality (h : IsComplexificationOf Tc Tr) {v₀ : Lp ℝ 2 μ}
    (hv : Tr v₀ = ‖Tr‖ • v₀) (hv0 : v₀ ≠ 0) {δ : ℝ} (hδ : δ < ‖Tc‖) :
    ¬ ∀ w : Lp ℂ 2 μ, ‖Tc w‖ ≤ δ * ‖w‖ := by
  intro hall
  have hTv : Tc (ofRealL2 μ v₀) = (‖Tc‖ : ℂ) • ofRealL2 μ v₀ :=
    (h.apply_ofRealL2_eq_smul_iff ‖Tc‖ v₀).2 (by rw [h.norm_eq]; exact hv)
  have h1 := hall (ofRealL2 μ v₀)
  rw [hTv, norm_smul, Complex.norm_real, Real.norm_of_nonneg (norm_nonneg _),
    norm_ofRealL2] at h1
  have hpos : 0 < ‖v₀‖ := norm_pos_iff.2 hv0
  exact absurd (le_of_mul_le_mul_right h1 hpos) (not_le.2 hδ)

/-- **Non-vacuity of the predicate.** On a space with a nonzero real vector, `i • id` is the
complexification of no real operator: it sends the real `ι u` to the purely imaginary `i ι u`. -/
theorem not_isComplexificationOf_I_smul_id {u : Lp ℝ 2 μ} (hu : u ≠ 0)
    (Tr : Lp ℝ 2 μ →L[ℝ] Lp ℝ 2 μ) :
    ¬ IsComplexificationOf (Complex.I • ContinuousLinearMap.id ℂ (Lp ℂ 2 μ)) Tr := by
  intro h
  have := congrArg (imL2 μ) (h u)
  rw [FunLike.coe_smul, Pi.smul_apply, ContinuousLinearMap.id_apply, imL2_I_smul_ofRealL2,
    imL2_ofRealL2] at this
  exact hu this

end General

/-! ### Two points with counting measure: the kernel `[[2,1],[1,2]]` -/

section TwoPoint

local notation "ℓ²₂" => Lp ℝ 2 (Measure.count : Measure (Fin 2))
local notation "ℓ²₂ℂ" => Lp ℂ 2 (Measure.count : Measure (Fin 2))

/-- **Positive control.** The complexification of the two-point kernel `[[2,1],[1,2]]`
(`JentzschControls.idAddAvg`) meets every hypothesis of `complexified_jentzsch_uniformGap`:
its norm is `3`, its complex eigenspace for `3` is spanned by `ι v₀`, and it has a uniform gap
on `(ι v₀)ᗮ`. -/
theorem twoPoint_complexified_jentzsch :
    ∃ v₀ : ℓ²₂, ‖v₀‖ = 1 ∧ (∀ᵐ x ∂(Measure.count : Measure (Fin 2)), 0 < v₀ x) ∧
      ‖complexify _ (idAddAvg (Measure.count : Measure (Fin 2)))‖ = 3 ∧
      (∀ w : ℓ²₂ℂ, complexify _ (idAddAvg _) w = (3 : ℂ) • w →
        ∃ c : ℂ, w = c • ofRealL2 _ v₀) ∧
      ∃ δ : ℝ, 0 ≤ δ ∧ δ < 3 ∧ ∀ w : ℓ²₂ℂ, ⟪ofRealL2 _ v₀, w⟫_ℂ = 0 →
        ‖complexify _ (idAddAvg (Measure.count : Measure (Fin 2))) w‖ ≤ δ * ‖w‖ := by
  obtain ⟨hc, hsa, hne, -, hPI⟩ := twoPoint_satisfies_hypotheses
  obtain ⟨v₀, h1, hpos, hn, -, -, hsimple, δ, hδ0, hδ, hgap⟩ :=
    complexified_jentzsch_uniformGap _ hc hsa hne hPI _ (isComplexificationOf_complexify _)
  rw [hn, norm_idAddAvg_two] at hsimple hδ
  exact ⟨v₀, h1, hpos, by rw [hn, norm_idAddAvg_two], fun w hw => hsimple w (by rw [hw]; norm_num),
    δ, hδ0, hδ, hgap⟩

theorem idAddAvg_two_oneL2 :
    idAddAvg (Measure.count : Measure (Fin 2)) (oneL2 Measure.count) =
      ‖idAddAvg (Measure.count : Measure (Fin 2))‖ • oneL2 Measure.count := by
  obtain ⟨-, hone, -⟩ := twoPoint_topEigenspace
  rw [norm_idAddAvg_two, hone]

/-- **Negative control.** On two points the naive variant "every complex eigenvector for `3` is
a REAL multiple of `ι 1`" is false. -/
theorem twoPoint_not_real_multiples :
    ¬ ∀ w : ℓ²₂ℂ, complexify _ (idAddAvg (Measure.count : Measure (Fin 2))) w = (3 : ℂ) • w →
      ∃ c : ℝ, w = (c : ℂ) • ofRealL2 _ (oneL2 (Measure.count : Measure (Fin 2))) := by
  intro hall
  have hc := isComplexificationOf_complexify (idAddAvg (Measure.count : Measure (Fin 2)))
  obtain ⟨hTw, hnot⟩ := I_smul_topEigenvector hc idAddAvg_two_oneL2 oneL2_two_ne_zero
  rw [hc.norm_eq, norm_idAddAvg_two] at hTw
  exact hnot (hall _ (by rw [hTw]; norm_num))

/-- **Negative control.** On two points, no `δ < 3` bounds the complexified operator on all of
`ℓ²₂ℂ`: the orthogonality hypothesis of `complexified_uniformGap` does work. -/
theorem twoPoint_uniformGap_needs_orthogonality {δ : ℝ} (hδ : δ < 3) :
    ¬ ∀ w : ℓ²₂ℂ, ‖complexify _ (idAddAvg (Measure.count : Measure (Fin 2))) w‖ ≤ δ * ‖w‖ := by
  have hc := isComplexificationOf_complexify (idAddAvg (Measure.count : Measure (Fin 2)))
  exact uniformGap_needs_orthogonality hc idAddAvg_two_oneL2 oneL2_two_ne_zero
    (by rw [hc.norm_eq, norm_idAddAvg_two]; exact hδ)

/-- **Negative control.** Without `IsComplexificationOf` the norms need not agree: the zero
operator on `ℓ²₂ℂ` has norm `0`, the two-point kernel has norm `3`. -/
theorem twoPoint_norm_needs_predicate :
    ‖(0 : ℓ²₂ℂ →L[ℂ] ℓ²₂ℂ)‖ ≠ ‖idAddAvg (Measure.count : Measure (Fin 2))‖ := by
  rw [norm_zero, norm_idAddAvg_two]
  norm_num

/-- The non-vacuity control on two points: `i • id` complexifies no real operator. -/
theorem twoPoint_not_isComplexificationOf_I_smul_id (Tr : ℓ²₂ →L[ℝ] ℓ²₂) :
    ¬ IsComplexificationOf (Complex.I • ContinuousLinearMap.id ℂ ℓ²₂ℂ) Tr :=
  not_isComplexificationOf_I_smul_id oneL2_two_ne_zero Tr

end TwoPoint

/-! ### The constant kernel on `[0, 1]`: an infinite-dimensional instance -/

section ConstKernel

variable {Y : Type*} [TopologicalSpace Y] [CompactSpace Y] [MeasurableSpace Y] [BorelSpace Y]
  (ν : Measure Y) [IsFiniteMeasure ν]

/-- The constant kernel `1` gives a positivity-improving operator on real `L²(ν)` for every
finite measure: `(T f)(x) = ∫ f dν > 0` when `f ≥ 0` and `f ≠ 0`. -/
theorem constKernel_isPositivityImproving :
    IsPositivityImproving ν (kernelOperator ν (1 : C(Y × Y, ℝ))) := by
  intro f hf hf0
  have hint : Integrable f ν := (Lp.memLp f).integrable (by norm_num)
  have hpos : 0 < ∫ y, f y ∂ν := by
    have h0 : 0 ≤ ∫ y, f y ∂ν := integral_nonneg_of_ae hf
    refine h0.lt_of_ne fun h => hf0 ?_
    rw [Lp.eq_zero_iff_ae_eq_zero]
    exact (integral_eq_zero_iff_of_nonneg_ae hf hint).1 h.symm
  filter_upwards [kernelOperator_coeFn ν (1 : C(Y × Y, ℝ)) f] with x hx
  rw [hx]
  simpa using hpos

end ConstKernel

/-- **Positive control on an infinite-dimensional space.** On `L²([0, 1])` (Lebesgue), the
complex integral operator of the constant kernel `1` has a unit a.e. strictly positive real
`v₀` with a uniform gap on `(ι v₀)ᗮ`. Every hypothesis of
`kernelOperator_ofReal_jentzsch_uniformGap` is discharged. It is a rank-one toy, not a physical
operator. -/
theorem unitInterval_constKernel_complexJentzsch :
    ∃ v₀ : Lp ℝ 2 (volume : Measure unitInterval), ‖v₀‖ = 1 ∧ (∀ᵐ x ∂volume, 0 < v₀ x) ∧
      ∃ δ : ℝ, 0 ≤ δ ∧
        δ < ‖kernelOperator (volume : Measure unitInterval)
          (ofRealKernel (1 : C(unitInterval × unitInterval, ℝ)))‖ ∧
        ∀ w : Lp ℂ 2 (volume : Measure unitInterval), ⟪ofRealL2 volume v₀, w⟫_ℂ = 0 →
          ‖kernelOperator (volume : Measure unitInterval)
            (ofRealKernel (1 : C(unitInterval × unitInterval, ℝ))) w‖ ≤ δ * ‖w‖ := by
  have hne : kernelOperator (volume : Measure unitInterval)
      (1 : C(unitInterval × unitInterval, ℝ)) ≠ 0 := by
    intro h
    have h1 := norm_kernelOperator_one (𝕜 := ℝ) (volume : Measure unitInterval)
    rw [h, norm_zero] at h1
    simp at h1
  obtain ⟨v₀, h1, hpos, -, -, -, -, δ, hδ⟩ :=
    kernelOperator_ofReal_jentzsch_uniformGap (volume : Measure unitInterval) 1 (ofRealKernel 1)
      (fun _ => rfl) (fun _ _ => rfl) hne (constKernel_isPositivityImproving _)
  exact ⟨v₀, h1, hpos, δ, hδ⟩

/-- **Negative control for the kernel instance.** The hypothesis `Kc p = (K p : ℂ)` cannot be
dropped: on `[0, 1]` the complex operator of the zero kernel is not the complexification of the
real operator of the constant kernel `1` (their norms are `0` and `1`). -/
theorem unitInterval_kernel_needs_ofReal :
    ¬ IsComplexificationOf
      (kernelOperator (volume : Measure unitInterval) (0 : C(unitInterval × unitInterval, ℂ)))
      (kernelOperator (volume : Measure unitInterval) (1 : C(unitInterval × unitInterval, ℝ))) := by
  intro h
  have h1 := h.norm_eq
  rw [kernelOperator_zero, norm_zero, norm_kernelOperator_one] at h1
  simp at h1

-- Inline instantiations.
example (K : C(Fin 2 × Fin 2, ℝ)) :
    IsComplexificationOf (kernelOperator (Measure.count : Measure (Fin 2)) (ofRealKernel K))
      (kernelOperator (Measure.count : Measure (Fin 2)) K) :=
  kernelOperator_ofRealKernel_isComplexificationOf _ K

example (K : C(unitInterval × unitInterval, ℝ)) :
    ‖kernelOperator (volume : Measure unitInterval) (ofRealKernel K)‖ =
      ‖kernelOperator (volume : Measure unitInterval) K‖ :=
  (kernelOperator_ofRealKernel_isComplexificationOf _ K).norm_eq

example (K : C(unitInterval × unitInterval, ℝ)) :
    IsCompactOperator (complexify (volume : Measure unitInterval)
      (kernelOperator (volume : Measure unitInterval) K)) :=
  (isComplexificationOf_complexify _).isCompactOperator (kernelOperator_isCompactOperator _ K)

end PhysProof.Analysis.RealComplexL2.Controls

namespace PhysProof.Analysis.RealComplexL2

assert_no_sorry complexified_jentzsch_uniformGap
assert_pure_kernel reL2
assert_pure_kernel imL2
assert_pure_kernel ofRealL2
assert_pure_kernel ofRealL2_add_I_smul
assert_pure_kernel real_smul_eq_ofReal_smul
assert_pure_kernel reL2_real_smul
assert_pure_kernel norm_sq_eq_re_add_im
assert_pure_kernel norm_ofRealL2
assert_pure_kernel inner_ofRealL2
assert_pure_kernel inner_ofRealL2_eq_zero_iff
assert_pure_kernel IsComplexificationOf.apply_eq
assert_pure_kernel IsComplexificationOf.norm_apply_le
assert_pure_kernel IsComplexificationOf.norm_eq
assert_pure_kernel IsComplexificationOf.apply_eq_smul_iff
assert_pure_kernel IsComplexificationOf.isCompactOperator
assert_pure_kernel IsComplexificationOf.inner_apply_left
assert_pure_kernel IsComplexificationOf.eq_complexify
assert_pure_kernel IsComplexificationOf.unique
assert_pure_kernel complexify
assert_pure_kernel isComplexificationOf_complexify
assert_pure_kernel norm_eq_of_isComplexificationOf
assert_pure_kernel complexified_topEigenspace_simple
assert_pure_kernel complexified_uniformGap
assert_pure_kernel complexified_jentzsch_uniformGap
assert_pure_kernel kernelOperator_ofReal_isComplexificationOf
assert_pure_kernel kernelOperator_ofRealKernel_isComplexificationOf
assert_pure_kernel isComplexificationOf_of_coeFn
assert_pure_kernel kernelOperator_ofReal_jentzsch_uniformGap

#print axioms norm_sq_eq_re_add_im
#print axioms inner_ofRealL2
#print axioms norm_eq_of_isComplexificationOf
#print axioms complexified_topEigenspace_simple
#print axioms complexified_uniformGap
#print axioms complexified_jentzsch_uniformGap
#print axioms isComplexificationOf_complexify
#print axioms kernelOperator_ofReal_isComplexificationOf
#print axioms kernelOperator_ofReal_jentzsch_uniformGap

end PhysProof.Analysis.RealComplexL2

namespace PhysProof.Analysis.RealComplexL2.Controls

assert_pure_kernel I_smul_topEigenvector
assert_pure_kernel uniformGap_needs_orthogonality
assert_pure_kernel not_isComplexificationOf_I_smul_id
assert_pure_kernel twoPoint_complexified_jentzsch
assert_pure_kernel twoPoint_not_real_multiples
assert_pure_kernel twoPoint_uniformGap_needs_orthogonality
assert_pure_kernel twoPoint_norm_needs_predicate
assert_pure_kernel twoPoint_not_isComplexificationOf_I_smul_id
assert_pure_kernel constKernel_isPositivityImproving
assert_pure_kernel unitInterval_constKernel_complexJentzsch
assert_pure_kernel unitInterval_kernel_needs_ofReal

#print axioms twoPoint_complexified_jentzsch
#print axioms twoPoint_not_real_multiples
#print axioms unitInterval_constKernel_complexJentzsch

end PhysProof.Analysis.RealComplexL2.Controls
