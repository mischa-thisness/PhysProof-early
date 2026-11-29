---
name: Live feed emission protocol
description: Emit 15-25 events per session via emit.sh + call emit-stats.sh/emit-context.sh at key moments. Repeated failures in sessions 066-074.
type: feedback
---

Two interleaved requirements for the live dashboard at physproof.thisness.us/live:

**A. Event emissions (emit.sh) — aim for 15-25 per session:**
- `session_start` — plan and build status
- `strategy` / `attempt` — per agent launch
- `insight` / `proved` / `discovery` / `pivot` — IMMEDIATELY per agent completion (don't batch)
- `build` — after every `lake build`
- `milestone` — critical path achievements
- Never manually emit `session_end` — `make end` handles it automatically (double-emit bug, session 077)

**B. Stats emissions (emit-stats.sh / emit-context.sh):**
1. After briefing ingestion: `./scripts/emit-stats.sh` && `./scripts/emit-context.sh 100000 1000000`
2. Before launching agents: `./scripts/emit-context.sh 150000 1000000`
3. After each agent completes: `./scripts/emit-stats.sh`
4. Before `make end`: `./scripts/emit-stats.sh` && `./scripts/emit-context.sh <final_est> 1000000`

Append `[ctx: ~X/1M]` to every emit.sh message (rough estimate is fine).

**Why:** The live feed is observers' primary window into sessions. Sessions 066, 069, 073-074 all failed on emissions — either zero stats, wrong format, or only 5-6 events total. The dashboard context/limit gauges go stale without emit-stats.sh calls.

**How to apply:** Treat these as non-negotiable session workflow steps, not optional polish.
