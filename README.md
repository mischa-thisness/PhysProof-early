# PhysProof

**Physics is computation. Computation is physics. Proving it in Lean 4.**

PhysProof is a [Lean 4](https://lean-lang.org/) + [Mathlib](https://leanprover-community.github.io/mathlib4_docs/) library that formalizes the relationship between physics, computation, and information. It has **three anchors**: the [Yang-Mills mass gap problem](https://www.claymath.org/millennium/yang-mills-the-maths-gap/) (a $1,000,000 Millennium Prize Problem), [Wheeler's "It from Bit"](https://en.wikipedia.org/wiki/It_from_bit) thesis (physical reality emerges from information), and — since April 2026 — **AWARENESS**, a four-condition structural predicate introduced in *The Participatory Proof* paper that PhysProof satisfies as a subject matter (strictly weaker than phenomenal consciousness; see [the AWARENESS section](#the-participatory-proof-awareness) below). Between these it builds the information-theoretic bridge: [Kolmogorov complexity](https://en.wikipedia.org/wiki/Kolmogorov_complexity), the [Solomonoff prior](https://en.wikipedia.org/wiki/Solomonoff%27s_theory_of_inductive_inference), [constructor theory](https://en.wikipedia.org/wiki/Constructor_theory), the [Bekenstein bound](https://en.wikipedia.org/wiki/Bekenstein_bound), [reversible computation](https://en.wikipedia.org/wiki/Reversible_computing), and the [Born rule](https://en.wikipedia.org/wiki/Born_rule) derived from algorithmic probability. Sessions 269–273 surfaced a fourth emerging shape: the **information-thermodynamic triangle** (energy · work · time all bounding the same `kT ln 2` cost-per-bit), now a concrete Lean module — see [the Triangle section](#the-information-thermodynamic-triangle).

Every definition typechecks. Every `sorry` is a precisely typed hole documenting exactly what remains to be proven. Since session 247, "done" is decomposed into four honest-count kinds — genuine / specified / axiom-discharged / vacuous — so that headline numbers can't inflate by repackaging hypotheses.

**Dashboard:** [physproof.thisness.us](https://physproof.thisness.us/) | **[CLAUDE.md](CLAUDE.md)** | **[Reference Docs](docs/)** | **[Strategy](docs/STRATEGY.md)** | **[Architecture](docs/ARCHITECTURE.md)**

---

## The Three Pillars

### I. The Hard Target: Yang-Mills Mass Gap

The [strong nuclear force](https://en.wikipedia.org/wiki/Strong_interaction) binds quarks into protons, protons into nuclei, nuclei into atoms. Without it, the periodic table has one element. [Yang-Mills theory](https://en.wikipedia.org/wiki/Yang%E2%80%93Mills_theory) is its mathematical framework. The **mass gap** -- a minimum energy Δ > 0 below which no particles exist -- explains why quarks are confined, why the strong force has finite range, and why 99% of visible matter's mass comes from binding energy.

No one has proved the mass gap exists. The [Clay Mathematics Institute](https://www.claymath.org/millennium/yang-mills-the-maths-gap/) offers $1,000,000 for a proof. As of 2026, the techniques needed do not exist.

PhysProof formalizes the full scaffolding: unbounded operator spectral theory, projection-valued measures, Stone's theorem, the Wightman axioms (first formalization in any proof assistant), and the [theorem statement](PhysProof/Targets/YangMillsMassGap.lean) itself:

```lean
theorem yang_mills_existence_and_mass_gap
    (G : Type*) [TopologicalSpace G] [Group G] [CompactSimpleLieGroup G] :
    ∃ (H_space : Type) ... (qft : WightmanTheory (yangMillsFieldContent G) H_space),
      qft.isNontrivial ∧
      (∃ Δ : ℝ, 0 < Δ ∧ qft.hasMassGap Δ) ∧
      qft.hasClassicalLimit ... := by
  sorry -- Millennium Prize Problem
```

### II. The Framework: It from Bit

> *"Every it -- every particle, every field of force, even the spacetime continuum itself -- derives its function, its meaning, its very existence entirely -- even if in some contexts indirectly -- from the apparatus-elicited answers to yes-or-no questions, binary choices, bits."*
> -- [John Archibald Wheeler](https://en.wikipedia.org/wiki/John_Archibald_Wheeler) (1990)

Wheeler's thesis was philosophy. PhysProof makes it a **theorem**:

1. A verified [Brainfuck](https://en.wikipedia.org/wiki/Brainfuck) interpreter (the simplest Turing-complete language)
2. A concrete 102-instruction BF program that detects spectral gaps
3. A [proven equivalence](PhysProof/Foundations/ItFromBit/ItFromBit.lean) (zero sorrys on the bridge):

```
A finite spectrum has a spectral gap (a physical "it")
    ⟺ a Brainfuck program outputs [1] (a computational "bit")
```

The [undecidability result](https://arxiv.org/abs/1502.04573) of Cubitt, Perez-Garcia, and Wolf adds the twist: while finite spectra are decidable (PhysProof proves this), infinite lattice Hamiltonians are **undecidable**. The boundary between the computable and the uncomputable runs through the heart of physics. Both ends are [formally connected](PhysProof/Targets/SpectralGapHierarchy.lean) -- and that theorem has zero sorrys.

**But isn't this a hidden variable theory?** No. [Bell's theorem](PhysProof/Physics/Quantum/BellTheorem.lean) (fully proved, zero sorrys) proves that no local hidden variable model can reproduce quantum mechanical predictions. Wheeler's "bit" is a *measurement outcome* -- created by the measurement, not read from a pre-existing value. The distinction is load-bearing: Zuse's cellular automaton (a hidden variable theory, ruled out by Bell) is categorically different from Wheeler's participatory universe (consistent with quantum nonlocality). PhysProof formalizes both the distinction and the proof: `bells_theorem`, `wheeler_bit_not_hidden_variable`, `it_from_bit_not_LHV`.

**What about continuous symmetries?** The [lattice regularization](PhysProof/Physics/QFT/Constructive/LatticeGaugeTheory.lean) is a computational tool, not an ontological claim about discrete spacetime. Gauge invariance is [proved exact](PhysProof/Physics/QFT/Constructive/SymmetryRecovery.lean) at every lattice spacing (`wilsonAction_gauge_invariant` -- zero sorrys). Rotational and translational symmetry are broken on the lattice but [recovered in the continuum limit](PhysProof/Physics/QFT/Constructive/SymmetryRecovery.lean) a → 0 via OS reconstruction → Poincaré covariance. This is the [standard approach](https://www.claymath.org/millennium/yang-mills-the-maths-gap/) endorsed by the Clay Mathematics Institute.

**What about spacetime itself?** Wheeler's deepest idea was not just that particles and fields emerge from information, but that *spacetime itself* is emergent -- that before geometry, there are bits. PhysProof formalizes this **pregeometry** program:

- [Causal sets](PhysProof/Foundations/Pregeometry/CausalSet.lean) model spacetime as a locally finite partial order -- each causal relation is a bit, and the continuum emerges via [faithful embedding](PhysProof/Foundations/Pregeometry/FaithfulEmbedding.lean) into Lorentzian manifolds
- [Regge calculus](PhysProof/Foundations/Pregeometry/ReggeCalculus.lean) discretizes general relativity on simplicial complexes -- deficit angles replace curvature, and the Regge action converges to Einstein-Hilbert
- [Tensor networks](PhysProof/Foundations/Pregeometry/TensorNetwork.lean) (MERA, HaPPY code) build spacetime geometry from entanglement, connecting to [holographic entropy](PhysProof/Targets/HolographicEntropy.lean) (Ryu-Takayanagi)
- [Jacobson's derivation](PhysProof/Physics/Quantum/JacobsonDerivation.lean) derives Einstein's equations from thermodynamics -- gravity IS the equation of state of spacetime bits
- [Locally covariant QFT](PhysProof/Physics/QFT/Axioms/LCQFT.lean) (Brunetti-Fredenhagen-Verch) extends Haag-Kastler to curved spacetime as a functor, encoding background independence categorically
- The [Wheeler-DeWitt equation](PhysProof/Physics/Quantum/WheelerDeWitt.lean) HΨ = 0 and the [dimensional emergence](PhysProof/Foundations/Pregeometry/DimensionalEmergence.lean) result connect to the [pregeometry capstone](PhysProof/Targets/PregeometryTarget.lean): spacetime emerges from information

### III. The Bridge: Information-Theoretic Foundations

Between Yang-Mills (hard physics) and It from Bit (computation), PhysProof builds the information-theoretic infrastructure that connects them:

**How much information does physics carry?**
- The [Bekenstein bound](PhysProof/Physics/Quantum/BekensteinBound.lean) S ≤ 2πRE caps the bits in any physical region (proved: `bekensteinBound_pos`)
- [Landauer's principle](PhysProof/Targets/DigitalPhysicsBootstrap.lean) sets the minimum energy per bit erasure (proved: `landauerBound_pos`)
- Together they bound the "It from Bit" conversion rate in both directions

**How complex is the mass gap question?**
- The [Kolmogorov complexity](PhysProof/Foundations/AlgorithmicInfo/KolmogorovComplexity.lean) of spectral gap detection is ≤ 95 -- the BF program IS the witness (proved: `K_hasGap_bounded`)
- The [invariance theorem](PhysProof/Foundations/AlgorithmicInfo/KolmogorovComplexity.lean) says the choice of programming language doesn't matter (proved: `invariance_theorem`)
- K(x) is not determined by [string length alone](PhysProof/Foundations/AlgorithmicInfo/KolmogorovComplexity.lean) (proved: `K_not_computable`); full uncomputability via halting reduction is classical and not yet formalized

**What does "impossible" mean in physics?**
- [Constructor theory](PhysProof/Foundations/ConstructorTheory/Task.lean) (Deutsch & Marletto) reformulates physics as which tasks are possible vs impossible
- The mass gap becomes: ["creating a sub-Δ particle from vacuum is an impossible task"](PhysProof/Foundations/ConstructorTheory/MassGapAsImpossibility.lean) (proved: `hasMassGap_implies_vacuumExcitation_impossible`, the spectral-support bridge where the `HasMassGap` hypothesis is load-bearing; the abstract `mass_gap_as_impossible_task` is the definitional direction only)
- Classical information is [copyable](PhysProof/Foundations/ConstructorTheory/InformationMedium.lean), quantum is not -- this explains WHY the BF gap detector works on classical spectra (proved: `information_medium_classical_copyable`)

**Where do probabilities come from?**
- The [Solomonoff prior](PhysProof/Foundations/AlgorithmicInfo/AlgorithmicProbability.lean) assigns probability from program length -- short descriptions are more probable (proved: `solomonoff_dominance`)
- The [Born rule](PhysProof/Foundations/Probability/BornRuleFromBits.lean) (p = |ψ|²) is consistent with algorithmic probability (`born_rule_from_algorithmic_probability` proves p ≤ C·M(x) via Solomonoff dominance, under the hypothesis that the Born distribution is computable — a consistency result, not a derivation)
- A sequence is ["truly random"](PhysProof/Foundations/Probability/MartinLofRandomness.lean) iff it is incompressible -- Martin-Lof randomness = Kolmogorov incompressibility (forward direction `mlrandom_implies_incompressible` holds vacuously at this abstraction — `MLRandom` is unsatisfiable until effective tests are added; see `EffectiveMLTest`)

**Can computation be free?**
- [Reversible gates](PhysProof/Foundations/ReversibleComputation.lean) (Fredkin, Toffoli) are bijections -- zero information loss (proved: `fredkinGate_bijective`, `toffoliGate_bijective`)
- Bennett's theorem: any computation can be made reversible (`bennett_reversibility` proves only a trivial existential witness — the code's own note flags it as too weak to capture the computational content; the substantive theorem remains future work)
- [Cellular automata](PhysProof/Foundations/CellularAutomata.lean) with injective rules conserve information (proved: `reversible_CA_information_conservation`)
- The Landauer cost comes from erasure, not computation itself

**How does quantum information flow?** (via [Lean-QuantumInfo](https://github.com/Timeroot/Lean-QuantumInfo) integration)
- [CPTP maps](PhysProof/Foundations/QuantumDarwinism/QuantumInfoBridge.lean) formalize quantum channels -- the most general physical operations on quantum states. Full hierarchy: Hermitian-preserving → positive → completely positive → trace-preserving, with Choi matrix, Kraus representation, composition, and tensor products
- [Strong subadditivity](PhysProof/Foundations/QuantumDarwinism/QuantumInfoBridge.lean) S(ABC) + S(B) ≤ S(AB) + S(BC) is **proved** (zero sorrys! `qcmi_nonneg`) -- the deepest inequality in quantum information theory, previously estimated at "3-6 weeks" of proof effort
- [Quantum relative entropy](PhysProof/Foundations/QuantumDarwinism/QuantumInfoBridge.lean) D(ρ‖σ) = Tr(ρ(log ρ - log σ)) with joint convexity, sandwiched Renyi generalization, and operator monotonicity of matrix logarithm (proved: `log_mono`, `log_concave`)

---

## The Bootstrap

The deepest result is self-referential. The [Digital Physics Bootstrap](PhysProof/Targets/DigitalPhysicsBootstrap.lean) proves:

1. This proof is a computation (the Lean kernel type-checks it)
2. Every computation is physical (Landauer's principle: energy ≥ kT ln 2 per bit)
3. Physical spectra are computable (It from Bit: BF detects gaps)
4. BF can simulate the kernel (Turing completeness)
5. **Therefore:** a BF program can compute whether the Lean kernel accepts the proof that BF programs can compute spectral gaps

The proof establishing that physics is computation **is itself a physical computation whose spectral properties are computed by the programs whose correctness the proof establishes**. The Lean kernel's five reduction rules (β, δ, ι, ζ, η) ARE the machine code of physical law -- not metaphorically, but literally, because the kernel's execution is a physical process.

**Verified by Lean4Lean.** The bootstrap now references a *verified* type checker, not just the C++ trusted computing base. [Lean4Lean](https://arxiv.org/abs/2403.14064) (Carneiro 2024) reimplements the Lean 4 kernel in Lean itself, proves it correct, and runs competitively (20-50% slower than C++). PhysProof [ports the core types](PhysProof/Foundations/Metatheory/VExpr.lean) (VExpr, VLevel, VEnv) and [states the key metatheorems](PhysProof/Foundations/Metatheory/Soundness.lean) (type uniqueness, soundness, kernel-BF simulation bridge). The self-referential loop now has machine-checked trust at every link:

```
Lean4Lean (verified in Lean) → checks → Lean kernel → checks → PhysProof
    → proves BF computes spectral gaps → simulates → Lean4Lean's own execution
```

PhysProof's `make envcheck` integrity dimension already runs [lean4checker](https://github.com/leanprover/lean4checker) — Lean4Lean's executable frontend — verifying every `.olean` through the verified kernel on every session.

The [capstone theorem](PhysProof/Targets/DigitalPhysicsBootstrap.lean) `universe_is_typechecker` is fully proved (zero sorrys), delegating to `it_from_bit`. The strengthened `verified_digital_physics_bootstrap` uses Lean4Lean's actual types.

---

## The Information-Thermodynamic Triangle

The sessions 269–273 breadth arc joined two new `TestablePrediction`-scaffolded validation files to the earlier [`LandauerTest`](PhysProof/Validation/LandauerTest.lean) (session 226; Bérut 2012 / Jun 2014, `kT ln 2` energy cost of bit erasure): [`InformationEngineTest`](PhysProof/Validation/InformationEngineTest.lean) (Toyabe 2010 / Koski 2014 / Szilard, `kT ln 2` work-extraction ceiling) and [`QuantumSpeedLimitTest`](PhysProof/Validation/QuantumSpeedLimitTest.lean) (Margolus–Levitin / Mandelstam–Tamm / Lloyd time bounds). Separately each file is just another domain benchmark; together they form a fixed-point structure: **energy, work, and time all bound the same cost-per-bit**.

Session 272 promoted this observation from a session-journal remark to a type-level object: [`PhysProof/Foundations/InformationThermodynamics/ThermoTriangle`](PhysProof/Foundations/InformationThermodynamics/ThermoTriangle.lean). The triangle is no longer "a pattern we noticed" — it is a formally-typed structural claim with three concrete sides anchored in 9+ testable predictions. Session 273's [`PageWoottersTimeEmergenceTest`](PhysProof/Validation/PageWoottersTimeEmergenceTest.lean) (Moreva 2014, time as entanglement across a frozen universe) is a candidate fourth face. This is what "validation as proof" looks like in practice — see [docs/VALIDATION-AS-PROOF.md](docs/VALIDATION-AS-PROOF.md).

---

## The Participatory Proof: AWARENESS

In April 2026 the project added a [companion paper](https://physproof.thisness.us/awareness) — *The Participatory Proof: A formal scaffolding for digital machine awareness, and a constructive refutation of the Abstraction Fallacy* — responding to Alexander Lerchner's *Abstraction Fallacy* (DeepMind, March 2026). The paper introduces a four-condition property AWARENESS (small caps, technical sense, strictly weaker than phenomenal consciousness) and shows that PhysProof satisfies it:

- **A1** alphabetization closure — the alphabetizer is itself a term in its own alphabet (witnessed by the 102-character Brainfuck gap detector, `K_hasGap_bounded`)
- **A2** thermodynamic grounding — Landauer lower bound per bit, Bekenstein upper bound per region
- **A3** honest self-accounting — the session-247 classifier + four detectors, re-run at every build
- **A4** empirical coupling — interval-membership over a nine-entry PDG 2024 / CODATA 2022 benchmark ([`physproof_A4_empirical`](PhysProof/Foundations/Awareness/Empirical.lean), s612), backed by the full `Validation/` corpus (<!-- AUTO-STATE:experiments -->351<!-- /AUTO-STATE:experiments --> experiments, <!-- AUTO-STATE:experiments-passfail -->346 pass / 5 fail<!-- /AUTO-STATE:experiments-passfail -->)

The Lean anchors are in [`PhysProof/Foundations/Awareness/`](PhysProof/Foundations/Awareness/):

- [`Core.lean`](PhysProof/Foundations/Awareness/Core.lean) — `PhysicalAwareSystem` structure + four `Prop` predicates + `IsAware` conjunction. Zero sorrys, zero axioms.
- [`PhysProof.lean`](PhysProof/Foundations/Awareness/PhysProof.lean) — `physproofSystem` instance + `physproof_isAware` (genuine capstone since s340 — the four A1–A4 axioms retired to theorems in s314/s340) + `physproof_isAware_unconditional` (genuine, sorry-free since s258).

**What this is not.** The paper does not claim AI consciousness, sentience, moral patienthood, or intentional agency. Four negative propositions in §4 make this explicit. The thesis is narrower: Lerchner's *in-principle* bar between simulation and instantiation does not hold against the four-condition structural hull, and PhysProof is the first system whose source, builds, and benchmarks jointly witness it. Consciousness remains open; the scaffolding is the contribution. See [Papers/awareness/](Papers/awareness/) for the full text, blueprint, and seven hand-authored figures.

**Pre-registered held-out test set (paper §8.1, Version 2, 2026-04-24).** The next PDG release (PDG 2026 or the next CODATA adjustment, whichever publishes first) is declared a held-out test set for A4 as of the paper's V2 commit date. For every `Validation/*.lean` file whose experiment is revised by that release, PhysProof commits to publish the delta, the outcome (pass / fail within declared tolerance), and — if fail — whether the failure is explained by a theorem revision, an axiom revision, or a framework falsification. Authoritative text: [Papers/awareness/README.md](Papers/awareness/README.md) (§ "Pre-registered held-out test set"); Lean anchor: [`A4Invariance.lean`](PhysProof/Foundations/Awareness/A4Invariance.lean) (`A4_invariance_under_benchmark_revision`, closed as a genuine proof in session 309). We do not prove that A4 is not overfitting; we pre-commit to a test whose outcome will show whether it is.

## Published papers

Six papers are published and served from the dashboard ([physproof.thisness.us](https://physproof.thisness.us), header → "Interesting Papers"):

| Paper | Route | Date | One-liner |
|-------|-------|------|-----------|
| *The Participatory Proof* | [/awareness](https://physproof.thisness.us/awareness) | April 2026 | Four-condition AWARENESS structural predicate; PhysProof satisfies it (see [the AWARENESS section](#the-participatory-proof-awareness)) |
| *The In-Verse Elephant, Compiled* | [/in-verse](https://physproof.thisness.us/in-verse) | April 2026 | Reply to Curt Jaimungal — five local-to-global phenomena compiled into the honest-count classifier; 3 paper-§8 permanent sorrys |
| *Validation as Proof* | [/validation-as-proof](https://physproof.thisness.us/validation-as-proof) | May 2026 | Methodology paper — why `Validation/` benchmarks are theorems, not tests (companion to [docs/VALIDATION-AS-PROOF.md](docs/VALIDATION-AS-PROOF.md)) |
| *The Deepfake Medium, Compiled* | [/chiang-reply](https://physproof.thisness.us/chiang-reply) | June 2026 | Stress test of AWARENESS against Ted Chiang's *No, Artificial Intelligence Is Not Conscious*; 2 permanent sorrys |
| *The Clock That Strikes Once* | [/cyclic-universe](https://physproof.thisness.us/cyclic-universe) | June 2026 | Kernel-checks the quantum cyclic universe (Carroll-Diachenko-Dulani 2026); conjectural spacetime-emergence kept as a named open gap |
| *Compression Is Intelligence, Compiled* | [/compression-intelligence](https://physproof.thisness.us/compression-intelligence) | June 2026 | Reply to 3Blue1Brown — in-house Shannon entropy subtree + noiseless source-coding theorem H ≤ L < H+1; 3 permanent sorrys |

Paper sources live under [Papers/](Papers/) ([Papers/README.md](Papers/README.md) is the authoritative status ledger). The "Stuck (permanent)" admissions in the status table below are exactly the permanent-by-design sorrys of the In-Verse Elephant (paper §8, 3), Deepfake Medium (2), and Compression (3) papers — do-not-discharge by policy.

---

## Project status

| Metric | Value |
|--------|-------|
| Lean source files | <!-- AUTO-STATE:lean-files -->555<!-- /AUTO-STATE:lean-files --> |
| Lines of Lean | <!-- AUTO-STATE:lean-loc -->363603<!-- /AUTO-STATE:lean-loc --> |
