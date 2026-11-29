---
name: Parallel session scaling limits
description: 12-agent session hit API rate limits (8/12 affected ~8 min in, session 141). Practical max ~6-8 agents for full-duration work.
type: project
---

Session 141 (2026-04-03) launched 12 parallel proof agents. 8 of 12 hit API rate limits approximately 8 minutes into their work. Only 4 agents completed normally (agents 2, 5, 6, 11). Work was salvaged from 3 rate-limited agents by manually extracting their uncommitted changes.

**Why:** Anthropic API rate limits constrain concurrent agent throughput. Each sub-agent makes many API calls (reading files, searching Mathlib, building, retrying). 12 simultaneous agents exceed the burst allowance.

**How to apply:** For parallel proof sessions, cap at 6-8 agents to stay within rate limits. If running 12, expect ~2/3 to be throttled. Prioritize highest-impact targets in the first agent slots (they get the most API budget before limits kick in). The `make parallel AGENTS=N` flag controls the target count.
