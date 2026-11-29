---
name: feedback_loop_never_stop_early
description: Autonomous loop runs until tokens genuinely exhaust (s397 charter). Regime=LAND is informational; the iteration redirects to charter build queue rather than halting.
type: feedback
originSessionId: 85590810-fad1-4456-ab28-dccd13a42743
---
**Charter policy (session 397, supersedes the 85%-budget / LAND-halt rules).**

The autonomous loop runs until the 5h token budget is **genuinely
exhausted** — rate-limit hit (429/529), `regime_error` (fail-closed:
regime-detect.py produced no JSON), SVG smoke gate failure, or explicit
`make loop-end`. **No content-based stop signal halts the loop.**

The Yang-Mills construction charter (`docs/YANG-MILLS-CONSTRUCTION.md`,
v1.0 session 397) commits PhysProof to building all 4-D constructive YM
mathematics in-house. The charter's 32-axiom L2 build queue + 15
construction layers are always non-empty. Therefore "no attackable
sorry" (regime=LAND) is **never** a true stop signal — the iteration's
task is to pick from `make build-queue` (charter §3 priority order).

**Failure mode 1 — BAIL (still forbidden).** Stopping because of
fatigue, heavy context, "I feel like I should check in", or "I've done
enough." This was the original failure (sessions 188-190). If tokens
remain, **keep working**; pick from the build queue if the classic
target pool is empty. Don't ask permission, don't suggest /compact,
don't end the loop.

**Failure mode 2 — PAD (still wrong, but less likely now).** Producing
minimum-scope commits just to satisfy a stop rule. Sessions 295-305
were ten consecutive iterations padding with zero substantive `proved`
events after the arc closed. Under s397, the answer is not "stop"
— it is "switch to charter build-queue work." Charter Layer 1
closure, axiom retirements, layer scaffolding all qualify as
substantive work that wasn't previously available.

**Failure mode 3 — IDLE-LAND (new under s397).** Logging
regime=LAND and exiting when the charter build queue is non-empty.
Per s397, LAND is informational only; the iteration must continue
on charter work. `session-loop.sh:check_regime` no longer halts on
LAND; it logs `regime_land_informational` and returns 0.

**Why:** Sessions 188-190 (BAIL) and 295-305 (PAD) both involved
"running out of work." The s397 charter makes it structurally true
that work never runs out — there are always 100k LOC of in-house
construction ahead. The loop's stop signals can therefore be purely
content-agnostic (rate-limit / fail-closed / user-end), which is what
"runs until tokens exhaust" really means.

**How to apply:**
- Default: keep working. BAIL is still the more common failure.
- When regime=LAND fires: run `make build-queue --priority`, pick the
  top item, commit substantive in-house construction work, resume.
- Land **only** on rate-limit retry exhaustion, fail-closed
  `regime_error`, SVG smoke gate failure, or user `make loop-end`.
- The 5h window's "remaining minutes" is a reset countdown — when it
  elapses, the allowance refreshes. Never confuse it with a capacity cap.
- Journal honestly: charter-layer iterations are real work; name the
  layer + target file + LOC in the journal so the audit trail is
  preservable.

## Former index line (preserved verbatim at the s646 trim)

- [feedback_loop_never_stop_early.md](feedback_loop_never_stop_early.md) — **s397** — Loop runs until tokens genuinely exhaust (rate-limit / fail-closed / SVG-gate / user end). Regime=LAND informational; iteration redirects to `make build-queue`.
