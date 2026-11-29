---
name: feedback_dashboard_emit
description: CRITICAL — emit events to PhysProof dashboard THROUGHOUT sessions, every strategy/code/insight/error/proved moment, not just start/end
type: feedback
---

Emit live events to the PhysProof dashboard THROUGHOUT sessions — this has been repeatedly violated.

**Why:** The dashboard (physproof.thisness.us/live) is the project's public intelligence showcase. Only emitting session_start/end makes the project look dead. The user has corrected this multiple times. The EMIT-PROTOCOL.md says "This is not optional."

**How to apply:** Call `./scripts/emit.sh <type> <target> <message>` at EVERY significant moment:
- `strategy` — when picking an approach (once per sorry target)
- `attempt` — each substantially different proof attempt
- `code` — 2-3x per sorry, share interesting 3-10 lines of Lean
- `error` — real type mismatches and mathematical mismatches
- `insight` — aha moments, transferable lessons
- `proved` — when a sorry is resolved (share line count + key trick)
- `stuck` — when blocked, be honest about why
- `build` — after builds that change status (clean↔broken)
- `milestone` — major achievements

**Target: 10-20 events per session.** Show the reasoning process, not just results.

**FAILURE MODE TO AVOID:** Doing all the work, then emitting only session_start and session_end. This has happened in sessions 015-017. Every analysis, every fix, every insight should be emitted as it happens.
