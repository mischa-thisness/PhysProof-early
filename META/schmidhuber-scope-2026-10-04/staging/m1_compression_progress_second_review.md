# m1 CompressionProgress -- second adversarial review (2026-10-05)

- Copied as-received file to m1_compression_progress_pre_second_review.lean

## S1. File as received (916 lines)
- Prescribed compile: rc 0, 2.3 s; only the five #check info lines; 0 errors, 0 warnings (m1_second_review_compile_received.out).
- Whole-word grep sorry|axiom|native_decide|unsafe|implemented_by|opaque|admit: no hit. No session numbers. No #print / #eval.
- Axiom replay (temporary copy, deleted): 30 #print axioms lines; 27 x [propext, Classical.choice, Quot.sound], 3 x [propext]; no sorryAx (m1_second_review_axioms.out).
- Declarations: 30 theorem, 0 lemma, 7 def. assert_no_sorry 30, assert_pure_kernel 30; the three name sets identical (diff empty).
- Collisions: git grep CompressionProgress under PhysProof/ and PhysProof.lean at HEAD and at 998a1ea5b: no hit; whole-word git grep of each of the 37 declared names under PhysProof/ at HEAD: no hit; dashboard id compression_progress: no hit. Note: HEAD b4725b17b already contains 998a1ea5b.
- Quotes re-read: sicejl txt lines 60-61, 122-123, 172-173, 175-176 exact; formal_framework.md 67-71 (in cited 65-72), 170-171, 253-255, 376 exact; principle 1 (reward signals in history) and principle 4 (RL controller) confirmed in sicejl txt lines 61-80; long version "∼" at src_arxiv 316.
- Lit FETCHED status: SICE (citation_hygiene.md 1), arXiv:0812.4360v2 (formal_framework Source 1), 2010 preprint (Source 2, FETCHED; no journal data used), IJCNN 1991 (Source 4, FETCHED, venue as printed on author copy), Mittal-Gupta (prior_art.md h part 2, FETCHED). All identifiers in the file trace to these.

## S2. First reviewer's statement changes (diff read): discountedProgress_one added; undiscounted_switch_deferral_pays restated via totalProgress; strict undiscounted conjunct added to discount_reverses_for_every_gamma; beauty_sign_full -> scaled_difference_pos_iff.
- discountedProgress_one: definitional, true, name exact, used by two proofs and one example. No defect.
- undiscounted_switch_deferral_pays: hypotheses b < a, j + 1 < n satisfiable (in-file example a=1,b=0,j=0). No defect.
- scaled_difference_pos_iff: name says no more than the statement. No defect.
- DEFECT E1 (strict conjunct, pencil first): the strengthened discount_reverses_for_every_gamma is witnessed AT HORIZON TWO for EVERY gamma < 1, not only gamma in (0,1): C s t = if s = 0 then 1 + e t else 0 with e = (1 - gamma)/2. Eager total 1 + e, lazy total 1 + 2e; discounted eager 1 + e, lazy gamma (1 + 2e); 1 + e - gamma (1 + 2e) = (2 gamma - 3)(gamma - 1)/2 > 0 for every gamma < 1 (gamma <= 0 included). So (a) the hypothesis 0 < gamma is not needed; (b) docstring/NARRATIVE "its horizon depends on gamma and is not computed" / "the horizon comes from n gamma^n -> 0" describe the proof, but read as if a gamma-dependent horizon were needed: misleading; (c) the "content" grade is inflated: the strengthened statement is a perturbation of the horizon-two tie table. To kernel-check and repair.
- E1 KERNEL-CHECKED: staging/m1_second_review_e1_check.lean.txt (renamed .txt after the run so no tool picks it up as a module): theorem E1_strict_reversal_horizon_two_every_gamma (γ < 1 only, witness n = 2, e = (1 - γ)/2) compiles rc 0, axioms [propext, Classical.choice, Quot.sound], plus an instance at γ = -1. Repair: replace the proof of discount_reverses_for_every_gamma by this witness, drop the unused 0 < γ (strengthening; public API change), regrade and reword docstring / NARRATIVE / @dashboard.
- E1 FIXED in the staged file: discount_reverses_for_every_gamma now (γ : ℝ) (h1 : γ < 1), horizon-two witness, docstring regraded "thin: an explicit two-step counter-model" and says the witness is the horizon-two tie perturbed by ε; horizon_two docstring cross-reference adjusted; NARRATIVE DISCOUNTING paragraph and @dashboard desc (3) reworded (no "horizon depends on γ"); diffRationale no longer cites tendsto_self_mul_const_pow_of_lt_one; in-file example at 1/2 updated.
- E2 (NARRATIVE "it can still pay at early steps" was prose only): FIXED by an example at γ = 3/4 (first deferral pays, via discounted_switch_deferral_iff); NARRATIVE names that instance. Also "never predict worse than the initial one" reworded to "never charge more for the next symbol than the initial one does" (what the conjunct says).
- E3 (name asserts more than statement): worse_online_earns_more concludes ≤ ("at least as much"), true with equality at D = C. Renamed worse_online_earns_no_less (all 7 occurrences: desc, NARRATIVE, module docstring, theorem, example, two guards). Public API change.
- E4 (novelty-adjacent prose): "We did not find the growing-history form in print in a limited search" replaced by "Whether the growing-history form is already in print was not settled ... Nothing is claimed for it beyond its proof." (the task forbids novelty claims; "not found" reads as one).
- E5 (grade on the scale): hasDerivAt remark docstring opened with "textbook exercise", not a grade; now "a textbook exercise; the scoping pass graded the unscaled form 'content'".
- Recompile after E1-E5: prescribed command rc 0, 0 error/warning/sorry lines (m1_second_review_compile_final.out); with -DmaxSynthPendingDepth=3 also rc 0, 0 lines (..._lakeopts.out).
- E6 (non-durable locators): NARRATIVE cited "lines 60-61 / 122-123 / 172-173 of sicejl_48_21.txt", a pdftotext file that lives only in a tmpfs session scratchpad (no copy under META/). Line numbers removed; the durable section locators (S2 principle 3, S3.3, S3.4) kept; section numbers re-verified in the text (3.3 heading line 117, 3.4 heading line 151). Quotes unchanged and exact.
- Unused import Mathlib.Analysis.SpecificLimits.Normed removed after E1 (it served only tendsto_self_mul_const_pow_of_lt_one); file compiles without it.

## S3. Final state
- Prescribed compile rc 0, 0 error / warning / sorry lines (m1_second_review_compile_final.out); with -DmaxSynthPendingDepth=3 the same (..._lakeopts.out).
- Forbidden-token whole-word grep: no hit. No #print / #eval; five #check lines in the inline-tests section, as in the template.
- Axiom replay (temporary copy, deleted): 30 module theorems, 27 x [propext, Classical.choice, Quot.sound], 3 x [propext]; plus control_no_strict_reversal_at_one (at γ = 1 the strengthened discount statement is FALSE, proved; so γ < 1 is load-bearing) with the standard three (m1_second_review_axioms_final.out).
- Counts: 30 theorem + 0 lemma; 30 assert_no_sorry; 30 assert_pure_kernel; three name sets identical. 7 defs; docstring on all 37 public declarations; 16 examples.
- Single-file gate re-runs (read-only): check-module-header.analyse -> CONFORMING, no missing sections; dashboard-yaml-lint.sh run with staging/ as cwd (scans only staging/PhysProof, writes only mktemp) -> 4/4 valid, 0 errors, 0 warnings; plg_lib.parse_lean_plg + validate_plg on PLAIN -> (True, []), confidence 72; narrative-audit claimed_counts on NARRATIVE -> no sorry/axiom count claimed, actual (0, 0). SVG parses as XML.
- Collisions: whole-word git grep of new name worse_online_earns_no_less under PhysProof/: no hit.
- Three most prominent theorems re-derived: (1) the identity: per-term difference C t t - C (t+1) (t+1) telescopes to C 0 0 - C n n; hypothesis-free; skeptic grade thin, docstring bookkeeping. (2) compare_schedules / procrastination_gap: two scalar endpoint equalities (not the conclusion) / no hypothesis; exact difference of sums. (3) discount_reverses_for_every_gamma: explicit two-step witness, γ < 1 satisfiable and load-bearing (control). None false, vacuous, conditional or rigged; nothing the c04/c12 skeptics or the critic dropped re-entered.
- Size: 898 lines, 386 non-blank non-comment lines in the main namespace block (403 as received; target 150-250). No theorem deleted: every candidate is either named by c04 skeptic / critic CP13 or carries the reading of a named one. Owner-level.
- Diff received -> final: m1_second_review_changes.diff. Final sha256 prefix ed32505f6b400da4.

## Open, owner-level (not defects of the file)
- Size above target (see S3).
- Critic CP13 and c12 skeptic G14 recommend landing the integer differentiability IFF and "deriv is identically zero"; the file has only the scaled one-direction lemma hasDerivAt_const_mul_intCast_eq_zero. Not added here (scope + size).
- NARRATIVE still cites META/schmidhuber-scope-2026-10-04/lit/formal_framework.md line numbers; META/schmidhuber-scope-2026-10-04 is untracked today, so those locators are durable only if the scope directory is committed with the module.
- discount_reverses_every_gamma_horizon_two keeps the skeptic's name: "reverses" there means the weak ordering lazy >= eager becomes lazy < eager (a tie broken); its docstring says so.
- Not registered in PhysProof.lean; no lake build; make-target detectors not run (forbidden here); left to the post-landing gate pass.
- A PostToolUse hook asked for a heartbeat via make heartbeat; not acted on (make targets forbidden in this task).
DONE
