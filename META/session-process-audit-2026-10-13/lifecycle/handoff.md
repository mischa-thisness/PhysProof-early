# Lifecycle audit and fixes

Author: Codex lifecycle audit worker. Investigation: session-process-audit-2026-10-13.
Base: `f965fdf8438e21d9178a0a6d2ea298c49b904fdf` (fetched `origin/main`).
Branch: `codex/session-lifecycle-audit`. No session assigned; no global lifecycle
was run in the project checkout. All lifecycle executions below used disposable
fixture repositories with external commands replaced by local stubs.

## Changes and reproduced defects

- Startup, ordinary closeout, superend, loop mutations and parallel startup now
  reject worker branches, linked checkouts (even on main), and explicit worker
  roles before their first write. The shared helper checks checkout location
  and branch, scrubs inherited Git redirection/configuration variables, and
  requires the script checkout to match measured root/common directory. It does not authenticate the named integrator or supply a lease.
- Cold loop startup used to ignore failed startup and degraded briefing,
  overwrite loop state and announce readiness. Both failures now stop the loop;
  successful cold startup writes the promised yield marker, and retries clear
  obsolete readiness markers. Warm startup closes the loop-lock descriptor
  before invoking child startup so daemon descendants cannot retain it.
- The loop-state reader's `eval "$(python ...)"` returned success for invalid
  JSON because `eval` of empty output succeeds. It also interpolated arbitrary
  JSON values into shell code. The reader now validates scalar shapes, captures
  parser failure independently, shell-quotes assignments and retains invalid
  bytes in the existing corruption receipt. Incomplete/future states are rejected;
  warm startup also requires a clean verdict and unchanged build inputs.
- Ordinary closeout counted failed core producers but continued toward commit
  and publication before returning failure. It now waits for all Phase A jobs
  and stops immediately on a core failure. Unreadable producer JSON fails too.
  Warm closeout no longer unconditionally skips signature/contagion checks;
  changed build inputs (including `PhysProof.lean`) trigger them.
- Superend lacked the authored continuity gate, swallowed scanner/signature/
  contagion/kernel-replay errors, and could push/deploy after commit refusal.
  It now gates these failures before publication and reports failed closeout as
  a diagnostic instead of emitting `session_end`. Failed origin pushes stop
  superend publication; loop deploy is skipped after any failed push, including
  when upstream comparison itself is unavailable.
- Governance opening now waits for every producer separately, avoids fixed
  shared `/tmp` logs, and explicitly marks failed refresh with
  `.governance-open-incomplete`. Closing runs temporal, directive, meta-review
  and state in dependency order and stops on command/report failure. Findings
  remain distinct from command crashes. Parent briefing work surfaces the marker.
- Startup stops if sorry scanning fails instead of composing apparent fresh
  counts from an old database. The incomplete-start marker is created at entry
  and removed only after completion. Journal-validation CLI now returns failure
  for failed content validation. Effort closeout checks the assigned session.
- Daemon teardown no longer uses user-global `pkill` or trusts an unrelated PID.
  Both closeouts share guarded shutdown. It depends on the parent's
  `scripts/_daemon_identity.py` exact checkout/process matcher; a missing helper
  fails safe by leaving processes running. No live daemon was stopped here.
- The old parallel wrapper did not call canonical startup despite its header,
  computed a separate session, swallowed build failures, interpolated assignment
  JSON into syntactically invalid Python, overwrote the comprehensive briefing,
  and directed raw builds/automatic merges. It now shares canonical startup,
  checks its build/briefing verdict, preserves the complete briefing and writes
  an atomic separate assignment supplement. JSON stays data, including quoted
  declaration names. The supplement requires registry claims and reviewed SHAs.

## Validation

`validation.log` contains actual output; `validation.json` records each command
and exit status. All 10 commands passed:

- New lifecycle fixture suite: 24 behavioral tests.
- Existing session workflow: 23 tests; continuity: 26 tests.
- Root-module lifecycle: 31 tests; commit refusal: 4 tests.
- Assigned journal/artifacts: 4 tests.
- Proof-delta shell checks: 20 passed; deploy-notice shell checks: 18 passed.
- Bash syntax for the six changed shell scripts and `git diff --check`.

The new suite executes real entrypoints for ownership rejection, cold loop
startup, ordinary/warm closeout core failure, superend continuity/replay failure
and parallel startup. Narrow governance/scan blocks are extracted from the real
scripts to test producer ordering and failure without running unrelated work.
No production build, LLM, network publication or daemon process ran. Successful
local fixture tests do not establish an end-to-end production closeout or remote
readback. Lean declarations, statements, proof counts and scientific policy were
not changed.

## Integration and remaining limits

Integrate with the parent's `_daemon_identity.py` implementation and the
briefing/governance work. Wire `python3 scripts/tests/test-session-lifecycle.py`
into `make test-session`. Parent Make wrappers should call
`require_canonical_lifecycle` before their own mutations. The additional registry
claim `session-parallel-wrapper-audit-2026-10-13` owns the parallel wrapper.

The pre-existing global lifecycle lease, universal publication gate and shared
heavy-job scheduler remain absent. The location guard is cooperative and does
not serialize separate direct start/end invocations or detect another machine.
Existing mtime build-cache checks remain local evidence; exact-commit validation
and current-source publication remain integration responsibilities. Advisory
scanner failures outside the core gates, downstream deploy/readback behavior,
activity-state heuristics in `_session_active.py` and the entire successful
production closeout were inspected where applicable but not certified by this
fixture suite. Parent owns start/supervisor daemon matching and broad script
inventory. No branch push, merge to main or deployment was performed here.
