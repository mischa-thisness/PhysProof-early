import PhysProof.Physics.Quantum.GridProductGround
import PhysProof.Physics.Quantum.GridBellControl

/-!
# Unique grounds of computationally diagonal grid operators

A normalized unique ground of an actual configuration-diagonal matrix is a
single computational product vector up to global phase. Consequently every
regional entropy is zero. The argument uses no gap, locality, Hermiticity or
dimension premise beyond the existing unique-ground predicate. Complex
diagonal entries are allowed; real diagonal Hamiltonians are included.

Diagonality here is in the grid's computational tensor-product coordinates,
not in an arbitrary spectral basis. Degenerate diagonal grounds can be
entangled, as the actual zero-operator Bell control demonstrates. This
restricted class does not resolve the general two-dimensional area-law target.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators ComplexOrder
namespace PhysProof.GridQuantumState
variable {L q : ℕ}

private theorem diagonal_apply (d : Configuration L q → ℂ) (ψ : State L q)
    (x : Configuration L q) : asMap (Matrix.diagonal d) ψ x = d x * ψ x := by
  exact congrFun (Matrix.ofLp_toEuclideanCLM _ ψ) x |>.trans
    (by simp [Matrix.mulVec_diagonal])

private theorem diagonal_basis (d : Configuration L q → ℂ) (c : Configuration L q) :
    asMap (Matrix.diagonal d) (productGround c) = d c • productGround c := by
  classical
  ext x
  rw [diagonal_apply]
  by_cases hx : x = c <;> simp [productGround, hx]

private theorem phase_inverse (θ : ℝ) : phase (-θ) * phase θ = 1 := by
  unfold phase
  rw [← Complex.exp_add]
  simp

private theorem reducedDensity_unit_smul (z : ℂ) (hz : ‖z‖ = 1)
    (ψ : State L q) (A : Finset (Vertex L)) :
    reducedDensity (z • ψ) A = reducedDensity ψ A := by
  have hc : coefficientMatrix (z • ψ) A = z • coefficientMatrix ψ A := rfl
  have hs : z * star z = 1 := by
    simpa [Complex.star_def, hz] using Complex.mul_conj' z
  unfold reducedDensity
  rw [hc, Matrix.conjTranspose_smul, Matrix.smul_mul, Matrix.mul_smul,
    smul_smul, hs, one_smul]

private theorem entropy_unit_smul (z : ℂ) (hz : ‖z‖ = 1)
    (ψ : State L q) (hψ : ‖ψ‖ = 1) (A : Finset (Vertex L)) :
    vonNeumannEntropy (z • ψ) A = vonNeumannEntropy ψ A := by
  have hnorm : ‖z • ψ‖ = 1 := by rw [norm_smul, hz, hψ, one_mul]
  rw [vonNeumannEntropy_eq_library _ hnorm, vonNeumannEntropy_eq_library _ hψ]
  congr 1
  apply MState.ext_m
  exact reducedDensity_unit_smul z hz ψ A

/-- A unique normalized ground of a computationally diagonal operator is a basis ray. -/
theorem diagonal_uniqueGround_eq_phase_productGround
    (d : Configuration L q → ℂ) {Ω : State L q} {E₀ : ℝ}
    (hground : UniqueGround (Matrix.diagonal d) Ω E₀) :
    ∃ c : Configuration L q, ∃ θ : ℝ, Ω = phase θ • productGround c := by
  classical
  obtain ⟨c, hc⟩ : ∃ c : Configuration L q, Ω c ≠ 0 := by
    by_contra! hzero
    have hz : Ω = 0 := by ext x; exact hzero x
    simpa [hz] using hground.1
  have he := congrArg (fun ψ : State L q => ψ c) hground.2.1
  change asMap (Matrix.diagonal d) Ω c = (E₀ : ℂ) * Ω c at he
  rw [diagonal_apply] at he
  have hd : d c = (E₀ : ℂ) := mul_right_cancel₀ hc he
  have hb : asMap (Matrix.diagonal d) (productGround c) =
      (E₀ : ℂ) • productGround c := by rw [diagonal_basis, hd]
  obtain ⟨θ, hθ⟩ := hground.2.2.2 (productGround c) (productGround_norm c) hb
  refine ⟨c, -θ, ?_⟩
  have hi := congrArg (fun ψ : State L q => phase (-θ) • ψ) hθ
  simpa only [smul_smul, phase_inverse, one_smul] using hi.symm

/-- Every actual regional entropy of such a unique ground vanishes. -/
theorem diagonal_uniqueGround_entropy_zero
    (d : Configuration L q → ℂ) {Ω : State L q} {E₀ : ℝ}
    (hground : UniqueGround (Matrix.diagonal d) Ω E₀) (A : Finset (Vertex L)) :
    vonNeumannEntropy Ω A = 0 := by
  obtain ⟨c, θ, rfl⟩ := diagonal_uniqueGround_eq_phase_productGround d hground
  rw [entropy_unit_smul _ (by exact Complex.norm_exp_ofReal_mul_I θ)
    _ (productGround_norm c), vonNeumannEntropy_productGround]

-- The existing constructed product Hamiltonian genuinely inhabits the hypotheses.
example (c : Configuration L q) :
    UniqueGround (productHamiltonian c) (productGround c) 0 ∧
      FullSystemGap (productHamiltonian c) (productGround c) 0 1 ∧
      ∀ A : Finset (Vertex L), vonNeumannEntropy (productGround c) A = 0 := by
  refine ⟨productHamiltonian_uniqueGround c, productHamiltonian_gap c, ?_⟩
  intro A
  have hg := productHamiltonian_uniqueGround c
  rw [productHamiltonian_diagonal] at hg
  exact diagonal_uniqueGround_entropy_zero _ hg A

-- Diagonality plus a normalized minimum-energy eigenvector is insufficient without uniqueness.
example : ‖bellGridState‖ = 1 ∧
    asMap (0 : Operator 2 2) bellGridState = 0 ∧
    (∀ ψ : State 2 2, 0 ≤ (inner ℂ ψ (asMap (0 : Operator 2 2) ψ)).re) ∧
    vonNeumannEntropy bellGridState {(0, 1)} = Real.log 2 ∧
    ¬ UniqueGround (0 : Operator 2 2) bellGridState 0 := by
  refine ⟨bellGridState_norm, by simp [asMap], by simp [asMap], bellGridState_entropy, ?_⟩
  intro hg
  have hdiag : UniqueGround (Matrix.diagonal (fun _ : Configuration 2 2 => (0 : ℂ)))
      bellGridState 0 := by simpa using hg
  have hz := diagonal_uniqueGround_entropy_zero _ hdiag {(0, 1)}
  rw [bellGridState_entropy] at hz
  exact (ne_of_gt (Real.log_pos (by norm_num : (1 : ℝ) < 2))) hz

-- A genuinely nonreal global phase preserves the actual reduced matrix.
example (c : Configuration L q) (A : Finset (Vertex L)) :
    ‖Complex.I • productGround c‖ = 1 ∧
      reducedDensity (Complex.I • productGround c) A = reducedDensity (productGround c) A ∧
      vonNeumannEntropy (Complex.I • productGround c) A = 0 := by
  refine ⟨by simp [norm_smul], reducedDensity_unit_smul _ (by simp) _ _, ?_⟩
  rw [entropy_unit_smul _ (by simp) _ (productGround_norm c), vonNeumannEntropy_productGround]

-- The empty grid has one configuration even when the local alphabet is empty.
example : ∃ c : Configuration 0 0,
    UniqueGround (productHamiltonian c) (productGround c) 0 ∧
      ∀ A : Finset (Vertex 0), vonNeumannEntropy (productGround c) A = 0 := by
  let c : Configuration 0 0 := fun v => Fin.elim0 v.1
  refine ⟨c, productHamiltonian_uniqueGround c, ?_⟩
  intro A
  have hg := productHamiltonian_uniqueGround c
  rw [productHamiltonian_diagonal] at hg
  exact diagonal_uniqueGround_entropy_zero _ hg A

#check diagonal_uniqueGround_eq_phase_productGround
#check diagonal_uniqueGround_entropy_zero
assert_pure_kernel diagonal_uniqueGround_eq_phase_productGround
assert_pure_kernel diagonal_uniqueGround_entropy_zero
#print axioms diagonal_uniqueGround_eq_phase_productGround
#print axioms diagonal_uniqueGround_entropy_zero
end PhysProof.GridQuantumState
