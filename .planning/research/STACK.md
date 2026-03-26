# Technology Stack: Mathematical Paper Rendering

**Project:** PhysProof Dashboard v4.0 — AI-Generated Mathematical Papers
**Researched:** 2026-03-25
**Mode:** Ecosystem (stack additions to existing Cloudflare Worker dashboard)

## Existing Stack (DO NOT CHANGE)

Already validated and deployed. Papers build on top of this.

| Technology | Version | Purpose |
|------------|---------|---------|
| Cloudflare Worker | - | Single-file server, all views inline |
| Cloudflare KV | - | Content storage (sorry-db, narratives, blueprints) |
| KaTeX | 0.16.21 (CDN) | Math rendering in blueprints |
| esbuild | - | ES module bundling |
| Vanilla JS (ES5 browser) | - | Client-side rendering |
| JetBrains Mono | v21 | Dashboard body font (self-hosted woff2) |
| DOMPurify | CDN | HTML sanitization |

## Recommended Additions

### 1. KaTeX Auto-Render Extension

| Technology | Version | Purpose | Why |
|------------|---------|---------|-----|
| KaTeX auto-render | 0.16.21 (match existing) | Parse `$...$` and `$$...$$` in paper HTML | Papers use prose with inline/display math. The existing blueprint approach (explicit `data-tex` spans) works for structured output but is too rigid for flowing mathematical exposition. Auto-render lets the AI write natural LaTeX-in-HTML. |

**CDN URL:** `https://cdn.jsdelivr.net/npm/katex@0.16.21/dist/contrib/auto-render.min.js`

**Confidence:** HIGH -- KaTeX auto-render is the official extension, version matches what is already loaded for blueprints.

**Integration:** Load lazily alongside existing KaTeX JS (which is already lazy-loaded in `openBlueprint()`). After paper HTML is injected into the modal, call:
```javascript
renderMathInElement(container, {
  delimiters: [
    {left: '$$', right: '$$', display: true},
    {left: '$', right: '$', display: false},
    {left: '\\[', right: '\\]', display: true},
    {left: '\\(', right: '\\)', display: false}
  ],
  throwOnError: false
});
```

**Note on version:** The latest KaTeX is v0.16.42 as of March 2026. However, the dashboard already pins v0.16.21 for the CSS and JS. Upgrading is optional and low-risk (patch releases only), but staying on 0.16.21 avoids CDN cache mismatches between the CSS (loaded in `<head>`) and the JS (lazy-loaded). Recommendation: **stay on 0.16.21** for consistency. Upgrade in a separate maintenance pass if needed.

### 2. Latin Modern Roman Web Font (for paper body text)

| Technology | Version | Purpose | Why |
|------------|---------|---------|-----|
| Latin Modern Roman | 1.0.1 (CDN) | Serif font for paper prose | Papers should look like academic publications, not code dashboards. Latin Modern is the direct web descendant of Computer Modern (Knuth's TeX font) -- readers instantly recognize the "academic paper" feel. JetBrains Mono stays for code/dashboard; Latin Modern is scoped exclusively to paper modals. |

**CDN URL:** `https://cdn.jsdelivr.net/gh/sugina-dev/latin-modern-web@1.0.1/style/latinmodern-roman.css`

**Confidence:** MEDIUM -- The `sugina-dev/latin-modern-web` package is stable (1.0.1, OFL license). The font files are woff/woff2 served from jsDelivr. Alternative: self-host the woff2 files like JetBrains Mono -- this adds ~200KB to the Worker bundle but eliminates an external dependency. Recommendation: **start with CDN, self-host later if needed**.

**Integration:** Add a `<link>` tag in the shell HTML (deferred loading), scope via CSS:
```css
.paper-body {
  font-family: 'Latin Modern Roman', 'CMU Serif', Georgia, 'Times New Roman', serif;
}
```

### 3. CSS Theorem/Proof Environments (custom, no library)

| Technology | Version | Purpose | Why |
|------------|---------|---------|-----|
| Custom CSS (amsthm-style) | N/A | Theorem, Definition, Lemma, Proof, Remark environments | KaTeX does NOT support `\begin{theorem}...\end{theorem}` -- this is explicitly outside KaTeX scope (confirmed: KaTeX #2038, KaTeX #1365). No external library needed. CSS `::before` pseudo-elements + CSS counters provide auto-numbered, properly-styled environments. This is the standard approach used by academic blogs, Pandoc HTML output, and math department sites. |

**Confidence:** HIGH -- Pure CSS, no dependencies, follows well-established patterns (MDN CSS counters, amsthm conventions).

**Implementation:** New CSS module `dashboard/src/styles/paper.js` exporting `PAPER_CSS`. Environments:

| Environment | Style | Font | Label Format |
|-------------|-------|------|-------------|
| Theorem | Italic body, bold label | Latin Modern Italic | **Theorem 1.** |
| Lemma | Italic body, bold label | Latin Modern Italic | **Lemma 2.** |
| Proposition | Italic body, bold label | Latin Modern Italic | **Proposition 3.** |
| Corollary | Italic body, bold label | Latin Modern Italic | **Corollary 4.** |
| Definition | Roman body, bold label | Latin Modern Roman | **Definition 5.** |
| Example | Roman body, bold label | Latin Modern Roman | **Example 6.** |
| Remark | Roman body, italic label | Latin Modern Roman | *Remark 7.* |
| Proof | Roman body, italic label, QED | Latin Modern Roman | *Proof.* ... blacksquare |

Numbering uses a single CSS counter `theorem` scoped to each paper, incremented by all theorem-like environments (matching standard amsthm convention: Theorem 1, Definition 2, Lemma 3 -- not separate counters per type).

**CSS counter pattern:**
```css
.paper-body { counter-reset: theorem; }
.thm-like { counter-increment: theorem; }
.thm-like::before { content: "Theorem " counter(theorem) ". "; font-weight: bold; }
```

### 4. Lean-to-LaTeX Conversion (extend existing)

| Technology | Version | Purpose | Why |
|------------|---------|---------|-----|
| Extended `lean_to_latex()` from generate-blueprints.py | N/A | Convert Lean type signatures to KaTeX-renderable LaTeX | PhysProof already has a comprehensive `LEAN_TO_LATEX` mapping (70+ Unicode-to-LaTeX entries) and `lean_to_latex()` / `render_lean_sig_as_latex()` functions. These should be extracted into a shared module and reused by the paper generator. No external library needed. |

**Confidence:** HIGH -- Already working in production for blueprints. The existing mapping covers Greek, quantifiers, set operations, Fraktur, subscripts, superscripts, and common Lean type names.

**What NOT to use:** `kmill/LeanTeX` -- this is a Lean 4 metaprogramming library that runs inside Lean to pretty-print kernel expressions. It requires the Lean toolchain, only builds on Lean 4.21.0 (PhysProof uses 4.29.0-rc6), and its purpose is different (interactive Lean development, not web rendering). The regex-based approach already in `generate-blueprints.py` is correct for this use case: we are converting source text (Unicode strings), not kernel terms.

**Enhancements needed:**
- Extract `LEAN_TO_LATEX` dict and `lean_to_latex()` into `scripts/lib/lean_latex.py` (shared between blueprint and paper generators)
- Add missing mappings discovered during paper generation (e.g., direct sum, isomorphism variants)
- Add a `lean_sig_to_display_latex()` variant that produces cleaner display-mode output (strip parameter parentheses, use `\text{}` for English words in types)

### 5. Paper Generation Script

| Technology | Version | Purpose | Why |
|------------|---------|---------|-----|
| Python script (`scripts/generate-papers.py`) | N/A | AI paper generation pipeline | Follows the exact pattern of `generate-narratives.py`: reads .sorry-db + .references-db + Lean source, calls Claude via CLI, caches in `.papers-db`, pushes to KV via `push-dashboard.sh`. |

**AI Model:** Claude Opus (same as narratives -- `claude -p --model opus`)

**Prompt Architecture (three-layer):**

The system prompt instructs Claude to produce a structured mathematical paper with three depth levels, matching the project requirement of "physics intuition -> theorem statements -> full proofs":

1. **Introduction and Motivation** (accessible) -- What is this formalization about? Why does it matter for physics? One paragraph a physics grad student can follow.

2. **Mathematical Framework** (survey-level) -- Formal definitions with LaTeX, theorem statements with proof sketches, connections between definitions. Uses `<div class="definition">`, `<div class="theorem">`, `<div class="proof">` HTML wrappers. Inline math via `$...$`, display math via `$$...$$`.

3. **Formalization Status** (technical) -- What is proved in Lean (with the actual type signature rendered as LaTeX), what remains sorry'd (with difficulty and strategy), and how this connects to the broader Yang-Mills / It from Bit goals.

**Token budget:** 4096 max tokens (vs. 1024 for narratives). Papers are 4-8x longer than narrative paragraphs.

**Caching:** SHA-256 hash of (Lean source content + sorry-db entries for file + references for file) -- regenerate only when inputs change.

**Confidence:** HIGH -- Direct extension of the working `generate-narratives.py` pattern.

### 6. Paper API Endpoint and KV Storage

| Technology | Version | Purpose | Why |
|------------|---------|---------|-----|
| `/api/paper` route in Worker | N/A | Serve paper HTML from KV | Exact same pattern as `/api/blueprint`: `env.PHYSPROOF.get("paper:" + filePath)` returns pre-rendered HTML. No new infrastructure. |

**KV key format:** `paper:<lean-file-path>` (e.g., `paper:PhysProof/Analysis/UnboundedOperator/Adjoint.lean`)

**Confidence:** HIGH -- Copy of existing blueprint endpoint pattern.

## Alternatives Considered

| Category | Recommended | Alternative | Why Not |
|----------|-------------|-------------|---------|
| Math rendering | KaTeX (existing) + auto-render | MathJax 3 | Already loading KaTeX; adding MathJax doubles math engine weight (~300KB). KaTeX is faster and sufficient for all needed LaTeX. |
| Theorem environments | Custom CSS | pandoc-amsthm | pandoc-amsthm is a Pandoc filter -- requires Pandoc in the build pipeline. We generate HTML directly from Python; CSS classes are simpler and more controllable. |
| Theorem environments | Custom CSS | Quarto / Bookdown | Full publishing frameworks -- massive overkill for modal popups in a Worker. |
| Academic font | Latin Modern (CDN) | STIX Two | STIX Two is good but less visually recognizable as "academic paper" to physicists who grew up with TeX. |
| Academic font | Latin Modern (CDN) | Libertinus | Similar to Latin Modern but less widely recognized. Latin Modern is the canonical choice. |
| Academic font | Latin Modern (CDN) | Self-hosted Latin Modern | Self-hosting adds ~200KB woff2 to the Worker. CDN is fine for launch; self-host if we need offline or want zero external deps. |
| Lean-to-LaTeX | Extend existing regex | kmill/LeanTeX | Requires Lean runtime (v4.21.0, incompatible). Converts kernel terms, not source text. Wrong tool. |
| Lean-to-LaTeX | Extend existing regex | Alectryon | Produces interactive HTML from Lean -- much heavier than needed. We want LaTeX strings, not proof explorers. |
| Paper AI generation | Claude CLI (existing pattern) | Direct Anthropic API via fetch | The narrative generator uses `claude -p` CLI which handles auth via OAuth. No need to manage API keys separately. |
| Paper storage | KV | R2 (Cloudflare object storage) | Papers are ~10-20KB HTML each. KV handles this fine. R2 is for large files. |
| PDF generation | Not doing it | Puppeteer/wkhtmltopdf | PROJECT.md explicitly lists "Server-side PDF generation" as out of scope. Papers are HTML+KaTeX only. |

## What is NOT Needed

These were investigated and explicitly rejected:

1. **No new npm packages** -- Everything is CDN-loaded or custom CSS/Python
2. **No Pandoc** -- We generate HTML directly, not converting from Markdown
3. **No PDF pipeline** -- Out of scope per PROJECT.md
4. **No framework migration** -- Out of scope per PROJECT.md
5. **No separate CSS preprocessor** -- CSS-as-JS-string pattern continues from existing styles
6. **No server-side rendering of math** -- KaTeX renders client-side, which is already the pattern

## Installation / Setup

```bash
# No new dependencies for the dashboard Worker
# No new pip packages for paper generation

# CDN resources loaded lazily in browser:
# katex@0.16.21/dist/contrib/auto-render.min.js  (~12KB, new)
# latin-modern-web@1.0.1/style/latinmodern-roman.css  (~3KB + font files on demand, new)
```

## Integration Points

| Existing System | Integration Method |
|----------------|-------------------|
| Blueprint modal | Paper modal follows same pattern: `<div id="paper-modal" class="modal-overlay">` with wider `max-width: 900px` |
| Blueprint KaTeX rendering | Paper uses auto-render extension instead of manual `data-tex` spans -- more natural for prose |
| `generate-narratives.py` | `generate-papers.py` copies the caching/API/CLI patterns exactly |
| `push-dashboard.sh` | Add `paper:` KV keys alongside existing `blueprint:` keys |
| `make regenerate` | Add `make papers` target, integrate into regenerate pipeline |
| Node detail panel | Add "Paper" link badge alongside existing "Blueprint" and "Narrative" links |
| `lean_to_latex()` | Extract to shared module, import in both blueprint and paper generators |
| Sorry-db | Paper generator reads sorry status per-file to describe formalization gaps |
| References-db | Paper generator reads references to cite original sources |

## Sources

- [KaTeX official docs -- Supported Functions](https://katex.org/docs/supported.html) -- confirmed no amsthm/theorem support (HIGH confidence)
- [KaTeX auto-render extension docs](https://katex.org/docs/autorender.html) -- delimiter configuration (HIGH confidence)
- [KaTeX GitHub #2038](https://github.com/KaTeX/KaTeX/issues/2038) -- theorem environment request, not implemented (HIGH confidence)
- [KaTeX GitHub #1365](https://github.com/KaTeX/KaTeX/issues/1365) -- boxed theorem request, CSS-only approach needed (HIGH confidence)
- [KaTeX versions](https://katex.org/versions) -- latest is v0.16.42, dashboard uses v0.16.21 (MEDIUM confidence on exact latest)
- [sugina-dev/latin-modern-web](https://github.com/sugina-dev/latin-modern-web) -- Latin Modern font for web, v1.0.1 (HIGH confidence)
- [CSS Counters -- MDN](https://developer.mozilla.org/en-US/docs/Web/CSS/Guides/Counter_styles/Using_counters) -- counter-increment for numbering (HIGH confidence)
- [Theorem environments in HTML](https://felix11h.github.io/blog/mathjax-theorems) -- CSS ::before approach (MEDIUM confidence)
- [UCL theorem/proof CSS](https://www.homepages.ucl.ac.uk/~ucahjde/blog/thm-and-proof.html) -- QED symbol pattern (MEDIUM confidence)
- [kmill/LeanTeX on Reservoir](https://reservoir.lean-lang.org/@kmill/LeanTeX) -- builds on Lean 4.21.0, incompatible (HIGH confidence)
- PhysProof `scripts/generate-blueprints.py` -- existing Lean-to-LaTeX with 70+ mappings (HIGH confidence, first-party)
- PhysProof `scripts/generate-narratives.py` -- existing AI generation pattern (HIGH confidence, first-party)
