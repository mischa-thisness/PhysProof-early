---
name: feedback_break_the_target_that_discharges_four_things
description: "s906 — when a target's appeal is 'this discharges several open items at once', spend ten minutes trying to REFUTE it before starting; that appeal is equally the signature of a real structural insight and of a statement that has quietly widened past what is true, and looking cannot tell them apart"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 0192243d-a2e3-41eb-befe-5f21c2389637
  modified: 2026-09-19T22:19:03.927Z
---

**s906 (2026-09-19).** Two targets that morning had the same shape — each would
close several open items at a stroke — and they came out opposite ways.

**The one that was real.** PhysProof had built the bounded Borel functional
calculus twice on two development lines (`pvmBorelOp`, `offDiagOp`), each
proving theorems the other lacked. Identifying them discharged three road units
priced at 120 + 200 + 300 lines, in eleven lines total. It held because it was
an *application of a uniqueness lemma already in the tree* — there was nothing
to widen. See [[project_two_calculi_identified]].

**The one that was not.** `IsSturmCount` (for every threshold, strict `<`, no
minor hypothesis) looked like the better road target than the guarded axiom:
both bisection consumers already factor through `*_of_sturm`, so proving it
would drop their tridiagonality hypothesis and make the computable eigenvalue
algorithm correct for every rational Hermitian matrix. Four things at once. I
could see the shape of that session.

It is false, and breaking it took about four minutes: `(0) ⊕ [[0,1],[1,0]]` at
`t = 0` has leading-minor sequence `(1,0,0,0)` — three consecutive zeros — so
the sign-change count reads 0 while `−1` is a genuine eigenvalue. A sign-change
count cannot see an eigenvalue across a run of vanishing minors; unreduced
tridiagonal matrices cannot produce such a run, which is exactly why the
existing brick stops where it does and why `hminors` is in the axiom.

**Why:** the reason the prize was attractive was also the reason to distrust
it. Work that discharges four things at once is either a genuine structural
identification or a statement that has widened past what is true, and I cannot
tell those apart by inspection — only by trying to break each.

**How to apply.** Before starting any target whose pitch includes "this also
closes X, Y and Z": spend ten minutes on a counterexample. Build the smallest
concrete instance and compute both sides. In this project that means a `Fin 2`
or `Fin 3` matrix and `norm_num`/`det_fin_three` — note `decide` cannot reduce
Mathlib's `det`, so compute minors entry-by-entry via `det_fin_one` /
`det_fin_two` / `det_fin_three`, the pattern `FiniteDimSpectral.lean`'s own
`diag(0,1)` countermodel established. If it survives ten minutes, start; if it
breaks, you have saved a session AND gained a kernel-checked refutation worth
committing.

Related: [[use_surfaces_what_reading_cannot]], [[wlog_hides_a_question]],
[[name_asserts_a_property]], [[defprop_is_silent_on_truth]],
[[check_the_degenerate_model]], [[project_statement_bugs]].
