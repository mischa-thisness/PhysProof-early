# Wave 4E Receipt: `gemini-infra-digest-and-linter-ci-2026-11-12`

- **Task ID:** `gemini-infra-digest-and-linter-ci-2026-11-12`
- **Branch:** `gemini/infra-digest-and-linter-ci-2026-11-12`
- **Base Commit (`origin/main`):** `221e73044454f2a8a991b36c2a289ab453773d8f`
- **Owner / Seat:** `Gemini 4 Carbon (Antigravity worker)`
- **Claimed Paths:**
  - `Makefile`
  - `scripts/_input_fingerprint.py`
  - `scripts/build-proof-atlas.py`
  - `scripts/refresh-dashboard-metrics.sh`
  - `scripts/deploy-dashboard.sh`
  - `scripts/generate-validation-omnibus.py`
  - `tests/test-infra-audit-fixes.py`
  - `META/gemini-infra-digest-and-linter-ci-2026-11-12`

---

## 1. Summary of Changes Closing `META/claude-integration-2026-11-12b/README.md` Findings

### 2A. Wire `tests/test-lean-linter-robustness.lean` into `Makefile`
- Declared `.PHONY: lean-linter-test lint-self-test` in `Makefile`.
- Added `lean-linter-test` running `@LAKE_NO_EMIT=1 lake env lean tests/test-lean-linter-robustness.lean` and `lint-self-test: lean-linter-test`.
- Wired `python3 scripts/generate-validation-omnibus.py --self-test`, `python3 tests/test-infra-audit-fixes.py`, and `$(MAKE) lean-linter-test --no-print-directory` into `test:`.

### 2B. Complete `scripts/refresh-dashboard-metrics.sh --if-needed` Receipt Input Digest
- Added `-h` / `--help` handling (exits `0` printing usage without mutating any state) and rejected leading `-*` flags in the `OUTPUT_UNIVERSE_JSON` positional slot.
- Expanded `WATCHED` (14 entries) to include `docs`, `lakefile.toml`, `lakefile.lean`, `lean-toolchain`, and `lake-manifest.json`, and replaced cached `git ls-files -s` index-OID trust with `git ls-files -z --cached --others --exclude-standard` path discovery plus streaming disk SHA-256 (`hash_disk_path`).
- Added `EXPLICIT_FILES` (25 entries) hashed directly from working-tree disk bytes (recording `"MISSING"` when absent so creation or deletion moves the digest), covering `.refuted-axioms.json`, `.conditional-form-allowlist.json`, `.axiom-closure-census.json`, `.axiom-closure-pure.json`, `.degenerate-statements.json`, `.inhabitation-only.json`, `.refused-escapes.json`, `.compiler-trust-registry.json`, `.nolint-registry`, `.signature-registry`, `.sorry-db`, `.kernel-sorry-db`, `.contagion-db`, `.proposals.json`, `.roads.json`, `.emission-compliance.json`, `.retrospective.json`, `.lake-build-stamp`, `.build-clean-stamp`, `.last-build-output.exit`, `.envcheck-result`, `.publication-receipt.json`, `.state/publication-receipt.json`, `.state/build-receipts/index.json`, and `.lake/envcheck-coverage.json`.
- Also included `META/*/publication-receipt.json`, `.state/build-receipts/**/*`, and Lean build artifacts (`PhysProof.{olean,ilean,trace}` and `PhysProof/**/*.{olean,ilean,trace}` under `.lake/build/lib/lean`).

### 2C. Harden `scripts/_input_fingerprint.py` (Working-Tree Bytes + `_pathspec_roots`)
- Fixed `_pathspec_roots` (via `_normalize_rel_spec`): strips leading `./` prefixes exclusively via `while s.startswith("./"): s = s[2:]`, checks `".." in parts` and leading `/` upfront (raising `ValueError` on any traversal or absolute pathspec), and preserves dot-prefixed path components such as `.state` and `.githooks`.
- Removed cached Git index blob-OID trust from `content_fingerprint` and `content_tree_fingerprint`: both functions now hash working-tree disk bytes uniformly via `_stream_sha256` (`hashlib.file_digest(..., "sha256")`, formatted as `"sha256:<hex>"`). `content_tree_fingerprint` uses `_git_discover_glob_paths` (`git ls-files -z --cached --others --exclude-standard`) solely for candidate path discovery when `root` has `.git`, skipping deleted working-tree files cleanly and producing byte-identical digests regardless of Git tracking state, `git update-index --assume-unchanged`, or `git update-index --skip-worktree`.
- Expanded `_self_test()` to 15 checks.

### 2D. Fix `scripts/build-proof-atlas.py` Stale-Module Cache Key
- Bumped `__version__ = "1.2.2"` and updated `compute_inputs_sha(files, ilean_of, extra_bytes, *, stale=(), missing=(), allow_stale=False)` and `stage1_freshness` so `.proof-atlas/inputs.sha` mixes in `allow_stale`, `degraded`, sorted `stale`, and sorted `missing`. A degraded `--allow-stale` build therefore never shares `inputs.sha` with a clean build even after a byte-identical `.ilean` rebuild updates mtimes.

### 2E. Fix `scripts/deploy-dashboard.sh` Layer 2 External-JS Verification
- Updated Post-deploy Layer 2 (`LAYER2_OK=true` .. `rm -f "$JS_TMP"`) so HTML `<script>` parsing extracts both executable inline `<script>` blocks (ignoring non-JS blocks such as `type="application/json"`) and every external `/assets/*.js` `<script src="/assets/...">` tag.
- Whenever external `/assets/*.js` tags are present, Layer 2 fetches every referenced `/assets/*.js` bundle via `curl`, enforces `>= 1000` bytes on `/assets/app.*.js`, and syntax-checks (`vm.Script` for classic scripts, `node --check` for `type="module"`) every inline and external script, failing closed (`LAYER2_OK=false`, `PROD_OK=false`) if any external bundle fails to fetch, is undersized, or fails syntax parsing—even when a `> 20 KB` valid inline helper script is also present.

### 2F. Step-Path Self-Test in `scripts/generate-validation-omnibus.py`
- Preserved `LEAN_HEADER` and generated output on current `PhysProof/Validation/` (`CHUNK = 40`, `STEP = 16`) so `python3 scripts/generate-validation-omnibus.py --check` stays in sync against tracked `PhysProof/Validation/Omnibus.lean`.
- Added `_synthetic_predictions` and extended `self_test()` from 8 to 12 checks covering:
  - 35 synthetic predictions (`3` private step lemmas `validation_omnibus_step0`..`validation_omnibus_step2` chained via `<|`, preserving the full 35-conjunct `validation_omnibus_conj` statement),
  - 33 synthetic predictions (singleton final `validation_omnibus_step2` emitting a bare theorem witness without `⟨...⟩`), and
  - 45 synthetic predictions (emitting `validationChunk0` and `validationChunk1` alongside `validation_omnibus_step0`..`validation_omnibus_step2`).

### 3. Expanded `tests/test-infra-audit-fixes.py` (17 -> 28 Tests Across 11 `TestCase` Classes)
Added 6 new `unittest.TestCase` classes (11 new test methods):
1. `InputFingerprintHardeningTests` (2 tests): `_pathspec_roots` `..` / `/` rejection and dot-directory preservation (`.state`, `.githooks`, `./scripts/foo.py`), plus `content_fingerprint` and `content_tree_fingerprint` parity across untracked/plain/committed states and mutation detection under `--assume-unchanged`, `--skip-worktree`, and working-tree file deletion.
2. `AtlasStaleModuleCacheKeyTests` (2 tests): `compute_inputs_sha` key distinctness across `stale`, `missing`, and `allow_stale`, plus end-to-end `stage1_freshness` proof that a clean build after a byte-identical `.ilean` mtime refresh does not hit a prior `--allow-stale` cache.
3. `RefreshReceiptDigestCompletenessTests` (1 test with 11 subtests + `--help` + `--assume-unchanged` checks): verifies `refresh-dashboard-metrics.sh --if-needed` invalidates on `.refuted-axioms.json`, `.conditional-form-allowlist.json`, `.axiom-closure-pure.json`, `.axiom-closure-census.json`, `.degenerate-statements.json`, `.lake-build-stamp`, `.lake/build/lib/lean/PhysProof/A.ilean`, `.proposals.json`, `.roads.json`, `.kernel-sorry-db`, `data/sample.json`, and `--assume-unchanged` `.lean` edits.
4. `DeployLayer2ExternalJsTests` (3 tests): runs the live `deploy-dashboard.sh` Layer 2 snippet against a stubbed `curl` fixture with a `> 25 KB` valid inline helper script alongside valid, syntax-broken, `404`, and `< 1000`-byte `/assets/app.*.js` bundles.
5. `OmnibusStepPathAndMakefileWiringTests` (2 tests): verifies 35-prediction and 33-prediction step-lemma generation, `omnibus.self_test() == 0`, and `Makefile` wiring of `lean-linter-test` into `lint-self-test` and `test`.
6. `LiveAxiomInventoryDriftTests` (1 test): parses `activeMathlibDebtItems` (`17`), active `frontierResearchItems` minus `retiredFrontierResearchItems` (`57`), and `unlistedLiveAxiomItems` (`22`) forming `allLiveAxiomItems` (`96`) across `PhysProof/Axioms/MathLibDebt.lean` and `PhysProof/Axioms/LiveAxiomInventory.lean`, verifying `Nodup`, pairwise disjointness, exact 96-for-96 equality with scanned `axiom` declarations across `PhysProof/**/*.lean`, and exact bijection with project custom axiom carriers in `.axiom-closure-census.json`.

---

## 2. Preserved Statements & Dependencies
- Zero Lean theorem, definition, or axiom statements were altered (`PhysProof/` untouched).
- Base commit: `221e73044454f2a8a991b36c2a289ab453773d8f` (`origin/main`).
- Remaining integrator work outside claimed scopes: none required for this unit.

---

## 3. Literal Verification Commands & Outputs

All commands executed inside `/home/mischa/projects/PhysProof/.worktrees/gemini-infra-digest-and-linter-ci-2026-11-12`:

| Command | Result |
|---|---|
| `python3 tests/test-infra-audit-fixes.py -v` | `Ran 28 tests in 16.159s — OK` |
| `python3 scripts/_input_fingerprint.py --self-test` | `_input_fingerprint self-test PASS (15 checks)` (exit `0`) |
| `python3 scripts/generate-validation-omnibus.py --self-test` | `omnibus self-test: PASS` (12 checks PASS, exit `0`) |
| `python3 scripts/generate-validation-omnibus.py --check` | `OMNIBUS IN SYNC: 250 predictions, 88 refutations, 263/373 benchmark rows covered` (exit `0`) |
| `python3 tests/test-root-module-lifecycle.py` | `Ran 32 tests in 2.870s — OK` |
| `python3 tests/test-census-contract-root-module.py` | `Ran 18 tests in 0.582s — OK` |
| `python3 tests/test-atlas-freshness.py` | `Ran 21 tests in 0.608s — OK` |
| `python3 tests/test-atlas-bundle-identity.py` | `Ran 4 tests in 0.089s — OK` |
| `python3 tests/deploy-verdict.py` | `Ran 33 tests in 0.355s — OK` |
| `python3 tests/deploy-browser-gate.py` | `Ran 15 tests in 0.150s — OK` |
| `bash tests/deploy-atlas-freshness.sh` | exit `0` |
| `python3 tests/push-dashboard-prerequisites.py` | `Ran 18 tests in 1.642s — OK` |
| `python3 tests/test-coordination.py` | `Ran 45 tests in 3.727s — OK` |
| `python3 tests/test-coordination-dispositions.py` | `Ran 31 tests in 1.836s — OK` |
| `python3 tests/test-session-make-boundaries.py` | `Ran 6 tests in 0.168s — OK` |
| `python3 tests/test-governance-make-ordering.py` | `Ran 5 tests in 0.877s — OK` |
| `python3 tests/test-freshness-producer-keys.py` | `Ran 9 tests in 0.042s — OK` |
| `python3 tests/dashboard-freshness-check.py` | `Ran 59 tests in 101.136s — OK` |
| `make lean-linter-test` | exit `0` |
| `make lint-self-test` | exit `0` |
| `bash -n scripts/refresh-dashboard-metrics.sh && bash -n scripts/deploy-dashboard.sh` | `SHELL_SYNTAX_OK` (exit `0`) |
