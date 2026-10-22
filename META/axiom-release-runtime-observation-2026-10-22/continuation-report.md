# Runtime continuation: transient 1001 observed, current 1000 retained

This is an **evidence-only continuation** of
`996648077774cde6704b5f551259c295a0d5d54e`. There is no net change to
`.session-number` or any other pre-existing file. The release's already-merged
counter 1000 again matches the actual canonical bytes.

At 16:00:01 UTC the newly requested observation stably read `1001\n` from the
canonical checkout, before and after a public-state GET. Its exact receipt,
SHA256 `045b728daffe1b39c2a76a6819e1aed37a3d81e5526ff03c9830470da3aed351`, is preserved in
`observations/2026-10-22-session-1001/observation.json` together with the
contemporaneous report. The worker temporarily mirrored those observed bytes
in its own uncommitted counter. No canonical write or allocation occurred.

Before signing, the byte-equality guard failed: canonical had become `1000\n`
again. The failure is preserved in that capsule's `validation-aborted.json`.
Canonical mtime was 16:00:46.922552 UTC, and the read-only reflog showed
`HEAD@{2026-10-22T10:00:47-06:00} 9e35e7ccf reset: moving to HEAD`.
HEAD remained `9e35e7ccfc45d63dc2cf2e7979787aa724f4b22b`. These timestamps
correlate the state transition with a reset; **the writer's identity is not
established**, and no actor is inferred.

The transient 1001 observation is therefore historical and obsolete for
current publication. It had no session-1001 registry claims or public-start
event corroboration at capture. The latest canonical journal was 1000 while
the worker/public journal inventory remained 999; neither journal nor Gemini's
new Validation code was copied by this task. These differences remain explicit
and require separate integration decisions.

Following the parent's explicit direction, a second create-only capsule under
`observations/2026-10-22-session-1000-after-reset/` records the stable current
`1000\n` bytes (SHA256
`83c02ac2d48c863dab2ccf6870455aadfc2cec073b8db269b517c879d76aa6d9`).
Only the worker's temporary uncommitted counter was restored to these actual
bytes. The resulting counter is byte-identical to predecessor 996648.

Every earlier submitted session-1000 evidence file is unchanged. All new
observations remain preserved, including the failed equality check. No
freshness gate, deployment code, Lean source, historical journal, canonical
report, or lifecycle state is changed. The worker remains unassigned, with
`PHYSPROOF_SESSION_ID` unset and `LAKE_NO_EMIT=1`; no emitter, startup/end,
Lean build or publication is performed.

The meaning remains a project-state observation, not assignment, proof
authorship or session completion. The integrator must run the normal gates on
the actual release and preserve any subsequent uncertainty. Future changes
require new appended observations; neither 1001 nor any later value may be
guessed to force agreement. The independent review and continuation validation
receipt bind this evidence-only handoff.
