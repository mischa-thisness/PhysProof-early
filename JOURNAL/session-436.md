# Session 436 — 2026-05-08

## Goal

Continue the s434/s435 arc. After s435 landed the shifted-orbit
construction (`AnalyticOrbit.shift` + `summable_shifted_at_half_radius`
+ `seq_one_isAnalyticVector`), session 436's incremental goal was to
re-state the existing `hasDerivAt_expOrbit_zero` in shifted-orbit form,
anticipating the general-`t` derivative target.

## What we landed

One iteration · 1 sorry-free corollary · ~5 LOC.

### Iter-1 (~5 LOC)

- **`AnalyticOrbit.hasDerivAt_expOrbit_zero_via_shift`** — derivative-at-0
  in shifted-orbit-evaluation form:
    `HasDerivAt o.expOrbit ((o.shift).expOrbit 0) 0`
  via `expOrbit_zero` on `o.shift` to rewrite `(o.shift).expOrbit 0 = o.seq 1`.

The structural insight: differentiating `expOrbit o` shifts the orbit,
i.e., `(d/dt) expOrbit o = expOrbit (o.shift)` as a function of `t`.
This restatement at `t = 0` is small but anticipates the form of the
general-`t` derivative `HasDerivAt o.expOrbit ((o.shift).expOrbit t) t`.

## What we did NOT prove

- **General-`t` derivative**: `HasDerivAt o.expOrbit ((o.shift).expOrbit t) t`
  for `‖t‖ < o.radius / 2`. The proof is multi-iteration; estimated
  ~150-300 LOC. Requires:
  1. Bound `‖expOrbit o (t+h) - expOrbit o t - h • (o.shift).expOrbit t‖
     = O(‖h‖²)` for small `h`, fixed `t`.
  2. Apply `hasDerivAt_iff_isLittleO` + the `‖h‖² · K ≤ ε · ‖h‖`
     pattern.
- **C^∞-regularity** (iterated derivatives).
- **Steps 4-5** of the Nelson retirement plan.

## What we proved

- `AnalyticOrbit.hasDerivAt_expOrbit_zero_via_shift` (corollary).

## What we advanced

- **Step 2 notation**: derivative-at-0 now expressible in shifted-orbit
  form, smoothing the path to the general-`t` derivative.

## Difficulty calibration

Predicted: short notational corollary (~5 LOC). Actual: 5 LOC. Build
clean on first try. The lemma is essentially `o.hasDerivAt_expOrbit_zero`
preceded by a `rw` of `(o.shift).expOrbit_zero`.

## What worked

- **Notational restatements anticipating the general case**: small
  corollaries that expose the structural form of an existing result
  in the language of the next target. The `via_shift` suffix names
  this pattern: same theorem, different presentation, sets up the
  generalization.

## Proof patterns discovered

- **`expOrbit_zero` lifted to derived orbits**: the simp lemma
  `o.expOrbit_zero : o.expOrbit 0 = x` applies generically to any
  `AnalyticOrbit T x`, including derived orbits like `o.shift` whose
  `x` is `o.seq 1`. This composability of simp lemmas across
  structure-derived instances is part of why the API generalizes
  smoothly.

## In plain language
Picture the function as a stack of index cards in a holder, one card per term of its power series. Finding its rate of change is like sliding every card up one slot and tossing the bottom card away, and reading the value "right at the start" then just means looking at whichever card is now on top. This session built no new machinery: it merely re-worded an old note, "the starting slope is the second card," into the equivalent "the starting slope is the top card after you slide the stack up by one" — so the wording matches the bigger sliding-stack tool they plan to assemble next.
Analogy confidence: 78/100

## How this connects to the mass gap

Same as s434/s435 — the AnalyticVector module is charter Layer 1
in-house construction, building toward Nelson's analytic-vector
criterion for essential self-adjointness of the Yang-Mills
Hamiltonian.

## Sorry status changes

None. Open count unchanged at 3 (paper-§8 permanent admissions).
Axiom count unchanged at 123. +1 sorry-free corollary; 0 new axioms.

## Audit

Build clean. Honesty self-test 5/5 detectors pass. SVG clean.

## Session audit

Short session. The cumulative s434/s435/s436 arc has now produced
~15 sorry-free lemmas/defs across ~600 LOC, all in
`AnalyticVector.lean`. Step 2 of the Nelson retirement plan has
substantial coverage: continuity surface, first derivative at 0,
shifted-orbit construction, and notational restatements.

## What should happen next

The major remaining target is the general-`t` derivative. With the
shifted orbit in place, the proof structure is well-defined but
requires substantial bound-chasing. Estimated 2-3 iterations.
