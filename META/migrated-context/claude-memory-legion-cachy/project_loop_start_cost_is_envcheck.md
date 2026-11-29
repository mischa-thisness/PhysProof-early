---
name: project_loop_start_cost_is_envcheck
description: "**s803** — envcheck (lean4checker) was 2/3 of `make loop-start` at 48 GB RSS; FIXED + validated in e0dc5a935 (fingerprint cache, ENVCHECK_TIMEOUT, --async). A real replay still costs 48 GB — never overlap it with a build."
metadata: 
  node_type: memory
  type: project
  originSessionId: 2f0ff484-4dc3-40fb-8d00-66247bc5ec35
  modified: 2026-08-12T02:11:06.033Z
---

**`make loop-start` cost ~550–1,170 s, and `envcheck` was two thirds of it.**
Measured s803 (2026-08-11), by tmpdir mtimes + `ps`:

| phase | time | share |
|---|---|---|
| `envcheck.sh` → `lean4checker PhysProof` | ~360 s | 66 % |
| `compose-briefing.py` | ~160 s | 29 % |
| cached build + 21 integrity checks + all data gathering | ~30 s | 5 % |

s798's journal recorded the same shape at 1,168 s.

**Why a real replay is expensive — STILL TRUE.** To verify PhysProof's 370
oleans it loads the full transitive environment (Mathlib's 7,894 oleans /
5.5 GB). Observed: **48 GB RSS + 10 GB swap**, 12 threads, ~19 min CPU, box down
to 410 MB free and swapping 580–870 MB/s. On this 62 GB machine it is the single
largest memory consumer in the project; **never let a forced replay overlap a
`lake build` or a worktree agent.** The fixes below make it *rare*, not cheap.

**Fixed in e0dc5a935 (s803), validated end-to-end.** `scripts/envcheck.sh`
(+278 lines) + Makefile:

1. **Fingerprint cache.** `.envcheck-result` holds fingerprint / timestamp /
   verdict. Only a **COMPLETED** verdict about a **STILL** tree is ever cached.
2. **`ENVCHECK_TIMEOUT`** — default 900 s (1800 s at `superend-session.sh:332`),
   enforced with `timeout -k 30`. A timeout reports **TIMEOUT**, never CLEAN,
   never "N ERRORS", and is **never cached**. The old dead `(envcheck failed)`
   branch no longer hides a wedge as an indefinite hang.
3. **`--async` never blocks.** Cache hit → print the verdict; miss → start a
   detached replay and return immediately. `start-session.sh:827` now calls
   `--summary --async`, so loop-start no longer waits on the replay at all.
4. **`make loop-start-bg`** mechanizes the detach rule (`nohup setsid`, logs to
   `.loop-start.log`).
5. **The silent-skip trap is closed.** `make loop` no longer prints "AUTONOMOUS
   PROOF LOOP — ACTIVE" unconditionally: a contended `.session-loop.lock`
   (`session-loop.sh:377`, still `flock -n 8`) now exits 1 with a diagnostic
   naming `fuser -v` and the [[loop_lock_fd_leak]] fd-8 case.

**Validation (s803, 4-phase test on a quiet tree).** Forced replay → CLEAN,
370 modules, 7 m 15 s. Then sync `make envcheck` → **0.181 s** cache hit. Then
`--async` **from a bare-locale detached child** → **0.167 s** hit. Phase 4 is the
one that matters: the fingerprint is computed in the child, so a locale-dependent
sort/checksum would have silently missed the cache and re-burned 48 GB. It
doesn't.

**Still live.** A killed run caches nothing, so a fork replay (s803: a
`--fork-session --resume` at 19:15 killed a run 5.5 min in, then re-ran the same
prompt — 15 min wall for one briefing) still pays full cost the second time.

**How to apply.** Trust `make envcheck` now — it is sub-second on an unchanged
tree and safe to call from anywhere. Reach for `make envcheck-force` only when
you actually need a fresh kernel verdict, and treat it as a 48 GB exclusive
job: quiet tree, no concurrent build, no worktree agents. For long cold runs use
`make loop-start-bg` and follow the log in a separate call — never
`| tail -200` under the 600 s Bash cap. See [[long_builds_must_detach]] and
[[loop_resume_detached]]. Before believing a "loop-start is hung" report, check
for a live `lean4checker` with `ps -o etime,rss`.
