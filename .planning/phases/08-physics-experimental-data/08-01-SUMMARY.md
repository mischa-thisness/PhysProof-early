---
phase: 08-physics-experimental-data
plan: 01
subsystem: data
tags: [rust, flate2, gzip, kolmogorov, experimental-data, narrative, parser, axum, websocket, leptos]

requires:
  - phase: 01-foundation-data-layer
    provides: "data/mod.rs parser pattern, api.rs REST endpoints, ws_client.rs WsMessage enum, store.rs signal wrappers"
provides:
  - "ExperimentalData parser for @experiment blocks with PASS/FAIL verification"
  - "NarrativeDocument parser for NARRATIVE/REFERENCES blocks"
  - "DensityMetrics via gzip compression (Kolmogorov density approximation)"
  - "Static PDG 2024 and CODATA 2018 JSON reference data"
  - "Three REST endpoints: /api/experimental, /api/narratives, /api/density"
  - "Three WsMessage variants for real-time Phase 8 data push"
  - "GraphNode enrichment fields: density_bpl, experimental_entries"
  - "Three Leptos signal wrappers for client-side Phase 8 state"
affects: [08-02, 08-03, 08-04]

tech-stack:
  added: [flate2]
  patterns: ["cfg(feature = server) gating for server-only parser modules", "nesting-depth-aware Lean4 block comment extraction"]

key-files:
  created:
    - "dashboard/.planning/physproof-studio/src/data/experimental_data.rs"
    - "dashboard/.planning/physproof-studio/src/data/narrative.rs"
    - "dashboard/.planning/physproof-studio/src/data/kolmogorov_density.rs"
    - "dashboard/.planning/physproof-studio/data/experimental/pdg_2024.json"
    - "dashboard/.planning/physproof-studio/data/experimental/codata_2018.json"
  modified:
    - "dashboard/.planning/physproof-studio/Cargo.toml"
    - "dashboard/.planning/physproof-studio/src/data/mod.rs"
    - "dashboard/.planning/physproof-studio/src/server/api.rs"
    - "dashboard/.planning/physproof-studio/src/server/ws.rs"
    - "dashboard/.planning/physproof-studio/src/server/graph_builder.rs"
    - "dashboard/.planning/physproof-studio/src/client/ws_client.rs"
    - "dashboard/.planning/physproof-studio/src/client/store.rs"
    - "dashboard/.planning/physproof-studio/src/data/graph_data.rs"

key-decisions:
  - "Used #[cfg(feature = server)] instead of #[cfg(not(target_arch = wasm32))] to gate parser functions -- server-only deps (glob, flate2) unavailable in client-only builds"
  - "Parser functions use nesting-depth tracking for Lean4 block comments per RESEARCH.md Pitfall 1"
  - "Experimental data values parsed as f64 display values per RESEARCH.md Pitfall 2"

patterns-established:
  - "Phase 8 parser pattern: glob scan, extract block, parse entries, return Result<T, DataError>"
  - "cfg(feature = server) for modules using server-only optional deps"

requirements-completed: [PHYS-01, PHYS-02, PHYS-03, PHYS-04]

duration: 22min
completed: 2026-04-11
---

# Phase 8 Plan 01: Server-Side Data Layer Summary

**Three parser modules (experimental data, narratives, Kolmogorov density) with flate2 gzip, static PDG/CODATA JSON, REST endpoints, WS message types, and graph node enrichment**

## Performance

- **Duration:** 22 min
- **Started:** 2026-04-11T02:44:16Z
- **Completed:** 2026-04-11T03:06:00Z
- **Tasks:** 2
- **Files modified:** 13

## Accomplishments
- Built three parser modules extracting structured data from Lean4 source: @experiment blocks (PASS/FAIL measurements), NARRATIVE/REFERENCES blocks (literate proof documents), and Kolmogorov density via gzip compression
- Created static PDG 2024 (6 particle entries) and CODATA 2018 (6 constant entries) JSON reference files
- Extended the full server-to-client data pipeline: ProjectData fields, REST endpoints, WS message types, Leptos signal wrappers, and graph node enrichment fields

## Task Commits

Each task was committed atomically:

1. **Task 1: Data type definitions, parser modules, and static JSON reference files** - `9b046fda` (feat)
2. **Task 2: REST API endpoints and WebSocket message types** - `b431050a` (feat)

## Files Created/Modified
- `src/data/experimental_data.rs` - ExperimentEntry/ExperimentalData structs, parse_experimental_data() with nesting-aware @experiment block extraction
- `src/data/narrative.rs` - NarrativeDocument/PaperReference structs, parse_narratives() with NARRATIVE and REFERENCES block extraction
- `src/data/kolmogorov_density.rs` - FileDensity/DensityMetrics structs, compute_density_metrics() using flate2 gzip with 1MB DoS cap
- `data/experimental/pdg_2024.json` - Static PDG 2024 reference data (W/Z/Higgs/top quark masses, Weinberg angle, alpha_s)
- `data/experimental/codata_2018.json` - Static CODATA 2018 reference data (fine-structure constant, Planck, speed of light, Boltzmann, electron/proton masses)
- `Cargo.toml` - Added flate2 1.1 as optional server dependency
- `src/data/mod.rs` - Registered three new parser modules
- `src/server/api.rs` - Extended ProjectData, added 3 REST endpoints, updated load_project_data
- `src/server/ws.rs` - Added 3 WsMessage variants, 3 broadcast functions, Phase 8 broadcast on .lean file changes
- `src/server/graph_builder.rs` - Added density_bpl and experimental_entries to all GraphNode construction
- `src/client/ws_client.rs` - Added 3 WsMessage variants, signal wiring, updated apply_data_update
- `src/client/store.rs` - Added ExperimentalDataSignal, NarrativeDocumentsSignal, DensityMetricsSignal
- `src/data/graph_data.rs` - Extended GraphNode with density_bpl and experimental_entries fields

## Decisions Made
- Used `#[cfg(feature = "server")]` instead of `#[cfg(not(target_arch = "wasm32"))]` for parser function gating. The server-only optional dependencies (glob, flate2) are unavailable during `cargo check --features client` on native targets, so target_arch gating is insufficient.
- Parser functions use nesting-depth tracking for Lean4 block comments per RESEARCH.md Pitfall 1 -- handles `/- outer /- inner -/ still outer -/` correctly.
- Experimental data values parsed as f64 display values per RESEARCH.md Pitfall 2 -- formal verification uses exact rationals in Lean, but the dashboard shows human-readable decimals.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] Changed cfg gate from target_arch to feature flag**
- **Found during:** Task 2 (client compilation)
- **Issue:** `#[cfg(not(target_arch = "wasm32"))]` does not prevent compilation on native targets with `--features client`. Server-only deps (glob, flate2) are unavailable.
- **Fix:** Changed to `#[cfg(feature = "server")]` on parse_experimental_data, parse_narratives, compute_file_density, compute_density_metrics
- **Files modified:** experimental_data.rs, narrative.rs, kolmogorov_density.rs
- **Verification:** `cargo check --features client` passes (only pre-existing errors in other components)
- **Committed in:** b431050a (Task 2 commit)

---

**Total deviations:** 1 auto-fixed (1 blocking)
**Impact on plan:** Essential fix for cross-feature compilation. No scope creep.

## Issues Encountered
- Pre-existing client compilation errors (9 errors in search_bar.rs, tactic_finder.rs, chat_input.rs, decomposition.rs) are unrelated to Phase 8 changes. These are in Phase 3/6/7 components and do not affect the Phase 8 data layer.

## User Setup Required
None - no external service configuration required.

## Next Phase Readiness
- All three parser modules are ready for Plan 02 (client-side Experimental Data panel and Narrative Browser components)
- REST endpoints and WS message types are ready for Plan 03 (graph density overlay in graph-island.js)
- GraphNode density_bpl and experimental_entries fields are ready for Plan 04 (graph detail panel extensions)
- Static PDG/CODATA JSON files are available for comparison rendering in Plan 02

---
*Phase: 08-physics-experimental-data*
*Completed: 2026-04-11*
