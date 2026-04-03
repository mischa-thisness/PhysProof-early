---
phase: 01-data-extraction-pipeline
plan: 02
subsystem: data-pipeline
tags: [python, yaml, validation, coverage, sparkline, nodes, paradigm-data, experiment-blocks]

# Dependency graph
requires:
  - "01-01: extraction script skeleton with trust hierarchy and axiom health"
provides:
  - "scripts/extract-paradigm-data.py: complete 6-pass extraction producing full .paradigm-data.json"
  - "@experiment YAML blocks in 17 Validation/*.lean files (51 experiments)"
  - "tests/test_paradigm_data.py: 34 tests covering all 7 JSON sections"
affects:
  - "PhysProof/Validation/*.lean (17 files -- comment blocks only)"

# Tech stack
added: [yaml (PyYAML)]
patterns: ["@experiment YAML block in Lean comments", "BFS backward coverage traversal", "regex Scanner line parsing"]

# Key files
created: []
modified:
  - scripts/extract-paradigm-data.py
  - tests/test_paradigm_data.py
  - PhysProof/Validation/BellTest.lean
  - PhysProof/Validation/SpectralTest.lean
  - PhysProof/Validation/QCDTest.lean
  - PhysProof/Validation/HiggsTest.lean
  - PhysProof/Validation/GUTTest.lean
  - PhysProof/Validation/WBosonTest.lean
  - PhysProof/Validation/NeutrinoTest.lean
  - PhysProof/Validation/BekensteinTest.lean
  - PhysProof/Validation/CasimirQHETest.lean
  - PhysProof/Validation/CMBTest.lean
  - PhysProof/Validation/GlueballTest.lean
  - PhysProof/Validation/GravitationalWaveTest.lean
  - PhysProof/Validation/LandauerTest.lean
  - PhysProof/Validation/TeleportationTest.lean
  - PhysProof/Validation/AsymptoticFreedomTest.lean
  - PhysProof/Validation/DigitalTest.lean
  - PhysProof/Validation/ConstructiveQFTTest.lean

# Decisions
key-decisions:
  - "@dashboard YAML block terminated by --- or -/ (not just -/)"
  - "Nodes array keeps only 11 essential fields (id, label, phase, status, difficulty, file, blocks, blockedBy, sorry_count, integrity, contagion) -- saves 50KB"
  - "Coverage BFS follows both blocks and blockedBy edges backward from validated nodes"
  - "ConstructiveQFTTest gets 3 experiment entries for beta coefficient and 2D mass gap values (no Measurement defs, but has certified numerical checks)"

# Metrics
duration: "16 minutes"
completed: "2026-04-03"
tasks_completed: 2
tasks_total: 2
files_modified: 19
---

# Phase 01 Plan 02: Validation, Coverage, Sparkline, and Nodes Extraction Summary

Complete paradigm data pipeline producing 132KB JSON with 51 experiments from 17 validation files, BFS coverage at 25.3%, 67-point sparkline, and 150-node coverage map.

## What Was Done

### Task 1: @experiment YAML blocks (17 files, 51 experiments)

Added `/- @experiment ... -/` YAML comment blocks to all 17 Validation/*.lean files that contain Measurement definitions. Each experiment entry has: name, display_name, lean_def, value, uncertainty, unit, theory_bound, theory_bound_name, pass, reference, doi, year, lab.

Experiment counts per file:
- AsymptoticFreedomTest: 5 (alpha_s at 3 scales + 2 EW couplings)
- GlueballTest: 5 (3 glueballs + string tension + pion mass)
- BellTest: 4 (Hensen, Aspect, Giustina, Shalm)
- CMBTest: 4 (CMB temp, Hubble Planck, Hubble SH0ES, dark energy)
- CasimirQHETest: 4 (Casimir x2, QHE resistance, fine structure)
- GravitationalWaveTest: 4 (GW150914 mass, energy, speed of gravity, BBH count)
- ConstructiveQFTTest: 3 (beta coefficient, 2D mass gap SU(2) and SU(3))
- NeutrinoTest: 3 (KATRIN mass, delta_m21, generations)
- TeleportationTest: 3 (fidelity, distance, Sycamore XEB)
- BekensteinTest: 2, DigitalTest: 2, GUTTest: 2, HiggsTest: 2, LandauerTest: 2, QCDTest: 2, SpectralTest: 2, WBosonTest: 2

### Task 2: Extraction passes (TDD)

Implemented 4 extraction functions replacing stubs from Plan 01:

1. **parse_experiment_blocks()**: Regex + yaml.safe_load to parse @experiment YAML from Lean files. Graceful degradation on parse errors.

2. **extract_validation()**: Iterates validation files, parses @experiment and @dashboard blocks, checks sorry-free status via sorry-db cross-reference. Returns 17 file entries with 51 total experiments.

3. **extract_coverage()**: BFS backward from 16 directly validated nodes through blocks/blockedBy edges. 25.3% coverage (38/150 nodes grounded: 16 direct + 22 transitive). Returns node lists and edges for client-side rendering.

4. **extract_sparkline()**: Regex `Scanner:\s*~?(\d+)\s*open.*?(\d+)\s*done` on 144 journal files. Returns 67 sorted data points (sessions 68-145).

5. **build_nodes_array()**: 150 slim nodes from sorry-db with 11 essential fields (excluded body, desc, diffRationale, relevance to save 50KB).

6. **parse_dashboard_block()**: Fixed @dashboard YAML parsing to handle `---` terminator (not just `-/`).

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Dashboard YAML block parsing failed on `---` terminator**
- **Found during:** Task 2 implementation
- **Issue:** The @dashboard block in Lean files ends with `---` before the markdown content. The regex `/- @dashboard\s*\n(.*?)-/` captured through the `---` into the next block, causing YAML multi-document parse errors.
- **Fix:** Changed regex to `r'/- @dashboard\s*\n(.*?)(?:\n---|\n-/)'` to stop at either `---` or `-/`.
- **Files modified:** scripts/extract-paradigm-data.py
- **Commit:** 7d11452a

**2. [Rule 1 - Bug] Nodes array was 181KB (over 200KB total limit)**
- **Found during:** Task 2 implementation
- **Issue:** Including all node fields from sorry-db produced a 181KB nodes section, pushing total JSON to 314KB.
- **Fix:** Changed from exclusion-based filtering (HEAVY_FIELDS) to inclusion-based (KEEP_FIELDS with 11 essential fields). Reduced nodes from 181KB to ~67KB.
- **Files modified:** scripts/extract-paradigm-data.py
- **Commit:** 7d11452a

## Verification Results

All checks pass:
- 17 files with @experiment blocks, 51 total experiments
- 67 sparkline data points (sessions 68-145), sorted ascending
- 150 nodes matching sorry-db dynamically
- 25.3% empirical coverage (38/150 grounded)
- JSON size: 132,638 bytes (under 200KB limit)
- 34/34 tests pass, 0 skipped

## Known Stubs

None -- all stub functions from Plan 01 have been replaced with full implementations.

## Self-Check: PASSED

- scripts/extract-paradigm-data.py: FOUND
- tests/test_paradigm_data.py: FOUND
- Commit 51a59d0c: FOUND (Task 1)
- Commit bd2e3ea1: FOUND (Task 2 RED)
- Commit 7d11452a: FOUND (Task 2 GREEN)
