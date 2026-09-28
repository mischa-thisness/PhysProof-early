# Session 912 continuation — 2026-09-28

This continuation starts from remote commit `b5dbc9c23`, separately from the
dirty local checkout at `8d5490baf`. The existing `JOURNAL/session-912.md` is
historical and will not be overwritten.

## Work tracking

- [x] Fresh full build of the original checkout: exit 0, 8755 jobs.
- [x] Diagnose false asynchronous environment-replay launch on macOS.
- [x] Repair detached launch and pass 37 real-wrapper/fake-checker checks.
- [x] Independent review of the replay repair: no actionable findings.
- [x] Compile the baseline spectral-calculus module; consolidate remaining
  baseline work into the final build to avoid duplicate dependent rebuilds.
- [x] Prove and compile strong bounded convergence of `offDiagOpB`.
- [x] Check independent concrete controls and a deliberately false limit.
- [x] Review final proof: no actionable findings.
- [x] Finish full build of the final source: 8760 jobs, exit 0.
- [x] Run fresh `lean4checker` replay attempts on unchanged artifacts and
  record their outcome: both bounded attempts timed out without a verdict.
- [x] Regenerate copied compiler metadata rejected by Atlas's timestamp
  freshness gate: full build exit 0, 8760 jobs; zero stale/missing ileans.
- [x] Complete the standard deployment gates and record the result: exit 0,
  six live API routes verified, live Atlas and theorem detail match locally.
- [x] Record final build, replay and deployment evidence in the journal and
  machine-readable validation record.
- [x] Complete the user-requested unrestricted replay on the regenerated
  artifacts: exit 0, CLEAN, all 450 modules; stable fingerprint confirmed.

## Preserved context

The original checkout contains pre-existing portability and runtime-state
changes. Those changes are outside this branch. This worktree also exposes a
pre-existing case collision between `META/s912-unbounded-scope/PLAN.md` and
`plan.md`; its apparent modification is excluded from every commit here.

The original session startup used cached build evidence and reported replay
as started even though the `setsid` executable was unavailable. A completed
build and a completed replay are separate pieces of evidence.

## Evidence collected so far

- Original fresh build: `/tmp/physproof-session-912-fresh-build.log`; wrapper
  exit sidecar 0; `Build completed successfully (8755 jobs)`.
- Newer baseline: `/tmp/physproof-session-912-latest-baseline.log`; deliberately
  interrupted with SIGINT (exit 130) after the spectral-calculus artifact was
  available. This partial run is not a passing full build.
- Launcher regression reproduced before repair: the parent printed STARTED,
  but the detached child never completed.
- Repaired wrapper: `envcheck wrapper: 37 checks passed (fake checker only)`;
  shell syntax, whitespace checks and independent review passed.
- Script suite: all checks before the final browser fixture passed after
  generating the ignored `heartbeats.json` from tracked source. The final
  fixture passed separately after cloning the existing local Puppeteer and
  esbuild dependencies. No package installation was needed.
- Replay repair committed as `18dee3a11`; hooks ran successfully.
- The production strong-convergence module build passed with both inline
  examples and no-sorry/pure-kernel guards: 2718 jobs, exit 0. Its superseded
  scratch draft was removed before the final full build.
- Final test umbrella rerun: exit 0, `Test umbrella green (gate, lifecycle
  and release-planning checks)`; `/tmp/physproof-session-912-tests.log`.
- Source audit: exit 0, no severity-tagged findings; 36 informational axiom
  traces. `/tmp/physproof-session-912-audit.log`.
- Sorry documentation gate: exit 0; 39 total, 32 permanent exemptions,
  7 NOTE-documented, zero bare. `/tmp/physproof-session-912-sorry-docs.log`.
- Executed proof controls: extracted positive proof exit 0, independent
  Dirac-model checks exit 0, negated-limit mutant exit 1 at the intended final
  norm-limit mismatch. `proof-controls.json` records the runner's result.
- Full final build: `/tmp/physproof-session-912-final-build.log`, exit 0;
  8760 jobs. Root checks found zero errors in 12970 declarations plus 14549
  automatically generated declarations. All six linters passed.
- Strict close-out build guard passed; no scratch library modules or
  source-less build artifacts remain. Actual replay was then launched with
  `--async --force`, one checker worker, against this finished artifact tree.
- Proof and controls committed as `c5af87e11`; hooks ran successfully. The
  subsequent scan/classifier refresh leaves all admission records, statuses
  and headline counts unchanged; it updates the module's catalogue text.
- First actual replay: one worker, 900-second limit; TIMEOUT/NOT VERIFIED,
  no cache created. Log: `/tmp/physproof-session-912-replay-attempt-1.log`.
  Second run: two workers, 1800-second limit, started after checking 44%
  memory availability. It also timed out, left no result cache and removed
  its pidfile. Log: `/tmp/physproof-session-912-replay-attempt-2.log`.
- Source branch `codex/session-replay-strong-convergence` pushed successfully.
  Heartbeat 674 published and independently read back from the live API:
  direct HTTP 200, expected title and `latest_label: "674"`.
- Heartbeat 675 published and independently verified live, then both entries
  and their signals committed/pushed as `c3890f003`.
- Metadata recovery full build: exit 0, 8760 jobs; all 353 affected metadata
  files regenerated, zero stale/missing ileans, tested source hashes unchanged.
  The existing scan-check module completed in 3588 seconds. Strict close-out
  guard passed again. Log: `/tmp/physproof-session-912-metadata-build.log`.
- Standard deployment retry: exit 0; 450 Lean files and 843 journals synced,
  session 912 verified, six live API routes passed. Atlas hash
  `7b5b615df0e9`, 11926 nodes, 358919-byte gzip binary. Live node 2268 equals
  the generated strong-convergence detail. Replay was still unverified at
  publication; the subsequent completed run is recorded below.

## Completed replay follow-up and trust scope

After the explicit request to perform a full replay, the canonical checker
ran with `--force`, one worker and `ENVCHECK_TIMEOUT=0`. It exited 0 and
reported **CLEAN, 450 modules** at `2026-09-28T22:37:26Z`. The wrapper's
before/after artifact fingerprints matched, and a subsequent cache lookup
confirmed that the current artifacts still match that completed verdict.
The earlier timeouts remain historical attempts, not passing results.

The receipt is `full-replay.json`; exact output is `full-replay.txt`.
All project modules and their stored private declarations were in scope.
The checker uses Lean's own kernel, skips unsafe/partial declarations and
loads external dependencies as imports. Existing axioms, including native
decision axioms and `sorryAx`, remain assumptions. Native computations are
not rerun, and this result does not change any proof's trust grade.

## Scope of the proof

For uniformly bounded measurable complex functions converging pointwise,
their Borel spectral integrals converge in norm on each fixed Hilbert-space
vector. The proof uses subtraction, the existing norm-square identity and
scalar dominated convergence against the finite scalar spectral measure.
It adds no axiom, retires no sorry, and does not assert operator-norm
convergence or complete Stone's theorem.
