/-
SPDX-License-Identifier: Apache-2.0
Adapted from OpenAI math adc7f1241b42e322a6451854ab7e4b4c146bf78a,
lean/OAI/NumberTheory/SingleFold/CounterMachine.lean.
PhysProof changes: namespace/imports and local Mathlib compatibility.
The Diophantine encoding dependency is omitted; the counter simulation is retained.
See LICENSES/Apache-2.0.txt.
-/
import Mathlib.Data.Nat.SuccPred
import Mathlib.Tactic

namespace PhysProof.CounterUniversality

namespace Counter

section
inductive Instr (Q J : Type)
  | halt
  | inc (j : J) (p : Q)
  | test (j : J) (pzero pdec : Q)
  deriving DecidableEq

structure Machine (Q J : Type) where
  instr : Q → Instr Q J
  start : Q
  halt : Q
  halt_iff : ∀q,instr q=Instr.halt ↔ q=halt

structure Cfg (Q J : Type) where
  state : Q
  value : J → ℕ

variable {Q J : Type} [DecidableEq Q] [DecidableEq J]
def next (M : Machine Q J) (c : Cfg Q J) : Cfg Q J :=
  match M.instr c.state with
  | .halt => c
  | .inc j p => ⟨p,Function.update c.value j (c.value j+1)⟩
  | .test j p0 pd => if c.value j=0 then ⟨p0,c.value⟩ else ⟨pd,Function.update c.value j (c.value j-1)⟩
def run (M : Machine Q J) (d : J → ℕ) (t : ℕ) : Cfg Q J := (next M)^[t] ⟨M.start,d⟩
omit [DecidableEq Q] in
@[simp] lemma run_zero (M : Machine Q J) (d : J → ℕ) : run M d 0=⟨M.start,d⟩ := rfl
omit [DecidableEq Q] in
lemma run_succ (M : Machine Q J) (d : J → ℕ) (t : ℕ) : run M d (t+1)=next M (run M d t) :=
  Function.iterate_succ_apply' _ _ _
def HaltsAt (M : Machine Q J) (d : J → ℕ) (T : ℕ) : Prop :=
  (run M d T).state=M.halt ∧ ∀t < T,(run M d t).state≠M.halt
def Halts (M : Machine Q J) (d : J → ℕ) : Prop := ∃T,HaltsAt M d T
omit [DecidableEq Q] in
lemma haltsAt_unique {M : Machine Q J} {d : J → ℕ} {T U : ℕ}
    (hT : HaltsAt M d T) (hU : HaltsAt M d U) : T=U := by
  rcases lt_trichotomy T U with h|h|h
  · exact False.elim (hU.2 T h hT.1)
  · exact h
  · exact False.elim (hT.2 U h hU.1)
omit [DecidableEq Q] in
lemma value_bound (M : Machine Q J) (d : J → ℕ) (t : ℕ) (j : J) : (run M d t).value j ≤ d j+t := by
  induction t with
  | zero => simp
  | succ t ih =>
    rw [run_succ,next]
    split
    · omega
    · rename_i k p hk
      dsimp
      by_cases h : j=k
      · subst j; simp; omega
      · simp [Function.update_of_ne h]; omega
    · rename_i k p0 pd hk
      split
      · change (run M d t).value j ≤ d j+(t+1)
        omega
      · dsimp
        by_cases h : j=k
        · subst j; simp; omega
        · simp [Function.update_of_ne h]; omega

end
end Counter
end PhysProof.CounterUniversality
