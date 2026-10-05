# UNIT S1 — non-code tracked state files: per-file resolution policy

Refs: BASE=93871365e OURS=main=fa82c1040 THEIRS=sourcehut/main=bcf4c0c76. MAIN-DIRTY = working tree of /home/mischa/projects/PhysProof.
Unit dir artifacts: precedent.sh, precedent-8b0a50c80.tsv, precedent-3e520c71e.tsv, versions.tsv, scope-mac.txt.

## F1 (MEASURED) Precedent ground truth

Command: `precedent.sh M` compares `git rev-parse M:F M^1:F M^2:F` plus each parent vs merge-base. Full tables in precedent-*.tsv.

8b0a50c80 (93 non-code files touched): 58 took MAIN where both sides changed; 13 MAIN (only main changed); 10 MAC (only Mac changed: git default);
12 NEITHER (union / hand merge): .sorry-db, .proposals.json, .roads.json, .proof-metrics-db, .retrospective.json, .emission-compliance.json,
.journal-quality.json, .proof-kind-history.jsonl, .process-experiments.jsonl, data/experiment-benchmark.json, heartbeats.md, CLAUDE.md.
Notably MAIN (not union) in 8b0a50c80: .audit-db, .references-db, .signature-registry, .signature-drift.json, .contagion-db, .kernel-sorry-db,
.session-number, README.md, ROADMAP.md, OPERATIONS.md, every report/census JSON, .sysmetrics.lock, .daemon-registry.json, .auto-emit-state.json.

3e520c71e (67 files): 17 MAIN where both changed (.sorry-db, .signature-registry, .signature-drift.json, .audit-db, census/report JSONs,
.sysmetrics.lock, .daemon-registry.json, .emission-compliance.json, ...); 4 NEITHER: .proof-kind-history.jsonl (union), Makefile, README.md, ROADMAP.md;
17 MAC only because main had NOT touched the file since the base (git default, no decision): .module-import-graph.json, .references-db,
.trust-weighted.json, data/experiment-benchmark.json, CLAUDE.md, .codex/*, AGENTS.md.

KEY DIFFERENCE THIS TIME: in both precedents main had been closed out, so "main's side" was a committed blob and git kept it or conflicted.
Now OURS-HEAD == BASE for 60+ state files (s913 never closed out), so git silently took THEIRS for all of them in the merge worktree
(versions.tsv column worktree_is = THEIRS). "Main's side" in the precedent sense exists only as the UNCOMMITTED main-checkout working tree.

## F2 (MEASURED) MAIN-DIRTY is a session-START snapshot, not s913's final state
Most dirty state files in the main checkout have mtime 2026-09-29 10:16..10:21 (-0600) = `make session` for s913; the s913 Lean commits that
retire the two axioms are LATER (460a785f1 10:39, b17079352 11:33). `.sorry-db` "generated": "2026-09-29T10:21:18"; `.signature-registry`
"generated" 10:21:46 with 10765 keys, whereas OURS-HEAD's Lean tree yields 10936 keys (F6). README.md dirty still says "149 axioms".
Only `.axiom-stratification.json` (17:00Z = 11:00 local, 148 axioms: after the first retirement, before the Stone one) and a few others are later.
CONSEQUENCE: neither MAIN-DIRTY nor THEIRS describes the merged tree. For every REGENERABLE file the pre-regeneration content is irrelevant
to truth; the only things that matter are (i) history records are not lost and (ii) regeneration actually runs before commit.

## F3 (MEASURED) version matrix
versions.tsv: 60 of 78 in-scope files have OURS-HEAD == BASE and THEIRS != BASE, and the merge worktree currently holds THEIRS' blob for all of them
(column worktree_is). 3 files OURS changed and Mac did not (.papers-db, .process-experiments.jsonl, .claude/skills/papers-index/SKILL.md): worktree = OURS, correct.
.last-build-emit, .modesty-audit-report.json, .warrant-empty-report.json: Mac untouched; dirty only in main checkout.

## F4 (MEASURED) history-bearing stores: counts and collisions (store-diff.out)
| store | key | BASE | OURS-HEAD | MAIN-DIRTY | THEIRS | correct union | collisions |
|---|---|---|---|---|---|---|---|
| .proof-kind-history.jsonl | session (upsert, push-dashboard.sh:1017-1040) | 332 | 332 | 333 (912 row re-dated, +913) | 335 (+913,914,915) | 336 = D(333) + T's 913/914/915 re-keyed "913m","914m","915m" | session 913 on BOTH sides (D: 2026-09-29T16:21Z; T: 2026-10-04T00:42Z). Values identical (raw 649, tw 597.5) |
| .retrospective.json sessions[] | session (rolling 100) | 100 (796..911) | =B | 100 (+912, -796) | 100 (+913,914,915; -796,798,799; NO 912) | 104 = B(100) + D's 912 + T's 3 re-keyed 913m..915m (the writer will trim to 100 at next close-out; keep all until then) | none after re-key; NOTE THEIRS lacks local 912 record: taking THEIRS loses it |
| .proof-metrics-db (list) | timestamp (rolling 100) | 100 | =B | 100 (+2: 09-25T19:43, 09-29T10:19; -2 oldest) | 100 (+4: 09-27, 10-03, 10-04 x2; -4 oldest) | 106 = B ∪ D ∪ T sorted by timestamp | none (timestamps disjoint) |
| .journal-quality.json entries{} | session string | 813 | =B | =B | 816 (+"913","914","915" = Mac journals) | 816 with T's three re-keyed "913m".."915m"; count/mean recomputed | "913" would collide with local s913's journal score at local close-out -> re-key mandatory |
| .emission-compliance.json sessions[] | session (rolling 50) | 50 | =B | 50, records identical (only "updated") | 50, records identical (only "updated") | 50 (no record changed on either side) | none |
| .sorry-db sorrys[] | (file,name) | 864 | =B | 864, 2 records changed ("blocks": [] -> ["borel_grade_unbounded"] on spectral_existsBW / spectral_uniqueBW) | 864, 18 records changed (ONLY "line") | 864; no record added/removed/status-changed on either side; no key collision | none |
| .sorry-db nodes[] | id | 457 | =B | 458 (+borel_grade_unbounded) | 459 (+borel_grade_unbounded, +borel_spectral_support) | 459 | node id borel_grade_unbounded on BOTH sides with different hand-written body/desc/relevance text |
| .proposals.json | id | 146 | =B | =B | 146; 3 changed: prop-2026-08-30-001, prop-2026-08-31-001, prop-2026-09-01-001 open -> expired ("auto-expired after 30 days of silence", resolved_at 2026-10-04T00:32:05Z) | 146 = THEIRS | none (no new ids either side) |
| .process-experiments.jsonl | id | - | OURS changed (pexp-913-01/02) | clean | = BASE | OURS | none: Mac logged no experiments |
| .mathlib-contributions.json | entry | 8 | =B | =B | 8; one entry drafted -> closed + history note (s914, Stone axiom now theorem) | THEIRS (but note text says "s914": re-label "s914m") | none |
| .architecture-layers-baseline.json | edge | 15 | =B | =B | 16 (+RegionCapacity -> DirichletBox, + edge_reasons) | THEIRS (hand-registered ratchet debt; edge predates BASE per its reason text) | none |
.roads.json: untouched by both sides (not in either diff list).

## F5 (MEASURED) axioms: both lines retired exactly the same two
`git grep '^axiom '` name lists (axioms-B/O/T.txt): BASE minus OURS = BASE minus THEIRS = { mathlib_debt_spectralMeasure_vanishes_off_spectrum,
stones_theorem_bijection_nontrivial_axiom } (plus comment-noise tokens "becomes"/"with"). Neither side adds an axiom.

## F6 (MEASURED) signature registry: OURS-HEAD vs THEIRS, with the project's own extractor
Sandbox run of main:scripts/signature-registry.py on `git archive main PhysProof` and `git archive bcf4c0c76 PhysProof` (under sig/O, sig/T; nothing tracked written).
- MAIN-DIRTY baseline (10765 keys) -> OURS-HEAD tree: "10936 tracked, no drift detected" (sigdrift-D-to-O.json). So local s913 weakened nothing; it added 171 keys.
- THEIRS blob `.signature-registry` == recomputation with OURS' script (10799 keys, signatures identical).
- OURS-HEAD -> THEIRS: 171 findings, all `declaration_removed`/medium, 0 critical/high (sigdrift-O-to-T.json): THEIRS lacks 175 OURS keys
  (BorelGradeUnbounded 95, StonesTheorem 62, ItFromBitBridge 12, BorelGradeCalculus 2, SpectralTheorem 2, Spectrum 1, YangMillsMassGap 1).
- Keys only in THEIRS: 38 (StonesTheorem 26, BorelSpectralSupport 7, BorelGradeUnbounded 3, DiagonalRepresents 2) — list in signature-O-vs-T.json.
  3 of them have the same bare name in a different OURS file (same lemma, different module): integrable_sq_of_bddAbove_clampIntegrals and
  norm_offDiagOpB_sub_unbOpB_sq (THEIRS: BorelGradeUnbounded; OURS: StonesTheorem), diagOpMax_eq_unbOperatorB (THEIRS: DiagonalRepresents; OURS: BorelGradeUnbounded).
- Same key, different signature: exactly 2, both StonesTheorem.lean, both cosmetic (binder names / spelling of the function):
  eq_of_generator_eq  OURS `(G₁ G₂ ...) (h : G₁.generator = G₂.generator) : G₁ = G₂` vs THEIRS `(G K ...) (hgen : G.generator = K.generator) : G = K`;
  generator_injective OURS `Function.Injective (StronglyContUnitaryGroup.generator : ... → _)` vs THEIRS `Function.Injective (generator (H := H))`.
HYPOTHESIS TEST: at the registry's (regex, bare-name) resolution the working hypothesis holds — no colliding key where THEIRS is stronger; OURS canonical loses
nothing by signature. Caveat: the registry does not see namespaces or proof bodies; the 38 Mac-only keys are the port list this instrument yields.
Deliverables: signature-registry.OURS-HEAD.json, signature-registry.MERGE-BASELINE.json (= OURS-HEAD 10936 + 38 Mac-only keys = 10974),
sigcheck-merged.sh (copies the merged PhysProof/ into the unit dir and runs the extractor against that baseline; prints findings split OURS / MAC).
Expected on a correct merge: 0 findings touching an OURS key; MAC findings only for Mac declarations deliberately renamed or dropped as duplicates.

## F7 (MEASURED) regenerability facts used by the policy
- .references-db: narrative and plain are parsed from each Lean file's @dashboard block (scripts/scan-references.py:178-203); no content lives only in the DB.
  Collision on entry BorelGradeUnbounded.lean (D: narrative+plain; T: plain only, different text) and T's rewritten StonesTheorem narrative ("pure kernel since session 914")
  are therefore LEAN-HEADER questions, not state-file questions. NOTE for the Lean units: OURS-HEAD's StonesTheorem @dashboard narrative must be checked for stale
  "Mathlib-debt axiom" wording (BASE text says stones_theorem_unconditional is closed "via a case-split against the Mathlib-debt axiom"); UNCHECKED here whether OURS already rewrote it.
- .sorry-db: nodes[] come from @dashboard blocks (scripts/sorry-scan.sh:98-105, 240-246); sorrys[] history is carried over from the existing DB (sorry-scan.sh:485).
  Node id `borel_grade_unbounded` exists on both sides with different body text; resolved by whichever file header survives. `borel_spectral_support` appears only if
  BorelSpectralSupport.lean is kept as a module with its header.
- Rolling windows: retrospective.py:289 keeps last 100; proof-metrics.sh:123 last 100; emission-compliance.py:530 last 50. Precedent 8b0a50c80 committed the FULL union
  past the window (retro 102, metrics 108), so the union files here do the same (104, 106).
- journal-quality.py:510-538 already handles "Nm" keys (s905 fix); push-dashboard.sh:1028-1036 orders N < "Nm" < N+1.
- CODEX branch d9a7e1e9b vs b5dbc9c23: touches no history record (.sorry-db records identical modulo line; .proof-kind-history only re-dates the 912 row;
  .proposals/.roads/.process-experiments unchanged). Nothing to union from it.

## F8 Policy (table: TABLE.csv, 78 rows)
Counts: 59 files -> OURS-HEAD (list: take-ours-head.txt; these currently hold THEIRS' blob in the merge worktree);
4 UNION files (union/, built by build_unions.py, all checks pass: build_unions.out); 2 HAND files (hand/README.md, hand/.mathlib-contributions.json);
4 THEIRS (.proposals.json, .architecture-layers-baseline.json, .progress-observatory.json, data/progress-evidence.json); 3 already-correct OURS-only files; rest out of scope.
WHY OURS-HEAD AND NOT MAIN-DIRTY for regenerables: (1) both precedents took main's COMMITTED side and regenerated at close-out; (2) MAIN-DIRTY is a session-start
snapshot, stale even for OURS (F2), so committing it would record numbers true of no tree; (3) leaving those paths at OURS-HEAD means the fast-forward of main does not
touch them, so the live dirty copies and daemon files in the main checkout survive untouched. THEIRS is wrong for them: its values were computed on the Mac tree
(e.g. .sysmetrics.lock empty, "915 sessions", lean_max_mtime of a Mac file, name-existence critical 52).
FAST-FORWARD NOTE: 4 in-scope paths will differ from OURS-HEAD in the merge commit AND are dirty in the main checkout: .proof-kind-history.jsonl, .retrospective.json,
.proof-metrics-db, README.md. git will refuse to update main over them. The union files already contain every MAIN-DIRTY record (checked), and README's dirt is AUTO-STATE
only, so the dirty copies can be dropped at integration time — but re-run build_unions.py immediately before, because the main checkout is live.

## F9 Regenerators for an honest merged tree (READ, not run)
Before commit, in the worktree, nothing publishing; tracked outputs restored afterwards with `git checkout HEAD -- <file>` unless stated:
 1. full build of the merged tree (other unit) — prerequisite for 4, 6.
 2. sigcheck-merged.sh (no tracked write, no build needed, no emit).
 3. bash scripts/sorry-scan.sh — no emit, 1 lake reference; writes .sorry-db. Expect stats unchanged: open 7, permanent 32, done 649, total 864 records; nodes 458 or 459.
 4. python3 scripts/axiom-closure-census.py --force --summary — needs oleans (lake env lean), ~minutes; writes .axiom-closure-census.json (+ .kernel-sorry-db).
 5. python3 scripts/axiom-stratification.py — no build, no emit. Expect total 147.
 6. make genuine-closure-check; python3 scripts/classify-proof-kind.py; python3 scripts/compute-trust-weighted.py.
 7. python3 scripts/check-architecture-layers.py --gate (needs a fresh .module-import-graph.json: export-module-import-graph.py has 2 emit references — read it first).
 8. python3 scripts/lint-name-existence.py (docs now mention Mac names; any Mac declaration renamed in the merge becomes a dangling referent).
NOT to run inside the merge: scripts/push-dashboard.sh (15 emit refs, network), make end / session, update-claude-context.sh, proposal-queue.py, proof-metrics.sh (writes outside repo paths: 2 refs).
All persistent regeneration then happens once, at local s913 close-out (`make end`), which is also when README/ROADMAP/OPERATIONS/CLAUDE AUTO-STATE get the merged values.

## F10 Public counts (old = BASE/OURS-HEAD committed; D = main checkout; T = THEIRS)
| count | BASE | MAIN-DIRTY | THEIRS | honest merged value |
|---|---|---|---|---|
| done / genuine / specified / axiom-discharged / vacuous | 649/554/21/74/3 | same | same | unchanged unless a ported Mac decl carries a tracked name; derive: sorry-scan + classify-proof-kind on merged tree |
| open / permanent / sorry tokens | 7 / 32 / 39 | same | same | same; derive: sorry-scan |
| tracked sorry records | 864 | 864 | 864 | 864 |
| axioms (stratification total) | 149 | 148 (17:00Z, between the two retirements) | 147 | 147: both lines retired the SAME two (F5); derive: make stratification |
| axiom levels | L2 54·L3 22·L4 72·L5 1 | L2 56·L3 22·L4 69·L5 1 | L2 52·L3 22·L4 72·L5 1 | INFERRED L2 55·L3 22·L4 69·L5 1 (OURS' parser fix 2d51f2aca moves 3 from L4 to L2; Mac did not touch the script). THEIRS' split is NOT the merged truth |
| avg trust | 2.02 | 2.01 | 1.98 | recompute |
| axiom experimental coverage | 40.4% (151 in matrix) | 40.4% | 39.5% (147) | recompute: make axiom-matrix |
| Lean files (AUTO-STATE) | 447 | 448 | 449 | 448 + 1 if BorelSpectralSupport.lean is kept as a module |
| Lean LOC (AUTO-STATE) | 311407 | 312669 (stale) | 313132 | recompute (OURS-HEAD tree alone is larger than T: 316202 vs 314039 by `git show | wc -l` incl. PhysProof.lean) |
| dashboard nodes | 457 | 458 | 459 | 458 or 459 (same condition) |
| sessions completed | 912 | 913 | 915 | 913 local; Mac's three are 913m-915m (numbering unit) |
| signatures tracked | 10701 | 10765 | 10799 | <= 10974 (10936 + ported Mac-only) |
| census scanned / impure / carriers | 20635/739/184 | 20765/737/183 | 20738/735/182 | recompute after build |
| proposals open -> expired | - | - | 3 expired 2026-10-04 | taken from THEIRS |
- [F7 addendum, MEASURED] the grep above over main:StonesTheorem.lean lines 1-60 is recorded in the structured output

## F11 (MEASURED) evidence AGAINST "OURS verbatim" — one stale narrative the Mac line fixed
main:PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean lines 166-167 (module narrative) still read
"closed (session 250) via a case-split against the Mathlib-debt axiom / stones_theorem_bijection_nontrivial_axiom, an axiom-discharged result, not a sorry."
although the same file (line 2834, 3683) says the axiom is a THEOREM since s913. THEIRS rewrote that narrative ("The full correspondence is pure kernel since session 914 ...
The compatibility name stones_theorem_bijection_nontrivial_axiom now names a theorem"). This text flows into .references-db -> dashboard node page.
Action for the Lean/StonesTheorem unit: port the corrected narrative sentence (with local attribution "session 913") onto OURS' file. State-file policy is unaffected.

## STATUS: unit complete. Deliverables: TABLE.csv, take-ours-head.txt, union/ (4 files) + build_unions.py/.out, hand/ (2 files), sigcheck-merged.sh + baselines, store-diff.out.
