---
name: Always use scripts/lake-build.sh — never raw lake build
description: Every build invocation (mine, agents', scripts') MUST go through scripts/lake-build.sh which has flock protection against concurrent builds. Raw `lake build` bypasses the lock and produces intra-worktree stampede.
type: feedback
originSessionId: 85754ca5-9f8a-47a2-8135-f03f3c5fc6d6
---
Use `bash scripts/lake-build.sh [target]` instead of `lake build [target]` for
EVERY invocation. The wrapper holds `.lake-build.lock` (per-worktree) via
flock, so concurrent calls queue rather than race.

**Why:** Session 253 audit found the dashboard showing 3-4× concurrent
compiles of the same `.lean` file inside one agent worktree (e.g.
`GapCorrectnessStructureNative.lean` compiled 3× simultaneously in
`worktree-agent-aaf87ab3`). Load average hit 119. Root cause: agents firing
`lake build` back-to-back without waiting; lake has no internal lock. The
same failure mode happened in session 187 with ScanChecks and session 251
with orphan Bash timeouts. Third repeat.

**How to apply:**
- In *my* Bash tool calls: `bash scripts/lake-build.sh X` (never `lake build X`).
- In every agent dispatch prompt that involves compilation: include the
  literal instruction "Use `bash scripts/lake-build.sh`, never raw `lake build`.
  The wrapper holds a flock lock and reuses logs; raw invocations bypass it
  and cause duplicate compiles." This must appear even if the rest of the
  prompt is terse.
- Long-running Bash calls (>2 min) should still use `run_in_background: true`
  or `timeout:600000`; but even with the correct timeout, the wrapper
  prevents the tail-orphan case (Bash timeout kills the parent, child keeps
  lock, next invocation queues).

**Also valid:** `make build` (delegates to lean-oracle → lake-build.sh).

**Never valid without a specific diagnostic reason:**
- `lake build` raw in a Bash call
- `lake build` in an agent prompt
- `lake build` inside `bash -c "..."` wrappers

CLAUDE.md documents this under "Parallel Session Scaling" as of session 253.
