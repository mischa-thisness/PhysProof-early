# LEI-B A5/A6 — adversarial verification verdicts (session 891)

> Produced by the s891 build->verify workflow. Each of the three scripts was
> written by one agent and then adversarially verified by a second whose brief
> was to REFUTE the first's report. All three came back SHIP_WITH_FIXES, which
> is the house pattern: every detector this project has audited adversarially
> has come back SHIP_WITH_FIXES and none clean (docs/RIGOR-DETECTORS.md).
> Saved here because the workflow transcript is session-local and these are the
> known defects of three scripts now in the tree.

## Verdict 1: SHIP_WITH_FIXES

- mutation independently reproduced: **True**
- live findings spot-checked at source: **15**

### Must fix (10)

- scripts/check-module-header.py:375-379 — the `first_decl` scan matches DECL_RE against every raw line, including lines inside `/- @dashboard -/` and `/- NARRATIVE -/` blocks. The script already computes exact comment spans in `comment_blocks()` (line 191); filter `first_decl` through them. MEASURED IMPACT: 36 of 405 files have `first_decl_line` inside a comment block; 18 of 74 `after_first_decl` verdicts are false (24.3%); 5 files change classification (PRESENT_LATE -> PRESENT_PARTIAL); credited module headers 86 -> 91; `after_first_decl` 74 -> 56, `header_preamble` 204 -> 217. Confirmed in source: PhysProof/Mathlib/IteratedTensor.lean:26 is the prose 'structure propagated by `Nat.rec` over a bundled carrier.' inside the @dashboard body (block 7-28); PhysProof/Foundations/Awareness/RichClassifier.lean:32 is 'theorem is bfClassify_surjective: …' inside NARRATIVE (18-51); PhysProof/Analysis/SpectralTheory/BorelSpectralMeasure.lean:51 is 'structure a subsingleton, and the mass gap …' inside NARRATIVE (31-58); PhysProof/Foundations/Cognition/CommonModel.lean:101 is 'theorem here is decidable finite combinatorics …' inside NARRATIVE (26-103); PhysProof/Foundations/Metatheory/CompressionIntelligence.lean:66 is 'theorem about minds. "Compression is intelligence" …' inside NARRATIVE (28-97).
- scripts/check-module-header.py:371 — same defect for `IMPORT_RE`: `imports` is built from raw lines. PhysProof/CategoryTheory/CechSetCohomology.lean gets `import_last_line: 53`, which is the prose line 'import graph.** This is the module that four sessions of postmortems' INSIDE the module doc itself (real last import is 47). Consequence: `module_doc_offset_after_imports: -4`, a negative offset that is fed into `module_doc_median_offset_after_imports` (rollup:492), and `template_literal_ok` is computed against a bogus baseline. PhysProof/Foundations/ProofEconomy/LiveRoad.lean gets `import_first_line: 111` ('import path under them.') instead of 114. 2 files affected; `dashboard_above_imports` (403) does NOT flip, but the offset statistics are contaminated.
- tests/fixtures/module-header/ — MISSING NEGATIVE CONTROL for the bug above, and its absence is exactly why the bug survived the author's five mutants. `late-after-decl.lean:3` uses a REAL `theorem t : True := trivial`, so no fixture ever asks whether a DECL_RE match inside a comment block must be ignored. Add a control shaped like my repro: a `/- NARRATIVE -/` block whose prose wraps a line onto `theorem …` / `structure …`, followed by an otherwise-conforming `/-!`. It must classify CONFORMING; today it classifies PRESENT_LATE with reason 'the first `/-!` follows the first declaration'.
- scripts/check-module-header.py:421-423 (`template_literal`) — ZERO fixture coverage. Mutant V2 (`template_literal = False and bool(...)`) leaves the self-test at PASS. This rule alone produces the report's `[IMPOSSIBLE-AS-WRITTEN] … measured 0` row and the summary's claim that the template's literal position 'is achievable in 0 files'. An always-False rule reports the same 0. Nothing certifies it.
- scripts/check-module-header.py:509-549 (`crosscheck()`) — the entire six-row audit cross-check is never called from `self_test()` (594-732) and has no fixture. Mutant V4 (`return []` at the head of the function) leaves the self-test at PASS. The report presents this function's output as the deliverable that 'corrects the audit's headline'.
- scripts/check-module-header.py:399-400 + :274 (`path_title` / `_MODULE_PATH_RE`) — ZERO fixture coverage. Mutant V3 (`path_title = False and bool(...)`) leaves the self-test at PASS. This rule produces the published '42 titles are a dotted module path' number and the honest_limits entry about it.
- scripts/check-module-header.py:298 (`return "untitled", None`) and the classification arm at :412-415 — ZERO fixture coverage. Mutant V7 (`return "module", "synthetic"`) leaves the self-test at PASS. The report singles out a live file classified by this branch (PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean:702, 'the sole untitled block'), so the branch is load-bearing on the corpus and untested.
- scripts/check-module-header.py:165 (`PROVENANCE_RE`) — ONE-SIDED. `conforming.lean` asserts provenance is detected (self_test:634), but no control asserts a body WITHOUT a trailer scores False. Mutant V8 (`re.compile(r"", re.I | re.M)`, matching everything) leaves the self-test at PASS while the corpus number would jump from 0 to 364. Add a negative assertion, e.g. `not res['partial']['provenance']`.
- scripts/check-module-header.py:339 (`start = (import_last or 0)`) — the no-imports path is untested; all nine fixtures carry an `import`. Mutant V9 leaves the self-test at PASS. Low corpus impact today (0 of 405 files lack imports) but it is an untested branch in the position rule.
- scripts/check-module-header.py:745 (`analyse(str(p.relative_to(ROOT)), text)`) — `--dir` pointing outside the repo root raises an unhandled `ValueError: '…' is not in the subpath of '/home/mischa/projects/PhysProof'` and the process exits 1 with no `--gate`. The house rule is exit 0 always unless `--gate`. Guard with a try/except or fall back to the absolute path.

### False positives found (19)

- PhysProof/Analysis/SpectralTheory/BorelSpectralMeasure.lean — reported position `after_first_decl`, reason 'the first `/-!` follows the first declaration (line 51)'. Line 51 is NARRATIVE prose ('structure a subsingleton, …'); real first decl is 105. Correct position: header_preamble.
- PhysProof/Analysis/UnboundedOperator/DiagonalFunctionalCalculus.lean — first_decl 95 is inside the @dashboard block (71-98); real first decl 145. after_first_decl -> header_preamble.
- PhysProof/Computable/HydrogenSpectrum.lean — first_decl 85 inside NARRATIVE (71-89); real 121. CLASS CHANGES PRESENT_LATE -> PRESENT_PARTIAL.
- PhysProof/Foundations/Awareness/RichClassifier.lean — first_decl 32 is 'theorem is bfClassify_surjective…' inside NARRATIVE (18-51); real 135. CLASS CHANGES PRESENT_LATE -> PRESENT_PARTIAL.
- PhysProof/Foundations/CellularAutomata.lean — first_decl 50 inside @dashboard (1-58); real 161. after_first_decl -> after_imports.
- PhysProof/Foundations/Cognition/CommonModel.lean — first_decl 101 is 'theorem here is decidable finite combinatorics…' inside NARRATIVE (26-103); real 236. CLASS CHANGES PRESENT_LATE -> PRESENT_PARTIAL.
- PhysProof/Foundations/ConstructorTheory/ImpossibilityTriangle.lean — first_decl 86 inside a block (42-117); real 198. after_first_decl -> header_preamble.
- PhysProof/Foundations/Holography/AreaTheorem.lean — first_decl 51 inside a block (38-90); real 153. after_first_decl -> header_preamble.
- PhysProof/Foundations/Holography/BekensteinBousso.lean — first_decl 60 inside a block (44-113); real 189. after_first_decl -> header_preamble.
- PhysProof/Foundations/InformationThermodynamics/UltimateLaptop.lean — first_decl 70 inside a block (42-146); real 221. after_first_decl -> header_preamble.
- PhysProof/Foundations/Metatheory/CompressionIntelligence.lean — first_decl 66 is 'theorem about minds…' inside NARRATIVE (28-97); real 249. CLASS CHANGES PRESENT_LATE -> PRESENT_PARTIAL.
- PhysProof/Foundations/QuantumDarwinism/Einselection.lean — first_decl 78 inside NARRATIVE (69-85); real 188. after_first_decl -> after_imports.
- PhysProof/Geometry/FiberBundle/LocalTriviality.lean — first_decl 146 inside @dashboard (1-157); real 298. after_first_decl -> after_imports.
- PhysProof/Mathlib/IteratedTensor.lean — first_decl 26 is 'structure propagated by `Nat.rec`…' inside the @dashboard body (7-28); real 140. CLASS CHANGES PRESENT_LATE -> PRESENT_PARTIAL.
- PhysProof/Physics/Classical/Maxwell.lean — first_decl 126 inside NARRATIVE (116-136); real 148. after_first_decl -> header_preamble.
- PhysProof/Physics/QFT/Axioms/HaagKastler.lean — first_decl 41 inside @dashboard (1-90); real 213. after_first_decl -> header_preamble.
- PhysProof/Targets/SpectralGapUndecidability.lean — first_decl 87 inside @dashboard (1-90); real 250. after_first_decl -> after_imports.
- PhysProof/Validation/FundamentalConstantsTest.lean — first_decl 141 inside @dashboard (1-157); real 208. after_first_decl -> header_preamble.
- PhysProof/CategoryTheory/CechSetCohomology.lean — not a classification FP (verdict `header` is right, by luck: the corrupted range made the intervening-line loop empty) but the emitted `import_last_line: 53` and `module_doc_offset_after_imports: -4` are false values that enter the published offset median.

### Overclaims (7)

- 'module-headers-credited-as-in-place 241 -> 86' — the calibration number the author explicitly nominates as the one that carries the first-run arc. With a comment-aware declaration scan it is 91, not 86, and PRESENT_PARTIAL is 91 not 86, PRESENT_LATE 273 not 278. I re-derived the full corrected rollup: ABSENT 41 / PRESENT_LATE 273 / PRESENT_PARTIAL 91 / CONFORMING 0; positions header 47, header_preamble 217, after_imports 44, after_first_decl 56, absent 41.
- 'the first run was spent on the detector, not the corpus … three bug classes were fixed'. The calibration was real but incomplete: a fourth bug class of the same shape (regexes matched against raw lines instead of comment-filtered lines) survived all 16 hits read and all five mutants, and it is the largest remaining source of wrong verdicts. Reading 16 hits found 0 instances of it because the hits were sampled by classification rather than by reason; I found it by asking, of every file, whether `first_decl_line` lands inside a comment span.
- 'FALSE POSITIVES on `after_imports` are possible … 40 files are flagged that way' — this is the ONLY false-positive class the report discloses, and it is not the one with a measurable rate. The undisclosed class is `after_first_decl`: 18 of 74 verdicts (24.3%) are false. A false-positive rate the report did not disclose is an overclaim by the task's own definition.
- 'Five planted defects each flip the self-test to FAIL naming the right fixture.' True as stated, and I reproduced a sixth independently — but it does not support the implied conclusion that the fixtures certify the rules. Six rules survive mutation untouched: `template_literal_ok` (:421), `title_is_module_path` (:399), the whole of `crosscheck()` (:509), the `untitled` branch (:298), `PROVENANCE_RE` in the negative direction (:165), and the no-imports path (:339). Three of them generate numbers the report publishes.
- 'no file in the tree carries `One-line answer:`, `## Why this matters`, `## Where it breaks` or a `Provenance:` trailer in its module doc.' The 'in its module doc' qualifier saves this literally, but it is misleading for A5's actual purpose. I grepped the whole population: `One-line answer:` 0 files, line-anchored `Provenance:` 0 files, `## Where it breaks` 0 files — all confirmed — but `## Why this matters` appears in 2 files (PhysProof/Foundations/Metatheory/VExpr.lean:36, PhysProof/Targets/YangMillsMassGap.lean:79), both inside the `@dashboard` markdown body, which is precisely the text A5 proposes to LIFT. The lift population already carries one of the six sections in two places and the report reads as though it carries none anywhere.
- 'CONFORMING 0' is correct on this corpus (I verified independently that 0 files carry `One-line answer:` or `Provenance:` anywhere, so no file could conform), but the mechanism that produces it is not sound: my repro shows a fully conforming file being reported PRESENT_LATE because of the prose-declaration bug. The 0 is right for a reason other than the one the linter used, on at least the 5 files whose class the bug changes.
- '`--gate` works (exit 1 on any non-conforming file, verified) … Report-only. Exit status is 0 whatever it finds.' The second half is false in one reachable case: `--dir` outside the repo root crashes at scripts/check-module-header.py:745 and exits 1 with no `--gate` passed.

### Reasons

- INSTRUMENT IS REAL, AND MOST CLAIMS HOLD. `--self-test` PASSes (exit 0). The full run reproduces the author's headline to the digit: 405 files, ABSENT 41 / PRESENT_LATE 278 / PRESENT_PARTIAL 86 / CONFORMING 0; 250 in header position of which 86 are `# Title`; sections title 97, main_definitions 20, main_results 8, one_line_answer 0, why_matters 0, where_breaks 0, Provenance 0. `--gate` exits 1 as claimed and is wired nowhere.
- BOTH CLAIMED INSTRUMENT CHECKS REPRODUCE EXACTLY. I re-derived them independently over all 405 files: 0 disagreements between the walker's first-`/-!` line and a naive `grep`, 0 files called ABSENT that contain a `/-!`, and 0 files hiding a `# Title` module doc behind an earlier section-kind `/-!`. Not decoration.
- MUTATION REPRODUCED ON A DEFECT THE AUTHOR DID NOT PLANT. I copied the script to /tmp/claude-1000/.../scratchpad/v1.py with PYTHONPATH=/home/mischa/projects/PhysProof/scripts, patched `comment_blocks()` so `/--` yields kind="moduledoc" instead of "docstring" (line 231-234), and the self-test flipped PASS -> FAIL naming the right fixture: `FAIL control docstring-only: /-- must not be read as /-!, got CONFORMING (module_doc_count=1)`, plus `FAIL control oracle-agreement docstring-only` and the rollup, exit=1. Baseline on the unmutated copy: PASS, exit=0. A second mutation (V6, nesting `depth += 1` deleted in comment_blocks:261) also flipped, proving the conforming-preamble nested-comment control genuinely reaches its branch.
- NO .lean FILE WAS TOUCHED. `git status --porcelain -- '*.lean'` shows 18 entries, ALL `??` untracked fixtures; zero modifications. The deliverable is untracked as claimed.
- SPOT-CHECK: 6/6 STRATIFIED LIVE HITS ARE TRUE FINDINGS. Opened at the reported line: GaugeQuotient (0 `/-!` in file), LatticeGaugeTheory:244 (`def LatticeSites`) / :540 (`/-! ## Confinement Diagnostics`), RMKSpectralConstruction:131 (`noncomputable instance`) / :167 (section), TrianglePattern:48 (real `# Title`, @dashboard genuinely below the imports), PositionOperatorSpectrum:87 (`/-! ### The essential range …`), SignedRiesz:66 (real module doc, has `## What we prove` not `## Main results`). All accurate.
- BUT A WHOLE UNDISCLOSED BUG CLASS SURVIVES, AND I FOUND IT BY TARGETING RATHER THAN SAMPLING. `analyse()` computes `first_decl` and `imports` by matching regexes against RAW lines, without excluding the comment spans its own walker already knows. Prose inside `@dashboard`/`NARRATIVE` bodies that happens to begin a wrapped line with `theorem`/`structure`/`def`/`instance`/`class`/`import` is read as Lean code. Measured: 36 of 405 files have `first_decl_line` pointing INSIDE a comment block; 18 of the 74 `after_first_decl` verdicts are false (24.3%); 5 files carry the wrong top-level classification; 2 files have a corrupted import line, one producing the nonsense `module_doc_offset_after_imports: -4`.
- THE NUMBER THE AUTHOR SAYS 'CARRIES THE CALIBRATION' IS WRONG. With a comment-aware declaration scan the rollup becomes PRESENT_LATE 273 / PRESENT_PARTIAL 91 / ABSENT 41, header_preamble 217, after_first_decl 56, and credited module headers in header position 86 -> 91. The report's arc is stated as '241 -> 86'; it is 241 -> 91.
- I BUILT A MINIMAL REPRO SHOWING THE BUG CAN SUPPRESS A CONFORMING VERDICT OUTRIGHT. A file with a complete template header (h1 title, all six sections, Provenance trailer, sitting directly after the imports) is reported `PRESENT_LATE`, reason 'the first `/-!` follows the first declaration (line 5)' — line 5 being the prose 'theorem is twoPoint_gap_pos' inside a NARRATIVE block. `missing_sections` is empty. It would be CONFORMING. Repro at /tmp/claude-1000/-home-mischa-projects-PhysProof/14ff1abf-0269-4da7-b7a5-62b915877629/scratchpad/repro/PoisonedByProse.lean.
- SIX RULES HAVE ZERO FIXTURE COVERAGE — proven by mutation, not by reading. Mutants V2 (template_literal always False), V3 (title_is_module_path always False), V4 (crosscheck returns []), V7 ('untitled' credited as a module header), V8 (Provenance regex always matches), V9 (no-imports path) ALL left the self-test at PASS. Three of those rules produce numbers the report publishes as findings.
- REPORT-ONLY DISCIPLINE HOLDS, WITH ONE EXCEPTION: `--dir` pointing outside the repo root raises an unhandled ValueError and exits 1 without `--gate`, violating the house 'exit 0 always' rule.

## Verdict 2: SHIP_WITH_FIXES

- mutation independently reproduced: **True**
- live findings spot-checked at source: **12**

### Must fix (11)

- scripts/lift-module-header.py:411-412 -- the `empty-body` guard has NO fixture and is therefore untested. Proof: copying the script and replacing `if not any(x.strip() for x in prose_raw):` with `if False:` leaves the self-test at PASS 87/87 exit 0, while `python3 <mutant> --file PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean` dies with `IndexError: list index out of range` at line 464 (`first = body[0]`). This is a live reason (2 corpus files: WightmanAxioms.lean and Targets/YangMillsMassGap.lean) guarding an unhandled crash. Add a fixture whose `---` is immediately followed by `-/`.
- scripts/lift-module-header.py:448-450 -- the `code-in-body` guard has NO fixture. Proof: replacing `if bad:` with `if False:` leaves the self-test at PASS 87/87 exit 0. It fires 0 times on today's corpus, so nothing else would catch a regression either. Add a fixture with a real `theorem foo : True := trivial` between the `---` and the `-/`.
- The claims JSON honest_limits item 3 (and scripts/lift-module-header.py:1266-1273, the `lei_lib.py:234 exposition_line normalizer` entry in `downstream_coupling`) is FALSE. It asserts `exposition_line` degrades and that the LEI headline moves the wrong way. Measured with the real `lei_lib.lean_prose_regions` over all 207 planned lifts: `first_exposition_line` changed in 0 of 207 files; `first_moduledoc_line` improved in 168, None->line in 39, degraded in 0. The `---` line the script deliberately preserves is exactly what lei_lib uses for `dashboard_body_line`, so `min()` is unmoved. Delete or invert the claim and the JSON coupling entry.
- Undisclosed blind spot, absent from all 11 honest_limits: the script is blind to the other two invisible prose carriers in this corpus. `header_zone_has_moduledoc` (scripts/lift-module-header.py:328-357) only scans AFTER the last import, so a `/- ... -/` preamble above `@dashboard` and a `/- NARRATIVE -/` block below it are both unseen. Measured over the 207 planned lifts: 64 files where the NARRATIVE block has more characters than the body being lifted, 29 where a `#`-headed preamble does, 93 (45%) where at least one does. Worst cases: Analysis/SpectralTheory/RMKSpectralConstruction.lean lifts 131 chars and leaves 29,318 invisible; Util/AssertNotAxiom.lean and Physics/QFT/Axioms/CausalStructure.lean lift 3-line stubs that merely restate `label:`/`desc:`. Read in full to confirm: DiagonalEigenstatesOnHilbertBasis.lean lines 1-29 (a 29-line `#`-headed preamble) and MomentumOperatorSpectrum.lean lines 1-44 (a 44-line one). The apply would leave 93 files with a thin module doc above a richer invisible one.
- scripts/lift-module-header.py:807-808 and the fixture body at 809-827 -- fixture `f_closer_inline.lean` does not exercise the path its comment documents. The comment claims the `@dashboard` `-/` shares its line with prose; in fact `find_block_end` terminates the block at line 5 on the YAML line `desc: The -/ is not alone on its line`, and the prose line carrying the real inline terminator is never reached. Verified by instrumenting `find_block_end` on the fixture (d_open=0, d_end=5). Either fix the fixture (remove `-/` from the `desc:` value) or correct the comment to say it tests a `-/` inside a YAML value.
- scripts/lift-module-header.py:166 -- the `nested-comment-hazard` glossary string reads "body has unbalanced `/-` / `-/`", but the rule at line 431 is `if n_open or n_close:` and fires on ANY token regardless of balance; the author's own comment at 414-428 states balance is deliberately not enough. That wrong string is printed in the human summary for all 40 corpus hits and is written into the JSON `skip_reason_glossary`, mislabelling files the report elsewhere describes as balanced. Reword to "body contains a nested `/-` or `-/` token".
- scripts/lift-module-header.py:322-323 -- stale figure in the shipped docstring: "reported 291 files 'already documented' against 46 real ones". The real value is 90 (confirmed by the live run and by the claims JSON, which says 90). Correct 46 to 90.
- scripts/lift-module-header.py:1155-1160 -- in `--file` mode `errors` is hardcoded to `[]` even when the read fails and a `read-error` skip is appended, so `--gate` (line 1284) cannot exit 1 on a read error for a single file. It works only in directory mode via `run()` at line 588. Populate `errors` in the `--file` branch too.
- scripts/lift-module-header.py:596-601 -- `--limit` sets `p['reason'] = 'over-limit'`, a code absent from `SKIP_REASONS` (lines 158-174), so the summary prints an empty gloss and the JSON `skip_reason_glossary` cannot explain it. Add it to SKIP_REASONS or reuse an existing code.
- scripts/lift-module-header.py:429 -- `also = []` is assigned and never read anywhere in the function; dead code left from an earlier revision. Remove it.
- Coverage gap on the path the author proposes as the real fix: `--mode mirror` is exercised by exactly one fixture (a_clean_lift.lean, scripts/lift-module-header.py:1031-1049) with no negative control and, crucially, no placement assertion -- the `move` positives assert `/-! is the first thing after the imports` at line 981 but mirror asserts only lift / no-violation / I2 / body-preserved / `/-!` present / idempotent. My M-F mutant (mirror inserting BEFORE the last import, which is illegal Lean) flipped only incidentally via the idempotence check, not via a placement check. Add the same placement assertion to the mirror block. Also note mirror duplicates the prose into two places that can then drift, which the report does not mention.

### Overclaims (6)

- honest_limits item 3: 'The lift would make the LEI instrument's own headline number move the WRONG way ... moduledoc_line improves, exposition_line degrades.' Could not reproduce, and the opposite is measured. Over all 207 planned lifts with the real lei_lib.lean_prose_regions: first_exposition_line changed in 0 files, first_moduledoc_line improved in 168 / None->line in 39 / degraded in 0. Presented in the same register as the genuinely measured numbers.
- first_run.headline and the PASS banner imply the fixture set is two-sided across the rule set; it is not. The self-test's own line reads '9 fixtures (3 positive, 6 negative)' but only 6 of the 15 SKIP_REASONS have any fixture. `empty-body` (a live reason, 2 corpus files, masking an IndexError) and `code-in-body` both survive neutralization with a fully green self-test.
- mutation_proof states 'Four mutants, each ... proving a different fixture load-bearing.' True for the four chosen, but the set was selected around rules that already had fixtures; it does not establish what the report implies about the guard set as a whole. Two of the six rules I probed are decoration.
- sample_verdicts lists f_closer_inline's real-corpus analogue but the FIXTURE by that name does not reach the documented branch: the block terminates on the YAML `desc:` line at line 5, not on the prose line at line 9. The self-test check passes for a reason the report does not state.
- honest_limits claims prose quality is the only editorial residue ('some of the 207 lifted headers will need an editorial pass afterwards'), citing AssociatedBundle.lean's `-- gemini-suggest:` annotations. The larger editorial fact is unstated: for 93 of 207 files the tool lifts the smaller of two invisible expositions, so the apply degrades rather than improves the header story on 45% of its own targets.
- Minor, inside the shipped artifact rather than the JSON: scripts/lift-module-header.py:322-323 says the header-zone bug reported '291 files against 46 real ones'; the real figure is 90, which the claims JSON itself states.

### Reasons

- REQUIREMENT 7 PASSED: `git status --porcelain -- '*.lean'` returns 0 modified .lean files, re-checked after every experiment including a full 207-file --apply (confined to a throwaway tree). Only 18 untracked fixtures exist, 9 from this script's --keep-fixtures and 9 from the sibling check-module-header.py.
- Self-test re-run: PASS, 87 checks, 9 fixtures, exit 0 -- exactly as claimed. Corpus run reproduces the headline byte-for-byte: 405 seen, 207 lift, 198 skip (90 already-has-module-doc / 64 no-separator-body / 40 nested-comment-hazard / 2 closer-not-own-line / 2 empty-body), 0 invariant violations, 0 read errors.
- MUTATION INDEPENDENTLY REPRODUCED with 6 mutants under /tmp/claude-1000/.../mut/, none of them the author's four. M-A neutralized ONLY the closer-not-own-line rule (line 386) -> exit=1, `FAILED fixture=f_closer_inline.lean check=skip reason is closer-not-own-line`. M-C neutralized ONLY the depth-0 import anchor (lines 392 + 396-399) -> exit=1, `FAILED fixture=i_quoted_import.lean check=/-! is the first thing after the imports detail='/- NARRATIVE'`. M-E dropped the `---` fence from the splice (lines 480-482) -> exit=1, 7 of 48 checks fail with I1-round-trip AND I3-yaml-invariance both firing. The invariants are load-bearing, not decoration.
- VERIFIED HARDER THAN THE AUTHOR DID, and it held. The node.body coupling reproduces to the character (Adjoint 2013->0, Brainfuck 1848->0, ClusterExpansion 2171->0, AssociatedBundle 1785->0; --mode mirror preserves all four). The YAML claim I re-ran at full scale rather than the author's 7 files: full 405-file population copied to a throwaway tree, all 207 actually --apply'd, real `bash scripts/dashboard-yaml-lint.sh --summary` gives `405/405 valid, 0 errors, 4 warnings` identical before and after.
- The placement erratum is independently corroborated: the sibling LEI instrument's own report records `dashboard_above_imports: 403` against this script's docstring claim of 403 of 405.
- The lift genuinely achieves its positional goal. Running the sibling `check-module-header.py` analyser over the lifted tree: position `header` 46 -> 247, `absent` 41 -> 2, `after_first_decl` 74 -> 42, classification `PRESENT_LATE` 278 -> 119. (CONFORMING stays 0 both ways, since that needs the section template the lift does not create -- context, not a defect.)
- TWO GUARDS ARE DECORATION. M-B neutralized ONLY the `empty-body` rule -> self-test stays PASS 87/87 exit 0, yet the mutant CRASHES with `IndexError: list index out of range` at line 464 on the real file PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean. M-D neutralized ONLY the `code-in-body` rule -> PASS 87/87 exit 0. Neither rule has any fixture, and the PASS line advertising '9 fixtures (3 positive, 6 negative)' covers only 6 of the 15 SKIP_REASONS.
- AN HONEST_LIMIT IS FACTUALLY FALSE, not merely unverified. Measured with the real `lei_lib.lean_prose_regions` over all 207 planned lifts: `first_exposition_line` CHANGED IN 0 FILES, `first_moduledoc_line` improved in 168, went None->line in 39, degraded in 0. The mechanism is the script's own `---` preservation, which pins lei_lib's `dashboard_body_line`. The claim was stated in the same measured register as the verified numbers.
- A MATERIAL BLIND SPOT IS UNDISCLOSED across all 11 honest_limits. The docstring's motive (lines 23-25) is that dashboard prose is invisible to hover and doc-gen, but `@dashboard` is one of three invisible prose carriers in this corpus. In 93 of 207 planned lifts (45%) the script moves the SMALLER block: 64 files where a `/- NARRATIVE -/` block is larger than the lifted body, 29 where a `#`-headed `/-` preamble is larger. RMKSpectralConstruction.lean lifts 131 chars and leaves 29,318 invisible; AssertNotAxiom.lean lifts a 3-line stub restating `desc:` while a 20-line NARRATIVE stays dark.
- 12 findings spot-checked by opening real source, 0 mechanically false positives. Read in full: Adjoint.lean (diff, 42 prose lines move verbatim), Validation/Consistency.lean (diff), DiagonalEigenstatesOnHilbertBasis.lean, MomentumOperatorSpectrum.lean, RMKSpectralConstruction.lean, Util/AssertNotAxiom.lean, CausalStructure.lean, CapstoneVacuityAudit.lean; plus 4 skips traced to their branch (WightmanAxioms empty-body at lines 24-25, UnitaryBundleLiftStatementAudit closer-not-own-line, NonlocalRealism + TrianglePattern already-has-module-doc). The transform itself is correct everywhere I looked; the defects are in coverage and in the report's self-description.
- NEGATIVE-CONTROL TRACE (the s859 lesson) found one fixture that does not exercise its documented path. I instrumented find_block_end on each negative fixture: for f_closer_inline.lean the dashboard block terminates at line 5 on the YAML line `desc: The -/ is not alone on its line`, NOT at line 9 where the prose shares the terminator. The rule still fires, so the check is load-bearing, but the scenario the fixture comment describes is never reached.
- Not a REJECT: nothing was written to the tree, the invariants demonstrably work, the two headline empirical claims (node.body, YAML) survived a harder re-run than the author's, and shipping unapplied was the right call. Not a SHIP: two untested guards (one masking a live crash), one false honest_limit, and a 45% blind spot the report does not name.

## Verdict 3: SHIP_WITH_FIXES

- mutation independently reproduced: **True**
- live findings spot-checked at source: **24**

### Must fix (11)

- scripts/check-insider-density.py:255 - `lean_blocks`' inner `while i < n:` never executes for an empty line (n=0), so blank lines produce no segment and `"\n".join(segments)` at line 298 erases every paragraph break. Repro: `lean_blocks('/-- **T.**\n\nbody s498\n-/')['blocks'][0]['text']` -> `'- **T.**\nbody s498\n'` (no `\n\n`); indent the blank line by one space and the break survives. Consequence: `first_sentence`'s `PARA_RE` split at line 334 is dead for the commonest docstring form, and 19 of 755 id_in_first_sentence rows are false from this cause alone. Confirmed live: PhysProof/Geometry/FiberBundle/UnitaryBundleLift.lean:2947 and PhysProof/Geometry/FiberBundle/Connection.lean:1802.
- scripts/check-insider-density.py:308 - `SENT_END_RE`'s lookahead `(?=[*_`\"“(\[]*[A-Z])` requires an uppercase letter after the terminator, but this corpus routinely writes `**Bold title.** `lowercaseIdentifier` ...`, so the first sentence swallows sentence 2. Combined with the line-255 bug, 30 of 755 (4.0%) id_in_first_sentence rows are false. Confirmed FPs: PhysProof/Geometry/FiberBundle/MatrixHorizontalLift.lean:1949, MatrixHorizontalLift.lean:1202, PhysProof/Geometry/FiberBundle/UnitaryBundleLift.lean:1692, PhysProof/Geometry/FiberBundle/PlanarConnectionC1.lean:77, PhysProof/Foundations/Metatheory/CompressionIntelligence.lean:711.
- scripts/check-insider-density.py:98 - the `package_code` pattern `\b(?:LEI|EW|MORE|RSI|PLG|CMCB)-[A-Za-z0-9]{1,6}\b` collides with ELECTROWEAK, the single most common physics abbreviation in the Validation tree. Three wholly-false rows, each with NO other id: PhysProof/Validation/ParticlePhysics/AsymptoticFreedomTest.lean:448 (`EW-fit` band), AsymptoticFreedomTest.lean:462 (`EW-fit`), PhysProof/Validation/ParticlePhysics/HiggsTest.lean:359 (`EW-review` = the PDG Electroweak Review, eq. 10.24). A fourth row (HiggsTest.lean:359 over_one_id) has its count inflated 3->4. Drop `EW` or require the package suffix to be a digit run.
- scripts/check-insider-density.py:95-96 - `bucket_code` matches an EXTERNAL paper's assumption labels. PhysProof/Foundations/Cognition/CommonModel.lean:200 is flagged `over_one_id` on ids `d1a`,`d2a`, which are the 2017 Common Model of Cognition consensus statement's assumptions quoted from Steine-Hanson, Koh & Stocco (2018) - not PhysProof reform buckets. Those two tokens are the ONLY thing pushing that docstring over the <=1 budget, so the row is 100% false. `not_measured` only admits that BARE codes are missed; it never admits suffixed foreign-literature collisions.
- scripts/check-insider-density.py:1404-1407 - the `NEG b4.js` negative control is decoration and does not test what the report says it tests. Its fixture string `'data:image/png;base64,IEt4Hj+A2o/...'` contains no space, so `is_display_text` (line 589, `" " not in s`) rejects it before `token_report` is ever called; the bucket_code lookarounds are never reached. PROVEN: I copied the script to /tmp/claude-1000/.../adv/MYF_bucket_lookaround_off.py, replaced the pattern with the lookaround-free `r"[A-D](?:\d|1\d|20)[a-cx]"`, and `--self-test` still printed '61 checks, 0 failed' / PASS / exit 0. This directly contradicts detector_bugs_found #9. Fix the FIXTURE (embed the data: URI in a spaced string, e.g. `'the icon <img src="data:image/png;base64,..."> renders inline'`), not the report.
- scripts/check-insider-density.py:153-166 - the `EXPANSIONS` table has no fixture. Mutant `EXPANSIONS = {}` -> '61 checks, 0 failed' / PASS / exit 0, because acro2 ('A projection-valued measure (PVM)') and acro3 ('bosonic commutation law (CCR)') both clear through the parenthetical branch at lines 182-185. First-run bug #6's fix (GUP = Grand Unified Proof, not generalized uncertainty) is therefore untested. Add a fixture whose ONLY expansion is prose, e.g. `'The grand unified proof pillar. Open GUP for the dependency graph.'`.
- scripts/check-insider-density.py:825-826 - `UI_EXCLUDE_RE` has no fixture. Mutant replacing it with a never-matching pattern -> '61 checks, 0 failed' / PASS / exit 0, because `self_test()` never calls `run()` and so never exercises ANY path-selection logic. First-run bugs #10 and #11 (the `dashboard/src/assets/` exclusion, credited with removing 11 false 'UI violations' from field-essay.js) have zero regression cover. Add a fixture that calls `run()` over a tiny temp tree, or at minimum assert `UI_EXCLUDE_RE.search('dashboard/src/assets/field-essay.js')`.
- scripts/check-insider-density.py:605-618 - `is_reader_prose` has no fixture. Mutant with `return True` as its first line -> '61 checks, 0 failed' / PASS / exit 0. This function sets the `ui_string` density denominator that the summary table prints (3,318 items / 43,505 words / 0.96 per 1000), so a reported headline figure is entirely untested.
- scripts/check-insider-density.py:715-722 and the summary row at line 1078 - the `ui_string` table row prints `tokens 42` beside `viol 36`, but the two come from DIFFERENT populations: violations are emitted for any `is_display_text` piece (line 717) while tokens/words are bumped only for `is_reader_prose` pieces (line 715-716). 6 of the 36 violations sit on strings contributing nothing to the 42 - client-app.js:1195 ('GUP Pillar Paper'), :2108 ('GUP paper'), :6406 ('PVM Bridge'), :6431 ('PVM Integration'), :6439 ('PVM-POVM Bridge'). Either footnote the row or count both populations.
- scripts/check-insider-density.py:667-668 - `/- PLAIN ... -/` blocks are an undisclosed blind spot. `PLAIN` is listed in `BLOCK_TAGS` (line 239) but has no entry in the surface map, so it falls through `.get(tag or '', 'lean_block')` into `lean_block` = UNSPECIFIED: 656 items, 337 tokens, neither governed nor exempt, and absent from `not_measured`. PLAIN blocks are the Plain-Language Gloss and ARE reader-facing per docs/PLAIN-LANGUAGE-PROTOCOL.md. Same silence covers `lean_linecomment` (823 tokens). The summary's 'EXEMPT tokens 1209' quietly omits these 1,160 UNSPECIFIED tokens, so no printed total accounts for them.
- scripts/check-insider-density.py:728 - `PLAIN_DIV_RE` is defined and never used anywhere in the file. Dead code; delete it or wire it.

### False positives found (12)

- PhysProof/Validation/ParticlePhysics/AsymptoticFreedomTest.lean:448 - id_in_first_sentence, sole id `ew-fit`. Docstring is `/-- alpha_1^-1(M_Z) in the GUT-normalized EW-fit band [55, 65]. -/`. EW = electroweak, not the EW-13 package code. 100% false.
- PhysProof/Validation/ParticlePhysics/AsymptoticFreedomTest.lean:462 - id_in_first_sentence, sole id `ew-fit`. Same cause. 100% false.
- PhysProof/Validation/ParticlePhysics/HiggsTest.lean:359 - id_in_first_sentence, sole id `ew-review`. Source reads 'the PDG 2025-update / PDG 2026 constants-table (Table 1.1) and EW-review (eq. 10.24) evaluation'. That is the PDG Electroweak Review. 100% false. (The over_one_id row on the same line survives on s724/s725/s726 but its count is inflated 3->4.)
- PhysProof/Foundations/Cognition/CommonModel.lean:200 - over_one_id, ids `d1a`,`d2a` and nothing else. Source: 'The 2017 consensus statement allows *several* perception and motor modules (assumptions D1a, D2a: ...)' - the Common Model of Cognition's own assumption labels, quoted from Steine-Hanson, Koh & Stocco (2018). Not PhysProof bucket codes. 100% false.
- PhysProof/Geometry/FiberBundle/UnitaryBundleLift.lean:2947 - id_in_first_sentence. First sentence is the bolded title, then a BLANK LINE, then the paragraph carrying s876/s878. False - and the author's own sample_verdicts calls this line a TRUE FINDING without separating it from the (true) over_one_id twin.
- PhysProof/Geometry/FiberBundle/Connection.lean:1802 - id_in_first_sentence on `s788`. Source: 'The identity element is always in the holonomy group (from the constant loop).' then a blank line, then '**WARNING VACUOUS AS OF SESSION 788 ...'. False on both counts (blank line erased AND the next char is `*` not `[A-Z]`).
- PhysProof/Geometry/FiberBundle/MatrixHorizontalLift.lean:1949 - id_in_first_sentence on `s863`. '**The witness exists, with a speed bound.** `exists_restSchedule` (s863) plus ...' - s863 is in sentence 2; the splitter did not fire because the next token is a backticked lowercase identifier.
- PhysProof/Geometry/FiberBundle/MatrixHorizontalLift.lean:1202 - id_in_first_sentence on `s854`. Same shape.
- PhysProof/Geometry/FiberBundle/UnitaryBundleLift.lean:1692 - id_in_first_sentence on `s864`. Same shape.
- PhysProof/Geometry/FiberBundle/PlanarConnectionC1.lean:77 - id_in_first_sentence on `s888`. First sentence ends at 'the "C" of C1.'; 's888 U4 amendment:' begins sentence 2 with a lowercase `s`.
- PhysProof/Foundations/Metatheory/CompressionIntelligence.lean:711 - id_in_first_sentence on `s735`. Same bold-title-then-backtick-identifier shape.
- POPULATION RATE (measured, not sampled): 30 of 755 id_in_first_sentence rows (4.0%) clear once the dropped blank line is restored and a normal sentence boundary is honoured; 19 of those clear on the blank-line fix alone. Plus 3 EW- rows and 1 CommonModel row = at least 34 of 1,156 (2.9%) false, entirely undisclosed.

### Overclaims (7)

- 'The number is trustworthy because I opened 20+ live hits ... and found 14 detector bugs doing so' - the 1,156 figure carries an undisclosed false-positive rate of at least 2.9% (34 rows), from three causes the first-run pass missed: the dropped blank line in `lean_blocks`, `EW-` = electroweak, and foreign-literature bucket labels.
- sample_verdicts: 'PhysProof/Geometry/FiberBundle/UnitaryBundleLift.lean:2947 -> TRUE FINDING (s876 + s878)'. Two rules fired at that line. `over_one_id` is true; the `id_in_first_sentence` twin is FALSE - the ids sit in the second paragraph, after a blank line. The hits_read audit did not separate rules on a shared line, which is exactly where this detector's largest FP class hides.
- detector_bugs_found #9 asserts the base64 lookarounds in `bucket_code` are a landed fix pinned by 'NEG b4.js'. They are not pinned: I stripped the lookarounds and the self-test stayed at 61 checks / 0 failed / exit 0, because the fixture string has no space and dies at `is_display_text`'s `" " not in s` guard first. The fix may be correct; nothing tests it.
- summary: 'the two families A6 names that lei_lib lacks (internal bucket codes, project acronyms) are declared in this script'. THREE extra pattern families are declared in `EXTRA_PATTERNS` (lines 95-103): `bucket_code`, `package_code`, `session_caps`. The undeclared third one, `package_code`, is the source of 3 of the false rows. 'subtracting them lands back on the s889 audit's numbers exactly' is therefore not checkable from the report's own account.
- mutation_proof: 'THIRTEEN planted defects, each ... ALL exit 1'. I do not dispute the thirteen (M1/M2 flip on my own copy by inspection of the same code paths), but the battery is skewed toward branches that were already covered. Four rules I picked instead - `is_reader_prose`, `EXPANSIONS`, `UI_EXCLUDE_RE`, the `bucket_code` lookarounds - all survive mutation untouched, and three of them are the claimed fixes for first-run bugs #6, #9 and #10/#11. The self-test never calls `run()`, so no path-selection or corpus-assembly logic is covered at all.
- first_run.arc '1336 -> 1166 -> 1187 -> 1161 -> 1156 across five fix rounds' - NOT REPRODUCIBLE. No artifacts of the intermediate rounds remain in the tree, so I can neither confirm nor refute the arc. Only the terminal 1,156 is verifiable, and that one does reproduce exactly. Recording this as unverified rather than as a finding.
- honest_limits omits `/- PLAIN -/` blocks entirely. They are reader-facing (docs/PLAIN-LANGUAGE-PROTOCOL.md) yet fall into an UNSPECIFIED `lean_block` bucket (656 items, 337 tokens) that is neither governed, exempt, nor listed in `not_measured` - alongside `lean_linecomment` (823 tokens). The printed 'EXEMPT tokens: 1209' silently excludes 1,160 tokens that no total accounts for.

### Reasons

- The script does what the report says structurally. I read all 1,476 lines. `violations.append` occurs in exactly three places (lines 653, 658, 718, 765) - all inside the three GOVERNED branches - so the claim that the seven EXEMPT surfaces are 'structurally unable to produce a violation' is TRUE, and the self-test pins it with `check(v['surface'] in GOVERNED, ...)` at line 1434. Vocabulary is imported from `lei_lib.INSIDER_PATTERNS` at line 77, not restated. `lei_lib.py` is unedited (git shows only `.insider-density-report.json` and `scripts/check-insider-density.py` untracked).
- Self-test passes as claimed: `python3 scripts/check-insider-density.py --self-test` -> '61 checks, 0 failed' / PASS / exit 0, in 0.06s.
- Every headline number reproduces EXACTLY on my own run: 1,156 violations = 1,092 lean_docstring (755 id_in_first_sentence + 337 over_one_id) + 36 ui_string + 28 glossary_body; drivers 966 hard_id_only / 107 acronym_only / 83 mixed; 1,209 exempt tokens; Lean all-prose 4,861 tokens / 43.2% inside `/--`. Two `--json` runs are byte-identical modulo `generated`.
- Report-only compliance verified: default exit 0, `--gate` exit 1, zero references in the Makefile (unwired as claimed). The ONLY write in the whole file is `OUT_JSON.write_text` at line 1462 - no shutil, no unlink, no other open(...,'w'). It cannot touch a .lean file.
- MUTATION REPRODUCED INDEPENDENTLY. I planted six defects the author did not plant. Two flipped: `MYA_over_one_id_off` (`tr['hard_total'] > 1` -> `> 999`, neutralizing ONLY the <=1-id budget and leaving the first-sentence rule intact) -> exit 1, 3 FAIL naming 'POS bad.lean: >1 id in a docstring must be flagged' / 'POS two.lean: two ids in one docstring breaks the <=1 budget'; and `MYB_weak_unit_off` (`WEAK_KINDS = ()`) -> exit 1, 1 FAIL naming 'NEG u1.lean: a bare U2 (unitary operator) must not be a violation'. Baseline scratch copy M0 with real lei_lib on PYTHONPATH: PASS / exit 0.
- BUT FOUR of my six mutations did NOT flip, so those rules are decoration: `is_reader_prose` -> `return True`; `EXPANSIONS = {}`; `UI_EXCLUDE_RE` neutered; `bucket_code` lookarounds stripped. All four -> '61 checks, 0 failed' / PASS / exit 0. Three of the four are claimed fixes for named first-run bugs (#6, #9, #10/#11).
- UNDISCLOSED FALSE POSITIVES, measured not guessed: at least 34 of the 1,156 rows (2.9%) are false. 30 of 755 id_in_first_sentence rows (4.0%) come from a structural segmentation bug plus a too-strict sentence lookahead; 3 rows come from `package_code`'s `EW-` alternative matching ELECTROWEAK; 1 row comes from `bucket_code` matching a foreign paper's assumption labels. The report discloses none of this and its summary calls the number 'trustworthy'.
- The root cause of the largest FP class is a genuine bug nobody found: `lean_blocks`' inner `while i < n:` (line 255) never runs for a truly-empty line (n=0), so blank lines emit no segment and `b['text']` loses every paragraph break. I proved it: `lean_blocks("/-- **T.**\n\nbody s498\n-/")['blocks'][0]['text']` == `'- **T.**\nbody s498\n'`. That makes `first_sentence`'s `PARA_RE` guard (line 334) dead code for the commonest paragraph form in the corpus. Indenting the blank line by one space restores it - which is why the FX_LEAN_SENTENCE fixture passes for the wrong reason (SENT_END_RE rescues it, PARA_RE is never exercised).
- This falsifies one of the author's own hits_read verdicts. `PhysProof/Geometry/FiberBundle/UnitaryBundleLift.lean:2947` is listed as 'TRUE FINDING (s876 + s878)'. Two rules fired on that line. The `over_one_id` row is true; the `id_in_first_sentence` twin is FALSE - the docstring's first sentence is the bolded title `**The `O(e^2)` bound on a square, from the connection alone.**`, followed by a blank line, and s876/s878 live in the next paragraph.
- I spot-checked 24 live hits by opening the real source at the reported line. Line numbers are exact - `grep -n` confirms 's647 regression' at client-app.js:3571, 'axiom retired s314' at :17433, 'REFUTED s800' at :18174, so first-run bug #1 really is fixed. 13 were true findings, 11 were false (but my sample was adversarially stratified toward suspect kinds, so the population rate is the measured 2.9%, not 11/24).


---

## s892 execution notes

### Landed

- **must-fix 1 + 2 + 3** (`check-module-header`): `DECL_RE` / `IMPORT_RE` now
  consult the comment spans the script was already computing. Rollup corrected
  to PRESENT_LATE 273 · PRESENT_PARTIAL 91, reproducing the verifier's
  independent re-derivation exactly. New `prose-decl-in-comment` control, made
  load-bearing for BOTH halves after two decorative attempts (v1 indented the
  prose and both regexes anchor at column 0; v2 put the fake `import` before
  the real one so `import_last` never moved).

### Investigated and deliberately NOT changed

- **`check-insider-density:255`, the blank-line erasure.** The defect is real
  and reproduces exactly as reported:
  `lean_blocks('/-- **T.**\n\nbody s498\n-/')` returns `'- **T.**\nbody s498\n'`.
  But **the bug is in `lei_lib.lean_prose_regions`, not here** —
  `L.lean_prose_regions` on the same input returns the same blank-line-erased
  blob. `check-insider-density`'s own self-test carries an oracle requiring its
  segmentation to reproduce `lei_lib`'s docstring blob *exactly*, so a local
  fix turns the self-test red on three real files. That oracle is pinning
  bug-compatibility with the shared library, and the right repair is in
  `lei_lib`, where every LEI consumer would get it.

  **Blast radius measured so the next session does not have to.** The LEI
  insider-density metric is tokens per 1000 *words*; a blank line contributes
  neither. Over the whole corpus: 501,825 docstring words, 1,424 insider
  tokens, 2.838 per 1000 — and inserting newlines anywhere leaves both counts
  bit-identical. So fixing `lei_lib` does **not** move `pexp-889-01`'s
  baseline. What is *not* yet measured is the effect on `lean_prose_regions`'
  other, line-based consumers (`first_exposition_line`, the lifter's
  `header_zone` scan), and that is the remaining question.

  Left reverted rather than shipped half-fixed: a red self-test would be worse
  than a disclosed false-positive rate, and weakening the oracle to make a
  local fix pass is the wrong direction on a control that exists to keep two
  instruments measuring one corpus.

- **`:308` `SENT_END_RE`** is downstream of the same erasure and should be
  re-measured after it, not before.

### Landed (continued, s892)

- **`lift-module-header` — the retracted `exposition_line` coupling.** The
  claim the verifier refuted was still being written into
  `.module-header-lift.json` on every run, three surfaces after I had
  retracted it in prose. The entry now records the retraction and asserts no
  coupling.
- **`lift-module-header:322` — stale figure.** "291 files against 46 real
  ones" corrected to 90, the number the same artifact's own `skip_reasons`
  reports.
- **`lift-module-header:166` — a rule described more strictly than it
  behaves.** The `nested-comment-hazard` glossary said "unbalanced"; the rule
  fires on any nested token, which the author's own comment says is
  deliberate. The prose was wrong, not the code.
- **`lift-module-header:1155` — a gate whose input was constant.** `--file`
  mode hardcoded `errors = []`, so a read failure produced a skip `--gate`
  could never see. Now `--file <nonexistent> --gate` exits 1 (was 0);
  mutation-proved.
- **`lift-module-header` — the two unfixtured guards.** `empty-body` and
  `code-in-body` now have positive controls; self-test 87 → 97 checks, 9 → 11
  fixtures. `empty-body`'s mutant flips by crashing with the exact
  `IndexError` at `plan_file:475 first = body[0]` that the guard exists to
  prevent.

### Still open (as of s893)

The remaining ~22 must-fixes, chiefly: `check-insider-density`'s `EW-` /
ELECTROWEAK collision and the external-paper `bucket_code` matches (both
produce wholly-false rows), the sentence-splitter defect downstream of the
`lei_lib` blank-line bug, and the six `check-module-header` rules the verifier
found surviving mutation untouched (`template_literal_ok`, `title_is_module_path`,
the `untitled` branch, `PROVENANCE_RE`, and the whole `crosscheck()` function,
which is never called from `self_test()`).

---

## s894 execution notes

**Every remaining must-fix on `check-insider-density` and `check-module-header`
is now landed. The open set is the `lift-module-header` half plus one
`check-module-header` branch.**

### Landed (s894) — `check-insider-density` + the shared `lei_lib`

| Must-fix | What was done | Corpus effect |
|---|---|---|
| v3 #1 `:255` blank-line erasure | Fixed in **`lei_lib.lean_prose_regions`**, the shared library, with the sibling in `lean_blocks` in the same commit — its oracle went red the moment lei_lib moved, which is the job that oracle exists for | 1152 → 1133, exactly **19** rows, 0 added — reproducing the verifier's independent prediction to the digit |
| v3 #2 `:308` `SENT_END_RE` | Re-measured **after** the blank-line fix as instructed; widened the opener to a backticked lowercase identifier or a bare session id, **only after a true `.!?` terminator** | 1133 → 1125, **8** rows, 0 added, every one read at source |
| v3 #4 external `bucket_code` | Curated to `("D3a","D3b")` — the file's own `PROJECT_ACRONYMS` philosophy, applied to the one place it had departed from it | 1153 → 1152, exactly the CommonModel row |
| v3 #5 `NEG b4.js` decoration | Fixture rebuilt around a **short base64 fragment in prose**, the only reachable shape | none (control) |
| v3 #6 `EXPANSIONS` no fixture | `e1.lean`: prose-only expansion, the one shape the parenthetical branches cannot reach | none (control) |
| v3 #7 `UI_EXCLUDE_RE` no fixture | Direct two-sided assertion on the constant; the `run()`-wiring gap is **named, not closed** | none (control) |
| v3 #8 `is_reader_prose` no fixture | `prose.js`: asserts the exact published word count (12, not 14) | none (control) |

Self-test **61 → 78 checks**. Cumulative: **1156 → 1125**, i.e. 31 of the ≥34
false rows the verification measured, all four of its named causes retired.
The residual rate on the remaining 1125 is **unmeasured** and now says so in
`not_measured`.

Two corrections to the verification itself, both measured:

- **Its prescribed repair for #5 does not work.** "Embed the data: URI in a
  spaced string" still fails `is_display_text`, because `_BLOB_RE` matches
  `data:[a-z]+/` and any 40+ non-space run *independently of spacing*. The
  branch is reachable only by a short base64 fragment inside ordinary prose.
- **The `:308` widening must exclude the colon.** With `:` admitted, 15 rows
  cleared and **nine were TRUE positives** (`**Main: … (s476)**`, three
  `AnalyticVector` colon-labels, `Sanity check: … (session 381)`). A colon
  label plus a backticked identifier is one clause. Separately, `i.e.` and
  `a.e.` are the only two abbreviations preceding any of the 83 new split
  points in the corpus, and without a guard `StonesTheorem.lean:1574` loses a
  genuine finding.

### Landed (s894) — `check-module-header`

Must-fixes **#4, #6, #7, #8, #10** (`template_literal_ok`,
`title_is_module_path`, the `untitled` branch, `PROVENANCE_RE`'s negative side,
and the `--dir`-outside-the-repo crash). Two fixtures added
(`template-literal.lean`, `untitled-header.lean`); six mutants flip, and the
two boolean rules are pinned in **both** directions. Corpus unchanged
(405 files, 41/273/91/0) — correct for coverage work.

`template_literal_ok = 0` is the `IMPOSSIBLE-AS-WRITTEN` row that blocks A5.
Three sessions of journals quoted it; nothing checked it until now.

### Still open after s894

- **`check-module-header` #9** — the no-imports path (`start = (import_last or 0)`).
  0 of 405 files lack imports, so corpus impact is nil today.
- **`lift-module-header`, five of eleven**: the undisclosed blind spot (93 of
  207 planned lifts move the *smaller* of two invisible prose blocks — the
  largest remaining item on the whole list, and a reason not to apply A5 even
  after its ordering is amended), `f_closer_inline` not reaching its documented
  branch, `over-limit` missing from `SKIP_REASONS`, the dead `also = []`, and
  the missing placement assertion on `--mode mirror`.

### Method notes worth carrying

- **A cross-file coupling guard must anchor on the code construct.** The first
  version of the `driverless` sentinel guard grepped the bare filename and
  passed on the explanatory comment three lines above the code.
- **A mutation that does not mutate makes a good control look decorative.**
  `EXPANSIONS = {} or {...}` returns the original dict; `{}` is falsy.
- **Where you run a probe is part of the probe.** `check-module-header` derives
  `ROOT` from `__file__`, so a copy run from the scratchpad had a root that
  swallowed the test directory and the `--dir` crash "did not reproduce".
- **A fixture must reproduce the real geometry.** The `i.e.` control put the
  session id *before* the abbreviation, where the row fires either way.
