# Exposition-channel measurement — proxy `prooflen`

Files measured: **324** (0 excluded as degenerate: flat difficulty profile, nothing to detect)  
Declarations: **7338**, of which **627** carry no docstring

| quantity | nats/step | reading |
|---|---|---|
| `D_KL(d‖a)` observed | **0.7632** | what the docstrings actually cost a reader above the optimum |
| `D_KL(d‖a)` shuffled | 1.0926 | same emphasis, alignment destroyed |
| flat-writeup excess | 0.3726 | `log n − H(d)`: saying nothing at all |

**Signal: +0.3294 nats/step.** The docstrings sit *below* the shuffled baseline, so their emphasis carries real information about where the difficulty is. They are not noise.

**But worse than silence: +0.3906 nats/step above the flat baseline.** A reader who followed our docstrings' emphasis paid MORE than a reader who was told nothing and fell back on a uniform prior. Informative and misallocated at the same time — the `misleading_worse_than_flat` regime, measured.

CAVEAT ON THE FLAT COMPARISON. `flat` is only 0.3726 nats/step because the difficulty profile is itself close to uniform (that number IS `log n − H(d)`, the distance from `d` to uniform). When `d` is near-uniform a flat writeup is near-optimal almost by construction, so 'worse than flat' is a weaker verdict than it sounds. The shuffled baseline is the load-bearing comparison; the flat one is context.

Per-file split: 245 beat the shuffled baseline, 79 do not.

## Worst 40 files by observed divergence

| file | steps | `D_KL` obs | shuffled | flat | signal | undoc |
|---|---|---|---|---|---|---|
| `Foundations/ItFromBit/HardwareInTheLoop.lean` | 3 | 5.027 | 2.327 | 0.426 | -2.701 | 1 |
| `Foundations/CellularAutomata.lean` | 10 | 3.650 | 1.657 | 0.641 | -1.993 | 1 |
| `Algebra/LieGroup/SU2Irreps.lean` | 23 | 3.588 | 1.950 | 0.891 | -1.637 | 4 |
| `Validation/ParticlePhysics/ConstructiveQFTTest.lean` | 13 | 3.301 | 1.552 | 0.709 | -1.749 | 1 |
| `Foundations/ConstructorTheory/ImpossibilityTriangle.lean` | 11 | 3.181 | 1.415 | 0.638 | -1.767 | 1 |
| `Foundations/Awareness/RichClassifier.lean` | 15 | 3.071 | 1.482 | 0.663 | -1.589 | 2 |
| `Foundations/InformationThermodynamics/UltimateLaptop.lean` | 16 | 3.014 | 1.171 | 0.594 | -1.844 | 1 |
| `Mathlib/HilbertTensorProduct.lean` | 10 | 3.007 | 2.195 | 0.217 | -0.813 | 4 |
| `Foundations/ComputableAnalysis/PredictionEquivalence.lean` | 6 | 2.952 | 2.444 | 0.036 | -0.508 | 3 |
| `Foundations/Awareness/A4Invariance.lean` | 5 | 2.884 | 1.722 | 0.216 | -1.161 | 1 |
| `Interactive/Explore.lean` | 5 | 2.753 | 2.353 | 0.487 | -0.400 | 3 |
| `Analysis/UnboundedOperator/Adjoint.lean` | 12 | 2.613 | 1.170 | 0.239 | -1.443 | 2 |
| `Foundations/ItFromBit/GapCorrectnessStructure.lean` | 11 | 2.602 | 1.289 | 0.350 | -1.313 | 2 |
| `Physics/CondensedMatter/TightBinding.lean` | 12 | 2.578 | 1.076 | 0.521 | -1.502 | 1 |
| `Foundations/Metatheory/CompressionIntelligence.lean` | 29 | 2.454 | 1.051 | 0.574 | -1.403 | 1 |
| `Foundations/Holography/BekensteinBousso.lean` | 24 | 2.297 | 0.928 | 0.531 | -1.369 | 1 |
| `Foundations/Holography/AreaTheorem.lean` | 13 | 2.168 | 1.359 | 0.277 | -0.809 | 2 |
| `Foundations/Awareness/Independence.lean` | 21 | 2.107 | 1.197 | 0.270 | -0.910 | 4 |
| `Physics/GUT/Spin10Model.lean` | 7 | 1.989 | 1.487 | 0.576 | -0.502 | 1 |
| `Validation/ParticlePhysics/HiggsTest.lean` | 17 | 1.945 | 1.513 | 0.370 | -0.432 | 2 |
| `Foundations/ComputableAnalysis/CybenkoLemma1.lean` | 3 | 1.925 | 1.312 | 0.071 | -0.613 | 1 |
| `Analysis/UnboundedOperator/SpectralMeasure.lean` | 90 | 1.916 | 2.034 | 0.327 | +0.119 | 27 |
| `Foundations/TrianglePattern.lean` | 15 | 1.880 | 1.932 | 0.289 | +0.052 | 3 |
| `Algebra/LieGroup/MatrixLieGroup.lean` | 39 | 1.834 | 1.962 | 0.570 | +0.128 | 11 |
| `Physics/GUT/SymmetryBreaking.lean` | 23 | 1.813 | 1.902 | 0.504 | +0.089 | 6 |
| `Validation/CosmologyGravity/BlackHoleTest.lean` | 17 | 1.770 | 1.299 | 0.190 | -0.472 | 2 |
| `Validation/ParticlePhysics/AsymptoticFreedomTest.lean` | 21 | 1.737 | 1.894 | 0.221 | +0.157 | 5 |
| `Validation/QuantumInfo/TeleportationTest.lean` | 8 | 1.695 | 1.070 | 0.187 | -0.624 | 1 |
| `Bridge/QuantumInfoBridge.lean` | 6 | 1.690 | 1.728 | 0.153 | +0.038 | 2 |
| `Validation/CondensedMatter/CasimirQHETest.lean` | 15 | 1.652 | 1.496 | 0.165 | -0.156 | 3 |
| `Validation/CosmologyGravity/GravitationalWaveTest.lean` | 24 | 1.601 | 2.348 | 0.297 | +0.748 | 8 |
| `Foundations/Metatheory/Lean4LeanAdapter.lean` | 3 | 1.584 | 0.981 | 0.712 | -0.603 | 0 |
| `Foundations/Metatheory/AwarenessRevElephantBridge.lean` | 10 | 1.565 | 1.312 | 0.095 | -0.252 | 2 |
| `Targets/SpectralGapUndecidability.lean` | 35 | 1.552 | 1.342 | 0.501 | -0.210 | 4 |
| `Foundations/InformationTheory/LossUniqueness.lean` | 8 | 1.505 | 0.834 | 0.152 | -0.671 | 1 |
| `Algebra/LieGroup/SOConnectivity.lean` | 72 | 1.461 | 2.109 | 0.758 | +0.648 | 18 |
| `Foundations/Metatheory/Soundness.lean` | 11 | 1.388 | 1.192 | 0.420 | -0.196 | 0 |
| `Validation/ParticlePhysics/NeutrinoTest.lean` | 17 | 1.374 | 1.178 | 0.128 | -0.197 | 3 |
| `Physics/Quantum/SchrodingerEquation.lean` | 13 | 1.372 | 0.968 | 0.174 | -0.404 | 1 |
| `Foundations/Units.lean` | 37 | 1.366 | 1.430 | 1.198 | +0.064 | 1 |

### How to read this

A high `D_KL` is not automatically a defect: a file whose hardest step is genuinely short to state will score badly and be fine. What is actionable is a high observed divergence *together with* a negative signal — the words are there, and they are pointed at the wrong steps.

### What this does not measure

- `attempts` counts *recorded* attempts, which depends on session logging discipline, not intrinsic difficulty. 81% of measurable declarations record exactly one.
- `prooflen` measures work done, not where a reader's confusion lands.
- Docstring characters are a proxy for emphasis that cannot distinguish a long *statement* from a long *explanation*.
- Only declarations that once carried a `sorry` have attempt data, so the `attempts` corpus is selected for difficulty.
- Neither proxy has been validated against a human judgement of where a proof is hard. That validation is the actual research problem; this is an instrument, not an answer.
