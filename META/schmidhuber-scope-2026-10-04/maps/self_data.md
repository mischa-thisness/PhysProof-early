# Map: subsystem `self_data` — PhysProof read as a Schmidhuber agent

Scoping pass 2026-10-04, read-only. Paper: Schmidhuber, J. SICE 48(1) 21-32 (2009).
Checkpoint file: findings are appended as obtained. Paths relative to /home/mischa/projects/PhysProof.

## 1. MEASURED: the honest-count series (.proof-kind-history.jsonl)

Command: `python3 <scratchpad>/series.py` (reads every line with json.loads; computes consecutive-row
differences in FILE order; script text reproduced in section 9).

- Rows: 333. Keys on every row: axiom_discharged, date, genuine, raw, session, specified, trust_ratio, trust_weighted, vacuous.
- First row session 576 (2026-05-30), last row session 913 (2026-09-29).
- `session` is int on 329 rows and a STRING on 4 rows ('902m','903m','904m','905m' — the Mac seat).
  Integers missing in 576..913: 647, 652, 669, 689, 712, 773, 842, 907, 908 (9 gaps).
- File order is NOT date order (`dates sorted False`): e.g. row 902 is dated 2026-09-08 and the next row 902m is dated 2026-09-01.
- 332 consecutive-row transitions:

| column | first | last | min | max | zero | pos | neg | largest gain (row) | largest drop (row) | longest flat run |
|---|---|---|---|---|---|---|---|---|---|---|
| genuine | 723 | 554 | 549 | 726 | 304 | 17 | 11 | +8 (902m; tied 903m/904m/905m) | -131 (664) | 60 transitions = 61 rows, sessions 713..774 |
| raw | 811 | 649 | 644 | 814 | 305 | 16 | 11 | +13 (905m) | -135 (665) | 60 transitions, sessions 585..645 |
| trust_weighted | 757.85 | 597.5 | 586.2 | 761.3 | 301 | 20 | 11 | +12.0 (905m) | -131.0 (665) | 60 transitions, sessions 713..774 |
| specified | 20 | 21 | 20 | 21 | 331 | 1 | 0 | +1 (788) | none | 205 transitions |
| axiom_discharged | 67 | 74 | 67 | 81 | 314 | 8 | 10 | +10 (648) | -5 (905) | 119 transitions |
| vacuous | 1 | 3 | 1 | 5 | 330 | 1 | 1 | +4 (798) | -2 (840) | 215 transitions |

- genuine: sum of positive deltas +57, sum of negative deltas -226, net -169 (723 -> 554).
- All 28 nonzero genuine transitions (row: before -> after):
  613: 723->724; 635: 724->726; 648: 726->711; 649: 711->714; 650: 714->715; 651: 715->714; 653: 714->715;
  664: 715->584 (-131; provenance recount, CLAUDE.md "Done (historical): 821 — 158 excluded as stale ... recount 2026-06-16");
  677: 584->586; 711: 586->588; 713: 588->589; 775: 589->590; 781: 590->591; 798: 591->577 (-14); 799: 577->580;
  839: 580->575; 840: 575->577; 888: 577->557 (-20; six-bucket D3 reform per CLAUDE.md); 902: 557->549;
  902m: 549->557; 903: 557->549; 903m: 549->557; 904: 557->549; 904m: 549->557; 905: 557->549; 905m: 549->557;
  906: 557->549; 909: 549->554.
- TRAP in the measurement itself: the nine transitions 902..906 (four +8, five -8) are a TWO-SEAT INTERLEAVE artefact:
  Linux rows read 549, Mac ('m') rows read 557, and the file alternates them. They are not gains or losses of proofs.
  Excluding those nine: see section 1b for the exact per-seat recount (13 positive, 7 negative on the Linux seat); the largest
  genuine single-row gain that is not a seat artefact is +5 (909), then +3 (649, 799).
- raw != genuine + specified + axiom_discharged on 87 of 333 rows (difference = vacuous on the early rows; not checked on all 87).
- The -131 genuine drop (row 664) and the -135 raw drop (row 665) land on DIFFERENT rows: the columns are not
  recomputed atomically.

Reading for the paper (S2 principle 3): on the project's own headline counter, "reward = progress" would have been
zero on 304 of 332 steps and the cumulative reward over 338 sessions would be NEGATIVE (-169). Every large move is a
re-classification of already-stored work (a change of the compressor's accounting), not a new proof.

### 1b. Recomputation by seat and by date (correction to the bracketed note above)

Command: inline `python3 -` filtering rows with integer `session` (Linux seat), then a date-sorted pass.
- Linux-seat rows only (329 rows, 328 transitions): genuine zero 308, positive 13 (sum +25), negative 7 (sum -194),
  largest gain +5 (909), largest drop -131 (664).
  Nonzero list: 613 +1, 635 +2, 648 -15, 649 +3, 650 +1, 651 -1, 653 +1, 664 -131, 677 +2, 711 +2, 713 +1, 775 +1,
  781 +1, 798 -14, 799 +3, 839 -5, 840 +2, 888 -20, 902 -8, 909 +5.
- All 333 rows sorted by `date`: zero 310, positive 14, negative 8.
- So the headline numbers depend on the ordering convention; any Lean record of them must state the convention.

## 2. MEASURED: what .priority-ranking.json ranks by (S2 principle 4)

Keys printed first: top level `generated, total_scored, frontier_count, targets`; per target
`name, file, line, kind, difficulty, score, components{base, contagion_frontier, poison_penalty, sketch_progress,
triage_adjustment, cascade_estimate}, is_frontier, cascade_count, sketch_pct, triage_verdict`.
- generated 2026-09-29T10:16:44; total_scored 7; frontier_count 0.
- All 7 targets: triage_verdict FATIGUED, triage_adjustment -10, contagion_frontier 0, poison_penalty 0,
  sketch_progress 0, cascade_estimate 0. Scores 37, 36, 21, 17, 11, 7, 7. The ordering is therefore decided ENTIRELY by `base`.
- Producer: scripts/contagion-priority.py:170 `total = base + contagion_bonus + poison_penalty + sketch_bonus + triage_adj + cascade_bonus`.
- base: scripts/_persistence_score.py:91-110 `blocks*10 + persistence_boost + staleness_boost + diff_boost (+ bonuses)`,
  with persistence_boost = max(0, 5 - attempts) * 6 (line 40, 102-103), staleness = min(sessions since last attempt, 12) * 3
  (lines 41-42, 104-105), diff_boost = difficulty magnitude * 1 (line 43, 106).
- Answer to "does any term reward expected progress or novelty?":
  * NO term estimates expected proof progress, learning progress, or information gain.
  * `sketch_progress` (contagion-priority.py:134-143) rewards the LEVEL of completion (>=95% +40, >=80% +25, >=60% +10),
    not its rate of change: it is the paper's S4.1-style level signal, not the S4.2 improvement signal. Currently 0 on all 7.
  * `persistence_boost` and `staleness_boost` are count-based exploration bonuses (fewer attempts / longer neglect rank UP).
    That is closer to a visitation-count novelty bonus than to compression progress, and it has exactly the pathology the
    paper's S3.5-3.6 warn of: an unprovable (noise-like) target that never yields keeps earning staleness (capped at +36).
  * `triage_adjustment` FATIGUED -10 (contagion-priority.py:163-164) is the only term that responds to lack of progress,
    and it is a flat constant on all 7 targets, so it does not discriminate.
  * `cascade_estimate` (lines 85-98, 167-168) is expected downstream UNBLOCKING (an extrinsic-value term), 0 on all 7.
- The file's own docstring records the history: the older formula `blocks*10 - diff*3 - attempts*2 - stuck*5`
  ("diminishing returns") was replaced on 2026-06-18 because it "buried" hard targets (_persistence_score.py:8-12).
  Read against the paper: the project moved from a boredom-penalising rule to a persistence rule, i.e. AWAY from
  Schmidhuber's "bored by the apparently incompressible" (S3.6), by directive.

## 3. How earlier papers encoded self-measurements as Lean theorems with a falsifier

Scaffold:
- `structure Measurement` — PhysProof/Validation/Measurement.lean:143 (fields experimentName, source, doi, year,
  value : ℚ, uncertainty : ℚ, uncertainty_nonneg, dimension).
- `class TestablePrediction` — PhysProof/Validation/TestablePrediction.lean:134-136 (theoreticalBound : Set ℝ, measurement : Measurement);
  `TestablePrediction.isConsistent` :148; `TestablePrediction.falsify` :163.

Proof-Indigestion (PhysProof/Validation/ProofEconomyTest.lean, namespace PhysProof,
imports PhysProof.Validation.TestablePrediction, PhysProof.Foundations.ProofEconomy.Pipeline, Mathlib.Util.AssertNoSorry, PhysProof.Util.AssertPureKernel):
- four self-Measurements: physproof_verified_declarations (value 682), physproof_published_papers (13),
  physproof_external_referee_reports (0), physproof_canonicalized_results (0) — lines ~332-383; `doi := ""`, source string dated 2026-07-26.
- :388 `theorem physproof_stage_profile_monotone : (canon.value : ℝ) ≤ (referee.value : ℝ) ∧ (referee.value : ℝ) < (papers.value : ℝ) ∧ (papers.value : ℝ) < (verified.value : ℝ)`
- :411 `theorem physproof_definitive_rate_eq_zero : (ProofEconomy.taoChain 682 682 682 13 0).capacity = 0`
- :418 `theorem physproof_generation_gains_absorbed : ∀ gen' : ℝ, (ProofEconomy.taoChain gen' 682 682 13 0).capacity ≤ 0`
- :427 `theorem physproof_indigestion_falsifier : (physproof_external_referee_reports.value : ℝ) = 0 ∧ (physproof_canonicalized_results.value : ℝ) = 0`
- guards :457-466 `assert_no_sorry` / `assert_pure_kernel`. Pin convention here is a DATE (2026-07-26), not a commit.

Extractable-Fraction (PhysProof/Validation/VericodingTest.lean, namespace PhysProof,
imports PhysProof.Validation.TestablePrediction, Mathlib.Util.AssertNoSorry, PhysProof.Util.AssertPureKernel):
- pinned-commit convention: every self-datum's `source` reads "PhysProof .proof-kind-summary.json (<json key>) at commit 2a36cb2d5, 2026-09-03"
  (:1342, :1356, ...; rationale at :629 "every PhysProof number here is pinned to one commit" and :708
  "Pinned to one commit because the next `make honesty` run is the falsifier"; :1690-1695 explains `doi := ""`:
  "the datum is auditable at the pinned commit rather than at a DOI").
- Measurements physproof_done_headline (657), physproof_genuine (557), physproof_specified (21), physproof_axiom_discharged (79),
  physproof_vacuous (3), physproof_warrant_empty (13), physproof_inhabitation_only (7), physproof_permanent_sorrys (26), physproof_open_sorrys (7) — :1340-1463.
- :1469 `theorem physproof_headline_partition : physproof_genuine.value + physproof_specified.value + physproof_axiom_discharged.value = physproof_done_headline.value`
- :1480 `theorem physproof_extractable_fraction : (physproof_genuine.value / physproof_done_headline.value : ℚ) = 557 / 657`
- :1487 `theorem physproof_extractable_fraction_bracket : (84 : ℚ) / 100 < 557 / 657 ∧ (557 : ℚ) / 657 < 85 / 100`
- :1500 `def physproofSpecFailures : ℚ := 21 + 79 + 3 + 13 + 7`; :1507 `def physproofKernelAccepted : ℚ := 657 + 3 + 13 + 7`
- :1528 `theorem physproof_spec_failure_rate : physproofSpecFailures / physproofKernelAccepted = 123 / 680`
- :1697 `def physproof_spec_failures_count : Measurement` (value 123); :1712 `inductive SpecFailureExperiment : Type` (phantom label);
  :1728 `noncomputable instance : TestablePrediction SpecFailureExperiment where theoreticalBound := Set.Icc 34 340; measurement := physproof_spec_failures_count`
- :1734 `theorem spec_failure_consistent : TestablePrediction.isConsistent (alpha := SpecFailureExperiment)`
- :1752 `theorem physproof_falsifies_free_spec (T : Prop) (hT : T → physproofSpecFailures = 0) : ¬ T`
- :1767 `theorem extractable_fraction_falsifier : physproof_genuine.value < physproof_done_headline.value ∧ (15 : ℚ) / 100 < physproofSpecFailures / physproofKernelAccepted ∧ (15 : ℚ) / 100 < vericoding_weak_spec_share + vericoding_poor_translation_share`
- guards :1864-1913.
The register-sort side cites these as `selfApplied` verdicts: TaoICM.lean:321-322, TegmarkIPAM.lean:443, ChiangTest.lean:216,221,
LanguageOfThought.lean:11 ("Recorded as selfApplied but UNMEASURED ... PhysProof has never measured its own before/after").

FINDING (arithmetic, not compiled): the live profile in CLAUDE.md "Sorry Stats" and the last history row is genuine 554 of headline 649.
554/649 = 0.8536..., which is ABOVE 85/100 (0.85*649 = 551.65 < 554). The published two-sided bracket (84%, 85%) of
`physproof_extractable_fraction_bracket` — whose docstring says "a re-measurement that moves it either way is detectable" — has
been exited on the high side by re-measurement, and nothing detected it, because the theorem is about the literals 557/657 and
contains no reference to a live datum. The pinned-commit theorem is still true; its "falsifier" is prose.

## 4. MEASURED: the other three principles

Principle 1 (store everything). Commands: `ls JOURNAL | ...`, `cat JOURNAL/session-*.md | wc -c`, `git rev-list --count HEAD`, `git count-objects -vH`.
- 843 files matching JOURNAL/session-*.md, 9,310,665 bytes; heartbeats.md 2,540,949 bytes, 678 heartbeat headings (latest "Heartbeat 673");
  5,958 commits; pack 552.26 MiB; 448 .lean files under PhysProof/, 16,635,899 bytes.
- .sorry-db: 864 records (status done 824, permanent 32, open 7, orphaned 1); 837 attempt records across 205 distinct sessions
  (success 476, fail 258, partial 103). No record carries a `proved_session` / `created_session` field (0 of 864), so
  the store does NOT hold, per declaration, WHEN it was compressed. The paper's "store the entire raw history" is met by git,
  not by the instrument.
- The store has known holes: `.proof-kind-history.jsonl` starts at session 576 (no rows for 1..575) and skips 9 integers;
  proof_kind 'stale' = 158 records are "done" claims whose declarations vanished (CLAUDE.md "158 excluded as stale: 132 vanished, 23 missing-file, 3 now-axiom").

Principle 2 (compress). Journal compressibility under a FIXED general compressor (python lzma preset 6, journals in session order,
cumulative concatenation in blocks of 100; "marginal" = xz(first n) - xz(first n-100), divided by the block's raw bytes):

| block ending at | marginal ratio (given all earlier journals) | standalone ratio of the block |
|---|---|---|
| session-100 | 0.2623 | 0.2623 |
| session-200 | 0.2416 | 0.2592 |
| session-300 | 0.2656 | 0.2845 |
| session-400 | 0.2577 | 0.2806 |
| session-574 | 0.2207 | 0.2455 |
| session-674 | 0.2472 | 0.2699 |
| session-773 | 0.2670 | 0.2893 |
| session-873 | 0.2523 | 0.2766 |
| tail (to 912) | 0.2669 | not computed |

Whole corpus: 9,310,665 -> 2,366,368 bytes (0.254). Reading: no downward trend; history buys about 2-3 percentage points.
Caveats: xz is a fixed compressor, not the project's "adaptive compressor"; preset 6 has an 8 MiB dictionary and the corpus is 9.3 MB,
so the last block's conditioning is slightly truncated; this measures the PROSE record, not the mathematics. It is a baseline
for S3.4 (a non-improving compressor gives zero interestingness by eq. (1)), not a measurement of PhysProof's learning.

Principle 3 (reward = progress). Section 1. Plus `.trust-weighted.json` (keys printed: generated, raw_headline_done,
trust_weighted_done, trust_ratio, per_bucket, weights_used, unknown_axioms_for_discharge, unknown_axioms_count, methodology):
weights genuine 1.0, specified 0.3, axiom_discharged by level 1.0/1.0/0.85/0.6/0.4/0.15/0.0, vacuous 0; live 649 raw -> 597.5 weighted, ratio 0.9206.
`.proof-kind-summary.json` (keys: generated, counts, total_declarations, honest_genuine_count, headline_done, warrant_empty_excluded,
inhabitation_only_excluded, ..., methodology): counts genuine 554, specified 21, axiom_discharged 74, vacuous 3, warrant_empty 0,
inhabitation_only 7, sorry_transitive 7, stale 158, open 7, other 32; headline_done 649; generated 2026-09-29.

Principle 4 (action selection). Section 2. Plus the ranker's own scorecard, `.retrospective.json` (keys: sessions, target_accuracy,
difficulty_accuracy, updated; per session: session, timestamp, target_hit_rate, targets_predicted, targets_proved, target_hits,
emission_score, journal_score): 100 session rows, sessions 798..912; target_hit_rate is 0.0 on ALL 100; summed targets_predicted 102,
targets_proved 142, target_hits 0; `target_accuracy` and `difficulty_accuracy` are empty lists.
Either the ranker has predicted none of the last 142 recorded proofs, or the hit-matching instrument is broken (not checked which;
per project memory "a new detector's first run measures the detector", treat as instrument-suspect until a known hit is planted).

docs/STRATEGY.md:343-373 "Self-Referential Metrics" lists five: Proof Entropy (.proof-metrics-db), Spectral Gap of the Project,
Landauer Cost of `lake build`, Contagion Decay, Dashboard as Observable ("the calibration scatter plot shows whether difficulty
predictions converge to reality (the system learning to predict itself)"). None is a compression-progress or learning-rate metric;
the calibration claim is contradicted by the empty `difficulty_accuracy` list and `.calibration-delta.json` summary all zeros.
`.proof-metrics-db` is a list of 100 entries (contents not inspected).

Prior mentions: "schmidhuber" appears 2 times in heartbeats.md, in 0 journals / docs, and in exactly one Lean file
(PhysProof/Foundations/AlgorithmicInfo/AlgorithmicProbability.lean; context not read by this role).

## 5. KERNEL-CHECKED in this pass

`META/schmidhuber-scope-2026-10-04/probes/self_data_01_reward_series.lean` — compiled clean (about 2.6 s wall, no error lines,
no sorryAx) with `lake env lean -DmaxHeartbeats=500000 -DautoImplicit=false -DrelaxedAutoImplicit=false`. Needs
`set_option maxRecDepth 100000` (first run failed with "maximum recursion depth" on the 329-element literal; that failing run is
also the negative control that the `decide`s are doing work). Imports Mathlib.Tactic + PhysProof.Validation.TestablePrediction.
Contents (namespace SchmidhuberScope, all by `decide` except the last-but-one by `norm_num`):
- `def genuineSeries : List ℤ` (329 Linux-seat values, sessions 576..913), `def deltas : List ℤ → List ℤ`
- `theorem series_length : genuineSeries.length = 329`
- `theorem reward_sign_census : ((deltas genuineSeries).filter (· = 0)).length = 308 ∧ ((deltas genuineSeries).filter (0 < ·)).length = 13 ∧ ((deltas genuineSeries).filter (· < 0)).length = 7`  — axioms [propext]
- `theorem cumulative_reward : (deltas genuineSeries).sum = -169` — [propext, Classical.choice, Quot.sound]
- `theorem reward_parts : (positives).sum = 25 ∧ (negatives).sum = -194`
- `theorem reward_extremes : (∀ d ∈ deltas genuineSeries, d ≤ 5) ∧ 5 ∈ deltas genuineSeries ∧ (∀ d ∈ ..., -131 ≤ d) ∧ (-131 : ℤ) ∈ deltas genuineSeries` — [propext, Quot.sound]
- `theorem live_fraction_exits_published_bracket : ¬ ((554 : ℚ) / 649 < 85 / 100)` — [propext, Classical.choice, Quot.sound]
- `theorem telescopes : (deltas genuineSeries).sum = 554 - 723`
What this does NOT establish: that the list equals the file (transcription is by a Python generator, unverified by Lean); that
"genuine count" is a code length; anything about the Mac seat.

## 6. ASSET TABLE (reusable declarations)

All in namespace `PhysProof` unless noted; sorry/axiom status "as the file shows" = the file's own assert_no_sorry / assert_pure_kernel guards.

| # | name | file:line | signature (copied) | status | use |
|---|---|---|---|---|---|
| 1 | Measurement | Validation/Measurement.lean:143 | `structure Measurement where experimentName : String; source : String; doi : String; year : ℕ; value : ℚ; uncertainty : ℚ; uncertainty_nonneg : 0 ≤ uncertainty; dimension` | definition | record each self-datum (zero-reward count, hit rate, compressibility) |
| 2 | TestablePrediction | Validation/TestablePrediction.lean:132 | `class TestablePrediction (alpha : Type*) where theoreticalBound : Set ℝ; measurement : Measurement` | definition | one instance per S6 experiment |
| 3 | TestablePrediction.isConsistent | TestablePrediction.lean:148 | `noncomputable def TestablePrediction.isConsistent {alpha : Type*} [inst : TestablePrediction alpha] : Prop := inst.measurement.consistentWith inst.theoreticalBound` | definition | consistency goal |
| 4 | TestablePrediction.falsify | TestablePrediction.lean:163 | `theorem TestablePrediction.falsify {alpha : Type*} [inst : TestablePrediction alpha] {T : Prop} (hTheory : T → TestablePrediction.isConsistent (alpha := alpha)) (hViolation : ¬ TestablePrediction.isConsistent (alpha := alpha)) : ¬ T` | proved (mt) | generic falsifier; note it is modus tollens with a name |
| 5 | Measurement.consistentWith | Validation/Consistency.lean:113 | `noncomputable def Measurement.consistentWith (m : Measurement) (bound : Set ℝ) : Prop := m.interval ⊆ bound` | definition | |
| 6 | Measurement.consistentWith_Icc_iff | Consistency.lean:134 | `theorem Measurement.consistentWith_Icc_iff (m : Measurement) (lo hi : ℝ) : m.consistentWith (Set.Icc lo hi) ↔ lo ≤ (m.value : ℝ) - m.uncertainty ∧ (m.value : ℝ) + m.uncertainty ≤ hi` | proved | workhorse for band predictions |
| 7 | physproof_verified_declarations / _published_papers / _external_referee_reports / _canonicalized_results | Validation/ProofEconomyTest.lean:332-383 | `def ... : Measurement` values 682 / 13 / 0 / 0 | definitions, date-pinned 2026-07-26 | template for date-pinned self-data; the external-reward channel (S4.5) is 0 |
| 8 | physproof_stage_profile_monotone | ProofEconomyTest.lean:388 | see section 3 | no-sorry, pure-kernel guarded | |
| 9 | physproof_definitive_rate_eq_zero | ProofEconomyTest.lean:411 | `theorem physproof_definitive_rate_eq_zero : (ProofEconomy.taoChain 682 682 682 13 0).capacity = 0` | no-sorry, pure-kernel guarded | precedent: an unflattering zero as a theorem; external reward = 0 |
| 10 | physproof_generation_gains_absorbed | ProofEconomyTest.lean:418 | `∀ gen' : ℝ, (ProofEconomy.taoChain gen' 682 682 13 0).capacity ≤ 0` | no-sorry guarded | "intrinsic reward does not become external reward" (contra S4.5) at this profile |
| 11 | physproof_indigestion_falsifier | ProofEconomyTest.lean:427 | section 3 | no-sorry, pure-kernel guarded | falsifier idiom (conjunction that a re-recording breaks) |
| 12 | ProofEconomy.taoChain | Foundations/ProofEconomy/Pipeline.lean:402 | `noncomputable def taoChain (gen ver expo pub canon : ℝ) : Net` | definition | |
| 13 | ProofEconomy.Net.capacity | Pipeline.lean:193 | `noncomputable def Net.capacity : Net → ℝ` (stage c ↦ c; series ↦ min; parallel ↦ +) | definition | |
| 14 | ProofEconomy.taoChain_capacity | Pipeline.lean:426 | `theorem taoChain_capacity (gen ver expo pub canon : ℝ) : (taoChain gen ver expo pub canon).capacity = min gen (min ver (min expo (min pub canon)))` | `rfl` | |
| 15 | ProofEconomy.taoChain_le_canonicalization | Pipeline.lean:437 | `theorem taoChain_le_canonicalization (gen ver expo pub canon : ℝ) : (taoChain gen ver expo pub canon).capacity ≤ canon` | proved | |
| 16 | physproof_genuine / physproof_done_headline (+7 sibling buckets) | Validation/VericodingTest.lean:1340-1463 | `def ... : Measurement`, values 557 / 657 / 21 / 79 / 3 / 13 / 7 / 26 / 7 | definitions, commit-pinned 2a36cb2d5 | the t = 2026-09-03 sample of the series; a second pinned sample gives a DIFFERENCE |
| 17 | physproof_headline_partition | VericodingTest.lean:1469 | section 3 | no-sorry guarded | |
| 18 | physproof_extractable_fraction | VericodingTest.lean:1480 | `(physproof_genuine.value / physproof_done_headline.value : ℚ) = 557 / 657` | no-sorry, pure-kernel guarded | B(D|O,t) analogue at one t |
| 19 | physproof_extractable_fraction_bracket | VericodingTest.lean:1487 | `(84 : ℚ) / 100 < 557 / 657 ∧ (557 : ℚ) / 657 < 85 / 100` | guarded | TRAP: literals only; live value has exited it |
| 20 | physproofSpecFailures / physproofKernelAccepted | VericodingTest.lean:1500 / 1507 | `def physproofSpecFailures : ℚ := 21 + 79 + 3 + 13 + 7`; `def physproofKernelAccepted : ℚ := 657 + 3 + 13 + 7` | definitions | |
| 21 | physproof_spec_failure_rate | VericodingTest.lean:1528 | `physproofSpecFailures / physproofKernelAccepted = 123 / 680` | guarded | |
| 22 | SpecFailureExperiment + instance | VericodingTest.lean:1712, 1728 | `inductive SpecFailureExperiment : Type`; `noncomputable instance : TestablePrediction SpecFailureExperiment where theoreticalBound := Set.Icc 34 340; measurement := physproof_spec_failures_count` | definitions | two-sided-band template |
| 23 | spec_failure_consistent | VericodingTest.lean:1734 | `theorem spec_failure_consistent : TestablePrediction.isConsistent (alpha := SpecFailureExperiment)` | guarded | |
| 24 | physproof_falsifies_free_spec | VericodingTest.lean:1752 | `theorem physproof_falsifies_free_spec (T : Prop) (hT : T → physproofSpecFailures = 0) : ¬ T` | guarded | Popper-form template: "any theory implying X = 0 is refuted by the count" |
| 25 | extractable_fraction_falsifier | VericodingTest.lean:1767 | section 3 | guarded | conjunction-falsifier template |
| 26 | HonestlyClassifies / EmpiricallyAnchored | Foundations/Awareness/Core.lean:209 / 233 | `def HonestlyClassifies : Prop := ∃ d : List S.A.sym, S.classifier.classify d = ProofKind.genuine`; `def EmpiricallyAnchored (ε : ℝ) : Prop := ∀ e ∈ S.benchmark.experiments, |e.predicted - e.measured| ≤ ε * e.errorBound` (section variable S : PhysicalAwareSystem) | definitions, zero sorry/axiom per CLAUDE.md | A3 is the "compressor" (classifier) and A4 the external coupling; neither has a time index |
| 27 | classifyTaoClaim / classifyTegmarkClaim `.selfApplied` verdict | Foundations/Metatheory/TaoICM.lean:301,321-322; TegmarkIPAM.lean:414,443 | `| selfApplied` constructor; e.g. TegmarkIPAM.lean:614 `classifyTegmarkClaim .extractableFractionRisesWithIntelligence = .selfApplied := rfl` | rfl exhibits | register-sort verdict to reuse for the Schmidhuber paper's self-applied rows |
| 28 | cumulative_progress_eq_prequential_sub_hindsight | META/.../probes/instrument_00_telescoping.lean | `(C : ℕ → ℕ → ℝ) (n : ℕ) : ∑ t ∈ range n, (C t (t + 1) - C (t + 1) (t + 1)) = ∑ t ∈ range n, (C t (t + 1) - C t t) + C 0 0 - C n n` | kernel-checked scratch (established inline) | the accounting identity the self-data would instantiate |
| 29 | SchmidhuberScope.reward_sign_census (+5 siblings) | META/.../probes/self_data_01_reward_series.lean | section 5 | kernel-checked scratch, this pass | drop-in body for a Validation/ module |

Data assets (not Lean): .proof-kind-history.jsonl (333 rows), .proof-kind-summary.json, .trust-weighted.json, .sorry-db (attempt_history),
.retrospective.json (target_hit_rate), .priority-ranking.json, scripts/_persistence_score.py, scripts/contagion-priority.py, JOURNAL/session-*.md, heartbeats.md.

## 7. TRAPS

1. `physproof_definitive_rate_eq_zero` (ProofEconomyTest.lean:411) is stated on the LITERALS 682/13/0, not on the Measurement records;
   the records and the theorem can drift apart with no build failure. Same for `physproof_extractable_fraction_bracket` (:1487).
   A "falsifier" of this shape fires only if a human re-types the number. The 554/649 exit of the (84%, 85%) bracket is the live proof of that.
2. The genuine count is NOT a code length and its delta is NOT compression progress. 5 of the 7 negative Linux-seat deltas are
   re-classifications by a better classifier (664 provenance recount, 798, 839, 888 six-bucket reform, 902). In Schmidhuber's terms those
   sessions were the largest COMPRESSOR IMPROVEMENTS (the self-model got more accurate) and the counter scored them as the largest LOSSES.
   A theorem that reads "reward = genuine delta" would therefore have the sign backwards on exactly the events the paper calls discoveries.
3. Two-seat interleave: rows 902..906 alternate 549 / 557. Any statistic over consecutive rows must fix a seat or a sort key; file order is not date order.
4. Columns are not atomic per row (genuine drops at 664, raw at 665); `raw = genuine + specified + axiom_discharged` fails on 87 rows.
5. `session` is int or str in the same column; missing integers; series starts at 576. "Per-session" means "per recorded row".
6. `.retrospective.json` target_hit_rate = 0.0 on 100 of 100 rows: instrument-suspect (unvalidated control). Do not publish as a ranker verdict before planting a known hit.
7. `TestablePrediction.falsify` is `mt`. A self-measurement with `uncertainty := 0` and a band chosen after seeing the value is consistent by construction;
   the band must be pre-registered (the s736 attempt_history entry "PRE-REGISTERED before dispatch" is the in-house precedent).
8. A zero-uncertainty self-count with `doi := ""` trips the unfalsifiable-prediction scanner's `uncited-measurement` note (VericodingTest.lean:1690-1695 documents this as accepted cost).
9. `decide` on a 329-element list needs `maxRecDepth` raised; in a real module that option should be scoped to the theorem.
10. Established inline, repeated because it bites here: any "white noise is boring" statement phrased with `MLRandom` is vacuous (mlrandom_false).
11. The ranker's `sketch_progress` NAME says progress; the code rewards a completion LEVEL (contagion-priority.py:134-143).
12. Fixed-compressor journal ratios measure prose redundancy. Presenting them as "PhysProof's compression progress" would be a category error; they are the control arm.

## 8. GAPS (what is missing, rough Lean cost)

- G1. No time-indexed self-measurement type. Every existing self-datum is one sample. Needed: `structure SelfSeries` (seat, sort key, commit range,
  `values : List ℤ`) + `deltas` + census lemmas. About 80-120 lines; section 5 is most of it.
- G2. No pair-of-pinned-commits idiom. Needed: two Measurements at two commits and a theorem about their difference (reward between pins). About 40 lines on top of asset 16.
- G3. No instrument that emits per-declaration proved-session, so "bits saved by theorem X replacing instances Y" cannot be measured from .sorry-db.
  Script work, not Lean (git log -S or the provenance census); not estimated here.
- G4. No definition of the project's code length C s t. Candidates: (a) bytes of xz(source at commit t) — fixed compressor, gives S3.4 = 0 by construction;
  (b) statement-count vs proof-bytes ratio; (c) honest-count classifier version s applied to tree t — this one IS two-indexed and makes the
  telescoping identity (asset 28) non-trivial: C s t = non-genuine count of tree t under classifier version s. Requires re-running old classifier
  versions on current tree and vice versa (scripts are in git history). Lean side about 60 lines once numbers exist; script side not estimated.
- G5. Ranker has no progress term; nothing to formalize on principle 4 beyond a NEGATIVE result ("the scoring function is independent of every
  history-difference variable"). That can be a Lean statement over a transcription of the scoring formula: about 60-100 lines, moderately contrived.
- G6. Hit-rate instrument unvalidated (trap 6). Script-side control, a few lines.

## 9. HOOKS (theorem ideas, with the paper section compiled)

H1 (S2 principle 3, S6 experiment "does the intrinsic reward vanish as predictions do not improve any more?").
   `physproof_reward_sign_census`: over 328 Linux-seat steps, 308 zero / 13 positive / 7 negative, sum -169. KERNEL-CHECKED as scratch (section 5).
   Verdict it supports in a register-sort: selfApplied, unflattering.
H2 (S3.7 discovery = large compressor improvement; S4.1 vs S4.2). `largest_moves_are_reclassifications`: the five largest |delta| rows
   (664, 888, 648, 798, 902 — sizes 131, 20, 15, 14, 8) are all negative. Kernel-checkable from the same list (uncompiled in this exact form;
   the extremes theorem is compiled). The prose claim that each is a classifier change needs a per-row citation (664 and 888 are cited in CLAUDE.md; 648, 798, 902 not checked).
H3 (S2 principle 3 done right). Instantiate asset 28 at C s t := non-genuine count of tree t under classifier version s (gap G4):
   "total self-model progress = prequential mis-classification - hindsight mis-classification". UNCOMPILED, data does not exist yet.
H4 (S3.5-3.6, S2 principle 4). `ranker_is_progress_blind`: transcribe `persistence_base` + `score_target` as a Lean function of
   (blocks, attempts, staleness, difficulty, sketch level, verdict, cascade) and prove that two histories with the same current values and
   different improvement histories get the same score; corollary: a target that never yields is weakly preferred as it ages (staleness monotone up to cap 12).
   UNCOMPILED. Honest label: a theorem about a transcription of a Python formula.
H5 (S4.5 intrinsic reward speeds external reward). Reuse asset 10 verbatim: at the measured profile no generation gain changes external capacity. Already proved in-tree; only a register row is new.
H6 (S3.3-3.4, eq. (1)). Two-pin interestingness: with pins 2a36cb2d5 (557/657) and a new pin (554/649 at fa82c1040, if the owner pins it),
   state the fraction rose (557/657 < 554/649, uncompiled; arithmetic: 0.8478 vs 0.8536) while the genuine count FELL by 3 — B improved, the counter dropped.
   Shows in one line why eq. (1) must be about the ratio/code length and not the headline.
H7 (S2 principle 1). `store_everything_has_holes`: 9 missing session integers + series origin 576 + 158 stale records, as Measurements. Cheap, unflattering, falsifiable by backfill.

## 10. THREE PROPOSED SELF-MEASUREMENTS THAT WOULD BE UNFLATTERING IF THEY CAME OUT BADLY

M1. Reward sparsity and sign. Datum: fraction of recorded steps with zero genuine delta, and the cumulative delta, at a pinned commit, seat and ordering stated.
    Already measured: 308/328 = 93.9% zero, cumulative -169 (Linux seat). Pre-registered prediction to record: "over the next 50 Linux-seat rows after the pin,
    at least 10% of steps have positive genuine delta" (so far: 13/328 = 4.0%). Falsifier: the next 50 rows; a TestablePrediction with band [5, 50] on the positive-step count,
    pinned to fa82c1040, which a re-measurement below 5 breaks. It can also fail the flattering way only by real proofs landing.
M2. Ranker hit rate. Datum: of declarations that entered `genuine` in sessions N..N+k, the fraction that were in the ranker's top-3 at the session start.
    Currently recorded as 0 of 142 (instrument-suspect). Step 0: plant a known hit and confirm the matcher reports it (control). Prediction: hit rate > 0 once the matcher is validated.
    Falsifier: a validated matcher still reporting 0 — which would say principle 4 is not what selects the project's actions (the journal's "Next Priority" prose is).
M3. Self-model compression progress (the real eq. (1)). Datum: for classifier versions s1 < s2 (e.g. pre-s888 five-bucket vs post-s888 six-bucket) and one fixed tree t,
    the non-genuine counts C s1 t and C s2 t; reward = C s1 t - C s2 t under the convention that a classifier which finds MORE spec failures has the shorter (truer) description of the corpus,
    or the opposite sign under the headline convention — the two conventions must both be stated, and the paper's claim picks one.
    Prediction: each classifier upgrade found failures the previous one missed on the SAME tree (reward > 0 under the truth convention at every upgrade).
    Falsifier: an upgrade whose replay on the old tree changes nothing (then the -131 / -20 drops were tree changes, not learning) or re-promotes items.
    Unflattering branch: the project's largest "learning" events would be reclassified as bookkeeping.

## 11. Script used for section 1 (verbatim logic)

rows = [json.loads(l) for l in open('.proof-kind-history.jsonl') if l.strip()]; for each column v: d = [b - a for consecutive rows];
zero/pos/neg = counts of d == 0 / > 0 / < 0; max gain / drop = max / min of d (first row attaining it under Python max/min with key on the delta);
longest flat = longest run of consecutive zero deltas. Linux seat = rows with isinstance(session, int). Date-sorted = sorted by the `date` string.

DONE
