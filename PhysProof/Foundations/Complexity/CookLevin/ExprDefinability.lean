/-
SPDX-License-Identifier: Apache-2.0
Adapted from OpenAI math adc7f1241b42e322a6451854ab7e4b4c146bf78a.
Source: RankGraph/StackFinite.lean, lines 217–649.
PhysProof changes: scoped extraction, namespaces, imports, local Mathlib names.
See compiler-source-manifest.json and NOTICE.md.
-/
import PhysProof.Foundations.Complexity.CookLevin.BoundedMachine

namespace PhysProof.CookLevin

namespace BoundedExpr
open scoped BigOperators
namespace Expr

def rename {r s : Nat} (ρ : Fin r → Fin s) : Expr r → Expr s
  | .lit n => .lit n
  | .arg i => .arg (ρ i)
  | .length => .length
  | .bit i => .bit (rename ρ i)
  | .add a b => .add (rename ρ a) (rename ρ b)
  | .mul a b => .mul (rename ρ a) (rename ρ b)
  | .sub a b => .sub (rename ρ a) (rename ρ b)
  | .zero a => .zero (rename ρ a)
  | .sum b e => .sum (rename ρ b) (rename (Fin.cons 0 (fun i => (ρ i).succ)) e)

theorem eval_rename {r s : Nat} (ρ : Fin r → Fin s) (e : Expr r) (x : List Bool) (a : Fin s → Nat) :
    (e.rename ρ).eval x a = e.eval x (a ∘ ρ) := by
  induction e generalizing s with
  | lit n => rfl
  | arg i => rfl
  | length => rfl
  | bit i ih => simp [rename,eval,ih]
  | add a b iha ihb => simp [rename,eval,iha,ihb]
  | mul a b iha ihb => simp [rename,eval,iha,ihb]
  | sub a b iha ihb => simp [rename,eval,iha,ihb]
  | zero a ih => simp [rename,eval,ih]
  | sum b e ihb ihe =>
    simp only [rename,eval,ihb,ihe]
    apply Finset.sum_congr rfl
    intro i hi
    congr 1
    funext j
    refine Fin.cases ?_ (fun j => ?_) j <;> simp [Function.comp_def]

def subst {r s : Nat} (ρ : Fin r → Expr s) : Expr r → Expr s
  | .lit n => .lit n
  | .arg i => ρ i
  | .length => .length
  | .bit i => .bit (subst ρ i)
  | .add a b => .add (subst ρ a) (subst ρ b)
  | .mul a b => .mul (subst ρ a) (subst ρ b)
  | .sub a b => .sub (subst ρ a) (subst ρ b)
  | .zero a => .zero (subst ρ a)
  | .sum b e => .sum (subst ρ b) (subst (Fin.cons (.arg 0) (fun i => (ρ i).rename Fin.succ)) e)

theorem eval_subst {r s : Nat} (ρ : Fin r → Expr s) (e : Expr r) (x : List Bool) (a : Fin s → Nat) :
    (e.subst ρ).eval x a = e.eval x (fun i => (ρ i).eval x a) := by
  induction e generalizing s with
  | lit n => rfl
  | arg i => rfl
  | length => rfl
  | bit i ih => simp [subst,eval,ih]
  | add a b iha ihb => simp [subst,eval,iha,ihb]
  | mul a b iha ihb => simp [subst,eval,iha,ihb]
  | sub a b iha ihb => simp [subst,eval,iha,ihb]
  | zero a ih => simp [subst,eval,ih]
  | sum b e ihb ihe =>
    simp only [subst,eval,ihb,ihe]
    apply Finset.sum_congr rfl
    intro i hi
    congr 1
    funext j
    refine Fin.cases ?_ (fun j => ?_) j
    · simp [eval]
    · simp [eval_rename,Function.comp_def]

end Expr

def Def {r : Nat} (f : List Bool → (Fin r → Nat) → Nat) : Prop :=
  ∃ e : Expr r, ∀ x a, e.eval x a = f x a

namespace Def
variable {r : Nat} {f g h : List Bool → (Fin r → Nat) → Nat}

theorem congr (hf : Def f) (he : ∀ x a, f x a = g x a) : Def g := by
  obtain ⟨e,he'⟩ := hf
  exact ⟨e,fun x a => (he' x a).trans (he x a)⟩

theorem lit (n : Nat) : Def (fun (_ : List Bool) (_ : Fin r → Nat) => n) := ⟨.lit n,fun _ _ => rfl⟩
theorem arg (i : Fin r) : Def (fun (_ : List Bool) a => a i) := ⟨.arg i,fun _ _ => rfl⟩
theorem length : Def (fun (x : List Bool) (_ : Fin r → Nat) => x.length) := ⟨.length,fun _ _ => rfl⟩
theorem bit (hf : Def f) : Def (fun x a => if x[f x a]?.getD false then 1 else 0) := by
  obtain ⟨e,he⟩ := hf
  exact ⟨.bit e,by intro x a; simp only [Expr.eval,he]⟩
theorem add (hf : Def f) (hg : Def g) : Def (fun x a => f x a + g x a) := by
  obtain ⟨e,he⟩ := hf; obtain ⟨d,hd⟩ := hg
  exact ⟨.add e d,by intro x a; simp only [Expr.eval,he,hd]⟩
theorem mul (hf : Def f) (hg : Def g) : Def (fun x a => f x a * g x a) := by
  obtain ⟨e,he⟩ := hf; obtain ⟨d,hd⟩ := hg
  exact ⟨.mul e d,by intro x a; simp only [Expr.eval,he,hd]⟩
theorem sub (hf : Def f) (hg : Def g) : Def (fun x a => f x a - g x a) := by
  obtain ⟨e,he⟩ := hf; obtain ⟨d,hd⟩ := hg
  exact ⟨.sub e d,by intro x a; simp only [Expr.eval,he,hd]⟩
theorem zero (hf : Def f) : Def (fun x a => if f x a=0 then 1 else 0) := by
  obtain ⟨e,he⟩ := hf
  exact ⟨.zero e,by intro x a; simp only [Expr.eval,he]⟩

theorem rename {s : Nat} (hf : Def f) (ρ : Fin r → Fin s) : Def (fun x a => f x (a ∘ ρ)) := by
  obtain ⟨e,he⟩ := hf
  exact ⟨e.rename ρ,fun x a => (e.eval_rename ρ x a).trans (he x _)⟩

theorem subst {s : Nat} (hf : Def f) (ρ : Fin r → List Bool → (Fin s → Nat) → Nat)
    (hρ : ∀ i, Def (ρ i)) : Def (fun x a => f x (fun i => ρ i x a)) := by
  classical
  choose terms hterms using hρ
  obtain ⟨e,he⟩ := hf
  refine ⟨e.subst terms,?_⟩
  intro x a
  rw [Expr.eval_subst]
  simpa only [hterms] using he x (fun i => ρ i x a)

theorem sum (hb : Def f) {e : List Bool → (Fin (r+1) → Nat) → Nat} (he : Def e) :
    Def (fun x a => ∑ i ∈ Finset.range (f x a), e x (Fin.cons i a)) := by
  obtain ⟨b,hb⟩ := hb; obtain ⟨e,he⟩ := he
  exact ⟨.sum b e,by intro x a; simp only [Expr.eval,hb,he]⟩

theorem eq (hf : Def f) (hg : Def g) : Def (fun x a => if f x a = g x a then 1 else 0) := by
  apply ((hf.sub hg).add (hg.sub hf)).zero.congr
  intro x a
  by_cases he : f x a = g x a
  · simp [he]
  · have hn : f x a - g x a + (g x a - f x a) ≠ 0 := by omega
    simp only [he,hn,ite_false]

theorem le (hf : Def f) (hg : Def g) : Def (fun x a => if f x a ≤ g x a then 1 else 0) := by
  apply (hf.sub hg).zero.congr
  intro x a
  simp only [Nat.sub_eq_zero_iff_le]

theorem lt (hf : Def f) (hg : Def g) : Def (fun x a => if f x a < g x a then 1 else 0) := by
  apply (hf.add (lit 1)).le hg |>.congr
  intro x a
  simp

theorem ite (ht : Def h) (hf : Def f) (hg : Def g) :
    Def (fun x a => if h x a = 0 then f x a else g x a) := by
  apply ((ht.zero.mul hf).add (ht.zero.zero.mul hg)).congr
  intro x a
  by_cases hh : h x a=0 <;> simp [hh]

theorem pow (hf : Def f) (n : Nat) : Def (fun x a => f x a ^ n) := by
  induction n with
  | zero => simpa using lit (r := r) 1
  | succ n ih => simpa only [pow_succ] using ih.mul hf

theorem poly (hf : Def f) (p : Polynomial Nat) : Def (fun x a => p.eval (f x a)) := by
  induction p using Polynomial.induction_on' with
  | add p q hp hq => simpa only [Polynomial.eval_add] using hp.add hq
  | monomial k a => simpa only [Polynomial.eval_monomial] using (lit a).mul (hf.pow k)

theorem finset_sum {I : Type} (s : Finset I) (f : I → List Bool → (Fin r → Nat) → Nat)
    (hf : ∀ i ∈ s, Def (f i)) : Def (fun x a => ∑ i ∈ s, f i x a) := by
  classical
  induction s using Finset.induction_on with
  | empty => simpa using lit (r := r) 0
  | @insert i s hi ih =>
    simpa only [Finset.sum_insert hi] using (hf i (by simp)).add (ih (fun j hj => hf j (by simp [hj])))

theorem table (hf : Def f) (N : Nat) (t : Fin N → Nat) :
    Def (fun x a => if h : f x a < N then t ⟨f x a,h⟩ else 0) := by
  have hh := finset_sum Finset.univ (fun i : Fin N => fun x a => (if f x a=i.val then 1 else 0)*t i)
    (fun i _ => (hf.eq (lit i.val)).mul (lit (t i)))
  apply hh.congr
  intro x a
  by_cases h : f x a<N
  · rw [dif_pos h]
    rw [Finset.sum_eq_single (⟨f x a,h⟩ : Fin N)]
    · simp
    · intro b hb hne
      simp [show f x a ≠ b.val from fun he => hne (Fin.ext he.symm)]
    · simp
  · rw [dif_neg h]
    apply Finset.sum_eq_zero
    intro i hi
    simp [show f x a ≠ i.val by have := i.isLt; omega]

end Def
end BoundedExpr


namespace BoundedExpr
open scoped BigOperators
namespace Def
variable {r : Nat} {f g : List Bool → (Fin r → Nat) → Nat}

theorem div (hf : Def f) (hg : Def g) : Def (fun x a => f x a / g x a) := by
  have hf' := hf.rename Fin.succ
  have hg' := hg.rename Fin.succ
  have hi : Def (fun (_ : List Bool) (a : Fin (r+1) → Nat) => a 0) := arg 0
  have hlo := (hi.mul hg').le hf'
  have hhi := hf'.lt ((hi.add (lit 1)).mul hg')
  have hh := (hf.add (lit 1)).sum (hi.mul (hlo.mul hhi))
  apply hh.congr
  intro x a
  simp only [Function.comp_def,Fin.cons_zero,Fin.cons_succ]
  by_cases hg0 : g x a=0
  · simp [hg0]
  · have hgpos : 0<g x a := Nat.pos_of_ne_zero hg0
    have hquot : f x a / g x a < f x a+1 := Nat.lt_succ_of_le (Nat.div_le_self ..)
    rw [Finset.sum_eq_single (f x a/g x a)]
    · have h1 : f x a / g x a * g x a ≤ f x a := Nat.div_mul_le_self ..
      have h2 : f x a < (f x a/g x a+1)*g x a :=
        (Nat.div_lt_iff_lt_mul hgpos).mp (by omega)
      simp [h1,h2]
    · intro i hi hne
      by_cases h1 : i*g x a ≤ f x a
      · by_cases h2 : f x a < (i+1)*g x a
        · have hle := (Nat.le_div_iff_mul_le hgpos).mpr h1
          have hlt := (Nat.div_lt_iff_lt_mul hgpos).mpr h2
          omega
        · simp [h2]
      · simp [h1]
    · simp [hquot]

theorem mod (hf : Def f) (hg : Def g) : Def (fun x a => f x a % g x a) := by
  apply (hf.sub ((hf.div hg).mul hg)).congr
  intro x a
  exact (Nat.mod_eq_sub_div_mul ..).symm

theorem min (hf : Def f) (hg : Def g) : Def (fun x a => min (f x a) (g x a)) := by
  apply (hf.sub (hf.sub hg)).congr
  intro x a
  omega

theorem max (hf : Def f) (hg : Def g) : Def (fun x a => max (f x a) (g x a)) := by
  apply (hf.add (hg.sub hf)).congr
  intro x a
  omega

end Def
end BoundedExpr


noncomputable section
open scoped Classical BigOperators
namespace BoundedExpr

def FDef {r : Nat} {A : Type} (f : List Bool → (Fin r → Nat) → A) : Prop :=
  ∀ v, Def (fun x a => if f x a=v then 1 else 0)

namespace FDef
variable {r : Nat} {A B : Type} {f g : List Bool → (Fin r → Nat) → A}

theorem congr (hf : FDef f) (h : ∀ x a, f x a=g x a) : FDef g := by
  intro v
  apply (hf v).congr
  intro x a
  rw [h]

theorem const (v : A) : FDef (fun (_ : List Bool) (_ : Fin r → Nat) => v) := by
  intro w
  exact Def.lit (if v=w then 1 else 0)

theorem rename {s : Nat} (hf : FDef f) (ρ : Fin r → Fin s) : FDef (fun x a => f x (a ∘ ρ)) :=
  fun v => (hf v).rename ρ

theorem subst {s : Nat} (hf : FDef f) (ρ : Fin r → List Bool → (Fin s → Nat) → Nat)
    (hρ : ∀ i, Def (ρ i)) : FDef (fun x a => f x (fun i => ρ i x a)) :=
  fun v => (hf v).subst ρ hρ

theorem bind [Fintype A] (hf : FDef f)
    {g : A → List Bool → (Fin r → Nat) → B} (hg : ∀ v, FDef (g v)) :
    FDef (fun x a => g (f x a) x a) := by
  intro v
  have hh := Def.finset_sum Finset.univ
    (fun c : A => fun x a => (if f x a=c then 1 else 0)*(if g c x a=v then 1 else 0))
    (fun c _ => (hf c).mul (hg c v))
  apply hh.congr
  intro x a
  simp only [ite_mul, one_mul, zero_mul]
  simp

theorem map [Fintype A] (hf : FDef f) (t : A → B) : FDef (fun x a => t (f x a)) :=
  hf.bind (fun c => const (t c))

theorem toDef [Fintype A] (hf : FDef f) (t : A → Nat) : Def (fun x a => t (f x a)) := by
  have hh := Def.finset_sum Finset.univ
    (fun c : A => fun x a => (if f x a=c then 1 else 0)*t c)
    (fun c _ => (hf c).mul (Def.lit (t c)))
  apply hh.congr
  intro x a
  simp

theorem ite {h : List Bool → (Fin r → Nat) → Nat} (hh : Def h) (hf : FDef f) (hg : FDef g) :
    FDef (fun x a => if h x a=0 then f x a else g x a) := by
  intro v
  apply (hh.ite (hf v) (hg v)).congr
  intro x a
  split <;> simp_all

theorem bool {b : List Bool → (Fin r → Nat) → Bool}
    (h : Def (fun x a => if b x a then 1 else 0)) : FDef b := by
  intro v
  cases v with
  | true =>
    apply h.congr
    intro x a
    cases b x a <;> simp
  | false =>
    apply h.zero.congr
    intro x a
    cases b x a <;> simp

theorem decide {p : List Bool → (Fin r → Nat) → Prop}
    (h : Def (fun x a => if p x a then 1 else 0)) : FDef (fun x a => decide (p x a)) := by
  apply bool
  simpa

theorem ofNat {n : List Bool → (Fin r → Nat) → Nat} (hn : Def n) (N : Nat) (t : Fin N → A)
    (default : A) : FDef (fun x a => if h : n x a<N then t ⟨n x a,h⟩ else default) := by
  intro v
  have hh := (hn.lt (Def.lit N)).ite (Def.lit (if default=v then 1 else 0))
    (hn.table N (fun i => if t i=v then 1 else 0))
  apply hh.congr
  intro x a
  by_cases h : n x a<N <;> simp [h]

theorem pair [Fintype A] [Fintype B] (hf : FDef f)
    {g : List Bool → (Fin r → Nat) → B} (hg : FDef g) :
    FDef (fun x a => (f x a,g x a)) :=
  hf.bind (fun c => hg.map (Prod.mk c))

theorem pi {I : Type} [Fintype I] {F : I → Type} [∀ i, Fintype (F i)]
    {f : ∀ i, List Bool → (Fin r → Nat) → F i} (hf : ∀ i, FDef (f i)) :
    FDef (fun x a => fun i => f i x a) := by
  intro v
  have hsum := Def.finset_sum Finset.univ
    (fun i : I => fun x a => if f i x a = v i then 0 else 1)
    (fun i _ => (hf i (v i)).zero.congr (by intro x a; split <;> simp_all))
  apply hsum.zero.congr
  intro x a
  have he : (∑ i, if f i x a = v i then 0 else 1 : Nat)=0 ↔ (fun i => f i x a)=v := by
    rw [Finset.sum_eq_zero_iff_of_nonneg (fun _ _ => Nat.zero_le _)]
    simp only [Finset.mem_univ,true_implies,ite_eq_left_iff,one_ne_zero,imp_false,not_not]
    exact funext_iff.symm
  by_cases h : (fun i => f i x a)=v <;> simp_all

end FDef
end BoundedExpr

end


noncomputable section
open scoped Classical BigOperators
namespace BoundedExpr

def PDef {r : Nat} (p : List Bool → (Fin r → Nat) → Prop) : Prop :=
  Def (fun x a => if p x a then 1 else 0)

namespace PDef
variable {r : Nat} {p q : List Bool → (Fin r → Nat) → Prop}

theorem congr (hp : PDef p) (h : ∀ x a, p x a ↔ q x a) : PDef q :=
  Def.congr hp (fun x a => by simp only [h x a])

theorem const (p : Prop) : PDef (fun (_ : List Bool) (_ : Fin r → Nat) => p) :=
  Def.lit (if p then 1 else 0)

theorem not (hp : PDef p) : PDef (fun x a => ¬p x a) := by
  apply Def.congr (Def.zero hp)
  intro x a
  by_cases h : p x a <;> simp [h]

theorem and (hp : PDef p) (hq : PDef q) : PDef (fun x a => p x a ∧ q x a) := by
  apply Def.congr (Def.mul hp hq)
  intro x a
  by_cases h : p x a <;> by_cases h' : q x a <;> simp [h,h']

theorem or (hp : PDef p) (hq : PDef q) : PDef (fun x a => p x a ∨ q x a) := by
  exact (hp.not.and hq.not).not.congr (by intro x a; tauto)

theorem imp (hp : PDef p) (hq : PDef q) : PDef (fun x a => p x a → q x a) := by
  exact (hp.not.or hq).congr (by intro x a; tauto)

theorem all {I : Type} [Fintype I] {p : I → List Bool → (Fin r → Nat) → Prop}
    (hp : ∀ i, PDef (p i)) : PDef (fun x a => ∀ i, p i x a) := by
  have hh := (Def.finset_sum Finset.univ (fun i : I => fun x a => if ¬p i x a then 1 else 0)
    (fun i _ => Def.congr (hp i).not (by intro x a; by_cases h : p i x a <;> simp [h]))).zero
  apply hh.congr
  intro x a
  have he : (∑ i, if ¬p i x a then 1 else 0 : Nat)=0 ↔ ∀ i, p i x a := by
    simp
  by_cases h : ∀ i, p i x a <;> simp_all

theorem exists_fin {I : Type} [Fintype I] {p : I → List Bool → (Fin r → Nat) → Prop}
    (hp : ∀ i, PDef (p i)) : PDef (fun x a => ∃ i, p i x a) := by
  exact ((all (fun i => (hp i).not)).not).congr (by intro x a; simp)

theorem eq {A : Type} [Fintype A] {f g : List Bool → (Fin r → Nat) → A}
    (hf : FDef f) (hg : FDef g) : PDef (fun x a => f x a=g x a) :=
  (hf.pair hg).toDef (fun z => if z.1=z.2 then 1 else 0)

theorem nat_eq {f g : List Bool → (Fin r → Nat) → Nat} (hf : Def f) (hg : Def g) :
    PDef (fun x a => f x a=g x a) := Def.congr (hf.eq hg) (by intro x a; by_cases h : f x a=g x a <;> simp [h])

theorem le {f g : List Bool → (Fin r → Nat) → Nat} (hf : Def f) (hg : Def g) :
    PDef (fun x a => f x a≤g x a) := Def.congr (hf.le hg) (by intro x a; by_cases h : f x a≤g x a <;> simp [h])

theorem lt {f g : List Bool → (Fin r → Nat) → Nat} (hf : Def f) (hg : Def g) :
    PDef (fun x a => f x a<g x a) := Def.congr (hf.lt hg) (by intro x a; by_cases h : f x a<g x a <;> simp [h])

theorem decide (hp : PDef p) : FDef (fun x a => decide (p x a)) := FDef.decide hp

theorem ite {A : Type} {f g : List Bool → (Fin r → Nat) → A}
    (hp : PDef p) (hf : FDef f) (hg : FDef g) : FDef (fun x a => if p x a then f x a else g x a) := by
  apply (FDef.ite hp hg hf).congr
  intro x a
  by_cases h : p x a <;> simp [h]

theorem nite {f g : List Bool → (Fin r → Nat) → Nat}
    (hp : PDef p) (hf : Def f) (hg : Def g) : Def (fun x a => if p x a then f x a else g x a) := by
  apply (Def.ite hp hg hf).congr
  intro x a
  by_cases h : p x a <;> simp [h]

end PDef

namespace FDef
variable {r : Nat} {A : Type} [Fintype A]

theorem select {N : Nat} {f : Fin N → List Bool → (Fin r → Nat) → A}
    (hf : ∀ i, FDef (f i)) {n : List Bool → (Fin r → Nat) → Nat} (hn : Def n) (default : A) :
    FDef (fun x a => if h : n x a<N then f ⟨n x a,h⟩ x a else default) := by
  exact (FDef.pi hf).bind (fun table => hn |> fun hn => FDef.ofNat hn N table default)

theorem bool_true {f : List Bool → (Fin r → Nat) → Bool} (hf : FDef f) :
    PDef (fun x a => f x a=true) := hf true

end FDef
end BoundedExpr

end

end PhysProof.CookLevin
