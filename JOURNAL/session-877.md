# Session 877 — 2026-08-21 (opposite fences are nearly the same fence)

## Goal

Five sessions — s872 through s876 — have recorded the `O(ε²)` expansion as NOT
ATTEMPTED, and since s875 the reason has been a single named step: the four
edges of a rectangle each contribute a first-order term, and those terms must
**cancel against one another** to leave `O(area)` rather than `O(perimeter)`.

s875 called it "Stokes in disguise" and "the first thing in this arc that is in
neither Mathlib nor this repository". This session does it.

## What we proved

**The first-order term collapses into two transverse differences.**
`PlanarConnection.firstOrderTerm`:

```
∫₀ˢ (A₁(σ,T) − A₁(σ,0)) dσ  −  ∫₀ᵀ (A₂(S,τ) − A₂(0,τ)) dτ
```

This is the signed sum of the four edge integrals. It has that shape because
the two **return** edges contribute the `star` of their forward transports, and
`star (1 − X) = 1 + X` for anti-Hermitian `X` — so bottom pairs with top, left
pairs with right, and each pair is *the same component at two values of the
transverse coordinate*.

**The cancellation.** `norm_firstOrderTerm_le`: with `L` a Lipschitz constant
for each component in its transverse variable,

```
‖firstOrderTerm S T‖ ≤ L·T·S + L·S·T
```

Proportional to `S·T` — the **area** — where s874's perimeter bound gives only
`O(S + T)`.

Two things about the hypotheses are worth stating, because both were open
questions in s876:

* **No differentiability.** Transverse *Lipschitz* continuity suffices. The
  classical statement invokes `∂₂A₁ − ∂₁A₂`; the estimate does not need the
  derivatives to exist, only the differences to be controlled.
* **No integrability hypothesis.**
  `intervalIntegral.norm_integral_le_of_norm_le_const` (versus `transport_integral_form`, which needed `ContinuousOn.intervalIntegrable`) bounds the integral
  whether or not it converges (a non-integrable interval integral is `0` in
  Mathlib), so the estimate is unconditional in that respect.

**And the constant connection has no first-order term at all.**
`constPlanar_firstOrderTerm`: both transverse differences vanish identically,
so `firstOrderTerm = 0`. Which means s865's computed `−1` over the quaternions
— the arc's one non-identity holonomy, the `SU(2)` spinor sign — comes
**entirely from the second-order term**. The first-order part, which s874's
perimeter bound spends all its effort on, is exactly zero there.

## What we advanced but didn't complete

**The full `O(ε²)` expansion.** What landed is a bound on the first-order
*term*, not on the holonomy. Assembling it — expanding the four edge transports
with s876's `O(T²)` remainders, multiplying out, and collecting — is the
remaining work, and the s877 docstring says plainly that it is **bookkeeping
rather than idea**.

That is a different kind of open than the last five sessions. The idea is in.

## What worked / what didn't

- **Following the `star` through the first-order expansion** — the whole cancellation is visible once you notice `star (1 − X) = 1 + X` for anti-Hermitian `X` (the same fact `star_exp_of_skew` uses), which turns two of the four signs and pairs `P.bottom` with `P.top T` and `P.left` with `P.right S`. Everything after that is two `intervalIntegral.norm_integral_le_of_norm_le_const` calls and a `norm_sub_le`.
- **Isolating the first-order term as its own definition** — `firstOrderTerm` makes the estimate statable without dragging the four lifts and their hypotheses along, and makes `constPlanar_firstOrderTerm` a one-line `simp`.
- **Answering s876's open question in the affirmative** — it asked whether the cancellation needs differentiability of `P.A₁`/`P.A₂` or only uniform continuity; the answer is *transverse Lipschitz* (`hL₁`, `hL₂`), which is between the two and is what `norm_firstOrderTerm_le` actually consumes.
- **First attempt, no build cycle.** The proof is four lines per integral; the session's work was entirely in seeing the pairing.

## Proof patterns discovered

- **Look for the pairing before bounding the pieces** (`firstOrderTerm`'s shape, not `norm_firstOrderTerm_le`'s proof) — s874 bounded four edge errors and got the perimeter; the same four quantities, paired by the `star`, give the area. Nothing about the individual bounds changed.
- **A definition can be the discovery** — writing `PlanarConnection.firstOrderTerm` as a difference of two transverse differences *is* the cancellation; the theorem after it is routine.
- **Check the hypothesis you actually consume, not the one the textbook states** — the classical account differentiates; the proof needs only Lipschitz differences, and stating the weaker hypothesis is both more general and more honest about what is going on.
- **The degenerate instance is the sharpest confirmation** — `PlanarConnection.constPlanar_firstOrderTerm = 0` says the arc's one interesting computed holonomy has *no* first-order content, which is stronger evidence that the first order is the wrong place to look than any bound could be.

## Difficulty calibration

- `firstOrderTerm` (the definition): rated EASY, actual MEDIUM — the *shape* was the session; getting the four signs right required tracking `star` through the expansion by hand before writing anything.
- `norm_firstOrderTerm_le`: rated HARD, actual EASY — first attempt, two `norm_integral_le_of_norm_le_const` calls and a `norm_sub_le`. The difficulty was entirely upstream of the proof.
- `constPlanar_firstOrderTerm`: rated TRIVIAL, actual TRIVIAL — one `simp`.
- **The full `O(ε²)` expansion: rated HARD, still NOT ATTEMPTED** (sixth session) — but for the first time the remaining work is assembly, not idea.
- the transverse-Lipschitz hypothesis: rated MEDIUM, actual TRIVIAL — predicted a fight over `C¹` versus uniform continuity; the proof simply consumed `‖A₁ σ t − A₁ σ t'‖ ≤ L·|t − t'|` and asked for nothing else.

Fourteenth session, and the calibration lesson is the reverse of the usual one:
I rated the theorem HARD and it was EASY, because the hard part was **finding
the right statement**, and difficulty ratings attach to proofs. The five
sessions of "NOT ATTEMPTED" were not five sessions of failing to prove
something; they were five sessions of not yet knowing what to prove.

## Literature

- **Stokes / Green** — the first-order term is a discrete Green's theorem: a line integral around a boundary equal to something of area order. The Lipschitz hypothesis is what replaces the usual `C¹` assumption.
- **Kobayashi & Nomizu I, §II.5** — the rectangle-commutator identity; this is its analytic first half.
- **Wilson (1974), *Phys. Rev. D* 10, 2445** — the plaquette's `1 − a²F + O(a³)`; `constPlanar_firstOrderTerm = 0` is the statement that a constant lattice configuration has no `a¹` term, which is why the action starts at `a²`.
- **Magnus (1954)** — the second-order term this leaves behind is the commutator; not proved here.

## Formalization insights

**`intervalIntegral.norm_integral_le_of_norm_le_const` needs no integrability.**
Mathlib defines a non-integrable interval integral as `0`, so a pointwise bound
on `Ι a b` bounds the integral unconditionally. This removed a hypothesis I had
budgeted for and is worth remembering: *bounds* on interval integrals are
cheaper than *identities* about them.

**The `star` is where the sign structure lives.** Three sessions (s867, s868, s871) used
`star_exp_of_skew` to turn a return edge into a positive exponential; here the
same fact at the level of the integral form turns `1 − ∫A` into `1 + ∫A` and
creates the pairing. The orientation convention pinned by `rectangleHolonomy_width_zero` (s869) and
`rectangleHolonomy_reverse` (s870) is what makes this come out as a *difference*
rather than a sum.

## In plain language

Four fences around a field. Price each one by its length and you pay for the
perimeter — that was five sessions ago, and it is the honest answer if the four
fences are unrelated.

They are not unrelated. Opposite fences run along the same field, a short
distance apart, and if the ground changes gently then opposite fences are
*nearly the same fence*. Subtract them and what is left is proportional to how
far apart they are — which is the other side length. Do that on both pairs and
the total is proportional to the **area**, not the perimeter.

That is the whole thing, and it is why walking around a small loop in a twisted
field brings you back changed by an amount that shrinks like the area enclosed
rather than the distance walked. Everything in this arc for six sessions has
been waiting on that sentence being true in Lean.

The confirmation that it is the right sentence: for a field that does not change
at all from place to place, this quantity is exactly zero — and yet such a field
*can* still twist you (the quaternion example, six sessions back, comes home
reversed). So the effect was never in this part. It is in what is left over, and
what is left over is the commutator.

(Confidence: 93. "Opposite fences are nearly the same fence" is exactly the
transverse-difference structure, and "proportional to the area" is exactly the
bound. Where it breaks: this bounds the *first-order term*, not the holonomy —
the fences metaphor makes it sound like the whole price, and the second-order
part is not covered by it.)

## How this connects to the mass gap

The lattice Yang–Mills action is built from plaquettes, and its leading term is
`a²F` — second order in the lattice spacing. That the `a¹` term vanishes is not
an accident of the discretisation: it is exactly this cancellation, and it is
why there is an action at all rather than a divergence — `constPlanar_firstOrderTerm` is that vanishing, for a constant configuration.

What this session establishes is that PhysProof can now state and prove the
cancellation for a continuum planar connection, under a hypothesis (transverse
Lipschitz) weaker than the usual `C¹`. What it does not establish is the
expansion itself, or any `F`, or any bound on the holonomy — those need the
assembly step.

Concretely for the charter: this is Layer 7 content that had no in-house
antecedent, and it is now in-house.

## What should happen next

1. **Assemble the expansion.** Expand each of the four edge transports via
   `transport_integral_form`, bound each remainder with
   `norm_transport_sub_first_order_le`, multiply out with
   `norm_mul4_sub_one_le`'s telescoping, and collect the first-order parts into
   `firstOrderTerm`. Bookkeeping, and it needs `‖star x‖ = ‖x‖`.
2. **Identify the second-order term** as the commutator — the step that
   actually produces `F` and connects to `rectHolonomy_eq_one_of_commute`.
3. **The `NormedStarGroup` question** — the assembly needs `‖star x‖ = ‖x‖`,
   which this file does not carry; either add it as a hypothesis or add the
   class to the section.

## Open questions

- `norm_firstOrderTerm_le`'s bound is `L·T·S + L·S·T = 2·L·S·T`. Is the factor `2` removable, or is it
  genuine (two independent transverse differences)?
- `firstOrderTerm` is defined from the *fields*, not from the *lifts*. The
  assembly step has to show it really is the first-order part of the four-lift
  product — is that a definitional unfolding once the expansions are in hand, or
  is there a sign to be careful about?
- Transverse Lipschitz is weaker than `C¹` and stronger than uniform
  continuity. Is it *necessary*? A connection uniformly but not Lipschitz
  continuous in the transverse variable would have a first-order term that is
  `o(S) + o(T)` but perhaps not `O(S·T)` — is there such a counterexample?

## Sorry status changes

None. Three sorry-free declarations added, all `assert_no_sorry` and
`assert_pure_kernel` guarded.

## Session audit (22 dimensions)

Manual observations:

- Full build clean: 8698 jobs, 0 errors, 10905 declarations, six linters green.
- No new imports.
- Over-claiming guarded in the section header and the theorem docstring: this
  bounds the first-order **term**, not the holonomy, and the assembly is named
  as the remaining step.
- The non-degeneracy check runs the other way from usual:
  `constPlanar_firstOrderTerm = 0` shows the quantity bounded here is *zero* in
  the arc's one interesting computed case, which is evidence the bound is about
  the right thing rather than evidence it is non-vacuous.

## Files modified

```
 PhysProof/Geometry/FiberBundle/UnitaryBundleLift.lean | 78 ++
```

## Activity log highlights

- `proved PlanarConnection.norm_firstOrderTerm_le` — the four-edge cancellation; O(area), not O(perimeter)
- `discovery PlanarConnection.constPlanar_firstOrderTerm` — the famous answer was never in the part everyone bounds first
