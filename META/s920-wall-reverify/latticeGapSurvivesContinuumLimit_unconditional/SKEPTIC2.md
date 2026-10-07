# SKEPTIC 2: latticeGapSurvivesContinuumLimit_unconditional (LatticeLimit.lean:198)

Target verdict: PROVABLE_AS_STATED_DEGENERATE, live ↔ ∃ x : ℝ, 0 < x (↔ True).
Result: NOT REFUTED. The core verdict, the exact characterisation and the reclassification
are supported by compiled evidence. Three sub-claims in the registration audit are
imprecise (listed below). None of them changes the verdict.

Freshness: LatticeLimit.lean unchanged since Aug 19 (not in git status); its olean is from Oct 6 17:40.
MassGapFromLattice olean (18:11) is newer than its source (17:33).

## Re-runs (copies in skeptic2/, compiled with probe.sh)
- P1_live_statement: exit 0. live_provable, audit_transcription_is_live, live_conclusion_iff,
  live_iff_exists_pos, live_iff_true: all [propext, Classical.choice, Quot.sound]. Meta scan of the live
  type gives the same 13 constants, with no OS, transfer, Wilson or Schwinger constant.
  The live decl has [.., sorryAx, ..]. transferMatrix_spectral_square_root_exists is still an axiom.
- P2_restatement_ladder: exit 0, all 11 theorems kernel trio. #check shows wilsonGibbs : Finset .. → ℝ → Measure
  (no spacing argument).
- P3_targets_pair_near_continuum: exit 0, kernel trio.
- P4_gap_fixed_coupling_trap: exit 0, kernel trio.
- S919_OSInputDecorative (copy of the s919 file): exit 0, 4 theorems kernel trio.

## Independent probe S1_skeptic_checks.lean (exit 0; every claimed theorem is kernel trio)
- live_type_is_source_text: `type_of% @…unconditional.{u}` = my hand transcription of the SOURCE text, by rfl.
  So the oleans and the source have not drifted.
- live_from_in_tree: the live statement is closed by the EXISTING in-tree
  `LatticeLimitStatementAudit.targetConclusion_holds` (s855, kernel trio). The degenerate proof is already in
  the tree; landing it would only rebind it to the wall's name.
- live_at_circle and circle_nontrivial: binder non-vacuity at a nontrivial compact group, Circle = U(1)
  (∃ z ≠ 1, via Circle.exp π). The iff is not an artefact of the PUnit instantiation.
- Meta scan over the probe's import closure: no declaration's type or value uses the live theorem.
  Library grep: every textual hit is a comment, docstring or dashboard header (WilsonGibbsMeasure:14,
  PlaquetteExpectation:14, Audit header/docstrings, TransferMatrix:1157, ContinuumLimit:369/408, Explore:329).
  So "no Lean consumer" holds.
- ev0_ne_s573 and gap_2D_at_12_is_one: precision on skeptic-1's (A). At (1,2) the 2-D pair is NOT
  pointwise the s573 pair, since ev₀ = 1 ≠ exp(-1). Only the ratio, and so the gap (≡ 1), coincide.
  Skeptic-1 wrote "ratio", which is correct. The NOTES phrase "the s573 rung-2 gaming witness under a def name"
  is loose but not false in substance.

## Registry and doc checks (read-only)
- .sorry-db, at HEAD and in the working tree: wall status open, proof_kind open, tags [honest-unconditional,
  statement-bug]. The twin yang_mills_continuum_limit_unconditional is done/inhabitation_only, tagged
  statement-bug. That confirms the twin-class inconsistency.
- Side finding CONFIRMED. lattice_massGap_uniform is status done, proof_kind **genuine**, tags [], at
  HEAD and in the working tree. .conditional-form-report.json has no entry for it. Its own docstring claims
  "its honest-count bucket remains conditional-form", which the registry contradicts. Its premise is
  refuted in-tree by lattice_massGap_uniform_hbound_unsatisfiable (kernel trio, P1).
- STRATEGY.md:57-61 (same at HEAD), WilsonGibbsMeasure.lean:14, PlaquetteExpectation.lean:14, and the
  .roads.json road-2026-08-26-003 `consumer` field ("blocked on exactly these defined objects") all read as
  quoted. The overclaim stands: P2 B/B'/C and P3 are kernel trio, and the s904 .sorry-db note itself names β(a)
  as a further prerequisite.
- The s856 source NOTE "rung 3 requires a DEFINED 4-D eigenvalue pair and none exists" is still in source, while the
  s904 .sorry-db and .refused-escapes.json entries correct it. STALE confirmed.

## Imprecisions (sub-claims; the verdict does not depend on them)
1. "WRONG: docstring/TransferMatrix.lean say 4-D needs transferMatrix_spectral_square_root_exists".
   The conclusion is right, but the stated reason ("the defined Targets pair is axiom-free") is the weaker one.
   Stronger reasons, both checked:
   (i) the named axiom is itself DEGENERATE. S919_TransferSqrtProvable recompiled: exit 0,
       transferMatrix_spectral_square_root_exists_proved : type_of% @…axiom, kernel trio. It is a bare function
       square root, so it supplies no spectral content.
   (ii) it is stated over Constructive.transferMatrix on SpatialLatticeHilbert, not over the Targets operator whose
       sSup pair is the defined 4-D pair. Targets/MassGapFromLattice.lean does not import Constructive/TransferMatrix.
   The docstring's parenthetical requirement (spectral theorem / Mercer) is NOT wrong. The Targets pair's
   positivity and ordering theorems take `hspec`/`hgap` hypotheses ("Conditional form (session 209):
   axiomatize Perron-Frobenius output"), so the "spectral identification" that skeptic-1 itself lists as missing is that
   spectral theory. Correct reading: the requirement is real; naming that axiom as what supplies it is wrong.
2. ".refused-escapes.json entry (line 225, …)". 225 is the entry's `source_comment_line` (LatticeLimit.lean:225,
   which is the refusal NOTE and is accurate). It is not a line in the 44-line JSON, where the entry is at lines 10-17.
   Cosmetic.
3. "DEGENERATE: the s855 audit's positive rung-3 example". The audit's claim that rung 3 *separates inputs* is still
   true: definedPair_can_fail plus definedPair_can_hold, both compiled in-tree. What is degenerate is reading the
   positive arm as evidence about a transfer OPERATOR. transferEv0/1 are closed-form defs, and a library grep finds
   no file outside TransferMatrix.lean, LatticeLimit.lean and the audit that mentions them; YangMills2D's
   transferMatrixEigenvalue_SU2 is also a closed form. The label fits the s919 "objects are stubs" sense,
   not "the audit's iff is wrong".

## Does the reclassification follow?
Yes. Live ↔ True, with a nontrivial binder instantiation and a source-text identity check. The only proof is the refused
constant witness, and it already exists in-tree as targetConclusion_holds. There is no proof effort to spend: it is a
statement finding, not a FATIGUED wall. Landing is an owner decision. The only consistent bucket is inhabitation_only
(the twin's).
