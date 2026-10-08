/-
SPDX-License-Identifier: Apache-2.0
Adapted from OpenAI math adc7f1241b42e322a6451854ab7e4b4c146bf78a.
Source: Main.lean 213–321 and 330–470; state, transition and initial-test definability.
See tableau-runtime-source-manifest.json and NOTICE.md.
-/
import PhysProof.Foundations.Complexity.CookLevin.ListDefinability
import PhysProof.Foundations.Complexity.CookLevin.TableauIndexing

noncomputable section
open scoped Classical
namespace PhysProof.CookLevin
open Turing BoundedExpr
variable {K : Type} [DecidableEq K] {Γ : K → Type} {Λ σ : Type}
  [Fintype σ] [Fintype Λ] [∀ k, Fintype (Γ k)] {r : Nat}

def WDef (S : List Bool → (Fin r → Nat) → Words Γ) : Prop :=
  ∀ k (i : List Bool → (Fin r → Nat) → Nat), Def i → FDef (fun x a => S x a k (i x a))

namespace WDef
variable {S T : List Bool → (Fin r → Nat) → Words Γ}

omit [DecidableEq K] [∀ k, Fintype (Γ k)] in
theorem congr (hS : WDef S) (h : ∀ x a k i, S x a k i = T x a k i) : WDef T :=
  fun k i hi => (hS k i hi).congr (fun x a => h x a k (i x a))

omit [DecidableEq K] [∀ k, Fintype (Γ k)] in
theorem ite {p : List Bool → (Fin r → Nat) → Prop} (hp : PDef p)
    (hS : WDef S) (hT : WDef T) : WDef (fun x a => if p x a then S x a else T x a) := by
  intro k i hi
  exact (hp.ite (hS k i hi) (hT k i hi)).congr (by intro x a; split <;> simp_all)

omit [∀ k, Fintype (Γ k)] in
theorem update (hS : WDef S) (k : K)
    {f : List Bool → (Fin r → Nat) → Nat → Option (Γ k)}
    (hf : ∀ i, Def i → FDef (fun x a => f x a (i x a))) :
    WDef (fun x a => Function.update (S x a) k (f x a)) := by
  intro j i hi
  by_cases h : j=k
  · subst j
    simpa using hf i hi
  · simpa only [Function.update_of_ne h] using hS j i hi

theorem push (hS : WDef S) (k : K) {v : List Bool → (Fin r → Nat) → Γ k} (hv : FDef v) :
    WDef (fun x a => Function.update (S x a) k (wordPush (v x a) (S x a k))) := by
  apply hS.update k
  intro i hi
  have hh := (PDef.nat_eq hi (Def.lit 0)).ite (hv.map some) (hS k _ (hi.sub (Def.lit 1)))
  apply hh.congr
  intro x a
  cases i x a <;> simp [wordPush]

omit [∀ k, Fintype (Γ k)] in
theorem pop (hS : WDef S) (k : K) :
    WDef (fun x a => Function.update (S x a) k (wordPop (S x a k))) :=
  hS.update k (fun _i hi => hS k _ (hi.add (Def.lit 1)))
end WDef

structure CDef (c : List Bool → (Fin r → Nat) → WordCfg Γ Λ σ) : Prop where
  label : FDef (fun x a => (c x a).label)
  var : FDef (fun x a => (c x a).var)
  stk : WDef (fun x a => (c x a).stk)

namespace CDef
variable {c d : List Bool → (Fin r → Nat) → WordCfg Γ Λ σ}

omit [DecidableEq K] [Fintype σ] [Fintype Λ] [∀ k, Fintype (Γ k)] in
theorem congr (hc : CDef c) (h : ∀ x a, c x a=d x a) : CDef d := by
  have he : c=d := funext (fun x => funext (h x))
  rwa [← he]

omit [DecidableEq K] [Fintype σ] [Fintype Λ] [∀ k, Fintype (Γ k)] in
theorem ite {p : List Bool → (Fin r → Nat) → Prop} (hp : PDef p)
    (hc : CDef c) (hd : CDef d) : CDef (fun x a => if p x a then c x a else d x a) := by
  constructor
  · exact (hp.ite hc.label hd.label).congr (by intro x a; split <;> simp_all)
  · exact (hp.ite hc.var hd.var).congr (by intro x a; split <;> simp_all)
  · exact (WDef.ite hp hc.stk hd.stk).congr (by intro x a k i; split <;> simp_all)

omit [DecidableEq K] [Fintype σ] [Fintype Λ] [∀ k, Fintype (Γ k)] in
theorem bind {A : Type} [Fintype A] {f : List Bool → (Fin r → Nat) → A}
    (hf : FDef f) {g : A → List Bool → (Fin r → Nat) → WordCfg Γ Λ σ}
    (hg : ∀ v, CDef (g v)) : CDef (fun x a => g (f x a) x a) := by
  constructor
  · exact hf.bind (fun v => (hg v).label)
  · exact hf.bind (fun v => (hg v).var)
  · intro k i hi
    exact hf.bind (fun v => (hg v).stk k i hi)
end CDef

omit [Fintype Λ] in
theorem wordStepAux_def (q : TM2.Stmt Γ Λ σ)
    {v : List Bool → (Fin r → Nat) → σ} {S : List Bool → (Fin r → Nat) → Words Γ}
    (hv : FDef v) (hS : WDef S) : CDef (fun x a => wordStepAux q (v x a) (S x a)) := by
  induction q generalizing v S with
  | push k f q ih => exact ih (hv) (hS.push k (hv.map f))
  | peek k f q ih => exact ih ((hv.pair (hS k _ (Def.lit 0))).map (fun z => f z.1 z.2)) hS
  | pop k f q ih => exact ih ((hv.pair (hS k _ (Def.lit 0))).map (fun z => f z.1 z.2)) (hS.pop k)
  | load f q ih => exact ih (hv.map f) hS
  | branch f q t ihq iht =>
    apply (CDef.ite (hv.map f |>.bool_true) (ihq hv hS) (iht hv hS)).congr
    intro x a
    dsimp [wordStepAux]
    cases f (v x a) <;> simp
  | goto f => exact ⟨hv.map (fun v => some (f v)),hv,hS⟩
  | halt => exact ⟨FDef.const none,hv,hS⟩

theorem wordNext_def (M : Λ → TM2.Stmt Γ Λ σ)
    {c : List Bool → (Fin r → Nat) → WordCfg Γ Λ σ} (hc : CDef c) :
    CDef (fun x a => wordNext M (c x a)) := by
  have hh := CDef.bind hc.label (g := fun l x a => match l with
    | none => c x a
    | some l => wordStepAux (M l) (c x a).var (c x a).stk) (by
      intro l
      cases l with
      | none => exact hc
      | some l => exact wordStepAux_def (M l) hc.var hc.stk)
  exact hh

end PhysProof.CookLevin
namespace PhysProof.CookLevin
open BoundedExpr Turing
variable {K : Type} [DecidableEq K] [Fintype K] {Γ : K → Type} {Λ σ : Type}
  [Fintype σ] [Fintype Λ] [∀ k, Fintype (Γ k)] {r R : Nat}

omit [DecidableEq K] [Fintype K] in
theorem localWord_def {d : List Bool → (Fin r → Nat) → LocalData Γ Λ σ R}
    (hc : FDef (fun x a => (d x a).ctrl))
    (hh : ∀ i k, FDef (fun x a => (d x a).head i k))
    (hb : ∀ i k, FDef (fun x a => (d x a).band i k))
    {j : List Bool → (Fin r → Nat) → Nat} (hj : Def j) :
    CDef (fun x a => (d x a).wordCfg (j x a)) := by
  constructor
  · exact hc.map Prod.fst
  · exact hc.map Prod.snd
  · intro k i hi
    have head := FDef.select (fun t => hh t k) hi none
    have band := FDef.select (fun t => hb t k) (hi.sub (hj.sub (Def.lit R))) none
    have cond := (PDef.le (hj.sub (Def.lit R)) hi).and
      (PDef.lt hi ((hj.sub (Def.lit R)).add (Def.lit (2*R+1))))
    have result := (PDef.lt hi (Def.lit R)).ite head (cond.ite band (FDef.const none))
    apply result.congr
    intro x a
    dsimp [LocalData.wordCfg]
    by_cases h : i x a<R
    · simp [h]
    · by_cases hb : j x a-R ≤ i x a ∧ i x a<j x a-R+(2*R+1)
      · have hu : i x a-(j x a-R)<2*R+1 := by omega
        simp [h,hb,hu]
      · have hn : ¬(j x a ≤ i x a+R ∧ i x a<j x a-R+(2*R+1)) := by omega
        simp [h,hn]

def rawData (S j : Nat) (a : StepSlot R → Atom Γ Λ σ) : LocalData Γ Λ σ R where
  ctrl := (a (.inr (.inr 0))).1
  head := fun i k => if i.val<S then (a (.inl i)).2 k else none
  band := fun i k => if j-R+i.val<S then (a (.inr (.inl i))).2 k else none

def rawStepAccepts (M : Λ → TM2.Stmt Γ Λ σ) (S j : Nat)
    (a : StepSlot (programRadius M) → Atom Γ Λ σ) : Bool :=
  let w := wordNext M ((rawData S j a).wordCfg j)
  decide ((a (.inr (.inr 1))).1=(w.label,w.var) ∧
    (j<S → ∀ k, (a (.inr (.inr 2))).2 k=w.stk k j))

omit [Fintype σ] [∀ k, Fintype (Γ k)] in
theorem rawStepAccepts_eq (M : Λ → TM2.Stmt Γ Λ σ) {S : Nat} (j : Fin (S+1))
    (a : StepSlot (programRadius M) → Atom Γ Λ σ) :
    rawStepAccepts M S j.val a = stepAccepts M j a := by
  have hd : rawData S j.val a = dataOfQueries j a := by
    apply LocalData.ext
    · rfl
    · funext i k; simp only [rawData,dataOfQueries]
    · funext i k; simp only [rawData,dataOfQueries]
  simp only [rawStepAccepts,stepAccepts,hd,decide_eq_decide]

theorem rawStepAccepts_def (M : Λ → TM2.Stmt Γ Λ σ)
    {S j : List Bool → (Fin r → Nat) → Nat} (hS : Def S) (hj : Def j)
    (a : StepSlot (programRadius M) → Atom Γ Λ σ) :
    FDef (fun x v => rawStepAccepts M (S x v) (j x v) a) := by
  have hdata : CDef (fun x v => (rawData (S x v) (j x v) a).wordCfg (j x v)) := by
    apply localWord_def (d:=fun x v => rawData (S x v) (j x v) a)
      (FDef.const ((a (.inr (.inr 0))).1))
    · intro i k
      apply ((PDef.lt (Def.lit i.val) hS).ite (FDef.const ((a (.inl i)).2 k)) (FDef.const none)).congr
      intro x v
      dsimp [rawData]
      split_ifs <;> rfl
    · intro i k
      apply ((PDef.lt ((hj.sub (Def.lit (programRadius M))).add (Def.lit i.val)) hS).ite
        (FDef.const ((a (.inr (.inl i))).2 k)) (FDef.const none)).congr
      intro x v
      dsimp [rawData]
      split_ifs <;> rfl
    · exact hj
  have hw := wordNext_def M hdata
  have hp := (PDef.eq (FDef.const ((a (.inr (.inr 1))).1)) (hw.label.pair hw.var)).and
    ((PDef.lt hj hS).imp (PDef.all (fun k => PDef.eq (FDef.const ((a (.inr (.inr 2))).2 k)) (hw.stk k j hj))))
  apply hp.decide.congr
  intro x v
  simp only [rawStepAccepts,decide_eq_decide]

namespace NPTableau
attribute [local instance] FinTM2.ΛFin FinTM2.kFin FinTM2.σFin

noncomputable instance verifierAlphabet (V : NPVerifier) (k : V.computation.tm.K) :
    Fintype (V.computation.tm.Γ k) := @Fintype.ofFinite _ (V.finiteAlphabet k)

theorem certBound_def (V : NPVerifier) {r : Nat} : Def (fun (x : List Bool) (_ : Fin r → Nat) => certBound V x.length) :=
  Def.length.poly V.witnessBound

theorem inputBound_def (V : NPVerifier) {r : Nat} : Def (fun (x : List Bool) (_ : Fin r → Nat) => inputBound V x.length) :=
  (((Def.lit 2).mul Def.length).add (certBound_def V)).add (Def.lit 1)

theorem horizon_def (V : NPVerifier) {r : Nat} : Def (fun (x : List Bool) (_ : Fin r → Nat) => horizon V x.length) :=
  (inputBound_def V).poly V.computation.time

theorem capacity_def (V : NPVerifier) {r : Nat} : Def (fun (x : List Bool) (_ : Fin r → Nat) => capacity V x.length) :=
  (inputBound_def V).add ((horizon_def V).mul (Def.lit _))

theorem fixedPrefix_def (V : NPVerifier) {r : Nat} :
    LDef (fun x (_ : Fin r → Nat) => fixedPrefix V x) :=
  ((((LDef.replicate Def.length true).append (LDef.const [false])).append LDef.input).map
    V.computation.inputAlphabet.invFun)

def rawInitialAccepts (V : NPVerifier) (x : List Bool) (j : Nat)
    (a : Fin 3 → Atom V.computation.tm.Γ V.computation.tm.Λ V.computation.tm.σ) : Bool :=
  decide (initialPredicate V.computation.tm (fixedPrefix V x) (certBound V x.length) j (a 0).1
    (fun k => if j<capacity V x.length then (a 1).2 k else none)
    (fun k => if j+1<capacity V x.length then (a 2).2 k else none))

theorem rawInitialAccepts_eq (V : NPVerifier) (x : List Bool) (j : Fin (capacity V x.length+1))
    (a : Fin 3 → Atom V.computation.tm.Γ V.computation.tm.Λ V.computation.tm.σ) :
    rawInitialAccepts V x j.val a =
      initialAccepts V.computation.tm (fixedPrefix V x) (certBound V x.length) j a := by
  simp only [rawInitialAccepts,initialAccepts]

theorem rawInitialAccepts_def (V : NPVerifier) {r : Nat}
    {j : List Bool → (Fin r → Nat) → Nat} (hj : Def j)
    (a : Fin 3 → Atom V.computation.tm.Γ V.computation.tm.Λ V.computation.tm.σ) :
    FDef (fun x v => rawInitialAccepts V x (j x v) a) := by
  let tm := V.computation.tm
  have cur (k : tm.K) := (PDef.lt hj (capacity_def V)).ite
    (FDef.const ((a 1).2 k)) (FDef.const none)
  have next (k : tm.K) := (PDef.lt (hj.add (Def.lit 1)) (capacity_def V)).ite
    (FDef.const ((a 2).2 k)) (FDef.const none)
  have hp := fixedPrefix_def (r:=r) V
  have hctrl : PDef (r:=r) (fun (_ : List Bool) _ =>
      (a 0).1 = (some tm.main,tm.initialState)) := PDef.const _
  have hp' := hctrl.and ((PDef.all (fun k : tm.K => (PDef.const (k≠tm.k₀)).imp
    (PDef.eq (cur k) (FDef.const none)))).and
    (((PDef.lt hj hp.length).imp (PDef.eq (cur tm.k₀) (hp.get j hj))).and
    (((PDef.le (hp.length.add (certBound_def V)) hj).imp (PDef.eq (cur tm.k₀) (FDef.const none))).and
    ((PDef.le hp.length hj).imp ((PDef.eq (cur tm.k₀) (FDef.const none)).imp
      (PDef.eq (next tm.k₀) (FDef.const none)))))))
  apply hp'.decide.congr
  intro x v
  by_cases h : j x v < capacity V x.length <;>
    by_cases h' : j x v+1 < capacity V x.length <;>
      simp [rawInitialAccepts,initialPredicate,h,h',tm]

end NPTableau
end PhysProof.CookLevin
end
