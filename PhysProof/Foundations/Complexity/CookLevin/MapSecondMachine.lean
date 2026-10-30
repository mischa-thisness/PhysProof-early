import PhysProof.Foundations.Complexity.CookLevin.BitTransfer
import PhysProof.Foundations.Complexity.CookLevin.MachineEmbedding
import PhysProof.Foundations.Complexity.FiniteComposition

/-!
# Compute on the second framed word while retaining the first

The source machine runs with its original alphabets and internal state. Three
Boolean tapes retain the original frame prefix and transfer its second word.
The result is a clean framed output. Every transfer is counted; the source
computation need only be correct on its declared input encoding.
-/
namespace PhysProof.CookLevin.Machines.MapSecondMachine
open Turing
open Complexity.Binary (Trace)
open Complexity.FiniteComposition

variable (M : Machine)
abbrev Key := M.K ⊕ Fin 3
abbrev Label := M.Label ⊕ Fin 8
abbrev Alphabet := MachineEmbedding.Alphabet M.Γ (fun _ : Fin 3 => Bool)
abbrev State := M.State × Option Bool
abbrev Cfg := TM2.Cfg (Alphabet M) (Label M) (State M)

def extras (input saved scratch : List Bool) : Fin 3 → List Bool :=
  fun k => if k = 0 then input else if k = 1 then saved else scratch

def cfg (l : Option (Label M)) (source : ∀ k, List (M.Γ k))
    (input saved scratch : List Bool) : Cfg M :=
  ⟨l, (M.initial, none), MachineEmbedding.tapes source (extras input saved scratch)⟩

def auxiliary (l : Fin 8) : TM2.Stmt (Alphabet M) (Label M) (State M) :=
  match l with
  | 0 => .push (.inr 2) (fun _ => false) (.goto fun _ => .inr 1)
  | 1 => .pop (.inr 0) (fun s b => (s.1, b))
      (.branch (fun s => s.2.getD false)
        (.push (.inr 2) (fun _ => true) (.push (.inr 1) (fun _ => true)
          (.load (fun s => (s.1, none)) (.goto fun _ => .inr 1))))
        (.push (.inr 1) (fun _ => false)
          (.load (fun s => (s.1, none)) (.goto fun _ => .inr 2))))
  | 2 => .pop (.inr 2) (fun s b => (s.1, b))
      (.branch (fun s => s.2.getD false)
        (.pop (.inr 0) (fun s b => (s.1, b))
          (.push (.inr 1) (fun s => s.2.getD false)
            (.load (fun s => (s.1, none)) (.goto fun _ => .inr 2))))
        (.load (fun s => (s.1, none)) (.goto fun _ => .inr 3)))
  | 3 => BitTransfer.loop (.inr 0) (.inr 2) (Equiv.refl Bool) (Equiv.refl Bool)
      (.inr 3) (some (.inr 4))
  | 4 => BitTransfer.loop (.inr 2) (.inl M.input) (Equiv.refl Bool) M.inputAlphabet
      (.inr 4) (some (.inl M.main))
  | 5 => BitTransfer.loop (.inl M.output) (.inr 2) M.outputAlphabet (Equiv.refl Bool)
      (.inr 5) (some (.inr 6))
  | 6 => BitTransfer.loop (.inr 2) (.inr 0) (Equiv.refl Bool) (Equiv.refl Bool)
      (.inr 6) (some (.inr 7))
  | _ => BitTransfer.loop (.inr 1) (.inr 0) (Equiv.refl Bool) (Equiv.refl Bool)
      (.inr 7) none

def code := MachineEmbedding.program (some (.inr 5)) M.code (auxiliary M)

def machine : Machine where
  K := Key M
  Γ := Alphabet M
  input := .inr 0
  output := .inr 0
  inputAlphabet := Equiv.refl Bool
  outputAlphabet := Equiv.refl Bool
  Label := Label M
  main := .inr 0
  State := State M
  initial := (M.initial, none)
  code := code M

-- Expose bundled configuration types to Lean 4.36 tactic matching.
attribute [local implicit_reducible] machine cfg

theorem startStep (bits : List Bool) :
    TM2.step (code M) (cfg M (some (.inr 0)) (fun _ => []) bits [] []) =
      some (cfg M (some (.inr 1)) (fun _ => []) bits [] [false]) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  cases k with
  | inl k => rfl
  | inr k => fin_cases k <;> rfl

theorem headerTrue (bits saved counter : List Bool) :
    TM2.step (code M) (cfg M (some (.inr 1)) (fun _ => []) (true :: bits) saved counter) =
      some (cfg M (some (.inr 1)) (fun _ => []) bits (true :: saved) (true :: counter)) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  cases k with
  | inl k => rfl
  | inr k => fin_cases k <;> rfl

theorem headerFalse (bits saved counter : List Bool) :
    TM2.step (code M) (cfg M (some (.inr 1)) (fun _ => []) (false :: bits) saved counter) =
      some (cfg M (some (.inr 2)) (fun _ => []) bits (false :: saved) counter) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  cases k with
  | inl k => rfl
  | inr k => fin_cases k <;> rfl

theorem headerTrace (n m : ℕ) (bits saved : List Bool) :
    Trace (TM2.step (code M)) (n + 1)
      (cfg M (some (.inr 1)) (fun _ => []) (natBits n ++ bits) saved (natBits m))
      (cfg M (some (.inr 2)) (fun _ => []) bits
        ((natBits n).reverse ++ saved) (natBits (n + m))) := by
  induction n generalizing m saved with
  | zero => simpa [natBits] using
      Trace.cons (headerFalse M bits saved (natBits m)) (Trace.refl _)
  | succ n ih =>
    simpa [natBits, List.replicate_succ, List.reverse_cons, List.append_assoc,
      Nat.add_assoc, Nat.add_comm, Nat.add_left_comm] using
      Trace.cons (headerTrue M (natBits n ++ bits) saved (natBits m)) (ih (m + 1) (true :: saved))

theorem takeStep (b : Bool) (bits saved counter : List Bool) :
    TM2.step (code M) (cfg M (some (.inr 2)) (fun _ => [])
      (b :: bits) saved (true :: counter)) =
      some (cfg M (some (.inr 2)) (fun _ => []) bits (b :: saved) counter) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  cases k with
  | inl k => rfl
  | inr k => fin_cases k <;> rfl

theorem takeEnd (bits saved : List Bool) :
    TM2.step (code M) (cfg M (some (.inr 2)) (fun _ => []) bits saved [false]) =
      some (cfg M (some (.inr 3)) (fun _ => []) bits saved []) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  cases k with
  | inl k => rfl
  | inr k => fin_cases k <;> rfl

theorem takeTrace (word rest saved : List Bool) :
    Trace (TM2.step (code M)) (word.length + 1)
      (cfg M (some (.inr 2)) (fun _ => []) (word ++ rest) saved (natBits word.length))
      (cfg M (some (.inr 3)) (fun _ => []) rest (word.reverse ++ saved) [] ) := by
  induction word generalizing saved with
  | nil => exact .cons (takeEnd M rest saved) (.refl _)
  | cons b word ih =>
    simpa [natBits, List.replicate_succ, List.reverse_cons, List.append_assoc] using
      Trace.cons (takeStep M b (word ++ rest) saved (natBits word.length)) (ih (b :: saved))

theorem transferInput (word saved : List Bool) :
    Trace (TM2.step (code M)) (2 * word.length + 2)
      (cfg M (some (.inr 3)) (fun _ => []) word saved [])
      (cfg M (some (.inl M.main)) (M.initialCfg word).stk [] saved []) := by
  have first := BitTransfer.fromTapes (.inr 0) (.inr 2) (by simp)
    (Equiv.refl Bool) (Equiv.refl Bool) (.inr 3) (some (.inr 4)) (code M) rfl
    (cfg M (some (.inr 3)) (fun _ => []) word saved []).stk M.initial
  have hfirst : Trace (TM2.step (code M)) (word.length + 1)
      (cfg M (some (.inr 3)) (fun _ => []) word saved [])
      (cfg M (some (.inr 4)) (fun _ => []) [] saved word.reverse) := by
    convert first using 1 <;> try rfl
    apply cfg_ext <;> try rfl
    funext k
    cases k with
    | inl k => rfl
    | inr k => fin_cases k <;> simp [cfg, extras, MachineEmbedding.tapes, MachineTransfer.tapesAt]
  have second := BitTransfer.fromTapes (.inr 2) (.inl M.input) (by simp)
    (Equiv.refl Bool) M.inputAlphabet (.inr 4) (some (.inl M.main)) (code M) rfl
    (cfg M (some (.inr 4)) (fun _ => []) [] saved word.reverse).stk M.initial
  have hsecond : Trace (TM2.step (code M)) (word.length + 1)
      (cfg M (some (.inr 4)) (fun _ => []) [] saved word.reverse)
      (cfg M (some (.inl M.main)) (M.initialCfg word).stk [] saved []) := by
    convert second using 1 <;> try rfl
    · simp [cfg, extras]
    · apply cfg_ext <;> try rfl
      funext k
      cases k with
      | inl k =>
        by_cases hk : k = M.input
        · subst k; simp [cfg, extras, MachineEmbedding.tapes, MachineTransfer.tapesAt,
            Machine.initialCfg, Machine.single]
        · simp [cfg, extras, MachineEmbedding.tapes, MachineTransfer.tapesAt,
            Machine.initialCfg, Machine.single, hk]
      | inr k => fin_cases k <;>
          simp [cfg, extras, MachineEmbedding.tapes, MachineTransfer.tapesAt]
  convert hfirst.trans hsecond using 1 <;> omega

theorem sourceTrace {n : ℕ} {word output : List Bool}
    (h : Trace M.step n (M.initialCfg word) (M.finalCfg output)) (saved : List Bool) :
    Trace (TM2.step (code M)) n
      (cfg M (some (.inl M.main)) (M.initialCfg word).stk [] saved [])
      (cfg M (some (.inr 5)) (M.finalCfg output).stk [] saved []) := by
  exact h.map (MachineEmbedding.configuration (some (.inr 5)) none (extras [] saved []))
    (MachineEmbedding.step_simulation (some (.inr 5)) none (extras [] saved []) M.code (auxiliary M))

theorem transferOutput (output saved : List Bool) :
    Trace (TM2.step (code M)) (2 * output.length + saved.length + 3)
      (cfg M (some (.inr 5)) (M.finalCfg output).stk [] saved [])
      (cfg M none (fun _ => []) (saved.reverse ++ output) [] []) := by
  have first := BitTransfer.fromTapes (.inl M.output) (.inr 2) (by simp)
    M.outputAlphabet (Equiv.refl Bool) (.inr 5) (some (.inr 6)) (code M) rfl
    (cfg M (some (.inr 5)) (M.finalCfg output).stk [] saved []).stk M.initial
  have hfirst : Trace (TM2.step (code M)) (output.length + 1)
      (cfg M (some (.inr 5)) (M.finalCfg output).stk [] saved [])
      (cfg M (some (.inr 6)) (fun _ => []) [] saved output.reverse) := by
    convert first using 1 <;> try rfl
    · simp [cfg, Machine.finalCfg, Machine.single]
    · apply cfg_ext <;> try rfl
      funext k
      cases k with
      | inl k =>
        by_cases hk : k = M.output
        · subst k; simp [cfg, extras, MachineEmbedding.tapes, MachineTransfer.tapesAt,
            Machine.finalCfg, Machine.single]
        · simp [cfg, extras, MachineEmbedding.tapes, MachineTransfer.tapesAt,
            Machine.finalCfg, Machine.single, hk]
      | inr k => fin_cases k <;>
          simp [cfg, extras, MachineEmbedding.tapes, MachineTransfer.tapesAt,
            Machine.finalCfg, Machine.single, List.map_reverse, List.map_map]
  have second := BitTransfer.fromTapes (.inr 2) (.inr 0) (by simp)
    (Equiv.refl Bool) (Equiv.refl Bool) (.inr 6) (some (.inr 7)) (code M) rfl
    (cfg M (some (.inr 6)) (fun _ => []) [] saved output.reverse).stk M.initial
  have hsecond : Trace (TM2.step (code M)) (output.length + 1)
      (cfg M (some (.inr 6)) (fun _ => []) [] saved output.reverse)
      (cfg M (some (.inr 7)) (fun _ => []) output saved []) := by
    convert second using 1 <;> try rfl
    · simp [cfg, extras]
    · apply cfg_ext <;> try rfl
      funext k
      cases k with
      | inl k => rfl
      | inr k => fin_cases k <;>
          simp [cfg, extras, MachineEmbedding.tapes, MachineTransfer.tapesAt]
  have third := BitTransfer.fromTapes (.inr 1) (.inr 0) (by simp)
    (Equiv.refl Bool) (Equiv.refl Bool) (.inr 7) none (code M) rfl
    (cfg M (some (.inr 7)) (fun _ => []) output saved []).stk M.initial
  have hthird : Trace (TM2.step (code M)) (saved.length + 1)
      (cfg M (some (.inr 7)) (fun _ => []) output saved [])
      (cfg M none (fun _ => []) (saved.reverse ++ output) [] []) := by
    convert third using 1 <;> try rfl
    apply cfg_ext <;> try rfl
    funext k
    cases k with
    | inl k => rfl
    | inr k => fin_cases k <;>
        simp [cfg, extras, MachineEmbedding.tapes, MachineTransfer.tapesAt]
  convert (hfirst.trans hsecond).trans hthird using 1 <;> omega

theorem initialCfg_eq (bits : List Bool) :
    (machine M).initialCfg bits = cfg M (some (.inr 0)) (fun _ => []) bits [] [] := by
  apply cfg_ext <;> try rfl
  funext k
  cases k with
  | inl k => simp [Machine.initialCfg, Machine.single, machine, cfg, MachineEmbedding.tapes]
  | inr k => fin_cases k <;>
      simp [Machine.initialCfg, Machine.single, machine, cfg, extras, MachineEmbedding.tapes]

theorem finalCfg_eq (bits : List Bool) :
    (machine M).finalCfg bits = cfg M none (fun _ => []) bits [] [] := by
  apply cfg_ext <;> try rfl
  funext k
  cases k with
  | inl k => simp [Machine.finalCfg, Machine.single, machine, cfg, MachineEmbedding.tapes]
  | inr k => fin_cases k <;>
      simp [Machine.finalCfg, Machine.single, machine, cfg, extras, MachineEmbedding.tapes]

/-- The exact overhead depends on both the source input and its actual output.
The first framed word is retained byte-for-byte, including all false bits. -/
theorem run {n : ℕ} {word output : List Bool}
    (h : Trace M.step n (M.initialCfg word) (M.finalCfg output)) (question : List Bool) :
    Trace (machine M).step (n + 4 * question.length + 2 * word.length + 2 * output.length + 9)
      ((machine M).initialCfg (pairBits (question, word)))
      ((machine M).finalCfg (pairBits (question, output))) := by
  let saved := (natBits question.length ++ question).reverse
  have header := headerTrace M question.length 0 (question ++ word) []
  simp only [Nat.add_zero, List.append_nil] at header
  have take := takeTrace M question word (natBits question.length).reverse
  have input := transferInput M word saved
  have source := sourceTrace M h saved
  have outputTrace := transferOutput M output saved
  have taken : question.reverse ++ (natBits question.length).reverse = saved := by
    simp [saved]
  rw [taken] at take
  have all := Trace.cons (startStep M (pairBits (question, word)))
    (by simpa only [pairBits, List.append_assoc, show natBits 0 = [false] from rfl] using
      header.trans (take.trans (input.trans (source.trans outputTrace))))
  rw [initialCfg_eq, finalCfg_eq]
  convert all using 1 <;> try rfl
  · simp [saved, natBits]; omega
  · simp [saved, pairBits, List.append_assoc]

variable {α β : Type} {ea : α → List Bool} {eb : β → List Bool} {f : α → β}

def pairEncoding (e : α → List Bool) (p : List Bool × α) : List Bool :=
  pairBits (p.1, e p.2)

/-- Actual polynomial-time lifting under a retained framed context. -/
noncomputable def polyProgram (P : PolyProgram ea eb f) :
    PolyProgram (pairEncoding ea) (pairEncoding eb) (fun p => (p.1, f p.2)) where
  machine := machine P.machine
  time := P.time + 4 * Polynomial.X + 2 * P.sizeBound + 9
  outputs p := by
    obtain ⟨n, hn, ht⟩ := P.outputs p.2
    refine ⟨n + 4 * p.1.length + 2 * (ea p.2).length + 2 * (eb (f p.2)).length + 9,
      ?_, run P.machine ht p.1⟩
    have he : (ea p.2).length ≤ (pairEncoding ea p).length := by
      simp [pairEncoding, pairBits, natBits]; omega
    have htime := hn.trans (Complexity.Binary.polynomial_eval_mono P.time he)
    have hsize := (P.length_bound p.2).trans
      (Complexity.Binary.polynomial_eval_mono P.sizeBound he)
    simp only [Polynomial.eval_add, Polynomial.eval_mul, Polynomial.eval_ofNat, Polynomial.eval_X]
    have plen : (pairEncoding ea p).length = 2 * p.1.length + 1 + (ea p.2).length := by
      simp [pairEncoding, pairBits, natBits]; omega
    omega

noncomputable def computable (h : TM2ComputableInPolyTime ea eb f) :
    TM2ComputableInPolyTime (pairEncoding ea) (pairEncoding eb) (fun p => (p.1, f p.2)) :=
  (polyProgram (PolyProgram.ofStock h)).stock

#check run
#check computable
assert_pure_kernel run
assert_pure_kernel computable
end PhysProof.CookLevin.Machines.MapSecondMachine
