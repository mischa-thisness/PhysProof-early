# Stone generator uniqueness — 2026-10-03

Approved scope: prove that strongly continuous unitary groups with equal
generators are equal. Preserve the existing Stone axiom and all public
statements; the exponential-group construction is a later task.

- [x] Confirm scope and establish isolated proof ownership.
- [x] Review the proof/session rules and verify the isolated target baseline.
- [x] Prove generator uniqueness with concrete controls and kernel guards.
- [x] Independently review and integrate the proof; run a full project build.
- [x] Write the journal, heartbeat, and session art from verified evidence.
- [x] Run close-out checks, commit, push, and verify dashboard publication.

Live activity: emit strategy, discoveries, proof/build transitions, and
publication evidence from the canonical checkout throughout the work.

Evidence so far: isolated baseline and implemented target builds each passed
(2962 jobs); the missing-theorem guard failed as expected before implementation.
Independent review found no blocking issue. Session-opening integrity waves
reported zero failures. The exact integrated source passed the full
repository build with 8760 jobs and all root guards. Heartbeat 674 was
published and verified by content; heartbeat 675 records the completed build.

Publication: proof commit `68b72f3cb` was pushed to SourceHut and independently
matched against its remote main ref. Both public Lean files match local bytes;
session 913 matches the journal and both SVGs exactly. Heartbeat 675 and all six
new declarations are live. Atlas hash `0fc5cc52fd94` matches the local preflight.
Normal deployment exited 0 with all six API probes passing. A direct browser
rerun using installed Chrome passed 16 assertions with zero failures and one
soft warning. The managed proof worktree was archived after integration.

Recorded lifecycle limitations: the first browser invocation lacked cached
Chrome, and the deploy wrapper incorrectly accepted its zero-test result. The
explicit executable-path rerun supplies real browser evidence for this release;
the wrapper defect remains a follow-up. The off-site memory backup failed on
an absent source directory. Neither warning changes the Lean build result.

Preservation: the unrelated dirty `META/s912-unbounded-scope/PLAN.md` is outside
this task. Branch `preserve-offdiag-299cd7a2` retains an unrelated commit before
the lifecycle's broad stale-agent-branch cleanup.
