# OTS Forensic Audit — 2026-05-27

**Companion to** [`journal-audit-2026-05-26.md`](./journal-audit-2026-05-26.md).
That document found and triaged five surface bugs (A — E). This one
goes deeper: it investigates what *systemically* broke when Operation
Tranquil Stallman started, and proposes a coherent fix-it-all plan.

**Verdict: the surface fixes are necessary but not sufficient. The
autopilot is currently spinning a phantom-cycle loop with zero proof
content — observed live during this audit at ~45 sessions/hour.**

---

## 1. Forensic timeline

```
2026-05-23 20:16  999924a6c  OTS bootstrap (s468)
                  +1044 lines .operation-tranquil-stallman.json
                  +352  scripts/ots-autopilot.sh
                  +189  scripts/budget-guard.py
                  +195  scripts/context-probe.py
                  +303  scripts/ots-status.py
                  +69   scripts/ots-advance.sh
                  +29   scripts/ots-skip.sh
                  +11   scripts/generate-journal-stub.sh (mod)
2026-05-23 21:10  361fb3785  OTS autonomy enhancements (pulser + auto-deploy)
2026-05-24        First 'ots autopilot cycle' commits begin
2026-05-25 19:31  3bdf92942  wc -l count-vs-max bug fix
                  Commit message admits sessions 469/470 were LOST
                  (later reconstructed). 471/472/473 are downstream
                  of the same bug and were never reconstructed.
2026-05-25 20:03  Phantom-stub cleanup + tightened phantom guard
2026-05-26 20:36  a022f48de  Bugs A+B+C fixed (autogen)
2026-05-26 20:40  05e78c507  R2 banner-annotation pass
2026-05-26 20:42  43d787e4b  Bug E gap-detector fix
2026-05-26 20:47  8f0519a15  Bug D direct-landed-proofs surfacing
2026-05-26 21:00  d74abff63  journal-quality consumer-side defense
2026-05-27 09:10  Current activity.log begins (monthly rotation)
2026-05-27 10:12  Audit live observation:
                  • 45 session_start events in 62 minutes
                  • 7 session_end events
                  • 38 phantom-guard reuses
                  • 0 proved events
                  • 100+ 'ots autopilot cycle' commits (state JSON only,
                    no .lean files modified)
```

---

## 2. The invariant that OTS broke

Pre-OTS, the system processed roughly **one session per day**. The
session lifecycle had a human-in-loop checkpoint at `make end` where
real proof content landed in journals.

OTS bootstrap installed `scripts/ots-autopilot.sh` (352 lines) — a
supervisor that cycles `scripts/session-loop.sh resume` *many times
per real session*. The cycle rate is determined by budget guard and
context probe, not by work completion. **Nothing in the loop checks
whether actual proof work happened between cycles.**

The latent bugs (A — E) were always there. They were benign while the
loop ran ~1×/day with a human reviewing the output. The moment the
loop ran ~10×/hour without supervision, the bug rates multiplied
proportionally and the corruption became self-amplifying.

This is the **load-bearing observation**: the autopilot has no
work-signal predicate. Every halt condition in
`scripts/session-loop.sh` is a *capacity* signal (budget, context,
time), not a *productivity* signal. So when nothing is happening,
the loop cycles faster, not slower.

---

## 3. Activity feed pathology

### 3.1 Structural integrity

```
Total lines in current activity.log:        5,035
Lines that match event format [HH:MM:SS]:   1,668  (33%)
Lines that are JSON-content bleed:          1,894  (38%)
Lines that are other (continuation/blank):  1,473  (29%)
```

**JSON-content bleed** is the orphan tail of large structured events
(vitals snapshots with arrays of integers, e.g. `sorry_trajectory`)
that get split across writes. The current file's lines 1 – 18 are a
literal example: the closing brace of a vitals event whose head went
to the previous monthly archive (`activity-archive/activity-2026-05.log`).

The activity-log emit protocol assumed single-line events. Multi-line
payloads (anything emitting JSON with arrays, anything emitting SVG)
violate the assumption silently.

### 3.2 Signal-to-noise

Event type histogram from the live 62-minute window:

| Type | Count | % | Signal? |
|------|-------|---|---------|
| briefing | 450 | 27 | telemetry |
| pipeline_step | 441 | 26 | telemetry |
| context | 163 | 10 | telemetry |
| vitals | 118 | 7 | telemetry |
| limits | 118 | 7 | telemetry |
| ots_state | 90 | 5 | telemetry |
| stuck | 81 | 5 | partial — mostly journal_quality complaints |
| session_start | 45 | 3 | structural |
| calibration | 45 | 3 | telemetry |
| build | 45 | 3 | telemetry |
| ots_cycle | 44 | 3 | telemetry |
| pulse | 12 | <1 | telemetry |
| session_end | 7 | <1 | structural (and 38 short of session_start!) |
| insight | 2 | <1 | **signal** |
| proved | **0** | **0** | **signal** |

Real signal events (proved + insight + discovery): **2 of 1,668 events
= 0.12%**. The CLAUDE.md target is 15 — 25 manual-cognitive events per
session (~30% of total). Current rate is two orders of magnitude under.

### 3.3 The phantom-cycle confirmation

```
[09:11:02] pipeline_step | phantom_guard | phantom detected — sig:a=0,b=0,c=1 age=27s size=2494B
[09:11:03] calibration | loop_iter_1714 | [auto] iteration 1713 closed
                                          (2 manual cognitive events, floor 10):
                                          ots autopilot cycle
[09:11:04] pipeline_step | regime | PROOF: all-pillars-shaped campaign
[09:11:05] pipeline_step | session_566 | phantom-guard: reusing session 566
                                         (fresh stub, 30s old, 0 commits since)
[09:11:05] session_start | session_566 | session 566 starting
[09:11:06] pipeline_step | build | session 566: build clean
[09:11:08] pipeline_step | integrity | session 566: warm start — integrity skipped
[09:11:17] pipeline_step | honesty | counts: 722g / 20s / 67a / 1v
                                     (+0 silent-axd, 3 stuck)
[ ... 30s later, iteration closes auto, cycle re-fires ... ]
```

Each "session" is ~30 seconds long, emits ~10 telemetry events, then
the iteration closes as `[auto]` with `2 manual cognitive events, floor
10` — meaning the autopilot's own floor-check FIRES (we're under the
floor) but does not block the next cycle. The honest count stays at
`722g / 20s / 67a / 1v` because no proof work is happening.

The autopilot has spawned no actual Claude with the user-facing intent
to prove things. It is supervising a loop that is cycling around a
ghost.

---

## 4. The five surface bugs revisited

The original [`journal-audit-2026-05-26.md`](./journal-audit-2026-05-26.md)
documents Bugs A — E in `scripts/generate-auto-journal.py` and
`scripts/session-loop.sh:475`. Those are real and the fixes (commits
a022f48de, 8f0519a15, 43d787e4b, 05e78c507, d74abff63) are correct.

**They are downstream of the deeper break.** Even with perfect autogen:

- If only telemetry events are emitted, the journal will have
  telemetry content. Garbage in, garbage out is preserved.
- If sessions cycle every 30 seconds with zero proof work, journal
  *quality* is moot — the work itself isn't happening.

The original audit calls out Bug D's `cp .session-start-sorry-db` reset
on loop resume as the proof-attribution killer. Even fixed, if proof
events aren't being emitted (which the live data confirms), there's
nothing to attribute.

---

## 5. The deeper invariant: work signal vs telemetry signal

The activity log conflates two distinct kinds of events:

| Kind | Purpose | Examples |
|------|---------|----------|
| **Work signal** | "Something cognitive happened" | proved, insight, discovery, attempt (genuine), stuck (genuine blocker) |
| **Telemetry** | "The harness is alive" | briefing, pipeline_step, vitals, limits, context, build, calibration, ots_state, ots_cycle, pulse |

The loop's `[auto]` close-out checks a "manual cognitive events floor"
of 10 per iteration, but **the floor is advisory, not blocking**. The
floor check is in `scripts/session-loop.sh` (search for `manual cognitive`).
When the floor fires, the loop logs the violation and proceeds.

Pre-OTS, the human at `make end` *was* the floor — if you didn't ship,
you didn't end the session. OTS removed that gate and replaced it with
a soft floor that the autopilot has been ignoring at ~45×/hour.

---

## 6. Comprehensive fix proposal

Three fix tiers, in dependency order. Each tier is independently
shippable; later tiers presuppose earlier ones.

### Tier 1 — Stop the phantom-cycling (urgent, ~1h work)

**T1.1 Promote the manual-cognitive floor from advisory to blocking.**
In `scripts/session-loop.sh` find the `manual cognitive events floor`
check. When a cycle closes with fewer than N (N=5 suggested for
autopilot) genuine work events, the loop must:

- (a) emit a `stuck | productivity_floor_breach | iteration K closed
  with 0 work events` event, and
- (b) **back off cycling speed** — exponential, capped (e.g., next
  cycle in 5 min, then 15 min, then 1 h), and
- (c) at the second consecutive breach, **escalate** — write
  `.ots-escalate-needed` and `state → ESCALATE` so Mischa sees a
  block in the dashboard.

**T1.2 Define `proof_work_signal`.** A loop iteration counts as
"productive" iff at least one of these landed since the previous
iteration close:

- a `proved` event in `activity.log`, OR
- a commit touching a `.lean` file (not just `.json` state files), OR
- a deliverable in `.operation-tranquil-stallman.json` transitioned
  from `pending` to `in_progress` or `in_progress` to `complete`.

This is checkable from the artifact set without external state.

**T1.3 Cap the "ots autopilot cycle" commits.** When five consecutive
commits have lean=0 + only `.json` state file diffs, the loop should
detect the pattern (same diff shape) and refuse to commit the sixth.
The `ots-autopilot.sh` script's commit step should call a new
`scripts/ots-cycle-cap.py` that returns nonzero when the consecutive
cap is hit. This will visibly *stop* the noise commits.

### Tier 2 — Fix the activity-log substrate (~2h work)

**T2.1 Make every event single-line.** `scripts/emit.sh` should reject
or escape any payload containing a literal newline. JSON-bleed events
should serialize to a single line, possibly using base64 or
URL-encoding the payload. The vitals event that splits across writes
is the canonical example.

**T2.2 Rotate cleanly.** The monthly rotation script (find it via
`grep -l "activity-archive" scripts/`) should not split a single event
across files. At rotation time, finish writing any in-flight multi-line
payload before moving the file.

**T2.3 Reclassify telemetry vs signal.** In `JOURNAL/activity.log` or
in a new sibling `JOURNAL/work-feed.log`, separate the two streams.
Telemetry lives in `JOURNAL/telemetry.log` (high volume, machine
readable). Work signal lives in `JOURNAL/work-feed.log` (low volume,
narrative readable). The dashboard's "live feed" widget shows
work-feed only.

**T2.4 Validate the emit on the way in.** Update `scripts/emit.sh` to
require event_type from a known whitelist and to validate context +
payload format. Unknown event types or malformed events should
produce a `stuck | emit_validation | ...` event in their stead.

### Tier 3 — Fix the deeper governance gap (~half-day to a day)

**T3.1 Replace the `[auto]` floor with the productivity gate.**
Currently `session-loop.sh`'s `[auto] iteration K closed (M manual
cognitive events, floor N)` fires whenever M < N but lets the loop
continue. Change semantics so:

- if `proof_work_signal == false` for two consecutive iterations:
  **block the loop**, write `.ots-stuck` artifact, and require Mischa
  to acknowledge before resuming. The blocking is a *file-presence*
  check at iteration start; Mischa unblocks by `make ots-resume`.

**T3.2 Add the "what is the autopilot actually doing" widget.** A
dashboard tile that shows, over the last hour:

- proved events / hour (target: at least 1, soft alarm at 0)
- ots-cycle commits without `.lean` changes (target: at most 1, hard
  alarm at 3+ in a row)
- session-start vs session-end skew (target: ≤ 1, hard alarm at ≥ 3)

When the tile goes red, the dashboard surfaces it prominently. This
creates the visibility that Mischa's calibration relies on.

**T3.3 Codify the human-in-loop checkpoint at OTS-spawn.** The
autopilot's `SPAWN_FRESH_CLAUDE=1` path should, before firing, write a
`.spawn-intent.md` file with the deliverable spec it intends to pursue.
A user-facing Claude (this one) reads `.spawn-intent.md` at session
start and can either confirm or redirect. This recovers something of
the pre-OTS handoff without removing autonomy when work is genuinely
flowing.

**T3.4 Sessions 471 / 472 / 473 — formally close the gap.** The R2
banner-annotation already marks the slot as missing. Make it official
by adding a `MISSING_HONESTLY` entry in `.session-number` history (a
small JSON file maybe) so downstream tools (briefing composer, dashboard
session-count widget, meta-review) reflect the truth that the project
has 569 *real* sessions, not 572. Without this, the count drift
contaminates every downstream telemetry calculation.

### Tier 4 — Rebuild trust in the artifacts (~2 hours)

**T4.1 Reconstruct sessions 471 / 472 / 473** from `git log` filtered
by the relevant timestamps + the archived `activity-2026-05.log`.
The May archive has 253 proved events spanning multiple sessions in
that window; the reconstructed journals should narrate the
AnalyticOrbit Step-5 bilinear arc and the wc-l-bug discovery itself.

**T4.2 Reconstruct sessions 478 — 498 selectively.** For sessions where
the activity-log archive shows ≥ 3 proved events in the time window,
generate a real journal. For sessions with < 3, retain the R2 banner
stub (already honest).

**T4.3 Update `META/review-2026-05-26.md`** after reconstruction so the
meta-review numbers reflect actual rather than corrupted-stub content.

---

## 7. Recommended order of operations

If Mischa wants to ship one thing first, the highest-leverage move is
**T1.3 (cap ots-autopilot-cycle commits)** — single script, immediate
effect, stops the visible noise. From there:

1. T1.3 — cap cycle commits (≤ 30 min, immediate impact)
2. T1.1 + T1.2 — productivity floor as blocker (~30 min)
3. T1.1 escalation path test (~15 min)
4. T2.1 — single-line emit guard (~30 min)
5. T2.4 — emit validation (~30 min)
6. T3.1 — full productivity gate semantics (~1 h)
7. T3.2 — dashboard widget (~1 h)
8. T2.3 — telemetry / work-feed split (~1 h)
9. T4 — reconstruction (~2 h, can run in background)

Estimated full plan: 7 – 9 hours of focused work, in tier order.

The full fix is honestly modest — the system was building toward this
diagnosis; the surface fixes from 2026-05-26 evening were the first
half of the recipe. This document is the second half.

---

## 8. What I am not proposing

- **Removing the autopilot.** OTS is the right scaffolding; it just
  needs the productivity gate. Don't throw out the runtime to fix the
  feedback loop.
- **Refactoring `scripts/emit.sh` from scratch.** The function
  contract is fine; the validation surface is missing. Patch don't
  replace.
- **Disabling auto-generated journals.** The autogen approach is
  correct; it just needed Bugs A — E patched (done) and emit-stream
  cleaned up (T2). Hand-written journals don't scale to an
  autonomous runtime.
- **Making `make end` block on quality.** The B-fix already does the
  consumer-side work. The producer-side fix (T1) will starve the
  quality complaint by removing the empty cycles that generate it.

---

## 9. The meta-observation

OTS was bootstrapped by a Claude (commit 999924a6c, "Co-Authored-By:
Claude Opus 4.7"). The bugs that compounded under OTS were all written
by Claudes. The fixes for Bugs A — E were shipped by a Claude. This
audit is by a Claude. The spawned worker that wrote heartbeats 243 — 248
about the rescue arc is another Claude.

What collapses without the human-in-loop is *not* engineering quality
per se. The Claude work is competent across all these surfaces. What
collapses is **the meta-judgment that says "this whole pattern is
wrong, stop and look up"**. A Claude inside a single iteration doesn't
see the corruption pattern building across iterations. The human's
role is the cross-iteration noticing — the "wait, that's been broken
for 25 sessions" perception that an autopilot lacks by construction.

The fix isn't to remove the autopilot or to ask Claude to do better.
The fix is to *give the autopilot the same cross-iteration noticing*
via T3.1 — T3.2: explicit metrics that flatten the pattern into a
single-iteration visible signal that can block the loop.

Once those are in, the autopilot becomes the right partner for an
absent human, instead of a busywork-generator that mistakes telemetry
for progress.

---

**Audit produced by:** session 498 (the user-facing slot, not the
autopilot's increment-counter sessions 499 — 572 that fired during
this conversation). 2026-05-27. Direct user request: "audit long
hard deep. investigate the session journals and live proof activity
feed. what happen when we started the OTS autopilot program?
please propose how to fix it all!"
