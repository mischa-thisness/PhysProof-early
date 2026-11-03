import PhysProof.Targets.GridHalfCut
import PhysProof.Physics.Quantum.GridMaximalCut

/-!
# Why an all-state grid entropy law needs a quadratic boundary

For every positive even side length `L = 2n`, a normalized qubit grid state
attains entropy `(log 2 / 2) * boundary²` across its half-grid cut. Since that
cut has only `2n` crossing edges, its entropy exceeds any fixed real multiple
of the boundary when `n` is large enough.

This is an obstruction to a bound on every normalized state. The vectors
are built using an arbitrary pairing of basis configurations, without a local
Hamiltonian, ground-state, preparation-depth, or spectral-gap claim. The open
gapped-ground-state target `UniformAreaLaw` and its admitted companion are
unchanged and are neither proved nor refuted here.
-/
set_option autoImplicit false
noncomputable section
namespace PhysProof.GridAreaLaw
open GridQuantumState

/-- The quadratic all-state entropy estimate is attained on every positive
even grid by an actual normalized qubit state. -/
theorem exists_halfGrid_entropy_eq_half_log_boundary_sq (n : ℕ) (hn : 0 < n) :
    ∃ Ω : State (2 * n) 2, ‖Ω‖ = 1 ∧
      vonNeumannEntropy Ω (halfGrid n) =
        (Real.log 2 / 2) * boundary (halfGrid n) ^ 2 := by
  have hA : (halfGrid n).card = (halfGrid n)ᶜ.card := by
    rw [card_halfGrid, card_compl_halfGrid]
  obtain ⟨Ω, hΩ, hS⟩ := exists_maximalCut_state (by norm_num : 0 < 2) (halfGrid n) hA
  refine ⟨Ω, hΩ, ?_⟩
  rw [hS, card_halfGrid, boundary_halfGrid n hn]
  push_cast
  ring

/-- Every proposed real linear-boundary coefficient is defeated by an actual
normalized qubit state on a positive even grid. The lattice size is allowed to
grow; the on-site dimension remains fixed at two. -/
theorem exists_even_grid_entropy_gt_linear_boundary (C : ℝ) :
    ∃ L : ℕ, 2 ≤ L ∧ Even L ∧ ∃ A : Finset (Vertex L), ∃ Ω : State L 2,
      ‖Ω‖ = 1 ∧ C * boundary A < vonNeumannEntropy Ω A := by
  have hlog : 0 < Real.log 2 := Real.log_pos (by norm_num)
  obtain ⟨n, hn, hgt⟩ := exists_halfGrid_volume_gt_boundary_mul (C / Real.log 2)
  have hA : (halfGrid n).card = (halfGrid n)ᶜ.card := by
    rw [card_halfGrid, card_compl_halfGrid]
  obtain ⟨Ω, hΩ, hS⟩ := exists_maximalCut_state (by norm_num : 0 < 2) (halfGrid n) hA
  refine ⟨2 * n, by omega, ⟨n, by omega⟩, halfGrid n, Ω, hΩ, ?_⟩
  have hm := mul_lt_mul_of_pos_right hgt hlog
  rw [← hA, min_self] at hm
  rw [hS]
  convert hm using 1
  field_simp

/-- Normalized qubit states on all nontrivial square grids admit no common
linear entropy-boundary coefficient. Ground-state hypotheses are absent from
this statement, so this does not contradict `UniformAreaLaw`. -/
theorem not_uniform_all_state_linear_entropy_bound :
    ¬ ∃ C : ℝ, ∀ L : ℕ, 2 ≤ L → ∀ Ω : State L 2, ‖Ω‖ = 1 →
      ∀ A : Finset (Vertex L), vonNeumannEntropy Ω A ≤ C * boundary A := by
  rintro ⟨C, hC⟩
  obtain ⟨L, hL, _, A, Ω, hΩ, hgt⟩ := exists_even_grid_entropy_gt_linear_boundary C
  exact (not_le_of_gt hgt) (hC L hL Ω hΩ A)

/-- A concrete four-qubit instance has strictly positive cut entropy. -/
example : ∃ Ω : State 2 2, ‖Ω‖ = 1 ∧
    vonNeumannEntropy Ω (halfGrid 1) = 2 * Real.log 2 ∧
    0 < vonNeumannEntropy Ω (halfGrid 1) := by
  obtain ⟨Ω, hΩ, hS⟩ := exists_halfGrid_entropy_eq_half_log_boundary_sq 1 (by norm_num)
  have hS' : vonNeumannEntropy Ω (halfGrid 1) = 2 * Real.log 2 := by
    rw [hS, boundary_halfGrid 1 (by norm_num)]
    norm_num
    ring
  refine ⟨Ω, hΩ, hS', ?_⟩
  rw [hS']
  exact mul_pos (by norm_num) (Real.log_pos (by norm_num))

example : ∃ L : ℕ, 2 ≤ L ∧ Even L ∧ ∃ A : Finset (Vertex L), ∃ Ω : State L 2,
    ‖Ω‖ = 1 ∧ boundary A < vonNeumannEntropy Ω A := by
  simpa using exists_even_grid_entropy_gt_linear_boundary 1

#check exists_halfGrid_entropy_eq_half_log_boundary_sq
#check exists_even_grid_entropy_gt_linear_boundary
#check not_uniform_all_state_linear_entropy_bound
assert_pure_kernel exists_halfGrid_entropy_eq_half_log_boundary_sq
assert_pure_kernel exists_even_grid_entropy_gt_linear_boundary
assert_pure_kernel not_uniform_all_state_linear_entropy_bound

#print axioms exists_halfGrid_entropy_eq_half_log_boundary_sq
#print axioms exists_even_grid_entropy_gt_linear_boundary
#print axioms not_uniform_all_state_linear_entropy_bound
end PhysProof.GridAreaLaw
