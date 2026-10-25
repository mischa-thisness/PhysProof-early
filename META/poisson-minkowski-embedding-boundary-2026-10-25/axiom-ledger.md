# Causal-set and sprinkling axiom audit

Read-only source audit of fixed predecessor
`d8c324e155da8e438c824d863373f6ae19f88217`, by Codex Poisson embedding boundary
worker, assigned session1015. No original source or predicate was modified.
This records source semantics and construction coverage, not a retirement count.

All ten direct axioms conclude opaque propositions. Their exact Lean types have
no exposed quantitative assertion that the new construction can prove unchanged.
The actual expected-count, finite joint law, simplicity, local finiteness,
Poincare covariance and almost-sure infinite-total results prove separate concrete
statements. Connecting an opaque predicate to those statements requires an explicit
reviewed specification; substituting the new theorem for an uninterpreted Prop
would change the specification, not merely fill a proof.

## Ten direct axioms

All names in this table have namespace `PhysProof.Pregeometry`. File paths below
are relative to `PhysProof/Foundations/Pregeometry/`. Parameterized opaque results
remain opaque even where the wrapper adds hypotheses.

| # | Exact axiom and location | Exact result / source meaning | Construction boundary |
|---|---|---|---|
| 1 | `order_plus_number_eq_geometry`, `CausalSet.lean:314` | `CausalSetDeterminesGeometry` | No metric, conformal class, isometry or reconstruction condition appears in its type. Constructing an embedded random causet does not reconstruct arbitrary geometry. |
| 2 | `bekenstein_constrains_causet_size`, `CausalSet.lean:350` | `BekensteinConstrainsCausetSize` | No radius, energy, entropy or region assumptions appear. The new Poisson model has positive mass at every natural regional count at positive intensity; a deterministic finite cap would require additional physics. This audit does not formally refute the opaque Prop. |
| 3 | `SprinklingExpectedCountHolds.placeholder`, `Sprinkling.lean:236` | `SprinklingExpectedCountHolds` | Actual bounded measurable Minkowski expected distinct count is proved. This Prop has no density, manifold, region, probability space or integral definition. Its generic-manifold prose is stronger in scope than the 4D construction. |
| 4 | `MyrheimMeyerDimensionHolds.placeholder`, `Sprinkling.lean:296` | `MyrheimMeyerDimensionHolds` | Needs an actual random pair observable, a specified sampling domain, normalization and convergence mode. The source already distinguishes the Gamma expression from a different validation estimator. No pair-integral or estimator limit is established by first moments. |
| 5 | `MyrheimMeyer2dHolds.placeholder`, `Sprinkling.lean:306` | `MyrheimMeyer2dHolds` | Needs a specified 2D domain and expectation/asymptotic statement. A finite random sample does not have a deterministic one-half comparable-pair fraction. Our geometric process is 4D. |
| 6 | `HauptvermutungHolds.placeholder`, `FaithfulEmbedding.lean:151` | `∀ C [CausalSet C] M₁ M₂, HauptvermutungHolds C M₁ M₂` | The axiom itself lacks the wrapper's two embedding premises; its result is opaque. `FaithfulEmbedding` supplies injection/order only, not stochastic density or approximate metric recovery. |
| 7 | `MalamentTheoremHolds.placeholder`, `FaithfulEmbedding.lean:176` | `∀ M₁ M₂ f, MalamentTheoremHolds M₁ M₂ f` | The axiom lacks even bijectivity/order premises. The weak manifold structure has no metric, topology, distinguishing condition or conformal-isometry target. The actual deterministic Poincare order isomorphisms do not prove this general classification. |
| 8 | `KleitmanRothschildHolds.placeholder`, `FaithfulEmbedding.lean:203` | `∀ n, KleitmanRothschildHolds n` | No finite-poset distribution, enumeration or asymptotic limit appears. A Poisson process embedded in spacetime is not the uniform finite-poset ensemble. |
| 9 | `BDActionContinuumLimitHolds.placeholder`, `BenincasaDowkerAction.lean:312` | `BDActionContinuumLimitHolds` | No expectation, limit or curvature integral appears. In addition, current `orderIntervalCount` counts k-element subsets of an interval; that is not the indicator that an interval has exactly k internal points. A continuum theorem requires a reviewed action specification before probabilistic analysis. |
| 10 | `RideoutSorkinClassificationHolds.placeholder`, `ClassicalSequentialGrowth.lean:303` | `RideoutSorkinClassificationHolds` | No coupling family or classification relation appears. A static Poisson configuration does not classify sequential transition rules satisfying the recorded causality/covariance conditions. |

The eight theorem-wrapper names queried through `scripts/attempt-log.py --show`
have no recorded attempts: `sprinklingExpectedCount`, `myrheimMeyerDimension`,
`myrheimMeyer_2d`, `hauptvermutung`, `malament_theorem`,
`kleitman_rothschild_statement`, `bdAction_continuum_limit`,
`rideoutSorkinClassification`. The two direct CausalSet axiom names have no matching
sorry entry. Absence of attempts is a database observation, not proof of no earlier
source investigation; the modules retain their dated specification history.

## Eleven adjacent axioms (21-row scope total)

Rows 11–15 are also in `PhysProof.Pregeometry`, with the same relative source root.
Rows 16–21 are in `PhysProof.PregeometryTarget` and
`PhysProof/Targets/PregeometryTarget.lean`. Every listed `.placeholder` asserts
the same-named opaque `Holds` proposition with no parameters.

| # | Exact axiom and location | Remaining specification / boundary |
|---|---|---|
| 11 | `SpontaneousDimensionalReductionHolds.placeholder`, `DimensionalEmergence.lean:175` | Requires a diffusion process, scaling regime and quantitative limiting spectral dimension; absent from this Poisson construction. |
| 12 | `LawWithoutLawHolds.placeholder`, `DimensionalEmergence.lean:243` | Philosophical/physical emergence thesis without a mathematical condition; no exact proof target is exposed. |
| 13 | `BitCountDeterminesDimensionHolds.placeholder`, `DimensionalEmergence.lean:264` | Needs a specified relation-count observable, ensemble and scaling limit. The stated prose scaling cannot be silently identified with the Myrheim–Meyer normalization. |
| 14 | `CdtPhaseStructureHolds.placeholder`, `CausalDynamicalTriangulations.lean:298` | Requires a triangulation ensemble and phase criterion. CDT is a separate construction, not the causal-set Poisson ensemble. |
| 15 | `CdtSpectralDimensionReductionHolds.placeholder`, `CausalDynamicalTriangulations.lean:321` | Requires actual CDT diffusion and its scaling limits; no implication from the present sample law. |
| 16 | `PregeometryThesisHolds.placeholder`, target line133 | The composite emergence thesis remains opaque; concrete random embeddings do not derive all component physics. |
| 17 | `BitsToGeometryHolds.placeholder`, target line140 | Metric reconstruction is unspecified. Existing identity/floor/counting witnesses do not supply smooth geometry reconstruction. |
| 18 | `GeometryToGravityHolds.placeholder`, target line145 | Requires the thermodynamic-to-Einstein bridge, outside this kinematic process. |
| 19 | `GravityToMatterHolds.placeholder`, target line150 | Requires a specified quantum-field construction on the emergent spacetime. |
| 20 | `BootstrapHolds.placeholder`, target line156 | The participatory/self-reference thesis has no exposed mathematical content. |
| 21 | `UniverseBitCountBoundHolds.placeholder`, target line161 | Requires a physical entropy/area/energy model; infinite Poisson total mass is neither its proof nor a refutation. |

The three DimensionalEmergence wrapper histories also contain no recorded attempts.
For the five direct files and all adjacent files, `collect_axioms` from the existing
`scripts/detect-axiom-discharge.py` was called read-only after stripping comments.
It finds exactly these 21 axioms. The entire Pregeometry directory plus that target
contains 36 axioms at this fixed predecessor; the other 15 concern spinfoams (7),
spin networks (3), tensor networks (3) and Regge calculus (2). This is a fixed-source
scope census, not a current canonical/project-wide public count. All new Poisson
construction leaves contribute zero axiom declarations. No scanner report was
regenerated in shared paths.

## Minimal semantic bridge and incompatibilities

The genuine compatible expected-count content already exists as
`PoissonMinkowskiDistinctCount.distinctCount_integrable` and
`expected_distinctCount`: for every finite nonnegative density and every fixed
bounded measurable region, the actual distinct retained count is integrable and
its expectation is density times actual finite four-volume. The zero-density and
null-region cases are included. This is not a statement for sample-dependent
endpoints or arbitrary generic Lorentzian manifolds.

An honest replacement specification must name its space and measure, the sampling
law, the region's measurable/finite-volume conditions, and its count observable.
A Minkowski-only result must have an explicit Minkowski name; replacing the old
generic intention by it would be a scope change needing review. A genuinely generic
version requires a real measurable volume structure, an appropriate local-finiteness
notion and causal-geometric assumptions; the current arbitrary nonnegative
`Set carrier → ℝ` field does not supply those facts.

Two incompatible old interfaces remain unchanged. `Sprinkling.Points` is globally
finite and requires strictly positive density, whereas the actual whole-space
positive-density retained carrier is almost surely infinite. `VolumeFaithfulEmbedding`
requires volume of the **image of a finite interval** to equal its cardinality.
Every inhabited atomless model fails that second condition on a singleton, even
when its order embedding and stochastic diamond counts are valid. The new leaf
formally proves this latter obstruction. It does not redefine faithful density,
reinterpret finite point images as geometric diamonds, or discharge an opaque axiom.
