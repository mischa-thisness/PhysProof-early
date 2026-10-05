# X1 — Mac line's scripts/, Makefile, data/ — code review (READ-ONLY)

Refs: BASE 93871365e, OURS main fa82c1040, THEIRS sourcehut/main bcf4c0c76.
THEIRS copies: X1/theirs/ (scripts), X1/theirs/tests/ (the tests the new Makefile lines call).

## F0 static checks (MEASURED)
- `bash -n` OK on THEIRS backup-offsite.sh, deploy-dashboard.sh, envcheck.sh, push-dashboard.sh, refresh-dashboard-metrics.sh, sync-heartbeats.sh.
- `python3 -m py_compile` OK on THEIRS axiom-dependency-matrix.py, build-progress-observatory.py, detect-allsets-quantification.py, session-vitals.py.
- macOS-ism grep (stat -f, sed -i '', date -v, gtimeout, /Users/, homebrew, launchctl, pbcopy, shasum, Darwin, uname) over THEIRS scripts: only two hits, both GNU-first fallbacks that pre-date BASE
  (deploy-dashboard.sh:287 `stat -c '%a' ... || stat -f '%Lp'`, push-dashboard.sh:1233 `stat -c%s ... || stat -f%z`). No hits in the 9 tests.
- Mac-side portability edits are all GNU-compatible: `mktemp /tmp/x-XXXXXX` (suffix dropped; BSD mktemp needs trailing X's), `grep -oE '[0-9]+ ...'` for `grep -oP '\d+'`, `date -u '+%Y-%m-%dT%H:%M:%SZ'` for `date -Is`, python fingerprint for `stat -c`/`find -printf`.

## F1 backup-offsite.sh — FAILS CLOSED ON THIS MACHINE AS CONFIGURED (MEASURED)
Commit 3af4a3c40. Changes: (a) project key derived from checkout path, memory dest `$REMOTE/memory` -> `$REMOTE/memory/$PROJECT_KEY`, plans dest `$REMOTE/plans` -> `$REMOTE/plans/$PROJECT_KEY`;
(b) `rclone sync` -> `rclone copy` everywhere (remote-only files no longer deleted; docs mirror too); (c) the script no longer `git add -A && git commit`s the memory/plans repos;
(d) the `gdrive:` remote-configured precheck is deleted (REMOTE is now overridable via PHYSPROOF_BACKUP_REMOTE); (e) NEW preflight: global `~/.claude/plans` is only backed up via an explicit manifest
`$CONFIG_DIR/projects/$PROJECT_KEY/backup-plans.list` unless `$PROJECT_DIR/.claude/plans` exists or PHYSPROOF_BACKUP_PLANS_DIR is set; (f) rclone timeouts/retries added; docs_sync now propagates rclone failure (was unchecked under `-q`... it was `set -e` covered) .
Probe: X1/probe-backup-preflight.sh (variable block + preflight_light only, no rclone), output X1/probe-backup-preflight.out:
  PROJECT_KEY=-home-mischa-projects-PhysProof  MEM_REMOTE=gdrive:PhysProof-Backup/memory/-home-mischa-projects-PhysProof
  PLANS_FILES=/home/mischa/.claude/projects/-home-mischa-projects-PhysProof/backup-plans.list
  "backup-offsite: project plans manifest missing or unreadable" -> exit 1
Measured facts behind it: `/home/mischa/projects/PhysProof/.claude/plans` absent; the manifest absent; `~/.claude/plans` exists (4 entries, is a git repo); memory dir exists (git repo).
Consequence: preflight runs BEFORE the memory copy, so under `set -e` `--light`, `--full` and `--auto` all exit 1 before copying anything: no memory backup, no weekly repo bundle.
AUTOMATIC TRIGGERS on this machine (MEASURED): systemd user timer `physproof-backup.timer` -> `ExecStart=/usr/bin/bash /home/mischa/projects/PhysProof/scripts/backup-offsite.sh --auto` (next run Mon 2026-10-05 00:58 MDT), and
scripts/end-session.sh:1967 `timeout 180 bash scripts/backup-offsite.sh --light` (non-blocking, prints "OFF-SITE BACKUP FAILED"). Both run the main checkout's file, i.e. THEIRS' version as soon as the merge lands on main.
Not a silent weakening (it fails loudly), but the Linux seat loses ALL off-site backup until the owner supplies the manifest or the env var. The old flat `memory/` and `plans/` remote corpora are left in place (copy never deletes) and stop being updated.
tests/test-backup-offsite.py run on Linux against the THEIRS copy with HOME/rclone redirected to tmp: 14 tests OK (X1/run-test-backup-offsite.out).
Verdict: TAKE-THEIRS (no textual conflict; OURS did not touch it) + OWNER action (manifest) — see owner_decisions.

## F2 envcheck.sh (MEASURED unless marked)
Commits 74ab2846f / 3af4a3c40. Changes: python fingerprint (adds .olean.server/.olean.private, st_ctime_ns, version tag "envcheck-fingerprint-v2-split"); `verdict_exit` — non-summary callers now get exit 1 on a CACHED non-CLEAN verdict (was exit 0: gate STRENGTHENED);
`--num-workers=$ENVCHECK_WORKERS` with default 1; grep -oE; UTC timestamp; `|| true` only around a diagnostic print pipeline (not a verdict path).
- Gate strength: stricter. `make envcheck` (Makefile:721) now fails on a cached failure. start-session.sh:860 uses `--summary --async ... || echo` (summary keeps exit 0), superend-session.sh:353 `|| echo "(envcheck skipped)"` (pre-existing swallow, unchanged).
- Linux: the local checker (.lake/lean4checker, 91a7f0e) supports the flag: Main.lean:84 "Use `--num-workers=N` to control parallelism (default: 8)". So THEIRS changes the EFFECTIVE worker count on Linux from 8 to 1.
  INFERRED risk: the replay measured ~360 s here at 8 workers (project memory note); at 1 worker it may exceed ENVCHECK_TIMEOUT=900 (make envcheck / make integrity) -> "TIMEOUT ... NOT a verdict" -> exit 1. UNCHECKABLE in this phase (running the replay is a 48 GB lifecycle action and rewrites .envcheck-result).
  tests/envcheck-wrapper-regression.sh:51 pins the default (`grep -q -- '--num-workers=1' checker-args`), so changing the default needs the test changed with it.
- Cache: the fingerprint format changed, so the existing .envcheck-result (line 1 `0a2cbd39...`, "CLEAN (449 modules verified)", 2026-09-29) can never match again: first post-merge envcheck is a full replay (needed anyway — Lean changed).
- tests/envcheck-wrapper-regression.sh run on Linux against THEIRS copy (fake lake, tmp dir): "30 checks passed", exit 0 (X1/run-envcheck-wrapper-regression.out).
Verdict: TAKE-THEIRS; worker default is a risk with a no-code mitigation (`ENVCHECK_WORKERS=8 make envcheck`), optional patch X1/patches/envcheck-workers-linux.patch.

## F3 detect-allsets-quantification.py — the one conflicted script (MEASURED)
- Scanner semantics (OURS lines 325-335, 462-468): only `axiom` declarations are scanned; a name found in KNOWN_LEGACY / TRIAGED_S739 is reported as known/triaged, anything else is NEW. A registry entry for a retired axiom is therefore DORMANT (never matched). `allsets-lint` (Makefile:1469) runs without `--gate`, so neither choice changes an exit code today.
- THEIRS made two edits: (1) DELETED the KNOWN_LEGACY entry `stones_theorem_bijection_nontrivial_axiom` (non-conflicting hunk — the worktree auto-merge silently took the deletion: diff OURS vs worktree-with-ours-hunk = exactly those 2 lines);
  (2) REWROTE the TRIAGED_S739 note for `mathlib_debt_spectralMeasure_vanishes_off_spectrum` (the conflict).
- OURS (583967c08) APPENDED to that same note ("s913: RETIRED — now a theorem ... entry kept dormant ...") and left the Stone entry untouched, with its now-stale text "(stretch target only)" (OURS retired Stone later, in b17079352).
- Both sides: `theorem stones_theorem_bijection_nontrivial_axiom` (main StonesTheorem.lean:3723, THEIRS :3271) and `theorem mathlib_debt_spectralMeasure_vanishes_off_spectrum` (main ItFromBitBridge.lean:524, THEIRS :461).
- File convention (OURS lines 127-132, spectral_theorem_axiom): retired axioms keep a dormant entry with a retirement note. THEIRS' deletion departs from it; OURS' stale note also departs from it.
- The three lemma names OURS' note cites exist on main (BorelGradeUnbounded.lean:1283, :1779, :1792). THEIRS' note cites `BorelSpectralSupport` (file exists only on THEIRS: PhysProof/Analysis/UnboundedOperator/BorelSpectralSupport.lean).
- HYPOTHESIS TEST: holds with one refinement. Starting from OURS is right, but OURS itself carries a stale Stone note, and the auto-merge (not OURS) silently dropped that entry. Neither side's text is the right final text.
- RESOLVED FILE: X1/resolved/scripts/detect-allsets-quantification.py = OURS + (a) Stone entry kept, note rewritten as RETIRED/dormant on both seats; (b) OURS' vanishes note + one appended s913m sentence carrying THEIRS' distinct content (independent proof via BorelSpectralSupport; "all-sets measure is a GIVEN hypothesis; ... does not assert its general existence").
  py_compile OK; no conflict markers; `--self-test` -> "SELF-TEST PASS (5/5 fixture verdicts)" exit 0; live run against OURS' PhysProof tree (report written inside X1/resolved/) -> known 2+2, triaged 4+6, NEW 1 structure (JointSpectralMeasureB — same as the committed report on both sides), exit 0.
  Diffs: X1/resolved/diff-vs-OURS.txt, diff-vs-THEIRS.txt.
  CAVEAT for the resolver: sentence (b) names BorelSpectralSupport; if the Lean units decide not to keep that file, delete the sentence beginning "s913m (Mac line, 2026-09-27)" up to "scalar measure support, and all-sets projection monotonicity). " and keep the GIVEN-hypothesis sentence.

## F4 Makefile (MEASURED)
Auto-merged, no markers. Worktree vs OURS = exactly THEIRS' 7 added `test:` lines; OURS' `_ledger_lists.py --self-test` line retained. No duplicate targets (`uniq -d` -> only `.PHONY:`). INTEGRITY_CHECKS line byte-identical to OURS (THEIRS did not touch it). All 7 newly called test files exist in the worktree.
`make test` is not called by any hook or by end-session (end-session.sh:463 says so). Verdict: TAKE worktree result.
New test lines run on Linux against THEIRS' copies (tmp-only fixtures, no network, no real scripts executed): test-backup-offsite 14 OK; envcheck-wrapper-regression 30 checks; deploy-browser-gate 15 OK; session-vitals-regression 13 OK; push-dashboard-prerequisites 6 OK; test-progress-observatory 26 OK; dashboard-browser-selection 9 checks (NODE_PATH=main tests/node_modules); axiom-dependency-matrix --self-test 9 cases. Outputs: X1/run-*.out.
NOT run: tests/progress-api.mjs, tests/progress-rendering.js (import dashboard/src from the tree; belong to the dashboard unit).

## F5 push-dashboard.sh / refresh-dashboard-metrics.sh / build-progress-observatory.py / data/ (MEASURED unless marked)
- refresh-dashboard-metrics.sh gains `python3 scripts/build-progress-observatory.py --output .progress-observatory.json || exit $?`; push-dashboard.sh then `open('.progress-observatory.json')` (hard fail if absent or schema_version != 1) and adds payload key `'progress'` (stored by the worker under KV key "progress-observatory", routes.js:600). New published content; same destination, same credentials path. No hook calls push-dashboard.
- `.progress-observatory.json` is TRACKED on THEIRS (generated, carries generated_at) -> one more regenerable tracked file dirtied by every dashboard sync. Not gitignored.
- Gate strength: `_build_status_from_disk` no longer trusts env BUILD_STATUS=clean or the shell default 'unknown'; 'clean' needs `.last-build-output.exit`==0 AND `.build-clean-stamp` newer than every Lean/lake input. STRICTER, degrades to 'unknown' (a displayed value), never to a failure. Callers that pass BUILD_STATUS=clean (start-session.sh:1096, superend-session.sh:906, doc-freshness-guard.sh:64) keep working. On this machine the stamp is from 2026-09-29 11:32, so the dashboard will read 'unknown' after the merge until a full `scripts/lake-build.sh` — the honest state.
- build-progress-observatory.py executed READ-ONLY on Linux from my copy with `--root <merge worktree> --output X1/progress-observatory.mergeworktree.json`, GIT_OPTIONAL_LOCKS=0: exit 0 in 12 s. Result: dividends=1 available (stone-914, 261de203b..3af4a3c40), every other panel 'stale' (annotation_status stale: reviewed_revision f9793841f != current sources; census stale; .ilean coverage 0 in the worktree). So the new required step does not crash here and does not need Mac-only evidence files; it reports stale instead. Fail-closed-as-stale, not as error.
- The comparison panel resolves Mac commits by hash (261de203b, 3af4a3c40, f9793841f — all ancestors of THEIRS) and pins them with `historical_census_review` hashes: this REQUIRES the merge to keep Mac history (the standing decision). A squash would turn the panel 'unavailable'.
- data/progress-evidence.json names 34 distinct PhysProof declarations. Resolved against both trees with the script's own inventory (X1/evidence-name-resolution.out): 30 exist in both with identical file and identical signature hash; 4 exist ONLY on THEIRS, all in StonesTheorem.lean:
    PhysProof.stones_theorem_forward_nativeBorel                                  (/scope_gains/0/source)
    PhysProof.BorelPVM.mem_unitaryGroup_generator_domain                          (/scope_gains/1/source)
    PhysProof.BorelPVM.unitaryGroup_generator                                     (/scope_gains/1/supporting_sources/0)
    PhysProof.UnboundedOperator.IsSelfAdjoint.eq_of_symmetric_extension           (/scope_gains/1/supporting_sources/1)
  CROSS-UNIT: if the StonesTheorem resolution (OURS canonical) does not port these four under these exact fully-qualified names, data/progress-evidence.json must be edited to the surviving names, or two scope_gains rows stay 'unknown' forever. This is a concrete place where "OURS canonical" silently breaks a Mac artifact.
- After the merge every annotation panel is 'stale' until `reviewed_revision` in data/progress-evidence.json is re-pinned to a commit whose Lean sources equal the merged tree. That field asserts a human/agent review; re-pin only after re-reviewing (follow-up, not a merge-resolution edit).
- data/experiment-benchmark.json: only the `generated` timestamp differs; regenerable; either side.

## F6 session-vitals.py (MEASURED)
get_build_status rewritten: no longer returns "clean" merely because a build trace file exists (old fallback) — needs the same stamp/exit evidence as F5. STRICTER, returns 'unknown'/'broken', never raises (OSError/ValueError caught). Only consumer: emit.sh:377 (`2>/dev/null`). verify-docs-read.py (changed by OURS) only cites session-vitals' session-id derivation in a comment (lines 67, 77) — untouched by THEIRS. Regression test 13/13 on Linux. TAKE-THEIRS.

## F7 axiom-dependency-matrix.py (MEASURED)
Replaces raw `/-`/`-/` counting with `detect-kernel-trust-extension.split_code_and_prose` (helper identical on BASE/OURS/THEIRS; OURS' axiom-stratification.py:51 uses the same helper). Removes false positives from multi-line diagnostic strings; self-test grows 8 -> 9 cases, passes on Linux. Output file/keys unchanged (.axiom-dependency-matrix.json). No overlap with OURS' _ledger_lists.py. TAKE-THEIRS.
Side observation (for the MathLibDebt unit): OURS' ledger parser (`axiom-stratification._load_ledger_list`) reads mathlibDebtItems = 56 at BASE, 54 on OURS, 55 on THEIRS, no scan/line disagreement warning on any. OURS removed {stones_theorem_bijection_nontrivial_axiom, mathlib_debt_spectralMeasure_vanishes_off_spectrum}; THEIRS removed only the Stone name — THEIRS still lists mathlib_debt_spectralMeasure_vanishes_off_spectrum as debt although THEIRS made it a theorem. Supports "start from OURS" for that list. (X1/ledger-parser-cross-check.out)

## F8 deploy-dashboard.sh (MEASURED by reading + fixture test; live smoke UNCHECKABLE)
Layer 3 is now a positive-evidence gate: needs exit 0, >0 PASS, 0 FAIL, 0 FATAL, exactly one completion line, and exactly one PASS line for each of #app-shell/#header/#content; a missing puppeteer/runner now FAILS (was "skipped" = pass). Old code ignored PUPPETEER_EXIT and passed "0 passed, 0 failed". STRICTER. Deploy target, credentials, upload logic: unchanged.
Linux: tests/node_modules/puppeteer 23.11.1 present, cached Chrome present (/home/mischa/.cache/puppeteer/chrome/linux-131.0.6778.204), so the new branch in tests/dashboard-smoke.js (system-Chrome fallback) is not taken here.
RISK: previously a non-core hard FAIL in the production smoke run was tolerated; now it makes `make deploy` exit 2 AFTER the upload. Whether the smoke run is fully green from this machine is UNCHECKABLE in this phase (needs a browser run against production). Precedent 3e520c71e hit exactly this class.
No hook runs deploy. TAKE-THEIRS.

## F9 sync-heartbeats.sh (MEASURED)
Only adds failure handling for the auth-header temp file (exit 1 + log instead of continuing). TAKE-THEIRS.
PUBLISH-SURFACE NOTE (pre-existing, not a Mac change): .githooks/post-commit backgrounds extract-heartbeats.py, extract-heartbeat-signals.py and sync-heartbeats.sh whenever a commit changes heartbeats.md and the content hash differs from .sync-heartbeats.last-hash. The merge commit WILL change heartbeats.md (it is conflicted). In the merge worktree there is no .env -> "SKIP missing-creds" (nothing published) but the two extractors still rewrite heartbeats.json / .heartbeat-signals.json in that worktree. If the merge commit is created in, or later committed on top of in, the main checkout (which has .env), the unioned heartbeats are pushed live automatically. A fast-forward of main fires no post-commit hook.

## F10 CODEX branch (d9a7e1e9b) touches my files (MEASURED)
`git diff --stat b5dbc9c23 d9a7e1e9b -- scripts Makefile data tests`: scripts/envcheck.sh (+58/-23 incl. tests), tests/envcheck-wrapper-regression.sh (+107), data/experiment-benchmark.json (timestamp).
THEIRS' envcheck.sh is byte-identical to b5dbc9c23's, so CODEX = THEIRS + commit 18dee3a11 "launch environment replay portably on macOS": the `--async` child is detached with python `subprocess.Popen(start_new_session=True, close_fds=True)` instead of `nohup setsid ... 8>&-`, logs to a new `.envcheck.log` (NOT gitignored), runs without `--summary`, and reports LAUNCH FAILED with exit 1.
3-way (base b5dbc9c23, THEIRS, CODEX) merges with 0 conflicts and passes bash -n (X1/codex/merged-theirs+codex.sh). Linux has setsid, so this fix is not needed here; it is Linux-safe if taken. Whether CODEX is merged at all is outside this unit.

## Per-file verdicts
| file | verdict |
|---|---|
| scripts/detect-allsets-quantification.py | HAND-MERGE -> X1/resolved/scripts/detect-allsets-quantification.py |
| Makefile | TAKE worktree auto-merge (OURS + THEIRS' 7 test lines) |
| scripts/axiom-dependency-matrix.py | TAKE-THEIRS |
| scripts/build-progress-observatory.py (new) | TAKE-THEIRS |
| scripts/refresh-dashboard-metrics.sh | TAKE-THEIRS |
| scripts/push-dashboard.sh | TAKE-THEIRS |
| scripts/session-vitals.py | TAKE-THEIRS |
| scripts/sync-heartbeats.sh | TAKE-THEIRS |
| scripts/deploy-dashboard.sh | TAKE-THEIRS (risk F8) |
| scripts/envcheck.sh | TAKE-THEIRS; optional NEEDS-FIX X1/patches/envcheck-workers-linux.patch (Linux default 8 workers; test adjusted; patched copy passes 30/30 here; `git apply --check` OK on the worktree) |
| scripts/backup-offsite.sh | TAKE-THEIRS, but it exits 1 on this machine until the owner supplies the plans manifest (F1) |
| data/progress-evidence.json (new) | TAKE-THEIRS; 4 names depend on the StonesTheorem resolution (F5) |
| data/experiment-benchmark.json | either (timestamp only); regenerate |
| scripts/_ledger_lists.py, axiom-stratification.py, llm-narrative-synthesis.py, verify-docs-read.py | OURS-only, worktree == OURS |

## UNCHECKABLE
- envcheck wall-time at 1 worker on this machine (replay forbidden in this phase).
- Production Puppeteer smoke under the stricter Layer 3 from this machine.
- Remote state of gdrive:PhysProof-Backup (whether the Mac seat already wrote memory/<key>/ there) — no rclone call made.
- tests/progress-api.mjs and tests/progress-rendering.js on the merged tree.
