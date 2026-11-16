/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Physics.QFT.Constructive.TransferMatrix
import PhysProof.Physics.QFT.Constructive.WilsonPositivePairing
import PhysProof.Physics.QFT.Constructive.WilsonTransferL2SquareRoot
import PhysProof.Analysis.UnboundedOperator.ContinuousMultiplicationOnL2
import Mathlib.MeasureTheory.Function.L2Space
import Mathlib.MeasureTheory.Function.SimpleFuncDenseLp
import Mathlib.Analysis.InnerProductSpace.Adjoint
import Mathlib.Analysis.InnerProductSpace.Positive
import Mathlib.Topology.ContinuousMap.Compact
import Mathlib.Analysis.InnerProductSpace.StarOrder
import Mathlib.Analysis.CStarAlgebra.ContinuousLinearMap
import Mathlib.Analysis.SpecialFunctions.ContinuousFunctionalCalculus.Rpow.Isometric
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

/-!
# The generic transfer matrix on complex L², its positivity criterion and its square root

`Constructive.transferMatrix` (`TransferMatrix.lean`) acts on the raw function type
`SpatialLatticeHilbert d L G = (Fin ((d - 1) * L ^ (d - 1)) → G) → ℂ`, with no inner product
and no completion. The axiom `transferMatrix_spectral_square_root_exists` over it is
degenerate (s919 scope note: it asks only for a bare-function square root, which every
ℂ-homogeneous map has). The repair plan `RQ-4 s919-restate-transfer-sqrt`
(`META/s919-scope/repair/degenerate-relabel/FOLLOWUPS.md`) asks for the transfer matrix as a
bounded operator on `L²` of normalized product Haar, with boundedness, self-adjointness,
positivity under a reflection-positivity hypothesis, and a `CFC.sqrt` square root. This module
is that groundwork. It adds new declarations only; `SpatialLatticeHilbert`, `transferMatrix`,
the axiom and every existing statement are untouched, and nothing here retires or uses the
axiom. Every named declaration below, theorem or definition, is pinned by
`assert_pure_kernel` in the guard block at the end of the file (the two anonymous `local
instance` declarations for the functional calculus are not named and so not guarded).

## What is proved

1. **Integral operators with continuous kernels** (any compact, second-countable Borel space
   `X` with a probability measure `ν`, any `k : C(X × X, ℝ)`). `kernelOp ν k` is a genuine
   bounded `ℂ`-linear operator on `Lp ℂ 2 ν` whose output has the integral representative
   `x ↦ ∫ y, k (x, y) * f y ∂ν` (`kernelOp_coeFn`), with `‖kernelOp ν k‖ ≤ ‖k‖`
   (sup norm). A symmetric kernel gives a self-adjoint operator (`kernelOp_isSelfAdjoint`).
   Positivity in Mathlib's sense is equivalent to nonnegativity of the real part of
   `∫∫ conj (s x) k (x, y) s y` over complex simple functions
   (`kernelOp_isPositive_iff_simpleFunc`, a density argument), and equivalently to the
   in-tree real predicate `WilsonPositivePairing.ScalarPositive` over bounded measurable real
   test functions (`kernelOp_isPositive_iff_scalarPositive`).
   For a real continuous `g`, multiplication `mulOp ν g` is a bounded self-adjoint operator;
   it is the in-tree `UnboundedOperator.mulL2` at the symbol `g` (`mulOp_eq_mulL2`, an
   equality of operators), kept under its own name only for the continuous-symbol API used
   here. A kernel of the form `g x * k₀ (x, y) * g y` is the operator product
   `mulOp g ∘ kernelOp k₀ ∘ mulOp g` (`kernelOp_eq_mulOp_comp`), so positivity of `k₀`
   transfers (`kernelOp_isPositive_of_sandwich`).

2. **The transfer matrix on slice wave functions.** For a compact second-countable Borel
   space `G`, a probability measure `μ` on `G` and a jointly continuous action
   `S : (Fin n → G) → (Fin n → G) → ℝ`, `transferL2 μ β S hS` is `kernelOp` of
   `exp (-β S)` on `SliceState μ n = Lp ℂ 2 (Measure.pi fun _ => μ)`.
   * `transferL2_coeFn_ae_eq_transferMatrix`: for `n = (d - 1) * L ^ (d - 1)` and any
     topological group `G`, the L² operator agrees almost everywhere with
     `transferMatrix G d L β μ S` applied to the representative of the state. This ties the
     new operator to the existing definition without restating it.
   * `norm_transferL2_le` (by the sup norm of the kernel), `norm_transferL2_le_one`
     (when `0 ≤ β * S`), `transferL2_isSelfAdjoint` (symmetric `S`),
     `transferL2_isPositive_iff_simpleFunc`, `transferL2_isPositive_iff_scalarPositive`.
   * `sqrtTransferL2 := CFC.sqrt (transferL2 …)`: always nonnegative; when the transfer
     operator is positive it squares back to it (`sqrtTransferL2_mul_self`), gives
     `T = A† A` (`transferL2_eq_adjoint_mul_sqrt`, the factorization shape RQ-4 asks for,
     conditional on positivity) and is the unique positive square root
     (`sqrtTransferL2_unique`); otherwise it is Mathlib's junk value `0`
     (`sqrtTransferL2_of_not_isPositive`). `transferL2_isPositive_iff_exists_sqrt`:
     the transfer operator is positive iff it has exactly one positive square root.
   * `transferL2_ne_zero`: the transfer operator is never the zero operator (its form at the
     constant state is `∫∫ exp (-β S) > 0`), so `sqrtTransferL2_ne_zero` holds whenever it is
     positive: the square root is not the junk value in the positive case.

3. **Osterwalder–Seiler half-sandwich.** For an action `s U / 2 + K U V + s V / 2` the
   operator is `M ∘ T_K ∘ M` with `M` multiplication by `exp (-β s / 2)`
   (`transferL2_halfSandwich_eq`), so positivity of the kinetic operator `T_K` gives
   positivity of the whole operator for every continuous potential `s`, of either sign.
   For `os : OSKernelDecomposition G n` with continuous spatial and kinetic actions this is
   `transferL2_os_factorization` and `transferL2_isPositive_of_osKernelDecomposition`, the
   continuous analogue of `transferMatrix_kernel_quadratic_nonneg`: its kinetic hypothesis
   is the integral form `ScalarPositive` of the kinetic kernel, not a finite-sum form.

4. **A genuine instance: the temporal-gauge SU(N) kinetic term.** For
   `wilsonKineticAction N n U V = ∑ l, (1 - normalizedTrace (U l * (V l)⁻¹))` on `n` links
   with normalized Haar `suHaar N`, the kinetic operator is positive for every `0 ≤ β`
   (`wilsonKinetic_transferL2_isPositive`, from the in-tree integral Gram theorem
   `WilsonPositivePairing.scalarPositive_exp_sum_normalizedTrace`), so for every continuous
   potential `s` the operator with action `s U / 2 + wilsonKineticAction N n U V + s V / 2` is
   positive and has a unique positive square root
   (`wilsonTemporalGauge_transferL2_isPositive`, `wilsonTemporalGauge_existsUnique_sqrt`).
   `wilsonTemporalGaugeOS` packages it as an `OSKernelDecomposition` when `s ≥ 0`.

## Relation to in-tree constructions

* `WilsonTransferL2.transfer` and `WilsonTransferL2.sqrtTransfer`
  (`WilsonTransferL2.lean`, `WilsonTransferL2SquareRoot.lean`) build the same kind of L²
  integral operator and its `CFC.sqrt` for one specific kernel, the glued Wilson kernel on the
  side-four torus. `kernelOp` is the general construction for any continuous real kernel, and
  the precedent is an instance of it: `wilsonTransferL2_transfer_eq_kernelOp` and
  `wilsonTransferL2_sqrtTransfer_eq_sqrt_kernelOp` are operator equalities, not analogies.
* `mulOp` is `UnboundedOperator.mulL2` at a continuous real symbol (`mulOp_eq_mulL2`).

## Controls

* Coupling: at `N = 2`, one link, the kinetic action is not of the separated form
  `a U + b V` (`wilsonKineticAction_not_separated`, a four-point test with `1` and
  `quarterTurnSU2 = diag(i, -i)`), so the instance is outside the decoupled, rank-at-most-one
  case of `WilsonTransferSquareRoot` Part 3.
* Negative control: on `Bool` with the uniform measure, the symmetric continuous kernel
  `exp (-(σ x σ y))`, `σ = ±1`, gives an operator that is not positive
  (`kernelOp_boolAntiKernel_not_isPositive`, the test function `σ` has quadratic form
  `(e⁻¹ - e) / 2 < 0`) and has no positive square root
  (`kernelOp_boolAntiKernel_no_positive_sqrt`). Symmetry alone does not give positivity, so
  the positivity hypotheses above carry weight.
* Refutations of the weakened statements, proved as negations:
  `not_forall_symmetric_kernelOp_isPositive` (a positivity hypothesis cannot be replaced by
  symmetry: "every symmetric continuous kernel gives a positive operator" is false) and
  `not_forall_kernelOp_isPositive_of_sandwich_without_h₀` (`kernelOp_isPositive_of_sandwich`
  without its hypothesis `h₀` is false, already at `g = 1`).
* Non-vacuity: `transferL2_ne_zero` and, at the SU(N) instance,
  `wilsonKinetic_sqrtTransferL2_ne_zero`, so the square-root statements there are not facts
  about the zero operator.

## What is not proved (scope)

* The degenerate axiom `transferMatrix_spectral_square_root_exists` is not retired, not
  restated and not used; its consumer `transferMatrix_positive_unconditional` is unchanged.
  RQ-4 also asks for that consumer and the Path-β lemmas to be restated over the L² operator;
  neither is done here, so this module is groundwork for RQ-4, not its delivery.
* Positivity is conditional in general (the `Bool` control shows it can fail for a symmetric
  kernel). It is unconditional here only for the temporal-gauge kinetic term above.
* No compactness (Hilbert–Schmidt), no spectral decomposition, no eigenvalues, no spectral
  gap, no continuum or infinite-volume limit: everything is at finite `n`.
* The temporal-gauge instance has no Gauss-law projection onto gauge-invariant states, and
  the potential `s` is an arbitrary continuous function, not the spatial plaquette sum of a
  specific lattice. The kernel is unnormalized (no partition function), so no physical time
  evolution is identified.
-/

noncomputable section
set_option autoImplicit false

namespace PhysProof.Constructive.TransferMatrixL2

open MeasureTheory
open scoped ComplexConjugate InnerProductSpace ENNReal

/-! ## Multiplication by a bounded continuous real function -/

section MultiplicationOperator

variable {X : Type*} [TopologicalSpace X] [CompactSpace X] [MeasurableSpace X]
  [BorelSpace X] {ν : Measure X}

/-- Multiplying an L² class by a bounded continuous function stays in L². -/
theorem mul_memLp (g : C(X, ℝ)) (f : Lp ℂ 2 ν) :
    MemLp (fun x => (g x : ℂ) * f x) 2 ν :=
  (Lp.memLp f).of_le_mul (c := ‖g‖)
    ((Complex.continuous_ofReal.comp g.continuous).aestronglyMeasurable.mul
      (Lp.aestronglyMeasurable f))
    (Filter.Eventually.of_forall fun x => by
      rw [norm_mul, Complex.norm_real]
      exact mul_le_mul_of_nonneg_right (g.norm_coe_le_norm x) (norm_nonneg _))

variable (ν) in
/-- Multiplication by `g` as a `ℂ`-linear map on L² classes. -/
def mulLinear (g : C(X, ℝ)) : Lp ℂ 2 ν →ₗ[ℂ] Lp ℂ 2 ν where
  toFun f := (mul_memLp g f).toLp (fun x => (g x : ℂ) * f x)
  map_add' f h := by
    apply Lp.ext
    filter_upwards [(mul_memLp g (f + h)).coeFn_toLp, (mul_memLp g f).coeFn_toLp,
      (mul_memLp g h).coeFn_toLp, Lp.coeFn_add f h,
      Lp.coeFn_add ((mul_memLp g f).toLp (fun x => (g x : ℂ) * f x))
        ((mul_memLp g h).toLp (fun x => (g x : ℂ) * h x))] with x h1 h2 h3 h4 h5
    rw [h1, h5, Pi.add_apply, h2, h3, h4, Pi.add_apply]
    ring
  map_smul' c f := by
    apply Lp.ext
    filter_upwards [(mul_memLp g (c • f)).coeFn_toLp, (mul_memLp g f).coeFn_toLp,
      Lp.coeFn_smul c f,
      Lp.coeFn_smul c ((mul_memLp g f).toLp (fun x => (g x : ℂ) * f x))] with x h1 h2 h3 h4
    simp only [RingHom.id_apply]
    rw [h1, h4, Pi.smul_apply, h2, h3, Pi.smul_apply, smul_eq_mul, smul_eq_mul]
    ring

theorem norm_mulLinear_le (g : C(X, ℝ)) (f : Lp ℂ 2 ν) :
    ‖mulLinear ν g f‖ ≤ ‖g‖ * ‖f‖ := by
  apply Lp.norm_le_mul_norm_of_ae_le_mul
  filter_upwards [(mul_memLp g f).coeFn_toLp] with x hx
  change mulLinear ν g f x = (g x : ℂ) * f x at hx
  rw [hx, norm_mul, Complex.norm_real]
  exact mul_le_mul_of_nonneg_right (g.norm_coe_le_norm x) (norm_nonneg _)

variable (ν) in
/-- **The bounded multiplication operator** by a continuous real function `g`. This is the
in-tree `UnboundedOperator.mulL2` specialised to the continuous real symbol `g`
(`mulOp_eq_mulL2` below proves the operator equality). -/
def mulOp (g : C(X, ℝ)) : Lp ℂ 2 ν →L[ℂ] Lp ℂ 2 ν :=
  (mulLinear ν g).mkContinuous ‖g‖ (norm_mulLinear_le g)

theorem mulOp_coeFn (g : C(X, ℝ)) (f : Lp ℂ 2 ν) :
    mulOp ν g f =ᵐ[ν] fun x => (g x : ℂ) * f x :=
  (mul_memLp g f).coeFn_toLp

/-- Multiplication by a real function is self-adjoint. -/
theorem mulOp_isSelfAdjoint (g : C(X, ℝ)) : IsSelfAdjoint (mulOp ν g) := by
  refine ContinuousLinearMap.isSelfAdjoint_iff_isSymmetric.mpr fun f h => ?_
  change ⟪mulOp ν g f, h⟫_ℂ = ⟪f, mulOp ν g h⟫_ℂ
  rw [L2.inner_def, L2.inner_def]
  apply integral_congr_ae
  filter_upwards [mulOp_coeFn g f, mulOp_coeFn g h] with x h1 h2
  rw [h1, h2, RCLike.inner_apply', RCLike.inner_apply']
  simp only [map_mul, Complex.conj_ofReal]
  ring

omit [BorelSpace X] in
/-- The symbol bound that `UnboundedOperator.mulL2` asks for, at a continuous real `g`. -/
theorem ae_norm_symbol_le (g : C(X, ℝ)) : ∀ᵐ x ∂ν, ‖(g x : ℂ)‖ ≤ ‖g‖ :=
  Filter.Eventually.of_forall fun x => by
    rw [Complex.norm_real]
    exact g.norm_coe_le_norm x

/-- **`mulOp` is the in-tree multiplication operator.** As bounded operators,
`mulOp ν g = UnboundedOperator.mulL2` with symbol `x ↦ (g x : ℂ)` and bound `‖g‖`. -/
theorem mulOp_eq_mulL2 (g : C(X, ℝ)) :
    mulOp ν g = UnboundedOperator.mulL2 (φ := fun x => (g x : ℂ))
      (Complex.continuous_ofReal.comp g.continuous).measurable (ae_norm_symbol_le g)
      (norm_nonneg g) := by
  ext1 f
  apply Lp.ext
  filter_upwards [mulOp_coeFn g f, UnboundedOperator.mulL2_coeFn (φ := fun x => (g x : ℂ))
    (Complex.continuous_ofReal.comp g.continuous).measurable (ae_norm_symbol_le g)
    (norm_nonneg g) f] with x h1 h2
  rw [h1, h2]

end MultiplicationOperator

/-! ## Integral operators with continuous kernels on a compact probability space -/

section KernelOperator

variable {X : Type*} [TopologicalSpace X] [CompactSpace X] [MeasurableSpace X]
  [BorelSpace X] {ν : Measure X} [IsProbabilityMeasure ν]

omit [MeasurableSpace X] [BorelSpace X] in
/-- A continuous real kernel on a compact space is bounded by its sup norm. -/
theorem norm_kernel_le (k : C(X × X, ℝ)) (x y : X) : ‖(k (x, y) : ℂ)‖ ≤ ‖k‖ := by
  rw [Complex.norm_real]
  exact k.norm_coe_le_norm (x, y)

omit [CompactSpace X] [MeasurableSpace X] [BorelSpace X] in
theorem continuous_kernel_right (k : C(X × X, ℝ)) (x : X) :
    Continuous (fun y => (k (x, y) : ℂ)) :=
  Complex.continuous_ofReal.comp (k.continuous.comp (continuous_const.prodMk continuous_id))

omit [CompactSpace X] [MeasurableSpace X] [BorelSpace X] in
theorem continuous_kernel_left (k : C(X × X, ℝ)) (y : X) :
    Continuous (fun x => (k (x, y) : ℂ)) :=
  Complex.continuous_ofReal.comp (k.continuous.comp (continuous_id.prodMk continuous_const))

variable (ν) in
/-- Each kernel row `y ↦ k (x, y)` is a bounded continuous function, hence in L². -/
theorem row_memLp (k : C(X × X, ℝ)) (x : X) :
    MemLp (fun y => (k (x, y) : ℂ)) 2 ν :=
  MemLp.of_bound (continuous_kernel_right k x).aestronglyMeasurable ‖k‖
    (Filter.Eventually.of_forall (norm_kernel_le k x))

variable (ν) in
/-- A kernel row as an L² equivalence class. -/
def row (k : C(X × X, ℝ)) (x : X) : Lp ℂ 2 ν :=
  (row_memLp ν k x).toLp (fun y => (k (x, y) : ℂ))

/-- Kernel rows have L² norm at most the sup norm, since `ν` is a probability measure. -/
theorem norm_row_le (k : C(X × X, ℝ)) (x : X) : ‖row ν k x‖ ≤ ‖k‖ := by
  have hb : ∀ᵐ y ∂ν, ‖row ν k x y‖ ≤ ‖k‖ := by
    filter_upwards [(row_memLp ν k x).coeFn_toLp] with y hy
    change row ν k x y = (k (x, y) : ℂ) at hy
    rw [hy]
    exact norm_kernel_le k x y
  simpa [measureUnivNNReal] using Lp.norm_le_of_ae_bound (norm_nonneg k) hb

variable (ν) in
/-- The canonical continuous representative of the integral operator applied to `f`. -/
def applyFn (k : C(X × X, ℝ)) (f : Lp ℂ 2 ν) (x : X) : ℂ :=
  ⟪row ν k x, f⟫_ℂ

/-- The inner-product representative is the actual Bochner integral. -/
theorem applyFn_eq_integral (k : C(X × X, ℝ)) (f : Lp ℂ 2 ν) (x : X) :
    applyFn ν k f x = ∫ y, (k (x, y) : ℂ) * f y ∂ν := by
  unfold applyFn
  rw [L2.inner_def]
  apply integral_congr_ae
  filter_upwards [(row_memLp ν k x).coeFn_toLp] with y hy
  change row ν k x y = (k (x, y) : ℂ) at hy
  rw [hy, RCLike.inner_apply']
  simp

/-- Pointwise Cauchy–Schwarz bound for the representative. -/
theorem norm_applyFn_le (k : C(X × X, ℝ)) (f : Lp ℂ 2 ν) (x : X) :
    ‖applyFn ν k f x‖ ≤ ‖k‖ * ‖f‖ :=
  (norm_inner_le_norm _ _).trans
    (mul_le_mul_of_nonneg_right (norm_row_le k x) (norm_nonneg f))

omit [TopologicalSpace X] [CompactSpace X] [BorelSpace X] in
/-- Every L² class is integrable for a probability measure. -/
theorem lp_integrable (f : Lp ℂ 2 ν) : Integrable f ν :=
  MemLp.integrable (by norm_num) (Lp.memLp f)

/-! From here on `X` is second countable: dominated convergence for the continuity of the
representative needs first countability, and measurability of the kernel on `X × X` needs the
product σ-algebra to be Borel. -/

variable [SecondCountableTopology X]

/-- The representative is continuous for every L² input (dominated convergence). -/
theorem continuous_applyFn (k : C(X × X, ℝ)) (f : Lp ℂ 2 ν) :
    Continuous (applyFn ν k f) := by
  change Continuous (fun x => applyFn ν k f x)
  simp_rw [applyFn_eq_integral]
  apply continuous_of_dominated (bound := fun y => ‖k‖ * ‖f y‖)
  · intro x
    exact (continuous_kernel_right k x).aestronglyMeasurable.mul (Lp.aestronglyMeasurable f)
  · intro x
    exact Filter.Eventually.of_forall fun y => by
      rw [norm_mul]
      exact mul_le_mul_of_nonneg_right (norm_kernel_le k x y) (norm_nonneg _)
  · exact (lp_integrable f).norm.const_mul ‖k‖
  · exact Filter.Eventually.of_forall fun y =>
      (continuous_kernel_left k y).mul continuous_const

/-- The representative is bounded, hence in L². -/
theorem applyFn_memLp (k : C(X × X, ℝ)) (f : Lp ℂ 2 ν) :
    MemLp (applyFn ν k f) 2 ν :=
  MemLp.of_bound (continuous_applyFn k f).aestronglyMeasurable (‖k‖ * ‖f‖)
    (Filter.Eventually.of_forall (norm_applyFn_le k f))

variable (ν) in
/-- The integral operator as a `ℂ`-linear map on L² classes. -/
def kernelLinear (k : C(X × X, ℝ)) : Lp ℂ 2 ν →ₗ[ℂ] Lp ℂ 2 ν where
  toFun f := (applyFn_memLp k f).toLp (applyFn ν k f)
  map_add' f g := by
    apply Lp.ext
    filter_upwards [(applyFn_memLp k (f + g)).coeFn_toLp,
      (applyFn_memLp k f).coeFn_toLp,
      (applyFn_memLp k g).coeFn_toLp,
      Lp.coeFn_add ((applyFn_memLp k f).toLp (applyFn ν k f))
        ((applyFn_memLp k g).toLp (applyFn ν k g))] with x hfg hf hg hadd
    rw [hfg, hadd, Pi.add_apply, hf, hg]
    exact inner_add_right _ _ _
  map_smul' c f := by
    apply Lp.ext
    filter_upwards [(applyFn_memLp k (c • f)).coeFn_toLp,
      (applyFn_memLp k f).coeFn_toLp,
      Lp.coeFn_smul c ((applyFn_memLp k f).toLp (applyFn ν k f))] with x hcf hf hsmul
    simp only [RingHom.id_apply]
    rw [hcf, hsmul, Pi.smul_apply, hf]
    exact inner_smul_right _ _ _

theorem norm_kernelLinear_le (k : C(X × X, ℝ)) (f : Lp ℂ 2 ν) :
    ‖kernelLinear ν k f‖ ≤ ‖k‖ * ‖f‖ := by
  apply (Lp.norm_le_of_ae_bound (mul_nonneg (norm_nonneg k) (norm_nonneg f)) ?_).trans_eq
    (by simp [measureUnivNNReal])
  filter_upwards [(applyFn_memLp k f).coeFn_toLp] with x hx
  change kernelLinear ν k f x = applyFn ν k f x at hx
  rw [hx]
  exact norm_applyFn_le k f x

variable (ν) in
/-- **The bounded integral operator** with continuous real kernel `k` on `Lp ℂ 2 ν`. -/
def kernelOp (k : C(X × X, ℝ)) : Lp ℂ 2 ν →L[ℂ] Lp ℂ 2 ν :=
  (kernelLinear ν k).mkContinuous ‖k‖ (norm_kernelLinear_le k)

/-- The operator acts by the integral formula, almost everywhere. -/
theorem kernelOp_coeFn (k : C(X × X, ℝ)) (f : Lp ℂ 2 ν) :
    kernelOp ν k f =ᵐ[ν] fun x => ∫ y, (k (x, y) : ℂ) * f y ∂ν := by
  filter_upwards [(applyFn_memLp k f).coeFn_toLp] with x hx
  change kernelOp ν k f x = applyFn ν k f x at hx
  rw [hx, applyFn_eq_integral]

/-- The operator norm is at most the sup norm of the kernel. -/
theorem norm_kernelOp_le (k : C(X × X, ℝ)) : ‖kernelOp ν k‖ ≤ ‖k‖ :=
  ContinuousLinearMap.opNorm_le_bound _ (norm_nonneg k) (norm_kernelLinear_le k)

omit [TopologicalSpace X] [CompactSpace X] [BorelSpace X] [SecondCountableTopology X]
  [IsProbabilityMeasure ν] in
/-- For a symmetric operator, Mathlib positivity is nonnegativity of `re ⟪f, T f⟫`. -/
theorem isPositive_iff_re_inner_nonneg {T : Lp ℂ 2 ν →L[ℂ] Lp ℂ 2 ν}
    (hT : T.toLinearMap.IsSymmetric) :
    T.IsPositive ↔ ∀ f : Lp ℂ 2 ν, 0 ≤ (⟪f, T f⟫_ℂ).re := by
  constructor
  · intro h f
    simpa only [ContinuousLinearMap.reApplyInnerSelf_apply, inner_re_symm,
      RCLike.re_eq_complex_re] using h.2 f
  · intro h
    refine ⟨hT, fun f => ?_⟩
    simpa only [ContinuousLinearMap.reApplyInnerSelf_apply, inner_re_symm,
      RCLike.re_eq_complex_re] using h f

/-- **Operator-level sandwich.** A kernel `g x * k₀ (x, y) * g y` is the operator product
`mulOp g ∘ kernelOp k₀ ∘ mulOp g`. -/
theorem kernelOp_eq_mulOp_comp (g : C(X, ℝ)) (k₀ k : C(X × X, ℝ))
    (hk : ∀ x y, k (x, y) = g x * k₀ (x, y) * g y) :
    kernelOp ν k = mulOp ν g ∘L kernelOp ν k₀ ∘L mulOp ν g := by
  ext1 f
  apply Lp.ext
  filter_upwards [kernelOp_coeFn k f, mulOp_coeFn g (kernelOp ν k₀ (mulOp ν g f)),
    kernelOp_coeFn k₀ (mulOp ν g f)] with x h1 h2 h3
  rw [ContinuousLinearMap.comp_apply, ContinuousLinearMap.comp_apply, h1, h2, h3,
    ← integral_const_mul]
  apply integral_congr_ae
  filter_upwards [mulOp_coeFn g f] with y hy
  rw [hy, hk]
  push_cast
  ring

/-- Positivity passes through a real sandwich `g x * k₀ (x, y) * g y` (Mathlib's
`IsPositive.conj_adjoint`, with `mulOp g` self-adjoint). -/
theorem kernelOp_isPositive_of_sandwich (g : C(X, ℝ)) (k₀ k : C(X × X, ℝ))
    (hk : ∀ x y, k (x, y) = g x * k₀ (x, y) * g y) (h₀ : (kernelOp ν k₀).IsPositive) :
    (kernelOp ν k).IsPositive := by
  rw [kernelOp_eq_mulOp_comp g k₀ k hk]
  have h := h₀.conj_adjoint (mulOp ν g)
  rwa [(mulOp_isSelfAdjoint g).adjoint_eq] at h

/-- The kernel pairing of two L² classes is absolutely integrable on the product. -/
theorem integrable_pairing (k : C(X × X, ℝ)) (f g : Lp ℂ 2 ν) :
    Integrable (fun p : X × X => conj (f p.1) * (k p : ℂ) * g p.2) (ν.prod ν) := by
  apply (((lp_integrable f).norm.mul_prod (lp_integrable g).norm).const_mul ‖k‖).mono'
  · exact ((Lp.aestronglyMeasurable f).comp_fst.star.mul
      (Complex.continuous_ofReal.comp k.continuous).aestronglyMeasurable).mul
      (Lp.aestronglyMeasurable g).comp_snd
  · exact Filter.Eventually.of_forall fun p => by
      simp only [norm_mul, Complex.norm_conj]
      have hk : ‖(k p : ℂ)‖ ≤ ‖k‖ := by
        rw [Complex.norm_real]; exact k.norm_coe_le_norm p
      calc ‖f p.1‖ * ‖(k p : ℂ)‖ * ‖g p.2‖ ≤ ‖f p.1‖ * ‖k‖ * ‖g p.2‖ := by gcongr
        _ = ‖k‖ * (‖f p.1‖ * ‖g p.2‖) := by ring

/-- The Hilbert-space pairing is the double integral of the kernel. -/
theorem inner_kernelOp_eq_integral (k : C(X × X, ℝ)) (f g : Lp ℂ 2 ν) :
    ⟪f, kernelOp ν k g⟫_ℂ =
      ∫ p : X × X, conj (f p.1) * (k p : ℂ) * g p.2 ∂ν.prod ν := by
  rw [L2.inner_def, integral_prod _ (integrable_pairing k f g)]
  apply integral_congr_ae
  filter_upwards [kernelOp_coeFn k g] with x hx
  rw [hx, RCLike.inner_apply']
  erw [← integral_const_mul (μ := ν) (conj (f x)) (fun y => (k (x, y) : ℂ) * g y)]
  apply integral_congr_ae
  exact Filter.Eventually.of_forall fun y => (mul_assoc _ _ _).symm

/-- A symmetric kernel gives a symmetric operator (exchange of integration variables). -/
theorem kernelOp_isSymmetric (k : C(X × X, ℝ)) (hk : ∀ x y, k (x, y) = k (y, x)) :
    (kernelOp ν k).toLinearMap.IsSymmetric := by
  intro f g
  change ⟪kernelOp ν k f, g⟫_ℂ = ⟪f, kernelOp ν k g⟫_ℂ
  rw [← inner_conj_symm (𝕜 := ℂ) (kernelOp ν k f) g,
    inner_kernelOp_eq_integral, inner_kernelOp_eq_integral]
  erw [← integral_conj (μ := ν.prod ν) (𝕜 := ℂ)]
  rw [← integral_prod_swap (fun p : X × X => conj (f p.1) * (k p : ℂ) * g p.2)]
  apply integral_congr_ae
  exact Filter.Eventually.of_forall fun p => by
    simp only [map_mul, Complex.conj_ofReal, starRingEnd_self_apply, Prod.swap]
    rw [hk p.2 p.1]
    ring

/-- A symmetric kernel gives a self-adjoint bounded operator. -/
theorem kernelOp_isSelfAdjoint (k : C(X × X, ℝ)) (hk : ∀ x y, k (x, y) = k (y, x)) :
    IsSelfAdjoint (kernelOp ν k) :=
  ContinuousLinearMap.isSelfAdjoint_iff_isSymmetric.mpr (kernelOp_isSymmetric k hk)

/-- **Positivity criterion on simple functions.** For a symmetric continuous kernel, the
L² operator is positive iff the double integral `∫∫ conj (s x) k (x, y) s y` has nonnegative
real part for every complex simple function `s`. The reverse direction is the density of
simple functions in L². -/
theorem kernelOp_isPositive_iff_simpleFunc (k : C(X × X, ℝ))
    (hk : ∀ x y, k (x, y) = k (y, x)) :
    (kernelOp ν k).IsPositive ↔
      ∀ s : SimpleFunc X ℂ, 0 ≤ (∫ p : X × X, conj (s p.1) * (k p : ℂ) * s p.2 ∂ν.prod ν).re := by
  rw [isPositive_iff_re_inner_nonneg (kernelOp_isSymmetric k hk)]
  constructor
  · intro h s
    have hmem : MemLp s 2 ν := s.memLp_of_isFiniteMeasure 2 ν
    have hf := h (hmem.toLp s)
    rw [inner_kernelOp_eq_integral] at hf
    convert hf using 2
    apply integral_congr_ae
    filter_upwards [Measure.quasiMeasurePreserving_fst.ae_eq_comp hmem.coeFn_toLp,
      Measure.quasiMeasurePreserving_snd.ae_eq_comp hmem.coeFn_toLp] with p h1 h2
    change hmem.toLp s p.1 = s p.1 at h1
    change hmem.toLp s p.2 = s p.2 at h2
    rw [h1, h2]
  · intro h f
    refine (Lp.simpleFunc.denseRange (E := ℂ) (μ := ν)
      (by norm_num : (2 : ℝ≥0∞) ≠ ∞)).induction_on f ?_ ?_
    · exact isClosed_le continuous_const
        (Complex.continuous_re.comp (continuous_id.inner (kernelOp ν k).continuous))
    · intro s
      let ψ := Lp.simpleFunc.toSimpleFunc s
      rw [inner_kernelOp_eq_integral]
      convert h ψ using 2
      apply integral_congr_ae
      filter_upwards [Measure.quasiMeasurePreserving_fst.ae_eq_comp
        (Lp.simpleFunc.toSimpleFunc_eq_toFun s), Measure.quasiMeasurePreserving_snd.ae_eq_comp
        (Lp.simpleFunc.toSimpleFunc_eq_toFun s)] with p h1 h2
      change ψ p.1 = (s : Lp ℂ 2 ν) p.1 at h1
      change ψ p.2 = (s : Lp ℂ 2 ν) p.2 at h2
      rw [h1, h2]

/-! ### Real bounded-measurable test functions (`ScalarPositive`) -/

theorem re_conj_mul_real_mul (z w : ℂ) (r : ℝ) :
    (conj z * (r : ℂ) * w).re = r * (z.re * w.re) + r * (z.im * w.im) := by
  simp [Complex.mul_re, Complex.mul_im, Complex.conj_re, Complex.conj_im]
  ring

omit [IsProbabilityMeasure ν] in
theorem kernel_boundedMeasurable (k : C(X × X, ℝ)) :
    WilsonPositivePairing.BoundedMeasurable (fun p : X × X => k p) :=
  ⟨k.continuous.measurable, ⟨‖k‖, fun p => by
    simpa only [Real.norm_eq_abs] using k.norm_coe_le_norm p⟩⟩

/-- **Positivity criterion on real test functions.** For a symmetric continuous kernel the
L² operator is positive iff the in-tree predicate `WilsonPositivePairing.ScalarPositive`
holds: `0 ≤ ∫∫ k (x, y) f x f y` for every bounded measurable real `f`. For a real kernel
the real part of the complex form splits into the real forms of the real and imaginary
parts, with no cross terms. -/
theorem kernelOp_isPositive_iff_scalarPositive (k : C(X × X, ℝ))
    (hk : ∀ x y, k (x, y) = k (y, x)) :
    (kernelOp ν k).IsPositive ↔
      WilsonPositivePairing.ScalarPositive ν (fun p : X × X => k p) := by
  constructor
  · intro h f hf
    obtain ⟨M, hM⟩ := hf.2
    have hmem : MemLp (fun x => (f x : ℂ)) 2 ν :=
      MemLp.of_bound (Complex.measurable_ofReal.comp hf.1).aestronglyMeasurable M
        (Filter.Eventually.of_forall fun x => by
          simpa only [Complex.norm_real, Real.norm_eq_abs] using hM x)
    have hq := (isPositive_iff_re_inner_nonneg (kernelOp_isSymmetric k hk)).mp h
      (hmem.toLp _)
    rw [inner_kernelOp_eq_integral] at hq
    have heq : (∫ p : X × X, conj ((hmem.toLp (fun x => (f x : ℂ))) p.1) * (k p : ℂ) *
        (hmem.toLp (fun x => (f x : ℂ))) p.2 ∂ν.prod ν) =
        ((∫ p : X × X, k p * f p.1 * f p.2 ∂ν.prod ν : ℝ) : ℂ) := by
      rw [← integral_complex_ofReal]
      apply integral_congr_ae
      filter_upwards [Measure.quasiMeasurePreserving_fst.ae_eq_comp hmem.coeFn_toLp,
        Measure.quasiMeasurePreserving_snd.ae_eq_comp hmem.coeFn_toLp] with p h1 h2
      change hmem.toLp _ p.1 = (f p.1 : ℂ) at h1
      change hmem.toLp _ p.2 = (f p.2 : ℂ) at h2
      rw [h1, h2, Complex.conj_ofReal]
      push_cast
      ring
    rw [heq, Complex.ofReal_re] at hq
    exact hq
  · intro h
    rw [kernelOp_isPositive_iff_simpleFunc k hk]
    intro s
    obtain ⟨C, hC⟩ := s.exists_forall_norm_le
    have hr : WilsonPositivePairing.BoundedMeasurable (fun x => (s x).re) :=
      ⟨Complex.measurable_re.comp s.measurable,
        ⟨C, fun x => (Complex.abs_re_le_norm _).trans (hC x)⟩⟩
    have hi : WilsonPositivePairing.BoundedMeasurable (fun x => (s x).im) :=
      ⟨Complex.measurable_im.comp s.measurable,
        ⟨C, fun x => (Complex.abs_im_le_norm _).trans (hC x)⟩⟩
    have hint : Integrable (fun p : X × X => conj (s p.1) * (k p : ℂ) * s p.2) (ν.prod ν) := by
      refine Integrable.of_bound ?_ (C * ‖k‖ * C) (Filter.Eventually.of_forall fun p => ?_)
      · have hm1 : Measurable (fun p : X × X => conj (s p.1)) :=
          Complex.continuous_conj.measurable.comp (s.measurable.comp measurable_fst)
        have hm2 : Measurable (fun p : X × X => (k p : ℂ)) :=
          Complex.measurable_ofReal.comp k.continuous.measurable
        exact ((hm1.mul hm2).mul (s.measurable.comp measurable_snd)).aestronglyMeasurable
      · simp only [norm_mul, Complex.norm_conj, Complex.norm_real]
        have hk' : ‖k p‖ ≤ ‖k‖ := k.norm_coe_le_norm p
        have h1 := hC p.1
        have h2 := hC p.2
        have hC0 : 0 ≤ C := (norm_nonneg _).trans h1
        exact mul_le_mul (mul_le_mul h1 hk' (norm_nonneg _) hC0) h2 (norm_nonneg _)
          (mul_nonneg hC0 (norm_nonneg _))
    have hre := Complex.reCLM.integral_comp_comm hint
    simp only [Complex.reCLM_apply] at hre
    rw [← hre]
    simp only [re_conj_mul_real_mul]
    have hK := kernel_boundedMeasurable k
    have hA := WilsonPositivePairing.integrable_scalarPairing ν hK hr hr
    have hB := WilsonPositivePairing.integrable_scalarPairing ν hK hi hi
    have hsplit : (∫ p : X × X, (k p * ((s p.1).re * (s p.2).re) +
        k p * ((s p.1).im * (s p.2).im)) ∂ν.prod ν) =
        WilsonPositivePairing.scalarPairing ν (fun p : X × X => k p) (fun x => (s x).re)
          (fun x => (s x).re) +
        WilsonPositivePairing.scalarPairing ν (fun p : X × X => k p) (fun x => (s x).im)
          (fun x => (s x).im) := by
      unfold WilsonPositivePairing.scalarPairing
      rw [← integral_add hA hB]
      apply integral_congr_ae
      exact Filter.Eventually.of_forall fun p => by simp only; ring
    rw [hsplit]
    exact add_nonneg (h _ hr) (h _ hi)

end KernelOperator

/-! ## The glued Wilson L² operator is an instance of `kernelOp` -/

section WilsonGluedPrecedent

variable {N : ℕ} (ν₀ : Fin 4)

/-- The glued Wilson kernel of `WilsonTransferL2` as a continuous function on pairs. -/
def wilsonGluedKernel (β : ℝ) :
    C(WilsonLinkHaar.HalfConfig N ν₀ × WilsonLinkHaar.HalfConfig N ν₀, ℝ) :=
  ⟨fun p => WilsonTransferL2.kernel ν₀ β p.1 p.2, WilsonTransferL2.continuous_kernel ν₀ β⟩

/-- **Precedent as an instance.** The interacting glued Wilson operator
`WilsonTransferL2.transfer` is `kernelOp` of its kernel on normalized product Haar. -/
theorem wilsonTransferL2_transfer_eq_kernelOp {β : ℝ} (hβ : 0 ≤ β) :
    WilsonTransferL2.transfer (N := N) ν₀ hβ =
      kernelOp (WilsonLinkHaar.halfMeasure N ν₀) (wilsonGluedKernel ν₀ β) := by
  ext1 f
  apply Lp.ext
  filter_upwards [WilsonTransferL2.transfer_coeFn ν₀ hβ f,
    kernelOp_coeFn (wilsonGluedKernel (N := N) ν₀ β) f] with X h1 h2
  rw [h1, h2, WilsonTransferL2.applyFn_eq_integral]
  rfl

local instance : NonUnitalIsometricContinuousFunctionalCalculus ℝ
    (WilsonTransferL2.State N ν₀ →L[ℂ] WilsonTransferL2.State N ν₀) IsSelfAdjoint :=
  IsSelfAdjoint.instNonUnitalIsometricContinuousFunctionalCalculus

/-- The precedent's square root `WilsonTransferL2.sqrtTransfer` is `CFC.sqrt` of `kernelOp`
of the glued kernel, the same construction as `sqrtTransferL2`. -/
theorem wilsonTransferL2_sqrtTransfer_eq_sqrt_kernelOp {β : ℝ} (hβ : 0 ≤ β) :
    WilsonTransferL2.sqrtTransfer (N := N) ν₀ hβ =
      CFC.sqrt (kernelOp (WilsonLinkHaar.halfMeasure N ν₀) (wilsonGluedKernel ν₀ β)) := by
  rw [WilsonTransferL2.sqrtTransfer, wilsonTransferL2_transfer_eq_kernelOp]

end WilsonGluedPrecedent

/-! ## The transfer matrix on L² of slice configurations -/

section Transfer

variable {G : Type*} [TopologicalSpace G] [CompactSpace G] [MeasurableSpace G]
  [BorelSpace G] [SecondCountableTopology G] (μ : Measure G) [IsProbabilityMeasure μ]

/-- Product measure on configurations of one spatial slice with `n` links. -/
abbrev sliceMeasure (n : ℕ) : Measure (Fin n → G) := Measure.pi fun _ => μ

/-- Complex L² of slice configurations: the honest Hilbert space behind
`SpatialLatticeHilbert`, as almost-everywhere classes. -/
abbrev SliceState (n : ℕ) := Lp ℂ 2 (sliceMeasure μ n)

variable {μ}

/-- The transfer-matrix kernel `exp (-β S (U, V))` as a continuous function. -/
def transferKernel {n : ℕ} (β : ℝ) (S : (Fin n → G) → (Fin n → G) → ℝ)
    (hS : Continuous (Function.uncurry S)) : C((Fin n → G) × (Fin n → G), ℝ) :=
  ⟨fun p => Real.exp (-β * S p.1 p.2), Real.continuous_exp.comp (continuous_const.mul hS)⟩

omit [CompactSpace G] [MeasurableSpace G] [BorelSpace G] [SecondCountableTopology G] in
@[simp] theorem transferKernel_apply {n : ℕ} (β : ℝ) (S : (Fin n → G) → (Fin n → G) → ℝ)
    (hS : Continuous (Function.uncurry S)) (U V : Fin n → G) :
    transferKernel β S hS (U, V) = Real.exp (-β * S U V) := rfl

variable (μ) in
/-- **The transfer matrix as a bounded operator on L²** of a slice with `n` links:
`(T f)(U) = ∫ exp (-β S (U, V)) f (V) dμ^n (V)`, for a jointly continuous action `S`. -/
def transferL2 {n : ℕ} (β : ℝ) (S : (Fin n → G) → (Fin n → G) → ℝ)
    (hS : Continuous (Function.uncurry S)) : SliceState μ n →L[ℂ] SliceState μ n :=
  kernelOp (sliceMeasure μ n) (transferKernel β S hS)

/-- The L² transfer operator acts by the integral formula of `transferMatrix`, a.e. -/
theorem transferL2_coeFn {n : ℕ} (β : ℝ) (S : (Fin n → G) → (Fin n → G) → ℝ)
    (hS : Continuous (Function.uncurry S)) (f : SliceState μ n) :
    transferL2 μ β S hS f =ᵐ[sliceMeasure μ n]
      fun U => ∫ V, Complex.exp (-(β : ℂ) * (S U V : ℂ)) * f V ∂sliceMeasure μ n := by
  filter_upwards [kernelOp_coeFn (transferKernel β S hS) f] with U hU
  rw [transferL2, hU]
  congr 1
  funext V
  rw [transferKernel_apply, Complex.ofReal_exp]
  push_cast
  ring_nf

/-- **Tie to `Constructive.transferMatrix`.** On a slice with `(d - 1) * L ^ (d - 1)` links of
a topological group `G`, the L² operator applied to a state agrees almost everywhere with the
legacy raw-function `transferMatrix G d L β μ S` applied to the state's representative. -/
theorem transferL2_coeFn_ae_eq_transferMatrix [Group G] [IsTopologicalGroup G] (d L : ℕ) (β : ℝ)
    (S : (Fin ((d - 1) * L ^ (d - 1)) → G) → (Fin ((d - 1) * L ^ (d - 1)) → G) → ℝ)
    (hS : Continuous (Function.uncurry S)) (f : SliceState μ ((d - 1) * L ^ (d - 1))) :
    (transferL2 μ β S hS f : (Fin ((d - 1) * L ^ (d - 1)) → G) → ℂ)
      =ᵐ[sliceMeasure μ ((d - 1) * L ^ (d - 1))]
      transferMatrix G d L β μ S (f : (Fin ((d - 1) * L ^ (d - 1)) → G) → ℂ) := by
  filter_upwards [transferL2_coeFn β S hS f] with U hU
  rw [hU]
  rfl

/-- The operator norm is at most the sup norm of `exp (-β S)`. -/
theorem norm_transferL2_le {n : ℕ} (β : ℝ) (S : (Fin n → G) → (Fin n → G) → ℝ)
    (hS : Continuous (Function.uncurry S)) :
    ‖transferL2 μ β S hS‖ ≤ ‖transferKernel β S hS‖ :=
  norm_kernelOp_le _

/-- When `β S ≥ 0` everywhere (e.g. `β ≥ 0` and a Wilson-type action `S ≥ 0`), the transfer
operator is a contraction. -/
theorem norm_transferL2_le_one {n : ℕ} (β : ℝ) (S : (Fin n → G) → (Fin n → G) → ℝ)
    (hS : Continuous (Function.uncurry S)) (hβS : ∀ U V, 0 ≤ β * S U V) :
    ‖transferL2 μ β S hS‖ ≤ 1 := by
  refine (norm_transferL2_le β S hS).trans ?_
  rw [ContinuousMap.norm_le _ zero_le_one]
  rintro ⟨U, V⟩
  rw [transferKernel_apply, Real.norm_eq_abs, abs_of_pos (Real.exp_pos _),
    Real.exp_le_one_iff]
  linarith [hβS U V]

/-- A symmetric action gives a self-adjoint transfer operator. -/
theorem transferL2_isSelfAdjoint {n : ℕ} (β : ℝ) (S : (Fin n → G) → (Fin n → G) → ℝ)
    (hS : Continuous (Function.uncurry S)) (hsymm : ∀ U V, S U V = S V U) :
    IsSelfAdjoint (transferL2 μ β S hS) :=
  kernelOp_isSelfAdjoint _ fun U V => by simp only [transferKernel_apply, hsymm U V]

/-- The quadratic form of the transfer operator is the double integral of its kernel. -/
theorem inner_transferL2_eq_integral {n : ℕ} (β : ℝ) (S : (Fin n → G) → (Fin n → G) → ℝ)
    (hS : Continuous (Function.uncurry S)) (f g : SliceState μ n) :
    ⟪f, transferL2 μ β S hS g⟫_ℂ =
      ∫ p : (Fin n → G) × (Fin n → G),
        conj (f p.1) * (Real.exp (-β * S p.1 p.2) : ℂ) * g p.2
          ∂(sliceMeasure μ n).prod (sliceMeasure μ n) :=
  inner_kernelOp_eq_integral _ f g

/-- **Positivity criterion (simple functions)** for a symmetric action. -/
theorem transferL2_isPositive_iff_simpleFunc {n : ℕ} (β : ℝ)
    (S : (Fin n → G) → (Fin n → G) → ℝ) (hS : Continuous (Function.uncurry S))
    (hsymm : ∀ U V, S U V = S V U) :
    (transferL2 μ β S hS).IsPositive ↔
      ∀ s : SimpleFunc (Fin n → G) ℂ, 0 ≤ (∫ p : (Fin n → G) × (Fin n → G),
        conj (s p.1) * (Real.exp (-β * S p.1 p.2) : ℂ) * s p.2
          ∂(sliceMeasure μ n).prod (sliceMeasure μ n)).re :=
  kernelOp_isPositive_iff_simpleFunc _ fun U V => by simp only [transferKernel_apply, hsymm U V]

/-- **Positivity criterion (real bounded measurable test functions)** for a symmetric action:
L² positivity is exactly `ScalarPositive` of the kernel `exp (-β S)`. -/
theorem transferL2_isPositive_iff_scalarPositive {n : ℕ} (β : ℝ)
    (S : (Fin n → G) → (Fin n → G) → ℝ) (hS : Continuous (Function.uncurry S))
    (hsymm : ∀ U V, S U V = S V U) :
    (transferL2 μ β S hS).IsPositive ↔
      WilsonPositivePairing.ScalarPositive (sliceMeasure μ n)
        (fun p : (Fin n → G) × (Fin n → G) => Real.exp (-β * S p.1 p.2)) :=
  kernelOp_isPositive_iff_scalarPositive _ fun U V => by
    simp only [transferKernel_apply, hsymm U V]

/-! ### The CFC square root -/

local instance {n : ℕ} : NonUnitalIsometricContinuousFunctionalCalculus ℝ
    (SliceState μ n →L[ℂ] SliceState μ n) IsSelfAdjoint :=
  IsSelfAdjoint.instNonUnitalIsometricContinuousFunctionalCalculus

/-- The continuous-functional-calculus square root of the L² transfer operator. It is only
meaningful when the operator is positive; otherwise it is Mathlib's junk value `0`
(`sqrtTransferL2_of_not_isPositive`). -/
def sqrtTransferL2 {n : ℕ} (β : ℝ) (S : (Fin n → G) → (Fin n → G) → ℝ)
    (hS : Continuous (Function.uncurry S)) : SliceState μ n →L[ℂ] SliceState μ n :=
  CFC.sqrt (transferL2 μ β S hS)

theorem sqrtTransferL2_nonneg {n : ℕ} (β : ℝ) (S : (Fin n → G) → (Fin n → G) → ℝ)
    (hS : Continuous (Function.uncurry S)) : 0 ≤ sqrtTransferL2 (μ := μ) β S hS :=
  CFC.sqrt_nonneg _

theorem sqrtTransferL2_isPositive {n : ℕ} (β : ℝ) (S : (Fin n → G) → (Fin n → G) → ℝ)
    (hS : Continuous (Function.uncurry S)) : (sqrtTransferL2 (μ := μ) β S hS).IsPositive :=
  ContinuousLinearMap.nonneg_iff_isPositive.mp (sqrtTransferL2_nonneg β S hS)

/-- For a positive transfer operator, the square root squares back to it. -/
theorem sqrtTransferL2_mul_self {n : ℕ} (β : ℝ) (S : (Fin n → G) → (Fin n → G) → ℝ)
    (hS : Continuous (Function.uncurry S)) (hpos : (transferL2 μ β S hS).IsPositive) :
    sqrtTransferL2 β S hS * sqrtTransferL2 β S hS = transferL2 μ β S hS :=
  CFC.sqrt_mul_sqrt_self _ (ContinuousLinearMap.nonneg_iff_isPositive.mpr hpos)

/-- Uniqueness among positive bounded operators, with no spectral premise. -/
theorem sqrtTransferL2_unique {n : ℕ} (β : ℝ) (S : (Fin n → G) → (Fin n → G) → ℝ)
    (hS : Continuous (Function.uncurry S)) (A : SliceState μ n →L[ℂ] SliceState μ n)
    (hA : A.IsPositive) (hsq : A * A = transferL2 μ β S hS) :
    sqrtTransferL2 β S hS = A :=
  CFC.sqrt_unique hsq (ContinuousLinearMap.nonneg_iff_isPositive.mpr hA)

/-- Without positivity the CFC square root is the junk value `0`. -/
theorem sqrtTransferL2_of_not_isPositive {n : ℕ} (β : ℝ) (S : (Fin n → G) → (Fin n → G) → ℝ)
    (hS : Continuous (Function.uncurry S)) (hpos : ¬ (transferL2 μ β S hS).IsPositive) :
    sqrtTransferL2 (μ := μ) β S hS = 0 :=
  CFC.sqrt_of_not_nonneg fun h => hpos (ContinuousLinearMap.nonneg_iff_isPositive.mp h)

/-- The factorization shape RQ-4 asks for, conditional on positivity of the transfer
operator (`hpos`): it is then `A† A` with `A` its positive square root, a bounded linear
operator on L². This is groundwork only: the axiom `transferMatrix_spectral_square_root_exists`
and its consumers are not restated here. -/
theorem transferL2_eq_adjoint_mul_sqrt {n : ℕ} (β : ℝ) (S : (Fin n → G) → (Fin n → G) → ℝ)
    (hS : Continuous (Function.uncurry S)) (hpos : (transferL2 μ β S hS).IsPositive) :
    transferL2 μ β S hS =
      ContinuousLinearMap.adjoint (sqrtTransferL2 β S hS) * sqrtTransferL2 β S hS := by
  rw [(sqrtTransferL2_isPositive β S hS).isSelfAdjoint.adjoint_eq,
    sqrtTransferL2_mul_self β S hS hpos]

/-- The transfer operator is positive iff it has exactly one positive square root. -/
theorem transferL2_isPositive_iff_exists_sqrt {n : ℕ} (β : ℝ)
    (S : (Fin n → G) → (Fin n → G) → ℝ) (hS : Continuous (Function.uncurry S)) :
    (transferL2 μ β S hS).IsPositive ↔
      ∃! A : SliceState μ n →L[ℂ] SliceState μ n,
        A.IsPositive ∧ A * A = transferL2 μ β S hS := by
  constructor
  · intro hpos
    refine ⟨sqrtTransferL2 β S hS, ⟨sqrtTransferL2_isPositive β S hS,
      sqrtTransferL2_mul_self β S hS hpos⟩, fun A hA => ?_⟩
    exact (sqrtTransferL2_unique β S hS A hA.1 hA.2).symm
  · rintro ⟨A, ⟨hA, hsq⟩, -⟩
    rw [← hsq]
    have h := (ContinuousLinearMap.isPositive_adjoint_comp_self A)
    rwa [hA.isSelfAdjoint.adjoint_eq] at h

/-- **Non-vacuity.** The transfer operator is never the zero operator: its form at the
constant state `1` is `∫∫ exp (-β S) > 0`. -/
theorem transferL2_ne_zero {n : ℕ} (β : ℝ) (S : (Fin n → G) → (Fin n → G) → ℝ)
    (hS : Continuous (Function.uncurry S)) : transferL2 μ β S hS ≠ 0 := by
  intro h0
  set ν := sliceMeasure μ n
  let one : Lp ℂ 2 ν := Lp.const 2 ν (1 : ℂ)
  have hinner := inner_transferL2_eq_integral β S hS one one
  rw [h0, zero_apply, inner_zero_right] at hinner
  have hcongr : (∫ p : (Fin n → G) × (Fin n → G),
      conj (one p.1) * (Real.exp (-β * S p.1 p.2) : ℂ) * one p.2 ∂ν.prod ν) =
      ((∫ p : (Fin n → G) × (Fin n → G), Real.exp (-β * S p.1 p.2) ∂ν.prod ν : ℝ) : ℂ) := by
    rw [← integral_complex_ofReal]
    apply integral_congr_ae
    filter_upwards [Measure.quasiMeasurePreserving_fst.ae_eq_comp (Lp.coeFn_const (p := 2)
      (μ := ν) (c := (1 : ℂ))), Measure.quasiMeasurePreserving_snd.ae_eq_comp
      (Lp.coeFn_const (p := 2) (μ := ν) (c := (1 : ℂ)))] with p h1 h2
    change one p.1 = 1 at h1
    change one p.2 = 1 at h2
    rw [h1, h2]
    simp
  rw [hcongr] at hinner
  have hint : Integrable (fun p : (Fin n → G) × (Fin n → G) => Real.exp (-β * S p.1 p.2))
      (ν.prod ν) :=
    (transferKernel β S hS).continuous.integrable_of_hasCompactSupport
      (HasCompactSupport.of_compactSpace _) |>.congr (Filter.Eventually.of_forall fun _ => rfl)
  have hpos := integral_exp_pos (μ := ν.prod ν) (f := fun p => -β * S p.1 p.2) hint
  have := congrArg Complex.re hinner
  simp only [Complex.zero_re, Complex.ofReal_re] at this
  linarith

/-- For a positive transfer operator the CFC square root is not the junk value `0`. -/
theorem sqrtTransferL2_ne_zero {n : ℕ} (β : ℝ) (S : (Fin n → G) → (Fin n → G) → ℝ)
    (hS : Continuous (Function.uncurry S)) (hpos : (transferL2 μ β S hS).IsPositive) :
    sqrtTransferL2 (μ := μ) β S hS ≠ 0 := by
  intro h
  have hsq := sqrtTransferL2_mul_self β S hS hpos
  rw [h, zero_mul] at hsq
  exact transferL2_ne_zero β S hS hsq.symm

/-! ### Half-sandwich actions `s U / 2 + K U V + s V / 2` -/

theorem transferL2_congr {n : ℕ} (β : ℝ) {S S' : (Fin n → G) → (Fin n → G) → ℝ}
    (hS : Continuous (Function.uncurry S)) (hS' : Continuous (Function.uncurry S'))
    (h : S = S') : transferL2 μ β S hS = transferL2 μ β S' hS' := by
  subst h
  rfl

omit [CompactSpace G] [MeasurableSpace G] [BorelSpace G] [SecondCountableTopology G] in
theorem continuous_halfSandwich {n : ℕ} (s : (Fin n → G) → ℝ) (hs : Continuous s)
    (K : (Fin n → G) → (Fin n → G) → ℝ) (hK : Continuous (Function.uncurry K)) :
    Continuous (Function.uncurry fun U V : Fin n → G => s U / 2 + K U V + s V / 2) :=
  (((hs.comp continuous_fst).div_const 2).add hK).add ((hs.comp continuous_snd).div_const 2)

/-- The multiplication weight `exp (-β s / 2)` of the half-sandwich. -/
def halfWeight {n : ℕ} (β : ℝ) (s : (Fin n → G) → ℝ) (hs : Continuous s) :
    C(Fin n → G, ℝ) :=
  ⟨fun U => Real.exp (-β * s U / 2),
    Real.continuous_exp.comp ((continuous_const.mul hs).div_const 2)⟩

/-- **Osterwalder–Seiler factorization at operator level**: the transfer operator of
`s U / 2 + K U V + s V / 2` is `M ∘ T_K ∘ M`, `M` multiplication by `exp (-β s / 2)`. -/
theorem transferL2_halfSandwich_eq {n : ℕ} (β : ℝ) (s : (Fin n → G) → ℝ) (hs : Continuous s)
    (K : (Fin n → G) → (Fin n → G) → ℝ) (hK : Continuous (Function.uncurry K)) :
    transferL2 μ β (fun U V => s U / 2 + K U V + s V / 2) (continuous_halfSandwich s hs K hK) =
      mulOp (sliceMeasure μ n) (halfWeight β s hs) ∘L transferL2 μ β K hK ∘L
        mulOp (sliceMeasure μ n) (halfWeight β s hs) :=
  kernelOp_eq_mulOp_comp _ _ _ fun U V => by
    simp only [transferKernel_apply, halfWeight, ContinuousMap.coe_mk]
    rw [← Real.exp_add, ← Real.exp_add]
    congr 1
    ring

/-- A positive kinetic operator gives a positive transfer operator for every continuous
potential `s`, of either sign. -/
theorem transferL2_halfSandwich_isPositive {n : ℕ} (β : ℝ) (s : (Fin n → G) → ℝ)
    (hs : Continuous s) (K : (Fin n → G) → (Fin n → G) → ℝ)
    (hK : Continuous (Function.uncurry K)) (hKpos : (transferL2 μ β K hK).IsPositive) :
    (transferL2 μ β (fun U V => s U / 2 + K U V + s V / 2)
      (continuous_halfSandwich s hs K hK)).IsPositive := by
  rw [transferL2_halfSandwich_eq]
  have h := hKpos.conj_adjoint (mulOp (sliceMeasure μ n) (halfWeight β s hs))
  rwa [(mulOp_isSelfAdjoint (halfWeight β s hs)).adjoint_eq] at h

end Transfer

/-! ## `OSKernelDecomposition`: the continuous analogue of
`transferMatrix_kernel_quadratic_nonneg` -/

section OsterwalderSeiler

variable {G : Type*} [TopologicalSpace G] [CompactSpace G]
  [MeasurableSpace G] [BorelSpace G] [SecondCountableTopology G]
  {μ : Measure G} [IsProbabilityMeasure μ] {n : ℕ}

omit [TopologicalSpace G] [CompactSpace G] [MeasurableSpace G] [BorelSpace G]
  [SecondCountableTopology G] in
theorem osTemporalAction_eq (os : OSKernelDecomposition G n) :
    os.temporalAction = fun U V => os.spatialAction U / 2 + os.kineticAction U V +
      os.spatialAction V / 2 :=
  funext fun U => funext fun V => os.decomposition U V

omit [CompactSpace G] [MeasurableSpace G] [BorelSpace G] [SecondCountableTopology G] in
theorem continuous_osTemporalAction (os : OSKernelDecomposition G n)
    (hsp : Continuous os.spatialAction) (hkin : Continuous (Function.uncurry os.kineticAction)) :
    Continuous (Function.uncurry os.temporalAction) := by
  rw [osTemporalAction_eq]
  exact continuous_halfSandwich _ hsp _ hkin

omit [TopologicalSpace G] [CompactSpace G] [MeasurableSpace G] [BorelSpace G]
  [SecondCountableTopology G] in
/-- The total action of an `OSKernelDecomposition` is symmetric. -/
theorem osTemporalAction_symm (os : OSKernelDecomposition G n) (U V : Fin n → G) :
    os.temporalAction U V = os.temporalAction V U := by
  rw [os.decomposition, os.decomposition, os.kineticAction_symm]
  ring

/-- `T = M ∘ T_kin ∘ M` for an `OSKernelDecomposition` with continuous actions. -/
theorem transferL2_os_factorization (os : OSKernelDecomposition G n) (β : ℝ)
    (hsp : Continuous os.spatialAction) (hkin : Continuous (Function.uncurry os.kineticAction)) :
    transferL2 μ β os.temporalAction (continuous_osTemporalAction os hsp hkin) =
      mulOp (sliceMeasure μ n) (halfWeight β os.spatialAction hsp) ∘L
        transferL2 μ β os.kineticAction hkin ∘L
          mulOp (sliceMeasure μ n) (halfWeight β os.spatialAction hsp) := by
  rw [transferL2_congr β _ (continuous_halfSandwich _ hsp _ hkin) (osTemporalAction_eq os)]
  exact transferL2_halfSandwich_eq β _ hsp _ hkin

/-- Positivity of the kinetic operator gives positivity of the total transfer operator. -/
theorem transferL2_isPositive_of_os_kinetic_isPositive (os : OSKernelDecomposition G n) (β : ℝ)
    (hsp : Continuous os.spatialAction) (hkin : Continuous (Function.uncurry os.kineticAction))
    (hT : (transferL2 μ β os.kineticAction hkin).IsPositive) :
    (transferL2 μ β os.temporalAction (continuous_osTemporalAction os hsp hkin)).IsPositive := by
  rw [transferL2_congr β _ (continuous_halfSandwich _ hsp _ hkin) (osTemporalAction_eq os)]
  exact transferL2_halfSandwich_isPositive β _ hsp _ hkin hT

/-- **Transfer-operator positivity from an OS decomposition (L² form).** The continuous
analogue of `transferMatrix_kernel_quadratic_nonneg`: if the kinetic kernel
`exp (-β S_kin)` is positive semidefinite in integral form (`ScalarPositive` over bounded
measurable real test functions), then the L² transfer operator of the total action is
positive. The hypothesis is about the kinetic kernel only; the spatial factors are absorbed
by the operator sandwich. -/
theorem transferL2_isPositive_of_osKernelDecomposition (os : OSKernelDecomposition G n) (β : ℝ)
    (hsp : Continuous os.spatialAction) (hkin : Continuous (Function.uncurry os.kineticAction))
    (hkin_psd : WilsonPositivePairing.ScalarPositive (sliceMeasure μ n)
      (fun p : (Fin n → G) × (Fin n → G) => Real.exp (-β * os.kineticAction p.1 p.2))) :
    (transferL2 μ β os.temporalAction (continuous_osTemporalAction os hsp hkin)).IsPositive :=
  transferL2_isPositive_of_os_kinetic_isPositive os β hsp hkin
    ((transferL2_isPositive_iff_scalarPositive β _ hkin os.kineticAction_symm).mpr hkin_psd)

/-- Under the same hypothesis the transfer operator has exactly one positive square root. -/
theorem existsUnique_sqrt_of_osKernelDecomposition (os : OSKernelDecomposition G n) (β : ℝ)
    (hsp : Continuous os.spatialAction) (hkin : Continuous (Function.uncurry os.kineticAction))
    (hkin_psd : WilsonPositivePairing.ScalarPositive (sliceMeasure μ n)
      (fun p : (Fin n → G) × (Fin n → G) => Real.exp (-β * os.kineticAction p.1 p.2))) :
    ∃! A : SliceState μ n →L[ℂ] SliceState μ n, A.IsPositive ∧
      A * A = transferL2 μ β os.temporalAction (continuous_osTemporalAction os hsp hkin) :=
  (transferL2_isPositive_iff_exists_sqrt β _ _).mp
    (transferL2_isPositive_of_osKernelDecomposition os β hsp hkin hkin_psd)

end OsterwalderSeiler

/-! ## Temporal-gauge SU(N) kinetic term -/

section WilsonTemporalGauge

open WilsonConfiguration WilsonTorusSymmetry WilsonReflectionPairing

/-- The temporal-gauge Wilson kinetic action between two slices of `n` spatial links:
`∑ l, (1 - normalizedTrace (U l * (V l)⁻¹))`. With temporal links set to `1`, the temporal
plaquette over link `l` has holonomy `U l * (V l)⁻¹`. -/
def wilsonKineticAction (N n : ℕ) (U V : Fin n → GaugeGroup N) : ℝ :=
  ∑ l, (1 - normalizedTrace (U l * (V l)⁻¹))

theorem continuous_normalizedTrace (N : ℕ) : Continuous (normalizedTrace (N := N)) := by
  unfold normalizedTrace
  exact continuous_const.mul (Complex.continuous_re.comp continuous_subtype_val.matrix_trace)

theorem continuous_kineticTerm (N n : ℕ) (l : Fin n) :
    Continuous (fun p : (Fin n → GaugeGroup N) × (Fin n → GaugeGroup N) =>
      1 - normalizedTrace (p.1 l * (p.2 l)⁻¹)) :=
  continuous_const.sub ((TransferMatrixL2.continuous_normalizedTrace N).comp
    (((continuous_apply l).comp continuous_fst).mul
      ((continuous_apply l).comp continuous_snd).inv))

theorem continuous_wilsonKineticAction (N n : ℕ) :
    Continuous (Function.uncurry (wilsonKineticAction N n)) :=
  continuous_finsetSum Finset.univ fun l _ => continuous_kineticTerm N n l

theorem wilsonKineticAction_symm (N n : ℕ) (U V : Fin n → GaugeGroup N) :
    wilsonKineticAction N n U V = wilsonKineticAction N n V U := by
  unfold wilsonKineticAction
  refine Finset.sum_congr rfl fun l _ => ?_
  rw [← normalizedTrace_inv (U l * (V l)⁻¹), mul_inv_rev, inv_inv]

theorem wilsonKineticAction_eq (N n : ℕ) (U V : Fin n → GaugeGroup N) :
    wilsonKineticAction N n U V = (n : ℝ) - ∑ l, normalizedTrace (U l * (V l)⁻¹) := by
  simp [wilsonKineticAction, Finset.sum_sub_distrib]

/-- The kinetic kernel `exp (-β S_kin)` is positive semidefinite in integral form for every
`0 ≤ β`: it is `exp (-β n)` times the in-tree integral Gram kernel
`exp (β ∑ l, normalizedTrace (U l * (V l)⁻¹))`. -/
theorem scalarPositive_wilsonKinetic (N n : ℕ) {β : ℝ} (hβ : 0 ≤ β) :
    WilsonPositivePairing.ScalarPositive (sliceMeasure (suHaar N) n)
      (fun p : (Fin n → GaugeGroup N) × (Fin n → GaugeGroup N) =>
        Real.exp (-β * wilsonKineticAction N n p.1 p.2)) := by
  intro f hf
  have h := WilsonPositivePairing.scalarPositive_exp_sum_normalizedTrace
    (sliceMeasure (suHaar N) n) (fun (l : Fin n) (U : Fin n → GaugeGroup N) => U l)
    (fun l => measurable_pi_apply l) hβ f hf
  have heq : WilsonPositivePairing.scalarPairing (sliceMeasure (suHaar N) n)
      (fun p : (Fin n → GaugeGroup N) × (Fin n → GaugeGroup N) =>
        Real.exp (-β * wilsonKineticAction N n p.1 p.2)) f f =
      Real.exp (-β * n) * WilsonPositivePairing.scalarPairing (sliceMeasure (suHaar N) n)
        (fun p : (Fin n → GaugeGroup N) × (Fin n → GaugeGroup N) =>
          Real.exp (β * ∑ l, normalizedTrace (p.1 l * (p.2 l)⁻¹))) f f := by
    unfold WilsonPositivePairing.scalarPairing
    rw [← integral_const_mul]
    congr 1
    funext p
    show Real.exp (-β * wilsonKineticAction N n p.1 p.2) * f p.1 * f p.2 =
      Real.exp (-β * n) * (Real.exp (β * ∑ l, normalizedTrace (p.1 l * (p.2 l)⁻¹)) *
        f p.1 * f p.2)
    rw [wilsonKineticAction_eq, show -β * ((n : ℝ) - ∑ l, normalizedTrace (p.1 l * (p.2 l)⁻¹)) =
      -β * n + β * ∑ l, normalizedTrace (p.1 l * (p.2 l)⁻¹) by ring, Real.exp_add]
    ring
  rw [heq]
  exact mul_nonneg (Real.exp_pos _).le h

/-- The temporal-gauge kinetic transfer operator on `L²(SU(N)^n, Haar)` is positive for
every `0 ≤ β`. -/
theorem wilsonKinetic_transferL2_isPositive (N n : ℕ) {β : ℝ} (hβ : 0 ≤ β) :
    (transferL2 (suHaar N) β (wilsonKineticAction N n)
      (continuous_wilsonKineticAction N n)).IsPositive :=
  (transferL2_isPositive_iff_scalarPositive β _ _ (wilsonKineticAction_symm N n)).mpr
    (scalarPositive_wilsonKinetic N n hβ)

/-- At the SU(N) kinetic instance the CFC square root is a nonzero positive operator. -/
theorem wilsonKinetic_sqrtTransferL2_ne_zero (N n : ℕ) {β : ℝ} (hβ : 0 ≤ β) :
    sqrtTransferL2 (μ := suHaar N) β (wilsonKineticAction N n)
      (continuous_wilsonKineticAction N n) ≠ 0 :=
  sqrtTransferL2_ne_zero β _ _ (wilsonKinetic_transferL2_isPositive N n hβ)

/-- **Positivity of the temporal-gauge SU(N) transfer operator.** For `0 ≤ β` and any
continuous potential `s` on slice configurations, the L² transfer operator with action
`s U / 2 + wilsonKineticAction N n U V + s V / 2` is positive. No Gauss-law projection is
taken, and `s` is arbitrary (not tied to a specific spatial plaquette sum). -/
theorem wilsonTemporalGauge_transferL2_isPositive (N n : ℕ) {β : ℝ} (hβ : 0 ≤ β)
    (s : (Fin n → GaugeGroup N) → ℝ) (hs : Continuous s) :
    (transferL2 (suHaar N) β (fun U V => s U / 2 + wilsonKineticAction N n U V + s V / 2)
      (continuous_halfSandwich s hs _ (continuous_wilsonKineticAction N n))).IsPositive :=
  transferL2_halfSandwich_isPositive β s hs _ _ (wilsonKinetic_transferL2_isPositive N n hβ)

/-- The temporal-gauge SU(N) transfer operator has exactly one positive square root. -/
theorem wilsonTemporalGauge_existsUnique_sqrt (N n : ℕ) {β : ℝ} (hβ : 0 ≤ β)
    (s : (Fin n → GaugeGroup N) → ℝ) (hs : Continuous s) :
    ∃! A : SliceState (suHaar N) n →L[ℂ] SliceState (suHaar N) n, A.IsPositive ∧
      A * A = transferL2 (suHaar N) β (fun U V => s U / 2 + wilsonKineticAction N n U V + s V / 2)
        (continuous_halfSandwich s hs _ (continuous_wilsonKineticAction N n)) :=
  (transferL2_isPositive_iff_exists_sqrt β _ _).mp
    (wilsonTemporalGauge_transferL2_isPositive N n hβ s hs)

/-- The temporal-gauge action as an `OSKernelDecomposition` (a producer with genuine
adjacent-slice coupling; the structure requires `s ≥ 0`). -/
def wilsonTemporalGaugeOS (N n : ℕ) (s : (Fin n → GaugeGroup N) → ℝ) (hs0 : ∀ U, 0 ≤ s U) :
    OSKernelDecomposition (GaugeGroup N) n where
  temporalAction U V := s U / 2 + wilsonKineticAction N n U V + s V / 2
  spatialAction := s
  kineticAction := wilsonKineticAction N n
  decomposition _ _ := rfl
  spatialAction_nonneg := hs0
  kineticAction_symm := wilsonKineticAction_symm N n

theorem normalizedTrace_one_su2 : normalizedTrace (1 : GaugeGroup 2) = 1 := by
  have h := trace_pairing_not_product_of_traces.1
  rwa [mul_inv_cancel] at h

theorem normalizedTrace_quarterTurnSU2 : normalizedTrace quarterTurnSU2 = 0 :=
  mul_self_eq_zero.mp trace_pairing_not_product_of_traces.2

/-- **Coupling control.** At `N = 2` with one link the kinetic action is not of separated
form `a U + b V`: at `1` and `diag(i, -i)` the diagonal values sum to `0` and the off-diagonal
values sum to `2`. -/
theorem wilsonKineticAction_not_separated :
    ¬ ∃ a b : (Fin 1 → GaugeGroup 2) → ℝ,
      ∀ U V, wilsonKineticAction 2 1 U V = a U + b V := by
  rintro ⟨a, b, hab⟩
  have h11 := hab (fun _ => 1) (fun _ => 1)
  have hqq := hab (fun _ => quarterTurnSU2) (fun _ => quarterTurnSU2)
  have h1q := hab (fun _ => 1) (fun _ => quarterTurnSU2)
  have hq1 := hab (fun _ => quarterTurnSU2) (fun _ => 1)
  simp only [wilsonKineticAction, Finset.univ_unique, Finset.sum_singleton, mul_inv_cancel,
    one_mul, inv_one, mul_one, normalizedTrace_inv, normalizedTrace_one_su2,
    normalizedTrace_quarterTurnSU2] at h11 hqq h1q hq1
  linarith

end WilsonTemporalGauge

/-! ## Negative control: a symmetric kernel that is not positive -/

section NegativeControl

/-- The sign `σ = ±1` on `Bool`. -/
def boolSign (b : Bool) : ℝ := if b then 1 else -1

/-- The symmetric anti-ferromagnetic kernel `exp (-(σ x σ y))` on `Bool`. -/
def boolAntiKernel : C(Bool × Bool, ℝ) :=
  ⟨fun p => Real.exp (-(boolSign p.1 * boolSign p.2)), continuous_of_discreteTopology⟩

/-- The uniform probability measure on `Bool`. -/
def boolUniform : Measure Bool := (2⁻¹ : ℝ≥0∞) • Measure.count

instance isProbabilityMeasure_boolUniform : IsProbabilityMeasure boolUniform :=
  ⟨by
    rw [boolUniform, Measure.smul_apply, Measure.count_univ, ENat.card_eq_coe_fintype_card,
      Fintype.card_bool, smul_eq_mul]
    exact ENNReal.inv_mul_cancel (by norm_num) (by norm_num)⟩

theorem boolAntiKernel_symm (x y : Bool) : boolAntiKernel (x, y) = boolAntiKernel (y, x) := by
  simp only [boolAntiKernel, ContinuousMap.coe_mk, mul_comm]

theorem integral_boolUniform (f : Bool → ℝ) :
    ∫ b, f b ∂boolUniform = (f true + f false) / 2 := by
  simp [boolUniform, integral_smul_measure, integral_count]
  ring

theorem scalarPairing_boolAntiKernel :
    WilsonPositivePairing.scalarPairing boolUniform (fun p : Bool × Bool => boolAntiKernel p)
      boolSign boolSign = (Real.exp (-1) - Real.exp 1) / 2 := by
  unfold WilsonPositivePairing.scalarPairing
  rw [integral_prod _ Integrable.of_finite]
  simp only [integral_boolUniform]
  simp [boolAntiKernel, boolSign]
  ring

/-- **Negative control.** The symmetric continuous kernel `exp (-(σ x σ y))` on `Bool` gives
an L² operator that is not positive: the test function `σ` has form `(e⁻¹ - e) / 2 < 0`. -/
theorem kernelOp_boolAntiKernel_not_isPositive :
    ¬ (kernelOp boolUniform boolAntiKernel).IsPositive := by
  rw [kernelOp_isPositive_iff_scalarPositive _ boolAntiKernel_symm]
  intro h
  have hb : WilsonPositivePairing.BoundedMeasurable boolSign :=
    ⟨measurable_of_finite _, ⟨1, fun b => by cases b <;> simp [boolSign]⟩⟩
  have h0 := h boolSign hb
  rw [scalarPairing_boolAntiKernel] at h0
  have : Real.exp (-1) < Real.exp 1 := Real.exp_lt_exp.mpr (by norm_num)
  linarith

/-- Consequently that operator has no positive square root at all. -/
theorem kernelOp_boolAntiKernel_no_positive_sqrt :
    ¬ ∃ A : Lp ℂ 2 boolUniform →L[ℂ] Lp ℂ 2 boolUniform,
      A.IsPositive ∧ A * A = kernelOp boolUniform boolAntiKernel := by
  rintro ⟨A, hA, hsq⟩
  apply kernelOp_boolAntiKernel_not_isPositive
  rw [← hsq]
  have h := ContinuousLinearMap.isPositive_adjoint_comp_self A
  rwa [hA.isSelfAdjoint.adjoint_eq] at h

/-- **Refutation of the weakened criterion.** "Every symmetric continuous kernel gives a
positive operator" is false, so the positivity hypotheses of this module cannot be dropped in
favour of symmetry. -/
theorem not_forall_symmetric_kernelOp_isPositive :
    ¬ ∀ k : C(Bool × Bool, ℝ), (∀ x y, k (x, y) = k (y, x)) →
        (kernelOp boolUniform k).IsPositive := fun h =>
  kernelOp_boolAntiKernel_not_isPositive (h _ boolAntiKernel_symm)

/-- **Refutation of the mutant sandwich lemma.** `kernelOp_isPositive_of_sandwich` without its
hypothesis `h₀` is false, already at `g = 1` and `k₀ = k = boolAntiKernel`. -/
theorem not_forall_kernelOp_isPositive_of_sandwich_without_h₀ :
    ¬ (∀ (g : C(Bool, ℝ)) (k₀ k : C(Bool × Bool, ℝ)),
        (∀ x y, k (x, y) = g x * k₀ (x, y) * g y) → (kernelOp boolUniform k).IsPositive) := by
  intro h
  exact kernelOp_boolAntiKernel_not_isPositive
    (h 1 boolAntiKernel boolAntiKernel (fun x y => by simp))

end NegativeControl

/-! ## Concrete instances -/

section Examples

open WilsonConfiguration WilsonTorusSymmetry

/-- A single-link potential `∑ l, (1 - normalizedTrace (U l))`, used only as a non-constant
continuous `s` in the examples below (not the spatial plaquette sum). -/
def singleLinkPotential (N n : ℕ) (U : Fin n → GaugeGroup N) : ℝ :=
  ∑ l, (1 - normalizedTrace (U l))

theorem continuous_singleLinkPotential (N n : ℕ) : Continuous (singleLinkPotential N n) :=
  continuous_finsetSum Finset.univ fun l _ =>
    continuous_const.sub ((TransferMatrixL2.continuous_normalizedTrace N).comp
      (continuous_apply l))

-- SU(2), one link, β = 1, zero potential: the kinetic transfer operator is positive.
example : (transferL2 (suHaar 2) 1 (fun U V => (0 : ℝ) / 2 + wilsonKineticAction 2 1 U V + 0 / 2)
    (continuous_halfSandwich (fun _ => (0 : ℝ)) continuous_const _
      (continuous_wilsonKineticAction 2 1))).IsPositive :=
  wilsonTemporalGauge_transferL2_isPositive 2 1 zero_le_one (fun _ => 0) continuous_const

-- SU(3), four links, β = 2, a non-constant potential: a unique positive square root.
example : ∃! A : SliceState (suHaar 3) 4 →L[ℂ] SliceState (suHaar 3) 4, A.IsPositive ∧
    A * A = transferL2 (suHaar 3) 2
      (fun U V => singleLinkPotential 3 4 U / 2 + wilsonKineticAction 3 4 U V +
        singleLinkPotential 3 4 V / 2)
      (continuous_halfSandwich _ (continuous_singleLinkPotential 3 4) _
        (continuous_wilsonKineticAction 3 4)) :=
  wilsonTemporalGauge_existsUnique_sqrt 3 4 (by norm_num) _ (continuous_singleLinkPotential 3 4)

-- The tie to the legacy `transferMatrix` at `d = 2`, `L = 1` (one spatial link), SU(2).
example (f : SliceState (suHaar 2) ((2 - 1) * 1 ^ (2 - 1))) :
    (transferL2 (suHaar 2) 1 (wilsonKineticAction 2 _) (continuous_wilsonKineticAction 2 _) f :
        (Fin ((2 - 1) * 1 ^ (2 - 1)) → GaugeGroup 2) → ℂ)
      =ᵐ[sliceMeasure (suHaar 2) _]
      transferMatrix (GaugeGroup 2) 2 1 1 (suHaar 2) (wilsonKineticAction 2 _)
        (f : (Fin ((2 - 1) * 1 ^ (2 - 1)) → GaugeGroup 2) → ℂ) :=
  transferL2_coeFn_ae_eq_transferMatrix 2 1 1 _ _ f

-- The OS producer carries the coupled kinetic action.
example : (wilsonTemporalGaugeOS 2 1 (fun _ => 0) (fun _ => le_refl 0)).kineticAction =
    wilsonKineticAction 2 1 := rfl

-- The glued Wilson precedent at SU(2), direction 0, β = 1 is `kernelOp` of its kernel.
example : WilsonTransferL2.transfer (N := 2) (0 : Fin 4) zero_le_one =
    kernelOp (WilsonLinkHaar.halfMeasure 2 (0 : Fin 4)) (wilsonGluedKernel (0 : Fin 4) 1) :=
  wilsonTransferL2_transfer_eq_kernelOp (0 : Fin 4) zero_le_one

-- SU(3), four links, β = 2: the kinetic square root is a nonzero positive operator.
example : sqrtTransferL2 (μ := suHaar 3) 2 (wilsonKineticAction 3 4)
    (continuous_wilsonKineticAction 3 4) ≠ 0 ∧
    (sqrtTransferL2 (μ := suHaar 3) 2 (wilsonKineticAction 3 4)
      (continuous_wilsonKineticAction 3 4)).IsPositive :=
  ⟨wilsonKinetic_sqrtTransferL2_ne_zero 3 4 (by norm_num), sqrtTransferL2_isPositive _ _ _⟩

end Examples

#check @kernelOp
#check @transferL2
#check @transferL2_coeFn_ae_eq_transferMatrix
#check @transferL2_isPositive_of_osKernelDecomposition
#check @sqrtTransferL2
#check @wilsonTemporalGauge_transferL2_isPositive
#check @OSKernelDecomposition
#check @mulOp_eq_mulL2
#check @wilsonTransferL2_transfer_eq_kernelOp
#check @transferL2_ne_zero
#check @not_forall_symmetric_kernelOp_isPositive

-- Every named declaration of this module, in source order (102 guards). The two anonymous `local instance`
-- declarations for the functional calculus are not named and are not listed.
assert_pure_kernel mul_memLp
assert_pure_kernel mulLinear
assert_pure_kernel norm_mulLinear_le
assert_pure_kernel mulOp
assert_pure_kernel mulOp_coeFn
assert_pure_kernel mulOp_isSelfAdjoint
assert_pure_kernel ae_norm_symbol_le
assert_pure_kernel mulOp_eq_mulL2
assert_pure_kernel norm_kernel_le
assert_pure_kernel continuous_kernel_right
assert_pure_kernel continuous_kernel_left
assert_pure_kernel row_memLp
assert_pure_kernel row
assert_pure_kernel norm_row_le
assert_pure_kernel applyFn
assert_pure_kernel applyFn_eq_integral
assert_pure_kernel norm_applyFn_le
assert_pure_kernel lp_integrable
assert_pure_kernel continuous_applyFn
assert_pure_kernel applyFn_memLp
assert_pure_kernel kernelLinear
assert_pure_kernel norm_kernelLinear_le
assert_pure_kernel kernelOp
assert_pure_kernel kernelOp_coeFn
assert_pure_kernel norm_kernelOp_le
assert_pure_kernel isPositive_iff_re_inner_nonneg
assert_pure_kernel kernelOp_eq_mulOp_comp
assert_pure_kernel kernelOp_isPositive_of_sandwich
assert_pure_kernel integrable_pairing
assert_pure_kernel inner_kernelOp_eq_integral
assert_pure_kernel kernelOp_isSymmetric
assert_pure_kernel kernelOp_isSelfAdjoint
assert_pure_kernel kernelOp_isPositive_iff_simpleFunc
assert_pure_kernel re_conj_mul_real_mul
assert_pure_kernel kernel_boundedMeasurable
assert_pure_kernel kernelOp_isPositive_iff_scalarPositive
assert_pure_kernel wilsonGluedKernel
assert_pure_kernel wilsonTransferL2_transfer_eq_kernelOp
assert_pure_kernel wilsonTransferL2_sqrtTransfer_eq_sqrt_kernelOp
assert_pure_kernel sliceMeasure
assert_pure_kernel SliceState
assert_pure_kernel transferKernel
assert_pure_kernel transferKernel_apply
assert_pure_kernel transferL2
assert_pure_kernel transferL2_coeFn
assert_pure_kernel transferL2_coeFn_ae_eq_transferMatrix
assert_pure_kernel norm_transferL2_le
assert_pure_kernel norm_transferL2_le_one
assert_pure_kernel transferL2_isSelfAdjoint
assert_pure_kernel inner_transferL2_eq_integral
assert_pure_kernel transferL2_isPositive_iff_simpleFunc
assert_pure_kernel transferL2_isPositive_iff_scalarPositive
assert_pure_kernel sqrtTransferL2
assert_pure_kernel sqrtTransferL2_nonneg
assert_pure_kernel sqrtTransferL2_isPositive
assert_pure_kernel sqrtTransferL2_mul_self
assert_pure_kernel sqrtTransferL2_unique
assert_pure_kernel sqrtTransferL2_of_not_isPositive
assert_pure_kernel transferL2_eq_adjoint_mul_sqrt
assert_pure_kernel transferL2_isPositive_iff_exists_sqrt
assert_pure_kernel transferL2_ne_zero
assert_pure_kernel sqrtTransferL2_ne_zero
assert_pure_kernel transferL2_congr
assert_pure_kernel continuous_halfSandwich
assert_pure_kernel halfWeight
assert_pure_kernel transferL2_halfSandwich_eq
assert_pure_kernel transferL2_halfSandwich_isPositive
assert_pure_kernel osTemporalAction_eq
assert_pure_kernel continuous_osTemporalAction
assert_pure_kernel osTemporalAction_symm
assert_pure_kernel transferL2_os_factorization
assert_pure_kernel transferL2_isPositive_of_os_kinetic_isPositive
assert_pure_kernel transferL2_isPositive_of_osKernelDecomposition
assert_pure_kernel existsUnique_sqrt_of_osKernelDecomposition
assert_pure_kernel wilsonKineticAction
assert_pure_kernel continuous_normalizedTrace
assert_pure_kernel continuous_kineticTerm
assert_pure_kernel continuous_wilsonKineticAction
assert_pure_kernel wilsonKineticAction_symm
assert_pure_kernel wilsonKineticAction_eq
assert_pure_kernel scalarPositive_wilsonKinetic
assert_pure_kernel wilsonKinetic_transferL2_isPositive
assert_pure_kernel wilsonKinetic_sqrtTransferL2_ne_zero
assert_pure_kernel wilsonTemporalGauge_transferL2_isPositive
assert_pure_kernel wilsonTemporalGauge_existsUnique_sqrt
assert_pure_kernel wilsonTemporalGaugeOS
assert_pure_kernel normalizedTrace_one_su2
assert_pure_kernel normalizedTrace_quarterTurnSU2
assert_pure_kernel wilsonKineticAction_not_separated
assert_pure_kernel boolSign
assert_pure_kernel boolAntiKernel
assert_pure_kernel boolUniform
assert_pure_kernel isProbabilityMeasure_boolUniform
assert_pure_kernel boolAntiKernel_symm
assert_pure_kernel integral_boolUniform
assert_pure_kernel scalarPairing_boolAntiKernel
assert_pure_kernel kernelOp_boolAntiKernel_not_isPositive
assert_pure_kernel kernelOp_boolAntiKernel_no_positive_sqrt
assert_pure_kernel not_forall_symmetric_kernelOp_isPositive
assert_pure_kernel not_forall_kernelOp_isPositive_of_sandwich_without_h₀
assert_pure_kernel singleLinkPotential
assert_pure_kernel continuous_singleLinkPotential

assert_no_sorry transferL2
assert_no_sorry transferL2_coeFn_ae_eq_transferMatrix
assert_no_sorry transferL2_isPositive_of_osKernelDecomposition
assert_no_sorry sqrtTransferL2_mul_self
assert_no_sorry wilsonTemporalGauge_transferL2_isPositive
assert_no_sorry kernelOp_boolAntiKernel_not_isPositive

#print axioms transferL2_coeFn_ae_eq_transferMatrix
#print axioms norm_transferL2_le_one
#print axioms transferL2_isSelfAdjoint
#print axioms transferL2_isPositive_iff_simpleFunc
#print axioms transferL2_isPositive_iff_scalarPositive
#print axioms transferL2_isPositive_of_osKernelDecomposition
#print axioms sqrtTransferL2_mul_self
#print axioms sqrtTransferL2_unique
#print axioms transferL2_isPositive_iff_exists_sqrt
#print axioms wilsonTemporalGauge_transferL2_isPositive
#print axioms wilsonTemporalGauge_existsUnique_sqrt
#print axioms wilsonKineticAction_not_separated
#print axioms kernelOp_boolAntiKernel_not_isPositive
#print axioms mulOp_eq_mulL2
#print axioms wilsonTransferL2_transfer_eq_kernelOp
#print axioms wilsonTransferL2_sqrtTransfer_eq_sqrt_kernelOp
#print axioms transferL2_ne_zero
#print axioms sqrtTransferL2_ne_zero
#print axioms wilsonKinetic_sqrtTransferL2_ne_zero
#print axioms not_forall_symmetric_kernelOp_isPositive
#print axioms not_forall_kernelOp_isPositive_of_sandwich_without_h₀

end PhysProof.Constructive.TransferMatrixL2
