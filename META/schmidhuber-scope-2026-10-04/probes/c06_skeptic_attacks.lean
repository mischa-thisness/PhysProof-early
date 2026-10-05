import PhysProof.Foundations.InformationTheory.JointDistribution

/-! Prober file for candidate c06 (Schmidhuber 2009 scoping, 2026-10-04).  NOT library code.

Core (definitions + the seven sketched theorems) is carried over from the designer file
`design_bayesian_core_03_prequential.lean` and re-checked here in isolation, with the
Bayes-mixture half and the Mathlib convexity import dropped.  The PROBER additions are
in the final section: hypothesis-necessity refutations, non-vacuity witnesses, an
absolute-continuity strengthening, degenerate cases, and the KL-drop form of the
S6 counter-model.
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

/-! ## PROBER additions -/

/-! ### Strengthening: full support is not needed for the KL-drop identity -/

/-- `stepReward_eq_kl_drop` under absolute continuity only (each model vanishes only on
    symbols absent from the history). -/
theorem stepReward_eq_kl_drop_of_ac (q : ℕ → FinDist α) (x : ℕ → α) (t : ℕ)
    (h0 : ∀ i, (q t).prob i = 0 → (empirical x (t + 1) t.succ_pos).prob i = 0)
    (h1 : ∀ i, (q (t + 1)).prob i = 0 → (empirical x (t + 1) t.succ_pos).prob i = 0) :
    stepReward q x t
      = (t + 1 : ℝ) * (klDivD (empirical x (t + 1) t.succ_pos) (q t)
          - klDivD (empirical x (t + 1) t.succ_pos) (q (t + 1))) := by
  rw [stepReward_eq_crossEntropy_drop,
    crossEntropy_eq_H_add_kl_of_ac _ _ h0, crossEntropy_eq_H_add_kl_of_ac _ _ h1]
  ring

/-! ### Degenerate cases -/

omit [DecidableEq α] in
/-- Empty history: no reward. -/
theorem total_reward_zero (q : ℕ → FinDist α) (x : ℕ → α) :
    ∑ t ∈ range 0, stepReward q x t = 0 := by simp

omit [DecidableEq α] in
/-- One-point alphabet: every step reward vanishes (nothing to learn). -/
theorem stepReward_of_subsingleton [Subsingleton α] (q : ℕ → FinDist α) (x : ℕ → α) (t : ℕ) :
    stepReward q x t = 0 := by
  have hone : ∀ (d : FinDist α) (a : α), d.prob a = 1 := by
    intro d a
    have h := d.sum_one
    have hu : (Finset.univ : Finset α) = {a} := by
      ext b; simp [Subsingleton.elim b a]
    rw [hu, Finset.sum_singleton] at h
    exact h
  unfold stepReward codeLen infoContent
  simp [hone]

/-! ### Concrete data and learners on `Fin 2` -/

/-- The data string `0, 1, 1, 1, …`. -/
def x01 : ℕ → Fin 2 := fun i => if i = 0 then 0 else 1

lemma empirical_x01_two (a : Fin 2) : (empirical x01 2 (by norm_num)).prob a = 1 / 2 := by
  have h : symCount x01 2 a = 1 := by fin_cases a <;> decide
  show (symCount x01 2 a : ℝ) / (2 : ℕ) = 1 / 2
  rw [h]; norm_num

/-- The maximum-likelihood learner on `0, 1`: point mass on `0` after one symbol,
    then the empirical law `(1/2, 1/2)`. -/
noncomputable def mlLearner01 : ℕ → FinDist (Fin 2) := fun s =>
  if s ≤ 1 then biasCoin 1 (by norm_num) (by norm_num) else empirical x01 2 (by norm_num)

/-- **`hac` in `stepReward_ml` is load-bearing.**  The genuine maximum-likelihood learner
    on the data `0, 1`, at the step where symbol `1` is first seen: the new model IS the
    empirical law (`hml` holds), yet the reward is negative and differs from
    `(t+1) · KL(p̂ ‖ q_t)`.  The failure is the tree's junk arithmetic `log 0 = 0`
    pricing an "impossible" symbol at zero nats. -/
theorem stepReward_ml_fails_without_ac :
    ∃ (q : ℕ → FinDist (Fin 2)) (x : ℕ → Fin 2) (t : ℕ),
      q (t + 1) = empirical x (t + 1) t.succ_pos ∧
      stepReward q x t < 0 ∧
      stepReward q x t ≠ (t + 1 : ℝ) * klDivD (empirical x (t + 1) t.succ_pos) (q t) := by
  have hl2 : 0 < Real.log 2 := Real.log_pos (by norm_num)
  have hq1 : mlLearner01 1 = biasCoin 1 (by norm_num) (by norm_num) := by simp [mlLearner01]
  have hq2 : mlLearner01 (1 + 1) = empirical x01 2 (by norm_num) := by simp [mlLearner01]
  have hR : stepReward mlLearner01 x01 1 = -(2 * Real.log 2) := by
    unfold stepReward codeLen infoContent
    rw [hq1, hq2]
    simp only [Finset.sum_range_succ, Finset.sum_range_zero, empirical_x01_two]
    simp [x01, biasCoin, Real.log_inv]
    ring
  have hK : klDivD (empirical x01 (1 + 1) (Nat.succ_pos 1)) (mlLearner01 1)
      = -(1 / 2 * Real.log 2) := by
    unfold klDivD
    rw [hq1, Fin.sum_univ_two]
    have e0 := empirical_x01_two 0
    have e1 := empirical_x01_two 1
    simp only [Nat.reduceAdd] at *
    rw [e0, e1]
    simp [biasCoin, Real.log_inv]
  refine ⟨mlLearner01, x01, 1, hq2, ?_, ?_⟩
  · rw [hR]; linarith
  · rw [hR, hK]; intro h; push_cast at h; linarith

/-- **Non-vacuity of `stepReward_ml`**: on the all-zeros stream, a learner moving from the
    fair coin to the empirical law satisfies `hml` and `hac` and earns `log 2 > 0`. -/
theorem stepReward_ml_witness :
    ∃ (q : ℕ → FinDist (Fin 2)) (x : ℕ → Fin 2) (t : ℕ),
      q (t + 1) = empirical x (t + 1) t.succ_pos ∧
      (∀ i, (q t).prob i = 0 → (empirical x (t + 1) t.succ_pos).prob i = 0) ∧
      0 < stepReward q x t := by
  let x : ℕ → Fin 2 := fun _ => 0
  let q : ℕ → FinDist (Fin 2) := fun s =>
    if s = 0 then biasCoin (1/2) (by norm_num) (by norm_num)
    else empirical x 1 (by norm_num)
  have hq0 : q 0 = biasCoin (1/2) (by norm_num) (by norm_num) := by simp [q]
  have hq1 : q (0 + 1) = empirical x 1 (by norm_num) := by simp [q]
  have he : (empirical x 1 (by norm_num)).prob 0 = 1 := by
    have h : symCount x 1 0 = 1 := by decide
    show (symCount x 1 0 : ℝ) / (1 : ℕ) = 1
    rw [h]; norm_num
  refine ⟨q, x, 0, hq1, ?_, ?_⟩
  · intro i hi
    rw [hq0] at hi
    exfalso
    fin_cases i <;> simp [biasCoin] at hi <;> norm_num at hi
  · rw [stepReward_const_data, hq1, he, hq0]
    have : (biasCoin (1/2) (by norm_num) (by norm_num)).prob 0 = 1 / 2 := by simp [biasCoin]
    rw [this]
    have hl2 : 0 < Real.log 2 := Real.log_pos (by norm_num)
    simp [Real.log_inv]
    exact hl2

/-- **`hfull` in `total_reward_eq_static_regret_iff` is load-bearing.**  One observed `0`,
    a learner frozen at the point mass on `1`: the equality side holds (`0 = 0`, again
    through `log 0 = 0`) while the final model is NOT the empirical law. -/
theorem static_regret_iff_fails_without_full_support :
    ∃ (q : ℕ → FinDist (Fin 2)) (x : ℕ → Fin 2) (n : ℕ) (hn : 0 < n),
      (∑ t ∈ range n, stepReward q x t
        = ∑ t ∈ range n, infoContent (q t) (x t) - n * H (empirical x n hn)) ∧
      empirical x n hn ≠ q n := by
  let x : ℕ → Fin 2 := fun _ => 0
  let q : ℕ → FinDist (Fin 2) := fun _ => biasCoin 0 (by norm_num) (by norm_num)
  have he0 : (empirical x 1 (by norm_num)).prob 0 = 1 := by
    have h : symCount x 1 0 = 1 := by decide
    show (symCount x 1 0 : ℝ) / (1 : ℕ) = 1
    rw [h]; norm_num
  have he1 : (empirical x 1 (by norm_num)).prob 1 = 0 := by
    have h : symCount x 1 1 = 0 := by decide
    show (symCount x 1 1 : ℝ) / (1 : ℕ) = 0
    rw [h]; norm_num
  refine ⟨q, x, 1, by norm_num, ?_, ?_⟩
  · have hH : H (empirical x 1 (by norm_num)) = 0 := by
      unfold H; rw [Fin.sum_univ_two, he0, he1]; simp
    rw [hH]
    simp [stepReward_of_no_update, q, x, infoContent, biasCoin]
  · intro h
    have := congrArg (fun d => d.prob 0) h
    simp only [he0] at this
    simp [q, biasCoin] at this

/-! ### S6 question 1, stated in the KL currency of S4.3 -/

lemma lateLearner_pos (t : ℕ) (i : Fin 2) : 0 < (lateLearner t).prob i := by
  unfold lateLearner
  split_ifs <;> fin_cases i <;> simp [biasCoin] <;> norm_num

/-- **The counter-model in KL form.**  On the all-zeros stream the KL improvement
    `KL(p̂‖q_t) − KL(p̂‖q_{t+1})` is strictly SMALLER at step 10 than at step 1, while the
    eq.-(5) reward is strictly LARGER.  The reversal is exactly the history-length factor
    of `stepReward_eq_kl_drop`. -/
theorem reward_not_monotone_in_kl_drop :
    (klDivD (empirical (fun _ => (0 : Fin 2)) (9 + 1) (Nat.succ_pos 9)) (lateLearner 9)
        - klDivD (empirical (fun _ => (0 : Fin 2)) (9 + 1) (Nat.succ_pos 9)) (lateLearner (9 + 1))
      < klDivD (empirical (fun _ => (0 : Fin 2)) (0 + 1) (Nat.succ_pos 0)) (lateLearner 0)
        - klDivD (empirical (fun _ => (0 : Fin 2)) (0 + 1) (Nat.succ_pos 0)) (lateLearner (0 + 1))) ∧
    stepReward lateLearner (fun _ => (0 : Fin 2)) 0
      < stepReward lateLearner (fun _ => (0 : Fin 2)) 9 := by
  obtain ⟨hgain, hrew⟩ := reward_not_monotone_in_improvement
  refine ⟨?_, hrew⟩
  have k0 := stepReward_eq_kl_drop lateLearner (fun _ => (0 : Fin 2)) 0
    (lateLearner_pos 0) (lateLearner_pos (0 + 1))
  have k9 := stepReward_eq_kl_drop lateLearner (fun _ => (0 : Fin 2)) 9
    (lateLearner_pos 9) (lateLearner_pos (9 + 1))
  rw [stepReward_const_data] at k0 k9
  push_cast at k0 k9
  have g9 : Real.log ((lateLearner (9 + 1)).prob 0) - Real.log ((lateLearner 9).prob 0)
      < Real.log ((lateLearner (0 + 1)).prob 0) - Real.log ((lateLearner 0).prob 0) := by
    simpa using hgain
  nlinarith [k0, k9, g9]


/-! ## SKEPTIC additions (c06) -/

/-- A1. `total_reward_eq` has no probabilistic content: it is a telescoping identity for
    ANY real array `l s i` ("loss of model s on datum i"). -/
theorem telescoping_any_array (l : ℕ → ℕ → ℝ) (n : ℕ) :
    ∑ t ∈ range n, (∑ i ∈ range (t + 1), l t i - ∑ i ∈ range (t + 1), l (t + 1) i)
      = ∑ t ∈ range n, l t t - ∑ i ∈ range n, l n i := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [sum_range_succ, ih, sum_range_succ (fun t => l t t)]
    rw [sum_range_succ (fun i => l n i) n]
    ring

/-- The Laplace (add-one) learner on the all-zeros stream, first two models. -/
noncomputable def laplace01 : ℕ → FinDist (Fin 2) := fun t =>
  if t = 0 then biasCoin (1/2) (by norm_num) (by norm_num)
  else biasCoin (2/3) (by norm_num) (by norm_num)

/-- A2. For a genuine Bayesian (Laplace) learner the eq.-(5) reward is NOT
    `(t+1) * KL(posterior ‖ prior)`: the informal "the two measures differ by the history
    length" is false outside the maximum-likelihood plug-in. -/
theorem stepReward_ne_history_times_kl_posterior_prior :
    stepReward laplace01 (fun _ => (0 : Fin 2)) 0
      ≠ ((0 : ℕ) + 1 : ℝ) * klDivD (laplace01 1) (laplace01 0) := by
  have e0 : (laplace01 0).prob 0 = 1 / 2 := by simp [laplace01, biasCoin]
  have e1 : (laplace01 (0 + 1)).prob 0 = 2 / 3 := by simp [laplace01, biasCoin]
  have f0 : (laplace01 0).prob 1 = 1 / 2 := by simp [laplace01, biasCoin]; norm_num
  have f1 : (laplace01 1).prob 1 = 1 / 3 := by simp [laplace01, biasCoin]; norm_num
  have e1' : (laplace01 1).prob 0 = 2 / 3 := by simpa using e1
  rw [stepReward_const_data, e1, e0]
  unfold klDivD
  rw [Fin.sum_univ_two, e1', e0, f1, f0]
  have h1 : Real.log ((2:ℝ)/3) - Real.log (1/2) = Real.log (4/3) := by
    rw [← Real.log_div (by norm_num) (by norm_num)]; norm_num
  have h2 : ((2:ℝ)/3) / (1/2) = 4/3 := by norm_num
  have h3 : ((1:ℝ)/3) / (1/2) = 2/3 := by norm_num
  rw [h1, h2, h3]
  have hp : 0 < Real.log ((4:ℝ)/3) := Real.log_pos (by norm_num)
  have hn : Real.log ((2:ℝ)/3) < 0 := Real.log_neg (by norm_num) (by norm_num)
  intro h
  push_cast at h
  nlinarith

/-- A3. A learner moving AWAY from the data: positive KL between successive models,
    negative eq.-(5) reward.  Sign of reward is not determined by S4.3's KL. -/
noncomputable def awayLearner : ℕ → FinDist (Fin 2) := fun t =>
  if t = 0 then biasCoin (1/2) (by norm_num) (by norm_num)
  else biasCoin (1/4) (by norm_num) (by norm_num)

theorem reward_negative_while_models_differ :
    stepReward awayLearner (fun _ => (0 : Fin 2)) 0 < 0 ∧ awayLearner 1 ≠ awayLearner 0 := by
  have e0 : (awayLearner 0).prob 0 = 1 / 2 := by simp [awayLearner, biasCoin]
  have e1 : (awayLearner (0 + 1)).prob 0 = 1 / 4 := by simp [awayLearner, biasCoin]
  refine ⟨?_, ?_⟩
  · rw [stepReward_const_data, e1, e0]
    have : Real.log ((1:ℝ)/4) < Real.log (1/2) := Real.log_lt_log (by norm_num) (by norm_num)
    push_cast; linarith
  · intro h
    have := congrArg (fun d => d.prob 0) h
    simp only at this
    rw [e0] at this
    have e1' : (awayLearner 1).prob 0 = 1 / 4 := by simpa using e1
    rw [e1'] at this; norm_num at this

/-- A4. `total_reward_le_static_regret` is FALSE without a support hypothesis
    (data 0,1; final model = point mass on 0; junk `log 0 = 0`). -/
theorem static_regret_bound_fails_without_support :
    ∃ (q : ℕ → FinDist (Fin 2)) (x : ℕ → Fin 2) (n : ℕ) (hn : 0 < n),
      ∑ t ∈ range n, infoContent (q t) (x t) - n * H (empirical x n hn)
        < ∑ t ∈ range n, stepReward q x t := by
  refine ⟨fun _ => biasCoin 1 (by norm_num) (by norm_num), x01, 2, by norm_num, ?_⟩
  have hH : H (empirical x01 2 (by norm_num)) = Real.log 2 := by
    unfold H; rw [Fin.sum_univ_two, empirical_x01_two, empirical_x01_two]
    simp [Real.negMulLog, Real.log_inv]; ring
  rw [hH]
  have hl2 : 0 < Real.log 2 := Real.log_pos (by norm_num)
  simp [stepReward_of_no_update, Finset.sum_range_succ, infoContent, biasCoin, x01]
  linarith

/-- A5. Repair: the static-regret bound under absolute continuity only. -/
theorem total_reward_le_static_regret_of_ac (q : ℕ → FinDist α) (x : ℕ → α) (n : ℕ)
    (hn : 0 < n) (hac : ∀ i, (q n).prob i = 0 → (empirical x n hn).prob i = 0) :
    ∑ t ∈ range n, stepReward q x t
      ≤ ∑ t ∈ range n, infoContent (q t) (x t) - n * H (empirical x n hn) := by
  rw [total_reward_eq]
  have h1 : codeLen q x n n = n * crossEntropy (empirical x n hn) (q n) :=
    staticLoss_eq (q n) x n hn
  have h2 := crossEntropy_eq_H_add_kl_of_ac _ _ hac
  have h3 := klDivD_nonneg_of_absolutelyContinuous _ _ hac
  have h4 : (0:ℝ) ≤ n := by positivity
  rw [h1, h2]; nlinarith

/-- A6. The genuine ML learner (q s = empirical law for every s ≥ 1) at a step whose
    newest symbol was seen before: `hac` holds automatically. -/
theorem stepReward_genuine_ml (q : ℕ → FinDist α) (x : ℕ → α) (t : ℕ) (ht : 0 < t)
    (hml : ∀ s (hs : 0 < s), q s = empirical x s hs)
    (hseen : ∃ j < t, x j = x t) :
    stepReward q x t = (t + 1 : ℝ) * klDivD (empirical x (t + 1) t.succ_pos) (empirical x t ht) ∧
    0 ≤ stepReward q x t := by
  have := stepReward_ml q x t (hml _ _) ?_
  · rwa [hml t ht] at this
  · intro i hi
    rw [hml t ht] at hi
    have hc : symCount x t i = 0 := by
      have : (symCount x t i : ℝ) / t = 0 := hi
      have ht' : (t : ℝ) ≠ 0 := by exact_mod_cast ht.ne'
      have := (div_eq_zero_iff.mp this).resolve_right ht'
      exact_mod_cast this
    have hc1 : symCount x (t + 1) i = 0 := by
      unfold symCount at hc ⊢
      rw [Finset.card_eq_zero, Finset.filter_eq_empty_iff] at hc ⊢
      intro j hj
      rcases Nat.lt_succ_iff_lt_or_eq.mp (Finset.mem_range.mp hj) with h | h
      · exact hc (Finset.mem_range.mpr h)
      · obtain ⟨k, hk, hkx⟩ := hseen
        rw [h, ← hkx]; exact hc (Finset.mem_range.mpr hk)
    show (symCount x (t + 1) i : ℝ) / ((t + 1 : ℕ) : ℝ) = 0
    rw [hc1]; simp

end PhysProof.InformationTheory

open PhysProof.InformationTheory in
#print axioms telescoping_any_array
open PhysProof.InformationTheory in
#print axioms stepReward_ne_history_times_kl_posterior_prior
open PhysProof.InformationTheory in
#print axioms reward_negative_while_models_differ
open PhysProof.InformationTheory in
#print axioms static_regret_bound_fails_without_support
open PhysProof.InformationTheory in
#print axioms total_reward_le_static_regret_of_ac
open PhysProof.InformationTheory in
#print axioms stepReward_genuine_ml
