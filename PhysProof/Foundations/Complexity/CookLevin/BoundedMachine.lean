/-
SPDX-License-Identifier: Apache-2.0
Adapted from OpenAI math adc7f1241b42e322a6451854ab7e4b4c146bf78a.
Source: RankGraph/StackFinite.lean, lines 7–214.
PhysProof changes: scoped extraction, namespaces, imports, local Mathlib names.
See compiler-source-manifest.json and NOTICE.md.
-/
import PhysProof.Foundations.Complexity.CookLevin.OutputCompiler

namespace PhysProof.CookLevin

namespace StackDSL
open Turing
variable {K S : Type} [DecidableEq K]
namespace Prim

def support : Prim K S → Finset K
  | .push k _ | .pop k _ | .peek k _ => {k}
  | .load _ => ∅

def restrict (p : Prim K S) (scope : Finset K) (h : p.support ⊆ scope) :
    Prim {k // k ∈ scope} S :=
  match p with
  | .push k f => .push ⟨k,h (by simp [support])⟩ f
  | .pop k f => .pop ⟨k,h (by simp [support])⟩ f
  | .peek k f => .peek ⟨k,h (by simp [support])⟩ f
  | .load f => .load f

end Prim

namespace Store

def restrict (s : Store K S) (scope : Finset K) : Store {k // k ∈ scope} S :=
  ⟨s.state,fun k => s.tape k.val⟩

theorem restrict_update (s : K → List Bool) (scope : Finset K) (k : K) (hk : k ∈ scope)
    (l : List Bool) :
    (fun j : {k // k ∈ scope} => Function.update s k l j.val) =
      Function.update (fun j : {k // k ∈ scope} => s j.val) ⟨k,hk⟩ l := by
  funext j
  by_cases h : j.val = k
  · have hj : j = ⟨k,hk⟩ := Subtype.ext h
    subst j
    simp only [Function.update_self]
  · have hj : j ≠ ⟨k,hk⟩ := fun he => h (congrArg Subtype.val he)
    simp [h,hj]

end Store

namespace Prim

theorem restrict_run (p : Prim K S) (scope : Finset K) (h : p.support ⊆ scope) (s : Store K S) :
    (p.restrict scope h).run (s.restrict scope) = (p.run s).restrict scope := by
  cases p <;> simp only [restrict,run,Store.restrict]
  · congr 1
    exact (Store.restrict_update ..).symm
  · congr 1
    exact (Store.restrict_update ..).symm

end Prim

namespace Code

def support : Code K S → Finset K
  | .atom p => p.support
  | .seq c d | .branch _ c d => c.support ∪ d.support
  | .scan k _ c => insert k c.support

def restrict (c : Code K S) (scope : Finset K) (h : c.support ⊆ scope) :
    Code {k // k ∈ scope} S :=
  match c with
  | .atom p => .atom (p.restrict scope h)
  | .seq c d => .seq (c.restrict scope (fun _ hm => h (by simp [support,hm])))
    (d.restrict scope (fun _ hm => h (by simp [support,hm])))
  | .branch f c d => .branch f (c.restrict scope (fun _ hm => h (by simp [support,hm])))
    (d.restrict scope (fun _ hm => h (by simp [support,hm])))
  | .scan k f c => .scan ⟨k,h (by simp [support])⟩ f
    (c.restrict scope (fun _ hm => h (by simp [support,hm])))

theorem Exec.restrict {c : Code K S} {s t : Store K S} {n : Nat} (h : c.Exec s n t)
    (scope : Finset K) (hc : c.support ⊆ scope) :
    (c.restrict scope hc).Exec (s.restrict scope) n (t.restrict scope) := by
  induction h with
  | atom p s =>
    rw [Code.restrict,← Prim.restrict_run p scope hc s]
    exact Exec.atom _ _
  | seq h1 h2 ih1 ih2 => exact Exec.seq (ih1 _) (ih2 _)
  | branch_true hb h ih => exact Exec.branch_true hb (ih _)
  | branch_false hb h ih => exact Exec.branch_false hb (ih _)
  | scan_nil hs =>
    apply Exec.scan_nil
    exact hs
  | @scan_cons k f c s t u b rest n m hs hb hl ihb ihl =>
    dsimp only [Code.restrict]
    apply Exec.scan_cons (s := s.restrict scope) (b := b) (rest := rest)
      (k := ⟨k,hc (by simp [support])⟩) (by exact hs)
    · have hh := ihb (fun _ hm => hc (by simp [support,hm]))
      convert hh using 1
      simp only [Store.restrict]
      congr 1
      exact (Store.restrict_update ..).symm
    · exact ihl hc

theorem restrict_ioStore (initial : S) (k : K) (bits : List Bool)
    (scope : Finset K) (hk : k ∈ scope) :
    (ioStore initial k bits).restrict scope = ioStore initial ⟨k,hk⟩ bits := by
  unfold Store.restrict ioStore
  congr 1
  funext j
  simp only [Subtype.ext_iff]

noncomputable def supportedComputation [Fintype S] {A B : Type}
    (ea : A → List Bool) (eb : B → List Bool) (f : A → B)
    (c : Code K S) (initial : S) (input output : K)
    (time : Polynomial Nat) (cost : A → Nat)
    (runs : ∀ a, c.Exec (ioStore initial input (ea a)) (cost a) (ioStore initial output (eb (f a))))
    (bound : ∀ a, cost a ≤ time.eval (ea a).length) :
    TM2ComputableInPolyTime ea eb f := by
  let scope := c.support ∪ {input,output}
  have hin : input ∈ scope := by simp [scope]
  have hout : output ∈ scope := by simp [scope]
  let d := c.restrict scope Finset.subset_union_left
  exact computation ea eb f d initial ⟨input,hin⟩ ⟨output,hout⟩ time cost (fun a => by
    have hh := (runs a).restrict scope Finset.subset_union_left
    simpa only [restrict_ioStore _ _ _ _ hin,restrict_ioStore _ _ _ _ hout] using hh) bound

end Code
end StackDSL


namespace BoundedExpr.Output
open StackDSL StackDSL.Code StackDSL.Ops
open Turing

def layout : Layout 0 where
  input := 0
  args := Fin.elim0
  output := 1
  fresh := 2
  input_lt := by omega
  args_lt := fun i => i.elim0
  output_lt := by omega
  input_ne := by omega
  args_ne := fun i => i.elim0

@[reducible] def program (o : Output 0) : Code Nat Bool :=
  .seq (o.compile 0 Fin.elim0 1 2) (.seq (clear 0) (transfer 1 0))

def steps (o : Output 0) (x : List Bool) : Nat :=
  o.cost x Fin.elim0+2*x.length+1+2*(o.eval x Fin.elim0).length+2

noncomputable def time (o : Output 0) : Polynomial Nat :=
  o.costBound+2*Polynomial.X+2*o.bound+3

theorem program_run (o : Output 0) (x : List Bool) :
    o.program.Exec (ioStore false 0 x) (o.steps x) (ioStore false 0 (o.eval x Fin.elim0)) := by
  let s := ioStore false (0 : Nat) x
  have hs : layout.Ready s x Fin.elim0 := by
    constructor
    · simp [layout,s,ioStore]
    · exact fun i => i.elim0
    · intro k hk
      change 2≤k at hk
      simp [s,ioStore,show k≠0 by omega]
  have h1 := o.correct layout x Fin.elim0 s hs
  simp only [layout] at h1
  have hs1 : s.tape 1 = [] := by simp [s,ioStore]
  rw [hs1,List.append_nil] at h1
  have hc := clear_run 0 ((s.put 1 (o.eval x Fin.elim0).reverse).flag false)
  have hcval : ((s.put 1 (o.eval x Fin.elim0).reverse).flag false).tape 0=x := by simp [s,ioStore]
  rw [hcval] at hc
  have ht := transfer_run (1 : Nat) 0 (by omega)
    (((s.put 1 (o.eval x Fin.elim0).reverse).flag false).put 0 [])
  have htv : (((s.put 1 (o.eval x Fin.elim0).reverse).flag false).put 0 []).tape 1 =
      (o.eval x Fin.elim0).reverse := by simp
  have ht0 : (((s.put 1 (o.eval x Fin.elim0).reverse).flag false).put 0 []).tape 0=[] := by simp
  rw [htv,ht0,List.length_reverse,List.reverse_reverse,List.append_nil] at ht
  have hend : (((((s.put 1 (o.eval x Fin.elim0).reverse).flag false).put 0 []).put 1 []).put
      0 (o.eval x Fin.elim0)).flag false = ioStore false 0 (o.eval x Fin.elim0) := by
    refine Store.ext _ _ rfl ?_
    funext k
    by_cases hk0 : k=0 <;> by_cases hk1 : k=1 <;> simp_all [Store.put,Store.flag,s,ioStore]
  rw [hend] at ht
  have hh := Exec.seq h1 (Exec.seq hc ht)
  convert hh using 1
  dsimp [steps]
  omega

theorem steps_le_time (o : Output 0) (x : List Bool) : o.steps x ≤ o.time.eval x.length := by
  have h1 := o.cost_le_bound x Fin.elim0 x.length (by omega) (fun i => i.elim0)
  have h2 := o.length_le_bound x Fin.elim0 x.length (by omega) (fun i => i.elim0)
  simp only [steps,time,Polynomial.eval_add,Polynomial.eval_mul,Polynomial.eval_ofNat,Polynomial.eval_X]
  omega

noncomputable def computation (o : Output 0) :
    TM2ComputableInPolyTime (id : List Bool → List Bool) id (fun x => o.eval x Fin.elim0) :=
  Code.supportedComputation id id (fun x => o.eval x Fin.elim0) o.program false 0 0
    o.time o.steps o.program_run o.steps_le_time

theorem computation_alphabet (o : Output 0) (k : o.computation.tm.K) : Finite (o.computation.tm.Γ k) := by
  change Finite Bool
  infer_instance

noncomputable def realizes {B : Type} (eb : B → List Bool) (f : List Bool → B)
    (o : Output 0) (h : ∀ x, o.eval x Fin.elim0 = eb (f x)) :
    TM2ComputableInPolyTime (id : List Bool → List Bool) eb f where
  tm := o.computation.tm
  inputAlphabet := o.computation.inputAlphabet
  outputAlphabet := o.computation.outputAlphabet
  time := o.computation.time
  outputsFun x := by
    have hh := o.computation.outputsFun x
    simpa only [id_eq,h x] using hh

theorem realizes_alphabet {B : Type} (eb : B → List Bool) (f : List Bool → B)
    (o : Output 0) (h : ∀ x, o.eval x Fin.elim0 = eb (f x))
    (k : (realizes eb f o h).tm.K) : Finite ((realizes eb f o h).tm.Γ k) :=
  computation_alphabet o k

end BoundedExpr.Output

end PhysProof.CookLevin
