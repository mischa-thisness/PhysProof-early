/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Physics.QFT.Constructive.TransferMatrixL2
import PhysProof.Physics.QFT.Constructive.WilsonGramPerronFrobenius
import PhysProof.Physics.QFT.Constructive.WilsonTransferL2Compact
import PhysProof.Analysis.ContinuousKernelCompact
import PhysProof.Analysis.JentzschSimplicity
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

/-!
# Jentzsch's uniform gap for the L² slice transfer operator and the Wilson Gram kernel

`JentzschSimplicity.jentzsch_uniformGap_of_positivityImproving` proves, for a compact,
self-adjoint, nonzero, positivity-improving operator `T` on real `L²(X, μ)`, a unit eigenvector
`v₀` for `‖T‖` that is almost everywhere strictly positive, spans the `‖T‖`-eigenspace, and has
a uniform gap below it: some `0 ≤ δ < ‖T‖` with `‖T w‖ ≤ δ ‖w‖` for every `w ⊥ v₀`. That theorem
names no operator. This module discharges its four hypotheses for integral operators with a
continuous, everywhere strictly positive, symmetric kernel on a compact space, and instantiates
the result on the kernels already in the tree.

## What is proved

1. **Generic kernel** (`X` compact, Hausdorff, second countable, Borel; `ν` a finite nonzero
   measure; `K : C(X × X, ℝ)` with `0 < K (x, y)` and `K (y, x) = K (x, y)` for all `x, y`).
   For the real operator `T = ContinuousKernelCompact.kernelOperator ν K`:
   `kernel_integral_pos` (the integral representative `x ↦ ∫ K (x, y) f (y) dν(y)` of `T f` is
   strictly positive at every point when `0 ≤ f` a.e. and `f ≠ 0`; only `0 < K` and finiteness
   of `ν` are used), hence `kernelOperator_isPositivityImproving_of_pos`;
   `kernelOperator_ne_zero_of_pos` (needs `ν ≠ 0`),
   `kernelOperator_isSymmetric_of_symm`, and `kernelOperator_groundState_of_pos`, the full
   conclusion of `jentzsch_uniformGap_of_positivityImproving`. Compactness is the in-tree
   `ContinuousKernelCompact.kernelOperator_isCompactOperator`.
2. **The slice transfer operator on real L².** For `G` compact, Hausdorff, second countable,
   Borel, with a probability measure `μ`, a slice of `n` links, any real `β` and any jointly
   continuous action `S`, `realTransferL2 μ β S hS` is the real integral operator of the kernel
   `TransferMatrixL2.transferKernel β S hS = exp (-β S)` on `Lp ℝ 2 (sliceMeasure μ n)`. It is
   compact, positivity-improving and nonzero for every `S`, symmetric when `S` is, and
   `realTransferL2_groundState` gives the Jentzsch conclusion with a uniform gap for every
   symmetric `S` and **every real `β`**, with no sign condition on `β` or `S`.
3. **The complex slice transfer operator is compact.** `kernelOp_eq_kernelOperator`: the
   complex operator `TransferMatrixL2.kernelOp ν k` of a real continuous kernel is
   `ContinuousKernelCompact.kernelOperator ν (ofRealKernel k)` (an operator equality), so
   `kernelOp_isCompactOperator`; in particular `transferL2_eq_kernelOperator` and
   `transferL2_isCompactOperator` for `TransferMatrixL2.transferL2` when `G` is Hausdorff.
4. **The Wilson link-reflection Gram kernel.** `realKernelOperator_groundState`: the real
   operator `WilsonTransferL2.realKernelOperator ν β` of the glued Wilson kernel has the Jentzsch
   conclusion with a uniform gap at **every real `β`**. `wilsonGram_uniformGap`: the same for
   `WilsonTransferL2Real.realTransfer ν hβ` (defined only at `0 ≤ β`), the uniform-gap form of
   `WilsonGramPerronFrobenius.wilsonGram_groundState`; at `0 ≤ β` the two operators are equal
   (`WilsonGramPerronFrobenius.realTransfer_eq_realKernelOperator`).
5. **A physical slice instance.** `wilsonTemporalGauge_realGroundState`: the temporal-gauge
   SU(N) operator with action `s U / 2 + wilsonKineticAction N n U V + s V / 2`, for every
   continuous potential `s` and every real `β`, on real `L²((SU(N))ⁿ, Haar)`.

All declarations are pure kernel (`assert_pure_kernel` guards at the end of the file).

## Relation to in-tree results

* `WilsonGramPerronFrobenius.wilsonGram_groundState` composes
  `perronFrobenius_gap_of_positivityImproving`, which uses quadratic-form positivity and gives a
  strict bound on each eigenvalue orthogonal to `v₀` separately. `wilsonGram_uniformGap` uses
  `jentzsch_uniformGap_of_positivityImproving` instead: no positivity, and one `δ < ‖T‖` for all
  of `v₀ᗮ`.
* `TransferMatrixL2` proves positivity of `transferL2` only under a positivity hypothesis
  (unconditionally only for the temporal-gauge SU(N) operators at `0 ≤ β`). Jentzsch does not
  need positivity, which is why item 2 and item 5 hold at every real `β`.
* The positivity-improvement argument for a generic kernel (a kernel minimum by compactness,
  then `c ∫ f ≤ (T f)(x)`) is the argument of `WilsonTransferL2Real.kernel_ge_of_compact` and
  `WilsonTransferL2Real.realApply_pos`, re-proved here for an arbitrary kernel. At base
  `d1e7780fc` no in-tree declaration states it for a general kernel.

## Controls

* Mutant, refuted in the kernel: `not_groundState_of_nonneg_kernel`. The generic theorem with
  `0 < K` weakened to `0 ≤ K` is false (the zero kernel on `Bool` with the uniform measure has
  `‖T‖ = 0`, so no `0 ≤ δ < ‖T‖` exists).
* Mutant, refuted in the kernel: `not_groundState_without_symm`. The generic theorem with the
  symmetry hypothesis dropped is false: for the positive kernel `[[1, 4], [1, 1]]` on `Bool`
  with the uniform measure, the test vector `(0, 1)` gives `‖T‖² ≥ 17 / 4`, while an
  eigenvector `v` for `‖T‖` would force `v false * (2 ‖T‖ - 3) * (2 ‖T‖ + 1) = 0` and then
  `v = 0`; so `‖T‖` is not an eigenvalue (`boolSkew_no_norm_eigenvector`).
* Mutant, refuted in the kernel: `not_groundState_zero_measure`. With `ν ≠ 0` dropped the
  conclusion fails for every kernel: real L² of the zero measure is the zero space, so it has no
  unit vector.
* Positive control, quadratic-form positivity not used: the anti-ferromagnetic kernel
  `exp (-(σ x σ y))` on `Bool` (`TransferMatrixL2.boolAntiKernel`) gives a real operator that is
  not positive (`boolAnti_not_nonneg`: `⟪σ, T σ⟫ = (e⁻¹ - e) / 2 < 0`) and still has the full
  Jentzsch conclusion with a uniform gap (`boolAnti_groundState`).
* Non-vacuity: `realTransferL2_ne_zero`; `boolAnti_groundState` instantiates the generic
  theorem; the examples at the end instantiate the slice, temporal-gauge, compactness and Wilson
  theorems at `SU(2)`, three of them at negative coupling `β = -1`.

## What is not proved (scope)

* Real `L²` only for the ground states. Nothing here transfers the eigenvector, the simplicity or
  the gap to the complex operators `transferL2`, `WilsonTransferL2.transfer` or their `CFC.sqrt`
  square roots; for the complex operators only compactness is proved (item 3).
* Nothing about `Constructive.transferMatrix` beyond the existing almost-everywhere tie
  `TransferMatrixL2.transferL2_coeFn_ae_eq_transferMatrix`; the degenerate axiom
  `transferMatrix_spectral_square_root_exists` is untouched.
* No size of the gap: `δ` is the norm of `T` on `v₀ᗮ`, and nothing bounds `‖T‖ - δ` below in
  terms of the kernel. Nothing is uniform in the number of links `n`, the volume, `β` or `N`, and
  there is no continuum or infinite-volume limit.
* The Wilson Gram operator is the link-reflection (Osterwalder–Seiler) Gram operator of the raw
  Wilson weight on one finite volume (side-four four-dimensional torus). It is not a slice
  transfer matrix and not `exp (-H)` for a Hamiltonian; its ground state is not a Yang–Mills
  vacuum and its gap is not a mass gap.
* The temporal-gauge instance has no Gauss-law projection onto gauge-invariant states, and `s`
  is an arbitrary continuous potential, not the spatial plaquette sum of a specific lattice.
* Degenerate models: at `n = 0`, or when `G` is a single point (for example `SU(N)` with
  `N ≤ 1`), the slice is a single point, real `L²` is one-dimensional and the statements are about
  a positive scalar (`v₀ᗮ = 0`). The same holds for the Wilson Gram space at `N ≤ 1`
  (`WilsonTransferL2Real.halfConfig_subsingleton_of_le_one`). The content is at `n ≥ 1` with a
  nontrivial `G`, and at `N ≥ 2` for the Wilson Gram kernel.
* Symmetry of the kernel is load-bearing for the generic theorem (the `[[1, 4], [1, 1]]`
  control shows its conclusion fails without it); positivity of the kernel holds automatically
  for `exp (-β S)`. The control is stated for the generic theorem on `Bool`; it is not restated
  for `realTransferL2`.
-/

noncomputable section
set_option autoImplicit false

namespace PhysProof.Constructive.KernelTransferJentzsch

open MeasureTheory PhysProof.Analysis
open scoped InnerProductSpace ENNReal

/-! ## A continuous, everywhere positive, symmetric kernel on a compact space -/

section Generic

variable {X : Type*} [TopologicalSpace X] [CompactSpace X] [MeasurableSpace X] [BorelSpace X]
  (ν : Measure X) [IsFiniteMeasure ν]

omit [MeasurableSpace X] [BorelSpace X] in
/-- Each row of a continuous, everywhere positive kernel on a compact space is bounded below by
a positive constant (its minimum, by the extreme value theorem). -/
theorem exists_pos_le_kernel_row (K : C(X × X, ℝ)) (hpos : ∀ x y, 0 < K (x, y)) (x : X) :
    ∃ c > 0, ∀ y, c ≤ K (x, y) := by
  obtain ⟨y₀, -, hy₀⟩ := (isCompact_univ (X := X)).exists_isMinOn ⟨x, Set.mem_univ _⟩
    (K.continuous.comp (continuous_const.prodMk continuous_id)).continuousOn
  exact ⟨K (x, y₀), hpos x y₀, fun y => isMinOn_iff.mp hy₀ y (Set.mem_univ _)⟩

omit [TopologicalSpace X] [CompactSpace X] [BorelSpace X] in
/-- A nonnegative nonzero real L² class on a finite measure space has positive integral. -/
theorem integral_pos_of_nonneg_of_ne_zero {f : Lp ℝ 2 ν} (hf : ∀ᵐ y ∂ν, 0 ≤ f y)
    (hne : f ≠ 0) : 0 < ∫ y, f y ∂ν := by
  have hint : Integrable f ν := MemLp.integrable (by norm_num) (Lp.memLp f)
  have h0 : 0 ≤ ∫ y, f y ∂ν := integral_nonneg_of_ae hf
  refine h0.lt_of_ne fun h => hne ?_
  rw [Lp.eq_zero_iff_ae_eq_zero]
  exact (integral_eq_zero_iff_of_nonneg_ae hf hint).mp h.symm

/-- A kernel row times a real L² class is integrable. -/
theorem integrable_kernel_mul (K : C(X × X, ℝ)) (f : Lp ℝ 2 ν) (x : X) :
    Integrable (fun y => K (x, y) * f y) ν := by
  have hint : Integrable f ν := MemLp.integrable (by norm_num) (Lp.memLp f)
  refine (hint.norm.const_mul ‖K‖).mono' ?_ ?_
  · exact (K.continuous.comp (continuous_const.prodMk continuous_id)).aestronglyMeasurable.mul
      (Lp.aestronglyMeasurable f)
  · exact Filter.Eventually.of_forall fun y => by
      rw [norm_mul]
      exact mul_le_mul_of_nonneg_right (K.norm_coe_le_norm (x, y)) (norm_nonneg _)

/-- **Strict positivity at every point.** If `0 < K` everywhere, `0 ≤ f` almost everywhere and
`f ≠ 0`, then `∫ K (x, y) f (y) dν(y) > 0` at every `x`: it is at least `c ∫ f` with `c > 0`
the minimum of the row. -/
theorem kernel_integral_pos (K : C(X × X, ℝ)) (hpos : ∀ x y, 0 < K (x, y))
    {f : Lp ℝ 2 ν} (hf : ∀ᵐ y ∂ν, 0 ≤ f y) (hne : f ≠ 0) (x : X) :
    0 < ∫ y, K (x, y) * f y ∂ν := by
  obtain ⟨c, hc0, hc⟩ := exists_pos_le_kernel_row K hpos x
  have hint : Integrable f ν := MemLp.integrable (by norm_num) (Lp.memLp f)
  have hlow : c * ∫ y, f y ∂ν ≤ ∫ y, K (x, y) * f y ∂ν := by
    rw [← integral_const_mul]
    apply integral_mono_ae (hint.const_mul c) (integrable_kernel_mul ν K f x)
    filter_upwards [hf] with y hy
    exact mul_le_mul_of_nonneg_right (hc y) hy
  exact (mul_pos hc0 (integral_pos_of_nonneg_of_ne_zero ν hf hne)).trans_le hlow

/-- **Positivity improvement.** The real integral operator of a continuous, everywhere strictly
positive kernel on a compact space is positivity-improving
(`PhysProof.Analysis.IsPositivityImproving`). Neither symmetry nor `ν ≠ 0` is used. -/
theorem kernelOperator_isPositivityImproving_of_pos (K : C(X × X, ℝ))
    (hpos : ∀ x y, 0 < K (x, y)) :
    IsPositivityImproving ν ⇑(ContinuousKernelCompact.kernelOperator ν K) := by
  intro f hf hne
  filter_upwards [ContinuousKernelCompact.kernelOperator_coeFn ν K f] with x hx
  rw [hx]
  exact kernel_integral_pos ν K hpos hf hne x

/-- **Non-vanishing.** On a nonzero finite measure space the operator of an everywhere strictly
positive kernel is not zero: it maps the constant `1` to an a.e. positive class. -/
theorem kernelOperator_ne_zero_of_pos [NeZero ν] (K : C(X × X, ℝ))
    (hpos : ∀ x y, 0 < K (x, y)) :
    ContinuousKernelCompact.kernelOperator ν K ≠ 0 := by
  intro h0
  have hnotfalse : ¬ ∀ᵐ _x ∂ν, False := by
    intro h
    rw [Filter.eventually_false_iff_eq_bot, ae_eq_bot] at h
    exact NeZero.ne ν h
  let one : Lp ℝ 2 ν := Lp.const 2 ν (1 : ℝ)
  have hone : (one : X → ℝ) =ᵐ[ν] fun _ => (1 : ℝ) := Lp.coeFn_const (μ := ν) (p := 2) (c := 1)
  have hne : one ≠ 0 := by
    intro h
    apply hnotfalse
    have h' : (one : X → ℝ) =ᵐ[ν] ((0 : Lp ℝ 2 ν) : X → ℝ) := by rw [h]
    filter_upwards [hone, Lp.coeFn_zero ℝ 2 ν, h'] with x h1 h2 h3
    rw [h3, h2] at h1
    exact one_ne_zero h1.symm
  have hpi := kernelOperator_isPositivityImproving_of_pos ν K hpos one
    (by filter_upwards [hone] with x hx; rw [hx]; norm_num) hne
  rw [h0] at hpi
  apply hnotfalse
  filter_upwards [hpi, Lp.coeFn_zero ℝ 2 ν] with x h1 h2
  rw [zero_apply, h2] at h1
  exact lt_irrefl _ h1

/-- A symmetric real kernel gives a symmetric real operator, in the form taken by
`jentzsch_uniformGap_of_positivityImproving`. -/
theorem kernelOperator_isSymmetric_of_symm [SecondCountableTopology X] (K : C(X × X, ℝ))
    (hsymm : ∀ x y, K (y, x) = K (x, y)) :
    ∀ f g : Lp ℝ 2 ν, ⟪ContinuousKernelCompact.kernelOperator ν K f, g⟫_ℝ =
      ⟪f, ContinuousKernelCompact.kernelOperator ν K g⟫_ℝ :=
  ContinuousKernelCompact.kernelOperator_isSymmetric ν K fun x y => by
    rw [hsymm x y, RCLike.conj_to_real]

/-- **Jentzsch's theorem with a uniform gap for a continuous positive symmetric kernel.**
Let `X` be compact, Hausdorff and second countable with a finite nonzero Borel measure `ν`, and
let `K : C(X × X, ℝ)` be strictly positive and symmetric. The real integral operator
`T = kernelOperator ν K` has a unit vector `v₀` with `T v₀ = ‖T‖ • v₀`, `v₀ > 0` `ν`-a.e., every
eigenvector for `‖T‖` a real multiple of `v₀`, and some `0 ≤ δ < ‖T‖` with `‖T w‖ ≤ δ ‖w‖` for
every `w ⊥ v₀`. Quadratic-form positivity of `T` is not assumed. `‖T‖ - δ` is not estimated. -/
theorem kernelOperator_groundState_of_pos [T2Space X] [SecondCountableTopology X] [NeZero ν]
    (K : C(X × X, ℝ)) (hpos : ∀ x y, 0 < K (x, y)) (hsymm : ∀ x y, K (y, x) = K (x, y)) :
    ∃ v₀ : Lp ℝ 2 ν, ‖v₀‖ = 1 ∧
      ContinuousKernelCompact.kernelOperator ν K v₀ =
        ‖ContinuousKernelCompact.kernelOperator ν K‖ • v₀ ∧
      (∀ᵐ x ∂ν, 0 < v₀ x) ∧
      (∀ w : Lp ℝ 2 ν, ContinuousKernelCompact.kernelOperator ν K w =
        ‖ContinuousKernelCompact.kernelOperator ν K‖ • w → ∃ c : ℝ, w = c • v₀) ∧
      ∃ δ : ℝ, 0 ≤ δ ∧ δ < ‖ContinuousKernelCompact.kernelOperator ν K‖ ∧
        ∀ w : Lp ℝ 2 ν, ⟪v₀, w⟫_ℝ = 0 →
          ‖ContinuousKernelCompact.kernelOperator ν K w‖ ≤ δ * ‖w‖ :=
  jentzsch_uniformGap_of_positivityImproving _
    (ContinuousKernelCompact.kernelOperator_isCompactOperator ν K)
    (kernelOperator_isSymmetric_of_symm ν K hsymm)
    (kernelOperator_ne_zero_of_pos ν K hpos)
    (kernelOperator_isPositivityImproving_of_pos ν K hpos)

end Generic

/-! ## The complex operator `TransferMatrixL2.kernelOp` is compact -/

section ComplexCompact

variable {X : Type*} [TopologicalSpace X] [CompactSpace X] [MeasurableSpace X] [BorelSpace X]
  [SecondCountableTopology X] {ν : Measure X} [IsProbabilityMeasure ν]

omit [CompactSpace X] [MeasurableSpace X] [BorelSpace X] [SecondCountableTopology X] in
/-- A real continuous kernel with complex values, `p ↦ (k p : ℂ)`. -/
def ofRealKernel (k : C(X × X, ℝ)) : C(X × X, ℂ) :=
  ⟨fun p => (k p : ℂ), Complex.continuous_ofReal.comp k.continuous⟩

omit [CompactSpace X] [MeasurableSpace X] [BorelSpace X] [SecondCountableTopology X] in
@[simp] theorem ofRealKernel_apply (k : C(X × X, ℝ)) (p : X × X) :
    ofRealKernel k p = (k p : ℂ) := rfl

/-- **Two constructions, one operator.** The complex operator `TransferMatrixL2.kernelOp ν k` of
a real continuous kernel is the general continuous-kernel operator of the complexified kernel:
both act by `f ↦ (x ↦ ∫ (k (x, y) : ℂ) f (y) dν(y))`. -/
theorem kernelOp_eq_kernelOperator (k : C(X × X, ℝ)) :
    TransferMatrixL2.kernelOp ν k = ContinuousKernelCompact.kernelOperator ν (ofRealKernel k) :=
  ContinuousKernelCompact.eq_kernelOperator_of_coeFn _ _ _ fun f =>
    TransferMatrixL2.kernelOp_coeFn k f

/-- The complex operator `TransferMatrixL2.kernelOp ν k` is compact when `X` is Hausdorff. -/
theorem kernelOp_isCompactOperator [T2Space X] (k : C(X × X, ℝ)) :
    IsCompactOperator (TransferMatrixL2.kernelOp ν k) := by
  rw [kernelOp_eq_kernelOperator]
  exact ContinuousKernelCompact.kernelOperator_isCompactOperator ν _

end ComplexCompact

/-! ## The slice transfer operator -/

section Transfer

open TransferMatrixL2 (sliceMeasure transferKernel transferKernel_apply transferL2)

variable {G : Type*} [TopologicalSpace G] [CompactSpace G] [MeasurableSpace G]
  [BorelSpace G] [SecondCountableTopology G] (μ : Measure G) [IsProbabilityMeasure μ]

/-- Real L² of the configurations of one slice with `n` links, under product measure. -/
abbrev RealSliceState (n : ℕ) := Lp ℝ 2 (sliceMeasure μ n)

/-- **The slice transfer operator on real L²**: `(T f)(U) = ∫ exp (-β S (U, V)) f (V) dμⁿ(V)`,
the real integral operator of the same kernel `TransferMatrixL2.transferKernel` as the complex
`TransferMatrixL2.transferL2`. Defined for every real `β` and every jointly continuous `S`. -/
def realTransferL2 {n : ℕ} (β : ℝ) (S : (Fin n → G) → (Fin n → G) → ℝ)
    (hS : Continuous (Function.uncurry S)) : RealSliceState μ n →L[ℝ] RealSliceState μ n :=
  ContinuousKernelCompact.kernelOperator (sliceMeasure μ n) (transferKernel β S hS)

variable {μ}

/-- The real slice operator acts by the transfer integral, almost everywhere. -/
theorem realTransferL2_coeFn {n : ℕ} (β : ℝ) (S : (Fin n → G) → (Fin n → G) → ℝ)
    (hS : Continuous (Function.uncurry S)) (f : RealSliceState μ n) :
    realTransferL2 μ β S hS f =ᵐ[sliceMeasure μ n]
      fun U => ∫ V, Real.exp (-β * S U V) * f V ∂sliceMeasure μ n :=
  ContinuousKernelCompact.kernelOperator_coeFn _ _ f

/-- The complex slice transfer operator `transferL2` is the general continuous-kernel operator
of the complexified kernel `exp (-β S)` (an operator equality). -/
theorem transferL2_eq_kernelOperator {n : ℕ} (β : ℝ) (S : (Fin n → G) → (Fin n → G) → ℝ)
    (hS : Continuous (Function.uncurry S)) :
    transferL2 μ β S hS =
      ContinuousKernelCompact.kernelOperator (sliceMeasure μ n)
        (ofRealKernel (transferKernel β S hS)) :=
  kernelOp_eq_kernelOperator (ν := sliceMeasure μ n) _

/-- **The complex slice transfer operator is compact**, for every real `β` and every jointly
continuous action, when `G` is Hausdorff. -/
theorem transferL2_isCompactOperator [T2Space G] {n : ℕ} (β : ℝ)
    (S : (Fin n → G) → (Fin n → G) → ℝ) (hS : Continuous (Function.uncurry S)) :
    IsCompactOperator (transferL2 μ β S hS) :=
  kernelOp_isCompactOperator (ν := sliceMeasure μ n) _

/-- The real slice transfer operator is compact when `G` is Hausdorff. -/
theorem realTransferL2_isCompactOperator [T2Space G] {n : ℕ} (β : ℝ)
    (S : (Fin n → G) → (Fin n → G) → ℝ) (hS : Continuous (Function.uncurry S)) :
    IsCompactOperator (realTransferL2 μ β S hS) :=
  ContinuousKernelCompact.kernelOperator_isCompactOperator _ _

/-- A symmetric action gives a symmetric real slice transfer operator. -/
theorem realTransferL2_isSymmetric {n : ℕ} (β : ℝ) (S : (Fin n → G) → (Fin n → G) → ℝ)
    (hS : Continuous (Function.uncurry S)) (hsymm : ∀ U V, S U V = S V U) :
    ∀ f g : RealSliceState μ n,
      ⟪realTransferL2 μ β S hS f, g⟫_ℝ = ⟪f, realTransferL2 μ β S hS g⟫_ℝ :=
  kernelOperator_isSymmetric_of_symm _ _ fun U V => by
    simp only [transferKernel_apply, hsymm V U]

/-- The real slice transfer operator is positivity-improving, for every real `β` and every
continuous action (symmetric or not): its kernel `exp (-β S)` is strictly positive. -/
theorem realTransferL2_isPositivityImproving {n : ℕ} (β : ℝ)
    (S : (Fin n → G) → (Fin n → G) → ℝ) (hS : Continuous (Function.uncurry S)) :
    IsPositivityImproving (sliceMeasure μ n) ⇑(realTransferL2 μ β S hS) :=
  kernelOperator_isPositivityImproving_of_pos _ _ fun _ _ => Real.exp_pos _

/-- The real slice transfer operator is not zero. -/
theorem realTransferL2_ne_zero {n : ℕ} (β : ℝ) (S : (Fin n → G) → (Fin n → G) → ℝ)
    (hS : Continuous (Function.uncurry S)) : realTransferL2 μ β S hS ≠ 0 :=
  kernelOperator_ne_zero_of_pos _ _ fun _ _ => Real.exp_pos _

/-- **One positive ground state with a uniform gap, for the slice transfer operator.** For `G`
compact, Hausdorff and second countable with a Borel probability measure `μ`, a slice of `n`
links, every real `β` and every jointly continuous symmetric action `S`, the real operator
`T = realTransferL2 μ β S hS` has a unit vector `v₀` with `T v₀ = ‖T‖ • v₀`, `v₀ > 0`
`μⁿ`-a.e., every eigenvector for `‖T‖` a real multiple of `v₀`, and some `0 ≤ δ < ‖T‖` with
`‖T w‖ ≤ δ ‖w‖` for every `w ⊥ v₀`.

No sign condition on `β` or `S` and no positivity of `T` as a quadratic form is used. The
statement is about real `L²`; `‖T‖ - δ` is not estimated; nothing is uniform in `n`. -/
theorem realTransferL2_groundState [T2Space G] {n : ℕ} (β : ℝ)
    (S : (Fin n → G) → (Fin n → G) → ℝ) (hS : Continuous (Function.uncurry S))
    (hsymm : ∀ U V, S U V = S V U) :
    ∃ v₀ : RealSliceState μ n, ‖v₀‖ = 1 ∧
      realTransferL2 μ β S hS v₀ = ‖realTransferL2 μ β S hS‖ • v₀ ∧
      (∀ᵐ U ∂sliceMeasure μ n, 0 < v₀ U) ∧
      (∀ w : RealSliceState μ n, realTransferL2 μ β S hS w = ‖realTransferL2 μ β S hS‖ • w →
        ∃ c : ℝ, w = c • v₀) ∧
      ∃ δ : ℝ, 0 ≤ δ ∧ δ < ‖realTransferL2 μ β S hS‖ ∧
        ∀ w : RealSliceState μ n, ⟪v₀, w⟫_ℝ = 0 →
          ‖realTransferL2 μ β S hS w‖ ≤ δ * ‖w‖ :=
  kernelOperator_groundState_of_pos _ _ (fun _ _ => Real.exp_pos _) fun U V => by
    simp only [transferKernel_apply, hsymm V U]

end Transfer

/-! ## The temporal-gauge SU(N) slice operator -/

section WilsonTemporalGauge

open TransferMatrixL2 (sliceMeasure wilsonKineticAction continuous_wilsonKineticAction
  wilsonKineticAction_symm continuous_halfSandwich transferL2)
open WilsonConfiguration

/-- **The temporal-gauge SU(N) operator on real L² has one positive ground state with a uniform
gap**, for every real `β` and every continuous potential `s` on slice configurations. The action
is `s U / 2 + wilsonKineticAction N n U V + s V / 2`. Scope: no Gauss-law projection, `s`
arbitrary (not a specific spatial plaquette sum), real `L²` only, no gap size. -/
theorem wilsonTemporalGauge_realGroundState (N n : ℕ) (β : ℝ)
    (s : (Fin n → GaugeGroup N) → ℝ) (hs : Continuous s) :
    ∃ v₀ : RealSliceState (suHaar N) n, ‖v₀‖ = 1 ∧
      realTransferL2 (suHaar N) β (fun U V => s U / 2 + wilsonKineticAction N n U V + s V / 2)
          (continuous_halfSandwich s hs _ (continuous_wilsonKineticAction N n)) v₀ =
        ‖realTransferL2 (suHaar N) β
          (fun U V => s U / 2 + wilsonKineticAction N n U V + s V / 2)
          (continuous_halfSandwich s hs _ (continuous_wilsonKineticAction N n))‖ • v₀ ∧
      (∀ᵐ U ∂sliceMeasure (suHaar N) n, 0 < v₀ U) ∧
      (∀ w : RealSliceState (suHaar N) n,
        realTransferL2 (suHaar N) β (fun U V => s U / 2 + wilsonKineticAction N n U V + s V / 2)
            (continuous_halfSandwich s hs _ (continuous_wilsonKineticAction N n)) w =
          ‖realTransferL2 (suHaar N) β
            (fun U V => s U / 2 + wilsonKineticAction N n U V + s V / 2)
            (continuous_halfSandwich s hs _ (continuous_wilsonKineticAction N n))‖ • w →
          ∃ c : ℝ, w = c • v₀) ∧
      ∃ δ : ℝ, 0 ≤ δ ∧ δ < ‖realTransferL2 (suHaar N) β
          (fun U V => s U / 2 + wilsonKineticAction N n U V + s V / 2)
          (continuous_halfSandwich s hs _ (continuous_wilsonKineticAction N n))‖ ∧
        ∀ w : RealSliceState (suHaar N) n, ⟪v₀, w⟫_ℝ = 0 →
          ‖realTransferL2 (suHaar N) β
            (fun U V => s U / 2 + wilsonKineticAction N n U V + s V / 2)
            (continuous_halfSandwich s hs _ (continuous_wilsonKineticAction N n)) w‖ ≤
            δ * ‖w‖ :=
  realTransferL2_groundState β _ _ fun U V => by
    rw [wilsonKineticAction_symm N n U V]
    ring

/-- The complex temporal-gauge SU(N) operator is compact, for every real `β` and every
continuous potential. -/
theorem wilsonTemporalGauge_transferL2_isCompactOperator (N n : ℕ) (β : ℝ)
    (s : (Fin n → GaugeGroup N) → ℝ) (hs : Continuous s) :
    IsCompactOperator (transferL2 (suHaar N) β
      (fun U V => s U / 2 + wilsonKineticAction N n U V + s V / 2)
      (continuous_halfSandwich s hs _ (continuous_wilsonKineticAction N n))) :=
  transferL2_isCompactOperator β _ _

end WilsonTemporalGauge

/-! ## The Wilson link-reflection Gram kernel -/

section WilsonGram

open WilsonLinkHaar

variable {N : ℕ} (ν : Fin 4)

/-- **The Wilson Gram kernel operator at every real coupling.** The real integral operator
`T = WilsonTransferL2.realKernelOperator ν β` of the glued Wilson kernel
`exp (-β S (glue ν X Y))` on the side-four torus has a unit vector `v₀` with `T v₀ = ‖T‖ • v₀`,
`v₀ > 0` a.e., every eigenvector for `‖T‖` a multiple of `v₀`, and some `0 ≤ δ < ‖T‖` with
`‖T w‖ ≤ δ ‖w‖` for every `w ⊥ v₀`. Holds for every real `β`, including `β < 0`, where
reflection positivity is not available. This is the link-reflection Gram operator, not a
transfer matrix; `‖T‖ - δ` is not estimated; nothing is uniform in the volume, `β` or `N`. -/
theorem realKernelOperator_groundState (β : ℝ) :
    ∃ v₀ : Lp ℝ 2 (halfMeasure N ν), ‖v₀‖ = 1 ∧
      WilsonTransferL2.realKernelOperator ν β v₀ =
        ‖WilsonTransferL2.realKernelOperator (N := N) ν β‖ • v₀ ∧
      (∀ᵐ X ∂halfMeasure N ν, 0 < v₀ X) ∧
      (∀ w : Lp ℝ 2 (halfMeasure N ν), WilsonTransferL2.realKernelOperator ν β w =
        ‖WilsonTransferL2.realKernelOperator (N := N) ν β‖ • w → ∃ c : ℝ, w = c • v₀) ∧
      ∃ δ : ℝ, 0 ≤ δ ∧ δ < ‖WilsonTransferL2.realKernelOperator (N := N) ν β‖ ∧
        ∀ w : Lp ℝ 2 (halfMeasure N ν), ⟪v₀, w⟫_ℝ = 0 →
          ‖WilsonTransferL2.realKernelOperator ν β w‖ ≤ δ * ‖w‖ :=
  kernelOperator_groundState_of_pos _ _ (fun X Y => WilsonTransferL2.kernel_pos ν β X Y)
    fun X Y => WilsonTransferL2.kernel_symm ν β Y X

/-- **Uniform-gap form of `WilsonGramPerronFrobenius.wilsonGram_groundState`.** At `0 ≤ β` the
real Wilson link-reflection Gram operator `T = WilsonTransferL2Real.realTransfer ν hβ` has the
ground state `v₀` of that theorem and, in place of a strict bound on each eigenvalue orthogonal
to `v₀`, one `δ` with `0 ≤ δ < ‖T‖` and `‖T w‖ ≤ δ ‖w‖` for every `w ⊥ v₀`. Composed from
`jentzsch_uniformGap_of_positivityImproving`; the operator's quadratic-form positivity is not
used. Not a transfer matrix and not a mass gap; `‖T‖ - δ` is not estimated. -/
theorem wilsonGram_uniformGap {β : ℝ} (hβ : 0 ≤ β) :
    ∃ v₀ : Lp ℝ 2 (halfMeasure N ν), ‖v₀‖ = 1 ∧
      WilsonTransferL2Real.realTransfer ν hβ v₀ =
        ‖WilsonTransferL2Real.realTransfer (N := N) ν hβ‖ • v₀ ∧
      (∀ᵐ X ∂halfMeasure N ν, 0 < v₀ X) ∧
      (∀ w : Lp ℝ 2 (halfMeasure N ν), WilsonTransferL2Real.realTransfer ν hβ w =
        ‖WilsonTransferL2Real.realTransfer (N := N) ν hβ‖ • w → ∃ c : ℝ, w = c • v₀) ∧
      ∃ δ : ℝ, 0 ≤ δ ∧ δ < ‖WilsonTransferL2Real.realTransfer (N := N) ν hβ‖ ∧
        ∀ w : Lp ℝ 2 (halfMeasure N ν), ⟪v₀, w⟫_ℝ = 0 →
          ‖WilsonTransferL2Real.realTransfer ν hβ w‖ ≤ δ * ‖w‖ :=
  jentzsch_uniformGap_of_positivityImproving _
    (WilsonGramPerronFrobenius.realTransfer_isCompactOperator ν hβ)
    (fun f g => WilsonTransferL2Real.realTransfer_isSymmetric ν hβ f g)
    (WilsonTransferL2Real.realTransfer_ne_zero ν hβ)
    (WilsonTransferL2Real.realTransfer_isPositivityImproving ν hβ)

end WilsonGram

/-! ## Controls -/

section Controls

open TransferMatrixL2 (boolUniform boolAntiKernel boolSign boolAntiKernel_symm
  scalarPairing_boolAntiKernel integral_boolUniform)

/-- **Mutant: `0 < K` weakened to `0 ≤ K`.** The conclusion of
`kernelOperator_groundState_of_pos` with strict positivity of the kernel replaced by
nonnegativity is false: at the zero kernel on `Bool` with the uniform measure, `‖T‖ = 0`, so no
`δ` with `0 ≤ δ < ‖T‖` exists. -/
theorem not_groundState_of_nonneg_kernel :
    ¬ ∀ K : C(Bool × Bool, ℝ), (∀ x y, 0 ≤ K (x, y)) → (∀ x y, K (y, x) = K (x, y)) →
      ∃ v₀ : Lp ℝ 2 boolUniform, ‖v₀‖ = 1 ∧
        ContinuousKernelCompact.kernelOperator boolUniform K v₀ =
          ‖ContinuousKernelCompact.kernelOperator boolUniform K‖ • v₀ ∧
        (∀ᵐ x ∂boolUniform, 0 < v₀ x) ∧
        (∀ w : Lp ℝ 2 boolUniform, ContinuousKernelCompact.kernelOperator boolUniform K w =
          ‖ContinuousKernelCompact.kernelOperator boolUniform K‖ • w → ∃ c : ℝ, w = c • v₀) ∧
        ∃ δ : ℝ, 0 ≤ δ ∧ δ < ‖ContinuousKernelCompact.kernelOperator boolUniform K‖ ∧
          ∀ w : Lp ℝ 2 boolUniform, ⟪v₀, w⟫_ℝ = 0 →
            ‖ContinuousKernelCompact.kernelOperator boolUniform K w‖ ≤ δ * ‖w‖ := by
  intro h
  obtain ⟨-, -, -, -, -, δ, hδ0, hδ, -⟩ := h 0 (fun _ _ => le_rfl) (fun _ _ => rfl)
  rw [ContinuousKernelCompact.kernelOperator_zero, norm_zero] at hδ
  linarith

/-- **Positive control: quadratic-form positivity is not needed.** The anti-ferromagnetic kernel
`exp (-(σ x σ y))` on `Bool` is continuous, strictly positive and symmetric, so its real operator
has the full Jentzsch conclusion with a uniform gap, although that operator is not positive
(`boolAnti_not_nonneg`). -/
theorem boolAnti_groundState :
    ∃ v₀ : Lp ℝ 2 boolUniform, ‖v₀‖ = 1 ∧
      ContinuousKernelCompact.kernelOperator boolUniform boolAntiKernel v₀ =
        ‖ContinuousKernelCompact.kernelOperator boolUniform boolAntiKernel‖ • v₀ ∧
      (∀ᵐ x ∂boolUniform, 0 < v₀ x) ∧
      (∀ w : Lp ℝ 2 boolUniform,
        ContinuousKernelCompact.kernelOperator boolUniform boolAntiKernel w =
          ‖ContinuousKernelCompact.kernelOperator boolUniform boolAntiKernel‖ • w →
          ∃ c : ℝ, w = c • v₀) ∧
      ∃ δ : ℝ, 0 ≤ δ ∧
        δ < ‖ContinuousKernelCompact.kernelOperator boolUniform boolAntiKernel‖ ∧
        ∀ w : Lp ℝ 2 boolUniform, ⟪v₀, w⟫_ℝ = 0 →
          ‖ContinuousKernelCompact.kernelOperator boolUniform boolAntiKernel w‖ ≤ δ * ‖w‖ :=
  kernelOperator_groundState_of_pos _ _ (fun _ _ => Real.exp_pos _)
    fun x y => (boolAntiKernel_symm x y).symm

/-- The sign function `σ` on `Bool` is in real L² of the uniform measure. -/
theorem boolSign_memLp : MemLp boolSign 2 boolUniform :=
  MemLp.of_bound (measurable_of_finite _).aestronglyMeasurable 1
    (Filter.Eventually.of_forall fun b => by cases b <;> simp [boolSign])

/-- The real operator of the anti-ferromagnetic kernel is not positive: its quadratic form at
`σ` is `(e⁻¹ - e) / 2 < 0`. -/
theorem boolAnti_not_nonneg :
    ¬ ∀ f : Lp ℝ 2 boolUniform,
      0 ≤ ⟪f, ContinuousKernelCompact.kernelOperator boolUniform boolAntiKernel f⟫_ℝ := by
  intro h
  have h0 := h (boolSign_memLp.toLp boolSign)
  rw [ContinuousKernelCompact.inner_kernelOperator_eq_integral] at h0
  have hcongr : (∫ p : Bool × Bool, starRingEnd ℝ ((boolSign_memLp.toLp boolSign) p.1) *
      boolAntiKernel p * (boolSign_memLp.toLp boolSign) p.2 ∂boolUniform.prod boolUniform) =
      WilsonPositivePairing.scalarPairing boolUniform (fun p : Bool × Bool => boolAntiKernel p)
        boolSign boolSign := by
    unfold WilsonPositivePairing.scalarPairing
    apply integral_congr_ae
    filter_upwards [Measure.quasiMeasurePreserving_fst.ae_eq_comp boolSign_memLp.coeFn_toLp,
      Measure.quasiMeasurePreserving_snd.ae_eq_comp boolSign_memLp.coeFn_toLp] with p h1 h2
    simp only [Function.comp_apply] at h1 h2
    rw [h1, h2, RCLike.conj_to_real]
    ring
  rw [hcongr, scalarPairing_boolAntiKernel] at h0
  have : Real.exp (-1) < Real.exp 1 := Real.exp_lt_exp.mpr (by norm_num)
  linarith

/-- **Mutant: `ν ≠ 0` dropped.** For the zero measure, real L² is the zero space, so the
conclusion of `kernelOperator_groundState_of_pos` (which starts with a unit vector `v₀`) fails
for every kernel, including the constant kernel `1`. -/
theorem not_groundState_zero_measure :
    ¬ ∀ K : C(Bool × Bool, ℝ), (∀ x y, 0 < K (x, y)) → (∀ x y, K (y, x) = K (x, y)) →
      ∃ v₀ : Lp ℝ 2 (0 : Measure Bool), ‖v₀‖ = 1 ∧
        ContinuousKernelCompact.kernelOperator (0 : Measure Bool) K v₀ =
          ‖ContinuousKernelCompact.kernelOperator (0 : Measure Bool) K‖ • v₀ := by
  intro h
  obtain ⟨v₀, hv₁, -⟩ := h 1 (fun _ _ => one_pos) (fun _ _ => rfl)
  have hv₀ : v₀ = 0 := by
    rw [Lp.eq_zero_iff_ae_eq_zero, Filter.EventuallyEq, ae_zero]
    exact Filter.eventually_bot
  rw [hv₀, norm_zero] at hv₁
  exact zero_ne_one hv₁

/-! ### Dropping symmetry: the skew kernel `[[1, 4], [1, 1]]` on `Bool` -/

/-- Every point of `Bool` has positive mass under the uniform measure. -/
theorem boolUniform_singleton_ne_zero (x : Bool) : boolUniform {x} ≠ 0 := by
  simp [TransferMatrixL2.boolUniform]

/-- On `Bool` with the uniform measure, almost everywhere means everywhere. -/
theorem forall_of_ae_boolUniform {p : Bool → Prop} (h : ∀ᵐ x ∂boolUniform, p x) :
    ∀ x, p x := fun x => ae_iff_of_countable.mp h x (boolUniform_singleton_ne_zero x)

/-- The non-symmetric positive kernel `[[1, 4], [1, 1]]`: `K (true, false) = 4`, every other
entry `1`. -/
def boolSkewKernel : C(Bool × Bool, ℝ) :=
  ⟨fun p => if p = (true, false) then 4 else 1, continuous_of_discreteTopology⟩

theorem boolSkewKernel_pos (x y : Bool) : 0 < boolSkewKernel (x, y) := by
  simp only [boolSkewKernel, ContinuousMap.coe_mk]
  split_ifs <;> norm_num

/-- The real kernel operator on `Bool` is the matrix `K / 2`, at every point. -/
theorem kernelOperator_bool_apply (K : C(Bool × Bool, ℝ)) (f : Lp ℝ 2 boolUniform) (x : Bool) :
    ContinuousKernelCompact.kernelOperator boolUniform K f x =
      (K (x, true) * f true + K (x, false) * f false) / 2 := by
  rw [forall_of_ae_boolUniform (ContinuousKernelCompact.kernelOperator_coeFn boolUniform K f) x]
  exact integral_boolUniform _

/-- The squared real L² norm on `Bool` with the uniform measure. -/
theorem norm_sq_bool (f : Lp ℝ 2 boolUniform) :
    ‖f‖ ^ 2 = (f true ^ 2 + f false ^ 2) / 2 := by
  rw [← real_inner_self_eq_norm_sq, L2.inner_def]
  simp only [RCLike.inner_apply, conj_trivial]
  rw [integral_boolUniform]
  ring

theorem smul_apply_bool (c : ℝ) (f : Lp ℝ 2 boolUniform) (x : Bool) :
    (c • f) x = c * f x := by
  rw [forall_of_ae_boolUniform (Lp.coeFn_smul c f) x]
  rfl

theorem boolE_memLp : MemLp (fun b : Bool => if b then (0 : ℝ) else 1) 2 boolUniform :=
  MemLp.of_bound (measurable_of_finite _).aestronglyMeasurable 1
    (Filter.Eventually.of_forall fun b => by cases b <;> simp)

/-- The test vector `e = (0, 1)` on `Bool`. -/
def boolE : Lp ℝ 2 boolUniform := boolE_memLp.toLp (fun b : Bool => if b then (0 : ℝ) else 1)

theorem boolE_apply (x : Bool) : boolE x = if x then 0 else 1 :=
  forall_of_ae_boolUniform boolE_memLp.coeFn_toLp x

/-- For the skew kernel, `‖T‖` is not an eigenvalue: an eigenvector `v` for `‖T‖` satisfies
`v false * ((2 ‖T‖ - 3) (2 ‖T‖ + 1)) = 0`, while the test vector `e = (0, 1)` gives
`‖T‖² ≥ 17 / 4`, so `‖T‖ > 3 / 2`, `v false = 0`, then `v true = 0`. -/
theorem boolSkew_no_norm_eigenvector :
    ¬ ∃ v₀ : Lp ℝ 2 boolUniform, ‖v₀‖ = 1 ∧
      ContinuousKernelCompact.kernelOperator boolUniform boolSkewKernel v₀ =
        ‖ContinuousKernelCompact.kernelOperator boolUniform boolSkewKernel‖ • v₀ := by
  rintro ⟨v₀, hv₁, hv⟩
  set T := ContinuousKernelCompact.kernelOperator boolUniform boolSkewKernel with hT
  set l := ‖T‖ with hl
  have hl0 : 0 ≤ l := norm_nonneg _
  have ht := congrArg (fun g : Lp ℝ 2 boolUniform => g true) hv
  have hf := congrArg (fun g : Lp ℝ 2 boolUniform => g false) hv
  simp only [hT, kernelOperator_bool_apply, smul_apply_bool] at ht hf
  simp only [boolSkewKernel, ContinuousMap.coe_mk] at ht hf
  norm_num at ht hf
  have hn := norm_sq_bool v₀
  rw [hv₁] at hn
  have hTe2 : ‖T boolE‖ ^ 2 ≤ (l * ‖boolE‖) ^ 2 :=
    pow_le_pow_left₀ (norm_nonneg _) (T.le_opNorm boolE) 2
  rw [mul_pow, norm_sq_bool, norm_sq_bool] at hTe2
  simp only [hT, kernelOperator_bool_apply, boolE_apply] at hTe2
  simp only [boolSkewKernel, ContinuousMap.coe_mk] at hTe2
  norm_num at hTe2
  have hl32 : 3 / 2 < l := by nlinarith
  have key : v₀ false * ((2 * l - 3) * (2 * l + 1)) = 0 := by
    linear_combination 2 * (1 - 2 * l) * hf - 2 * ht
  have hb : v₀ false = 0 :=
    (mul_eq_zero.mp key).resolve_right (mul_pos (by linarith) (by linarith)).ne'
  have ha : v₀ true = 0 := by
    rw [hb] at hf
    linarith
  rw [ha, hb] at hn
  norm_num at hn

/-- **Mutant: the symmetry hypothesis dropped.** The conclusion of
`kernelOperator_groundState_of_pos` for every continuous, strictly positive kernel, symmetric or
not, is false: the skew kernel `[[1, 4], [1, 1]]` on `Bool` has no eigenvector for `‖T‖`
(`boolSkew_no_norm_eigenvector`). So `hsymm` (and `hsymm` of `realTransferL2_groundState`)
carries weight. -/
theorem not_groundState_without_symm :
    ¬ ∀ K : C(Bool × Bool, ℝ), (∀ x y, 0 < K (x, y)) →
      ∃ v₀ : Lp ℝ 2 boolUniform, ‖v₀‖ = 1 ∧
        ContinuousKernelCompact.kernelOperator boolUniform K v₀ =
          ‖ContinuousKernelCompact.kernelOperator boolUniform K‖ • v₀ ∧
        (∀ᵐ x ∂boolUniform, 0 < v₀ x) ∧
        (∀ w : Lp ℝ 2 boolUniform, ContinuousKernelCompact.kernelOperator boolUniform K w =
          ‖ContinuousKernelCompact.kernelOperator boolUniform K‖ • w → ∃ c : ℝ, w = c • v₀) ∧
        ∃ δ : ℝ, 0 ≤ δ ∧ δ < ‖ContinuousKernelCompact.kernelOperator boolUniform K‖ ∧
          ∀ w : Lp ℝ 2 boolUniform, ⟪v₀, w⟫_ℝ = 0 →
            ‖ContinuousKernelCompact.kernelOperator boolUniform K w‖ ≤ δ * ‖w‖ := by
  intro h
  obtain ⟨v₀, hv₁, hv, -⟩ := h boolSkewKernel boolSkewKernel_pos
  exact boolSkew_no_norm_eigenvector ⟨v₀, hv₁, hv⟩

end Controls

end PhysProof.Constructive.KernelTransferJentzsch

/-! ## Checks and concrete instances -/

namespace PhysProof.Constructive.KernelTransferJentzsch

open MeasureTheory WilsonConfiguration
open TransferMatrixL2 (wilsonKineticAction continuous_wilsonKineticAction
  wilsonKineticAction_symm transferL2)

#check @kernelOperator_groundState_of_pos
#check @realTransferL2_groundState
#check @transferL2_isCompactOperator
#check @realKernelOperator_groundState
#check @wilsonGram_uniformGap
#check @wilsonTemporalGauge_realGroundState

/-- SU(2) temporal-gauge kinetic action on one link, at negative coupling `β = -1`: outside the
range `0 ≤ β` of `TransferMatrixL2.wilsonKinetic_transferL2_isPositive`, the real operator still
has a unique positive ground state and a uniform gap. -/
example : ∃ v₀ : RealSliceState (suHaar 2) 1, ‖v₀‖ = 1 ∧
    (∀ᵐ U ∂TransferMatrixL2.sliceMeasure (suHaar 2) 1, 0 < v₀ U) ∧
    ∃ δ : ℝ, 0 ≤ δ ∧ δ < ‖realTransferL2 (suHaar 2) (-1) (wilsonKineticAction 2 1)
      (continuous_wilsonKineticAction 2 1)‖ := by
  obtain ⟨v₀, h1, -, hpos, -, δ, hδ0, hδ, -⟩ := realTransferL2_groundState (μ := suHaar 2) (-1)
    (wilsonKineticAction 2 1) (continuous_wilsonKineticAction 2 1)
    (wilsonKineticAction_symm 2 1)
  exact ⟨v₀, h1, hpos, δ, hδ0, hδ⟩

/-- The temporal-gauge SU(2) operator on two links with the zero potential, at `β = -1`. -/
example : ∃ v₀ : RealSliceState (suHaar 2) 2, ‖v₀‖ = 1 ∧
    (∀ᵐ U ∂TransferMatrixL2.sliceMeasure (suHaar 2) 2, 0 < v₀ U) := by
  obtain ⟨v₀, h1, -, hpos, -⟩ :=
    wilsonTemporalGauge_realGroundState 2 2 (-1) (fun _ => 0) continuous_const
  exact ⟨v₀, h1, hpos⟩

/-- The complex SU(2) kinetic slice operator on two links is compact at `β = 1`. -/
example : IsCompactOperator (transferL2 (suHaar 2) 1 (wilsonKineticAction 2 2)
    (continuous_wilsonKineticAction 2 2)) :=
  transferL2_isCompactOperator 1 _ _

/-- The Wilson Gram kernel operator for SU(2) at negative coupling `β = -1`. -/
example : ∃ v₀ : Lp ℝ 2 (WilsonLinkHaar.halfMeasure 2 (0 : Fin 4)), ‖v₀‖ = 1 ∧
    (∀ᵐ X ∂WilsonLinkHaar.halfMeasure 2 (0 : Fin 4), 0 < v₀ X) := by
  obtain ⟨v₀, h1, -, hpos, -⟩ := realKernelOperator_groundState (N := 2) (0 : Fin 4) (-1)
  exact ⟨v₀, h1, hpos⟩

/-- The uniform gap of the Wilson Gram operator for SU(2) at `β = 1`. -/
example : ∃ δ : ℝ, 0 ≤ δ ∧
    δ < ‖WilsonTransferL2Real.realTransfer (N := 2) (0 : Fin 4) zero_le_one‖ := by
  obtain ⟨-, -, -, -, -, δ, hδ0, hδ, -⟩ := wilsonGram_uniformGap (N := 2) (0 : Fin 4) zero_le_one
  exact ⟨δ, hδ0, hδ⟩

end PhysProof.Constructive.KernelTransferJentzsch

namespace PhysProof.Constructive.KernelTransferJentzsch

assert_no_sorry kernelOperator_groundState_of_pos
assert_no_sorry realTransferL2_groundState
assert_no_sorry transferL2_isCompactOperator
assert_no_sorry realKernelOperator_groundState
assert_no_sorry wilsonGram_uniformGap
assert_no_sorry wilsonTemporalGauge_realGroundState

assert_pure_kernel exists_pos_le_kernel_row
assert_pure_kernel integral_pos_of_nonneg_of_ne_zero
assert_pure_kernel integrable_kernel_mul
assert_pure_kernel kernel_integral_pos
assert_pure_kernel kernelOperator_isPositivityImproving_of_pos
assert_pure_kernel kernelOperator_ne_zero_of_pos
assert_pure_kernel kernelOperator_isSymmetric_of_symm
assert_pure_kernel kernelOperator_groundState_of_pos
assert_pure_kernel ofRealKernel
assert_pure_kernel ofRealKernel_apply
assert_pure_kernel kernelOp_eq_kernelOperator
assert_pure_kernel kernelOp_isCompactOperator
assert_pure_kernel RealSliceState
assert_pure_kernel realTransferL2
assert_pure_kernel realTransferL2_coeFn
assert_pure_kernel transferL2_eq_kernelOperator
assert_pure_kernel transferL2_isCompactOperator
assert_pure_kernel realTransferL2_isCompactOperator
assert_pure_kernel realTransferL2_isSymmetric
assert_pure_kernel realTransferL2_isPositivityImproving
assert_pure_kernel realTransferL2_ne_zero
assert_pure_kernel realTransferL2_groundState
assert_pure_kernel wilsonTemporalGauge_realGroundState
assert_pure_kernel wilsonTemporalGauge_transferL2_isCompactOperator
assert_pure_kernel realKernelOperator_groundState
assert_pure_kernel wilsonGram_uniformGap
assert_pure_kernel not_groundState_of_nonneg_kernel
assert_pure_kernel boolAnti_groundState
assert_pure_kernel boolSign_memLp
assert_pure_kernel boolAnti_not_nonneg
assert_pure_kernel boolUniform_singleton_ne_zero
assert_pure_kernel forall_of_ae_boolUniform
assert_pure_kernel boolSkewKernel
assert_pure_kernel boolSkewKernel_pos
assert_pure_kernel kernelOperator_bool_apply
assert_pure_kernel norm_sq_bool
assert_pure_kernel smul_apply_bool
assert_pure_kernel boolE_memLp
assert_pure_kernel boolE
assert_pure_kernel boolE_apply
assert_pure_kernel boolSkew_no_norm_eigenvector
assert_pure_kernel not_groundState_without_symm
assert_pure_kernel not_groundState_zero_measure

#print axioms kernelOperator_groundState_of_pos
#print axioms realTransferL2_groundState
#print axioms transferL2_isCompactOperator
#print axioms realKernelOperator_groundState
#print axioms wilsonGram_uniformGap
#print axioms wilsonTemporalGauge_realGroundState
#print axioms not_groundState_of_nonneg_kernel
#print axioms boolAnti_not_nonneg
#print axioms not_groundState_without_symm

end PhysProof.Constructive.KernelTransferJentzsch
