<!-- Generated from index.html by scripts/export-validation-as-proof.py. Do not edit directly. -->

PhysProof / Field notes 01An interactive methodology essay Rewritten 8 October 2026 Milestone update · 13 October 2026

# Validation as Proof.

What can a proof say about the world?

[FOLLOW THE EVIDENCE ↓](#boundary)

A proof can certify that recorded numbers satisfy a precise claim. The experiment, the interpretation, and the choice of claim still matter. This is a guide to making that boundary visible.

Research milestone / 13 October 2026

[Toward one computational account of many experiments →](#unification) Derived limits, shared mathematical mechanisms, and the connections still to prove.

<a id="boundary"></a>

01 / From an observation to a proposition

## The world does not enter a proof unchanged.

A detector clicks. A team analyzes its output. A paper reports a number. Someone copies that number into Lean.

At the end of that chain, the proof checker can answer an exact question: does this interval lie inside this mathematical bound? Each earlier step carries a different responsibility.

The useful idea behind *validation as proof* is to make comparisons with measurements explicit, inspectable mathematical statements. That gives us reproducible arithmetic and traceable assumptions. It does not turn a measurement into an axiom about reality.

The distinction is the method’s strength. A reader should be able to find where a proof ends and a scientific judgment begins.

A measurement’s journeyIllustrative example

01 / Observe & infer

*Figure: Stylized detector pulses, representing observations before analysis*

### An experimental report

Instruments, calibration, analysis choices, and an uncertainty model support a reported result.

02 / Encode

5.0 ± 1.0

### A mathematical record

The center and uncertainty become rational numbers. A citation records where the author says they came from.

03 / Check

[4, 6] ⊆ [2, 8] 2 ≤ 4 ∧ 6 ≤ 8

### An exact comparison

A proof establishes containment of these endpoints. It does not establish that the reported interval contains the true value.

The handoff is a scientific claim of correspondence: **these numbers describe this experiment.** Encoding the claim makes it inspectable; it does not prove the correspondence.

Amber marks observations and their encoding; teal marks mathematical comparisons. The colors describe roles, not levels of scientific credibility.

**What is actually in the Lean record?**

`Measurement` stores a rational value, a rational uncertainty, a proof that uncertainty is nonnegative, a dimension field, and bibliographic strings. Its interval is the closed real interval [value − uncertainty, value + uncertainty].

In this implementation, the dimension is a field, not a type index enforcing all unit consistency. A DOI is a string, not an authenticated source. Exact rational arithmetic protects the encoded calculation; the transcription and interpretation still need checking.

Implementation: `PhysProof/Validation/Measurement.lean`. The addition and scaling lemmas propagate intervals under their stated membership assumptions. They do not supply a probability distribution, independence assumptions, or calibrated coverage.

<a id="intervals"></a>

02 / A small laboratory

## What does a green light mean?

Here is the basic predicate. Choose a center *v* and an uncertainty radius *u*. The amber interval is [*v* − *u*, *v* + *u*]. The teal region is a proposed bound, fixed here at [2, 8].

**The check passes only when the entire measurement interval fits.** Overlap is weaker. Failure of containment can mean a small overhang, or complete separation; those are different situations.

LAB A / Move the measurementBrowser illustration · Lean is not running here

*Figure: The default interval [4, 6] is contained in the bound [2, 8]. The text result below reports every change.*

Center: 2–9.5; radius: 0–2. Closed intervals include their endpoints, so touching the boundary can still pass.

Contained

[4.0, 6.0] ⊆ [2, 8]

Both endpoints fit. This proves a relation between two specified intervals.

### What Lean checks

```text
m.consistentWith (Set.Icc lo hi)
↔ lo ≤ m.value - m.uncertainty
∧ m.value + m.uncertainty ≤ hi
```

Mathematical reading of `consistentWith_Icc_iff`; the source includes the coercions from rational to real numbers.

### What the word “consistent” means here

It names this particular containment predicate. It is not a general statistical test of a theory. A conventional confidence interval can extend outside a model’s allowed region even when the model is correct.

Conversely, a very broad bound can contain a bad measurement. The choice of bound determines how demanding this check is.

Definitions and equivalence: `PhysProof/Validation/Consistency.lean`. The monotonicity lemma formalizes why enlarging a bound makes containment easier.

<a id="bell"></a>

03 / A real experiment

## Bell’s inequality: one result, several claims.

In 2015, Hensen and colleagues reported a loophole-free Bell experiment with a CHSH value of **2.42 ± 0.20**. In the CHSH model used here, local hidden-variable correlations obey S ≤ 2; quantum mechanics permits values up to 2√2.

The repository records the reported numbers as exact rationals. Its interval comparison then becomes exceptionally clear.

CASE STUDY / The Hensen intervalDimensionless CHSH statistic S

**2**LOCAL MODEL CEILING

**2.42**REPORTED CENTER

**2√2**QUANTUM CEILING

*Figure: The recorded interval runs from 2.22 to 2.62. Its lower endpoint is above the local ceiling 2; its upper endpoint is below the quantum ceiling, approximately 2.828. The plot shows S from 1.8 to 3.0.*

Zoomed axis. The full comparison uses [0, 2] and [0, 2√2]. The teal region shows the visible part of the quantum bound, not a probability density.

### The arithmetic is exact.

[2.22, 2.62] fits inside [0, 2√2] and is entirely above 2. The upper-end check can use rational arithmetic: 2.62² = 6.8644 < 8, together with positivity.

Lean proves the encoded containment and non-containment claims. It also connects the comparison to formal CHSH results. A concrete Pauli CHSH operator has norm exactly 2√2, giving a mathematical source for that endpoint.

### The experimental inference is larger.

The experimental paper separately reports a local-realist null-hypothesis test with p = 0.039. That statement depends on its trial protocol and statistical analysis.

The interval theorem does not reproduce that p-value. Nor does pairing the interval with a Pauli-operator norm derive the measured center 2.42, the apparatus behavior, or the error model.

Experiment: [Hensen et al., “Loophole-free Bell inequality violation using electron spins separated by 1.3 kilometres” (2015)](https://arxiv.org/abs/1508.05949). Lean: `hensen_violates_lhv`, `hensen_consistent_with_qm`, `hensen2015_chsh_long_chain`, and `chsh_tsirelson_matches_derived` in `PhysProof/Validation/ParticlePhysics/BellTest.lean`.

The premise that cannot disappear

Theory implies comparison. Comparison fails. Therefore theory fails.

This is valid logic. The general theorem `TestablePrediction.falsify` implements it. But its first premise must be supplied: `T → isConsistent`. A theory’s bound on an ideal observable does not, by itself, guarantee containment of a noisy reported interval.

The scientific work is to justify the connection between model, observation, and decision rule. Calling the final step “falsification” cannot do that work for us.

<a id="mutations"></a>

04 / Deliberately introduce an error

## Can a wrong number still earn a proof?

Yes. A proof can establish exactly what we asked while our question was too forgiving.

The repository includes a useful stress test: move a recorded strong-coupling value from 0.1180 to 0.1225, five times its stated uncertainty of 0.0009. Keep the uncertainty unchanged. The altered interval still fits inside the canonical [0.10, 0.13] band.

LAB B / The mutation testRecorded αₛ example · exact decimal comparisons

*Figure: The default recorded interval [0.1171, 0.1189] fits inside [0.100, 0.130]. Select altered data and a narrower band to explore sensitivity.*

Still contained

[0.1171, 0.1189] ⊆ [0.100, 0.130]

The recorded interval passes. Now change the measurement to the altered value.

### Watch the bound, not just the badge.

The narrower [0.115, 0.121] band accepts the original interval and rejects the altered one. The theorem `alpha_s_tighter_band_repair_certificate` proves both facts.

This is a **repair demonstration**. It does not replace the canonical bound or supply an independent measurement. Choosing a tighter band after seeing a mutation shows sensitivity to that mutation; it does not establish predictive performance on unseen data.

### Another error survives.

For the inverse fine-structure constant, the encoded center 137.035999177 is changed to 137.035999717. The altered interval still passes the broad [137.03, 137.04] band, while a tight band around the original record rejects it.

These are valuable passing proofs of a benchmark weakness. They tell us to improve the scientific question rather than distrust the arithmetic.

Source: `PhysProof/Validation/MutationTest.lean`, especially `alpha_s_5sigma_still_passes`, `alpha_s_tighter_band_repair_certificate`, `alpha_transposed_passes_canonical_band`, and `alpha_mutant_rejected`. Here “5u” is five stated uncertainty units; it is not itself a tail probability.

<a id="evidence"></a>

05 / Reading the evidence

## Every arrow needs a reason.

The most informative question is not simply “did it compile?” It is “what connects the model to the particular quantity being compared?” A useful evidence trail exposes the following three layers.

01

### The chosen statement

Which measurement, units, uncertainty convention, and bound were encoded? Was the bound fixed before the result was inspected?

02

### The mathematical argument

Does the model derive that bound under explicit assumptions? Does the final theorem actually use that derivation?

03

### The experimental connection

Why does this instrument and analysis estimate the modeled observable? Which statistical rule makes a mismatch informative?

The current `TestablePrediction` class pairs a bound with a measurement. It does not require a derivation of that bound, an authenticated citation, a held-out evaluation, or a statistical protocol. Stronger connections must be established separately and inspected in the theorem that uses them.

Different artifacts answer different questions.

| Artifact | What it establishes | What still needs evidence |
| --- | --- | --- |
| Interval proof | A precise relation between the encoded interval and bound. | Correct transcription, uncertainty interpretation, and a scientifically demanding bound. |
| Derivation of the bound | The stated model and hypotheses entail the bound. | Applicability of that model and those hypotheses to the experiment. |
| Axiom or declaration trace | Formal assumptions or source dependencies of the selected declaration, depending on the report. | How physical predictions would change if an assumption changed. |
| Mutation test | The specified corruption is caught—or survives—the specified check. | Sensitivity to other errors and performance on independent measurements. |
| An omnibus theorem | The listed propositions hold together under their formal dependencies. | Completeness of the list, independence of its entries, and the scientific strength of each one. |

**A graph edge is not a sensitivity analysis.** PhysProof has compiler-backed declaration references, kernel axiom-closure reports, and metadata-based experiment maps. Their meanings differ. The Python axiom–experiment matrix uses annotations and tracked dependency data; it is not a kernel proof of physical influence.

The [living validation catalogue](/validation) groups the benchmark statements and exposes the omnibus theorem and source traces. This essay deliberately gives no percentage of “physics validated.” Counting declarations, experiments, and physical axioms gives different denominators; multiplying those fractions would not measure empirical adequacy.

Aggregation: `PhysProof/Validation/Omnibus.lean`. Reports: `scripts/axiom-dependency-matrix.py` and `scripts/build-proof-atlas.py`. Explore the [Proof Atlas](/atlas) for source dependencies; inspect the selected theorem’s assumptions before interpreting the picture.

<a id="unification"></a>

06 / Research milestone · 13 October 2026

## One model must carry more than one experiment.

The goal is a single computational account whose shared laws constrain many experiments, with every connection open to inspection.

The present aggregate theorem collects registered comparisons, rival-model exclusions, and selected derivations. Each new derivation strengthens a particular connection between a model and a quantity. Unification requires the connections themselves to become mathematical results.

Two experiments belong to the same account when we can identify their common state space, laws, quantities and assumptions, and prove how each measurement follows. An import edge, a shared symbol, or the same numerical constant is insufficient.

The useful next question is concrete: can an interference calculation, a communication limit and a copying limit use the same states, channels and measurement rules without changing their predictions?

**M, θ**A specified model and shared parameters, constrained by independent inputs.

**Sₑ**The preparation, dynamics and measurement setup for experiment e.

**Jₑ**A verified calculation enclosing the model’s predicted observable.

**Dₑ**The recorded data, compared under an explicit uncertainty and decision rule.

This is the target architecture. The current two-field `TestablePrediction` interface supplies a bound and a measurement; it does not implement this entire chain.

### The same parameters must face every test.

For a proposed joint account of a named corpus E, the target has the order `∃ θ ∈ Θcal, ∀ e ∈ E, agrees(M, θ, Sₑ, Dₑ)`. Here Θcal is the parameter set constrained by independent calibration. The agreement relation needs a declared statistical or deterministic meaning. Choosing a different θ for each result would make a weaker claim.

Some inputs legitimately vary with the apparatus. Their measurement, uncertainty and fitting role must be recorded. A joint account can fail: model exclusions and failed comparisons remain evidence. A general correctness theorem could cover every admissible setup within M; empirical evaluation still concerns the specified recorded corpus. No theorem here establishes agreement with every possible experiment.

### What the new derivations contribute

The finite teleportation model proves a sharp classical ceiling of **2/3** for the uniform average over six Pauli input states. The dense-coding model proves a sharp limit of **four perfectly distinguishable messages** for one transmitted qubit with preshared entanglement. The HOM model derives interference and a polarization visibility law **V = |a|²**. These are mechanisms and quantified bounds, beyond containment of a recorded number.

Their reach remains specific: deterministic finite measure-and-prepare teleportation, single-use zero-error dense coding, and the stated ideal optical model. In the HOM model every visibility from zero to one is attainable by a suitable overlap. An independently calibrated overlap is therefore essential to a predictive test; the recorded HOM observations remain unreviewed as derivation trails.

Inspect the model statements: [teleportation](/api/file?path=PhysProof/Physics/Quantum/ClassicalTeleportationBound.lean), [dense coding](/api/file?path=PhysProof/Physics/Quantum/SuperdenseCoding.lean), and [HOM interference and attainable visibility](/api/file?path=PhysProof/Physics/Quantum/HongOuMandel.lean). The [live catalogue](/validation) separately reports benchmark records, reviewed derivation trails, source audits and build evidence.

### Connections across domains

These labels classify the connection described in each card. “Proved in the stated model” establishes a mathematical result; physical applicability still needs evidence. Open each card for the source and the next missing connection.

**Quantum operations → communication and copyingProved in finite channel models**

Teleportation, universal cloning and dense coding use positive quantum states and completely positive, trace-preserving maps. Teleportation’s measure-and-prepare channel preserves its stated Born probabilities; no one-to-two-qubit channel guarantees fidelity above 5/6 for both clones on every pure input, and an explicit channel attains that guarantee; local dense-coding encoders preserve the receiver’s marginal state and allow at most four perfect messages.

**Established connection:** normalized spatial and polarized HOM amplitudes now give exactly the same coincidence probabilities when represented as density states, evolved through the unitary channel and measured by the binary POVM. The polarized model traces out unobserved internal modes. Experimental postselection and detector behavior still require their own model, and predictive visibility tests require independent overlap calibration.

[Teleportation channel action](/api/file?path=PhysProof/Physics/Quantum/ClassicalTeleportationBound.lean) · [Cloning bound](/api/file?path=PhysProof/Physics/Quantum/UniversalCloningBound.lean) · [Dense-coding converse](/api/file?path=PhysProof/Physics/Quantum/SuperdenseCoding.lean) · [HOM channel and measurement](/api/file?path=PhysProof/Physics/Quantum/HOMMeasurementBridge.lean) · [Polarization and partial trace](/api/file?path=PhysProof/Physics/Quantum/HOMMeasurementBridge.lean)

**Energy → evolution timeProved for finite diagonal evolution**

An explicit Schrödinger evolution preserves a normalized state’s norm. If that state becomes orthogonal to its initial state after time t, with nonnegative energy levels, its mean energy satisfies Et ≥ πℏ/2. A concrete example saturates the bound.

**Next connection:** justify a particular device’s evolution and show which operations meet the orthogonalization hypothesis. This finite result does not establish a universal operation rate for arbitrary computing hardware; the older unrestricted interface remains axiom-backed.

[Finite state action bound](/api/file?path=PhysProof/Physics/Quantum/MargolusLevitinFinite.lean) · [Unrestricted interface and scope](/api/file?path=PhysProof/Foundations/InformationThermodynamics/MargolusLevitin.lean)

**Atomic equations → constraints from spectral linesProved exclusion of specified approximations**

Constructed nonzero radial solutions feed energy-ratio enclosures. A shared scale fitting the recorded 1S–2S interval fails the 2S–6P interval in the specified Dirac and recoil approximations. The modeled inputs are inhabited, and the mismatch imposes a lower requirement on omitted corrections.

**Next connection:** derive and bound the remaining corrections within a common spectral and measurement model. Operator domains, completeness, QED contributions and apparatus response are not supplied by the interval exclusion.

[Radial-model exclusion](/api/file?path=PhysProof/Validation/ParticlePhysics/Hydrogen2026Test.lean) · [Required recoil remainder](/api/file?path=PhysProof/Validation/ParticlePhysics/HydrogenRecoilTest.lean)

**Circuit geometry → entanglement entropyProved for a bounded-use preparation**

Actual reduced density matrices are connected to the library’s partial trace. A grid state prepared from a product state by a circuit using each edge at most D times has entropy across a region bounded by 2D log(q) times its boundary size. Preparation geometry thus limits entanglement in the state it constructs.

**Next connection:** derive an appropriate preparation bound from a physical Hamiltonian or a spectral gap. The separate boundary-squared bound for arbitrary normalized grid states is weaker. Neither result supplies a gravitational entropy law.

[Partial-trace connection](/api/file?path=PhysProof/Physics/Quantum/GridEntropy.lean) · [Circuit boundary theorem](/api/file?path=PhysProof/Targets/GridCircuitBoundary.lean) · [General weaker bound](/api/file?path=PhysProof/Targets/GridIsoperimetry.lean)

**Information → heat and workConditional accounting and numerical comparisons**

The code proves logarithm enclosures, unit conversions and comparisons with recorded intervals. A rational Landauer accounting condition implies the corresponding real inequality. The accounting condition already includes an erasure-energy budget; that implication does not derive the physical cost of erasure.

**Next connection:** construct a common memory, bath and work protocol that establishes the premises. The Szilard/Sagawa–Ueda inequality remains a cited physical premise, and the measurement “triangle” compares records without deriving them from one thermodynamic dynamics.

[Accounting condition and consequence](/api/file?path=PhysProof/Foundations/Awareness/Thermo.lean) · [Information-engine premise](/api/file?path=PhysProof/Validation/InformationEngineTest.lean) · [Measurement triangle](/api/file?path=PhysProof/Foundations/InformationThermodynamics/ThermoTriangle.lean)

**Spacetime geometry → entropy boundsPhysical connection open**

The present holographic entropy headline depends on an opaque physical axiom. Its companion assumes the entropy formula needed for the conclusion. The Landauer–Bekenstein “duality” result establishes positivity of formulas; it does not connect their physical realizations.

**Next connection:** construct the spacetime, state and entropy assignment, then derive the bound under explicit geometric and matter assumptions. Finite circuit area bounds offer mathematical tools and examples, not this missing derivation.

[Holographic assumption and companion](/api/file?path=PhysProof/Targets/HolographicEntropy.lean) · [Scope of formula positivity](/api/file?path=PhysProof/Physics/Quantum/BekensteinBound.lean)

### Milestone ledger

1. **Established: retain the existing aggregate.** The single theorem retains registered comparisons and exclusions, CHSH predictions, selected quantum protocols and hydrogen correction requirements. The mathematical content remains in the constituent results.
2. **Established: derive protocol bounds and interference laws.** The new teleportation, dense-coding and HOM results have explicit model assumptions, witnesses and limiting cases. A recorded pass and a reviewed source remain separate evidence.
3. **Established in the finite models: connect representations and extend the certificate.** The expanded theorem retains the earlier comparisons and exclusions and explicitly includes teleportation, dense-coding and HOM interference certificates together with the HOM density-state, channel and measurement equivalence. These checked connections add neither observations nor physical laws beyond the constituent models.
4. **Open: share the physical inputs.** Fix model structure and parameter roles across a named collection of experiments. Independently measure apparatus inputs, record correlations and distinguish calibration data from evaluation data.
5. **Open: certify executable predictions.** Implement terminating numerical routines with proved error bounds and a correctness theorem connecting their outputs to the model. A Lean theorem over noncomputable real or complex objects does not itself provide such a routine.
6. **Open: test the common account.** Apply a declared uncertainty and decision rule to independent measurements; retain failures and test plausible corruptions. Proving the correctness of a checker does not prove that a physical model passes it.

Expanded aggregate: [unified_validation_with_quantum_protocols](/api/file?path=PhysProof/Validation/Unified.lean). Operational visibility: [the overlap law in the shared measurement model](/api/file?path=PhysProof/Physics/Quantum/HOMMeasurementBridge.lean). Follow changing counts and review status in the [validation catalogue](/validation) and the dashboard’s Empirical Evidence modal. This ledger records a research direction and specific mathematical progress; it is not a percentage of physics explained.

<a id="protocol"></a>

07 / Beyond a passing comparison

## Ask more of the evidence.

Exact arithmetic removes one source of uncertainty. A persuasive validation protocol must address the others. These are requirements for stronger evidence, not claims that the current scaffold already fulfills them.

1. **Make the measurement traceable.**Record the source version, table or figure, units, conversions, uncertainty convention, and extraction method. Check the transcription against the original report.
2. **Derive the quantity being tested.**Connect the actual modeled observable to the bound used by the comparison. Keep fitted constants, physical axioms, and mathematical assumptions visible.
3. **Separate fitting from evaluation.**State which data selected the model or interval. Reserve independent evidence where possible, and define the decision rule before looking at it.
4. **Give uncertainty its intended meaning.**A reported standard uncertainty, a confidence interval, and a deterministic enclosure support different inferences. Correlations and systematic effects need explicit treatment.
5. **Try to make the check fail.**Use plausible transcription errors, wrong units, model perturbations, and stronger alternative hypotheses. Report the errors that survive as well as those that fail.
6. **Publish the exact thing that was checked.**Pair source, data, toolchain, theorem statement, and build evidence at a specific revision. A fresh measurement creates a new claim; it does not erase a theorem about the old recorded numbers.

The repository’s bound-widening checker is a useful guardrail: for recognized source patterns, it flags an edited comparison that became easier to pass. It is an external development check, not a Lean theorem and not a substitute for preregistration. A bound can be unchanged and still have been chosen after seeing the data.

Guardrail implementation: `scripts/check-bound-widening.py`. For measurement uncertainty, see the [JCGM Guide to the Expression of Uncertainty in Measurement and companion documents](https://www.bipm.org/en/committees/jc/jcgm/publications).

> A theorem can settle the comparison. The experiment must still earn the interpretation.

[Inspect the living catalogue ↗](/validation)[Try to break a benchmark ↑](#mutations)

<a id="sources"></a>

Sources / Context / Revision record

## A method with a visible boundary.

This work sits alongside established efforts to make formal guarantees useful without hiding their assumptions. [seL4 documents its verification assumptions](https://sel4.systems/Verification/assumptions.html); [CompCert states the scope of its compiler-correctness guarantee](https://compcert.org/man/manual001.html). Neither should be described as simply unaware of the boundary between a formal model and its use.

Formalized physics also predates this project. [Bobbin and colleagues’ formalization of chemical physics in Lean](https://doi.org/10.1039/D3DD00077J) is one relevant example. The contribution described here is a concrete, auditable organization of measurements and comparison theorems in PhysProof. No claim of priority is needed.

The distinction between verification and validation remains useful: one concerns implementation against a specified model; the other concerns how adequately the model represents the world for its intended use. [NASA’s glossary, following AIAA terminology](https://www.grc.nasa.gov/www/wind/valid/tutorial/glossary.html), makes that distinction. An interval proof supplies evidence within that process; it does not certify the whole process.

1. Hensen et al. (2015). [Loophole-free Bell inequality violation using electron spins separated by 1.3 kilometres](https://arxiv.org/abs/1508.05949). *Nature* 526, 682–686. [doi:10.1038/nature15759](https://doi.org/10.1038/nature15759).
2. JCGM (2008). [Evaluation of measurement data—Guide to the expression of uncertainty in measurement](https://doi.org/10.59161/JCGM100-2008). JCGM 100:2008. [Official publication catalogue](https://www.bipm.org/en/committees/jc/jcgm/publications).
3. NASA Glenn Research Center. [Verification and validation glossary](https://www.grc.nasa.gov/www/wind/valid/tutorial/glossary.html), with AIAA definitions.
4. seL4. [Assumptions of the formal verification](https://sel4.systems/Verification/assumptions.html). Scope and machine-interface assumptions.
5. CompCert. [Overview and semantic-preservation guarantee](https://compcert.org/man/manual001.html). Scope of verified compilation.
6. Bobbin et al. (2024). [Formalizing chemical physics using the Lean theorem prover](https://doi.org/10.1039/D3DD00077J). *Digital Discovery* 3, 264–280.

**Milestone update · 13 October 2026**

Added a scoped goal for a shared computational model, a ledger of established and open work, and six source-linked connections across domains. The new section distinguishes finite quantum results, approximation exclusions, conditional thermodynamic accounting and the open gravitational connection. The original interval and mutation laboratories and the October 8 corrections remain intact. Changing counts stay in the live catalogue.

**What this rewrite corrects · 8 October 2026**

The earlier essay blurred a proved numerical comparison with scientific validation. This revision changes the thesis as well as the presentation.

- **Removed an unsupported validation percentage.** A fraction of benchmark statements multiplied by a fraction of axioms is not a justified measure of validated physics.
- **Separated the kernel from surrounding tools.** Citation checking, experiment metadata, dependency reports, and Git guards have distinct evidential roles.
- **Qualified “falsification.”** The generic logical theorem requires an explicit theory-to-comparison implication; a failed containment predicate alone is not a statistical rejection.
- **Made weak benchmarks visible.** The surviving mutations and the scoped repair are central examples, not a footnote.
- **Removed priority and philosophical overclaims.** Related work is described through verified primary sources; rational encoding is not a proof of correspondence with reality.
- **Replaced stale totals with inspectable sources.** The live catalogue owns changing counts. Its categories are not automatically independent experiments.

The pre-rewrite HTML and Markdown, including the 26 July 2026 correction record, are preserved verbatim under `Papers/validation-as-proof/archive/`. The repository audit is `Papers/validation-as-proof/AUDIT-2026-10-08.md`. The current Markdown companion is generated from this page so that the published explanation and its text edition stay together.

PhysProof · Validation as Proof · Rewritten 8 October 2026; milestone update 13 October 2026. Interactive calculations illustrate the stated predicates. The linked Lean declarations are the formal artifacts; this page does not run the Lean kernel.
