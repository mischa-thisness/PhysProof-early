# L2b — StonesTheorem.lean hunk-level merge analysis (READ-ONLY)

Refs: BASE 93871365e, OURS main fa82c1040, THEIRS sourcehut/main bcf4c0c76.
File: PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean
Line counts (MEASURED, wc -l): BASE 3407, OURS 4240, THEIRS 3713, worktree (conflicted) 4924.
Side copies saved here: base.lean, ours.lean, theirs.lean, ours-vs-base.diff, theirs-vs-base.diff.

## F1 (MEASURED) 15 conflict hunks, by <<<<<<< line in the worktree file
2976 2993 3298 3307 3333 3363 4251 4307 4432 4754 4796 4805 4828 4878 4893

## F2 (MEASURED) same-name collisions between the sides in this file
- StronglyContUnitaryGroup.eq_of_generator_eq  (OURS in section StonePortB; THEIRS in a namespace block inserted after generator_isSymmetric, auto-merged at worktree ~1290)
- StronglyContUnitaryGroup.generator_injective (same two places)
- stones_theorem_bijection_nontrivial_axiom (both retire the axiom to a theorem, different proofs)
Taking OURS in every hunk of the WORKTREE file is NOT enough: the auto-merged THEIRS regions would leave eq_of_generator_eq and generator_injective declared twice. Resolver must start from OURS whole file (git show :2:).

## F3 (MEASURED) auto-merge defects in the worktree file outside the hunks
- import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded appears twice (worktree lines 176 and 183).
- THEIRS deleted theorem integrable_sq_of_bddAbove_clampIntegrals from this file (moved to its BorelGradeUnbounded.lean:789); the deletion auto-merged, but OURS BorelGradeUnbounded.lean does not declare it (git grep on main: only StonesTheorem.lean:1610 declares it). Worktree file uses it at the former 1876 site -> unknown identifier unless the lemma is kept here.

## F4 (MEASURED) probe: OURS whole file + Mac-unique declarations appended compiles pure-kernel
probe_full_merged.lean = ours.lean + appended-section.lean (inserted before the first `end PhysProof`, OURS line 4190) + appended-guards.lean (before the final `end PhysProof`).
Run: cd /home/mischa/projects/PhysProof && timeout 600 lake env lean -DmaxHeartbeats=500000 .../L2b/probe_full_merged.lean  (3m38s)
- attempt 1 (probe_full_merged.attempt1.out): exit 1, the ONLY missing identifier was `offDiagOpB_tendsto_unbOpB_of_L2` (Mac BorelGradeUnbounded.lean:625; absent on main). Every other Mac dependency resolves against OURS oleans (offDiagOpB_congr/_one/_mul/_adjoint/_const_smul/_sub, mem_unbDomainB_of_bounded, unbOpB_eq_offDiagOpB, unbOperatorB_isSelfAdjoint, idℂ_real, dirac, idOp_eq_unbOperatorB_dirac_one, idOp_ne_unbOperatorB_dirac_neg, BorelPVM.spectral_theoremB_operator, HasDerivAt.inner without the extra Mathlib import).
- attempt 2 (probe_full_merged.out): the lemma re-derived in the appended section from OURS `norm_offDiagOpB_sub_unbOpB_sq` (OURS argument order f g; Mac order g f). exit=0, no errors; all assert_pure_kernel lines of the Mac route pass.
Renames in the appended section (collisions): Mac `StronglyContUnitaryGroup.eq_of_generator_eq` -> `eq_of_generator_eq_overlap`; Mac `generator_injective` dropped (identical statement and one-line body as OURS); Mac proof of `stones_theorem_bijection_nontrivial_axiom` -> `stones_theorem_bijection_nontrivial_nativeBorel`.

## F5 (MEASURED) cross-file collisions that touch this file
- `PhysProof.BorelPVM.norm_offDiagOpB_sub_unbOpB_sq`: OURS declares it in StonesTheorem.lean:2949 (args E f g hf hg hgb hx); THEIRS declares it in BorelGradeUnbounded.lean (args E g f hg hgb hf hx). If the BGU resolver ports the Mac one, it is a duplicate declaration at import time.
- `PhysProof.integrable_sq_of_bddAbove_clampIntegrals`: OURS StonesTheorem.lean:1610; THEIRS BorelGradeUnbounded.lean:789 (deleted from StonesTheorem). Same hazard.
- `PhysProof.BorelPVM.offDiagOpB_tendsto_unbOpB_of_L2`: THEIRS BGU:625; in the merge it lives in the appended section of StonesTheorem. Do not also port it into BGU.

## F6 (MEASURED) OURS header prose is stale about OURS own s913 work
OURS made no edit before line 173 (first OURS diff hunk is the import). ours.lean:11 diffRationale still says "stones_theorem_unconditional closed s250 via case-split + the Mathlib-debt axiom stones_theorem_bijection_nontrivial_axiom" and names three deleted declarations (spectralGenerator_extends_unconditional, spectralGenerator_restriction_unconditional, stones_theorem_forward_unconditional: 0 declarations in ours.lean); ours.lean:165-167 NARRATIVE says "closed (session 250) via a case-split against the Mathlib-debt axiom ..., an axiom-discharged result". THEIRS rewrote both. => header must be hand-merged (evidence AGAINST "OURS file verbatim").

## F7 (MEASURED) proposed merged file compiles
merged-StonesTheorem.lean (sha256 4ba9f059be24740979d8260a8645f23db1f4ad26895a3061df43cb679fdd05c9, 4843 lines) = `git show main:<file>` + the 9 exact prose edits in prose-edits.json (built by build_merged.py; each `old` string asserted to occur exactly once in OURS) + appended-section.lean inserted immediately before the first `end PhysProof` + appended-guards.lean inserted immediately before the last `end PhysProof`.
`cd /home/mischa/projects/PhysProof && timeout 600 lake env lean -DmaxHeartbeats=500000 .../L2b/merged-StonesTheorem.lean` -> exit=0, 0 errors, 4 warnings (all at OURS lines, present in OURS alone), output in merged-StonesTheorem.out. `stones_theorem_unconditional` depends on [propext, Classical.choice, Quot.sound]. The Mac guard `assert_not_axiom PhysProof.stones_theorem_unconditional uses PhysProof.stones_theorem_bijection_nontrivial_axiom` passes.
LIMIT: compiled against OURS oleans (main checkout). If the resolved BorelGradeUnbounded.lean / BorelGradeCalculus.lean differ from OURS, this must be rebuilt.

## Item 1 — the 15 hunks (worktree line of <<<<<<<). Resolution for all: take OURS side; the THEIRS side content is either superseded prose or lives in section MacNativeBorelStone of merged-StonesTheorem.lean.
| hunk | class | BASE | OURS | THEIRS | resolution |
|---|---|---|---|---|---|
| 2976 | PROSE | heading "Mathlib-debt axiom and case-split helpers for Stone s theorem" | "The nontrivial-case Stone bijection (axiom s250, theorem s913) and case-split helpers" | "Stone s correspondence and case-split helpers" | OURS |
| 2993 | PROSE | "dispatched to the Mathlib-debt axiom ... (Stone 1932)" | "a Mathlib-debt axiom from session 250 to session 913 and a THEOREM since s913 ... `stonesEquivB` of section `StonePortB` below" | "proved by the native Borel spectral construction and generator uniqueness below. The historical name ... retained" | HAND-MERGE = OURS + pointer sentence to the Mac route (edit E5) |
| 3298 | PROSE | axiom docstring opening | section heading "Stone s theorem at Borel grade (s913)" | docstring opening of Mac theorem | OURS; THEIRS docstring rewritten on `stones_theorem_bijection_nontrivial_nativeBorel` |
| 3307 | PROSE | iter-12 statement paragraph | StonePortB intro | "session-250 axiom is retired to a theorem in session 914 ..." | OURS (THEIRS sentence would be false of the canonical theorem: retired s913 via stonesEquivB) |
| 3333 | PROSE | "Classical result of M.H. Stone ..." | StonePortB bullet list (group, generator, uniqueness, bijection) | "The `Subsingleton H` case is treated separately below ..." | OURS |
| 3363 | MIXED (808 OURS lines) | rest of axiom docstring + `axiom stones_theorem_bijection_nontrivial_axiom` | whole `section StonePortB` code + PROVED docstring | 2-line references tail of Mac docstring | OURS |
| 4251 | CODE | (axiom, no body) | `exact ⟨stonesEquivB, ...⟩` + section StoneChecksB | Equiv.ofBijective proof via stones_theorem_forward_nativeBorel | OURS; THEIRS body kept as `stones_theorem_bijection_nontrivial_nativeBorel` |
| 4307 | PROSE | s336 postmortem body (uniqueness "is Stone s theorem in disguise", "until Mathlib ships") | postmortem kept with **Correction (s913)** and superseded verdict | short "historical correction" paragraph crediting session 914 | OURS + edit E6. NOTE the 7 lines ABOVE this hunk in the worktree (heading "historical correction" + intro) are THEIRS auto-merged and do not fit OURS body: use OURS heading/intro (ours.lean:3756-3758) |
| 4432 | PROSE | "(when Mathlib eventually lands ...)" | "(the unbounded Borel functional calculus is in-house since s913 ... now instantiated by a theorem)" | "that survives axiom retirement: the in-house Borel construction supplies a proved witness" | OURS |
| 4754 | PROSE | "dispatched to the principled Mathlib-debt axiom ..." | "a principled Mathlib-debt axiom from session 250 and a theorem since s913 ... `stonesEquivB` ..." | "native Borel spectral construction ... generator uniqueness" | OURS |
| 4796 | PROSE (comment) | "invoke the principled Mathlib-debt axiom" | "the Borel-grade Stone bijection (a theorem since s913 ...)" | "use the proved native Borel correspondence" | OURS |
| 4805 | PROSE (comment) | NOTE/CLASSIFICATION block | NOTE updated | deleted | HAND-MERGE = OURS with CLASSIFICATION lines fixed (edit E9: "case split with axiom inside one branch" is false now) |
| 4828 | PROSE (comment) | "+ the existing ..._axiom (when transitively required)" | "is a theorem since s913" | "The property projections remain pure kernel after retirement" | OURS |
| 4878 | PROSE (guard comment) | "session 250: closed via case-split + Mathlib-debt axiom" | "s250 case split; pure kernel since s913" | "s914: both branches are proved" | OURS |
| 4893 | CODE (guards) | — | 20 assert_no_sorry/assert_pure_kernel lines | 6 lines | BOTH: OURS block, then appended-guards.lean (THEIRS lines, with `unitaryGroup_generator`, `eq_of_symmetric_extension`, `assert_not_axiom` kept; the two duplicate pure-kernel pins already in OURS dropped) |
No hunk requires interleaving THEIRS code into OURS code.

## Item 2 — THEIRS edits to BASE text (theirs-vs-base.diff), fate when starting from OURS
| # | THEIRS edit (theirs-vs-base.diff line) | OURS at same place | action |
|---|---|---|---|
| T1 | diffRationale rewritten (l.9-10) | unchanged, STALE (F6) | carry, hand-merged: edit E1 |
| T2 | Main results list (l.18-31) | unchanged, stale ("stones_theorem — the full bijective correspondence") | edit E2 |
| T3 | Yang-Mills paragraph: real-time evolution preserves norms; decay is imaginary-time (l.39-47) | unchanged; BASE sentence "‖U(t)ψ − ψ_vac⟨ψ_vac,ψ⟩‖ decays like e^{-Δ|t|}" is false for a unitary group | carry THEIRS verbatim: edit E3 |
| T4 | NARRATIVE tail (l.55-72) | unchanged, STALE (F6) | edit E4 |
| T5 | imports: +BorelGradeUnbounded, +Mathlib.Analysis.InnerProductSpace.Calculus (l.76,79) | OURS imports BorelGradeUnbounded (ours.lean:176) | none: HasDerivAt.inner resolves without the Mathlib import (F4/F7 MEASURED) |
| T6 | deletion of `integrable_sq_of_bddAbove_clampIntegrals` (l.337-425; moved to Mac BGU) | kept at ours.lean:1610 | do NOT carry (OURS BGU does not declare it); see F5 |
| T7 | heading l.433-434 | hunk 2976 | OURS equivalent |
| T8 | nontrivial bullet l.442-447 | hunk 2993 | OURS + E5 |
| T9 | axiom docstring + `axiom` -> `theorem` + proof (l.697-870) | hunks 3298..4251 | OURS; Mac proof kept under `_nativeBorel` |
| T10 | s336 postmortem replaced (l.806-887) | OURS corrected in place | OURS + E6 |
| T11 | Path β first paragraph (l.894-900) "These are not proved against the Mathlib-debt axiom directly ..." | unchanged in OURS (ours.lean:3822-3826), stale | carry THEIRS: edit E7 |
| T12 | Path β last sentence (l.905-909) | hunk 4432 | OURS |
| T13 | "**Proof architecture (session 250):**" -> "... session 914 proves its formerly admitted branch" (l.917-920) | unchanged; true as written (the case split IS s250) and OURS bullet states s913 | do NOT carry (would credit 914 for the canonical proof) |
| T14 | nontrivial-case bullet (l.928-942) | hunk 4754 | OURS |
| T15 | "closed session 250" -> "axiom-backed since session 250, pure kernel since session 914" (l.945-946) | unchanged in OURS: "closed session 250" | edit E8 with 913 |
| T16 | comment + NOTE block deletion (l.954-963) | hunks 4796/4805 | OURS + E9 |
| T17 | hygiene comment (l.969-972) | hunk 4828 | OURS |
| T18 | guard comment (l.1000-1001) | hunk 4878 | OURS |
Pure additions by THEIRS (l.87-192 uniqueness block, l.201-328 scalar controls, l.450-688 BorelPVM section, l.980-992 and 1009-1014 guards) are all in appended-section.lean / appended-guards.lean.

## Item 3 — auto-merged THEIRS regions in the worktree file that are wrong after merge (MEASURED by reading the worktree file)
1. duplicate import of BorelGradeUnbounded (worktree 176, 183).
2. `namespace StronglyContUnitaryGroup` block (THEIRS, after generator_isSymmetric) declares eq_of_generator_eq + generator_injective; OURS side of hunk 3363 declares them again.
3. `integrable_sq_of_bddAbove_clampIntegrals` deleted but still used and docstring-referenced (F3).
4. THEIRS guard block at the top of the regression guards pins `StronglyContUnitaryGroup.eq_of_generator_eq` etc. (fine) — but header docstring, diffRationale, NARRATIVE (all THEIRS, auto-merged) describe ONLY the Mac route and "pure kernel (s914)"; false as the description of the canonical route.
5. Heading "Session 336 decomposition attempt — historical correction" + THEIRS intro glued onto OURS bullet list (hunk 4307).
6. unconditional docstring: "session 914 proves its formerly admitted branch", "pure kernel since session 914" auto-merged next to OURS "theorem since s913".
=> do not resolve the worktree file hunk by hunk; replace the whole file.

## Item 4 — references outside the file (full list: xrefs-new-names.txt, 188 lines)
OURS (main): PhysProof.lean:912 (spectralUnitaryOp_eq_pvmBorelOp), :943-956 (assert_axiom_retired + pins on stonesEquivB, BorelPVM.stoneGroupB, BorelPVM.generator_stoneGroupB, StronglyContUnitaryGroup.eq_of_generator_eq, spectralUnitaryGroup_eq_stoneUnitaryB); PhysProof/Axioms/MathLibDebt.lean:266-279 ("RETIRED s913" + StonePortB route); BorelGradeUnbounded.lean:174,180,1091 (prose naming StonesTheorem s integrable_sq_of_bddAbove_clampIntegrals and the s913 retirement); docs/YANG-MILLS-CONSTRUCTION.md:126; .signature-registry (6).
THEIRS (sourcehut/main): PhysProof.lean:868 (integrable_sq_of_bddAbove_clampIntegrals), :887-892 (hasDerivAt_apply, hasDerivAt_apply_generator, eq_of_generator_eq, generator_injective, exists_generator_domain_eq_and_ne, exists_full_domain_nonzero_generator), :896-907 (assert_axiom_retired, assert_not_axiom, BorelPVM.norm_offDiagOpB_sub_unbOpB_sq, BorelPVM.offDiagOpB_tendsto_unbOpB_of_L2, BorelPVM.unitaryGroup, unitaryGroup_generator, mem_unitaryGroup_generator_domain, eq_of_symmetric_extension, stones_theorem_forward_nativeBorel); MathLibDebt.lean:266 ("RETIRED s914"); data/progress-evidence.json:176,205,212,218; .progress-observatory.json (39); .signature-registry (87); dashboard/src/html/glossary.js:1147 (names BorelPVM.unitaryGroup / unitaryGroup_generator, "session 914 completes"); docs/AXIOM-LEDGER.md:103 ("retired s914").
Every THEIRS root pin name listed above EXISTS in merged-StonesTheorem.lean under the same fully-qualified name (INFERRED from the compile of the same asserts inside the file, except mem_unitaryGroup_generator_domain / norm_offDiagOpB_sub_unbOpB_sq which are asserted in-file by the appended section resp. OURS guards), so THEIRS PhysProof.lean pins can be unioned with OURS pins unchanged. The only THEIRS name that does NOT survive: none. Renamed-in: eq_of_generator_eq_overlap, stones_theorem_bijection_nontrivial_nativeBorel (new, pin them at the root too).
Stale on main, fixed on THEIRS with s914 wording: glossary.js:1147 (main still says "closed via a case split plus the Mathlib-debt ... axiom-discharged"), docs/AXIOM-LEDGER.md:103 (main still lists it as a live axiom row). Take THEIRS text there but it must name s913/stonesEquivB as the retirement (other units).

## Item 5 — merged header
Edits E1 (diffRationale), E2 (Main results), E3 (Yang-Mills paragraph), E4 (NARRATIVE) in prose-edits.json; rendered in merged-StonesTheorem.lean lines 1-185.

## Verdict on the hypothesis
Holds for all CODE (OURS canonical; Mac declarations port on top and compile, one bridge lemma needed). Fails in two places: (a) OURS header/NARRATIVE and four other prose sites are stale about OURS own work, so "start from OURS" needs 9 prose edits, 4 of them carrying THEIRS fixes (T3 is a physics correction); (b) resolving the worktree file hunk-by-hunk with "OURS" yields a broken file (item 3).
CODEX branch: `git diff b5dbc9c23 d9a7e1e9b -- StonesTheorem.lean` checked below.
CODEX: git diff b5dbc9c23 d9a7e1e9b -- StonesTheorem.lean is EMPTY (MEASURED): the codex branch does not touch this file.
