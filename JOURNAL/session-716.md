# Session 716 — 2026-07-13 (autonomous loop iteration 3: the calculus in the mirror)

## Goal

Loop iteration 3 (cold start after yielding to the concurrent s715 and
confirming 17h of quiescence; Mischa: "continue the loop"). Target per the
s714 journal's #1 next-step and the briefing objective's charter-brick
primary: open the spectral-functional-calculus road on the CPT ladder —
the single mathematical gate left after s714 — as far as it goes without
the open wiring decision.

**Outcome:** the brick landed on the second error-fix —
`AntiunitaryFunctionalCalculus.lean` (~230 LOC, sorry-free): the
antiunitary conjugation of the in-house bounded functional calculus,
culminating in the Streater–Wightman commutation step at PVM level. Also:
the s713 RSI fixes verified across a cold start (briefing −18.7%, zero
gap-detector re-alarms, and the overdue-metric ACTION block prompted its
own measurement — pexp-713-03 recorded IMPROVED).

## What we proved

- **Scoping discovery first:** the in-house bounded functional calculus
  *already exists* — `ProjectionValuedMeasure.integralBounded`
  (PVMIntegration.lean, ~4300 lines) with additivity, scalar,
  multiplicativity, adjoint, and step-approximation convergence. The
  s659 plan's "blocked on the functional calculus" under-weighted this:
  what's missing is the *operator tie* `E(S) = 1_S(P₀)`, not the
  calculus over a PVM. That reframing made this brick one session.
- **`stepApprox_congr_proj` / `_congr_fun` + `integralBounded_congr_proj`
  / `_congr_fun`** — the bounded integral depends on the PVM only
  through its projections, and on the integrand only pointwise. Pure
  limit transport (`tendsto_nhds_unique` over shared step sums); useful
  far beyond this arc.
- **`stepApprox_conj`** (axiom-clean): Θ(Sₙ(E,f)(Θx)) = Sₙ(ΘEΘ, f̄)(x) —
  antilinearity conjugates each Riemann coefficient, `conjProj` absorbs
  each projection.
- **`conjCLM_integralBounded`**: **Θ(∫f dE)Θ = ∫f̄ d(ΘEΘ)** for bounded
  measurable f — the termwise identity passed through the limit along
  the isometry's continuity.
- **`commutes_integralBounded_of_fixed`**: on a conjugation-fixed PVM,
  **Θ commutes with ∫f dE for every real-valued bounded measurable f**
  — no real bounded Borel function of the energy can tell the
  antiunitary symmetry acted. The real-indicator instance is exactly
  the spectral-window commutation the CPT mass-gap wall consumes
  (Streater & Wightman Thm 4-4).

## What we advanced but didn't complete

- `cpt_preserves_mass_gap` remains an honest sorry, unchanged and now
  maximally exposed: everything downstream of "intertwining ⟹ PVM
  fixity" is a genuine theorem chain (s711 reduction + s714 bridge +
  s716 calculus). The rung itself needs (a) prop-2026-06-15-002 (open
  decision, 28d) and (b) the spectral-theorem construction tying
  `E(S) = 1_S(P₀)` (charter build).

## What worked / what didn't

- **Worked: reading the substrate before pricing the gap.** The plan doc
  said "blocked on the functional calculus"; five minutes of API survey
  showed 4300 lines of calculus already built, shrinking a "multi-session
  build" to a one-session conjugation layer. Same lesson as "empty is
  never a trustworthy label," in the positive direction: *blocked* is
  never a trustworthy label either — re-measure the referent.
- **Didn't (then did): `let`-bindings block bare `rw`.** `stepApprox`'s
  body has `let N/ik/val`; inside `Finset.sum_congr` a bare `rw [h]`
  can't find the pattern under the unreduced lambda — `simp only [h]`
  zeta-reduces first. Two of three build errors were this one class.

## Proof patterns discovered

- **`limit-transport-congruence`**: any function of a PVM defined as a
  limit of step sums inherits congruence in (proj, integrand) for free
  via `funext` on the sequence + `tendsto_nhds_unique`. No epsilon
  management; the two `integralBounded_congr_*` lemmas are 6 lines each.
- **`let-vs-rw`**: `unfold` keeps `let`s; under a binder they hide rewrite
  patterns from `rw` but not from `simp only` (zeta). Cheaper than
  restructuring the definition.

## Difficulty calibration

- Self-estimate at scoping: MEDIUM (limit arguments). Actual: EASY-MEDIUM
  — 3 build iterations, ~40 min, because the convergence lemmas
  (`integralBounded_tendsto_stepApprox_meas`) were exactly the right
  shape. The walls-fall-to-bricks pattern holds for the third
  consecutive iteration.

## Literature

- Streater, R.F. & Wightman, A.S., *PCT, Spin and Statistics, and All
  That*, Thm 4-4 — the commutation of CPT with spectral projections.
- Reed, M. & Simon, B., *Methods of Modern Mathematical Physics I*,
  VII.2 (spectral integral convergence — the in-house `integralBounded`'s
  cited backbone), VIII.4 (Stone; the remaining rung).
- Conway, J.B., *A Course in Functional Analysis*, IX-X — bounded Borel
  functional calculus as limits of simple functions over a spectral
  measure (the construction shape `stepApprox` mirrors;
  [overview](https://en.wikipedia.org/wiki/Borel_functional_calculus)).

## Formalization insights

The theorem "Θ commutes with f(P₀) for real f" is usually proved *through*
the operator (conjugate the generator, invoke uniqueness of the calculus).
At PVM level it needs none of that: the calculus is a limit of sums in
which each term carries one projection and one scalar, and the antiunitary
splits cleanly across both — conjugating the scalar (antilinearity) and
sandwiching the projection (s714's `conjProj`). Real-valuedness enters at
exactly one point: `f̄ = f` collapses the conjugated integrand. The
operator-free route is both shorter and more honest about where each
hypothesis bites.

## In plain language

Yesterday we proved the CPT mirror respects each individual measuring
prism on the energy dial. Today we proved it respects the *entire
catalogue of gauges* you can build from those prisms — every window
readout, every clamped average, every bounded real-valued meter — all at
once: if the raw prisms are mirror-symmetric, then no real gauge built
from them can detect the mirror. The one complex subtlety is honest: a
gauge with complex readings picks up a phase-flip in the mirror, which is
why the theorem asks for real-valued gauges — and real gauges are exactly
what physics measures.

Analogy confidence: 83/100
Breaks down where: "catalogue of gauges" suggests finitely many dials;
the theorem quantifies over all bounded measurable functions, and the
limit construction (Riemann-type sums refining dyadically) has no
kitchen-scale counterpart.

## How this connects to the mass gap

Third consecutive brick on the `cpt_preserves_mass_gap` road (Yang-Mills
pillar): the wall's conjunct needs Θ to fix the window `E([Δ,Δ+ε])`, and
that window's indicator is a real bounded Borel function — this session's
corollary delivers the commutation for ALL of them at once, given PVM
fixity. The ladder now reads: intertwining ⟹ **[missing rung]** ⟹ fixity
⟹ (s714) commutation ⟹ (s711) window stability ⟹ the lightest glueball
is its own CPT conjugate. One rung, two named prerequisites, everything
else kernel-checked.

## What should happen next

1. **The spectral-theorem construction** (`E(S) = 1_S(P₀)` for the
   in-house `SpectralMeasure` — i.e., give `SpectralMeasure` its
   defining compatibility law and construct it for the diagonal/
   multiplication models where the s588–s668 arc is strong). This is
   now the *only* mathematical prerequisite on the CPT rung, and it is
   the same construction `spectral_theorem_axiom` awaits — double
   leverage.
2. **prop-2026-06-15-002** — the decision dossier is unchanged
   (option A recommended); 28 days open.
3. **Pass 28** (validation campaign) still queued.
4. **Check pexp-713-01/02/04/05 + pexp-714-01 at horizons (s716–s718).**
   pexp-713-03 recorded IMPROVED this session (briefing −24,140 bytes).
5. **Prediction (calibration hook):** the spectral-theorem construction
   for the diagonal-operator model lands in ≤2 sessions once attempted;
   the general self-adjoint case stays multi-session.

## Sorry status changes

- None closed (additive brick). Scanner: 7 open, 682 done.

## Session audit

Full `lake build` green (8635 jobs). New module sorry-free; axiom
footprint: step-level + congruence lemmas propext/choice/quot only;
integral-level theorems inherit `weighted_stepFun_L2_convergence` from
`integralBounded`'s construction (disclosed in-module; the continuous-f
path stays axiom-free). RSI cold-start verification: briefing
128,873 → 104,733 bytes; zero `session_gap_detector` events; the
overdue-metric ACTION block worked (prompted pexp-713-03's measurement).

## Files modified

`PhysProof/Analysis/UnboundedOperator/AntiunitaryFunctionalCalculus.lean`
(new, ~230 LOC), `PhysProof.lean` (registration), `.sorry-db` (attempts),
`.process-experiments.jsonl` (pexp-713-03 measured).

## Activity log highlights

- `calibration RSI` — cold-start verification of the s713 fixes (the
  ledger prompted its own measurement)
- `attempt/strategy cpt_preserves_mass_gap` — calculus-conjugation scope
- `proved antiunitary_functional_calculus` — the commutation step landed
