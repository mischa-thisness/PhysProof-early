# C_quantuminfo — summary (13 families)

Tiers: **T1** 276, 277 · **T2** 279, 273, 272 · **T3** 119, 177, 266, 274, 281, 283, 284 · **T4** 178.
Per-family evidence is in `C_quantuminfo.jsonl`. Every OAI Lean item needs a port from v4.34.1 to PhysProof's v4.30.0-rc1. OAI works on raw `Matrix`/`Fin` types, not on Lean-QuantumInfo `MState`/`CPTPMap` or PhysProof `DensityOperator`, so every port also needs a small bridge lemma.

## Ranked T1/T2

**1. 277, threshold repetition for entangled games (T1).**
- LEAN-CERTIFIED: an exponent of δ^13 with κ₀ = 2^-101 (`Main.lean`). The manuscript claims δ^5, which is not certified.
- Does it strengthen Bell / It-from-Bit? **No**, not on no-signalling, LHV exclusion or the Tsirelson value. It assumes finite-dimensional QM and bounds concentration *above* the entangled value. Its only Bell reading is a falsifier on the Tsirelson side, and it is numerically vacuous: at δ = 0.01 you need about 1e57 rounds; Storz 2023 had about 1e6.
- **The useful part is the model.** `OAI/Probability/EntangledGames/Model.lean` + `Basic.lean` (~200 lines, Mathlib-only) define `Game`, `Strategy` (state vector, PSD POVMs summing to 1), `born`, `entangledValue` and prove `born_nonneg`, `born_sum = 1`, and value ∈ [0,1].
- That is exactly the "measurement-statistics map" PhysProof admits is missing (`NonlocalRealism.lean:146-153`, text at :152). `BellTheorem.lean:344` asserts `quantumCorrelation_singlet := -cos(θa-θb)` instead of deriving it.
- **Action (L1, file in `Physics/Quantum/`):** port the model, build the singlet `Strategy`, and *derive* `quantumCorrelation_singlet`. Then bound the CHSH game value by 1/2 + √2/4 from `chsh_tsirelson_ceiling` (`TsirelsonBound.lean:226`).
- **Gap:** non-projective POVMs give contractions, but TsirelsonBound needs involutions. Either extend it or Naimark-dilate (OAI `AmplitudeDamping/Naimark.lean:15`).

**2. 276, classical capacity of generalized amplitude damping (T1).**
- LEAN-CERTIFIED: for every γ, ν ∈ [0,1], χ is additive over n uses. The **operational** capacity (codes plus one collective POVM, error → 0) equals χ₁, which is an attained scalar maximum.
- At γ = 0 the channel is the identity, so `OAI.GAD.main` yields **capacity = 1 bit per qubit, operationally**. This is a first-principles derivation (s676 directive) for `holevo_qubit_bound` (`InformationTheoryBenchmarksTest.lean:264`). Today that node has only `log₂2 = 1` plus `vonNeumannEntropy_le_log_finrank`. Its docstring at :466-472 implies χ ≤ S(ρ) is in-house; it is not.
- It also backs the prose "bare qubit = 1 bit" (`SuperDenseCodingTest.lean:89`). The γ = 0 corollary still has to be written: maximizer p = 1/2, g(0) = 0.
- Generic pieces fill a documented gap. PhysProof's pinned Lean-QuantumInfo lists "Holevo χ / HSW" as a TODO (`Capacity.lean:41-50`). The OAI files are generic over finite ι, μ:
  - `HolevoInformation.lean:91 cq_decoding_entropy_bound`: log M ≤ χ + slack for any decoding POVM. The slack includes 2·log 2, so the bound is sharp only asymptotically.
  - `Naimark.lean`.
  - `SequentialDecoder.lean:103`.
- **Action:** L1 port of those generic files plus a Validation lemma. A full 6.2k-line port is L2.

**3. 279, exact quantum factoring (T2, with L1 sub-actions).** Factoring itself has no consumer here. Three things do:
- **(a) Grover.** The challenge's ~100-line circuit semantics (X/H/S/CNOT/Toffoli/controlled gates, Born read-out) can derive the 3-qubit Grover success probability after 2 iterations: sin²(5·arcsin(1/√8)) = **121/128** (my arithmetic; to be kernel-checked). That closes part of the gap `QuantumAlgorithmBenchmarksTest.lean:477-480` states: "NOT Grover-algorithm correctness, the success-probability saturation". BBBV stays cited.
- **(b) Composition (cross-cluster, for the Computability reviewer).** OAI has a general `composeBits : TM2ComputableInPolyTime ea eb f → … eb ec g → … ea ec (g∘f)` (`Computability/MaxCut/Machines/MachineSequential.lean:379`). That is the Mathlib `proof_wanted TM2ComputableInPolyTime.comp` (pin: `Computable.lean:284`) which `PolyTime.lean:101` gives as the reason closure of P under composition is left out.
- **(c) Docstring fix (L1).** `PolyTime.lean:40-42` and `:266` say FinTM2 has "finite alphabets". Mathlib only requires the *input* stack alphabet to be finite; OAI states `∀ k, Finite Γ k` explicitly. I believe class P is unaffected, but that is reasoning, not a theorem.

**4. 273, entropy photon-number inequality (T2).**
- LEAN-CERTIFIED: the inequality on the full Fock space ℓ²(ℕⁿ), for finite-energy inputs.
- The real value is `OAI/Analysis/QuantumTrace/Basic.lean` (1847 lines, Mathlib-only, any complex Hilbert space). It provides:
  - basis-independent trace;
  - positive finite trace ⇒ compact;
  - `exists_eigenbasis` (compact symmetric ⇒ a Hilbert basis of eigenvectors);
  - `entropyOperator`;
  - `entropy_energy_bound` (S ≤ n·g(ē/n));
  - `spectral_gibbs_variational`, with equality iff the state is the Gibbs state.
- That is a template for the infinite-dimensional `DensityOperator` that `QuantumInfoBridge.lean:40` promises; today `DensityOperator.lean:182-183` is finite-dimensional only.
- It also covers the entropy side of `RegionCapacity.lean`'s Bekenstein-regime argument. It does not supply the open energy floor named at :86-88.
- **Cross-cluster:** `exists_eigenbasis` is a 40-line wrapper around a Mathlib lemma that exists at the pin (`Spectrum.lean:442`). It would lift `HilbertSchmidt.lean:425 compactSelfAdjoint_spectralDecomp` off `[FiniteDimensional]` (:428). All L1.

**5. 272, PPT-square counterexample and entanglement without key (T2).**
- LEAN-CERTIFIED: a trace-preserving PPT channel on M₂₁ whose square is not entanglement breaking, and a d = 10 PPT pair whose composition has a product-free Choi range.
- The zero-key theorem also has an OAI Lean term (`SecretKey/Main.lean theorem main`), but it is **not comparator-certified**.
- Reusable: clean definitions of CP, PPT, Separable, EntanglementBreaking and `choi` (`DimensionTen{Channel,Pair}.lean`). `IsEntanglementBreaking` is commented out in PhysProof's Lean-QuantumInfo (`CPTP.lean:431-435`). Also `PositiveMatrixMeasure` / `QuantumInstrument` (a POVM over a measurable outcome space) as a template for the POVM half of `pvm_povm_bridge`.
- Nothing in PhysProof needs these yet. Candidate: Brandão–Piani–Horodecki, cited at `Redundancy.lean:11`.

## Answers to the brief's questions

- **Q1, quantum-information infrastructure.** Yes: complementary to Lean-QuantumInfo, but scattered across family trees, not a library, and none of it uses `MState`:
  - Holevo χ, operational capacity, Naimark, sequential decoding (276);
  - bipartite POVM / Born strategies (277);
  - PPT, EB, Choi (272);
  - infinite-dimensional trace, entropy, Gibbs variational principle (273 / QuantumTrace);
  - n-qubit circuit semantics (274, 279).
- **Q2, Validation.** There are derivations, not new data:
  - 276 → `holevo_qubit_bound`;
  - 279's model → Grover success probability;
  - 277's model → the singlet correlations.

  No family brings a new measured datum.
- **Q3, does PhysProof state any of these as open?** None of the 13 problems is stated open in PhysProof. They touch PhysProof's *own* admitted gaps: `NonlocalRealism.lean:152`, `QuantumAlgorithmBenchmarksTest.lean:478`, `PolyTime.lean:101`, `RegionCapacity.lean:87`, and the Lean-QuantumInfo Holevo TODO.
- **Q4, does 277 strengthen the Bell story?** No, as explained in item 1. Its contribution is the model.

## T3 / T4, one line each

- **119 Courtade–Kumar (T3):** the noisy counterpart to the einselection paper's bracket [1, N], where all records copy a macro-bit versus all records' parity carrying it (`SynergyBroadcast.lean:150`). Under bit-flip noise no macro-bit beats one coordinate. PhysProof has no noise model.
- **177 coboundary expanders (T3):** the robust form of the F₂ H¹ = 0 that sheaf-of-sorries computes. It does not help the open full-scale certificate (`LiveImportHollow.lean:145`) or the HaPPY placeholder axiom.
- **266 MUBs d = 6 (T3):** only N(6) ≤ 5 is kernel-checked; N(6) = 3 rests on C++ plus binary64 and compiler assumptions, so label it computer-assisted if cited. No MUB content in PhysProof.
- **274 QAC⁰ parity (T3):** a compact n-qubit circuit model; no PhysProof consumer.
- **281 QAOA/SK (T3):** only conditional Parisi value identities are certified, not QAOA. Pin-relative staleness: `GaussianMeasure.lean:10` says Brownian motion is "not yet in Mathlib", but OAI's Mathlib rev has `IsBrownianReal`. Using it needs a Mathlib bump (L3).
- **283 unitary synthesis (T3, no Lean):** a precise "bits specify its" statement, with an exponentially complex oracle and diamond error 1/2.
- **284 R vs Q quartic (T3, no Lean):** context for `PhysicalSearchBudget`; BBBV claim C23 stays cited.
- **178 Ramanujan graphs (T4):** no graph-spectral content in PhysProof.
