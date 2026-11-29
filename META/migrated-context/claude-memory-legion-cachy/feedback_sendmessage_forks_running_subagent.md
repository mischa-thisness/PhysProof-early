---
name: feedback_sendmessage_forks_running_subagent
description: "s851 — SendMessage to a RUNNING workflow subagent RESUMES A SECOND COPY of it (from its transcript) → two agents write the same files; never message an in-flight workflow agent"
metadata:
  type: feedback
---

**s851 (2026-08-17).** I sent a "no reply needed" note (report-key names) to a workflow subagent
that was mid-task. The tool answered "Resuming agent af02e72…" and spawned a SECOND instance from
the transcript. Both wrote `scripts/build-proof-atlas.py` concurrently → a 4,000-line interleaving
of two implementations; the workflow's copy had to bail to `build-proof-atlas-b.py` and I had to
diff/pick afterwards.

**Why:** SendMessage to an agent id "resumes it from its transcript"; for a still-running agent
that is a fork, not a mailbox delivery.

**How to apply:** put everything the agent needs in its prompt; if a spec detail changes mid-run,
wait for the report and fix afterwards (or edit the file yourself). Only message an agent whose
task-notification has arrived. If a fork happens anyway: keep the copy that matches the audit's
key names, delete the other, and re-generate outputs once.
