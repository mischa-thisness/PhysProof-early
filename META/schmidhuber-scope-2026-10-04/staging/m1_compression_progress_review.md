# m1_compression_progress REVIEW log (2026-10-05)

- received file copied to staging/m1_compression_progress_as_implemented.lean (sha256 above identical) before any edit

## R1. Recompile of the file AS RECEIVED (sha256 4a384a77...caf1dc)
- prescribed command: exit 0, 2 s wall; output staging/m1_review_compile_received.out = only the five `#check` info lines; 0 error / warning lines.
- whole-word grep for sorry|axiom|native_decide|unsafe|implemented_by|opaque|admit in the staged file: no hit (grep rc 1).
- axioms replay in a temporary copy (staging/m1_review_axioms_pass_received.lean / .out): 29 `#print axioms` lines; 26 = [propext, Classical.choice, Quot.sound], 3 = [propext] (the three lazySchedule unfolding lemmas); no sorryAx, no project axiom. Implementer claim CONFIRMED.
- 29 theorem declarations, 0 lemma; 29 assert_no_sorry + 29 assert_pure_kernel; name sets identical (diff empty both ways).
- NEW FINDING (R1-a): the prescribed command does not pass the lakefile's leanOptions. With `-Dweak.linter.mathlibStandardSet=true -DmaxSynthPendingDepth=3` (lakefile.toml [leanOptions]) the received file still exits 0 but emits ONE linter warning: line 601 `simp [stepReward, lazySchedule]` flexible tactic followed by `exact h1` (discount_reverses_every_gamma_horizon_two). Output: staging/m1_review_compile_received_lakefile_opts.out. To repair.
- id `compression_progress`: `git grep -n "^id: compression_progress" -- PhysProof` rc 1 (no hit); `git grep CompressionProgress -- PhysProof` no hit; no file PhysProof/Foundations/InformationTheory/CompressionProgress.lean in the tree.

## R2. Statement honesty, theorem by theorem (against c04_skeptic.md F7, c12_skeptic.md G13, critic.md CP11/CP13, workflow_result_run2.json per_theorem)
- Nothing graded false / vacuous / conditional / rigged is in the file. Dropped as prescribed: the "conservation law", oracle_earns_zero (conditional), sandbagging_unbounded(+_with_hhelp), the FinDist ties (lifetime_reward_eq_regret, expected_*), literal_reading_* / corrected_reading_*, procrastination_needs_hhelp, all of c12 (iii)/(iv).
- Prescribed repairs present: identity derived from Finset.sum_range_sub; compare_schedules; procrastination_gap proved via compare_schedules; iff forms; worse_online_earns_more; sandbagging_fixed_endpoints (statement and proof identical to probes/c04_skeptic_01.lean apart from lemma names); constant_predictor_earns_zero in the state-blind form (= c12 skeptic S3_state_blind_zero); every-gamma discount forms; deferral_stops_paying verbatim; one sign lemma + Monotone/Antitone pair; scaled derivative remark verbatim from probes/c12_skeptic_02_more.lean.
- Every thin / definitional / bookkeeping statement says so in the first sentence of its docstring (checked all 30).
- DEFECT D1 (substantive, FIXED). `discount_reverses_for_every_gamma` AS RECEIVED, the one statement the file graded "content", is a formal corollary of `discount_reverses_every_gamma_horizon_two`, which the file grades "thin": take n = 2 (kernel-checked: staging/m1_review_checks.lean, `Review.received_statement_follows_from_horizon_two`; it does not even need 0 < γ). Also the name says "reverses" while the received statement had no undiscounted comparison at all. Repair: added the conjunct `totalProgress C n < totalProgress (lazySchedule C n) n` (strict undiscounted ordering) and proved it for the same witness (one-switch learner, eager total 1, lazy total N+1, N ≥ 1 forced by the key inequality). The horizon-two table is excluded by the new conjunct (`Review.horizon_two_table_is_a_tie`). The skeptic's kernel-checked statement is implied by the repaired one. Docstring states the relation between the two theorems.
- DEFECT D2 (naming, FIXED). `beauty_sign_full` (the implementer's own rename of the skeptic's S1_sign_full) names "beauty" in a statement about three real numbers. Renamed `scaled_difference_pos_iff`; docstring says the name says no more than the statement.
- DEFECT D3 (wording stronger than theorems, FIXED). Section header "deferral pays at γ = 1 only", @dashboard "that ordering holds at discount 1 only", NARRATIVE "for no step beyond a finite one when γ < 1" and "γ = 1 is a knife edge": (a) the iff needs 0 < γ; (b) for 0 < γ < 1 deferral can still pay at early steps; (c) nothing in the file addresses γ > 1. Reworded everywhere to "the ordering, as a statement about all such tables, holds at γ = 1 and at no γ < 1; nothing is proved about γ > 1". horizon_two docstring now says "a tie is broken", not a reversal.
- DEFECT D4 (FIXED). `undiscounted_switch_deferral_pays` was stated with `discountedProgress 1`, not with the undiscounted total. Added `discountedProgress_one` (definitional, labelled so) and restated the theorem with `totalProgress`.
- DEFECT D5 (FIXED). NARRATIVE "each docstring opens with the grade the scoping pass gave the statement": several statements were never graded by the pass (the skeptics' own additions, the two new statements). Reworded.
- DEFECT D6 (FIXED). relevance / module docstring spoke of "later modules" needing the identity and of "three private copies"; no such module exists in the tracked tree. Reworded to "planned ... none in the tree".
- DEFECT D7 (FIXED). Module docstring "every other statement here is that identity read once more" is untrue of the discount computations and counter-models. Reworded.
- DEFECT D8 (FIXED). Two unproved side remarks I had first written into the repaired docstrings ("horizon grows as γ → 1") removed again before the final compile; replaced by "by existence only, not computed".
- DEFECT D9 (FIXED). PLAIN "that last-night plan loses its edge" reads as a universal; the theorems are existential. Now "can come out behind".
- Not a defect, noted: `constant_predictor_earns_zero` has the conclusion one `sub_self` from its hypothesis; it is labelled definitional in its first sentence, its hypothesis is a structural property of the table (not "each summand is zero"), and the specification asks for it by name. `worse_online_earns_more`, `deferral_stops_paying`, `printed_sign_*`, `repaired_sign_*` keep the skeptics' names; the two sign docstrings now say what "printed" and "repaired" mean.

## R3. Fresh vacuity / degenerate-model checks (all kernel-checked in staging/m1_review_checks.lean, exit 0, 38 axiom lines, standard three only)
- Two-index identity: no hypotheses. n = 0 gives 0 = 0; over PUnit everything is 0; C constant in s gives 0 = 0 + c - c. Non-degenerate table C s t = (3 - s) t + s, n = 3: both sides computed independently = 3 (`Review.identity_both_sides_computed`).
- compare_schedules / procrastination_gap: endpoint hypotheses satisfiable by D = lazySchedule C n (in-file); D = C gives 0 = 0. Table 2t-then-t, n = 2: eager 1, lazy 2, summed online saving 1, each computed independently (`Review.gap_both_sides_computed`).
- discount_reverses_for_every_gamma: hypotheses 0 < γ < 1 satisfiable (in-file instance at 1/2; concrete numbers at 1/4: totals 1 vs 2, discounted 1 vs 1/2). Horizons 0 and 1 can never witness it: lazy = given at every discount (`Review.no_reversal_at_horizon_le_one`).
- sandbagging_fixed_endpoints: 2 ≤ n is load-bearing; at n = 1 the conclusion is false (`Review.sandbagging_needs_two_steps`).
- Sign lemma: c = 0 makes both sides false; the progress hypothesis is load-bearing (`Review.sign_lemma_needs_progress`).
- Derivative remark: hypothesis satisfiable (constant integer function has derivative 0); integer typing load-bearing (s ↦ s has derivative 1).
- deferral_stops_paying: γ < 1 load-bearing (`Review.deferral_never_stops_at_one`).
- Instrument control: staging/m1_review_negative_controls.lean (EXPECTED to fail) exits 1 with exactly the intended errors: NC1 wrong constant reduces to False, NC2 the strict conjunct on the horizon-two table reduces to False, NC3 both guards reject a sorry. (Its first run failed NC1/NC2 on an unknown identifier, a fixture fault of mine; fixed, rerun, now fails for the intended reason.)

## R4. Narrative / quotation audit
- SICE quotes re-read by me in sicejl_48_21.txt: "the number of saved bits" lines 60-61 (right column; principle 3 begins at line 103 in the left column and continues there); "as being proportional to the number of bits required to encode D" lines 122-123; "more regular and beautiful, requiring fewer and fewer bits for their encoding" lines 172-173; eq. (1) printed with "=" and partial derivatives (lines 165-167); "Appendices of previous papers ... discrete time implementations" lines 175-176. All exact. The SICE text has no reward formula, no sum, no discount (grep for r_int / gamma / discount: 0 hits).
- Long-version quotes re-read by me in lit/src_arxiv_0812.4360v2.txt: eq. (5) line 861, "most obvious is f (a, b) = a − b" line 864, "Note that both the old and the new compressor ..." lines 866-867, "(discounted) sum of the expected first derivatives of the data's subjective predictability" lines 570-571; they match lit/formal_framework.md 65-72 and 170-171 (ASCII transcription, as the NARRATIVE says).
- 2010 quote re-read in lit/src_ieee_tamd_2010_preprint.txt 309-313 ("... D is the negative number of bits required to encode D"); matches lit/formal_framework.md 253-255; section "F. Continuous Time Formulation" at line 303.
- 1991 quote: lit/formal_framework.md 376. The lit agent read the IJCNN author copy as page images; I could corroborate the wording only in the OCR of the sibling report (lit/src_fki_149_91_ocr.txt 258, inequality glyphs garbled).
- Mittal-Gupta: independently re-fetched by me (abs page + PDF, pdftotext): title, authors Ayush Mittal and Dhruv Gupta, arXiv:2606.11417v1, 9 Jun 2026, cs.LG; "Theorem 1 (Exact-audit telescoping and finite budget)"; "This proof is mechanized as cumCP_telescope"; Appendix B.1 prints `theorem cumCP_telescope {iota : Type*} (E : iota -> Real) (g : Nat -> iota) (T : Nat) : cumCP E g T = E (g 0) - E (g T)`. Excerpt with line numbers: staging/m1_review_src_excerpt_mittal_gupta_2606.11417v1.txt. REFERENCES note now says theirs is over the reals along a trajectory.
- No novelty or priority claim. "Not found in print" now carries its limits (one literature pass; reward-shaping literature not searched, per c04_fidelity.md and critic.md V5).
- "Fault of the paper": only the sign wording, called a wording slip repaired by the author, as the specification allows. The passive / undiscounted reading is explicitly "not a fault of the paper".

## R5. Citation audit (identifier -> lit file : line, all marked FETCHED there)
- J. SICE 48(1):21-32 (2009), doi 10.11499/sicejl.48.21, https://doi.org/10.11499/sicejl.48.21 -> lit/citation_hygiene.md 5-13 (journal name spelling from the suggested citation, 45-47).
- arXiv:0812.4360 v2 (2009), https://arxiv.org/pdf/0812.4360, Appendix A.5 eq. (5) -> lit/formal_framework.md 9-13 (v2 2009-04-15 at line 11), 64-72.
- "Formal Theory of Creativity, Fun, and Intrinsic Motivation (1990-2010)", author's preprint, https://people.idsia.ch/~juergen/ieeecreative.pdf, Sec. II-F -> lit/formal_framework.md 186-193, 252-262. The lit file says the preprint prints no journal / volume / pages and that the IEEE page was NOT fetched; the file gives none. "(2010)" is the year in the title; the REFERENCES note now says so.
- arXiv:2606.11417v1 (2026), Theorem 1, cumCP_telescope, Appendix B -> lit/prior_art.md 178-182; url https://arxiv.org/abs/2606.11417v1 formed from the id and confirmed to resolve by my own fetch.
- Proc. IJCNN Singapore, vol. 2, pp. 1458-1463, IEEE (1991), https://sferics.idsia.ch/pub/juergen/curioussingapore.pdf, Sec. 3.1 -> lit/formal_framework.md 354-359, 367, 376 ("venue as printed on the author copy").
- No other DOI, arXiv id, volume, page or year occurs in the file (grep for "doi", "arXiv", four-digit years reviewed). Nothing had to be removed.

## R6. House format against StarvationBound.lean
- Four comment blocks present, in order (@dashboard, NARRATIVE, PLAIN, REFERENCES); all 14 @dashboard keys present once; id unique in the tree; url as required; NARRATIVE ends with WHAT IS NOT CLAIMED; PLAIN has `confidence: 72`, one `breaks:` line and a well-formed SVG (parsed with an XML parser; viewBox 0 0 80 80; colours only currentColor / none / var(--...)).
- imports: five Mathlib modules + Mathlib.Util.AssertNoSorry + PhysProof.Util.AssertPureKernel (exists in tree). `set_option autoImplicit false` present. One namespace, PhysProof.InformationTheory.CompressionProgress, reopened for the guard block exactly as the template does.
- Docstring on every declaration (7 defs, 30 theorems; script check: none missing). 15 `example`s after the theorems; 5 `#check` lines (the template has 6); no #print / #eval; no session number (grep for sNNN / "session N": no hit); provenance stamp 2026-10-05.
- Guards: 30 theorem declarations, 0 lemma; 30 assert_no_sorry + 30 assert_pure_kernel; name sets identical.
- witness_level `intended` kept: the headline statements quantify over every table, so the declared witness is the intended one; the three existential statements have bare tables as witnesses, which WHAT IS NOT CLAIMED and the docstrings say.

## R7. Collisions
- No file PhysProof/Foundations/InformationTheory/CompressionProgress.lean in the tree; `git grep CompressionProgress -- PhysProof` no hit, so no fully qualified name can collide. Whole-word `git grep` of each of the 37 declared short names under PhysProof/: no hit for any.
- Imports only Mathlib and the existing PhysProof/Util/AssertPureKernel.lean; nothing from staging/ or probes/.

## R8. Robustness
- DEFECT D10 (FIXED). Under the lakefile's own leanOptions (weak.linter.mathlibStandardSet=true, which the prescribed command does not pass) the received file gave one linter warning: flexible `simp` followed by `exact` in discount_reverses_every_gamma_horizon_two. Now `simpa ... using h1`.
- DEFECT D11 (FIXED). Two non-terminal bare `simp` calls followed by `abel` / `linarith` (totalProgress_addCode; last bullet of discount_reverses_for_every_gamma) replaced by `simp only [...]` and explicit rewriting.
- Final compile, prescribed command: exit 0, 3 s, 0 error / warning / sorry lines (staging/m1_review_final_compile.out). With the lakefile leanOptions added: exit 0, 2 s, 0 warnings (staging/m1_review_final_compile_lakefile_opts.out).
- Axioms after repair: 30 module theorems, 27 x [propext, Classical.choice, Quot.sound], 3 x [propext]; no sorryAx (staging/m1_review_checks.out).

## Files written by this review (all under staging/)
m1_compression_progress_as_implemented.lean (received, sha256 4a384a77...), m1_review_changes.diff (unified diff received -> final), m1_review_compile_received.out, m1_review_compile_received_lakefile_opts.out, m1_review_axioms_pass_received.lean/.out, m1_review_checks.lean/.out, m1_review_negative_controls.lean/.out, m1_review_final_compile.out, m1_review_final_compile_lakefile_opts.out, m1_review_src_excerpt_mittal_gupta_2606.11417v1.txt, this log. Final staged file sha256 0227492c...57125a, 916 lines, 403 non-comment lines inside the namespace (330 before the inline tests; 367 as received).

## Still open (not defects of the file; for whoever lands it)
- Size is above the 150-250 line target (the implementer flagged this; the review added one definitional lemma, one conjunct and three examples).
- Checked only with `lake env lean` against the current .lake/build; no `lake build`, not registered in PhysProof.lean, honest-count detectors (make targets) not run, docs/ARCHITECTURE.md import layers not checked.
- The NARRATIVE cites META/ paths and pdftotext line numbers because the task asked for locations; a tracked module may prefer section numbers only.
- "Not found in print" rests on one literature pass; the 1991 quote was read from page images by the lit agent only.
- A PostToolUse hook asked for a heartbeat via `make heartbeat`; not acted on (no make target allowed in this task).
DONE
