# Dashboard Refactor Implementation Plan

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Consolidate three dashboard views (graph, table, live) into one Worker with unified styling, fix all identified bugs, and update Wrangler config.

**Architecture:** Single Cloudflare Worker file (`dashboard/src/index.js`) serves three routes: `/` (graph, master style), `/table`, `/live`. Graph view is the canonical design — table and live views adopt its color palette, font stack, and layout patterns. Shared JS constants (colors, phases, utilities) are injected once via a `SHARED_JS` template string prepended to each view's `<script>`.

**Tech Stack:** Vanilla JS, Cloudflare Workers, KV storage, Wrangler CLI

---

## File Structure

| File | Action | Responsibility |
|------|--------|---------------|
| `dashboard/src/index.js` | Rewrite | Single Worker: routing, API handlers, 3 HTML views |
| `dashboard/wrangler.toml` | Modify | Add route config, update compat date |
| `worker-v2.js` | Delete | Orphaned; live view merged into index.js |

All three views are embedded HTML strings in index.js (no build step, no external files).

---

## Chunk 1: Shared Infrastructure + API Layer + Wrangler Config

### Task 1: Update wrangler.toml

**Files:**
- Modify: `dashboard/wrangler.toml`

- [ ] **Step 1: Update wrangler.toml**

```toml
name = "physproof-dash"
main = "src/index.js"
compatibility_date = "2025-12-01"
workers_dev = true
account_id = "f147199da519d1151f96b3d40046da07"

routes = [
  { pattern = "physproof.thisness.us/*", zone_name = "thisness.us" }
]

[[kv_namespaces]]
binding = "PHYSPROOF"
id = "90152179d9ea4543b3854343fcab86ab"
```

- [ ] **Step 2: Commit**

```bash
git add dashboard/wrangler.toml
git commit -m "chore: update wrangler compat date and add route config"
```

### Task 2: Rewrite Worker routing + API layer + shared constants

**Files:**
- Modify: `dashboard/src/index.js` (lines 1-183 — the export + API + defaultState)

- [ ] **Step 1: Write the new Worker shell with routing for all 3 views + shared JS**

The Worker export and API handlers stay mostly the same but:
- Add `/live` route serving `LIVE_HTML`
- Keep `/` → `GRAPH_HTML`, `/table` → `DASHBOARD_HTML`
- Extract `SHARED_JS` constant containing unified colors, phases, utilities

The `SHARED_JS` block contains:
```javascript
const SHARED_JS = `
const STATUS_COLORS = {
  done: "#1D9E75", ready: "#BA7517", open: "#888780",
  blocked: "#5F5E5A", stuck: "#E24B4A", "in-progress": "#185FA5",
};
const PHASE_COLORS = { 1: "#1D9E75", 2: "#534AB7", 3: "#D85A30", 4: "#185FA5", 5: "#993556" };
const PHASE_NAMES = { 1: "Foundations", 2: "Classical Gauge", 3: "Axiomatic QFT", 4: "Lattice", 5: "The Prize" };
function getPhase(file) {
  if (!file) return 1;
  var f = file.toLowerCase();
  if (f.includes("target") || f.includes("massgap")) return 5;
  if (f.includes("lattice") || f.includes("continuum") || f.includes("transfer") || f.includes("wilson")) return 4;
  if (f.includes("qft") || f.includes("wightman") || f.includes("osterwalder") || f.includes("fock") || f.includes("freefield") || f.includes("free_field") || f.includes("brst") || f.includes("renorm") || f.includes("schrodinger")) return 3;
  if (f.includes("gauge") || f.includes("bundle") || f.includes("connection") || f.includes("curvature") || f.includes("hodge") || f.includes("lie") || f.includes("classical") || f.includes("lagrang") || f.includes("hamilton") || f.includes("noether") || f.includes("maxwell") || f.includes("yang")) return 2;
  return 1;
}
function relTime(iso) {
  if (!iso) return "never";
  var m = Math.floor((Date.now() - new Date(iso)) / 60000);
  if (m < 1) return "just now";
  if (m < 60) return m + "m ago";
  var h = Math.floor(m / 60);
  if (h < 24) return h + "h ago";
  return Math.floor(h / 24) + "d ago";
}
function esc(s) { return (s || "").replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;"); }
`;
```

Routing block:
```javascript
// === Dashboard Views ===
if (path === "/" || path === "/index.html") {
  return new Response(GRAPH_HTML, { headers: { "Content-Type": "text/html; charset=utf-8" } });
}
if (path === "/table") {
  return new Response(DASHBOARD_HTML, { headers: { "Content-Type": "text/html; charset=utf-8" } });
}
if (path === "/live") {
  return new Response(LIVE_HTML, { headers: { "Content-Type": "text/html; charset=utf-8" } });
}
```

- [ ] **Step 2: Verify API endpoints are unchanged**

All existing API handlers (`/api/state`, `/api/sync`, `/api/session`, `/api/event`, `/api/events`, `/api/history`, `/api/claude-md`) remain identical.

- [ ] **Step 3: Commit**

```bash
git add dashboard/src/index.js
git commit -m "refactor: add shared JS constants and /live route"
```

---

## Chunk 2: Graph View Fixes (Master Style)

### Task 3: Fix mergeApiData to update status + difficulty from API

**Files:**
- Modify: `dashboard/src/index.js` (graph view section, `mergeApiData` function around line 803)

- [ ] **Step 1: Rewrite mergeApiData**

Current code only updates `sorry` count. New code also updates `status` and `difficulty`:

```javascript
function mergeApiData(sorrys) {
  if (!sorrys || !sorrys.length) return;
  // Build map: normalized file path -> aggregated data
  var fileMap = {};
  sorrys.forEach(function(s) {
    var f = (s.file || "").replace(/^PhysProof\//, "");
    if (!fileMap[f]) fileMap[f] = { count: 0, done: 0, total: 0, statuses: [], difficulties: [] };
    fileMap[f].total++;
    if (s.status === "done") fileMap[f].done++;
    fileMap[f].statuses.push(s.status);
    if (s.difficulty) fileMap[f].difficulties.push(s.difficulty);
  });
  NODES.forEach(function(n) {
    var fm = fileMap[n.file];
    if (fm) {
      n.sorry = fm.total - fm.done;
      // Derive node status from sorry statuses in that file
      if (fm.done === fm.total) {
        n.status = "done";
      } else if (fm.statuses.indexOf("stuck") >= 0) {
        n.status = "stuck";
      } else if (fm.statuses.indexOf("in-progress") >= 0) {
        n.status = "in-progress";
      } else if (fm.statuses.some(function(st) { return st === "ready"; })) {
        n.status = "ready";
      } else if (fm.statuses.every(function(st) { return st === "blocked" || st === "done"; })) {
        n.status = "blocked";
      }
      // Use highest difficulty from file
      var diffOrder = ["trivial","easy","medium","hard","very-hard","millennium"];
      var maxDiff = 0;
      fm.difficulties.forEach(function(d) {
        var idx = diffOrder.indexOf(d);
        if (idx > maxDiff) maxDiff = idx;
      });
      if (fm.difficulties.length > 0) n.difficulty = diffOrder[maxDiff];
    }
  });
}
```

- [ ] **Step 2: Commit**

```bash
git add dashboard/src/index.js
git commit -m "fix: graph mergeApiData now updates status and difficulty from API"
```

### Task 4: Add nav links to all three views in graph header

**Files:**
- Modify: `dashboard/src/index.js` (graph view HTML, around line 639)

- [ ] **Step 1: Update graph header nav**

Replace the single "Table view" link with links to all views:

```html
<div style="display:flex;gap:6px">
  <a href="/table" class="nav-link">Table</a>
  <a href="/live" class="nav-link">Live</a>
</div>
```

- [ ] **Step 2: Commit**

```bash
git add dashboard/src/index.js
git commit -m "feat: add nav links to table and live views in graph header"
```

### Task 5: Replace graph view's inline shared code with SHARED_JS

**Files:**
- Modify: `dashboard/src/index.js` (graph view `<script>` section)

- [ ] **Step 1: Remove duplicated constants from graph view**

Remove the graph view's own definitions of `STATUS_COLORS`, `PHASES` (rename usages to use `PHASE_COLORS`/`PHASE_NAMES`), `esc()`, and time formatting — these now come from `SHARED_JS`.

Insert `${SHARED_JS}` at the top of the graph view's `<script>` tag. Keep graph-specific code: `NODES`, `NODE_REFS`, `EDGES`, `renderGraph()`, `renderDetail()`, etc.

- [ ] **Step 2: Commit**

```bash
git add dashboard/src/index.js
git commit -m "refactor: graph view uses shared JS constants"
```

---

## Chunk 3: Table View Fixes

### Task 6: Fix table view to use shared constants + add XSS escaping

**Files:**
- Modify: `dashboard/src/index.js` (table view HTML section, around line 189-528)

- [ ] **Step 1: Replace table view's inline constants with SHARED_JS**

Remove table view's own `STATUS_COLORS`, `PHASE_META`, `getPhase()`, `relativeTime()` definitions. Insert `${SHARED_JS}` at top of table `<script>`. Update references: `PHASE_META[p].name` → `PHASE_NAMES[p]`, `PHASE_META[p].color` → `PHASE_COLORS[p]`, `relativeTime()` → `relTime()`.

- [ ] **Step 2: Add esc() calls to sorry name and file**

In the sorry row rendering (around line 446):
```javascript
'<div class="sorry-name">'+esc(s.name || 'unknown')+'</div>'
'<div class="sorry-file">'+esc(s.file || '')+'</div>'
```

- [ ] **Step 3: Fix sorry-row grid — add class for blocks column**

Change the grid template to properly accommodate 6 columns:
```css
.sorry-row { grid-template-columns: 24px 1fr 80px 70px 50px 50px; }
```

Give blocks column its own class:
```css
.sorry-blocks { font-size: 10px; color: var(--text3); text-align: right; }
```

Mobile rule:
```css
@media (max-width: 640px) {
  .sorry-row { grid-template-columns: 20px 1fr 60px 50px; }
  .sorry-file, .sorry-count, .sorry-blocks { display: none; }
}
```

- [ ] **Step 4: Fix chart label — "open" line should plot d.total, not d.total + d.done**

In `renderChart()`, the total line should just be `d.total` (which is already open count):
```javascript
const maxVal = Math.max(...data.map(d => Math.max(d.total || 0, d.done || 0)), 1);
const totalLine = data.map((d, i) => `${i === 0 ? 'M' : 'L'}${x(i).toFixed(1)} ${y(d.total).toFixed(1)}`).join(' ');
```

- [ ] **Step 5: Add nav links to table view header**

Add links to graph and live views:
```html
<a href="/" style="...">Graph</a>
<a href="/live" style="...">Live</a>
```

- [ ] **Step 6: Update table view colors to match graph palette**

Table view CSS variables should match graph view exactly:
```css
:root {
  --bg: #0d0d0d; --bg1: #111; --bg2: #1a1a1a;
  --border: #222; --text: #ccc; --text2: #888; --text3: #555;
  --green: #1D9E75; --amber: #BA7517; --red: #E24B4A;
  --blue: #185FA5; --purple: #534AB7; --coral: #D85A30;
  --pink: #993556; --gray: #5F5E5A;
}
```

(Currently `--bg` is `#0a0a0a` in table vs `#0d0d0d` in graph — standardize to graph's.)

- [ ] **Step 7: Commit**

```bash
git add dashboard/src/index.js
git commit -m "fix: table view XSS, grid layout, chart labels, unified colors"
```

---

## Chunk 4: Live View Integration

### Task 7: Port worker-v2.js live view into index.js as LIVE_HTML

**Files:**
- Modify: `dashboard/src/index.js` (add `LIVE_HTML` constant)
- Delete: `worker-v2.js`

- [ ] **Step 1: Create LIVE_HTML constant**

Port `worker-v2.js` lines 119-450 (the `DASHBOARD_HTML` from that file) as `LIVE_HTML` in `dashboard/src/index.js`. Adaptations:
- Use `${SHARED_JS}` for shared constants instead of inline definitions
- Update CSS variables to match graph view palette (replace Tailwind colors)
- Add nav links to graph and table views in the header
- Keep: activity feed, proof journeys, discoveries, sorry sidebar, sessions panel
- Poll interval: keep 15s (appropriate for live view)

CSS color mapping (worker-v2 Tailwind → graph palette):
```
--green: #22c55e  → #1D9E75
--amber: #eab308  → #BA7517
--red: #ef4444    → #E24B4A
--blue: #3b82f6   → #185FA5
--purple: #a855f7 → #534AB7
--coral: #f97316  → #D85A30
--pink: #ec4899   → #993556
--cyan: #06b6d4   → #06b6d4 (keep, unique to live view events)
```

STATUS_COLORS mapping in live view JS:
```javascript
// Removed — now uses SHARED_JS STATUS_COLORS
// Only keep ICONS and TYPE_LABELS which are live-view-specific
```

- [ ] **Step 2: Add nav links to live view header**

```html
<div class="logo">PHYS<span>PROOF</span></div>
...
<div style="display:flex;gap:6px;align-items:center">
  <a href="/" class="nav-link">Graph</a>
  <a href="/table" class="nav-link">Table</a>
  <span class="sync-info">...</span>
</div>
```

Where `.nav-link` matches graph view styling:
```css
.nav-link { font-size: 10px; color: #999; text-decoration: none; padding: 4px 10px; border-radius: 4px; background: var(--bg2); border: 1px solid var(--border); }
.nav-link:hover { color: var(--amber); border-color: var(--amber); }
```

- [ ] **Step 3: Delete worker-v2.js**

```bash
rm worker-v2.js
```

- [ ] **Step 4: Commit**

```bash
git add dashboard/src/index.js
git rm worker-v2.js
git commit -m "feat: integrate live activity view, delete orphaned worker-v2.js"
```

---

## Chunk 5: Verification + Deploy

### Task 8: Local verification

- [ ] **Step 1: Verify Worker runs locally**

```bash
cd dashboard && npx wrangler dev
```

Test all routes:
- `http://localhost:8787/` — graph view loads, nodes render, nav shows Table + Live links
- `http://localhost:8787/table` — table view loads, sorry names are escaped, chart renders correctly, nav shows Graph + Live links
- `http://localhost:8787/live` — live view loads with unified colors, nav shows Graph + Table links
- `http://localhost:8787/api/state` — returns JSON

- [ ] **Step 2: Verify nav links work between all views**

Click through: Graph → Table → Live → Graph. All transitions work.

- [ ] **Step 3: Deploy**

```bash
cd dashboard && npm run deploy
```

- [ ] **Step 4: Verify production**

```bash
curl -s https://physproof.thisness.us/ | head -20
curl -s https://physproof.thisness.us/table | head -20
curl -s https://physproof.thisness.us/live | head -20
curl -s https://physproof.thisness.us/api/state | python3 -m json.tool | head -10
```

- [ ] **Step 5: Final commit**

```bash
git add -A
git commit -m "chore: dashboard refactor complete — unified 3-view worker"
```
