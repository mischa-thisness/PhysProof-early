---
name: worktree_agents_need_warm_cache
description: "Worktree Lean agents default to cold Mathlib builds (clone/source-compile, hours); give them the warm-cache recipe IN THE DISPATCH PROMPT"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 5df9753d-8a46-492f-a097-818af359f810
  modified: 2026-08-07T20:50:15.494Z
---

**s797.** Four of six worktree agents burned 30–90 minutes each on cold caches:
two started `git clone mathlib4`, one ran `lake exe cache get` into a
whole-`.lake` symlink (nearly polluting the MAIN tree's build artifacts —
the exact stampede worktree isolation exists to prevent), one source-compiled
Mathlib to ~2000/3918 jobs before intervention.

**Why:** a fresh worktree has no `.lake`; lake's default recovery paths are all
cold. Agents don't know the main repo's cache is warm and adjacent.

**How to apply:** every worktree-agent dispatch prompt that builds Lean gets
this recipe verbatim, up front:

```
Your worktree has no build cache. Before ANY build, from the worktree root:
  ln -s /home/mischa/projects/PhysProof/.lake/packages .lake/packages   # read-only share
  cp -r /home/mischa/projects/PhysProof/.lake/build   .lake/build       # private warm copy
Never symlink the whole .lake (your build artifacts would pollute the main
tree), never `lake exe cache get`, never clone mathlib.
```

Verified working by the s797 false-axiom agent (8345 jobs green) and the three
agents converted mid-flight. Related: [[agent_worktree_isolation]],
[[bash_cwd_drifts_into_worktrees]].
