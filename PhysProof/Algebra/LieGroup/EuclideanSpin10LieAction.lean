import PhysProof.Algebra.LieGroup.EuclideanSpin10SpinorIrreducible
import Mathlib.Algebra.Lie.Classical

/-!
# The orthogonal Lie algebra acting on the actual Spin(10) spinors

The source is Mathlib's real skew-matrix Lie algebra, with its usual matrix
commutator. The target operators are built from the existing Clifford action.
The normalization is one quarter of the full skew-matrix sum, equivalently
one half of each upper-triangular coordinate bivector.

No manifold or canonical tangent identification of the original Spin group is
asserted merely by constructing this algebraic action. The original anomaly
interface remains unchanged.
-/

set_option autoImplicit false
noncomputable section
namespace PhysProof.EuclideanSpin10LieAction
open EuclideanSpin10Spinor EuclideanSpin10SpinorUnitary EuclideanSpin10BivectorTrace
open scoped Matrix
-- RC2: `LieRing.ofAssociativeRing` is an `@[instance_reducible] def`, no longer a global
-- instance (Mathlib/Algebra/Lie/OfAssociative.lean:45-63); restore the 4.30 instance locally,
-- at the priority 4.30 gave it. Needed for `LieRing (Module.End ℂ DiracSpace)` and
-- `LieRing (Module.End ℂ (chiral b))` under `→ₗ⁅ℝ⁆` and for the commutator bracket.
attribute [local instance 100] LieRing.ofAssociativeRing

abbrev So10 := LieAlgebra.Orthogonal.so (Fin 10) ℝ

theorem so_entry_skew (A : So10) (i j : Fin 10) : A.val j i = -A.val i j := by
  have h := (LieAlgebra.Orthogonal.mem_so (Fin 10) ℝ A.val).mp A.property
  exact congrArg (fun M : Matrix (Fin 10) (Fin 10) ℝ => M i j) h

theorem so_entry_diag (A : So10) (i : Fin 10) : A.val i i = 0 := by
  have h := so_entry_skew A i i
  linarith

theorem gamma_swap (i j : Fin 10) (hij : i ≠ j) :
    gamma i * gamma j = -(gamma j * gamma i) :=
  eq_neg_of_add_eq_zero_left (gamma_anticommute i j hij)

theorem end_bracket (A B : Module.End ℂ DiracSpace) :
    ⁅A, B⁆ = A * B - B * A := by
  ext v s
  rfl

theorem end_smul_lie (r : ℝ) (A B : Module.End ℂ DiracSpace) :
    ⁅r • A, B⁆ = r • ⁅A, B⁆ := by
  simp only [end_bracket, smul_mul_assoc, mul_smul_comm, smul_sub]

theorem end_lie_smul (r : ℝ) (A B : Module.End ℂ DiracSpace) :
    ⁅A, r • B⁆ = r • ⁅A, B⁆ := by
  simp only [end_bracket, smul_mul_assoc, mul_smul_comm, smul_sub]

theorem end_sum_lie {α : Type*} (s : Finset α) (A : α → Module.End ℂ DiracSpace)
    (B : Module.End ℂ DiracSpace) : ⁅∑ i ∈ s, A i, B⁆ = ∑ i ∈ s, ⁅A i, B⁆ := by
  simp only [end_bracket, Finset.sum_mul, Finset.mul_sum, Finset.sum_sub_distrib]

theorem end_lie_sum {α : Type*} (s : Finset α) (A : α → Module.End ℂ DiracSpace)
    (B : Module.End ℂ DiracSpace) : ⁅B, ∑ i ∈ s, A i⁆ = ∑ i ∈ s, ⁅B, A i⁆ := by
  simp only [end_bracket, Finset.sum_mul, Finset.mul_sum, Finset.sum_sub_distrib]

theorem gamma_pair_bracket_right (i j : Fin 10) (hij : i ≠ j) :
    ⁅gamma i * gamma j, gamma j⁆ = (2 : ℝ) • gamma i := by
  rw [end_bracket,← mul_assoc (gamma j) (gamma i) (gamma j),
    gamma_swap j i (Ne.symm hij),neg_mul]
  simp only [mul_assoc,gamma_square,mul_one,sub_neg_eq_add,two_smul]

theorem gamma_pair_bracket (i j k : Fin 10) :
    ⁅gamma i * gamma j, gamma k⁆ =
      (if j = k then (2 : ℝ) • gamma i else 0) -
      (if i = k then (2 : ℝ) • gamma j else 0) := by
  by_cases hjk : j = k
  · subst j
    by_cases hik : i = k
    · subst i
      simp [gamma_square,end_bracket]
    · simpa only [if_pos rfl,if_neg hik,sub_zero] using! gamma_pair_bracket_right i k hik
  · by_cases hik : i = k
    · subst i
      rw [gamma_swap k j (Ne.symm hjk),neg_lie,gamma_pair_bracket_right j k hjk]
      simp [hjk]
    · have hcomm : gamma i * gamma j * gamma k = gamma k * (gamma i * gamma j) := by
        rw [mul_assoc,gamma_swap j k hjk,mul_neg,← mul_assoc,gamma_swap i k hik,
          neg_mul,neg_neg,mul_assoc]
      simp only [end_bracket,hcomm,sub_self,if_neg hjk,if_neg hik]

theorem bracket_mul (A B C : Module.End ℂ DiracSpace) :
    ⁅A,B * C⁆ = ⁅A,B⁆ * C + B * ⁅A,C⁆ := by
  simp only [end_bracket]
  noncomm_ring

/-- The actual Clifford quadratic operator; defined linearly on all real matrices. -/
def rawAction : Matrix (Fin 10) (Fin 10) ℝ →ₗ[ℝ] Module.End ℂ DiracSpace where
  toFun A := (1 / 4 : ℝ) • ∑ i, ∑ j, A i j • (gamma i * gamma j)
  map_add' A B := by
    simp only [Matrix.add_apply,add_smul,Finset.sum_add_distrib,smul_add]
  map_smul' c A := by
    simp only [Matrix.smul_apply,smul_eq_mul,mul_smul,Finset.smul_sum,
      RingHom.id_apply]
    apply Finset.sum_congr rfl
    intro i _
    apply Finset.sum_congr rfl
    intro j _
    exact smul_comm (1 / 4 : ℝ) c _

/-- Restrict the actual quadratic operator to the genuine orthogonal Lie algebra. -/
def diracAction : So10 →ₗ[ℝ] Module.End ℂ DiracSpace :=
  rawAction.comp So10.subtype

theorem diracAction_apply (A : So10) :
    diracAction A = (1 / 4 : ℝ) • ∑ i, ∑ j, A.val i j • (gamma i * gamma j) := rfl

/-- The genuine skew-matrix action on every Clifford vector. -/
theorem diracAction_gamma (A : So10) (k : Fin 10) :
    ⁅diracAction A, gamma k⁆ = ∑ i, A.val i k • gamma i := by
  rw [diracAction_apply]
  simp only [end_smul_lie, end_sum_lie, gamma_pair_bracket, smul_sub, smul_ite, smul_zero,
    Finset.sum_sub_distrib, Finset.sum_ite_eq', Finset.mem_univ, if_true]
  have hs : (∑ i : Fin 10, ∑ j : Fin 10,
      if i = k then A.val i j • (2 : ℝ) • gamma j else 0) =
      ∑ j, A.val k j • (2 : ℝ) • gamma j := by
    rw [Finset.sum_comm]
    simp
  rw [hs]
  have hn : (∑ j, A.val k j • (2 : ℝ) • gamma j) =
      -(∑ j, A.val j k • (2 : ℝ) • gamma j) := by
    rw [← Finset.sum_neg_distrib]
    apply Finset.sum_congr rfl
    intro j _
    rw [so_entry_skew A j k, neg_smul]
  rw [hn, smul_neg, sub_neg_eq_add, ← two_smul ℝ]
  have ht : (∑ j, A.val j k • (2 : ℝ) • gamma j) =
      (2 : ℝ) • ∑ j, A.val j k • gamma j := by
    rw [Finset.smul_sum]
    apply Finset.sum_congr rfl
    intro j _
    exact smul_comm _ _ _
  rw [ht, smul_smul, smul_smul]
  norm_num

theorem quadratic_left (A B : Matrix (Fin 10) (Fin 10) ℝ) :
    (∑ j, ∑ k, B j k • ((∑ i, A i j • gamma i) * gamma k)) =
      ∑ i, ∑ k, (A * B) i k • (gamma i * gamma k) := by
  simp only [Finset.sum_mul, smul_mul_assoc, Finset.smul_sum, smul_smul,
    Matrix.mul_apply, Finset.sum_smul]
  calc
    _ = ∑ j, ∑ i, ∑ k, (B j k * A i j) • (gamma i * gamma k) := by
      apply Finset.sum_congr rfl
      intro j _
      exact Finset.sum_comm
    _ = ∑ i, ∑ j, ∑ k, (B j k * A i j) • (gamma i * gamma k) := Finset.sum_comm
    _ = ∑ i, ∑ k, ∑ j, (B j k * A i j) • (gamma i * gamma k) := by
      apply Finset.sum_congr rfl
      intro i _
      exact Finset.sum_comm
    _ = _ := by
      apply Finset.sum_congr rfl
      intro i _
      apply Finset.sum_congr rfl
      intro k _
      apply Finset.sum_congr rfl
      intro j _
      rw [mul_comm]

theorem quadratic_right (A : So10) (B : Matrix (Fin 10) (Fin 10) ℝ) :
    (∑ j, ∑ k, B j k • (gamma j * (∑ i, A.val i k • gamma i))) =
      -(∑ j, ∑ i, (B * A.val) j i • (gamma j * gamma i)) := by
  simp only [Finset.mul_sum, mul_smul_comm, Finset.smul_sum, smul_smul,
    Matrix.mul_apply, Finset.sum_smul, ← Finset.sum_neg_distrib]
  apply Finset.sum_congr rfl
  intro j _
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro i _
  apply Finset.sum_congr rfl
  intro k _
  rw [so_entry_skew A k i, mul_neg, neg_smul]

/-- The actual Clifford operator preserves the standard matrix commutator. -/
theorem diracAction_lie (A B : So10) :
    diracAction ⁅A, B⁆ = ⁅diracAction A, diracAction B⁆ := by
  rw [diracAction_apply B, end_lie_smul]
  simp only [end_lie_sum, end_lie_smul, bracket_mul, diracAction_gamma, smul_add,
    Finset.sum_add_distrib]
  rw [quadratic_left, quadratic_right]
  rw [diracAction_apply]
  change (1 / 4 : ℝ) •
    (∑ i, ∑ j, (A.val * B.val - B.val * A.val) i j • (gamma i * gamma j)) = _
  simp only [Matrix.sub_apply, sub_eq_add_neg, add_smul, neg_smul,
    Finset.sum_add_distrib, Finset.sum_neg_distrib, smul_add, smul_neg]

/-- A genuine real Lie algebra representation on the full Clifford spinor space. -/
def diracLieHom : So10 →ₗ⁅ℝ⁆ Module.End ℂ DiracSpace where
  __ := diracAction
  map_lie' := by intro A B; exact diracAction_lie A B

theorem dirac_pairSpin (i j : Fin 10) : diracRep (pairSpin i j) = gamma i * gamma j := by
  apply EuclideanSpin10SpinorUnitary.matrixOf.injective
  simpa only [map_mul] using! diracMatrix_pairSpin i j

theorem diracAction_preserves (b : Bool) (A : So10) (v : DiracSpace)
    (hv : v ∈ chiral b) : diracAction A v ∈ chiral b := by
  rw [diracAction_apply]
  simp only [LinearMap.smul_apply, LinearMap.sum_apply]
  apply ((chiral b).restrictScalars ℝ).smul_mem
  apply Submodule.sum_mem
  intro i _
  apply Submodule.sum_mem
  intro j _
  apply ((chiral b).restrictScalars ℝ).smul_mem
  rw [← dirac_pairSpin]
  exact dirac_preserves_chiral b _ v hv

theorem chiral_end_bracket (b : Bool) (F G : Module.End ℂ (chiral b)) :
    ⁅F, G⁆ = F * G - G * F := by
  apply LinearMap.ext
  intro v
  rfl

/-- Restriction to each actual parity subspace, with preservation proved from the action. -/
def chiralLieHom (b : Bool) : So10 →ₗ⁅ℝ⁆ Module.End ℂ (chiral b) where
  toFun A := (diracAction A).restrict (diracAction_preserves b A)
  map_add' A B := by
    apply LinearMap.ext
    intro v
    apply Subtype.ext
    change diracAction (A + B) v = (diracAction A + diracAction B) v
    rw [map_add]
  map_smul' r A := by
    apply LinearMap.ext
    intro v
    apply Subtype.ext
    change diracAction (r • A) v = (r • diracAction A) v
    rw [map_smul]
  map_lie' := by
    intro A B
    rw [LieRing.of_associative_ring_bracket]
    apply LinearMap.ext
    intro v
    apply Subtype.ext
    simp only [LinearMap.restrict_apply, LinearMap.sub_apply, Module.End.mul_apply,
      Submodule.coe_sub]
    have h := LinearMap.congr_fun (diracAction_lie A B) v.val
    rw [end_bracket] at h
    exact h

theorem chiralLieHom_coe (b : Bool) (A : So10) (v : chiral b) :
    (chiralLieHom b A v : DiracSpace) = diracAction A v := rfl

/-- Coordinates of the actual restricted operator in the proved chiral basis. -/
def chiralOperatorMatrix (b : Bool) : Module.End ℂ (chiral b) ≃ₐ[ℂ]
    Matrix (ChiralIndex b) (ChiralIndex b) ℂ :=
  ((chiralCoordinates b).conjAlgEquiv ℂ).trans LinearMap.toMatrixAlgEquiv'

def chiralMatrixAction (b : Bool) (A : So10) :
    Matrix (ChiralIndex b) (ChiralIndex b) ℂ := chiralOperatorMatrix b (chiralLieHom b A)

theorem chiralMatrixAction_apply (b : Bool) (A : So10) :
    chiralMatrixAction b A = (1 / 4 : ℂ) •
      ∑ i, ∑ j, (A.val i j : ℂ) • chiralBivector b i j := by
  ext s t
  change (diracAction A ((chiralCoordinates b).symm (Pi.single t 1)).val) s.val = _
  rw [chiral_single_coe, diracAction_apply]
  simp only [LinearMap.smul_apply, LinearMap.sum_apply, Finset.sum_apply,
    Pi.smul_apply, Complex.real_smul, Complex.ofReal_div, Complex.ofReal_one,
    Complex.ofReal_ofNat]
  simp only [Matrix.smul_apply, Matrix.sum_apply, smul_eq_mul]
  congr 1
  apply Finset.sum_congr rfl
  intro i _
  apply Finset.sum_congr rfl
  intro j _
  rw [← dirac_pairSpin, chiralBivector, chiralMatrix_entry]
  rfl

/-- The full symmetric cubic tensor of each actual orthogonal Lie algebra action vanishes. -/
theorem chiralMatrixAction_cubic (b : Bool) (A B C : So10) :
    Matrix.trace (chiralMatrixAction b A *
      (chiralMatrixAction b B * chiralMatrixAction b C +
        chiralMatrixAction b C * chiralMatrixAction b B)) = 0 := by
  change cubicTrace b _ _ _ = 0
  rw [chiralMatrixAction_apply, chiralMatrixAction_apply, chiralMatrixAction_apply,
    cubicTrace_smul_left, cubicTrace_smul_middle, cubicTrace_smul_right]
  suffices h : cubicTrace b
      (∑ i, ∑ j, (A.val i j : ℂ) • chiralBivector b i j)
      (∑ k, ∑ l, (B.val k l : ℂ) • chiralBivector b k l)
      (∑ m, ∑ n, (C.val m n : ℂ) • chiralBivector b m n) = 0 by rw [h]; ring
  simp only [cubicTrace_sum_left, cubicTrace_sum_middle, cubicTrace_sum_right]
  apply Finset.sum_eq_zero
  intro i _
  apply Finset.sum_eq_zero
  intro j _
  apply Finset.sum_eq_zero
  intro k _
  apply Finset.sum_eq_zero
  intro l _
  apply Finset.sum_eq_zero
  intro m _
  apply Finset.sum_eq_zero
  intro n _
  rw [cubicTrace_smul_left, cubicTrace_smul_middle, cubicTrace_smul_right]
  by_cases hij : i = j
  · subst j
    simp [so_entry_diag]
  by_cases hkl : k = l
  · subst l
    simp [so_entry_diag]
  by_cases hmn : m = n
  · subst n
    simp [so_entry_diag]
  have h := chiral_matrix_symmetric_cubic b m n k l i j hmn hkl hij
  change cubicTrace b _ _ _ = 0 at h
  rw [h, mul_zero, mul_zero, mul_zero]

assert_pure_kernel chiralOperatorMatrix
assert_pure_kernel chiralMatrixAction
assert_pure_kernel chiralMatrixAction_apply
assert_pure_kernel chiralMatrixAction_cubic
#print axioms chiralMatrixAction_cubic

/-- The actual elementary skew matrix, normalized independently of the spinor action. -/
def coordinateSkew (i j : Fin 10) : So10 :=
  ⟨Matrix.single i j 1 - Matrix.single j i 1, by
    rw [LieAlgebra.Orthogonal.mem_so]
    simp only [Matrix.transpose_sub, Matrix.transpose_single, neg_sub]⟩

theorem coordinateSkew_action (i j : Fin 10) (hij : i ≠ j) :
    diracAction (coordinateSkew i j) = (1 / 2 : ℝ) • (gamma i * gamma j) := by
  rw [diracAction_apply]
  simp only [coordinateSkew, Matrix.sub_apply, sub_smul, Finset.sum_sub_distrib]
  simp only [Matrix.single_apply, ite_smul, one_smul, zero_smul,
    ite_and, Finset.sum_ite_irrel, Finset.sum_ite_eq, Finset.mem_univ, if_true,
    Finset.sum_const_zero]
  rw [gamma_swap j i (Ne.symm hij), sub_neg_eq_add, ← two_smul ℝ, smul_smul]
  norm_num

theorem gamma_anticommutator (i j : Fin 10) :
    gamma i * gamma j + gamma j * gamma i =
      if i = j then (2 : ℝ) • (1 : Module.End ℂ DiracSpace) else 0 := by
  by_cases h : i = j
  · subst j
    simp [gamma_square, two_smul]
  · simp only [if_neg h]
    exact gamma_anticommute i j h

theorem gamma_sum_zero (c : Fin 10 → ℝ) (h : ∑ i, c i • gamma i = 0) (k : Fin 10) :
    c k = 0 := by
  have ht : (∑ i, c i • gamma i) * gamma k + gamma k * (∑ i, c i • gamma i) =
      (2 * c k : ℝ) • (1 : Module.End ℂ DiracSpace) := by
    simp only [Finset.sum_mul, Finset.mul_sum, smul_mul_assoc, mul_smul_comm,
      ← Finset.sum_add_distrib, ← smul_add, gamma_anticommutator]
    simp only [smul_ite, smul_zero, Finset.sum_ite_eq', Finset.mem_univ, if_true, smul_smul]
    rw [mul_comm]
  rw [h, zero_mul, mul_zero, zero_add] at ht
  have he := congrArg (fun F : Module.End ℂ DiracSpace => F (fun _ => 1) (fun _ => false)) ht
  have hz : (0 : ℂ) = (2 * c k : ℝ) := by simpa using he
  have hr : (0 : ℝ) = 2 * c k := by exact_mod_cast hz
  linarith

/-- The constructed full-spinor Lie action is faithful. -/
theorem diracLieHom_injective : Function.Injective diracLieHom := by
  apply (injective_iff_map_eq_zero diracLieHom).mpr
  intro A hA
  apply Subtype.ext
  ext i k
  have h := diracAction_gamma A k
  have hA' : diracAction A = 0 := hA
  rw [hA', zero_lie] at h
  exact gamma_sum_zero (fun j => A.val j k) h.symm i

assert_pure_kernel coordinateSkew
assert_pure_kernel coordinateSkew_action
assert_pure_kernel gamma_anticommutator
assert_pure_kernel gamma_sum_zero
assert_pure_kernel diracLieHom_injective
#print axioms diracLieHom_injective

/-- The actual chiral coordinate matrices preserve the standard commutator. -/
theorem chiralMatrixAction_lie (b : Bool) (A B : So10) :
    chiralMatrixAction b ⁅A, B⁆ =
      chiralMatrixAction b A * chiralMatrixAction b B -
        chiralMatrixAction b B * chiralMatrixAction b A := by
  unfold chiralMatrixAction
  rw [(chiralLieHom b).map_lie, LieRing.of_associative_ring_bracket,
    map_sub, map_mul, map_mul]

assert_pure_kernel chiralMatrixAction_lie
#print axioms chiralMatrixAction_lie

/-- The elementary rotation generator has the expected half-bivector normalization
on both actual chiral representations. -/
theorem chiralMatrixAction_coordinate (b : Bool) (i j : Fin 10) (hij : i ≠ j) :
    chiralMatrixAction b (coordinateSkew i j) =
      (1 / 2 : ℂ) • chiralBivector b i j := by
  ext s t
  change (diracAction (coordinateSkew i j)
    ((chiralCoordinates b).symm (Pi.single t 1)).val) s.val = _
  rw [coordinateSkew_action i j hij, chiral_single_coe]
  simp only [LinearMap.smul_apply, Pi.smul_apply, Complex.real_smul,
    Complex.ofReal_div, Complex.ofReal_one, Complex.ofReal_ofNat,
    Matrix.smul_apply, smul_eq_mul]
  rw [← dirac_pairSpin, chiralBivector, chiralMatrix_entry]
  rfl

/-- Cubic cancellation occurs in a nonzero representation with nonzero quadratic trace. -/
theorem chiral_quadratic_control (b : Bool) (i j : Fin 10) (hij : i ≠ j) :
    Matrix.trace (chiralMatrixAction b (coordinateSkew i j) *
      chiralMatrixAction b (coordinateSkew i j)) = -4 := by
  rw [chiralMatrixAction_coordinate b i j hij]
  simp only [smul_mul_assoc, mul_smul_comm, smul_smul, Matrix.trace_smul]
  rw [chiralBivector_quadratic_trace b i j hij]
  norm_num

open scoped Matrix.Norms.Operator
attribute [local instance] realComplex_isBoundedSMul chiralMatrix_normedSpace
  chiralMatrix_isBoundedSMul

/-- The normalized generator is the actual derivative of a curve in the constructed Spin group. -/
theorem chiral_rotation_derivative (b : Bool) (i j : Fin 10) (hij : i ≠ j) :
    HasDerivAt (fun t : ℝ => chiralMatrix b (rotationSpin i j hij (t / 2)))
      (chiralMatrixAction b (coordinateSkew i j)) 0 := by
  have hf : HasDerivAt (fun t : ℝ => chiralMatrix b (rotationSpin i j hij t))
      (chiralBivector b i j) ((fun t : ℝ => t / 2) 0) := by
    simpa only [zero_div] using chiralBivector_hasDerivAt b i j hij
  have hd : HasDerivAt (fun t : ℝ => t / 2) (1 / 2 : ℝ) 0 :=
    (hasDerivAt_id (0 : ℝ)).div_const 2
  have h := hf.hasFDerivAt.comp_hasDerivAt 0 hd
  change HasDerivAt (fun t : ℝ => chiralMatrix b (rotationSpin i j hij (t / 2)))
    ((1 / 2 : ℝ) • chiralBivector b i j) 0 at h
  have he : (1 / 2 : ℝ) • chiralBivector b i j =
      (1 / 2 : ℂ) • chiralBivector b i j := by
    ext s u
    change (((1 / 2 : ℝ) : ℂ) * chiralBivector b i j s u) =
      (1 / 2 : ℂ) * chiralBivector b i j s u
    norm_num
  rw [chiralMatrixAction_coordinate b i j hij, ← he]
  exact h

example : Matrix.trace (chiralMatrixAction false (coordinateSkew 0 1) *
    chiralMatrixAction false (coordinateSkew 0 1)) = -4 :=
  chiral_quadratic_control false 0 1 (by decide)
example : Matrix.trace (chiralMatrixAction true (coordinateSkew 0 1) *
    chiralMatrixAction true (coordinateSkew 0 1)) = -4 :=
  chiral_quadratic_control true 0 1 (by decide)
example (A B C : So10) : Matrix.trace (chiralMatrixAction false A *
    (chiralMatrixAction false B * chiralMatrixAction false C +
      chiralMatrixAction false C * chiralMatrixAction false B)) = 0 :=
  chiralMatrixAction_cubic false A B C
example (A B C : So10) : Matrix.trace (chiralMatrixAction true A *
    (chiralMatrixAction true B * chiralMatrixAction true C +
      chiralMatrixAction true C * chiralMatrixAction true B)) = 0 :=
  chiralMatrixAction_cubic true A B C

assert_pure_kernel chiralMatrixAction_coordinate
assert_pure_kernel chiral_quadratic_control
assert_pure_kernel chiral_rotation_derivative
#print axioms chiral_quadratic_control
#print axioms chiral_rotation_derivative

assert_pure_kernel chiral_end_bracket
assert_pure_kernel dirac_pairSpin
assert_pure_kernel diracAction_preserves
assert_pure_kernel chiralLieHom
assert_pure_kernel chiralLieHom_coe
#print axioms chiralLieHom

assert_pure_kernel quadratic_left
assert_pure_kernel quadratic_right
assert_pure_kernel diracAction_lie
assert_pure_kernel diracLieHom
#print axioms diracLieHom

assert_pure_kernel diracAction_apply
assert_pure_kernel diracAction_gamma
#print axioms diracAction_gamma

#check diracAction
assert_pure_kernel So10
assert_pure_kernel so_entry_skew
assert_pure_kernel so_entry_diag
assert_pure_kernel gamma_swap
assert_pure_kernel end_bracket
assert_pure_kernel end_smul_lie
assert_pure_kernel end_lie_smul
assert_pure_kernel end_sum_lie
assert_pure_kernel end_lie_sum
assert_pure_kernel gamma_pair_bracket_right
assert_pure_kernel gamma_pair_bracket
assert_pure_kernel bracket_mul
assert_pure_kernel rawAction
assert_pure_kernel diracAction
#print axioms gamma_pair_bracket
#print axioms diracAction

end PhysProof.EuclideanSpin10LieAction
end
