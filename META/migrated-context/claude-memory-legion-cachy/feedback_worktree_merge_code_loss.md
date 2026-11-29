---
name: Worktree merges silently lose code added by prior phases
description: When parallel worktree agents branch before a prior merge, their shell.js doesn't include that merge's code. "Keep both sides" conflict resolution silently drops it.
type: feedback
---

Trust hierarchy code (Phase 4) was deleted THREE times during the paradigm page build — once by Phase 5's merge, once by Phase 7's merge, once by Phase 9's merge. Each time, the worktree agent branched from a point BEFORE the trust code was merged to main. When their changes were merged back, "keep both sides" conflict resolution didn't preserve the trust code because the agent's version of shell.js never had it.

**Why:** Worktree isolation means each agent sees a snapshot of the repo at branch time. If Agent A merges new code to main, then Agent B's worktree (branched before A's merge) doesn't have that code. When B's worktree is merged to main, conflict resolution between "main with A's code" and "B's version without A's code" can silently favor B's version.

**How to apply:**
- After merging a worktree that modified `shell.js` (or any large shared file), ALWAYS grep for critical functions from prior phases before proceeding: `grep -c "renderTrustHierarchy\|renderValidationResults\|renderAxiomHealth\|renderCoverageMap" dashboard/src/html/shell.js`
- If any count drops to 0 after a merge, the code was lost and needs to be restored from `git show <commit>:path`
- For sequential wave execution (Wave 1 before Wave 2), this is less of an issue because Wave 2 branches after Wave 1 is merged. But worktrees created BEFORE prior sessions' merges are the danger zone.
- Consider using `--no-ff` merges so each worktree merge is explicit and reviewable
