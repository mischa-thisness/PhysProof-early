/-
Scoping file (prober, candidate c12, 2026-10-04). NOT project source.
Definition repairs for Schmidhuber, J. SICE 48(1) 2009, S3.3-3.4 eq. (1), S2 principles 1 and 3,
and long version arXiv:0812.4360v2 eqs (2), (5), (6).

Merged from design_compiled_paper_02_definition_repairs.lean, design_adversary_01_sign_derivative.lean,
design_adversary_08_description.lean, with prober additions marked [PROBER].
Mathlib only. Discrete time `ℕ` stands in for the printed real time except in section (ii).
-/
import Mathlib

set_option autoImplicit false

namespace SchmidhuberScope.C12

open Finset

/-! ## (i) Sign of beauty (S3.3 "proportional to the number of bits"; S3.4 eq. (1)) -/

/-- If beauty is `k * L` (L = number of bits) and the compressor strictly improves at step `t`,
    the forward difference of beauty is positive exactly when `k < 0`. -/
theorem interestingness_pos_iff_neg_constant (k : ℝ) (L : ℕ → ℝ) (t : ℕ)
    (hprog : L (t + 1) < L t) :
    0 < k * L (t + 1) - k * L t ↔ k < 0 := by
  have hd : L (t + 1) - L t < 0 := by linarith
  have e : k * L (t + 1) - k * L t = k * (L (t + 1) - L t) := by ring
  rw [e]
  constructor
  · intro h
    by_contra hk
    have hk0 : 0 ≤ k := not_lt.mp hk
    have : k * (L (t + 1) - L t) ≤ 0 := mul_nonpos_of_nonneg_of_nonpos hk0 hd.le
    linarith
  · intro hk
    exact mul_pos_of_neg_of_neg hk hd

/-- Printed convention, B = c * bits with c > 0: interestingness is nonnegative at every step
    IFF the code length never falls. -/
theorem printed_sign_interest_nonneg_iff (c : ℝ) (hc : 0 < c) (L : ℕ → ℝ) :
    (∀ t, 0 ≤ c * L (t + 1) - c * L t) ↔ Monotone L := by
  constructor
  · intro h
    refine monotone_nat_of_le_succ (fun t => ?_)
    have := h t
    nlinarith
  · intro h t
    have := h (Nat.le_succ t)
    nlinarith

/-- Repaired convention (B = minus c * bits): interestingness is nonnegative at every step
    IFF the code length never rises. -/
theorem repaired_sign_interest_nonneg_iff (c : ℝ) (hc : 0 < c) (L : ℕ → ℝ) :
    (∀ t, 0 ≤ (-(c * L (t + 1))) - (-(c * L t))) ↔ Antitone L := by
  constructor
  · intro h
    refine antitone_nat_of_succ_le (fun t => ?_)
    have := h t
    nlinarith
  · intro h t
    have := h (Nat.le_succ t)
    nlinarith

/-- The three sentences cannot all hold: positive constant, a step of strict progress,
    positive interestingness at that step. -/
theorem sign_trilemma :
    ¬ ∃ (k : ℝ) (L : ℕ → ℝ) (t : ℕ), 0 < k ∧ L (t + 1) < L t ∧ 0 < k * L (t + 1) - k * L t := by
  rintro ⟨k, L, t, hk, hprog, hI⟩
  have := (interestingness_pos_iff_neg_constant k L t hprog).mp hI
  linarith

/-- Any monotone function of the bit count gives non-positive interestingness whenever the
    compressor does not get worse. -/
theorem literal_reading_interestingness_nonpos (f : ℝ → ℝ) (hf : Monotone f)
    (L : ℕ → ℝ) (t : ℕ) (hlearn : L (t + 1) ≤ L t) :
    f (L (t + 1)) - f (L t) ≤ 0 := by
  have := hf hlearn
  linarith

/-- Corrected reading (beauty strictly decreasing in the bit count): positive interestingness
    exactly on strict progress. -/
theorem corrected_reading_interestingness_pos_iff (f : ℝ → ℝ) (hf : StrictAnti f)
    (L : ℕ → ℝ) (t : ℕ) :
    0 < f (L (t + 1)) - f (L t) ↔ L (t + 1) < L t := by
  rw [sub_pos]
  exact hf.lt_iff_gt

/-- [PROBER] Non-vacuity of the trilemma's two droppable legs: each PAIR of the three sentences
    is jointly satisfiable (so the trilemma is tight, not a contradiction hidden in two of them).
    L t = 10 - t. -/
theorem sign_trilemma_tight :
    (∃ (k : ℝ) (L : ℕ → ℝ) (t : ℕ), 0 < k ∧ L (t + 1) < L t) ∧
    (∃ (k : ℝ) (L : ℕ → ℝ) (t : ℕ), L (t + 1) < L t ∧ 0 < k * L (t + 1) - k * L t) ∧
    (∃ (k : ℝ) (L : ℕ → ℝ) (t : ℕ), 0 < k ∧ 0 < k * L (t + 1) - k * L t) := by
  refine ⟨⟨1, fun t => 10 - t, 0, by norm_num, by norm_num⟩,
          ⟨-1, fun t => 10 - t, 0, by norm_num, by norm_num⟩,
          ⟨1, fun t => t, 0, by norm_num, by norm_num⟩⟩

/-- Control: `0 < c` is needed in `printed_sign_interest_nonneg_iff`. -/
theorem printed_sign_iff_fails_at_zero :
    ¬ ((∀ t : ℕ, 0 ≤ (0 : ℝ) * (fun t : ℕ => -(t : ℝ)) (t + 1) - 0 * (fun t : ℕ => -(t : ℝ)) t) ↔
        Monotone (fun t : ℕ => -(t : ℝ))) := by
  intro h
  have hm := h.mp (fun t => by simp)
  have := hm (Nat.zero_le 1)
  norm_num at this

/-! ## (ii) Eq. (1) as a derivative of an integer number of bits -/

/-- Differentiability of an integer-valued function of real time forces local constancy. -/
theorem differentiableAt_intCast_locally_const (f : ℝ → ℤ) (t : ℝ)
    (h : DifferentiableAt ℝ (fun s => (f s : ℝ)) t) : ∀ᶠ s in nhds t, f s = f t := by
  have hc : ContinuousAt (fun s => (f s : ℝ)) t := h.continuousAt
  have hball := hc.eventually (Metric.ball_mem_nhds (f t : ℝ) one_pos)
  filter_upwards [hball] with s hs
  rw [Real.dist_eq] at hs
  have h1 : |f s - f t| < 1 := by exact_mod_cast hs
  have h2 : f s - f t = 0 := Int.abs_lt_one_iff.mp h1
  omega

/-- An integer-valued function of real time has derivative zero wherever it has one. -/
theorem hasDerivAt_intCast_eq_zero (f : ℝ → ℤ) (t d : ℝ)
    (h : HasDerivAt (fun s => (f s : ℝ)) d t) : d = 0 := by
  have hev : ∀ᶠ s in nhds t, (fun s => (f s : ℝ)) s = (fun _ => (f t : ℝ)) s := by
    filter_upwards [differentiableAt_intCast_locally_const f t h.differentiableAt] with s hs
    simp [hs]
  have h0 : HasDerivAt (fun s => (f s : ℝ)) 0 t :=
    (hasDerivAt_const t (f t : ℝ)).congr_of_eventuallyEq hev
  exact h.unique h0

/-- Same for a natural number of bits. -/
theorem hasDerivAt_natCast_eq_zero (f : ℝ → ℕ) (t d : ℝ)
    (h : HasDerivAt (fun s => (f s : ℝ)) d t) : d = 0 := by
  have h' : HasDerivAt (fun s => (((f s : ℕ) : ℤ) : ℝ)) d t := by simpa using h
  exact hasDerivAt_intCast_eq_zero (fun s => (f s : ℤ)) t d h'

/-- [PROBER] Contrapositive in the paper's terms: at a moment of progress (the bit count differs
    from its current value arbitrarily close by) eq. (1) is undefined. -/
theorem not_differentiableAt_of_frequently_ne (f : ℝ → ℤ) (t : ℝ)
    (hprog : ∃ᶠ s in nhds t, f s ≠ f t) :
    ¬ DifferentiableAt ℝ (fun s => (f s : ℝ)) t := fun h =>
  hprog ((differentiableAt_intCast_locally_const f t h).mono (fun _ hs => not_not.mpr hs))

/-- [PROBER] Non-vacuity, both sides. (a) the hypothesis of `hasDerivAt_intCast_eq_zero` is
    satisfiable (constant bit count); (b) the hypothesis of `not_differentiableAt_of_frequently_ne`
    is satisfiable: the one-bit-saved-at-time-0 step function has no derivative at 0. -/
theorem derivative_nonvacuity :
    HasDerivAt (fun s : ℝ => (((fun _ : ℝ => (7 : ℤ)) s : ℤ) : ℝ)) 0 0 ∧
    ¬ DifferentiableAt ℝ (fun s : ℝ => (((fun s : ℝ => if s < 0 then (1 : ℤ) else 0) s : ℤ) : ℝ)) 0 := by
  refine ⟨by simpa using hasDerivAt_const (0 : ℝ) (7 : ℝ), ?_⟩
  apply not_differentiableAt_of_frequently_ne
  rw [Filter.Frequently]
  intro hev
  rw [Metric.eventually_nhds_iff] at hev
  obtain ⟨ε, hε, hball⟩ := hev
  have := hball (y := -(ε / 2)) (by rw [Real.dist_eq, sub_zero, abs_neg, abs_of_pos (by linarith)]; linarith)
  have hneg : -(ε / 2) < 0 := by linarith
  simp [hneg] at this

/-! ## (iii) The old compressor on the longer history: three conventions -/

/-- Total compression-progress reward over `n` steps, `C s t` = code length of the length-`t`
    history under the compressor held at step `s`. -/
def totalProgress (C : ℕ → ℕ → ℝ) (n : ℕ) : ℝ :=
  ∑ t ∈ range n, (C t (t + 1) - C (t + 1) (t + 1))

/-- View (i): the compressor state at step `s` is frozen and charges `ℓ s i` for symbol `i`. -/
def frozenView (ℓ : ℕ → ℕ → ℝ) (s t : ℕ) : ℝ := ∑ i ∈ range t, ℓ s i

/-- View (ii): one fixed adaptive program; symbol `i` always costs `ℓ i i`. The state argument
    is ignored by design. -/
def adaptiveView (ℓ : ℕ → ℕ → ℝ) (_s t : ℕ) : ℝ := ∑ i ∈ range t, ℓ i i

/-- View (iii): reproduce the first `s` symbols in `P s` bits, store every later symbol raw. -/
def rawExtensionView (P : ℕ → ℝ) (raw : ℝ) (s t : ℕ) : ℝ := P s + raw * ((t : ℝ) - s)

/-- The accounting identity of instrument_00_telescoping.lean, restated for `totalProgress`. -/
theorem totalProgress_telescope (C : ℕ → ℕ → ℝ) (n : ℕ) :
    totalProgress C n = ∑ t ∈ range n, (C t (t + 1) - C t t) + C 0 0 - C n n := by
  unfold totalProgress
  induction n with
  | zero => simp
  | succ m ih => rw [sum_range_succ, sum_range_succ, ih]; ring

theorem views_agree_online (ℓ : ℕ → ℕ → ℝ) (t : ℕ) :
    frozenView ℓ t (t + 1) - frozenView ℓ t t = adaptiveView ℓ t (t + 1) - adaptiveView ℓ t t := by
  unfold frozenView adaptiveView
  rw [sum_range_succ, sum_range_succ]; ring

theorem adaptiveView_total (ℓ : ℕ → ℕ → ℝ) (n : ℕ) : totalProgress (adaptiveView ℓ) n = 0 := by
  unfold totalProgress adaptiveView
  simp

theorem frozenView_total (ℓ : ℕ → ℕ → ℝ) (n : ℕ) :
    totalProgress (frozenView ℓ) n = ∑ t ∈ range n, (ℓ t t - ℓ n t) := by
  rw [totalProgress_telescope]
  have h1 : ∀ t, frozenView ℓ t (t + 1) - frozenView ℓ t t = ℓ t t := by
    intro t; unfold frozenView; rw [sum_range_succ]; ring
  simp only [h1]
  unfold frozenView
  rw [sum_sub_distrib]
  simp

theorem rawExtensionView_total (P : ℕ → ℝ) (raw : ℝ) (n : ℕ) :
    totalProgress (rawExtensionView P raw) n = n * raw + P 0 - P n := by
  unfold totalProgress
  have h : ∀ t : ℕ, rawExtensionView P raw t (t + 1) - rawExtensionView P raw (t + 1) (t + 1)
      = (P t - P (t + 1)) + raw := by
    intro t; unfold rawExtensionView; push_cast; ring
  simp only [h]
  rw [sum_add_distrib, sum_range_sub', sum_const, card_range, nsmul_eq_mul]
  ring

/-- **Three conventions, three lifetime rewards.** -/
theorem three_conventions (ℓ : ℕ → ℕ → ℝ) (raw : ℝ) (n : ℕ) :
    totalProgress (adaptiveView ℓ) n = 0
      ∧ totalProgress (frozenView ℓ) n = ∑ t ∈ range n, (ℓ t t - ℓ n t)
      ∧ totalProgress (rawExtensionView (fun s => ∑ i ∈ range s, ℓ i i) raw) n
          = n * raw - ∑ t ∈ range n, ℓ t t := by
  refine ⟨adaptiveView_total ℓ n, frozenView_total ℓ n, ?_⟩
  rw [rawExtensionView_total]
  simp

/-- **Same predictions, different reward** (`ℓ s i = 1/(s+1)`, three steps). -/
theorem same_predictions_two_rewards :
    (∀ t, frozenView (fun s _ => 1 / ((s : ℝ) + 1)) t (t + 1) - frozenView (fun s _ => 1 / ((s : ℝ) + 1)) t t
        = adaptiveView (fun s _ => 1 / ((s : ℝ) + 1)) t (t + 1) - adaptiveView (fun s _ => 1 / ((s : ℝ) + 1)) t t)
      ∧ totalProgress (frozenView (fun s _ => 1 / ((s : ℝ) + 1))) 3 = 13 / 12
      ∧ totalProgress (adaptiveView (fun s _ => 1 / ((s : ℝ) + 1))) 3 = 0 := by
  refine ⟨fun t => views_agree_online _ t, ?_, adaptiveView_total _ 3⟩
  rw [frozenView_total]
  simp [sum_range_succ]
  norm_num

/-- [PROBER] CORRECTION to the candidate's informal statement (iii). The raw-extension view does
    NOT charge "the same amount for every symbol on arrival": its marginal cost for the new
    symbol under the not-yet-updated state is `raw`, whatever `P` is. -/
theorem rawExtensionView_online_cost (P : ℕ → ℝ) (raw : ℝ) (t : ℕ) :
    rawExtensionView P raw t (t + 1) - rawExtensionView P raw t t = raw := by
  unfold rawExtensionView; push_cast; ring

/-- [PROBER] Hence view (iii) agrees online with views (i)/(ii) at step `t` iff the learner's own
    arrival charge is already `raw`: it is a different online coder that shares only the hindsight
    lengths `C t t` with view (ii). -/
theorem rawExtensionView_agrees_online_iff (ℓ : ℕ → ℕ → ℝ) (raw : ℝ) (t : ℕ) :
    rawExtensionView (fun s => ∑ i ∈ range s, ℓ i i) raw t (t + 1)
        - rawExtensionView (fun s => ∑ i ∈ range s, ℓ i i) raw t t
      = adaptiveView ℓ t (t + 1) - adaptiveView ℓ t t ↔ ℓ t t = raw := by
  rw [rawExtensionView_online_cost]
  unfold adaptiveView
  rw [sum_range_succ]
  constructor <;> intro h <;> linarith

/-- [PROBER] What views (ii) and (iii) DO share: the hindsight (diagonal) code lengths. So the
    reward is not a function of the diagonal `t ↦ C t t` either. -/
theorem rawExtensionView_diag_eq_adaptive (ℓ : ℕ → ℕ → ℝ) (raw : ℝ) (t : ℕ) :
    rawExtensionView (fun s => ∑ i ∈ range s, ℓ i i) raw t t = adaptiveView ℓ t t := by
  unfold rawExtensionView adaptiveView; simp

/-- [PROBER] Degenerate cases: empty history earns nothing in every convention; a constant
    compressor (`ℓ s i` independent of `s`) earns nothing in the frozen view. -/
theorem conventions_degenerate (ℓ : ℕ → ℕ → ℝ) (c : ℕ → ℝ) (P : ℕ → ℝ) (raw : ℝ) (n : ℕ) :
    totalProgress (frozenView ℓ) 0 = 0 ∧ totalProgress (rawExtensionView P raw) 0 = 0
      ∧ totalProgress (frozenView (fun _ i => c i)) n = 0 := by
  refine ⟨by simp [totalProgress], by simp [totalProgress], ?_⟩
  rw [frozenView_total]; simp

/-! ## (iv) The reward inside its own history (long version eqs (2), (5); SICE principles 1 + 3) -/

/-- `A r`, `B r` = code length of the grown history under the old / new compressor when the
    newest history element carries reward entry `r`. Eq. (5) with f(a,b) = a - b, r_ext = 0
    demands r = A r - B r. `A`, `B` here are INVENTED witnesses, not derived from a compressor. -/
theorem sync_reward_no_solution :
    ∃ A B : ℝ → ℝ, (∀ r, 0 ≤ A r) ∧ (∀ r, 0 ≤ B r) ∧ ¬ ∃ r : ℝ, r = A r - B r := by
  refine ⟨fun r => |r| + 1, fun _ => 0, fun r => by positivity, fun _ => le_refl 0, ?_⟩
  rintro ⟨r, hr⟩
  simp only [sub_zero] at hr
  have h1 : r ≤ |r| := le_abs_self r
  linarith

/-- Bounded, integer-valued witness: one bit iff `r ≤ 0`. -/
theorem sync_reward_liar_no_solution :
    ¬ ∃ r : ℝ, r = (fun r : ℝ => if r ≤ 0 then (1 : ℝ) else 0) r - (fun _ : ℝ => (0 : ℝ)) r := by
  rintro ⟨r, hr⟩
  simp only [sub_zero] at hr
  by_cases h : r ≤ 0
  · rw [if_pos h] at hr; linarith
  · rw [if_neg h] at hr; exact h (le_of_eq hr)

theorem sync_reward_two_solutions :
    ∃ A B : ℝ → ℝ, (∀ r, 0 ≤ A r) ∧ (∀ r, 0 ≤ B r) ∧
      ∃ r₁ r₂ : ℝ, r₁ ≠ r₂ ∧ r₁ = A r₁ - B r₁ ∧ r₂ = A r₂ - B r₂ := by
  refine ⟨fun r => r ^ 2, fun _ => 0, fun r => sq_nonneg r, fun _ => le_refl 0, 0, 1, ?_, ?_, ?_⟩
  · norm_num
  · norm_num
  · norm_num

theorem sync_reward_unique_of_const (a b : ℝ) : ∃! r : ℝ, r = (fun _ : ℝ => a) r - (fun _ : ℝ => b) r :=
  ⟨a - b, rfl, fun _ hy => hy⟩

/-- [PROBER] The honest positive companion to the two counter-models: the synchronous equation
    has exactly one solution whenever the progress `A - B` depends on the reward entry with
    Lipschitz constant `K < 1` (Banach). `sync_reward_unique_of_const` is the case `K = 0`;
    the no-solution witness `|r| + 1` has constant exactly 1, so `K < 1` is sharp. -/
theorem sync_reward_unique_of_contraction (A B : ℝ → ℝ) (K : NNReal) (hK : K < 1)
    (hL : LipschitzWith K (fun r => A r - B r)) : ∃! r : ℝ, r = A r - B r := by
  have hc : ContractingWith K (fun r => A r - B r) := ⟨hK, hL⟩
  obtain ⟨x, hx, -⟩ := hc.exists_fixedPoint (0 : ℝ) (edist_ne_top _ _)
  refine ⟨x, hx.symm, fun y hy => ?_⟩
  exact hc.fixedPoint_unique' (show Function.IsFixedPt _ y from hy.symm) hx

/-- [PROBER] Sharpness of `K < 1`: the no-solution witness is 1-Lipschitz. -/
theorem sync_reward_no_solution_lipschitz_one :
    LipschitzWith 1 (fun r : ℝ => (|r| + 1) - 0) ∧ ¬ ∃ r : ℝ, r = (|r| + 1) - 0 := by
  refine ⟨?_, ?_⟩
  · apply LipschitzWith.of_dist_le_mul
    intro x y
    simp only [sub_zero, NNReal.coe_one, one_mul, Real.dist_eq]
    have := abs_abs_sub_abs_le_abs_sub x y
    have e : (|x| + 1) - (|y| + 1) = |x| - |y| := by ring
    rw [e]; exact this
  · rintro ⟨r, hr⟩
    have h1 : r ≤ |r| := le_abs_self r
    linarith

/-- The delayed scheme: the reward at step t+1 is `F t` of the reward sequence, read only at
    indices ≤ t (entries beyond are zero-filled here; `hF` below makes the filler irrelevant). -/
noncomputable def delayedReward (F : ℕ → (ℕ → ℝ) → ℝ) (r0 : ℝ) : ℕ → ℝ
  | 0 => r0
  | t + 1 => F t (fun i => if _h : i < t + 1 then delayedReward F r0 i else 0)

/-- With a one-step delay the reward sequence exists and is unique. -/
theorem delayed_reward_exists_unique (F : ℕ → (ℕ → ℝ) → ℝ) (r0 : ℝ)
    (hF : ∀ t (r r' : ℕ → ℝ), (∀ i, i ≤ t → r i = r' i) → F t r = F t r') :
    ∃! r : ℕ → ℝ, r 0 = r0 ∧ ∀ t, r (t + 1) = F t r := by
  refine ⟨delayedReward F r0, ⟨by rw [delayedReward], fun t => ?_⟩, ?_⟩
  · rw [delayedReward]
    refine hF t _ _ (fun i hi => ?_)
    have : i < t + 1 := Nat.lt_succ_of_le hi
    simp [this]
  · rintro r ⟨h0, hstep⟩
    have key : ∀ t, ∀ i, i ≤ t → r i = delayedReward F r0 i := by
      intro t
      induction t with
      | zero =>
        intro i hi
        have : i = 0 := Nat.le_zero.mp hi
        subst this
        rw [h0, delayedReward]
      | succ t ih =>
        intro i hi
        rcases Nat.lt_or_ge i (t + 1) with hlt | hge
        · exact ih i (Nat.lt_succ_iff.mp hlt)
        · have hi' : i = t + 1 := le_antisymm hi hge
          subst hi'
          rw [hstep t, delayedReward]
          refine hF t _ _ (fun j hj => ?_)
          have hjlt : j < t + 1 := Nat.lt_succ_of_le hj
          simp [hjlt, ih j hj]
    funext t
    exact key t t (le_refl t)

/-- Control: without locality there may be no reward sequence. -/
theorem delayed_reward_needs_locality :
    ¬ ∃ r : ℕ → ℝ, r 0 = 0 ∧ ∀ t, r (t + 1) = (fun (t : ℕ) (r : ℕ → ℝ) => r (t + 1) + 1) t r := by
  rintro ⟨r, -, h⟩
  have := h 0
  simp at this

/-- [PROBER] Non-vacuity of `hF` with a reward that genuinely feeds back: F t r = r t + 1
    satisfies locality and the unique sequence is r t = r0 + t. -/
theorem delayed_reward_nonvacuous (r0 : ℝ) :
    (∀ t (r r' : ℕ → ℝ), (∀ i, i ≤ t → r i = r' i) →
        (fun (t : ℕ) (r : ℕ → ℝ) => r t + 1) t r = (fun (t : ℕ) (r : ℕ → ℝ) => r t + 1) t r') ∧
    ((fun t : ℕ => r0 + t) 0 = r0 ∧
      ∀ t, (fun t : ℕ => r0 + t) (t + 1) = (fun (t : ℕ) (r : ℕ → ℝ) => r t + 1) t (fun t : ℕ => r0 + t)) := by
  refine ⟨fun t r r' h => by simp [h t le_rfl], by simp, fun t => by push_cast; ring⟩

end SchmidhuberScope.C12

open SchmidhuberScope.C12
#print axioms interestingness_pos_iff_neg_constant
#print axioms printed_sign_interest_nonneg_iff
#print axioms repaired_sign_interest_nonneg_iff
#print axioms sign_trilemma
#print axioms literal_reading_interestingness_nonpos
#print axioms corrected_reading_interestingness_pos_iff
#print axioms sign_trilemma_tight
#print axioms printed_sign_iff_fails_at_zero
#print axioms differentiableAt_intCast_locally_const
#print axioms hasDerivAt_intCast_eq_zero
#print axioms hasDerivAt_natCast_eq_zero
#print axioms not_differentiableAt_of_frequently_ne
#print axioms derivative_nonvacuity
#print axioms totalProgress_telescope
#print axioms views_agree_online
#print axioms adaptiveView_total
#print axioms frozenView_total
#print axioms rawExtensionView_total
#print axioms three_conventions
#print axioms same_predictions_two_rewards
#print axioms rawExtensionView_online_cost
#print axioms rawExtensionView_agrees_online_iff
#print axioms rawExtensionView_diag_eq_adaptive
#print axioms conventions_degenerate
#print axioms sync_reward_no_solution
#print axioms sync_reward_liar_no_solution
#print axioms sync_reward_two_solutions
#print axioms sync_reward_unique_of_const
#print axioms sync_reward_unique_of_contraction
#print axioms sync_reward_no_solution_lipschitz_one
#print axioms delayed_reward_exists_unique
#print axioms delayed_reward_needs_locality
#print axioms delayed_reward_nonvacuous
