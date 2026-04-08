# Phase 1: Foundation & Data Layer - Context

**Gathered:** 2026-04-07
**Status:** Ready for planning

<domain>
## Phase Boundary

Docker Compose scaffold with Axum server serving a Leptos CSR SPA, native Lean4 process, and Agent OS sidecar. Dark observatory theme. Parsers for all 4 PhysProof DB formats (.sorry-db, .contagion-db, .audit-db, .proof-metrics-db). Real-time file-change detection with incremental re-parsing. This phase delivers the skeleton that all subsequent phases fill in.

</domain>

<decisions>
## Implementation Decisions

### Workspace Layout
- **D-01:** IDE-style resizable panels: sidebar (nav/file tree) + main area (graph/editor content) + bottom panel (terminal/agent chat) + right panel (details/infoview)
- **D-02:** Landing view is a split: dependency graph on one side, metrics panel on the other — both visible simultaneously on first load
- **D-03:** Preset layouts as starting points ("Graph Focus", "Editor Focus", "Overview"), then drag dividers to customize. Panel positions remembered across sessions.

### Navigation Model
- **D-04:** Tabbed workspace — tabs across the top of the main panel to switch between dashboard/graph/editor/agent views. Sidebar stays fixed.
- **D-05:** Single-page app state — no URL routing. All state in memory. Simpler architecture, no deep-linking needed for v1.

### Data Refresh
- **D-06:** Real-time file watching (<1s latency). File system watcher triggers immediate re-parse and UI update. Observatory should feel alive.
- **D-07:** Auto-regenerate DB files when .lean files change. Studio triggers DB regeneration (sorry-db, contagion-db, etc.) rather than requiring the user to run make targets separately. Fully self-contained.

### Theme & Aesthetic
- **D-08:** Deep space color palette: very dark backgrounds (#0a0a0f range), neon accents (cyan, magenta, green). NASA/SpaceX mission control aesthetic — dense data, status boards, live telemetry feel.
- **D-09:** Status colors use PhysProof's existing 5-state scheme: green=proved, blue=ready, red=blocked, yellow=stuck, gray=sorry. Familiar to existing PhysProof users.

### Docker Topology
- **D-10:** All 3 services (Axum, Lean4, Agent OS) mount the same host directory as a shared volume. Any service can read/write .lean files and DB files.
- **D-11:** Single docker-compose.yml with environment variables for dev/prod differences. No compose override files.
- **D-12:** Docker Compose is the default even for local development — `docker compose up` is the canonical way to run Studio in all environments.

### Data Persistence
- **D-13:** Dual storage: JSON files for PhysProof-compatible data (reads existing .sorry-db etc.), SQLite (.physproof-studio.db) for Studio-specific state (preferences, cached graphs, session history).
- **D-14:** SQLite database lives in the project directory alongside the Lean project. Tracked in git (preferences and session history travel with the repo).
- **D-15:** Import existing PhysProof session journals (JOURNAL/*.md) as historical data to populate metrics and attempt timelines.
- **D-16:** DB generation scripts (sorry scanner, contagion analysis, etc.) will be rewritten in Rust as native crates — no Python/Make dependency. This is a significant investment but eliminates the Python runtime dependency from the Docker image.

### Repo Structure
- **D-17:** Single Rust crate with feature flags for server/client code separation. Simplest boundary management. Workspace can be split later if needed.
- **D-18:** JS dependencies (Monaco, 3d-force-graph) — Claude's discretion on management strategy (npm workspace, CDN, or vendored).

### Dev Workflow
- **D-19:** Trunk for building the Leptos CSR SPA. File watching, WASM rebuild, hot reload.
- **D-20:** Docker always — even during development. `docker compose up` starts everything. Lean4 service is always available.

### Claude's Discretion
- Exact panel dimensions and default split ratios
- Trunk configuration details
- File watcher implementation (inotify vs polling fallback)
- CSS approach (Tailwind, custom, or utility classes)
- Health check configuration for Docker services
- JS dependency management strategy (npm workspace vs CDN vs vendored)

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Architecture & Stack
- `.planning/research/STACK.md` — Technology recommendations: Leptos 0.8, Axum, lean4monaco, 3d-force-graph, d3-dag, rusqlite
- `.planning/research/ARCHITECTURE.md` — Component boundaries, data flow, 5-layer architecture, build order
- `.planning/research/PITFALLS.md` — 14 domain pitfalls including Monaco bundle size, Lean4 memory leaks, WASM limits

### Data Formats
- `.sorry-db` — JSON with stats object + per-sorry entries (attempt history, difficulty, strategies)
- `.contagion-db` — JSON with sorry_definitions count + downstream_poisoned graph
- `.audit-db` — JSON with total_findings, severity breakdown
- `.proof-metrics-db` — JSON array of timestamped session metrics

### Existing Dashboard (reference patterns)
- `dashboard/src/` — Existing Cloudflare Workers SPA (12K lines). Different stack but same data formats. Reference for data parsing logic.
- `dashboard/esbuild.config.mjs` — Current JS build configuration (reference, not reuse)

### Project Research
- `.planning/research/SUMMARY.md` — Synthesized research findings, architecture pivot rationale, phase ordering

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- PhysProof's 4 DB file formats are well-structured JSON with consistent schema. Parser crate can mirror these directly as Rust structs.
- `Makefile` has 60+ targets including `make sorry`, `make contagion`, `make audit`, `make metrics` — reference for what the Rust reimplementation needs to cover.
- `scripts/generate-guards.py`, `scripts/sorry-scanner.py`, `scripts/contagion-scanner.py` — Python implementations to port to Rust.

### Established Patterns
- DB files use a consistent pattern: `{ "generated": timestamp, "stats": {...}, "entries": [...] }` — Rust structs can use serde with this schema.
- Session journals in `JOURNAL/*.md` follow a structured markdown format (3 acts + reference appendix) — parseable for historical data import.

### Integration Points
- Studio reads from the same directory that `lake build` writes to. The shared Docker volume means Lean4 compilation artifacts and DB files are immediately visible.
- `.sorry-db` entries reference Lean file paths — these must resolve correctly within the Docker volume mount.

</code_context>

<specifics>
## Specific Ideas

- NASA/SpaceX mission control aesthetic — "dense data, status boards, live telemetry." Think rows of monitors showing different subsystem statuses, but for theorem proving.
- The split landing view (graph + metrics) should feel like walking into mission control and immediately seeing the state of the mission.
- "Feels alive" — real-time updates are a core part of the observatory experience, not a nice-to-have.

</specifics>

<deferred>
## Deferred Ideas

None — discussion stayed within phase scope

</deferred>

---

*Phase: 01-foundation-data-layer*
*Context gathered: 2026-04-07*
