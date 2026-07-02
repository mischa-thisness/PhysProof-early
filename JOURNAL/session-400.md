# Session 400 — 2026-05-04

## Goal

Iter-3 of the autonomous loop. Briefing reported regime=LAND
(charter informational, no housekeeping signals). Per s397
charter the iteration redirects to `make build-queue`. While
reading the briefing's Regime & scope section I noticed it
self-contradicted: the banner cited the s397 charter ("redirects
to charter build queue") but the action paragraph below said
the loop "should terminate rather than cycle another iteration"
— pre-charter framing.

## What we proved

No new theorems. SCRIPT-DRIFT cleanup, similar in shape to iter-2
but on `scripts/regime-detect.py` rather than docs.

## What we advanced but didn't complete

One atomic commit (`821aaf41`) fixing three sites in
`scripts/regime-detect.py`:

1. **LAND action text (lines 358-362).** Was "the autonomous loop
   should terminate rather than cycle another iteration ... end the
   session." Replaced with charter-aligned: "Per s397 charter, LAND
   is informational. The autonomous loop continues; the iteration's
   task is to pick from `make build-queue` (charter §3 priority
   order — 31 L2 axioms, 15 construction layers). Real loop-stop
   signals are content-agnostic ... or user-driven (`make
   loop-end`)."
2. **`--loop-gate` argparse help (lines 372-373).** Was "1 if it
   should stop (LAND)." Replaced with "Exit 0 in all classified
   regimes ... 1 only on regime_error (fail-closed). Per s397
   charter, LAND no longer halts the loop." Now matches the
   docstring at lines 55-60.
3. **`--loop-gate` exit logic (line 388-389).** Was `return 0 if
   data["regime"] in ("PROOF", "HOUSEKEEPING") else 1`. Fixed to
   include LAND in the success set, with an inline comment
   explaining the s397 charter and where the actual loop-stop
   semantics live (`session-loop.sh:check_regime`).

The bug class: a single file had three layers of expression
(docstring, argparse help, exit logic) and the s397 charter update
only touched the docstring. The other two layers continued
silently emitting the pre-charter framing.

## What worked / what didn't

**Worked:** the briefing surface itself emitted the bug to me. The
Regime & scope section started with the charter banner ("redirects
to charter build queue") and ended with the contradictory action
paragraph. The contradiction was visible in the briefing's own
output — a kind of self-check.

**Didn't:** the bug was committed to the repo for at least one
session before being noticed. The s397 charter author updated the
docstring but missed the argparse help and the exit logic. A
"three-layer alignment" check (run during `make end` or briefing
compose) could automate this.

## Proof patterns

**"Three layers of one truth."** A function that lives at three
levels — docstring, command-line help, executable code — must say
the same thing across all three. Refactoring a single layer
without checking the other two creates silent drift. The pattern
generalizes: any code that exposes its own behavior in
multi-format documentation (docstring + man page + tutorial; type
signature + comment + test) is a candidate for periodic alignment
audit.

## Difficulty calibration

TRIVIAL. ~20k tokens, mostly briefing read + grep + 3 small
edits + verification. Built into iter-3 by reading the briefing
critically.

## Literature

None. Pure script alignment.

## In plain language
Imagine a shop door that states its closing rule in three places: a sign taped to the glass, the printed staff handbook, and the automatic lock that physically bars the door. Management changed the rule to "stay open late," but only the handbook got rewritten; the taped sign still read "closes at 5" and the timer lock still snapped shut at 5. This session rewrote the sign and reset the lock so all three finally agree with the handbook's new rule.
Analogy confidence: 86/100

## Open questions

1. **Three-layer alignment check.** Worth a small lint pass that
   compares argparse help strings against the script's own
   docstring for each `--flag`. The patterns are stable enough
   (consecutive `add_argument` calls have predictable shapes)
   that a heuristic check could surface drift.
2. **Briefing self-audit.** The fact that the briefing emitted a
   self-contradicting paragraph suggests the briefing composer
   (`scripts/compose-briefing.py`) could check its own outputs
   for charter-incompatibility phrases ("terminate rather than
   cycle", "halt the loop on LAND", "should stop", etc.) before
   shipping the briefing.

## Session audit

- `python3 scripts/regime-detect.py`: charter-aligned action
  text appears in LAND output.
- `python3 scripts/regime-detect.py --loop-gate`: exit code 0 on
  LAND (was 1 before).
- All other "halt the loop" references in the codebase are
  correctly negated ("no longer halts", "doesn't halt").
- Build: clean from iter-1 (no Lean changes in iter-2 or iter-3).

## Reference

- **Commit**: `821aaf41` — `regime-detect: fix LAND action text + --loop-gate to match docstring (s400)`
- **File touched**: `scripts/regime-detect.py` (3 sites in 1 file).
- **Charter relationship**: enforces consistency between the
  s397-updated docstring and the rest of the same file's surface
  area.
