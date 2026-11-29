---
name: replacement_table_is_prose
description: "s902 — a 'X is replaced by Y' table is prose with no forcing function; I nearly recorded a 2C bound as replacing a C one because both are true theorems about different objects"
metadata:
  node_type: memory
  type: feedback
---

**s902.** Listing which of five contaminated carriers now had pure-kernel
replacements, I had four in the "done" column. One was
`norm_integralBounded_le → norm_pvmBorelOp_le`. They are **not the same
theorem**: the old gives `C‖x‖`, mine gave `2C‖x‖`.

Nothing in the build would have caught it. Both are true theorems, about
*different objects*, so no gate compares them — a replacement table is prose,
and prose has no forcing function the way a typechecked statement does. The
entry would have stood; a later session would have migrated a consumer, found
the bound too weak, and it would have looked like a Lean problem rather than a
bookkeeping lie made sessions earlier.

**Why:** this is the same shape as [[reason_weaker_than_conclusion]] pointed the
other way. There, "our lemmas only give X" was a fact about the ROUTE mistaken
for a fact about the mathematics. Here, a fact about my route (the polarisation
costs a factor of two) was about to be recorded as a fact about the
*replacement relation*. Migration bookkeeping is exactly where route-facts
disguise themselves as object-facts, because the two objects are never in the
same statement.

**How to apply:** when writing "A is replaced by B", put the two SIGNATURES side
by side and diff them literally — constants, quantifier order, hypothesis
strength. The tell here was small and sufficient: the constants did not look
alike. Better still, land the comparison as a theorem when the two objects can
appear in one statement (s902's `pvmBorelOpB` exists only so that a refutation
and a repair could be stated against the *same* predicate in the *same*
signature). Record "done / done-if / blocked" rather than an undifferentiated
count: "three, one conditional, one blocked on a named theorem" reads worse than
"four of five" and is worth more.

Related: [[docstring_is_a_proposition]], [[the_guard_may_be_a_theorem]],
[[verify_elsewhere]], [[name_asserts_a_property]].
