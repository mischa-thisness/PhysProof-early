---
name: print_json_keys_first
description: s864 — an ad-hoc grep over a report JSON with a guessed key returns [] and reads as "clean"; print the keys before believing a zero
metadata:
  type: feedback
---

When spot-checking a detector report (`.conditional-form-report.json`,
`.unrealized-clause-report.json`, …), **print `list(d.keys())` before
filtering**. Guessing `d.get('findings', d.get('theorems', []))` on a file
whose real key is `conditional_form` returns an empty list, and the check
prints `hits in my files: 0` — indistinguishable from a genuinely clean
result.

**Why:** s864 ran exactly this and concluded the new declarations were clean.
They were not: `isTransport_endpoint` was in the report the whole time (a
legitimate intro-rule for a `def`, `counted_as_done: false`, so nothing was
actually wrong — but the check that said so was blind, not right). The
detector's own printed summary would have shown it; only the hand-rolled JSON
query hid it.

**How to apply:** prefer the detector's own stdout over a JSON query. If you
must query the JSON, print the keys in the same command. A zero from a query
you have not validated is not evidence of absence — same family as
[[guards_green_because_blind]] and [[a_gate_audits_its_scanner]], but the
mechanism here is *your own throwaway script*, not the shipped tool.
