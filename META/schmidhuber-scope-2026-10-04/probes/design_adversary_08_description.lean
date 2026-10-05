import Mathlib

/-! Scoping file (designer, lens "adversary", 2026-10-04). Not a tracked module.

A11. Paper S2 principle 3: "whenever it learns to reduce the number of bits required to
encode the historic data, generate an intrinsic reward".
The reward is not a function of the learner's predictions. The same online coder (same
code length paid for every symbol on arrival) can be described as (i) a sequence of frozen
compressor states, or (ii) ONE fixed adaptive program that contains the learning rule.
View (i) earns the regret; view (ii) earns exactly zero.

A12 (nit). Paper S3.9: "frequency ratios of successive notes in twelve tone music often
cannot be expressed as fractions of very small integers." In twelve-tone equal temperament
NO interval inside the octave is a ratio of integers, whatever the style of music. -/

namespace SchmidhuberScope.Adversary

open Finset

def totalProgress (C : ℕ → ℕ → ℝ) (n : ℕ) : ℝ :=
  ∑ t ∈ range n, (C t (t + 1) - C (t + 1) (t + 1))

/-- View (i): the compressor state at step `s` is frozen and charges `ℓ s i` for symbol `i`. -/
def frozenView (ℓ : ℕ → ℕ → ℝ) (s t : ℕ) : ℝ := ∑ i ∈ range t, ℓ s i

/-- View (ii): one fixed adaptive program; symbol `i` always costs what the learner paid
    for it on arrival, `ℓ i i`. The first argument (the "step") is ignored. -/
def adaptiveView (ℓ : ℕ → ℕ → ℝ) (_s t : ℕ) : ℝ := ∑ i ∈ range t, ℓ i i

/-- The two views charge the same for every symbol when it arrives. -/
theorem views_agree_online (ℓ : ℕ → ℕ → ℝ) (t : ℕ) :
    frozenView ℓ t (t + 1) - frozenView ℓ t t = adaptiveView ℓ t (t + 1) - adaptiveView ℓ t t := by
  unfold frozenView adaptiveView
  rw [sum_range_succ, sum_range_succ]; ring

/-- View (ii) never earns anything. -/
theorem adaptiveView_total (ℓ : ℕ → ℕ → ℝ) (n : ℕ) : totalProgress (adaptiveView ℓ) n = 0 := by
  unfold totalProgress adaptiveView
  simp

/-- View (i) earns the regret against the final state. -/
theorem frozenView_total (ℓ : ℕ → ℕ → ℝ) (n : ℕ) :
    totalProgress (frozenView ℓ) n = ∑ t ∈ range n, (ℓ t t - ℓ n t) := by
  unfold totalProgress
  have key : ∀ m : ℕ, ∑ t ∈ range m, (frozenView ℓ t (t + 1) - frozenView ℓ (t + 1) (t + 1))
      = ∑ t ∈ range m, (frozenView ℓ t (t + 1) - frozenView ℓ t t)
        + frozenView ℓ 0 0 - frozenView ℓ m m := by
    intro m
    induction m with
    | zero => simp
    | succ m ih => rw [sum_range_succ, sum_range_succ, ih]; ring
  rw [key]
  have h1 : ∀ t, frozenView ℓ t (t + 1) - frozenView ℓ t t = ℓ t t := by
    intro t; unfold frozenView; rw [sum_range_succ]; ring
  simp only [h1]
  unfold frozenView
  rw [sum_sub_distrib]
  simp

/-- **Same predictions, different reward.** A concrete improving learner
    (`ℓ s i = 1/(s+1)`), three steps: view (i) earns 13/12, view (ii) earns 0, and the two
    views charge identically for every symbol on arrival. -/
theorem same_predictions_two_rewards :
    (∀ t, frozenView (fun s _ => 1 / ((s : ℝ) + 1)) t (t + 1) - frozenView (fun s _ => 1 / ((s : ℝ) + 1)) t t
        = adaptiveView (fun s _ => 1 / ((s : ℝ) + 1)) t (t + 1) - adaptiveView (fun s _ => 1 / ((s : ℝ) + 1)) t t)
      ∧ totalProgress (frozenView (fun s _ => 1 / ((s : ℝ) + 1))) 3 = 13 / 12
      ∧ totalProgress (adaptiveView (fun s _ => 1 / ((s : ℝ) + 1))) 3 = 0 := by
  refine ⟨fun t => views_agree_online _ t, ?_, adaptiveView_total _ 3⟩
  rw [frozenView_total]
  simp [sum_range_succ]
  norm_num

/-- View (iii): a program that reproduces the first `s` symbols in `P s` bits and stores
    every later symbol raw at `raw` bits ("the trivial method that simply stores any raw
    additional data", 2010 preprint as quoted in lit/formal_framework.md). -/
def rawExtensionView (P : ℕ → ℝ) (raw : ℝ) (s t : ℕ) : ℝ := P s + raw * ((t : ℝ) - s)

theorem rawExtensionView_total (P : ℕ → ℝ) (raw : ℝ) (n : ℕ) :
    totalProgress (rawExtensionView P raw) n = n * raw + P 0 - P n := by
  unfold totalProgress
  have h : ∀ t : ℕ, rawExtensionView P raw t (t + 1) - rawExtensionView P raw (t + 1) (t + 1)
      = (P t - P (t + 1)) + raw := by
    intro t; unfold rawExtensionView; push_cast; ring
  simp only [h]
  rw [sum_add_distrib, sum_range_sub', sum_const, card_range, nsmul_eq_mul]
  ring

/-- **Three conventions, one learner, three lifetime rewards.** -/
theorem three_conventions (ℓ : ℕ → ℕ → ℝ) (raw : ℝ) (n : ℕ) :
    totalProgress (adaptiveView ℓ) n = 0
      ∧ totalProgress (frozenView ℓ) n = ∑ t ∈ range n, (ℓ t t - ℓ n t)
      ∧ totalProgress (rawExtensionView (fun s => ∑ i ∈ range s, ℓ i i) raw) n
          = n * raw - ∑ t ∈ range n, ℓ t t := by
  refine ⟨adaptiveView_total ℓ n, frozenView_total ℓ n, ?_⟩
  rw [rawExtensionView_total]
  simp

/-- A stream the learner predicts perfectly from the start (the fully learned dark room):
    conventions (i) and (ii) pay nothing, convention (iii) pays `raw` per step for ever. -/
theorem perfect_predictor_three_values (raw : ℝ) (n : ℕ) :
    totalProgress (adaptiveView (fun _ _ => 0)) n = 0
      ∧ totalProgress (frozenView (fun _ _ => 0)) n = 0
      ∧ totalProgress (rawExtensionView (fun s => ∑ i ∈ range s, (fun _ _ => (0 : ℝ)) i i) raw) n
          = n * raw := by
  obtain ⟨h1, h2, h3⟩ := three_conventions (fun _ _ => (0 : ℝ)) raw n
  refine ⟨h1, ?_, ?_⟩
  · rw [h2]; simp
  · rw [h3]; simp

/-! ## A12 (nit): equal temperament -/

/-- In twelve-tone equal temperament the frequency ratio of `k` semitones, `0 < k < 12`,
    is irrational. -/
theorem equal_temperament_interval_irrational (k : ℕ) (hk0 : 0 < k) (hk : k < 12) :
    Irrational ((2 : ℝ) ^ ((k : ℝ) / 12)) := by
  set x : ℝ := (2 : ℝ) ^ ((k : ℝ) / 12) with hx
  have hpow : x ^ 12 = (((2 : ℤ) ^ k : ℤ) : ℝ) := by
    rw [hx, ← Real.rpow_natCast, ← Real.rpow_mul (by norm_num)]
    push_cast
    rw [show (k : ℝ) / 12 * 12 = (k : ℝ) by ring, Real.rpow_natCast]
  have hgt : 1 < x := by
    rw [hx]
    apply Real.one_lt_rpow (by norm_num)
    positivity
  have hlt : x < 2 := by
    rw [hx]
    have h1 : (k : ℝ) / 12 < 1 := by
      rw [div_lt_one (by norm_num)]
      exact_mod_cast hk
    calc (2 : ℝ) ^ ((k : ℝ) / 12) < (2 : ℝ) ^ (1 : ℝ) :=
          Real.rpow_lt_rpow_of_exponent_lt (by norm_num) h1
      _ = 2 := Real.rpow_one 2
  apply irrational_nrt_of_notint_nrt 12 ((2 : ℤ) ^ k) hpow
  · rintro ⟨y, hy⟩
    rw [hy] at hgt hlt
    have h1 : (1 : ℤ) < y := by exact_mod_cast hgt
    have h2 : y < 2 := by exact_mod_cast hlt
    omega
  · norm_num

end SchmidhuberScope.Adversary

#print axioms SchmidhuberScope.Adversary.views_agree_online
#print axioms SchmidhuberScope.Adversary.adaptiveView_total
#print axioms SchmidhuberScope.Adversary.frozenView_total
#print axioms SchmidhuberScope.Adversary.same_predictions_two_rewards
#print axioms SchmidhuberScope.Adversary.three_conventions
#print axioms SchmidhuberScope.Adversary.perfect_predictor_three_values
#print axioms SchmidhuberScope.Adversary.equal_temperament_interval_irrational
