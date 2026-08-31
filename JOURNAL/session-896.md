# Session 896 — 2026-08-31

## Goal

Stay in the Lean seat and finish the road session 895 was standing on.
`road-002` — *identify the holonomy second-order term as −ε²·F*, CLAUDE.md's
Next Priority #1 — had four of six units landed at s888 and had sat for eight
sessions with `U5-numeric-check` and `U6-identification` open. The s895
narrative's own instruction was to **split a unit before pricing it**, which
is what made that session work.

**Outcome: U6 split, and both halves of the split plus U5 landed.** Five
commits, three new modules, 1293 lines, 32 declarations, zero `sorry`.
`ThirdOrderDemand` — the `def : Prop` the s888 statement audit deliberately
left unproved — is now a theorem, and the sign it was ambiguous about is
decided. Along the way the ranked #1 target got its first genuine artifact in
ten declines, and three self-audit catches landed against my own hour-old
work.

## What we proved

**`HolonomyIdentification.lean` (road-002 U6a) — 17 declarations.**

The identification, for any constant connection in any normed algebra:

```
‖rectHolonomy a b ε ε − (1 − ε²•(a*b − b*a))‖ ≤ thirdOrderConst ‖1‖ m · ε³
```

for `0 ≤ ε ≤ 1` and both components bounded by `m`, with `thirdOrderConst`
an explicit function. Instantiated at the quaternions this is
`thirdOrderDemand_holds : StatementAudit.ThirdOrderDemand`.

The route is not the one the road drafted, and that is the session's first
finding. U6 was priced as U3's exact four-factor expansion
(`mul4_second_order_exact`, s888) carried one order deeper. The constant case
needs no four-factor expansion at all:

```
rectHolonomy a b S T − 1 = (e^X e^Y − e^Y e^X) · (e^(−X) e^(−Y))
```

is **exact** (`rectHolonomy_sub_one_eq`) — the second half of the distributed
product collapses to `1` by two applications of `exp_mul_exp_neg`. What
survives is an *ordering difference of a two-factor product*, in which
everything symmetric in `X` and `Y` has already cancelled before any estimate
is made. Expanding each exponential only to first order then gives, exactly,

```
e^X e^Y − e^Y e^X − ⁅X,Y⁆ = (X·V − Y·U) + (U·Y − V·X) + (U·V − V·U)
```

and every term on the right carries a remainder factor. No BCH, no
second-order Taylor bound.

**The first-order exponential remainder had to be built in-house.** Mathlib
carries no bound on `‖NormedSpace.exp x − 1 − x‖` — only `Complex.exp` and
`Real.exp` versions, independently confirmed by an exhaustive sweep. The
road's own transport tower supplies it: `norm_transport_sub_first_order_le`
(s876) read at window `T = 1` with coefficient `−x`, where the transport *is*
the exponential, gives `‖exp x − (1 + x)‖ ≤ ‖x‖²·(‖1‖·exp‖x‖)`. That is the
charter posture applied to a small gap.

**The sign is decided by a proof.** `sign_dichotomy` (s888) proves at most one
of `a*b − b*a` and its negation can satisfy the identification;
`thirdOrderDemand_holds` exhibits the first, so `identification_sign_refuted`
kills the second outright — *no constant anywhere* witnesses it. This is the
kernel-checked mutation control: the bound is not one any coefficient would
satisfy, because its own mirror image is impossible. It is the fifth
independent sign choice of this arc and the first settled by a theorem rather
than a convention.

**The plaquette form.** `norm_rectHolonomy_sub_area_le`: for `0 ≤ S,T ≤ 1`,

```
‖rectHolonomy a b S T − (1 − (S·T)•(a*b − b*a))‖ ≤ areaConst ‖1‖ m · S·T·(S+T)
```

The square theorem says the deviation is `ε²·F`; this says what that `ε²`
**is** — the area. The remainder carries the area as a factor too, so it is
genuinely small against the term it corrects; a `max(S,T)³` bound would have
been true and would not have said that.

**`SecondOrderTransport.lean` (road-002 U6b-i, a sub-unit created by the
split) — 4 declarations.**

```
‖g T − (1 − ∫₀ᵀ A + dysonSecond A T)‖ ≤ C³·(‖1‖·exp(C·T))·T³
```

with `dysonSecond A T = ∫₀ᵀ A(t)·(∫₀ᵗ A(u) du) dt`, ordered — the inner
integral is *not* pulled out, because for a non-commuting coefficient writing
it as `½(∫A)²` would be false. s876 said the transport is `1 − ∫A` up to
`O(T²)` and never said what the `O(T²)` is; this names it. The route is one
substitution: the integral form read at the **inner** window `t` rather than
only at `T`, so the leftover is `A(t)` times the first-order error at `t`,
which s876 already bounds. `const_second_order_model` proves the
constant-coefficient case equals `exp(−(T•a))` truncated after the quadratic
term — the non-degeneracy obligation as a theorem, not a docstring.

**`HorizontalLiftGap.lean` — 11 declarations.**

`lift_uniqueness_underdetermined`: for any topological group with a
non-identity element there are two lifts of one base path that both cover it,
agree at `t = 0`, differ at `t = 1`, and are **both horizontal** with respect
to the zero velocity assignment. See *What we advanced*.

## What we advanced but didn't complete

**`road-002 U6b` — the general C1 identification — is open, and now says so.**
The road's `target_claim` is the identification for a *general* C1 planar
connection, where `F` carries its derivative half. Only the constant family is
closed. Stated in-tree as `def GeneralC1Identification` (no proof, no `sorry`,
the s888 idiom) and as a new road ingredient.

**`horizontalLift_unique` — the ranked #1 — is not proved, and now has a
theorem saying why no proof can go through the exposed interface.** Ten
consecutive sessions have declined it on a measured warrant (s887's
`target_hit_rate = 0.0` over 100 sessions) and produced no artifact. Its
in-file note says the obstacle is *"the type gap, not ODE mathematics"* and
nothing in the build checked that sentence.

Unfolding: `is_horizontal t` is
`ω.form.apply (lift t) (pathVelocity lift t) = 0`;
`pathVelocity σ t = ⟨σ t, pathVelocity_coords σ t⟩`; and
`pathVelocity_coords` is `Exists.choose` of `pathVelocity_coords_property`,
whose entire content is *constant paths have zero velocity* and whose proof
term in the tree is the **zero assignment**. Under the zero assignment every
path is horizontal, by the already-proved `connectionForm_apply_zero`. So no
proof can route through the only handle the tree exposes. The marker is
**underdetermined by its own definitions**, not merely unproved.

It is *not* a refutation, and the module says so in its own words: `Classical
.choose` may have selected a genuine derivative. The door opens when
`pathVelocity` becomes `mfderivWithin` under `SmoothManifoldWithCorners`,
which is exactly what the marker's own note already names.

**`road-002 U5` landed as purpose-served, not artifact-delivered.** U5 asked
for a kernel-checked numeric enclosure at `ε = 1/2` to check the conjecture
*before* spending proof effort. The conjecture was checked numerically before
any Lean was written (with a mutation control, below) and then proved for
every `ε ∈ [0,1]`, which subsumes a single point. The reason no `ε = 1/2`
enclosure is shipped is stated rather than elided: the proved constant is
≈ 74× the true asymptotic `2√2` (1.87 decades of slack), so at `ε = 1/2` the
proved bound reads 26.2 against a trivial triangle-inequality bound of about
2.5 — an enclosure derived from it would be vacuous. A sharp one needs the
quaternion `exp` closed form plus certified rational `cos`/`sin` bounds. Not
done.

## What worked / what didn't

- **Worked — checking the sign numerically with a mutation control, before
writing Lean.** `residual/ε³` for the pinned sign: 2.09, 2.62, 2.77, 2.82,
2.83 at `ε = 1, ½, ¼, .1, .05` — bounded, converging to `2√2`. For the
negated sign: 2.77, 7.22, 15.6, 39.8, 79.9 — diverging like `1/ε`. The
control fires. Ten minutes, and it removed the only genuinely risky thing
about the whole session.

- **Worked — refusing the drafted route.** The road said U6 was U3 one order
deeper. Reading `rectHolonomy`'s definition rather than the road's note showed
the exact identity, which is strictly easier and needs strictly less. The road
was not wrong about U6b; it was wrong about U6a, and only executing it could
have shown that.

- **Worked — independent adversarial verification, dispatched in parallel with
the Lean work.** Four claims, all returned TRUE (the fourth
`TRUE_BUT_MISSTATED` against my *prompt's* hypothetical framing, not the
landed Lean — it flagged exactly the two things the Lean already gets right:
carry `‖1‖` rather than assume `NormOneClass`, and do not attribute the
exponential remainder to Mathlib). The verifier re-derived the constant by
hand as `4e³ + 2e⁴ + 2e² + 2e = 209.7531` — `thirdOrderConst 1 1` to the
digit — and re-derived the second-order coefficient through the *other* route,
s888's `mul4_second_order_exact`.

- **Didn't work, and was caught — I wrote a definition that already existed.**
`tautBundle` (the group over a point as a principal bundle) is
character-for-character `probeUnitBundle`, `LocalTriviality.lean:799`, PROBE 1.
My grep *did* match it — the pattern was right — and a `head -8` cut the
output one line above. This is the s826 `borel_proj_subset_zero` failure with
a new cause: not a wrong search scope, a **silent cap on the output of a
correct search**. Deleted; the existing definition is used.

- **Didn't work, and was caught — my own hour-old docstring was false.** I wrote
that `ConnectionForm` is "the class the s845 witness census calls
*unwitnessed*". It does not: the census credits it three witnesses and never
flags it. Checked by moving my module out of the tree and re-running — 45
before, 45 after, so my witness changed nothing the detector could see. Third
instance of this class in three sessions (hb 630, hb 631, hb 636). The claim
that survived the check is narrower and had to be measured.

- **Didn't work, and was caught — the road reported COMPLETE with its target
claim open.** Landing U5 and U6 flipped `road-002` to 6/6 and status COMPLETE,
while its own `target_claim` is the *general* C1 identification. The
instrument counts units, and the unit list was written before anyone knew the
constant and general cases split. Corrected at the source: U6 renamed
`U6a-identification-constant`, `U6b-i` added as landed, `U6b-general-c1` added
as OPEN, status back to active at 7/8.

## Proof patterns discovered

- **`exact-identity-before-estimate`** — REUSABLE, and it is a choice of *where
to start* rather than a technique. When a quantity is a product of factors and
their inverses, look for an exact identity that turns it into a **difference
of two orderings of a shorter product** before expanding anything. Everything
symmetric cancels at the identity step, for free, and the expansion that
remains is one order shallower than the one you were about to write. Here:
`H·(e^Y e^X) = e^X e^Y` turned a four-factor second-order expansion into a
two-factor first-order one. The tell that this is available: the object is a
group commutator, or more generally a product in which each factor appears
with its inverse.

- **`the-detector-credits-a-wrapper`** — REUSABLE as a reading rule for any
"does anything inhabit this?" instrument. `detect-unwitnessed-structure`'s
witness rule is *the final arrow segment MENTIONS the name*, so
`Setoid S`, `Set S` and `S → S` all count as witnesses of `S`. Ground-truthed
on `ConnectionForm`: 82 binder sites, three credited witnesses
(`gaugeSetoid`, `GaugeOrbit`, `gaugeActionOnConnection`), and not one of them
can build a first `ConnectionForm`. The s845 calibration already fixed a
binder-colon false positive in the same pass; this is the same class one level
out, in the ascription rather than the binder. **When an inhabitation
detector says a type is witnessed, read the witnesses.**

- **`a-silent-cap-hides-the-hit`** — the `head -N` on a correct search is the
same failure as a wrong search, and it is harder to see because the search
*was* right. The house rule already says a bounded workflow must log what it
dropped; this extends it to interactive greps whose output feeds a
"does X already exist?" decision.

## Difficulty calibration

| Target | Expected | Actual | Note |
|---|---|---|---|
| `road-002 U6` | multi-session (road note: "the prodErr tower one order deeper") | **one session for U6a** | The road priced the general case and the constant case together. The constant case has an exact identity; the general one does not. Split at pickup. |
| U6a's analytic input | second-order `exp` Taylor bound | **first-order only** | The exact identity removes one order before any estimate. |
| The `exp` remainder | assumed Mathlib | **built in-house, ~15 lines** | Mathlib has no Banach-algebra version; the transport tower read at window 1 is the whole proof. |
| U6b-i (Dyson) | not priced | one session, hard | The mathematics is one substitution; the cost is discharging four Banach-valued interval integrals' integrability. |
| `horizontalLift_unique` | hard, ODE-blocked | **underdetermined, and provably so** | Ten sessions read it as an unproved hard theorem. It is a statement about an opaque `Classical.choose`. |

Per-declaration, in the scorer's shape:

- `thirdOrderDemand_holds`: rated multi-session, actually one session — the exact identity removed the four-factor expansion the road had priced
- `norm_exp_sub_one_add_le`: rated Mathlib-supplied, actually in-house ~15 lines — no Banach-algebra exp bound exists upstream, the transport tower at window 1 is the whole proof
- `norm_rectHolonomy_sub_area_le`: rated a separate arc, actually free — every term of the swap estimate already carried one S and one T
- `norm_transport_sub_second_order_le`: rated medium, actually hard — one substitution of mathematics, four Banach-valued integrability obligations of cost
- `lift_uniqueness_underdetermined`: rated impossible-to-move, actually one afternoon — the wall was a statement to find, not a proof to write

## Literature

- **Kobayashi & Nomizu, *Foundations of Differential Geometry* Vol. I**,
  Prop. II.3.1–II.3.2 — horizontal lifts exist and are unique; the classical
  statement `horizontalLift_unique` names.
  [doi:10.1002/9781118165584](https://doi.org/10.1002/9781118165584)
- **Baker–Campbell–Hausdorff.** `e^X e^Y = exp(X + Y + ½⁅X,Y⁆ + …)`, so the
  group commutator `e^X e^Y e^{−X} e^{−Y} = exp(⁅X,Y⁆ + O(3))`. This session
  deliberately avoids BCH — the tree has none — and reaches the same
  second-order coefficient by the exact-identity route.
  [Lie theory lecture notes, USTC](http://staff.ustc.edu.cn/~wangzuoq/Courses/13F-Lie/Notes/Lec%2008-09.pdf)
- **Non-abelian Stokes theorem.** The surface-ordered form of the Wilson loop:
  path ordering precludes the abelian "holonomy = curvature flux" identity, and
  the small-loop expansion is the first term of the ordered surface integral.
  The area theorem proved here is the leading term of that expansion at the
  grade the tree supports.
  [nLab](https://ncatlab.org/nlab/show/nonabelian+Stokes+theorem) ·
  [Broda, *Non-Abelian Stokes theorem in action*, math-ph/0012035](https://arxiv.org/pdf/math-ph/0012035)
- **Curvature as infinitesimal holonomy.** Parallel transport around an
  infinitesimal loop changes a vector proportionally to the curvature 2-form;
  at second order a symmetric quadratic variation and an antisymmetric
  commutator residue appear separately — which is exactly the split that makes
  the `−½ΣXᵢ²` diagonal of s888's expansion load-bearing.
  [Asymptotic expansions of holonomy, arXiv:1701.02570](https://arxiv.org/pdf/1701.02570)
- **Dyson / Peano–Baker series.** The time-ordered exponential
  `𝒯exp(∫₀ᵗ A)` as nested ordered integrals; the second term is
  `∫₀ᵀ A(t)∫₀ᵗ A(u) du dt`, which is `dysonSecond` verbatim. The ordering is
  the content: for non-commuting `A` the unordered `½(∫A)²` is a different
  object.
  [nLab, Dyson formula](https://ncatlab.org/nlab/show/Dyson+formula)
- **Wilson, lattice gauge theory.** The plaquette action's `a²` per cell is
  the area of one cell; the area theorem is where that comes from at this
  grade.

## Formalization insights

**Lean forced precision on: which order the two sides of an exact identity go
in.** The adversarial verifier's sharpest observation was that
`(e^X e^Y − e^Y e^X)·(e^{−X} e^{−Y})` is `H − 1` while
`(e^X e^Y − e^Y e^X)·(e^{−Y} e^{−X})` reduces to nothing at all — the word
`A B A' B'` is reduced in the free group. Both typecheck. Only one is true.
That is the fifth time this arc has hit a "both orderings typecheck" fork.

**Surprising: `Exists.choose` on a literal witness is still opaque.**
`pathVelocity_coords_property` is proved by `⟨fun _ _ _ => 0, fun _ _ => rfl⟩`
— you can read the witness in the source. `Exists.choose` does not reduce to
it, because it goes through `Classical.choice`. A definition can therefore
have a *visible* intended value and an *inaccessible* actual one, and the
whole ten-session wall on the ranked #1 sits in that gap. Retiring an axiom by
inhabiting its existential (as s398 correctly did here) does not make the
inhabitant usable.

**Surprising: a `def : Prop` with no proof and no `sorry` is a better carrier
of an open obligation than a `sorry`.** s888 introduced `ThirdOrderDemand`
that way; nothing counted it as done, nothing counted it as an open sorry, and
closing it this session was a one-line `⟨constant, proof⟩` because the
statement was already exactly right. `GeneralC1Identification` is written the
same way for the same reason.

**The guards caught their own author twice.** `assert_pure_kernel` fired on a
mid-edit `sorryAx` before I read the error, and the pure-kernel guards on
`HorizontalLiftGap` had to be *narrowed* to the two declarations that do not
mention a connection form — everything else honestly carries
`LieAlgValued1FormIsSmooth.placeholder` through the structure's own default.
Guarding those as pure would have been false, and the guard is what made the
question get asked.

## In plain language

Carry a compass around a small rectangular loop in a magnetic field and it
comes back pointing slightly differently. Today's main theorem says exactly
how differently: the twist is the **area** of the rectangle times the field
strength there, and everything left over is smaller than that by another
factor of a side length. The reason the answer is the area rather than the
perimeter is that the four sides refund each other — walking up one side and
back down the opposite one cancels almost everything, and what does not cancel
is the ground you enclosed.

The proof works by a trick that is worth the metaphor on its own. Instead of
measuring two tall towers and subtracting, measure the *gap between them*: the
shared height cancels before you start, so a short tape suffices. The loop is
"go around one way, then the other way back", and comparing the two orders
directly removes everything the two orders have in common before any
approximation is made.

The second result is about a different kind of gap. One theorem in this
library has been the top-ranked target for ten sessions and never moved. It
says two paths that start together and are both "horizontal" must stay
together — which is true differential geometry. But *horizontal* here is
defined against a velocity that was never actually built: it is picked by an
axiom of choice out of every assignment satisfying one condition, that
standing still has zero velocity. Standing still having zero velocity does not
imply that moving things move uniquely. Today's theorem exhibits two paths
that both count as horizontal under an allowed choice and end up in different
places. So the target was never hard; it was underdetermined, and no amount of
effort could have closed it.

Analogy confidence: 82/100

## How this connects to the mass gap

Directly, on two roads at once.

`rectHolonomy` **is** the shape of a lattice plaquette holonomy. The area
theorem says a plaquette equals `1 − (area)·F` to third order — which is where
the Wilson action's `a²` per cell comes from, not as an approximation chosen
for convenience but as a cancellation forced by the four edges. That is
`road-002`'s named consumer and it is also `road-003`'s object: the
Wilson–Gibbs measure of the M1 milestone integrates exactly this.

The Dyson brick serves the same two roads plus the third: subdivision
multiplicativity (Next Priority #3) needs the transport expanded one order
deeper, and that is now available for any continuous coefficient.

The `horizontalLift_unique` result is negative and therefore load-bearing in a
different way: it converts one of the seven open sorrys from "hard, keep
trying" into "underdetermined, and here is the theorem", which tells the
ranker something true instead of something optimistic.

## What should happen next

1. **`road-002 U6b` — the general C1 identification.** The last unit, now
   correctly marked open. The route is the one the road always named and U6a
   turned out not to need: U6b-i's second-order edge expansion (landed
   today) + U3's exact four-factor expansion + U4's derivative extraction,
   with the four-edge cancellation carried at second order. Split it before
   pricing it; the obvious next sub-unit is the four-factor product expanded
   to second order with named remainders — the analogue of s880's
   `norm_mul4_sub_one_sub_add_le` one order deeper.
2. **The `ε = 1/2` enclosure, if anyone wants U5's artifact.** It needs the
   quaternion `exp` closed form (`exp_axis_angle` is in the tree) plus
   `Real.cos_bound` / `Real.sin_bound` at `x = 1/2`. Independent of U6b and
   genuinely optional — the theorem subsumes it.
3. **Do not attempt `horizontalLift_unique`.** Eleven sessions is enough. The
   named referent is unchanged and now has a theorem behind it. What *would*
   move it is replacing `pathVelocity_coords` with `mfderivWithin` under
   `SmoothManifoldWithCorners` — charter Layer 7, a construction, not a swing.
4. **The witness census's wrapper rule.** `Setoid S`, `Set S` and `S → S` all
   count as witnesses of `S`. A fix is small (exclude producers whose own
   binders mention the structure, and require the final segment to *be* the
   name rather than mention it) but it moves the census numbers, and a new
   number's first run measures the detector — so it needs a planted mutation
   in the fixture, per the s861 standard, not just a green self-test.
5. **`road-001 U3a`** is still the named answer to the trust-factor floor and
   still unpicked. Same move: split at pickup.

## Open questions

- Is `2√2` the sharp constant in the identification? The numerics converge to
  it from below at every `ε` tested, and `2√2` is the norm of `⁅quatI, quatJ⁆`
  divided by nothing obvious. If it is sharp, the proved 209.75 has 1.87
  decades of slack and the gap is entirely in the `e²`/`e⁴` growth budgets.
- Does the exact-identity trick have an analogue for a *general* rectangle
  holonomy? The four edges have different coefficients, so `H·(…) = (…)` has
  no obvious right-hand side. If one exists, U6b collapses the way U6a did.
- Is there any way, inside Lean, to observe that `Exists.choose` applied to a
  literal anonymous-constructor proof gives that constructor's witness? If
  not — and I believe not — then every `Classical.choose`-extracted definition
  in the tree carries the same underdeterminacy, and `horizontalLift_unique`
  is the first place it has been measured rather than felt.

## Sorry status changes

No change: **7 open, 657 headline done, 26 permanent, 3 vacuous.** This
session's work was construction-shaped (road salvage units), not sorry-shaped
— which is what `prop-2026-08-26-001` D2 authorised to count for the size
floor. `horizontalLift_unique` gained a logged genuine attempt
(`decomposition:underdeterminacy-theorem-instead-of-an-eleventh-decline`,
result `partial`) and remains open by design.

## Session audit (22 dimensions)

Build clean throughout — 8726 jobs, 0 errors, all linting checks passed on
every one of the five commits. Axiom closures verified independently of the
guards with `#print axioms`: `thirdOrderDemand_holds`,
`identification_sign_refuted`, `norm_rectHolonomy_sub_area_le` and
`norm_exp_sub_one_add_le` all return exactly `[propext, Classical.choice,
Quot.sound]`. `lift_uniqueness_underdetermined` additionally carries
`LieAlgValued1FormIsSmooth.placeholder`, disclosed in-module and guarded
`assert_no_sorry` rather than `assert_pure_kernel`. Witness census unchanged
at 45/234 (which is itself a finding — see *What worked / what didn't*).
`.sorry-db` permanent tags verified at 26 in the staged blob before committing
the attempt-log write, per the s787 guard-erases-permanent trap.

## Files modified

```
 PhysProof.lean                                     |    3 +
 Geometry/FiberBundle/HolonomyIdentification.lean   |  783 +++++++++++
 Geometry/FiberBundle/HorizontalLiftGap.lean        |  276 ++++++
 Geometry/FiberBundle/SecondOrderTransport.lean     |  231 ++++
 4 files changed, 1293 insertions(+)
```

Plus `.roads.json` (U6 split + status correction) and `.sorry-db` (attempt log).

## Activity log highlights

Emission compliance **100/100**, cognitive ratio 95 %, 8 distinct cognitive
types, 20 cognitive events. The five that carry the session:

- `counterexample ThirdOrderDemand` — the sign settled numerically with a
  mutation control, before any Lean.
- `proved ThirdOrderDemand` — the s888 `def : Prop` closed.
- `discovery identification_sign_refuted` — the sign decided by a proof, its
  mirror image refuted.
- `counterexample tautBundle` — I wrote a definition that already existed and
  a `head -8` hid it.
- `discovery detect-unwitnessed-structure` — the census credits a `Setoid`, a
  `Set` and a transformer as witnesses.
