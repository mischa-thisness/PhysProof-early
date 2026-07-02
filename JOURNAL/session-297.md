# Session 297 — 2026-04-23

## Goal

Session 296 caught a numeric drift in CLAUDE.md by hand (163
experiments → actual 176). Session 297 follows the session-289 →
session-290 template: when a reader-discovery surfaces a drift
class, the next iteration automates its detection with a linter +
self-test fixtures that codify the drift as a regression.

## Outcome

**One atomic commit (`4989f104`), 252 insertions / 1 deletion.**

### Commit — `4989f104` — `scripts/check-doc-freshness.py` + `make doc-freshness`

New linter that extracts numeric patterns from a doc and compares
them against canonical live sources:

| Pattern in doc | Live source |
|---|---|
| `N experiments across M files` | `data/experiment-benchmark.json` `stats.total_experiments` / `total_files` |
| `Extract N experiments` | same |
| `N genuine (proofs)` | `.proof-kind-summary.json` `counts.genuine` |
| `Headline done: N` | `.proof-kind-summary.json` `headline_done` |
| `N axioms across M files` | `.axiom-stratification.json` `stats.total_axioms` |

Self-test fixtures (5):

- `s296-pre-fix` — 163 experiments / 53 files claim: **flagged** (claimed 163, live 176)
- `s296-post-fix` — 176/51 claim: **clean**
- `no-numeric-claim` — prose with no counts: **clean**
- `double-literal` — "Extract 163 experiments" table row: **flagged**
- `code-example-guard` — bare numbers in code examples: **not flagged**
  (narrow patterns avoid false positives)

Running on the current CLAUDE.md: **fresh** (as expected — session 296
just refreshed the four numeric facts). Simulating the pre-session-296
state: **2 findings** (163 flagged in both the header paragraph and the
`make benchmark` table row).

### Net deltas

- Open sorrys: 2 (unchanged).
- Done count: 765 (unchanged).
- Build: clean (no Lean changes).
- Scripts: +1 (`check-doc-freshness.py`).
- Makefile: +1 target (`doc-freshness`).

## The linter-twins pattern

Session 297 is the second instance of a pattern that session 290
established:

| Session | Finder | Linter (script) | Drift class |
|---|---|---|---|
| 289 | reader | — | semantic (label/target mismatch) |
| 290 | — | `check-glossary-semantic.py` | codifies s289 |
| 296 | reader | — | numeric (literal/live-data mismatch) |
| 297 | — | `check-doc-freshness.py` | codifies s296 |

Two hand-caught drifts, two automated detectors, two sets of fixtures.
The pattern is now repeatable enough to name: **find a drift class
by hand → write a linter with self-test fixtures that pin both the
pre-fix and post-fix states as regression tests**. This is what
"institutional memory" looks like in autonomous-loop form.

## What we learned

**Drift classes pluralize.** The s289 finding felt like a one-off —
a single broken link. But when s296 surfaced a *different* drift class
(numeric rather than semantic), the shape of the work was the same:
hand-find, automate, regress-pin. Two instances is pattern, not
coincidence. Future drift classes (date staleness, status-string
staleness, module-count inflation) will probably have the same shape.

**The linter's first run caught a false positive.** My first regex
was too broad: `\d+ genuine|done` matched "681 genuine" and compared
it against `sorry-db stats.done = 765`. But "genuine" and "done" are
different counts in the honest-count framework. The fix: separate
patterns for "genuine" (→ `proof-kind-summary.counts.genuine`) and
"Headline done" (→ `proof-kind-summary.headline_done`). The fix was
visible as: CLAUDE.md line 598 said "681 genuine" — the live source
for *genuine* is 681, so it should NOT have flagged. Narrower
patterns aimed at specific sources is the right design.

**The linter is deliberately not in INTEGRITY_CHECKS yet.** The
session-290 glossary-semantic linter was wired in session 292. I'm
leaving doc-freshness as a standalone target for now: the live-source
lookups have some cwd coupling (relative paths to JSON files) that I
want to verify runs cleanly across environments before making it
part of the mandatory 22-check suite. A follow-up session can wire
it in after a few clean runs.

## Carry-forward

1. **FockSpace refactor** — unchanged.
2. **Wire `doc-freshness` into `INTEGRITY_CHECKS`** after a few clean
   runs, per the s290→s292 precedent. Wait 1-2 sessions.
3. **Next iteration:** budget 33%, 151m. Continue per
   `feedback_loop_never_stop_early`. Natural options are (a) another
   small cleanup, (b) another arc entirely, (c) close the loop at
   next iteration (not possible — below 85%).

## Files touched

- `scripts/check-doc-freshness.py` (new, 246 lines)
- `Makefile` (+3 lines: target + .PHONY)
- `JOURNAL/session-297.md` (this file)
- `JOURNAL/session-297.svg`

## Commits

- `4989f104` Add doc-freshness linter (make doc-freshness)

## In plain language
This session built a price-tag scanner for the project's own paperwork. Printed documents (like the project README) quote numbers — "176 experiments," "681 genuine proofs" — the way a shelf label quotes a price, and those numbers quietly go stale as the master ledger updates. The new tool reads each printed figure, walks to the correct column of the authoritative register that owns that fact, and beeps whenever the tag no longer matches the till. It even comes with calibration cards — a deliberately-wrong tag and a known-good tag — that you re-scan every time to prove the scanner itself is still honest, plus the hard-won rule that a "genuine" price and a "done" price live in different columns and must never be checked against each other.
Analogy confidence: 86/100
