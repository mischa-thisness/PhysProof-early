import PhysProof.Foundations.Complexity.CookLevin.WordLengthMachine

/-!
# Actual unary equality and order comparators

Compare two separately framed natural numbers by consuming matching true
markers. The first nonmatching pair or the two delimiters ends the machine.
The conclusion records the exact residual operand tapes and preserves the
output suffix. This is a machine component, not yet a clean-output verifier
for a serialized input/certificate pair.
-/
namespace PhysProof.CookLevin.Machines.UnaryCompare
open Turing
open Complexity.Binary (Trace)

abbrev Cfg := TM2.Cfg (fun _ : Fin 3 => Bool) Unit (Bool × Bool)

def programFor (accept : Bool → Bool → Bool) (_ : Unit) : TM2.Stmt (fun _ : Fin 3 => Bool) Unit (Bool × Bool) :=
  .pop 0 (fun v b => (b.getD false, v.2))
    (.pop 1 (fun v b => (v.1, b.getD false))
      (.branch (fun v => v.1 && v.2)
        (.load (fun _ => (false, false)) (.goto fun _ => ()))
        (.push 2 (fun v => accept v.1 v.2) (.load (fun _ => (false, false)) .halt))))

abbrev program := programFor (fun a b => a == b)
abbrev leProgram := programFor (fun a _ => !a)

def cfg (label : Option Unit) (left right output : List Bool) : Cfg :=
  ⟨label, (false, false), fun k => if k = 0 then left else if k = 1 then right else output⟩

theorem stepHeads (accept : Bool → Bool → Bool) (x y : Bool) (left right output : List Bool) :
    TM2.step (programFor accept) (cfg (some ()) (x :: left) (y :: right) output) =
      some (if x && y then cfg (some ()) left right output
        else cfg none left right (accept x y :: output)) := by
  cases x <;> cases y <;>
    change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _) <;>
    congr 2 <;> funext k <;> fin_cases k <;> rfl

/-- Counts actual TM2 steps; consumes a delimiter or a mismatching true marker
from each operand on the final transition. It never consumes either suffix. -/
theorem scanTrace (accept : Bool → Bool → Bool) (a b : ℕ) (leftSuffix rightSuffix output : List Bool) :
    Trace (TM2.step (programFor accept)) (min a b + 1)
      (cfg (some ()) (natBits a ++ leftSuffix) (natBits b ++ rightSuffix) output)
      (cfg none ((natBits a ++ leftSuffix).drop (min a b + 1))
        ((natBits b ++ rightSuffix).drop (min a b + 1)) (accept (decide (min a b < a)) (decide (min a b < b)) :: output)) := by
  induction a generalizing b with
  | zero =>
    cases b with
    | zero =>
      simpa [natBits] using
        Trace.cons (stepHeads accept false false leftSuffix rightSuffix output) (Trace.refl _)
    | succ b =>
      simpa [natBits, List.replicate_succ] using
        Trace.cons (stepHeads accept false true leftSuffix (natBits b ++ rightSuffix) output)
          (Trace.refl _)
  | succ a ih =>
    cases b with
    | zero =>
      simpa [natBits, List.replicate_succ] using
        Trace.cons (stepHeads accept true false (natBits a ++ leftSuffix) rightSuffix output)
          (Trace.refl _)
    | succ b =>
      have step := stepHeads accept true true (natBits a ++ leftSuffix)
        (natBits b ++ rightSuffix) output
      simpa [natBits, List.replicate_succ, Nat.succ_eq_add_one] using
        Trace.cons step (ih b)

/-- The scanner cannot reach past either unary delimiter into its suffix. -/
theorem leftSuffixPreserved (a b : ℕ) (suffix : List Bool) :
    (natBits a ++ suffix).drop (min a b + 1) =
      (natBits a).drop (min a b + 1) ++ suffix := by
  apply List.drop_append_of_le_length
  simpa [natBits] using Nat.add_le_add_right (Nat.min_le_left a b) 1

theorem rightSuffixPreserved (a b : ℕ) (suffix : List Bool) :
    (natBits b ++ suffix).drop (min a b + 1) =
      (natBits b).drop (min a b + 1) ++ suffix := by
  apply List.drop_append_of_le_length
  simpa [natBits] using Nat.add_le_add_right (Nat.min_le_right a b) 1

private theorem equalFlag (a b : ℕ) :
    (decide (min a b < a) == decide (min a b < b)) = decide (a = b) := by
  by_cases h : a ≤ b
  · by_cases he : a = b
    · subst b; simp
    · have hl : a < b := by omega
      simp [Nat.min_eq_left h, hl, he]
  · have hl : b < a := by omega
    have he : a ≠ b := by omega
    simp [Nat.min_eq_right (Nat.le_of_lt hl), hl, he]

private theorem leFlag (a b : ℕ) :
    (!decide (min a b < a)) = decide (a ≤ b) := by
  by_cases h : a ≤ b
  · simp [Nat.min_eq_left h, h]
  · have hl : b < a := by omega
    simp [Nat.min_eq_right (Nat.le_of_lt hl), hl, h]

/-- Equality, with an exact runtime and explicit residual operand contents. -/
theorem compareTrace (a b : ℕ) (leftSuffix rightSuffix output : List Bool) :
    Trace (TM2.step program) (min a b + 1)
      (cfg (some ()) (natBits a ++ leftSuffix) (natBits b ++ rightSuffix) output)
      (cfg none ((natBits a ++ leftSuffix).drop (min a b + 1))
        ((natBits b ++ rightSuffix).drop (min a b + 1)) (decide (a = b) :: output)) := by
  simpa only [equalFlag] using
    scanTrace (fun x y => x == y) a b leftSuffix rightSuffix output

/-- The same finite scanner decides the bound relation a ≤ b. -/
theorem leTrace (a b : ℕ) (leftSuffix rightSuffix output : List Bool) :
    Trace (TM2.step leProgram) (min a b + 1)
      (cfg (some ()) (natBits a ++ leftSuffix) (natBits b ++ rightSuffix) output)
      (cfg none ((natBits a ++ leftSuffix).drop (min a b + 1))
        ((natBits b ++ rightSuffix).drop (min a b + 1)) (decide (a ≤ b) :: output)) := by
  simpa only [leFlag] using
    scanTrace (fun x _ => !x) a b leftSuffix rightSuffix output

example : Trace (TM2.step program) 3
    (cfg (some ()) [true, true, false, true] [true, true, false, false] [false])
    (cfg none [true] [false] [true, false]) :=
  compareTrace 2 2 [true] [false] [false]

example : Trace (TM2.step program) 2
    (cfg (some ()) [true, false, true] [true, true, true, false, false] [])
    (cfg none [true] [true, false, false] [false]) :=
  compareTrace 1 3 [true] [false] []

example : Trace (TM2.step leProgram) 2
    (cfg (some ()) [true, false] [true, true, true, false] [])
    (cfg none [] [true, false] [true]) := leTrace 1 3 [] [] []

example : Trace (TM2.step leProgram) 2
    (cfg (some ()) [true, true, true, false] [true, false] [])
    (cfg none [true, false] [] [false]) := leTrace 3 1 [] [] []

#check compareTrace
#check leTrace
assert_pure_kernel leTrace
assert_pure_kernel compareTrace
end PhysProof.CookLevin.Machines.UnaryCompare
