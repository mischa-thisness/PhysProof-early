/-
SPDX-License-Identifier: Apache-2.0
Adapted from OpenAI math adc7f1241b42e322a6451854ab7e4b4c146bf78a.
Source: Main.lean 479–649; arithmetic query addresses and correctness.
See tableau-runtime-source-manifest.json and NOTICE.md.
-/
import PhysProof.Foundations.Complexity.CookLevin.StepDefinability

noncomputable section
open scoped Classical
namespace PhysProof.CookLevin
open BoundedExpr Turing
attribute [local instance] FinTM2.ΛFin

def rawCell (S i : Nat) : Nat := if i < S then i+1 else 0

theorem rawCell_eq (S i : Nat) : rawCell S i = (cellAddress S i).val := by
  dsimp [rawCell,cellAddress]
  split_ifs <;> rfl

theorem rawCell_def {r : Nat} {S i : List Bool → (Fin r → Nat) → Nat}
    (hS : Def S) (hi : Def i) : Def (fun x a => rawCell (S x a) (i x a)) := by
  apply ((PDef.lt hi hS).nite (hi.add (Def.lit 1)) (Def.lit 0)).congr
  intro x a
  simp only [rawCell]
  split_ifs <;> rfl

def rawInitialQuery (S j : Nat) (i : Fin 3) : Nat × Nat :=
  if i.val=0 then (0,0) else if i.val=1 then (0,rawCell S j) else (0,rawCell S (j+1))

def rawStepQuery {R : Nat} (S t j : Nat) : StepSlot R → Nat × Nat
  | .inl i => (t,rawCell S i.val)
  | .inr (.inl i) => (t,rawCell S (j-R+i.val))
  | .inr (.inr i) => if i.val=0 then (t,0) else if i.val=1 then (t+1,0) else (t+1,rawCell S j)

theorem rawInitialQuery_eq {H S : Nat} (j : Fin (S+1)) (i : Fin 3) :
    rawInitialQuery S j.val i = ((initialQuery (H:=H) j i).1.val,(initialQuery (H:=H) j i).2.val) := by
  dsimp [rawInitialQuery,initialQuery]
  split_ifs <;> simp [rawCell_eq]

theorem rawStepQuery_eq {H S R : Nat} (t : Fin H) (j : Fin (S+1)) (i : StepSlot R) :
    rawStepQuery S t.val j.val i = ((stepQuery t j i).1.val,(stepQuery t j i).2.val) := by
  rcases i with i | (i | i)
  · simp [rawStepQuery,stepQuery,rawCell_eq]
  · simp [rawStepQuery,stepQuery,rawCell_eq]
  · dsimp [rawStepQuery,stepQuery]; split_ifs <;> simp [rawCell_eq]

def AddrDef {r : Nat} (f : List Bool → (Fin r → Nat) → Nat × Nat) : Prop :=
  Def (fun x a => (f x a).1) ∧ Def (fun x a => (f x a).2)

namespace AddrDef
variable {r : Nat} {f g : List Bool → (Fin r → Nat) → Nat × Nat}
theorem const (p : Nat × Nat) : AddrDef (r:=r) (fun _ _ => p) := ⟨Def.lit _,Def.lit _⟩
theorem ite {p : List Bool → (Fin r → Nat) → Prop} (hp : PDef p)
    (hf : AddrDef f) (hg : AddrDef g) : AddrDef (fun x a => if p x a then f x a else g x a) := by
  constructor
  · exact (hp.nite hf.1 hg.1).congr (by intro x a; by_cases h : p x a <;> simp [h])
  · exact (hp.nite hf.2 hg.2).congr (by intro x a; by_cases h : p x a <;> simp [h])
theorem congr (hf : AddrDef f) (h : ∀ x a, f x a=g x a) : AddrDef g :=
  ⟨hf.1.congr (fun x a => congrArg Prod.fst (h x a)),
    hf.2.congr (fun x a => congrArg Prod.snd (h x a))⟩
end AddrDef

theorem rawInitialQuery_def {r : Nat} {S j : List Bool → (Fin r → Nat) → Nat}
    (hS : Def S) (hj : Def j) (i : Fin 3) : AddrDef (fun x a => rawInitialQuery (S x a) (j x a) i) := by
  unfold rawInitialQuery
  split
  · exact AddrDef.const _
  · split
    · exact ⟨Def.lit 0,rawCell_def hS hj⟩
    · exact ⟨Def.lit 0,rawCell_def hS (hj.add (Def.lit 1))⟩

theorem rawStepQuery_def {r R : Nat} {S t j : List Bool → (Fin r → Nat) → Nat}
    (hS : Def S) (ht : Def t) (hj : Def j) (i : StepSlot R) :
    AddrDef (fun x a => rawStepQuery (S x a) (t x a) (j x a) i) := by
  rcases i with i | (i | i)
  · exact ⟨ht,rawCell_def hS (Def.lit _)⟩
  · exact ⟨ht,rawCell_def hS ((hj.sub (Def.lit R)).add (Def.lit i.val))⟩
  · dsimp only [rawStepQuery]
    split
    · exact ⟨ht,Def.lit 0⟩
    · split
      · exact ⟨ht.add (Def.lit 1),Def.lit 0⟩
      · exact ⟨ht.add (Def.lit 1),rawCell_def hS hj⟩

namespace NPTableau

def rawTableauQuery (tm : FinTM2) (H S e : Nat) (s : TableauSlot tm) : Nat × Nat :=
  if e < S+1 then match s with
    | .inl i => rawInitialQuery S e i
    | _ => (0,0)
  else if e-(S+1) < H*(S+1) then match s with
    | .inr (.inl i) => rawStepQuery S ((e-(S+1))/(S+1)) ((e-(S+1))%(S+1)) i
    | _ => (0,0)
  else match s with
    | .inr (.inr _) => (H,rawCell S 0)
    | _ => (0,0)

theorem rawTableauQuery_def (tm : FinTM2) {r : Nat}
    {H S e : List Bool → (Fin r → Nat) → Nat} (hH : Def H) (hS : Def S) (he : Def e)
    (s : TableauSlot tm) : AddrDef (fun x a => rawTableauQuery tm (H x a) (S x a) (e x a) s) := by
  have hd := he.sub (hS.add (Def.lit 1))
  have hi : AddrDef (fun x a => match s with
      | .inl i => rawInitialQuery (S x a) (e x a) i
      | _ => (0,0)) := by
    rcases s with i | (i|u)
    · exact rawInitialQuery_def hS he i
    · exact AddrDef.const _
    · exact AddrDef.const _
  have hj : AddrDef (fun x a => match s with
      | .inr (.inl i) => rawStepQuery (S x a) ((e x a-(S x a+1))/(S x a+1))
          ((e x a-(S x a+1))%(S x a+1)) i
      | _ => (0,0)) := by
    rcases s with i | (i|u)
    · exact AddrDef.const _
    · exact rawStepQuery_def hS (hd.div (hS.add (Def.lit 1))) (hd.mod (hS.add (Def.lit 1))) i
    · exact AddrDef.const _
  have hk : AddrDef (fun x a => match s with
      | .inr (.inr _) => (H x a,rawCell (S x a) 0)
      | _ => (0,0)) := by
    rcases s with i | (i|u)
    · exact AddrDef.const _
    · exact AddrDef.const _
    · exact ⟨hH,rawCell_def hS (Def.lit 0)⟩
  apply (AddrDef.ite (PDef.lt he (hS.add (Def.lit 1))) hi
    (AddrDef.ite (PDef.lt hd (hH.mul (hS.add (Def.lit 1)))) hj hk)).congr
  intro x a
  dsimp [rawTableauQuery]
  split_ifs <;> rcases s with i | (i | u) <;> rfl

theorem rawTableauQuery_correct (tm : FinTM2) (H S : Nat) (e : Fin (eventCount H S))
    (s : TableauSlot tm) :
    rawTableauQuery tm H S e.val s =
      ((tableauQuery tm (decodeEvent H S e) s).1.val,(tableauQuery tm (decodeEvent H S e) s).2.val) := by
  unfold rawTableauQuery decodeEvent
  split_ifs with hi hs
  · rcases s with i | (i | u)
    · exact rawInitialQuery_eq (H:=H) (S:=S) ⟨e.val,hi⟩ i
    · rfl
    · rfl
  · rcases s with i | (i | u)
    · rfl
    · simpa only [tableauQuery,finProdFinEquiv_symm_apply,Fin.divNat,Fin.modNat] using
        rawStepQuery_eq (finProdFinEquiv.symm ⟨e.val-(S+1),hs⟩).1
          (finProdFinEquiv.symm ⟨e.val-(S+1),hs⟩).2 i
    · rfl
  · rcases s with i | (i | u)
    · rfl
    · rfl
    · simp [tableauQuery,rawCell_eq]

def rawQuery (V : NPVerifier) (s : FixedSlot V) (x : List Bool) (e : Nat) : Nat :=
  let w := (alphabetCodec V).width
  match s with
  | .inl (s,b) =>
    let p := rawTableauQuery V.computation.tm (horizon V x.length) (capacity V x.length) e s
    (p.1*(capacity V x.length+1)+p.2)*w+b.val
  | .inr _ => (Classical.choice (codec_width_nonempty V)).val

theorem rawQuery_def (V : NPVerifier) (s : FixedSlot V) :
    Def (r:=1) (fun x a => rawQuery V s x (a 0)) := by
  rcases s with ⟨s,b⟩ | u
  · have hp := rawTableauQuery_def V.computation.tm (horizon_def V) (capacity_def V) (Def.arg (0 : Fin 1)) s
    exact (((hp.1.mul ((capacity_def V).add (Def.lit 1))).add hp.2).mul
      (Def.lit (alphabetCodec V).width)).add (Def.lit b.val)
  · exact Def.lit _

theorem rawQuery_correct (V : NPVerifier) (x : List Bool) (e : Fin (canonicalVerifier V x).events)
    (i : Fin (queryNumber V)) :
    rawQuery V ((slotIndex V).symm i) x e.val = ((canonicalVerifier V x).query e i).val := by
  change Fin (eventCount (horizon V x.length) (capacity V x.length)) at e
  unfold canonicalVerifier
  rw [variableIndex_val]
  generalize hs : (slotIndex V).symm i = s
  rcases s with ⟨s,b⟩ | u
  · dsimp [rawQuery,LocalCSP.padAt,LocalCSP.booleanize,tests,tableau]
    rw [rawTableauQuery_correct V.computation.tm _ _ e s]
  · simp [rawQuery,LocalCSP.padAt]

end NPTableau
end PhysProof.CookLevin
end
