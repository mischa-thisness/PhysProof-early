# Session process audit and repair

Date: 2026-10-13. Author: Codex and three independent review workers.
User scope: audit and improve the entire `make session` process, including briefing, governance and supporting scripts.

## Result and ownership

The candidate branch is `codex/session-process-audit`, in
`/home/mischa/.codex/worktrees/session-process-audit/PhysProof`.
It starts at fetched `origin/main` commit `f965fdf8438e21d9178a0a6d2ea298c49b904fdf`.
The tested source commit is `9fef4b99e84a9bb39c68e66b45213ed249fc2a8a`;
subsequent report-only commits retain the source hashes in `source-receipt.json`.
There are 41 changed source/document/test files, plus committed audit evidence.

No investigation session was reserved. Canonical session files, Lean statements,
proof-count policy, main and deployment were not modified. All source work used
claimed worktrees, normal hooks and signed commits. The designated integrator
still owns integration and production validation.

## Reproduced problems and changes

| Area | Repair and meaningful controls |
| --- | --- |
| Lifecycle ownership | Startup, end, superend, loop, parallel and mutating Make wrappers refuse worker/linked checkouts before side effects. Inherited Git redirections cannot disguise the location or survive across Make recipe shells. A large-environment negative control catches the `grep -q`/SIGPIPE bypass. |
| Core failures | Failed sorry/reference/signature/contagion checks stop closeout before learning, commit and publication. Superend enforces continuity and propagates commit/push/replay failures. Warm mode requires unchanged inputs, including the root module. |
| Loop and startup state | Typed loop-state parsing preserves invalid evidence, rejects incomplete/future state and cannot execute injected shell values. Failed/degraded cold startup cannot announce readiness. Startup failure markers describe actual failed exits, preserve prior evidence during composition, and clear only after success. |
| Parallel startup | The wrapper now uses canonical startup and its session number, preserves the full briefing, and writes a separate atomic assignment supplement. It requires cooperative path claims and reviewed commits. |
| Briefing evidence | Missing build evidence remains unverified; disk logs are identified as historical. Helpers run in their checkout and report crashes/timeouts/nonzero statuses. Direct composition cannot consume an unrelated fixed `/tmp` scanner cache. Sidecars write atomically, malformed stores are diagnosed, and current documentation/continuity requirements replace obsolete quotas. |
| Briefing dependencies | Regime production finishes before governance reads its state; self-audit runs after producers. Informational detector exits 1/2 are accepted only with fresh, matching JSON and capsule output. A failed invocation cannot recycle an old successful regime. A delayed producer reproduces the former inconsistent capsules. |
| Ingestion and dispatch | Ingestion requires dated same-session evidence. The hook uses the calling transcript; missing or inconsistent evidence remains explicitly UNVERIFIED under the existing advisory policy. Both met/unmet contracts are tested through the actual verifier, including topic routing and stats isolation. The obsolete HOME-discovery Make self-test was replaced. |
| Governance | Proposal transactions lock through read/modify/write and generate collision-free IDs; 20 simultaneous writers retain all entries. Malformed queues fail closed. Directive parsing retains active multiline amendments, journal order is numeric, and missing evidence is not converted to clean/zero. Meta-review dry runs do not write, JSON output stays machine-readable, and due-date checks work. |
| Governance ordering and time | Startup waits for producers and exposes failures with per-run logs. Closing runs temporal, directive, meta-review and state in dependency order. Make dependencies preserve this under parallel execution. Temporal history uses actual dated session-end events, not activity-log mtime. |
| Daemons | Launcher, supervisor and both producers share exact interpreter/script/checkout identity matching. Foreign PIDs and command-line mentions are not targets. Signal errors and surviving duplicates cannot report success. Sysmetrics must supply its post-lock PID receipt; a process waiting on its lock is not ready. Restart waits for launch and current health. An actual copied producer under a held flock reproduced the ten-second failure. |
| Quick workflow | Staged-diff inspection errors stop before commit, hook refusal stops before push, and failed origin push stops before mirroring. |
| Freshness checker | Self-tests use disposable deterministic evidence while retaining the independent 22-dimension source contract. Missing runtime evidence now displays UNVERIFIED rather than fresh, while historical exemptions remain exempt. |
| Repeatable audit | `make audit-session` checks every Python/shell/JavaScript file under `scripts/`, including archives, without executing project scripts. It records hashes and a static reference map. `make test-session` runs the focused isolated regressions; new tests are also wired into `make test`. |

## Validation and evidence

- `make test-session`: PASS, 302 Python tests across 21 suites, plus 38 shell checks.
  See `test-session-final.json` and `test-session-final.log`.
- Script inventory: PASS, 369 scripts and 241 scripts in the textual lifecycle reference map.
  `script-inventory.json` records checker results and individual SHA-256 values.
- `make docs-gate-selftest`: PASS, 15 dispatch controls, including actual verifier/transcript cases.
- Freshness algorithm self-test: PASS, 22 fixtures; six separate controls cover absent evidence,
  source-contract mutation, a disabled detector and historical exemptions.
- Browser selection: PASS, nine controls. Session-continuity browser and import-overlay regressions:
  PASS after exposing the existing local test/dashboard dependencies in the disposable clone.
  See `browser-rechecks*.json` and logs. No production service was contacted.
- New failure controls were run against old behavior, including proposal concurrency, lifecycle failures,
  briefing races, daemon signal/readiness defects and the large-environment guard. Track-specific
  reports preserve before/after results rather than inferring correctness from passing syntax.
- `git diff --check` and normal commit hooks passed. Candidate commits are signed.

The full `make test` result is recorded separately in `make-test-final.json`.
It is **not green**: `tests/header-stats-regression.mjs` reports
`C3: updateRelativeTimes ... refreshLiveActivity is not defined`.
This failure also appeared in the earlier broader run. The test, all three imported
client modules and deployment script are byte-identical to the starting commit;
`source-receipt.json` records the matching Git blobs. It is outside this lifecycle
repair, and is retained as an unresolved dashboard test failure rather than silently
changing or suppressing the test. The later import-overlay test was run separately
and passed. Earlier missing Puppeteer/esbuild failures were fixture dependencies;
rechecks with the existing dependencies passed.

Broad tests ran in disposable clone
`/home/mischa/.cache/physproof-session-suite-uyja7cin`, without project credentials.
Its generated report/glossary files are test output, not canonical changes.
`make-test-remainder.json` is an explicit continue-after-failure inventory, not a
successful umbrella run. Source identities, actual statuses and dependency paths
are recorded alongside the logs.

## Integration handoff

The aggregate candidate contains these reviewed worker commits:

- Briefing: `5f1be49afc300e802d05669b01f98203f6caa072`, branch `codex/session-briefing-audit`.
- Governance/evidence: `dc669b40fb692e6b79132fe26925ba10917f1c0c`, branch `codex/session-governance-audit`.
- Lifecycle: `6ced9878ed45350a4c3126adadad08321661e218`, branch `codex/session-lifecycle-audit`.

Their branches are pushed and claims submitted. Root submission covers
`session-process-audit-2026-10-13`, `session-daemon-audit-2026-10-13`,
`session-daemon-producers-2026-10-13`, and `session-doc-freshness-audit-2026-10-13`.
Worker claim IDs and scope evidence remain in the cooperative registry. Tokens are
private Git metadata and are not part of this report.

The integrator should use the exact submitted aggregate SHA, preserve current
canonical generated stores, resolve any later upstream overlap, and run the
repository's build/smoke and exact-source verification before main/publication.
Claims should be closed only after verified landing; keep all worktrees until
owner-reviewed cleanup.

## Limits

The location guard is cooperative, not integrator authentication, a universal
lifecycle lease, or cross-machine fencing. Direct lifecycle invocations are not
universally serialized. Warm-cache timestamps remain local evidence.

The 369-file audit proves syntax, not every script's runtime semantics. Textual
references include comments and do not model dynamic dispatch. Behavioral tests
exercise real code with controlled fixtures; builds, LLMs, network services and
publication are stubbed where necessary. Full successful production `make session`,
Lean build, closeout, deployment and public readback were not run by this worker.
This audit does not certify every advisory scanner or heuristic, and the broader
suite's dashboard failure remains visible.
