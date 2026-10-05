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

namespace SchmidhuberScope.C11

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

/-! ## A6. The known joke -/

/-- Natural-number code lengths: strict-progress steps and the remaining length together
    never exceed the initial length. -/
theorem card_strict_descents_add_le (L : ℕ → ℕ) (hL : Antitone L) (n : ℕ) :
    ((range n).filter (fun t => L (t + 1) < L t)).card + L n ≤ L 0 := by
  induction n with
  | zero => simp
  | succ n ih =>
    have hstep : L (n + 1) ≤ L n := hL (Nat.le_succ n)
    rw [range_add_one, filter_insert]
    split_ifs with h
    · rw [card_insert_of_notMem (by simp)]
      omega
    · omega

/-- Natural-number code lengths: after finitely many steps the joke is exactly not funny,
    for good. -/
theorem nat_code_eventually_constant (L : ℕ → ℕ) (hL : Antitone L) :
    ∃ T, ∀ t, T ≤ t → L t - L (t + 1) = 0 := by
  obtain ⟨T, hT⟩ := Nat.sInf_mem (Set.range_nonempty L)
  refine ⟨T, fun t ht => ?_⟩
  have h1 : L (t + 1) ≤ L T := hL (by omega)
  have h2 : L t ≤ L T := hL ht
  have h3 : L T ≤ L (t + 1) := by rw [hT]; exact Nat.sInf_le ⟨t + 1, rfl⟩
  omega

/-- Real-valued code lengths, same Laplace learner, ONE fixed symbol retold: progress on
    the fixed datum is strictly positive at every retelling. -/
theorem laplace_joke_always_funny (t : ℕ) : 0 < lapLoss t - lapLoss (t + 1) := by
  have := lapLoss_strictAnti (Nat.lt_succ_self t)
  linarith

/-- ... and the total fun ever available from that joke is below `log 2` nats (one bit). -/
theorem laplace_joke_budget (n : ℕ) :
    ∑ t ∈ range n, (lapLoss t - lapLoss (t + 1)) = Real.log 2 - lapLoss n
      ∧ ∑ t ∈ range n, (lapLoss t - lapLoss (t + 1)) < Real.log 2 := by
  have h : ∑ t ∈ range n, (lapLoss t - lapLoss (t + 1)) = lapLoss 0 - lapLoss n :=
    sum_range_sub' lapLoss n
  have h0 : lapLoss 0 = Real.log 2 := by unfold lapLoss; norm_num
  rw [h, h0]
  exact ⟨rfl, by linarith [lapLoss_pos n]⟩

/-- General real-valued law: an antitone code length bounded below has progress tending
    to zero (never forced to BE zero). -/
theorem real_code_progress_tendsto_zero (L : ℕ → ℝ) (hL : Antitone L)
    (hbdd : BddBelow (Set.range L)) :
    Filter.Tendsto (fun t => L t - L (t + 1)) Filter.atTop (nhds 0) := by
  have h1 : Filter.Tendsto L Filter.atTop (nhds (⨅ i, L i)) := tendsto_atTop_ciInf hL hbdd
  have h2 : Filter.Tendsto (fun t => L (t + 1)) Filter.atTop (nhds (⨅ i, L i)) :=
    h1.comp (Filter.tendsto_add_atTop_nat 1)
  have := h1.sub h2
  simpa using this


/-! ## NEW: explicit refutation of the integer sentence for real code lengths -/

/-- NEW. The exact analogue of `nat_code_eventually_constant` for real-valued code lengths is
    FALSE: `lapLoss` is antitone and bounded below by 0, and its progress is never zero. -/
theorem real_code_not_eventually_constant :
    ¬ (∀ L : ℕ → ℝ, Antitone L → BddBelow (Set.range L) →
        ∃ T, ∀ t, T ≤ t → L t - L (t + 1) = 0) := by
  intro h
  obtain ⟨T, hT⟩ := h lapLoss lapLoss_strictAnti.antitone
    ⟨0, by rintro _ ⟨s, rfl⟩; exact (lapLoss_pos s).le⟩
  have := laplace_joke_always_funny T
  rw [hT T le_rfl] at this
  exact lt_irrefl _ this

/-- NEW. Magnitude over the paper's own lifetime figure (S2: "a lifetime rarely exceeds
    3 x 10^9 s", one observation per second): the dark room's total reward is below 22 nats. -/
theorem dark_total_lifetime_lt_22 :
    ∑ t ∈ range 3000000000, darkReward t < 22 := by
  have h := (dark_total_bracket 3000000000).2
  have h2 : Real.log (((3000000000 : ℕ) : ℝ) + 1) < 22 := by
    rw [Real.log_lt_iff_lt_exp (by positivity)]
    have e1 : (2.7182818283 : ℝ) < Real.exp 1 := Real.exp_one_gt_d9
    have e2 : Real.exp 22 = Real.exp 1 ^ 22 := by rw [← Real.exp_nat_mul]; norm_num
    rw [e2]
    calc (((3000000000 : ℕ) : ℝ) + 1) < (2.7182818283 : ℝ) ^ 22 := by norm_num
      _ < Real.exp 1 ^ 22 := pow_lt_pow_left₀ e1 (by norm_num) (by norm_num)
  linarith

/-! ## Part 2. Tie to the in-tree Shannon types -/

open PhysProof.InformationTheory in
/-- The Laplace (rule-of-succession) predictor for a binary stream after `s` zeros. -/
noncomputable def laplaceCoin (s : ℕ) : FinDist Bool where
  prob := fun b => if b then 1 / ((s : ℝ) + 2) else ((s : ℝ) + 1) / ((s : ℝ) + 2)
  nonneg := fun b => by cases b <;> simp <;> positivity
  sum_one := by
    rw [Fintype.sum_bool]
    simp only [if_true, Bool.false_eq_true, if_false]
    field_simp
    ring

open PhysProof.InformationTheory in
/-- The dark-room per-symbol code length is the in-tree `infoContent` of the Laplace predictor. -/
theorem infoContent_laplaceCoin_false (s : ℕ) :
    infoContent (laplaceCoin s) false = Real.log (((s : ℝ) + 2) / ((s : ℝ) + 1)) := by
  unfold infoContent laplaceCoin
  simp only [Bool.false_eq_true, if_false]
  rw [← Real.log_inv, inv_div]

open PhysProof.InformationTheory in
/-- NEW. `lapLoss` IS the in-tree self-information (not merely equal to the same formula). -/
theorem lapLoss_eq_infoContent (s : ℕ) : lapLoss s = infoContent (laplaceCoin s) false :=
  (infoContent_laplaceCoin_false s).symm

/-! ## Part 3b. The joke budget with a Kolmogorov floor (bit units) -/

/-- Length of the `p`-th binary string in length-lexicographic order. -/
def bitLen (p : ℕ) : ℕ := Nat.log 2 (p + 1)

theorem bitLen_mono : Monotone bitLen := fun _ _ h => Nat.log_mono_right (by omega)

/-- Kolmogorov complexity in BITS: the length of the shortest program. -/
noncomputable def Klen (U : UniversalInterpreter) (x : List UInt8) : ℕ :=
  bitLen (kolmogorovComplexity U x)

/-- "U runs V's decoder at a cost of at most `k` extra BITS of program". -/
def CanSimulateBits (U V : UniversalInterpreter) (k : ℕ) : Prop :=
  ∀ (p : ℕ) (x : List UInt8), V.eval p = some x → ∃ q, U.eval q = some x ∧ bitLen q ≤ bitLen p + k

theorem K_le_of_eval (U : UniversalInterpreter) (p : ℕ) (x : List UInt8)
    (h : U.eval p = some x) : kolmogorovComplexity U x ≤ p := by
  unfold kolmogorovComplexity
  have hex : ∃ q, U.eval q = some x := ⟨p, h⟩
  rw [dif_pos hex]
  exact Nat.find_le h

theorem K_spec (U : UniversalInterpreter) (x : List UInt8) (h : ∃ p, U.eval p = some x) :
    U.eval (kolmogorovComplexity U x) = some x := by
  unfold kolmogorovComplexity
  rw [dif_pos h]
  exact Nat.find_spec h

theorem Klen_le_of_canSimulateBits {U V : UniversalInterpreter} {k : ℕ}
    (hsim : CanSimulateBits U V k) (x : List UInt8) (hV : ∃ p, V.eval p = some x) :
    Klen U x ≤ Klen V x + k := by
  obtain ⟨q, hq, hle⟩ := hsim _ x (K_spec V x hV)
  exact (bitLen_mono (K_le_of_eval U q x hq)).trans hle

/-- **A joke is funny at most finitely often.**  For a learner whose two-part code length of a
FIXED datum `D` never increases, the number of steps at which it strictly improves is at most
(initial code length) - K(D) + c. -/
theorem joke_budget (U : UniversalInterpreter) (V : ℕ → UniversalInterpreter) (m : ℕ → ℕ)
    (c : ℕ) (D : List UInt8)
    (hprod : ∀ s, ∃ p, (V s).eval p = some D)
    (hcharged : ∀ s, CanSimulateBits U (V s) (m s + c))
    (hmono : Antitone (fun s => m s + Klen (V s) D)) (n : ℕ) :
    ((range n).filter (fun s => m (s + 1) + Klen (V (s + 1)) D < m s + Klen (V s) D)).card
      + Klen U D ≤ m 0 + Klen (V 0) D + c := by
  have h1 := card_strict_descents_add_le (fun s => m s + Klen (V s) D) hmono n
  have h2 := Klen_le_of_canSimulateBits (hcharged n) D (hprod n)
  simp only at h1
  omega

/-! ### NEW: non-vacuity of `joke_budget` with a genuine strict descent, and tightness -/

/-- The machine whose only program is index `k`, printing `D`. -/
def onlyAt (D : List UInt8) (k : ℕ) : UniversalInterpreter where
  eval := fun p => if p = k then some D else none

theorem K_onlyAt (D : List UInt8) (k : ℕ) : kolmogorovComplexity (onlyAt D k) D = k := by
  have hev : (onlyAt D k).eval k = some D := by simp [onlyAt]
  have hspec := K_spec (onlyAt D k) D ⟨k, hev⟩
  by_contra hne
  simp only [onlyAt] at hspec
  split_ifs at hspec with h
  exact hne h

/-- The witness learner: knows the joke only via program 1 at time 0, via program 0 afterwards. -/
def jokeFamily (D : List UInt8) (s : ℕ) : UniversalInterpreter :=
  if s = 0 then onlyAt D 1 else onlyAt D 0

theorem Klen_jokeFamily (D : List UInt8) (s : ℕ) :
    Klen (jokeFamily D s) D = if s = 0 then 1 else 0 := by
  unfold Klen jokeFamily
  split_ifs
  · rw [K_onlyAt]; show Nat.log 2 2 = 1; decide
  · rw [K_onlyAt]; simp [bitLen]

/-- NEW. **`joke_budget` is not vacuous and is tight.**  For every datum there are a reference
    machine and a learner family satisfying all three hypotheses (with `m = 0`, `c = 0`), having
    exactly one strict-progress step, and meeting the bound with equality. -/
theorem joke_budget_nonvacuous_tight (D : List UInt8) :
    ∃ (U : UniversalInterpreter) (V : ℕ → UniversalInterpreter),
      (∀ s, ∃ p, (V s).eval p = some D) ∧
      (∀ s, CanSimulateBits U (V s) (0 + 0)) ∧
      Antitone (fun s => 0 + Klen (V s) D) ∧
      ∀ n, 1 ≤ n →
        ((range n).filter (fun s => 0 + Klen (V (s + 1)) D < 0 + Klen (V s) D)).card = 1 ∧
        ((range n).filter (fun s => 0 + Klen (V (s + 1)) D < 0 + Klen (V s) D)).card
          + Klen (onlyAt D 0) D = 0 + Klen (V 0) D + 0 ∧ U = onlyAt D 0 := by
  refine ⟨onlyAt D 0, jokeFamily D, ?_, ?_, ?_, ?_⟩
  · intro s
    by_cases hs : s = 0
    · exact ⟨1, by simp [jokeFamily, hs, onlyAt]⟩
    · exact ⟨0, by simp [jokeFamily, hs, onlyAt]⟩
  · intro s p x hp
    refine ⟨0, ?_, by simp [bitLen]⟩
    by_cases hs : s = 0
    · simp only [jokeFamily, hs, if_true, onlyAt] at hp
      split_ifs at hp with h
      · simpa [onlyAt] using hp
    · simp only [jokeFamily, hs, if_false, onlyAt] at hp
      split_ifs at hp with h
      · simpa [onlyAt] using hp
  · apply antitone_nat_of_succ_le
    intro s
    simp only [Klen_jokeFamily, zero_add]
    split_ifs <;> simp_all
  · intro n hn
    have hfilter : (range n).filter (fun s => 0 + Klen (jokeFamily D (s + 1)) D
        < 0 + Klen (jokeFamily D s) D) = {0} := by
      ext s
      simp only [mem_filter, mem_range, Klen_jokeFamily, zero_add, mem_singleton]
      constructor
      · rintro ⟨_, h⟩
        by_contra hs
        simp [hs] at h
      · rintro rfl
        exact ⟨by omega, by simp⟩
    rw [hfilter]
    refine ⟨by simp, ?_, rfl⟩
    have h0 : Klen (onlyAt D 0) D = 0 := by simp [Klen, K_onlyAt, bitLen]
    simp [Klen_jokeFamily, h0]

/-! ## Part 5. Without monotonicity -/

/-- Counter-model: without monotonicity the POSITIVE PART of the progress is unbounded
(forget and relearn).  Code length alternating 1, 0, 1, 0, ...; ℕ subtraction is the clip. -/
theorem clipped_progress_unbounded (k : ℕ) :
    ∑ s ∈ range (2 * k), ((if s % 2 = 0 then 1 else 0 : ℕ) - (if (s + 1) % 2 = 0 then 1 else 0 : ℕ))
      = k := by
  induction k with
  | zero => simp
  | succ k ih =>
    rw [show 2 * (k + 1) = 2 * k + 1 + 1 by ring, sum_range_succ, sum_range_succ, ih]
    have h1 : (2 * k) % 2 = 0 := by omega
    have h2 : (2 * k + 1) % 2 = 1 := by omega
    have h3 : (2 * k + 1 + 1) % 2 = 0 := by omega
    simp [h1, h2, h3]

/-- NEW. The count law `card_strict_descents_add_le` is FALSE without `Antitone`:
    the alternating code length has `k` strict descents in `2k` steps but initial length 1. -/
theorem card_strict_descents_needs_antitone :
    ¬ (∀ (f : ℕ → ℕ) (n : ℕ),
        ((range n).filter (fun s => f (s + 1) < f s)).card + f n ≤ f 0) := by
  intro h
  have := h (fun s => if s % 2 = 0 then 1 else 0) 4
  revert this
  decide

end SchmidhuberScope.C11

#print axioms SchmidhuberScope.C11.darkReward_pos
#print axioms SchmidhuberScope.C11.darkReward_le
#print axioms SchmidhuberScope.C11.dark_total
#print axioms SchmidhuberScope.C11.dark_total_bracket
#print axioms SchmidhuberScope.C11.dark_total_unbounded
#print axioms SchmidhuberScope.C11.dark_total_lifetime_lt_22
#print axioms SchmidhuberScope.C11.infoContent_laplaceCoin_false
#print axioms SchmidhuberScope.C11.lapLoss_eq_infoContent
#print axioms SchmidhuberScope.C11.card_strict_descents_add_le
#print axioms SchmidhuberScope.C11.nat_code_eventually_constant
#print axioms SchmidhuberScope.C11.joke_budget
#print axioms SchmidhuberScope.C11.joke_budget_nonvacuous_tight
#print axioms SchmidhuberScope.C11.laplace_joke_always_funny
#print axioms SchmidhuberScope.C11.laplace_joke_budget
#print axioms SchmidhuberScope.C11.real_code_progress_tendsto_zero
#print axioms SchmidhuberScope.C11.real_code_not_eventually_constant
#print axioms SchmidhuberScope.C11.clipped_progress_unbounded
#print axioms SchmidhuberScope.C11.card_strict_descents_needs_antitone
