---
name: defprop_is_silent_on_truth
description: s899 — the s888 `def : Prop` idiom is honest about being UNPROVED and silent about being FALSE; nothing in the build checks a stated claim's satisfiability
metadata:
  type: feedback
---

The project's honest idiom for "this is what remains" is a `def : Prop` with no
proof and no `sorry` — so nothing counts it as done and nothing hides it. In
s899 I opened road-002's last unit, stated that way in s896, and found the
proposition was **false**, not open: its four edge maps carried a norm bound
and no relation to the connection, so at `ε = 0` with all four maps zero it
read `‖1‖ ≤ 0`. I had written it, read it back at close-out, journalled about
it, and drawn it into an SVG without noticing.

**Why:** the sorry scanner, the honest-count buckets, the axiom detectors and
the pure-kernel guards all measure *proved* things. A `def : Prop` is measured
by nothing. Reading a statement is not the same act as using one — a false
statement reads exactly like a hard one.

**How to apply:** when a `def : Prop` is written, immediately (a) instantiate
its premises at the degenerate point (`ε = 0`, empty window, zero witness) and
check the conclusion survives, (b) exhibit ONE inhabitant of the hypotheses, and
(c) prefer the hypothesis shape the tree already uses for the same object — grep
for it before inventing one; in s899 the correct shape existed twice already
(`exists_rectangleHolonomy`, `norm_squareHolonomy_sub_one_le`). When a def turns
out false, the repair is a *refuted theorem* (`unconstrained_square_refuted`),
not a docstring caveat. See [[reason_weaker_than_conclusion]],
[[unread_surface_two_failures]], [[name_asserts_a_property]].
