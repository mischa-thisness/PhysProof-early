# `driverless_session` — did any of the flagged sessions lose work?

> Session 894. The question s893 left as the better one in the backlog: the
> alarm records that a briefing went unread, not whether that session had
> already done something. Answerable from git, and it was.
>
> Population: every `driverless_session` firing in `JOURNAL/activity.log` plus
> `JOURNAL/activity-archive/*.log`, 2026-03 → 2026-08. **26 firings, 23
> distinct sessions.**

## The answer

**No session lost work permanently. One orphaned work and the next session
rescued it. One was a phantom that never had work to lose.**

| | sessions | evidence |
|---|---|---|
| Real journal (8.8–46 KB) + own commits | **21** | `git log` subjects, journal size, `Auto-generated: no` |
| Auto-stub journal | **2** | s819, s827 |
| Work permanently lost | **0** | — |

### s819 — orphaned, and rescued the next session

`JOURNAL/session-819.md` is a 3.5 KB auto-stub (12 activity events, 102 files
modified). s820's journal names the recovery in its own Outcome line: *"93
orphaned lines of s819 rescued"*, itemised under Files modified as
`scripts/deploy-dashboard.sh`, `docs/DASHBOARD-GUIDE.md`. The rescue was done
by the next session reading the tree. The alarm did not do it and could not
have — it fires at session start, and the orphaning was discovered at close-out.

### s827 — a phantom, and nothing was lost

`JOURNAL/session-827.md` is a 3.6 KB auto-stub with **zero commits under any
subject convention** — the only one of the 23. s826's journal, written that
hour, records the cause:

> "The warm start in between minted `.session-number = 827` for a session that
> did no work, so the number was rewound to 826 before the close-out — the
> accurate record is that nothing happened as 827."

Corroborated three ways:

- The git timeline has no gap: s826's last commit `ffbfccf12` at 15:26, s828's
  first `92936be67` at 15:47 — and that s828 commit is what carried the s827
  stub into the tree.
- The stub's 161 activity events are telemetry at the daemons' 5–65 s cadence,
  consistent with an idle 21-minute window; `Proved: 0`, open 33 → 33,
  done 823 → 823.
- Its one substantive line — *"S786'S CLASS, FOUND AGAIN IN A NEW SPAWN …
  envcheck.sh detaches its environment replay"* — is **s826's** finding (its
  commit message states it), leaking across the auto-journal's session
  boundary. It is not s827 cognition.
- The single artifact minted under the s827 label, heartbeat 548, survives in
  `heartbeats.md:2119`.

The phantom-session guard caught this correctly, at close-out, and rewound the
number. The condition the alarm exists to detect is already handled downstream
by a mechanism that works.

## Why the alarm reads as 21 recurring blockers

**It fires the instant its 25-minute grace expires and never withdraws.**

Firing ages, in minutes, all 26:

```
25 25 25 25 25 25 26 26 26 26 26 26 27 27 27 28 34 37 52 58 67 282 333 706 1054 3251
```

**16 of 26 (61 %) sit at 25–28 minutes** — within three minutes of the
threshold. Only six exceed an hour, and those six (809, 828, 820, 841, 838,
888) all have real journals and commits; they are overnight gaps between
sessions, not abandonments.

**The one true positive fired at 26 minutes**, inside that cluster. So the age
carries no discriminating signal, and raising the grace fixes nothing: at a
60-minute threshold the alarm would have fired six times and been wrong six
times.

## What the predicate can and cannot see

Three states are indistinguishable to it:

1. **cognition missing** — s827. One case in the archive.
2. **cognition present, handshake skipped** — 808, 819, 837, 840, 872, 885,
   886, 887. Eight cases with no ingestion signal anywhere in the log, all
   with real journals and commits. (Absence is meaningful: the archive records
   an ingestion line for ~390 distinct sessions, including every one of
   845–884 and 888–894.)
3. **cognition present, handshake late** — the remaining 14. The marker
   arrives minutes after the alert and silences the predicate forever, but the
   alert is already written.

The message asserted state 1 in all three cases: *"machinery alive, cognition
missing … re-enter with the briefing."* That instruction was correct once in
23 sessions.

## What changed (s894)

Both are `AUTONOMY.md` level 2 under the s837 blanket authorization for
session-lifecycle scripts and detector wiring.

1. **Retraction.** `mark-briefing-ingested.sh` now clears `.driverless-alerted`
   and emits a `calibration` retraction when it stamps the marker, if a live
   episode names this session. A transient overrun becomes a closed episode
   instead of a permanent record. Verified end to end: seeded a live sentinel
   for s894, ran the script, the retraction emitted and the sentinel is gone.
2. **Honest wording.** The alert now says what it measured (no handshake yet),
   cites this audit for what that does not establish, and gives the actionable
   line — run `mark-briefing-ingested.sh` — before "re-enter with the briefing".
3. **A self-test, at last.** The script's header has advertised its seams
   (`PHYSPROOF_DRIVERLESS_ROOT`, `PHYSPROOF_EMIT_SH`) as *"stubbed in the
   sandbox test"* since it was written. There was no sandbox test. There are
   now eight cases driving the real script through those seams, and five
   mutants prove five of them load-bearing:

   | mutant | control that flips |
   |---|---|
   | neutralise the marker check | D silent-once-ingested |
   | neutralise the grace | E silent-inside-grace |
   | neutralise the sentinel | B silent-on-same-episode |
   | neutralise the logged signal (b) | F silent-on-logged-ingestion |
   | neutralise the session_end close | G silent-after-session_end |

   Case H is a cross-file coupling guard: the two scripts are joined only by
   the sentinel's filename, so a rename on either side would make the
   retraction a silent no-op with both self-tests green. **The first version of
   H grepped the bare name and passed on the comment three lines above the
   code** — renaming the variable's value left it green. It is anchored on the
   assignment now. Only mutation would have caught that, and did.

   The test also found a real property on its first run: the sentinel keys on
   `(session, briefing mtime)` at one-second resolution, so two composes in the
   same second are one episode. Harmless live; fatal to a test that reuses one
   staleness offset for two cases.

## What is still true

The predicate itself is **sound** — it correctly detects "marker older than
briefing, grace elapsed". Nothing here weakens it, and case A still fires. What
changed is that it now describes its own reach, and withdraws when the evidence
contradicts it.
