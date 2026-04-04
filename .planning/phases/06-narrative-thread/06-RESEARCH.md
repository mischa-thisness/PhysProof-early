# Phase 6: Narrative Thread - Research

**Researched:** 2026-04-04
**Domain:** Dashboard UI (Cloudflare Worker, template-literal HTML, CSS-only syntax highlighting, paradigm-data.json integration)
**Confidence:** HIGH

## Summary

Phase 6 writes and renders the narrative left column of the paradigm page -- the manifesto text, traditions cards, inline Lean code snippets, and section transitions that give meaning to the data panels. The narrative column lives inside the existing `.paradigm-narrative` sticky div. Currently this div contains only a hero title, a subtitle (with broken data references -- see findings below), and a freshness timestamp. Phase 6 fills it with the full editorial content.

A critical finding: Phase 5 (validation results) overwrote Phase 4's trust hierarchy renderer and CSS during its implementation. The trust pyramid JS (328 lines) and CSS (260 lines) from commit `ada8fc1c` were entirely removed and replaced with validation-specific code. The `renderParadigmContent` function now shows a placeholder "Phase 6 renders trust pyramid here" for the Trust Hierarchy section. The planner must account for restoring this code alongside the narrative work, or plan it as a prerequisite task.

**Primary recommendation:** Split into 3-4 tasks: (1) fix data access bugs + restore trust hierarchy code, (2) write narrative sections with manifesto content, (3) build traditions cards, (4) implement annotated Lean code snippets with CSS syntax highlighting. Extend `extract-paradigm-data.py` to include `code_snippets` section.

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions
- D-01: Manifesto tone -- bold thesis, builds urgency. "Physics has a trust problem." The methodology isn't just interesting, it's necessary. Provocative but grounded in evidence.
- D-02: Open with the problem -- "Physicists derive, experimentalists measure, but nobody formally VERIFIES the chain." Frame the gap before showing the solution.
- D-03: Narrative flows in the sticky left column alongside the data panels on the right. Each narrative section corresponds to a data section and explains what it means and why it matters.
- D-04: Both inline evidence AND anchor links -- each tradition row includes a live stat from paradigm-data (e.g., "504 proved theorems") AND links to the page section that demonstrates it.
- D-05: Rich cards -- each tradition as a horizontal card with icon/emoji, name, contribution description, PhysProof evidence stat. Visually prominent, not a dry table.
- D-06: Six traditions: Falsificationism (Popper 1934), Constructive Empiricism (van Fraassen 1980), Axiomatic QFT (Wightman 1964), Formal Verification (de Bruijn/Lean), Blinded Analysis (HEP ~2000), Bootstrap Methods (2008+)
- D-07: One snippet per trust level -- maps to the pyramid. Examples: kernel axiom usage (L0), Mathlib import (L1), physics hypothesis/structure (L2-L3), proved theorem (L3), validation proof (L5).
- D-08: CSS class-based syntax highlighting -- ship plain code with class spans (`.lean-kw`, `.lean-type`, `.lean-comment`, `.lean-string`). Theme-aware via CSS custom properties. No client JS.
- D-09: Snippets extracted at build time by the extraction script and included in paradigm-data.json. Each snippet has: code, annotations (line-level comments explaining key parts), trust level, source file path.
- D-10: All data sections support expand/collapse. Default state: section header + summary visible, detail on click.
- D-11: Narrative sections in the left column are always visible (no collapse) -- they're the reading flow.

### Claude's Discretion
- Exact narrative text (Claude writes the manifesto)
- Tradition card icons/emojis
- Which specific Lean functions/theorems to use as snippets
- Snippet annotation content
- Section transition language

### Deferred Ideas (OUT OF SCOPE)
None -- discussion stayed within phase scope.
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| NAR-01 | Scroll-driven narrative flow explaining "empirically-certified formal physics" woven through the data sections | Narrative goes into `.paradigm-narrative` sticky div; requires manifesto text per D-01/D-02, section transitions per D-03 |
| NAR-02 | Research traditions comparison table -- 6 traditions (Popper, van Fraassen, Wightman, de Bruijn, blinded analysis, bootstrap) showing what each contributes and how PhysProof synthesizes them | Rich card layout per D-05; data for inline stats available from paradigm-data.json `axiom_health`, `validation_results`, `trust_hierarchy` |
| NAR-03 | Each tradition row links to live data on the page proving PhysProof implements that tradition | Anchor links to section IDs; stats pulled from paradigm-data.json at render time |
| NAR-04 | Progressive disclosure -- expand/collapse on all data sections, hover for context, details-on-demand | Event delegation via `e.target.closest()` (established pattern); CSS transitions for expand/collapse |
| NAR-05 | Inline annotated Lean code snippets -- 3-5 representative examples showing what formally verified physics actually looks like | CSS class-based highlighting per D-08; snippets in paradigm-data.json per D-09; 5 candidate snippets identified below |
</phase_requirements>

## Standard Stack

This phase uses the existing dashboard stack. No new libraries needed.

### Core
| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| Cloudflare Workers | n/a | Runtime (already deployed) | Existing dashboard infrastructure |
| HTML template literals | n/a | UI rendering (established pattern) | All views in shell.js use string concatenation |

### Supporting
| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| Python 3.x | system | extract-paradigm-data.py extension | Build-time snippet extraction |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| CSS class-based highlighting | Prism.js / highlight.js | D-08 explicitly rules out client JS; CSS classes are lighter, theme-aware, and sufficient for ~20-line Lean snippets |
| Manual snippet embedding | Dynamic extraction | D-09 requires build-time extraction; keeps snippets current with codebase |

## Architecture Patterns

### Current Paradigm Page Structure
```
<div class="paradigm-view">                  <!-- 2fr / 3fr grid -->
  <div class="paradigm-narrative">           <!-- LEFT: sticky, scrolls internally -->
    <h1 class="paradigm-hero-title">...</h1>
    <p class="paradigm-hero-subtitle">...</p>
    <div class="paradigm-freshness">...</div>
    <!-- Phase 6 adds: manifesto sections, traditions cards, snippets -->
  </div>
  <div class="paradigm-data-panels">         <!-- RIGHT: scrolls freely -->
    buildContentSection('Validation Results', ...)   <!-- Phase 5: WORKING -->
    buildContentSection('Trust Hierarchy', ...)       <!-- Phase 4: REMOVED, needs restore -->
    buildContentSection('Empirical Coverage', ...)    <!-- Placeholder -->
    buildContentSection('Axiom Health', ...)           <!-- Placeholder -->
  </div>
</div>
```

### Pattern 1: Narrative Section Builder
**What:** A helper function analogous to `buildContentSection` but for the left column.
**When to use:** Each narrative section (intro, traditions, per-data-section commentary, snippets).
**Example:**
```javascript
function buildNarrativeSection(id, heading, bodyHtml) {
  return '<div class="paradigm-narrative-section" id="nar-' + id + '">'
    + (heading ? '<h2 class="paradigm-narrative-heading">' + heading + '</h2>' : '')
    + '<div class="paradigm-narrative-body">' + bodyHtml + '</div>'
    + '</div>';
}
```

### Pattern 2: Inline Stats from Data
**What:** Pull live numbers from the fetched paradigm-data into narrative text.
**When to use:** Tradition cards (D-04) and contextual claims.
**Example:**
```javascript
var doneCount = data.axiom_health ? data.axiom_health.done_count : 0;
var testCount = data.validation_results ? data.validation_results.length : 0;
// Use in template: doneCount + ' proved theorems'
```

### Pattern 3: CSS-Only Lean Syntax Highlighting (D-08)
**What:** Pre-annotated code with class spans, styled by CSS custom properties.
**When to use:** All inline code snippets.
**Example:**
```html
<pre class="lean-code"><code>
<span class="lean-kw">theorem</span> <span class="lean-name">tsirelson_bound</span> :
    <span class="lean-num">2</span> * Real.sqrt <span class="lean-num">2</span> = Real.sqrt <span class="lean-num">8</span>
    <span class="lean-op">/\</span> <span class="lean-num">2</span> < <span class="lean-num">2</span> * Real.sqrt <span class="lean-num">2</span> := <span class="lean-kw">by</span>
  <span class="lean-tactic">constructor</span>
</code></pre>
```

### Anti-Patterns to Avoid
- **Template literal backticks in code blocks:** The entire shell.js is inside a template literal exported from the worker. Backtick characters in Lean code snippets (which are unlikely but possible in string literals) must use `String.fromCharCode(96)` or be avoided. The snippets should use HTML entities or be pre-escaped in paradigm-data.json.
- **Apostrophe escaping failure:** Per CLAUDE.md, use `\\u0027` not `\\'` in template literals. The narrative has many apostrophes (can't, it's, Wheeler's, etc.). Every one must be `\\u0027`.
- **Direct string concatenation of long prose:** Break narrative text into small concatenation segments to maintain readability and ease editing.
- **Overwriting existing event delegation:** The paradigm view already has a click listener for `.val-card-header`. New click handlers (for traditions, snippets, expand/collapse) should extend the SAME delegation function, not add new `addEventListener` calls.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Lean syntax tokenizer | Client-side lexer | Pre-annotated spans in paradigm-data.json | D-08: no client JS; build-time extraction is simpler and faster |
| Narrative prose management | Inline HTML strings | Structured narrative object with sections | Maintainability; prose edits shouldn't require hunting through 10K-line shell.js |
| Section anchor scrolling | Custom scroll handler | `scrollIntoView({ behavior: 'smooth' })` | Standard browser API, works everywhere |
| Theme-aware code colors | Inline style switching | CSS custom properties + `light-dark()` | Established pattern in theme.js |

## Common Pitfalls

### Pitfall 1: Apostrophe Escaping (CRITICAL)
**What goes wrong:** Narrative prose contains many apostrophes. Using `\'` instead of `\\u0027` causes a blank page because the template literal is broken at the worker level.
**Why it happens:** Natural English writing uses apostrophes in contractions (can't, it's, doesn't, we're, etc.).
**How to avoid:** Every apostrophe in narrative text MUST be `\\u0027`. Search-and-replace after writing prose. Also applies to any right single quotes in possessives (Wheeler\\u0027s).
**Warning signs:** Blank paradigm page after deploy; `wrangler dev` showing syntax error.

### Pitfall 2: Data Access Path Mismatch (EXISTING BUG)
**What goes wrong:** The current `renderParadigmContent` accesses `data.validation.summary.total_tests`, `data.axiom_health.summary.done`, and `data.generated_at` -- but the actual data has `data.validation_results` (array, length = test count), `data.axiom_health.done_count` (flat key), and `data.meta.generated_at`.
**Why it happens:** The Phase 3 stub was written before the data schema was finalized; Phase 5 did not fix the data paths when it added validation rendering.
**How to avoid:** Fix the data access paths as the first task. Use the verified schema:
```
data.validation_results.length     -- number of validation test files
data.axiom_health.done_count       -- proved theorem count  
data.axiom_health.sorry_count      -- open sorry count
data.meta.generated_at             -- ISO timestamp
data.trust_hierarchy.levels        -- L0-L5 array
data.trust_hierarchy.total_declarations  -- total
```
**Warning signs:** Subtitle text shows only "Every claim backed by live data..." with no counts.

### Pitfall 3: Trust Hierarchy Code Regression
**What goes wrong:** Phase 4 built a complete trust hierarchy renderer (pyramid + slide panel + drill-down, ~328 lines JS + ~260 lines CSS). Phase 5's implementation overwrote all of it, replacing it with validation-specific code and a placeholder string.
**Why it happens:** Phase 5 likely did a full-file rewrite of the paradigm section rather than surgical insertion.
**How to avoid:** Restore Phase 4 code from git commit `ada8fc1c`. The functions to restore: `renderTrustHierarchy`, `buildPyramidLevel`, `buildTrustMiniBar`, `buildTrustFullBar`, `buildDeclEntryHtml`, `buildPhaseGroupHtml`, `openTrustPanel`, `closeTrustPanel`, plus all `trust-pyramid-*` and `trust-slide-*` CSS classes.
**Warning signs:** "Phase 6 renders trust pyramid here" placeholder still visible.

### Pitfall 4: Sticky Column Overflow
**What goes wrong:** The narrative column is `position: sticky` with `max-height: calc(100vh - 60px)` and `overflow-y: auto`. If narrative content is too long, it becomes a separate scrollable area. This is fine but the internal scroll must feel natural, not trap the user.
**Why it happens:** Phase 6 adds substantial content (manifesto + traditions + snippets) to a column that currently has ~3 lines.
**How to avoid:** Test scroll behavior after content is added. Consider whether the sticky column needs a scroll indicator or subtle bottom fade. On mobile (<768px), the sticky behavior is disabled (position: static) so overflow is not an issue.
**Warning signs:** Long narrative column showing scrollbar on desktop; user unable to scroll the right panel independently.

### Pitfall 5: Template Literal Length
**What goes wrong:** Adding 100+ lines of narrative prose as string concatenation in shell.js makes the file harder to maintain and increases risk of syntax errors.
**Why it happens:** All views are inline in shell.js (already 10,640 lines).
**How to avoid:** Structure the narrative as a data object or separate function that returns sections, rather than inlining all prose directly in `renderParadigmContent`. Keep prose segments short (3-5 lines per concatenation block). Consider a `buildNarrativeContent(data)` function that encapsulates all narrative HTML generation.
**Warning signs:** shell.js becomes difficult to edit; prose changes require careful escaping.

## Code Examples

### Verified: Current renderParadigmContent Structure (shell.js:6547-6594)
```javascript
// Source: dashboard/src/html/shell.js:6547
function renderParadigmContent(content, data) {
  var doneCount = 0;
  var openCount = 0;
  var validationCount = 0;
  var generatedAt = '';

  // BUG: These paths do not match actual data schema
  if (data.validation && data.validation.summary) {        // should be: data.validation_results
    validationCount = data.validation.summary.total_tests;  // should be: data.validation_results.length
  }
  if (data.axiom_health && data.axiom_health.summary) {     // should be: data.axiom_health.done_count
    doneCount = data.axiom_health.summary.done;
  }
  if (data.generated_at) {                                  // should be: data.meta.generated_at
    generatedAt = data.generated_at;
  }

  content.innerHTML = '<div class="paradigm-view">'
    + '<div class="paradigm-narrative">'
    + '<h1 class="paradigm-hero-title">Empirically-Certified Formal Physics</h1>'
    + '<p class="paradigm-hero-subtitle">' + subtitleText + '</p>'
    + freshness
    + '</div>'                    // <-- NARRATIVE ENDS HERE (Phase 6 expands this)
    + '<div class="paradigm-data-panels">'
    + buildContentSection('Validation Results', 'trust-proved', renderValidationResults(data))
    + buildContentSection('Trust Hierarchy', 'trust-kernel',
        'Loaded \u2014 Phase 6 renders trust pyramid here')  // BUG: should call renderTrustHierarchy
    + buildContentSection('Empirical Coverage', 'trust-mathlib', '...')
    + buildContentSection('Axiom Health', 'trust-sorry', '...')
    + '</div>'
    + '</div>';
}
```

### Verified: Existing CSS for Narrative (paradigm.js:136-156)
```css
/* Source: dashboard/src/styles/paradigm.js:136 */
.paradigm-hero-title {
  font-size: 28px;
  font-weight: 800;
  color: var(--heading-color);
  line-height: 1.2;
  margin: 0 0 16px;
}
.paradigm-hero-subtitle {
  font-size: 15px;
  color: var(--text2);
  line-height: 1.6;
  margin: 0 0 24px;
}
.paradigm-narrative-section {
  margin-bottom: 24px;
}
```

### Verified: Apostrophe Escaping Pattern (shell.js:3835)
```javascript
// Source: dashboard/src/html/shell.js:3835
if (n.instance_sorrys > 0) reasons.push(
  n.instance_sorrys + ' sorry\\u0027d instance'
  + (n.instance_sorrys > 1 ? 's' : '')
);
```

### Verified: Event Delegation Pattern (shell.js:6586-6593)
```javascript
// Source: dashboard/src/html/shell.js:6586
content.addEventListener('click', function(e) {
  var valCardHeader = e.target.closest('.val-card-header');
  if (valCardHeader) {
    toggleValidationCard(valCardHeader, data);
    return;
  }
  // Phase 6 adds more: .tradition-card, .snippet-toggle, etc.
});
```

## Lean Snippet Candidates (NAR-05, D-07)

Research identified these 5 snippets, one per trust level, as the strongest candidates for the narrative. Each was verified by reading the actual source file.

### L0 -- Kernel Trust (Lean type checker guarantees)
**File:** Not a specific file -- this is about what the kernel itself guarantees.
**Recommended:** A conceptual snippet showing `#check` on a core type:
```lean
-- The Lean kernel type-checks this declaration.
-- No sorry. No escape. The proof is VERIFIED.
#check @inner_self_nonneg  -- from Mathlib
-- inner_self_nonneg : 0 <= inner x x
```
**Annotation:** "The kernel verifies every type. This is not a runtime check. This is the compiler refusing to accept anything it cannot prove."

### L1 -- Mathlib (328 reusable theorems)
**File:** `PhysProof/Validation/Consistency.lean`
**Recommended snippet:**
```lean
import Mathlib.Order.Bounds.Basic
import Mathlib.Topology.MetricSpace.Basic

-- Mathlib's Set.Icc_subset_Icc_iff gives us:
-- [v-u, v+u] subset [lo, hi]  iff  lo <= v-u  and  v+u <= hi
-- Two scalar inequalities. Closeable by norm_num.
theorem consistentWith_Icc_iff (m : Measurement) (lo hi : Q) :
    m.consistentWith (Set.Icc lo hi)
    <-> lo <= m.value - m.uncertainty
      /\ m.value + m.uncertainty <= hi
```
**Annotation:** "Mathlib provides 300,000+ theorems. We import the ones we need and Lean type-checks the connection."

### L2-L3 -- Physics Hypothesis (the Wightman axioms)
**File:** `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean:378`
**Recommended snippet (abbreviated):**
```lean
structure WightmanTheory (FieldIndex : Type*) [Fintype FieldIndex]
    (H : Type*) [InnerProductSpace C H] [CompleteSpace H] where
  separable : SeparableSpace H                    -- W0: Hilbert space
  vacuum : H                                       -- W1: vacuum exists
  vacuum_norm : ||vacuum|| = 1                     -- W1: normalized
  poincareRep : PoincareCover -> (H ->L[C] H)     -- W2: symmetry
  vacuum_invariant : forall g, poincareRep g vacuum = vacuum
  -- ... 7 axioms total, each type-checked
  hasMassGap : exists m > 0, ...                   -- THE question
```
**Annotation:** "Every axiom has a precise type. sorry means 'not yet proved' -- the type checker tracks what is missing."

### L3 -- Proved Theorem (sorry-free)
**File:** `PhysProof/Physics/Quantum/BellTheorem.lean:291`
**Recommended snippet:**
```lean
-- Tsirelson's bound (1980): quantum mechanics allows
-- correlations up to 2*sqrt(2) -- exceeding classical limit of 2.
-- This is PROVED. No sorry. Lean verified every step.
theorem tsirelson_bound :
    2 * Real.sqrt 2 = Real.sqrt 8
    /\ 2 < 2 * Real.sqrt 2 := by
  constructor
  . rw [show (8 : R) = 4 * 2 from by norm_num]
    rw [Real.sqrt_mul (by norm_num : (4 : R) >= 0)]
    ...
  . linarith [Real.sqrt_lt_sqrt ...]
```
**Annotation:** "504 theorems like this. Each one type-checked from axioms to conclusion. No human review needed -- the kernel IS the reviewer."

### L5 -- Validation (experiment meets theory)
**File:** `PhysProof/Validation/BellTest.lean:157`
**Recommended snippet:**
```lean
-- Hensen et al., Nature 526, 682-686 (2015)
-- Loophole-free Bell test: S = 2.42 +- 0.20
def hensen2015 : Measurement where
  experimentName := "Hensen 2015 loophole-free Bell test"
  source := "Hensen et al., Nature 526, 682-686 (2015)"
  doi := "10.1038/nature15759"
  value := 242 / 100       -- S = 2.42
  uncertainty := 20 / 100  -- +- 0.20

-- PROVED: this measurement violates the classical bound
theorem hensen_violates_lhv :
    not (hensen2015.consistentWith (Set.Icc 0 2)) := ...
```
**Annotation:** "The measurement data IS Lean code. The proof that it violates classical bounds IS type-checked. Every number traces to a DOI."

## Paradigm Data Schema for Snippets (D-09)

The extraction script (`scripts/extract-paradigm-data.py`) needs a new `extract_code_snippets()` function. Recommended schema for the `code_snippets` key in paradigm-data.json:

```json
{
  "code_snippets": [
    {
      "id": "tsirelson_bound",
      "trust_level": 3,
      "trust_label": "Proved Theorem",
      "source_file": "PhysProof/Physics/Quantum/BellTheorem.lean",
      "line_start": 291,
      "code": "theorem tsirelson_bound :\n    2 * Real.sqrt 2 = ...",
      "annotations": [
        { "line": 1, "text": "The theorem statement -- what we are proving" },
        { "line": 4, "text": "The proof -- every step type-checked by the Lean kernel" }
      ]
    }
  ]
}
```

The extraction script should read the specific source files and extract the pre-selected snippets (hardcoded paths + line ranges, not dynamic discovery). The snippet text should be pre-escaped for HTML embedding (angle brackets, ampersands). Syntax highlighting spans should be added at extraction time, not at render time.

## CSS Syntax Highlighting Classes (D-08)

New CSS classes needed in paradigm.js:

```css
/* Lean syntax highlighting -- theme-aware */
.lean-code {
  font-family: 'JetBrains Mono', 'SF Mono', 'Fira Code', monospace;
  font-size: 12px;
  line-height: 1.6;
  background: var(--bg2);
  border: 1px solid var(--border);
  border-radius: 6px;
  padding: 12px 16px;
  overflow-x: auto;
  white-space: pre;
}
.lean-kw      { color: light-dark(#7b3294, #b48ead); }  /* keywords: theorem, def, by, structure */
.lean-type    { color: light-dark(#1a6e6e, #2aa198); }  /* types: same as --trust-mathlib */
.lean-name    { color: var(--heading-color); font-weight: 600; }  /* declaration names */
.lean-comment { color: var(--text3); font-style: italic; }
.lean-string  { color: light-dark(#4a8c3f, #73c055); }  /* strings: same as --trust-proved */
.lean-num     { color: light-dark(#b8860b, #daa520); }  /* numbers: same as --trust-sorry */
.lean-tactic  { color: light-dark(#7b3294, #b48ead); opacity: 0.85; }  /* tactic keywords */
.lean-op      { color: var(--text2); }  /* operators */

/* Annotation callouts */
.lean-annotation {
  font-family: inherit;  /* back to body font */
  font-size: 13px;
  color: var(--text2);
  border-left: 2px solid var(--trust-mathlib);
  padding: 4px 0 4px 12px;
  margin: 4px 0;
  font-style: normal;
}
```

## Tradition Cards Design (D-05, D-06)

Six traditions, each as a horizontal card. Data from CONTEXT.md D-06:

| Tradition | Year | Key Contribution | PhysProof Evidence | Anchor |
|-----------|------|------------------|-------------------|--------|
| Falsificationism (Popper) | 1934 | Theories must make falsifiable predictions | N validation tests, M pass/fail | #validation-results |
| Constructive Empiricism (van Fraassen) | 1980 | Empirical adequacy over truth | Coverage: X% physics nodes grounded | #empirical-coverage |
| Axiomatic QFT (Wightman) | 1964 | Rigorous mathematical foundations | 7 Wightman axioms formalized | #trust-hierarchy |
| Formal Verification (de Bruijn/Lean) | 1968+ | Machine-checked proofs | N proved theorems, 0 trust gap | #trust-hierarchy |
| Blinded Analysis (HEP) | ~2000 | Avoid confirmation bias in analysis | Validation files before theory proofs | #validation-results |
| Bootstrap Methods | 2008+ | Self-consistency constrains physics | Axiom health: N contagion chains tracked | #axiom-health |

Stats pulled from paradigm-data at render time:
- `data.axiom_health.done_count` -- proved theorem count
- `data.axiom_health.sorry_count` -- open sorry count
- `data.validation_results.length` -- validation file count
- `data.axiom_health.contagion_chains` -- contagion chain count
- `data.empirical_coverage.coverage_percent` -- coverage percentage
- `data.trust_hierarchy.total_declarations` -- total declaration count

## Phase 4 Code to Restore

The trust hierarchy code from commit `ada8fc1c` must be restored. Key components:

**JS functions (328 lines, shell.js):**
- `renderTrustHierarchy(data)` -- builds pyramid + slide panel HTML
- `buildPyramidLevel(level, visualIndex)` -- clip-path pyramid segments
- `buildTrustMiniBar(byStatus, total)` -- inline health bars
- `buildTrustFullBar(byStatus, total)` -- full-width bars in panel
- `buildDeclEntryHtml(decl)` -- individual declaration rendering
- `buildPhaseGroupHtml(phaseName, declarations)` -- lazy-render groups
- `openTrustPanel(levelNum)` -- slide panel with declarations
- `closeTrustPanel()` -- close + cleanup
- `TRUST_COLOR_MAP`, `TRUST_COLOR_VAR`, `PHASE_LABELS` -- constants
- `_trustLevelsCache`, `_trustPanelKeyHandler` -- state

**CSS classes (260 lines, paradigm.js section I):**
- `.trust-pyramid`, `.trust-pyramid-level`, `.trust-pyramid-level-inner`
- `.trust-pyramid-name`, `.trust-pyramid-right`, `.trust-pyramid-count`
- `.trust-mini-bar`, `.trust-full-bar`
- `.trust-slide-scrim`, `.trust-slide-panel`, `.trust-slide-panel-header`
- `.trust-slide-panel-body`, `.trust-slide-panel-close`
- `.trust-phase-group`, `.trust-phase-group-header`, `.trust-phase-group-body`
- `.trust-decl-entry`, `.trust-decl-summary`, `.trust-decl-name`
- `.trust-decl-badge`, `.trust-decl-desc`, `.trust-decl-detail`

**Integration point:** Replace placeholder string in `renderParadigmContent`:
```javascript
// FROM:
buildContentSection('Trust Hierarchy', 'trust-kernel',
  'Loaded \u2014 Phase 6 renders trust pyramid here')
// TO:
buildContentSection('Trust Hierarchy', 'trust-kernel',
  renderTrustHierarchy(data))
```

**Recovery command:**
```bash
git show ada8fc1c:dashboard/src/html/shell.js > /tmp/phase4-shell.js
git show ada8fc1c:dashboard/src/styles/paradigm.js > /tmp/phase4-paradigm.js
# Then surgically extract the trust hierarchy functions and CSS
```

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| Prism.js for syntax highlighting | CSS class-based (no JS) | Modern trend, esp. for small snippets | Lighter, theme-aware, no flash of unstyled code |
| Long-form narrative as static HTML | Data-driven narrative with inline live stats | This project | Narrative stays current with codebase state |

## Open Questions

1. **Sticky column scroll UX**
   - What we know: The narrative column is sticky with internal scroll. Adding manifesto + traditions + snippets will make it substantially longer than the viewport.
   - What is unclear: Whether internal scrolling feels natural on all browsers, especially Firefox.
   - Recommendation: Test on deployment. Consider a subtle bottom gradient fade to indicate more content below.

2. **Snippet freshness**
   - What we know: Snippets are extracted at build time from specific file:line ranges. If source code changes (e.g., tsirelson_bound proof gets refactored), the snippet in paradigm-data.json goes stale.
   - What is unclear: How often snippet source lines shift.
   - Recommendation: Use named anchors (grep for theorem name, not line numbers) in the extraction script. Fall back to a hardcoded version if the source pattern is not found.

3. **Phase 4 restore scope**
   - What we know: ~590 lines of code need restoration. The code was tested and working at commit `ada8fc1c`.
   - What is unclear: Whether Phase 5's validation code introduced any naming conflicts with Phase 4's code.
   - Recommendation: Restore Phase 4 code as the first task, then run `wrangler dev` to verify both pyramid and validation work together before adding narrative content.

## Validation Architecture

### Test Framework
| Property | Value |
|----------|-------|
| Framework | Dashboard smoke test (Puppeteer) |
| Config file | `tests/package.json` |
| Quick run command | `node tests/dashboard-smoke.js` |
| Full suite command | `node tests/dashboard-smoke.js` (single test) |

### Phase Requirements -> Test Map
| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| NAR-01 | Narrative sections render in left column | smoke | `node tests/dashboard-smoke.js` + manual visual | Wave 0: extend smoke test |
| NAR-02 | Traditions cards visible with 6 entries | smoke | Assert `.tradition-card` count === 6 | Wave 0 |
| NAR-03 | Tradition card links scroll to data sections | manual | Click test in browser | manual-only |
| NAR-04 | Expand/collapse on data sections | smoke | Assert `.val-card-header` clickable (existing) | Existing |
| NAR-05 | Code snippets render with syntax highlighting | smoke | Assert `.lean-code` elements present | Wave 0 |

### Sampling Rate
- **Per task commit:** `node tests/dashboard-smoke.js`
- **Per wave merge:** `node tests/dashboard-smoke.js` + manual visual check of `/paradigm`
- **Phase gate:** Smoke test green + visual review before `/gsd:verify-work`

### Wave 0 Gaps
- [ ] Extend `tests/dashboard-smoke.js` to check `.paradigm-narrative` has content (not just hero)
- [ ] Add assertion for `.tradition-card` count (>= 6)
- [ ] Add assertion for `.lean-code` elements (>= 1)

## Project Constraints (from CLAUDE.md)

- Template literal escaping: Use `\\u0027` for apostrophes, never `\\'` (causes blank page)
- Dashboard smoke test: Run `node tests/dashboard-smoke.js` before and after every dashboard edit
- Never overwrite hand-crafted SVG files
- HTML template literal editing: Never use regex-based string replacement
- After dashboard changes: verify with `wrangler dev` before deploy

## Sources

### Primary (HIGH confidence)
- `dashboard/src/html/shell.js` -- current paradigm renderer (lines 6547-6611), validation renderer (lines 6484-6540), event delegation pattern
- `dashboard/src/styles/paradigm.js` -- current 412-line CSS (sections A-O: shimmer, grid, sections, hero, trust colors, validation)
- `dashboard/src/styles/theme.js` -- 6 trust color CSS custom properties (lines 159-164)
- `dashboard/src/styles/paper.js` -- PAPER_CSS prose styling (102 lines, Latin Modern font, theorem environments)
- `scripts/extract-paradigm-data.py` -- 932-line extraction script, 7 extract functions, no snippet support yet
- `.paradigm-data.json` -- live data: 7 top-level keys (trust_hierarchy, validation_results, empirical_coverage, axiom_health, sparkline, nodes, meta)
- Git commit `ada8fc1c` -- Phase 4 trust hierarchy code (328 lines JS + 260 lines CSS, fully functional, removed by Phase 5)

### Secondary (MEDIUM confidence)
- `PhysProof/Physics/Quantum/BellTheorem.lean` -- tsirelson_bound (line 291), bells_theorem (line 312), sorry-free
- `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean` -- WightmanTheory structure (line 378)
- `PhysProof/Validation/BellTest.lean` -- hensen2015 measurement (line 157), hensen_violates_lhv theorem (line 213)
- `PhysProof/Validation/Consistency.lean` -- consistentWith_Icc_iff pattern

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH -- no new libraries, existing patterns fully understood
- Architecture: HIGH -- current code structure mapped line-by-line, data schema verified against actual JSON
- Pitfalls: HIGH -- apostrophe escaping documented in CLAUDE.md, data access bugs verified empirically, Phase 4 regression confirmed via git diff
- Code examples: HIGH -- all examples drawn from current source files with line numbers
- Snippet candidates: MEDIUM -- snippets identified from source but exact formatting and annotation content is Claude's discretion

**Research date:** 2026-04-04
**Valid until:** 2026-04-18 (stable dashboard code, schema unlikely to change unless Phase 7/8 run first)
