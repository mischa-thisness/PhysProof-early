# integrity-wave1-adjudication-2026-11-15

Worker: Claude Code worker (Opus 5.5), session 1061 autonomous loop. Task
`claude-integrity-wave1-adjudication-2026-11-15`, branch
`claude/integrity-wave1-adjudication-2026-11-15`, base
`b5e30e24cb742c50eb70d94afa2e16f18c66271c`, toolchain `leanprover/lean4:v4.36.0-rc2`.

**Kind:** META evidence. It changes no statement in `PhysProof/` and nothing in `scripts/`,
`tests/`, `.sorry-db` or any count. It retires nothing. Root import: none.

**Decision it informs.** At base `b5e30e24c`, `JOURNAL/continuity/` has no decision record
for these two wave-1 lines. `scripts/extract-carryforward.py` lists none that mention the
tautology or vacuous-axiom audits, detectors, lint or `SheafOfSorriesAgenda`. This README
asks the question under the proposed id **`s1061-integrity-wave1-detectors`** (the section
"Decision for Mischa" below). It also bears on an open item recorded in source:
`PhysProof/Linter.lean:366-379` says that wiring the `barePropField` linter "awaits annotating
`SheafOfSorriesAgenda` and updating `.nolint-registry` in a coordinated root pass". For the
Agenda half there is also an existing record of intent, though not a decision record:
`docs/AUDIT-PROTOCOL.md:423` lists the finding ("1 HIGH at last scan — `SheafOfSorriesAgenda`
(3 bare-Prop fields) … (intentional research direction …)"), and the session journals 649, 828,
850 and 911 carry it as intentional or by design.

## What the cold start reported

`.loop-start.log` (main checkout, 2026-11-15 16:31), wave 1:

```
   (tautologies failed)
   (vacuous axioms failed)
   Wave 1 complete (2 failures)
```

`scripts/start-session.sh:534-550` runs `tautology-audit.py --summary` and
`vacuous-axiom-audit.py --summary`, and a non-zero exit prints those lines. Both scripts exit 1
on any high or critical finding. I reproduced both read-only, in this worktree and in the main
checkout, with the same output (`evidence/cold-start-reproduction.out`):

```
Tautologies: 999 (3 high, 996 medium)                                         exit=1
Vacuous axioms: 1 structures with 3 bare Prop fields (1 high), 3 tainted done exit=1
```

The 996 medium findings are `definitional_rfl` and do not affect the exit code. The failures
come from four objects:

| Finding | Check | Verdict | Cause | Kernel / elaboration evidence |
|---|---|---|---|---|
| `hasGap_of_le` (private), `ScalarMassGapConstruction.lean:37` | tautology, high | **false positive** | case folding, `tautology-audit.py:154-164` | `TautologyFindings.lean`: defeq gate passes; mutants refuted on the free field |
| `hasGap_of_le'`, `WightmanFreeRealization.lean:112` | tautology, high | **false positive** | same; the statement is identical to `hasGap_of_le` | same |
| `rising_eq_ascPochhammer`, `PiSeries.lean:52` | tautology, high | **false positive** | signature bleed into the next declaration, `tautology-audit.py:116-128` | `TautologyFindings.lean`: defeq gate passes; value transfer; two mutants refuted |
| `SheafOfSorriesAgenda`, `SheafOfSorries.lean:493` | vacuous axiom, high | **true finding, intentional, harmless** | `Prop` fields with defaults that do not bind | `AgendaFinding.lean`: record with `H0_claim := False` exists; no dependents |

So the item's premise holds: three detector false positives and one intentional finding. No
proof among the four is a disguised restatement of its hypothesis. The Agenda finding is about
an unconstrained record type, not about a proof.

## 1. `hasGap_of_le` and `hasGap_of_le'`: case folding

Statement (both copies, syntactically equal after level instantiation, checked in
`TautologyFindings.lean:102`):

```lean
(E : BorelPVM H) {d D : ℝ} (hd : 0 < d) (hle : d ≤ D) (hgap : E.HasGap D) : E.HasGap d
```

`BorelPVM.HasGap Δ` says `0 < Δ`, no spectral mass on measurable subsets of `(0, Δ)`, and
nonzero mass on `[Δ, ∞)` (`BorelSpectralMeasure.lean:105`). The lemma moves a gap down to a
smaller positive threshold.

What the detector did: `is_tautological_signature` normalises with `.lower()` (lines 154, 156,
163, 164). `E.HasGap D` and `E.HasGap d` both become `e.hasgapd`, and the conclusion is reported
as "restates hypothesis". Lean identifiers are case-sensitive, so case folding can only add
false positives. The one exception would be an alias that differs from its target only by
case, which a string matcher could only catch by accident; the defeq gate below sees aliases
directly.

What is proved or checked (`TautologyFindings.lean`, all `[propext, Classical.choice,
Quot.sound]`, guarded by `assert_pure_kernel`):

* `assert_no_restated_hypothesis` (line 70) is an elaboration-time gate. It fails if any `Prop`
  hypothesis is definitionally equal to the conclusion (default transparency). It passes on
  `hasGap_of_le` (reached with `open private`) and on `hasGap_of_le'` (lines 82-83). It rejects
  the planted control `ctrl_restates`, pinned by `#guard_msgs` (lines 87-91). It accepts
  `ctrl_case_distinct`, which has the detector's case-collision shape (line 95).
* `hasGap_hypothesis_ne_conclusion` (line 121): on the free massive scalar field at `m = 1`
  (`WightmanTie.freeWightman 1 one_pos`, project-axiom-free), `HasGap (2π)` holds and
  `HasGap (2π + 1)` fails. Hypothesis and conclusion are different propositions on a real model.
* Mutants, each refuted on that PVM: dropping `hle` (`hasGap_of_le_without_hle_false`, line 133);
  flipping it to `D ≤ d` (`hasGap_of_le_flipped_false`, line 142); dropping `hd`
  (`hasGap_of_le_without_hd_false`, line 154). Every hypothesis does work.
* Positive instances: both copies give `HasGap 1` on the free field from `HasGap (2π)`.

The hinge is `freeWightman_hasMassGap_iff`: the set of thresholds with a gap is exactly
`(0, 2πm]`. On that model, `hd` and `hle` (with `D = 2πm`) are therefore necessary as well as
sufficient.

## 2. `rising_eq_ascPochhammer`: signature bleed

```lean
theorem rising_eq_ascPochhammer (x : ℚ) : ∀ k : ℕ, rising x k = (ascPochhammer ℚ k).eval x
  | 0 => by simp [rising]
  | k + 1 => by rw [rising, rising_eq_ascPochhammer x k, ascPochhammer_succ_eval]
```

What the detector did: `extract_signature` (lines 116-128) collects lines until one contains
`:= by` or `:= rfl` or ends in `:=`. A theorem proved by equation-compiler arms has no `:=`,
so collection ran past the arms and the stripped docstring to
`def origTerm (lam : ℚ) (n : ℕ) : ℚ :=` (`PiSeries.lean:57`). The last `:` before `:=` then
gives the conclusion `ℚ`, which is `origTerm`'s codomain, and the hypothesis regex finds
`(lam : ℚ)`. Hence "conclusion 'ℚ' restates hypothesis". A binder of type `ℚ` is data, so it
cannot be a restated hypothesis.

What is proved or checked (`TautologyFindings.lean`):

* The defeq gate passes (line 84). The elaborated conclusion is an equation, and the binders
  `x : ℚ`, `k : ℕ` are not propositions.
* The `ℚ` came from `origTerm`: logged `origTerm binders [(lam : ℚ), (n : ℕ)]; codomain ℚ`
  (line 199).
* The identity carries content. `rising_half_three` gives `rising (1/2) 3 = 15/8`, and
  `ascPochhammer_half_three` transfers it to Mathlib's polynomial (lines 177, 180). Two nearby
  variants are false: `rising_ne_descPochhammer` (falling symbol, `x = 1`, `k = 2`) and
  `rising_ne_ascPochhammer_succ` (index off by one, `x = 2`, `k = 0`) (lines 185, 192).

Scope note: this is a routine bridge lemma between a computable recursion and Mathlib, proved
by induction. "Not a tautology" does not mean "deep".

## 3. `SheafOfSorriesAgenda`: a true finding that is intended and inert

```lean
structure SheafOfSorriesAgenda where
  graph : ModuleDAG
  classify : ClassifierRestriction
  H0_claim : Prop := H0GlobalSections graph classify
  H1_claim : Prop := H1CechBlocked graph classify
  H2_claim : Prop := H2CechCornucopia graph classify
```

This is not a detector bug. A field `H0_claim : Prop := …` is a bare `Prop` with a default, and
a default does not bind. The fields have had this shape since the structure was created
(`e052fe1ef`, 2026-04-23; then the defaults pointed at axiom-schemas, and since s711 they point
at definitional Props). The docstring calls the structure "a typed record of the paper's §6
claims".

What is proved or checked (`AgendaFinding.lean`, pure kernel, guarded):

* `agenda_claim_not_tied` (line 62): a record over the empty DAG with `H0_claim := False`,
  where `H0GlobalSections` holds. The record does not tie its claim to its graph.
* `agenda_every_pair_has_all_claims_true` (line 70): every `(graph, classify)` pair has a record
  whose three claims are `True`. This is the audit's "instantiable with `True`" in kernel form.
  Like the theorem before it, it confirms the finding and adds no mathematics.
* `agenda_defaults` (line 77): when not overridden, the defaults are the §6 propositions (`rfl`).
* A second instrument agrees (line 129). `PhysProof.Linter.findBarePropFields` returns exactly
  `[H0_claim, H1_claim, H2_claim]`. It has two negative controls of different strength.
  On `AgendaDerivedModel` (data fields only, with all three claims as derived definitions,
  lines 90-110) it returns `[]`. That result is expected for any structure with no `Prop`-typed
  field, so this control shows little. On `AgendaBoundModel` (line 116) it also returns `[]`.
  That record has a `Prop`-typed field `H0_holds : H0GlobalSections graph classify` that binds
  the claim to the record's own graph, so it is the informative control: the instrument tells a
  bound proposition field from a bare `Prop` field. Its mutant, which turns `H0_holds` into
  `H0_holds : Prop := H0GlobalSections graph classify`, fails the file with
  `findBarePropFields AgendaBoundModel = [H0_holds]` (`evidence/lean-AgendaBoundMutant.out`).
  Neither model checks option (c) below. That check is the full scratch copy of
  `SheafOfSorries.lean` in `evidence/vacuous-audit-shapes.out`.
* The audit's "3 tainted done" are `H0_global_sections_unconditional`,
  `H1_cech_blocked_unconditional` and `H2_cech_cornucopia_unconditional` (`.sorry-db`, all
  `genuine`). The audit counts every `done` entry in the same file. Their transitive constant
  closures (464, 4513 and 4556 constants) contain no name under `SheafOfSorriesAgenda`
  (line 167). The control `agenda_claim_not_tied` does contain it. The three theorems are also
  declared before the structure (lines 210, 313 and 367, against 493).
* No Lean source consumes the record. In `PhysProof/*.lean` at base, `git grep` finds
  `SheafOfSorriesAgenda` only in its own file (lines 25, 106, 493, 510) and in two docstrings of
  `Linter.lean` (lines 376-379 and 404). Outside Lean it is named in prose and data, none of which
  uses it from Lean: `Papers/in-verse-elephant/main.tex` (335, 414, 432, 463),
  `Papers/in-verse-elephant/index.html` (275, 330, 344, 368),
  `Papers/modules/PhysProof_Foundations_Metatheory_SheafOfSorries.html:200`,
  `docs/AUDIT-PROTOCOL.md:423`, `scripts/detect-conjunct-dependence.py:643` (a docstring),
  `scripts/export-module-import-graph.py:45` (a docstring), the generated stores `.papers-db`,
  `.references-db` and `.signature-registry`, and `dashboard/src/assets/in-verse-paper.js`.
  That list itemises the prose, scripts and generated data only. The name also appears in 6
  journal files (`JOURNAL/session-{306,649,828,850,911}.md` and
  `JOURNAL/activity-archive/activity-2026-04.log`) and in 27 dated `META/` audit, integration
  and verification records (for example `META/audit-2026-09-03/raw/`,
  `META/claude-integration-2026-11-13/`, `META/s913-stone-verify/counts/` and three
  `integrity.log` files). Those are dated records, not itemised here, and option (c) would not
  need to update them. The complete list at base (45 files) is
  `evidence/agenda-name-mentions-at-base.out`.

Docstring defect (observed, not fixed): the structure's docstring says it "collects the three §6
propositions and the two §6 falsifiers". The fields are `[graph, classify, H0_claim, H1_claim,
H2_claim]` (logged), and no field is a falsifier. The falsifiers are the separate axioms
`correspondence_falsifier_*` with their permanent `sorry` companions. The sentence has been
there since `e052fe1ef`.

`evidence/vacuous-audit-shapes.out` shows an illustration, not an edit: moving the three claims
to derived definitions (`def SheafOfSorriesAgenda.H0_claim (A) : Prop := H0GlobalSections
A.graph A.classify`) clears the Python audit (exit 0). The modified file still compiles as a
standalone copy, with the same two permanent `sorry` warnings.

## 4. The proposed detector patch (unapplied)

Files: `proposed/tautology-audit.patch` (against `scripts/tautology-audit.py` at base) and
`proposed/honesty-fixtures.patch` (against `tests/honesty-fraud-corpus/tautology_fixture.lean`
and `scripts/test-honesty-detectors.py`). Both pass `git apply --check` at base. **Neither is
applied.**

Hunks:

1. `extract_signature` (`:116-128`): stop before an equation-compiler arm
   (`EQN_ARM_RE = ^\s*\|[^|]*=>`) and before the next declaration header (`STOP_RE`, which the
   file already uses for proof bodies). The `[^|]` guard keeps a conclusion line that opens with
   an absolute value (`|x| ≤ 1 := h`) inside the signature.
2. `is_tautological_signature` (`:154-164`): no `.lower()`. Whitespace normalisation stays.

Fixtures: one new positive control, `fraud_abs_restates` (multi-line restatement whose
conclusion line opens with `|x|`, which pins the guard). Two new negative controls,
`clean_case_distinct_threshold` (the `hasGap_of_le` shape) and `clean_equation_arms` followed by
`clean_next_def` (the `rising_eq_ascPochhammer` + `origTerm` shape). The manifest lists all
three.

Validation (`proposed/validate-patch.sh <checkout>`, which works on temp copies only; output in
`evidence/validate-patch.out`):

| Run | Result |
|---|---|
| live tree, base detector | 3 high, exit 1 |
| live tree, patched detector | 0 high, exit 0 |
| findings diff | exactly the 3 highs removed, 0 added (996 mediums identical) |
| case-fold hunk alone | `rising_eq_ascPochhammer` still flagged |
| signature-stop hunk alone | `hasGap_of_le`, `hasGap_of_le'` still flagged |
| honesty self-test, base, original corpus | 10/10 |
| honesty self-test, base detector + new fixtures | 9/10: tautology fails with false positives `clean_case_distinct_threshold`, `clean_equation_arms` (the fixtures reach the branch) |
| honesty self-test, patched + new fixtures | 10/10 |
| honesty self-test, patched detector, original corpus | 10/10 |
| mutant: `EQN_ARM_RE` without `[^|]` | misses `fraud_abs_restates` (the guard is load-bearing) |

What the patch does not address (residual risks, measured or read, not fixed):

* **False-negative class.** The hypothesis regex reads only parenthesised binders. A restatement
  through `{h : P}` or `⦃h : P⦄` is invisible. `SemanticSweep.lean` found one such case in its
  scope: `OSReconstructionWithMassGapProperty.gap_pos` (`Reconstruction.lean:1969`), with
  `{hΔ : 0 < Δ}`, conclusion `0 < Δ`, proof `hΔ`. Its docstring discloses this, and it has no
  `.sorry-db` entry, so it is in no done count.
* `extract_proof_body` has the same bleed. A theorem proved by arms takes the next
  declaration's body. If that body is `:= rfl`, the theorem gets a spurious medium
  `definitional_rfl`. This does not change the exit code and was not observed in the live diff.
* `rsplit(":", 1)` takes the last colon, so a conclusion with binder colons (`∀ k : ℕ, …`) is
  cut at the binder. This only lowers matches (false negatives).
* The conjunct check uses substring containment (`c in hn`). No live finding comes from that
  branch.
* The detector stays a string matcher. The semantic instrument is `assert_no_restated_hypothesis`
  / `SemanticSweep.lean`. Wiring something like it into the build is a separate design decision.

## Decision for Mischa (`s1061-integrity-wave1-detectors`)

1. **Tautology audit.** Apply `proposed/tautology-audit.patch` together with
   `proposed/honesty-fixtures.patch`? Effect: `(tautologies failed)` stops at the next cold start
   (live tree 3 high to 0, nothing else changes), and the self-test pins both bug shapes. The
   alternative is to keep the detector and record the three as known false positives. Then the
   wave-1 line stays red, and a real tautology would be reported next to the same three lines.
2. **`SheafOfSorriesAgenda`.** The finding is correct. The choices:
   (a) accept it as a standing known finding, so `(vacuous axioms failed)` stays on every cold
   start. This is the status quo the project already documents: `docs/AUDIT-PROTOCOL.md:423`
   lists it as "intentional research direction". Choosing (a) would turn that prose into a
   decision record;
   (b) the coordinated root pass named in `Linter.lean:366-379` (`nolint` plus
   `.nolint-registry`), which this worker was told not to do;
   (c) move the three claims to derived definitions as in `evidence/vacuous-audit-shapes.out`.
   Option (c) changes a public type. No Lean code consumes it, the in-file `example` still
   elaborates, and both instruments then pass. It would leave prose that describes the claims
   as fields out of date: `Papers/in-verse-elephant/main.tex:432` and `index.html:344` ("record
   whose `H0_claim`/`H1_claim`/`H2_claim` fields are populated by the three §6 propositions"),
   `Papers/modules/PhysProof_Foundations_Metatheory_SheafOfSorries.html:200` ("three
   proposition-fields"), `PhysProof/Linter.lean:376-379` (names the Agenda as the sole structure
   with bare `Prop` fields), `docs/AUDIT-PROTOCOL.md:423`, the example in
   `scripts/detect-conjunct-dependence.py:643`, and the generated copies in `.papers-db`,
   `dashboard/src/assets/in-verse-paper.js` and `.signature-registry`. Fixing the
   "two §6 falsifiers" docstring sentence goes with any of the three.

With (1) applied and (2c) taken, both wave-1 lines would pass. That is a prediction from the
scratch runs above; no cold start was run with them.

## What this does not prove

* Nothing about the 996 medium `definitional_rfl` findings.
* The semantic sweep covers 4985 PhysProof theorems: the import closure of
  `WightmanFreeRealization`, `PiSeries` and `SheafOfSorries`, private ones included. It does
  not cover the tree (about 27k theorems). It compares hypothesis and conclusion at reducible
  transparency, after opening the binder telescope at default transparency
  (`forallTelescopeReducing` runs outside the `withReducible`). A variant that opens the
  telescope at reducible transparency too gave the same 4985 theorems and the same single hit
  (`evidence/lean-SweepAllReducible.out`). It is a measurement, not a certificate that the rest
  of the tree is free of restatements.
* Defeq at default transparency is stronger than the string test, and weaker than "contributes
  content". The mutants are the separate evidence that each hypothesis is needed.
* When the four lines entered the source is read from `git log -S` (introducing commits
  `15048f103` 2026-10-22, `3e1ff4aa0` 2026-11-11, `15aaff805` 2026-10-18, `e052fe1ef`
  2026-04-23). I did not replay earlier cold starts to date when each check first failed.

## Observations outside scope (reported, not acted on)

* `WightmanFreeRealization.lean`: the module header says `freeScalarField`'s "only project
  axiom is the private `freeScalarField_locality_axiom`", and the docstring of `freeWightman_eq`
  says "This theorem's closure names the axiom". Measured at base: `#print axioms
  PhysProof.freeScalarField` and `#print axioms PhysProof.WightmanTie.freeWightman_eq` are both
  `[propext, Classical.choice, Quot.sound]`. The axiom has been retired (`ScalarField.lean:2160`
  points to the `assert_axiom_retired` guard in the root `PhysProof.lean`), so both sentences
  are stale. Found when a planned negative control
  (`assert_pure_kernel WightmanTie.freeWightman_eq`) unexpectedly passed
  (`evidence/lean-TautMutant.out`).
* `hasGap_of_le` (private) and `hasGap_of_le'` are the same lemma twice, the public copy
  presumably because the private one cannot be imported.
* `Papers/modules/PhysProof_Foundations_Metatheory_SheafOfSorries.html:200` (and its copy in
  `.papers-db`) says of `SheafOfSorriesAgenda` that "At present the type has no inhabitants".
  That is stale: `SheafOfSorries.lean:510` has an `example : SheafOfSorriesAgenda`, and
  `agenda_every_pair_has_all_claims_true` gives an inhabitant for every graph and classifier.
* The `proved` event this worker emitted made `emit.sh` post an automatic celebration figure
  (`JOURNAL/events/1061/b7bb3c01-7a58-4d36-8cb9-8d3afbf4d8fb.json`). Its aria-label carries the
  fallback sentence from `scripts/svg_physics_common.py:484`, "this pushes the boundary of what
  has been rigorously proved". That is tooling boilerplate, not a claim of this work, and it
  overstates a META adjudication of detector findings.
* At commit, the `sorry-db-guard` hook warned (WARN, non-blocking) that a fresh scan would
  change the worktree's `.sorry-db` catalogue. This branch stages no `PhysProof/` file and must
  not edit `.sorry-db`, so I left it alone.

## Reproduce

From a worktree at the base (Lean via the loop's checker against main's build):

```
S=/home/mischa/projects/PhysProof-scratch/loop-2026-11-15/lean-check.sh
W=$PWD
$S $W META/integrity-wave1-adjudication-2026-11-15/TautologyFindings.lean
$S $W META/integrity-wave1-adjudication-2026-11-15/AgendaFinding.lean
$S $W META/integrity-wave1-adjudication-2026-11-15/SemanticSweep.lean
bash META/integrity-wave1-adjudication-2026-11-15/proposed/validate-patch.sh $W
python3 scripts/tautology-audit.py --summary; python3 scripts/vacuous-axiom-audit.py --summary
```

Each Lean file checks in a few seconds against a warm build. The Lean mutants are in
`evidence/lean-mutants.diff` (against the files as committed), with their failing outputs in
`evidence/lean-TautMutant.out`, `evidence/lean-AgendaMutant.out` and
`evidence/lean-AgendaBoundMutant.out`.

## Repair round (review of the first submission)

Independent verifiers raised five minor issues, all fixed here: the "nothing consumes the record"
grep was limited to Lean sources and the prose mentions are now listed (§3, Decision 2(c)); the
existing record of intent in `docs/AUDIT-PROTOCOL.md:423` is now cited (header, Decision 2(a));
`AgendaDerivedModel` now defines all three derived claims, its `[]` result is described as the
weak control it is, and the bound-field control `AgendaBoundModel` with its mutant was added
(§3); the sweep's transparency is stated exactly and a fully reducible variant was run (What
this does not prove); and the automatic celebration figure is disclaimed (Observations).

## Review round 2

One minor issue (kernel lens): the repair round said §3 lists "every non-Lean mention at base".
It did not. At base `git grep` also finds `SheafOfSorriesAgenda` in 27 dated `META/` records,
which the list left out, and it named the journals only as "journals". §3 now says that its list
itemises the prose, scripts and generated data, names the journal files and the `META/` records
as dated records it does not itemise, and points to the complete 45-file list in
`evidence/agenda-name-mentions-at-base.out`. The receipt's repair-round fix text and its
limitation line are corrected the same way. Decision 2(c) is unchanged: the dated records are not
prose that option (c) would leave stale. No Lean file changed in this round.

## Files

* `TautologyFindings.lean`, `AgendaFinding.lean`, `SemanticSweep.lean`: evidence modules
  (namespace `PhysProof.IntegrityWave1`). Not for the root import.
* `proposed/tautology-audit.patch`, `proposed/honesty-fixtures.patch`,
  `proposed/validate-patch.sh`: the unapplied proposal and its validator.
* `evidence/`: reproduction, validation and Lean outputs.
* `receipt.json`.
