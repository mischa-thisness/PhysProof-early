# Session 431 — 2026-05-07

## Goal

Iter-10 of the autonomous loop. Continue Nelson retirement step 2:
with iter-9's additivity compatibility (`expOrbit_add`), the
symmetric companion is c-homogeneity (`expOrbit_smul`). Pure proof
work, no new axioms, ~30 LOC.

## What we landed

One file extended, no new axioms, one new sorry-free lemma.

**Extended `PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean`:**

- `AnalyticOrbit.expOrbit_smul` (lemma, ~25 LOC):
    For analytic orbit `o`, complex constant `c`, and `t : ℂ` inside
    `o.radius` (the smul-orbit has the same radius — single hypothesis):
        `(o.smul c).expOrbit t = c • o.expOrbit t`.
  Proof: `funext` + `smul_comm` reduces the term-wise series of
  `o.smul c` to a c-scaled version of `o`'s term-wise series.
  `HasSum.const_smul` on `o.hasSum_expOrbit` gives the c-scaled
  HasSum. `HasSum.tsum_eq` closes after `unfold expOrbit`.

Together with iter-9's `expOrbit_add`, the orbit-evolution map
`expOrbit` is now both additive and c-homogeneous — i.e. ℂ-linear
in the orbit (when the parameter `t` is inside the relevant radii).

## What we did NOT prove

- **Differentiability of `t ↦ o.expOrbit t`** (rest of step 2).
- **Derivative formula `(d/dt) expOrbit = T (expOrbit o t)`** —
  step 2's culminating identity, requires shifted-orbit construction
  + Mathlib's `HasDerivAt`-flavoured tsum calculus.
- **Steps 3-5**.

## Difficulty calibration

`AnalyticOrbit.expOrbit_smul`: rated easy, actually easy — ~20 minutes
predicted for the smul companion, mirroring iter-9's pattern; actual
~15 minutes. Mirroring iter-9 paid out;
the only difference was `smul_comm` instead of `smul_add` in the
function-equality step, and `HasSum.const_smul` instead of `HasSum.add`
in the HasSum step. Build clean on first try.

## What worked

- **Mirror-the-prior-iteration pattern.** Iter-9's `expOrbit_add`
  proof was a 4-step recipe: funext + distributivity + HasSum
  combinator + tsum_eq. Iter-10's `expOrbit_smul` follows the same
  recipe with smul-side substitutions: funext + smul_comm + 
  HasSum.const_smul + tsum_eq. The structural similarity is real,
  not accidental — both lemmas are tsum-additivity-style results
  over a structural orbit operation.
- **`HasSum.const_smul` for the c-scaled HasSum.** Mathlib's
  `HasSum.const_smul (b : γ) (hf : HasSum f a) : HasSum (b • f) (b • a)`
  is the direct API for "scaling a HasSum by a constant". Single-line
  application after the function rewrite.

## Proof patterns

- **Tsum-homogeneity over orbit-smul.** When the orbit-smul produces
  a c-scaled sequence, the tsum of the term-wise series equals
  c times the original tsum. Recipe: funext + smul_comm to commute
  scalars; HasSum.const_smul to scale the HasSum; HasSum.tsum_eq to
  close. Sibling to iter-9's tsum-additivity recipe.

## Sorry status changes

None. Open count unchanged at 3. Axiom count unchanged at 123.
+1 sorry-free lemma.

## What we proved

- `AnalyticOrbit.expOrbit_smul` — `(o.smul c).expOrbit t = c •
  o.expOrbit t` for `‖t‖` inside the radius.

## What we advanced

- Charter Layer 1: `expOrbit` is now ℂ-linear in the orbit (additive
  via iter-9 + c-homogeneous via this iter). Combined with the
  iter-3-5 vector-subspace structure on `analyticVectorSet`, the
  evolution map respects all the algebraic structure.
- Nelson retirement progress: the carrier definition + boundary
  value + ℂ-linearity in the orbit are now in place (steps within
  step 2). Differentiability in `t` remains.

## Formalization insights

The `smul_comm` step relies on `SMulCommClass ℂ ℂ H`, which holds
because ℂ acts on `H` linearly via `Module ℂ H` and ℂ is commutative.
Mathlib registers this instance globally, so `smul_comm` fires
without explicit class hypothesis.

`HasSum.const_smul` requires the codomain to be a topological
module over the scalar field. Our `H` (Hilbert space over ℂ) has
this directly via `NormedAddCommGroup` + `InnerProductSpace ℂ H`
+ `CompleteSpace H` from the file's variable declarations. No
extra class hypotheses needed.

## Literature

No new external citations. Internal references:
- AnalyticVector.lean iters 2-9 (predecessor work).
- Mathlib's `HasSum.const_smul`, `smul_comm`, `HasSum.tsum_eq`.

## In plain language
Picture a machine that carries a quantity forward through time, like a signal fading through an amplifier. This session proved that feeding in a scaled-up copy of the input (twice as much, or any complex factor c) and running the machine gives exactly the same result as running the machine first and then scaling the output by that same factor c: the time-process and the scaling knob commute. Together with the previous session's result that two inputs added together evolve to the sum of their separate evolutions, the evolution map is now known to be a straight-line, proportional transformation, respecting both scaling and adding with no cross-terms or distortion.
Analogy confidence: 80/100

## Open questions

- **Should differentiability come next?** Step 2 of the Nelson
  retirement is mostly about differentiability of `t ↦ expOrbit o t`.
  The orbit-side ℂ-linearity (iters 9-10) is auxiliary; the
  derivative formula is the load-bearing piece. Mathlib's
  `HasFPowerSeriesAt` framework might provide a clean entry point —
  worth investigating before attempting a manual `HasDerivAt`
  proof. Estimated ~80 LOC for the derivative; ~150 LOC if Mathlib's
  power-series API doesn't fit and we need a manual epsilon-delta.

## Audience

What this iteration built: scaling an analytic vector by a complex
constant and evolving it equals scaling the evolution by the same
constant. Combined with iter-9's additivity, the evolution map
behaves linearly with respect to the orbit's vector-space structure.

This is the algebraic-structure half of Nelson's setup: the
analytic-vector core is a complex linear subspace (iter-3-5), and
the time-evolution map preserves that structure (iter-9-10). What
remains for step 2 is the differentiability — the analytical half.

## Reference

- Commit: this iteration's commit (see git log).
- Modified: `PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean`.
- Build: `lake build` clean on first try.
- File now: 1 axiom + 1 structure + 6 defs + 15 lemmas (one new),
  ~615 LOC, sorry-free.
