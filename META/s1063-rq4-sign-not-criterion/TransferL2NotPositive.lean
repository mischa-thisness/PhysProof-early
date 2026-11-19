import «META».«s1063-rq4-sign-not-criterion».TransferSignNotCriterion
import PhysProof.Physics.QFT.Constructive.TransferMatrixL2
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

/-!
# s1063 RQ-4: the `ℤ/5` transfer operator on genuine L² is self-adjoint and not positive

META evidence for the open decision `s919-degenerate-restatement-queue`, item RQ-4
`s919-restate-transfer-sqrt`. `TransferSignNotCriterion.lean` (this directory) shows, on raw
functions and the in-tree `Constructive.transferMatrix`, that the `ℤ/5` action
`S = s(dist)` (symmetric, nonnegative, strictly minimised on the diagonal) has a negative
quadratic form and no pairing-symmetric square root. This file carries that result to the
in-tree L² operator `TransferMatrixL2.transferL2` (`TransferMatrixL2.lean`, on main), which
is the bounded operator on `Lp ℂ 2` that the RQ-4 restatement would be phrased over. It
replaces the earlier "argued, not kernel-checked" transfer from raw functions to `Lp` with
a kernel-checked one, for this model.

## What is proved

Model: as in `TransferSignNotCriterion.lean` (`G5 = Multiplicative (ZMod 5)`, discrete
topology and σ-algebra, `d = 2`, `L = 1`, so `n5 = (2 - 1) * 1 ^ (2 - 1)` links and five
configurations, `μ5` uniform, `β = 1`). `S5` is continuous because the configuration space
is discrete (`continuous_S5`), so `T5L2 := transferL2 μ5 1 S5 continuous_S5` is defined.

* `inner_toL2`: for every raw state `ψ`, the L² inner product `⟪[ψ], T5L2 [ψ]⟫` equals the
  raw-function pairing `slicePairing μ5 ψ (T5 ψ)`, where `[ψ]` is the `Lp` class of `ψ`
  (every function is in `L²` here). The proof goes through the in-tree tie
  `transferL2_coeFn_ae_eq_transferMatrix`, not through a second computation.
* `zmod5_transferL2_form`: at the rational test state, `Re ⟪[ψ], T5L2 [ψ]⟫ = -2767/62500`.
  `zmod5_transferL2_form_const` (positive control): at the constant state it is `141/250`.
* `zmod5_transferL2_isSelfAdjoint`: `T5L2` is self-adjoint (the action is symmetric; via
  the in-tree `transferL2_isSelfAdjoint`).
* **`zmod5_transferL2_not_isPositive`**: `T5L2` is not positive in Mathlib's sense.
* **`zmod5_transferL2_no_selfAdjoint_sqrt`**: no bounded self-adjoint `A` on this `Lp`
  space has `A * A = T5L2` (a self-adjoint square makes `A† A`, which is positive).
  `zmod5_transferL2_no_positive_sqrt`: in particular no positive one.
* `zmod5_sqrtTransferL2_eq_zero`: the in-tree `CFC.sqrt` root `sqrtTransferL2` of this
  operator is Mathlib's junk value `0`; a `CFC.sqrt`-based restatement without a positivity
  hypothesis would be about the zero operator on this model.
* `naive_L2_restatement_false`: "for every jointly continuous action on this slice that is
  symmetric, nonnegative and strictly minimised on the diagonal, `transferL2` is positive"
  is false (instance `S5`).
* `zmod5_transferL2_sign_not_criterion` bundles the action properties with
  self-adjointness, non-positivity, the absence of a self-adjoint root and the junk value.

## Relation to in-tree results

`TransferMatrixL2.lean` already proves that a strictly positive symmetric kernel can give a
non-positive operator: `kernelOp_boolAntiKernel_not_isPositive`,
`kernelOp_boolAntiKernel_no_positive_sqrt` and `not_forall_symmetric_kernelOp_isPositive`
(on `Bool`, kernel `exp (-(σ x σ y))`), and `KernelTransferJentzsch.boolAnti_not_nonneg`
records the same kernel. That action `σ x σ y` is `1` on the diagonal and `-1` off it: it
is maximised on the diagonal and takes negative values. The `ℤ/5` action here is
nonnegative, zero on the diagonal, strictly positive off it and strictly increasing with
distance, so it satisfies every sign condition one might try in place of positivity, and
the operator is still not positive. This file adds no generic L² theory; it instantiates the
in-tree `transferL2` and its tie to `transferMatrix`.

## What is NOT proved

* One finite toy model only (one link, `ℤ/5`, an action chosen by hand). Nothing here is
  about compact Lie groups, the Wilson action, or the L² statement RQ-4 would make for them.
* The degenerate axiom `transferMatrix_spectral_square_root_exists` is neither used nor
  restated; no in-tree statement, axiom or count changes.
* `naive_L2_restatement_false` refutes one universally quantified sign condition on this
  slice; it does not say which positivity hypothesis RQ-4 should adopt.
-/

namespace PhysProof.S1063RQ4

open MeasureTheory PhysProof.Constructive PhysProof.Constructive.TransferMatrixL2
open scoped ComplexConjugate InnerProductSpace

noncomputable section

/-- The number of spatial links of the slice, `(d - 1) * L ^ (d - 1)` at `d = 2`, `L = 1`. -/
abbrev n5 : ℕ := (2 - 1) * 1 ^ (2 - 1)

/-- The action is jointly continuous: the configuration space is discrete. -/
theorem continuous_S5 : Continuous (Function.uncurry S5) := continuous_of_discreteTopology

/-- **The `ℤ/5` transfer matrix as a bounded operator on `Lp ℂ 2`** (the in-tree
`transferL2` at `μ5`, `β = 1`, `S5`). -/
abbrev T5L2 : SliceState μ5 n5 →L[ℂ] SliceState μ5 n5 := transferL2 μ5 1 S5 continuous_S5

/-- On this finite discrete model every raw state is in `L²`. -/
theorem memLp_slice (ψ : Slice 2 1 G5) : MemLp ψ 2 (sliceMeasure μ5 n5) := MemLp.of_discrete

/-- The `Lp` class of a raw state. -/
def toL2 (ψ : Slice 2 1 G5) : SliceState μ5 n5 := (memLp_slice ψ).toLp ψ

/-- **The L² form is the raw-function form.** For every raw state `ψ`,
`⟪[ψ], T5L2 [ψ]⟫ = slicePairing μ5 ψ (T5 ψ)`, via the in-tree tie
`transferL2_coeFn_ae_eq_transferMatrix`. -/
theorem inner_toL2 (ψ : Slice 2 1 G5) :
    ⟪toL2 ψ, T5L2 (toL2 ψ)⟫_ℂ = slicePairing μ5 ψ (T5 ψ) := by
  have h1 : (toL2 ψ : Cfg5 → ℂ) =ᵐ[sliceMeasure μ5 n5] ψ := MemLp.coeFn_toLp _
  have h2 := transferL2_coeFn_ae_eq_transferMatrix (μ := μ5) 2 1 1 S5 continuous_S5 (toL2 ψ)
  have h3 : transferMatrix G5 2 1 1 μ5 S5 (toL2 ψ : Cfg5 → ℂ) = T5 ψ := by
    funext U
    show ∫ V, _ ∂_ = ∫ V, _ ∂_
    refine integral_congr_ae ?_
    filter_upwards [h1] with V hV
    rw [hV]
  rw [MeasureTheory.L2.inner_def]
  unfold slicePairing
  refine integral_congr_ae ?_
  filter_upwards [h1, h2] with V hV1 hV2
  rw [hV1, hV2, h3]
  exact RCLike.inner_apply' _ _

/-- **The L² form is negative at the rational test state:** `-2767/62500`. -/
theorem zmod5_transferL2_form :
    (⟪toL2 testState, T5L2 (toL2 testState)⟫_ℂ).re = -2767 / 62500 := by
  rw [inner_toL2, form_testState]

/-- Positive control: at the constant state the L² form is `141/250 > 0`. -/
theorem zmod5_transferL2_form_const :
    (⟪toL2 constState, T5L2 (toL2 constState)⟫_ℂ).re = 141 / 250 := by
  rw [inner_toL2, form_const]

/-- The `ℤ/5` L² transfer operator is self-adjoint (symmetric action). -/
theorem zmod5_transferL2_isSelfAdjoint : IsSelfAdjoint T5L2 :=
  transferL2_isSelfAdjoint 1 S5 continuous_S5 S5_symm

/-- **The `ℤ/5` L² transfer operator is not positive**, although its action is symmetric,
nonnegative and strictly minimised on the diagonal. -/
theorem zmod5_transferL2_not_isPositive : ¬ T5L2.IsPositive := by
  intro h
  have h0 : 0 ≤ (⟪toL2 testState, T5L2 (toL2 testState)⟫_ℂ).re := by
    simpa only [ContinuousLinearMap.reApplyInnerSelf_apply, inner_re_symm,
      RCLike.re_eq_complex_re] using h.2 (toL2 testState)
  rw [zmod5_transferL2_form] at h0
  norm_num at h0

/-- **No bounded self-adjoint square root on L².** If `A` is self-adjoint then
`A * A = A† A` is positive, which `T5L2` is not. -/
theorem zmod5_transferL2_no_selfAdjoint_sqrt :
    ¬ ∃ A : SliceState μ5 n5 →L[ℂ] SliceState μ5 n5, IsSelfAdjoint A ∧ A * A = T5L2 := by
  rintro ⟨A, hA, hsq⟩
  apply zmod5_transferL2_not_isPositive
  rw [← hsq]
  have h := ContinuousLinearMap.isPositive_adjoint_comp_self A
  rwa [hA.adjoint_eq] at h

/-- In particular there is no positive square root on L². -/
theorem zmod5_transferL2_no_positive_sqrt :
    ¬ ∃ A : SliceState μ5 n5 →L[ℂ] SliceState μ5 n5, A.IsPositive ∧ A * A = T5L2 := by
  rintro ⟨A, hA, hsq⟩
  exact zmod5_transferL2_no_selfAdjoint_sqrt ⟨A, hA.isSelfAdjoint, hsq⟩

/-- The in-tree `CFC.sqrt` root of the `ℤ/5` L² transfer operator is the junk value `0`. -/
theorem zmod5_sqrtTransferL2_eq_zero : sqrtTransferL2 (μ := μ5) 1 S5 continuous_S5 = 0 :=
  sqrtTransferL2_of_not_isPositive 1 S5 continuous_S5 zmod5_transferL2_not_isPositive

/-- "Every jointly continuous action on this slice that is symmetric, nonnegative and
strictly minimised on the diagonal gives a positive L² transfer operator" is false
(instance: `S5`). -/
theorem naive_L2_restatement_false :
    ¬ ∀ (S : Cfg5 → Cfg5 → ℝ) (hS : Continuous (Function.uncurry S)),
      (∀ U V, S U V = S V U) → (∀ U V, 0 ≤ S U V) → (∀ U V, U ≠ V → S U U < S U V) →
      (transferL2 μ5 1 S hS).IsPositive := by
  intro hall
  exact zmod5_transferL2_not_isPositive
    (hall S5 continuous_S5 S5_symm S5_nonneg (fun _ _ h => S5_diag_lt h))

/-- **Headline (L²).** The `ℤ/5` action is symmetric, nonnegative and strictly minimised
on the diagonal; its L² transfer operator is self-adjoint, not positive, has no
self-adjoint square root, and its `CFC.sqrt` is the junk value `0`. -/
theorem zmod5_transferL2_sign_not_criterion :
    (∀ U V, S5 U V = S5 V U) ∧
    (∀ U V, 0 ≤ S5 U V) ∧
    (∀ U V, U ≠ V → S5 U U < S5 U V) ∧
    IsSelfAdjoint T5L2 ∧
    ¬ T5L2.IsPositive ∧
    (¬ ∃ A : SliceState μ5 n5 →L[ℂ] SliceState μ5 n5, IsSelfAdjoint A ∧ A * A = T5L2) ∧
    sqrtTransferL2 (μ := μ5) 1 S5 continuous_S5 = 0 :=
  ⟨S5_symm, S5_nonneg, fun _ _ h => S5_diag_lt h, zmod5_transferL2_isSelfAdjoint,
    zmod5_transferL2_not_isPositive, zmod5_transferL2_no_selfAdjoint_sqrt,
    zmod5_sqrtTransferL2_eq_zero⟩

end

/-! ## Instantiation checks -/

#check (zmod5_transferL2_not_isPositive : ¬ (transferL2 μ5 1 S5 continuous_S5).IsPositive)
#check (zmod5_transferL2_no_selfAdjoint_sqrt)

/-- The test state is a nonzero `L²` vector (its form is nonzero). -/
example : toL2 testState ≠ 0 := by
  intro h
  have h1 := zmod5_transferL2_form
  rw [h, map_zero, inner_zero_right, Complex.zero_re] at h1
  norm_num at h1

/-- The operator is not the zero operator (the in-tree `transferL2_ne_zero`), so the junk
value of its square root is not explained by `T5L2 = 0`. -/
example : T5L2 ≠ 0 := transferL2_ne_zero 1 S5 continuous_S5

end PhysProof.S1063RQ4

/-! ## Kernel evidence (all 15 declarations of this file) -/

#print axioms PhysProof.S1063RQ4.n5
#print axioms PhysProof.S1063RQ4.continuous_S5
#print axioms PhysProof.S1063RQ4.T5L2
#print axioms PhysProof.S1063RQ4.memLp_slice
#print axioms PhysProof.S1063RQ4.toL2
#print axioms PhysProof.S1063RQ4.inner_toL2
#print axioms PhysProof.S1063RQ4.zmod5_transferL2_form
#print axioms PhysProof.S1063RQ4.zmod5_transferL2_form_const
#print axioms PhysProof.S1063RQ4.zmod5_transferL2_isSelfAdjoint
#print axioms PhysProof.S1063RQ4.zmod5_transferL2_not_isPositive
#print axioms PhysProof.S1063RQ4.zmod5_transferL2_no_selfAdjoint_sqrt
#print axioms PhysProof.S1063RQ4.zmod5_transferL2_no_positive_sqrt
#print axioms PhysProof.S1063RQ4.zmod5_sqrtTransferL2_eq_zero
#print axioms PhysProof.S1063RQ4.naive_L2_restatement_false
#print axioms PhysProof.S1063RQ4.zmod5_transferL2_sign_not_criterion

assert_pure_kernel PhysProof.S1063RQ4.n5
assert_pure_kernel PhysProof.S1063RQ4.continuous_S5
assert_pure_kernel PhysProof.S1063RQ4.T5L2
assert_pure_kernel PhysProof.S1063RQ4.memLp_slice
assert_pure_kernel PhysProof.S1063RQ4.toL2
assert_pure_kernel PhysProof.S1063RQ4.inner_toL2
assert_pure_kernel PhysProof.S1063RQ4.zmod5_transferL2_form
assert_pure_kernel PhysProof.S1063RQ4.zmod5_transferL2_form_const
assert_pure_kernel PhysProof.S1063RQ4.zmod5_transferL2_isSelfAdjoint
assert_pure_kernel PhysProof.S1063RQ4.zmod5_transferL2_not_isPositive
assert_pure_kernel PhysProof.S1063RQ4.zmod5_transferL2_no_selfAdjoint_sqrt
assert_pure_kernel PhysProof.S1063RQ4.zmod5_transferL2_no_positive_sqrt
assert_pure_kernel PhysProof.S1063RQ4.zmod5_sqrtTransferL2_eq_zero
assert_pure_kernel PhysProof.S1063RQ4.naive_L2_restatement_false
assert_pure_kernel PhysProof.S1063RQ4.zmod5_transferL2_sign_not_criterion
