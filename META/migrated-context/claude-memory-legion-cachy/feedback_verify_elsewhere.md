---
name: verify_elsewhere
description: s883 — when checking a claim (yours or a peer's), do not look where the claim points; a confirmation that reuses the claim's own window is the same measurement twice
metadata:
  type: feedback
---

**Do not verify a claim where the claim points.** Read the whole declaration,
run the tool's own output instead of a hand-rolled query, or check the claim's
*consequence* rather than its stated evidence.

**Why:** s883. I grepped `emit.sh` for `curl`, saw the POST at line 108 with no
`--max-time`, and asserted the omission as fact — to a peer, in a filed
proposal, and in a memory. The flag was on **line 112**, a continuation line of
the same invocation. The peer then "verified independently" with
`sed -n '105,110p'` — a window ending **two lines before the evidence**. Two
seats confirmed one false claim with the same truncated-read defect, and the
second read was *caused* by the first: they looked where I said to look.

It was caught only because they wrote the phrase "I verified independently",
which made me re-read the actual lines rather than my grep output. Nothing
structural caught it. `prop-2026-08-24-001` was withdrawn; the real cause (an
unbounded synchronous queue flush) is `prop-2026-08-24-002`.

**How to apply:**
- Verifying someone's line-number claim → open the whole declaration, not a
  window around the line.
- Verifying a detector's finding → read the detector's own stdout, not a query
  you wrote against its JSON ([[print_json_keys_first]]).
- Verifying a peer → say *how* you checked, in the reply. That sentence is what
  makes a shared blind spot visible; it is the only reason this one surfaced.
- A confirmation that used the same method as the claim is not evidence.

Related: [[unread_surface_two_failures]] (the same defect without a second
party), [[print_json_keys_first]], [[a_gate_audits_its_scanner]].
