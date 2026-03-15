# Roadmap: PhysProof Dashboard v2

## Overview

PhysProof Dashboard v2 transforms Claude's theorem-proving work into a live, visual command center. The roadmap moves from infrastructure (separate Worker + Durable Objects WebSocket) through the core interactive graph, visual design system, real-time intelligence feed, and finally solver control with proof showcase. Each phase delivers a complete, verifiable capability that builds on the previous -- the dashboard is usable after Phase 2 and progressively richer through Phase 5.

## Phases

**Phase Numbering:**
- Integer phases (1, 2, 3): Planned milestone work
- Decimal phases (2.1, 2.2): Urgent insertions (marked with INSERTED)

Decimal phases appear between their surrounding integers in numeric order.

- [ ] **Phase 1: Infrastructure Foundation** - Separate Worker, KV namespace, Durable Objects WebSocket, event pipeline, auth, sorry scanner
- [ ] **Phase 2: Dependency Graph** - D3 force-layout graph with color-coded nodes, zoom/pan/drag, click-to-inspect, real-time graph updates
- [ ] **Phase 3: Visual Design + Layout** - Academic typography, paper palette, responsive CSS grid, phase progress bars
- [ ] **Phase 4: Live Intelligence Feed** - Scrolling proof attempt feed, session narrative, strategy display, failure analysis, lessons, build status
- [ ] **Phase 5: Solver Control + Proof Showcase** - Authenticated control panel, proof queue, pause/resume, solved proof display, proof tree view

## Phase Details

### Phase 1: Infrastructure Foundation
**Goal**: A fully isolated v2 Worker is deployed and serving a page at gsd.physproof.thisness.us with WebSocket real-time push, its own KV namespace, its own sorry scanner, its own event pipeline, and API token auth for writes
**Depends on**: Nothing (first phase)
**Requirements**: INFRA-01, INFRA-02, INFRA-03, INFRA-04, INFRA-05, INFRA-06, INFRA-07, RT-01, RT-02, RT-03, RT-04
**Success Criteria** (what must be TRUE):
  1. Visiting gsd.physproof.thisness.us loads a page served by the v2 Worker (completely separate from the v1 dashboard at /)
  2. Browser opens a WebSocket connection to a Durable Object and receives broadcast events in real time when events are POSTed to the ingestion API
  3. WebSocket auto-reconnects after disconnect (simulated by redeploying) with exponential backoff and receives catch-up events on reconnect
  4. The v2 sorry scanner independently reads Lean source files and produces node data without depending on v1's sorry-scan.sh or .sorry-db
  5. Write/control API endpoints reject requests without a valid API token; read endpoints work without authentication
**Plans**: 3 plans

Plans:
- [ ] 01-01-PLAN.md -- Worker scaffold, TypeScript project, Durable Object WebSocket room, API routing with auth, SPA HTML, KV namespace, deploy to production
- [ ] 01-02-PLAN.md -- Sorry scanner (sorrys + edges + proof bodies), emit script, KV seed script, data pipeline
- [ ] 01-03-PLAN.md -- WebSocket end-to-end verification, reconnection testing, human verification of real-time experience

### Phase 2: Dependency Graph
**Goal**: Users see an interactive D3 force-directed graph of all sorry/proof nodes with color-coded status, smooth animations on state changes, and a detail sidebar on click -- all updating in real time via WebSocket
**Depends on**: Phase 1
**Requirements**: GRAPH-01, GRAPH-02, GRAPH-03, GRAPH-04, GRAPH-05, GRAPH-06, VIS-04
**Success Criteria** (what must be TRUE):
  1. All sorry-db nodes (~55-100) render as a force-directed graph with zoom, pan, and drag working on both desktop and mobile touch
  2. Nodes are visually distinct by status: red fill for sorry, green fill for proved, amber fill for in-progress, dashed border for planned -- and clicking any node opens a sidebar with its metadata, strategy, difficulty, and Lean4 source
  3. When a sorry resolves (via WebSocket event), the node smoothly transitions from hollow/red to filled/green with a ripple animation propagating along outgoing edges
  4. The graph container uses ResizeObserver for dynamic sizing and the graph updates in real time when WebSocket events arrive without full page reload
**Plans**: 3 plans

Plans:
- [ ] 02-01-PLAN.md -- D3 force simulation with phase clustering, node/edge rendering with fill-percentage circles, convex hull outlines, zoom/pan/drag
- [ ] 02-02-PLAN.md -- Click-to-inspect detail sidebar with sorry list and inline expansion, fill transition animation, ripple cascade, amber pulse
- [ ] 02-03-PLAN.md -- Real-time graph updates via WebSocket event handling, ResizeObserver dynamic sizing, deploy and human verification

### Phase 3: Visual Design + Layout
**Goal**: The dashboard has a cohesive academic visual identity with Computer Modern typography, warm paper palette, responsive layout that works fully on mobile and desktop, and phase progress overview bars
**Depends on**: Phase 2
**Requirements**: VIS-01, VIS-02, VIS-03
**Success Criteria** (what must be TRUE):
  1. The dashboard uses Computer Modern Serif font with appropriate fallbacks, warm cream paper background, and muted academic color palette consistently across all elements (graph, sidebar, header, future panels)
  2. The layout works on mobile (portrait phone) and desktop (wide monitor) via CSS grid, with all interactive elements accessible on both
  3. Phase progress bars show proved/total counts per phase (Analysis, Geometry, Algebra, Physics, QFT, Targets) with visual fill indicating completion percentage
**Plans**: TBD

Plans:
- [ ] 03-01: CSS custom properties design system, Computer Modern font, paper palette
- [ ] 03-02: Responsive CSS grid layout, phase progress overview bars

### Phase 4: Live Intelligence Feed
**Goal**: Users can watch Claude think in real time -- a scrolling feed shows proof attempts, tactic failures, strategy decisions, session narrative, accumulated lessons, and build status as they happen
**Depends on**: Phase 3
**Requirements**: FEED-01, FEED-02, FEED-03, FEED-04, FEED-05, FEED-06
**Success Criteria** (what must be TRUE):
  1. A scrolling live feed panel displays proof attempts, tactic sequences, and failures as they arrive via WebSocket, with distinct visual treatment per event type (attempt, failure, insight, resolution)
  2. Session narrative panel shows what Claude is doing in natural language, and strategy selection display shows why Claude chose this sorry and what approach it is trying
  3. Failure analysis view catalogs dead ends per sorry with tactic sequence, error message, and time spent -- viewable historically, not just live
  4. Lessons learned feed renders accumulated insights across sessions tagged by sorry context, and build status indicator shows current lake build state with last output
**Plans**: TBD

Plans:
- [ ] 04-01: Event type taxonomy, feed panel rendering, scrolling behavior
- [ ] 04-02: Session narrative, strategy display, failure analysis, lessons feed, build status

### Phase 5: Solver Control + Proof Showcase
**Goal**: Users can steer Claude's proof work by queuing targets, setting priorities, and pausing/resuming -- and view solved proofs with before/after diffs, narratives, and syntax-highlighted Lean4 code, plus a proof tree DAG view
**Depends on**: Phase 4
**Requirements**: CTRL-01, CTRL-02, CTRL-03, CTRL-04, CTRL-05, SHOW-01, SHOW-02, SHOW-03, GRAPH-07
**Success Criteria** (what must be TRUE):
  1. An authenticated control panel lets the user queue proof targets by sorry name, reorder priority, and pause/resume the solver queue -- all persisted in KV and surviving Worker restarts
  2. Claude reads the KV queue at session start and follows the queued priorities for sorry resolution order
  3. Solved proofs display a before/after diff (sorry placeholder vs actual proof), a natural language narrative explaining the approach, and syntax-highlighted Lean4 code
  4. A proof tree view shows the theorem-to-lemma-to-sorry hierarchy as a separate DAG visualization distinct from the dependency graph
**Plans**: TBD

Plans:
- [ ] 05-01: Control panel UI, queue management, KV persistence, auth
- [ ] 05-02: Proof showcase display, before/after diff, syntax highlighting
- [ ] 05-03: Proof tree DAG visualization

## Progress

**Execution Order:**
Phases execute in numeric order: 1 -> 2 -> 3 -> 4 -> 5

| Phase | Plans Complete | Status | Completed |
|-------|----------------|--------|-----------|
| 1. Infrastructure Foundation | 3/3 | Complete | 2026-03-15 |
| 2. Dependency Graph | 2/3 | In Progress | - |
| 3. Visual Design + Layout | 0/2 | Not started | - |
| 4. Live Intelligence Feed | 0/2 | Not started | - |
| 5. Solver Control + Proof Showcase | 0/3 | Not started | - |
