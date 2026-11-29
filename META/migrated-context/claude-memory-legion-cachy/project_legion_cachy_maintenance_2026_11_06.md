---
name: legion_cachy_maintenance_2026_11_06
description: "2026-11-06 CachyOS laptop audit outcomes — sudo narrowing was REVERSED by Codex at 01:27Z on Mischa's word (passwordless sudo live again), worktree sprawl caused the Nov 4 btrfs metadata ENOSPC, guarded dedupe timer, hourly space alert, btrfsmaintenance balance"
metadata:
  node_type: memory
  type: project
  originSessionId: 254dab29-6f32-4bd5-b8a0-d3b2163eedaf
  modified: 2026-11-07T02:05:52.715Z
---

On 2026-11-06 (Mischa's request, "M Home" audit thread) legion-cachy was audited and changed:

- **sudo**: `mischa ALL=(ALL) NOPASSWD: ALL` was removed from `/etc/sudoers`. `/etc/sudoers.d/20-mischa-narrow` keeps passwordless only `btrfs filesystem usage/df`, `btrfs device stats`, `btrfs scrub status/start`, `btrfs subvolume list`, `btrfs balance start/status/cancel`, `smartctl -a/-H/-x`, `lsof`, `btdu`; `reboot-to-windows` keeps its own rule. `timestamp_timeout=60`. Backup: `~/projects/PhysProof-scratch/cleanup-2026-11-06/sudoers.bak`.
- **Root cause of the Nov 4 metadata ENOSPC**: ~430 worktrees (400 under `~/.codex/worktrees`, 334 registered in PhysProof's `.git`) each with a reflinked `.lake`; metadata DUP hit 62 GiB used. Cleanup removed 35 Codex + 168 PhysProof worktrees (clean, pushed, 3+ days old; branches kept) and dropped `.lake` from the rest; metadata fell 93% → 40%. Logs and classify lists in `~/projects/PhysProof-scratch/cleanup-2026-11-06/`.
- **Timers**: user `btrfs-dedupe-worktrees.timer` re-enabled with a rewritten script (`~/.local/bin/dedupe-btrfs-worktrees`: refuses under 60 GiB unallocated, hashfile in `~/.local/state/duperemove`, excludes .git/node_modules/scratch/*.log, MemoryMax 8G); user `btrfs-space-alert.timer` (hourly notify-send under 40 GiB unallocated); system `btrfs-balance.timer` from btrfsmaintenance (weekly, dusage 5/10/20, musage 5/20); `smartd` enabled. `btdu-bin` installed from AUR.
- Vallecitos user timers were found stopped by someone else mid-audit (17:28 MST; not a project thread; a restic snapshot tagged `machine-remediation` appeared at 18:54 from an unknown agent); left alone.
- **Round two (same evening)**: user timers `worktree-reaper` (Sun 02:30, `~/.local/bin/reap-stale-worktrees`, removes clean+pushed+idle 7d worktrees), `netdata-alert-relay` (5 min, desktop notify for WARNING/CRITICAL), `scratch-retention` (written, NOT enabled; dry run unless `--apply`). `.worktrees/` in `.git/info/exclude`. Plasma power profiles set per power source.
- **Shared .lake proposal**: `.lake/packages` is 147,784 files vs 9,616 in `.lake/build`; median worktree rewrites 16 build files. Branch `claude/shared-lake-packages-2026-11-06` (origin 9522b8fe2) makes `scripts/setup-worktree.sh` symlink packages from main when `lake-manifest.json` is identical; submitted as registry task `shared-lake-setup-worktree-2026-11-06` from `~/projects/PhysProof-scratch/wt-proto`. Registry lesson: `claim` must run from the worker checkout with `--base` equal to its HEAD, and a released task id cannot be reused.
- 115 GiB scratch dir `~/projects/PhysProof-scratch/claude-review-honesty-2026-11-01` awaits Mischa's decision.

**Why:** agents in this checkout used to get silent root; the sprawl, not a single big file, exhausted metadata while `df` still showed 250 GB free.

**Correction 2026-11-07 (Claude loop thread, verified by two read-only checks):** at 01:26:27Z Mischa answered a Codex question with "Restore the original passwordless sudo policy"; Codex then installed `/etc/sudoers.d/90-mischa-passwordless-restored` (`mischa ALL=(ALL) NOPASSWD: ALL`) via pkexec at 01:27:39Z. It is read after 20-mischa-narrow, so unrestricted passwordless sudo is live; only narrow's `timestamp_timeout=60` still applies. Mischa approved both opposite outcomes (Claude 00:33Z, Codex 01:02Z/01:26Z); which stands is his call. Codex's own changes that night: ~/machine-remediation-2026-11-06/ (rollback scripts there).

**How to apply:** do not assume sudo prompts; still never run sudo for anything beyond read-only checks without Mischa's word. Before spawning worktree fleets, check `btrfs fi usage /` unallocated and remove worktrees with `git worktree remove` when done. Before spawning worktree fleets, check `btrfs fi usage /` unallocated and remove worktrees with `git worktree remove` when done. See [[btrfs_metadata_reflink_lake]] and [[agent_worktree_isolation]].
