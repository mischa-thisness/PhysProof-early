---
name: red_gate_asks_which_side_is_wrong
description: "s790 — both red integrity gates resolved on opposite sides: one was a detector false positive, one a real overclaim. Diagnose which before touching either"
metadata: 
  node_type: memory
  type: project
  originSessionId: 884a77e6-2ef1-4079-8f26-15a46a40418c
  modified: 2026-08-06T15:12:55.380Z
---

`make integrity` was red on two gates. Reflex says "fix the Lean". Both
resolved correctly only because the first question asked was *which side is
wrong, the code or the detector* — and the answer differed:

**`phantom-params-gate` — the DETECTOR was wrong.** It flagged
`LocallyTrivialPrincipalBundle`'s `G` and `P` as phantom. They are consumed by
`extends PrincipalBundle G P M`. The module docstring listed "`extends`
clauses approximated" as a declared limit and then **never implemented any
handling** — the clause sat inside `params_src`, was scanned for *binders*,
and never for *uses*. Adding a field to satisfy the gate would have been
inventing a defect to appease a blind check. Fix: a third mechanical rule
(`EXTENDS`) beside the existing underscore and sibling-binder rules — all
three are the same shape, "this parameter is structurally required elsewhere
in the header."

**`construction-tautology-gate` — the CODE was wrong**, and worse than the
gate said. `newellLadder_spans_eleven_decades` is `7 − (−4) = 11` over an
`exponent` table stipulated 60 lines above, and it is *entailed* by
`all_length` (12 rungs) + `newellLadder_strictMono` (step 1), both already in
the file — a corollary of two stated facts wearing the costume of a finding.
The gate only asked for disclosure. Reading the file found the real defect one
level up: the `@dashboard` `desc` listed it among **"Genuine theorems"**. That
is the [[stated_reasons_are_the_target]] pattern again — the prose justifying
the work was the false part.

**How to apply:** a red gate is a claim that code and checker disagree; it
does not say which is lying. Before editing either, read the detector's own
declared limits (both scripts stated theirs in the docstring, and one of them
had never been implemented), then read the flagged declaration and everything
its docstring asserts about it. Fixing the wrong side is silent in both
directions — an invented field looks like diligence, and a disclosed overclaim
looks like honesty.

Tripwire landed for the first one, per [[refutation_needs_a_tripwire]]: the
detector had **no self-test at all**, so each of its three mechanical rules
was added after a live false positive with nothing to say the earlier ones
were still needed. `scan_source()` extracted, 6 fixtures added including a
positive control, verified the suite fails when the new rule is removed, wired
into `make test` (now 5 harnesses).
