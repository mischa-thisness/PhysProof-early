# Daemon review follow-up patch

This patch repairs two defects independently reproduced during review of
`997b0f9474a35740f668f8aca18fc7b0122f742c`. The parent audit branch owned
`scripts/start-daemons.sh` and `tests/test-session-daemons.py`, so the worker
prepared this patch only under its existing governance evidence claim. No
parent source, canonical checkout, lifecycle state or running daemon was changed.

The proposed changes:

- Signal errors now fail when the same daemon still matches the PID. A process
  that exits or ceases matching between the identity check and signal remains
  a benign race. No foreign PID is signalled.
- Duplicate removal and wedged-daemon replacement verify that each terminated
  PID no longer matches the original daemon. A refused signal or surviving
  process cannot be reported as successful deduplication or replacement.
- Sysmetrics readiness requires the producer's own PID receipt, which it writes
  after acquiring `.sysmetrics.lock`. The launcher polls for up to twelve seconds
  and rejects early exit. A live process waiting for the ten-second singleton
  timeout no longer gets an artificial fresh registry heartbeat. A producer
  that never publishes readiness is stopped with the same identity controls.

## Validation

Run from this worktree:

```sh
python3 META/session-process-audit-2026-10-13/governance/verify-daemon-followup.py
```

The verifier creates a temporary fixture containing five source files taken
from the exact reviewed commit, applies the patch only there, and checks:

- Ten isolated failure and success controls: seven fail on the old source,
  all ten pass after applying the patch.
- All fourteen existing daemon regression tests still pass (24 total).
- `git apply --check` and shell syntax check pass.
- The actual copied sysmetrics producer exits after its singleton timeout
  while an actual flock is held. The patched launcher returns nonzero without
  creating a PID or registry receipt. The held lock prevents the producer from
  reaching any metric collection or emission code. No credentials are copied.

The simulated signal tests replace shell `kill`, identity, time and registry
functions. The existing tests spawn harmless fixture processes in temporary
checkouts. No canonical process is signalled. This is local validation, not a
live daemon restart or proof of network delivery. The producer PID receipt
establishes singleton acquisition, not successful metric transmission.

## Parent application

Apply `daemon-followup.patch` from the parent checkout under its daemon claim,
then run `python3 tests/test-session-daemons.py` and
`bash -n scripts/start-daemons.sh`. The patch touches only those two paths and
was checked against the reviewed source; at the time of preparation those paths
were also unchanged in parent commit `ea1943530fb6477298c194c23d4371187f36137c`.
The fixtures and verifier are retained as review evidence.
