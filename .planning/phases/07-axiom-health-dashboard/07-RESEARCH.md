# Phase 7: Axiom Health Dashboard - Research

**Researched:** 2026-04-04
**Domain:** Dashboard UI rendering -- axiom health metric cards with expandable declarations + SVG sparkline
**Confidence:** HIGH

## Summary

Phase 7 renders the Axiom Health section of the paradigm page. All data is already extracted (Phase 1, complete): `axiom_health` provides summary metrics (sorry_count, done_count, contagion_chains, true_placeholder_count, instance_sorry_count, tainted_done_count) plus detailed `top_contagion_sources` (5 named entries) and `milestones` (8 entries with poisoning status). The `sparkline` section has 70 data points (sessions 68-149) with open/done counts. The `nodes` array (150 entries) provides per-node sorry_count, contagion, integrity, and status for the declaration expand view.

The implementation is a pure frontend task: replace the placeholder string in `buildContentSection('Axiom Health', 'trust-sorry', ...)` with rendered HTML from `data.axiom_health`, `data.sparkline`, and `data.nodes`. The SVG sparkline is a hand-rolled `<svg>` element with two `<polyline>` traces and a mousemove tooltip -- no chart library needed. Cards follow the Phase 5 validation card pattern: stacked list, event-delegated expand/collapse, lazy rendering.

**Primary recommendation:** Build 5 stacked health cards (sorry countdown, done proofs, contagion chains, True placeholders, instance sorrys) each with count + label + explanation + expand arrow. Below the cards, render a full-width SVG sparkline with dual polylines (open amber, done green). Use dual Y-axes since open (max 158) and done (max 600) are on different scales. Tooltip via mousemove event on the SVG, snapping to the nearest data point.

<user_constraints>

## User Constraints (from CONTEXT.md)

### Locked Decisions
- **D-01:** Stacked vertical list -- each card shows count, metric label, one-line explanation of what it means, and expand arrow. More informative than a grid, takes more vertical space but fits the two-column layout well.
- **D-02:** Each card expandable to show actual declarations with status and context (per HEALTH-02). Follows Phase 4/5 expand pattern.
- **D-03:** Full-width SVG spanning the section width. Two lines: open sorrys (decreasing over time, amber) and done proofs (increasing, green). 67 data points from sessions 68-145.
- **D-04:** Hover shows tooltip with session number + sorry/done counts at that point.
- **D-05:** Sparkline tells the progress story -- the visual narrative of PhysProof's proof campaign.

### Claude's Discretion
- Exact SVG dimensions, padding, axis labels
- Tooltip styling and positioning
- Card explanation text
- Mobile sparkline sizing

### Deferred Ideas (OUT OF SCOPE)
None

</user_constraints>

<phase_requirements>

## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| HEALTH-01 | Dashboard showing live counts -- sorry count, contagion chain count, True placeholder count, sorry'd instance count | All counts available in `data.axiom_health`: `sorry_count` (121), `done_count` (520), `contagion_chains` (29), `true_placeholder_count` (4), `instance_sorry_count` (4). Also `tainted_done_count` (6) and `contagion_by_severity` breakdown |
| HEALTH-02 | Each count expandable to show actual declarations with status and context | Declaration data available from `data.nodes` (150 entries with sorry_count, contagion, status, file, label). Contagion detail from `data.axiom_health.top_contagion_sources` (5 named entries). Milestones from `data.axiom_health.milestones` (8 entries with poisoning status) |
| HEALTH-04 | Sorry-count sparkline showing elimination trajectory over time, hover for session details | `data.sparkline` has 70 data points (sessions 68-149), each with `{session, open, done}`. Open range: 105-158, Done range: 202-600. 7 non-consecutive gaps |

</phase_requirements>

## Project Constraints (from CLAUDE.md)

- **Template literal escaping:** Use `\u0027` not `\'` for apostrophes in template literals (10 existing occurrences in shell.js confirm this convention)
- **Dashboard smoke test:** Run `node tests/dashboard-smoke.js` before and after every edit
- **No chart libraries:** Out of scope per REQUIREMENTS.md -- "Observable Plot / heavy chart libraries: ESM incompatible, wrong abstraction"
- **String-based HTML construction:** All rendering uses string concatenation (no DOM APIs), consistent with shell.js pattern
- **Event delegation:** Click handlers are on the parent `content` element, not individual cards
- **CSS in paradigm.js:** New styles go in the `PARADIGM_CSS` template literal in `dashboard/src/styles/paradigm.js`
- **escHtml():** Use for any user-controlled or data-derived strings in HTML output
- **SVG files:** Never overwrite hand-crafted SVGs with auto-generated ones

## Standard Stack

No new libraries needed. Everything is built with existing dashboard infrastructure.

### Core (already in place)
| Component | Location | Purpose | Status |
|-----------|----------|---------|--------|
| shell.js | `dashboard/src/html/shell.js` | All paradigm rendering functions | Existing, ~10900 lines |
| paradigm.js | `dashboard/src/styles/paradigm.js` | Paradigm CSS (PARADIGM_CSS export) | Existing, ~804 lines |
| paradigm-data.json | `.paradigm-data.json` / KV store | Pre-computed data source | Existing, ~196KB |
| escHtml() | shell.js line 7242 | HTML entity escaping | Existing |
| buildContentSection() | shell.js line 6869 | Section container builder | Existing |

### Data Already Available
| Field | Location | Content |
|-------|----------|---------|
| `data.axiom_health.sorry_count` | axiom_health | 121 (current) |
| `data.axiom_health.done_count` | axiom_health | 520 (current) |
| `data.axiom_health.contagion_chains` | axiom_health | 29 |
| `data.axiom_health.contagion_by_severity` | axiom_health | `{critical:1, high:3, medium:18, low:7}` |
| `data.axiom_health.true_placeholder_count` | axiom_health | 4 |
| `data.axiom_health.instance_sorry_count` | axiom_health | 4 |
| `data.axiom_health.tainted_done_count` | axiom_health | 6 |
| `data.axiom_health.top_contagion_sources` | axiom_health | 5 entries: name, file, severity, downstream_poisoned, direct_users |
| `data.axiom_health.milestones` | axiom_health | 8 entries: milestone name, poisoned_by list, severity |
| `data.sparkline` | sparkline | 70 entries: `{session, open, done}` sorted by session |
| `data.nodes` | nodes | 150 entries: id, label, phase, status, difficulty, file, sorry_count, contagion, integrity, blocks, blockedBy |

## Architecture Patterns

### Card Data Mapping

Each card maps to specific data fields and expand content:

| Card | Count Source | Trust Color | Expand Source |
|------|-------------|-------------|---------------|
| **Sorry Countdown** | `axiom_health.sorry_count` | `trust-sorry` (amber) | `nodes` filtered by `sorry_count > 0`, sorted by sorry_count desc. Show top ~10 nodes with label, sorry_count, status |
| **Done Proofs** | `axiom_health.done_count` | `trust-proved` (green) | `nodes` filtered by `status === 'done'`. Show count by phase grouping |
| **Contagion Chains** | `axiom_health.contagion_chains` | `trust-poisoned` (dark red) | `axiom_health.top_contagion_sources` (5 entries) + `milestones` (8 entries). Show source name, file, downstream count, severity |
| **True Placeholders** | `axiom_health.true_placeholder_count` | `trust-unplanned` (crimson) | Count only (4) -- no per-declaration names in current data. Show explanation of what True placeholders are |
| **Instance Sorrys** | `axiom_health.instance_sorry_count` | `trust-poisoned` (dark red) | Count only (4) -- no per-declaration names in current data. Show explanation of typeclass resolution danger |

### Card HTML Structure

Follow the Phase 5 validation card pattern adapted for stacked layout:

```html
<!-- Each card -->
<div class="health-card" data-metric="sorry">
  <div class="health-card-header">
    <span class="health-card-count trust-sorry">121</span>
    <div class="health-card-info">
      <span class="health-card-label">Open Sorrys</span>
      <span class="health-card-desc">Unproved claims honestly tracked</span>
    </div>
    <span class="health-card-chevron">&#9660;</span>
  </div>
  <div class="health-card-body"></div>  <!-- lazy rendered on expand -->
</div>
```

### SVG Sparkline Architecture

The sparkline is a hand-rolled SVG with these components:

```
+------------------------------------------------------------------+
|  600 |                                              .--' (done)   |
|      |                                    .---''''''              |  Y-axis
|  300 |                          .---''''''                        |  (done)
|      |              .---''''''''                                  |
|    0 +---.------.-------.-------.-------.-------.-------.--------+
|       68   80     90     100     110     120     130     149      |
|  158 |                                                            |
|      |  \                                                         |  Y-axis
|  130 |    \_.---.   .--.__                                        |  (open)
|      |             v       \.__  .--.__                            |
|  105 |                          v      \.__  .___                 |
+------------------------------------------------------------------+
```

**Key design decisions:**
- **Dual Y-axes required:** Open (105-158) and Done (202-600) are on very different scales. Using a single Y-axis would make the open line nearly flat. Solution: normalize each line independently to the SVG height.
- **viewBox:** Use `0 0 800 200` -- wide and short, appropriate for a sparkline in a section panel.
- **Padding:** 40px left (Y labels), 40px right (Y labels), 20px top, 20px bottom.
- **Polyline, not path:** Two `<polyline>` elements with `fill="none"` and `stroke-width="2"`. Simpler than `<path>` for point-to-point lines.
- **Coordinate mapping:** X maps session index (0-69) to pixel range. Y maps value to inverted pixel range (SVG Y=0 is top).
- **Non-consecutive sessions:** Map by array index, not session number. Gaps (7 found in data) are ignored -- the sparkline shows progression, not calendar time.
- **Area fill:** Optional subtle gradient fill below each line for visual weight.

### SVG Coordinate Mapping

```javascript
// Given: data.sparkline = [{session, open, done}, ...]
var points = data.sparkline;
var n = points.length;  // 70

// SVG dimensions
var W = 800, H = 200;
var PAD_L = 40, PAD_R = 40, PAD_T = 20, PAD_B = 20;
var plotW = W - PAD_L - PAD_R;  // 720
var plotH = H - PAD_T - PAD_B;  // 160

// Y-axis ranges (computed from data)
var openMin = Math.min(...opens), openMax = Math.max(...opens);
var doneMin = Math.min(...dones), doneMax = Math.max(...dones);

// Map functions
function xOf(i) { return PAD_L + (i / (n - 1)) * plotW; }
function yOpen(val) {
  return PAD_T + (1 - (val - openMin) / (openMax - openMin)) * plotH;
}
function yDone(val) {
  return PAD_T + (1 - (val - doneMin) / (doneMax - doneMin)) * plotH;
}

// Build polyline points string
var openPoints = points.map(function(p, i) {
  return xOf(i) + ',' + yOpen(p.open);
}).join(' ');
var donePoints = points.map(function(p, i) {
  return xOf(i) + ',' + yDone(p.done);
}).join(' ');
```

### Tooltip Implementation

```
Approach: mousemove on <svg>, compute nearest data point, show positioned div.
```

1. **Hit detection:** On `mousemove`, compute `mouseX` relative to SVG, find nearest data point index by `Math.round((mouseX - PAD_L) / plotW * (n - 1))`.
2. **Tooltip div:** A `position:absolute` div inside the section container (not inside the SVG -- SVG `<foreignObject>` has cross-browser issues).
3. **Content:** `Session {num}: {open} open, {done} done`.
4. **Positioning:** Place tooltip above the cursor, clamped to SVG bounds.
5. **Hide on mouseleave.**

### Integration Points

**1. renderParadigmContent (line 6847):**
Replace the placeholder string:
```javascript
// Before:
+ buildContentSection('Axiom Health', 'trust-sorry',
    'Loaded \u2014 Phase 8 renders axiom health here', 'axiom-health')

// After:
+ buildContentSection('Axiom Health', 'trust-sorry',
    renderAxiomHealth(data), 'axiom-health')
```

**2. Event delegation (line 6852):**
Add handler for health card expand/collapse in the existing `content.addEventListener('click', ...)`:
```javascript
var healthHeader = e.target.closest('.health-card-header');
if (healthHeader) {
  toggleHealthCard(healthHeader, data);
  return;
}
```

**3. Sparkline tooltip (separate event):**
Add `mousemove` and `mouseleave` listeners on the sparkline SVG element after content is rendered. This can go right after the existing event delegation setup.

**4. CSS additions:**
New classes in `paradigm.js` PARADIGM_CSS:
- `.health-cards` -- stacked card container
- `.health-card` -- individual card
- `.health-card-header` -- clickable header row
- `.health-card-count` -- large count number
- `.health-card-info` -- label + description
- `.health-card-label` -- metric name
- `.health-card-desc` -- one-line explanation
- `.health-card-chevron` -- expand arrow
- `.health-card-body` -- expand content (max-height transition)
- `.health-sparkline` -- SVG container
- `.health-tooltip` -- hover tooltip

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Chart rendering | D3.js, Chart.js, Observable Plot | Hand-rolled SVG `<polyline>` | Out of scope per requirements, ESM incompatible with Worker. SVG polyline is 20 lines of coordinate math |
| Tooltip library | Tippy.js, Floating UI | Positioned `<div>` with mousemove | One tooltip in one location. A library adds 20KB for nothing |
| Expand/collapse animation | Custom JS animation | CSS `max-height` transition | Existing Phase 5 pattern, zero JS needed for the animation itself |

## Common Pitfalls

### Pitfall 1: Single Y-Axis for Dual-Scale Data
**What goes wrong:** Open sorrys (105-158 range) appear as a nearly flat line when plotted on the same Y-axis as done proofs (202-600 range).
**Why it happens:** The done count is 4x the open count. A single scale compresses the smaller series.
**How to avoid:** Normalize each line independently to the SVG plot height. Show separate Y-axis labels on left (done, green) and right (open, amber). Or compute per-line min/max and map each independently.
**Warning signs:** The open line looks flat or barely varies.

### Pitfall 2: Template Literal Apostrophe Escaping
**What goes wrong:** Using `\'` inside template literals in shell.js causes blank page on deploy.
**Why it happens:** The Cloudflare Worker bundles template literals; backslash-escaped quotes break the string boundary.
**How to avoid:** Use `\u0027` for all apostrophes in string concatenation within shell.js. Confirmed: 10 existing uses of `\u0027` in the file.
**Warning signs:** Dashboard smoke test fails with blank page (body.innerText.length < 100).

### Pitfall 3: SVG Coordinate System Inversion
**What goes wrong:** Lines appear upside-down -- higher values render lower on screen.
**Why it happens:** SVG Y-axis goes top-to-bottom (Y=0 is top), but data Y-axis is bottom-to-top.
**How to avoid:** Invert Y mapping: `y = PAD_T + (1 - normalized) * plotH`.
**Warning signs:** The "done" line (should go up) goes down instead.

### Pitfall 4: Tooltip Positioning Outside SVG
**What goes wrong:** Tooltip clips at SVG boundary or appears in wrong position.
**Why it happens:** Placing tooltip inside SVG as `<foreignObject>` has cross-browser issues. Or using SVG coordinates instead of page coordinates.
**How to avoid:** Use a sibling `<div>` positioned absolutely relative to the section container. Compute position from mouse event `offsetX`/`offsetY` on the SVG, then position the div.
**Warning signs:** Tooltip appears off-screen or flickers.

### Pitfall 5: Missing Data Guard
**What goes wrong:** `renderAxiomHealth(data)` throws when `data.axiom_health` is null/undefined (e.g., stale KV data).
**Why it happens:** Data may not have the axiom_health key if paradigm-data.json was generated by an older script version.
**How to avoid:** Guard at function entry: `if (!data || !data.axiom_health) return '';`. Same pattern as `renderValidationResults`.
**Warning signs:** Blank paradigm page, JS console error.

### Pitfall 6: Large Expand Content Blocks Layout
**What goes wrong:** Expanding a card with many declarations (sorry countdown has 54 nodes) causes massive layout shift.
**Why it happens:** All 54 nodes rendered at once, `max-height` transition covers huge range.
**How to avoid:** Show top 10-15 declarations with a "Show all N" link. Lazy-render only on expand (Phase 5 pattern: `if (bodyEl.innerHTML.trim() === '')` guard).
**Warning signs:** Janky expand animation, scroll position jumps.

## Code Examples

### Pattern 1: Card Rendering (follows Phase 5 validation card)

```javascript
function renderAxiomHealth(data) {
  if (!data || !data.axiom_health) return '';
  var ah = data.axiom_health;

  var cards = [
    { key: 'sorry', count: ah.sorry_count || 0,
      label: 'Open Sorrys', trustClass: 'trust-sorry',
      desc: 'Unproved claims \u2014 honestly tracked, each with a typed signature' },
    { key: 'done', count: ah.done_count || 0,
      label: 'Proved Theorems', trustClass: 'trust-proved',
      desc: 'Machine-checked proofs verified by the Lean kernel' },
    { key: 'contagion', count: ah.contagion_chains || 0,
      label: 'Contagion Chains', trustClass: 'trust-poisoned',
      desc: 'Sorry\u0027d definitions whose values silently poison downstream theorems' },
    { key: 'placeholders', count: ah.true_placeholder_count || 0,
      label: 'True Placeholders', trustClass: 'trust-unplanned',
      desc: 'Structure fields weakened to True \u2014 invisible to sorry scanning' },
    { key: 'instances', count: ah.instance_sorry_count || 0,
      label: 'Instance Sorrys', trustClass: 'trust-poisoned',
      desc: 'Sorry\u0027d typeclass instances that propagate via silent resolution' },
  ];

  var html = '<div class="health-cards">';
  for (var i = 0; i < cards.length; i++) {
    var c = cards[i];
    html += '<div class="health-card" data-metric="' + c.key + '">'
      + '<div class="health-card-header">'
      + '<span class="health-card-count ' + c.trustClass + '">' + c.count + '</span>'
      + '<div class="health-card-info">'
      + '<span class="health-card-label">' + c.label + '</span>'
      + '<span class="health-card-desc">' + c.desc + '</span>'
      + '</div>'
      + '<span class="health-card-chevron">\u25BC</span>'
      + '</div>'
      + '<div class="health-card-body"></div>'
      + '</div>';
  }
  html += '</div>';

  // Sparkline
  html += renderSparkline(data);

  return html;
}
```

### Pattern 2: SVG Sparkline

```javascript
function renderSparkline(data) {
  var points = data.sparkline;
  if (!points || points.length < 2) return '';

  var n = points.length;
  var W = 800, H = 200;
  var PAD = { l: 44, r: 44, t: 24, b: 28 };
  var plotW = W - PAD.l - PAD.r;
  var plotH = H - PAD.t - PAD.b;

  // Compute ranges
  var opens = points.map(function(p) { return p.open; });
  var dones = points.map(function(p) { return p.done; });
  var openMin = Math.min.apply(null, opens);
  var openMax = Math.max.apply(null, opens);
  var doneMin = Math.min.apply(null, dones);
  var doneMax = Math.max.apply(null, dones);

  function xOf(i) { return PAD.l + (i / (n - 1)) * plotW; }
  function yOpen(v) {
    var norm = openMax === openMin ? 0.5 : (v - openMin) / (openMax - openMin);
    return PAD.t + (1 - norm) * plotH;
  }
  function yDone(v) {
    var norm = doneMax === doneMin ? 0.5 : (v - doneMin) / (doneMax - doneMin);
    return PAD.t + (1 - norm) * plotH;
  }

  var openPts = points.map(function(p, i) {
    return xOf(i).toFixed(1) + ',' + yOpen(p.open).toFixed(1);
  }).join(' ');
  var donePts = points.map(function(p, i) {
    return xOf(i).toFixed(1) + ',' + yDone(p.done).toFixed(1);
  }).join(' ');

  var svg = '<div class="health-sparkline-wrap" style="position:relative">'
    + '<svg class="health-sparkline" viewBox="0 0 ' + W + ' ' + H + '"'
    + ' preserveAspectRatio="xMidYMid meet"'
    + ' style="width:100%;height:auto;display:block">'
    // Y-axis labels (left = done/green, right = open/amber)
    + '<text x="' + (PAD.l - 4) + '" y="' + PAD.t + '"'
    + ' text-anchor="end" fill="var(--trust-proved)" font-size="10">' + doneMax + '</text>'
    + '<text x="' + (PAD.l - 4) + '" y="' + (H - PAD.b) + '"'
    + ' text-anchor="end" fill="var(--trust-proved)" font-size="10">' + doneMin + '</text>'
    + '<text x="' + (W - PAD.r + 4) + '" y="' + PAD.t + '"'
    + ' text-anchor="start" fill="var(--trust-sorry)" font-size="10">' + openMax + '</text>'
    + '<text x="' + (W - PAD.r + 4) + '" y="' + (H - PAD.b) + '"'
    + ' text-anchor="start" fill="var(--trust-sorry)" font-size="10">' + openMin + '</text>'
    // Polylines
    + '<polyline points="' + donePts + '"'
    + ' fill="none" stroke="var(--trust-proved)" stroke-width="2" stroke-linejoin="round"/>'
    + '<polyline points="' + openPts + '"'
    + ' fill="none" stroke="var(--trust-sorry)" stroke-width="2" stroke-linejoin="round"/>'
    + '</svg>'
    + '<div class="health-tooltip" style="display:none"></div>'
    + '</div>';

  return svg;
}
```

### Pattern 3: Tooltip via mousemove

```javascript
// After content.innerHTML is set in renderParadigmContent:
var sparkSvg = content.querySelector('.health-sparkline');
var tooltip = content.querySelector('.health-tooltip');
if (sparkSvg && tooltip && data.sparkline) {
  var pts = data.sparkline;
  sparkSvg.addEventListener('mousemove', function(e) {
    var rect = sparkSvg.getBoundingClientRect();
    var mouseX = e.clientX - rect.left;
    var svgW = rect.width;
    var padLFrac = 44 / 800;  // PAD.l / W
    var padRFrac = 44 / 800;
    var plotFrac = 1 - padLFrac - padRFrac;
    var normX = (mouseX / svgW - padLFrac) / plotFrac;
    var idx = Math.round(normX * (pts.length - 1));
    idx = Math.max(0, Math.min(pts.length - 1, idx));
    var p = pts[idx];
    tooltip.textContent = 'Session ' + p.session + ': '
      + p.open + ' open, ' + p.done + ' done';
    tooltip.style.display = 'block';
    tooltip.style.left = mouseX + 'px';
    tooltip.style.bottom = '100%';  // above SVG
  });
  sparkSvg.addEventListener('mouseleave', function() {
    tooltip.style.display = 'none';
  });
}
```

### Pattern 4: Event Delegation for Card Expand

```javascript
// Inside existing content.addEventListener('click', function(e) { ... })
var healthHeader = e.target.closest('.health-card-header');
if (healthHeader) {
  toggleHealthCard(healthHeader, data);
  return;
}
```

### Pattern 5: Lazy Expand Content

```javascript
function toggleHealthCard(headerEl, data) {
  var wasExpanded = headerEl.classList.contains('expanded');
  headerEl.classList.toggle('expanded');
  var bodyEl = headerEl.nextElementSibling;
  if (!bodyEl) return;
  bodyEl.classList.toggle('expanded');

  // Lazy render on first expand
  if (!wasExpanded && bodyEl.innerHTML.trim() === '') {
    var cardEl = headerEl.parentElement;
    var metric = cardEl.getAttribute('data-metric');
    bodyEl.innerHTML = buildHealthExpandContent(metric, data);
  }
}
```

## Expand Content Strategy Per Card

### Sorry Countdown Expand
Source: `data.nodes` filtered by `sorry_count > 0`, sorted descending.
Show: Top 10 nodes as mini-rows: `label (sorry_count sorrys) -- status`.
Each row links to the file on GitHub.

### Done Proofs Expand
Source: `data.nodes` filtered by `status === 'done'`.
Show: Count by phase grouping (e.g., "Phase 1: 12 nodes, Phase 2: 8 nodes...").
Optional: list top 5 most recently proved (no date data though -- just show count per phase).

### Contagion Chains Expand
Source: `data.axiom_health.top_contagion_sources` (5 entries) + `milestones` (8 entries).
Show: Two sub-sections:
1. "Top Sources" -- name, file, severity badge, downstream_poisoned count
2. "Milestone Status" -- milestone name, clean/poisoned badge, poisoned_by list

### True Placeholders Expand
Source: Count only (4). No per-declaration names in current data.
Show: Explanation paragraph: "True placeholder fields in structures (e.g., `smooth : True := trivial`) are invisible to sorry scanning and silently weaken all dependent theorems. Currently 4 detected across the codebase."

### Instance Sorrys Expand
Source: Count only (4). No per-declaration names in current data.
Show: Explanation paragraph: "Sorry'd typeclass instances propagate via Lean's implicit resolution. Downstream code shows no `sorry` but depends on unproved axioms. Currently 4 critical instances detected."

## SVG Technical Details

### Data Characteristics (verified from .paradigm-data.json)
- 70 data points (not 67 as originally estimated)
- Session range: 68 to 149
- 7 non-consecutive gaps (sessions skip 1-3 numbers at 7 locations)
- Open range: 105-158 (ratio ~1.5x)
- Done range: 202-600 (ratio ~3x)
- Lines cross: open decreases overall while done increases

### viewBox Choice: `0 0 800 200`
- Aspect ratio ~4:1 suits a wide sparkline in a section panel
- `preserveAspectRatio="xMidYMid meet"` for responsive scaling
- CSS `width:100%; height:auto` for fluid layout
- Padding: 44px sides (for Y-axis labels), 24px top, 28px bottom (for X-axis labels)

### Non-Consecutive Session Handling
Map by array index, not session number. This avoids gaps in the line and keeps spacing uniform. The X-axis labels (if shown) use actual session numbers at evenly spaced intervals.

### Area Fill (optional, Claude's discretion)
Subtle gradient fill below each polyline:
```svg
<linearGradient id="done-fill" x1="0" y1="0" x2="0" y2="1">
  <stop offset="0%" stop-color="var(--trust-proved)" stop-opacity="0.15"/>
  <stop offset="100%" stop-color="var(--trust-proved)" stop-opacity="0"/>
</linearGradient>
<polygon points="{first_x},{bottom} {donePts} {last_x},{bottom}"
  fill="url(#done-fill)"/>
```

## CSS Requirements

New CSS classes for paradigm.js (follows existing naming patterns):

```css
/* Health cards container */
.health-cards {
  display: flex;
  flex-direction: column;
  gap: 8px;
  margin-bottom: 20px;
}

/* Individual card */
.health-card {
  background: var(--bg2);
  border: 1px solid var(--border);
  border-radius: 8px;
  overflow: hidden;
}

/* Card header (clickable) */
.health-card-header {
  padding: 12px 16px;
  cursor: pointer;
  display: flex;
  align-items: center;
  gap: 12px;
  transition: background 0.15s;
}
.health-card-header:hover {
  background: var(--bg3);
}

/* Count number */
.health-card-count {
  font-size: 24px;
  font-weight: 700;
  min-width: 48px;
  text-align: right;
  flex-shrink: 0;
}

/* Label + description */
.health-card-info {
  flex: 1;
  display: flex;
  flex-direction: column;
  gap: 2px;
  min-width: 0;
}
.health-card-label {
  font-size: 14px;
  font-weight: 600;
  color: var(--heading-color);
}
.health-card-desc {
  font-size: 12px;
  color: var(--text3);
  line-height: 1.4;
}

/* Expand chevron */
.health-card-chevron {
  font-size: 10px;
  color: var(--text3);
  transition: transform 200ms ease;
  flex-shrink: 0;
}
.health-card-header.expanded .health-card-chevron {
  transform: rotate(180deg);
}

/* Expand body */
.health-card-body {
  max-height: 0;
  overflow: hidden;
  transition: max-height 0.3s ease;
}
.health-card-body.expanded {
  max-height: 4000px;
  padding: 0 16px 16px;
}

/* Sparkline wrapper */
.health-sparkline-wrap {
  position: relative;
  margin-top: 12px;
}

/* Tooltip */
.health-tooltip {
  position: absolute;
  background: var(--bg2);
  border: 1px solid var(--border);
  border-radius: 4px;
  padding: 4px 8px;
  font-size: 12px;
  color: var(--text);
  pointer-events: none;
  white-space: nowrap;
  z-index: 10;
  transform: translateX(-50%);
}
```

### Mobile Override

```css
@media (max-width: 768px) {
  .health-card-count {
    font-size: 20px;
    min-width: 40px;
  }
  .health-card-label {
    font-size: 13px;
  }
}
```

## Validation Architecture

### Test Framework
| Property | Value |
|----------|-------|
| Framework | Dashboard smoke test (Puppeteer) |
| Config file | `tests/dashboard-smoke.js` |
| Quick run command | `node tests/dashboard-smoke.js` |
| Full suite command | `node tests/dashboard-smoke.js` (single test) |

### Phase Requirements to Test Map
| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| HEALTH-01 | 5 health cards render with counts | smoke | `node tests/dashboard-smoke.js` (checks page not blank) | Yes |
| HEALTH-02 | Cards expand to show declarations | manual | Click each card header, verify expand content renders | N/A |
| HEALTH-04 | SVG sparkline renders with two lines | smoke | Extend smoke test to check `.health-sparkline` selector exists | Wave 0 |

### Sampling Rate
- **Per task commit:** `node tests/dashboard-smoke.js`
- **Per wave merge:** `node tests/dashboard-smoke.js` + manual visual review
- **Phase gate:** Smoke test green + visual verification of all 5 cards + sparkline + tooltip

### Wave 0 Gaps
- [ ] Extend `tests/dashboard-smoke.js` to assert `.health-sparkline` SVG element exists on `/paradigm` page
- [ ] Manual test checklist: verify all 5 card counts match data, expand each card, hover sparkline tooltip

## Sources

### Primary (HIGH confidence)
- `.paradigm-data.json` -- direct inspection of actual data: axiom_health shape, sparkline values, nodes array structure
- `dashboard/src/html/shell.js` -- line 6806-6885: renderParadigmContent, buildContentSection, event delegation
- `dashboard/src/styles/paradigm.js` -- all 804 lines: existing CSS class patterns, trust color variables
- `scripts/extract-paradigm-data.py` -- lines 423-506 (extract_axiom_health), lines 741-784 (extract_sparkline): exact data extraction logic
- `dashboard/src/styles/theme.js` -- lines 159-164: trust color CSS variable definitions

### Secondary (MEDIUM confidence)
- Phase 5 research/implementation -- validation card pattern verified as working reference
- CONTEXT.md decisions D-01 through D-05 -- locked constraints from user

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH -- all data verified in actual .paradigm-data.json, all integration points identified in shell.js
- Architecture: HIGH -- follows established Phase 5 pattern, data shapes fully inspected, coordinate math verified against real value ranges
- Pitfalls: HIGH -- template literal escaping confirmed (10 existing uses), dual-scale issue identified from actual data ranges, SVG coordinate inversion is standard

**Research date:** 2026-04-04
**Valid until:** 2026-05-04 (stable -- dashboard infrastructure unlikely to change)
