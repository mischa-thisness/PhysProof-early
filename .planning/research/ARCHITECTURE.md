# Architecture Patterns

**Domain:** Real-time proof visualization dashboard on Cloudflare Workers + Durable Objects
**Researched:** 2026-03-14

## Recommended Architecture

### System Overview

```
                    Browser (viewer)
                        |
                    [HTTPS/WSS]
                        |
            +-----------+-----------+
            |                       |
        HTTP requests          WebSocket
            |                       |
    +-------v--------+    +--------v--------+
    |  Worker (fetch) |    | Durable Object  |
    |  - Route /gsd/* |    | "DashboardRoom" |
    |  - Serve HTML   |--->| - WS fan-out    |
    |  - API endpoints|    | - Event buffer  |
    |  - Auth check   |    | - Catch-up      |
    +-------+--------+    +--------+--------+
            |                       |
            v                       v
    +-------+--------+    +--------+--------+
    |  KV (PHYSPROOF) |    | DO SQLite store |
    |  - sorry-db     |    | - last 200 events|
    |  - sessions     |    | - connection meta|
    |  - lean files   |    +-----------------+
    |  - build status |
    |  - events (legacy)|
    +-----------------+

    External event sources:
    +-----------------+
    | emit pipeline   |---> POST /api/event ---> Worker ---> DO.broadcast()
    | (scripts/emit.sh)|
    +-----------------+
    | push-dashboard  |---> POST /api/sync  ---> Worker ---> KV put
    | (scripts/*.sh)  |
    +-----------------+
```

### Component Boundaries

| Component | Responsibility | Communicates With |
|-----------|---------------|-------------------|
| Worker (fetch handler) | HTTP routing, HTML serving, API endpoints, auth, KV read/write | KV, Durable Object |
| DashboardRoom (DO) | WebSocket connection management, event fan-out, event buffering for catch-up | Worker (via RPC/fetch), DO SQLite |
| KV (PHYSPROOF) | Persistent state: sorry-db, session journals, Lean files, build status | Worker |
| DO SQLite | Transient state: buffered events for new-connection catch-up | DashboardRoom only |
| Browser client | SVG rendering (D3), WebSocket connection, UI interactions | Worker (HTTP), DO (WebSocket) |
| Emit pipeline | Local scripts that POST events during Claude sessions | Worker API |

### Data Flow

**Page load flow:**
1. Browser requests `GET /gsd`
2. Worker serves HTML with inline CSS + JS + CDN `<script>` for D3
3. Browser loads D3 from jsdelivr CDN (cached)
4. Client JS fetches `GET /api/state` -- Worker reads KV, returns sorry-db + sessions + history
5. D3 renders force-layout graph from sorry-db data
6. Client opens WebSocket to `/gsd/ws`
7. Worker routes WS upgrade to `DashboardRoom.getByName("physproof")`
8. DO accepts WS, sends catch-up events (last 200 from SQLite buffer)
9. Client renders catch-up events in feed panel

**Live event flow (during proof session):**
1. `scripts/emit.sh` POSTs event JSON to `POST /api/event`
2. Worker auth-checks (X-Sync-Key), writes event to KV events array (backward compat)
3. Worker calls `DashboardRoom.broadcast(event)` via DO stub
4. DO iterates `getWebSockets()`, sends event JSON to all connected clients
5. DO writes event to SQLite buffer (for future catch-up)
6. Each browser client receives WS message
7. Client JS dispatches event: updates graph node state, appends to feed, triggers animations

**Sync flow (end of session):**
1. `make end` runs `push-dashboard.sh`
2. Script POSTs updated sorry-db to `POST /api/sync`
3. Worker writes to KV
4. Worker calls DO to broadcast a `sync` event
5. Connected clients receive `sync` event, refetch `/api/state` for full refresh
6. D3 force simulation restarts with updated node data, transitions animate changes

## Patterns to Follow

### Pattern 1: Single Worker File with DO Export

**What:** The Worker and Durable Object class are defined in the same JavaScript file. The Worker is the default export; the DO is a named export.

**When:** Always. Cloudflare requires DO classes to be exported from the Worker script.

**Why:** Cloudflare's module worker format requires `export class DashboardRoom extends DurableObject`. The Worker's default export handles HTTP. Both live in `index.js`. This keeps the deployment as a single file upload.

**Example:**
```javascript
import { DurableObject } from 'cloudflare:workers';

// Named export: Durable Object class
export class DashboardRoom extends DurableObject {
  async fetch(request) { /* WebSocket upgrade */ }
  async webSocketMessage(ws, message) { /* handle */ }
  async webSocketClose(ws, code, reason, wasClean) { /* cleanup */ }
  async broadcast(event) { /* fan-out to all WS clients */ }
}

// Default export: Worker fetch handler
export default {
  async fetch(request, env) {
    const url = new URL(request.url);

    // WebSocket upgrade -> route to DO
    if (url.pathname === '/gsd/ws') {
      return env.DASHBOARD_ROOM.getByName("physproof").fetch(request);
    }

    // v2 dashboard page
    if (url.pathname === '/gsd') {
      return new Response(GSD_HTML, {
        headers: { 'Content-Type': 'text/html; charset=utf-8' }
      });
    }

    // v1 routes (existing)
    // ...
  }
};
```

### Pattern 2: D3 Data Join for Graph Updates

**What:** Use D3's enter/update/exit pattern (via `.join()`) to handle dynamic graph changes without full re-renders.

**When:** Every time the sorry-db state changes (sync events, proof resolution events).

**Why:** D3's data join binds data to DOM elements by key. When data changes, only affected elements transition. This is far more efficient than rebuilding the entire SVG (which is what v1 does with string concatenation).

**Example:**
```javascript
function updateGraph(nodes, links) {
  // Bind data to node groups by ID
  var nodeGroups = svg.selectAll('.node')
    .data(nodes, function(d) { return d.id; })
    .join(
      function(enter) {
        var g = enter.append('g').attr('class', 'node');
        g.append('circle')
          .attr('r', 20)
          .attr('fill', 'transparent')
          .attr('stroke', function(d) { return statusColor(d.status); })
          .attr('stroke-width', 2);
        g.append('text')
          .text(function(d) { return truncate(d.label); });
        g.call(d3.drag()
          .on('start', dragStarted)
          .on('drag', dragged)
          .on('end', dragEnded));
        return g;
      },
      function(update) {
        // Animate fill transitions for status changes
        update.select('circle')
          .transition()
          .duration(800)
          .ease(d3.easeElasticOut)
          .attr('fill', function(d) { return statusFill(d.status); })
          .attr('stroke', function(d) { return statusColor(d.status); });
        return update;
      },
      function(exit) { return exit.remove(); }
    );

  // Bind links
  var linkLines = svg.selectAll('.link')
    .data(links, function(d) { return d.source.id + '-' + d.target.id; })
    .join('line')
    .attr('class', 'link')
    .attr('stroke', function(d) { return d.critical ? 'var(--edge-critical)' : 'var(--edge-default)'; });

  // Update force simulation
  simulation.nodes(nodes);
  simulation.force('link').links(links);
  simulation.alpha(0.3).restart();
}
```

### Pattern 3: Event-Driven Graph Mutations

**What:** WebSocket events trigger targeted graph updates, not full refreshes.

**When:** Receiving real-time events (proof attempt, sorry resolution, session start).

**Why:** Full refreshes cause the force simulation to restart from scratch (nodes jump around). Targeted mutations (change one node's status, add a ripple animation) preserve the simulation state and look smooth.

**Example:**
```javascript
function handleEvent(event) {
  switch (event.type) {
    case 'sorry_resolved':
      // Find the node, transition its fill, add ripple
      var node = d3.select('#node-' + event.sorry_id);
      node.select('circle')
        .transition().duration(800).ease(d3.easeElasticOut)
        .attr('fill', 'var(--proved-green)')
        .attr('stroke-dasharray', null);
      addRipple(node, event.sorry_id);
      break;

    case 'attempt':
      // Highlight the node being worked on
      var node = d3.select('#node-' + event.target_id);
      node.select('circle')
        .transition().duration(300)
        .attr('fill', 'rgba(184, 134, 11, 0.2)');
      break;

    case 'sync':
      // Full state changed -- refetch and update graph
      fetch('/api/state').then(r => r.json()).then(function(data) {
        updateGraph(transformNodes(data.state.sorry_db), buildLinks(data.state.sorry_db));
      });
      break;
  }
  // Always append to feed
  appendToFeed(event);
}
```

### Pattern 4: Responsive Layout with CSS Grid

**What:** Use CSS grid with named areas for the dashboard layout, collapsing to single-column on mobile.

**When:** Always. The layout must adapt from desktop (3-column) to mobile (stacked).

**Example:**
```css
.dashboard-layout {
  display: grid;
  grid-template-columns: 1fr 320px;
  grid-template-rows: auto 1fr auto;
  grid-template-areas:
    "header header"
    "graph  sidebar"
    "feed   feed";
  gap: var(--space-md);
  height: 100vh;
}

@media (max-width: 768px) {
  .dashboard-layout {
    grid-template-columns: 1fr;
    grid-template-areas:
      "header"
      "graph"
      "sidebar"
      "feed";
    height: auto;
  }
}
```

### Pattern 5: Worker-Served HTML with External Dependencies

**What:** The Worker constructs the full HTML page as a template literal string, referencing D3 via an external CDN `<script>` tag. All CSS is inline. All application JS is inline.

**When:** This is the only pattern for serving a frontend from a Worker without a build step.

**Why:** The Worker cannot import npm packages for the frontend. D3 must load from CDN. CSS and application JS must be inlined because there is no static asset server. The template literal approach works well for up to ~200KB of HTML.

**Example structure:**
```javascript
const GSD_HTML = `<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>PhysProof -- GSD Dashboard</title>
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/gh/dreampulse/computer-modern-web-font@master/fonts.css">
  <script src="https://cdn.jsdelivr.net/npm/d3@7.9.0/dist/d3.min.js"><\/script>
  <style>
    /* All CSS here -- 200-400 lines */
  </style>
</head>
<body>
  <div class="dashboard-layout">
    <header class="dashboard-header">...</header>
    <main class="graph-area" id="graph-area"></main>
    <aside class="sidebar" id="sidebar"></aside>
    <section class="feed-area" id="feed-area"></section>
  </div>
  <script>
    /* All application JS here -- 1500-2500 lines */
  </script>
</body>
</html>`;
```

## Anti-Patterns to Avoid

### Anti-Pattern 1: Polling for Real-Time Updates

**What:** Using `setInterval` + `fetch('/api/events')` to check for new events.
**Why bad:** 5-second polling means 5-second latency. For "watch Claude think," this destroys the real-time feeling. Also wastes bandwidth on empty responses.
**Instead:** WebSocket via Durable Objects. Events arrive in <50ms.

### Anti-Pattern 2: Full SVG Rebuild on Data Change

**What:** Clearing `innerHTML` and rebuilding the entire SVG string on every state update (v1 pattern).
**Why bad:** Nodes jump to new positions. No transition animation possible. DOM thrashing. Force simulation can't preserve state.
**Instead:** D3 data join pattern (enter/update/exit). Only modified elements transition.

### Anti-Pattern 3: Inlining D3 in the Worker Script

**What:** Copy-pasting D3.min.js into the Worker's template literal HTML.
**Why bad:** Adds ~280KB to the Worker script size. Defeats browser caching (D3 is the same for every visitor; jsdelivr CDN caches it globally). Makes the Worker script harder to read and deploy.
**Instead:** External CDN `<script>` tag. Browser caches D3 separately.

### Anti-Pattern 4: Using `this.sessions = new Map()` for Connection Tracking in DO

**What:** Manually tracking WebSocket connections in a Map on the DO instance.
**Why bad:** The Map doesn't survive hibernation. When the DO wakes from hibernation, the Map is empty but connections still exist. The Hibernation API's `getWebSockets()` is the only reliable way to enumerate connections after wake.
**Instead:** Use `this.ctx.getWebSockets()` for enumeration. Use `serializeAttachment` / `deserializeAttachment` for per-connection metadata. The runtime manages the connection list.

### Anti-Pattern 5: Storing Large State in DO Attachments

**What:** Using `serializeAttachment` to store large objects (full sorry-db, event history) on each WebSocket.
**Why bad:** Attachment max size is 2048 bytes. Anything larger silently fails or throws.
**Instead:** Store large data in DO SQLite or KV. Attachments hold only small metadata (client ID, subscribed filters, connection timestamp).

### Anti-Pattern 6: Global Singleton DO for All Traffic

**What:** Routing ALL Worker requests (HTML serving, API calls, static assets) through the Durable Object.
**Why bad:** DO has ~1000 req/s soft limit. HTML serving and API reads don't need coordination. Only WebSocket connections and event broadcasts need the DO.
**Instead:** Worker handles HTTP directly. Only WebSocket upgrades and event broadcasts route to the DO. This means the Worker does the heavy lifting; the DO handles only WebSocket state.

## Scalability Considerations

| Concern | At 1-5 viewers | At 50 viewers | At 500+ viewers |
|---------|----------------|---------------|-----------------|
| WebSocket connections | Single DO handles trivially | Single DO still fine | Need to shard rooms or rate-limit connections |
| Event broadcast | Iterate 1-5 WebSockets per event | Iterate 50 WS -- still sub-ms | Consider event batching (50-100ms windows) |
| KV reads on page load | Negligible | Negligible (KV is cached at edge) | Negligible |
| Force simulation (browser) | Runs at 60fps with 100 nodes | Same -- simulation is client-side | Same |
| Worker CPU | <1ms per HTML serve | <1ms per serve | <1ms per serve (Workers scale horizontally) |
| DO CPU | <1ms per broadcast | <1ms with 50 WS | Consider batching |

**Reality check:** This dashboard will have 1-5 simultaneous viewers. Designing for 500+ is over-engineering. The architecture handles the real-world load trivially.

## Sources

- [Cloudflare DO WebSocket Hibernation example](https://developers.cloudflare.com/durable-objects/examples/websocket-hibernation-server/)
- [Cloudflare DO best practices](https://developers.cloudflare.com/durable-objects/best-practices/websockets/)
- [Cloudflare DO rules](https://developers.cloudflare.com/durable-objects/best-practices/rules-of-durable-objects/)
- [D3 force simulation](https://d3js.org/d3-force)
- [D3 data join](https://d3js.org/d3-selection/joining)
- [D3 transitions](https://d3js.org/d3-transition)
- [Cloudflare Workers limits](https://developers.cloudflare.com/workers/platform/limits/)
- Existing v1 dashboard code (`dashboard/src/index.js`)

---

*Architecture research: 2026-03-14*
