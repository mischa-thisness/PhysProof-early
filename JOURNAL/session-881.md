# Session 881 — 2026-08-21 (the a¹ term is not small, it is absent)

## Goal

Nine consecutive journals — s872 through s880 — carried the line
**"The `O(ε²)` expansion: rated HARD, NOT ATTEMPTED"**. s880 moved the rating
to MEDIUM because every ingredient existed and only "four sign choices and one
reassociation" remained, and flagged in the same breath that *"it is
bookkeeping" has now been written four times without being done*.

This session does it.

## What we proved

**The sign matching.** `PlanarConnection.edge_firstOrder_sum`: going
bottom → right → top backwards → left backwards and composing in the s854
order, the four first-order contributions are

```
+∫₀ᵀ left ,  +∫₀ˢ (top T) ,  −∫₀ᵀ (right S) ,  −∫₀ˢ bottom
```

— the first two carrying `+` because they arrive through `star` (s878) — and
their sum reassociates into `firstOrderTerm S T` once
`intervalIntegral.integral_sub` pulls the two differences inside the integrals.

**This is the step that could have gone wrong.** The same four integrals with
the `star` flips on the *other* pair typecheck perfectly and give a **sum**
rather than a **difference** — and s877's `O(S·T)` bound would then be a bound
on a quantity the holonomy does not have. Both orderings compile; only one is
true.

**The expansion.** `norm_rectangleHolonomy_sub_firstOrder_le`:

```
‖H − (1 + firstOrderTerm S T)‖ ≤ prodErr (prodErr (prodErr r m r m) (m+m) r m) (m+m+m) r m
```

and `norm_rectangleHolonomy_sub_one_le'`:

```
‖H − 1‖ ≤ (L·T·S + L·S·T) + prodErr (prodErr (prodErr r m r m) (m+m) r m) (m+m+m) r m
```

With `r = O(S² + T²)` from the edge remainders (s876 forward, s878 reverse)
and `m = O(S + T)` from the edge first-order sizes, **both halves are second
order**. For a square of side `ε`: `O(ε²)`.

**Four integrability lemmas** (`bottom_intervalIntegrable` and siblings), which
cost nothing because the `_admissible` lemmas give *full* `Continuous`, not
`ContinuousOn`, so `Continuous.intervalIntegrable` applies on any window with
no hypothesis on the endpoints.

## What we advanced but didn't complete

**The second-order term is bounded, not identified.** The expansion says the
holonomy is `1 + firstOrderTerm + O(second order)` and bounds everything; it
does **not** say that the second-order part *is* `−S·T·F` with
`F = ∂₁A₂ − ∂₂A₁ + ⁅A₁, A₂⁆`. The `mA·mB` slots of `prodErr` are where `X·Y`
and `Y·X` live and their difference is the commutator, but nothing here
extracts it.

So: this development now has an `O(ε²)` expansion and does not yet have `F`.
That is a smaller gap than yesterday's and it is not zero.

**The hypotheses are supplied, not derived.** `r` and `m` are taken as
hypotheses. A caller instantiates them from s876/s878 (remainders) and
`norm_transport_le_exp` (sizes); doing that inside the theorem would have added
twenty binders and no content. Worth a convenience wrapper eventually.

## What worked / what didn't

- **Doing the thing four journals called bookkeeping** — and finding that one of its two halves (`edge_firstOrder_sum`) was exactly the "mechanical step that stops being mechanical" s880 predicted. The other half was one `rw` and one `exact`.
- **Uniform `r` and `m` across the four edges** — the four edges of a rectangle share `P.bd` and the two window lengths, so four separate constants would have added signature without generality. The bound is stated once and instantiated once.
- **Full continuity from `_admissible` paid off two sessions later** — s868 stated the edge lemmas with `Continuous`, not `ContinuousOn`, because the edge is a field composed with an affine inclusion; that choice is why the four integrability lemmas need no endpoint hypotheses at all.
- **`abel` for the split `H − 1 = F + (H − (1 + F))`** — the noncommutative-additive step that `ring` cannot do, third time this run.
- **Both theorems first attempt.** Eighteenth session; the arc's hardest single statement (s877's cancellation) and its final assembly both compiled on the first try, and in both cases the work was entirely in knowing what to write.

## Proof patterns discovered

- **When two sign conventions both typecheck, that is the proof obligation** — `edge_firstOrder_sum` exists precisely because the wrong pairing is well-typed. A step is "mechanical" only when getting it wrong would fail to compile.
- **Uniform constants across symmetric positions** — four edges bounded by the same data do not need four constants; the generality is fake and the signature cost is real.
- **A choice made for a local reason can be the reason a later theorem is free** — `Continuous` over `ContinuousOn` in s868's `_admissible` lemmas was about affine restriction, and it is why s881's integrability is hypothesis-free.
- **Bounding is not identifying** — the expansion bounds the second-order part without saying what it is, and the journal says which, because "we have the `O(ε²)` expansion" would otherwise be read as "we have `F`".

## Difficulty calibration

- `edge_firstOrder_sum`: rated MEDIUM, actual MEDIUM — the honest one. Two `integral_sub` rewrites and an `abel`, but only after working the four signs out by hand; the wrong version would have compiled.
- the four `_intervalIntegrable` lemmas: rated EASY, actual TRIVIAL — one `.intervalIntegrable` each, because s868 chose `Continuous`.
- `norm_rectangleHolonomy_sub_firstOrder_le`: rated EASY, actual TRIVIAL — one `rw`, one `exact`.
- `norm_rectangleHolonomy_sub_one_le'`: rated EASY, actual EASY — `abel`, `norm_add_le`, two prior theorems.
- **The `O(ε²)` expansion: HARD → MEDIUM (s880) → DONE.**

Nineteenth session. The nine-session "NOT ATTEMPTED" run ends, and the honest
retrospective is that it was never nine sessions of failing to prove something.
It was **five** sessions of not knowing what to prove (s872–s876, building
prerequisites while the statement was still vague), then s877's cancellation —
the actual idea — then three sessions of building the assembly the idea needed,
then this. Difficulty ratings measure proofs; the arc's cost was almost entirely
in statements.

## Literature

- **Wilson (1974), *Phys. Rev. D* 10, 2445** — the plaquette expansion `1 − a²F + O(a³)`; this is its continuum antecedent with the `a¹` vanishing *proved* rather than assumed.
- **Ambrose & Singer (1953)** — the destination. The expansion is the analytic half; identifying the second-order term as curvature is what remains.
- **Magnus (1954), Dyson (1949)** — the two resummations of this series; the commutator lives in the `mA·mB` slots.
- **Kobayashi & Nomizu I, §II.5** — the rectangle-commutator identity, whose analytic content is this expansion plus the identification.

## Formalization insights

**A "mechanical" step is one whose wrong version fails to compile.** By that
test `edge_firstOrder_sum` was never mechanical: swapping which pair carries
the `star` sign flip gives a well-typed, false statement. Four journals called
it bookkeeping; the type checker would have agreed with either version.

**`abel` again, third time this run.** `H − 1 = F + (H − (1 + F))` is a linear
identity in an additive group and `ring` does not apply in a noncommutative
algebra. In `UnitaryBundleLift`, reach for `abel` / `noncomm_ring` first.

## In plain language

Walk a small rectangular loop in a twisted field carrying an arrow. How far
from unchanged does the arrow come back?

The obvious answer is: it depends on how far you walked — the perimeter. That
answer is *true* and it is the wrong order. The real answer is that it depends
on the **area** enclosed, which for a small loop is very much smaller.

The reason, proved over the last five sessions and assembled tonight: the four
sides' individual effects do not add up. Opposite sides run along nearly the
same ground in opposite directions, so their first-order effects **cancel
exactly**, and what survives is second order in the size of the loop.

That is not a technicality. It is why there is a Yang–Mills action at all: the
theory's energy is built from what is left after that cancellation, and if the
first-order part did not vanish there would be nothing finite to build from.

What tonight does not do: say *what* the surviving second-order thing is. It is
bounded, not named. Naming it is the next step, and it is the field strength.

(Confidence: 92. "Cancels to first order, survives at second" is exactly the
two theorems. Where it breaks: "cancel exactly" is stronger than what is proved
— the first-order terms cancel down to something of size `2·L·S·T`, which is
second order but not zero, and for a genuinely varying field it is not zero.)

## How this connects to the mass gap

The lattice Yang–Mills action is `Σ_plaquettes (1 − Re tr U_p)/g²`, and it is
finite and nontrivial in the continuum limit only because `1 − U_p = a²F +
O(a³)`. The `a¹` term's absence is what makes the sum over plaquettes converge
to `∫ |F|²` rather than diverging.

PhysProof now proves that absence for a continuum planar connection, from
transports that exist and are unique, under a hypothesis (transverse Lipschitz)
weaker than the usual `C¹`. Charter Layer 7 had no in-house antecedent for
this; it does now.

What it does not do: produce `F`, produce an action, or say anything about the
gap. It removes one of the reasons the construction could not start.

## What should happen next

1. **Identify the second-order term as `−S·T·F`** — extract the commutator from
   the `mA·mB` slots and the derivative terms from the transverse differences.
   This is the step that produces the field strength, and it is where
   Ambrose–Singer becomes statable.
2. **A convenience wrapper** instantiating `r` and `m` from `P.bd` and the
   window lengths, so a caller gets the `O(ε²)` bound from the connection alone.
3. **Multiplicativity under subdivision** — the interior-edge cancellation that
   makes lattice refinement work, still untouched.

## Open questions

- The bound's constant is `2·L·S·T` plus a `prodErr` tower. Is it anywhere near
  sharp? The quaternion square at `S = T = π/2` has exact holonomy `−1`
  (s865), which is a computable instance to test the budget against.
- `norm_rectangleHolonomy_sub_one_le'` takes `r` and `m` as hypotheses. Is the
  wrapper that derives them worth the twenty binders, or is the current split
  the right factoring?
- The whole arc assumes a *rectangle* aligned to the coordinates. Does the
  cancellation survive for a general closed curve, and does that need Stokes
  proper rather than the two-transverse-difference trick?

## Sorry status changes

None. Seven sorry-free declarations added, all `assert_no_sorry` and
`assert_pure_kernel` guarded.

## Session audit (22 dimensions)

Manual observations:

- Full build clean: 8700 jobs, 0 errors, 11021 declarations, six linters green.
  (Declaration count jumped ~110 from a peer seat's merges landing in the same
  tree; my contribution is seven.)
- No new imports.
- Over-claiming guarded, and this is the session where it mattered most: the
  docstring and three journal sections state that the second-order term is
  **bounded, not identified**, and that this development has an `O(ε²)`
  expansion and does not have `F`.
- The plain-language section flags that "cancel exactly" overstates the result —
  the first-order terms cancel *down to* `2·L·S·T`, not to zero.

## Files modified

```
 PhysProof/Geometry/FiberBundle/UnitaryBundleLift.lean | 145 ++
```

## Activity log highlights

- `proved PlanarConnection.norm_rectangleHolonomy_sub_one_le'` — the O(ε²) expansion, after nine sessions of NOT ATTEMPTED
- `milestone UnitaryBundleLift` — eighteen sessions in one file; the scaffolding is finished
