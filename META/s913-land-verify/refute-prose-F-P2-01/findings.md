# findings — refute-prose-F-P2-01 (adversarial refuter of prose F-P2-01)

## R-01 (info, KERNEL-CHECKED) — the finding's Lean evidence reproduces
Probe lensR_01_theorem_status.lean (rc=0, no sorry): 
  'PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum' depends on axioms: [propext, Classical.choice, Quot.sound]
  'PhysProof.bit_implies_it_unconditional' depends on axioms: [propext, Classical.choice, Quot.sound]
  env.find? → THEOREM / THEOREM.
Declaration is at PhysProof/Targets/ItFromBitBridge.lean:481 at HEAD; no commit after 460a785f1 touches the file.
Statement unchanged axiom→theorem (diff of 45a20ce86:467-471 vs HEAD:481-486: only `axiom`→`theorem`; binders/conclusion identical).

## R-02 (info, REASONED) — the prose evidence reproduces verbatim, and :359 was accurate at V0.1
Papers/bootstrap/index.html:901 and :952 contain exactly the quoted sentences. `git show 79059dad3` (2026-04-26, last change
before the 2026-05-11 dateline) has `axiom mathlib_debt_spectralMeasure_vanishes_off_spectrum` at line 359 (also at bb21c8bc6,
2026-04-22). So the paper was correct when written and is stale since 460a785f1 — the finding's characterisation holds.
Not already addressed: `git log 460a785f1..HEAD -- Papers/bootstrap dashboard/src/assets/bootstrap-paper.js` is empty; index.html
is not in the working-tree diff.

## R-03 (info, REASONED) — "PUBLISHED" is correct in the served sense
dashboard/src/index.js:655-656 serves BOOTSTRAP_PAPER_HTML at /bootstrap (linked from client-app.js:3578). The bundle
(bootstrap-paper.js, stamped 2026-07-26) has 1×'named-but-not-retired', 4×the axiom name, 4×':359'. The paper is NOT in the
papers-index skill (14 companion papers), so it is a publicly served V0.1 preprint rather than an indexed publication; the title's
"PUBLISHED" is defensible, "publicly served V0.1" is more precise.

## R-04 (medium, REASONED) — the finding is UNDER-LOCATED: 5 stale sites in index.html, the fix rewrites 2
Uncited: :126 dateline ("1 in-scope L3 axiom on reverse bridge"), :351 §C5 ("The single canonical-scope axiom
(mathlib_debt_spectralMeasure_vanishes_off_spectrum at Targets/ItFromBitBridge.lean:359 ...) is silent in the audit output"),
:961 conclusion ("The one in-scope L3 axiom, ... at ItFromBitBridge.lean:359, sits on the reverse bridge"). Applying the suggested
fix as written leaves the dateline, §C5 and the conclusion contradicting the new V0.2 note on the same page.

## R-05 (low, REASONED) — the fix presupposes a version-history section the paper does not have
grep -ci "version history|revision history" Papers/bootstrap/index.html = 0; the only version marker is the :126 dateline
"Version 0.1 · 2026-05-11". Cluster convention (awareness Appendix E; in-verse-elephant "Revision history"; chiang-reply version
entries) is an explicit dated entry + dateline bump + bracketed in-line annotations ("historical entries are annotated, never
rewritten"). The fix should say: add a "Version history" section with a V0.2 entry, bump the dateline to 0.2, and annotate the
five sites in-line rather than replace their V0.1 text.

## R-06 (low, REASONED) — the LaTeX edition carries the same claim and is outside both the finding and F-P2-03's cited lines
main.tex \input's drafts/*.tex; stale sites: drafts/02-contributions.tex:121, 09-reproducibility.tex:124,
10-witness-depth-limits.tex:214-216 ("named-but-not-retired"), 11-conclusion.tex:43. index.html is hand-authored (Papers/bootstrap/
Makefile builds only main.pdf from tex; nothing generates index.html), so the HTML fix is not overwritten by a rebuild — but the PDF
edition re-publishes the stale claim unless the same V0.2 note lands in the tex. F-P2-03 (low) cites only 09-reproducibility.tex:5
(a comment), CHAPTER-PLAN.md and predrafting/; it misses 02/10/11.tex.

## R-07 (info, REASONED) — the fix's cited declarations and claims check out
- "Borel-grade support lemma (BorelGradeUnbounded.lean §10)": §10 header at :1544; proj_Ioo_eq_zero_of_forall_mem_resolventSet
  :1760, ProjectionValuedMeasure.proj_eq_zero_of_subset_of_toBorelPVM :1773; "support lemma" is the file's own term (:8, :121, :160).
- "same name and statement": confirmed by diff (R-01).
- "kernel's three standard axioms only": confirmed (R-01).
- "this pillar's scope-axiom inventory is now empty": strict `axiom <ident>` grep over the five scope_paths of docs/pillar-criteria.json
  (Foundations/ItFromBit/*, DigitalPhysicsBootstrap, ItFromBitBridge, ItFromBitUAT, NeuralVerification) → 0 declarations; config
  `scope_axioms: []`; `scope_axioms_inferred_by_path` is absent for bootstrap (falsy; true for four other pillars), consistent with :901.
- "Then regenerate bootstrap-paper.js": correct AND necessary — `node scripts/bundle-bootstrap-paper.js` is wired into no Makefile
  target, hook or package.json script (only the script itself mentions it), so it is a manual step.

## VERDICT
refuted = false. Severity medium stands (stale prose in a publicly served document; the Lean is right; the paper was true at V0.1;
the staleness under-claims rather than over-claims). Corrections: five HTML sites not two; add a version-history section + dateline
bump rather than assume one; carry the same V0.2 note into the four tex drafts; bundle regeneration is manual.
