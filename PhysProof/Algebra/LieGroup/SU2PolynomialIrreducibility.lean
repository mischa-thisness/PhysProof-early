import PhysProof.Algebra.LieGroup.SU2PolynomialRepresentation
import Mathlib.RepresentationTheory.Irreducible
import Mathlib.LinearAlgebra.Lagrange
import Mathlib.RingTheory.RootsOfUnity.Complex
import Mathlib.Algebra.MvPolynomial.Coeff
import PhysProof.Util.AssertPureKernel

/-!
# Irreducibility of the actual native SU(2) polynomial action

One native circle element has distinct weights. Its explicitly evaluated
Lagrange polynomials isolate coordinates. A rational native SU(2) matrix then
connects every monomial to the highest monomial and the highest to every other.
The coefficient convention is X_0^(n-k) X_1^k, without unitary normalization.
-/

noncomputable section
open scoped BigOperators
open MvPolynomial
namespace PhysProof.SU2PolynomialIrreducibility
open SU2PolynomialRepresentation

/-- Invariance refers to every actual native group element. -/
def Invariant (n : ℕ) (W : Submodule ℂ (Vec n)) : Prop :=
  ∀ U : SU2, ∀ v ∈ W, action n U v ∈ W

def circleAngle (n : ℕ) : ℝ := -Real.pi / (n + 1)

def eigenvalue (n : ℕ) (k : Fin (n + 1)) : ℂ :=
  Complex.exp (((n : ℂ) - 2 * k.val) * circleAngle n * Complex.I)

def circleOperator (n : ℕ) : Module.End ℂ (Vec n) :=
  action n (SpecialUnitaryGroup.SU2.u1Subgroup (circleAngle n))

theorem circleOperator_apply (n : ℕ) (v : Vec n) (k : Fin (n + 1)) :
    circleOperator n v k = eigenvalue n k * v k :=
  circle_weight_exponential _ _ _ _

theorem eigenvalue_factor (n : ℕ) (k : Fin (n + 1)) :
    eigenvalue n k = Complex.exp (-(n : ℂ) * Real.pi * Complex.I / (n + 1)) *
      Complex.exp (2 * Real.pi * Complex.I / (n + 1)) ^ k.val := by
  unfold eigenvalue
  rw [← Complex.exp_nat_mul, ← Complex.exp_add]
  congr 1
  simp only [circleAngle, Complex.ofReal_div, Complex.ofReal_neg,
    Complex.ofReal_add, Complex.ofReal_natCast, Complex.ofReal_one]
  ring

theorem eigenvalue_injective (n : ℕ) : Function.Injective (eigenvalue n) := by
  intro j k h
  simp only [eigenvalue_factor] at h
  have hp := Complex.isPrimitiveRoot_exp (n + 1) (by omega)
  apply Fin.ext
  apply hp.pow_inj j.isLt k.isLt
  apply mul_left_cancel₀ (Complex.exp_ne_zero _) at h
  simpa only [Nat.cast_add, Nat.cast_one] using h

theorem circleOperator_pow_apply (n r : ℕ) (v : Vec n) (k : Fin (n + 1)) :
    (circleOperator n ^ r) v k = eigenvalue n k ^ r * v k := by
  induction r with
  | zero => simp
  | succ r ih =>
      rw [pow_succ', Module.End.mul_apply, circleOperator_apply, ih, pow_succ']
      ring

/-- Actual polynomial functional calculus, with its full coordinate action earned. -/
theorem polynomialOperator_apply (n : ℕ) (p : Polynomial ℂ) (v : Vec n)
    (k : Fin (n + 1)) :
    (Polynomial.aeval (circleOperator n) p) v k = p.eval (eigenvalue n k) * v k := by
  induction p using Polynomial.induction_on' with
  | add p q hp hq => simp [hp, hq, add_mul]
  | monomial r a =>
      simp [Polynomial.aeval_monomial, Module.End.mul_apply,
        Module.algebraMap_end_apply, circleOperator_pow_apply, mul_assoc]

def projectorPolynomial (n : ℕ) (k : Fin (n + 1)) : Polynomial ℂ :=
  Lagrange.basis Finset.univ (eigenvalue n) k

def coordinateProjector (n : ℕ) (k : Fin (n + 1)) : Module.End ℂ (Vec n) :=
  Polynomial.aeval (circleOperator n) (projectorPolynomial n k)

theorem coordinateProjector_apply (n : ℕ) (k : Fin (n + 1)) (v : Vec n) :
    coordinateProjector n k v = Pi.single k (v k) := by
  classical
  ext j
  rw [coordinateProjector, polynomialOperator_apply]
  by_cases h : k = j
  · subst j
    rw [projectorPolynomial, Lagrange.eval_basis_self
      (eigenvalue_injective n).injOn (Finset.mem_univ k)]
    simp
  · rw [projectorPolynomial, Lagrange.eval_basis_of_ne h (Finset.mem_univ j)]
    simp [h]

theorem coordinateProjector_mem (n : ℕ) (W : Submodule ℂ (Vec n)) (hW : Invariant n W)
    (k : Fin (n + 1)) (v : Vec n) (hv : v ∈ W) : coordinateProjector n k v ∈ W := by
  apply Polynomial.aeval_apply_smul_mem_of_le_comap hv
  intro w hw
  exact hW _ _ hw

def basisVector (n : ℕ) (k : Fin (n + 1)) : Vec n := Pi.single k 1

theorem basisVector_mem_of_coordinate_ne_zero (n : ℕ) (W : Submodule ℂ (Vec n))
    (hW : Invariant n W) (v : Vec n) (hv : v ∈ W) (k : Fin (n + 1)) (hk : v k ≠ 0) :
    basisVector n k ∈ W := by
  have h := W.smul_mem (v k)⁻¹ (coordinateProjector_mem n W hW k v hv)
  rw [coordinateProjector_apply] at h
  simpa [basisVector, ← Pi.single_smul, hk] using h

theorem encode_basisVector (n : ℕ) (k : Fin (n + 1)) :
    encode n (basisVector n k) = monomialVector n k := by
  classical
  simp [basisVector, encode, Pi.single_apply]

/-- Evaluation at (1,0) reads the actual highest coefficient. -/
theorem eval_encode_highest (n : ℕ) (v : Vec n) :
    MvPolynomial.eval ![1, 0] (encode n v).val = v 0 := by
  classical
  rw [encode_coe]
  simp only [map_sum, smul_eq_C_mul, map_mul, eval_C, monomialVector_coe,
    eval_pow, eval_X, Matrix.cons_val_zero, Matrix.cons_val_one, one_pow, one_mul]
  rw [Finset.sum_eq_single (0 : Fin (n + 1))]
  · simp
  · intro b _ hb
    have hb' : b.val ≠ 0 := fun h => hb (Fin.ext h)
    simp [zero_pow hb']
  · simp

/-- A concrete native matrix with every entry nonzero. -/
def mixer : SU2 := SpecialUnitaryGroup.SU2.pythagoreanSU2

theorem mixer_highest (n : ℕ) (k : Fin (n + 1)) :
    action n mixer (basisVector n k) 0 =
      (3 / 5 : ℂ) ^ (n - k) * (4 / 5 : ℂ) ^ k.val := by
  rw [← eval_encode_highest n (action n mixer (basisVector n k)),
    encode_action, encode_basisVector]
  change MvPolynomial.eval ![1, 0] (substitute mixer.val (monomialVector n k).val) = _
  rw [monomialVector_coe]
  simp [substitute, mixer, SpecialUnitaryGroup.SU2.pythagoreanSU2, Fin.sum_univ_two]

theorem mixer_highest_ne_zero (n : ℕ) (k : Fin (n + 1)) :
    action n mixer (basisVector n k) 0 ≠ 0 := by
  rw [mixer_highest]
  exact mul_ne_zero (pow_ne_zero _ (by norm_num)) (pow_ne_zero _ (by norm_num))

theorem exponent_multinomial (n : ℕ) (k : Fin (n + 1)) :
    (exponent n k).multinomial = n.choose k.val := by
  rw [Finsupp.multinomial_eq_of_support_subset (Finset.subset_univ _),
    Finset.univ_fin2, Nat.binomial_eq_choose Fin.zero_ne_one]
  simp only [exponent_zero, exponent_one,
    Nat.sub_add_cancel (Nat.le_of_lt_succ k.isLt),
    Nat.choose_symm (Nat.le_of_lt_succ k.isLt)]

/-- The actual rational mixer has every monomial in the image of the highest monomial. -/
theorem mixer_highest_to_all (n : ℕ) (k : Fin (n + 1)) :
    action n mixer (basisVector n 0) k =
      (n.choose k.val : ℂ) * ((3 / 5 : ℂ) ^ (n - k) * (-4 / 5 : ℂ) ^ k.val) := by
  rw [action_apply, encode_basisVector]
  rw [monomialVector_coe]
  simp only [Fin.val_zero, Nat.sub_zero, pow_zero, mul_one, map_pow, substitute_X]
  simp_rw [← smul_eq_C_mul]
  rw [coeff_linearCombination_X_pow_of_fintype]
  have hd : (exponent n k).sum (fun _ m => m) = n := by
    rw [Finsupp.sum_fintype _ _ (fun _ => rfl), Fin.sum_univ_two]
    simp [Nat.sub_add_cancel (Nat.le_of_lt_succ k.isLt)]
  rw [if_pos hd, exponent_multinomial,
    Finsupp.prod_fintype _ _ (fun _ => pow_zero _)]
  simp [Fin.prod_univ_two, mixer, SpecialUnitaryGroup.SU2.pythagoreanSU2]

theorem mixer_highest_to_all_ne_zero (n : ℕ) (k : Fin (n + 1)) :
    action n mixer (basisVector n 0) k ≠ 0 := by
  rw [mixer_highest_to_all]
  apply mul_ne_zero
  · exact_mod_cast (Nat.choose_pos (Nat.le_of_lt_succ k.isLt)).ne'
  · exact mul_ne_zero (pow_ne_zero _ (by norm_num)) (pow_ne_zero _ (by norm_num))

/-- Every nonzero native-invariant complex subspace is the entire polynomial space. -/
theorem invariant_eq_top (n : ℕ) (W : Submodule ℂ (Vec n)) (hW : Invariant n W)
    (hne : W ≠ ⊥) : W = ⊤ := by
  classical
  obtain ⟨v, hv, hv0⟩ := (Submodule.ne_bot_iff W).mp hne
  have hex : ∃ k, v k ≠ 0 := by
    by_contra! h
    exact hv0 (funext h)
  obtain ⟨k, hk⟩ := hex
  have he := basisVector_mem_of_coordinate_ne_zero n W hW v hv k hk
  have h0 := basisVector_mem_of_coordinate_ne_zero n W hW
    (action n mixer (basisVector n k)) (hW mixer _ he) 0 (mixer_highest_ne_zero n k)
  have hall : ∀ j, basisVector n j ∈ W := fun j =>
    basisVector_mem_of_coordinate_ne_zero n W hW
      (action n mixer (basisVector n 0)) (hW mixer _ h0) j
      (mixer_highest_to_all_ne_zero n j)
  apply top_unique
  intro w _
  have hw : w = ∑ j, w j • basisVector n j := by
    ext j
    simp [basisVector, Pi.single_apply]
  rw [hw]
  exact W.sum_mem fun j _ => W.smul_mem _ (hall j)

theorem invariant_dichotomy (n : ℕ) (W : Submodule ℂ (Vec n)) (hW : Invariant n W) :
    W = ⊥ ∨ W = ⊤ := by
  by_cases h : W = ⊥
  · exact Or.inl h
  · exact Or.inr (invariant_eq_top n W hW h)

/-- Irreducibility of the actual native representation, in Mathlib's invariant-subspace sense. -/
theorem representation_irreducible (n : ℕ) :
    Representation.IsIrreducible (representation n) := by
  letI : Nontrivial (Subrepresentation (representation n)) :=
    ⟨⟨⊥, ⊤, fun h => (bot_ne_top : (⊥ : Submodule ℂ (Vec n)) ≠ ⊤)
      (congrArg Subrepresentation.toSubmodule h)⟩⟩
  apply IsSimpleOrder.of_forall_eq_top
  intro W hW
  apply Subrepresentation.toSubmodule_injective
  apply invariant_eq_top
  · intro U v hv
    exact W.apply_mem_toSubmodule U hv
  · intro h
    apply hW
    exact Subrepresentation.toSubmodule_injective h

theorem basisVector_ne_zero (n : ℕ) (k : Fin (n + 1)) : basisVector n k ≠ 0 := by
  intro h
  have hk := congrFun h k
  simp [basisVector] at hk

/-- The degree-zero endpoint is the genuine nonzero trivial representation. -/
theorem degree_zero_control :
    Representation.IsIrreducible (representation 0) ∧ basisVector 0 0 ≠ 0 ∧
      ∀ U : SU2, action 0 U (basisVector 0 0) = basisVector 0 0 :=
  ⟨representation_irreducible 0, basisVector_ne_zero 0 0,
    fun U => action_zero_degree U _⟩

/-- The highest coordinate line, before adding the non-diagonal native action. -/
def highestLine (n : ℕ) : Submodule ℂ (Vec n) where
  carrier := {v | ∀ k : Fin (n + 1), k ≠ 0 → v k = 0}
  zero_mem' := by simp
  add_mem' := by intro v w hv hw k hk; simp [hv k hk, hw k hk]
  smul_mem' := by intro a v hv k hk; simp [hv k hk]

theorem highest_basis_mem (n : ℕ) : basisVector n 0 ∈ highestLine n := by
  intro k hk
  simp [basisVector, hk.symm]

theorem highestLine_ne_bot (n : ℕ) : highestLine n ≠ ⊥ := by
  intro h
  have hm := highest_basis_mem n
  rw [h, Submodule.mem_bot] at hm
  exact basisVector_ne_zero n 0 hm

theorem highestLine_ne_top (n : ℕ) (hn : 0 < n) : highestLine n ≠ ⊤ := by
  intro h
  have hm : basisVector n (Fin.last n) ∈ highestLine n := by rw [h]; trivial
  have hk : (Fin.last n : Fin (n + 1)) ≠ 0 := by
    intro he
    have := congrArg Fin.val he
    simpa using hn.ne' this
  have hz := hm (Fin.last n) hk
  simp [basisVector] at hz

/-- Every angle in the actual diagonal circle preserves this proper line. -/
theorem circle_preserves_highestLine (n : ℕ) (t : ℝ) (v : Vec n)
    (hv : v ∈ highestLine n) :
    action n (SpecialUnitaryGroup.SU2.u1Subgroup t) v ∈ highestLine n := by
  intro k hk
  rw [circle_weights, hv k hk, mul_zero]

/-- The native rational mixer leaves the line whenever the degree is positive. -/
theorem mixer_leaves_highestLine (n : ℕ) (hn : 0 < n) :
    action n mixer (basisVector n 0) ∉ highestLine n := by
  intro h
  apply mixer_highest_to_all_ne_zero n (Fin.last n)
  apply h
  intro he
  have := congrArg Fin.val he
  exact hn.ne' this

/-- Distinct diagonal weights alone do not give native SU(2) irreducibility. -/
theorem diagonal_only_control (n : ℕ) (hn : 0 < n) :
    highestLine n ≠ ⊥ ∧ highestLine n ≠ ⊤ ∧
      (∀ t v, v ∈ highestLine n →
        action n (SpecialUnitaryGroup.SU2.u1Subgroup t) v ∈ highestLine n) ∧
      ¬ Invariant n (highestLine n) := by
  refine ⟨highestLine_ne_bot n, highestLine_ne_top n hn,
    circle_preserves_highestLine n, ?_⟩
  intro h
  exact mixer_leaves_highestLine n hn (h mixer _ (highest_basis_mem n))





assert_pure_kernel Invariant
assert_pure_kernel circleAngle
assert_pure_kernel eigenvalue
assert_pure_kernel circleOperator
assert_pure_kernel circleOperator_apply
assert_pure_kernel eigenvalue_factor
assert_pure_kernel eigenvalue_injective
assert_pure_kernel circleOperator_pow_apply
assert_pure_kernel polynomialOperator_apply
assert_pure_kernel projectorPolynomial
assert_pure_kernel coordinateProjector
assert_pure_kernel coordinateProjector_apply
assert_pure_kernel coordinateProjector_mem
assert_pure_kernel basisVector
assert_pure_kernel basisVector_mem_of_coordinate_ne_zero
assert_pure_kernel encode_basisVector
assert_pure_kernel eval_encode_highest
assert_pure_kernel mixer
assert_pure_kernel mixer_highest
assert_pure_kernel mixer_highest_ne_zero
assert_pure_kernel exponent_multinomial
assert_pure_kernel mixer_highest_to_all
assert_pure_kernel mixer_highest_to_all_ne_zero
assert_pure_kernel invariant_eq_top
assert_pure_kernel invariant_dichotomy
assert_pure_kernel representation_irreducible
assert_pure_kernel basisVector_ne_zero
assert_pure_kernel degree_zero_control
assert_pure_kernel highestLine
assert_pure_kernel highest_basis_mem
assert_pure_kernel highestLine_ne_bot
assert_pure_kernel highestLine_ne_top
assert_pure_kernel circle_preserves_highestLine
assert_pure_kernel mixer_leaves_highestLine
assert_pure_kernel diagonal_only_control

#check representation_irreducible
#check invariant_dichotomy
example : Representation.IsIrreducible (representation 1) := representation_irreducible 1
example : Representation.IsIrreducible (representation 2) := representation_irreducible 2

#print axioms eigenvalue_injective
#print axioms coordinateProjector_apply
#print axioms coordinateProjector_mem
#print axioms mixer_highest
#print axioms mixer_highest_to_all
#print axioms invariant_dichotomy
#print axioms representation_irreducible
#print axioms degree_zero_control
#print axioms diagonal_only_control
end PhysProof.SU2PolynomialIrreducibility
