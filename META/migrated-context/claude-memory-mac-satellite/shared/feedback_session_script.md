---
name: Always run start-session.sh
description: PhysProof sessions must begin by running bash start-session.sh, not just creating session files manually
type: feedback
---

Always run `bash start-session.sh` when starting a PhysProof session. Do NOT just create session files manually.

**Why:** The script runs sorry scanning, builds the project, generates the session briefing, and sets up the journal — all necessary context. Skipping it means missing critical state.

**How to apply:** At the start of every PhysProof session, run `bash start-session.sh` before anything else. Then read `.session-briefing.md` for context.
