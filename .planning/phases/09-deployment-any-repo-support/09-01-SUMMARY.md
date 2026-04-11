---
phase: 09-deployment-any-repo-support
plan: 01
subsystem: infra
tags: [rust, toml, lakefile, sorry-scanner, project-manager, axum, any-repo]

# Dependency graph
requires:
  - phase: 03-core-dependency-graph
    provides: graph_builder scan_declarations scan_imports DependencyGraph
  - phase: 04-advanced-graph-features
    provides: scan_mathlib_imports compute_critical_paths resolve_transitive_contagion
provides:
  - LakeProject struct parsing lakefile.toml (serde) and lakefile.lean (regex)
  - FeatureTier detection classifying repos into 4 tiers with upgrade hints
  - GenericSorry scanner finding sorry tokens with comment/string-aware state machine
  - scan_all_imports + classify_import for any-repo import classification
  - ProjectManager API (open/info/tier) for runtime project switching
  - AppState extended with lake_project, feature_tier, generic_sorrys
affects: [09-02, 09-03, 09-04]

# Tech tracking
tech-stack:
  added: [toml 0.8 (server feature)]
  patterns: [LakeProject-based import classification, FeatureTier degradation, GenericSorry fallback]

key-files:
  created:
    - dashboard/.planning/physproof-studio/src/data/lake_project.rs
    - dashboard/.planning/physproof-studio/src/data/generic_sorry.rs
    - dashboard/.planning/physproof-studio/src/server/project_manager.rs
  modified:
    - dashboard/.planning/physproof-studio/Cargo.toml
    - dashboard/.planning/physproof-studio/src/data/mod.rs
    - dashboard/.planning/physproof-studio/src/server/graph_builder.rs
    - dashboard/.planning/physproof-studio/src/server/api.rs
    - dashboard/.planning/physproof-studio/src/server/mod.rs
    - dashboard/.planning/physproof-studio/src/server/agent_proxy.rs
    - dashboard/.planning/physproof-studio/src/server/lsp_proxy.rs
    - dashboard/.planning/physproof-studio/src/server/ws.rs
    - dashboard/.planning/physproof-studio/src/main.rs

key-decisions:
  - "AppState.project_dir changed from PathBuf to Arc<RwLock<PathBuf>> to support runtime project switching"
  - "classify_import uses exact root match with dot separator to prevent false prefix matches (e.g., Lib != LibExtra)"
  - "Default PhysProof LakeProject used for backward compatibility in watcher/ws.rs rebuild_graph"
  - "Generic sorry scanner uses depth-counting state machine for nested Lean4 block comments"

patterns-established:
  - "LakeProject-based classification: all import analysis goes through classify_import(import, project) -> ImportKind"
  - "FeatureTier degradation: check tier level to determine which features to enable/display"
  - "GenericSorry fallback: when sorry_db is None and generic_sorrys is Some, use source-level sorry data"

requirements-completed: [INFRA-02]

# Metrics
duration: 10min
completed: 2026-04-11
---

# Phase 09 Plan 01: Any-Repo Backend Summary

**Lakefile parser (TOML + Lean), generic sorry scanner, generalized import classifier, project manager API, and 4-tier feature detection for any Lean4 repository**

## Performance

- **Duration:** 10 min
- **Started:** 2026-04-11T18:26:33Z
- **Completed:** 2026-04-11T18:37:23Z
- **Tasks:** 2
- **Files modified:** 12

## Accomplishments
- LakeProject struct parses both lakefile.toml (via toml crate serde) and lakefile.lean (via regex) into unified metadata
- Feature tier detection classifies any Lean4 repo into 4 tiers with upgrade hints per D-01/D-06 degradation matrix
- Generic sorry scanner finds sorry tokens while correctly skipping nested block comments, line comments, and string literals
- Import scanner generalized from hardcoded "PhysProof" to dynamic LakeProject-based classification via ImportKind enum
- Project manager API enables runtime project switching with validation, data reload, and tier detection
- All 89 tests pass (29 new for lake_project/generic_sorry, 7 new for graph_builder/project_manager, 53 existing)

## Task Commits

Each task was committed atomically:

1. **Task 1: Lakefile parser and generic sorry scanner modules** - `a735b16f` (feat)
2. **Task 2: Generalized graph builder, project manager API, and AppState extension** - `30d2febe` (feat)

## Files Created/Modified
- `src/data/lake_project.rs` - LakeProject, LeanLib, LakeDep, FeatureTier types + parse_lakefile_toml/lean + discover_lake_project + detect_feature_tier
- `src/data/generic_sorry.rs` - GenericSorry type + scan_sorrys_in_file with comment/string state machine + scan_project_sorrys
- `src/server/project_manager.rs` - ProjectManager with open_project, project_info, project_tier Axum handlers
- `src/server/graph_builder.rs` - Added scan_all_imports, classify_import, ImportKind; updated build_dependency_graph signature
- `src/server/api.rs` - Extended AppState with lake_project/feature_tier/generic_sorrys; added project manager routes
- `src/server/mod.rs` - Added project_manager module declaration
- `src/main.rs` - Startup lake project discovery and feature tier detection
- `src/server/agent_proxy.rs` - Updated project_dir access to use Arc<RwLock<PathBuf>>
- `src/server/lsp_proxy.rs` - Updated project_dir access to use Arc<RwLock<PathBuf>>
- `src/server/ws.rs` - Updated rebuild_graph to pass default LakeProject
- `Cargo.toml` - Added toml 0.8 dependency to server feature

## Decisions Made
- Changed `AppState.project_dir` from `PathBuf` to `Arc<RwLock<PathBuf>>` to enable runtime project switching without server restart
- Used exact root matching with dot separator in `classify_import` to prevent false prefix matches (Lib vs LibExtra)
- Created default PhysProof LakeProject in ws.rs `rebuild_graph` for backward compatibility (watcher context lacks AppState)
- Generic sorry scanner state machine tracks block comment depth (not just boolean) to handle Lean4 nested comments

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 3 - Blocking] Updated all AppState.project_dir consumers**
- **Found during:** Task 2 (AppState extension)
- **Issue:** Changing project_dir from PathBuf to Arc<RwLock<PathBuf>> broke agent_proxy.rs, lsp_proxy.rs, ws.rs, and main.rs
- **Fix:** Updated all 8 consumer sites to use .read().await or .write().await; ws.rs rebuild_graph uses default LakeProject
- **Files modified:** agent_proxy.rs, lsp_proxy.rs, ws.rs, main.rs
- **Verification:** cargo check --features server passes, all 89 tests pass
- **Committed in:** 30d2febe (Task 2 commit)

---

**Total deviations:** 1 auto-fixed (1 blocking)
**Impact on plan:** Necessary cascade from AppState restructuring. No scope creep.

## Issues Encountered
None

## User Setup Required
None - no external service configuration required.

## Next Phase Readiness
- LakeProject and FeatureTier types ready for Plans 02-04 (Docker, welcome screen, CI/CD)
- ProjectManager API ready for Plan 02's welcome screen to call open_project
- GenericSorry scanner ready for Plan 03's Tier 1 repo visualization
- All existing tests continue passing, no regressions

## Self-Check: PASSED

- All 4 key files exist on disk
- Both task commits (a735b16f, 30d2febe) found in git history

---
*Phase: 09-deployment-any-repo-support*
*Completed: 2026-04-11*
