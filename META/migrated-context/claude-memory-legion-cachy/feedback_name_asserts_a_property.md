---
name: feedback_name_asserts_a_property
description: "s895 — when a definition's NAME asserts a structural property (loop, path, measure, embedding), nothing in the build checks the name; state the property as a predicate and prove it, then mutate the control"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 0aeff275-f962-4433-9ee9-d7d9abb06d6b
  modified: 2026-08-31T17:10:42.677Z
---

**s895** — I defined `rectangleLoop : List (Edge × Bool)` and called it a *loop*.
A list of oriented edges carries **no connectivity whatsoever**: `loopHolonomy`
would happily multiply four unrelated link variables and never complain. The
word "loop" was doing all the work and it lived in a docstring.

The class: when a definition's **identifier** asserts a structural property —
loop, path, walk, measure, embedding, ordering, closure — the build checks the
*type*, never the *name*. Three instances surfaced in one session: my own
`rectangleLoop`; s888's `p 0 = (e₀, true)` (see
[[feedback_wlog_hides_a_question]]); and a dashboard node desc claiming the SM
couplings converge when the file proves they do not.

**Why:** this is the failure mode I keep auditing in *other people's* scripts —
a claim with no forcing function — and it is easiest to commit in code I wrote
an hour ago, because I still remember what I meant. Distinct from
[[feedback_docstring_is_a_proposition]]: that is about prose, this is about the
identifier, and the remedy is different.

**How to apply:** after naming a definition, ask what the name promises that the
type does not. Write the promise as a predicate (`IsWalk l a b`), prove it of
the definition, and then — the part that matters — **mutation-prove the
predicate is hard to satisfy**. Build the natural mistake (I flipped the return
legs' orientation bits but left them in forward order) and prove it is
*rejected*; then restore the correct form and confirm the rejection turns into
an acceptance. A predicate everything passes proves nothing. See
[[feedback_mutation_beats_coverage]] and [[feedback_validate_the_control_negated]].
