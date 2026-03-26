# Phase 12: Paper Rendering Infrastructure - Research

**Researched:** 2026-03-25
**Domain:** Client-side mathematical paper rendering in a Cloudflare Worker dashboard (CSS theorem environments, KaTeX auto-render, Latin Modern font, modal UX, API endpoint)
**Confidence:** HIGH

## Summary

Phase 12 delivers the rendering container for AI-generated mathematical papers: a 900px-wide modal with academic typography (Latin Modern Roman), CSS theorem/definition/proof/lemma environments with auto-numbering, KaTeX auto-render for `$...$` and `$$...$$` delimiters, a `/api/paper` KV-backed endpoint, and a "Paper" link replacing the current blueprint title link in the node detail panel. All validated with static test content before any AI generation budget is spent.

The existing codebase provides strong foundations: `openBlueprint()` demonstrates the full fetch-sanitize-render pipeline, KaTeX 0.16.21 is already lazy-loaded from CDN, DOMPurify is globally available, `openModal()`/`closeModal()` handle modal lifecycle with focus trapping, and the `/api/blueprint` route is a 5-line KV-lookup to replicate. The primary new work is: (1) CSS theorem environments with counters, (2) loading the KaTeX auto-render extension alongside the existing KaTeX JS, (3) Latin Modern Roman font loading, (4) a paper-specific modal with wider max-width, and (5) swapping the detail panel header link from blueprint to paper.

**Primary recommendation:** Clone the `openBlueprint()` pattern into `openPaper()`, replacing `renderBlueprintMath()` with KaTeX `renderMathInElement()`. Add `dashboard/src/styles/paper.js` exporting `PAPER_CSS` for theorem environments. Add `#paper-modal` HTML alongside `#blueprint-modal`. Add `/api/paper` route mirroring `/api/blueprint`. All scoped under `.paper-body` to avoid style leakage.

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions
- **D-01:** Classic LaTeX styling for theorem environments -- bold "Theorem N" header, italic body text, indented block. QED tombstone symbol at proof end.
- **D-02:** Sequential numbering per paper -- Theorem 1, Definition 2, Lemma 3, etc. Single counter shared across all environment types within one paper.
- **D-03:** Open problems (sorry'd theorems) rendered as visually distinct red/amber-bordered blocks with "OPEN PROBLEM" header and difficulty badge. Clearly distinguished from proved theorems.
- **D-04:** Paper modal is 900px max-width (wider than blueprint's 800px). Otherwise inherits the same modal pattern: 85vh max-height, scrollable, dark overlay, close button, rainbow border animation.
- **D-05:** Title click in node detail panel opens the paper instead of the blueprint. Blueprint moves to a secondary link below. Paper is the primary content layer -- users want the math, not the code view.
- **D-06:** KaTeX auto-render extension for papers -- scans the paper HTML for `$...$` (inline) and `$$...$$` (display) delimiters. Loaded from CDN alongside existing KaTeX. This is a different rendering path from blueprints (which use `data-tex` spans). Both coexist.
- **D-07:** DOMPurify sanitizes the paper HTML BEFORE KaTeX auto-render runs. Dollar-sign delimiters survive DOMPurify because they're plain text. This ordering is critical.

### Claude's Discretion
- Font size and line spacing for paper body text (should feel like a readable academic document)
- Specific CSS color values for theorem environment borders/backgrounds (should be consistent with dashboard theme)
- Mobile behavior for the paper modal (existing pattern: full-width at <600px)

### Deferred Ideas (OUT OF SCOPE)
None -- discussion stayed within phase scope.
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|-----------------|
| RENDER-01 | Clicking "Paper" link in node detail panel opens a wide modal with the mathematical paper rendered in KaTeX with academic typography | Modal HTML pattern (section: Architecture Patterns #1), `openPaper()` function pattern (section: Code Examples #1), detail panel link binding (section: Code Examples #4) |
| RENDER-02 | Papers display theorem/definition/proof/lemma environments with CSS auto-numbering and proper visual styling | CSS counter pattern (section: Code Examples #2), environment class specifications (section: Architecture Patterns #2) |
| RENDER-03 | Paper body text renders in Latin Modern Roman font for academic readability | Latin Modern font loading (section: Standard Stack #2), font CSS scoping (section: Code Examples #3) |
| RENDER-05 | KaTeX auto-render processes `$...$` (inline) and `$$...$$` (display) delimiters throughout the paper HTML | Auto-render extension API (section: Standard Stack #1), delimiter configuration (section: Code Examples #1) |
| PIPE-02 | Generated papers are stored in Cloudflare KV with `paper:<path>` keys, served via `/api/paper?path=...` endpoint | API route pattern (section: Code Examples #5), KV key format (section: Architecture Patterns #3) |
</phase_requirements>

## Standard Stack

### Core (additions to existing dashboard)

| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| KaTeX auto-render | 0.16.21 (match existing KaTeX) | Parse `$...$` and `$$...$$` in paper HTML | Official KaTeX extension. Version must match the 0.16.21 CSS already loaded. The function `renderMathInElement()` is the standard API. |
| Latin Modern Roman | CDN via cdnfonts.com | Serif font for paper body text | The web version of Computer Modern (Knuth's TeX font). Immediately recognizable as "academic paper" aesthetic. Available from cdnfonts.com in woff format with font-display: swap. |
| CSS Counters | Native CSS | Auto-number theorem environments | Built into all browsers. `counter-reset` + `counter-increment` + `content: counter()` in `::before` pseudo-elements. No library needed. |
| DOMPurify | 3.2.4 (already loaded) | Sanitize paper HTML before rendering | Already globally available via CDN script tag (shell.js line 33). |

### CDN URLs

```
KaTeX auto-render:  https://cdn.jsdelivr.net/npm/katex@0.16.21/dist/contrib/auto-render.min.js
Latin Modern font:  https://fonts.cdnfonts.com/css/latin-modern-roman
KaTeX CSS:          https://cdn.jsdelivr.net/npm/katex@0.16.21/dist/katex.min.css  (already loaded)
KaTeX JS:           https://cdn.jsdelivr.net/npm/katex@0.16.21/dist/katex.min.js   (already lazy-loaded)
DOMPurify:          https://cdn.jsdelivr.net/npm/dompurify@3.2.4/dist/purify.min.js (already loaded)
```

**Version note:** The latest KaTeX is v0.16.42 (March 2026), but the dashboard pins v0.16.21 for both CSS and JS. The auto-render extension MUST use 0.16.21 to match. Mixing versions risks rendering inconsistencies. Stay on 0.16.21.

**Font format note:** The cdnfonts.com Latin Modern Roman serves woff (not woff2). This is approximately 30-40% larger per file than woff2 but has universal browser support. The font files load on-demand (font-display: swap) so the size difference is negligible for perceived performance. Self-hosting woff2 files is a future optimization.

### Alternatives Considered

| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| KaTeX auto-render | Manual `data-tex` spans (like blueprints) | Auto-render is cleaner for prose with inline math. `data-tex` spans work but make AI prompt more complex and output more brittle. |
| Latin Modern (CDN) | Self-hosted woff2 | Eliminates external dependency, saves ~30% bandwidth. Worth doing later; CDN is faster to ship. |
| Latin Modern | STIX Two or Libertinus | Both are good serif math fonts, but less instantly recognizable as "academic paper" to physicists who grew up reading TeX documents. |
| CSS counters | JavaScript numbering | JS numbering works but is unnecessary complexity. CSS counters are the standard solution, they work without JS, and they update automatically when environments are reordered. |
| cdnfonts.com | sugina-dev/latin-modern-web (jsDelivr) | sugina-dev also serves woff only (not woff2). cdnfonts.com has the simpler import URL and serves 12 style variants. Either works. |

## Architecture Patterns

### Recommended File Changes

```
dashboard/src/
  styles/
    paper.js              # NEW: PAPER_CSS export (theorem environments, font, open problems)
  html/
    shell.js              # MODIFIED: add #paper-modal HTML, openPaper() function,
                          #   modify renderDetail() header link, add auto-render loading
  api/
    routes.js             # MODIFIED: add /api/paper route (5 lines, copy of /api/blueprint)
```

No new files beyond `paper.js`. All other changes are additions to existing files.

### Pattern 1: Paper Modal HTML (mirrors blueprint modal at shell.js line 102)

The paper modal follows the identical pattern as `#blueprint-modal` but with:
- `max-width: 900px` (per D-04, vs blueprint's 800px)
- Sticky header with title and verification status
- `.paper-body` class on the content area for font scoping

```html
<div id="paper-modal" class="modal-overlay" role="dialog" aria-modal="true"
     onclick="if(event.target===this)closeModal(this.id)">
  <div class="modal-content" style="max-width:900px;position:relative">
    <button class="modal-close" aria-label="Close"
            onclick="closeModal('paper-modal')">&times;</button>
    <div id="paper-title"
         style="font-size:14px;color:var(--amber);font-weight:600;margin-bottom:12px"></div>
    <div class="modal-body paper-body" id="paper-body"
         style="font-size:14px;line-height:1.8;white-space:normal">
      Loading...
    </div>
  </div>
</div>
```

**Placement:** Immediately after `#blueprint-modal` (after shell.js line 108).

### Pattern 2: CSS Theorem Environments (in paper.js)

CSS counter approach with scoping under `.paper-body`:

**Counter architecture:**
- `.paper-body` resets `counter-reset: thm-counter`
- All theorem-like environments (`.thm-env`) increment `counter-increment: thm-counter`
- Each environment type has its own `::before` label using `counter(thm-counter)`
- Proof environment does NOT increment the counter (per amsthm convention)
- Single shared counter across all types (per D-02): Theorem 1, Definition 2, Lemma 3

**Environment class mapping:**

| HTML class | Label format | Body style | Counter |
|------------|-------------|------------|---------|
| `.thm-theorem` | **Theorem N.** | Italic | Yes |
| `.thm-lemma` | **Lemma N.** | Italic | Yes |
| `.thm-proposition` | **Proposition N.** | Italic | Yes |
| `.thm-corollary` | **Corollary N.** | Italic | Yes |
| `.thm-definition` | **Definition N.** | Roman (normal) | Yes |
| `.thm-example` | **Example N.** | Roman | Yes |
| `.thm-remark` | *Remark N.* | Roman | Yes |
| `.thm-proof` | *Proof.* ... QED tombstone | Roman | No |
| `.thm-open-problem` | **OPEN PROBLEM** + difficulty badge | Roman, red/amber border | No (per D-03) |

**Naming convention:** All environment classes use the `thm-` prefix to avoid collisions with generic class names like `.theorem` or `.proof` that might conflict with other dashboard components. The shared parent class is `.thm-env`.

### Pattern 3: KV Storage and API Route

**KV key format:** `paper:<lean-file-path>` (e.g., `paper:PhysProof/Analysis/UnboundedOperator/Adjoint.lean`)

**API route** (add to routes.js after the `/api/blueprint` block at line 289):

```javascript
if (path === "/api/paper") {
  const filePath = url.searchParams.get("path");
  if (!filePath) return new Response("Missing path", { status: 400, headers: apiHeaders });
  const content = await env.PHYSPROOF.get("paper:" + filePath);
  if (!content) return new Response("Paper not found", { status: 404, headers: apiHeaders });
  return new Response(content, { headers: { ...apiHeaders, "Content-Type": "text/html; charset=utf-8" } });
}
```

This is an exact structural copy of the blueprint route (lines 283-289).

### Pattern 4: openPaper() Function (mirrors openBlueprint at shell.js line 3362)

The `openPaper()` function follows the same fetch-sanitize-render pipeline as `openBlueprint()` but uses `renderMathInElement()` instead of `renderBlueprintMath()`:

```
openPaper(filePath):
  1. Set title text
  2. Set body to "Loading..."
  3. openModal('paper-modal')
  4. fetch('/api/paper?path=' + encodeURIComponent(filePath))
  5. DOMPurify.sanitize(html) -- BEFORE any KaTeX processing
  6. body.innerHTML = sanitized HTML
  7. Load auto-render extension if not already loaded
  8. renderMathInElement(body, { delimiters, throwOnError: false })
```

**Auto-render loading:** The auto-render extension depends on `window.katex` existing first. The loading chain is:
1. If `window.katex` does not exist, load KaTeX JS first (same as openBlueprint)
2. Once KaTeX JS is loaded, load auto-render extension if not already loaded
3. Once auto-render is loaded, call `renderMathInElement()`

### Pattern 5: Detail Panel Link Swap (D-05)

Currently (shell.js line 2957):
```javascript
html += '<a href="#" class="detail-name blueprint-link" data-file="PhysProof/'+esc(n.file || '')+'" title="View proof blueprint">'+esc(n.label)+'</a>';
```

Change to: title click opens paper, blueprint becomes a secondary link in the references section.

```javascript
// Title link now opens paper
html += '<a href="#" class="detail-name paper-link" data-file="PhysProof/'+esc(n.file || '')+'" title="View mathematical paper">'+esc(n.label)+'</a>';
```

And in the binding section (~line 3208), change `.blueprint-link` to `.paper-link` calling `openPaper()`, and add a separate `.blueprint-secondary-link` binding for the secondary blueprint link.

### Anti-Patterns to Avoid

- **Do NOT call DOMPurify after renderMathInElement.** DOMPurify strips `style` attributes that KaTeX injects. The order is: sanitize raw HTML, inject into DOM, then run auto-render. This is the critical ordering (D-07).
- **Do NOT use `.theorem`, `.proof`, `.definition` as class names.** These are too generic and could collide with other dashboard CSS. Use the `thm-` prefix: `.thm-theorem`, `.thm-proof`, `.thm-definition`.
- **Do NOT store pre-rendered KaTeX HTML in KV.** Pre-rendered KaTeX contains `style` attributes that DOMPurify strips. Store LaTeX-delimited plain text, render client-side.
- **Do NOT run paper HTML through the existing `renderMd()` function.** Markdown parsers mangle LaTeX delimiters (`_` for subscripts conflicts with `_` for emphasis).
- **Do NOT include `$...$` as a default delimiter in auto-render without also including `$$...$$` first.** The delimiter array must list `$$` before `$` so that display math is matched first (longer delimiter takes priority).

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Math rendering | Custom LaTeX parser | KaTeX + auto-render extension | KaTeX handles 1000+ LaTeX commands, edge cases around delimiters, fonts, spacing. The auto-render extension handles DOM traversal and text node parsing. |
| Auto-numbering | JavaScript counter management | CSS `counter-reset` + `counter-increment` | CSS counters work without JS, update automatically on DOM changes, handle nested scoping, and are the standard approach for numbered environments. |
| HTML sanitization | Custom tag stripping | DOMPurify (already loaded) | DOMPurify handles hundreds of XSS vectors. Rolling your own sanitizer is a security vulnerability waiting to happen. |
| Modal focus trapping | Custom focus management | Existing `openModal()`/`closeModal()` + `trapFocus()`/`releaseFocusTrap()` | The dashboard already has accessible modal management with focus trapping, ESC-to-close, and overlay-click-to-close. |
| Font loading optimization | Manual preload/swap logic | `font-display: swap` in CDN CSS | The cdnfonts.com stylesheet already includes `font-display: swap` for all Latin Modern variants. |

## Common Pitfalls

### Pitfall 1: DOMPurify Strips KaTeX Output
**What goes wrong:** If `DOMPurify.sanitize()` runs AFTER `renderMathInElement()`, it strips the `style` attributes and MathML that KaTeX injected, destroying all math rendering.
**Why it happens:** The natural instinct is "sanitize everything before displaying." But KaTeX generates HTML with inline styles that are necessary for rendering.
**How to avoid:** Sanitize BEFORE injecting into DOM, then run auto-render on the already-inserted (sanitized) HTML. Dollar-sign delimiters are plain text -- DOMPurify leaves them alone.
**Warning signs:** Math renders as raw `\frac{...}{...}` text or empty boxes after sanitization.

### Pitfall 2: Auto-Render Delimiter Ordering
**What goes wrong:** If `$` appears before `$$` in the delimiters array, the parser matches `$` first and treats `$$...$$` as two inline delimiters separated by empty content.
**Why it happens:** The auto-render extension matches delimiters in order. Longer delimiters must come first.
**How to avoid:** Always configure delimiters with `$$` before `$`:
```javascript
delimiters: [
  {left: '$$', right: '$$', display: true},
  {left: '$', right: '$', display: false}
]
```
**Warning signs:** Display math renders inline, or `$$` delimiters appear as literal text.

### Pitfall 3: KaTeX JS Must Load Before Auto-Render
**What goes wrong:** If the auto-render extension script loads before the main KaTeX JS, `window.katex` is undefined and `renderMathInElement()` silently fails or throws.
**Why it happens:** Both scripts are loaded lazily on first paper open. If loaded in parallel or in wrong order, the dependency chain breaks.
**How to avoid:** Load KaTeX JS first, then in its `onload` callback, load the auto-render script, then in that `onload` callback, call `renderMathInElement()`. Or check `window.renderMathInElement` before calling.
**Warning signs:** Math not rendered at all, no errors in console.

### Pitfall 4: CSS Counter Scope Leakage
**What goes wrong:** If `counter-reset: thm-counter` is placed on a parent element above `.paper-body`, theorem numbering from one paper opening persists into the next paper opening (counters accumulate).
**Why it happens:** CSS counters are scoped to the element that resets them. If the reset is on a persistent DOM element, closing and reopening a paper does not reset the counter.
**How to avoid:** Place `counter-reset: thm-counter` on `.paper-body` itself. When `openPaper()` replaces `.paper-body` innerHTML, the counter resets.
**Warning signs:** Second paper opened in same session starts numbering from where the first paper left off.

### Pitfall 5: Latin Modern Font Flash (FOUT)
**What goes wrong:** Paper modal opens showing fallback serif font (Georgia/Times), then Latin Modern loads and all text reflows, causing a visible "flash of unstyled text."
**Why it happens:** Latin Modern is loaded from CDN on demand. The first paper open triggers the font download (~100-200KB for regular + italic).
**How to avoid:** Add the Latin Modern CSS `<link>` tag in the `<head>` section (shell.js line 34 area) with `media="print" onload="this.media='all'"` pattern for non-blocking deferred load. The font preloads in the background so it is ready by the time a user opens their first paper.
**Warning signs:** Visible text reflow when paper modal first opens.

### Pitfall 6: Open Problem Block vs. Theorem Environment Confusion
**What goes wrong:** Open problems (D-03) share the same CSS counter as regular theorems, giving them numbers. Or they lack the red/amber border because they use the generic `.thm-env` styles.
**Why it happens:** Open problems need to be visually distinct (D-03: red/amber border, "OPEN PROBLEM" header, difficulty badge) but they are still theorem-like content.
**How to avoid:** Open problem blocks use `.thm-open-problem` class which does NOT have `.thm-env` (no counter increment). They have their own `::before` pseudo-element with "OPEN PROBLEM" text, border styling, and background color. They are visually and semantically separate from numbered environments.
**Warning signs:** Open problems have numbers (they should not), or they look identical to proved theorems.

## Code Examples

Verified patterns from the existing codebase and official documentation.

### Example 1: openPaper() Function (core rendering pipeline)

```javascript
// Source: Pattern derived from openBlueprint() at shell.js:3362
function openPaper(filePath) {
  var body = document.getElementById('paper-body');
  var title = document.getElementById('paper-title');
  var shortName = filePath.split('/').pop().replace('.lean', '');
  title.textContent = shortName + ' — Paper';
  body.innerHTML = '<span style="color:var(--text3)">Loading paper...</span>';
  openModal('paper-modal');

  fetch('/api/paper?path=' + encodeURIComponent(filePath))
    .then(function(r) {
      if (!r.ok) throw new Error('Paper not found');
      return r.text();
    })
    .then(function(paperHtml) {
      // CRITICAL: sanitize BEFORE KaTeX (D-07)
      body.innerHTML = (typeof DOMPurify !== 'undefined')
        ? DOMPurify.sanitize(paperHtml)
        : paperHtml;
      // Load KaTeX + auto-render, then render math
      ensureKatexAutoRender(function() {
        window.renderMathInElement(body, {
          delimiters: [
            {left: '$$', right: '$$', display: true},
            {left: '$', right: '$', display: false}
          ],
          throwOnError: false
        });
      });
    })
    .catch(function(err) {
      body.innerHTML = '<span style="color:var(--red)">' + esc(err.message) + '</span>';
    });
}

// Helper: ensure both katex.js and auto-render.js are loaded
function ensureKatexAutoRender(cb) {
  if (window.renderMathInElement) { cb(); return; }
  // Step 1: ensure katex.js is loaded
  if (!window.katex) {
    var s = document.createElement('script');
    s.src = 'https://cdn.jsdelivr.net/npm/katex@0.16.21/dist/katex.min.js';
    s.onload = function() { loadAutoRender(cb); };
    document.head.appendChild(s);
  } else {
    loadAutoRender(cb);
  }
}

function loadAutoRender(cb) {
  var s = document.createElement('script');
  s.src = 'https://cdn.jsdelivr.net/npm/katex@0.16.21/dist/contrib/auto-render.min.js';
  s.onload = cb;
  document.head.appendChild(s);
}
```

### Example 2: CSS Theorem Environments (counter pattern)

```css
/* Source: MDN CSS Counters + amsthm conventions */
.paper-body {
  counter-reset: thm-counter;
}

/* All numbered environments share one counter */
.thm-env {
  counter-increment: thm-counter;
  margin: 16px 0;
  padding: 12px 16px;
  border-left: 3px solid var(--border3);
  background: color-mix(in srgb, var(--bg2) 50%, transparent);
}

/* Theorem-like: bold label, italic body */
.thm-theorem, .thm-lemma, .thm-proposition, .thm-corollary {
  font-style: italic;
}
.thm-theorem::before { content: "Theorem " counter(thm-counter) ". "; font-weight: bold; font-style: normal; }
.thm-lemma::before { content: "Lemma " counter(thm-counter) ". "; font-weight: bold; font-style: normal; }
.thm-proposition::before { content: "Proposition " counter(thm-counter) ". "; font-weight: bold; font-style: normal; }
.thm-corollary::before { content: "Corollary " counter(thm-counter) ". "; font-weight: bold; font-style: normal; }

/* Definition-like: bold label, roman body */
.thm-definition::before { content: "Definition " counter(thm-counter) ". "; font-weight: bold; }
.thm-example::before { content: "Example " counter(thm-counter) ". "; font-weight: bold; }
.thm-remark::before { content: "Remark " counter(thm-counter) ". "; font-style: italic; }

/* Proof: italic label, QED tombstone, no counter increment */
.thm-proof {
  margin: 16px 0;
  padding: 12px 16px;
  /* No counter-increment, no border -- clean appearance */
}
.thm-proof::before { content: "Proof. "; font-style: italic; }
.thm-proof::after {
  content: "\25A0";   /* Black square (QED tombstone) */
  float: right;
  color: var(--text3);
}

/* Open problem: visually distinct (D-03) */
.thm-open-problem {
  margin: 16px 0;
  padding: 12px 16px;
  border: 2px solid var(--amber);
  border-radius: 4px;
  background: color-mix(in srgb, var(--amber) 5%, transparent);
  /* No counter-increment */
}
.thm-open-problem::before {
  content: "OPEN PROBLEM";
  display: block;
  font-weight: 700;
  font-size: 10px;
  letter-spacing: 0.08em;
  color: var(--amber);
  margin-bottom: 6px;
}
```

### Example 3: Latin Modern Font Scoping

```css
/* Source: cdnfonts.com Latin Modern Roman + dashboard font conventions */
.paper-body {
  font-family: 'Latin Modern Roman', Georgia, 'Times New Roman', serif;
  font-size: 14px;
  line-height: 1.8;
  white-space: normal;
}
/* Code blocks within papers use the dashboard monospace font */
.paper-body code, .paper-body pre {
  font-family: 'JetBrains Mono', 'SF Mono', 'Fira Code', monospace;
  font-size: 12px;
}
/* KaTeX display math containers */
.paper-body .katex-display {
  overflow-x: auto;
  padding: 4px 0;
}
```

### Example 4: Detail Panel Link Modification

```javascript
// Source: shell.js line 2957 (current) -> modified for D-05

// BEFORE (current): title opens blueprint
html += '<a href="#" class="detail-name blueprint-link" data-file="PhysProof/'+esc(n.file || '')+'" ...>'+esc(n.label)+'</a>';

// AFTER: title opens paper, blueprint is secondary
html += '<a href="#" class="detail-name paper-link" data-file="PhysProof/'+esc(n.file || '')+'" title="View mathematical paper">'+esc(n.label)+'</a>';

// Secondary blueprint link (add in the meta section or references section)
html += '<a href="#" class="blueprint-secondary-link" data-file="PhysProof/'+esc(n.file || '')+'" style="font-size:9px;color:var(--text3);text-decoration:underline;cursor:pointer" title="View proof blueprint">blueprint</a>';
```

And the corresponding binding change (~line 3208):
```javascript
// Bind paper links (node title)
panel.querySelectorAll('.paper-link').forEach(function(el) {
  el.addEventListener('click', function(e) {
    e.preventDefault();
    openPaper(el.getAttribute('data-file'));
  });
});

// Bind blueprint secondary links
panel.querySelectorAll('.blueprint-secondary-link').forEach(function(el) {
  el.addEventListener('click', function(e) {
    e.preventDefault();
    openBlueprint(el.getAttribute('data-file'));
  });
});
```

### Example 5: API Route Handler

```javascript
// Source: routes.js line 283 (blueprint pattern, copied for papers)
if (path === "/api/paper") {
  const filePath = url.searchParams.get("path");
  if (!filePath) return new Response("Missing path", { status: 400, headers: apiHeaders });
  const content = await env.PHYSPROOF.get("paper:" + filePath);
  if (!content) return new Response("Paper not found", { status: 404, headers: apiHeaders });
  return new Response(content, { headers: { ...apiHeaders, "Content-Type": "text/html; charset=utf-8" } });
}
```

### Example 6: Static Test Content (for validation before AI generation)

A static test paper to validate all rendering infrastructure before spending API budget:

```html
<article class="paper-body">
  <h2>Adjoint Operators in Hilbert Space</h2>
  <p>Let $\mathcal{H}$ be a separable Hilbert space over $\mathbb{C}$, and let
  $T : \mathcal{D}(T) \to \mathcal{H}$ be a densely defined linear operator.</p>

  <div class="thm-env thm-definition">
    The <em>adjoint</em> of $T$, denoted $T^*$, is the unique operator with domain
    $$\mathcal{D}(T^*) = \{ \psi \in \mathcal{H} \mid \exists \eta : \langle T\phi, \psi \rangle = \langle \phi, \eta \rangle \; \forall \phi \in \mathcal{D}(T) \}$$
    satisfying $\langle T\phi, \psi \rangle = \langle \phi, T^*\psi \rangle$ for all $\phi \in \mathcal{D}(T)$.
  </div>

  <div class="thm-env thm-theorem">
    If $T$ is self-adjoint (i.e., $T = T^*$ with $\mathcal{D}(T) = \mathcal{D}(T^*)$),
    then $\sigma(T) \subseteq \mathbb{R}$.
  </div>

  <div class="thm-proof">
    Suppose $\lambda = \alpha + i\beta$ with $\beta \neq 0$. For any $\psi \in \mathcal{D}(T)$,
    $$\| (T - \lambda)\psi \|^2 = \| (T - \alpha)\psi \|^2 + \beta^2 \|\psi\|^2 \geq \beta^2 \|\psi\|^2$$
    so $T - \lambda$ is bounded below, hence injective with closed range. Since $T$ is self-adjoint,
    $(T - \lambda)^* = T - \bar{\lambda}$ is also injective, so $T - \lambda$ has dense range.
  </div>

  <div class="thm-env thm-lemma">
    For a symmetric operator $T$, the deficiency indices $n_\pm = \dim \ker(T^* \mp i)$
    determine whether $T$ has self-adjoint extensions.
  </div>

  <div class="thm-open-problem" data-difficulty="hard">
    <span class="difficulty-badge" style="float:right;font-size:9px;padding:2px 6px;border-radius:3px;background:color-mix(in srgb, var(--red) 15%, transparent);color:var(--red)">hard</span>
    Prove that the spectral theorem holds for unbounded self-adjoint operators:
    $$T = \int_{\sigma(T)} \lambda \, dE(\lambda)$$
    where $E$ is the unique projection-valued measure associated with $T$.
  </div>
</article>
```

This test content exercises: inline math (`$...$`), display math (`$$...$$`), definition (roman body), theorem (italic body), proof (italic label + QED tombstone), lemma (italic body), open problem (amber border + difficulty badge), and mixed environments to verify the shared counter (Definition 1, Theorem 2, Proof unnumbered, Lemma 3, Open Problem unnumbered).

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| MathJax for web math | KaTeX for performance-critical contexts | 2016+ | KaTeX renders 2-3x faster than MathJax. KaTeX is already loaded in the dashboard. |
| `\begin{theorem}` in KaTeX | CSS-only theorem environments | N/A (KaTeX never supported this) | KaTeX explicitly does not support amsthm-like environments (confirmed: KaTeX #2038, #1365). CSS counters are the standard web solution. |
| Manual `data-tex` spans | KaTeX auto-render extension | Part of KaTeX since early versions | Auto-render scans the DOM for `$...$` delimiters, more natural for flowing prose than explicit span wrappers. |
| Computer Modern (bitmap) | Latin Modern (vector, woff/woff2) | 2000s | Latin Modern is the direct descendant of Knuth's Computer Modern, redesigned for digital display with vector outlines. |

## Open Questions

1. **Font preloading strategy**
   - What we know: Latin Modern CDN CSS uses `font-display: swap`. Adding the `<link>` in `<head>` will start loading the font early.
   - What's unclear: Whether to also add `<link rel="preload">` for the regular and italic woff files specifically, which would speed up first paper render but add 2 HTTP requests to every page load (even for users who never open a paper).
   - Recommendation: Start with just the CSS `<link>` in `<head>` (deferred). Add preload only if FOUT is noticeable in testing.

2. **Paper availability indicator in detail panel**
   - What we know: In Phase 12, static test content can be loaded for one or two nodes via manual KV population. Not all 88 nodes will have papers yet.
   - What's unclear: How to indicate "paper available" vs "paper not yet generated" in the detail panel before Phase 13 (generation) is complete.
   - Recommendation: The `openPaper()` function already handles 404 (endpoint returns "Paper not found" for unpopulated keys). Show the paper link for all nodes; if no paper exists, the modal shows a "Paper not yet generated" message. This is clean and requires no index pre-fetch.

3. **KaTeX macros for consistent notation**
   - What we know: KaTeX supports a `macros` option in render calls to define custom commands like `\Hilb`, `\braket`, `\norm`.
   - What's unclear: Whether to define macros in Phase 12 (rendering) or Phase 13 (generation). Defining them in rendering makes the infrastructure self-contained; defining them in generation keeps rendering simple.
   - Recommendation: Define a small macro set in Phase 12 as part of the `renderMathInElement()` call. This makes the test content work correctly and establishes the pattern for Phase 13. Macros: `\Hilb -> \mathcal{H}`, `\R -> \mathbb{R}`, `\C -> \mathbb{C}`, `\N -> \mathbb{N}`, `\Z -> \mathbb{Z}`, `\inner -> \langle #1, #2 \rangle`, `\norm -> \| #1 \|`.

## Validation Architecture

### Test Framework

| Property | Value |
|----------|-------|
| Framework | Puppeteer (already installed in `tests/`) + existing `dashboard-smoke.js` |
| Config file | `tests/package.json` (exists, has puppeteer dependency) |
| Quick run command | `node tests/dashboard-smoke.js` |
| Full suite command | `node tests/dashboard-smoke.js && node tests/paper-render-test.js` |

### Phase Requirements -> Test Map

| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| RENDER-01 | Paper link opens modal with KaTeX math | smoke/e2e | `node tests/paper-render-test.js --test modal-open` | No -- Wave 0 |
| RENDER-02 | Theorem environments render with CSS numbering and styling | smoke/e2e | `node tests/paper-render-test.js --test theorem-envs` | No -- Wave 0 |
| RENDER-03 | Paper body uses Latin Modern Roman font | smoke/e2e | `node tests/paper-render-test.js --test font-check` | No -- Wave 0 |
| RENDER-05 | `$...$` and `$$...$$` delimiters render as KaTeX math | smoke/e2e | `node tests/paper-render-test.js --test math-delimiters` | No -- Wave 0 |
| PIPE-02 | `/api/paper?path=...` returns HTML from KV (or 404) | integration | `node tests/paper-render-test.js --test api-endpoint` | No -- Wave 0 |

### Sampling Rate

- **Per task commit:** `node tests/dashboard-smoke.js` (existing, quick baseline -- confirms no regression)
- **Per wave merge:** `node tests/dashboard-smoke.js && node tests/paper-render-test.js` (full paper validation)
- **Phase gate:** Full suite green + visual inspection of test paper screenshot before `/gsd:verify-work`

### Wave 0 Gaps

- [ ] `tests/paper-render-test.js` -- Puppeteer test that: (1) populates a test paper in KV via API, (2) opens the paper modal, (3) screenshots, (4) asserts: `.paper-body` exists, `.thm-theorem` exists with italic text, `.thm-proof` has QED tombstone, `.katex` elements present (math rendered), `#paper-modal` is visible, font-family of `.paper-body` includes "Latin Modern", theorem numbering is sequential (1, 2, 3, not 1, 1, 1)
- [ ] `tests/test-paper.html` -- Static test paper HTML file (content from Example 6 above) that can be loaded into KV for testing

*(Note: The existing `tests/dashboard-smoke.js` covers baseline dashboard health but does not test paper rendering. A new `paper-render-test.js` is needed specifically for Phase 12 requirements.)*

## Sources

### Primary (HIGH confidence)
- KaTeX auto-render extension docs: https://katex.org/docs/autorender -- delimiter API, `renderMathInElement()` function signature, loading instructions
- KaTeX rendering options: https://katex.org/docs/options -- `macros`, `throwOnError`, `output` options
- KaTeX GitHub #2038 and #1365 -- confirmed: no theorem environment support, CSS-only approach required
- MDN CSS Counters: https://developer.mozilla.org/en-US/docs/Web/CSS/Guides/Counter_styles/Using_counters -- `counter-reset`, `counter-increment`, `content: counter()`
- PhysProof `dashboard/src/html/shell.js` -- `openBlueprint()` (line 3362), `renderBlueprintMath()` (line 3392), modal HTML (line 102), `openModal()`/`closeModal()` (line 301), detail panel (line 2940), link bindings (line 3208)
- PhysProof `dashboard/src/api/routes.js` -- `/api/blueprint` route (line 283), pattern for `/api/paper`
- PhysProof `dashboard/src/styles/base.js` -- `.modal-overlay`, `.modal-content`, `.modal-body` CSS (line 251)
- PhysProof `dashboard/src/styles/theme.js` -- `--badge-paper-bg`, `--badge-paper-text` CSS variables (line 129), color system

### Secondary (MEDIUM confidence)
- cdnfonts.com Latin Modern Roman: https://www.cdnfonts.com/latin-modern-roman.font -- CDN URL `https://fonts.cdnfonts.com/css/latin-modern-roman`, woff format, 12 variants, font-display: swap
- sugina-dev/latin-modern-web on GitHub -- v1.0.1, OFL license, woff format (not woff2)

### Tertiary (LOW confidence)
- KaTeX latest version (v0.16.42 claimed by docs) -- need to verify exact latest; dashboard pins v0.16.21 regardless

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH -- All technologies verified against official docs and existing codebase patterns
- Architecture: HIGH -- Direct clone of proven blueprint/modal patterns already in production
- Pitfalls: HIGH -- DOMPurify ordering verified in codebase (line 3376), KaTeX limitations confirmed via official GitHub issues
- Theorem CSS: HIGH -- CSS counters verified via MDN, amsthm conventions well-established
- Latin Modern font: MEDIUM -- CDN availability confirmed, but woff (not woff2) is a minor concern for optimal loading

**Research date:** 2026-03-25
**Valid until:** 2026-04-25 (stable domain -- CSS, KaTeX 0.16.x, and Cloudflare KV are all mature)
