# c11 probe checkpoint (dark_total_bracket / joke budget on the integer-real boundary)

File: META/schmidhuber-scope-2026-10-04/probes/c11.lean (423 lines), output c11.out. 4 compile iterations.
Final compile: exit 0, no error/warning lines, 0 `sorry` tokens, 18 `#print axioms` all = [propext, Classical.choice, Quot.sound].

1. STATEMENTS ELABORATE as sketched, no change to any sketched signature. Namespace SchmidhuberScope.C11.
   Imports: Mathlib + PhysProof.Foundations.AlgorithmicInfo.KolmogorovComplexity (UniversalInterpreter :159,
   kolmogorovComplexity :176) + PhysProof.Foundations.InformationTheory.ShannonEntropy (infoContent :152).
2. COUNTEREXAMPLE SEARCH (by hand, then confirmed by the compiled proofs):
   - n = 0: dark_total gives 0 = log 1 - 0. n = 1: log 2 - log(3/2) = log(4/3) ok.
   - darkReward_le at t = 0: log(4/3) = 0.2877 <= 1/3; t = 1: 2 log(9/8) = 0.2356 <= 1/4. No counterexample.
   - Nat subtraction in nat_code_eventually_constant: truncation is harmless only because of Antitone (as the candidate says).
   - Dropping Antitone from the count law: FALSE, kernel-checked (card_strict_descents_needs_antitone, f = 1,0,1,0,.., n = 4, by decide).
   - Integer sentence transplanted to real code lengths: FALSE, kernel-checked (real_code_not_eventually_constant).
3. PROVED (all sketched): darkReward_pos, darkReward_le, dark_total, dark_total_bracket, dark_total_unbounded,
   infoContent_laplaceCoin_false, card_strict_descents_add_le, joke_budget, nat_code_eventually_constant,
   laplace_joke_always_funny, laplace_joke_budget, real_code_progress_tendsto_zero, clipped_progress_unbounded.
4. NEW in this file (beyond the sketch), all proved:
   - joke_budget_nonvacuous_tight: closes the open verifier task. For every datum D there is a reference machine and a
     learner family meeting all three joke_budget hypotheses (m = 0, c = 0) with EXACTLY ONE strict descent, and the
     bound holds with equality (1 + 0 = 0 + 1 + 0). Caveat: the witness machines (`onlyAt`) are NOT IsUniversal;
     joke_budget does not ask for universality, so this is non-vacuity of the theorem as stated, not of a
     universal-machine reading.
   - real_code_not_eventually_constant: refutation of the real-valued analogue of nat_code_eventually_constant.
   - card_strict_descents_needs_antitone: the count law fails without monotonicity.
   - dark_total_lifetime_lt_22: sum over 3e9 steps < 22 nats (the designer's uncompiled magnitude remark is now compiled;
     uses Real.exp_one_gt_d9). Assumes one observation per step; the step-per-second reading is mine, not the paper's.
   - lapLoss_eq_infoContent: lapLoss s = infoContent (laplaceCoin s) false (in-tree tie as an equation on the def).
5. NOT DONE / caveats:
   - The dark-room model is one learner (Laplace, binary, frozen-parameter plug-in code, all-zeros stream). Nothing here
     is a statement about a general compressor; under an adaptive (prequential) code the same learner earns 0 (c12).
   - darkCode is defined by formula, tied to infoContent only per symbol (lapLoss_eq_infoContent); the statement
     "darkCode s t = sum of infoContent over a length-t history" is not stated (it is t * constant, immediate).
   - bitLen / Klen / CanSimulateBits / K_le_of_eval / K_spec are re-declared locally (scoping files cannot import each
     other); in a landing they belong to c02's layer.
   - The "dark room pays about twice what noise pays" remark was not examined and is not in the file.
   - Literature/novelty claims (Mittal and Gupta 2026 etc.): unfetched, not checked by this prober.
DONE
