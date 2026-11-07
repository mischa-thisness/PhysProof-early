export const meta = {
  name: 'stacks-independent-study',
  description: 'Independent static study of Axiom Math Stacks and PhysProof constraints for an integration plan',
  phases: [
    { title: 'Study', detail: 'web surface, repo static scan, PhysProof overlap, PhysProof constraints, detector transfer' },
    { title: 'Faithfulness', detail: 'adversarial statement-vs-tag check on a deterministic 32-item sample' },
  ],
}

const A = args
const CTX = `You are a research subagent for PhysProof, Mischa's Lean 4 + Mathlib library formalizing physics, computation and information (anchors: Yang-Mills mass gap, It from Bit, AWARENESS). The parent is writing an INDEPENDENT plan for how PhysProof should integrate Axiom Math's "Stacks" (a Lean 4 formalization of the Stacks Project, https://stacks.axiommath.ai, repo https://github.com/AxiomMath/Stacks).

Paths:
- W = ${A.W}  (PhysProof worktree; HEAD ef1273f89 = origin/main). Read PhysProof files ONLY here.
- R = ${A.R}  (fresh clone of AxiomMath/Stacks at 5ed82d14634e8d9576bb844c7bd4e3da66d450e7, the tip on 2026-11-06). Read-only.
- M = ${A.M}  (PhysProof's Mathlib checkout, rev 9d581dfff2e41de989072ea63abf3daf69311520, read-only; W has no .lake of its own).
- E = ${A.E}  (evidence directory in W; write ONLY the one file named for you below).
- Scratch for your own helper scripts: ${A.SCRATCH}/<your-label>/ (create it).

Facts the parent already verified (reuse, do not re-derive unless you find them wrong):
- Stacks lean-toolchain is leanprover/lean4:v4.35.0 (commit 5ed82d14 "bump version to v4.35.0"); README still says v4.34.0-rc2. lakefile.toml requires mathlib rev "v4.35.0" (manifest 56a005855ea17e0b0958f73ec801ae140b0a1679). PhysProof is on Lean v4.36.0-rc2 with Mathlib 9d581dff, which the GitHub compare API reports as 357 commits ahead of 56a00585 and 0 behind.
- StacksCore has 445 modules importing only Mathlib (+Lean); StacksFrontier 62,527 modules importing Mathlib, StacksCore, Std. All 492 / 2,803 distinct Mathlib modules they import exist as files in M.
- Static tag parse (E/tools/tags.py, summary E/tag-inventory-summary.json): 44,463 attribute rows, 16,431 distinct tags (507 in Core, 15,951 in Frontier); the parse also catches some prose mentions inside docstrings, so it slightly overcounts.
- PhysProof's Mathlib already has Mathlib/Tactic/CrossRefAttribute.lean with @[stacks], @[kerodon], @[wikidata], @[lmfdb], @[pibase], @[dlmf], @[oeis] and #stacks_tags; M carries ~404 distinct Stacks tags. PhysProof's own source (W/PhysProof) uses none of these attributes.
- PhysProof's licence is CC0-1.0 (W/LICENSE); Stacks code is Apache-2.0; the Stacks Project text is GFDL.
- formalization.yaml in R declares sorry_count 0, axioms [propext, Classical.choice, Quot.sound], review status "self-assessed".
- The auto-mode safety classifier REFUSED compiling Stacks files locally (executing third-party Lean meta code). So NO build evidence exists in this pass.

HARD RULES:
1. Independence. Three other answers to a similar question exist. Do NOT open, read, grep, list or search: META/claude-project/stacks-axiommath-review-2026-11-07* ; META/codex-stacks-review-2026-11-07 ; META/gemini-stacks-modeling-2026-11-07 ; any PhysProof file whose name starts with StacksCore ; any git branch or ref other than W's HEAD (no git log --all, git branch -a, git show <other-ref>, git grep across refs) ; /home/mischa/.codex/ ; ${A.HOME}/projects/PhysProof-scratch/claude-stacks-review-2026-11-07 ; the memory file project_stacks_review_2026_11_07.md ; the seat mailbox ; the main checkout working tree /home/mischa/projects/PhysProof (except M). If you stumble onto another agent's Stacks analysis, stop reading it and mention that you did.
2. Never execute code from R: no lean, lake, lean --run, elan, scripts or builds on Stacks files. Text reading only (cat, sed, grep, find, wc, and python3 -I scripts you write in your scratch dir that read R's files as data). Do not run Lean or Lake on PhysProof either.
3. Write nothing except E/<your file> and your scratch dir. No git commands that write. Message no one.
4. Honesty over closure. Every claim carries evidence: file:line, a URL with a quote of at most 15 words, or the exact command and its output. Mark anything you could not check UNVERIFIED. Give exact counts with the command that produced them; never estimate silently. "Little or nothing here" is an acceptable finding.
5. GitHub's anonymous API allows 60 requests per hour shared by all agents; prefer reading R's files and HTML pages, and use the API only when nothing else works.

Return your full report as your final text (markdown, under ~2,000 words, dense, evidence-cited), and write the same report to the E file named below.`

const STUDY = [
  { label: 'web-surface', file: 'stacks-web-surface.md', prompt: `Your file: E/stacks-web-surface.md. Topic: Stacks' public surface and data formats.
(a) The site stacks.axiommath.ai: fetch /, /graph, /library, /contributing with curl -sL (raw HTML) and WebFetch. Find the JS bundles and any data endpoints (JSON or similar) behind the graph and library; download them into your scratch dir, record URL, byte size, top-level schema (keys and per-record fields), record counts. Establish the exact per-tag URL scheme (open one tag page, e.g. 00DS) and what a tag page shows (Lean source? tier? review status? dependencies? Mathlib-covered marker? "not applicable" marker?). Answer: is there a machine-readable tag -> declaration -> module -> URL mapping a third party (PhysProof) could consume for cross-links, and is it versioned to a commit?
(b) The blog post https://axiommath.ai/research/the-stacks-project-formalized/ : what it claims (counts, how AxiomProver was used, review process, cache-service plans, roadmap, toolchain-upgrade cadence).
(c) The formalization.yaml schema used in R/formalization.yaml (https://github.com/mathlib-initiative/formalization.yaml , schema v0.4): list its fields and allowed values; is there a public index of projects that publish one; can the schema honestly represent a library like PhysProof that has open sorrys, permanent by-design sorrys and declared non-standard axioms (which fields would carry them)?
(d) GitHub process: read R/.github (workflows, issue templates, CI), and the README/CONTRIBUTING claim flow. Does CI build the full library? Is there an olean cache or release? Tags/releases?
(e) Licence: R/LICENSE (and any NOTICE). Do Stacks docstrings reproduce Stacks Project text (GFDL) verbatim? Compare 3 docstrings against their tag pages on stacks.math.columbia.edu. State the facts relevant to copying Stacks files into a CC0-1.0 repository (W/LICENSE) without giving legal advice.
(f) Does stacks.math.columbia.edu itself link tags to Lean/Mathlib/Axiom declarations (check a tag page, e.g. https://stacks.math.columbia.edu/tag/00DS)?` },
  { label: 'repo-static', file: 'stacks-repo-static.md', prompt: `Your file: E/stacks-repo-static.md. Topic: a static, text-only audit of the Stacks clone R.
(a) Structure: lines of Lean per tier (find ... | xargs wc -l, or python), largest files, chapter organization, and what lives in StacksFrontier/MathlibRegistrations, StacksFrontier/EgaSgaIndex, StacksFrontier/Exercises, StacksFrontier/Examples, StacksCore/Counterexamples.
(b) Refine the tag inventory: re-count @[stacks ...] / @[stacks_fixed ...] attributes and add_to_stacks commands while EXCLUDING occurrences inside comments and docstrings (write a small comment-aware scanner). Report distinct tags per tier, tags carried only by add_to_stacks (i.e. Mathlib already proves them), rows with a partial-coverage comment. If you can get the Stacks Project's own tag list (e.g. the tags/tags file of https://github.com/stacks/stacks-project at commit a5811b23a9bfc23256ca49035d7e121533dd6f29, or master), compute coverage; otherwise say UNVERIFIED.
(c) Trust scan, comment- and string-aware: real occurrences of sorry, admit, native_decide, declared axioms, implemented_by, @[extern], unsafe, opaque, set_option debug.*, Lean.ofReduceBool / Lean.trustCompiler, decide +kernel, maxHeartbeats 0, @[csimp], and meta code (elab/macro/syntax/initialize) outside the Tactic directories. Read every file under StacksCore/Tactic and StacksFrontier/Tactic (KernelApply, HEqCongr, DefinitionArguments, the attribute files) and explain what each does and whether anything could weaken kernel checking or the axiom report.
(d) Conditional and deferred statements: Frontier sometimes keeps a theorem conditional on a deferral hypothesis and deliberately leaves it untagged (see R/StacksFrontier/AlgebraicGeometry/Etale/ElementaryNeighborhood/NoetherianProjectiveSections05ID.lean around line 37). Quantify how many Frontier files/declarations self-describe as conditional, deferred, special-case, weaker, restricted (e.g. Noetherian or affine), and how such cases are tagged or untagged. Give 5 concrete examples with file:line.
(e) Parallel definitions: CONTRIBUTING asks to reuse definitions. On a deterministic sample (e.g. Frontier files whose relative path sha256 starts with "00"), count new structure/class/def declarations and judge how many re-define notions Mathlib already has (search M for the same concept). Report the ratio and examples.
(f) Lean module system: R uses module / public import / @[expose] public section. Does PhysProof use the module system? (count W/PhysProof/**/*.lean files whose first non-comment line is 'module'). What does that imply for importing StacksCore modules into PhysProof modules?` },
  { label: 'overlap', file: 'physproof-stacks-overlap.md', prompt: `Your file: E/physproof-stacks-overlap.md. Topic: real mathematical overlap between PhysProof and Stacks.
PhysProof is physics-first (Yang-Mills, constructive QFT, gauge theory, fiber bundles, quantum information, It from Bit, AWARENESS). Stacks is algebraic geometry, commutative algebra, homological algebra, sites and sheaves, category theory. Lie groups, smooth manifolds, functional analysis, measure theory and probability are NOT Stacks topics. Be skeptical and quantitative.
(a) Census: for W/PhysProof/**/*.lean, count files importing Mathlib.AlgebraicGeometry, Mathlib.CategoryTheory (split Sites/Sheaf/Abelian/Monoidal/Limits/other), Mathlib.Topology.Sheaves, Mathlib.Algebra.Homology, Mathlib.Algebra.Category, Mathlib.RingTheory, Mathlib.RepresentationTheory, Mathlib.FieldTheory, Mathlib.NumberTheory, Mathlib.GroupTheory, Mathlib.LinearAlgebra (and give the denominators: total PhysProof files). List PhysProof's in-house algebra/topology/category constructions (W/PhysProof/CategoryTheory, W/PhysProof/Topology, W/PhysProof/Algebra, W/PhysProof/Foundations/Metatheory/SheafOfSorries.lean, W/PhysProof/Geometry/FiberBundle, homology or cohomology anywhere).
(b) For each overlap area, grep R for concrete Stacks declarations PhysProof could use or that duplicate PhysProof work. Report PhysProof file:line, Stacks file:line, tag and tier. Classify each pair: (A) closes or would shorten an open PhysProof sorry/axiom/blocked item (check W/.sorry-db, W/docs/AXIOM-LEDGER.md, W/docs/MATHLIB-BLOCKERS-REPORT.md for open items in those areas), (B) PhysProof duplicates something Stacks or Mathlib already has, (C) reference only, (D) nothing.
(c) Reverse direction: PhysProof declarations that ARE a Stacks-tagged statement (could carry @[stacks XXXX]); and a SAMPLE (not exhaustive, 10-20) of PhysProof declarations that could carry Mathlib's @[wikidata Q...] or @[dlmf ...] cross-reference (famous theorems, physical constants, special functions). Check Wikidata QIDs only if you can verify them by fetching wikidata.org; otherwise leave the QID UNVERIFIED.
(d) Bottom line: how much of PhysProof would materially benefit from importing Stacks, in numbers.` },
  { label: 'constraints', file: 'physproof-constraints.md', prompt: `Your file: E/physproof-constraints.md. Topic: PhysProof's own rules and surfaces that any Stacks integration must respect.
Read in W: docs/ARCHITECTURE.md, docs/AXIOM-LEDGER.md, docs/VALIDATION-AS-PROOF.md, docs/DASHBOARD-GUIDE.md, docs/PROJECT-CONTEXT.md, docs/UPSTREAM-STRATEGY.md, docs/REPRODUCIBILITY.md, docs/RIGOR-DETECTORS.md, docs/PROOF-EVIDENCE.md, docs/WITNESS-DEPTH.md; skim docs/YANG-MILLS-CONSTRUCTION.md and docs/MATHLIB-BLOCKERS-REPORT.md; state files .governance-state.json, .regime.json, .pillar-progress.json, .proposals.json (open items only), .state/README.md; lakefile.toml, lake-manifest.json, PhysProof.lean (how modules and assertion commands are registered).
Extract every constraint relevant to adding an external Lean library, with file:line: dependency policy and autonomy levels (AUTONOMY.md: new dependency is L2, toolchain pins L3, licence changes L4), the quantumInfo precedent (fork, exact pin, SourceHut mirror, approval record), import-layer rules, axiom-ledger rules and the build-gated assertions (assert_pure_kernel, #axiom_carriers, assert_axiom_retired), how honest counts and the sorry census are scoped (would imported third-party theorems enter counts? which scanner reads what: source tree vs environment), Validation-as-proof (any role for pure mathematics?), reproducibility/exact-commit receipts and CI, the s397 in-house-construction directive and how it reads for importing a peer library, publication rules (what is Mischa's call).
Dashboard: how it is built (look at W/dashboard: src layout, build, data stores, how external references such as the glossary's stacks.math.columbia.edu link render, how a new panel or a cross-reference column would be added, which smoke tests and syntax checks the guide requires). Papers: any companion paper that touches algebraic geometry, sheaves, category theory or Stacks (grep W/Papers), and how papers cite Lean declarations.
End with a numbered list of constraints, each one line with its citation.` },
  { label: 'detectors', file: 'detector-transfer.md', prompt: `Your file: E/detector-transfer.md. Topic: can Stacks serve as an external test set for PhysProof's honesty detectors?
(a) Read W/docs/RIGOR-DETECTORS.md and the Makefile targets conditional-form, axiom-discharge, exfalso, unused-hyp, and any vacuity / warrant-empty / witness-census / axiom-carriers targets; open the scripts they call. For each detector give its input (Lean source text by regex? oleans/environment via lake env lean? a cached census JSON?), what it flags, and whether it can run on a foreign library's source without building it.
(b) For the source-text detectors you MAY run PhysProof's own scripts from W/scripts (trusted code) against Stacks files as DATA, but only after reading the script and confirming it never invokes lean or lake on its inputs and takes a path argument; otherwise reimplement the check in your own scratch script. Never invoke lean or lake on R. Run on all of R/StacksCore and on a deterministic ~1/16 sample of R/StacksFrontier (files whose relative path sha256 hex starts with "0"); report hit counts per detector and per tier, then hand-classify at least 10 hits (true/false positive with reasons). Include the documented conditional case R/StacksFrontier/AlgebraicGeometry/Etale/ElementaryNeighborhood/NoetherianProjectiveSections05ID.lean and its conditional sibling file.
(c) Assess the idea concretely: labels available (Core reviewed vs Frontier unreviewed; partial-coverage attribute comments; self-declared conditional or untagged statements; future Frontier-to-Core promotions as a moving label), what a small fixture would look like without vendoring tens of thousands of modules, and what environment-level detectors would require (a build under Stacks' own toolchain, which was not run here). Say plainly which parts are worth doing and which are not.` },
]

phase('Study')
const studyThunks = STUDY.map(s => () => agent(`${CTX}\n\n${s.prompt}`, { label: `study:${s.label}`, phase: 'Study' }).then(r => ({ label: s.label, file: s.file, report: r })))

const VERDICT = {
  type: 'object',
  properties: {
    items: {
      type: 'array',
      items: {
        type: 'object',
        properties: {
          tag: { type: 'string' }, tier: { type: 'string' }, decl: { type: 'string' }, file_line: { type: 'string' },
          verdict: { type: 'string', enum: ['FAITHFUL', 'PARTIAL-AS-LABELED', 'WEAKER-THAN-LABEL', 'DEFINITION-RISK', 'VACUOUS', 'MISMATCH', 'UNDETERMINED'] },
          reasons: { type: 'string' },
          extra_hypotheses: { type: 'string' },
          custom_defs_checked: { type: 'string' },
          stacks_url: { type: 'string' },
          stacks_statement_quote: { type: 'string' },
          confidence: { type: 'string', enum: ['high', 'medium', 'low'] },
        },
        required: ['tag', 'tier', 'decl', 'file_line', 'verdict', 'reasons', 'confidence'],
      },
    },
    method_notes: { type: 'string' },
  },
  required: ['items', 'method_notes'],
}

const sample = A.sample
const chunks = [0, 1, 2, 3].map(k => sample.filter((_, i) => i % 4 === k))
const faithThunks = chunks.map((items, k) => () => agent(`${CTX}

Your task: an ADVERSARIAL statement-faithfulness check of ${items.length} tagged declarations (deterministic hash-ordered sample; do not substitute others). Write no file; return structured output only.

For each item:
1. Read the declaration at R/<file>:<line>: the full statement and the attribute comment (which may say the declaration covers only part of the tag). For every non-Mathlib constant in the statement (a Stacks-defined def/structure/class/abbrev), open its definition in R and check it is not degenerate (always True/⊤/0/empty, Prop placeholder, or an unrelated notion wearing the source's name). Check whether Mathlib in M already defines the notion.
2. Fetch the Stacks tag page https://stacks.math.columbia.edu/tag/<TAG> (the library pinned statements to Stacks commit a5811b23; the live site may differ slightly, note it if so).
3. Verdict: FAITHFUL (the tag, or exactly the part the comment declares, in the source's generality); PARTIAL-AS-LABELED (a part or special case, and the comment says so accurately); WEAKER-THAN-LABEL (extra hypotheses or restrictions the comment does not disclose); DEFINITION-RISK (hinges on a custom definition you could not confirm, or that looks off); VACUOUS (hypotheses unsatisfiable or conclusion trivial); MISMATCH (a different statement); UNDETERMINED. Look actively for undisclosed hypotheses, special cases, and degenerate definitions. When unsure, say UNDETERMINED, never FAITHFUL by default. Quote the Stacks statement (at most 15 words) and name the extra hypotheses explicitly.

Items (JSON): ${JSON.stringify(items)}`, { label: `faith:${k}`, phase: 'Faithfulness', schema: VERDICT }).then(r => ({ chunk: k, result: r })))

const [study, faith] = await Promise.all([parallel(studyThunks), parallel(faithThunks)])
return { study: study.filter(Boolean), faith: faith.filter(Boolean), dropped_study: study.filter(x => !x).length, dropped_faith: faith.filter(x => !x).length }
