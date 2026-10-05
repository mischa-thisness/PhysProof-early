import PhysProof.Foundations.InformationTheory.JointDistribution
import Mathlib.Analysis.Convex.SpecificFunctions.Basic

/-! Prober file for candidate c05 (Schmidhuber scoping pass, 2026-10-04).  NOT library code.

`bayes_total_reward_ledger`, `netInfoGain_le_total_reward`, `bayes_lifetime_curiosity_le`,
`klDivD_mixture_le` for the Bayes plug-in learner over a finite class of i.i.d. models.

Self-contained: the c06 definitions (`symCount`, `empirical`, `codeLen`, `stepReward`) and the
c06 identity `total_reward_eq` are NOT in the tree, so they are restated and proved here (text
taken from the designer file design_bayesian_core_03_prequential.lean, lines 14-513).
In-tree items reused: `FinDist`, `infoContent`, `H`, `crossEntropy`, `klDivD`,
`crossEntropy_eq_H_add_kl`, `gibbs_inequality`, `klDivD_self`,
`klDivD_nonneg_of_absolutelyContinuous`.

Prober additions (after the designer text, section "PROBER ADDITIONS"):
* `netInfoGain_le_total_reward_of_weighted`  the lower bound WITHOUT the `hall` hypothesis;
* `bayes_total_reward_nonneg`                 cumulative reward is nonnegative on every string;
* `total_reward_of_constant`                  degenerate control: a learner that never moves earns 0;
* `alt_total_reward`                          two biased coins, alternating data: total = m * log (4/3)
                                              after 2m symbols (exact), hence
* `alt_total_reward_pos`                      nonvacuity (strictly positive ledger),
* `alt_total_reward_exceeds_prior_surprisal`  REFUTES "lifetime reward <= prior surprisal" off-class,
* `alt_total_reward_unbounded`                REFUTES any data-independent finite budget.

PLUG-IN reading: the model at step `s` is the posterior-predictive next-symbol law, used as a
static i.i.d. code for the whole history.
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

/-! ## PROBER ADDITIONS -/

/-- Jensen for `log` with weights allowed to vanish where the point is not positive. -/
lemma weighted_log_le_log_sum {ι : Type*} [Fintype ι] (p y : ι → ℝ)
    (hp : ∀ i, 0 ≤ p i) (hs : ∑ i, p i = 1) (hy : ∀ i, 0 < p i → 0 < y i) :
    ∑ i, p i * Real.log (y i) ≤ Real.log (∑ i, p i * y i) := by
  classical
  have hne : ∀ i, p i ≠ 0 → 0 < p i := fun i h => lt_of_le_of_ne (hp i) (Ne.symm h)
  have e1 : ∑ i ∈ Finset.univ.filter (fun i => 0 < p i), p i = 1 := by
    rw [Finset.sum_filter_of_ne (fun i _ h => hne i h)]; exact hs
  have e2 : ∑ i ∈ Finset.univ.filter (fun i => 0 < p i), p i * Real.log (y i)
      = ∑ i, p i * Real.log (y i) :=
    Finset.sum_filter_of_ne (fun i _ h => hne i (left_ne_zero_of_mul h))
  have e3 : ∑ i ∈ Finset.univ.filter (fun i => 0 < p i), p i * y i = ∑ i, p i * y i :=
    Finset.sum_filter_of_ne (fun i _ h => hne i (left_ne_zero_of_mul h))
  have := strictConcaveOn_log_Ioi.concaveOn.le_map_sum
    (t := Finset.univ.filter (fun i => 0 < p i)) (w := p) (p := y)
    (fun i _ => hp i) e1 (fun i hi => hy i (Finset.mem_filter.mp hi).2)
  simp only [smul_eq_mul] at this
  rw [e2, e3] at this
  exact this

omit [DecidableEq α] in
lemma lik_factor_pos (k : Θ → FinDist α) (x : ℕ → α) (θ : Θ) (n : ℕ)
    (h : 0 < lik k x θ n) (i : ℕ) (hi : i < n) : 0 < (k θ).prob (x i) := by
  refine lt_of_le_of_ne ((k θ).nonneg _) (Ne.symm ?_)
  have := (Finset.prod_ne_zero_iff.mp h.ne') i (Finset.mem_range.mpr hi)
  exact this

/-- **Net information gain ≤ cumulative eq.-(5) reward, with NO support hypothesis on the
    other hypotheses** (strengthens `netInfoGain_le_total_reward`: `hall` dropped). -/
theorem netInfoGain_le_total_reward_of_weighted (w : FinDist Θ) (k : Θ → FinDist α)
    (x : ℕ → α) (θ : Θ) (hw : 0 < w.prob θ) (hk : ∀ a, 0 < (k θ).prob a) (n : ℕ) :
    klDivD (seqPosterior w k x n (seqEvidence_pos w k x θ n hw hk)) w
      ≤ ∑ t ∈ range n, stepReward (bayesLearner w k x θ hw hk) x t := by
  rw [total_reward_eq, online_loss_bayesLearner]
  have hev := seqEvidence_pos w k x θ n hw hk
  have hpostpos : ∀ θ', 0 < postWeight w k x θ' n → 0 < lik k x θ' n := by
    intro θ' h
    refine lt_of_le_of_ne (lik_nonneg k x θ' n) (Ne.symm ?_)
    intro h0
    unfold postWeight at h
    rw [h0] at h; simp at h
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
      · rcases (lik_nonneg k x θ' n).eq_or_lt with hl0 | hl
        · have hz : postWeight w k x θ' n = 0 := by
            unfold postWeight; rw [← hl0]; simp
          rw [hz]; simp
        · have hq : postWeight w k x θ' n / w.prob θ'
              = lik k x θ' n / seqEvidence w k x n := by
            unfold postWeight; field_simp
          rw [hq, Real.log_div hl.ne' hev.ne']
          ring
    rw [Finset.sum_congr rfl hterm, Finset.sum_sub_distrib, ← Finset.sum_mul]
    have hs : ∑ θ', postWeight w k x θ' n = 1 := (seqPosterior w k x n hev).sum_one
    rw [hs, one_mul]
  have hpred : ∀ a, (bayesLearner w k x θ hw hk n).prob a
      = ∑ θ', postWeight w k x θ' n * (k θ').prob a := by
    intro a
    show (∑ θ', w.prob θ' * lik k x θ' n * (k θ').prob a) / seqEvidence w k x n = _
    rw [Finset.sum_div]
    refine Finset.sum_congr rfl fun θ' _ => ?_
    unfold postWeight; ring
  have hJ : ∀ i, i < n → ∑ θ', postWeight w k x θ' n * Real.log ((k θ').prob (x i))
      ≤ Real.log ((bayesLearner w k x θ hw hk n).prob (x i)) := by
    intro i hi
    rw [hpred (x i)]
    exact weighted_log_le_log_sum _ _ (fun θ' => (seqPosterior w k x n hev).nonneg θ')
      (seqPosterior w k x n hev).sum_one
      (fun θ' h => lik_factor_pos k x θ' n (hpostpos θ' h) i hi)
  have hswap : ∑ θ', postWeight w k x θ' n * Real.log (lik k x θ' n)
      = ∑ i ∈ range n, ∑ θ', postWeight w k x θ' n * Real.log ((k θ').prob (x i)) := by
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun θ' _ => ?_
    rcases ((seqPosterior w k x n hev).nonneg θ').eq_or_lt with h0 | hpos
    · have hz : postWeight w k x θ' n = 0 := h0.symm
      rw [hz]; simp
    · have hl := hpostpos θ' hpos
      have : Real.log (lik k x θ' n) = ∑ i ∈ range n, Real.log ((k θ').prob (x i)) := by
        unfold lik
        exact Real.log_prod
          (fun i hi => (lik_factor_pos k x θ' n hl i (Finset.mem_range.mp hi)).ne')
      rw [this, Finset.mul_sum]
  have hcode : codeLen (bayesLearner w k x θ hw hk) x n n
      = - ∑ i ∈ range n, Real.log ((bayesLearner w k x θ hw hk n).prob (x i)) := by
    unfold codeLen infoContent; rw [Finset.sum_neg_distrib]
  have hle : ∑ θ', postWeight w k x θ' n * Real.log (lik k x θ' n)
      ≤ ∑ i ∈ range n, Real.log ((bayesLearner w k x θ hw hk n).prob (x i)) := by
    rw [hswap]
    exact Finset.sum_le_sum fun i hi => hJ i (Finset.mem_range.mp hi)
  rw [hKL, hcode]
  linarith

/-- **The Bayes plug-in learner never earns negative cumulative reward**, on any data string. -/
theorem bayes_total_reward_nonneg (w : FinDist Θ) (k : Θ → FinDist α)
    (x : ℕ → α) (θ : Θ) (hw : 0 < w.prob θ) (hk : ∀ a, 0 < (k θ).prob a) (n : ℕ) :
    0 ≤ ∑ t ∈ range n, stepReward (bayesLearner w k x θ hw hk) x t := by
  refine le_trans ?_ (netInfoGain_le_total_reward_of_weighted w k x θ hw hk n)
  refine klDivD_nonneg_of_absolutelyContinuous _ _ ?_
  intro θ' h0
  show postWeight w k x θ' n = 0
  unfold postWeight; rw [h0]; simp

/-- Degenerate model: a learner whose model never moves earns exactly zero in total. -/
theorem total_reward_of_constant (q : ℕ → FinDist α) (x : ℕ → α) (n : ℕ)
    (h : ∀ t, q (t + 1) = q t) : ∑ t ∈ range n, stepReward q x t = 0 :=
  Finset.sum_eq_zero fun t _ => stepReward_of_no_update q x t (h t)

end PhysProof.InformationTheory

/-! ### Kernel-checked limit of the claim: off-class data, the joke stays funny forever

Class = two coins with P(0) = 1/4 and P(0) = 3/4, uniform prior, data 0,1,0,1,...
The empirical law (fair coin) is NOT in the class.  The posterior returns to the prior after
every even number of symbols, the predictive swings 1/2 -> 5/8 or 3/8 -> 1/2, and the cumulative
eq.-(5) reward after `2m` symbols is exactly `m * log (4/3)`. -/

namespace PhysProof.InformationTheory

open Real Finset

/-- A coin with bias `p` towards outcome `0`. -/
noncomputable def biasCoin (p : ℝ) (h0 : 0 ≤ p) (h1 : p ≤ 1) : FinDist (Fin 2) where
  prob := ![p, 1 - p]
  nonneg := fun i => by fin_cases i <;> simp <;> linarith
  sum_one := by rw [Fin.sum_univ_two]; simp

/-- Two-hypothesis class: `P(0) = 1/4` and `P(0) = 3/4`. -/
noncomputable def twoCoins : Fin 2 → FinDist (Fin 2) := fun θ =>
  if θ = 0 then biasCoin (1/4) (by norm_num) (by norm_num)
  else biasCoin (3/4) (by norm_num) (by norm_num)

/-- Uniform prior on the two hypotheses. -/
noncomputable def halfPrior : FinDist (Fin 2) := biasCoin (1/2) (by norm_num) (by norm_num)

/-- Alternating data 0,1,0,1,... -/
def altData : ℕ → Fin 2 := fun i => if i % 2 = 0 then 0 else 1

lemma altData_even (m : ℕ) : altData (2 * m) = 0 := by simp [altData]
lemma altData_odd (m : ℕ) : altData (2 * m + 1) = 1 := by
  have : (2 * m + 1) % 2 = 1 := by omega
  simp [altData, this]

lemma lik_alt (θ : Fin 2) (m : ℕ) : lik twoCoins altData θ (2 * m) = (3 / 16 : ℝ) ^ m := by
  induction m with
  | zero => simp [lik]
  | succ m ih =>
    have h2 : 2 * (m + 1) = 2 * m + 1 + 1 := by ring
    have ih' : ∏ i ∈ range (2 * m), (twoCoins θ).prob (altData i) = (3 / 16 : ℝ) ^ m := ih
    unfold lik
    rw [h2, Finset.prod_range_succ, Finset.prod_range_succ, ih', altData_even, altData_odd,
      pow_succ]
    fin_cases θ <;> simp [twoCoins, biasCoin] <;> ring

theorem halfPrior_pos : 0 < halfPrior.prob 0 := by simp [halfPrior, biasCoin]

theorem twoCoins_zero_full : ∀ a, 0 < (twoCoins 0).prob a := by
  intro a; fin_cases a <;> simp [twoCoins, biasCoin] <;> norm_num

/-- **Exact lifetime reward on off-class data**: `m * log (4/3)` after `2m` symbols. -/
theorem alt_total_reward (m : ℕ) :
    ∑ t ∈ range (2 * m),
        stepReward (bayesLearner halfPrior twoCoins altData 0 halfPrior_pos twoCoins_zero_full)
          altData t
      = m * Real.log (4 / 3) := by
  rw [total_reward_eq, online_loss_bayesLearner]
  have hc : (0 : ℝ) < (3 / 16) ^ m := by positivity
  have hev : seqEvidence halfPrior twoCoins altData (2 * m) = (3 / 16 : ℝ) ^ m := by
    unfold seqEvidence
    rw [Fin.sum_univ_two, lik_alt, lik_alt]
    simp [halfPrior, biasCoin]; ring
  have hpred : ∀ a,
      (bayesLearner halfPrior twoCoins altData 0 halfPrior_pos twoCoins_zero_full (2 * m)).prob a
        = 1 / 2 := by
    intro a
    show (∑ θ', halfPrior.prob θ' * lik twoCoins altData θ' (2 * m) * (twoCoins θ').prob a)
        / seqEvidence halfPrior twoCoins altData (2 * m) = 1 / 2
    rw [hev, Fin.sum_univ_two, lik_alt, lik_alt]
    fin_cases a <;> simp [halfPrior, twoCoins, biasCoin] <;> field_simp <;> ring
  have hcode : codeLen
      (bayesLearner halfPrior twoCoins altData 0 halfPrior_pos twoCoins_zero_full) altData
        (2 * m) (2 * m) = 2 * m * Real.log 2 := by
    unfold codeLen infoContent
    simp only [hpred]
    rw [Finset.sum_const, card_range, nsmul_eq_mul, one_div, Real.log_inv]
    push_cast; ring
  have h16 : Real.log (16 : ℝ) = 4 * Real.log 2 := by
    have : (16 : ℝ) = 2 ^ 4 := by norm_num
    rw [this, Real.log_pow]; push_cast; ring
  have h4 : Real.log (4 : ℝ) = 2 * Real.log 2 := by
    have : (4 : ℝ) = 2 ^ 2 := by norm_num
    rw [this, Real.log_pow]; push_cast; ring
  rw [hev, hcode, Real.log_pow, Real.log_div (by norm_num) (by norm_num),
    Real.log_div (by norm_num) (by norm_num), h16, h4]
  ring

/-- Nonvacuity: the ledger is not `0 = 0`; already after two symbols the total is positive. -/
theorem alt_total_reward_pos :
    0 < ∑ t ∈ range (2 * 1),
        stepReward (bayesLearner halfPrior twoCoins altData 0 halfPrior_pos twoCoins_zero_full)
          altData t := by
  rw [alt_total_reward]
  have : 0 < Real.log (4 / 3 : ℝ) := Real.log_pos (by norm_num)
  simpa using this

/-- **Refutation of the unqualified reading.**  Off-class, the lifetime reward exceeds the prior
    surprisal `-log (w θ)` of EVERY hypothesis in the class (here after six symbols). -/
theorem alt_total_reward_exceeds_prior_surprisal (θ : Fin 2) :
    - Real.log (halfPrior.prob θ)
      < ∑ t ∈ range (2 * 3),
        stepReward (bayesLearner halfPrior twoCoins altData 0 halfPrior_pos twoCoins_zero_full)
          altData t := by
  rw [alt_total_reward]
  have hw : halfPrior.prob θ = 1 / 2 := by
    fin_cases θ <;> simp [halfPrior, biasCoin] <;> norm_num
  rw [hw, one_div, Real.log_inv, neg_neg]
  have : (3 : ℝ) * Real.log (4 / 3) = Real.log ((4 / 3 : ℝ) ^ 3) := by
    rw [Real.log_pow]; push_cast; ring
  push_cast
  rw [this]
  exact Real.log_lt_log (by norm_num) (by norm_num)

/-- **No data-independent finite budget**: for a fixed finite class and prior the cumulative
    reward of the Bayes plug-in learner is unbounded along a single data string. -/
theorem alt_total_reward_unbounded (B : ℝ) :
    ∃ n, B < ∑ t ∈ range n,
        stepReward (bayesLearner halfPrior twoCoins altData 0 halfPrior_pos twoCoins_zero_full)
          altData t := by
  have hpos : 0 < Real.log (4 / 3 : ℝ) := Real.log_pos (by norm_num)
  obtain ⟨m, hm⟩ := exists_nat_gt (B / Real.log (4 / 3))
  refine ⟨2 * m, ?_⟩
  rw [alt_total_reward]
  exact (div_lt_iff₀ hpos).mp hm

end PhysProof.InformationTheory

/-! ## SKEPTIC ADDITIONS (c05 skeptic, 2026-10-05).  Text above is a verbatim copy of c05.lean:1-779. -/
namespace PhysProof.InformationTheory
open Real Finset

section Skeptic
variable {α Θ : Type*} [Fintype α] [DecidableEq α] [Fintype Θ]

/-- S1. The learner does not depend on the hypothesis `θ` it is indexed by (proof irrelevance). -/
theorem sk_bayesLearner_indep (w : FinDist Θ) (k : Θ → FinDist α) (x : ℕ → α) (θ θ' : Θ)
    (hw : 0 < w.prob θ) (hk : ∀ a, 0 < (k θ).prob a)
    (hw' : 0 < w.prob θ') (hk' : ∀ a, 0 < (k θ').prob a) :
    bayesLearner w k x θ hw hk = bayesLearner w k x θ' hw' hk' := rfl

/-- S2. The whole θ-dependent part of the "ledger" RHS is Bayes' rule in log form and equals
    `- log evidence`, for EVERY θ: the θ in the ledger is added and subtracted. -/
theorem sk_ledger_theta_part (w : FinDist Θ) (k : Θ → FinDist α) (x : ℕ → α) (θ : Θ)
    (hw : 0 < w.prob θ) (hk : ∀ a, 0 < (k θ).prob a) (n : ℕ) :
    (Real.log (postWeight w k x θ n) - Real.log (w.prob θ))
        + ∑ i ∈ range n, infoContent (k θ) (x i)
      = - Real.log (seqEvidence w k x n) := by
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

/-- S3. The θ-free content of the ledger: total reward = mixture code length − plug-in code
    length of the final predictive.  Two rewrites by lemmas of the same file. -/
theorem sk_ledger_theta_free (w : FinDist Θ) (k : Θ → FinDist α) (x : ℕ → α) (θ : Θ)
    (hw : 0 < w.prob θ) (hk : ∀ a, 0 < (k θ).prob a) (n : ℕ) :
    ∑ t ∈ range n, stepReward (bayesLearner w k x θ hw hk) x t
      = - Real.log (seqEvidence w k x n) - codeLen (bayesLearner w k x θ hw hk) x n n := by
  rw [total_reward_eq, online_loss_bayesLearner]

/-- S3'. The headline ledger follows from S3 + S2 by linear arithmetic. -/
example (w : FinDist Θ) (k : Θ → FinDist α) (x : ℕ → α) (θ : Θ)
    (hw : 0 < w.prob θ) (hk : ∀ a, 0 < (k θ).prob a) (n : ℕ) :
    ∑ t ∈ range n, stepReward (bayesLearner w k x θ hw hk) x t
      = (Real.log (postWeight w k x θ n) - Real.log (w.prob θ))
        + (∑ i ∈ range n, infoContent (k θ) (x i)
            - codeLen (bayesLearner w k x θ hw hk) x n n) := by
  have h2 := sk_ledger_theta_part w k x θ hw hk n
  have h3 := sk_ledger_theta_free w k x θ hw hk n
  linarith

lemma sk_final_full (w : FinDist Θ) (k : Θ → FinDist α) (x : ℕ → α) (θ : Θ)
    (hw : 0 < w.prob θ) (hk : ∀ a, 0 < (k θ).prob a) (n : ℕ) :
    ∀ a, 0 < (bayesLearner w k x θ hw hk n).prob a := by
  intro a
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

/-- S4. SHARPER upper bound: the misfit term is the KL GAP between θ and the final predictive,
    not the raw KL to θ.  `bayes_lifetime_curiosity_le` discards `n · KL(emp ‖ q_n) ≥ 0`. -/
theorem sk_lifetime_le_sharp (w : FinDist Θ) (k : Θ → FinDist α) (x : ℕ → α) (θ : Θ)
    (hw : 0 < w.prob θ) (hk : ∀ a, 0 < (k θ).prob a) (n : ℕ) (hn : 0 < n) :
    ∑ t ∈ range n, stepReward (bayesLearner w k x θ hw hk) x t
      ≤ - Real.log (w.prob θ)
        + n * (klDivD (empirical x n hn) (k θ)
               - klDivD (empirical x n hn) (bayesLearner w k x θ hw hk n)) := by
  rw [total_reward_eq]
  have h1 := online_loss_bayesLearner_le w k x θ hw hk n
  have hs : ∑ t ∈ range n, infoContent (k θ) (x t)
      = n * crossEntropy (empirical x n hn) (k θ) := staticLoss_eq (k θ) x n hn
  rw [crossEntropy_eq_H_add_kl _ _ hk, mul_add] at hs
  have hc : codeLen (bayesLearner w k x θ hw hk) x n n
      = n * crossEntropy (empirical x n hn) (bayesLearner w k x θ hw hk n) :=
    staticLoss_eq _ x n hn
  rw [crossEntropy_eq_H_add_kl _ _ (sk_final_full w k x θ hw hk n), mul_add] at hc
  rw [mul_sub]
  linarith

/-- S5. Degenerate class (all hypotheses equal): the learner never moves, total reward is 0,
    while the headline upper bound still charges `-log w θ + n·KL(emp‖kθ)`. -/
theorem sk_total_zero_of_degenerate_class (w : FinDist Θ) (k : Θ → FinDist α) (x : ℕ → α)
    (θ : Θ) (hw : 0 < w.prob θ) (hk : ∀ a, 0 < (k θ).prob a) (n : ℕ)
    (hdeg : ∀ θ', k θ' = k θ) :
    ∑ t ∈ range n, stepReward (bayesLearner w k x θ hw hk) x t = 0 := by
  have hconst : ∀ t, bayesLearner w k x θ hw hk t = k θ := by
    intro t
    apply FinDist.ext
    intro a
    have hev := seqEvidence_pos w k x θ t hw hk
    show (∑ θ', w.prob θ' * lik k x θ' t * (k θ').prob a) / seqEvidence w k x t = (k θ).prob a
    have : ∑ θ', w.prob θ' * lik k x θ' t * (k θ').prob a
        = seqEvidence w k x t * (k θ).prob a := by
      unfold seqEvidence
      rw [Finset.sum_mul]
      refine Finset.sum_congr rfl fun θ' _ => ?_
      rw [hdeg θ']
    rw [this]; field_simp
  exact total_reward_of_constant _ x n (fun t => by rw [hconst, hconst])

end Skeptic

/-- S6. Witness for `bayes_lifetime_curiosity_le_of_type`: hypotheses jointly satisfiable
    (fair coin in the class, data 0,1, n = 2). -/
noncomputable def skClass : Fin 2 → FinDist (Fin 2) := fun θ =>
  if θ = 0 then biasCoin (1/2) (by norm_num) (by norm_num)
  else biasCoin (3/4) (by norm_num) (by norm_num)

theorem sk_type_witness :
    empirical altData 2 (by norm_num) = skClass 0 ∧ (∀ a, 0 < (skClass 0).prob a)
      ∧ 0 < halfPrior.prob 0 := by
  refine ⟨?_, ?_, halfPrior_pos⟩
  · apply FinDist.ext
    intro a
    have h0 : symCount altData 2 (0 : Fin 2) = 1 := by decide
    have h1 : symCount altData 2 (1 : Fin 2) = 1 := by decide
    fin_cases a
    · show ((symCount altData 2 (0 : Fin 2) : ℝ)) / ((2 : ℕ) : ℝ) = (skClass 0).prob 0
      rw [h0]; simp [skClass, biasCoin]
    · show ((symCount altData 2 (1 : Fin 2) : ℝ)) / ((2 : ℕ) : ℝ) = (skClass 0).prob 1
      rw [h1]; simp [skClass, biasCoin]; norm_num
  · intro a; fin_cases a <;> simp [skClass, biasCoin] <;> norm_num

end PhysProof.InformationTheory

open PhysProof.InformationTheory in
#print axioms sk_bayesLearner_indep
open PhysProof.InformationTheory in
#print axioms sk_ledger_theta_part
open PhysProof.InformationTheory in
#print axioms sk_ledger_theta_free
open PhysProof.InformationTheory in
#print axioms sk_lifetime_le_sharp
open PhysProof.InformationTheory in
#print axioms sk_total_zero_of_degenerate_class
open PhysProof.InformationTheory in
#print axioms sk_type_witness
