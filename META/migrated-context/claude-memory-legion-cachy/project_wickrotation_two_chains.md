---
name: wickrotation_two_chains
description: "s820→s826 — WickRotation.lean's two spectral-Laplace chains. The old one is now provably deletable (zero code consumers, measured s826) and the deletion is prop-2026-08-12-013, awaiting Mischa. The two-point fragment is warranted end to end without the refuted axiom."
metadata: 
  node_type: memory
  type: project
  originSessionId: 2e76763a-661a-4987-a00d-ec994a2371cc
  modified: 2026-08-12T16:20:27.777Z
---

`PhysProof/Physics/QFT/Constructive/WickRotation.lean` — the named referent road
for `Wightman_massGap_implies_OS_massGap` (briefing #1, FATIGUED at 24 attempts).

**The state, measured with `#print axioms`, never inferred.**

| Chain | Kernel | Integral | Closure |
|---|---|---|---|
| s711 original | `laplaceKernel τ = 1_{[0,∞)}·e^{-τλ}` (indicator cutoff, **discontinuous at 0**) | `integralBounded` | `+ weighted_stepFun_L2_convergence` — **REFUTED** s800/s801 |
| s820 clamp twin | `laplaceKernelC τ = e^{-τ·max(λ,0)}` (continuous, τ-Lipschitz) | `integralBoundedContinuous` | pure kernel |
| s821 Borel twin | same clamp | `integralBoundedB` over `BorelPVM` — no `Eall`, no CH residue | pure kernel |

**s826 CLOSED the road. Do not re-derive any of this.**

The tie the old memory said was missing landed in s824
(`WightmanTheory.spectralMeasureH_vanishes_below_zero`: `E(Iio 0) = 0`). s826
consumed it, and the consumption was **one observation about the grid**, not an
analytic argument:

> `0` is itself a dyadic grid point (`val_k = (-n·2ⁿ + k)/2ⁿ` is `0` at
> `k = n·2ⁿ`), so with half-open cells `[val, val+2⁻ⁿ)` **no cell straddles
> zero**. Every cell is wholly `E`-null or samples both kernels at a
> nonnegative point. The two step approximations are **equal**, term by term,
> at every level — not close.

Landed s826, all pure kernel, all guarded:
`ProjectionValuedMeasure.stepApprox_laplaceKernel_eq_laplaceKernelC`,
`BorelPVM.stepApprox_laplaceKernel_eq_laplaceKernelC`, their two
`tendsto_stepApprox_laplaceKernel` corollaries, and the headline
`tendsto_stepApprox_laplaceKernel_schwingerTwoPointB` — the sharp-cutoff
Riemann sums of a theory's own energy measure converge strongly to the
axiom-free `schwingerTwoPointB`. **That is the job the refuted axiom was hired
to do on this road, now a theorem.** With `schwingerTwoPointB_decay` (s821) the
two-point decay estimate is warranted end to end.

**Do NOT rebuild `spectralLaplace = spectralLaplaceC`.** s826 built it (40
lines, first try) and deleted it before commit, and this is the load-bearing
lesson: `spectralLaplace` is *defined* through `integralBounded`, so any
statement naming it inherits the refuted axiom, and **an equality inherited
from a refutation is evidence of nothing** — the same premise yields its
negation. It licenses no deletion and belongs in no acknowledged-carrier list.
See [[refuted_axiom_has_no_bucket]]. This was the literal s821/s822/s824
carried-forward objective; it was cheap and it was the wrong artifact.

**Deletion of the old chain: MEASURED CLEAN, filed as `prop-2026-08-12-013`.**
Zero declarations anywhere in `PhysProof/` depend on `spectralLaplace` /
`schwingerTwoPoint` / `schwingerTwoPoint_decay` /
`exists_gapped_vector_schwingerTwoPoint_decay` outside this file; zero
`.sorry-db` entries name them; the whole downstream footprint is five comment
lines (`PVMIntegration.lean` 1887/1888/2425, `WightmanAxioms.lean` 1252/1256).
Not taken unilaterally — ~150 LOC carrying the s797/s800/s820 audit narrative.
One iteration once approved.

**Facts worth not re-deriving.** The clamp's per-level gap estimate needs no
extra hypothesis: a cell with negative left endpoint meets `[Δ,∞)` only when
`Δ < 2⁻ⁿ`, and there the grid slack `τ/2ⁿ` dominates `Δτ`. The all-sets and
Borel `stepApprox` of one PVM are `rfl`-equal — proved by an **anonymous
`example`** at `BorelPVM.lean:1192` (see [[anonymous_example_is_a_wall]]).
Borel `proj_subset_zero` lives at `BoundedBorelIntegration.lean:86`, **not** in
`BorelPVM.lean` — s826 wasted a build cycle writing a duplicate after grepping
only the structure's home file.

**Scope, unchanged.** None of this closes
`Wightman_massGap_implies_OS_massGap` — that needs forward-tube analytic
continuation. This is the two-point Laplace fragment, and it has stopped
resting on a refutation.

Related: [[refuted_axiom_has_no_bucket]], [[anonymous_example_is_a_wall]],
[[stated_reasons_are_the_target]], [[integralbounded_is_the_defect]],
[[refutation_needs_a_tripwire]].
