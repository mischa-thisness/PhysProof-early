import PhysProof.Foundations.Complexity.CookLevin.BitTransfer
import PhysProof.Foundations.Complexity.FiniteComposition

/-! A clean finite machine interchanges two unary-framed words. The new header
is computed by scanning the second word, including its false data bits. -/
namespace PhysProof.CookLevin.Machines.SwapMachine
open Turing
open Complexity.Binary (Trace)
open Complexity.FiniteComposition

abbrev Cfg := TM2.Cfg (fun _ : Fin 5 => Bool) (Fin 8) (Unit × Option Bool)
def cfg (l : Option (Fin 8)) (input left output right header : List Bool) : Cfg :=
  ⟨l, ((), none), fun k => if k = 0 then input else if k = 1 then left
    else if k = 2 then output else if k = 3 then right else header⟩

def code : Fin 8 → TM2.Stmt (fun _ : Fin 5 => Bool) (Fin 8) (Unit × Option Bool)
  | 0 => .push 3 (fun _ => false) (.push 4 (fun _ => false) (.goto fun _ => 1))
  | 1 => .pop 0 (fun s b => (s.1, b)) (.branch (fun s => s.2.getD false)
      (.push 3 (fun _ => true) (.load (fun _ => ((), none)) (.goto fun _ => 1)))
      (.load (fun _ => ((), none)) (.goto fun _ => 2)))
  | 2 => .pop 3 (fun s b => (s.1, b)) (.branch (fun s => s.2.getD false)
      (.pop 0 (fun s b => (s.1, b)) (.push 1 (fun s => s.2.getD false)
        (.load (fun _ => ((), none)) (.goto fun _ => 2))))
      (.load (fun _ => ((), none)) (.goto fun _ => 3)))
  | 3 => .pop 0 (fun s b => (s.1, b)) (.branch (fun s => s.2.isSome)
      (.push 3 (fun s => s.2.getD false) (.push 4 (fun _ => true)
        (.load (fun _ => ((), none)) (.goto fun _ => 3))))
      (.load (fun _ => ((), none)) (.goto fun _ => 4)))
  | 4 => BitTransfer.loop 1 2 (Equiv.refl Bool) (Equiv.refl Bool) 4 (some 5)
  | 5 => BitTransfer.loop 3 2 (Equiv.refl Bool) (Equiv.refl Bool) 5 (some 6)
  | 6 => BitTransfer.loop 4 1 (Equiv.refl Bool) (Equiv.refl Bool) 6 (some 7)
  | _ => BitTransfer.loop 1 2 (Equiv.refl Bool) (Equiv.refl Bool) 7 none

def machine : Machine where
  K := Fin 5
  Γ _ := Bool
  input := 0
  output := 2
  inputAlphabet := Equiv.refl Bool
  outputAlphabet := Equiv.refl Bool
  Label := Fin 8
  main := 0
  State := Unit × Option Bool
  initial := ((), none)
  code := code

-- Expose bundled configuration types to Lean 4.36 tactic matching.
attribute [local implicit_reducible] machine cfg

theorem startStep (bits : List Bool) :
    TM2.step code (cfg (some 0) bits [] [] [] []) = some (cfg (some 1) bits [] [] [false] [false]) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem headerTrue (bits left output counter header : List Bool) :
    TM2.step code (cfg (some 1) (true :: bits) left output counter header) = some (cfg (some 1) bits left output (true :: counter) header) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem headerFalse (bits left output counter header : List Bool) :
    TM2.step code (cfg (some 1) (false :: bits) left output counter header) = some (cfg (some 2) bits left output counter header) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem takeStep (b : Bool) (bits left output counter header : List Bool) :
    TM2.step code (cfg (some 2) (b :: bits) left output (true :: counter) header) = some (cfg (some 2) bits (b :: left) output counter header) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem takeEnd (bits left output header : List Bool) :
    TM2.step code (cfg (some 2) bits left output [false] header) = some (cfg (some 3) bits left output [] header) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem scanStep (b : Bool) (bits left output right header : List Bool) :
    TM2.step code (cfg (some 3) (b :: bits) left output right header) = some (cfg (some 3) bits left output (b :: right) (true :: header)) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem scanEnd (left output right header : List Bool) :
    TM2.step code (cfg (some 3) [] left output right header) = some (cfg (some 4) [] left output right header) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem headerTrace (n m : ℕ) (bits left output header : List Bool) :
    Trace (TM2.step code) (n + 1)
      (cfg (some 1) (natBits n ++ bits) left output (natBits m) header)
      (cfg (some 2) bits left output (natBits (n + m)) header) := by
  induction n generalizing m with
  | zero => simpa [natBits] using Trace.cons (headerFalse bits left output (natBits m) header) (.refl _)
  | succ n ih =>
    simpa [natBits, List.replicate_succ, Nat.add_assoc, Nat.add_comm, Nat.add_left_comm] using
      Trace.cons (headerTrue (natBits n ++ bits) left output (natBits m) header) (ih (m + 1))

theorem takeTrace (word rest left output header : List Bool) :
    Trace (TM2.step code) (word.length + 1)
      (cfg (some 2) (word ++ rest) left output (natBits word.length) header)
      (cfg (some 3) rest (word.reverse ++ left) output [] header) := by
  induction word generalizing left with
  | nil => exact .cons (takeEnd rest left output header) (.refl _)
  | cons b word ih =>
    simpa [natBits, List.replicate_succ, List.reverse_cons, List.append_assoc] using
      Trace.cons (takeStep b (word ++ rest) left output (natBits word.length) header) (ih (b :: left))

theorem scanTrace (word left output right : List Bool) (n : ℕ) :
    Trace (TM2.step code) (word.length + 1)
      (cfg (some 3) word left output right (natBits n))
      (cfg (some 4) [] left output (word.reverse ++ right) (natBits (word.length + n))) := by
  induction word generalizing right n with
  | nil => simpa using Trace.cons (scanEnd left output right (natBits n)) (.refl _)
  | cons b word ih =>
    simpa [natBits, List.replicate_succ, List.reverse_cons, List.append_assoc,
      Nat.add_assoc, Nat.add_comm, Nat.add_left_comm] using
      Trace.cons (scanStep b word left output right (natBits n)) (ih (b :: right) (n + 1))

theorem restoreLeft (left output right header : List Bool) :
    Trace (TM2.step code) (left.length + 1) (cfg (some 4) [] left output right header) (cfg (some 5) [] [] (left.reverse ++ output) right header) := by
  have h := BitTransfer.fromTapes (1 : Fin 5) 2 (by decide)
    (Equiv.refl Bool) (Equiv.refl Bool) (4 : Fin 8) (some 5) code rfl
    (cfg (some 4) [] left output right header).stk ()
  convert h using 1 <;> try rfl
  apply cfg_ext <;> try rfl
  funext k
  fin_cases k <;> simp [cfg, MachineTransfer.tapesAt]

theorem restoreRight (left output right header : List Bool) :
    Trace (TM2.step code) (right.length + 1) (cfg (some 5) [] left output right header) (cfg (some 6) [] left (right.reverse ++ output) [] header) := by
  have h := BitTransfer.fromTapes (3 : Fin 5) 2 (by decide)
    (Equiv.refl Bool) (Equiv.refl Bool) (5 : Fin 8) (some 6) code rfl
    (cfg (some 5) [] left output right header).stk ()
  convert h using 1 <;> try rfl
  apply cfg_ext <;> try rfl
  funext k
  fin_cases k <;> simp [cfg, MachineTransfer.tapesAt]

theorem reverseHeader (left output header : List Bool) :
    Trace (TM2.step code) (header.length + 1) (cfg (some 6) [] left output [] header) (cfg (some 7) [] (header.reverse ++ left) output [] []) := by
  have h := BitTransfer.fromTapes (4 : Fin 5) 1 (by decide)
    (Equiv.refl Bool) (Equiv.refl Bool) (6 : Fin 8) (some 7) code rfl
    (cfg (some 6) [] left output [] header).stk ()
  convert h using 1 <;> try rfl
  apply cfg_ext <;> try rfl
  funext k
  fin_cases k <;> simp [cfg, MachineTransfer.tapesAt]

theorem restoreHeader (left output : List Bool) :
    Trace (TM2.step code) (left.length + 1) (cfg (some 7) [] left output [] []) (cfg none [] [] (left.reverse ++ output) [] []) := by
  have h := BitTransfer.fromTapes (1 : Fin 5) 2 (by decide)
    (Equiv.refl Bool) (Equiv.refl Bool) (7 : Fin 8) (none) code rfl
    (cfg (some 7) [] left output [] []).stk ()
  convert h using 1 <;> try rfl
  apply cfg_ext <;> try rfl
  funext k
  fin_cases k <;> simp [cfg, MachineTransfer.tapesAt]

theorem initialCfg_eq (bits : List Bool) :
    machine.initialCfg bits = cfg (some 0) bits [] [] [] [] := by
  apply cfg_ext <;> try rfl
  funext k
  fin_cases k <;> simp [Machine.initialCfg, Machine.single, machine, cfg]

theorem finalCfg_eq (bits : List Bool) :
    machine.finalCfg bits = cfg none [] [] bits [] [] := by
  apply cfg_ext <;> try rfl
  funext k
  fin_cases k <;> simp [Machine.finalCfg, Machine.single, machine, cfg]

theorem swapTrace (x y : List Bool) :
    Trace machine.step (3 * x.length + 4 * y.length + 10)
      (machine.initialCfg (pairBits (x,y))) (machine.finalCfg (pairBits (y,x))) := by
  have h1 := headerTrace x.length 0 (x ++ y) [] [] [false]
  have h2 := takeTrace x y [] [] [false]
  have h3 := scanTrace y x.reverse [] [] 0
  have h4 := restoreLeft x.reverse [] y.reverse (natBits y.length)
  have h5 := restoreRight [] x y.reverse (natBits y.length)
  have h6 := reverseHeader [] (y ++ x) (natBits y.length)
  have h7 := restoreHeader (natBits y.length).reverse (y ++ x)
  simp only [Nat.add_zero, List.append_nil, List.reverse_reverse, List.length_reverse] at *
  have h := Trace.cons (startStep (pairBits (x,y)))
    (by simpa only [pairBits, List.append_assoc, show natBits 0 = [false] from rfl] using
      h1.trans (h2.trans (h3.trans (h4.trans (h5.trans (h6.trans h7))))))
  rw [initialCfg_eq, finalCfg_eq]
  convert h using 1 <;> try rfl
  · simp [natBits]; omega
  · simp [pairBits, List.append_assoc]

noncomputable def polyProgram : PolyProgram pairBits pairBits Prod.swap where
  machine := machine
  time := 4 * Polynomial.X + 10
  outputs p := by
    refine ⟨3 * p.1.length + 4 * p.2.length + 10, ?_, swapTrace p.1 p.2⟩
    simp [pairBits, natBits]; omega

noncomputable def computable : TM2ComputableInPolyTime pairBits pairBits Prod.swap :=
  polyProgram.stock

example : Trace machine.step 24
    (machine.initialCfg (pairBits ([false,true],[false,false])))
    (machine.finalCfg (pairBits ([false,false],[false,true]))) := by
  simpa using swapTrace [false,true] [false,false]
example : Trace machine.step 10 (machine.initialCfg [false]) (machine.finalCfg [false]) :=
  swapTrace [] []

#check computable
assert_pure_kernel swapTrace
assert_pure_kernel computable
end PhysProof.CookLevin.Machines.SwapMachine
