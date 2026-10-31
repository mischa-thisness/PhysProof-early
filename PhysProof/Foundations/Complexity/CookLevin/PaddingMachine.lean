import PhysProof.Foundations.Complexity.CookLevin.CertificatePadding

/-! Construct certificate envelopes from an explicit unary bound and bit string.
The machine implements the existing saturating padding function for every bound,
including certificates longer than that bound. Fixed envelope length is asserted
only under the original certificate-length premise. -/
namespace PhysProof.CookLevin.Machines.PaddingMachine
open Turing
open Complexity.Binary (Trace)

abbrev Cfg := TM2.Cfg (fun _ : Fin 5 => Bool) (Fin 5) (Option Bool)

def inputBits (p : ℕ × List Bool) : List Bool := natBits p.1 ++ p.2

theorem inputBits_injective : Function.Injective inputBits := by
  intro p q h
  exact Option.some.inj (by
    simpa only [inputBits, readHeader_natBits] using congrArg readHeader h)

def program : Fin 5 → TM2.Stmt (fun _ : Fin 5 => Bool) (Fin 5) (Option Bool)
  | 0 => .pop 0 (fun _ b => b)
      (.branch (fun b => b.getD false)
        (.push 3 (fun _ => true) (.load (fun _ => none) (.goto fun _ => 0)))
        (.load (fun _ => none) (.goto fun _ => 1)))
  | 1 => .pop 0 (fun _ b => b)
      (.branch Option.isSome
        (.push 1 (fun b => b.getD false) (.push 4 (fun _ => true)
          (.pop 3 (fun _ _ => none) (.goto fun _ => 1))))
        (.load (fun _ => none) (.goto fun _ => 2)))
  | 2 => .pop 3 (fun _ b => b)
      (.branch Option.isSome
        (.push 2 (fun _ => false) (.push 2 (fun _ => false)
          (.load (fun _ => none) (.goto fun _ => 2))))
        (.load (fun _ => none) (.goto fun _ => 3)))
  | 3 => .pop 1 (fun _ b => b)
      (.branch Option.isSome
        (.push 2 (fun b => b.getD false) (.load (fun _ => none) (.goto fun _ => 3)))
        (.push 2 (fun _ => false) (.load (fun _ => none) (.goto fun _ => 4))))
  | _ => .pop 4 (fun _ b => b)
      (.branch Option.isSome
        (.push 2 (fun _ => true) (.load (fun _ => none) (.goto fun _ => 4)))
        (.load (fun _ => none) .halt))

def machine : FinTM2 where
  K := Fin 5
  k₀ := 0
  k₁ := 2
  Γ _ := Bool
  Λ := Fin 5
  main := 0
  σ := Option Bool
  initialState := none
  m := program

-- Expose the bundled machine's component types to Lean 4.36 tactic matching.
attribute [local implicit_reducible] machine

def cfg (label : Fin 5) (input scratch output remaining header : List Bool) : Cfg :=
  ⟨some label, none, fun k => if k = 0 then input else if k = 1 then scratch
    else if k = 2 then output else if k = 3 then remaining else header⟩

theorem initCfg (bits : List Bool) : initList machine bits = cfg 0 bits [] [] [] [] := by
  change TM2.Cfg.mk _ _ _ = TM2.Cfg.mk _ _ _
  congr 1
  funext k
  change Fin 5 at k
  fin_cases k <;> rfl

theorem headerTrue (bits scratch output remaining header : List Bool) :
    TM2.step program (cfg 0 (true :: bits) scratch output remaining header) =
      some (cfg 0 bits scratch output (true :: remaining) header) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem headerFalse (bits scratch output remaining header : List Bool) :
    TM2.step program (cfg 0 (false :: bits) scratch output remaining header) =
      some (cfg 1 bits scratch output remaining header) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem scanCons (b : Bool) (bits scratch output remaining header : List Bool) :
    TM2.step program (cfg 1 (b :: bits) scratch output remaining header) =
      some (cfg 1 bits (b :: scratch) output remaining.tail (true :: header)) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem scanEnd (scratch output remaining header : List Bool) :
    TM2.step program (cfg 1 [] scratch output remaining header) =
      some (cfg 2 [] scratch output remaining header) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem zeroCons (b : Bool) (scratch output remaining header : List Bool) :
    TM2.step program (cfg 2 [] scratch output (b :: remaining) header) =
      some (cfg 2 [] scratch (false :: false :: output) remaining header) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem zeroEnd (scratch output header : List Bool) :
    TM2.step program (cfg 2 [] scratch output [] header) =
      some (cfg 3 [] scratch output [] header) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem restoreCons (b : Bool) (scratch output header : List Bool) :
    TM2.step program (cfg 3 [] (b :: scratch) output [] header) =
      some (cfg 3 [] scratch (b :: output) [] header) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem restoreEnd (output header : List Bool) :
    TM2.step program (cfg 3 [] [] output [] header) =
      some (cfg 4 [] [] (false :: output) [] header) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem finishCons (b : Bool) (output header : List Bool) :
    TM2.step program (cfg 4 [] [] output [] (b :: header)) =
      some (cfg 4 [] [] (true :: output) [] header) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem finishEnd (output : List Bool) :
    TM2.step program (cfg 4 [] [] output [] []) =
      some (haltList machine output) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem headerTrace (n m : ℕ) (bits scratch output header : List Bool) :
    Trace (TM2.step program) (n + 1)
      (cfg 0 (natBits n ++ bits) scratch output (List.replicate m true) header)
      (cfg 1 bits scratch output (List.replicate (n + m) true) header) := by
  induction n generalizing m with
  | zero =>
    simpa only [Nat.zero_add, natBits, List.replicate_zero, List.nil_append,
      List.singleton_append] using
      Trace.cons (headerFalse bits scratch output (List.replicate m true) header) (.refl _)
  | succ n ih =>
    simpa [natBits, List.replicate_succ, Nat.add_assoc, Nat.add_comm, Nat.add_left_comm] using
      Trace.cons (headerTrue (natBits n ++ bits) scratch output (List.replicate m true) header)
        (ih (m + 1))

theorem scanTrace (word : List Bool) (bound count : ℕ) (scratch output : List Bool) :
    Trace (TM2.step program) (word.length + 1)
      (cfg 1 word scratch output (List.replicate bound true) (List.replicate count true))
      (cfg 2 [] (word.reverse ++ scratch) output
        (List.replicate (bound - word.length) true)
        (List.replicate (word.length + count) true)) := by
  induction word generalizing bound count scratch with
  | nil =>
    simpa using Trace.cons (scanEnd scratch output (List.replicate bound true)
      (List.replicate count true)) (.refl _)
  | cons b word ih =>
    cases bound with
    | zero =>
      simpa [List.replicate_succ, List.reverse_cons, List.append_assoc,
        Nat.add_assoc, Nat.add_comm, Nat.add_left_comm] using
        Trace.cons (scanCons b word scratch output [] (List.replicate count true))
          (ih 0 (count + 1) (b :: scratch))
    | succ bound =>
      simpa [List.replicate_succ, List.reverse_cons, List.append_assoc,
        Nat.add_assoc, Nat.add_comm, Nat.add_left_comm] using
        Trace.cons (scanCons b word scratch output (List.replicate (bound + 1) true)
          (List.replicate count true)) (ih bound (count + 1) (b :: scratch))

theorem zeroTrace (n : ℕ) (scratch output header : List Bool) :
    Trace (TM2.step program) (n + 1)
      (cfg 2 [] scratch output (List.replicate n true) header)
      (cfg 3 [] scratch (List.replicate (2 * n) false ++ output) [] header) := by
  induction n generalizing output with
  | zero => exact .cons (zeroEnd scratch output header) (.refl _)
  | succ n ih =>
    have h := Trace.cons (zeroCons true scratch output (List.replicate n true) header)
      (ih (false :: false :: output))
    have hout : List.replicate (2 * n) false ++ false :: false :: output =
        List.replicate (2 * (n + 1)) false ++ output := by
      rw [Nat.mul_succ, List.replicate_add, List.append_assoc]
      rfl
    rw [hout] at h
    simpa only [List.replicate_succ] using h

theorem finishTrace (n : ℕ) (output : List Bool) :
    Trace (TM2.step program) (n + 1) (cfg 4 [] [] output [] (List.replicate n true))
      (haltList machine (List.replicate n true ++ output)) := by
  induction n generalizing output with
  | zero => exact .cons (finishEnd output) (.refl _)
  | succ n ih =>
    have h := Trace.cons (finishCons true output (List.replicate n true)) (ih (true :: output))
    have hout : List.replicate n true ++ true :: output =
        List.replicate (n + 1) true ++ output := by
      rw [List.replicate_succ', List.append_assoc]
      rfl
    rw [hout] at h
    simpa only [List.replicate_succ] using h

theorem restoreTrace (scratch output : List Bool) (n : ℕ) :
    Trace (TM2.step program) (scratch.length + n + 2)
      (cfg 3 [] scratch output [] (List.replicate n true))
      (haltList machine (natBits n ++ scratch.reverse ++ output)) := by
  induction scratch generalizing output with
  | nil =>
    have h := Trace.cons (restoreEnd output (List.replicate n true))
      (finishTrace n (false :: output))
    simpa [natBits, List.append_assoc, Nat.add_assoc, Nat.add_comm, Nat.add_left_comm] using h
  | cons b scratch ih =>
    simpa [List.reverse_cons, List.append_assoc, Nat.add_assoc, Nat.add_comm,
      Nat.add_left_comm] using Trace.cons (restoreCons b scratch output _) (ih (b :: output))

/-- The complete constructor, with its exact phase-accounted runtime. -/
theorem paddingTrace (bound : ℕ) (certificate : List Bool) :
    Trace machine.step (bound + 3 * certificate.length + (bound - certificate.length) + 5)
      (initList machine (inputBits (bound, certificate)))
      (haltList machine (CertificatePadding.pad bound certificate)) := by
  rw [initCfg]
  have header := headerTrace bound 0 certificate [] [] []
  simp only [Nat.add_zero, List.replicate_zero] at header
  have scan := scanTrace certificate bound 0 [] []
  simp only [List.append_nil, Nat.add_zero, List.replicate_zero] at scan
  have zeros := zeroTrace (bound - certificate.length) certificate.reverse []
    (List.replicate certificate.length true)
  simp only [List.append_nil] at zeros
  have restore := restoreTrace certificate.reverse
    (List.replicate (2 * (bound - certificate.length)) false) certificate.length
  simp only [List.length_reverse, List.reverse_reverse] at restore
  have h := header.trans (scan.trans (zeros.trans restore))
  have hcount : bound + 1 + (certificate.length + 1 + (bound - certificate.length + 1 +
      (certificate.length + certificate.length + 2))) =
      bound + 3 * certificate.length + (bound - certificate.length) + 5 := by omega
  rw [hcount] at h
  exact h

theorem paddingTimeBound (bound : ℕ) (certificate : List Bool) :
    bound + 3 * certificate.length + (bound - certificate.length) + 5 ≤
      3 * (inputBits (bound, certificate)).length + 2 := by
  simp only [inputBits, natBits, List.length_append, List.length_replicate,
    List.length_singleton]
  omega

noncomputable def computableInPolyTime :
    TM2ComputableInPolyTime inputBits id
      (fun p : ℕ × List Bool => CertificatePadding.pad p.1 p.2) where
  tm := machine
  inputAlphabet := Equiv.refl Bool
  outputAlphabet := Equiv.refl Bool
  time := 3 * Polynomial.X + 2
  outputsFun p := by
    let steps := p.1 + 3 * p.2.length + (p.1 - p.2.length) + 5
    refine { steps := steps, evals_in_steps := ?_, steps_le_m := ?_ }
    · change (flip bind machine.step)^[steps]
        (some (initList machine ((inputBits p).map id))) =
          some (haltList machine ((CertificatePadding.pad p.1 p.2).map id))
      simpa only [List.map_id, steps] using (paddingTrace p.1 p.2).iterate_eq
    · simpa [steps] using paddingTimeBound p.1 p.2

theorem finiteAlphabet : FiniteAlphabet machine := by
  intro k
  change Finite Bool
  infer_instance

/-- On bounded certificates the exact output size and runtime both specialize. -/
theorem boundedPaddingTrace (bound : ℕ) (certificate : List Bool)
    (h : certificate.length ≤ bound) :
    Trace machine.step (2 * bound + 2 * certificate.length + 5)
      (initList machine (inputBits (bound, certificate)))
      (haltList machine (CertificatePadding.pad bound certificate)) := by
  convert paddingTrace bound certificate using 1
  omega

example : Trace machine.step 15 (initList machine (inputBits (3, [false, true])))
    (haltList machine [true, true, false, false, true, false, false]) :=
  boundedPaddingTrace 3 [false, true] (by decide)
example : Trace machine.step 5 (initList machine [false])
    (haltList machine [false]) := paddingTrace 0 []
example : Trace machine.step 15 (initList machine (inputBits (1, [false, true, true])))
    (haltList machine [true, true, true, false, false, true, true]) :=
  paddingTrace 1 [false, true, true]

#check paddingTrace
#check computableInPolyTime
assert_pure_kernel inputBits_injective
assert_pure_kernel paddingTrace
assert_pure_kernel computableInPolyTime
end PhysProof.CookLevin.Machines.PaddingMachine
