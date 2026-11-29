---
name: dashboard-deploy-safety
description: Always deploy dashboard from main repo, never from worktrees — main repo may have uncommitted UI work
type: feedback
---

CRITICAL: The PhysProof dashboard (`dashboard/src/index.js`) may have uncommitted changes in the main repo (`/Users/m/projects/PhysProof/`) that are not present in worktrees.

Rules:
1. **Never deploy from a worktree** — always `cd /Users/m/projects/PhysProof && bash scripts/deploy-dashboard.sh`
2. **Never `git checkout --` on dashboard/src/index.js** without first checking if the main repo has uncommitted changes
3. Before any dashboard deploy, run: `wc -l /Users/m/projects/PhysProof/dashboard/src/index.js` and `git -C /Users/m/projects/PhysProof diff --stat -- dashboard/src/index.js` to verify state
4. If dashboard edits are needed, make them in the main repo's copy, not the worktree's
