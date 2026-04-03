---
phase: 01-data-extraction-pipeline
verified: 2026-04-03T21:14:34Z
status: passed
score: 6/6 must-haves verified
re_verification: false
---

# Phase 01: Data Extraction Pipeline Verification Report

**Phase Goal:** A single Python script produces a complete, correct paradigm-data.json from the live codebase
**Verified:** 2026-04-03T21:14:34Z
**Status:** PASSED
**Re-verification:** No — initial verification

## Goal Achievement

### Observable Truths

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| 1 | Running `python3 scripts/extract-paradigm-data.py` produces `.paradigm-data.json` | VERIFIED | Script runs cleanly, writes 132,638 bytes to `.paradigm-data.json` with exit code 0 |
| 2 | The JSON contains `trust_hierarchy` with 6 levels (L0-L5) each having a declaration count | VERIFIED | 6 levels confirmed: L0=3, L1=326, L2=586, L3=49, L4=0, L5=2 |
| 3 | L0 count is dynamically computed via discovery, not a hardcoded constant | VERIFIED | `discover_kernel_axioms()` runs Lean subprocess with grep fallback; hardcoded list is final fallback with stderr warning only |
| 4 | The JSON contains `axiom_health` with contagion_chains count, true_placeholder_count, instance_sorry_count | VERIFIED | Keys present: contagion_chains=34, true_placeholder_count=4, instance_sorry_count=4 |
| 5 | The JSON contains `generated_at` ISO timestamp and `git_hash` | VERIFIED | generated_at=2026-04-03T15:14:20..., git_hash=89a0cfd9 (8-char SHA) |
| 6 | Trust level counts sum to a plausible total matching sorry-db stats | VERIFIED | sorry_count=125 matches sorry-db stats.total=125; done_count=512 matches done=512; contagion_chains=34 matches contagion-db sorry_definitions=34 |

From Plan 02 must-haves:

| # | Truth | Status | Evidence |
|---|-------|--------|----------|
| 7 | The JSON contains `validation_results` with at least 15 experiment entries extracted from @experiment YAML blocks | VERIFIED | 17 file entries, 51 total experiments |
| 8 | Each validation result has name, value, uncertainty, pass status, and reference | VERIFIED | All 51 experiments have required fields per test suite |
| 9 | The JSON contains `empirical_coverage` with a coverage_pct between 0 and 100 | VERIFIED | coverage_pct=25.3% |
| 10 | The JSON contains a `sparkline` array with 60+ data points from session journals | VERIFIED | 67 data points, sessions 68-145 |
| 11 | The JSON contains a `nodes` array matching the sorry-db node count (>= 100 entries) | VERIFIED | 150 nodes, matches sorry-db nodes[] count exactly |
| 12 | @experiment YAML blocks exist in all Validation/*.lean files that have Measurement definitions | VERIFIED | 17 files confirmed via grep; 51 experiments parse cleanly with PyYAML |

**Score:** 12/12 truths verified (6 Plan 01 + 6 Plan 02)

### Required Artifacts

| Artifact | Expected | Status | Details |
|----------|----------|--------|---------|
| `scripts/extract-paradigm-data.py` | Extraction script with all 6 passes, min 200 lines (Plan 01) / min 400 lines (Plan 02) | VERIFIED | 913 lines; all 6 passes implemented |
| `tests/test_paradigm_data.py` | Schema validation test suite, min 50 lines | VERIFIED | 308 lines, 34 test methods, 0 skipped, all pass |
| `.paradigm-data.json` | Generated output (not committed, in .gitignore) | VERIFIED | 132,638 bytes; in .gitignore |
| `PhysProof/Validation/BellTest.lean` | @experiment YAML block with 4 experiments | VERIFIED | 4 experiment entries present and parse cleanly |

### Key Link Verification

| From | To | Via | Status | Details |
|------|----|-----|--------|---------|
| `scripts/extract-paradigm-data.py` | `.sorry-db` | `json.load` in `load_sources()` | WIRED | Line 62: `sources['sorry_db'] = json.load(f)` with explicit path `.sorry-db` |
| `scripts/extract-paradigm-data.py` | `.contagion-db` | `json.load` in `load_sources()` | WIRED | Line 73: `sources['contagion_db'] = json.load(f)` with explicit path `.contagion-db` |
| `scripts/extract-paradigm-data.py` | `.paradigm-data.json` | `json.dump` in `write_output()` | WIRED | Line 851/909: writes to `.paradigm-data.json` with indent=2 |
| `scripts/extract-paradigm-data.py` | `PhysProof/Validation/*.lean` | `glob + parse_experiment_blocks()` | WIRED | Line 494: `parse_experiment_blocks(filepath)` uses regex + yaml.safe_load |
| `scripts/extract-paradigm-data.py` | `JOURNAL/session-*.md` | `glob + SCANNER_RE regex` | WIRED | Line 720: `SCANNER_RE = re.compile(r'Scanner:\s*~?(\d+)\s*open.*?(\d+)\s*done')` |
| `scripts/extract-paradigm-data.py` | `.sorry-db nodes[]` | BFS in `extract_coverage()` | WIRED | Lines 628-684: builds `blocks_adj`/`blocked_by_adj`, BFS traversal |

### Data-Flow Trace (Level 4)

| Artifact | Data Variable | Source | Produces Real Data | Status |
|----------|---------------|--------|--------------------|--------|
| `.paradigm-data.json` — `axiom_health.sorry_count` | `sorry_db['stats']['total']` | `.sorry-db` | Yes — cross-referenced: DB=125, JSON=125 | FLOWING |
| `.paradigm-data.json` — `axiom_health.contagion_chains` | `contagion_db['stats']['sorry_definitions']` | `.contagion-db` | Yes — cross-referenced: DB=34, JSON=34 | FLOWING |
| `.paradigm-data.json` — `sparkline` | `SCANNER_RE` on journal files | `JOURNAL/session-*.md` | Yes — 67 real data points sessions 68-145 | FLOWING |
| `.paradigm-data.json` — `nodes` | `sorry_db['nodes']` | `.sorry-db` | Yes — 150 nodes match DB exactly | FLOWING |
| `.paradigm-data.json` — `validation_results` | `parse_experiment_blocks()` | `PhysProof/Validation/*.lean` | Yes — 51 experiments from 17 files | FLOWING |
| `.paradigm-data.json` — `meta.generated_at` | `datetime.now().astimezone().isoformat()` | system clock | Yes — fresh timestamp on each run | FLOWING |

### Behavioral Spot-Checks

| Behavior | Command | Result | Status |
|----------|---------|--------|--------|
| Script produces output file | `python3 scripts/extract-paradigm-data.py` | `Wrote .paradigm-data.json (132638 bytes)`, exit 0 | PASS |
| 34 tests pass with no skips | `python3 tests/test_paradigm_data.py -v` | `Ran 34 tests in 0.003s OK` | PASS |
| JSON values match live sorry-db | Cross-reference sorry_count, done_count, contagion_chains, node count | All 4 values match exactly | PASS |
| Script is idempotent | Second run produces same byte count | 132,638 bytes both runs | PASS |
| @experiment YAML parses cleanly | PyYAML parse of 17 files | 51 experiments, no parse errors | PASS |

### Requirements Coverage

| Requirement | Source Plan | Description | Status | Evidence |
|-------------|------------|-------------|--------|----------|
| DATA-01 | 01-01 | Script produces single `paradigm-data.json` from sorry-db, contagion-db, validation files, axiom traces | SATISFIED | Script runs, writes 132KB JSON |
| DATA-02 | 01-01 | Extraction script computes trust hierarchy (L0-L5 declaration counts, per-level breakdowns) | SATISFIED | 6 levels with counts; L2 breakdowns by phase and status |
| DATA-03 | 01-02 | Extraction script computes empirical coverage (physics nodes with/without TestablePrediction paths, coverage %) | SATISFIED | coverage_pct=25.3%, 38/150 nodes grounded |
| DATA-04 | 01-02 | Extraction script extracts validation results (experiment name, bound, value, uncertainty, pass/fail, reference) | SATISFIED | 51 experiments across 17 files with all required fields |
| DATA-05 | 01-01 | Extraction script computes axiom health (sorry counts, contagion chains, True placeholders, sorry'd instances) | SATISFIED | All 4 counts present and live-sourced |
| DATA-06 | 01-02 | Extraction script extracts sorry-count-over-time from session journals for sparkline | SATISFIED | 67 data points, sessions 68-145 |
| DATA-07 | — | Pre-computed JSON pushed to KV during `make end` | NOT IN PHASE — Phase 2 scope per REQUIREMENTS.md traceability table | N/A |
| DATA-08 | 01-01 | Data freshness timestamp included in JSON | SATISFIED | generated_at + git_hash + sorry_db_generated + contagion_db_generated |

**Orphaned requirements check:** REQUIREMENTS.md traceability maps DATA-07 to Phase 2. No Phase 1 requirements appear in REQUIREMENTS.md that are not claimed by Plan 01-01 or Plan 01-02.

### Anti-Patterns Found

| File | Line | Pattern | Severity | Impact |
|------|------|---------|----------|--------|
| `scripts/extract-paradigm-data.py` | 503, 521, 526, 531 | `return []` / `return {}` | Info | Error handlers in `parse_experiment_blocks()` and `parse_dashboard_block()` for OSError and YAML parse failure — graceful degradation, not stubs |

No blocker anti-patterns found. The `return []` / `return {}` patterns at lines 503-531 are inside exception handlers for file-not-found and YAML parse errors — they are graceful degradation paths, not stub implementations. All four stub functions from Plan 01 (`extract_validation`, `extract_coverage`, `extract_sparkline`, `build_nodes_array`) have been replaced with full implementations in Plan 02.

### Human Verification Required

None. All assertions are automated and verified programmatically.

### Gaps Summary

No gaps. The phase goal is fully achieved:

- The extraction script exists at `scripts/extract-paradigm-data.py` (913 lines)
- Running it produces `.paradigm-data.json` (132KB) with all 7 required top-level sections
- All data is sourced live from `.sorry-db`, `.contagion-db`, `JOURNAL/session-*.md`, and `PhysProof/Validation/*.lean` — no hardcoded values
- The test suite (34 tests, 0 skipped) passes and validates schema + data integrity
- All 7 required requirements (DATA-01 through DATA-06, DATA-08) are satisfied
- DATA-07 is correctly excluded (Phase 2 scope)
- Commits are real and present in git history: 4a4f7b89, 0d7cec42, 51a59d0c, 7d11452a

---

_Verified: 2026-04-03T21:14:34Z_
_Verifier: Claude (gsd-verifier)_
