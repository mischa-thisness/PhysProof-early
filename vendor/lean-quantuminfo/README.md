# Vendored Subset of Lean-QuantumInfo (`vendor/lean-quantuminfo/`)

This directory contains the exact **53-file transitive closure** (23,256 LOC) of
[Timeroot/Lean-QuantumInfo](https://github.com/Timeroot/Lean-QuantumInfo) (Lean `v4.36.0-rc2`
compatibility fork `physproof-lean-4.36`, commit `9eed7dc0387f29f24f6f746163d4d9613de0c680`) imported by PhysProof's
18 live quantum-information modules.

- **License:** MIT License — Copyright (c) 2024 Alex Meiburg (full text in [`LICENSE`](LICENSE)).
  This material is **not** CC0; see the root [`NOTICE.md`](../../NOTICE.md).
- **Why vendored:** Eliminates the external Git dependency on SourceHut / a separate fork repo so
  PhysProof builds directly against Mathlib (`v4.36.0-rc2`) alone while keeping upstream files
  isolated from PhysProof's own `.sorry-db` and `PhysProof/` architecture scanners.
- **Pruned upstream files:** 30 unused upstream modules (6,227 LOC, including all of `StatMech/`)
  were omitted.
- **Lake configuration:** Built via `[[lean_lib]] ClassicalInfo` and `[[lean_lib]] QuantumInfo` in
  the root `lakefile.toml` (`srcDir = "vendor/lean-quantuminfo"`), preserving upstream `leanOptions`
  (`autoImplicit = true`, `weak.linter.mathlibStandardSet = false`) without weakening PhysProof's
  strict package defaults.

## Direct PhysProof Consumers (18 live modules)

- `PhysProof/Foundations/InformationThermodynamics/QuantumLandauerErasure.lean`
- `PhysProof/Foundations/InformationThermodynamics/QuantumLandauerFullRank.lean`
- `PhysProof/Foundations/Pregeometry/FourQutritPerfectTensor.lean`
- `PhysProof/Foundations/QuantumDarwinism/DensityOperator.lean`
- `PhysProof/Foundations/QuantumDarwinism/FiniteQuantumRecordDiscrimination.lean`
- `PhysProof/Foundations/QuantumDarwinism/QuantumInfoBridge.lean`
- `PhysProof/Foundations/QuantumDarwinism/SpectrumBroadcastIndependenceBoundary.lean`
- `PhysProof/Foundations/QuantumDarwinism/SpectrumBroadcastQuantumCriterion.lean`
- `PhysProof/Physics/Quantum/FiniteEnsembleWitness.lean`
- `PhysProof/Physics/Quantum/GridBellGate.lean`
- `PhysProof/Physics/Quantum/GridEntropy.lean`
- `PhysProof/Physics/Quantum/GridMaximalCut.lean`
- `PhysProof/Physics/Quantum/HOMMeasurementBridge.lean`
- `PhysProof/Physics/Quantum/LocalEntropyChange.lean`
- `PhysProof/Physics/Quantum/PageWoottersTwoTimeInstrument.lean`
- `PhysProof/Physics/Quantum/PureMarginal.lean`
- `PhysProof/Physics/Quantum/SuperdenseCoding.lean`
- `PhysProof/Physics/Quantum/UniversalCloningBound.lean`
