# Phase 2: Worker Integration - Research

**Researched:** 2026-04-03
**Domain:** Cloudflare Worker SPA routing, KV storage, bash sync pipeline
**Confidence:** HIGH

## Summary

Phase 2 wires the paradigm page into the existing Cloudflare Worker dashboard. Four integration points need changes: (1) `index.js` SPA route condition, (2) `routes.js` API endpoint + sync handler extension, (3) `shell.js` navigation and view dispatch, and (4) `push-dashboard.sh` payload assembly. All four follow established patterns already in the codebase with zero ambiguity about how to implement them.

The codebase is a single-file Cloudflare Worker built via esbuild. The SPA shell (`shell.js` at 10,068 lines) contains all client-side rendering. Navigation uses a `data-nav` attribute pattern with `navigateTo()` dispatching to `render*View()` functions. KV sync uses a single authenticated POST to `/api/sync` that writes multiple KV keys in parallel. The paradigm data from Phase 1 is 132KB -- well within the 25MB KV value limit and the 5MB sync payload safety net.

**Primary recommendation:** Make exactly the changes listed in the Architecture Patterns section below. Every change has an exact line number, an existing pattern to copy, and a clear before/after. This is pure plumbing -- no design decisions remain.

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions
- **D-01:** Extend existing `/api/sync` POST endpoint to accept a `paradigm_data` field in the sync payload. One endpoint, one auth check, follows existing pattern.
- **D-02:** `push-dashboard.sh` reads `.paradigm-data.json` and includes it in the sync payload as `paradigm_data`
- **D-03:** Worker stores paradigm data in KV key `paradigm-data` (same naming pattern as `current-state`)
- **D-04:** Paradigm tab appears as 2nd tab (after Graph, before Live): graph | paradigm | live | journals | data
- **D-05:** Mobile tab bar gets 5 tabs -- may need slight spacing adjustment
- **D-06:** `/paradigm` route serves the SPA shell (same as `/`, `/live`, `/data`) -- add to the path condition in `index.js:166`
- **D-07:** `/api/paradigm` GET endpoint returns paradigm-data JSON from KV -- add to `routes.js` following `/api/state` pattern
- **D-08:** `navigateTo('paradigm')` in shell.js calls a stub `renderParadigmView()` -- Phase 3 implements the actual rendering

### Claude's Discretion
- Loading placeholder text for the stub renderParadigmView()
- Error handling for missing KV data (fallback message)
- Mobile tab bar spacing details

### Deferred Ideas (OUT OF SCOPE)
None -- discussion stayed within phase scope
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| INFRA-01 | `/paradigm` route in Cloudflare Worker serving the page | Exact line (index.js:166) and pattern identified -- add `"/paradigm"` to path condition |
| INFRA-02 | `/api/paradigm` endpoint returning paradigm-data JSON from KV | Pattern from `/api/state` (routes.js:26-64) and simpler GET endpoints (routes.js:177-195) documented |
| INFRA-03 | Navigation link in dashboard nav (2nd tab per D-04) | Desktop nav (shell.js:1145-1149) and mobile tab bar (shell.js:1195-1206) patterns documented |
| DATA-07 | Pre-computed JSON pushed to `paradigm-data` KV key via push-dashboard.sh | Payload assembly pattern (push-dashboard.sh:328-345) and KV write pattern (routes.js:216-228) documented |
</phase_requirements>

## Standard Stack

No new libraries needed. This phase modifies existing files only.

### Core (already in project)
| Tool | Version | Purpose | Already Used |
|------|---------|---------|--------------|
| Cloudflare Workers | ES2022 target | Serverless edge runtime | Yes -- `dashboard/src/index.js` |
| Workers KV | N/A | Key-value storage | Yes -- `env.PHYSPROOF.get/put` throughout `routes.js` |
| esbuild | bundled | Build `src/` into `dist/index.js` | Yes -- `dashboard/esbuild.config.mjs` |
| bash + python3 | system | Sync pipeline | Yes -- `scripts/push-dashboard.sh` |

### No New Dependencies
This phase adds zero npm packages, zero new imports, zero new files. Every change is an amendment to an existing file.

## Architecture Patterns

### Change Map (4 files, 7 edits)

```
dashboard/src/index.js           [1 edit]   Add "/paradigm" to SPA route condition
dashboard/src/api/routes.js      [2 edits]  Add /api/paradigm GET + extend /api/sync POST
dashboard/src/html/shell.js      [4 edits]  VIEW_TITLES + VIEW_IDS + navLinks + navigateTo + tab bar + renderCurrentView + renderParadigmView stub + initial render
scripts/push-dashboard.sh        [1 edit]   Add paradigm_data to sync payload
```

### Edit 1: SPA Route Condition (`index.js:166`)

**Current code (line 166):**
```javascript
if (path === "/" || path === "/index.html" || path === "/live" || path === "/learn" || path === "/data") {
```

**Change:** Add `|| path === "/paradigm"` to the condition.

**Pattern:** Identical to how `/live`, `/learn`, `/data` are already listed. The SPA shell is returned for all dashboard routes; client JS decides what to render.

### Edit 2: `/api/paradigm` GET Endpoint (`routes.js`)

**Pattern to follow** (from simpler GET endpoints like `/api/references` at line 183):
```javascript
if (path === "/api/references") {
  const refs = await env.PHYSPROOF.get("references", "json") || { sources: [] };
  return Response.json(refs, { headers: apiHeaders });
}
```

**New handler** -- insert after the GET endpoints block (around line 195, before the `/api/sync` POST handler at line 198):
```javascript
if (path === "/api/paradigm") {
  const data = await env.PHYSPROOF.get("paradigm-data", "json") || null;
  return Response.json(data || { error: "No paradigm data synced yet" }, { headers: apiHeaders });
}
```

**Confidence:** HIGH -- follows exact pattern of 5+ existing GET endpoints in the same file.

### Edit 3: Extend `/api/sync` POST Handler (`routes.js:216-228`)

**Current KV writes block (lines 216-228):**
```javascript
var kvWrites = [env.PHYSPROOF.put("current-state", JSON.stringify(state))];
if (body.audit) kvWrites.push(env.PHYSPROOF.put("audit-db", JSON.stringify(body.audit)));
if (body.claude_md) kvWrites.push(env.PHYSPROOF.put("claude-md", body.claude_md));
// ... more conditional KV writes ...
if (body.mathlib_imports) kvWrites.push(env.PHYSPROOF.put("mathlib-imports", JSON.stringify(body.mathlib_imports)));
```

**Add one line** following the same `if (body.X) kvWrites.push(...)` pattern:
```javascript
if (body.paradigm_data) kvWrites.push(env.PHYSPROOF.put("paradigm-data", JSON.stringify(body.paradigm_data)));
```

**Insert after:** The `mathlib_imports` line (currently line 227), before the `last-sync` write (line 228).

**Confidence:** HIGH -- identical to 10+ existing conditional KV writes in the same block.

### Edit 4: Shell.js Navigation Updates (4 sub-edits)

**4a. VIEW_TITLES and VIEW_IDS (lines 705-711)**

Current:
```javascript
var VIEW_TITLES = {
  graph: 'PhysProof \u2014 Dependency Graph',
  live: 'PhysProof \u2014 Live Activity',
  learn: 'PhysProof \u2014 Learn',
  data: 'PhysProof \u2014 Experimental Data',
};
var VIEW_IDS = { '/': 'graph', '/live': 'live', '/learn': 'learn', '/data': 'data' };
```

Add to VIEW_TITLES:
```javascript
  paradigm: 'PhysProof \u2014 Paradigm',
```

Add to VIEW_IDS:
```javascript
  '/paradigm': 'paradigm',
```

**4b. Desktop navLinks array (lines 1145-1150)**

Current:
```javascript
var navLinks = [
  { href: '/', label: 'Graph', id: 'graph', tip: 'Dependency graph of all proof targets' },
  { href: '/live', label: 'Live', id: 'live', tip: 'Real-time session activity feed' },
  { href: '/data', label: 'Data', id: 'data', tip: 'Experimental physics data vs formal predictions' },
  { href: '/learn', label: 'Learn', id: 'learn', tip: 'Diagrams and documents about the project' },
];
```

Insert paradigm as 2nd item (after Graph, per D-04):
```javascript
var navLinks = [
  { href: '/', label: 'Graph', id: 'graph', tip: 'Dependency graph of all proof targets' },
  { href: '/paradigm', label: 'Paradigm', id: 'paradigm', tip: 'Empirically-certified formal physics methodology' },
  { href: '/live', label: 'Live', id: 'live', tip: 'Real-time session activity feed' },
  { href: '/data', label: 'Data', id: 'data', tip: 'Experimental physics data vs formal predictions' },
  { href: '/learn', label: 'Learn', id: 'learn', tip: 'Diagrams and documents about the project' },
];
```

**4c. Mobile tab bar (lines 1195-1206)**

Current tab bar HTML builds 4 nav tabs + search + theme buttons. Insert paradigm as 2nd tab:

Current order: graph | live | journals | data | search | theme
New order: graph | paradigm | live | journals | data | search | theme

Insert after the graph tab (line 1196), before the live tab (line 1197):
```javascript
+ '<a href="/paradigm" class="bottom-tab-item' + (currentView === 'paradigm' ? ' active' : '') + '" data-nav="paradigm">'
+ '<span class="bottom-tab-icon">&#9672;</span><span>Paradigm</span></a>'
```

Unicode `&#9672;` is a solid diamond (&#9672;) -- visually distinct from existing icons (square, triangle, book, compass). Claude's discretion allows choosing the icon.

**Note on 5-tab mobile layout (D-05):** Currently 4 nav tabs + 2 utility buttons = 6 items. Adding paradigm makes 7. The existing `bottom-tab-bar` CSS uses `display:flex` with no fixed widths, so items will naturally compress. May need `font-size` reduction on labels or switching to icon-only on narrow screens. This is a minor CSS tweak, not a structural change.

**4d. navigateTo pathMap and renderCurrentView (lines 6110, 9259-9273)**

In `navigateTo()` at line 6110:
```javascript
var pathMap = { graph: '/', live: '/live', learn: '/learn', data: '/data' };
```
Add: `paradigm: '/paradigm'`

In `renderCurrentView()` at lines 9259-9273:
```javascript
} else if (currentView === 'data') {
    renderDataView();
}
```
Add before the closing brace:
```javascript
} else if (currentView === 'paradigm') {
    renderParadigmView();
}
```

Also update the content style settings at lines 9262-9263 -- paradigm view should use `overflow: 'auto'` and `padding: '0'` like learn/data views (scrollable content, not fixed canvas):
```javascript
content.style.overflow = (currentView === 'learn' || currentView === 'data' || currentView === 'paradigm') ? 'auto' : 'hidden';
content.style.padding = (currentView === 'learn' || currentView === 'data' || currentView === 'paradigm') ? '0' : '0 20px';
```

**4e. Initial render (lines 9821-9826)**

Add paradigm to the immediate-render path (it doesn't need data to show a stub):
```javascript
if (currentView === 'learn') {
  renderLearnView();
} else if (currentView === 'data') {
  renderDataView();
} else if (currentView === 'paradigm') {
  renderParadigmView();
} else {
  document.getElementById('content').innerHTML = '<div class="loading">Loading PhysProof state...</div>';
}
```

**4f. Stub renderParadigmView function**

Add near the end of the view functions section (before the Router section at line 6077):
```javascript
function renderParadigmView() {
  var content = document.getElementById('content');
  if (!content) return;
  content.innerHTML = '<div style="max-width:800px;margin:40px auto;padding:0 20px;color:var(--text)">'
    + '<h2 style="color:var(--heading-color);margin-bottom:8px">Paradigm</h2>'
    + '<p style="color:var(--text2)">Loading paradigm data...</p>'
    + '</div>';
}
```

Phase 3 replaces this with the actual rendering logic (loading skeleton, KV fetch, section layout).

### Edit 5: Sync Payload (`push-dashboard.sh`)

**Current payload assembly (lines 328-345):**
```python
payload = {
    'sorry_db': sorry_db,
    'audit': audit_db,
    # ... 10 more fields ...
    'mathlib_imports': mathlib_imports,
}
```

**Add one field:**
```python
paradigm_data = None
if os.path.isfile('.paradigm-data.json'):
    with open('.paradigm-data.json') as f:
        paradigm_data = json.load(f)

payload = {
    # ... existing fields ...
    'paradigm_data': paradigm_data,
}
```

**Insert the file-read block** after the `mathlib_imports` gathering (around line 327), before the payload dict assembly. Add the field to the payload dict.

**Size consideration:** `.paradigm-data.json` is 132KB. Current payload is already multi-MB (sorry-db + claude_md + readme + milestone docs). Adding 132KB is negligible. The 5MB safety net at line 356 will not be tripped.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| KV storage | Custom storage layer | `env.PHYSPROOF.put/get` | Already used throughout, handles serialization |
| Auth | Custom auth | `checkAuth(request, env)` from `cors.js` | Already handles SYNC_KEY check with proper error responses |
| SPA routing | Router library | Path string comparison in index.js | Existing pattern, 5 routes is not worth a library |
| Client navigation | History API wrapper | Existing `navigateTo()` + `history.pushState` | Already handles popstate, view dispatch, tab highlighting |

## Common Pitfalls

### Pitfall 1: Forgetting VIEW_IDS for popstate
**What goes wrong:** Navigating to `/paradigm` directly (not via tab click) shows blank page or falls back to graph view.
**Why it happens:** `VIEW_IDS` maps URL paths to view IDs. If `/paradigm` is missing, `window.location.pathname` lookup returns `undefined`, falling back to `'graph'`.
**How to avoid:** Add `'/paradigm': 'paradigm'` to `VIEW_IDS` dict at line 711.
**Warning signs:** Direct URL navigation works but shows wrong view; browser back button from paradigm goes to graph.

### Pitfall 2: Template literal apostrophes in shell.js
**What goes wrong:** Blank page in production.
**Why it happens:** shell.js uses escaped unicode for apostrophes in template strings. Using bare `\'` inside template literals that get embedded in HTML causes parse errors.
**How to avoid:** Use `\\u0027` for apostrophes in any text content within shell.js string concatenation. The stub renderParadigmView is simple enough to avoid this, but Phase 3 will need to watch for it.
**Warning signs:** Dashboard smoke test shows blank page.

### Pitfall 3: Missing esbuild rebuild
**What goes wrong:** Changes to `src/` files have no effect when testing with `wrangler dev`.
**Why it happens:** Wrangler serves `dist/index.js`, not `src/`. Must rebuild via `node dashboard/esbuild.config.mjs` after source changes.
**How to avoid:** Run `cd dashboard && node esbuild.config.mjs` after editing source files.
**Warning signs:** `wrangler dev` shows old behavior despite source changes.

### Pitfall 4: Paradigm data not in KV during local dev
**What goes wrong:** `/api/paradigm` returns null, stub view shows "Loading..." forever (in Phase 3).
**Why it happens:** Local KV (via `wrangler dev`) starts empty. `push-dashboard.sh` targets production.
**How to avoid:** For local testing, run `wrangler kv:key put --binding PHYSPROOF paradigm-data --path .paradigm-data.json --local` or accept null response gracefully.
**Warning signs:** API endpoint returns `null` or `{ error: "No paradigm data synced yet" }`.

### Pitfall 5: Mobile tab bar overflow with 5+ nav tabs
**What goes wrong:** Tab labels get truncated or overflow horizontally on narrow screens.
**Why it happens:** Current tab bar has 4 nav + 2 utility = 6 items. Adding paradigm makes 7. On 375px screens, each item gets ~53px.
**How to avoid:** The existing flex layout will compress naturally. If labels truncate, reduce `font-size` on `.bottom-tab-item span` from current value. Can also shorten label to "Para" on mobile via media query if needed.
**Warning signs:** Visual inspection at 375px width shows text wrapping or overflow.

## Code Examples

### Pattern: Adding a KV GET endpoint (verified from routes.js)
```javascript
// Source: dashboard/src/api/routes.js lines 183-185
if (path === "/api/references") {
  const refs = await env.PHYSPROOF.get("references", "json") || { sources: [] };
  return Response.json(refs, { headers: apiHeaders });
}
```

### Pattern: Adding a conditional KV write in sync handler (verified from routes.js)
```javascript
// Source: dashboard/src/api/routes.js lines 217-227
if (body.audit) kvWrites.push(env.PHYSPROOF.put("audit-db", JSON.stringify(body.audit)));
if (body.claude_md) kvWrites.push(env.PHYSPROOF.put("claude-md", body.claude_md));
// ...pattern repeats for each optional field
```

### Pattern: Desktop nav link (verified from shell.js)
```javascript
// Source: dashboard/src/html/shell.js lines 1145-1150
var navLinks = [
  { href: '/', label: 'Graph', id: 'graph', tip: 'Dependency graph of all proof targets' },
  { href: '/live', label: 'Live', id: 'live', tip: 'Real-time session activity feed' },
  // ...
];
```

### Pattern: Mobile tab bar item (verified from shell.js)
```javascript
// Source: dashboard/src/html/shell.js lines 1195-1202
'<a href="/" class="bottom-tab-item' + (currentView === 'graph' ? ' active' : '') + '" data-nav="graph">'
+ '<span class="bottom-tab-icon">&#9638;</span><span>Graph</span></a>'
```

### Pattern: Python payload field in push-dashboard.sh (verified from push-dashboard.sh)
```python
# Source: scripts/push-dashboard.sh lines 282-286 (references example)
references = {}
if os.path.isfile('.references-db'):
    with open('.references-db') as f:
        references = json.load(f)
# Then added to payload dict at line 340:
#   'references': references,
```

## Validation Architecture

### Test Framework
| Property | Value |
|----------|-------|
| Framework | Puppeteer (dashboard smoke) + bash/curl (API smoke) + Python unittest (data) |
| Config file | `tests/package.json` (puppeteer), no config needed for bash/python |
| Quick run command | `node tests/dashboard-smoke.js --skip-server` (requires wrangler dev running) |
| Full suite command | `node tests/dashboard-smoke.js && bash tests/data-pipeline-smoke.sh` |

### Phase Requirements -> Test Map
| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| INFRA-01 | `/paradigm` returns HTML page | smoke | `curl -sf http://localhost:8787/paradigm \| grep -q 'app-shell'` | No -- Wave 0 |
| INFRA-02 | `/api/paradigm` returns JSON | smoke | `curl -sf http://localhost:8787/api/paradigm \| python3 -c "import json,sys;json.load(sys.stdin)"` | No -- Wave 0 |
| INFRA-03 | Paradigm nav link visible as 2nd tab | smoke (puppeteer) | Add assertion to `tests/dashboard-smoke.js` | Partially -- smoke test exists but needs paradigm assertions |
| DATA-07 | push-dashboard.sh includes paradigm_data | unit | `python3 -c "import json;d=json.load(open('/tmp/physproof-sync-*.json'));assert 'paradigm_data' in d"` | No -- Wave 0 |

### Sampling Rate
- **Per task commit:** `cd dashboard && node esbuild.config.mjs && npx wrangler dev` then `curl -sf http://localhost:8787/paradigm` and `curl -sf http://localhost:8787/api/paradigm`
- **Per wave merge:** Full dashboard smoke test: `node tests/dashboard-smoke.js`
- **Phase gate:** Smoke test green + manual nav verification at 375px and 1440px widths

### Wave 0 Gaps
- [ ] Add paradigm route assertion to `tests/dashboard-smoke.js` -- verify `/paradigm` returns non-empty HTML with `#app-shell`
- [ ] Add `/api/paradigm` assertion to smoke test or `data-pipeline-smoke.sh`
- [ ] No new test files needed -- extend existing smoke tests

## Project Constraints (from CLAUDE.md)

**Relevant directives for this phase:**
- **Dashboard smoke test:** Run `node tests/dashboard-smoke.js` before AND after every dashboard edit. Never commit a failing state.
- **Template literal escaping:** In shell.js, use `\\u0027` not `\\'` for apostrophes (causes blank page).
- **CSS spec precision:** When exact CSS properties are specified, apply precisely and show computed CSS.
- **Deploy via `make deploy`:** Uses Cloudflare API with 1Password, NOT `wrangler deploy`. OAuth token lacks zone access.
- **esbuild rebuild:** Source files in `src/` must be bundled to `dist/index.js` via esbuild before `wrangler dev` reflects changes.
- **SVG safety:** Never overwrite hand-crafted SVG files with auto-generated ones.

## Open Questions

1. **Mobile tab bar with 7 items (5 nav + search + theme)**
   - What we know: Current layout uses flexbox, items compress naturally. At 375px width, 7 items get ~53px each.
   - What's unclear: Whether "Paradigm" label fits without truncation at that width.
   - Recommendation: Implement with full label first, test at 375px. If it overflows, shorten to "Para" via CSS `@media (max-width: 400px)`. This is a D-05 (Claude's discretion) item.

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|------------|-----------|---------|----------|
| node/npm | esbuild, wrangler, smoke tests | Needs check | -- | Required, no fallback |
| wrangler | Local dev testing | Needs check (in dashboard/node_modules) | -- | `npx wrangler dev` via npm |
| puppeteer | Smoke tests | Installed in tests/node_modules | -- | Skip smoke, use curl |
| python3 | push-dashboard.sh | Available (used throughout project) | -- | -- |

**Missing dependencies with no fallback:** None expected -- all tools already in use by the project.

## Sources

### Primary (HIGH confidence)
- `dashboard/src/index.js` -- full file read, 192 lines, SPA route condition at line 166
- `dashboard/src/api/routes.js` -- first 250 lines read, sync handler at line 198, GET patterns at lines 177-195
- `dashboard/src/html/shell.js` -- targeted reads at lines 705-711 (VIEW_TITLES/IDS), 1145-1206 (nav), 6081-6117 (navigateTo), 9259-9289 (renderCurrentView), 9806-9830 (init)
- `dashboard/src/api/cors.js` -- full file, auth pattern
- `scripts/push-dashboard.sh` -- full read, payload assembly at lines 328-345, curl sync at lines 360-373
- `dashboard/wrangler.toml` -- KV binding name `PHYSPROOF`
- `dashboard/esbuild.config.mjs` -- build configuration

### Secondary (MEDIUM confidence)
- None needed -- all findings from direct code inspection

### Tertiary (LOW confidence)
- None

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH -- no new dependencies, all existing patterns
- Architecture: HIGH -- every edit point identified with exact line numbers, verified by code inspection
- Pitfalls: HIGH -- based on documented project-specific issues (template literal escaping, esbuild rebuild) and observable code patterns

**Research date:** 2026-04-03
**Valid until:** 2026-05-03 (stable -- no external dependencies that could change)
