# Requirements: PhysProof Dashboard v2

**Defined:** 2026-03-14
**Core Value:** Make Claude's theorem-proving intelligence visible and controllable in real time

## v1 Requirements

Requirements for initial release. Fully separate Cloudflare Worker — own KV namespace, own deploy, own data pipeline. Only shared artifact: Lean source files in `PhysProof/`.

### Real-Time Infrastructure

- [ ] **RT-01**: Dashboard receives events via WebSocket push (Durable Objects), not polling
- [ ] **RT-02**: Client auto-reconnects on WebSocket disconnect with exponential backoff
- [x] **RT-03**: New event pipeline with enriched event types (attempt, failure, insight, resolution, session_narrative, build_status)
- [ ] **RT-04**: Event ingestion API endpoint accepts events from Claude sessions and broadcasts to all connected clients

### Dependency Graph

- [x] **GRAPH-01**: D3 force-layout graph renders all sorry-db nodes (~55-100) with zoom, pan, and drag
- [x] **GRAPH-02**: Nodes are color-coded by status: red (sorry), green (proved), amber (in-progress), dashed border (planned)
- [x] **GRAPH-03**: Nodes transition from hollow to filled when sorry resolves, with smooth animation
- [x] **GRAPH-04**: Resolution triggers ripple animation propagating along outgoing edges to dependent nodes
- [x] **GRAPH-05**: Click any node to open detail sidebar showing sorry metadata, strategy, difficulty, Lean4 source snippet
- [ ] **GRAPH-06**: Graph updates in real-time when WebSocket events arrive (node status changes, new nodes)
- [ ] **GRAPH-07**: Proof tree view showing theorem -> lemma -> sorry hierarchy as a separate DAG visualization

### Live Intelligence Feed

- [ ] **FEED-01**: Scrolling live feed displays proof attempts, tactic sequences, and failures as they happen
- [ ] **FEED-02**: Session narrative panel shows what Claude is doing in natural language
- [ ] **FEED-03**: Strategy selection display shows why Claude chose this sorry and what approach it's trying
- [ ] **FEED-04**: Failure analysis view catalogs dead ends per sorry with tactic sequence, error, and time spent
- [ ] **FEED-05**: Lessons learned feed renders accumulated insights across sessions, tagged by sorry context
- [ ] **FEED-06**: Build status indicator shows lake build state (success/failure/building) with last output

### Solver Control

- [ ] **CTRL-01**: Authenticated control panel (API token) to queue proof targets by sorry name
- [ ] **CTRL-02**: User can set priority order for queued targets
- [ ] **CTRL-03**: User can pause/resume the solver queue
- [ ] **CTRL-04**: Claude reads the KV queue at session start and follows queued priorities
- [ ] **CTRL-05**: Control state persists in KV and survives Worker restarts

### Proof Showcase

- [ ] **SHOW-01**: Solved proofs display before/after diff (sorry placeholder -> actual proof)
- [ ] **SHOW-02**: Each solved proof includes a natural language narrative explaining the proof approach
- [ ] **SHOW-03**: Lean4 code is syntax-highlighted in the proof display

### Visual Design

- [ ] **VIS-01**: Academic visual style with Computer Modern Serif font, warm cream paper palette
- [ ] **VIS-02**: Responsive CSS grid layout -- full experience on mobile and desktop
- [ ] **VIS-03**: Phase progress overview bars showing proved/total per phase (Analysis, Geometry, Algebra, Physics, QFT, Targets)
- [ ] **VIS-04**: Graph uses ResizeObserver for dynamic sizing (not viewBox scaling)

### Infrastructure

- [x] **INFRA-01**: Completely separate Cloudflare Worker (own name, own wrangler.toml, own deploy script)
- [x] **INFRA-02**: Own KV namespace (not sharing v1's `PHYSPROOF` namespace)
- [x] **INFRA-03**: Own sorry/proof scanner that reads Lean source files directly (independent of v1's sorry-scan.sh and .sorry-db)
- [x] **INFRA-04**: Own event emission pipeline (independent of v1's emit.sh and push-dashboard.sh)
- [x] **INFRA-05**: Deploy pipeline supports Durable Object bindings and migrations
- [x] **INFRA-06**: API token authentication for all write/control endpoints; reads are public
- [x] **INFRA-07**: Zero coupling to v1 dashboard code -- can be developed, deployed, and broken independently

## v2 Requirements

Deferred to future iteration.

### Visual Polish

- **VIS-V2-01**: Dark mode toggle via `prefers-color-scheme` media query
- **VIS-V2-02**: Historical graph snapshots (time-machine replay of proof progress)

### Advanced Control

- **CTRL-V2-01**: Automated session triggering from dashboard (webhook -> Claude)
- **CTRL-V2-02**: Multi-project support (beyond PhysProof)

## Out of Scope

| Feature | Reason |
|---------|--------|
| OAuth/SSO authentication | Single-user control, API token sufficient |
| WebGL/3D graph | Visual noise at 50-100 nodes, SVG clearer for academic style |
| Chat/comments | Not a collaboration tool -- session journals are the record |
| Email/push notifications | WebSocket is the notification channel |
| Persistent user accounts | Public read, token for write, no user model needed |
| Mobile native app | Web responsive is sufficient |
| Graph scaling beyond 100 nodes | Optimized for current project scope |
| Sharing KV namespace with v1 | Full isolation -- own KV, own data pipeline |
| Reusing v1's sorry-scan.sh or emit.sh | v2 scans Lean files independently |
| Same Worker as v1 | Separate Worker -- zero blast radius on v1 |

## Traceability

| Requirement | Phase | Status |
|-------------|-------|--------|
| RT-01 | Phase 1 | Pending |
| RT-02 | Phase 1 | Pending |
| RT-03 | Phase 1 | Complete |
| RT-04 | Phase 1 | Pending |
| GRAPH-01 | Phase 2 | Complete |
| GRAPH-02 | Phase 2 | Complete |
| GRAPH-03 | Phase 2 | Complete |
| GRAPH-04 | Phase 2 | Complete |
| GRAPH-05 | Phase 2 | Complete |
| GRAPH-06 | Phase 2 | Pending |
| GRAPH-07 | Phase 5 | Pending |
| FEED-01 | Phase 4 | Pending |
| FEED-02 | Phase 4 | Pending |
| FEED-03 | Phase 4 | Pending |
| FEED-04 | Phase 4 | Pending |
| FEED-05 | Phase 4 | Pending |
| FEED-06 | Phase 4 | Pending |
| CTRL-01 | Phase 5 | Pending |
| CTRL-02 | Phase 5 | Pending |
| CTRL-03 | Phase 5 | Pending |
| CTRL-04 | Phase 5 | Pending |
| CTRL-05 | Phase 5 | Pending |
| SHOW-01 | Phase 5 | Pending |
| SHOW-02 | Phase 5 | Pending |
| SHOW-03 | Phase 5 | Pending |
| VIS-01 | Phase 3 | Pending |
| VIS-02 | Phase 3 | Pending |
| VIS-03 | Phase 3 | Pending |
| VIS-04 | Phase 2 | Pending |
| INFRA-01 | Phase 1 | Complete |
| INFRA-02 | Phase 1 | Complete |
| INFRA-03 | Phase 1 | Complete |
| INFRA-04 | Phase 1 | Complete |
| INFRA-05 | Phase 1 | Complete |
| INFRA-06 | Phase 1 | Complete |
| INFRA-07 | Phase 1 | Complete |

**Coverage:**
- v1 requirements: 36 total
- Mapped to phases: 36
- Unmapped: 0

---
*Requirements defined: 2026-03-14*
*Last updated: 2026-03-15 after plan 02-02 completion*
