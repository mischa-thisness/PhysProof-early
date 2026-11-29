---
name: briefing_ingestion_protocol
description: Session briefing ingestion — now compact enough to read fully. Updated after token optimization (session 156).
type: feedback
---

Read the full session briefing — it's now compact (~200-400KB) after the token optimization changes.

**Why:** The briefing was previously 5.6MB/106K lines (dominated by a 4.4MB Lean source snapshot and 24-session full journal archive). It was optimized to remove these sections since Claude reads files on-demand via Read/Grep/Glob tools, and accumulated proof knowledge already lives in CLAUDE.md and memory files.

**What's in the compact briefing:**
1. Build status + sorry progress table
2. Integrity summary — PASS/WARNING/CRITICAL one-liner per check, detail only for findings
3. Top proof targets + batch targets
4. Lean file index — table of files with line counts and open sorry counts (NOT full source)
5. Changes since last session (git context)
6. Hypothesis annotations
7. Recent session context (last 5 sessions, actionable sections only)
8. Activity log highlights, difficulty calibrations, open questions

**What was removed (and why it's safe):**
- Full Lean source snapshot (4.4MB) — agents read files independently via Read tool
- Full journal archive — synthesis of last 5 sessions is sufficient; older insights are in CLAUDE.md
- Accumulated proof patterns — already in CLAUDE.md "Proof Patterns" section
- Verbose integrity check output — replaced by compact PASS/WARNING/CRITICAL summary

**How to apply:**
1. `make session` generates briefing
2. Read the full briefing (it's compact now)
3. `mark-briefing-ingested.sh` + `emit-stats.sh` + `emit-context.sh`
4. Read specific target files before writing agent prompts (via Read/Grep)
5. Launch agents
