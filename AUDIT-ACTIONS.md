# PhysProof Audit Actions -- Session 139

Generated: 2026-04-03

## Summary

| # | Check | Status | Findings | Action needed |
|---|-------|--------|----------|---------------|
| 1 | Sorry scan | PASS | 130 open, 504 done, 182 sorry tokens | Continue proving; top files: SpectralTheorem (13), FockSpace (9), MassGapFromLattice (7) |
| 2 | Vacuous declarations | WARN | 44 findings (41 high, 3 medium) | 36 True-conclusions + 5 exists-True + 2 field-True + 1 partial. Most are intentional placeholders in Phase 6-8 capstones |
| 3 | Axiom contagion | WARN | 27 sorry'd defs, 53 downstream poisoned, 2 critical chains | Fix `adjoint` (34 downstream) and `constructiveProofChain` (16 downstream); `free_scalar_has_mass_gap` milestone poisoned |
| 4 | Import hygiene | WARN | 42 nuclear `import Mathlib`, 10 heavy-import files, 0 dupes | Progressive narrowing; not blocking |
| 5 | Sorry documentation | WARN | 87% coverage (157/181 documented, 24 missing) | Document remaining 24 sorrys, concentrated in SpectralTheorem.lean and GrandUnification.lean |
| 6 | Structure field audit | FAIL | 5 True placeholders (3 critical, 1 high, 1 medium), 41 tainted done | Fix 3 critical smoothness fields in Representations, Connection, Curvature |
| 7 | Tautology audit | WARN | 11 tautological proofs (2 high, 9 medium), 1 false-done | Fix `gluonRep_dim` false-done; strengthen `quantum_classical_without_LHV` and `cpt_preserves_mass_gap` |
| 8 | Instance sorry audit | FAIL | 5 sorry'd instances, 15 sorry'd fields (4 critical, 1 high) | Fix FockSpace CompleteSpace instances and GrandUnification SU(3)/SU(5) instances |
| 9 | Vacuous axiom audit | FAIL | 9 structures, 25 bare Prop fields (5 critical, 2 high, 2 medium), 7 tainted done | Restructure QuantumToClassicalChain, LocCovQFTTheory, LatticeSymmetryStatus, WheelerDeWittEquation, DigitalPhysicsDefense |
| 10 | Noncomputable audit | PASS | 391 declarations; L1=0, L2=40, L3=351 | 40 Layer 2 constructive opportunities; 8 Classical.choice uses; 5 potentially removable aliases |
| 11 | Signature drift | PASS | 0 drift since last snapshot | No action needed |
| 12 | @[csimp] scan | WARN | 1 @[csimp] declaration, 71 native_decide uses | Audit the single @[csimp] in VExpr.lean for axiom dependencies |
| 13 | Dependency graph | WARN | 2294 dangling refs, 2 untracked def sorrys | blocks/blocked_by use short names not matching DB entries; fix or remove stale refs |

**Overall: 130 open sorrys, 504 done. 3 checks FAIL (structure fields, instance sorrys, vacuous axioms). 7 checks WARN. 3 checks PASS clean.**

---

## Critical Actions (must fix before next milestone)

### C1. `adjoint` definition sorry poisons 34 downstream declarations
- **Source**: Axiom contagion (check #3)
- **File**: `PhysProof/Analysis/Distribution/OperatorValuedDistribution.lean:224`
- **Issue**: `adjoint` is a sorry'd `def` whose value propagates into 34 downstream declarations including `hilbertSchmidtNormSq_basis_independent`, `adjoint_isClosed`, `IsSelfAdjoint.isClosed`, etc. This is the single largest contagion source.
- **Action**: Prove the `adjoint` definition or restructure to use Mathlib's adjoint where possible. This is the highest-impact single sorry in the project.
- **Priority**: CRITICAL

### C2. `free_scalar_has_mass_gap` milestone is POISONED
- **Source**: Axiom contagion (check #3)
- **File**: `PhysProof/Physics/QFT/FreeField/ScalarField.lean:676` (`freeScalarField` def)
- **Issue**: The milestone theorem `free_scalar_has_mass_gap` depends on sorry'd `freeScalarField` definition, which itself depends on FockSpace construction. 4 downstream declarations affected.
- **Action**: Prove `freeScalarField` definition. Requires Fock space infrastructure (`bosonSectorCore`, `fermionSectorCore`, `bosonSymInner`).
- **Priority**: CRITICAL (blocks milestone)

### C3. FockSpace sorry'd instances silently poison downstream code
- **Source**: Instance sorry audit (check #8)
- **Files**:
  - `PhysProof/Physics/QFT/FreeField/FockSpace.lean:745` -- `BosonNParticleSpace.instCompleteSpace` (entire instance sorry'd)
  - `PhysProof/Physics/QFT/FreeField/FockSpace.lean:841` -- `FermionNParticleSpace.instCompleteSpace` (entire instance sorry'd)
- **Issue**: Any code using `BosonNParticleSpace` or `FermionNParticleSpace` silently inherits unproved completeness via typeclass resolution. No `sorry` visible at use sites.
- **Action**: Prove completeness for n-particle spaces. May require `bosonSectorCore`/`fermionSectorCore` definitions first.
- **Priority**: CRITICAL (silent axiom injection)

### C4. GrandUnification sorry'd instances for SU(3) and SU(5)
- **Source**: Instance sorry audit (check #8)
- **Files**:
  - `PhysProof/Targets/GrandUnification.lean:96` -- `instCompactSimpleSU3` (6/7 fields sorry'd)
  - `PhysProof/Targets/GrandUnification.lean:106` -- `instCompactSimpleSU5` (6/7 fields sorry'd)
- **Issue**: These instances are needed for the Grand Unified Proof capstone. 6 of 7 fields (topGroup, compact, connected, non_abelian, simple, ...) are sorry'd. Also flagged as untracked def sorrys by dependency validation.
- **Action**: Port from `CompactSimple.lean` infrastructure where `instCompactSimpleLieGroupSU.simple` and `SOSimple.simple` were proved in session 131.
- **Priority**: CRITICAL

### C5. Three critical True placeholder smoothness fields
- **Source**: Structure field audit (check #6)
- **Files**:
  - `PhysProof/Algebra/LieGroup/Representations.lean:111` -- `LieGroupRep.smooth : True := trivial`
  - `PhysProof/Geometry/FiberBundle/Connection.lean:136` -- `LieAlgValued1Form.smooth : True := trivial`
  - `PhysProof/Geometry/FiberBundle/Curvature.lean:184` -- `LieAlgValued2Form.smooth : True`
- **Issue**: Smoothness conditions on Lie group representations, connections, and curvature 2-forms are reduced to `True`. Every theorem downstream that uses these structures (gauge invariance, YM equations, curvature computations) is vacuously valid. 41 "done" proofs in affected files may be tainted.
- **Action**: Replace `True` with genuine smoothness conditions. For `LieGroupRep.smooth`: `Smooth I (𝓘(𝕜, V →L[𝕜] V)) ρ`. For `LieAlgValued1Form.smooth`: appropriate smoothness on the form. Requires Mathlib's smooth manifold infrastructure.
- **Priority**: CRITICAL (weakens all geometry/gauge theory)

### C6. Five critical vacuous axiom structures
- **Source**: Vacuous axiom audit (check #9)
- **Files**:
  - `PhysProof/Foundations/QuantumDarwinism/NonlocalRealism.lean:101` -- `QuantumToClassicalChain` (4/4 fields bare Prop)
  - `PhysProof/Physics/QFT/Axioms/LCQFT.lean:143` -- `LocCovQFTTheory` (2/2 fields bare Prop)
  - `PhysProof/Physics/QFT/Constructive/SymmetryRecovery.lean:131` -- `LatticeSymmetryStatus` (4/4 fields bare Prop)
  - `PhysProof/Physics/Quantum/WheelerDeWitt.lean:76` -- `WheelerDeWittEquation` (3/3 fields bare Prop)
  - `PhysProof/Targets/DigitalPhysicsBootstrap.lean:678` -- `DigitalPhysicsDefense` (6/6 fields bare Prop)
- **Issue**: These structures can be instantiated with `True` for every field, making all dependent theorems trivially satisfiable. No sorry, no True -- just unrestricted Prop fields that carry zero mathematical content.
- **Action**: Replace bare `Prop` fields with constrained types that encode actual mathematical content (e.g., `hamiltonianConstraint : WDWOperator H L -> Prop` should become a specific PDE constraint, not arbitrary Prop). Prioritize `LocCovQFTTheory` (feeds into LCQFT functor) and `LatticeSymmetryStatus` (feeds into constructive QFT pipeline).
- **Priority**: CRITICAL

---

## High Priority Actions

### H1. `constructiveProofChain` sorry poisons 16 downstream declarations
- **Source**: Axiom contagion (check #3)
- **File**: `PhysProof/Targets/ConstructiveProofChain.lean:205`
- **Issue**: This sorry'd `def` is used by `chainLength`, `provedStepCount`, `sorryStepCount`, `partialStepCount`, `chain_has_ten_steps`, etc. 14 direct users, 16 total downstream.
- **Action**: Define the constructive proof chain concretely rather than sorry'ing the definition.
- **Priority**: HIGH

### H2. `SOSimple.noSmallSubgroups` sorry'd instance field
- **Source**: Instance sorry audit (check #8)
- **File**: `PhysProof/Algebra/LieGroup/CompactSimple.lean:3458`
- **Issue**: SO(n) `CompactSimpleLieGroup` instance has 1/7 fields sorry'd (`noSmallSubgroups`). While less severe than the SU(3)/SU(5) instances, it still introduces a silent axiom.
- **Action**: Prove `noSmallSubgroups` for SO(n). This is a standard result from Lie group theory (compact Lie groups have no small subgroups by Gleason-Yamabe).
- **Priority**: HIGH

### H3. `PrefixFreeSet.kraft_inequality` True placeholder
- **Source**: Structure field audit (check #6)
- **File**: `PhysProof/Foundations/AlgorithmicInfo/AlgorithmicProbability.lean:124`
- **Issue**: The Kraft inequality (`sum of 2^{-|p|} <= 1` over prefix-free programs) is reduced to `True`. This weakens the entire algorithmic probability foundation.
- **Action**: Implement the actual Kraft inequality as a structure field constraint.
- **Priority**: HIGH

### H4. `gluonRep_dim` false-done in sorry-db
- **Source**: Tautology audit (check #7)
- **File**: `PhysProof/Algebra/LieGroup/Representations.lean:1286`
- **Issue**: Marked "done" in sorry-db but is a definitional `rfl` tautology (unfolds the definition to itself). Should not count as a genuine proof.
- **Action**: Either reclassify as vacuous in sorry-db or strengthen the underlying theorem to prove something non-trivial.
- **Priority**: HIGH

### H5. `quantum_classical_without_LHV` is tautological
- **Source**: Tautology audit (check #7)
- **File**: `PhysProof/Foundations/QuantumDarwinism/NonlocalRealism.lean:114`
- **Issue**: All conclusion conjuncts appear verbatim in the hypotheses. The theorem restates its assumptions as its conclusion.
- **Action**: Strengthen the theorem to derive genuinely new conclusions from the hypotheses (e.g., deriving classicality from QD + Bell violations).
- **Priority**: HIGH

### H6. `cpt_preserves_mass_gap` is tautological
- **Source**: Tautology audit (check #7)
- **File**: `PhysProof/Physics/QFT/Axioms/CPTTheorem.lean:362`
- **Issue**: Conclusion `qft.hasMassGap Delta` restates a hypothesis. The theorem claims CPT preserves the mass gap but actually just assumes it.
- **Action**: Reformulate to derive the mass gap property of the CPT-transformed theory from the original theory's mass gap.
- **Priority**: HIGH

### H7. Two high-severity vacuous axiom structures
- **Source**: Vacuous axiom audit (check #9)
- **Files**:
  - `PhysProof/Physics/QFT/Axioms/LCQFT.lean:75` -- `GlobHypSpacetime` (2 bare Prop / 4 total)
  - `PhysProof/Physics/QFT/Axioms/LCQFT.lean:91` -- `LocMorphism` (2 bare Prop / 12 total)
- **Issue**: `isGloballyHyperbolic`, `hasCauchySurface`, `causallyConvex`, `preservesOrientation` are bare Props with no mathematical constraints.
- **Action**: Replace with actual mathematical conditions using Lorentzian geometry predicates.
- **Priority**: HIGH

### H8. Sorry documentation gaps (24 undocumented sorrys)
- **Source**: Sorry documentation audit (check #5)
- **Files**: Concentrated in:
  - `PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean` (8 undocumented)
  - `PhysProof/Targets/GrandUnification.lean` (4+ undocumented)
  - `PhysProof/Foundations/ItFromBit/HardwareInTheLoop.lean` (1)
  - `PhysProof/Linter.lean` (1)
  - `PhysProof/Targets/ConstructiveProofChain.lean` (1)
- **Action**: Add `-- SORRY STATUS:` blocks with difficulty, strategy, reference, and dependencies for each undocumented sorry.
- **Priority**: HIGH

---

## Medium Priority Actions

### M1. 42 nuclear `import Mathlib` statements
- **Source**: Import hygiene (check #4)
- **Issue**: 42 files use `import Mathlib` (imports the entire library). This is fine for compilation (Mathlib caching handles it) but makes dependency tracking opaque.
- **Action**: Progressively narrow to specific submodule imports. Start with files being actively edited. Not blocking but improves build isolation and clarity.
- **Priority**: MEDIUM

### M2. 40 Layer 2 noncomputable declarations
- **Source**: Noncomputable audit (check #10)
- **Issue**: 40 declarations in the Information Bridge layer (Layer 2) are noncomputable, mostly due to analysis type dependencies (ℝ, ℂ, norms). 8 use `Classical.choice` directly, 5 are potentially removable type aliases.
- **Key files**: `QuantumDarwinism/DensityOperator.lean` (10), `QuantumDarwinism/Envariance.lean` (4), `QuantumDarwinism/Einselection.lean` (4), `AlgorithmicProbability.lean` (1), `BornRuleFromBits.lean` (1), `Units.lean` (2)
- **Action**: For the 5 potentially removable aliases, check if `noncomputable` can be dropped. For the 8 `Classical.choice` uses, consider constructive alternatives. For the analysis-type-dependent ones, consider providing parallel computable approximations.
- **Priority**: MEDIUM

### M3. `Constructor.retains_ability` True placeholder
- **Source**: Structure field audit (check #6)
- **File**: `PhysProof/Foundations/ConstructorTheory/Task.lean:211`
- **Issue**: Constructor's ability-retention property is `True`. Less critical than smoothness fields but still weakens constructor theory foundations.
- **Action**: Replace with a genuine retention predicate.
- **Priority**: MEDIUM

### M4. Two medium-severity vacuous axiom structures
- **Source**: Vacuous axiom audit (check #9)
- **Files**:
  - `PhysProof/Foundations/Pregeometry/TensorNetwork.lean:129` -- `HaPPYCode.isPerfect` (1 bare Prop / 5 total)
  - `PhysProof/Physics/QFT/Constructive/WickRotation.lean:108` -- `WickRotation.twoPointCompatible` (1 bare Prop / 1 total)
- **Action**: Replace bare Prop with constrained mathematical content.
- **Priority**: MEDIUM

### M5. Definitional rfl tautologies (7 medium findings)
- **Source**: Tautology audit (check #7)
- **Files**:
  - `MatrixLieGroup.lean:3517` -- `logSobolevConstant_eq_curvature`
  - `PVMBridge.lean:220` -- `cfcApply_toClm`
  - `PredictionEquivalence.lean:190` -- `computable_physics_complete_bridge`
  - `Task.lean:173` -- `task_compose_id_right`
  - `AnomalyCancellation.lean:245` -- `anomaly_cancels_spin10_spinor`
  - `StandardModelGroup.lean:453` -- `weinbergAngle_GUT_value`
  - `ConstructiveProofChain.lean:495,554` -- `bakryEmery_proved`, `total_proved_count`
- **Issue**: These theorems prove something by `rfl` that trivially unfolds a definition. While not harmful, they inflate the "done" count without real mathematical content.
- **Action**: Review whether these serve a documentation purpose (sanity checks) or should be strengthened. For `rfl` proofs of definitional equalities, these are fine as long as they're not counted as mathematical progress.
- **Priority**: MEDIUM

### M6. 10 heavy-import files (>8 imports)
- **Source**: Import hygiene (check #4)
- **Files**: `GaussianMeasure.lean` (10), `HilbertSchmidt.lean` (12), `PVMBridge.lean` (10), `Semigroup.lean` (9), `PoincareGroup.lean` (9), `ClusterExpansion.lean` (9), `ConstructiveProofChain.lean` (10), `GrandUnification.lean` (11), `PregeometryTarget.lean` (11), `SpectralGapUndecidability.lean` (9)
- **Action**: Review whether all imports are actually used. Remove dead imports.
- **Priority**: MEDIUM

### M7. 2294 dangling dependency references in sorry-db
- **Source**: Dependency graph validation (check #13)
- **Issue**: The `blocks`/`blocked_by` fields use short names like `matrix_lie`, `digital_physics`, `principal_bundle`, `ym_mass_gap` that don't match any entry in the sorry-db. These are legacy references from earlier schema versions.
- **Action**: Run `python3 scripts/validate-deps.py --fix` to clean up or update the short names to match actual sorry-db entry names.
- **Priority**: MEDIUM

### M8. `@[csimp]` declaration in VExpr.lean needs audit
- **Source**: @[csimp] scan (check #12)
- **File**: `PhysProof/Foundations/Metatheory/VExpr.lean:57`
- **Issue**: One `@[csimp]` declaration found. If its proof depends on sorry or a false axiom, it could silently corrupt `native_decide` proofs.
- **Action**: Manually verify the `@[csimp]` lemma's axiom dependencies. Run `#print axioms` on it.
- **Priority**: MEDIUM

---

## Low Priority / Nice-to-have

### L1. Improve sorry documentation coverage from 87% to 95%+
- **Source**: Sorry documentation audit (check #5)
- **Action**: Add SORRY STATUS blocks to the remaining 24 undocumented sorrys as files are touched.
- **Priority**: LOW

### L2. Partially documented sorrys (19)
- **Source**: Sorry documentation audit (check #5)
- **Action**: Upgrade partial documentation to full SORRY STATUS blocks.
- **Priority**: LOW

### L3. Layer 2 constructive opportunities
- **Source**: Noncomputable audit (check #10)
- **Action**: For each of the 40 Layer 2 noncomputable declarations, evaluate whether a parallel computable approximation would be scientifically valuable.
- **Priority**: LOW

### L4. Trivial existence proofs
- **Source**: Tautology audit (check #7)
- **Files**:
  - `PredictionEquivalence.lean:190` -- `computable_physics_complete_bridge`
  - `AnomalyCancellation.lean:245` -- `anomaly_cancels_spin10_spinor`
- **Issue**: `exists x, x = f(...)` proved by `<f(...), rfl>`. Technically correct but mathematically trivial.
- **Action**: Evaluate whether these existential statements should be strengthened with additional properties beyond mere existence.
- **Priority**: LOW

---

## Deferred (known, not actionable now)

### D1. 41 high-severity vacuous declarations in Phase 6-8 capstones
- **Source**: Vacuous declarations (check #2)
- **Issue**: 36 True-conclusion theorems + 5 exists-True theorems across Pregeometry, GUT, WheelerDeWitt, DigitalPhysicsBootstrap, HolographicEntropy, SymmetryRecovery, JacobsonDerivation, etc. These are intentional placeholders for theorems whose full statements require infrastructure that doesn't exist yet.
- **Action**: As prerequisite infrastructure is built (e.g., smooth manifold Lie groups, Lorentzian geometry, causal sets), progressively replace True conclusions with genuine mathematical statements.
- **Blocking on**: Mathlib upstream infrastructure (smooth manifolds, Lorentzian geometry), Phase 1-4 completion

### D2. FockSpace infrastructure blocked by Mathlib
- **Source**: Known project blocker (memory)
- **Issue**: 11 FockSpace sorrys are blocked by Mathlib v4.29 lacking `InnerProductSpace` on `SymmetricPower`. The `bosonSectorCore`, `fermionSectorCore`, and `bosonSymInner` definitions depend on this.
- **Action**: Wait for Mathlib upstream or develop a workaround using quotient types directly.
- **Blocking on**: Mathlib v4.30+ or custom symmetric power infrastructure

### D3. `spectralPVM` definition sorry (PVMBridge.lean)
- **Source**: Axiom contagion (check #3)
- **File**: `PhysProof/Analysis/SpectralTheory/PVMBridge.lean:283`
- **Issue**: The spectral PVM construction is sorry'd, affecting `bounded_spectral_theorem`. This is the root of the entire spectral theory chain.
- **Action**: Construct scalar PVM measure mu_{x,y}(S) = <x, E(S)y> as MeasureTheory.Measure. This is the #1 priority from CLAUDE.md.
- **Blocking on**: Understanding the exact Mathlib API for constructing measures from bilinear forms

### D4. `sl2c_to_lorentz` sorry (not in current contagion scan -- may have been fixed)
- **Source**: Historical known issue (CLAUDE.md)
- **Issue**: Previously poisoned PoincareCover group law. Check if still an issue.
- **Action**: Verify current status.

---

## Code TODOs

These `-- TODO:` comments appear in the Lean source:

| File | Line | TODO |
|------|------|------|
| `Analysis/UnboundedOperator/SpectralTheorem.lean` | 1577 | Either prove convergence directly for eventually-constant sequences |
| `Analysis/UnboundedOperator/SpectralTheorem.lean` | 2288 | Adapt S to dyadic PVM discretization (session 117) |
| `Analysis/UnboundedOperator/SpectralTheorem.lean` | 2356 | Restructure via Stieltjes integrals or prove convergence for indicator functions |
| `Analysis/UnboundedOperator/StonesTheorem.lean` | 808 | Restructure to use TendstoLocallyUniformly.continuous |
| `Algebra/LieGroup/Representations.lean` | 111 | The representation rho is a smooth map G -> GL(V) (True placeholder) |
| `Geometry/FiberBundle/Curvature.lean` | 250 | Add d-omega term once exterior derivative on g-valued forms is available |
| `Targets/MassGapFromLattice.lean` | 174 | Strengthen type signature to relate correction to ... |
| `Targets/MassGapFromLattice.lean` | 626 | Strengthen type signature to norm-transferMatrix-beta le C once ... |

---

## Statistics Summary

```
Project Status:
  Open sorrys:     130 (182 sorry tokens)
  Done sorrys:     504
  Vacuous:         0
  Total entries:   634

  Completion:      79.5% (504/634)

Open sorrys by phase:
  Phase 0 (Skeleton):     4 open /  24 done
  Phase 1 (Unbounded Op): 31 open / 113 done
  Phase 2 (Geometry):     16 open / 124 done
  Phase 3 (Wightman):     29 open /  75 done
  Phase 4 (Free Field):   20 open /  57 done
  Phase 5 (YM Target):     4 open /   2 done
  Phase 6 (Info):          2 open /  11 done
  Phase 7 (Computable):    8 open /  18 done
  Phase 8 (Pregeometry):   8 open /  14 done
  Phase 9 (GUT):           6 open /  30 done
  Phase 10:                0 open /   2 done

Highest-concentration files:
  13 sorrys  SpectralTheorem.lean
   9 sorrys  FockSpace.lean
   7 sorrys  MassGapFromLattice.lean
   6 sorrys  CompactSimple.lean
   6 sorrys  Reconstruction.lean

Integrity check results:
  PASS:  3 (sorry scan, noncomputable, signature drift)
  WARN:  7 (vacuous, contagion, imports, sorry docs, tautology, csimp, deps)
  FAIL:  3 (structure fields, instance sorrys, vacuous axioms)
```

---

## Recommended Priority Order

1. **C1** -- Prove `adjoint` definition (Analysis/Distribution/OperatorValuedDistribution.lean) -- unblocks 34 downstream
2. **C5** -- Fix smoothness True placeholders in Representations, Connection, Curvature -- stops all geometry/gauge taint
3. **C6** -- Restructure 5 critical vacuous axiom structures -- restores mathematical content
4. **C3** -- Prove FockSpace CompleteSpace instances -- stops silent typeclass poisoning
5. **C2** -- Prove `freeScalarField` definition -- unblocks `free_scalar_has_mass_gap` milestone
6. **C4** -- Complete SU(3)/SU(5) CompactSimpleLieGroup instances in GrandUnification -- blocks Phase 9 capstone
7. **H1** -- Define `constructiveProofChain` concretely
8. **H3** -- Implement Kraft inequality for PrefixFreeSet
9. **H4-H6** -- Fix false-done and tautological proofs
10. **H8** -- Document 24 undocumented sorrys
