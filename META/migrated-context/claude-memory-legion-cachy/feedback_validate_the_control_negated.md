---
name: validate-the-control-negated
description: s852 — a negative control that never negated reads as strength; assert the control created the violating condition, then restore
metadata:
  type: feedback
---

**s852.** Before believing any measurement, three clauses — and they apply to
the auditor as forcefully as to the audited:

(a) **subject exists** — assert the thing measured is present; never read a `0`
as health (s851's header-budget probe read `hdr=0px` on a page with no header);
(b) **axis varied** — assert the arm differs the way you think (s851: forty
green route×width cells, every one portrait);
(c) **negation took** — for any "I tried to break it and it held", confirm the
control actually created the violating condition, then restore it.

**Why (c) is the dangerous one:** it fails in the *flattering* direction. I
stripped a DO-NOT-CLOSE marker to test `.refused-escapes.json`'s binding check,
got zero violations, and had "the check is blind" half-written — the marker had
survived eleven lines down under other words. Removing the real one gives 1
violation. "I could not break it" is the sentence a careful person wants to
write, so it trips no instinct. Twenty minutes earlier my own new detector
(`audit-the-audits.py`) had committed the same class: a Makefile parser blind
to the one-line `target: ; cmd` form silently bucketed 15 of 44 checks as
findings.

**How to apply:** run the control, confirm the metric MOVES, restore, confirm
it moves back. Print the intermediate (unresolved / absent / degenerate) count
in its own bucket rather than folding it into the result — that is the only
reason I caught the parser gap. See [[project_gates_that_cannot_fail]],
[[new_detector_first_run]], [[sweep_the_other_axis]].
