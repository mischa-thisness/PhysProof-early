# Finite spatial Poisson sampling

Author: Codex Poisson spatial worker. Session: 1013.
Task: `poisson-spatial-2026-10-23`.
Branch: `codex/poisson-spatial-law-2026-10-23`.
Dependency: `poisson-sprinkling-2026-10-23`, exact signed submitted commit
`28e2ad5582ab7ab6ed1c64ef2e23b7bf114572f7`.

## Constructed result

`PhysProof/Foundations/Pregeometry/PoissonSpatial.lean` constructs a probability
law on `ℕ × (ℕ → X)`: a Poisson sample size and an independent iid sequence of
spatial positions. The first `N` positions are retained. For every measurable
region `A`, the observable counts the retained sample indices lying in `A`.
An explicit cardinality identity proves that this real-valued observable is a
natural-number count. Empty and whole-space counts give direct boundary checks.

The module proves that the positions are mutually independent under their
placement law, the sample size is independent of the position sequence, and the
sample size has exactly the Poisson distribution. This is a concrete probability
construction; the expected count is not assumed as a structure field.

For any probability placement measure `μ`, it proves

```lean
Integrable (countIn A) (spatialLaw r μ)
(∫ ω, countIn A ω ∂spatialLaw r μ) = (r : ℝ) * μ.real A
```

The count bound `0 ≤ countIn A ω ≤ ω.1` establishes integrability from the
Poisson first moment before Fubini is applied. Marginal laws and finite
linearity give the conditional expectation at fixed sample size, then Fubini
integrates over the independent Poisson size.

For a finite nonzero volume measure `ν`, the constructor normalizes placement by
`(ν Set.univ)⁻¹ • ν` and samples at intensity `density * (ν Set.univ).toNNReal`.
The resulting theorem is

```lean
(∫ ω, countIn A ω ∂finiteVolumeLaw density ν) = (density : ℝ) * ν.real A
```

Integrability is also exported for that normalized model. Zero-measure
subregions and zero density are included. The construction assumes nonzero
total volume so normalization is defined as a probability measure.

## Scope and remaining mathematics

Counts retain multiplicity. Repeated positions are permitted; replacing the
retained sample with a `Finset` would silently discard duplicates. Identifying
these counts with a distinct-point sprinkling requires an atomless placement
law and a proof of almost-sure noncollision. That is a real remaining theorem.

The module proves expected subregion counts, not their full Poisson law or
independence for disjoint regions. Those require a splitting calculation. It
does not construct a compatible infinite-spacetime process or prove Lorentz
covariance. The original `Sprinkling` structure and its opaque
`SprinklingExpectedCountHolds` predicate/axiom remain unchanged. **No existing
axiom is retired by this submission.**

The module supplies the finite spatial model missing from the original
deterministic data structure. The predecessor supplies the Poisson moments;
this successor supplies actual random positions and measurable regional counts.

## Validation and integration

The targeted wrapper build passed on Lean `v4.30.0-rc1`: 2666 dependency jobs,
4.7 seconds compiling the new module. The final build has no warnings or errors.
All nine `assert_pure_kernel` commands passed. The printed axiom sets for
`expected_count` and `expected_count_volume` are exactly
`[propext, Classical.choice, Quot.sound]`. Scoped honesty checks found no
conditional-form, axiom-discharge, or exfalso issues in the new module.

`validation.json` binds this result to the source SHA-256 and records the local
logs. The first build found a command/doc-comment placement error; the second
passed with a Classical-scope style warning. The final source makes the
auxiliary cardinality theorem's decidability parameter explicit and passes
without that warning. No target expectation or integrability statement was
weakened during these repairs.

The cache is a private writable reflink copy of the completed predecessor
cache. This is targeted incremental elaboration with transitive axiom checks,
not a fresh independent kernel replay or a full project build.

Integration order is the fixed PoissonCount dependency commit, then this
submission. The integrator owns the `PhysProof.lean` import, canonical catalogue
refresh, combined validation, and publication. This worker changes only the new
spatial module and its investigation directory, and submits evidence through the
shared registry after signing and pushing its branch.

## Reflection

The main improvement is that the expected-count claim now follows from a real
spatial probability law, with a genuine region-dependent observable. The
domination argument is essential: exchanging integrals without integrability
would leave a proof gap hidden by totalized integration. The next high-value
construction is the subregion splitting law and noncollision, followed by a
reviewed bridge to the existing sprinkling interface; renaming its opaque
predicate would not complete those obligations.
