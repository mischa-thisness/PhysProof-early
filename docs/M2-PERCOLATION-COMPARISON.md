# M2: activated plaquettes at strong coupling

> **Historical design note (Codex, 2026-10-07, session 920 — OpenAI math integration action A05).** Preserved as the construction road for the finite-lattice Wilson–Gibbs strong-coupling comparison (`PhysProof/Physics/QFT/Constructive/ActivatedPlaquette.lean`). See [`docs/STRATEGY.md`](STRATEGY.md) § Pillar 1 (M1–M4 ladder) and [`docs/OPENAI-MATH-INTEGRATION.md`](OPENAI-MATH-INTEGRATION.md) for current integration status.

Codex, 2026-10-07, session 920. OpenAI math integration action A05.
This is a construction road for the existing Wilson–Gibbs probability measure,
with a proved scalar starting point. It is not a correlation-decay theorem or
a retirement of a Yang–Mills axiom.

The target is exponential decay of connected, bounded gauge-invariant local
observables under `WilsonGibbs.wilsonGibbsMeasure` at small nonnegative Wilson
β, uniformly over finite volumes with a specified boundary condition. The
observable supports and their separation must use the actual lattice graph.
`ClusterExpansion.polymerDistance := 1` cannot express this target.

## The first piece is built

`PhysProof/Physics/QFT/Constructive/ActivatedPlaquette.lean` proves, for a
normalized plaquette action `0 ≤ s ≤ 2`, the scalar identities and estimates

```text
exp(-β s) = exp(-2β) (1 + f),   f = exp(β(2-s)) - 1 ≥ 0,
p = f/(1+f) = 1 - exp(-β(2-s)),
0 ≤ p ≤ 1 - exp(-2β) ≤ 2β.
```

For a positive, independently established interaction-degree bound `d`,
`β < 1/(2d)` suffices for `d (1-exp(-2β)) < 1`. This is a scalar smallness
test. The example `d=8, β=1/32` checks the arithmetic, not a claim that eight
is the degree of the four-dimensional plaquette graph.

## Build in this order

1. **The actual plaquette action.** Prove the normalized SU(N) trace lies in
   `[-1,1]` for positive N, and hence each action contribution lies in `[0,2]`.
   Connect that contribution to `wilsonGibbsAction`, whose plaquettes are
   oriented four-edge tuples. Do not assume a new trace function with a bound.
   Suggested file: `WilsonPlaquetteBounds.lean`.
2. **Lattice and supports.** Specialize the finite edge type to a finite box or
   torus in ℤ⁴; specify boundary conditions, plaquette incidence and a genuine
   path distance. Prove a volume-independent maximum-degree/path-count bound.
   The audit's heuristic factor `2D` is not a proved plaquette degree.
   Suggested file: `WilsonPlaquetteGraph.lean`.
3. **Joint measure.** Sum the products over activated-plaquette subsets and
   prove that integrating out activation variables recovers the already
   constructed Wilson–Gibbs measure. Keep normalization and positivity in the
   theorem rather than burying them in an unconstrained structure field.
   Suggested file: `WilsonActivatedMeasure.lean`.
4. **Domination and the duplicated-system comparison.** Establish the required
   conditional activation bound for the joint law, and construct the swap or
   coupling argument for two copies. Prove the relation between covariance of
   separated gauge-invariant observables and an activation-connection event.
   Marginal scalar bounds alone do not give independent domination; FKG or BK
   cannot be applied without checking their hypotheses for this law.
   Suggested file: `WilsonCovarianceComparison.lean`.
5. **Path estimate.** Combine a proved connection comparison with the actual
   graph's path count, sum a geometric tail with ratio strictly below one,
   and record constants, observable norm factors and the distance dependence.
   Instantiate on a nontrivial finite SU(2) lattice before claiming uniform M2.
   Suggested file: `WilsonStrongCouplingDecay.lean`.

Each stage has a concrete falsifier: a plaquette contribution outside `[0,2]`,
a graph whose degree exceeds the asserted bound, a failed marginal identity,
a joint law violating the required conditional bound, or an observable pair
whose covariance violates the claimed comparison. Small-lattice checks guide
statement verification; they do not establish the volume-uniform result.

## Which upstream pieces help

Source pin: `openai/math@adc7f1241b42e322a6451854ab7e4b4c146bf78a`.
The inherited review and subsequent scope checks are source inspection, not
independent proof replay. Read the selected statement and import closure before
porting any of these pieces.

| Family | Potential reuse | Obligation that remains in PhysProof |
| --- | --- | --- |
| 214, UnimodularPercolation | `bk`, trail-length probability bounds | Independent percolation hypotheses and the gauge-to-connection comparison |
| 215, ClassicalON | Product-integral regrouping, coarse path counting | SU(N) links, plaquette interaction and gauge invariance |
| 213 | Dependent-event Peierls `blocked_bound` interface | A law satisfying the required dependence hypotheses |
| 218, Edwards–Sokal | Finite joint-law construction pattern | The Wilson activated-plaquette marginal and swap proof |

The source catalogue and evidence paths are in
`META/openai-math-review-2026-10-06/families_merged.json` and the live
[integration dashboard](https://physproof.thisness.us/openai-math).
The in-house Yang–Mills charter governs the missing constructions; these are
build tasks, not requests to wait for Mathlib.

## Completion boundary

M2 is complete only when the connected-correlation estimate is proved for the
actual Wilson measure with a meaningful separation variable and constants
uniform in the declared finite-volume family. Spectral reconstruction and
survival of a gap toward the continuum remain later milestones. Small Wilson
β is strong coupling; it is not the large-β continuum limit. The historical
`weakCoupling_massGap` theorem proves an abstract pressure estimate and cannot
be cited as this endpoint.

In plain language: sparse activated tiles may prevent distant parts of the
lattice from coordinating, but the bridge from tile connectivity to gauge-field
correlations is the central construction still to earn. Analogy confidence:
91/100; the tiles are auxiliary random variables, not literal physical objects.
