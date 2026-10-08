import PhysProof.Foundations.Complexity.CookLevin.MapSecondMachine
import PhysProof.Foundations.Complexity.CookLevin.SwapMachine
import PhysProof.Foundations.Complexity.CookLevin.DuplicateMachine

/-! Polynomial-time product operations through actual framed-word machines.
Reindexing below changes only the domain description when encoded bytes agree;
all copying, swapping and retained-context execution uses the checked machines. -/
namespace PhysProof.CookLevin.ContextClosure
open Turing
open Complexity.FiniteComposition

def pairEncoding {α β : Type} (ea : α → List Bool) (eb : β → List Bool)
    (p : α × β) : List Bool := pairBits (ea p.1, eb p.2)

def reindex {α β γ δ : Type} {ea : α → List Bool} {eb : β → List Bool}
    {ec : γ → List Bool} {ed : δ → List Bool} {f : α → β}
    (P : PolyProgram ea eb f) (input : γ → α) (output : γ → δ)
    (hi : ∀ c, ea (input c) = ec c) (ho : ∀ c, eb (f (input c)) = ed (output c)) :
    PolyProgram ec ed output where
  machine := P.machine
  time := P.time
  outputs c := by
    obtain ⟨n,hn,ht⟩ := P.outputs (input c)
    rw [hi c] at hn ht
    rw [ho c] at ht
    exact ⟨n,hn,ht⟩

noncomputable def swap {α β : Type} (ea : α → List Bool) (eb : β → List Bool) :
    PolyProgram (pairEncoding ea eb) (pairEncoding eb ea) Prod.swap :=
  reindex Machines.SwapMachine.polyProgram (fun p : α × β => (ea p.1, eb p.2))
    Prod.swap (fun _ => rfl) (fun _ => rfl)

noncomputable def mapSecond {α β γ : Type} (ec : γ → List Bool)
    {ea : α → List Bool} {eb : β → List Bool} {f : α → β}
    (P : PolyProgram ea eb f) :
    PolyProgram (pairEncoding ec ea) (pairEncoding ec eb) (fun p => (p.1, f p.2)) :=
  reindex (Machines.MapSecondMachine.polyProgram P) (fun p : γ × α => (ec p.1,p.2))
    (fun p => (p.1,f p.2)) (fun _ => rfl) (fun _ => rfl)

noncomputable def mapFirst {α β γ : Type} (ec : γ → List Bool)
    {ea : α → List Bool} {eb : β → List Bool} {f : α → β}
    (P : PolyProgram ea eb f) :
    PolyProgram (pairEncoding ea ec) (pairEncoding eb ec) (fun p => (f p.1,p.2)) :=
  (((swap ea ec).comp (mapSecond ec P)).comp (swap ec eb)).congr
    (fun p => (f p.1,p.2)) (fun _ => rfl)

noncomputable def duplicate {α : Type} (ea : α → List Bool) :
    PolyProgram ea (pairEncoding ea ea) (fun a => (a,a)) :=
  reindex Machines.DuplicateMachine.polyProgram ea (fun a => (a,a))
    (fun _ => rfl) (fun _ => rfl)

/-- Both computations run on actual copies of the same encoded input. -/
noncomputable def fanout {α β γ : Type} {ea : α → List Bool}
    {eb : β → List Bool} {ec : γ → List Bool} {f : α → β} {g : α → γ}
    (P : PolyProgram ea eb f) (Q : PolyProgram ea ec g) :
    PolyProgram ea (pairEncoding eb ec) (fun a => (f a,g a)) :=
  (((duplicate ea).comp (mapFirst ea P)).comp (mapSecond eb Q)).congr
    (fun a => (f a,g a)) (fun _ => rfl)

def boolAndMachine : Machine where
  K := Unit
  Γ _ := Bool
  input := ()
  output := ()
  inputAlphabet := Equiv.refl Bool
  outputAlphabet := Equiv.refl Bool
  Label := Unit
  main := ()
  State := Bool × Bool
  initial := (false,false)
  code _ := .pop () (fun s _ => s) (.pop () (fun s _ => s)
    (.pop () (fun s b => (b.getD false,s.2))
      (.pop () (fun s b => (s.1,b.getD false))
        (.push () (fun s => s.1 && s.2) (.load (fun _ => (false,false)) .halt)))))

theorem boolAndTrace (a b : Bool) :
    Complexity.Binary.Trace boolAndMachine.step 1
      (boolAndMachine.initialCfg (pairBits ([a],[b])))
      (boolAndMachine.finalCfg [a && b]) := by
  apply Complexity.Binary.Trace.cons _ (.refl _)
  change some (TM2.Cfg.mk _ _ _) = some (TM2.Cfg.mk _ _ _)
  congr 2

noncomputable def boolAnd :
    PolyProgram (pairEncoding (fun b : Bool => [b]) (fun b : Bool => [b]))
      (fun b : Bool => [b]) (fun p => p.1 && p.2) where
  machine := boolAndMachine
  time := 1
  outputs p := ⟨1, by simp, boolAndTrace p.1 p.2⟩

noncomputable def conjunction {α : Type} {ea : α → List Bool} {f g : α → Bool}
    (P : PolyProgram ea (fun b : Bool => [b]) f)
    (Q : PolyProgram ea (fun b : Bool => [b]) g) :
    PolyProgram ea (fun b : Bool => [b]) (fun a => f a && g a) :=
  ((fanout P Q).comp boolAnd).congr (fun a => f a && g a) (fun _ => rfl)

example : pairEncoding (fun b : Bool => [b]) (fun b : Bool => [b]) (false,true) =
    [true,false,false,true] := rfl
example : Complexity.Binary.Trace boolAndMachine.step 1
    (boolAndMachine.initialCfg [true,false,true,false])
    (boolAndMachine.finalCfg [false]) := boolAndTrace true false

/-- A nonempty question containing a false bit survives a rejecting computation.
The four-bit encoded Boolean pair becomes one output bit in exactly 28 steps. -/
theorem retainedQuestionExample : Complexity.Binary.Trace
    (Machines.MapSecondMachine.machine boolAndMachine).step 28
    ((Machines.MapSecondMachine.machine boolAndMachine).initialCfg
      (pairBits ([false,true],[true,false,true,false])))
    ((Machines.MapSecondMachine.machine boolAndMachine).finalCfg
      (pairBits ([false,true],[false]))) := by
  simpa [pairBits, natBits] using
    Machines.MapSecondMachine.run boolAndMachine (boolAndTrace true false) [false,true]

#check mapFirst
#check fanout
#check conjunction
assert_pure_kernel mapFirst
assert_pure_kernel fanout
assert_pure_kernel conjunction
assert_pure_kernel retainedQuestionExample
end PhysProof.CookLevin.ContextClosure
