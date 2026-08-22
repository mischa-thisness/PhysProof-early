# Session 873 — 2026-08-21 (bound the wind, not the traveller)

## Goal

s872 landed the first-order transport bound `‖g T − 1‖ ≤ K·T` and its
convenience form, which needed a bound `M` on the lift itself as a hypothesis.
A caller has a bound on the *coefficient* — that is what a `PlanarConnection`
carries — and no reason to have one on the lift.

The s872 journal listed the fix as item 3: a uniform `M` via Grönwall. This
session lands it.

## What we proved

**Grönwall at the algebra grade.** `norm_transport_le_exp`: from
`‖g′ t‖ = ‖A t · g t‖ ≤ C‖g t‖` and nothing else,
`‖g t‖ ≤ ‖g 0‖ · Real.exp (C · t)` on `[0, T]`.

Two details worth the space:

* **`‖g 0‖`, not `1`.** A `NormedRing` need not be a `NormOneClass`, so
  `‖(1 : 𝔸)‖` is not `1` in general and writing `1` would be a false statement
  in exactly the generality this file works in. Every lift in this arc starts
  at `1`, so the two agree in every use — which is why stating it honestly
  costs one symbol and nothing else.
* **The right-derivative conversion.** Mathlib's
  `norm_le_gronwallBound_of_norm_deriv_right_le` wants
  `HasDerivWithinAt f (f' x) (Ici x) x` for `x ∈ Ico a b`, and this arc's
  hypotheses are within-`Icc`. `mono_of_mem_nhdsWithin` plus
  `Icc_mem_nhdsGE_of_mem` supplies it: a within-`[0,T]` derivative at a point
  of `[0,T)` *is* a right derivative there.

**The `M` hypothesis is gone.**
`norm_transport_sub_one_le_of_coefficient`: with only `‖A t‖ ≤ C` on the
window,
`‖g T − 1‖ ≤ C · (‖(1 : 𝔸)‖ · exp(C·T)) · T`.

## What we advanced but didn't complete

**The `O(ε²)` expansion**, unchanged from s872 and for the same two reasons:
the second-order remainder needs the integral form of the ODE, and the area
bound needs the four-edge cancellation that an additive product bound cannot
see. This session removed a *hypothesis*, not either obstruction.

## What worked / what didn't

- **Reading the hypothesis Mathlib's lemma actually wants** — `Ico`-indexed *right* derivatives, not within-`Icc` ones; the conversion was already in `HorizontalLiftPicard`'s uniqueness proof, so the technique was a lookup rather than a discovery.
- **Refusing to write `1` for `‖(1 : 𝔸)‖`** — the statement would have been shorter, wrong in general, and right in every case this arc uses, which is the worst combination.
- **Landing an ingredient rather than the theorem** — `norm_transport_sub_one_le_of_coefficient` is the s872 bound with a hypothesis discharged; that is a real improvement to a usable lemma and is not progress on the expansion, and the journal says which is which.
- **Both declarations compiled on the first attempt.** The `mul_le_mul_of_nonneg_left` chain on `exp(C·t) ≤ exp(C·T)` needed `0 ≤ C` as an explicit hypothesis — which is honest: for negative `C` the bound is not monotone in `t`.

## Proof patterns discovered

- **Discharge the hypothesis the caller cannot supply** — a bound on the *lift* is not something a `PlanarConnection` carries; a bound on the coefficient is. Grönwall converts one into the other, and that conversion is the whole value of the session.
- **Match the derivative's *set* to the lemma's, not just its value** — `Icc`, `Ici`, `Ico` are three different hypotheses about the same derivative, and Mathlib's ODE lemmas are indexed by which one they want.
- **A shorter statement that is true in every use and false in general is worse than the honest one** — `‖(1 : 𝔸)‖` costs one symbol and removes a `NormOneClass` assumption nobody would have noticed was missing.

## Difficulty calibration

- `norm_transport_le_exp`: rated MEDIUM, actual EASY — first try; the only real step was the right-derivative conversion, and `HorizontalLiftPicard` had already solved it.
- `norm_transport_sub_one_le_of_coefficient`: rated EASY, actual EASY — one monotonicity of `exp` and s872's lemma.
- **The `O(ε²)` expansion: rated HARD, still NOT ATTEMPTED.**
- the right-derivative conversion: rated MEDIUM, actual TRIVIAL — `HorizontalLiftPicard` had it already.
- `‖(1 : 𝔸)‖` generality: rated TRIVIAL, actual TRIVIAL — predicted a `NormOneClass` fight, actual none, because the honest statement never needed the class.

Tenth session. The structural/analytic split from s868 continues to hold:
Grönwall was *available* analysis, so applying it was easy; the expansion needs
analysis that is not on the shelf, and it stays open.

## Literature

- **Grönwall (1919), *Ann. of Math.* 20, 292–296** — the inequality, applied here through Mathlib's `gronwallBound` with `ε = 0`.
- **Hartman, *Ordinary Differential Equations*, Theorem III.1.1** — the linear growth estimate `‖g(t)‖ ≤ ‖g(0)‖e^{Ct}`; this is that statement for a Banach-algebra-valued equation.
- **Magnus (1954)** — still the shape of the expansion that is missing.
- **Kobayashi & Nomizu I, §II.3** — the lift's existence and uniqueness, already in hand (s867); this adds the quantitative growth the expansion will need.

## Formalization insights

**Mathlib's ODE lemmas are indexed by the derivative's *set*.**
`HasDerivWithinAt f f' (Icc a b) x`, `(Ici x) x` and `(Ico a b) x` are three
different hypotheses, and Grönwall wants the middle one on `Ico a b`. The
bridge — `(hg x _).mono_of_mem_nhdsWithin (Icc_mem_nhdsGE_of_mem hx)` — reads
as bookkeeping and is genuinely the only content in the translation.

**`NormOneClass` is not implied by `NormedRing`, and it is easy to forget.**
Writing `‖g t‖ ≤ exp (C * t)` would have compiled if `g 0 = 1` were rewritten
carelessly with a `simp` that assumed `‖(1 : 𝔸)‖ = 1`. It does not. The version
with `‖g 0‖` is both more general and impossible to get wrong.

## In plain language

Last session's bound on how far a transport can drift needed two numbers: how
strong the field is, and how big the transport itself can get. The second is an
awkward thing to ask for — nobody hands you that.

This session removes it. There is a classical inequality that says: if a thing
grows at a rate proportional to its own size, it grows at most exponentially.
Apply it here and the size of the transport is controlled by the strength of
the field alone.

So the bound now asks only for what a caller actually has.

(Confidence: 94. "Grows at a rate proportional to its size ⟹ at most
exponential growth" is exactly Grönwall and exactly what was applied. Where it
breaks: the constant in front is the norm of the identity element, which in
ordinary arithmetic is `1` but in this generality need not be — a wrinkle the
metaphor has no room for and the Lean statement keeps.)

## How this connects to the mass gap

Nothing directly. This is infrastructure for the expansion, which is the step
that would relate holonomy to curvature — and curvature is what the Yang–Mills
action integrates.

The one thing worth noting is that the estimate is *uniform in the algebra*: it
holds for any normed star algebra, so it will apply unchanged to `su(N)`-valued
connections when this arc gets there, with no C*-specific hypothesis and no
`NormOneClass`.

## What should happen next

1. **Banach-valued FTC for the lift** — `g t = 1 − ∫₀ᵗ A·g`. Every second-order
   estimate goes through it, and it is now the only missing ingredient that is
   *ordinary* analysis rather than a genuinely new argument.
2. **The `O(ST)` cancellation** — still the real content of the expansion.
3. **The rectangle corollary** — with `norm_transport_sub_one_le_of_coefficient`
   and `norm_mul_sub_one_le`, an explicit `O(S+T)` bound on the rectangle
   holonomy is now three lines. Worth landing *as an `O(S+T)` bound*, clearly
   labelled, so the gap to `O(ST)` is a stated quantity rather than an absence.

## Open questions

- Is the exponential factor removable? For a *unitary* lift in a C*-algebra
  `‖g t‖ = 1` exactly, so the bound would be `C · T` with no exponential — at
  the cost of a `CStarRing` hypothesis this file does not currently carry.
- `norm_transport_le_exp` needs no positivity of `C`; the corollary needs
  `0 ≤ C` only to make `exp(C·t) ≤ exp(C·T)`. Is there a formulation that
  avoids the hypothesis by bounding at `t` rather than `T`?
- Does the same Grönwall argument give a *difference* bound — `‖g₁ t − g₂ t‖`
  for two coefficients — which is the stability statement a perturbative
  expansion would actually consume?

## Sorry status changes

None. Two sorry-free declarations added, both `assert_no_sorry` and
`assert_pure_kernel` guarded.

## Session audit (22 dimensions)

Manual observations:

- Full build clean: 8698 jobs, 0 errors, 10899 declarations, six linters green.
- No new imports.
- Over-claiming guarded: the calibration table records the expansion as HARD /
  NOT ATTEMPTED for the second session running, and the journal states that a
  hypothesis was removed rather than an obstruction.
- Generality preserved deliberately: `‖g 0‖` rather than `1`, so no
  `NormOneClass` assumption is smuggled in.

## Files modified

```
 PhysProof/Geometry/FiberBundle/UnitaryBundleLift.lean | 55 ++++
```

## Activity log highlights

- `proved norm_transport_le_exp` — bound the wind, not the traveller
