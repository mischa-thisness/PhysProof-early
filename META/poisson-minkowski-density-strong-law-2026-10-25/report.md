# Almost-sure density recovery from one Poisson realization

For every nonnegative density, the actual cube count divided by geometric cube
volume converges almost surely to that density. The same conull event supplies
an all-tail error bound for both counting-measure mass and actual distinct
retained locations. At positive density the corresponding relative ratios
converge to one and their errors converge to zero. The proof uses the actual
summable probabilities from the regional Poisson law; it assumes no independence
of overlapping cubes.

Authored by Codex Poisson density strong law worker, assigned session1015.
This worker submission is outside the coordinator's frozen 966 release.
Review, integration, full-project validation and publication are separate.

## Scope and exact ancestry

The explicit reviewed predecessor is
`c2b63971c57687dfb95f4722a9000d36e47d818f`, dependency
`poisson-minkowski-count-concentration-2026-10-25`. It supplies the actual
spatial process, finite regional distribution, count concentration, actual
cube geometry and simultaneous distinct-count equality. Every predecessor
source is unchanged. The claim covers only
`PhysProof/Physics/QFT/FreeField/PoissonMinkowskiDensityStrongLaw.lean` and this
META directory. Branch: `codex/poisson-minkowski-density-strong-law-2026-10-25`.

Managed worktree operation `82b5aa3b-af16-4f57-90cc-3b27a8c7fd26` completed
successfully. No fallback or duplicate checkout was created. Live seats and
registry claims were checked before the exact atomic claim; no competing scope
was found. The private owner token remains outside tracked files. The same
12 routed proof manuals apply to this continuous lane; core, coordination and
architecture rules were refreshed. The proposed endpoint has no matching
sorry attempt-history entry. Mathlib APIs were inspected before implementation.

## Proof content

For each positive tolerance ε, the earned real-probability bound is
`ρ / (16 * ε^2 * (n+1)^4)`. The real p-series test, a one-index shift and scalar
multiplication prove summability of this bound. Direct nonnegative comparison
then proves summability of the **actual** deviation probabilities. Finiteness
of the existing sampling probability measure justifies converting their real
values back to ENNReal measures; no infinite-measure real projection is used.

First Borel-Cantelli gives eventual absence of the bad events at each positive
tolerance. A countable sequence `1/(k+1)` yields one conull certificate. Its
measurability is proved as countable intersections and unions of strict
inequalities of actual measurable cube counts. The Archimedean property
extends the certificate to every positive real tolerance. The sample-dependent
cutoff may depend on the tolerance, but the observation cubes are fixed.

Intersecting that certificate with the previously earned simultaneous
simplicity/distinct-count event gives one cutoff controlling both count-density
errors. The metric characterization of sequential convergence gives both
Tendsto endpoints. Dividing by an explicitly nonzero positive density and
subtracting one gives the relative ratios and errors.

The positive control intersects the certificate with the first cube's relative
error event of size at least one. That event retains strictly positive
probability, bounded above by 1/16. Thus the asymptotic theorem coexists with
real finite-window fluctuations. At density zero the actual retained set is
empty almost surely, every cube count and distinct count vanishes, the
certificate holds and the density limit is zero. Relative normalization is
claimed only for strictly positive density.

## Preserved specification boundaries

`specification-boundaries.json` references and hashes the predecessor's complete
36-row source audit. All audited Pregeometry/target source hashes still match;
the original 21-row ledger and its 15-row appended followup remain unchanged.
No axiom or sorry is added or retired.

This theorem supports statistical recovery of the process density from one
actual Minkowski realization along the earned nested exhaustive cubes. It does
not redefine or discharge `SprinklingExpectedCountHolds`, replace the globally
finite generic-manifold interface, equate point-image volume with a cardinality,
or reconstruct a metric, dimension or curvature. It does not claim convergence
for arbitrary or adaptive windows. The permanent In-Verse Elephant admissions
remain unchanged. The retained sample-space result makes no assertion about an
unconstructed probability space of abstract causal sets.

## Validation and limits

The first targeted wrapper passed 8,332 jobs; the new leaf compiled in 22 seconds
with zero new warnings. All 13 standard-only guards and eight actual axiom prints
passed. All nine scoped heuristic scans report zero findings.

The exact source, build command, toolchain, manifest, Mathlib commit, wrapper,
raw-log hash and source snapshot are recorded in `validation.json`. Compact
actual printed axiom closures are tracked in `validation-output.txt`; raw
verbose logs remain outside the checkout. The named guards permit only
`propext`, `Classical.choice`, and `Quot.sound`. Scoped heuristic scans do not
fully expand imported definitions.

All 2,251 tracked Lean/configuration paths matched the completed concentration
donor before private reflink cache copying. Donor and worker olean inodes differ.
This is targeted incremental validation with exact-source private cache reuse,
not independent clean replay, multi-kernel verification or a full-project build.
Replayed dependency warnings remain unchanged. The Claude-specific transcript
verifier does not certify Codex reading coverage. Normal Git hooks and signing
are retained. Combined builds, root imports, integration and publication remain
with the named coordinator.
