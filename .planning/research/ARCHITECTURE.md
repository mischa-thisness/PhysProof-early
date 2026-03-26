# Architecture: AI-Generated Mathematical Papers (v4.0)

**Domain:** Adding PhD-level mathematical paper generation and rendering to an existing Cloudflare Worker dashboard
**Researched:** 2026-03-25
**Focus:** Data flow from Lean source through AI generation to KV storage to paper modal rendering

## Current Architecture (Baseline from v3.0)

The dashboard is 23 ES modules in `dashboard/src/` bundled by esbuild into a single Cloudflare Worker. Content follows a consistent pattern: Python scripts generate structured data, `push-dashboard.sh` syncs to KV, API routes serve from KV, client-side JS renders in modals or panels.

### Existing Content Pipeline (Blueprint Pattern)

```
Lean source files (.lean)
    |
    v
generate-blueprints.py
    |-- Parses Lean declarations, docstrings, type signatures
    |-- Converts Lean Unicode to LaTeX via lean_to_latex()
    |-- Wraps in HTML with .bp-* CSS classes
    |-- Outputs JSON: {files: {path: html_string}}
    |
    v
push-dashboard.sh
    |-- Reads blueprint JSON
    |-- POSTs to /api/sync
    |-- Worker stores as "blueprint:<path>" in KV
    |
    v
Client JS (shell.js)
    |-- openBlueprint(filePath) function
    |-- Fetches /api/blueprint?path=...
    |-- Injects HTML into #blueprint-body
    |-- DOMPurify.sanitize() first, then renderBlueprintMath()
    |-- renderBlueprintMath() finds .bp-math / .bp-math-block elements
    |-- Reads data-tex attribute, calls katex.render() on each
    |
    v
KaTeX (lazy-loaded from CDN)
    |-- CSS: loaded in <head> always (katex@0.16.21/dist/katex.min.css)
    |-- JS: loaded on first blueprint open (katex@0.16.21/dist/katex.min.js)
    |-- Renders into .bp-math spans, replacing data-tex with visual math
```

### Existing Content Pipeline (Narrative Pattern)

```
.references-db + .sorry-db + Lean source
    |
    v
generate-narratives.py
    |-- Reads references and sorry status per file
    |-- Calls Claude Opus via CLI (claude -p --model opus)
    |-- System prompt: 150-250 word scientific narrative
    |-- Caches in .narratives-db (SHA-256 hash of inputs)
    |-- Max 1024 tokens per narrative
    |
    v
push-dashboard.sh
    |-- Reads .narratives-db
    |-- Includes in sync payload as "narratives"
    |-- Worker stores in KV key "narratives"
    |
    v
Client JS (shell.js)
    |-- Phase narrative modal + node detail panel
    |-- Fetches /api/narratives
    |-- Renders as plain text prose
```

## Paper Architecture (v4.0)

Papers combine both patterns: AI-generated content (like narratives) with structured HTML containing math (like blueprints). The key architectural decision is **which rendering happens where**.

### Rendering Strategy Decision

**Chosen approach: Store LaTeX-delimited HTML, render KaTeX client-side.**

Rationale:
- Matches existing blueprint pattern (proven, understood)
- Papers stored in KV are smaller (~15-30KB raw vs. ~80-200KB pre-rendered)
- KaTeX JS is already lazy-loaded; no new server-side dependency needed
- Post-generation validation can run KaTeX in Node.js during `make papers` to catch errors without storing the rendered output

Alternative rejected: Server-side KaTeX pre-rendering in `make papers` would eliminate client-side rendering cost but triples KV storage, requires Node.js `katex` package in the build pipeline, and creates DOMPurify conflicts (pre-rendered KaTeX HTML contains `style` attributes that DOMPurify strips).

### Component Boundaries

| Component | Location | Responsibility | New/Modified |
|-----------|----------|---------------|--------------|
| Notation table | `scripts/lib/notation.json` | Canonical notation for all papers | **NEW** |
| Lean-to-LaTeX module | `scripts/lib/lean_latex.py` | Convert Lean Unicode to LaTeX (shared) | **NEW** (extracted from generate-blueprints.py) |
| Paper generation script | `scripts/generate-papers.py` | Read inputs, call Claude, cache, output HTML | **NEW** |
| Paper validation | Embedded in generate-papers.py | KaTeX parse check, citation cross-ref, notation grep | **NEW** |
| Papers database | `.papers-db` | JSON cache of generated papers | **NEW** |
| Push integration | `scripts/push-dashboard.sh` | Sync papers to KV as `paper:<path>` keys | **MODIFIED** |
| API route | `dashboard/src/api/routes.js` | `/api/paper?path=...` serves from KV | **MODIFIED** (add route) |
| Paper CSS | `dashboard/src/styles/paper.js` | Theorem environments, academic typography | **NEW** |
| Paper modal HTML | `dashboard/src/html/shell.js` | `#paper-modal` div with wider layout | **MODIFIED** (add modal) |
| Paper modal JS | `dashboard/src/html/shell.js` | `openPaper()`, auto-render KaTeX, bind links | **MODIFIED** (add functions) |
| Detail panel link | `dashboard/src/html/shell.js` | "Paper" badge in renderDetail() | **MODIFIED** (add link) |
| Makefile target | `Makefile` | `make papers` command | **MODIFIED** |

### Data Flow: End-to-End

```
GENERATION (offline, during make papers)
=============================================

Step 1: Read inputs
  .sorry-db      --> sorry status, difficulty, strategy, blocks/blocked_by per declaration
  .references-db --> curated references per file (DOIs, arXiv, textbooks)
  .narratives-db --> existing AI narratives (expository hooks)
  PhysProof/*.lean --> raw Lean source (declarations, docstrings, type signatures)
  scripts/lib/notation.json --> canonical notation table
  scripts/lib/lean_latex.py --> lean_to_latex() conversion

Step 2: Build prompt per file
  System prompt:
    - Three-depth structure instructions (intuition / survey / proofs)
    - KaTeX-compatible LaTeX subset (explicit list of banned commands)
    - Notation table (canonical symbols, no deviation)
    - Sorry status rules (proved = green + claim verified; sorry = amber + honest gap)
    - Translation guide (Lean conventions -> physics notation)
    - Citation rules (ONLY cite from provided reference list)
    - HTML output format (div.theorem, div.definition, div.proof, etc.)

  User prompt:
    - File path and module name
    - Full Lean source code (declarations + docstrings)
    - Sorry-db entries for this file (status, difficulty, strategy, reference)
    - References-db entries for this file (bibliography)
    - Existing narrative (expository hook)
    - Type signatures converted to LaTeX via lean_to_latex()

Step 3: Call Claude Opus via CLI
  claude -p --model opus --output-format json --no-session-persistence
  Max tokens: 4096
  Retry: 2 attempts with 5s/15s delays (same as narratives)

Step 4: Post-process and validate
  - Parse output HTML
  - Validate each $...$ and $$...$$ block through katex.renderToString() in Node.js
  - Flag any KaTeX parse errors (store paper with [MATH ERROR] placeholders, log for review)
  - Cross-reference citations against references-db (flag unknown citations)
  - Grep for notation violations (bare H for Hilbert space, etc.)
  - Compute sorry status overlay data (proved_count, total_count per declaration)

Step 5: Cache
  .papers-db = {
    "generated": "2026-03-25T...",
    "files": {
      "PhysProof/Analysis/UnboundedOperator/Adjoint.lean": {
        "html": "<article class='paper-body'>...</article>",
        "input_hash": "abc123...",  // SHA-256 of Lean source + sorry-db + references
        "generated_at": "2026-03-25T...",
        "stats": {
          "word_count": 2400,
          "theorem_count": 8,
          "proved_count": 5,
          "math_blocks": 23,
          "math_errors": 0
        }
      }
    },
    "notation": { ...canonical notation used... },
    "stats": {
      "total_papers": 75,
      "total_words": 180000,
      "avg_words": 2400,
      "papers_with_errors": 2
    }
  }


SYNC (during make end / make regenerate)
=============================================

push-dashboard.sh:
  - Reads .papers-db
  - For each file entry, POSTs paper HTML to KV as "paper:<path>"
  - Also stores paper-index (lightweight: path, title, stats per paper)

Worker /api/sync handler:
  if (body.papers) {
    for (const [path, data] of Object.entries(body.papers)) {
      await env.PHYSPROOF.put("paper:" + path, data.html);
    }
    await env.PHYSPROOF.put("paper-index", JSON.stringify(paperIndex));
  }


SERVING (live, on user click)
=============================================

Client JS:
  1. User clicks "Paper" link in node detail panel
  2. openPaper(filePath) called
  3. Opens #paper-modal (wider: max-width 900px)
  4. Fetches /api/paper?path=<filePath>
  5. Response is raw HTML with $...$ and $$...$$ LaTeX delimiters
  6. DOMPurify.sanitize(html) -- safe because LaTeX delimiters are plain text
  7. Inject into #paper-body
  8. Load KaTeX auto-render extension (lazy, from CDN)
  9. renderMathInElement(container, {
       delimiters: [
         {left: '$$', right: '$$', display: true},
         {left: '$', right: '$', display: false}
       ],
       throwOnError: false
     })
  10. Apply sorry status overlay:
      - Read current sorry-db for declarations in this file
      - Add .theorem-proved / .theorem-open CSS classes to environments
      - Update "Verified: X/Y" banner from live data (not cached)
  11. Bind click handlers:
      - Declaration names -> openLeanFile()
      - Cross-paper links -> openPaper()
      - Bibliography entries -> external links
```

### Key Architectural Decisions

**1. Auto-render vs. explicit data-tex spans**

Blueprints use explicit `<span class="bp-math" data-tex="...">` elements. Papers use KaTeX auto-render extension with `$...$` delimiters.

Why: Papers are flowing prose with interleaved math. Having Claude generate explicit `data-tex` spans interrupts the natural writing flow and makes the prompt more complex. Auto-render scans the DOM for `$...$` delimiters after insertion, which is cleaner. The auto-render extension is 12KB from CDN and is the official KaTeX approach for document-level math.

Trade-off: Auto-render is slightly slower than explicit renders (must scan entire DOM). For 30-80 equations in a paper, this adds ~50-100ms. Acceptable.

**2. Live sorry status overlay vs. baked-in status**

Paper HTML is generated with sorry status at generation time. But sorry status changes frequently (5-10 proved per session). Rather than regenerating papers every session, the paper modal reads current sorry-db data and dynamically applies CSS classes to theorem environments.

How: Each theorem/definition `<div>` in the paper HTML has a `data-decl="declaration_name"` attribute. The `openPaper()` function reads the current sorry-db, looks up each declaration name, and adds `.theorem-proved` or `.theorem-open` CSS class. The "Verified: X/Y" banner is computed live.

Why: This decouples expensive AI generation (~$0.10/paper, 30-60s) from cheap status updates (~0ms, pure client-side). Papers only need regeneration when the Lean source or references change, not when sorry status changes.

**3. Individual KV keys per paper (not aggregated)**

Each paper is stored as its own KV key: `paper:PhysProof/Analysis/UnboundedOperator/Adjoint.lean`.

Why: Papers are 15-30KB each. With 88+ nodes, an aggregated key would be 1.3-2.6MB -- manageable for KV but wasteful to transfer on every `/api/state` call. Individual keys mean only the requested paper is fetched, on demand. This matches the `blueprint:<path>` pattern already in production.

A separate `paper-index` key (~5-10KB) stores lightweight metadata for all papers, enabling the detail panel to show "Paper available" without fetching the full content.

**4. DOMPurify before auto-render (safe ordering)**

The rendering order is: sanitize HTML -> inject into DOM -> run auto-render.

Why: Auto-render processes text nodes containing `$...$` delimiters. These are plain text, not HTML elements, so DOMPurify does not strip them. After auto-render runs, the KaTeX output (which contains `style` attributes) is already in the DOM and is not re-sanitized. This avoids the DOMPurify-strips-KaTeX-output pitfall entirely.

Critical: `DOMPurify.sanitize()` must NOT be called after `renderMathInElement()`. The order matters.

### CSS Architecture

Paper CSS is a new module: `dashboard/src/styles/paper.js` exporting `PAPER_CSS`.

```
Scope: All paper CSS is scoped under .paper-body to avoid leaking into the rest of the dashboard.

Font stack:
  .paper-body { font-family: 'Latin Modern Roman', ..., serif; }
  .paper-body code, .paper-body .lean-sig { font-family: 'JetBrains Mono', monospace; }

Theorem environments (CSS counters):
  .paper-body { counter-reset: thm-counter; }
  .thm-env { counter-increment: thm-counter; }

  Each environment type has a ::before pseudo-element:
    .theorem::before  { content: "Theorem " counter(thm-counter) ". "; font-weight: bold; }
    .lemma::before    { content: "Lemma " counter(thm-counter) ". "; font-weight: bold; }
    .definition::before { content: "Definition " counter(thm-counter) ". "; font-weight: bold; }
    .corollary::before { content: "Corollary " counter(thm-counter) ". "; font-weight: bold; }
    .proposition::before { content: "Proposition " counter(thm-counter) ". "; font-weight: bold; }
    .remark::before   { content: "Remark " counter(thm-counter) ". "; font-style: italic; }
    .example::before  { content: "Example " counter(thm-counter) ". "; font-weight: bold; }

  Proof environment:
    .proof::before { content: "Proof. "; font-style: italic; }
    .proof::after  { content: "\25A0"; float: right; color: var(--text); }
      (or use a flex layout for more reliable QED placement)

  Style differentiation (following amsthm conventions):
    .theorem, .lemma, .proposition, .corollary { font-style: italic; }
    .definition, .example, .remark, .proof { font-style: normal; }

Status overlay:
  .theorem-proved { border-left: 3px solid var(--green); }
  .theorem-open   { border-left: 3px solid var(--amber); }

Open problem callout:
  .open-problem { background: color-mix(in srgb, var(--amber) 5%, transparent); ... }

Bibliography:
  .paper-bib { list-style: none; }
  .paper-bib li::before { content: "[" counter(bib-counter) "]"; ... }
```

### Modal Architecture

The paper modal follows the established pattern but is wider and has additional features:

```html
<div id="paper-modal" class="modal-overlay" role="dialog" aria-modal="true"
     onclick="if(event.target===this)closeModal(this.id)">
  <div class="modal-content" style="max-width:900px;position:relative">
    <!-- Sticky header with title + close -->
    <div class="paper-header" style="position:sticky;top:0;z-index:2;background:var(--bg1)">
      <div id="paper-title" style="font-size:16px;color:var(--amber);font-weight:700"></div>
      <div id="paper-status" style="font-size:11px;color:var(--text2);margin-top:4px"></div>
      <button class="modal-close" aria-label="Close"
              onclick="closeModal('paper-modal')">&times;</button>
    </div>
    <!-- Paper content -->
    <div class="modal-body paper-body" id="paper-body"
         style="font-size:13px;line-height:1.8;white-space:normal">
      Loading...
    </div>
  </div>
</div>
```

### Scalability Considerations

| Concern | At 20 papers (now) | At 88 papers (full) | At 200 papers (future) |
|---------|-------------------|--------------------|-----------------------|
| Generation cost | ~$2, ~10 min | ~$9, ~45 min | ~$20, ~100 min |
| KV storage (papers) | ~400KB | ~1.8MB | ~4MB |
| KV storage (index) | ~2KB | ~8KB | ~18KB |
| Client fetch (single paper) | ~15KB, <100ms | Same | Same |
| Client fetch (index) | ~2KB, negligible | ~8KB, negligible | ~18KB, ~50ms |
| KaTeX render time (per paper) | ~100ms | Same | Same |
| Incremental regen | ~2 papers/session | ~5 papers/session | ~10 papers/session |

No scalability concerns at any foreseeable scale. Individual KV keys keep per-request cost constant.

## Patterns to Follow

### Pattern 1: Content Pipeline (Generate -> Cache -> Sync -> Serve)
**What:** Same pattern as blueprints and narratives.
**When:** Any new content type that is expensive to generate but cheap to serve.
**Key files:** generate-blueprints.py, generate-narratives.py, push-dashboard.sh, routes.js

### Pattern 2: Lazy KaTeX Loading
**What:** Load KaTeX JS only when first needed (blueprint or paper opens).
**When:** Any client-side rendering that depends on a large library.
**Key code:** shell.js lines 3378-3385 (load script, call render on onload)

### Pattern 3: Data-Attribute Binding for Live Overlays
**What:** HTML elements carry `data-*` attributes that client-side JS uses to apply dynamic state.
**When:** Content is expensive to regenerate but state changes frequently.
**Example:** `data-decl="spectral_theorem"` on a theorem div, JS reads sorry-db and adds `.theorem-proved` class.

## Anti-Patterns to Avoid

### Anti-Pattern 1: Pre-rendering KaTeX in Papers
**What:** Running `katex.renderToString()` during generation and storing the rendered HTML.
**Why bad:** Pre-rendered KaTeX HTML contains `style` attributes and MathML that DOMPurify strips. Storage triples. Any KaTeX version upgrade requires re-rendering all papers.
**Instead:** Store LaTeX delimiters as plain text, render client-side with auto-render.

### Anti-Pattern 2: Running AI Generation in `make end`
**What:** Generating papers as part of the session close-out pipeline.
**Why bad:** `make end` must complete in < 60 seconds. Paper generation for all changed files could take 5-30 minutes and costs money. A Claude API failure would block the commit pipeline.
**Instead:** `make papers` is a separate command. `make regenerate` includes it. `make end` does not.

### Anti-Pattern 3: Aggregated Paper KV Key
**What:** Storing all papers in a single `papers` KV value.
**Why bad:** 88 papers at 15-30KB each = 1.3-2.6MB. Every paper fetch loads the entire corpus. Any paper update rewrites the entire key.
**Instead:** Individual keys: `paper:<path>` per paper, `paper-index` for lightweight metadata.

### Anti-Pattern 4: Markdown Storage for Papers
**What:** Storing papers as Markdown with embedded LaTeX, running through renderMd().
**Why bad:** Markdown parsers mangle LaTeX delimiters (`_` for subscripts conflicts with `_` for emphasis). The existing `renderMd()` function would corrupt every equation.
**Instead:** Store as HTML. The AI generates structured HTML directly. No Markdown involved.

## Sources

- PhysProof `dashboard/src/html/shell.js` -- blueprint/narrative rendering patterns, KaTeX integration (first-party)
- PhysProof `dashboard/src/api/routes.js` -- API endpoint patterns, KV storage patterns (first-party)
- PhysProof `scripts/generate-blueprints.py` -- Lean-to-LaTeX conversion, blueprint HTML generation (first-party)
- PhysProof `scripts/generate-narratives.py` -- Claude CLI calling pattern, caching, retry logic (first-party)
- PhysProof `dashboard/src/styles/base.js` -- existing .bp-* CSS classes (first-party)
- [KaTeX auto-render extension](https://katex.org/docs/autorender.html) -- delimiter scanning approach (HIGH confidence)
- [CSS Counters -- MDN](https://developer.mozilla.org/en-US/docs/Web/CSS/Guides/Counter_styles/Using_counters) -- theorem numbering (HIGH confidence)
- [DOMPurify + KaTeX interaction](https://github.com/cure53/DOMPurify/issues/673) -- sanitization ordering (HIGH confidence)
