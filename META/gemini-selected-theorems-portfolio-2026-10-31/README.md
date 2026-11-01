# Selected Pure-Kernel Theorem Portfolio (`gemini-selected-theorems-portfolio-2026-10-31`)

## Summary

This directory records the expansion of [`verification/selected-theorems.json`](../../verification/selected-theorems.json) from 4 theorem roots to an **18-theorem, 18-module pure-kernel portfolio** on Lean `v4.36.0-rc2`.

Every theorem in the manifest satisfies all of the following invariants in the compiled Lean `4.36.0-rc2` environment:
1. **Declaration kind:** `theorem` (`ConstantInfo.thmInfo`) with `typeHasSorry = false` and `valueHasSorry = false`.
2. **Transitive axiom closure (`Lean.collectAxioms`):** `⊆ {propext, Classical.choice, Quot.sound}` (`0` `sorryAx`, `0` project axioms, `0` `Lean.ofReduceBool` / `Lean.trustCompiler` / `_native.native_decide`).
3. **Source-level regression guards:** Pinned by `assert_pure_kernel` and/or `assert_no_sorry` in its defining module.
4. **Honest scope contract:** Every entry in [`portfolio-inventory.json`](portfolio-inventory.json) carries an explicit `contract` block (`classification`, `mathematical_scope`, `physical_scope`, `allowed_axioms`, `companion_required`, `companion`, `companion_reason`) ready for [`verification/proof-contracts.json`](../../verification/proof-contracts.json) and `scripts/validate-proof-release.py`.

---

## Portfolio Table (18 Modules, 18 Theorems)

| # | Domain | Module | Theorem | Line | `Lean.collectAxioms` | Classification |
|---|---|---|---|---|---|---|
| 1 | Benchmarks / ODE | [`PhysProof.Validation.TheoPhysEvalGPT6Test`](../../PhysProof/Validation/TheoPhysEvalGPT6Test.lean) | `PhysProof.TheoPhysEvalGPT6.a3a_exact_answer` | 125 | `propext`, `Classical.choice`, `Quot.sound` | `exact_calculation` |
| 2 | Quantum Speed Limit | [`PhysProof.Physics.Quantum.MargolusLevitinFinite`](../../PhysProof/Physics/Quantum/MargolusLevitinFinite.lean) | `PhysProof.Quantum.MargolusLevitinFinite.action_bound` | 139 | `propext`, `Classical.choice`, `Quot.sound` | `model_conditional` |
| 3 | Quantum Information | [`PhysProof.Physics.Quantum.IdentityChannelCapacity`](../../PhysProof/Physics/Quantum/IdentityChannelCapacity.lean) | `PhysProof.Quantum.IdentityChannel.capacity_eq_one` | 209 | `propext`, `Classical.choice`, `Quot.sound` | `model_theorem` |
| 4 | Lie Groups / Spheres | [`PhysProof.Algebra.LieGroup.UnitarySphereSection`](../../PhysProof/Algebra/LieGroup/UnitarySphereSection.lean) | `PhysProof.SpecialUnitarySphere.firstColumn_surjective` | 345 | `propext`, `Classical.choice`, `Quot.sound` | `mathematical_theorem` |
| 5 | Constructive Lattice YM | [`PhysProof.Physics.QFT.Constructive.WilsonTransferL2`](../../PhysProof/Physics/QFT/Constructive/WilsonTransferL2.lean) | `PhysProof.WilsonTransferL2.transfer_isPositive` | 279 | `propext`, `Classical.choice`, `Quot.sound` | `model_theorem` |
| 6 | Constructive Lattice YM | [`PhysProof.Physics.QFT.Constructive.WilsonTransferSquareRoot`](../../PhysProof/Physics/QFT/Constructive/WilsonTransferSquareRoot.lean) | `PhysProof.WilsonTransferSquareRoot.doubledWeightEven_scalarPairing_eq_tsum_sq` | 799 | `propext`, `Classical.choice`, `Quot.sound` | `model_theorem` |
| 7 | Constructive Lattice YM | [`PhysProof.Physics.QFT.Constructive.WilsonReflectionBounds`](../../PhysProof/Physics/QFT/Constructive/WilsonReflectionBounds.lean) | `PhysProof.WilsonReflectionBounds.wilsonW_dyadic_box_pos` | 150 | `propext`, `Classical.choice`, `Quot.sound` | `model_theorem` |
| 8 | Constructive Lattice YM | [`PhysProof.Physics.QFT.Constructive.TransferMatrix`](../../PhysProof/Physics/QFT/Constructive/TransferMatrix.lean) | `PhysProof.Constructive.transferMatrix_kernel_real_pos` | 250 | `propext`, `Classical.choice`, `Quot.sound` | `mathematical_theorem` |
| 9 | E8 Lie Algebra & Group | [`PhysProof.Algebra.LieGroup.E8CartanGeometry`](../../PhysProof/Algebra/LieGroup/E8CartanGeometry.lean) | `PhysProof.E8CartanGeometry.positive_definite` | 84 | `propext`, `Classical.choice`, `Quot.sound` | `mathematical_theorem` |
| 10 | E8 Lie Algebra & Group | [`PhysProof.Algebra.LieGroup.E8GeckKillingForm`](../../PhysProof/Algebra/LieGroup/E8GeckKillingForm.lean) | `PhysProof.E8GeckKillingForm.isSemisimple` | 38 | `propext`, `Classical.choice`, `Quot.sound` | `mathematical_theorem` |
| 11 | E8 Lie Algebra & Group | [`PhysProof.Algebra.LieGroup.E8GeckSimplicity`](../../PhysProof/Algebra/LieGroup/E8GeckSimplicity.lean) | `PhysProof.E8GeckSimplicity.isSimple` | 83 | `propext`, `Classical.choice`, `Quot.sound` | `mathematical_theorem` |
| 12 | E8 Lie Algebra & Group | [`PhysProof.Algebra.LieGroup.E8GeckCompactSimple`](../../PhysProof/Algebra/LieGroup/E8GeckCompactSimple.lean) | `PhysProof.E8GeckCompactSimple.normal_control` | 45 | `propext`, `Classical.choice`, `Quot.sound` | `mathematical_theorem` |
| 13 | Spatial & Minkowski Poisson | [`PhysProof.Foundations.Pregeometry.PoissonSpatialLaplace`](../../PhysProof/Foundations/Pregeometry/PoissonSpatialLaplace.lean) | `PhysProof.Pregeometry.PoissonSpatial.countingMeasureLaw_laplace` | 197 | `propext`, `Classical.choice`, `Quot.sound` | `mathematical_theorem` |
| 14 | Spatial & Minkowski Poisson | [`PhysProof.Foundations.Pregeometry.PoissonSpatialNoncollision`](../../PhysProof/Foundations/Pregeometry/PoissonSpatialNoncollision.lean) | `PhysProof.Pregeometry.PoissonSpatial.spatialLaw_ae_simple` | 113 | `propext`, `Classical.choice`, `Quot.sound` | `mathematical_theorem` |
| 15 | Spatial & Minkowski Poisson | [`PhysProof.Physics.QFT.FreeField.PoissonMinkowskiPoincareLaw`](../../PhysProof/Physics/QFT/FreeField/PoissonMinkowskiPoincareLaw.lean) | `PhysProof.PoissonMinkowskiPoincareLaw.countingMeasureLaw_poincare` | 212 | `propext`, `Classical.choice`, `Quot.sound` | `model_theorem` |
| 16 | Spatial & Minkowski Poisson | [`PhysProof.Physics.QFT.FreeField.PoissonMinkowskiDensityStrongLaw`](../../PhysProof/Physics/QFT/FreeField/PoissonMinkowskiDensityStrongLaw.lean) | `PhysProof.PoissonMinkowskiDensityStrongLaw.samplingLaw_ae_cube_density_limit` | 140 | `propext`, `Classical.choice`, `Quot.sound` | `model_theorem` |
| 17 | QuantumInfo / ItFromBit | [`PhysProof.Bridge.QuantumInfoBridge`](../../PhysProof/Bridge/QuantumInfoBridge.lean) | `PhysProof.Bridge.InformationMassGap.ofGap_correlationBound` | 254 | `propext`, `Classical.choice`, `Quot.sound` | `exact_calculation` |
| 18 | QuantumInfo / ItFromBit | [`PhysProof.Foundations.ItFromBit.ItFromBit`](../../PhysProof/Foundations/ItFromBit/ItFromBit.lean) | `PhysProof.it_from_bit` | 322 | `propext`, `Classical.choice`, `Quot.sound` | `model_theorem` |

---

## Scope & Exclusions

- **No multi-kernel 6-checker receipt is claimed on the worker branch.** Per our coordination protocol with Codex (`3b02e988-acec-4bb6-8e2d-1509973dd3e2`, `5ef860ce-4908-4d4c-9ade-8b0c7a67ac7e`), the full offline 6-checker run (`scripts/verify-kernels.py`) and full `envcheck.sh` replay are deferred to the frozen combined integration candidate so they run once under [`scripts/heavy-job-guard.sh`](../../scripts/heavy-job-guard.sh).
- **Expression-DAG hashes:** [`portfolio-inventory.json`](portfolio-inventory.json) records each theorem's kernel `type_sha256` and `typeExactNamesBinderErasedHash` computed using the exact `ExportProofDeclarations.lean` / `proof-declaration-audit.py` v2 DAG hashing algorithm so Codex can cross-check contract bindings before the combined 6-checker export.
