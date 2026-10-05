import Mathlib
import PhysProof.Foundations.AlgorithmicInfo.KolmogorovComplexity
import PhysProof.Foundations.InformationTheory.ShannonEntropy

/-! Scoping file (PROBER, candidate c11, 2026-10-04). Not a tracked module.

Schmidhuber 2009 (J. SICE 48(1) 21-32), S3.5: "A vision-based agent that always stays in the dark
will experience an extremely compressible, soon totally predictable history of unchanging visual
inputs. ... In both cases the data is boring as it does not allow for further compression
progress."  S3.13: "Once a joke is known, however, it is not funny any more, because additional
compression progress is impossible."

Part 1 (dark room, real-valued code lengths in nats): Laplace learner, frozen-parameter log-loss
  codes.  Every step pays; step reward at most 1/(t+3); lifetime total has a closed form, sits in
  [log(n+1) - 1, log(n+1)], is unbounded, and is below 22 nats over 3e9 steps.
Part 2 (tie to in-tree `FinDist` / `infoContent`).
Part 3 (joke, integer code lengths): strict-progress steps + remaining length <= initial length;
  with a Kolmogorov floor in bits (`joke_budget`); progress exactly zero after finitely many steps.
  Non-vacuity of `joke_budget` WITH a strict descent is a compiled witness.
Part 4 (joke, real code lengths): the same sentence is FALSE (kernel-checked refutation);
  the true law is progress -> 0 with a finite budget.
Part 5 (no monotonicity): counter-models for the count law and the clipped progress.

Assembled from designer files design_adversary_04_darkroom_joke.lean, _07_intree_ties.lean,
design_algorithmic_core_05_observer_joke_self.lean (part I); new in this file are marked NEW. -/

set_option autoImplicit false

namespace SchmidhuberScope.C11Skeptic

open Finset PhysProof


/-- Code length in nats of one more `0` for the Laplace learner that has seen `s` zeros
    and nothing else: `-log ((s+1)/(s+2))`. -/
noncomputable def lapLoss (s : ℕ) : ℝ := Real.log (((s : ℝ) + 2) / ((s : ℝ) + 1))

/-- Dark-room code: the all-zeros history of length `t` under the predictor frozen at
    state `s`. -/
noncomputable def darkCode (s t : ℕ) : ℝ := (t : ℝ) * lapLoss s

/-- Per-step dark-room reward: old compressor minus new compressor on the same history. -/
noncomputable def darkReward (t : ℕ) : ℝ := darkCode t (t + 1) - darkCode (t + 1) (t + 1)

theorem lapLoss_eq (s : ℕ) : lapLoss s = Real.log ((s : ℝ) + 2) - Real.log ((s : ℝ) + 1) := by
  unfold lapLoss
  rw [Real.log_div (by positivity) (by positivity)]

theorem lapLoss_pos (s : ℕ) : 0 < lapLoss s := by
  unfold lapLoss
  apply Real.log_pos
  rw [lt_div_iff₀ (by positivity)]
  linarith

theorem lapLoss_strictAnti : StrictAnti lapLoss := by
  apply strictAnti_nat_of_succ_lt
  intro s
  unfold lapLoss
  have hs : (0 : ℝ) ≤ s := Nat.cast_nonneg s
  apply Real.log_lt_log (by positivity)
  push_cast
  rw [div_lt_div_iff₀ (by positivity) (by positivity)]
  nlinarith

/-- **The dark room pays at every step.** -/
theorem darkReward_pos (t : ℕ) : 0 < darkReward t := by
  unfold darkReward darkCode
  have h := lapLoss_strictAnti (Nat.lt_succ_self t)
  have ht : (0 : ℝ) < ((t + 1 : ℕ) : ℝ) := by positivity
  nlinarith

/-- **The reward decays like 1/t**: at most `1/(t+3)` nats at step `t`. -/
theorem darkReward_le (t : ℕ) : darkReward t ≤ 1 / ((t : ℝ) + 3) := by
  unfold darkReward darkCode
  have ht : (0 : ℝ) ≤ t := Nat.cast_nonneg t
  have e : lapLoss t - lapLoss (t + 1)
      = Real.log ((((t : ℝ) + 2) / ((t : ℝ) + 1)) / ((((t : ℝ) + 1) + 2) / (((t : ℝ) + 1) + 1))) := by
    unfold lapLoss
    push_cast
    exact (Real.log_div (by positivity) (by positivity)).symm
  have hx : (((t : ℝ) + 2) / ((t : ℝ) + 1)) / ((((t : ℝ) + 1) + 2) / (((t : ℝ) + 1) + 1))
      = 1 + 1 / (((t : ℝ) + 1) * ((t : ℝ) + 3)) := by
    field_simp
    ring
  have hlog : lapLoss t - lapLoss (t + 1) ≤ 1 / (((t : ℝ) + 1) * ((t : ℝ) + 3)) := by
    rw [e, hx]
    have hpos : (0 : ℝ) < 1 + 1 / (((t : ℝ) + 1) * ((t : ℝ) + 3)) := by positivity
    have := Real.log_le_sub_one_of_pos hpos
    linarith
  have hmul : ((t + 1 : ℕ) : ℝ) * (lapLoss t - lapLoss (t + 1))
      ≤ ((t + 1 : ℕ) : ℝ) * (1 / (((t : ℝ) + 1) * ((t : ℝ) + 3))) :=
    mul_le_mul_of_nonneg_left hlog (by positivity)
  have hsimp : ((t + 1 : ℕ) : ℝ) * (1 / (((t : ℝ) + 1) * ((t : ℝ) + 3))) = 1 / ((t : ℝ) + 3) := by
    push_cast
    field_simp
  have hring : ((t + 1 : ℕ) : ℝ) * lapLoss t - ((t + 1 : ℕ) : ℝ) * lapLoss (t + 1)
      = ((t + 1 : ℕ) : ℝ) * (lapLoss t - lapLoss (t + 1)) := by ring
  rw [hring]
  linarith

/-- **Closed form of the lifetime total.** -/
theorem dark_total (n : ℕ) :
    ∑ t ∈ range n, darkReward t = Real.log ((n : ℝ) + 1) - (n : ℝ) * lapLoss n := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [sum_range_succ, ih]
    unfold darkReward darkCode
    rw [lapLoss_eq n]
    push_cast
    ring_nf

/-- The hindsight term is at most one nat: `n * log((n+2)/(n+1)) ≤ 1`. -/
theorem dark_hindsight_le_one (n : ℕ) : (n : ℝ) * lapLoss n ≤ 1 := by
  unfold lapLoss
  have hn : (0 : ℝ) ≤ n := Nat.cast_nonneg n
  have hpos : (0 : ℝ) < ((n : ℝ) + 2) / ((n : ℝ) + 1) := by positivity
  have h := Real.log_le_sub_one_of_pos hpos
  have e : ((n : ℝ) + 2) / ((n : ℝ) + 1) - 1 = 1 / ((n : ℝ) + 1) := by
    field_simp; ring
  rw [e] at h
  have h2 : (n : ℝ) * Real.log (((n : ℝ) + 2) / ((n : ℝ) + 1)) ≤ (n : ℝ) * (1 / ((n : ℝ) + 1)) :=
    mul_le_mul_of_nonneg_left h hn
  have h3 : (n : ℝ) * (1 / ((n : ℝ) + 1)) ≤ 1 := by
    rw [mul_one_div, div_le_one (by positivity)]
    linarith
  linarith

/-- **Logarithmic bracket** for the dark-room lifetime reward. -/
theorem dark_total_bracket (n : ℕ) :
    Real.log ((n : ℝ) + 1) - 1 ≤ ∑ t ∈ range n, darkReward t
      ∧ ∑ t ∈ range n, darkReward t ≤ Real.log ((n : ℝ) + 1) := by
  rw [dark_total]
  have h1 := dark_hindsight_le_one n
  have h2 : 0 ≤ (n : ℝ) * lapLoss n := mul_nonneg (Nat.cast_nonneg n) (lapLoss_pos n).le
  constructor <;> linarith

/-- **The dark room's cumulative reward is unbounded.** -/
theorem dark_total_unbounded (B : ℝ) : ∃ n : ℕ, B < ∑ t ∈ range n, darkReward t := by
  refine ⟨⌈Real.exp (B + 1)⌉₊, ?_⟩
  have hb := (dark_total_bracket ⌈Real.exp (B + 1)⌉₊).1
  have hceil : Real.exp (B + 1) ≤ (⌈Real.exp (B + 1)⌉₊ : ℝ) := Nat.le_ceil _
  have hlt : Real.exp (B + 1) < (⌈Real.exp (B + 1)⌉₊ : ℝ) + 1 := by linarith
  have hlog : B + 1 < Real.log ((⌈Real.exp (B + 1)⌉₊ : ℝ) + 1) := by
    rw [Real.lt_log_iff_exp_lt (by positivity)]
    exact hlt
  linarith


/-! # SKEPTIC additions (c11 skeptic, 2026-10-05). Lines above are a verbatim copy of c11.lean 1-148. -/

/-- (D) matching lower bound: the 1/(t+3) upper bound is tight to second order. -/
theorem darkReward_ge (t : ℕ) : ((t : ℝ) + 1) / ((t : ℝ) + 2) ^ 2 ≤ darkReward t := by
  unfold darkReward darkCode
  have ht : (0 : ℝ) ≤ t := Nat.cast_nonneg t
  have e : lapLoss t - lapLoss (t + 1)
      = Real.log ((((t : ℝ) + 2) / ((t : ℝ) + 1)) / ((((t : ℝ) + 1) + 2) / (((t : ℝ) + 1) + 1))) := by
    unfold lapLoss
    push_cast
    exact (Real.log_div (by positivity) (by positivity)).symm
  have hpos : (0 : ℝ) < (((t : ℝ) + 2) / ((t : ℝ) + 1)) / ((((t : ℝ) + 1) + 2) / (((t : ℝ) + 1) + 1)) := by
    positivity
  have h := Real.one_sub_inv_le_log_of_pos hpos
  have hx : 1 - ((((t : ℝ) + 2) / ((t : ℝ) + 1)) / ((((t : ℝ) + 1) + 2) / (((t : ℝ) + 1) + 1)))⁻¹
      = 1 / ((t : ℝ) + 2) ^ 2 := by
    field_simp
    ring
  rw [hx, ← e] at h
  have hmul := mul_le_mul_of_nonneg_left h (show (0 : ℝ) ≤ ((t + 1 : ℕ) : ℝ) by positivity)
  have hs : ((t + 1 : ℕ) : ℝ) * (1 / ((t : ℝ) + 2) ^ 2) = ((t : ℝ) + 1) / ((t : ℝ) + 2) ^ 2 := by
    push_cast; ring
  rw [hs] at hmul
  linarith

/-- (A) TWO-PART CODE. Charge the learner `log (s+1)` nats for writing down its own state `s`
    (the count of zeros seen).  The increment of that charge at step `t` is exactly `lapLoss t`,
    and it strictly exceeds the dark-room reward: net progress is NEGATIVE at every step. -/
theorem dark_two_part_net_neg (t : ℕ) :
    darkReward t - (Real.log (((t + 1 : ℕ) : ℝ) + 1) - Real.log ((t : ℝ) + 1)) < 0 := by
  have h1 := darkReward_le t
  have ht : (0 : ℝ) ≤ t := Nat.cast_nonneg t
  have e : Real.log (((t + 1 : ℕ) : ℝ) + 1) - Real.log ((t : ℝ) + 1) = lapLoss t := by
    rw [lapLoss_eq]; push_cast; ring_nf
  rw [e]
  have hpos : (0 : ℝ) < ((t : ℝ) + 2) / ((t : ℝ) + 1) := by positivity
  have h2 := Real.one_sub_inv_le_log_of_pos hpos
  have hx : 1 - (((t : ℝ) + 2) / ((t : ℝ) + 1))⁻¹ = 1 / ((t : ℝ) + 2) := by
    field_simp; ring
  rw [hx] at h2
  have h3 : 1 / ((t : ℝ) + 3) < 1 / ((t : ℝ) + 2) := by
    apply one_div_lt_one_div_of_lt (by positivity); linarith
  unfold lapLoss
  linarith

/-- (A') lifetime: reward minus the cost of the learner's own counter is `- n * lapLoss n`,
    in `[-1, 0]`: the "unbounded" total never exceeds the description length of the state. -/
theorem dark_two_part_total (n : ℕ) :
    ∑ t ∈ range n, darkReward t - Real.log ((n : ℝ) + 1) = - ((n : ℝ) * lapLoss n)
      ∧ -1 ≤ ∑ t ∈ range n, darkReward t - Real.log ((n : ℝ) + 1)
      ∧ ∑ t ∈ range n, darkReward t - Real.log ((n : ℝ) + 1) ≤ 0 := by
  have h := dark_total n
  have h1 := dark_hindsight_le_one n
  have h2 : 0 ≤ (n : ℝ) * lapLoss n := mul_nonneg (Nat.cast_nonneg n) (lapLoss_pos n).le
  refine ⟨by linarith, by linarith, by linarith⟩

/-- (B) INTEGER BITS. From step 3 on, both the old-compressor and the new-compressor code of the
    dark history lie strictly between 1 and 2 bits, so rounded up to whole bits both are 2:
    the dark-room reward in whole bits is exactly 0 for every `t ≥ 3`. -/
theorem dark_integer_bits_zero (t : ℕ) (ht : 3 ≤ t) :
    ⌈darkCode t (t + 1) / Real.log 2⌉₊ = 2 ∧ ⌈darkCode (t + 1) (t + 1) / Real.log 2⌉₊ = 2 := by
  have hl2 : (0 : ℝ) < Real.log 2 := Real.log_pos (by norm_num)
  have hl2u : Real.log 2 < 0.6931471808 := Real.log_two_lt_d9
  have hl2l : (0.6931471803 : ℝ) < Real.log 2 := Real.log_two_gt_d9
  have htr : (3 : ℝ) ≤ t := by exact_mod_cast ht
  -- upper bound for the old code
  have hup : darkCode t (t + 1) ≤ 2 * (1 / 2 : ℝ) + (0.3 : ℝ) := by
    unfold darkCode
    have h1 := dark_hindsight_le_one t
    have h2 : lapLoss t ≤ 1 / ((t : ℝ) + 1) := by
      unfold lapLoss
      have hpos : (0 : ℝ) < ((t : ℝ) + 2) / ((t : ℝ) + 1) := by positivity
      have h := Real.log_le_sub_one_of_pos hpos
      have e : ((t : ℝ) + 2) / ((t : ℝ) + 1) - 1 = 1 / ((t : ℝ) + 1) := by field_simp; ring
      linarith
    have h3 : 1 / ((t : ℝ) + 1) ≤ 1 / 4 := by
      apply one_div_le_one_div_of_le (by norm_num); linarith
    push_cast
    nlinarith
  -- lower bound for the new code
  have hlo : Real.log 2 < darkCode (t + 1) (t + 1) := by
    unfold darkCode lapLoss
    rcases Nat.eq_or_lt_of_le ht with h3 | h4
    · subst h3
      have : (((3 + 1 : ℕ) : ℝ)) * Real.log ((((3 + 1 : ℕ) : ℝ) + 2) / (((3 + 1 : ℕ) : ℝ) + 1))
          = Real.log (((6 : ℝ) / 5) ^ 4) := by
        rw [Real.log_pow]; norm_num
      rw [this]
      exact Real.log_lt_log (by norm_num) (by norm_num)
    · have h4r : (4 : ℝ) ≤ t := by exact_mod_cast h4
      have hpos : (0 : ℝ) < ((((t + 1 : ℕ) : ℝ)) + 2) / ((((t + 1 : ℕ) : ℝ)) + 1) := by positivity
      have h := Real.one_sub_inv_le_log_of_pos hpos
      have hx : 1 - (((((t + 1 : ℕ) : ℝ)) + 2) / ((((t + 1 : ℕ) : ℝ)) + 1))⁻¹
          = 1 / ((t : ℝ) + 3) := by
        push_cast; field_simp; ring
      rw [hx] at h
      have hm := mul_le_mul_of_nonneg_left h (show (0 : ℝ) ≤ ((t + 1 : ℕ) : ℝ) by positivity)
      have hfrac : (5 : ℝ) / 7 ≤ ((t + 1 : ℕ) : ℝ) * (1 / ((t : ℝ) + 3)) := by
        push_cast
        rw [mul_one_div, div_le_div_iff₀ (by norm_num) (by positivity)]
        linarith
      linarith
  have hnew_le : darkCode (t + 1) (t + 1) ≤ darkCode t (t + 1) := by
    unfold darkCode
    exact mul_le_mul_of_nonneg_left (lapLoss_strictAnti (Nat.lt_succ_self t)).le (by positivity)
  have key : ∀ x : ℝ, Real.log 2 < x → x ≤ 1.3 → ⌈x / Real.log 2⌉₊ = 2 := by
    intro x hx1 hx2
    rw [Nat.ceil_eq_iff (by norm_num)]
    constructor
    · rw [lt_div_iff₀ hl2]; push_cast; linarith
    · rw [div_le_iff₀ hl2]; push_cast; linarith
  exact ⟨key _ (lt_of_lt_of_le hlo hnew_le) (by linarith), key _ hlo (by linarith)⟩

/-- (C) INTEGER BITS, joke side: the retold-symbol code is always exactly 1 whole bit, so the
    "always funny" Laplace joke has zero whole-bit progress at EVERY retelling. -/
theorem laplace_joke_integer_bits (t : ℕ) : ⌈lapLoss t / Real.log 2⌉₊ = 1 := by
  have hl2 : (0 : ℝ) < Real.log 2 := Real.log_pos (by norm_num)
  have h0 : lapLoss 0 = Real.log 2 := by unfold lapLoss; norm_num
  have hle : lapLoss t ≤ Real.log 2 := by
    rw [← h0]; exact lapLoss_strictAnti.antitone (Nat.zero_le t)
  rw [Nat.ceil_eq_iff (by norm_num)]
  constructor
  · simpa using div_pos (lapLoss_pos t) hl2
  · rw [div_le_iff₀ hl2]; simpa using hle

/-- (E) `joke_budget`-shaped count law needs the simulation hypothesis only at the END time. -/
theorem count_floor_end_only (L : ℕ → ℕ) (hL : Antitone L) (n floor c : ℕ)
    (hfloor : floor ≤ L n + c) :
    ((range n).filter (fun t => L (t + 1) < L t)).card + floor ≤ L 0 + c := by
  have aux : ∀ k : ℕ, ((range k).filter (fun t => L (t + 1) < L t)).card + L k ≤ L 0 := by
    intro k
    induction k with
    | zero => simp
    | succ k ih =>
      have hstep : L (k + 1) ≤ L k := hL (Nat.le_succ k)
      rw [range_add_one, filter_insert]
      split_ifs with h
      · rw [card_insert_of_notMem (by simp)]; omega
      · omega
  have := aux n
  omega

end SchmidhuberScope.C11Skeptic

#print axioms SchmidhuberScope.C11Skeptic.darkReward_ge
#print axioms SchmidhuberScope.C11Skeptic.dark_two_part_net_neg
#print axioms SchmidhuberScope.C11Skeptic.dark_two_part_total
#print axioms SchmidhuberScope.C11Skeptic.dark_integer_bits_zero
#print axioms SchmidhuberScope.C11Skeptic.laplace_joke_integer_bits
#print axioms SchmidhuberScope.C11Skeptic.count_floor_end_only
