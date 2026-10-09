/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import QuantumInfo.Finite.Entanglement
import PhysProof.Util.AssertPureKernel

/-!
# Entropy change with an unchanged marginal

If two bipartite mixed states have the same second marginal, their total
entropies differ by at most the sum of their first-marginal entropies, hence
by twice the logarithm of the first subsystem's dimension. This finite-state
estimate requires no gap or purity. Its application to a supported gate on a
grid still requires identifying the untouched marginal of the grid reduction.
-/
set_option autoImplicit false
noncomputable section
namespace PhysProof.LocalEntropyChange
variable {A B : Type*} [Fintype A] [Fintype B] [DecidableEq A] [DecidableEq B]

/-- Equality of the second marginal's entropy is enough for the quantitative bound. -/
theorem abs_entropy_sub_le_of_marginal_entropy_eq (ρ σ : MState (A × B))
    (h : Sᵥₙ ρ.traceLeft = Sᵥₙ σ.traceLeft) :
    |Sᵥₙ ρ - Sᵥₙ σ| ≤ Sᵥₙ ρ.traceRight + Sᵥₙ σ.traceRight := by
  have hρup := Sᵥₙ_subadditivity ρ
  have hσup := Sᵥₙ_subadditivity σ
  have hρlow := Sᵥₙ_triangle_ineq_one_way ρ.SWAP
  have hσlow := Sᵥₙ_triangle_ineq_one_way σ.SWAP
  simp only [MState.traceRight_SWAP, MState.traceLeft_SWAP, Sᵥₙ_of_SWAP_eq] at hρlow hσlow
  rw [abs_sub_le_iff]
  constructor <;> linarith

/-- If only a subsystem of dimension card A can change, entropy changes by at most 2 log(card A). -/
theorem abs_entropy_sub_le_of_marginal_eq (ρ σ : MState (A × B))
    (h : ρ.traceLeft = σ.traceLeft) :
    |Sᵥₙ ρ - Sᵥₙ σ| ≤ 2 * Real.log (Fintype.card A) := by
  have hlocal := abs_entropy_sub_le_of_marginal_entropy_eq ρ σ (congrArg Sᵥₙ h)
  have hρdim := Sᵥₙ_le_log_d ρ.traceRight
  have hσdim := Sᵥₙ_le_log_d σ.traceRight
  simp only [Finset.card_univ] at hρdim hσdim
  linarith

example (ρ σ : MState (Fin 2 × Fin 16)) (h : ρ.traceLeft = σ.traceLeft) :
    |Sᵥₙ ρ - Sᵥₙ σ| ≤ 2 * Real.log 2 := by
  simpa using abs_entropy_sub_le_of_marginal_eq ρ σ h

/-- An unchanged marginal does not imply unchanged entropy:
mix one qubit beside a trivial system. -/
theorem nonzero_change_control :
    let ρ : MState (Fin 2 × Unit) := MState.uniform
    let σ : MState (Fin 2 × Unit) := MState.pure (Ket.basis (0, ()))
    ρ.traceLeft = σ.traceLeft ∧ |Sᵥₙ ρ - Sᵥₙ σ| = Real.log 2 ∧ 0 < Real.log 2 := by
  dsimp only
  have hlog : 0 < Real.log 2 := Real.log_pos (by norm_num)
  have hu : Sᵥₙ (MState.uniform : MState (Fin 2 × Unit)) = Real.log 2 := by
    rw [MState.uniform, Sᵥₙ_ofClassical ProbDistribution.uniform, Hₛ_uniform,
      Finset.card_univ]
    norm_num
  refine ⟨Subsingleton.allEq _ _, ?_, hlog⟩
  rw [hu, Sᵥₙ_of_pure_zero, sub_zero, abs_of_pos hlog]

#check abs_entropy_sub_le_of_marginal_eq
assert_pure_kernel abs_entropy_sub_le_of_marginal_entropy_eq
assert_pure_kernel abs_entropy_sub_le_of_marginal_eq
assert_pure_kernel nonzero_change_control
end PhysProof.LocalEntropyChange
