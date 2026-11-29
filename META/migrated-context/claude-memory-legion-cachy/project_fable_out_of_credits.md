---
name: fable_out_of_credits
description: "s803 — Fable 5 is out of usage credits on this account; every subagent dispatched with model:'fable' fails instantly. DIRECTIVES.md s711's Opus fallback is the live path."
metadata: 
  node_type: memory
  type: project
  originSessionId: 75006270-e685-4e41-86e0-2397cdd09a3d
  modified: 2026-08-12T01:51:09.842Z
---

**s803, 2026-08-11.** An 11-agent `Workflow` fleet dispatched with
`model: 'fable'` died wholesale in ~68 s, every agent returning:

> You're out of usage credits. Run /usage-credits to keep using Fable 5 or
> /model to switch models.

Zero results, ~498k subagent tokens billed against the failed attempts.

**What to do.** `DIRECTIVES.md` s711 says *"prefer Fable 5 (`claude-fable-5`);
**Opus remains the explicit fallback when Fable 5 is unavailable**"* — that
clause is the live path, not a hypothetical. Re-running the identical script
with `model: 'opus'` worked first time. The directive is not stale and should
not be edited; the fallback branch of it is simply the one in force.

**Cheap recovery.** Every Workflow invocation persists its script under
`.../workflows/scripts/<name>-<runid>.js` and returns the path. `sed -i` the
model field there and re-invoke with `{scriptPath: …}` — no need to re-send the
script, and no need to `resumeFromRunId` when every agent errored (nothing is
cached, so a resume would re-run everything anyway).

**Check before dispatching a large fleet**, since the failure is silent until
the agents come back empty and the tokens are already spent. A one-agent canary
before a ten-agent fan-out costs almost nothing.

Related: [[always_opus]] (the memory-index entry that records the s711
preference and is what sent the fleet to Fable in the first place).
