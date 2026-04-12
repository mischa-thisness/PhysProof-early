# Requirements: PhysProof Studio

**Defined:** 2026-04-07
**Core Value:** Physics researchers can see every theorem's full story -- dependencies, attempts, blockers, experimental data, AI activity -- in a single live observatory, then act on it with an embedded editor and AI agent.

## v1 Requirements

Requirements for initial release. Each maps to roadmap phases.

### Editor & LSP

- [ ] **EDIT-01**: User can edit Lean4 files in a Monaco-based editor with syntax highlighting and error squiggles via Lean4 LSP
- [ ] **EDIT-02**: User sees proof goal state in an embedded InfoView panel that updates as cursor moves
- [ ] **EDIT-03**: User can navigate via go-to-definition, hover documentation, and autocomplete from LSP
- [ ] **EDIT-04**: User can search for tactics and lemmas via `exact?`, `apply?`, `rw?` invocations surfaced in the UI
- [ ] **EDIT-05**: User can run the statement verification protocol (vacuity check, circularity check, type constraint check, counterexample search) via a guided workflow panel
- [ ] **EDIT-06**: User can deep-link from any theorem/definition in Studio to the exact file and line in VS Code

### Dependency Graph

- [ ] **GRAPH-01**: User sees a 2D layered DAG of all project declarations with status coloring (5 states: proved, sorry, ready, blocked, stuck)
- [ ] **GRAPH-02**: User can click any node to inspect its details: type signature, proof status, dependencies, dependents, attempt history, blocker classification
- [ ] **GRAPH-03**: User can switch to a 3D force-directed graph view for exploration and discovery, with zoom, rotate, and fly-through navigation
- [ ] **GRAPH-04**: Dependency graph includes full Mathlib dependency chaining -- not just project-internal declarations but imported Mathlib lemmas used in proofs
- [ ] **GRAPH-05**: User can highlight the critical path from any node to the millennium prize targets (Yang-Mills mass gap)
- [ ] **GRAPH-06**: User can toggle a contagion overlay showing sorry poison propagation -- click a sorry'd def, see everything it transitively infects
- [ ] **GRAPH-07**: Graph handles 500+ nodes at 30+ fps via hierarchical clustering and WebGL rendering

### Proof Management

- [ ] **PROOF-01**: User sees a sorry tracking dashboard with current sorry count, ready/blocked/stuck breakdown, and per-module status
- [ ] **PROOF-02**: User sees build status and streaming error output from `lake build`
- [ ] **PROOF-03**: User can view per-sorry attempt history: which session, which strategy, why it failed, difficulty recalibrations over time
- [ ] **PROOF-04**: User can view and filter by blocker classification: architectural, circular, false statement, mathlib-blocked
- [x] **PROOF-05**: User sees proof burndown charts showing sorry count over time, proofs-per-session, and difficulty calibration accuracy
- [ ] **PROOF-06**: User sees health grading (A-F) per module with composite score from sorry count, contagion depth, audit findings, and experimental validation
- [ ] **PROOF-07**: User sees difficulty calibration history per sorry -- how ratings changed across sessions as understanding improved

### AI Agent

- [ ] **AGENT-01**: Claude runs as an embedded agent inside Agent OS, accessible via a chat-style UI panel in Studio
- [ ] **AGENT-02**: Agent can attempt to prove sorrys by proposing tactics, executing them against the live Lean4 LSP, and refining based on error feedback (structured feedback loop)
- [ ] **AGENT-03**: Agent receives full project context: attempt history from .sorry-db, failed strategies, dependency chain, contagion status, and blocker classification for the target sorry
- [ ] **AGENT-04**: Agent can explain theorems and proof strategies in natural language with LaTeX-rendered math
- [ ] **AGENT-05**: Agent supports subgoal decomposition: break a complex sorry into smaller sub-lemmas and track progress on each
- [ ] **AGENT-06**: Agent maintains a strategy library -- records what was tried, what failed, and why, preventing re-attempts of known dead ends

### Physics & Experimental Data

- [x] **PHYS-01**: User sees an experimental data panel linking theorems to real physics measurements (PDG particle masses, CODATA constants, LHC cross-sections) with PASS/FAIL verification badges
- [x] **PHYS-02**: Experimental data includes citation/source tracking (DOI, arXiv links) and measurement uncertainty bars
- [x] **PHYS-03**: User can browse literate proof documents rendered from NARRATIVE blocks in Lean source, with KaTeX math, embedded goal states, and citation links
- [x] **PHYS-04**: User sees Kolmogorov density metrics (bits-per-declaration after compression) displayed as badges on graph nodes

### Infrastructure

- [ ] **INFRA-01**: Single-command Docker setup: `docker compose up` starts Axum server, Lean4 LSP process, and Agent OS sidecar
- [ ] **INFRA-02**: Support any Lean4 git repository: user points Studio at a repo, it auto-discovers lakefile structure, builds dependency graph, and surfaces sorry tracking
- [ ] **INFRA-03**: Dark observatory theme with data-rich mission-control layout: live-updating panels, graphs, status indicators
- [ ] **INFRA-04**: Reactive data pipeline: changes to .lean files trigger incremental re-parsing of sorry-db, contagion-db, and dependency graph without full rebuild
- [ ] **INFRA-05**: Ships with PhysProof as the pre-loaded reference project demonstrating all features at scale (500+ declarations, 111 sorrys, 541 proofs)

## v1.1 Requirements

Requirements for observatory deployment at phystudio.thisness.us.

### WASM Compilation

- [ ] **WASM-01**: Leptos client compiles to WASM without Send/Sync errors
- [ ] **WASM-02**: Trunk produces a working dist/ with WASM binary, CSS, and index.html

### Observatory Mode

- [ ] **OBS-01**: Observatory build excludes Editor and Agent tabs (Dashboard + Graph only)
- [ ] **OBS-02**: Client handles WebSocket absence gracefully (no connection errors in console)
- [ ] **OBS-03**: Loading states shown while WASM initializes and data loads
- [ ] **OBS-04**: Observatory renders responsively on mobile and tablet

### Data Pipeline

- [ ] **DATA-01**: Build script bakes sorry-db, contagion-db, audit-db, proof-metrics-db to JSON
- [ ] **DATA-02**: Build script bakes dependency graph data for 2D and 3D views
- [ ] **DATA-03**: Leptos components read from baked JSON instead of API endpoints

### Deployment

- [ ] **DEPLOY-01**: Cloudflare Worker serves observatory as static SPA with correct routing
- [ ] **DEPLOY-02**: phystudio.thisness.us resolves to the Worker via DNS CNAME
- [ ] **DEPLOY-03**: Cache headers configured (immutable for fingerprinted assets, no-cache for index.html)
- [ ] **DEPLOY-04**: Security headers configured (CSP, HSTS, X-Frame-Options)

## v2 Requirements

Deferred to future release. Tracked but not in current roadmap.

### Collaboration

- **COLLAB-01**: Export proof session snapshots for sharing via git
- **COLLAB-02**: RSS/Atom feed of proof activity for external tooling
- **COLLAB-03**: Embeddable dependency graph widget for external documentation sites

### Advanced Visualization

- **VIZ-01**: Time-lapse animation of proof progress over sessions
- **VIZ-02**: Diff view showing dependency graph changes between commits
- **VIZ-03**: Dimensional consistency visualization using PhysLib SI units

### Agent Enhancements

- **AGENT-07**: Multi-agent orchestration (parallel proof attempts on independent sorrys)
- **AGENT-08**: Agent-generated session reports with strategy recommendations for next session
- **AGENT-09**: Integration with DeepSeek-Prover-V2 or other open-weight proof models

### Platform

- **PLAT-01**: Plugin/extension system for custom metrics and visualizations
- **PLAT-02**: Desktop app distribution (via Dioxus or Tauri if demand exists)

## Out of Scope

Explicitly excluded. Documented to prevent scope creep.

| Feature | Reason |
|---------|--------|
| Multi-user real-time collaboration | Massive complexity (CRDTs, presence). Physics proof work is deep individual work. Share via git. |
| Running Lean4 in browser WASM | Lean4 needs 4-14GB RAM for Mathlib. Server-side native process is the only viable path. |
| Replacing VS Code | VS Code has 10+ years of polish. Studio complements it -- observatory + AI, not a full IDE replacement. |
| General-purpose project management (Kanban, sprints) | Proof management is fundamentally different. Sorry burndown != sprint burndown. Use proof-native abstractions. |
| Automated proof generation without human review | PhysProof principle: NEVER fake a proof. AI suggests, human verifies. All attempts logged. |
| SaaS / multi-tenant hosting | Security risk (exposing Lean4 process), billing complexity. Self-hosted via Docker. |
| Full Mathlib browser | 120K+ declarations is a separate project. Link to doc-gen4/Mathlib docs instead. Show only imported declarations. |
| Mobile-native app | Proof work needs large screen + keyboard. Responsive web degrades gracefully for read-only status. |
| Lean4 kernel reimplementation | Lean4's kernel is trusted (Lean4Lean). Use it via LSP. |

## Traceability

Which phases cover which requirements. Updated during roadmap creation.

### v1.0 Requirements

| Requirement | Phase | Status |
|-------------|-------|--------|
| EDIT-01 | Phase 5 | Pending |
| EDIT-02 | Phase 5 | Pending |
| EDIT-03 | Phase 5 | Pending |
| EDIT-04 | Phase 6 | Pending |
| EDIT-05 | Phase 6 | Pending |
| EDIT-06 | Phase 6 | Pending |
| GRAPH-01 | Phase 3 | Pending |
| GRAPH-02 | Phase 3 | Pending |
| GRAPH-03 | Phase 4 | Pending |
| GRAPH-04 | Phase 4 | Pending |
| GRAPH-05 | Phase 4 | Pending |
| GRAPH-06 | Phase 4 | Pending |
| GRAPH-07 | Phase 4 | Pending |
| PROOF-01 | Phase 2 | Pending |
| PROOF-02 | Phase 2 | Pending |
| PROOF-03 | Phase 2 | Pending |
| PROOF-04 | Phase 2 | Pending |
| PROOF-05 | Phase 2 | Complete |
| PROOF-06 | Phase 2 | Pending |
| PROOF-07 | Phase 2 | Pending |
| AGENT-01 | Phase 7 | Pending |
| AGENT-02 | Phase 7 | Pending |
| AGENT-03 | Phase 7 | Pending |
| AGENT-04 | Phase 7 | Pending |
| AGENT-05 | Phase 7 | Pending |
| AGENT-06 | Phase 7 | Pending |
| PHYS-01 | Phase 8 | Complete |
| PHYS-02 | Phase 8 | Complete |
| PHYS-03 | Phase 8 | Complete |
| PHYS-04 | Phase 8 | Complete |
| INFRA-01 | Phase 1 | Pending |
| INFRA-02 | Phase 9 | Pending |
| INFRA-03 | Phase 1 | Pending |
| INFRA-04 | Phase 1 | Pending |
| INFRA-05 | Phase 9 | Pending |

### v1.1 Requirements

| Requirement | Phase | Status |
|-------------|-------|--------|
| WASM-01 | Phase 10 | Pending |
| WASM-02 | Phase 10 | Pending |
| OBS-01 | Phase 11 | Pending |
| OBS-02 | Phase 11 | Pending |
| OBS-03 | Phase 11 | Pending |
| OBS-04 | Phase 11 | Pending |
| DATA-01 | Phase 11 | Pending |
| DATA-02 | Phase 11 | Pending |
| DATA-03 | Phase 11 | Pending |
| DEPLOY-01 | Phase 13 | Pending |
| DEPLOY-02 | Phase 13 | Pending |
| DEPLOY-03 | Phase 13 | Pending |
| DEPLOY-04 | Phase 13 | Pending |

**Coverage:**
- v1 requirements: 35 total, mapped to Phases 1-9
- v1.1 requirements: 13 total, mapped to Phases 10-13
- Unmapped: 0

---
*Requirements defined: 2026-04-07*
*Last updated: 2026-04-11 after v1.1 roadmap creation*
