# Phase 6: Narrative Journey - Research

**Researched:** 2026-03-27
**Domain:** Scrollytelling UX, KaTeX math rendering, Cloudflare Worker client-side JS architecture
**Confidence:** HIGH

## Summary

Phase 6 transforms the `/data` view from a flat dashboard of summary cards, claim cards, and dataset grids into a guided scrollytelling narrative. The current `renderDataView()` function (shell.js lines 4801-4946) builds 6 sections: hero, proof progress (claim cards), summary grid, mass gap pipeline, validation engine, live API panel, mass gap connection, and methodology. The new implementation refactors this into a linear scroll-driven journey through 4 claims, each with 5 stages triggered by Scrollama.js.

The existing codebase already has: (1) KaTeX CSS pre-loaded in the HTML head and lazy JS loading via `ensureKatexAutoRender()`, (2) 4 claim cards with rich evidence data in `renderProofProgress()` (lines 4956-5128), (3) all physics datasets in `PHYS_DATASETS` and `MASSGAP_PIPELINE` injected server-side, (4) a mature SPA routing system (`VIEW_IDS` maps `/data` to the `data` view), (5) event delegation pattern for interactive elements, and (6) 1,014 lines of existing data view CSS in `data.js`. The key architectural insight is that this is a **refactor of existing content into a new layout**, not new data acquisition -- all the claim text, evidence items, and dataset references already exist in the `claims` array inside `renderProofProgress()`.

**Primary recommendation:** Refactor `renderDataView()` to emit Scrollama-compatible step elements for each claim's 5 stages. Load Scrollama from CDN (5KB). Reuse the existing `claims` array data structure. Use the existing `ensureKatexAutoRender()` pattern for math rendering in proof snippets. Keep all existing sections available below the narrative as secondary content.

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions
- **D-01:** 4 claim cards as the default view: Mass Gap, Bell Nonlocality, Bekenstein Bound, Spectral Theory. Each is a self-contained story.
- **D-02:** Each claim progresses through 5 stages on scroll: (1) Theorem statement in plain language, (2) Expandable Lean proof snippet with KaTeX, (3) Testable prediction derived from the theorem, (4) Experimental data appearing with animations, (5) Verdict with pass/fail indicator and accessible explanation.
- **D-03:** Scrollama.js (5KB from CDN) drives the scroll-triggered progression. Each stage is a "step" in the Scrollama sense.
- **D-04:** KaTeX loaded from CDN for math rendering. Lean proof snippets are pre-formatted HTML with KaTeX-rendered formulas. No live Lean server.
- **D-05:** Proof snippets are expandable (click to toggle) -- collapsed by default to keep the narrative flowing for non-physicists.
- **D-06:** Data points appear with CSS transitions (fade-in + slide-up) as the user scrolls into the experiment section. Use IntersectionObserver or Scrollama triggers.
- **D-07:** Respect `prefers-reduced-motion` -- disable animations when OS preference is set.
- **D-08:** Claim cards pull data from the bundled `PHYS_DATASETS` (Phase 5 fallback data). Live data from `/api/data/` endpoints enhances freshness when available.
- **D-09:** The existing `renderDataView()` function is refactored -- the narrative becomes the default view, with the existing dataset browser becoming the "explorer mode" (Phase 8).
- **D-10:** Each verdict shows: green checkmark + "Nature obeys the bound. Lean proved it. Experiments confirm it." for passing claims. Red X + specific explanation for any future claims that don't pass. Plain language for non-physicists.

### Claude's Discretion
- Exact Scrollama configuration (offset, step selectors, debug mode)
- KaTeX CDN URL and version
- CSS animation timing and easing
- How to structure the HTML for each claim card
- Whether to lazy-load KaTeX only when proof snippets are expanded
- Transition between narrative mode and existing data view

### Deferred Ideas (OUT OF SCOPE)
None -- discussion stayed within phase scope
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| NAR-01 | 4+ claim cards (mass gap, Bell nonlocality, Bekenstein, spectral theory) each with theorem -> proof -> prediction -> experiment -> verdict flow | Existing `claims` array in `renderProofProgress()` already has all 4 claims with evidence data. Refactor into 5-stage flow per claim. |
| NAR-02 | Scrollytelling progression through each claim using Scrollama.js | Scrollama 3.2.0 from CDN (5KB). Setup: `.setup({ step: '.narrative-step', offset: 0.5, progress: true })`. Each stage is a `.narrative-step` element. |
| NAR-03 | Expandable Lean proof snippets with KaTeX-rendered mathematics | KaTeX 0.16.21 already loaded (CSS in head, JS lazy via `ensureKatexAutoRender()`). Use `<details>` for expand/collapse. Pre-format proof snippets as HTML with `data-tex` attributes. |
| NAR-04 | Experimental data points appearing with animated transitions as user scrolls | CSS transitions: `opacity 0 -> 1`, `transform: translateY(20px) -> 0` with 300ms duration. Scrollama `onStepEnter` triggers `.visible` class addition. `prefers-reduced-motion` check disables transitions. |
| NAR-05 | Verdict display -- green checkmark with "Nature obeys the bound. Lean proved it. Experiments confirm it." | Verdict stage in each claim. Green checkmark for passing, red X for failing. Plain-language explanation. Use existing `--green` and `--red` CSS variables. |
| NAR-06 | Accessible to a curious non-physicist -- plain language explanations alongside formal statements | Each stage starts with a plain-language sentence before any math. Proof snippets collapsed by default. Verdicts in everyday language. ARIA roles on scroll sections. |
</phase_requirements>

## Standard Stack

### Core
| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| Scrollama | 3.2.0 | Scroll-triggered step progression | 5KB, zero deps, uses IntersectionObserver. The Pudding's standard tool. Verified via npm/CDN. |
| KaTeX | 0.16.21 | Math formula rendering in proof snippets | Already in the project (CSS preloaded, JS lazy-loaded). Fastest math renderer. |

### Supporting
| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| DOMPurify | 3.2.4 | Sanitize any dynamic HTML content | Already loaded via CDN in HTML head. Use for any user-facing dynamic content. |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| Scrollama | Manual IntersectionObserver | More code, need to handle edge cases Scrollama solves (resize, threshold, debug). Not worth it for 5KB. |
| KaTeX | MathJax | Already using KaTeX; MathJax is 6x heavier. No reason to switch. |
| CSS transitions | D3 transitions | D3 not needed for this phase -- simple fade/slide animations are pure CSS. D3 transitions are for the later visualization phases. |

**Installation:**
```html
<!-- In HTML_HEAD section of shell.js (add after DOMPurify script) -->
<script defer src="https://cdn.jsdelivr.net/npm/scrollama@3.2.0/build/scrollama.min.js"></script>
```

**Version verification:**
- Scrollama 3.2.0: Current on npm (published 2023-04-10, stable, no breaking changes since)
- KaTeX 0.16.21: Already in use at this exact version throughout the codebase

## Architecture Patterns

### Recommended Refactoring Approach

The key insight: `renderDataView()` currently builds HTML as one giant string and sets `content.innerHTML`. The refactored version still does this (maintaining the established pattern), but the HTML structure changes from a flat list of sections to a series of scroll-driven claim blocks.

```
renderDataView()
  |
  +-- Hero section (brief intro, kept simple)
  |
  +-- FOR EACH CLAIM (Mass Gap, Bell, Bekenstein, Spectral):
  |     |
  |     +-- .narrative-claim (sticky container)
  |     |     |
  |     |     +-- .narrative-graphic (sticky visualization panel)
  |     |     |     Stays fixed while text scrolls past.
  |     |     |     Updates content based on active step.
  |     |     |
  |     |     +-- .narrative-steps (scrolling text column)
  |     |           |
  |     |           +-- .narrative-step[data-stage="theorem"]
  |     |           +-- .narrative-step[data-stage="proof"]
  |     |           +-- .narrative-step[data-stage="prediction"]
  |     |           +-- .narrative-step[data-stage="experiment"]
  |     |           +-- .narrative-step[data-stage="verdict"]
  |     |
  +-- Existing content below (summary grid, pipeline, datasets -- secondary)
  |
  +-- initScrollama() called AFTER innerHTML is set
```

### Pattern 1: Scrollama Integration in SPA
**What:** Initialize Scrollama after DOM is rendered, not at page load
**When to use:** Whenever the data view is rendered/re-rendered
**Example:**
```javascript
// Source: Scrollama GitHub README + Pudding implementation patterns
function initScrollama() {
  if (!window.scrollama) return; // CDN not loaded yet

  // One Scrollama instance per claim
  document.querySelectorAll('.narrative-claim').forEach(function(claimEl) {
    var scroller = scrollama();
    scroller
      .setup({
        step: claimEl.querySelectorAll('.narrative-step'),
        offset: 0.5,
        progress: true,
        debug: false
      })
      .onStepEnter(function(response) {
        // response = { element, index, direction }
        var stage = response.element.getAttribute('data-stage');
        var graphic = claimEl.querySelector('.narrative-graphic');
        updateGraphic(graphic, stage, response.index);
        response.element.classList.add('is-active');
      })
      .onStepExit(function(response) {
        response.element.classList.remove('is-active');
      });
  });
}
```

### Pattern 2: Sticky Graphic Panel
**What:** A fixed panel that updates as the user scrolls through steps
**When to use:** Each claim has a "graphic" area that shows the relevant visualization for the current stage
**Example:**
```css
.narrative-claim {
  position: relative;
  display: flex;
  gap: 24px;
}
.narrative-graphic {
  position: sticky;
  top: 80px; /* below header */
  height: calc(100vh - 120px);
  width: 45%;
  flex-shrink: 0;
}
.narrative-steps {
  width: 55%;
}
.narrative-step {
  min-height: 60vh; /* enough scroll distance per step */
  padding: 40px 0;
  opacity: 0.3;
  transition: opacity 0.4s ease;
}
.narrative-step.is-active {
  opacity: 1;
}
@media (prefers-reduced-motion: reduce) {
  .narrative-step {
    opacity: 1;
    transition: none;
  }
}
```

### Pattern 3: KaTeX Lazy Loading for Proof Snippets
**What:** Load KaTeX JS only when a proof snippet is first expanded
**When to use:** Proof snippets are collapsed by default; no need to parse all math upfront
**Recommendation:** Lazy-load KaTeX when first proof `<details>` is opened.
**Example:**
```javascript
// Reuse existing ensureKatexAutoRender pattern from shell.js line 3543
function onProofExpand(detailsEl) {
  if (detailsEl.hasAttribute('data-katex-rendered')) return;
  ensureKatexAutoRender(function() {
    renderMathInElement(detailsEl, {
      delimiters: [
        { left: '$$', right: '$$', display: true },
        { left: '$', right: '$', display: false }
      ],
      throwOnError: false
    });
    detailsEl.setAttribute('data-katex-rendered', 'true');
  });
}
```

### Pattern 4: Mobile Layout (Stacked, No Sticky)
**What:** On narrow screens, drop the side-by-side sticky layout
**When to use:** `max-width: 768px`
**Example:**
```css
@media (max-width: 768px) {
  .narrative-claim {
    flex-direction: column;
  }
  .narrative-graphic {
    position: relative;
    top: auto;
    width: 100%;
    height: auto;
    min-height: 200px;
  }
  .narrative-steps {
    width: 100%;
  }
  .narrative-step {
    min-height: auto;
    padding: 20px 0;
  }
}
```

### Anti-Patterns to Avoid
- **Rebuilding claim data:** The 4 claims with all evidence items already exist in `renderProofProgress()`. Do NOT duplicate this data -- refactor the existing `claims` array to serve both the narrative view and any future explorer mode.
- **Using `vh` units for step heights:** Mobile browser navbars change viewport height. Use fixed pixel values or `min-height` based on `window.innerHeight` set on load/resize (The Pudding's recommendation).
- **Blocking initial render on Scrollama:** The page should render readable content immediately. Scrollama enhances the experience but the content must work without it (graceful degradation).
- **Over-animating:** Each claim has only 5 steps. Don't add gratuitous animation between them. Subtle opacity transitions and a gentle slide-up on data points is sufficient.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Scroll-triggered progression | Custom IntersectionObserver with threshold math | Scrollama 3.2.0 | Handles resize, custom offsets per element, debug mode, and edge cases around rapid scrolling |
| Math rendering | Custom LaTeX parser | KaTeX 0.16.21 (already loaded) | Comprehensive LaTeX support, fast rendering, well-tested |
| Reduced motion detection | Manual `matchMedia` polling | CSS `@media (prefers-reduced-motion)` + JS `matchMedia` check at init | CSS handles static styling; JS check for Scrollama behavior adjustment |
| HTML sanitization | String escaping | DOMPurify 3.2.4 (already loaded) | Already in the project, battle-tested |

**Key insight:** This phase introduces exactly ONE new dependency (Scrollama, 5KB). Everything else -- KaTeX, DOMPurify, CSS variables, event delegation, SPA routing -- is already in place.

## Common Pitfalls

### Pitfall 1: Scrollama Not Initialized After SPA Navigation
**What goes wrong:** User navigates to `/data` from another view. `renderDataView()` builds the DOM, but Scrollama was initialized at page load and doesn't know about the new elements.
**Why it happens:** SPA routing replaces `#content` innerHTML. Scrollama instances bound to old elements are destroyed.
**How to avoid:** Call `initScrollama()` at the END of `renderDataView()`, after `content.innerHTML = html`. Destroy previous instances first.
**Warning signs:** Scroll has no effect on step activation. Steps don't highlight.

### Pitfall 2: KaTeX Script Loading Race Condition
**What goes wrong:** User expands a proof snippet before KaTeX JS finishes loading. Math renders as raw LaTeX source.
**Why it happens:** KaTeX CSS is preloaded (head), but JS is deferred and lazy.
**How to avoid:** The existing `ensureKatexAutoRender()` function handles this correctly -- it chains script loading and only renders after the script onload fires. Use it.
**Warning signs:** `$S \leq 2\sqrt{2}$` appearing as literal text instead of rendered math.

### Pitfall 3: Sticky Positioning in Flex Context
**What goes wrong:** The graphic panel doesn't stick -- it scrolls with the content.
**Why it happens:** `position: sticky` requires the parent to have a defined height or be taller than the sticky element. In a flex container, the item needs `align-self: flex-start`.
**How to avoid:** Set `align-self: flex-start` on the sticky element. Ensure the parent `.narrative-claim` does NOT have `overflow: hidden`.
**Warning signs:** Graphic panel scrolls away instead of staying fixed.

### Pitfall 4: Data View Re-render on Poll Cycle
**What goes wrong:** Every 30 seconds, `fetchData()` fires and may re-render the data view, destroying scroll position and Scrollama state.
**Why it happens:** The existing `renderCurrentView()` function (line 5316-5330) calls `renderDataView()` on every data update.
**How to avoid:** Check if the data actually changed before re-rendering. The existing codebase already does this for other views (see the `syncChanged`, `eventsChanged` checks at line 5366). Add similar guards for the data view.
**Warning signs:** User loses scroll position every 30 seconds. Scrollama resets to step 0.

### Pitfall 5: Content Invisible Without JavaScript
**What goes wrong:** If Scrollama CDN fails or JS is disabled, all narrative steps have `opacity: 0.3` and the page looks broken.
**Why it happens:** CSS sets initial opacity to dim for the "inactive step" state, but without Scrollama no step ever becomes "active".
**How to avoid:** Set default `opacity: 1` in CSS. Only add the dimming behavior via a `.scrollama-active` class on the parent that Scrollama sets during init. Graceful degradation: without JS, all steps are fully visible.
**Warning signs:** Page looks washed out, all text is dim.

### Pitfall 6: Performance on Mobile with Many Steps
**What goes wrong:** 4 claims x 5 steps = 20 IntersectionObserver entries. On older mobile devices, this can cause scroll jank.
**Why it happens:** Each step is an observed element. Too many observers can impact scroll performance.
**How to avoid:** 20 elements is well within IntersectionObserver's capacity (it handles hundreds). The real performance issue is sticky positioning + paint -- keep the graphic panel simple (no heavy DOM) and avoid CSS filters/shadows on the sticky element.
**Warning signs:** Scroll stuttering on mobile Safari.

## Existing Code Map

### What Already Exists (Reuse Directly)

| Asset | Location | How to Reuse |
|-------|----------|-------------|
| 4 claim data objects | `renderProofProgress()` lines 4965-5027 | Extract `claims` array to module-level variable. Both narrative and explorer mode consume it. |
| Evidence items per claim | `claims[].evidence[]` | Each has `measurement`, `value`, `verdict`, `detail`, `source`. Map to experiment stage. |
| What remains text | `claims[].whatRemains` | Use in verdict stage as "what's next" context. |
| Proof status phases | `claims[].proofStatus.phaseKeys` | Use to compute progress bars in the graphic panel. |
| KaTeX lazy loader | `ensureKatexAutoRender()` line 3543 | Call when proof `<details>` is first opened. |
| KaTeX math renderer | `renderBlueprintMath()` line 3459 | Pattern for rendering `data-tex` spans. |
| Event delegation | `content.addEventListener('click')` pattern in renderDataView | Continue using event delegation for expand/collapse. |
| All data CSS variables | `data.js` theme variables | `--green`, `--red`, `--cyan`, `--purple`, `--amber`, `--heading-color`, `--text-dim`, `--bg1`, `--bg2`, `--border` |
| Bundled datasets | `PHYS_DATASETS` global | Available in client JS, injected server-side. |
| Mass gap pipeline | `MASSGAP_PIPELINE` global | Available in client JS, injected server-side. |
| Sorry-db stats | `appData.state.sorry_db` | Proof progress data for each phase. |

### What Needs to Change

| Current | New | Why |
|---------|-----|-----|
| `renderDataView()` builds flat sections | Builds narrative sections with scroll steps | NAR-01, NAR-02 |
| `renderProofProgress()` returns horizontal card grid | Returns narrative claim blocks with 5 stages each | NAR-02 |
| Claim evidence shown as compact rows | Evidence appears with animated transitions on scroll | NAR-04 |
| No math in claim cards | Proof snippets with KaTeX in expandable `<details>` | NAR-03 |
| Verdict is just "what remains" text | Explicit green/red verdict with plain-language explanation | NAR-05 |
| All CSS in `data.js` | Add narrative-specific CSS (sticky, steps, transitions) to `data.js` | Same file, additive |

### Files to Modify

| File | Change | Scope |
|------|--------|-------|
| `dashboard/src/html/shell.js` | Refactor `renderDataView()` and `renderProofProgress()`. Add `initScrollama()`. Add Scrollama CDN to HTML_HEAD. | ~300-400 lines changed/added in the `renderDataView` section |
| `dashboard/src/styles/data.js` | Add narrative CSS classes (`.narrative-claim`, `.narrative-step`, `.narrative-graphic`, transitions, responsive). | ~200 lines added |

### Files NOT Modified

| File | Why |
|------|-----|
| `dashboard/src/index.js` | Worker entry point, routing unchanged. `/data` already routed. |
| `dashboard/src/api/data.js` | Data pipeline untouched -- this phase is purely client-side presentation. |
| `dashboard/src/lib/bundled-data.js` | Data source unchanged -- narrative consumes existing data. |
| `dashboard/src/styles/theme.js` | Theme variables unchanged -- narrative uses existing palette. |

## Claim Content Specification

### Claim 1: Mass Gap (existing ID: `mass-gap`)

| Stage | Content | Data Source |
|-------|---------|------------|
| **Theorem** | "Every non-abelian gauge theory has a lowest energy state above zero. In SU(3) Yang-Mills, this gap explains why protons have mass." | Plain language summary of `claims[0].claim` |
| **Proof** | Lean4 snippet from `YangMillsMassGap.lean` showing the theorem statement. KaTeX: $\Delta > 0$ where $\Delta = \inf\{\lambda > 0 : \lambda \in \sigma(H)\}$. Progress bars from `claims[0].proofStatus`. | `claims[0].proofStatus`, sorry-db stats |
| **Prediction** | "If the gap exists, the lightest glueball state should have mass ~1.7 GeV. Lattice QCD computes this from first principles." | `claims[0].evidence[0]` (glueball mass) |
| **Experiment** | 6 evidence items animated in: glueball mass, ratio, volume independence, continuum extrapolation, large-N scaling, proton mass. | `claims[0].evidence[]` array |
| **Verdict** | Green checkmark. "6 independent measurements support the mass gap. The lattice data is overwhelming (>34 sigma above zero). What remains: a rigorous formal proof in Lean4." | Derived from evidence verdicts |

### Claim 2: Bell Nonlocality (existing ID: `bell-nonlocality`)

| Stage | Content | Data Source |
|-------|---------|------------|
| **Theorem** | "No theory based on local hidden variables can reproduce the predictions of quantum mechanics. Bell proved this in 1964." | Plain language |
| **Proof** | Lean4 from `BellTheorem.lean` -- SORRY-FREE. KaTeX: $|S| \leq 2$ (classical), $S \leq 2\sqrt{2}$ (Tsirelson). Show the `sorry-free` badge prominently. | `claims[1].proofStatus` |
| **Prediction** | "Quantum mechanics predicts correlations up to $S = 2\sqrt{2} \approx 2.828$. Any experiment measuring $S > 2$ rules out local hidden variables." | Derived from theorem |
| **Experiment** | 6 items: CHSH proved, Tsirelson proved, Delft 2015, Vienna 2015, NIST, BIG Bell Test. | `claims[1].evidence[]` |
| **Verdict** | Green checkmark. "Lean proved both bounds. Four independent experiments violate the classical bound. The proof is COMPLETE and sorry-free." | `claims[1]` has 2 `proved` + 4 `validates` |

### Claim 3: Bekenstein Bound (existing ID: `bekenstein-info`)

| Stage | Content | Data Source |
|-------|---------|------------|
| **Theorem** | "The information content of any region of space is bounded by its surface area, not its volume. This is the Bekenstein bound: $S \leq 2\pi RE / (\hbar c)$." | Plain language |
| **Proof** | Lean4 from `BekensteinBound.lean`. KaTeX: $S \leq 2\pi RE / (\hbar c)$. Status: formalized (type-checked). | `claims[2].proofStatus` |
| **Prediction** | "Black holes saturate this bound -- their entropy equals exactly $A / (4 l_P^2)$. Every black hole observation must be consistent." | Derived |
| **Experiment** | 5 items: Bekenstein formalized, M87* entropy, GW150914 area theorem, Hawking vs CMB, Casimir effect. | `claims[2].evidence[]` |
| **Verdict** | Green checkmark. "Nature obeys the bound. Black hole observations, gravitational waves, and vacuum energy all consistent. The deepest connection between information and physics." | Derived from evidence |

### Claim 4: Spectral Theory (existing ID: `spectral-prediction`)

| Stage | Content | Data Source |
|-------|---------|------------|
| **Theorem** | "Self-adjoint operators on Hilbert space predict atomic spectra. The hydrogen atom's energy levels follow from the Coulomb Hamiltonian." | Plain language |
| **Proof** | Lean4 from `SpectralTheorem.lean`. KaTeX: $T = \int \lambda \, dE(\lambda)$. Progress: 21 open sorrys. | `claims[3].proofStatus` |
| **Prediction** | "The Rydberg formula predicts hydrogen transition frequencies to 15 significant figures -- the most precise predictions in all of science." | Derived |
| **Experiment** | 4 items: 1S-2S transition, electron g-factor, Lamb shift, Rydberg constant. | `claims[3].evidence[]` |
| **Verdict** | Green checkmark. "Spectral theory predicts atomic structure to 15 significant figures. The most experimentally validated mathematical framework in history." | Derived |

## Code Examples

### Scrollama CDN Loading (add to HTML_HEAD)
```javascript
// Source: verified from cdn.jsdelivr.net/npm/scrollama
// Add AFTER the DOMPurify script tag in HTML_HEAD (shell.js line 36)
<script defer src="https://cdn.jsdelivr.net/npm/scrollama@3.2.0/build/scrollama.min.js"></script>
```

### Narrative Step HTML Structure
```html
<!-- One per claim, 4 total -->
<div class="narrative-claim" data-claim="mass-gap">
  <!-- Sticky graphic panel — updates based on active step -->
  <div class="narrative-graphic">
    <div class="narrative-graphic-inner">
      <!-- Icon, title, dynamic content updated by JS -->
    </div>
  </div>

  <!-- Scrolling text column — each child is a Scrollama step -->
  <div class="narrative-steps">
    <div class="narrative-step" data-stage="theorem">
      <h3 class="narrative-stage-label">The Claim</h3>
      <p class="narrative-plain">Every non-abelian gauge theory...</p>
    </div>

    <div class="narrative-step" data-stage="proof">
      <h3 class="narrative-stage-label">The Proof</h3>
      <details class="narrative-proof-expand">
        <summary>View Lean4 proof sketch</summary>
        <pre class="narrative-lean-code">...</pre>
        <div class="narrative-katex" data-tex="\Delta > 0">...</div>
      </details>
      <div class="narrative-progress"><!-- progress bars --></div>
    </div>

    <div class="narrative-step" data-stage="prediction">
      <h3 class="narrative-stage-label">The Prediction</h3>
      <p class="narrative-plain">If the gap exists, then...</p>
    </div>

    <div class="narrative-step" data-stage="experiment">
      <h3 class="narrative-stage-label">The Evidence</h3>
      <div class="narrative-evidence-list">
        <!-- Evidence items, animated in on scroll -->
      </div>
    </div>

    <div class="narrative-step" data-stage="verdict">
      <h3 class="narrative-stage-label">The Verdict</h3>
      <div class="narrative-verdict narrative-verdict-pass">
        <span class="narrative-verdict-icon">&#x2713;</span>
        <span class="narrative-verdict-text">Nature obeys the bound.</span>
      </div>
    </div>
  </div>
</div>
```

### Scrollama Initialization After DOM Render
```javascript
// Source: Scrollama README + adaptation for SPA context
var narrativeScrollers = []; // track instances for cleanup

function initScrollama() {
  // Destroy previous instances (SPA re-render)
  narrativeScrollers.forEach(function(s) { s.destroy(); });
  narrativeScrollers = [];

  if (typeof scrollama !== 'function') return; // CDN not loaded

  // Check reduced motion preference
  var reducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  document.querySelectorAll('.narrative-claim').forEach(function(claimEl) {
    var scroller = scrollama();
    scroller
      .setup({
        step: claimEl.querySelectorAll('.narrative-step'),
        offset: 0.5,
        progress: false
      })
      .onStepEnter(function(response) {
        // Mark active step
        claimEl.querySelectorAll('.narrative-step').forEach(function(s) {
          s.classList.remove('is-active');
        });
        response.element.classList.add('is-active');

        // Update graphic panel
        var stage = response.element.getAttribute('data-stage');
        updateNarrativeGraphic(claimEl, stage);

        // Animate evidence items if experiment stage
        if (stage === 'experiment' && !reducedMotion) {
          var items = response.element.querySelectorAll('.narrative-ev-item');
          items.forEach(function(item, i) {
            setTimeout(function() {
              item.classList.add('is-visible');
            }, i * 150); // staggered 150ms
          });
        }
      });

    narrativeScrollers.push(scroller);
  });
}
```

### Reduced Motion CSS
```css
/* Source: MDN prefers-reduced-motion */
@media (prefers-reduced-motion: reduce) {
  .narrative-step { opacity: 1 !important; transition: none !important; }
  .narrative-ev-item { opacity: 1 !important; transform: none !important; transition: none !important; }
  .narrative-verdict-icon { animation: none !important; }
}
```

### Proof Snippet Expand with KaTeX
```javascript
// Source: existing ensureKatexAutoRender pattern in shell.js line 3543
// Wire via event delegation in renderDataView's click handler
var proofToggle = e.target.closest('.narrative-proof-expand');
if (proofToggle && proofToggle.open && !proofToggle.hasAttribute('data-katex-done')) {
  ensureKatexAutoRender(function() {
    renderMathInElement(proofToggle, {
      delimiters: [
        { left: '$$', right: '$$', display: true },
        { left: '$', right: '$', display: false }
      ],
      throwOnError: false
    });
    proofToggle.setAttribute('data-katex-done', 'true');
  });
}
```

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| Scroll events for scroll detection | IntersectionObserver (Scrollama uses this) | 2019+ | No scroll event jank, better mobile performance |
| MathJax for math rendering | KaTeX (already in project) | 2020+ | 10x faster rendering, smaller bundle |
| CSS `scroll-snap` for stepped scrolling | Scrollama step-based triggering | N/A | scroll-snap locks scroll position; Scrollama observes position without locking |
| `position: fixed` for pinned panels | `position: sticky` | 2018+ (browser support) | sticky is simpler, works in flow, no JS needed for positioning |

**Deprecated/outdated:**
- Scrollama v2 had a different API (IntersectionObserver polyfill needed). v3 dropped the polyfill since IO is now universally supported.
- `scroll` event listeners for scroll-triggered effects: Use IntersectionObserver or Scrollama instead.

## Open Questions

1. **Graphic panel content per stage**
   - What we know: Each stage needs something visual in the sticky panel (progress bars, equation, data visualization, verdict icon)
   - What's unclear: Exact visual content for each stage. Options: (a) just update text/icons, (b) show a mini proof-tree diagram, (c) show animated progress ring
   - Recommendation: Start with text/icon updates (simplest). The graphic panel shows: claim icon + title (theorem), progress bars (proof), key equation (prediction), evidence count with green checkmarks appearing (experiment), large verdict icon (verdict). Enhance later if needed.

2. **Existing sections below narrative**
   - What we know: D-09 says narrative becomes default, existing browser becomes "explorer mode" (Phase 8)
   - What's unclear: Should we keep summary cards, pipeline, datasets, etc. below the narrative in this phase, or remove them?
   - Recommendation: Keep them below the narrative as secondary content. Users who scroll past all claims see the familiar summary/pipeline/dataset sections. Remove in Phase 8 when explorer mode is implemented.

3. **Scroll distance per step**
   - What we know: Each step needs enough scroll distance to feel like a "room" in a museum
   - What's unclear: Exact pixel height. Too short = steps flash by. Too tall = boring empty space.
   - Recommendation: `min-height: 50vh` for most steps, `min-height: 70vh` for experiment (more evidence items). Test and adjust.

## Validation Architecture

### Test Framework
| Property | Value |
|----------|-------|
| Framework | Puppeteer (existing in `tests/`) + bash assertions |
| Config file | `tests/package.json` (existing) |
| Quick run command | `node tests/dashboard-smoke.js --skip-server` |
| Full suite command | `node tests/dashboard-smoke.js` |

### Phase Requirements -> Test Map
| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| NAR-01 | 4 claim blocks rendered on /data | smoke (Puppeteer) | `node tests/dashboard-smoke.js --url http://localhost:8787` then assert `.narrative-claim` count === 4 | Extend existing smoke test |
| NAR-02 | Scrollama loaded and initialized | smoke (Puppeteer) | Assert `typeof scrollama === 'function'` in page context | Extend existing smoke test |
| NAR-03 | Proof snippets expand with KaTeX | smoke (Puppeteer) | Click first `<details>`, wait 1s, assert `.katex` elements present | Extend existing smoke test |
| NAR-04 | Evidence items have transition CSS | unit (CSS check) | Assert `.narrative-ev-item` has `opacity` and `transform` transitions in computed style | Extend existing smoke test |
| NAR-05 | Verdict displays with checkmark | smoke (Puppeteer) | Assert `.narrative-verdict-pass` elements exist with non-empty text | Extend existing smoke test |
| NAR-06 | Plain language text present | smoke (Puppeteer) | Assert `.narrative-plain` elements have text length > 50 | Extend existing smoke test |

### Sampling Rate
- **Per task commit:** `node tests/dashboard-smoke.js --skip-server` (assumes wrangler dev running)
- **Per wave merge:** `node tests/dashboard-smoke.js` (full: start server, test, stop)
- **Phase gate:** Full smoke test green + visual screenshot review before `/gsd:verify-work`

### Wave 0 Gaps
- [ ] Extend `tests/dashboard-smoke.js` with narrative-specific assertions (navigate to `/data`, check for `.narrative-claim` count, Scrollama presence, proof expand, verdict elements)
- [ ] Add `prefers-reduced-motion` emulation test (Puppeteer `page.emulateMediaFeatures`)

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|------------|-----------|---------|----------|
| Scrollama CDN | NAR-02 | N/A (client-side CDN) | 3.2.0 | Graceful degradation: all steps visible, no scroll triggering |
| KaTeX CDN | NAR-03 | N/A (already loaded) | 0.16.21 | Math renders as raw text (existing fallback in codebase) |
| Puppeteer | Testing | Checked | Installed in tests/ | Manual browser testing |
| wrangler | Dev server | Checked | Installed via npm | Test against production URL |
| esbuild | Build | Checked | Used by existing build | N/A |

**Missing dependencies with no fallback:** None

**Missing dependencies with fallback:** Scrollama CDN failure gracefully degrades to all-visible content (see Pitfall 5 mitigation).

## Project Constraints (from CLAUDE.md)

- **Dashboard code lives in `dashboard/src/`** -- all edits to shell.js and data.js
- **Smoke test required:** Run `node tests/dashboard-smoke.js` after every dashboard edit before committing
- **No npm in Worker:** All client libraries loaded from CDN
- **CDN pattern established:** DOMPurify and KaTeX already loaded via jsdelivr CDN with `defer` attribute
- **SPA architecture:** All rendering is client-side. Worker serves HTML shell. Views are rendered by switching functions (`renderDataView`, etc.)
- **Event delegation pattern:** No inline `onclick`. Use `content.addEventListener('click')` with `.closest()` checks
- **Template literal limitations:** Shell.js is one giant template literal. Use string concatenation for HTML. Use `esc()` for user content. KaTeX loading uses `ensureKatexAutoRender()` wrapper.
- **Dark mode first:** All colors via CSS variables. Both themes must work.
- **Existing CSS extends, not rewrites:** D-09 says refactor, but 1,014 lines of existing CSS should be preserved. Narrative CSS is ADDITIVE.

## Sources

### Primary (HIGH confidence)
- Existing codebase: `dashboard/src/html/shell.js` lines 4801-5223 (renderDataView, renderProofProgress, claims array, evidence data)
- Existing codebase: `dashboard/src/styles/data.js` (1,014 lines of existing data CSS)
- Existing codebase: `dashboard/src/index.js` (Worker entry, KaTeX pattern on /paper route)
- [Scrollama GitHub README](https://github.com/russellsamora/scrollama) - API: setup, onStepEnter, onStepExit, onStepProgress, resize, destroy
- [Scrollama on jsdelivr](https://www.jsdelivr.com/package/npm/scrollama) - v3.2.0, 5KB

### Secondary (MEDIUM confidence)
- [The Pudding: How to Implement Scrollytelling](https://pudding.cool/process/introducing-scrollama/) - Don't use vh units, explicit state per step
- `.planning/research/interactive-science-viz.md` - Scrollama patterns, Nicky Case principles, accessibility layers
- `.planning/research/proof-visualization.md` - KaTeX rendering, Alectryon progressive disclosure, pre-compute architecture

### Tertiary (LOW confidence)
- None -- all findings verified against codebase or official docs

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH - Scrollama and KaTeX both verified, KaTeX already in use
- Architecture: HIGH - Refactoring existing code with well-understood patterns. No new server-side work.
- Pitfalls: HIGH - Based on direct analysis of the existing codebase (SPA re-render, KaTeX loading race, sticky positioning)
- Content specification: HIGH - All 4 claims with evidence already exist in the codebase as JS data structures

**Research date:** 2026-03-27
**Valid until:** 2026-04-27 (stable -- Scrollama hasn't had a release since 2023, KaTeX is mature)
