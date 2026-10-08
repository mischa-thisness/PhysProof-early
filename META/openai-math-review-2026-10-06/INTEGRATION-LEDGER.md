# OpenAI math integration ledger

Author: Codex. 2026-10-08T16:53:26.128541+00:00

This is generated from `integration.json`. The original audit remains unchanged.

Source inspection, local builds, independent replay and publication are distinct checks.

| ID | Action | Status | Evidence / next step |
|---|---|---|---|
| A01 | Correct stale frontier and pillar text | done | docs/FRONTIER-RESEARCH.md; docs/QUANTUM-GRAVITY-ROADMAP.md; docs/STRATEGY.md; docs/PILLAR-COMPLETION-CRITERIA.md; docs/AXIOM-LEDGER.md |
| A02 | Reconcile the random 3-SAT models | done | PhysProof/Foundations/Metatheory/PvsNPCompiled.lean; PhysProof/Foundations/Complexity/RandomSAT.lean; Papers/p-vs-np/index.html; receipts/wave3-main-build.txt |
| A03 | Plane coloring: seven-color upper bound | done | PhysProof/Combinatorics/PlaneColoring/Bounds.lean; PhysProof/Combinatorics/PlaneColoring/Seven.lean; Papers/proof-indigestion/index.html; receipts/wave3-main-build.txt |
| A04 | Kolmogorov extension for real coordinates | done | PhysProof/Analysis/Measure/Kolmogorov.lean; PhysProof.lean; receipts/kolmogorov-build.log; receipts/full-build.txt |
| A05 | Design the M2 percolation-comparison road | done | docs/M2-PERCOLATION-COMPARISON.md; .roads.json; PhysProof/Physics/QFT/Constructive/ActivatedPlaquette.lean; receipts/wave3-main-build.txt |
| A06 | A measure-based entropy-to-variance bound | done | PhysProof/Analysis/SpectralGap/MeasureLogSobolev.lean; receipts/entropy-build.log; receipts/wave2-full-build.txt |
| A07 | Frozen capstone statements and Comparator | done | comparator/manifest.json; comparator/README.md; receipts/capstones-replay.log; receipts/capstone-rejection-controls.log; receipts/frozen-reference-rejection.log |
| A08 | QMA definitions and NP inclusion | partial | PhysProof/Foundations/Complexity/QMA.lean; receipts/qma-build.log; receipts/wave5-main-build.txt |
| A09 | Derive the quantum benchmark statements | done | PhysProof/Validation/QuantumInfo/DerivedQuantumBenchmarks.lean; PhysProof/Validation/QuantumInfo/IdentityCapacityBenchmark.lean; PhysProof/Physics/Quantum/IdentityChannelCapacity.lean; receipts/identity-capacity.log; receipts/wave6-main-build.txt |
| A10 | State the two-dimensional area-law target | done | PhysProof/Targets/GridAreaLaw.lean; PhysProof/Physics/Quantum/GridState.lean; receipts/wave5-main-build.txt |
| A11 | Simply connected spheres toward SU(N) | done | PhysProof/Topology/SphereCover.lean; PhysProof/Topology/PresentationVanKampen.lean; PhysProof/Algebra/LieGroup/MatrixLieGroup.lean; receipts/wave3-main-build.txt |
| A12 | GW150914 radiated-energy validation | done | PhysProof/Validation/CosmologyGravity/HawkingRadiatedEnergy.lean; receipts/wave3-main-build.txt |
| A13 | A lower bound for the hydrogen energy form | done | PhysProof/Physics/Quantum/HydrogenForm.lean; receipts/hydrogen-area-targets.log; receipts/wave5-main-build.txt |
| A14 | Machine-level complexity bridges | partial | PhysProof/Foundations/Complexity/FiniteComposition.lean; PhysProof/Foundations/Complexity/PolyTimeClosure.lean; PhysProof/Foundations/Metatheory/PvsNPCompiled.lean; receipts/polytime-closure-build.log; receipts/wave5-main-build.txt; PhysProof/Foundations/Computability/CounterUniversality/PortChecks.lean; receipts/wave7-local-build.txt; WAVE7-BRIDGES.md; PhysProof/Foundations/Complexity/CookLevin/PortChecks.lean; receipts/cooklevin-tableau-local.txt; receipts/wave7-main-build.txt; PhysProof/Foundations/Complexity/FiniteAlphabet.lean; PhysProof/Foundations/Complexity/CookLevin/FiniteAlphabetBridge.lean; PhysProof/Foundations/Complexity/CookLevin/Encoding.lean; WAVE8-ALPHABETS.md; receipts/wave8-alphabet-main-build.txt; receipts/wave8-main-final.txt; PhysProof/Foundations/Complexity/CookLevin/FramingMachine.lean; WAVE9-FRAMING.md; CERTIFICATE-RUNTIME-NEXT.md; receipts/wave9-framing-local.txt; receipts/wave9-main-build.txt; PhysProof/Foundations/Complexity/CookLevin/PolynomialMachine.lean; PhysProof/Foundations/Complexity/CookLevin/unary-source-manifest.json; WAVE10-POLYNOMIAL.md; receipts/wave10-polynomial-local.txt; receipts/wave10-main-build.txt; receipts/wave10-source-files.json; PhysProof/Foundations/Complexity/CookLevin/WordLengthMachine.lean; PhysProof/Foundations/Complexity/CookLevin/UnaryCompare.lean; WAVE11-LENGTH.md; receipts/wave11-local.txt; receipts/wave11-main-build.txt; receipts/wave11-source-files.json; PhysProof/Foundations/Complexity/CookLevin/PairSplitMachine.lean; PhysProof/Foundations/Complexity/CookLevin/CertificatePadding.lean; WAVE12-FRAMING.md; receipts/wave12-split-local.txt; receipts/wave12-padding-local.txt; receipts/wave12-main-build.txt; receipts/wave12-source-files.json; PhysProof/Foundations/Complexity/CookLevin/MachineEmbedding.lean; PhysProof/Foundations/Complexity/CookLevin/EmbeddingChecks.lean; PhysProof/Foundations/Complexity/CookLevin/UnaryPadding.lean; WAVE13-HANDOFF.md; receipts/wave13-embedding-local.txt; receipts/wave13-padding-local.txt; receipts/wave13-main-build.txt; receipts/wave13-source-files.json; PhysProof/Foundations/Complexity/CookLevin/FrameValidityMachine.lean; WAVE14-VALIDITY.md; receipts/wave14-local.txt; receipts/wave14-main-build.txt; receipts/wave14-source-files.json; PhysProof/Foundations/Complexity/CookLevin/FrameDecoderMachine.lean; WAVE15-DECODER.md; receipts/wave15-local.txt; receipts/wave15-main-build.txt; receipts/wave15-source-files.json; PhysProof/Foundations/Complexity/CookLevin/PaddingMachine.lean; PhysProof/Foundations/Complexity/CookLevin/EnvelopeRoundTrip.lean; WAVE16-ENVELOPE.md; receipts/wave16-local.txt; receipts/wave16-main-build.txt; receipts/wave16-source-files.json; PhysProof/Foundations/Complexity/CookLevin/VerifierAssembly.lean; PhysProof/Foundations/Complexity/CookLevin/ContextClosure.lean; WAVE17-VERIFIER.md; receipts/wave17-local.txt; receipts/wave17-main-build.txt; receipts/wave17-source-files.json |
| A15 | Hadamard and rectangle-residue ports | done | PhysProof/Analysis/ComplexAnalysis/PortChecks.lean; receipts/wave6-local-final.log; receipts/wave6-port-files.json; receipts/wave6-main-build.txt |
| A16 | Cite forced-flow universal computation | done | PhysProof/Targets/DigitalPhysicsBootstrap.lean; PhysProof/Targets/SpectralGapUndecidability.lean; receipts/wave3-main-build.txt |
| A17 | Longer-term operator algebra and quantum matter | partial | PhysProof/Analysis/ModularTheory/StoneBridge.lean; PhysProof/Analysis/ModularTheory/NOTICE.md; receipts/wave7-local-build.txt; WAVE7-BRIDGES.md; receipts/wave7-main-build.txt |
| S01 | docs/FRONTIER-RESEARCH.md:80-86 checked | done | docs/FRONTIER-RESEARCH.md |
| S02 | FRONTIER-RESEARCH.md:78, :280; docs/STRATEGY.md:157 | done | docs/FRONTIER-RESEARCH.md; docs/STRATEGY.md |
| S03 | FRONTIER-RESEARCH.md:30 (also :31-33, :42-47, :216, :279); docs/QUANTUM-GRAVITY-ROADMAP.md:43-45 checked | done | docs/FRONTIER-RESEARCH.md; docs/QUANTUM-GRAVITY-ROADMAP.md |
| S04 | FRONTIER-RESEARCH.md:249 | done | docs/FRONTIER-RESEARCH.md |
| S05 | Foundations/Metatheory/PvsNPCompiled.lean:582-586 (also :180, :241, :721-724); Foundations/Complexity/RandomSAT.lean:181; Papers/p-vs-np/index.html:422 checked | done | PhysProof/Foundations/Metatheory/PvsNPCompiled.lean; Papers/p-vs-np/index.html; receipts/wave3-main-build.txt |
| S06 | Combinatorics/MoserSpindle.lean:11, :78, :87, :121, :175-179, :343-350; Papers/proof-indigestion/main.tex:508-509, index.html:525, README.md:96 checked | done | PhysProof/Combinatorics/MoserSpindle.lean; Papers/proof-indigestion/index.html; receipts/wave3-main-build.txt |
| S07 | Validation/CondensedMatter/FQHEFractionalChargeTest.lean:541-556 | done | PhysProof/Validation/CondensedMatter/FQHEFractionalChargeTest.lean; receipts/wave3-main-build.txt |
| S08 | docs/STRATEGY.md:65 | done | docs/STRATEGY.md |
| S09 | Papers/p-vs-np/index.html:440 | done | Papers/p-vs-np/index.html; receipts/wave3-main-build.txt |
| S10 | docs/STRATEGY.md:51-53 checked | done | docs/STRATEGY.md |
| S11 | docs/AXIOM-LEDGER.md:102 checked | done | docs/AXIOM-LEDGER.md |
| S12 | docs/WITNESS-DEPTH.md:180-181 | done | docs/WITNESS-DEPTH.md; receipts/full-build.txt |
| S13 | .compiler-trust-registry.json | done | .compiler-trust-registry.json; receipts/compiler-trust.txt |
| S14 | Foundations/Metatheory/Lean4LeanAdapter.lean:1-60 | done | PhysProof/Foundations/Metatheory/Lean4LeanAdapter.lean; receipts/wave3-main-build.txt |
| S15 | Physics/QFT/Constructive/ClusterExpansion.lean:9, :42, :299, :583; :96, :119-127 | done | PhysProof/Physics/QFT/Constructive/ClusterExpansion.lean; receipts/wave3-main-build.txt |
| S16 | Foundations/CellularAutomata.lean:41, :213-218 | done | PhysProof/Foundations/CellularAutomata.lean; receipts/wave3-main-build.txt |
| S17 | Foundations/Pregeometry/TensorNetwork.lean:276 | done | PhysProof/Foundations/Pregeometry/TensorNetwork.lean; receipts/wave3-main-build.txt |
| S18 | docs/PILLAR-COMPLETION-CRITERIA.md:113, :115, :122, :140 | done | docs/PILLAR-COMPLETION-CRITERIA.md |

## Next decisions

- `openai-math-minlos-next`: Does the new real-coordinate product measure concentrate on the continuous dual under the nuclear hypotheses? Build the nuclear concentration and measurable projection steps before attempting to retire minlos_extension_axiom.
- `openai-math-comparator-scope`: Can a frozen capstone challenge compare every witness-bearing definition by value? Answered by the frozen-capstone replay and rejection controls; see continuity followup 774f19f9-0d7e-45bc-9804-59d296fe3f64. Definition bodies are checked; Nanoda and adversarial-build sandboxing remain outside this receipt.
- `s920-openai-modular-stone-bridge`: Can the canonical modular construction supply a PhysProof self-adjoint generator? Answered by StoneBridge and its pure-kernel guards. The next Casini obligations are relative entropy and a represented boost identification.
- `s920-openai-np-encoding`: How do the unary-framed, bounded-length, finite-work-alphabet source verifiers map to the original exact-length concatenated InNP definition? The forward original-to-framed inclusion is proved by VerifierAssembly with a real length gate and verifier conjunction. Implement the timed inverse-length splitter for original plain concatenations, then assemble bounded-to-exact envelopes and the source verifier for the reverse inclusion. Keep both definitions unchanged; data-level inversion alone is insufficient.
