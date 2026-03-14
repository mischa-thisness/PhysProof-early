# Domain Pitfalls

**Domain:** Real-time proof visualization dashboard (Cloudflare Workers + Durable Objects + D3 force layout)
**Researched:** 2026-03-14
**Overall Confidence:** HIGH

## Critical Pitfalls

Mistakes that cause rewrites or major issues.

### Pitfall 1: Durable Object Hibernation Breaks Manual Connection Tracking

**What goes wrong:** You track WebSocket connections in a `Map` or `Set` on the DO instance. After hibernation, the DO wakes but the Map is empty. Broadcasts silently deliver to zero clients even though connections are still open.

**Why it happens:** When using the Hibernation API (`acceptWebSocket`), the DO can be evicted from memory while connections persist. On wake, the constructor runs again, but your custom data structures are re-initialized empty.

**Consequences:** Silent message loss. Viewers see no updates. Looks like WebSocket is broken. Extremely hard to debug because the connection appears healthy from both sides.

**Prevention:** Use ONLY `this.ctx.getWebSockets()` to enumerate connections. Use `serializeAttachment` / `deserializeAttachment` for per-connection metadata (max 2048 bytes). Never rely on instance variables to track connection state.

**Detection:** If broadcast count is consistently 0 during active sessions, check whether the DO hibernated between events.

**Confidence:** HIGH (verified from Cloudflare official documentation)

### Pitfall 2: D3 Force Simulation Restarts Cause Node Teleportation

**What goes wrong:** When new data arrives (sorry resolved, node added), you recreate the force simulation with fresh data. All nodes lose their positions and rearrange from scratch, creating a jarring visual jump.

**Why it happens:** `d3.forceSimulation(newNodes)` starts with `alpha = 1` (full energy). Nodes rapidly reposition. If you replace the entire nodes array, D3 has no way to match old positions to new data.

**Consequences:** Every data update causes a full graph rearrangement. Users lose spatial memory of where nodes are. The graph feels unstable.

**Prevention:**
1. Keep a persistent simulation instance. Never recreate it.
2. On data changes, merge new data into existing node arrays (preserving x, y, vx, vy coordinates).
3. Use `simulation.alpha(0.3).restart()` -- low alpha means gentle adjustment, not full rearrangement.
4. Use D3 data join with key function `function(d) { return d.id; }` to match existing DOM elements to updated data.

**Detection:** Graph visibly jumps/rearranges on every poll cycle or sync event.

**Confidence:** HIGH (well-documented D3 behavior)

### Pitfall 3: Worker Script Size Exceeds Free Plan Limit

**What goes wrong:** With v1 (2728 lines) + v2 HTML/CSS/JS all in one file, the Worker grows past 3MB compressed.

**Why it happens:** Template literal strings containing full HTML pages with inline CSS and JS can be large. If D3 were inlined (instead of CDN), it would add 280KB alone.

**Consequences:** Deploy fails with `script_too_large` error.

**Prevention:**
1. D3 loads from CDN -- NOT inlined in Worker.
2. CSS in the template literal stays reasonable (~300 lines max).
3. Application JS stays under ~3000 lines.
4. Monitor script size: `wc -c dashboard/src/index.js` should stay under 250KB.
5. If approaching limits, consider Cloudflare Workers Static Assets (separate static files served alongside the Worker).

**Detection:** `make deploy` fails with size error.

**Confidence:** HIGH (verified limits from Cloudflare docs: 3MB compressed on free plan)

### Pitfall 4: Deploy Script Metadata Missing DO Bindings/Migrations

**What goes wrong:** The existing `make deploy` script (`deploy-dashboard.sh`) uses `curl` to PUT the Worker via Cloudflare REST API. The metadata JSON currently only includes the KV binding. If DO bindings and migrations are not added, the Worker deploys but crashes when trying to access `env.DASHBOARD_ROOM`.

**Why it happens:** The deploy script was written for v1 (KV only). DO bindings require `"type": "durable_object_namespace"` in the bindings array, and the first deploy needs a `"migrations"` array with `"new_sqlite_classes"`.

**Consequences:** Worker deploys successfully but returns 500 errors on any route that touches the DO (WebSocket upgrade, event broadcast).

**Prevention:** Update `deploy-dashboard.sh` metadata to include:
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

**Detection:** Any WebSocket or DO-related route returns 500. Check Worker logs.

**Confidence:** HIGH (verified metadata format from Cloudflare official docs)

### Pitfall 5: Code Deployments Disconnect All WebSockets

**What goes wrong:** Every `make deploy` disconnects all active WebSocket connections. Viewers' dashboards go silent until the client reconnects.

**Why it happens:** Deploying a new Worker version restarts all Durable Object instances. WebSocket connections tied to the old DO instance are terminated. This is documented Cloudflare behavior, not a bug.

**Consequences:** Brief interruption for all viewers on every deploy. If client doesn't auto-reconnect, dashboard appears dead.

**Prevention:**
1. Client-side reconnection with exponential backoff (1s, 2s, 4s, 8s... max 30s).
2. On reconnect, request catch-up events to fill the gap.
3. Deploy during non-active times when possible (though deploys also happen at `make end` after sessions).
4. Consider debouncing deploys (don't deploy multiple times in quick succession).

**Detection:** All viewers simultaneously lose WebSocket connection during deploy.

**Confidence:** HIGH (explicitly documented by Cloudflare)

## Moderate Pitfalls

### Pitfall 6: D3 Zoom and Drag Conflict

**What goes wrong:** Zoom (pan/pinch) and drag (move individual nodes) both respond to mouse/touch events. Dragging a node also triggers panning. The graph behaves erratically.

**Prevention:** D3's zoom and drag behaviors handle this correctly IF configured properly:
```javascript
// Stop zoom from propagating during drag
function dragStarted(event, d) {
  if (!event.active) simulation.alphaTarget(0.3).restart();
  d.fx = d.x; d.fy = d.y;
  event.sourceEvent.stopPropagation(); // Prevent zoom during drag
}
```
Also, zoom should be applied to a container `<g>` element, while drag is applied to individual node `<g>` elements.

### Pitfall 7: Computer Modern Font Loading Causes FOUT

**What goes wrong:** Computer Modern Serif loads from CDN. Until it arrives (~100KB), text renders in the fallback font (Georgia). When CM loads, all text reflows (Flash of Unstyled Text).

**Prevention:**
1. Use `font-display: swap` in the `@font-face` declarations (the CDN stylesheet may already include this).
2. Choose system fallback fonts with similar metrics to Computer Modern (Georgia, Palatino -- both Didone-style serifs with similar x-height).
3. Accept a minor FOUT as the tradeoff for academic typography. The CDN caches the font, so FOUT only happens on first visit.

### Pitfall 8: Force Simulation Never Stabilizes

**What goes wrong:** The force simulation runs indefinitely, consuming CPU. Nodes keep jiggling. The graph never "settles."

**Prevention:**
```javascript
simulation
  .alphaDecay(0.02)       // Default is ~0.0228. Higher = settles faster.
  .alphaMin(0.001)        // Simulation stops when alpha drops below this.
  .velocityDecay(0.4);    // Default 0.4. Higher = more friction, faster settling.
```
Also set reasonable force strengths:
```javascript
.force('charge', d3.forceManyBody().strength(-300).distanceMax(300))
.force('link', d3.forceLink(links).id(d => d.id).distance(80).strength(0.5))
.force('center', d3.forceCenter(width/2, height/2).strength(0.05))
```
With 50-100 nodes, simulation should stabilize in ~150-200 ticks (~3-4 seconds).

### Pitfall 9: v1 and v2 Route Collision

**What goes wrong:** v2 at `/gsd` needs its own API routes (e.g., `/gsd/ws`, `/api/v2/state`). If not carefully namespaced, v2 routes could shadow v1 routes or vice versa.

**Prevention:** Clear route hierarchy:
- `/` and `/live` -- v1 dashboard (existing, unchanged)
- `/gsd` -- v2 dashboard HTML
- `/gsd/ws` -- v2 WebSocket
- `/api/*` -- shared API (v1 and v2 both use these)
- Route matching order: check v2 routes first (more specific), then v1 routes, then API routes.

### Pitfall 10: WebSocket Message Size for Large Events

**What goes wrong:** An event payload containing a full Lean4 proof term or large code diff exceeds reasonable WebSocket message sizes, causing latency or dropped messages.

**Prevention:**
1. Event payloads should be compact JSON (<1KB). Include only essential fields.
2. For proof showcases with code diffs, send a reference (sorry ID + version) and let the client fetch the full content via HTTP if needed.
3. Cloudflare's WS message limit is 32 MiB -- not a hard constraint, but large messages waste bandwidth for all connected clients during broadcast.

## Minor Pitfalls

### Pitfall 11: D3 Force Layout Node Overlap

**What goes wrong:** Nodes cluster too tightly, labels overlap, graph is unreadable.

**Prevention:** Add collision force: `d3.forceCollide().radius(30).strength(0.7)`. Adjust radius based on node label length. Consider using `forceX` / `forceY` to gently push nodes toward phase-based vertical bands.

### Pitfall 12: SVG Text Rendering Differences Across Browsers

**What goes wrong:** Font metrics differ between Chrome, Firefox, Safari. Node labels may truncate or overflow differently.

**Prevention:** Use `text-anchor: middle` and `dominant-baseline: central` for centered text. Set a fixed node width and truncate labels with `...` in JavaScript before rendering. Test in Chrome and Safari.

### Pitfall 13: CSS Custom Properties Not Supported in Older Browsers

**What goes wrong:** IE11 doesn't support CSS custom properties.

**Prevention:** IE11 is dead. All modern browsers (Chrome, Firefox, Safari, Edge) support CSS custom properties since 2017+. Not a real concern, but noted for completeness.

### Pitfall 14: D3 CDN Unavailability

**What goes wrong:** jsdelivr CDN goes down. D3 doesn't load. Graph is blank.

**Prevention:** Low probability (jsdelivr has 99.9%+ uptime). If concerned, add a fallback: `<script>window.d3 || document.write('<script src="https://cdnjs.cloudflare.com/ajax/libs/d3/7.9.0/d3.min.js"><\/script>')</script>`. In practice, this is over-engineering for a proof-of-concept dashboard.

### Pitfall 15: Template Literal Escaping in Worker HTML

**What goes wrong:** Backticks (`` ` ``), `${}` expressions, and `</script>` inside the HTML template literal cause syntax errors in the Worker.

**Prevention:**
1. Escape closing script tags: `<\/script>` instead of `</script>`
2. Use single quotes or `\`` for backticks inside the template
3. Watch for `${}` in CSS (rare but possible in `calc()` expressions -- these need `\${}` escaping)
4. The v1 dashboard already handles this correctly -- follow the same patterns.

## Phase-Specific Warnings

| Phase Topic | Likely Pitfall | Mitigation |
|-------------|---------------|------------|
| Durable Object setup | Deploy script metadata missing DO bindings (#4) | Update deploy-dashboard.sh BEFORE first v2 deploy |
| D3 force graph | Node teleportation on data update (#2) | Persistent simulation instance, merge data, low alpha restart |
| WebSocket client | No reconnection logic | Implement exponential backoff reconnection in first iteration |
| Event pipeline redesign | Breaking v1 compatibility | Keep `/api/event` endpoint format backward-compatible; add new fields, don't rename old ones |
| Solver control | Auth bypass | Verify API token on BOTH HTTP endpoints AND WebSocket command messages |
| Academic styling | FOUT with Computer Modern (#7) | Accept minor FOUT; choose similar system font fallbacks |
| Responsive layout | Graph too small on mobile | Set minimum graph height; consider touch-optimized node sizes |
| Deploy process | All WS connections drop (#5) | Client reconnection + catch-up is mandatory from day 1 |

## Sources

- [Cloudflare DO WebSocket Hibernation](https://developers.cloudflare.com/durable-objects/examples/websocket-hibernation-server/) -- hibernation behavior
- [Cloudflare DO best practices](https://developers.cloudflare.com/durable-objects/best-practices/websockets/) -- batching, attachment limits
- [Cloudflare DO rules](https://developers.cloudflare.com/durable-objects/best-practices/rules-of-durable-objects/) -- singleton anti-pattern
- [Thomas Gauvin: Debugging WebSocket Hibernation](https://thomasgauvin.com/writing/how-cloudflare-durable-objects-websocket-hibernation-works/) -- hibernation gotchas
- [D3 force simulation API](https://d3js.org/d3-force) -- alpha, decay, forces
- [D3 transitions](https://d3js.org/d3-transition) -- animation patterns
- [Cloudflare Workers limits](https://developers.cloudflare.com/workers/platform/limits/) -- script size, CPU
- [Cloudflare DO limits](https://developers.cloudflare.com/durable-objects/platform/limits/) -- attachment size, storage
- [Cloudflare multipart upload metadata](https://developers.cloudflare.com/workers/configuration/multipart-upload-metadata/) -- DO binding format
- Existing v1 dashboard (`dashboard/src/index.js`) -- template literal patterns

---

*Pitfalls research: 2026-03-14*
