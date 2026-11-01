# Independent heavy-job guard review

Reviewed exact commit `b5e8f4e233acba2e375b6e40d98f6714d1e9d1d9`. Recommendation: **request changes for one confirmed exit-status bug**. The original descendant timeout leak is fixed in the tested cases.

- Owner suite: **5/5 passed**, exit 0. Its cases cover receipt fields, contention, timeout descendants, queued-job overlap, SIGTERM, missing command, and invalid worker settings.
- Repeated the original parent/child delayed-marker control against the extracted fixed guard: exit **124**, marker absent after the observation interval, private lock free.
- Independently tested a SIGTERM-ignoring child that creates its own session: the queued second job observed that child gone, with **zero overlapping trace events**.

## P1: a failed direct child can become a successful receipt

At `scripts/heavy-job-guard.sh:492`, the monitor calls `reap_available_children(None)`. The function's `waitpid(-1, WNOHANG)` at line 244 may reap the direct child after the outer `proc.poll()` at line 469 returned `None`. It discards the wait status, so the next `Popen.poll()` reports zero after ECHILD. The exact extracted function with an actual child exiting **37** reproduced `None → reaper → 0`. This is a deterministic scheduling control of a legal interleaving, not a claim about its production frequency.

Preserve the direct child's status through one owning mechanism. Calling `proc.poll()` just before `waitpid(-1)` is insufficient because a child can exit between those calls. Add a regression that checks nonzero direct-child status cannot be consumed by descendant reaping.

## Boundary

Cleanup is bounded at five seconds and does not report residual processes; subreaper setup/discovery failures are also tolerated. These results support the tested ordinary Linux cleanup behavior, not an unconditional no-descendant-survival guarantee for unsupported platforms or uninterruptible/unobservable children. No production job or actual shared lock was used.

Commands, exact blob hashes, and retained control receipts are in `review.json`; all fixture bytes came from the reviewed Git object.
