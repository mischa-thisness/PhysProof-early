---
name: fleet_shares_one_build_lock
description: s903 — a probing fleet shares ONE flock; put a hard per-probe timeout in the dispatch prompt or one long measurement starves everyone
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 557a7d37-f14a-4944-b025-2db8b7b10911
  modified: 2026-09-09T02:25:35.390Z
---

A fleet of read-only Lean-probing agents still contends on the single
`.lake-build.lock`. In s903 one agent ran a 256-slice `decide +kernel`
measurement under `timeout 1700` and held the lock for 24 minutes, stalling the
other five agents (12, 10 and 6 minutes of waiting) and both of the
orchestrator's own jobs, which gave up after their 600s and 900s `flock -w`.

**Why:** worktree isolation is the documented fix for agents *editing* Lean, and
it does not apply here — read-only probes need no worktree, so nobody thinks
about contention, and the serialization is invisible until a single probe is
long. The integration prompt already states the convention (`flock -w 900 <lock>
timeout 600 lake env lean <file>`); stating it is not enforcing it.

**How to apply:** in any fleet prompt that lets agents run Lean, give the probe
budget as a hard rule with a reason ("no single probe may exceed `timeout 600`;
if a measurement needs longer, SPLIT it and report the split"), and expect to
lose your own build slot while the fleet runs — schedule orchestrator builds
for after the fleet, or take the lock before dispatching. Diagnose with
`lsof -t .lake-build.lock` plus `ps -eo pid,etime,cmd`; the holder's `etime` is
the answer immediately.

Note the pipeline trap that hid this twice: `bash scripts/lake-build.sh … | tail`
reports **tail's** exit code, so a lock timeout (the script exits 75) reads as
success. Check the output text, not `$?`, or drop the pipe.
[[avoid_until_file_polls]] [[agent_worktree_isolation]] [[output_scan_fails_open]]
