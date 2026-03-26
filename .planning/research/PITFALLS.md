# Domain Pitfalls: v4.0 AI-Generated Mathematical Papers

**Domain:** AI-generated PhD-level mathematical papers for a formal verification dashboard
**Researched:** 2026-03-25
**Overall confidence:** HIGH (verified via KaTeX docs, Cloudflare KV docs, existing dashboard source analysis, and LLM math research literature)

---

## Critical Pitfalls

Mistakes that cause rewrites, data loss, or visibly broken rendering for all users.

### Pitfall 1: DOMPurify Strips KaTeX Output

**What goes wrong:** The existing blueprint rendering pipeline runs HTML through `DOMPurify.sanitize(bpHtml)` before rendering KaTeX. DOMPurify strips `style` attributes and certain MathML elements by default. If papers are generated as pre-rendered KaTeX HTML, DOMPurify will destroy the math rendering. If papers contain raw LaTeX that gets rendered client-side, DOMPurify may strip the `data-tex` attributes or container elements before KaTeX processes them.

**Why it happens:** The existing blueprint pattern (shell.js line 3376) sanitizes first, then renders KaTeX. This works for blueprints because they use `data-tex` attributes on specific `.bp-math` elements. But longer papers with inline `$...$` delimiters or pre-rendered KaTeX HTML will break because DOMPurify strips the `style` attributes KaTeX depends on, and the MathML output KaTeX generates contains elements DOMPurify considers unsafe.

**Consequences:** Math renders as garbled HTML fragments, empty boxes, or disappears entirely. Every single paper is broken on first deploy. Users see an ugly wall of raw LaTeX source text.

**Prevention:**
1. Store papers with LaTeX delimiters intact (not pre-rendered), sanitize first, then render KaTeX client-side -- matching the existing blueprint pattern but extended for full-document math.
2. If pre-rendering is needed for performance, configure DOMPurify with `USE_PROFILES: { html: true, mathMl: true }` and a `uponSanitizeAttribute` hook that preserves `style` only inside `.katex` containers.
3. Test with the most complex paper (likely SpectralTheorem or WightmanAxioms) as the canary, not a simple one.

**Detection:** Any paper where equations show as raw `\frac{...}{...}` text instead of rendered math.

**Phase mapping:** Must be resolved in the paper rendering phase, before any content is visible.

---

### Pitfall 2: LaTeX Commands That KaTeX Does Not Support

**What goes wrong:** Claude Opus generates LaTeX using commands that work in standard LaTeX but fail silently or throw errors in KaTeX. The most dangerous: `\begin{align}` (use `\begin{aligned}` inside `$$`), `\label{}`/`\eqref{}` (no equation referencing), `\DeclareMathOperator`, `\newcommand` definitions, `\text{...}` with nested math, `\oiint`/`\oiiint`, `\cancelto`, `\wideparen`, `\includegraphics`, and any TikZ/PGF commands.

**Why it happens:** Claude's training data is overwhelmingly standard LaTeX, not KaTeX. When asked to write PhD-level mathematical exposition, Claude defaults to full LaTeX conventions: `\begin{equation}`, `\label{eq:spectral}`, `\ref{eq:spectral}`, `\newcommand{\Hilb}{\mathcal{H}}`. These are natural for a mathematician but KaTeX rejects or silently drops them.

**Consequences:** With `throwOnError: false` (current setting in shell.js), broken commands render as red error text or raw LaTeX strings. With `throwOnError: true`, the entire equation block fails. Either way, the paper looks broken. Since there are 88+ nodes, each producing 5-30 equations, this affects hundreds of equations across the entire corpus.

**Prevention:**
1. Include an explicit "KaTeX-compatible LaTeX subset" instruction in the paper generation prompt. Specifically ban: `align` (use `aligned`), `equation` (use `$$`), `\label`/`\ref`/`\eqref`, `\newcommand`, `\DeclareMathOperator`, TikZ.
2. Provide Claude with a KaTeX macro preamble defining project-wide shortcuts: `\Hilb`, `\braket`, `\norm`, `\abs`, `\R`, `\C`, `\N`, `\Z`, `\inner`, `\op` -- and instruct it to use these.
3. Build a post-generation validation step that parses each paper's LaTeX blocks through `katex.renderToString()` in Node.js, catching errors before storage. Flag any paper with render failures for manual review.
4. Use KaTeX's `macros` option to define custom commands at render time, reducing prompt complexity.

**Detection:** Run `katex.renderToString(tex, { throwOnError: true })` on every math block during paper generation. Any thrown `ParseError` is a blocked paper.

**Phase mapping:** Validation pipeline phase (part of `make papers`).

---

### Pitfall 3: Hallucinated Proofs in "Sorry" Sections

**What goes wrong:** For nodes where the Lean proof is `sorry` (116 out of 514 declarations), Claude must write exposition about an UNPROVED statement. Instead of honestly saying "this remains open," Claude fabricates a convincing-sounding proof sketch that is mathematically wrong. This is the AI math paper equivalent of PhysProof's cardinal sin: faking a proof.

**Why it happens:** LLMs hallucinate more confidently on mathematical content than on factual claims (MIT 2025: 34% more likely to use confident language when generating incorrect information). When Claude sees a theorem statement with `sorry`, it "knows" what the proof "should" look like from training data on similar theorems, and generates a plausible-sounding but potentially wrong argument. The danger is amplified because the Lean source provides the STATEMENT (which is correct) but not the PROOF (which is unknown).

**Consequences:** A reader trusts a proof sketch in a paper associated with a formally verified project, attempts to formalize it, and discovers it's nonsense. This destroys credibility -- the entire project's value proposition is mathematical honesty. Worse: a reader might cite the paper's proof sketch as if it were verified.

**Prevention:**
1. The paper generation prompt MUST distinguish between three categories:
   - **Proved in Lean** (status: done) -- can state "formally verified" and describe the proof approach.
   - **Statement only** (status: open with sorry) -- MUST say "statement formalized, proof open" and may only discuss known proof strategies from the literature, clearly attributed.
   - **Placeholder** (sorry'd type/definition) -- MUST say "definition placeholder, not yet formalized."
2. Pass the sorry-db status for each node into the prompt so Claude knows which theorems are proved and which are not.
3. Include a visible badge/banner at the top of each paper: "Verified: 12/15 theorems" with color-coded theorem environments (green border = proved, amber border = open).
4. Post-generation: grep each paper for phrases like "we have shown," "this proves," "QED" and cross-reference against the sorry-db. Any "proved" claim for a sorry'd theorem is a generation failure.

**Detection:** Automated: compare claimed-proved set in paper text against sorry-db `done` set. Manual: spot-check papers for nodes with many open sorrys.

**Phase mapping:** Paper generation prompt design AND post-generation validation.

---

### Pitfall 4: Notation Inconsistency Across 88+ Papers

**What goes wrong:** Each paper is generated independently (one Claude API call per node). Paper A uses `\mathcal{H}` for Hilbert spaces, Paper B uses `H`, Paper C uses `\mathbb{H}`. Paper A writes inner products as `\langle \phi, \psi \rangle`, Paper B writes `\langle \phi | \psi \rangle`, Paper C writes `(\phi, \psi)`. The spectral measure is `E`, `P`, `\Pi`, or `\mu` depending on which paper you read. A user clicking through related nodes encounters jarring notation changes.

**Why it happens:** LLMs generate contextually appropriate notation but do not maintain cross-document state. The Lean source itself uses Mathlib conventions (`inner` is linear in the first argument) but the papers must use physics conventions for readability. Without explicit coordination, each paper picks whatever notation Claude's training data associates most strongly with that subtopic.

**Consequences:** The paper collection feels incoherent -- like 88 papers written by 88 different authors. Cross-references between papers become confusing. Readers familiar with one paper's notation are confused by another's.

**Prevention:**
1. Create a **notation table** (a single markdown/JSON file) that defines canonical notation for every recurring symbol:
   - `\mathcal{H}` for Hilbert spaces (never `H` or `\mathbb{H}`)
   - `\langle \cdot, \cdot \rangle` for inner products (linear in second argument, per Mathlib)
   - `\sigma(T)` for spectrum, `\rho(T)` for resolvent set
   - `E_\lambda` or `E(\cdot)` for spectral measures
   - `\hat{T}` for Fourier transform
   - Specific names: Yang-Mills (hyphenated), Wightman (capital W), Poincare (with accent in text, without in commands)
2. Include this notation table in EVERY paper generation prompt as a hard constraint.
3. Post-generation: regex-scan for common notation violations (e.g., bare `H` used as Hilbert space outside `\mathcal{}`).

**Detection:** Grep all generated papers for the top 10 notation patterns. Any paper using a non-canonical variant is flagged.

**Phase mapping:** Notation table must be created BEFORE paper generation begins. Enforced in prompt and validation.

---

## Moderate Pitfalls

Issues that degrade quality or cause significant rework but don't break the entire feature.

### Pitfall 5: KV Storage Bloat and 25 MiB Limit

**What goes wrong:** Each mathematical paper, fully rendered with KaTeX HTML, theorem environments, bibliographies, and code snippets, could be 50-200 KB per paper. With 88+ nodes, the total corpus is 4-18 MB. If stored as a single KV value (like `sessions` or `events`), it approaches or hits the 25 MiB per-key limit. If stored as individual keys (`paper:node_id`), 88+ KV reads for the initial state load would be slow and expensive.

**Why it happens:** The existing pattern stores aggregated data in single KV keys (`current-state`, `sessions`, `events`). Naively following this pattern puts all papers in one key. But papers are much larger than sorry-db entries or session summaries.

**Consequences:** If single-key: silent data truncation or write failures when the corpus grows. If individual-key: the `/api/state` endpoint (which pre-fetches everything) becomes slow, or papers require separate fetch calls that add latency.

**Prevention:**
1. Store papers as individual KV keys: `paper:{node_id}` (following the existing `blueprint:{path}` and `report:{id}` patterns from routes.js). This is already the proven pattern in the codebase.
2. Store a lightweight paper index as a separate key: `paper-index` containing just `{node_id, title, word_count, theorem_count, proved_count, generated_at}` for each paper. This index loads with the initial state; full papers load on demand.
3. Do NOT include paper content in the `/api/state` response. Papers are fetched via `/api/paper?id={node_id}` only when a user clicks.
4. Set a per-paper size budget: target < 100 KB per paper (pre-KaTeX rendering). If a paper exceeds this, it needs trimming or splitting.

**Detection:** Monitor `paper-index` key size and individual paper sizes during `make papers`. Alert if any paper exceeds 150 KB.

**Phase mapping:** API endpoint design phase.

---

### Pitfall 6: Modal UX Failure for Long Mathematical Documents

**What goes wrong:** Mathematical papers are 2,000-8,000 words with complex formatting. The existing modal pattern (used for blueprints, journals, narratives) works for short content (< 500 words). For a full paper with table of contents, 15+ theorem environments, bibliography, and interleaved code blocks, the modal becomes an awkward scrolling tunnel. On mobile (< 600px), nested scrolling inside a modal over a page is a UX disaster. Users can't bookmark, can't share a direct link to a specific paper, and lose their scroll position when they close the modal.

**Why it happens:** The existing modal pattern is proven and fast to implement. Reusing it for papers seems like the path of least resistance. But modals are designed for "quick peek" interactions, not "read a 15-page paper" interactions.

**Consequences:** Users on mobile cannot comfortably read papers. Users cannot share/bookmark specific papers. Long papers feel claustrophobic in a modal. Scroll position is lost. The reading experience is markedly worse than a dedicated page.

**Prevention:**
1. For the MVP, use the existing modal pattern (wide, max-width ~800px for readability) with these enhancements:
   - Sticky header with paper title and close button
   - Sticky table of contents sidebar (desktop) or collapsible TOC (mobile)
   - `body.style.overflow = 'hidden'` when modal opens (already partially implemented)
   - Close button at BOTH top and bottom for long papers
   - `history.pushState` to add `#paper/{node_id}` to the URL, enabling back-button close and deep linking
2. For v4.1 or later, consider a full-page paper view (a `/paper/{node_id}` route) that replaces the modal for papers specifically. This can be a progressive enhancement.
3. On mobile (< 600px), the modal should take 100% of the viewport (no margin) to maximize reading area.

**Detection:** Test with the longest generated paper on a 375px viewport. If reading requires horizontal scroll or the close button is unreachable, the UX has failed.

**Phase mapping:** Paper modal rendering phase.

---

### Pitfall 7: Formal-to-Informal Translation Errors

**What goes wrong:** Claude reads Lean4 source code (`UnboundedOperator.IsSelfAdjoint`) and generates mathematical exposition. But the mapping from Lean types to standard mathematics is non-trivial:
- Lean's `inner` is linear in the FIRST argument; physics convention is linear in the SECOND. If Claude doesn't know this, every inner product equation is transposed.
- Lean uses `Submodule ℂ H` where mathematics uses "dense subspace." Claude might describe "a submodule" instead of "a dense domain."
- Lean's `sorry` in a definition body means the DEFINITION itself is a placeholder, not just an unproved theorem. If Claude doesn't distinguish these, it will write exposition about a definition that doesn't actually exist yet.
- Mathlib's `IsSelfAdjoint` might have a different scope than the physics concept (e.g., Mathlib might require boundedness where physics doesn't).

**Why it happens:** The Lean source is the primary input to paper generation. Claude can read Lean4 syntax, but subtleties of Mathlib conventions, universe polymorphism, and domain management create a gap between what the code says and what the mathematics means. The docstrings help, but not every definition has comprehensive documentation.

**Consequences:** Papers contain mathematically misleading statements. A physicist reading "the inner product $\langle \phi, \psi \rangle$ is linear in $\phi$" will be confused (physics convention: linear in $\psi$). A mathematician reading about "a submodule of $\mathcal{H}$" won't understand it means a dense domain.

**Prevention:**
1. Include the node's `@dashboard` metadata (desc, relevance, ref, links) and docstring in the generation prompt, not just raw Lean source. These contain the physics interpretation.
2. Include a "Lean-to-Math Translation Guide" section in the prompt:
   - `inner x y` is `\langle x, y \rangle`, linear in `y` (second argument) per physics convention
   - `Submodule ℂ H` with `.IsDense` = "dense subspace of $\mathcal{H}$" = "domain"
   - `sorry` in `theorem` = "statement formalized, proof open"
   - `sorry` in `def` = "definition is a placeholder"
   - `noncomputable` = uses classical logic / choice, not algorithmically constructible
3. Post-generation: spot-check papers for specific translation markers. Any paper that says "linear in the first argument" for inner products is wrong.

**Detection:** Grep for "linear in the first" or "linear in $\\phi$" in generated papers.

**Phase mapping:** Prompt engineering phase.

---

### Pitfall 8: KaTeX Rendering Performance with Many Equations

**What goes wrong:** A single paper might contain 30-80 math expressions (inline and display). KaTeX renders each one by walking the DOM, finding elements with `data-tex` attributes, and calling `katex.render()`. For a paper with 80 equations, this is 80 synchronous renders. On a low-end mobile device, this can take 500-2000ms, causing visible layout shifts as equations pop in one by one.

**Why it happens:** The existing blueprint rendering (shell.js `renderBlueprintMath`) iterates over `.bp-math` and `.bp-math-block` elements synchronously. This works for blueprints (5-10 equations). It will stutter for papers (30-80 equations).

**Consequences:** Paper modal opens with visible "equation flicker" as KaTeX renders progressively. On slow connections, KaTeX JS (347 KB) may not be loaded yet, causing a waterfall: modal opens -> KaTeX loads -> equations render. Mobile users see a 1-3 second delay where equations are raw LaTeX or placeholders.

**Prevention:**
1. Pre-render KaTeX server-side during `make papers` using `katex.renderToString()` in Node.js. Store the pre-rendered HTML in KV. This eliminates all client-side rendering cost.
2. If client-side rendering is preferred (for smaller KV storage), batch renders using `requestIdleCallback` or `requestAnimationFrame` to avoid blocking the main thread.
3. Lazy-load KaTeX JS: it's already loaded as a deferred script from CDN (shell.js line 34 loads CSS, line 3380 loads JS on first blueprint open). Ensure the paper modal shows a proper loading skeleton while KaTeX loads, not a flash of raw LaTeX.
4. Consider pre-loading KaTeX JS when the user hovers over a node (anticipatory loading), not waiting for the paper click.

**Detection:** Measure `performance.now()` before and after `renderBlueprintMath()`. If > 200ms, the rendering path needs optimization.

**Phase mapping:** Paper rendering phase. Decision between server-side and client-side rendering should be made early.

---

### Pitfall 9: Hallucinated or Fabricated Citations

**What goes wrong:** Claude generates a bibliography section with references like "Reed & Simon, Methods of Modern Mathematical Physics, Vol. I, Theorem VIII.7" -- which is real. But it also generates "Glimm & Jaffe, Quantum Physics, Theorem 14.3.2" -- where the theorem number is fabricated, or the theorem exists but says something different. For obscure references, Claude may invent entirely fictional papers: "Bratteli & Robinson, Operator Algebras and Quantum Statistical Mechanics, Proposition 5.2.14 (1979)" where that specific proposition doesn't exist.

**Why it happens:** LLMs have trained on citation patterns but not on the exact contents of every theorem in every textbook. Claude can name the right book for a topic but fabricates specific theorem/section numbers because it never memorized the table of contents. For cutting-edge topics (constructor theory, quantum Darwinism), there are fewer standard references, increasing hallucination risk.

**Consequences:** Readers follow a citation, can't find the referenced theorem, and lose trust in the entire paper. Worse: a citation might point to a real theorem that says something different from what the paper claims, creating a provably false attribution.

**Prevention:**
1. Use the `@dashboard` metadata's `links[]` and `ref` fields as the ONLY allowed citation sources. Each node already has curated references (651 links across the project). The paper generation prompt should include these and instruct Claude: "ONLY cite references from the provided list. Do not add additional references."
2. Strip specific theorem numbers from citations unless they come from the `@dashboard` metadata. "See Reed & Simon Vol. I, Ch. VIII" is safe. "See Reed & Simon Vol. I, Theorem VIII.7" is risky unless the metadata provides that exact number.
3. Add a `[References]` section at the bottom of each paper that ONLY contains links from the node's `@dashboard` links array, formatted as a bibliography. Do not allow Claude to add others.

**Detection:** Extract all citations from generated papers. Cross-reference against the node's `links[]` array. Any citation not in the source data is flagged.

**Phase mapping:** Prompt engineering + validation pipeline.

---

## Minor Pitfalls

Issues that cause polish problems or create technical debt.

### Pitfall 10: Markdown-LaTeX Delimiter Conflicts

**What goes wrong:** LaTeX uses `_` for subscripts, `*` for convolution, `{` and `}` for grouping, and `\\` for line breaks. Markdown uses `_` for italics, `*` for bold/italic, and `\\` for escape. If papers are stored as Markdown with embedded LaTeX, a Markdown renderer will mangle the LaTeX before KaTeX ever sees it. For example, `$x_1 + x_2$` becomes `$x<em>1 + x</em>2$` if the Markdown parser processes `_..._` as emphasis.

**Why it happens:** The existing dashboard uses a custom `renderMd()` function (shell.js) for journal and session content. If papers are routed through this same renderer, Markdown processing will corrupt LaTeX delimiters.

**Consequences:** Subscripts and superscripts break. Matrices with `\\` line breaks become single lines. Greek letters in `\alpha_{ij}` get mangled.

**Prevention:**
1. Papers should be stored as HTML (not Markdown) with LaTeX math in `data-tex` attributes on designated elements -- exactly like the existing blueprint pattern. This bypasses the Markdown renderer entirely.
2. If Markdown storage is preferred, use fenced code blocks for display math and a custom inline delimiter (e.g., `<span class="math" data-tex="...">`) that the Markdown parser won't touch.
3. NEVER run paper content through the existing `renderMd()` function. Papers need their own rendering path.

**Detection:** Any paper containing `<em>` tags inside math expressions has been corrupted by Markdown processing.

**Phase mapping:** Storage format design (early decision).

---

### Pitfall 11: Accessibility Gap for Mathematical Content

**What goes wrong:** KaTeX generates visual HTML that screen readers cannot interpret. A sighted user sees `E = mc^2`; a screen reader announces meaningless span elements or just "E mc 2." The existing dashboard has WAI-ARIA labels, focus trapping, and keyboard navigation -- adding inaccessible math content would be a regression.

**Why it happens:** KaTeX produces MathML alongside its HTML output, but there is a known issue (KaTeX GitHub #820) where VoiceOver cannot read KaTeX's hidden MathML. MathJax has better accessibility support through its `a11y/explorer` component, but switching rendering libraries is a large change. The dashboard already loads KaTeX CSS (shell.js line 34) and uses KaTeX for blueprints, so switching is impractical.

**Consequences:** Visually impaired users cannot access mathematical content. This is particularly problematic for an academic/research audience where accessibility matters. Potential legal liability in some jurisdictions.

**Prevention:**
1. Generate `aria-label` attributes on each math container with a plain-text reading of the equation. For example: `<span class="math" data-tex="\int_0^\infty f(x) dx" aria-label="integral from 0 to infinity of f of x dx">`. Claude can generate these alongside the LaTeX.
2. Use KaTeX's `output: "mathml"` option in addition to `output: "html"`, which generates MathML that some screen readers can process.
3. Add a "Copy LaTeX" button on each paper so screen reader users can copy the LaTeX source and paste it into their own renderer.
4. Accept this as a known limitation and document it. Full math accessibility is an unsolved problem in 2026; KaTeX's support is better than nothing but not equal to MathJax's.

**Detection:** Run the paper modal through a screen reader (VoiceOver, NVDA). If equations are announced as gibberish, the accessibility layer needs work.

**Phase mapping:** Paper rendering phase (can be a progressive enhancement after initial launch).

---

### Pitfall 12: Mobile Rendering of Complex Display Math

**What goes wrong:** Display equations (matrices, aligned environments, long fractions) overflow on narrow viewports. A 4x4 matrix rendered at full size exceeds 375px width. Long equations like the Yang-Mills action or Wightman axioms with multiple terms wrap awkwardly or cause horizontal scrolling inside the modal.

**Why it happens:** KaTeX renders equations at a fixed font size. The existing dashboard uses `font-size: 12px` for blueprint math (shell.js line 106). At this size, a complex equation can be 500-800px wide, but a phone viewport is 375px with padding.

**Consequences:** Equations are cut off or cause horizontal scroll inside the modal. Users on mobile (a significant portion of dashboard viewers based on the analytics API) cannot read the most important content.

**Prevention:**
1. Wrap display math containers in `overflow-x: auto` with a subtle scroll indicator (fade at right edge).
2. Use KaTeX's `displayMode: true` which allows natural line-breaking for display math.
3. For extremely wide equations, generate multiple equivalent forms in the paper: a compact form for mobile and an expanded form for desktop, selected via CSS `@media` queries or a toggle.
4. Set `max-width: 100%` on `.katex-display` elements and `font-size: min(12px, 3.2vw)` for mobile viewports.
5. Test every paper's widest equation against a 375px constraint during generation.

**Detection:** During paper generation, render each display-mode equation and check if its width exceeds 340px (375px minus padding). Flag wide equations.

**Phase mapping:** Paper CSS/styling phase.

---

### Pitfall 13: Stale Papers After Proof Progress

**What goes wrong:** A paper is generated when `spectral_theorem_forward` has 5 open sorrys. Two sessions later, 3 of those sorrys are proved. The paper still says "5 open problems remain" and shows amber badges on theorems that are now green. The paper becomes stale immediately -- and with 102+ sessions running, the sorry-db changes constantly.

**Why it happens:** Papers are expensive to generate (API cost, time). Running `make papers` for all 88 nodes after every session is impractical. But sorry status changes are frequent (5-10 per session).

**Consequences:** Papers show outdated status badges. A reader sees "open problem" for something that was proved last week. The dashboard graph shows green (done) but the paper says amber (open). Inconsistency erodes trust.

**Prevention:**
1. Separate the paper TEXT (which is expensive to regenerate) from the paper STATUS METADATA (which is cheap to update). Store status as a live overlay, not embedded in the paper HTML.
2. At render time, the paper modal reads the current sorry-db status for each theorem in the paper and applies CSS classes dynamically: `.theorem-proved { border-left-color: var(--green) }` vs `.theorem-open { border-left-color: var(--amber) }`.
3. The paper's "Verified: X/Y theorems" banner is computed client-side from sorry-db, not baked into the paper HTML.
4. Run `make papers` incrementally: only regenerate papers for nodes whose sorry status changed since the last generation. Track `last_paper_generated` timestamp per node.

**Detection:** Compare sorry-db `done` count for each node against the paper's claimed `proved_count`. Mismatch = stale paper.

**Phase mapping:** Paper storage design (status overlay pattern) + `make papers` incremental regeneration.

---

### Pitfall 14: Worker Bundle Size Limit

**What goes wrong:** Cloudflare Workers have a 10 MB compressed script size limit (free plan) or 25 MB (paid). The current dashboard is 6,314 LOC bundled into a single Worker. Adding 88+ papers as inline content or heavy rendering templates could push the bundle toward the limit. More subtly: adding KaTeX as a server-side dependency (for pre-rendering) would add 347 KB+ to the Worker bundle.

**Why it happens:** The dashboard is a single Cloudflare Worker that serves everything. If paper generation logic, rendering templates, or pre-rendered content are included in the Worker itself (rather than KV), bundle size grows.

**Consequences:** Deploy fails with "script size exceeded" error. Or worse: deploy succeeds but Worker startup time increases, causing cold-start latency spikes.

**Prevention:**
1. Paper content lives in KV, never in the Worker bundle. This is already the pattern for blueprints, sessions, and reports.
2. KaTeX rendering should be either client-side (no Worker impact) or done during `make papers` in Node.js (not in the Worker).
3. Paper-related code in the Worker should be minimal: one API route handler (~30 lines) and one modal template (~50 lines of HTML/CSS).
4. Monitor bundle size in the deploy pipeline: `wc -c dist/index.js` after esbuild.

**Detection:** `esbuild` output showing bundle > 5 MB is a warning. > 8 MB is critical.

**Phase mapping:** API endpoint design.

---

## Phase-Specific Warnings

| Phase Topic | Likely Pitfall | Mitigation |
|-------------|---------------|------------|
| Prompt engineering for `make papers` | Pitfall 2 (KaTeX commands), Pitfall 3 (hallucinated proofs), Pitfall 4 (notation), Pitfall 7 (translation), Pitfall 9 (citations) | Notation table + KaTeX subset guide + sorry-db status in prompt + restricted citation sources |
| Paper storage and API | Pitfall 5 (KV bloat), Pitfall 10 (Markdown conflicts), Pitfall 13 (stale status), Pitfall 14 (bundle size) | Individual KV keys + HTML storage + status overlay + KV-only content |
| Paper rendering and modal | Pitfall 1 (DOMPurify), Pitfall 6 (modal UX), Pitfall 8 (KaTeX performance), Pitfall 12 (mobile math) | Sanitize-then-render pattern + sticky nav + server-side pre-render option + overflow handling |
| Validation pipeline | Pitfall 2 (unsupported commands), Pitfall 3 (proof claims), Pitfall 4 (notation), Pitfall 9 (citations) | Node.js KaTeX validation + sorry-db cross-check + notation grep + citation cross-reference |
| Accessibility and polish | Pitfall 11 (screen readers), Pitfall 12 (mobile) | aria-labels on math + MathML output + mobile-first equation sizing |

---

## Sources

- [KaTeX Supported Functions](https://katex.org/docs/supported.html) -- HIGH confidence (official docs)
- [KaTeX Unsupported Features Wiki](https://github.com/KaTeX/KaTeX/wiki/Things-that-KaTeX-does-not-(yet)-support) -- HIGH confidence (official GitHub)
- [KaTeX Common Issues](https://katex.org/docs/issues) -- HIGH confidence (official docs)
- [Cloudflare Workers KV Limits](https://developers.cloudflare.com/kv/platform/limits/) -- HIGH confidence (official docs, 25 MiB per value)
- [DOMPurify + KaTeX conflict](https://github.com/cure53/DOMPurify/issues/673) -- HIGH confidence (official GitHub issue)
- [KaTeX VoiceOver accessibility issue #820](https://github.com/KaTeX/KaTeX/issues/820) -- HIGH confidence (official GitHub issue)
- [AI hallucination rates 2025-2026](https://suprmind.ai/hub/ai-hallucination-rates-and-benchmarks/) -- MEDIUM confidence (aggregated research)
- [LLMs and mathematical reasoning failures](https://arxiv.org/html/2502.11574v1) -- MEDIUM confidence (peer-reviewed preprint)
- [Challenges writing math for web with KaTeX](https://www.evelynlearning.com/challenges-in-writing-math-for-the-web-using-latex-and-katex/) -- MEDIUM confidence (practitioner report)
- [Modal UX best practices](https://uxplanet.org/best-practices-for-modals-overlays-dialog-windows-c00c66cddd8c) -- MEDIUM confidence (UX industry standard)
- [MathML accessibility gap analysis](https://w3c.github.io/mathml-docs/gap-analysis/) -- HIGH confidence (W3C working group)
- [MathJax accessibility features](https://docs.mathjax.org/en/latest/basic/accessibility.html) -- HIGH confidence (official docs)
- Existing PhysProof dashboard source code analysis (shell.js, routes.js, components.js) -- HIGH confidence (direct codebase inspection)
