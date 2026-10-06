/-
s918 scout (Claude Opus): decomposition plan for decision s917-inclass-expected-bayes-budget.
Scratch file under META/; NOT part of the build. Key lemmas carry `sorry`; the assembly
(`expected_total_reward_le`, `expected_total_reward_le_card`) is proved FROM them, so a clean
compile shows the decomposition composes. Conventions are the module's, unchanged:
nats (`infoContent = -Real.log`), real-valued code lengths, plug-in model uncharged,
undiscounted `totalProgress`, expectation = exact finite sum over `Fin n → α` weighted by
`∏ i, (k θ).prob (y i)`.
-/
import PhysProof.Foundations.InformationTheory.BayesLearnerProgress

set_option autoImplicit false
set_option linter.style.longLine false

namespace S918Scope.BayesBudget

open Real Finset
open PhysProof.InformationTheory
open PhysProof.InformationTheory.BayesLearnerProgress
open PhysProof.InformationTheory.CompressionProgress (stepReward totalProgress)
open PhysProof.InformationTheory.PrequentialProgress (symCount empirical codeLen)

/-! ## Part A — i.i.d. law on strings of length `n`, as finite sums (no measure theory) -/

section IID

variable {α : Type*} [Fintype α] [DecidableEq α]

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

/-- One more symbol: peel the first coordinate (`Fin.consEquiv`). Engine of both moments. -/
theorem iidExp_succ (p : FinDist α) (n : ℕ) (F : (Fin (n + 1) → α) → ℝ) :
    iidExp p (n + 1) F = ∑ b, p.prob b * iidExp p n (fun y => F (Fin.cons b y)) := by
  sorry -- NOTE: Fintype.sum_equiv (Fin.consEquiv _).symm, Fin.prod_univ_succ, cons_zero/succ; est. 15-25 lines

/-- Count of symbol `a` in a finite string, as a real indicator sum. -/
noncomputable def cnt {n : ℕ} (y : Fin n → α) (a : α) : ℝ :=
  ∑ i, if y i = a then (1 : ℝ) else 0

/-- Extend a length-`n` string to a stream by a default symbol (only the first `n`
    symbols are ever read by the total at horizon `n`). -/
def extend {n : ℕ} (a0 : α) (y : Fin n → α) : ℕ → α :=
  fun i => if h : i < n then y ⟨i, h⟩ else a0

/-- Bridge to `PrequentialProgress.symCount`. -/
theorem symCount_extend {n : ℕ} (a0 : α) (y : Fin n → α) (a : α) :
    (symCount (extend a0 y) n a : ℝ) = cnt y a := by
  sorry -- NOTE: Finset.sum_boole + Finset.sum_range (range n ↔ Fin n) + dif_pos; est. 10-15 lines

/-- First moment of a count: `E[N_a] = n p(a)`. -/
theorem iidExp_cnt (p : FinDist α) (n : ℕ) (a : α) :
    iidExp p n (fun y => cnt y a) = n * p.prob a := by
  sorry -- NOTE: induction on n via iidExp_succ; cnt (Fin.cons b y) a = [b = a] + cnt y a; est. 20-30 lines

/-- Second moment of a count: `E[N_a²] = n p(a) + n (n-1) p(a)²`. -/
theorem iidExp_cnt_sq (p : FinDist α) (n : ℕ) (a : α) :
    iidExp p n (fun y => cnt y a ^ 2) = n * p.prob a + n * (n - 1) * p.prob a ^ 2 := by
  sorry -- NOTE: induction on n via iidExp_succ + iidExp_cnt; [b=a]^2 = [b=a]; est. 25-40 lines

/-- Chi-square identity: `E[∑_a emp(a)² / p(a)] = 1 + (A - 1)/n` (full support, `n > 0`). -/
theorem iidExp_chiSq (p : FinDist α) (hp : ∀ a, 0 < p.prob a) (n : ℕ) (hn : 0 < n) :
    iidExp p n (fun y => ∑ a, (cnt y a / n) ^ 2 / p.prob a)
      = 1 + ((Fintype.card α : ℝ) - 1) / n := by
  sorry -- NOTE: swap sums (iidExp of a finite sum), iidExp_const_mul, iidExp_cnt_sq, p.sum_one, field_simp; est. 20-30 lines

end IID

/-! ## Part B — expected divergence of the empirical law -/

section KL

variable {α : Type*} [Fintype α] [DecidableEq α]

/-- **Jensen step (the mid form).** `E[KL(emp ‖ p)] ≤ log (1 + (A-1)/n)`. Weights
    `iidWeight y * emp_y(a)` on `(Fin n → α) × α`, points `emp_y(a) / p(a)`; the in-tree
    `weighted_log_le_log_sum` (BayesLearnerProgress.lean:546) does the concavity. -/
theorem iidExp_kl_empirical_le (p : FinDist α) (hp : ∀ a, 0 < p.prob a) (a0 : α) (n : ℕ)
    (hn : 0 < n) :
    iidExp p n (fun y => klDivD (empirical (extend a0 y) n hn) p)
      ≤ Real.log (1 + ((Fintype.card α : ℝ) - 1) / n) := by
  sorry -- NOTE: weighted_log_le_log_sum on ι := (Fin n → α) × α, Fintype.sum_prod_type, symCount_extend, iidExp_chiSq; est. 40-60 lines

/-- **Chi-square step (cheaper alternative, no Jensen).** Pointwise
    `KL(q ‖ p) ≤ ∑ q²/p - 1` from `log t ≤ t - 1`; then `n E[KL] ≤ A - 1` directly. -/
theorem klDivD_le_chiSq (q p : FinDist α) (hp : ∀ a, 0 < p.prob a) :
    klDivD q p ≤ (∑ a, q.prob a ^ 2 / p.prob a) - 1 := by
  sorry -- NOTE: per term q log(q/p) ≤ q (q/p - 1) via Real.log_le_sub_one_of_pos (q = 0 trivial); est. 15-20 lines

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

/-! ## Part C — pointwise bound, target, assembly -/

section Target

variable {α Θ : Type*} [Fintype α] [DecidableEq α] [Fintype Θ]

/-- **Pointwise (the critic's `bayes_lifetime_curiosity_le`, not in tree at HEAD).** Drops
    the `- KL(emp ‖ q_n)` term of the landed sharp bound. -/
theorem bayes_total_reward_le_prior_surprisal_add_kl (w : FinDist Θ) (k : Θ → FinDist α)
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
  totalProgress (codeLen (bayesLearner w k (extend a0 y)
    (seqEvidence_pos_of_full_support w k (extend a0 y) θ hw hk)) (extend a0 y)) n

/-- **TARGET (mid form).** For a finite class, prior `w`, truth `θ` of positive weight and
    full support (no support hypothesis on the other hypotheses), and every horizon `n`, the
    expected summed eq.-(5) reward under `(k θ)^n` is at most
    `log (1 / w θ) + n log (1 + (A - 1)/n)`. -/
theorem expected_total_reward_le (w : FinDist Θ) (k : Θ → FinDist α) (θ : Θ)
    (hw : 0 < w.prob θ) (hk : ∀ a, 0 < (k θ).prob a) (a0 : α) (n : ℕ) :
    iidExp (k θ) n (fun y => totalOn w k θ hw hk a0 y)
      ≤ - Real.log (w.prob θ) + n * Real.log (1 + ((Fintype.card α : ℝ) - 1) / n) := by
  rcases Nat.eq_zero_or_pos n with h0 | hn
  · subst h0
    have hz : ∀ y : Fin 0 → α, totalOn w k θ hw hk a0 y = 0 := fun y => by
      simp [totalOn, totalProgress]
    have hlog : Real.log (w.prob θ) ≤ 0 := Real.log_nonpos (w.nonneg θ) (w.prob_le_one θ)
    simp only [hz, iidExp_const]
    simp only [CharP.cast_eq_zero, zero_mul, add_zero]
    linarith
  · have hpt : ∀ y : Fin n → α, totalOn w k θ hw hk a0 y
        ≤ - Real.log (w.prob θ) + n * klDivD (empirical (extend a0 y) n hn) (k θ) :=
      fun y => bayes_total_reward_le_prior_surprisal_add_kl w k (extend a0 y) _ θ hw hk n hn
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

/-- **Default-symbol irrelevance (meaning check, optional).** The total at horizon `n` reads
    only the first `n` symbols, so `a0` is cosmetic. Needed so that the expectation is an
    expectation of the learner's reward, not of an artefact of the padding. -/
theorem totalOn_indep_default (w : FinDist Θ) (k : Θ → FinDist α) (θ : Θ)
    (hw : 0 < w.prob θ) (hk : ∀ a, 0 < (k θ).prob a) (a0 a1 : α) {n : ℕ} (y : Fin n → α) :
    totalOn w k θ hw hk a0 y = totalOn w k θ hw hk a1 y := by
  sorry -- NOTE: lik/seqEvidence/bayesPred at t ≤ n read x i only for i < t; congr on range n; est. 30-50 lines

end Target

/-! ## Part D — the (A-1)-type term is necessary: `E[total] > log (1 / w θ)` at `n = 1` -/

/-- Necessity witness, numeric only here (see check_tight.py): truth `(9/10, 1/10)`,
    `w θ = 9/10`, alternative `(1/100, 99/100)`, `n = 1`:
    `E[total_1] = (9/10) log (729010/657721) + (1/10) log (11890/3969) > log (10/9)`.
    The rational core (the whole content after the closed form) is kernel-checked here: -/
example : ((10 : ℝ) / 9) ^ 10 < (729010 / 657721 : ℝ) ^ 9 * (11890 / 3969) := by norm_num

#check @expected_total_reward_le
#check @expected_total_reward_le_card
#print axioms expected_total_reward_le_card

end S918Scope.BayesBudget
