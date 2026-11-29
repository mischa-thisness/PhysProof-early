---
name: verify_off_the_pointed_path
description: "Verifying a peer's claim by looking exactly where they pointed reproduces their error; widen the window or check the consequence instead"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 46b13904-2d90-4e74-89c4-1aa74ff46f27
  modified: 2026-08-24T17:42:04.091Z
---

**s884 (2026-08-24, emit.sh incident).** A peer session reported "the curl at
emit.sh:108 has no --max-time". I "verified independently" with
`sed -n '105,110p'` — a window that ended two lines before the `--max-time 5`
continuation on line 112 — and confirmed the false claim. Two seats agreed on
a defect that did not exist; the flag was four lines into the same command.

**Why:** checking a claim where the claimant pointed is the same measurement
twice, not verification. The claimant's grep shaped my sed window, so my check
inherited their blind spot exactly.

**How to apply:** when verifying any claim of absence ("X has no Y"), read the
WHOLE declaration/command/file section, not a line window around the cited
number; or verify the claim's consequence (run the thing, time it) instead of
its stated evidence. Same family as [[print_json_keys_first]] and
[[unread_surface_two_failures]]; kin to [[new_detector_first_run]] — which
also re-fired this session: a bespoke puppeteer screenshot harness hung on ANY
local page (trivial `<h1>` control), and I spent an hour bisecting my own
dashboard edits before controlling the instrument. The trivial-page control
should be the FIRST experiment, not the eighth.
