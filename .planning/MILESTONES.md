# Milestones

## v1.0 PhysProof Studio (Shipped: 2026-04-11)

**Phases completed:** 9 phases, 38 plans, 63 tasks

**Key accomplishments:**

- Feature-flagged Rust/Leptos project skeleton with Axum server, Trunk/Tailwind 4 build pipeline, deep space observatory theme, and 3-service Docker Compose
- Rust typed parsers for all 4 PhysProof DB formats + SQLite Studio persistence + session journal markdown parser, with 20 passing tests against real project data
- IDE-style resizable panel layout with tabbed workspace, drag dividers, reactive store, dark observatory theme, and placeholder pages displaying live sorry/contagion stats
- Axum REST API with file watcher (notify 8.2, 200ms debounce), WebSocket broadcast, and browser client with auto-reconnect updating Leptos signals -- complete filesystem-to-UI reactive pipeline
- Tagged WsMessage protocol with full DB signals (SorryDb, ContagionDb, AuditDb, ProofMetrics) for Leptos dashboard components
- Sortable/filterable sorry table with 4 stat cards, filter chip bar, and Dashboard root component replacing DashboardPlaceholder
- Right panel detail views (SorryDetail with attempt timeline + dead-end badges, ContagionDetail, AuditDetail) and A-F module health grading with 40/25/20/15 weighted scoring
- Three SVG chart components (burndown, proofs-per-session, calibration) with deep space color palette and a progress sparkline with hover crosshair/tooltip, all pure Leptos SVG with no JS dependencies
- Server-side lake build execution streaming via WebSocket with ANSI terminal rendering in the bottom panel, clickable error locations, and build status badge
- Full UI-SPEC dashboard layout assembled: summary strip, filter chips, two-column (sorry table 60% + health/contagion/audit 40%), sparkline, and chart grid -- with responsive collapse and right panel detail wiring
- d3-dag Sugiyama graph renderer with coordGreedy layout, 4 node shapes, 5 status colors with dual encoding, minimap, progressive disclosure, and 8 wasm-bindgen interop functions bundled to 154KB
- Leptos graph tab with JS island d3-dag wrapper, search bar with 150ms debounce and 3 filter chip groups, node detail panel with 6 sections and click-through navigation, CSS visibility toggle for tab persistence
- WebSocket-driven live graph updates with 3-path incremental rendering: status-only pulse animation (500ms), structural re-layout (400ms), and initial full render -- completing the "alive graph" experience per D-18/D-19
- Extended graph_data.rs and graph_builder.rs with Mathlib import scanner, BFS critical paths to mass gap targets, and full transitive contagion chain resolution
- 3D force-directed graph engine with shape-encoded nodes, orbit/fly-through camera, Mathlib/critical-path/contagion overlays, hierarchical clustering, and dual esbuild pipeline producing 2D (163KB) and 3D (1313KB) bundles
- Phase 4 signals in store, 3D island Leptos wrapper with 12 wasm-bindgen bridges, toolbar with 2D/3D + Mathlib + Critical Path toggles, keyboard shortcuts, and detail panel with Critical Path hops, Contagion source, and Mathlib Dependencies sections
- Axum WebSocket-to-stdio LSP proxy with Lean4 process lifecycle management, 8GB memory watchdog, and bidirectional URI transformation
- lean4monaco editor bridge with 7 interop functions, deep space theme, auto-save/cursor debounce, and Vite IIFE bundle (13.8MB)
- Leptos editor UI with wasm-bindgen lean4monaco bridge, InfoView panel, file tree sidebar, tab bar with modified indicators, LSP status banner, and cross-navigation signals
- Public open_file wasm-bindgen extern fixing 3 E0603 errors, plus LspRestarting/LspConnected WebSocket signal pipeline connecting server LSP watchdog events to client UI
- Tactic discovery (exact?, apply?, rw?) with JS bridge, Leptos TacticFinder sidebar component, and goal-state preview via temporary-apply-capture-undo
- Statement verification protocol as guided sidebar workflow: 4-check parallel scorecard (vacuity, circularity, type constraint, counterexample) with LSP-based checks, cursor-based target selection, and file content restoration
- Agent SDK sidecar with 5 MCP tools (dossier, tactic, edit, diagnostics, record-attempt), REST+SSE API, shared Rust types, and Docker Compose integration
- Axum agent proxy with 8 REST endpoints, SSE-to-WS bridge with 50ms batching, sorry dossier assembly, and file-level lock mutex
- Agent chat panel with KaTeX math rendering, streaming message display, retry controls, and WebSocket message routing for 6 agent event types
- Three parser modules (experimental data, narratives, Kolmogorov density) with flate2 gzip, static PDG/CODATA JSON, REST endpoints, WS message types, and graph node enrichment
- ExperimentalPanel with PASS/FAIL badges, DOI/arXiv links, and uncertainty bars plus NarrativeBrowser with two-pane KaTeX rendering via narrative-island.js
- Density color gradient on graph nodes with toolbar toggle/keyboard shortcut, numeric badges, legend, and per-node experimental data + density metrics in the graph detail panel
- 90 vitest tests covering experimental badges, DOI/arXiv links, narrative XSS prevention, KaTeX math parsing, and density color scale contract validation
- Lakefile parser (TOML + Lean), generic sorry scanner, generalized import classifier, project manager API, and 4-tier feature detection for any Lean4 repository
- ProjectState signal
- BuildKit-optimized Dockerfiles with cargo cache mounts, parameterized Lean4 version, olean cache validation entrypoint, and parallel-startup docker-compose with demo-repo volume
- GitHub Actions CI/CD with test matrix (cargo test + vitest + Docker build) and 23 integration tests validating full any-repo discovery pipeline

---
