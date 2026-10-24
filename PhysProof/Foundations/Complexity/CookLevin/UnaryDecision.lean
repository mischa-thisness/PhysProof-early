import PhysProof.Foundations.Complexity.CookLevin.FramingMachine
import PhysProof.Foundations.Complexity.CookLevin.ContextClosure

/-! A clean serialized unary comparator. It drains both residual operands after
an early mismatch, so composition receives only its Boolean output. -/
namespace PhysProof.CookLevin.Machines.UnaryDecision
open Turing
open Complexity.Binary (Trace)
open Complexity.FiniteComposition

abbrev Cfg := TM2.Cfg (fun _ : Fin 3 => Bool) (Fin 5) (Bool × Bool)
def cfg (l : Option (Fin 5)) (input counter output : List Bool) : Cfg :=
  ⟨l, (false,false), fun k => if k = 0 then input else if k = 1 then counter else output⟩

def code (accept : Bool → Bool → Bool) :
    Fin 5 → TM2.Stmt (fun _ : Fin 3 => Bool) (Fin 5) (Bool × Bool)
  | 0 => .push 1 (fun _ => false) (.goto fun _ => 1)
  | 1 => .pop 0 (fun s b => (b.getD false,s.2)) (.branch Prod.fst
      (.push 1 (fun _ => true) (.load (fun _ => (false,false)) (.goto fun _ => 1)))
      (.load (fun _ => (false,false)) (.goto fun _ => 2)))
  | 2 => .pop 1 (fun s b => (b.getD false,s.2))
      (.pop 0 (fun s b => (s.1,b.getD false)) (.branch (fun s => s.1 && s.2)
        (.load (fun _ => (false,false)) (.goto fun _ => 2))
        (.push 2 (fun s => accept s.1 s.2)
          (.load (fun _ => (false,false)) (.goto fun _ => 3)))))
  | 3 => .pop 0 (fun _ b => (b.isSome,false)) (.branch Prod.fst
      (.load (fun _ => (false,false)) (.goto fun _ => 3))
      (.load (fun _ => (false,false)) (.goto fun _ => 4)))
  | _ => .pop 1 (fun _ b => (b.isSome,false)) (.branch Prod.fst
      (.load (fun _ => (false,false)) (.goto fun _ => 4))
      (.load (fun _ => (false,false)) .halt))

def machine (accept : Bool → Bool → Bool) : Machine where
  K := Fin 3
  Γ _ := Bool
  input := 0
  output := 2
  inputAlphabet := Equiv.refl Bool
  outputAlphabet := Equiv.refl Bool
  Label := Fin 5
  main := 0
  State := Bool × Bool
  initial := (false,false)
  code := code accept

-- Expose the bundled machine types to Lean 4.36 tactic matching.
attribute [local implicit_reducible] machine cfg

variable (accept : Bool → Bool → Bool)

theorem startStep (bits : List Bool) :
    TM2.step (code accept) (cfg (some 0) bits [] []) = some (cfg (some 1) bits [false] []) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem headerTrue (bits counter output : List Bool) :
    TM2.step (code accept) (cfg (some 1) (true :: bits) counter output) = some (cfg (some 1) bits (true :: counter) output) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem headerFalse (bits counter output : List Bool) :
    TM2.step (code accept) (cfg (some 1) (false :: bits) counter output) = some (cfg (some 2) bits counter output) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem drainInputStep (b : Bool) (bits counter output : List Bool) :
    TM2.step (code accept) (cfg (some 3) (b :: bits) counter output) = some (cfg (some 3) bits counter output) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem drainInputEnd (counter output : List Bool) :
    TM2.step (code accept) (cfg (some 3) [] counter output) = some (cfg (some 4) [] counter output) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem drainCounterStep (b : Bool) (counter output : List Bool) :
    TM2.step (code accept) (cfg (some 4) [] (b :: counter) output) = some (cfg (some 4) [] counter output) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem drainCounterEnd (output : List Bool) :
    TM2.step (code accept) (cfg (some 4) [] [] output) = some (cfg none [] [] output) := by
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2
  funext k
  fin_cases k <;> rfl

theorem headerTrace (n m : ℕ) (bits output : List Bool) :
    Trace (TM2.step (code accept)) (n + 1)
      (cfg (some 1) (natBits n ++ bits) (natBits m) output)
      (cfg (some 2) bits (natBits (n + m)) output) := by
  induction n generalizing m with
  | zero => simpa [natBits] using Trace.cons (headerFalse accept bits (natBits m) output) (.refl _)
  | succ n ih =>
    simpa [natBits, List.replicate_succ, Nat.add_assoc, Nat.add_comm, Nat.add_left_comm] using
      Trace.cons (headerTrue accept (natBits n ++ bits) (natBits m) output) (ih (m + 1))

theorem heads (a b : Bool) (left right output : List Bool) :
    TM2.step (code accept) (cfg (some 2) (b :: right) (a :: left) output) =
      some (if a && b then cfg (some 2) right left output
        else cfg (some 3) right left (accept a b :: output)) := by
  cases a <;> cases b <;>
    change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _) <;>
    congr 2 <;> funext k <;> fin_cases k <;> rfl

theorem compareTrace (a b : ℕ) (output : List Bool) :
    Trace (TM2.step (code accept)) (min a b + 1)
      (cfg (some 2) (natBits b) (natBits a) output)
      (cfg (some 3) ((natBits b).drop (min a b + 1))
        ((natBits a).drop (min a b + 1))
        (accept (decide (min a b < a)) (decide (min a b < b)) :: output)) := by
  induction a generalizing b with
  | zero =>
    cases b with
    | zero => simpa [natBits] using Trace.cons (heads accept false false [] [] output) (.refl _)
    | succ b => simpa [natBits, List.replicate_succ] using
        Trace.cons (heads accept false true [] (natBits b) output) (.refl _)
  | succ a ih =>
    cases b with
    | zero => simpa [natBits, List.replicate_succ] using
        Trace.cons (heads accept true false (natBits a) [] output) (.refl _)
    | succ b => simpa [natBits, List.replicate_succ, Nat.succ_eq_add_one] using
        Trace.cons (heads accept true true (natBits a) (natBits b) output) (ih b)

theorem drainInputTrace (input counter output : List Bool) :
    Trace (TM2.step (code accept)) (input.length + 1)
      (cfg (some 3) input counter output) (cfg (some 4) [] counter output) := by
  induction input with
  | nil => exact .cons (drainInputEnd accept counter output) (.refl _)
  | cons b bs ih => exact .cons (drainInputStep accept b bs counter output) ih

theorem drainCounterTrace (counter output : List Bool) :
    Trace (TM2.step (code accept)) (counter.length + 1)
      (cfg (some 4) [] counter output) (cfg none [] [] output) := by
  induction counter with
  | nil => exact .cons (drainCounterEnd accept output) (.refl _)
  | cons b bs ih => exact .cons (drainCounterStep accept b bs output) ih

def inputBits (p : ℕ × ℕ) := natBits p.1 ++ natBits p.2

def result (p : ℕ × ℕ) : Bool :=
  accept (decide (min p.1 p.2 < p.1)) (decide (min p.1 p.2 < p.2))

def steps (a b : ℕ) :=
  a + min a b + ((natBits a).drop (min a b + 1)).length +
    ((natBits b).drop (min a b + 1)).length + 5

theorem initialCfg_eq (bits : List Bool) :
    (machine accept).initialCfg bits = cfg (some 0) bits [] [] := by
  apply cfg_ext <;> try rfl
  funext k
  fin_cases k <;> simp [Machine.initialCfg, Machine.single, machine, cfg]

theorem finalCfg_eq (bits : List Bool) :
    (machine accept).finalCfg bits = cfg none [] [] bits := by
  apply cfg_ext <;> try rfl
  funext k
  fin_cases k <;> simp [Machine.finalCfg, Machine.single, machine, cfg]

theorem run (a b : ℕ) :
    Trace (machine accept).step (steps a b)
      ((machine accept).initialCfg (inputBits (a,b)))
      ((machine accept).finalCfg [result accept (a,b)]) := by
  have h1 := headerTrace accept a 0 (natBits b) []
  simp only [Nat.add_zero] at h1
  have h2 := compareTrace accept a b []
  have h3 := drainInputTrace accept ((natBits b).drop (min a b + 1))
    ((natBits a).drop (min a b + 1)) [result accept (a,b)]
  have h4 := drainCounterTrace accept ((natBits a).drop (min a b + 1)) [result accept (a,b)]
  have h := Trace.cons (startStep accept (inputBits (a,b)))
    (h1.trans (h2.trans (h3.trans h4)))
  rw [initialCfg_eq, finalCfg_eq]
  convert h using 1 <;> try rfl
  simp only [steps]; omega

noncomputable def rawProgram : PolyProgram inputBits (fun b : Bool => [b]) (result accept) where
  machine := machine accept
  time := 2 * Polynomial.X + 1
  outputs p := by
    refine ⟨steps p.1 p.2, ?_, run accept p.1 p.2⟩
    have ha := Nat.min_le_left p.1 p.2
    have hb := Nat.min_le_right p.1 p.2
    simp [steps, inputBits, natBits]
    omega

noncomputable def framedProgram :
    PolyProgram (ContextClosure.pairEncoding natBits natBits)
      (fun b : Bool => [b]) (result accept) := by
  let strip : PolyProgram (ContextClosure.pairEncoding natBits natBits) inputBits id :=
    ContextClosure.reindex (PolyProgram.ofStock stripHeaderComputable)
      (fun p : ℕ × ℕ => pairBits (natBits p.1,natBits p.2)) id (fun _ => rfl)
      (fun p => stripHeader_pairBits (natBits p.1,natBits p.2))
  exact (strip.comp (rawProgram accept)).congr (result accept) (fun _ => rfl)

noncomputable def equality : PolyProgram (ContextClosure.pairEncoding natBits natBits)
    (fun b : Bool => [b]) (fun p : ℕ × ℕ => decide (p.1 = p.2)) :=
  (framedProgram (fun a b => a == b)).congr _ (by
    rintro ⟨a,b⟩
    by_cases h : a ≤ b
    · by_cases he : a = b
      · subst b; simp [result]
      · have hl : a < b := by omega
        simp [result, Nat.min_eq_left h, hl, he]
    · have hl : b < a := by omega
      have he : a ≠ b := by omega
      simp [result, Nat.min_eq_right hl.le, hl, he])

example : result (fun a b => a == b) (2,2) = true := rfl
example : result (fun a b => a == b) (1,3) = false := rfl
example : result (fun a b => a == b) (3,1) = false := rfl

#check equality
assert_pure_kernel rawProgram
assert_pure_kernel equality
end PhysProof.CookLevin.Machines.UnaryDecision
