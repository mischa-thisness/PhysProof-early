import PhysProof.Analysis.PerronFrobenius
import Mathlib.Topology.ContinuousMap.StoneWeierstrass
import Mathlib.Topology.UrysohnsLemma
import Mathlib.Topology.UnitInterval
import Mathlib.MeasureTheory.Constructions.UnitInterval
import Mathlib.MeasureTheory.Function.LpSpace.ContinuousFunctions
import Mathlib.MeasureTheory.Function.L2Space
import Mathlib.Analysis.Normed.Operator.Compact.Basic
import PhysProof.Util.AssertPureKernel

/-!
# Integral operators with a continuous kernel on a compact space are compact

Let `X` be a compact Hausdorff space with its Borel σ-algebra and a finite measure `μ`, and
let `𝕜` be `ℝ` or `ℂ` (any `RCLike` field). For a continuous kernel `K : C(X × X, 𝕜)` this
module constructs the integral operator

  `(kernelOperator μ K f)(x) = ∫ K(x, y) f(y) dμ(y)`

as a bounded operator on the genuine `L²` space `Lp 𝕜 2 μ` of almost-everywhere classes, and
proves it is compact.

* `kernelOperator_coeFn`: the operator acts by that integral, almost everywhere. The output
  even has a continuous representative: `kernelOperator μ K` factors through `C(X, 𝕜)`.
* `norm_kernelOperator_le`: `‖kernelOperator μ K‖ ≤ μ(X) · ‖K‖∞`. The constant is attained by
  the constant kernel `1` (`norm_kernelOperator_one`, `norm_kernelOperator_one_eq_bound`).
* `kernelOperatorCLM`: `K ↦ kernelOperator μ K` is itself a bounded linear map.
* `kernelOperator_prodKernel`: a product kernel `a(x) b(y)` gives the rank-one operator
  `f ↦ ⟪b̄, f⟫ a`; the conjugate is necessary over `ℂ` (`not_kernelOperator_prodKernel_noConj`).
  `finiteDimensional_range_of_mem_prodKernelSpan`: finite sums of product kernels give finite
  rank operators.
* `prodKernelAlgebra_dense`: finite sums of product kernels form a star subalgebra of
  `C(X × X, 𝕜)` that separates points (Urysohn on the compact Hausdorff `X`), so it is dense
  by the Stone–Weierstrass theorem.
* `kernelOperator_isCompactOperator`: **every such operator is compact.** The compact operators
  form a closed submodule; its preimage under `kernelOperatorCLM` is a closed submodule that
  contains every product kernel, hence their span, hence the closure of that span, which is
  everything.
* `isCompactOperator_of_coeFn`: any bounded operator on `L²(μ)`, however it was constructed,
  whose action is integration against a continuous kernel is compact.
* `kernelOperator_isSymmetric`: a conjugate-symmetric kernel gives a symmetric operator. This
  one assumes `X` second countable, so that the continuous kernel is measurable for the product
  σ-algebra used by Fubini.

The argument uses no orthonormal basis and no Hilbert–Schmidt summability, so it covers real
`L²`, the setting of `PhysProof.Analysis.PerronFrobenius`, as well as complex `L²`.
`PhysProof.Analysis.hilbertSchmidt_isCompact` is stated for complex Hilbert spaces only.

## Layering

This is a layer-one (`Analysis`) module and imports nothing from `Physics`. Applications to the
glued Wilson kernel of `PhysProof.WilsonTransferL2` belong in a `Physics`-layer module that
imports this one; they are not stated here. The concrete instances below are the unit interval
with Lebesgue measure, two points with counting measure, and a one-point probability space.

## Scope: what is not proved here

* Only compactness (and the norm bound, finite rank of product sums, symmetry). No spectral
  theorem is invoked and no statement about eigenvalues, their discreteness, simplicity, or a gap
  is proved in this module. Compactness and symmetry are two of the hypotheses of
  `PhysProof.Analysis.perronFrobenius_simpleLargestEigenvalue`; positivity of the quadratic form
  and `T ≠ 0` are the other two and depend on the kernel. The interface examples at the end show
  the hand-off, and that all four hypotheses can hold together (constant kernel on `[0, 1]`).
  `perronFrobenius_gap` still takes simplicity of the top eigenvalue as a hypothesis.
* Hausdorffness of `X` is used only to separate points (Urysohn). The conclusion is expected to
  hold for every compact `X`, but that route is not formalized. `BorelSpace X` and finiteness of
  `μ` are used to place continuous functions in `L²`.
* Any other construction of an operator with the same integral action equals `kernelOperator`
  by `eq_kernelOperator_of_coeFn`, and so is compact by `isCompactOperator_of_coeFn`.

## References

* M. Reed and B. Simon, *Methods of Modern Mathematical Physics I*, Thms VI.22–VI.23 (a
  continuous kernel on a compact finite-measure space is square-integrable, so it gives a
  Hilbert–Schmidt operator, and Hilbert–Schmidt operators are compact). This module proves the
  compactness by a different route (Stone–Weierstrass), not through Hilbert–Schmidt theory.
* M. H. Stone, *The generalized Weierstrass approximation theorem*, Math. Mag. 21 (1948).
-/

noncomputable section

namespace PhysProof.ContinuousKernelCompact

open MeasureTheory
open scoped InnerProductSpace ENNReal

variable {𝕜 : Type*} [RCLike 𝕜]
variable {X : Type*} [TopologicalSpace X] [CompactSpace X] [MeasurableSpace X] [BorelSpace X]
variable (μ : Measure X) [IsFiniteMeasure μ]

/-! ### The operator -/

variable (𝕜) in
/-- The inclusion of continuous functions into `L²(μ)`, Mathlib's `ContinuousMap.toLp`. -/
abbrev incl : C(X, 𝕜) →L[𝕜] Lp 𝕜 2 μ := ContinuousMap.toLp (E := 𝕜) 2 μ 𝕜

/-- The conjugated kernel section `y ↦ conj K(x, y)`, as an L² class. -/
def row (K : C(X × X, 𝕜)) (x : X) : Lp 𝕜 2 μ := incl 𝕜 μ (star (K.curry x))

/-- The kernel section moves continuously in `L²`: `x ↦ K(x, ·)` is continuous into the
sup-norm space `C(X, 𝕜)`, which includes continuously into `L²`. -/
theorem continuous_row (K : C(X × X, 𝕜)) : Continuous (row μ K) :=
  (incl 𝕜 μ).continuous.comp (continuous_star.comp K.curry.continuous)

omit [MeasurableSpace X] [BorelSpace X] in
theorem norm_curry_le (K : C(X × X, 𝕜)) (x : X) : ‖K.curry x‖ ≤ ‖K‖ :=
  (ContinuousMap.norm_le _ (norm_nonneg K)).2 fun y => by
    rw [ContinuousMap.curry_apply]
    exact K.norm_coe_le_norm (x, y)

theorem norm_row_le (K : C(X × X, 𝕜)) (x : X) : ‖row μ K x‖ ≤ ‖incl 𝕜 μ‖ * ‖K‖ := by
  unfold row
  refine ((incl 𝕜 μ).le_opNorm _).trans ?_
  gcongr
  rw [norm_star]
  exact norm_curry_le K x

/-- The value of the integral operator at `x`, written as an L² pairing. -/
def applyFn (K : C(X × X, 𝕜)) (f : Lp 𝕜 2 μ) (x : X) : 𝕜 := ⟪row μ K x, f⟫_𝕜

theorem continuous_applyFn (K : C(X × X, 𝕜)) (f : Lp 𝕜 2 μ) : Continuous (applyFn μ K f) :=
  (continuous_row μ K).inner continuous_const

/-- The pairing is the integral `∫ K(x, y) f(y) dμ(y)`. -/
theorem applyFn_eq_integral (K : C(X × X, 𝕜)) (f : Lp 𝕜 2 μ) (x : X) :
    applyFn μ K f x = ∫ y, K (x, y) * f y ∂μ := by
  unfold applyFn row
  rw [L2.inner_def]
  apply integral_congr_ae
  filter_upwards [ContinuousMap.coeFn_toLp (E := 𝕜) (p := 2) μ (𝕜 := 𝕜) (star (K.curry x))]
    with y hy
  rw [hy, RCLike.inner_apply']
  simp [ContinuousMap.curry_apply]

/-- The continuous output function of the integral operator. -/
def applyCont (K : C(X × X, 𝕜)) (f : Lp 𝕜 2 μ) : C(X, 𝕜) :=
  ⟨applyFn μ K f, continuous_applyFn μ K f⟩

theorem norm_applyCont_le (K : C(X × X, 𝕜)) (f : Lp 𝕜 2 μ) :
    ‖applyCont μ K f‖ ≤ ‖incl 𝕜 μ‖ * ‖K‖ * ‖f‖ :=
  (ContinuousMap.norm_le _ (by positivity)).2 fun x =>
    (norm_inner_le_norm _ _).trans
      (mul_le_mul_of_nonneg_right (norm_row_le μ K x) (norm_nonneg f))

/-- The integral operator from `L²(μ)` into continuous functions, as a bounded linear map. -/
def toCont (K : C(X × X, 𝕜)) : Lp 𝕜 2 μ →L[𝕜] C(X, 𝕜) :=
  LinearMap.mkContinuous
    { toFun := applyCont μ K
      map_add' := fun f g => by
        ext x
        change ⟪row μ K x, f + g⟫_𝕜 = ⟪row μ K x, f⟫_𝕜 + ⟪row μ K x, g⟫_𝕜
        exact inner_add_right _ _ _
      map_smul' := fun c f => by
        ext x
        change ⟪row μ K x, c • f⟫_𝕜 = c * ⟪row μ K x, f⟫_𝕜
        exact inner_smul_right _ _ _ }
    (‖incl 𝕜 μ‖ * ‖K‖) (norm_applyCont_le μ K)

/-- **The integral operator** `(T_K f)(x) = ∫ K(x, y) f(y) dμ(y)` on `L²(μ)`. It is the
composite `L²(μ) → C(X, 𝕜) → L²(μ)`. -/
def kernelOperator (K : C(X × X, 𝕜)) : Lp 𝕜 2 μ →L[𝕜] Lp 𝕜 2 μ :=
  (incl 𝕜 μ).comp (toCont μ K)

/-- The operator acts by integration against the kernel, almost everywhere. -/
theorem kernelOperator_coeFn (K : C(X × X, 𝕜)) (f : Lp 𝕜 2 μ) :
    kernelOperator μ K f =ᵐ[μ] fun x => ∫ y, K (x, y) * f y ∂μ := by
  filter_upwards [ContinuousMap.coeFn_toLp (E := 𝕜) (p := 2) μ (𝕜 := 𝕜) (toCont μ K f)]
    with x hx
  rw [kernelOperator, ContinuousLinearMap.comp_apply, hx]
  exact applyFn_eq_integral μ K f x

theorem norm_kernelOperator_le' (K : C(X × X, 𝕜)) :
    ‖kernelOperator μ K‖ ≤ ‖incl 𝕜 μ‖ ^ 2 * ‖K‖ := by
  unfold kernelOperator
  refine (ContinuousLinearMap.opNorm_comp_le _ _).trans ?_
  have h : ‖toCont μ K‖ ≤ ‖incl 𝕜 μ‖ * ‖K‖ :=
    LinearMap.mkContinuous_norm_le _ (by positivity) _
  calc ‖incl 𝕜 μ‖ * ‖toCont μ K‖ ≤ ‖incl 𝕜 μ‖ * (‖incl 𝕜 μ‖ * ‖K‖) := by gcongr
    _ = ‖incl 𝕜 μ‖ ^ 2 * ‖K‖ := by ring

/-- `‖C(X, 𝕜) → L²(μ)‖² ≤ μ(X)`. -/
theorem norm_incl_sq_le : ‖incl 𝕜 μ‖ ^ 2 ≤ μ.real Set.univ := by
  have h := ContinuousMap.toLp_norm_le (E := 𝕜) (p := 2) μ (𝕜 := 𝕜)
  have h2 : (2 : ℝ≥0∞).toReal⁻¹ = (1 / 2 : ℝ) := by norm_num
  rw [h2] at h
  calc ‖incl 𝕜 μ‖ ^ 2 ≤ ((measureUnivNNReal μ : ℝ) ^ (1 / 2 : ℝ)) ^ 2 := by gcongr
    _ = μ.real Set.univ := by
        rw [← Real.rpow_natCast, ← Real.rpow_mul (NNReal.coe_nonneg _)]
        norm_num [measureUnivNNReal, measureReal_def, ENNReal.coe_toNNReal_eq_toReal]

/-- **Norm bound**: `‖T_K‖ ≤ μ(X) · ‖K‖∞`. -/
theorem norm_kernelOperator_le (K : C(X × X, 𝕜)) :
    ‖kernelOperator μ K‖ ≤ μ.real Set.univ * ‖K‖ :=
  (norm_kernelOperator_le' μ K).trans
    (mul_le_mul_of_nonneg_right (norm_incl_sq_le μ) (norm_nonneg K))

/-- An operator with the same integral action is `kernelOperator μ K`. -/
theorem eq_kernelOperator_of_coeFn (K : C(X × X, 𝕜)) (T : Lp 𝕜 2 μ →L[𝕜] Lp 𝕜 2 μ)
    (hT : ∀ f : Lp 𝕜 2 μ, T f =ᵐ[μ] fun x => ∫ y, K (x, y) * f y ∂μ) :
    T = kernelOperator μ K := by
  ext1 f
  exact Lp.ext ((hT f).trans (kernelOperator_coeFn μ K f).symm)

/-! ### Linearity in the kernel -/

theorem row_add (K L : C(X × X, 𝕜)) (x : X) : row μ (K + L) x = row μ K x + row μ L x := by
  unfold row
  rw [← map_add, ← star_add]
  rfl

theorem row_smul (c : 𝕜) (K : C(X × X, 𝕜)) (x : X) :
    row μ (c • K) x = (starRingEnd 𝕜 c) • row μ K x := by
  unfold row
  rw [← map_smul]
  congr 1
  ext y
  simp [ContinuousMap.curry_apply]

theorem toCont_add_apply (K L : C(X × X, 𝕜)) (f : Lp 𝕜 2 μ) :
    toCont μ (K + L) f = toCont μ K f + toCont μ L f := by
  ext x
  change ⟪row μ (K + L) x, f⟫_𝕜 = ⟪row μ K x, f⟫_𝕜 + ⟪row μ L x, f⟫_𝕜
  rw [row_add, inner_add_left]

/-- The two conjugations, in `row` and in the first slot of the inner product, cancel. -/
theorem toCont_smul_apply (c : 𝕜) (K : C(X × X, 𝕜)) (f : Lp 𝕜 2 μ) :
    toCont μ (c • K) f = c • toCont μ K f := by
  ext x
  change ⟪row μ (c • K) x, f⟫_𝕜 = c * ⟪row μ K x, f⟫_𝕜
  rw [row_smul, inner_smul_left]
  simp

theorem kernelOperator_add (K L : C(X × X, 𝕜)) :
    kernelOperator μ (K + L) = kernelOperator μ K + kernelOperator μ L := by
  ext1 f
  change incl 𝕜 μ (toCont μ (K + L) f) = incl 𝕜 μ (toCont μ K f) + incl 𝕜 μ (toCont μ L f)
  rw [toCont_add_apply, map_add]

theorem kernelOperator_smul (c : 𝕜) (K : C(X × X, 𝕜)) :
    kernelOperator μ (c • K) = c • kernelOperator μ K := by
  ext1 f
  change incl 𝕜 μ (toCont μ (c • K) f) = c • incl 𝕜 μ (toCont μ K f)
  rw [toCont_smul_apply, map_smul]

/-- `K ↦ T_K` is a bounded linear map from continuous kernels to operators on `L²(μ)`. -/
def kernelOperatorCLM : C(X × X, 𝕜) →L[𝕜] (Lp 𝕜 2 μ →L[𝕜] Lp 𝕜 2 μ) :=
  LinearMap.mkContinuous
    { toFun := kernelOperator μ
      map_add' := kernelOperator_add μ
      map_smul' := kernelOperator_smul μ }
    (‖incl 𝕜 μ‖ ^ 2) (norm_kernelOperator_le' μ)

theorem kernelOperatorCLM_apply (K : C(X × X, 𝕜)) :
    kernelOperatorCLM μ K = kernelOperator μ K :=
  rfl

theorem kernelOperator_zero : kernelOperator μ (0 : C(X × X, 𝕜)) = 0 :=
  (kernelOperatorCLM μ).map_zero

/-! ### Product kernels give rank-one operators -/

omit [MeasurableSpace X] [BorelSpace X] in
/-- The product kernel `(x, y) ↦ a x * b y`. -/
def prodKernel (a b : C(X, 𝕜)) : C(X × X, 𝕜) :=
  a.comp ContinuousMap.fst * b.comp ContinuousMap.snd

omit [CompactSpace X] [MeasurableSpace X] [BorelSpace X] in
@[simp] theorem prodKernel_apply (a b : C(X, 𝕜)) (p : X × X) :
    prodKernel a b p = a p.1 * b p.2 := rfl

theorem row_prodKernel (a b : C(X, 𝕜)) (x : X) :
    row μ (prodKernel a b) x = (starRingEnd 𝕜 (a x)) • incl 𝕜 μ (star b) := by
  unfold row
  rw [← map_smul]
  congr 1
  ext y
  simp [ContinuousMap.curry_apply]

/-- A product kernel `a(x) b(y)` gives the rank-one operator `f ↦ ⟪b̄, f⟫ a`. -/
theorem kernelOperator_prodKernel (a b : C(X, 𝕜)) :
    kernelOperator μ (prodKernel a b) =
      (innerSL 𝕜 (incl 𝕜 μ (star b))).smulRight (incl 𝕜 μ a) := by
  ext1 f
  change incl 𝕜 μ (toCont μ (prodKernel a b) f) = ⟪incl 𝕜 μ (star b), f⟫_𝕜 • incl 𝕜 μ a
  rw [← map_smul]
  congr 1
  ext x
  change ⟪row μ (prodKernel a b) x, f⟫_𝕜 = ⟪incl 𝕜 μ (star b), f⟫_𝕜 * a x
  rw [row_prodKernel, inner_smul_left]
  simp [mul_comm]

/-- A rank-one operator factors through the locally compact scalar field, so is compact. -/
theorem isCompactOperator_kernelOperator_prodKernel (a b : C(X, 𝕜)) :
    IsCompactOperator (kernelOperator μ (prodKernel a b)) := by
  rw [kernelOperator_prodKernel]
  have h1 : IsCompactOperator (ContinuousLinearMap.toSpanSingleton 𝕜 (incl 𝕜 μ a)) :=
    isCompactOperator_of_locallyCompactSpace_rng _
  have h2 := h1.comp_clm (innerSL 𝕜 (incl 𝕜 μ (star b)))
  convert h2 using 1
  funext f
  simp [ContinuousLinearMap.toSpanSingleton_apply]

/-! ### The star algebra of finite sums of product kernels -/

variable (𝕜 X) in
/-- All product kernels. -/
def prodKernels : Set C(X × X, 𝕜) :=
  Set.range fun ab : C(X, 𝕜) × C(X, 𝕜) => prodKernel ab.1 ab.2

variable (𝕜 X) in
/-- Finite linear combinations of product kernels. -/
def prodKernelSpan : Submodule 𝕜 C(X × X, 𝕜) := Submodule.span 𝕜 (prodKernels 𝕜 X)

omit [CompactSpace X] [MeasurableSpace X] [BorelSpace X] in
theorem prodKernel_mem (a b : C(X, 𝕜)) : prodKernel a b ∈ prodKernelSpan 𝕜 X :=
  Submodule.subset_span ⟨(a, b), rfl⟩

/-- **Finite sums of product kernels give finite-rank operators.** -/
theorem finiteDimensional_range_of_mem_prodKernelSpan {K : C(X × X, 𝕜)}
    (hK : K ∈ prodKernelSpan 𝕜 X) :
    FiniteDimensional 𝕜 (LinearMap.range (kernelOperator μ K : Lp 𝕜 2 μ →ₗ[𝕜] Lp 𝕜 2 μ)) := by
  induction hK using Submodule.span_induction with
  | mem K hK =>
    obtain ⟨⟨a, b⟩, rfl⟩ := hK
    refine Submodule.finiteDimensional_of_le (S₂ := 𝕜 ∙ incl 𝕜 μ a) ?_
    rintro _ ⟨f, rfl⟩
    rw [kernelOperator_prodKernel]
    exact Submodule.mem_span_singleton.mpr ⟨_, rfl⟩
  | zero =>
    refine Submodule.finiteDimensional_of_le (S₂ := ⊥) ?_
    rintro _ ⟨f, rfl⟩
    rw [kernelOperator_zero]
    exact Submodule.zero_mem _
  | add K L _ _ hK hL =>
    refine Submodule.finiteDimensional_of_le
      (S₂ := LinearMap.range (kernelOperator μ K : Lp 𝕜 2 μ →ₗ[𝕜] Lp 𝕜 2 μ) ⊔
        LinearMap.range (kernelOperator μ L : Lp 𝕜 2 μ →ₗ[𝕜] Lp 𝕜 2 μ)) ?_
    rintro _ ⟨f, rfl⟩
    rw [kernelOperator_add]
    change kernelOperator μ K f + kernelOperator μ L f ∈ _
    exact Submodule.add_mem_sup ⟨f, rfl⟩ ⟨f, rfl⟩
  | smul c K _ hK =>
    refine Submodule.finiteDimensional_of_le
      (S₂ := LinearMap.range (kernelOperator μ K : Lp 𝕜 2 μ →ₗ[𝕜] Lp 𝕜 2 μ)) ?_
    rintro _ ⟨f, rfl⟩
    rw [kernelOperator_smul]
    change c • kernelOperator μ K f ∈ _
    rw [← map_smul]
    exact ⟨c • f, rfl⟩

omit [CompactSpace X] [MeasurableSpace X] [BorelSpace X] in
theorem prodKernel_mul (a b c d : C(X, 𝕜)) :
    prodKernel a b * prodKernel c d = prodKernel (a * c) (b * d) := by
  ext p
  simp only [ContinuousMap.mul_apply, prodKernel_apply]
  ring

omit [CompactSpace X] [MeasurableSpace X] [BorelSpace X] in
theorem star_prodKernel (a b : C(X, 𝕜)) :
    star (prodKernel a b) = prodKernel (star a) (star b) := by
  ext p
  simp

omit [CompactSpace X] [MeasurableSpace X] [BorelSpace X] in
theorem one_mem_prodKernelSpan : (1 : C(X × X, 𝕜)) ∈ prodKernelSpan 𝕜 X := by
  have : prodKernel (1 : C(X, 𝕜)) 1 = 1 := by
    ext p
    simp
  rw [← this]
  exact prodKernel_mem 1 1

omit [CompactSpace X] [MeasurableSpace X] [BorelSpace X] in
theorem mul_mem_prodKernelSpan {K L : C(X × X, 𝕜)} (hK : K ∈ prodKernelSpan 𝕜 X)
    (hL : L ∈ prodKernelSpan 𝕜 X) : K * L ∈ prodKernelSpan 𝕜 X := by
  induction hK using Submodule.span_induction with
  | mem K hK =>
    induction hL using Submodule.span_induction with
    | mem L hL =>
      obtain ⟨⟨a, b⟩, rfl⟩ := hK
      obtain ⟨⟨c, d⟩, rfl⟩ := hL
      rw [prodKernel_mul]
      exact prodKernel_mem _ _
    | zero => simp
    | add L L' _ _ h h' => rw [mul_add]; exact add_mem h h'
    | smul c L _ h => rw [mul_smul_comm]; exact Submodule.smul_mem _ c h
  | zero => simp
  | add K K' _ _ h h' => rw [add_mul]; exact add_mem h h'
  | smul c K _ h => rw [smul_mul_assoc]; exact Submodule.smul_mem _ c h

omit [CompactSpace X] [MeasurableSpace X] [BorelSpace X] in
theorem star_mem_prodKernelSpan {K : C(X × X, 𝕜)} (hK : K ∈ prodKernelSpan 𝕜 X) :
    star K ∈ prodKernelSpan 𝕜 X := by
  induction hK using Submodule.span_induction with
  | mem K hK =>
    obtain ⟨⟨a, b⟩, rfl⟩ := hK
    rw [star_prodKernel]
    exact prodKernel_mem _ _
  | zero => simp
  | add K K' _ _ h h' => rw [star_add]; exact add_mem h h'
  | smul c K _ h => rw [star_smul]; exact Submodule.smul_mem _ _ h

variable (𝕜 X) in
/-- Finite sums of product kernels, as a star subalgebra of `C(X × X, 𝕜)`. -/
def prodKernelAlgebra : StarSubalgebra 𝕜 C(X × X, 𝕜) :=
  { (prodKernelSpan 𝕜 X).toSubalgebra one_mem_prodKernelSpan
      (fun _ _ => mul_mem_prodKernelSpan) with
    star_mem' := star_mem_prodKernelSpan }

omit [CompactSpace X] [MeasurableSpace X] [BorelSpace X] in
theorem coe_prodKernelAlgebra :
    (prodKernelAlgebra 𝕜 X : Set C(X × X, 𝕜)) = prodKernelSpan 𝕜 X := rfl

omit [CompactSpace X] [MeasurableSpace X] [BorelSpace X] in
/-- On a normal T1 space, continuous scalar functions separate points (Urysohn). -/
theorem exists_continuousMap_ne [NormalSpace X] [T1Space X] {x y : X} (h : x ≠ y) :
    ∃ a : C(X, 𝕜), a x ≠ a y := by
  obtain ⟨f, hf0, hf1, -⟩ := exists_continuous_zero_one_of_isClosed
    (isClosed_singleton (x := x)) (isClosed_singleton (x := y))
    (Set.disjoint_singleton.mpr h)
  refine ⟨(⟨((↑) : ℝ → 𝕜), RCLike.continuous_ofReal⟩ : C(ℝ, 𝕜)).comp f, ?_⟩
  have h0 : f x = 0 := hf0 rfl
  have h1 : f y = 1 := hf1 rfl
  simp [h0, h1]

omit [MeasurableSpace X] [BorelSpace X] in
/-- Product kernels separate the points of `X × X` when `X` is compact Hausdorff. -/
theorem prodKernelAlgebra_separatesPoints [T2Space X] :
    (prodKernelAlgebra 𝕜 X).SeparatesPoints := by
  intro p q hpq
  by_cases h1 : p.1 = q.1
  · have h2 : p.2 ≠ q.2 := fun h2 => hpq (Prod.ext h1 h2)
    obtain ⟨b, hb⟩ := exists_continuousMap_ne (𝕜 := 𝕜) h2
    refine ⟨_, ⟨prodKernel 1 b, prodKernel_mem 1 b, rfl⟩, ?_⟩
    simpa [h1] using hb
  · obtain ⟨a, ha⟩ := exists_continuousMap_ne (𝕜 := 𝕜) h1
    refine ⟨_, ⟨prodKernel a 1, prodKernel_mem a 1, rfl⟩, ?_⟩
    simpa using ha

omit [MeasurableSpace X] [BorelSpace X] in
/-- **Stone–Weierstrass for product kernels**: finite sums `∑ aᵢ(x) bᵢ(y)` are uniformly dense
in `C(X × X, 𝕜)`. -/
theorem prodKernelAlgebra_dense [T2Space X] :
    (prodKernelAlgebra 𝕜 X).topologicalClosure = ⊤ :=
  ContinuousMap.starSubalgebra_topologicalClosure_eq_top_of_separatesPoints _
    prodKernelAlgebra_separatesPoints

/-! ### Compactness -/

/-- **Integral operators with a continuous kernel on a compact Hausdorff space are compact.**

The set of kernels whose operator is compact is the preimage of Mathlib's closed submodule
`compactOperator` under the bounded linear map `kernelOperatorCLM`, so it is a closed submodule
of `C(X × X, 𝕜)`. It contains every product kernel (rank one), hence their span, hence the
closure of that span, which is everything by `prodKernelAlgebra_dense`. -/
theorem kernelOperator_isCompactOperator [T2Space X] (K : C(X × X, 𝕜)) :
    IsCompactOperator (kernelOperator μ K) := by
  let Q : Submodule 𝕜 C(X × X, 𝕜) :=
    (compactOperator (RingHom.id 𝕜) (Lp 𝕜 2 μ) (Lp 𝕜 2 μ)).comap
      (kernelOperatorCLM μ).toLinearMap
  have hQ : IsClosed (Q : Set C(X × X, 𝕜)) :=
    isClosed_setOfPred_isCompactOperator.preimage (kernelOperatorCLM μ).continuous
  have hspan : prodKernelSpan 𝕜 X ≤ Q := by
    refine Submodule.span_le.mpr ?_
    rintro _ ⟨⟨a, b⟩, rfl⟩
    exact isCompactOperator_kernelOperator_prodKernel μ a b
  have hK : K ∈ closure (prodKernelAlgebra 𝕜 X : Set C(X × X, 𝕜)) := by
    rw [← StarSubalgebra.topologicalClosure_coe, prodKernelAlgebra_dense]
    trivial
  exact closure_minimal (by rw [coe_prodKernelAlgebra]; exact hspan) hQ hK

/-- Any bounded operator on `L²(μ)` whose action is integration against a continuous kernel is
compact, however it was constructed. -/
theorem isCompactOperator_of_coeFn [T2Space X] (K : C(X × X, 𝕜))
    (T : Lp 𝕜 2 μ →L[𝕜] Lp 𝕜 2 μ)
    (hT : ∀ f : Lp 𝕜 2 μ, T f =ᵐ[μ] fun x => ∫ y, K (x, y) * f y ∂μ) :
    IsCompactOperator T := by
  rw [eq_kernelOperator_of_coeFn μ K T hT]
  exact kernelOperator_isCompactOperator μ K

/-! ### Symmetric kernels -/

section Symmetric

variable [SecondCountableTopology X]

/-- The double integral defining `⟪f, T_K g⟫` is absolutely convergent. Second countability
makes the continuous kernel measurable for the product σ-algebra. -/
theorem integrable_pairing (K : C(X × X, 𝕜)) (f g : Lp 𝕜 2 μ) :
    Integrable (fun p : X × X => starRingEnd 𝕜 (f p.1) * K p * g p.2) (μ.prod μ) := by
  have hf : Integrable f μ := (Lp.memLp f).integrable (by norm_num)
  have hg : Integrable g μ := (Lp.memLp g).integrable (by norm_num)
  refine ((hf.norm.mul_prod hg.norm).const_mul ‖K‖).mono' ?_ ?_
  · exact ((Lp.aestronglyMeasurable f).comp_fst.star.mul
      K.continuous.aestronglyMeasurable).mul (Lp.aestronglyMeasurable g).comp_snd
  · exact Filter.Eventually.of_forall fun p => by
      simp only [norm_mul, RCLike.norm_conj]
      have := K.norm_coe_le_norm p
      calc ‖f p.1‖ * ‖K p‖ * ‖g p.2‖ = ‖K p‖ * (‖f p.1‖ * ‖g p.2‖) := by ring
        _ ≤ ‖K‖ * (‖f p.1‖ * ‖g p.2‖) := by gcongr

/-- The L² pairing with `T_K g` is the double integral of the kernel. -/
theorem inner_kernelOperator_eq_integral (K : C(X × X, 𝕜)) (f g : Lp 𝕜 2 μ) :
    ⟪f, kernelOperator μ K g⟫_𝕜 =
      ∫ p : X × X, starRingEnd 𝕜 (f p.1) * K p * g p.2 ∂μ.prod μ := by
  rw [L2.inner_def, integral_prod _ (integrable_pairing μ K f g)]
  apply integral_congr_ae
  filter_upwards [kernelOperator_coeFn μ K g] with x hx
  rw [hx, RCLike.inner_apply', ← integral_const_mul]
  apply integral_congr_ae
  exact Filter.Eventually.of_forall fun y => (mul_assoc _ _ _).symm

/-- A conjugate-symmetric continuous kernel, `K(y, x) = conj K(x, y)`, gives a symmetric
operator. -/
theorem kernelOperator_isSymmetric (K : C(X × X, 𝕜))
    (hK : ∀ x y, K (y, x) = starRingEnd 𝕜 (K (x, y))) :
    (kernelOperator μ K).toLinearMap.IsSymmetric := by
  intro f g
  change ⟪kernelOperator μ K f, g⟫_𝕜 = ⟪f, kernelOperator μ K g⟫_𝕜
  rw [← inner_conj_symm, inner_kernelOperator_eq_integral, inner_kernelOperator_eq_integral,
    ← integral_conj, ← integral_prod_swap]
  apply integral_congr_ae
  exact Filter.Eventually.of_forall fun p => by
    simp only [map_mul, RCLike.conj_conj, Prod.swap]
    rw [hK p.1 p.2]
    simp only [RCLike.conj_conj]
    ring

end Symmetric

/-! ### A negative control: the conjugate in the rank-one formula is necessary -/

/-- Pairing of two constant functions in `L²(μ)`. -/
theorem inner_incl_const (c d : 𝕜) :
    ⟪incl 𝕜 μ (ContinuousMap.const X c), incl 𝕜 μ (ContinuousMap.const X d)⟫_𝕜 =
      μ.real Set.univ * (starRingEnd 𝕜 c * d) := by
  rw [L2.inner_def]
  have h : (fun x => ⟪(incl 𝕜 μ (ContinuousMap.const X c) : X → 𝕜) x,
      (incl 𝕜 μ (ContinuousMap.const X d) : X → 𝕜) x⟫_𝕜) =ᵐ[μ]
        fun _ => starRingEnd 𝕜 c * d := by
    filter_upwards [ContinuousMap.coeFn_toLp (E := 𝕜) (p := 2) μ (𝕜 := 𝕜)
        (ContinuousMap.const X c),
      ContinuousMap.coeFn_toLp (E := 𝕜) (p := 2) μ (𝕜 := 𝕜) (ContinuousMap.const X d)]
      with x h1 h2
    rw [h1, h2, RCLike.inner_apply']
    rfl
  rw [integral_congr_ae h, integral_const, RCLike.real_smul_eq_coe_mul]

/-- **Negative control.** Over `ℂ`, dropping the conjugate from `kernelOperator_prodKernel`
gives a false formula: on a one-point probability space with `a = 1`, `b = i`, the two sides
pair against the constant `1` to `i` and `-i`. -/
theorem not_kernelOperator_prodKernel_noConj :
    ¬ ∀ a b : C(Unit, ℂ),
      kernelOperator (Measure.dirac ()) (prodKernel a b) =
        (innerSL ℂ (incl ℂ (Measure.dirac ()) b)).smulRight (incl ℂ (Measure.dirac ()) a) := by
  intro h
  set μ₀ : Measure Unit := Measure.dirac ()
  set one : C(Unit, ℂ) := ContinuousMap.const Unit 1
  set bI : C(Unit, ℂ) := ContinuousMap.const Unit Complex.I
  have heq := (kernelOperator_prodKernel μ₀ one bI).symm.trans (h one bI)
  have h1 := congrArg (fun T : Lp ℂ 2 μ₀ →L[ℂ] Lp ℂ 2 μ₀ =>
    ⟪incl ℂ μ₀ one, T (incl ℂ μ₀ one)⟫_ℂ) heq
  have hstar : star bI = ContinuousMap.const Unit (starRingEnd ℂ Complex.I) := rfl
  simp only [ContinuousLinearMap.smulRight_apply, innerSL_apply_apply, inner_smul_right] at h1
  rw [hstar, inner_incl_const, inner_incl_const, inner_incl_const] at h1
  simp only [probReal_univ, Complex.conj_I, map_neg, neg_neg, mul_one, one_mul, map_one,
    mul_neg, μ₀] at h1
  exact absurd (congrArg Complex.im h1) (by norm_num)

/-! ### The norm bound is attained -/

omit [MeasurableSpace X] [BorelSpace X] in
theorem norm_oneKernel_le : ‖(1 : C(X × X, 𝕜))‖ ≤ 1 :=
  (ContinuousMap.norm_le _ zero_le_one).2 fun p => by simp

/-- The squared L² norm of the constant function `1` is `μ(X)`. -/
theorem norm_incl_one_sq : ‖incl 𝕜 μ (1 : C(X, 𝕜))‖ ^ 2 = μ.real Set.univ := by
  rw [@norm_sq_eq_re_inner 𝕜]
  have h : ⟪incl 𝕜 μ (1 : C(X, 𝕜)), incl 𝕜 μ 1⟫_𝕜 =
      μ.real Set.univ * (starRingEnd 𝕜 1 * 1) :=
    inner_incl_const μ (1 : 𝕜) 1
  rw [h]
  simp

/-- The constant kernel `1` maps the constant function `1` to `μ(X) • 1`. -/
theorem kernelOperator_one_incl_one :
    kernelOperator μ (1 : C(X × X, 𝕜)) (incl 𝕜 μ 1) =
      ((μ.real Set.univ : ℝ) : 𝕜) • incl 𝕜 μ 1 := by
  have h1 : (1 : C(X × X, 𝕜)) = prodKernel 1 1 := by
    ext p
    simp
  rw [h1, kernelOperator_prodKernel, ContinuousLinearMap.smulRight_apply, innerSL_apply_apply,
    star_one]
  congr 1
  have h : ⟪incl 𝕜 μ (1 : C(X, 𝕜)), incl 𝕜 μ 1⟫_𝕜 =
      μ.real Set.univ * (starRingEnd 𝕜 1 * 1) :=
    inner_incl_const μ (1 : 𝕜) 1
  rw [h]
  simp

/-- **The constant kernel attains the norm bound**: `‖T_1‖ = μ(X)`, for every finite measure
(including the zero measure, where both sides vanish). -/
theorem norm_kernelOperator_one :
    ‖kernelOperator μ (1 : C(X × X, 𝕜))‖ = μ.real Set.univ := by
  apply le_antisymm
  · calc ‖kernelOperator μ (1 : C(X × X, 𝕜))‖ ≤ μ.real Set.univ * ‖(1 : C(X × X, 𝕜))‖ :=
          norm_kernelOperator_le μ 1
      _ ≤ μ.real Set.univ * 1 := mul_le_mul_of_nonneg_left norm_oneKernel_le measureReal_nonneg
      _ = μ.real Set.univ := mul_one _
  · have hT := (kernelOperator μ (1 : C(X × X, 𝕜))).le_opNorm (incl 𝕜 μ 1)
    rw [kernelOperator_one_incl_one, norm_smul, RCLike.norm_ofReal,
      abs_of_nonneg measureReal_nonneg] at hT
    rcases (norm_nonneg (incl 𝕜 μ (1 : C(X, 𝕜)))).eq_or_lt with h | h
    · have h2 := norm_incl_one_sq (𝕜 := 𝕜) μ
      rw [← h] at h2
      have h0 : μ.real Set.univ = 0 := by linarith
      rw [h0]
      exact norm_nonneg _
    · exact le_of_mul_le_mul_right hT h

/-- **The bound `norm_kernelOperator_le` is attained**: `‖T_1‖ = μ(X) · ‖1‖∞`, so its constant
cannot be lowered. On a nonempty `X`, `‖1‖∞ = 1`; on an empty `X` both sides are `0`. -/
theorem norm_kernelOperator_one_eq_bound :
    ‖kernelOperator μ (1 : C(X × X, 𝕜))‖ = μ.real Set.univ * ‖(1 : C(X × X, 𝕜))‖ := by
  rcases isEmpty_or_nonempty X with hX | hX
  · rw [norm_kernelOperator_one, Set.eq_empty_of_isEmpty Set.univ, measureReal_empty, zero_mul]
  · rw [norm_one, mul_one, norm_kernelOperator_one]

end PhysProof.ContinuousKernelCompact

/-! ## Checks, concrete instances and controls -/

namespace PhysProof.ContinuousKernelCompact

open MeasureTheory

#check @kernelOperator
#check @kernelOperator_coeFn
#check @norm_kernelOperator_le
#check @norm_kernelOperator_one_eq_bound
#check @kernelOperator_prodKernel
#check @finiteDimensional_range_of_mem_prodKernelSpan
#check @prodKernelAlgebra_dense
#check @kernelOperator_isCompactOperator
#check @isCompactOperator_of_coeFn
#check @kernelOperator_isSymmetric

-- Infinite-dimensional instance: complex L² of the unit interval with Lebesgue measure.
example (K : C(unitInterval × unitInterval, ℂ)) :
    IsCompactOperator (kernelOperator (volume : Measure unitInterval) K) :=
  kernelOperator_isCompactOperator _ K

-- Finite instance: real L² of two points with counting measure (a 2 × 2 matrix).
example (K : C(Fin 2 × Fin 2, ℝ)) :
    IsCompactOperator (kernelOperator (Measure.count : Measure (Fin 2)) K) :=
  kernelOperator_isCompactOperator _ K

-- Negative control: halving the norm bound is false. On a one-point probability space the
-- constant kernel has `‖T‖ = μ(X) · ‖K‖∞ = 1`.
example : ¬ ‖kernelOperator (Measure.dirac ()) (1 : C(Unit × Unit, ℂ))‖ ≤
    (1 / 2) * ((Measure.dirac ()).real Set.univ * ‖(1 : C(Unit × Unit, ℂ))‖) := by
  rw [← norm_kernelOperator_one_eq_bound, norm_kernelOperator_one]
  norm_num

-- Interface: for a real symmetric continuous kernel, compactness and symmetry discharge two of
-- the four hypotheses of the in-tree Perron–Frobenius existence theorem. `T ≠ 0` and
-- positivity of the quadratic form stay as hypotheses: they depend on the kernel.
example {Y : Type*} [TopologicalSpace Y] [CompactSpace Y] [T2Space Y]
    [SecondCountableTopology Y] [MeasurableSpace Y] [BorelSpace Y]
    (ν : Measure Y) [IsFiniteMeasure ν] (K : C(Y × Y, ℝ)) (hK : ∀ x y, K (y, x) = K (x, y))
    (hne : kernelOperator ν K ≠ 0)
    (hpos : ∀ f, 0 ≤ @inner ℝ _ _ (kernelOperator ν K f) f) :
    ∃ v, ‖v‖ = 1 ∧ kernelOperator ν K v = ‖kernelOperator ν K‖ • v :=
  PhysProof.Analysis.perronFrobenius_simpleLargestEigenvalue _
    (kernelOperator_isCompactOperator ν K)
    (kernelOperator_isSymmetric ν K fun x y => by simpa using hK x y) hne hpos

-- The four Perron–Frobenius hypotheses can all hold at once, so the interface above is not
-- vacuous: the constant kernel on `[0, 1]` (real, Lebesgue) is compact, symmetric, positive and
-- nonzero, and the theorem applies with nothing left open. It is a rank-one toy, not a
-- physical operator.
example : ∃ v, ‖v‖ = 1 ∧
    kernelOperator (volume : Measure unitInterval) (1 : C(unitInterval × unitInterval, ℝ)) v =
      ‖kernelOperator (volume : Measure unitInterval)
        (1 : C(unitInterval × unitInterval, ℝ))‖ • v := by
  refine PhysProof.Analysis.perronFrobenius_simpleLargestEigenvalue _
    (kernelOperator_isCompactOperator _ _)
    (kernelOperator_isSymmetric _ _ fun x y => by simp) ?_ ?_
  · intro h
    have h1 := norm_kernelOperator_one (𝕜 := ℝ) (volume : Measure unitInterval)
    rw [h, norm_zero] at h1
    simp at h1
  · intro f
    have h1 : (1 : C(unitInterval × unitInterval, ℝ)) = prodKernel 1 1 := by
      ext p
      simp
    rw [h1, kernelOperator_prodKernel, ContinuousLinearMap.smulRight_apply, innerSL_apply_apply,
      real_inner_smul_left, star_one]
    exact mul_self_nonneg _

assert_pure_kernel applyFn_eq_integral
assert_pure_kernel kernelOperator
assert_pure_kernel kernelOperator_coeFn
assert_pure_kernel norm_kernelOperator_le
assert_pure_kernel norm_kernelOperator_one
assert_pure_kernel norm_kernelOperator_one_eq_bound
assert_pure_kernel eq_kernelOperator_of_coeFn
assert_pure_kernel kernelOperatorCLM
assert_pure_kernel kernelOperator_prodKernel
assert_pure_kernel isCompactOperator_kernelOperator_prodKernel
assert_pure_kernel finiteDimensional_range_of_mem_prodKernelSpan
assert_pure_kernel prodKernelAlgebra_separatesPoints
assert_pure_kernel prodKernelAlgebra_dense
assert_pure_kernel kernelOperator_isCompactOperator
assert_pure_kernel isCompactOperator_of_coeFn
assert_pure_kernel inner_kernelOperator_eq_integral
assert_pure_kernel kernelOperator_isSymmetric
assert_pure_kernel not_kernelOperator_prodKernel_noConj

#print axioms kernelOperator_isCompactOperator
#print axioms isCompactOperator_of_coeFn
#print axioms norm_kernelOperator_le
#print axioms norm_kernelOperator_one_eq_bound
#print axioms finiteDimensional_range_of_mem_prodKernelSpan
#print axioms kernelOperator_isSymmetric
#print axioms not_kernelOperator_prodKernel_noConj

end PhysProof.ContinuousKernelCompact
