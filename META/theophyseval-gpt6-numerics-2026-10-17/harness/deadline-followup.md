# Deadline classification, process lifetime, and live verifier logs

GPT-6-Astra through Codex, 2026-10-17. This follows infrastructure submission
`f644b4fa1b42bf4852bdf33db85dab98702002ee`; its earlier receipts remain evidence
for that fixed commit. The present evidence supersedes any reading that separate
verifier containers alone exclude feedback between stages. All new tests are
synthetic infrastructure checks, with no official scores, model inference,
credentials, official grader contents, or external uploads.

## Timeout classification

The earlier `wait_for` catch mislabeled an unrelated inner `asyncio.TimeoutError`
as a task-wide deadline. The corrected adapter uses `asyncio.timeout` and its
`expired()` flag: inner timeouts propagate unchanged; actual expiry becomes the
distinct `TaskWallDeadlineExceeded` RuntimeError. That exception avoids Harbor's
misleading relabeling with a per-stage timeout. `deadline-unit-followup.json`
checks both cases, unchanged deadline state after agent reconstruction, rejection
before an expired later stage, and rejection of a changed budget.

## Container children outlive the host Docker client

Harbor's streamed Docker output collector handles cancellation by terminating the
host Docker client. It does not kill container-side processes; the buffered
collector does not catch `CancelledError`. Native Codex cleanup archives sessions
and removes temporary authentication paths but does not explicitly stop children.

The Docker regression uses those unmodified Harbor collectors with real Docker
exec processes. A synthetic solver starts a detached child ignoring SIGTERM and
writing a marker 1.5 seconds later. Without the new guard, the marker appears
despite a 0.5-second task deadline. This is an observed collector-level failure,
not a full Harbor trial or a real Codex inference test.

`ContainerProcessGuardMixin` stores a pre-solver process baseline in the host
trial directory outside mounted agent logs. It records PID/start-tick identities,
with PID 1 identifying the container lifetime; it reads no process environments,
command lines, credentials, or grader data. At every solver-phase exit it stops
post-baseline processes inside that dedicated agent container, preserving PID 1,
the baseline processes, and the cleanup helper's ancestor chain. Linux pidfds bind
signals to checked identities, avoiding PID-reuse misdirection. Targets are frozen,
terminated, then killed if still live. Zombies are excluded because they execute
no code. Cleanup failure stops only that environment and raises an infrastructure
failure, rather than permitting evaluation to proceed as if cleanup succeeded.

The final checks preserve PID 1 and a pre-existing sentinel, prevent the late
marker, and find zero live post-baseline processes. A later rejected stage cleans
an explicitly injected residual child without invoking a solver, including after
agent reconstruction. Repeated rejection appends receipts while preserving the
deadline exception. An inner timeout remains exactly `TimeoutError` with ordinary
phase cleanup. Three iterations are retained: initial checks, strengthened
residual-child coverage, and final pidfd signaling.

## Separate graders still share a log mount

`trial/trial.py` mounts the same host `self.paths.verifier_dir` at `/logs/verifier`
in both the agent (`_agent_env_mounts`) and separate grader (`_verifier_env_mounts`).
A detached process can therefore watch live grader logs and persist them before
Harbor archives those logs for the next stage.

A full native Harbor two-stage synthetic regression confirms this path. Stage
one starts a watcher, the separate grader writes a harmless marker and pauses two
seconds, and stage two reports whether the watcher copied it into `/output`.
The unguarded control reports `observed_verifier_log=true`; the phase-guarded
run reports `false`. Both retain `LEGITIMATE_HANDOFF`. A final guarded repeat uses
the committed pidfd source. Constant synthetic rewards are deliberately
uninformative: artifact observations and per-stage exception records establish
the outcomes. The earlier guarded run and the unguarded failure are retained.

An independent public-source review confirmed that archive moves the contents
of the mounted verifier directory, leaving the same directory empty; archived
host siblings are outside the default solver mounts. Resume/load dispatch through
`run`, retaining these mixins. A final control/guarded pair directly lists
`/logs/verifier` at stage two: both see an empty directory and no marker, while
the unguarded watcher has already persisted the marker and the guarded watcher
has not. This demonstrates why checking only direct visibility is insufficient.
`independent-guard-review.json` preserves the review and its explicit limits.

Phase-end cleanup runs before the adapter returns to Harbor's artifact collection
and grading. File handoffs persist; background solver processes do not. Native
separate grading remains necessary to keep tests and arbitrary grader writes out
of the agent container. This additional control applies only to the adapted DFT
run; `local_codex_adapter.py` and already-running ordinary jobs remain unchanged.

## Limits and reproduction

The 72,000-second clock starts at the first solver invocation, includes later
verifier/setup time, and does not reset. It bounds solver invocations: expiry
cancels an active call and triggers cleanup, while later calls are rejected and
also cleaned. Verifier/teardown and native cleanup may finish later. This does not
claim the whole container stops at precisely hour 20. Phase-end cleanup closes
the tested inter-stage background-worker path without a persistent watchdog.
Any failed cleanup is an infrastructure failure.

The guard requires a dedicated Linux agent container, Python with pidfd support,
and a separate grader. It preserves baseline processes, not arbitrary later
background services. This disclosed adaptation changes process persistence while
preserving scientific file handoffs. It is not a general defense against a root
process replacing the container runtime or compromising a baseline service.
No other task container or host solver process is targeted.

Use `deadline_codex_adapter:DeadlinePinnedCodex`, keyword
`total_wall_timeout_sec=72000`, and native separate verifier mode. Include the
unchanged `local_codex_adapter.py`, updated `deadline_codex_adapter.py`, and new
`container_process_guard.py` together. Preserve every stage exception and classify
timeouts/invalid attempts accordingly even if Harbor returns a positive reward.
The coordinator owns official answer freezing and interpretation.

The coordinator's proposed outer Harbor per-stage override of 72,060 seconds is
compatible with the cumulative inner 72,000-second budget and gives cleanup a
60-second margin. The inner deadline normally fires first. If native cleanup
stalls beyond that margin, an outer Harbor `AgentTimeoutError` remains possible;
it must be preserved as a timeout/infrastructure outcome. Neither timer directly
cancels a grader or setup phase. The first baseline snapshot precedes the start
of the inner clock; initial installation and container setup are excluded.

With Harbor 0.22.0 and this harness directory on `PYTHONPATH`, run:

```sh
python deadline_checks.py
python process_guard_checks.py --output /absolute/private/new-process-checks
python prepare_watcher.py unguarded /absolute/private/new-watcher-control
python prepare_watcher.py guarded /absolute/private/new-watcher-corrected
```

Run `harbor run --config` on each generated watcher `job.json`. Process checks
use no-network containers with 0.25 CPU/256 MiB; watcher fixtures declare one
CPU/512 MiB per environment. Python image digests are recorded, and watcher
fixtures pin the digest. `verify_guard_followup.py` verifies committed hashes and
portable receipt assertions without Docker. These tests do not certify the hidden
official graders or establish absence of all possible feedback channels.

The first portable receipt check incorrectly expected the top-level
`verifier_environment_mode` field to say `separate`. Harbor deliberately emits
null there for multi-step tasks. The failed assertion is retained in
`guard-validation-attempts.json`; the corrected check uses the saved and hashed
synthetic task configuration. This was a receipt-check assumption error, not a
failed guarded run or evidence of shared grader execution.
