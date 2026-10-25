import PhysProof.Algebra.LieGroup.E8GeckConstruction

/-!
# Positive contravariant geometry of the concrete E8 defining representation

The Cartan block uses the absolute Cartan matrix, and root coordinates are
orthonormal. All matrices refer to the actual Geck construction.
-/

noncomputable section
namespace PhysProof.E8GeckContravariantForm
open Matrix E8RootSystem E8SimpleBase E8GeckConstruction
local instance : DecidableEq Root := Classical.decEq _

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
  fin_cases i <;> fin_cases j <;>
    norm_num [finiteGram, treeSign, E8CartanGeometry.cartan, CartanMatrix.E₈]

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
  ext (a | a) (b | b)
  · simp [raising, lowering, RootPairing.GeckConstruction.e,
      RootPairing.GeckConstruction.f, gram, mul_apply, Fintype.sum_sum_type]
  · simp [raising, lowering, RootPairing.GeckConstruction.e,
      RootPairing.GeckConstruction.f, gram, mul_apply, Fintype.sum_sum_type,
      cartanGram, Matrix.one_apply, ite_and, eq_comm]
    have ha : |(base.cartanMatrix i a : ℝ)| = |(base.cartanMatrix a i : ℝ)| := by
      simpa only [cartanGram, Int.cast_abs] using hsym i a
    rw [ha]
  · simp [raising, lowering, RootPairing.GeckConstruction.e,
      RootPairing.GeckConstruction.f, gram, mul_apply, Fintype.sum_sum_type,
      cartanGram, Matrix.one_apply, ite_and, eq_comm]
  · simp only [raising, lowering, RootPairing.GeckConstruction.e,
      RootPairing.GeckConstruction.f, gram, mul_apply, Fintype.sum_sum_type,
      transpose_apply, fromBlocks_apply₁₂,
      fromBlocks_apply₂₁, fromBlocks_apply₂₂, of_apply, zero_apply,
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
  simpa only [IsHermitian, conjTranspose, star_trivial, Matrix.map_id] using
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
