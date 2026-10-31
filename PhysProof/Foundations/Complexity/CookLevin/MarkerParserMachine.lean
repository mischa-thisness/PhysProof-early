import PhysProof.Foundations.Complexity.CookLevin.MarkerEnvelope
import PhysProof.Foundations.Complexity.CookLevin.BitTransfer
import PhysProof.Foundations.Complexity.FiniteComposition

/-! A total right-reading marker parser. It reverses the raw word, decodes b0
pairs until 11, and frames the remaining question with the decoded envelope.
Malformed inputs return false; successful outputs are true followed by pairBits.
All non-output tapes and registers are cleared, including on rejection. -/
namespace PhysProof.CookLevin.Machines.MarkerParserMachine
open Turing
open Complexity.Binary (Trace)
open Complexity.FiniteComposition
open MarkerEnvelope

abbrev Cfg := TM2.Cfg (fun _ : Fin 4 => Bool) (Fin 8) (Option Bool × Option Bool)
def cfg (label : Option (Fin 8)) (input rest output header : List Bool) : Cfg :=
  ⟨label, (none, none), fun k => if k = 0 then input else if k = 1 then rest
    else if k = 2 then output else header⟩

def outputBits : Option (List Bool × List Bool) → List Bool
  | none => [false]
  | some p => true :: pairBits p

def code : Fin 8 → TM2.Stmt (fun _ : Fin 4 => Bool) (Fin 8) (Option Bool × Option Bool)
  | 0 => BitTransfer.loop 0 1 (Equiv.refl Bool) (Equiv.refl Bool) 0 (some 1)
  | 1 => .pop 1 (fun s b => (b, s.2))
      (.branch (fun s => s.1.isSome)
        (.pop 1 (fun s b => (s.1, b))
          (.branch (fun s => s.2.isSome)
            (.branch (fun s => s.2.getD false)
              (.branch (fun s => s.1.getD false)
                (.push 3 (fun _ => false) (.load (fun _ => (none, none)) (.goto fun _ => 2)))
                (.load (fun _ => (none, none)) (.goto fun _ => 6)))
              (.push 2 (fun s => s.1.getD false)
                (.load (fun _ => (none, none)) (.goto fun _ => 1))))
            (.load (fun _ => (none, none)) (.goto fun _ => 6))))
        (.load (fun _ => (none, none)) (.goto fun _ => 6)))
  | 2 => .pop 1 (fun s b => (s.1, b)) (.branch (fun s => s.2.isSome)
      (.push 2 (fun s => s.2.getD false) (.push 3 (fun _ => true)
        (.load (fun _ => (none, none)) (.goto fun _ => 2))))
      (.load (fun _ => (none, none)) (.goto fun _ => 3)))
  | 3 => BitTransfer.loop 3 0 (Equiv.refl Bool) (Equiv.refl Bool) 3 (some 4)
  | 4 => BitTransfer.loop 0 2 (Equiv.refl Bool) (Equiv.refl Bool) 4 (some 5)
  | 5 => .push 2 (fun _ => true) .halt
  | 6 => .pop 1 (fun s b => (s.1, b)) (.branch (fun s => s.2.isSome)
      (.load (fun _ => (none, none)) (.goto fun _ => 6))
      (.load (fun _ => (none, none)) (.goto fun _ => 7)))
  | _ => .pop 2 (fun s b => (s.1, b)) (.branch (fun s => s.2.isSome)
      (.load (fun _ => (none, none)) (.goto fun _ => 7))
      (.push 2 (fun _ => false) (.load (fun _ => (none, none)) .halt)))

def machine : Machine where
  K := Fin 4
  Γ _ := Bool
  input := 0
  output := 2
  inputAlphabet := Equiv.refl Bool
  outputAlphabet := Equiv.refl Bool
  Label := Fin 8
  main := 0
  State := Option Bool × Option Bool
  initial := (none, none)
  code := code

-- Expose bundled configuration types to Lean 4.36 tactic matching.
attribute [local implicit_reducible] machine cfg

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

theorem reverseTrace (bits : List Bool) :
    Trace (TM2.step code) (bits.length + 1)
      (cfg (some 0) bits [] [] []) (cfg (some 1) [] bits.reverse [] []) := by
  have h := BitTransfer.fromTapes (0 : Fin 4) 1 (by decide)
    (Equiv.refl Bool) (Equiv.refl Bool) (0 : Fin 8) (some 1) code rfl
    (cfg (some 0) bits [] [] []).stk (none : Option Bool)
  convert h using 1 <;> try rfl
  apply cfg_ext <;> try rfl
  funext k
  fin_cases k <;> simp [cfg, MachineTransfer.tapesAt]

theorem headerReverse (output header : List Bool) :
    Trace (TM2.step code) (header.length + 1)
      (cfg (some 3) [] [] output header) (cfg (some 4) header.reverse [] output []) := by
  have h := BitTransfer.fromTapes (3 : Fin 4) 0 (by decide)
    (Equiv.refl Bool) (Equiv.refl Bool) (3 : Fin 8) (some 4) code rfl
    (cfg (some 3) [] [] output header).stk (none : Option Bool)
  convert h using 1 <;> try rfl
  apply cfg_ext <;> try rfl
  funext k
  fin_cases k <;> simp [cfg, MachineTransfer.tapesAt]

theorem headerPrepend (input output : List Bool) :
    Trace (TM2.step code) (input.length + 1)
      (cfg (some 4) input [] output []) (cfg (some 5) [] [] (input.reverse ++ output) []) := by
  have h := BitTransfer.fromTapes (0 : Fin 4) 2 (by decide)
    (Equiv.refl Bool) (Equiv.refl Bool) (4 : Fin 8) (some 5) code rfl
    (cfg (some 4) input [] output []).stk (none : Option Bool)
  convert h using 1 <;> try rfl
  apply cfg_ext <;> try rfl
  funext k
  fin_cases k <;> simp [cfg, MachineTransfer.tapesAt]

theorem parsePayload (b : Bool) (bits acc : List Bool) :
    TM2.step code (cfg (some 1) [] (b :: false :: bits) acc []) =
      some (cfg (some 1) [] bits (b :: acc) []) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem parseMarker (bits acc : List Bool) :
    TM2.step code (cfg (some 1) [] (true :: true :: bits) acc []) =
      some (cfg (some 2) [] bits acc [false]) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem parseBadPair (bits acc : List Bool) :
    TM2.step code (cfg (some 1) [] (false :: true :: bits) acc []) =
      some (cfg (some 6) [] bits acc []) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem parseNil (acc : List Bool) :
    TM2.step code (cfg (some 1) [] [] acc []) = some (cfg (some 6) [] [] acc []) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem parseSingle (b : Bool) (acc : List Bool) :
    TM2.step code (cfg (some 1) [] [b] acc []) = some (cfg (some 6) [] [] acc []) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem questionStep (b : Bool) (bits output header : List Bool) :
    TM2.step code (cfg (some 2) [] (b :: bits) output header) =
      some (cfg (some 2) [] bits (b :: output) (true :: header)) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem questionEnd (output header : List Bool) :
    TM2.step code (cfg (some 2) [] [] output header) =
      some (cfg (some 3) [] [] output header) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem tagStep (output : List Bool) :
    TM2.step code (cfg (some 5) [] [] output []) =
      some (cfg none [] [] (true :: output) []) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem rejectRestStep (b : Bool) (bits acc : List Bool) :
    TM2.step code (cfg (some 6) [] (b :: bits) acc []) =
      some (cfg (some 6) [] bits acc []) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem rejectRestEnd (acc : List Bool) :
    TM2.step code (cfg (some 6) [] [] acc []) = some (cfg (some 7) [] [] acc []) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem rejectAccStep (b : Bool) (acc : List Bool) :
    TM2.step code (cfg (some 7) [] [] (b :: acc) []) =
      some (cfg (some 7) [] [] acc []) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem rejectAccEnd :
    TM2.step code (cfg (some 7) [] [] [] []) = some (cfg none [] [] [false] []) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem questionTrace (bits output : List Bool) (n : ℕ) :
    Trace (TM2.step code) (bits.length + 1)
      (cfg (some 2) [] bits output (natBits n))
      (cfg (some 3) [] [] (bits.reverse ++ output) (natBits (bits.length + n))) := by
  induction bits generalizing output n with
  | nil => simpa using Trace.cons (questionEnd output (natBits n)) (.refl _)
  | cons b bits ih =>
    simpa [natBits, List.replicate_succ, List.reverse_cons, List.append_assoc,
      Nat.add_assoc, Nat.add_comm, Nat.add_left_comm] using
      Trace.cons (questionStep b bits output (natBits n)) (ih (b :: output) (n + 1))

theorem finishTrace (bits acc : List Bool) :
    Trace (TM2.step code) (3 * bits.length + 6)
      (cfg (some 2) [] bits acc [false])
      (cfg none [] [] (outputBits (some (bits.reverse, acc))) []) := by
  have h1 := questionTrace bits acc 0
  have h2 := headerReverse (bits.reverse ++ acc) (natBits bits.length)
  have h3 := headerPrepend (natBits bits.length).reverse (bits.reverse ++ acc)
  simp only [Nat.add_zero, List.reverse_reverse, List.length_reverse] at *
  have h := h1.trans (h2.trans (h3.trans (Trace.cons
    (tagStep (natBits bits.length ++ (bits.reverse ++ acc))) (.refl _))))
  convert h using 1 <;> try rfl
  · simp [natBits]; omega
  · simp [outputBits, pairBits, List.append_assoc]

theorem rejectAccTrace (acc : List Bool) :
    Trace (TM2.step code) (acc.length + 1) (cfg (some 7) [] [] acc [])
      (cfg none [] [] [false] []) := by
  induction acc with
  | nil => exact .cons rejectAccEnd (.refl _)
  | cons b acc ih => exact .cons (rejectAccStep b acc) ih

theorem rejectTrace (bits acc : List Bool) :
    Trace (TM2.step code) (bits.length + acc.length + 2)
      (cfg (some 6) [] bits acc []) (cfg none [] [] [false] []) := by
  induction bits with
  | nil => simpa [Nat.add_assoc] using Trace.cons (rejectRestEnd acc) (rejectAccTrace acc)
  | cons b bits ih =>
    simpa [Nat.add_assoc, Nat.add_comm, Nat.add_left_comm] using
      Trace.cons (rejectRestStep b bits acc) ih

theorem parseTrace (bits acc : List Bool) :
    ∃ steps, steps ≤ 3 * bits.length + acc.length + 7 ∧
      Trace (TM2.step code) steps (cfg (some 1) [] bits acc [])
        (cfg none [] [] (outputBits ((readReverse bits).map (fun p => (p.1, p.2 ++ acc)))) []) := by
  induction bits using List.twoStepInduction generalizing acc with
  | nil =>
    refine ⟨acc.length + 3, by simp, ?_⟩
    simpa [readReverse, outputBits, Nat.add_assoc] using
      Trace.cons (parseNil acc) (rejectTrace [] acc)
  | singleton b =>
    refine ⟨acc.length + 3, by simp; omega, ?_⟩
    cases b <;> simpa [readReverse, outputBits, Nat.add_assoc] using
      Trace.cons (parseSingle _ acc) (rejectTrace [] acc)
  | cons_cons a b bits ih _ =>
    cases b with
    | true =>
      cases a with
      | false =>
        refine ⟨bits.length + acc.length + 3, by simp; omega, ?_⟩
        simpa [readReverse, outputBits, Nat.add_assoc] using
          Trace.cons (parseBadPair bits acc) (rejectTrace bits acc)
      | true =>
        refine ⟨3 * bits.length + 7, by simp; omega, ?_⟩
        simpa [readReverse, outputBits, Nat.add_assoc] using
          Trace.cons (parseMarker bits acc) (finishTrace bits acc)
    | false =>
      obtain ⟨steps, hb, ht⟩ := ih (a :: acc)
      refine ⟨steps + 1, by simp only [List.length_cons] at *; omega, ?_⟩
      have h := Trace.cons (parsePayload a bits acc) ht
      cases a <;> simpa [readReverse, Option.map_map, Function.comp_def, List.append_assoc] using h

theorem allTrace (bits : List Bool) :
    ∃ steps, steps ≤ 4 * bits.length + 8 ∧
      Trace machine.step steps (machine.initialCfg bits)
        (machine.finalCfg (outputBits (unpack bits))) := by
  obtain ⟨steps, hb, ht⟩ := parseTrace bits.reverse []
  refine ⟨bits.length + 1 + steps, ?_, ?_⟩
  · simp only [List.length_reverse, List.length_nil] at hb; omega
  · rw [initialCfg_eq, finalCfg_eq]
    change Trace (TM2.step code) _ _ _
    simpa [unpack] using (reverseTrace bits).trans ht

noncomputable def polyProgram : PolyProgram id outputBits unpack where
  machine := machine
  time := 4 * Polynomial.X + 8
  outputs bits := by simpa using allTrace bits

noncomputable def computable : TM2ComputableInPolyTime id outputBits unpack := polyProgram.stock

example : ∃ steps, steps ≤ 40 ∧ Trace machine.step steps
    (machine.initialCfg (pack [true, true] [false, true]))
    (machine.finalCfg (outputBits (some ([true, true], [false, true])))) := by
  have h := allTrace (pack [true, true] [false, true])
  rw [unpack_pack] at h
  simpa [pack, escape] using h

example : ∃ steps, steps ≤ 12 ∧ Trace machine.step steps
    (machine.initialCfg [true]) (machine.finalCfg [false]) := by
  simpa [unpack, readReverse, outputBits] using allTrace [true]
example : ∃ steps, steps ≤ 20 ∧ Trace machine.step steps
    (machine.initialCfg [true, true, false]) (machine.finalCfg [false]) := by
  simpa [unpack, readReverse, outputBits] using allTrace [true, true, false]

#check computable
assert_pure_kernel allTrace
assert_pure_kernel computable
end PhysProof.CookLevin.Machines.MarkerParserMachine
