---
name: use_surfaces_what_reading_cannot
description: "s899–s900 — all three statement defects on road-002/road-001 surfaced on the first attempt to USE the object and on none of the re-reads; reading checks well-formedness, using checks inhabitedness"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 270779d3-a3c2-4121-a95a-7092f777c252
  modified: 2026-09-01T01:43:30.554Z
---

**s899–s900, three defects, one detection signature.** `GeneralC1Identification`'s
hypotheses (four edge maps with a norm bound and no tie to the connection — at
ε=0 it read `‖1‖ ≤ 0`), its `K·ε³` rate, and `norm_dysonPair_sub_sq_le`'s
`∀ t, ‖A t − A' t‖ ≤ D`. Every one had been re-read repeatedly and looked
fine. Every one broke on the **first attempt to discharge it**.

`norm_dysonPair_sub_sq_le` is the cleanest case: the hypothesis is a perfectly
ordinary-looking Lipschitz bound, and the lemma is *true*. It is simply
unsatisfiable in the use it was written for — a transverse difference of a
bounded jointly-continuous field is small near the corner and says nothing at
`t = π/(2ε)`. Nothing about the sentence is malformed.

**Why:** reading checks whether a statement is well-formed. Only using it
checks whether its hypotheses are *inhabited* in the situation that needs
them. Re-reading is therefore not a weaker version of the same check — it is a
check of a different property, and it will pass forever on an unsatisfiable
hypothesis.

**How to apply:** when a road note or docstring says "X cannot be repaired
because Y", execute Y before scoping the repair — the execution is cheap
(usually the existing countermodel instantiated one level up, in hypothesis
form, pinned with `assert_not_axiom`) and the plan it would have licensed is
not. Do not treat a re-read as verification of a hypothesis; discharge it on
the concrete instance instead. Logged with a falsifier as `pexp-900-01`:
if fewer than 2 of the next 10 executed reasons turn out wrong, drop the step.
Running count s899–s900: 3 executed, 2 wrong outright.

Related: [[stated_reasons_are_the_target]] (the reason is the thing to check),
[[docstring_is_a_proposition]] (nothing in the build checks prose),
[[refutation_needs_a_tripwire]] (the deliverable of a refutation is the gate),
[[reason_weaker_than_conclusion]] (a route fact is not a mathematics fact),
[[defprop_is_silent_on_truth]], [[wlog_hides_a_question]].
