---
name: write-journal-before-cycling
description: Always write real journal content BEFORE running session-loop.sh resume or make end — auto-generated stubs get published. Recurring violation; recovery pattern documented.
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 8938f58a-b60a-4d36-b466-fc225f880d2b
---

Write the real journal content BEFORE running `bash scripts/session-loop.sh resume` or `make end`. The cycle command runs `make end` which auto-generates a stub journal and immediately commits+pushes it. If you haven't filled out the journal first, the template with placeholder text gets published to Forgejo and the dashboard.

**Why:** This is a recurring failure. Session 191 published a 55/100 stub journal with "73% placeholder text" because I ran the cycle before writing content. Session 464 repeated it — the brick-3b iteration was substantial work but I cycled immediately after the Lean commit; the user caught it ("why is session 464 journal still a template?") and again at session 465. Two known instances; the underlying reflex still hasn't been retrained.

**How to apply:** Two options, in priority order:

1. **Preferred: write the journal as the iteration completes** — not before the cycle. The journal is the same load-bearing artifact as the proof; treat it as such. After committing the substantive iteration code, *the next action* is the journal write, not the SVG, not the cycle.

2. **Minimum bar: before ANY cycle/resume/end command, always:** (1) write the full journal, (2) `git add` + `git commit`, (3) then run the cycle. This is the version `feedback_journal_before_cycle.md` originally documented; it's the floor, not the goal.

**Recovery pattern** (when the failure has already happened): `fix(journal): write the real session-NNN journal (was an auto-stub)` commit, replacing the stub with substantive content. Push, then `bash scripts/push-dashboard.sh` to re-sync. The journal-quality scorer target is ≥60/100; aim for 80+. Session 464's recovery commit (`4f2da15a`) hit 86/100; session 465's pre-write hit 80/100 then 90/100 after iter-5-only → iter-5-through-9 update. See [[feedback_no_double_session_end]] and [[feedback_write_journals]] for related patterns.

**Related to:** [[feedback_write_journals]] (auto-generated journals are STUBS), [[feedback_journal_standard]] (the 12-section template + ≥60 score gate).

The narrow-the-gap framing from heartbeat 202: the gap between commit and cycle is where the lifecycle silently acts on the project's identity. The fix is not a new gate but to *write the journal before any cycle call can enter the gap*. The s465 pre-write (before iters 6-9 even landed) was the right discipline shape; the discipline broke when iters 6-9 landed *after* the pre-write and the journal wasn't updated to match — solved by a `fix(journal): update session-NNN` commit *during* the next iteration's work, not deferred to the next cycle.
