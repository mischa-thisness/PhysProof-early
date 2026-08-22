# Session 882 — 2026-08-21 (ship it with the batteries in)

## Goal

s881 landed the `O(ε²)` expansion with the four edge remainders `r` and
first-order sizes `m` as *hypotheses*. That is the right factoring for the
theorem and the wrong one for a caller, who has a `PlanarConnection` and four
lifts and no reason to have computed either constant.

s880's lesson was that a statement whose shape is invisible has lost something
its truth value does not record. The same applies to a statement whose
constants a caller cannot supply.

## What we proved

**Each edge's first-order term is bounded by `P.bd · ε`.**
`norm_edge_integral_le`: the pointwise coefficient bound integrated over a
window of length `ε`, via `intervalIntegral.norm_integral_le_of_norm_le_const`.

**The `O(ε²)` bound on a square, from the connection alone.**
`norm_squareHolonomy_sub_one_le`: with `m = P.bd · ε` and `r` the s876/s878
remainder at window `ε`, every term of the `prodErr` tower is a product of two
of them — `O(ε²)` or smaller — and `norm_firstOrderTerm_le`'s `2·L·ε²` is
second order by construction. The caller supplies four lifts and their ODEs;
the constants come from `P.bd`.

**Squares rather than general rectangles**, deliberately: uniformising `r` and
`m` across two different side lengths means carrying `max S T` through six
places for no gain. The `O(ε²)` statement *is* about squares; the
general-rectangle version is s881's, with the constants supplied by hand.

## What we advanced but didn't complete

**Identifying the second-order term as `−ε²·F`** — unchanged from s881 and the
next real step. It needs *equalities* with `o(·)` remainders rather than
bounds: the `mA·mB` slots of `prodErr` have to be computed, not just bounded,
and `firstOrderTerm` has to be expanded to `−ε²(∂₂A₁ − ∂₁A₂)` under a
differentiability hypothesis `PlanarConnection` deliberately does not carry
(s868).

That is a bigger job than anything in this arc so far, and calling it "next"
is not the same as calling it close.

## What worked / what didn't

- **`exact_mod_cast` for the `ℝ≥0`-to-`ℝ` coefficient bounds** — the `_admissible` lemmas give `‖·‖₊ ≤ P.bd` in `ℝ≥0` and the integral bound wants `‖·‖ ≤ (P.bd : ℝ)`; one cast per edge.
- **`rw [norm_neg]` for the two return-edge sizes** — `m` bounds `‖−∫ P.right ε‖`, which is `‖∫ P.right ε‖`.
- **Writing the constants out in the signature rather than hiding them in a `let`** — the statement is long and the length is honest: a reader can see that `r` is `C²‖1‖e^{Cε}ε²` and `m` is `Cε` without unfolding anything.
- **First attempt.** Twentieth session; the work was choosing squares over rectangles.

## Proof patterns discovered

- **A theorem whose constants the caller cannot supply is half-shipped** — the same category as s880's forty-term expression: correct, and not yet usable. The wrapper is not a convenience, it is the other half of the delivery.
- **Specialise to the case the headline is about** — `S = T = ε` costs no generality that anyone wanted (s881 covers rectangles) and removes six `max S T` occurrences.
- **Long signatures are honest when the length is the constants** — hiding `C²‖1‖e^{Cε}ε²` behind a `let` would make the statement shorter and its order invisible.

## Difficulty calibration

- `norm_edge_integral_le`: rated TRIVIAL, actual TRIVIAL — one `norm_integral_le_of_norm_le_const` and an `abs_of_nonneg`.
- `norm_squareHolonomy_sub_one_le`: rated EASY, actual EASY — four `exact_mod_cast`s, two `norm_neg`s, one application of s881.
- writing the signature: rated TRIVIAL, actual MEDIUM — the constants appear eight times and every one has to match s881's shape exactly or the `exact` fails with a wall of `prodErr`.
- **Identifying the second-order term as `−ε²F`: rated HARD, NOT ATTEMPTED.**
- choosing squares over rectangles: rated TRIVIAL, actual EASY — predicted a `max S T` refactor, and specialising removed the need for one entirely.

Twentieth session. The `O(ε²)` arc's *usable* form is now in; the
identification is a new arc and I am rating it HARD without the false modesty
of calling it "next".

## Literature

- **Wilson (1974)** — the plaquette at lattice spacing `a`; the square case is the one the lattice uses, which is why specialising is not a loss.
- **Kobayashi & Nomizu I, §II.5** — the rectangle-commutator identity; identifying the second-order term is its other half.
- **Magnus (1954), Dyson (1949)** — the resummations in which the second-order term is computed rather than bounded.

## Formalization insights

**`ℝ≥0` bounds and `ℝ` bounds are one `exact_mod_cast` apart, and the cast has
to happen at the statement boundary.** `PlanarConnection.bd : ℝ≥0` is the right
type for a norm bound in the structure, and `intervalIntegral`'s bounds are
`ℝ`-valued. Casting once per edge at the point of use is cleaner than making
the structure carry an `ℝ` bound and re-proving non-negativity everywhere.

## In plain language

Last session proved the result and left two numbers for the reader to work out:
how big each side's effect is, and how big the leftover is. Both are computable
from the connection, and neither is something a reader wants to compute.

This session works them out. The theorem now takes a field, a square of side
`ε`, and four paths around it, and hands back a bound — with every constant
written in terms of things the field already carries.

Same result, delivered.

(Confidence: 95. "Same result with the constants filled in" is exactly what
the theorem is. Where it breaks: "four paths" glosses that the caller still
has to *produce* the four lifts and prove they solve the edge equations —
existence is s867's theorem, but instantiating it is still work.)

## How this connects to the mass gap

The lattice uses squares. A plaquette is a square of side `a`, and the action
sums `1 − Re tr U_p` over them. The bound this session ships is exactly the
per-plaquette estimate that makes that sum second order in `a`, with the
constants in terms of the connection's own bound.

Scope unchanged from s881: bounded, not identified; no `F`; no action.

## What should happen next

1. **Identify the second-order term** — the new arc, rated HARD.
2. **Multiplicativity under subdivision** — the interior-edge cancellation that
   would let many small squares compose into a large one, which is what a
   continuum limit needs.
3. **Instantiate at `constPlanar quatI quatJ`** with `ε = π/2` and compare the
   bound against the exact answer `−1` (s865) — a numeric sanity check that the
   budget is not absurdly loose.

## Open questions

- How loose is the bound? The quaternion square is the one case with an exact
  answer, and `‖−1 − 1‖ = 2` against a bound involving `e^{Cε}` at `C = 1`,
  `ε = π/2` would say something about whether the `prodErr` tower is usable or
  merely true.
- The four lift hypotheses are still four `HasDerivWithinAt` families. Would a
  bundled "square holonomy data" structure make this usable at one binder, or
  is that premature packaging of the kind s868 declined?
- `norm_edge_integral_le` takes `∀ t, ‖f t‖ ≤ P.bd` globally. The edges satisfy
  it globally (the structure's `bd₁`/`bd₂` are global), but the window-local
  version would be strictly more general — is the global form load-bearing
  anywhere, or is it just what was convenient?

## Sorry status changes

None. Two sorry-free declarations added, both `assert_no_sorry` and
`assert_pure_kernel` guarded.

## Session audit (22 dimensions)

Manual observations:

- Full build clean: 8700 jobs, 0 errors, 11023 declarations, six linters green.
- No new imports.
- Over-claiming guarded: the journal restates that the second-order term is
  bounded and not identified, and rates the identification HARD / NOT ATTEMPTED
  rather than describing it as imminent.
- Cross-session hygiene: two peer seats active. Ran the post-commit sweep check
  on s881 and found it had carried the third seat's in-flight dashboard work
  (`client-app.js` +87, `dashboard-mobile-audit.js` +6, both pure additions,
  nothing lost); relayed the commit sha to them so they would not read "nothing
  to commit" as the work having vanished. Accepted their proposed gate: from
  this close-out on, hold the cycle until `git status --short` is free of
  `dashboard/` and `tests/`.

## Files modified

```
 PhysProof/Geometry/FiberBundle/UnitaryBundleLift.lean | 72 ++
```

## Activity log highlights

- `proved PlanarConnection.norm_squareHolonomy_sub_one_le` — the O(ε²) bound with its batteries in
