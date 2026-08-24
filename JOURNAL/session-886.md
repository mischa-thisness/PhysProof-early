# Session 886 — 2026-08-24 (the thermometer and the known temperature are in different rooms)

## Goal

Three journals — s883, s884, s885 — carried the same open question: **how loose
is the bound?** The arc has exactly one case with an exact answer (s865's
quaternion square, `rectHolonomy quatI quatJ (π/2) (π/2) = −1`), and comparing
the two is the only reality check available to it.

This session tries to make that comparison.

## What we proved

**The comparison cannot be made, and that is the result.**
`quatSquare_exact_but_out_of_range`: `squareBound_le` requires `ε ≤ 1`, and the
quaternion square has `ε = π/2 > 1` (`quatSquare_side_gt_one`, from
`Real.pi_gt_three`). **The one instance with an exact answer lies outside the
estimate's hypotheses.**

That is not a defect. `ε ≤ 1` is exactly where `ε³ ≤ ε²` comes from in
`prodErr_le_of_le'`, and an asymptotic estimate owes nothing at a quarter turn.
But the consequence is worth stating plainly: **this development's `O(ε²)`
machinery has never been checked against a case where the answer is
independently known**, because the only candidate is out of range.

**A second, independent derivation of `constPlanar_firstOrderTerm`.**
`constPlanar_lipschitz_zero`: a constant connection is `0`-Lipschitz
transversely, both differences being identically zero.
`constPlanar_firstOrderTerm_via_lipschitz`: therefore
`norm_firstOrderTerm_le` at `L = 0` gives `‖firstOrderTerm‖ ≤ 0`, hence `= 0`.

s877 proved the same thing by computing the two transverse differences
directly. The two routes are genuinely different — s877's is a `simp` on the
definition, this one runs the whole `O(S·T)` cancellation estimate — so if the
estimate carried a sign error they would disagree. They do not.

## What we advanced but didn't complete

**A real numeric check.** There is still none, and now it is known that the
obvious candidate cannot supply one. Getting one needs either an exactly
computable holonomy at `ε ≤ 1` — the quaternion construction at, say,
`ε = 1/2`, where the value is `exp` of something and not `−1` — or a numeric
evaluation of the tower against a numerically-integrated holonomy. Neither is
written.

**Identifying the second-order term as `−ε²·F`** — unchanged, HARD, next arc.

## What worked / what didn't

- **Trying the check rather than re-listing it** — the question had survived three journals as an "open question"; ten minutes of actually attempting it produced a theorem and closed it, in the sense of establishing that it cannot be answered that way.
- **The `L = 0` cross-check is a genuine second measurement** — s877 computes the transverse differences; this runs the estimate. Different code paths, same answer, which is what a cross-check is supposed to be (and is exactly what the s883 `verify_elsewhere` lesson says to look for).
- **`norm_le_zero_iff` for "bounded by zero, hence zero"** — the estimate gives `≤ 0` and the conclusion wants `= 0`; one lemma.
- **All four declarations first attempt.**

## Proof patterns discovered

- **Attempt the sanity check; the failure is the result** — "how loose is the bound" had no answer, and the reason it has no answer (the exact case is out of range) is more informative than a number would have been.
- **A cross-check must run different code** — `constPlanar_firstOrderTerm` via `simp` and via the cancellation estimate are two measurements; two `simp`s would have been one.
- **State a hypothesis failure as a theorem** — `1 < π/2` is trivial, and stating it beside the exact value makes "these two results have never been in contact" a checkable claim rather than a remark.

## Difficulty calibration

- `constPlanar_lipschitz_zero`: rated TRIVIAL, actual TRIVIAL — `simp [constPlanar]`.
- `constPlanar_firstOrderTerm_via_lipschitz`: rated EASY, actual EASY — the estimate at `L = 0` plus `norm_le_zero_iff`.
- `quatSquare_side_gt_one`: rated TRIVIAL, actual TRIVIAL — `linarith [Real.pi_gt_three]`.
- `quatSquare_exact_but_out_of_range`: rated TRIVIAL, actual TRIVIAL — a pair of prior results.
- **A real numeric check: rated MEDIUM, NOT ATTEMPTED** — needs an exactly computable holonomy at `ε ≤ 1`.
- **Identifying the second-order term as `−ε²F`: rated HARD, NOT ATTEMPTED.**

Twenty-fourth session. Nothing hard here; the value is that a question which
had been deferred three times is now answered, and the answer is a limitation
rather than a number.

## Literature

- **Wilson (1974)** — the plaquette expansion is asymptotic in `a`; nobody checks it at `a` of order one, which is the same fact this session records for its own estimate.
- **Hamilton (1843)** — `(ji)² = −1`, the exact value that turns out to be out of range.
- **Kobayashi & Nomizu I, §II.5** — the identity whose content half remains.

## Formalization insights

**`norm_le_zero_iff` is the bridge from an estimate to an equality.** An
estimate that happens to give `≤ 0` is stronger than it looks; the lemma turns
it into `= 0` and lets a bound serve as a computation.

**A hypothesis failure is worth a named theorem when it is load-bearing for a
comparison.** `quatSquare_side_gt_one` is `linarith [Real.pi_gt_three]`, and
its value is entirely in being *stated next to* the exact value, so that
"never in contact" is something the file asserts rather than something a reader
must notice.

## In plain language

For three sessions I have written down the same question: the bound says the
loop's effect is at most such-and-such — is that anywhere near the truth?

There is exactly one loop in this whole development whose effect is known
exactly: the quaternion square from nine sessions ago, which comes home
reversed. So: compare.

You cannot. The bound only applies to squares of side at most 1, and that
square has side π/2, which is about 1.57. The one case with a known answer is
outside the range where the estimate says anything at all.

That is a fair limitation — the estimate is about *small* loops and a quarter
turn is not small — but it means the machinery and the one known answer have
never actually met. Better to have that written down than to keep listing the
question.

(Confidence: 97. "Out of range, so no comparison" is exactly the two theorems.
Where it breaks: nothing substantive — though "the bound only applies to side
at most 1" is `squareBound_le`'s hypothesis specifically; the *expansion* itself
(s881) has no such restriction.)

## How this connects to the mass gap

Lattice arguments use the plaquette expansion at small spacing and never at
spacing of order one, so the restriction is the normal one. What this session
establishes is that PhysProof's version has not been validated against any
independently-known value — which is a statement about the *evidence* for the
formalisation, not about its correctness. The proofs are kernel-checked; what
is missing is the second kind of check.

## What should happen next

1. **Identify the second-order term as `−ε²·F`** — the next arc, HARD.
2. **A numeric check inside the range** — an exactly computable holonomy at
   `ε ≤ 1`; the quaternion construction at `ε = 1/2` gives
   `exp(−½i)`-type values rather than `−1`, so the exact answer exists but is
   not as clean.
3. **Multiplicativity under subdivision** — untouched.

## Open questions

- Is there a connection with an exactly computable rectangle holonomy at small
  `ε`? Commuting components give `1` (s865) which is uninformative; the
  quaternion case is exact but only at special angles. A one-parameter family
  with a closed form would be the ideal test case.
- `squareBound_le`'s `ε ≤ 1` is an artifact of normalising `ε³ ≤ ε²`. A version
  with `ε ≤ ε₀` and `ε₀` carried into the constant would apply at `π/2` — at
  the cost of a worse constant. Worth it only if a test case exists there.
- The `L = 0` cross-check agreed. Are there other places in the arc where two
  independent routes to the same value could be run cheaply? `rectHolonomy` via
  `rectHolonomy_eq_edge_composite` versus via `constPlanar_rectangleHolonomy` is
  one candidate.

## Sorry status changes

None. Four sorry-free declarations added, all `assert_no_sorry` and
`assert_pure_kernel` guarded.

## Session audit (22 dimensions)

Manual observations:

- Full build clean: 8700 jobs, 0 errors, 11036 declarations, six linters green.
- No new imports.
- **The session's content is a negative result, stated as one.** The docstring
  and three journal sections say that the estimate has never been checked
  against an independently-known value and that the only candidate is out of
  range — a limitation on the *evidence*, distinguished explicitly from a doubt
  about the proofs.
- The `L = 0` cross-check is a genuine second measurement (different code path,
  same answer), which is the `verify_elsewhere` discipline applied inside the
  library rather than across sessions.

## Files modified

```
 PhysProof/Geometry/FiberBundle/UnitaryBundleLift.lean | 72 ++
```

## Activity log highlights

- `discovery quatSquare_exact_but_out_of_range` — the only exact answer is outside the only estimate
