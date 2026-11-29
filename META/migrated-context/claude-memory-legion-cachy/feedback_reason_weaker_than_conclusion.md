---
name: reason_weaker_than_conclusion
description: s899/s918 — "our lemmas only give X" / "blocked at step N" is a fact about the route, not the mathematics; check the textbook route before accepting a wall
metadata:
  type: feedback
---

In s899 I corrected a statement's rate from `K·ε³` to `o(ε²)` and justified it:
"`PlanarConnectionC1` asks only that the partials be continuous, and both
extraction lemmas the assembly consumes deliver `o(S·T)`." Nine commissioned
skeptics could not refute the conclusion — and one pointed out the argument was
weaker than it: **a slack lemma does not make a bound false**. A sharper route
might have existed. The conclusion happened to be right; the reason I gave did
not establish it, and it was sitting in a docstring where nothing checks it.

**Why:** weakening a claim feels like the safe, honest direction, so it escapes
the scrutiny a strengthening would get. But an unnecessary weakening is also a
false statement about what is provable — the mirror of over-claiming — and it
silently retires work that was reachable.

**How to apply:** whenever a statement is weakened, ask whether the reason is
about the *mathematics* or about *my route*. If it is about the route, the claim
is unsupported until a counterexample exists. Build the counterexample: it is
usually cheap once an EXACT quantity is in hand (you cannot refute a rate with an
estimate — get the closed form first). Then check the same witness *satisfies*
the weakened form, so the correction is verified from both sides.
**s918 — the same shape, at the scale of a whole wall.** The s580 note in
`AnalyticVector.lean` called "radius-bounded analytic-vector density" the
"genuinely open" content blocking Nelson's theorem. It was true of the global
unitary-group ROUTE it was written for. The textbook deficiency proof never needs
that hypothesis: it walks each vector in fixed steps with a uniform shift that
keeps the radius. The theorem took one session once the textbook route was
checked (s918, 432 lines). The s336 "Stone in disguise" postmortem was the same
kind of error (hb 681). **Before accepting a "blocked at step N" note, check
whether the theorem's textbook proof uses step N at all** (hb 687).
See [[disclaimer_is_not_a_fix]], [[docstring_is_a_proposition]],
[[defprop_is_silent_on_truth]].
