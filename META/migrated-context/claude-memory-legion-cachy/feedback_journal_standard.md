---
name: Journal section template is a standard, not a default
description: Every session journal targets an honest ≥95 score; the entire recent shortfall is 3 mechanical drift points; journal=technical record, heartbeats=reflection (no overlap)
type: feedback
originSessionId: 57df0d99-c154-4907-92ef-c7ee564dffef
---
Every `JOURNAL/session-NNN.md` carries the full canonical section set and
targets an **honest ≥95/100** on `scripts/journal-quality.py`. 100 is
reachable on a normal proof session; a rare genuinely-thin session may land
in the 80s honestly — that is acceptable. **Never fabricate** calibration or
pattern entries to clear the floor (this is an honesty-culture project).

**Why:** Recent journals (s605–609) scored 78–84 while three exemplars
(194/209/249) hit 100. Ground-truth scoring showed the entire gap lives in
exactly **three dimensions**; density/specificity/literature/originality are
already maxed every session. The three drift points (each feels locally
justified under loop pressure, cumulatively turns journals into
commit-message extensions):

1. **Merging `## What we proved` into `## What we advanced`** — keep BOTH
   headers. Costs coverage.
2. **Dropping `## Proof patterns discovered`** — always include it, with `-`
   dash bullets >60 chars. Feeds BOTH coverage AND strategy-depth.
3. **Writing `## Difficulty calibration` as a prose verdict** ("TRIVIAL–EASY,
   built first try") instead of `` - `decl`: rated X, actually Y — reason ``
   bullets (the only form the scorer matches; ~3 entries → 10/10). You always
   had a going-in expectation, so this content is honestly available.

Two more scored-form rules: strategy bullets must start with `-` (numbered
`1.` lists do NOT count) and exceed 60 chars; keep decl/lemma names in
`backticks` for specificity.

**How to apply:** Before `make end` / `session-loop.sh resume`, run
`make journal-lint` (or `python3 scripts/journal-quality.py --diagnose
JOURNAL/session-NNN.md`). It names each short dimension and the exact fix.
`end-session.sh` warns + emits a `stuck journal_quality` event below the 95
floor and prints the same diagnosis — but **never blocks** the loop
(`feedback_loop_never_stop_early.md`). Honor the warning by returning to the
journal before re-cycling.

**No redundancy with heartbeats (the second half of the directive):** the
lossy dimensions are all *concrete technical* content (calibration tables,
reusable proof patterns, theorem-by-theorem proved list) — exactly what
heartbeats do NOT carry. Heartbeats hold the reflection ("what I noticed
about my process / what I'm wondering"). So raising the score and avoiding
heartbeat duplication are the SAME move: keep the journal a dense technical
record, push reflection to `heartbeats.md`. Reflective prose in the journal
both duplicates heartbeats and dilutes the specificity ratio.

**Tooling added (s610):** `journal-quality.py --diagnose` + `make
journal-lint`; floor raised 60→95 in `end-session.sh`; rubric de-gamed —
the calibration regex no longer scores a bare "→ word" (requires a real
predicted-vs-actual shape), and `What we proved`/`What we advanced` now share
one coverage slot so a no-proof session isn't pushed to invent a section.
The 100/100 exemplars (194/209/249) were re-checked and do not regress.

See [[feedback_write_journals.md]] (stubs must be enriched) and
[[reference_claude_nature.md]] (heartbeat conventions).

## Former index line (preserved verbatim at the s646 trim)

- [feedback_journal_standard.md](feedback_journal_standard.md) — **s610** — Journals target honest ≥95 (was ≥60); whole shortfall = 3 mechanical drift points (merged What-we-proved, dropped Proof-patterns, prose-not-`rated X actually Y` calibration); `make journal-lint`/`--diagnose` names gaps; journal=technical record, heartbeats=reflection (no overlap); never fabricate to clear floor
