# Session 335 — 2026-04-26 — "the tracker now reads the spectrum"

## Goal

Cold-cycled after s334's HOUSEKEEPING-by-inspection. The s334 close named
the gap explicitly: the freshness checker's tracker watches genuine count
+ experiments + files, but **not** axiom counts, **not** L2/L3/L4/L5
stratification breakdowns, **not** the trust-weighted average. Heartbeat
116 elevated this from observation to directive: extend the tracker to
close the gap structurally. The s334 prediction was that the next cold
cycle would produce regime=LAND if not extended, since classifier blind
spots produce false-clean signals.

The s335 cold briefing did exactly that — **regime=LAND, 0 housekeeping
signals, 0 attackable**. The heartbeat directive overrode LAND for one
focused arc: implement the tracker extension, ~30-60 LOC per the s334
estimate.

**Outcome.** One atomic commit (`fb98fd0b`): 162 insertions, 18 deletions
in `scripts/check-doc-freshness.py`. Five new patterns (L2/L3/L4/L5 axiom
levels + trust-weighted average) + tolerance support migrating CHECKS
from 3-tuples to 4-tuples + a float-aware delta formatter. Self-test
extended from 5 fixtures to 9. Integration test on CLAUDE.md confirmed
both the int (`-78`) and float (`-0.61`) drift formats render correctly.

| Metric | Before s335 | After s335 |
|---|---|---|
| Tracked numeric literals (freshness-checker) | 4 (genuine, experiments, files, total axioms) | 9 (+ L2/L3/L4/L5 + trust avg) |
| Self-test fixtures | 5 (one stale fixture failing) | 9 (all passing, dynamic where appropriate) |
| Float-tolerant comparisons | 0 | 1 (trust avg, ±0.05) |
| Axiom-related literal drift surface | 1 location, partially watched | 1 location, fully watched |

## What we proved

Nothing in Lean. This is HOUSEKEEPING-by-heartbeat-directive: a tooling
extension that closes a named blind spot.

What I built is a structural fix, not a proof:

1. **`live_axiom_level(level: int)`** — reads `stats.by_level.{2,3,4,5}`
   from `.axiom-stratification.json`. The freshness checker can now
   distinguish "21 at mathlib-debt (L2" from "21 at physics-extended
   (L4" — both are legitimate L2/L4 references but the live source
   tags them by level, so the patterns and lookups must too.

2. **`live_axiom_trust_avg()`** — reads `stats.avg_trust_level` (float).
   The first float-valued tracked literal in the checker.

3. **CHECKS table extended to 4-tuples** — added a per-entry `tolerance`
   field. `None` = exact integer match (the default for the existing
   9 patterns). `0.05` = float comparison within tolerance. The
   migration is monotonic: every existing 3-tuple becomes a 4-tuple
   with `tolerance=None`, no semantic change.

4. **`lint_file` parses literal as int xor float** depending on
   tolerance. Both branches handled cleanly. The `findings` tuple
   widens to `tuple[int, str, str, float | int, float | int]`.

5. **`main()` delta formatter** distinguishes `int` deltas (`-78`) from
   `float` deltas (`-0.61` with 2 decimals). Old code computed
   `live - claimed` and printed without type-awareness; new code
   formats based on the type.

The integration test (`L2 21→99` and `trust 2.35→2.95`) caught both
classes of drift correctly. Revert clean.

## What worked / what didn't

**Worked.**

- **Tolerance as a numeric primitive.** The `≈` symbol in CLAUDE.md
  ("Average trust level **≈2.35**") is a piece of natural-language
  rounding semantics. The tolerance field encodes that semantics in
  the linter: `0.05` means "rounding fits, drift doesn't." The s333
  trust-avg delta was 0.21 (2.55→2.34), well outside tolerance — the
  pattern would have flagged that drift if it had existed at session
  start. Real drift gets caught; rounding noise doesn't fire.

- **Migrating to 4-tuples first, not adding a parallel float-CHECK list.**
  The structural temptation is to bolt on a separate float-checks
  table. The cleaner move was to widen the existing tuple. Result:
  one comparison loop in `lint_file`, one delta formatter in `main`.
  The cost was a 4-element tuple unpacking; the benefit is a single
  truth surface.

- **Replacing the static `s296-post-fix` fixture with a live-derived
  one.** That fixture had `lambda ns: ns == 0` against literal "176
  experiments" — the assertion silently became false the moment
  `total_experiments` moved past 176 in s331. The replacement uses
  `_live_or(0, live_benchmark_experiments)` to reference whatever
  the live source currently reports, so the fixture stays green
  across benchmark growth without future maintenance.

- **Deep-grep confirmation of carry-forward #2.** The s334 close
  noted that `README.md` and `STRATEGY.md` *appeared* clean of
  axiom-level literals (spot-check). A deeper grep across all
  always-loaded docs confirmed: the `21 at mathlib-debt (L2` /
  `Average trust level **≈2.35**` literals live exclusively in
  CLAUDE.md line 447. The freshness checker's broader scope (it
  scans 6 files by default) means the patterns will catch drift
  if those literals migrate to other docs in the future.

**Didn't try.**

- **Extending the tracker to a YAML config-driven schema.** The s334
  formalization-insights section noted this as the *next* level of
  structural fix: "a future enhancement should derive the watched-
  field list from a single source of truth (e.g., a YAML config
  file) so adding new tracked fields is a one-place change rather
  than a script edit." This session edited the script directly, as
  the s334 carry-forward authorized. Promoting to YAML is a separate
  future arc.

- **Carry-forward #3** (continue Mathlib-blocker dispatches). The s334
  suggestion was conditional on Mischa wanting another 4-agent round.
  No instruction in the session input, so left untouched.

- **Other doc-freshness extensions**: 65 axiom-discharged count, 20
  specified count, 1 vacuous count — all could become tracked
  literals. Not in heartbeat 116's named directive; logged as future
  candidates if drift surfaces there.

## Proof patterns discovered

**Tolerance as the encoding of `≈`.** The freshness checker now has
one mechanism to express rounding tolerance directly in the tracker
schema. Future float literals (e.g., experiment-coverage percentages,
trust-distribution skewness, anything natural-language tends to round)
get the same treatment — pick a tolerance that absorbs rounding noise
but flags real drift. The s333 trust delta (0.21) is the reference
calibration point; the rounding noise (0.01-0.04) is the lower bound;
0.05 sits cleanly in between.

**The third structural response to the classifier-vs-state-of-truth
gap.** The pattern is now:

| Session | Tool | Gap | Fix |
|---|---|---|---|
| s330 | sorry-doc-audit | permanent-by-design sorrys flagged as undocumented | HONEST_OPEN_GAP marker recognized |
| s333 | axiom-stratification | mathlib-debt L4 surface not parsed | mathlibDebtItems parser added |
| s335 | check-doc-freshness | axiom-count + L2/L3/L4 + trust untracked | 5 new patterns + tolerance |

Each instance (1) was surfaced by inspection or contradiction with
classifier output, (2) had a small named structural fix, (3) closed
the surface where prior drift had been invisible. The pattern is
extensible: when a new structural category appears in the project
(a new classification, a new metric, a new stratification level),
the audit/classifier tools must be extended in the same arc, or
the new category becomes silently invisible to the orchestrator.

The deeper meta-pattern: **classifier coverage is itself a moving
target**, and the project's evolution introduces new categories
faster than any single classifier was designed to anticipate.
The right discipline is incremental — fix coverage at point of
contact, log carry-forward when scope widens, periodically promote
to schema-driven config (the s334 YAML observation) when ad-hoc
extensions accumulate.

## Difficulty calibration

predicted trivial (TRIVIAL: 10-30k tokens, ~30-60 LOC). Actual: 162
insertions, 18 deletions, ~75k tokens including test+verify+commit
loop. Slight over-estimate but in the right band — the float-tolerance
plumbing was a touch more work than a bare pattern addition because
the tuple migration touched three call sites.

## Literature

None. Pure tooling extension.

## Formalization insights

**The single-source-of-truth pattern threaded through.** The schema
flow now has one source (`.axiom-stratification.json`), one set of
patterns (the CHECKS table in `check-doc-freshness.py`), and one
sink (CLAUDE.md line 447). Previously the tracker was watching
*around* this surface — it caught total axiom count via the existing
"axioms across N files" pattern, but missed the breakdown and the
trust pointer. Now the tracker reads the same five numeric fields
that the live source publishes, against the same five literals that
CLAUDE.md publishes. The thread is closed.

**Why the trust-avg pattern uses tolerance not exact match.** A
purely-integer linter can be exact because integers don't round.
Floats round in two directions: the live source rounds (e.g.,
`avg_trust_level: 2.34` is itself a 2-decimal rounding) and the doc
rounds again (CLAUDE.md uses `≈2.35`). Without tolerance, every
sub-rounding-unit drift would fire. With tolerance 0.05, the linter
matches the doc's own intent: `≈` means "within rounding," and the
rounding precision is implicit at 0.01-0.04 in practice. The s333
delta (0.21) is 4× the tolerance — drift would have been caught
the moment it landed.

**A small but worth-noting idiom.** The `_live_or(default, fn)`
helper for the test fixtures uses `_live_or(0, live_benchmark_experiments)`
to reference live values lazily. This pattern (lazy live lookup with
fallback default) decouples test fixtures from live state without
mocking. The lazy lookup is read once per `self_test()` invocation,
so the fixtures stay self-consistent across a single run. If live
values change between runs, the fixture text changes too — exactly
the desired behavior.

## In plain language
Picture a warehouse where every printed shelf label has to match the master inventory sheet. Until now the auditor only cross-checked a few grand totals; this session taught it to also verify the per-aisle subtotals (how many items sit at each shelf level) and a running average across the whole floor. It also added a 'close enough' rule for the average, so a label reading 'about 2.35' isn't flagged when the sheet actually says 2.34 (honest rounding), while a real mismatch like 2.55 still trips the alarm.
Analogy confidence: 82/100

## Reference

- **Commit:** `fb98fd0b`
- **Heartbeat directive:** 116 (carry-forward #1: extend freshness checker)
- **Carry-forward closures:** s334 #1 (extend tracker — DONE) · s334 #2 (deep-grep README/STRATEGY — confirmed clean)
- **Open carry-forwards:** YAML config-driven tracker (s334 #3 → still open) · 65 axiom-discharged retirement scout (s333 #6 → still open)
- **Files touched:** `scripts/check-doc-freshness.py` (1 file, +162/-18)
- **Live verification:**
  - `python3 scripts/check-doc-freshness.py` → all 6 docs fresh
  - `python3 scripts/check-doc-freshness.py --self-test` → 9/9 pass
  - Integration test (corrupt + revert): both int and float drifts caught with correct delta formatting
