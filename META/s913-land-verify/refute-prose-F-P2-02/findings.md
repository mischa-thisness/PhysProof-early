# Refuter findings — F-P2-02 (prose lens)

## RP2-01 (info, KERNEL-CHECKED) — retirement reproduces
Probe lensRP2_01_retired.lean (import PhysProof.Targets.ItFromBitBridge): `#print PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum` prints `theorem ...`;
`#print axioms` → `[propext, Classical.choice, Quot.sound]`; same for `PhysProof.bit_implies_it_unconditional`. rc=0, no sorry.
Root pins confirmed at PhysProof.lean:898-904 (assert_axiom_retired / assert_no_sorry / assert_pure_kernel).

## RP2-02 (info, REASONED) — the cited stale text reproduces, and there is MORE of it than the finding cites
Papers/modules/PhysProof_Targets_ItFromBitBridge.html:
- :150 "We isolate it as a single principled axiom." (not cited by F-P2-02)
- :152 `<div class="thm-open-problem" data-difficulty="hard">` + :153 `<span class="difficulty-badge">hard</span>` — the WRAPPER renders it as an open problem with a "hard" badge (not cited)
- :154-155 the heading "(Mathlib-debt axiom: ...)", "taken as an explicit axiom rather than a hypothesis", "Known approach", "Difficulty", "When it lands, this axiom becomes a theorem and the bridge's only non-elementary dependency is discharged" (cited)
- :191 "The file's one non-elementary dependency is the explicitly labeled Mathlib-debt axiom encoding the supp(E) ⊆ σ(T) direction" (not cited)
.papers-db:664 is the `paper` string of the record `PhysProof/Targets/ItFromBitBridge.lean` (generated_at 2026-05-29, model opus, input_hash c75068d9f40f441c) and carries the same heading text. Both files tracked. HTML unchanged since b0fef32c3 (Phase 3 move).

## RP2-03 (info, REASONED) — the suggested-fix TEXT is accurate on every checkable point
- session 258 origin: git log -S → 16e7ab9ef 2026-04-21 "session 258 ... (+ 2 Mathlib-debt axioms)". ✓
- session 913 retirement: 460a785f1, .session-number = 913. ✓
- statement paraphrase matches the theorem binders at ItFromBitBridge.lean:481-487 (a < b; ∀ r ∈ Ioo a b, (r:ℂ) ∉ T.spectrum; ∀ S ⊆ Ioo a b, E.pvm.proj S = 0). ✓
- proof description: eq_unbOperatorB_of_spectralMeasure (Borel transfer); exists_band_proj_zero_of_mem_resolventSet uses UnboundedOperator.norm_le_of_mem_resolventSet (band vs resolvent bound, BorelGradeUnbounded.lean:1704-1708); proj_Ioo_eq_zero_of_forall_band uses TopologicalSpace.countable_cover_nhdsWithin (:1752). ✓ (omits the all-sets return step, proj_eq_zero_of_subset_of_toBorelPVM — minor)
- "propext, Classical.choice, Quot.sound only": kernel-checked (RP2-01). ✓

## RP2-04 (medium, REASONED — measured) — the suggested fix's MECHANISM ("Regenerate from the record") is under-specified and, read literally, wrong
- `scripts/export-papers-html.py` main() has no per-file filter (only --self-test / --clean): a re-export rewrites all 235 module pages. Measured today by exporting in-process into a scratch dir and `diff -rq` against Papers/modules: exactly two pages change — PhysProof_Validation_CosmologyGravity_BlackHoleShadowTest.html and PhysProof_Validation_FundamentalConstantsTest.html — i.e. the s895 regression (memory project_papers_export_traps) is STILL live; a re-export today regresses both.
- Exporting from the UNFIXED record still emits the stale heading (grep count 1 in the scratch export), so "regenerate" without a record edit changes nothing for this page.
- `python3 scripts/generate-papers.py --dry-run --file PhysProof/Targets/ItFromBitBridge.lean` → "[would generate]": the record's input_hash (c75068d9f40f441c) has drifted from the s913 source, so `make papers` would re-narrate this module through the `claude` CLI (nondeterministic; overwrites any hand-edited `paper` string; the precedent repairs f34063beb / 63b2c9181 left input_hash untouched and so are equally exposed).
- Project precedent for exactly this defect class: f34063beb (2026-09-17) hand-edits the `.papers-db` `paper` string AND the HTML in one commit ("kept in step so a re-export cannot regress it"). That is the mechanism the fix should name.

## RP2-05 (low, REASONED) — the suggested fix's SCOPE is incomplete
The replacement paragraph leaves in place: the `<div class="thm-open-problem" data-difficulty="hard">` wrapper and `difficulty-badge hard` (:152-153, renders as an open problem), ":150 We isolate it as a single principled axiom.", and ":191 The file's one non-elementary dependency is the explicitly labeled Mathlib-debt axiom ...". Same three sites exist in the .papers-db:664 string.

## RP2-06 (medium, REASONED — measured live) — "PUBLISHED" confirmed, and the served source is the RECORD, not the HTML
`scripts/deploy-dashboard.sh:676-696` syncs each `.papers-db` entry to KV as `paper:<path>`; `dashboard/src/api/routes.js:943-952` serves it at `/api/paper?path=<lean path>` (the dashboard modal; coverage audit marks the page `modal_loadable`).
Live fetch 2026-09-29: `curl https://physproof.thisness.us/api/paper?path=PhysProof/Targets/ItFromBitBridge.lean` → HTTP 200, 20230 chars, byte-identical to the `.papers-db` record; stale-site counts in the served text: heading 1, "explicit axiom rather than a hypothesis" 1, "single principled axiom" 1, "one non-elementary dependency is the explicitly labeled Mathlib-debt axiom" 1.
Papers/modules/*.html is the static asset of the root `wrangler.papers.jsonc` worker ("hys-roof"; flagged as an orphan footgun in META/comprehensive-audit-2026-06-10.md:310) — no public URL for it was found in the repo. So the finding's primary LOCATION should be `.papers-db:664` (served), with the HTML as the in-step twin.

## VERDICT — refuted = false (finding reproduces); severity medium stands; fix corrected
Claim true on every axis (retirement KERNEL-CHECKED; stale text present in HTML, record and the live served endpoint). Corrections to the finding:
1. Location: primary `.papers-db:664` (served via KV/`/api/paper`), twin `Papers/modules/PhysProof_Targets_ItFromBitBridge.html`; four stale sites, not one (:150, :152-155 incl. the open-problem wrapper + hard badge, :191).
2. Mechanism: not "regenerate". Exporter has no per-file filter and today regresses two other pages (measured); generator dry-run says `[would generate]` (hash drifted) so `make papers` would re-narrate via the claude CLI. Hand-edit record + HTML in one commit (precedent f34063beb), then republish through the deploy path's .papers-db → KV sync.
3. Text: the proposed paragraph is accurate (sessions 258/913, statement, band-vs-resolvent + countable subcover, kernel three); optionally add the all-sets return step. Replace the `thm-open-problem`/`difficulty-badge` wrapper with `thm-env thm-theorem` (class present in the page CSS).
