# Session 871 — 2026-08-20 (a ceiling is only news if something is under it)

## Goal

s870 named the holonomy group — `closure (holonomySet P)` — and bounded it
from above by `restTransportSubgroup`. An upper bound on a group that might be
`{1}` is not information. This session shows something is under it.

## What we proved

**s865's rectangle holonomy is a member of s870's holonomy set.**
`rectHolonomy_mem_holonomySet`: the four edge lifts of
`PlanarConnection.constPlanar a b` are the exponential curves
`t ↦ exp(−t·a)` and `t ↦ exp(−t·b)` — `hasDerivWithinAt_exp_neg_smul`, the
`hexp` step of s867's `transport_const_eq_exp` extracted so a witness can use
it — and `star_exp_of_skew` turns the two return factors into the positive
exponentials, leaving exactly `rectHolonomy a b S T`.

**The quaternion holonomy group is not trivial.**
`quaternion_holonomySet_ne_one`: over `ℍ` at `S = T = π/2` the member is `−1`,
the central element of `SU(2)` and the sign a spinor acquires under a `2π`
rotation (s865). So `closure_holonomySet_le`'s upper bound is not an upper
bound on `{1}`.

The chain that closes here runs s865 → s868 → s870 → s871: a product of four
exponentials written by convention became the composite of four genuine edge
transports of a two-parameter connection, then a generator of a named group,
and now a *witnessed non-identity* element of it.

## What we advanced but didn't complete

**The `O(ε²)` expansion**, unchanged, and still the only brick between this
development and a statement relating `closure (holonomySet P)` to curvature.

**How big the quaternion holonomy group actually is.** `{±1}` is a lower bound
and `SU(2)` (all of it, by s866) is the ambient group; which one
`closure (holonomySet (constPlanar quatI quatJ …))` equals is open, and is the
first genuinely Ambrose–Singer-shaped question this development can state.

## What worked / what didn't

- **Extracting the `hexp` step from `transport_const_eq_exp`** — it had been an internal `have`; as `hasDerivWithinAt_exp_neg_smul` it is what a witness needs, and no new proof was written.
- **The witness needed only two curves for four edges** — `constPlanar`'s opposite sides carry the same coefficient, so `gb = gt` and `gr = gl` literally, and the membership existential is satisfied by naming each twice.
- **Closing a four-session chain by exhibiting a member** — the honest way to make an upper bound informative is a lower bound, and the cheapest lower bound is one element that is not `1`.
- **All three declarations compiled on the first attempt** — eighth consecutive session; unchanged diagnosis from s868.

## Proof patterns discovered

- **An upper bound is not information until something is under it** — `closure_holonomySet_le` and `quaternion_holonomySet_ne_one` are the pair; either alone permits the trivial reading.
- **Extract the internal `have` when a witness needs it** — `hasDerivWithinAt_exp_neg_smul` existed inside `transport_const_eq_exp` for four sessions; promoting it cost nothing and made the membership proof three lines.
- **Reuse the computed value, not a re-derivation** — `quaternion_holonomySet_ne_one` closes on s865's `rectHolonomy_quatI_quatJ_ne_one` rather than recomputing `(ji)² = −1`.

## Difficulty calibration

- `hasDerivWithinAt_exp_neg_smul`: rated TRIVIAL, actual TRIVIAL — a copy of an existing `have`, with the binder generalised.
- `rectHolonomy_mem_holonomySet`: rated MEDIUM, actual EASY — the eleven-component existential is long but every component was already proved.
- `quaternion_holonomySet_ne_one`: rated TRIVIAL, actual TRIVIAL — one `linarith [Real.pi_pos]` and two prior theorems.
- `star_exp_of_skew` reuse: rated EASY, actual TRIVIAL — the s867 lemma applied unchanged, no new rewrite needed.

Eighth consecutive session in the same direction. The diagnosis is unchanged
from s868 and s870: the analysis landed in s850 and s867, and what remains in
this arc is structural. The expansion is not, and this run ends before it.

## Literature

- **Ambrose & Singer (1953), *Trans. AMS* 75, 428–443** — the holonomy group's Lie algebra is spanned by transported curvature. `quaternion_holonomySet_ne_one` is the observation that the group in question is nontrivial in the smallest non-abelian case; the theorem is about how much more than nontrivial it is.
- **Kobayashi & Nomizu I, §II.4** — the holonomy group as a subgroup of the structure group.
- **Aharonov & Susskind (1967), *Phys. Rev.* 158, 1237** — the observability of the `−1`; the element exhibited here is that sign.

## Formalization insights

**A long existential is cheap to satisfy when its components are theorems.**
`holonomySet`'s membership predicate unpacks to eleven components, which looked
like the expensive part of this session and was not: eight of them are `by simp`
or an already-named lemma, and the eleventh is the `rfl`-level identification of
the composite.

**`star_exp_of_skew` is the whole content of "the return edges".** Twice now
(s867's `rectHolonomy_eq_edge_composite`, s871's membership) the only real step
in relating a composite to `rectHolonomy` has been turning `star (exp x)` into
`exp (−x)` for skew `x`. It is one `rw` and it is where the orientation
convention cashes out.

## In plain language

Last session put a ceiling on a collection: everything you can build out of
rectangle-turnings sits inside the bigger group of all transports. A ceiling is
only news if something is under it — and nothing so far said the collection
contained anything at all beyond "no turning".

This session puts something under it. The rectangle from six sessions ago, the
one that came back reversed, is a member — so the collection contains at least
one genuine turning, and it is the famous one: the sign that says a spinor needs
two full rotations to come home.

(Confidence: 89. "Member, and not the identity" is exactly the two theorems.
Where it breaks: "everything you can build out of rectangle-turnings" is
`Subgroup.closure`, and how much that actually is — whether it is just `{±1}` or
all of `SU(2)` — is precisely what remains open.)

## How this connects to the mass gap

The holonomy group of a `SU(N)` connection is the object whose size Ambrose–
Singer ties to the field strength, and the field strength is what the
Yang–Mills action integrates. This session establishes the minimum: for the
smallest non-abelian gauge group, the holonomy group of an explicit connection
contains a non-identity element, computed rather than assumed.

The honest scope: one element, one connection, one gauge group, and no bound
from below on the group as a whole. What it removes is the possibility that the
whole s865–s870 construction was describing something trivial.

## What should happen next

1. **The `O(ε²)` expansion** — unchanged from s868, s869 and s870, and now the
   single remaining brick before curvature and holonomy can be related.
2. **Compute `closure (holonomySet (constPlanar quatI quatJ …))`** — `{±1}` or
   all of `SU(2)`? The first Ambrose–Singer-shaped question this development
   can state.
3. **Multiplicativity under shared edges** — still the structural gap that
   would make `holonomySet` closer to a group in its own right.

## Open questions

- Does varying `(S, T)` in `rectHolonomy quatI quatJ S T` sweep a
  one-parameter family, or is the commutator locally constant? s865 left this
  open and it is now the concrete form of "how big is the holonomy group".
- `rectHolonomy_mem_holonomySet` requires `0 < S` and `0 < T`. The degenerate
  members are `1` (s869), so nothing is lost — but `holonomySet` as defined
  excludes them, and whether that matters for the closure is unexamined.
- Is there a connection whose `holonomySet` is *provably* contained in a proper
  subgroup? That is the lower-bound question read backwards, and would be the
  first flatness-adjacent statement about the group rather than about a single
  rectangle.

## Sorry status changes

None. Three sorry-free declarations added, all `assert_no_sorry` and
`assert_pure_kernel` guarded.

## Session audit (22 dimensions)

Manual observations:

- Full build clean: 8698 jobs, 0 errors, 10893 declarations, six linters green.
- No new imports.
- Non-vacuity is the entire content of the session: `quaternion_holonomySet_ne_one`
  exists precisely because `closure_holonomySet_le` alone permits the trivial
  reading.
- Over-claiming guarded: the journal states that this is *one* element of *one*
  holonomy group and gives no lower bound on the group as a whole.

## Files modified

```
 PhysProof/Geometry/FiberBundle/UnitaryBundleLift.lean | 55 ++++
```

## Activity log highlights

- `proved quaternion_holonomySet_ne_one` — a ceiling is only news if something is under it
