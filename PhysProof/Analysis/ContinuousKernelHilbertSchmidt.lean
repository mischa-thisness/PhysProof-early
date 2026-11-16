import PhysProof.Analysis.ContinuousKernelCompact
import PhysProof.Analysis.HilbertSchmidt
import PhysProof.Util.AssertPureKernel
import Mathlib.Topology.UniformSpace.Dini
import Mathlib.Analysis.Fourier.AddCircle

/-!
# Integral operators with a continuous kernel on a compact space are Hilbert–Schmidt

Let `X` be a compact space with its Borel σ-algebra and a finite measure `μ`, and let
`K : C(X × X, 𝕜)` be a continuous kernel (`𝕜 = ℝ` or `ℂ`). `PhysProof.ContinuousKernelCompact`
built the integral operator `T_K = kernelOperator μ K` on `L²(μ)`,

  `(T_K f)(x) = ∫ K(x, y) f(y) dμ(y) = ⟪row x, f⟫`,  `row x = conj K(x, ·)`,

and proved it compact by Stone–Weierstrass. This module proves the Hilbert–Schmidt property and
computes the Hilbert–Schmidt norm.

## What is proved

For any `RCLike` field `𝕜` and any compact `X` (no Hausdorff hypothesis):

* `sum_norm_sq_kernelOperator_le`: for **every** orthonormal family `v` in `L²(μ)` (any index
  type) and every finite set `s` of indices, `∑_{i∈s} ‖T_K vᵢ‖² ≤ μ(X) · (‖incl‖ · ‖K‖∞)²`,
  where `incl : C(X, 𝕜) → L²(μ)`. `sum_norm_sq_kernelOperator_le_sq` weakens the constant to
  `(μ(X) · ‖K‖∞)²`. Proof: Bessel's inequality for `row x` at each point, then integrate.
* `summable_norm_sq_kernelOperator`, `tsum_norm_sq_kernelOperator_le`: hence `‖T_K vᵢ‖²` is
  summable over every orthonormal family, with the same bound on the sum.
* `hasSum_norm_sq_kernelOperator`, `hasSum_norm_sq_kernelOperator_eq_integral_kernel`: for
  every Hilbert basis `b`, `∑ᵢ ‖T_K bᵢ‖² = ∫ ‖row x‖² dμ(x) = ∫∫ |K(x, y)|² dμ(y) dμ(x)`
  (iterated integral; Reed–Simon Thm VI.23). Proof: Parseval for `row x` at each point; the
  partial sums are continuous in `x` and increase along finite index sets, so by Dini's theorem
  they converge uniformly on the compact `X`, and their integrals converge. No countability of
  the basis is used. `tsum_norm_sq_kernelOperator_eq`: the sum does not depend on the basis.

With complex scalars and `X : Type`, for the in-tree predicates of
`PhysProof.Analysis.HilbertSchmidt`:

* `kernelOperator_isHilbertSchmidt`: `IsHilbertSchmidt (kernelOperator μ K)`. That predicate
  asks for summability along **some** Hilbert basis indexed by a `Type`; the summability above
  holds along every orthonormal family. The basis is `exists_hilbertBasis`, whose index set lives
  in `Type` because `L²(μ)` does when `X : Type`.
* `isHilbertSchmidt_of_coeFn`: the same for any bounded operator with that integral action.
* `kernelOperator_comp_isTraceClass`: `IsTraceClass (T_K ∘ T_L)` for continuous `K`, `L`.
* `kernelOperator_isCompactOperator_viaHilbertSchmidt`: `T_K` is compact, through
  `PhysProof.Analysis.hilbertSchmidt_isCompact`, **without** the `T2Space X` hypothesis of
  `ContinuousKernelCompact.kernelOperator_isCompactOperator` (whose Stone–Weierstrass proof
  uses Urysohn). This covers complex scalars and `X : Type` only; the real case is unchanged.

## Controls (end of file)

* Positive instances: complex `L²` of the unit interval (trace class of a product) and of the
  circle `AddCircle T` with normalized Haar measure, an infinite-dimensional space (the Fourier
  basis is an infinite orthonormal family). On the circle the constant kernel `1` has
  `∑ᵢ ‖T₁ bᵢ‖² = 1` for every Hilbert basis (`tsum_norm_sq_kernelOperator_one_circle`).
* `not_isHilbertSchmidt_id_circle`: the identity on `L²` of the circle is **not**
  Hilbert–Schmidt (every Hilbert basis is infinite), so the predicate has content there.
  Consequently (`id_ne_kernelOperator_circle`) the identity is not `T_K` for any continuous
  `K`: the theorem fails for the delta "kernel", which is not continuous.
* `not_sum_norm_sq_le_of_not_orthonormal`: dropping orthonormality breaks the bound. On a
  one-point probability space the unit vector `1` repeated twice gives `∑ ‖T₁ vᵢ‖² = 2 > 1`.
* `not_sum_norm_sq_le_half`: the constant `(μ(X) · ‖K‖∞)²` cannot be halved; the constant
  kernel on a one-point probability space attains it.
* `Indiscrete2`: two points with the indiscrete topology, compact and not Hausdorff
  (`not_t2Space_indiscrete2`), where the Hilbert–Schmidt route gives compactness. Its `L²` space
  for a Dirac measure is one-dimensional, so the instance only shows the hypotheses are met
  there; it is not a hard case.

## Scope: what is not proved here

* `IsTraceClass` in `PhysProof.Analysis.HilbertSchmidt` is "a product of two Hilbert–Schmidt
  operators". The tree has no trace functional on it, so no trace formula
  `Tr(T_K ∘ T_L) = ∫∫ K(x, y) L(y, x)`, no Mercer theorem and no statement about eigenvalues,
  their summability or a spectral gap is proved here.
* The Hilbert–Schmidt norm is computed as an iterated integral. Equality with the integral of
  `|K|²` against the product measure `μ ⊗ μ` would need Fubini, hence measurability of `K` for
  the product σ-algebra (for instance a second-countable `X`); it is not stated.
* `continuousKernel_hilbertSchmidtNorm_finite` in `PhysProof.Analysis.HilbertSchmidt` bounds
  the row integrals `∫ |K(x, y)|² dμ(y)` only; it is not about an operator. This module does not
  change it or its docstring.
* No physical operator is treated. Applications (for instance to the glued Wilson kernel of
  `PhysProof.WilsonTransferL2`, whose complex operator is identified with `kernelOperator` in
  `PhysProof.Physics.QFT.Constructive.WilsonTransferL2Compact`) belong in a `Physics`-layer
  module; this one imports nothing from `Physics`.

## References

* M. Reed and B. Simon, *Methods of Modern Mathematical Physics I*, Thms VI.22–VI.23
  (Hilbert–Schmidt operators; integral operators with square-integrable kernels).
* M. Reed and B. Simon, *Methods of Modern Mathematical Physics I*, §VI.6 (trace class and
  Hilbert–Schmidt operators; a product of two Hilbert–Schmidt operators is trace class).
* U. Dini's theorem on monotone convergence of continuous functions on a compact space, as
  formalized in Mathlib (`Monotone.tendstoUniformly_of_forall_tendsto`).
-/

noncomputable section

namespace PhysProof.ContinuousKernelHilbertSchmidt

open MeasureTheory Filter Topology PhysProof.ContinuousKernelCompact
open scoped InnerProductSpace ENNReal

variable {𝕜 : Type*} [RCLike 𝕜]
variable {X : Type*} [TopologicalSpace X] [CompactSpace X] [MeasurableSpace X] [BorelSpace X]
variable (μ : Measure X) [IsFiniteMeasure μ]

/-! ### `L²` norms of continuous functions -/

/-- The squared `L²` norm of a continuous function is the integral of `|g|²`. -/
theorem norm_incl_sq_eq_integral (g : C(X, 𝕜)) :
    ‖incl 𝕜 μ g‖ ^ 2 = ∫ x, ‖g x‖ ^ 2 ∂μ := by
  rw [@norm_sq_eq_re_inner 𝕜, L2.inner_def]
  have h : (fun x => ⟪(incl 𝕜 μ g : X → 𝕜) x, (incl 𝕜 μ g : X → 𝕜) x⟫_𝕜) =ᵐ[μ]
      fun x => ((‖g x‖ ^ 2 : ℝ) : 𝕜) := by
    filter_upwards [ContinuousMap.coeFn_toLp (E := 𝕜) (p := 2) μ (𝕜 := 𝕜) g] with x hx
    rw [hx, inner_self_eq_norm_sq_to_K]
    push_cast
    rfl
  rw [integral_congr_ae h, integral_ofReal, RCLike.ofReal_re]

/-- `‖T_K f‖² = ∫ |⟪row x, f⟫|² dμ(x)`: the output of `T_K` is the continuous function
`x ↦ ⟪row x, f⟫`. -/
theorem norm_kernelOperator_apply_sq (K : C(X × X, 𝕜)) (f : Lp 𝕜 2 μ) :
    ‖kernelOperator μ K f‖ ^ 2 = ∫ x, ‖⟪row μ K x, f⟫_𝕜‖ ^ 2 ∂μ :=
  norm_incl_sq_eq_integral μ (toCont μ K f)

/-- `‖row x‖² = ∫ |K(x, y)|² dμ(y)`. -/
theorem norm_row_sq_eq_integral (K : C(X × X, 𝕜)) (x : X) :
    ‖row μ K x‖ ^ 2 = ∫ y, ‖K (x, y)‖ ^ 2 ∂μ := by
  unfold row
  rw [norm_incl_sq_eq_integral]
  refine integral_congr_ae (Eventually.of_forall fun y => ?_)
  simp [ContinuousMap.curry_apply]

theorem integrable_norm_inner_row_sq (K : C(X × X, 𝕜)) (f : Lp 𝕜 2 μ) :
    Integrable (fun x => ‖⟪row μ K x, f⟫_𝕜‖ ^ 2) μ :=
  ((continuous_applyFn μ K f).norm.pow 2).integrable_of_hasCompactSupport
    (HasCompactSupport.of_compactSpace _)

theorem integrable_norm_row_sq (K : C(X × X, 𝕜)) :
    Integrable (fun x => ‖row μ K x‖ ^ 2) μ :=
  ((continuous_row μ K).norm.pow 2).integrable_of_hasCompactSupport
    (HasCompactSupport.of_compactSpace _)

/-! ### Bessel: the bound along every orthonormal family -/

/-- Bessel's inequality for `row x`, at each point `x`. -/
theorem sum_norm_inner_row_sq_le (K : C(X × X, 𝕜)) {ι : Type*} {v : ι → Lp 𝕜 2 μ}
    (hv : Orthonormal 𝕜 v) (s : Finset ι) (x : X) :
    ∑ i ∈ s, ‖⟪row μ K x, v i⟫_𝕜‖ ^ 2 ≤ (‖incl 𝕜 μ‖ * ‖K‖) ^ 2 := by
  have h1 : ∑ i ∈ s, ‖⟪row μ K x, v i⟫_𝕜‖ ^ 2 = ∑ i ∈ s, ‖⟪v i, row μ K x⟫_𝕜‖ ^ 2 :=
    Finset.sum_congr rfl fun _ _ => by rw [norm_inner_symm]
  rw [h1]
  refine (hv.sum_inner_products_le (row μ K x)).trans ?_
  gcongr
  exact norm_row_le μ K x

/-- **Finite Hilbert–Schmidt sums are bounded.** For every orthonormal family `v` in `L²(μ)`
and every finite set `s` of indices, `∑_{i∈s} ‖T_K vᵢ‖² ≤ μ(X) · (‖incl‖ · ‖K‖∞)²`. -/
theorem sum_norm_sq_kernelOperator_le (K : C(X × X, 𝕜)) {ι : Type*} {v : ι → Lp 𝕜 2 μ}
    (hv : Orthonormal 𝕜 v) (s : Finset ι) :
    ∑ i ∈ s, ‖kernelOperator μ K (v i)‖ ^ 2 ≤ μ.real Set.univ * (‖incl 𝕜 μ‖ * ‖K‖) ^ 2 := by
  simp_rw [norm_kernelOperator_apply_sq]
  rw [← integral_finsetSum s fun i _ => integrable_norm_inner_row_sq μ K (v i)]
  calc ∫ x, ∑ i ∈ s, ‖⟪row μ K x, v i⟫_𝕜‖ ^ 2 ∂μ ≤ ∫ _x, (‖incl 𝕜 μ‖ * ‖K‖) ^ 2 ∂μ :=
        integral_mono_of_nonneg (Eventually.of_forall fun x => by positivity)
          (integrable_const _)
          (Eventually.of_forall fun x => sum_norm_inner_row_sq_le μ K hv s x)
    _ = μ.real Set.univ * (‖incl 𝕜 μ‖ * ‖K‖) ^ 2 := by
        rw [integral_const, smul_eq_mul]

/-- The same bound with the constant `(μ(X) · ‖K‖∞)²`, using `‖incl‖² ≤ μ(X)`. -/
theorem sum_norm_sq_kernelOperator_le_sq (K : C(X × X, 𝕜)) {ι : Type*} {v : ι → Lp 𝕜 2 μ}
    (hv : Orthonormal 𝕜 v) (s : Finset ι) :
    ∑ i ∈ s, ‖kernelOperator μ K (v i)‖ ^ 2 ≤ (μ.real Set.univ * ‖K‖) ^ 2 := by
  refine (sum_norm_sq_kernelOperator_le μ K hv s).trans ?_
  have hincl := norm_incl_sq_le (𝕜 := 𝕜) μ
  have hμ : 0 ≤ μ.real Set.univ := measureReal_nonneg
  calc μ.real Set.univ * (‖incl 𝕜 μ‖ * ‖K‖) ^ 2
      = μ.real Set.univ * (‖incl 𝕜 μ‖ ^ 2 * ‖K‖ ^ 2) := by ring
    _ ≤ μ.real Set.univ * (μ.real Set.univ * ‖K‖ ^ 2) := by gcongr
    _ = (μ.real Set.univ * ‖K‖) ^ 2 := by ring

/-- **Hilbert–Schmidt summability along every orthonormal family.** -/
theorem summable_norm_sq_kernelOperator (K : C(X × X, 𝕜)) {ι : Type*} {v : ι → Lp 𝕜 2 μ}
    (hv : Orthonormal 𝕜 v) :
    Summable fun i => ‖kernelOperator μ K (v i)‖ ^ 2 :=
  summable_of_sum_le (fun _ => sq_nonneg _) (sum_norm_sq_kernelOperator_le μ K hv)

theorem tsum_norm_sq_kernelOperator_le (K : C(X × X, 𝕜)) {ι : Type*} {v : ι → Lp 𝕜 2 μ}
    (hv : Orthonormal 𝕜 v) :
    ∑' i, ‖kernelOperator μ K (v i)‖ ^ 2 ≤ μ.real Set.univ * (‖incl 𝕜 μ‖ * ‖K‖) ^ 2 :=
  tsum_le_of_sum_le' (by positivity) (sum_norm_sq_kernelOperator_le μ K hv)

/-! ### Parseval and Dini: the Hilbert–Schmidt norm is the `L²` norm of the kernel -/

section Parseval

variable {ι : Type*} (b : HilbertBasis ι 𝕜 (Lp 𝕜 2 μ))

/-- Parseval's identity for `row x` in a Hilbert basis, at each point `x`. -/
theorem hasSum_norm_inner_row_sq (K : C(X × X, 𝕜)) (x : X) :
    HasSum (fun i => ‖⟪row μ K x, b i⟫_𝕜‖ ^ 2) (‖row μ K x‖ ^ 2) := by
  have h := RCLike.hasSum_re _ (b.hasSum_inner_mul_inner (row μ K x) (row μ K x))
  convert h using 1
  · ext i
    rw [← inner_conj_symm (b i) (row μ K x), RCLike.mul_conj]
    norm_cast
  · exact (inner_self_eq_norm_sq (𝕜 := 𝕜) (row μ K x)).symm

/-- **Dini.** The partial Parseval sums converge to `‖row x‖²` uniformly on the compact `X`,
along the directed set of finite index sets. -/
theorem tendstoUniformly_sum_norm_inner_row_sq (K : C(X × X, 𝕜)) :
    TendstoUniformly (fun (s : Finset ι) (x : X) => ∑ i ∈ s, ‖⟪row μ K x, b i⟫_𝕜‖ ^ 2)
      (fun x => ‖row μ K x‖ ^ 2) atTop := by
  refine Monotone.tendstoUniformly_of_forall_tendsto (fun s => ?_) (fun s t hst x => ?_)
    ((continuous_row μ K).norm.pow 2) (fun x => hasSum_norm_inner_row_sq μ b K x)
  · exact continuous_finsetSum _ fun i _ =>
      ((continuous_row μ K).inner continuous_const).norm.pow 2
  · exact Finset.sum_le_sum_of_subset_of_nonneg hst fun i _ _ => sq_nonneg _

/-- **The Hilbert–Schmidt sum, exactly.** For every Hilbert basis `b` of `L²(μ)`,
`∑ᵢ ‖T_K bᵢ‖² = ∫ ‖row x‖² dμ(x)`. The basis may be uncountable. -/
theorem hasSum_norm_sq_kernelOperator (K : C(X × X, 𝕜)) :
    HasSum (fun i => ‖kernelOperator μ K (b i)‖ ^ 2) (∫ x, ‖row μ K x‖ ^ 2 ∂μ) := by
  have hU := tendstoUniformly_sum_norm_inner_row_sq μ b K
  have hs : ∀ s : Finset ι, ∑ i ∈ s, ‖kernelOperator μ K (b i)‖ ^ 2 =
      ∫ x, ∑ i ∈ s, ‖⟪row μ K x, b i⟫_𝕜‖ ^ 2 ∂μ := by
    intro s
    simp_rw [norm_kernelOperator_apply_sq]
    rw [integral_finsetSum s fun i _ => integrable_norm_inner_row_sq μ K (b i)]
  change Tendsto (fun s : Finset ι => ∑ i ∈ s, ‖kernelOperator μ K (b i)‖ ^ 2) atTop _
  simp_rw [hs]
  rw [Metric.tendsto_nhds]
  intro ε hε
  have hμ : 0 ≤ μ.real Set.univ := measureReal_nonneg
  have hδ : 0 < ε / (μ.real Set.univ + 1) := by positivity
  filter_upwards [Metric.tendstoUniformly_iff.1 hU _ hδ] with s hs
  rw [Real.dist_eq, ← integral_sub (integrable_finsetSum s fun i _ =>
    integrable_norm_inner_row_sq μ K (b i)) (integrable_norm_row_sq μ K), ← Real.norm_eq_abs]
  calc ‖∫ x, ((∑ i ∈ s, ‖⟪row μ K x, b i⟫_𝕜‖ ^ 2) - ‖row μ K x‖ ^ 2) ∂μ‖
      ≤ ε / (μ.real Set.univ + 1) * μ.real Set.univ := by
        refine norm_integral_le_of_norm_le_const (Eventually.of_forall fun x => ?_)
        have := hs x
        rw [Real.dist_eq] at this
        rw [Real.norm_eq_abs, abs_sub_comm]
        exact this.le
    _ < ε := by
        rw [div_mul_eq_mul_div, div_lt_iff₀ (by positivity)]
        nlinarith

/-- **Reed–Simon VI.23 for continuous kernels.** For every Hilbert basis `b` of `L²(μ)`,
`∑ᵢ ‖T_K bᵢ‖² = ∫ (∫ |K(x, y)|² dμ(y)) dμ(x)`. -/
theorem hasSum_norm_sq_kernelOperator_eq_integral_kernel (K : C(X × X, 𝕜)) :
    HasSum (fun i => ‖kernelOperator μ K (b i)‖ ^ 2) (∫ x, ∫ y, ‖K (x, y)‖ ^ 2 ∂μ ∂μ) := by
  rw [show (∫ x, ∫ y, ‖K (x, y)‖ ^ 2 ∂μ ∂μ) = ∫ x, ‖row μ K x‖ ^ 2 ∂μ from
    integral_congr_ae (Eventually.of_forall fun x => (norm_row_sq_eq_integral μ K x).symm)]
  exact hasSum_norm_sq_kernelOperator μ b K

/-- The Hilbert–Schmidt sum of `T_K` is the same in any two Hilbert bases. -/
theorem tsum_norm_sq_kernelOperator_eq (K : C(X × X, 𝕜)) {κ : Type*}
    (b' : HilbertBasis κ 𝕜 (Lp 𝕜 2 μ)) :
    ∑' i, ‖kernelOperator μ K (b i)‖ ^ 2 = ∑' j, ‖kernelOperator μ K (b' j)‖ ^ 2 := by
  rw [(hasSum_norm_sq_kernelOperator μ b K).tsum_eq,
    (hasSum_norm_sq_kernelOperator μ b' K).tsum_eq]

end Parseval

end PhysProof.ContinuousKernelHilbertSchmidt

/-! ### The in-tree predicates (complex scalars, `X : Type`) -/

namespace PhysProof.ContinuousKernelHilbertSchmidt

open MeasureTheory PhysProof.ContinuousKernelCompact PhysProof.Analysis

variable {X : Type} [TopologicalSpace X] [CompactSpace X] [MeasurableSpace X] [BorelSpace X]
variable (μ : Measure X) [IsFiniteMeasure μ]

/-- **Continuous-kernel integral operators are Hilbert–Schmidt** in the sense of
`PhysProof.Analysis.IsHilbertSchmidt`. The predicate asks for one Hilbert basis indexed by a
`Type`; `exists_hilbertBasis` supplies it, and `summable_norm_sq_kernelOperator` gives
summability along it (indeed along every orthonormal family). No Hausdorff hypothesis. -/
theorem kernelOperator_isHilbertSchmidt (K : C(X × X, ℂ)) :
    IsHilbertSchmidt (kernelOperator μ K) := by
  obtain ⟨w, b, -⟩ := exists_hilbertBasis ℂ (Lp ℂ 2 μ)
  exact ⟨w, b, summable_norm_sq_kernelOperator μ K b.orthonormal⟩

/-- Any bounded operator on `L²(μ)` whose action is integration against a continuous kernel is
Hilbert–Schmidt, however it was constructed. -/
theorem isHilbertSchmidt_of_coeFn (K : C(X × X, ℂ)) (T : Lp ℂ 2 μ →L[ℂ] Lp ℂ 2 μ)
    (hT : ∀ f : Lp ℂ 2 μ, T f =ᵐ[μ] fun x => ∫ y, K (x, y) * f y ∂μ) :
    IsHilbertSchmidt T := by
  rw [eq_kernelOperator_of_coeFn μ K T hT]
  exact kernelOperator_isHilbertSchmidt μ K

/-- **The product of two continuous-kernel integral operators is trace class** in the sense of
`PhysProof.Analysis.IsTraceClass` (a product of two Hilbert–Schmidt operators). No trace
functional or trace formula is asserted. -/
theorem kernelOperator_comp_isTraceClass (K L : C(X × X, ℂ)) :
    IsTraceClass ((kernelOperator μ K).comp (kernelOperator μ L)) :=
  ⟨kernelOperator μ K, kernelOperator μ L, kernelOperator_isHilbertSchmidt μ K,
    kernelOperator_isHilbertSchmidt μ L, fun _ => rfl⟩

/-- **Compactness without the Hausdorff hypothesis**, over `ℂ`, through
`hilbertSchmidt_isCompact`. `ContinuousKernelCompact.kernelOperator_isCompactOperator`
assumes `T2Space X` for its Stone–Weierstrass proof; this route does not need it. -/
theorem kernelOperator_isCompactOperator_viaHilbertSchmidt (K : C(X × X, ℂ)) :
    IsCompactOperator (kernelOperator μ K) :=
  hilbertSchmidt_isCompact _ (kernelOperator_isHilbertSchmidt μ K)

end PhysProof.ContinuousKernelHilbertSchmidt

/-! ## Checks, concrete instances and controls -/

namespace PhysProof.ContinuousKernelHilbertSchmidt

open MeasureTheory PhysProof.ContinuousKernelCompact PhysProof.Analysis AddCircle

#check @sum_norm_sq_kernelOperator_le
#check @sum_norm_sq_kernelOperator_le_sq
#check @summable_norm_sq_kernelOperator
#check @hasSum_norm_sq_kernelOperator_eq_integral_kernel
#check @tsum_norm_sq_kernelOperator_eq
#check @kernelOperator_isHilbertSchmidt
#check @kernelOperator_comp_isTraceClass
#check @kernelOperator_isCompactOperator_viaHilbertSchmidt

-- Positive instance: two continuous kernels on the unit interval (Lebesgue measure) give a
-- trace-class product on complex `L²`.
example (K L : C(unitInterval × unitInterval, ℂ)) :
    IsTraceClass ((kernelOperator (volume : Measure unitInterval) K).comp
      (kernelOperator (volume : Measure unitInterval) L)) :=
  kernelOperator_comp_isTraceClass _ K L

-- Positive instance on the circle, along the Fourier basis (an infinite orthonormal family).
example {T : ℝ} [Fact (0 < T)] (K : C(AddCircle T × AddCircle T, ℂ)) :
    Summable fun n : ℤ => ‖kernelOperator haarAddCircle K (fourierBasis n)‖ ^ 2 :=
  summable_norm_sq_kernelOperator _ K fourierBasis.orthonormal

/-- **Positive control for the identity.** On the circle with normalized Haar measure, the
constant kernel `1` (a rank-one operator by `ContinuousKernelCompact.kernelOperator_prodKernel`)
has Hilbert–Schmidt sum exactly `1`, in every Hilbert basis. -/
theorem tsum_norm_sq_kernelOperator_one_circle {T : ℝ} [Fact (0 < T)] {ι : Type*}
    (b : HilbertBasis ι ℂ (Lp ℂ 2 (haarAddCircle (T := T)))) :
    ∑' i, ‖kernelOperator haarAddCircle (1 : C(AddCircle T × AddCircle T, ℂ)) (b i)‖ ^ 2 = 1 := by
  rw [(hasSum_norm_sq_kernelOperator_eq_integral_kernel _ b _).tsum_eq]
  simp [probReal_univ]

/-- On an infinite-dimensional complex Hilbert space, every Hilbert basis has an infinite index
set. Used for the control below. -/
theorem infinite_of_hilbertBasis {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H] {ι κ : Type*} [Infinite κ] {v : κ → H} (hv : Orthonormal ℂ v)
    (b : HilbertBasis ι ℂ H) : Infinite ι := by
  by_contra hfin
  rw [not_infinite_iff_finite] at hfin
  have : Fintype ι := Fintype.ofFinite ι
  have : FiniteDimensional ℂ H := Module.Finite.of_basis b.toOrthonormalBasis.toBasis
  have : Finite κ := hv.linearIndependent.finite
  exact not_finite κ

/-- **Negative control: the predicate has content.** The identity on `L²` of the circle is not
Hilbert–Schmidt: every Hilbert basis is infinite, and each basis vector has norm `1`. -/
theorem not_isHilbertSchmidt_id_circle {T : ℝ} [Fact (0 < T)] :
    ¬ IsHilbertSchmidt (ContinuousLinearMap.id ℂ (Lp ℂ 2 (haarAddCircle (T := T)))) := by
  rintro ⟨ι, b, hb⟩
  have : Infinite ι := infinite_of_hilbertBasis fourierBasis.orthonormal b
  have h1 : (fun n => ‖ContinuousLinearMap.id ℂ _ (b n)‖ ^ 2) = fun _ : ι => (1 : ℝ) := by
    funext n
    rw [ContinuousLinearMap.id_apply, b.orthonormal.1 n, one_pow]
  rw [h1] at hb
  have : Finite ι := Finite.of_summable_const one_pos hb
  exact not_finite ι

/-- **The identity on `L²` of the circle is not a continuous-kernel integral operator.** Its
"kernel" is the delta function, which is not continuous; the Hilbert–Schmidt theorem rules it
out. -/
theorem id_ne_kernelOperator_circle {T : ℝ} [Fact (0 < T)]
    (K : C(AddCircle T × AddCircle T, ℂ)) :
    ContinuousLinearMap.id ℂ (Lp ℂ 2 (haarAddCircle (T := T))) ≠ kernelOperator haarAddCircle K :=
  fun h => not_isHilbertSchmidt_id_circle (h ▸ kernelOperator_isHilbertSchmidt _ K)

/-- **Negative control: orthonormality is load-bearing.** On a one-point probability space the
constant kernel maps the unit vector `1` to itself. The family that repeats it twice is not
orthonormal, and its sum `2` exceeds the bound, which is at most `1`. -/
theorem not_sum_norm_sq_le_of_not_orthonormal :
    ¬ ∀ v : Fin 2 → Lp ℂ 2 (Measure.dirac ()),
      ∑ i, ‖kernelOperator (Measure.dirac ()) (1 : C(Unit × Unit, ℂ)) (v i)‖ ^ 2 ≤
        (Measure.dirac ()).real Set.univ *
          (‖incl ℂ (Measure.dirac ())‖ * ‖(1 : C(Unit × Unit, ℂ))‖) ^ 2 := by
  intro h
  have h1 := h fun _ => incl ℂ (Measure.dirac ()) 1
  have hμ : (Measure.dirac ()).real (Set.univ : Set Unit) = 1 := probReal_univ
  have hT : ‖kernelOperator (Measure.dirac ()) (1 : C(Unit × Unit, ℂ))
      (incl ℂ (Measure.dirac ()) 1)‖ ^ 2 = 1 := by
    rw [kernelOperator_one_incl_one, norm_smul, mul_pow, norm_incl_one_sq, hμ]
    simp
  simp only [hT, Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul,
    Nat.cast_ofNat, mul_one] at h1
  have hi := norm_incl_sq_le (𝕜 := ℂ) (Measure.dirac ())
  have hk := norm_oneKernel_le (𝕜 := ℂ) (X := Unit)
  rw [hμ] at h1 hi
  have hk2 : ‖(1 : C(Unit × Unit, ℂ))‖ ^ 2 ≤ 1 := pow_le_one₀ (norm_nonneg _) hk
  have hb : (‖incl ℂ (Measure.dirac ())‖ * ‖(1 : C(Unit × Unit, ℂ))‖) ^ 2 ≤ 1 := by
    rw [mul_pow]
    have := mul_le_mul hi hk2 (by positivity) zero_le_one
    linarith
  linarith

/-- On a one-point probability space the constant function `1` is a unit vector. -/
theorem orthonormal_incl_one_dirac :
    Orthonormal ℂ fun _ : Unit => incl ℂ (Measure.dirac ()) (1 : C(Unit, ℂ)) := by
  refine ⟨fun _ => ?_, fun i j hij => absurd (Subsingleton.elim i j) hij⟩
  have h := norm_incl_one_sq (𝕜 := ℂ) (Measure.dirac ())
  rw [probReal_univ] at h
  nlinarith [norm_nonneg (incl ℂ (Measure.dirac ()) (1 : C(Unit, ℂ)))]

/-- **Negative control: the constant `(μ(X) · ‖K‖∞)²` cannot be halved.** On a one-point
probability space the constant kernel and the unit vector `1` attain it: the sum is `1`, half
the bound is at most `1 / 2`. -/
theorem not_sum_norm_sq_le_half :
    ¬ ∀ v : Unit → Lp ℂ 2 (Measure.dirac ()), Orthonormal ℂ v →
      ∑ i, ‖kernelOperator (Measure.dirac ()) (1 : C(Unit × Unit, ℂ)) (v i)‖ ^ 2 ≤
        (1 / 2) * ((Measure.dirac ()).real Set.univ * ‖(1 : C(Unit × Unit, ℂ))‖) ^ 2 := by
  intro h
  have h1 := h _ orthonormal_incl_one_dirac
  have hμ : (Measure.dirac ()).real (Set.univ : Set Unit) = 1 := probReal_univ
  have hT : ‖kernelOperator (Measure.dirac ()) (1 : C(Unit × Unit, ℂ))
      (incl ℂ (Measure.dirac ()) 1)‖ ^ 2 = 1 := by
    rw [kernelOperator_one_incl_one, norm_smul, mul_pow, norm_incl_one_sq, hμ]
    simp
  simp only [hT, Finset.univ_unique, Finset.sum_singleton, hμ, one_mul] at h1
  have hk := norm_oneKernel_le (𝕜 := ℂ) (X := Unit)
  have hk2 : ‖(1 : C(Unit × Unit, ℂ))‖ ^ 2 ≤ 1 := pow_le_one₀ (norm_nonneg _) hk
  linarith

/-- Two points with the indiscrete topology: compact (finite), not Hausdorff. -/
structure Indiscrete2 : Type where
  /-- The underlying point. -/
  val : Bool

instance : TopologicalSpace Indiscrete2 := ⊤
instance : Finite Indiscrete2 :=
  Finite.of_injective Indiscrete2.val fun x y h => by cases x; cases y; cases h; rfl
instance : MeasurableSpace Indiscrete2 := borel Indiscrete2
instance : BorelSpace Indiscrete2 := ⟨rfl⟩

theorem not_t2Space_indiscrete2 : ¬ T2Space Indiscrete2 := by
  intro _
  have hne : (⟨true⟩ : Indiscrete2) ≠ ⟨false⟩ := fun h => by cases h
  obtain ⟨u, v, hu, hv, hxu, hyv, huv⟩ := t2_separation hne
  rcases (TopologicalSpace.isOpen_top_iff u).1 hu with rfl | rfl
  · exact hxu
  rcases (TopologicalSpace.isOpen_top_iff v).1 hv with rfl | rfl
  · exact hyv
  exact Set.disjoint_left.1 huv (Set.mem_univ (⟨true⟩ : Indiscrete2)) (Set.mem_univ _)

-- The Hilbert–Schmidt route gives compactness on this non-Hausdorff compact space, where
-- `ContinuousKernelCompact.kernelOperator_isCompactOperator` does not apply. (Its `L²` space is
-- one-dimensional; the instance only shows that the hypotheses are met.)
example (K : C(Indiscrete2 × Indiscrete2, ℂ)) :
    IsCompactOperator (kernelOperator (Measure.dirac (⟨true⟩ : Indiscrete2)) K) :=
  kernelOperator_isCompactOperator_viaHilbertSchmidt _ K

end PhysProof.ContinuousKernelHilbertSchmidt

namespace PhysProof.ContinuousKernelHilbertSchmidt

assert_pure_kernel norm_incl_sq_eq_integral
assert_pure_kernel norm_kernelOperator_apply_sq
assert_pure_kernel norm_row_sq_eq_integral
assert_pure_kernel sum_norm_inner_row_sq_le
assert_pure_kernel sum_norm_sq_kernelOperator_le
assert_pure_kernel sum_norm_sq_kernelOperator_le_sq
assert_pure_kernel summable_norm_sq_kernelOperator
assert_pure_kernel tsum_norm_sq_kernelOperator_le
assert_pure_kernel hasSum_norm_inner_row_sq
assert_pure_kernel tendstoUniformly_sum_norm_inner_row_sq
assert_pure_kernel hasSum_norm_sq_kernelOperator
assert_pure_kernel hasSum_norm_sq_kernelOperator_eq_integral_kernel
assert_pure_kernel tsum_norm_sq_kernelOperator_eq
assert_pure_kernel kernelOperator_isHilbertSchmidt
assert_pure_kernel isHilbertSchmidt_of_coeFn
assert_pure_kernel kernelOperator_comp_isTraceClass
assert_pure_kernel kernelOperator_isCompactOperator_viaHilbertSchmidt
assert_pure_kernel tsum_norm_sq_kernelOperator_one_circle
assert_pure_kernel infinite_of_hilbertBasis
assert_pure_kernel not_isHilbertSchmidt_id_circle
assert_pure_kernel id_ne_kernelOperator_circle
assert_pure_kernel not_sum_norm_sq_le_of_not_orthonormal
assert_pure_kernel not_t2Space_indiscrete2
assert_pure_kernel orthonormal_incl_one_dirac
assert_pure_kernel not_sum_norm_sq_le_half

#print axioms sum_norm_sq_kernelOperator_le
#print axioms summable_norm_sq_kernelOperator
#print axioms hasSum_norm_sq_kernelOperator_eq_integral_kernel
#print axioms tsum_norm_sq_kernelOperator_eq
#print axioms kernelOperator_isHilbertSchmidt
#print axioms isHilbertSchmidt_of_coeFn
#print axioms kernelOperator_comp_isTraceClass
#print axioms kernelOperator_isCompactOperator_viaHilbertSchmidt
#print axioms tsum_norm_sq_kernelOperator_one_circle
#print axioms not_isHilbertSchmidt_id_circle
#print axioms id_ne_kernelOperator_circle
#print axioms not_sum_norm_sq_le_of_not_orthonormal
#print axioms not_t2Space_indiscrete2
#print axioms not_sum_norm_sq_le_half

end PhysProof.ContinuousKernelHilbertSchmidt
