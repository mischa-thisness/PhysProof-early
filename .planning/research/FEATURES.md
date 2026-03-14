# Feature Landscape

**Domain:** Real-time proof visualization dashboard
**Researched:** 2026-03-14

## Table Stakes

Features users expect from a proof-tracking dashboard. Missing = product feels incomplete.

| Feature | Why Expected | Complexity | Notes |
|---------|--------------|------------|-------|
| Dependency graph with node status | The whole point -- visual map of proof state | High | D3 force-layout with color-coded nodes (sorry/proved/in-progress/planned). v1 has a static SVG version; v2 needs animated, interactive D3. |
| Real-time event updates | "Watch Claude think" requires instant push | High | WebSocket via Durable Objects. Events: proof attempts, tactic failures, sorry resolutions, session start/end, build status. |
| Click-to-inspect nodes | Users need detail on demand | Medium | Click node -> sidebar shows sorry details, strategy, difficulty, references, Lean4 source snippet. v1 has this partially. |
| Phase progress overview | At-a-glance project health | Low | Progress bars per phase (Analysis, Geometry, etc.). Percentage = proved/total sorrys. |
| Session history list | Context about what happened when | Low | List of session journals with date, sorry count delta, narrative summary. Already stored in KV. |
| Build status indicator | Is the project compiling? | Low | Green/red/building status bar from last `lake build` output. Already in KV via push-dashboard.sh. |
| Responsive layout | Must work on mobile | Medium | CSS grid with breakpoints. Graph is the primary view; panels collapse to stacked on mobile. |
| Public read access | Anyone can watch progress | Low | Already implemented. No auth for GET routes. |

## Differentiators

Features that set this dashboard apart from generic project trackers.

| Feature | Value Proposition | Complexity | Notes |
|---------|-------------------|------------|-------|
| Animated fill transitions | Nodes visually "fill up" when sorrys resolve -- hollow -> solid with easing | Medium | D3 transition on SVG fill. `easeElasticOut` for satisfying bounce effect. Ripple ring animation on resolution. |
| Live proof attempt feed | Stream-of-consciousness view of Claude's reasoning | Medium | WebSocket-pushed events rendered in a scrolling feed panel. Event types: attempt, failure, insight, resolution, session_narrative. |
| Strategy selection display | See WHY Claude chose this sorry and this approach | Low | Render strategy field from sorry-db entry. Already in data. |
| Failure analysis view | Dead ends catalogued -- what didn't work and why | Medium | Aggregate failed proof attempts per sorry. Show tactic sequence, error message, time spent. Valuable for avoiding repeated failures. |
| Solved proof showcase | Before/after diff with narrative | Medium | When a sorry resolves: show the old `sorry` placeholder vs. the actual proof term. Syntax-highlighted Lean4 code. Natural language explanation. |
| Proof tree visualization | Theorem -> lemma -> sorry hierarchy | High | Nested tree/DAG view (alternative to force-layout). Shows which theorems depend on which sorrys. Different from the file-dependency graph. Defer to later phase. |
| Solver control panel | Queue targets, pause/resume, steer strategy | Medium | Authenticated UI (API token). Write to KV queue that Claude reads at session start. Bi-directional WebSocket for control commands. |
| Lessons learned feed | Accumulating insights across sessions | Low | Render lessons-learned.md content. Each lesson tagged with session and sorry context. |
| Ripple propagation on graph | When a sorry resolves, animate a ripple through dependent edges | High | On resolution event: (1) node fill transition, (2) ripple ring, (3) wave propagates along outgoing edges to downstream nodes. Complex D3 animation choreography. |
| Academic visual identity | LaTeX-like typography, paper palette, precision | Medium | Computer Modern Serif font, warm cream palette, careful spacing. Signals mathematical seriousness. |

## Anti-Features

Features to explicitly NOT build.

| Anti-Feature | Why Avoid | What to Do Instead |
|--------------|-----------|-------------------|
| OAuth/SSO authentication | Single-user control, massive complexity | API token in `X-Sync-Key` header. Already implemented for write endpoints. |
| Multi-room/multi-project | This is one dashboard for one project | Single DO instance via `getByName("physproof")`. |
| Chat/comments | Not a collaboration tool | Session journals serve as the narrative record. |
| WebGL/3D graph | Visual noise, no added insight at 50-100 nodes | SVG force-layout is clearer and easier to style academically. |
| Persistent user sessions / accounts | Nobody needs to "log in" to view | Public read. Token for write. No user model. |
| Email/push notifications | Nobody is waiting for email about proof resolution | WebSocket is the notification channel. |
| Historical graph snapshots (time machine) | Complexity explosion, limited value | KV history array tracks sorry count over time. Full graph replay is out of scope. |
| Automated session triggering | Complex, error-prone, not needed | Control panel sets priorities in KV. Claude reads on next manual session start. |
| Dark mode (initial release) | Nice-to-have, not table stakes | CSS custom properties make it easy to add later. Define palette in variables, add `prefers-color-scheme` media query in a future iteration. |

## Feature Dependencies

```
WebSocket infrastructure --> Live feed
WebSocket infrastructure --> Solver control
WebSocket infrastructure --> Real-time graph updates
WebSocket infrastructure --> Ripple animation (triggered by events)

D3 force graph (basic) --> Click-to-inspect
D3 force graph (basic) --> Animated fill transitions
D3 force graph (basic) --> Zoom/pan
D3 force graph (basic) --> Drag nodes

Event pipeline redesign --> Live feed (richer event types needed)
Event pipeline redesign --> Failure analysis (needs attempt/failure events)
Event pipeline redesign --> Solved proof showcase (needs resolution events with code)

API token auth (already exists) --> Solver control

Sorry-db (already exists) --> Phase progress
Sorry-db (already exists) --> Strategy display
Sorry-db (already exists) --> Node status colors
```

## MVP Recommendation

Prioritize for v2 Phase 1:

1. **D3 force-layout graph** with color-coded nodes, zoom, pan, drag -- replaces v1 static SVG
2. **WebSocket infrastructure** (DO setup, client connection, reconnection)
3. **Real-time event push** -- events flow through WebSocket to update graph + feed
4. **Live proof attempt feed** -- scrolling event log
5. **Academic visual styling** -- Computer Modern font, paper palette, node design
6. **Click-to-inspect** -- node detail sidebar

Defer to v2 Phase 2:
- Solver control panel (needs UI for command input + auth flow)
- Failure analysis view (needs richer event types from pipeline redesign)
- Solved proof showcase (needs resolution events with code diffs)
- Proof tree visualization (different graph structure, complex)
- Ripple propagation along edges (complex animation choreography)

Defer to v2 Phase 3 or later:
- Dark mode (CSS variables make it easy later)

## Sources

- PhysProof PROJECT.md -- requirements list
- v1 dashboard code (`dashboard/src/index.js`) -- existing feature baseline
- [Cloudflare DO WebSocket best practices](https://developers.cloudflare.com/durable-objects/best-practices/websockets/)
- [D3 transition module](https://d3js.org/d3-transition)
- [D3 force module](https://d3js.org/d3-force)

---

*Feature research: 2026-03-14*
