---
name: feedback_lock_free_probe_fleet
description: "s906 — `lake env lean -DmaxHeartbeats=500000 <probe>` on a file importing an ALREADY-BUILT module loads in ~2s and takes NO build lock, so N agents can iterate in parallel; this is the way to run a Lean-building fleet without worktrees and without the one-flock starvation"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 0192243d-a2e3-41eb-befe-5f21c2389637
  modified: 2026-10-17T18:24:37.476Z
---

**s906 (2026-09-19).** Ran a 5-agent Lean construction fleet (weak Cauchy
interlacing, ~700 lines) with no worktrees, no build-lock contention, and
~2-second iteration per compile. The technique:

1. **Run a full `lake build` first** so every olean is current.
2. Give every agent ONE build command:
   `timeout 300 lake env lean -DmaxHeartbeats=500000 META/<dir>/<file>.lean`
3. Probe files start `import PhysProof.<TheBigModule>` — one import that pulls
   the whole relevant world. Loading it costs ~2s, not a rebuild.
4. Agents write ONLY to `META/<dir>/`, never to tracked `.lean` sources.

**Why it works.** `lake env lean` only sets `LEAN_PATH` and runs the compiler —
it takes no flock and rebuilds nothing, so it sidesteps
[[fleet_shares_one_build_lock]] entirely. Worktrees
([[agent_worktree_isolation]], [[worktree_agents_need_warm_cache]]) exist to
stop agents clobbering each other's *build state*; if nobody builds, nobody
clobbers, and the ~200–500ms + disk per worktree is unnecessary.

**The precondition is the whole trick.** `lake env lean` reads whatever olean
is on disk ([[lake_env_lean_ignores_lakefile_options]]), so this is only sound
while nothing is editing tracked sources. Do the full build first, then hold
off on `lake build` until the fleet finishes. Two safe exceptions in practice:
a targeted `lake build <NewModule>` for a module nothing else imports yet, and
edits confined to docstrings.

**Also worth keeping from that run.** Agents given this project's CLAUDE.md
produced mutation tests unprompted — flipping a filter direction, dropping a
strictness witness, weakening `+1` to `+0` — and reported which ones failed.
Ask for "compiled, sorry-free lemmas + the full verbatim source" via a schema
and paste stage N's `lean_source` into stage N+1's prompt; that is what lets a
dependency chain run across separate agents without shared state.

**Verify from the orchestrator seat anyway.** Recompile, `#print axioms`, and
mutate the headline bound yourself. [[verify_elsewhere]] — a peer's
confirmation is not verification, and "it compiles" is not "it is correct".

**2026-10-17 read-only variant (worktree with no `.lake`, loop running in main).**
Don't run lake in main. A scratchpad script sets `LEAN_PATH` = main's
`.lake/build/lib/lean` plus each `.lake/packages/*/.lake/build/lib/lean`, then runs
`elan run leanprover/lean4:v4.30.0-rc1 lean -DmaxHeartbeats=500000 <probe>` from the
scratchpad. It took ~2-5 s per probe and supported 88 workflow agents, with no lock and
no repo writes. Check first that main's source `cmp`s equal to the reviewed commit and
that the olean is newer.

Related: [[agent_dispatch_incremental_writes]], [[verified_probe_must_leave_tmpfs]],
[[lake_build_wrapper]], [[mutation_beats_coverage]].
