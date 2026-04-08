---
phase: 03-core-dependency-graph
plan: 01
subsystem: api
tags: [rust, axum, regex, dependency-graph, lean4-scanner, sorry-db]

# Dependency graph
requires:
  - phase: 01-foundation-data-layer
    provides: "SorryDb, ContagionDb parsers, AppState, api_router pattern, ProjectData"
provides:
  - "DependencyGraph, GraphNode, GraphEdge data model (shared server+client)"
  - "scan_declarations: regex-based Lean4 declaration extractor (7 kinds)"
  - "scan_imports: PhysProof-internal import extractor"
  - "derive_proof_status: sorry-db 3-state to UI 5-state mapping"
  - "build_dependency_graph: filesystem scanner with sorry-db/contagion-db merge"
  - "GET /api/graph endpoint with T-03-02 DoS cap at 5000 nodes"
affects: [03-02, 03-03, 03-04, 05-lean4-editor]

# Tech tracking
tech-stack:
  added: [regex (already in Cargo.toml), glob (already in Cargo.toml)]
  patterns: [server-gated filesystem code via cfg(not(target_arch=wasm32)), path traversal protection via canonicalize+starts_with]

key-files:
  created:
    - dashboard/.planning/physproof-studio/src/data/graph_data.rs
    - dashboard/.planning/physproof-studio/src/server/graph_builder.rs
  modified:
    - dashboard/.planning/physproof-studio/src/data/mod.rs
    - dashboard/.planning/physproof-studio/src/server/mod.rs
    - dashboard/.planning/physproof-studio/src/server/api.rs

key-decisions:
  - "File-level import edges as structural backbone per RESEARCH.md Open Question 3; declaration-level edges deferred to Phase 4 GRAPH-04"
  - "Declarations not in sorry-db default to proved status (no sorry means proved)"
  - "Contagion-poisoned declarations get contagion-poisoned tag for UI differentiation"

patterns-established:
  - "Graph data model shared between server and client (no cfg gate on graph_data.rs)"
  - "Server-only code gated with #[cfg(not(target_arch = 'wasm32'))]"
  - "Path traversal protection: canonicalize + starts_with check on all file paths"
---

## Summary

Built the server-side data pipeline for the dependency graph. Created `graph_data.rs` with shared `DependencyGraph`, `GraphNode`, and `GraphEdge` structs (used by both server and client). Created `graph_builder.rs` (388 lines) with regex-based Lean4 declaration scanner extracting 7 declaration kinds (theorem, def, lemma, instance, axiom, structure, opaque), import scanner filtering to PhysProof-internal imports, 5-state proof status derivation from sorry-db's 3 states, and a filesystem graph builder that merges sorry-db + contagion-db data. Added GET `/api/graph` endpoint with DoS cap at 5000 nodes and path traversal protection.

## Self-Check: PASSED

- [x] graph_data.rs created with DependencyGraph, GraphNode, GraphEdge structs
- [x] graph_builder.rs created with scan_declarations, scan_imports, derive_proof_status, build_dependency_graph
- [x] Inline #[cfg(test)] tests for all 4 core functions
- [x] GET /api/graph endpoint in api.rs with 5000-node cap
- [x] mod.rs files updated for both data and server modules
- [x] All code compiles (server feature flag)

## Deviations

None — plan executed as specified.
