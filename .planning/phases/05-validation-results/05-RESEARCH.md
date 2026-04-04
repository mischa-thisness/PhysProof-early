# Phase 5: Validation Results - Research

**Researched:** 2026-04-03
**Domain:** Dashboard UI rendering -- validation experiment cards with confidence interval visualization
**Confidence:** HIGH

## Summary

Phase 5 renders the Validation Results section of the paradigm page. The data is already fully extracted (Phase 1, complete): 17 validation files containing 51 experiments, all with structured metadata (value, uncertainty, theory bound, pass/fail, DOI, lab, year). The coverage percentage (25.3%) is pre-computed. All 51 experiments currently pass.

The implementation is a pure frontend task: replace the placeholder string in `buildContentSection('Validation Results', ...)` with rendered HTML from `data.validation_results` and `data.empirical_coverage.coverage_pct`. The established pattern from Phase 4 (trust hierarchy) provides the exact blueprint: string-based HTML construction, event delegation on the parent container, lazy rendering on expand, and CSS in `paradigm.js`.

**Primary recommendation:** Follow the Phase 4 trust hierarchy pattern exactly -- file-level card grid with expand/collapse, event delegation on the existing content click handler, new CSS classes in paradigm.js. The confidence interval bar is a single inline-styled div per experiment (linear-gradient range + positioned marker), not a library.

<user_constraints>

## User Constraints (from CONTEXT.md)

### Locked Decisions
- **D-01:** Hybrid display -- 17 file-level cards at top, click to expand into experiment tables
- **D-02:** Coverage percentage displayed prominently at the top of the section
- **D-03:** Color+icon for at-a-glance (green checkmark pass, red X fail), plus confidence interval visualization on expand
- **D-04:** Confidence interval viz: theoretical bound as range bar, measured value as marker. Pass = marker inside bar, fail = marker outside
- **D-05:** Dual links per experiment: GitHub link to .lean file + paper reference (DOI or URL). Both inline, not hidden behind hover
- **D-06:** File cards also link to the validation file on GitHub

### Claude's Discretion
- Card layout (grid vs stack)
- Confidence interval bar dimensions and styling
- Sort order within expanded experiment tables (by year? by pass/fail?)
- Coverage percentage styling (large number, gauge, or inline)

### Deferred Ideas (OUT OF SCOPE)
None

</user_constraints>

<phase_requirements>

## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| EMP-01 | Validation results table showing 20+ experiment-vs-theory comparisons with pass/fail, bounds, values, uncertainties | Data fully available: 17 files, 51 experiments. All fields present in `data.validation_results[].experiments[]`. Pattern: file-level cards with expandable experiment tables |
| EMP-02 | Every data point links to source -- .lean file GitHub URL + paper reference | GitHub URL pattern verified: `https://github.com/mischa-robots/PhysProof/blob/main/{file_path}`. DOI coverage: 51/51 experiments have DOIs. `lean_def` field present for all 51 |
| EMP-06 | Coverage percentage displayed prominently | Pre-computed in `data.empirical_coverage.coverage_pct` (currently 25.3%). Display as hero number at section top |

</phase_requirements>

## Project Constraints (from CLAUDE.md)

- **Template literal escaping:** In shell.js template literals, use `\\u0027` not `\\'` for apostrophes (causes blank page)
- **Dashboard smoke test:** Run `node tests/dashboard-smoke.js` before and after every edit
- **Never overwrite hand-crafted SVGs** (not relevant to this phase)
- **CSS spec precision:** When exact CSS properties are specified, apply precisely and show computed CSS

## Data Shape

### `data.validation_results[]` (17 entries)

Confidence: HIGH -- verified against live `.paradigm-data.json`

```javascript
{
  "file": "BellTest.lean",                    // basename
  "file_path": "PhysProof/Validation/BellTest.lean",  // relative path from project root
  "dashboard_id": "bell_test",                // @dashboard id
  "label": "Bell Test Showcase",              // @dashboard label
  "experiment_count": 4,                      // count of experiments[]
  "sorry_free": true,                         // boolean: no open sorrys in this file
  "experiments": [
    {
      "name": "hensen2015",                   // machine identifier
      "display_name": "Hensen et al. 2015 (loophole-free Bell test)",  // human-readable
      "lean_def": "hensen2015",               // Lean definition name (for linking)
      "value": 2.42,                          // measured value (always numeric)
      "uncertainty": 0.20,                    // symmetric uncertainty
      "unit": "dimensionless",                // unit string (varies: GeV, Hz, K, ...)
      "theory_bound": "[0, 2*sqrt(2)]",       // string -- may be numeric or symbolic
      "theory_bound_name": "Tsirelson bound", // human-readable bound name
      "pass": true,                           // boolean pass/fail
      "reference": "Hensen et al., Nature 526, 682-686 (2015)",  // citation text
      "doi": "10.1093/ptep/ptac097",          // DOI (always present, 51/51)
      "year": 2015,                           // publication year
      "lab": "TU Delft"                       // laboratory / collaboration
    }
  ]
}
```

### `data.empirical_coverage`

```javascript
{
  "coverage_pct": 25.3,            // hero number
  "total_nodes": 150,
  "directly_validated": [...],      // 16 node IDs
  "directly_validated_count": 16,
  "transitively_grounded": [...],   // 22 node IDs
  "transitively_grounded_count": 22,
  "ungrounded": [...],              // 112 node IDs
  "ungrounded_count": 112
}
```

### Key Data Facts

| Metric | Value |
|--------|-------|
| Validation files | 17 |
| Total experiments | 51 |
| Pass / Fail | 51 / 0 (all pass) |
| DOI coverage | 51/51 (100%) |
| Sorry-free files | 17/17 (100%) |
| Coverage percentage | 25.3% |
| Directly validated nodes | 16 |
| Transitively grounded nodes | 22 |
| Units variety | 17 distinct units |

### Theory Bound Formats

Critical for the confidence interval viz:

| Type | Count | Example | Viz Strategy |
|------|-------|---------|-------------|
| Finite both sides | 38 | `[0.22, 0.24]` | Render as full range bar |
| Has infinity | 9 | `(0, inf)` | Render as half-open bar with arrow |
| Symbolic (non-inf) | 4 | `[0, 2*sqrt(2)]` | Parse known symbols (sqrt), render as finite bar |

**Parse strategy:** Parse `theory_bound` string with regex `[\[(](.*?),\s*(.*?)[\])]`. Replace `inf` with a sentinel (clamp to value + 3*uncertainty). Replace `2*sqrt(2)` with `2.828427`. The renderer must handle 3 cases: both finite, one infinite, symbolic.

## Architecture Patterns

### Recommended Integration Point

The validation section replaces the placeholder at line 6649 of shell.js:

```javascript
// CURRENT (placeholder):
+ buildContentSection('Validation Results', 'trust-proved',
    'Loaded \u2014 Phase 4 renders trust levels here')

// REPLACE WITH:
+ buildContentSection('Validation Results', 'trust-proved',
    renderValidationResults(data))
```

### Pattern: Follow Phase 4 Trust Hierarchy

Phase 4 established the paradigm section rendering pattern. Phase 5 MUST follow it exactly:

1. **HTML construction:** Pure string concatenation (no template literals in the rendered HTML)
2. **Function signature:** `function renderValidationResults(data)` returns HTML string
3. **Event delegation:** Add validation click handlers to the EXISTING `content.addEventListener('click', ...)` in `renderParadigmContent` -- do not add a new listener
4. **Lazy rendering:** Card expand fills experiment table HTML on first click (not pre-rendered for all 17 cards)
5. **CSS in paradigm.js:** Append new validation-specific classes to the `PARADIGM_CSS` template literal
6. **No external dependencies:** Pure CSS for the confidence interval bar (linear-gradient + positioned marker), no D3 or chart library

### Recommended Function Structure

```
renderValidationResults(data)          -- returns full section HTML string
  buildValidationHero(data)            -- coverage % hero number + summary stats
  buildValidationFileCard(fileResult)  -- one card per file (17 total)
  buildExperimentRow(experiment)       -- one row per experiment (rendered lazily)
  buildConfidenceBar(experiment)       -- the range bar + marker viz
  expandValidationCard(cardEl)         -- called by event delegation on click
```

### Event Delegation Extension

The existing click handler in `renderParadigmContent` (line 6657) checks for `.trust-pyramid-level`, `.trust-slide-panel-close`, `.trust-slide-scrim`, `.trust-phase-group-header`, `.trust-decl-entry`. Add validation card handlers using the same pattern:

```javascript
// Add to existing click handler:
var valCard = e.target.closest('.val-file-card');
if (valCard) {
  expandValidationCard(valCard);
  return;
}
```

### GitHub URL Pattern

Verified from existing codebase (line 8530 of shell.js):

```
https://github.com/mischa-robots/PhysProof/blob/main/{file_path}
```

Where `file_path` comes from `validation_results[].file_path` (e.g., `PhysProof/Validation/BellTest.lean`).

DOI links: `https://doi.org/{doi}` (standard DOI resolution).

### Confidence Interval Bar Implementation

**CSS approach:** A single div with three visual layers:

1. **Range bar (background):** `linear-gradient` showing the theoretical bound range. Light green for pass, light red for fail.
2. **Measured value marker:** A thin vertical line positioned via `left: X%` within the range.
3. **Uncertainty wings:** The marker line extends to `value +/- uncertainty`.

**Position calculation for finite bounds:**

```javascript
function calcBarPosition(value, uncertainty, lowBound, highBound) {
  var range = highBound - lowBound;
  if (range <= 0) return { valuePct: 50, uncLowPct: 45, uncHighPct: 55 };
  var valuePct = ((value - lowBound) / range) * 100;
  var uncLowPct = ((value - uncertainty - lowBound) / range) * 100;
  var uncHighPct = ((value + uncertainty - lowBound) / range) * 100;
  // Clamp to 0-100
  return {
    valuePct: Math.max(0, Math.min(100, valuePct)),
    uncLowPct: Math.max(0, Math.min(100, uncLowPct)),
    uncHighPct: Math.max(0, Math.min(100, uncHighPct))
  };
}
```

**HTML structure for the bar:**

```html
<div class="val-ci-bar">
  <!-- Range background (full width = theoretical bound) -->
  <div class="val-ci-range" style="background:..."></div>
  <!-- Uncertainty span (positioned absolutely) -->
  <div class="val-ci-uncertainty" style="left:Lpct%;width:Wpct%"></div>
  <!-- Value marker (positioned absolutely) -->
  <div class="val-ci-marker" style="left:Vpct%"></div>
</div>
```

**For infinite bounds:** Clamp the visible range to `[lowBound, value + 3*uncertainty]` or `[value - 3*uncertainty, highBound]`. Show an arrow indicator on the infinite side.

**For symbolic bounds:** Pre-compute the numeric value:
- `2*sqrt(2)` = 2.828427
- `2/3` = 0.666667
Any other symbolic bounds not encountered should fall back to showing "bound: {string}" as text without a bar.

### Card Layout: Grid Recommendation

The 17 file cards fit naturally in a responsive grid:

```css
.val-card-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(220px, 1fr));
  gap: 12px;
}
```

This yields: 3 columns at typical panel width (~700px), 2 columns at narrow, 1 on mobile. Each card shows: file name (shortened, e.g. "Bell Test"), experiment count badge, pass/fail summary icon, sorry-free badge.

### Coverage Hero Number

Display at the top of the section before the card grid:

```html
<div class="val-hero">
  <span class="val-hero-number">25.3%</span>
  <span class="val-hero-label">of physics nodes empirically grounded</span>
  <div class="val-hero-breakdown">
    51 experiments across 17 files | 16 directly validated | 22 transitively grounded
  </div>
</div>
```

The hero number uses large typography (32-40px, bold, `--trust-proved` color).

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Chart library for CI bar | D3.js, Chart.js, observable-plot | Pure CSS (linear-gradient + positioned div) | Only 1 viz type needed; CSS handles it in ~30 lines. Avoids ESM incompatibility (noted in requirements out-of-scope) |
| Theory bound parser | Full math expression parser | Regex + known-symbol lookup table | Only 3 symbolic expressions in the dataset: `2*sqrt(2)`, `2/3`, `inf`. A lookup table covers them all |
| Card grid framework | CSS grid library | Native CSS Grid with auto-fill | 17 cards is trivial for CSS Grid; no framework needed |
| DOI resolver | Custom link handler | `https://doi.org/{doi}` direct link | DOI.org handles resolution. No need to fetch metadata |

## Common Pitfalls

### Pitfall 1: Template Literal Apostrophe Escaping
**What goes wrong:** Using `\'` inside template literals in shell.js causes a blank page.
**Why it happens:** The esbuild pipeline processes the template literal before the browser. A single-escaped apostrophe breaks the string.
**How to avoid:** Use `\\u0027` for any apostrophe in rendered HTML strings. Use `&#39;` in HTML content strings.
**Warning signs:** Blank paradigm page after edit.

### Pitfall 2: Infinite Theory Bounds Breaking Bar Layout
**What goes wrong:** If `theory_bound` contains `inf`, the bar calculation produces NaN or Infinity positions.
**Why it happens:** Parsing `(0, inf)` as numeric yields `Infinity` which makes percentage calculation meaningless.
**How to avoid:** Detect infinity BEFORE calculating positions. Clamp the visible range to `value + N*uncertainty` on the infinite side. Show an arrow indicating "extends to infinity".
**Warning signs:** Bars rendering as 0-width or overflowing their container.

### Pitfall 3: Symbolic Bounds Like `2*sqrt(2)`
**What goes wrong:** `parseFloat("2*sqrt(2)")` returns `2`, not `2.828427`.
**Why it happens:** `parseFloat` stops at the first non-numeric character.
**How to avoid:** Maintain a lookup table: `{"2*sqrt(2)": 2.828427, "2/3": 0.666667}`. Apply substitutions BEFORE numeric parsing.
**Warning signs:** Bell test experiments showing incorrect bar positions (all 4 use `2*sqrt(2)` bound).

### Pitfall 4: Adding a Second Event Listener
**What goes wrong:** Adding a new `content.addEventListener('click', ...)` creates a duplicate listener that fires on every click.
**Why it happens:** Phase 4 already attached a click handler. Adding another doubles event processing.
**How to avoid:** Extend the EXISTING click handler at line 6657 of shell.js. Add `.val-file-card` check inside the same callback.
**Warning signs:** Double-toggling on click, or event handlers from Phase 4 breaking.

### Pitfall 5: Pre-rendering All 51 Experiment Rows
**What goes wrong:** Generating HTML for all 51 experiments on page load bloats the initial innerHTML assignment.
**Why it happens:** Temptation to render everything upfront for simplicity.
**How to avoid:** Follow Phase 4's lazy rendering pattern: card bodies start empty, fill experiment table HTML on first expand. Store experiment data on the card element (e.g., `cardEl._experiments = [...]`).
**Warning signs:** Noticeable lag when switching to paradigm view (51 rows + 51 CI bars is not huge but sets a bad pattern for future sections).

### Pitfall 6: Not Handling 100% Pass Rate Gracefully
**What goes wrong:** If all 51 experiments pass (which they currently do), the section might look static or uninteresting.
**Why it happens:** No visual contrast between pass and fail when all are green.
**How to avoid:** Design cards to emphasize the *coverage* stat (25.3%, which has room to grow) and the confidence interval bars (which show HOW MUCH the value is inside the bound -- near the edge vs. comfortably centered). The pass count should be prominent but the viz should communicate precision, not just binary pass/fail.
**Warning signs:** Section looks like a wall of identical green checkmarks with no visual hierarchy.

## Code Examples

### Extending renderParadigmContent (integration point)

Source: shell.js line 6649, verified

```javascript
// Replace placeholder with function call:
+ buildContentSection('Validation Results', 'trust-proved',
    renderValidationResults(data))
```

### Event delegation extension pattern

Source: shell.js lines 6657-6683, verified

```javascript
// Inside existing content.addEventListener('click', function(e) { ... })
// Add BEFORE the trust hierarchy checks (validation is first section):
var valCardHeader = e.target.closest('.val-card-header');
if (valCardHeader) {
  toggleValidationCard(valCardHeader);
  return;
}
```

### Lazy render on expand

Source: Phase 4 pattern at shell.js lines 6519-6542, verified

```javascript
function toggleValidationCard(headerEl) {
  var wasExpanded = headerEl.classList.contains('expanded');
  headerEl.classList.toggle('expanded');
  var bodyEl = headerEl.nextElementSibling;
  if (!bodyEl) return;
  bodyEl.classList.toggle('expanded');
  // Lazy render on first expand
  if (!wasExpanded && bodyEl.innerHTML === '') {
    var cardEl = headerEl.parentElement;
    var experiments = cardEl._experiments;
    if (experiments) {
      var html = '';
      for (var i = 0; i < experiments.length; i++) {
        html += buildExperimentRow(experiments[i]);
      }
      bodyEl.innerHTML = html;
    }
  }
}
```

### CSS confidence interval bar

New CSS to add to PARADIGM_CSS in paradigm.js:

```css
.val-ci-bar {
  position: relative;
  height: 20px;
  border-radius: 4px;
  overflow: hidden;
  margin: 4px 0;
}
.val-ci-range {
  position: absolute;
  top: 0; left: 0; right: 0; bottom: 0;
  border-radius: 4px;
}
.val-ci-uncertainty {
  position: absolute;
  top: 2px;
  bottom: 2px;
  border-radius: 3px;
}
.val-ci-marker {
  position: absolute;
  top: 0;
  bottom: 0;
  width: 2px;
  transform: translateX(-1px);
}
```

## Validation Architecture

### Test Framework
| Property | Value |
|----------|-------|
| Framework | Puppeteer (headless Chrome) + Python unittest |
| Config file | `tests/package.json` (Puppeteer), `tests/test_paradigm_data.py` (data) |
| Quick run command | `node tests/dashboard-smoke.js` |
| Full suite command | `node tests/dashboard-smoke.js && python3 tests/test_paradigm_data.py -v` |

### Phase Requirements to Test Map
| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| EMP-01 | 51 experiments rendered with pass/fail, bounds, values | smoke (Puppeteer) | `node tests/dashboard-smoke.js` | Yes (extend) |
| EMP-02 | Every data point links to .lean file + paper ref | smoke (Puppeteer) | `node tests/dashboard-smoke.js` | Yes (extend) |
| EMP-06 | Coverage percentage displayed prominently | smoke (Puppeteer) | `node tests/dashboard-smoke.js` | Yes (extend) |

### Sampling Rate
- **Per task commit:** `node tests/dashboard-smoke.js`
- **Per wave merge:** `node tests/dashboard-smoke.js && python3 tests/test_paradigm_data.py -v`
- **Phase gate:** Full suite green before `/gsd:verify-work`

### Wave 0 Gaps
None -- existing test infrastructure covers all phase requirements. The dashboard smoke test already validates page rendering. Extend assertions to check for validation-specific DOM elements (`.val-card-grid`, `.val-hero-number`, `.val-ci-bar`).

## Sources

### Primary (HIGH confidence)
- `/home/mischa/projects/PhysProof/.paradigm-data.json` -- live data: 17 files, 51 experiments, verified structure
- `/home/mischa/projects/PhysProof/scripts/extract-paradigm-data.py` -- extraction code verified (extract_validation function, lines 553-606)
- `/home/mischa/projects/PhysProof/dashboard/src/html/shell.js` -- rendering patterns verified (renderParadigmContent at 6617, renderTrustHierarchy at 6283, buildContentSection at 6686, event delegation at 6657)
- `/home/mischa/projects/PhysProof/dashboard/src/styles/paradigm.js` -- existing CSS verified (474 lines, trust color classes, pyramid, phase groups, declarations, mobile overrides)
- `/home/mischa/projects/PhysProof/PhysProof/Validation/BellTest.lean` -- @experiment YAML block format verified

### Secondary (MEDIUM confidence)
- Phase 4 trust hierarchy implementation as architectural blueprint for expand/collapse pattern
- GitHub URL pattern verified from existing link at shell.js line 8530

## Metadata

**Confidence breakdown:**
- Data shape: HIGH -- verified against live .paradigm-data.json (51 experiments, all fields present)
- Architecture: HIGH -- follows established Phase 4 pattern exactly, all integration points verified
- Pitfalls: HIGH -- identified from real codebase patterns (escaping, event delegation, lazy render)
- CI bar viz: MEDIUM -- approach is standard CSS but specific positioning math for symbolic/infinite bounds needs careful implementation

**Research date:** 2026-04-03
**Valid until:** 2026-05-03 (stable -- data pipeline and dashboard architecture are locked)
