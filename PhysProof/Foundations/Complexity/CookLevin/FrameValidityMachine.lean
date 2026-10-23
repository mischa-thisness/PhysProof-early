import PhysProof.Foundations.Complexity.CookLevin.CertificatePadding

/-! A total, finite machine deciding whether a unary-framed pair is well formed.
False payload bits are data. A missing delimiter or short payload is rejected;
all scratch and input tapes are cleared before returning the Boolean result. -/
namespace PhysProof.CookLevin.Machines.FrameValidityMachine
open Turing
open Complexity.Binary (Trace)

abbrev State := Bool × Option Bool
abbrev Cfg := TM2.Cfg (fun _ : Fin 3 => Bool) (Fin 4) State

def program : Fin 4 → TM2.Stmt (fun _ : Fin 3 => Bool) (Fin 4) State
  | 0 => .pop 0 (fun s b => (s.1, b))
      (.branch (fun s => s.2.isSome)
        (.branch (fun s => s.2.getD false)
          (.push 2 (fun _ => true) (.load (fun _ => (false, none)) (.goto fun _ => 0)))
          (.load (fun _ => (false, none)) (.goto fun _ => 1)))
        (.load (fun _ => (false, none)) (.goto fun _ => 2)))
  | 1 => .pop 2 (fun s b => (s.1, b))
      (.branch (fun s => s.2.isSome)
        (.pop 0 (fun s b => (s.1, b))
          (.branch (fun s => s.2.isSome)
            (.load (fun _ => (false, none)) (.goto fun _ => 1))
            (.load (fun _ => (false, none)) (.goto fun _ => 2))))
        (.load (fun _ => (true, none)) (.goto fun _ => 2)))
  | 2 => .pop 0 (fun s b => (s.1, b))
      (.branch (fun s => s.2.isSome)
        (.load (fun s => (s.1, none)) (.goto fun _ => 2))
        (.load (fun s => (s.1, none)) (.goto fun _ => 3)))
  | _ => .pop 2 (fun s b => (s.1, b))
      (.branch (fun s => s.2.isSome)
        (.load (fun s => (s.1, none)) (.goto fun _ => 3))
        (.push 1 Prod.fst (.load (fun _ => (false, none)) .halt)))

def machine : FinTM2 where
  K := Fin 3
  k₀ := 0
  k₁ := 1
  Γ _ := Bool
  Λ := Fin 4
  main := 0
  σ := State
  initialState := (false, none)
  m := program

-- Expose the bundled machine's component types to Lean 4.36 tactic matching.
attribute [local implicit_reducible] machine

def cfg (label : Fin 4) (input counter : List Bool) (accepted : Bool := false) : Cfg :=
  ⟨some label, (accepted, none), fun k => if k = 0 then input else if k = 1 then [] else counter⟩

theorem initCfg (bits : List Bool) : initList machine bits = cfg 0 bits [] := by
  change TM2.Cfg.mk _ _ _ = TM2.Cfg.mk _ _ _
  congr 1
  funext k
  change Fin 3 at k
  fin_cases k <;> rfl

theorem headerTrue (bits counter : List Bool) :
    TM2.step program (cfg 0 (true :: bits) counter) = some (cfg 0 bits (true :: counter)) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem headerFalse (bits counter : List Bool) :
    TM2.step program (cfg 0 (false :: bits) counter) = some (cfg 1 bits counter) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem headerEmpty (counter : List Bool) :
    TM2.step program (cfg 0 [] counter) = some (cfg 2 [] counter false) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem takeCons (b c : Bool) (bits counter : List Bool) :
    TM2.step program (cfg 1 (b :: bits) (c :: counter)) = some (cfg 1 bits counter) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem takeDone (bits : List Bool) :
    TM2.step program (cfg 1 bits []) = some (cfg 2 bits [] true) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem takeMissing (b : Bool) (counter : List Bool) :
    TM2.step program (cfg 1 [] (b :: counter)) = some (cfg 2 [] counter false) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem clearInputCons (b : Bool) (bits counter : List Bool) (accepted : Bool) :
    TM2.step program (cfg 2 (b :: bits) counter accepted) =
      some (cfg 2 bits counter accepted) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem clearInputEnd (counter : List Bool) (accepted : Bool) :
    TM2.step program (cfg 2 [] counter accepted) = some (cfg 3 [] counter accepted) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem clearCounterCons (b : Bool) (counter : List Bool) (accepted : Bool) :
    TM2.step program (cfg 3 [] (b :: counter) accepted) = some (cfg 3 [] counter accepted) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem clearCounterEnd (accepted : Bool) :
    TM2.step program (cfg 3 [] [] accepted) = some (haltList machine [accepted]) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem clearCounterTrace (counter : List Bool) (accepted : Bool) :
    Trace (TM2.step program) (counter.length + 1) (cfg 3 [] counter accepted)
      (haltList machine [accepted]) := by
  induction counter with
  | nil => exact .cons (clearCounterEnd accepted) (.refl _)
  | cons b counter ih => exact .cons (clearCounterCons b counter accepted) ih

theorem cleanupTrace (bits counter : List Bool) (accepted : Bool) :
    Trace (TM2.step program) (bits.length + counter.length + 2) (cfg 2 bits counter accepted)
      (haltList machine [accepted]) := by
  induction bits with
  | nil =>
    simpa only [List.length_nil, Nat.zero_add, Nat.add_assoc] using
      Trace.cons (clearInputEnd counter accepted) (clearCounterTrace counter accepted)
  | cons b bits ih =>
    simpa [Nat.add_assoc, Nat.add_comm, Nat.add_left_comm] using
      Trace.cons (clearInputCons b bits counter accepted) ih

theorem headerTrace (n : ℕ) (bits counter : List Bool) :
    Trace (TM2.step program) (n + 1) (cfg 0 (natBits n ++ bits) counter)
      (cfg 1 bits (List.replicate n true ++ counter)) := by
  induction n generalizing counter with
  | zero => exact .cons (headerFalse bits counter) (.refl _)
  | succ n ih =>
    have h := Trace.cons (headerTrue (natBits n ++ bits) counter) (ih (true :: counter))
    have hr : List.replicate n true ++ true :: counter =
        true :: (List.replicate n true ++ counter) := by
      calc
        _ = (List.replicate n true ++ [true]) ++ counter := (List.append_assoc ..).symm
        _ = List.replicate (n + 1) true ++ counter := by rw [← List.replicate_succ']
        _ = _ := by rw [List.replicate_succ, List.cons_append]
    rw [hr] at h
    simpa [natBits, List.replicate_succ] using h

theorem takeTrace (word rest : List Bool) :
    Trace (TM2.step program) (word.length + 1)
      (cfg 1 (word ++ rest) (List.replicate word.length true)) (cfg 2 rest [] true) := by
  induction word with
  | nil => exact .cons (takeDone rest) (.refl _)
  | cons b word ih => exact .cons (takeCons b true (word ++ rest) _) ih

/-- Every valid framed pair is accepted, with all non-output storage cleared. -/
theorem validTrace (word rest : List Bool) :
    Trace machine.step ((pairBits (word, rest)).length + 3)
      (initList machine (pairBits (word, rest))) (haltList machine [true]) := by
  rw [initCfg]
  have header := headerTrace word.length (word ++ rest) []
  simp only [List.append_nil] at header
  have h := header.trans ((takeTrace word rest).trans (cleanupTrace rest [] true))
  change Trace (TM2.step program) _ _ _
  simpa [pairBits, natBits, Nat.add_assoc, Nat.add_comm, Nat.add_left_comm] using h

/-- A header with no terminating false bit is rejected. -/
theorem noHeaderTrace (n : ℕ) (counter : List Bool) :
    Trace (TM2.step program) (2 * n + counter.length + 3)
      (cfg 0 (List.replicate n true) counter) (haltList machine [false]) := by
  induction n generalizing counter with
  | zero =>
    simpa [Nat.add_assoc, Nat.add_comm, Nat.add_left_comm] using
      Trace.cons (headerEmpty counter) (cleanupTrace [] counter false)
  | succ n ih =>
    have hstep := Trace.cons (headerTrue (List.replicate n true) counter)
      (ih (true :: counter))
    have hcount : 2 * n + (true :: counter).length + 3 + 1 =
        2 * (n + 1) + counter.length + 3 := by simp only [List.length_cons]; omega
    rw [hcount] at hstep
    simpa only [List.replicate_succ] using hstep

/-- Exhausting the input before its declared first-word length is rejected. -/
theorem shortTakeTrace (bits : List Bool) (extra : ℕ) :
    Trace (TM2.step program) (bits.length + extra + 3)
      (cfg 1 bits (List.replicate (bits.length + extra + 1) true))
      (haltList machine [false]) := by
  induction bits with
  | nil =>
    simpa [List.replicate_succ, Nat.add_assoc] using
      Trace.cons (takeMissing true (List.replicate extra true))
        (cleanupTrace [] (List.replicate extra true) false)
  | cons b bits ih =>
    have hstep := Trace.cons
      (takeCons b true bits (List.replicate (bits.length + extra + 1) true)) ih
    have hcount : bits.length + extra + 3 + 1 = (b :: bits).length + extra + 3 := by
      simp only [List.length_cons]; omega
    have hcounter : (b :: bits).length + extra + 1 = (bits.length + extra + 1) + 1 := by
      simp only [List.length_cons]; omega
    rw [hcount] at hstep
    rw [hcounter, List.replicate_succ]
    exact hstep

/-- Short payloads, including false data bits, cannot pass the parser. -/
theorem shortTrace (n : ℕ) (bits : List Bool) (h : bits.length < n) :
    Trace machine.step (2 * n + 3) (initList machine (natBits n ++ bits))
      (haltList machine [false]) := by
  rw [initCfg]
  have hn : n = bits.length + (n - bits.length - 1) + 1 := by omega
  have header := headerTrace n bits []
  simp only [List.append_nil] at header
  have take := shortTakeTrace bits (n - bits.length - 1)
  rw [← hn] at take
  have run := header.trans take
  have hcount : n + 1 + (bits.length + (n - bits.length - 1) + 3) = 2 * n + 3 := by
    omega
  rw [hcount] at run
  exact run

theorem noHeader_eq (bits : List Bool) (h : readHeader bits = none) :
    bits = List.replicate bits.length true := by
  induction bits with
  | nil => rfl
  | cons b bits ih =>
    cases b with
    | false => simp [readHeader] at h
    | true =>
      cases he : readHeader bits with
      | none => simpa [List.replicate_succ] using congrArg (true :: ·) (ih he)
      | some p => simp [readHeader, he] at h

/-- Total acceptance/rejection, including arbitrary malformed bit strings. -/
theorem allTrace (bits : List Bool) :
    ∃ steps, steps ≤ 2 * bits.length + 3 ∧
      Trace machine.step steps (initList machine bits)
        (haltList machine [(unpairBits bits).isSome]) := by
  cases he : readHeader bits with
  | none =>
    refine ⟨2 * bits.length + 3, le_rfl, ?_⟩
    have run := noHeaderTrace bits.length []
    change Trace (TM2.step program) _ _ _
    simpa only [List.length_nil, Nat.add_zero, ← noHeader_eq bits he,
      ← initCfg, unpairBits, he, Option.bind_none, Option.isSome_none, bind] using run
  | some p =>
    rcases p with ⟨n, rest⟩
    have hs := CertificatePadding.readHeader_sound bits n rest he
    by_cases hn : n ≤ rest.length
    · have hv : bits = pairBits (rest.take n, rest.drop n) := by
        rw [hs]
        simp [pairBits, List.length_take, Nat.min_eq_left hn, List.append_assoc]
      refine ⟨bits.length + 3, by omega, ?_⟩
      have ha : (unpairBits bits).isSome = true := by simp [unpairBits, he, hn]
      rw [ha]
      simpa only [← hv] using validTrace (rest.take n) (rest.drop n)
    · refine ⟨2 * n + 3, ?_, ?_⟩
      · rw [hs]
        simp only [natBits, List.length_append, List.length_replicate,
          List.length_singleton]
        omega
      · have ha : (unpairBits bits).isSome = false := by simp [unpairBits, he, hn]
        rw [ha]
        simpa only [← hs] using shortTrace n rest (by omega)

noncomputable def computableInPolyTime :
    TM2ComputableInPolyTime id (fun b : Bool => [b])
      (fun bits : List Bool => (unpairBits bits).isSome) where
  tm := machine
  inputAlphabet := Equiv.refl Bool
  outputAlphabet := Equiv.refl Bool
  time := 2 * Polynomial.X + 3
  outputsFun bits := by
    let steps := Classical.choose (allTrace bits)
    have bound := (Classical.choose_spec (allTrace bits)).1
    have trace := (Classical.choose_spec (allTrace bits)).2
    refine { steps := steps, evals_in_steps := ?_, steps_le_m := ?_ }
    · change (flip bind machine.step)^[steps]
        (some (initList machine (bits.map id))) =
          some (haltList machine ([(unpairBits bits).isSome].map id))
      simpa only [List.map_id, steps] using trace.iterate_eq
    · simpa [steps] using bound

theorem finiteAlphabet : FiniteAlphabet machine := by
  intro k
  change Finite Bool
  infer_instance

example : Trace machine.step 7 (initList machine [true, true, false, true])
    (haltList machine [false]) := shortTrace 2 [true] (by decide)
example : Trace machine.step 7 (initList machine [true, true])
    (haltList machine [false]) := by
  rw [initCfg]
  exact noHeaderTrace 2 []
example : Trace machine.step 3 (initList machine [])
    (haltList machine [false]) := by
  rw [initCfg]
  exact noHeaderTrace 0 []
example : Trace machine.step 7 (initList machine [true, false, false, true])
    (haltList machine [true]) := validTrace [false] [true]

#check validTrace
#check allTrace
#check computableInPolyTime
assert_pure_kernel validTrace
assert_pure_kernel noHeaderTrace
assert_pure_kernel shortTrace
assert_pure_kernel computableInPolyTime
end PhysProof.CookLevin.Machines.FrameValidityMachine
