# Header activity regression handoff

Author: Codex session header fixture worker. Investigation:
`session-process-integration-2026-10-13`. No session assigned.

Base: fetched `origin/main` at `14dda2569e251008e31ed2cab4933f610ac7e40d`.
Worker branch: `codex/session-header-fixture`.
Claim: `session-header-fixture-2026-10-13`, owning only
`tests/header-stats-regression.mjs` and this evidence directory.

The aggregate audit based on `f965fdf` had a stale C3 fixture: it omitted the
real `refreshLiveActivity` helper and expected the retired spinner/bullet dot.
Fresh main already included the basic repair in `ae7df458c`: load the helper,
select the Live navigation link, and assert its `is-live` class in both
states. That landed work was preserved rather than duplicated or reverted.

This follow-up removes obsolete helper names, updates the test name/element
name to the current UI, makes fake DOM class toggling obey optional force and
return semantics, and adds assertions for shared active state and the phase
of the navigation animation. The existing relative-time and red-band checks
remain intact. No production, Lean, policy, count or generated-report file
changed.

## Evidence

- `header-tests.log`: 29 tests pass against the actual current client module.
- `mutations.log`: both controls make the real header suite exit 1, and only
  the target C3 assertion fails. A no-op refresh fails activation; disabling
  removal of `is-live` fails deactivation.
- `verify-mutations.mjs`: reproducible controls using temporary module copies
  and the existing prepared-module input. Neither mutation edits production.
- `validation.json`: exact base, source fingerprint and command exit codes.
- Both JavaScript files pass Node syntax checks; `git diff --check` passes.

All executions were local. The test harness runs extracted production code
with fake DOM and local deploy-probe stubs; it does not establish browser or
production deployment behavior. No global lifecycle, Lean build, real daemon,
LLM or publication was run. Integration and canonical validation remain with
the named integrator.
