# Project Research Summary

**Project:** PhysProof Dashboard v4.0 — AI-Generated Mathematical Papers
**Domain:** Academic math paper rendering on a Cloudflare Worker dashboard
**Researched:** 2026-03-25
**Confidence:** HIGH

## Executive Summary

The v4.0 milestone adds AI-generated PhD-level mathematical papers to the existing PhysProof dashboard, transforming Lean source code into beautifully typeset academic documents with theorem environments, display math, bibliographies, and honest sorry-to-open-problem mapping. The research conclusion is reassuringly minimal: the existing dashboard architecture already provides every infrastructure component needed. KaTeX for math rendering is already loaded for blueprints. Cloudflare KV for content storage is proven with blueprints and narratives. The modal popup system handles blueprints, journals, and Lean source files. Python scripts calling Claude CLI for AI generation are proven in `generate-narratives.py`. A Lean-to-LaTeX conversion system with 70+ Unicode mappings already lives in `generate-blueprints.py`. No new npm packages, no framework changes, no new APIs are required. The three genuine additions are: the KaTeX auto-render extension (~12KB CDN), Latin Modern Roman web font (~3KB CSS from CDN) for academic typography, and custom CSS theorem/proof environments via CSS counters — because KaTeX explicitly does not support `\begin{theorem}` environments (confirmed: KaTeX#2038, KaTeX#1365).

The recommended approach builds in strict dependency order: construct and validate the rendering container first (CSS + modal + API endpoint, tested with static HTML), then build the generation pipeline (Claude Opus prompt + validation + caching), then integrate and polish. This order means any DOMPurify/KaTeX ordering bugs or modal UX failures are caught before spending API budget on generation. The critical path is: generation script → KV storage → API endpoint → modal render. Only the generation script is net-new work of significant size; everything else is a modification of existing patterns that run in production today.

The most dangerous risk is not technical but epistemic: Claude Opus will hallucinate plausible-sounding proof sketches for theorems that are only `sorry`'d in Lean. This directly violates PhysProof's core principle of mathematical honesty. Prevention requires injecting sorry-db status per theorem into every generation prompt, explicitly prohibiting "we have shown" or "this proves" language for open items, and running post-generation validation that cross-references any proof-claiming language against the sorry-db done set. A second content risk is notation inconsistency across 88+ independently generated papers — prevented by creating `scripts/lib/notation.json` before generation begins and including it as a hard constraint in every prompt. Both risks are architectural: they must be decided upfront in prompt design, not patched after generation.

## Key Findings

### Recommended Stack

The existing stack (Cloudflare Worker, KV, KaTeX 0.16.21, esbuild, vanilla JS) handles everything. No new npm packages, no Pandoc, no PDF pipeline. The `lean_to_latex()` function and `LEAN_TO_LATEX` dict already in `generate-blueprints.py` should be extracted to a shared module `scripts/lib/lean_latex.py` rather than duplicated.

**Core technologies:**
- KaTeX auto-render 0.16.21 (CDN, 12KB): parse `$...$` and `$$...$$` in paper prose — version-matches existing KaTeX load, official extension; preferred over explicit `data-tex` spans for flowing prose
- Latin Modern Roman 1.0.1 (CDN): serif body font scoped to `.paper-body` — the canonical academic paper font, recognizable to physicists and mathematicians as "this looks like a paper"
- Custom CSS theorem environments (no library): amsthm-style Theorem/Lemma/Definition/Proof/Remark numbered via `counter-increment` and `::before` pseudo-elements — KaTeX does not and will not support these natively
- `scripts/generate-papers.py` (new): three-depth AI generation following `generate-narratives.py` pattern exactly, 4096 token budget, SHA-256 content hash caching
- `/api/paper` route (new Worker route, ~30 lines): serves `paper:<path>` KV keys, mirrors `/api/blueprint` exactly
- `scripts/lib/lean_latex.py` (extracted from generate-blueprints.py): shared Lean-to-LaTeX for both blueprints and papers, with additions for display-mode output

**What was explicitly rejected:**
- MathJax 3: adds 300KB; KaTeX already loaded and sufficient
- kmill/LeanTeX: requires Lean 4.21.0, PhysProof uses 4.29.0-rc6; wrong tool (converts kernel terms, not source text)
- Pandoc/Quarto: massive overkill for modal popups in a Worker
- Server-side KaTeX pre-rendering: triples KV storage; DOMPurify would strip the pre-rendered HTML's `style` attributes
- PDF generation: explicitly out of scope per project requirements

### Expected Features

**Must have (table stakes):**
- Theorem/Definition/Lemma/Proposition/Corollary environments with auto-numbering — absence signals amateur typesetting to any academic reader
- Proof environments with QED tombstone (Halmos square via `\25A0`) — universal "proof complete" marker; its absence is immediately noticeable
- KaTeX inline and display math rendering — core payload; already loaded in dashboard, zero incremental cost
- Section structure (Introduction, Definitions, Main Results, Proofs, Open Problems, References) — standard academic document shape
- Bibliography section from `.references-db` entries — sequential numbering only, no full BibTeX engine needed
- Academic typography — Latin Modern Roman body, 1.8 line-height, ~680px text column inside the wider 900px modal
- Responsive scrolling modal with sticky header — existing modal pattern extended; both top and bottom close buttons for long papers
- Open problem sections for sorry'd theorems — each sorry becomes a named research gap with difficulty, strategy, and blocking dependencies

**Should have (differentiators):**
- Three-depth layering (Expository / Survey / Full) — the headline feature; no existing system (LeanBlueprint, doc-gen4, LeanArchitect) generates three sophistication levels from the same formal source
- Live sorry status overlay — theorem environments get green/amber left borders from current sorry-db at render time via `data-decl` attributes, decoupling expensive AI regeneration from cheap status updates
- Sorry-to-open-problem mapping with full metadata — difficulty, strategy, attempt history, downstream impact list ("this blocks: [N]")
- Lean source linking — declaration names as clickable links to `openLeanFile()`
- Proof status badges inline — reuse existing `.bp-proved` / `.bp-sorry` CSS classes
- Collapsible proof blocks — `<details><summary>Proof.</summary>...</details>`, standard HTML5
- Cross-paper navigation — "See also" links to dependency/downstream file papers via `openPaper(filePath)`
- Progress summary banner — "Verified: X/Y theorems" computed live from sorry-db at render time

**Defer to v2+:**
- Dependency mini-graph at paper top (derived from blocks/blocked_by, adds parsing complexity)
- Notation index (valuable but parsing Lean `notation` declarations requires careful heuristics)
- Equation numbering with cross-references (two-pass generation needed)
- Full-page paper view at `/paper/:id` route (progressive enhancement; adds routing complexity)
- `history.pushState` for deep linking and back-button close

**Explicit anti-features:**
- PDF generation (Worker cannot run Puppeteer; `@media print` is the answer)
- LaTeX source export (doubles work; Lean source is better starting material)
- Real-time paper generation on Worker (30s CPU limit; $0.05-0.15/paper; use pre-generation)
- Collaborative annotation (Hypothesis integration already exists; don't duplicate)
- Full BibTeX/CSL bibliography engine (200 references don't need citation management)

### Architecture Approach

Papers combine the blueprint pattern (structured HTML with math) and the narrative pattern (AI-generated content) into a single pipeline. The key architectural decisions are all made: store LaTeX delimiters as plain text (not pre-rendered KaTeX HTML) so DOMPurify can sanitize safely before client-side rendering; store as individual KV keys (`paper:<path>`) not aggregated (88 papers at 15-30KB each would be 1.3-2.6MB in a single key); overlay live sorry status at render time from current sorry-db rather than baking status into paper HTML (decouples $0.10/paper generation from frequent sorry status changes). The most critical ordering constraint in the entire implementation: DOMPurify sanitization runs BEFORE `renderMathInElement()`, never after.

**Major components:**
1. `scripts/generate-papers.py` — reads Lean source + sorry-db + references-db + narratives-db, calls Claude Opus via CLI with three-depth prompt, validates KaTeX math blocks and citation integrity, caches to `.papers-db` with SHA-256 content hashes, outputs HTML articles with `$...$` LaTeX delimiters
2. `scripts/push-dashboard.sh` (modified) — syncs `.papers-db` to KV as individual `paper:<path>` keys plus lightweight `paper-index` (metadata only, loads with initial state)
3. `/api/paper` route in Worker (~30 lines) — serves paper HTML from KV on demand; exact mirror of `/api/blueprint`
4. `dashboard/src/styles/paper.js` (new CSS module, ~250 lines) — amsthm-style environments via CSS counters, academic typography scoped to `.paper-body`, status overlay classes (`.theorem-proved`, `.theorem-open`), open problem callout boxes, print styles
5. `dashboard/src/html/shell.js` (modified) — adds `#paper-modal` (max-width 900px), `openPaper()` function, `renderPaperMath()` with auto-render, `data-decl` sorry status overlay logic, "Paper" link in `renderDetail()`
6. `scripts/lib/lean_latex.py` (extracted from generate-blueprints.py) — shared Lean-to-LaTeX with additions for display-mode output

**Scalability:** Individual KV keys keep per-request fetch constant at ~15-30KB regardless of corpus size. At 88 papers the total KV footprint is ~1.8MB — well within limits. Generation cost is ~$9 for the full 88-node corpus, falling to ~$1-2/session for incremental regeneration of changed files.

### Critical Pitfalls

1. **DOMPurify strips KaTeX output** — DOMPurify must run BEFORE `renderMathInElement()`, never after. Store papers with `$...$` delimiters as plain text; DOMPurify preserves these. Auto-render processes them into KaTeX DOM; that output is never re-sanitized. Pre-rendering KaTeX to HTML and then sanitizing destroys the math. This is the single most likely silent failure mode on first deploy.

2. **Hallucinated proofs for sorry'd theorems** — inject sorry-db status per declaration into the generation prompt; explicitly prohibit proof-claiming language for `status: open` entries; post-generation grep for "we have shown," "this proves," "QED" cross-referenced against sorry-db done set. Any mismatch is a generation failure requiring human review. This is PhysProof's cardinal sin in paper form.

3. **KaTeX-incompatible LaTeX commands** — Claude defaults to standard LaTeX (`\begin{align}`, `\label{}`, `\eqref{}`, `\newcommand`). Explicitly ban these in the prompt; provide a KaTeX-compatible subset and project-wide macro preamble. Validate each math block through `katex.renderToString()` in Node.js during `make papers` before storing. Store papers with `[MATH ERROR]` placeholders rather than blocking generation entirely.

4. **Notation inconsistency across 88+ independently generated papers** — create `scripts/lib/notation.json` before any generation runs. Include it in every paper generation prompt as a hard constraint. Post-generation: grep for known violations (bare `H` for Hilbert space, wrong inner product convention, inconsistent spectrum notation). This must be treated as infrastructure, not a nice-to-have.

5. **Hallucinated or fabricated citations** — restrict citations to the node's `.references-db` entries only; instruct Claude explicitly not to add references beyond the provided list; strip specific theorem/section numbers from citations unless they come from curated metadata. Every citation not in the source reference list is flagged as a generation failure.

## Implications for Roadmap

The phase structure follows a strict principle: build and validate the container before filling it, then validate content integrity before polishing.

### Phase 1: Rendering Infrastructure

**Rationale:** The generation script is worthless until the render path is proven. Building CSS + modal + API endpoint first, tested with hand-crafted static HTML, front-loads the DOMPurify/KaTeX ordering issue (Pitfall 1), modal UX failures on long content (Pitfall 6), and mobile display math overflow (Pitfall 12) into the cheapest possible moment to fix them. No API budget is spent until rendering is validated.

**Delivers:** A working paper modal that correctly renders theorem environments, KaTeX math, status overlays, and academic typography when given any conformant paper HTML. Detail panel "Paper" link visible. API endpoint returns 404 (not yet populated, but wired).

**Addresses:** All table-stakes features (theorem environments, proof environments with QED, KaTeX math, academic typography, responsive modal, section structure).

**Avoids:** Pitfall 1 (DOMPurify ordering — established from day one before any generated content exists), Pitfall 6 (modal UX — validated with long hand-crafted test content at 375px and 1440px), Pitfall 12 (mobile equation overflow — CSS `overflow-x: auto` + tested with wide matrix examples), Pitfall 14 (bundle size — only ~80 lines of new Worker code total).

**Files touched:** `dashboard/src/styles/paper.js` (new, ~250 lines), `dashboard/src/html/shell.js` (add `#paper-modal`, `openPaper()`, `renderPaperMath()`, "Paper" link), `dashboard/src/api/routes.js` (add `/api/paper` route, ~30 lines), `Makefile` (add `make papers` stub).

### Phase 2: Generation Pipeline

**Rationale:** With the render path proven, the generation script targets a known-good container. The generation script is the only net-new piece of significant work (~400 lines). This phase includes the validation pipeline because generation without validation produces papers that silently violate PhysProof's honesty constraints — the hallucinated proof pitfall (Pitfall 3) and KaTeX error pitfall (Pitfall 2) both require validation infrastructure that must ship with the first generated papers.

**Delivers:** `generate-papers.py` that produces three-depth papers for all 88+ nodes, cached in `.papers-db`, synced to KV, visible in the dashboard. The live sorry status overlay (data-decl attribute binding) ships here. Incremental regeneration (content hash caching) ships here.

**Uses:** Claude Opus via CLI (existing OAuth), KaTeX via Node.js for validation only (not in Worker), SHA-256 content hashing (pattern from narratives), `.sorry-db` and `.references-db` as primary inputs, `scripts/lib/notation.json` (created first, before prompt is finalized).

**Implements:** The full generation → cache → sync → serve architecture. Also delivers `scripts/lib/lean_latex.py` (extracted from generate-blueprints.py), `scripts/lib/notation.json` (notation table), and the push-dashboard.sh paper sync modification.

**Avoids:** Pitfall 2 (KaTeX commands — explicit banned list in prompt + Node.js validation), Pitfall 3 (hallucinated proofs — sorry-db injection + post-generation grep), Pitfall 4 (notation inconsistency — notation.json in every prompt), Pitfall 5 (KV bloat — individual keys + lightweight index), Pitfall 7 (Lean-to-informal translation errors — Lean-to-Math translation guide in prompt), Pitfall 9 (fabricated citations — restricted citation list), Pitfall 10 (Markdown-LaTeX conflict — HTML storage only), Pitfall 13 (stale papers — live status overlay decouples text from status).

**Anti-pattern to avoid:** Do NOT add paper generation to `make end`. Paper generation runs via `make papers` or `make regenerate` only. Claude API failures should never block the commit pipeline.

**Research flag:** Run 3-5 pilot papers (one simple file, one complex file, one file with many sorrys) before generating all 88. Review output manually; tune prompt. Budget for 2-3 prompt revision cycles before locking the template.

### Phase 3: Differentiators and Polish

**Rationale:** With papers generating correctly and rendering cleanly, add the features that make PhysProof papers unique in the academic formalization landscape. These are all incremental additions to a working base; none require architectural changes.

**Delivers:** Cross-paper navigation, full sorry-to-open-problem metadata display (difficulty + strategy + attempt history + downstream impact), collapsible proof blocks, progress summary banner ("Verified: X/Y"), and as time and complexity allow: dependency mini-graph, notation index, equation numbering.

**Uses:** Existing `blocks`/`blocked_by` from sorry-db (for cross-paper and open-problem features), existing `openPaper()` from Phase 1, existing CSS module from Phase 1.

**Addresses:** Differentiator features — three-depth tabbed/collapsible navigation (prompt architecture from Phase 2 already produces three layers; this makes them user-navigable), rich sorry-to-open-problem mapping, Lean source deep linking, collapsible proofs.

**Avoids:** Pitfall 8 (KaTeX performance — add `requestIdleCallback` batching if profiling reveals > 200ms render time; measure first), Pitfall 11 (accessibility — add `aria-label` attributes on math containers as progressive enhancement, accept KaTeX MathML gap as known limitation).

### Phase Ordering Rationale

- Render-before-generate: prevents discovering DOMPurify/KaTeX ordering bugs after spending $9 on generation API calls; validates modal UX with real content before users see it
- Generation-before-polish: prevents building cross-paper navigation and dependency mini-graphs on top of papers that have systematic prompt problems
- Live status overlay (Phase 2) means Phase 3 features never require paper regeneration to show new proofs — a decision that compounds in value every session
- `make papers` is intentionally decoupled from `make end` (established in Phase 2) so API failures never block commits; this constraint shapes the Makefile design

### Research Flags

**Phases needing deeper research during planning:**
- **Phase 2 (Prompt engineering):** The three-depth prompt structure needs prototyping before committing to a template. The KaTeX-compatible subset whitelist, canonical notation table, sorry-status injection format, and Lean-to-Math translation guide all require empirical validation with test papers. Plan for iteration before running at full scale.
- **Phase 2 (Content hash invalidation policy):** Determine which sorry-db field changes should invalidate a paper's cache. Status changes should NOT (that's the overlay's job). Strategy/difficulty/reference changes SHOULD (they affect paper content). This policy needs explicit specification before implementation.
- **Phase 2 (`data-decl` naming alignment):** The live status overlay requires that `data-decl` attribute values in generated HTML match sorry-db keys exactly. Verify the key format (likely full Lean declaration name, e.g., `UnboundedOperator.IsSelfAdjoint`) before the prompt template is locked.

**Phases with standard patterns (skip research-phase):**
- **Phase 1 (Rendering infrastructure):** All patterns are proven in the existing codebase. CSS counters are MDN-documented. The modal is a copy-paste of the blueprint modal with width and font changes. The API route is a copy-paste of `/api/blueprint`. No research needed; follow existing patterns exactly.
- **Phase 3 (Polish):** Each feature is a small incremental addition. `<details>` for collapsible proofs is standard HTML5. Cross-paper links reuse `openPaper()` from Phase 1. No new patterns or infrastructure involved.

## Confidence Assessment

| Area | Confidence | Notes |
|------|------------|-------|
| Stack | HIGH | All 6 additions are CDN resources or extractions from existing code; KaTeX auto-render is the official KaTeX extension; Latin Modern is stable (OFL license, v1.0.1); kmill/LeanTeX confirmed incompatible via version mismatch |
| Features | HIGH | Table stakes derived from academic paper conventions; differentiators derived from direct comparison with LeanBlueprint and doc-gen4; anti-features confirmed against project requirements; KaTeX theorem environment limitations confirmed via GitHub issues |
| Architecture | HIGH | All patterns derived from first-party source analysis (shell.js, routes.js, generate-blueprints.py, generate-narratives.py); DOMPurify ordering constraint confirmed via DOMPurify GitHub#673; individual KV key strategy mirrors working blueprint:<path> pattern |
| Pitfalls | HIGH | 14 pitfalls identified; critical pitfalls (DOMPurify, KaTeX commands, hallucination, notation) verified against official docs and confirmed research literature; KV 25 MiB limit from Cloudflare official docs; Worker bundle limit from Cloudflare official docs |

**Overall confidence:** HIGH

### Gaps to Address

- **Notation table completeness:** `scripts/lib/notation.json` needs drafting before generation begins. Compile from: Lean source `notation` declarations (grep), existing `LEAN_TO_LATEX` dict in generate-blueprints.py, and manual review of the most math-heavy files (SpectralTheorem, WightmanAxioms, FockSpace). Estimate 50-100 entries needed. This is a prerequisite for Phase 2 prompt finalization, not a Phase 3 concern.

- **Prompt structure validation (three-depth):** The expository / survey / full layering is specified in research but not prototyped. Risk: the expository layer may be too shallow for physicists or too dense for non-specialists. Run 3-5 pilot papers from diverse node types before locking the template.

- **Per-paper size empirical validation:** Research estimates 15-30KB per paper with LaTeX delimiters. Complex files (WightmanAxioms, SpectralTheorem) may generate 50-100KB. The KV strategy handles this (individual keys, no size concern until 25MB), but the 4096 token budget may need upward adjustment. Validate during pilot generation.

- **KaTeX auto-render performance at scale:** Not benchmarked with 50+ equations in a single modal container. Measure `performance.now()` before and after `renderMathInElement()` on the most equation-dense pilot paper. If > 200ms, implement `requestIdleCallback` batching before Phase 3 ships.

- **Latin Modern font visual compatibility with KaTeX math fonts:** KaTeX ships its own math fonts (Computer Modern-derived). Latin Modern Roman for prose plus KaTeX's math fonts should be visually cohesive (both are Computer Modern descendants), but this needs visual verification in a browser before Phase 1 is marked complete. A jarring mix of serif styles would undermine the academic paper appearance.

## Sources

### Primary (HIGH confidence)
- PhysProof `dashboard/src/html/shell.js` — blueprint/narrative rendering patterns, KaTeX integration, modal architecture, DOMPurify usage
- PhysProof `dashboard/src/api/routes.js` — API endpoint patterns, KV storage patterns
- PhysProof `scripts/generate-blueprints.py` — Lean-to-LaTeX conversion (70+ mappings), blueprint generation pipeline, content caching
- PhysProof `scripts/generate-narratives.py` — Claude CLI calling pattern, SHA-256 content hash caching, retry logic, token budget
- PhysProof `dashboard/src/styles/base.js` — existing .bp-* CSS classes for reuse in papers
- [KaTeX supported functions](https://katex.org/docs/supported.html) — confirmed no amsthm theorem environment support
- [KaTeX auto-render extension docs](https://katex.org/docs/autorender.html) — delimiter configuration, lazy loading, official approach
- [KaTeX GitHub#2038](https://github.com/KaTeX/KaTeX/issues/2038) — theorem environment explicitly out of scope, confirmed closed
- [KaTeX GitHub#1365](https://github.com/KaTeX/KaTeX/issues/1365) — boxed theorem request, CSS-only approach recommended
- [DOMPurify + KaTeX interaction GitHub#673](https://github.com/cure53/DOMPurify/issues/673) — sanitization ordering constraint confirmed
- [Cloudflare Workers KV limits](https://developers.cloudflare.com/kv/platform/limits/) — 25 MiB per-value limit, confirmed individual-key strategy
- [sugina-dev/latin-modern-web v1.0.1](https://github.com/sugina-dev/latin-modern-web) — font package stability and OFL license confirmed
- [CSS Counters MDN](https://developer.mozilla.org/en-US/docs/Web/CSS/Guides/Counter_styles/Using_counters) — counter-increment for theorem numbering
- [KaTeX VoiceOver accessibility issue#820](https://github.com/KaTeX/KaTeX/issues/820) — known MathML accessibility gap, confirmed limitation

### Secondary (MEDIUM confidence)
- [CSS theorem environments for web](https://sverona.dev/blog/mimicking-latex-theorem-environments-with-css/) — counter-increment pattern with QED placement
- [UCL theorem/proof CSS](https://www.homepages.ucl.ac.uk/~ucahjde/blog/thm-and-proof.html) — QED flex layout approach
- [LeanBlueprint (PatrickMassot)](https://github.com/PatrickMassot/leanblueprint) — prior art, competitive comparison
- [LeanArchitect: Automating Blueprint Generation](https://arxiv.org/abs/2601.22554) — 2026 paper on automated blueprint extraction, competitive landscape
- [AI hallucination rates 2025-2026](https://suprmind.ai/hub/ai-hallucination-rates-and-benchmarks/) — 34% higher confidence on incorrect math claims (MIT 2025)
- [LLMs and mathematical reasoning failures](https://arxiv.org/html/2502.11574v1) — peer-reviewed preprint on math hallucination patterns
- [Modal UX best practices](https://uxplanet.org/best-practices-for-modals-overlays-dialog-windows-c00c66cddd8c) — sticky nav, mobile constraints for long content

### Tertiary (LOW confidence)
- Per-paper generation time (~30-60s) and cost (~$0.05-0.15/paper) — extrapolated from narrative generator performance at 4x token budget; requires empirical validation during Phase 2 pilot

---
*Research completed: 2026-03-25*
*Ready for roadmap: yes*
