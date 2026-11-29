---
name: project_loop_lock_fd_leak
description: "s786 — a leaked fd 8 pins .session-loop.lock and silently wedges the loop; any long-lived spawn, not just our daemons"
metadata: 
  node_type: memory
  type: project
  originSessionId: 7627a6d2-cf0b-43f6-bbb3-14ff27bd770b
  modified: 2026-08-12T16:40:10.901Z
---

`session-loop.sh` holds its single-writer lock as `exec 8>.session-loop.lock` +
`flock -n 8`. **Every child inherits fd 8, and any child that outlives the
iteration keeps the lock held forever.** The script defends its two
`start-daemons.sh` spawns with `8>&-`; s786 found `deploy-dashboard.sh`
undefended — deploy falls through to the 1Password `op` CLI when the keyring
has no `cf_api_token`, and `op` forks a **persistent `op daemon`** that
inherited fd 8 and pinned the lock after s785 exited.

**Why:** the wedge is SILENT. A lock-contended iteration prints one line and
exits 0 — indistinguishable from a clean no-op. Iteration 14 never ran and
nothing looked wrong. Same skip appears in the s772/s774 resume logs, though
those weren't proven to share this cause (see [[project_loop_two_terminal_hazards]]).

**s826 — SECOND LEAK FOUND AND FIXED: `envcheck.sh`.** The async environment
replay detaches as
`nohup setsid bash "$0" --summary >/dev/null 2>&1 </dev/null &` — **directly
beneath a comment reading "it must not inherit any inherited lock fd (cf. the
s786 op-daemon wedge)"**. The line closes stdin and both output streams and had
never closed fd 8. Measured: `lean4checker` + its three parents held
`.session-loop.lock` for the whole ~6-minute replay (48 GB RSS, so it is not
short), while a concurrent `resume` printed the skip line and exited 0. Fixed
with `8>&-` on both branches, positive-controlled (undefended child shows fd 8
on the lock; defended shows nothing). **Any resume issued during a replay
window was a silent no-op.** Whether that explains the digest's
`driverless_session` ×7 is a HYPOTHESIS with a stated falsifier — correlate
skip-line timestamps against replay start times — not a conclusion.

**s826 REFINEMENT — the recognition test above is the whole memory, and I
nearly skipped it.** Seeing "Another loop iteration is in progress (holds
.session-loop.lock)" plus `lsof` showing a `bash` on fd 8 **plus leaked-looking
`tail` and `sed` children also on fd 8**, my first read was "s786 again, kill
it." It was not. `ps --forest` on the holder showed a live
`deploy-dashboard.sh → push-dashboard.sh → curl` posting journals. The `tail`
and `sed` on fd 8 are the script's own output pipeline, inheriting fd 8 exactly
as every child does — **they are the normal shape, not the leak signature.**
Killing on the fd evidence alone would have severed a deploy mid-POST.

The distinguishing check is one command, and it is not `lsof`:

```
ps -eo pid,ppid,etime,stat,cmd --forest | grep -A15 <holder-pid>
```

Live iteration → the holder has descendants **doing work** (lake, deploy,
push-dashboard, curl). Genuine leak → the holder is gone or its only
descendants are idle daemons (`op daemon`) that outlived it. `lsof` names the
squatter; only the process tree says whether it is a squatter.

**How to apply:**
- Recognition symptom: `flock -n .session-loop.lock true` FAILS while
  `ps` shows no `session-loop.sh` running. **Check the process tree before
  acting on the fd evidence — s826.**
- Name the squatter: `sudo lsof .session-loop.lock` (a plain user-level
  `/proc/*/fd` scan CANNOT see it if the holder is another uid — validate any
  such scan against a known holder before believing a negative result).
- Unwedge without collateral: rotate the inode (`rm` + recreate). The squatter
  keeps the old unlinked inode; 1Password auth is untouched. Killing `op daemon`
  also works but may force re-auth.
- The rule is ANY long-lived spawn, not just our own daemons. Add `8>&-` to
  new external spawns in the mutating path.
- Root cause upstream: the keyring credential is unprovisioned, so the `op`
  fallback — and the leak — fired every iteration. Provisioning
  `secret-tool ... physproof-deploy cf_api_token` removes the `op` dependency.
