# claude-wilson-loop-clustering-2026-10-16

Rectangular Wilson loops as a certified M2 observable class.

- Module: `PhysProof/Physics/QFT/Constructive/WilsonLoopClustering.lean`
  (namespace `PhysProof.WilsonLoopClustering`), base
  `3479d4c7cdfd03d268be539c6ee3ae0a54bd839b`, branch
  `claude/wilson-loop-clustering`, author "Claude Fable worker loop".
- Receipt: `validation.json` (declarations, build command and exit code,
  gzipped build log with sha256, the `depends on axioms` line of every new
  theorem, limits, integrator requests).
- Build: `LAKE_NO_EMIT=1 bash scripts/lake-build.sh
  PhysProof.Physics.QFT.Constructive.WilsonLoopClustering`, exit 0,
  0 sorry, 32 `assert_pure_kernel` pins, every axiom set exactly
  `[propext, Classical.choice, Quot.sound]`.

## What is proved

The rectangle observable `loopObservable (rectangleLoop x μ ν I J)` has a
`Finset` link support of cardinality at most `2(I+J)`, depends only on it
(Mathlib `DependsOn`), is invariant under every site gauge (closed walk),
is Borel measurable and bounded by one, and its mean is literally `wilsonW`.
The four-dimensional strong-coupling clustering engine therefore bounds
the covariance of two such loops with disjoint, `SeparatedAt m` supports by
the engine's constants with `K = 2(I+J)` (positive-coupling exponential form
and uniform `[0, 1/160]` form). The vacuity boundary is explicit: at
`μ = ν`, `I = 0`, `J = 0` the holonomy is the identity and the covariance is
zero; at `N = 0` the observable vanishes. A `2 × 1` SU(2) pair on the
side-four four-dimensional torus is nonconstant, has positive variances,
and satisfies `|cov| ≤ 3/10` at `β = 1/320`.

## What is not claimed

Nonzero covariance, any lower bound, area or perimeter law, string tension,
Creutz-ratio behaviour, positivity of `W(I,J)`, lattice-distance decay
(`SeparatedAt` is a hypothesis; the supplier is
`claude-wilson-lattice-separation-2026-10-16`, branch
`claude/wilson-lattice-separation`, commit 2a60bf4f9, not in main, cited
by name and not imported), infinite-volume or continuum limit, mass gap,
`d ≠ 4`, gauge invariance of open paths.

## Integrator request

Add `import PhysProof.Physics.QFT.Constructive.WilsonLoopClustering` to
`PhysProof.lean`; nothing imports the module, so no cycle is introduced.
