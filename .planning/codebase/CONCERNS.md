# Codebase Concerns

**Analysis Date:** 2026-04-03

## Tech Debt

### TD1. Axiom Contagion: Sorry'd Definitions Poisoning Downstream Code
- Issue: 28 sorry'd `def`/`instance`/`abbrev` declarations have their sorry'd *values* propagating silently into 55 downstream declarations. Unlike sorry'd theorems (which only affect that theorem), sorry'd definitions inject silent axiom dependencies invisible to sorry counting.
- Files:
  - `PhysProof/Analysis/Distribution/OperatorValuedDistribution.lean:224` — `adjoint` is the single largest contagion source (18 direct users, 34 total downstream poisoned). Severity: CRITICAL.
  - `PhysProof/Targets/ConstructiveProofChain.lean:205` — `constructiveProofChain` poisons 16 downstream declarations including `chainLength`, `provedStepCount`, `chain_has_ten_steps`.
  - `PhysProof/Physics/QFT/FreeField/ScalarField.lean:676` — `freeScalarField` poisons the `free_scalar_has_mass_gap` milestone theorem (4 downstream).
  - `PhysProof/Physics/QFT/FreeField/FockSpace.lean:660,782` — `bosonSectorCore` and `fermionSectorCore` each poison 3 downstream declarations.
  - `PhysProof/Physics/QFT/FreeField/FockSpace.lean:560` — `bosonSymInner` blocks the inner product construction for bosonic Fock space.
  - `PhysProof/Analysis/SpectralTheory/PVMBridge.lean:283` — `spectralPVM` blocks `bounded_spectral_theorem`.
  - `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean:607,711` — `schwingerDysonCondition` and `wightmanFunction` each block 6 downstream nodes.
- Impact: Theorems downstream of these definitions appear sorry-free in the source but depend on unproved axioms in the kernel. The sorry-db reports 507 "done" but some subset are vacuously valid via contagion.
- Fix approach: Prioritize proving definitions over theorems. The `adjoint` definition (C1 in AUDIT-ACTIONS.md) is the single highest-impact target. Tracked by `scripts/axiom-contagion.py` and `.contagion-db`.

### TD2. Sorry'd Typeclass Instances (Silent Typeclass Poisoning)
- Issue: 5 sorry'd typeclass instances inject unproved axioms via Lean's automatic typeclass resolution. No `sorry` is visible at use sites. This is fundamentally different from sorry'd definitions because the injection is *implicit* (the user never wrote the instance name).
- Files:
  - `PhysProof/Physics/QFT/FreeField/FockSpace.lean:745` — `BosonNParticleSpace.instCompleteSpace` (entire instance sorry'd). Severity: CRITICAL.
  - `PhysProof/Physics/QFT/FreeField/FockSpace.lean:841` — `FermionNParticleSpace.instCompleteSpace` (entire instance sorry'd). Severity: CRITICAL.
  - `PhysProof/Targets/GrandUnification.lean:96` — `instCompactSimpleSU3` (6/7 fields sorry'd). Severity: CRITICAL.
  - `PhysProof/Targets/GrandUnification.lean:105` — `instCompactSimpleSU5` (6/7 fields sorry'd). Severity: CRITICAL.
  - `PhysProof/Algebra/LieGroup/CompactSimple.lean:3458` — `SOSimple` (1/7 fields sorry'd: `noSmallSubgroups`). Severity: HIGH.
- Impact: Any code using `BosonNParticleSpace` or `FermionNParticleSpace` silently inherits unproved completeness. The entire FockSpace → ScalarField → mass gap chain is tainted.
- Fix approach: Prove completeness for n-particle spaces (requires `bosonSectorCore`/`fermionSectorCore` first). Port SU(3)/SU(5) instances from `CompactSimple.lean` infrastructure where `instCompactSimpleLieGroupSU.simple` and `SOSimple.simple` were proved in session 131. Tracked by `scripts/instance-sorry-audit.py`.

### TD3. True Placeholder Fields in Structures
- Issue: 5 structure fields are `True := trivial` instead of real mathematical conditions. These are invisible to sorry scanning (no `sorry` token) and silently weaken every theorem using the structure. 41 "done" proofs exist in files containing True-field structures and may be vacuously valid.
- Files:
  - `PhysProof/Algebra/LieGroup/Representations.lean:111` — `LieGroupRep.smooth : True := trivial`. Smoothness of the representation map G -> GL(V) is not enforced. Severity: CRITICAL (weakens all representation theory).
  - `PhysProof/Geometry/FiberBundle/Connection.lean:136` — `LieAlgValued1Form.smooth : True := trivial`. Smoothness of connection 1-forms not enforced. Severity: CRITICAL (weakens gauge theory).
  - `PhysProof/Geometry/FiberBundle/Curvature.lean:184` — `LieAlgValued2Form.smooth : True`. Smoothness of curvature 2-forms not enforced. Severity: CRITICAL (weakens curvature computations).
  - `PhysProof/Analysis/FunctionalIntegral/GaussianMeasure.lean:139` — `GaussianMeasure.charFunction` is `True := fun _ => trivial`. The Fourier transform identity for Gaussian measures is not stated. Severity: HIGH.
  - `PhysProof/Foundations/AlgorithmicInfo/AlgorithmicProbability.lean:124` — `PrefixFreeSet.kraft_inequality : True`. The Kraft inequality (`sum 2^{-|p|} <= 1`) is not enforced. Severity: HIGH.
- Impact: Every theorem downstream of these structures (gauge invariance, YM equations, curvature computations, Gaussian measure properties, algorithmic probability bounds) is vacuously valid. The smoothness placeholders are the most damaging because they affect the entire geometry/gauge theory track.
- Fix approach: Replace `True` with genuine smoothness conditions. For `LieGroupRep.smooth`: `Smooth I (modelWithCornersSelf (V ->L[k] V)) rho`. Requires Mathlib's `SmoothManifoldWithCorners` infrastructure (partially available). Tracked by `scripts/structure-field-audit.py`.

### TD4. Bare Prop Fields in Axiom Structures
- Issue: Several structures have fields typed as bare `Prop` with no mathematical constraints. Unlike True placeholders (which the struct-field audit catches), bare Props pass ALL automated checks and can be instantiated with `True` for every field, making dependent theorems trivially satisfiable.
- Files:
  - `PhysProof/Physics/QFT/Axioms/LCQFT.lean:75` — `GlobHypSpacetime.isGloballyHyperbolic : Prop` and `hasCauchySurface : Prop` (2/4 fields are bare Prop). Severity: HIGH. These should be actual predicates on the carrier type using causal structure.
  - `PhysProof/Physics/QFT/Axioms/LCQFT.lean:91` — `LocMorphism.causallyConvex : Prop` and `preservesOrientation : Prop` (2/12 fields are bare Prop). Severity: HIGH.
  - `PhysProof/Physics/QFT/Constructive/SymmetryRecovery.lean:131` — `LatticeSymmetryStatus` was restructured in session 133 but the vacuous axiom audit (session 141) still flags it. Verify current state.
- Impact: The entire LCQFT functor (`LocCovQFT`, `LocCovQFTTheory`) is built on top of `GlobHypSpacetime` with its bare Prop fields. Any theorem about locally covariant QFT is trivially satisfiable.
- Fix approach: Replace bare `Prop` fields with constrained types encoding actual mathematical content. For `isGloballyHyperbolic`: a predicate involving causal curves and compact sets. Requires Lorentzian geometry formalization that does not yet exist in Mathlib. Tracked by `scripts/vacuous-axiom-audit.py`.

### TD5. 42 Nuclear `import Mathlib` Statements
- Issue: 42 files use `import Mathlib` which imports the entire 4M+ line library. This makes dependency tracking opaque, increases incremental build times, and obscures which Mathlib modules are actually needed.
- Files: Distributed across all tracks. Key offenders:
  - `PhysProof/Geometry/FiberBundle/Connection.lean`
  - `PhysProof/Geometry/FiberBundle/Curvature.lean`
  - `PhysProof/Geometry/FiberBundle/PrincipalBundle.lean`
  - `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean`
  - `PhysProof/Physics/QFT/FreeField/FockSpace.lean`
  - All 8 GUT files
  - All QuantumDarwinism files
  - All classical physics files
- Impact: Build isolation is poor. A change in any Mathlib file can trigger unnecessary rebuilds. Dependency graphs are meaningless for these files.
- Fix approach: Progressively narrow to specific submodule imports as files are actively edited. Not blocking but improves build isolation and clarity.

### TD6. 2292 Dangling Dependency References in Sorry-DB
- Issue: The `blocks`/`blocked_by` fields in `.sorry-db` use short node-level names (e.g., `matrix_lie`, `digital_physics`, `principal_bundle`) that do not match any sorry entry's `decl_name`. Only 10 references resolve correctly.
- Files: `.sorry-db` (all entries with `blocks`/`blocked_by` fields)
- Impact: The dependency graph validation (`scripts/validate-deps.py`) reports 2294+ issues, making it effectively useless. Blocking relationships cannot be validated or traversed programmatically.
- Fix approach: Run `python3 scripts/validate-deps.py --fix` to either update short names to match actual decl_names, or redesign the schema to clearly separate node-level vs sorry-level references.

## Known Bugs

### BUG1. `isNonGaussian_implies_isNontrivial` — FALSE Statement
- Symptoms: The theorem claims that non-Gaussian implies nontrivial, but a 1-dimensional Hilbert space with scalar multiplication as the field map provides a counterexample (non-Gaussian but trivial).
- Files: `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean:826`
- Trigger: Attempting to prove the theorem leads to an impossible proof obligation.
- Workaround: A replacement theorem `isNonGaussian_implies_field_nonzero` was added in session 141 and proved sorry-free. The old statement should be removed or marked as deprecated. Status: stuck in sorry-db.

### BUG2. `massGap_equivalence` — FALSE Statement (Missing Hypothesis)
- Symptoms: Takes unrelated `(wightman, os)` as independent parameters with no Wick rotation link hypothesis. Without a structural connection between the Wightman and Euclidean theories, the equivalence cannot be stated.
- Files: `PhysProof/Physics/QFT/Constructive/WickRotation.lean:252`
- Trigger: No proof is possible without a `WickRotation` structure linking the two theories.
- Workaround: Add a `WickRotation` link hypothesis connecting the Wightman and OS parameters.

### BUG3. `norm_sq_stepApprox_diff_le` — FALSE Statement (Incorrect Bound)
- Symptoms: The RHS `4 * C^2 * (‖E_m x‖^2 - ‖E_n x‖^2)` only measures the annular contribution but the LHS includes an inner refinement term that the bound does not account for.
- Files: `PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean:640`
- Trigger: The bound is too tight. The inner refinement from finer partitions contributes additional terms.
- Workaround: Reformulate the RHS to account for both annular and inner refinement terms. This sorry blocks 6 downstream nodes (`bf_bridge`, `corr_decay`, `digital_physics`, `neural_verification`, `pvm_bridge`, `spectral_measure`).

### BUG4. `haltSimulation` — FALSE Statement (Deprecated)
- Symptoms: Invalid in the case where rmStep returns `none` due to invalid PC, causing the BF loop to never terminate.
- Files: `PhysProof/Foundations/ItFromBit/TuringComplete.lean:930`
- Trigger: When the register machine PC is out of bounds.
- Workaround: Use `haltSimulation_of_halt` which handles the invalid-PC case.

### BUG5. `brainfuck_simulates_register_machine` — FALSE Statement (Deprecated)
- Symptoms: Uses arbitrary starting state `s0` instead of initial (zero) state. The simulation only works from the initial state.
- Files: `PhysProof/Foundations/ItFromBit/TuringComplete.lean:4671`
- Trigger: Attempting to prove with arbitrary s0 is impossible.
- Workaround: Use `brainfuck_simulates_register_machine_from_zero` which starts from the zero state.

### BUG6. `tensorToLinearMap` — Basis-Dependent (Session 092)
- Symptoms: The map is NOT basis-independent as originally documented.
- Files: `PhysProof/Foundations/QuantumDarwinism/Envariance.lean:513`
- Trigger: Using different bases yields different maps.
- Workaround: Document the basis dependency; reformulate if needed for downstream use.

## Security Considerations

### SEC1. No Secrets in Repository
- Risk: The `.env` file contains API keys for dashboard deployment (Cloudflare, emission endpoints). The file is in `.gitignore` but the `setup-worktree.sh` script copies it to worktrees.
- Files: `.env` (existence noted only, never read), `scripts/setup-worktree.sh`
- Current mitigation: `.env` is gitignored. The `setup-worktree.sh` copies it for sub-agent emission.
- Recommendations: Verify `.env` is never accidentally committed. The worktree copies should be cleaned up by `prune-worktrees.sh`.

### SEC2. `@[csimp]` Axiom Smuggling Vector
- Risk: The `@[csimp]` attribute can silently corrupt `native_decide` proofs if the csimp lemma depends on `sorry` or a false axiom. There is 1 `@[csimp]` declaration in the codebase and 71 `native_decide` uses.
- Files: `PhysProof/Foundations/Metatheory/VExpr.lean:57` (csimp reference, not actual csimp declaration — needs verification). `native_decide` usage concentrated in `PhysProof/Foundations/ItFromBit/Brainfuck.lean`, `PhysProof/Foundations/ItFromBit/GapCorrectness.lean`, `PhysProof/Foundations/ItFromBit/GapCorrectnessComputation.lean`.
- Current mitigation: `scripts/csimp-scan.sh` scans for csimp/implemented_by/extern declarations every session.
- Recommendations: Manually verify the single `@[csimp]` lemma's axiom dependencies with `#print axioms`.

### SEC3. Tautological Proofs Inflating "Done" Count
- Risk: 11 tautological proofs pass all checks but prove nothing meaningful. 1 is a false-done in sorry-db (`gluonRep_dim`). The "done" count (507) may overstate real mathematical progress.
- Files:
  - `PhysProof/Algebra/LieGroup/Representations.lean:1286` — `gluonRep_dim` (definitional rfl, false-done in sorry-db)
  - `PhysProof/Foundations/QuantumDarwinism/NonlocalRealism.lean:114` — `quantum_classical_without_LHV` (conclusion restates hypotheses)
  - `PhysProof/Physics/QFT/Axioms/CPTTheorem.lean:362` — `cpt_preserves_mass_gap` (conclusion restates hypothesis)
  - 7 additional medium-severity definitional rfl tautologies across `MatrixLieGroup.lean`, `PVMBridge.lean`, `PredictionEquivalence.lean`, `Task.lean`, `AnomalyCancellation.lean`, `StandardModelGroup.lean`, `ConstructiveProofChain.lean`
- Current mitigation: `scripts/tautology-audit.py` detects these patterns.
- Recommendations: Reclassify `gluonRep_dim` as vacuous. Strengthen `quantum_classical_without_LHV` and `cpt_preserves_mass_gap` to derive genuinely new conclusions.

## Performance Bottlenecks

### PERF1. GapCorrectnessComputation.lean — 800M Heartbeat Declarations
- Problem: 9 declarations in this file require `set_option maxHeartbeats 800000000` (800 million — 4000x the default). Build time for this file alone was historically 2 hours; reduced to ~30 minutes by separating computational declarations from logical assembly.
- Files: `PhysProof/Foundations/ItFromBit/GapCorrectnessComputation.lean` (1289 lines, 9 high-heartbeat declarations at lines 254, 261, 270, 414, 427, 440, 453, 623, 638)
- Cause: Exhaustive `native_decide` checks and BF program execution step-throughs that require enormous reduction steps.
- Improvement path: Already partially mitigated by isolating computationally expensive proofs into this dedicated file. Further improvement: cache olean artifacts aggressively; avoid rebuilding unless this file changes. Full `lake build` takes the codebase from ~0 to ~30 min with Mathlib cache.

### PERF2. CompactSimple.lean and MatrixLieGroup.lean — Heavy Computation
- Problem: Multiple declarations require 800K-6.4M heartbeats. These are the 2nd and 4th largest files (3591 and 3571 lines respectively).
- Files:
  - `PhysProof/Algebra/LieGroup/CompactSimple.lean` — 13 `maxHeartbeats` overrides, up to 6.4M at lines 2288, 2743
  - `PhysProof/Algebra/LieGroup/MatrixLieGroup.lean` — 5 `maxHeartbeats` overrides, up to 6.4M at line 3063, 3.2M at lines 3184, 3250
- Cause: Matrix arithmetic proofs involving explicit `!![...]` notation with `norm_num` and `decide` tactics. The elaborator struggles with concrete matrix computations.
- Improvement path: Extract concrete matrix computations into `native_decide` or `norm_num` extensions. Consider using `Decidable` instances and `decide` more strategically.

### PERF3. BandGap.lean — 9 High-Heartbeat Declarations
- Problem: 9 declarations need 400K-800K heartbeats for tight-binding model computations.
- Files: `PhysProof/Physics/CondensedMatter/BandGap.lean` (926 lines, overrides at lines 528, 535, 547, 557, 568, 585, 596, 647, 728)
- Cause: Explicit Bloch theory computations with matrix exponentials.
- Improvement path: Factor out matrix computation lemmas; use `norm_num` extensions.

### PERF4. 44 Total maxHeartbeats Overrides Across 8 Files
- Problem: 44 declarations across the codebase require heartbeat limit increases, indicating proofs that are computationally expensive for the elaborator.
- Files: `GapCorrectnessComputation.lean` (11), `CompactSimple.lean` (13), `BandGap.lean` (9), `MatrixLieGroup.lean` (5), `ScalarField.lean` (3), `Lagrangian.lean` (1), `YangMillsClassical.lean` (1), `SchrodingerEquation.lean` (1 — synthInstance.maxHeartbeats)
- Impact: Full project build is dominated by these files. Any touch to them triggers long rebuilds.
- Improvement path: Incremental — refactor hot-path proofs when files are touched for other reasons.

## Fragile Areas

### FRAG1. FockSpace.lean — Mathlib SymmetricPower Dependency
- Files: `PhysProof/Physics/QFT/FreeField/FockSpace.lean` (2423 lines, 9 open sorrys)
- Why fragile: 11 sorrys are blocked by Mathlib v4.29 lacking `InnerProductSpace` on `SymmetricPower`. The entire Boson/Fermion n-particle space construction (`bosonSectorCore`, `fermionSectorCore`, `bosonSymInner`, `bosonSectorInner`) depends on this missing infrastructure. The `bosonZeroCore` (0-particle case) is proved concretely, but n>=1 requires the Gram permanent double-quotient lift which needs a conjugate-multilinear `PiTensorProduct.lift` that Mathlib lacks.
- Safe modification: Only touch the 0-particle sector or the already-proved helpers (`bosonGramPerm_conj`, `bosonGramMultilinear_right`, etc.). Do not attempt to change the n-particle inner product construction without first checking Mathlib for `SymmetricPower` / `PiTensorProduct` updates.
- Test coverage: 0-particle sector has concrete proofs. n>=1 sector is entirely sorry'd.

### FRAG2. SpectralTheorem.lean — Highest Sorry Concentration
- Files: `PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean` (2494 lines, 13 open sorrys)
- Why fragile: The spectral theorem is the foundation for quantum mechanics. Multiple proof strategies have been attempted across sessions (bounded transform, pushforward measures, step approximations). The file contains 5 TODO comments indicating unresolved technical approaches. 8 sorrys lack documentation.
- Safe modification: The pushforward construction (`pushforwardMeasure`, `pushforward_stepApprox_unfold`, `pushforward_integralBounded_eq`) is the active strategy. Avoid introducing alternative constructions that would conflict. The `constructSpectralPVM` at line 210 has a statement bug flagged in `.audit-db`.
- Test coverage: `functionalCalculus_polynomial` is proved but depends on `sorryAx` via axiom trace.

### FRAG3. SpectralMeasure.lean — Statement Bug Blocking 6 Nodes
- Files: `PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean` (3028 lines, 4 open sorrys)
- Why fragile: `norm_sq_stepApprox_diff_le` has a FALSE statement (see BUG3) that blocks 6 downstream nodes including the entire PVM bridge path. `integralDomain_dense` and `cauchySeq_truncIntegrals` each unblock 6 nodes but depend on getting the step approximation bounds right.
- Safe modification: Fix `norm_sq_stepApprox_diff_le` statement first (reformulate RHS). Then work on `integralDomain_dense` and `cauchySeq_truncIntegrals`.
- Test coverage: Most helpers are proved; the integration theory layer has gaps.

### FRAG4. Geometry Track — True Placeholders Throughout
- Files:
  - `PhysProof/Geometry/FiberBundle/Connection.lean` (4 open sorrys, True placeholder at line 136)
  - `PhysProof/Geometry/FiberBundle/Curvature.lean` (7 TODOs, True placeholder at line 184)
  - `PhysProof/Algebra/LieGroup/Representations.lean` (True placeholder at line 111)
- Why fragile: The smoothness placeholders mean every geometric theorem is vacuously valid. Any "proof" in these files that depends on smoothness is not a real proof. Changing the placeholders to real conditions will break downstream proofs that relied on `True`.
- Safe modification: When replacing True with real smoothness, expect cascading breakage. Start from the leaf structures (`LieAlgValued2Form`) and work inward. Each fix will reveal which "done" proofs were vacuously relying on `True`.
- Test coverage: Gauge invariance (`wilsonAction_gauge_invariant`) is proved concretely and does NOT depend on smoothness (it's algebraic). The classical YM action and field equations DO depend on smoothness.

### FRAG5. WightmanAxioms.lean — Central Dependency Hub
- Files: `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean` (1026 lines, 3 open sorrys)
- Why fragile: This file defines the 7 Wightman axioms that everything in Phase 3+ depends on. The `wightmanFunction` and `schwingerDysonCondition` definitions are sorry'd, each blocking 6 nodes. The W6 covariance and W3 spectral condition have been noted as True placeholders historically. One theorem (`isNonGaussian_implies_isNontrivial`) is a known false statement (stuck).
- Safe modification: Do not change the `WightmanTheory` structure or `WightmanAxiom` typeclass without checking all downstream imports. Focus on proving the sorry'd definitions rather than restructuring.
- Test coverage: `isNonGaussian_implies_field_nonzero` is the proved replacement for the false statement.

## Scaling Limits

### SCALE1. Parallel Session Agent Count
- Current capacity: 6-8 agents work reliably within API rate limits.
- Limit: 12 agents consistently exhaust the 20x subscription budget within ~8 minutes (observed sessions 134, 141 where 8/12 agents were rate-limited).
- Scaling path: Use 6-8 agents instead of 12. Or request higher rate limits from Anthropic API.

### SCALE2. Sorry-DB Size and Query Performance
- Current capacity: 637 entries (130 open + 507 done), 32K lines of JSON.
- Limit: JSON parsing is fast but the 2292 dangling dependency references make any graph traversal unreliable.
- Scaling path: Fix the dependency reference schema (TD6). Consider SQLite if the DB grows beyond 1000 entries.

### SCALE3. Full Project Build Time
- Current capacity: ~30 minutes for full `lake build` with cached Mathlib oleans.
- Limit: 9 files with high-heartbeat declarations dominate build time. `GapCorrectnessComputation.lean` alone can take 30+ minutes if its oleans are invalidated.
- Scaling path: Keep computational proofs isolated in dedicated files. Ensure `lake exe cache get` is run before builds. Never invalidate `GapCorrectnessComputation.lean` unnecessarily.

## Dependencies at Risk

### DEP1. Mathlib SymmetricPower — Missing InnerProductSpace
- Risk: 11 FockSpace sorrys are permanently blocked until Mathlib provides `InnerProductSpace` on `SymmetricPower`. This has been a known blocker for multiple sessions.
- Impact: The entire Boson/Fermion Fock space construction, and by extension the free scalar field and mass gap milestone, cannot be completed.
- Migration plan: Wait for Mathlib v4.30+ or develop a workaround using quotient types directly (bypass `SymmetricPower` and construct inner product on the quotient). The `bosonZeroCore` (n=0) proof demonstrates the quotient approach works for the trivial case.

### DEP2. Mathlib Lorentzian Geometry — Not Available
- Risk: The LCQFT functor, GlobHypSpacetime, and causal structure definitions all require Lorentzian geometry that Mathlib does not formalize. The bare Prop fields in LCQFT (TD4) are a direct consequence.
- Impact: Phase 8 (Pregeometry) and LCQFT development are structurally limited.
- Migration plan: Define minimal Lorentzian geometry structures within PhysProof as needed. Accept that some axiom structures will remain partially abstract until Mathlib upstream provides the infrastructure.

### DEP3. Mathlib SmoothManifoldWithCorners — Partial Availability
- Risk: The True placeholder smoothness fields (TD3) cannot be fully replaced without smooth manifold infrastructure for Lie groups. `SmoothManifoldWithCorners` exists in Mathlib but `SmoothMap G GL(V)` for Lie group representations requires additional setup.
- Impact: Geometry track (Connection, Curvature, Representations) remains vacuously valid for smoothness-dependent theorems.
- Migration plan: Incrementally use available Mathlib smooth manifold infrastructure. The `TangentSpace` TODO comments in `Connection.lean:85,92` track the specific missing pieces.

### DEP4. Lean-QuantumInfo — Local Fork
- Risk: The project depends on a local fork of [Lean-QuantumInfo](https://github.com/Timeroot/Lean-QuantumInfo) bumped to v4.29.0-rc6. If the upstream diverges significantly, the fork may become unmaintainable.
- Impact: Quantum Darwinism bridge (`QuantumInfoBridge.lean`) depends on CPTP maps and SSA from this library.
- Migration plan: Monitor upstream for toolchain bumps. The fork is minimal (toolchain version only).

## Missing Critical Features

### MISS1. Proven `adjoint` Definition
- Problem: The `adjoint` OVD definition in `OperatorValuedDistribution.lean:245` is currently constructed using `adjointFieldMap` which itself depends on `adjointFieldMap_vec` (sorry'd). This is the largest single contagion source.
- Blocks: 34 downstream declarations including `adjoint_isClosed`, `IsSelfAdjoint.isClosed`, eigenvalue lemmas for the Gram operator, and the Hilbert-Schmidt norm basis independence proof.

### MISS2. Proven `freeScalarField` Definition
- Problem: The free scalar field construction (`ScalarField.lean:676`) is sorry'd because it requires Fock space infrastructure that depends on the SymmetricPower blocker.
- Blocks: The `free_scalar_has_mass_gap` milestone — the first complete proof target (free scalar field satisfying Wightman axioms with mass gap = m).

### MISS3. PVM Construction for Bounded Operators
- Problem: `spectralPVM` in `PVMBridge.lean:283` is sorry'd. Constructing the scalar PVM measure from bilinear form data requires understanding the exact Mathlib API for constructing measures.
- Blocks: `bounded_spectral_theorem` and the spectral theory chain.

## Test Coverage Gaps

### TEST1. No Standalone Test Suite
- What's not tested: The project uses `#check`, `example`, and `assert_no_sorry` guards inline but has no dedicated test runner or test files beyond scattered examples. The `lake build PhysProof.Test` target referenced in CLAUDE.md does not appear to have corresponding test files in the pattern described.
- Files: No `Test/` directory with systematic `FooTest.lean` files exists.
- Risk: Regressions can only be caught by full `lake build` (which catches type errors) and the 21-dimension integrity system (which catches semantic issues). Property-level testing of individual definitions is ad-hoc.
- Priority: Low — the type system and integrity system catch most issues. But dedicated test files for critical abstractions (e.g., `UnboundedOperator`, `SpectralMeasure`, `WightmanTheory`) would help validate physics fidelity.

### TEST2. 50 `@[nolint vacuousDecl]` Suppressions Across 24 Files
- What's not tested: 50 declarations have explicitly suppressed the vacuous declaration linter. While many are legitimate (Phase 6-8 capstone placeholders), each suppression is a point where the linter cannot catch regressions.
- Files: Concentrated in `PregeometryTarget.lean` (6), `DimensionalEmergence.lean` (4), `HolographicEntropy.lean` (4), `SymmetryBreaking.lean` (3), `WheelerDeWitt.lean` (3), `FaithfulEmbedding.lean` (3), and 17 other files.
- Risk: If a legitimate theorem is accidentally weakened to `True`, the `@[nolint vacuousDecl]` will suppress the warning. These files should be periodically reviewed.
- Priority: Medium — the suppressions are intentional but create blind spots.

### TEST3. 236 #lint Errors Across 3202 Declarations
- What's not tested: The `#lint` command reports 236 errors from 17 env_linters. These include simpNF issues, unused arguments, duplicate namespaces, and missing docstrings.
- Files: Distributed across the entire codebase. Not broken down by file in available data.
- Risk: simpNF issues can cause simp loops or redundant lemma application. Unused arguments may indicate incomplete implementations. Missing docstrings reduce maintainability.
- Priority: Medium — most are style issues, but simpNF problems can cause proof brittleness.

### TEST4. Statement Bug Rate (~8%)
- What's not tested: Session 141 found that 3 of 35 targeted sorrys (~8%) had false statements. This suggests systematic statement review is needed before proof campaigns.
- Files: All files with open sorrys.
- Risk: Sessions spent attempting impossible proofs waste significant compute time. At $20-50 per parallel session, each false statement costs real money.
- Priority: High — a pre-proof statement review pass would have high ROI.

---

*Concerns audit: 2026-04-03*
