# refute-prose-PROSE-03 — findings

## R3-01 (info, KERNEL-CHECKED) The two facts the suggested fix asserts are true
Probe lensR3_01_stone_kernel.lean (import StonesTheorem), rc=0, no "declaration uses 'sorry'":
  'PhysProof.stones_theorem_bijection_nontrivial_axiom' depends on axioms: [propext, Classical.choice, Quot.sound]
  'PhysProof.stones_theorem_unconditional' depends on axioms: [propext, Classical.choice, Quot.sound]
#check: the former axiom is a theorem, ∀ {H} [..] (_hH : ¬Subsingleton H), StonesBijectionNontrivialProperty H _hH.
StonesTheorem.lean:3723 `theorem stones_theorem_bijection_nontrivial_axiom`; :4155 `theorem stones_theorem_unconditional`.

## R3-02 (high, REASONED — reproduces) The four cited passages exist verbatim and are false at HEAD
Papers/riemann/index.html:461 "honest stones_theorem_unconditional companion at line 2587 axiom-discharged against
stones_theorem_bijection_nontrivial_axiom. Classifier verdict: specified / axiom-discharged (the unconditional companion)";
:599 "explicitly cites the Stone bijection axiom stones_theorem_bijection_nontrivial_axiom as a self-adjointness construction
dependency"; :675 "On the non-trivial branch the proof discharges via the principled Layer 1 axiom
stones_theorem_bijection_nontrivial_axiom"; :872 "names stones_theorem_bijection_nontrivial_axiom as a self-adjointness
construction dependency". Dateline :125 "Version 0.1 · 2026-05-11"; no Version-history section (grep "version history" → none;
the paper's single "annotation" hit at :375 is ordinary prose). Drafts reproduce at 03-dag.tex:200-210, 06-stack.tex:336-345
and 376-384, 08-bk-axiom.tex:158-164 and 194-200, 07-gaps.tex:316-322. dashboard/src/assets/riemann-paper.js (tracked,
last regenerated s790) contains the :461 sentence verbatim; served live at /riemann (dashboard/src/index.js:703,
site-registry.js:127). git log 07093f129..HEAD touching Papers/: only Papers/bootstrap (75135d1ac V0.2) and the
ItFromBitBridge module page (3edb8ba2b); Papers/riemann last touched 499d01728 (s738). `git status --short Papers` clean.
=> NOT already addressed. Not overstated: a live public page asserts an axiom is open that is a pure-kernel theorem.

## R3-03 (medium, REASONED) The finding is UNDER-scoped: two more HTML sites and three more TeX ranges
Every sentence in index.html mentioning both "Stone" and "axiom" (python split, 16 lines) leaves two more live-axiom sites
the finding omits: :652 "cites the Stone bijection axiom of this sub-section as a direct self-adjointness construction
dependency" (06-stack.tex:283-286) and :964 "The Stone's-theorem axiom is reused from the YM-pillar scope (§3 step 3)"
(08-bk-axiom.tex:194-200, which the finding does cite on the TeX side but not the HTML side). TeX sites for HTML :599 and
:872 are 06-stack.tex:46-49 and 942-945, neither in the finding's ranges. 06-stack.tex:218/264 "principled Layer~1 axiom"
refer to weighted_stepFun_L2_convergence — out of scope. Corrected site list: HTML 461, 599, 652, 675, 872, 964;
TeX 03-dag.tex:200-210; 06-stack.tex:46-49, 283-286, 336-345, 376-384, 942-945; 08-bk-axiom.tex:158-164, 194-200;
07-gaps.tex:316-322.

## R3-04 (info, REASONED) The suggested fix's form and its MathLibDebt parenthetical are correct
Precedent: 75135d1ac "bootstrap paper V0.2: the in-scope axiom it names is retired (annotated, not rewritten)" — dateline
"Version 0.2 · 2026-09-29 (V0.1 2026-05-11)", new "Version history" section ("Historical text is annotated, never
rewritten." / "Version 0.2 — 2026-09-29 (session 913) Status correction; no verdict changes."), bracketed
"[V0.2 annotation: retired. Since session 913 this is a theorem of the same name and statement …]" at each site, drafts
edited in parallel, dashboard/src/assets/bootstrap-paper.js regenerated. Same class of paper (pillar paper), same session,
same defect class. Bundler: `node scripts/bundle-riemann-paper.js` (reads Papers/riemann/index.html, writes
dashboard/src/assets/riemann-paper.js). MathLibDebt.lean:452-454 "Depends on: stones_theorem_bijection_nontrivial_axiom
(above) for self-adjointness construction; a theorem since s913, so this dependency is met." — the fix's parenthetical is
accurate. The paper's "MathLibDebt.lean:424" now points 10 lines above the Berry-Keating entry (:434); the annotation may
re-point it. Papers/riemann/index.html is hand-maintained (build.sh only builds the PDF), so HTML and TeX both need edits.

## R3-05 (info, REASONED) Context outside PROSE-03 (not folded into the verdict)
(a) index.html:461 calls the unconditional companion "axiom-discharged" while :675 and 06-stack.tex:380-382 say the
classifier records proof_kind=genuine (by_cases first tactic); .sorry-db at HEAD: status done, proof_kind genuine, tags
[capstone, honest-unconditional]. A V0.1-internal inconsistency predating s913. (b) 06-stack.tex:383 cites
stones_theorem_forward at :1536 — deleted s905 (StonesTheorem.lean:2259 comment). (c) Line citations 2018/2587 are now
2799/4155. Historical text is annotated, not rewritten, so (b)/(c) need at most a Version-history sentence.

## VERDICT
refuted=false. Severity high stands (false published claim on a live route, same class the project fixed for Bootstrap in
this session). Corrected fix = the finding's fix widened to six HTML sites + the full TeX list above, following 75135d1ac.
