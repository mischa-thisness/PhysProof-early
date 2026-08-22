# Session 876 — 2026-08-21 (small squared, not small)

## Goal

s875 closed with the `O(ε²)` expansion blocked on **one** thing — the four-edge
cancellation — and listed as item 2 a rehearsal: the one-parameter version,
`‖g T − (1 − ∫₀ᵀ A)‖ = O(T²)`.

Every bound in this arc so far has been first order. This session produces the
first second-order one.

## What we proved

**The first Dyson step.** `norm_transport_sub_first_order_le`:

```
‖g T − (1 − ∫₀ᵀ A)‖ ≤ C · (C · M · T) · T ,     M = ‖(1 : 𝔸)‖ · exp(C·T)
```

The argument is three sessions of machinery clicking together:

* `transport_integral_form` (s875) gives `g T = 1 − ∫₀ᵀ A·g`.
* Subtracting the guess `1 − ∫₀ᵀ A` leaves `−∫₀ᵀ A·(g − 1)`, by
  `intervalIntegral.integral_sub` and `mul_sub`.
* `g` is within `O(t)` of `1` on every initial segment — s872's
  `norm_transport_sub_one_le'` applied on `[0, t]`, with `M` supplied by s873's
  `norm_transport_le_exp` on the same segment.
* So the integrand is bounded by `C · (C·M·T)` pointwise, and
  `intervalIntegral.norm_integral_le_of_norm_le_const` multiplies by the
  window length.

`O(T) × O(T) = O(T²)`. The remainder after subtracting the first-order term is
**small squared, not small**.

## What we advanced but didn't complete

**The `O(ε²)` rectangle expansion**, fifth session NOT ATTEMPTED — and the
distinction s875 drew is exactly what this session sharpens.

Here there is **one** edge, and the first-order term `∫₀ᵀ A` is subtracted *by
hand*: I wrote down the guess and measured the error. In the rectangle there
are **four** edges, each contributing its own first-order term, and nobody
subtracts them — they must **cancel against one another**, leaving the
commutator at second order. That is a statement about how four integrals over
four different segments interact, and it is still the open step.

What changed: the machinery that will *express* the cancellation now exists.
`transport_integral_form` turns each edge into an integral, and this session
shows what a second-order remainder looks like once you have it.

## What worked / what didn't

- **Applying the first-order bound on every initial segment, not just the window** — `hseg : ∀ t ∈ Icc 0 T, ‖g t − 1‖ ≤ C·M·t` is what makes the integrand's bound `O(T)` rather than `O(1)`, and it costs one `Set.Icc_subset_Icc` plus a `HasDerivWithinAt.mono`.
- **The constant bound was enough** — `‖A t · (g t − 1)‖ ≤ C·(C·M·T)` uniformly, then `norm_integral_le_of_norm_le_const`. Integrating the sharper `C²·M·t` would give the factor `1/2` and needs `intervalIntegral.integral_id`-style machinery; the `T²` order is what matters and the constant is not claimed sharp.
- **Didn't work first time: `rw [transport_integral_form hT hAc hg0, …]`** left the `hg` argument as an open goal, because `rw` with a partially applied lemma defers the remaining hypotheses. Supplying `hg` explicitly fixed it — one build cycle.
- **Three sessions of lemmas composed with no glue** — s872's `norm_transport_sub_one_le'`, s873's `norm_transport_le_exp`, s875's `transport_integral_form`, each used exactly as stated.

## Proof patterns discovered

- **Bound the error on every initial segment, then integrate** — a first-order bound at the *endpoint* gives an `O(1)` integrand and an `O(T)` conclusion; the same bound at every `t` gives an `O(T)` integrand and an `O(T²)` conclusion. The segment-wise version is where the extra order comes from.
- **Subtracting by hand is not cancellation** — this session's second-order result comes from *choosing* the first-order term to subtract. The rectangle's comes from four terms cancelling without anyone choosing. Recognising that these are different is what keeps the rehearsal from being mistaken for the performance.
- **`rw` with a partially applied lemma defers its remaining hypotheses as goals** — cheap to fix, easy to misread as a unification failure.

## Difficulty calibration

- `norm_transport_sub_first_order_le`: rated MEDIUM, actual MEDIUM — the first honest MEDIUM in this arc; the segment-wise bound `hseg` needed real setup, and one build cycle went to the `rw` slip.
- `hseg` (the initial-segment bound): rated EASY, actual MEDIUM — restricting `hg`, `hC` and `norm_transport_le_exp` to `[0,t]` is three `Set.Icc_subset_Icc` uses and the `M` has to be re-derived at `T`, not `t`.
- the integrand bound: rated TRIVIAL, actual EASY — `Set.uIoc_of_le` to get from `Ι 0 T` back to `Icc 0 T`.
- **The `O(ε²)` rectangle expansion: rated HARD, still NOT ATTEMPTED** (fifth session), now blocked on the cancellation alone.
- composing s872/s873/s875: rated MEDIUM, actual TRIVIAL — each lemma applied exactly as stated, no glue term.

Thirteenth session, and the streak finally bent: this was rated MEDIUM and was
MEDIUM. The s868 explanation predicted exactly that — the work stopped being
lookup and started being assembly, and assembly costs something.

## Literature

- **Dyson (1949), *Phys. Rev.* 75, 486** — the series from iterating `g = 1 − ∫A·g`; this is its first truncation with an explicit remainder bound.
- **Magnus (1954), *Comm. Pure Appl. Math.* 7, 649** — the exponential form; its second-order term is the commutator the rectangle expansion needs.
- **Hartman, *Ordinary Differential Equations*, Ch. III** — successive approximations and their error estimates; this is the first Picard iterate with a Grönwall-supplied constant.
- **Kobayashi & Nomizu I, §II.5** — the rectangle-commutator identity; the four-edge cancellation is its analytic content and is not this.

## Formalization insights

**`rw` with a partially applied lemma defers the rest as goals.**
`rw [transport_integral_form hT hAc hg0, …]` typechecks, rewrites, and leaves
`∀ t ∈ Icc 0 T, HasDerivWithinAt g …` as an unsolved goal at the end of the
block — which reads like a tactic failure elsewhere in the proof. Applying the
lemma fully is the fix and the habit.

**`Set.uIoc` versus `Icc` at the integral boundary.**
`intervalIntegral.norm_integral_le_of_norm_le_const` quantifies over
`Ι a b = uIoc a b`, and every hypothesis in this arc is over `Icc`.
`Set.uIoc_of_le hT` plus `⟨ht.1.le, ht.2⟩` bridges them — the third
interval-shape conversion in four sessions, after Grönwall's `Ici` and FTC's
`Ioi`.

## In plain language

Suppose you want to know where a rotation ends up after a short time. The
obvious guess is: whatever the field says at each instant, added up, applied
once. That guess is wrong, because the field acts on something that is itself
changing as you go.

This session measures how wrong. The answer is: wrong by an amount proportional
to the *square* of the time — so for a short trip the guess is not merely close,
it is close in a much stronger sense than the trip is short.

That matters because the thing this arc is really after is an effect that is
*only* visible at that second order. A statement accurate to first order cannot
see it at all. Now there is one that can — for a single edge. The rectangle,
where four such guesses have to cancel each other rather than being subtracted
one at a time, is still ahead.

(Confidence: 91. "Wrong by the square of the time" is exactly the theorem, and
"first order cannot see the effect" is exactly why it was needed. Where it
breaks: the constant in the bound carries an `exp(C·T)` that the phrase "the
square of the time" quietly drops — harmless for small `T`, and not nothing.)

## How this connects to the mass gap

The Dyson series is the object perturbative QFT computes with, and its
two-parameter second-order truncation is the plaquette expansion
`1 − a²F + O(a³)` from which the lattice Yang–Mills action is built.

This session produces the one-parameter first truncation with an explicit
remainder. It does not produce `F`, does not touch a rectangle, and bounds
nothing by an area. What it establishes is that this development can now
*state and prove* a second-order remainder at all — which every previous
session in the arc could not.

## What should happen next

1. **The four-edge cancellation** — sole blocker. Concretely: write each of the
   four edge transports via `transport_integral_form`, expand the product with
   `norm_transport_sub_first_order_le`'s remainder on each factor, and show the
   four first-order integrals cancel in pairs up to `O(S·T)`.
2. **The sharp constant** — integrating `C²·M·t` rather than bounding it by
   `C²·M·T` gives the classical `T²/2`; worth doing if any downstream statement
   needs the factor.
3. **A `t`-indexed integral form** — `∀ t ∈ Icc 0 T, g t = 1 − ∫₀ᵗ A·g`, which
   the cancellation argument will want and which follows by restricting the
   window.

## Open questions

- The four first-order terms are `∫₀ˢ A₁(σ,0)`, `∫₀ᵀ A₂(S,τ)`, `−∫₀ˢ A₁(σ,T)`,
  `−∫₀ᵀ A₂(0,τ)`. Their sum is a discrete Stokes expression, and it is `O(S·T)`
  precisely when `A` is differentiable in the transverse coordinate. Does the
  cancellation need differentiability of `A`, or only uniform continuity?
- `norm_transport_sub_first_order_le`'s constant contains `exp(C·T)`. Is the
  exponential removable for unitary lifts, where `M = 1` exactly?
- The rehearsal subtracted the first-order term by hand. Is there a formulation
  of the rectangle statement that *also* subtracts by hand — an explicit
  candidate second-order term — so the cancellation becomes a computation rather
  than a discovery?

## Sorry status changes

None. One sorry-free declaration added, `assert_no_sorry` and
`assert_pure_kernel` guarded.

## Session audit (22 dimensions)

Manual observations:

- Full build clean: 8698 jobs, 0 errors, 10902 declarations, six linters green.
- No new imports.
- Over-claiming guarded in the theorem's own docstring: it states explicitly
  that this is **not** the rectangle statement, and why — one edge subtracted by
  hand versus four edges cancelling.
- The constant is not claimed sharp; the journal says the classical `T²/2` would
  need integrating the linear bound rather than the constant one.

## Files modified

```
 PhysProof/Geometry/FiberBundle/UnitaryBundleLift.lean | 62 ++
```

## Activity log highlights

- `proved norm_transport_sub_first_order_le` — the first second-order statement in the arc
