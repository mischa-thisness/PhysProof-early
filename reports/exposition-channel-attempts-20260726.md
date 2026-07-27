# Exposition-channel measurement — proxy `attempts`

Files measured: **27** (28 excluded as degenerate: flat difficulty profile, nothing to detect)  
Declarations: **161**, of which **12** carry no docstring

| quantity | nats/step | reading |
|---|---|---|
| `D_KL(d‖a)` observed | **0.4968** | what the docstrings actually cost a reader above the optimum |
| `D_KL(d‖a)` shuffled | 0.6993 | same emphasis, alignment destroyed |
| flat-writeup excess | 0.2862 | `log n − H(d)`: saying nothing at all |

**Signal: +0.2025 nats/step.** The docstrings sit *below* the shuffled baseline, so their emphasis carries real information about where the difficulty is. They are not noise.

**But worse than silence: +0.2106 nats/step above the flat baseline.** A reader who followed our docstrings' emphasis paid MORE than a reader who was told nothing and fell back on a uniform prior. Informative and misallocated at the same time — the `misleading_worse_than_flat` regime, measured.

CAVEAT ON THE FLAT COMPARISON. `flat` is only 0.2862 nats/step because the difficulty profile is itself close to uniform (that number IS `log n − H(d)`, the distance from `d` to uniform). When `d` is near-uniform a flat writeup is near-optimal almost by construction, so 'worse than flat' is a weaker verdict than it sounds. The shuffled baseline is the load-bearing comparison; the flat one is context.

Per-file split: 20 beat the shuffled baseline, 7 do not.

## Worst 27 files by observed divergence

| file | steps | `D_KL` obs | shuffled | flat | signal | undoc |
|---|---|---|---|---|---|---|
| `Targets/SpectralGapUndecidability.lean` | 6 | 1.532 | 0.995 | 0.059 | -0.537 | 1 |
| `Physics/Classical/Hamiltonian.lean` | 6 | 1.447 | 0.959 | 0.059 | -0.488 | 1 |
| `Algebra/LieGroup/MatrixLieGroup.lean` | 8 | 1.446 | 1.432 | 0.036 | -0.013 | 2 |
| `Physics/QFT/Axioms/Reconstruction.lean` | 8 | 0.917 | 1.480 | 0.813 | +0.563 | 1 |
| `Algebra/LieGroup/Representations.lean` | 7 | 0.779 | 1.033 | 0.040 | +0.254 | 1 |
| `Foundations/ItFromBit/TuringComplete.lean` | 14 | 0.738 | 0.943 | 0.123 | +0.205 | 2 |
| `Physics/QFT/Axioms/LCQFT.lean` | 4 | 0.690 | 1.655 | 0.962 | +0.965 | 0 |
| `Geometry/FiberBundle/Connection.lean` | 10 | 0.554 | 1.261 | 1.111 | +0.707 | 0 |
| `Foundations/Metatheory/Soundness.lean` | 4 | 0.544 | 0.992 | 0.902 | +0.448 | 0 |
| `Physics/QFT/FreeField/ScalarField.lean` | 7 | 0.426 | 0.265 | 0.040 | -0.160 | 0 |
| `Physics/QFT/Axioms/CPTTheorem.lean` | 3 | 0.322 | 1.497 | 0.828 | +1.175 | 0 |
| `Targets/MassGapFromLattice.lean` | 13 | 0.305 | 0.749 | 0.512 | +0.444 | 0 |
| `Analysis/SpectralTheory/PVMBridge.lean` | 5 | 0.220 | 0.154 | 0.049 | -0.066 | 0 |
| `Foundations/Metatheory/SheafOfSorries.lean` | 5 | 0.212 | 0.314 | 0.271 | +0.102 | 0 |
| `Targets/NeuralVerification.lean` | 4 | 0.204 | 0.353 | 0.313 | +0.149 | 0 |
| `Physics/Quantum/HarmonicOscillator.lean` | 13 | 0.201 | 0.215 | 0.077 | +0.014 | 0 |
| `Physics/QFT/Axioms/WightmanAxioms.lean` | 3 | 0.154 | 0.088 | 0.059 | -0.066 | 0 |
| `Foundations/ComputableAnalysis/FiniteDimSpectral.lean` | 3 | 0.139 | 0.752 | 0.148 | +0.613 | 0 |
| `Foundations/ItFromBit/GapCorrectness.lean` | 4 | 0.105 | 0.079 | 0.054 | -0.026 | 0 |
| `Targets/ItFromBitBridge.lean` | 3 | 0.093 | 0.235 | 0.059 | +0.141 | 0 |
| `Physics/Quantum/SchrodingerEquation.lean` | 4 | 0.090 | 0.248 | 0.054 | +0.158 | 0 |
| `Foundations/ComputableAnalysis/NeuralApproximation.lean` | 4 | 0.080 | 0.571 | 0.311 | +0.490 | 0 |
| `Analysis/UnboundedOperator/SpectralTheorem.lean` | 8 | 0.068 | 0.202 | 0.054 | +0.134 | 0 |
| `Physics/Classical/Lagrangian.lean` | 4 | 0.063 | 0.116 | 0.057 | +0.053 | 0 |
| `Analysis/UnboundedOperator/SpectralMeasure.lean` | 4 | 0.054 | 0.054 | 0.054 | +0.000 | 4 |
| `Algebra/LieGroup/CompactSimple.lean` | 4 | 0.035 | 0.351 | 0.237 | +0.316 | 0 |
| `Physics/QFT/Constructive/ContinuumLimit.lean` | 3 | 0.010 | 0.265 | 0.148 | +0.254 | 0 |

### How to read this

A high `D_KL` is not automatically a defect: a file whose hardest step is genuinely short to state will score badly and be fine. What is actionable is a high observed divergence *together with* a negative signal — the words are there, and they are pointed at the wrong steps.

### What this does not measure

- `attempts` counts *recorded* attempts, which depends on session logging discipline, not intrinsic difficulty. 81% of measurable declarations record exactly one.
- `prooflen` measures work done, not where a reader's confusion lands.
- Docstring characters are a proxy for emphasis that cannot distinguish a long *statement* from a long *explanation*.
- Only declarations that once carried a `sorry` have attempt data, so the `attempts` corpus is selected for difficulty.
- Neither proxy has been validated against a human judgement of where a proof is hard. That validation is the actual research problem; this is an instrument, not an answer.
