---
name: 5h window time is a reset countdown, not a capacity cap
description: NEVER use the 5-hour rate-limit window's "remaining minutes" to scope work, choose between options, or decide whether to start a target. It indicates when the token allowance refreshes — not how much capacity is left.
type: feedback
originSessionId: 2241ab31-2d2e-49e5-885b-57096221d658
---
The 5-hour rate-limit window's "remaining minutes" is a **reset countdown**,
not a measure of remaining work capacity. When the window elapses, the token
allowance refreshes to 100%. Shorter remaining = closer to a full reset =
*more* tokens available shortly, not fewer.

**Why:** Mischa corrected this on 2026-04-24 (session 320) after I asked an
AskUserQuestion fork (Phase C vs trust-weighted docs vs sub-step) scoped by
"32 m remaining" — the question was framed as "what fits in the budget?" when
the budget framing itself was wrong. He said: *"always ignore the budget
window time remaining. it's only an indicator of when our allowance resets to
100%. the shorter amount of time remaining the more tokens we have when it
resets."* The fix landed across `scripts/session-loop.sh` (removed the 85% stop
gate), `scripts/budget-capsule.py` / `governance-state.py` / `temporal-check.sh`
(reframed output as "Reset countdown"), and `CLAUDE.md` / `DIRECTIVES.md` /
`AUTONOMY.md` (invariant #11) / `docs/{LAND-CRITERIA,EFFORT-PROTOCOL,SESSION-PROTOCOL,WORKFLOW-MAP,QUICKSTART,AUTONOMOUS-GOVERNANCE,FOCKSPACE-BLUEPRINT}.md`.

**How to apply:**

- Display window state as informational telemetry only ("Reset countdown:
  Nm until refresh") — never as a scarcity gauge.
- Real loop-stop signals are content-based: regime=LAND, attackable pool
  exhausted, hard error, explicit user signal. The 5h window is none of
  these.
- Real rate-limit constraints are 429/529 hits — handle by retry/wait or
  pivot of activity.
- Per-target token quotas in `docs/EFFORT-PROTOCOL.md`
  (TRIVIAL/EASY/MEDIUM/HARD/CLAY) are independent of the window and continue
  to apply across resets.
- When tempted to write "I have N minutes remaining so I should pick the
  smaller task," check the impulse: the right scoping question is "what is
  the most leveraged push available, and what is its per-target quota?"
- Heartbeat language to retire: "sub-floor budget," "out of budget,"
  "budget exhausted." Replace with content-based framing.

This is invariant #11 in `AUTONOMY.md` (added v1.1, session 320).
