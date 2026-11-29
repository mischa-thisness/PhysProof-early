---
name: tmpfs-scratch-is-shared-ram
description: /tmp (and so the session scratchpad) is a 32 GB RAM tmpfs shared by every session and the Lean builds; repo clones/archives belong in ~/projects/PhysProof-scratch/ on disk
metadata:
  node_type: memory
  type: feedback
  originSessionId: 0bc9adb2-7386-4ce6-aa78-b46114dae62e
  modified: 2026-11-01T02:48:30.357Z
---

On legion-cachy, `/tmp` is a RAM-backed tmpfs of 32 GB. Every Claude session's scratchpad lives under `/tmp/claude-1000/...`, and Lean builds share the same RAM.

On 2026-10-31 my dashboard round-two scratchpad reached about 19 GB:
- shared clones and `git archive` copies of the repo, about 2.4 GB each;
- agent evidence directories;
- the private copies of a review workflow.

That filled `/tmp` to 100%, and tool output then failed with ENOSPC for every session on the machine. The integrator session asked me to clean up.

**Why:** a full repo checkout costs about 2.4 GB. Each workflow agent that archives HEAD adds another copy, and parallel agents multiply this fast. The scratchpad feels private, but the tmpfs is a machine-wide resource.

**How to apply:**
- Put repo clones, archives and agent working trees under `~/projects/PhysProof-scratch/<task>/` on disk, not the scratchpad. Disk had about 32 GB free on 2026-10-31.
- Tell workflow agents to do the same, and to share one archive instead of one each.
- Delete scratch trees as soon as their evidence is in META, or move them to disk.
- Check `df -h /tmp` before launching a fan-out that copies the repo.

Related: [[worktree_session_side_effects]], [[verified_probe_must_leave_tmpfs]].
