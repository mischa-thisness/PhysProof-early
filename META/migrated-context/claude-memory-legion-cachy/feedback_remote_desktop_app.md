---
name: Remote desktop-app visibility
description: Mischa drives sessions remotely via MacOS Claude Code Desktop App; populate Tasks/Plan/diff panels actively
type: feedback
originSessionId: aecc9a06-8089-4450-8483-ddeed46424f4
---
Mischa is now driving sessions remotely from a MacOS Claude Code Desktop App pointed at the nanoKVM terminal of `Legion-Cachy` (the Lake builder). The desktop app has three live panels: Tasks, Plan, and a diff/changes sidebar.

**Why:** The transcript scrolls fast during autonomous loops. The dedicated panels are how Mischa sees what's happening *live* without scrolling. Live-feed dashboard emissions remain the durable record (replay), but the desktop panels are the live view. Both matter.

**How to apply:**
- First action of every `make session` / `make loop-start`: `TaskCreate` for each phase of the planned iteration (orient → target attempt → build → commit → SVG/journal → cycle). Mark `in_progress` BEFORE starting work; `completed` immediately on finish. Don't batch.
- For any iteration touching >1 Lean file or spanning multiple ladder steps, write a Plan (or enter Plan mode). Empty plan reads as "improvising" even when work is structured.
- Atomic commits as you go — proof landed → commit; helper added → commit; journal/SVG → commit. Avoid one giant end-of-iteration commit that flattens the diff sidebar.
- Established session 322 (2026-04-25). Surfaced in DIRECTIVES.md "Remote visibility via Claude Code Desktop App" + briefing composer's `s_remote_visibility()` block.
