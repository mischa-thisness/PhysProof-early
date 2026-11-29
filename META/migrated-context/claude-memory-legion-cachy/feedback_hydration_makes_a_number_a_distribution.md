---
name: hydration_makes_a_number_a_distribution
description: "s851 — a single measurement of a live-data page is a sample, not a value; A/B with repeats before calling a delta a regression"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: c4926cbb-ae30-4f6e-9a76-ec164648ffbc
  modified: 2026-08-19T01:25:26.815Z
---

**s851** — measuring a page that hydrates from `/api` gives a **distribution**,
not a number. Three readings looked like regressions in one single-pass run;
none of them was what it appeared to be:

| reading | looked like | actually was |
|---|---|---|
| 1440 header 249px vs 211px baseline | my CSS regressed desktop | hydration: 18 stat pills / 7 header rows vs 12 / 5. The arm **without** my change also read 249 |
| portrait /live 191px vs 266px | an improvement | `stat=0, rows=0` — the stats had not hydrated at all. A missing element reads as a win |
| landscape 255px vs 207px | my CSS regressed landscape | a **real** +48px, but from a *peer session's* nav chip wrapping the nav to its own row in 810–920 |

**Why:** each would have sent me hunting in the wrong file — two into my own
correct CSS, one into a false all-clear. An improvement that is really a
missing element is the dangerous one: it flatters the work.

**How to apply:**
- Before calling a delta a regression, run a controlled **A/B with ≥3 reps
  per arm**: both arms carrying every other in-flight change, so the only
  variable is yours. Build the arms from **isolated source copies**, never by
  swapping a file in a shared tree — a peer deploys from that tree.
- Record a co-varying witness (here: stat count and header row count). A
  header delta that tracks the pill count is hydration; one that does not is
  layout.
- Reconcile rather than assume: `255 − 207 = 48` matched the peer's
  independently measured band **to the pixel**. Two instruments agreeing is
  worth more than either alone — and see
  [[volunteer_the_delta_across_seats]]: in a shared tree only the hand that
  moved a number can cheaply isolate it, so say so unprompted.

Related: [[local_shell_render_loop]], [[sweep_the_other_axis]].
