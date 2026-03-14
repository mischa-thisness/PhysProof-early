# Technology Stack

**Project:** PhysProof Dashboard v2
**Researched:** 2026-03-14
**Overall Confidence:** HIGH

## Recommended Stack

### Frontend: D3.js via CDN (no npm, no build step)

| Technology | Version | Purpose | Why | Confidence |
|------------|---------|---------|-----|------------|
| D3.js (full bundle) | 7.9.0 | Force-layout graph, transitions, zoom, drag, SVG manipulation | Only ~93KB gzipped. Loading the full bundle via CDN `<script>` tag is simpler than cherry-picking ESM modules, and the Worker serves HTML as a string literal anyway -- no tree-shaking is possible. The full bundle exposes a global `d3` variable, which is the cleanest pattern for inline `<script>` code inside a Worker-served HTML page. | HIGH |

**CDN URL (UMD, global `d3`):**
```html
<script src="https://cdn.jsdelivr.net/npm/d3@7.9.0/dist/d3.min.js"></script>
```

**Why UMD over ESM:** The dashboard HTML is constructed as a template literal string inside the Worker and served as `text/html`. ESM `import` statements require `<script type="module">`, which works but adds unnecessary complexity when a single `<script src="...">` achieves the same result with a global `d3` variable. The v1 dashboard uses this exact pattern (inline JS in Worker-served HTML). No reason to change.

**Why the full d3 bundle, not individual modules:** Without a bundler, cherry-picking individual d3 sub-modules (d3-force, d3-selection, etc.) via separate CDN requests adds HTTP waterfall latency (6+ requests vs 1). The full d3.min.js is ~93KB gzipped -- negligible. The browser caches it on jsdelivr's CDN. Trying to optimize away 50KB here while the Worker serves a 100KB+ HTML string is false economy.

### D3 Modules Used (all included in d3@7.9.0)

| Module | Version (in d3@7.9.0) | Purpose | Key APIs |
|--------|----------------------|---------|----------|
| d3-force | 3.0.0 | Force-directed graph layout simulation | `forceSimulation`, `forceLink`, `forceManyBody`, `forceCenter`, `forceCollide`, `forceX`, `forceY` |
| d3-selection | 3.0.0 | DOM manipulation, data binding | `select`, `selectAll`, `data`, `join`, `enter`, `exit`, `append`, `attr`, `style`, `on` |
| d3-transition | 3.0.0 | Smooth animated changes (fill color, position, opacity) | `transition`, `duration`, `delay`, `ease`, `attrTween`, `styleTween` |
| d3-zoom | 3.0.0 | Pan and zoom the graph SVG | `zoom`, `zoomIdentity`, `zoomTransform` |
| d3-drag | 3.0.0 | Drag nodes in force layout | `drag`, `dragstart`, `dragend` |
| d3-ease | 3.0.0 | Easing functions for natural transitions | `easeCubicInOut`, `easeElasticOut` (for ripple effect on sorry resolution) |
| d3-interpolate | 3.0.0 | Color interpolation for fill transitions | `interpolateRgb`, `interpolateHsl` |
| d3-color | 3.0.0 | Color parsing and manipulation | `color`, `rgb`, `hsl` |
| d3-scale | 4.0.0 | Map data values to visual properties | `scaleOrdinal` (phase colors), `scaleLinear` (node sizing) |
| d3-dispatch | 3.0.0 | Internal event system (used by force, drag, zoom) | Indirect dependency, no direct use |
| d3-timer | 3.0.0 | Animation frame management (used by force simulation) | Indirect dependency |
| d3-quadtree | 3.0.0 | Spatial indexing (used by forceManyBody, forceCollide) | Indirect dependency |
| d3-array | 3.0.0 | Array utilities | `extent`, `range`, `group` |
| d3-format | 3.0.0 | Number formatting | `format` (percentage display for progress) |

**Modules NOT needed (but included in bundle -- harmless):**
- d3-geo (geographic projections -- not a map)
- d3-chord, d3-contour, d3-hierarchy (different chart types)
- d3-dsv, d3-fetch (data loading -- we use WebSocket/fetch directly)
- d3-brush (rectangular selection -- not needed)
- d3-shape (arc, pie, line generators -- not needed for force graph)

### Backend: Cloudflare Worker + Durable Objects

| Technology | Version | Purpose | Why | Confidence |
|------------|---------|---------|-----|------------|
| Cloudflare Worker (ES modules) | compatibility_date 2025-12-01+ | HTTP routing, HTML serving, API endpoints, KV access | Already in use for v1. Same worker file serves both v1 and v2 routes. | HIGH |
| Durable Objects (Hibernation API) | Current | WebSocket state, connection fan-out, real-time event broadcast | The only Cloudflare-native way to maintain WebSocket connections. Hibernation API reduces cost to near-zero when idle (no duration charges during hibernation). Single DO instance per "room" (one room = entire dashboard). | HIGH |
| Cloudflare KV | Current | Persistent state (sorry-db, sessions, events, build status) | Already in use. KV is correct for read-heavy, write-infrequent data like sorry snapshots and session journals. | HIGH |

### Durable Objects Configuration

**wrangler.toml additions** (for local dev with `wrangler dev`):
```toml
[[durable_objects.bindings]]
name = "DASHBOARD_ROOM"
class_name = "DashboardRoom"

[[migrations]]
tag = "v1"
new_sqlite_classes = ["DashboardRoom"]
```

**Deploy script metadata** (for `make deploy` via REST API):
```json
{
  "main_module": "index.js",
  "compatibility_date": "2025-12-01",
  "bindings": [
    {"type": "kv_namespace", "name": "PHYSPROOF", "namespace_id": "3997ceb3dec04d4b87bfbaaa20262a23"},
    {"type": "durable_object_namespace", "name": "DASHBOARD_ROOM", "class_name": "DashboardRoom"}
  ],
  "migrations": [
    {"tag": "v1", "new_sqlite_classes": ["DashboardRoom"]}
  ]
}
```

**Why `new_sqlite_classes` not `new_classes`:** Cloudflare recommends SQLite-backed DOs for all new classes. The free plan only supports SQLite. SQLite gives 10GB storage per DO, built-in SQL queries, and Point-In-Time Recovery. The key-value backend exists only for backwards compatibility.

**Singleton pattern:** Use `env.DASHBOARD_ROOM.getByName("physproof")` -- all viewers connect to the same DO instance. With ~50-100 nodes and likely <10 simultaneous viewers, a single instance handles this trivially. The `getByName` API is the modern convenience method (released August 2025) that replaces the older `idFromName` + `get` two-step.

### Durable Object WebSocket Pattern

```javascript
// In the Worker fetch handler:
if (url.pathname === '/gsd/ws') {
  const stub = env.DASHBOARD_ROOM.getByName("physproof");
  return stub.fetch(request);
}

// The Durable Object class:
export class DashboardRoom extends DurableObject {
  constructor(ctx, env) {
    super(ctx, env);
    // Set auto-response for ping/pong (keeps connections alive without waking DO)
    this.ctx.setWebSocketAutoResponse(
      new WebSocketRequestResponsePair('ping', 'pong')
    );
  }

  async fetch(request) {
    const pair = new WebSocketPair();
    const [client, server] = Object.values(pair);
    this.ctx.acceptWebSocket(server); // Hibernation-aware accept
    return new Response(null, { status: 101, webSocket: client });
  }

  async webSocketMessage(ws, message) {
    // Broadcast to all connected clients
    for (const client of this.ctx.getWebSockets()) {
      if (client !== ws && client.readyState === WebSocket.OPEN) {
        client.send(message);
      }
    }
  }

  async webSocketClose(ws, code, reason, wasClean) {
    ws.close(code, reason);
  }

  // Called by Worker when new events arrive (HTTP POST from emit pipeline)
  async broadcast(event) {
    const msg = JSON.stringify(event);
    for (const ws of this.ctx.getWebSockets()) {
      ws.send(msg);
    }
  }
}
```

**Key design decisions:**
- Use `this.ctx.getWebSockets()` not a manual `Map` for connection tracking. The runtime manages hibernation serialization.
- Use `setWebSocketAutoResponse` for ping/pong. This keeps connections alive during hibernation without waking the DO or incurring charges.
- The `broadcast` method is called via RPC from the Worker when `/api/event` POST is received. This is the bridge: HTTP event in -> WebSocket fan-out.
- `serializeAttachment` / `deserializeAttachment` for per-connection metadata (viewer ID, subscribed filters). Max 2KB per attachment.

### Typography & Visual Design: Pure CSS (no framework)

| Technology | Version | Purpose | Why | Confidence |
|------------|---------|---------|-----|------------|
| Computer Modern Serif (web font) | Latest via CDN | Body text, headings -- academic LaTeX appearance | This IS the LaTeX font. Nothing else says "academic paper" like Computer Modern. Load via jsdelivr CDN from `dreampulse/computer-modern-web-font`. ~100KB for serif regular + italic + bold. | HIGH |
| Latin Modern Mono (web font) | Latest via CDN | Code blocks, Lean4 snippets, technical values | The LaTeX monospace companion to Computer Modern. Consistent visual identity. | MEDIUM |
| CSS Custom Properties | N/A | Theming, color palette, spacing system | CSS variables enable consistent academic palette without preprocessors. Define once in `:root`, reference everywhere. Enables future dark mode via `prefers-color-scheme`. | HIGH |
| SVG styling via CSS | N/A | Graph node and edge appearance | CSS styles SVG elements directly (fill, stroke, opacity, transition). No need for inline style attributes on every SVG element. | HIGH |

**Font CDN URLs:**
```html
<!-- Computer Modern Serif (the LaTeX body font) -->
<link rel="stylesheet" href="https://cdn.jsdelivr.net/gh/dreampulse/computer-modern-web-font@master/fonts.css">

<!-- Latin Modern Mono (LaTeX monospace companion) -->
<link rel="stylesheet" href="https://lalten.github.io/lmweb/style/latinmodern-mono.css">
```

**CSS Font Stack (with system fallbacks):**
```css
:root {
  --font-body: 'Computer Modern Serif', 'Iowan Old Style', 'Palatino Linotype',
               'Book Antiqua', Palatino, Georgia, serif;
  --font-mono: 'Latin Modern Mono', 'Fira Code', 'Source Code Pro',
               'Cascadia Code', 'JetBrains Mono', 'Consolas', monospace;
  --font-heading: 'Computer Modern Serif', Georgia, serif;
}
```

**Why Computer Modern over system serif stacks:** System serif fonts (Georgia, Palatino) look "web-like." Computer Modern Serif is immediately recognizable as the LaTeX/academic font. For a formal mathematics proof dashboard, this visual signal matters -- it tells the viewer this is serious mathematical work, not a generic web app. The ~100KB cost is justified by the strong brand association.

### Academic Color Palette

```css
:root {
  /* Paper palette -- warm off-white, ink-dark text */
  --bg-paper: #faf8f5;           /* Warm cream paper */
  --bg-panel: #f2efe9;           /* Slightly darker panel */
  --bg-code: #f5f2eb;            /* Code block background */
  --text-primary: #1a1a1a;       /* Near-black ink */
  --text-secondary: #4a4a4a;     /* Muted text */
  --text-tertiary: #7a7a7a;      /* Timestamps, metadata */
  --border: #d4cfc7;             /* Subtle warm border */
  --border-light: #e8e4dc;       /* Lighter separator */

  /* Status colors -- muted academic, not garish */
  --sorry-red: #c44e52;          /* Open sorry -- muted brick red */
  --proved-green: #4a8c5c;       /* Proved -- academic forest green */
  --progress-amber: #b8860b;     /* In-progress -- dark goldenrod */
  --planned-gray: #8a8580;       /* Planned -- warm gray */

  /* Accent */
  --link-blue: #2b5797;          /* Academic link blue */
  --highlight: #f0e6c8;          /* Warm highlight for selected nodes */

  /* Graph-specific */
  --edge-default: #b0aaa0;       /* Dependency edge */
  --edge-critical: #2b5797;      /* Critical path edge */
  --node-stroke: #3a3a3a;        /* Node border */

  /* Spacing scale (based on typographic rhythm) */
  --space-xs: 4px;
  --space-sm: 8px;
  --space-md: 16px;
  --space-lg: 24px;
  --space-xl: 32px;
  --space-2xl: 48px;
}
```

**Why these specific colors:** Academic papers use warm off-white backgrounds (never pure white #fff), high-contrast ink-dark text, and restrained accent colors. The sorry/proved/progress colors are desaturated versions of red/green/amber that avoid the "traffic light" look of typical dashboards. Goldenrod for in-progress matches the amber warmth of aging paper.

### Node Visual Design (SVG + CSS)

| State | Fill | Stroke | Effect | Transition |
|-------|------|--------|--------|------------|
| Sorry (open) | Hollow (transparent fill, `--sorry-red` stroke) | 2px `--sorry-red` | Subtle pulse animation | -- |
| In-progress | Semi-filled (20% `--progress-amber`) | 2px `--progress-amber` | Glow effect | Fill opacity 0 -> 0.2, 600ms ease |
| Proved | Solid fill `--proved-green` | 2px darker green | Ripple ring animation on resolution | Fill opacity 0.2 -> 1.0, 800ms `easeElasticOut` |
| Planned | Transparent fill | 1px dashed `--planned-gray` | No animation | -- |

**Ripple effect on sorry resolution:**
```css
@keyframes ripple {
  0% { r: 20; opacity: 0.6; stroke-width: 3; }
  100% { r: 40; opacity: 0; stroke-width: 0; }
}
.node-ripple {
  animation: ripple 1.2s ease-out forwards;
  fill: none;
  stroke: var(--proved-green);
}
```

The ripple uses a separate `<circle>` element appended on resolution, animated via CSS `@keyframes`, then removed from DOM after animation completes. D3 `transition()` handles the fill change; CSS handles the decorative ripple.

## Storage Architecture

| Store | Use | Read/Write Pattern |
|-------|-----|-------------------|
| KV (`PHYSPROOF`) | Sorry-db state, session journals, build status, Lean files, CLAUDE.md, blueprints | Write: on `make end` / `make deploy`. Read: on page load, on DO boot. High read, low write. |
| Durable Object SQLite | Connected client metadata, last-broadcast timestamp, event buffer (last 100 events for new-connection catch-up) | Write: on each event broadcast. Read: on new WS connection (catch-up). |

**Why not move everything to DO SQLite:** KV is already populated by the existing pipeline (`push-dashboard.sh`, `deploy-dashboard.sh`). The sorry-db, session journals, and Lean files are written by bash scripts that POST to KV endpoints. Rewriting that pipeline to use DO would add complexity for no benefit. KV is correct for this read-heavy workload. DO SQLite stores only WebSocket-related transient state.

## Deployment

**Approach:** Extend existing `make deploy` script. The Cloudflare REST API supports Durable Object bindings in the metadata JSON (verified). Add `durable_object_namespace` binding and `migrations` to the existing curl-based deploy.

**Compatibility date:** Must be `2025-12-01` or later for WebSocket Hibernation API and `getByName()`.

**Migration on first deploy:** The `migrations` field with `new_sqlite_classes` only needs to be included on the FIRST deploy that introduces the DO class. Subsequent deploys can omit it (or include it harmlessly -- Cloudflare ignores already-applied migrations).

**Worker size:** v1 is 2728 lines (~85KB). v2 additions (D3 graph code, WebSocket client, new panels) will add ~2000-3000 lines (~80-100KB). Total ~5000-6000 lines (~170-200KB). Well within the 3MB compressed free plan limit. The D3 library itself is loaded from CDN, not inlined in the Worker.

**Important:** D3 is NOT inlined in the Worker script. The Worker serves an HTML page that includes `<script src="https://cdn.jsdelivr.net/npm/d3@7.9.0/dist/d3.min.js"></script>`. The browser fetches D3 from jsdelivr's CDN separately. This keeps the Worker script small and lets the browser cache D3 independently.

## Alternatives Considered

| Category | Recommended | Alternative | Why Not |
|----------|-------------|-------------|---------|
| Graph library | D3.js force layout | vis.js, Cytoscape.js, Sigma.js | D3 gives complete control over SVG styling needed for academic visual design. Cytoscape/vis provide higher-level APIs but constrain visual output. At ~55-100 nodes, D3 performance is not a concern. |
| Graph library | D3.js force layout | Raw SVG (current v1 approach) | v1 builds SVG strings manually. This is unmaintainable at the complexity level needed for v2 (animated transitions, drag, zoom, dynamic updates). D3's data join paradigm solves this. |
| WebSocket | Durable Objects (Hibernation) | Workers WebSocket (no DO) | Workers can accept WebSocket upgrades but cannot maintain persistent connections or broadcast to multiple clients. DO is required for fan-out. |
| WebSocket | Durable Objects (Hibernation) | Polling (current v1) | v1 polls `/api/events` every 5s. For "watch Claude think" real-time experience, polling latency is unacceptable. WebSocket delivers events in <50ms. |
| Body font | Computer Modern Serif (web font) | System serif stack (Georgia, Palatino) | System fonts are faster (no download) but lack the LaTeX visual identity essential to academic styling. The 100KB font download is a one-time cost cached by the browser. |
| Body font | Computer Modern Serif (web font) | Google Fonts (Crimson Text, EB Garamond) | These are beautiful academic fonts but aren't THE LaTeX font. Computer Modern is instantly recognizable to anyone in mathematics/CS. |
| CSS framework | Pure CSS custom properties | Tailwind, Bootstrap | No build step. The dashboard is a single Worker file. Frameworks add dependency management overhead. The visual design is custom enough that framework utilities wouldn't save time. |
| State management | KV + DO SQLite | D1 (Cloudflare SQL) | D1 is overkill. KV already works. DO SQLite handles the small amount of transient WebSocket state. Adding D1 means another binding, another migration, more complexity. |
| Real-time protocol | WebSocket | Server-Sent Events (SSE) | SSE is simpler but uni-directional. v2 needs bi-directional communication for solver control (client sends commands back). Also, Cloudflare Workers' SSE support has edge-case issues with long-lived connections. |

## What NOT to Use

| Technology | Why Not |
|------------|---------|
| React/Vue/Svelte | No build step. No npm for frontend. Worker serves HTML as a string. Frameworks require compilation. |
| TypeScript (frontend) | Same reason -- no build step. The Worker itself is vanilla JS. Adding TS means adding a compile step. |
| Canvas/WebGL rendering | SVG is superior for ~50-100 nodes: supports CSS styling, DOM events, accessibility, and the academic aesthetic. Canvas would require reimplementing text rendering, hit testing, and accessibility. |
| D3.js via ESM import | Creates module dependency waterfall (6+ CDN requests). UMD bundle is one request, one global. Simpler for inline-script Worker pattern. |
| Wrangler deploy | Existing `make deploy` uses Cloudflare REST API with 1Password-managed API keys. The wrangler OAuth token doesn't have access to the correct account. DO bindings work via REST API metadata. |
| WebSocket libraries (socket.io, etc.) | Native WebSocket API is sufficient. The protocol is simple (JSON messages). No need for reconnection middleware -- the client-side code handles reconnection with exponential backoff. |
| Chart.js, Plotly, Recharts | These are chart libraries, not graph/network visualization libraries. D3-force is purpose-built for network/graph layouts. |
| npm packages for frontend | Everything runs in a Worker-served HTML page. Frontend dependencies must be loaded via CDN `<script>` tags or inlined. npm is used only for `wrangler` (dev dependency for local testing). |

## Platform Limits (verified from official docs)

| Limit | Free Plan | Paid Plan | Impact |
|-------|-----------|-----------|--------|
| Worker script size (compressed) | 3 MB | 10 MB | v2 will be ~200KB uncompressed. No concern. |
| Worker CPU time | 10ms | 30s (configurable to 5min) | HTML serving and KV reads are well under 10ms. |
| Worker memory | 128 MB | 128 MB | No concern for string manipulation. |
| DO CPU per request | 30s | 30s (configurable to 5min) | WebSocket message handling is sub-millisecond. |
| DO storage (SQLite) | 10 GB per DO | 10 GB per DO | Storing 100 buffered events is negligible. |
| DO WebSocket message size | 32 MiB | 32 MiB | Event payloads are <1KB JSON. |
| DO per-account limit | 100 classes | 500 classes | Using 1 class (DashboardRoom). |
| WebSocket connections per DO | Not officially limited | Not officially limited | Expect <10 simultaneous viewers. |
| KV value size | 25 MB | 25 MB | Sorry-db JSON is ~50KB. |

## Installation / Setup

```bash
# No frontend npm install needed. D3 loads from CDN.

# For local dev only (wrangler):
cd dashboard && npm install  # installs wrangler as devDependency

# Local dev with Durable Objects:
npx wrangler dev --local  # --local flag simulates DOs locally

# Production deploy:
make deploy  # Uses Cloudflare REST API (deploy-dashboard.sh)
```

## Client-Side WebSocket Connection Pattern

```javascript
function connectWebSocket() {
  const protocol = location.protocol === 'https:' ? 'wss:' : 'ws:';
  const ws = new WebSocket(protocol + '//' + location.host + '/gsd/ws');
  let reconnectDelay = 1000;

  ws.onopen = function() {
    reconnectDelay = 1000; // Reset on successful connect
    // Request catch-up events (events since last disconnect)
    ws.send(JSON.stringify({ type: 'catchup' }));
  };

  ws.onmessage = function(e) {
    const event = JSON.parse(e.data);
    handleEvent(event); // Update graph, feed, panels
  };

  ws.onclose = function() {
    // Exponential backoff reconnection
    setTimeout(connectWebSocket, reconnectDelay);
    reconnectDelay = Math.min(reconnectDelay * 2, 30000);
  };

  // Ping every 25s to keep connection alive (DO auto-responds with pong)
  setInterval(function() {
    if (ws.readyState === WebSocket.OPEN) ws.send('ping');
  }, 25000);

  return ws;
}
```

## Sources

- [D3.js official documentation](https://d3js.org/) -- version 7.9.0 confirmed
- [D3 getting started](https://d3js.org/getting-started) -- CDN usage patterns
- [D3 force module](https://d3js.org/d3-force) -- force simulation API
- [D3 on jsDelivr](https://www.jsdelivr.com/package/npm/d3) -- CDN URLs
- [D3 subpackage versions](https://www.jsdocs.io/package/d3) -- all 30 submodules verified at d3@7.9.0
- [Cloudflare DO WebSocket Hibernation example](https://developers.cloudflare.com/durable-objects/examples/websocket-hibernation-server/) -- complete code pattern
- [Cloudflare DO WebSocket best practices](https://developers.cloudflare.com/durable-objects/best-practices/websockets/) -- batching, hibernation, auto-response
- [Cloudflare DO Namespace API](https://developers.cloudflare.com/durable-objects/api/namespace/) -- getByName API
- [Cloudflare DO migrations](https://developers.cloudflare.com/durable-objects/reference/durable-objects-migrations/) -- new_sqlite_classes recommended
- [Cloudflare Workers limits](https://developers.cloudflare.com/workers/platform/limits/) -- script size, CPU, memory
- [Cloudflare DO limits](https://developers.cloudflare.com/durable-objects/platform/limits/) -- storage, message size
- [Cloudflare multipart upload metadata](https://developers.cloudflare.com/workers/configuration/multipart-upload-metadata/) -- DO bindings in REST API deploy
- [Computer Modern web font](https://github.com/dreampulse/computer-modern-web-font) -- CDN stylesheet
- [Latin Modern web fonts](https://lalten.github.io/lmweb/) -- monospace companion
- [Modern Font Stacks](https://modernfontstacks.com/) -- system font fallbacks

---

*Stack research: 2026-03-14*
