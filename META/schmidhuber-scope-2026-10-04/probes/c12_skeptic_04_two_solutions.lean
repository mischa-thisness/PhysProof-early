/-
Scoping file (mathematical skeptic, candidate c12, 2026-10-05). NOT project source.
Realizable TWO-solution witness for the synchronous reward equation: integer reward entry,
two prefix-free binary codes, and two distinct integers r with r = |old code| - |new code|.
Self-contained over Mathlib.
-/
import Mathlib

set_option autoImplicit false

namespace SchmidhuberScope.C12Skeptic4

/-- sign bit, then `|r|` in unary with a terminator. Length `|r| + 2`. -/
def enc (r : ℤ) : List Bool := decide (0 ≤ r) :: (List.replicate r.natAbs true ++ [false])

theorem replicate_prefix_aux : ∀ (m n : ℕ) (u : List Bool),
    List.replicate m true ++ [false] ++ u = List.replicate n true ++ [false] → m = n
  | 0, 0, _, _ => rfl
  | 0, n + 1, u, h => by simp [List.replicate_succ] at h
  | m + 1, 0, u, h => by simp [List.replicate_succ] at h
  | m + 1, n + 1, u, h => by
      simp only [List.replicate_succ, List.cons_append, List.cons.injEq, true_and] at h
      exact congrArg (· + 1) (replicate_prefix_aux m n u h)

theorem enc_prefix_free (a b : ℤ) (h : enc a <+: enc b) : a = b := by
  obtain ⟨u, hu⟩ := h
  unfold enc at hu
  simp only [List.cons_append, List.cons.injEq, decide_eq_decide] at hu
  obtain ⟨hs, ht⟩ := hu
  have hm := replicate_prefix_aux _ _ u ht
  omega

/-- the "old" compressor spends one extra trailing bit on the reward value 1 only. -/
def encOld2 (r : ℤ) : List Bool := if r = 1 then [true, true, false, false] else enc r

theorem encOld2_prefix_free (a b : ℤ) (h : encOld2 a <+: encOld2 b) : a = b := by
  unfold encOld2 at h
  by_cases ha : a = 1 <;> by_cases hb : b = 1
  · rw [ha, hb]
  · rw [if_pos ha, if_neg hb] at h
    exfalso
    obtain ⟨u, hu⟩ := h
    unfold enc at hu
    rcases hn : b.natAbs with _ | _ | k
    · rw [hn] at hu; simp at hu
    · rw [hn] at hu; simp [List.replicate_succ] at hu
    · rw [hn] at hu; simp [List.replicate_succ] at hu
  · rw [if_neg ha, if_pos hb] at h
    exfalso
    obtain ⟨u, hu⟩ := h
    unfold enc at hu
    rcases hn : a.natAbs with _ | _ | k
    · rw [hn] at hu; simp at hu
    · rw [hn] at hu
      simp [List.replicate_succ] at hu
      obtain ⟨h0, -⟩ := hu
      omega
    · rw [hn] at hu; simp [List.replicate_succ] at hu
  · rw [if_neg ha, if_neg hb] at h
    exact enc_prefix_free a b h

/-- **Realizable two solutions.** Both codes prefix-free; `r = 0` and `r = 1` both satisfy
    `r = |old code of r| - |new code of r|`. -/
theorem sync_two_solutions_realizable :
    (∀ a b : ℤ, enc a <+: enc b → a = b) ∧ (∀ a b : ℤ, encOld2 a <+: encOld2 b → a = b) ∧
    (0 : ℤ) = ((encOld2 0).length : ℤ) - ((enc 0).length : ℤ) ∧
    (1 : ℤ) = ((encOld2 1).length : ℤ) - ((enc 1).length : ℤ) := by
  refine ⟨enc_prefix_free, encOld2_prefix_free, ?_, ?_⟩
  · simp [encOld2, enc]
  · simp [encOld2, enc]

end SchmidhuberScope.C12Skeptic4

open SchmidhuberScope.C12Skeptic4
#print axioms encOld2_prefix_free
#print axioms sync_two_solutions_realizable
