import Mathlib.Analysis.RCLike.Basic
import Mathlib.Tactic
import PhysProof.Util.AssertPureKernel

/-!
# Two Grover iterations on eight basis states

This finite real-amplitude circuit starts in the uniform unit vector, flips
one marked basis amplitude, and reflects about the uniform vector. Two
iterations give success probability 121/128 by the Born rule. The target is
basis state zero; relabeling gives any single marked state. This does not prove
the general query lower bound or introduce experimental success data.
-/
noncomputable section
namespace PhysProof.GroverThreeQubit
open scoped BigOperators

abbrev State := Fin 8 → ℝ

def initial : State := fun _ => 1 / Real.sqrt 8

/-- Phase oracle for the marked basis state zero. -/
def oracle (ψ : State) : State := fun i => if i = 0 then -ψ i else ψ i

/-- Reflection about the uniform state: twice the mean minus each amplitude. -/
def diffusion (ψ : State) : State := fun i => 2 * (∑ j, ψ j) / 8 - ψ i

def step (ψ : State) : State := diffusion (oracle ψ)
def afterTwo : State := step (step initial)
def successProbability : ℝ := afterTwo 0 ^ 2

theorem afterTwo_amplitude (i : Fin 8) :
    afterTwo i = if i = 0 then 11 / (4 * Real.sqrt 8) else -1 / (4 * Real.sqrt 8) := by
  fin_cases i <;>
    norm_num [afterTwo, step, diffusion, oracle, initial, Fin.sum_univ_succ] <;> ring

theorem initial_unit : ∑ i, initial i ^ 2 = 1 := by
  norm_num [initial, div_pow, Real.sq_sqrt]

theorem successProbability_eq : successProbability = 121 / 128 := by
  norm_num [successProbability, afterTwo_amplitude, div_pow, mul_pow, Real.sq_sqrt]

theorem afterTwo_unit : ∑ i, afterTwo i ^ 2 = 1 := by
  norm_num [afterTwo_amplitude, Fin.sum_univ_succ, div_pow, mul_pow, Real.sq_sqrt]

#check afterTwo_amplitude
#check successProbability_eq
example : (9 / 10 : ℝ) < successProbability := by rw [successProbability_eq]; norm_num
assert_pure_kernel initial_unit
assert_pure_kernel afterTwo_unit
assert_pure_kernel successProbability_eq
end PhysProof.GroverThreeQubit
