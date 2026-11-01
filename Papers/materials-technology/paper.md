<!-- Generated text edition from template.html and content.json. -->
[PhysProof / Papers](https://physproof.thisness.us/papers) Field guide · October 2026

Materials · information · machines

# From Proof to Prototype

What can a checked theorem tell us about a real material, a memory bit, or a quantum device?

PhysProof offers exact constraints, traceable calculations and tests that can rule out a model. Its most distinctive recent results connect actual quantum circuits to entanglement budgets and measured Bell correlations to a sharp uncertainty threshold.

An applications guide · source review 10 October 2026
Six applications. Three interactive laboratories.

Illustration / count the gates that cross the cut

**Constrain** Put a ceiling on a device claim.

**Compare** Carry units and uncertainty honestly.

**Challenge** Name the observation that breaks a model.

01 / What is new here?

## The useful novelty is in the connection.

**The circuit boundary theorem and the ten-record CHSH certificate are the clearest project-specific contributions in this guide.**  They combine checked mathematics into concrete constraints with explicit failure boundaries. Their physical ingredients belong to established quantum theory; this guide makes no claim of world-first mathematical priority.

Landauer erasure, flux quantization, confined modes and quantum speed limits are established physics. PhysProof's contribution is a reusable checked derivation or accounting chain. That can improve a model's reliability before it reaches the test bench.

The inspected results do not establish a newly discovered material or an independently confirmed physical prediction unique to PhysProof. The opportunity today is **proof-backed model testing**.

[The applications](#applications) [Try the bounds](#laboratories) [Predictive power](#prediction) [Open frontier](#frontier) [Next experiments](#experiments)

02 / Six routes to the bench

## Where the proofs touch technology

Each card separates the result from its proposed use. Open the evidence panel to inspect assumptions, a test and a Lean source.

Quantum materials 01

### An entanglement budget

S(A) ≤ 2 D ln(q) |∂A|

Project-specific formal construction

Start with a pure computational-basis product state on a square grid. Apply nearest-neighbor unitary gates, using each edge at most D times. PhysProof bounds the actual prepared state's entropy across a region by its boundary size. A sharper theorem counts the gates that really cross the cut.

**Use it for.**  Audit a proposed preparation circuit for a spin-system simulator or a materials ansatz. The Bell-gate example produces a real nonzero entropy change, ln 2; this is more than an empty existence claim.

Assumptions, test and source

**Test.**  A certified entropy lower bound above the applicable ceiling would exclude the joint preparation model. Product input, local dimension, gate connectivity and the entropy estimator all need independent checks.

**Boundary.**  The general gap-only area law remains open. This theorem supplies neither a ground-state preparation algorithm for every material nor an efficient tensor-network simulation guarantee.

[`entropy_edge_circuit_le_boundary` ↗](https://physproof.thisness.us/?file=PhysProof%2FTargets%2FGridCircuitBoundary.lean#L144) [Area laws and quantum materials ↗](https://arxiv.org/abs/0808.3773)

Quantum devices 02

### How much uncertainty fits?

0 ≤ k < 35/18

Project-specific exact certificate

Ten distinct recorded CHSH intervals fit strictly above the classical ceiling 2 and at or below the quantum ceiling 2√2 exactly while their common uncertainty multiplier k is below 35/18. At the endpoint, Hensen 2016 touches 2.

**Use it for.**  An exact robustness audit for reported correlations from diamond spins, atoms, photons and superconducting devices. The quantum ceiling is derived for normalized finite-dimensional states with the required dichotomic observables and commutation conditions.

Assumptions, test and source

**Test.**  At k = 2, the all-record containment claim fails. This is a useful regression test of the certificate and an explicit boundary for what the encoded intervals establish.

**Boundary.**  This is deterministic interval arithmetic on published records, not a p-value, ten independent experiments, a prediction of every device's score, or a cryptographic security proof. General quantum scores lie in [−2√2, 2√2]; only these measured intervals sit above 2.

[`chsh_prediction_certificate` ↗](https://physproof.thisness.us/?file=PhysProof%2FValidation%2FQuantumInfo%2FCHSHPrediction.lean#L136) [Bell violation in superconducting circuits ↗](https://www.nature.com/articles/s41586-023-05885-0)

Memory and computation 03

### Price the irreversible bit

Q ≥ kBT ln 2

Established physics, checked accounting

The Landauer ladder checks units and uncertainty intervals across nanomagnetic memory, a feedback trap and cryogenic molecular magnets. Hong's encoded interval lies wholly above the erasure floor; the corrected Jun and Gaudenzi intervals straddle it.

**Use it for.**  Compare heat or work per erased bit across memory technologies using a common dimensionless scale. Catch a misplaced power of ten or a claim that turns an overlapping interval into a precise confirmation.

Assumptions, test and source

**Test.**  For a protocol to challenge the floor, establish the erasure assumptions, count the complete thermodynamic resources, and show that the relevant mean and its uncertainty lie below the applicable bound. One unusually cool trajectory is insufficient.

**Boundary.**  The physical Landauer inequality is a model/empirical premise here. The ratio theorem rescales that premise; it does not derive thermodynamics from logic. Reversible computation, biased inputs, finite-time costs and side information require their own accounting.

[`landauer_ladder_floor_matches_derived` ↗](https://physproof.thisness.us/?file=PhysProof%2FValidation%2FLandauerLadderTest.lean#L320) [Bérut et al. on one-bit erasure ↗](https://www.nature.com/articles/nature10872)

Superconducting metrology 04

### A quantum ruler for a circuit

Φ₀ = h/(2e)

Established physics, formal derivation

Single-valued phase winding gives integer flux spacing. With the model's Cooper-pair charge, the spacing is h/(2e). Exact arithmetic on SI constants encloses the flux quantum in [2.06, 2.08] femtowebers.

**Use it for.**  Trace the arithmetic behind flux calibration and superconducting voltage standards. For a chosen 10 GHz drive, the ideal first step is about 20.678 microvolts; the repository proves the band [20.6, 20.8].

Assumptions, test and source

**Test.**  Compare flux spacing or voltage steps with the independently calibrated model and frequency. Exact identities among the constants also catch unit and transcription errors before any experiment is interpreted.

**Boundary.**  The file assumes the phase–flux coupling and pair charge. Its AC result differentiates a supplied linear phase law; it does not derive microscopic tunneling. The 10 GHz example is an illustrative calculation, not Shapiro's historical measurement.

[`flux_quantized` ↗](https://physproof.thisness.us/?file=PhysProof%2FPhysics%2FCondensedMatter%2FJosephsonRelation.lean#L133) [NIST on Josephson voltage metrology ↗](https://www.nist.gov/publications/application-josephson-effect-electrical-metrology)

Confinement and resonators 05

### Let the walls choose the modes

kL = nπ,  n ≠ 0

Established physics, formal derivation

A nonzero, twice continuously differentiable solution of the one-dimensional Helmholtz equation, on a positive-length interval, vanishing at both walls, must have kL equal to a nonzero integer multiple of π. The lowest possible |k| is π/L. The proof derives the allowed modes from the differential equation.

**Use it for.**  A checked core for ideal quantum wells, standing waves and resonators. A device-level energy or frequency prediction additionally needs a dispersion relation, material parameters and appropriate boundary conditions.

Assumptions, test and source

**Test.**  A reliably observed mode below the ideal floor would challenge the chosen walls, geometry or wave equation. In a finite-barrier well, penetration changes the effective boundary problem and has to be modeled.

**Boundary.**  There is no registered laboratory validation attached to this derivation in the inspected tree. Finite barriers, losses, disorder and a fitted effective mass are outside its present scope.

[`dirichlet_mode_quantized` ↗](https://physproof.thisness.us/?file=PhysProof%2FPhysics%2FQuantum%2FDirichletBox.lean#L112)

Quantum control 06

### A speed limit for state change

τ ΔE ≥ πℏ/2

Established physics, formal derivation

For the stated bounded, self-adjoint, time-independent Hamiltonian model with a normalized pure initial state and unitary evolution, PhysProof derives the Mandelstam–Tamm orthogonalization bound and a cosine-squared lower bound on survival probability over its stated time interval. The Lean file uses ℏ = 1.

**Use it for.**  Check whether an ideal quantum-control proposal promises a state change faster than its energy spread permits. The survival bound constrains a whole early-time curve, rather than only one final transition.

Assumptions, test and source

**Test.**  A conflicting survival curve would require rechecking energy variance, isolation, time dependence and state preparation. Applying this theorem to an open or driven device requires a further bridge.

**Boundary.**  This is not a T₂ prediction or a fault-tolerance threshold. The repository's quantum-speed-limit benchmark entries include rounded theoretical constants, so those entries do not supply independent laboratory confirmation.

[`orthogonalization_time_bound` ↗](https://physproof.thisness.us/?file=PhysProof%2FPhysics%2FQuantum%2FHilbertSpaceQM.lean#L1287)

03 / Work with the numbers

## Three small laboratories

The formulas and certificate have Lean anchors. These browser calculations and drawings are illustrative JavaScript, separately tested; they are not Lean proof execution.

### Count the boundary crossings

Conditional theorem → illustrative budget

Start from the theorem’s pure basis product input. Choose a local dimension, a number of boundary edges and a maximum use count per edge. Divide the natural-log entropy by ln 2 to read the budget in bits.

States per site q 2Boundary edges |∂A| 4Maximum uses of each edge D 1

Default example: q = 2, four boundary edges, one use per edge.

Prepared-state entropy ceiling

8 bits

2 × 1 × log₂(2) × 4 = 8 bits

This is an upper bound, not an expected entropy. The number of sites on either side may impose a tighter dimension bound. No particular circuit is simulated here.

A Bell pair across one cut has **1 bit**  of entropy. The crossing-gate theorem allows up to **2 bits per crossing qubit gate** ; the example demonstrates nonzero content, not saturation.

### Stretch the Bell-test intervals

Recorded observations + exact threshold

Each line is S ± k·u, where u is the uncertainty encoded for that record. The shaded region is (2, 2√2]. At k = 1, all ten intervals fit. Increase k to find the first loss of strict separation from 2.

Common interval multiplier k 1.000

Original intervalsExact boundary 35/18Try k = 2

CHSH score S

2 2.5 2√2

[Rosenfeld 2017](https://doi.org/10.1103/PhysRevLett.119.010402)

[Weihs 1998](https://doi.org/10.1103/PhysRevLett.81.5039)

[Nadlinger 2022](https://doi.org/10.1038/s41586-022-04941-5)

[Hensen 2016](https://doi.org/10.1038/srep30289)

[Zhang 2022](https://doi.org/10.1038/s41586-022-04891-y)

[BIG Bell ETH 2018](https://doi.org/10.1038/s41586-018-0085-3)

[Matsukevich 2008](https://doi.org/10.1103/PhysRevLett.100.150404)

[Ansmann 2009](https://doi.org/10.1038/nature08363)

[Hensen 2015](https://doi.org/10.1038/nature15759)

[Storz 2023](https://doi.org/10.1038/s41586-023-05885-0)

All ten encoded intervals fit the window at k = 1.

The limiting record is Hensen 2016: 2.35 − (35/18) × 0.18 = 2 exactly. Touching 2 fails the strict lower bound. This arithmetic does not reproduce the experiments' statistical tests or close their laboratory loopholes. The records are distinct, not asserted independent. [Primary source for the limiting record ↗](https://arxiv.org/abs/1603.05705)

Read the plotted values and sources

 | Recorded result | S | Encoded u | Interval at selected k

 | [Rosenfeld 2017](https://doi.org/10.1103/PhysRevLett.119.010402)  | 2.221 | 0.033 | [2.1880, 2.2540]

 | [Weihs 1998](https://doi.org/10.1103/PhysRevLett.81.5039)  | 2.73 | 0.02 | [2.7100, 2.7500]

 | [Nadlinger 2022](https://doi.org/10.1038/s41586-022-04941-5)  | 2.677 | 0.006 | [2.6710, 2.6830]

 | [Hensen 2016](https://doi.org/10.1038/srep30289)  | 2.35 | 0.18 | [2.1700, 2.5300]

 | [Zhang 2022](https://doi.org/10.1038/s41586-022-04891-y)  | 2.578 | 0.075 | [2.5030, 2.6530]

 | [BIG Bell ETH 2018](https://doi.org/10.1038/s41586-018-0085-3)  | 2.3066 | 0.0012 | [2.3054, 2.3078]

 | [Matsukevich 2008](https://doi.org/10.1103/PhysRevLett.100.150404)  | 2.22 | 0.07 | [2.1500, 2.2900]

 | [Ansmann 2009](https://doi.org/10.1038/nature08363)  | 2.0732 | 0.0003 | [2.0729, 2.0735]

 | [Hensen 2015](https://doi.org/10.1038/nature15759)  | 2.42 | 0.2 | [2.2200, 2.6200]

 | [Storz 2023](https://doi.org/10.1038/s41586-023-05885-0)  | 2.0747 | 0.0033 | [2.0714, 2.0780]

### The cost of forgetting

Established model → illustrative SI calculation

For ideal erasure of an initially unbiased classical bit under the usual isothermal Landauer assumptions, the mean heat floor is kBT ln 2. Move the temperature and the erasure rate to see how that floor scales.

Temperature 300 KErased bits per second10⁹ bits/s10¹² bits/s10¹⁵ bits/s10¹⁸ bits/s

Default: 300 K, 10¹² erased bits per second.

Ideal mean erasure floor

2.871 zJ

per erased bit · **2.871 nW**  at the selected rate

SI kB = 1.380649 × 10⁻²³ J/K. Cooling overhead, finite-speed dissipation, peripheral electronics and error correction are additional costs. The bound does not estimate a processor's actual power.

 | Encoded erasure result | In kBT ln 2 units | What the interval establishes

 | [Hong · nanomagnetic memory](https://doi.org/10.1126/sciadv.1501492)  | 2.09 ± 0.50 | Wholly above 1

 | [Jun · feedback trap](https://arxiv.org/abs/1408.5089)  | 1.024 ± 0.043 | Straddles 1

 | [Gaudenzi · molecular magnet](https://arxiv.org/abs/1703.04607)  | 1.24 ± 0.35 | Straddles 1

These rounded, source-linked records come from the corrected Landauer ladder; work and heat retain their respective experimental protocols. An interval straddling a floor neither establishes full containment above it nor proves a violation.

Interactive controls require JavaScript. The formulas, default examples and complete source-linked tables remain readable.

04 / What predictive power means

## A prediction needs a physical bridge.

Lean checks an implication: **if this model applies, then this consequence follows.**  For experiment, the model also needs a measured observable, independently justified inputs and a defensible uncertainty procedure.

PhysProof is strongest at proving consequences inside a model, enclosing numerical calculations and checking encoded data. Its retrospective certificates become prospective tests when the bounds, input provenance and rejection rule are fixed before new data arrive.

**1. Specify**

Name the material, state, interactions, boundary conditions and observable.

**2. Derive**

Prove a bound or relation without importing the desired answer as a premise.

**3. Measure**

Calibrate inputs separately; retain raw data, uncertainty and protocol.

**4. Compare**

State whether the result fits, overlaps, excludes, or leaves the test inconclusive.

**Containment is a precise arithmetic claim.**  In the validation framework it means the entire encoded interval lies inside the stated bound. Failure of containment alone is not automatic physical falsification: an interval can merely straddle an edge. A theorem called `TestablePrediction.falsify` also needs a premise that the theory implies that exact consistency criterion.

The generated omnibus gathers registered results. It does not derive all physics, certify every citation, or turn retrospective agreement into discovery. [Read Validation as Proof ↗](https://physproof.thisness.us/validation-as-proof)

05 / The frontier stays visible

## A material name is not a material prediction.

**Silicon is the instructive example.**  The current `silicon_has_band_gap` statement uses a generic two-site SSH witness. It does not model the diamond lattice or predict silicon's approximately 1.1 eV gap. The finite-chain SSH theorem establishes an existential positive spectral gap, not a calibrated material band structure.

[Inspect the explicit silicon scope disclosure ↗](https://physproof.thisness.us/?file=PhysProof%2FPhysics%2FCondensedMatter%2FBandGap.lean#L1129)

**Superconducting discovery is another open bridge.**  Enclosing a known weak-coupling BCS constant does not predict a new compound's critical temperature. A certificate for phase winding does not decide which material superconducts.

For batteries, catalysts, alloys, thermal transport or device lifetime, the inspected results supply no validated composition-to-property predictor. Such a predictor would need an appropriate microscopic model, parameters and prospective experimental evidence.

Likewise, an area-law bound alone is insufficient to guarantee efficient simulation in higher dimensions. [Ge and Eisert explain that limitation ↗](https://arxiv.org/abs/1411.2995)

06 / A practical research agenda

## Three experiments worth making precise

Proposed next steps. These are applications of the existing results, not experiments already performed by PhysProof.

A / Quantum simulation

### A preparation audit

Choose a small, fully characterized qubit grid with a pure basis product input. Fix the cut and record crossing gates before measuring. Certify an entropy lower bound with a method valid for the prepared state.

**Decision:**  does it exceed the applicable circuit ceiling? If so, identify which preparation or measurement premise fails. Extend the model explicitly before admitting noise or uncounted couplings.

B / Memory materials

### An erasure ledger

Measure a specified nanomagnetic erasure protocol across temperature and duration, counting mean work or heat with the required protocol-dependent accounting.

**Decision:**  does the calibrated interval lie above, straddle, or fall wholly below the justified bound? Pre-register uncertainty handling and separate intrinsic bit costs from control and refrigeration.

C / Quantum networks

### A fresh Bell record

Fix CHSH settings, sampling and loophole controls before collecting an independent new record. Compare its interval with the existing state-level ceiling and classical bound.

**Decision:**  can it join the corpus, and what new common uncertainty radius follows? Derive a new certificate; do not reuse 35/18 after changing the data.

07 / Inspect the claim

## The proof stays attached.

The application cards link to the relevant Lean declarations and experimental or background sources. The claim audit records the reviewed source revision, exact files and source hashes. Suggested device uses are identified as applications of a model, not demonstrated engineering outcomes.

[Download the claim audit (JSON)](https://physproof.thisness.us/materials-technology/claim-audit.json)  · [Read the text edition](https://physproof.thisness.us/materials-technology/paper.md)  · [Explore the validation catalogue](https://physproof.thisness.us/validation)

Reviewed baseline source: `48ee95d0d934b59251b297033da35e2d4607a167`. QuantumSpeedLimitTest.lean was re-reviewed on 2026-10-23 at `18a794490eda0eaf22e79b0e0bd2f4451cb1a88f`; the application claims are unchanged. HilbertSpaceQM.lean was re-reviewed on 2026-10-14 at `5218f5a8c61abfd987aa64125819a5d1102e9ed6`; the application claims are unchanged. CHSHPrediction.lean was re-reviewed on 2026-10-23 at `18a794490eda0eaf22e79b0e0bd2f4451cb1a88f`; the application claims are unchanged. LandauerLadderTest.lean was re-reviewed on 2026-10-23 at `c546e311e87a8e69e218155085d7ec43b42f6219`; the application claims are unchanged. GridAreaLaw.lean was re-reviewed on 2026-10-23 at `3d2b506fc8e7c8040150e55483bb263f3e513832`; the application claims are unchanged. DirichletBox.lean was re-reviewed on 2026-10-23 at `3d2b506fc8e7c8040150e55483bb263f3e513832`; the application claims are unchanged. HilbertSpaceQM.lean was re-reviewed on 2026-10-23 at `3d2b506fc8e7c8040150e55483bb263f3e513832`; the application claims are unchanged. GridEdgeCircuit.lean was re-reviewed on 2026-10-23 at `b39ee34c44d445a109ff535c854bdd04e3283d76`; the application claims are unchanged. GridCircuitBoundary.lean was re-reviewed on 2026-10-23 at `f040cd0d240adde98bf16cb9a00ff8dced2fda2e`; the application claims are unchanged. The 2026-10-23 review of QuantumSpeedLimitTest.lean now points to `5237f6af1082f681ca98496b706cb9910ca02af7`, which holds the same file bytes; no new review was made. The 2026-10-23 review of CHSHPrediction.lean now points to `5237f6af1082f681ca98496b706cb9910ca02af7`, which holds the same file bytes; no new review was made. The 2026-10-23 review of LandauerLadderTest.lean now points to `5237f6af1082f681ca98496b706cb9910ca02af7`, which holds the same file bytes; no new review was made. The page adds no Lean theorem and changes no proof or experimental count. Existing proof guards and historical receipts describe their own scope; browser self-checks verify only the numerical presentation.

**PhysProof**  · From Proof to Prototype
A bridge from formal statements to useful questions.

[Back to all papers](https://physproof.thisness.us/papers)
[Return to the argument ↑](#contribution)
