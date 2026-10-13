# Daemon teardown repair — 2026-10-13

The integration candidate's closeout helper reported success and removed PID
receipts even when TERM or KILL was refused or the process survived. This repair
requires observed termination before reporting success, retains unresolved PID
records, and propagates cleanup failure through normal and super closeout.

This worker adopted the explicitly reviewed aggregate dependency
`9d9369955f1a719f9567c08eaa758aaa9373d4b7` through a normal fast-forward merge from
its published lifecycle branch. No published history was rebased. This is an
unassigned investigation; no session number or emitter fallback was used.

Changes are limited to the lifecycle claim: `scripts/_session-lib.sh`,
`scripts/end-session.sh`, `scripts/superend-session.sh`,
`scripts/tests/test-session-lifecycle.py`, and new evidence in this directory.
Earlier audit records remain unchanged.

The helper snapshots all three PID aliases, deduplicates a daemon's aliases,
checks the checkout and command before TERM and again before KILL, and observes
bounded termination waits. Failed `kill -0` probes also consult `/proc` so a
visible process is not declared dead merely because of permission denial. A
changed receipt or identity remains unresolved and is preserved. Daemons that
remove their own PID files on exit are supported.

Shutdown holds the existing `.start-daemons.lock` through snapshot, signalling,
and receipt cleanup. Bounded lock acquisition failure preserves records and
returns nonzero. A subshell scopes the dynamic lock descriptor, preserves caller
descriptor 9, and releases the lock before subsequent lifecycle phases.

Normal closeout now returns failure if teardown is incomplete. Its EXIT handler
captures the original status immediately, emits the incomplete diagnostic, and
then removes its temporary directory. Previously a replacement EXIT trap ran
`rm` first and lost the original status before the diagnostic callback.
Super closeout records `H_emit` as FAIL and exits nonzero after teardown failure.
The messages describe cleanup failure after earlier closeout/publication phases;
they do not claim that earlier commits, publication, or emitted recaps rolled
back.

Validation is recorded in `daemon-teardown.log` with exact source hashes in
`daemon-teardown-validation.json`:

- Lifecycle fixture suite: 42 tests passed. New shutdown tests stub every signal
  and sleep; no host daemon receives a signal.
- Daemon identity/startup/supervisor suite: 24 tests passed.
- Session workflow, commit refusal, and assigned artifact suites: 31 tests passed.
- Shell syntax for all three changed shell scripts and `git diff --check` passed.
- `daemon-teardown-control.py` installs the reviewed old helper in disposable
  fixtures. Four controls reject it with five assertion failures and no harness
  errors. Exact extracted old/current EXIT traps both retain exit status 7 and
  remove their temporary directory; only the fixed trap emits the incomplete
  event.
- A deterministic launcher contention test attempts a replacement receipt write
  under the real startup lock between the cleanup read and unlink. The concurrent
  attempt is blocked; a launch after shutdown acquires the released lock and its
  replacement receipt remains intact. A separate test verifies lock refusal
  sends no signals and preserves records.

These are cooperative local safeguards. The startup lock fences callers that
use that lock, not all writers, machines, or an entire lifecycle. Identity checks
do not provide an atomic PID generation handle; same-command PID reuse between
checks remains a limitation. A still-visible zombie is conservatively unresolved
until it disappears. Production daemon teardown, full lifecycle, Lean builds,
publication, and deployed readback were not run by this worker. The designated
integrator owns combined candidate checks and any real session execution.
