# X3 — Mac line test changes + how the suite runs on Linux

Refs: BASE 93871365e, OURS main fa82c1040, THEIRS sourcehut/main bcf4c0c76. Worktree /home/mischa/projects/.physproof-merge-s913.

## F1 (MEASURED) Inventory
`git diff --stat BASE THEIRS -- tests/`: 12 files, +1407/-8. 8 new (A), 4 modified (M).
`git diff --stat BASE OURS -- tests/`: EMPTY. OURS changed no test file. All 12 files in the worktree are byte-identical to THEIRS (cmp against `git show sourcehut/main:tests/F`), no conflict in tests/.
New: dashboard-browser-selection.js, deploy-browser-gate.py, envcheck-wrapper-regression.sh, progress-api.mjs, progress-browser.js, progress-rendering.js, test-backup-offsite.py, test-progress-observatory.py.
Modified: dashboard-smoke.js (+25/-8), header-stats-regression.mjs (+3), push-dashboard-prerequisites.py (+82/-1), session-vitals-regression.py (+100).

## F2 (MEASURED) Makefile
THEIRS adds 7 lines to `test:` (deploy-browser-gate.py, dashboard-browser-selection.js, test-backup-offsite.py, envcheck-wrapper-regression.sh, progress-api.mjs, progress-rendering.js, test-progress-observatory.py). OURS adds 1 line (`@python3 scripts/_ledger_lists.py --self-test`). Git auto-merged cleanly: worktree Makefile lines 507-541 carry all 8. `tests/progress-browser.js` is NOT wired into any make target (only reference outside tests/: META/dashboard-progress-2026-10-04/verify-publication.py:121, a log path).

## F3 (MEASURED) The 10 make-test-relevant Mac tests pass on this Linux machine
Method: `git archive sourcehut/main scripts tests dashboard/src dashboard/package.json Makefile` extracted into the unit dir (since deleted), tests/node_modules + dashboard/node_modules symlinked to the main checkout's, run with `run-hermetic.sh`. Output: `hermetic-runs.txt`, `run-*.out`.
All rc=0: deploy-browser-gate.py (15 tests), dashboard-browser-selection.js (9 checks), test-backup-offsite.py (14 tests, real git + rclone local backend; /usr/bin/rclone present), session-vitals-regression.py (13), envcheck-wrapper-regression.sh (30 checks, fake lake), push-dashboard-prerequisites.py (6), progress-api.mjs, progress-rendering.js, test-progress-observatory.py (26), header-stats-regression.mjs. Each < 1.5 s.
No BSD-only idiom bit: the shell test uses `mktemp -d "${TMPDIR:-/tmp}/x.XXXXXX"`, `wc -l < f | tr -d ' '`, plain `ln -s`; the python tests call `/bin/bash` (exists here).
Scope limit: run against THEIRS' tree, not the merged tree. OURS changed none of the scripts these tests read (OURS' script changes: _ledger_lists.py (new), axiom-stratification.py, detect-allsets-quantification.py, llm-narrative-synthesis.py, verify-docs-read.py), so the result carries over (INFERRED) except for dashboard/src/html/glossary.js (changed on both sides, auto-merged), which none of the 12 tests import directly.

## F4 (MEASURED) Full `make test` on THEIRS, on Linux: green, 9 s, writes one tracked file
Method: full `git archive sourcehut/main` into the unit dir (deleted afterwards), node_modules symlinked. Outputs: `make-test-theirs-full.out` (run 1), `make-test-theirs-full.run2.out` (run 2).
- Run 1 FAILED at the second step: `check-doc-freshness.py --self-test` -> "SELF-TEST FAILURES: heartbeats-stale: assertion failed. findings=0" (Makefile:509). Cause: `live_heartbeat_count()` reads `heartbeats.json` (scripts/check-doc-freshness.py:117-118), which is gitignored (.gitignore:152) and so ABSENT from any fresh worktree — including /home/mischa/projects/.physproof-merge-s913 (ls: no such file). This is not a Mac regression; it is a fresh-worktree artifact. It WILL make `make test` red in the merge worktree.
- Run 2 (after copying the main checkout's heartbeats.json in): rc=0, 9 seconds, "Test umbrella green".
- Files written: only `.honesty-self-test.json` (TRACKED; rewritten by scripts/test-honesty-detectors.py:426 via the `honesty-self-test` prerequisite). Everything else goes to mktemp dirs that are removed.
- Network / publish / emit: none. grep of every script and test in the `test:` recipe for curl/urllib/fetch/emit.sh/lake: the only hits are stubs (tests/end-session-deploy-notice.sh writes its own stub scripts/emit.sh in a throwaway repo; sync-universe-metrics.mjs uses https://example.test as a URL object only; push-dashboard-prerequisites stubs curl). No `lake` call (brute-prove --self-test exercises a pure function). One step launches a REAL headless Chrome: tests/import-overlay-regression.js (unchanged by both sides, standard flags since 3e520c71e, all requests intercepted). dashboard-browser-selection.js spawns dashboard-smoke.js with a puppeteer double that throws before any browser process.
- Needs: tests/node_modules (puppeteer 23.11.1) — ABSENT in the merge worktree (only dashboard/node_modules is symlinked there). Without it dashboard-browser-selection.js and import-overlay-regression.js die with "Cannot find module 'puppeteer'".

## F5 (MEASURED) Launch-flag audit of the Mac browser tests
Standard (docs/DASHBOARD-GUIDE.md:453-462): --no-sandbox --disable-setuid-sandbox --disable-dev-shm-usage --disable-gpu --use-gl=swiftshader; line 701 "All launches MUST include --use-gl=swiftshader".
- tests/dashboard-smoke.js (M): keeps all five flags (diff only wraps them in `launchOptions` and adds an installed-Chrome fallback used ONLY when the puppeteer cache is missing). On this machine `puppeteer.executablePath()` = ~/.cache/puppeteer/chrome/linux-131.0.6778.204/chrome-linux64/chrome and exists -> fallback branch not taken, behaviour unchanged. COMPLIANT.
- tests/dashboard-browser-selection.js (A): no real launch; asserts the swiftshader flag is still passed. COMPLIANT.
- tests/progress-browser.js (A): line 33 `const launch = { headless: true, args: ['--no-sandbox', '--disable-setuid-sandbox'] };` — MISSING --disable-dev-shm-usage, --disable-gpu, --use-gl=swiftshader. NON-COMPLIANT, same defect class as the 3e520c71e precedent. Exact fix text: progress-browser-launch-fix.md. Not executed (see F6).

## F6 (MEASURED by reading) Which tests touch network / live site
- tests/progress-browser.js: NOT hermetic even in "local" mode. Spawns `wrangler dev --port 18789` from dashboard/, reads tracked `.progress-observatory.json` and gitignored `.decl-index.json` (absent in the worktree) and `PhysProof/*.lean`, and at lines 74-78 proxies `/api/atlas/*` to `https://physproof.thisness.us` (live GET). `--url` mode drives the live site directly. Writes screenshots to /tmp/physproof-progress-browser. Not wired into make. Do not run blind.
- tests/dashboard-smoke.js: default mode spawns local wrangler dev on :8787; `--url https://physproof.thisness.us --skip-server` hits production (read-only). Writes PNGs into tests/ (gitignored, .gitignore:160). Run by scripts/deploy-dashboard.sh Layer 3, not by make test.
- All other ten: hermetic (F3).

## F7 (MEASURED) Tests on OURS that exercise Mac-changed scripts
`git grep` in main:tests/ for the nine script names: deploy-atlas-freshness.sh (deploy-dashboard.sh, refresh-dashboard-metrics.sh), push-dashboard-prerequisites.py (push-dashboard.sh, refresh-dashboard-metrics.sh), session-vitals-regression.py (session-vitals.py), dashboard-smoke.js / dashboard-mobile-audit.js (comments only). No test references envcheck, sync-heartbeats, backup-offsite, axiom-dependency-matrix or detect-allsets-quantification on OURS. The Mac line updated push-dashboard-prerequisites.py and session-vitals-regression.py itself; deploy-atlas-freshness.sh is unchanged and PASSED against THEIRS' deploy-dashboard.sh inside the green run 2 of F4. So no OURS test is left stale by the Mac script changes.
Tests THEIRS changed that exercise things OURS changed: none of the 12 read a file OURS changed, with one indirect exception — F8.

## F8 (MEASURED) Evidence AGAINST "start from OURS' file" being lossless: the Mac progress data names Mac-only declarations
`data/progress-evidence.json` (new on THEIRS, tracked, reviewed_revision f9793841f73b…) drives `.progress-observatory.json`, the /progress page and tests/progress-browser.js. Of its 36 declaration references (progress-evidence-refs.txt), four name declarations that exist ONLY on THEIRS in PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean:
  - `PhysProof.stones_theorem_forward_nativeBorel` (THEIRS :3199)
  - `PhysProof.BorelPVM.unitaryGroup_generator` (THEIRS :3161)
  - `PhysProof.BorelPVM.mem_unitaryGroup_generator_domain` (THEIRS :3172)
  - `PhysProof.UnboundedOperator.IsSelfAdjoint.eq_of_symmetric_extension` (THEIRS :3125)
`git grep` on main for each: no hit. All four are pinned to revision 3af4a3c40… so they are historical references (the builder's `resolve_ref` returns revision-pinned refs unchanged), but if the resolution takes OURS' StonesTheorem.lean and does not port these four under THESE names, the dashboard's reviewed evidence will point at declarations the merged tree does not contain. Every other reference exists on OURS, at different lines for three (stones_theorem_unconditional OURS :4155 / THEIRS :3639; BorelPVM.spectral_theoremB_operator in BorelGradeUnbounded.lean OURS :656 / THEIRS :401; stones_theorem_forward_borel_unconditional OURS :2292 / THEIRS :2421).
Consequence (INFERRED from tests/test-progress-observatory.py `test_reviewed_scope_is_stale_after_source_change_even_with_fresh_census`): after the merge the reviewed scope is older than the source, so regenerated panels report "stale" until data/progress-evidence.json is re-reviewed at the merged revision. tests/progress-browser.js asserts concrete content (`dividend-0-pure`, `landmark-4` containing constructive_yang_mills_existence_axiom, >10 cards, the source viewer showing stones_theorem_unconditional) and may fail on a stale report. UNCHECKABLE in this phase: needs a finished build, a fresh axiom census and wrangler.

## F9 (MEASURED) Side traps for the resolver
- `tests/node_modules/` and `node_modules/` ignore patterns have a trailing slash, so a SYMLINK named node_modules is NOT ignored: `git status` in the worktree already shows `?? dashboard/node_modules`. Never `git add -A` there.
- `.progress-observatory.json` is a new TRACKED generated file from the Mac line (regenerated by scripts/refresh-dashboard-metrics.sh:38). It is regenerable state stamped with the Mac source revision.
- THEIRS' session-vitals.py build verdict now needs `.build-clean-stamp`, `.last-build-output.exit`, `.last-build-output.target` (tests/session-vitals-regression.py BuildEvidence). scripts/lake-build.sh is not in THEIRS' changed list; whether the Linux build wrapper writes these three files was NOT checked here (outside tests/) — if it does not, the live build pill reads "unknown" after merge.

## TABLE
| test | new/mod | needs | wired into | linux verdict | post-merge command (from worktree root) | expected | safe in worktree |
|---|---|---|---|---|---|---|---|
| tests/deploy-browser-gate.py | new | python3, bash; reads scripts/deploy-dashboard.sh; fake node | make test | PASS measured | `python3 tests/deploy-browser-gate.py` | "Ran 15 tests … OK" | yes: tempdir only |
| tests/dashboard-browser-selection.js | new | node, tests/node_modules/puppeteer (no browser started) | make test | PASS measured | `node tests/dashboard-browser-selection.js` | "Browser selection: 9 checks passed" | yes once tests/node_modules is symlinked; os.tmpdir only |
| tests/test-backup-offsite.py | new | python3, git, rclone, /bin/bash | make test | PASS measured | `python3 tests/test-backup-offsite.py` | "Ran 14 tests … OK" | yes: fake HOME + local rclone remote in tempdir |
| tests/envcheck-wrapper-regression.sh | new | bash; copies scripts/envcheck.sh; fake lake | make test | PASS measured | `bash tests/envcheck-wrapper-regression.sh` | "envcheck wrapper: 30 checks passed (fake checker only)" | yes: mktemp dir, no Lean |
| tests/progress-api.mjs | new | node; imports dashboard/src/api/routes.js; in-memory KV | make test | PASS measured | `node tests/progress-api.mjs` | "PASS progress API: …" | yes: no I/O |
| tests/progress-rendering.js | new | node vm; dashboard/src/html/progress.js | make test | PASS measured | `node tests/progress-rendering.js` | "PASS: Progress rendering, …" | yes: no I/O |
| tests/test-progress-observatory.py | new | python3, git; imports scripts/build-progress-observatory.py | make test | PASS measured | `python3 tests/test-progress-observatory.py` | "Ran 26 tests … OK" | yes: tempdirs (set PYTHONDONTWRITEBYTECODE=1) |
| tests/progress-browser.js | new | node, puppeteer + Chrome, wrangler dev :18789, .progress-observatory.json, .decl-index.json, NETWORK (live /api/atlas GET) | NOTHING | NON-COMPLIANT launch flags; not run | after flag fix + build + regenerated report: `node tests/progress-browser.js` | "PASS Progress browser (local fixtures) …" — may fail on stale panels (F8) | NO: live network, wrangler, needs untracked generated inputs |
| tests/dashboard-smoke.js | mod | node, puppeteer + Chrome, wrangler dev :8787 (or --url live) | scripts/deploy-dashboard.sh Layer 3; `npm run smoke` | flags compliant; not run | `node tests/dashboard-smoke.js` (local) after the dashboard bundle is built | "All assertions passed." / "All hard assertions passed (N soft warning)" | only local mode, only after bundle build; never with --url in this phase |
| tests/header-stats-regression.mjs | mod (+3) | node vm; dashboard/src/html/client-app.js | make test | PASS measured | `node tests/header-stats-regression.mjs` | 6 PASS lines | yes |
| tests/push-dashboard-prerequisites.py | mod (+82) | python3, bash, mktemp; reads push-dashboard.sh, sync-heartbeats.sh, deploy-dashboard.sh, refresh-dashboard-metrics.sh; curl stubbed | make test | PASS measured | `python3 tests/push-dashboard-prerequisites.py` | "Ran 6 tests … OK" | yes: stubs, example.test only |
| tests/session-vitals-regression.py | mod (+100) | python3; imports scripts/session-vitals.py | make test | PASS measured | `python3 tests/session-vitals-regression.py` | "Ran 13 tests … OK" | yes |
| `make test` (whole) | Makefile auto-merged (7 Mac + 1 local line) | all of the above + heartbeats.json + tests/node_modules + Chrome | — | THEIRS: green in 9 s on Linux (after supplying heartbeats.json) | see actions A1-A3 | "Test umbrella green (gate, lifecycle and release-planning checks)" | yes with caveat: rewrites tracked .honesty-self-test.json |

DONE.
