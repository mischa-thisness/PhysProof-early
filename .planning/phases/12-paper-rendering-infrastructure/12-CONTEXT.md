# Phase 12: Paper Rendering Infrastructure - Context

**Gathered:** 2026-03-25
**Status:** Ready for planning

<domain>
## Phase Boundary

Deliver the rendering infrastructure for mathematical papers in the dashboard: CSS theorem/definition/proof/lemma environments with classic LaTeX styling, KaTeX auto-render for `$...$` and `$$...$$` delimiters, Latin Modern Roman body font, a 900px-wide paper modal, `/api/paper` endpoint serving HTML from KV, and the "Paper" link replacing the current blueprint title link in the node detail panel. All validated with static test content before any AI generation budget is spent.

</domain>

<decisions>
## Implementation Decisions

### Paper Typography
- **D-01:** Classic LaTeX styling for theorem environments — bold "Theorem N" header, italic body text, indented block. QED tombstone symbol at proof end.
- **D-02:** Sequential numbering per paper — Theorem 1, Definition 2, Lemma 3, etc. Single counter shared across all environment types within one paper.
- **D-03:** Open problems (sorry'd theorems) rendered as visually distinct red/amber-bordered blocks with "OPEN PROBLEM" header and difficulty badge. Clearly distinguished from proved theorems.

### Modal Sizing
- **D-04:** Paper modal is 900px max-width (wider than blueprint's 800px). Otherwise inherits the same modal pattern: 85vh max-height, scrollable, dark overlay, close button, rainbow border animation.

### Paper Trigger UX
- **D-05:** Title click in node detail panel opens the paper instead of the blueprint. Blueprint moves to a secondary link below. Paper is the primary content layer — users want the math, not the code view.

### Math Delimiters
- **D-06:** KaTeX auto-render extension for papers — scans the paper HTML for `$...$` (inline) and `$$...$$` (display) delimiters. Loaded from CDN alongside existing KaTeX. This is a different rendering path from blueprints (which use `data-tex` spans). Both coexist.
- **D-07:** DOMPurify sanitizes the paper HTML BEFORE KaTeX auto-render runs. Dollar-sign delimiters survive DOMPurify because they're plain text. This ordering is critical.

### Claude's Discretion
- Font size and line spacing for paper body text (should feel like a readable academic document)
- Specific CSS color values for theorem environment borders/backgrounds (should be consistent with dashboard theme)
- Mobile behavior for the paper modal (existing pattern: full-width at <600px)

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Dashboard Infrastructure
- `dashboard/src/html/shell.js` — Contains `openBlueprint()`, `renderBlueprintMath()`, `openModal()`/`closeModal()`, `renderDetail()` (detail panel), and the blueprint modal HTML. Lines ~102-107 (modal HTML), ~2954-2960 (detail header with blueprint link), ~3208-3214 (blueprint link binding), ~3362-3390 (openBlueprint function), ~3392-3407 (renderBlueprintMath).
- `dashboard/src/styles/base.js` — `.modal-overlay`, `.modal-content`, `.modal-close`, `.modal-body` CSS. Lines ~251-270.
- `dashboard/src/api/routes.js` — `/api/blueprint` route handler (lines ~283-289). Pattern to copy for `/api/paper`.

### Research
- `.planning/research/STACK.md` — KaTeX auto-render extension details, Latin Modern font recommendation
- `.planning/research/PITFALLS.md` — DOMPurify/KaTeX ordering, KaTeX-incompatible LaTeX pitfalls
- `.planning/research/ARCHITECTURE.md` — Full data flow and component boundaries

### External
- KaTeX auto-render extension: `https://cdn.jsdelivr.net/npm/katex@0.16.21/dist/contrib/auto-render.min.js`
- Latin Modern Roman: `https://cdn.jsdelivr.net/npm/lm-web-fonts@latest/style.css` (or similar CDN path)

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- `openModal(id)` / `closeModal(id)` — generic modal open/close system in shell.js
- `.modal-overlay`, `.modal-content`, `.modal-close`, `.modal-body` — full CSS modal system in base.js
- `openBlueprint(filePath)` — fetch + DOMPurify + KaTeX render pipeline — clone and modify for papers
- KaTeX 0.16.21 already loaded lazily from CDN
- DOMPurify already available in shell.js
- `/api/blueprint` route handler — 5-line KV-lookup pattern to replicate

### Established Patterns
- Content stored in Cloudflare KV with namespaced keys (`blueprint:<path>`, `narrative:<path>`)
- HTML content served as-is, sanitized client-side with DOMPurify
- Math rendered client-side with KaTeX after DOMPurify pass
- Modals opened programmatically via `openModal(id)`, closed by overlay click or X button
- Detail panel renders node info via `renderDetail()` function (~line 2930)

### Integration Points
- `renderDetail()` in shell.js — where the "Paper" link replaces the blueprint title link
- Blueprint link binding (~line 3208) — change to call `openPaper()` instead of `openBlueprint()`
- Routes handler in `dashboard/src/api/routes.js` — add `/api/paper` route
- Shell HTML template (~line 102) — add `#paper-modal` alongside existing `#blueprint-modal`
- CSS in `dashboard/src/styles/base.js` — add paper-specific styles (theorem environments, Latin Modern font)

</code_context>

<specifics>
## Specific Ideas

- Papers should look like printed mathematical textbooks — the gold standard is the LaTeX `amsart` or `amsbook` class aesthetic
- Open problems should be immediately visually scannable — a reader skimming the paper should instantly see what's proved vs what's open
- The paper modal should feel like entering a "reading mode" — distinct from the dashboard's graph/live views

</specifics>

<deferred>
## Deferred Ideas

None — discussion stayed within phase scope

</deferred>

---

*Phase: 12-paper-rendering-infrastructure*
*Context gathered: 2026-03-25*
