---
name: btrfs-metadata-reflink-lake
description: 2026-11-04 — /home ran out of btrfs METADATA (df showed 215 GB free) from ~288 reflinked .lake folders; mkdir and git index writes fail with ENOSPC; probes can read main's oleans through LEAN_PATH with no copy
metadata:
  type: feedback
---

On 2026-11-04 `btrfs filesystem df /home` showed Metadata 62.5/63 GiB and device unallocated 1 MiB while `df` said 215 GB free, so `mkdir`, git index writes and new files failed with "No space left on device". A reflink shares data extents but each copy of a `.lake` (~160,000 entries) costs its own metadata, and there were 288 of them.

**Why:** the cheap-looking `cp --reflink` of `.lake` per worktree is not cheap on metadata; I added one myself.
**How to apply:** when ENOSPC appears with free `df` space, run `btrfs filesystem df /home` first. For read-only Lean probes set `LEAN_PATH` to main's `.lake/build/lib/lean` plus each `.lake/packages/*/.lake/build/lib/lean` and call the toolchain `lean` directly (no copy, no lake). Freeing needs `sudo btrfs balance start -dusage=20 /home` (Mischa's call) or deleting worktrees (owner-reviewed). Related: [[tmpfs_scratch_is_shared_ram]], [[honesty_validation_lean436_2026_11_01]].
