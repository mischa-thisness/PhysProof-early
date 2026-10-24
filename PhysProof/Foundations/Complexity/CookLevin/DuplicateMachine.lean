import PhysProof.Foundations.Complexity.CookLevin.BitTransfer
import PhysProof.Foundations.Complexity.FiniteComposition

/-! A clean, linear-time framed duplicate of an arbitrary Boolean word.
False bits are copied as data, and the header is formed by the actual scan. -/
namespace PhysProof.CookLevin.Machines.DuplicateMachine
open Turing
open Complexity.Binary (Trace)
open Complexity.FiniteComposition

abbrev Cfg := TM2.Cfg (fun _ : Fin 4 => Bool) (Fin 7) (Unit × Option Bool)
def cfg (l : Option (Fin 7)) (input scratch output header : List Bool) : Cfg :=
  ⟨l, ((), none), fun k => if k = 0 then input else if k = 1 then scratch
    else if k = 2 then output else header⟩

def code : Fin 7 → TM2.Stmt (fun _ : Fin 4 => Bool) (Fin 7) (Unit × Option Bool)
  | 0 => .push 3 (fun _ => false) (.goto fun _ => 1)
  | 1 => .pop 0 (fun s b => (s.1, b)) (.branch (fun s => s.2.isSome)
      (.push 1 (fun s => s.2.getD false) (.push 3 (fun _ => true)
        (.load (fun _ => ((), none)) (.goto fun _ => 1))))
      (.load (fun _ => ((), none)) (.goto fun _ => 2)))
  | 2 => .pop 1 (fun s b => (s.1, b)) (.branch (fun s => s.2.isSome)
      (.push 0 (fun s => s.2.getD false) (.push 2 (fun s => s.2.getD false)
        (.load (fun _ => ((), none)) (.goto fun _ => 2))))
      (.load (fun _ => ((), none)) (.goto fun _ => 3)))
  | 3 => BitTransfer.loop 0 1 (Equiv.refl Bool) (Equiv.refl Bool) 3 (some 4)
  | 4 => BitTransfer.loop 1 2 (Equiv.refl Bool) (Equiv.refl Bool) 4 (some 5)
  | 5 => BitTransfer.loop 3 1 (Equiv.refl Bool) (Equiv.refl Bool) 5 (some 6)
  | _ => BitTransfer.loop 1 2 (Equiv.refl Bool) (Equiv.refl Bool) 6 none

def machine : Machine where
  K := Fin 4
  Γ _ := Bool
  input := 0
  output := 2
  inputAlphabet := Equiv.refl Bool
  outputAlphabet := Equiv.refl Bool
  Label := Fin 7
  main := 0
  State := Unit × Option Bool
  initial := ((), none)
  code := code

-- Expose bundled configuration types to Lean 4.36 tactic matching.
attribute [local implicit_reducible] machine cfg

theorem startStep (word : List Bool) :
    TM2.step code (cfg (some 0) word [] [] []) = some (cfg (some 1) word [] [] [false]) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem scanStep (b : Bool) (word scratch output header : List Bool) :
    TM2.step code (cfg (some 1) (b :: word) scratch output header) = some (cfg (some 1) word (b :: scratch) output (true :: header)) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem scanEnd (scratch output header : List Bool) :
    TM2.step code (cfg (some 1) [] scratch output header) = some (cfg (some 2) [] scratch output header) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem forkStep (b : Bool) (word scratch output header : List Bool) :
    TM2.step code (cfg (some 2) word (b :: scratch) output header) = some (cfg (some 2) (b :: word) scratch (b :: output) header) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem forkEnd (word output header : List Bool) :
    TM2.step code (cfg (some 2) word [] output header) = some (cfg (some 3) word [] output header) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem scanTrace (word scratch output : List Bool) (n : ℕ) :
    Trace (TM2.step code) (word.length + 1)
      (cfg (some 1) word scratch output (natBits n))
      (cfg (some 2) [] (word.reverse ++ scratch) output (natBits (word.length + n))) := by
  induction word generalizing scratch n with
  | nil => simpa using Trace.cons (scanEnd scratch output (natBits n)) (.refl _)
  | cons b word ih =>
    simpa [natBits, List.replicate_succ, List.reverse_cons, List.append_assoc,
      Nat.add_assoc, Nat.add_comm, Nat.add_left_comm] using
      Trace.cons (scanStep b word scratch output (natBits n)) (ih (b :: scratch) (n + 1))

theorem forkTrace (word scratch output header : List Bool) :
    Trace (TM2.step code) (scratch.length + 1)
      (cfg (some 2) word scratch output header)
      (cfg (some 3) (scratch.reverse ++ word) [] (scratch.reverse ++ output) header) := by
  induction scratch generalizing word output with
  | nil => exact .cons (forkEnd word output header) (.refl _)
  | cons b scratch ih =>
    simpa [List.reverse_cons, List.append_assoc] using
      Trace.cons (forkStep b word scratch output header) (ih (b :: word) (b :: output))

theorem reverseWord (word output header : List Bool) :
    Trace (TM2.step code) (word.length + 1) (cfg (some 3) word [] output header) (cfg (some 4) [] word.reverse output header) := by
  have h := BitTransfer.fromTapes (0 : Fin 4) 1 (by decide)
    (Equiv.refl Bool) (Equiv.refl Bool) (3 : Fin 7) (some 4) code rfl
    (cfg (some 3) word [] output header).stk ()
  convert h using 1 <;> try rfl
  apply cfg_ext <;> try rfl
  funext k
  fin_cases k <;> simp [cfg, MachineTransfer.tapesAt]

theorem appendWord (scratch output header : List Bool) :
    Trace (TM2.step code) (scratch.length + 1) (cfg (some 4) [] scratch output header) (cfg (some 5) [] [] (scratch.reverse ++ output) header) := by
  have h := BitTransfer.fromTapes (1 : Fin 4) 2 (by decide)
    (Equiv.refl Bool) (Equiv.refl Bool) (4 : Fin 7) (some 5) code rfl
    (cfg (some 4) [] scratch output header).stk ()
  convert h using 1 <;> try rfl
  apply cfg_ext <;> try rfl
  funext k
  fin_cases k <;> simp [cfg, MachineTransfer.tapesAt]

theorem reverseHeader (output header : List Bool) :
    Trace (TM2.step code) (header.length + 1) (cfg (some 5) [] [] output header) (cfg (some 6) [] header.reverse output []) := by
  have h := BitTransfer.fromTapes (3 : Fin 4) 1 (by decide)
    (Equiv.refl Bool) (Equiv.refl Bool) (5 : Fin 7) (some 6) code rfl
    (cfg (some 5) [] [] output header).stk ()
  convert h using 1 <;> try rfl
  apply cfg_ext <;> try rfl
  funext k
  fin_cases k <;> simp [cfg, MachineTransfer.tapesAt]

theorem restoreHeader (scratch output : List Bool) :
    Trace (TM2.step code) (scratch.length + 1) (cfg (some 6) [] scratch output []) (cfg none [] [] (scratch.reverse ++ output) []) := by
  have h := BitTransfer.fromTapes (1 : Fin 4) 2 (by decide)
    (Equiv.refl Bool) (Equiv.refl Bool) (6 : Fin 7) (none) code rfl
    (cfg (some 6) [] scratch output []).stk ()
  convert h using 1 <;> try rfl
  apply cfg_ext <;> try rfl
  funext k
  fin_cases k <;> simp [cfg, MachineTransfer.tapesAt]

theorem initialCfg_eq (bits : List Bool) :
    machine.initialCfg bits = cfg (some 0) bits [] [] [] := by
  apply cfg_ext <;> try rfl
  funext k
  fin_cases k <;> simp [Machine.initialCfg, Machine.single, machine, cfg]

theorem finalCfg_eq (bits : List Bool) :
    machine.finalCfg bits = cfg none [] [] bits [] := by
  apply cfg_ext <;> try rfl
  funext k
  fin_cases k <;> simp [Machine.finalCfg, Machine.single, machine, cfg]

theorem duplicateTrace (word : List Bool) :
    Trace machine.step (6 * word.length + 9)
      (machine.initialCfg word) (machine.finalCfg (pairBits (word,word))) := by
  have h1 := scanTrace word [] [] 0
  have h2 := forkTrace [] word.reverse [] (natBits word.length)
  have h3 := reverseWord word word (natBits word.length)
  have h4 := appendWord word.reverse word (natBits word.length)
  have h5 := reverseHeader (word ++ word) (natBits word.length)
  have h6 := restoreHeader (natBits word.length).reverse (word ++ word)
  simp only [Nat.add_zero, List.append_nil, List.reverse_reverse, List.length_reverse] at *
  have h := Trace.cons (startStep word)
    (h1.trans (h2.trans (h3.trans (h4.trans (h5.trans h6)))))
  rw [initialCfg_eq, finalCfg_eq]
  convert h using 1 <;> try rfl
  · simp [natBits]; omega
  · simp [pairBits, List.append_assoc]

noncomputable def polyProgram : PolyProgram id pairBits (fun word => (word,word)) where
  machine := machine
  time := 6 * Polynomial.X + 9
  outputs word := ⟨6 * word.length + 9, by simp, duplicateTrace word⟩

noncomputable def computable :
    TM2ComputableInPolyTime id pairBits (fun word => (word,word)) := polyProgram.stock

example : Trace machine.step 27 (machine.initialCfg [false,true,false])
    (machine.finalCfg (pairBits ([false,true,false],[false,true,false]))) := duplicateTrace [false,true,false]
example : Trace machine.step 9 (machine.initialCfg []) (machine.finalCfg [false]) := duplicateTrace []

#check computable
assert_pure_kernel duplicateTrace
assert_pure_kernel computable
end PhysProof.CookLevin.Machines.DuplicateMachine
