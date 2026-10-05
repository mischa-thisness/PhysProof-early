import Mathlib

/-! Scoping file (designer, lens "adversary", 2026-10-04). Not a tracked module.

Paper S3.5: "A vision-based agent that always stays in the dark will experience an extremely
compressible, soon totally predictable history of unchanging visual inputs. ... In both
cases the data is boring as it does not allow for further compression progress."
Paper S3.13: "Once a joke is known, however, it is not funny any more, because additional
compression progress is impossible."

A5. The dark room under a Laplace (rule-of-succession) learner with frozen-parameter
log-loss codes: every step pays strictly positive reward, the reward decays like 1/t, and
the lifetime total is log(n+1) - n*log((n+2)/(n+1)), which is unbounded.
A6. The known joke: for natural-number code lengths strict progress happens at most
`L 0` times and then stops for good; for real-valued code lengths (the same Laplace
learner on one fixed symbol) every retelling still pays, with total budget below log 2. -/

namespace SchmidhuberScope.Adversary

open Finset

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
    ring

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
theorem strict_steps_add_le (L : ℕ → ℕ) (hL : Antitone L) (n : ℕ) :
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

end SchmidhuberScope.Adversary

#print axioms SchmidhuberScope.Adversary.darkReward_pos
#print axioms SchmidhuberScope.Adversary.darkReward_le
#print axioms SchmidhuberScope.Adversary.dark_total
#print axioms SchmidhuberScope.Adversary.dark_total_bracket
#print axioms SchmidhuberScope.Adversary.dark_total_unbounded
#print axioms SchmidhuberScope.Adversary.strict_steps_add_le
#print axioms SchmidhuberScope.Adversary.nat_code_eventually_constant
#print axioms SchmidhuberScope.Adversary.laplace_joke_always_funny
#print axioms SchmidhuberScope.Adversary.laplace_joke_budget
#print axioms SchmidhuberScope.Adversary.real_code_progress_tendsto_zero
