import Mathlib.Tactic
import PhysProof.Validation.TestablePrediction

/-! Scoping check (2026-10-04, map reader self_data). NOT a project module.
The `genuine` column of `.proof-kind-history.jsonl` at HEAD fa82c1040, restricted to the
329 rows whose `session` is an integer (Linux seat; the four Mac rows 902m-905m dropped),
in file order, sessions 576..913. -/

set_option maxRecDepth 100000

namespace SchmidhuberScope

/-- genuine count per recorded session, Linux seat, file order. -/
def genuineSeries : List ℤ :=
  [723, 723, 723, 723, 723, 723, 723, 723, 723, 723, 723, 723, 723, 723, 723, 723, 723, 723, 723, 723,
   723, 723, 723, 723, 723, 723, 723, 723, 723, 723, 723, 723, 723, 723, 723, 723, 723, 724, 724, 724,
   724, 724, 724, 724, 724, 724, 724, 724, 724, 724, 724, 724, 724, 724, 724, 724, 724, 724, 724, 726,
   726, 726, 726, 726, 726, 726, 726, 726, 726, 726, 726, 711, 714, 715, 714, 715, 715, 715, 715, 715,
   715, 715, 715, 715, 715, 715, 584, 584, 584, 584, 584, 584, 584, 584, 584, 584, 584, 584, 586, 586,
   586, 586, 586, 586, 586, 586, 586, 586, 586, 586, 586, 586, 586, 586, 586, 586, 586, 586, 586, 586,
   586, 586, 586, 586, 586, 586, 586, 586, 586, 586, 586, 588, 589, 589, 589, 589, 589, 589, 589, 589,
   589, 589, 589, 589, 589, 589, 589, 589, 589, 589, 589, 589, 589, 589, 589, 589, 589, 589, 589, 589,
   589, 589, 589, 589, 589, 589, 589, 589, 589, 589, 589, 589, 589, 589, 589, 589, 589, 589, 589, 589,
   589, 589, 589, 589, 589, 589, 589, 589, 589, 589, 589, 589, 589, 590, 590, 590, 590, 590, 590, 591,
   591, 591, 591, 591, 591, 591, 591, 591, 591, 591, 591, 591, 591, 591, 591, 591, 577, 580, 580, 580,
   580, 580, 580, 580, 580, 580, 580, 580, 580, 580, 580, 580, 580, 580, 580, 580, 580, 580, 580, 580,
   580, 580, 580, 580, 580, 580, 580, 580, 580, 580, 580, 580, 580, 580, 580, 580, 580, 575, 577, 577,
   577, 577, 577, 577, 577, 577, 577, 577, 577, 577, 577, 577, 577, 577, 577, 577, 577, 577, 577, 577,
   577, 577, 577, 577, 577, 577, 577, 577, 577, 577, 577, 577, 577, 577, 577, 577, 577, 577, 577, 577,
   577, 577, 577, 577, 577, 557, 557, 557, 557, 557, 557, 557, 557, 557, 557, 557, 557, 557, 557, 549,
   549, 549, 549, 549, 554, 554, 554, 554, 554]

/-- consecutive differences: the "reward = progress" signal of paper S2 principle 3
    read off the project's own headline counter. -/
def deltas : List ℤ → List ℤ
  | a :: b :: t => (b - a) :: deltas (b :: t)
  | _ => []

theorem series_length : genuineSeries.length = 329 := by decide

/-- 308 of 328 steps carry zero reward; 13 positive; 7 negative. -/
theorem reward_sign_census :
    ((deltas genuineSeries).filter (· = 0)).length = 308 ∧
    ((deltas genuineSeries).filter (0 < ·)).length = 13 ∧
    ((deltas genuineSeries).filter (· < 0)).length = 7 := by decide

/-- cumulative reward over the window is negative: -169. -/
theorem cumulative_reward : (deltas genuineSeries).sum = -169 := by decide

/-- positive part +25, negative part -194. -/
theorem reward_parts :
    ((deltas genuineSeries).filter (0 < ·)).sum = 25 ∧
    ((deltas genuineSeries).filter (· < 0)).sum = -194 := by decide

/-- largest single-step gain is 5, largest drop is 131. -/
theorem reward_extremes :
    (∀ d ∈ deltas genuineSeries, d ≤ 5) ∧ (5 ∈ deltas genuineSeries) ∧
    (∀ d ∈ deltas genuineSeries, -131 ≤ d) ∧ ((-131 : ℤ) ∈ deltas genuineSeries) := by decide

/-- The live extractable fraction 554/649 has LEFT the published (84 %, 85 %) bracket of
    `PhysProof.physproof_extractable_fraction_bracket` (which is about the literals 557/657). -/
theorem live_fraction_exits_published_bracket : ¬ ((554 : ℚ) / 649 < 85 / 100) := by norm_num

/-- Telescoping on the real series: sum of deltas = last - first. -/
theorem telescopes : (deltas genuineSeries).sum = 554 - 723 := by decide

end SchmidhuberScope

#print axioms SchmidhuberScope.reward_sign_census
#print axioms SchmidhuberScope.cumulative_reward
#print axioms SchmidhuberScope.reward_extremes
#print axioms SchmidhuberScope.live_fraction_exits_published_bracket
