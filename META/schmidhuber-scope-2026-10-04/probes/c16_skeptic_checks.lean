/-
c16 prober file (scoping pass 2026-10-04). NOT project source; nothing here is landed.

Schmidhuber 2009 (J. SICE 48(1) 21-32) S3.7 / S3.8 / S6, self-applied to PhysProof's own
headline `genuine` counter and to an ad hoc axiom-base recount.

WHAT LEAN CHECKS: closed arithmetic on the list literals below.
WHAT LEAN DOES NOT CHECK: that the literals equal the files. That was re-derived by the prober
with an independent Python read (see verdicts/c16_probe.md, M1). Provenance of each literal:

* `sessionIds`, `genuineSeries`  — `.proof-kind-history.jsonl`, WORKING TREE of 2026-10-04,
  rows whose `session` is a JSON integer (Linux seat), file order. The last row (session 913)
  is UNCOMMITTED: `git show fa82c1040:.proof-kind-history.jsonl` ends at session 912.
  `genuineAtHead` is the committed prefix.
* `genuineAllRows` — same file, every row (the four Mac-seat rows 902m..905m interleaved).
* `axiomBaseNative`, `axiomBaseDeclared`, `censusPure` — `.axiom-closure-census.json` at the 16
  commits that touched it (4801e782f .. 93871365e) plus the uncommitted working-tree file
  (generated 2026-09-29T16:44:14Z). "base" = keys of `carriers` other than `sorryAx`;
  "native" = those keys containing `native_decide`; "declared" = the rest. AD HOC recount, not
  an official instrument. The working-tree point is STALE relative to HEAD: it still lists
  `stones_theorem_bijection_nontrivial_axiom`, which HEAD's source no longer declares.
-/
import Mathlib.Tactic
import PhysProof.Validation.TestablePrediction
import PhysProof.Validation.Consistency

set_option autoImplicit false

namespace SchmidhuberScope.C16

open PhysProof

/-! ## Data -/

/-- consecutive differences: the "reward = progress" signal (paper S2 principle 3). -/
def deltas : List ℤ → List ℤ
  | a :: b :: t => (b - a) :: deltas (b :: t)
  | _ => []

/-- integer session ids of the recorded rows, file order. -/
def sessionIds : List ℤ :=
  [576, 577, 578, 579, 580, 581, 582, 583, 584, 585, 586, 587, 588, 589, 590, 591, 592, 593, 594, 595,
   596, 597, 598, 599, 600, 601, 602, 603, 604, 605, 606, 607, 608, 609, 610, 611, 612, 613, 614, 615,
   616, 617, 618, 619, 620, 621, 622, 623, 624, 625, 626, 627, 628, 629, 630, 631, 632, 633, 634, 635,
   636, 637, 638, 639, 640, 641, 642, 643, 644, 645, 646, 648, 649, 650, 651, 653, 654, 655, 656, 657,
   658, 659, 660, 661, 662, 663, 664, 665, 666, 667, 668, 670, 671, 672, 673, 674, 675, 676, 677, 678,
   679, 680, 681, 682, 683, 684, 685, 686, 687, 688, 690, 691, 692, 693, 694, 695, 696, 697, 698, 699,
   700, 701, 702, 703, 704, 705, 706, 707, 708, 709, 710, 711, 713, 714, 715, 716, 717, 718, 719, 720,
   721, 722, 723, 724, 725, 726, 727, 728, 729, 730, 731, 732, 733, 734, 735, 736, 737, 738, 739, 740,
   741, 742, 743, 744, 745, 746, 747, 748, 749, 750, 751, 752, 753, 754, 755, 756, 757, 758, 759, 760,
   761, 762, 763, 764, 765, 766, 767, 768, 769, 770, 771, 772, 774, 775, 776, 777, 778, 779, 780, 781,
   782, 783, 784, 785, 786, 787, 788, 789, 790, 791, 792, 793, 794, 795, 796, 797, 798, 799, 800, 801,
   802, 803, 804, 805, 806, 807, 808, 809, 810, 811, 812, 813, 814, 815, 816, 817, 818, 819, 820, 821,
   822, 823, 824, 825, 826, 827, 828, 829, 830, 831, 832, 833, 834, 835, 836, 837, 838, 839, 840, 841,
   843, 844, 845, 846, 847, 848, 849, 850, 851, 852, 853, 854, 855, 856, 857, 858, 859, 860, 861, 862,
   863, 864, 865, 866, 867, 868, 869, 870, 871, 872, 873, 874, 875, 876, 877, 878, 879, 880, 881, 882,
   883, 884, 885, 886, 887, 888, 889, 890, 891, 892, 893, 894, 895, 896, 897, 898, 899, 900, 901, 902,
   903, 904, 905, 906, 909, 910, 911, 912, 913]

/-- `genuine` per integer-session row, file order, sessions 576..913 (working tree). -/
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

/-- `genuine` on EVERY row of the file (Mac-seat rows interleaved), file order. -/
def genuineAllRows : List ℤ :=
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
   557, 549, 557, 549, 557, 549, 557, 549, 554, 554, 554, 554, 554]

/-- the committed prefix: what `git show fa82c1040:.proof-kind-history.jsonl` holds. -/
def genuineAtHead : List ℤ := genuineSeries.dropLast

/-- ad hoc axiom-base recount, `native_decide` auxiliary axioms only. -/
def axiomBaseNative : List ℤ :=
  [42, 42, 42, 42, 42, 42, 42, 42, 42, 42, 42, 34, 34, 34, 34, 34, 34]

/-- ad hoc axiom-base recount, declared (non-`native_decide`, non-`sorryAx`) axioms only. -/
def axiomBaseDeclared : List ℤ :=
  [157, 158, 158, 158, 158, 158, 158, 156, 156, 154, 154, 150, 150, 149, 149, 149, 148]

/-- the candidate's `axiomBase` literal. -/
def axiomBase : List ℤ :=
  [199, 200, 200, 200, 200, 200, 200, 198, 198, 196, 196, 184, 184, 183, 183, 183, 182]

/-- census `pure` count at the same 17 points. -/
def censusPure : List ℤ :=
  [16523, 17200, 17192, 17868, 18005, 18044, 18060, 18060, 18512, 18545, 18547, 19412, 19466,
   19582, 19755, 19896, 20028]

/-! ## Shape of the record (hidden-constraint checks) -/

set_option maxRecDepth 100000 in
/-- 329 rows, sessions 576..913, strictly increasing, but NOT contiguous: 8 steps skip ids
    (seven skip one id, one skips two). A "step" is between consecutive recorded rows. -/
theorem series_shape :
    genuineSeries.length = 329 ∧ sessionIds.length = 329 ∧
    sessionIds.head? = some 576 ∧ sessionIds.getLast? = some 913 ∧
    (∀ d ∈ deltas sessionIds, 1 ≤ d) ∧
    ((deltas sessionIds).filter (· ≠ 1)).length = 8 ∧
    ((deltas sessionIds).filter (· ≠ 1)).sum = 17 := by decide +kernel

set_option maxRecDepth 100000 in
/-- The integer-session series IS the all-rows series with file indices 320, 322, 324, 326
    (the Mac-seat rows) removed. -/
theorem seat_filter_is_four_deletions :
    ((genuineAllRows.zipIdx.filter (fun p => p.2 ∉ [320, 322, 324, 326])).map Prod.fst)
      = genuineSeries := by decide +kernel

/-! ## S6 on the headline counter: reward sparsity -/

set_option maxRecDepth 100000 in
/-- 308 of 328 steps carry zero reward; 13 positive; 7 negative (working tree). -/
theorem reward_sign_census :
    (deltas genuineSeries).length = 328 ∧
    ((deltas genuineSeries).filter (· = 0)).length = 308 ∧
    ((deltas genuineSeries).filter (0 < ·)).length = 13 ∧
    ((deltas genuineSeries).filter (· < 0)).length = 7 := by decide +kernel

set_option maxRecDepth 100000 in
/-- The same census on the COMMITTED file (HEAD fa82c1040): 327 steps, 307 / 13 / 7.
    The candidate's "328-step record" needs the uncommitted session-913 row. -/
theorem reward_sign_census_at_head :
    (deltas genuineAtHead).length = 327 ∧
    ((deltas genuineAtHead).filter (· = 0)).length = 307 ∧
    ((deltas genuineAtHead).filter (0 < ·)).length = 13 ∧
    ((deltas genuineAtHead).filter (· < 0)).length = 7 := by decide +kernel

/-! ## S3.7 on the headline counter -/

set_option maxRecDepth 100000 in
/-- Exactly five steps move by 8 or more, all are losses summing to -188; no gain exceeds 5.
    (Integer-session rows only: see the refutation below.) -/
theorem headline_large_moves_all_negative :
    ((deltas genuineSeries).filter (fun d => d ≤ -8)).length = 5 ∧
    (∀ d ∈ deltas genuineSeries, d ≤ 5) ∧
    ((deltas genuineSeries).filter (fun d => d ≤ -8)).sum = -188 := by decide +kernel

set_option maxRecDepth 100000 in
/-- the five large moves, in order. -/
theorem headline_large_moves_list :
    (deltas genuineSeries).filter (fun d => d ≤ -8) = [-15, -131, -14, -20, -8] := by
  decide +kernel

set_option maxRecDepth 100000 in
/-- REFUTATION of the unfiltered statement. On the file as written (all 333 rows, file order)
    "no gain exceeds 5" is FALSE: there are four steps of +8 (and nine steps of magnitude >= 8
    on the loss side), and the sign census is 304 / 17 / 11. The headline theorem is a fact
    about the seat-filtered series only. -/
theorem headline_large_moves_fails_without_seat_filter :
    ¬ (∀ d ∈ deltas genuineAllRows, d ≤ 5) ∧
    (deltas genuineAllRows).filter (fun d => 8 ≤ d) = [8, 8, 8, 8] ∧
    ((deltas genuineAllRows).filter (fun d => d ≤ -8)).length = 9 ∧
    ((deltas genuineAllRows).filter (· = 0)).length = 304 ∧
    ((deltas genuineAllRows).filter (0 < ·)).length = 17 ∧
    ((deltas genuineAllRows).filter (· < 0)).length = 11 := by decide +kernel

/-! ## S3.7 on the ad hoc axiom base -/

/-- the candidate's literal is the pointwise sum of the two components. -/
theorem axiomBase_split :
    axiomBase = List.zipWith (· + ·) axiomBaseNative axiomBaseDeclared := by decide

/-- 10 zero, 5 negative, 1 positive steps; net -17; largest drop -12. -/
theorem axiom_base_census :
    ((deltas axiomBase).filter (· = 0)).length = 10 ∧
    ((deltas axiomBase).filter (· < 0)).length = 5 ∧
    ((deltas axiomBase).filter (0 < ·)).length = 1 ∧
    (deltas axiomBase).sum = -17 ∧
    (∀ d ∈ deltas axiomBase, -12 ≤ d) ∧ ((-12 : ℤ) ∈ deltas axiomBase) := by decide

/-- HIDDEN CONSTRAINT made explicit: the "largest drop -12" is -8 `native_decide` auxiliary
    axioms and -4 declared axioms, at the same step (index 10); the native component moves on
    no other step; of the net -17, declared axioms account for -9. -/
theorem axiom_base_largest_drop_is_mostly_native :
    (deltas axiomBase)[10]? = some (-12) ∧
    (deltas axiomBaseNative)[10]? = some (-8) ∧
    (deltas axiomBaseDeclared)[10]? = some (-4) ∧
    ((deltas axiomBaseNative).filter (· ≠ 0)).length = 1 ∧
    (deltas axiomBaseNative).sum = -8 ∧
    (deltas axiomBaseDeclared).sum = -9 := by decide

/-! ## S3.8: two observers -/

set_option maxRecDepth 100000 in
/-- Over sessions 911..913 the headline counter is flat while the ad hoc axiom base falls by 1
    and census-pure rises by 446. Three headline rows against four census points. -/
theorem two_observers_disagree_911_913 :
    genuineSeries.drop 326 = [554, 554, 554] ∧
    sessionIds.drop 326 = [911, 912, 913] ∧
    axiomBase.drop 13 = [183, 183, 183, 182] ∧
    censusPure.drop 13 = [19582, 19755, 19896, 20028] ∧
    (20028 : ℤ) - 19582 = 446 := by decide +kernel

/-- Between the published pin (557 of 657) and the working tree (554 of 649) the genuine COUNT
    fell and the genuine FRACTION rose. -/
theorem two_pin_sign_split : (554 : ℤ) < 557 ∧ (557 : ℚ) / 657 < 554 / 649 := by
  constructor <;> norm_num

/-- census-pure is not monotone either. -/
theorem census_pure_not_monotone : (-8 : ℤ) ∈ deltas censusPure := by decide

/-! ## Pre-registration (S6), stated against the in-tree Validation scaffold

No row after session 913 exists, so the pre-registered instance cannot be a closed term.
What CAN be kernel-checked now: the band is satisfiable and violable (not vacuous), and the same
band applied to the past (retrodiction) FAILS on the most recent window. -/

/-- number of positive steps in a series. -/
def positiveSteps (l : List ℤ) : ℕ := ((deltas l).filter (0 < ·)).length

/-- A count of positive steps as a zero-uncertainty in-tree `Measurement`. -/
def positiveStepsMeasurement (k : ℕ) : Measurement where
  experimentName := "PhysProof headline genuine counter: positive steps in a 50-step window"
  source := ".proof-kind-history.jsonl, integer-session rows only, file order; window stated at use site"
  doi := ""
  year := 2026
  value := k
  uncertainty := 0
  uncertainty_nonneg := le_refl 0
  dimension := Dimension.dimensionless

/-- P1, parametric in the future count `k` of positive steps among the next 50 integer-session
    steps: `k` lies in the band [5, 50]. -/
def P1 (k : ℕ) : Prop := (positiveStepsMeasurement k).consistentWith (Set.Icc 5 50)

/-- P1 is exactly `5 ≤ k ≤ 50`: satisfiable (k = 5) and violable (k = 4). -/
theorem P1_iff (k : ℕ) : P1 k ↔ 5 ≤ k ∧ k ≤ 50 := by
  unfold P1
  rw [Measurement.consistentWith_Icc_iff]
  simp [positiveStepsMeasurement]

theorem P1_satisfiable_and_violable : P1 5 ∧ ¬ P1 4 := by
  rw [P1_iff, P1_iff]; omega

/-- phantom label: the SAME band applied to the last 50 recorded steps (in-sample). -/
inductive SelfRewardSparsityRetrodiction : Type

/-- the last 51 integer-session rows = the last 50 steps. -/
def lastFiftySteps : List ℤ := genuineSeries.drop 278

noncomputable instance : TestablePrediction SelfRewardSparsityRetrodiction where
  theoreticalBound := Set.Icc 5 50
  measurement := positiveStepsMeasurement (positiveSteps lastFiftySteps)

set_option maxRecDepth 100000 in
theorem lastFifty_census :
    (deltas lastFiftySteps).length = 50 ∧ positiveSteps lastFiftySteps = 1 ∧
    ((deltas lastFiftySteps).filter (· < 0)).length = 2 := by decide +kernel

/-- RETRODICTION FAILS: on the most recent 50 steps the band [5, 50] is violated (1 positive
    step). P1 is "expected to fail" on this evidence. -/
theorem retrodiction_not_consistent :
    ¬ TestablePrediction.isConsistent (alpha := SelfRewardSparsityRetrodiction) := by
  change ¬ P1 (positiveSteps lastFiftySteps)
  rw [P1_iff, lastFifty_census.2.1]; omega

/-- positive-step counts of all 279 windows of 50 consecutive steps. -/
def windowCounts : List ℕ :=
  (List.range 279).map fun i => ((((deltas genuineSeries).drop i).take 50).filter (0 < ·)).length

set_option maxRecDepth 100000 in
/-- Base rate of P1 on the past: 23 of 279 windows meet the band, none exceeds 5, the last
    window has 1, and the overall rate 13/328 is below the band's floor 5/50. -/
theorem P1_base_rate :
    windowCounts.length = 279 ∧
    (windowCounts.filter (5 ≤ ·)).length = 23 ∧
    (∀ k ∈ windowCounts, k ≤ 5) ∧
    windowCounts.getLast? = some 1 ∧
    ((13 : ℚ) / 328 < 5 / 50) := by
  refine ⟨by decide +kernel, by decide +kernel, by decide +kernel, by decide +kernel, by norm_num⟩

/-- P3: the axiom base never rises over a future series. -/
def P3 (base : List ℤ) : Prop := ∀ d ∈ deltas base, d ≤ 0

/-- P3 is ALREADY FALSE in-sample: the historical ad hoc series has one rise (+1, step 0),
    in the total and in the declared component. -/
theorem P3_refuted_in_sample : ¬ P3 axiomBase ∧ ¬ P3 axiomBaseDeclared ∧ P3 (axiomBase.drop 1) := by
  unfold P3; decide

/-- P4: the first future step of magnitude >= 8 (if any) is negative. `future` starts at the
    last recorded value. NOTE: P4 holds vacuously if no large step ever occurs. -/
def P4 (future : List ℤ) : Prop :=
  ∀ d, (deltas future).find? (fun d => 8 ≤ d ∨ d ≤ -8) = some d → d < 0

instance (future : List ℤ) : Decidable (P4 future) := by
  unfold P4
  cases h : (deltas future).find? (fun d => 8 ≤ d ∨ d ≤ -8) with
  | none => exact isTrue (by intro d hd; cases hd)
  | some e =>
    exact if he : e < 0 then isTrue (by intro d hd; cases hd; exact he)
      else isFalse (fun H => he (H e rfl))

set_option maxRecDepth 100000 in
/-- P4 holds in-sample, is violable (a +8 step), and is vacuous on a flat future. -/
theorem P4_in_sample_violable_vacuous :
    P4 genuineSeries ∧ ¬ P4 [554, 562] ∧ P4 [554, 554, 554] ∧ ¬ P4 genuineAllRows.reverse := by
  refine ⟨?_, ?_, ?_, ?_⟩ <;> decide +kernel

/-- P2: among paired future readings (genuine, axiomBase) some step lowers the axiom base while
    genuine is unchanged. -/
def P2 : List (ℤ × ℤ) → Prop
  | a :: b :: t => (b.1 = a.1 ∧ b.2 < a.2) ∨ P2 (b :: t)
  | _ => False

/-- P2 is satisfiable and violable. Its in-sample status is NOT checked here: the headline
    counter was not re-read at each census commit. -/
theorem P2_satisfiable_and_violable :
    P2 [(554, 183), (554, 182)] ∧ ¬ P2 [(554, 182), (555, 181)] ∧ ¬ P2 [(554, 182)] := by
  simp [P2]


/-! ## SKEPTIC additions (c16_skeptic_checks.lean; copy of c16.lean lines 1-340 + the block below) -/

/-- S1. On the points that are COMMITTED (census points 13..15, headline rows 911..913 minus the
    uncommitted last census point) both observers are flat: they AGREE. -/
theorem skeptic_observers_agree_on_committed_points :
    deltas ((axiomBase.drop 13).dropLast) = [0, 0] ∧ deltas (genuineSeries.drop 326) = [0, 0] := by
  decide +kernel

/-- S2. The whole "disagreement" is ONE unit step, at the last (uncommitted, stale) census point;
    and the two windows are not even the same length (3 rows against 4 points). -/
theorem skeptic_disagreement_is_one_unit_step :
    deltas (axiomBase.drop 13) = [0, 0, -1] ∧
    (genuineSeries.drop 326).length = 3 ∧ (axiomBase.drop 13).length = 4 := by decide +kernel

/-- S3. censusPure moves on 15 of its 16 steps (one zero step, 18060 -> 18060): it is a
    code-volume counter that almost never rests, so its motion over 911..913 separates that
    window from no other. (Skeptic's first guess "never flat" was itself refuted by `decide`.) -/
theorem skeptic_censusPure_almost_never_flat :
    ((deltas censusPure).filter (· = 0)).length = 1 ∧ (deltas censusPure).length = 16 ∧
    (∀ d ∈ deltas (censusPure.drop 13), 0 < d) := by decide +kernel

set_option maxRecDepth 100000 in
/-- S4. Threshold robustness of "all large moves are losses": true for every threshold 6..131,
    false at threshold 5 (a +5 gain exists). The literal 8 is not special; 6 is the sharp one. -/
theorem skeptic_threshold_sharp :
    (∀ d ∈ deltas genuineSeries, ¬ (6 ≤ d)) ∧ (5 : ℤ) ∈ deltas genuineSeries ∧
    (deltas genuineSeries).filter (fun d => d ≤ -6) = [-15, -131, -14, -20, -8] ∧
    (deltas genuineSeries).filter (fun d => d ≤ -5) = [-15, -131, -14, -5, -20, -8] := by
  decide +kernel

set_option maxRecDepth 100000 in
/-- S5. The maximal gain (+5) is not a single-session step: it joins rows 906 and 909 (two
    session ids missing). The -15 also spans a gap (646 -> 648). -/
theorem skeptic_extremes_span_gaps :
    (deltas genuineSeries)[323]? = some 5 ∧ (deltas sessionIds)[323]? = some 3 ∧
    sessionIds[323]? = some 906 ∧
    (deltas genuineSeries)[70]? = some (-15) ∧ (deltas sessionIds)[70]? = some 2 := by
  decide +kernel

/-- S6. Repaired, name-honest form of the S3.8 statement: what the lists support. -/
theorem skeptic_repaired_two_observers :
    (∀ d ∈ deltas (genuineSeries.drop 326), d = 0) ∧
    (∃ d ∈ deltas (axiomBase.drop 13), d ≠ 0) ∧
    ((deltas (axiomBase.drop 13)).filter (· ≠ 0)).length = 1 := by decide +kernel

end SchmidhuberScope.C16
open SchmidhuberScope.C16
#print axioms skeptic_observers_agree_on_committed_points
#print axioms skeptic_disagreement_is_one_unit_step
#print axioms skeptic_censusPure_almost_never_flat
#print axioms skeptic_threshold_sharp
#print axioms skeptic_extremes_span_gaps
#print axioms skeptic_repaired_two_observers
