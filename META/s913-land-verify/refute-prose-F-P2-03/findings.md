# findings — refute-prose-F-P2-03

## R-01 (info, REASONED) — all 16 cited locations reproduce verbatim
grep -rn spectralMeasure_vanishes_off_spectrum Papers/ (non-HTML) returns exactly the finding's set:
CHAPTER-PLAN.md:613 ("The single canonical-scope axiom (`mathlib_debt_spectralMeasure_vanishes_off_spectrum` at `ItFromBitBridge.lean:359`"), :662 ("1 L3 spectral-measure axiom (...) named in §9");
drafts/09-reproducibility.tex:5 (a `%` LaTeX comment: "Plus the one in-scope L3 axiom (...) surfaced explicitly");
predrafting/SUMMARY.md:24,55,160,221; 03-axiom-inventory.md:49,65,120,183,211; COHERENCE-PASS.md:224; 01-reproducibility-audit.md:61,82,108;
Papers/riemann/predrafting/01-reproducibility-audit.md:65. No extra non-HTML hits; nothing mis-located.

## R-02 (medium-for-the-finding, REASONED) — the .tex evidence is MIS-LOCATED: the finding cites only a `%` comment (:5) and misses the body prose at :117-133
`grep spectralMeasure_vanishes_off_spectrum` misses the LaTeX-escaped `mathlib\_debt\_spectralMeasure\_vanishes\_off\_spectrum`.
Papers/bootstrap/drafts/09-reproducibility.tex:117 `\subsection*{The one in-scope axiom}\label{sec:repro-axiom}`, :123-133: "The reader should know there is one:
\Lean{mathlib\_debt\_spectralMeasure\_vanishes\_off\_spectrum}, declared at \Lean{Targets/ItFromBitBridge.lean:359}, is the L3 (physics-standard) spectral-measure axiom ...
Its retirement plan is the Mathlib unbounded-spectral-theorem upstream, or in-house construction per the s397 Yang-Mills construction charter."
This body paragraph is the text index.html:952 was derived from (the sentence "Its retirement plan is the Mathlib unbounded-spectral-theorem" occurs in
the .tex (1x), index.html (2x), dashboard/src/assets/bootstrap-paper.js (1x)). A follow-on editor acting on the finding's evidence would touch the comment and leave the paragraph.

## R-03 (REASONED) — "feed a rebuild of Papers/bootstrap/index.html" is FALSE for both named sources; the .tex feeds main.pdf, CHAPTER-PLAN feeds nothing
- Papers/bootstrap/Makefile: `html:` target only `xdg-open index.html` ("The self-rendering HTML at index.html does not require a LaTeX engine"); `$(MAIN).pdf: $(MAIN).tex refs.bib` is the only build rule. build.sh: same (PDF via tectonic/latexmk, else open index.html).
- Papers/bootstrap/main.tex:267 `\input{drafts/09-reproducibility}` -> the .tex draft DOES feed a rebuild of main.pdf (and the .tex is also the manual upstream of index.html per R-02), so the concern is real for the PDF.
- CHAPTER-PLAN.md is not \input by main.tex, not read by any Papers/bootstrap build rule, not referenced by scripts/export-papers-html.py (OUTPUT_DIR="Papers/modules", --clean removes only that dir; .papers-db holds no Papers/bootstrap entry). grep -rn "Papers/bootstrap|bootstrap/index.html" scripts/ Makefile tests/ -> no hits. index.html git log (c2d11ed2a, s707, s738) shows it is hand-maintained.
- So: no rebuild of index.html exists; the mechanism named in the claim is wrong. Corrected mechanism: the .tex would re-publish the stale claim in main.pdf; index.html/bootstrap-paper.js must be edited directly (F-P2-01).

## R-04 (REASONED) — CHAPTER-PLAN.md is itself a dated record (v2, session 447 / 2026-05-11, "HEAD-verified"), and the fix leaves :662-666 stale
Header: "Chapter Plan (v2, HEAD-verified) ... v2 audit: session 447 / 2026-05-11. All facts below verified against HEAD by five parallel pre-drafting agents"
(also says "Edit freely"). By the finding's own rule ("predrafting/ are dated audit records; leave"), CHAPTER-PLAN.md is of the same kind: a plan verified at a date.
If it IS edited, the fix's single-line patch at :613 leaves CHAPTER-PLAN.md:662-666 ("1 L3 spectral-measure axiom ... The spectral-measure axiom retires when Mathlib's
unbounded spectral theorem stabilizes") carrying the retired-upstream retirement plan, which the s397 charter and the s913 in-house proof both supersede.

## R-05 (info, KERNEL-CHECKED) — the fix's wording "retired to a theorem of the same statement in s913" is correct
Probe META/s913-land-verify/refute-prose-F-P2-03/lensR_01_retired_theorem.lean (import PhysProof.Targets.ItFromBitBridge), rc=0, no "declaration uses 'sorry'":
  'PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum' depends on axioms: [propext, Classical.choice, Quot.sound]
  'PhysProof.bit_implies_it_unconditional' depends on axioms: [propext, Classical.choice, Quot.sound]
(an axiom would list its own name). Printed type == the 45a20ce86 axiom statement (git show 45a20ce86:PhysProof/Targets/ItFromBitBridge.lean :467-472 vs HEAD :481-486, binders and conclusion identical).
Note the declaration is now at ItFromBitBridge.lean:481, not :359 as every cited prose line says; the finding's fix correctly drops the line number.

## R-06 (info, REASONED) — project precedent for post-publication correction of THIS paper
e134d1c41 (s738): index.html received a dated "Correction (session 738 accuracy audit, 2026-07-26)" note AND main.tex was edited in place; drafts/*.tex untouched
(the corrected passage lived in main.tex). drafts/09-reproducibility.tex has never been edited since 1008f500a (coherence pass). No main.pdf is tracked or on disk,
so the PDF path the .tex feeds has never been produced in-tree. CHAPTER-PLAN.md HAS been fact-swept post-drafting (cfc70799d: 95->102 instructions), while
scripts/detect-modesty-drift.py:111-115 skip-lists CHAPTER-PLAN.md as "planning records, not live claims" and scans Papers/*.tex and *.html as live surfaces.
Consequence: the .tex body (R-02) is a live surface by the project's own instrument; CHAPTER-PLAN.md is a planning record that may be swept but need not be.
No CHAPTER-PLAN.md in Papers/ carries any "retired sNNN" annotation (no precedent for the proposed :613 wording, though "Edit freely" permits it).

## VERDICT — refuted=false (core reproduces; mechanism and .tex location corrected; fix incomplete)
Stands: all cited source files still frame the axiom as open. Refuted sub-claims: (a) nothing rebuilds index.html from CHAPTER-PLAN.md or the .tex
(bundle-bootstrap-paper.js reads index.html as SOURCE; export-papers-html.py writes Papers/modules only; Makefile html target only opens index.html);
(b) the .tex evidence cites a comment (:5) and misses the body paragraph (:117-133); (c) the fix leaves CHAPTER-PLAN.md:662-666 stale. Severity stays low.
