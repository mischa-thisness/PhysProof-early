# Project Research Summary

**Project:** PhysProof Dashboard v2
**Domain:** Real-time proof visualization dashboard (Cloudflare Workers + Durable Objects + D3 force graph)
**Researched:** 2026-03-14
**Confidence:** HIGH

## Executive Summary

PhysProof Dashboard v2 is a real-time visualization layer for a Lean4 formal mathematics project. It replaces a static SVG dependency graph and polling-based event feed with an animated D3.js force-directed graph and WebSocket-pushed live events, all served from a single Cloudflare Worker file with no build step. The domain is well-understood: this is a standard "single-page dashboard served from an edge worker" pattern, extended with Durable Objects for WebSocket fan-out and an academic visual identity (Computer Modern typography, warm paper palette) that signals mathematical seriousness.

The recommended approach is to extend the existing v1 Worker (`dashboard/src/index.js`, 2728 lines) with a new `/gsd` route serving the v2 dashboard. D3.js v7.9.0 loads from jsdelivr CDN as a single `<script>` tag -- no npm, no bundler, no ESM imports. Cloudflare Durable Objects with the WebSocket Hibernation API provide real-time event push. A single DO instance per "room" (one room for the entire dashboard) handles all connected viewers via `getByName("physproof")`. KV storage continues to hold persistent state (sorry-db, sessions, build status). The architecture has zero new external dependencies beyond D3 on CDN.

The primary risks are operational, not technical. The existing `make deploy` script uses the Cloudflare REST API (not wrangler), and its metadata JSON must be updated with DO bindings and migrations before the first v2 deploy -- without this, every WebSocket route returns 500. The second risk is the Durable Object hibernation trap: any code that tracks WebSocket connections in a manual `Map` or `Set` will silently break after hibernation, causing broadcasts to deliver to zero clients. Both risks have clear, documented mitigations.

## Key Findings

### Recommended Stack

The stack is deliberately minimal. No framework, no build step, no npm for frontend code. Everything runs in a single Worker file that constructs HTML as a template literal string.

**Core technologies:**
- **D3.js v7.9.0** (full UMD bundle, jsdelivr CDN): Force-directed graph layout, SVG manipulation, animated transitions, zoom/pan/drag. ~93KB gzipped. The full bundle via a single `<script>` tag is simpler and faster than cherry-picking ESM submodules (6+ HTTP requests vs 1).
- **Cloudflare Durable Objects** (Hibernation API): WebSocket connection management and event fan-out. Single instance per dashboard. Hibernation eliminates duration charges when idle. `setWebSocketAutoResponse` handles ping/pong without waking the DO.
- **Cloudflare KV** (`PHYSPROOF` namespace): Persistent state for sorry-db, session journals, Lean files, build status. Read-heavy, write-infrequent. Already populated by existing bash pipeline.
- **Computer Modern Serif** (web font, CDN): The LaTeX body font. Immediately recognizable as academic/mathematical. ~100KB one-time download, browser-cached. System fallback: Georgia, Palatino.
- **CSS Custom Properties**: Full theming via `:root` variables. Academic color palette (warm cream paper, muted brick red for sorrys, forest green for proved). Enables future dark mode via media query.

**Critical version requirement:** Cloudflare Worker `compatibility_date` must be `2025-12-01` or later for `getByName()` API and WebSocket Hibernation.

### Expected Features

**Must have (table stakes):**
- D3 force-layout dependency graph with color-coded node status (sorry/proved/in-progress/planned)
- Real-time event push via WebSocket (replaces 5-second polling)
- Click-to-inspect nodes (sidebar with sorry details, strategy, Lean4 source)
- Phase progress overview (percentage bars per phase)
- Session history list (date, sorry delta, narrative)
- Build status indicator (green/red/building from last `lake build`)
- Responsive layout (CSS grid, mobile-friendly)
- Public read access (no auth for viewing)

**Should have (differentiators):**
- Animated fill transitions (hollow to solid on sorry resolution, easeElasticOut bounce)
- Live proof attempt feed (streaming event log with attempt/failure/insight/resolution types)
- Strategy selection display (why Claude chose this sorry and approach)
- Failure analysis view (dead ends catalogued with tactic sequence and error)
- Ripple ring animation on sorry resolution (CSS @keyframes on separate SVG circle)
- Academic visual identity (Computer Modern, paper palette, precision spacing)

**Defer (v2 Phase 2+):**
- Solver control panel (needs auth flow + command protocol design)
- Solved proof showcase (needs resolution events with code diffs)
- Proof tree visualization (different graph structure, complex DAG)
- Ripple propagation along edges (complex animation choreography)
- Dark mode (CSS variables make it trivial later)

### Architecture Approach

The architecture follows the "thin coordinator" pattern: the Worker handles all HTTP requests and HTML serving directly, while the Durable Object handles only WebSocket connections and event broadcast. This keeps DO load minimal (only WS messages, never HTTP) and avoids the anti-pattern of routing all traffic through a single DO.

**Major components:**
1. **Worker (fetch handler)** -- HTTP routing, HTML serving as template literal, API endpoints, KV reads/writes, auth checking. Routes WebSocket upgrades and event broadcasts to the DO.
2. **DashboardRoom (Durable Object)** -- WebSocket connection management via Hibernation API, event fan-out to all connected viewers, event buffering in SQLite (last 200 events for new-connection catch-up). Single instance via `getByName("physproof")`.
3. **KV (PHYSPROOF namespace)** -- Persistent storage for sorry-db (graph node data), session journals, Lean file content, build status, event history (legacy). Written by bash scripts (`push-dashboard.sh`, `emit.sh`), read by Worker on page load.
4. **Browser client** -- D3 force-layout rendering in SVG, WebSocket connection with exponential backoff reconnection, event dispatching to graph mutations and feed panel. All JS is inline in the Worker-served HTML.
5. **Emit pipeline** -- Existing bash scripts that POST events to `/api/event` during Claude proof sessions. Worker auth-checks the `X-Sync-Key` header, then calls `DO.broadcast()` for real-time push.

**Key data flows:**
- Page load: GET /gsd -> Worker serves HTML -> client fetches /api/state (KV read) -> D3 renders graph -> client opens WebSocket -> DO sends catch-up events
- Live event: emit.sh POSTs to /api/event -> Worker writes to KV (backward compat) + calls DO.broadcast() -> DO iterates getWebSockets(), sends to all viewers -> client updates graph + feed
- Session sync: make end -> push-dashboard.sh POSTs updated sorry-db to /api/sync -> Worker writes KV + DO broadcasts sync event -> clients refetch /api/state, D3 transitions animate changes

### Critical Pitfalls

1. **DO hibernation breaks manual connection tracking** -- Using `new Map()` or `new Set()` to track WebSocket clients silently fails after hibernation. The Map re-initializes empty but connections persist. Broadcasts deliver to zero clients. Use ONLY `this.ctx.getWebSockets()` for enumeration and `serializeAttachment`/`deserializeAttachment` for per-connection metadata (max 2048 bytes).

2. **D3 force simulation restart causes node teleportation** -- Recreating the simulation on data change makes all nodes jump to new positions. Keep a persistent simulation instance, merge new data into existing node arrays (preserving x/y/vx/vy coordinates), and use `simulation.alpha(0.3).restart()` for gentle adjustment instead of full rearrangement.

3. **Deploy script missing DO bindings** -- The existing `deploy-dashboard.sh` metadata JSON only includes KV bindings. Without adding `durable_object_namespace` binding and `migrations` with `new_sqlite_classes`, the Worker deploys but crashes on any DO route. This is a one-time, blocking change.

4. **Code deploys disconnect all WebSockets** -- Every `make deploy` restarts all DO instances, terminating active connections. Client-side exponential backoff reconnection (1s, 2s, 4s... max 30s) with catch-up event request on reconnect is mandatory from day one.

5. **D3 zoom and drag conflict** -- Both respond to mouse/touch events. Fix: call `event.sourceEvent.stopPropagation()` in drag handlers. Apply zoom to a container `<g>`, drag to individual node `<g>` elements.

## Implications for Roadmap

Based on research, the work decomposes into 5 phases with clear dependency ordering.

### Phase 1: WebSocket Infrastructure
**Rationale:** Everything real-time depends on the Durable Object being deployed and WebSocket connections working. This is the blocking dependency for all live features. Must come first.
**Delivers:** Working WebSocket connection between browser and DO, event broadcast pipeline, client reconnection with catch-up, updated deploy script with DO bindings.
**Addresses features:** Real-time event updates (table stakes), WebSocket infrastructure (dependency for live feed, solver control, graph updates)
**Avoids pitfalls:** #3 (deploy metadata -- update script BEFORE first v2 deploy), #1 (hibernation -- use getWebSockets() from the start), #4 (deploy disconnect -- implement reconnection in this phase)

### Phase 2: D3 Force Graph
**Rationale:** The graph is the primary visual element and the product's core interaction surface. Building it after WebSocket infrastructure enables real-time updates from the start, avoiding a retrofit.
**Delivers:** Interactive force-directed dependency graph with zoom/pan/drag, color-coded node status, click-to-inspect sidebar, persistent simulation that survives data updates.
**Addresses features:** Dependency graph (table stakes), click-to-inspect (table stakes), zoom/pan/drag interaction
**Avoids pitfalls:** #2 (node teleportation -- persistent simulation instance, merge data, low alpha restart), #5 (zoom/drag conflict -- event propagation control), #11 (node overlap -- forceCollide)

### Phase 3: Academic Visual Design
**Rationale:** Visual polish is best applied after the graph structure is stable. The design system (CSS custom properties, color palette, typography) applies uniformly to all elements -- graph, sidebar, feed, header. Doing it as a separate phase ensures consistency.
**Delivers:** Computer Modern Serif typography, warm paper color palette, node fill/stroke styling per status, ripple animation on resolution, responsive CSS grid layout.
**Addresses features:** Academic visual identity (differentiator), responsive layout (table stakes), animated fill transitions (differentiator)
**Avoids pitfalls:** #7 (font FOUT -- similar system fallback metrics), #15 (template literal escaping -- follow v1 patterns)

### Phase 4: Live Feed + Event Pipeline
**Rationale:** The live feed depends on both WebSocket infrastructure (Phase 1) and visual design (Phase 3) being in place. The event pipeline redesign -- adding richer event types (attempt, failure, insight, resolution) -- is the data format work that enables the feed's differentiating features.
**Delivers:** Scrolling proof attempt feed, event type taxonomy, failure analysis view, strategy display, session narrative rendering.
**Addresses features:** Live proof attempt feed (differentiator), strategy selection display (differentiator), failure analysis view (differentiator), lessons learned feed (differentiator)
**Avoids pitfalls:** #10 (large event payloads -- compact JSON <1KB, references for full content)

### Phase 5: Solver Control + Advanced Features
**Rationale:** Purely additive. Solver control needs the WebSocket bidirectional channel (Phase 1) and auth infrastructure (already exists). Advanced animations (edge ripple propagation) are polish that doesn't block core functionality.
**Delivers:** Solver control panel (queue targets, pause/resume, steer strategy), solved proof showcase (before/after diff), ripple propagation along dependency edges.
**Addresses features:** Solver control panel (differentiator), solved proof showcase (differentiator), ripple propagation (differentiator)

### Phase Ordering Rationale

- Phase 1 must be first: all real-time features depend on the DO WebSocket infrastructure. Without it, nothing beyond v1 polling is possible.
- Phase 2 before Phase 3: styling an empty page is wasted work. Build the graph structure first, then apply the design system.
- Phase 3 before Phase 4: the feed panel's visual treatment (typography, colors, spacing, event card design) depends on the design system being established.
- Phase 4 before Phase 5: solver control sends commands back through the WebSocket, which requires the event pipeline to handle bidirectional messages. The feed establishes the event taxonomy that control builds on.
- Phase 5 is purely additive: solver control and advanced animations are differentiators, not table stakes. They can ship independently.

### Research Flags

**Phases likely needing deeper research during planning:**
- **Phase 1:** DO deployment via REST API metadata format has edge cases (migration behavior on subsequent deploys, handling of `compatibility_date` changes). Worth validating with a test deploy.
- **Phase 4:** Event pipeline design (exact event types, field schemas, backward compatibility with `emit.sh`) needs design work. The current pipeline sends simple JSON; richer event types need a defined taxonomy.
- **Phase 5:** WebSocket command protocol for solver control (message format, auth per-message, command types, error responses) needs design. Also, Lean4 syntax highlighting without a build step needs research (highlight.js CDN vs. regex-based).

**Phases with standard patterns (skip research-phase):**
- **Phase 2:** D3 force-layout with data join, zoom, drag is extremely well-documented. Official D3 examples cover the exact pattern needed.
- **Phase 3:** Pure CSS custom properties, web fonts, responsive grid. No unknowns.

## Confidence Assessment

| Area | Confidence | Notes |
|------|------------|-------|
| Stack | HIGH | D3 v7.9.0 verified via official docs and CDN. DO Hibernation API verified via Cloudflare official docs. All CDN URLs tested. Platform limits checked against current free-plan documentation. |
| Features | HIGH | Feature list derived from PROJECT.md requirements and v1 codebase analysis. Feature dependencies mapped from technical constraints (WebSocket before live feed, graph before click-to-inspect). Anti-features well-reasoned. |
| Architecture | HIGH | Worker + DO + KV architecture is the canonical Cloudflare pattern, documented with complete code examples. D3 data join is the standard approach for dynamic graph updates. Single-file Worker pattern proven by v1 (2728 lines, deployed and running). |
| Pitfalls | HIGH | Top pitfall (hibernation connection tracking) verified from Cloudflare official docs and third-party analysis (Thomas Gauvin). D3 simulation restart behavior is well-known in the community. Deploy metadata format verified from Cloudflare multipart upload docs. All pitfalls have concrete prevention strategies. |

**Overall confidence:** HIGH

### Gaps to Address

- **Event pipeline schema:** The current `emit.sh` sends ad-hoc JSON. v2 needs a defined event taxonomy (attempt, failure, insight, resolution, session_start, session_end, build_status) with consistent field names. Design this during Phase 4 planning.
- **DO migration on re-deploy:** The `migrations` field with `new_sqlite_classes` is needed on first deploy but should be harmless on subsequent deploys (Cloudflare ignores already-applied migrations). Validate this assumption during Phase 1 implementation.
- **Lean4 syntax highlighting in browser:** The solved proof showcase (Phase 5) needs code highlighting without a build step. Options: highlight.js from CDN (supports many languages, possibly not Lean4), Prism.js, or simple regex-based highlighting. Research when Phase 5 is reached.
- **Mobile touch targets:** D3 handles touch events for drag and zoom, but 20px node circles may be too small on phone screens. May need to increase node radius or add invisible larger touch targets. Test during Phase 3 responsive work.
- **Worker script size ceiling:** v1 is ~85KB. v2 additions (D3 graph code, WebSocket client, new panels, CSS) will add ~80-100KB. Total ~170-200KB, well under the 3MB compressed limit, but worth monitoring. If it grows beyond expectations, Cloudflare Workers Static Assets can offload the HTML.

## Sources

### Primary (HIGH confidence)
- [D3.js official documentation](https://d3js.org/) -- v7.9.0, force module, transition module, zoom, drag, data join
- [D3 on jsDelivr](https://www.jsdelivr.com/package/npm/d3) -- CDN URLs, UMD bundle
- [D3 subpackage versions](https://www.jsdocs.io/package/d3) -- all 30 submodules verified at d3@7.9.0
- [Cloudflare DO WebSocket Hibernation example](https://developers.cloudflare.com/durable-objects/examples/websocket-hibernation-server/) -- complete code pattern
- [Cloudflare DO WebSocket best practices](https://developers.cloudflare.com/durable-objects/best-practices/websockets/) -- batching, hibernation, auto-response
- [Cloudflare DO Namespace API](https://developers.cloudflare.com/durable-objects/api/namespace/) -- getByName API
- [Cloudflare DO migrations](https://developers.cloudflare.com/durable-objects/reference/durable-objects-migrations/) -- new_sqlite_classes
- [Cloudflare DO rules](https://developers.cloudflare.com/durable-objects/best-practices/rules-of-durable-objects/) -- singleton pattern guidance
- [Cloudflare Workers limits](https://developers.cloudflare.com/workers/platform/limits/) -- script size, CPU, memory
- [Cloudflare DO limits](https://developers.cloudflare.com/durable-objects/platform/limits/) -- storage, message size, attachment max
- [Cloudflare multipart upload metadata](https://developers.cloudflare.com/workers/configuration/multipart-upload-metadata/) -- DO bindings in REST API deploy

### Secondary (MEDIUM confidence)
- [Thomas Gauvin: Debugging WebSocket Hibernation](https://thomasgauvin.com/writing/how-cloudflare-durable-objects-websocket-hibernation-works/) -- hibernation gotchas, community validation
- [Computer Modern web font repo](https://github.com/dreampulse/computer-modern-web-font) -- CDN stylesheet
- [Latin Modern web fonts](https://lalten.github.io/lmweb/) -- monospace companion
- [Modern Font Stacks](https://modernfontstacks.com/) -- system font fallbacks
- PhysProof PROJECT.md -- requirements list and existing architecture
- v1 dashboard code (`dashboard/src/index.js`) -- existing patterns, template literal approach, route structure

---

*Research completed: 2026-03-14*
*Ready for roadmap: yes*
