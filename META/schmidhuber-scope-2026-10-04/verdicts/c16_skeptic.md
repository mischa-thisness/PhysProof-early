# c16 mathematical skeptic checkpoint (2026-10-05)

No predecessor notes existed at this path (file absent at start); everything below is first-hand.

## K1 recompile
- probes/c16.lean recompiled: exit clean, 0 error lines, ~6 s. No `sorry` token, no `axiom` declaration, no `native_decide` tactic (the 5 grep hits are the words sorryAx / native_decide in comments and docstrings, lines 18-19, 103, 107, 201). All 21 `#print axioms` lines are subsets of {propext, Classical.choice, Quot.sound}.

## K2 literals vs files (independent Python read of the working tree)
- `genuineSeries`, `sessionIds`, `genuineAllRows` literals EQUAL the file (.proof-kind-history.jsonl, 333 rows, 329 integer rows). 328 steps = 308/13/7; large moves [-15,-131,-14,-20,-8]; max gain +5. Arithmetic claim CONFIRMED, not refuted.
- HEAD's committed file ends at session 912 (git show HEAD: last row 912, date 00:33:26; working tree's 912 row has date 01:39:56). The history file is NOT append-only: the 912 row was rewritten after commit. Older commits (HEAD~40/~200/~600) show the same pattern: no `genuine` value changed, but the last row's date was rewritten once each (899, 828).
- Working-tree census: 182 non-sorryAx carrier keys, 34 native; commit 93871365e: 183. Matches the last two `axiomBase` points. Earlier 15 points NOT re-derived by me.

## K3 defects found (statement vs name / informal claim)
1. `two_observers_disagree_911_913` (c16.lean:217) does not state disagreement. It is a conjunction of four `List.drop` literal equalities and `20028 - 19582 = 446`. No conjunct compares the observers. Grade: definitional (list-literal readback).
2. The "disagreement" is ONE unit step at the uncommitted, stale census point. Kernel-checked (probes/c16_skeptic_checks.lean): `deltas ((axiomBase.drop 13).dropLast) = [0,0]` and `deltas (genuineSeries.drop 326) = [0,0]` -- on committed points the two observers AGREE on flatness; `deltas (axiomBase.drop 13) = [0,0,-1]`. Windows are 3 rows vs 4 points, unaligned in Lean.
3. The 182 point is stale in the direction that matters: the census file (generated 16:44:14Z) still lists `stones_theorem_bijection_nontrivial_axiom`; the s913 commit (b17079352, 17:33Z) retires it. So the last axiomBase value is not a HEAD value.
4. Not "two observers of the same history": the headline counter classifies .sorry-db done records; the axiom base counts keys of the environment's axiom closure. `.axiom-discharge-report.json` has 0 mentions of either retired axiom (vanishes_off_spectrum, stones_..._axiom); .sorry-db mentions each once, in free-text `reason`/`diffRationale` fields (lines 35684, 42969), not as a classification input. The counter had no channel through which this retirement could move it. In the paper's S3.8 sense (two compressors, same data) this is two instruments on two different objects. The "stale counter" alternative is weakened (summary regenerated 16:44:59Z, 45 s after the census, still reads 554) but replaced by "structurally blind".
5. `censusPure` moves on 15 of 16 steps (kernel-checked; my first guess "never flat" was refuted by decide: 18060 -> 18060). A counter of declaration volume that moves almost always carries no information specific to 911..913.
6. `two_pin_sign_split` (c16.lean:226) is arithmetic on four bare numerals with no link to any list in the file. Pairs (557,657) and (554,649) do occur as (genuine, raw) in the history file (checked in Python), but the theorem does not say so. The whole sign split comes from one step (901 -> 902: genuine -8, raw -10); it is the only step in 328 where count and fraction move oppositely. Grade: definitional/thin.
7. `headline_large_moves_all_negative`: true, name matches (5 moves <= -8 plus all d <= 5 implies no gain >= 8). But:
   - threshold 8 is not special; sharp threshold is 6 (kernel-checked `skeptic_threshold_sharp`: no d >= 6, +5 attained, same five losses at -6; at 5 the claim fails).
   - "single-step": the maximal gain +5 joins rows 906 and 909 (two ids missing); the -15 joins 646 and 648 (kernel-checked `skeptic_extremes_span_gaps`).
   - seat filter: with the four Mac rows it is false in file order (prober's own theorem) AND in date order (my Python: date-sorted all rows give +8 at 904 -> 903m).
   - instrument change: the -131 step (663 -> 664, raw unchanged 812 -> 812, dated 2026-06-16) coincides with the "provenance recount 2026-06-16" named in root CLAUDE.md "Sorry Stats"; -20 and -8 coincide with raw drops of 20 and 10. These are redefinitions of the counter, not losses of proofs; cause of each step NOT verified beyond the date/raw coincidence.
8. `reward_sign_census` 308 zeros is inflated by non-measurement: 44 of 328 steps join rows with an identical `date` stamp (the summary was not regenerated), 43 of them zero. De-duplicated by stamp: 284 steps = 264 / 13 / 7. Sparsity survives (93 % vs 94 % zero) but "308" counts copies. (Python, not Lean: dates are not in the probe.)
9. Paper fidelity: `genuine` is not a code length and its deltas are not compression progress; the file's docstring calls deltas "reward = progress" (c16.lean:35) without any compressor in the file. All theorems are closed `decide` facts about literals; Lean checks nothing about the files. Self-measurement by transcription, honestly labelled in the header.

## K4 vacuity / degenerate / circularity
- No hypotheses anywhere in the headline theorems (closed terms), so no vacuity or circularity. `deltas [] = deltas [a] = []`: every universal claim holds trivially on short lists, irrelevant here (lengths are pinned by series_shape).
- P4 is vacuous on any future without a step of magnitude >= 8 (prober proved and disclosed). P1 band [5,50] already fails in-sample (1 positive in last 50; max over all windows is exactly 5): the pre-registration is a prediction the author expects to fail; `SelfRewardSparsityExperiment` is NOT in the file (the named item of the candidate title is absent; only `SelfRewardSparsityRetrodiction` exists).
- Type traps: all ℤ, no Nat subtraction; ℚ division in two_pin with nonzero denominators. None found.

## K5 repair (kernel-checked in probes/c16_skeptic_checks.lean, output .out, 0 errors, axioms subset of {propext, Quot.sound})
- `skeptic_repaired_two_observers`: (∀ d ∈ deltas (genuineSeries.drop 326), d = 0) ∧ (∃ d ∈ deltas (axiomBase.drop 13), d ≠ 0) ∧ exactly one nonzero step. This is what the lists support; the prose must say "one unit step, at an uncommitted stale census point, by an ad hoc recount of a different object".
- Rename suggestion: `two_observers_disagree_911_913` -> `headline_flat_while_adhoc_axiom_recount_drops_one`; restate large-moves at threshold 6; state two_pin against zipped (genuine, raw) lists; add stamp-deduplicated census.

## Verdict
Arithmetic: not refuted (every number re-derived). Informal claim "two observers of the same history disagree about its interestingness": REFUTED as stated -- on committed data they agree, the single differing step is stale/uncommitted, the observers read different objects, and the Lean theorem of that name asserts no disagreement.

## Not checked
- The first 15 axiomBase / censusPure points against their commits. A fresh census at HEAD. Causes of each large step beyond date/raw coincidence. Whether rows of the history file below the last one were ever rewritten outside the three sampled commits.
DONE
