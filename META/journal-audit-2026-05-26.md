# Session Journal Audit — 2026-05-26

**Scope.** All `JOURNAL/session-*.md` files. Triggered by user report
"audit the session journals, they are broken."

**Verdict: CRITICAL.** The journal system is producing systematically
corrupted output for the most recent 25 sessions. The autonomous loop
has been writing self-referential garbage that includes the very quality
complaints firing against the journals.

---

## Status — 2026-05-26 evening (post-fix)

**All five root-cause bugs (A,B,C,D,E) closed end-to-end this session.**

| Bug | Fix commit | Verified |
|-----|-----------|----------|
| A — Goal off-by-N | `a022f48de` | dry-run on session 499: Goal falls back to neutral template |
| B — recursive corruption storm | `a022f48de` | dry-run: "What we advanced" section clean of `journal_quality` complaints |
| C — SVG bleed into prose | `a022f48de` | dry-run: no `<svg width=...` bullets in any section |
| D — direct-landed proofs missed | `8f0519a15` | dry-run on session 498: 22 of 40 real proofs surface (was 0) |
| E — missing journals 471/472/473 | `43d787e4b` + R2 (`05e78c507`) | placeholders created; new-gap detector emits `stuck` event |

**R2 banner-annotation pass** (`05e78c507`): 21 corrupt stubs (478-498)
and 3 missing placeholders (471-473) carry honest in-file markers.

**Consumer-side defense in depth** (`d74abff63`): `journal-quality.py`
now recognises three banner markers (corrupt-stub, missing-placeholder,
legacy phantom-stub) and returns an `excluded` result that downstream
modes (--all / --top / --summary / single-file) filter out — so a
banner-marked stub no longer fires `JOURNAL BELOW STANDARD` events that
the now-fixed autogen would have re-embedded.

**Heartbeats 243 and 244** in `Claude.Nature.md` document the rescue
arc and the audit-first-then-ship pattern.

The original audit findings below are preserved verbatim for posterity.

---

---

## 1. Damage map

| Range | Status | Detail |
|-------|--------|--------|
| 001 — 006 | OK | Hand-authored, 1.8 — 5.3 KB, normal structure |
| 007, 008, 010 | known phantom-stubs | Marked at top: "Phantom-stub journal … 2026-05-26 audit". Preserved for numbering continuity. |
| 009, 011 — 460 | OK | Real content, hand-written or properly auto-generated |
| 461 — 470 | OK | 12 — 19 KB, signal-rich (`signal=3—28` matches per file) |
| **471, 472, 473** | **MISSING** | Files don't exist. No `.svg`, no `.md` |
| 474 | partial | 8.7 KB autogen, some signal preserved |
| 475 — 477 | degraded | 3.5 — 4.5 KB autogen, SVG XML bleeding into bullet text |
| **478 — 498 (21 files)** | **CORRUPT STUBS** | 3.85 — 3.93 KB, byte-near-identical, all auto-generated, all recursively contain `journal_quality: JOURNAL BELOW STANDARD` complaints from earlier sessions |

**Real proofs being lost.** `JOURNAL/activity.log` contains **40 `proved`
events** with 40 unique theorem names from this very session and recent
ones (e.g. `AnalyticOrbit.inner_sum_smul_seq_sum_smul_eq_shifted_ofReal`,
`AnalyticOrbit.norm_sq_sum_smul_seq_eq_real`, the entire Step 5 bilinear
arc). Every one of the 21 corrupt stubs claims **"No sorrys proved this
session."** That claim is false; the events are in the log, the journal
generator just doesn't see them.

---

## 2. Root-cause bugs (in `scripts/generate-auto-journal.py`)

### Bug A — Goal line off-by-N

`scripts/generate-auto-journal.py:174-180`:

```python
goal = ''
for e in events.get('strategy', []) + events.get('other', []):
    if 'session_start' in e.get('type', '') or 'strategy' in str(e):
        goal = e.get('payload', '')[:200]
        break
```

The predicate `'strategy' in str(e)` matches **any** event whose
dict-string contains the substring `strategy` — which is every event
because Python's `str(dict)` includes the key names and the events dict
has a `'strategy'` bucket. The loop picks the *first* such event, which
is whatever `mark-briefing-ingested.sh` seeded at the most recent
briefing-ingest moment. When the loop yielded mid-window and resumed at
session K+M without re-seeding, the Goal pins to session K's seed text
`"session K starting"`. That is why session-498's Goal says
`"session 491 starting"` and the off-by-N drift is monotonic across
the 21 corrupt files.

### Bug B — `journal_quality` complaint storm (recursive corruption)

`scripts/generate-auto-journal.py:221-228`:

```python
sections.append('## What we advanced but didn\'t complete\n')
attempts = events.get('attempt', []) + events.get('stuck', [])
if attempts:
    for a in attempts[:10]:
        sections.append(f'- `{a["context"]}`: {a["payload"][:120]}')
```

The `stuck` bucket catches every `journal_quality` event emitted by
`scripts/journal-quality.py` running in the session-end pipeline. Those
events have payload `JOURNAL BELOW STANDARD (33/100). Missing standard
sections in JOURNAL/session-K.md. Threshold 60 = GOOD; FAIR/POOR is …`
truncated at 120 chars. The check runs many times per session, so the
"What we advanced" section becomes 10 identical complaints.

**The corruption is self-amplifying.** Journal K's stub is written →
`journal-quality.py` scans K, finds it below standard, emits `stuck`
events → those events sit in `activity.log` → session K+1's autogen
generator reads them → K+1's stub embeds the K complaints. Now K+1 is
also below standard. By session 481+ each stub carries 10 complaint
lines.

### Bug C — SVG event payload truncation into prose

`scripts/generate-auto-journal.py:251-253` (insight branch) and the
"Formalization insights" section: insight events whose payload IS an
SVG (every celebration event) get their first 120 chars dumped as
markdown bullets:

```
- <svg width="900" height="70" xmlns="http://www.w3.org/2000/svg"><rect width="900" height="70" fill="
```

These are unrenderable garbage strings in prose context. The fix is to
filter event sub-types (skip `context^=celebration_` or detect
`payload.startswith('<svg')`).

### Bug D — `.session-start-sorry-db` reset on loop resume erases proof attribution

`scripts/session-loop.sh:475`:

```bash
cp .sorry-db .session-start-sorry-db 2>/dev/null || true
```

On every loop resume (which happens many times per "session" in the
autonomous-loop sense), the baseline snapshot gets overwritten to the
current state. `diff_sorry_db` then sees zero proofs even when 5 proofs
landed earlier in the same session. This is why all 21 stubs report
"No sorrys proved this session" despite the activity log showing real
proved events.

### Bug E — Missing 471, 472, 473

No journals exist for these three session numbers. Most likely cause:
the phantom-session guard in `start-session.sh:36` (per CLAUDE.md
documentation) reused the prior session number when the previous
journal was a fresh auto-stub with no new proved events, but the
counter still incremented elsewhere, leaving a gap. Alternative: the
loop yielded between iterations and the journal was never created.
Either way, three real sessions of activity have no journal record at
all.

---

## 3. Downstream impact

- **Meta-review (`META/review-2026-05-26.md`) is corrupted upstream.**
  The 2026-05-26 review reports `manual_activity: 3.2/15 ·
  thinking: 0.0/3 · svg: 0.0/1` per-session avg over 20 sessions. That
  number is generated from journal *content*, not from `activity.log`
  directly — so it reflects the broken stubs, not actual work.
- **Dashboard quality pill misleads.** The "Journal quality" widget
  reports BELOW STANDARD scores that are real, but the corrective
  loop they were meant to trigger has instead deepened the corruption.
- **`make end` / autonomous-loop confidence indicator broken.** The
  loop has been cycling through "successful" iterations whose journal
  artifacts are garbage. Stop-reason logging
  (`scripts/session-loop.sh:75`) cannot distinguish.
- **History loss.** The session-247 honest-count framework depends on
  the journal record. 21 + 3 = 24 sessions of work over roughly
  2026-05-25 — 2026-05-26 have no usable journal narrative.

---

## 4. Recovery options

### R1 — Reconstruct from activity.log + git log (high fidelity)

Both inputs are intact. For each session in [474—498]:

1. Identify the session's time window from `.session-number` history
   (the file's mtime ladder) or from `git log --format='%aI %s'`
   filtered by commit prefix and author.
2. Grep `JOURNAL/activity.log` for events in that window. The `proved`
   events are gold: each carries the theorem name and a one-line
   strategy description.
3. Grep `git log` for commit messages in that window. ST-A* commits
   contain the real session narrative.
4. Run a corrected autogen pass.

**Estimated cost.** ~5-10 min per session if scripted; a Python helper
that does the window-correlation in a single sweep over all 21 sessions
would cap at ~1-2h.

### R2 — Annotate and freeze (low cost, honest)

Mark all 21 corrupt stubs and 3 missing sessions with a banner —
similar to the existing phantom-stub banner on session-007:

```
> **Auto-generated corrupt stub.** This file was produced by a broken
> generator (see META/journal-audit-2026-05-26.md). Real session
> content is in activity.log and the git log. Preserved for numbering
> continuity; not re-generated.
```

This honors the project's honesty culture (don't fabricate retroactive
content) and matches the s007 precedent.

### R3 — Hybrid

R1 for sessions where significant proofs landed (per activity.log
proved-event density), R2 for low-activity sessions.

Activity-log proved-event count by session (from grep windows):
sessions with ≥ 3 proofs warrant R1; the rest get R2.

---

## 5. Prevention plan (post-fix)

In recommended fix order:

1. **Bug B fix** (`scripts/generate-auto-journal.py:222`) —
   filter `events.get('stuck', [])` to drop entries whose `context`
   starts with `journal_quality`, `ots_spawn`, `emission_compliance`,
   or other meta-system contexts. Whitelist real proof-attempt
   contexts only.
2. **Bug C fix** — in any section building bullet lists from event
   payloads, skip entries where `payload.startswith('<svg')` or
   `context.startswith('celebration_')` or `context.startswith('heartbeat_')`.
3. **Bug A fix** — replace `'strategy' in str(e)` with explicit
   `e.get('type') == 'strategy'` AND require the payload to NOT match
   `^session \d+ starting$` (or require an explicit `goal` event type).
4. **Bug D fix** — make `.session-start-sorry-db` reset conditional on
   actual session boundary (briefing ingestion or `make session`), not
   on loop resume. Move the cp from `session-loop.sh:475` to a
   session-boundary-only path.
5. **Bug E prevention** — add a session-number monotonicity check at
   start-session.sh that BLOCKS if a gap is created without explicit
   `--allow-gap`.
6. **Standing safeguard** — make `make end` refuse to commit when
   `journal-quality.py` returns < 60, unless `FORCE_LOW_QUALITY_JOURNAL=1`
   is set. This converts the silent loop drift into a loud failure.

---

## 6. Recommended next step

The user asked for an audit. This report is the audit.

Two natural follow-ups, in order:

(a) **Apply R2 (annotate banners) immediately** — single-script pass,
no fabrication, ~10 min. Honors the honesty rule. Stops the
self-amplifying corruption (banner-marked stubs will not be re-fed
into future generators because their content is meta-prose, not
proof-attempt data).

(b) **Fix the bugs in priority order B → A → D → C → E.** Each is a
small surgical change to one script. Total ~1-2h.

(c) **Optional R1 pass** for the handful of sessions (e.g. 470—475
where the AnalyticOrbit Step 5 arc landed) where high-value proof
narrative deserves reconstruction.

Awaiting decision on which of (a), (b), (c) to ship first.

---

**Audit produced by:** session 498, 2026-05-26, in response to
direct user request. Cross-references:
`scripts/generate-auto-journal.py`,
`scripts/session-loop.sh:475`,
`scripts/journal-quality.py`,
`JOURNAL/activity.log` (1.3 MB, intact),
`META/review-2026-05-26.md`.
