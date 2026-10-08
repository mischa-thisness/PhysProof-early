/-
SPDX-License-Identifier: Apache-2.0
Adapted from OpenAI math adc7f1241b42e322a6451854ab7e4b4c146bf78a.
Source: RankGraph/Store.lean, lines 7–247.
PhysProof changes: scoped extraction, namespaces, imports, local Mathlib names.
See compiler-source-manifest.json and NOTICE.md.
-/
import PhysProof.Foundations.Complexity.CookLevin.Model

namespace PhysProof.CookLevin

section

namespace StackDSL
open Turing

variable {K S : Type} [DecidableEq K]

structure Store (K S : Type) where
  state : S
  tape : K → List Bool

inductive Prim (K S : Type)
  | push (k : K) (value : S → Bool)
  | pop (k : K) (update : S → Option Bool → S)
  | peek (k : K) (update : S → Option Bool → S)
  | load (update : S → S)

namespace Prim

def run : Prim K S → Store K S → Store K S
  | .push k f, s => ⟨s.state, Function.update s.tape k (f s.state :: s.tape k)⟩
  | .pop k f, s => ⟨f s.state (s.tape k).head?, Function.update s.tape k (s.tape k).tail⟩
  | .peek k f, s => ⟨f s.state (s.tape k).head?, s.tape⟩
  | .load f, s => ⟨f s.state,s.tape⟩

end Prim

inductive Code (K S : Type)
  | atom (p : Prim K S)
  | seq (first second : Code K S)
  | branch (test : S → Bool) (yes no : Code K S)
  | scan (input : K) (update : S → Bool → S) (body : Code K S)

namespace Code

theorem iterate_sum {A : Type} (f : A → A) (n m : Nat) (a : A) :
    f^[n+m] a = f^[m] (f^[n] a) := by
  rw [Nat.add_comm,Function.iterate_add_apply]

@[reducible] def Label : Code K S → Type
  | .atom _ => Unit
  | .seq c d => Label c ⊕ Label d
  | .branch _ c d => Unit ⊕ (Label c ⊕ Label d)
  | .scan _ _ c => Unit ⊕ Label c

noncomputable instance labelFintype (c : Code K S) : Fintype c.Label := by
  induction c with
  | atom => exact inferInstanceAs (Fintype Unit)
  | seq c d ihc ihd => exact @instFintypeSum c.Label d.Label ihc ihd
  | branch f c d ihc ihd =>
    exact @instFintypeSum Unit (c.Label ⊕ d.Label) inferInstance
      (@instFintypeSum c.Label d.Label ihc ihd)
  | scan k f c ih => exact @instFintypeSum Unit c.Label inferInstance ih

@[reducible] def entry : (c : Code K S) → c.Label
  | .atom _ => ()
  | .seq c _ => .inl c.entry
  | .branch _ _ _ => .inl ()
  | .scan _ _ _ => .inl ()

def ret {L : Type} (exit : Option L) : TM2.Stmt (fun _ : K => Bool) L (S × Option Bool) :=
  match exit with
  | none => .halt
  | some l => .goto (fun _ => l)

@[simp] theorem ret_eval {L : Type} (exit : Option L) (s : S × Option Bool)
    (t : K → List Bool) : TM2.stepAux (ret exit) s t = ⟨exit,s,t⟩ := by
  cases exit <;> rfl

def primitive {L : Type} (p : Prim K S) (exit : Option L) :
    TM2.Stmt (fun _ : K => Bool) L (S × Option Bool) :=
  match p with
  | .push k f => .push k (fun s => f s.1) (ret exit)
  | .pop k f => .pop k (fun s x => (f s.1 x,s.2)) (ret exit)
  | .peek k f => .peek k (fun s x => (f s.1 x,s.2)) (ret exit)
  | .load f => .load (fun s => (f s.1,s.2)) (ret exit)

def compile {L : Type} : (c : Code K S) → (c.Label → L) → Option L →
    c.Label → TM2.Stmt (fun _ : K => Bool) L (S × Option Bool)
  | .atom p, _, exit, _ => primitive p exit
  | .seq c d, label, _, .inl i =>
    c.compile (fun j => label (.inl j)) (some (label (.inr d.entry))) i
  | .seq _ d, label, exit, .inr i =>
    d.compile (fun j => label (.inr j)) exit i
  | .branch f c d, label, _, .inl _ =>
    .branch (fun s => f s.1) (.goto fun _ => label (.inr (.inl c.entry)))
      (.goto fun _ => label (.inr (.inr d.entry)))
  | .branch _ c _, label, exit, .inr (.inl i) =>
    c.compile (fun j => label (.inr (.inl j))) exit i
  | .branch _ _ d, label, exit, .inr (.inr i) =>
    d.compile (fun j => label (.inr (.inr j))) exit i
  | .scan k update c, label, exit, .inl _ =>
    .pop k (fun s x => (s.1,x))
      (.branch (fun s => s.2.isSome)
        (.load (fun s => (s.2.elim s.1 (update s.1),none))
          (.goto fun _ => label (.inr c.entry)))
        (.load (fun s => (s.1,none)) (ret exit)))
  | .scan _ _ c, label, _, .inr i =>
    c.compile (fun j => label (.inr j)) (some (label (.inl ()))) i

inductive Exec : Code K S → Store K S → Nat → Store K S → Prop
  | atom (p : Prim K S) (s : Store K S) : Exec (.atom p) s 1 (p.run s)
  | seq {c d : Code K S} {s t u : Store K S} {n m : Nat} :
    Exec c s n t → Exec d t m u → Exec (.seq c d) s (n+m) u
  | branch_true {f : S → Bool} {c d : Code K S} {s t : Store K S} {n : Nat} :
    f s.state = true → Exec c s n t → Exec (.branch f c d) s (1+n) t
  | branch_false {f : S → Bool} {c d : Code K S} {s t : Store K S} {n : Nat} :
    f s.state = false → Exec d s n t → Exec (.branch f c d) s (1+n) t
  | scan_nil {k : K} {f : S → Bool → S} {c : Code K S} {s : Store K S} :
    s.tape k = [] → Exec (.scan k f c) s 1 s
  | scan_cons {k : K} {f : S → Bool → S} {c : Code K S}
      {s t u : Store K S} {b : Bool} {rest : List Bool} {n m : Nat} :
    s.tape k = b :: rest →
    Exec c ⟨f s.state b,Function.update s.tape k rest⟩ n t →
    Exec (.scan k f c) t m u → Exec (.scan k f c) s (1+n+m) u

def cfg {L : Type} (l : Option L) (s : Store K S) :
    TM2.Cfg (fun _ : K => Bool) L (S × Option Bool) := ⟨l,(s.state,none),s.tape⟩

def advance {L : Type} (program : L → TM2.Stmt (fun _ : K => Bool) L (S × Option Bool))
    (s : Option (TM2.Cfg (fun _ : K => Bool) L (S × Option Bool))) := s.bind (TM2.step program)

@[simp] theorem advance_some {L : Type} (program : L → TM2.Stmt (fun _ : K => Bool) L (S × Option Bool))
    (s : TM2.Cfg (fun _ : K => Bool) L (S × Option Bool)) :
    advance program (some s) = TM2.step program s := rfl

theorem Exec.trace {c : Code K S} {s t : Store K S} {n : Nat} (h : Exec c s n t)
    {L : Type} (label : c.Label → L) (exit : Option L)
    (program : L → TM2.Stmt (fun _ : K => Bool) L (S × Option Bool))
    (atLabel : ∀ i, program (label i) = c.compile label exit i) :
    (advance program)^[n] (some (cfg (some (label c.entry)) s)) = some (cfg exit t) := by
  induction h generalizing L with
  | atom p s =>
    simp only [Function.iterate_one,advance_some,cfg,TM2.step]
    rw [atLabel]
    cases p <;> simp [compile,primitive,Prim.run]
  | @seq c d s t u n m hc hd ihc ihd =>
    rw [iterate_sum]
    dsimp only [entry]
    rw [ihc (fun i => label (.inl i)) (some (label (.inr d.entry))) program
      (fun i => atLabel (.inl i))]
    exact ihd (fun i => label (.inr i)) exit program (fun i => atLabel (.inr i))
  | @branch_true f c d s t n hf hc ih =>
    rw [iterate_sum]
    have first : advance program (some (cfg (some (label (.inl ()))) s)) =
        some (cfg (some (label (.inr (.inl c.entry)))) s) := by
      simp only [advance_some,cfg,TM2.step]
      rw [atLabel (.inl ())]
      simp only [compile,TM2.stepAux,hf,Bool.cond_true]
    simp only [Function.iterate_one,entry]
    change (advance program)^[n] (advance program (some (cfg _ s))) = _
    rw [first]
    exact ih _ exit program (fun i => atLabel (.inr (.inl i)))
  | @branch_false f c d s t n hf hd ih =>
    rw [iterate_sum]
    have first : advance program (some (cfg (some (label (.inl ()))) s)) =
        some (cfg (some (label (.inr (.inr d.entry)))) s) := by
      simp only [advance_some,cfg,TM2.step]
      rw [atLabel (.inl ())]
      simp only [compile,TM2.stepAux,hf,Bool.cond_false]
    simp only [Function.iterate_one,entry]
    change (advance program)^[n] (advance program (some (cfg _ s))) = _
    rw [first]
    exact ih _ exit program (fun i => atLabel (.inr (.inr i)))
  | @scan_nil k f c s hs =>
    simp only [Function.iterate_one,advance_some,cfg,TM2.step,entry]
    rw [atLabel (.inl ())]
    simp only [compile,TM2.stepAux,hs,List.head?_nil,List.tail_nil,
      Option.isSome_none,Bool.cond_false,ret_eval]
    congr 2
    exact Function.update_eq_self_iff.mpr hs.symm
  | @scan_cons k f c s t u b rest n m hs hc hl ihc ihl =>
    have first : advance program (some (cfg (some (label (.inl ()))) s)) =
        some (cfg (some (label (.inr c.entry)))
          ⟨f s.state b,Function.update s.tape k rest⟩) := by
      simp only [advance_some,cfg,TM2.step]
      rw [atLabel (.inl ())]
      simp only [compile,TM2.stepAux,hs,
        List.head?_cons,List.tail_cons,Option.isSome_some,Bool.cond_true,Option.elim_some]
    rw [iterate_sum,iterate_sum]
    change (advance program)^[m] ((advance program)^[n]
      (advance program (some (cfg (some (label (.inl ()))) s)))) = _
    rw [first,ihc (fun i => label (.inr i)) (some (label (.inl ()))) program
      (fun i => atLabel (.inr i))]
    exact ihl label exit program atLabel

end Code
end StackDSL

namespace StackDSL
open Turing
namespace Code
variable {K S : Type} [DecidableEq K] [Fintype K] [Fintype S]

def ioStore (initial : S) (k : K) (input : List Bool) : Store K S :=
  ⟨initial,fun j => if j = k then input else []⟩

@[reducible] noncomputable def machine (c : Code K S) (initial : S) (input output : K) : FinTM2 where
  K := K
  k₀ := input
  k₁ := output
  Γ := fun _ => Bool
  Λ := c.Label
  main := c.entry
  σ := S × Option Bool
  initialState := (initial,none)
  m := c.compile id none

/-- Definitional identity: `machine` and `ioStore` give the same initial configuration.
The execution-correctness content is proved separately by `Exec.trace`. -/
theorem machine_init (c : Code K S) (initial : S) (input output : K) (bits : List Bool) :
    initList (c.machine initial input output) bits = cfg (some c.entry) (ioStore initial input bits) := by
  rfl

/-- Definitional identity: `machine` and `ioStore` give the same halting configuration.
This exposes the output encoding; it does not assert that execution reaches it. -/
theorem machine_halt (c : Code K S) (initial : S) (input output : K) (bits : List Bool) :
    haltList (c.machine initial input output) bits = cfg none (ioStore initial output bits) := by
  rfl

noncomputable def computation {A B : Type} (ea : A → List Bool) (eb : B → List Bool)
    (f : A → B) (c : Code K S) (initial : S) (input output : K)
    (time : Polynomial Nat) (cost : A → Nat)
    (runs : ∀ a, c.Exec (ioStore initial input (ea a)) (cost a) (ioStore initial output (eb (f a))))
    (bound : ∀ a, cost a ≤ time.eval (ea a).length) :
    TM2ComputableInPolyTime ea eb f where
  tm := c.machine initial input output
  inputAlphabet := Equiv.refl Bool
  outputAlphabet := Equiv.refl Bool
  time := time
  outputsFun a := {
    steps := cost a
    evals_in_steps := by
      simp only [Equiv.refl, List.map_id, Option.map_some]
      change (advance (c.compile id none))^[cost a]
        (some (initList (c.machine initial input output) (ea a))) =
          some (haltList (c.machine initial input output) (eb (f a)))
      rw [machine_init,machine_halt]
      exact (runs a).trace id none (c.compile id none) (fun _ => rfl)
    steps_le_m := bound a }

end Code
end StackDSL


end

end PhysProof.CookLevin
