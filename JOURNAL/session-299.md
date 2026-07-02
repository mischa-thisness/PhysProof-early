# Session 299 — 2026-04-23

## Goal

Session 297 built the `doc-freshness` linter, left it as a standalone
target. Session 298 ran it across 5 docs and found 3 real drifts.
Session 299: if the third run was still clean after the refresh,
wire the linter into `INTEGRITY_CHECKS` — matching the
session-290 → session-292 integration precedent.

## Outcome

**One atomic commit (`7e7679a5`), 14 insertions / 5 deletions.**

### Commit — `7e7679a5` — integrate `doc-freshness` + widen default scan

Integration:

- Makefile `INTEGRITY_CHECKS`: append `doc-freshness`. Total check
  count 22 → **23**. Help and banner text updated.
- `scripts/check-doc-freshness.py` default-args: widened from
  `CLAUDE.md` only to the 6 always-loaded docs — `CLAUDE.md`,
  `README.md`, `docs/ARCHITECTURE.md`, `docs/SESSION-PROTOCOL.md`,
  `docs/VALIDATION-AS-PROOF.md`, `docs/STRATEGY.md`. Mirrors
  CLAUDE.md §Reference Documents "Always-load" list.

`make doc-freshness` now scans all six docs by default and reports
them all fresh (three consecutive clean runs: CLAUDE.md at s297,
all six at s298 post-refresh, all six at s299 re-verify).

### Net deltas

- Open sorrys: 2 (unchanged).
- Done count: 765 (unchanged).
- Build: clean.
- Integrity suite: 22 → 23 checks.
- Default `doc-freshness` scan: 1 → 6 docs.

## The three-clean-run rule

The s290→s292 integration precedent was *2 runs*: session 290
(build), session 291 (observation), session 292 (wire). The
s297→s299 integration was *3 runs*: session 297 (build), session
298 (first broader application — found 3 drifts which were refreshed),
session 299 (all six docs re-verified clean). Three feels more
deliberate than two.

A reasonable tentative rule: **new linters earn `INTEGRITY_CHECKS`
slots after ≥ 2 clean runs across realistic inputs**. Not codified
anywhere yet; listed here for future reference.

## What we learned

**Standalone → integrated is a staged path, not a toggle.** I
resisted the urge to wire doc-freshness into `INTEGRITY_CHECKS` at
s297 because the live-source lookups had some environmental coupling
(relative paths to JSON files). Session 298's first broader run
could have triggered issues; it didn't. Session 299's re-run could
have found regression drift from the refresh; it didn't. Only after
those two checks did the integration feel earned.

**Widening the default-doc list is part of graduation.** At s297,
`make doc-freshness` with no args scanned only CLAUDE.md. That made
sense for a narrow initial tool. Integration into the full suite is
also the right moment to widen: the 23-check integrity run now
covers six always-loaded docs in one shot, matching how the
`INTEGRITY_CHECKS` list works for other surface-level linters
(`citation-lint` scans all of Validation/, etc.).

## Carry-forward

1. **`FockSpace` refactor** — unchanged.
2. **Extend `doc-freshness` patterns** to cover dashboard nodes,
   heartbeats, build-jobs. Possible future linter extension; not
   this session.
3. **The s289→s299 arc is substantially complete.** Eleven
   iterations, 16 commits, one heartbeat, seven distinct artifact
   types (glossary fix, lint script, blueprint doc, validation
   files, doc updates, make-target wiring, README/protocol
   refresh). The arc started as one broken link and ended as an
   institutional practice: hand-find drift → automate → wire into
   the integrity suite.
4. **Next iteration:** budget 35%, 138m. Continue per
   `feedback_loop_never_stop_early`. Natural decisions await the
   next briefing.

## Files touched

- `Makefile` (+5 -4: INTEGRITY_CHECKS + count references)
- `scripts/check-doc-freshness.py` (+10 -1: widened default args)
- `JOURNAL/session-299.md` (this file)
- `JOURNAL/session-299.svg`

## Commits

- `7e7679a5` Wire doc-freshness into INTEGRITY_CHECKS + expand default-doc scan

## In plain language
Picture a homeowner who builds a little checker that flags when the house's instruction binders (wiring diagram, appliance manuals) no longer match the actual house. Before trusting it, they run it three times until it stops crying wolf, then bolt it permanently onto the household's routine safety-inspection checklist and aim it at all six most-consulted binders instead of just one. This session did exactly that: after three clean runs it promoted a documentation-freshness linter to check #23 in the project's standing integrity suite and widened its default scan from one core doc to six.
Analogy confidence: 84/100
