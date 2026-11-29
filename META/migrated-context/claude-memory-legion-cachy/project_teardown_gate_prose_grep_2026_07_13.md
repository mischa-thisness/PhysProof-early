---
name: project_teardown_gate_prose_grep_2026_07_13
description: "s722 — truth-critical gates must key on structured findings files, not summary PROSE ('0 critical' matched grep -i critical); signature-registry --summary is a read-that-writes; vacuous-cycle skip silently drops session_end"
metadata: 
  node_type: memory
  type: project
  originSessionId: 7d0e3e56-9f75-4fba-83e6-3e3110957b3f
---

**2026-07-13 (s722 teardown)** — The loop's final `make loop-end` failed closed
on a FALSE truth-critical finding, and the root cause is a reusable bug class:

**Gate-greps-prose.** `end-session.sh`'s sig-drift gate did
`grep -qi "CRITICAL|true_injection|trivial_injection"` on
`signature-registry.py --summary` output — but the summary prints
`"N drifted (0 critical, 0 high)"` whenever ANY drift exists, so the literal
word "critical" in the **zero-count** text tripped INTEGRITY_CRITICAL on two
benign MEDIUM findings (the campaign's documented
`kerr_shadow_diameter_coefficient` → `kerr_shadow_radius_coefficient` honest
rename). Latent since forever; first fired at s722 because earlier cycles only
ADDED declarations (empty findings lists). **Fix (committed 796832dac):** both
`end-session.sh` and `superend-session.sh` now count critical-severity /
injection-pattern findings in the persisted `.signature-drift.json`,
fail-closed −1 when the summary reports drift but the file is unreadable.
Verified 3-way: benign→0, planted injections→2, unreadable→−1. `pexp-722-01`
(recheck s725).

**Why:** a gate that pattern-matches human-readable text inherits every future
wording change and every count-line that happens to contain the trigger word.
The registry already persisted structured findings BEFORE refreshing its
snapshot — the gate just wasn't reading them.

**How to apply:** when wiring any lifecycle gate, point it at the structured
artifact (`.signature-drift.json`, `--json` output), never at summary prose.
Audit candidates: every `grep -qi` on a `*_OUT` variable in
`end-session.sh`/`superend-session.sh` (the contagion gate greps
`milestone.*POISONED` prose the same way).

**Trap 2 — read-that-writes:** `signature-registry.py --summary` REFRESHES the
snapshot and REWRITES `.signature-drift.json`. Running it as a diagnostic
destroys the evidence you came for. Read `.signature-drift.json` first; if
already clobbered, the aborted close-out had `git add`ed the pre-overwrite
version — `git show :.signature-drift.json` (the index) recovered it at s722.

**Trap 3 — vacuous-cycle skip drops session_end:** Phase E is gated on
`COMMIT_OK`, and the vacuous-cycle guard sets `COMMIT_OK=0`, so a close-out
with nothing substantive to commit silently skips its `session_end` emission
(s722's was emitted manually, once, with provenance in the event text).
Banked follow-up: treat vacuous-skip as "nothing to commit" (emit) rather than
"commit failed" (skip). See [[project_rsi_transition_alarms_2026_07_12]] for
the sibling instrument-misfire class.
