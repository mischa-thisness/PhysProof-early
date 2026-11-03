import PhysProof.Physics.Quantum.GridParentHamiltonian
import PhysProof.Targets.GridQuditAreaObstruction

/-!
# A unit gap and bounded global norm alone do not give an area law

At every fixed local dimension at least two, actual normalized grid states
with growing cut entropy admit explicit Hermitian parent matrices of global
operator norm at most one, unique ground energy zero, and full-system gap one.
The same witnesses defeat any real linear coefficient for entropy and for
mutual information between complementary, hence disjoint, regions.

There is no assumption or conclusion of an onsite/edge decomposition or a
nonlocality classification. These theorems concern unrestricted global
operators. They do not refute `UniformAreaLaw`, whose grid-local hypotheses
are absent here; that original target remains unchanged.
-/
set_option autoImplicit false
noncomputable section
namespace PhysProof.GridAreaLaw
open GridQuantumState

/-- The same actual ground state defeats entropy and complementary-MI linear
bounds despite a unit gap, unique ground ray, and bounded global operator norm. -/
theorem exists_unitGap_entropy_mutualInfo_gt_linear_boundaries
    (q : ℕ) (hq : 2 ≤ q) (C : ℝ) :
    ∃ L : ℕ, 2 ≤ L ∧ Even L ∧ ∃ A : Finset (Vertex L),
      ∃ Ω : State L q, ∃ H : Operator L q,
      ‖Ω‖ = 1 ∧ H.IsHermitian ∧ opNorm H ≤ 1 ∧
      UniqueGround H Ω 0 ∧ FullSystemGap H Ω 0 1 ∧
      C * boundary A < vonNeumannEntropy Ω A ∧
      C * (boundary A + boundary Aᶜ) < mutualInformation Ω A Aᶜ := by
  obtain ⟨L, hL, heven, A, Ω, hΩ, hS⟩ :=
    exists_even_grid_qudit_entropy_gt_linear_boundary q hq C
  refine ⟨L, hL, heven, A, Ω, parentHamiltonian Ω, hΩ,
    parentHamiltonian_isHermitian Ω, parentHamiltonian_opNorm_le Ω hΩ,
    parentHamiltonian_uniqueGround Ω hΩ, parentHamiltonian_gap Ω, hS, ?_⟩
  rw [mutualInformation_compl_right Ω hΩ, boundary_compl]
  linarith

/-- Hermiticity, a unique ground state, unit gap and bounded global norm do not
imply any grid-size-independent entropy-boundary coefficient at fixed q ≥ 2. -/
theorem not_uniform_unitGap_linear_entropy_bound (q : ℕ) (hq : 2 ≤ q) :
    ¬ ∃ C : ℝ, ∀ L : ℕ, 2 ≤ L → ∀ H : Operator L q, ∀ Ω : State L q,
      H.IsHermitian → opNorm H ≤ 1 → UniqueGround H Ω 0 → FullSystemGap H Ω 0 1 →
      ∀ A : Finset (Vertex L), vonNeumannEntropy Ω A ≤ C * boundary A := by
  rintro ⟨C, hC⟩
  obtain ⟨L, hL, _, A, Ω, H, _, hH, hnorm, hground, hgap, hS, _⟩ :=
    exists_unitGap_entropy_mutualInfo_gt_linear_boundaries q hq C
  exact (not_le_of_gt hS) (hC L hL H Ω hH hnorm hground hgap A)

/-- Even restricting MI to disjoint regions, the same operator hypotheses do
not imply a uniform coefficient multiplying the sum of the two boundaries. -/
theorem not_uniform_unitGap_linear_mutualInfo_bound (q : ℕ) (hq : 2 ≤ q) :
    ¬ ∃ C : ℝ, ∀ L : ℕ, 2 ≤ L → ∀ H : Operator L q, ∀ Ω : State L q,
      H.IsHermitian → opNorm H ≤ 1 → UniqueGround H Ω 0 → FullSystemGap H Ω 0 1 →
      ∀ A B : Finset (Vertex L), Disjoint A B →
      mutualInformation Ω A B ≤ C * (boundary A + boundary B) := by
  rintro ⟨C, hC⟩
  obtain ⟨L, hL, _, A, Ω, H, _, hH, hnorm, hground, hgap, _, hI⟩ :=
    exists_unitGap_entropy_mutualInfo_gt_linear_boundaries q hq C
  exact (not_le_of_gt hI) (hC L hL H Ω hH hnorm hground hgap A Aᶜ disjoint_compl_right)

/-- A four-qutrit witness already has strictly positive ground-state cut entropy. -/
example : ∃ Ω : State 2 3, ∃ H : Operator 2 3,
    H.IsHermitian ∧ opNorm H ≤ 1 ∧ UniqueGround H Ω 0 ∧ FullSystemGap H Ω 0 1 ∧
    vonNeumannEntropy Ω (halfGrid 1) = 2 * Real.log 3 ∧
    0 < vonNeumannEntropy Ω (halfGrid 1) := by
  obtain ⟨Ω, hΩ, hS, _⟩ :=
    exists_halfGrid_qudit_entropy_mutualInfo_saturation 3 (by norm_num) 1 (by norm_num)
  have hS' : vonNeumannEntropy Ω (halfGrid 1) = 2 * Real.log 3 := by
    rw [hS, boundary_halfGrid 1 (by norm_num)]
    norm_num
    ring
  refine ⟨Ω, parentHamiltonian Ω, parentHamiltonian_isHermitian Ω,
    parentHamiltonian_opNorm_le Ω hΩ, parentHamiltonian_uniqueGround Ω hΩ,
    parentHamiltonian_gap Ω, hS', ?_⟩
  rw [hS']
  exact mul_pos (by norm_num) (Real.log_pos (by norm_num))

/-- At the excluded local dimension q = 1, the ground-state entropy bound with
coefficient zero does hold. Normalization is obtained from UniqueGround. -/
example : ∃ C : ℝ, ∀ L : ℕ, 2 ≤ L → ∀ H : Operator L 1, ∀ Ω : State L 1,
    H.IsHermitian → opNorm H ≤ 1 → UniqueGround H Ω 0 → FullSystemGap H Ω 0 1 →
    ∀ A : Finset (Vertex L), vonNeumannEntropy Ω A ≤ C * boundary A := by
  refine ⟨0, ?_⟩
  intro L _ H Ω _ _ hground _ A
  simpa using vonNeumannEntropy_le_volume Ω hground.1 A

#check exists_unitGap_entropy_mutualInfo_gt_linear_boundaries
#check not_uniform_unitGap_linear_entropy_bound
#check not_uniform_unitGap_linear_mutualInfo_bound
assert_pure_kernel exists_unitGap_entropy_mutualInfo_gt_linear_boundaries
assert_pure_kernel not_uniform_unitGap_linear_entropy_bound
assert_pure_kernel not_uniform_unitGap_linear_mutualInfo_bound
#print axioms exists_unitGap_entropy_mutualInfo_gt_linear_boundaries
#print axioms not_uniform_unitGap_linear_entropy_bound
#print axioms not_uniform_unitGap_linear_mutualInfo_bound
end PhysProof.GridAreaLaw
