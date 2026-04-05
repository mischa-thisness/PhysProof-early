# Codebase Concerns

**Analysis Date:** 2026-04-04

## Build Status

**Current state: BUILD BROKEN**

The project does not build cleanly. The failing assertion:

```
error: PhysProof/Algebra/LieGroup/CompactSimple.lean:3769:0: sun_simple contains sorry
```

`sun_simple` (line 3463) depends on `sun_center_finite` (line 3383), which contains a `sorry`. The `assert_no_sorry sun_simple` guard at line 3769 is commented out, but Lean still reports the error because `sun_simple` transitively contains `sorry` through `sun_center_finite`. The guard `assert_no_sorry so3_iterate_to_pi_rotation` at line 3769 triggers the diagnostic about `sun_simple` as a side effect during compilation.

- Files: `PhysProof/Algebra/LieGroup/CompactSimple.lean`
- Fix approach: Either prove `sun_center_finite` (line 3383) or comment out the offending `assert_no_sorry` guard that transitively reaches `sun_simple`.

---

## Tech Debt

### Sorry Contagion: 29 Sorry'd Definitions Poisoning 56 Downstream Declarations

A `sorry` in a `def` body is far more dangerous than one in a theorem proof. The sorry'd VALUE silently propagates to every downstream user with no visible `sorry` token at use sites.

- Files: `.contagion-db` tracks all chains
- Impact: 56 declarations appear sorry-free but depend on sorry'd definitions
- Severity breakdown: 1 critical, 3 high, 18 medium, 7 low

**Critical contagion chains:**

| Source Definition | File | Downstream Poisoned |
|---|---|---|
| `constructiveProofChain` | `PhysProof/Targets/ConstructiveProofChain.lean:205` | 16 |
| `timeTranslateTestFn` | `PhysProof/Analysis/FunctionalIntegral/ReflectionPositivity.lean:351` | 8 |
| `smearedWightmanFunction` | `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean:709` | 6 |
| `segalFieldFn` | `PhysProof/Physics/QFT/FreeField/ScalarField.lean:666` | 6 |
| `WightmanTheory.applyFieldOps` | `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean:691` | 4 |
| `freeScalarField` | `PhysProof/Physics/QFT/FreeField/ScalarField.lean:678` | 4 |
| `bosonSectorCore` | `PhysProof/Physics/QFT/FreeField/FockSpace.lean:660` | 3 |
| `fermionSectorCore` | `PhysProof/Physics/QFT/FreeField/FockSpace.lean:782` | 3 |
| `instCompactSimpleLieGroupSU` | `PhysProof/Algebra/LieGroup/CompactSimple.lean:3568` | 3 |

- Fix approach: Use `opaque` or `axiom` instead of `def ... := sorry` where the value matters downstream. Run `make contagion` to regenerate the poison graph after changes.

### True Placeholder Fields: 5 Structure Fields Typed as `True`

These fields carry zero mathematical content but pass all sorry scanners. Any theorem depending on such a structure is vacuously valid for the `True` field.

| Field | File | Severity |
|---|---|---|
| `LieGroupRep.smooth` | `PhysProof/Algebra/LieGroup/Representations.lean:111` | Critical |
| `LieAlgValued1Form.smooth` | `PhysProof/Geometry/FiberBundle/Connection.lean:136` | Critical |
| `LieAlgValued2Form.smooth` | `PhysProof/Geometry/FiberBundle/Curvature.lean:184` | Critical |
| `PrefixFreeSet.kraft_inequality` | `PhysProof/Foundations/AlgorithmicInfo/AlgorithmicProbability.lean:124` | High |
| `Constructor.retains_ability` | `PhysProof/Foundations/ConstructorTheory/Task.lean:212` | Medium |

- Impact: 42 "done" proofs are in files with `True` placeholder fields and may be vacuously valid
- Fix approach: Replace `smooth : True` with `smooth : ContDiff R n f` or equivalent real mathematical conditions. Requires manifold infrastructure (Mathlib `SmoothManifoldWithCorners`) not yet available for these types.

### Bare `Prop` Fields: 4 Structures With Untyped Propositions

Worse than `True` placeholders because they are invisible to ALL static checks. A `Prop`-typed field can be instantiated with any proposition, including `True`.

| Structure | File | Bare Fields |
|---|---|---|
| `GlobHypSpacetime` | `PhysProof/Physics/QFT/Axioms/LCQFT.lean:77` | `isGloballyHyperbolic`, `hasCauchySurface` (2/4) |
| `LocMorphism` | `PhysProof/Physics/QFT/Axioms/LCQFT.lean:94` | `causallyConvex`, `preservesOrientation` (2/12) |
| `HaPPYCode` | `PhysProof/Foundations/Pregeometry/TensorNetwork.lean:130` | `isPerfect` (1/5) |
| `WickRotation` | `PhysProof/Physics/QFT/Constructive/WickRotation.lean:111` | `twoPointCompatible` (1/1) |

- Impact: 7 done proofs in affected files potentially tainted
- Fix approach: Replace `isGloballyHyperbolic : Prop` with a specific predicate, e.g., `isGloballyHyperbolic : GloballyHyperbolic M` where `GloballyHyperbolic` is a concrete typeclass.

### Sorry'd Typeclass Instances: Silent Axiom Contagion via Resolution

The most dangerous form of sorry in the project. Lean resolves typeclass instances implicitly, so any code using these types silently inherits unproved axioms.

| Instance | File | Severity |
|---|---|---|
| `BosonNParticleSpace.instCompleteSpace` | `PhysProof/Physics/QFT/FreeField/FockSpace.lean:745` | Critical |
| `FermionNParticleSpace.instCompleteSpace` | `PhysProof/Physics/QFT/FreeField/FockSpace.lean:841` | Critical |
| `SOSimple` | `PhysProof/Algebra/LieGroup/CompactSimple.lean:3638` | High |

- Impact: Any code using `BosonNParticleSpace` or `FermionNParticleSpace` that requires `CompleteSpace` silently inherits a sorry. This is a Mathlib blocker (see below).
- Fix approach: These are blocked by Mathlib lacking `CompleteSpace` for `SymmetricPower`. Cannot fix until Mathlib upstream provides the instances.

### Dangling Dependency References: 2344 Issues in Sorry-DB

The `.sorry-db` `blocked_by` and `blocks` fields use high-level topic labels (e.g., `matrix_lie`, `wightman`, `spectral_measure`) rather than sorry declaration names. The `validate-deps.py` script treats these as dangling references because they don't match any sorry entry name.

- Files: `.sorry-db`, `scripts/validate-deps.py`
- Impact: The dependency validation report is unusable (2344 false positives). Real dependency issues are buried.
- Fix approach: Either change `blocked_by`/`blocks` to reference actual sorry names, or update `validate-deps.py` to understand topic-label references.

### Excessive Private Lemmas: 523 Private Declarations

Session 150 documented wasted agent time because a proved lemma was `private` and inaccessible cross-file. With 523 private lemmas/theorems, this is a recurring risk.

- Files: Distributed across all 142 Lean files
- Impact: Cross-file reuse is blocked; agents rediscover or re-prove existing private results
- Fix approach: Audit private declarations for cross-file utility. Make public any lemma that might be needed downstream. The convention should be: only use `private` for implementation details that are truly file-local.

---

## Known Bugs / False Statements

### `constructSpectralPVM_domain_eq` is FALSE (Critical)

The theorem at `PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean:648` claims `D(T) = D(integralUnbounded E_T id)`, but this is provably false for unbounded T. The pushforward PVM concentrates all mass in (-1,1), so `integralBounded` uses only 2 integer-grid bands, making `D(integralUnbounded E_T id) = H` while `D(T) != H` for unbounded T.

- Files: `PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean:592-659`
- Impact: Blocks the spectral theorem existence proof. This is the single most critical unresolved architectural issue.
- Fix approach: Documented at line 615-647. Needs scalar PVM measure infrastructure: `D(T) = {x in H : integral |lambda|^2 d<x, E_T(lambda)x> < infinity}`. Bypasses `integralBounded` entirely.

### `constructSpectralPVM` Integer-Grid Structural Bug (High)

The integer-grid `stepApprox` sampling (using `Ico(k, k+1)` for integer k) is structurally incompatible with the pushforward PVM whose support is concentrated in (-1,1). This affects all theorems that go through `integralBounded` for the pushforward PVM.

- Files: `PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean:210-229`
- Impact: `pushforward_integralBounded_eq` is false. The change-of-variables formula does not hold for integer-grid integrals.
- Fix approach: Refine `stepApprox` to use 1/m-width intervals, or bypass `integralBounded` via L^2(scalar PVM measure).

### `kraft_counting` in MartinLofRandomness is FALSE

- Files: `PhysProof/Foundations/Probability/MartinLofRandomness.lean:510-547`
- Impact: Structurally isolated (the forward direction of `martin_lof_random_incompressible` does not use it)
- Root causes: (1) Index-based Kolmogorov complexity uses `Nat.find` (program index) not bit-length. (2) `K = 0` for non-producible strings makes them appear maximally compressible.
- Fix approach: Use `Nat.size` or prefix-free codes for K; return `x.length + 1` or `WithTop N` for non-producible strings.

### `tensorToLinearMap_basis_indep` is FALSE

- Files: `PhysProof/Foundations/QuantumDarwinism/Envariance.lean:513-540`
- Status: Marked N/A difficulty, bypassed by `gram_eq_reducedDensity`. Not needed downstream.
- Fix approach: Leave as documented false statement; it has been architecturally routed around.

### Statement Bugs in TuringComplete.lean (3 instances)

- `PhysProof/Foundations/ItFromBit/TuringComplete.lean:930` — False when `rmStep = none` due to invalid PC
- `PhysProof/Foundations/ItFromBit/TuringComplete.lean:3152` — Fixed: added `hsmall` hypothesis
- `PhysProof/Foundations/ItFromBit/TuringComplete.lean:4843` — Conclusion uses `BFState.initial` incorrectly

### `martin_lof_random_incompressible` is STUCK

- Files: `PhysProof/Foundations/Probability/MartinLofRandomness.lean:624`
- Impact: The backward direction depends on `kraft_counting` which is false. The forward direction is structurally isolated.
- Fix approach: Fix the Kolmogorov complexity definition first (see `kraft_counting` above).

### 16 Suspicious Statements (Missing Hypotheses)

`scripts/validate-statements.py` flags 16 open sorrys as "suspicious" due to missing hypotheses (e.g., spectral statements without `IsSelfAdjoint` hypothesis, operator composition without domain compatibility). These may or may not be genuine bugs; the hypothesis may be inherited from enclosing context.

- Files: Distributed across `SpectralTheorem.lean`, `StonesTheorem.lean`, `PVMBridge.lean`, `MassGapFromLattice.lean`, `SpectralGapUndecidability.lean`, `GaugeTransformation.lean`
- Fix approach: Manually audit each suspicious statement before investing proof effort.

---

## Critical Path Bottlenecks

### `stepApprox_convergence` Blocks 6+ Downstream Sorrys

The single most important open sorry. It asserts that PVM step approximations converge for arbitrary bounded functions.

- Files: `PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean:953`
- Impact: Blocks `integralBounded_indicatorBdd_tendsto` and at least 6 downstream sorrys in the spectral theory pipeline
- Status: Continuous case (cauchySeq_stepApprox) is proved sorry-free. General bounded case requires L^2(scalar PVM measure) infrastructure.
- Fix approach: Build sesquilinear identity + dominated convergence + Riesz lift (~200 lines estimated)

### Top Blocking Dependency Chains

From the sorry-db, these topic labels block the most downstream work:

| Topic Label | Declarations Blocked |
|---|---|
| `wightman` | 55 |
| `matrix_lie` | 52 |
| `spectral_measure` | 42 |
| `compact_simple` | 36 |
| `bf_it_from_bit` | 35 |
| `hilbert_qm` | 33 |
| `spectrum` | 29 |
| `spectral_thm` | 25 |
| `principal_bundle` | 23 |
| `connection` | 23 |

---

## Mathlib Blockers

### FockSpace: `SymmetricPower` Lacks `InnerProductSpace` (11+ Sorrys Blocked)

Mathlib v4.29 provides `InnerProductSpace` on binary tensor products but NOT on `SymmetricPower` or `ExteriorPower`. This blocks the entire boson/fermion n-particle space formalization.

- Files: `PhysProof/Physics/QFT/FreeField/FockSpace.lean:66-160`
- Impact: `BosonNParticleSpace.instCompleteSpace` and `FermionNParticleSpace.instCompleteSpace` are sorry'd instances (critical contagion)
- Workaround: The project uses `TensorPowerHilbert` (proved `NormedAddCommGroup` and `InnerProductSpace` via iterated binary tensor products). Connecting this to `SymmetricPower`/`ExteriorPower` requires Mathlib upstream work.

### `simply_connected` for SU(n): Missing Fibration Long Exact Sequence

- Files: `PhysProof/Algebra/LieGroup/MatrixLieGroup.lean:1187`
- Status: Marked `mathlib-blocker`
- Strategy: Needs induction on n using fibration SU(n) -> SU(n+1) -> S^(2n+1), which requires homotopy long exact sequence not in Mathlib.

### `transferMatrix_positive`: Infrastructure Blocker

- Files: `PhysProof/Physics/QFT/Constructive/TransferMatrix.lean:303`
- Status: Marked `infrastructure-blocker`
- Requires: `T = A^dagger A` decomposition where `A = exp(-a*V/2) * exp(-a*K/2)`, needs operator exponential composition infrastructure.

---

## Performance Bottlenecks

### GapCorrectnessComputation.lean: Known 2-Hour Build Time

`PhysProof/Foundations/ItFromBit/GapCorrectnessComputation.lean` (1518 lines) has been documented as requiring up to 2 hours to build from scratch. Cached oleans are critical for development velocity.

- Files: `PhysProof/Foundations/ItFromBit/GapCorrectnessComputation.lean`
- Cause: Heavy decidability computations with concrete BF programs and state machine simulation
- Mitigation: Cached `.olean` files reduce to ~30 minutes. A `lake clean` forces full rebuild.
- Fix approach: Extract heavy computation into separate, rarely-changed files to preserve olean cache.

### Large Files (Complexity Risk)

Five files exceed 3000 lines, increasing cognitive load and merge conflict risk:

| File | Lines |
|---|---|
| `PhysProof/Foundations/ItFromBit/TuringComplete.lean` | 4872 |
| `PhysProof/Analysis/UnboundedOperator/Semigroup.lean` | 3796 |
| `PhysProof/Algebra/LieGroup/CompactSimple.lean` | 3772 |
| `PhysProof/Algebra/LieGroup/MatrixLieGroup.lean` | 3571 |
| `PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean` | 3564 |

- Fix approach: Extract sub-modules. E.g., `CompactSimple.lean` could split SU(n) and SO(n) proofs. `TuringComplete.lean` could separate register machine definitions from BF simulation.

### `maxHeartbeats = 500000` in `lakefile.toml`

The heartbeat limit is set 2.5x the default (200000). This masks slow elaboration in some files.

- Files: `lakefile.toml`
- Impact: Proofs that are close to the heartbeat limit may break unpredictably with Lean/Mathlib updates.
- Fix approach: Profile the worst offenders (likely CompactSimple.lean, GapCorrectnessComputation.lean) and optimize.

---

## Fragile Areas

### SpectralTheorem.lean: 13 Open Sorrys, False Statement, Structural Bug

The most fragile file in the project. Contains the documented false statement (`constructSpectralPVM_domain_eq`), the integer-grid structural bug, and 13 open sorrys including very-hard ones.

- Files: `PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean` (2701 lines)
- Why fragile: The integralBounded infrastructure is structurally unsound for the pushforward PVM. Any work here risks building on the false foundation.
- Safe modification: Only work on sorrys that do NOT go through `pushforward_integralBounded_eq`. The `constructSpectralPVM_represents_v2` approach (scalar measures) is the correct path forward.
- Test coverage: `assert_no_sorry` guards cover 15 proved declarations

### FockSpace.lean: 9 Open Sorrys, Mathlib Blocked, Contagion Source

- Files: `PhysProof/Physics/QFT/FreeField/FockSpace.lean` (2423 lines)
- Why fragile: 2 sorry'd `CompleteSpace` instances create silent contagion. Blocked by Mathlib `SymmetricPower` gap.
- Safe modification: Work on `bosonSectorCore`/`fermionSectorCore` field-by-field. Do NOT assume `CompleteSpace` is available downstream.

### CompactSimple.lean: Breaks the Build, 6 Open Sorrys

- Files: `PhysProof/Algebra/LieGroup/CompactSimple.lean` (3772 lines)
- Why fragile: `sun_center_finite` sorry poisons `sun_simple`, which fails `assert_no_sorry` and breaks the entire build. The `instCompactSimpleLieGroupSU` instance is a contagion source (3 poisoned).
- Safe modification: Focus on `sun_center_finite` (line 3383) first. All downstream fixes depend on it.

### MartinLofRandomness.lean: False Foundation in K(x) Definition

- Files: `PhysProof/Foundations/Probability/MartinLofRandomness.lean` (859 lines)
- Why fragile: The `kolmogorovComplexity` definition uses program index (not bit-length) and returns 0 for non-producible strings. Both are mathematically wrong.
- Safe modification: The forward direction of `martin_lof_random_incompressible` is structurally isolated from the false `kraft_counting`. Work on the forward direction only.

---

## Scaling Limits

### Parallel Agent Sessions: 6-8 Max

Sessions with 12 agents hit API rate limits (8/12 throttled in one session). The practical maximum is 6-8 agents.

- Impact: Parallel proof velocity is capped
- Documentation: `docs/PARALLEL-SESSIONS.md`

### Sorry Count Plateau

114 open sorrys (112 ready, 2 stuck). With 531 done, the done:open ratio is 4.7:1. However, remaining sorrys are significantly harder (29 very-hard, 2 millennium, 61 hard) compared to the mostly-trivial/medium early sorrys.

- Difficulty distribution of remaining 112 open sorrys:
  - Hard: 61
  - Very Hard: 29
  - Unknown: 8
  - Medium: 8
  - Millennium: 2
  - Trivial: 1
  - Mathlib-blocker: 1
  - Infrastructure-blocker: 1
  - N/A (false statement): 1

### 663 Assert-No-Sorry Guards Across 93 Files

The regression guard system prevents re-introduction of sorrys in proved theorems. But 663 guards means a sorry re-introduced anywhere triggers cascading build failures.

---

## Dependencies at Risk

### `quantumInfo` Local Path Dependency

The `Lean-QuantumInfo` library is referenced as a local path (`../Lean-QuantumInfo`), not a versioned git dependency. Any change to the local repo can silently break PhysProof.

- Files: `lakefile.toml`, `lake-manifest.json`
- Impact: Build reproducibility depends on the exact state of a sibling directory
- Fix approach: Pin `quantumInfo` to a specific git revision in `lakefile.toml`

### Lean 4 Pre-Release: `v4.29.0-rc6`

The project uses a release candidate of Lean 4.29, not a stable release.

- Files: `lean-toolchain`
- Impact: Potential breaking changes between RC and stable release
- Fix approach: Update to stable `v4.29.0` once available

---

## Tautological Proofs

9 proofs are flagged as tautological (definitional `rfl` or trivial existence). One (`gluonRep_dim`) is marked "done" in the sorry-db.

- Files: Distributed across `MatrixLieGroup.lean`, `Representations.lean`, `PVMBridge.lean`, `PredictionEquivalence.lean`, `Task.lean`, `AnomalyCancellation.lean`, `StandardModelGroup.lean`, `ConstructiveProofChain.lean`
- Impact: These inflate the "done" count without genuine mathematical content
- Fix approach: Review whether the definitions themselves should be restructured so the proofs require work, or mark as definitional equalities in the sorry-db metadata.

---

## Test Coverage Gaps

### No External Test Suite

PhysProof uses inline `#check` and `example` statements rather than a separate test framework. The `tests/` directory contains only dashboard smoke tests (`dashboard-smoke.js`), not Lean tests.

- Files: `tests/dashboard-smoke.js`
- Impact: No way to run a targeted test suite. Regression detection relies entirely on `assert_no_sorry` guards and the build itself.
- Fix approach: This is standard for Lean4 formalization projects. The `assert_no_sorry` system is the equivalent of a test suite. No action needed unless tests for specific computations are desired.

### 663 Guards Cover Only "Done" Sorrys

`assert_no_sorry` only prevents regression of already-proved theorems. There is no mechanism to detect if a statement has been silently weakened (e.g., hypotheses added that make it vacuously true, or conclusion weakened to `True`).

- Impact: The `vacuousDecl`, `sorryInDef`, and `barePropField` compile-time linters (in `PhysProof/Linter.lean`) partially address this, but they are opt-in (`sorryInDef` and `barePropField` are disabled by default).
- Fix approach: Enable `sorryInDef` linter by default. Run `structure-field-audit.py` and `tautology-audit.py` as part of `make integrity`.

---

*Concerns audit: 2026-04-04*
