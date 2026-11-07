# Facts lens review: stacks-axiommath-review-2026-11-07.md

Reviewer lens: facts. Helper scripts: scratch/scripts/review-facts/. Data read with python3 -I.
Worktree status before any check: two untracked entries only (the draft .md and its dir) -- not empty.

## Findings

### F1 (major) in_mathlib "313 point only at Stacks code" is wrong; 313 is "has at least one Stacks declaration"
- Quote (§2.1 table): "in_mathlib | 1,377 | 20 of these have no declaration at all, and 313 point only at Stacks code"
- Evidence: scripts/review-facts/inmathlib.py on api_library.json: in_mathlib with any Stacks decl = 313; all decls Stacks = 229; mixed Mathlib+Stacks = 84; no Mathlib decl (nonempty) = 231 (2 of them Init-only: 01TJ, 09ID); no decl = 20. evidence/stacks-data.md:115 says "313 have a StacksFrontier/StacksCore decl" -- the draft turned "have" into "point only at".
- Fix: "313 cite Stacks code (229 of them only Stacks code)".

### F2 (major) "Five tags" affected by the f8e70c5 build failure is an undercount even within the two traced directories
- Quote (§3 table): "Five tags marked lean_ok in the site data have declarations in the two affected files or in modules importing them (0BPA, 0BQ5, 0BQF in the files; 0BQG, 0BSA downstream). Importers outside those two directories were not traced."
- Evidence: scripts/review-facts/affected.py lists 14 tags with declarations in the two directories. Import lines fetched at HEAD (files identical at f8e70c5: `git diff --name-only f8e70c5 5ed82d1 -- <both dirs>` lists only Germ.lean and DenseOpen.lean):
  - GlueingNearClosedPoints/Modifications.lean `public import ...GlueingNearClosedPoints.Germ` -> tag 0B3X (lean_ok)
  - GlueingNearClosedPoints/Properties.lean imports Germ -> 0EY3 (lean_ok)
  - GlueingNearClosedPoints/FinitePresentationModules.lean imports Germ -> 0F21 (lean_ok)
  - GlueingNearClosedPoints/EquivalenceSinglePoint.lean imports Germ; EquivalenceGeneral imports Induction/PeelTransport -> 0E8Q (lean_ok; its main decl `canonicalRestrictionFunctor_isEquivalence` is in EquivalenceGeneral)
  - LocalConnectedness/GeometricallyUnibranch.lean imports DenseOpenFinitelyManyComponents -> 0BQI (lean_ok)
  - LocalConnectedness/FinitelyManyClosedPoints.lean imports DenseOpenClosedComplement -> 0BSC (lean_ok)
  The evidence note itself (stacks-repo.md:53) lists these importers but then names only five tags.
- So at least 11 lean_ok tags (0BPA 0BQ5 0BQF 0BQG 0BSA 0B3X 0EY3 0F21 0E8Q 0BQI 0BSC) sit in modules that could not build at f8e70c5, within the two directories alone.
- Fix: "At least 11 tags marked lean_ok ... (list) within the two directories; importers elsewhere not traced." Same fix in any summary that says five.

### F3 (minor) "19 hours later" does not match the commit timestamps
- Quote (§1): "The authors' next commit, 19 hours later, fixed a declaration ..."
- Evidence: `git log -3 --format='%h author=%aI committer=%cI'` in the clone: f8e70c5 2026-11-03T23:54:55-05:00 (= 11-04T04:54:55Z); 012108f 2026-11-04T23:42:17-05:00 (= 11-05T04:42:17Z). Gap 23 h 47 min. 19 h is the gap from the site snapshot's generated_at (11-04T10:03Z) to the fix (18 h 39 min), which is not what "the authors' next commit, 19 hours later" says. (evidence/stacks-repo.md:50 has the same "~19h".)
- Fix: "about 24 hours later (2026-11-05T04:42Z)".

### F4 (minor) "the kernel rejected it" is quoted in a row about proof checking without saying what was rejected
- Quote (§3 table row "Lean's kernel checks every proof"): "The fix 012108f says 'the kernel rejected it'."
- Evidence: commit message of 012108f: simpa "made Lean generate finitePresentationBaseChange.eq_1 a second time, and the kernel rejected it". The kernel rejected a duplicate auto-generated equation lemma (a duplicate-declaration failure), not an invalid proof of a Stacks statement. The build-failure fact is correct; placed under "kernel checks every proof" the quote reads as if a bogus proof was caught.
- Also, "failed lake build" rests on the authors' commit message ("so that lake build succeeds"); no build was run. The draft says "Not rebuilt here", fine, but §1 states "The published commit did not build" as a measurement.
- Fix: "the kernel rejected a duplicated auto-generated equation lemma (per the commit message), so lake build failed".

### F5 (major) Xena post was 19 days before the release, not five
- Quote (§2.7): "published "How to Formalize All of Mathematics" on Xena (2026-10-16), five days before the release."
- Evidence: web-stacks-context/xena-2026-10-16.html "Posted on October 16, 2026"; release = f8e70c5 2026-11-04T04:54Z / repo created_at 2026-11-04T05:03:55Z (gh repos JSON). 11-04 minus 10-16 = 19 days. The "5 days" in evidence/stacks-context.md:89 is relative to de Jong's 2026-10-21 "No AI for now" post (dejong-5033.html "Posted on October 21, 2026"), not to the release.
- Fix: "19 days before the release (and five days before de Jong's 'No AI for now')".

### F6 (major, cross-lens) "nothing automates" / "No PhysProof detector looks for it" is contradicted by detect-orphan-premise.py
- Quotes: §6 B2 item 3 "a check PhysProof's protocol asks for but nothing automates: whether the hypotheses can be met at all"; item 1 "No PhysProof detector looks for it"; §3 INFERENCE "PhysProof's `assert_not_vacuous` checks conclusions, not whether the hypotheses can be met".
- Evidence: worktree scripts/detect-orphan-premise.py docstring lines 2-10: "theorems whose hypotheses nothing in the corpus can currently supply. Automates the cheap half of ... Statement Verification Protocol check #1 -- 'Vacuity check: can the hypotheses be instantiated at all?'"; Makefile:1604 "orphan-premise automates Statement-Verification check #1"; Makefile:1676 target `orphan-premise`; docs/RIGOR-DETECTORS.md:63 "Can anything in the corpus supply this hypothesis?". Also scripts/detect-unwitnessed-structure.py (witness census: hypothesis-bearing structures with zero witnesses) and detect-witness-depth.py (records `smuggled_hypotheses` between conditional and `_unconditional` partners). The B2 trial (evidence/pp-interop.md:362-370) ran only detect-conditional-form, detect-unused-hypothesis and detect-exfalso-vacuous; orphan-premise was never run on the Stacks sample.
- The assert_not_vacuous sentence itself is accurate (PhysProof/Util/AssertNotVacuous.lean: conclusion shape only). What is wrong is the generalisation. Universe-level satisfiability (0F5X) is plausibly beyond orphan-premise (it matches head symbols; IsGrothendieckAbelian has producers), so "would not have caught 0F5X" may stand, but "nothing automates" and "no detector looks for it" do not.
- Fix: "detect-orphan-premise.py automates the cheap half (does anything conclude the premise?) but not universe-level or semantic satisfiability; it was not run in the trial." Then either run orphan-premise --root on the sample or downgrade "has already found a blind spot" (§1, §8 item 2).

### F7 (minor, fairness) 0F5X: the vacuous public wrapper sits on a non-vacuous private core; the draft omits this
- Quotes: §1 "0F5X, rests only on a declaration that Axiom's own docstring says 'apply to no nonzero category'"; §5 Leave-alone list "0F5X"; B5 "0F5X is lean_ok on a vacuous declaration".
- Evidence: StacksFrontier/Homology/Injectives/BrownRepresentability.lean@HEAD:387-394 `private theorem isRepresentable_of_equivalence_isGrothendieckAbelian ... [IsGrothendieckAbelian.{v₂} B] (Φ : A ≌ B) ... (H : (DerivedCategory A)ᵒᵖ ⥤ AddCommGrpCat.{v₂}) ...: (H ⋙ forget AddCommGrpCat).IsRepresentable` -- Brown representability at the morphism universe, i.e. non-vacuous. The public `@[stacks 0F5X] isRepresentable_of_isGrothendieckAbelian` (line 453-455, `[IsGrothendieckAbelian.{max w u v} A]`) is a wrapper on it. BrownRepresentabilityRightAdjoint.lean:30-37 (verified: line 33 "`IsGrothendieckAbelian.{max w u v} A`", line 37 "base declarations apply to no nonzero category") and lines 116-120 (the fixed 0F5Y attribute comment). Both files are unchanged since f8e70c5 (`git diff --name-status f8e70c5 5ed82d1 -- StacksFrontier/Homology/Injectives/` does not list them), so the site data and the docstring date from the same commit.
- So the defect is "the only *tagged* 0F5X declaration is vacuous; the mathematics exists as a private lemma", which is narrower than "rests only on a vacuous declaration".
- Fix: add "(a non-vacuous private core exists in the same file; only the tagged public statement is vacuous)".

### F8 (minor, fairness) 0780 is presented as a flaw that "survives the checks" and as news for Axiom, though Axiom's own status already flags it
- Quotes: §1 "Some flaws survive the checks. ... One tag marked 'needs correction', 0780, has a Lean statement that holds trivially."; B5/§8 item 9 "Report the 0F5X, 0780 and indexed-commit findings".
- Evidence: api_library.json entities["0780"].status = "wrong" (site label "needs correction", app.js statusLabel). Lean statement check is correct: QuasicoherentGenerators.lean@HEAD:89-98 `@[stacks 0780] theorem exists_generating_family (G ...) (_hs : IsFlat ...) (_ht : IsFlat ...) : ∃ (T : Type (u + 1)) (F : T → QuasicoherentModule B S hS G), ...` proved by `refine ⟨QuasicoherentModule B S hS G, fun M => M, ?_⟩` (T = all modules; flatness binders underscored, unused). So the trivial statement is right, but Axiom's pipeline did flag the tag; what survives is only the untagged-as-wrong declaration and its unqualified "**Stacks 0780.**" docstring. Since no reason codes are published, the triviality may be exactly why Axiom marked it wrong.
- Fix: move 0780 out of "flaws survive the checks" (or say "flagged by Axiom, reason unpublished; the Lean statement is trivial"), and in B5 say the report would add the reason, not the flag.

### F9 (minor) 0G8C "a sign convention" is stated as settled; the evidence grade was UNCLEAR
- Quote (§3 table): "a sign convention (0G8C)".
- Evidence: GysinProjectionFormula.lean@HEAD:378-385 attribute comment: the (-1)^{qc} "comes from this library's sign-free identification ... where the source uses the Koszul-signed identification". That is Axiom's own explanation. evidence/stacks-fidelity.md:135-138 grades it "UNCLEAR, confidence low. Either FAITHFUL modulo a sign convention ... or a genuine sign error in the Stacks text (which would explain status `wrong`)."
- Fix: "a sign discrepancy that Axiom attributes to a convention (not checked)".

### F10 (minor) "Stacks left this field empty" (main_results): the field is absent; Stacks fills `alignment.statements`
- Quote (A3): "main_results: each with its measured axiom closure. Stacks left this field empty; PhysProof can fill it."
- Evidence: `git show HEAD:formalization.yaml` (5ed82d1) has no `main_results` key at all; it has `alignment: statements:` with 3 entries (09I8 transcendental_pi, 0753 Algebra.isCentralSimple_tfae, 0EXN IsCyclotomicExtension.finrank_dvd_totient, all "Proved"). evidence/stacks-context.md:149 "NO main_results, NO comparator_config".
- Fix: "Stacks omits main_results (it lists three alignment examples)".

### F11 (minor) The four-way graded vocabulary is documented for EGA/SGA references, not for `@[stacks]`
- Quotes: §4 Identity row "`@[stacks]` and `@[ega]`/`@[sga]` grade the relation."; §2.2 "Graded vocabulary. The comment grades the relation: no comment means the whole item; 'more general'; a clause list such as '(ii)'; or 'special case: ...'"; A2 "From Stacks: whole, more-general, clauses (i)(iii), special-case".
- Evidence: README.md@HEAD lines 17-29: the whole/more-general/clauses/special-case list sits under "## EGA and SGA references"; for Stacks tags the README only says "a comment in the attribute records which part of the tag a declaration covers when it covers only part". `@[stacks]` comments are free prose (evidence/stacks-repo.md:126: 41 of 218 sampled comments exceed 100 characters, max 684). The special-case example is "affine case", not "special case: ...". EgaSgaAttribute.lean:142,151-152 does enforce something: a 24-character cap with the error "name the clause realized in at most 24"; so "nothing enforces it" is too strong for EGA/SGA (the length is enforced; the vocabulary is not -- e.g. `@[sga "7 II 2.3.1" "partial"]` on 0BQF passes).
- Fix: attribute the graded vocabulary to Axiom's EGA/SGA convention; describe `@[stacks]` comments as free-text part notes.

### F12 (major) The 216 "external" tags are not undone work: every one has Lean declarations, and they are mostly section-level tags
- Quotes: §4 Admissions row "What is not done sits outside the count instead: exercises out of scope, 347 not_applicable, 216 external."; §3 row "the whole project is formalized" -> "216 'external' tags are off the chapter map"; §4 closing para "it moves undone and doubtful work into scope exclusions, unlabelled statuses and an unreviewed tier".
- Evidence (api_library.json; Stacks tags file fetched from raw.githubusercontent.com/stacks/stacks-project/master/tags/tags, saved scripts/review-facts/gh/sp_tags.txt): all 216 external entities have kind "entity", chapter null and a non-empty `declarations` list (216/216). Their Stacks labels: 144 sections, 37 equations, 27 items, 4 subsections, 1 definition, 1 lemma, 1 other, 1 not in tags file. These are tags that Lean declarations cite (e.g. 002U categories-section-limit-sets, declarations CategoryTheory.Limits.Types.hasColimitsOfSize...) but that the library does not index as items.
- So "external" is extra coverage, not hidden admissions. (not_applicable is different: 218 remarks, 64 examples, 30 equations, 20 definitions, 6 situations, 6 lemmas, 3 theorems; the README does say unformalized remarks/examples are "left as tasks", so that part of the framing has support.)
- Fix: drop "216 external" from the admissions and "whole project" rows, or say "216 section/equation-level tags cited by Lean declarations, outside the item index".

### F13 (minor) "three public commits" and "the only maintainer activity" omit a public branch commit and a tag push
- Quotes: §2.5 "There are three public commits."; §2.5 "The only maintainer activity was their own commits and a maintainer's version-bump PR (#7)".
- Evidence: GitHub API /branches (fetched 02:5xZ, scripts/review-facts/gh/branches.json): `bump-4-35-0` -> fd959378e, a fourth public commit (PR #7 head, squash-merged as 5ed82d1). Annotated tag v4.34.0-rc2 by Kenny Lau, tagger time 2026-11-06T12:20:13Z, pointing at 5ed82d1 (whose lean-toolchain is v4.35.0) (evidence/stacks-repo.md:40); repo pushed_at 2026-11-06T12:20:48Z.
- Fix: "three commits on main (plus the PR #7 branch commit)"; add the tag push to maintainer activity. Possibly note the mis-named tag.

### F14 (minor) "tagged declarations" counts are tag-declaration rows, and the draft mixes them with graph nodes
- Quotes: §2.2 "StacksCore holds 445 files and 493 tagged declarations ... StacksFrontier holds 62,527 files and 39,810 tagged declarations"; §2.4 "The Lean graph has 40,433 tagged declarations".
- Evidence: scripts/review-facts/status.py: library declaration rows by tier Frontier 39,810 / Core 493 / Mathlib 3,040 / Init 2; unique (name, module) Frontier 38,232 / Core 462 / Mathlib 2,448. Graph nodes = 40,433 (api_graph.json proof_graph.nodes). 493 + 39,810 = 40,303 ≠ 40,433. The 98.8% holds either way (39,810/40,303 = 98.78%; 38,232/38,694 = 98.81%).
- Fix: "493 / 39,810 tag-declaration links (462 / 38,232 distinct declarations)".

### F15 (minor) wikidata and dlmf counts use different rules
- Quote (B3): "`@[wikidata QID]` (168 uses in PhysProof's Mathlib) and `@[dlmf REF]` (22 uses)".
- Evidence: grep -rhoE "(@\[|, *)wikidata +[\"A-Za-z0-9]" over /home/mischa/projects/PhysProof/.lake/packages/mathlib/Mathlib = 168, of which 2 are documentation examples in Tactic/CrossRefAttribute.lean; same regex for dlmf = 24, of which 2 are in CrossRefAttribute.lean (lines 22, 588). Real uses: wikidata 166, dlmf 22 (in 5 files).
- Fix: "166" (or 168/24 consistently).

### F16 (minor) "The site never displays it" (provenance): the tier is visible through the source path
- Quote (§2.2): "Per-declaration `provenance` in the entity JSON is `draft` for Frontier, `reviewed` for Core and `mathlib` for Mathlib. The site never displays it."
- Evidence: provenance values verified on live entity JSON (0F5X `draft` StacksFrontier; 00CR `reviewed` StacksCore; 000C `mathlib` Mathlib). app.js uses `decl.provenance==="mathlib"` to label the button "Mathlib source" vs "Lean source", and `setSourceLocation(\`${source.file}:...\`)` prints the file path (StacksFrontier/... or StacksCore/...). So the draft/reviewed field is not shown as such, but a reader sees the tier directory name.
- Fix: "The site never labels a declaration as draft or reviewed; only the file path shows the tier."

### F17 (minor) "Stacks publishes this overlap (41.6%)": the figure is derivable from the data but not displayed, and the two graphs are not like for like
- Quote (A7): "Stacks publishes this overlap (41.6%); PhysProof has never measured its own." Also §2.4 "Only 41.6% of citations are mirrored by a Lean edge, and 97.9% of tag-level Lean dependencies are not citations."
- Evidence: numbers reproduced (scripts/review-facts/edges.py): canonical_edges 43,355, `lean: true` 18,018 = 41.56% (= summary stats.shared_edges); tag-level Lean pairs from proof_edges 842,158, of which 18,024 are citations -> 97.86% not citations. But app.js reads only stats.lean_declarations / lean_files / lean_lines; the overlap is never shown as a figure (per-tag lists `dependencies` vs `canonical_dependencies` are shown). And api_graph.json proof_graph.boundary = "Mathlib declarations are leaves; untagged helper paths are contracted": Lean tag edges include paths contracted through untagged helpers, and paths through Mathlib are cut, so the 97.9% partly measures contraction, the 41.6% partly measures Mathlib leaves.
- Fix: "Stacks' data contain this overlap (the site does not display it)"; add the boundary caveat in one clause.

### F18 (minor) Frontier "written by Axiom's AI system AxiomProver" is stronger than Axiom's manifest
- Quote (§1): "StacksFrontier (62,527 files, written by Axiom's AI system AxiomProver, not yet reviewed by humans)".
- Evidence: formalization.yaml@5ed82d1 automation.notes: "Foundational definitions and the StacksCore library formalised and reviewed by hand; most of StacksFrontier formalised autonomously"; project.description: "generated collaboratively between human formalisers at Axiom Math and AxiomProver". (Site home page: "StacksFrontier is code written by AI agents".)
- Fix: "mostly written autonomously by AxiomProver".

### F19 (minor, missing) Facts that bear on the draft's own points but are absent
- Completion timestamp anomaly: api_summary.json completion.sha = f8e70c5, completion.branch "release", measured_at 2026-11-03T20:43:05Z, but f8e70c5 was authored/committed 2026-11-04T04:54:55Z (8 h later); GitHub /branches lists only main and bump-4-35-0 (no `release`). So the completion figures were measured on an internal state, not the public commit -- directly relevant to "the site still indexes a commit that did not build" (evidence/stacks-repo.md:54 records this; the draft omits it).
- 0GHE: ContractionClosedImmersionErratum.lean module doc says the online 0GHE "omits" properness and "Without that hypothesis the lemma is false"; site status for 0GHE is lean_ok (evidence/stacks-repo.md:123). So "wrong" is not even applied consistently to source errors -- a stronger version of the draft's "It is not one thing".
- README@5ed82d1 line 7 still says "A Lean 4 (v4.34.0-rc2) formalization" while lean-toolchain is v4.35.0, and the only git tag v4.34.0-rc2 points at the v4.35.0 commit.
- Fix: one sentence each in §2.4/§3 if the lead wants them.

### F20 (minor, fairness) "conditional inputs carried as hypotheses" is listed as a defect "no sorry, standard axioms cannot see", but Axiom's status labels it
- Quote (§3 INFERENCE): "the defects are exactly the kind that 'no sorry, standard axioms' cannot see: universe-level vacuity, a statement that holds trivially, and conditional inputs carried as hypotheses."
- Evidence: the 9 conditional tags carry status `conditional` (api_library.json), and 03W0's attribute comment states what is hypothesis and what is proved (evidence/pp-interop.md:353-356; GeometricMonodromyFiniteness.lean docstring "The theorem is Gaitsgory's, it is not proved here, and the source states it as conditional"). Axiom's headline cannot see it, but Axiom's status layer does.
- Fix: "... cannot see, though Axiom's status labels catch the third".

### F21 (minor, cross-lens) PhysProof licence statement relies on a stale NOTICE.md count
- Quote (§2.6): "PhysProof, which is CC0-1.0 with exceptions in NOTICE.md"; B1 "Apache-2.0 rows in NOTICE.md".
- Evidence: worktree LICENSE = CC0 1.0 (correct). NOTICE.md:59-61 says "40 Lean files carry per-file copyright headers that contradict the repo-wide CC0 dedication (32 claim Apache-2.0 ...)"; `grep -rl "Released under Apache 2.0" PhysProof --include='*.lean' | wc -l` = 186 (157 with "... license"), `grep -rl "Copyright (c)" ...` = 221. Vendoring Stacks Apache code into a tree whose own headers already conflict is a licence-hygiene point the draft could list in §4 "Weaknesses on PhysProof's side".
- Fix: add one bullet to §4's PhysProof-weakness list (licence-header drift: NOTICE says 40, tree has ~186-221).

## Detector reproduction (0/9 conditional)
- `python3 -I -B .../scripts/detect-conditional-form.py --help`: `--root ROOT  Override Lean source root (skips writing the production report file ...)`. Code read: lines 632-633 `skip_report_write = args.root is not None`; the only write is line 707, guarded by `if not skip_report_write`. Ran with -B to avoid __pycache__ writes.
- Worktree status before was NOT empty: 2 untracked entries (the draft .md and its directory). I recorded it (scripts/review-facts/status_before.txt) and compared: identical after (`diff` empty). .conditional-form-report.json mtime unchanged (2026-11-06 19:05:48 -0700 = worktree checkout time).
- Output: "SUMMARY: 0 conditional-form, 0 tautological / 87 total theorems", --json stats {total_theorems 87, conditional_count 0, tautological_count 0}. Reproduced. The 14 sample files cover every declaration module of the 9 conditional tags except two 08JX declarations.

## Checked and found correct
- Status table (all 7 rows) and totals: api_library.json 16,819 entities; lean_ok 14,849 / in_mathlib 1,377 / not_applicable 347 / external 216 / partial 15 / conditional 9 / wrong 6 (status.py).
- in_mathlib with no declaration = 20 (status.py).
- Reconciled figures: formalized 14,842 = lean_ok in 107 indexed chapters; completed 16,219 = 14,842 + 1,377; formalizable_tags 16,249 = 16,582 - 333 (summary + status.py).
- 15,751,904 lines / 663,090 decls / 62,975 files (summary stats; repo `git ls-tree -r --name-only HEAD | grep -c '\.lean$'` = 62,975; Core 445, Frontier 62,527).
- Ratios: 62,975/8,666 Mathlib files = 7.27; 62,975/1,201 = 52.4; 15,751,904/680,045 = 23.2 (find over .lake/packages/mathlib/Mathlib = 8,666; `git ls-files -z 'PhysProof/*.lean' | xargs -0 cat | wc -l` = 680,045).
- 98.8%: 39,810/(39,810+493) = 98.78% (rows), 98.81% (distinct).
- 70%: 43,974 of 62,527 Frontier files under StacksFrontier/AlgebraicGeometry = 70.3%; StacksCore has no AlgebraicGeometry directory (ls-tree -d).
- Graph: 40,433 nodes, 1,368,207 proof edges, 35 rows; 43,355 citation edges; 41.6% and 97.9% (edges.py).
- f8e70c5 is the site's repo_commit, still live at 02:5xZ (curl of stacks.axiommath.ai data-base + CDN summary.json); 012108f message quotes "the kernel rejected it" and "so that lake build succeeds" verbatim; 2 files changed.
- 0BPA, 0BQ5 (Germ), 0BQF (DenseOpen), 0BQG, 0BSA (downstream) are all lean_ok with declarations in those modules (affected.py) -- correct as far as it goes (see F2).
- 0F5X sole declaration `isRepresentable_of_isGrothendieckAbelian` with `[IsGrothendieckAbelian.{max w u v} A]` (BR.lean:453-455); docstring BRRA.lean:30-37 says "apply to no nonzero category" (lines 33, 37). 0F5Y has the vacuous base decl plus the fixed decl with attribute comment (BRRA.lean:116-120).
- 0780: T : Type (u+1) instantiated with all modules, F = id, `_hs`/`_ht` unused (QG.lean:89-98).
- Six wrong tags = 03SS, 0780, 0DIR, 0F2W, 0FBC, 0G8C; 03SS Lean proves equality plus two distinct geometric Frobenii (Frobenius.lean:376-405); 0DIR attribute comment "merely probable ... not proved here"; 0FBC Chern data `c`/`cloc` from a data structure (TotalLocalizedChernClassData.lean:59, evidence docstring "they are parameters"); 0G8C sign (-1)^{qc} (see F9).
- Weak status not propagated: 17 of 30 weak tags have lean_ok Lean dependents (e.g. 0FBC -> 0FBD, 0FES; 0F2W -> 0F2Z; 04LF -> 10) (weakdeps.py).
- GitHub: 12 items, 11 outsiders, all 0 comments / 0 assignees, no blueprint-approved, #8 carries `claim` (auto-applied by claim.yml `labels: ["claim"]`); #7 created 08:30:36Z merged 08:31:32Z; 4 kim-em PRs 2026-11-06T20:49Z; unchanged at 02:52Z (fresh /issues fetch, scripts/review-facts/gh/issues.json). 56 h from #1 (11-04T18:12Z) to 02:35Z. 0 workflows; check-runs 0 on 5ed82d1, fd95937, e355c3b26.
- ilean_commit 7b3c157e not public (GitHub API 422 "No commit found").
- Licence: LICENSE = Apache 2.0 with the unfilled appendix line 189 "Copyright [yyyy] [name of copyright owner]"; no NOTICE file at repo root; 0 copyright headers in ~25 fetched Lean files; GitHub license apache-2.0; /stacks-COPYING.txt = GFDL Version 1.2 (gap-critic snapshot); tasks.js credit "Statement from the Stacks project, GNU FDL". ContractionClosedImmersionErratum.lean quotes the online 0GHE text.
- No terms / robots: stacks.axiommath.ai/robots.txt and /terms 404 (SPA shell); CDN robots.txt 403; axiommath.ai /terms /privacy /terms-of-use /legal 404 after redirect. Stacks Project API page: "This interface is not stable", "please contact us".
- Tags permanence: stacks.math.columbia.edu/tags "we will keep the tag, and there will be an explanation for its disappearance (in the file tags)"; tags/tags has 137 '#' lines, e.g. "#Taken out as an exact duplicate of 00CR / #00DU,...".
- Pin: formalization.yaml "Statements taken ... at commit a5811b23a9bf...", "Chapters 1 to 109", exercises and obsolete chapters out of scope; GitHub compare a5811b23...master: ahead_by 123, base date 2026-04-16, last commit a04446e57e 2026-07-28. Live tags file has 21,446 tag lines.
- formalization.yaml v0.4, review.status "self-assessed", reviewers 3 named, automation autonomous AxiomProver + manual, maintainers as listed; quote "each statement was checked against its Stacks tag, but it has not yet had human review" verbatim.
- README "Lean's kernel checks every proof"; home page "Here the whole project is formalized in Lean"; CONTRIBUTING:21 "Every pull request, to either tier, is reviewed by the maintainers"; CONTRIBUTING:26 "Do not weaken a statement ..."; CONTRIBUTING:28 axiom policy.
- Blog: "multi-agent auditing, semantic cross-checks against the source text", "targeted audits on foundational definitions and landmark theorems", "dozens of statements ... that required local refinement".
- task board: 275 tasks, all review_status proposed, implementation_ready false; authorship "AI-assisted mathematical task proposals; maintainer blueprint review pending"; blueprint_requirements includes "A compiling signature alone is not statement review."; acceptance includes "a maintainer reviews mathematical fidelity"; none of these fields read by tasks.js/app.js.
- claim.yml fields (task/tag, tier, statement, proposed Lean statement, existing work, outline, references) as described.
- Toolchains: Stacks HEAD lean v4.35.0, Mathlib rev v4.35.0 (56a00585); 012108f lean v4.34.0-rc2, Mathlib 16edf57; PhysProof lean v4.36.0-rc2, Mathlib 9d581dff; no Stacks branch beyond main and bump-4-35-0.
- Weil: lakefile requires Stacks rev 012108f61d7f (exact) and Mathlib 16edf57de793 (= Stacks@012108f's Mathlib), lean v4.34.0-rc2; Attr.lean 33 lines, no-op attribute ("has no effect on elaboration"); README "proved verbatim" for LeanEval weil_conjectures; repo created 2026-11-06T00:55Z.
- Xena post date 2026-10-16, 7 authors as listed, quote "A lousy formalization of existing results is worse than no formalization at all." verbatim; Palomar requires formalization.yaml + Comparator (stated in the Xena post itself, primary).
- de Jong "No AI for now" posted October 21, 2026, asks no AI comments or PRs.
- Axiom Quant Inc. d/b/a Axiom Math; $64M seed (SiliconAngle 2025-10-02), $200M Series A March 2026 (SiliconAngle 2026-03-12; raising.fi "Axiom Quant Inc. Raises $200 Million") -- web search.
- Mathlib CrossRefAttribute.lean exists, StacksAttribute.lean is `deprecated_module (since := "2026-05-11")`; `inductive Database` is closed; EgaSgaAttribute.lean 210 lines, SimplePersistentEnvExtension, maxCommentLength 24; StacksAttribute.lean defines stacks_fixed and add_to_stacks.
- 406 paths contain "Unconditional"; 6,853 .lean files changed by the v4.35.0 bump.
- 0/15 one-sided 95% bound 18.1%; all 15 sampled tags are StacksFrontier-only lean_ok.
- HN story 50380979 "The Stacks Project, Formalized in Lean", 97 points, 26 comments; largest sub-thread is prose criticism; AlexCoventry's verification question unanswered.
