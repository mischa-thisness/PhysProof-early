---
name: check_the_degenerate_model
description: s866 — an entire arc of true theorems can be satisfiable by a degenerate model (abelian, trivial, empty); no honest-count detector sees it, so ask the model question directly
metadata:
  type: feedback
---

Periodically ask of an arc, not of a single theorem: **is every statement I
have proved here still true in a degenerate model?** If yes, the arc has not
yet said the thing it is about, and the repair is a *theorem that rules the
model out*, not a stronger proof of anything already stated.

**Why:** sessions 855–865 built the transport group — closure laws, a
`Subgroup` packaging, a free-normalisation equivalence, a duration
normalisation, an exponential lower bound, a path-component upper bound, an
exact determination over `ℂ`, and a rectangle holonomy. Every one is honest and
sorry-free. **All of them are satisfiable by an abelian group.** The `ℂ`
determination *is* `U(1)`. Nothing anywhere forced two transports to fail to
commute — which for a Yang–Mills road is the whole difficulty. s866 fixed it in
three lines (`restTransportSubgroup_quaternion_noncommutative`: `i, j` are
members and `ij ≠ ji`), and the fix was cheap precisely because the gap was
never in the proofs.

No detector in this repo can find this. `sorry-scan` counts tokens;
`detect-conditional-form` reads proof bodies; `detect-unrealized-clause` reads
docstrings against types. None can ask whether the accumulated statements
*permit* a world in which the subject matter is trivial.

**How to apply:** at an arc's natural pause (a journal's "what should happen
next"), name the smallest model that satisfies everything proved so far. If it
is degenerate — abelian, trivial, one-element, flat — write the witness that
excludes it before moving on, and prefer a **computed value** to an inequality
(s865: `= -1` beat `≠ 1` and turned out to be the spinor sign). Related:
[[vacuous_existential_sorry_trap]], [[project_statement_bugs]],
[[gap_vs_plumbing_bias]].
