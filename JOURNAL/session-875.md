# Session 875 — 2026-08-21 (the odometer is the sum of the speeds)

## Goal

Four sessions running, "Banach-valued FTC for the lift — `g t = 1 − ∫₀ᵗ A·g`"
has been item 1 in *what should happen next*, with the same justification each
time: every second-order estimate goes through the integral form, because that
is where "subtract the leading term and bound the remainder" stops being a
wish and becomes an operation.

It was listed as the one remaining piece of **ordinary** analysis. This session
lands it.

## What we proved

**The integral form of the transport equation.** `transport_integral_form`:
for a continuous coefficient `A` on `[0, T]` and a lift `g` from `1`,

```
g T = 1 − ∫ t in 0..T, A t · g t
```

The fundamental theorem of calculus at the Bochner-integral grade a Banach
algebra supports. Three pieces:

* **Integrability** — `A` is continuous by hypothesis, `g` is continuous
  because it is differentiable (`HasDerivWithinAt.continuousOn`), so the
  product is continuous on `[0, T]` and `ContinuousOn.intervalIntegrable`
  applies once `Set.uIcc_of_le` normalises the interval.
* **The derivative's set** — Mathlib's
  `integral_eq_sub_of_hasDeriv_right_of_le` wants `HasDerivWithinAt f _ (Ioi x) x`
  on the *open* interval; this arc carries `(Icc 0 T)`. The bridge is the same
  `mono_of_mem_nhdsWithin` + `Icc_mem_nhdsGE_of_mem` step Grönwall needed in
  s873, then `Ioi_subset_Ici_self`.
* **The sign** — FTC gives `∫ (−A·g) = g T − g 0`; `intervalIntegral.integral_neg`
  and `g 0 = 1` rearrange it, with `linear_combination (norm := module)` doing
  the additive step in a module where `ring` does not apply.

## What we advanced but didn't complete

**The `O(ε²)` expansion**, fourth session recorded as NOT ATTEMPTED — but the
reason has changed, and that is the session's real content.

s872–s874 listed **two** obstructions: the second-order remainder needed the
integral form, and the area bound needed the four-edge cancellation. The first
is now gone. What remains is the cancellation alone: the four edges of a
rectangle each contribute an `O(S)` or `O(T)` error and the truth is `O(S·T)`,
and no amount of ordinary analysis produces that — it is a statement about how
the four edge integrals interact, which is Stokes' theorem in disguise.

So the honest status is: the prerequisites are complete, and the theorem is
still open for a reason that is specific rather than generic.

## What worked / what didn't

- **Reusing s873's derivative-set bridge** — `mono_of_mem_nhdsWithin` + `Icc_mem_nhdsGE_of_mem` was written for Grönwall's `Ici` hypothesis; FTC wants `Ioi`, which is one `mono Set.Ioi_subset_Ici_self` further. The second use cost nothing because the first had found the technique.
- **`linear_combination (norm := module)` for the additive rearrangement** — `g T − 1 = −∫` to `g T = 1 − ∫` is trivial arithmetic in a module and `ring` does not apply there; the `module` normaliser does.
- **Continuity came free from differentiability** — `HasDerivWithinAt.continuousOn hg` supplies `ContinuousOn g (Icc 0 T)` with no extra hypothesis, so `transport_integral_form` asks only for continuity of `A`.
- **First attempt, no build cycle lost.** Twelfth session; the structural/analytic split from s868 held again, and this was *available* analysis rather than new analysis.

## Proof patterns discovered

- **A technique found for one lemma is worth checking against the next lemma's hypotheses** — Grönwall wanted `Ici`, FTC wants `Ioi`, and the same `mono_of_mem_nhdsWithin` step served both with one extra `mono`.
- **Distinguish "prerequisite missing" from "idea missing" in the open-problem note** — for three sessions the expansion had two blockers of different kinds; saying which one is which is what makes the remaining one actionable.
- **`ring` is for rings, `module` is for modules, and the additive step in a Banach algebra is the latter** — the same distinction that bit in s872 (`ring` on a noncommutative identity), in a different disguise.

## Difficulty calibration

- `transport_integral_form`: rated MEDIUM, actual EASY — first try; the only friction was locating `integral_eq_sub_of_hasDeriv_right_of_le` and noticing it wants `Ioi` rather than `Ici`.
- the integrability side condition: rated MEDIUM, actual TRIVIAL — `ContinuousOn.intervalIntegrable` after `Set.uIcc_of_le`.
- the sign rearrangement: rated TRIVIAL, actual EASY — `ring` fails in a module; `linear_combination (norm := module)` was the second thing tried.
- **The `O(ε²)` expansion: rated HARD, still NOT ATTEMPTED** (fourth session) — but now blocked on **one** thing rather than two.
- reusing s873's `mono_of_mem_nhdsWithin` bridge: rated EASY, actual TRIVIAL — one extra `mono Set.Ioi_subset_Ici_self`.

Twelfth consecutive session where the analytic step was cheaper than rated,
and the pattern's explanation is unchanged since s868: the hard analysis is
either already in Mathlib or already in this repository, and finding it is not
the same as doing it. The cancellation is the first thing in this arc that is
in neither place.

## Literature

- **Bochner (1933)** — the vector-valued integral this uses; Mathlib's `intervalIntegral` over a `CompleteSpace` normed space.
- **Dyson (1949), *Phys. Rev.* 75, 486** — the series obtained by iterating exactly this integral form; the expansion this arc wants is its second-order truncation in two parameters.
- **Magnus (1954)** — the exponential form of the same iteration, whose second term is the commutator.
- **Kobayashi & Nomizu I, §II.5** — the rectangle-commutator identity; the missing cancellation is its analytic content, and is a discrete Stokes' theorem.

## Formalization insights

**Mathlib's FTC family is indexed by the derivative's set, like its ODE
family.** `integral_eq_sub_of_hasDerivAt` (two-sided), `_of_hasDeriv_right`
(`Ici`), `_of_hasDeriv_right_of_le` (`Ioi` on the open interval): three lemmas,
three hypotheses about the same derivative. This is the second time in three
sessions that the whole translation cost was picking the right member of such a
family and converting the derivative's set.

**`ContinuousOn.intervalIntegrable` needs `uIcc`, not `Icc`.** One
`Set.uIcc_of_le hT` bridges them, and the hypothesis is otherwise identical —
easy to miss because the error is an unsolved goal about an interval rather
than about integrability.

## In plain language

If you know how fast something was going at every moment, you know how far it
travelled: the total is the sum of the speeds along the way. That is the
fundamental theorem of calculus, and this session writes it down for the
objects this arc studies — where "how fast" is a matrix-valued rule and "how
far" is a rotation.

It sounds like a formality, and it is the thing everything else was waiting
for. As long as the endpoint is only characterised by *solving an equation*,
you cannot subtract anything from it. Once it is written as one-minus-an-
integral, you can subtract the obvious first guess and ask how big the leftover
is — which is what the remaining open question needs.

That question is now the *only* thing left: four edges each contribute an
error, they partly cancel, and how much they cancel is not something ordinary
calculus tells you.

(Confidence: 92. "The total is the sum of the speeds" is exactly the theorem,
and "you cannot subtract from an implicit characterisation" is exactly why it
was the prerequisite. Where it breaks: the integral here is of `A·g`, which
still contains the unknown `g` — so it is not a formula for `g T` so much as a
fixed-point equation, and the metaphor makes it sound more explicit than it is.)

## How this connects to the mass gap

The Dyson series — iterate `g = 1 − ∫A·g` — is how perturbative QFT computes
anything, and its two-parameter second-order truncation is the plaquette
expansion `1 − a²F + O(a³)` that defines the lattice Yang–Mills action.

The honest position: this session supplies the equation the iteration starts
from. It does not iterate it, does not truncate it, and produces no `F`. What
it changes is that the remaining gap between this development's holonomy and an
action is now a single identified step rather than a list.

## What should happen next

1. **The `O(S·T)` cancellation** — now the sole blocker. Concretely: iterate
   `transport_integral_form` once to get `g T = 1 − ∫A + ∫∫A·A`, then show the
   four edge contributions to the rectangle cancel at first order, leaving the
   commutator at second.
2. **A first-order Dyson step** as its own lemma —
   `‖g T − (1 − ∫₀ᵀ A)‖ ≤ C²·M·T²/2` — which is the one-parameter version of
   the same idea and a good rehearsal.
3. **Instantiate `norm_mul4_sub_one_le` at the four edges** — unchanged, still
   assembly, still needs `‖star x‖ = ‖x‖` (a `NormedStarGroup` hypothesis this
   file does not carry).

## Open questions

- Does the `star` on the two return edges cost a `NormedStarGroup` hypothesis,
  or is there a route through unitarity that avoids it? Every transport here is
  unitary, and in a C*-algebra `‖star x‖ = ‖x‖` is automatic — but this file is
  deliberately more general than C*.
- Iterating the integral form once gives a double integral over a simplex. Does
  Mathlib have the simplex-domain machinery, or is the second-order remainder
  better bounded directly by Grönwall on `g − (1 − ∫A)`?
- The integral form is stated at the endpoint `T`. Is the `t`-indexed version
  (`∀ t ∈ Icc 0 T`) needed for the iteration, and does it follow by
  restricting the window or does it need re-proving?

## Sorry status changes

None. One sorry-free declaration added, `assert_no_sorry` and
`assert_pure_kernel` guarded.

## Session audit (22 dimensions)

Manual observations:

- Full build clean: 8698 jobs, 0 errors, 10901 declarations, six linters green.
- No new imports — the interval-integral machinery was already reachable.
- Over-claiming guarded: the expansion is recorded NOT ATTEMPTED for a fourth
  session, and the journal is explicit that what changed is the *number* of
  blockers (two → one), not their difficulty.
- The plain-language section flags that the integral still contains the unknown
  `g`, so `transport_integral_form` is a fixed-point equation rather than a
  closed formula — the metaphor's failure mode, stated.

## Files modified

```
 PhysProof/Geometry/FiberBundle/UnitaryBundleLift.lean | 40 ++
```

## Activity log highlights

- `proved transport_integral_form` — the odometer is the sum of the speeds; the ordinary analysis is done
