/-
SPDX-License-Identifier: Apache-2.0
Adapted from OpenAI math adc7f1241b42e322a6451854ab7e4b4c146bf78a.
Source: RankGraph/OutputDef.lean, lines 28–153.
PhysProof changes: scoped extraction, namespaces, imports, local Mathlib names.
See compiler-source-manifest.json and NOTICE.md.
-/
import PhysProof.Foundations.Complexity.CookLevin.ExprDefinability

namespace PhysProof.CookLevin

noncomputable section
open scoped Classical
namespace BoundedExpr
namespace Output

def subst {r s : Nat} (ρ : Fin r → Expr s) : Output r → Output s
  | .nil => .nil
  | .bit b => .bit b
  | .nat e => .nat (e.subst ρ)
  | .append a b => .append (subst ρ a) (subst ρ b)
  | .loop b e => .loop (b.subst ρ) (subst (Fin.cons (.arg 0) (fun i => (ρ i).rename Fin.succ)) e)
  | .when t b => .when (t.subst ρ) (subst ρ b)

theorem eval_subst {r s : Nat} (ρ : Fin r → Expr s) (e : Output r) (x : List Bool) (a : Fin s → Nat) :
    (e.subst ρ).eval x a = e.eval x (fun i => (ρ i).eval x a) := by
  induction e generalizing s with
  | nil => rfl
  | bit b => rfl
  | nat e => simp [subst,eval,Expr.eval_subst]
  | append a b iha ihb => simp [subst,eval,iha,ihb]
  | when t b ih => simp [subst,eval,ih,Expr.eval_subst]
  | loop b e ihe =>
    simp only [subst,eval,Expr.eval_subst,ihe]
    congr 1
    funext i
    congr 1
    funext j
    refine Fin.cases ?_ (fun j => ?_) j
    · simp [Expr.eval]
    · simp [Expr.eval_rename,Function.comp_def]
end Output

def OutDef {r : Nat} (f : List Bool → (Fin r → Nat) → List Bool) : Prop :=
  ∃ e : Output r, ∀ x a, e.eval x a=f x a

namespace OutDef
variable {r : Nat} {f g : List Bool → (Fin r → Nat) → List Bool}

theorem congr (hf : OutDef f) (h : ∀ x a, f x a=g x a) : OutDef g := by
  obtain ⟨e,he⟩ := hf
  exact ⟨e,fun x a => (he x a).trans (h x a)⟩

theorem nil : OutDef (fun (_ : List Bool) (_ : Fin r → Nat) => []) := ⟨.nil,fun _ _ => rfl⟩
theorem bit (b : Bool) : OutDef (fun (_ : List Bool) (_ : Fin r → Nat) => [b]) := ⟨.bit b,fun _ _ => rfl⟩
theorem nat {f : List Bool → (Fin r → Nat) → Nat} (hf : Def f) :
    OutDef (fun x a => (List.replicate (f x a) true ++ [false])) := by
  obtain ⟨e,he⟩ := hf
  exact ⟨.nat e,by intro x a; simp only [Output.eval,he]⟩

theorem append (hf : OutDef f) (hg : OutDef g) : OutDef (fun x a => f x a++g x a) := by
  obtain ⟨e,he⟩ := hf; obtain ⟨d,hd⟩ := hg
  exact ⟨.append e d,by intro x a; simp only [Output.eval,he,hd]⟩

theorem const (bits : List Bool) : OutDef (fun (_ : List Bool) (_ : Fin r → Nat) => bits) := by
  induction bits with
  | nil => exact nil
  | cons b bs ih => simpa using (bit b).append ih

theorem subst {s : Nat} (hf : OutDef f) (ρ : Fin r → List Bool → (Fin s → Nat) → Nat)
    (hρ : ∀ i, Def (ρ i)) : OutDef (fun x a => f x (fun i => ρ i x a)) := by
  choose terms hterms using hρ
  obtain ⟨e,he⟩ := hf
  refine ⟨e.subst terms,?_⟩
  intro x a
  rw [Output.eval_subst]
  simpa only [hterms] using he x (fun i => ρ i x a)

theorem rename {s : Nat} (hf : OutDef f) (ρ : Fin r → Fin s) : OutDef (fun x a => f x (a ∘ ρ)) :=
  hf.subst (fun i _ a => a (ρ i)) (fun i => Def.arg (ρ i))

theorem loop {b : List Bool → (Fin r → Nat) → Nat}
    {e : List Bool → (Fin (r+1) → Nat) → List Bool} (hb : Def b) (he : OutDef e) :
    OutDef (fun x a => (List.range (b x a)).flatMap (fun i => e x (Fin.cons i a))) := by
  obtain ⟨b,hb⟩ := hb; obtain ⟨e,he⟩ := he
  exact ⟨.loop b e,by intro x a; simp only [Output.eval,hb,he]⟩

theorem when {p : List Bool → (Fin r → Nat) → Prop} (hp : PDef p) (hf : OutDef f) :
    OutDef (fun x a => if p x a then f x a else []) := by
  obtain ⟨t,ht⟩ := hp; obtain ⟨e,he⟩ := hf
  refine ⟨.when t e,?_⟩
  intro x a
  simp only [Output.eval,ht,he]
  by_cases h : p x a <;> simp [h]

theorem ite {p : List Bool → (Fin r → Nat) → Prop} (hp : PDef p) (hf : OutDef f) (hg : OutDef g) :
    OutDef (fun x a => if p x a then f x a else g x a) := by
  apply ((hf.when hp).append (hg.when hp.not)).congr
  intro x a
  by_cases h : p x a <;> simp [h]

theorem flatMap {I : Type} (l : List I) (f : I → List Bool → (Fin r → Nat) → List Bool)
    (hf : ∀ i ∈ l, OutDef (f i)) : OutDef (fun x a => l.flatMap (fun i => f i x a)) := by
  induction l with
  | nil => exact nil
  | cons i l ih =>
    exact (hf i (by simp)).append (ih (fun j hj => hf j (by simp [hj])))

theorem finiteBind {I : Type} [Fintype I] {i : List Bool → (Fin r → Nat) → I}
    (hi : FDef i) (f : I → List Bool → (Fin r → Nat) → List Bool)
    (hf : ∀ j, OutDef (f j)) : OutDef (fun x a => f (i x a) x a) := by
  have hh := flatMap (Finset.univ.toList) (fun j x a => if i x a=j then f j x a else [])
    (fun j _ => (hf j).when (hi j))
  apply hh.congr
  intro x a
  have aux (l : List I) (hd : l.Nodup) (hm : i x a ∈ l) :
      l.flatMap (fun j => if i x a=j then f j x a else []) = f (i x a) x a := by
    induction l with
    | nil => simp at hm
    | cons j js ih =>
      rw [List.flatMap_cons]
      rcases List.nodup_cons.mp hd with ⟨hnot,hd⟩
      by_cases hj : i x a=j
      · subst j
        have hn : js.flatMap (fun j => if i x a=j then f j x a else []) = [] := by
          apply List.flatMap_eq_nil_iff.mpr
          intro k hk
          simp [show i x a≠k from fun h => hnot (h ▸ hk)]
        simp [hn]
      · simp only [hj,ite_false,List.nil_append]
        exact ih hd (by simpa [hj] using hm)
  exact aux _ (Finset.nodup_toList _) (by simp)

end OutDef
end BoundedExpr

end

end PhysProof.CookLevin
