# Session 879 — 2026-08-21 (itemise the discounts instead of rolling them in)

## Goal

s878 finished the last missing *ingredient* of the `O(ε²)` expansion and called
the remainder assembly. Starting the assembly immediately exposed why s874's
product lemma cannot do it, and that is this session's result.

## What we proved

**The assembly primitive.** `norm_mul_sub_one_sub_add_le`: with
`x = 1 + X + u` and `y = 1 + Y + v`,

```
x·y − (1 + (X + Y))  =  v + u + X·Y + X·v + u·Y + u·v
```

so `‖x·y − (1 + (X + Y))‖ ≤ ry + rx + mx·my + mx·ry + rx·my + rx·ry` — the two
remainders plus **every pairwise product**. When `X, Y, u, v` are all first
order in the window, every term on the right is second order.

**Why s874's lemma could not do this.** `norm_mul_sub_one_le` bounds the
deviation from `1`, so it charges `‖X‖ + ‖Y‖` — first order — and there is no
place in its conclusion for `X` and `Y` to *appear*, let alone cancel. That is
the whole reason it produces a perimeter bound. The new lemma tracks
`1 + (X + Y)` instead, carrying the first-order terms through the product
rather than absorbing them into its error.

Composed four times over the rectangle's edges, the carried first-order part is
`PlanarConnection.firstOrderTerm`, which s877 bounds by `O(S·T)`; every other
term is a product of two `O(S)`-or-`O(T)` quantities. That is the shape of the
expansion.

## What we advanced but didn't complete

**The full `O(ε²)` expansion**, eighth session. The four-fold composition of
this primitive is the remaining work — and it is now genuinely mechanical: three
applications, the same way `norm_mul4_sub_one_le` (s874) is three applications
of `norm_mul_sub_one_le` (s872).

What it will need that is not yet written: the four edge first-order terms
`X, Y, Z, W` have to be identified with the four integrals appearing in
`firstOrderTerm`, including the two sign flips from s878's `star` lemma, and
the reassociation `X + Y + Z + W` has to be matched against `firstOrderTerm`'s
`(∫₀ˢ …) − (∫₀ᵀ …)` shape. Bookkeeping, and the kind that hides a sign error.

## What worked / what didn't

- **Starting the assembly and letting it fail** — the four-fold `norm_mul4_sub_one_le` telescope gives `O(S+T)` no matter how sharp the edge bounds are, and seeing *that* is what made the shape of the missing lemma obvious. The failure was more informative than more planning would have been.
- **`noncomm_ring` for the expansion identity** — `(1+X+u)(1+Y+v) − (1 + (X+Y)) = v + u + XY + Xv + uY + uv` is exactly the kind of identity `ring` cannot do here (s872's lesson) and `noncomm_ring` does in one call.
- **`gcongr` with a `first | … | …` alternation for the six terms** — each of the six summands is bounded by a different one of six hypotheses, and listing them as alternatives let one tactic block discharge all of them.
- **First attempt, no build cycle.** The design took the session; the proof did not.

## Proof patterns discovered

- **A bound's *reference point* determines what it can see** — `‖x·y − 1‖` cannot express cancellation between first-order terms because they do not appear in it. `‖x·y − (1 + (X+Y))‖` can. Same product, same factors, different question.
- **When a composition lemma gives the wrong order, check whether it is throwing away the terms that cancel** — s874's lemma is not weak, it is *asking about the wrong thing*, and no sharpening of its hypotheses would have fixed it.
- **Let the assembly fail before designing the primitive** — the shape of `norm_mul_sub_one_sub_add_le` was read off a failed telescope rather than derived in advance.

## Difficulty calibration

- `norm_mul_sub_one_sub_add_le`: rated MEDIUM, actual MEDIUM — first attempt, but the six-term `calc` and the `gcongr` alternation took real writing; the design decision (track `1 + (X+Y)`, not `1`) was the session.
- the `noncomm_ring` expansion: rated EASY, actual TRIVIAL — one call.
- realising s874's lemma was the wrong tool: rated TRIVIAL, actual MEDIUM — I spent the first part of the session trying to sharpen the edge bounds inside a telescope that could not have worked at any sharpness.
- **The full `O(ε²)` expansion: rated HARD, still NOT ATTEMPTED** (eighth session) — remaining work is a four-fold composition plus sign bookkeeping.
- the `gcongr` alternation over six summands: rated MEDIUM, actual EASY — `first | … | …` let one block discharge all six without naming which hypothesis goes where.

Sixteenth session. The pattern from s877 repeats exactly: the *proof* was
routine and the *statement* was the work, and again there is no column for that
in the calibration table.

## Literature

- **Dyson (1949), *Phys. Rev.* 75, 486** — the series whose truncation this composes; the pairwise-product terms are its second-order kernel.
- **Magnus (1954)** — the exponential resummation; `X·Y` and `Y·X` appearing separately here is where the commutator will come from.
- **Kobayashi & Nomizu I, §II.5** — the rectangle-commutator identity; the four-fold composition of this primitive is its analytic proof.

## Formalization insights

**`noncomm_ring` is the `ring` of a noncommutative algebra, and this file needs
it constantly.** Second time in eight sessions (s872 was the first) that a
true-in-any-ring linear identity failed to `ring` and yielded to
`noncomm_ring`/`abel`. Worth reaching for first in `UnitaryBundleLift`.

**`gcongr` plus `first | … | …` discharges a many-term `calc` step.** Six
summands, six different hypotheses, one tactic block — the alternation lets
`gcongr` try each hypothesis against each goal without naming which goes where.

## In plain language

Add up four bills and you pay the total. Itemise the discounts first, and you
might notice that two of them cancel.

The previous version of this lemma rolled everything into one number: how far
the product is from "no change". That number cannot show a cancellation,
because the things that cancel were added into it before anyone looked.

This version keeps them separate. It says: the product is `no change`, plus the
sum of the four individual effects, plus a leftover — and it bounds the
leftover. The four individual effects are then free to cancel each other, which
is exactly what they do (two sessions ago), and the leftover turns out to be
small in a stronger sense than any of them.

(Confidence: 94. "Itemise instead of rolling in" is precisely the difference
between `‖x·y − 1‖` and `‖x·y − (1 + (X+Y))‖`. Where it breaks: bills commute
and these do not, which is why the leftover contains `X·Y` and not `2·X·Y` or
nothing.)

## How this connects to the mass gap

`X·Y` and `Y·X` appear as separate terms in the expansion, and their
*difference* is the commutator — which is the non-abelian half of the field
strength `F`, the half that makes Yang–Mills hard and Maxwell easy. This lemma
is where those two products first appear as distinct objects in this
development.

Scope: the lemma produces them; nothing here identifies their difference as
curvature, and the four-fold composition that would is not written.

## What should happen next

1. **Compose it four times** and identify the carried first-order part with
   `PlanarConnection.firstOrderTerm` — the assembly, with the two `star` sign
   flips from s878 and one reassociation.
2. **Combine with `norm_firstOrderTerm_le`** to get
   `‖rectangleHolonomy − 1‖ = O(S·T) + O(S²) + O(T²)`, which for a square of
   side `ε` is the `O(ε²)` headline.
3. **Extract the commutator** from the `X·Y` terms — the step that produces `F`.

## Open questions

- The bound has six terms and only `ry + rx` are not products. For a square of
  side `ε` with all four quantities `O(ε)`, that is `O(ε²)` overall — but the
  two remainder terms `rx, ry` are themselves `O(ε²)` from s876, so the bound is
  uniformly second order. Is that visible without instantiating, or does the
  statement need an explicit "all inputs first order" hypothesis to say so?
- Should there be a four-factor version (`norm_mul4_sub_one_sub_add_le`) by
  analogy with s874, or is the composition better done at the use site where the
  four `X`s are concrete?
- `X·Y` and `u·v` are both in the bound and both second order, but only `X·Y`
  survives into the *expansion* — `u·v` is `O(ε⁴)`. Is there value in a sharper
  version that separates orders, or is the uniform second-order bound all the
  `O(ε²)` statement needs?

## Sorry status changes

None. One sorry-free declaration added, `assert_no_sorry` and
`assert_pure_kernel` guarded.

## Session audit (22 dimensions)

Manual observations:

- Full build clean: 8698 jobs, 0 errors, 10908 declarations, six linters green.
- No new imports.
- Over-claiming guarded: the docstring contrasts this lemma with
  `norm_mul_sub_one_le` explicitly and says *why* the older one gives a
  perimeter bound, so a reader cannot conclude the older one was simply weak.
- The remaining work is described as bookkeeping "of the kind that hides a sign
  error" rather than as trivial.

## Files modified

```
 PhysProof/Geometry/FiberBundle/UnitaryBundleLift.lean | 60 ++
```

## Activity log highlights

- `proved norm_mul_sub_one_sub_add_le` — a bound's reference point determines what it can see
