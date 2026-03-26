# Feature Landscape: v4.0 Mathematical Papers

**Domain:** AI-generated PhD-level mathematical papers for a formal verification dashboard
**Researched:** 2026-03-25
**Overall confidence:** HIGH (based on existing dashboard architecture analysis, KaTeX documentation, CSS theorem environment patterns, and LeanBlueprint/doc-gen4 prior art)

## Table Stakes

Features that academic readers and mathematicians expect. Missing any of these makes the papers look unprofessional or unusable for their intended audience.

| Feature | Why Expected | Complexity | Notes |
|---------|--------------|------------|-------|
| Theorem/Definition/Lemma/Proposition environments | Every mathematical paper uses numbered, labeled environments. Readers visually scan for them. Without these the document reads like a blog post, not a paper. | Medium | CSS `counter-increment` for numbering + semantic HTML `<div class="theorem">`. KaTeX does NOT support these natively (confirmed: [KaTeX/KaTeX#2038](https://github.com/KaTeX/KaTeX/issues/2038) closed as out-of-scope). Must be implemented as HTML+CSS wrapping KaTeX math spans. |
| Proof environments with QED symbol | The Halmos tombstone (a filled or empty square) at end of proofs is the universal "proof complete" marker. Its absence signals amateur typesetting. | Low | CSS `::after` pseudo-element on `.proof` container with `content: "\25A0"` (filled) or `"\25FB"` (open). Use `display: flex` with a skinny right column holding the tombstone for reliable placement. |
| KaTeX inline and display math | Mathematical content is the core payload. Every formula, equation, and symbol must render cleanly. | Low | Already loaded in dashboard (KaTeX 0.16.21 CSS linked, JS lazy-loaded). Blueprint rendering already uses `data-tex` attribute pattern with `renderBlueprintMath()`. Reuse this exact pattern. |
| Automatic numbering | Theorems, definitions, lemmas, etc. should be numbered sequentially within each paper (e.g., Theorem 1, Definition 2, Lemma 3). Readers need to reference specific results. | Low | CSS counters: `counter-reset: theorem-env` on paper container, `counter-increment: theorem-env` on each `.thm-env` element, `content: "Theorem " counter(theorem-env) "."` via `::before`. Single shared counter across all environment types (standard in most mathematical writing). |
| Section structure with headings | Papers need logical sections (Introduction, Definitions, Main Results, Proofs, Open Problems, References). | Low | Standard HTML `<h2>`/`<h3>` with existing modal heading styles. |
| Bibliography/references section | Every claim needs attribution. Readers expect numbered references at the bottom, matching inline citations. | Medium | Generate `[1]`, `[2]`, ... reference list from `.references-db` entries for the file. Inline citations as `<a href="#ref-N">[N]</a>` linking to the bibliography section. |
| Inline citations linking to bibliography | `[RS75]` or `[1]` style references in the prose that jump to the bibliography. | Low | Anchor links within the modal. Generate citation keys from author-year or sequential numbering. |
| Clean typography | Serif body font, proper spacing, readable line heights. The visual impression must say "academic document" not "dashboard widget". | Low | CSS: `font-family: 'Computer Modern', 'Latin Modern', Georgia, 'Times New Roman', serif` for body text. `line-height: 1.8`. `max-width: 680px` for readability. Consider loading CMU Serif as a web font (14KB woff2) for authentic LaTeX feel, or fall back to system serif. |
| Responsive modal with scroll | Papers are long. The modal must scroll vertically, handle wide equations without horizontal overflow, and work on tablet screens. | Low | Existing modal pattern (`max-height: 85vh; overflow-y: auto`) handles this. Add `max-width: 960px` (wider than default 800px) for papers. Add `overflow-x: auto` on math blocks for wide equations. |
| Open problem sections where sorry exists | A sorry in the Lean source is an open problem. Papers must present these honestly as gaps, not hide them. | Medium | Map sorry entries from `.sorry-db` to paper sections. Style as a distinct "Open Problem" callout with difficulty rating, strategy hints, and blocking dependencies. This is where the paper becomes a research tool, not just exposition. |

## Differentiators

Features that set PhysProof papers apart from any other mathematical documentation. These exploit the unique position of having both formal proofs AND AI-generated exposition AND a live verification project.

| Feature | Value Proposition | Complexity | Notes |
|---------|-------------------|------------|-------|
| Three-depth layering (Expository / Survey / Full) | No existing system generates mathematical documents at three sophistication levels from the same source. The reader gets: (1) physics intuition anyone can read, (2) theorem statements with proof sketches for working mathematicians, (3) full mathematical arguments where proofs exist. This is the headline feature. | High | Requires the AI generation prompt to explicitly produce three layers. Structure as collapsible sections or tabbed view within the paper. The expository layer draws from existing narratives; the survey layer summarizes theorem statements; the full layer includes complete proof arguments or detailed open problem analysis. |
| Sorry-to-open-problem mapping with metadata | Every `sorry` becomes a named "Open Problem N" with: difficulty rating, known strategy, blocking dependencies, attempt history, and estimated effort. No other documentation system turns proof gaps into structured research problems. | Medium | Pull from `.sorry-db` fields: `difficulty`, `strategy`, `reference`, `blocked_by`, `blocks`, `attempt_history`. Render as a visually distinct callout box (like the existing `bp-open-box` pattern but richer). Include "This problem blocks: [list]" to show downstream impact. |
| Lean source linking (click to view) | Each theorem/definition name links directly to the Lean source via the existing lean-file-modal viewer. The reader can verify any claim against the actual formalization. | Low | Existing `openLeanFile()` function + `/api/lean-file` endpoint. Just add `data-file` and `data-line` attributes to declaration names. Pattern already proven in blueprint rendering. |
| Proof status badges inline | Each theorem/definition shows a colored badge: "Proved" (green), "Open" (amber), "Blocked" (red). At a glance, readers see what's verified vs. what's claimed. | Low | Reuse existing `.bp-proved` / `.bp-sorry` / `.bp-complete` badge CSS classes. |
| Dependency visualization within paper | A mini dependency graph showing how theorems in THIS paper relate to each other and to external dependencies. Which results feed into which. | Medium | Small SVG or ASCII-art DAG at the top of the paper, derived from `blocks`/`blocked_by` fields filtered to declarations in this file. Simpler than the full dashboard graph. Could be a linear chain diagram for most files. |
| Cross-paper navigation | "See also: [Spectral Theorem Paper], [Stone's Theorem Paper]" links that open the paper for a dependency or downstream file. | Low | Generate from import graph. Each paper link calls the same `openPaper(filePath)` function. |
| Notation index | A "Notation" section listing all mathematical symbols used in the paper with their definitions. Critical for physics papers where notation varies between communities. | Medium | Parse from Lean `notation` and `scoped notation` declarations in the source file. Also include standard conventions (inner product linearity, metric signature). |
| Progress summary | A concise "N of M results formally verified" line at the top of each paper, with a thin progress bar. Immediately communicates how complete this area is. | Low | Calculate from sorry-db: count done vs. total for declarations in this file. Render as text + thin bar (reuse `detail-integrity` pattern). |
| Collapsible proof blocks | Full proofs can be long. Let readers expand/collapse individual proofs while keeping theorem statements visible. | Low | HTML `<details><summary>Proof.</summary>...</details>` with CSS styling. The summary shows "Proof." and the QED symbol appears at the end of the expanded content. |
| Equation numbering with references | Display equations numbered `(1)`, `(2)`, etc. with in-text references like "by equation (3)". Standard in physics papers. | Medium | CSS counters for equations (separate counter from theorem environments). KaTeX `\tag{N}` for display-mode equations. Cross-references require a two-pass approach in generation: first pass assigns numbers, second pass resolves references. |

## Anti-Features

Features to explicitly NOT build. Each represents a tempting but wrong direction.

| Anti-Feature | Why Avoid | What to Do Instead |
|--------------|-----------|-------------------|
| PDF generation | SERVER-SIDE PDF is explicitly out of scope (PROJECT.md). Adds massive dependencies (Puppeteer/wkhtmltopdf), Worker can't run them, and HTML+KaTeX papers are shareable and linkable. | `@media print` CSS for clean printing. Browsers print to PDF natively. |
| LaTeX source export | Maintaining a LaTeX backend doubles the work for every paper feature. LaTeX compilation requires a full TeX distribution not available in Workers. | Keep generation target as structured JSON/HTML. If someone wants LaTeX, the Lean source + references are better starting material than a degraded export. |
| Real-time paper generation on Worker | Claude API calls take 30-60s and cost $0.05-0.15 per paper. Workers have 30s CPU time limit. Real-time generation would be slow, expensive, and unreliable. | Pre-generate papers via `make papers` script (like `make narratives`). Store rendered HTML in KV. Serve statically. |
| Editable papers in browser | The dashboard is read-only (established constraint). Adding editing means auth, conflict resolution, persistence. Papers are generated artifacts. | Papers regenerate on `make papers`. To change content, modify the Lean source and regenerate. |
| Full BibTeX/CSL bibliography engine | Massive scope creep. 200 references don't need a citation management system. | Simple numbered reference list generated from `.references-db`. Author-year or sequential numbering. |
| Custom math fonts beyond KaTeX defaults | KaTeX ships with its own math fonts (based on Computer Modern). Loading additional math font families (STIX, Libertinus Math) bloats page weight and risks rendering inconsistencies. | Use KaTeX's built-in fonts for math. Use a lightweight serif for prose (system serif stack or a single 14KB woff2 file for Computer Modern text). |
| Collaborative annotation | Hypothesis integration already exists for the project. Building a second annotation layer on papers duplicates functionality. | Link papers to the existing Hypothesis annotation layer via `data-hypothesis-trigger` attributes. |
| Auto-generating papers for every file on every build | 75+ files at $0.05-0.15/paper = $4-11 per run. Running on every build is expensive and slow. | Generate incrementally: only regenerate papers where the source hash changed (same pattern as narrative caching with content hashes). |
| Interactive proof stepping | Step-by-step proof replay (like Lean's InfoView) requires deep integration with the Lean server. Far beyond HTML rendering scope. | Link to the Lean source. Serious readers who want step-by-step can check out the repo and open it in VS Code. |
| Separate paper viewer page | A new `/paper/:id` route adds routing complexity, breaks the SPA pattern, and fragments the UX. | Papers open in a modal (same pattern as blueprints, Lean source, journals). Wider modal (`max-width: 960px`) for readability. |

## Feature Dependencies

```
Lean source files + .sorry-db + .references-db + .narratives-db
    |
    v
Paper generation script (make papers / generate-papers.py)
    |-- Reads Lean source for declarations, docstrings, type signatures
    |-- Reads .sorry-db for status, difficulty, strategy, attempts
    |-- Reads .references-db for bibliography entries
    |-- Reads .narratives-db for expository hooks
    |-- Calls Claude Opus for three-depth paper content
    |-- Outputs .papers-db (JSON: {files: {path: {html, hash, generated_at}}})
    |
    v
push-dashboard.sh modification (sync .papers-db to KV)
    |-- Store each paper as "paper:<filePath>" in KV (same pattern as blueprints)
    |
    v
/api/paper endpoint on Worker
    |-- GET /api/paper?path=PhysProof/Path/File.lean
    |-- Returns pre-rendered HTML from KV
    |
    v
Paper modal in shell.js
    |-- openPaper(filePath) function
    |-- Fetches /api/paper, injects into paper-modal body
    |-- Runs renderPaperMath() for KaTeX rendering
    |-- Binds click handlers for Lean source links, cross-paper links
    |
    +---> Paper CSS (paper.js style module)
    |     |-- Theorem/definition/lemma/proof environments
    |     |-- CSS counters for numbering
    |     |-- QED tombstone
    |     |-- Open problem callout boxes
    |     |-- Bibliography formatting
    |     |-- Collapsible proofs (<details>)
    |     |-- Print styles
    |
    +---> "Paper" link in detail panel
    |     |-- Add alongside existing "Blueprint" link
    |     |-- Same pattern: <a class="paper-link" data-file="...">
    |
    +---> Three-depth navigation
          |-- Tabs or collapsible sections for Expository / Survey / Full
          |-- User preference remembered in localStorage
```

### Critical Path

```
Paper generation script --> KV storage + API --> Modal + CSS rendering
```

The script is the bottleneck. Everything else follows established patterns from blueprint/narrative implementation.

### Parallel Tracks

```
Track A: Generation script (Python, Claude API)
Track B: Paper CSS + modal HTML (dashboard frontend)
Track C: API endpoint + KV storage (Worker backend)
```

Tracks B and C can be built with static test content while Track A is developed.

## MVP Recommendation

### Phase 1: Render (Build the container before filling it)

1. **Paper CSS module** (`dashboard/src/styles/paper.js`) -- Theorem/definition/proof environments with CSS counters, QED symbol, open problem callouts, bibliography list, collapsible proofs. Test with hand-crafted HTML.
2. **Paper modal + API endpoint** -- `paper-modal` in shell.js, `/api/paper` route, "Paper" link in detail panel. Follow blueprint pattern exactly.
3. **Paper link in detail panel** -- Add "Paper" badge next to "Blueprint" in `renderDetail()`.

### Phase 2: Generate (Fill the container)

4. **Paper generation script** (`scripts/generate-papers.py`) -- Claude Opus reads Lean source + sorry-db + references-db + narratives-db, produces three-depth structured HTML. Cache with content hashes.
5. **Pipeline integration** -- Add `make papers` target, integrate into `make regenerate`.

### Phase 3: Polish (Make it shine)

6. **Sorry-to-open-problem mapping** with full metadata (difficulty, strategy, attempts, blockers).
7. **Cross-paper navigation** via dependency links.
8. **Dependency mini-graph** at paper top.
9. **Notation index** parsed from Lean source.
10. **Equation numbering** with cross-references.

### Defer

- **Progress summary**: Low effort, add whenever convenient.
- **Notation index**: Valuable but parsing Lean notation declarations is tricky. Add after core papers work.
- **Equation numbering with cross-references**: Two-pass generation adds complexity. Add in a polish pass.

## Complexity Budget

| Feature | Estimated Lines | Where |
|---------|----------------|-------|
| Paper CSS module | 200-300 | `dashboard/src/styles/paper.js` |
| Paper modal HTML | 30-50 | `dashboard/src/html/shell.js` |
| Paper modal JS (open, render math, bind links) | 80-120 | `dashboard/src/html/shell.js` |
| API endpoint | 15-20 | `dashboard/src/api/routes.js` |
| Detail panel "Paper" link | 10-15 | `dashboard/src/html/shell.js` (renderDetail) |
| Push-dashboard.sh modification | 20-30 | `scripts/push-dashboard.sh` |
| Generation script | 300-500 | `scripts/generate-papers.py` |
| **Total** | **~650-1035** | |

This is comparable to the blueprint system (~800 lines across generation + rendering).

## Competitive Landscape

| System | What It Does | What PhysProof Papers Add |
|--------|-------------|--------------------------|
| LeanBlueprint (PatrickMassot) | plasTeX-based LaTeX-to-HTML with dependency graphs, `\lean` and `\leanok` macros | PhysProof papers add three-depth layering, AI-generated exposition, sorry-to-open-problem mapping, and live dashboard integration |
| doc-gen4 (Lean FRO) | Auto-generated API docs from Lean source with docstrings | PhysProof papers add narrative prose, physics context, proof exposition beyond API signatures |
| LeanArchitect (2026) | Extracts blueprint metadata from Lean annotations, auto-generates LaTeX content | PhysProof papers are richer (AI-generated multi-depth exposition) and rendered as HTML (no LaTeX toolchain needed) |
| Mathlib docs | API reference with declaration types, links, search | PhysProof papers are expository documents for readers, not API references for developers |
| Existing PhysProof blueprints | Code-level documents showing Lean definitions, sorry status, progress | Papers are the narrative counterpart: why, not just what. Blueprints show the tree; papers tell the story of the forest. |

The unique position: no existing system combines AI-generated three-depth mathematical exposition with live formal verification status tracking and open problem cataloguing. The closest is LeanBlueprint, which requires manual LaTeX authoring and has no sorry-to-open-problem mapping.

## Sources

- [KaTeX supported functions](https://katex.org/docs/supported.html) -- confirmed current feature set, no theorem environments
- [KaTeX#2038: Add lemma, proof and theorem environment](https://github.com/KaTeX/KaTeX/issues/2038) -- confirmed out-of-scope for KaTeX, HTML+CSS is the recommended approach
- [Mimicking LaTeX theorem environments with CSS](https://sverona.dev/blog/mimicking-latex-theorem-environments-with-css/) -- CSS counter pattern for theorem numbering
- [LeanBlueprint (PatrickMassot)](https://github.com/PatrickMassot/leanblueprint) -- prior art for formalization blueprints
- [LeanArchitect: Automating Blueprint Generation](https://arxiv.org/abs/2601.22554) -- 2026 paper on automated blueprint extraction
- [doc-gen4](https://github.com/leanprover/doc-gen4) -- Lean 4 documentation generator
- [LaTeX Theorem-like Environments for the Web](https://drz.ac/2013/01/17/latex-theorem-like-environments-for-the-web/) -- reference for HTML theorem environment patterns
- [Terence Tao: Formalizing PFR in Lean4 using Blueprint](https://terrytao.wordpress.com/2023/11/18/formalizing-the-proof-of-pfr-in-lean4-using-blueprint-a-short-tour/) -- real-world blueprint usage at research frontier
- Existing PhysProof dashboard source analysis: `dashboard/src/html/shell.js` (blueprint rendering, KaTeX integration, modal patterns), `dashboard/src/styles/base.js` (blueprint CSS classes), `scripts/generate-blueprints.py` and `scripts/generate-narratives.py` (generation patterns)
- `.sorry-db` schema analysis (fields: status, difficulty, strategy, reference, blocked_by, blocks, attempt_history)
- `.references-db` schema analysis (75 files with typed reference entries: PAPER, TEXTBOOK, EXPERIMENT, OPEN)
