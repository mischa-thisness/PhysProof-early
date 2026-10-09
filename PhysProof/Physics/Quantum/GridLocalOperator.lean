/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Physics.Quantum.GridEntropy
import Mathlib.LinearAlgebra.Matrix.Kronecker
import Mathlib.Analysis.CStarAlgebra.Hom

/-!
# Local grid operators across a cut

The source definition `liftLocal` is exactly the local matrix tensored with
identity, after the explicit configuration splitting. This applies to arbitrary
complex matrices, including interacting and nondiagonal terms.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators ComplexOrder
open Kronecker
namespace PhysProof.GridQuantumState
variable {L q : ℕ}

/-- Write a global operator in the coordinates of a region and its complement. -/
def splitOperator (A : Finset (Vertex L)) (H : Operator L q) :
    Matrix (RegionConfiguration q A × RegionConfiguration q Aᶜ)
      (RegionConfiguration q A × RegionConfiguration q Aᶜ) ℂ :=
  H.submatrix (configurationEquiv A) (configurationEquiv A)

theorem splitOperator_injective (A : Finset (Vertex L)) :
    Function.Injective (splitOperator (q := q) A) := by
  intro H K h
  ext x y
  obtain ⟨p, rfl⟩ := (configurationEquiv A).surjective x
  obtain ⟨r, rfl⟩ := (configurationEquiv A).surjective y
  exact congrFun (congrFun h p) r

@[simp] theorem splitOperator_zero (A : Finset (Vertex L)) :
    splitOperator A (0 : Operator L q) = 0 := rfl

@[simp] theorem splitOperator_one (A : Finset (Vertex L)) :
    splitOperator A (1 : Operator L q) = 1 :=
  Matrix.submatrix_one_equiv (configurationEquiv A)

@[simp] theorem splitOperator_add (A : Finset (Vertex L)) (H K : Operator L q) :
    splitOperator A (H + K) = splitOperator A H + splitOperator A K := rfl

@[simp] theorem splitOperator_smul (A : Finset (Vertex L)) (r : ℂ) (H : Operator L q) :
    splitOperator A (r • H) = r • splitOperator A H := rfl

@[simp] theorem splitOperator_mul (A : Finset (Vertex L)) (H K : Operator L q) :
    splitOperator A (H * K) = splitOperator A H * splitOperator A K :=
  (Matrix.submatrix_mul_equiv H K (configurationEquiv A) (configurationEquiv A)
    (configurationEquiv A)).symm

@[simp] theorem splitOperator_conjTranspose (A : Finset (Vertex L)) (H : Operator L q) :
    splitOperator A H.conjTranspose = (splitOperator A H).conjTranspose := rfl

/-- The actual local extension is a tensor product with identity. -/
theorem splitOperator_liftLocal (A : Finset (Vertex L))
    (a : Matrix (RegionConfiguration q A) (RegionConfiguration q A) ℂ) :
    splitOperator A (liftLocal A a) = a ⊗ₖ (1 : Matrix
      (RegionConfiguration q Aᶜ) (RegionConfiguration q Aᶜ) ℂ) := by
  classical
  ext ⟨x, z⟩ ⟨y, w⟩
  have hout : (∀ v, v ∉ A → joinConfigurations A x z v = joinConfigurations A y w v) ↔
      z = w := by
    constructor
    · intro h
      funext v
      have hv := h v.val (Finset.mem_compl.mp v.property)
      simpa [joinConfigurations, Finset.mem_compl.mp v.property] using hv
    · rintro rfl v hv
      simp [joinConfigurations, hv]
  have hx : (fun v : {v // v ∈ A} => joinConfigurations A x z v.val) = x := by
    funext v
    simp [joinConfigurations, v.property]
  have hy : (fun v : {v // v ∈ A} => joinConfigurations A y w v.val) = y := by
    funext v
    simp [joinConfigurations, v.property]
  change (if ∀ v, v ∉ A → joinConfigurations A x z v = joinConfigurations A y w v
    then a (fun v => joinConfigurations A x z v.val)
      (fun v => joinConfigurations A y w v.val) else 0) = a x y * _
  simp only [hout, hx, hy, Matrix.one_apply]
  split_ifs <;> simp

@[simp] theorem liftLocal_zero (A : Finset (Vertex L)) :
    liftLocal A (0 : Matrix (RegionConfiguration q A) (RegionConfiguration q A) ℂ) = 0 := by
  apply splitOperator_injective A
  simp [splitOperator_liftLocal]

@[simp] theorem liftLocal_one (A : Finset (Vertex L)) :
    liftLocal A (1 : Matrix (RegionConfiguration q A) (RegionConfiguration q A) ℂ) = 1 := by
  apply splitOperator_injective A
  simp [splitOperator_liftLocal]

@[simp] theorem liftLocal_add (A : Finset (Vertex L))
    (a b : Matrix (RegionConfiguration q A) (RegionConfiguration q A) ℂ) :
    liftLocal A (a + b) = liftLocal A a + liftLocal A b := by
  apply splitOperator_injective A
  simp [splitOperator_liftLocal, Matrix.add_kronecker]

@[simp] theorem liftLocal_smul (A : Finset (Vertex L)) (r : ℂ)
    (a : Matrix (RegionConfiguration q A) (RegionConfiguration q A) ℂ) :
    liftLocal A (r • a) = r • liftLocal A a := by
  apply splitOperator_injective A
  simp [splitOperator_liftLocal, Matrix.smul_kronecker]

@[simp] theorem liftLocal_mul (A : Finset (Vertex L))
    (a b : Matrix (RegionConfiguration q A) (RegionConfiguration q A) ℂ) :
    liftLocal A (a * b) = liftLocal A a * liftLocal A b := by
  apply splitOperator_injective A
  simp [splitOperator_liftLocal, ← Matrix.mul_kronecker_mul]

@[simp] theorem liftLocal_conjTranspose (A : Finset (Vertex L))
    (a : Matrix (RegionConfiguration q A) (RegionConfiguration q A) ℂ) :
    liftLocal A a.conjTranspose = (liftLocal A a).conjTranspose := by
  apply splitOperator_injective A
  simp [splitOperator_liftLocal, Matrix.conjTranspose_kronecker]

/-- Local Hermitian matrices give genuinely Hermitian global operators. -/
theorem liftLocal_isHermitian (A : Finset (Vertex L))
    (a : Matrix (RegionConfiguration q A) (RegionConfiguration q A) ℂ)
    (ha : a.IsHermitian) : (liftLocal A a).IsHermitian := by
  rw [Matrix.IsHermitian, ← liftLocal_conjTranspose, ha]

/-- Products of two operators on the same region retain that support. -/
theorem SupportedOn.mul {A : Finset (Vertex L)} {H K : Operator L q}
    (hH : SupportedOn H A) (hK : SupportedOn K A) : SupportedOn (H * K) A := by
  obtain ⟨a, rfl⟩ := hH
  obtain ⟨b, rfl⟩ := hK
  exact ⟨a * b, (liftLocal_mul A a b).symm⟩

/-- Taking the adjoint retains local support. -/
theorem SupportedOn.conjTranspose {A : Finset (Vertex L)} {H : Operator L q}
    (hH : SupportedOn H A) : SupportedOn H.conjTranspose A := by
  obtain ⟨a, rfl⟩ := hH
  exact ⟨a.conjTranspose, (liftLocal_conjTranspose A a).symm⟩

/-- A matrix supported on the complementary region occupies the other tensor factor. -/
theorem splitOperator_liftLocal_compl (A : Finset (Vertex L))
    (b : Matrix (RegionConfiguration q Aᶜ) (RegionConfiguration q Aᶜ) ℂ) :
    splitOperator A (liftLocal Aᶜ b) =
      (1 : Matrix (RegionConfiguration q A) (RegionConfiguration q A) ℂ) ⊗ₖ b := by
  classical
  ext ⟨x, z⟩ ⟨y, w⟩
  have hout : (∀ v, v ∉ Aᶜ → joinConfigurations A x z v = joinConfigurations A y w v) ↔
      x = y := by
    constructor
    · intro h
      funext v
      have hv := h v.val (by simp [v.property])
      simpa [joinConfigurations, v.property] using hv
    · rintro rfl v hv
      have hmem : v ∈ A := by simpa using hv
      simp [joinConfigurations, hmem]
  have hz : (fun v : {v // v ∈ Aᶜ} => joinConfigurations A x z v.val) = z := by
    funext v
    simp [joinConfigurations, Finset.mem_compl.mp v.property]
  have hw : (fun v : {v // v ∈ Aᶜ} => joinConfigurations A y w v.val) = w := by
    funext v
    simp [joinConfigurations, Finset.mem_compl.mp v.property]
  change (if ∀ v, v ∉ Aᶜ → joinConfigurations A x z v = joinConfigurations A y w v
    then b (fun v => joinConfigurations A x z v.val)
      (fun v => joinConfigurations A y w v.val) else 0) = _ * b z w
  simp only [hout, hz, hw, Matrix.one_apply]
  split_ifs <;> simp

/-- Matrices on opposite sides of a cut commute, even if neither is diagonal. -/
theorem liftLocal_commute_compl (A : Finset (Vertex L))
    (a : Matrix (RegionConfiguration q A) (RegionConfiguration q A) ℂ)
    (b : Matrix (RegionConfiguration q Aᶜ) (RegionConfiguration q Aᶜ) ℂ) :
    Commute (liftLocal A a) (liftLocal Aᶜ b) := by
  apply splitOperator_injective A
  simp [splitOperator_liftLocal, splitOperator_liftLocal_compl, ← Matrix.mul_kronecker_mul]

/-- The exact support predicate implies commutation across a cut. -/
theorem SupportedOn.commute_compl {A : Finset (Vertex L)} {H K : Operator L q}
    (hH : SupportedOn H A) (hK : SupportedOn K Aᶜ) : Commute H K := by
  obtain ⟨a, rfl⟩ := hH
  obtain ⟨b, rfl⟩ := hK
  exact liftLocal_commute_compl A a b

/-- Local extension is a unital star algebra homomorphism. -/
def localOperatorHom (A : Finset (Vertex L)) :
    Matrix (RegionConfiguration q A) (RegionConfiguration q A) ℂ →⋆ₐ[ℂ] Operator L q where
  toFun := liftLocal A
  map_zero' := liftLocal_zero A
  map_one' := liftLocal_one A
  map_add' := liftLocal_add A
  map_mul' := liftLocal_mul A
  map_star' := liftLocal_conjTranspose A
  commutes' r := by
    simp only [Algebra.algebraMap_eq_smul_one, liftLocal_smul, liftLocal_one]

/-- A fixed complementary configuration lets us recover every local matrix entry. -/
theorem liftLocal_injective (A : Finset (Vertex L)) (z : RegionConfiguration q Aᶜ) :
    Function.Injective (liftLocal (q := q) A) := by
  intro a b h
  have hs := congrArg (splitOperator A) h
  simp only [splitOperator_liftLocal] at hs
  ext x y
  have he := congrArg (fun M => M (x, z) (y, z)) hs
  simpa [Matrix.kronecker_apply] using he

open scoped Matrix.Norms.L2Operator in
/-- Extending by an inhabited exterior preserves the actual operator norm. -/
theorem opNorm_liftLocal (A : Finset (Vertex L)) (z : RegionConfiguration q Aᶜ)
    (a : Matrix (RegionConfiguration q A) (RegionConfiguration q A) ℂ) :
    opNorm (liftLocal A a) =
      ‖Matrix.toEuclideanCLM (n := RegionConfiguration q A) (𝕜 := ℂ) a‖ := by
  letI : CStarAlgebra (Matrix (RegionConfiguration q A) (RegionConfiguration q A) ℂ) := {}
  letI : CStarAlgebra (Operator L q) := {}
  change ‖localOperatorHom A a‖ = ‖a‖
  exact NonUnitalStarAlgHom.norm_map (localOperatorHom A) (liftLocal_injective A z) a

assert_pure_kernel opNorm_liftLocal
/-- Extension reflects commutation within one region; it does not make arbitrary
local observables commute. A complementary configuration excludes an empty exterior. -/
theorem liftLocal_commute_iff (A : Finset (Vertex L)) (z : RegionConfiguration q Aᶜ)
    (a b : Matrix (RegionConfiguration q A) (RegionConfiguration q A) ℂ) :
    Commute (liftLocal A a) (liftLocal A b) ↔ Commute a b := by
  change liftLocal A a * liftLocal A b = liftLocal A b * liftLocal A a ↔ a * b = b * a
  rw [← liftLocal_mul, ← liftLocal_mul]
  exact (liftLocal_injective A z).eq_iff

assert_pure_kernel liftLocal_injective
assert_pure_kernel liftLocal_commute_iff
/-- The local extension of the square of a Hermitian observable stays Hermitian. -/
example (a : Matrix (RegionConfiguration 2 ({(0, 0)} : Finset (Vertex 2)))
    (RegionConfiguration 2 ({(0, 0)} : Finset (Vertex 2))) ℂ) (ha : a.IsHermitian) :
    (liftLocal {(0, 0)} (a * a)).IsHermitian := by
  apply liftLocal_isHermitian
  rw [Matrix.IsHermitian, Matrix.conjTranspose_mul, ha.eq]

/-- Without an exterior configuration, distinct local matrices can collapse.
The physical area-law target excludes this zero-dimensional onsite space. -/
theorem emptyExterior_control :
    liftLocal (q := 0) (∅ : Finset (Vertex 1)) 1 = liftLocal ∅ 0 ∧
    (1 : Matrix (RegionConfiguration 0 (∅ : Finset (Vertex 1)))
      (RegionConfiguration 0 (∅ : Finset (Vertex 1))) ℂ) ≠ 0 := by
  classical
  constructor
  · ext x y
    exact Fin.elim0 (x (0, 0))
  · let z : RegionConfiguration 0 (∅ : Finset (Vertex 1)) :=
      fun v => False.elim (Finset.notMem_empty v.val v.property)
    intro h
    have hz := congrArg (fun M => M z z) h
    simp at hz

assert_pure_kernel emptyExterior_control
assert_pure_kernel splitOperator_liftLocal_compl
assert_pure_kernel liftLocal_commute_compl
assert_pure_kernel SupportedOn.commute_compl
assert_pure_kernel localOperatorHom
#check splitOperator_liftLocal
#check liftLocal_mul
assert_pure_kernel splitOperator_injective
assert_pure_kernel splitOperator_one
assert_pure_kernel splitOperator_mul
assert_pure_kernel splitOperator_liftLocal
assert_pure_kernel liftLocal_zero
assert_pure_kernel liftLocal_one
assert_pure_kernel liftLocal_add
assert_pure_kernel liftLocal_smul
assert_pure_kernel liftLocal_mul
assert_pure_kernel liftLocal_conjTranspose
assert_pure_kernel liftLocal_isHermitian
assert_pure_kernel SupportedOn.mul
assert_pure_kernel SupportedOn.conjTranspose
end PhysProof.GridQuantumState
