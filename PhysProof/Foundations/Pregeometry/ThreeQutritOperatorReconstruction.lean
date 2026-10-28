import PhysProof.Foundations.Pregeometry.ThreeQutritErasureCode
import Mathlib.LinearAlgebra.Matrix.Kronecker

/-!
# The same logical operator on three different boundary pairs

Use the actual three-qutrit encoder and its reversible decoders to construct
physical pair operators. Reconstruction means an equality of actual matrices
through the encoder. Single-site operators have only scalar compression onto
the code. No operator-reconstruction or error-correction premise is assumed.

The representatives preserve products, adjoints and identity. They implement a
noncommutative logical algebra, yet all their compressed commutators with
single-site operators vanish. The three representatives of one population
observable are genuinely different matrices: they agree on the code and take
values zero, minus one and one on the same off-code basis vector. This makes
redundant reconstruction concrete without identifying the full physical space
with the code.

This is the finite three-qutrit example of Harlow, arXiv:1607.03901v2, §2 and
Theorem 3.1(2–3), and the local operator-pushing mechanism of Pastawski et al.,
arXiv:1503.06237v2, §5.3. It proves no general network or continuum duality.
-/

noncomputable section
open scoped BigOperators Kronecker ComplexConjugate
namespace PhysProof.ThreeQutritOperatorReconstruction
open FourQutritPerfectTensor ThreeQutritErasureCode

/-- Logical and auxiliary coordinates on the surviving pair, followed by the erased site. -/
def jointDecoder (k : Fin 3) : (Pair × Qutrit) ≃ Triple :=
  ((decoder k).prodCongr (Equiv.refl Qutrit)).trans (split k)

/-- The actual tensor encoder in reversible decoder coordinates. -/
theorem encoder_joint (k : Fin 3) (x : Pair × Qutrit) (a : Qutrit) :
    encoder (jointDecoder k x) a =
      if x.1.1 = a ∧ x.2 = x.1.2 then (Real.sqrt 3 : ℂ)⁻¹ else 0 := by
  change encoder (split k (decoder k x.1, x.2)) a = _
  simp only [encoder_logical, decoder_constraint]
  by_cases hs : x.2 = x.1.2
  · rw [hs, decoder_logical]
  · simp [hs]

/-- The logical matrix acts on the decoded logical factor and leaves its auxiliary factor alone. -/
def pairOperator (k : Fin 3) (A : Matrix Qutrit Qutrit ℂ) : Matrix Pair Pair ℂ :=
  (A ⊗ₖ (1 : Matrix Qutrit Qutrit ℂ)).submatrix (decoder k).symm (decoder k).symm

/-- A physical operator on the surviving pair tensored with the identity on the erased site. -/
def liftPair (k : Fin 3) (B : Matrix Pair Pair ℂ) : Matrix Triple Triple ℂ :=
  (B ⊗ₖ (1 : Matrix Qutrit Qutrit ℂ)).submatrix (split k).symm (split k).symm

def reconstruct (k : Fin 3) (A : Matrix Qutrit Qutrit ℂ) : Matrix Triple Triple ℂ :=
  liftPair k (pairOperator k A)

theorem reconstruct_joint (k : Fin 3) (A : Matrix Qutrit Qutrit ℂ)
    (x y : Pair × Qutrit) :
    reconstruct k A (jointDecoder k x) (jointDecoder k y) =
      A x.1.1 y.1.1 * (if x.1.2 = y.1.2 then 1 else 0) *
        (if x.2 = y.2 then 1 else 0) := by
  simp [reconstruct, liftPair, pairOperator, jointDecoder, Matrix.submatrix_apply,
    Matrix.one_apply]

/-- Each of the three physical pairs implements the same logical action on the code. -/
theorem reconstruct_encoder (k : Fin 3) (A : Matrix Qutrit Qutrit ℂ) :
    reconstruct k A * encoder = encoder * A := by
  ext x a
  obtain ⟨x, rfl⟩ := (jointDecoder k).surjective x
  simp only [Matrix.mul_apply]
  rw [← (jointDecoder k).sum_comp]
  simp [reconstruct_joint, encoder_joint, Fintype.sum_prod_type,
    ite_and, ite_mul, mul_ite, mul_comm]

/-- Compression recovers the actual logical matrix, not only its expectation on basis states. -/
theorem reconstruct_compression (k : Fin 3) (A : Matrix Qutrit Qutrit ℂ) :
    encoder.conjTranspose * reconstruct k A * encoder = A := by
  rw [Matrix.mul_assoc, reconstruct_encoder, ← Matrix.mul_assoc, encoder_isometry,
    Matrix.one_mul]

/-- Adjoint compatibility makes Hermitian logical matrices into Hermitian physical matrices. -/
theorem reconstruct_adjoint (k : Fin 3) (A : Matrix Qutrit Qutrit ℂ) :
    (reconstruct k A).conjTranspose = reconstruct k A.conjTranspose := by
  simp [reconstruct, liftPair, pairOperator, Matrix.conjTranspose_submatrix,
    Matrix.conjTranspose_kronecker]

/-- Every actual one-site matrix, with identity on the two complementary sites. -/
def liftSingle (k : Fin 3) (B : Matrix Qutrit Qutrit ℂ) : Matrix Triple Triple ℂ :=
  ((1 : Matrix Pair Pair ℂ) ⊗ₖ B).submatrix (split k).symm (split k).symm

theorem liftSingle_joint (k : Fin 3) (B : Matrix Qutrit Qutrit ℂ)
    (x y : Pair × Qutrit) :
    liftSingle k B (jointDecoder k x) (jointDecoder k y) =
      (if x.1 = y.1 then 1 else 0) * B x.2 y.2 := by
  simp [liftSingle, jointDecoder, Matrix.submatrix_apply, Matrix.one_apply]

theorem liftSingle_encoder_entry (k : Fin 3) (B : Matrix Qutrit Qutrit ℂ)
    (x : Pair × Qutrit) (a : Qutrit) :
    (liftSingle k B * encoder) (jointDecoder k x) a =
      if x.1.1 = a then (Real.sqrt 3 : ℂ)⁻¹ * B x.2 x.1.2 else 0 := by
  rw [Matrix.mul_apply, ← (jointDecoder k).sum_comp]
  simp [liftSingle_joint, encoder_joint, Fintype.sum_prod_type,
    ite_and, ite_mul, mul_ite, Prod.ext_iff, mul_comm]

/-- A single physical site sees only the normalized trace of an observable on the code. -/
theorem single_compression (k : Fin 3) (B : Matrix Qutrit Qutrit ℂ) :
    encoder.conjTranspose * liftSingle k B * encoder = (B.trace / 3) • 1 := by
  rw [Matrix.mul_assoc]
  ext a b
  rw [Matrix.mul_apply, ← (jointDecoder k).sum_comp]
  have hs : (Real.sqrt 3 : ℂ)⁻¹ * (Real.sqrt 3 : ℂ)⁻¹ = 1 / 3 := by
    simpa only [map_inv₀, Complex.conj_ofReal] using scale_sq
  by_cases hab : a = b
  · subst b
    suffices hh : ∑ x, (Real.sqrt 3 : ℂ)⁻¹ * ((Real.sqrt 3 : ℂ)⁻¹ * B x x) =
        (∑ x, B x x) / 3 by
      simpa [Matrix.conjTranspose_apply, encoder_joint, liftSingle_encoder_entry,
        Fintype.sum_prod_type, ite_and, apply_ite, ite_mul,
        Matrix.smul_apply, Matrix.trace, Matrix.diag] using hh
    simp_rw [← mul_assoc, hs]
    rw [← Finset.mul_sum]
    ring
  · simp [Matrix.conjTranspose_apply, encoder_joint, liftSingle_encoder_entry,
      Fintype.sum_prod_type, ite_and, apply_ite, ite_mul, hab, Ne.symm hab]

/-- The reconstruction preserves products on the full physical carrier. -/
theorem reconstruct_mul (k : Fin 3) (A B : Matrix Qutrit Qutrit ℂ) :
    reconstruct k (A * B) = reconstruct k A * reconstruct k B := by
  simp [reconstruct, liftPair, pairOperator, Matrix.submatrix_mul_equiv,
    ← Matrix.mul_kronecker_mul]

/-- The identity observable is represented by the physical identity. -/
theorem reconstruct_one (k : Fin 3) : reconstruct k 1 = 1 := by
  simp [reconstruct, liftPair, pairOperator]

/-- Hermiticity is earned for every represented observable. -/
theorem reconstruct_hermitian (k : Fin 3) {A : Matrix Qutrit Qutrit ℂ}
    (hA : A.IsHermitian) : (reconstruct k A).IsHermitian := by
  change (reconstruct k A).conjTranspose = reconstruct k A
  rw [reconstruct_adjoint, hA]

/-- The represented pair observable commutes with every operator on the erased site. -/
theorem pair_commutes_with_erased (k : Fin 3) (A B : Matrix Qutrit Qutrit ℂ) :
    reconstruct k A * liftSingle k B = liftSingle k B * reconstruct k A := by
  simp [reconstruct, liftPair, liftSingle, Matrix.submatrix_mul_equiv,
    ← Matrix.mul_kronecker_mul]

/-- Reconstruction is linear in the observable. -/
theorem reconstruct_add (k : Fin 3) (A B : Matrix Qutrit Qutrit ℂ) :
    reconstruct k (A + B) = reconstruct k A + reconstruct k B := by
  simp [reconstruct, liftPair, pairOperator, Matrix.add_kronecker, Matrix.submatrix_add]

theorem reconstruct_smul (k : Fin 3) (c : ℂ) (A : Matrix Qutrit Qutrit ℂ) :
    reconstruct k (c • A) = c • reconstruct k A := by
  simp [reconstruct, liftPair, pairOperator, Matrix.smul_kronecker, Matrix.submatrix_smul]

/-- A one-site operator can implement a logical operator only when it is scalar. -/
theorem single_reconstruction_scalar (k : Fin 3) (A B : Matrix Qutrit Qutrit ℂ)
    (h : liftSingle k B * encoder = encoder * A) : A = (B.trace / 3) • 1 := by
  have hc := congrArg (fun M => encoder.conjTranspose * M) h
  simpa only [← Matrix.mul_assoc, single_compression, encoder_isometry,
    Matrix.one_mul] using hc.symm

/-- A transition observable on logical levels zero and one. -/
def logicalX : Matrix Qutrit Qutrit ℂ := fun a b =>
  if (a = 0 ∧ b = 1) ∨ (a = 1 ∧ b = 0) then 1 else 0

/-- A population-difference observable on the same logical levels. -/
def logicalZ : Matrix Qutrit Qutrit ℂ :=
  Matrix.diagonal (fun a => if a = 0 then 1 else if a = 1 then -1 else 0)

theorem logicalX_hermitian : logicalX.IsHermitian := by
  apply Matrix.IsHermitian.ext
  intro a b
  simp [logicalX, or_comm, and_comm]

theorem logicalZ_hermitian : logicalZ.IsHermitian := by
  apply Matrix.isHermitian_diagonal_iff.mpr
  intro a
  change star (if a = 0 then (1 : ℂ) else if a = 1 then -1 else 0) = _
  split_ifs <;> simp

/-- The reconstructed algebra is quantum: these logical observables do not commute. -/
theorem logical_noncommuting : logicalX * logicalZ ≠ logicalZ * logicalX := by
  intro h
  have he := congrArg (fun M : Matrix Qutrit Qutrit ℂ => M 0 1) h
  norm_num [logicalX, logicalZ, Matrix.mul_diagonal, Matrix.diagonal_mul] at he

/-- Even on the code, representing the two observables on different pairs retains noncommutation. -/
theorem pair_noncommuting_on_code (k l : Fin 3) :
    reconstruct k logicalX * reconstruct l logicalZ * encoder ≠
      reconstruct l logicalZ * reconstruct k logicalX * encoder := by
  intro h
  have hc := congrArg (fun M => encoder.conjTranspose * M) h
  have hl (i j : Fin 3) (A B : Matrix Qutrit Qutrit ℂ) :
      encoder.conjTranspose * (reconstruct i A * reconstruct j B * encoder) = A * B := by
    rw [Matrix.mul_assoc (reconstruct i A), reconstruct_encoder,
      ← Matrix.mul_assoc (reconstruct i A), reconstruct_encoder,
      ← Matrix.mul_assoc, ← Matrix.mul_assoc, encoder_isometry, Matrix.one_mul]
  exact logical_noncommuting (by simpa only [hl] using hc)

/-- No one-site matrix can represent the non-scalar transition observable on the code. -/
theorem no_single_logicalX (k : Fin 3) :
    ¬ ∃ B : Matrix Qutrit Qutrit ℂ, liftSingle k B * encoder = encoder * logicalX := by
  rintro ⟨B, h⟩
  have he := congrArg (fun M : Matrix Qutrit Qutrit ℂ => M 0 1)
    (single_reconstruction_scalar k logicalX B h)
  norm_num [logicalX, Matrix.smul_apply, Matrix.one_apply] at he

/-- The adjoint reconstruction identity also controls matrix elements from the left. -/
theorem encoder_adjoint_reconstruct (k : Fin 3) (A : Matrix Qutrit Qutrit ℂ) :
    encoder.conjTranspose * reconstruct k A = A * encoder.conjTranspose := by
  have h := congrArg Matrix.conjTranspose (reconstruct_encoder k A.conjTranspose)
  simpa only [Matrix.conjTranspose_mul, reconstruct_adjoint,
    Matrix.conjTranspose_conjTranspose] using h

/-- Every logical observable commutes with every one-site observable after code compression.
This is a matrix-element statement; it does not assert commutation on the full carrier. -/
theorem compressed_commutator_single (k l : Fin 3) (A B : Matrix Qutrit Qutrit ℂ) :
    encoder.conjTranspose *
      (reconstruct k A * liftSingle l B - liftSingle l B * reconstruct k A) * encoder = 0 := by
  have hleft : encoder.conjTranspose * (reconstruct k A * liftSingle l B) * encoder =
      A * ((B.trace / 3) • 1) := by
    rw [← Matrix.mul_assoc, encoder_adjoint_reconstruct]
    simpa only [Matrix.mul_assoc] using congrArg (fun M => A * M) (single_compression l B)
  have hright : encoder.conjTranspose * (liftSingle l B * reconstruct k A) * encoder =
      ((B.trace / 3) • 1) * A := by
    calc
      _ = encoder.conjTranspose * liftSingle l B * (reconstruct k A * encoder) := by
        simp only [Matrix.mul_assoc]
      _ = encoder.conjTranspose * liftSingle l B * (encoder * A) := by
        rw [reconstruct_encoder]
      _ = _ := by rw [← Matrix.mul_assoc, single_compression]
  rw [Matrix.mul_sub, Matrix.sub_mul, hleft, hright]
  simp

/-- Different pair representations agree on every encoded vector. -/
theorem representation_difference_annihilates_code (k l : Fin 3)
    (A : Matrix Qutrit Qutrit ℂ) :
    (reconstruct k A - reconstruct l A) * encoder = 0 := by
  rw [Matrix.sub_mul, reconstruct_encoder, reconstruct_encoder, sub_self]

/-- The comparison basis vector is orthogonal to every column of the actual encoder. -/
theorem off_code_encoder_zero (a : Qutrit) : encoder (0, (0, 1)) a = 0 := by
  norm_num [encoder_logical]

/-- On the same off-code basis vector the three representatives have different diagonal entries. -/
theorem off_code_diagonal_control :
    reconstruct 0 logicalZ (0, (0, 1)) (0, (0, 1)) = 0 ∧
    reconstruct 1 logicalZ (0, (0, 1)) (0, (0, 1)) = -1 ∧
    reconstruct 2 logicalZ (0, (0, 1)) (0, (0, 1)) = 1 := by
  have h0 : jointDecoder 0 ((2, 1), 0) = (0, (0, 1)) := by decide
  have h1 : jointDecoder 1 ((1, 1), 0) = (0, (0, 1)) := by decide
  have h2 : jointDecoder 2 ((0, 0), 1) = (0, (0, 1)) := by decide
  constructor
  · rw [← h0, reconstruct_joint]
    norm_num [logicalZ, show (2 : Qutrit) ≠ 0 by decide,
      show (2 : Qutrit) ≠ 1 by decide]
  constructor
  · rw [← h1, reconstruct_joint]
    norm_num [logicalZ]
  · rw [← h2, reconstruct_joint]
    norm_num [logicalZ]

/-- The three boundary representatives are distinct matrices, despite identical logical action. -/
theorem three_representatives_distinct :
    reconstruct 0 logicalZ ≠ reconstruct 1 logicalZ ∧
    reconstruct 1 logicalZ ≠ reconstruct 2 logicalZ ∧
    reconstruct 0 logicalZ ≠ reconstruct 2 logicalZ := by
  have h := off_code_diagonal_control
  have h01 : reconstruct 0 logicalZ ≠ reconstruct 1 logicalZ := by
    intro he
    have hx := congrArg (fun M : Matrix Triple Triple ℂ => M (0, (0, 1)) (0, (0, 1))) he
    simp only [h.1, h.2.1] at hx
    norm_num at hx
  have h12 : reconstruct 1 logicalZ ≠ reconstruct 2 logicalZ := by
    intro he
    have hx := congrArg (fun M : Matrix Triple Triple ℂ => M (0, (0, 1)) (0, (0, 1))) he
    simp only [h.2.1, h.2.2] at hx
    norm_num at hx
  have h02 : reconstruct 0 logicalZ ≠ reconstruct 2 logicalZ := by
    intro he
    have hx := congrArg (fun M : Matrix Triple Triple ℂ => M (0, (0, 1)) (0, (0, 1))) he
    simp only [h.1, h.2.2] at hx
    norm_num at hx
  exact ⟨h01, h12, h02⟩

example : (reconstruct 0 logicalX).IsHermitian := reconstruct_hermitian 0 logicalX_hermitian
example : ¬ ∃ B : Matrix Qutrit Qutrit ℂ, liftSingle 2 B * encoder = encoder * logicalX :=
  no_single_logicalX 2

#check reconstruct
#check single_compression
assert_pure_kernel jointDecoder
assert_pure_kernel encoder_joint
assert_pure_kernel pairOperator
assert_pure_kernel liftPair
assert_pure_kernel reconstruct
assert_pure_kernel reconstruct_joint
assert_pure_kernel reconstruct_encoder
assert_pure_kernel reconstruct_compression
assert_pure_kernel reconstruct_adjoint
assert_pure_kernel liftSingle
assert_pure_kernel liftSingle_joint
assert_pure_kernel liftSingle_encoder_entry
assert_pure_kernel single_compression
assert_pure_kernel reconstruct_mul
assert_pure_kernel reconstruct_one
assert_pure_kernel reconstruct_hermitian
assert_pure_kernel single_reconstruction_scalar
assert_pure_kernel logicalX
assert_pure_kernel logicalZ
assert_pure_kernel logicalX_hermitian
assert_pure_kernel logicalZ_hermitian
assert_pure_kernel logical_noncommuting
assert_pure_kernel pair_noncommuting_on_code
assert_pure_kernel no_single_logicalX
assert_pure_kernel pair_commutes_with_erased
assert_pure_kernel reconstruct_add
assert_pure_kernel reconstruct_smul
assert_pure_kernel encoder_adjoint_reconstruct
assert_pure_kernel compressed_commutator_single
assert_pure_kernel representation_difference_annihilates_code
assert_pure_kernel off_code_diagonal_control
assert_pure_kernel three_representatives_distinct
assert_pure_kernel off_code_encoder_zero
#print axioms reconstruct_encoder
#print axioms single_compression
#print axioms reconstruct_mul
#print axioms reconstruct_adjoint
#print axioms reconstruct_hermitian
#print axioms pair_commutes_with_erased
#print axioms pair_noncommuting_on_code
#print axioms no_single_logicalX
#print axioms compressed_commutator_single
#print axioms three_representatives_distinct
end PhysProof.ThreeQutritOperatorReconstruction
