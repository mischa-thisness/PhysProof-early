# Scripts Audit & Optimization Report (`scripts-audit-2026-10-22`)

- **Agent:** Gemini 4 Argon (`scripts-audit worker`)
- **Task ID:** `scripts-audit-2026-10-22`
- **Branch:** `gemini/scripts-audit-2026-10-22`
- **Base Commit:** `be2d9cfa24a196e2d026b1d6c5255254e6e49b05`

## Summary of Changes (59 Scripts)

### 1. Hook & Archive Repair (2 files)
- `git mv scripts/archive/_cognitive_silence.py scripts/_cognitive_silence.py`: Restored `_cognitive_silence.py` to `scripts/` where `.claude/hooks/cognitive-nudge.sh:46` and `.claude/hooks/mid-session-checkpoint.sh:22` invoke it.
- `git rm scripts/.envcheck-cache-test.sh`: Removed leftover one-off test harness marked `# Deleted after use`.

### 2. Honesty Detectors & Shared Regexes (28 files in Domain 2)
- `scripts/_lean_decl_re.py` and 7 honesty detectors (`detect-axiom-discharge.py`, `detect-conditional-form.py`, `detect-construction-tautology.py`, `detect-degenerate-witness.py`, `detect-exfalso-vacuous.py`, `detect-unfalsifiable-prediction.py`, `detect-witness-depth.py`): Shared compiled declaration/attribute regexes and eliminated per-call recompilation.
- `scripts/signature-registry.py` & `scripts/triage-statements.py`: Added Lean comment stripping (`_lean_comments.strip_lean_comments`) before extracting declaration headers or scanning for `--`/`/-` inside types.
- `scripts/axiom-target-deps.py`: Replaced line-by-line regex scanning with block-aware `_lean_comments.strip_lean_comments` and atomic writes.
- `scripts/detect-phantom-params.py`: Stripped single-line `/- ... -/` block comments in `strip_line_comments` before counting bracket depth; used atomic JSON writes.
- `scripts/detect-conclusion-defeq-axiom.py`: Fixed `strip_comments` state machine so `--` inside `/- ... -/` does not prematurely terminate block comments at newline.
- `scripts/detect-allsets-quantification.py`: Fixed string-literal tracking inside `/- ... -/` block comments and atomic report writing.
- `scripts/integrity-summary.py`: Stripped Lean comments before counting declarations/theorems/axioms/sorrys and switched to `_atomic_json.write_json`.
- `scripts/check-orphans.py`: Replaced $O(S \times F)$ triple substring scanning over 14,463 files (84.23s) with a single-pass literal-anchored `.py`/`.sh` scan (**0.70s**, **120x speedup**).
- `scripts/audit-scripts.py`: Replaced ~628 `grep -rn` subprocess spawns with an in-memory Python caller index (**3.73s** total runtime).
- `scripts/audit-state-paths.py`: Collapsed 3 `rglob("*")` walks into a single filesystem walk.
- `scripts/sorry-scan.sh` & `scripts/sorry-db-guard.sh`: Eliminated redundant file reads and normalized `git diff` path specs.
- `scripts/classify-proof-kind.py`, `scripts/update-sorry.py`, `scripts/register-axiom-discharged.py`, `scripts/validate-deps.py`, `scripts/validate-statements.py`, `scripts/detect-totalised-operator-axiom.py`, `scripts/detect-unrealized-clause.py`, `scripts/axiom-contagion.py`: Replaced non-atomic `Path.write_text(json.dumps(...))` on shared state dotfiles with `_atomic_json.write_json`.

### 3. Briefing, Target Ranking, Governance, Emissions & Journals (16 files in Domain 3)
- `scripts/contagion-priority.py`: Avoided unconditionally regenerating `.axiom-contagion.json` via subprocess on every `--json` call when a fresh report exists, and replaced $O(N^2)$ linear lookup with a pre-indexed dict.
- `scripts/meta-orchestrator.py`: Fixed `NameError: Path` in `--update-outcome`, guarded zero-token division, and switched to `_atomic_json.write_json`.
- `scripts/assign-targets.py`: Added `fcntl.flock` around read-modify-write of `.proof-claims.json` and atomic JSON writes.
- `scripts/target-knowledge.py`: Added `fcntl.flock` + `_atomic_json.write_json` for `.target-knowledge.json`, plus single-pass journal indexing for `--rebuild`.
- `scripts/research-target.py`: Fixed file-vs-declaration lookup against `.sorry-db` and routed LLM model selection through `os.environ.get("PHYSPROOF_LLM_MODEL", "claude-opus-4-7")`.
- `scripts/compose-briefing.py`: Added helper result memoization (`run_Cached`) and hoisted repeated `.sorry-db` loads (`get_sorry_db`).
- `scripts/strategy-card.py`: Pre-sorted session journals once outside the per-target loop during `--all`.
- `scripts/proof-obligations.py`: Loaded `.sorry-db` once and passed it into `find_target` instead of reloading per target.
- `scripts/mathlib-blocker-inventory.py`: Read each `.lean` file once instead of twice in `scan_lean_import_sites`.
- `scripts/signal-health.py` & `scripts/retrospective.py`: Pre-indexed `activity.log` events by session ID in a single pass instead of re-scanning all events per session.
- `scripts/plausible-plays.py`: Reused preloaded `open_sorrys` across scoring helpers instead of reloading `.sorry-db` 3 times.
- `scripts/extract-carryforward.py`: Added atomic JSON output writes and guarded malformed session numbers.
- `scripts/generate-auto-journal.py`: Filtered `git log` commit fallback by `SESSION_START_EPOCH` when `.session-start-sha` is absent.
- `scripts/emission-analytics.py`: Fixed `--check-monotonic` early return before `records` initialization.
- `scripts/journal-quality.py`: Fixed fallback regex extraction of the session number from `session-<N>.md` filenames when header `Session:` metadata is absent.

### 4. Lifecycle, Daemons, Builders & Dashboard Scripts (15 files in Domains 1 & 4)
- `scripts/build-status.py`: Included `lakefile.lean` and `lakefile.toml` in `fingerprint()` and `git status` checks.
- `scripts/build-decl-index.py`: Tracked `section` blocks on the scope stack so `end <section>` does not pop the enclosing `namespace`, read each `.lean` file once, and wrote `.decl-index.json` atomically.
- `scripts/compute-universe-metrics.py`: Avoided caching cycle-truncated depth in `chain_depth`, loaded `.sorry-db` once across `compute_spectral`/`compute_darwinism`/`compute_bekenstein`, used `deque.popleft()` for BFS, and added `-f` to `curl` in `push_to_dashboard`.
- `scripts/export-module-import-graph.py`: Ignored `/-` and `-/` inside `--` line comments and used `_atomic_json.write_json`.
- `scripts/generate-narratives.py`: Called `load_dotenv()` in `main()` and pre-indexed `.sorry-db` entries by file.
- `scripts/smoke-session-svg.py`: Memoized `structural_skeleton` in `check_uniqueness` to avoid $O(N^2)$ re-parsing.
- `scripts/deploy-dashboard.sh`: Extracted all paper HTML files from `.papers-db` in a single Python invocation instead of spawning ~235 `python3 -c` subprocesses.
- `scripts/push-dashboard.sh`: Cleaned up the child `sleep` process in `_guard_timeout` and sorted numeric `session_id` values by integer prefix.
- `scripts/_session_continuity.py`: Used `p.stat().st_size` instead of re-serializing events with `json.dumps` and indexed `events` for $O(1)$ followup matching.
- `scripts/temporal-check.sh`: Sorted `JOURNAL/events` session directories in descending numeric order before taking `head -3`.
- `scripts/session-loop.sh`: Closed lock FD 8 (`8>&-`) across `git push` and `emit.sh` in `loop_publish`.
- `scripts/freshness-watchdog.py`: Verified daemon command identity via `_daemon_identity.matches_daemon` in `_pid_alive` and delegated `activity_log` archiving to `bash scripts/rotate-activity-log.sh`.
- `scripts/emit-sysmetrics.py`: Cached static host/repo metadata across sample loop iterations.
- `scripts/parallel-prove.sh`: Parsed CLI flags before assigning `TARGET` and passed `"$TARGET"` via `sys.argv[1]` instead of string interpolation into `python3 -c`.
- `scripts/build-proof-atlas.py`: Used `int.bit_count()` in `popcount32`, made `write_report` atomic via `tempfile.mkstemp` + `os.replace`, and consolidated redundant intermediate `write_report(A)` calls into a `try ... finally` block in `run_pipeline`.

## Validation Evidence
- **Syntax & Scope Check:** All modified `.py` files passed `ast.parse` and all modified `.sh` files passed `bash -n`. None of the 5 excluded doc-audit files were touched.
- **Honesty Detector Suite (`python3 scripts/test-honesty-detectors.py`):** `10/10 detectors pass`.
- **Audit-the-Audits (`python3 scripts/audit-the-audits.py --self-test`):** `SELF-TEST PASSED (10 assertions, 3 negative-controls; live parse found 49 checks)`.
- **Individual Detector Self-Tests:**
  - `python3 scripts/detect-phantom-params.py --self-test`: `SELF-TEST: 6 fixtures PASS`
  - `python3 scripts/detect-conclusion-defeq-axiom.py --self-test`: `6 positives caught + 3 negative controls clean`
  - `python3 scripts/detect-allsets-quantification.py --self-test`: `SELF-TEST PASS (5/5 fixture verdicts)`
  - `python3 scripts/detect-unrealized-clause.py --self-test`: `self-test: PASS`
- **Unit Test Suites:**
  - `python3 scripts/tests/test_atlas_compression.py`: `Ran 8 tests in 0.104s — OK (skipped=1)`
  - `python3 scripts/tests/test-session-governance.py`: `Ran 20 tests in 0.817s — OK`
  - `python3 scripts/tests/test-session-lifecycle.py`: `Ran 42 tests in 4.036s — OK`
- **Performance Benchmarks:**
  - `python3 scripts/check-orphans.py`: **0.70s** (down from 84.23s — **120x speedup**, 315 scripts checked against 14,463 files, 0 orphans).
  - `python3 scripts/audit-scripts.py --json-only`: **3.73s** (down from >30s / 628 subprocesses).
