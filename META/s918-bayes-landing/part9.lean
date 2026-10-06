/-! ## Part 9 — the in-class EXPECTED budget (s918)

The open target named in this file's NARRATIVE item (2) through s917, proved in s918.
For a finite class, prior `w`, and a truth `θ` of positive weight and full support,
the expected summed eq.-(5) reward of `bayesLearner` under `(k θ)^n` satisfies
`E[total_n] ≤ log (1 / w θ) + n · log (1 + (A - 1)/n) ≤ log (1 / w θ) + (A - 1)` for every
horizon `n` (`expected_total_reward_le`, `expected_total_reward_le_card`). The other
hypotheses need no support condition.

**Conventions (stated because heartbeat 686 found that the essay's exciting readings
lean on them).** Nats (`infoContent = -Real.log`); real-valued code lengths; the
plug-in model is not charged; the reward is undiscounted (`totalProgress`). "Expected"
means the exact finite sum over `Fin n → α` weighted by `∏ i, (k θ).prob (y i)` at one
fixed horizon `n`: a bound on `sup_n E[total_n]`, not on `E[sup_n total_n]`, and not an
almost-sure statement. Pointwise the total still grows linearly on atypical strings.
The whole-bit (integer code length) convention is not examined.

**Proof.** The pointwise bound drops the `- KL(emp ‖ q_n)` term of
`bayes_total_reward_le_prior_surprisal_add_kl_gap`. One Jensen step at the final time
(`weighted_log_le_log_sum`) and the chi-square identity
`E[∑_a emp(a)²/p(a)] = 1 + (A - 1)/n` (binomial second moment, by induction through
`Fin.consEquiv`) give `E[KL(emp ‖ k θ)] ≤ log (1 + (A - 1)/n)`, and then
`n log (1 + c/n) ≤ c`.

**What this is and is not.** Textbook content: mixture dominance regret, the method of
types, and a chi-square bound on the expected divergence of the empirical law. No
novelty is claimed. The budget is loose. Exact enumeration on small classes (s918
scope, `META/s918-scope/bayes-budget/check_tight.out`, numeric only) found a largest
excess `E[total] - log (1 / w θ)` of about `0.12` for `A = 2` and `0.18` for `A = 3`,
against budgets of `1` and `2`. Only the necessity of some positive term is
kernel-checked (`expected_total_exceeds_prior_surprisal`). Strings are padded to
streams by a default symbol; `totalOn_indep_pad` shows the padding is cosmetic. -/

/-! ### Part 9a — the i.i.d. law on strings of length `n`, as finite sums -/

section IID

variable {α : Type*} [Fintype α]

/-- i.i.d. weight of a length-`n` string under `p`: `∏ i, p (y i)`. -/
noncomputable def iidWeight (p : FinDist α) {n : ℕ} (y : Fin n → α) : ℝ :=
  ∏ i, p.prob (y i)

/-- Expectation under `p^n` of a function of length-`n` strings (a finite sum). -/
noncomputable def iidExp (p : FinDist α) (n : ℕ) (f : (Fin n → α) → ℝ) : ℝ :=
  ∑ y : Fin n → α, iidWeight p y * f y

theorem iidWeight_nonneg (p : FinDist α) {n : ℕ} (y : Fin n → α) : 0 ≤ iidWeight p y :=
  Finset.prod_nonneg fun _ _ => p.nonneg _

/-- The weights sum to one: `Fintype.prod_sum` read backwards. -/
theorem iidWeight_sum_one (p : FinDist α) (n : ℕ) : ∑ y : Fin n → α, iidWeight p y = 1 := by
  unfold iidWeight
  rw [← Fintype.prod_sum (fun (_ : Fin n) (a : α) => p.prob a)]
  simp [p.sum_one]

theorem iidExp_mono (p : FinDist α) (n : ℕ) (f g : (Fin n → α) → ℝ) (h : ∀ y, f y ≤ g y) :
    iidExp p n f ≤ iidExp p n g :=
  Finset.sum_le_sum fun y _ => mul_le_mul_of_nonneg_left (h y) (iidWeight_nonneg p y)

theorem iidExp_const (p : FinDist α) (n : ℕ) (c : ℝ) : iidExp p n (fun _ => c) = c := by
  unfold iidExp
  rw [← Finset.sum_mul, iidWeight_sum_one, one_mul]

theorem iidExp_add (p : FinDist α) (n : ℕ) (f g : (Fin n → α) → ℝ) :
    iidExp p n (fun y => f y + g y) = iidExp p n f + iidExp p n g := by
  unfold iidExp
  rw [← Finset.sum_add_distrib]
  exact Finset.sum_congr rfl fun y _ => by ring

theorem iidExp_const_mul (p : FinDist α) (n : ℕ) (c : ℝ) (f : (Fin n → α) → ℝ) :
    iidExp p n (fun y => c * f y) = c * iidExp p n f := by
  unfold iidExp
  rw [Finset.mul_sum]
  exact Finset.sum_congr rfl fun y _ => by ring

theorem iidExp_sum {ι : Type*} [Fintype ι] (p : FinDist α) (n : ℕ) (f : ι → (Fin n → α) → ℝ) :
    iidExp p n (fun y => ∑ i, f i y) = ∑ i, iidExp p n (f i) := by
  unfold iidExp
  simp_rw [Finset.mul_sum]
  exact Finset.sum_comm

/-- One more symbol: peel the first coordinate (`Fin.consEquiv`). Engine of both moments. -/
theorem iidExp_succ (p : FinDist α) (n : ℕ) (F : (Fin (n + 1) → α) → ℝ) :
    iidExp p (n + 1) F = ∑ b, p.prob b * iidExp p n (fun y => F (Fin.cons b y)) := by
  unfold iidExp
  rw [← Fintype.sum_equiv (Fin.consEquiv (fun _ : Fin (n + 1) => α))
    (fun q => iidWeight p (Fin.cons q.1 q.2 : Fin (n + 1) → α) * F (Fin.cons q.1 q.2)) _
    (fun q => rfl)]
  rw [Fintype.sum_prod_type]
  refine Finset.sum_congr rfl fun b _ => ?_
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun y _ => ?_
  simp only [iidWeight, Fin.prod_univ_succ, Fin.cons_zero, Fin.cons_succ]
  ring

end IID

section Counts

variable {α : Type*} [DecidableEq α]

/-- Count of symbol `a` in a finite string, as a real indicator sum. -/
noncomputable def finCount {n : ℕ} (y : Fin n → α) (a : α) : ℝ :=
  ∑ i, if y i = a then (1 : ℝ) else 0

theorem finCount_cons {n : ℕ} (b : α) (y : Fin n → α) (a : α) :
    finCount (Fin.cons b y : Fin (n + 1) → α) a = (if b = a then 1 else 0) + finCount y a := by
  unfold finCount
  rw [Fin.sum_univ_succ]
  simp only [Fin.cons_zero, Fin.cons_succ]

theorem finCount_zero (y : Fin 0 → α) (a : α) : finCount y a = 0 := by simp [finCount]

/-- Extend a length-`n` string to a stream by a default symbol (only the first `n`
    symbols are ever read by the total at horizon `n`). -/
def padString {n : ℕ} (a0 : α) (y : Fin n → α) : ℕ → α :=
  fun i => if h : i < n then y ⟨i, h⟩ else a0

/-- Bridge to `PrequentialProgress.symCount`. -/
theorem symCount_padString {n : ℕ} (a0 : α) (y : Fin n → α) (a : α) :
    (symCount (padString a0 y) n a : ℝ) = finCount y a := by
  unfold symCount finCount padString
  rw [← Finset.sum_boole, Finset.sum_range]
  refine Finset.sum_congr rfl fun i _ => ?_
  simp [i.isLt]

end Counts

section Moments

variable {α : Type*} [Fintype α] [DecidableEq α]

/-- First moment of a count: `E[N_a] = n p(a)`. -/
theorem iidExp_finCount (p : FinDist α) (n : ℕ) (a : α) :
    iidExp p n (fun y => finCount y a) = n * p.prob a := by
  induction n with
  | zero => simp [finCount_zero, iidExp_const]
  | succ n ih =>
    rw [iidExp_succ]
    simp_rw [finCount_cons, iidExp_add, iidExp_const, ih]
    simp_rw [mul_add, Finset.sum_add_distrib, ← Finset.sum_mul, p.sum_one]
    simp [Finset.sum_ite_eq']
    ring

/-- Second moment of a count: `E[N_a²] = n p(a) + n (n-1) p(a)²`. -/
theorem iidExp_finCount_sq (p : FinDist α) (n : ℕ) (a : α) :
    iidExp p n (fun y => finCount y a ^ 2) = n * p.prob a + n * (n - 1) * p.prob a ^ 2 := by
  induction n with
  | zero => simp [finCount_zero, iidExp_const]
  | succ n ih =>
    rw [iidExp_succ]
    have hsq : ∀ b (y : Fin n → α), finCount (Fin.cons b y : Fin (n + 1) → α) a ^ 2
        = (if b = a then 1 else 0) + (2 * (if b = a then 1 else 0)) * finCount y a
          + finCount y a ^ 2 := by
      intro b y
      rw [finCount_cons]
      split_ifs <;> ring
    simp_rw [hsq, iidExp_add, iidExp_const, iidExp_const_mul, iidExp_finCount, ih]
    simp_rw [mul_add, Finset.sum_add_distrib]
    have e1 : ∑ b, p.prob b * (if b = a then (1 : ℝ) else 0) = p.prob a := by simp
    have e2 : ∑ b, p.prob b * (2 * (if b = a then (1 : ℝ) else 0) * (n * p.prob a))
        = 2 * p.prob a * (n * p.prob a) := by
      simp [Finset.sum_ite_eq']; ring
    have e3 : ∀ c : ℝ, ∑ b, p.prob b * c = c := fun c => by
      rw [← Finset.sum_mul, p.sum_one, one_mul]
    rw [e1, e2, e3, e3]
    push_cast; ring

/-- Chi-square identity: `E[∑_a emp(a)² / p(a)] = 1 + (A - 1)/n` (full support, `n > 0`). -/
theorem iidExp_chiSq (p : FinDist α) (hp : ∀ a, 0 < p.prob a) (n : ℕ) (hn : 0 < n) :
    iidExp p n (fun y => ∑ a, (finCount y a / n) ^ 2 / p.prob a)
      = 1 + ((Fintype.card α : ℝ) - 1) / n := by
  have hn' : (n : ℝ) ≠ 0 := by exact_mod_cast hn.ne'
  rw [iidExp_sum]
  have hterm : ∀ a, iidExp p n (fun y => (finCount y a / n) ^ 2 / p.prob a)
      = 1 / n + ((n : ℝ) - 1) / n * p.prob a := by
    intro a
    have hpa := (hp a).ne'
    have : (fun y : Fin n → α => (finCount y a / n) ^ 2 / p.prob a)
        = fun y => (1 / ((n : ℝ) ^ 2 * p.prob a)) * finCount y a ^ 2 := by
      funext y; field_simp
    rw [this, iidExp_const_mul, iidExp_finCount_sq]
    field_simp
  simp_rw [hterm]
  rw [Finset.sum_add_distrib, ← Finset.mul_sum, p.sum_one, Finset.sum_const, Finset.card_univ,
    nsmul_eq_mul]
  field_simp
  ring

end Moments

/-! ### Part 9b — the expected divergence of the empirical law -/

section KL

variable {α : Type*} [Fintype α] [DecidableEq α]

/-- **Jensen step (the mid form).** `E[KL(emp ‖ p)] ≤ log (1 + (A-1)/n)`. Weights
    `iidWeight y * emp_y(a)` on `(Fin n → α) × α`, points `emp_y(a) / p(a)`; the in-tree
    `weighted_log_le_log_sum` (BayesLearnerProgress.lean:546) does the concavity. -/
theorem iidExp_kl_empirical_le (p : FinDist α) (hp : ∀ a, 0 < p.prob a) (a0 : α) (n : ℕ)
    (hn : 0 < n) :
    iidExp p n (fun y => klDivD (empirical (padString a0 y) n hn) p)
      ≤ Real.log (1 + ((Fintype.card α : ℝ) - 1) / n) := by
  have he' : ∀ (y : Fin n → α) a, (empirical (padString a0 y) n hn).prob a = finCount y a / n :=
    fun y a => by
      change (symCount (padString a0 y) n a : ℝ) / n = _
      rw [symCount_padString]
  have hJ := weighted_log_le_log_sum (ι := (Fin n → α) × α)
    (fun q => iidWeight p q.1 * (empirical (padString a0 q.1) n hn).prob q.2)
    (fun q => (empirical (padString a0 q.1) n hn).prob q.2 / p.prob q.2)
    (fun q => mul_nonneg (iidWeight_nonneg p q.1) ((empirical _ n hn).nonneg _))
    (by
      rw [Fintype.sum_prod_type]
      simp_rw [← Finset.mul_sum, (empirical _ n hn).sum_one, mul_one]
      exact iidWeight_sum_one p n)
    (fun q hq => div_pos (pos_of_mul_pos_right hq (iidWeight_nonneg p q.1)) (hp q.2))
  have hL : iidExp p n (fun y => klDivD (empirical (padString a0 y) n hn) p)
      = ∑ q : (Fin n → α) × α, iidWeight p q.1 * (empirical (padString a0 q.1) n hn).prob q.2
          * Real.log ((empirical (padString a0 q.1) n hn).prob q.2 / p.prob q.2) := by
    rw [Fintype.sum_prod_type]
    unfold iidExp klDivD
    simp_rw [Finset.mul_sum, mul_assoc]
  have hR : ∑ q : (Fin n → α) × α, iidWeight p q.1 * (empirical (padString a0 q.1) n hn).prob q.2
          * ((empirical (padString a0 q.1) n hn).prob q.2 / p.prob q.2)
      = iidExp p n (fun y => ∑ a, (finCount y a / n) ^ 2 / p.prob a) := by
    rw [Fintype.sum_prod_type]
    unfold iidExp
    simp_rw [Finset.mul_sum, he']
    refine Finset.sum_congr rfl fun y _ => Finset.sum_congr rfl fun a _ => ?_
    ring
  rw [hL]
  rw [hR, iidExp_chiSq p hp n hn] at hJ
  exact hJ

omit [DecidableEq α] in
/-- **Chi-square step (cheaper alternative, no Jensen).** Pointwise
    `KL(q ‖ p) ≤ ∑ q²/p - 1` from `log t ≤ t - 1`; then `n E[KL] ≤ A - 1` directly. -/
theorem klDivD_le_chiSq (q p : FinDist α) (hp : ∀ a, 0 < p.prob a) :
    klDivD q p ≤ (∑ a, q.prob a ^ 2 / p.prob a) - 1 := by
  have h : ∀ a, q.prob a * Real.log (q.prob a / p.prob a)
      ≤ q.prob a ^ 2 / p.prob a - q.prob a := by
    intro a
    rcases (q.nonneg a).eq_or_lt with h0 | hpos
    · rw [← h0]; simp
    · have h1 := mul_le_mul_of_nonneg_left
        (Real.log_le_sub_one_of_pos (div_pos hpos (hp a))) hpos.le
      have h2 : q.prob a * (q.prob a / p.prob a - 1) = q.prob a ^ 2 / p.prob a - q.prob a := by
        field_simp
      linarith
  unfold klDivD
  calc ∑ a, q.prob a * Real.log (q.prob a / p.prob a)
      ≤ ∑ a, (q.prob a ^ 2 / p.prob a - q.prob a) := Finset.sum_le_sum fun a _ => h a
    _ = _ := by rw [Finset.sum_sub_distrib, q.sum_one]

/-- `n log (1 + c/n) ≤ c`, from `log t ≤ t - 1`. -/
theorem nat_mul_log_one_add_div_le (c : ℝ) (hc : 0 ≤ c) (n : ℕ) :
    (n : ℝ) * Real.log (1 + c / n) ≤ c := by
  rcases Nat.eq_zero_or_pos n with h0 | hpos
  · subst h0; simpa using hc
  · have hn : (0 : ℝ) < n := by exact_mod_cast hpos
    have h1 : 0 < 1 + c / n := by positivity
    have := Real.log_le_sub_one_of_pos h1
    have h2 : (n : ℝ) * Real.log (1 + c / n) ≤ n * (1 + c / n - 1) :=
      mul_le_mul_of_nonneg_left this hn.le
    have h3 : (n : ℝ) * (1 + c / n - 1) = c := by field_simp; ring
    linarith

end KL

/-! ### Part 9c — the pointwise bound, the target, and the assembly -/

section Target

variable {α Θ : Type*} [Fintype α] [Fintype Θ]

/-- **Pointwise (the critic's `bayes_lifetime_curiosity_le`, not in tree at HEAD).** Drops
    the `- KL(emp ‖ q_n)` term of the landed sharp bound. -/
theorem bayes_total_reward_le_prior_surprisal_add_kl [DecidableEq α] (w : FinDist Θ) (k : Θ → FinDist α)
    (x : ℕ → α) (hev : ∀ t, 0 < seqEvidence w k x t) (θ : Θ) (hw : 0 < w.prob θ)
    (hk : ∀ a, 0 < (k θ).prob a) (n : ℕ) (hn : 0 < n) :
    totalProgress (codeLen (bayesLearner w k x hev) x) n
      ≤ - Real.log (w.prob θ) + n * klDivD (empirical x n hn) (k θ) := by
  have h := bayes_total_reward_le_prior_surprisal_add_kl_gap w k x hev θ hw hk n hn
  have hkl : 0 ≤ klDivD (empirical x n hn) (bayesLearner w k x hev n) :=
    klDivD_nonneg _ _ (bayesLearner_full_support w k x hev θ hw hk n)
  have hn' : (0 : ℝ) ≤ n := by positivity
  nlinarith

/-- The summed reward of the Bayes plug-in learner on the extended string `y`, horizon `n`. -/
noncomputable def totalOn (w : FinDist Θ) (k : Θ → FinDist α) (θ : Θ) (hw : 0 < w.prob θ)
    (hk : ∀ a, 0 < (k θ).prob a) (a0 : α) {n : ℕ} (y : Fin n → α) : ℝ :=
  totalProgress (codeLen (bayesLearner w k (padString a0 y)
    (seqEvidence_pos_of_full_support w k (padString a0 y) θ hw hk)) (padString a0 y)) n

/-- **TARGET (mid form).** For a finite class, prior `w`, truth `θ` of positive weight and
    full support (no support hypothesis on the other hypotheses), and every horizon `n`, the
    expected summed eq.-(5) reward under `(k θ)^n` is at most
    `log (1 / w θ) + n log (1 + (A - 1)/n)`. -/
theorem expected_total_reward_le (w : FinDist Θ) (k : Θ → FinDist α) (θ : Θ)
    (hw : 0 < w.prob θ) (hk : ∀ a, 0 < (k θ).prob a) (a0 : α) (n : ℕ) :
    iidExp (k θ) n (fun y => totalOn w k θ hw hk a0 y)
      ≤ - Real.log (w.prob θ) + n * Real.log (1 + ((Fintype.card α : ℝ) - 1) / n) := by
  classical
  rcases Nat.eq_zero_or_pos n with h0 | hn
  · subst h0
    have hz : ∀ y : Fin 0 → α, totalOn w k θ hw hk a0 y = 0 := fun y => by
      simp [totalOn, totalProgress]
    have hlog : Real.log (w.prob θ) ≤ 0 := Real.log_nonpos (w.nonneg θ) (w.prob_le_one θ)
    simp only [hz, iidExp_const]
    simp only [CharP.cast_eq_zero, zero_mul, add_zero]
    linarith
  · have hpt : ∀ y : Fin n → α, totalOn w k θ hw hk a0 y
        ≤ - Real.log (w.prob θ) + n * klDivD (empirical (padString a0 y) n hn) (k θ) :=
      fun y => bayes_total_reward_le_prior_surprisal_add_kl w k (padString a0 y) _ θ hw hk n hn
    have h1 := iidExp_mono (k θ) n _ _ hpt
    rw [iidExp_add, iidExp_const, iidExp_const_mul] at h1
    have h2 := iidExp_kl_empirical_le (k θ) hk a0 n hn
    have hn' : (0 : ℝ) ≤ n := by positivity
    nlinarith

/-- **TARGET (decision-record form).** `E[total] ≤ log (1 / w θ) + (A - 1)`, every `n`. -/
theorem expected_total_reward_le_card (w : FinDist Θ) (k : Θ → FinDist α) (θ : Θ)
    (hw : 0 < w.prob θ) (hk : ∀ a, 0 < (k θ).prob a) (a0 : α) (n : ℕ) :
    iidExp (k θ) n (fun y => totalOn w k θ hw hk a0 y)
      ≤ - Real.log (w.prob θ) + ((Fintype.card α : ℝ) - 1) := by
  have h := expected_total_reward_le w k θ hw hk a0 n
  have hA : (0 : ℝ) ≤ (Fintype.card α : ℝ) - 1 := by
    have := (k θ).card_pos
    have : (1 : ℝ) ≤ Fintype.card α := by exact_mod_cast this
    linarith
  have := nat_mul_log_one_add_div_le _ hA n
  linarith

/-- The total at horizon `n` reads only `x 0, …, x (n-1)`. Via the headline identity. -/
theorem total_reward_congr (w : FinDist Θ) (k : Θ → FinDist α) (x x' : ℕ → α)
    (hev : ∀ t, 0 < seqEvidence w k x t) (hev' : ∀ t, 0 < seqEvidence w k x' t) (n : ℕ)
    (h : ∀ i, i < n → x i = x' i) :
    totalProgress (codeLen (bayesLearner w k x hev) x) n
      = totalProgress (codeLen (bayesLearner w k x' hev') x') n := by
  have hlik : ∀ θ', lik k x θ' n = lik k x' θ' n := fun θ' =>
    Finset.prod_congr rfl fun i hi => by rw [h i (Finset.mem_range.mp hi)]
  have hev_eq : seqEvidence w k x n = seqEvidence w k x' n := by
    unfold seqEvidence; simp_rw [hlik]
  have hq : bayesLearner w k x hev n = bayesLearner w k x' hev' n := by
    refine FinDist.ext fun a => ?_
    change (∑ θ', w.prob θ' * lik k x θ' n * (k θ').prob a) / seqEvidence w k x n
      = (∑ θ', w.prob θ' * lik k x' θ' n * (k θ').prob a) / seqEvidence w k x' n
    simp_rw [hlik, hev_eq]
  rw [bayes_total_reward_eq, bayes_total_reward_eq, hev_eq]
  congr 1
  unfold codeLen
  rw [hq]
  exact Finset.sum_congr rfl fun i hi => by rw [h i (Finset.mem_range.mp hi)]

/-- **Default-symbol irrelevance (meaning check).** The padding symbol `a0` is cosmetic, so
    the expectation is of the learner's reward, not of an artefact of the padding. -/
theorem totalOn_indep_pad (w : FinDist Θ) (k : Θ → FinDist α) (θ : Θ)
    (hw : 0 < w.prob θ) (hk : ∀ a, 0 < (k θ).prob a) (a0 a1 : α) {n : ℕ} (y : Fin n → α) :
    totalOn w k θ hw hk a0 y = totalOn w k θ hw hk a1 y := by
  unfold totalOn
  exact total_reward_congr w k _ _ _ _ n fun i hi => by simp [padString, hi]

end Target

/-! ### Part 9d — the budget term is necessary: `E[total] > log (1 / w θ)` at `n = 1` -/

section Witness

open PhysProof.InformationTheory.PrequentialProgress (biasCoin)

/-- Prior `(9/10, 1/10)` on two hypotheses. -/
noncomputable def budgetWitnessPrior : FinDist (Fin 2) :=
  biasCoin (9 / 10) (by norm_num) (by norm_num)

/-- Truth `0`: `P(0) = 9/10`; alternative `1`: `P(0) = 1/100`. Both full support. -/
noncomputable def budgetWitnessModels : Fin 2 → FinDist (Fin 2) := fun θ =>
  if θ = 0 then biasCoin (9 / 10) (by norm_num) (by norm_num)
  else biasCoin (1 / 100) (by norm_num) (by norm_num)

theorem budgetWitnessPrior_pos : 0 < budgetWitnessPrior.prob 0 := by
  norm_num [budgetWitnessPrior, biasCoin]

theorem budgetWitnessModels_full : ∀ a, 0 < (budgetWitnessModels 0).prob a := by
  intro a; fin_cases a <;> norm_num [budgetWitnessModels, biasCoin]

/-- The witness learner's summed reward on a padded string (an abbreviation for
    `totalOn` at the witness class, truth `0`, padding symbol `0`). -/
noncomputable abbrev budgetWitnessTotal {n : ℕ} (y : Fin n → Fin 2) : ℝ :=
  totalOn budgetWitnessPrior budgetWitnessModels 0 budgetWitnessPrior_pos
    budgetWitnessModels_full 0 y

theorem iidExp_zero {α : Type*} [Fintype α] (p : FinDist α)
    (f : (Fin 0 → α) → ℝ) : iidExp p 0 f = f Fin.elim0 := by
  unfold iidExp iidWeight
  rw [Fintype.sum_unique]
  simp only [Finset.univ_eq_empty, Finset.prod_empty, one_mul]
  congr 1

/-- The total at horizon 1 on a string whose first symbol is `b`:
    `log (∑_θ w θ k_θ(b)² / ξ(b)²)`. -/
theorem total_reward_one {α Θ : Type*} [Fintype α] [Fintype Θ]
    (w : FinDist Θ) (k : Θ → FinDist α) (x : ℕ → α) (hev : ∀ t, 0 < seqEvidence w k x t) :
    totalProgress (codeLen (bayesLearner w k x hev) x) 1
      = - Real.log (∑ θ, w.prob θ * (k θ).prob (x 0))
        + Real.log ((∑ θ, w.prob θ * (k θ).prob (x 0) * (k θ).prob (x 0))
            / ∑ θ, w.prob θ * (k θ).prob (x 0)) := by
  rw [bayes_total_reward_eq]
  have hs : seqEvidence w k x 1 = ∑ θ, w.prob θ * (k θ).prob (x 0) := by
    unfold seqEvidence lik; simp
  have hc : codeLen (bayesLearner w k x hev) x 1 1
      = - Real.log ((∑ θ, w.prob θ * (k θ).prob (x 0) * (k θ).prob (x 0))
            / ∑ θ, w.prob θ * (k θ).prob (x 0)) := by
    unfold codeLen infoContent
    simp only [Finset.sum_range_one]
    change - Real.log ((∑ θ, w.prob θ * lik k x θ 1 * (k θ).prob (x 0)) / seqEvidence w k x 1) = _
    rw [hs]
    unfold lik; simp
  rw [hs, hc]; ring

/-- **Necessity witness (kernel-checked).** In this in-class instance the expected summed
    reward after ONE symbol already exceeds the prior surprisal `log (1 / w θ)`; so the
    `(A - 1)`-type term of the target cannot be dropped. -/
theorem expected_total_exceeds_prior_surprisal :
    - Real.log (budgetWitnessPrior.prob 0)
      < iidExp (budgetWitnessModels 0) 1 (fun y => budgetWitnessTotal y) := by
  rw [iidExp_succ]
  simp only [iidExp_zero]
  unfold budgetWitnessTotal totalOn
  simp only [total_reward_one]
  have hx : ∀ b : Fin 2, padString (0 : Fin 2) (Fin.cons b Fin.elim0 : Fin 1 → Fin 2) 0 = b := by
    intro b; simp [padString]
  simp only [hx, Fin.sum_univ_two]
  norm_num [budgetWitnessPrior, budgetWitnessModels, biasCoin]
  have h1 : Real.log ((72901 / 81100 : ℝ) ^ 9 * (1189 / 2100) * (9 / 10) ^ 10
        / ((811 / 1000) ^ 9 * (189 / 1000)))
      = 9 * Real.log (72901 / 81100) + Real.log (1189 / 2100) + 10 * Real.log (9 / 10)
        - (9 * Real.log (811 / 1000) + Real.log (189 / 1000)) := by
    rw [Real.log_div (by norm_num) (by norm_num), Real.log_mul (by norm_num) (by norm_num),
      Real.log_mul (by norm_num) (by norm_num), Real.log_mul (by norm_num) (by norm_num),
      Real.log_pow, Real.log_pow, Real.log_pow]
    push_cast; ring
  have h2 : 0 < Real.log ((72901 / 81100 : ℝ) ^ 9 * (1189 / 2100) * (9 / 10) ^ 10
        / ((811 / 1000) ^ 9 * (189 / 1000))) := Real.log_pos (by norm_num)
  linarith

/-- Sandwich at the witness: `log (10/9) < E[total_1] ≤ log (10/9) + 1`. The target applies
    to the witness class (its hypotheses are instantiated, not vacuous). -/
example : - Real.log (budgetWitnessPrior.prob 0)
      < iidExp (budgetWitnessModels 0) 1 (fun y => budgetWitnessTotal y)
    ∧ iidExp (budgetWitnessModels 0) 1 (fun y => budgetWitnessTotal y)
      ≤ - Real.log (budgetWitnessPrior.prob 0) + ((Fintype.card (Fin 2) : ℝ) - 1) :=
  ⟨expected_total_exceeds_prior_surprisal,
    expected_total_reward_le_card budgetWitnessPrior budgetWitnessModels 0
      budgetWitnessPrior_pos budgetWitnessModels_full 0 1⟩

/-- Mutation control: the target with the `(A - 1)` budget deleted is kernel-refuted. -/
example : ¬ (∀ n, iidExp (budgetWitnessModels 0) n (fun y => budgetWitnessTotal y)
    ≤ - Real.log (budgetWitnessPrior.prob 0)) := fun h =>
  absurd (h 1) (not_le.mpr expected_total_exceeds_prior_surprisal)

end Witness
