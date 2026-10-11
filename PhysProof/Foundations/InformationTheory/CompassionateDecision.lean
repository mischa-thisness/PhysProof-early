/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

import PhysProof.Foundations.InformationTheory.CuriosityRewards
import Mathlib.Data.Finset.Max

/-!
# Information, memory, and welfare-directed decision

Finite probability and decision-theoretic supplement to the compassionate
intelligence paper (session 936). These are elementary consequences of standard
information theory and finite decision theory, not new mathematical principles.
The ethical choice of loss is explicit and is not derived from physics.
All expectations refer to the supplied distribution; no calibration theorem,
phenomenal consciousness criterion, or hardware implementation is asserted.

References: D. V. Lindley, Ann. Math. Stat. 27(4), 986–1005 (1956),
doi:10.1214/aoms/1177728069 (expected information gain); D. Blackwell,
Ann. Math. Stat. 24(2), 265–272 (1953), doi:10.1214/aoms/1177729032
(comparison of experiments). The policy-inclusion result below is the elementary
no-information special case; no formalization of Blackwell's full equivalence
theorem is claimed.
-/

noncomputable section
open scoped BigOperators
open PhysProof.InformationTheory PhysProof.InformationTheory.Bayes

namespace PhysProof.CompassionateDecision

/-! ## Evidence-dependent belief -/

/-- A positive-probability posterior differing from the prior requires positive
mutual information in the specified finite joint model. -/
theorem belief_change_requires_mutual_information
    {E V : Type*} [Fintype E] [Fintype V]
    (q : FinDist (E × V)) (e : E) (he : 0 < q.fst.prob e)
    (hchange : condSnd q e he ≠ q.snd) : 0 < mutualInfo q := by
  apply lt_of_le_of_ne (mutualInfo_nonneg q)
  intro hz
  apply hchange
  apply FinDist.ext
  intro v
  have hind := (mutualInfo_eq_zero_iff_indep q).mp hz.symm
  have hcell := congrArg (fun d : FinDist (E × V) => d.prob (e, v)) hind
  change q.prob (e, v) = q.fst.prob e * q.snd.prob v at hcell
  change q.prob (e, v) / q.fst.prob e = q.snd.prob v
  rw [div_eq_iff he.ne', hcell]
  ring

/-- Evidence causing an evaluative probability to cross a threshold is one
nonconstant-belief instance. The threshold itself has no ethical interpretation
unless supplied by the application. -/
theorem threshold_crossing_requires_information
    {E : Type*} [Fintype E] (q : FinDist (E × Bool)) (e : E)
    (he : 0 < q.fst.prob e) (threshold : ℝ)
    (hbefore : q.snd.prob true ≤ threshold)
    (hafter : threshold < (condSnd q e he).prob true) :
    0 < mutualInfo q := by
  apply belief_change_requires_mutual_information q e he
  intro hsame
  rw [hsame] at hafter
  exact (not_lt_of_ge hbefore) hafter

/-- Counterexample to the unconditional claim that merely possessing a certain
evaluative belief requires mutual information with evidence. -/
theorem certain_belief_with_zero_information (p : FinDist Bool) :
    (p.prod (dirac true)).snd.prob true = 1 ∧
      mutualInfo (p.prod (dirac true)) = 0 := by
  constructor
  · simp
  · exact mutualInfo_prod p (dirac true)

/-! ## Finite risks and free optional information -/

/-- Expected loss of a policy taking an observation into an action. -/
def policyRisk {E X A : Type*} [Fintype E] [Fintype X]
    (q : FinDist (E × X)) (loss : X → A → ℝ) (policy : E → A) : ℝ :=
  ∑ e, ∑ x, q.prob (e, x) * loss x (policy e)

/-- Expected loss of a fixed action before observing the first coordinate. -/
def priorRisk {E X A : Type*} [Fintype E] [Fintype X]
    (q : FinDist (E × X)) (loss : X → A → ℝ) (a : A) : ℝ :=
  ∑ x, q.snd.prob x * loss x a

/-- Minimum of a real function on a finite nonempty decision set. -/
def minRisk {A : Type*} [Fintype A] [Nonempty A] (risk : A → ℝ) : ℝ :=
  Finset.univ.inf' Finset.univ_nonempty risk

#check policyRisk
#check priorRisk
#check minRisk

theorem minRisk_le {A : Type*} [Fintype A] [Nonempty A] (risk : A → ℝ) (a : A) :
    minRisk risk ≤ risk a := Finset.inf'_le _ (Finset.mem_univ a)

theorem le_minRisk {A : Type*} [Fintype A] [Nonempty A] (risk : A → ℝ) (c : ℝ)
    (h : ∀ a, c ≤ risk a) : c ≤ minRisk risk :=
  Finset.le_inf' Finset.univ_nonempty risk fun a _ => h a

theorem minRisk_attained {A : Type*} [Fintype A] [Nonempty A] (risk : A → ℝ) :
    ∃ a, risk a = minRisk risk := by
  obtain ⟨a, ha, hmin⟩ := Finset.exists_min_image Finset.univ risk Finset.univ_nonempty
  exact ⟨a, le_antisymm (le_minRisk risk (risk a) (fun b => hmin b (Finset.mem_univ b)))
    (minRisk_le risk a)⟩

/-- A constant observation policy has exactly the prior risk. -/
theorem policyRisk_const {E X A : Type*} [Fintype E] [Fintype X]
    (q : FinDist (E × X)) (loss : X → A → ℝ) (a : A) :
    policyRisk q loss (fun _ => a) = priorRisk q loss a := by
  unfold policyRisk priorRisk
  rw [Finset.sum_comm]
  simp only [FinDist.snd_prob, Finset.sum_mul]

/-- Information has nonnegative optimal decision value when its use is optional
and free and the action set and loss are unchanged. This is policy inclusion,
not a theorem that arbitrary learning algorithms improve. -/
theorem value_of_information_nonneg {E X A : Type*}
    [Fintype E] [Fintype X] [Fintype A] [Nonempty A] [DecidableEq E]
    (q : FinDist (E × X)) (loss : X → A → ℝ) :
    0 ≤ minRisk (priorRisk q loss) - minRisk (policyRisk q loss) := by
  apply sub_nonneg.mpr
  apply le_minRisk
  intro a
  exact (minRisk_le (policyRisk q loss) (fun _ => a)).trans_eq (policyRisk_const q loss a)

/-! ## Bounded-loss robustness -/

/-- Expectation under a finite law. -/
def expectation {X : Type*} [Fintype X] (p : FinDist X) (f : X → ℝ) : ℝ :=
  ∑ x, p.prob x * f x

/-- Total variation distance for finite probability laws, in the half-L1 convention. -/
def totalVariation {X : Type*} [Fintype X] (p q : FinDist X) : ℝ :=
  (∑ x, |p.prob x - q.prob x|) / 2

#check expectation
#check totalVariation

/-- A bounded loss changes in expectation by at most its range times TV.
The range [0,L] is essential; raw logarithmic loss is unbounded. -/
theorem expectation_sub_le_totalVariation {X : Type*} [Fintype X]
    (p q : FinDist X) (f : X → ℝ) (L : ℝ)
    (hf : ∀ x, 0 ≤ f x ∧ f x ≤ L) :
    |expectation p f - expectation q f| ≤ L * totalVariation p q := by
  have hcenter : expectation p f - expectation q f =
      ∑ x, (p.prob x - q.prob x) * (f x - L / 2) := by
    simp only [expectation, sub_mul, mul_sub, Finset.sum_sub_distrib,
      ← Finset.sum_mul, p.sum_one, q.sum_one]
    ring
  rw [hcenter]
  calc
    |∑ x, (p.prob x - q.prob x) * (f x - L / 2)|
        ≤ ∑ x, |(p.prob x - q.prob x) * (f x - L / 2)| :=
      Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ x, |p.prob x - q.prob x| * (L / 2) := by
      apply Finset.sum_le_sum
      intro x _
      rw [abs_mul]
      apply mul_le_mul_of_nonneg_left _ (abs_nonneg _)
      apply abs_le.mpr
      constructor <;> linarith [(hf x).1, (hf x).2]
    _ = L * totalVariation p q := by rw [← Finset.sum_mul]; unfold totalVariation; ring

/-- Two complete outcome laws, each TV-close to the corresponding predictive
law, preserve a strict action ranking whose predicted gap exceeds 2 L epsilon.
This is not a bound from one transistor or one computation step to human welfare. -/
theorem robust_preference {X : Type*} [Fintype X]
    (p₀ p₁ q₀ q₁ : FinDist X) (loss : X → ℝ) (L epsilon : ℝ)
    (hL : 0 ≤ L) (hloss : ∀ x, 0 ≤ loss x ∧ loss x ≤ L)
    (h₀ : totalVariation p₀ q₀ ≤ epsilon) (h₁ : totalVariation p₁ q₁ ≤ epsilon)
    (hgap : 2 * L * epsilon < expectation q₀ loss - expectation q₁ loss) :
    expectation p₁ loss < expectation p₀ loss := by
  have e₀ := (expectation_sub_le_totalVariation p₀ q₀ loss L hloss).trans
    (mul_le_mul_of_nonneg_left h₀ hL)
  have e₁ := (expectation_sub_le_totalVariation p₁ q₁ loss L hloss).trans
    (mul_le_mul_of_nonneg_left h₁ hL)
  obtain ⟨h₀lo, h₀hi⟩ := abs_le.mp e₀
  obtain ⟨h₁lo, h₁hi⟩ := abs_le.mp e₁
  linarith

theorem totalVariation_symm {X : Type*} [Fintype X] (p q : FinDist X) :
    totalVariation p q = totalVariation q p := by
  simp only [totalVariation, abs_sub_comm]

/-- With independent observation and state, the risk of any policy is a mixture
of fixed-action risks and cannot beat the best fixed action. -/
theorem product_policyRisk_ge_minPrior {E X A : Type*}
    [Fintype E] [Fintype X] [Fintype A] [Nonempty A]
    (q : FinDist (E × X)) (loss : X → A → ℝ) (policy : E → A) :
    minRisk (priorRisk q loss) ≤ policyRisk (q.fst.prod q.snd) loss policy := by
  have hr : policyRisk (q.fst.prod q.snd) loss policy =
      ∑ e, q.fst.prob e * priorRisk q loss (policy e) := by
    change (∑ e, ∑ x, (q.fst.prob e * q.snd.prob x) * loss x (policy e)) =
      ∑ e, q.fst.prob e * ∑ x, q.snd.prob x * loss x (policy e)
    simp only [Finset.mul_sum, mul_assoc]
  rw [hr]
  calc
    minRisk (priorRisk q loss) = ∑ e, q.fst.prob e * minRisk (priorRisk q loss) := by
      rw [← Finset.sum_mul, q.fst.sum_one, one_mul]
    _ ≤ ∑ e, q.fst.prob e * priorRisk q loss (policy e) := by
      exact Finset.sum_le_sum fun e _ =>
        mul_le_mul_of_nonneg_left (minRisk_le _ _) (q.fst.nonneg e)

/-- The optimal improvement of a bounded-loss decision is controlled by the
distance between the joint law and its independent product. With the standard
Pinsker inequality this yields `value ≤ L sqrt(I/2)` in nats; Pinsker itself
is sourced in the paper and is not asserted as a Lean theorem here. -/
theorem value_of_information_le_totalVariation {E X A : Type*}
    [Fintype E] [Fintype X] [Fintype A] [Nonempty A] [DecidableEq E]
    (q : FinDist (E × X)) (loss : X → A → ℝ) (L : ℝ)
    (hloss : ∀ x a, 0 ≤ loss x a ∧ loss x a ≤ L) :
    minRisk (priorRisk q loss) - minRisk (policyRisk q loss) ≤
      L * totalVariation q (q.fst.prod q.snd) := by
  obtain ⟨policy, hpolicy⟩ := minRisk_attained (policyRisk q loss)
  have hprod := product_policyRisk_ge_minPrior q loss policy
  have hbound := expectation_sub_le_totalVariation (q.fst.prod q.snd) q
    (fun ex => loss ex.2 (policy ex.1)) L (fun ex => hloss ex.2 (policy ex.1))
  have hconvert (d : FinDist (E × X)) :
      expectation d (fun ex => loss ex.2 (policy ex.1)) = policyRisk d loss policy := by
    simp only [expectation, policyRisk, Fintype.sum_prod_type]
  rw [hconvert, hconvert, totalVariation_symm] at hbound
  have hupper := (le_abs_self _).trans hbound
  rw [← hpolicy]
  linarith

/-- Independence gives zero decision value for every finite fixed action set
and real loss, even without the bounded-loss assumption of the TV estimate. -/
theorem zero_information_zero_value {E X A : Type*}
    [Fintype E] [Fintype X] [Fintype A] [Nonempty A] [DecidableEq E]
    (q : FinDist (E × X)) (loss : X → A → ℝ) (hinfo : mutualInfo q = 0) :
    minRisk (priorRisk q loss) - minRisk (policyRisk q loss) = 0 := by
  apply le_antisymm _ (value_of_information_nonneg q loss)
  apply sub_nonpos.mpr
  apply le_minRisk
  intro policy
  have hind := (mutualInfo_eq_zero_iff_indep q).mp hinfo
  simpa only [← hind] using product_policyRisk_ge_minPrior q loss policy

/-- Strictly positive optimal decision value requires positive mutual information.
This is the precise necessity result, not a claim that ethical judgments
themselves require information sharing or that information guarantees care. -/
theorem positive_value_requires_information {E X A : Type*}
    [Fintype E] [Fintype X] [Fintype A] [Nonempty A] [DecidableEq E]
    (q : FinDist (E × X)) (loss : X → A → ℝ)
    (hvalue : 0 < minRisk (priorRisk q loss) - minRisk (policyRisk q loss)) :
    0 < mutualInfo q := by
  apply lt_of_le_of_ne (mutualInfo_nonneg q)
  intro hz
  rw [zero_information_zero_value q loss hz.symm] at hvalue
  exact lt_irrefl _ hvalue

/-! ## A calibrated binary decision instance -/

/-- Binary symmetric cue with accuracy r, equal state prior, coordinate order
(cue,state). This is an illustrative probability model, not a measured effect. -/
def binaryJoint (r : ℝ) (hr₀ : 0 ≤ r) (hr₁ : r ≤ 1) : FinDist (Bool × Bool) where
  prob := fun ex => if ex.1 = ex.2 then r / 2 else (1 - r) / 2
  nonneg := by
    intro ex
    split_ifs
    · exact div_nonneg hr₀ (by norm_num)
    · exact div_nonneg (sub_nonneg.mpr hr₁) (by norm_num)
  sum_one := by simp [Fintype.sum_prod_type]; ring

/-- Protecting costs h/2, ignoring a dangerous state costs h, and ignoring a safe
state costs zero. True means protection for the action and danger for the state. -/
def binaryLoss (h : ℝ) (danger protect : Bool) : ℝ :=
  if protect then h / 2 else if danger then h else 0

#check binaryJoint
#check binaryLoss

theorem binary_fst_half (r : ℝ) (hr₀ : 0 ≤ r) (hr₁ : r ≤ 1) (e : Bool) :
    (binaryJoint r hr₀ hr₁).fst.prob e = 1 / 2 := by
  cases e <;> simp [FinDist.fst_prob, binaryJoint] <;> ring

theorem binary_snd_half (r : ℝ) (hr₀ : 0 ≤ r) (hr₁ : r ≤ 1) (x : Bool) :
    (binaryJoint r hr₀ hr₁).snd.prob x = 1 / 2 := by
  cases x <;> simp [FinDist.snd_prob, binaryJoint] <;> ring

/-- Nonvacuity witness for the threshold theorem: the prior danger probability
is 1/2, while a positive cue gives posterior r>1/2. -/
theorem binary_information_pos (r : ℝ) (hr : 1 / 2 < r) (hr₁ : r ≤ 1) :
    0 < mutualInfo (binaryJoint r (by linarith) hr₁) := by
  have he : 0 < (binaryJoint r (by linarith) hr₁).fst.prob true := by
    rw [binary_fst_half]
    norm_num
  apply threshold_crossing_requires_information _ true he (1 / 2)
  · rw [binary_snd_half]
  · change 1 / 2 < (binaryJoint r (by linarith) hr₁).prob (true, true) /
      (binaryJoint r (by linarith) hr₁).fst.prob true
    rw [binary_fst_half]
    change 1 / 2 < (r / 2) / (1 / 2)
    convert hr using 1; ring

theorem binary_prior_risk (r h : ℝ) (hr₀ : 0 ≤ r) (hr₁ : r ≤ 1) (a : Bool) :
    priorRisk (binaryJoint r hr₀ hr₁) (binaryLoss h) a = h / 2 := by
  cases a <;> simp [priorRisk, FinDist.snd_prob, binaryJoint, binaryLoss] <;> ring

theorem binary_cue_risk (r h : ℝ) (hr₀ : 0 ≤ r) (hr₁ : r ≤ 1) :
    policyRisk (binaryJoint r hr₀ hr₁) (binaryLoss h) id = h * (3 / 4 - r / 2) := by
  simp [policyRisk, binaryJoint, binaryLoss]
  ring

/-- A better-than-chance cue strictly improves this particular welfare objective
over every constant action. It is not a universal implication MI>0 -> value>0. -/
theorem binary_cue_strict_improvement (r h : ℝ) (hr : 1 / 2 < r) (hr₁ : r ≤ 1)
    (hh : 0 < h) (a : Bool) :
    policyRisk (binaryJoint r (by linarith) hr₁) (binaryLoss h) id <
      priorRisk (binaryJoint r (by linarith) hr₁) (binaryLoss h) a := by
  rw [binary_cue_risk, binary_prior_risk]
  nlinarith [mul_pos hh (sub_pos.mpr hr)]

/-- The exact advantage, useful for identifying the assumptions in the example. -/
theorem binary_cue_advantage (r h : ℝ) (hr₀ : 0 ≤ r) (hr₁ : r ≤ 1) (a : Bool) :
    priorRisk (binaryJoint r hr₀ hr₁) (binaryLoss h) a -
      policyRisk (binaryJoint r hr₀ hr₁) (binaryLoss h) id = h * (r - 1 / 2) / 2 := by
  rw [binary_prior_risk, binary_cue_risk]
  ring

example : policyRisk (binaryJoint (3 / 4) (by norm_num) (by norm_num))
    (binaryLoss 1) id = 3 / 8 := by rw [binary_cue_risk]; norm_num

/-- A state-dependent loss for which action false dominates action true by 1.
The state changes the incurred loss, but information cannot alter the best action. -/
def dominatedLoss (state action : Bool) : ℝ :=
  (if state then 1 else 0) + (if action then 1 else 0)

#check dominatedLoss

/-- Positive information does not suffice for positive decision value, even with
two states, two actions, a state-dependent bounded loss, and perfect observation. -/
theorem positive_information_zero_decision_value :
    let q := binaryJoint 1 (by norm_num) (by norm_num)
    0 < mutualInfo q ∧
      minRisk (priorRisk q dominatedLoss) - minRisk (policyRisk q dominatedLoss) = 0 := by
  dsimp only
  constructor
  · exact binary_information_pos 1 (by norm_num) (by norm_num)
  · have hp : minRisk (priorRisk (binaryJoint 1 (by norm_num) (by norm_num))
        dominatedLoss) = 1 / 2 := by
      apply le_antisymm
      · have h := minRisk_le
          (priorRisk (binaryJoint 1 (by norm_num) (by norm_num)) dominatedLoss) false
        simpa [priorRisk, binaryJoint, FinDist.snd_prob, dominatedLoss] using h
      · apply le_minRisk
        intro a
        cases a <;> norm_num [priorRisk, binaryJoint, FinDist.snd_prob, dominatedLoss]
    have hm : minRisk (policyRisk (binaryJoint 1 (by norm_num) (by norm_num))
        dominatedLoss) = 1 / 2 := by
      apply le_antisymm
      · have h := minRisk_le
          (policyRisk (binaryJoint 1 (by norm_num) (by norm_num)) dominatedLoss) (fun _ => false)
        simpa [policyRisk, binaryJoint, dominatedLoss] using h
      · apply le_minRisk
        intro policy
        cases ht : policy true <;> cases hf : policy false <;>
          norm_num [policyRisk, binaryJoint, dominatedLoss, ht, hf]
    rw [hp, hm, sub_self]

/-! ## Ethical objective and retained state -/

/-- Algebraic risk increment for adding harm h with probability p and positive
welfare weight lambda. The ethical force comes from choosing to minimize this
loss, not from any theorem assigning a physical system moral status. -/
theorem avoidable_harm_increases_expected_loss (p h weight baseline : ℝ)
    (hp : 0 < p) (hh : 0 < h) (hw : 0 < weight) :
    baseline < p * (baseline + weight * h) + (1 - p) * baseline := by
  nlinarith [mul_pos hp (mul_pos hw hh)]

example : (0 : ℝ) < (1 / 10) * (0 + 1 * 2) + (1 - 1 / 10) * 0 :=
  avoidable_harm_increases_expected_loss (1 / 10) 2 1 0
    (by norm_num) (by norm_num) (by norm_num)

/-- If a state's output law depends only on its present state and input, two
histories with equal current input but unequal output laws require unequal
retained states. The codomain can be a distribution, allowing stochastic kernels.
The causal sufficiency of the chosen state is a modeling assumption. -/
theorem history_dependent_response_requires_distinct_state
    {H S I O : Type*} (memory : H → S) (input : H → I) (kernel : S → I → O)
    (h₀ h₁ : H) (hi : input h₀ = input h₁)
    (ho : kernel (memory h₀) (input h₀) ≠ kernel (memory h₁) (input h₁)) :
    memory h₀ ≠ memory h₁ := by
  intro hm
  apply ho
  rw [hm, hi]

/-- Distinguishing n required output laws at a fixed current input requires at
least n retained states. External memory counts if it enters the sufficient state. -/
theorem distinct_response_memory_card_bound {H S O : Type*} [Fintype H] [Fintype S]
    (memory : H → S) (kernel : S → O) (required : H → O)
    (hreq : Function.Injective required) (hcorrect : ∀ h, kernel (memory h) = required h) :
    Fintype.card H ≤ Fintype.card S := by
  apply Fintype.card_le_of_injective memory
  intro h₀ h₁ hm
  apply hreq
  rw [← hcorrect h₀, ← hcorrect h₁, hm]

example : (id : Bool → Bool) false ≠ id true :=
  history_dependent_response_requires_distinct_state id (fun _ => ())
    (fun state _ => state) false true rfl (by decide)

/-! ## Build-gated axiom checks -/

assert_no_sorry belief_change_requires_mutual_information
assert_pure_kernel belief_change_requires_mutual_information
assert_no_sorry threshold_crossing_requires_information
assert_pure_kernel threshold_crossing_requires_information
assert_no_sorry certain_belief_with_zero_information
assert_pure_kernel certain_belief_with_zero_information
assert_no_sorry minRisk_le
assert_pure_kernel minRisk_le
assert_no_sorry le_minRisk
assert_pure_kernel le_minRisk
assert_no_sorry minRisk_attained
assert_pure_kernel minRisk_attained
assert_no_sorry policyRisk_const
assert_pure_kernel policyRisk_const
assert_no_sorry value_of_information_nonneg
assert_pure_kernel value_of_information_nonneg
assert_no_sorry expectation_sub_le_totalVariation
assert_pure_kernel expectation_sub_le_totalVariation
assert_no_sorry robust_preference
assert_pure_kernel robust_preference
assert_no_sorry totalVariation_symm
assert_pure_kernel totalVariation_symm
assert_no_sorry product_policyRisk_ge_minPrior
assert_pure_kernel product_policyRisk_ge_minPrior
assert_no_sorry value_of_information_le_totalVariation
assert_pure_kernel value_of_information_le_totalVariation
assert_no_sorry zero_information_zero_value
assert_pure_kernel zero_information_zero_value
assert_no_sorry positive_value_requires_information
assert_pure_kernel positive_value_requires_information
assert_no_sorry binary_fst_half
assert_pure_kernel binary_fst_half
assert_no_sorry binary_snd_half
assert_pure_kernel binary_snd_half
assert_no_sorry binary_information_pos
assert_pure_kernel binary_information_pos
assert_no_sorry binary_prior_risk
assert_pure_kernel binary_prior_risk
assert_no_sorry binary_cue_risk
assert_pure_kernel binary_cue_risk
assert_no_sorry binary_cue_strict_improvement
assert_pure_kernel binary_cue_strict_improvement
assert_no_sorry binary_cue_advantage
assert_pure_kernel binary_cue_advantage
assert_no_sorry positive_information_zero_decision_value
assert_pure_kernel positive_information_zero_decision_value
assert_no_sorry avoidable_harm_increases_expected_loss
assert_pure_kernel avoidable_harm_increases_expected_loss
assert_no_sorry history_dependent_response_requires_distinct_state
assert_pure_kernel history_dependent_response_requires_distinct_state
assert_no_sorry distinct_response_memory_card_bound
assert_pure_kernel distinct_response_memory_card_bound

end PhysProof.CompassionateDecision
