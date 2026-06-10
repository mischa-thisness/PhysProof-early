# Papers coverage audit — 2026-06-08

**283 nodes** audited across three surfaces. Source data:
`.sorry-db`, `.papers-db`, `.references-db`, `docs/pillar-criteria.json`,
`Papers/modules/*.html`, `.papers-render-audit.json` (if present).

---

## Surface 1 — literature citations

- **Wide (any literature signal)**: 283 / 283
- **Narrow (`links[type=paper]` only)**: 253 / 283
- has textbook/book link: 41
- has arxiv URL anywhere: 159
- has `ref` string: 277
- has `.references-db` entry: 238
- **missing paper link (narrow)**: 30
- **missing all literature (wide)**: 0

## Surface 2 — modal paper popup

- has `.papers-db` entry: 245 / 283
- has rendered `Papers/modules/*.html`: 245 / 283
- covered by bespoke pillar paper: 99 / 283
- **modal loadable** (papers-db OR bespoke): 258 / 283
- **not loadable**: 25

## Surface 3 — KaTeX render correctness

- static well-formedness: 244 pass · 1 fail · 38 n/a
- dynamic render (Puppeteer): 227 pass · 1 fail · 55 unknown

_Run `make papers-render-check` to populate dynamic render status._

## Missing modal paper (no `.papers-db`, not in pillar scope)

### PhysProof/Analysis/UnboundedOperator/ — 1

- **pvm_continuous_axiom_audit** — `PhysProof/Analysis/UnboundedOperator/PVMIntegrationAxiomAudit.lean` — Continuous-f route axiom certificate

### PhysProof/Foundations/ComputableAnalysis/ — 1

- **neural_gap_axiom_audit** — `PhysProof/Foundations/ComputableAnalysis/NeuralGapAxiomAudit.lean` — Spectral-gap n≤4 axiom certificate

### PhysProof/Foundations/InformationTheory/ — 3

- **cross_entropy_kl** — `PhysProof/Foundations/InformationTheory/CrossEntropyKL.lean` — Cross-Entropy & KL Divergence
- **shannon_entropy** — `PhysProof/Foundations/InformationTheory/ShannonEntropy.lean` — Shannon Entropy
- **source_coding** — `PhysProof/Foundations/InformationTheory/SourceCoding.lean` — Noiseless Source-Coding Theorem

### PhysProof/Foundations/Metatheory/ — 2

- **chiang_test** — `PhysProof/Foundations/Metatheory/ChiangTest.lean` — Chiang Test (AWARENESS adversarial audit)
- **compression_intelligence** — `PhysProof/Foundations/Metatheory/CompressionIntelligence.lean` — Compression Is Intelligence (entropy thesis audit)

### PhysProof/Geometry/FiberBundle/ — 1

- **connection_kernel_audit** — `PhysProof/Geometry/FiberBundle/ConnectionKernelAudit.lean` — Horizontal-lift pure-kernel certificate

### PhysProof/Targets/CapstoneVacuityAudit.lean/ — 1

- **capstone_vacuity_audit** — `PhysProof/Targets/CapstoneVacuityAudit.lean` — Capstone vacuity certificate

### PhysProof/Util/AssertNotAxiom.lean/ — 1

- **assert_not_axiom** — `PhysProof/Util/AssertNotAxiom.lean` — assert_not_axiom command

### PhysProof/Util/AssertNotVacuous.lean/ — 1

- **assert_not_vacuous** — `PhysProof/Util/AssertNotVacuous.lean` — assert_not_vacuous command

### PhysProof/Util/AssertPureKernel.lean/ — 1

- **assert_pure_kernel** — `PhysProof/Util/AssertPureKernel.lean` — assert_pure_kernel command

### PhysProof/Validation/CosmologyGravity/ — 1

- **neutron_interferometry_test** — `PhysProof/Validation/CosmologyGravity/NeutronInterferometryTest.lean` — Neutron Interferometry — Gravitational Quantum Phase (COW)

### PhysProof/Validation/QuantumGravity/ — 3

- **grav_entanglement_test** — `PhysProof/Validation/QuantumGravity/GravEntanglementTest.lean` — Gravitationally-Induced Entanglement (BMV) — proposed witness
- **graviton_dispersion_test** — `PhysProof/Validation/QuantumGravity/GravitonDispersionTest.lean` — Graviton dispersion bound + analog Hawking radiation — QG channels
- **lorentz_violation_grb_test** — `PhysProof/Validation/QuantumGravity/LorentzViolationGRBTest.lean` — Lorentz-Invariance Violation bound (GRB 221009A) — QG energy scale

### PhysProof/Validation/QuantumInfo/ — 1

- **aharonov_bohm_test** — `PhysProof/Validation/QuantumInfo/AharonovBohmTest.lean` — Aharonov-Bohm Effect — Physical Reality of the Gauge Potential

### PhysProof/Wheeler/Architecture.lean/ — 1

- **wheeler_architecture** — `PhysProof/Wheeler/Architecture.lean` — Wheeler — Architecture of Computation (1–7, 13)

### PhysProof/Wheeler/Basic.lean/ — 1

- **wheeler_basic** — `PhysProof/Wheeler/Basic.lean` — Wheeler — Catalogue Scaffolding

### PhysProof/Wheeler/Catalogue.lean/ — 1

- **wheeler_catalogue** — `PhysProof/Wheeler/Catalogue.lean` — Wheeler — Catalogue & Honest-Count Omnibus (all 48)

### PhysProof/Wheeler/Discreteness.lean/ — 1

- **wheeler_discreteness** — `PhysProof/Wheeler/Discreteness.lean` — Wheeler — Lattice / Cellular Automata / Finitism (14–15, 28, 30, 46)

### PhysProof/Wheeler/InformationReduction.lean/ — 1

- **wheeler_inforeduction** — `PhysProof/Wheeler/InformationReduction.lean` — Wheeler — Reduction to Information / Logic / Math (8–9, 24–25, 34)

### PhysProof/Wheeler/Reversibility.lean/ — 1

- **wheeler_reversibility** — `PhysProof/Wheeler/Reversibility.lean` — Wheeler — Mechanism / Determinism / Reversibility (16, 22, 35, 36)

### PhysProof/Wheeler/Simulation.lean/ — 1

- **wheeler_simulation** — `PhysProof/Wheeler/Simulation.lean` — Wheeler — Programmability / Simulation / Self-Model / Mind (10,12,17–20,26,29,38,39,43)

### PhysProof/Wheeler/Thermodynamics.lean/ — 1

- **wheeler_thermodynamics** — `PhysProof/Wheeler/Thermodynamics.lean` — Wheeler — Thermodynamic & Holographic Limits (7-refutation, 23, 47)

## Static well-formedness failures

- **refl_pos** — `PhysProof/Analysis/FunctionalIntegral/ReflectionPositivity.lean` — odd $ count (after $$ strip): 223

## Missing paper-link citation (narrow Surface 1)

30 nodes have no `links[type=paper]`. Many have textbook / wiki / mathlib links instead — the dashboard References card still renders. This list is the remediation target for **primary-literature** anchoring (arXiv / DOI), not the broader 'any reference' question.

### PhysProof/Analysis/Hermitian/ — 1

- **courant_fischer_min_max** — `PhysProof/Analysis/Hermitian/CourantFischerMinMax.lean`

### PhysProof/Analysis/UnboundedOperator/ — 1

- **pvm_continuous_axiom_audit** — `PhysProof/Analysis/UnboundedOperator/PVMIntegrationAxiomAudit.lean`

### PhysProof/Foundations/Convention.lean/ — 1

- **convention** — `PhysProof/Foundations/Convention.lean` (textbook, refs-db)

### PhysProof/Foundations/InformationTheory/ — 2

- **cross_entropy_kl** — `PhysProof/Foundations/InformationTheory/CrossEntropyKL.lean`
- **source_coding** — `PhysProof/Foundations/InformationTheory/SourceCoding.lean`

### PhysProof/Foundations/ItFromBit/ — 8

- **bf_compiler** — `PhysProof/Foundations/ItFromBit/Compiler.lean` (refs-db)
- **bf_gap_correctness** — `PhysProof/Foundations/ItFromBit/GapCorrectness.lean` (refs-db)
- **gap_corr_computation** — `PhysProof/Foundations/ItFromBit/GapCorrectnessComputation.lean` (refs-db)
- **gap_corr_frames** — `PhysProof/Foundations/ItFromBit/GapCorrectnessFrames.lean` (refs-db)
- **gap_corr_structure** — `PhysProof/Foundations/ItFromBit/GapCorrectnessStructure.lean` (refs-db)
- **gap_corr_structure_native** — `PhysProof/Foundations/ItFromBit/GapCorrectnessStructureNative.lean` (refs-db)
- **gap_corr_structure_scan_checks** — `PhysProof/Foundations/ItFromBit/GapCorrectnessStructureScanChecks.lean` (refs-db)
- **hardware_in_the_loop** — `PhysProof/Foundations/ItFromBit/HardwareInTheLoop.lean` (refs-db)

### PhysProof/Geometry/FiberBundle/ — 2

- **connection_kernel_audit** — `PhysProof/Geometry/FiberBundle/ConnectionKernelAudit.lean`
- **exterior_derivative** — `PhysProof/Geometry/FiberBundle/ExteriorDerivative.lean`

### PhysProof/Interactive/Explore.lean/ — 1

- **interactive_explore** — `PhysProof/Interactive/Explore.lean` (refs-db)

### PhysProof/Mathlib/ULiftInnerProduct.lean/ — 1

- **ulift_inner_product** — `PhysProof/Mathlib/ULiftInnerProduct.lean` (refs-db)

### PhysProof/Physics/Classical/ — 1

- **ym_equations** — `PhysProof/Physics/Classical/YangMillsClassical.lean` (textbook, refs-db)

### PhysProof/Physics/QFT/ — 4

- **short_distance** — `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean` (refs-db)
- **local_op_assign** — `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean` (refs-db)
- **stress_tensor** — `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean` (refs-db)
- **clustering** — `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean` (refs-db)

### PhysProof/Wheeler/Architecture.lean/ — 1

- **wheeler_architecture** — `PhysProof/Wheeler/Architecture.lean`

### PhysProof/Wheeler/Basic.lean/ — 1

- **wheeler_basic** — `PhysProof/Wheeler/Basic.lean`

### PhysProof/Wheeler/Catalogue.lean/ — 1

- **wheeler_catalogue** — `PhysProof/Wheeler/Catalogue.lean`

### PhysProof/Wheeler/Discreteness.lean/ — 1

- **wheeler_discreteness** — `PhysProof/Wheeler/Discreteness.lean`

### PhysProof/Wheeler/InformationReduction.lean/ — 1

- **wheeler_inforeduction** — `PhysProof/Wheeler/InformationReduction.lean`

### PhysProof/Wheeler/Reversibility.lean/ — 1

- **wheeler_reversibility** — `PhysProof/Wheeler/Reversibility.lean`

### PhysProof/Wheeler/Simulation.lean/ — 1

- **wheeler_simulation** — `PhysProof/Wheeler/Simulation.lean`

### PhysProof/Wheeler/Thermodynamics.lean/ — 1

- **wheeler_thermodynamics** — `PhysProof/Wheeler/Thermodynamics.lean`

