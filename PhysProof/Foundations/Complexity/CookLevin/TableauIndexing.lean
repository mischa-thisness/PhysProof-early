/-
SPDX-License-Identifier: Apache-2.0
Adapted from OpenAI math adc7f1241b42e322a6451854ab7e4b4c146bf78a.
Source: Main.lean 64–76 and 98–192; numeric CSP indexing, with our NumberedCSP interface.
See tableau-runtime-source-manifest.json and NOTICE.md.
-/
import PhysProof.Foundations.Complexity.CookLevin.CSPWriter

noncomputable section
open scoped Classical
namespace PhysProof.CookLevin
namespace NPTableau
open Turing
attribute [local instance] FinTM2.ΛFin
def alphabetCodec (V : NPVerifier) : FiniteCodec (Atom V.computation.tm.Γ
    V.computation.tm.Λ V.computation.tm.σ) := by
  have := atom_finite V
  have := atom_nonempty V
  letI := Fintype.ofFinite (Atom V.computation.tm.Γ V.computation.tm.Λ V.computation.tm.σ)
  exact oneHotCodec _

instance codec_width_nonempty (V : NPVerifier) : Nonempty (Fin (alphabetCodec V).width) := by
  have := atom_finite V
  have := atom_nonempty V
  let := Fintype.ofFinite (Atom V.computation.tm.Γ V.computation.tm.Λ V.computation.tm.σ)
  change Nonempty (Fin (Fintype.card (Atom V.computation.tm.Γ V.computation.tm.Λ V.computation.tm.σ)))
  infer_instance
end NPTableau
def LocalCSP.padAt {A I E J : Type} (C : LocalCSP A I E J) (P : Type) (default : I) :
    LocalCSP A I E (J ⊕ P) :=
  ⟨fun e => Sum.elim (C.query e) (fun _ => default),
    fun e pattern => C.accepts e (pattern ∘ Sum.inl)⟩

theorem LocalCSP.padAt_satisfiable_iff {A I E J : Type} (C : LocalCSP A I E J) (P : Type) (d : I) :
    (C.padAt P d).Satisfiable ↔ C.Satisfiable := Iff.rfl

namespace NPTableau
open Turing
attribute [local instance] FinTM2.ΛFin

def eventCount (H S : Nat) := (S+1)+H*(S+1)+1

def decodeEvent (H S : Nat) (e : Fin (eventCount H S)) : TableauEvent H S :=
  if h : e.val < S+1 then .inl ⟨e.val,h⟩
  else if h' : e.val-(S+1) < H*(S+1) then
    .inr (.inl (finProdFinEquiv.symm ⟨e.val-(S+1),h'⟩))
  else .inr (.inr ())

theorem decodeEvent_surjective (H S : Nat) : Function.Surjective (decodeEvent H S) := by
  intro e
  rcases e with j | (tj | u)
  · refine ⟨⟨j.val,by dsimp [eventCount]; omega⟩,?_⟩
    simp [decodeEvent,j.isLt]
  · let i := finProdFinEquiv tj
    refine ⟨⟨S+1+i.val,by have := i.isLt; dsimp [eventCount]; omega⟩,?_⟩
    simp only [decodeEvent,show ¬ S+1+i.val<S+1 by omega,Nat.add_sub_cancel_left,
      dif_pos i.isLt]
    exact congrArg (fun t => Sum.inr (Sum.inl t)) (finProdFinEquiv.symm_apply_apply tj)
  · cases u
    refine ⟨⟨S+1+H*(S+1),by dsimp [eventCount]; omega⟩,?_⟩
    simp [decodeEvent,show ¬ S+1+H*(S+1)<S+1 by omega]

abbrev FixedSlot (V : NPVerifier) :=
  (TableauSlot V.computation.tm × Fin (alphabetCodec V).width) ⊕ Fin 3

def queryNumber (V : NPVerifier) : Nat := Fintype.card (FixedSlot V)

def slotIndex (V : NPVerifier) : FixedSlot V ≃ Fin (queryNumber V) := Fintype.equivFin _

def variableIndex (H S w : Nat) : ((TracePosition H S) × Fin w) ≃ Fin ((H+1)*(S+1)*w) :=
  (Equiv.prodCongr finProdFinEquiv (Equiv.refl _)).trans finProdFinEquiv

theorem variableIndex_val (H S w : Nat) (p : TracePosition H S) (b : Fin w) :
    (variableIndex H S w (p,b)).val = (p.1.val*(S+1)+p.2.val)*w+b.val := by
  simp [variableIndex,finProdFinEquiv,Nat.mul_comm,Nat.add_comm]

attribute [local implicit_reducible] queryNumber eventCount

def canonicalVerifier (V : NPVerifier) (input : List Bool) :
    NumberedCSP (queryNumber V) :=
  let H := horizon V input.length
  let S := capacity V input.length
  let C := ((tests V input).booleanize (alphabetCodec V)).padAt (Fin 3) ((0,0),Classical.choice (codec_width_nonempty V))
  { «variables» := (H+1)*(S+1)*(alphabetCodec V).width
    events := eventCount H S
    query := fun e i => variableIndex H S _ (C.query (decodeEvent H S e) ((slotIndex V).symm i))
    accepts := fun e p => C.accepts (decodeEvent H S e) (p ∘ slotIndex V) }

attribute [local implicit_reducible] canonicalVerifier

theorem canonicalVerifier_satisfiable_iff (V : NPVerifier) (input : List Bool) :
    (∃ A, ∀ e, NumberedCSP.eventValue (canonicalVerifier V input) A e = true) ↔ V.Accepts input := by
  let H := horizon V input.length
  let S := capacity V input.length
  let C := ((tests V input).booleanize (alphabetCodec V)).padAt (Fin 3) ((0,0),Classical.choice (codec_width_nonempty V))
  have he : (∃ A, ∀ e, NumberedCSP.eventValue (canonicalVerifier V input) A e = true) ↔
      C.Satisfiable := by
    constructor
    · rintro ⟨A,hA⟩
      refine ⟨A ∘ variableIndex H S _,?_⟩
      intro e
      obtain ⟨i,hi⟩ := decodeEvent_surjective H S e
      have hh := hA i
      change C.accepts (decodeEvent H S i)
        ((A ∘ fun j => variableIndex H S _
          (C.query (decodeEvent H S i) ((slotIndex V).symm j))) ∘ slotIndex V) = true at hh
      simp only [Function.comp_def, Equiv.symm_apply_apply] at hh
      rw [hi] at hh
      exact hh
    · rintro ⟨A,hA⟩
      refine ⟨A ∘ (variableIndex H S _).symm,?_⟩
      intro e
      simp only [canonicalVerifier,NumberedCSP.eventValue,Function.comp_def,
        Equiv.symm_apply_apply]
      change C.accepts (decodeEvent H S e) (fun s => A ((variableIndex H S _).symm
        (variableIndex H S _ (C.query (decodeEvent H S e) s)))) = true
      have hp : (fun s => A ((variableIndex H S _).symm
          (variableIndex H S _ (C.query (decodeEvent H S e) s)))) =
          A ∘ C.query (decodeEvent H S e) := by
        funext s
        exact congrArg A ((variableIndex H S _).symm_apply_apply _)
      rw [hp]
      exact hA (decodeEvent H S e)
  rw [he]
  change (((tests V input).booleanize (alphabetCodec V)).padAt (Fin 3) ((0,0),Classical.choice (codec_width_nonempty V))).Satisfiable ↔ _
  rw [LocalCSP.padAt_satisfiable_iff,LocalCSP.booleanize_satisfiable_iff,tests_satisfiable_iff]

end NPTableau
end PhysProof.CookLevin
end
