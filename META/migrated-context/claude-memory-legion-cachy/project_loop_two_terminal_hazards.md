---
name: loop_two_terminal_hazards
description: "s771-772 — two-terminal loop coordination hazards and the working protocol; a concurrent cold-start baselines YOUR commit as its tick so your resume sees an \"empty cycle\" (age gate clears it at 30 min); driverless sessions are caught by cognition-shaped watchers, not liveness polls"
metadata: 
  node_type: memory
  type: project
  originSessionId: eb47d0b1-cae1-443d-a73f-ab2987512ac9
  modified: 2026-08-02T01:53:49.488Z
---

**s771–s772 (2026-08-01)** — two Claude terminals drove one repo's loop for a
day. What broke and what worked:

**Hazard 1 — the interloper tick-baseline.** A `make loop-start` in terminal B
at 14:45 recorded terminal A's just-landed commit as `last_tick_head_sha` in
`.session-loop-state.json`. A's `session-loop.sh resume` then hit
`loop_cycle_is_meaningful` = false ("Empty cycle — no work since last tick")
even though A's session had a landed theorem and a real journal — the work was
real but pre-baselined. **The escape is designed in**: the predicate's third
disjunct (`LOOP_AGE_S ≥ 1800`) clears the gate 30 minutes after the tick. Wait
it out; do NOT game HEAD with a churn commit and do NOT edit the state file.

**Hazard 2 — driverless sessions.** Three occurrences in two days: a resume's
warm start composes the briefing and then no agent ingests it (46 h coma on
771; 35 min on 772 caught by watcher; the 14:45 cold-start's re-run also went
driverless). Loop deaths here are not crashes — the machinery survives and the
COGNITION goes missing. **Watchers must be cognition-shaped**: test "briefing
ingested within N min" / "cognitive event landed", never process liveness
(`.session-active` is documented but NEVER written by anything; the
authoritative close signal is the `session_end | N` event in
`JOURNAL/activity.log`).

**Hazard 3 — lock contention is clean, but silent to the other side.** The
resume that loses `.session-loop.lock` exits 0 with `loop_lock_contended` in
the stop ledger. Nothing notifies the other terminal.

**Hazard 4 (s774) — a delayed close mints a ghost session.**
`end-session.sh` Phase C stubs `session-(latest+1)` whenever the latest
journal's MTIME is >7200s old at close time — a heuristic that misfires
exactly during recovery, because delayed closes ARE the incident case
(s772's close ran 4.2h late behind two SVG-gate blocks + a driverless gap →
ghost 773 minted mid-pipeline, placeholder `session_end | 773` published,
warm start allocated 774). Repairs: relabel the ghost journal honestly
(deleting is Level-4); fix shape = gate the stub on `.session-number` vs
`EXPECTED_SID`, filed as prop-2026-08-02-001 (companion watcher proposal
-002). Same failure family as hazard 2: state inferred from age/silence
instead of authoritative signals.

**Hazard 5 (s774) — a deploy-spawned daemon inherits the loop-lock fd and
wedges every future cycle.** `loop_publish` → deploy → 1Password CLI →
`op daemon` (lingering, reparented) inherited fd 8 = the `.session-loop.lock`
flock; the resume exited but the daemon's copy kept the lock, so the next
resume died `loop_lock_contended` with NO session-loop process alive.
User-level `lsof` showed nothing — only root lsof / a root /proc fd scan
finds it. Diagnosis path: `flock -n .session-loop.lock -c 'echo FREE'`
(fails silently when wedged) → `sudo lsof <abs path>`. Unwedge: kill the
op daemon (respawnable cache, stateless here). Durable fix filed as
prop-2026-08-02-003 (close fd 8 at the publish/deploy spawn boundary — the
start-daemons call sites already do `8>&-`; the deploy path was uncovered).
Recurs on EVERY deploy attempt while CF creds are unarmed.

**The working protocol** (used successfully ~6 times across the episode):
1. Announce intent on the live feed (`emit.sh connection`) — it is the one
   channel both terminals read.
2. Give a claim window (~15 min) watching for ingestion events + live
   lifecycle processes; stand down if claimed.
3. Take over a driverless session by BECOMING THE DRIVER
   (`mark-briefing-ingested.sh` + work it) — never by re-running
   `make loop-start` on a live session; double-starting races the lifecycle.
4. Launch resume DETACHED in its OWN Bash call, arm the watcher in a SEPARATE
   call (the s756 lesson: one call re-couples them and a harness kill takes
   both).
5. Checkpoint-first on any death: read the resume log + `.session-loop-stops.log`
   before re-running anything; "died" is often "yielded cleanly" or "skipped
   by design".

Related: [[loop_resume_detached]], [[docstring_is_a_proposition]],
[[concurrent_committer_main]]
