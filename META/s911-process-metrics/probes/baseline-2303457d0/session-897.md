# Session 897 — 2026-08-31

## Goal

Iteration 2 of the loop. Session 896 landed `road-002 U6a` — the `−ε²·F`
identification for the *constant* family — and split `U6` so that the general
C1 case became a named open unit (`U6b-general-c1`) instead of a road that
reported COMPLETE with its target claim unproved. The obvious continuation
was the route the road always named and U6a turned out not to need: expand
each edge to second order by hand and compose.

**Outcome: three more units landed, and the general case is now analysis
only.** `road-002` stands at 10/11. Every remaining step of `U6b-general-c1`
is instantiating already-proved identities at the four
`PlanarConnectionC1` edges and bounding four transverse differences — there
is no algebra left to find.

Declined the ranked #1 (`horizontalLift_unique`) for the eleventh time, and
for the first time with an artifact rather than a warrant: s896's
`lift_uniqueness_underdetermined` proves no proof can route through the
exposed interface.

## What we proved

**`SecondOrderProduct.lean` (U6b-ii) — the `prodErr` tower one order deeper,
6 declarations.**

s880's `norm_mul_sub_one_sub_add_le` compares `x·y` against `1 + (X + Y)`
and absorbs everything else into `prodErr`. A norm budget cannot tell `X·Y`
from `Y·X`, which is exactly why the first-order tower is blind to a
commutator. The new step compares against

```
1 + (X + Y) + (Q + R + X·Y)
```

keeping each factor's own second-order term `Q` and the **ordered** cross
term in the statement. Three nestings give `norm_mul4_sub_second_order_le`,
whose model's second-order part is `ΣQᵢ + Σᵢ<ⱼ XᵢXⱼ` — the ordered pairs sum.

The grade claim is a theorem rather than an adjective. Both budgets are
evaluated at one substitution `(r, m, q) = (ε³, ε, ε²)`:
`prodErr2_cubic_floor` has lowest term `ε³`; `prodErr_quadratic_floor`
carries an `ε²`, and that term *is* the blindness.

`model_agrees_with_expansion` proves the four-factor model's second-order
part equals s888 U3's exact expansion at `Q = 0`. **This is the first
consumption of U3 in the tree**, six sessions after it landed — and it
closes the loop the s896 import audit opened, where U6a declared a
dependency on U3 and used nothing from it.

**`SecondOrderTransport.lean` extensions (U6b-iii) — the reversed edge, and
where the commutator comes from, 5 declarations.**

s878 established that a return edge flips the first-order sign:
`star (1 − ∫A) = 1 + ∫A` for anti-Hermitian `A`. At second order `star` does
something else, and it is the mechanism the whole identification runs on:
**it reverses the order of the Dyson term.**

```
star_dysonSecond      : star (dysonSecond A T) = dysonSecondRev A T
dysonSecond_sub_rev   : dysonSecond A T − dysonSecondRev A T
                          = ∫₀ᵀ ⁅A t, ∫₀ᵗ A u du⁆ dt
```

That is the only place a bracket can enter this tower, because every other
term in it is a norm. `norm_star_transport_sub_second_order_le` carries the
return edge at the same bound as the forward one (`star` is an isometry).

The degenerate check says the right thing rather than a convenient thing:
`dysonSecond_eq_rev_const` proves that for a **constant** coefficient the
bracket vanishes identically. One edge with itself contributes no
commutator; the field strength's `[A₁, A₂]` comes from two *different*
components. A check that had come out the other way would have meant the
statement was wrong.

**`SecondOrderTransport.lean` extensions (U6b-iv) — the cancellation, as
exact identities, 3 declarations.**

```
dysonSecond_add_rev : dysonSecond A T + dysonSecondRev A T = (∫₀ᵀ A)²
```

Not an estimate. The non-commutative product rule keeps **both** orders —
`d/dt (∫₀ᵗ A)² = A(t)·P(t) + P(t)·A(t)` — so integrating it gives exactly
the square of the primitive. A rectangle traverses each coefficient family
once forwards and once backwards, so its four second-order edge terms sum to
`(∫A₁)² + (∫A₂)²` on the nose.

```
crossSum_decomp : L·U + L·R + L·B + U·R + U·B + R·B
  = ⁅R,B⁆ − R² − B² + ⁅U+B, R⁆ + (L+R)(U+B) + (L+R)R + (U+B)B
```

where `L + R` and `U + B` are **transverse differences** — the quantities
s877 bounds by `O(S·T)` rather than by a side length — so the last four
terms are third order.

`secondOrder_model_collapses` puts them together: the two squares cancel
exactly, and what survives is `⁅R,B⁆`. With `R ≈ −T•A₂` and `B ≈ −S•A₁`
that is `S·T·⁅A₂,A₁⁆ = −S·T·⁅A₁,A₂⁆` — the commutator half of the field
strength, arriving by an exact cancellation rather than an estimate.

## What we advanced but didn't complete

**`U6b-general-c1` — the last unit — is analysis only now.** What remains:
instantiate `norm_mul4_sub_second_order_le` at the four `PlanarConnectionC1`
edges (forward for `gr`, `gb`; reversed for `star (gt)`, `star (gl)`), feed
the four edge expansions from `norm_transport_sub_second_order_le` /
`norm_star_transport_sub_second_order_le`, apply
`secondOrder_model_collapses`, and bound the four transverse-difference
terms — with U4's `firstOrderTerm_extraction` supplying the derivative half
of `F`. Every algebraic step is now a landed theorem; the remaining work is
ε-δ bookkeeping over four integrals.

**The witness census's wrapper rule is reported and unfixed.** From s896:
`Setoid S`, `Set S` and `S → S` all count as witnesses of `S`. A fix is small
but moves the census numbers, and a new number's first run measures the
detector — so it needs a planted mutation in the fixture per the s861
standard, not just a green self-test. Not attempted here; it would have been
a fourth thread in a two-thread session.

## What worked / what didn't

- **Worked — writing the ring identity down and letting `noncomm_ring`
  arbitrate.** I expanded `crossSum_decomp` by hand first and mis-collected
  it: I got `2·U·R` where the truth is `U·R`. The identity as finally stated
  compiled first try. Every cancellation claim in this arc that was written
  as prose has needed correcting; this one could not, because the checker had
  to accept it before it could be said.
- **Worked — looking for the exact form before the estimate.** The obvious
  move for `dysonSecond + dysonSecondRev` is to bound each and add. The
  product rule gives them exactly, and the exactness is what makes the
  four-edge cancellation a cancellation rather than a near-cancellation with
  a residue nobody can name.
- **Worked — pricing the grade claim instead of asserting it.** "One order
  deeper" is the kind of sentence nothing checks, and s896 caught three of
  mine. Evaluating both budgets at one substitution turned it into two
  `ring` calls.
- **Didn't work at first — `gcongr`'s goal order.** The ten-term bound's
  side goals came back in an order I guessed wrong, twice. The fix is the
  idiom the s880 lemma next door already uses: `gcongr <;> first | exact … |
  exact …`, which is order-independent. Reading the neighbouring proof would
  have been faster than guessing.
- **Didn't work — `noncomm_ring` on a goal with no multiplication.** The
  four-factor model equality is pure addition; `noncomm_ring` reports "simp
  lemmas don't apply, try `abel`" and is right. Twice this session.

## Proof patterns discovered

- **`the-product-rule-keeps-both-orders`** — REUSABLE, and it is the reason a
  forward/reverse edge pair cancels *exactly*. In a non-commutative algebra
  `d/dt (P t)² = P'·P + P·P'`, and those two summands are the forward and
  reversed Dyson integrands. So any quantity of the form "traverse once each
  way" has an exact second-order sum, and the difference is an integral of
  commutators. Look for this whenever a construction pairs a path with its
  reverse.
- **`price-the-grade-claim-at-one-substitution`** — REUSABLE as a way to make
  "this bound is one order tighter" checkable. Evaluate both budgets at a
  single symbolic scaling and let `ring` produce the polynomials; the claim
  becomes visible as a lowest-degree term rather than an adjective. Two lines
  each and it cannot rot.
- **`read-the-neighbouring-proof-for-the-idiom`** — the s880 lemma one
  screen away already solved the `gcongr`-order problem with
  `first | exact … | …`. I guessed the order twice before looking. The
  in-house-before-Mathlib rule has a smaller sibling: in-house-before-guessing.

## Difficulty calibration

- `norm_mul_sub_second_order_le`: rated hard, actually medium — one
  `noncomm_ring` expansion and ten norm bounds; the only friction was `gcongr`'s goal order
- `norm_mul4_sub_second_order_le`: rated hard, actually easy-but-long — three nested applications, and the model rewrite is `noncomm_ring` on the nose
- `dysonSecond_add_rev`: rated medium, actually easy — the product rule is one `HasDerivAt.mul` and Mathlib's FTC-right does the rest
- `crossSum_decomp`: rated trivial, actually a statement-finding — the algebra is `noncomm_ring`, and my hand expansion of it was wrong
- `U6b-general-c1`: rated multi-session, still multi-session — but it is now analysis with no algebra left to find, which is a different kind of multi-session

## Literature

- **Dyson / Peano–Baker series** — the second term of the time-ordered
  exponential is the ordered double integral `∫₀ᵀ A(t)∫₀ᵗ A(u) du dt`, and
  the ordering is the content: the unordered `½(∫A)²` is a different object
  for non-commuting `A`. `dysonSecond_add_rev` is the precise sense in which
  the two orderings *together* recover the unordered square.
  [nLab, Dyson formula](https://ncatlab.org/nlab/show/Dyson+formula)
- **Magnus expansion** — the log of the time-ordered exponential, whose
  second term is `−½∫₀ᵀ∫₀ᵗ ⁅A(t), A(u)⁆ du dt`. `dysonSecond_sub_rev` is that
  commutator integral appearing directly in the Dyson difference rather than
  through the Magnus logarithm, which is the form this tower can carry.
  [Magnus expansion formalism](https://www.emergentmind.com/topics/magnus-expansion-formalism)
- **Non-abelian Stokes theorem** — the surface-ordered Wilson loop. The
  four-edge cancellation proved here is the leading term of that expansion
  at the grade the tree supports: the squares cancel, the commutator is the
  flux.
  [nLab](https://ncatlab.org/nlab/show/nonabelian+Stokes+theorem) ·
  [Broda, math-ph/0012035](https://arxiv.org/pdf/math-ph/0012035)
- **Kobayashi & Nomizu, Vol. I**, Ch. II — parallel transport around a small
  loop and the curvature 2-form.
  [doi:10.1002/9781118165584](https://doi.org/10.1002/9781118165584)

## Formalization insights

**Lean forced precision on: how many orders a norm can hide.** The whole
reason this arc needed three new modules rather than a lemma is that `prodErr`
was *correct* and *one order too coarse*. Nothing in the build could have said
so — the bound is true — and the only way to make the coarseness visible was
to evaluate both budgets at the same scaling and compare lowest-degree terms.
An error budget's grade is a checkable property of the budget, and nobody had
checked it.

**Surprising: `star` is where the non-commutativity enters, not the product.**
I expected the commutator to come from the four-factor expansion's cross
terms — and it does, at `⁅R,B⁆`. But the *edges'* own contribution needed
`star` to reverse the Dyson order, and without that the four second-order
terms would not have summed to a square and would not have cancelled. A
sign-flip lemma at first order turns out to be an order-reversal lemma at
second order, and the second fact is the load-bearing one.

**A ring identity is a better carrier of a cancellation than a paragraph.**
`secondOrder_model_collapses` says in one line what three sessions of
journals have been describing in prose, and unlike the prose it could not
have been written wrong.

## In plain language

Walk around a rectangle and come back. Two of the four sides you walk in the
"forward" direction and two in reverse — and the reverse ones do not simply
undo the forward ones, because the order in which things happen matters here
the way it matters when you turn a key and then push a door rather than the
other way round.

The main result is that the parts which *do* undo each other undo each other
**exactly**, not approximately. Going one way and then back contributes
precisely the square of the total, by the same rule that says the derivative
of `x²` is `x·x' + x'·x` — which in this setting is two different things
added, not doubled. So when four sides are added up, two exact squares appear
and two exact squares are subtracted, and they vanish. What is left is the
one thing that is *not* symmetric under reversal: the failure of two turns to
commute. That failure is the field strength, and it is the whole content of
"a small loop in a field twists things by the area times the field".

Analogy confidence: 79/100

Breaks down where: the metaphor makes the reversal sound like retracing your
steps, but the return edges are along *different* sides of the rectangle,
with different field values. That difference is exactly the transverse
difference the leftover terms carry, and the picture hides it.

## How this connects to the mass gap

Same two roads as yesterday, one step further along. The commutator that
`dysonSecond_sub_rev` exhibits and `secondOrder_model_collapses` isolates is
the `[A₁, A₂]` of the field strength — so the plaquette statement proved for
constant connections in s896 now has its general-connection machinery in
place, and the plaquette is what road-003's Wilson–Gibbs measure integrates.

The Dyson brick and the second-order product step also serve the subdivision
multiplicativity arc (Next Priority #3), which is the other named consumer
this road has.

## What should happen next

1. **`U6b-general-c1` — the assembly.** Instantiate the four edges, apply
   `secondOrder_model_collapses`, bound the four transverse-difference terms,
   and feed U4's `firstOrderTerm_extraction` for the derivative half. No
   algebra left to find; ε-δ bookkeeping over four integrals. Split it if it
   resists: the natural seam is *bound the four leftover terms* versus
   *assemble the model*.
2. **The witness census's wrapper rule** (carried from s896). Needs a planted
   mutation in the fixture, not just a self-test.
3. **`road-001 U3a`** — still the named answer to the trust-factor floor,
   still unpicked, three sessions running.
4. **Do not attempt `horizontalLift_unique`.** Eleven declines; the twelfth
   should also be a decline, and now it has a theorem behind it.

## Open questions

- Does `crossSum_decomp` have a form that makes the *third*-order terms
  visible too? The four leftovers all carry a transverse difference, but they
  are not obviously the terms a third-order identification would need, and
  the next order up is where the subdivision arc will have to look.
- `dysonSecond_add_rev` is exact for a single edge. Is there an exact
  statement for the *pair* of opposite edges of a rectangle — where the two
  coefficients differ by a transverse difference rather than being equal? If
  so the remaining analysis shrinks again.

## Sorry status changes

No change: 7 open, 657 headline done, 26 permanent, 3 vacuous. Construction-
shaped work; three road salvage units banked (`U6b-ii`, `U6b-iii`, `U6b-iv`),
which is what `prop-2026-08-26-001` D2 authorised for the size floor.

## Session audit (22 dimensions)

Build clean throughout — 8727 jobs, 0 errors, all linting checks passed on
both commits. All 14 new declarations carry `assert_no_sorry` and
`assert_pure_kernel`; none needed narrowing this time, because nothing here
touches a `ConnectionForm` and therefore nothing carries the
`LieAlgValued1FormIsSmooth` placeholder. `road.py validate` green after each
ingredient insertion.

## Files modified

```
 PhysProof.lean                                    |   1 +
 Geometry/FiberBundle/SecondOrderProduct.lean      | 272 ++++++++++
 Geometry/FiberBundle/SecondOrderTransport.lean    | 215 ++++++++
 3 files changed, 488 insertions(+)
```

Plus `.roads.json` (three ingredients added, 10/11).

## Activity log highlights

- `proved norm_mul4_sub_second_order_le` — the prodErr tower one order deeper.
- `pattern prodErr2_cubic_floor` — the grade claim priced at one substitution
  instead of asserted.
- `connection mul4_one_add_expand` — U3 consumed, six sessions after landing.
- `discovery dysonSecond_sub_rev` — the commutator has a source, and it is
  `star`.
- `discovery dysonSecond_add_rev` — the cancellation is exact, by the
  product rule.
- `pattern secondOrder_model_collapses` — my hand expansion was wrong;
  `noncomm_ring` settled it.
