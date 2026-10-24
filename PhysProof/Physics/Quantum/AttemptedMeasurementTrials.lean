/- @dashboard
id: attempted_measurement_trials
label: Attempted measurements, losses and retained counts
domain: quantum_info
phase: 3
difficulty: medium
blocks: qd_attempted_trials_bridge
blockedBy: binary_readout_channel
desc: Derives exact count probabilities from independent three-outcome attempts.
relevance: Attempted and retained copies have different resource laws.
ref: Chen et al. (2019), experimental context; finite attempted-trial law derived here
url: https://arxiv.org/html/1808.07388v2
-/
/- PLAIN
Each attempted measurement can report yes, report no, or be discarded.
The number retained is random even when the number attempted is fixed.
We derive its exact law and the joint probability of retaining only yes results.
confidence: 100
breaks: Independent copies and a fixed instrument are assumed; loss calibration is separate.
-/
import PhysProof.Physics.Quantum.BinaryReadoutChannel
import Mathlib.Data.Nat.Choose.Sum

/-!
The three-outcome law is retained throughout the experiment. A fixed number
of attempts is not identified with a fixed number of retained copies or an
unbounded stopping protocol. The product constructor represents fresh iid
copies, not repeated disturbance of a single state. The all-yes condition at
retained count zero is vacuous and is not a witness decision.
-/
set_option autoImplicit false
set_option relaxedAutoImplicit false
open scoped BigOperators
noncomputable section
namespace PhysProof.AttemptedMeasurementTrials
open RepeatedMeasurementWitness BinaryReadoutChannel

def Sample : ℕ → Type
  | 0 => Unit
  | n+1 => Option Bool × Sample n

instance sampleFintype : (n : ℕ) → Fintype (Sample n)
  | 0 => inferInstanceAs (Fintype Unit)
  | n+1 => letI := sampleFintype n; inferInstanceAs (Fintype (Option Bool × Sample n))

instance sampleDecidableEq : (n : ℕ) → DecidableEq (Sample n)
  | 0 => inferInstanceAs (DecidableEq Unit)
  | n+1 => letI := sampleDecidableEq n; inferInstanceAs (DecidableEq (Option Bool × Sample n))

theorem sum_sample_zero (f : Sample 0 → ℝ) : (∑ s, f s) = f () := by
  exact Fintype.sum_unique (ι := Unit) f

theorem sum_sample_succ (n : ℕ) (f : Sample (n + 1) → ℝ) :
    (∑ s, f s) = (∑ s : Sample n, f (none,s)) +
      (∑ s : Sample n, f (some true,s)) + (∑ s : Sample n, f (some false,s)) := by
  have hsum (g : Option Bool × Sample n → ℝ) :
      (∑ s, g s) = (∑ s : Sample n, g (none, s)) +
        (∑ s : Sample n, g (some true, s)) + (∑ s : Sample n, g (some false, s)) := by
    rw [Fintype.sum_prod_type, Fintype.sum_option, Fintype.sum_bool]
    ring
  exact hsum f

def attempts (D : ProbDistribution (Option Bool)) : (n : ℕ) → ProbDistribution (Sample n)
  | 0 => ProbDistribution.constant ()
  | n+1 => D.prod (attempts D n)

theorem attempt_sum (D : ProbDistribution (Option Bool)) (n : ℕ)
    (f : Sample (n + 1) → ℝ) :
    (∑ s, (attempts D (n+1) s : ℝ)*f s) =
      (D none : ℝ)*(∑ s : Sample n, (attempts D n s : ℝ)*f (none,s)) +
      (D (some true) : ℝ)*(∑ s : Sample n, (attempts D n s : ℝ)*f (some true,s)) +
      (D (some false) : ℝ)*(∑ s : Sample n, (attempts D n s : ℝ)*f (some false,s)) := by
  rw [sum_sample_succ]
  change (∑ s : Sample n, ((D none : ℝ)*(attempts D n s : ℝ))*f (none,s)) +
      (∑ s : Sample n, ((D (some true) : ℝ)*(attempts D n s : ℝ))*f (some true,s)) +
      (∑ s : Sample n, ((D (some false) : ℝ)*(attempts D n s : ℝ))*f (some false,s)) = _
  simp only [mul_assoc, ← Finset.mul_sum]

def retainedCount : {n : ℕ} → Sample n → ℕ
  | 0, _ => 0
  | _+1, (none, s) => retainedCount s
  | _+1, (some _, s) => retainedCount s + 1

def noRetainedFalse : {n : ℕ} → Sample n → Prop
  | 0, _ => True
  | _+1, (none, s) => noRetainedFalse s
  | _+1, (some b, s) => b = true ∧ noRetainedFalse s

theorem retainedCount_le {n : ℕ} (s : Sample n) : retainedCount s ≤ n := by
  induction n with
  | zero => simp [retainedCount]
  | succ n ih =>
    rcases s with ⟨o,s⟩
    cases o with
    | none => exact (ih s).trans (Nat.le_succ n)
    | some b => exact Nat.succ_le_succ (ih s)

def indicator (P : Prop) : ℝ := by
  classical
  exact if P then 1 else 0

theorem indicator_congr {P Q : Prop} (h : P ↔ Q) : indicator P = indicator Q :=
  congrArg indicator (propext h)

theorem eventMass_indicator {α : Type*} [Fintype α]
    (D : ProbDistribution α) (E : α → Prop) :
    eventMass D E = ∑ s, (D s : ℝ)*indicator (E s) := rfl

def countMass (D : ProbDistribution (Option Bool)) (n k : ℕ) : ℝ :=
  eventMass (attempts D n) (fun s => retainedCount s = k)

def cleanMass (D : ProbDistribution (Option Bool)) (n k : ℕ) : ℝ :=
  eventMass (attempts D n) (fun s => retainedCount s = k ∧ noRetainedFalse s)

/-- An unnormalized two-symbol count polynomial; actual event identities follow below. -/
def countWeight (a b : ℝ) : ℕ → ℕ → ℝ
  | 0, k => if k = 0 then 1 else 0
  | n+1, 0 => b * countWeight a b n 0
  | n+1, k+1 => a * countWeight a b n k + b * countWeight a b n (k+1)

theorem countWeight_binomial (a b : ℝ) (n k : ℕ) :
    countWeight a b n k = (n.choose k : ℝ) * a^k * b^(n-k) := by
  induction n generalizing k with
  | zero => cases k <;> simp [countWeight]
  | succ n ih =>
    cases k with
    | zero => simp [countWeight, ih, pow_succ]; ring
    | succ k =>
      rw [countWeight, ih, ih]
      by_cases hkn : k < n
      · have hs : n-k = (n-(k+1))+1 := by omega
        rw [Nat.choose_succ_succ]
        push_cast
        rw [hs, pow_succ, pow_succ]
        ring
      · by_cases he : k = n
        · subst k
          simp [pow_succ, mul_comm]
        · have hk : n < k := by omega
          rw [Nat.choose_eq_zero_of_lt hk,
            Nat.choose_eq_zero_of_lt (by omega : n < k+1),
            Nat.choose_eq_zero_of_lt (by omega : n+1 < k+1)]
          norm_num

theorem countMass_zero (D : ProbDistribution (Option Bool)) (k : ℕ) :
    countMass D 0 k = if k=0 then 1 else 0 := by
  cases k <;> simp [countMass, eventMass, sum_sample_zero, attempts, retainedCount]

theorem cleanMass_zero (D : ProbDistribution (Option Bool)) (k : ℕ) :
    cleanMass D 0 k = if k=0 then 1 else 0 := by
  cases k <;> simp [cleanMass, eventMass, sum_sample_zero, attempts, retainedCount, noRetainedFalse]

theorem countMass_succ_zero (D : ProbDistribution (Option Bool)) (n : ℕ) :
    countMass D (n+1) 0 = (D none : ℝ) * countMass D n 0 := by
  classical
  unfold countMass eventMass
  rw [attempt_sum]
  simp [retainedCount]
  apply Or.inl
  apply Finset.sum_congr rfl
  intro s _
  change (attempts D n s : ℝ) *
      (@ite ℝ (retainedCount s = 0) (Classical.propDecidable _) 1 0) =
    if retainedCount s = 0 then (attempts D n s : ℝ) else 0
  split_ifs <;> simp

theorem cleanMass_succ_zero (D : ProbDistribution (Option Bool)) (n : ℕ) :
    cleanMass D (n+1) 0 = (D none : ℝ) * cleanMass D n 0 := by
  classical
  unfold cleanMass eventMass
  rw [attempt_sum]
  simp [retainedCount, noRetainedFalse]
  apply Or.inl
  apply Finset.sum_congr rfl
  intro s _
  change (attempts D n s : ℝ) *
      (@ite ℝ (retainedCount s = 0 ∧ noRetainedFalse s) (Classical.propDecidable _) 1 0) =
    if retainedCount s = 0 ∧ noRetainedFalse s then (attempts D n s : ℝ) else 0
  split_ifs <;> simp

theorem countMass_succ (D : ProbDistribution (Option Bool)) (n k : ℕ) :
    countMass D (n+1) (k+1) =
      ((D (some true) : ℝ)+(D (some false) : ℝ))*countMass D n k +
        (D none : ℝ)*countMass D n (k+1) := by
  unfold countMass eventMass
  rw [attempt_sum]
  simp only [retainedCount, Nat.add_right_cancel_iff]
  ring

theorem cleanMass_succ (D : ProbDistribution (Option Bool)) (n k : ℕ) :
    cleanMass D (n+1) (k+1) =
      (D (some true) : ℝ)*cleanMass D n k + (D none : ℝ)*cleanMass D n (k+1) := by
  have hy (s : Sample n) :
      indicator (retainedCount (show Sample (n+1) from (some true,s)) = k+1 ∧
          noRetainedFalse (show Sample (n+1) from (some true,s))) =
        indicator (retainedCount s = k ∧ noRetainedFalse s) := by
    apply indicator_congr
    simp [retainedCount, noRetainedFalse]
  have hn (s : Sample n) :
      indicator (retainedCount (show Sample (n+1) from (some false,s)) = k+1 ∧
          noRetainedFalse (show Sample (n+1) from (some false,s))) = 0 := by
    simp [indicator, noRetainedFalse]
  unfold cleanMass
  simp only [eventMass_indicator]
  rw [attempt_sum]
  simp_rw [hy, hn]
  simp only [mul_zero, Finset.sum_const_zero, add_zero]
  exact add_comm _ _

theorem countMass_eq (D : ProbDistribution (Option Bool)) (n k : ℕ) :
    countMass D n k = countWeight
      ((D (some true) : ℝ)+(D (some false) : ℝ)) (D none : ℝ) n k := by
  induction n generalizing k with
  | zero => exact countMass_zero D k
  | succ n ih =>
    cases k with
    | zero => rw [countMass_succ_zero, countWeight, ih]
    | succ k => rw [countMass_succ, countWeight, ih, ih]

theorem cleanMass_eq (D : ProbDistribution (Option Bool)) (n k : ℕ) :
    cleanMass D n k = countWeight (D (some true) : ℝ) (D none : ℝ) n k := by
  induction n generalizing k with
  | zero => exact cleanMass_zero D k
  | succ n ih =>
    cases k with
    | zero => rw [cleanMass_succ_zero, countWeight, ih]
    | succ k => rw [cleanMass_succ, countWeight, ih, ih]

/-- The actual full outcome law remains normalized, including losses. -/
theorem attempts_normalized (D : ProbDistribution (Option Bool)) (n : ℕ) :
    ∑ s, (attempts D n s : ℝ) = 1 := (attempts D n).normalized

theorem countMass_nonneg (D : ProbDistribution (Option Bool)) (n k : ℕ) :
    0 ≤ countMass D n k := by
  classical
  apply Finset.sum_nonneg
  intro s _
  exact mul_nonneg Prob.zero_le_coe (by split_ifs <;> norm_num)

/-- The distribution of the retained count itself also has total mass one. -/
theorem countMass_normalized (D : ProbDistribution (Option Bool)) (n : ℕ) :
    ∑ k ∈ Finset.range (n+1), countMass D n k = 1 := by
  have ht := D.normalized
  simp only [Fintype.sum_option, Fintype.sum_bool] at ht
  simp_rw [countMass_eq, countWeight_binomial]
  calc
    _ = (((D (some true) : ℝ)+(D (some false) : ℝ))+(D none : ℝ))^n := by
      rw [add_pow]
      apply Finset.sum_congr rfl
      intro k _
      ring
    _ = 1 := by rw [show ((D (some true) : ℝ)+(D (some false) : ℝ))+
        (D none : ℝ) = 1 by linarith]; simp

variable {d : Type*} [Fintype d] [DecidableEq d]

def measuredAttempts (Λ : POVM Bool d) (ρ : MState d) (r : Retention) (n : ℕ) :=
  attempts ((lossy Λ r).measure ρ) n

theorem lossy_count (Λ : POVM Bool d) (ρ : MState d) (r : Retention) (n k : ℕ) :
    countMass ((lossy Λ r).measure ρ) n k =
      (n.choose k : ℝ) * (retention Λ ρ r)^k * (1-retention Λ ρ r)^(n-k) := by
  rw [countMass_eq, countWeight_binomial]
  have hd : ((lossy Λ r).measure ρ none : ℝ) = 1-retention Λ ρ r := by
    rw [loss_discard, retention_eq]; ring
  rw [hd]
  rfl

theorem lossy_clean (Λ : POVM Bool d) (ρ : MState d) (r : Retention) (n k : ℕ) :
    cleanMass ((lossy Λ r).measure ρ) n k =
      (n.choose k : ℝ) * (r.yes*yesProbability Λ ρ)^k *
        (1-retention Λ ρ r)^(n-k) := by
  rw [cleanMass_eq, countWeight_binomial, loss_yes, loss_discard, retention_eq]
  congr 2
  ring

/-- Resource availability times the conditional-label factor. This is an identity
of unconditioned event masses; dividing by countMass needs its own positivity. -/
theorem retained_factorization (Λ : POVM Bool d) (ρ : MState d) (r : Retention)
    (hD : 0 < retention Λ ρ r) (n k : ℕ) :
    cleanMass ((lossy Λ r).measure ρ) n k =
      countMass ((lossy Λ r).measure ρ) n k * (retained Λ ρ r hD true : ℝ)^k := by
  rw [lossy_clean, lossy_count, retained_yes, div_pow]
  field_simp [ne_of_gt hD]

theorem fair_factorization (Λ : POVM Bool d) (ρ : MState d) (r : Retention)
    (he : r.yes = r.no) (hD : 0 < retention Λ ρ r) (n k : ℕ) :
    cleanMass ((lossy Λ r).measure ρ) n k =
      countMass ((lossy Λ r).measure ρ) n k * (yesProbability Λ ρ)^k := by
  rw [retained_factorization Λ ρ r hD, equal_retention Λ ρ r hD he]

theorem no_detection (Λ : POVM Bool d) (ρ : MState d) (r : Retention) (n : ℕ) :
    countMass ((lossy Λ r).measure ρ) n 0 = (1-retention Λ ρ r)^n := by
  simp [lossy_count]

/-- A strictly interior efficiency gives every feasible retained count positive mass. -/
theorem count_positive (Λ : POVM Bool d) (ρ : MState d) (r : Retention)
    (hD : 0 < retention Λ ρ r) (hD1 : retention Λ ρ r < 1) (n k : ℕ) (hk : k ≤ n) :
    0 < countMass ((lossy Λ r).measure ρ) n k := by
  rw [lossy_count]
  exact mul_pos (mul_pos (by exact_mod_cast Nat.choose_pos hk) (pow_pos hD _))
    (pow_pos (sub_pos.mpr hD1) _)

#check retained_factorization
#check lossy_count
assert_pure_kernel attempts
assert_pure_kernel attempts_normalized
assert_pure_kernel countMass_nonneg
assert_pure_kernel countMass_normalized
assert_pure_kernel countWeight_binomial
assert_pure_kernel retainedCount_le
assert_pure_kernel countMass_eq
assert_pure_kernel cleanMass_eq
assert_pure_kernel lossy_count
assert_pure_kernel lossy_clean
assert_pure_kernel retained_factorization
assert_pure_kernel fair_factorization
assert_pure_kernel no_detection
assert_pure_kernel count_positive
end PhysProof.AttemptedMeasurementTrials
