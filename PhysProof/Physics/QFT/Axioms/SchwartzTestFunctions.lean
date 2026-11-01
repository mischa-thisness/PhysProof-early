/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import Mathlib.Analysis.Distribution.SchwartzSpace.Basic
import Mathlib.Analysis.Calculus.BumpFunction.Normed
import Mathlib.MeasureTheory.Group.Integral
import Mathlib.Analysis.InnerProductSpace.PiL2
import PhysProof.Util.AssertPureKernel

/-!
# A noncollapsing test-function domain for the OS statement repair

This is a domain prototype, not a replacement OS axiom system. At order n,
real Schwartz functions on Euclidean R^(4n) carry continuous translations.
Integration is a nonzero continuous translation-invariant real-linear
functional. A normalized smooth bump has integral 1 and is not a translation
coboundary *in this space*. Hence the all-functions antiderivative used in
OSTheoryCollapse cannot remain a Schwartz function for this witness.

Real scalars deliberately match the legacy interface. Complexification,
reflection positivity, clustering and a nondegenerate mass-gap definition
still need a joint specification before any consumer migration. None of the
legacy OSTheory axioms or regression statements are changed here.

Sections 8-11 (sessions 963-967) add, for one order `n` and one real bilinear form
`B`, a reflection-twisted pairing on positive-time test functions, its null quotient
`OSPreHilbert B hB`, symmetry lifts and a forward time-translation semigroup with
log-convexity. These are single-order algebraic results and do not settle the
reflection-positivity specification above (open decision
`s920-ostheory-test-function-restatement`; PROTOTYPES item 3 asks for the reflected
tensor-product form across orders): `B` is not tied to a Schwinger functional, is not
required to be continuous, and different orders are never paired. The only
reflection-positive forms built here are the factorized `reflectedProductForm L`. Their
quotients have dimension at most 1, and when translation invariant their time evolution
is the identity. `SchwartzPositiveControls.lean` proves these facts, gives a positive-time
witness at every `n`, and builds a rank-one time-kernel form on `Test 1` with
`T(t) = e^{-t} • id` (a toy control, not a mass-gap model).
-/
set_option autoImplicit false
noncomputable section
open MeasureTheory
open scoped SchwartzMap

namespace PhysProof.OSSchwartz

/-- Flat configuration space with four coordinates per point, including n = 0. -/
abbrev Configuration (n : ℕ) := EuclideanSpace ℝ (Fin (4 * n))

/-- Proposed real test-function type, with its Schwartz topology. -/
abbrev Test (n : ℕ) := SchwartzMap (Configuration n) ℝ

/-- Continuous real-linear Schwinger functional: continuity is part of the type. -/
abbrev Functional (n : ℕ) := Test n →L[ℝ] ℝ

/-- Translation uses the convention τ_a f(x) = f(x-a). -/
def translate {n : ℕ} (a : Configuration n) : Test n →L[ℝ] Test n :=
  SchwartzMap.compSubConstCLM ℝ a

@[simp] theorem translate_apply {n : ℕ} (a x : Configuration n) (f : Test n) :
    translate a f x = f (x - a) := rfl

/-- The action is continuous in the Schwartz topology for each displacement. -/
theorem translate_continuous {n : ℕ} (a : Configuration n) :
    Continuous (translate a : Test n → Test n) := (translate a).continuous

/-- The inverse translation is in the same function space. -/
theorem translate_inverse {n : ℕ} (a : Configuration n) (f : Test n) :
    translate (-a) (translate a f) = f := by
  ext x
  simp

/-- Continuous action of a linear coordinate equivalence, with explicit pullback convention.
An orthogonal Euclidean transformation supplies such an equivalence. -/
def pullback {n : ℕ} (e : Configuration n ≃L[ℝ] Configuration n) :
    Test n →L[ℝ] Test n := SchwartzMap.compCLMOfContinuousLinearEquiv ℝ e

/-- The zero-order convention is evaluation on the unique configuration.
This specifies normalization without assuming a constant Schwartz function in
positive dimension. It is not a full OS axiom structure. -/
def Normalized (S : (n : ℕ) → Functional n) : Prop :=
  ∀ f : Test 0, S 0 f = f 0

/-- Lebesgue integration, a continuous functional on the Schwartz space. -/
def integral (n : ℕ) : Functional n := SchwartzMap.integralCLM ℝ volume

@[simp] theorem integral_apply {n : ℕ} (f : Test n) :
    integral n f = ∫ x, f x := rfl

theorem integral_translate {n : ℕ} (a : Configuration n) (f : Test n) :
    integral n (translate a f) = integral n f := by
  exact integral_sub_right_eq_self (fun x => f x) a

/-- An actual compactly supported smooth witness, normalized by its positive integral. -/
def unitBump (n : ℕ) : Test n :=
  let b : ContDiffBump (0 : Configuration n) := default
  (b.hasCompactSupport_normed (μ := volume)).toSchwartzMap b.contDiff_normed

@[simp] theorem integral_unitBump (n : ℕ) : integral n (unitBump n) = 1 := by
  exact (default : ContDiffBump (0 : Configuration n)).integral_normed

theorem integral_ne_zero (n : ℕ) : integral n ≠ 0 := by
  intro h
  have hx : integral n (unitBump n) = 0 := by rw [h]; rfl
  rw [integral_unitBump] at hx
  exact one_ne_zero hx

/-- Every Schwartz coboundary has zero integral. -/
theorem integral_coboundary {n : ℕ} (a : Configuration n) (f : Test n) :
    integral n (f - translate a f) = 0 := by
  rw [map_sub, integral_translate, sub_self]

/-- The old universal coboundary premise fails on a concrete Schwartz witness,
for every displacement, including the unit translation used by the collapse proof. -/
theorem unitBump_not_coboundary {n : ℕ} (a : Configuration n) :
    ¬ ∃ f : Test n, f - translate a f = unitBump n := by
  rintro ⟨f, hf⟩
  have h := integral_coboundary a f
  rw [hf, integral_unitBump] at h
  norm_num at h

/-- Pointwise version: any all-functions antiderivative for this witness fails
membership in Schwartz space. This is an obstruction, not a missing tactic. -/
theorem antiderivative_not_schwartz {n : ℕ} (a : Configuration n)
    (F : Configuration n → ℝ) (hF : ∀ x, F x - F (x - a) = unitBump n x) :
    ¬ ∃ f : Test n, (f : Configuration n → ℝ) = F := by
  rintro ⟨f, hf⟩
  apply unitBump_not_coboundary a
  refine ⟨f, ?_⟩
  ext x
  simpa only [SchwartzMap.sub_apply, translate_apply, hf] using hF x

/-! ### Block spacetime translations, time reflection, and point permutations -/

/-- Four-dimensional Euclidean spacetime `ℝ⁴`. -/
abbrev Spacetime := EuclideanSpace ℝ (Fin 4)

/-- Replicate a single spacetime displacement `a ∈ ℝ⁴` across all `n` 4-coordinate blocks
of `Configuration n = ℝ^{4n}`. -/
def blockDisp (n : ℕ) (a : Spacetime) : Configuration n :=
  (WithLp.equiv 2 (Fin (4 * n) → ℝ)).symm
    (fun i => WithLp.equiv 2 (Fin 4 → ℝ) a ⟨(i : ℕ) % 4, by omega⟩)

@[simp] theorem blockDisp_coord (n : ℕ) (a : Spacetime) (i : Fin (4 * n)) :
    WithLp.equiv 2 (Fin (4 * n) → ℝ) (blockDisp n a) i =
      WithLp.equiv 2 (Fin 4 → ℝ) a ⟨(i : ℕ) % 4, by omega⟩ := by
  unfold blockDisp
  rw [Equiv.apply_symm_apply]

@[simp] theorem blockDisp_zero (n : ℕ) : blockDisp n 0 = 0 := by
  apply (WithLp.equiv 2 (Fin (4 * n) → ℝ)).injective
  funext i
  rw [blockDisp_coord]
  rfl

@[simp] theorem blockDisp_neg (n : ℕ) (a : Spacetime) :
    blockDisp n (-a) = -blockDisp n a := by
  apply (WithLp.equiv 2 (Fin (4 * n) → ℝ)).injective
  funext i
  rw [blockDisp_coord]
  rfl

theorem blockDisp_add (n : ℕ) (a b : Spacetime) :
    blockDisp n (a + b) = blockDisp n a + blockDisp n b := by
  apply (WithLp.equiv 2 (Fin (4 * n) → ℝ)).injective
  funext i
  rw [blockDisp_coord]
  rfl

/-- Simultaneous translation of all `n` spacetime arguments by `a ∈ ℝ⁴` on `Test n`. -/
def blockTranslate {n : ℕ} (a : Spacetime) : Test n →L[ℝ] Test n :=
  translate (blockDisp n a)

@[simp] theorem blockTranslate_apply {n : ℕ} (a : Spacetime) (f : Test n)
    (x : Configuration n) :
    blockTranslate a f x = f (x - blockDisp n a) := rfl

@[simp] theorem blockTranslate_zero {n : ℕ} (f : Test n) :
    blockTranslate 0 f = f := by
  ext x
  simp [blockTranslate]

theorem blockTranslate_inverse {n : ℕ} (a : Spacetime) (f : Test n) :
    blockTranslate (-a) (blockTranslate a f) = f := by
  unfold blockTranslate
  rw [blockDisp_neg]
  exact translate_inverse (blockDisp n a) f

theorem integral_blockTranslate {n : ℕ} (a : Spacetime) (f : Test n) :
    integral n (blockTranslate a f) = integral n f :=
  integral_translate (blockDisp n a) f

/-- `unitBump n` is not a coboundary under any simultaneous block spacetime shift `a ∈ ℝ⁴`
(including the unit Euclidean-time translation that collapses all-functions `OSTheory`). -/
theorem unitBump_not_blockCoboundary {n : ℕ} (a : Spacetime) :
    ¬ ∃ f : Test n, f - blockTranslate a f = unitBump n :=
  unitBump_not_coboundary (blockDisp n a)

/-- Simultaneous Euclidean time reflection on `Configuration n = ℝ^{4n}`: negates coordinate
`4k` (time) in each 4-block and preserves spatial coordinates `4k + 1, 4k + 2, 4k + 3`. -/
def timeReflectConfig (n : ℕ) (x : Configuration n) : Configuration n :=
  (WithLp.equiv 2 (Fin (4 * n) → ℝ)).symm
    (fun i =>
      if (i : ℕ) % 4 = 0 then -(WithLp.equiv 2 (Fin (4 * n) → ℝ) x i)
      else WithLp.equiv 2 (Fin (4 * n) → ℝ) x i)

@[simp] theorem timeReflectConfig_coord (n : ℕ) (x : Configuration n) (i : Fin (4 * n)) :
    WithLp.equiv 2 (Fin (4 * n) → ℝ) (timeReflectConfig n x) i =
      if (i : ℕ) % 4 = 0 then -(WithLp.equiv 2 (Fin (4 * n) → ℝ) x i)
      else WithLp.equiv 2 (Fin (4 * n) → ℝ) x i := by
  unfold timeReflectConfig
  rw [Equiv.apply_symm_apply]

@[simp] theorem timeReflectConfig_involutive (n : ℕ) (x : Configuration n) :
    timeReflectConfig n (timeReflectConfig n x) = x := by
  apply (WithLp.equiv 2 (Fin (4 * n) → ℝ)).injective
  funext i
  rw [timeReflectConfig_coord, timeReflectConfig_coord]
  split_ifs <;> ring

/-- Block time reflection packaged as a linear equivalence on `Configuration n`. -/
def timeReflectLinearEquiv (n : ℕ) : Configuration n ≃ₗ[ℝ] Configuration n where
  toFun := timeReflectConfig n
  invFun := timeReflectConfig n
  left_inv := timeReflectConfig_involutive n
  right_inv := timeReflectConfig_involutive n
  map_add' x y := by
    apply (WithLp.equiv 2 (Fin (4 * n) → ℝ)).injective
    funext i
    rw [timeReflectConfig_coord]
    change (if (i : ℕ) % 4 = 0 then
        -(WithLp.equiv 2 (Fin (4 * n) → ℝ) x i + WithLp.equiv 2 (Fin (4 * n) → ℝ) y i)
      else WithLp.equiv 2 (Fin (4 * n) → ℝ) x i + WithLp.equiv 2 (Fin (4 * n) → ℝ) y i) =
      WithLp.equiv 2 (Fin (4 * n) → ℝ) (timeReflectConfig n x) i +
        WithLp.equiv 2 (Fin (4 * n) → ℝ) (timeReflectConfig n y) i
    rw [timeReflectConfig_coord, timeReflectConfig_coord]
    split_ifs <;> ring
  map_smul' c x := by
    apply (WithLp.equiv 2 (Fin (4 * n) → ℝ)).injective
    funext i
    rw [timeReflectConfig_coord]
    change (if (i : ℕ) % 4 = 0 then -(c * WithLp.equiv 2 (Fin (4 * n) → ℝ) x i)
      else c * WithLp.equiv 2 (Fin (4 * n) → ℝ) x i) =
      c * WithLp.equiv 2 (Fin (4 * n) → ℝ) (timeReflectConfig n x) i
    rw [timeReflectConfig_coord]
    split_ifs <;> ring

/-- Continuous linear equivalence on `Configuration n` induced by block time reflection. -/
def timeReflectCLE (n : ℕ) : Configuration n ≃L[ℝ] Configuration n :=
  (timeReflectLinearEquiv n).toContinuousLinearEquiv

/-- Simultaneous Euclidean time reflection as a continuous linear map on Schwartz test
functions `Test n`. -/
def timeReflect {n : ℕ} : Test n →L[ℝ] Test n :=
  pullback (timeReflectCLE n)

@[simp] theorem timeReflect_apply {n : ℕ} (f : Test n) (x : Configuration n) :
    timeReflect f x = f (timeReflectConfig n x) := rfl

@[simp] theorem timeReflect_involutive {n : ℕ} (f : Test n) :
    timeReflect (timeReflect f) = f := by
  ext x
  simp [timeReflect_apply, timeReflectConfig_involutive]

/-- Action of a permutation `σ ∈ S_n` on the `n` 4-coordinate blocks of `Configuration n`:
the `k`-th block of the output comes from the `σ⁻¹(k)`-th block of `x`, matching
`OsterwalderSchrader.permuteTestFn`. -/
def blockPermConfig (n : ℕ) (σ : Equiv.Perm (Fin n)) (x : Configuration n) :
    Configuration n :=
  (WithLp.equiv 2 (Fin (4 * n) → ℝ)).symm
    (fun i =>
      let blockIdx := (i : ℕ) / 4
      let compIdx := (i : ℕ) % 4
      let srcBlock := σ.symm ⟨blockIdx, by omega⟩
      WithLp.equiv 2 (Fin (4 * n) → ℝ) x ⟨4 * (srcBlock : ℕ) + compIdx, by omega⟩)

@[simp] theorem blockPermConfig_coord (n : ℕ) (σ : Equiv.Perm (Fin n))
    (x : Configuration n) (i : Fin (4 * n)) :
    WithLp.equiv 2 (Fin (4 * n) → ℝ) (blockPermConfig n σ x) i =
      WithLp.equiv 2 (Fin (4 * n) → ℝ) x
        ⟨4 * (σ.symm ⟨(i : ℕ) / 4, by omega⟩ : ℕ) + (i : ℕ) % 4, by omega⟩ := by
  unfold blockPermConfig
  rw [Equiv.apply_symm_apply]

@[simp] theorem blockPermConfig_one (n : ℕ) (x : Configuration n) :
    blockPermConfig n 1 x = x := by
  apply (WithLp.equiv 2 (Fin (4 * n) → ℝ)).injective
  funext i
  rw [blockPermConfig_coord]
  apply congrArg (WithLp.equiv 2 (Fin (4 * n) → ℝ) x)
  ext
  change 4 * ((i : ℕ) / 4) + (i : ℕ) % 4 = (i : ℕ)
  simp [Nat.div_add_mod]

theorem blockPermConfig_symm_apply (n : ℕ) (σ : Equiv.Perm (Fin n))
    (x : Configuration n) :
    blockPermConfig n σ.symm (blockPermConfig n σ x) = x := by
  apply (WithLp.equiv 2 (Fin (4 * n) → ℝ)).injective
  funext i
  rw [blockPermConfig_coord, blockPermConfig_coord]
  apply congrArg (WithLp.equiv 2 (Fin (4 * n) → ℝ) x)
  have hdiv : (4 * ((Equiv.symm σ.symm) ⟨(i : ℕ) / 4, by omega⟩ : ℕ) + (i : ℕ) % 4) / 4 =
      ((Equiv.symm σ.symm) ⟨(i : ℕ) / 4, by omega⟩ : ℕ) := by omega
  have hmod : (4 * ((Equiv.symm σ.symm) ⟨(i : ℕ) / 4, by omega⟩ : ℕ) + (i : ℕ) % 4) % 4 =
      (i : ℕ) % 4 := by omega
  have hblk : (⟨(4 * ((Equiv.symm σ.symm) ⟨(i : ℕ) / 4, by omega⟩ : ℕ) + (i : ℕ) % 4) / 4,
      by omega⟩ : Fin n) = σ ⟨(i : ℕ) / 4, by omega⟩ := by
    ext
    exact hdiv
  ext
  simp only [hblk, Equiv.symm_apply_apply, hmod, Nat.div_add_mod]

theorem blockPermConfig_apply_symm (n : ℕ) (σ : Equiv.Perm (Fin n))
    (x : Configuration n) :
    blockPermConfig n σ (blockPermConfig n σ.symm x) = x :=
  blockPermConfig_symm_apply n σ.symm x

/-- Block point permutation packaged as a linear equivalence on `Configuration n`. -/
def blockPermLinearEquiv (n : ℕ) (σ : Equiv.Perm (Fin n)) :
    Configuration n ≃ₗ[ℝ] Configuration n where
  toFun := blockPermConfig n σ
  invFun := blockPermConfig n σ.symm
  left_inv := blockPermConfig_symm_apply n σ
  right_inv := blockPermConfig_apply_symm n σ
  map_add' x y := by
    apply (WithLp.equiv 2 (Fin (4 * n) → ℝ)).injective
    funext i
    rw [blockPermConfig_coord]
    change WithLp.equiv 2 (Fin (4 * n) → ℝ) x _ + WithLp.equiv 2 (Fin (4 * n) → ℝ) y _ =
      WithLp.equiv 2 (Fin (4 * n) → ℝ) (blockPermConfig n σ x) i +
        WithLp.equiv 2 (Fin (4 * n) → ℝ) (blockPermConfig n σ y) i
    rw [blockPermConfig_coord, blockPermConfig_coord]
  map_smul' c x := by
    apply (WithLp.equiv 2 (Fin (4 * n) → ℝ)).injective
    funext i
    rw [blockPermConfig_coord]
    change c * WithLp.equiv 2 (Fin (4 * n) → ℝ) x _ =
      c * WithLp.equiv 2 (Fin (4 * n) → ℝ) (blockPermConfig n σ x) i
    rw [blockPermConfig_coord]

/-- Continuous linear equivalence on `Configuration n` induced by block point permutation. -/
def blockPermCLE (n : ℕ) (σ : Equiv.Perm (Fin n)) :
    Configuration n ≃L[ℝ] Configuration n :=
  (blockPermLinearEquiv n σ).toContinuousLinearEquiv

/-- Unsigned permutation of the `n` spacetime arguments as a continuous linear map on Schwartz
test functions `Test n` (a right action: `permute_mul` in `SchwartzPositiveControls.lean`). -/
def permute {n : ℕ} (σ : Equiv.Perm (Fin n)) : Test n →L[ℝ] Test n :=
  pullback (blockPermCLE n σ)

@[simp] theorem permute_apply {n : ℕ} (σ : Equiv.Perm (Fin n)) (f : Test n)
    (x : Configuration n) :
    permute σ f x = f (blockPermConfig n σ x) := rfl

@[simp] theorem permute_one {n : ℕ} (f : Test n) :
    permute (1 : Equiv.Perm (Fin n)) f = f := by
  ext x
  simp [permute_apply, blockPermConfig_one]

@[simp] theorem permute_symm_apply {n : ℕ} (σ : Equiv.Perm (Fin n)) (f : Test n) :
    permute σ.symm (permute σ f) = f := by
  ext x
  simp [permute_apply, blockPermConfig_apply_symm]

/-! ### Positive-time Schwartz subspace and OS semigroup / permutation invariance -/

/-- A Schwartz test function `f : Test n` is supported in the positive-time half-space if it
vanishes whenever any of its `n` spacetime arguments has nonpositive Euclidean time coordinate
(index `4k`). -/
def SupportedInPositiveTime {n : ℕ} (f : Test n) : Prop :=
  ∀ x : Configuration n,
    (∃ k : Fin n, WithLp.equiv 2 (Fin (4 * n) → ℝ) x ⟨4 * (k : ℕ), by omega⟩ ≤ 0) →
    f x = 0

/-- The positive-time Schwartz test functions form an `ℝ`-submodule of `Test n`. -/
def positiveTimeSubmodule (n : ℕ) : Submodule ℝ (Test n) where
  carrier := {f | SupportedInPositiveTime f}
  zero_mem' := by
    intro x _
    rfl
  add_mem' hf hg := by
    intro x hx
    simp [hf x hx, hg x hx]
  smul_mem' c f hf := by
    intro x hx
    simp [hf x hx]

@[simp] theorem mem_positiveTimeSubmodule {n : ℕ} (f : Test n) :
    f ∈ positiveTimeSubmodule n ↔ SupportedInPositiveTime f := Iff.rfl

/-- Argument permutation `permute σ` preserves the positive-time Schwartz subspace. -/
theorem SupportedInPositiveTime.permute {n : ℕ} (σ : Equiv.Perm (Fin n)) {f : Test n}
    (hf : SupportedInPositiveTime f) :
    SupportedInPositiveTime (permute σ f) := by
  intro x ⟨k, hk⟩
  rw [permute_apply]
  apply hf
  refine ⟨σ k, ?_⟩
  rw [blockPermConfig_coord]
  have hmod : (4 * (σ k : ℕ)) % 4 = 0 := by omega
  have hidx : (⟨4 * (σ.symm ⟨(4 * (σ k : ℕ)) / 4, by omega⟩ : ℕ) + (4 * (σ k : ℕ)) % 4,
      by omega⟩ : Fin (4 * n)) = ⟨4 * (k : ℕ), by omega⟩ := by
    ext
    simp [hmod]
  rw [hidx]
  exact hk

/-- Forward Euclidean-time block translation (`a₀ ≥ 0`) preserves the positive-time Schwartz
subspace (the domain invariance a forward time-translation semigroup needs; no contraction
property is proved in this file). -/
theorem SupportedInPositiveTime.blockTranslate_of_time_nonneg {n : ℕ} {a : Spacetime}
    (ha : 0 ≤ WithLp.equiv 2 (Fin 4 → ℝ) a 0) {f : Test n}
    (hf : SupportedInPositiveTime f) :
    SupportedInPositiveTime (blockTranslate a f) := by
  intro x ⟨k, hk⟩
  rw [blockTranslate_apply]
  apply hf
  refine ⟨k, ?_⟩
  let i : Fin (4 * n) := ⟨4 * (k : ℕ), by omega⟩
  have hsub : WithLp.equiv 2 (Fin (4 * n) → ℝ) (x - blockDisp n a) i =
      WithLp.equiv 2 (Fin (4 * n) → ℝ) x i -
        WithLp.equiv 2 (Fin (4 * n) → ℝ) (blockDisp n a) i := rfl
  rw [hsub, blockDisp_coord]
  have hmod : (⟨(i : ℕ) % 4, by omega⟩ : Fin 4) = 0 := by
    ext
    change (4 * (k : ℕ)) % 4 = 0
    omega
  rw [hmod]
  linarith

/-! ### Euclidean symmetry intertwining and negative-time reflection duality -/

/-- Euclidean time reflection on a single spacetime vector `a ∈ ℝ⁴`: negates coordinate `0`
(time) and preserves spatial coordinates `1, 2, 3`. -/
def timeReflectSpacetime (a : Spacetime) : Spacetime :=
  (WithLp.equiv 2 (Fin 4 → ℝ)).symm
    (fun j =>
      if (j : ℕ) = 0 then -(WithLp.equiv 2 (Fin 4 → ℝ) a j)
      else WithLp.equiv 2 (Fin 4 → ℝ) a j)

@[simp] theorem timeReflectSpacetime_coord (a : Spacetime) (j : Fin 4) :
    WithLp.equiv 2 (Fin 4 → ℝ) (timeReflectSpacetime a) j =
      if (j : ℕ) = 0 then -(WithLp.equiv 2 (Fin 4 → ℝ) a j)
      else WithLp.equiv 2 (Fin 4 → ℝ) a j := by
  unfold timeReflectSpacetime
  rw [Equiv.apply_symm_apply]

@[simp] theorem timeReflectSpacetime_involutive (a : Spacetime) :
    timeReflectSpacetime (timeReflectSpacetime a) = a := by
  apply (WithLp.equiv 2 (Fin 4 → ℝ)).injective
  funext j
  rw [timeReflectSpacetime_coord, timeReflectSpacetime_coord]
  split_ifs <;> ring

@[simp] theorem timeReflectSpacetime_zero :
    timeReflectSpacetime 0 = 0 := by
  apply (WithLp.equiv 2 (Fin 4 → ℝ)).injective
  funext j
  rw [timeReflectSpacetime_coord]
  change (if (j : ℕ) = 0 then -(0 : ℝ) else 0) = 0
  split_ifs <;> ring

@[simp] theorem timeReflectSpacetime_neg (a : Spacetime) :
    timeReflectSpacetime (-a) = -timeReflectSpacetime a := by
  apply (WithLp.equiv 2 (Fin 4 → ℝ)).injective
  funext j
  rw [timeReflectSpacetime_coord]
  change (if (j : ℕ) = 0 then -(-(WithLp.equiv 2 (Fin 4 → ℝ) a j))
    else -(WithLp.equiv 2 (Fin 4 → ℝ) a j)) =
    -(WithLp.equiv 2 (Fin 4 → ℝ) (timeReflectSpacetime a) j)
  rw [timeReflectSpacetime_coord]
  split_ifs <;> ring

theorem timeReflectConfig_sub (n : ℕ) (x y : Configuration n) :
    timeReflectConfig n (x - y) = timeReflectConfig n x - timeReflectConfig n y :=
  (timeReflectLinearEquiv n).map_sub x y

theorem timeReflectConfig_blockDisp (n : ℕ) (a : Spacetime) :
    timeReflectConfig n (blockDisp n a) = blockDisp n (timeReflectSpacetime a) := by
  apply (WithLp.equiv 2 (Fin (4 * n) → ℝ)).injective
  funext i
  rw [timeReflectConfig_coord, blockDisp_coord, blockDisp_coord, timeReflectSpacetime_coord]

/-- **Time-reflection / translation intertwining on `Test n`.** Reflecting time after
translating by `a ∈ ℝ⁴` equals translating by `timeReflectSpacetime a` after reflecting time. -/
theorem timeReflect_blockTranslate {n : ℕ} (a : Spacetime) (f : Test n) :
    timeReflect (blockTranslate a f) = blockTranslate (timeReflectSpacetime a) (timeReflect f) := by
  ext x
  simp only [timeReflect_apply, blockTranslate_apply, timeReflectConfig_sub,
    timeReflectConfig_blockDisp, timeReflectSpacetime_involutive]

theorem timeReflectConfig_blockPermConfig (n : ℕ) (σ : Equiv.Perm (Fin n))
    (x : Configuration n) :
    timeReflectConfig n (blockPermConfig n σ x) =
      blockPermConfig n σ (timeReflectConfig n x) := by
  apply (WithLp.equiv 2 (Fin (4 * n) → ℝ)).injective
  funext i
  rw [timeReflectConfig_coord, blockPermConfig_coord, blockPermConfig_coord,
    timeReflectConfig_coord]
  have hmod : (4 * (σ.symm ⟨(i : ℕ) / 4, by omega⟩ : ℕ) + (i : ℕ) % 4) % 4 = (i : ℕ) % 4 := by
    omega
  simp only [hmod]

/-- **Time-reflection / point-permutation commutation on `Test n`.** Simultaneous time reflection
commutes with argument permutation `permute σ`. -/
theorem timeReflect_permute {n : ℕ} (σ : Equiv.Perm (Fin n)) (f : Test n) :
    timeReflect (permute σ f) = permute σ (timeReflect f) := by
  ext x
  simp only [timeReflect_apply, permute_apply, timeReflectConfig_blockPermConfig]

theorem blockPermConfig_sub (n : ℕ) (σ : Equiv.Perm (Fin n)) (x y : Configuration n) :
    blockPermConfig n σ (x - y) = blockPermConfig n σ x - blockPermConfig n σ y :=
  (blockPermLinearEquiv n σ).map_sub x y

theorem blockPermConfig_blockDisp (n : ℕ) (σ : Equiv.Perm (Fin n)) (a : Spacetime) :
    blockPermConfig n σ (blockDisp n a) = blockDisp n a := by
  apply (WithLp.equiv 2 (Fin (4 * n) → ℝ)).injective
  funext i
  rw [blockPermConfig_coord, blockDisp_coord, blockDisp_coord]
  have hmod : (⟨(4 * (σ.symm ⟨(i : ℕ) / 4, by omega⟩ : ℕ) + (i : ℕ) % 4) % 4,
      by omega⟩ : Fin 4) = ⟨(i : ℕ) % 4, by omega⟩ := by
    ext
    change (4 * (σ.symm ⟨(i : ℕ) / 4, by omega⟩ : ℕ) + (i : ℕ) % 4) % 4 = (i : ℕ) % 4
    omega
  rw [hmod]

/-- **Point-permutation / block-translation commutation on `Test n`.** Argument
permutation commutes with simultaneous spacetime translation. -/
theorem permute_blockTranslate {n : ℕ} (σ : Equiv.Perm (Fin n)) (a : Spacetime) (f : Test n) :
    permute σ (blockTranslate a f) = blockTranslate a (permute σ f) := by
  ext x
  simp only [permute_apply, blockTranslate_apply, blockPermConfig_sub, blockPermConfig_blockDisp]

/-- A Schwartz test function `f : Test n` is supported in the negative-time half-space if it
vanishes whenever any of its `n` spacetime arguments has nonnegative Euclidean time coordinate
(index `4k`). -/
def SupportedInNegativeTime {n : ℕ} (f : Test n) : Prop :=
  ∀ x : Configuration n,
    (∃ k : Fin n, 0 ≤ WithLp.equiv 2 (Fin (4 * n) → ℝ) x ⟨4 * (k : ℕ), by omega⟩) →
    f x = 0

/-- The negative-time Schwartz test functions form an `ℝ`-submodule of `Test n`. -/
def negativeTimeSubmodule (n : ℕ) : Submodule ℝ (Test n) where
  carrier := {f | SupportedInNegativeTime f}
  zero_mem' := by
    intro x _
    rfl
  add_mem' hf hg := by
    intro x hx
    simp [hf x hx, hg x hx]
  smul_mem' c f hf := by
    intro x hx
    simp [hf x hx]

@[simp] theorem mem_negativeTimeSubmodule {n : ℕ} (f : Test n) :
    f ∈ negativeTimeSubmodule n ↔ SupportedInNegativeTime f := Iff.rfl

/-- Time reflection maps positive-time Schwartz test functions into negative-time Schwartz
test functions (the geometric half-space flip underlying OS reflection positivity). -/
theorem SupportedInPositiveTime.timeReflect {n : ℕ} {f : Test n}
    (hf : SupportedInPositiveTime f) :
    SupportedInNegativeTime (timeReflect f) := by
  intro x ⟨k, hk⟩
  rw [timeReflect_apply]
  apply hf
  refine ⟨k, ?_⟩
  rw [timeReflectConfig_coord]
  have hmod : (4 * (k : ℕ)) % 4 = 0 := by omega
  simp only [hmod, ↓reduceIte]
  linarith

/-- Time reflection maps negative-time Schwartz test functions into positive-time Schwartz
test functions. -/
theorem SupportedInNegativeTime.timeReflect {n : ℕ} {f : Test n}
    (hf : SupportedInNegativeTime f) :
    SupportedInPositiveTime (timeReflect f) := by
  intro x ⟨k, hk⟩
  rw [timeReflect_apply]
  apply hf
  refine ⟨k, ?_⟩
  rw [timeReflectConfig_coord]
  have hmod : (4 * (k : ℕ)) % 4 = 0 := by omega
  simp only [hmod, ↓reduceIte]
  linarith

@[simp] theorem supportedInNegativeTime_timeReflect_iff {n : ℕ} (f : Test n) :
    SupportedInNegativeTime (timeReflect f) ↔ SupportedInPositiveTime f :=
  ⟨fun h => by simpa using h.timeReflect, fun h => h.timeReflect⟩

/-- Backward Euclidean-time block translation (`a₀ ≤ 0`) preserves the negative-time Schwartz
subspace. -/
theorem SupportedInNegativeTime.blockTranslate_of_time_nonpos {n : ℕ} {a : Spacetime}
    (ha : WithLp.equiv 2 (Fin 4 → ℝ) a 0 ≤ 0) {f : Test n}
    (hf : SupportedInNegativeTime f) :
    SupportedInNegativeTime (blockTranslate a f) := by
  intro x ⟨k, hk⟩
  rw [blockTranslate_apply]
  apply hf
  refine ⟨k, ?_⟩
  let i : Fin (4 * n) := ⟨4 * (k : ℕ), by omega⟩
  have hsub : WithLp.equiv 2 (Fin (4 * n) → ℝ) (x - blockDisp n a) i =
      WithLp.equiv 2 (Fin (4 * n) → ℝ) x i -
        WithLp.equiv 2 (Fin (4 * n) → ℝ) (blockDisp n a) i := rfl
  rw [hsub, blockDisp_coord]
  have hmod : (⟨(i : ℕ) % 4, by omega⟩ : Fin 4) = 0 := by
    ext
    change (4 * (k : ℕ)) % 4 = 0
    omega
  rw [hmod]
  linarith

/-! ### Spatial parity reflection, PT spacetime inversion, and half-space invariance -/

/-- Spatial parity reflection on a single spacetime vector `a ∈ ℝ⁴`: preserves Euclidean time
coordinate `0` and negates spatial coordinates `1, 2, 3`. -/
def spaceReflectSpacetime (a : Spacetime) : Spacetime :=
  (WithLp.equiv 2 (Fin 4 → ℝ)).symm
    (fun j =>
      if (j : ℕ) = 0 then WithLp.equiv 2 (Fin 4 → ℝ) a j
      else -(WithLp.equiv 2 (Fin 4 → ℝ) a j))

@[simp] theorem spaceReflectSpacetime_coord (a : Spacetime) (j : Fin 4) :
    WithLp.equiv 2 (Fin 4 → ℝ) (spaceReflectSpacetime a) j =
      if (j : ℕ) = 0 then WithLp.equiv 2 (Fin 4 → ℝ) a j
      else -(WithLp.equiv 2 (Fin 4 → ℝ) a j) := by
  unfold spaceReflectSpacetime
  rw [Equiv.apply_symm_apply]

@[simp] theorem spaceReflectSpacetime_involutive (a : Spacetime) :
    spaceReflectSpacetime (spaceReflectSpacetime a) = a := by
  apply (WithLp.equiv 2 (Fin 4 → ℝ)).injective
  funext j
  rw [spaceReflectSpacetime_coord, spaceReflectSpacetime_coord]
  split_ifs <;> ring

@[simp] theorem spaceReflectSpacetime_zero :
    spaceReflectSpacetime 0 = 0 := by
  apply (WithLp.equiv 2 (Fin 4 → ℝ)).injective
  funext j
  rw [spaceReflectSpacetime_coord]
  change (if (j : ℕ) = 0 then (0 : ℝ) else -(0 : ℝ)) = 0
  split_ifs <;> ring

@[simp] theorem spaceReflectSpacetime_neg (a : Spacetime) :
    spaceReflectSpacetime (-a) = -spaceReflectSpacetime a := by
  apply (WithLp.equiv 2 (Fin 4 → ℝ)).injective
  funext j
  rw [spaceReflectSpacetime_coord]
  change (if (j : ℕ) = 0 then -(WithLp.equiv 2 (Fin 4 → ℝ) a j)
    else -(-(WithLp.equiv 2 (Fin 4 → ℝ) a j))) =
    -(WithLp.equiv 2 (Fin 4 → ℝ) (spaceReflectSpacetime a) j)
  rw [spaceReflectSpacetime_coord]
  split_ifs <;> ring

/-- Composing Euclidean time reflection and spatial parity gives full spacetime PT
inversion `-a`. -/
@[simp] theorem timeReflectSpacetime_spaceReflectSpacetime (a : Spacetime) :
    timeReflectSpacetime (spaceReflectSpacetime a) = -a := by
  apply (WithLp.equiv 2 (Fin 4 → ℝ)).injective
  funext j
  rw [timeReflectSpacetime_coord, spaceReflectSpacetime_coord]
  change (if (j : ℕ) = 0 then -(if (j : ℕ) = 0 then WithLp.equiv 2 (Fin 4 → ℝ) a j
      else -(WithLp.equiv 2 (Fin 4 → ℝ) a j))
    else if (j : ℕ) = 0 then WithLp.equiv 2 (Fin 4 → ℝ) a j
      else -(WithLp.equiv 2 (Fin 4 → ℝ) a j)) = -(WithLp.equiv 2 (Fin 4 → ℝ) a j)
  split_ifs <;> ring

@[simp] theorem spaceReflectSpacetime_timeReflectSpacetime (a : Spacetime) :
    spaceReflectSpacetime (timeReflectSpacetime a) = -a := by
  apply (WithLp.equiv 2 (Fin 4 → ℝ)).injective
  funext j
  rw [spaceReflectSpacetime_coord, timeReflectSpacetime_coord]
  change (if (j : ℕ) = 0 then if (j : ℕ) = 0 then -(WithLp.equiv 2 (Fin 4 → ℝ) a j)
      else WithLp.equiv 2 (Fin 4 → ℝ) a j
    else -(if (j : ℕ) = 0 then -(WithLp.equiv 2 (Fin 4 → ℝ) a j)
      else WithLp.equiv 2 (Fin 4 → ℝ) a j)) = -(WithLp.equiv 2 (Fin 4 → ℝ) a j)
  split_ifs <;> ring

/-- Simultaneous spatial parity reflection on `Configuration n`: preserves the Euclidean time
coordinate (`i % 4 = 0`) of each 4-block and negates the three spatial coordinates (`i % 4 ≠ 0`). -/
def spaceReflectConfig (n : ℕ) (x : Configuration n) : Configuration n :=
  (WithLp.equiv 2 (Fin (4 * n) → ℝ)).symm
    (fun i =>
      if (i : ℕ) % 4 = 0 then WithLp.equiv 2 (Fin (4 * n) → ℝ) x i
      else -(WithLp.equiv 2 (Fin (4 * n) → ℝ) x i))

@[simp] theorem spaceReflectConfig_coord (n : ℕ) (x : Configuration n) (i : Fin (4 * n)) :
    WithLp.equiv 2 (Fin (4 * n) → ℝ) (spaceReflectConfig n x) i =
      if (i : ℕ) % 4 = 0 then WithLp.equiv 2 (Fin (4 * n) → ℝ) x i
      else -(WithLp.equiv 2 (Fin (4 * n) → ℝ) x i) := by
  unfold spaceReflectConfig
  rw [Equiv.apply_symm_apply]

@[simp] theorem spaceReflectConfig_involutive (n : ℕ) (x : Configuration n) :
    spaceReflectConfig n (spaceReflectConfig n x) = x := by
  apply (WithLp.equiv 2 (Fin (4 * n) → ℝ)).injective
  funext i
  rw [spaceReflectConfig_coord, spaceReflectConfig_coord]
  split_ifs <;> ring

/-- Block spatial parity reflection packaged as a linear equivalence on `Configuration n`. -/
def spaceReflectLinearEquiv (n : ℕ) : Configuration n ≃ₗ[ℝ] Configuration n where
  toFun := spaceReflectConfig n
  invFun := spaceReflectConfig n
  left_inv := spaceReflectConfig_involutive n
  right_inv := spaceReflectConfig_involutive n
  map_add' x y := by
    apply (WithLp.equiv 2 (Fin (4 * n) → ℝ)).injective
    funext i
    rw [spaceReflectConfig_coord]
    change (if (i : ℕ) % 4 = 0 then
        WithLp.equiv 2 (Fin (4 * n) → ℝ) x i + WithLp.equiv 2 (Fin (4 * n) → ℝ) y i
      else -(WithLp.equiv 2 (Fin (4 * n) → ℝ) x i + WithLp.equiv 2 (Fin (4 * n) → ℝ) y i)) =
      WithLp.equiv 2 (Fin (4 * n) → ℝ) (spaceReflectConfig n x) i +
        WithLp.equiv 2 (Fin (4 * n) → ℝ) (spaceReflectConfig n y) i
    rw [spaceReflectConfig_coord, spaceReflectConfig_coord]
    split_ifs <;> ring
  map_smul' c x := by
    apply (WithLp.equiv 2 (Fin (4 * n) → ℝ)).injective
    funext i
    rw [spaceReflectConfig_coord]
    change (if (i : ℕ) % 4 = 0 then c * WithLp.equiv 2 (Fin (4 * n) → ℝ) x i
      else -(c * WithLp.equiv 2 (Fin (4 * n) → ℝ) x i)) =
      c * WithLp.equiv 2 (Fin (4 * n) → ℝ) (spaceReflectConfig n x) i
    rw [spaceReflectConfig_coord]
    split_ifs <;> ring

/-- Continuous linear equivalence on `Configuration n` induced by block spatial parity
reflection. -/
def spaceReflectCLE (n : ℕ) : Configuration n ≃L[ℝ] Configuration n :=
  (spaceReflectLinearEquiv n).toContinuousLinearEquiv

/-- Simultaneous spatial parity reflection as a continuous linear map on Schwartz test
functions `Test n`. -/
def spaceReflect {n : ℕ} : Test n →L[ℝ] Test n :=
  pullback (spaceReflectCLE n)

@[simp] theorem spaceReflect_apply {n : ℕ} (f : Test n) (x : Configuration n) :
    spaceReflect f x = f (spaceReflectConfig n x) := rfl

@[simp] theorem spaceReflect_involutive {n : ℕ} (f : Test n) :
    spaceReflect (spaceReflect f) = f := by
  ext x
  simp [spaceReflect_apply, spaceReflectConfig_involutive]

theorem spaceReflectConfig_sub (n : ℕ) (x y : Configuration n) :
    spaceReflectConfig n (x - y) = spaceReflectConfig n x - spaceReflectConfig n y :=
  (spaceReflectLinearEquiv n).map_sub x y

theorem spaceReflectConfig_blockDisp (n : ℕ) (a : Spacetime) :
    spaceReflectConfig n (blockDisp n a) = blockDisp n (spaceReflectSpacetime a) := by
  apply (WithLp.equiv 2 (Fin (4 * n) → ℝ)).injective
  funext i
  rw [spaceReflectConfig_coord, blockDisp_coord, blockDisp_coord, spaceReflectSpacetime_coord]

/-- **Spatial-parity / translation intertwining on `Test n`.** Reflecting spatial coordinates
after translating by `a ∈ ℝ⁴` equals translating by `spaceReflectSpacetime a` after reflecting
spatial coordinates. -/
theorem spaceReflect_blockTranslate {n : ℕ} (a : Spacetime) (f : Test n) :
    spaceReflect (blockTranslate a f) =
      blockTranslate (spaceReflectSpacetime a) (spaceReflect f) := by
  ext x
  simp only [spaceReflect_apply, blockTranslate_apply, spaceReflectConfig_sub,
    spaceReflectConfig_blockDisp, spaceReflectSpacetime_involutive]

theorem spaceReflectConfig_blockPermConfig (n : ℕ) (σ : Equiv.Perm (Fin n))
    (x : Configuration n) :
    spaceReflectConfig n (blockPermConfig n σ x) =
      blockPermConfig n σ (spaceReflectConfig n x) := by
  apply (WithLp.equiv 2 (Fin (4 * n) → ℝ)).injective
  funext i
  rw [spaceReflectConfig_coord, blockPermConfig_coord, blockPermConfig_coord,
    spaceReflectConfig_coord]
  have hmod : (4 * (σ.symm ⟨(i : ℕ) / 4, by omega⟩ : ℕ) + (i : ℕ) % 4) % 4 = (i : ℕ) % 4 := by
    omega
  simp only [hmod]

/-- **Spatial-parity / point-permutation commutation on `Test n`.** Simultaneous spatial parity
reflection commutes with argument permutation `permute σ`. -/
theorem spaceReflect_permute {n : ℕ} (σ : Equiv.Perm (Fin n)) (f : Test n) :
    spaceReflect (permute σ f) = permute σ (spaceReflect f) := by
  ext x
  simp only [spaceReflect_apply, permute_apply, spaceReflectConfig_blockPermConfig]

/-- Composing block time reflection and block spatial parity gives full configuration PT
inversion `-x`. -/
@[simp] theorem timeReflectConfig_spaceReflectConfig (n : ℕ) (x : Configuration n) :
    timeReflectConfig n (spaceReflectConfig n x) = -x := by
  apply (WithLp.equiv 2 (Fin (4 * n) → ℝ)).injective
  funext i
  rw [timeReflectConfig_coord, spaceReflectConfig_coord]
  change (if (i : ℕ) % 4 = 0 then -(if (i : ℕ) % 4 = 0 then WithLp.equiv 2 (Fin (4 * n) → ℝ) x i
      else -(WithLp.equiv 2 (Fin (4 * n) → ℝ) x i))
    else if (i : ℕ) % 4 = 0 then WithLp.equiv 2 (Fin (4 * n) → ℝ) x i
      else -(WithLp.equiv 2 (Fin (4 * n) → ℝ) x i)) = -(WithLp.equiv 2 (Fin (4 * n) → ℝ) x i)
  split_ifs <;> ring

@[simp] theorem spaceReflectConfig_timeReflectConfig (n : ℕ) (x : Configuration n) :
    spaceReflectConfig n (timeReflectConfig n x) = -x := by
  apply (WithLp.equiv 2 (Fin (4 * n) → ℝ)).injective
  funext i
  rw [spaceReflectConfig_coord, timeReflectConfig_coord]
  change (if (i : ℕ) % 4 = 0 then if (i : ℕ) % 4 = 0 then -(WithLp.equiv 2 (Fin (4 * n) → ℝ) x i)
      else WithLp.equiv 2 (Fin (4 * n) → ℝ) x i
    else -(if (i : ℕ) % 4 = 0 then -(WithLp.equiv 2 (Fin (4 * n) → ℝ) x i)
      else WithLp.equiv 2 (Fin (4 * n) → ℝ) x i)) = -(WithLp.equiv 2 (Fin (4 * n) → ℝ) x i)
  split_ifs <;> ring

/-- **Time-reflection / spatial-parity commutation on `Test n`.** Euclidean time reflection
commutes with spatial parity reflection. -/
theorem timeReflect_spaceReflect {n : ℕ} (f : Test n) :
    timeReflect (spaceReflect f) = spaceReflect (timeReflect f) := by
  ext x
  simp only [timeReflect_apply, spaceReflect_apply, timeReflectConfig_spaceReflectConfig,
    spaceReflectConfig_timeReflectConfig]

/-- Spatial parity reflection preserves the positive-time Schwartz subspace. -/
theorem SupportedInPositiveTime.spaceReflect {n : ℕ} {f : Test n}
    (hf : SupportedInPositiveTime f) :
    SupportedInPositiveTime (spaceReflect f) := by
  intro x ⟨k, hk⟩
  rw [spaceReflect_apply]
  apply hf
  refine ⟨k, ?_⟩
  rw [spaceReflectConfig_coord]
  have hmod : (4 * (k : ℕ)) % 4 = 0 := by omega
  simp only [hmod, ↓reduceIte]
  exact hk

@[simp] theorem supportedInPositiveTime_spaceReflect_iff {n : ℕ} (f : Test n) :
    SupportedInPositiveTime (spaceReflect f) ↔ SupportedInPositiveTime f :=
  ⟨fun h => by simpa using h.spaceReflect, fun h => h.spaceReflect⟩

/-- Spatial parity reflection preserves the negative-time Schwartz subspace. -/
theorem SupportedInNegativeTime.spaceReflect {n : ℕ} {f : Test n}
    (hf : SupportedInNegativeTime f) :
    SupportedInNegativeTime (spaceReflect f) := by
  intro x ⟨k, hk⟩
  rw [spaceReflect_apply]
  apply hf
  refine ⟨k, ?_⟩
  rw [spaceReflectConfig_coord]
  have hmod : (4 * (k : ℕ)) % 4 = 0 := by omega
  simp only [hmod, ↓reduceIte]
  exact hk

@[simp] theorem supportedInNegativeTime_spaceReflect_iff {n : ℕ} (f : Test n) :
    SupportedInNegativeTime (spaceReflect f) ↔ SupportedInNegativeTime f :=
  ⟨fun h => by simpa using h.spaceReflect, fun h => h.spaceReflect⟩

/-! ## 8. Single-order reflection-twisted pairing and its quotient

In Osterwalder–Schrader reconstruction (Osterwalder–Schrader 1973 §3, 1975 §II; Glimm–Jaffe 1987
§6.1) the Schwinger functions pair test functions of all orders through `S_{n+m}(Θ f ⊗ g)`.
This section is a single-order prototype: it takes one order `n` and an arbitrary real bilinear
form `B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ`, not tied to any Schwinger functional, and forms the
time-reflected pairing `⟨f, g⟩_{θ, B} := B (timeReflect f) g`. Restricted to the positive-time
Schwartz subspace `positiveTimeSubmodule n`, this pairs negative-time reflected test functions
`timeReflect f ∈ negativeTimeSubmodule n` with positive-time test functions
`g ∈ positiveTimeSubmodule n`.

When `B` satisfies `IsOSReflectionPositive B` (symmetry and non-negativity on positive-time
test functions), `positiveTimeReflectionPairing B` satisfies the Cauchy–Schwarz inequality
`(B (θ f) g)² ≤ B (θ f) f · B (θ g) g`, its null set
`{f ∈ positiveTimeSubmodule n | B (θ f) f = 0}` is a linear submodule `osNullSubmodule B hB`,
and the quotient `OSPreHilbert B hB := (positiveTimeSubmodule n) ⧸ (osNullSubmodule B hB)` carries
a positive-definite symmetric form (§9). It is a single-order prototype, not the OS physical
space: that space is built from finite sequences of all orders and then completed. -/

/-- The reflection-twisted bilinear pairing
`⟨f, g⟩_{θ, B} := B (timeReflect f) g` associated to a bilinear form
`B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ`. -/
def reflectionPairing {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ) :
    Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ :=
  B.comp timeReflect.toLinearMap

@[simp] theorem reflectionPairing_apply {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ)
    (f g : Test n) :
    reflectionPairing B f g = B (timeReflect f) g := rfl

@[simp] theorem reflectionPairing_involutive {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ) :
    reflectionPairing (reflectionPairing B) = B := by
  ext f g
  simp [reflectionPairing_apply, timeReflect_involutive]

/-- Restriction of the reflection-twisted bilinear pairing `B (timeReflect f) g` to the
positive-time Schwartz subspace `positiveTimeSubmodule n`. -/
def positiveTimeReflectionPairing {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ) :
    positiveTimeSubmodule n →ₗ[ℝ] positiveTimeSubmodule n →ₗ[ℝ] ℝ :=
  ((reflectionPairing B).comp (positiveTimeSubmodule n).subtype).compl₂
    (positiveTimeSubmodule n).subtype

@[simp] theorem positiveTimeReflectionPairing_apply {n : ℕ}
    (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ) (f g : positiveTimeSubmodule n) :
    positiveTimeReflectionPairing B f g = B (timeReflect (f : Test n)) (g : Test n) := rfl

/-- Evaluating `positiveTimeReflectionPairing B f g` pairs a negative-time reflected test
function `timeReflect f ∈ negativeTimeSubmodule n` against `g ∈ positiveTimeSubmodule n`. -/
theorem timeReflect_coe_mem_negativeTimeSubmodule {n : ℕ} (f : positiveTimeSubmodule n) :
    timeReflect (f : Test n) ∈ negativeTimeSubmodule n :=
  f.2.timeReflect

/-- **Single-order reflection positivity** of a bilinear form
`B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ`: symmetry of `B (timeReflect f) g` and non-negativity of
`B (timeReflect f) f` on positive-time Schwartz test functions. It is modelled on the order-`n`
diagonal block of the Osterwalder–Schrader axioms, read with `B (u, v) = S_{2n}(u ⊗ v)`, so that
`B (timeReflect f) g` plays the role of `S_{2n}(Θ f ⊗ g)`: non-negativity comes from positivity
(E2 in OS 1973; OS3 in Glimm–Jaffe), symmetry from Euclidean invariance and permutation
symmetry. It is not the axiom: `B` is not tied to a Schwinger functional, need not be
continuous, different orders are never paired, and symmetry is assumed. Prototype
simplifications: real scalars, unordered positive times, vanishing whenever some block time is
`≤ 0`, and no argument reversal in `timeReflect`. -/
structure IsOSReflectionPositive {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ) : Prop where
  symm : ∀ ⦃f g : Test n⦄, SupportedInPositiveTime f → SupportedInPositiveTime g →
    B (timeReflect f) g = B (timeReflect g) f
  nonneg : ∀ ⦃f : Test n⦄, SupportedInPositiveTime f → 0 ≤ B (timeReflect f) f

namespace IsOSReflectionPositive

variable {n : ℕ} {B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ}

theorem pairing_symm (hB : IsOSReflectionPositive B) (f g : positiveTimeSubmodule n) :
    positiveTimeReflectionPairing B f g = positiveTimeReflectionPairing B g f :=
  hB.symm f.2 g.2

theorem pairing_self_nonneg (hB : IsOSReflectionPositive B) (f : positiveTimeSubmodule n) :
    0 ≤ positiveTimeReflectionPairing B f f :=
  hB.nonneg f.2

theorem pairing_add_self (hB : IsOSReflectionPositive B) (f g : positiveTimeSubmodule n) :
    positiveTimeReflectionPairing B (f + g) (f + g) =
      positiveTimeReflectionPairing B f f +
        2 * positiveTimeReflectionPairing B f g +
        positiveTimeReflectionPairing B g g := by
  simp only [map_add, LinearMap.add_apply, hB.pairing_symm g f]
  ring

theorem pairing_sub_self (hB : IsOSReflectionPositive B) (f g : positiveTimeSubmodule n) :
    positiveTimeReflectionPairing B (f - g) (f - g) =
      positiveTimeReflectionPairing B f f -
        2 * positiveTimeReflectionPairing B f g +
        positiveTimeReflectionPairing B g g := by
  simp only [map_sub, LinearMap.sub_apply, hB.pairing_symm g f]
  ring

theorem pairing_smul_add_smul_self (hB : IsOSReflectionPositive B)
    (a b : ℝ) (f g : positiveTimeSubmodule n) :
    positiveTimeReflectionPairing B (a • f + b • g) (a • f + b • g) =
      a ^ 2 * positiveTimeReflectionPairing B f f +
        2 * a * b * positiveTimeReflectionPairing B f g +
        b ^ 2 * positiveTimeReflectionPairing B g g := by
  simp only [map_add, map_smul, LinearMap.add_apply, LinearMap.smul_apply, smul_eq_mul,
    hB.pairing_symm g f]
  ring

theorem pairing_smul_add_smul_self_nonneg (hB : IsOSReflectionPositive B)
    (a b : ℝ) (f g : positiveTimeSubmodule n) :
    0 ≤ a ^ 2 * positiveTimeReflectionPairing B f f +
      2 * a * b * positiveTimeReflectionPairing B f g +
      b ^ 2 * positiveTimeReflectionPairing B g g := by
  rw [← hB.pairing_smul_add_smul_self]
  exact hB.pairing_self_nonneg (a • f + b • g)

/-- **Cauchy–Schwarz inequality for the reflected pairing on `positiveTimeSubmodule n`:**
for any reflection-positive bilinear pairing `B`,
`(B (timeReflect f) g)² ≤ B (timeReflect f) f · B (timeReflect g) g`. -/
theorem cauchy_schwarz (hB : IsOSReflectionPositive B) (f g : positiveTimeSubmodule n) :
    (positiveTimeReflectionPairing B f g) ^ 2 ≤
      positiveTimeReflectionPairing B f f * positiveTimeReflectionPairing B g g := by
  let a := positiveTimeReflectionPairing B f f
  let b := positiveTimeReflectionPairing B f g
  let c := positiveTimeReflectionPairing B g g
  change b ^ 2 ≤ a * c
  have hc0 : 0 ≤ c := hB.pairing_self_nonneg g
  rcases eq_or_lt_of_le hc0 with hc | hc_pos
  · have hb0 : b = 0 := by
      by_contra hb_ne
      have hquad : 0 ≤ 1 ^ 2 * a + 2 * 1 * (-(a + 1) / (2 * b)) * b +
          (-(a + 1) / (2 * b)) ^ 2 * c :=
        hB.pairing_smul_add_smul_self_nonneg 1 (-(a + 1) / (2 * b)) f g
      have hcz : (-(a + 1) / (2 * b)) ^ 2 * c = 0 := by
        rw [← hc, mul_zero]
      have hdiv : 2 * 1 * (-(a + 1) / (2 * b)) * b = -(a + 1) := by
        field_simp [hb_ne]
      linarith
    rw [hb0, ← hc]
    norm_num
  · have hquad : 0 ≤ c ^ 2 * a + 2 * c * (-b) * b + (-b) ^ 2 * c :=
      hB.pairing_smul_add_smul_self_nonneg c (-b) f g
    have hfac : c ^ 2 * a + 2 * c * (-b) * b + (-b) ^ 2 * c = c * (a * c - b ^ 2) := by ring
    rw [hfac] at hquad
    have hac : 0 ≤ a * c - b ^ 2 := nonneg_of_mul_nonneg_right hquad hc_pos
    linarith

/-- If a positive-time test function `f` has zero reflection norm `B (timeReflect f) f = 0`,
it is reflection-orthogonal to every `g ∈ positiveTimeSubmodule n`. -/
theorem apply_eq_zero_of_self_eq_zero (hB : IsOSReflectionPositive B)
    {f : positiveTimeSubmodule n} (hf : positiveTimeReflectionPairing B f f = 0)
    (g : positiveTimeSubmodule n) :
    positiveTimeReflectionPairing B f g = 0 := by
  have hcs := hB.cauchy_schwarz f g
  rw [hf, zero_mul] at hcs
  exact sq_eq_zero_iff.mp (le_antisymm hcs (sq_nonneg _))

theorem self_add_eq_zero (hB : IsOSReflectionPositive B)
    {f g : positiveTimeSubmodule n}
    (hf : positiveTimeReflectionPairing B f f = 0)
    (hg : positiveTimeReflectionPairing B g g = 0) :
    positiveTimeReflectionPairing B (f + g) (f + g) = 0 := by
  rw [hB.pairing_add_self, hf, hg, hB.apply_eq_zero_of_self_eq_zero hf g]
  ring

theorem self_smul_eq_zero (_hB : IsOSReflectionPositive B)
    (c : ℝ) {f : positiveTimeSubmodule n}
    (hf : positiveTimeReflectionPairing B f f = 0) :
    positiveTimeReflectionPairing B (c • f) (c • f) = 0 := by
  simp [map_smul, LinearMap.smul_apply, smul_eq_mul, hf]

end IsOSReflectionPositive

/-- **Single-order OS null submodule (`𝒩 ⊂ Test₊`):** the subspace of positive-time Schwartz
test functions of zero reflection norm `B (timeReflect f) f = 0`. -/
def osNullSubmodule {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ)
    (hB : IsOSReflectionPositive B) : Submodule ℝ (positiveTimeSubmodule n) where
  carrier := {f | positiveTimeReflectionPairing B f f = 0}
  zero_mem' := by simp
  add_mem' hf hg := hB.self_add_eq_zero hf hg
  smul_mem' c _ hf := hB.self_smul_eq_zero c hf

@[simp] theorem mem_osNullSubmodule_iff {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ)
    (hB : IsOSReflectionPositive B) (f : positiveTimeSubmodule n) :
    f ∈ osNullSubmodule B hB ↔ positiveTimeReflectionPairing B f f = 0 := Iff.rfl

/-- A positive-time test function belongs to `osNullSubmodule B hB` iff it is orthogonal to
every `g ∈ positiveTimeSubmodule n` under `positiveTimeReflectionPairing B`. -/
theorem mem_osNullSubmodule_iff_forall_orthog {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ)
    (hB : IsOSReflectionPositive B) (f : positiveTimeSubmodule n) :
    f ∈ osNullSubmodule B hB ↔
      ∀ g : positiveTimeSubmodule n, positiveTimeReflectionPairing B f g = 0 :=
  ⟨fun hf g => hB.apply_eq_zero_of_self_eq_zero hf g, fun h => h f⟩

/-- **Single-order OS quotient** `(positiveTimeSubmodule n) ⧸ (osNullSubmodule B hB)`, before
completion. It is a prototype, not the OS pre-Hilbert space, which is built from finite
sequences of all orders (see §8). -/
abbrev OSPreHilbert {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ)
    (hB : IsOSReflectionPositive B) : Type :=
  (positiveTimeSubmodule n) ⧸ (osNullSubmodule B hB)

/-- Factorized bilinear form `B_L(f, g) := L (timeReflect f) · L g` associated to a continuous
linear functional `L : Functional n`. Under `reflectionPairing`, the double time reflection
cancels by `timeReflect_involutive`, yielding the product `⟨f, g⟩_{θ, B_L} = L f · L g`
(a square on the diagonal).
This is a degenerate witness: its positivity does not use the positive-time condition, its OS
quotient has dimension at most 1, and when it is block-translation invariant its time
evolution is the identity (`rank_osPreHilbert_reflectedProductForm_le_one`,
`osTimeTranslate_reflectedProductForm_eq_id` in `SchwartzPositiveControls.lean`). It has the
factorized shape of `PhysProof.ReflPos.pointReflectionPositive`, whose docstring calls that
witness degenerate as physics. Unlike that witness, `reflectedProductForm (integral n)` is
block-translation invariant (`isBlockTranslateInvariant_reflectedProductForm_integral`), so
here the degeneracy is the rank bound and the identity time evolution. -/
def reflectedProductForm {n : ℕ} (L : Functional n) : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ :=
  ((LinearMap.mul ℝ ℝ).comp (L.toLinearMap.comp timeReflect.toLinearMap)).compl₂ L.toLinearMap

@[simp] theorem reflectedProductForm_apply {n : ℕ} (L : Functional n) (f g : Test n) :
    reflectedProductForm L f g = L (timeReflect f) * L g := rfl

@[simp] theorem reflectionPairing_reflectedProductForm_apply {n : ℕ} (L : Functional n)
    (f g : Test n) :
    reflectionPairing (reflectedProductForm L) f g = L f * L g := by
  simp [reflectionPairing_apply, reflectedProductForm_apply, timeReflect_involutive]

/-- Every continuous linear functional `L : Functional n` gives a form satisfying
`IsOSReflectionPositive`; the positive-time hypotheses are not used, because the reflected
pairing is `L f · L g`. -/
theorem isOSReflectionPositive_reflectedProductForm {n : ℕ} (L : Functional n) :
    IsOSReflectionPositive (reflectedProductForm L) where
  symm f g _ _ := by
    simp [reflectedProductForm_apply, timeReflect_involutive, mul_comm]
  nonneg f _ := by
    simp only [reflectedProductForm_apply, timeReflect_involutive]
    exact mul_self_nonneg (L f)

/-- Evaluating the reflection-twisted form of `reflectedProductForm (integral n)` on `unitBump n`
gives `1`, so this form is not the zero map on `Test n`. For `n ≥ 1`, `unitBump n` is not
supported in positive time (`unitBump_not_supportedInPositiveTime` in
`SchwartzPositiveControls.lean`), so this says nothing about the positive-time pairing or
`OSPreHilbert`; nontriviality there is `osPreHilbert_reflectedProductForm_integral_nontrivial`
in `SchwartzPositiveControls.lean`. -/
theorem reflectionPairing_reflectedProductForm_integral_unitBump (n : ℕ) :
    reflectionPairing (reflectedProductForm (integral n)) (unitBump n) (unitBump n) = 1 := by
  rw [reflectionPairing_reflectedProductForm_apply, integral_unitBump, mul_one]

/-- The bilinear form `reflectedProductForm (integral n)` is non-zero on `Test n` for
every `n : ℕ`. -/
theorem reflectedProductForm_integral_ne_zero (n : ℕ) :
    reflectedProductForm (integral n) ≠ 0 := by
  intro h0
  have h1 := reflectionPairing_reflectedProductForm_integral_unitBump n
  rw [h0] at h1
  simp [reflectionPairing] at h1

/-! ## 9. Strictly positive-definite inner product on the single-order quotient `OSPreHilbert B hB`

Using `Submodule.liftQ` in both arguments together with `mem_osNullSubmodule_iff_forall_orthog`
and `IsOSReflectionPositive.pairing_symm`, the positive-semidefinite reflection pairing
`positiveTimeReflectionPairing B` descends to a symmetric bilinear form
`osInnerProduct B hB : OSPreHilbert B hB →ₗ[ℝ] OSPreHilbert B hB →ₗ[ℝ] ℝ` whose diagonal
`osInnerProduct B hB x x` is strictly positive on every non-zero class `x ≠ 0` in the
quotient `OSPreHilbert B hB`. -/

/-- Canonical linear quotient projection `positiveTimeSubmodule n →ₗ[ℝ] OSPreHilbert B hB` modulo
the single-order null submodule `osNullSubmodule B hB`. -/
def osQuotientMk {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ)
    (hB : IsOSReflectionPositive B) :
    positiveTimeSubmodule n →ₗ[ℝ] OSPreHilbert B hB :=
  (osNullSubmodule B hB).mkQ

theorem osQuotientMk_surjective {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ)
    (hB : IsOSReflectionPositive B) :
    Function.Surjective (osQuotientMk B hB) :=
  Submodule.mkQ_surjective (osNullSubmodule B hB)

@[simp] theorem osQuotientMk_eq_zero_iff {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ)
    (hB : IsOSReflectionPositive B) (f : positiveTimeSubmodule n) :
    osQuotientMk B hB f = 0 ↔ positiveTimeReflectionPairing B f f = 0 := by
  rw [osQuotientMk, ← LinearMap.mem_ker, Submodule.ker_mkQ, mem_osNullSubmodule_iff]

theorem osQuotientMk_eq_iff {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ)
    (hB : IsOSReflectionPositive B) (f g : positiveTimeSubmodule n) :
    osQuotientMk B hB f = osQuotientMk B hB g ↔
      positiveTimeReflectionPairing B (f - g) (f - g) = 0 := by
  rw [← sub_eq_zero, ← map_sub, osQuotientMk_eq_zero_iff]

/-- Every element of `osNullSubmodule B hB` lies in the right kernel of
`positiveTimeReflectionPairing B f`. -/
theorem osNullSubmodule_le_ker_right {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ)
    (hB : IsOSReflectionPositive B) (f : positiveTimeSubmodule n) :
    osNullSubmodule B hB ≤ LinearMap.ker (positiveTimeReflectionPairing B f) := by
  intro g hg
  rw [LinearMap.mem_ker, hB.pairing_symm f g]
  exact (mem_osNullSubmodule_iff_forall_orthog B hB g).mp hg f

/-- First-stage quotient lift of `positiveTimeReflectionPairing B` in the second argument. -/
def osInnerProductAux {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ)
    (hB : IsOSReflectionPositive B) :
    positiveTimeSubmodule n →ₗ[ℝ] OSPreHilbert B hB →ₗ[ℝ] ℝ where
  toFun f := (osNullSubmodule B hB).liftQ (positiveTimeReflectionPairing B f)
    (osNullSubmodule_le_ker_right B hB f)
  map_add' _ _ := by
    ext g
    simp
  map_smul' _ _ := by
    ext g
    simp

@[simp] theorem osInnerProductAux_apply_mk {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ)
    (hB : IsOSReflectionPositive B) (f g : positiveTimeSubmodule n) :
    osInnerProductAux B hB f (osQuotientMk B hB g) = positiveTimeReflectionPairing B f g := rfl

/-- Every element of `osNullSubmodule B hB` lies in the kernel of `osInnerProductAux B hB`. -/
theorem osNullSubmodule_le_ker_osInnerProductAux {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ)
    (hB : IsOSReflectionPositive B) :
    osNullSubmodule B hB ≤ LinearMap.ker (osInnerProductAux B hB) := by
  intro f hf
  rw [LinearMap.mem_ker]
  ext g
  exact (mem_osNullSubmodule_iff_forall_orthog B hB f).mp hf g

/-- **Single-order OS quotient inner product** on `OSPreHilbert B hB`, obtained by lifting
`positiveTimeReflectionPairing B` across `osNullSubmodule B hB` in both arguments. -/
def osInnerProduct {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ)
    (hB : IsOSReflectionPositive B) :
    OSPreHilbert B hB →ₗ[ℝ] OSPreHilbert B hB →ₗ[ℝ] ℝ :=
  (osNullSubmodule B hB).liftQ (osInnerProductAux B hB)
    (osNullSubmodule_le_ker_osInnerProductAux B hB)

@[simp] theorem osInnerProduct_mk_mk {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ)
    (hB : IsOSReflectionPositive B) (f g : positiveTimeSubmodule n) :
    osInnerProduct B hB (osQuotientMk B hB f) (osQuotientMk B hB g) =
      positiveTimeReflectionPairing B f g := rfl

/-- Symmetry of the single-order quotient inner product on `OSPreHilbert B hB`. -/
theorem osInnerProduct_symm {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ)
    (hB : IsOSReflectionPositive B) (x y : OSPreHilbert B hB) :
    osInnerProduct B hB x y = osInnerProduct B hB y x := by
  rcases osQuotientMk_surjective B hB x with ⟨f, rfl⟩
  rcases osQuotientMk_surjective B hB y with ⟨g, rfl⟩
  exact hB.pairing_symm f g

/-- Non-negativity of the diagonal single-order quotient inner product. -/
theorem osInnerProduct_self_nonneg {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ)
    (hB : IsOSReflectionPositive B) (x : OSPreHilbert B hB) :
    0 ≤ osInnerProduct B hB x x := by
  rcases osQuotientMk_surjective B hB x with ⟨f, rfl⟩
  exact hB.pairing_self_nonneg f

/-- **Cauchy–Schwarz inequality on the single-order quotient `OSPreHilbert B hB`:**
`(⟨x, y⟩_{OS})² ≤ ⟨x, x⟩_{OS} · ⟨y, y⟩_{OS}`. -/
theorem osInnerProduct_cauchy_schwarz {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ)
    (hB : IsOSReflectionPositive B) (x y : OSPreHilbert B hB) :
    (osInnerProduct B hB x y) ^ 2 ≤
      osInnerProduct B hB x x * osInnerProduct B hB y y := by
  rcases osQuotientMk_surjective B hB x with ⟨f, rfl⟩
  rcases osQuotientMk_surjective B hB y with ⟨g, rfl⟩
  exact hB.cauchy_schwarz f g

/-- **Strict positive-definiteness on `OSPreHilbert B hB`:** the quotient inner product of `x`
with itself vanishes if and only if `x = 0` in `OSPreHilbert B hB`. -/
@[simp] theorem osInnerProduct_self_eq_zero_iff {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ)
    (hB : IsOSReflectionPositive B) (x : OSPreHilbert B hB) :
    osInnerProduct B hB x x = 0 ↔ x = 0 := by
  rcases osQuotientMk_surjective B hB x with ⟨f, rfl⟩
  rw [osInnerProduct_mk_mk, osQuotientMk_eq_zero_iff]

/-- The diagonal quotient inner product is strictly positive if and only if `x ≠ 0`. -/
theorem osInnerProduct_self_pos_iff {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ)
    (hB : IsOSReflectionPositive B) (x : OSPreHilbert B hB) :
    0 < osInnerProduct B hB x x ↔ x ≠ 0 := by
  rw [lt_iff_le_and_ne, ne_comm, Ne, osInnerProduct_self_eq_zero_iff]
  exact ⟨fun h => h.2, fun h => ⟨osInnerProduct_self_nonneg B hB x, h⟩⟩

/-- **Non-degeneracy of `osInnerProduct`:** if `x` is orthogonal to every `y ∈ OSPreHilbert B hB`,
then `x = 0`. -/
theorem osInnerProduct_eq_zero_of_forall_right {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ)
    (hB : IsOSReflectionPositive B) {x : OSPreHilbert B hB}
    (h : ∀ y : OSPreHilbert B hB, osInnerProduct B hB x y = 0) :
    x = 0 :=
  (osInnerProduct_self_eq_zero_iff B hB x).mp (h x)

@[simp] theorem positiveTimeReflectionPairing_reflectedProductForm_apply {n : ℕ}
    (L : Functional n) (f g : positiveTimeSubmodule n) :
    positiveTimeReflectionPairing (reflectedProductForm L) f g =
      L (f : Test n) * L (g : Test n) := by
  simp [positiveTimeReflectionPairing_apply, reflectedProductForm_apply, timeReflect_involutive]

@[simp] theorem osQuotientMk_reflectedProductForm_eq_zero_iff {n : ℕ}
    (L : Functional n) (f : positiveTimeSubmodule n) :
    osQuotientMk (reflectedProductForm L) (isOSReflectionPositive_reflectedProductForm L) f = 0 ↔
      L (f : Test n) = 0 := by
  rw [osQuotientMk_eq_zero_iff, positiveTimeReflectionPairing_reflectedProductForm_apply,
    mul_self_eq_zero]

/-- Every `0`-point Schwartz test function is vacuously supported in positive Euclidean time. -/
theorem supportedInPositiveTime_of_zero (f : Test 0) : SupportedInPositiveTime f :=
  fun _ ⟨k, _⟩ => Fin.elim0 k

/-- The normalized bump `unitBump 0` (built from Mathlib's default `ContDiffBump`; on the
one-point space `Configuration 0` it is the constant `1`) as an element of
`positiveTimeSubmodule 0`. -/
def zeroPointUnitBump : positiveTimeSubmodule 0 :=
  ⟨unitBump 0, supportedInPositiveTime_of_zero (unitBump 0)⟩

/-- On the `0`-point vacuum sector, the quotient class of `zeroPointUnitBump` has unit OS inner
product with itself. -/
theorem osInnerProduct_zeroPointUnitBump_self :
    osInnerProduct (reflectedProductForm (integral 0))
      (isOSReflectionPositive_reflectedProductForm (integral 0))
      (osQuotientMk (reflectedProductForm (integral 0))
        (isOSReflectionPositive_reflectedProductForm (integral 0)) zeroPointUnitBump)
      (osQuotientMk (reflectedProductForm (integral 0))
        (isOSReflectionPositive_reflectedProductForm (integral 0)) zeroPointUnitBump) = 1 := by
  rw [osInnerProduct_mk_mk, positiveTimeReflectionPairing_reflectedProductForm_apply]
  change integral 0 (unitBump 0) * integral 0 (unitBump 0) = 1
  rw [integral_unitBump, mul_one]

/-- The quotient class of `zeroPointUnitBump` in `OSPreHilbert` is non-zero. -/
theorem osQuotientMk_zeroPointUnitBump_ne_zero :
    osQuotientMk (reflectedProductForm (integral 0))
      (isOSReflectionPositive_reflectedProductForm (integral 0)) zeroPointUnitBump ≠ 0 := by
  rw [Ne, osQuotientMk_reflectedProductForm_eq_zero_iff]
  change integral 0 (unitBump 0) ≠ 0
  rw [integral_unitBump]
  exact one_ne_zero

/-- The quotient `OSPreHilbert` for `reflectedProductForm (integral 0)` is nontrivial.
Here `integral 0` is evaluation at the single point (`integral 0 f = f 0`), the normalization
`Normalized` imposes on every theory, the collapsed legacy one included. So the `0`-point
sector is the vacuum line every OS theory has, and this is not a witness against collapse;
positive-time nontriviality at every `n` is in `SchwartzPositiveControls.lean`. -/
theorem osPreHilbert_reflectedProductForm_integral_zero_nontrivial :
    Nontrivial (OSPreHilbert (reflectedProductForm (integral 0))
      (isOSReflectionPositive_reflectedProductForm (integral 0))) :=
  ⟨⟨osQuotientMk (reflectedProductForm (integral 0))
      (isOSReflectionPositive_reflectedProductForm (integral 0)) zeroPointUnitBump,
    0, osQuotientMk_zeroPointUnitBump_ne_zero⟩⟩

/-! ## 10. Orthogonal symmetry lifts on the single-order quotient `OSPreHilbert B hB`

Because Euclidean time reflection `timeReflect` commutes with both spatial parity reflection
(`timeReflect_spaceReflect`) and argument permutation (`timeReflect_permute`), any
reflection-positive bilinear form `B` that is invariant under spatial parity
(`IsSpaceReflectInvariant B`) or argument permutation (`IsPermuteInvariant B`) preserves
`positiveTimeReflectionPairing B` and its null submodule `osNullSubmodule B hB`. Consequently,
`Submodule.mapQ` lifts both symmetries to well-defined linear operators on the quotient
`OSPreHilbert B hB`: `osSpaceReflect` is involutive, and `osPermute` satisfies the identity and
inverse laws. No composition law is proved here; `permute` composes as a right action
(`permute_mul` in `SchwartzPositiveControls.lean`). The lifts commute with each other and
preserve `osInnerProduct B hB`. -/

/-- Restriction of simultaneous spatial parity reflection `spaceReflect` to the positive-time
Schwartz submodule `positiveTimeSubmodule n`. -/
def positiveTimeSpaceReflect {n : ℕ} :
    positiveTimeSubmodule n →ₗ[ℝ] positiveTimeSubmodule n :=
  spaceReflect.toLinearMap.restrict (fun _ hf => hf.spaceReflect)

@[simp] theorem coe_positiveTimeSpaceReflect {n : ℕ} (f : positiveTimeSubmodule n) :
    ((positiveTimeSpaceReflect f : positiveTimeSubmodule n) : Test n) =
      spaceReflect (f : Test n) := rfl

@[simp] theorem positiveTimeSpaceReflect_involutive {n : ℕ} (f : positiveTimeSubmodule n) :
    positiveTimeSpaceReflect (positiveTimeSpaceReflect f) = f := by
  ext x
  exact congrArg (fun g : Test n => g x) (spaceReflect_involutive (f : Test n))

/-- Restriction of argument permutation `permute σ` to the positive-time Schwartz
submodule `positiveTimeSubmodule n`. -/
def positiveTimePermute {n : ℕ} (σ : Equiv.Perm (Fin n)) :
    positiveTimeSubmodule n →ₗ[ℝ] positiveTimeSubmodule n :=
  (permute σ).toLinearMap.restrict (fun _ hf => hf.permute σ)

@[simp] theorem coe_positiveTimePermute {n : ℕ} (σ : Equiv.Perm (Fin n))
    (f : positiveTimeSubmodule n) :
    ((positiveTimePermute σ f : positiveTimeSubmodule n) : Test n) =
      permute σ (f : Test n) := rfl

@[simp] theorem positiveTimePermute_one {n : ℕ} (f : positiveTimeSubmodule n) :
    positiveTimePermute (1 : Equiv.Perm (Fin n)) f = f := by
  ext x
  exact congrArg (fun g : Test n => g x) (permute_one (f : Test n))

@[simp] theorem positiveTimePermute_symm_apply {n : ℕ} (σ : Equiv.Perm (Fin n))
    (f : positiveTimeSubmodule n) :
    positiveTimePermute σ.symm (positiveTimePermute σ f) = f := by
  ext x
  exact congrArg (fun g : Test n => g x) (permute_symm_apply σ (f : Test n))

/-- Spatial parity reflection and point permutation commute on `positiveTimeSubmodule n`. -/
theorem positiveTimeSpaceReflect_positiveTimePermute {n : ℕ} (σ : Equiv.Perm (Fin n))
    (f : positiveTimeSubmodule n) :
    positiveTimeSpaceReflect (positiveTimePermute σ f) =
      positiveTimePermute σ (positiveTimeSpaceReflect f) := by
  ext x
  exact congrArg (fun g : Test n => g x) (spaceReflect_permute σ (f : Test n))

/-- Spatial-parity invariance of a bilinear form `B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ`. -/
def IsSpaceReflectInvariant {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ) : Prop :=
  ∀ f g : Test n, B (spaceReflect f) (spaceReflect g) = B f g

/-- Invariance of a bilinear form `B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ` under the same argument
permutation in both slots. This is weaker than Bose symmetry of a Schwinger function, which
for `B (u, v) = S_{2n}(u ⊗ v)` gives invariance in each slot separately; under that slot-wise
invariance the lift `osPermute σ` is the identity. -/
def IsPermuteInvariant {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ) : Prop :=
  ∀ (σ : Equiv.Perm (Fin n)) (f g : Test n), B (permute σ f) (permute σ g) = B f g

/-- Spatial-parity invariance of `B` implies invariance of `positiveTimeReflectionPairing B` under
`positiveTimeSpaceReflect`, using `timeReflect_spaceReflect`. -/
theorem positiveTimeReflectionPairing_spaceReflect {n : ℕ}
    {B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ} (hS : IsSpaceReflectInvariant B)
    (f g : positiveTimeSubmodule n) :
    positiveTimeReflectionPairing B (positiveTimeSpaceReflect f) (positiveTimeSpaceReflect g) =
      positiveTimeReflectionPairing B f g := by
  simp only [positiveTimeReflectionPairing_apply, coe_positiveTimeSpaceReflect,
    timeReflect_spaceReflect]
  exact hS (timeReflect (f : Test n)) (g : Test n)

/-- Diagonal permutation invariance of `B` (`IsPermuteInvariant B`) implies invariance of
`positiveTimeReflectionPairing B` under `positiveTimePermute σ`, using `timeReflect_permute`. -/
theorem positiveTimeReflectionPairing_permute {n : ℕ}
    {B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ} (hP : IsPermuteInvariant B)
    (σ : Equiv.Perm (Fin n)) (f g : positiveTimeSubmodule n) :
    positiveTimeReflectionPairing B (positiveTimePermute σ f) (positiveTimePermute σ g) =
      positiveTimeReflectionPairing B f g := by
  simp only [positiveTimeReflectionPairing_apply, coe_positiveTimePermute,
    timeReflect_permute]
  exact hP σ (timeReflect (f : Test n)) (g : Test n)

/-- The single-order null submodule `osNullSubmodule B hB` is stable under
`positiveTimeSpaceReflect` whenever `B` is spatial-parity invariant. -/
theorem osNullSubmodule_le_comap_positiveTimeSpaceReflect {n : ℕ}
    (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ) (hB : IsOSReflectionPositive B)
    (hS : IsSpaceReflectInvariant B) :
    osNullSubmodule B hB ≤ (osNullSubmodule B hB).comap positiveTimeSpaceReflect := by
  intro f hf
  rw [Submodule.mem_comap, mem_osNullSubmodule_iff,
    positiveTimeReflectionPairing_spaceReflect hS]
  exact hf

/-- The single-order null submodule `osNullSubmodule B hB` is stable under
`positiveTimePermute σ` whenever `B` is permutation invariant. -/
theorem osNullSubmodule_le_comap_positiveTimePermute {n : ℕ}
    (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ) (hB : IsOSReflectionPositive B)
    (hP : IsPermuteInvariant B) (σ : Equiv.Perm (Fin n)) :
    osNullSubmodule B hB ≤ (osNullSubmodule B hB).comap (positiveTimePermute σ) := by
  intro f hf
  rw [Submodule.mem_comap, mem_osNullSubmodule_iff,
    positiveTimeReflectionPairing_permute hP σ]
  exact hf

/-- **Quotient spatial-parity operator on `OSPreHilbert B hB`:** lifted from
`positiveTimeSpaceReflect` across `osNullSubmodule B hB` via `Submodule.mapQ`. -/
def osSpaceReflect {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ)
    (hB : IsOSReflectionPositive B) (hS : IsSpaceReflectInvariant B) :
    OSPreHilbert B hB →ₗ[ℝ] OSPreHilbert B hB :=
  Submodule.mapQ (osNullSubmodule B hB) (osNullSubmodule B hB) positiveTimeSpaceReflect
    (osNullSubmodule_le_comap_positiveTimeSpaceReflect B hB hS)

@[simp] theorem osSpaceReflect_mk {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ)
    (hB : IsOSReflectionPositive B) (hS : IsSpaceReflectInvariant B)
    (f : positiveTimeSubmodule n) :
    osSpaceReflect B hB hS (osQuotientMk B hB f) =
      osQuotientMk B hB (positiveTimeSpaceReflect f) := rfl

@[simp] theorem osSpaceReflect_involutive {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ)
    (hB : IsOSReflectionPositive B) (hS : IsSpaceReflectInvariant B)
    (x : OSPreHilbert B hB) :
    osSpaceReflect B hB hS (osSpaceReflect B hB hS x) = x := by
  rcases osQuotientMk_surjective B hB x with ⟨f, rfl⟩
  simp [osSpaceReflect_mk]

/-- **Quotient argument-permutation operator on `OSPreHilbert B hB`:** lifted from
`positiveTimePermute σ` across `osNullSubmodule B hB` via `Submodule.mapQ`. If `B` is also
invariant under `permute σ` in its first slot alone (`B (permute σ f) g = B f g` for all `f g`),
as Bose symmetry of a Schwinger function would give, this lift is the identity. -/
def osPermute {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ)
    (hB : IsOSReflectionPositive B) (hP : IsPermuteInvariant B)
    (σ : Equiv.Perm (Fin n)) :
    OSPreHilbert B hB →ₗ[ℝ] OSPreHilbert B hB :=
  Submodule.mapQ (osNullSubmodule B hB) (osNullSubmodule B hB) (positiveTimePermute σ)
    (osNullSubmodule_le_comap_positiveTimePermute B hB hP σ)

@[simp] theorem osPermute_mk {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ)
    (hB : IsOSReflectionPositive B) (hP : IsPermuteInvariant B)
    (σ : Equiv.Perm (Fin n)) (f : positiveTimeSubmodule n) :
    osPermute B hB hP σ (osQuotientMk B hB f) =
      osQuotientMk B hB (positiveTimePermute σ f) := rfl

@[simp] theorem osPermute_one {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ)
    (hB : IsOSReflectionPositive B) (hP : IsPermuteInvariant B)
    (x : OSPreHilbert B hB) :
    osPermute B hB hP (1 : Equiv.Perm (Fin n)) x = x := by
  rcases osQuotientMk_surjective B hB x with ⟨f, rfl⟩
  simp [osPermute_mk]

@[simp] theorem osPermute_symm_apply {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ)
    (hB : IsOSReflectionPositive B) (hP : IsPermuteInvariant B)
    (σ : Equiv.Perm (Fin n)) (x : OSPreHilbert B hB) :
    osPermute B hB hP σ.symm (osPermute B hB hP σ x) = x := by
  rcases osQuotientMk_surjective B hB x with ⟨f, rfl⟩
  simp [osPermute_mk]

/-- Spatial parity reflection and point permutation commute on the single-order
quotient `OSPreHilbert B hB`. -/
theorem osSpaceReflect_osPermute {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ)
    (hB : IsOSReflectionPositive B) (hS : IsSpaceReflectInvariant B)
    (hP : IsPermuteInvariant B) (σ : Equiv.Perm (Fin n)) (x : OSPreHilbert B hB) :
    osSpaceReflect B hB hS (osPermute B hB hP σ x) =
      osPermute B hB hP σ (osSpaceReflect B hB hS x) := by
  rcases osQuotientMk_surjective B hB x with ⟨f, rfl⟩
  simp [osSpaceReflect_mk, osPermute_mk, positiveTimeSpaceReflect_positiveTimePermute]

/-- **Orthogonality of spatial parity on `OSPreHilbert B hB`:** `osSpaceReflect` preserves the
single-order quotient inner product `osInnerProduct B hB`. -/
@[simp] theorem osInnerProduct_osSpaceReflect {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ)
    (hB : IsOSReflectionPositive B) (hS : IsSpaceReflectInvariant B)
    (x y : OSPreHilbert B hB) :
    osInnerProduct B hB (osSpaceReflect B hB hS x) (osSpaceReflect B hB hS y) =
      osInnerProduct B hB x y := by
  rcases osQuotientMk_surjective B hB x with ⟨f, rfl⟩
  rcases osQuotientMk_surjective B hB y with ⟨g, rfl⟩
  exact positiveTimeReflectionPairing_spaceReflect hS f g

/-- **Orthogonality of argument permutations on `OSPreHilbert B hB`:** `osPermute σ` preserves the
single-order quotient inner product `osInnerProduct B hB`. -/
@[simp] theorem osInnerProduct_osPermute {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ)
    (hB : IsOSReflectionPositive B) (hP : IsPermuteInvariant B)
    (σ : Equiv.Perm (Fin n)) (x y : OSPreHilbert B hB) :
    osInnerProduct B hB (osPermute B hB hP σ x) (osPermute B hB hP σ y) =
      osInnerProduct B hB x y := by
  rcases osQuotientMk_surjective B hB x with ⟨f, rfl⟩
  rcases osQuotientMk_surjective B hB y with ⟨g, rfl⟩
  exact positiveTimeReflectionPairing_permute hP σ f g

/-! ## 11. Forward-time translation semigroup on `OSPreHilbert`

Unlike `spaceReflect` and `permute σ`, which commute with Euclidean time reflection
`timeReflect`, a forward-time spacetime translation `blockTranslate a` (`a₀ ≥ 0`) intertwines
with `timeReflect` via
`timeReflect (blockTranslate a f) = blockTranslate (timeReflectSpacetime a) (timeReflect f)`.
When `B` is translation-invariant (`IsBlockTranslateInvariant B`), shifting both arguments of
`B` by `-timeReflectSpacetime a = spaceReflectSpacetime a` yields the reflection-pairing adjoint
identity `⟨T_a f, g⟩_{θ, B} = ⟨f, T_{spaceReflectSpacetime a} g⟩_{θ, B}`.
By Cauchy–Schwarz off-diagonal orthogonality
(`IsOSReflectionPositive.apply_eq_zero_of_self_eq_zero`),
`osNullSubmodule B hB` is stable under `positiveTimeBlockTranslate a ha`, inducing the quotient
semigroup `osBlockTranslate B hB hT a ha` on `OSPreHilbert B hB`. For pure Euclidean time shifts
`timeSpacetime t` (`t ≥ 0`), `spaceReflectSpacetime (timeSpacetime t) = timeSpacetime t`, so the
quotient time-translation operator `osTimeTranslate B hB hT t ht` is symmetric with respect to
`osInnerProduct B hB`. No contraction or decay is proved; on the factorized witnesses the
translation is the identity, and `SchwartzPositiveControls.lean` gives a form on which it is
`e^{-t} • id`. -/

/-- Block spacetime translations compose additively on `Test n`. -/
theorem blockTranslate_add {n : ℕ} (a b : Spacetime) (f : Test n) :
    blockTranslate (a + b) f = blockTranslate a (blockTranslate b f) := by
  ext x
  simp [blockTranslate_apply, blockDisp_add, sub_sub]

/-- Restriction of forward-time block spacetime translation `blockTranslate a` (`0 ≤ a₀`) to the
positive-time Schwartz submodule `positiveTimeSubmodule n`. -/
def positiveTimeBlockTranslate {n : ℕ} (a : Spacetime)
    (ha : 0 ≤ WithLp.equiv 2 (Fin 4 → ℝ) a 0) :
    positiveTimeSubmodule n →ₗ[ℝ] positiveTimeSubmodule n :=
  (blockTranslate a).toLinearMap.restrict (fun _ hf => hf.blockTranslate_of_time_nonneg ha)

@[simp] theorem coe_positiveTimeBlockTranslate {n : ℕ} (a : Spacetime)
    (ha : 0 ≤ WithLp.equiv 2 (Fin 4 → ℝ) a 0) (f : positiveTimeSubmodule n) :
    ((positiveTimeBlockTranslate a ha f : positiveTimeSubmodule n) : Test n) =
      blockTranslate a (f : Test n) := rfl

@[simp] theorem positiveTimeBlockTranslate_zero {n : ℕ}
    (ha : 0 ≤ WithLp.equiv 2 (Fin 4 → ℝ) (0 : Spacetime) 0) (f : positiveTimeSubmodule n) :
    positiveTimeBlockTranslate 0 ha f = f := by
  ext x
  exact congrArg (fun g : Test n => g x) (blockTranslate_zero (f : Test n))

theorem positiveTimeBlockTranslate_add {n : ℕ} (a b : Spacetime)
    (ha : 0 ≤ WithLp.equiv 2 (Fin 4 → ℝ) a 0)
    (hb : 0 ≤ WithLp.equiv 2 (Fin 4 → ℝ) b 0)
    (hab : 0 ≤ WithLp.equiv 2 (Fin 4 → ℝ) (a + b) 0)
    (f : positiveTimeSubmodule n) :
    positiveTimeBlockTranslate (a + b) hab f =
      positiveTimeBlockTranslate a ha (positiveTimeBlockTranslate b hb f) := by
  ext x
  exact congrArg (fun g : Test n => g x) (blockTranslate_add a b (f : Test n))

theorem time_nonneg_add {a b : Spacetime}
    (ha : 0 ≤ WithLp.equiv 2 (Fin 4 → ℝ) a 0)
    (hb : 0 ≤ WithLp.equiv 2 (Fin 4 → ℝ) b 0) :
    0 ≤ WithLp.equiv 2 (Fin 4 → ℝ) (a + b) 0 :=
  add_nonneg ha hb

/-- Spatial parity reflection preserves non-negativity of the Euclidean time coordinate `a₀`. -/
theorem time_nonneg_spaceReflectSpacetime {a : Spacetime}
    (ha : 0 ≤ WithLp.equiv 2 (Fin 4 → ℝ) a 0) :
    0 ≤ WithLp.equiv 2 (Fin 4 → ℝ) (spaceReflectSpacetime a) 0 := by
  simpa [spaceReflectSpacetime_coord] using ha

/-- Negating the Euclidean time reflection of a spacetime vector `a ∈ ℝ⁴` equals its spatial
parity reflection `spaceReflectSpacetime a`. -/
@[simp] theorem neg_timeReflectSpacetime_eq_spaceReflectSpacetime (a : Spacetime) :
    -timeReflectSpacetime a = spaceReflectSpacetime a := by
  have h := timeReflectSpacetime_spaceReflectSpacetime (spaceReflectSpacetime a)
  rw [spaceReflectSpacetime_involutive] at h
  exact neg_eq_iff_eq_neg.mpr h

/-- Simultaneous block translation invariance of a bilinear form
`B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ`. -/
def IsBlockTranslateInvariant {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ) : Prop :=
  ∀ (a : Spacetime) (f g : Test n), B (blockTranslate a f) (blockTranslate a g) = B f g

theorem IsBlockTranslateInvariant.apply_left {n : ℕ}
    {B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ} (hT : IsBlockTranslateInvariant B)
    (a : Spacetime) (f g : Test n) :
    B (blockTranslate a f) g = B f (blockTranslate (-a) g) := by
  have h := hT (-a) (blockTranslate a f) g
  rw [blockTranslate_inverse] at h
  exact h.symm

/-- **Reflection-pairing adjoint law for forward-time block translations:** under
`IsBlockTranslateInvariant B`, `positiveTimeBlockTranslate a ha` in the left slot moves to
`positiveTimeBlockTranslate (spaceReflectSpacetime a)` in the right slot. -/
theorem positiveTimeReflectionPairing_blockTranslate {n : ℕ}
    {B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ} (hT : IsBlockTranslateInvariant B)
    (a : Spacetime) (ha : 0 ≤ WithLp.equiv 2 (Fin 4 → ℝ) a 0)
    (f g : positiveTimeSubmodule n) :
    positiveTimeReflectionPairing B (positiveTimeBlockTranslate a ha f) g =
      positiveTimeReflectionPairing B f
        (positiveTimeBlockTranslate (spaceReflectSpacetime a)
          (time_nonneg_spaceReflectSpacetime ha) g) := by
  simp only [positiveTimeReflectionPairing_apply, coe_positiveTimeBlockTranslate,
    timeReflect_blockTranslate, hT.apply_left, neg_timeReflectSpacetime_eq_spaceReflectSpacetime]

/-- **Stability of `osNullSubmodule B hB` under forward-time block translations:** combines the
adjoint identity `positiveTimeReflectionPairing_blockTranslate` with Cauchy–Schwarz off-diagonal
orthogonality `IsOSReflectionPositive.apply_eq_zero_of_self_eq_zero`. -/
theorem osNullSubmodule_le_comap_positiveTimeBlockTranslate {n : ℕ}
    (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ) (hB : IsOSReflectionPositive B)
    (hT : IsBlockTranslateInvariant B) (a : Spacetime)
    (ha : 0 ≤ WithLp.equiv 2 (Fin 4 → ℝ) a 0) :
    osNullSubmodule B hB ≤
      (osNullSubmodule B hB).comap (positiveTimeBlockTranslate a ha) := by
  intro f hf
  rw [Submodule.mem_comap, mem_osNullSubmodule_iff,
    positiveTimeReflectionPairing_blockTranslate hT a ha]
  exact hB.apply_eq_zero_of_self_eq_zero hf
    (positiveTimeBlockTranslate (spaceReflectSpacetime a)
      (time_nonneg_spaceReflectSpacetime ha) (positiveTimeBlockTranslate a ha f))

/-- **Quotient forward-time block translation operator on `OSPreHilbert B hB`:** lifted from
`positiveTimeBlockTranslate a ha` across `osNullSubmodule B hB` via `Submodule.mapQ`. -/
def osBlockTranslate {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ)
    (hB : IsOSReflectionPositive B) (hT : IsBlockTranslateInvariant B)
    (a : Spacetime) (ha : 0 ≤ WithLp.equiv 2 (Fin 4 → ℝ) a 0) :
    OSPreHilbert B hB →ₗ[ℝ] OSPreHilbert B hB :=
  Submodule.mapQ (osNullSubmodule B hB) (osNullSubmodule B hB)
    (positiveTimeBlockTranslate a ha)
    (osNullSubmodule_le_comap_positiveTimeBlockTranslate B hB hT a ha)

@[simp] theorem osBlockTranslate_mk {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ)
    (hB : IsOSReflectionPositive B) (hT : IsBlockTranslateInvariant B)
    (a : Spacetime) (ha : 0 ≤ WithLp.equiv 2 (Fin 4 → ℝ) a 0)
    (f : positiveTimeSubmodule n) :
    osBlockTranslate B hB hT a ha (osQuotientMk B hB f) =
      osQuotientMk B hB (positiveTimeBlockTranslate a ha f) := rfl

@[simp] theorem osBlockTranslate_zero {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ)
    (hB : IsOSReflectionPositive B) (hT : IsBlockTranslateInvariant B)
    (ha : 0 ≤ WithLp.equiv 2 (Fin 4 → ℝ) (0 : Spacetime) 0)
    (x : OSPreHilbert B hB) :
    osBlockTranslate B hB hT 0 ha x = x := by
  rcases osQuotientMk_surjective B hB x with ⟨f, rfl⟩
  simp [osBlockTranslate_mk]

/-- Semigroup composition law for forward-time block translations on `OSPreHilbert B hB`. -/
theorem osBlockTranslate_add {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ)
    (hB : IsOSReflectionPositive B) (hT : IsBlockTranslateInvariant B)
    (a b : Spacetime)
    (ha : 0 ≤ WithLp.equiv 2 (Fin 4 → ℝ) a 0)
    (hb : 0 ≤ WithLp.equiv 2 (Fin 4 → ℝ) b 0)
    (hab : 0 ≤ WithLp.equiv 2 (Fin 4 → ℝ) (a + b) 0)
    (x : OSPreHilbert B hB) :
    osBlockTranslate B hB hT (a + b) hab x =
      osBlockTranslate B hB hT a ha (osBlockTranslate B hB hT b hb x) := by
  rcases osQuotientMk_surjective B hB x with ⟨f, rfl⟩
  simp only [osBlockTranslate_mk]
  rw [positiveTimeBlockTranslate_add a b ha hb hab f]

/-- **Quotient inner-product adjoint identity for forward-time block translations:** the adjoint
of `osBlockTranslate B hB hT a ha` with respect to `osInnerProduct B hB` is
`osBlockTranslate B hB hT (spaceReflectSpacetime a) (time_nonneg_spaceReflectSpacetime ha)`. -/
theorem osInnerProduct_osBlockTranslate_left {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ)
    (hB : IsOSReflectionPositive B) (hT : IsBlockTranslateInvariant B)
    (a : Spacetime) (ha : 0 ≤ WithLp.equiv 2 (Fin 4 → ℝ) a 0)
    (x y : OSPreHilbert B hB) :
    osInnerProduct B hB (osBlockTranslate B hB hT a ha x) y =
      osInnerProduct B hB x
        (osBlockTranslate B hB hT (spaceReflectSpacetime a)
          (time_nonneg_spaceReflectSpacetime ha) y) := by
  rcases osQuotientMk_surjective B hB x with ⟨f, rfl⟩
  rcases osQuotientMk_surjective B hB y with ⟨g, rfl⟩
  exact positiveTimeReflectionPairing_blockTranslate hT a ha f g

/-- Whenever `spaceReflectSpacetime a = a` (pure Euclidean time displacement), `osBlockTranslate`
is symmetric with respect to `osInnerProduct B hB`. -/
theorem osInnerProduct_osBlockTranslate_symm_of_spaceReflectSpacetime_eq {n : ℕ}
    (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ) (hB : IsOSReflectionPositive B)
    (hT : IsBlockTranslateInvariant B) (a : Spacetime)
    (ha : 0 ≤ WithLp.equiv 2 (Fin 4 → ℝ) a 0)
    (has : spaceReflectSpacetime a = a)
    (x y : OSPreHilbert B hB) :
    osInnerProduct B hB (osBlockTranslate B hB hT a ha x) y =
      osInnerProduct B hB x (osBlockTranslate B hB hT a ha y) := by
  rw [osInnerProduct_osBlockTranslate_left B hB hT a ha x y]
  congr 1
  rcases osQuotientMk_surjective B hB y with ⟨g, rfl⟩
  simp only [osBlockTranslate_mk]
  congr 1
  ext z
  simp [coe_positiveTimeBlockTranslate, has]

/-- Pure Euclidean time displacement `(t, 0, 0, 0) ∈ ℝ⁴`. -/
def timeSpacetime (t : ℝ) : Spacetime :=
  (WithLp.equiv 2 (Fin 4 → ℝ)).symm (fun j => if (j : ℕ) = 0 then t else 0)

@[simp] theorem timeSpacetime_coord (t : ℝ) (j : Fin 4) :
    WithLp.equiv 2 (Fin 4 → ℝ) (timeSpacetime t) j =
      if (j : ℕ) = 0 then t else 0 := by
  unfold timeSpacetime
  rw [Equiv.apply_symm_apply]

@[simp] theorem spaceReflectSpacetime_timeSpacetime (t : ℝ) :
    spaceReflectSpacetime (timeSpacetime t) = timeSpacetime t := by
  apply (WithLp.equiv 2 (Fin 4 → ℝ)).injective
  funext j
  rw [spaceReflectSpacetime_coord, timeSpacetime_coord]
  split_ifs <;> ring

/-- **Quotient Euclidean time-translation semigroup `osTimeTranslate` on `OSPreHilbert B hB`**
for `t ≥ 0`. -/
def osTimeTranslate {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ)
    (hB : IsOSReflectionPositive B) (hT : IsBlockTranslateInvariant B)
    (t : ℝ) (ht : 0 ≤ t) :
    OSPreHilbert B hB →ₗ[ℝ] OSPreHilbert B hB :=
  osBlockTranslate B hB hT (timeSpacetime t) (by simpa [timeSpacetime_coord] using ht)

/-- **Symmetry of `osTimeTranslate` on `OSPreHilbert B hB`:** forward Euclidean time translation
is symmetric with respect to `osInnerProduct B hB`. -/
theorem osInnerProduct_osTimeTranslate_symm {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ)
    (hB : IsOSReflectionPositive B) (hT : IsBlockTranslateInvariant B)
    (t : ℝ) (ht : 0 ≤ t) (x y : OSPreHilbert B hB) :
    osInnerProduct B hB (osTimeTranslate B hB hT t ht x) y =
      osInnerProduct B hB x (osTimeTranslate B hB hT t ht y) :=
  osInnerProduct_osBlockTranslate_symm_of_spaceReflectSpacetime_eq B hB hT
    (timeSpacetime t) (by simpa [timeSpacetime_coord] using ht)
    (spaceReflectSpacetime_timeSpacetime t) x y

@[simp] theorem timeSpacetime_zero : timeSpacetime 0 = 0 := by
  apply (WithLp.equiv 2 (Fin 4 → ℝ)).injective
  funext j
  simp [timeSpacetime_coord]

theorem timeSpacetime_add (s t : ℝ) :
    timeSpacetime (s + t) = timeSpacetime s + timeSpacetime t := by
  apply (WithLp.equiv 2 (Fin 4 → ℝ)).injective
  funext j
  change WithLp.equiv 2 (Fin 4 → ℝ) (timeSpacetime (s + t)) j =
    WithLp.equiv 2 (Fin 4 → ℝ) (timeSpacetime s) j +
      WithLp.equiv 2 (Fin 4 → ℝ) (timeSpacetime t) j
  rw [timeSpacetime_coord, timeSpacetime_coord, timeSpacetime_coord]
  split_ifs <;> ring

theorem timeSpacetime_neg (t : ℝ) :
    timeSpacetime (-t) = -timeSpacetime t := by
  apply (WithLp.equiv 2 (Fin 4 → ℝ)).injective
  funext j
  change WithLp.equiv 2 (Fin 4 → ℝ) (timeSpacetime (-t)) j =
    -WithLp.equiv 2 (Fin 4 → ℝ) (timeSpacetime t) j
  rw [timeSpacetime_coord, timeSpacetime_coord]
  split_ifs <;> ring

@[simp] theorem timeReflectSpacetime_timeSpacetime (t : ℝ) :
    timeReflectSpacetime (timeSpacetime t) = timeSpacetime (-t) := by
  rw [← neg_inj, neg_timeReflectSpacetime_eq_spaceReflectSpacetime,
    spaceReflectSpacetime_timeSpacetime, ← timeSpacetime_neg, neg_neg]

/-- Congruence for `osBlockTranslate` across equal forward-time spacetime displacements and
proof-irrelevant non-negativity witnesses. -/
theorem osBlockTranslate_congr {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ)
    (hB : IsOSReflectionPositive B) (hT : IsBlockTranslateInvariant B)
    {a b : Spacetime} (hab : a = b)
    (ha : 0 ≤ WithLp.equiv 2 (Fin 4 → ℝ) a 0)
    (hb : 0 ≤ WithLp.equiv 2 (Fin 4 → ℝ) b 0) :
    osBlockTranslate B hB hT a ha = osBlockTranslate B hB hT b hb := by
  subst hab
  rfl

/-- Congruence for `osTimeTranslate` across equal Euclidean times `s = t` and proof-irrelevant
non-negativity witnesses `hs : 0 ≤ s`, `ht : 0 ≤ t`. -/
theorem osTimeTranslate_congr {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ)
    (hB : IsOSReflectionPositive B) (hT : IsBlockTranslateInvariant B)
    {s t : ℝ} (hst : s = t) (hs : 0 ≤ s) (ht : 0 ≤ t) :
    osTimeTranslate B hB hT s hs = osTimeTranslate B hB hT t ht := by
  subst hst
  rfl

@[simp] theorem osTimeTranslate_mk {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ)
    (hB : IsOSReflectionPositive B) (hT : IsBlockTranslateInvariant B)
    (t : ℝ) (ht : 0 ≤ t) (f : positiveTimeSubmodule n) :
    osTimeTranslate B hB hT t ht (osQuotientMk B hB f) =
      osQuotientMk B hB
        (positiveTimeBlockTranslate (timeSpacetime t)
          (by simpa [timeSpacetime_coord] using ht) f) :=
  rfl

@[simp] theorem osTimeTranslate_zero {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ)
    (hB : IsOSReflectionPositive B) (hT : IsBlockTranslateInvariant B)
    (h0 : 0 ≤ (0 : ℝ) := le_rfl) (x : OSPreHilbert B hB) :
    osTimeTranslate B hB hT 0 h0 x = x := by
  unfold osTimeTranslate
  rw [osBlockTranslate_congr B hB hT timeSpacetime_zero
    (by simp) (by simp)]
  exact osBlockTranslate_zero B hB hT (by simp) x

/-- **Semigroup composition law for `osTimeTranslate` on `OSPreHilbert B hB`:**
`T(s + t) x = T(s) (T(t) x)` for all `s, t ≥ 0`. -/
theorem osTimeTranslate_add {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ)
    (hB : IsOSReflectionPositive B) (hT : IsBlockTranslateInvariant B)
    (s t : ℝ) (hs : 0 ≤ s) (ht : 0 ≤ t)
    (hst : 0 ≤ s + t := add_nonneg hs ht) (x : OSPreHilbert B hB) :
    osTimeTranslate B hB hT (s + t) hst x =
      osTimeTranslate B hB hT s hs (osTimeTranslate B hB hT t ht x) := by
  unfold osTimeTranslate
  rw [osBlockTranslate_congr B hB hT (timeSpacetime_add s t)
    (by simpa [timeSpacetime_coord] using hst)
    (time_nonneg_add (by simpa [timeSpacetime_coord] using hs)
      (by simpa [timeSpacetime_coord] using ht))]
  exact osBlockTranslate_add B hB hT (timeSpacetime s) (timeSpacetime t)
    (by simpa [timeSpacetime_coord] using hs)
    (by simpa [timeSpacetime_coord] using ht)
    (time_nonneg_add (by simpa [timeSpacetime_coord] using hs)
      (by simpa [timeSpacetime_coord] using ht)) x

theorem osTimeTranslate_mul_eq_add {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ)
    (hB : IsOSReflectionPositive B) (hT : IsBlockTranslateInvariant B)
    (s t : ℝ) (hs : 0 ≤ s) (ht : 0 ≤ t)
    (hst : 0 ≤ s + t := add_nonneg hs ht) :
    osTimeTranslate B hB hT s hs * osTimeTranslate B hB hT t ht =
      osTimeTranslate B hB hT (s + t) hst :=
  LinearMap.ext fun x => (osTimeTranslate_add B hB hT s t hs ht hst x).symm

theorem osTimeTranslate_comm {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ)
    (hB : IsOSReflectionPositive B) (hT : IsBlockTranslateInvariant B)
    (s t : ℝ) (hs : 0 ≤ s) (ht : 0 ≤ t) (x : OSPreHilbert B hB) :
    osTimeTranslate B hB hT s hs (osTimeTranslate B hB hT t ht x) =
      osTimeTranslate B hB hT t ht (osTimeTranslate B hB hT s hs x) := by
  rw [← osTimeTranslate_add B hB hT s t hs ht (add_nonneg hs ht) x,
    ← osTimeTranslate_add B hB hT t s ht hs (add_nonneg ht hs) x,
    osTimeTranslate_congr B hB hT (add_comm s t) (add_nonneg hs ht) (add_nonneg ht hs)]

theorem osInnerProduct_osTimeTranslate_add {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ)
    (hB : IsOSReflectionPositive B) (hT : IsBlockTranslateInvariant B)
    (s t : ℝ) (hs : 0 ≤ s) (ht : 0 ≤ t)
    (hst : 0 ≤ s + t := add_nonneg hs ht) (x y : OSPreHilbert B hB) :
    osInnerProduct B hB x (osTimeTranslate B hB hT (s + t) hst y) =
      osInnerProduct B hB (osTimeTranslate B hB hT s hs x)
        (osTimeTranslate B hB hT t ht y) := by
  rw [osTimeTranslate_add B hB hT s t hs ht hst y,
    ← osInnerProduct_osTimeTranslate_symm B hB hT s hs x]

/-- **Half-step square-root factorization of `osTimeTranslate` on `OSPreHilbert B hB`:**
`⟪x, T(t) x⟫_OS = ⟪T(t/2) x, T(t/2) x⟫_OS` for every `t ≥ 0`. -/
theorem osInnerProduct_osTimeTranslate_self_eq_half {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ)
    (hB : IsOSReflectionPositive B) (hT : IsBlockTranslateInvariant B)
    (t : ℝ) (ht : 0 ≤ t) (x : OSPreHilbert B hB) :
    osInnerProduct B hB x (osTimeTranslate B hB hT t ht x) =
      osInnerProduct B hB
        (osTimeTranslate B hB hT (t / 2) (by linarith) x)
        (osTimeTranslate B hB hT (t / 2) (by linarith) x) := by
  have hhalf : 0 ≤ t / 2 := by linarith
  rw [← osInnerProduct_osTimeTranslate_add B hB hT (t / 2) (t / 2) hhalf hhalf
    (add_nonneg hhalf hhalf) x x,
    osTimeTranslate_congr B hB hT (add_halves t) (add_nonneg hhalf hhalf) ht]

/-- **Positivity of the Euclidean time-translation semigroup `osTimeTranslate`:**
`0 ≤ ⟪x, T(t) x⟫_OS` for every `t ≥ 0` and `x ∈ OSPreHilbert B hB`. -/
theorem osInnerProduct_osTimeTranslate_self_nonneg {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ)
    (hB : IsOSReflectionPositive B) (hT : IsBlockTranslateInvariant B)
    (t : ℝ) (ht : 0 ≤ t) (x : OSPreHilbert B hB) :
    0 ≤ osInnerProduct B hB x (osTimeTranslate B hB hT t ht x) := by
  rw [osInnerProduct_osTimeTranslate_self_eq_half B hB hT t ht x]
  exact osInnerProduct_self_nonneg B hB _

/-- **Additive OS semigroup Cauchy–Schwarz log-convexity:** for all `s, t ≥ 0`,
`⟪x, T(s + t) x⟫_OS ^ 2 ≤ ⟪x, T(2 * s) x⟫_OS * ⟪x, T(2 * t) x⟫_OS`. -/
theorem osInnerProduct_osTimeTranslate_add_self_sq_le {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ)
    (hB : IsOSReflectionPositive B) (hT : IsBlockTranslateInvariant B)
    (s t : ℝ) (hs : 0 ≤ s) (ht : 0 ≤ t)
    (hst : 0 ≤ s + t := add_nonneg hs ht)
    (h2s : 0 ≤ 2 * s := by linarith) (h2t : 0 ≤ 2 * t := by linarith)
    (x : OSPreHilbert B hB) :
    osInnerProduct B hB x (osTimeTranslate B hB hT (s + t) hst x) ^ 2 ≤
      osInnerProduct B hB x (osTimeTranslate B hB hT (2 * s) h2s x) *
        osInnerProduct B hB x (osTimeTranslate B hB hT (2 * t) h2t x) := by
  rw [osInnerProduct_osTimeTranslate_add B hB hT s t hs ht hst x x]
  have hcs := osInnerProduct_cauchy_schwarz B hB
    (osTimeTranslate B hB hT s hs x) (osTimeTranslate B hB hT t ht x)
  have hs2 : osInnerProduct B hB (osTimeTranslate B hB hT s hs x)
      (osTimeTranslate B hB hT s hs x) =
      osInnerProduct B hB x (osTimeTranslate B hB hT (2 * s) h2s x) := by
    rw [← osInnerProduct_osTimeTranslate_add B hB hT s s hs hs (add_nonneg hs hs) x x,
      osTimeTranslate_congr B hB hT (by ring : s + s = 2 * s) (add_nonneg hs hs) h2s]
  have ht2 : osInnerProduct B hB (osTimeTranslate B hB hT t ht x)
      (osTimeTranslate B hB hT t ht x) =
      osInnerProduct B hB x (osTimeTranslate B hB hT (2 * t) h2t x) := by
    rw [← osInnerProduct_osTimeTranslate_add B hB hT t t ht ht (add_nonneg ht ht) x x,
      osTimeTranslate_congr B hB hT (by ring : t + t = 2 * t) (add_nonneg ht ht) h2t]
  rwa [hs2, ht2] at hcs

/-- **OS semigroup Cauchy–Schwarz log-convexity:** for every `t ≥ 0` and `x ∈ OSPreHilbert B hB`,
`⟪x, T(t) x⟫_OS ^ 2 ≤ ⟪x, x⟫_OS * ⟪x, T(2 * t) x⟫_OS`. -/
theorem osInnerProduct_osTimeTranslate_self_sq_le {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ)
    (hB : IsOSReflectionPositive B) (hT : IsBlockTranslateInvariant B)
    (t : ℝ) (ht : 0 ≤ t) (h2t : 0 ≤ 2 * t := by linarith)
    (x : OSPreHilbert B hB) :
    osInnerProduct B hB x (osTimeTranslate B hB hT t ht x) ^ 2 ≤
      osInnerProduct B hB x x *
        osInnerProduct B hB x (osTimeTranslate B hB hT (2 * t) h2t x) := by
  have h := osInnerProduct_osTimeTranslate_add_self_sq_le B hB hT 0 t le_rfl ht
    (by linarith) (by linarith) h2t x
  rw [osTimeTranslate_congr B hB hT (zero_add t) (by linarith) ht,
    osTimeTranslate_congr B hB hT (mul_zero 2) (by linarith) le_rfl,
    osTimeTranslate_zero B hB hT le_rfl x] at h
  exact h

/-- **Dyadic kernel halving for `osTimeTranslate`:** if `T(2t) x = 0` in `OSPreHilbert B hB`,
then `T(t) x = 0`. -/
theorem osTimeTranslate_eq_zero_of_two_mul_eq_zero {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ)
    (hB : IsOSReflectionPositive B) (hT : IsBlockTranslateInvariant B)
    (t : ℝ) (ht : 0 ≤ t) (h2t : 0 ≤ 2 * t := by linarith)
    {x : OSPreHilbert B hB}
    (h : osTimeTranslate B hB hT (2 * t) h2t x = 0) :
    osTimeTranslate B hB hT t ht x = 0 := by
  rw [← osInnerProduct_self_eq_zero_iff B hB]
  rw [← osInnerProduct_osTimeTranslate_add B hB hT t t ht ht (add_nonneg ht ht) x x,
    osTimeTranslate_congr B hB hT (by ring : t + t = 2 * t) (add_nonneg ht ht) h2t,
    h, map_zero]

/-- **Natural-number power identity:** the `k`-th operator power of the Euclidean time translation
`osTimeTranslate B hB hT a ha` equals translation by `k * a` (the semigroup law). -/
theorem osTimeTranslate_pow {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ)
    (hB : IsOSReflectionPositive B) (hT : IsBlockTranslateInvariant B)
    (a : ℝ) (ha : 0 ≤ a) (k : ℕ) :
    osTimeTranslate B hB hT a ha ^ k =
      osTimeTranslate B hB hT ((k : ℝ) * a) (mul_nonneg (Nat.cast_nonneg k) ha) := by
  induction k with
  | zero =>
    exact LinearMap.ext fun x => by simp [osTimeTranslate_zero]
  | succ k ih =>
    rw [pow_succ', ih, osTimeTranslate_mul_eq_add]
    exact osTimeTranslate_congr B hB hT (by push_cast; ring) _ _

theorem osInnerProduct_osTimeTranslate_pow_symm {n : ℕ} (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ)
    (hB : IsOSReflectionPositive B) (hT : IsBlockTranslateInvariant B)
    (a : ℝ) (ha : 0 ≤ a) (k : ℕ) (x y : OSPreHilbert B hB) :
    osInnerProduct B hB ((osTimeTranslate B hB hT a ha ^ k) x) y =
      osInnerProduct B hB x ((osTimeTranslate B hB hT a ha ^ k) y) := by
  rw [osTimeTranslate_pow B hB hT a ha k]
  exact osInnerProduct_osTimeTranslate_symm B hB hT ((k : ℝ) * a)
    (mul_nonneg (Nat.cast_nonneg k) ha) x y

theorem osInnerProduct_osTimeTranslate_pow_self_nonneg {n : ℕ}
    (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ) (hB : IsOSReflectionPositive B)
    (hT : IsBlockTranslateInvariant B) (a : ℝ) (ha : 0 ≤ a) (k : ℕ)
    (x : OSPreHilbert B hB) :
    0 ≤ osInnerProduct B hB x ((osTimeTranslate B hB hT a ha ^ k) x) := by
  rw [osTimeTranslate_pow B hB hT a ha k]
  exact osInnerProduct_osTimeTranslate_self_nonneg B hB hT ((k : ℝ) * a)
    (mul_nonneg (Nat.cast_nonneg k) ha) x

/-- **Natural-number power OS log-convexity (additive steps `j + k`):**
for any step `a ≥ 0` (including `a = 0`) and `j, k : ℕ`,
`⟪x, T(a)^(j+k) x⟫_OS ^ 2 ≤ ⟪x, T(a)^(2j) x⟫_OS * ⟪x, T(a)^(2k) x⟫_OS`.
The inequality has the same shape as `re_inner_transfer_pow_add_self_sq_le` in
`WilsonTransferL2SquareRoot.lean`; there is no formal link between the two settings. -/
theorem osInnerProduct_osTimeTranslate_pow_add_self_sq_le {n : ℕ}
    (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ) (hB : IsOSReflectionPositive B)
    (hT : IsBlockTranslateInvariant B) (a : ℝ) (ha : 0 ≤ a) (j k : ℕ)
    (x : OSPreHilbert B hB) :
    osInnerProduct B hB x ((osTimeTranslate B hB hT a ha ^ (j + k)) x) ^ 2 ≤
      osInnerProduct B hB x ((osTimeTranslate B hB hT a ha ^ (2 * j)) x) *
        osInnerProduct B hB x ((osTimeTranslate B hB hT a ha ^ (2 * k)) x) := by
  rw [osTimeTranslate_pow B hB hT a ha (j + k),
    osTimeTranslate_pow B hB hT a ha (2 * j),
    osTimeTranslate_pow B hB hT a ha (2 * k)]
  have hj : 0 ≤ (j : ℝ) * a := mul_nonneg (Nat.cast_nonneg j) ha
  have hk : 0 ≤ (k : ℝ) * a := mul_nonneg (Nat.cast_nonneg k) ha
  have h := osInnerProduct_osTimeTranslate_add_self_sq_le B hB hT
    ((j : ℝ) * a) ((k : ℝ) * a) hj hk (add_nonneg hj hk) (by linarith) (by linarith) x
  rw [osTimeTranslate_congr B hB hT
    (by push_cast; ring : (j : ℝ) * a + (k : ℝ) * a = ((j + k : ℕ) : ℝ) * a)
    (add_nonneg hj hk) (mul_nonneg (Nat.cast_nonneg (j + k)) ha),
    osTimeTranslate_congr B hB hT
    (by push_cast; ring : 2 * ((j : ℝ) * a) = ((2 * j : ℕ) : ℝ) * a)
    (by linarith) (mul_nonneg (Nat.cast_nonneg (2 * j)) ha),
    osTimeTranslate_congr B hB hT
    (by push_cast; ring : 2 * ((k : ℝ) * a) = ((2 * k : ℕ) : ℝ) * a)
    (by linarith) (mul_nonneg (Nat.cast_nonneg (2 * k)) ha)] at h
  exact h

/-- **Three-step consecutive OS log-convexity on `OSPreHilbert B hB`:** for any step `a ≥ 0`
(including `a = 0`), `⟪x, T(a)^(k+1) x⟫_OS ^ 2 ≤ ⟪x, T(a)^k x⟫_OS * ⟪x, T(a)^(k+2) x⟫_OS`.
Same inequality shape as `re_inner_transfer_pow_succ_self_sq_le` in
`WilsonTransferL2SquareRoot.lean`; there is no formal link between the two settings. -/
theorem osInnerProduct_osTimeTranslate_pow_succ_self_sq_le {n : ℕ}
    (B : Test n →ₗ[ℝ] Test n →ₗ[ℝ] ℝ) (hB : IsOSReflectionPositive B)
    (hT : IsBlockTranslateInvariant B) (a : ℝ) (ha : 0 ≤ a) (k : ℕ)
    (x : OSPreHilbert B hB) :
    osInnerProduct B hB x ((osTimeTranslate B hB hT a ha ^ (k + 1)) x) ^ 2 ≤
      osInnerProduct B hB x ((osTimeTranslate B hB hT a ha ^ k) x) *
        osInnerProduct B hB x ((osTimeTranslate B hB hT a ha ^ (k + 2)) x) := by
  rw [osTimeTranslate_pow B hB hT a ha (k + 1),
    osTimeTranslate_pow B hB hT a ha k,
    osTimeTranslate_pow B hB hT a ha (k + 2)]
  have hs : 0 ≤ (k : ℝ) * (a / 2) := mul_nonneg (Nat.cast_nonneg k) (by linarith)
  have ht : 0 ≤ ((k + 2 : ℕ) : ℝ) * (a / 2) := mul_nonneg (Nat.cast_nonneg (k + 2)) (by linarith)
  have h := osInnerProduct_osTimeTranslate_add_self_sq_le B hB hT
    ((k : ℝ) * (a / 2)) (((k + 2 : ℕ) : ℝ) * (a / 2)) hs ht
    (add_nonneg hs ht) (by linarith) (by linarith) x
  rw [osTimeTranslate_congr B hB hT
    (by push_cast; ring : (k : ℝ) * (a / 2) + ((k + 2 : ℕ) : ℝ) * (a / 2) = ((k + 1 : ℕ) : ℝ) * a)
    (add_nonneg hs ht) (mul_nonneg (Nat.cast_nonneg (k + 1)) ha),
    osTimeTranslate_congr B hB hT
    (by ring : 2 * ((k : ℝ) * (a / 2)) = (k : ℝ) * a)
    (by linarith) (mul_nonneg (Nat.cast_nonneg k) ha),
    osTimeTranslate_congr B hB hT
    (by ring : 2 * (((k + 2 : ℕ) : ℝ) * (a / 2)) = ((k + 2 : ℕ) : ℝ) * a)
    (by linarith) (mul_nonneg (Nat.cast_nonneg (k + 2)) ha)] at h
  exact h

/-- The factorized reflection-positive pairing `reflectedProductForm (integral n)` is invariant
under all block spacetime translations `blockTranslate a`. -/
theorem isBlockTranslateInvariant_reflectedProductForm_integral (n : ℕ) :
    IsBlockTranslateInvariant (reflectedProductForm (integral n)) := by
  intro a f g
  simp only [reflectedProductForm_apply, timeReflect_blockTranslate, integral_blockTranslate]

/-- Any functional `L : Functional n` invariant under `spaceReflect` induces a spatial-parity
invariant factorized pairing `reflectedProductForm L`. -/
theorem isSpaceReflectInvariant_reflectedProductForm {n : ℕ} {L : Functional n}
    (hL : ∀ f : Test n, L (spaceReflect f) = L f) :
    IsSpaceReflectInvariant (reflectedProductForm L) := by
  intro f g
  simp [reflectedProductForm_apply, timeReflect_spaceReflect, hL]

/-- Any functional `L : Functional n` invariant under argument permutations `permute σ` induces a
permutation-invariant factorized pairing `reflectedProductForm L`. -/
theorem isPermuteInvariant_reflectedProductForm {n : ℕ} {L : Functional n}
    (hL : ∀ (σ : Equiv.Perm (Fin n)) (f : Test n), L (permute σ f) = L f) :
    IsPermuteInvariant (reflectedProductForm L) := by
  intro σ f g
  simp [reflectedProductForm_apply, timeReflect_permute, hL]

example : integral 1 (unitBump 1) = 1 := integral_unitBump 1
example : integral 2 ≠ 0 := integral_ne_zero 2
example (f : Test 2) : timeReflect (timeReflect f) = f := timeReflect_involutive f
example (f : Test 2) : spaceReflect (spaceReflect f) = f := spaceReflect_involutive f
example (f : Test 2) : timeReflect (spaceReflect f) = spaceReflect (timeReflect f) :=
  timeReflect_spaceReflect f
example (f : Test 2) : permute (Equiv.swap (0 : Fin 2) 1) (permute (Equiv.swap 0 1) f) = f := by
  simpa using permute_symm_apply (Equiv.swap (0 : Fin 2) 1) f
example : (0 : Test 2) ∈ positiveTimeSubmodule 2 := (positiveTimeSubmodule 2).zero_mem
example : (0 : Test 2) ∈ negativeTimeSubmodule 2 := (negativeTimeSubmodule 2).zero_mem
example (a : Spacetime) (f : Test 2) :
    timeReflect (blockTranslate a f) = blockTranslate (timeReflectSpacetime a) (timeReflect f) :=
  timeReflect_blockTranslate a f
example (a : Spacetime) (f : Test 2) :
    spaceReflect (blockTranslate a f) =
      blockTranslate (spaceReflectSpacetime a) (spaceReflect f) :=
  spaceReflect_blockTranslate a f
example : IsOSReflectionPositive (reflectedProductForm (integral 2)) :=
  isOSReflectionPositive_reflectedProductForm (integral 2)
example : reflectedProductForm (integral 2) ≠ 0 :=
  reflectedProductForm_integral_ne_zero 2
example : Nontrivial (OSPreHilbert (reflectedProductForm (integral 0))
    (isOSReflectionPositive_reflectedProductForm (integral 0))) :=
  osPreHilbert_reflectedProductForm_integral_zero_nontrivial
example (f : positiveTimeSubmodule 2) :
    positiveTimeSpaceReflect (positiveTimeSpaceReflect f) = f :=
  positiveTimeSpaceReflect_involutive f
example (f : positiveTimeSubmodule 2) :
    positiveTimePermute (1 : Equiv.Perm (Fin 2)) f = f :=
  positiveTimePermute_one f
example : IsBlockTranslateInvariant (reflectedProductForm (integral 2)) :=
  isBlockTranslateInvariant_reflectedProductForm_integral 2
example (t : ℝ) (ht : 0 ≤ t)
    (x : OSPreHilbert (reflectedProductForm (integral 2))
      (isOSReflectionPositive_reflectedProductForm (integral 2))) :
    0 ≤ osInnerProduct (reflectedProductForm (integral 2))
      (isOSReflectionPositive_reflectedProductForm (integral 2)) x
      (osTimeTranslate (reflectedProductForm (integral 2))
        (isOSReflectionPositive_reflectedProductForm (integral 2))
        (isBlockTranslateInvariant_reflectedProductForm_integral 2) t ht x) :=
  osInnerProduct_osTimeTranslate_self_nonneg _ _ _ t ht x

#check Functional
#check integral_translate
#check antiderivative_not_schwartz
#check blockTranslate_inverse
#check unitBump_not_blockCoboundary
#check timeReflect_involutive
#check spaceReflect_involutive
#check permute_symm_apply
#check positiveTimeSubmodule
#check SupportedInPositiveTime.permute
#check SupportedInPositiveTime.blockTranslate_of_time_nonneg
#check timeReflect_blockTranslate
#check timeReflect_permute
#check permute_blockTranslate
#check negativeTimeSubmodule
#check supportedInNegativeTime_timeReflect_iff
#check SupportedInNegativeTime.blockTranslate_of_time_nonpos
#check spaceReflect_blockTranslate
#check spaceReflect_permute
#check timeReflect_spaceReflect
#check supportedInPositiveTime_spaceReflect_iff
#check supportedInNegativeTime_spaceReflect_iff
#check reflectionPairing
#check positiveTimeReflectionPairing
#check IsOSReflectionPositive
#check IsOSReflectionPositive.cauchy_schwarz
#check osNullSubmodule
#check mem_osNullSubmodule_iff_forall_orthog
#check OSPreHilbert
#check isOSReflectionPositive_reflectedProductForm
#check reflectedProductForm_integral_ne_zero
#check osQuotientMk
#check osInnerProduct
#check osInnerProduct_cauchy_schwarz
#check osInnerProduct_self_eq_zero_iff
#check osInnerProduct_self_pos_iff
#check osPreHilbert_reflectedProductForm_integral_zero_nontrivial
#check positiveTimeSpaceReflect
#check positiveTimePermute
#check osSpaceReflect
#check osPermute
#check osInnerProduct_osSpaceReflect
#check osInnerProduct_osPermute
#check osBlockTranslate
#check osTimeTranslate
#check osInnerProduct_osTimeTranslate_symm
#check osTimeTranslate_add
#check osInnerProduct_osTimeTranslate_self_nonneg
#check osInnerProduct_osTimeTranslate_self_sq_le
#check osInnerProduct_osTimeTranslate_pow_succ_self_sq_le
#check isBlockTranslateInvariant_reflectedProductForm_integral
assert_pure_kernel translate_continuous
assert_pure_kernel translate_inverse
assert_pure_kernel integral_translate
assert_pure_kernel integral_unitBump
assert_pure_kernel integral_ne_zero
assert_pure_kernel unitBump_not_coboundary
assert_pure_kernel antiderivative_not_schwartz
assert_pure_kernel blockDisp_zero
assert_pure_kernel blockDisp_neg
assert_pure_kernel blockDisp_add
assert_pure_kernel blockTranslate_zero
assert_pure_kernel blockTranslate_inverse
assert_pure_kernel integral_blockTranslate
assert_pure_kernel unitBump_not_blockCoboundary
assert_pure_kernel timeReflectConfig_involutive
assert_pure_kernel timeReflect_involutive
assert_pure_kernel blockPermConfig_one
assert_pure_kernel blockPermConfig_symm_apply
assert_pure_kernel permute_one
assert_pure_kernel permute_symm_apply
assert_pure_kernel positiveTimeSubmodule
assert_pure_kernel SupportedInPositiveTime.permute
assert_pure_kernel SupportedInPositiveTime.blockTranslate_of_time_nonneg
assert_pure_kernel timeReflectSpacetime
assert_pure_kernel timeReflectSpacetime_involutive
assert_pure_kernel timeReflectSpacetime_zero
assert_pure_kernel timeReflectSpacetime_neg
assert_pure_kernel timeReflectConfig_sub
assert_pure_kernel timeReflectConfig_blockDisp
assert_pure_kernel timeReflect_blockTranslate
assert_pure_kernel timeReflectConfig_blockPermConfig
assert_pure_kernel timeReflect_permute
assert_pure_kernel blockPermConfig_sub
assert_pure_kernel blockPermConfig_blockDisp
assert_pure_kernel permute_blockTranslate
assert_pure_kernel negativeTimeSubmodule
assert_pure_kernel SupportedInPositiveTime.timeReflect
assert_pure_kernel SupportedInNegativeTime.timeReflect
assert_pure_kernel supportedInNegativeTime_timeReflect_iff
assert_pure_kernel SupportedInNegativeTime.blockTranslate_of_time_nonpos
assert_pure_kernel spaceReflectSpacetime
assert_pure_kernel spaceReflectSpacetime_involutive
assert_pure_kernel spaceReflectSpacetime_zero
assert_pure_kernel spaceReflectSpacetime_neg
assert_pure_kernel timeReflectSpacetime_spaceReflectSpacetime
assert_pure_kernel spaceReflectSpacetime_timeReflectSpacetime
assert_pure_kernel spaceReflectConfig
assert_pure_kernel spaceReflectConfig_involutive
assert_pure_kernel spaceReflect
assert_pure_kernel spaceReflect_involutive
assert_pure_kernel spaceReflectConfig_sub
assert_pure_kernel spaceReflectConfig_blockDisp
assert_pure_kernel spaceReflect_blockTranslate
assert_pure_kernel spaceReflectConfig_blockPermConfig
assert_pure_kernel spaceReflect_permute
assert_pure_kernel timeReflectConfig_spaceReflectConfig
assert_pure_kernel spaceReflectConfig_timeReflectConfig
assert_pure_kernel timeReflect_spaceReflect
assert_pure_kernel SupportedInPositiveTime.spaceReflect
assert_pure_kernel supportedInPositiveTime_spaceReflect_iff
assert_pure_kernel SupportedInNegativeTime.spaceReflect
assert_pure_kernel supportedInNegativeTime_spaceReflect_iff
assert_pure_kernel reflectionPairing
assert_pure_kernel reflectionPairing_apply
assert_pure_kernel reflectionPairing_involutive
assert_pure_kernel positiveTimeReflectionPairing
assert_pure_kernel positiveTimeReflectionPairing_apply
assert_pure_kernel timeReflect_coe_mem_negativeTimeSubmodule
assert_pure_kernel IsOSReflectionPositive
assert_pure_kernel IsOSReflectionPositive.pairing_symm
assert_pure_kernel IsOSReflectionPositive.pairing_self_nonneg
assert_pure_kernel IsOSReflectionPositive.pairing_add_self
assert_pure_kernel IsOSReflectionPositive.pairing_sub_self
assert_pure_kernel IsOSReflectionPositive.pairing_smul_add_smul_self
assert_pure_kernel IsOSReflectionPositive.pairing_smul_add_smul_self_nonneg
assert_pure_kernel IsOSReflectionPositive.cauchy_schwarz
assert_pure_kernel IsOSReflectionPositive.apply_eq_zero_of_self_eq_zero
assert_pure_kernel IsOSReflectionPositive.self_add_eq_zero
assert_pure_kernel IsOSReflectionPositive.self_smul_eq_zero
assert_pure_kernel osNullSubmodule
assert_pure_kernel mem_osNullSubmodule_iff
assert_pure_kernel mem_osNullSubmodule_iff_forall_orthog
assert_pure_kernel OSPreHilbert
assert_pure_kernel reflectedProductForm
assert_pure_kernel reflectedProductForm_apply
assert_pure_kernel reflectionPairing_reflectedProductForm_apply
assert_pure_kernel isOSReflectionPositive_reflectedProductForm
assert_pure_kernel reflectionPairing_reflectedProductForm_integral_unitBump
assert_pure_kernel reflectedProductForm_integral_ne_zero
assert_pure_kernel osQuotientMk
assert_pure_kernel osQuotientMk_surjective
assert_pure_kernel osQuotientMk_eq_zero_iff
assert_pure_kernel osQuotientMk_eq_iff
assert_pure_kernel osNullSubmodule_le_ker_right
assert_pure_kernel osInnerProductAux
assert_pure_kernel osInnerProductAux_apply_mk
assert_pure_kernel osNullSubmodule_le_ker_osInnerProductAux
assert_pure_kernel osInnerProduct
assert_pure_kernel osInnerProduct_mk_mk
assert_pure_kernel osInnerProduct_symm
assert_pure_kernel osInnerProduct_self_nonneg
assert_pure_kernel osInnerProduct_cauchy_schwarz
assert_pure_kernel osInnerProduct_self_eq_zero_iff
assert_pure_kernel osInnerProduct_self_pos_iff
assert_pure_kernel osInnerProduct_eq_zero_of_forall_right
assert_pure_kernel positiveTimeReflectionPairing_reflectedProductForm_apply
assert_pure_kernel osQuotientMk_reflectedProductForm_eq_zero_iff
assert_pure_kernel supportedInPositiveTime_of_zero
assert_pure_kernel zeroPointUnitBump
assert_pure_kernel osInnerProduct_zeroPointUnitBump_self
assert_pure_kernel osQuotientMk_zeroPointUnitBump_ne_zero
assert_pure_kernel osPreHilbert_reflectedProductForm_integral_zero_nontrivial
assert_pure_kernel positiveTimeSpaceReflect
assert_pure_kernel coe_positiveTimeSpaceReflect
assert_pure_kernel positiveTimeSpaceReflect_involutive
assert_pure_kernel positiveTimePermute
assert_pure_kernel coe_positiveTimePermute
assert_pure_kernel positiveTimePermute_one
assert_pure_kernel positiveTimePermute_symm_apply
assert_pure_kernel positiveTimeSpaceReflect_positiveTimePermute
assert_pure_kernel IsSpaceReflectInvariant
assert_pure_kernel IsPermuteInvariant
assert_pure_kernel positiveTimeReflectionPairing_spaceReflect
assert_pure_kernel positiveTimeReflectionPairing_permute
assert_pure_kernel osNullSubmodule_le_comap_positiveTimeSpaceReflect
assert_pure_kernel osNullSubmodule_le_comap_positiveTimePermute
assert_pure_kernel osSpaceReflect
assert_pure_kernel osSpaceReflect_mk
assert_pure_kernel osSpaceReflect_involutive
assert_pure_kernel osPermute
assert_pure_kernel osPermute_mk
assert_pure_kernel osPermute_one
assert_pure_kernel osPermute_symm_apply
assert_pure_kernel osSpaceReflect_osPermute
assert_pure_kernel osInnerProduct_osSpaceReflect
assert_pure_kernel osInnerProduct_osPermute
assert_pure_kernel blockTranslate_add
assert_pure_kernel positiveTimeBlockTranslate
assert_pure_kernel coe_positiveTimeBlockTranslate
assert_pure_kernel positiveTimeBlockTranslate_zero
assert_pure_kernel positiveTimeBlockTranslate_add
assert_pure_kernel time_nonneg_add
assert_pure_kernel time_nonneg_spaceReflectSpacetime
assert_pure_kernel neg_timeReflectSpacetime_eq_spaceReflectSpacetime
assert_pure_kernel IsBlockTranslateInvariant
assert_pure_kernel IsBlockTranslateInvariant.apply_left
assert_pure_kernel positiveTimeReflectionPairing_blockTranslate
assert_pure_kernel osNullSubmodule_le_comap_positiveTimeBlockTranslate
assert_pure_kernel osBlockTranslate
assert_pure_kernel osBlockTranslate_mk
assert_pure_kernel osBlockTranslate_zero
assert_pure_kernel osBlockTranslate_add
assert_pure_kernel osInnerProduct_osBlockTranslate_left
assert_pure_kernel osInnerProduct_osBlockTranslate_symm_of_spaceReflectSpacetime_eq
assert_pure_kernel timeSpacetime
assert_pure_kernel timeSpacetime_coord
assert_pure_kernel spaceReflectSpacetime_timeSpacetime
assert_pure_kernel osTimeTranslate
assert_pure_kernel osInnerProduct_osTimeTranslate_symm
assert_pure_kernel timeSpacetime_zero
assert_pure_kernel timeSpacetime_add
assert_pure_kernel timeSpacetime_neg
assert_pure_kernel timeReflectSpacetime_timeSpacetime
assert_pure_kernel osBlockTranslate_congr
assert_pure_kernel osTimeTranslate_congr
assert_pure_kernel osTimeTranslate_mk
assert_pure_kernel osTimeTranslate_zero
assert_pure_kernel osTimeTranslate_add
assert_pure_kernel osTimeTranslate_mul_eq_add
assert_pure_kernel osTimeTranslate_comm
assert_pure_kernel osInnerProduct_osTimeTranslate_add
assert_pure_kernel osInnerProduct_osTimeTranslate_self_eq_half
assert_pure_kernel osInnerProduct_osTimeTranslate_self_nonneg
assert_pure_kernel osInnerProduct_osTimeTranslate_add_self_sq_le
assert_pure_kernel osInnerProduct_osTimeTranslate_self_sq_le
assert_pure_kernel osTimeTranslate_eq_zero_of_two_mul_eq_zero
assert_pure_kernel osTimeTranslate_pow
assert_pure_kernel osInnerProduct_osTimeTranslate_pow_symm
assert_pure_kernel osInnerProduct_osTimeTranslate_pow_self_nonneg
assert_pure_kernel osInnerProduct_osTimeTranslate_pow_add_self_sq_le
assert_pure_kernel osInnerProduct_osTimeTranslate_pow_succ_self_sq_le
assert_pure_kernel isBlockTranslateInvariant_reflectedProductForm_integral
assert_pure_kernel isSpaceReflectInvariant_reflectedProductForm
assert_pure_kernel isPermuteInvariant_reflectedProductForm
end PhysProof.OSSchwartz
