# Session 872 — 2026-08-21 (how far a transport can get in a short time)

## Goal

Eight sessions of structural work left one brick: the `O(ε²)` expansion
relating `rectangleHolonomy` to curvature. The s871 journal predicted this
would be the first step in the arc that resists, because it is analysis rather
than structure.

It does. This session lands its **first-order half** and names precisely what
is missing, rather than claiming the expansion.

## What we proved

**A lift cannot travel faster than its derivative bound.**
`norm_transport_sub_one_le`: if `‖A t · g t‖ ≤ K` on `[0, T]` and `g 0 = 1`,
then `‖g T − 1‖ ≤ K · T`. The mean value inequality
(`Convex.norm_image_sub_le_of_norm_hasDerivWithin_le`) on the convex `Icc 0 T`,
with `g 0 = 1` turning displacement into distance from `1`.

Stated with the **derivative** bound as the hypothesis rather than derived from
separate bounds on `A` and `g`, because that is exactly what the mean value
inequality consumes, and a caller may have `‖A t · g t‖` bounded more sharply
than the product of the factor bounds. `norm_transport_sub_one_le'` is the
convenience form with separate bounds `‖A t‖ ≤ C`, `‖g t‖ ≤ M`, giving
`‖g T − 1‖ ≤ C · M · T`.

**Errors compose across a product.** `norm_mul_sub_one_le`:
`x·y − 1 = x·(y−1) + (x−1)`, so `‖x·y − 1‖ ≤ M·b + a` when `‖x‖ ≤ M`,
`‖x − 1‖ ≤ a`, `‖y − 1‖ ≤ b`. Composable — the four-factor rectangle bound is
three applications.

**The degenerate check.** `transport_zero_window`: `‖g 0 − 1‖ = 0`, so the
estimate is exact at the one point where the answer is independently known.

## What we advanced but didn't complete

**The `O(ε²)` expansion itself.** Two things are missing and both are named in
the source:

1. **The second-order remainder.** `‖g T − 1‖ = O(T)` is first order. The
   expansion needs `g T = 1 − ∫₀ᵀ A + O(T²)`, which requires the *integral*
   form of the ODE (`g t = 1 − ∫₀ᵗ A·g`) and hence Banach-valued FTC. Not
   attempted.
2. **The cancellation.** `norm_mul_sub_one_le` composes four edge errors
   **additively**: four factors each within `O(S)` or `O(T)` of `1` give a
   holonomy within `O(S+T)` of `1`. The expansion's content is that the true
   error is `O(S·T)` — the four edges partly refund each other, and that
   refund is precisely what an additive bound cannot see.

The docstring says both, so a reader cannot mistake the bound for the
expansion. This is the honest state: the first-order ingredient is in, the
theorem is not.

## What worked / what didn't

- **Hypothesising the derivative bound, not the factor bounds** — the mean value inequality wants `‖f' x‖ ≤ K`, so taking that as the hypothesis made the main proof four lines and left the factor-splitting to a corollary.
- **Naming the missing cancellation in the docstring of the lemma that would hide it** — `norm_mul_sub_one_le` is exactly the tool that would let someone write an `O(S+T)` bound and call it the expansion; the docstring says why that is not it.
- **Didn't work first time: `ring` on a noncommutative identity.** `x·y − 1 = x·(y−1) + (x−1)` is true in any ring, but `ring` normalises for commutative ones; `rw [mul_sub, mul_one]; abel` is the fix.
- **Didn't work first time: an unused-section-variable lint** on `transport_zero_window`, which mentions no algebra structure beyond the norm. One `omit`.
- **The failed tactic left a `sorry`, and `assert_pure_kernel` caught it** — the guard fired on `sorryAx` in the same build that reported the tactic failure, which is the guard doing exactly its job on a live mistake rather than a hypothetical one.

## Proof patterns discovered

- **State an estimate in the form its tool consumes** — `norm_transport_sub_one_le` takes `‖A t · g t‖ ≤ K` because that is `Convex.norm_image_sub_le_of_norm_hasDerivWithin_le`'s hypothesis; the split version is a corollary, not the primitive.
- **Document the gap in the lemma that could be mistaken for closing it** — an additive product bound is where an `O(S+T)` result would masquerade as an `O(ST)` one.
- **`ring` is for commutative rings; `abel` plus `mul_sub` does noncommutative linear identities** — a distinction that only shows up when the algebra is genuinely noncommutative, which this arc's is.

## Difficulty calibration

- `norm_transport_sub_one_le`: rated EASY, actual EASY — `convex_Icc`, the MVT, and an `abs_of_nonneg`.
- `norm_transport_sub_one_le'`: rated TRIVIAL, actual TRIVIAL — `norm_mul_le` and `mul_le_mul`.
- `norm_mul_sub_one_le`: rated TRIVIAL, actual EASY — the `ring`/`abel` slip cost one build cycle.
- **The `O(ε²)` expansion: rated HARD, actual NOT ATTEMPTED.** Scoped and declined this session; the ingredients it needs are listed above.

Ninth session, and the streak breaks in the honest way: everything *structural*
was easy again, and the one analytic step was not attempted rather than
attempted and softened. The s868 diagnosis holds and its prediction was right —
the expansion is the first thing here that is not structural.

## Literature

- **Grönwall (1919), *Ann. of Math.* 20, 292–296** — the standard route to `‖g t‖ ≤ e^{Ct}`, which would supply the `M` in the split form uniformly; not used here (the bound is taken as a hypothesis).
- **Magnus (1954), *Comm. Pure Appl. Math.* 7, 649** — the expansion of a time-ordered exponential whose second-order term is the commutator; the `O(ε²)` statement this arc wants is the two-variable analogue.
- **Ambrose & Singer (1953)** — the destination, unchanged and one brick away.
- **Kobayashi & Nomizu I, §II.5** — the rectangle-commutator picture of curvature; the `O(ST)` cancellation is the analytic content of that picture.

## Formalization insights

**`ring` silently assumes commutativity, and the failure is a `ring_nf made no
progress`.** In a noncommutative normed algebra the identity
`x·y − 1 = x·(y−1) + (x−1)` needs `mul_sub` to distribute and `abel` to
rearrange the additive group. Worth knowing before writing algebra in this
file, which is entirely noncommutative by design.

**A tactic failure leaves a `sorry`, and the pure-kernel guard sees it.** The
build reported both the tactic error and `assert_pure_kernel failed:
depends on non-standard axiom(s) [sorryAx]` in one pass. The guard is usually
a regression net; here it was a live second opinion on a proof I had just
mis-written.

## In plain language

Everything so far has been about *which* answers the machinery can produce.
This session asks a different question: **how big can the answer be, if you
only have a little time?**

The answer is the obvious one, and now it is proved: not very. A transport
drifts away from "no change" at a rate set by how strong the field is, so over
a short trip it stays close to no-change, in proportion to the length of the
trip.

What that does *not* give is the thing the arc actually wants. Go around a
small rectangle and each of the four sides is a short trip, so each is close to
no-change — but adding up four small errors gives an error proportional to the
*perimeter*, and the real answer is proportional to the *area*, which is much
smaller. The four sides partly cancel each other, and a bound that adds them up
can never see that.

So: half a step, and the half that is missing is named rather than papered over.

(Confidence: 93. "Drift proportional to trip length" is exactly
`norm_transport_sub_one_le`, and "perimeter versus area" is exactly the gap
between an additive bound and the expansion. Where it breaks: "how strong the
field is" is standing for a bound on `‖A·g‖`, which is not quite a statement
about the field alone.)

## How this connects to the mass gap

The `O(ST)` cancellation is where the field strength `F_{μν}` comes from — it
is the coefficient of the area in the small-rectangle expansion of the
holonomy, and it is what the Yang–Mills action integrates the square of. Until
that expansion exists, this development has holonomy and it has (elsewhere)
curvature, and no theorem relates them.

The honest scope of this session: it supplies the first-order estimate that the
expansion will need, and it does not supply the expansion. Nothing here bounds
anything by an area.

## What should happen next

1. **Banach-valued FTC for the lift** — `g t = 1 − ∫₀ᵗ A·g`, which is the form
   every second-order estimate goes through.
2. **The `O(ST)` cancellation** on `norm_mul_sub_one_le`'s four factors — the
   step that turns a perimeter bound into an area bound.
3. **A uniform `M`** via Grönwall, so `norm_transport_sub_one_le'` can be
   applied without carrying a bound on the lift as a hypothesis.

## Open questions

- Is there a route to the `O(ST)` statement that avoids the integral form —
  e.g. a direct second-order Taylor argument on the composite, using
  `transport_const_eq_exp` as the leading behaviour?
- `norm_transport_sub_one_le` gives `O(T)` with a constant depending on `‖g‖`.
  In a C*-algebra the lift is unitary, so `‖g t‖ = 1` and the constant is just
  the coefficient bound. Is that worth a separate C*-graded statement, or does
  the hypothesis form already cover every case this arc needs?
- The additive four-factor bound is `O(perimeter)`. Is it *sharp* for some
  connection — i.e. is there a `P` whose holonomy really is only
  `O(S+T)`-close to `1`, or does the area bound always hold and only the proof
  is missing?

## Sorry status changes

None. Four sorry-free declarations added, all `assert_no_sorry` and
`assert_pure_kernel` guarded. One transient `sorry` from a failed tactic was
caught by `assert_pure_kernel` in the same build and repaired before commit.

## Session audit (22 dimensions)

Manual observations:

- Full build clean: 8698 jobs, 0 errors, 10897 declarations, six linters green.
- No new imports.
- **The central honesty move of the session is a refusal**: the `O(ε²)`
  expansion was scoped, judged out of reach for the ingredients on hand, and
  *not attempted with a weaker substitute*. An additive `O(S+T)` bound over the
  four edges was available and is not claimed as the expansion; the docstring
  of `norm_mul_sub_one_le` says why.
- Over-claiming guarded at three places: the section header, the
  `norm_mul_sub_one_le` docstring, and the calibration table, which records the
  expansion as NOT ATTEMPTED rather than omitting it.

## Files modified

```
 PhysProof/Geometry/FiberBundle/UnitaryBundleLift.lean | 75 ++++
```

## Activity log highlights

- `proved norm_transport_sub_one_le` — how far a transport can get in a short time
- `note O-eps-squared-expansion` — what an additive bound cannot see
