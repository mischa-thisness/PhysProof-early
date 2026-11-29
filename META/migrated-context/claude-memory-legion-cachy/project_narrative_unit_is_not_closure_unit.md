---
name: project_narrative_unit_is_not_closure_unit
description: "s828/s839 — approved deletion lists get their boundary wrong twice; the check is \"which members have consumers OUTSIDE the proposed set\""
metadata: 
  node_type: memory
  type: project
  originSessionId: 792ed26c-3065-4a9c-b0ce-165663fe2d4f
  modified: 2026-08-14T01:41:59.371Z
---

**s828** — `prop-2026-08-12-013` listed fifteen declarations as "the s711 all-sets
spectral-Laplace chain" to delete. `#print axioms` on each: **seven** carry the refuted
`weighted_stepFun_L2_convergence`; **eight** are pure kernel. `laplaceKernel` is one of the
pure eight AND load-bearing — the s826 headline
`tendsto_stepApprox_laplaceKernel_schwingerTwoPointB` is *stated over* it. Executing the
approved proposal verbatim would have broken the build and deleted proved mathematics.

**Why:** the list was assembled from the prose, and four documents describe the block as one
arc. Lean has no such object — it has fifteen closures, and the split runs down the middle of
the arc at a boundary the prose never names: **whether `integralBounded` gets a measurable or a
continuous integrand**. A regularity class. The narrative unit and the soundness unit coincided
nowhere.

**How to apply:** before executing ANY deletion list phrased as "the X chain", `#print axioms`
every member. The contamination seam may be *inside* the thing everyone calls one object.
Falsifier filed as `pexp-828-01` (`closure_split_within_file`, recheck ~s831): group each
file's declarations by axiom closure and flag files whose members split — if only
`WickRotation.lean` flags, this is an anecdote and stop generalising.

## Second sighting, s839 — the boundary was crossed by ONE edge, and the title knew

`prop-2026-08-13-001` enumerated **ten** declarations to delete; its own **title** said
**eleven**; the two disagreed for seven sessions and three sessions cited the proposal as
"fully measured". The closed subtree is eleven.
`scalarMeasure_eq_of_bounded_integrals_agree` was never enumerated, yet it is the sole
consumer — *from outside the ten* — of `proj_inner_diag_of_measurable_agreement`, so
**deleting the enumerated ten would have broken the build**; and its own only consumer is
inside the set, so it dies with them. Not ten-plus-a-mistake: the unique closure, with the
list crossing its boundary at the one edge that mattered.

**The check that finds it** (~40 lines, now load-bearing twice): strip comments
nesting-aware, drop `assert_*`/`#check` guard lines, attribute every remaining reference to
its **enclosing declaration**, then invert the question — not "who uses X" but *which
members of my set have a consumer outside the set*. A per-name `grep` cannot see it, because
the consuming declaration is not in the list you are grepping for. `private` bounds the
search to one file; it does not end it.

**Two corollaries measured the same session.** (1) An `axiom` is never a carrier of
anything — no proof, no closure — so a carrier-count delta will miss by exactly the number
of axioms deleted (predicted −13, measured −12). (2) Verify a structural edit against
*structure*: the declaration-name list before/after (94 → 83, zero unintended), never line
counts — the range arithmetic was wrong by 160 lines and harmless, and only the name diff
could show that.

**And the uncomfortable part:** the careful prose was wrong and the careless title was
right. The rationale states its consumer scope inside the claim (the s830 correction), names
what it does not assert, and refuses a judgment call on the reader's behalf — all good, none
of it a count. Care about honesty and care about arithmetic are different muscles.
Falsifier filed as the s839 heartbeat-555 hypothesis: file deletion proposals with the
closure check **as data** (per member: consumers outside the set), not as a prose assertion
of "zero consumers".

Related: [[project_purity_is_not_compatibility]] (s838, same week: a *correct* measurement
whose inference overreached), [[project_stated_reasons_are_the_target]] (the s797 note's own stated blocker —
"the Laplace kernel's indicator cutoff is discontinuous" — was false once you clamp instead of
cut), [[project_refuted_axiom_has_no_bucket]], [[project_guards_measure_proxies]].
