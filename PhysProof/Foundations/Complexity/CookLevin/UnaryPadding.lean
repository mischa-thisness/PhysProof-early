import PhysProof.Foundations.Complexity.CookLevin.MachinePrimitives

/-!
# Timed arithmetic for certificate padding

Unary subtraction retains the bound counter's zero delimiter when the result
saturates at zero. The zero writer consumes a unary natural and outputs twice
as many false bits, with a clean polynomial-time computation wrapper. These
are components for the envelope construction, not the full padded verifier.
-/
namespace PhysProof.CookLevin.Machines.UnaryPadding
open Turing
open Complexity.Binary (Trace)

abbrev Cfg := TM2.Cfg (fun _ : Bool => Bool) Unit Bool

def cfg (label : Option Unit) (left right : List Bool) : Cfg :=
  ⟨label, false, fun k => if k then right else left⟩

def subtractProgram (_ : Unit) : TM2.Stmt (fun _ : Bool => Bool) Unit Bool :=
  .pop true (fun _ b => b.getD false)
    (.branch id
      (.pop false (fun _ b => b.getD false)
        (.branch id
          (.load (fun _ => false) (.goto fun _ => ()))
          (.push false (fun _ => false) (.load (fun _ => false) (.goto fun _ => ())))))
      (.load (fun _ => false) .halt))

theorem subtractPositiveStep (left right : List Bool) :
    TM2.step subtractProgram (cfg (some ()) (true :: left) (true :: right)) =
      some (cfg (some ()) left right) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  cases k <;> rfl

theorem subtractZeroStep (left right : List Bool) :
    TM2.step subtractProgram (cfg (some ()) (false :: left) (true :: right)) =
      some (cfg (some ()) (false :: left) right) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  cases k <;> rfl

theorem subtractEnd (left right : List Bool) :
    TM2.step subtractProgram (cfg (some ()) left (false :: right)) =
      some (cfg none left right) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  cases k <;> rfl

/-- Subtract any two naturals, including b>a, while preserving both suffixes. -/
theorem subtractTrace (a b : ℕ) (leftSuffix rightSuffix : List Bool) :
    Trace (TM2.step subtractProgram) (b + 1)
      (cfg (some ()) (natBits a ++ leftSuffix) (natBits b ++ rightSuffix))
      (cfg none (natBits (a - b) ++ leftSuffix) rightSuffix) := by
  induction b generalizing a with
  | zero => exact .cons (subtractEnd (natBits a ++ leftSuffix) rightSuffix) (.refl _)
  | succ b ih =>
    cases a with
    | zero =>
      simpa [natBits, List.replicate_succ] using
        Trace.cons (subtractZeroStep leftSuffix (natBits b ++ rightSuffix)) (ih 0)
    | succ a =>
      simpa [natBits, List.replicate_succ] using
        Trace.cons (subtractPositiveStep (natBits a ++ leftSuffix) (natBits b ++ rightSuffix))
          (ih a)

def zeroProgram (_ : Unit) : TM2.Stmt (fun _ : Bool => Bool) Unit Bool :=
  .pop false (fun _ b => b.getD false)
    (.branch id
      (.push true (fun _ => false) (.push true (fun _ => false)
        (.load (fun _ => false) (.goto fun _ => ()))))
      (.load (fun _ => false) .halt))

def zeroMachine : FinTM2 where
  K := Bool
  k₀ := false
  k₁ := true
  Γ _ := Bool
  Λ := Unit
  main := ()
  σ := Bool
  initialState := false
  m := zeroProgram

-- Expose the bundled machine's component types to Lean 4.36 tactic matching.
attribute [local implicit_reducible] zeroMachine

theorem zeroStep (input output : List Bool) :
    TM2.step zeroProgram (cfg (some ()) (true :: input) output) =
      some (cfg (some ()) input (false :: false :: output)) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  cases k <;> rfl

theorem zeroEnd (input output : List Bool) :
    TM2.step zeroProgram (cfg (some ()) (false :: input) output) =
      some (cfg none input output) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  cases k <;> rfl

/-- Two output bits per true marker; the final transition consumes the delimiter. -/
theorem zeroTrace (n : ℕ) (inputSuffix output : List Bool) :
    Trace (TM2.step zeroProgram) (n + 1)
      (cfg (some ()) (natBits n ++ inputSuffix) output)
      (cfg none inputSuffix (List.replicate (2 * n) false ++ output)) := by
  induction n generalizing output with
  | zero => exact .cons (zeroEnd inputSuffix output) (.refl _)
  | succ n ih =>
    have h := Trace.cons (zeroStep (natBits n ++ inputSuffix) output)
      (ih (false :: false :: output))
    have hout : List.replicate (2 * n) false ++ false :: false :: output =
        List.replicate (2 * (n + 1)) false ++ output := by
      rw [Nat.mul_succ, List.replicate_add, List.append_assoc]
      rfl
    rw [hout] at h
    simpa [natBits, List.replicate_succ] using h

theorem zeroCleanTrace (n : ℕ) :
    Trace zeroMachine.step (n + 1) (initList zeroMachine (natBits n))
      (haltList zeroMachine (List.replicate (2 * n) false)) := by
  have h := zeroTrace n [] []
  simp only [List.append_nil] at h
  have hi : initList zeroMachine (natBits n) = cfg (some ()) (natBits n) [] := by
    change TM2.Cfg.mk _ _ _ = TM2.Cfg.mk _ _ _
    congr 1
    funext k
    cases k <;> rfl
  have hf : haltList zeroMachine (List.replicate (2 * n) false) =
      cfg none [] (List.replicate (2 * n) false) := by
    change TM2.Cfg.mk _ _ _ = TM2.Cfg.mk _ _ _
    congr 1
  rw [hi, hf]
  exact h

noncomputable def zeroComputable :
    TM2ComputableInPolyTime natBits id (fun n : ℕ => List.replicate (2 * n) false) where
  tm := zeroMachine
  inputAlphabet := Equiv.refl Bool
  outputAlphabet := Equiv.refl Bool
  time := Polynomial.X
  outputsFun n := by
    refine { steps := n + 1, evals_in_steps := ?_, steps_le_m := ?_ }
    · change (flip bind zeroMachine.step)^[n + 1]
        (some (initList zeroMachine ((natBits n).map id))) =
          some (haltList zeroMachine ((List.replicate (2 * n) false).map id))
      simpa only [List.map_id] using (zeroCleanTrace n).iterate_eq
    · simp [natBits]

example : Trace (TM2.step subtractProgram) 3
    (cfg (some ()) [true, true, true, true, true, false] [true, true, false])
    (cfg none [true, true, true, false] []) := subtractTrace 5 2 [] []

example : Trace (TM2.step subtractProgram) 4
    (cfg (some ()) [true, false, true] [true, true, true, false, false, true])
    (cfg none [false, true] [false, true]) := subtractTrace 1 3 [true] [false, true]

example : Trace zeroMachine.step 3 (initList zeroMachine [true, true, false])
    (haltList zeroMachine [false, false, false, false]) := zeroCleanTrace 2

#check subtractTrace
#check zeroComputable
assert_pure_kernel subtractTrace
assert_pure_kernel zeroComputable
end PhysProof.CookLevin.Machines.UnaryPadding
