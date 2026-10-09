/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Physics.Quantum.GridEntropy
import Mathlib.Analysis.SpecialFunctions.Complex.Arg

/-!
# A local grid Hamiltonian with a unique product ground state

Each onsite term charges one unit when its site's value differs from a fixed
reference configuration. Edge terms vanish. The energy counts mismatches.
This constructs witnesses for the exact grid predicates; it does not establish
the general two-dimensional area law.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators ComplexOrder Matrix.Norms.L2Operator
namespace PhysProof.GridQuantumState

variable {L q : ℕ}

/-- A diagonal local observable extends by the identity on the complement. -/
theorem liftLocal_diagonal (S : Finset (Vertex L)) (d : RegionConfiguration q S → ℂ) :
    liftLocal S (Matrix.diagonal d) =
      Matrix.diagonal (fun x : Configuration L q => d (fun v => x v.val)) := by
  classical
  ext x y
  by_cases hxy : x = y
  · subst y
    simp [liftLocal]
  · have h : ¬ ((∀ v, v ∉ S → x v = y v) ∧
        (fun v : {v // v ∈ S} => x v.val) = (fun v => y v.val)) := by
      rintro ⟨hout, hin⟩
      apply hxy
      funext v
      by_cases hv : v ∈ S
      · exact congrFun hin ⟨v, hv⟩
      · exact hout v hv
    simp only [liftLocal, Matrix.diagonal_apply, hxy, if_false]
    split_ifs with hout hin
    · exact (h ⟨hout, hin⟩).elim
    · rfl
    · rfl

/-- One unit of energy for a mismatch at the named site. -/
def productOnsite (c : Configuration L q) (v : Vertex L) : Operator L q :=
  Matrix.diagonal (fun x => if x v = c v then 0 else 1)

/-- The total number of mismatched sites. -/
def mismatchEnergy (c x : Configuration L q) : ℝ :=
  ∑ v, if x v = c v then 0 else 1

/-- A single computational basis vector is a tensor product state. -/
def productGround (c : Configuration L q) : State L q := PiLp.single 2 c 1

/-- The Hamiltonian consists only of onsite terms. -/
def productHamiltonian (c : Configuration L q) : Operator L q :=
  Hamiltonian (productOnsite c) (fun _ => 0)

@[simp] theorem productGround_norm (c : Configuration L q) : ‖productGround c‖ = 1 := by
  simp [productGround, PiLp.norm_single]

theorem productOnsite_supported (c : Configuration L q) (v : Vertex L) :
    SupportedOn (productOnsite c v) {v} := by
  classical
  refine ⟨Matrix.diagonal (fun x => if x ⟨v, Finset.mem_singleton_self v⟩ = c v
    then 0 else 1), ?_⟩
  rw [liftLocal_diagonal]
  rfl

theorem productOnsite_norm_le (c : Configuration L q) (v : Vertex L) :
    opNorm (productOnsite c v) ≤ 1 := by
  classical
  rw [opNorm, asMap, Matrix.l2_opNorm_toEuclideanCLM, productOnsite,
    Matrix.l2_opNorm_diagonal]
  apply (pi_norm_le_iff_of_nonneg zero_le_one).mpr
  intro x
  split_ifs <;> norm_num

theorem productHamiltonian_diagonal (c : Configuration L q) :
    productHamiltonian c = Matrix.diagonal (fun x => (mismatchEnergy c x : ℂ)) := by
  classical
  ext x y
  by_cases hxy : x = y
  · subst y
    simp [productHamiltonian, Hamiltonian, productOnsite, mismatchEnergy,
      Matrix.sum_apply, Complex.ofReal_sum, apply_ite]
  · simp [productHamiltonian, Hamiltonian, productOnsite, mismatchEnergy,
      Matrix.sum_apply, hxy]

theorem productHamiltonian_isGrid (c : Configuration L q) :
    IsGridHamiltonian 1 (productOnsite c) (fun _ => 0) := by
  classical
  refine ⟨fun v => ⟨productOnsite_supported c v, productOnsite_norm_le c v⟩, ?_, ?_⟩
  · intro e
    constructor
    · refine ⟨0, ?_⟩
      ext x y
      simp [liftLocal]
    · change ‖Matrix.toEuclideanCLM (n := Configuration L q) (𝕜 := ℂ) (0 : Operator L q)‖ ≤ 1
      rw [map_zero, norm_zero]
      norm_num
  · change (productHamiltonian c).IsHermitian
    rw [productHamiltonian_diagonal]
    apply Matrix.isHermitian_diagonal_iff.mpr
    intro x
    simp [IsSelfAdjoint]

@[simp] theorem mismatchEnergy_self (c : Configuration L q) : mismatchEnergy c c = 0 := by
  simp [mismatchEnergy]

theorem mismatchEnergy_nonneg (c x : Configuration L q) : 0 ≤ mismatchEnergy c x := by
  classical
  exact Finset.sum_nonneg (fun v _ => by split_ifs <;> norm_num)

theorem mismatchEnergy_ge_one (c x : Configuration L q) (h : x ≠ c) :
    1 ≤ mismatchEnergy c x := by
  classical
  obtain ⟨v, hv⟩ : ∃ v, x v ≠ c v := by
    by_contra! hall
    exact h (funext hall)
  calc
    1 = (if x v = c v then (0 : ℝ) else 1) := by simp [hv]
    _ ≤ mismatchEnergy c x := by
      unfold mismatchEnergy
      exact Finset.single_le_sum (f := fun w => if x w = c w then (0 : ℝ) else 1)
        (fun w _ => by dsimp only; split_ifs <;> norm_num) (Finset.mem_univ v)

theorem asMap_productHamiltonian_apply (c : Configuration L q) (ψ : State L q)
    (x : Configuration L q) :
    asMap (productHamiltonian c) ψ x = (mismatchEnergy c x : ℂ) * ψ x := by
  rw [productHamiltonian_diagonal]
  exact congrFun (Matrix.ofLp_toEuclideanCLM _ ψ) x |>.trans (by simp [Matrix.mulVec_diagonal])

@[simp] theorem productHamiltonian_ground (c : Configuration L q) :
    asMap (productHamiltonian c) (productGround c) = 0 := by
  classical
  ext x
  rw [asMap_productHamiltonian_apply]
  by_cases h : x = c
  · subst x
    simp
  · simp [productGround, h]

theorem productHamiltonian_expectation (c : Configuration L q) (ψ : State L q) :
    (inner ℂ ψ (asMap (productHamiltonian c) ψ)).re =
      ∑ x, mismatchEnergy c x * ‖ψ x‖ ^ 2 := by
  classical
  rw [EuclideanSpace.inner_eq_star_dotProduct]
  simp only [dotProduct, Pi.star_apply, asMap_productHamiltonian_apply, Complex.re_sum]
  apply Finset.sum_congr rfl
  intro x _
  rw [mul_assoc, Complex.star_def, Complex.mul_conj]
  simp only [Complex.normSq_eq_norm_sq,
    ← Complex.ofReal_mul, Complex.ofReal_re]

/-- The excitation cost is at least one, uniformly in the lattice size. -/
theorem productHamiltonian_gap (c : Configuration L q) :
    FullSystemGap (productHamiltonian c) (productGround c) 0 1 := by
  classical
  intro ψ
  have hi : inner ℂ (productGround c) ψ = ψ c := by
    simp [productGround, EuclideanSpace.inner_single_left]
  rw [hi, productHamiltonian_expectation, EuclideanSpace.norm_sq_eq]
  simp only [one_mul, zero_mul, sub_zero]
  rw [← Finset.sum_erase_add Finset.univ (fun x => ‖ψ x‖ ^ 2) (Finset.mem_univ c),
    add_sub_cancel_right]
  calc
    _ ≤ ∑ x ∈ Finset.univ.erase c, mismatchEnergy c x * ‖ψ x‖ ^ 2 := by
      apply Finset.sum_le_sum
      intro x hx
      exact le_mul_of_one_le_left (sq_nonneg _) (mismatchEnergy_ge_one c x
        (Finset.ne_of_mem_erase hx))
    _ ≤ ∑ x, mismatchEnergy c x * ‖ψ x‖ ^ 2 :=
      Finset.sum_le_sum_of_subset_of_nonneg (Finset.erase_subset _ _)
        (fun x _ _ => mul_nonneg (mismatchEnergy_nonneg c x) (sq_nonneg _))

/-- Zero energy forces every amplitude except the reference one to vanish. -/
theorem productHamiltonian_kernel (c : Configuration L q) (ψ : State L q)
    (hψ : asMap (productHamiltonian c) ψ = 0) :
    ψ = ψ c • productGround c := by
  classical
  ext x
  by_cases hx : x = c
  · subst x
    simp [productGround]
  · have he : (mismatchEnergy c x : ℂ) ≠ 0 := by
      exact_mod_cast (ne_of_gt (lt_of_lt_of_le zero_lt_one (mismatchEnergy_ge_one c x hx)))
    have hz := congrArg (fun f : State L q => f x) hψ
    change asMap (productHamiltonian c) ψ x = 0 at hz
    rw [asMap_productHamiltonian_apply] at hz
    have hzero : ψ x = 0 := (mul_eq_zero.mp hz).resolve_left he
    simp [productGround, hx, hzero]

/-- The exact unique-ground predicate, including the phase ambiguity. -/
theorem productHamiltonian_uniqueGround (c : Configuration L q) :
    UniqueGround (productHamiltonian c) (productGround c) 0 := by
  classical
  refine ⟨productGround_norm c, by simp, ?_, ?_⟩
  · intro ψ
    simp only [zero_mul, productHamiltonian_expectation]
    exact Finset.sum_nonneg (fun x _ => mul_nonneg (mismatchEnergy_nonneg c x) (sq_nonneg _))
  · intro ψ hnorm hψ
    have hk := productHamiltonian_kernel c ψ (by simpa using hψ)
    have hc : ‖ψ c‖ = 1 := by
      calc
        ‖ψ c‖ = ‖ψ c • productGround c‖ := by simp [norm_smul]
        _ = 1 := by rw [← hk, hnorm]
    obtain ⟨θ, hθ⟩ := (Complex.norm_eq_one_iff (ψ c)).mp hc
    exact ⟨θ, by simpa only [phase, hθ] using hk⟩

/-- Splitting the reference vector across any cut gives a product of basis kets. -/
theorem splitKet_productGround (c : Configuration L q) (A : Finset (Vertex L)) :
    splitKet (productGround c) (productGround_norm c) A =
      Ket.basis (fun v : {v // v ∈ A} => c v.val) ⊗ᵠ
      Ket.basis (fun v : {v // v ∈ Aᶜ} => c v.val) := by
  classical
  apply Ket.ext
  rintro ⟨x, z⟩
  have hj : joinConfigurations A x z = c ↔
      x = (fun v => c v.val) ∧ z = (fun v => c v.val) := by
    change configurationEquiv A (x, z) = c ↔ _
    rw [Equiv.apply_eq_iff_eq_symm_apply]
    exact ⟨fun h => ⟨congrArg Prod.fst h, congrArg Prod.snd h⟩,
      fun h => Prod.ext h.1 h.2⟩
  simp only [splitKet, Ket.apply, productGround, PiLp.single_apply,
    configurationEquiv, Ket.prod, Ket.basis]
  simp only [Equiv.coe_fn_mk]
  simp only [hj]
  by_cases hx : x = (fun v => c v.val) <;> by_cases hz : z = (fun v => c v.val) <;>
    simp [hx, hz, eq_comm]

/-- Every reduced state of this product ground vector is pure. -/
theorem reducedMState_productGround (c : Configuration L q) (A : Finset (Vertex L)) :
    reducedMState (productGround c) (productGround_norm c) A =
      MState.pure (Ket.basis (fun v : {v // v ∈ A} => c v.val)) := by
  rw [reducedMState_eq_traceRight, splitKet_productGround,
    MState.pure_prod_pure, MState.traceRight_prod_eq]

/-- Entanglement entropy vanishes for every region of the reference product state. -/
@[simp] theorem vonNeumannEntropy_productGround (c : Configuration L q)
    (A : Finset (Vertex L)) : vonNeumannEntropy (productGround c) A = 0 := by
  rw [vonNeumannEntropy_eq_library _ (productGround_norm c), reducedMState_productGround,
    Sᵥₙ_of_pure_zero]

assert_pure_kernel splitKet_productGround
assert_pure_kernel reducedMState_productGround
assert_pure_kernel vonNeumannEntropy_productGround

/-- A two-by-two qubit grid satisfies all three physical hypotheses. -/
example : let c : Configuration 2 2 := fun _ => 0
    IsGridHamiltonian 1 (productOnsite c) (fun _ => 0) ∧
    UniqueGround (productHamiltonian c) (productGround c) 0 ∧
    FullSystemGap (productHamiltonian c) (productGround c) 0 1 := by
  exact ⟨productHamiltonian_isGrid _, productHamiltonian_uniqueGround _, productHamiltonian_gap _⟩

/-- With two distinct basis configurations, a zero Hamiltonian has no unit gap. -/
theorem zeroHamiltonian_gap_control :
    ¬ FullSystemGap (0 : Operator 2 2) (productGround (fun _ => 0)) 0 1 := by
  intro h
  have h01 : (fun _ : Vertex 2 => (0 : Fin 2)) ≠ (fun _ => 1) := by
    intro heq
    have := congrFun heq (0, 0)
    norm_num at this
  have hh := h (productGround (fun _ => 1))
  have hi : inner ℂ (productGround (fun _ : Vertex 2 => (0 : Fin 2)))
      (productGround (fun _ => 1)) = 0 := by
    simp [productGround, EuclideanSpace.inner_single_left, h01]
  rw [hi, productGround_norm] at hh
  norm_num [asMap] at hh

assert_pure_kernel zeroHamiltonian_gap_control
assert_pure_kernel productHamiltonian_gap
assert_pure_kernel productHamiltonian_kernel
assert_pure_kernel productHamiltonian_uniqueGround
#check productHamiltonian
#check productHamiltonian_isGrid
assert_pure_kernel liftLocal_diagonal
assert_pure_kernel productGround_norm
assert_pure_kernel productOnsite_supported
assert_pure_kernel productOnsite_norm_le
assert_pure_kernel productHamiltonian_diagonal
assert_pure_kernel productHamiltonian_isGrid
assert_pure_kernel mismatchEnergy_self
assert_pure_kernel mismatchEnergy_nonneg
assert_pure_kernel mismatchEnergy_ge_one
assert_pure_kernel asMap_productHamiltonian_apply
assert_pure_kernel productHamiltonian_ground
assert_pure_kernel productHamiltonian_expectation
end PhysProof.GridQuantumState
