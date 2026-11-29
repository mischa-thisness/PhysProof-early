---
name: feedback_agent_worktree_isolation
description: "Agents editing Lean MUST use isolation:\"worktree\" — build stampede in session 187"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 53ce0baf-1bfd-44a8-bb2a-62038ff27c61
---

**s187** — Any sub-agent that edits Lean files MUST be spawned with `isolation: "worktree"`.

**Why:** Shared-worktree edits stampede the `.olean` cache — session 187 had 9 concurrent 16-minute compiles fighting over the same build artifacts. The rule also lives in `PROTOCOLS.md` § parallel-agent protocol.

**How to apply:** Pass `isolation: "worktree"` on every Agent/Workflow spawn that touches `.lean` files. Pair with [[feedback_lake_build_wrapper]] (flock'd builds fix the *intra*-worktree stampede) and [[feedback_worktree_apply_via_diff]] / [[feedback_worktree_merge_code_loss]] for getting the work back out safely.

*(File recreated in s646 — the original topic file was lost while its index line survived; content restored from the index line + PROTOCOLS.md:162.)*

**s649 refinement — worktree PROOF delegation is dead; recon-only agents + inline build is the working pattern.** Sandboxed worktree agents have no lake/oleans and cannot typecheck, so they raced onto stale bases (s645/s646) and produced unverifiable proofs (s649 block 1) — three strikes. What works (s649, hilbertSchmidt_isCompact ~115 lines in 2 build iterations): spawn READ-ONLY recon agents (Grep/Read, no isolation needed since they never edit) in a parallel Workflow to pin exact Mathlib lemma names + signatures + typeclass traps, then write the proof yourself inline in `main` against the real build via [[feedback_lake_build_wrapper]]. Recon converts unknownness (the real cost driver per the 4-for-4 over-estimation record) into a shopping list.
