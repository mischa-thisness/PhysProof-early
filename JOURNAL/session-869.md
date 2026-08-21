# Session 869 — 2026-08-20 (the convention is now pinned by a theorem, not a picture)

## Goal

s868 built `PlanarConnection` and showed the four-edge composite exists and is
well defined. But the *orientation convention* — which two of the four factors
carry a `star`, and in which order the product is taken — was still justified
only by prose and a mental picture of walking around a rectangle.

A convention justified by a picture is exactly the shape of defect this arc has
been retiring since s865. This session retires this one.

## What we proved

**A rectangle of zero width has trivial holonomy.**
`PlanarConnection.rectangleHolonomy_width_zero`. At `S = 0` the two `A₁`-edges
are traversed over `[0,0]` and contribute `1`; and the right edge `P.right 0`
is **literally** `P.left` — the same function, by `rfl` — so `transport_unique`
makes the two `A₂`-factors inverse to one another and they cancel against each
other via unitarity.

This is the theorem the convention was waiting for. Had the `star`s been on the
forward pair rather than the return pair, the composite would reduce to
`gr T · gr T` and the theorem would be false. The order is now pinned.

**A rectangle of zero height has trivial holonomy.**
`rectangleHolonomy_height_zero`, the mirror statement: at `T = 0` the two
`A₂`-edges contribute `1` and `P.top 0` is literally `P.bottom`.

**With only one component, the holonomy is the edge discrepancy.**
`rectangleHolonomy_second_component_zero`: if `A₂ ≡ 0` then both vertical lifts
are constantly `1` (`transport_zero_eq_one`, which is `transport_const_eq_exp`
at `a = 0`), and the composite collapses to `star (gt S) · gb S`.

The content is in what this does **not** say. It is not automatically `1`: a
connection with a single nonzero component can still be curved, because that
component may vary in the *other* coordinate. `⁅A₁, A₂⁆` vanishes here and
`∂₂A₁` need not — the first statement in this arc that separates the two halves
of the field strength `∂₁A₂ − ∂₂A₁ + ⁅A₁, A₂⁆`.

**Two small lemmas that were missing.** `isTransport_mem_unitary` (unitarity at
the physical grade rather than through `IsRestTransport`), and
`edge_lift_mem_unitary`, which serves `0 ≤ T` where `isTransport_endpoint`
insists on `0 < T` — the degenerate cases are precisely where that distinction
bites.

## What we advanced but didn't complete

**The `O(ε²)` expansion** is still the next brick and was not attempted this
session. What landed instead are its **boundary conditions**: any expansion
`rectangleHolonomy(S,T) = 1 − S·T·F + o(ST)` must give `1` when either side
degenerates, and the two theorems above are exactly those two constraints
proved independently of any expansion. If a future expansion contradicts them,
the expansion is wrong.

**`PlanarConnection` still carries no differentiability field**, by the s868
policy: no field until a theorem consumes it.

## What worked / what didn't

- **`P.right 0 = P.left` is `rfl`** — the edge definitions were written as restrictions of the same field, so the degenerate coincidence is definitional rather than something to prove, and `transport_unique` applies with no massaging.
- **Testing a convention by degenerating it** — the orientation could not be checked directly, but it *can* be checked by a case where the answer is forced: a loop with no width must return to its start.
- **The `0 ≤ T` vs `0 < T` boundary** — `isTransport_endpoint` wants a positive duration, and the whole point of a degenerate rectangle is that one side is zero; `edge_lift_mem_unitary` goes through the s848 window law (`matrixLift_mem_unitary_Icc`) instead, which is happy with `[0,0]`.
- **The one-component case was more interesting than expected** — I wrote it as a third sanity check and it turned out to be the arc's first separation of the derivative and commutator halves of the field strength.
- **Didn't work first time: `P.edge_lift_mem_unitary`** — the lemma does not mention `P`, so dot notation has no parameter to substitute into. Called unqualified instead. The same class of slip as s864's `omit`-then-`(𝔸 := 𝔸)`: a declaration that does not take the variable cannot be addressed through it.

## Proof patterns discovered

- **A convention that cannot be checked directly can be checked at a degeneracy** — pick the case where the answer is forced by something other than the convention, and see whether the convention gives it.
- **Boundary conditions are worth proving before the expansion they constrain** — they are cheap, they are independent of the hard theorem, and they will refute a wrong version of it.
- **Definitional coincidences are free leverage** — `P.right 0` and `P.left` are the same function *by construction*, which is what makes the width-zero case a two-line uniqueness argument rather than an analysis.
- **A "third sanity check" is where the unexpected result lives** — the two degenerate cases were the point; the one-component case was filler, and it is the one that separated `∂₂A₁` from `⁅A₁, A₂⁆`.

## Difficulty calibration

- `transport_zero_eq_one`: rated TRIVIAL, actual TRIVIAL — `transport_const_eq_exp` at `a = 0` plus `simpa`.
- `rectangleHolonomy_width_zero`: rated EASY, actual EASY — one `transport_unique`, one unitarity, three rewrites. The only friction was `0 ≤ T` versus `0 < T`.
- `rectangleHolonomy_height_zero`: rated TRIVIAL, actual TRIVIAL — the mirror, written by symmetry.
- `rectangleHolonomy_second_component_zero`: rated EASY, actual EASY — two applications of `transport_zero_eq_one`.

Sixth consecutive session where the mathematical step was cheaper than
predicted. The diagnosis stands from s868: the analysis landed in s850/s867 and
what remains in this arc is structural. The next brick — the expansion — is not
structural, and I expect this run to end there.

## Literature

- **Kobayashi & Nomizu I, §II.5** — holonomy along a degenerate loop is the identity; here proved rather than assumed.
- **Wilson (1974), *Phys. Rev. D* 10, 2445** — the plaquette; a degenerate plaquette is `1` in the lattice theory by construction of the link variables, whereas here it is a theorem about ODE transports.
- **Yang & Mills (1954), *Phys. Rev.* 96, 191** — the field strength `F_{μν} = ∂_μ A_ν − ∂_ν A_μ + ⁅A_μ, A_ν⁆`; `rectangleHolonomy_second_component_zero` is the case where the second term survives alone.

## Formalization insights

**`0 ≤ T` and `0 < T` are different theorems, and the degenerate cases are
where you find out.** Six sessions of transport lemmas were stated with
`0 < T` because a transport over no time is uninteresting — until the whole
point is a rectangle with a zero side. `matrixLift_mem_unitary_Icc` never had
the restriction; `isTransport_endpoint` inherited it from `IsTransport`'s own
`0 < T`, which is there for a reason and is not going to change.

**Dot notation needs the variable in the signature.** `edge_lift_mem_unitary`
sits inside `namespace PlanarConnection` and takes no `P`, so `P.foo` has
nothing to substitute. Namespace membership is not the same as taking the
structure as an argument — a distinction that only shows up at the call site.

## In plain language

Last session's rectangle had a rule for which way you walk each side and which
two trips count as "backwards". That rule was written down and explained, but it
was explained by *describing a picture* — and nothing in the machine checks a
picture.

This session checks it. Squash the rectangle flat, so that going "around" it
means walking out along a line and straight back. You must end where you
started. The formalisation now proves that it does — and it would not, if the
two backwards trips had been marked on the wrong pair of sides.

Then the same check with the rectangle squashed the other way, and a third
case: switch off one of the two rules entirely. That last one does *not* come
back to the start, and it should not — a single rule that changes as you move
sideways still twists things. That is worth knowing, because it says the
twisting has two independent sources and only one of them needs both rules.

(Confidence: 92. "Squash it flat and you must come home" is exactly
`rectangleHolonomy_width_zero`, and the one-rule case is exactly what the third
theorem says. Where it breaks: "twisting" is doing duty for curvature, which
this development still has no definition of — the third theorem separates the
two sources by *exhibiting* them, not by naming them.)

## How this connects to the mass gap

Nothing here is a step toward the gap. It is a step toward not being wrong: the
plaquette's orientation convention is the thing that makes Wilson-loop
arithmetic work, and a sign error in it would propagate silently into every
downstream area-law statement.

The one substantive connection is `rectangleHolonomy_second_component_zero`.
Yang–Mills' field strength has two terms, `∂_μ A_ν − ∂_ν A_μ` and `⁅A_μ, A_ν⁆`,
and the whole difficulty of the theory is the second. This is the arc's first
theorem that isolates the *first*: with `A₂ ≡ 0` the commutator is identically
zero and the holonomy is still generally nontrivial. Both halves are now
visible as separate phenomena, which is a prerequisite for the expansion that
will combine them.

## What should happen next

1. **The `O(ε²)` expansion.** Add differentiability to `PlanarConnection` at the
   moment it is consumed, and prove `rectangleHolonomy = 1 − S·T·F + o(ST)`.
   The two degenerate theorems are its boundary conditions.
2. **The `A₂ ≡ 0` case, expanded.** `star (gt S) · gb S` with `A₁` differentiable
   in the second coordinate should already give `1 − S·T·∂₂A₁ + o(ST)` — the
   abelian half of the expansion, with no commutator to handle. A useful
   rehearsal for the full statement.
3. **Multiplicativity under subdivision** — the interior-edge cancellation that
   makes lattice refinement work.

## Open questions

- `rectangleHolonomy_second_component_zero` reduces the holonomy to a
  discrepancy between two edge transports. Is there a closed form for that
  discrepancy short of the full expansion — a Duhamel/variation-of-constants
  formula in the second coordinate?
- The two degenerate theorems are stated at exactly `S = 0` and `T = 0`. Is
  there a continuity statement — `rectangleHolonomy(S,T) → 1` as `(S,T) → 0` —
  and does it need more than the bound `P.bd`?
- Both degenerate proofs used that opposite edges *coincide* at the degeneracy.
  For a non-rectangular region there is no such coincidence; what replaces it?

## Sorry status changes

None. Six sorry-free declarations added, all `assert_no_sorry` and
`assert_pure_kernel` guarded.

## Session audit (22 dimensions)

Manual observations:

- Full build clean: 8698 jobs, 0 errors, 10886 declarations, six linters green.
- No new imports.
- Non-vacuity: `rectangleHolonomy_second_component_zero` is deliberately *not*
  stated as "= 1" — the honest conclusion is `star (gt S) · gb S`, and the
  docstring says why claiming `1` would be false.
- Over-claiming guarded: the journal states that no expansion was attempted and
  that these are its boundary conditions, not a step toward it.
- The orientation convention introduced in s868 is now supported by a theorem
  that would fail under the alternative convention — recorded in the
  `rectangleHolonomy_width_zero` docstring so the reason survives the session.

## Files modified

```
 PhysProof/Geometry/FiberBundle/UnitaryBundleLift.lean | 120 ++++++++
```

## Activity log highlights

- `proved PlanarConnection.rectangleHolonomy_width_zero` — the convention is pinned by a theorem
- `discovery PlanarConnection.rectangleHolonomy_second_component_zero` — one component still curves
