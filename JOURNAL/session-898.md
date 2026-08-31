# Session 898 — 2026-08-31

## Goal

Iteration 3. Close the remaining gaps between `road-002 U6b`'s landed
identities and the general C1 assembly, so that the last unit is chaining
rather than discovery.

**Outcome: both remaining gaps closed. `road-002` stands at 12/13.** Every
coefficient in `F = ∂₁A₂ − ∂₂A₁ + ⁅A₁,A₂⁆` is now pinned by a theorem, and
every estimate the assembly consumes exists. What is left is one long
chaining proof with no unknown step in it — a different kind of hard from
what the road recorded eight sessions ago.

Declined the ranked #1 for the twelfth time, citing s896's
`lift_uniqueness_underdetermined` rather than a warrant.

## What we proved

**`SecondOrderTransport.lean` extensions (U6b-v) — the opposite-edge
pairing, 3 declarations.**

`dysonSecond_add_rev` (s897) pairs an edge with *itself* traversed backwards
and is exact. A rectangle does something else: it pairs the bottom edge with
the top, whose coefficients are `A₁(·,0)` and `A₁(·,T)` — the same component
at two values of the transverse coordinate, not the same function. The gap
between the exact pairing and the one a rectangle actually has is therefore
how far the Dyson term moves when its coefficient moves:

```
norm_primitive_sub_le    : ‖∫₀ᵗ A − ∫₀ᵗ A'‖ ≤ D·t
norm_dysonSecond_sub_le  : ‖D(A,T) − D(A',T)‖ ≤ (C + C')·D·T²
norm_dysonPair_sub_sq_le : ‖D_rev(A,T) + D(A',T) − (∫₀ᵀA)²‖ ≤ (C + C')·D·T²
```

by splitting `A·P − A'·P' = (A − A')·P + A'·(P − P')`. On a rectangle the
coefficient gap `D` **is** a transverse difference — `O(S)` or `O(T)` under a
Lipschitz connection — so the whole discrepancy is third order and lands in
the remainder rather than the model.

**`BracketExtraction.lean` (U6b-vi) — the commutator half of `F`, extracted
at the corner, 4 declarations.**

U4 (s888) pinned the *derivative* half: `firstOrderTerm` has leading
coefficient `(∂₂A₁ − ∂₁A₂)(0,0)` in the area. This pins the other half:

```
‖⁅∫₀ᵀ A₂(S,·), ∫₀ˢ A₁(·,0)⁆ − (S·T)•⁅A₂(0,0), A₁(0,0)⁆‖ ≤ ε·(S·T)
```

for all `0 ≤ S,T ≤ δ(ε)`, in the *identical* ε-δ box form U4 uses, so the two
compose. `F = ∂₁A₂ − ∂₂A₁ + ⁅A₁,A₂⁆` now has no term that is a conjecture.

## What we advanced but didn't complete

**`U6b-general-c1` — the assembly — is the last unit and was not attempted
this iteration.** It is now chaining: instantiate the four edge expansions
(`norm_transport_sub_second_order_le` forward for `gr`, `gb`;
`norm_star_transport_sub_second_order_le` for the two reversed edges), feed
them to `norm_mul4_sub_second_order_le`, identify the first-order sum with
`firstOrderTerm` via `edge_firstOrder_sum`, collapse the second-order part
with `secondOrder_model_collapses` + `norm_dysonPair_sub_sq_le` twice, and
identify the two coefficients with `firstOrderTerm_extraction` and
`bracket_extraction`. Roughly 250 lines of bookkeeping with no unknown step.

**Deliberately not attempted rather than half-attempted.** The loop banks per
iteration, and a half-finished assembly banks nothing. Three units landed
cleanly instead.

## What worked / what didn't

- **Worked — asking what the *rectangle* pairs, not what the algebra pairs.**
  `dysonSecond_add_rev` is a beautiful exact identity about one edge and its
  reverse, and it is the wrong shape for a rectangle, which pairs *opposite*
  edges. Noticing that mismatch is what produced U6b-v; without it the
  assembly would have hit an unprovable step three hundred lines in.
- **Worked — a term proof where three rewrites failed.**
  `rw [intervalIntegral.integral_sub …]` would not fire on a goal whose two
  sides are definitionally the integrals in question — three variations
  failed, including the reversed direction and a trailing `rfl`. The same
  lemma supplied as a **term** with `.symm` typechecked immediately, because
  term elaboration unfolds `dysonSecond` by delta where `rw`'s syntactic
  matcher will not. This is `COERCION-DISPLAY-PATTERNS`' meta-pattern one
  level out.
- **Worked — hoisting the two component bounds before using them.** The
  first draft inlined `rw [hb, ← coe_nnnorm, NNReal.coe_le_coe]` at four call
  sites and three of them failed, because `set b := ↑P.bd` had folded `b` in
  some goals and not in others. Two `have`s at the top fixed all four.
- **Didn't work — guessing `gcongr`'s side-goal order, again.** Same failure
  as yesterday, same fix (`gcongr <;> first | exact … | …`). Twice in two
  sessions is a habit, not an accident; the discharge-combinator form should
  be the default and the bulleted form the exception.

## Proof patterns discovered

- **`ask-what-the-geometry-pairs`** — REUSABLE, and it is a way of choosing
  the next lemma rather than proving one. When an exact identity exists for a
  *symmetric* pairing (an object with its own reverse), check whether the
  geometry that will consume it pairs the same objects. A rectangle pairs
  *opposite* edges, so the exact identity needs a Lipschitz-in-the-coefficient
  companion before it is usable. The tell: the identity quantifies over one
  function and the consumer has two.
- **`hand-lean-the-term-when-rw-refuses`** — REUSABLE. If the two sides of a
  goal are equal by *definition* and `rw` will not match, stop rewriting: the
  lemma applied as a term elaborates against the definitional unfolding that
  `rw`'s matcher never performs. Three failed rewrites versus one term.
- **`hoist-the-coercion-bridge`** — a `set x := ↑c` folds some occurrences and
  not others, so an inlined `rw [hx, ← coe_nnnorm, …]` works at some call
  sites and fails at others in the same proof. Establish the bridged form once
  as a `have` in the shape the call sites want.

## Difficulty calibration

- `norm_dysonSecond_sub_le`: rated medium, actually medium — the split is one line; the friction was entirely `rw` versus term
- `norm_dysonPair_sub_sq_le`: rated medium, actually easy — it is `dysonSecond_add_rev` plus one `abel` once the statement is right
- `bracket_extraction`: rated hard, actually hard — the bilinear split doubles the bookkeeping and needs `P.bd`, which no continuity argument supplies
- `edge_concentrates`: rated easy, actually easy — U4's `modulus` device transplanted to un-differentiated components
- `U6b-general-c1`: rated multi-session eight sessions ago, now rated one focused session — chaining with no unknown step

## Literature

- **Peano–Baker / Dyson series** — the second term is the ordered double
  integral, and its dependence on the coefficient is exactly the Lipschitz
  estimate `norm_dysonSecond_sub_le` proves. Standard in the ODE literature
  as continuous dependence of the fundamental solution on the coefficient;
  the second-order truncation is the case used here.
  [nLab, Dyson formula](https://ncatlab.org/nlab/show/Dyson+formula)
- **Non-abelian Stokes theorem** — the surface-ordered Wilson loop. The
  bracket extracted here is the leading term of the surface integrand at the
  corner, which is why the two halves of `F` arrive by different routes: one
  from the boundary integral, one from the ordering defect.
  [Broda, math-ph/0012035](https://arxiv.org/pdf/math-ph/0012035) ·
  [nLab](https://ncatlab.org/nlab/show/nonabelian+Stokes+theorem)
- **Kobayashi & Nomizu, Vol. I**, Ch. II.5 — the structure equation
  `Ω = dω + ½⁅ω,ω⁆`, whose two summands are exactly the derivative and
  commutator halves this pair of extraction theorems pins separately.
  [doi:10.1002/9781118165584](https://doi.org/10.1002/9781118165584)
- **Asymptotic expansions of holonomy** — the second-order term of parallel
  transport around a small loop splits into a symmetric quadratic variation
  and an antisymmetric commutator residue, which is the split
  `secondOrder_model_collapses` makes exact.
  [arXiv:1701.02570](https://arxiv.org/pdf/1701.02570)

## Formalization insights

**Lean forced precision on: which pairing the geometry actually has.** In
prose, "the top and bottom edges cancel" is one sentence. In Lean the exact
identity available (`dysonSecond_add_rev`) is about *one* coefficient and the
rectangle presents *two*, and there is no way to elide the difference. The
elision would have survived any amount of re-reading and died three hundred
lines into the assembly.

**Surprising: a structure field can wait thirty sessions to earn its place.**
`PlanarConnection.bd` — a single bound for both components over the whole
plane — has been in the structure since s868 doing nothing a continuity
hypothesis could not have done. A bilinear estimate is where that changes:
`⁅X,Y⁆ − ⁅X₀,Y₀⁆` splits into terms pairing a small factor with a merely
bounded one, and continuity alone cannot bound the second factor. The field
was not premature; it was early.

**The two halves of the field strength want the same statement shape.** U4's
`firstOrderTerm_extraction` and today's `bracket_extraction` are both
`∃ δ > 0, ∀ S T, … ≤ ε·(S·T)`. That was a deliberate choice and it is what
makes the assembly a `min δ₁ δ₂` away rather than a reconciliation.

## In plain language

Walk a small rectangle carrying a compass. To first order nothing happens —
the four sides cancel exactly, which is why the answer is not the perimeter.
To second order two things could happen: the field could be strong, or the
two directions of travel could fail to commute. The strong-field part cancels
too, because you walk each direction once each way and going and returning
contribute exactly a square each, with opposite signs. What survives is only
the failure to commute — and that is the field strength.

Today's work was the last two pieces of that picture. One: the top and bottom
edges are not the same edge reversed, they are the *same component measured
at two different heights*, so the cancellation is exact only up to how much
the field changes between those heights. Two: the leftover commutator is
taken between two integrals, and near the corner those integrals are just the
side lengths times the field values there — so the leftover really is the
area times the commutator of the two components, and not something else that
merely looks like it.

Analogy confidence: 85/100

Breaks down where: "the compass" suggests a single rotating needle, but the
object being transported lives in a non-commutative group, and the whole
content of the second-order term is that two rotations in different planes do
not commute — which a single needle cannot show.

## How this connects to the mass gap

`rectHolonomy` and the four-edge composite *are* the lattice plaquette, and
road-003's M1 milestone builds the Wilson–Gibbs measure whose integrand is a
function of exactly that plaquette. The two live roads have been described as
meeting since s888; with today's chain, both ends are made of theorems rather
than one end being a plan.

The Wilson action's `a²` per cell is the area statement, and the field
strength appearing in it as a *commutator* — rather than as a curl alone — is
what makes the theory non-abelian and therefore what makes a mass gap
possible at all. That commutator is now extracted by a theorem.

## What should happen next

1. **`U6b-general-c1` — the assembly.** One focused iteration. Chain in this
   order: four edge expansions → `norm_mul4_sub_second_order_le` →
   `edge_firstOrder_sum` for the first-order part →
   `secondOrder_model_collapses` + `norm_dysonPair_sub_sq_le` ×2 for the
   second-order part → `firstOrderTerm_extraction` + `bracket_extraction`
   for the two coefficients. If it resists, the seam is *bound the leftovers*
   versus *assemble the model*.
2. **The witness census's wrapper rule** (carried from s896, s897). Needs a
   planted mutation in the fixture, not just a self-test.
3. **`road-001 U3a`** — the trust-factor floor's named answer, unpicked for
   four sessions now.
4. **Make `gcongr <;> first | …` the default** in this development. Guessing
   side-goal order has cost time in two consecutive sessions.

## Open questions

- `bracket_extraction` fixes the bracket between the *right* and *bottom*
  edges. The assembly's `⁅R,B⁆` is exactly that pair by
  `secondOrder_model_collapses`' variable naming — but the naming was chosen
  when the collapse was proved, not derived from the composite's factor
  order. That is a sign-and-ordering obligation the assembly must discharge
  rather than assume, and it is the sixth independent one in this arc.
- Is there a version of `norm_dysonPair_sub_sq_le` where `D` is itself
  produced by the connection's Lipschitz constant rather than supplied? It
  would remove one hypothesis from the assembly's signature at the cost of
  fixing the regularity grade.

## Sorry status changes

No change: 7 open, 657 headline done, 26 permanent, 3 vacuous.
Construction-shaped work; two road salvage units banked (`U6b-v`,
`U6b-vi`), per `prop-2026-08-26-001` D2.

## Session audit (22 dimensions)

Build clean throughout — 8728 jobs, 0 errors, all linting checks passed on
both commits. All 7 new declarations carry `assert_no_sorry` and
`assert_pure_kernel`. `road.py validate` green after each ingredient
insertion. No `ConnectionForm` is touched, so nothing here carries the
`LieAlgValued1FormIsSmooth` placeholder.

## Files modified

```
 PhysProof.lean                                    |   1 +
 Geometry/FiberBundle/BracketExtraction.lean       | 235 ++++++++
 Geometry/FiberBundle/SecondOrderTransport.lean    | 129 ++++
 3 files changed, 365 insertions(+)
```

Plus `.roads.json` (two ingredients added, 12/13).

## Activity log highlights

- `proved norm_dysonPair_sub_sq_le` — the opposite-edge pairing, the last
  analytic gap.
- `pattern intervalIntegral.integral_sub` — a term proof where three
  rewrites refused.
- `proved bracket_extraction` — the commutator half pinned at the corner.
- `insight PlanarConnection.bd` — a structure field earns its place the
  session a bilinear estimate arrives.
- `milestone road-2026-08-26-002` — where U6b stands, stated as a state
  rather than a mood.
- `connection road-2026-08-26-003` — both ends of the plaquette bridge are
  now theorems.
