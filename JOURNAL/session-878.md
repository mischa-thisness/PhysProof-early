# Session 878 — 2026-08-21 (the plus sign is the whole point)

## Goal

s877 landed the four-edge cancellation as a bound on `firstOrderTerm`, and
named the remaining work as **assembly**: expand the four edge transports,
bound the remainders, multiply out, collect. Two of those four edges are
*return* edges — they contribute `star` of a forward transport — and the file
had nothing about the first-order form of a `star`.

## What we proved

**`star` passes through an interval integral.** `star_intervalIntegral`:
`star (∫ₐᵇ f) = ∫ₐᵇ star (f t)`. Mathlib has no `integral_star`, but it has
`starL'`, which packages `star` as a continuous `ℝ`-linear *equivalence*
exactly when `StarModule ℝ 𝔸` and `ContinuousStar 𝔸` hold — both already in
this file's variable block — and continuous linear maps commute with the
Bochner integral (`ContinuousLinearMap.intervalIntegral_comp_comm`).

**The first-order form of a return edge.**
`norm_star_transport_sub_first_order_le`:

```
‖star (g T) − (1 + ∫₀ᵀ A)‖ ≤ C · (C·M·T) · T
```

The **plus** sign is the whole point. For anti-Hermitian `A`,
`star (1 − ∫A) = 1 − ∫ star A = 1 − ∫(−A) = 1 + ∫A`, and that sign flip on two
of the four edges is exactly where s877's pairing comes from: bottom's `−∫A₁`
meets top's `+∫A₁`, and the two collapse into a transverse difference.

**`NormedStarGroup 𝔸` is requested per theorem, not imposed.** `star` being an
isometry is needed only here; every result in this file before it holds without
the class. Putting it in the variable block would have narrowed 24 sessions of
theorems to buy one.

## What we advanced but didn't complete

**The full `O(ε²)` expansion**, seventh session. The remaining step is
unchanged and is still assembly: instantiate the four edge expansions
(`norm_transport_sub_first_order_le` twice, this session's `star` version
twice), multiply with `norm_mul4_sub_one_le`, and recognise the collected
first-order part as `PlanarConnection.firstOrderTerm`.

What this session removes is the last *missing piece* of that assembly. Every
ingredient now exists.

## What worked / what didn't

- **Looking for `star` as a linear map rather than a lemma about integrals** — `grep integral_star` in `MeasureTheory/` returns nothing; `starL'` in `Topology/Algebra/Module/Star.lean` is the packaging, and the CLM-commutes-with-integral lemma was already used inside Mathlib's own FTC proof.
- **Requesting the class on the theorem, not the section** — `[NormedStarGroup 𝔸]` sits in `norm_star_transport_sub_first_order_le`'s binders. The alternative narrows every earlier theorem in the file for the benefit of one.
- **Deriving the return-edge bound from the forward one, not re-proving it** — `star y − star z = star (y − z)` and `‖star w‖ = ‖w‖`, so the s876 estimate transfers with two rewrites once `hflip` is in hand.
- **Both declarations first attempt.** The session's work was locating `starL'`.

## Proof patterns discovered

- **When a commutation lemma is missing, look for the operation as a bundled morphism** — no `integral_star`, but `starL'` plus `ContinuousLinearMap.intervalIntegral_comp_comm` gives it in three lines.
- **Request a class on the theorem that needs it** — a class in the variable block is a hypothesis on everything above and below it, and `NormedStarGroup` would have been paid by 24 sessions of results that never use it.
- **A sign is a structural fact, not a detail** — `star (1 − X) = 1 + X` is one rewrite and it is the entire reason the four edges pair rather than accumulate.

## Difficulty calibration

- `star_intervalIntegral`: rated MEDIUM, actual EASY — first attempt once `starL'` was found; the search was the work, the proof was `simpa using h.symm`.
- `norm_star_transport_sub_first_order_le`: rated EASY, actual EASY — `hflip` then two rewrites onto s876.
- locating `starL'`: rated TRIVIAL, actual MEDIUM — `grep integral_star` returns nothing across all of `MeasureTheory/`, and the right question was "is `star` a bundled continuous linear map?" rather than "is there a lemma about `star` and integrals".
- **The full `O(ε²)` expansion: rated HARD, still NOT ATTEMPTED** (seventh session) — now with every ingredient present.
- scoping `[NormedStarGroup 𝔸]` to one binder: rated MEDIUM, actual TRIVIAL — expected a variable-block refactor, needed one instance binder.

Fifteenth session. Same shape as s877 at smaller scale: the proof was trivial
and the *search* was not, and the calibration table has no column for that.

## Literature

- **Mathlib, `Topology/Algebra/Module/Star.lean`** — `starL'`, `star` as a continuous `ℝ`-linear equivalence under `TrivialStar ℝ`; the packaging that makes the integral commutation a corollary.
- **Dyson (1949)** — the return edges are the adjoint half of the series; the sign flip is the adjoint of the first-order term.
- **Kobayashi & Nomizu I, §II.5** — reversal of a path inverts its holonomy (s870's `rectangleHolonomy_reverse`); this is the first-order shadow of that.

## Formalization insights

**Mathlib packages operations as morphisms more often than as commutation
lemmas.** There is no `integral_star`, and there does not need to be: `starL'`
plus the general "continuous linear maps commute with the Bochner integral" is
strictly more useful. The search habit that pays is *"is this operation a
bundled morphism?"* rather than *"is there a lemma about this operation and
that one?"*.

**Instance binders on a theorem, not the section, are the cheap way to widen a
file's hypotheses locally.** `[NormedStarGroup 𝔸]` in one signature costs one
line and nothing else; in the variable block it would silently attach to every
declaration in a 2600-line file.

## In plain language

Two of the four sides of the rectangle are walked backwards. Walking backwards
undoes the trip — and to first order, "undoing" means the *same* quantity with
the *opposite sign*.

That opposite sign is not bookkeeping. It is the reason the four sides pair up
instead of piling up: the bottom's contribution and the top's contribution come
with opposite signs, so what survives is their difference, and opposite sides of
a small rectangle differ by very little. Same for the other two.

This session proves the sign is really there, which needed one fact nobody had
written down here: that reflecting a running total is the same as running the
total of the reflections.

(Confidence: 91. "Opposite sign" is exactly `star (1 − X) = 1 + X` for
anti-Hermitian `X`, and "reflecting a running total" is exactly
`star_intervalIntegral`. Where it breaks: "undoing the trip" is exact for the
*whole* transport (s870) but only first-order-exact for the truncation used
here — the `O(T²)` remainder is not an undoing of anything.)

## How this connects to the mass gap

The lattice plaquette's `a¹` term vanishes because forward and backward links
contribute opposite first-order terms and adjacent plaquettes share edges. This
session is the continuum statement of the first half of that: the backward edge
contributes `+∫A` where the forward contributes `−∫A`.

Scope: one edge, first order, no rectangle, no `F`. It is the last piece of
apparatus, not a result about holonomy.

## What should happen next

1. **Assemble.** Every ingredient now exists: `transport_integral_form` (s875),
   `norm_transport_sub_first_order_le` (s876), this session's `star` version,
   `norm_mul4_sub_one_le` (s874) for the telescoping, and
   `PlanarConnection.firstOrderTerm` + `norm_firstOrderTerm_le` (s877) for the
   collected first-order part.
2. **Identify the second-order term as the commutator** — the step that
   produces `F` and closes the loop with `rectHolonomy_eq_one_of_commute`.
3. **Consider whether `NormedStarGroup` should move to the variable block**
   once more than one theorem needs it.

## Open questions

- `star_intervalIntegral` needs no `NormedStarGroup` — `starL'` is built from
  `ContinuousStar` alone. Is the isometry hypothesis in the return-edge lemma
  removable too, or is `‖star w‖ = ‖w‖` genuinely load-bearing there?
- The assembly will produce a bound with four remainder terms plus the
  first-order term. Is the resulting constant recognisable as anything, or is it
  the usual perturbative mess that only matters for its *order*?
- `norm_star_transport_sub_first_order_le` asks `∀ t, star (A t) = -A t`
  globally rather than on the window. Harmless for the planar connections here
  (their `anti₁`/`anti₂` are global), but inconsistent with the rest of the
  file's `∀ t ∈ Icc 0 T` style.

## Sorry status changes

None. Two sorry-free declarations added, both `assert_no_sorry` and
`assert_pure_kernel` guarded.

## Session audit (22 dimensions)

Manual observations:

- Full build clean: 8698 jobs, 0 errors, 10907 declarations, six linters green.
- No new imports.
- One new *class* requirement, `NormedStarGroup 𝔸`, deliberately scoped to the
  single theorem that consumes it rather than added to the variable block.
- Over-claiming guarded: the section header and the journal both state that
  this is apparatus for the assembly, not a result about holonomy.
- Cross-session hygiene: a peer seat announced an overlapping-looking arc
  mid-session; checked and confirmed no file collision, and flagged two shared-
  counter hazards (heartbeat labels, the shared git index on `main`) that had
  already produced one rejected heartbeat compose.

## Files modified

```
 PhysProof/Geometry/FiberBundle/UnitaryBundleLift.lean | 52 ++
```

## Activity log highlights

- `proved norm_star_transport_sub_first_order_le` — the plus sign is where the pairing comes from
