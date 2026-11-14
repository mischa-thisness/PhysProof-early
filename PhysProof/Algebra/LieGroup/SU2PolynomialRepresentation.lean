import PhysProof.Algebra.LieGroup.Representations
import PhysProof.Algebra.LieGroup.SU2Sphere
import Mathlib.RingTheory.MvPolynomial.Homogeneous
import Mathlib.Topology.Algebra.MvPolynomial
import PhysProof.Util.AssertPureKernel

/-!
# Actual polynomial representations of SU(2)

Degree-n homogeneous polynomials carry the action obtained by replacing X_j by
sum_i U_ij X_i. Explicit monomial coordinates identify this space with SpinVec n.
The construction uses the native matrix action and preserves the original
representation interfaces. General irreducibility and Clebsch-Gordan decomposition
are proved in downstream modules (`SU2PolynomialIrreducibility`,
`SU2PolynomialClebschGordan`, and `SU2PolynomialUnitaryClebschGordan`).
-/

noncomputable section
open scoped BigOperators
open MvPolynomial

namespace PhysProof.SU2Irreps

/-- A spin label is a natural number encoding **twice** the spin.

`j : SpinLabel` represents spin `j/2`. So:
- `0` = spin 0 (trivial, dimension 1)
- `1` = spin 1/2 (fundamental, dimension 2)
- `2` = spin 1 (adjoint, dimension 3)
- `2*n` = integer spin n
- `2*n+1` = half-integer spin n + 1/2

This encoding avoids fractions while faithfully representing
the half-integer spin labels of SU(2) representation theory. -/
abbrev SpinLabel := ℕ

/-- The dimension of the spin-j representation: `dim(j) = 2j + 1`.

In the twice-spin encoding where `j` represents spin `j/2`,
this becomes `dim(j) = j + 1`. -/
def spinDim (j : SpinLabel) : ℕ := j + 1

/-- The set of admissible-spin labels in the Clebsch-Gordan decomposition
of `V_{j1} ⊗ V_{j2}`: from `|j1 - j2|` to `j1 + j2` in steps of 2. In
twice-spin encoding, this is `{|j1-j2|, |j1-j2|+2, |j1-j2|+4, ..., j1+j2}`,
with cardinality `min(j1, j2) + 1`. -/
def clebschGordanRange (j1 j2 : SpinLabel) : Finset ℕ :=
  (Finset.range (min j1 j2 + 1)).image
    (fun i => (max j1 j2 - min j1 j2) + 2 * i)

/-- Concrete basis index type `Fin (spinDim j)` for the spin-`j` carrier space
(`j + 1` magnetic basis states in twice-spin encoding). -/
abbrev SpinBasisIdx (j : SpinLabel) := Fin (spinDim j)

/-- Concrete complex spin-`j` representation vector space `SpinBasisIdx j → ℂ`
of dimension `spinDim j = j + 1`. -/
abbrev SpinVec (j : SpinLabel) := SpinBasisIdx j → ℂ

end PhysProof.SU2Irreps

namespace PhysProof.SU2PolynomialRepresentation

abbrev SU2 := SpecialUnitaryGroup 2
abbrev Poly := MvPolynomial (Fin 2) ℂ
abbrev Homogeneous (n : ℕ) := homogeneousSubmodule (Fin 2) ℂ n
/-- The existing SpinVec carrier with its dimension unfolded for numeral elaboration. -/
abbrev Vec (n : ℕ) := Fin (n + 1) → ℂ

/-- The exponent of X_0^(n-k) X_1^k. -/
def exponent (n : ℕ) (k : Fin (n + 1)) : Fin 2 →₀ ℕ :=
  Finsupp.single (0 : Fin 2) (n - k.val) + Finsupp.single (1 : Fin 2) k.val

@[simp] theorem exponent_zero (n : ℕ) (k : Fin (n + 1)) : exponent n k 0 = n - k := by
  simp [exponent]

@[simp] theorem exponent_one (n : ℕ) (k : Fin (n + 1)) : exponent n k 1 = k := by
  simp [exponent]

theorem exponent_degree (n : ℕ) (k : Fin (n + 1)) : (exponent n k).degree = n := by
  simp [Finsupp.degree_eq_sum, Fin.sum_univ_two, Nat.sub_add_cancel (Nat.le_of_lt_succ k.isLt)]

theorem exponent_injective (n : ℕ) : Function.Injective (exponent n) := by
  intro j k h
  apply Fin.ext
  simpa using congrArg (fun d : Fin 2 →₀ ℕ => d 1) h

theorem exponent_exhaustive (n : ℕ) (d : Fin 2 →₀ ℕ) (hd : d.degree = n) :
    ∃ k : Fin (n + 1), exponent n k = d := by
  have hs : d 0 + d 1 = n := by simpa [Finsupp.degree_eq_sum, Fin.sum_univ_two] using hd
  refine ⟨⟨d 1, by omega⟩, ?_⟩
  ext i
  fin_cases i <;> simp
  omega

/-- The actual monomial basis. -/
def monomialVector (n : ℕ) (k : Fin (n + 1)) : Homogeneous n :=
  ⟨monomial (exponent n k) 1, by
    exact isHomogeneous_monomial 1 (exponent_degree n k)⟩

/-- Expand coefficient vectors as actual homogeneous polynomials. -/
def encode (n : ℕ) : Vec n →ₗ[ℂ] Homogeneous n where
  toFun v := ∑ k : Fin (n + 1), v k • monomialVector n k
  map_add' v w := by simp [add_smul, Finset.sum_add_distrib]
  map_smul' c v := by simp [Finset.smul_sum, smul_smul]

/-- Read the actual monomial coefficients. -/
def decode (n : ℕ) : Homogeneous n →ₗ[ℂ] Vec n where
  toFun p k := p.val.coeff (exponent n k)
  map_add' p q := by ext k; simp
  map_smul' c p := by ext k; simp

@[simp] theorem decode_encode (n : ℕ) (v : Vec n) : decode n (encode n v) = v := by
  classical
  ext j
  simp [decode, encode, monomialVector, coeff_monomial, (exponent_injective n).eq_iff]

@[simp] theorem encode_decode (n : ℕ) (p : Homogeneous n) : encode n (decode n p) = p := by
  classical
  apply Subtype.ext
  ext d
  by_cases hd : d.degree = n
  · obtain ⟨k, rfl⟩ := exponent_exhaustive n d hd
    exact congrFun (decode_encode n (decode n p)) k
  · have he : ∀ k : Fin (n + 1), exponent n k ≠ d := by
      intro k h
      apply hd
      rw [← h, exponent_degree]
    simp [encode, decode, monomialVector, coeff_sum, coeff_monomial, he,
      p.property.coeff_eq_zero hd]

/-- A proved coordinate equivalence, with no cardinality-only permutation. -/
def coordinates (n : ℕ) : Homogeneous n ≃ₗ[ℂ] Vec n :=
  { decode n with invFun := encode n, left_inv := encode_decode n, right_inv := decode_encode n }

/-- The finite basis consists of the actual monomials, not only a dimension witness. -/
def monomialBasis (n : ℕ) : Module.Basis (Fin (n + 1)) ℂ (Homogeneous n) :=
  (Pi.basisFun ℂ (Fin (n + 1))).map (coordinates n).symm

@[simp] theorem monomialBasis_apply (n : ℕ) (k : Fin (n + 1)) :
    monomialBasis n k = monomialVector n k := by
  classical
  simp [monomialBasis, coordinates, encode]

instance homogeneousFinite (n : ℕ) : Module.Finite ℂ (Homogeneous n) :=
  (monomialBasis n).finiteDimensional_of_finite

/-- The actual polynomial representation space has dimension n+1. -/
theorem homogeneous_finrank (n : ℕ) : Module.finrank ℂ (Homogeneous n) = n + 1 := by
  simpa using Module.finrank_eq_card_basis (monomialBasis n)

/-- Matrix substitution on the whole polynomial algebra. -/
def substitute (A : Matrix (Fin 2) (Fin 2) ℂ) : Poly →ₐ[ℂ] Poly :=
  aeval (fun j => ∑ i : Fin 2, C (A i j) * X i)

@[simp] theorem substitute_X (A : Matrix (Fin 2) (Fin 2) ℂ) (j : Fin 2) :
    substitute A (X j) = ∑ i : Fin 2, C (A i j) * X i := by simp [substitute]

@[simp] theorem substitute_one : substitute (1 : Matrix (Fin 2) (Fin 2) ℂ) = AlgHom.id ℂ Poly := by
  apply MvPolynomial.algHom_ext
  intro j
  simp [substitute, Matrix.one_apply]

theorem substitute_mul (A B : Matrix (Fin 2) (Fin 2) ℂ) :
    substitute (A * B) = (substitute A).comp (substitute B) := by
  apply MvPolynomial.algHom_ext
  intro j
  simp [substitute, Matrix.mul_apply, Fin.sum_univ_two, mul_add, add_mul]
  ring

theorem substitute_homogeneous (A : Matrix (Fin 2) (Fin 2) ℂ) (n : ℕ)
    (p : Homogeneous n) : (substitute A p.val).IsHomogeneous n := by
  simpa [substitute, aeval_def] using! p.property.eval₂ C
    (fun j => ∑ i : Fin 2, C (A i j) * X i)
    (fun c => isHomogeneous_C _ c)
    (fun j => IsHomogeneous.sum _ _ 1 (fun i _ => isHomogeneous_C_mul_X _ _))

/-- The genuine homogeneous-polynomial action. -/
def polynomialAction (n : ℕ) (U : SU2) : Homogeneous n →ₗ[ℂ] Homogeneous n :=
  ((substitute U.val).toLinearMap.comp (Homogeneous n).subtype).codRestrict _
    (substitute_homogeneous U.val n)

/-- The resulting actual action on the existing concrete SpinVec carrier. -/
def action (n : ℕ) (U : SU2) : Vec n →ₗ[ℂ] Vec n :=
  (decode n).comp ((polynomialAction n U).comp (encode n))

@[simp] theorem action_one (n : ℕ) : action n 1 = LinearMap.id := by
  apply LinearMap.ext
  intro v
  funext k
  change decode n (polynomialAction n 1 (encode n v)) k = v k
  have h : polynomialAction n 1 (encode n v) = encode n v := by
    apply Subtype.ext
    exact congrArg (fun f : Poly →ₐ[ℂ] Poly => f (encode n v).val) substitute_one
  rw [h, decode_encode]

theorem action_mul (n : ℕ) (U V : SU2) :
    action n (U * V) = (action n U).comp (action n V) := by
  apply LinearMap.ext
  intro v
  funext k
  change decode n (polynomialAction n (U * V) (encode n v)) k =
    decode n (polynomialAction n U (encode n (decode n (polynomialAction n V (encode n v))))) k
  rw [encode_decode]
  have h : polynomialAction n (U * V) (encode n v) =
      polynomialAction n U (polynomialAction n V (encode n v)) := by
    apply Subtype.ext
    exact congrArg (fun f : Poly →ₐ[ℂ] Poly => f (encode n v).val) (substitute_mul U.val V.val)
  rw [h]

/-- A bundled representation of the actual native SU(2) group. -/
def representation (n : ℕ) : SU2 →* Module.End ℂ (SU2Irreps.SpinVec n) where
  toFun := action n
  map_one' := action_one n
  map_mul' := action_mul n

@[simp] theorem monomialVector_coe (n : ℕ) (k : Fin (n + 1)) :
    (monomialVector n k).val = X 0 ^ (n - k) * X 1 ^ (k : ℕ) := by
  change monomial (exponent n k) 1 = _
  rw [exponent, monomial_add_single, ← X_pow_eq_monomial]

theorem encode_coe (n : ℕ) (v : Vec n) :
    (encode n v).val = ∑ k : Fin (n + 1), v k • (monomialVector n k).val := by
  simp [encode]

theorem action_apply (n : ℕ) (U : SU2) (v : Vec n) (k : Fin (n + 1)) :
    action n U v k = (substitute U.val (encode n v).val).coeff (exponent n k) := rfl

theorem action_apply_sum (n : ℕ) (U : SU2) (v : Vec n) (k : Fin (n + 1)) :
    action n U v k = ∑ j : Fin (n + 1),
      v j * (substitute U.val (monomialVector n j).val).coeff (exponent n k) := by
  rw [action_apply, encode_coe]
  simp [map_sum, coeff_sum]

/-- Every coefficient of substitution is continuous in all matrix entries. -/
theorem continuous_coefficient (p : Poly) (d : Fin 2 →₀ ℕ) :
    Continuous (fun A : Matrix (Fin 2) (Fin 2) ℂ => (substitute A p).coeff d) := by
  classical
  induction p using MvPolynomial.induction_on generalizing d with
  | C c => simpa [substitute] using (continuous_const : Continuous
      (fun _ : Matrix (Fin 2) (Fin 2) ℂ => (C c : Poly).coeff d))
  | add p q hp hq => simpa using! (hp d).add (hq d)
  | mul_X p j hp =>
    simp only [map_mul, substitute_X, Fin.sum_univ_two, mul_add,
      show ∀ (A : Matrix (Fin 2) (Fin 2) ℂ) i,
        substitute A p * (C (A i j) * X i) = C (A i j) * (substitute A p * X i) by
          intros; ring, AddMonoidAlgebra.coeff_add, Finsupp.add_apply, coeff_C_mul, coeff_mul_X']
    apply Continuous.add
    · apply Continuous.mul
      · fun_prop
      · split_ifs <;> first | exact hp _ | exact continuous_const
    · apply Continuous.mul
      · fun_prop
      · split_ifs <;> first | exact hp _ | exact continuous_const

/-- Joint continuity in the native group topology and concrete coefficient vectors. -/
theorem continuous_action (n : ℕ) :
    Continuous (fun z : SU2 × Vec n => action n z.1 z.2) := by
  apply continuous_pi
  intro k
  simp only [action_apply_sum]
  apply continuous_finsetSum
  intro j _
  exact (continuous_apply j |>.comp continuous_snd).mul
    ((continuous_coefficient _ _).comp (continuous_subtype_val.comp continuous_fst))

/-- Degree one recovers the actual defining matrix representation, with its correct order. -/
theorem action_one_degree (U : SU2) (v : Vec 1) : action 1 U v = U.val.mulVec v := by
  ext k
  fin_cases k <;>
    simp [action_apply_sum, monomialVector_coe, Fin.sum_univ_two, substitute_X,
      exponent, Matrix.mulVec, dotProduct, AddMonoidAlgebra.coeff_add, Finsupp.add_apply,
      coeff_C_mul] <;> ring_nf

/-- Diagonal substitution acts by the actual monomial weights. -/
theorem substitute_diagonal (a b : ℂ) (n : ℕ) (k : Fin (n + 1)) :
    substitute !![a, 0; 0, b] (monomialVector n k).val =
      (a ^ (n - k) * b ^ (k : ℕ)) • (monomialVector n k).val := by
  rw [monomialVector_coe]
  simp [substitute, Fin.sum_univ_two, mul_pow, smul_eq_C_mul]
  ring

theorem action_of_diagonal (U : SU2) (a b : ℂ) (hU : U.val = !![a, 0; 0, b])
    (n : ℕ) (v : Vec n) (k : Fin (n + 1)) :
    action n U v k = (a ^ (n - k) * b ^ (k : ℕ)) * v k := by
  classical
  rw [action_apply_sum]
  simp_rw [hU, substitute_diagonal]
  simp [monomialVector, coeff_monomial, (exponent_injective n).eq_iff]
  ring

/-- The full native diagonal circle, for every real angle and every coefficient. -/
theorem circle_weights (t : ℝ) (n : ℕ) (v : Vec n) (k : Fin (n + 1)) :
    action n (SpecialUnitaryGroup.SU2.u1Subgroup t) v k =
      (Complex.exp (t * Complex.I) ^ (n - k) *
        Complex.exp (-t * Complex.I) ^ (k : ℕ)) * v k := by
  apply action_of_diagonal
  ext i j
  fin_cases i <;> fin_cases j <;>
    (apply Complex.ext <;>
      simp [SpecialUnitaryGroup.SU2.u1Subgroup, Complex.exp_re, Complex.exp_im])

/-- The actual central element acts with degree parity. -/
theorem central_parity (n : ℕ) (v : Vec n) :
    action n SpecialUnitaryGroup.SU2.negOne v = (-1 : ℂ) ^ n • v := by
  ext k
  have h : SpecialUnitaryGroup.SU2.negOne.val = !![-1, 0; 0, -1] := by
    ext i j
    fin_cases i <;> fin_cases j <;> simp [SpecialUnitaryGroup.SU2.negOne]
  rw [action_of_diagonal _ (-1) (-1) h]
  simp only [Pi.smul_apply, smul_eq_mul, ← pow_add,
    Nat.sub_add_cancel (Nat.le_of_lt_succ k.isLt)]

/-- The circle weights as a single exponential with integer weight n-2k. -/
theorem circle_weight_exponential (t : ℝ) (n : ℕ) (v : Vec n) (k : Fin (n + 1)) :
    action n (SpecialUnitaryGroup.SU2.u1Subgroup t) v k =
      Complex.exp (((n : ℂ) - 2 * k.val) * t * Complex.I) * v k := by
  rw [circle_weights, ← Complex.exp_nat_mul, ← Complex.exp_nat_mul, ← Complex.exp_add]
  congr 2
  rw [Nat.cast_sub (Nat.le_of_lt_succ k.isLt)]
  ring

theorem encode_action (n : ℕ) (U : SU2) (v : Vec n) :
    encode n (action n U v) = polynomialAction n U (encode n v) :=
  encode_decode n _

theorem encode_two (v : Vec 2) :
    (encode 2 v).val = C (v 0) * X 0 ^ 2 + C (v 1) * (X 0 * X 1) + C (v 2) * X 1 ^ 2 := by
  simp [encode_coe, Fin.sum_univ_succ, smul_eq_C_mul]
  ring

/-- All three coefficients of the genuine quadratic representation. -/
theorem action_two (U : SU2) (v : Vec 2) : action 2 U v =
    ![U.val 0 0 ^ 2 * v 0 + U.val 0 0 * U.val 0 1 * v 1 + U.val 0 1 ^ 2 * v 2,
      2 * U.val 0 0 * U.val 1 0 * v 0 +
        (U.val 0 0 * U.val 1 1 + U.val 1 0 * U.val 0 1) * v 1 +
        2 * U.val 0 1 * U.val 1 1 * v 2,
      U.val 1 0 ^ 2 * v 0 + U.val 1 0 * U.val 1 1 * v 1 + U.val 1 1 ^ 2 * v 2] := by
  apply (coordinates 2).symm.injective
  change encode 2 (action 2 U v) = encode 2 _
  rw [encode_action]
  apply Subtype.ext
  change substitute U.val (encode 2 v).val = _
  rw [encode_two, encode_two]
  simp [substitute, Fin.sum_univ_two, map_ofNat, Matrix.cons_val_two,
    Matrix.vecHead, Matrix.vecTail]
  ring

/-- Real positive normalization of the middle quadratic monomial. -/
def sqrtTwo : ℂ := (Real.sqrt 2 : ℝ)

theorem sqrtTwo_sq : sqrtTwo ^ 2 = 2 := by
  unfold sqrtTwo
  exact_mod_cast Real.sq_sqrt (show (0 : ℝ) ≤ 2 by norm_num)

theorem sqrtTwo_ne_zero : sqrtTwo ≠ 0 := by
  intro h
  have := sqrtTwo_sq
  rw [h] at this
  norm_num at this

@[simp] theorem star_sqrtTwo : star sqrtTwo = sqrtTwo := by simp [sqrtTwo]

@[simp] theorem conj_sqrtTwo : starRingEnd ℂ sqrtTwo = sqrtTwo := by simp [sqrtTwo]

/-- Normalized quadratic coefficients: X_0², sqrt(2) X_0 X_1, X_1². -/
def normalize (v : Vec 2) : Vec 2 := ![v 0, sqrtTwo * v 1, v 2]

def denormalize (v : Vec 2) : Vec 2 := ![v 0, v 1 / sqrtTwo, v 2]

@[simp] theorem normalize_denormalize (v : Vec 2) : normalize (denormalize v) = v := by
  ext k
  fin_cases k <;> simp [normalize, denormalize]
  field_simp [sqrtTwo_ne_zero]

@[simp] theorem denormalize_normalize (v : Vec 2) : denormalize (normalize v) = v := by
  ext k
  fin_cases k <;> simp [normalize, denormalize, sqrtTwo_ne_zero]

/-- The actual degree-two action in its normalized monomial basis. -/
def tripletAction (U : SU2) (v : Vec 2) : Vec 2 :=
  denormalize (action 2 U (normalize v))

theorem triplet_polynomial_intertwiner (U : SU2) (v : Vec 2) :
    encode 2 (normalize (tripletAction U v)) = polynomialAction 2 U (encode 2 (normalize v)) := by
  simp only [tripletAction, normalize_denormalize, encode_action]

/-- Two fundamental factors with their standard tensor-product inner product. -/
abbrev TensorVec := EuclideanSpace ℂ (Fin 2 × Fin 2)
abbrev CoupledVec := EuclideanSpace ℂ (Fin 4)

/-- Actual tensor action on every pair of fundamental coordinates. -/
def tensorAction (U : SU2) (q : TensorVec) : TensorVec :=
  WithLp.toLp 2 (fun ij => ∑ a : Fin 2, ∑ b : Fin 2,
    U.val ij.1 a * U.val ij.2 b * q (a, b))

/-- Singlet first, followed by the three normalized symmetric states. -/
def couple : TensorVec →ₗ[ℂ] CoupledVec where
  toFun q := WithLp.toLp 2 ![(q (0, 1) - q (1, 0)) / sqrtTwo,
    q (0, 0), (q (0, 1) + q (1, 0)) / sqrtTwo, q (1, 1)]
  map_add' q r := by ext k; fin_cases k <;> simp <;> ring
  map_smul' c q := by ext k; fin_cases k <;> simp <;> ring

/-- The inverse takes the sum and difference of singlet and middle triplet coordinates. -/
def uncouple (c : CoupledVec) : TensorVec :=
  WithLp.toLp 2 (fun ij => !![c 1, (c 0 + c 2) / sqrtTwo;
    (c 2 - c 0) / sqrtTwo, c 3] ij.1 ij.2)

@[simp] theorem uncouple_couple (q : TensorVec) : uncouple (couple q) = q := by
  ext ij
  rcases ij with ⟨i, j⟩
  fin_cases i <;> fin_cases j <;> simp [uncouple, couple]
  all_goals field_simp [sqrtTwo_ne_zero]; simp only [sqrtTwo_sq]; ring

@[simp] theorem couple_uncouple (c : CoupledVec) : couple (uncouple c) = c := by
  ext k
  fin_cases k <;> simp [uncouple, couple]
  all_goals field_simp [sqrtTwo_ne_zero]; simp only [sqrtTwo_sq]; ring

/-- The explicit invertible singlet-triplet transform. -/
def coupleEquiv : TensorVec ≃ₗ[ℂ] CoupledVec :=
  { couple with invFun := uncouple, left_inv := uncouple_couple, right_inv := couple_uncouple }

/-- The singlet-triplet map preserves the actual Hilbert inner product. -/
theorem couple_inner (q r : TensorVec) :
    inner ℂ (couple q) (couple r) = inner ℂ q r := by
  simp [PiLp.inner_apply, couple, Fin.sum_univ_succ, Fintype.sum_prod_type,
    RCLike.inner_apply, map_div₀]
  field_simp [sqrtTwo_ne_zero]
  simp only [sqrtTwo_sq]
  ring

/-- The actual unitary Clebsch-Gordan transform for two fundamental factors. -/
def coupleUnitary : TensorVec ≃ₗᵢ[ℂ] CoupledVec :=
  coupleEquiv.isometryOfInner couple_inner

/-- The direct sum of the trivial line and the actual normalized quadratic action. -/
def coupledAction (U : SU2) (c : CoupledVec) : CoupledVec :=
  let v := tripletAction U ![c 1, c 2, c 3]
  WithLp.toLp 2 ![c 0, v 0, v 1, v 2]

/-- The unitary transform intertwines actual actions for every native SU(2) matrix. -/
theorem couple_intertwines (U : SU2) (q : TensorVec) :
    couple (tensorAction U q) = coupledAction U (couple q) := by
  have hd : U.val 0 0 * U.val 1 1 - U.val 0 1 * U.val 1 0 = 1 := by
    simpa only [Matrix.det_fin_two] using U.property.2
  ext k
  fin_cases k <;>
    simp [couple, tensorAction, coupledAction, tripletAction, action_two,
      normalize, denormalize, Fin.sum_univ_two]
  · field_simp [sqrtTwo_ne_zero]
    linear_combination (q (0, 1) - q (1, 0)) * hd
  all_goals field_simp [sqrtTwo_ne_zero]; ring

/-- On pure tensors the finite-coordinate action is exactly the product of native actions. -/
theorem tensorAction_pure (U : SU2) (v w : Vec 1) :
    tensorAction U (WithLp.toLp 2 (fun ij : Fin 2 × Fin 2 => v ij.1 * w ij.2)) =
      WithLp.toLp 2 (fun ij : Fin 2 × Fin 2 =>
        action 1 U v ij.1 * action 1 U w ij.2) := by
  ext ij
  simp [tensorAction, action_one_degree, Matrix.mulVec, dotProduct, Fin.sum_univ_two]
  ring

/-- Degree zero is the trivial representation, on all vectors. -/
theorem action_zero_degree (U : SU2) (v : Vec 0) : action 0 U v = v := by
  ext k
  fin_cases k
  simp [action_apply_sum, monomialVector_coe, exponent]

/-- A nonzero actual singlet, with its normalization inherited from the unitary map. -/
def singlet : TensorVec := uncouple (WithLp.toLp 2 ![1, 0, 0, 0])

theorem singlet_nonzero : singlet ≠ 0 := by
  intro h
  have hc := congrArg couple h
  have hz : couple singlet = WithLp.toLp 2 ![1, 0, 0, 0] := couple_uncouple _
  rw [hz, map_zero] at hc
  have := congrArg (fun c : CoupledVec => c 0) hc
  norm_num at this

theorem singlet_fixed (U : SU2) : tensorAction U singlet = singlet := by
  apply coupleEquiv.injective
  change couple (tensorAction U singlet) = couple singlet
  rw [couple_intertwines]
  change coupledAction U (couple (uncouple _)) = couple (uncouple _)
  rw [couple_uncouple]
  ext k
  fin_cases k <;> simp [coupledAction, tripletAction, action_two, normalize, denormalize]

theorem triplet_quarterTurn :
    tripletAction SpecialUnitaryGroup.SU2.pauliJ ![1, 0, 0] = ![0, 0, 1] := by
  rw [tripletAction, action_two]
  ext k
  fin_cases k <;>
    simp [tripletAction, action_two, normalize, denormalize, SpecialUnitaryGroup.SU2.pauliJ]

theorem odd_center_control :
    action 1 SpecialUnitaryGroup.SU2.negOne ![1, 0] = ![-1, 0] := by
  rw [central_parity]
  ext k
  fin_cases k <;> simp

theorem even_center_control (v : Vec 2) : action 2 SpecialUnitaryGroup.SU2.negOne v = v := by
  rw [central_parity]
  norm_num

/-- A standard product-basis state. -/
def productBasis (ij : Fin 2 × Fin 2) : TensorVec :=
  WithLp.toLp 2 (Pi.single ij 1)

theorem quarterTurn_product_diagonal (ij : Fin 2 × Fin 2) :
    tensorAction SpecialUnitaryGroup.SU2.pauliJ (productBasis ij) ij = 0 := by
  rcases ij with ⟨i, j⟩
  fin_cases i <;> fin_cases j <;>
    norm_num [tensorAction, productBasis, SpecialUnitaryGroup.SU2.pauliJ,
      Fin.sum_univ_two, Pi.single_apply]

/-- A coordinate permutation alone cannot be a fundamental singlet-triplet intertwiner. -/
theorem no_coordinate_permutation_intertwiner (e : (Fin 2 × Fin 2) ≃ Fin 4) :
    ∃ U : SU2, ∃ q : TensorVec,
      WithLp.toLp 2 (fun k => tensorAction U q (e.symm k)) ≠
        coupledAction U (WithLp.toLp 2 (fun k => q (e.symm k))) := by
  refine ⟨SpecialUnitaryGroup.SU2.pauliJ, productBasis (e.symm 0), ?_⟩
  intro h
  have hc := congrArg (fun c : CoupledVec => c 0) h
  change tensorAction SpecialUnitaryGroup.SU2.pauliJ (productBasis (e.symm 0))
    (e.symm 0) = productBasis (e.symm 0) (e.symm 0) at hc
  rw [quarterTurn_product_diagonal] at hc
  simp [productBasis] at hc

assert_pure_kernel SU2
assert_pure_kernel Poly
assert_pure_kernel Homogeneous
assert_pure_kernel Vec
assert_pure_kernel exponent
assert_pure_kernel exponent_zero
assert_pure_kernel exponent_one
assert_pure_kernel exponent_degree
assert_pure_kernel exponent_injective
assert_pure_kernel exponent_exhaustive
assert_pure_kernel monomialVector
assert_pure_kernel encode
assert_pure_kernel decode
assert_pure_kernel decode_encode
assert_pure_kernel encode_decode
assert_pure_kernel coordinates
assert_pure_kernel monomialBasis
assert_pure_kernel monomialBasis_apply
assert_pure_kernel homogeneousFinite
assert_pure_kernel homogeneous_finrank
assert_pure_kernel substitute
assert_pure_kernel substitute_X
assert_pure_kernel substitute_one
assert_pure_kernel substitute_mul
assert_pure_kernel substitute_homogeneous
assert_pure_kernel polynomialAction
assert_pure_kernel action
assert_pure_kernel action_one
assert_pure_kernel action_mul
assert_pure_kernel representation
assert_pure_kernel monomialVector_coe
assert_pure_kernel encode_coe
assert_pure_kernel action_apply
assert_pure_kernel action_apply_sum
assert_pure_kernel continuous_coefficient
assert_pure_kernel continuous_action
assert_pure_kernel action_one_degree
assert_pure_kernel substitute_diagonal
assert_pure_kernel action_of_diagonal
assert_pure_kernel circle_weights
assert_pure_kernel central_parity
assert_pure_kernel circle_weight_exponential
assert_pure_kernel encode_action
assert_pure_kernel encode_two
assert_pure_kernel action_two
assert_pure_kernel sqrtTwo
assert_pure_kernel sqrtTwo_sq
assert_pure_kernel sqrtTwo_ne_zero
assert_pure_kernel star_sqrtTwo
assert_pure_kernel conj_sqrtTwo
assert_pure_kernel normalize
assert_pure_kernel denormalize
assert_pure_kernel normalize_denormalize
assert_pure_kernel denormalize_normalize
assert_pure_kernel tripletAction
assert_pure_kernel triplet_polynomial_intertwiner
assert_pure_kernel TensorVec
assert_pure_kernel CoupledVec
assert_pure_kernel tensorAction
assert_pure_kernel couple
assert_pure_kernel uncouple
assert_pure_kernel uncouple_couple
assert_pure_kernel couple_uncouple
assert_pure_kernel coupleEquiv
assert_pure_kernel couple_inner
assert_pure_kernel coupleUnitary
assert_pure_kernel coupledAction
assert_pure_kernel couple_intertwines
assert_pure_kernel tensorAction_pure
assert_pure_kernel action_zero_degree
assert_pure_kernel singlet
assert_pure_kernel singlet_nonzero
assert_pure_kernel singlet_fixed
assert_pure_kernel triplet_quarterTurn
assert_pure_kernel odd_center_control
assert_pure_kernel even_center_control
assert_pure_kernel productBasis
assert_pure_kernel quarterTurn_product_diagonal
assert_pure_kernel no_coordinate_permutation_intertwiner

#check representation
#check coupleUnitary
#print axioms coordinates
#print axioms homogeneous_finrank
#print axioms representation
#print axioms continuous_action
#print axioms circle_weight_exponential
#print axioms central_parity
#print axioms coupleUnitary
#print axioms couple_intertwines
#print axioms singlet_fixed
#print axioms no_coordinate_permutation_intertwiner

end PhysProof.SU2PolynomialRepresentation
