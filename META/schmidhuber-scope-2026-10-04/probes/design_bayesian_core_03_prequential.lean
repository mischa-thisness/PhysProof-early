import PhysProof.Foundations.InformationTheory.JointDistribution
import Mathlib.Analysis.Convex.SpecificFunctions.Basic

/-! Designer scoping file 3, lens "bayesian_core" (2026-10-04).  NOT library code.

Shannon instantiation of the telescoping instrument.
Data string `x : ℕ → α`, a learner is a sequence of per-symbol models
`q : ℕ → FinDist α` (`q s` = model held after `s` observations),
`codeLen q x s t` = log-loss code length of the first `t` symbols under `q s`.
Schmidhuber's eq.-(5) reward at step `t+1` is
`codeLen q x t (t+1) - codeLen q x (t+1) (t+1)`.
-/

namespace PhysProof.InformationTheory

open Real Finset
open scoped BigOperators

variable {α : Type*} [Fintype α] [DecidableEq α]

/-- Number of occurrences of `a` among the first `n` data points. -/
def symCount (x : ℕ → α) (n : ℕ) (a : α) : ℕ :=
  ((range n).filter (fun i => x i = a)).card

lemma sum_symCount (x : ℕ → α) (n : ℕ) : ∑ a, symCount x n a = n := by
  unfold symCount
  have h := Finset.card_eq_sum_card_fiberwise (s := range n)
    (t := (Finset.univ : Finset α)) (f := x) (fun i _ => Finset.mem_univ _)
  rw [← h, card_range]

/-- Empirical distribution (type) of the first `n` data points. -/
noncomputable def empirical (x : ℕ → α) (n : ℕ) (hn : 0 < n) : FinDist α where
  prob := fun a => (symCount x n a : ℝ) / n
  nonneg := fun a => by positivity
  sum_one := by
    rw [← Finset.sum_div]
    have h : (∑ a, (symCount x n a : ℝ)) = n := by exact_mod_cast sum_symCount x n
    rw [h]
    exact div_self (by exact_mod_cast hn.ne')

/-- Regroup a sum along the data by symbol. -/
lemma sum_range_comp (x : ℕ → α) (n : ℕ) (g : α → ℝ) :
    ∑ i ∈ range n, g (x i) = ∑ a, (symCount x n a : ℝ) * g a := by
  rw [← Finset.sum_fiberwise_of_maps_to (s := range n) (t := Finset.univ) (g := x)
    (fun i _ => Finset.mem_univ _) (fun i => g (x i))]
  refine Finset.sum_congr rfl fun a _ => ?_
  have hc : ∀ i ∈ (range n).filter (fun i => x i = a), g (x i) = g a :=
    fun i hi => by rw [(Finset.mem_filter.mp hi).2]
  rw [Finset.sum_congr rfl hc, Finset.sum_const, nsmul_eq_mul]
  rfl

/-- Log-loss of a static model on the first `n` symbols is `n` times its
    cross-entropy against the empirical distribution (method of types). -/
theorem staticLoss_eq (r : FinDist α) (x : ℕ → α) (n : ℕ) (hn : 0 < n) :
    ∑ i ∈ range n, infoContent r (x i) = n * crossEntropy (empirical x n hn) r := by
  have hn' : (n : ℝ) ≠ 0 := by exact_mod_cast hn.ne'
  rw [sum_range_comp x n (fun a => infoContent r a)]
  unfold crossEntropy
  rw [mul_neg, Finset.mul_sum, ← Finset.sum_neg_distrib]
  refine Finset.sum_congr rfl fun a _ => ?_
  show (symCount x n a : ℝ) * (- Real.log (r.prob a))
      = -((n : ℝ) * ((symCount x n a : ℝ) / n * Real.log (r.prob a)))
  field_simp

/-- Code length of the first `t` symbols under the model held at step `s`. -/
noncomputable def codeLen (q : ℕ → FinDist α) (x : ℕ → α) (s t : ℕ) : ℝ :=
  ∑ i ∈ range t, infoContent (q s) (x i)

/-- Schmidhuber eq.-(5) reward at step `t+1` (old vs new model, same history). -/
noncomputable def stepReward (q : ℕ → FinDist α) (x : ℕ → α) (t : ℕ) : ℝ :=
  codeLen q x t (t + 1) - codeLen q x (t + 1) (t + 1)

/-- Gibbs decomposition under absolute continuity only. -/
theorem crossEntropy_eq_H_add_kl_of_ac (p q : FinDist α)
    (hac : ∀ i, q.prob i = 0 → p.prob i = 0) :
    crossEntropy p q = H p + klDivD p q := by
  have hterm : ∀ i ∈ (Finset.univ : Finset α),
      - (p.prob i * Real.log (q.prob i))
        = Real.negMulLog (p.prob i) + p.prob i * Real.log (p.prob i / q.prob i) := by
    intro i _
    rcases (p.nonneg i).eq_or_lt with hpi | hpi
    · rw [← hpi]; simp [Real.negMulLog]
    · have hpne : p.prob i ≠ 0 := hpi.ne'
      have hqne : q.prob i ≠ 0 := fun h0 => hpne (hac i h0)
      rw [Real.negMulLog, Real.log_div hpne hqne]; ring
  unfold crossEntropy H klDivD
  rw [← Finset.sum_add_distrib, ← Finset.sum_neg_distrib]
  exact Finset.sum_congr rfl hterm

/-- **Step reward = history length × drop in cross-entropy to the empirical law.** -/
theorem stepReward_eq_crossEntropy_drop (q : ℕ → FinDist α) (x : ℕ → α) (t : ℕ) :
    stepReward q x t
      = (t + 1 : ℝ) * (crossEntropy (empirical x (t + 1) t.succ_pos) (q t)
          - crossEntropy (empirical x (t + 1) t.succ_pos) (q (t + 1))) := by
  unfold stepReward codeLen
  rw [staticLoss_eq (q t) x (t + 1) t.succ_pos,
    staticLoss_eq (q (t + 1)) x (t + 1) t.succ_pos]
  push_cast
  ring

/-- **S4.2 = (history length) × S4.3-style KL drop**: the eq.-(5) reward is
    `(t+1)` times the reduction of KL divergence from the empirical law of the
    history, for full-support models. -/
theorem stepReward_eq_kl_drop (q : ℕ → FinDist α) (x : ℕ → α) (t : ℕ)
    (h0 : ∀ i, 0 < (q t).prob i) (h1 : ∀ i, 0 < (q (t + 1)).prob i) :
    stepReward q x t
      = (t + 1 : ℝ) * (klDivD (empirical x (t + 1) t.succ_pos) (q t)
          - klDivD (empirical x (t + 1) t.succ_pos) (q (t + 1))) := by
  rw [stepReward_eq_crossEntropy_drop,
    crossEntropy_eq_H_add_kl _ _ h0, crossEntropy_eq_H_add_kl _ _ h1]
  ring

/-- **Maximum-likelihood learner** (new model = empirical law of the history):
    the reward is `(t+1) · KL(p̂_{t+1} ‖ q_t)`, the Storck-Hochreiter-Schmidhuber
    1995 quantity scaled by the history length.  Needs only that the old model
    did not call any observed symbol impossible. -/
theorem stepReward_ml (q : ℕ → FinDist α) (x : ℕ → α) (t : ℕ)
    (hml : q (t + 1) = empirical x (t + 1) t.succ_pos)
    (hac : ∀ i, (q t).prob i = 0 → (empirical x (t + 1) t.succ_pos).prob i = 0) :
    stepReward q x t = (t + 1 : ℝ) * klDivD (empirical x (t + 1) t.succ_pos) (q t) ∧
    0 ≤ stepReward q x t := by
  have hEq : stepReward q x t
      = (t + 1 : ℝ) * klDivD (empirical x (t + 1) t.succ_pos) (q t) := by
    rw [stepReward_eq_crossEntropy_drop, hml, crossEntropy_self',
      crossEntropy_eq_H_add_kl_of_ac _ _ hac]
    ring
  refine ⟨hEq, ?_⟩
  rw [hEq]
  exact mul_nonneg (by positivity) (klDivD_nonneg_of_absolutelyContinuous _ _ hac)

/-- **Cumulative reward = online log-loss − final-model log-loss on the same data.** -/
theorem total_reward_eq (q : ℕ → FinDist α) (x : ℕ → α) (n : ℕ) :
    ∑ t ∈ range n, stepReward q x t
      = ∑ t ∈ range n, infoContent (q t) (x t) - codeLen q x n n := by
  induction n with
  | zero => simp [codeLen]
  | succ n ih =>
    have h : codeLen q x n (n + 1) = codeLen q x n n + infoContent (q n) (x n) := by
      unfold codeLen; rw [sum_range_succ]
    rw [sum_range_succ, ih, sum_range_succ]
    unfold stepReward
    rw [h]; ring

/-- **Cumulative reward ≤ regret against the best static code in hindsight.** -/
theorem total_reward_le_static_regret (q : ℕ → FinDist α) (x : ℕ → α) (n : ℕ)
    (hn : 0 < n) (hfull : ∀ i, 0 < (q n).prob i) :
    ∑ t ∈ range n, stepReward q x t
      ≤ ∑ t ∈ range n, infoContent (q t) (x t) - n * H (empirical x n hn) := by
  rw [total_reward_eq]
  have h1 : codeLen q x n n = n * crossEntropy (empirical x n hn) (q n) :=
    staticLoss_eq (q n) x n hn
  have h2 : H (empirical x n hn) ≤ crossEntropy (empirical x n hn) (q n) :=
    gibbs_inequality _ _ hfull
  have h3 : (n : ℝ) * H (empirical x n hn)
      ≤ n * crossEntropy (empirical x n hn) (q n) :=
    mul_le_mul_of_nonneg_left h2 (by positivity)
  rw [h1]; linarith

/-- Equality holds exactly when the learner ends at the empirical law. -/
theorem total_reward_eq_static_regret_iff (q : ℕ → FinDist α) (x : ℕ → α) (n : ℕ)
    (hn : 0 < n) (hfull : ∀ i, 0 < (q n).prob i) :
    ∑ t ∈ range n, stepReward q x t
      = ∑ t ∈ range n, infoContent (q t) (x t) - n * H (empirical x n hn)
    ↔ empirical x n hn = q n := by
  rw [total_reward_eq]
  have h1 : codeLen q x n n = n * crossEntropy (empirical x n hn) (q n) :=
    staticLoss_eq (q n) x n hn
  have hn' : (0 : ℝ) < n := by exact_mod_cast hn
  rw [h1, ← crossEntropy_eq_H_iff _ _ hfull]
  constructor
  · intro h
    have : (n : ℝ) * crossEntropy (empirical x n hn) (q n)
        = n * H (empirical x n hn) := by linarith
    exact mul_left_cancel₀ hn'.ne' this
  · intro h; rw [h]

/-- **Same data, same final model: the worse online predictor earns more.** -/
theorem total_reward_sub_of_same_final (q q' : ℕ → FinDist α) (x : ℕ → α) (n : ℕ)
    (hfinal : q n = q' n) :
    ∑ t ∈ range n, stepReward q x t - ∑ t ∈ range n, stepReward q' x t
      = ∑ t ∈ range n, infoContent (q t) (x t)
        - ∑ t ∈ range n, infoContent (q' t) (x t) := by
  rw [total_reward_eq, total_reward_eq]
  have : codeLen q x n n = codeLen q' x n n := by unfold codeLen; rw [hfinal]
  rw [this]; ring

/-- A learner that never changes earns nothing, whatever its error. -/
theorem stepReward_of_no_update (q : ℕ → FinDist α) (x : ℕ → α) (t : ℕ)
    (h : q (t + 1) = q t) : stepReward q x t = 0 := by
  unfold stepReward codeLen; rw [h, sub_self]

/-- **Lifetime curiosity ≤ model cost + n × misfit** (hypothesis form): if the
    learner's online loss is within `c` of a reference model `r`, its cumulative
    reward is at most `c + n · KL(empirical ‖ r)`. -/
theorem total_reward_le_cost_add_misfit (q : ℕ → FinDist α) (x : ℕ → α) (n : ℕ)
    (hn : 0 < n) (r : FinDist α) (c : ℝ)
    (hr : ∀ i, 0 < r.prob i) (hfull : ∀ i, 0 < (q n).prob i)
    (honline : ∑ t ∈ range n, infoContent (q t) (x t)
        ≤ ∑ t ∈ range n, infoContent r (x t) + c) :
    ∑ t ∈ range n, stepReward q x t ≤ c + n * klDivD (empirical x n hn) r := by
  have h := total_reward_le_static_regret q x n hn hfull
  have hs : ∑ t ∈ range n, infoContent r (x t)
      = n * crossEntropy (empirical x n hn) r := staticLoss_eq r x n hn
  rw [crossEntropy_eq_H_add_kl _ _ hr] at hs
  nlinarith [h, hs, honline]

/-! ### Finite dominance (real, not a structure field) -/

variable {X Θ : Type*} [Fintype X] [Fintype Θ]

/-- The Bayes mixture as a distribution on observations. -/
noncomputable def mixture (w : FinDist Θ) (K : Θ → FinDist X) : FinDist X where
  prob := fun x => ∑ θ, w.prob θ * (K θ).prob x
  nonneg := fun x => Finset.sum_nonneg fun θ _ => mul_nonneg (w.nonneg _) ((K θ).nonneg _)
  sum_one := by
    rw [Finset.sum_comm]
    have : ∀ θ ∈ (Finset.univ : Finset Θ),
        ∑ x, w.prob θ * (K θ).prob x = w.prob θ := by
      intro θ _
      rw [← Finset.mul_sum, (K θ).sum_one, mul_one]
    rw [Finset.sum_congr rfl this]
    exact w.sum_one

/-- Dominance: the mixture never assigns less than `w θ` times hypothesis `θ`. -/
theorem mixture_dominates (w : FinDist Θ) (K : Θ → FinDist X) (θ : Θ) (x : X) :
    w.prob θ * (K θ).prob x ≤ (mixture w K).prob x :=
  Finset.single_le_sum (f := fun θ' => w.prob θ' * (K θ').prob x)
    (fun θ' _ => mul_nonneg (w.nonneg _) ((K θ').nonneg _)) (Finset.mem_univ θ)

/-- Pointwise regret: on every outcome the mixture code is at most
    `log (1 / w θ)` nats longer than hypothesis `θ`'s own code. -/
theorem mixture_pointwise_regret (w : FinDist Θ) (K : Θ → FinDist X) (θ : Θ) (x : X)
    (hw : 0 < w.prob θ) (hx : 0 < (K θ).prob x) :
    infoContent (mixture w K) x ≤ infoContent (K θ) x - Real.log (w.prob θ) := by
  unfold infoContent
  have hdom := mixture_dominates w K θ x
  have hpos : 0 < w.prob θ * (K θ).prob x := mul_pos hw hx
  have hlog := Real.log_le_log hpos hdom
  rw [Real.log_mul hw.ne' hx.ne'] at hlog
  linarith

/-- **Expected regret of a Bayes mixture ≤ log (1 / prior weight of the truth).**
    No support hypothesis on the likelihoods. -/
theorem klDivD_mixture_le (w : FinDist Θ) (K : Θ → FinDist X) (θ : Θ)
    (hw : 0 < w.prob θ) :
    klDivD (K θ) (mixture w K) ≤ - Real.log (w.prob θ) := by
  unfold klDivD
  have hterm : ∀ x ∈ (Finset.univ : Finset X),
      (K θ).prob x * Real.log ((K θ).prob x / (mixture w K).prob x)
        ≤ (K θ).prob x * (- Real.log (w.prob θ)) := by
    intro x _
    rcases ((K θ).nonneg x).eq_or_lt with h0 | hx
    · rw [← h0]; simp
    · have hdom := mixture_dominates w K θ x
      have hmpos : 0 < (mixture w K).prob x := lt_of_lt_of_le (mul_pos hw hx) hdom
      refine mul_le_mul_of_nonneg_left ?_ hx.le
      rw [Real.log_div hx.ne' hmpos.ne']
      have hlog := Real.log_le_log (mul_pos hw hx) hdom
      rw [Real.log_mul hw.ne' hx.ne'] at hlog
      linarith
  calc ∑ x, (K θ).prob x * Real.log ((K θ).prob x / (mixture w K).prob x)
      ≤ ∑ x, (K θ).prob x * (- Real.log (w.prob θ)) := Finset.sum_le_sum hterm
    _ = - Real.log (w.prob θ) := by rw [← Finset.sum_mul, (K θ).sum_one, one_mul]

/-! ### The Bayes plug-in learner over a finite class of i.i.d. models:
    the hypothesis of `total_reward_le_cost_add_misfit` is a theorem. -/

/-- Likelihood of the first `n` data points under i.i.d. hypothesis `θ`. -/
noncomputable def lik (k : Θ → FinDist α) (x : ℕ → α) (θ : Θ) (n : ℕ) : ℝ :=
  ∏ i ∈ range n, (k θ).prob (x i)

/-- Mixture evidence of the first `n` data points. -/
noncomputable def seqEvidence (w : FinDist Θ) (k : Θ → FinDist α) (x : ℕ → α) (n : ℕ) : ℝ :=
  ∑ θ, w.prob θ * lik k x θ n

omit [DecidableEq α] in
lemma lik_nonneg (k : Θ → FinDist α) (x : ℕ → α) (θ : Θ) (n : ℕ) : 0 ≤ lik k x θ n :=
  Finset.prod_nonneg fun i _ => (k θ).nonneg _

omit [DecidableEq α] in
lemma lik_pos (k : Θ → FinDist α) (x : ℕ → α) (θ : Θ) (n : ℕ)
    (hk : ∀ a, 0 < (k θ).prob a) : 0 < lik k x θ n :=
  Finset.prod_pos fun i _ => hk _

omit [DecidableEq α] in
lemma seqEvidence_ge (w : FinDist Θ) (k : Θ → FinDist α) (x : ℕ → α) (θ : Θ) (n : ℕ) :
    w.prob θ * lik k x θ n ≤ seqEvidence w k x n :=
  Finset.single_le_sum (f := fun θ' => w.prob θ' * lik k x θ' n)
    (fun θ' _ => mul_nonneg (w.nonneg _) (lik_nonneg k x θ' n)) (Finset.mem_univ θ)

omit [DecidableEq α] in
lemma seqEvidence_pos (w : FinDist Θ) (k : Θ → FinDist α) (x : ℕ → α) (θ : Θ) (n : ℕ)
    (hw : 0 < w.prob θ) (hk : ∀ a, 0 < (k θ).prob a) : 0 < seqEvidence w k x n :=
  lt_of_lt_of_le (mul_pos hw (lik_pos k x θ n hk)) (seqEvidence_ge w k x θ n)

omit [DecidableEq α] in
lemma seqEvidence_zero (w : FinDist Θ) (k : Θ → FinDist α) (x : ℕ → α) :
    seqEvidence w k x 0 = 1 := by
  simp [seqEvidence, lik, w.sum_one]

/-- Bayes posterior-predictive distribution for the next symbol after `t` data points. -/
noncomputable def bayesPred (w : FinDist Θ) (k : Θ → FinDist α) (x : ℕ → α) (t : ℕ)
    (h : 0 < seqEvidence w k x t) : FinDist α where
  prob := fun a => (∑ θ, w.prob θ * lik k x θ t * (k θ).prob a) / seqEvidence w k x t
  nonneg := fun a => div_nonneg
    (Finset.sum_nonneg fun θ _ =>
      mul_nonneg (mul_nonneg (w.nonneg _) (lik_nonneg k x θ t)) ((k θ).nonneg _)) h.le
  sum_one := by
    rw [← Finset.sum_div, Finset.sum_comm]
    have : ∀ θ ∈ (Finset.univ : Finset Θ),
        ∑ a, w.prob θ * lik k x θ t * (k θ).prob a = w.prob θ * lik k x θ t := by
      intro θ _
      rw [← Finset.mul_sum, (k θ).sum_one, mul_one]
    rw [Finset.sum_congr rfl this]
    exact div_self h.ne'

/-- The Bayes plug-in learner (total because some weighted hypothesis has full support). -/
noncomputable def bayesLearner (w : FinDist Θ) (k : Θ → FinDist α) (x : ℕ → α) (θ : Θ)
    (hw : 0 < w.prob θ) (hk : ∀ a, 0 < (k θ).prob a) : ℕ → FinDist α :=
  fun t => bayesPred w k x t (seqEvidence_pos w k x θ t hw hk)

omit [DecidableEq α] in
/-- One online step of the Bayes learner costs `log ev(t) - log ev(t+1)`. -/
lemma infoContent_bayesLearner (w : FinDist Θ) (k : Θ → FinDist α) (x : ℕ → α) (θ : Θ)
    (hw : 0 < w.prob θ) (hk : ∀ a, 0 < (k θ).prob a) (t : ℕ) :
    infoContent (bayesLearner w k x θ hw hk t) (x t)
      = Real.log (seqEvidence w k x t) - Real.log (seqEvidence w k x (t + 1)) := by
  have h0 := seqEvidence_pos w k x θ t hw hk
  have h1 := seqEvidence_pos w k x θ (t + 1) hw hk
  have hnum : ∑ θ', w.prob θ' * lik k x θ' t * (k θ').prob (x t)
      = seqEvidence w k x (t + 1) := by
    unfold seqEvidence lik
    refine Finset.sum_congr rfl fun θ' _ => ?_
    rw [Finset.prod_range_succ]; ring
  show - Real.log ((∑ θ', w.prob θ' * lik k x θ' t * (k θ').prob (x t))
      / seqEvidence w k x t) = _
  rw [hnum, Real.log_div h1.ne' h0.ne']
  ring

omit [DecidableEq α] in
/-- Prequential code length of the Bayes learner = mixture code length. -/
theorem online_loss_bayesLearner (w : FinDist Θ) (k : Θ → FinDist α) (x : ℕ → α) (θ : Θ)
    (hw : 0 < w.prob θ) (hk : ∀ a, 0 < (k θ).prob a) (n : ℕ) :
    ∑ t ∈ range n, infoContent (bayesLearner w k x θ hw hk t) (x t)
      = - Real.log (seqEvidence w k x n) := by
  induction n with
  | zero => simp [seqEvidence_zero]
  | succ n ih => rw [sum_range_succ, ih, infoContent_bayesLearner]; ring

omit [DecidableEq α] in
/-- Pointwise regret of the Bayes learner against any full-support hypothesis. -/
theorem online_loss_bayesLearner_le (w : FinDist Θ) (k : Θ → FinDist α) (x : ℕ → α) (θ : Θ)
    (hw : 0 < w.prob θ) (hk : ∀ a, 0 < (k θ).prob a) (n : ℕ) :
    ∑ t ∈ range n, infoContent (bayesLearner w k x θ hw hk t) (x t)
      ≤ ∑ t ∈ range n, infoContent (k θ) (x t) + (- Real.log (w.prob θ)) := by
  rw [online_loss_bayesLearner]
  have hl := lik_pos k x θ n hk
  have hdom := seqEvidence_ge w k x θ n
  have hlog := Real.log_le_log (mul_pos hw hl) hdom
  rw [Real.log_mul hw.ne' hl.ne'] at hlog
  have hprod : Real.log (lik k x θ n) = ∑ i ∈ range n, Real.log ((k θ).prob (x i)) := by
    unfold lik
    exact Real.log_prod (fun i _ => (hk (x i)).ne')
  have hsum : ∑ t ∈ range n, infoContent (k θ) (x t)
      = - ∑ i ∈ range n, Real.log ((k θ).prob (x i)) := by
    unfold infoContent; rw [Finset.sum_neg_distrib]
  rw [hsum, ← hprod]
  linarith

/-- **Lifetime curiosity of a Bayesian learner, on every data string**:
    cumulative eq.-(5) reward ≤ log(1 / prior weight of θ) + n · KL(empirical ‖ k θ). -/
theorem bayes_lifetime_curiosity_le (w : FinDist Θ) (k : Θ → FinDist α) (x : ℕ → α) (θ : Θ)
    (hw : 0 < w.prob θ) (hk : ∀ a, 0 < (k θ).prob a) (n : ℕ) (hn : 0 < n) :
    ∑ t ∈ range n, stepReward (bayesLearner w k x θ hw hk) x t
      ≤ - Real.log (w.prob θ) + n * klDivD (empirical x n hn) (k θ) := by
  refine total_reward_le_cost_add_misfit _ x n hn (k θ) _ hk ?_
    (online_loss_bayesLearner_le w k x θ hw hk n)
  intro a
  -- the final predictive has full support because hypothesis θ does
  have hev := seqEvidence_pos w k x θ n hw hk
  have hterm : 0 < w.prob θ * lik k x θ n * (k θ).prob a :=
    mul_pos (mul_pos hw (lik_pos k x θ n hk)) (hk a)
  have hsum : 0 < ∑ θ', w.prob θ' * lik k x θ' n * (k θ').prob a :=
    lt_of_lt_of_le hterm
      (Finset.single_le_sum
        (f := fun θ' => w.prob θ' * lik k x θ' n * (k θ').prob a)
        (fun θ' _ => mul_nonneg (mul_nonneg (w.nonneg _) (lik_nonneg k x θ' n))
          ((k θ').nonneg _)) (Finset.mem_univ θ))
  exact div_pos hsum hev

/-- If the data's empirical law IS one of the hypotheses, the lifetime reward is at most
    that hypothesis's prior surprisal -- whatever its entropy (noise included). -/
theorem bayes_lifetime_curiosity_le_of_type (w : FinDist Θ) (k : Θ → FinDist α)
    (x : ℕ → α) (θ : Θ) (hw : 0 < w.prob θ) (hk : ∀ a, 0 < (k θ).prob a) (n : ℕ)
    (hn : 0 < n) (htype : empirical x n hn = k θ) :
    ∑ t ∈ range n, stepReward (bayesLearner w k x θ hw hk) x t ≤ - Real.log (w.prob θ) := by
  have h := bayes_lifetime_curiosity_le w k x θ hw hk n hn
  rw [htype, klDivD_self, mul_zero, add_zero] at h
  exact h

/-- Posterior weight of hypothesis `θ` after `n` data points. -/
noncomputable def postWeight (w : FinDist Θ) (k : Θ → FinDist α) (x : ℕ → α) (θ : Θ)
    (n : ℕ) : ℝ :=
  w.prob θ * lik k x θ n / seqEvidence w k x n

/-- **The reward ledger of a Bayesian learner (exact, on every data string).**
    cumulative eq.-(5) reward
      = log (posterior weight of θ / prior weight of θ)        -- pointwise information gain about θ
        + (log-loss of θ on the data − log-loss of the final predictive on the data). -/
theorem bayes_total_reward_ledger (w : FinDist Θ) (k : Θ → FinDist α) (x : ℕ → α) (θ : Θ)
    (hw : 0 < w.prob θ) (hk : ∀ a, 0 < (k θ).prob a) (n : ℕ) :
    ∑ t ∈ range n, stepReward (bayesLearner w k x θ hw hk) x t
      = (Real.log (postWeight w k x θ n) - Real.log (w.prob θ))
        + (∑ i ∈ range n, infoContent (k θ) (x i)
            - codeLen (bayesLearner w k x θ hw hk) x n n) := by
  rw [total_reward_eq, online_loss_bayesLearner]
  have hl := lik_pos k x θ n hk
  have hev := seqEvidence_pos w k x θ n hw hk
  have hprod : Real.log (lik k x θ n) = ∑ i ∈ range n, Real.log ((k θ).prob (x i)) := by
    unfold lik
    exact Real.log_prod (fun i _ => (hk (x i)).ne')
  have hsum : ∑ i ∈ range n, infoContent (k θ) (x i)
      = - ∑ i ∈ range n, Real.log ((k θ).prob (x i)) := by
    unfold infoContent; rw [Finset.sum_neg_distrib]
  unfold postWeight
  rw [hsum, ← hprod, Real.log_div (mul_pos hw hl).ne' hev.ne', Real.log_mul hw.ne' hl.ne']
  ring

/-- Posterior over hypotheses after `n` data points, as a distribution. -/
noncomputable def seqPosterior (w : FinDist Θ) (k : Θ → FinDist α) (x : ℕ → α) (n : ℕ)
    (h : 0 < seqEvidence w k x n) : FinDist Θ where
  prob := fun θ => postWeight w k x θ n
  nonneg := fun θ => div_nonneg (mul_nonneg (w.nonneg _) (lik_nonneg k x θ n)) h.le
  sum_one := by
    unfold postWeight
    rw [← Finset.sum_div]
    exact div_self h.ne'

/-- **Net information gain ≤ cumulative eq.-(5) reward** for the Bayes plug-in learner
    (all hypotheses full-support).  The cumulative analogue of `IG ≤ PG`: the S4.3
    quantity `KL(posterior_n ‖ prior)` is a LOWER bound on the total compression progress. -/
theorem netInfoGain_le_total_reward (w : FinDist Θ) (k : Θ → FinDist α) (x : ℕ → α) (θ : Θ)
    (hw : 0 < w.prob θ) (hk : ∀ a, 0 < (k θ).prob a) (n : ℕ)
    (hall : ∀ θ' a, 0 < (k θ').prob a) :
    klDivD (seqPosterior w k x n (seqEvidence_pos w k x θ n hw hk)) w
      ≤ ∑ t ∈ range n, stepReward (bayesLearner w k x θ hw hk) x t := by
  rw [total_reward_eq, online_loss_bayesLearner]
  have hev := seqEvidence_pos w k x θ n hw hk
  -- Step 1: KL(post ‖ prior) = ∑ post θ · log lik θ − log ev
  have hKL : klDivD (seqPosterior w k x n hev) w
      = ∑ θ', postWeight w k x θ' n * Real.log (lik k x θ' n)
        - Real.log (seqEvidence w k x n) := by
    unfold klDivD
    have hterm : ∀ θ' ∈ (Finset.univ : Finset Θ),
        (seqPosterior w k x n hev).prob θ'
            * Real.log ((seqPosterior w k x n hev).prob θ' / w.prob θ')
          = postWeight w k x θ' n * Real.log (lik k x θ' n)
            - postWeight w k x θ' n * Real.log (seqEvidence w k x n) := by
      intro θ' _
      show postWeight w k x θ' n * Real.log (postWeight w k x θ' n / w.prob θ') = _
      rcases (w.nonneg θ').eq_or_lt with h0 | hpos
      · have hz : postWeight w k x θ' n = 0 := by
          unfold postWeight; rw [← h0]; simp
        rw [hz]; simp
      · have hl := lik_pos k x θ' n (hall θ')
        have hq : postWeight w k x θ' n / w.prob θ'
            = lik k x θ' n / seqEvidence w k x n := by
          unfold postWeight; field_simp
        rw [hq, Real.log_div hl.ne' hev.ne']
        ring
    rw [Finset.sum_congr rfl hterm, Finset.sum_sub_distrib, ← Finset.sum_mul]
    have hs : ∑ θ', postWeight w k x θ' n = 1 := (seqPosterior w k x n hev).sum_one
    rw [hs, one_mul]
  -- Step 2: the final predictive is the posterior mixture
  have hpred : ∀ a, (bayesLearner w k x θ hw hk n).prob a
      = ∑ θ', postWeight w k x θ' n * (k θ').prob a := by
    intro a
    show (∑ θ', w.prob θ' * lik k x θ' n * (k θ').prob a) / seqEvidence w k x n = _
    rw [Finset.sum_div]
    refine Finset.sum_congr rfl fun θ' _ => ?_
    unfold postWeight; ring
  -- Step 3: Jensen for log
  have hJ : ∀ a, ∑ θ', postWeight w k x θ' n * Real.log ((k θ').prob a)
      ≤ Real.log ((bayesLearner w k x θ hw hk n).prob a) := by
    intro a
    rw [hpred a]
    have := strictConcaveOn_log_Ioi.concaveOn.le_map_sum
      (t := (Finset.univ : Finset Θ))
      (w := fun θ' => postWeight w k x θ' n)
      (p := fun θ' => (k θ').prob a)
      (fun θ' _ => (seqPosterior w k x n hev).nonneg θ')
      (seqPosterior w k x n hev).sum_one
      (fun θ' _ => hall θ' a)
    simpa [smul_eq_mul] using this
  have hlik : ∀ θ', Real.log (lik k x θ' n)
      = ∑ i ∈ range n, Real.log ((k θ').prob (x i)) := by
    intro θ'
    unfold lik
    exact Real.log_prod (fun i _ => (hall θ' (x i)).ne')
  have hswap : ∑ θ', postWeight w k x θ' n * Real.log (lik k x θ' n)
      = ∑ i ∈ range n, ∑ θ', postWeight w k x θ' n * Real.log ((k θ').prob (x i)) := by
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun θ' _ => ?_
    rw [hlik θ', Finset.mul_sum]
  have hcode : codeLen (bayesLearner w k x θ hw hk) x n n
      = - ∑ i ∈ range n, Real.log ((bayesLearner w k x θ hw hk n).prob (x i)) := by
    unfold codeLen infoContent; rw [Finset.sum_neg_distrib]
  have hle : ∑ θ', postWeight w k x θ' n * Real.log (lik k x θ' n)
      ≤ ∑ i ∈ range n, Real.log ((bayesLearner w k x θ hw hk n).prob (x i)) := by
    rw [hswap]
    exact Finset.sum_le_sum fun i _ => hJ (x i)
  rw [hKL, hcode]
  linarith

/-! ### S6 question 1 under eq. (5): reward is NOT monotone in the rate of improvement -/

omit [Fintype α] [DecidableEq α] in
/-- On constant data the step reward is (history length) × (log-probability gain). -/
lemma stepReward_const_data {α : Type*} [Fintype α] (q : ℕ → FinDist α) (a : α) (t : ℕ) :
    stepReward q (fun _ => a) t
      = (t + 1 : ℝ) * (Real.log ((q (t + 1)).prob a) - Real.log ((q t).prob a)) := by
  unfold stepReward codeLen infoContent
  simp only [Finset.sum_const, card_range, nsmul_eq_mul]
  push_cast
  ring

/-- A coin with bias `p` towards outcome `0`. -/
noncomputable def biasCoin (p : ℝ) (h0 : 0 ≤ p) (h1 : p ≤ 1) : FinDist (Fin 2) where
  prob := ![p, 1 - p]
  nonneg := fun i => by fin_cases i <;> simp <;> linarith
  sum_one := by rw [Fin.sum_univ_two]; simp

/-- A learner on the all-zeros stream: 1/8 → 1/2 at the first step, then nothing,
    then 1/2 → 3/4 at the tenth step. -/
noncomputable def lateLearner : ℕ → FinDist (Fin 2) := fun t =>
  if t = 0 then biasCoin (1/8) (by norm_num) (by norm_num)
  else if t ≤ 9 then biasCoin (1/2) (by norm_num) (by norm_num)
  else biasCoin (3/4) (by norm_num) (by norm_num)

/-- **The smaller improvement earns the larger reward.**  Per-symbol log-probability gain
    at step 1 is `log 4`, at step 10 only `log (3/2)`; the eq.-(5) rewards are `log 4`
    and `10 · log (3/2)`, in the opposite order. -/
theorem reward_not_monotone_in_improvement :
    (Real.log ((lateLearner 10).prob 0) - Real.log ((lateLearner 9).prob 0)
      < Real.log ((lateLearner 1).prob 0) - Real.log ((lateLearner 0).prob 0)) ∧
    stepReward lateLearner (fun _ => (0 : Fin 2)) 0
      < stepReward lateLearner (fun _ => (0 : Fin 2)) 9 := by
  have e0 : (lateLearner 0).prob 0 = 1 / 8 := by simp [lateLearner, biasCoin]
  have e1 : (lateLearner 1).prob 0 = 1 / 2 := by simp [lateLearner, biasCoin]
  have e9 : (lateLearner 9).prob 0 = 1 / 2 := by simp [lateLearner, biasCoin]
  have e10 : (lateLearner 10).prob 0 = 3 / 4 := by simp [lateLearner, biasCoin]
  have hA : Real.log (1 / 2 : ℝ) - Real.log (1 / 8) = Real.log 4 := by
    rw [← Real.log_div (by norm_num) (by norm_num)]; norm_num
  have hB : Real.log (3 / 4 : ℝ) - Real.log (1 / 2) = Real.log (3 / 2) := by
    rw [← Real.log_div (by norm_num) (by norm_num)]; norm_num
  have h32 : Real.log (3 / 2 : ℝ) < Real.log 4 :=
    Real.log_lt_log (by norm_num) (by norm_num)
  have h4 : Real.log 4 < 10 * Real.log (3 / 2 : ℝ) := by
    have : (10 : ℝ) * Real.log (3 / 2) = Real.log ((3 / 2 : ℝ) ^ 10) := by
      rw [Real.log_pow]; push_cast; ring
    rw [this]
    exact Real.log_lt_log (by norm_num) (by norm_num)
  refine ⟨?_, ?_⟩
  · rw [e0, e1, e9, e10, hA, hB]; exact h32
  · rw [stepReward_const_data, stepReward_const_data]
    have e1' : (lateLearner (0 + 1)).prob 0 = 1 / 2 := by simpa using e1
    have e10' : (lateLearner (9 + 1)).prob 0 = 3 / 4 := by simpa using e10
    rw [e1', e0, e10', e9, hA, hB]
    push_cast
    linarith

end PhysProof.InformationTheory

open PhysProof.InformationTheory in
#print axioms bayes_total_reward_ledger
open PhysProof.InformationTheory in
#print axioms reward_not_monotone_in_improvement
open PhysProof.InformationTheory in
#print axioms bayes_lifetime_curiosity_le_of_type
open PhysProof.InformationTheory in
#print axioms bayes_lifetime_curiosity_le
open PhysProof.InformationTheory in
#print axioms online_loss_bayesLearner
open PhysProof.InformationTheory in
#print axioms stepReward_ml
open PhysProof.InformationTheory in
#print axioms total_reward_eq_static_regret_iff
open PhysProof.InformationTheory in
#print axioms total_reward_le_cost_add_misfit
open PhysProof.InformationTheory in
#print axioms klDivD_mixture_le
open PhysProof.InformationTheory in
#print axioms mixture_pointwise_regret
open PhysProof.InformationTheory in
#print axioms total_reward_sub_of_same_final

open PhysProof.InformationTheory in
#print axioms netInfoGain_le_total_reward

open PhysProof.InformationTheory in
#print axioms stepReward_eq_kl_drop
open PhysProof.InformationTheory in
#print axioms total_reward_le_static_regret
open PhysProof.InformationTheory in
#print axioms stepReward_of_no_update
