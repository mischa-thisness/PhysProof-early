# Merged verification list — Schmidhuber 2009 (SICE 48(1) 21-32) scoping pass

Role: MERGER. Input: five blind designer slates (algorithmic_core, bayesian_core, compiled_paper,
physics_bridge, adversary), 50 slate candidates in total. Output: ONE verification list of 16
candidates (c01..c16), a dropped list, the claim register, module layout, permanent gaps,
validation anchors, self-measurements, title options and headline candidates.

Read-only scoping pass against HEAD fa82c1040. No tracked file edited, no build, no commit, no make
target, no emit. Everything written by this pass is under
`/home/mischa/projects/PhysProof/META/schmidhuber-scope-2026-10-04/`.

## 0. What the merger itself checked (checkpoint 1)

M1. RE-COMPILE. All 34 designer files (`probes/design_*.lean`, `probes/instrument_00_telescoping.lean`)
and the 12 earlier map-reader files that the register cites were re-run by the merger with the
prescribed `lake env lean -DmaxHeartbeats=500000 -DautoImplicit=false -DrelaxedAutoImplicit=false`.
Result: 46 of 46 exit 0, zero `error` lines, zero `sorryAx`, zero "declaration uses sorry".
Every `#print axioms` line across the outputs names only propext, Classical.choice, Quot.sound
(or a subset; two declarations depend on no axioms). Warnings are cosmetic (deprecated `push_neg`,
unused section variables, one unused simp argument, one unused variable). `sorry` occurs as a word
only inside comments (design_compiled_paper_04_register.lean lines 5, 152, 161, 167;
design_physics_bridge_07_gaplaw.lean line 198). Outputs:
`design/merger_recompile/*.out`, summaries `design/merger_recompile/SUMMARY.txt` and
`SUMMARY_map_probes.txt`. A clean exit shows the files kernel-check; it does not show that a
statement means what its docstring says.

M2. FORMULATION CONFLICT RESOLVED BY KERNEL (accounting core). algorithmic_core states the
conservation law and procrastination for an arbitrary `C : ℕ → ℕ → ℤ`; adversary states "reward is
regret" and procrastination for additive codes over `ℝ`; bayesian_core telescopes over `ℝ`.
`probes/merged_01_accounting_core.lean` (merger, exit 0, standard three axioms) states the core once
over `[AddCommGroup R] [PartialOrder R] [IsOrderedAddMonoid R]`, instantiates it at `ℤ` and `ℝ`, and
proves: `hhelp_addCode_iff` (on additive codes the algorithmic hypothesis `hhelp` IS the adversary
hypothesis `hlearn`), `lazySchedule_addCode` (the lazy schedule of an additive code is the adversary's
procrastinated learner), `totalProgress_addCode` (regret form as a corollary), and
`progress_le_of_marginalBound` (one ceiling lemma covering algorithmic `progress_le_of_rawFallback`
and adversary `total_le_of_sane`). So the general (algorithmic) theorem is the strongest formulation
and the adversary's is its additive instance. Two proof steps failed on the first run and were
repaired (a `rfl` after `split_ifs`; `add_le_add_right` has the other argument order in this Mathlib).

M3. DEFINITIONAL DUPLICATION RESOLVED BY KERNEL (S4.3 reward). bayesian_core defines
`infoGain w K x h := klDivD (bayesUpdate w K x h) w` (channel form); adversary and the shannon map
reader define `bayesSurprise d a` on a joint. `probes/merged_02_surprise_defs_agree.lean` (merger,
exit 0 first run, standard three axioms) copies both definition sets verbatim and proves
`bayesSurprise_mixJoint : bayesSurprise (mixJoint w K) x = infoGain w K x h`. One definition
suffices in a landed module; every theorem of either slate transfers.

M4. SELF-MEASUREMENT RE-DERIVED ELSEWHERE. The 329-value headline series in
design_compiled_paper_03_self_applied.lean is a transcription. An independent Python read of
`.proof-kind-history.jsonl` (333 rows; 329 with integer session ids 576..913; four Mac-seat rows
902m..905m) reproduces: 328 steps = 308 zero + 13 positive + 7 negative; steps of magnitude 8 or
more are exactly -15, -131, -14, -20, -8 (sum -188); largest gain 5; last four values 554.
NEW FINDING: on all 333 rows in file order (both seats interleaved) the census is 304 / 17 / 11 and
there are four steps of +8 and three more of -8. "No single-step gain exceeds 5" and "all large
moves are losses" are therefore true ONLY under the integer-session (Linux-seat) filter; the filter
is load-bearing and must sit in the source string of any landed Measurement.

M5. LINE DRIFT. In-tree file:line anchors quoted by the slates were re-grepped. All match except:
`spec_failure_consistent` is at VericodingTest.lean:1733 (slate said 1734);
`cmc_claims_audit` is at CommonModelCompiled.lean:310 (slate said 359) and the
`is_implies_ought_gap` pointer string is at :475 (slate said 474). `InfSequence` line not re-checked.

M6. STATUS CORRECTION (budget theorem). The algorithmic slate lists `noise_progress_bounded` in
horizon-`n` hypothesis form; the compiled statement (design_algorithmic_core_03_budget.lean:231) is
over the full `Admissible` structure. The horizon-`n` restatement is one line from
`cumulative_progress_le_compressibility_of` but is UNCOMPILED as such. Likewise
`cumulative_progress_le_compressibility` (:213) and `ncard_curiosity_rich_le`
(design_algorithmic_core_07_counting_nonvacuity.lean:654) are the superseded `Admissible` forms.

M7. ADVERSARY GAP CLOSED BY ANOTHER LENS. The adversary's permanent gap "bit-unit description-length
floor" (abstract floor `F` in `noise_bounded_under_valid_codes`) is discharged by the algorithmic
lens: `Klen := bitLen ∘ kolmogorovComplexity` with `natToBits_length`, `Klen_le_of_canSimulateBits`,
`exists_incompressible`, `ncard_compressible_le` (all compiled, probes 03/04/07). The learner-general
half of the adversary's memorizer candidate is therefore no longer hypothesis-form.

M8. MODULE-NAME COLLISION. algorithmic_core proposed `Foundations/AlgorithmicInfo/CompressionProgress.lean`;
three other lenses proposed `Foundations/InformationTheory/CompressionProgress.lean`. Resolved in the
layout (section 4): the Mathlib-only accounting core keeps the name in `InformationTheory/`; the
K-side file is `AlgorithmicInfo/CompressionBudget.lean`. None of the proposed file names exists in
the tree today (find over PhysProof/ returned nothing).

M9. REGISTER VOCABULARY. The slates used 14 verdict words. The merged register uses the
compiled_paper lens's nine (provenInHouse, correctedInHouse, definitionalReading, scopeBoundary,
citedTheorem, empiricallyAnchored, selfMeasured, permanentGap, outOfScope). The designer's audit
integers (9/2/3/5/1/4/3/1/2 over 30 rows) are superseded; see section 3.

NOT CHECKED by the merger: any literature source; any human-experiment literal; the ad hoc
axiom-base series 199..182; import-layer legality of the proposed file placements against
docs/ARCHITECTURE.md; whether the new Measurement records pass the hygiene scanners; the content of
`lit/` and `maps/` beyond what the slates quote.

## 1. Disposition of all 50 slate candidates

| lens | slate candidate | disposition |
|---|---|---|
| algorithmic_core | curiosity_budget_eq_compressibility | c02 |
| algorithmic_core | reward_add_onlineSaving_eq_hindsightGain / procrastination | c04 |
| algorithmic_core | memorizerOnePart_total / memorizerTwoPart_total | c02 (the two exploits) |
| algorithmic_core | Kc_not_computable | c01 |
| algorithmic_core | no_computable_boredom_time | c03 |
| algorithmic_core | ncard_curiosityRich_le | c02 (counting corollary) |
| algorithmic_core | any_finite_beauty_ranking_realizable | c10 |
| algorithmic_core | joke_budget | c11 |
| algorithmic_core | Kc_computable_image_le | DROPPED |
| algorithmic_core | natToBits_length (bit-unit bridge) | c02 (dependency layer) |
| bayesian_core | reward_ladder | c07 |
| bayesian_core | expected_surprisal_eq_infoGain_add_noise | c07 |
| bayesian_core | noise_boredom_is_model_relative | c09 |
| bayesian_core | stepReward_eq_kl_drop | c06 |
| bayesian_core | total_reward_eq_static_regret_iff | c06 (identity half also feeds c04) |
| bayesian_core | bayes_total_reward_ledger | c05 |
| bayesian_core | expected_klPostTo_split | c08 |
| bayesian_core | infoGain_sub_predictiveInfo | c08 |
| bayesian_core | parts_to_whole_progress_eq_mutualInfo | DROPPED from probing (register anchor kept) |
| compiled_paper | selfCodeProfits_iff | c13 |
| compiled_paper | historywiseProfit_independent_of_closure | c13 |
| compiled_paper | selfCodeProfits_marker_silent | c13 (labelled tautology of construction) |
| compiled_paper | sync_reward_* / delayed_reward_exists_unique | c12 |
| compiled_paper | printed_sign_interest_nonneg_iff | c12 |
| compiled_paper | two_observers_disagree_911_913 | c16 |
| compiled_paper | headline_large_moves_all_negative | c16 |
| compiled_paper | SelfRewardSparsityExperiment | c16 (pre-registration, uncompiled) |
| compiled_paper | progress_claims_audit | DROPPED from probing (becomes the register file) |
| compiled_paper | realistic_worlds_reward_curiosity_open | DROPPED from probing (permanent-gap decision, section 5) |
| compiled_paper | tv_lower_edge_exceeds_budget | DROPPED from probing (validation anchor, section 6) |
| physics_bridge | mercury_discovery_bits_by_resolution | c14 |
| physics_bridge | progress_is_not_consistency | c14 |
| physics_bridge | store_everything_ceiling_hierarchy | DROPPED from probing (validation anchor, section 6) |
| physics_bridge | noise_frees_no_memory | DROPPED |
| physics_bridge | interestingness_sums_to_zero_over_recurrence | DROPPED |
| physics_bridge | white_snow_reversal_and_bayesian_surprise_gaze_test | DROPPED from probing (validation anchor, literals unverified) |
| physics_bridge | s6_predictions_registered_p2_contested | DROPPED from probing (validation anchor, literals unverified) |
| physics_bridge | local_program_history_below_hensen | DROPPED |
| physics_bridge | hasGap_eq_gapFromPrefix | c15 |
| physics_bridge | it_from_bit_short | c15 |
| adversary | totalProgress_addCode (reward is regret) | c04 |
| adversary | three_conventions | c12 |
| adversary | dark_total_bracket | c11 |
| adversary | memorizer_onePart_reward / noise_bounded_under_valid_codes | c02 (independent cross-check; abstract ceiling) |
| adversary | bayes_boring_iff_mutualInfo_zero | c09 |
| adversary | strict_steps_add_le vs laplace_joke_always_funny | c11 |
| adversary | insight_reward_eq_mutualInfo | DROPPED from probing (register anchor kept) |
| adversary | interestingness_pos_iff_neg_constant | c12 |
| adversary | hasDerivAt_intCast_eq_zero | c12 |
| adversary | order_observer_free_outside_band | c10 |

Count: 38 slate candidates absorbed into 16 kept; 12 not kept. Nothing else.

M6 UPDATE (checkpoint 2). `probes/merged_03_noise_horizon_nonvacuity.lean` (= designer probe 07
verbatim + a merger section M; exit 0 first run; standard three axioms) now compiles
`noise_progress_bounded_of` (horizon-`n` hypotheses) and `noise_bound_nonvacuous`: for EVERY
universal `U` and every `n ≥ 1` there is a history and a learner meeting all hypotheses with
`c = d = 0`, total `≤ 0`. The horizon form is therefore compiled and non-vacuous at universal `U`.

## 2. The verification list (16 candidates, ranked)

Rank key: (mathematical content) x (fidelity to a sentence of the paper or to a fault in it) x
(likelihood true and provable in-tree). "Compiled" = kernel-checked by the designer AND re-run
exit 0 by the merger (M1) unless marked otherwise. Probe paths are relative to
`META/schmidhuber-scope-2026-10-04/probes/`.

### c01 Kc_not_computable — algorithmic core — S1
Sources: algorithmic_core (sole). Kind: genuine-theorem. Probe: design_algorithmic_core_01_K_uncomputable.lean (198 lines).
Sentence: "Unfortunately there is no general way of finding the shortest program computing any given data".
Statement: for Mathlib's `Nat.Partrec.Code` machine on input 0, neither the least program index of a
datum nor its bit length is computable; the in-tree `kolmogorovComplexity` at that machine
(`codeInterp`, unary data coding `dataOf`) is not computable.
```lean
noncomputable def Kc (x : ℕ) : ℕ := Nat.find (exists_program x)
theorem Kc_injective : Function.Injective Kc
theorem Kc_not_computable : ¬ Computable Kc
theorem bitLen_Kc_not_computable : ¬ Computable (fun x => bitLen (Kc x))
theorem kolmogorovComplexity_codeInterp (x : ℕ) : kolmogorovComplexity codeInterp (dataOf x) = Kc x
theorem kolmogorovComplexity_codeInterp_not_computable :
    ¬ Computable (fun x : ℕ => kolmogorovComplexity codeInterp (dataOf x))
```
Route: Kleene recursion theorem `Nat.Partrec.Code.fixed_point₂` + injectivity of the least index +
pigeonhole; no bound on numeral sizes needed. Designer control: weakening the pigeonhole range breaks the file.
Checks: no hypotheses; `Computable` genuinely in the type (unlike in-tree `K_not_computable`,
KolmogorovComplexity.lean:320). Risk: editorial (makes the published sort `optimalCompressorIsIdeal`
revisable; owner's decision); one concrete machine, not an abstract universal one. The Coq prior-art
citation (Forster, Kunze, Lauermann, ITP 2022) is from the designer's memory, UNFETCHED.

### c02 curiosity_budget_eq_compressibility (budget family) — algorithmic core — S2 principle 3, S3.5
Sources: algorithmic_core (curiosity_budget_eq_compressibility; memorizer pair; ncard_curiosityRich_le;
natToBits_length bridge), adversary (memorizer_onePart/twoPart_reward with a self-contained codec;
noise_bounded_under_valid_codes). Kind: genuine-theorem with two proved-false mutants.
Probes: design_algorithmic_core_03/04/07 (07 contains 04 contains 03); design_adversary_02, _03;
merged_03_noise_horizon_nonvacuity (merger).
Statement: for a two-part learner (model bits + data bits, honest relative to a reference machine U)
that never codes the next bit worse than raw storage, cumulative compression-progress reward over n
steps is at most n - K_U(history) + initial code length + c, and the learner that stores raw until
step n and then switches to U's shortest program collects EXACTLY n - K_U(history). On a history
incompressible up to d bits the total is at most d + c; at most 2^(n-d) of the 2^n histories admit
any such learner earning more than d + c. Both hypotheses are load-bearing: without model charge the
memorizer earns 1 bit per step on every sequence; without raw fallback a brittle learner earns n*j.
```lean
def bitLen (p : ℕ) : ℕ := Nat.log 2 (p + 1)
theorem natToBits_length (p : ℕ) : (natToBits p).length = bitLen p
noncomputable def Klen (U : UniversalInterpreter) (x : List UInt8) : ℕ := bitLen (kolmogorovComplexity U x)
def CanSimulateBits (U V : UniversalInterpreter) (k : ℕ) : Prop :=
  ∀ p x, V.eval p = some x → ∃ q, U.eval q = some x ∧ bitLen q ≤ bitLen p + k
theorem CanSimulate.toBits {U V} {k : ℕ} (h : CanSimulate U V k) : CanSimulateBits U V k
theorem Klen_le_of_canSimulateBits {U V} {k : ℕ} (hsim : CanSimulateBits U V k) (x : List UInt8)
    (hV : ∃ p, V.eval p = some x) : Klen U x ≤ Klen V x + k
def hist (x : InfSequence) (t : ℕ) : List UInt8 := encodeBoolListAsBytes (seqPrefix x t)
structure TwoPartLearner where V : ℕ → UniversalInterpreter; m : ℕ → ℕ
-- L.codeLen x s t : ℤ := m s + Klen (V s) (hist x t);  L.reward x t := L.codeLen x t (t+1) - L.codeLen x (t+1) (t+1)
theorem cumulative_progress_le_compressibility_of (L : TwoPartLearner) (U : UniversalInterpreter) (c : ℕ)
    (x : InfSequence) (n : ℕ)
    (hraw : ∀ t, t < n → Klen (L.V t) (hist x (t + 1)) ≤ Klen (L.V t) (hist x t) + 1)
    (hlossless : ∃ p, (L.V n).eval p = some (hist x n))
    (hcharged : CanSimulateBits U (L.V n) (L.m n + c)) :
    ∑ t ∈ range n, L.reward x t ≤ (n : ℤ) - (Klen U (hist x n) : ℤ) + L.codeLen x 0 0 + c
theorem procrastinator_total (U) (x) (n : ℕ) (hn : 0 < n) :
    ∑ t ∈ range n, (procrastinator U n).reward x t = (n : ℤ) - (Klen U (hist x n) : ℤ)
theorem curiosity_budget_eq_compressibility (U) (x) (n) (hn : 0 < n) (hU : ∃ p, U.eval p = some (hist x n)) :
    (∀ L, hraw → hlossless → CanSimulateBits U (L.V n) (L.m n + 0) → L.codeLen x 0 0 = 0 →
        ∑ t ∈ range n, L.reward x t ≤ (n : ℤ) - Klen U (hist x n)) ∧
    (∃ L, hraw ∧ hlossless ∧ charged ∧ L.codeLen x 0 0 = 0 ∧
        ∑ t ∈ range n, L.reward x t = (n : ℤ) - Klen U (hist x n))
theorem noise_progress_bounded_of ... (hinc : n ≤ Klen U (hist x n) + d) :      -- merger, merged_03
    ∑ t ∈ range n, L.reward x t ≤ L.codeLen x 0 0 + c + d
theorem noise_bound_nonvacuous (U) (hU : U.IsUniversal) (n) (hn : 0 < n) : ∃ x L, (all hyps, c = d = 0) ∧ total ≤ 0   -- merger
theorem budget_fails_without_model_charge (x : InfSequence) (c : ℕ) : ∃ L n, hraw ∧ hlossless ∧ ¬ (bound at rawInterp)
theorem budget_fails_without_rawFallback (x : InfSequence) (j n : ℕ) : ...
theorem memorizerOnePart_total (x) (n) : ∑ t ∈ range n, (memorizerOnePart x).reward x t = n
theorem memorizerTwoPart_total (x) (n) : ∑ t ∈ range n, (memorizerTwoPart x).reward x t = 0
theorem exists_universal : ∃ U : UniversalInterpreter, U.IsUniversal
theorem exists_incompressible (U) (hU : U.IsUniversal) (n : ℕ) : ∃ w : List Bool, w.length = n ∧ n ≤ Klen U (encodeBoolListAsBytes w)
theorem ncard_curiosityRich_le (U) (hU : U.IsUniversal) (c n d : ℕ) : (curiosityRich U c n d).ncard ≤ 2 ^ (n - d)
theorem curiosityRich_nonempty (n d : ℕ) (hd : d < n) (w₀ : List Bool) (hw : w₀.length = n) :
    ∃ U, U.IsUniversal ∧ w₀ ∈ curiosityRich U 0 n d
```
Route: telescoping (instrument_00 over ℤ) → raw-fallback ceiling → K floor via
`Klen_le_of_canSimulateBits`; tightness by an explicit ℕ ≃ binary-string bijection and `rawInterp`;
counting through in-tree `compressible_at_length_bounded` (MartinLofRandomness.lean:400).
Checks: non-vacuity compiled three ways (memorizerTwoPart_admissible at rawInterp; curiosityRich_nonempty;
merger's noise_bound_nonvacuous at every universal U). DO NOT LAND the superseded `Admissible`-structure
forms (`cumulative_progress_le_compressibility`, the designer's `noise_progress_bounded`,
`ncard_curiosity_rich_le`). Units: bits = length in a length-lexicographic numbering of plain programs,
not prefix complexity; `Klen` of an unproducible string is 0, so every use carries a producibility
hypothesis; in-tree `K_bits` (MartinLofRandomness.lean:332) is INDEX-valued and is a different thing.
Depth: a short consequence of telescoping plus two structural hypotheses plus one K lemma; the value
is the statement, the zero-slack tightness and the refuted mutants. Risk: "relabelled telescoping";
tightness shown only for raw-fallback slack exactly 1; "ideal learner V_t = U" not covered.
Cross-check: the adversary's independent codec (flag-bit `memEncode`) reaches the same 1-per-step and
0-per-step values.

### c03 no_computable_boredom_time — algorithmic core — S3.4, S3.6, S6
Sources: algorithmic_core (sole). Kind: genuine-theorem. Probe: design_algorithmic_core_02_boredom_time.lean (256 lines). Depends on c01.
Sentences: "As long as this process is not over the data remains interesting and rewarding";
"currently incompressible but will apparently remain so"; "Does the intrinsic reward indeed vanish ...?"
Statement: for the canonical time-bounded observer (least index printing x within t steps) the code
length is uniformly computable, antitone in t and reaches K after finitely many steps; total
interestingness is exactly the initial excess over K; yet no computable function bounds the time of
the last improvement and "already bored for good" is undecidable.
```lean
def Kt (t x : ℕ) : ℕ := Nat.find (exists_printsWithin t x)
theorem Kt_computable : Computable₂ Kt
theorem Kt_antitone (x : ℕ) : Antitone (fun t => Kt t x)
theorem Kt_eventually_eq (x : ℕ) : ∃ T, ∀ t, T ≤ t → Kt t x = Kc x
def interest (t x : ℕ) : ℕ := Kt t x - Kt (t + 1) x
theorem eventually_boring (x : ℕ) : ∃ T, ∀ t, T ≤ t → interest t x = 0
theorem total_interest (x n : ℕ) : ∑ t ∈ Finset.range n, interest t x = Kt 0 x - Kt n x
theorem no_computable_boredom_time : ¬ ∃ B : ℕ → ℕ, Computable B ∧ ∀ x t, B x ≤ t → Kt t x = Kt (B x) x
theorem permanent_boredom_undecidable : ¬ ComputablePred (fun p : ℕ × ℕ => ∀ t, p.1 ≤ t → Kt t p.2 = Kt p.1 p.2)
theorem interest_nontrivial : ∃ n, 0 < ∑ t ∈ Finset.range n, interest t 1
```
Checks: no hypotheses; ℕ subtraction in `interest` is exact because Kt is antitone; non-degeneracy
compiled. Risk: the observer is exhaustive search, not Schmidhuber's adaptive compressor; honest
title "the ideal time-bounded observer is eventually bored by everything, and no algorithm can say when".
Supersedes the computability map's toy `descentLen` reduction.

### c04 reward_add_onlineSaving_eq_hindsightGain / reward is regret / procrastination — corrections — S2 principles 3-4, S2.1
Sources: algorithmic_core (general C over ℤ), adversary (additive codes over ℝ, five corollaries, one
kernel-refuted mutant), bayesian_core (total_reward_eq on FinDist). Kind: genuine-theorem + counter-models.
Probes: design_algorithmic_core_03 part B; design_adversary_03, _07, _09; design_bayesian_core_03;
merged_01_accounting_core (merger: one statement over an ordered additive commutative group).
Statement: hindsight gain of the final compressor over the initial one = curiosity reward paid +
online coding cost already saved. Hence, if learning never hurts online prediction, deferring ALL
learning to the last step collects at least as much undiscounted reward (strictly more if learning
ever helped), with exact gap = the online saving forgone; on additive codes the total is the
learner's regret against its own final compressor minus model growth; a learner right from the start
earns 0; a learner that predicts badly on purpose earns unboundedly much; a forget-relearn cycle
nets (a-b) per symbol arriving while forgotten; with discount γ one-step deferral pays iff k < γ(k+1).
```lean
-- over {R} [AddCommGroup R] [PartialOrder R] [IsOrderedAddMonoid R]  (merger; ℤ and ℝ are instances)
theorem reward_add_onlineSaving_eq_hindsightGain (C : ℕ → ℕ → R) (n : ℕ) :
    ∑ t ∈ range n, (C t (t + 1) - C (t + 1) (t + 1))
      + ∑ t ∈ range n, ((C 0 (t + 1) - C 0 t) - (C t (t + 1) - C t t)) = C 0 n - C n n
def lazySchedule (C : ℕ → ℕ → R) (n : ℕ) : ℕ → ℕ → R := fun s t => if s < n then C 0 t else C n t
theorem procrastination (C) (n) (hhelp : ∀ t, t < n → C t (t + 1) - C t t ≤ C 0 (t + 1) - C 0 t) :
    ∑ t ∈ range n, (C t (t + 1) - C (t + 1) (t + 1))
      ≤ ∑ t ∈ range n, (lazySchedule C n t (t + 1) - lazySchedule C n (t + 1) (t + 1))
theorem procrastination_strict ... (t₀) (ht₀ : t₀ < n) (hstrict : ... < ...) : ... < ...
def addCode (M : ℕ → R) (ℓ : ℕ → ℕ → R) (s t : ℕ) : R := M s + ∑ i ∈ range t, ℓ s i
theorem totalProgress_addCode (M ℓ n) : ∑ t ∈ range n, (addCode M ℓ t (t+1) - addCode M ℓ (t+1) (t+1))
      = ∑ t ∈ range n, (ℓ t t - ℓ n t) + (M 0 - M n)
theorem hhelp_addCode_iff (M ℓ n) : (hhelp for addCode M ℓ) ↔ ∀ t, t < n → ℓ t t ≤ ℓ 0 t
-- adversary corollaries (ℝ), all compiled:
theorem procrastination_gap (M ℓ n) : lazy total - eager total = ∑ t ∈ range n, (ℓ 0 t - ℓ t t)
theorem oracle_earns_zero (M ℓ n) (hright : ∀ t < n, ℓ t t = ℓ n t) (hM : M 0 = M n) : totalProgress (addCode M ℓ) n = 0
theorem sandbagging_unbounded (ℓfinal : ℕ → ℝ) (n) (hn : 0 < n) (B : ℝ) :
    ∃ ℓ, (∀ i, ℓ n i = ℓfinal i) ∧ B < totalProgress (addCode (fun _ => 0) ℓ) n
theorem discounted_deferral_pays_iff (γ g : ℝ) (k : ℕ) (hγ : 0 < γ) (hg : 0 < g) :
    γ^k * (k*g) < γ^(k+1) * (((k:ℝ)+1)*g) ↔ (k:ℝ) < γ*(k+1)
theorem forget_relearn_net (a b : ℝ) (F : ℕ → Prop) [DecidablePred F] (n) (hn : ¬ F n) :
    totalProgress (addCode (fun _ => 0) (fun s _ => if F s then a else b)) n = (a - b) * ((range n).filter F).card
theorem procrastination_dominance_needs_hlearn : (hypothesis-free dominance is FALSE; witness ℓ s _ = if s = 1 then 5 else 0, n = 2)
theorem discount_reverses_procrastination : ∃ (C : ℕ → ℕ → ℤ) (γ : ℚ), 0 < γ ∧ γ < 1 ∧ hhelp ∧ lazy discounted < eager discounted   -- γ = 1/4
theorem lifetime_reward_eq_regret (q : ℕ → FinDist α) (x : ℕ → α) (n) : ... = ∑ t ∈ range n, (infoContent (q t) (x t) - infoContent (q n) (x t))
theorem expected_lifetime_reward_eq_cumulative_redundancy (p) (q : ℕ → FinDist α) (hq : ∀ s i, 0 < (q s).prob i) (n) :
    ... = ∑ t ∈ range n, klDivD p (q t) - (n:ℝ) * klDivD p (q n)
```
Resolution of the sketch conflict: the algorithmic general-C theorem is the strongest; the adversary's
additive form is its instance (merged_01: `hhelp_addCode_iff`, `lazySchedule_addCode`). Checks: `hhelp`
is load-bearing (kernel-refuted without it); the theorem is about the UNDISCOUNTED total (discount
counter-model compiled). Disguise test: this IS instrument_00 rearranged; say so. Prior art: Mittal and
Gupta 2026 (arXiv:2606.11417, per the lit digest; unfetched by the merger) mechanise the FIXED-data
telescoping in Lean 4, so no "first formalisation" claim; growing-history identity and slow-learner
corollary "not found in print" by a limited search. Risk: over-reading as an exploit — the controller
does not choose the compressor's learning rate; honest framing: principle 4 is well-posed only with
discounting or a fixed learning rule, and S2.1's assumption is exactly `hhelp`.

### c05 bayes_total_reward_ledger — Bayesian core — S3.5, S3.13, S4.3, S6 question 2
Sources: bayesian_core (sole). Kind: genuine-theorem. Probe: design_bayesian_core_03_prequential.lean (605 lines; shared with c06).
Statement: for the Bayes plug-in learner over a finite class of i.i.d. models, on EVERY data string
and every full-support hypothesis θ with prior weight: cumulative eq.-(5) reward = log(posterior
weight / prior weight of θ) + (log-loss of θ - log-loss of the final predictive); hence
KL(posterior_n ‖ prior) ≤ total ≤ log(1/w θ) + n·KL(p̂_n ‖ k_θ).
```lean
theorem bayes_total_reward_ledger (w : FinDist Θ) (k : Θ → FinDist α) (x : ℕ → α) (θ : Θ)
    (hw : 0 < w.prob θ) (hk : ∀ a, 0 < (k θ).prob a) (n : ℕ) :
    ∑ t ∈ range n, stepReward (bayesLearner w k x θ hw hk) x t
      = (Real.log (postWeight w k x θ n) - Real.log (w.prob θ))
        + (∑ i ∈ range n, infoContent (k θ) (x i) - codeLen (bayesLearner w k x θ hw hk) x n n)
theorem netInfoGain_le_total_reward ... (hall : ∀ θ' a, 0 < (k θ').prob a) :
    klDivD (seqPosterior w k x n _) w ≤ ∑ t ∈ range n, stepReward (bayesLearner w k x θ hw hk) x t
theorem bayes_lifetime_curiosity_le ... (hn : 0 < n) :
    ∑ t ∈ range n, stepReward (bayesLearner w k x θ hw hk) x t ≤ - Real.log (w.prob θ) + n * klDivD (empirical x n hn) (k θ)
theorem klDivD_mixture_le (w : FinDist Θ) (K : Θ → FinDist X) (θ : Θ) (hw : 0 < w.prob θ) :
    klDivD (K θ) (mixture w K) ≤ - Real.log (w.prob θ)
```
Route: c06's identity; telescoping of log-evidence; `Finset.single_le_sum` dominance; Jensen via
`strictConcaveOn_log_Ioi` (needs `import Mathlib.Analysis.Convex.SpecificFunctions.Basic`, not in
JointDistribution's closure); `gibbs_inequality` (CrossEntropyKL.lean:204).
Checks: PLUG-IN reading (state s = posterior-predictive next-symbol law used as a static code for the
whole history); `bayesLearner` takes θ only for totality. `klDivD_mixture_le` would be the first
non-repackaged dominance statement in the tree (in-tree `solomonoff_dominance`,
AlgorithmicProbability.lean:522, is repackaging by its own docstring). Risk: the misfit term is linear
in n when no hypothesis matches the data's type; NOT proved: convergence, expectation over data, any
continuous parameter (c11's Laplace learner grows like log n, which is the continuous-class contrast).

### c06 stepReward_eq_kl_drop / total_reward_eq_static_regret_iff — Bayesian core — S2 principle 3, S5, S6 question 1
Sources: bayesian_core (two slate candidates). Kind: genuine-theorem + counter-model. Probe: design_bayesian_core_03_prequential.lean.
Sentence (S5): "interestingness is a measure of learning progress, for example, based on the relative
entropy between prior and posterior (Section 4.3), or the saved number of bits needed to encode the
data (Section 1), or something similar".
Statement: for per-symbol models q_t the eq.-(5) reward at step t+1 is exactly
(t+1)·[KL(p̂‖q_t) - KL(p̂‖q_{t+1})]; for the maximum-likelihood learner it is (t+1)·KL(p̂_{t+1}‖q_t) ≥ 0.
The paper's two "interchangeable" measures differ by the LENGTH OF THE STORED HISTORY, and a smaller
improvement late out-earns a larger one early (log 4 at step 1 versus 10·log(3/2) at step 10).
Cumulative reward = online log-loss - final-model log-loss ≤ static regret, equality iff the final
model is the empirical law; a learner that never changes earns 0 whatever its error.
```lean
-- codeLen q x s t := ∑ i ∈ range t, infoContent (q s) (x i);  stepReward q x t := codeLen q x t (t+1) - codeLen q x (t+1) (t+1)
theorem stepReward_eq_kl_drop (q : ℕ → FinDist α) (x : ℕ → α) (t : ℕ)
    (h0 : ∀ i, 0 < (q t).prob i) (h1 : ∀ i, 0 < (q (t + 1)).prob i) :
    stepReward q x t = (t + 1 : ℝ) * (klDivD (empirical x (t + 1) t.succ_pos) (q t)
                                       - klDivD (empirical x (t + 1) t.succ_pos) (q (t + 1)))
theorem stepReward_ml (q) (x) (t) (hml : q (t + 1) = empirical x (t + 1) t.succ_pos)
    (hac : ∀ i, (q t).prob i = 0 → (empirical x (t + 1) t.succ_pos).prob i = 0) :
    stepReward q x t = (t + 1 : ℝ) * klDivD (empirical x (t + 1) t.succ_pos) (q t) ∧ 0 ≤ stepReward q x t
theorem reward_not_monotone_in_improvement : (smaller per-symbol improvement at step 10 than at step 1) ∧
    stepReward lateLearner (fun _ => (0 : Fin 2)) 0 < stepReward lateLearner (fun _ => (0 : Fin 2)) 9
theorem total_reward_eq (q) (x) (n) : ∑ t ∈ range n, stepReward q x t = ∑ t ∈ range n, infoContent (q t) (x t) - codeLen q x n n
theorem total_reward_eq_static_regret_iff (q) (x) (n) (hn : 0 < n) (hfull : ∀ i, 0 < (q n).prob i) :
    ∑ t ∈ range n, stepReward q x t = ∑ t ∈ range n, infoContent (q t) (x t) - n * H (empirical x n hn) ↔ empirical x n hn = q n
theorem total_reward_sub_of_same_final (q q') (x) (n) (hfinal : q n = q' n) : difference of totals = difference of online losses
theorem stepReward_of_no_update (q) (x) (t) (h : q (t + 1) = q t) : stepReward q x t = 0
```
Checks: `hac` is load-bearing (false at a first-seen symbol in the tree's junk arithmetic, where
`infoContent q a = -log 0 = 0`); a planted mutant (factor t+2) fails to compile (liveness only).
Risk: per-symbol (i.i.d.) codes only; the long version's C_l = l(p) is a different code length; the
counter-model is about the accounting of eq. (5), not about human reward.

### c07 reward_ladder / expected_surprisal_eq_infoGain_add_noise — Bayesian core — S4.1, S4.2, S4.3, S3.5
Sources: bayesian_core (two slate candidates). Kind: genuine-theorem + witness. Probes: design_bayesian_core_01_mixture, _02_witnesses.
Statement: on one finite Bayes mixture and one observation with positive evidence,
0 ≤ KL(posterior‖prior) ≤ log ξ'(x) - log ξ(x) ≤ -log ξ(x), with the middle gap exactly
KL(posterior ‖ twice-updated posterior). In expectation H(X) = I(X;Θ) + Σ w(θ) H(K θ): surprisal
exceeds information gain by exactly the noise term, with equality iff every weighted hypothesis is
deterministic. Witness: with the same skew prior, a fair coin independent of the hypothesis beats
"read the hypothesis" on expected surprisal and loses on expected information gain.
```lean
theorem predictionGain_eq_infoGain_add_kl (w : FinDist Θ) (K : Θ → FinDist X) (x : X) (h : 0 < evidence w K x) :
    predictionGain w K x h = infoGain w K x h
      + klDivD (bayesUpdate w K x h) (bayesUpdate (bayesUpdate w K x h) K x (evidence_bayesUpdate_pos w K x h))
theorem reward_ladder (w) (K) (x) (h : 0 < evidence w K x) :
    0 ≤ infoGain w K x h ∧ infoGain w K x h ≤ predictionGain w K x h ∧ predictionGain w K x h ≤ surprisal w K x
theorem noise_separation (w : FinDist Θ) (k : FinDist X) (x : X) (h : 0 < evidence w (fun _ => k) x) :
    infoGain w (fun _ => k) x h = 0 ∧ predictionGain w (fun _ => k) x h = 0 ∧ surprisal w (fun _ => k) x = - Real.log (k.prob x)
theorem H_mixJoint (w) (K) : H (FinDist.mixJoint w K) = H w + ∑ θ, w.prob θ * H (K θ)
theorem expected_surprisal_eq_infoGain_add_noise (w) (K) :
    H (FinDist.mixJoint w K).fst = mutualInfo (FinDist.mixJoint w K) + ∑ θ, w.prob θ * H (K θ)
theorem infoGain_eq_surprisal_iff (w) (K) :
    mutualInfo (FinDist.mixJoint w K) = H (FinDist.mixJoint w K).fst ↔ ∀ θ, 0 < w.prob θ → H (K θ) = 0
theorem surprisal_and_infoGain_rank_oppositely :
    ∃ dA dB : FinDist (Fin 2 × Fin 2), dA.snd = skewCoin ∧ dB.snd = skewCoin ∧ H dB.fst < H dA.fst ∧ mutualInfo dA < mutualInfo dB
```
Route: `klDivD_nonneg_of_absolutelyContinuous` (JointDistribution.lean:224) twice; chain rule by
`Real.negMulLog_mul`; witness via `gibbs_strict` (CrossEntropyKL.lean:319), `mutualInfo_prod` (:360),
`H_dirac` (ShannonEntropy.lean:244). No full-support hypothesis.
Checks: `infoGain` here and the adversary's `bayesSurprise` are the same number (merger, merged_02).
Prior art (lit digest, unfetched by merger): IG ≤ PG and the gap identity are Bellemare et al. 2016;
the chain rule is textbook; the opposite-ranking witness is a finite instance of Orseau, Lattimore,
Hutter 2013. Risk: `predictionGain` is the single-datum, one-part variant of eq. (5); statements are
under the agent's own joint. All three ladder inequalities strict at once is hand arithmetic only.

### c08 infoGain_sub_predictiveInfo / expected_klPostTo_split — Bayesian core — S2.1, S4.3
Sources: bayesian_core (two slate candidates). Kind: genuine-theorem + pointwise counter-model. Probes: design_bayesian_core_05_predictive, _04_additivity; shannon_01_bayes_surprise (map reader).
Sentence (S2.1): "in realistic worlds a better explanation of the past can only help to better predict the future".
Statement: for a coherent Bayesian (past and future conditionally independent given θ) the expected
out-of-sample saving from updating on the past is I(X;X') ≥ 0 and I(X;Θ) - I(X;X') is an expected
conditional information gain ≥ 0: 0 ≤ I(X;X') ≤ I(X;Θ) ≤ H(X). Step-wise Bayesian surprise is
additive in expectation against any reference belief; pointwise it is not (beliefs can swing away and back).
```lean
theorem infoGain_sub_predictiveInfo (w : FinDist Θ) (K₁ : Θ → FinDist X) (K₂ : Θ → FinDist X') :
    mutualInfo (FinDist.mixJoint w K₁) - mutualInfo (predJoint w K₁ K₂) = ∑ x', evidence w K₂ x' * condInfoGain w K₁ K₂ x'
theorem expected_reward_chain (w) (K₁) (K₂) :
    0 ≤ mutualInfo (predJoint w K₁ K₂) ∧ mutualInfo (predJoint w K₁ K₂) ≤ mutualInfo (FinDist.mixJoint w K₁) ∧
    mutualInfo (FinDist.mixJoint w K₁) ≤ H (FinDist.mixJoint w K₁).fst
theorem expected_klPostTo_split (w v : FinDist Θ) (K : Θ → FinDist X) (hac : ∀ θ, v.prob θ = 0 → w.prob θ = 0) :
    ∑ x, evidence w K x * klPostTo w v K x = ∑ x, evidence w K x * klPostTo w w K x + klDivD w v
theorem infoGain_not_additive_pointwise : (net gain 0) ∧ (two strictly positive step gains)   -- (1/2,1/2) → (3/4,1/4) → (1/2,1/2)
```
Checks: "expected out-of-sample saving = I(X;X')" is by instantiating the map reader's
`expected_bayesSurprise_eq_mutualInfo` at β := X'; it is NOT a separately compiled lemma against
`predJoint` (a verifier task). The n-step lifetime budget (sum of expected step gains = I(history;Θ) ≤ H(w))
is UNCOMPILED. Known mathematics (Lindley 1956; data processing); value is the compiled reading of the
quoted sentence. Risk: "coherent Bayesian" is the whole content; the paper's own caveat concerns
external tasks and misspecified worlds, which this does not touch.

### c09 noise_boredom_is_model_relative / bayes_boring_iff_mutualInfo_zero — Bayesian core, counter-model — S3.5 against S3.8, S4.3
Sources: bayesian_core (noise_boredom_is_model_relative), adversary (bayes_boring_iff_mutualInfo_zero,
noise_bayesSurprise_pos, kl_direction_trap). Kind: counter-model + iff. Probes: design_bayesian_core_02_witnesses;
design_adversary_05_shannon; merged_02 (definitions agree).
Statement: every observation has zero Bayesian surprise exactly when the learner's own joint over
(observation, hypothesis) has zero mutual information. Two observers whose observation law is the same
uniform noise have expected surprise 0 and log |X| (one point-mass hypothesis per outcome). A learner
that has not ruled out a biased coin is strictly surprised by either outcome of a fair flip. "White
noise is boring" is a property of (data, model class), not of the data law. And "between its prior and
posterior" fixes no direction: one direction gives log 2, the other is negative junk in the in-tree `klDivD`.
```lean
theorem mutualInfo_reveal [DecidableEq X] (p : FinDist X) : mutualInfo p.reveal = H p
theorem noise_boredom_is_model_relative (X : Type) [Fintype X] [Nonempty X] [DecidableEq X] :
    ∃ d₁ d₂ : FinDist (X × X), d₁.fst = uniformDist X ∧ d₂.fst = uniformDist X ∧
      mutualInfo d₁ = 0 ∧ mutualInfo d₂ = Real.log (Fintype.card X)
theorem bayesSurprise_prod (p : FinDist α) (q : FinDist β) (a : α) : bayesSurprise (p.prod q) a = 0
theorem bayes_boring_iff_mutualInfo_zero (d : FinDist (α × β)) : (∀ a, bayesSurprise d a = 0) ↔ mutualInfo d = 0
theorem noiseOrBias_mutualInfo_pos : 0 < mutualInfo noiseOrBias
theorem noise_bayesSurprise_pos (o : Bool) : 0 < bayesSurprise noiseOrBias o
theorem noise_expected_surprise_pos_under_truth : 0 < ∑ o : Bool, (uniformDist Bool).prob o * bayesSurprise noiseOrBias o
theorem kl_direction_trap : klDivD (dirac false) (uniformDist Bool) = Real.log 2 ∧ klDivD (uniformDist Bool) (dirac false) < 0
```
Checks: at card X = 1 both values are 0, so a strict corollary needs 2 ≤ card X (one line, UNCOMPILED).
Supplies the strictly positive mutualInfo witness the tree lacked. Must be shown together with c05
(which charges the memorising class log(1/w) = log n), otherwise it reads as a refutation instead of a
scope condition. Textbook (Lindley 1956 per the lit digest, unfetched); the iff is three in-tree lemmas away.

### c10 any_finite_beauty_ranking_realizable / beauty_order_stable_beyond_sim_const — algorithmic core, counter-model — S3.3, S3.8
Sources: algorithmic_core (ranking, trajectory, bit-level stability), adversary (index-level band,
reversal witness). Kind: counter-model + genuine-theorem. Probes: design_algorithmic_core_05_observer_joke_self parts H, H';
design_adversary_06_observer_band.
Sentence: "any objective theory of what is good art must take the subjective observer as a parameter".
Statement: for every duplicate-free finite list of data there is a universal observer, running every
program of the reference machine at index overhead = list length, whose shortest-program index of the
i-th datum is exactly i; for every datum and every sequence ℓ there is a time-indexed family of
universal observers whose code length of that datum follows ℓ. Conversely, when two observers run each
other's programs at a and b extra bits, a gap above a + b for one is a strict gap for the other; inside
the band a concrete mutually simulating pair ranks two strings in opposite order.
```lean
theorem any_finite_beauty_ranking_realizable (U : UniversalInterpreter) (hU : U.IsUniversal)
    (xs : List (List UInt8)) (hnd : xs.Nodup) :
    ∃ V : UniversalInterpreter, V.IsUniversal ∧ CanSimulate V U xs.length ∧
      ∀ (i : ℕ) (hi : i < xs.length), kolmogorovComplexity V xs[i] = i
theorem any_codeLength_trajectory_realizable (U) (hU : U.IsUniversal) (D : List UInt8) (ℓ : ℕ → ℕ) :
    ∃ V : ℕ → UniversalInterpreter, (∀ t, (V t).IsUniversal) ∧ ∀ t, kolmogorovComplexity (V t) D = ℓ t
theorem beauty_order_stable_beyond_sim_const (U V : UniversalInterpreter) (a b : ℕ)
    (hUV : CanSimulateBits U V a) (hVU : CanSimulateBits V U b) (x y : List UInt8)
    (hx : ∃ p, U.eval p = some x) (hy : ∃ p, V.eval p = some y)
    (hgap : Klen U x + a + b < Klen U y) : Klen V x < Klen V y
theorem order_observer_free_outside_band (U₁ U₂) (c₁₂ c₂₁ : ℕ) (h₁₂ : CanSimulate U₁ U₂ c₁₂) (h₂₁ : CanSimulate U₂ U₁ c₂₁)
    (x y) (hx : ∃ p, U₁.eval p = some x) (hy : ∃ p, U₂.eval p = some y)
    (hgap : kolmogorovComplexity U₁ x + c₁₂ + c₂₁ < kolmogorovComplexity U₁ y) : kolmogorovComplexity U₂ x < kolmogorovComplexity U₂ y
theorem order_reverses_inside_band : CanSimulate obsA obsB 1 ∧ CanSimulate obsB obsA 1 ∧
    kolmogorovComplexity obsA [0] < kolmogorovComplexity obsA [1] ∧ kolmogorovComplexity obsB [1] < kolmogorovComplexity obsB [0]
```
Resolution of the sketch conflict: the two stability lemmas are different theorems, not duplicates.
The BIT-level one is the one to headline (its hypothesis `CanSimulateBits` is the weaker, realistic one:
`CanSimulate.toBits` shows index-additive `CanSimulate` implies it with the same constant); the
index-level one is kept as the statement that sits directly on in-tree `kolmogorov_simulate_le`
(KolmogorovComplexity.lean:356) and carries the first non-trivial `CanSimulate` pair (obsA/obsB).
Checks: ranking and trajectory are in INDEX units; `Nodup` is necessary; producibility hypotheses guard
K's else-branch. Folklore (invariance constant made explicit). Risk: "pet machine" objection; constructs
observers, says nothing about human ones; its role is to show eq. (1) has no content until the observer
at t+1 is constrained by the observer at t (which c02, c04, c11 then supply).

### c11 dark_total_bracket / joke budget on the integer-real boundary — corrections — S3.5, S3.13, S3.4
Sources: adversary (dark room; integer versus real joke), algorithmic_core (joke_budget with K floor,
clipped_progress_unbounded; procrastinator_darkroom lives in c02). Kind: counter-model + genuine-theorem.
Probes: design_adversary_04_darkroom_joke, _07_intree_ties; design_algorithmic_core_05 part I.
Sentences: "A vision-based agent that always stays in the dark ... the data is boring as it does not
allow for further compression progress"; "Once a joke is known, however, it is not funny any more,
because additional compression progress is impossible."
Statement: (dark room) a Laplace learner with frozen-parameter log-loss codes is paid strictly
positive reward at EVERY step, at most 1/(t+3) nats at step t, with lifetime total exactly
log(n+1) - n·log((n+2)/(n+1)), between log(n+1) - 1 and log(n+1), hence unbounded: boredom is a rate,
not a zero. (joke) for natural-number code lengths of a fixed datum under a monotone charged learner,
(number of strict-progress steps) + K(datum) ≤ initial two-part length + c, so progress is exactly zero
after finitely many steps; for real-valued code lengths the same sentence fails (Laplace retelling pays
at every retelling, total below log 2), and without monotonicity the clipped progress is unbounded.
```lean
noncomputable def lapLoss (s : ℕ) : ℝ := Real.log (((s:ℝ)+2)/((s:ℝ)+1))
noncomputable def darkReward (t : ℕ) : ℝ := darkCode t (t+1) - darkCode (t+1) (t+1)     -- darkCode s t := t * lapLoss s
theorem darkReward_pos (t : ℕ) : 0 < darkReward t
theorem darkReward_le (t : ℕ) : darkReward t ≤ 1 / ((t:ℝ) + 3)
theorem dark_total (n : ℕ) : ∑ t ∈ range n, darkReward t = Real.log ((n:ℝ)+1) - (n:ℝ) * lapLoss n
theorem dark_total_bracket (n : ℕ) : Real.log ((n:ℝ)+1) - 1 ≤ ∑ t ∈ range n, darkReward t ∧ ∑ t ∈ range n, darkReward t ≤ Real.log ((n:ℝ)+1)
theorem dark_total_unbounded (B : ℝ) : ∃ n : ℕ, B < ∑ t ∈ range n, darkReward t
theorem infoContent_laplaceCoin_false (s : ℕ) : infoContent (laplaceCoin s) false = Real.log (((s:ℝ)+2)/((s:ℝ)+1))
theorem card_strict_descents_add_le (f : ℕ → ℕ) (hf : Antitone f) (n : ℕ) :      -- = adversary strict_steps_add_le
    ((range n).filter (fun s => f (s + 1) < f s)).card + f n ≤ f 0
theorem joke_budget (U : UniversalInterpreter) (V : ℕ → UniversalInterpreter) (m : ℕ → ℕ) (c : ℕ) (D : List UInt8)
    (hprod : ∀ s, ∃ p, (V s).eval p = some D) (hcharged : ∀ s, CanSimulateBits U (V s) (m s + c))
    (hmono : Antitone (fun s => m s + Klen (V s) D)) (n : ℕ) :
    ((range n).filter (fun s => m (s + 1) + Klen (V (s + 1)) D < m s + Klen (V s) D)).card + Klen U D ≤ m 0 + Klen (V 0) D + c
theorem nat_code_eventually_constant (L : ℕ → ℕ) (hL : Antitone L) : ∃ T, ∀ t, T ≤ t → L t - L (t+1) = 0
theorem laplace_joke_always_funny (t : ℕ) : 0 < lapLoss t - lapLoss (t+1)
theorem laplace_joke_budget (n : ℕ) : ∑ t ∈ range n, (lapLoss t - lapLoss (t+1)) = Real.log 2 - lapLoss n ∧ ... < Real.log 2
theorem real_code_progress_tendsto_zero (L : ℕ → ℝ) (hL : Antitone L) (hbdd : BddBelow (Set.range L)) :
    Filter.Tendsto (fun t => L t - L (t+1)) Filter.atTop (nhds 0)
theorem clipped_progress_unbounded (k : ℕ) : ∑ s ∈ range (2 * k), ((if s % 2 = 0 then 1 else 0 : ℕ) - (if (s + 1) % 2 = 0 then 1 else 0 : ℕ)) = k
```
Resolution: `card_strict_descents_add_le` (algorithmic) and `strict_steps_add_le` (adversary) are the
same statement; keep one name. The dark-room closed form agrees with c06's `total_reward_eq`
(online loss log(n+1) minus final-model loss n·lapLoss n; merger hand check). Checks: `joke_budget`'s
hypotheses have a compiled witness only with ZERO strict descents (constant family); a witness with one
strict descent is on paper only (verifier task). Convention dependence: frozen-parameter plug-in reading;
under the adaptive view (c12) the same Laplace learner earns 0. Magnitude (designer arithmetic,
uncompiled): over 3e9 steps the dark-room total is below 22 nats, so the paper's claim survives in
magnitude and fails only as an exact statement. Depth: well-foundedness of ℕ plus the K floor; label it so.

### c12 definition repairs: sign_trilemma / hasDerivAt_intCast_eq_zero / three_conventions / sync_reward_* — corrections — S3.3-3.4 eq. (1); S2 principles 1 and 3; long-version eqs (2), (3), (5)
Sources: compiled_paper (printed_sign_*, sync_reward_*, delayed_reward_exists_unique), adversary
(interestingness_pos_iff_neg_constant, sign_trilemma, hasDerivAt_intCast_eq_zero, three_conventions).
Kind: definitional + counter-models. Probes: design_compiled_paper_02_definition_repairs;
design_adversary_01_sign_derivative, _08_description. Mathlib-only.
Statement: four places where the printed definitions do not fix the reward. (i) SIGN: with beauty a
positive multiple of the bit count, interestingness is nonnegative at every step iff the compressor
never improves; the forward difference is positive on strict progress iff the constant is negative
(the 2010 text says "the negative number of bits", per the lit digest). (ii) DERIVATIVE: an
integer-valued function of real time has derivative zero wherever it is differentiable, and
differentiability forces local constancy, so eq. (1) is zero wherever defined for a bit count; only the
forward difference makes sense. (iii) OLD COMPRESSOR ON THE NEW HISTORY: one learner charging the same
amount for every symbol on arrival earns the regret, exactly zero, or n·raw - prequential cost under
three admissible readings. (iv) REWARD INSIDE ITS OWN HISTORY: in the long version r_int(t+1) is
computed from code lengths of a history that contains r_int(t+1); with nonnegative (even bounded,
integer-valued) code-length functions the fixed-point equation has no solution or two; with a one-step
delay the reward sequence exists and is unique.
```lean
theorem interestingness_pos_iff_neg_constant (k : ℝ) (L : ℕ → ℝ) (t : ℕ) (hprog : L (t+1) < L t) : 0 < k * L (t+1) - k * L t ↔ k < 0
theorem printed_sign_interest_nonneg_iff (c : ℝ) (hc : 0 < c) (L : ℕ → ℝ) : (∀ t, 0 ≤ c * L (t + 1) - c * L t) ↔ Monotone L
theorem repaired_sign_interest_nonneg_iff (c : ℝ) (hc : 0 < c) (L : ℕ → ℝ) : (∀ t, 0 ≤ (-(c * L (t + 1))) - (-(c * L t))) ↔ Antitone L
theorem sign_trilemma : ¬ ∃ (k : ℝ) (L : ℕ → ℝ) (t : ℕ), 0 < k ∧ L (t+1) < L t ∧ 0 < k * L (t+1) - k * L t
theorem hasDerivAt_intCast_eq_zero (f : ℝ → ℤ) (t d : ℝ) (h : HasDerivAt (fun s => (f s : ℝ)) d t) : d = 0
theorem differentiableAt_intCast_locally_const (f : ℝ → ℤ) (t : ℝ) (h : DifferentiableAt ℝ (fun s => (f s : ℝ)) t) : ∀ᶠ s in nhds t, f s = f t
theorem three_conventions (ℓ : ℕ → ℕ → ℝ) (raw : ℝ) (n : ℕ) :
    totalProgress (adaptiveView ℓ) n = 0 ∧ totalProgress (frozenView ℓ) n = ∑ t ∈ range n, (ℓ t t - ℓ n t) ∧
    totalProgress (rawExtensionView (fun s => ∑ i ∈ range s, ℓ i i) raw) n = n * raw - ∑ t ∈ range n, ℓ t t
theorem same_predictions_two_rewards : (online costs agree) ∧ frozen total = 13/12 ∧ adaptive total = 0   -- ℓ s _ = 1/(s+1), n = 3
theorem sync_reward_no_solution : ∃ A B : ℝ → ℝ, (∀ r, 0 ≤ A r) ∧ (∀ r, 0 ≤ B r) ∧ ¬ ∃ r : ℝ, r = A r - B r
theorem sync_reward_liar_no_solution : ¬ ∃ r : ℝ, r = (fun r : ℝ => if r ≤ 0 then (1 : ℝ) else 0) r - (fun _ : ℝ => (0 : ℝ)) r
theorem sync_reward_two_solutions : ∃ A B : ℝ → ℝ, (∀ r, 0 ≤ A r) ∧ (∀ r, 0 ≤ B r) ∧ ∃ r₁ r₂ : ℝ, r₁ ≠ r₂ ∧ r₁ = A r₁ - B r₁ ∧ r₂ = A r₂ - B r₂
theorem delayed_reward_exists_unique (F : ℕ → (ℕ → ℝ) → ℝ) (r0 : ℝ)
    (hF : ∀ t (r r' : ℕ → ℝ), (∀ i, i ≤ t → r i = r' i) → F t r = F t r') : ∃! r : ℕ → ℝ, r 0 = r0 ∧ ∀ t, r (t + 1) = F t r
```
Resolution of the sketch conflict: the two sign formulations are both kept (pointwise iff from the
adversary, global Monotone/Antitone iff from compiled_paper); they are different true statements about
the same slip. Checks: `0 < c` is needed (c = 0 control compiled); `hF` is the definition of "delayed",
with a compiled control that without it there may be no sequence; A and B in (iv) are INVENTED functions,
not derived from a compressor. Every fault here partly dissolves on a charitable reading ("proportional"
tolerates a negative constant; the same paragraph defers to "discrete time implementations"; the
asynchronous scheme is well-founded; the 2010 wording selects the frozen two-part view). Present as
defects of the printed display, verdict correctedInHouse; never as a refutation of an implementation.
Source lines for (iv) were read by the compiled_paper designer in lit/src_arxiv_0812.4360v2.txt:755-756,
773-774, 861, 884-901 and lit/src_ieee_tamd_2010_preprint.txt:104, 146, 172; NOT re-read by the merger.
Not checked: whether Mathlib already has the integer-derivative lemma; whether SICE refs 54 and 60 print eq. (5) the same way.

### c13 selfCodeProfits_iff (self-symbol ladder) — awareness bridge — S3.2
Sources: compiled_paper (three slate candidates). Kind: genuine-theorem + counter-model + one labelled tautology.
Probe: design_compiled_paper_01_awareness_bridge.lean (242 lines).
Sentences: "it will profit from creating some sort of internal 'symbol' or code ... representing itself";
"the agent could be called 'self-aware' or 'conscious.'"
Statement: a system holds ONE code that losslessly replays every finite self-history with unbounded
saving over verbatim storage iff it satisfies A1 (`AlphabetizationClosure`, Core.lean:173) and emits a
non-empty word in at least one state. So A1Rich ⇒ the S3.2 criterion ⇒ A1, both strict. If the code may
depend on the history, profitable self-codes for arbitrarily long histories neither imply A1 nor follow
from it. On the rich witness the criterion holds and every section-4 marker is still free.
```lean
def SelfCodeProfits (S : PhysicalAwareSystem) : Prop :=
  ∃ code : List S.A.sym, (∀ ps : List S.P.state, replay S code ps = rawSelfHistory S ps) ∧
    ∀ B : Nat, ∃ ps : List S.P.state, selfModelCost S code ps + B < rawHistoryCost S ps
theorem selfCodeProfits_iff (S : PhysicalAwareSystem) : SelfCodeProfits S ↔ AlphabetizationClosure S ∧ ∃ p : S.P.state, S.f.f p ≠ []
theorem a1Rich_selfCodeProfits (S) (h : A1Rich S) : SelfCodeProfits S
theorem hum_profits_not_rich : SelfCodeProfits humSystem ∧ ¬ A1Rich humSystem
theorem stub_not_selfCodeProfits : ¬ SelfCodeProfits physproofSystem
theorem rich_selfCodeProfits : SelfCodeProfits physproofRichSystem.base
def HistorywiseProfit (S : PhysicalAwareSystem) : Prop :=
  ∀ N : Nat, ∃ (ps : List S.P.state) (code : List S.A.sym), N ≤ ps.length ∧
    replay S code ps = rawSelfHistory S ps ∧ selfModelCost S code ps < rawHistoryCost S ps
theorem historywiseProfit_independent_of_closure :
    (∃ S, AlphabetizationClosure S ∧ ¬ HistorywiseProfit S) ∧ (∃ S, HistorywiseProfit S ∧ ¬ AlphabetizationClosure S)
theorem selfCodeProfits_historywise (S) (h : SelfCodeProfits S) : HistorywiseProfit S
theorem selfCodeProfits_marker_silent (m : PhilosophicalMarker) :      -- TAUTOLOGY OF CONSTRUCTION
    ∃ D₁ D₂ : MarkedRichSystem, D₁.sys = D₂.sys ∧ SelfCodeProfits D₁.sys.base ∧ IsAwareRich D₁.sys ∧ IsAwareRich D₂.sys ∧ (D₁.Carries m ∧ ¬ D₂.Carries m)
-- controls proved false in the same file: mutant_drop_nonsilence_false, mutant_rich_grade_false
```
Checks: both sides of the iff inhabited and refuted (compiled); the closure half of (→) is one unfolding
and near-definitional, the non-silence conjunct is the content; the "hum" system (constant output,
constant decoder) satisfies the criterion, so the criterion is CHEAP — report as a finding. The theorem
says outright that the uniform criterion is A1 in costume plus one emitted symbol. Core `IsAware`
untouched (side-structure). `selfCodeProfits_marker_silent` may be cited only as the exhibit behind the
verdict definitionalReading, never as "a self-modelling compressor is not conscious". Risk: being read as
THE formalisation of S3.2; exact replay, not approximate or learned compression.

### c14 mercury_discovery_bits_by_resolution / progress_is_not_consistency — physics and validation bridge — S1, S3.7, S3.8
Sources: physics_bridge (two slate candidates). Kind: genuine-theorem on in-tree Measurements + counter-model.
Probe: design_physics_bridge_01_mercury.lean (284 lines).
Sentence: "Einstein's general relativity theory yields additional compression progress as it compactly
explains many previously unexplained deviations from Newton's predictions."
Statement: on the in-tree Park 2017 Mercury anomaly (`mercury_perihelion_residual`,
ClassicalAndPTATest.lean:176) and in the in-tree residual-bit convention `dlReal` (ParetoMDL.lean:293),
replacing Newton's 0 by the derived GR value saves more than 15 bits at every resolution at or below
the instrument sigma, less than 16 at exactly sigma, and at most half a bit at every resolution at or
above the anomaly; savings are antitone in resolution; with model cost charged GR is two-part progress
iff its extra cost is below the bits saved, so the same pair of theories is a discovery for one observer
and not for another. Compression progress and interval-consistency are independent both ways: GR lies
outside the Hulse-Taylor 1-sigma interval yet saves more than 8 bits there; a lookup table is consistent
at every sigma and has exactly Newton's two-part length (this half is DEFINITIONAL).
```lean
noncomputable def residualBitsSaved (ε old new v : ℝ) : ℝ := dlReal ε (old - v) - dlReal ε (new - v)
def newtonMercuryAnomalyPrediction : ℚ := 0   -- assumption carried in a name
theorem residualBitsSaved_antitone_in_resolution (ε₁ ε₂ old new v : ℝ) (h1 : 0 < ε₁) (h12 : ε₁ ≤ ε₂)
    (hres : |new - v| ≤ |old - v|) : residualBitsSaved ε₂ old new v ≤ residualBitsSaved ε₁ old new v
theorem mercury_discovery_gt_15_bits (ε : ℝ) (hε : 0 < ε) (hfine : ε ≤ (mercury_perihelion_residual.uncertainty : ℝ)) :
    (15 : ℝ) < residualBitsSaved ε (newtonMercuryAnomalyPrediction : ℝ)
      (mercuryGRPrecession_arcsec_per_century : ℝ) (mercury_perihelion_residual.value : ℝ)
theorem mercury_discovery_lt_16_bits_at_sigma (new : ℝ) : residualBitsSaved σ 0 new v < 16
theorem mercury_discovery_le_half_bit_coarse (ε new : ℝ) (hcoarse : (mercury_perihelion_residual.value : ℝ) ≤ ε) : residualBitsSaved ε 0 new v ≤ 1 / 2
theorem gr_two_part_progress_iff (cN cG ε : ℝ) : fitDescriptionLength cG ε [GR - v] < fitDescriptionLength cN ε [0 - v] ↔ cG - cN < residualBitsSaved ε 0 GR v
theorem mercury_discovery_is_observer_relative : (progress at ε = 9/10000 with extra cost 15) ∧ ¬ (progress at ε = 43)
theorem progress_without_consistency : (1 : ℝ) ∉ hulse_taylor_ratio.interval ∧ (8 : ℝ) < residualBitsSaved (hulse_taylor_ratio.uncertainty : ℝ) 0 1 (hulse_taylor_ratio.value : ℝ)
theorem consistency_without_progress (cN ε : ℝ) : v ∈ mercury_perihelion_residual.interval ∧ (lookup-table two-part length = Newton's)
theorem gr_ledger_gt_23_bits : (23 : ℝ) < (Mercury saving at σ) + (Hulse-Taylor saving at σ)
```
Checks: mutant 15 → 16 fails to compile AND is proved false at ε = σ, so the integer bracket is sharp;
merger hand arithmetic agrees (SNR 42.9799/0.0009 ≈ 47,755, log2 ≈ 15.54; Hulse-Taylor ≈ 8.74 bits).
Said plainly: at instrument resolution the "bits of discovery" are log2 of the anomaly's signal-to-noise
ratio minus at most half a bit; the content is the observer-dependence and the two-part break-even.
Caveats: `dlReal` is the AI-Feynman convention and not a Kraft code (ParetoMDL's own docstring, per the
designer); the 1PN formula is cited, not derived; Newton's 0 is a named assumption; one datum; the
coarse threshold has no historical Measurement; "8 cannot be 9" is hand arithmetic only.

### c15 hasGap_eq_gapFromPrefix / it_from_bit_short — self-applied (the project's own law) — S1, S3.7
Sources: physics_bridge (two slate candidates). Kind: genuine-theorem (general) + evidence-grade self-measurement with OPEN targets.
Probe: design_physics_bridge_07_gaplaw.lean (237 lines).
Sentences: "its simplest explanation would be the shortest program that computes it"; "trying to find a
program that compresses the observed data better than the best previously known program".
Statement: (proved, general) the physical predicate on the left of the It-from-Bit capstone is
equivalent to "0 present, 1 absent, some level ≥ 2 present", and under the in-tree unary encoding the gap
verdict of EVERY finite spectrum is a predicate of the first three tape bytes. (evidence) a
30-instruction Brainfuck program at fuel 2000 returns the same bit as the 102-instruction detector on all
156 small spectra and all 15 tapes of length ≤ 3. (open) correctness on all tapes, hence the capstone with
a law 72 instructions shorter; minimality.
```lean
def gapFromPrefix (enc : List UInt8) : Bool := match enc with | a :: b :: _ :: _ => a == 2 && b == 1 | _ => false
theorem finiteSpectrumHasGap_closed_form (spec : FiniteSpectrum) :
    (∃ Δ : Nat, FiniteSpectrumHasGap spec Δ) ↔ (0 ∈ spec ∧ 1 ∉ spec ∧ ∃ e ∈ spec, 2 ≤ e)
theorem hasGap_eq_gapFromPrefix (spec : FiniteSpectrum) : hasGap spec = gapFromPrefix (encodeUnary spec)
def shortGapDetector : List BFInstruction := ...      -- ,[-[[-],[--[[-],[[-]>+<]]]]]>.
theorem shortGapDetector_agrees_on_smallSpectra : smallSpectra.all (fun s => bfRunOnInput shortGapDetector (encodeUnary s) 2000 == some [if hasGap s then 1 else 0]) = true
theorem shortGapDetector_correct_on_shortTapes : shortTapes.all (fun enc => bfRunOnInput shortGapDetector enc 2000 == some [if gapFromPrefix enc then 1 else 0]) = true
-- UNCOMPILED targets (one failed attempt recorded in the probe as a comment):
theorem shortGapDetector_correct (spec : FiniteSpectrum) : bfRunOnInput shortGapDetector (encodeUnary spec) 2000 = some [if hasGap spec then 1 else 0]
theorem it_from_bit_short (spec : FiniteSpectrum) : (∃ Δ : Nat, FiniteSpectrumHasGap spec Δ) ↔ bfRunOnInput shortGapDetector (encodeUnary spec) 2000 = some [1]
```
Checks: the finite-family check ran BEFORE the general proof; a control FIRED (the same statement at fuel
64 is refuted by decide; at fuel 200 the run on [0,2] returns none). The counts 30 and 102 are `#eval`
output, not kernel-checked. Missing piece: a tail-independence lemma for `bfRun` (at most three input
instructions executed); designer estimate 80-150 lines, uncalibrated. This is the natural target for a
kernel prober. Risk: an interpreter detail (end-of-input after the third read) could break long tapes;
landing touches a number in the project's identity line (owner's decision); no permanent sorry for
minimality (degenerate Prop shapes). It changes no existing theorem and concerns the finite toy model only.

### c16 headline-counter self-measurement (two_observers_disagree_911_913 / headline_large_moves_all_negative / SelfRewardSparsityExperiment) — self-measurement — S3.7, S3.8, S6
Sources: compiled_paper (three slate candidates). Kind: self-measurement (closed arithmetic on transcribed
lists; one pre-registration, uncompiled). Probes: design_compiled_paper_03_self_applied; self_data_01_reward_series (map reader).
Statement: in the 328-step integer-session record of the project's headline genuine count, 308 steps are
zero, 13 positive, 7 negative; exactly five steps move by 8 or more and all five are losses
(-131, -20, -15, -14, -8; sum -188); no single-step gain exceeds 5. Over s911-s913 the counter read
554, 554, 554 while an ad hoc recount of the distinct project axioms in the axiom-closure census read
183, 183, 183, 182; between the published pin and HEAD the genuine count fell (557 → 554) while the
genuine fraction rose (557/657 → 554/649). Pre-registered against HEAD fa82c1040: P1, between 5 and 50 of
the next 50 integer-session rows have a positive step (expected to FAIL at the 4.0 % base rate); P2-P4 as
in the compiled_paper slate.
```lean
theorem reward_sign_census : zero steps = 308 ∧ positive = 13 ∧ negative = 7        -- self_data_01, compiled
theorem headline_large_moves_all_negative :
    ((deltas genuineSeries).filter (fun d => d ≤ -8)).length = 5 ∧ (∀ d ∈ deltas genuineSeries, d ≤ 5) ∧
    ((deltas genuineSeries).filter (fun d => d ≤ -8)).sum = -188
theorem two_observers_disagree_911_913 :
    genuineSeries.drop 326 = [554, 554, 554] ∧ axiomBase.drop 13 = [183, 183, 183, 182] ∧
    censusPure.drop 13 = [19582, 19755, 19896, 20028] ∧ (20028 : ℤ) - 19582 = 446
theorem two_pin_sign_split : (554 : ℤ) < 557 ∧ (557 : ℚ) / 657 < 554 / 649
-- UNCOMPILED (no rows after session 913 exist): instance : TestablePrediction SelfRewardSparsityExperiment with theoreticalBound := Set.Icc 5 50
```
Merger verification (M4): the 308/13/7 census, the five large moves, the sum -188, the +5 maximum and the
554 tail were re-derived independently from `.proof-kind-history.jsonl`. They hold ONLY under the
integer-session filter; with the four Mac-seat rows interleaved the file-order series has four +8 steps.
NOT verified by anyone: the axiom-base series (an ad hoc script recount; first run of a new detector
measures the detector; must be reproduced by the official axiom-carrier instrument before any public
use); the last point comes from an uncommitted working-tree file. Alternative reading NOT excluded: the
counter was merely stale at s913 (`axiom_discharged` read 74 on rows 911, 912, 913 although the s913
commit title says an axiom was retired; rows confirmed by the merger). Hidden constraint: the genuine
count is not a code length; the two largest drops are attributed to re-classification, which eq. (5)
would score as compressor progress with the opposite sign — that inversion is the point. Risk: if the
axiom-base recount is wrong the s911-s913 comparison collapses to "the counter was flat"; the
pre-registration must be committed with its seat rule at landing or it is worthless.

## 2b. Dropped (not on the verification list), one line each

Twelve slate candidates:
- algorithmic_core / Kc_computable_image_le — brick only: the bound is non-additive (Nat.pair makes it quadratic in the index) and weaker than the trivial bound at g = id; its link to the S3.2 "self-symbol" is prose. Compiled (design_algorithmic_core_06); keep as an optional lemma in KolmogorovUncomputable.lean and as a remark under register row selfCodeProfits.
- bayesian_core / parts_to_whole_progress_eq_mutualInfo and adversary / insight_reward_eq_mutualInfo (with subadditive_yet_no_fun, fun_without_subadditivity) — both designers label it thin (two rewrites of in-tree lemmas); compiled twice independently and re-run by the merger, so nothing is left to probe. It stays as the anchor of register row wholeShorterThanParts and in the layout.
- compiled_paper / progress_claims_audit, adjectives_compile_only_by_definition — tautology of construction by the designer's own label; it is the register FILE, not a claim to probe. Its integers (9/2/3/5/1/4/3/1/2 over 30) are superseded by the merged register (section 3).
- compiled_paper / realistic_worlds_reward_curiosity_open — a permanent-sorry DECISION for the owner, not a probing target; its literal Prop is provable outright (designer compiled the degenerate closure). Carried in section 5; counter-model curiosity_can_kill_the_cat compiled.
- compiled_paper / tv_lower_edge_exceeds_budget and physics_bridge / store_everything_ceiling_hierarchy (and adversary storage_exact) — closed norm_num arithmetic compiled three times; what remains unverified is LITERALS from sources nobody on this pass read in the version of record, which a kernel probe cannot check. Carried as validation anchors (section 6).
- physics_bridge / noise_frees_no_memory — corollary grade by the designer's own account (it is entropy_le_expected_length at the uniform source); "blank memory is fuel" is cited physics with no Szilard inequality in the tree; a joule line would be definition-times-constant. Compiled; optional.
- physics_bridge / interestingness_sums_to_zero_over_recurrence — pigeonhole plus telescoping that holds for EVERY state readout, so it says nothing specific about compressors; the finiteness premise is not an in-tree theorem. Compiled; optional.
- physics_bridge / white_snow_reversal_and_bayesian_surprise_gaze_test — every literal is second-hand (tag-stripped XML via the literature agent); must be re-read in the version of record before any Measurement is typed. Carried as validation anchors, flagged unverified.
- physics_bridge / s6_predictions_registered_p2_contested — ℚ-def grade on second-hand literals; phantom types without instances; carried in the register rows for S6 and in validation anchors.
- physics_bridge / local_program_history_below_hensen — bridge by reuse: its body is in-tree hensen2015_chsh_long_chain (BellTest.lean:483) at a constructed model; risk of being read as "refutes a computable universe". Compiled; a remark under register row universeHistoryComputable.

Sub-statements not carried forward:
- selfModel_costs_constant (algorithmic) — compiled, then classified conditional-form by its own designer and withdrawn.
- cumulative_progress_le_compressibility, noise_progress_bounded (Admissible form), ncard_curiosity_rich_le (algorithmic) — superseded by the horizon-n forms; no non-vacuity witness at a universal U.
- raw_sensor_stream_exceeds_capacity (adversary) — hypothesis-form arithmetic on an unanchored 10^9 bits/s figure.
- equal_temperament_interval_irrational (adversary) — a nit on S3.9, out of scope; kept only as the anchor of register row twelveToneRatios.
- late_selfmodel_reward, switch_reward (adversary) — illustrative instances of c04.
- joke_budget's non-trivial witness and the reverse simulation constant remark in c10 — on paper only (verifier tasks, not dropped claims).

## 3. Claim register (40 rows, nine verdicts)

Verdict integers of THIS table: provenInHouse 10, correctedInHouse 9, definitionalReading 2,
scopeBoundary 7, citedTheorem 1, empiricallyAnchored 4, selfMeasured 2, permanentGap 1, outOfScope 4.
These integers restate the classifier; they are a design, not a finding. Every "provenInHouse" below
means "kernel-checked in a scoping file under probes/", not "landed in the library".

| # | claim (key: quoted sentence) | section | verdict | anchor |
|---|---|---|---|---|
| 1 | universeHistoryComputable: "If the history of the entire universe were computable, and there is no evidence against this possibility" | S1 | outOfScope | no in-house statement of the premise. Qualified remark only: a setting-local program for a Bell experiment is excluded by `hensen2015` (design_physics_bridge_06_bell: local_program_history_below_hensen; reuse of BellTest.lean:483); nonlocal, superdeterministic and branching computable histories untouched. Its ref. 57 is the spliced `.references-db` record near line 3697 (repair before citing) |
| 2 | shortestProgramNotFindable: "there is no general way of finding the shortest program computing any given data" | S1 | provenInHouse | c01 (Mathlib Code machine; index and bit length; bridged to in-tree K). NOT in-tree `K_not_computable` (KolmogorovComplexity.lean:320). Was citedTheorem in the compiled_paper slate |
| 3 | grIsProgressOnNewton: "general relativity theory yields additional compression progress ..." | S1 | empiricallyAnchored | c14: more than 15 and less than 16 bits on `mercury_perihelion_residual` (ClassicalAndPTATest.lean:176) at instrument resolution; more than 23 with Hulse-Taylor. Convention `dlReal` (ParetoMDL.lean:293) is not a Kraft code; 1PN formula cited |
| 4 | betterCompressionIsBetterPhysics (implicit in "a program that compresses the observed data better than the best previously known program") | S1 | correctedInHouse | c14: progress_without_consistency (PrecisionGRTest.lean:407 + 8 bits), consistency_without_progress (definitional half) |
| 5 | storageArithmeticCloses: "enough capacity to encode the lifelong sensory input stream with a rate of roughly 10^5 bits/s" | S2 principle 1 | provenInHouse | exact equality on the paper's five numerals, compiled three times independently: storage_arithmetic_is_an_equality (design_compiled_paper_02), schmidhuber_storage_exact (design_physics_bridge_04), storage_exact (design_adversary_07) |
| 6 | storeEverythingIsFeasible: "store the entire raw history ..."; "comparable to the demands of a movie" | S2 principle 1 | scopeBoundary | inside: the paper's own numerals. Outside: storage_rate_fragility (above 7x10^5 or below 10^5 depending on which factor is updated), tv_lower_edge_exceeds_budget (literals UNVERIFIED), store_everything_forces_infinite_state (design_physics_bridge_02). Landauer and Bekenstein do not bind (store_everything_ceiling_hierarchy) |
| 7 | rewardIsBitsSaved: "in proportion to the compression progress, that is, the number of saved bits" | S2 principle 3 | provenInHouse | as accounting: instrument_00; c04 conservation law (merged_01 over any ordered additive group). Remark: description bits, not freed memory (design_physics_bridge_03: store_everything_forfeits_fuel) |
| 8 | oldCompressorOnLongerHistory: "the number of bits required to encode the historic data" under old and new compressor | S2 principle 3 | correctedInHouse | c12 three_conventions, same_predictions_two_rewards: 0, the regret, or n*raw - prequential on one learner; the 2010 wording selects the frozen two-part reading |
| 9 | rewardInsideItsHistory: "store the entire raw history of actions and sensory observations including reward signals" | S2 principles 1+3; long version eqs (2),(5) | correctedInHouse | c12 sync_reward_no_solution, _liar_no_solution, _two_solutions, _unique_of_const, delayed_reward_exists_unique |
| 10 | maximizeLearningCurveSteepness: "it will try to maximize the steepness of the compressor's learning curve" | S2 principle 4, S3.6 | correctedInHouse | c04: undiscounted total is maximised by deferring all learning (procrastination, strict form, refuted mutant); discount threshold k < γ(k+1); sandbagging unbounded. Was outOfScope in the compiled_paper slate |
| 11 | pastExplanationHelpsFuture: "a better explanation of the past can only help to better predict the future" | S2.1 | provenInHouse | in expectation under Bayesian coherence: c08 expected_reward_chain; FALSE pointwise: infoGain_not_additive_pointwise. In the accounting it is exactly hypothesis `hhelp` of c04 |
| 12 | curiosityMayBeHarmful: "ignoring the possibility that curiosity may actually be harmful and 'kill the cat'" | S2.1 | permanentGap | the paper's own admission. curiosity_can_kill_the_cat (design_compiled_paper_04, compiled); `isMaxOn_iff_of_alignedOn` (Goodhart.lean:177); pointer `is_implies_ought_gap` (HonestGaps.lean:144). New sorry or pointer: owner's decision (section 5) |
| 13 | universalMethodsAndOptimality: universal RL methods, AIXI, Gödel machine, "constant slowdowns" | S2.1 | citedTheorem | cited, not formalised; in-tree `solomonoff_dominance` (AlgorithmicProbability.lean:522) is repackaging by its own docstring; no candidate uses them |
| 14 | symbolsAreByproducts | S3.1 | scopeBoundary | code-length half in tree: `crossEntropy_coding_theorem` (SourceCoding.lean:331), `appraisal_antitone` (AppraisalSurprisal.lean:95); "symbols arise" half: pointer `language_as_compression_tool_uncompared` (LanguageOfThought.lean:626) |
| 15 | selfCodeProfits: "it will profit from creating some sort of internal 'symbol' or code ... representing itself" | S3.2 | scopeBoundary | c13: uniform reading = A1 + one emitted symbol (selfCodeProfits_iff); history-wise reading independent of A1. Brick: Kc_computable_image_le (design_algorithmic_core_06) |
| 16 | selfCodeCalledConscious: "the agent could be called 'self-aware' or 'conscious.'" | S3.2 | definitionalReading | c13 selfCodeProfits_marker_silent (tautology of construction); `consciousness_underdetermined` (Markers.lean:174); `isAwareRich_underdetermines` (Rich.lean:307); pointer `first_person_voice_tension` (ChiangTest.lean:435) |
| 17 | beautyProportionalToBits: "proportional to the number of bits required to encode D" | S3.3 | correctedInHouse | c12 interestingness_pos_iff_neg_constant, printed_sign_interest_nonneg_iff, sign_trilemma |
| 18 | mostBeautifulIsShortest | S3.3 | definitionalReading | `mdl_minimizer_exists` (ParetoMDL.lean:211); `readingCost` (ExpositionChannel.lean:192); "comparable": pointer `vagueness_ontological_gap` (HonestGaps.lean:238) |
| 19 | interestingnessIsDerivative: eq. (1), "the first derivative of subjective beauty" | S3.4 | correctedInHouse | c12 hasDerivAt_intCast_eq_zero (zero wherever defined for an integer bit count); the forward difference is the summand of the ledger. Remark: in a closed finite deterministic world it sums to zero over each recurrence period (design_physics_bridge_02) |
| 20 | beautifulNotNecessarilyInteresting | S3.4 | provenInHouse | zero reward without update whatever the code length: stepReward_of_no_update (c06), oracle_earns_zero (c04), known_joint_no_progress (design_adversary_05), no_expected_progress_once_known (mdl_economy_hooks) |
| 21 | interestingWhileProcessNotOver: "As long as this process is not over the data remains interesting and rewarding" | S3.4 | provenInHouse | c03, for the time-bounded exhaustive observer: eventually_boring, total_interest, no_computable_boredom_time |
| 22 | darkRoomIsBoring | S3.5 | correctedInHouse | a rate, not a zero: c11 darkReward_pos, darkReward_le, dark_total_bracket (Laplace learner, total about log n); c02 procrastinator_darkroom (a deferring learner collects n - k). Was provenInHouse in the compiled_paper slate |
| 23 | whiteNoiseIsBoring | S3.5 | scopeBoundary | inside (model charged AND raw fallback): c02 noise_progress_bounded_of, ncard_curiosityRich_le; Bayesian: c09 bayes_boring_iff_mutualInfo_zero. Outside: memorizerOnePart_total, budget_fails_without_rawFallback, noise_boredom_is_model_relative (0 versus log n) |
| 24 | shannonSurpriseRejected: "Therefore we reject the traditional notion of surprise." | S3.5 | scopeBoundary | inside: surprisal and information gain separate by exactly the noise term (c07). Outside: the replacement reward is, in expectation, Shannon's mutual information (shannon_01: expected_bayesSurprise_eq_mutualInfo) |
| 25 | boredByApparentlyIncompressible | S3.6 | provenInHouse | "apparently" is necessary: c03 permanent_boredom_undecidable; cf. `no_finite_test_certifies_aperiodicity` (SuperTuring.lean:326) |
| 26 | discoveryIsLargeBreakthrough | S3.7 | empiricallyAnchored | c14 mercury_discovery_is_observer_relative (a discovery at resolution 0.0009, not at 43); self-measured twin c16 (five large moves, all losses) |
| 27 | observerIsAParameter: "any objective theory of what is good art must take the subjective observer as a parameter" | S3.8 | provenInHouse | c10 (any finite ranking realisable; stable beyond a + b; reversal inside the band); c09 (model class); c14 (resolution); "good": pointer `is_implies_ought_gap` (HonestGaps.lean:144) |
| 28 | musicNeitherFamiliarNorWeird | S3.9 | empiricallyAnchored | Kidd, Piantadosi, Aslin 2012 via design_physics_bridge_05 (goldilocksCurvatureTest_consistent); literals UNVERIFIED; supports the classical inverted U equally |
| 29 | twelveToneRatios | S3.9 | outOfScope | nit: equal_temperament_interval_irrational (design_adversary_08) |
| 30 | wholeShorterThanParts | S3.11-3.13 | scopeBoundary | inside (transition reading): saving = mutual information, at most the entropy of the simpler part (design_bayesian_core_06; design_adversary_05). Outside (static reading): subadditive_yet_no_fun, fun_without_subadditivity. No K form is statable in tree |
| 31 | knownJokeNotFunny: "Once a joke is known ... additional compression progress is impossible" | S3.13 | scopeBoundary | c11. Inside: integer code lengths, monotone charged learner (joke_budget, nat_code_eventually_constant). Outside: real-valued codes (laplace_joke_always_funny), forgetful learners (clipped_progress_unbounded, forget_relearn_net) |
| 32 | unsupervisedLearningAsCompression | S3.14 | outOfScope | no slate addressed it |
| 33 | errorIsNotImprovement: "one should not focus on the errors of the predictor, but on its improvements" | S4.1-4.2 | provenInHouse | c07 reward_ladder, noise_separation; c06 stepReward_of_no_update |
| 34 | klRewardIsInformationGain: "the relative entropy between its prior and posterior" | S4.3 | provenInHouse | c08 expected_klPostTo_split; shannon_01 (expectation = mutual information; at most prior entropy for a finite class). Wording corrected by c09 kl_direction_trap (not a distance; direction unspecified) |
| 35 | ittiBaldiSupports | S4.3 | empiricallyAnchored | design_physics_bridge_05: bayesianSurpriseGazeTest_consistent, surprise_fraction_of_interobserver_ceiling; literals UNVERIFIED |
| 36 | bettingGames | S4.4 | outOfScope | cited, not formalised |
| 37 | intrinsicSpeedsExternal | S4.5 | selfMeasured | `physproof_generation_gains_absorbed` (ProofEconomyTest.lean:418), `physproof_definitive_rate_eq_zero` (:411), reused |
| 38 | klOrSavedBitsInterchangeable: "relative entropy between prior and posterior ..., or the saved number of bits ..., or something similar" | S5 | correctedInHouse | c06 stepReward_eq_kl_drop, stepReward_ml: they differ by the factor (length of stored history) |
| 39 | rewardStrongestAtFastestImprovement | S6 question 1 | correctedInHouse | inside the model for eq. (5): c06 reward_not_monotone_in_improvement (true only after dividing by history length). Human side: proxy grade only (s6_p1_proxy_support, literals UNVERIFIED) |
| 40 | rewardVanishesAtPerfection | S6 question 2 | selfMeasured | model-internal half proved three ways (stepReward_of_no_update; bayes_lifetime_curiosity_le; eventually_boring). Self-measured baseline 13 positive steps in 328 (c16) with pre-registration P1-P4. Human evidence contested (s6_p2_contested, literals UNVERIFIED) |

## 4. Module layout

New files (none exists today):
| file | role |
|---|---|
| PhysProof/Foundations/InformationTheory/CompressionProgress.lean | Mathlib-only accounting core, stated once over an ordered additive commutative group (merged_01): ledger identity, conservation law, lazySchedule, procrastination with its refuted mutant, addCode and "reward is regret", discount results, sandbagging, forget-relearn, the marginal-bound ceiling; the definition repairs of c12 (sign, integer derivative, three conventions, synchronous versus delayed reward); the integer strict-descent count of c11. About 450-550 lines |
| PhysProof/Foundations/InformationTheory/BayesMixture.lean | shared bricks with ONE definition of the S4.3 reward (merged_02): mixJoint, evidence, bayesUpdate, condSnd, bayesSurprise, chain rule H_mixJoint, reveal, expected surprise = mutual information; c09. About 300 lines |
| PhysProof/Foundations/InformationTheory/CuriosityRewards.lean | c07 (ladder, opposite-ranking witness), c08 (predictive chain, additivity in expectation, pointwise witness), and the dropped-from-probing parts-to-whole statements. About 450 lines |
| PhysProof/Foundations/InformationTheory/PrequentialProgress.lean | FinDist instantiation of the core: symCount, empirical, codeLen, stepReward, c06, the FinDist ties of c04, the Laplace dark room and real-valued joke of c11. About 400 lines. (The bayesian slate put this in CompressionProgress.lean; split so the core stays import-light) |
| PhysProof/Foundations/InformationTheory/BayesLearnerProgress.lean | c05. Needs `import Mathlib.Analysis.Convex.SpecificFunctions.Basic`. About 300 lines |
| PhysProof/Foundations/AlgorithmicInfo/BitLength.lean | bit-unit layer of c02: natToBits/bitsToNat, bitLen, Klen, CanSimulateBits, CanSimulate.toBits, K_le_of_eval, K_spec, Klen_le_of_canSimulateBits, prefixInterp/rawInterp, exists_universal, exists_incompressible, ncard_compressible_le. Imports Probability/MartinLofRandomness.lean, which itself imports AlgorithmicInfo/KolmogorovComplexity.lean: module-acyclic but a directory-level back-edge; `Probability/` is the alternative home. About 160 lines |
| PhysProof/Foundations/AlgorithmicInfo/KolmogorovUncomputable.lean | c01, c03, optional Kc_computable_image_le. Core is Mathlib-only (Mathlib.Computability.Halting); only the codeInterp bridge needs KolmogorovComplexity.lean. About 420 lines |
| PhysProof/Foundations/AlgorithmicInfo/CompressionBudget.lean | c02 (TwoPartLearner, horizon-n budget, tightness, both refuted mutants, memorizer pair, counting with non-vacuity) and joke_budget of c11. Renamed from the algorithmic slate's CompressionProgress.lean (M8). About 500 lines |
| PhysProof/Foundations/AlgorithmicInfo/ObserverRelativity.lean | c10: petInterp, trajInterp, ranking and trajectory realisability, both stability lemmas, obsA/obsB. About 250 lines |
| PhysProof/Foundations/Awareness/SelfSymbol.lean | c13 as a side-structure next to Core (Core `IsAware` untouched). Imports Awareness.Rich and AlphabetRelativity. About 240 lines |
| PhysProof/Foundations/ItFromBit/ShortGapDetector.lean | c15: closed-form law, hasGap_eq_gapFromPrefix, the 30-instruction program, finite-family checks, and it_from_bit_short once tail independence exists |
| PhysProof/Validation/CompressionProgressTest.lean | c14 (Mercury and Hulse-Taylor bit ledgers), S2 storage arithmetic with its fragility pair, Itti-Baldi and Kidd records ONLY after the versions of record are read, self-measured pins and pre-registrations of c16, a three-slot anchoring scope (PROVED / MEASURED / NOT CLAIMED). About 450-600 lines |
| PhysProof/Foundations/Metatheory/SchmidhuberCompiled.lean | register-sort file in the PvsNPCompiled layout (audit theorem at PvsNPCompiled.lean:666): 40 claims, nine verdicts (one new name, definitionalReading), bridges by reuse, `_verdict` exhibits, audit by `decide`, lockstep example. About 650-850 lines |
| Papers/compression-progress/ (index.html, README.md, refs.bib) | the fifteenth "X, Compiled" paper; dashboard registration, papers-index entry and CLAUDE.md "Fourteen" → "Fifteen" follow. None of those files was opened on this pass |

Existing files (owner's edits; none made here):
| file | role |
|---|---|
| PhysProof.lean | import the new modules and put assert_no_sorry / assert_pure_kernel guards HERE (a leaf-level guard reads only its own closure). Compiled-paper imports sit at lines 384-407, 542, 557, 571 |
| .references-db (record "Schmidhuber 2000", near line 3697) and AlgorithmicProbability.lean:106-113 | prerequisite repair before the new paper cites the SICE paper's ref. 57: the record splices arXiv quant-ph/0011122 with a different paper's doi/arxiv/abstract (established fact) |
| PhysProof/Foundations/AlgorithmicInfo/KolmogorovComplexity.lean | docstring of `K_not_computable` (:320) and the published sort `optimalCompressorIsIdeal` become revisable once c01 lands |

Optional, not on the verification list: InformationThermodynamics/CompressionFuel.lean (noise_frees_no_memory),
InformationThermodynamics/RecurrenceBoredom.lean (recurrence), about 60 lines in Validation/ParticlePhysics/BellTest.lean
(local programs). Scratch: this file; probes/merged_01_accounting_core.lean, merged_02_surprise_defs_agree.lean,
merged_03_noise_horizon_nonvacuity.lean (+ .out); design/merger_recompile/.

## 5. Permanent gaps (candor)

G1 realistic_worlds_reward_curiosity_open (S2.1). Shape: `∃ Realistic : CuriousWorld → Prop, (∃ W, Realistic W) ∧
∀ W, Realistic W → AlignedOn W.progress W.value Set.univ` (AlignedOn: Goodhart.lean:162).
CANDOR: the literal Prop is provable outright (Realistic := aligned, one-point world; the designer compiled that
closure), so a sorry here marks a published admission whose whole content is the word "realistic", not an open
theorem. Three of the four lenses that touched it advise NO new sorry (pointer to is_implies_ought_gap,
HonestGaps.lean:144, in the CommonModelCompiled.lean:475 idiom); the compiled_paper lens offers it as variant A
(Permanent 32 → 33) and calls variant B equally defensible. Merged recommendation: variant B, keep
curiosity_can_kill_the_cat; the choice is the owner's.

G2 old_compressor_on_new_history. What C(p(t), h(≤ t+1)) means is not fixed by the SICE text. Not a sorry: a
definition parameter every landed module must state (frozen two-part reading, attributed to the 2010 wording).
CANDOR: three_conventions shows 0 / regret / n*raw - prequential on one learner; every downstream theorem is
conditional on the choice, which can be disclosed but not discharged.

G3 prefix complexity and algorithmic mutual information. S3.11-3.13 in K form (K(x) + K(y) - K(x ++ y)), additive
post-processing K(g x) ≤ K(x) + c_g, and raw fallback for the reference machine itself. CANDOR: not statable
honestly today (no conditional or prefix K in tree; Mathlib's code numbering pairs with Nat.pair, costing a factor
of about 2 in bits). Build-queue items behind a prefix-code layer, NOT sorrys: the bare existentials close with
degenerate witnesses.

G4 white noise as a process. A sequence-level statement for a random infinite sequence. CANDOR: `mlrandom_false`
(MartinLofRandomness.lean:296) makes MLRandom empty and EffectiveMLRandom is degenerate, so no in-tree randomness
predicate can carry it; c02's counting form is the honest substitute. A real version needs a repaired randomness
definition (a tracked-definition change).

G5 optimality and convergence imported by the paper (Solomonoff convergence, AIXI, Gödel machine, coding theorem).
CANDOR: none is proved in tree; `solomonoff_dominance` is repackaging by its own docstring; nothing here uses them
and nothing should cite them as support.

G6 adaptive compressor dynamics. A learning rule from which `hhelp`, raw fallback and monotonicity would FOLLOW.
CANDOR: every K-side theorem treats the learner as an arbitrary sequence of decoders constrained by hypotheses, and
c10 shows that with no constraint anything is realisable. Only the Bayes learner (c05) derives its own behaviour.

G7 beyond finite model classes. Convergence of the Bayes learner's total, expectations over data, continuous
parameters. CANDOR: not proved and not to be claimed; the Laplace dark room (c11) shows the total grows like log n
for a one-parameter class; the n-step additivity budget of c08 is uncompiled.

G8 the agent's joint is the world's law. Every expectation-level statement (c07, c08, c09) is under the agent's own
joint. CANDOR: no non-degenerate Prop exists for it; a prose scope boundary, with infoGain_not_additive_pointwise as
kernel evidence that the results do not hold outcome by outcome. No sorry.

G9 physics-side conventions. `dlReal` is not a Kraft code; the 1PN perihelion formula is cited, not derived;
Newton's 0 is a named assumption; extractable work from blank memory is not derived anywhere in the tree.
CANDOR: every "bits of discovery" figure in c14 is a theorem about a convention applied to one datum.

G10 no experiment measures eq. (1). CANDOR: all fetched human studies use proxies; S6 can be registered and partly
anchored, not tested in the paper's own terms. The only in-house route is a seeded toy-compressor experiment (not designed here).

G11 shortest gap detector unknown. CANDOR: record the bracket (102 proved sufficient in tree; 30 evidence-grade;
lower bound "needs a loop" by hand only). No sorry: the natural Prop shapes are degenerate.

G12 existing permanent sorrys this paper arrives at (pointers only, never duplicated or discharged):
optimal_compressor_unrealizable (CompressionIntelligence.lean:462), loss_minimization_is_not_agency (:496),
compression_is_not_understanding (:426), language_as_compression_tool_uncompared (LanguageOfThought.lean:626),
first_person_voice_tension (ChiangTest.lean:435), a1_selfmodel_regress_unpriced_open (GaiaSimulation.lean:820),
vagueness_ontological_gap (HonestGaps.lean:238), is_implies_ought_gap (HonestGaps.lean:144).
CANDOR: c01 makes the first of these revisable (the uncomputability is now a build item, not an admission);
revising a published paper's audit is the owner's decision.

## 6. Validation anchors

In-tree Measurements reused (lines confirmed by the merger): mercury_perihelion_residual
(ClassicalAndPTATest.lean:176) with mercuryGRPrecession_matches_measured (:421); hulse_taylor_ratio
(PrecisionGRTest.lean:230) with gr_prediction_not_mem_hulse_taylor_1sigma (:407); brain_neuron_count
(CognitiveArchitectureTest.lean:543) and brain_power_W (:532); landauer_erasure_jun (LandauerTest.lean:183) with
kB_J_per_K, ln2_ub, bekensteinCoef_lb_bits_per_kg_m (Awareness/Thermo.lean:111, 120, 141); hensen2015
(BellTest.lean:231, chain :483); PhysProof's own pins (VericodingTest.lean:1487 bracket; ProofEconomyTest.lean:411, 418).

The paper's own numerals (assumptions, ℚ defs): 3x10^9 s, 10^10 neurons, 10^4 synapses, 6 bits, one half,
10^5 bits/s. Exact equality compiled three times. The validation map's reading "robust and conservative" is
corrected by the physics lens: true only if the neuron count alone is updated.

New records, ALL LITERALS SECOND-HAND AND UNVERIFIED (nobody on this pass read a version of record; no DOI was
fetched by the merger; DOIs below are as relayed by the physics_bridge slate from the citation-hygiene agent):
Itti and Baldi 2009 (Vision Research 49(10), 1295-1306; doi as relayed 10.1016/j.visres.2008.09.007), Table 1
(TV 0.25 ± 0.16 Mbyte/s, snow 4.90 ± 0.01; surprise 50.83 ± 0.43 versus 2.99 ± 0.02 wows/s) and Table 2
(surprise 0.241 ± 0.006, saliency 0.205 ± 0.006, inter-observer 0.679 ± 0.011); Kidd, Piantadosi, Aslin 2012
(doi as relayed 10.1371/journal.pone.0036399; 0.356 ± 0.084, 0.052 ± 0.026); Poli 2020, Modirshanechi 2025,
Ten 2021 at ℚ-def grade; Bartol (4.7 bits per synapse), Zheng and Meister (10^14 synapses, 10 and 10^9 bits/s,
arXiv:2408.10234v2 as relayed). Arithmetic on them is compiled (design_physics_bridge_04, _05;
design_compiled_paper_02); none may be typed into a tracked file before it is read at source.

## 7. Self-measurements

SM1 headline step census: 308 zero / 13 positive / 7 negative over 328 integer-session steps (576..913).
Source `.proof-kind-history.jsonl`; compiled in self_data_01 (reward_sign_census); RE-DERIVED by the merger.
SM2 large moves: exactly five of magnitude ≥ 8, all losses (-131, -20, -15, -14, -8; sum -188); largest gain 5.
Compiled (headline_large_moves_all_negative); RE-DERIVED by the merger; seat filter load-bearing (M4).
SM3 s911-s913: genuine 554, raw 649, axiom_discharged 74, trust_weighted 597.5 on all three rows. Read directly by the merger.
SM4 axiom-base recount 199, 200x6, 198x2, 196x2, 184x2, 183x3, 182 over 16 census commits plus the working tree:
AD HOC, UNVERIFIED, last point from an uncommitted file; reproduce with the official axiom-carrier instrument first.
SM5 two-pin sign split: 554 < 557 while 557/657 < 554/649 (two_pin_sign_split, compiled). Pin from VericodingTest.lean.
SM6 pre-registrations P1-P4 against HEAD fa82c1040 (P1 band [5, 50] positive steps in the next 50 integer-session
rows; expected to fail at the 4.0 % base rate). UNCOMPILED; worthless unless committed with the seat rule before the rows exist.
SM7 the project's own law: verdict of every finite spectrum is a predicate of three tape bytes (proved); a
30-instruction program matches the 102-instruction detector on 156 spectra and 15 tapes (evidence); counts are #eval output (c15).
SM8 this pass: 49 scoping files compile (34 designer + 12 map reader + 3 merger), exit 0, standard axioms only.
SM9 AWARENESS census of the paper (designer's grep, not re-run): A1 once (S3.2), A2 zero, A3 none explicit, A4 once (S6, S4.3).

## 8. Title options and headline candidates

Titles (slug compression-progress): (1) The Steepness of the Learning Curve, Compiled [compiled_paper's pick];
(2) Bits Saved, Compiled; (3) The First Derivative of Beauty, Compiled; (4) The Bored Observer, Compiled;
(5) Curiosity Is Regret, Compiled [merger's addition, from c04; accurate for additive codes only].

Headlines, ranked:
H1 The curiosity budget of a history is exactly its compressibility n - K, attained by the learner that refuses to learn until the last step (c02, c04).
H2 Reward paid + online coding cost saved = hindsight gain; on additive codes lifetime curiosity reward is regret against one's own final compressor, so the reward is anti-aligned with predicting well along the way (c04).
H3 "There is no general way of finding the shortest program" proved in-house (first Computable-typed statement in this tree); and the ideal time-bounded observer is eventually bored by everything while no algorithm can say when (c01, c03).
H4 The paper's two interchangeable measures differ by the length of the stored history, and S6 question 1 has a counter-model under eq. (5) (c06).
H5 Four places where the printed definitions do not fix the reward: sign of B, derivative of an integer, the old compressor on the new history, the reward inside its own history (c12).
H6 "Boring" is relative to the observer's model and is a rate, not a zero: white noise 0 versus log n; the dark room pays a Laplace learner about log n (c09, c11, c05).
H7 On one Bayes mixture the three S4 signals are totally ordered with an exact gap (c07); S2.1 is a theorem in expectation and false pointwise (c08).
H8 The S3.2 self-symbol is A1 plus one emitted symbol, strictly between the declared and the rich witness grade (c13).
H9 General relativity's discovery on Mercury is worth 15 to 16 bits at instrument resolution and at most half a bit to a coarse observer; progress and consistency are independent (c14).
H10 Self-applied: the It-from-Bit verdict is a three-byte predicate and the 102-instruction detector appears improvable to 30 (c15); every large move of the project's headline counter is a loss (c16).

Depth, stated once: c01 and c03 are textbook theorems newly formalised in-house; c05, c06, c07 are exact
identities of known type with some packaging not found in print by a limited search; c02, c04, c11 are short
consequences of one telescoping identity whose value is in the statements, tightness and refuted mutants;
c09, c10, c12 are constructions and counter-models; c13 is in-house packaging; c14 is a theorem about a convention
on one datum; c15 has an open target; c16 is arithmetic on self-data. Nothing here is a hard new theorem.
No "first Lean formalisation of compression progress" claim (Mittal and Gupta 2026 per the lit digest, unfetched).

DONE
