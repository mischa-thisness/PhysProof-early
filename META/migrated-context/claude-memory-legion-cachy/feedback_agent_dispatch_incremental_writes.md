---
name: agent_dispatch_incremental_writes
description: "s803 — long-audit agents stall and lose EVERYTHING unless the dispatch prompt mandates incremental report writes + 'a reported skip beats a stall'. s797 learned this and put it in a journal, not in the prompt."
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 27aa1026-376d-4452-a406-193488cb2d80
  modified: 2026-09-03T19:15:36.048Z
---

**Put these two lines in every dispatch prompt for a multi-item audit or research
agent:**

1. **Write the report file INCREMENTALLY** — append each item's section as it is
   graded, never hold N items in flight and write at the end. If the agent
   stalls, the partial file is the salvage.
2. **A reported skip beats a stall** — if a source is unreachable, record the
   item as `UNCHECKABLE` with what blocked it and move on. Cap retries at two.

**Why:** s803's `pexp-803-01` grader stalled at the 600 s stream watchdog with
**zero bytes written** after ten minutes of work — its whole context was in
flight. Resuming with these two instructions recovered it, but the ten minutes
were gone and a re-dispatch would have lost the partial grading entirely.

**The part that matters more than the fix.** s797 hit three agent stalls, and
its journal records the lesson verbatim: *"the lesson logged for prompts is 'a
reported skip beats a stall'."* Logged for prompts — and then written into a
journal, which is not a prompt. Six sessions later I dispatched two long audits
without either line. **A lesson recorded where it is read at review time rather
than at use time does not fire.** That is the same defect class as
[[refutation_needs_a_tripwire]] and the s803 self-certifying-sentence finding,
one level up: prose in the wrong place is prose nobody reads at the moment it
would help. Memory files are read at dispatch time; journals are not.

**s903 (2026-09-01→03), the fleet-scale version of the same lesson.** Three
ultracode Workflow fleets (52 + 138 + 8 agents, xhigh, up to 16 concurrent per
workflow = ~48 concurrent) hit the account's usage window before ANY agent
returned — twice, across a reset — and 6.6 M subagent tokens produced zero
structured results. The transcripts held nothing recoverable either: agents
keep findings in their heads; the assistant-text digest of 396 transcripts was
35 KB total. Two prompts had "scratch under $SCRATCH/agents/" but NOT "append
each finding to a file as you establish it" — so the memory above was not in
the prompt, again. What worked on the third attempt: (1) a CHECKPOINT PROTOCOL
block in every prompt — findings file `<unit>.jsonl` appended per finding,
`<unit>.progress.md` with DONE/NEXT rewritten per section, `<unit>.done` at the
end, and "FIRST ACTION: cat both files; whatever is there is your earlier work,
continue from NEXT"; (2) verifiers read the findings FILE, not the finder's
return value, so phases decouple and a killed finder still gets verified;
(3) sequential waves (`for wave of chunks(items, 3)) await parallel(...)`) so
total concurrency stays ≤ ~7 across all running workflows; (4) finders at
effort `high`, verifiers at `xhigh`; (5) `args.done` passed on relaunch to skip
units with a `.done` file. 14 findings were on disk within the first 5 minutes.
**The Workflow tool's own resume cache only replays COMPLETED agents — it is
not a checkpoint.** Also: `journal.jsonl` per-agent results are the place to
look before assuming a fleet's empty return is a script bug.

Also useful, from the same incident: a failed background agent can be RESUMED
with `SendMessage` to its agentId rather than re-dispatched — it keeps its
context and picks up where it stopped. Check for a partial report file first, so
the resume message can say what does and does not exist yet. Cf.
[[agent_death_is_cheap_when_committed]] for the opposite case (worktree agents,
where death really does mean start clean).

**s904 (2026-09-17/18) — the launch itself can die.** A 3-agent design panel
returned `{"error":"no plans returned"}` after 5.5 s: every agent failed with
"You've hit your session limit · resets 10:10pm". No checkpoint discipline
helps a fleet that never starts; and the main loop then stalled ~17 h until
Mischa typed `resume`. Rule: when a workflow dies at launch on the session
limit, do NOT relaunch or poll — do the design work inline (probes via
`lake env lean` in the verify worktree still run), commit and publish what is
done, and leave the fleet for after the reset. Resume with
`Workflow({scriptPath, resumeFromRunId})` once the limit lifts: errored agents
re-run, nothing is cached from a 5-second death.
