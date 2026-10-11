# C6 baseline verification

Commit: `1fff5cb456f9deceb70bc915f54ddb87990d99eb`

Ran 2026-10-11T22:26:32.739440+00:00 to 2026-10-11T22:30:22.755252+00:00 in an independent local clone of the pinned commit. Logs, exact argv/cwd, UTC, exits, and source fingerprints are retained alongside this report.

All 56 umbrella entries (including two prerequisites) were executed individually after the fail-fast umbrella stopped. Initial matrix: 53 passed, 3 failed.

The clean-clone numeric-freshness self-test lacked the ignored `heartbeats.json` prerequisite. Running the real `scripts/extract-heartbeats.py` producer in the disposable clone fixed that test; no fake flag or production store was created. Repeating `make test` then returned 2 at the docs gate. Two inherited test failures remain: the gate expects `.emit-stats-done`, and header stats C3 references missing `refreshLiveActivity`. Neither was changed. The corresponding gate, freshness, header regression and deploy sources match the recorded `origin/main` comparison.

Both additional suites passed: 23 build-receipt tests and 10 unified-validation tests. The baseline dashboard build passed; actual local browser smoke passed 16 assertions with one soft D3-fallback warning. This smoke uses API/CDN interception and does not establish published data fidelity.

Baseline dependencies were copied locally and included Wrangler 4.85.0. Fresh locked installs of esbuild 0.25.12, Wrangler 4.94.0 and Puppeteer 23.11.1 are retained for final fix verification; npm lockfiles did not change.

The first attempt had an invalid sandbox (device/home mount execution unavailable); its logs remain under `attempt-1-invalid-sandbox/` and are excluded from valid results. The corrected sandbox hides the real Wrangler home directory behind an empty owned directory. No private untracked configuration was copied.

The original checkout was not edited by this verifier. Its before/after fingerprints differ only in `scripts/build-unified-validation.py` and `tests/test-unified-build-receipts.py`, which the coordinator edited concurrently for the reported C6 repair. Generated detector/build artifacts remained in the disposable clone.

| Command | Exit |
|---|---:|
| `make test-bound-widening` | 0 |
| `make honesty-self-test` | 0 |
| `python3 scripts/check-glossary-coverage.py --self-test` | 0 |
| `python3 scripts/check-glossary-semantic.py --self-test` | 0 |
| `python3 scripts/check-doc-freshness.py --self-test` | 2 |
| `python3 scripts/detect-phantom-params.py --self-test` | 0 |
| `python3 scripts/verify-docs-read.py --self-test` | 0 |
| `python3 scripts/brute-prove.py --self-test` | 0 |
| `bash -c 'python3 scripts/detect-refuted-called-debt.py --self-test > /dev/null && echo "refuted-debt-prose self-test: all fixtures pass" \|\| { python3 scripts/detect-refuted-called-debt.py --self-test \| grep FAIL; exit 1; }'` | 0 |
| `python3 scripts/signature-registry.py --self-test` | 0 |
| `python3 scripts/_ledger_lists.py --self-test` | 0 |
| `bash .claude/hooks/plg-emit-guard.sh --self-test` | 0 |
| `make docs-gate-selftest --no-print-directory` | 2 |
| `make rigor-selftest --no-print-directory` | 0 |
| `bash tests/end-session-proof-delta.sh` | 0 |
| `bash tests/end-session-deploy-notice.sh` | 0 |
| `bash tests/emission-compliance-record-guard.sh` | 0 |
| `python3 tests/test-release-audit.py` | 0 |
| `python3 tests/test-axiom-census-cache.py` | 0 |
| `python3 tests/test-atlas-freshness.py` | 0 |
| `python3 tests/test-atlas-bundle-identity.py` | 0 |
| `bash tests/deploy-atlas-freshness.sh` | 0 |
| `python3 tests/deploy-browser-gate.py` | 0 |
| `node tests/dashboard-browser-selection.js` | 0 |
| `python3 tests/test-backup-offsite.py` | 0 |
| `python3 tests/header-producers-regression.py` | 0 |
| `python3 tests/session-vitals-regression.py` | 0 |
| `bash tests/envcheck-wrapper-regression.sh` | 0 |
| `python3 tests/push-dashboard-prerequisites.py` | 0 |
| `python3 tests/dashboard-freshness-check.py` | 0 |
| `python3 tests/test-census-contract-root-module.py` | 0 |
| `python3 tests/test-root-module-lifecycle.py` | 0 |
| `python3 tests/test-gitleaks-config.py` | 0 |
| `python3 tests/test-deploy-ordering-guard.py` | 0 |
| `python3 tests/test-prune-worktrees-safety.py` | 0 |
| `python3 tests/test-seats.py` | 0 |
| `python3 tests/test-end-session-commit-refusal.py` | 0 |
| `python3 tests/test-freshness-producer-keys.py` | 0 |
| `node tests/sync-universe-metrics.mjs` | 0 |
| `node tests/progress-api.mjs` | 0 |
| `node tests/progress-rendering.js` | 0 |
| `node tests/roadmap-api.mjs` | 0 |
| `node tests/roadmap-rendering.js` | 0 |
| `python3 tests/test-progress-observatory.py` | 0 |
| `python3 tests/test-session-continuity.py` | 0 |
| `python3 tests/test-emission-identity.py` | 0 |
| `python3 tests/test-heartbeat-publication.py` | 0 |
| `python3 tests/test-continuity-staging.py` | 0 |
| `python3 tests/test-session-workflow.py` | 0 |
| `python3 tests/end-session-assigned-artifacts.py` | 0 |
| `python3 tests/narrative-journal-prose.py` | 0 |
| `node tests/session-continuity-api.mjs` | 0 |
| `node tests/session-continuity-rendering.js` | 0 |
| `node tests/session-continuity-browser.js` | 0 |
| `node tests/header-stats-regression.mjs` | 1 |
| `node tests/import-overlay-regression.js` | 0 |
