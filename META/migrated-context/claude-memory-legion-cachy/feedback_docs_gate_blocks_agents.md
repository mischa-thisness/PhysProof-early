---
name: docs-gate-blocks-agents
description: A PreToolUse hook blocks every Agent dispatch until the mandated docs are fully Read (transcript-measured). In a worktree session it measures MAIN-checkout paths. Read those copies.
metadata:
  node_type: memory
  type: feedback
  originSessionId: bd7730ad-37b9-4b49-aa14-86146a99a7bc
  modified: 2026-10-17T18:24:49.439Z
---

A PreToolUse:Agent hook (`.claude/hooks/enforce-briefing-ingestion.js` running `scripts/verify-docs-read.py`, with the manifest in `scripts/mandatory_docs.py`) refuses subagent launches until the transcript shows the mandated files fully read with the Read tool. Tiled offset/limit reads count if they cover the whole file.

The default gate is the s920 core: AGENTS.md, DIRECTIVES.md, AUTONOMY.md and docs/SESSION-CONTINUITY.md. Setting `PHYSPROOF_DOC_TOPICS` adds more. The old 42-doc rule (before 2026-10-06) is superseded. The hook also blocks if `.emit-stats-done` is missing.

**2026-10-17 trap.** I was in a worktree (`.claude/worktrees/<name>`) and had read the core docs at the worktree paths. The hook still reported 0/4, because it resolves the mandated paths against the main checkout (`/home/mischa/projects/PhysProof/...`). It reads `.emit-stats-done` from main as well. Re-reading main's byte-identical copies cleared the gate. Running `verify-docs-read.py` from the worktree printed CONTRACT MET, so it is not a valid pre-check.

**How to apply:** before the first Agent call from a worktree, Read the core docs at their main-checkout paths. Confirm with `cmp` that they match the worktree copies. Related: [[agent_dispatch_incremental_writes]], [[worktree_session_side_effects]].
