import PhysProof.Foundations.Complexity.CookLevin.StackMachines

/-!
# A timed splitter for the source's framed pairs

The unary header counts how many following bits belong to the first word.
Those bits are moved through a reversal stack; the untouched suffix is the
second word. Both words retain their original order, and counter, scratch and
register are cleared. This is a multiple-output machine component, not the
complete certificate verifier or a generic single-output computation wrapper.
-/
namespace PhysProof.CookLevin.Machines.PairSplitMachine
open Turing
open Complexity.Binary (Trace)

def program : Fin 4 → TM2.Stmt (fun _ : Fin 4 => Bool) (Fin 4) (Option Bool)
  | 0 => .push 3 (fun _ => false) (.goto fun _ => 1)
  | 1 => .pop 0 (fun _ b => b)
      (.branch (fun b => b.getD false)
        (.push 3 (fun _ => true) (.load (fun _ => none) (.goto fun _ => 1)))
        (.load (fun _ => none) (.goto fun _ => 2)))
  | 2 => .pop 3 (fun _ b => b)
      (.branch (fun b => b.getD false)
        (.pop 0 (fun _ b => b) (.push 1 (fun b => b.getD false)
          (.load (fun _ => none) (.goto fun _ => 2))))
        (.load (fun _ => none) (.goto fun _ => 3)))
  | _ => .pop 1 (fun _ b => b)
      (.branch Option.isSome
        (.push 2 (fun b => b.getD false) (.load (fun _ => none) (.goto fun _ => 3)))
        (.load (fun _ => none) .halt))

def machine : FinTM2 where
  K := Fin 4
  k₀ := 0
  k₁ := 2
  Γ _ := Bool
  Λ := Fin 4
  main := 0
  σ := Option Bool
  initialState := none
  m := program

-- Expose the bundled machine's component types to Lean 4.36 tactic matching.
attribute [local implicit_reducible] machine FinTM2.Cfg

abbrev Cfg := TM2.Cfg (fun _ : Fin 4 => Bool) (Fin 4) (Option Bool)

def cfg (label : Option (Fin 4)) (input scratch output counter : List Bool) : Cfg :=
  ⟨label, none, fun (k : Fin 4) => if k = 0 then input else if k = 1 then scratch
    else if k = 2 then output else counter⟩

theorem startStep (bits : List Bool) :
    (TM2.step program) (initList machine bits) = some (cfg (some 1) bits [] [] [false]) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem headerTrue (bits scratch output counter : List Bool) :
    (TM2.step program) (cfg (some 1) (true :: bits) scratch output counter) =
      some (cfg (some 1) bits scratch output (true :: counter)) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem headerFalse (bits scratch output counter : List Bool) :
    (TM2.step program) (cfg (some 1) (false :: bits) scratch output counter) =
      some (cfg (some 2) bits scratch output counter) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem headerTrace (n m : ℕ) (bits scratch output : List Bool) :
    Trace (TM2.step program) (n + 1)
      (cfg (some 1) (natBits n ++ bits) scratch output (natBits m))
      (cfg (some 2) bits scratch output (natBits (n + m))) := by
  induction n generalizing m with
  | zero =>
    simpa only [Nat.zero_add, natBits, List.replicate_zero, List.nil_append,
      List.singleton_append] using
      Trace.cons (headerFalse bits scratch output (natBits m)) (Trace.refl _)
  | succ n ih =>
    have step : (TM2.step program)
        (cfg (some 1) (natBits (n + 1) ++ bits) scratch output (natBits m)) =
        some (cfg (some 1) (natBits n ++ bits) scratch output (natBits (m + 1))) := by
      simpa [natBits, List.replicate_succ] using
        headerTrue (natBits n ++ bits) scratch output (natBits m)
    simpa [Nat.add_assoc, Nat.add_comm, Nat.add_left_comm] using
      Trace.cons step (ih (m + 1))

theorem takeStep (b : Bool) (bits scratch output counter : List Bool) :
    (TM2.step program) (cfg (some 2) (b :: bits) scratch output (true :: counter)) =
      some (cfg (some 2) bits (b :: scratch) output counter) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem takeEnd (bits scratch output : List Bool) :
    (TM2.step program) (cfg (some 2) bits scratch output [false]) =
      some (cfg (some 3) bits scratch output []) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem takeTrace (word rest scratch output : List Bool) :
    Trace (TM2.step program) (word.length + 1)
      (cfg (some 2) (word ++ rest) scratch output (natBits word.length))
      (cfg (some 3) rest (word.reverse ++ scratch) output []) := by
  induction word generalizing scratch with
  | nil => exact .cons (takeEnd rest scratch output) (.refl _)
  | cons b word ih =>
    simpa [natBits, List.replicate_succ, List.reverse_cons, List.append_assoc] using
      Trace.cons (takeStep b (word ++ rest) scratch output (natBits word.length))
        (ih (b :: scratch))

theorem restoreStep (b : Bool) (bits scratch output counter : List Bool) :
    (TM2.step program) (cfg (some 3) bits (b :: scratch) output counter) =
      some (cfg (some 3) bits scratch (b :: output) counter) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem restoreEnd (bits output counter : List Bool) :
    (TM2.step program) (cfg (some 3) bits [] output counter) =
      some (cfg none bits [] output counter) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem restoreTrace (bits scratch output counter : List Bool) :
    Trace (TM2.step program) (scratch.length + 1)
      (cfg (some 3) bits scratch output counter)
      (cfg none bits [] (scratch.reverse ++ output) counter) := by
  induction scratch generalizing output with
  | nil => exact .cons (restoreEnd bits output counter) (.refl _)
  | cons b scratch ih =>
    simpa [List.reverse_cons, List.append_assoc] using
      Trace.cons (restoreStep b bits scratch output counter) (ih (b :: output))

/-- Exact splitting runtime. False bits inside either word remain ordinary data. -/
theorem splitTrace (word certificate : List Bool) :
    Trace (TM2.step program) (3 * word.length + 4)
      (initList machine (pairBits (word, certificate)))
      (cfg none certificate [] word []) := by
  have header := headerTrace word.length 0 (word ++ certificate) [] []
  simp only [Nat.add_zero] at header
  have take := takeTrace word certificate [] []
  simp only [List.append_nil] at take
  have restore := restoreTrace certificate word.reverse [] []
  simp only [List.length_reverse, List.reverse_reverse, List.append_nil] at restore
  have start := startStep (pairBits (word, certificate))
  simp only [pairBits, List.append_assoc] at start
  have h := Trace.cons start (header.trans (take.trans restore))
  have hcount : word.length + 1 + (word.length + 1 + (word.length + 1)) + 1 =
      3 * word.length + 4 := by omega
  rw [hcount] at h
  simpa only [pairBits, List.append_assoc] using h

theorem splitTimeBound (word certificate : List Bool) :
    3 * word.length + 4 ≤ 2 * (pairBits (word, certificate)).length + 2 := by
  simp only [pairBits, natBits, List.length_append, List.length_replicate,
    List.length_singleton]
  omega

example : Trace (TM2.step program) 10
    (initList machine [true, true, false, false, true, false, false, true])
    (cfg none [false, false, true] [] [false, true] []) :=
  splitTrace [false, true] [false, false, true]

example : Trace (TM2.step program) 4
    (initList machine [false, true, false]) (cfg none [true, false] [] [] []) :=
  splitTrace [] [true, false]

#check splitTrace
assert_pure_kernel splitTrace
assert_pure_kernel splitTimeBound
end PhysProof.CookLevin.Machines.PairSplitMachine
