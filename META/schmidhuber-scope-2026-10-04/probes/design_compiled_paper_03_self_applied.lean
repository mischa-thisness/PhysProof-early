/-
Scoping instrument (designer, lens compiled_paper, 2026-10-04). NOT project source.
PhysProof read as the subject of the paper's S6 experiment, on two of its own instruments.
All lists are transcriptions; Lean checks statistics of the lists, not the lists against the files.
-/
import Mathlib.Tactic

set_option autoImplicit false
set_option maxRecDepth 100000

namespace SchmidhuberScope.CompiledPaper.SelfApplied

/-- consecutive differences -/
def deltas : List ℤ → List ℤ
  | a :: b :: t => (b - a) :: deltas (b :: t)
  | _ => []

/-- Instrument 1: `genuine` column of `.proof-kind-history.jsonl`, Linux-seat rows, file order,
    sessions 576..913 (list copied from probes/self_data_01_reward_series.lean). -/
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

/-- Instrument 2 (AD HOC recount, scoping script, not an official instrument): number of distinct
    non-kernel, non-sorryAx axioms named in `.axiom-closure-census.json` at the 16 commits that touched
    the file (4801e782f .. 93871365e, 2026-08-17 .. 2026-09-26) plus the uncommitted working-tree file
    generated 2026-09-29T16:44:14. -/
def axiomBase : List ℤ :=
  [199, 200, 200, 200, 200, 200, 200, 198, 198, 196, 196, 184, 184, 183, 183, 183, 182]

/-- Same commits: the census `pure` count. -/
def censusPure : List ℤ :=
  [16523, 17200, 17192, 17868, 18005, 18044, 18060, 18060, 18512, 18545, 18547, 19412, 19466,
   19582, 19755, 19896, 20028]

/-- S3.7 on instrument 1: every unusually large move of the headline counter is a LOSS.
    Exactly five steps move by 8 or more, all negative; no gain exceeds 5. -/
theorem headline_large_moves_all_negative :
    ((deltas genuineSeries).filter (fun d => d ≤ -8)).length = 5 ∧
    (∀ d ∈ deltas genuineSeries, d ≤ 5) ∧
    ((deltas genuineSeries).filter (fun d => d ≤ -8)).sum = -188 := by decide

/-- S3.7 on instrument 2: the trusted axiom base moved on 6 of 16 steps; five are reductions
    (2, 2, 12, 1, 1), one is an increase of 1; net 199 -> 182. -/
theorem axiom_base_census :
    ((deltas axiomBase).filter (· = 0)).length = 10 ∧
    ((deltas axiomBase).filter (· < 0)).length = 5 ∧
    ((deltas axiomBase).filter (0 < ·)).length = 1 ∧
    (deltas axiomBase).sum = -17 ∧
    (∀ d ∈ deltas axiomBase, -12 ≤ d) ∧ ((-12 : ℤ) ∈ deltas axiomBase) := by decide

/-- S3.8 self-applied ("the subjective observer as a parameter"): over the last three census
    pins plus the working tree (sessions 911..913) the headline counter's last three rows are equal,
    while the axiom base fell by 1 and census-pure rose by 446. -/
theorem two_observers_disagree_911_913 :
    genuineSeries.drop 326 = [554, 554, 554] ∧
    axiomBase.drop 13 = [183, 183, 183, 182] ∧
    censusPure.drop 13 = [19582, 19755, 19896, 20028] ∧
    (20028 : ℤ) - 19582 = 446 := by decide

/-- S3.3-3.4 self-applied: between the published pin (557 genuine of 657 headline, commit 2a36cb2d5)
    and HEAD fa82c1040 (554 of 649) the COUNT fell and the FRACTION rose. Which one is "beauty"
    decides the sign of "interestingness". -/
theorem two_pin_sign_split : (554 : ℤ) < 557 ∧ (557 : ℚ) / 657 < 554 / 649 := by
  constructor <;> norm_num

/-- The census volume series is not monotone either (one decrease, 17200 -> 17192). -/
theorem census_pure_not_monotone : (-8 : ℤ) ∈ deltas censusPure := by decide

end SchmidhuberScope.CompiledPaper.SelfApplied

open SchmidhuberScope.CompiledPaper.SelfApplied in
#print axioms headline_large_moves_all_negative
open SchmidhuberScope.CompiledPaper.SelfApplied in
#print axioms axiom_base_census
open SchmidhuberScope.CompiledPaper.SelfApplied in
#print axioms two_observers_disagree_911_913
open SchmidhuberScope.CompiledPaper.SelfApplied in
#print axioms two_pin_sign_split
