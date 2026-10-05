import Mathlib

/-! Scoping file (designer, lens "adversary", 2026-10-04). Not a tracked module.

Controls for file 03 (definitions repeated; scoping files cannot import each other).

C1. The hypothesis `hlearn` of `procrastination_dominates` is necessary: without it the
    statement is FALSE (a forget-then-relearn learner beats the procrastinator).
C2. Forget-relearn farming on a growing history: with signed progress, a learner whose
    compressor is in a "forgotten" state at the steps in `F` and good at the end earns
    `(a - b)` for every symbol that arrived while it was forgotten. -/

namespace SchmidhuberScope.Adversary

open Finset

def totalProgress (C : ℕ → ℕ → ℝ) (n : ℕ) : ℝ :=
  ∑ t ∈ range n, (C t (t + 1) - C (t + 1) (t + 1))

def addCode (M : ℕ → ℝ) (ℓ : ℕ → ℕ → ℝ) (s t : ℕ) : ℝ := M s + ∑ i ∈ range t, ℓ s i

def procrastinate (ℓ : ℕ → ℕ → ℝ) (n : ℕ) : ℕ → ℕ → ℝ :=
  fun s i => if s < n then ℓ 0 i else ℓ n i

theorem totalProgress_addCode_zero (ℓ : ℕ → ℕ → ℝ) (n : ℕ) :
    totalProgress (addCode (fun _ => 0) ℓ) n = ∑ t ∈ range n, (ℓ t t - ℓ n t) := by
  unfold totalProgress
  have key : ∀ m : ℕ, ∑ t ∈ range m,
      (addCode (fun _ => 0) ℓ t (t + 1) - addCode (fun _ => 0) ℓ (t + 1) (t + 1))
      = ∑ t ∈ range m, (addCode (fun _ => 0) ℓ t (t + 1) - addCode (fun _ => 0) ℓ t t)
        + addCode (fun _ => 0) ℓ 0 0 - addCode (fun _ => 0) ℓ m m := by
    intro m
    induction m with
    | zero => simp
    | succ m ih => rw [sum_range_succ, sum_range_succ, ih]; ring
  rw [key]
  have h1 : ∀ t, addCode (fun _ => 0) ℓ t (t + 1) - addCode (fun _ => 0) ℓ t t = ℓ t t := by
    intro t; unfold addCode; rw [sum_range_succ]; ring
  simp only [h1]
  unfold addCode
  rw [sum_sub_distrib]
  simp

/-- **C1.** Dropping `hlearn` makes procrastination dominance false. -/
theorem procrastination_dominance_needs_hlearn :
    ¬ ∀ (ℓ : ℕ → ℕ → ℝ) (n : ℕ),
        totalProgress (addCode (fun _ => 0) ℓ) n
          ≤ totalProgress (addCode (fun _ => 0) (procrastinate ℓ n)) n := by
  intro h
  have h2 := h (fun s _ => if s = 1 then 5 else 0) 2
  rw [totalProgress_addCode_zero, totalProgress_addCode_zero] at h2
  simp [sum_range_succ, procrastinate] at h2
  norm_num at h2

/-- **C2.** Forget-relearn farming: reward `(a - b)` per symbol that arrived while the
    compressor was in a forgotten state, provided the final state is good. -/
theorem forget_relearn_net (a b : ℝ) (F : ℕ → Prop) [DecidablePred F] (n : ℕ) (hn : ¬ F n) :
    totalProgress (addCode (fun _ => 0) (fun s _ => if F s then a else b)) n
      = (a - b) * ((range n).filter F).card := by
  rw [totalProgress_addCode_zero]
  simp only [if_neg hn]
  have h : ∀ t ∈ range n, ((if F t then a else b) - b) = if F t then (a - b) else 0 := by
    intro t _; split_ifs <;> ring
  rw [sum_congr rfl h, ← sum_filter, sum_const, nsmul_eq_mul]
  ring

end SchmidhuberScope.Adversary

#print axioms SchmidhuberScope.Adversary.procrastination_dominance_needs_hlearn
#print axioms SchmidhuberScope.Adversary.forget_relearn_net
