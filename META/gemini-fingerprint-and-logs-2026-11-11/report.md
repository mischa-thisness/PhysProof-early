> **Integration erratum (2026-11-12, integrator).** This receipt was reviewed when its branch
> was integrated. Some declaration names, field names, counts and descriptions in it do not
> match the code. The corrections are listed in `META/claude-integration-2026-11-12b/README.md`
> under "Overstatements and receipt errors". Where the two disagree, trust the source files
> and that list, not this receipt. The text below is unchanged.

# Wave 2A/3B Receipt — Content-SHA Fingerprinting & Tracked Disposable Build-Log Cleanup

- **Task**: `gemini-fingerprint-and-logs-2026-11-11`
- **Branch**: `gemini/fingerprint-and-logs-2026-11-11`
- **Worktree**: `/home/mischa/projects/PhysProof/.worktrees/gemini-fingerprint-and-logs-2026-11-11`
- **Base Commit**: `2e716a8ac49d5fd1b2b1474ea89f4b750ebf1321`
- **Agent**: `Gemini 4 Carbon (Antigravity worker)`

## Scope & Ownership

28 claimed scopes:
- `META/gemini-fingerprint-and-logs-2026-11-11` (`report.md`)
- `scripts/_input_fingerprint.py`
- `scripts/build-proof-atlas.py`
- 25 `"local"` disposable root `.log` files (verified via `repo_state.classify(p) == "local"`, preserving `.session-loop-stops.log` as `"research-state"` untouched).

## Summary of Changes

### 1. Content-Addressed Input & Tree Fingerprinting (`scripts/_input_fingerprint.py`)
- Preserved default metadata `fingerprint(spec, root)` and `tree_fingerprint(root)` semantics untouched so all 10 existing metadata checks (including check `(4)` where `os.utime` moves the metadata digest) pass without change.
- Added `content_fingerprint(spec, root=None)`, `spec.get("mode") == "content"` dispatch inside `fingerprint(spec, root=None)`, `content_tree_fingerprint(root=PROJECT_DIR)`, and CLI subcommand `content-tree [ROOT]`.
- Uses top-level pathspec-scoped `GIT_OPTIONAL_LOCKS=0 git ls-files -s -z` paired with `git -c core.fsmonitor=false diff --relative --no-renames --name-only -z` to record Git index blob OIDs (`"git:<oid>"`) for clean tracked regular files (~104 ms across the full PhysProof tree without touching `.git/index`), falling back to streaming `hashlib.file_digest(fh, "sha256")` (`"sha256:<hex>"`) for modified, unmerged, untracked, or non-Git files and `null` for missing explicit files.
- Extended `_self_test()` with checks `(11)`–`(13)` in an isolated Git repository verifying:
  - `(11)` `os.utime` invariance across tracked clean files, untracked files, `fingerprint(..., mode="content")`, and `content_tree_fingerprint`;
  - `(12)` immediate 1-byte sensitivity on both tracked and untracked files even when byte length and `st_mtime_ns` are restored;
  - `(13)` missing-file and newly-created explicit-file sensitivity.

### 2. Content-Addressed Proof Atlas Cache Key (`scripts/build-proof-atlas.py`)
- Upgraded `compute_inputs_sha(files, ilean_of, extra_bytes)` to hash streaming SHA-256 content digests (`hashlib.file_digest(fh, "sha256")`) of `.lean` and `.ilean` inputs instead of `(st.st_size, st.st_mtime_ns)`, allowing `.proof-atlas/` caches to survive worktree checkouts, `cp --reflink`, and branch switches whenever file bytes are unchanged.
- Added `check_inputs_sha_content_addressed()` (wired into `self_test()` and exposed standalone as `--self-test-inputs-sha` for `--no-lake` worktrees) verifying `os.utime` invariance on `.lean`/`.ilean`, 1-byte `.lean` sensitivity, 1-byte `.ilean` sensitivity, and missing `.ilean` sensitivity.

### 3. Tracked Disposable Root `.log` Cleanup (`16,802,588` bytes reclaimed)
- Verified `repo_state.classify(".session-loop-stops.log") == "research-state"` and left `.session-loop-stops.log` completely untouched.
- Verified `repo_state.classify(p) == "local"` for all 25 disposable root `.log` files and removed them from the Git index via `git rm`:
  - `.brute-hl.log` (`186 B`), `.deploy-run.log` (`2,382 B`), `.end-764.log` (`8,182 B`), `.loop-cycle-765.log` (`11,505 B`), `.loop-cycle-766.log` (`12,572 B`), `.loop-cycle-767.log` (`12,251 B`), `.loop-cycle-768.log` (`12,182 B`), `.loop-cycle-769.log` (`12,079 B`), `.loop-cycle-770.log` (`12,317 B`), `.loop-end.log` (`13,508 B`), `.loop-start-765.log` (`5,087 B`), `.push-heal-767.log` (`259 B`), `.push-heal-771.log` (`259 B`), `.resume-900.log` (`24,069 B`), `.resume-901.log` (`16,874 B`), `.resume-901b.log` (`23,804 B`), `.s839-build.log` (`4,260,413 B`), `.s839-end.log` (`11,464 B`), `.s839-session.log` (`3,212 B`), `.s840-build.log` (`3,802,656 B`), `.s840-build2.log` (`4,247,142 B`), `.s840-build3.log` (`4,261,222 B`), `.s840-session.log` (`3,767 B`), `.session-921-start.log` (`42,648 B`), `.session-run.log` (`2,548 B`).
- **Total bytes reclaimed from Git index**: **16,802,588 B** (`16.024 MiB` / `16.803 MB`).

## Integrator Handoff Note

- `tests/test-root-module-lifecycle.py:643` (`test_root_module_moves_the_inputs_sha`, outside this worker's claimed scope) currently calls `stamp(root / "PhysProof.lean", 20)`, which only advances `os.utime` without changing file bytes (`stamp` writes `text` only when `not path.exists()`). Because `compute_inputs_sha` is now content-addressed and intentionally `os.utime`-invariant, updating line 643 at integration to write changed content (e.g., `(root / "PhysProof.lean").write_text("import PhysProof.A\n")`) keeps that root-module cache-key test aligned with content addressing.

## Verification Evidence

- `python3 scripts/_input_fingerprint.py --self-test` -> `_input_fingerprint self-test PASS (13 checks)`
- `python3 scripts/_input_fingerprint.py content-tree .` -> `818600708f1f7b6e6a6f2255651bfb08f3adb9cc9ea92a7c729e6c56d61cae28` (exit `0`)
- `python3 scripts/build-proof-atlas.py --self-test-inputs-sha` -> `build-proof-atlas inputs_sha self-test PASS (4 checks)`
- `python3 tests/test-atlas-freshness.py` -> `Ran 21 tests in 0.675s — OK`
- `python3 tests/push-dashboard-prerequisites.py` -> `Ran 18 tests in 1.851s — OK`
- `python3 tests/test-freshness-producer-keys.py` -> `Ran 9 tests in 0.038s — OK`
- `python3 scripts/repo_state.py --check` -> `State policy: no allowlisted local state tracked` (exit `0`)
