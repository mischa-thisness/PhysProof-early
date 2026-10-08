/-
SPDX-License-Identifier: Apache-2.0
Adapted from OpenAI math adc7f1241b42e322a6451854ab7e4b4c146bf78a.
Source: RankGraph/Store.lean, lines 249–520.
PhysProof changes: scoped extraction, namespaces, imports, local Mathlib names.
See compiler-source-manifest.json and NOTICE.md.
-/
import PhysProof.Foundations.Complexity.CookLevin.StackDSL

namespace PhysProof.CookLevin


namespace StackDSL
open Code
variable {K : Type} [DecidableEq K]

namespace Store

def put (s : Store K Bool) (k : K) (value : List Bool) : Store K Bool :=
  ⟨s.state,Function.update s.tape k value⟩
def flag (s : Store K Bool) (value : Bool) : Store K Bool := ⟨value,s.tape⟩

@[simp] theorem put_tape_same (s : Store K Bool) (k : K) (v : List Bool) : (s.put k v).tape k = v := by
  simp [put]
@[simp] theorem put_tape_other (s : Store K Bool) {k j : K} (h : j ≠ k) (v : List Bool) :
    (s.put k v).tape j = s.tape j := by simp [put,h]
@[simp] theorem put_state (s : Store K Bool) (k : K) (v : List Bool) : (s.put k v).state = s.state := rfl
omit [DecidableEq K] in
@[simp] theorem flag_state (s : Store K Bool) (b : Bool) : (s.flag b).state = b := rfl
omit [DecidableEq K] in
@[simp] theorem flag_tape (s : Store K Bool) (b : Bool) : (s.flag b).tape = s.tape := rfl
@[simp] theorem put_put (s : Store K Bool) (k : K) (v w : List Bool) : (s.put k v).put k w = s.put k w := by
  simp [put]
@[simp] theorem put_self (s : Store K Bool) (k : K) : s.put k (s.tape k) = s := by
  cases s
  simp [put]
omit [DecidableEq K] in
@[simp] theorem flag_flag (s : Store K Bool) (b c : Bool) : (s.flag b).flag c = s.flag c := rfl
omit [DecidableEq K] in
@[simp] theorem flag_self (s : Store K Bool) : s.flag s.state = s := by cases s; rfl
@[simp] theorem put_flag (s : Store K Bool) (k : K) (v : List Bool) (b : Bool) :
    (s.flag b).put k v = (s.put k v).flag b := rfl

theorem put_comm (s : Store K Bool) {k j : K} (h : k ≠ j) (v w : List Bool) :
    (s.put k v).put j w = (s.put j w).put k v := by
  simp [put,Function.update_comm h]

omit [DecidableEq K] in
@[ext] theorem ext (s t : Store K Bool) (hs : s.state = t.state) (ht : s.tape = t.tape) : s=t := by
  cases s; cases t; simp_all

end Store

namespace Ops

@[reducible] def idle : Code K Bool := .atom (.load id)
@[reducible] def reset : Code K Bool := .atom (.load fun _ => false)
@[reducible] def push (k : K) (b : Bool) : Code K Bool := .atom (.push k fun _ => b)
@[reducible] def pop (k : K) : Code K Bool := .atom (.pop k fun s _ => s)
@[reducible] def clear (k : K) : Code K Bool := .scan k (fun s _ => s) idle

theorem idle_run (s : Store K Bool) : idle.Exec s 1 s := by
  exact Exec.atom (.load id) s

theorem reset_run (s : Store K Bool) : reset.Exec s 1 (s.flag false) := by
  exact Exec.atom (.load fun _ => false) s

theorem push_run (s : Store K Bool) (k : K) (b : Bool) :
    (push k b).Exec s 1 (s.put k (b::s.tape k)) := by
  exact Exec.atom (.push k fun _ => b) s

theorem pop_run (s : Store K Bool) (k : K) :
    (pop k).Exec s 1 (s.put k (s.tape k).tail) := by
  exact Exec.atom (.pop k fun s _ => s) s

theorem clear_list (k : K) (s : Store K Bool) (l : List Bool) :
    (clear k).Exec (s.put k l) (2*l.length+1) (s.put k []) := by
  induction l with
  | nil => simpa using (Exec.scan_nil (c := idle) (f := fun s _ => s)
      (s := s.put k []) (by simp))
  | cons b l ih =>
    have h : (clear k).Exec (s.put k (b::l)) (1+1+(2*l.length+1)) (s.put k []) := by
      apply Exec.scan_cons (b := b) (rest := l) (by simp)
      · change idle.Exec ((s.put k (b::l)).put k l) 1 (s.put k l)
        simpa using idle_run (s.put k l)
      · exact ih
    convert h using 1; simp; omega

theorem clear_run (k : K) (s : Store K Bool) :
    (clear k).Exec s (2*(s.tape k).length+1) (s.put k []) := by
  simpa using clear_list k s (s.tape k)

@[reducible] def transferScan (src dst : K) : Code K Bool := .scan src (fun _ b => b) (.atom (.push dst id))
@[reducible] def transfer (src dst : K) : Code K Bool := .seq (transferScan src dst) reset

theorem transferScan_run (src dst : K) (hne : src ≠ dst) (l d : List Bool) (s : Store K Bool) :
    ∃ b, (transferScan src dst).Exec ((s.put src l).put dst d) (2*l.length+1)
      (((s.put src []).put dst (l.reverse++d)).flag b) := by
  induction l generalizing d s with
  | nil =>
    refine ⟨s.state,?_⟩
    simpa [transferScan,Store.put,Store.flag] using (Exec.scan_nil (c := .atom (.push dst id)) (f := fun _ b => b)
      (s := (s.put src []).put dst d) (by simp [hne]))
  | cons b l ih =>
    obtain ⟨q,hq⟩ := ih (b::d) (s.flag b)
    refine ⟨q,?_⟩
    have hbody : (.atom (.push dst id) : Code K Bool).Exec
        ⟨b,Function.update (((s.put src (b::l)).put dst d).tape) src l⟩ 1
        (((s.flag b).put src l).put dst (b::d)) := by
      convert Exec.atom (.push dst id)
        (⟨b,Function.update (((s.put src (b::l)).put dst d).tape) src l⟩ : Store K Bool) using 1
      refine Store.ext _ _ ?_ ?_
      · rfl
      funext k
      by_cases hs : k = src <;> by_cases hd : k = dst <;>
        simp_all [Prim.run,Store.put,Store.flag,Function.update_apply]
    have h := Exec.scan_cons (k := src) (f := fun _ b => b)
      (c := .atom (.push dst id))
      (s := (s.put src (b::l)).put dst d) (b := b) (rest := l) (by simp [hne]) hbody hq
    convert h using 1 <;> simp [List.reverse_cons,List.append_assoc]; omega

theorem transfer_run (src dst : K) (hne : src ≠ dst) (s : Store K Bool) :
    (transfer src dst).Exec s (2*(s.tape src).length+2)
      (((s.put src []).put dst ((s.tape src).reverse++s.tape dst)).flag false) := by
  obtain ⟨b,h⟩ := transferScan_run src dst hne (s.tape src) (s.tape dst) s
  simp only [Store.put_self] at h
  have hh := Exec.seq h (reset_run _)
  convert hh using 1 <;> simp

@[reducible] def fanScan (src a b : K) (f g : Bool → Bool) : Code K Bool :=
  .scan src (fun _ x => x) (.seq (.atom (.push a f)) (.atom (.push b g)))

theorem fanScan_run (src a b : K) (hsa : src ≠ a) (hsb : src ≠ b) (hab : a ≠ b)
    (f g : Bool → Bool) (l x y : List Bool) (s : Store K Bool) :
    ∃ q, (fanScan src a b f g).Exec (((s.put src l).put a x).put b y) (3*l.length+1)
      ((((s.put src []).put a (l.reverse.map f ++ x)).put b (l.reverse.map g ++ y)).flag q) := by
  induction l generalizing x y s with
  | nil =>
    refine ⟨s.state,?_⟩
    simpa [Store.put,Store.flag] using (Exec.scan_nil
      (c := .seq (.atom (.push a f)) (.atom (.push b g))) (f := fun _ x => x)
      (s := ((s.put src []).put a x).put b y) (by simp [hsa,hsb]))
  | cons v l ih =>
    obtain ⟨q,hq⟩ := ih (f v :: x) (g v :: y) (s.flag v)
    refine ⟨q,?_⟩
    have hbody : (.seq (.atom (.push a f)) (.atom (.push b g)) : Code K Bool).Exec
        ⟨v,Function.update ((((s.put src (v::l)).put a x).put b y).tape) src l⟩ (1+1)
        ((((s.flag v).put src l).put a (f v::x)).put b (g v::y)) := by
      convert Exec.seq (Exec.atom (.push a f) _) (Exec.atom (.push b g) _) using 1
      refine Store.ext _ _ ?_ ?_
      · rfl
      funext k
      by_cases h0 : k=src <;> by_cases h1 : k=a <;> by_cases h2 : k=b <;>
        simp_all [Prim.run,Store.put,Store.flag,Function.update_apply]
    have h := Exec.scan_cons (k := src) (f := fun _ v => v)
      (c := .seq (.atom (.push a f)) (.atom (.push b g)))
      (s := ((s.put src (v::l)).put a x).put b y) (b := v) (rest := l)
      (by simp [hsa,hsb]) hbody hq
    convert h using 1 <;> simp [List.reverse_cons,List.append_assoc]; omega

@[reducible] def copyMap (src dst tmp : K) (f : Bool → Bool) : Code K Bool :=
  .seq (transfer src tmp) (.seq (fanScan tmp src dst id f) reset)

theorem copyMap_run (src dst tmp : K) (hsd : src ≠ dst) (hst : src ≠ tmp) (hdt : dst ≠ tmp)
    (f : Bool → Bool) (s : Store K Bool) (ht : s.tape tmp = []) :
    (copyMap src dst tmp f).Exec s (5*(s.tape src).length+4)
      ((s.put dst ((s.tape src).map f ++ s.tape dst)).flag false) := by
  have h1 := transfer_run src tmp hst s
  rw [ht,List.append_nil] at h1
  obtain ⟨q,h2⟩ := fanScan_run tmp src dst (Ne.symm hst) (Ne.symm hdt) hsd id f
    (s.tape src).reverse [] (s.tape dst) (s.flag false)
  have heq : ((((s.flag false).put tmp (s.tape src).reverse).put src []).put dst (s.tape dst)) =
      (((s.put src []).put tmp (s.tape src).reverse).flag false) := by
    refine Store.ext _ _ rfl ?_
    funext k
    by_cases h0 : k=src <;> by_cases h1 : k=dst <;> by_cases h2 : k=tmp <;>
      simp_all [Store.put,Store.flag]
  rw [heq] at h2
  have h3 := Exec.seq h1 (Exec.seq h2 (reset_run _))
  have hend : (((((s.flag false).put tmp []).put src
      ((s.tape src).reverse.reverse.map id ++ [])).put dst
      ((s.tape src).reverse.reverse.map f ++ s.tape dst)).flag q).flag false =
      (s.put dst ((s.tape src).map f ++ s.tape dst)).flag false := by
    refine Store.ext _ _ rfl ?_
    funext k
    by_cases h0 : k=src <;> by_cases h1 : k=dst <;> by_cases h2 : k=tmp <;>
      simp_all [Store.put,Store.flag]
  rw [hend] at h3
  convert h3 using 1; simp; omega

@[reducible] def copy (src dst tmp : K) : Code K Bool := copyMap src dst tmp id
@[reducible] def count (src dst tmp : K) : Code K Bool := copyMap src dst tmp (fun _ => true)

theorem copy_run (src dst tmp : K) (hsd : src ≠ dst) (hst : src ≠ tmp) (hdt : dst ≠ tmp)
    (s : Store K Bool) (ht : s.tape tmp = []) :
    (copy src dst tmp).Exec s (5*(s.tape src).length+4)
      ((s.put dst (s.tape src ++ s.tape dst)).flag false) := by
  simpa using copyMap_run src dst tmp hsd hst hdt id s ht

theorem count_run (src dst tmp : K) (hsd : src ≠ dst) (hst : src ≠ tmp) (hdt : dst ≠ tmp)
    (s : Store K Bool) (ht : s.tape tmp = []) :
    (count src dst tmp).Exec s (5*(s.tape src).length+4)
      ((s.put dst (List.replicate (s.tape src).length true ++ s.tape dst)).flag false) := by
  simpa using copyMap_run src dst tmp hsd hst hdt (fun _ => true) s ht

end Ops
end StackDSL


namespace StackDSL
open Code
variable {K : Type} [DecidableEq K]
namespace Ops

theorem scan_indexed (counter : K) (c : Code K Bool) (n : Nat)
    (states : Nat → Store K Bool) (cost : Nat → Nat)
    (hc : ∀ i, i ≤ n → (states i).tape counter = List.replicate (n-i) true)
    (hb : ∀ i, i < n → c.Exec ((states i).put counter (List.replicate (n-(i+1)) true))
      (cost i) (states (i+1))) :
    (Code.scan counter (fun s _ => s) c).Exec (states 0)
      (n+1+∑ i ∈ Finset.range n, cost i) (states n) := by
  induction n generalizing states cost with
  | zero =>
    simpa using (Exec.scan_nil (c := c) (f := fun s _ => s) (s := states 0)
      (by simpa using hc 0 (by omega)))
  | succ n ih =>
    have hh := ih (fun i => states (i+1)) (fun i => cost (i+1))
      (by intro i hi; simpa [Nat.add_sub_add_right] using hc (i+1) (by omega))
      (by intro i hi; simpa [Nat.add_assoc] using hb (i+1) (by omega))
    have h := Exec.scan_cons (k := counter) (f := fun s _ => s) (c := c)
      (s := states 0) (b := true) (rest := List.replicate n true)
      (by simpa [List.replicate_succ] using hc 0 (by omega))
      (by simpa [Store.put] using hb 0 (by omega)) hh
    convert h using 1
    rw [Finset.sum_range_succ']
    dsimp only
    omega

@[reducible] def pushN (k : K) : Nat → Code K Bool
  | 0 => reset
  | n+1 => .seq (push k true) (pushN k n)

theorem pushN_run (k : K) (n : Nat) (s : Store K Bool) :
    (pushN k n).Exec s (n+1)
      ((s.put k (List.replicate n true ++ s.tape k)).flag false) := by
  induction n generalizing s with
  | zero => simpa using reset_run s
  | succ n ih =>
    have h := Exec.seq (push_run s k true) (ih (s.put k (true::s.tape k)))
    convert h using 1 <;> first | omega | simp [List.replicate_succ',List.append_assoc]

theorem subtract_run (src counter : K) (hne : src ≠ counter) (a b : Nat) (s : Store K Bool) :
    (Code.scan counter (fun s _ => s) (pop src)).Exec
      ((s.put src (List.replicate a true)).put counter (List.replicate b true))
      (2*b+1) ((s.put src (List.replicate (a-b) true)).put counter []) := by
  let states := fun i => (s.put src (List.replicate (a-i) true)).put counter (List.replicate (b-i) true)
  have h := scan_indexed counter (pop src) b states (fun _ => 1)
    (by intro i hi; simp [states]) (by
      intro i hi
      convert pop_run ((states i).put counter (List.replicate (b-(i+1)) true)) src using 1
      refine Store.ext _ _ rfl ?_
      funext k
      by_cases hs : k=src <;> by_cases hc : k=counter <;>
        simp_all [states,Store.put,List.tail_replicate]
      omega)
  convert h using 1 <;> simp [states]; omega

theorem drop_run (src counter : K) (hne : src ≠ counter) (l : List Bool) (b : Nat) (s : Store K Bool) :
    (Code.scan counter (fun s _ => s) (pop src)).Exec
      ((s.put src l).put counter (List.replicate b true))
      (2*b+1) ((s.put src (l.drop b)).put counter []) := by
  let states := fun i => (s.put src (l.drop i)).put counter (List.replicate (b-i) true)
  have h := scan_indexed counter (pop src) b states (fun _ => 1)
    (by intro i hi; simp [states]) (by
      intro i hi
      convert pop_run ((states i).put counter (List.replicate (b-(i+1)) true)) src using 1
      refine Store.ext _ _ rfl ?_
      funext k
      by_cases hs : k=src <;> by_cases hc : k=counter <;>
        simp_all [states,Store.put])
  convert h using 1 <;> simp [states]; omega

end Ops
end StackDSL

end PhysProof.CookLevin
