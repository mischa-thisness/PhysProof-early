---
name: emit_queue_flush_no_ceiling
description: s883 — emit.sh's flush_queue has no per-invocation ceiling; a large backlog x 5s per failed event wedges every close-out for hours. (My first diagnosis — "the POST has no --max-time" — was FALSE.)
metadata:
  type: project
---

**Loop-stop hazard, observed s883 (2026-08-24).** A close-out sat in
`Phase D: Committing + pushing` for **44 minutes with no `git` process
running**; three `emit.sh` children had to be killed by hand.

**MY FIRST DIAGNOSIS WAS WRONG AND I ASSERTED IT TO A PEER.** I claimed the
event POST had no `--max-time`. It does — on **line 112, a continuation line**
of the invocation beginning at 108. I grepped for `curl`, saw line 108 bare,
and stated the omission as fact; a peer confirmed it (same grep) and agreed to
patch. Caught only because they wrote "I verified independently", which made me
read the actual lines. `prop-2026-08-24-001` withdrawn for this reason.

**Real mechanism.** `flush_queue` snapshots the queue and loops over *every*
line calling `push_event`. With the dashboard unreachable each event fails
after its full 5s timeout, and each failure **re-appends to the live queue**,
so the backlog never drains. No per-invocation ceiling, no time budget. The
queue held **5037 lines** at the time: one drain attempt ≈ 7 hours, and *every*
`emit.sh` call triggers a flush. The wedge **outlives the outage**, because the
backlog persists.

Debris confirming it: orphaned snapshots with chained retry suffixes —
`.emit-queue.flushing.290242.r301332.r301516.…r414875`, 29 `.r<pid>` segments.
Those files hold **real unsent events** (killed mid-loop, so their remaining
lines were never re-queued) — do not delete them casually.

**Workaround, no code change.** Stuck Phase D with no `git` child →
`ps --ppid $(pgrep -f "end-session.sh --warm")`, kill the `emit.sh` child.
**Commit and push happen before the notification emits**, so the work is never
at risk — only the notification.

**Fix: `prop-2026-08-24-002`, level 3 (propose-wait)**, because the remedy is a
real trade-off (bail after N failures / wall-clock budget / drop-oldest above a
cap / archive and start clean) and `emit.sh` is used by every seat.

Related: [[loop_two_terminal_hazards]], [[loop_lock_fd_leak]],
[[print_json_keys_first]] (the same class: a partial read asserted as a fact).
