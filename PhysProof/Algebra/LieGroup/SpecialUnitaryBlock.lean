/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import Mathlib.LinearAlgebra.UnitaryGroup
import Mathlib.Topology.Instances.Matrix
import Mathlib.Analysis.Complex.Basic
import PhysProof.Util.AssertPureKernel

/-!
# The first-column stabilizer in the native special unitary group

The embedding `B ↦ diag(1, B)` identifies `SU(n)` with the subgroup of `SU(n+1)`
fixing the first coordinate vector. The inverse is the lower principal block.
Both maps are continuous for the matrix entry topology. No in-house matrix Lie
group definition or physical axiom enters this construction.
-/

noncomputable section

namespace PhysProof.SpecialUnitaryBlock

open Matrix

/-- Mathlib's native special unitary matrix group. -/
abbrev SU (n : ℕ) := ↥(Matrix.specialUnitaryGroup (Fin n) ℂ)

/-- Matrix multiplication is continuous on the native subtype. -/
instance instContinuousMul (n : ℕ) : ContinuousMul (SU n) where
  continuous_mul :=
    Continuous.subtype_mk
      ((continuous_subtype_val.comp continuous_fst).matrix_mul
        (continuous_subtype_val.comp continuous_snd)) _

/-- Inversion is conjugate transpose, hence continuous entrywise. -/
instance instContinuousInv (n : ℕ) : ContinuousInv (SU n) where
  continuous_inv :=
    Continuous.subtype_mk continuous_subtype_val.matrix_conjTranspose _

/-- The native special unitary group with its matrix entry topology. -/
instance instIsTopologicalGroup (n : ℕ) : IsTopologicalGroup (SU n) := {}

/-- Adjoin a leading diagonal entry `1`, with zero off-diagonal blocks. -/
def block {n : ℕ} (B : Matrix (Fin n) (Fin n) ℂ) :
    Matrix (Fin (n + 1)) (Fin (n + 1)) ℂ :=
  Fin.cases (Fin.cases 1 (fun _ => 0)) (fun i => Fin.cases 0 (B i))

@[simp] theorem block_zero_zero {n : ℕ} (B : Matrix (Fin n) (Fin n) ℂ) :
    block B 0 0 = 1 := rfl
@[simp] theorem block_zero_succ {n : ℕ} (B : Matrix (Fin n) (Fin n) ℂ) (j : Fin n) :
    block B 0 j.succ = 0 := rfl
@[simp] theorem block_succ_zero {n : ℕ} (B : Matrix (Fin n) (Fin n) ℂ) (i : Fin n) :
    block B i.succ 0 = 0 := rfl
@[simp] theorem block_succ_succ {n : ℕ} (B : Matrix (Fin n) (Fin n) ℂ) (i j : Fin n) :
    block B i.succ j.succ = B i j := rfl

@[simp] theorem block_one (n : ℕ) : block (1 : Matrix (Fin n) (Fin n) ℂ) = 1 := by
  ext i j
  refine Fin.cases ?_ (fun i => ?_) i <;>
    refine Fin.cases ?_ (fun j => ?_) j <;> simp [Matrix.one_apply, eq_comm]

theorem block_mul {n : ℕ} (A B : Matrix (Fin n) (Fin n) ℂ) :
    block (A * B) = block A * block B := by
  ext i j
  refine Fin.cases ?_ (fun i => ?_) i <;>
    refine Fin.cases ?_ (fun j => ?_) j <;>
    simp [Matrix.mul_apply, Fin.sum_univ_succ]

@[simp] theorem star_block {n : ℕ} (B : Matrix (Fin n) (Fin n) ℂ) :
    star (block B) = block (star B) := by
  ext i j
  refine Fin.cases ?_ (fun i => ?_) i <;>
    refine Fin.cases ?_ (fun j => ?_) j <;>
    simp [Matrix.star_eq_conjTranspose, Matrix.conjTranspose_apply]

@[simp] theorem det_block {n : ℕ} (B : Matrix (Fin n) (Fin n) ℂ) :
    (block B).det = B.det := by
  rw [Matrix.det_succ_column_zero]
  simp [Fin.sum_univ_succ, Matrix.submatrix]
  rfl

/-- The block construction preserves both unitarity and determinant one. -/
theorem block_mem {n : ℕ} (B : SU n) :
    block B.val ∈ Matrix.specialUnitaryGroup (Fin (n + 1)) ℂ := by
  refine Matrix.mem_specialUnitaryGroup_iff.mpr ⟨?_, by simpa using B.prop.2⟩
  apply Matrix.mem_unitaryGroup_iff'.mpr
  rw [star_block, ← block_mul, B.prop.1.1, block_one]

/-- The faithful block embedding of special unitary groups. -/
def embed (n : ℕ) : SU n →* SU (n + 1) where
  toFun B := ⟨block B.val, block_mem B⟩
  map_one' := Subtype.ext (block_one n)
  map_mul' A B := Subtype.ext (block_mul A.val B.val)

@[simp] theorem coe_embed {n : ℕ} (B : SU n) : (embed n B).val = block B.val := rfl

theorem embed_injective (n : ℕ) : Function.Injective (embed n) := by
  intro A B h
  apply Subtype.ext
  ext i j
  exact congrArg (fun U : SU (n + 1) => U.val i.succ j.succ) h

/-- The exact coordinate predicate for fixing the first standard basis vector. -/
def FixesFirst {n : ℕ} (U : SU (n + 1)) : Prop :=
  ∀ i, U.val i 0 = if i = 0 then 1 else 0

theorem embed_fixesFirst {n : ℕ} (B : SU n) : FixesFirst (embed n B) := by
  intro i
  refine Fin.cases ?_ (fun i => ?_) i <;> simp

/-- Unitarity converts the fixed first column into the fixed first row. -/
theorem first_row {n : ℕ} (U : SU (n + 1)) (hU : FixesFirst U) (j : Fin (n + 1)) :
    U.val 0 j = if j = 0 then 1 else 0 := by
  unfold FixesFirst at hU
  have h := congrArg (fun A : Matrix (Fin (n + 1)) (Fin (n + 1)) ℂ => A j 0) U.prop.1.1
  simp only [Matrix.mul_apply, Matrix.star_eq_conjTranspose, Matrix.conjTranspose_apply] at h
  simp only [hU, mul_ite, mul_one, mul_zero, Finset.sum_ite_eq', Finset.mem_univ,
    if_true, Matrix.one_apply] at h
  have hs := congrArg star h
  simpa using hs

/-- The subgroup fixing the first standard basis vector. -/
def stabilizerSubgroup (n : ℕ) : Subgroup (SU (n + 1)) where
  carrier := {U | FixesFirst U}
  one_mem' := by intro i; rfl
  mul_mem' := by
    intro A B hA hB i
    change FixesFirst B at hB
    unfold FixesFirst at hB
    change (A.val * B.val) i 0 = _
    simp only [Matrix.mul_apply, hB, mul_ite, mul_one, mul_zero,
      Finset.sum_ite_eq', Finset.mem_univ, if_true]
    exact hA i
  inv_mem' := by
    intro A hA i
    change star (A.val 0 i) = _
    rw [first_row A hA i]
    split_ifs <;> simp

/-- The stabilizer, with its inherited subgroup and subtype topology. -/
abbrev Stabilizer (n : ℕ) := ↥(stabilizerSubgroup n)

/-- The lower principal block of a matrix fixing the first coordinate. -/
def lowerBlock {n : ℕ} (U : Stabilizer n) : Matrix (Fin n) (Fin n) ℂ :=
  U.val.val.submatrix Fin.succ Fin.succ

theorem lowerBlock_mem {n : ℕ} (U : Stabilizer n) :
    lowerBlock U ∈ Matrix.specialUnitaryGroup (Fin n) ℂ := by
  have hcol : FixesFirst U.val := U.prop
  have hrow := first_row U.val hcol
  refine Matrix.mem_specialUnitaryGroup_iff.mpr ⟨?_, ?_⟩
  · apply Matrix.mem_unitaryGroup_iff'.mpr
    ext i j
    have h := congrArg
      (fun A : Matrix (Fin (n + 1)) (Fin (n + 1)) ℂ => A i.succ j.succ) U.val.prop.1.1
    simpa [Matrix.mul_apply, Matrix.star_eq_conjTranspose, Matrix.conjTranspose_apply,
      Fin.sum_univ_succ, hrow, lowerBlock, Matrix.submatrix, Matrix.one_apply] using h
  · have h : U.val.val.det = 1 := U.val.prop.2
    rw [Matrix.det_succ_column_zero] at h
    unfold FixesFirst at hcol
    simpa [Fin.sum_univ_succ, hcol, lowerBlock, Matrix.submatrix, Fin.succAbove_zero] using h

/-- Recover the special unitary matrix on the orthogonal complement of the first basis vector. -/
def extract {n : ℕ} (U : Stabilizer n) : SU n := ⟨lowerBlock U, lowerBlock_mem U⟩

@[simp] theorem extract_embed {n : ℕ} (B : SU n) :
    extract ⟨embed n B, embed_fixesFirst B⟩ = B := by
  apply Subtype.ext
  rfl

@[simp] theorem embed_extract {n : ℕ} (U : Stabilizer n) : embed n (extract U) = U.val := by
  have hcol : FixesFirst U.val := U.prop
  apply Subtype.ext
  ext i j
  refine Fin.cases ?_ (fun i => ?_) i <;>
    refine Fin.cases ?_ (fun j => ?_) j
  · simpa using (hcol 0).symm
  · simpa using (first_row U.val hcol j.succ).symm
  · simpa using (hcol i.succ).symm
  · rfl

theorem continuous_block (n : ℕ) :
    Continuous (block : Matrix (Fin n) (Fin n) ℂ → Matrix (Fin (n + 1)) (Fin (n + 1)) ℂ) := by
  apply continuous_matrix
  intro i j
  refine Fin.cases ?_ (fun i => ?_) i <;>
    refine Fin.cases ?_ (fun j => ?_) j
  · exact continuous_const
  · exact continuous_const
  · exact continuous_const
  · exact (continuous_apply j).comp (continuous_apply i)

theorem continuous_embed (n : ℕ) : Continuous (embed n) :=
  ((continuous_block n).comp continuous_subtype_val).subtype_mk _

theorem continuous_extract (n : ℕ) : Continuous (extract : Stabilizer n → SU n) :=
  ((continuous_subtype_val.comp continuous_subtype_val).matrix_submatrix
    Fin.succ Fin.succ).subtype_mk _

/-- The continuous block equivalence with the full first-column stabilizer. -/
def equivStabilizer (n : ℕ) : SU n ≃ₜ Stabilizer n where
  toFun B := ⟨embed n B, embed_fixesFirst B⟩
  invFun := extract
  left_inv := extract_embed
  right_inv U := Subtype.ext (embed_extract U)
  continuous_toFun := (continuous_embed n).subtype_mk _
  continuous_invFun := continuous_extract n

@[simp] theorem equivStabilizer_val {n : ℕ} (B : SU n) :
    (equivStabilizer n B).val = embed n B := rfl

@[simp] theorem equivStabilizer_symm_val {n : ℕ} (U : Stabilizer n) :
    ((equivStabilizer n).symm U).val = lowerBlock U := rfl

/-- The equivalence also respects the subgroup multiplication. -/
theorem equivStabilizer_mul {n : ℕ} (A B : SU n) :
    equivStabilizer n (A * B) = equivStabilizer n A * equivStabilizer n B :=
  Subtype.ext (map_mul (embed n) A B)

/-- A concrete nonidentity input: minus the identity belongs to `SU(2)`. -/
def negativeIdentityTwo : SU 2 :=
  ⟨-1, by
    apply Matrix.mem_specialUnitaryGroup_iff.mpr
    constructor
    · apply Matrix.mem_unitaryGroup_iff.mpr
      simp only [star_neg, star_one, neg_mul_neg, one_mul]
    · rw [Matrix.det_neg, Matrix.det_one]
      simp⟩

/-- The block embedding retains the nontrivial lower block; it is not a constant map. -/
theorem embed_negativeIdentityTwo_ne_one : embed 2 negativeIdentityTwo ≠ 1 := by
  intro h
  have hentry := congrArg (fun U : SU 3 => U.val (0 : Fin 2).succ (0 : Fin 2).succ) h
  change (- (1 : Matrix (Fin 2) (Fin 2) ℂ)) 0 0 =
    (1 : Matrix (Fin 3) (Fin 3) ℂ) (0 : Fin 2).succ (0 : Fin 2).succ at hentry
  have he : (-1 : ℂ) = 1 := by simpa using hentry
  exact (neg_ne_self.mpr one_ne_zero) he

example : (embed 2 negativeIdentityTwo).val 0 0 = 1 := rfl
example : (embed 2 negativeIdentityTwo).val 1 1 = -1 := by
  change (- (1 : Matrix (Fin 2) (Fin 2) ℂ)) 0 0 = -1
  simp
example : extract ⟨embed 2 negativeIdentityTwo, embed_fixesFirst _⟩ = negativeIdentityTwo :=
  extract_embed _

#check embed
#check equivStabilizer

assert_pure_kernel block_mem
assert_pure_kernel instIsTopologicalGroup
assert_pure_kernel embed
assert_pure_kernel embed_injective
assert_pure_kernel first_row
assert_pure_kernel stabilizerSubgroup
assert_pure_kernel lowerBlock_mem
assert_pure_kernel equivStabilizer
assert_pure_kernel equivStabilizer_mul
assert_pure_kernel embed_negativeIdentityTwo_ne_one

end PhysProof.SpecialUnitaryBlock
