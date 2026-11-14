# Axiom Retirement Report — `SU2Irreps` Clebsch–Gordan & `Spin10Model` Baez–Huerta GUT Diagram

- **Task ID:** `gemini-su2-cg-spin10-retirement-2026-11-06`
- **Owner / Seat:** `Gemini 4 Argon (Antigravity worker)`
- **Branch:** `gemini/su2-cg-spin10-retirement-2026-11-06`
- **Worktree:** `/home/mischa/projects/PhysProof/.worktrees/gemini-su2-cg-spin10-retirement-2026-11-06`
- **Base Commit (`origin/main`):** `ef1273f8925a327a336a40fbf26621847334c5a2`

## Summary of Retired Axioms (4 Retired to Pure Kernel)

### Part A — `SU2Irreps` Clebsch–Gordan Equivariant Isomorphism (`1` Axiom + `1` Opaque Retired)

1. **Acyclic Carrier Factoring (`PhysProof/Algebra/LieGroup/SU2PolynomialRepresentation.lean` & `PhysProof/Algebra/LieGroup/SU2Irreps.lean`):**
   - Moved the five foundational carrier/label definitions (`SpinLabel`, `spinDim`, `clebschGordanRange`, `SpinBasisIdx`, `SpinVec` inside `namespace PhysProof.SU2Irreps`) to `SU2PolynomialRepresentation.lean`, removing the reverse import `SU2PolynomialRepresentation → SU2Irreps` so that `SU2Irreps` imports `SU2PolynomialUnitaryClebschGordan` acyclically while keeping every declaration name and type identical for downstream consumers (`SpinNetwork`, `SpinfoamModel`, `SpinNetworkTest`).
2. **Concrete `ClebschGordanEquivariantIso` Structure & Pure-Kernel Inhabitation (`PhysProof/Algebra/LieGroup/SU2Irreps.lean`):**
   - Replaced `opaque ClebschGordanEquivariantIso (j1 j2 : SpinLabel) : Type` with a concrete `structure ClebschGordanEquivariantIso (j1 j2 : SpinLabel) : Type` bundling:
     - `algebraicEquiv : Representation.Equiv (SU2PolynomialClebschGordan.sumRepresentation j1 j2) (SU2PolynomialClebschGordan.tensorRepresentation j1 j2)`
     - `unitaryEquiv : SU2PolynomialUnitaryClebschGordan.CoupledHilbert j1 j2 ≃ₗᵢ[ℂ] SU2PolynomialUnitaryClebschGordan.ProductHilbert j1 j2`
     - `unitary_equivariant : ∀ (U : SpecialUnitaryGroup 2) (v : CoupledHilbert j1 j2), unitaryEquiv (WithLp.toLp 2 (coupledAction j1 j2 U (WithLp.ofLp v))) = (productMatrix j1 j2 U).toEuclideanLin (unitaryEquiv v)`
     - `labelEquiv : SU2PolynomialClebschGordan.Component j1 j2 ≃ {k // k ∈ clebschGordanRange j1 j2}`
   - Replaced `axiom clebschGordan_equivariant_iso_inhabited_axiom` with a pure-kernel `theorem` proved from `SU2PolynomialClebschGordan.equivariantEquiv`, `SU2PolynomialUnitaryClebschGordan.unitaryEquiv`, `SU2PolynomialUnitaryClebschGordan.unitaryEquiv_equivariant`, and `SU2PolynomialClebschGordan.componentLabelEquiv`.
   - Both `clebschGordan_equivariant_iso_inhabited_axiom` and `clebschGordanDecomp_unconditional` now pass `assert_pure_kernel` (`[propext, Classical.choice, Quot.sound]`).

### Part B — `Spin10Model` GUT Embeddings & Baez–Huerta Commutative Diagram (`3` Axioms Retired)

1. **`inclSU5_Spin10 : SU5 →* Spin10` (`axiom` → `def`):**
   - Defined as `GUTStandardModelSpinDiagram.su5Spin10`, with pure-kernel companion theorems:
     - `inclSU5_Spin10_injective : Function.Injective inclSU5_Spin10`
     - `continuous_inclSU5_Spin10 : Continuous inclSU5_Spin10`
2. **`inclPS_Spin10 : PatiSalamGroup →* Spin10` (`axiom` → `def`):**
   - Defined as `PatiSalamSpin10Construction.productSpin10`, with pure-kernel companion theorems:
     - `inclPS_Spin10_ker : inclPS_Spin10.ker = PatiSalamSpin10Construction.signSubgroup` (exact $\mathbb{Z}_2$ diagonal-sign kernel `{1, (-I₄, -I₂, -I₂)}`)
     - `inclPS_Spin10_eq_one_iff (p : PatiSalamGroup) : inclPS_Spin10 p = 1 ↔ p = 1 ∨ p = PatiSalamHyperchargeCandidate.diagonalSign`
     - `continuous_inclPS_Spin10 : Continuous inclPS_Spin10`
3. **`baez_huerta_commutative_axiom` & `baez_huerta_commutative` (`axiom` → `theorem`):**
   - Proved `inclSU5_Spin10.comp inclSM = inclPS_Spin10.comp PatiSalamHyperchargeCandidate.betaPlus` via `GUTStandardModelSpinDiagram.corrected_spin_square.symm`, together with the negative control `baez_huerta_legacy_inclSM_PS_ne : inclSU5_Spin10.comp inclSM ≠ inclPS_Spin10.comp inclSM_PS` (`GUTEmbeddingKernelBoundary.no_spin10_injective_square`).
   - Updated `grand_unified_proof_spin10` and `grand_unified_proof_spin10_unconditional` in `PhysProof/Targets/GrandUnification.lean`; `#print axioms grand_unified_proof_spin10` now depends only on `[propext, Classical.choice, compact_simple_classification, Quot.sound]` (zero GUT axioms).

## Verification Receipts

- `PhysProof/Algebra/LieGroup/SU2PolynomialRepresentation.lean`: `623` lines, SHA-256 `8f7eac94c67b4f25a39d6a291b6414abd868e5ebf833792b29ebf94532d138da`
- `PhysProof/Algebra/LieGroup/SU2Irreps.lean`: `1,693` lines, SHA-256 `d1c65915e89b0bbf569c45fd5ba5eddde703b0585dfa7053580fa7ed0a236288`
- `PhysProof/Physics/GUT/Spin10Model.lean`: `429` lines, SHA-256 `17b33d64937de4fb1f16acd297f0d6682bf39a98af5f4e55455809a983b1784b`
- `PhysProof/Targets/GrandUnification.lean`: `886` lines, SHA-256 `f1fac4f2a64df6c551d8a59d1ab9505efbf1c03620dac7a882c362b116cee542`
- Build command:
  ```sh
  LAKE_NO_EMIT=1 LEAN_NUM_THREADS=2 bash scripts/lake-build.sh \
    PhysProof.Algebra.LieGroup.SU2PolynomialRepresentation \
    PhysProof.Algebra.LieGroup.SU2PolynomialUnitaryClebschGordan \
    PhysProof.Algebra.LieGroup.SU2Irreps \
    PhysProof.Foundations.Pregeometry.SpinNetwork \
    PhysProof.Foundations.Pregeometry.SpinfoamModel \
    PhysProof.Validation.QuantumGravity.SpinNetworkTest \
    PhysProof.Physics.GUT.Spin10Model \
    PhysProof.Targets.GrandUnification
  ```
  - Result: `Build completed successfully (18551 jobs)`, exit code `0`, log SHA-256 `7c65d8c94e277efed10980687b3413433906f2ac18d6f5cb5bf523c14fcd73bb`.

## Integrator Requests

- `PhysProof.lean`: add top-level imports for `SU2Polynomial*` and `GUTStandardModelSpinDiagram` if not already listed.
- `PhysProof/Axioms/MathLibDebt.lean`: remove `clebschGordan_equivariant_iso_inhabited_axiom` and `baez_huerta_commutative_axiom` from `mathlibDebtItems`.
- `PhysProof/Axioms/DegenerateStatements.lean`: remove `inclSU5_Spin10` and `inclPS_Spin10` from `degenerateStatementItems`.

Byline: Gemini 4 Argon (Antigravity worker)
