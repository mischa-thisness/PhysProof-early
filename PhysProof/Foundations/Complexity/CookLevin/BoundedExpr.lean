/-
SPDX-License-Identifier: Apache-2.0
Adapted from OpenAI math adc7f1241b42e322a6451854ab7e4b4c146bf78a.
Source: RankGraph/Store.lean, lines 523–725.
PhysProof changes: scoped extraction, namespaces, imports, local Mathlib names.
See compiler-source-manifest.json and NOTICE.md.
-/
import PhysProof.Foundations.Complexity.CookLevin.StackDSLOps

namespace PhysProof.CookLevin

namespace BoundedExpr
open scoped BigOperators

inductive Expr : Nat → Type
  | lit {r : Nat} (value : Nat) : Expr r
  | arg {r : Nat} (index : Fin r) : Expr r
  | length {r : Nat} : Expr r
  | bit {r : Nat} (index : Expr r) : Expr r
  | add {r : Nat} (a b : Expr r) : Expr r
  | mul {r : Nat} (a b : Expr r) : Expr r
  | sub {r : Nat} (a b : Expr r) : Expr r
  | zero {r : Nat} (a : Expr r) : Expr r
  | sum {r : Nat} (bound : Expr r) (body : Expr (r+1)) : Expr r

namespace Expr

def eval {r : Nat} (e : Expr r) (input : List Bool) (args : Fin r → Nat) : Nat :=
  match e with
  | .lit n => n
  | .arg i => args i
  | .length => input.length
  | .bit i => if input[i.eval input args]?.getD false then 1 else 0
  | .add a b => a.eval input args + b.eval input args
  | .mul a b => a.eval input args * b.eval input args
  | .sub a b => a.eval input args - b.eval input args
  | .zero a => if a.eval input args = 0 then 1 else 0
  | .sum b e => ∑ i ∈ Finset.range (b.eval input args), e.eval input (Fin.cons i args)

noncomputable def bound {r : Nat} : Expr r → Polynomial Nat
  | .lit n => Polynomial.C n
  | .arg _ | .length => Polynomial.X
  | .bit _ | .zero _ => 1
  | .add a b => a.bound + b.bound
  | .mul a b => a.bound * b.bound
  | .sub a _ => a.bound
  | .sum b e => b.bound * e.bound.comp (Polynomial.X + b.bound)

theorem polynomial_mono (p : Polynomial Nat) {a b : Nat} (h : a ≤ b) : p.eval a ≤ p.eval b := by
  rw [Polynomial.eval_eq_sum_range,Polynomial.eval_eq_sum_range]
  exact Finset.sum_le_sum (fun i _ => Nat.mul_le_mul_left _ (Nat.pow_le_pow_left h i))

theorem eval_le_bound {r : Nat} (e : Expr r) (input : List Bool) (args : Fin r → Nat)
    (n : Nat) (hi : input.length ≤ n) (ha : ∀ i, args i ≤ n) : e.eval input args ≤ e.bound.eval n := by
  induction e generalizing input n with
  | lit k => simp [eval,bound]
  | arg i => simpa [eval,bound] using ha i
  | length => simpa [eval,bound] using hi
  | bit i ih => simp only [eval,bound,Polynomial.eval_one]; split <;> omega
  | add a b iha ihb =>
    simpa only [eval,bound,Polynomial.eval_add] using
      Nat.add_le_add (iha input args n hi ha) (ihb input args n hi ha)
  | mul a b iha ihb =>
    simpa only [eval,bound,Polynomial.eval_mul] using
      Nat.mul_le_mul (iha input args n hi ha) (ihb input args n hi ha)
  | sub a b iha ihb => exact (Nat.sub_le ..).trans (iha input args n hi ha)
  | zero a iha => simp only [eval,bound,Polynomial.eval_one]; split <;> omega
  | @sum r b e ihb ihe =>
    have hb := ihb input args n hi ha
    have heach : ∀ i ∈ Finset.range (b.eval input args),
        e.eval input (Fin.cons i args) ≤ e.bound.eval (n+b.bound.eval n) := by
      intro i hm
      have hsmall : i < b.eval input args := Finset.mem_range.mp hm
      apply ihe input (Fin.cons i args) (n+b.bound.eval n) (by omega)
      intro j
      refine Fin.cases ?_ (fun j => ?_) j
      · simpa using (show i ≤ n+b.bound.eval n by omega)
      · simpa using (ha j).trans (Nat.le_add_right n _)
    simp only [eval,bound,Polynomial.eval_mul,Polynomial.eval_comp,Polynomial.eval_add,Polynomial.eval_X]
    calc
      _ ≤ ∑ _i ∈ Finset.range (b.eval input args), e.bound.eval (n+b.bound.eval n) :=
        Finset.sum_le_sum heach
      _ = b.eval input args * e.bound.eval (n+b.bound.eval n) := by simp
      _ ≤ b.bound.eval n * e.bound.eval (n+b.bound.eval n) := Nat.mul_le_mul_right _ hb

end Expr
end BoundedExpr


namespace BoundedExpr
open StackDSL StackDSL.Code StackDSL.Ops
open scoped BigOperators

namespace Expr

@[reducible] def compile {r : Nat} (e : Expr r) (input : Nat) (args : Fin r → Nat)
    (out fresh : Nat) : Code Nat Bool :=
  match e with
  | .lit n => pushN out n
  | .arg i => copy (args i) out fresh
  | .length => count input out fresh
  | .add a b => .seq (a.compile input args out fresh) (b.compile input args out fresh)
  | .mul a b =>
    .seq (a.compile input args fresh (fresh+2))
      (.seq (b.compile input args (fresh+1) (fresh+2))
        (.seq (.scan fresh (fun s _ => s) (copy (fresh+1) out (fresh+2))) (clear (fresh+1))))
  | .sub a b =>
    .seq (a.compile input args fresh (fresh+2))
      (.seq (b.compile input args (fresh+1) (fresh+2))
        (.seq (.scan (fresh+1) (fun s _ => s) (pop fresh)) (transfer fresh out)))
  | .zero a =>
    .seq (a.compile input args fresh (fresh+1))
      (.seq (.atom (.peek fresh (fun _ x => x.isNone)))
        (.seq (clear fresh) (.seq (.branch id (push out true) idle) reset)))
  | .bit i =>
    .seq (i.compile input args fresh (fresh+1))
      (.seq (copy input (fresh+1) (fresh+2))
        (.seq (.scan fresh (fun s _ => s) (pop (fresh+1)))
          (.seq (.atom (.peek (fresh+1) (fun _ x => x.getD false)))
            (.seq (clear (fresh+1)) (.seq (.branch id (push out true) idle) reset)))))
  | .sum b e =>
    .seq (b.compile input args fresh (fresh+2))
      (.seq (.scan fresh (fun s _ => s)
        (.seq (e.compile input (Fin.cons (fresh+1) args) out (fresh+2)) (push (fresh+1) true)))
        (clear (fresh+1)))

def cost {r : Nat} (e : Expr r) (input : List Bool) (args : Fin r → Nat) : Nat :=
  match e with
  | .lit n => n+1
  | .arg i => 5*args i+4
  | .length => 5*input.length+4
  | .add a b => a.cost input args + b.cost input args
  | .mul a b => a.cost input args + b.cost input args +
      a.eval input args * (5*b.eval input args+5) + 2*b.eval input args+2
  | .sub a b => a.cost input args + b.cost input args +
      2*b.eval input args + 2*(a.eval input args-b.eval input args)+3
  | .zero a => a.cost input args + 2*a.eval input args+5
  | .bit i => i.cost input args + 5*input.length + 2*i.eval input args +
      2*(input.length-i.eval input args)+10
  | .sum b e => b.cost input args +
      (∑ i ∈ Finset.range (b.eval input args), e.cost input (Fin.cons i args))+4*b.eval input args+2

noncomputable def costBound {r : Nat} : Expr r → Polynomial Nat
  | .lit n => Polynomial.C (n+1)
  | .arg _ | .length => 5*Polynomial.X+4
  | .add a b => a.costBound+b.costBound
  | .mul a b => a.costBound+b.costBound+a.bound*(5*b.bound+5)+2*b.bound+2
  | .sub a b => a.costBound+b.costBound+2*b.bound+2*a.bound+3
  | .zero a => a.costBound+2*a.bound+5
  | .bit i => i.costBound+7*Polynomial.X+2*i.bound+10
  | .sum b e => b.costBound+b.bound*e.costBound.comp (Polynomial.X+b.bound)+4*b.bound+2

theorem cost_le_bound {r : Nat} (e : Expr r) (input : List Bool) (args : Fin r → Nat)
    (n : Nat) (hi : input.length ≤ n) (ha : ∀ i, args i ≤ n) : e.cost input args ≤ e.costBound.eval n := by
  induction e generalizing input n with
  | lit k => simp [cost,costBound]
  | arg i =>
    have hai := ha i
    simp only [cost,costBound,Polynomial.eval_add,Polynomial.eval_mul,Polynomial.eval_ofNat,
      Polynomial.eval_X]; omega
  | length => simp only [cost,costBound,Polynomial.eval_add,Polynomial.eval_mul,Polynomial.eval_ofNat,
      Polynomial.eval_X]; omega
  | add a b iha ihb =>
    simpa [cost,costBound] using Nat.add_le_add (iha input args n hi ha) (ihb input args n hi ha)
  | mul a b iha ihb =>
    have h1 := iha input args n hi ha
    have h2 := ihb input args n hi ha
    have h3 := a.eval_le_bound input args n hi ha
    have h4 := b.eval_le_bound input args n hi ha
    have hm := Nat.mul_le_mul h3 (Nat.add_le_add_right (Nat.mul_le_mul_left 5 h4) 5)
    simp only [cost,costBound,Polynomial.eval_add,Polynomial.eval_mul,Polynomial.eval_ofNat]
    omega
  | sub a b iha ihb =>
    have h1 := iha input args n hi ha
    have h2 := ihb input args n hi ha
    have h3 := a.eval_le_bound input args n hi ha
    have h4 := b.eval_le_bound input args n hi ha
    simp only [cost,costBound,Polynomial.eval_add,Polynomial.eval_mul,Polynomial.eval_ofNat]
    omega
  | zero a iha =>
    have h1 := iha input args n hi ha
    have h2 := a.eval_le_bound input args n hi ha
    simp only [cost,costBound,Polynomial.eval_add,Polynomial.eval_mul,Polynomial.eval_ofNat]
    omega
  | bit i ih =>
    have h1 := ih input args n hi ha
    have h2 := i.eval_le_bound input args n hi ha
    simp only [cost,costBound,Polynomial.eval_add,Polynomial.eval_mul,Polynomial.eval_ofNat,Polynomial.eval_X]
    omega
  | @sum r b e ihb ihe =>
    have hb := b.eval_le_bound input args n hi ha
    have hbc := ihb input args n hi ha
    have heach : ∀ i ∈ Finset.range (b.eval input args),
        e.cost input (Fin.cons i args) ≤ e.costBound.eval (n+b.bound.eval n) := by
      intro i hm
      have hsmall : i < b.eval input args := Finset.mem_range.mp hm
      apply ihe input (Fin.cons i args) (n+b.bound.eval n) (by omega)
      intro j
      refine Fin.cases ?_ (fun j => ?_) j
      · simpa using (show i ≤ n+b.bound.eval n by omega)
      · simpa using (ha j).trans (Nat.le_add_right n _)
    have hsum : (∑ i ∈ Finset.range (b.eval input args), e.cost input (Fin.cons i args)) ≤
        b.bound.eval n * e.costBound.eval (n+b.bound.eval n) := by
      calc
        _ ≤ ∑ _i ∈ Finset.range (b.eval input args), e.costBound.eval (n+b.bound.eval n) :=
          Finset.sum_le_sum heach
        _ = b.eval input args * e.costBound.eval (n+b.bound.eval n) := by simp
        _ ≤ _ := Nat.mul_le_mul_right _ hb
    simp only [cost,costBound,Polynomial.eval_add,Polynomial.eval_mul,Polynomial.eval_ofNat,
      Polynomial.eval_comp,Polynomial.eval_X]
    omega

end Expr
end BoundedExpr

end PhysProof.CookLevin
