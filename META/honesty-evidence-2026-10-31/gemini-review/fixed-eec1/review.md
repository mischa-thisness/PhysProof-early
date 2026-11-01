# Independent review of eec1 heavy-job guard

Reviewed exact commit `eec1b41d584939991471d2bfcc40d119d7af1134`. Recommendation: **accept for the tested Linux coordination scope**, with the limits below. No material failure was found in this bounded review. This does not apply or supersede any branch; the owner and integrator retain that decision.

The new single reaper correctly routes the direct child's wait status into `proc.returncode`; `None` does not reap. The monitor no longer has a competing poll/reaper path that discards a direct child's status.

Results:

- All **seven owner tests passed** from exact extracted source.
- Independent actual-child interleavings preserve exit **37** and signal **-15**, including a prior `reap(None)` call.
- End-to-end results and receipts preserve **0 / ok**, **37 / failed**, **143 / SIGTERM**, and **124 / timeout**.
- The original descendant marker remains absent. An independent TERM-ignoring child that creates a separate session is gone before the queued second job starts, with **zero overlap**.
- Both explicit-PID and PGID-only known-residual records report `busy_residual` and block the attempted command with **125 / queue_timeout**. The attempted command's marker stays absent. Once that residual exits, status becomes free and a subsequent job runs.

The cleanup flag is a discovered-process observation, not a proof that every descendant is absent. Tests ran with successful Linux subreaper setup, readable `/proc`, zero discovery errors, and writable receipt/holder storage. Discovery and unsupported-platform failures are disclosed by the implementation but do not automatically force cleanup_complete=false. Residual gating relies on successful holder persistence; PID/PGID identities are not tied to process start times, leaving reuse and discovery/signal race limitations. We seeded real live residual processes to exercise admission gating; we did not manufacture an unkillable kernel task or test storage failure.

The bounded cleanup deadline remains. No unbounded no-live-descendant, resource-limit, or scheduler-wide guarantee is claimed. Only synthetic children and private locks were used. Prior proposed-patch artifacts, production scripts, actual shared locks, foreign checkouts, Lean artifacts, registry and mailbox were untouched.

Exact commands, source hashes, logs and receipts are retained in `review.json` and the named control files. Process-trace controls are attempt-specific; use a fresh fixture directory for another attempt.
