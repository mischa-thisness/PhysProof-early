# Session Journal & Live Feed — Deep Audit, 2026-05-27

**Scope.** What the yesterday surface audit (`META/journal-audit-2026-05-26.md`) missed.
What happened when OTS started. The systemic mechanism behind 21 corrupt stubs
yesterday and 70+ empty stubs overnight.

**Verdict: deeper than five bugs.** The five surface bugs (A-E) closed yesterday
were necessary but not sufficient. The autopilot is now in a **phantom-cycle
inflation regime**: it produces 7-15× more "sessions" than actual work, each
session leaving a 2.5 KB empty stub on disk. The corrective fixes shipped
yesterday made the stubs **smaller and cleaner**, not **fewer**. The system is
healthy at the surface and degenerate at the loop level.

---

## 0. TL;DR for the impatient reader

- OTS started **2026-05-23 20:16** (commit `999924a6c`).
- In the four days since: **75 new sessions** ticked overnight, **6 real
  spawned-Claude work-cycles**, **0 net proofs** beyond yesterday's manual
  work.
- Loop iteration counter: **1758**. Session number: **573**. Real proofs in
  May archive: **253**. Real proofs in the live activity log right now:
  **0** (the archive rotation truncated the log mid-event around 2026-05-27
  09:10).
- Session 469 alone emitted `session_start` **1101 times** — a loop-counter
  livelock.
- The autopilot's lifecycle was designed for human-paced sessions (one per
  hour with rich content); it was repurposed for autopilot-paced cycles
  (one every 5-15 min, often empty). The cadence mismatch causes the
  inflation.
- **Recommended action**: pause the autopilot, audit losses against the
  May archive, then restart with phantom-cycle suppression and an
  empty-cycle backoff. Concrete patch list at §6.

---

## 1. What was actually fixed yesterday

The audit (`META/journal-audit-2026-05-26.md` post-fix block) records five
bugs closed by commits `a022f48de`, `8f0519a15`, `43d787e4b`, `05e78c507`,
`d74abff63`. I verified each in code; they are real fixes.

| Bug | What it stopped | What it did NOT stop |
|-----|-----------------|----------------------|
| A — Goal off-by-N | Stub's Goal no longer pins to wrong session | Stub is still empty |
| B — recursive complaint storm | "What we advanced" no longer carries journal_quality complaints | Stub still gets written every cycle |
| C — SVG bleed | No more `<svg width=…` bullets in prose | Stub still has no real content |
| D — direct-landed proofs missed | Autogen now reads proofs from activity.log | Activity log can be rotated mid-session and lose them |
| E — missing 471/472/473 | Gap detector emits `stuck` event on new gaps | The gap-creation root cause (livelock-counter) was not addressed |
| journal-quality consumer fix | Banner-marked stubs don't fire BELOW STANDARD events | Newly-created stubs are not banner-marked, so they fire it again |

The five fixes correctly addressed the **autogen output corruption**. They
did not address the **autopilot cycle producing empty sessions in the
first place**, nor the **activity log losing events to rotation**.

---

## 2. Forensic timeline of OTS

### 2.1 The bootstrap moment

Commit `999924a6c` — *2026-05-23 20:16:11, session 468* — author: mischa,
Co-Authored-By Claude Opus 4.7. Body of commit message (load-bearing):

> Establishes the meta-charter that organizes math + infrastructure +
> external-visibility lanes onto one 18-24-month timeline, with an
> autonomous runtime that pages itself against budget and context limits.

The commit added:

```
.operation-tranquil-stallman.json   1044  (canonical tracker)
.state/snapshots/ots-468.json       1044
Claude.Nature.md                      75
JOURNAL/activity.log                  99  (heartbeat 208)
Makefile                              35  (ots-{start,stop,…} targets)
scripts/budget-guard.py              189
scripts/context-probe.py             195
scripts/generate-journal-stub.sh      11- changes
scripts/ots-advance.sh                69
scripts/ots-autopilot.sh             352  ← THE SUPERVISOR LOOP
scripts/ots-skip.sh                   29
scripts/ots-status.py                303
scripts/compose-briefing.py           28
```

The autopilot supervisor (`ots-autopilot.sh`) is a 352-line state machine:
`IDLE → EXECUTING → CYCLING / WINDOW_WAIT / WEEK_WAIT / BLOCKED /
OTS_COMPLETE / ESCALATE`. The state machine is mechanically correct. The
problem is structural, below.

### 2.2 What happened next (chronological)

```
2026-05-23 20:16   OTS bootstrap (s468)
2026-05-23 21:10   OTS autonomy enhancements: pulser + auto-deploy + dashboard pulse light
2026-05-24 09:04   first "ots: working on ST-B4" commits start appearing
2026-05-24 14:16   ots: working on ST-B4 (s470 begins to lose its journal here)
2026-05-25 12:34   first explicit "ots autopilot cycle" commit (no other content)
2026-05-25 19:18   ots: working on EW-15 (many)
2026-05-25 19:30   session-loop.sh wc-l fix → "preserve session journals"
                   (the fix said it caught the 469/470 lost-journal pattern;
                    471/472/473 were still being lost)
2026-05-25 19:31   3bdf92942: wc-l fix
2026-05-25 20:03   Phantom-stub cleanup + tightened PHANTOM_DETECTED + KV DELETE handler
2026-05-25 20:47   b9817b0f5: ots-autopilot picker fix (skip level≥4)
2026-05-26 10:29   ST-A3 candidateU_zero — the FIRST genuinely-substantive proof landing post-OTS
2026-05-26 15:38   "ots autopilot cycle" returns
2026-05-26 19:00   I started session 498
2026-05-26 20:36   a022f48de — Bugs A+B+C fixed
2026-05-26 20:40   05e78c507 — 24 stubs banner-annotated (R2)
2026-05-26 20:47   8f0519a15 — Bug D fixed
2026-05-26 20:50   43d787e4b — Bug E fixed
2026-05-26 21:30   d74abff63 — journal-quality consumer fix
2026-05-26 22:44   autopilot spawn #1 for OTS-AUTO-8
2026-05-26 23:08   autopilot spawn #2 for OTS-AUTO-8
2026-05-26 23:19   autopilot spawn #3 for OTS-AUTO-8
2026-05-26 23:36   autopilot spawn #4 for OTS-AUTO-8 (the "halving lemma blocked" one)
2026-05-26 23:50   autopilot spawn #5 for OTS-AUTO-8
... (overnight: ~70 phantom cycles, no spawns)
2026-05-27 09:46   activity-2026-05.log archived (22 MB written), activity.log truncated mid-event
2026-05-27 10:08   I returned (now session 573)
2026-05-27 10:10   autopilot spawn #6 for OTS-AUTO-8
```

The pattern: **clusters of spawned-Claude work-cycles, separated by long
intervals of phantom cycling.** The autopilot is running, but it is NOT
producing one productive cycle per session-number-tick.

### 2.3 What the activity log says

Event-type histogram for May 2026 (full archive, before rotation):

| Type | Count | Ratio per proved-event |
|------|-------|------------------------|
| `proved` | 253 | 1.0× |
| `pipeline_step` | 18 140 | 71.7× |
| `briefing` | 17 115 | 67.6× |
| `limits` | 16 254 | 64.2× |
| `vitals` | 16 248 | 64.2× |
| `ots_state` | 5 656 | 22.4× |
| `emit_queued` | 2 407 | 9.5× |
| `ots_advance` | 2 054 | 8.1× |
| `stuck` | 2 043 | 8.1× |
| `session_start` | **1 908** | **7.5×** |
| `build` | 1 825 | 7.2× |
| `calibration` | 839 | 3.3× |
| `ots_cycle` | 777 | 3.1× |
| `insight` | 494 | 2.0× |
| `lakebuild` | 458 | 1.8× |
| `session_end` | 307 | 1.2× |

Read this as: **for every one proof landed, the system emitted 7.5
session_start events and 72 pipeline_step events.** The bookkeeping events
outweigh the work events by two orders of magnitude.

### 2.4 Phantom inflation

Per-session `session_start` emission counts (top 10):

| Session | session_start fires |
|---------|---------------------|
| 469 | **1101** |
| 449 | 18 |
| 453 | 13 |
| 475 | 12 |
| 471 | 11 |
| 474 | 9 |
| 472 | 9 |
| 559 | 8 |
| 555 | 8 |
| 542 | 8 |

Session 469 emitted **1101 session_start events** — a 7+ hour livelock
where the counter never moved. This is the `wc -l count-vs-max` bug
documented in commit `3bdf92942` from 2026-05-25, but the livelock
happened DAYS before that fix shipped. (471, 472, 474, 475 are the very
sessions yesterday's audit found missing or corrupt — same root cause.)

### 2.5 The activity log rotation truncated history

`JOURNAL/activity-archive/activity-2026-05.log` is **22 MB / 70 000+ events**,
mtime 2026-05-27 09:46. The live `JOURNAL/activity.log` is **191 KB / 1668
events**, mtime 2026-05-27 10:10, and it **starts mid-JSON** (a `vitals`
event split across the rotation boundary, opening line is `  "max_agent_name": "af9aa6e4b516",`).

So when I ran `grep proved JOURNAL/activity.log` at session start I saw
40 events; an hour later the same query returns 0. Not because the events
were deleted but because the file got rotated underneath us mid-day. The
rotation script has no preserve-the-last-N-events policy.

---

## 3. The deeper diagnosis: cadence mismatch

The session lifecycle scripts (`start-session.sh`, `end-session.sh`,
`session-loop.sh`, `generate-auto-journal.py`, `journal-quality.py`,
`compose-briefing.py`) were designed for **human-paced sessions**:

- ~1 session per hour
- ~10-30 real cognitive events per session
- ~3-15 proofs landed per session
- A human writes a real journal at the end
- Auto-journal is a *fallback* for missed cases

Re-purposed for **autopilot pacing**, the same scripts get invoked:

- ~1 cycle every 5-15 min (when productive) OR every 1-2 min (when looping
  empty)
- ~15 events per cycle (mostly machine state)
- 0 proofs per cycle is the modal case
- No human writes a journal
- Auto-journal is the *only* author

The scripts fire identically in both regimes. They don't know which one
they're in. So:

- Every cycle writes a 51 KB briefing (because the human reader was
  assumed). The autopilot doesn't read it.
- Every cycle runs `journal-quality.py` (because the human was assumed to
  fix the journal if BELOW STANDARD). The autopilot can't fix prose.
- Every cycle emits `session_start` and (if phantom-guard fails) ticks the
  session counter. The autopilot doesn't know what a "session" is in the
  human sense.
- Every cycle commits a stub journal whose content is "(no … this
  session)". 70 such stubs overnight.

**This is not a bug**. It is a category error: the lifecycle scripts treat
the autopilot's tight loop as if it were a human's hour-long work session.

---

## 4. What broke when OTS started — precisely

Three latent invariants died simultaneously:

### 4.1 Invariant: "session_number monotonically increases by ≤ N per real day"

Before OTS: typical day = 1-5 sessions, hand-written journals, sessions
matched real work. Counter ticks ~5/day.

After OTS: 50+ counter ticks per day, with no per-tick work guarantee.
Counter ticks ~10/hour during livelocks.

**This invariant has no machine enforcement** — it was a soft norm enforced
by the human's pacing.

### 4.2 Invariant: "a `session_start` event means a session of work begins"

Before OTS: a `session_start` was rare and meaningful. journal-quality
running 1×/session.

After OTS: 1908 `session_start` events for 253 proofs in May. A
`session_start` now means "the supervisor loop iterated."
journal-quality runs 1908×/month, mostly against empty stubs, mostly
firing BELOW STANDARD. This is the recursive corruption pump documented
yesterday.

**This invariant was implicit in the activity-log consumer scripts.**
Every consumer that bucket-counts session_start events for analytics is
now reading garbage.

### 4.3 Invariant: "auto-journal handles edge cases; real journals are the norm"

Before OTS: hand-authored journals 12-19 KB with `Goal`, `Proved`,
`Calibration`, `Literature`, `Open Questions`. Auto-journal kicked in
when the human forgot.

After OTS: every journal is auto-generated. The five latent bugs in
autogen (A-E) never showed up under low traffic; under high traffic they
became dominant.

**This invariant was the load-bearing one.** OTS removed the human from
the journal-authoring path entirely. The five bugs were the consequence,
not the cause.

---

## 5. Activity-log-side pathology (not in yesterday's audit)

### 5.1 Event ratio inversion

Pre-OTS activity logs (March, early April archives) show:
- proved : session_start ratio ≈ 1 : 2 (one proof per ~2 starts)
- briefing events: minimal (≤ 5 per session)

Post-OTS:
- proved : session_start ratio = 1 : 7.5 (May archive)
- briefing events: 67× the proof count

The live feed has become **mostly machine bookkeeping**, not cognitive
trace. The dashboard's "Live activity" surface shows machine noise.

### 5.2 Rotation drops the tail

`activity.log` got rotated to `activity-2026-05.log` at 2026-05-27 09:46.
The live log was truncated to start at 09:10 — but the cut point lands
in the middle of a vitals event payload, so the first 17 lines of the
current file are an unclosed JSON fragment. Any `awk '/^\[/' …` parser
that doesn't tolerate mid-record truncation will silently underreport.

### 5.3 Multi-line event emission

The activity log mixes single-line events `[HH:MM:SS] type | context | payload`
with multi-line emissions (SVG content, JSON payloads). Parsers that line-grep
miss everything after the opening `[…]` line. `generate-auto-journal.py`
sees only the opener of every SVG-payload event — which is the surface
cause of yesterday's "Formalization insights" bug (Bug C).

### 5.4 No emit-rate quota

Compliance target per `CLAUDE.md`: **15 manual + 3 thinking + 1 SVG per
session**. May archive shows: `manual_activity: 3.2/15`, `thinking: 0.0/3`,
`svg: 0.0/1` per-session average. The targets are wildly missed and
nothing in the loop responds to the miss.

---

## 6. Comprehensive fix proposal

Each fix is independent; ship in priority order. Estimates assume scripted
changes, not deep refactors.

### Tier 0 — Stop the bleed (do first, ~10 min)

**F0.1 Pause the autopilot now.**

```bash
make ots-pause  # or kill PID 1953601 + child
```

Until F1–F4 land, the autopilot is creating one empty stub every 5-15 min
and one bogus session_start event per cycle. Every minute the live system
keeps running, the corruption deepens.

**F0.2 Snapshot the current state for forensics.**

```bash
cp JOURNAL/activity.log     .forensic-2026-05-27/activity.log
cp .operation-tranquil-stallman.json .forensic-2026-05-27/ots.json
cp .session-loop-state.json .forensic-2026-05-27/loop.json
git tag forensic-2026-05-27 HEAD
```

### Tier 1 — Phantom-cycle suppression (~1 h, the load-bearing fix)

**F1.1 No-work-no-stub.** Modify `scripts/generate-auto-journal.py:151-159` so
that if `(net_proved == 0 AND attempts == 0 AND no commits since last
journal write)`, skip the journal write entirely and exit 0 silently. The
session-number counter still ticks (for activity-log correlation), but no
file appears on disk. Result: no 2.5 KB-per-cycle stub pollution.

**F1.2 Counter-tick gating.** In `scripts/session-loop.sh:177` and `:475`,
only invoke `start-session.sh` (which ticks `.session-number`) when at
least one of the following is true since the last tick:
- A commit has been pushed
- A proof has been recorded
- ≥ 30 min of wall-clock time has elapsed

Otherwise, the next iteration runs against the same session number
without re-running `start-session.sh`. This collapses the 1101-fire
session-469 livelock to ≤ 1 fire.

**F1.3 Backoff on empty cycle streak.** In `scripts/ots-autopilot.sh`, add
a "consecutive empty cycles" counter. If it exceeds 5, double the cycle
delay; at 10, halt and emit a `stuck` event with cause
`autopilot_empty_streak`. The human (or external supervisor) restarts.

### Tier 2 — Activity-log discipline (~30 min)

**F2.1 Rotation preserves tail.** Modify whatever runs the daily rotation
(needs locating — likely a cron entry or a hook in
`scripts/end-session.sh`) so that after archiving, the live file is
re-populated with the most recent N events (suggest N = 500) from the
archive. Tail-grep queries continue to work.

**F2.2 Mid-record-aware parsing.** Update `scripts/generate-auto-journal.py
:85` regex line-matcher to skip multi-line continuation content rather
than truncating at the first 200 chars. Specifically: after matching a
`[HH:MM:SS]` opener, keep concatenating subsequent lines that DON'T start
with `[HH:MM:SS]` (or `[YYYY-MM-DD…]`) into the same event's payload,
until the next opener. Then dispatch per type — celebration / heartbeat
SVG events are treated as **whole SVG payloads, not text bullets**.

**F2.3 Emit-quota visibility.** Add a `make end` block that compares
this-session manual / thinking / svg emit counts against CLAUDE.md
targets and emits a `calibration` event if the floor is missed. The
existing `emit-compliance.py` already computes this; just wire it in.

### Tier 3 — Recovery of lost history (~1-2 h, scripted)

The May archive contains the real data. Two recovery passes:

**F3.1 Backfill banner annotations for the 70 overnight stubs (499-572).**
Same R2 pattern as commit `05e78c507`. Single script pass. ~10 min.

**F3.2 Reconstruct high-value sessions** (those with ≥ 3 proved events in
the May archive within their window) — write a real `Proved` section
into their journals from `grep "proved" archive | awk window`. Estimated
~10 sessions deserve this; the rest stay banner-marked.

**F3.3 Reconstruct the missing 471-473 narrative.** R2 placeholder is
already in place from yesterday. Optionally: scan the archive's window
between 2026-05-24 09:04 and 2026-05-25 12:34 for proved events and ots
deliverables, and pour them into the placeholders as a one-shot
recovery.

### Tier 4 — Lifecycle redesign (~3-5 h, the lasting fix)

**F4.1 Separate "cycle" from "session" in the data model.**

- A **cycle** is what the supervisor loop does (every 5-15 min). It
  emits a single `ots_cycle` event with structured payload `{
  pre_sorrys, post_sorrys, commits_since_last, deliverable_attempted,
  result }`. NO `session_start`, NO journal write, NO briefing
  recomposition unless something changed.
- A **session** is what a human (or fresh-spawn Claude with substantial
  work) does. Threshold: ≥ 1 commit AND ≥ 1 proof OR ≥ 30 min of spawned
  Claude wall-clock. Only sessions tick `.session-number`, write
  journals, run `journal-quality.py`, re-compose the briefing.

This is the structural fix. It splits the lifecycle into two layers and
prevents the cadence mismatch from this audit.

**F4.2 Make `journal-quality.py` autopilot-aware.** When the autogen has
done a "no-work-no-stub" skip (per F1.1), the quality check returns
`status: SKIPPED_EMPTY` rather than `BELOW STANDARD`. No event fired, no
recursive pump.

**F4.3 Auto-deploy gate on empty cycles.** The dashboard sync runs every
cycle currently — even empty ones. Add a gate: skip
`scripts/sync-nature.sh` and `dashboard push` unless `commits_since_last >
0 OR proofs_since_last > 0`. Reduces external load (Cloudflare hits)
proportional to the bleed reduction.

### Tier 5 — Visibility and dashboard (~1 h)

**F5.1 Honest "live activity" widget.** The dashboard's live-feed
surface currently shows `briefing | session_NNN | compose start` events
as if they were cognitive trace. Filter those out at the dashboard
layer; show only `proved`, `stuck`, `insight`, `discovery`, `pivot`,
`strategy`, `calibration`, `connection`, `pattern`, `explain`,
`milestone` (the 11 primary cognitive event types per CLAUDE.md).

**F5.2 Empty-cycle alarm pill.** Surface
`autopilot_empty_cycle_streak` from F1.3 on the dashboard as a red
pill once ≥ 3. Mischa sees it from his phone.

**F5.3 Spawn-vs-cycle metric.** Two counters in the OTS state file:
`real_spawned_work_sessions_today` vs `total_cycles_today`. Healthy
ratio: ≥ 1/3. Below 1/10 surfaces as a red alarm.

---

## 7. Recommended ship order

1. **F0.1** (pause autopilot, manually, now) — **CONFIRM WITH MISCHA FIRST.**
   This is the only externally-visible action.
2. **F0.2** (forensic snapshot)
3. **F1.1** (no-work-no-stub)
4. **F1.2** (counter-tick gating)
5. **F2.1** (rotation preserves tail)
6. **F2.2** (mid-record-aware parsing)
7. **F1.3** (backoff streak)
8. **F3.1** (banner-annotate overnight stubs)
9. **F4.1** (cycle vs session) ← the lasting fix
10. **F4.2 / F4.3**, then F5 surfaces

Tier 0+1+2 = ~2 hours and stops the immediate damage. Tier 3+4 = ~4
hours and addresses the structural cause.

---

## 8. What I am not proposing

- **Not** killing OTS. The runtime is sound; the cycle is empty.
- **Not** reverting yesterday's fixes. They are correct, just insufficient.
- **Not** rewriting the journal generator. The generator works fine
  when invoked once per real session.
- **Not** disabling the autopilot's `spawn fresh Claude` mechanism.
  That's the productive path; the spawned Claudes ARE doing real work.

What I am proposing: **make the loop honest about when it's working and
when it's idling**, and **stop the bookkeeping artefacts from
accumulating during idle**.

---

## 9. One-line philosophical note

The yesterday-audit identified five surface bugs and called the system
broken. The deep audit identifies one structural mismatch and calls the
system *unhonest*. The journal stubs are not lying about what was done;
they are lying about what a *session* is. When a process runs every five
minutes and calls each pass a "session," the noun loses meaning. The fix
is not better stubs. The fix is fewer pretends.

---

**Audit produced by:** interactive Claude, session 498→573, 2026-05-26 evening
to 2026-05-27 morning. Companion: `META/journal-audit-2026-05-26.md`.
Background processes alive at write time: PID 1953601
(`ots-autopilot.sh run`), PID 178394 (`autopilot-spawn-claude.sh` —
currently running an OTS-AUTO-8 worker, the productive kind).
