---
name: lake_env_lean_ignores_lakefile_options
description: "s904 — `lake env lean <file>` does NOT apply lakefile.toml leanOptions (maxHeartbeats=500000), so a clean file shows spurious (deterministic) timeouts; pass -DmaxHeartbeats=500000. It also reads the OLD .olean of any edited upstream file — a two-file change needs `lake build` in a worktree."
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 710e9aae-01fb-434a-830c-2541e5a2ff92
  modified: 2026-09-18T18:01:08.333Z
---

**s904 (2026-09-17).** Elaborating `FockSpace.lean` with `lake env lean` after
adding 546 lines at the END of the file produced three errors at lines
3900–4074 — deterministic heartbeat timeouts in untouched, long-green code.
Cause: `lakefile.toml` sets `maxHeartbeats = 500000`, and `lake env lean`
runs the bare compiler without the package's `leanOptions`. The same file was
clean with `lake env lean -DmaxHeartbeats=500000 …` and under `lake build`.

Second trap, same command: it links against whatever `.olean` is on disk. After
editing FockSpace.lean, `lake env lean ScalarField.lean` failed with "unknown
constant BoseFockSpace.finiteParticle" — not because the edit was wrong but
because ScalarField was still importing the *previous* FockSpace olean.

**Why:** `lake env` only sets `LEAN_PATH`; it neither applies build options nor
rebuilds dependencies. The single-file check is fast and lock-free, which makes
it attractive, and both failure modes read exactly like real errors in the
file you are editing.

**How to apply:** (1) always `lake env lean -DmaxHeartbeats=500000 <file>`
(read the number from lakefile.toml); (2) use it only for a change confined to
ONE file — the moment a second file depends on the first, build the pair with
`bash scripts/lake-build.sh <Module>` in a worktree ([[worktree_agents_need_warm_cache]],
own lock); (3) an "unknown constant" for something you just defined upstream is
this trap, not a naming error.

**s906 — the flip side, and it is valuable.** Precisely because it takes no
build lock and rebuilds nothing, `lake env lean` is the right tool for a
PARALLEL probe fleet, once you have run a full build so every olean is current.
A probe importing one big already-built module loads in ~2 s, and N agents can
iterate at once with no flock contention and no worktrees. See
[[feedback_lock_free_probe_fleet]].
