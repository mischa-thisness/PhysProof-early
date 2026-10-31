import PhysProof.Foundations.Complexity.CookLevin.FrameValidityMachine

/-! A total finite-alphabet decoder. The output encoding is false for failure,
and true followed by the first framed word for success. The input suffix is
ignored and cleared, as required by CertificatePadding.decode. All non-output
storage and the register are cleared; this is an actual computation, not just
a decoding function with an asserted complexity class. -/
namespace PhysProof.CookLevin.Machines.FrameDecoderMachine
open Turing
open Complexity.Binary (Trace)

abbrev Cfg := TM2.Cfg (fun _ : Fin 4 => Bool) (Fin 7) (Option Bool)

def outputBits : Option (List Bool) → List Bool
  | none => [false]
  | some bits => true :: bits

def program : Fin 7 → TM2.Stmt (fun _ : Fin 4 => Bool) (Fin 7) (Option Bool)
  | 0 => .pop 0 (fun _ b => b)
      (.branch Option.isSome
        (.branch (fun b => b.getD false)
          (.push 3 (fun _ => true) (.load (fun _ => none) (.goto fun _ => 0)))
          (.load (fun _ => none) (.goto fun _ => 1)))
        (.load (fun _ => none) (.goto fun _ => 4)))
  | 1 => .pop 3 (fun _ b => b)
      (.branch Option.isSome
        (.pop 0 (fun _ b => b)
          (.branch Option.isSome
            (.push 1 (fun b => b.getD false) (.load (fun _ => none) (.goto fun _ => 1)))
            (.load (fun _ => none) (.goto fun _ => 4))))
        (.load (fun _ => none) (.goto fun _ => 2)))
  | 2 => .pop 0 (fun _ b => b)
      (.branch Option.isSome
        (.load (fun _ => none) (.goto fun _ => 2))
        (.load (fun _ => none) (.goto fun _ => 3)))
  | 3 => .pop 1 (fun _ b => b)
      (.branch Option.isSome
        (.push 2 (fun b => b.getD false) (.load (fun _ => none) (.goto fun _ => 3)))
        (.push 2 (fun _ => true) (.load (fun _ => none) .halt)))
  | 4 => .pop 0 (fun _ b => b)
      (.branch Option.isSome
        (.load (fun _ => none) (.goto fun _ => 4))
        (.load (fun _ => none) (.goto fun _ => 5)))
  | 5 => .pop 3 (fun _ b => b)
      (.branch Option.isSome
        (.load (fun _ => none) (.goto fun _ => 5))
        (.load (fun _ => none) (.goto fun _ => 6)))
  | _ => .pop 1 (fun _ b => b)
      (.branch Option.isSome
        (.load (fun _ => none) (.goto fun _ => 6))
        (.push 2 (fun _ => false) (.load (fun _ => none) .halt)))

def machine : FinTM2 where
  K := Fin 4
  k₀ := 0
  k₁ := 2
  Γ _ := Bool
  Λ := Fin 7
  main := 0
  σ := Option Bool
  initialState := none
  m := program

-- Expose bundled configuration types to Lean 4.36 tactic matching.
attribute [local implicit_reducible] machine FinTM2.Cfg FinTM2.step

def cfg (label : Fin 7) (input scratch output counter : List Bool) : Cfg :=
  ⟨some label, none, fun k => if k = 0 then input else if k = 1 then scratch
    else if k = 2 then output else counter⟩

theorem initCfg (bits : List Bool) : initList machine bits = cfg 0 bits [] [] [] := by
  change TM2.Cfg.mk _ _ _ = TM2.Cfg.mk _ _ _
  congr 1
  funext k
  change Fin 4 at k
  fin_cases k <;> rfl

theorem headerTrue (bits scratch output counter : List Bool) :
    TM2.step program (cfg 0 (true :: bits) scratch output counter) =
      some (cfg 0 bits scratch output (true :: counter)) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem headerFalse (bits scratch output counter : List Bool) :
    TM2.step program (cfg 0 (false :: bits) scratch output counter) =
      some (cfg 1 bits scratch output counter) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem headerEmpty (scratch counter : List Bool) :
    TM2.step program (cfg 0 [] scratch [] counter) =
      some (cfg 4 [] scratch [] counter) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem takeCons (b c : Bool) (bits scratch output counter : List Bool) :
    TM2.step program (cfg 1 (b :: bits) scratch output (c :: counter)) =
      some (cfg 1 bits (b :: scratch) output counter) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem takeDone (bits scratch output : List Bool) :
    TM2.step program (cfg 1 bits scratch output []) =
      some (cfg 2 bits scratch output []) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem takeMissing (b : Bool) (scratch counter : List Bool) :
    TM2.step program (cfg 1 [] scratch [] (b :: counter)) =
      some (cfg 4 [] scratch [] counter) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem discardCons (b : Bool) (bits scratch output : List Bool) :
    TM2.step program (cfg 2 (b :: bits) scratch output []) =
      some (cfg 2 bits scratch output []) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem discardEnd (scratch output : List Bool) :
    TM2.step program (cfg 2 [] scratch output []) =
      some (cfg 3 [] scratch output []) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem restoreCons (b : Bool) (scratch output : List Bool) :
    TM2.step program (cfg 3 [] (b :: scratch) output []) =
      some (cfg 3 [] scratch (b :: output) []) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem restoreEnd (output : List Bool) :
    TM2.step program (cfg 3 [] [] output []) = some (haltList machine (true :: output)) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem rejectInputCons (b : Bool) (bits scratch counter : List Bool) :
    TM2.step program (cfg 4 (b :: bits) scratch [] counter) =
      some (cfg 4 bits scratch [] counter) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem rejectInputEnd (scratch counter : List Bool) :
    TM2.step program (cfg 4 [] scratch [] counter) =
      some (cfg 5 [] scratch [] counter) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem rejectCounterCons (b : Bool) (scratch counter : List Bool) :
    TM2.step program (cfg 5 [] scratch [] (b :: counter)) =
      some (cfg 5 [] scratch [] counter) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem rejectCounterEnd (scratch : List Bool) :
    TM2.step program (cfg 5 [] scratch [] []) =
      some (cfg 6 [] scratch [] []) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem rejectScratchCons (b : Bool) (scratch : List Bool) :
    TM2.step program (cfg 6 [] (b :: scratch) [] []) =
      some (cfg 6 [] scratch [] []) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem rejectScratchEnd :
    TM2.step program (cfg 6 [] [] [] []) = some (haltList machine [false]) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem restoreTrace (scratch output : List Bool) :
    Trace (TM2.step program) (scratch.length + 1) (cfg 3 [] scratch output [])
      (haltList machine (true :: (scratch.reverse ++ output))) := by
  induction scratch generalizing output with
  | nil => exact .cons (restoreEnd output) (.refl _)
  | cons b scratch ih =>
    simpa [List.reverse_cons, List.append_assoc] using
      Trace.cons (restoreCons b scratch output) (ih (b :: output))

theorem discardTrace (bits scratch output : List Bool) :
    Trace (TM2.step program) (bits.length + scratch.length + 2)
      (cfg 2 bits scratch output []) (haltList machine (true :: (scratch.reverse ++ output))) := by
  induction bits with
  | nil =>
    convert Trace.cons (discardEnd scratch output) (restoreTrace scratch output) using 1
    simp only [List.length_nil]
    omega
  | cons b bits ih =>
    simpa [Nat.add_assoc, Nat.add_comm, Nat.add_left_comm] using
      Trace.cons (discardCons b bits scratch output) ih

theorem rejectScratchTrace (scratch : List Bool) :
    Trace (TM2.step program) (scratch.length + 1) (cfg 6 [] scratch [] [])
      (haltList machine [false]) := by
  induction scratch with
  | nil => exact .cons rejectScratchEnd (.refl _)
  | cons b scratch ih => exact .cons (rejectScratchCons b scratch) ih

theorem rejectCounterTrace (scratch counter : List Bool) :
    Trace (TM2.step program) (counter.length + scratch.length + 2)
      (cfg 5 [] scratch [] counter) (haltList machine [false]) := by
  induction counter with
  | nil =>
    convert Trace.cons (rejectCounterEnd scratch) (rejectScratchTrace scratch) using 1
    simp only [List.length_nil]
    omega
  | cons b counter ih =>
    simpa [Nat.add_assoc, Nat.add_comm, Nat.add_left_comm] using
      Trace.cons (rejectCounterCons b scratch counter) ih

theorem rejectTrace (bits scratch counter : List Bool) :
    Trace (TM2.step program) (bits.length + counter.length + scratch.length + 3)
      (cfg 4 bits scratch [] counter) (haltList machine [false]) := by
  induction bits with
  | nil =>
    convert Trace.cons (rejectInputEnd scratch counter) (rejectCounterTrace scratch counter) using 1
    simp only [List.length_nil]
    omega
  | cons b bits ih =>
    simpa [Nat.add_assoc, Nat.add_comm, Nat.add_left_comm] using
      Trace.cons (rejectInputCons b bits scratch counter) ih

theorem headerTrace (n : ℕ) (bits scratch output counter : List Bool) :
    Trace (TM2.step program) (n + 1) (cfg 0 (natBits n ++ bits) scratch output counter)
      (cfg 1 bits scratch output (List.replicate n true ++ counter)) := by
  induction n generalizing counter with
  | zero => exact .cons (headerFalse bits scratch output counter) (.refl _)
  | succ n ih =>
    have h := Trace.cons (headerTrue (natBits n ++ bits) scratch output counter)
      (ih (true :: counter))
    have hr : List.replicate n true ++ true :: counter =
        true :: (List.replicate n true ++ counter) := by
      calc
        _ = (List.replicate n true ++ [true]) ++ counter := (List.append_assoc ..).symm
        _ = List.replicate (n + 1) true ++ counter := by rw [← List.replicate_succ']
        _ = _ := by rw [List.replicate_succ, List.cons_append]
    rw [hr] at h
    simpa [natBits, List.replicate_succ] using h

theorem takeTrace (word rest scratch output : List Bool) :
    Trace (TM2.step program) (word.length + 1)
      (cfg 1 (word ++ rest) scratch output (List.replicate word.length true))
      (cfg 2 rest (word.reverse ++ scratch) output []) := by
  induction word generalizing scratch with
  | nil => exact .cons (takeDone rest scratch output) (.refl _)
  | cons b word ih =>
    simpa [List.reverse_cons, List.append_assoc, List.replicate_succ] using
      Trace.cons (takeCons b true (word ++ rest) scratch output _) (ih (b :: scratch))

theorem validTrace (word rest : List Bool) :
    Trace machine.step (3 * word.length + rest.length + 4)
      (initList machine (pairBits (word, rest))) (haltList machine (outputBits (some word))) := by
  rw [initCfg]
  have header := headerTrace word.length (word ++ rest) [] [] []
  simp only [List.append_nil] at header
  have take := takeTrace word rest [] []
  simp only [List.append_nil] at take
  have h := header.trans (take.trans (discardTrace rest word.reverse []))
  simp only [List.length_reverse, List.reverse_reverse, List.append_nil] at h
  convert h using 1 <;> first | rfl | omega | simp only [pairBits, List.append_assoc]

theorem noHeaderTrace (n : ℕ) (counter : List Bool) :
    Trace (TM2.step program) (2 * n + counter.length + 4)
      (cfg 0 (List.replicate n true) [] [] counter) (haltList machine [false]) := by
  induction n generalizing counter with
  | zero =>
    exact Trace.cons (headerEmpty [] counter) (rejectTrace [] [] counter)
  | succ n ih =>
    rw [List.replicate_succ]
    convert Trace.cons (headerTrue (List.replicate n true) [] [] counter)
      (ih (true :: counter)) using 1
    simp only [List.length_cons]
    omega

theorem shortTakeTrace (bits scratch : List Bool) (extra : ℕ) :
    Trace (TM2.step program) (2 * bits.length + extra + scratch.length + 4)
      (cfg 1 bits scratch [] (List.replicate (bits.length + extra + 1) true))
      (haltList machine [false]) := by
  induction bits generalizing scratch with
  | nil =>
    simpa [List.replicate_succ, Nat.add_assoc, Nat.add_comm, Nat.add_left_comm] using
      Trace.cons (takeMissing true scratch (List.replicate extra true))
        (rejectTrace [] scratch (List.replicate extra true))
  | cons b bits ih =>
    have hk : List.replicate ((b :: bits).length + extra + 1) true =
        true :: List.replicate (bits.length + extra + 1) true := by
      rw [show (b :: bits).length + extra + 1 = (bits.length + extra + 1) + 1 by
        simp only [List.length_cons]; omega, List.replicate_succ]
    rw [hk]
    convert Trace.cons (takeCons b true bits scratch []
      (List.replicate (bits.length + extra + 1) true)) (ih (b :: scratch)) using 1
    simp only [List.length_cons]
    omega

theorem shortTrace (n : ℕ) (bits : List Bool) (h : bits.length < n) :
    Trace machine.step (2 * n + bits.length + 4) (initList machine (natBits n ++ bits))
      (haltList machine [false]) := by
  rw [initCfg]
  have hn : n = bits.length + (n - bits.length - 1) + 1 := by omega
  have header := headerTrace n bits [] [] []
  simp only [List.append_nil] at header
  have take := shortTakeTrace bits [] (n - bits.length - 1)
  rw [← hn] at take
  have run := header.trans take
  convert run using 1 <;> try rfl
  simp only [List.length_nil]
  omega

/-- The decoder implements its total Option-valued specification on every input. -/
theorem allTrace (bits : List Bool) :
    ∃ steps, steps ≤ 2 * bits.length + 4 ∧
      Trace machine.step steps (initList machine bits)
        (haltList machine (outputBits (CertificatePadding.decode bits))) := by
  cases he : readHeader bits with
  | none =>
    refine ⟨2 * bits.length + 4, le_rfl, ?_⟩
    change Trace (TM2.step program) _ _ _
    have run := noHeaderTrace bits.length []
    simpa only [List.length_nil, Nat.add_zero, ← FrameValidityMachine.noHeader_eq bits he,
      ← initCfg, CertificatePadding.decode, unpairBits, he, Option.bind_none,
      Option.map_none, outputBits, bind] using run
  | some p =>
    rcases p with ⟨n, rest⟩
    have hs := CertificatePadding.readHeader_sound bits n rest he
    by_cases hn : n ≤ rest.length
    · have hv : bits = pairBits (rest.take n, rest.drop n) := by
        rw [hs]
        simp [pairBits, List.length_take, Nat.min_eq_left hn, List.append_assoc]
      refine ⟨3 * (rest.take n).length + (rest.drop n).length + 4, ?_, ?_⟩
      · rw [hv]
        simp only [pairBits, natBits, List.length_append, List.length_replicate,
          List.length_singleton]
        omega
      · have hd : CertificatePadding.decode bits = some (rest.take n) := by
          simp [CertificatePadding.decode, unpairBits, he, hn]
        rw [hd]
        simpa only [← hv] using validTrace (rest.take n) (rest.drop n)
    · refine ⟨2 * n + rest.length + 4, ?_, ?_⟩
      · rw [hs]
        simp only [natBits, List.length_append, List.length_replicate,
          List.length_singleton]
        omega
      · have hd : CertificatePadding.decode bits = none := by
          simp [CertificatePadding.decode, unpairBits, he, hn]
        rw [hd]
        simpa only [← hs, outputBits] using shortTrace n rest (by omega)

noncomputable def computableInPolyTime :
    TM2ComputableInPolyTime id outputBits CertificatePadding.decode where
  tm := machine
  inputAlphabet := Equiv.refl Bool
  outputAlphabet := Equiv.refl Bool
  time := 2 * Polynomial.X + 4
  outputsFun bits := by
    let steps := Classical.choose (allTrace bits)
    have bound := (Classical.choose_spec (allTrace bits)).1
    have trace := (Classical.choose_spec (allTrace bits)).2
    refine { steps := steps, evals_in_steps := ?_, steps_le_m := ?_ }
    · change (flip bind machine.step)^[steps]
        (some (initList machine (bits.map id))) =
          some (haltList machine ((outputBits (CertificatePadding.decode bits)).map id))
      simpa only [List.map_id] using trace.iterate_eq
    · simpa [steps] using bound

theorem finiteAlphabet : FiniteAlphabet machine := by
  intro k
  change Finite Bool
  infer_instance

theorem outputBits_injective : Function.Injective outputBits := by
  intro x y h
  cases x <;> cases y <;> simp_all [outputBits]

/-- The data-level certificate envelope has an actual clean decoding trace. -/
theorem paddedTrace (bound : ℕ) (certificate : List Bool) :
    Trace machine.step (3 * certificate.length + 2 * (bound - certificate.length) + 4)
      (initList machine (CertificatePadding.pad bound certificate))
      (haltList machine (outputBits (some certificate))) := by
  simpa only [CertificatePadding.pad, List.length_replicate] using
    validTrace certificate (List.replicate (2 * (bound - certificate.length)) false)

theorem boundedPaddedTrace (bound : ℕ) (certificate : List Bool)
    (h : certificate.length ≤ bound) :
    Trace machine.step (2 * bound + certificate.length + 4)
      (initList machine (CertificatePadding.pad bound certificate))
      (haltList machine (outputBits (some certificate))) := by
  convert paddedTrace bound certificate using 1
  omega

example : Trace machine.step 12
    (initList machine (CertificatePadding.pad 3 [false, true]))
    (haltList machine [true, false, true]) := boundedPaddedTrace 3 [false, true] (by decide)

example : Trace machine.step 9 (initList machine [true, true, false, true])
    (haltList machine [false]) := shortTrace 2 [true] (by decide)
example : Trace machine.step 8 (initList machine [true, true])
    (haltList machine [false]) := by
  rw [initCfg]
  exact noHeaderTrace 2 []
example : Trace machine.step 4 (initList machine [])
    (haltList machine [false]) := by
  rw [initCfg]
  exact noHeaderTrace 0 []
example : Trace machine.step 8 (initList machine [true, false, false, true])
    (haltList machine [true, false]) := validTrace [false] [true]
example : Trace machine.step 4 (initList machine [false])
    (haltList machine [true]) := validTrace [] []

#check validTrace
#check allTrace
#check computableInPolyTime
assert_pure_kernel validTrace
assert_pure_kernel noHeaderTrace
assert_pure_kernel shortTrace
assert_pure_kernel computableInPolyTime
assert_pure_kernel outputBits_injective
assert_pure_kernel boundedPaddedTrace
end PhysProof.CookLevin.Machines.FrameDecoderMachine
