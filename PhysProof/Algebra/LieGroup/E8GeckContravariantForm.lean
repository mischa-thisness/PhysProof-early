import PhysProof.Algebra.LieGroup.E8GeckConstruction

/-!
# Positive contravariant geometry of the concrete E8 defining representation

The Cartan block uses the absolute Cartan matrix, and root coordinates are
orthonormal. The resulting positive symmetric bilinear form makes raising and
lowering generators adjoint and Cartan generators self-adjoint. Its adjoint
preserves the actual generated matrix Lie algebra. The unweighted transpose
fails an explicit adjacent-root control.

No dimension of the Lie algebra, semisimplicity, compact form or compact group
is asserted here. All original E8 axioms remain unchanged.
-/

noncomputable section
namespace PhysProof.E8GeckContravariantForm
open Matrix E8RootSystem E8SimpleBase E8GeckConstruction
local instance : DecidableEq Root := Classical.decEq _
-- RC2: `LieRing.ofAssociativeRing` is an `@[instance_reducible] def`, no longer a global
-- instance (Mathlib/Algebra/Lie/OfAssociative.lean:45-63); restore the 4.30 instance locally,
-- at the priority 4.30 gave it, exactly as Mathlib's own consumers do.
attribute [local instance 100] LieRing.ofAssociativeRing

def finiteGram : Matrix (Fin 8) (Fin 8) ℝ :=
  fun i j => ((|CartanMatrix.E₈ i j| : ℤ) : ℝ)

def signMatrix : Matrix (Fin 8) (Fin 8) ℝ :=
  diagonal (fun i => (treeSign i : ℝ))

theorem signMatrix_det : signMatrix.det = 1 := by
  rw [signMatrix, det_diagonal]
  norm_num [treeSign, Fin.prod_univ_succ]

theorem finiteGram_factorization :
    signMatrix * E8CartanGeometry.cartan * signMatrixᴴ = finiteGram := by
  ext i j
  simp only [signMatrix, diagonal_mul, mul_diagonal, diagonal_conjTranspose,
    star_trivial]
  -- RC2: `CartanMatrix.E₈` is now `abbrev E₈ := E 8` over a generic formula; its 4.30 literal
  -- is `CartanMatrix.E_eight_eq` (Mathlib/LinearAlgebra/Matrix/Cartan/Basic.lean:95-107).
  fin_cases i <;> fin_cases j <;>
    norm_num [finiteGram, treeSign, E8CartanGeometry.cartan, CartanMatrix.E_eight_eq]

theorem finiteGram_positive : finiteGram.PosDef := by
  have h : IsUnit signMatrix := by
    apply (Matrix.isUnit_iff_isUnit_det _).mpr
    rw [signMatrix_det]
    exact isUnit_one
  rw [← finiteGram_factorization]
  exact E8CartanGeometry.positive_definite.mul_mul_conjTranspose_same
    (Matrix.vecMul_injective_iff_isUnit.mpr h)

def cartanGram : Matrix base.support base.support ℝ :=
  fun i j => ((|base.cartanMatrix i j| : ℤ) : ℝ)

theorem cartanGram_reindex :
    cartanGram = finiteGram.submatrix baseEquiv.symm baseEquiv.symm := by
  ext i j
  obtain ⟨i, rfl⟩ := baseEquiv.surjective i
  obtain ⟨j, rfl⟩ := baseEquiv.surjective j
  simp only [cartanGram, submatrix_apply, Equiv.symm_apply_apply, finiteGram]
  rw [show base.cartanMatrix (baseEquiv i) (baseEquiv j) = CartanMatrix.E₈ i j from
    cartan_matrix i j]

theorem cartanGram_positive : cartanGram.PosDef := by
  rw [cartanGram_reindex]
  exact finiteGram_positive.submatrix baseEquiv.symm.injective

def gram : Matrix Coordinate Coordinate ℝ := fromBlocks cartanGram 0 0 1

#check gram

theorem gram_quadratic (x : Coordinate → ℝ) :
    x ⬝ᵥ (gram *ᵥ x) =
      (x ∘ Sum.inl) ⬝ᵥ (cartanGram *ᵥ (x ∘ Sum.inl)) +
      (x ∘ Sum.inr) ⬝ᵥ (x ∘ Sum.inr) := by
  simp [gram, fromBlocks_mulVec, dotProduct, Fintype.sum_sum_type]

theorem gram_positive : gram.PosDef := by
  apply Matrix.PosDef.of_dotProduct_mulVec_pos
  · change (fromBlocks cartanGram 0 0 1).IsHermitian
    simpa only [IsHermitian, fromBlocks_conjTranspose, conjTranspose_zero,
      conjTranspose_one] using congrArg (fun A => fromBlocks A (0 : Matrix base.support Root ℝ)
        (0 : Matrix Root base.support ℝ) (1 : Matrix Root Root ℝ))
      cartanGram_positive.isHermitian
  · intro x hx
    rw [star_trivial, gram_quadratic]
    have ha : 0 ≤ (x ∘ Sum.inl) ⬝ᵥ (cartanGram *ᵥ (x ∘ Sum.inl)) := by
      simpa only [star_trivial] using
        cartanGram_positive.posSemidef.dotProduct_mulVec_nonneg (x ∘ Sum.inl)
    have hb : 0 ≤ (x ∘ Sum.inr) ⬝ᵥ (x ∘ Sum.inr) := by
      simpa only [star_trivial, one_mulVec] using
        (Matrix.PosDef.one : (1 : Matrix Root Root ℝ).PosDef).posSemidef.dotProduct_mulVec_nonneg
          (x ∘ Sum.inr)
    by_cases h : x ∘ Sum.inl = 0
    · have hn : x ∘ Sum.inr ≠ 0 := by
        intro hn
        apply hx
        funext i
        cases i with
        | inl i => exact congrFun h i
        | inr i => exact congrFun hn i
      apply add_pos_of_nonneg_of_pos ha
      simpa only [star_trivial, one_mulVec] using
        (Matrix.PosDef.one : (1 : Matrix Root Root ℝ).PosDef).dotProduct_mulVec_pos hn
    · have hp := cartanGram_positive.dotProduct_mulVec_pos h
      exact add_pos_of_pos_of_nonneg (by simpa only [star_trivial] using hp) hb

theorem root_square (i : Root) : pairing.root i ⬝ᵥ pairing.root i = 2 :=
  E8FiniteRoots.real_root_square i.property

theorem root_sum_excludes_difference (i j : Root)
    (h : pairing.root i + pairing.root j ∈ Set.range pairing.root) :
    pairing.root j - pairing.root i ∉ Set.range pairing.root := by
  obtain ⟨k, hk⟩ := h
  rintro ⟨l, hl⟩
  have hs := root_square k
  have hd := root_square l
  rw [hk] at hs
  rw [hl] at hd
  simp only [add_dotProduct, dotProduct_add, sub_dotProduct, dotProduct_sub,
    root_square, dotProduct_comm (pairing.root j) (pairing.root i)] at hs hd
  linarith

theorem chainBot_zero_of_sum (i j : Root)
    (h : pairing.root i + pairing.root j ∈ Set.range pairing.root) :
    pairing.chainBotCoeff i j = 0 :=
  pairing.chainBotCoeff_eq_zero_iff.mpr (Or.inr (root_sum_excludes_difference i j h))

theorem chainTop_zero_of_difference (i j : Root)
    (h : pairing.root j - pairing.root i ∈ Set.range pairing.root) :
    pairing.chainTopCoeff i j = 0 := by
  apply pairing.chainTopCoeff_eq_zero_iff.mpr
  right
  intro hs
  exact root_sum_excludes_difference i j (by simpa only [add_comm] using hs) h

abbrev raising (i : base.support) : Matrix Coordinate Coordinate ℝ :=
  RootPairing.GeckConstruction.e i

abbrev lowering (i : base.support) : Matrix Coordinate Coordinate ℝ :=
  RootPairing.GeckConstruction.f i

abbrev weight (i : base.support) : Matrix Coordinate Coordinate ℝ :=
  RootPairing.GeckConstruction.h i

theorem raising_lowering_adjoint (i : base.support) :
    (raising i)ᵀ * gram = gram * lowering i := by
  classical
  letI := pairing.indexNeg
  have hsym (a b : base.support) : cartanGram a b = cartanGram b a := by
    have h := congrArg (fun A : Matrix base.support base.support ℝ => A b a)
      cartanGram_positive.isHermitian
    simpa only [conjTranspose_apply, star_trivial] using h
  -- RC2: new root-namespace simp aliases `mul_apply`/`zero_apply`
  -- (Mathlib/Algebra/Group/IsApply.lean:89,111) now win over `open Matrix`;
  -- qualify to the lemmas these names meant in 4.30.
  ext (a | a) (b | b)
  · simp [raising, lowering, RootPairing.GeckConstruction.e,
      RootPairing.GeckConstruction.f, gram, Matrix.mul_apply, Fintype.sum_sum_type]
  · have ha : |(base.cartanMatrix i a : ℝ)| = |(base.cartanMatrix a i : ℝ)| := by
      simpa only [cartanGram, Int.cast_abs] using hsym i a
    simp [raising, lowering, RootPairing.GeckConstruction.e,
      RootPairing.GeckConstruction.f, gram, Matrix.mul_apply, Fintype.sum_sum_type,
      cartanGram, Matrix.one_apply, ite_and, eq_comm, ha]
  · simp [raising, lowering, RootPairing.GeckConstruction.e,
      RootPairing.GeckConstruction.f, gram, Matrix.mul_apply, Fintype.sum_sum_type,
      cartanGram, Matrix.one_apply, ite_and, eq_comm]
  · simp only [raising, lowering, RootPairing.GeckConstruction.e,
      RootPairing.GeckConstruction.f, gram, Matrix.mul_apply, Fintype.sum_sum_type,
      transpose_apply, fromBlocks_apply₁₂,
      fromBlocks_apply₂₁, fromBlocks_apply₂₂, of_apply, Matrix.zero_apply,
      mul_zero, zero_mul, Finset.sum_const_zero, zero_add]
    simp only [Matrix.one_apply, mul_ite, ite_mul, mul_one, one_mul,
      mul_zero, zero_mul, Finset.sum_ite_eq', Finset.mem_univ, if_true]
    have swap (p q : Prop) [Decidable p] [Decidable q] (v : ℝ) :
        (if p then if q then v else 0 else 0) =
          (if q then if p then v else 0 else 0) := by
      by_cases hp : p <;> by_cases hq : q <;> simp [hp, hq]
    conv_rhs => arg 2; ext x; rw [swap]
    simp only [Finset.sum_ite_eq, Finset.mem_univ, if_true]
    have heq : pairing.root b = pairing.root i + pairing.root a ↔
        pairing.root a = pairing.root b - pairing.root i := by
      constructor <;> intro h <;> rw [h] <;> abel
    by_cases h : pairing.root b = pairing.root i + pairing.root a
    · rw [if_pos h, if_pos (heq.mp h)]
      rw [chainBot_zero_of_sum i a ⟨b, h⟩,
        chainTop_zero_of_difference i b ⟨a, heq.mp h⟩]
    · rw [if_neg h, if_neg (mt heq.mpr h)]

theorem gram_symmetric : gramᵀ = gram := by
  -- RC2: `simpa ... using` now closes at reducible transparency (Lean/Elab/Tactic/Simpa.lean:49-56,
  -- 120-121), so `gramᵀ.map star` no longer unifies with `gramᵀ`; rewrite `ᴴ` to `ᵀ` directly.
  simpa only [IsHermitian, conjTranspose_eq_transpose_of_trivial] using
    gram_positive.isHermitian

theorem lowering_raising_adjoint (i : base.support) :
    (lowering i)ᵀ * gram = gram * raising i := by
  have h := congrArg Matrix.transpose (raising_lowering_adjoint i)
  simpa only [transpose_mul, transpose_transpose, gram_symmetric] using h.symm

theorem weight_self_adjoint (i : base.support) :
    (weight i)ᵀ * gram = gram * weight i := by
  simp only [weight, RootPairing.GeckConstruction.h, gram, fromBlocks_transpose,
    transpose_zero, diagonal_transpose, fromBlocks_multiply,
    Matrix.zero_mul, Matrix.mul_zero, zero_add, add_zero, one_mul, mul_one]

/-- Adjoint with respect to the proved positive Gram matrix. -/
def adjoint (A : Matrix Coordinate Coordinate ℝ) : Matrix Coordinate Coordinate ℝ :=
  gram⁻¹ * Aᵀ * gram

theorem gram_det_unit : IsUnit gram.det :=
  (Matrix.isUnit_iff_isUnit_det _).mp gram_positive.isUnit

theorem adjoint_eq_iff (A B : Matrix Coordinate Coordinate ℝ) :
    adjoint A = B ↔ Aᵀ * gram = gram * B := by
  constructor
  · rintro rfl
    simp only [adjoint, mul_assoc,
      Matrix.mul_nonsing_inv_cancel_left gram _ gram_det_unit]
  · intro h
    rw [adjoint, mul_assoc, h,
      Matrix.nonsing_inv_mul_cancel_left gram _ gram_det_unit]

theorem adjoint_raising (i : base.support) : adjoint (raising i) = lowering i :=
  (adjoint_eq_iff _ _).mpr (raising_lowering_adjoint i)

theorem adjoint_lowering (i : base.support) : adjoint (lowering i) = raising i :=
  (adjoint_eq_iff _ _).mpr (lowering_raising_adjoint i)

theorem adjoint_weight (i : base.support) : adjoint (weight i) = weight i :=
  (adjoint_eq_iff _ _).mpr (weight_self_adjoint i)

theorem adjoint_involutive (A : Matrix Coordinate Coordinate ℝ) :
    adjoint (adjoint A) = A := by
  apply (adjoint_eq_iff _ _).mpr
  have h := congrArg Matrix.transpose ((adjoint_eq_iff A (adjoint A)).mp rfl)
  simpa only [transpose_mul, transpose_transpose, gram_symmetric] using h.symm

theorem adjoint_add (A B : Matrix Coordinate Coordinate ℝ) :
    adjoint (A + B) = adjoint A + adjoint B := by
  simp only [adjoint, transpose_add, mul_add, add_mul]

theorem adjoint_smul (t : ℝ) (A : Matrix Coordinate Coordinate ℝ) :
    adjoint (t • A) = t • adjoint A := by
  simp only [adjoint, transpose_smul, Matrix.mul_smul, Matrix.smul_mul]

theorem adjoint_mul (A B : Matrix Coordinate Coordinate ℝ) :
    adjoint (A * B) = adjoint B * adjoint A := by
  simp only [adjoint, transpose_mul, mul_assoc,
    Matrix.mul_nonsing_inv_cancel_left gram _ gram_det_unit]

theorem adjoint_lie (A B : Matrix Coordinate Coordinate ℝ) :
    adjoint ⁅A, B⁆ = ⁅adjoint B, adjoint A⁆ := by
  have hsub (X Y : Matrix Coordinate Coordinate ℝ) :
      adjoint (X - Y) = adjoint X - adjoint Y := by
    simp only [adjoint, transpose_sub, mul_sub, sub_mul]
  simp only [Ring.lie_def, hsub, adjoint_mul]

/-- The actual generated E8 matrix Lie algebra is stable under this adjoint. -/
theorem adjoint_mem {A : Matrix Coordinate Coordinate ℝ} (hA : A ∈ matrixAlgebra) :
    adjoint A ∈ matrixAlgebra := by
  change A ∈ RootPairing.GeckConstruction.lieAlgebra base at hA
  unfold RootPairing.GeckConstruction.lieAlgebra at hA
  induction hA using LieSubalgebra.lieSpan_induction with
  | mem A h =>
    rcases h with ((⟨i, rfl⟩ | ⟨i, rfl⟩) | ⟨i, rfl⟩)
    · rw [show adjoint (RootPairing.GeckConstruction.h i) = weight i from adjoint_weight i]
      exact RootPairing.GeckConstruction.h_mem_lieAlgebra i
    · rw [show adjoint (RootPairing.GeckConstruction.e i) = lowering i from adjoint_raising i]
      exact RootPairing.GeckConstruction.f_mem_lieAlgebra i
    · rw [show adjoint (RootPairing.GeckConstruction.f i) = raising i from adjoint_lowering i]
      exact RootPairing.GeckConstruction.e_mem_lieAlgebra i
  | zero => simpa only [adjoint, transpose_zero, mul_zero, zero_mul] using matrixAlgebra.zero_mem
  | add A B _ _ hA hB => rw [adjoint_add]; exact matrixAlgebra.add_mem hA hB
  | smul t A _ hA => rw [adjoint_smul]; exact matrixAlgebra.smul_mem t hA
  | lie A B _ _ hA hB => rw [adjoint_lie]; exact matrixAlgebra.lie_mem hB hA

def form (x y : DefiningSpace) : ℝ := x ⬝ᵥ (gram *ᵥ y)

theorem form_add_left (x y z : DefiningSpace) :
    form (x + y) z = form x z + form y z := by
  simp only [form, add_dotProduct]

theorem form_add_right (x y z : DefiningSpace) :
    form x (y + z) = form x y + form x z := by
  simp only [form, mulVec_add, dotProduct_add]

theorem form_smul_left (t : ℝ) (x y : DefiningSpace) :
    form (t • x) y = t * form x y := by
  simp only [form, smul_dotProduct, smul_eq_mul]

theorem form_smul_right (t : ℝ) (x y : DefiningSpace) :
    form x (t • y) = t * form x y := by
  simp only [form, mulVec_smul, dotProduct_smul, smul_eq_mul]

theorem form_symmetric (x y : DefiningSpace) : form x y = form y x := by
  calc
    form x y = (x ᵥ* gram) ⬝ᵥ y := dotProduct_mulVec _ _ _
    _ = (gram *ᵥ x) ⬝ᵥ y := by
      nth_rw 1 [← gram_symmetric]
      rw [vecMul_transpose]
    _ = form y x := dotProduct_comm _ _

theorem form_positive (x : DefiningSpace) (hx : x ≠ 0) : 0 < form x x := by
  simpa only [form, star_trivial] using gram_positive.dotProduct_mulVec_pos hx

theorem form_adjoint (A : Matrix Coordinate Coordinate ℝ) (x y : DefiningSpace) :
    form (A *ᵥ x) y = form x (adjoint A *ᵥ y) := by
  have h := (adjoint_eq_iff A (adjoint A)).mp rfl
  calc
    form (A *ᵥ x) y = (A *ᵥ x) ⬝ᵥ (gram *ᵥ y) := rfl
    _ = (x ᵥ* Aᵀ) ⬝ᵥ (gram *ᵥ y) := by rw [vecMul_transpose]
    _ = x ⬝ᵥ (Aᵀ *ᵥ (gram *ᵥ y)) := (dotProduct_mulVec _ _ _).symm
    _ = x ⬝ᵥ ((Aᵀ * gram) *ᵥ y) := by rw [mulVec_mulVec]
    _ = form x (adjoint A *ᵥ y) := by rw [h]; simp only [form, mulVec_mulVec]

theorem raising_form (i : base.support) (x y : DefiningSpace) :
    form (raising i *ᵥ x) y = form x (lowering i *ᵥ y) := by
  rw [form_adjoint, adjoint_raising]

theorem cartan_length_control :
    gram (Sum.inl (baseIndex 0)) (Sum.inl (baseIndex 0)) = 2 := by
  change ((|base.cartanMatrix (baseIndex 0) (baseIndex 0)| : ℤ) : ℝ) = 2
  rw [cartan_matrix]
  norm_num

theorem adjacent_gram_control :
    gram (Sum.inl (baseIndex 0)) (Sum.inl (baseIndex 2)) = 1 := by
  change ((|base.cartanMatrix (baseIndex 0) (baseIndex 2)| : ℤ) : ℝ) = 1
  rw [cartan_matrix]
  change ((|-1| : ℤ) : ℝ) = 1
  norm_num

theorem root_length_control (a : Root) : gram (Sum.inr a) (Sum.inr a) = 1 := by
  simp [gram]

/-- The unweighted Euclidean transpose is not the required adjoint. -/
theorem unweighted_transpose_fails :
    (raising (baseIndex 0))ᵀ ≠ lowering (baseIndex 0) := by
  intro heq
  have h := congrArg (fun A : Matrix Coordinate Coordinate ℝ =>
    A (Sum.inl (baseIndex 2)) (Sum.inr (simpleIndex 0))) heq
  have hi : baseIndex 2 ≠ baseIndex 0 := by
    intro h
    exact (by decide : (2 : Fin 8) ≠ 0) (baseIndex_bijective.1 h)
  have hs : (baseIndex 0 : Root) = simpleIndex 0 := rfl
  simp only [raising, lowering, RootPairing.GeckConstruction.e,
    RootPairing.GeckConstruction.f, transpose_apply, fromBlocks_apply₁₂,
    fromBlocks_apply₂₁, of_apply, hs, hi, false_and, if_false] at h
  rw [cartan_matrix] at h
  change ((|-1| : ℤ) : ℝ) = 0 at h
  norm_num at h

example (x : DefiningSpace) (hx : x ≠ 0) : 0 < form x x := form_positive x hx
example (i : base.support) (x y : DefiningSpace) :
    form (raising i *ᵥ x) y = form x (lowering i *ᵥ y) := raising_form i x y

assert_pure_kernel form_positive
assert_pure_kernel form_add_left
assert_pure_kernel form_add_right
assert_pure_kernel form_smul_left
assert_pure_kernel form_smul_right
assert_pure_kernel form_symmetric
assert_pure_kernel form_adjoint
assert_pure_kernel raising_form
assert_pure_kernel cartan_length_control
assert_pure_kernel adjacent_gram_control
assert_pure_kernel root_length_control
assert_pure_kernel unweighted_transpose_fails
#print axioms form_adjoint
#print axioms unweighted_transpose_fails

assert_pure_kernel adjoint_involutive
assert_pure_kernel adjoint_mem
#print axioms adjoint_mem

assert_pure_kernel raising_lowering_adjoint
assert_pure_kernel lowering_raising_adjoint
assert_pure_kernel weight_self_adjoint
#print axioms raising_lowering_adjoint

assert_pure_kernel finiteGram_positive
assert_pure_kernel cartanGram_positive
assert_pure_kernel gram_positive
assert_pure_kernel chainBot_zero_of_sum
assert_pure_kernel chainTop_zero_of_difference
#print axioms gram_positive
#print axioms chainBot_zero_of_sum

end PhysProof.E8GeckContravariantForm
