# LAND Criteria — When Landing Early Is Honest

Written session 308 after session 307 closed with a commit message naming the
missing rule: *"arc under-scoped at 6% budget; loop mode no longer fits the
remaining work; Size-floor rule missing from LAND criteria."* The "6 % budget"
phrasing is incidental — the under-scoping was a *content* problem (no
attackable work, no housekeeping signal), not a capacity problem. The 5h
rate-limit window's "remaining minutes" never enters the LAND verdict.
(Reframed session 320.)

This document codifies the rule that was implicit in the arc but absent from
the tooling.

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
signal is exhausted — don't pad past it. One honest housekeeping commit is not
under-scoping, it's landing.

### LAND

Zero attackable sorrys AND no detected housekeeping signal AND either:

- every remaining open sorry is `permanent-by-design` or `fatigued_blocker`, OR
- three consecutive autonomous-loop iterations have closed with zero commits
  (the loop is padding).

**What to do.** Terminate the session. Landing at any point in the 5h reset
cycle is honest here — the ready-proof pool is exhausted, there is no
detected non-proof signal, and the loop has nothing to bite into. Escalate
to user context (heartbeat directive, explicit plan) or end cleanly.

## Size-floor rule

Minimum honest session:

- ≥ 1 substantive commit (not just a journal / SVG / auto-generated artifact), OR
- regime = LAND (no work was available and the session said so)

"Substantive" here excludes:

- auto-generated journals with `Auto-generated: yes`
- SVG-only commits where the SVG is a template fill
- pure activity.log / emit-stats commits
- heartbeat-only commits with no companion technical change

A session that produces zero substantive commits AND is not in LAND regime is
either padding (wrong) or a real problem (blocked / build-broken).

## Policy implications

- **The autonomous loop cannot pad.** `session-loop.sh` calls `check_regime`
  on every resume. Regime=LAND is the **only** programmatic loop-stop signal
  (alongside hard errors), with stop-reason `regime_land` recorded in
  `.session-loop-stops.log`. The 5h reset countdown is reported as
  informational telemetry but never gates the loop. (Reframed session 320 —
  the previous `budget_pct >= 85%` stop gate was removed.)
- **Permanent admissions are never targets.** `effort-check.py` and
  `strategy-card.py` route them to a dedicated section and never flag them
  `RED / KEEP TRYING`. Attempting one would commit policy fraud
  (CLAUDE.md § Honest-Count Framework, `HonestGaps.lean`).
- **Fatigued Mathlib blockers are informational, not audit failures.** The
  effort audit surfaces them in a separate block explaining that retry
  without upstream Mathlib infrastructure is unlikely to move the needle.
- **Heartbeat directives can override.** A heartbeat with a concrete "next
  session should do X" directive lifts a HOUSEKEEPING or even LAND session
  into directed work. The directive is the warrant; follow it.

## When to update this document

- A new regime class is added (or one is retired).
- The experiment-per-domain floor (currently 20) changes.
- The consecutive-zero-commit streak threshold (currently 3) changes.
- The classifier's tag set changes (see `scripts/_sorry_classify.py`).

Do not update this file to move the criteria "just for this session." The
point of LAND is that the rule is simple and external — Claude can't argue
itself into another iteration.
