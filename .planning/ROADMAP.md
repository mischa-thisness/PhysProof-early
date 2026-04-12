# Roadmap: PhysProof Studio

## Milestones

- ✅ **v1.0 PhysProof Studio** - Phases 1-9 (shipped 2026-04-11)
- 🚧 **v1.1 Studio Live** - Phases 10-13 (in progress)

## Phases

<details>
<summary>v1.0 PhysProof Studio (Phases 1-9) - SHIPPED 2026-04-11</summary>

- [x] **Phase 1: Foundation & Data Layer** - Docker Compose scaffold, Leptos SPA with dark theme, parsers for all 4 DB formats
- [x] **Phase 2: Proof Dashboard** - Sorry tracking, burndown charts, build status, health grading, and proof management panels
- [x] **Phase 3: Core Dependency Graph** - Interactive 2D layered DAG with status coloring and node inspection
- [x] **Phase 4: Advanced Graph Features** - 3D force-directed view, Mathlib dependency chaining, critical path, contagion overlay, and WebGL performance
- [x] **Phase 5: Lean4 Editor Core** - Monaco editor with Lean4 LSP integration, syntax highlighting, error diagnostics, and InfoView panel
- [x] **Phase 6: Editor Advanced Features** - Tactic search UI, statement verification workflow, and VS Code deep-linking
- [x] **Phase 7: AI Agent Integration** - Claude agent via Agent OS with structured prove/explain/decompose feedback loop
- [x] **Phase 8: Physics & Experimental Data** - Experimental verification panel, citation tracking, literate proof narratives, and Kolmogorov density metrics
- [x] **Phase 9: Deployment & Any-Repo Support** - Any Lean4 repository auto-discovery, PhysProof reference project, and production hardening

### Phase 1: Foundation & Data Layer
**Goal**: Developers have a running 3-service Docker environment with a routed Leptos SPA and reactive data store parsing all PhysProof metadata formats
**Depends on**: Nothing (first phase)
**Requirements**: INFRA-01, INFRA-03, INFRA-04
**Success Criteria** (what must be TRUE):
  1. `docker compose up` starts Axum server, Lean4 LSP process, and Agent OS sidecar with no manual steps
  2. Browser loads a dark-themed Leptos SPA at localhost with client-side routing between placeholder pages (dashboard, graph, editor, agent)
  3. Data parser crate reads `.sorry-db`, `.contagion-db`, `.audit-db`, and `.proof-metrics-db` files and exposes parsed data via Leptos reactive signals
  4. Changes to `.lean` files or DB files trigger incremental re-parsing without full application restart
**Plans**: 4 plans
Plans:
- [x] 01-01-PLAN.md -- Project skeleton: Cargo.toml with feature flags, Trunk config, Tailwind theme, Docker Compose
- [x] 01-02-PLAN.md -- Data parsers for all 4 DB formats, SQLite schema for Studio state
- [x] 01-03-PLAN.md -- Leptos SPA shell: resizable panels, tabs, sidebar, status bar, placeholders
- [x] 01-04-PLAN.md -- Server pipeline: REST API, file watcher, WebSocket broadcast, client signal updates

### Phase 2: Proof Dashboard
**Goal**: Users can monitor proof progress, triage sorrys by blocker type, and track productivity trends from a live mission-control dashboard
**Depends on**: Phase 1
**Requirements**: PROOF-01, PROOF-02, PROOF-03, PROOF-04, PROOF-05, PROOF-06, PROOF-07
**Success Criteria** (what must be TRUE):
  1. User sees a sorry tracking panel with current count, ready/blocked/stuck breakdown, and per-module status that updates reactively
  2. User sees streaming `lake build` output with per-file error reporting
  3. User can click any sorry to view its full attempt history (session, strategy, failure reason, difficulty recalibrations over time)
  4. User can filter sorrys by blocker classification (architectural, circular, false, mathlib-blocked) and see health grades (A-F) per module
  5. User sees burndown charts showing sorry count over time, proofs-per-session, and difficulty calibration accuracy
**Plans**: 6 plans
Plans:
- [x] 02-01-PLAN.md -- Data pipeline extension: full DB signals, tagged WebSocket protocol
- [x] 02-02-PLAN.md -- Sorry table with sorting, filtering, summary strip
- [x] 02-03-PLAN.md -- Attempt history, health grading, contagion and audit panels
- [x] 02-04-PLAN.md -- SVG burndown charts and progress sparkline
- [x] 02-05-PLAN.md -- Build terminal with ANSI rendering and streaming
- [x] 02-06-PLAN.md -- Dashboard assembly and visual verification

### Phase 3: Core Dependency Graph
**Goal**: Users can navigate the project's declaration structure through an interactive 2D dependency graph with proof-state coloring
**Depends on**: Phase 1
**Requirements**: GRAPH-01, GRAPH-02
**Success Criteria** (what must be TRUE):
  1. User sees a 2D layered DAG of all project declarations with status coloring (5 states: proved, sorry, ready, blocked, stuck)
  2. User can click any node to see its type signature, proof status, dependencies, dependents, attempt history, and blocker classification in a detail panel
  3. Graph layout renders correctly for PhysProof's 650+ declaration set with readable node labels and edge routing
**Plans**: 4 plans
Plans:
- [x] 03-01-PLAN.md -- Graph data pipeline: Rust declaration scanner, graph builder, REST endpoint
- [x] 03-02-PLAN.md -- d3-dag JS rendering engine: Sugiyama layout, shapes, colors, zoom, minimap
- [x] 03-03-PLAN.md -- Leptos graph components: JS island wrapper, search/filter, detail panel
- [x] 03-04-PLAN.md -- Live updates via WebSocket with animation and visual verification

### Phase 4: Advanced Graph Features
**Goal**: Users can explore dependencies in 3D, trace full Mathlib dependency chains, highlight critical paths to millennium targets, and visualize sorry contagion
**Depends on**: Phase 3
**Requirements**: GRAPH-03, GRAPH-04, GRAPH-05, GRAPH-06, GRAPH-07
**Success Criteria** (what must be TRUE):
  1. User can switch to a 3D force-directed graph view with zoom, rotate, and fly-through navigation
  2. Dependency graph includes imported Mathlib lemmas used in proofs, not just project-internal declarations
  3. User can highlight the critical path from any node to the Yang-Mills mass gap targets via BFS traversal
  4. User can toggle a contagion overlay that shows sorry poison propagation -- click a sorry'd def, see everything it transitively infects
  5. Graph handles 500+ nodes at 30+ fps via hierarchical clustering and WebGL rendering
**Plans**: 4 plans
Plans:
- [x] 04-01-PLAN.md -- Server-side data pipeline: Mathlib imports, BFS critical paths, contagion enrichment
- [x] 04-02-PLAN.md -- 3D force-directed rendering engine with clustering and overlay functions
- [x] 04-03-PLAN.md -- Leptos integration: 2D/3D toggle, toolbar, overlay signals, detail panel extensions
- [x] 04-04-PLAN.md -- Human verification of all Phase 4 features

### Phase 5: Lean4 Editor Core
**Goal**: Users can edit Lean4 files in an embedded editor with full LSP support -- syntax highlighting, live error diagnostics, and proof goal state display
**Depends on**: Phase 1
**Requirements**: EDIT-01, EDIT-02, EDIT-03
**Success Criteria** (what must be TRUE):
  1. User can open and edit Lean4 files in a Monaco-based editor with syntax highlighting and red squiggles on errors from the Lean4 LSP
  2. User sees proof goal state in an InfoView panel that updates as the cursor moves through a tactic proof
  3. User can navigate via go-to-definition (click to jump), hover documentation, and autocomplete suggestions from the LSP
**Plans**: 4 plans
Plans:
- [x] 05-01-PLAN.md -- Server-side LSP proxy: Lean4 process lifecycle, memory watchdog, WebSocket-to-stdio bridge
- [x] 05-02-PLAN.md -- Editor JS bundle: lean4monaco installation, Vite build config, editor-island.js interop bridge
- [x] 05-03-PLAN.md -- Leptos integration: editor components, store signals, layout wiring, cross-navigation
- [x] 05-04-PLAN.md -- Gap closure: fix open_file visibility and wire EditorLspStatus to WebSocket messages

### Phase 6: Editor Advanced Features
**Goal**: Users can discover tactics, run the statement verification protocol, and jump between Studio and VS Code seamlessly
**Depends on**: Phase 5
**Requirements**: EDIT-04, EDIT-05, EDIT-06
**Success Criteria** (what must be TRUE):
  1. User can invoke `exact?`, `apply?`, `rw?` from a UI panel and see matching tactics/lemmas with one-click insertion
  2. User can run the statement verification protocol (vacuity, circularity, type constraint, counterexample) via a guided workflow panel that reports results
  3. User can click a deep-link on any theorem/definition to open the exact file and line in VS Code
**Plans**: 4 plans
Plans:
- [x] 06-00-PLAN.md -- Wave 0: vitest installation, test configuration, three test stub files for EDIT-04/05/06
- [x] 06-01-PLAN.md -- Tactic discovery: JS bridge, store types, TacticFinder sidebar component with goal-state preview
- [x] 06-02-PLAN.md -- Statement verification: JS bridge, store types, StatementVerifier sidebar component
- [x] 06-03-PLAN.md -- VS Code deep-linking: gutter decorations, CSS, fallback tooltip, human verification

### Phase 7: AI Agent Integration
**Goal**: Users can interact with an embedded Claude agent that proves sorrys, explains theorems, decomposes subgoals, and learns from past attempts
**Depends on**: Phase 1, Phase 5
**Requirements**: AGENT-01, AGENT-02, AGENT-03, AGENT-04, AGENT-05, AGENT-06
**Success Criteria** (what must be TRUE):
  1. User can open a chat panel and interact with Claude running inside Agent OS, receiving streaming responses
  2. User can ask the agent to attempt a sorry -- agent proposes tactics, executes them against the live Lean4 LSP, and refines based on error feedback
  3. Agent receives full context for each sorry attempt: attempt history, failed strategies, dependency chain, contagion status, and blocker classification from the data layer
  4. Agent can explain theorems and proof strategies in natural language with LaTeX-rendered math, decompose complex sorrys into sub-lemmas, and maintain a strategy library that prevents re-attempting known dead ends
**Plans**: 4 plans
Plans:
- [x] 07-01-PLAN.md -- Agent SDK sidecar: Dockerfile, MCP tools, shared types, Docker Compose update
- [x] 07-02-PLAN.md -- Server-side agent proxy: Axum routes, dossier assembly, SSE-to-WS bridge, file lock
- [x] 07-03-PLAN.md -- Client-side chat UI: store signals, KaTeX JS island, AgentPanel, ChatMessage, WebSocket routing
- [x] 07-04-PLAN.md -- Entry points (editor/dashboard/chat), decomposition tree, layout wiring, human verification

### Phase 8: Physics & Experimental Data
**Goal**: Users can connect formal theorems to real physics measurements, browse literate proof narratives, and see information-theoretic metrics on declarations
**Depends on**: Phase 1, Phase 3
**Requirements**: PHYS-01, PHYS-02, PHYS-03, PHYS-04
**Success Criteria** (what must be TRUE):
  1. User sees an experimental data panel linking theorems to real measurements (PDG particle masses, CODATA constants, LHC cross-sections) with PASS/FAIL verification badges
  2. Experimental data entries include DOI/arXiv citation links and measurement uncertainty bars
  3. User can browse literate proof documents rendered from NARRATIVE blocks in Lean source with KaTeX math, embedded goal states, and citation links
  4. User sees Kolmogorov density metrics (bits-per-declaration after compression) displayed as badges on dependency graph nodes
**Plans**: 4 plans
Plans:
- [x] 08-01-PLAN.md -- Server-side data layer: parsers (experimental, narrative, density), static JSON reference data, REST endpoints, WebSocket message types
- [x] 08-02-PLAN.md -- Client-side store signals, WebSocket routing, ExperimentalPanel and NarrativeBrowser dashboard components
- [x] 08-03-PLAN.md -- Graph density overlay (color gradient + badges), graph detail panel extensions (experimental data + density sections)
- [x] 08-04-PLAN.md -- Vitest integration tests and human visual verification of all Phase 8 features

### Phase 9: Deployment & Any-Repo Support
**Goal**: Any Lean4 researcher can point Studio at their repository and get a working observatory, with PhysProof pre-loaded as the reference demonstration
**Depends on**: Phase 1, Phase 2, Phase 3
**Requirements**: INFRA-02, INFRA-05
**Success Criteria** (what must be TRUE):
  1. User can point Studio at any Lean4 git repository and it auto-discovers lakefile structure, builds the dependency graph, and surfaces sorry tracking -- even without PhysProof-specific DB files
  2. PhysProof ships as the pre-loaded reference project demonstrating all features at scale (500+ declarations, 111 sorrys, 541 proofs)
  3. Docker image builds reproducibly via multi-stage build and starts within 60 seconds on a fresh machine with cached Mathlib oleans
**Plans**: 4 plans
Plans:
- [x] 09-01-PLAN.md -- Any-repo backend: lakefile parser (TOML + Lean), generic sorry scanner, generalized graph builder, feature tier detection, project manager API
- [x] 09-02-PLAN.md -- Welcome screen + repo management: first-run wizard, recent repos, PhysProof demo clone, project state machine
- [x] 09-03-PLAN.md -- Docker production hardening: optimized Dockerfiles with BuildKit, parameterized Lean4 version, olean caching, parallel startup
- [x] 09-04-PLAN.md -- CI/CD + integration testing: GitHub Actions, cargo test + vitest, Docker build matrix, GHCR push, human verification

</details>

### 🚧 v1.1 Studio Live (In Progress)

**Milestone Goal:** Deploy PhysProof Studio as a live read-only observatory at phystudio.thisness.us -- fix WASM compilation, bake project data to static JSON, deploy to Cloudflare edge.

**Phase Numbering:**
- Integer phases (10, 11, 12, 13): Planned milestone work
- Decimal phases (10.1, 10.2): Urgent insertions (marked with INSERTED)

- [ ] **Phase 10: WASM Compilation Fix** - Resolve Leptos Send/Sync trait violations so the client compiles and renders in a browser
- [ ] **Phase 11: Observatory Mode & Data Pipeline** - Strip editor/agent features, handle WebSocket absence, bake all project data to static JSON
- [ ] **Phase 12: Build Pipeline Assembly** - End-to-end Trunk build producing a deployable dist/ with WASM, JS islands, CSS, and baked data
- [ ] **Phase 13: Cloudflare Deployment** - Worker config, DNS routing, cache/security headers, and public launch at phystudio.thisness.us

## Phase Details

### Phase 10: WASM Compilation Fix
**Goal**: The Leptos WASM client compiles for wasm32-unknown-unknown and renders in a browser
**Depends on**: Phase 9 (v1.0 complete)
**Requirements**: WASM-01, WASM-02
**Success Criteria** (what must be TRUE):
  1. `cargo build --target wasm32-unknown-unknown` completes with zero Send/Sync errors in the Leptos client crate
  2. `trunk build` produces a dist/ directory containing a WASM binary, CSS, and index.html
  3. Opening the dist/index.html in a browser renders the Leptos SPA shell (routes load, dark theme visible, no console panics)
**Plans**: 2 plans
Plans:
- [x] 10-01-PLAN.md -- Fix all 9 compilation errors (Send/Sync, ownership, recursive type, API mismatch) and wire WASM entry point + Trunk config
- [ ] 10-02-PLAN.md -- Add observatory feature flag with cfg gates on editor/agent modules, verify both builds, browser render check
**UI hint**: yes

### Phase 11: Observatory Mode & Data Pipeline
**Goal**: The Leptos client runs as a read-only observatory -- no editor, no agent, no WebSocket dependency -- fed by pre-baked static JSON from all project databases
**Depends on**: Phase 10
**Requirements**: OBS-01, OBS-02, OBS-03, OBS-04, DATA-01, DATA-02, DATA-03
**Success Criteria** (what must be TRUE):
  1. Observatory build shows only Dashboard and Graph tabs -- Editor and Agent tabs are excluded at compile time or hidden at runtime
  2. No WebSocket connection errors appear in the browser console; the UI displays a "Snapshot from [date]" indicator instead of live-update status
  3. A build script extracts sorry-db, contagion-db, audit-db, and proof-metrics-db into JSON files, plus dependency graph data for 2D and 3D views
  4. Leptos components render data from the baked JSON files -- sorry table, health grading, burndown charts, dependency graphs all display real PhysProof data
  5. The observatory layout renders responsively on mobile and tablet viewports (no horizontal overflow, touch-navigable)
**Plans**: TBD
**UI hint**: yes

### Phase 12: Build Pipeline Assembly
**Goal**: A single build command produces a complete, optimized dist/ directory ready for static hosting -- WASM, JS islands (excluding editor), CSS, baked JSON, and correct index.html
**Depends on**: Phase 11
**Requirements**: (no direct requirement mapping -- this phase assembles outputs of Phases 10-11 into a deployable artifact)
**Success Criteria** (what must be TRUE):
  1. A single build script (or Makefile target) runs data baking, Trunk WASM compilation, esbuild JS island bundling, and asset assembly without manual steps
  2. The dist/ directory excludes editor-island.bundle.js (13.8 MB) and agent-island code -- total initial load is under 2 MB uncompressed
  3. Opening dist/index.html via a local static file server renders the full observatory with real PhysProof data (sorry table populated, graphs rendering, charts visible)
**Plans**: TBD

### Phase 13: Cloudflare Deployment
**Goal**: PhysProof Studio observatory is publicly accessible at phystudio.thisness.us with proper caching, security headers, and SPA routing
**Depends on**: Phase 12
**Requirements**: DEPLOY-01, DEPLOY-02, DEPLOY-03, DEPLOY-04
**Success Criteria** (what must be TRUE):
  1. phystudio.thisness.us loads the observatory SPA over HTTPS -- sorry table, dependency graphs, health grading, and charts all render with real PhysProof data
  2. Direct URL access to any route (e.g., phystudio.thisness.us/graph) returns the SPA, not a 404 -- SPA fallback routing works
  3. Fingerprinted assets (WASM, JS, CSS) return Cache-Control: immutable; index.html returns no-cache
  4. Response headers include CSP, HSTS, and X-Frame-Options security headers
  5. The Worker uses a distinct name (physproof-studio) that does not collide with the existing physproof-dash dashboard Worker
**Plans**: TBD

## Progress

**Execution Order:**
Phases execute in strict sequential order: 10 -> 11 -> 12 -> 13
No parallelization possible -- each phase's output is the next phase's input.

| Phase | Milestone | Plans Complete | Status | Completed |
|-------|-----------|----------------|--------|-----------|
| 1. Foundation & Data Layer | v1.0 | 4/4 | Complete | 2026-04-11 |
| 2. Proof Dashboard | v1.0 | 6/6 | Complete | 2026-04-11 |
| 3. Core Dependency Graph | v1.0 | 4/4 | Complete | 2026-04-11 |
| 4. Advanced Graph Features | v1.0 | 4/4 | Complete | 2026-04-11 |
| 5. Lean4 Editor Core | v1.0 | 4/4 | Complete | 2026-04-11 |
| 6. Editor Advanced Features | v1.0 | 4/4 | Complete | 2026-04-11 |
| 7. AI Agent Integration | v1.0 | 4/4 | Complete | 2026-04-11 |
| 8. Physics & Experimental Data | v1.0 | 4/4 | Complete | 2026-04-11 |
| 9. Deployment & Any-Repo Support | v1.0 | 4/4 | Complete | 2026-04-11 |
| 10. WASM Compilation Fix | v1.1 | 1/2 | In Progress|  |
| 11. Observatory Mode & Data Pipeline | v1.1 | 0/0 | Not started | - |
| 12. Build Pipeline Assembly | v1.1 | 0/0 | Not started | - |
| 13. Cloudflare Deployment | v1.1 | 0/0 | Not started | - |
