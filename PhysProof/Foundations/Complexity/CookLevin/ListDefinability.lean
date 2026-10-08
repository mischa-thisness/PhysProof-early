/-
SPDX-License-Identifier: Apache-2.0
Adapted from OpenAI math adc7f1241b42e322a6451854ab7e4b4c146bf78a.
Source: RankGraph/SumBox.lean 130–191; generic list definability only.
See tableau-runtime-source-manifest.json and NOTICE.md.
-/
import PhysProof.Foundations.Complexity.CookLevin.ExprDefinability

noncomputable section
open scoped Classical
namespace PhysProof.CookLevin.BoundedExpr
variable {r : Nat} {A B : Type} [Fintype A] [Fintype B]

structure LDef (l : List Bool → (Fin r → Nat) → List A) : Prop where
  length : Def (fun x a => (l x a).length)
  get : ∀ i, Def i → FDef (fun x a => (l x a)[i x a]?)

namespace LDef
variable {l m : List Bool → (Fin r → Nat) → List A}

omit [Fintype A] in
theorem congr (hl : LDef l) (h : ∀ x a, l x a=m x a) : LDef m := by
  have he : l=m := funext (fun x => funext (h x))
  rwa [← he]

omit [Fintype A] in
theorem const (l : List A) : LDef (fun (_ : List Bool) (_ : Fin r → Nat) => l) := by
  constructor
  · exact Def.lit l.length
  · intro i hi
    apply (FDef.ofNat hi l.length (fun j => some l[j.val]) none).congr
    intro x a
    by_cases h : i x a<l.length
    · simp [h]
    · simp [h]

theorem input : LDef (fun (x : List Bool) (_ : Fin r → Nat) => x) := by
  constructor
  · exact Def.length
  · intro i hi
    apply ((PDef.lt hi Def.length).ite ((FDef.bool hi.bit).map some) (FDef.const none)).congr
    intro x a
    by_cases h : i x a<x.length
    · simp [h]
    · simp [h]

omit [Fintype A] in
theorem replicate {n : List Bool → (Fin r → Nat) → Nat} (hn : Def n) (v : A) :
    LDef (fun x a => List.replicate (n x a) v) := by
  constructor
  · simpa only [List.length_replicate] using hn
  · intro i hi
    exact ((PDef.lt hi hn).ite (FDef.const (some v)) (FDef.const none)).congr
      (by intro x a; by_cases h : i x a<n x a <;> simp [h])

omit [Fintype A] in
theorem append (hl : LDef l) (hm : LDef m) : LDef (fun x a => l x a++m x a) := by
  constructor
  · simpa only [List.length_append] using hl.length.add hm.length
  · intro i hi
    apply ((PDef.lt hi hl.length).ite (hl.get i hi) (hm.get _ (hi.sub hl.length))).congr
    intro x a
    by_cases h : i x a < (l x a).length <;> simp [List.getElem?_append,h]

omit [Fintype B] in
theorem map (hl : LDef l) (f : A → B) : LDef (fun x a => (l x a).map f) := by
  constructor
  · simpa only [List.length_map] using hl.length
  · intro i hi
    exact ((hl.get i hi).map (Option.map f)).congr (by intro x a; simp)
end LDef
end PhysProof.CookLevin.BoundedExpr
end
