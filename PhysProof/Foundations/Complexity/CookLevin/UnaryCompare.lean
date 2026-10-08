import PhysProof.Foundations.Complexity.CookLevin.WordLengthMachine

/-!
# An actual unary equality comparator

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

def program (_ : Unit) : TM2.Stmt (fun _ : Fin 3 => Bool) Unit (Bool × Bool) :=
  .pop 0 (fun v b => (b.getD false, v.2))
    (.pop 1 (fun v b => (v.1, b.getD false))
      (.branch (fun v => v.1 && v.2)
        (.load (fun _ => (false, false)) (.goto fun _ => ()))
        (.push 2 (fun v => v.1 == v.2) (.load (fun _ => (false, false)) .halt))))

def cfg (label : Option Unit) (left right output : List Bool) : Cfg :=
  ⟨label, (false, false), fun k => if k = 0 then left else if k = 1 then right else output⟩

theorem stepHeads (x y : Bool) (left right output : List Bool) :
    TM2.step program (cfg (some ()) (x :: left) (y :: right) output) =
      some (if x && y then cfg (some ()) left right output
        else cfg none left right ((x == y) :: output)) := by
  cases x <;> cases y <;>
    change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _) <;>
    congr 2 <;> funext k <;> fin_cases k <;> rfl

/-- Counts actual TM2 steps; consumes a delimiter or a mismatching true marker
from each operand on the final transition. It never consumes either suffix. -/
theorem compareTrace (a b : ℕ) (leftSuffix rightSuffix output : List Bool) :
    Trace (TM2.step program) (min a b + 1)
      (cfg (some ()) (natBits a ++ leftSuffix) (natBits b ++ rightSuffix) output)
      (cfg none ((natBits a ++ leftSuffix).drop (min a b + 1))
        ((natBits b ++ rightSuffix).drop (min a b + 1)) ((decide (a = b)) :: output)) := by
  induction a generalizing b with
  | zero =>
    cases b with
    | zero =>
      simpa [natBits] using
        Trace.cons (stepHeads false false leftSuffix rightSuffix output) (Trace.refl _)
    | succ b =>
      simpa [natBits, List.replicate_succ] using
        Trace.cons (stepHeads false true leftSuffix (natBits b ++ rightSuffix) output)
          (Trace.refl _)
  | succ a ih =>
    cases b with
    | zero =>
      simpa [natBits, List.replicate_succ] using
        Trace.cons (stepHeads true false (natBits a ++ leftSuffix) rightSuffix output)
          (Trace.refl _)
    | succ b =>
      have step := stepHeads true true (natBits a ++ leftSuffix)
        (natBits b ++ rightSuffix) output
      simpa [natBits, List.replicate_succ, Nat.succ_eq_add_one] using
        Trace.cons step (ih b)

example : Trace (TM2.step program) 3
    (cfg (some ()) [true, true, false, true] [true, true, false, false] [false])
    (cfg none [true] [false] [true, false]) :=
  compareTrace 2 2 [true] [false] [false]

example : Trace (TM2.step program) 2
    (cfg (some ()) [true, false, true] [true, true, true, false, false] [])
    (cfg none [true] [true, false, false] [false]) :=
  compareTrace 1 3 [true] [false] []

#check compareTrace
assert_pure_kernel compareTrace
end PhysProof.CookLevin.Machines.UnaryCompare
