# LAND Criteria — When Landing Early Is Honest

> **SESSION 397 CHARTER BANNER.** This document's original framing — "LAND is
> the sole programmatic loop-stop signal" — is **superseded** for the
> autonomous loop. Per the Yang-Mills construction charter
> (`docs/YANG-MILLS-CONSTRUCTION.md`), PhysProof commits to building all 4-D
> constructive YM mathematics in-house, and the charter's L2 build queue
> (in-house axioms across 15 construction layers; live count via
> `make build-queue`) is always non-empty. Therefore the autonomous loop
> **always runs until the 5h token budget is genuinely exhausted**, a
> `regime_error` / SVG-gate failure occurs, or the user runs `make loop-end`
> (full halt list under §LAND).
>
> LAND is now an **informational** classification. When it fires, the loop
> continues — the iteration's task is to pick the next item from
> `make build-queue` (charter §3 priority order) rather than halt. The rest
> of this document describes the LAND classification's content semantics
> (still valuable for understanding session shape and the size-floor rule),
> but no longer drives the loop's stop decision.

Written session 308 after session 307 under-scoped at the seam (commit:
*"Size-floor rule missing from LAND criteria"*). The under-scoping was a
*content* problem (no attackable work, no housekeeping signal), not a capacity
one — the LAND verdict is content-based, and the 5h window's "remaining
minutes" stay informational. Reframed session 320; LAND demoted to
informational by the session 397 charter banner above.

## The three regimes

Every session opens in one of three regimes. The new `scripts/regime-detect.py`
classifies each session at start; the classification lives in `.regime.json`
and is surfaced in the briefing's BRIEF tier.

### PROOF

At least one `attackable` sorry exists in `.sorry-db`. An `attackable` sorry is
any sorry that is **not** tagged `permanent-by-design` / `honest-open-gap` /
`paper-admission` / `in-verse-elephant-§8` (those are permanent admissions —
project policy forbids discharging them) and **not** a `fatigued` Mathlib
blocker (stuck status + `mathlib-blocker` tag, meaning repeated attempts have
produced a stable named referent but no unblocking progress).

**What to do.** Normal autonomous-loop behaviour. Pick the top-ranked
attackable target, apply the Effort Protocol attempt ladder. Token spend is
governed by per-target quotas (TRIVIAL/EASY/MEDIUM/HARD/CLAY in
`docs/EFFORT-PROTOCOL.md`); the 5h reset countdown does not enter the
decision. Landing before exhausting the attackable pool is under-scoping.

### HOUSEKEEPING

Zero attackable sorrys AND at least one non-proof signal: benchmark domain
below the experiment floor, doc-freshness drift, SVG validator warnings, or a
heartbeat-directed task.

**What to do.** Address the detected signal. Arc shape is smaller than
PROOF mode: a few commits, not dozens. Land at the natural seam when the
signal is exhausted — stop at the seam. One honest housekeeping commit is not
under-scoping, it's landing.

### LAND  *(s397: informational; loop continues on charter work)*

Zero attackable sorrys AND no detected housekeeping signal AND either:

- every remaining open sorry is `permanent-by-design` or `fatigued_blocker`, OR
- three consecutive autonomous-loop iterations have closed with zero commits
  (the loop is padding the classic target pool).

**What to do (s397 charter policy).** The loop **continues**. The iteration's
task is to pick from `make build-queue` — the in-house construction queue per
`docs/YANG-MILLS-CONSTRUCTION.md` §3. Zero attackable sorrys does not mean
"no work to do"; it means "no attackable sorry-DB target right now." The
charter commits PhysProof to building all 4-D constructive YM mathematics
in-house, so layer-build work is always available (the L2 build-queue axioms
span 15 construction layers, ~100 k LOC aggregate; live counts via
`make build-queue` / `.axiom-stratification.json`).

LAND remains a meaningful classification for session shape: a session that
spent its iteration on charter Layer 1 should journal that as charter work,
not as classic proof work. The size-floor rule (below) still applies — but
"LAND-with-charter-build commits" is a substantive iteration, not padding.

The autonomous loop only halts on:

1. **rate-limit hit (429/529)** — the calling agent retries / pivots / waits
   for window reset.
2. **`regime_error`** — `regime-detect.py` produced no JSON. Fail-closed.
3. **SVG smoke gate failure** — latest session SVG has unresolved overlap
   or sub-floor fonts.
4. **explicit `make loop-end`** — user-driven teardown.

The 5h reset countdown remains informational telemetry; window time never
gates the loop.

## Size-floor rule

Minimum honest session:

- ≥ 1 substantive commit (not just a journal / SVG / auto-generated artifact), OR
- regime = LAND (no work was available and the session said so)

**A landed road salvage unit is a substantive commit** (s888, D2 of
`prop-2026-08-26-001`): a unit recorded via `road.py land` with its
verify-command run counts toward the size floor exactly as a proved sorry
does. This is the size-floor half of the D2 approval — construction-shaped
work banks per unit, so a mid-road session is never "padding" by the rule
above.

"Substantive" here excludes:

- auto-generated journals with `Auto-generated: yes`
- SVG-only commits where the SVG is a template fill
- pure activity.log / emit-stats commits
- heartbeat-only commits with no companion technical change

A session that produces zero substantive commits AND is not in LAND regime is
either padding (wrong) or a real problem (blocked / build-broken).

## Policy implications

- **The autonomous loop runs until tokens exhaust.** `session-loop.sh` calls
  `check_regime` on every resume; under the s397 charter, LAND is logged as
  `regime_land_informational` in `.session-loop-stops.log` but does **not**
  halt the loop. It halts only per the four conditions in §LAND above; the 5h
  reset countdown is informational telemetry and never enters the loop-stop
  decision. (Reframed session 320 — the previous `budget_pct >= 85%` stop gate
  was removed. Charter-banner session 397 — LAND demoted from halt to
  informational; charter build queue is always available.)
- **Permanent admissions stay outside the target pool.** `effort-check.py`
  and `strategy-card.py` route them to a dedicated section, kept clear of
  `RED / KEEP TRYING` framing. Attempting one would falsify the policy frame
  (CLAUDE.md § Honest-Count Framework, `HonestGaps.lean`).
- **Fatigued Mathlib blockers are informational, well-invested.** The
  effort audit surfaces them in a separate block explaining that the
  resolution path runs through upstream Mathlib infrastructure rather than
  further retry.
- **Heartbeat directives can override.** A heartbeat with a concrete "next
  session should do X" directive lifts a HOUSEKEEPING or even LAND session
  into directed work. The directive is the warrant; follow it.

## When to update this document

- A new regime class is added (or one is retired).
- The experiment-per-domain floor (currently 20) changes.
- The consecutive-zero-commit streak threshold (currently 3) changes.
- The classifier's tag set changes (see `scripts/_sorry_classify.py`).

Update this file when the criteria genuinely change, not to relocate them
for a single session. The point of LAND is that the rule is simple and
external — the verdict comes from the rule, not from a session's wish to
keep iterating.
