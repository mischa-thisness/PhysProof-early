# Session 284 — 2026-04-23

## Goal

Session 284 opened as the natural cycle from 283's `session-loop.sh
resume`. The resume finished at 15:18 (new briefing composed, new
journal/SVG from 283 committed), but the background Bash task that
invoked it never returned a completion notification — Claude Code
kept showing it as running for ~23 minutes.

When Mischa asked "when will you continue the loop?", the
investigation found the root cause: a pipe-leak in `start-daemons.sh`.

## The bug

`session-loop.sh resume` runs inside an outer pipe:

```
bash scripts/session-loop.sh resume "..." 2>&1 | tail -40
```

Inside resume → `make loop-start` → `scripts/start-daemons.sh`
spawns two long-running daemons:

```bash
python3 "$SCRIPT_DIR/emit-sysmetrics.py" --interval 30 &
bash "$SCRIPT_DIR/push-inverter.sh" --loop 60 &
```

Both were spawned with bare `&`. That inherits the parent shell's
stdout — which is the pipe to `tail -40`. The daemons never exit.
Their write-end of the pipe stays open. `tail -40` never EOFs. The
outer shell never completes. Claude Code's `run_in_background` task
system waits forever.

The symptom: a 23-minute hang that looked exactly like a stuck
resume but was actually a finished resume whose completion signal
couldn't propagate through a pipe kept alive by its children.

Diagnosis via `/proc`:

```
pipe:[82188007]
  reader: tail -40                         (PID 150683)
  writers: emit-sysmetrics.py --interval 30  (PID 156924)
           push-inverter.sh --loop 60       (PID 156931)
```

Both writers were long-running daemons, not the resume script
itself. That's how a finished script looked like a stuck one.

## Fix

`scripts/start-daemons.sh` now spawns both daemons with:

```bash
nohup python3 "$SCRIPT_DIR/emit-sysmetrics.py" --interval 30 \
    </dev/null >/dev/null 2>&1 &
```

and

```bash
nohup bash "$SCRIPT_DIR/push-inverter.sh" --loop 60 \
    </dev/null >/dev/null 2>&1 &
```

`</dev/null` detaches stdin, `>/dev/null 2>&1` detaches stdout and
stderr. `nohup` is belt-and-suspenders against SIGHUP on parent
termination. Result: the daemons hold no pipe of the parent shell,
and a subsequent resume cycle's `| tail -40` can EOF cleanly once
resume itself exits.

Verified post-fix via `/proc/PID/fd/1 → /dev/null` for both
daemons.

## Outcome

One commit:

### Commit — `46039db5` — start-daemons.sh: detach stdio to /dev/null

Two multi-line `nohup ... </dev/null >/dev/null 2>&1 &` invocations
replacing the bare `&` spawns, plus a comment referencing session
283's bug for future readers. 9 insertions, 2 deletions.

### Net deltas

- Open sorrys: 2 (unchanged — both FATIGUED FockSpace).
- Done count: 765 (unchanged).
- Benchmark experiments: 169 (unchanged).
- Build: unchanged (no Lean edits).
- Autonomous-loop robustness: +1 real bug retired.

## What we learned

**Pipe leaks hide behind apparent hangs.** The most misleading
failure mode of a pipelined shell script is not that it fails, but
that it finishes invisibly — every assertion of "it's still
running" held up because the pipe was still open. Only `lsof` +
`/proc/*/fd/*` on the actual pipe number exposed which processes
were keeping it alive. A hang is always worth checking whether
it's a *live* hang (parent working) or a *ghost* hang (parent done
but descendants holding stdio).

**The right unit of detachment is stdio, not the process.** The
daemons were already conceptually detached (long-running, no
parent interaction required), and `session-loop.sh` already had
registry-based lifecycle tracking for them. The only thing missing
was file-descriptor hygiene. Future session-lifecycle scripts
should default to `nohup ... </dev/null >/dev/null 2>&1 &` for any
spawn that outlives its caller.

**Not every session is a proof session.** Sessions 282 / 283 / 284
have each been very short, each addressing a single narrow
concern: CLAUDE.md Emerging-shape update (s282), glossary
vocabulary alignment (s283), autonomous-loop resume robustness
(s284). The natural-completion regime the project entered at
session 281 permits tiny atomic commits to count as valid session
output. The fence is as load-bearing as the field.

## Carry-forward

1. **FockSpace refactor** — still deferred (18 sessions now). Same
   named blocker: `CompleteSpace (E ⊗[𝕜] F)` not in Mathlib v4.30.
   Needs a Mischa-time dedicated session.

2. **Dashboard axiom-coverage denominator refinement** — JSON has
   reachable=51.6% vs live=33.6%; UI exposure still pending design.

3. **Pipe-leak class bug audit.** This session retired one instance
   (start-daemons.sh). Other lifecycle scripts that spawn
   background processes may have similar issues — candidates:
   `push-dashboard.sh` (if it forks), `end-session.sh` (daemon
   shutdown path), any future autonomous-loop helpers. Worth a
   grep for `... &$` patterns on a future idle session.

4. **Next autonomous iteration arrives at:**
   - Clean budget (fresh 5h window expected)
   - 2 FATIGUED FockSpace sorrys (same as before; don't attempt)
   - 169 benchmark experiments (pattern-saturated)
   - 3 Triangle families complete
   - Resume cycle now works without pipe-leak wedging
   - Dashboard glossary up-to-date with CLAUDE.md + paper
   - First moves: small structural / audit / tooling work, as before

## Files touched

- `scripts/start-daemons.sh` (+9 -2)
- `JOURNAL/session-284.md` (this file)
- `JOURNAL/session-284.svg`

## Commit

- `46039db5` start-daemons.sh: detach sysmetrics + push-inverter
  stdio to /dev/null

## In plain language
Picture a supervisor who tells his crew, "call me on the shared office phone when the job's done, and I'll only mark it finished once that line goes silent." The lead worker finishes and hangs up, but two helpers he'd sent off to run long errands were still holding extensions of that same phone line off the hook, so the supervisor's "line busy" light stayed lit and he sat waiting for 23 minutes on a job that had actually ended. The fix was to hand those two helpers their own separate phone lines before sending them out, so the shared line falls quiet the instant the lead worker hangs up. Here the shared phone is a Unix pipe, the helpers are two background daemons that inherited it, and giving them their own lines is redirecting their input and output to /dev/null.
Analogy confidence: 82/100
