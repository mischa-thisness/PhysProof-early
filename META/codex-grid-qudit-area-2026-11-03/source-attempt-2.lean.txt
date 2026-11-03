import PhysProof.Targets.GridHalfCut
import PhysProof.Targets.GridIsoperimetry
import PhysProof.Physics.Quantum.GridMaximalCut

/-!
# Fixed local dimension does not force an all-state area law

For every positive on-site dimension `q`, the balanced maximal state on a
`2n × 2n` grid attains entropy `(log q / 2) * boundary²` and complementary
mutual information `log q * boundary²`. The latter is twice the cut entropy.
For each fixed `q ≥ 2`, increasing the grid size defeats every real linear
boundary coefficient, for entropy and for mutual information between disjoint
regions, even when the latter coefficient multiplies the sum of both boundaries.

These are actual normalized pure grid vectors, constructed by pairing basis
configurations across the cut. The on-site dimension stays fixed as the grid
grows. No Hamiltonian, ground-state, preparation, or spectral-gap property is
asserted; the gapped-ground-state target `UniformAreaLaw` is unchanged.
-/
set_option autoImplicit false
noncomputable section
namespace PhysProof.GridAreaLaw
open GridQuantumState

/-- The actual maximal state has twice its volume entropy as complementary
mutual information. The equivalence specifies the pairing of basis states. -/
theorem mutualInformation_maximalCutState_compl {L q : ℕ} [NeZero q]
    (A : Finset (Vertex L))
    (e : RegionConfiguration q Aᶜ ≃ RegionConfiguration q A) :
    mutualInformation (maximalCutState A e) A Aᶜ =
      2 * (A.card : ℝ) * Real.log q := by
  rw [mutualInformation_compl_right _ (maximalCutState_norm A e),
    vonNeumannEntropy_maximalCutState]
  ring

/-- On every positive even grid, one normalized qudit state attains both
quadratic boundary estimates. This also holds at `q = 1`, with value zero. -/
theorem exists_halfGrid_qudit_entropy_mutualInfo_saturation
    (q : ℕ) (hq : 0 < q) (n : ℕ) (hn : 0 < n) :
    ∃ Ω : State (2 * n) q, ‖Ω‖ = 1 ∧
      vonNeumannEntropy Ω (halfGrid n) =
        (Real.log q / 2) * boundary (halfGrid n) ^ 2 ∧
      mutualInformation Ω (halfGrid n) (halfGrid n)ᶜ =
        Real.log q * boundary (halfGrid n) ^ 2 := by
  have hA : (halfGrid n).card = (halfGrid n)ᶜ.card := by
    rw [card_halfGrid, card_compl_halfGrid]
  obtain ⟨Ω, hΩ, hS⟩ := exists_maximalCut_state hq (halfGrid n) hA
  have hS' : vonNeumannEntropy Ω (halfGrid n) =
      (Real.log q / 2) * boundary (halfGrid n) ^ 2 := by
    rw [hS, card_halfGrid, boundary_halfGrid n hn]
    push_cast
    ring
  refine ⟨Ω, hΩ, hS', ?_⟩
  rw [mutualInformation_compl_right Ω hΩ, hS']
  ring

/-- At each fixed on-site dimension at least two, an even grid and normalized
state defeat any real linear entropy-boundary coefficient. -/
theorem exists_even_grid_qudit_entropy_gt_linear_boundary
    (q : ℕ) (hq : 2 ≤ q) (C : ℝ) :
    ∃ L : ℕ, 2 ≤ L ∧ Even L ∧ ∃ A : Finset (Vertex L), ∃ Ω : State L q,
      ‖Ω‖ = 1 ∧ C * boundary A < vonNeumannEntropy Ω A := by
  have hqR : (1 : ℝ) < q := by exact_mod_cast (show 1 < q by omega)
  have hlog : 0 < Real.log q := Real.log_pos hqR
  obtain ⟨n, hn, hgt⟩ := exists_halfGrid_volume_gt_boundary_mul (C / Real.log q)
  have hA : (halfGrid n).card = (halfGrid n)ᶜ.card := by
    rw [card_halfGrid, card_compl_halfGrid]
  obtain ⟨Ω, hΩ, hS⟩ := exists_maximalCut_state (by omega : 0 < q) (halfGrid n) hA
  refine ⟨2 * n, by omega, ⟨n, by omega⟩, halfGrid n, Ω, hΩ, ?_⟩
  have hm := mul_lt_mul_of_pos_right hgt hlog
  rw [← hA, min_self] at hm
  rw [hS]
  convert hm using 1
  field_simp

/-- There is no common linear entropy coefficient for all normalized states
at any fixed qudit dimension `q ≥ 2`. -/
theorem not_uniform_all_state_qudit_linear_entropy_bound (q : ℕ) (hq : 2 ≤ q) :
    ¬ ∃ C : ℝ, ∀ L : ℕ, 2 ≤ L → ∀ Ω : State L q, ‖Ω‖ = 1 →
      ∀ A : Finset (Vertex L), vonNeumannEntropy Ω A ≤ C * boundary A := by
  rintro ⟨C, hC⟩
  obtain ⟨L, hL, _, A, Ω, hΩ, hgt⟩ :=
    exists_even_grid_qudit_entropy_gt_linear_boundary q hq C
  exact (not_le_of_gt hgt) (hC L hL Ω hΩ A)

/-- Complementary regions defeat any real multiple of the sum of their
boundaries as a uniform mutual-information estimate, with `q ≥ 2` fixed. -/
theorem exists_even_grid_qudit_mutualInfo_gt_linear_boundaries
    (q : ℕ) (hq : 2 ≤ q) (C : ℝ) :
    ∃ L : ℕ, 2 ≤ L ∧ Even L ∧ ∃ A : Finset (Vertex L), ∃ Ω : State L q,
      ‖Ω‖ = 1 ∧
        C * (boundary A + boundary Aᶜ) < mutualInformation Ω A Aᶜ := by
  obtain ⟨L, hL, heven, A, Ω, hΩ, hgt⟩ :=
    exists_even_grid_qudit_entropy_gt_linear_boundary q hq C
  refine ⟨L, hL, heven, A, Ω, hΩ, ?_⟩
  rw [mutualInformation_compl_right Ω hΩ, boundary_compl]
  linarith

/-- Even restricting to disjoint regions, no common linear mutual-information
coefficient exists for all normalized states at fixed `q ≥ 2`. -/
theorem not_uniform_all_state_qudit_linear_mutualInfo_bound (q : ℕ) (hq : 2 ≤ q) :
    ¬ ∃ C : ℝ, ∀ L : ℕ, 2 ≤ L → ∀ Ω : State L q, ‖Ω‖ = 1 →
      ∀ A B : Finset (Vertex L), Disjoint A B →
        mutualInformation Ω A B ≤ C * (boundary A + boundary B) := by
  rintro ⟨C, hC⟩
  obtain ⟨L, hL, _, A, Ω, hΩ, hgt⟩ :=
    exists_even_grid_qudit_mutualInfo_gt_linear_boundaries q hq C
  exact (not_le_of_gt hgt) (hC L hL Ω hΩ A Aᶜ disjoint_compl_right)

/-- Four qutrits give a positive, concrete saturation control. -/
example : ∃ Ω : State 2 3, ‖Ω‖ = 1 ∧
    vonNeumannEntropy Ω (halfGrid 1) = 2 * Real.log 3 ∧
    mutualInformation Ω (halfGrid 1) (halfGrid 1)ᶜ = 4 * Real.log 3 ∧
    0 < vonNeumannEntropy Ω (halfGrid 1) := by
  obtain ⟨Ω, hΩ, hS, hI⟩ :=
    exists_halfGrid_qudit_entropy_mutualInfo_saturation 3 (by norm_num) 1 (by norm_num)
  have hS' : vonNeumannEntropy Ω (halfGrid 1) = 2 * Real.log 3 := by
    rw [hS, boundary_halfGrid 1 (by norm_num)]
    norm_num
    ring
  refine ⟨Ω, hΩ, hS', ?_, ?_⟩
  · rw [hI, boundary_halfGrid 1 (by norm_num)]
    norm_num
    ring
  · rw [hS']
    exact mul_pos (by norm_num) (Real.log_pos (by norm_num))

/-- At dimension one both saturation values vanish; strict growth requires
the dimension-at-least-two assumption used by the obstruction theorems. -/
example : ∃ Ω : State 2 1, ‖Ω‖ = 1 ∧
    vonNeumannEntropy Ω (halfGrid 1) = 0 ∧
    mutualInformation Ω (halfGrid 1) (halfGrid 1)ᶜ = 0 := by
  simpa using exists_halfGrid_qudit_entropy_mutualInfo_saturation
    1 (by norm_num) 1 (by norm_num)

/-- The excluded dimension really admits a uniform entropy bound: `C = 0`. -/
example : ∃ C : ℝ, ∀ L : ℕ, 2 ≤ L → ∀ Ω : State L 1, ‖Ω‖ = 1 →
    ∀ A : Finset (Vertex L), vonNeumannEntropy Ω A ≤ C * boundary A := by
  refine ⟨0, ?_⟩
  intro L _ Ω hΩ A
  simpa using vonNeumannEntropy_le_volume Ω hΩ A

/-- The coefficient quantifier includes zero and negative real values. -/
example : ∃ L : ℕ, 2 ≤ L ∧ Even L ∧ ∃ A : Finset (Vertex L), ∃ Ω : State L 3,
    ‖Ω‖ = 1 ∧ 0 < vonNeumannEntropy Ω A := by
  simpa using exists_even_grid_qudit_entropy_gt_linear_boundary 3 (by norm_num) 0

example : ∃ L : ℕ, 2 ≤ L ∧ Even L ∧ ∃ A : Finset (Vertex L), ∃ Ω : State L 3,
    ‖Ω‖ = 1 ∧ -(boundary A + boundary Aᶜ) < mutualInformation Ω A Aᶜ := by
  simpa using exists_even_grid_qudit_mutualInfo_gt_linear_boundaries 3 (by norm_num) (-1)

#check exists_halfGrid_qudit_entropy_mutualInfo_saturation
#check exists_even_grid_qudit_entropy_gt_linear_boundary
#check exists_even_grid_qudit_mutualInfo_gt_linear_boundaries
assert_pure_kernel mutualInformation_maximalCutState_compl
assert_pure_kernel exists_halfGrid_qudit_entropy_mutualInfo_saturation
assert_pure_kernel exists_even_grid_qudit_entropy_gt_linear_boundary
assert_pure_kernel not_uniform_all_state_qudit_linear_entropy_bound
assert_pure_kernel exists_even_grid_qudit_mutualInfo_gt_linear_boundaries
assert_pure_kernel not_uniform_all_state_qudit_linear_mutualInfo_bound

#print axioms exists_halfGrid_qudit_entropy_mutualInfo_saturation
#print axioms not_uniform_all_state_qudit_linear_entropy_bound
#print axioms not_uniform_all_state_qudit_linear_mutualInfo_bound
end PhysProof.GridAreaLaw
