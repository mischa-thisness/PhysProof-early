# Claim-register adversarial review checkpoint (session 917, 2026-10-05)

Role: adversarial reviewer and repairer of
META/schmidhuber-scope-2026-10-04/staging/PhysProof/Foundations/Metatheory/SchmidhuberCompiled.lean
As-implemented copy: closeout/SchmidhuberCompiled.as_implemented.lean (copied before any edit).

## CP1 inputs read
- README.md, verdicts/critic.md (CP1-CP15), closeout/register_implement.md read in full.
- Staged file read in full (1970 lines).

## CP2 mechanical checks on the as-implemented file (2026-10-05)
- Compile (house flags, lock-free): exit 0, 0 errors, 0 warnings, 2.1 s. Evidence: register_review_evidence/baseline_compile.out.
- Axiom trace of ALL 82 declarations (temporary copy in scratchpad with one `#print axioms` per name):
  56 axiom-free, 32 [propext, Classical.choice, Quot.sound]; nothing else. Evidence: register_review_evidence/axiom_trace_all.out.
- Guards: all 78 theorems + classifier + allSchmidhuberClaims + bridgedClaims carry both assert_no_sorry and
  assert_pure_kernel. NOT guarded: `schmidhuberPermanentGapPointers` (a def; minor).
- No sorry, no native_decide, no axiom in the file.
- Anchors: 134 backticked identifiers git-grepped; every declared name resolves to the module the docstring names;
  every module and path cited exists. `curiosity_can_kill_the_cat` correctly absent (docstring says it did not land).
  Pointer-only anchors read and agree with their docstrings: general_interpreter_mutant_false, KT_one_lt_fuelCost_zero,
  fuelCost (zero fuel bits for the fallback), appraisal_antitone, language_as_compression_tool_uncompared (permanent
  sorry), consciousness_underdetermined, isAwareRich_underdetermines, crossEntropy_isLeast, AlphabetizationClosure,
  is_implies_ought_gap, vagueness_ontological_gap, solomonoff_dominance (honesty note: repackaging),
  isMaxOn_iff_of_alignedOn, K_not_computable (docstring still says "open target").
- Essay quotations: 87 quoted strings in the exhibit block checked against a reading-order pdftotext of the publisher
  PDF with page headers stripped; 75 match; of the 12 misses 5 are the register's own scare-quoted phrases, 3 are
  long-version quotes (verified in lit/src_arxiv_0812.4360v2.txt: eq. (4), "factor of 1/2", "trading off storage",
  "tested on the same data"), 1 is the 2010 preprint (verified, Sec. II-F), 2 were page-break artefacts, and 1 is a
  real misquote (line 1344). S2 numerals (3 x 10^9, 10^4) and Fig. 1 numerals (2^4, +-1/2^3, +-2^3/1) confirmed on
  rendered page images.

## CP3 semantic review (before repairs)
Consistency script: table rows, classifier arms, allSchmidhuberClaims, exhibit names, exhibit headings ("-> verdict")
and bridgedClaims all agree on all 50 claims; counts 4/1/6/16/1/0/0/1/4/17 (sum 50) equal the audit theorem.
Of the 16 scopeBoundary rows, 11 have both sides kernel-checked and 5 (10, 18, 32, 35, 37) have the outside in prose,
as the narrative says. Tautology-of-construction disclosure present in 4 places. House layout matches PvsNPCompiled.
All seven anchor modules are committed (58ea7ba6b, b2f27ced6, 847b3168f), imported by PhysProof.lean, and byte-identical
to their staged copies. Citation identifiers in REFERENCES are all recorded FETCHED in lit/*.md.

Critic CP12 corrections: every one applied or deviated with a stated reason. Deviations (all because the anchor did not
land, and each exhibit says so): draft 3 -> outOfScope (C5), 5 -> outOfScope with inline arithmetic (C6), 6 -> outOfScope
(C7), 9 -> notFormalized (C11), 15 -> notFormalized (C19), 16 -> outOfScope (C20), 26 -> outOfScope (C31, naming convention,
consistent with this register's own verdict definitions). CP9 added rows U1-U12 all present (C12, C15, C47, C8, C4, C22,
C37, C46, C39, C42, C50). Justified.

Defects found:
D1 minor: `schmidhuberPermanentGapPointers` unguarded.
D2 quote: C29 exhibit quotes "only data with still unknown regularities"; the essay says "algorithmic regularities".
D3 quote: NARRATIVE puts the paraphrase "curiosity maximises expected future compression progress" in quotation marks.
D4 quote (minor): bridge C10 heading and the C9/C24 inline example put register paraphrases in quotation marks.
D5 anchor fidelity (headline row C38, also C29): the ranking anchor's type is `∃ KA KB, ...`; that KA is a noise channel
   and KB an informative one lives only in the witness, yet the provenInHouse headline says "a noise channel and an
   informative channel". Repair: state the explicit channels in the bridge type, proved from the landed lemmas.
D6 docstring vs anchor: C13 bridge says the lazy schedule "out-earns any schedule with the same initial compressor";
   the anchor compares the lazy version of the SAME table (same start and end), and the sign of the gap is the sign of
   the summed saving. C13 exhibit says the lazy learner "collects exactly the online saving it forgoes" (it collects the
   hindsight gain; its EXCESS is the forgone saving).
D7 docstring vs anchor: C45 exhibit attributes "at a first-seen symbol the divergence is infinite" to
   `genuine_ml_identity_fails_at_first_seen_symbol`, which states that the identity fails and the reward is negative
   under the tree's log 0 = 0 junk value; infinity is not in it.
D8 grade: `in_class_budget_at_matching_type` docstring says "Content"; its landed anchor's own grade is "Thin".
D9 stale: C5 says what `mercury_perihelion_residual` denotes "was unsettled"; this session's close-out settled it from the
   publisher PDF (Park et al. 2017, AJ 153:121, Table 3: the computed gravitoelectric term of a PPN-fitted ephemeris,
   not a measured residual; closeout/mercury_research.md, confirmed by closeout/mercury_skeptic.md).
D10 scope: C28/C32 say "EVERY observer"; the anchor quantifies over joints on X x X (hypotheses indexed by outcomes).
D11 narrative: "(beauty is the bit count, ...)" contradicts the register's own sign correction.
D12 table: row 38 section "S4.2" vs constructor "S4.1-S4.2".
D13 coverage: interpretive sentences not listed anywhere: S1 "every intelligent system ... should be motivated to compress";
   S3.3 mathematicians and short proofs, symmetries and simple proportions; S3.8 the art postulate; S4.1-S4.2 history of
   the 1991 systems; S5/S6 "support the hypothesis"/"informally explains". Add to C50 (and C22).
D14 wiring: dashboard url/links and module doc do not name the companion paper (wiring_plan.md fixes /learning-curve).
   Not fixable here until the paper lands.
D15 stretch: C23 reads `repaired_sign_interest_nonneg_iff` "with the index enumerating the comparable patterns"; say that
   this is order reversal along a sequence and the argmax/argmin statement is not separately stated.

## CP4 repairs and re-verification (2026-10-05)
Edited the staged file in place (as-implemented copy kept; diff in register_review_evidence/review.diff, 220 changed
lines, 1970 -> 2048 lines). Fixed: D1 (pointer list guarded, both guards), D2 (quote restored with "algorithmic"; the
reading flagged as about hypotheses, not algorithmic regularity), D3 (narrative now quotes S3.6 verbatim), D4 (paraphrases
no longer in quotation marks), D5 (C29 and C38 bridges now state the two channels explicitly in the type: under skewCoin,
the hypothesis-blind fair coin has expected information gain exactly 0 and higher expected surprisal than the reveal
channel, which has the higher information gain; proved from the landed lemmas fst_mixJoint_const, fst_reveal,
mutualInfo_mixJoint_const, mutualInfo_reveal, H_skewCoin_lt_log_two, H_skewCoin_pos and in-tree H_uniform_eq_log_card;
the landed existential is kept under a #check), D6 (C13 bridge and exhibit match procrastination_gap), D7 (C45 states
what genuine_ml_identity_fails_at_first_seen_symbol says), D8 (in-class bridge graded Thin, as its module), D9 (C5 now
reports the settled Mercury reading; Park et al. 2017 added to REFERENCES and dashboard ref, identifiers FETCHED per
closeout/mercury_research.md), D10 (C28/C32 quantifier scoped to observers indexed by outcomes), D11 (narrative no longer
says "beauty is the bit count"), D12 (table row 38 section S4.1-S4.2), D13 (C50 lists S1 "should be motivated", S3.3
mathematicians, S3.8 postulate, S4.1-S4.2 history, S5 hypothesis, S6 summary; C22 adds symmetries and proportions; all
new quotes verified against the essay), D15 (C23 says what the anchor states and that the argmax form is not stated).
NOT fixed: D14 (companion-paper url/link and module-doc line: wiring_plan.md fixes slug /learning-curve, but the paper is
not landed; the main session should set `url: https://physproof.thisness.us/learning-curve`, add the paper as the first
`links:` entry, and add "Companion paper: *The Steepness of the Learning Curve, Compiled* (`Papers/learning-curve/`,
session 917)" to the module doc, only once the page is live).

Re-verification on the repaired file:
- Compile (house flags, lock-free): exit 0, 0 errors, 0 warnings, 2.1 s (register_review_evidence/final_compile.out).
- Axiom trace of all 82 declarations: 56 axiom-free, 32 [propext, Classical.choice, Quot.sound], nothing else
  (register_review_evidence/axiom_trace_all_final.out). Audit theorem still axiom-free.
- Guards: 82/82 declarations carry assert_no_sorry and assert_pure_kernel. No sorry, no native_decide.
- Consistency script: table/classifier/list/exhibits/headings/bridgedClaims agree; counts 4/1/6/16/1/0/0/1/4/17.
- Quote check: every essay quotation matches the publisher text (remaining script misses are the register's own phrases,
  long-version and 2010-preprint quotes verified in lit/src_*.txt, and one page-break artefact checked by hand).
- Mutant (verdict flip of C41): fails the rfl exhibit, both affected audit counts, the lockstep example and the guards
  (register_review_evidence/mutant_flip_verdict.out).
- lint-name-claim --root (scratch): 0 findings; check-module-header --dir (scratch): CONFORMING; md5 of the production
  .name-claim/.module-header/.construction-tautology reports unchanged.
- dashboard-yaml-lint (scratch root holding only this file): 1/1 valid, 0 errors, 0 warnings
  (register_review_evidence/dashboard_yaml_final.out).
Not done by me: the construction-tautology detector was not re-run (no declaration added or renamed); nothing landed,
imported, built with lake build, committed or emitted.

DONE
