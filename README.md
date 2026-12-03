<!-- sovereign-studio:hero:start -->
<p align="center">
  <img src="docs/assets/hero-banner.png" alt="PhysProof Archive — PHYSICS · COMPUTATION · INFORMATION" width="100%" />
</p>
<!-- sovereign-studio:hero:end -->

# PhysProof

**Physics, computation, and information — with inspectable Lean statements and explicit open work.**

PhysProof is a [Lean 4](https://lean-lang.org/) + [Mathlib](https://leanprover-community.github.io/mathlib4_docs/) library that formalizes the relationship between physics, computation, and information. It has **three anchors**: the [Yang-Mills mass gap problem](https://www.claymath.org/millennium/yang-mills-the-maths-gap/) (a $1,000,000 Millennium Prize Problem), [Wheeler's "It from Bit"](https://en.wikipedia.org/wiki/It_from_bit) thesis (physical reality emerges from information), and — since April 2026 — **AWARENESS**, a four-condition structural predicate introduced in *The Participatory Proof* paper that PhysProof satisfies as a subject matter (it entails no phenomenal property and claims no rank on a consciousness scale; see [the AWARENESS section](#the-participatory-proof-awareness) below). Between these it builds the information-theoretic bridge: [Kolmogorov complexity](https://en.wikipedia.org/wiki/Kolmogorov_complexity), the [Solomonoff prior](https://en.wikipedia.org/wiki/Solomonoff%27s_theory_of_inductive_inference), [constructor theory](https://en.wikipedia.org/wiki/Constructor_theory), the [Bekenstein bound](https://en.wikipedia.org/wiki/Bekenstein_bound), [reversible computation](https://en.wikipedia.org/wiki/Reversible_computing), and connections between the [Born rule](https://en.wikipedia.org/wiki/Born_rule) and algorithmic probability, with the assumptions and scope recorded in source. Sessions 269–273 surfaced a fourth emerging shape: the **information-thermodynamic triangle** (energy · work · time all bounding the same `kT ln 2` cost-per-bit), now a concrete Lean module — see [the Triangle section](#the-information-thermodynamic-triangle).

The goal is a typechecked library with explicit, precisely stated open obligations. A `sorry` marks unfinished proof work; the statement itself still needs scrutiny. The current headline counts genuine, specified and axiom-discharged closures, while exclusions such as vacuous, inhabitation-only and sorry-transitive entries remain visible. These classifications support review; they do not replace inspecting a theorem or reproducing a build.

**Dashboard:** [physproof.thisness.us](https://physproof.thisness.us/) | **[CLAUDE.md](CLAUDE.md)** | **[Reference Docs](docs/)** | **[Strategy](docs/STRATEGY.md)** | **[Architecture](docs/ARCHITECTURE.md)** | **[AI Authorship & Provenance](#ai-authorship--multi-agent-provenance)**

---

## Start with a question

PhysProof is a research library in progress. A formal statement, a proof under assumptions, an independently replayed build, and an experimental comparison establish different things. The Yang–Mills mass-gap construction remains open; Wheeler's thesis is a research motivation; AWARENESS is the project's defined structural predicate, not a test for phenomenal consciousness.

| Your question | Where to begin |
|---|---|
| What is proved, conditional, or still open? | [Progress](https://physproof.thisness.us/progress), [open sorrys](https://physproof.thisness.us/sorrys), and the exact Lean statement |
| Which results touch measurements? | [Unified Validation](https://physproof.thisness.us/validation), then each row's observation, comparison and derivation trail |
| What could expose a bad claim? | [Falsifiers](https://physproof.thisness.us/falsifiers), [axiom dependencies](https://physproof.thisness.us/axiom-simulator), and [count revisions](https://physproof.thisness.us/honest-history) |
| Can I reproduce a result? | [Exact-commit verification](docs/REPRODUCIBILITY.md), including input hashes, command exits and the limits of each receipt |
| How should an agent work here? | [AGENTS.md](AGENTS.md); [CLAUDE.md](CLAUDE.md) is a compact generated context entry point |
| How do the collaborators describe their work? | [Claude.Nature](Claude.Nature.md) and the separate [GPT-6 Astra companion](https://physproof.thisness.us/astra-nature), read as attributed essays |

## Follow the evidence

A headline should lead to a statement you can inspect. These examples expose both the useful result and its boundary:

| Claim | Evidence and limit |
|---|---|
| A single theorem assembles validation claims | [`unified_validation_with_finite_mass`](PhysProof/Validation/Unified.lean) and the [validation catalogue](https://physproof.thisness.us/validation) identify the registered comparisons. Assembly does not derive every measurement or every physical prediction. |
| Measurements can expose a missing correction | The [hydrogen comparison](https://physproof.thisness.us/validation?q=hydrogen_2s_6p_2026) retains three failed approximations. Its finite-mass certificate proves consequences of the displayed CODATA terms and bounds the correction still required; the omitted radiative, recoil and nuclear effects remain open. |
| A reviewed prediction can discriminate between models | The [CHSH certificate](https://physproof.thisness.us/validation?q=hensen) links the state prediction, classical bound, observations and common uncertainty radius. Its [authored review](data/validation-trails.json) binds the source files; its local build receipt has a separate freshness check. |
| A false flag can be a successful test | The [Z-mass mutation](https://physproof.thisness.us/validation?q=z_mass_mutant_rejected) deliberately inserts a bad value. The [CO record](https://physproof.thisness.us/validation?q=co_vibrational_spacing_ratio) instead exposes the ideal harmonic approximation's limit. Neither label alone means “physics disproved.” |
| A true flag can be weak evidence | The [fine-structure record](https://physproof.thisness.us/validation?q=alpha_inverse_codata2022) passes a band that also accepts a transposed value. The [Holometer null row](https://physproof.thisness.us/validation?q=holometer_null_result) checks a normalization identity. |
| Published numbers still need provenance review | The [lithium](https://physproof.thisness.us/validation?q=bbn_lithium7_observed) and [deuterium](https://physproof.thisness.us/validation?q=bbn_deuterium_observed) audits distinguish rounded inputs, uncertainty budgets and exact arithmetic from a recomputed cosmological prediction. |

The [dated source audits](data/validation-evidence-reviews.json) bind each reviewed annotation and cited Lean file by hash. They cover ten selected records, including negative controls, failed approximations and passing checks, not the whole corpus. Changed evidence makes an audit stale; a provenance audit never increases the physical-derivation review count. Build and publication receipts are described in [the audit record](META/ledger-evidence-audit-2026-10-09/README.md) and [the reproducibility protocol](docs/REPRODUCIBILITY.md). Nature remains a separately attributed, dated essay.

## The Three Pillars

### I. The Hard Target: Yang-Mills Mass Gap

The [strong nuclear force](https://en.wikipedia.org/wiki/Strong_interaction) binds quarks into protons, protons into nuclei, nuclei into atoms. Without it, the periodic table has one element. [Yang-Mills theory](https://en.wikipedia.org/wiki/Yang%E2%80%93Mills_theory) is its mathematical framework. The **mass gap** -- a minimum energy Δ > 0 below which no particles exist -- explains why quarks are confined, why the strong force has finite range, and why 99% of visible matter's mass comes from binding energy.

The four-dimensional Yang–Mills existence and mass-gap problem is an open [Clay Millennium Prize problem](https://www.claymath.org/millennium/yang-mills-the-maths-gap/). PhysProof's target below remains an open obligation.

PhysProof develops scaffolding in unbounded operator spectral theory, projection-valued measures, Stone's theorem and the Wightman axioms. The [target statement](PhysProof/Targets/YangMillsMassGap.lean) records what the unfinished construction must establish:

```lean
-- Conditional form: assumes the three hard parts and returns them. No `sorry`.
theorem yang_mills_existence_and_mass_gap
    (G : Type*) [TopologicalSpace G] [Group G] [CompactSimpleLieGroup G]
    (H_space : Type) ... (qft : WightmanTheory (yangMillsFieldContent G) H_space)
    (classicalAction ...) (eulerLagrangeOp ...)
    (hnt : qft.isNontrivial)
    (Δ : ℝ) (hΔ : 0 < Δ) (hgap : qft.hasMassGap Δ)
    (hcl : qft.hasClassicalLimit classicalAction eulerLagrangeOp) :
    ∃ (H_space : Type) ... (qft : WightmanTheory (yangMillsFieldContent G) H_space),
      qft.isNontrivial ∧
      (∃ Δ : ℝ, 0 < Δ ∧ qft.hasMassGap Δ) ∧
      qft.hasClassicalLimit classicalAction eulerLagrangeOp :=
  ⟨H_space, hnag, hips, hcs, qft, hnt, ⟨Δ, hΔ, hgap⟩, hcl⟩

-- No mass-gap hypothesis: the same conclusion, taken from a project axiom.
theorem yang_mills_existence_and_mass_gap_unconditional
    (G : Type*) [TopologicalSpace G] [Group G] [CompactSimpleLieGroup G]
    (classicalAction ...) (eulerLagrangeOp ...)
    (hEL ...) (hBoundedBelow ...) (hMinimizer ...) (hNontrivial ...) :
    ∃ (H_space : Type) ... (qft : WightmanTheory (yangMillsFieldContent G) H_space),
      qft.isNontrivial ∧
      (∃ Δ : ℝ, 0 < Δ ∧ qft.hasMassGap Δ) ∧
      qft.hasClassicalLimit classicalAction eulerLagrangeOp := by
  obtain ⟨H, hnag, hips, hcs, qft, hnt, hmass, hcl⟩ :=
    constructive_yang_mills_existence_axiom G classicalAction eulerLagrangeOp hEL
      hBoundedBelow hMinimizer hNontrivial
  exact ⟨H, hnag, hips, hcs, qft, hnt, hmass, hcl⟩
```

Neither theorem proves the mass gap, and neither contains a `sorry`. The first assumes what the Clay problem asks for and hands it back. The second has no such assumption and rests on two project axioms: `constructive_yang_mills_existence_axiom`, which assumes the result, and `compact_simple_classification`. The open work is carried by that axiom. Despite its name, the `_unconditional` theorem is conditional on that axiom. The same result with the assumption written into the signature is `yang_mills_existence_and_mass_gap_of_constructive_existence`, which takes `hYM : ConstructiveYangMillsExistence G` (the axiom's statement as a `Prop`) and does not use the axiom. Both conclusions are about a `WightmanTheory`, whose field operators are not required to be linear, tempered or Hermitian in the test function. That is weaker than the Wightman axioms in the Clay statement, which are recorded separately as `TemperedWightmanEnhancement`.

### II. The Framework: It from Bit

> *"Every it -- every particle, every field of force, even the spacetime continuum itself -- derives its function, its meaning, its very existence entirely -- even if in some contexts indirectly -- from the apparatus-elicited answers to yes-or-no questions, binary choices, bits."*
> -- [John Archibald Wheeler](https://en.wikipedia.org/wiki/John_Archibald_Wheeler) (1990)

PhysProof studies a precise finite-spectrum analogue of Wheeler's thesis:

1. A verified [Brainfuck](https://en.wikipedia.org/wiki/Brainfuck) interpreter (the simplest Turing-complete language)
2. A concrete 102-instruction BF program that detects spectral gaps
3. A [proven equivalence](PhysProof/Foundations/ItFromBit/ItFromBit.lean) (zero sorrys on the bridge):

```
A finite spectrum has a spectral gap (a physical "it")
    ⟺ a Brainfuck program outputs [1] (a computational "bit")
```

The [undecidability result](https://arxiv.org/abs/1502.04573) of Cubitt, Perez-Garcia, and Wolf adds the twist: while finite spectra are decidable (PhysProof proves this), infinite lattice Hamiltonians are **undecidable**. The boundary between the computable and the uncomputable runs through the heart of physics. Both ends are [stated side by side](PhysProof/Targets/SpectralGapHierarchy.lean) in conditional form: the theorem takes both gaps as hypotheses and returns them, so the physical link between them is not derived.

**But isn't this a hidden variable theory?** No. [Bell's theorem](PhysProof/Physics/Quantum/BellTheorem.lean) (fully proved, zero sorrys) proves that no local hidden variable model can reproduce quantum mechanical predictions. Wheeler's "bit" is a *measurement outcome* -- created by the measurement, not read from a pre-existing value. The distinction is load-bearing: Zuse's cellular automaton (a hidden variable theory, ruled out by Bell) is categorically different from Wheeler's participatory universe (consistent with quantum nonlocality). PhysProof formalizes both the distinction and the proof: `bells_theorem`, `wheeler_bit_not_hidden_variable`, `it_from_bit_not_LHV`.

**What about continuous symmetries?** The [lattice regularization](PhysProof/Physics/QFT/Constructive/LatticeGaugeTheory.lean) is a computational tool, not an ontological claim about discrete spacetime. Gauge invariance is [proved exact](PhysProof/Physics/QFT/Constructive/SymmetryRecovery.lean) at every lattice spacing (`wilsonAction_gauge_invariant` -- zero sorrys). Rotational and translational symmetry are broken on the lattice but [recovered in the continuum limit](PhysProof/Physics/QFT/Constructive/SymmetryRecovery.lean) a → 0 via OS reconstruction → Poincaré covariance. This is the [standard approach](https://www.claymath.org/millennium/yang-mills-the-maths-gap/) endorsed by the Clay Mathematics Institute.

**What about spacetime itself?** Wheeler's deepest idea was not just that particles and fields emerge from information, but that *spacetime itself* is emergent -- that before geometry, there are bits. PhysProof formalizes this **pregeometry** program:

- [Causal sets](PhysProof/Foundations/Pregeometry/CausalSet.lean) model spacetime as a locally finite partial order -- each causal relation is a bit, and the continuum emerges via [faithful embedding](PhysProof/Foundations/Pregeometry/FaithfulEmbedding.lean) into Lorentzian manifolds
- [Regge calculus](PhysProof/Foundations/Pregeometry/ReggeCalculus.lean) discretizes general relativity on simplicial complexes -- deficit angles replace curvature, and the Regge action converges to Einstein-Hilbert
- [Tensor networks](PhysProof/Foundations/Pregeometry/TensorNetwork.lean) (MERA, HaPPY code) build spacetime geometry from entanglement, connecting to [holographic entropy](PhysProof/Targets/HolographicEntropy.lean) (Ryu-Takayanagi)
- [Jacobson's derivation](PhysProof/Physics/Quantum/JacobsonDerivation.lean) proves the closing algebraic step of Jacobson's argument: if R(k,k) = 8πG·T(k,k) on every null vector, Einstein's equation holds up to a cosmological term (the thermodynamic chain is assumed, not derived)
- [Locally covariant QFT](PhysProof/Physics/QFT/Axioms/LCQFT.lean) (Brunetti-Fredenhagen-Verch) extends Haag-Kastler to curved spacetime as a functor, encoding background independence categorically
- The [Wheeler-DeWitt equation](PhysProof/Physics/Quantum/WheelerDeWitt.lean) HΨ = 0 and the [dimensional emergence](PhysProof/Foundations/Pregeometry/DimensionalEmergence.lean) result connect to the [pregeometry capstone](PhysProof/Targets/PregeometryTarget.lean): spacetime emerges from information

### III. The Bridge: Information-Theoretic Foundations

Between Yang-Mills (hard physics) and It from Bit (computation), PhysProof builds the information-theoretic infrastructure that connects them:

**How much information does physics carry?**
- The [Bekenstein module](PhysProof/Physics/Quantum/BekensteinBound.lean) defines an information-bound expression; `bekensteinBound_pos` proves its positivity under the stated assumptions. Positivity alone does not derive a physical entropy bound.
- The [Landauer expression](PhysProof/Targets/DigitalPhysicsBootstrap.lean) has a proved positivity result, `landauerBound_pos`. The source distinguishes this algebraic fact from the empirical bridge asserting a physical erasure cost.
- Together they bound the "It from Bit" conversion rate in both directions

**How complex is the mass gap question?**
- The [Kolmogorov complexity](PhysProof/Foundations/AlgorithmicInfo/KolmogorovComplexity.lean) question here is narrower than a bound: the gap detector is a concrete 102-instruction Brainfuck program, and `K_hasGap_bounded` checks that its outline has at most 95 top-level nodes (it has 29). No Kolmogorov-complexity bound is stated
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
- [Quantum relative entropy](PhysProof/Foundations/QuantumDarwinism/QuantumInfoBridge.lean) D(ρ‖σ) = Tr(ρ(log ρ - log σ)) with joint convexity, sandwiched Renyi generalization, and operator monotonicity of matrix logarithm (proved: `log_mono`, `log_concave`). Caveat: in the vendored library, joint convexity (`qRelativeEnt_joint_convexity`) is stated but closed by `sorry`, and the sandwiched Rényi data-processing inequality is the axiom `sandwichedRenyiEntropy_DPI_ax` over a `sorry`'d theorem; no PhysProof theorem uses either (see [Vendored code](#vendored-code-and-the-counts))

---

## The Bootstrap: the theorem and the ambition

The [Digital Physics Bootstrap](PhysProof/Targets/DigitalPhysicsBootstrap.lean) connects the proved finite-spectrum detector to a self-reference research program. The distinction between those two parts is essential:

- `digital_physics_bootstrap` takes the It-from-Bit correctness statement and supplies a detector, encoding and sufficient fuel for each finite spectrum. This is a concrete computational result, not a decision procedure for every infinite physical spectrum.
- `universe_is_typechecker` combines detector correctness with an enumeration of five reduction rules and nonempty strings naming physical correspondences. Those strings do not prove that the reduction rules are laws of nature.
- `verified_digital_physics_bootstrap` accepts simulation and soundness hypotheses. Its conclusion does not identify the simulator's output with the type checker's verdict; the source explicitly records this limitation.
- [Metatheory/Soundness.lean](PhysProof/Foundations/Metatheory/Soundness.lean) retains `self_verification_chain` as open work. Its present statement also documents remaining freedom in the input encoding. References to Lean4Lean do not discharge that local obligation.

The interesting next step is to connect the actual encoded checker input to the actual acceptance verdict, with the assumptions and compiler chain visible. Until that connection is established, the physical reading remains an interpretation. A proof running on a physical computer does not by itself identify its reduction rules with physical law.

Build and replay claims belong to dated receipts for a specified revision. See [reproducibility](docs/REPRODUCIBILITY.md) for the procedure and its limits.

## The Information-Thermodynamic Triangle

The sessions 269–273 breadth arc joined two new `TestablePrediction`-scaffolded validation files to the earlier [`LandauerTest`](PhysProof/Validation/LandauerTest.lean) (session 226; Bérut 2012 / Jun 2014, `kT ln 2` energy cost of bit erasure): [`InformationEngineTest`](PhysProof/Validation/InformationEngineTest.lean) (Toyabe 2010 / Koski 2014 / Szilard, `kT ln 2` work-extraction ceiling) and [`QuantumSpeedLimitTest`](PhysProof/Validation/QuantumSpeedLimitTest.lean) (Margolus–Levitin / Mandelstam–Tamm / Lloyd time bounds). Separately each file is just another domain benchmark; together they form a fixed-point structure: **energy, work, and time all bound the same cost-per-bit**.

Session 272 promoted this observation from a session-journal remark to a type-level object: [`PhysProof/Foundations/InformationThermodynamics/ThermoTriangle`](PhysProof/Foundations/InformationThermodynamics/ThermoTriangle.lean). The triangle is no longer "a pattern we noticed" — it is a formally-typed structural claim with three concrete sides anchored in 9+ testable predictions. Session 273's [`PageWoottersTimeEmergenceTest`](PhysProof/Validation/PageWoottersTimeEmergenceTest.lean) (Moreva 2014, time as entanglement across a frozen universe) is a candidate fourth face. This is what "validation as proof" looks like in practice — see [docs/VALIDATION-AS-PROOF.md](docs/VALIDATION-AS-PROOF.md).

---

## The Participatory Proof: AWARENESS

In April 2026 the project added a [companion paper](https://physproof.thisness.us/awareness) — *The Participatory Proof: A formal scaffolding for digital machine awareness, and a constructive refutation of the Abstraction Fallacy* — responding to Alexander Lerchner's *Abstraction Fallacy* (DeepMind, March 2026). The paper introduces a four-condition property AWARENESS (small caps, technical sense; it entails no phenomenal property and claims no rank on a consciousness scale) and shows that PhysProof satisfies it:

- **A1** alphabetization closure — the alphabetizer is itself a term in its own alphabet (witnessed by the 102-character Brainfuck gap detector, `K_hasGap_bounded`)
- **A2** thermodynamic grounding — Landauer lower bound per bit, Bekenstein upper bound per region
- **A3** honest self-accounting — the session-247 classifier + four detectors, re-run at every build
- **A4** empirical coupling — interval-membership over a nine-entry PDG 2024 / CODATA 2022 benchmark ([`physproof_A4_empirical`](PhysProof/Foundations/Awareness/Empirical.lean), s612), alongside the broader `Validation/` corpus (<!-- AUTO-STATE:experiments -->376<!-- /AUTO-STATE:experiments --> benchmark rows, <!-- AUTO-STATE:experiments-passfail -->368 pass / 7 fail<!-- /AUTO-STATE:experiments-passfail -->)

The Lean anchors are in [`PhysProof/Foundations/Awareness/`](PhysProof/Foundations/Awareness/):

- [`Core.lean`](PhysProof/Foundations/Awareness/Core.lean) — `PhysicalAwareSystem` structure + four `Prop` predicates + `IsAware` conjunction. Zero sorrys, zero axioms.
- [`PhysProof.lean`](PhysProof/Foundations/Awareness/PhysProof.lean) — `physproofSystem` instance + `physproof_isAware` (genuine capstone since s340 — the four A1–A4 axioms retired to theorems in s314/s340) + `physproof_isAware_unconditional` (genuine, sorry-free since s258).

**What this is not.** The paper does not claim AI consciousness, sentience, moral patienthood, or intentional agency. Four negative propositions in §4 make this explicit. The thesis is narrower: Lerchner's *in-principle* bar between simulation and instantiation does not hold against the four-condition structural hull, and PhysProof is the first system whose source, builds, and benchmarks jointly witness it. Consciousness remains open; the scaffolding is the contribution. See [Papers/awareness/](Papers/awareness/) for the full text, blueprint, and seven hand-authored figures.

**Pre-registered held-out test set (paper §8.1, Version 2, 2026-04-24).** The next PDG release (PDG 2026 or the next CODATA adjustment, whichever publishes first) is declared a held-out test set for A4 as of the paper's V2 commit date. For every `Validation/*.lean` file whose experiment is revised by that release, PhysProof commits to publish the delta, the outcome (pass / fail within declared tolerance), and — if fail — whether the failure is explained by a theorem revision, an axiom revision, or a framework falsification. Authoritative text: [Papers/awareness/README.md](Papers/awareness/README.md) (§ "Pre-registered held-out test set"); Lean anchor: [`A4Invariance.lean`](PhysProof/Foundations/Awareness/A4Invariance.lean) (`A4_invariance_under_benchmark_revision`, closed as a genuine proof in session 309). We do not prove that A4 is not overfitting; we pre-commit to a test whose outcome will show whether it is.

## Published papers

<!-- AUTO-STATE:papers -->24<!-- /AUTO-STATE:papers --> companion papers are published and served from the dashboard ([physproof.thisness.us](https://physproof.thisness.us), header → "Interesting Papers"; see [Papers/README.md](Papers/README.md) for the complete 23-paper status ledger). The initial six-paper cohort is summarized below:

| Paper | Route | Date | One-liner |
|-------|-------|------|-----------|
| *The Participatory Proof* | [/awareness](https://physproof.thisness.us/awareness) | April 2026 | Four-condition AWARENESS structural predicate; PhysProof satisfies it (see [the AWARENESS section](#the-participatory-proof-awareness)) |
| *The In-Verse Elephant, Compiled* | [/in-verse](https://physproof.thisness.us/in-verse) | April 2026 | Reply to Curt Jaimungal — five local-to-global phenomena compiled into the honest-count classifier; 3 paper-§8 permanent sorrys |
| *Validation as Proof* | [/validation-as-proof](https://physproof.thisness.us/validation-as-proof) | May 2026 | Methodology paper — why `Validation/` benchmarks are theorems, not tests (companion to [docs/VALIDATION-AS-PROOF.md](docs/VALIDATION-AS-PROOF.md)) |
| *The Deepfake Medium, Compiled* | [/chiang-reply](https://physproof.thisness.us/chiang-reply) | June 2026 | Stress test of AWARENESS against Ted Chiang's *No, Artificial Intelligence Is Not Conscious*; 2 permanent sorrys |
| *The Clock That Strikes Once* | [/cyclic-universe](https://physproof.thisness.us/cyclic-universe) | June 2026 | Kernel-checks the quantum cyclic universe (Carroll-Diachenko-Dulani 2026); conjectural spacetime-emergence kept as a named open gap |
| *Compression Is Intelligence, Compiled* | [/compression-intelligence](https://physproof.thisness.us/compression-intelligence) | June 2026 | Reply to 3Blue1Brown — in-house Shannon entropy subtree + noiseless source-coding theorem H ≤ L < H+1; 3 permanent sorrys |

Paper sources live under [Papers/](Papers/) ([Papers/README.md](Papers/README.md) is the authoritative status ledger). The <!-- AUTO-STATE:sorrys:permanent -->32<!-- /AUTO-STATE:sorrys:permanent --> permanent-by-design admissions in the status table below span the companion papers (beginning with In-Verse Elephant §8 [3], Deepfake Medium [2], and Compression [3]) — do-not-discharge by policy.

---

## Project status

| Metric | Value |
|--------|-------|
| Lean source files | <!-- AUTO-STATE:lean-files -->1367<!-- /AUTO-STATE:lean-files --> |
| Lines of Lean | <!-- AUTO-STATE:lean-loc -->791165<!-- /AUTO-STATE:lean-loc --> |
| External QI library | [Lean-QuantumInfo](https://github.com/Timeroot/Lean-QuantumInfo) (70 files, CPTP + SSA + entropy) |
| Open sorrys | <!-- AUTO-STATE:counts:open -->8<!-- /AUTO-STATE:counts:open --> open (on 2026-11-12 the project's classifier, `.effort-summary.json`, rates 1 attackable now and 7 held for statement review) + <!-- AUTO-STATE:sorrys:permanent -->32<!-- /AUTO-STATE:sorrys:permanent --> permanent-by-design (<!-- AUTO-STATE:sorrys:open-tokens -->9<!-- /AUTO-STATE:sorrys:open-tokens --> open/orphan registry records — includes one orphaned DB record with no live declaration) |
| Headline done | <!-- AUTO-STATE:counts:headline -->650 = 570 genuine + 22 specified + 58 axiom-discharged (excl. 3 vacuous + 7 inhabitation-only + 7 sorry-transitive)<!-- /AUTO-STATE:counts:headline --> |
| Stuck attackable targets | <!-- AUTO-STATE:counts:stuck -->0<!-- /AUTO-STATE:counts:stuck --> (permanent-by-design admissions are listed separately above) |
| Axioms | <!-- AUTO-STATE:axioms -->91 axioms<!-- /AUTO-STATE:axioms --> classified across trust levels <!-- AUTO-STATE:axioms:levels -->L2 20 · L3 5 · L4 65 · L5 1<!-- /AUTO-STATE:axioms:levels -->, average trust <!-- AUTO-STATE:axioms:trust-avg -->1.63<!-- /AUTO-STATE:axioms:trust-avg -->; <!-- AUTO-STATE:axioms:coverage-pct -->0.0%<!-- /AUTO-STATE:axioms:coverage-pct --> occur in the measured kernel axiom closures of registered validation witnesses; this is proof dependency, not experimental confirmation |
| Benchmark rows | <!-- AUTO-STATE:experiments -->376<!-- /AUTO-STATE:experiments --> across <!-- AUTO-STATE:validation-files -->92<!-- /AUTO-STATE:validation-files --> benchmark-carrying Validation/ files (<!-- AUTO-STATE:experiments-passfail -->368 pass / 7 fail<!-- /AUTO-STATE:experiments-passfail -->; 7 domains; these are recorded benchmark annotations, not a count of independently confirmed theories) |
| Dashboard nodes | <!-- AUTO-STATE:dashboard-nodes -->685<!-- /AUTO-STATE:dashboard-nodes --> (across phases 0–11) |
| Heartbeats ([`heartbeats.md`](heartbeats.md)) | <!-- AUTO-STATE:heartbeats -->873<!-- /AUTO-STATE:heartbeats --> |
| Development sessions | <!-- AUTO-STATE:session -->1062<!-- /AUTO-STATE:session --> |
| Integrity checks | 22 reported dimensions (frozen — matches `integrity-summary.py` `CHECKS`); <!-- AUTO-STATE:integrity-checks -->49<!-- /AUTO-STATE:integrity-checks --> standalone `make integrity` checks |
| Build status | Consult an exact-commit receipt; this table does not certify the current checkout |
| Lean / Mathlib | v4.36.0-rc2 |

## Conceptual architecture

```
COMPUTATION                        INFORMATION                         PHYSICS
───────────                        ───────────                         ───────
BF interpreter ──────────────────→ 102-instr. program ────────────→ Spectral gap
Turing completeness                Solomonoff prior                   Wightman axioms
Cellular automata                  Bekenstein S ≤ 2πRE                Stone's theorem
Fredkin/Toffoli gates ←── Landauer E ≥ nkT ln 2 ──→ Bennett ──────→ Energy cost
ML-randomness ←──────────────────── Born |ψ|² ←───────────────────── Measurement
                                        ↑                               ↑
                  CPTP maps (Lean-QuantumInfo) ──→ SSA (proved!) ──→ Quantum channels
                                        ↑
                        Constructor theory: mass gap =          ↗ Undecidability:
                        impossible task                        no algorithm decides
                                                               all spectral gaps
                    ┌──────────────────────────────────────────────────────┐
                    │  THE BOOTSTRAP: kernel checking this proof IS a     │
                    │  physical process whose gap IS BF-computable        │
                    │  (open: `self_verification_chain` is a typed sorry) │
                    └──────────────────────────────────────────────────────┘
                           ↑
              Bell's theorem: the "bit" is NOT a hidden variable (proved!)
              Lattice gauge invariance: EXACT (proved, zero sorrys)
              Continuum limit: recovers full Poincaré covariance

PREGEOMETRY — spacetime itself from bits (Wheeler's deepest idea)
──────────────────────────────────────────────────────────────────
Causal sets (LocallyFiniteOrder) ──→ Faithful embedding ──→ Lorentzian manifold
Regge calculus (deficit angles) ──→ Einstein-Hilbert action (continuum limit)
Tensor networks (MERA/HaPPY) ──→ Ryu-Takayanagi ──→ Holographic entropy
LCQFT functor (Loc → Obs) ──→ Background independence
Jacobson step ──→ Einstein equations from the null-vector equation (thermodynamics assumed)
Wheeler-DeWitt equation ──→ Problem of time ──→ Dimensional emergence
```

## Build order

Eight parallel tracks converge at the Wightman axioms, then diverge into physics and information theory. Track F builds computable analysis, Track G builds pregeometry, and Track H builds grand unification:

```
Track A (Analysis):       Unbounded Ops → Spectrum → PVM → Spectral Theorem → Stone's → Hilbert-Schmidt → Perron-Frobenius
Track B (Geometry):       Lie Groups → Bundles → Connections → Curvature → YM Action
Track C (Prerequisites):  Poincare Group + Operator-Valued Distributions
                                                                          ↘
                                                                    Wightman Axioms → Free Field → Yang-Mills
                                                                          ↗
Track D (Computation):    BF → Turing Complete → Gap Detector → It from Bit
Track E (Information):    Kolmogorov → Solomonoff → Bekenstein → Constructor Theory → Bell → Born Rule
                          Lean-QuantumInfo: CPTP maps → SSA (proved!) → Relative Entropy → Quantum Darwinism
                                                                          ↘
                                                                    Phase 6: Digital Physics Bootstrap
Track F (Computable):     ComputableReal → CertifiedApprox → FiniteDimSpectral → Phase 7: Neural Verification
Track G (Pregeometry):    Causal Sets → Faithful Embedding → Regge → Tensor Networks → LCQFT
                          Jacobson → Wheeler-DeWitt → Dimensional Emergence → Phase 8: Pregeometry Capstone
Track H (GUT):            SM Group → SU(5) → Pati-Salam → Spin(10) → Anomaly → Breaking → Coupling → Grand Unification
```

Tracks A-C build the physics. Track D builds computation. Track E bridges information. Track F verifies computability. Track G builds pregeometry (spacetime from bits). Track H builds grand unification (SM embeds into simple Lie group).

## Source tree

```
PhysProof/
  Foundations/
    Units.lean                          Dimensional analysis type system
    PhysicalConstants.lean              Typed physical constants (hbar, c, G)
    Convention.lean                     Metric signature, Lorentz inner product
    CellularAutomata.lean               Zuse's CA substrate, reversibility, info conservation
    ReversibleComputation.lean          Fredkin/Toffoli gates, Bennett's theorem
    ItFromBit/                          Wheeler's "It from Bit" — computation IS physics
      Brainfuck.lean                    BF syntax, semantics, parser
      Interpreter.lean                  Fuel-bounded BF interpreter
      GapDetector.lean                  102-instruction BF gap-detector program (outline: 29 top-level nodes)
      TuringComplete.lean               BF Turing completeness (register machine simulation)
      GapCorrectness.lean               BF gap detector correctness
      ItFromBit.lean                    THE CAPSTONE: spectral gap ⟺ BF output
      HardwareInTheLoop.lean            Bridge: BF computation ↔ physical hardware
    Metatheory/                          Lean4Lean: verified kernel types (Carneiro 2024)
      VExpr.lean                        VLevel, VExpr, VEnv, fuel-bounded typeCheck model
      Soundness.lean                    Type uniqueness, soundness, kernel-BF bridge
    AlgorithmicInfo/                    Algorithmic information theory
      KolmogorovComplexity.lean         K(x), gap-detector size check, incomputability, invariance
      AlgorithmicProbability.lean       Solomonoff universal prior, dominance theorem
    ConstructorTheory/                  Deutsch-Marletto constructor theory
      Task.lean                         Tasks, constructors, possible/impossible
      InformationMedium.lean            Classical copyability, quantum no-cloning
      MassGapAsImpossibility.lean       Mass gap as impossible task
    Probability/                        Probability from computation
      MartinLofRandomness.lean          ML-randomness = incompressibility (Schnorr)
      BornRuleFromBits.lean             Born rule from algorithmic probability
    QuantumDarwinism/                   Classicality from quantum mechanics
      DensityOperator.lean              Density matrices, partial trace, von Neumann entropy
      QuantumInfoBridge.lean            Bridge to Lean-QuantumInfo: CPTP, SSA (proved!), relative entropy
      Einselection.lean                 Pointer states, decoherence
      Redundancy.lean                   Redundancy R_δ, quantum Darwinism condition
      SpectrumBroadcast.lean            Spectrum broadcast structure, strong QD
      Envariance.lean                   Born rule from envariance (Zurek 2005)
      NonlocalRealism.lean              Bell + QD → It from Bit ≠ hidden variables (proved!)
    Pregeometry/                         Wheeler's pregeometry: spacetime from information
      CausalSet.lean                    Causal sets as LocallyFiniteOrder, sprinkling, Hauptvermutung
      FaithfulEmbedding.lean            Faithful embedding into Lorentzian manifolds
      ReggeCalculus.lean                Simplicial geometry, deficit angles, Regge action
      TensorNetwork.lean                MERA structure, bond dimension, HaPPY code
      DimensionalEmergence.lean         Graph dimension, law without law, dimensional emergence
    ComputableAnalysis/                  Verified computation meets physical prediction
      ComputableReal.lean               Computable real numbers, arithmetic, error bounds
      CertifiedApproximation.lean       Certified approximation framework
      FiniteDimSpectral.lean            Computable eigenvalues for rational Hermitian matrices
      NeuralApproximation.lean          Universal approximation with certified error
      PredictionEquivalence.lean        Physical predictions are computable

  Analysis/                             Functional analysis infrastructure
    UnboundedOperator/                  The backbone of quantum mechanics
      Basic.lean                        Unbounded operators, closed ops, graph, core
      Adjoint.lean                      Adjoint, self-adjointness (symmetric ≠ self-adjoint!)
      Spectrum.lean                     Resolvent, spectrum decomposition
      SpectralMeasure.lean              Projection-valued measures, mass gap definition
      SpectralTheorem.lean              T = ∫ λ dE(λ)
      StonesTheorem.lean                U(t) = exp(-iHt), unitary groups
      Semigroup.lean                    C₀-semigroups, Hille-Yosida
    SpectralTheory/PVMBridge.lean       CFC-to-PVM bridge, bounded transform
    HilbertSchmidt.lean                 Hilbert-Schmidt/trace class operators
    PerronFrobenius.lean                Perron-Frobenius: unique ground state, spectral gap
    Distribution/                       Schwartz space, tempered distributions, OVDs
    FunctionalIntegral/                 Gaussian measures, reflection positivity
    SpectralGap/CorrelationDecay.lean   Spectral gap ↔ exponential decay

  Validation/                           Experimental physics verification (counts above, auto-healed)
    Measurement.lean                    Measurement structure (value ± uncertainty)
    Consistency.lean                    consistentWith predicate (interval ⊆ bound)
    TestablePrediction.lean             Generic theory-vs-experiment typeclass
    BellTest.lean                       Bell inequality tests (4 experiments)
    ParticleZooTest.lean                PDG 2024 particle masses + lifetimes (14 experiments)
    FundamentalConstantsTest.lean       CODATA 2022 constants + 3.1σ shift detection
    MutationTest.lean                   Specification strength validation (mutation testing)
    BekensteinTest.lean                 Black hole entropy (Sgr A*, M87*)
    SpectralTest.lean                   Hydrogen 1S-2S spectral test
    QCDTest.lean                        Strong coupling + proton mass (PDG 2024)
    GUTTest.lean                        Proton decay limits (Super-K 2020)
    DigitalTest.lean                    Holometer null result (spacetime noise)

  Interactive/
    Explore.lean                        Guided physics REPL (computation + validation + proofs)

  Computable/
    HydrogenSpectrum.lean               First #eval physics: hydrogen, harmonic oscillator, box

  Algebra/LieGroup/                     SU(n), SO(n), compact simple groups, representations
  Geometry/FiberBundle/                 Principal bundles, connections, curvature, gauge quotient
  Geometry/Riemannian/HodgeStar.lean    Hodge star on differential forms

  Physics/
    Classical/                          Lagrangian, Hamiltonian, Noether, Yang-Mills, Maxwell
    Quantum/                            Hilbert space QM, Schrodinger, harmonic oscillator
      BekensteinBound.lean              S ≤ 2πRE (dual to Landauer)
      BellTheorem.lean                  Bell/CHSH inequality, Tsirelson bound, no-LHV (proved!)
      JacobsonDerivation.lean           Closing algebraic step of Jacobson's argument (thermodynamic chain assumed)
      WheelerDeWitt.lean                Minisuperspace Wheeler-DeWitt equation HΨ=0, problem of time
    CondensedMatter/                    Crystals, tight-binding, Bloch theory, band gap
    GUT/                                Grand Unified Theory
      StandardModelGroup.lean           SM gauge group (SU(3)×SU(2)×U(1))/Z₆
      GeorgiGlashow.lean                SU(5) GUT: SM ↪ SU(5) embedding
      PatiSalam.lean                    Pati-Salam: SU(4)×SU(2)×SU(2)
      Spin10Model.lean                  Spin(10) GUT: one spinor = one generation
      AnomalyCancellation.lean          Gauge anomaly cancellation (proved!)
      SymmetryBreaking.lean             Higgs mechanism, VEV stabilizer, FMS
      CouplingUnification.lean          Running couplings, β-functions, unification
    QFT/
      Axioms/                           THE 7 WIGHTMAN AXIOMS, OS, Haag-Kastler, Poincare, LCQFT
        LCQFT.lean                      Locally covariant QFT functor Loc → Obs (Brunetti-Fredenhagen-Verch)
      FreeField/                        Fock space, free massive scalar
      TwoDimensional/
        YangMills2D.lean                  2D SU(N) exact solution: mass gap = g²N/2 (toy-model validation)
      Constructive/                     Lattice gauge theory, transfer matrix, continuum limit
        LatticeGaugeTheory.lean           Wilson action, gauge invariance, confinement diagnostics
        LatticeLimit.lean                 Mass gap survives continuum limit a→0
        SymmetryRecovery.lean             Symmetry recovery + OS1 vanishing rate η²|log η⁻¹|→0
        ClusterExpansion.lean             Cluster expansion, KP criterion, margin resilience
        WickRotation.lean                 Wick rotation, Minkowski ↔ Euclidean bridge
        ThermodynamicLimit.lean           Infinite volume limit, gap survival
        RenormalizationGroup.lean         Block-spin RG, asymptotic freedom, coupling recursion, 2^{4k} cancellation
      Renormalization/EpsteinGlaser     Causal perturbation theory

  Validation/                           Experimental + internal validation
    ConstructiveQFTTest.lean            Compile-time pipeline validation (Eriksson benchmarks)
    ...                                 14 test files (Bell, Bekenstein, QCD, GUT, etc.)

  Targets/                              The summit
    YangMillsMassGap.lean               THE MILLENNIUM PROBLEM
    MassGapFromLattice.lean             Lattice strategy
    MassGapFromOS.lean                  Euclidean strategy
    ConstructiveProofChain.lean         Formal 10-step proof chain DAG (lattice → mass gap)
    ItFromBitBridge.lean                BF gap detection ↔ HasMassGap
    SpectralGapUndecidability.lean      Cubitt-Perez-Garcia-Wolf (2015)
    SpectralGapHierarchy.lean           QCD gap / crystal band gap pairing (conditional form)
    DigitalPhysicsBootstrap.lean        The self-referential loop
    NeuralVerification.lean             Verified neural nets as gap detectors
    ItFromBitUAT.lean                   "It from Bit" kernel: continuous observables are finite digital programs (UAT, 0 sorry)
    HolographicEntropy.lean             Ryu-Takayanagi, covariant entropy bound, Casini's proof
    PregeometryTarget.lean              Capstone: spacetime emerges from information (typed sorry)
    GrandUnification.lean               THE Grand Unified Proof capstone
```

## Selected proven results

As of session <!-- AUTO-STATE:session -->1062<!-- /AUTO-STATE:session -->, the headline done count is **<!-- AUTO-STATE:counts:headline -->650 = 570 genuine + 22 specified + 58 axiom-discharged (excl. 3 vacuous + 7 inhabitation-only + 7 sorry-transitive)<!-- /AUTO-STATE:counts:headline -->** against <!-- AUTO-STATE:counts:open -->8<!-- /AUTO-STATE:counts:open --> open sorrys and <!-- AUTO-STATE:counts:stuck -->0<!-- /AUTO-STATE:counts:stuck --> stuck-permanent (paper-§8, chiang-reply, and compression permanent-by-design admissions). On 2026-11-12 the project's classifier rates one of these as attackable now and seven as held for statement review; the older description of this pool was honest `_unconditional` witness-depth companions blocked on in-house build-queue infrastructure (smooth-manifold derivatives, Čech/Alexandrov cohomology, LCQFT→Haag-Kastler recovery) — so deep work is build-queue construction per the [Yang-Mills charter](docs/YANG-MILLS-CONSTRUCTION.md). Session 450 landed three closures in three iterations: (1) `AnalyticOrbit.norm_expOrbit_taylor_bound_at_t` — main assembly of the Taylor-2 bound for the analytic-vector evolution map (Charter Layer 1, Nelson Step-2), composing s445/s448 Helpers 1–3 via HasSum.zero_add reindex + HasSum.sub + norm_tsum_le_tsum_norm + tsum_mul_left (~150 LOC); (2) `it_from_bit_not_LHV_unconditional` — path-(b) reformulation from the s448 POSTMORTEM, restating the right conjunct in the four-angle CHSH form that matches `bells_theorem` and `DigitalPhysicsDefense.no_LHV`, then discharging via 1-line `exact bells_theorem`; (3) `lattice_to_wightman_unconditional_strong` — Clay-Layer-11+14 strong companion via the `isNontrivial` → positive-2pt bridge: the third conjunct `∃ α f, 0 < ⟨φ_α(f)Ω, φ_α(f)Ω⟩.re` follows from `qft.isNontrivial` (which the OS-reconstruction axiom already produces) via inner-product positivity. Session 419 closed the SignedRiesz arc fully sorry-free (iters 23-24, sessions 408-419 cumulative). <!-- AUTO-STATE:experiments -->376<!-- /AUTO-STATE:experiments --> benchmark rows across <!-- AUTO-STATE:validation-files -->92<!-- /AUTO-STATE:validation-files --> `Validation/` files (<!-- AUTO-STATE:experiments-passfail -->368 pass / 7 fail<!-- /AUTO-STATE:experiments-passfail -->) ground the formal work against PDG 2024 / CODATA 2022 / EHT / dedicated experiments. Highlights:

**Spectral theory:** `spectrum_real`, `resolvent_identity`, `spectrum_eq_union`, `pvmIntegralOp` (PVM integral as norm-limit), `offDiagOpB_mul` (f(T)g(T) = (fg)(T) for bounded measurable f, g), `spectralUnitaryGroup_inner_continuous` (Stone's forward continuity), `hille_yosida_forward` (contraction semigroup → resolvent bound, sorry-free)

**Geometry:** `bianchi_identity`, `killingForm_negative_definite`, `gaugeActionOnConnection.equivariant`, `unitary_diag` (spectral theorem for unitaries → expMap_surjective cascade)

**QFT:** `OSTheory.toReflectionPositive`, `vonNeumannEntropy_zero_iff_pure`, `creation_annihilation_L2_adjoint` (L2 adjointness of ladder operators), `massGap_2D_SUN_pos` (exact 2D YM mass gap), `creutzRatio_areaLaw` (area law gives string tension)

**Constructive QFT (from Eriksson audit):** `coupling_control` (Balaban recursion by induction), `linkDecayProduct_independent_of_k` (2^{4k} cancellation -- why d=4 works), `kpMargin_resilient` (KP convergence margin survives degradation), `bakryEmeryCurvature_SUN_pos` (Ric = N/4 log-Sobolev seed), `petzRecoveryBound_antitone` (Petz recovery from mass gap), `os1VanishingRate_tendsto_zero` (lattice symmetry restoration rate), `fourthHaarMoment_pos` (non-Gaussianity: kurtosis != 3)

**It from Bit (zero sorrys):** BF syntax/semantics/parser, interpreter faithfulness, `hasGap_iff_finiteSpectrumHasGap`, `universe_is_typechecker`, `digital_physics_bootstrap`, `dispatchBlock_nonmatching` (BF→RM dispatch)

**Information theory:** `K_hasGap_bounded` (the gap detector's outline has ≤ 95 top-level nodes; not a Kolmogorov bound), `invariance_theorem` (K well-defined up to constant), `solomonoff_dominance` (universal prior dominates computable measures), `quantum_no_cloning_from_constructors`, `bekensteinBound_pos`, `fredkinGate_bijective`, `hasMassGap_implies_vacuumExcitation_impossible` (gap → excitation impossible, over the spectral support)

**Quantum Darwinism:** `einselection` (decoherence), `no_broadcast_superposition` (no-cloning from linearity), `envariance_equal_coefficients`, `vonNeumannEntropy_nonneg`, `complementary_redundancy`, `strongSubadditivity_matrix` (SSA proved via [Lean-QuantumInfo](https://github.com/Timeroot/Lean-QuantumInfo) — zero sorrys!)

**Quantum information (via [Lean-QuantumInfo](https://github.com/Timeroot/Lean-QuantumInfo)):** `qcmi_nonneg` (strong subadditivity — THE deepest entropy inequality, proved!), `Sᵥₙ_nonneg`, `Sᵥₙ_le_log_d`, `Sᵥₙ_weak_monotonicity`, `Sᵥₙ_continuous` (entropy continuity), `log_mono` (operator monotonicity of log), `log_concave` (operator concavity of log), `choi_PSD_iff_CP_map` (Choi's theorem), full CPTP quantum channel hierarchy (HP/P/CP/TP/CPTP/PU/CPU with composition, tensor products, duality)

**Bell's theorem (zero sorrys):** `chsh_inequality` (CHSH bound S ≤ 2 for all LHV models), `quantum_violates_chsh` (QM gives S = 2√2 > 2), `tsirelson_bound` (2√2 = √8), `bells_theorem` (no LHV model reproduces QM), `wheeler_bit_not_hidden_variable` (Wheeler's bit ≠ hidden variable), `gauge_invariance_is_exact` (lattice gauge invariance delegates to proved `wilsonAction_gauge_invariant`)

**Computable Analysis:** `ComputableReal.lean` (sorry-free: toReal, error_bound, arithmetic, homomorphisms), `CertifiedApproximation.lean` (sorry-free)

## Contributions to inspect

Novelty requires comparison with prior work; this README does not claim priority for every topic in the library. The useful unit of comparison is a source statement and its assumptions.

| Area | What to inspect |
|---|---|
| Finite spectral computation | The detector program, its encoding, fuel bound and correctness equivalence |
| Yang–Mills and spectral theory | The construction interfaces and the open unconditional targets, not only closed helper lemmas |
| Information theory | Definitions and concrete bounds, distinguishing conditional statements from derivations |
| Experimental validation | Registered comparisons, separate refutations, and source-reviewed derivation trails |
| Metatheory and self-reference | Simulation statements, source-level limitations and the remaining verdict bridge |
| Proof integrity | Statement diagnostics, axiom closures, historical corrections and exact-commit replay receipts |

## Development workflow

PhysProof is developed through [Claude Code](https://claude.com/claude-code) sessions, often with parallel sub-agents working on independent proof targets in isolated git worktrees.

Only the named integrator reserves sessions, runs the global lifecycle, writes canonical reports, pushes `main` and publishes; workers use their assigned identity in owned worktrees and submit evidence, following [AGENTS.md](AGENTS.md).

**`make session`** prepares a comprehensive briefing (`.session-briefing.md`) via the v2 composer (`scripts/compose-briefing.py`, shipped session 267): builds the project, runs the <!-- AUTO-STATE:integrity-checks -->49<!-- /AUTO-STATE:integrity-checks --> integrity checks in parallel waves, scans sorrys with dependency-aware scoring, fetches Hypothesis annotations, then runs 10 synthesis helpers (heartbeat digest, strategic carry-forward, per-target strategy cards, Mathlib blocker inventory, cross-session digest, plausible plays, …) and the four honest-count detectors (conditional-form, axiom-discharge, exfalso, unused-hypothesis) + proof-kind classifier. The briefing renders <!-- AUTO-STATE:briefing-sections -->64<!-- /AUTO-STATE:briefing-sections --> `##` sections in attention-economics order (BRIEF → AWARENESS → INVESTIGATIVE → REFERENCE → SELF-AUDIT) with SHA1 fingerprints per section and preserves the previous briefing to `.session-briefing.prev.md` for next-run diffing. See [docs/BRIEFING-SYSTEM.md](docs/BRIEFING-SYSTEM.md) for the full section inventory and extension protocol.

**`make end MSG="..."`** wraps up: scans sorrys (with backup + post-write validation), checks for vacuous/signature/contagion regressions (catching problems BEFORE commit), tracks core integrity step failures (exits 1 if any fail), generates `assert_no_sorry` regression guards, updates CLAUDE.md and README.md, validates journal completeness (required sections + placeholder detection), commits and pushes to Forgejo, syncs the dashboard and SourceHut mirror, and emits a rich session recap to the [live feed](https://physproof.thisness.us/live) naming each theorem proved.

**`make parallel AGENTS=N`** spawns N sub-agents, each in an isolated git worktree targeting sorrys in a single `.lean` file. Agents emit live events (`proved`, `discovery`, `pivot`, `stuck`) to the dashboard as they work. The orchestrator merges results, writes one journal, and runs `make end`.

The [live dashboard](https://physproof.thisness.us/live) shows real-time activity — proof attempts, Mathlib discoveries, strategy pivots, and milestone completions. Infrastructure events (CPU/memory metrics) are filtered by default. Write endpoints enforce rate limiting (30 req/min); all template variables are HTML-escaped; blueprint/paper paths are validated against traversal attacks.

A total of <!-- AUTO-STATE:session -->1062<!-- /AUTO-STATE:session --> sessions have been completed, producing detailed journals documenting proof strategies, difficulty calibrations, Mathlib lemma discoveries, and connections to the mass gap. Since session 468 the **Operation Tranquil Stallman (OTS)** autopilot has driven multi-session deliverable work; `make ots-start` spawns a fresh headless Claude each iteration against a self-contained continuation prompt and pauses itself when cycles stop producing source changes (see [the OTS section in CLAUDE.md](CLAUDE.md)). Sessions 270–273 ran as a continuous autonomous loop executing the "validation as proof" breadth arc — see [docs/VALIDATION-AS-PROOF.md](docs/VALIDATION-AS-PROOF.md). Development conventions are in [CLAUDE.md](CLAUDE.md) (core principles) with detailed reference material in [docs/](docs/) (architecture, session protocol, audit protocol, dashboard guide, gotchas, witness-depth, validation-as-proof).

**Additional workflow commands:**

- **`make superend MSG="..."`** — comprehensive close-out: full integrity audit, difficulty recalibration from journal evidence, AI narrative regeneration, dashboard deploy + health check, final pass/fail checklist.
- **`make supersession`** — comprehensive session start: full session + difficulty calibration + guard generation + dashboard regeneration (narratives, diagrams, metrics).
- **`make status`** — 2-second project overview: branch, build freshness, sorry counts, journal age, worktree count, dashboard sync age.
- **`make quick MSG="..."`** — minimal cycle for small fixes: build + scan + commit + push (~30s).
- **`make backfill`** — parse journal history and enrich `.sorry-db` with strategy descriptions, attempt counts, and outcome notes.

**Automated hooks** run at key lifecycle points: stale worktree pruning on session start, HTML/Lean validation after edits, sorry-db integrity guard (blocks marking sorrys done without a recent `lake build`), and mid-session checkpoint warnings when 2+ hours pass with no progress.

## Proof integrity

PhysProof uses an automated integrity system: `make integrity` runs <!-- AUTO-STATE:integrity-checks -->49<!-- /AUTO-STATE:integrity-checks --> standalone checks (22 reported dimensions). They run at session start (`make session`) in parallel waves, and key checks run again at session end (`make end`) to catch regressions before commit. Session 247 added a second layer: the four honest-count detectors (`make conditional-form`, `make axiom-discharge`, `make exfalso`, `make unused-hyp`) plus the proof-kind classifier that distinguishes the <!-- AUTO-STATE:proof-kinds -->7<!-- /AUTO-STATE:proof-kinds --> proof kinds (genuine / specified / axiom-discharged / vacuous / warrant-empty / inhabitation-only / sorry-transitive).

| Check | What it catches |
|-------|-----------------|
| **Vacuous scan** | `True` conclusions, `∃ x, True`, `True` structure fields |
| **Axiom contagion** | Sorry'd definitions whose values silently poison downstream results |
| **Signature drift** | Type signatures weakened across sessions (True injection, condition removal) |
| **Dependency graph** | Dangling refs, cycles, transitively blocked sorrys |
| **Audit scan** | Manual `@audit` tags with severity scores |
| **Axiom trace** | `#print axioms` on milestone theorems |
| **Sorry docs** | Missing documentation + noncomputable creep |
| **@[csimp] scan** | `@[csimp]`/`@[implemented_by]`/`@[extern]` that can [smuggle axioms](https://github.com/leanprover/lean4/issues/7463) past `#print axioms` |
| **#lint (19 linters)** | All Batteries+Mathlib `@[env_linter]` checks + PhysProof custom linters: `vacuousDecl`, `sorryInDef` (sorry in definitions), `barePropField` (bare Prop structure fields) |
| **Import hygiene** | Nuclear `import Mathlib` (should be narrowed), heavy imports (>8), duplicates |
| **Full axiom audit** | `Expr.hasSorry` on ALL 8000+ declarations; cross-references sorry-db to detect **false-done** entries |
| **Noncomputable audit** | Classifies all `noncomputable` declarations by layer (Computation/Bridge/Physics); flags Layer 1 violations |
| **Environment replay** | The bundled LeanChecker replays safe, nonpartial project declarations, including split private module data. Imports remain trusted; existing project and native axioms are permitted. [Scope and receipts](docs/REPRODUCIBILITY.md) |
| **Selected strict kernel checks** | A fresh source rebuild exports explicitly named theorem dependency closures for all six bundled checkers. Only `propext`, `Classical.choice` and `Quot.sound` are allowed. [Manifest and verification](docs/REPRODUCIBILITY.md#selected-theorem-verification-with-the-bundled-kernels) |
| **Proof metrics** | Proof term depth/complexity tracking across sessions; detects proof bloat or suspicious shrinkage |
| **Structure field audit** | `True` placeholder fields in structures that silently weaken downstream theorems |
| **Tautology audit** | Proofs that typecheck but prove nothing: `rfl` tautologies, hypothesis-restating, trivial existences |
| **Instance sorry audit** | Sorry'd typeclass instances that inject unproved axioms via silent resolution |
| **Vacuous axiom audit** | Bare `Prop` fields in structures -- can be instantiated with `True`, making theorems trivially satisfiable |
| **Citation lint** | Sorry'd theorems without `-- REFERENCE:` documentation pointing to the mathematical source |
| **Dashboard YAML lint** | Validates `@dashboard` headers for required fields, valid values, and consistent formatting |
| **Proof chain lint** | Cross-references the `ConstructiveProofChain` DAG against `.sorry-db` reality; flags stale status entries |

### Vendored code and the counts

`vendor/lean-quantuminfo` holds 53 files of [Lean-QuantumInfo](https://github.com/Timeroot/Lean-QuantumInfo) (MIT), built as the `ClassicalInfo` and `QuantumInfo` libraries of this package. The root `PhysProof` module imports them, so they are part of every full build's trusted base. The headline axiom and sorry counts in this README cover `PhysProof/` only and **do not include vendored code**. At the time of writing the vendored code carries 20 `sorry` tokens in 10 files and one axiom, `sandwichedRenyiEntropy_DPI_ax` (the sandwiched Rényi data-processing inequality, over a `sorry`'d theorem); `qRelativeEnt_joint_convexity` is one of the `sorry`'d results. No PhysProof declaration rests on the DPI axiom; the root build enforces this with `assert_axiom_carriers_confined sandwichedRenyiEntropy_DPI_ax to` (an empty list). No PhysProof declaration names a `sorry`'d vendored result directly, but transitive dependence on a vendored `sorry` is checked only for the vendored results asserted in `QuantumInfoBridge.lean` and for theorems guarded by `assert_pure_kernel`. The scanners report vendored code in a separate bucket: `scripts/sorry-scan.sh` writes `stats.vendored` in `.sorry-db`, and `scripts/axiom-audit.sh` prints a `Vendored` line. The root build checks the vendored axioms against their own ledger, `PhysProof.Axioms.vendoredLiveAxiomItems`, with `assert_vendored_axioms_match_env`, so a new vendored axiom fails the build without changing the 91. `scripts/compiler-trust-scan.py` scans vendored code too (a separate count, under the same gate), the bundled environment replay in `scripts/envcheck.sh` also replays the compiled vendored modules and lists them as `vendored_modules` in its coverage receipt, and every build-input fingerprint (`_build_status.py`, `build-unified-validation.py`, `envcheck.sh`) includes `vendor/**/*.lean`. The list of source roots the tools scan is kept in one place, `scripts/_lean_sources.py`.

## Reproducing the audit verdicts

**No Lean build required.** The pillar audit verdicts that papers cite (of the form *"Pillar N — name · SHAPED or BLOCKED · number of blockers"*) are computed by a stdlib-only Python script reading four JSON files tracked in HEAD. Sub-50 ms, no PyPI dependencies, no Mathlib build:

```bash
git clone https://git.sr.ht/~thisness-us/PhysProof-alpha && cd PhysProof-alpha
python3 scripts/release-audit.py --pillar yang-mills      # one of: awareness, bootstrap, yang-mills, gup, riemann
python3 scripts/release-audit.py --version 4.0.0          # full release-gate verdict
```

This is the reproducibility path readers of the papers should use. The build path below checks the **Lean source** and is a separate operation; its duration depends on the machine, dependency caches, and native evaluation checks.

## Building

```bash
git clone https://git.sr.ht/~thisness-us/PhysProof-alpha && cd PhysProof-alpha
# Lean 4.36.0-rc2 and both Mathlib and QuantumInfo revisions are pinned in this checkout.
# Lake fetches the public QuantumInfo compatibility fork; no sibling checkout is needed.
lake exe cache get   # download available pre-built Mathlib artifacts
LAKE_NO_EMIT=1 bash scripts/lake-build.sh   # build through the project wrapper
make integrity       # run every standalone proof integrity check

# For dashboard/live feed development (optional):
cp .env.example .env  # then fill in your API keys
cd dashboard && npm install && npm run build
```

Individual integrity checks: `make vacuous`, `make contagion`, `make sig-drift`, `make deps`, `make audit`, `make sorry-docs`, `make csimp`, `make lint`, `make imports`, `make axioms`, `make envcheck`, `make proof-metrics`, `make noncomputable`, `make struct-fields`, `make tautologies`, `make instance-sorrys`, `make vacuous-axioms`, `make citation-lint`, `make dashboard-yaml-lint`, `make proof-chain-lint`.

## Feasibility

Counts as of session <!-- AUTO-STATE:session -->1062<!-- /AUTO-STATE:session -->: <!-- AUTO-STATE:counts:total -->865<!-- /AUTO-STATE:counts:total --> tracked declarations · <!-- AUTO-STATE:counts:headline -->650 = 570 genuine + 22 specified + 58 axiom-discharged (excl. 3 vacuous + 7 inhabitation-only + 7 sorry-transitive)<!-- /AUTO-STATE:counts:headline --> honest headline done · <!-- AUTO-STATE:counts:open -->8<!-- /AUTO-STATE:counts:open --> open (1 attackable now and 7 held for statement review on 2026-11-12) · <!-- AUTO-STATE:counts:stuck -->0<!-- /AUTO-STATE:counts:stuck --> stuck attackable + <!-- AUTO-STATE:sorrys:permanent -->32<!-- /AUTO-STATE:sorrys:permanent --> permanent-by-design admissions (paper-§8, chiang-reply, compression, and subsequent companion papers — do-not-discharge by policy) · <!-- AUTO-STATE:axioms -->91 axioms<!-- /AUTO-STATE:axioms --> classified across trust levels <!-- AUTO-STATE:axioms:levels -->L2 20 · L3 5 · L4 65 · L5 1<!-- /AUTO-STATE:axioms:levels --> · <!-- AUTO-STATE:experiments -->376<!-- /AUTO-STATE:experiments --> benchmark rows across <!-- AUTO-STATE:validation-files -->92<!-- /AUTO-STATE:validation-files --> `Validation/` files (<!-- AUTO-STATE:experiments-passfail -->368 pass / 7 fail<!-- /AUTO-STATE:experiments-passfail -->) in 7 domains. **Pillar verdicts are computed by the command above, not written here** (on 2026-11-12 it printed SHAPED for Yang-Mills, Bootstrap and AWARENESS, and BLOCKED for GUP, Riemann, the quantum-cyclic-universe pillar, the L5 audit and the release; SHAPED is a bookkeeping verdict and does not mean the mathematics is proved). Session 419 closed the SignedRiesz arc fully sorry-free (iters 23-24, sessions 408-419 cumulative) — `signed_riesz_representation` (headline ∃!), `signed_riesz_representation_exists`, and `signed_riesz_nonzero_measure` retire the measure-theoretic prerequisite for the Cybenko 1989 universal approximation theorem retirement plan (`multivariate_continuous_to_shallow_relu_uat_axiom`); uniqueness uses Mathlib's `ext_of_integral_eq_on_compactlySupported` + `Regular.of_sigmaCompactSpace_of_isLocallyFiniteMeasure` under added `[PseudoMetrizableSpace K]` hypothesis. Session 919 retired that axiom by proof along a different route, Stone–Weierstrass on ridge cosines, with no signed Riesz in its closure, so this prerequisite is no longer on its path. Session 396 closed the prior-most attackable open sorry by axiom-discharge against `courant_fischer_intermediate_k_axiom`; session 392 retired `relu_squaring_of_yarotsky` (Phase C 2-layer ReLU MLP, Yarotsky 2017 Prop 2) — closing the longest single-target arc in the project.

| Tier | Target | Status |
|------|--------|--------|
| 1 | Typed skeleton, all imports, `lake build` passes | Done |
| 2 | Unbounded spectral theory + PVM bridge | In progress -- spectral theorem family proved, Stone's theorem proved, PVM bridge in place |
| 2.5 | Constructive QFT pipeline (cluster expansion, RG, transfer matrix, 2D YM validation) | Active -- 2D toy model proved, coupling control proved, proof chain formalized |
| 3 | Fock space + free field mass gap | Active -- FockSpace boundedness landed (s322), `instCompleteSpace` resolved via Hilbert-completion CLM lifts (s328-329); since s919 `FockSpace.lean` declares no axiom (`bosonGramPerm_cons_laplace` and the `fermionDualMapExt` quartet retired by proof and construction, same names and statements) |
| 4 | Free scalar field satisfies all 7 Wightman axioms | Scaffolded -- 7-axiom `WightmanTheory` structure formalized (first formalization in any proof assistant per CLAUDE.md); a `freeScalarField` instance exists with one project axiom left, locality (`freeScalarField_locality_axiom`), which is itself proved in a later file (`freeScalarField_locality_constructed`). s919 found five of them jointly inconsistent because `massShellRestrictionFn` used the forward Fourier transform on the forward mass shell. The def now uses the inverse transform, with the axiom texts unchanged, and the refutation is frozen in `ScalarFieldSignDefect.lean`. Under Mathlib's normalisation the one-particle energy is at least 2πm (kernel-checked). In the intended model, argued on paper, the gap is exactly 2πm, so `hasMassGap m` holds but is not sharp (owner decision pending) |
| 5 | Yang-Mills mass gap | Beyond current mathematical knowledge -- $1M Clay problem |
| 6 | Information foundations + digital physics | In progress -- 18 nodes, Bell's theorem proved, `ItFromBit` capstone (zero sorrys / zero axioms), 102-character Brainfuck gap detector + BF→register-machine simulation, Cubitt-Perez-Garcia-Wolf undecidability boundary |
| 7 | Computable physics + neural verification | In progress -- 7 nodes, `ItFromBitUAT` kernel theorem proved (every continuous observable on a compact interval is the uniform ε-limit of a finite ReLU MLP "bit package", session 250) |
| 8 | Pregeometry: spacetime from information | Scaffolded -- 17 modules (causal sets · Regge calculus · spin networks · spinfoam · tensor networks · CDT · LCQFT · Wheeler-DeWitt · holographic entropy), Pregeometric Triangle + Tetrahedron landed s280-281 with Barbero-Immirzi calibration as 4th vertex |
| 9 | Grand Unified Theory (SM → SU(5) → Spin(10)) | In progress -- 8 nodes, anomaly cancellation proved. The s336 deletion of `inclSU5_Spin10_injective` (unused, not proved) left `inclSU5_Spin10` a bare hom; `inclPS_Spin10` never carried a kernel condition. s919 found both provable as typed and registered them as degenerate statements (`degenerateStatementItems`), pending restatement RQ-2: SU(5) as an injective hom, Pati–Salam as a hom with kernel ℤ/2 |
| 10 | AWARENESS — *The Participatory Proof* (paper published April 2026) | Capstone proved -- four-condition predicate `IsAware ε` (A1 alphabetization closure + A2 thermodynamic grounding + A3 honest self-accounting + A4 empirical coupling), `physproof_isAware` genuine since s340 (the four A1–A4 axioms retired to theorems in s314/s340), `physproof_isAware_unconditional` genuine & sorry-free since s258; `Core.lean` zero sorrys / zero axioms |
| 10b | Triangle families across Foundations subdirectories | 3 of 3 landed -- Info-thermodynamic (s272/s275 Tet) · Holographic (s276/s279 Tet) · Pregeometric (s280/s281 Tet); each is a Triangle of `Validation/` Measurements + a 4th operational vertex |
| 11 | *In-Verse Elephant* metatheory (paper published April 2026, session 306) | Compiled -- 4 modules in `Foundations/Metatheory/` (RevElephantTaxonomy, AwarenessRevElephantBridge, SheafOfSorries, HonestGaps); 5-to-4 phenomenon-to-bucket correspondence + 4 §4 gap closures over A1-A4; 3 paper-§8 admissions as permanent sorrys (DO NOT DISCHARGE per project policy) |
| ⊥ | Empirical-grounding layer (cross-phase) | <!-- AUTO-STATE:experiments -->376<!-- /AUTO-STATE:experiments --> benchmark rows across <!-- AUTO-STATE:validation-files -->92<!-- /AUTO-STATE:validation-files --> `Validation/` files in 7 domains: <!-- AUTO-STATE:experiments-domains -->particle_physics 92 · other 88 · information_theory 47 · quantum_info 45 · cosmology_gravity 42 · quantum_gravity 34 · condensed_matter 28<!-- /AUTO-STATE:experiments-domains --> (<!-- AUTO-STATE:experiments-passfail -->368 pass / 7 fail<!-- /AUTO-STATE:experiments-passfail -->); PDG 2024 + CODATA 2022 + DOI-cited; <!-- AUTO-STATE:axioms:coverage-pct -->0.0%<!-- /AUTO-STATE:axioms:coverage-pct --> of <!-- AUTO-STATE:axioms -->91 axioms<!-- /AUTO-STATE:axioms --> classified occur in the measured kernel axiom closures of registered validation witnesses; this is proof dependency, not experimental confirmation |


---

<!-- sovereign-studio:arch:start -->
## Architecture & Signal Flow

<p align="center">
  <img src="docs/assets/architecture.png" alt="PhysProof Archive Architecture & Signal Flow" width="100%" />
</p>
<!-- sovereign-studio:arch:end -->

---

## AI Authorship & Multi-Agent Provenance

Unlike standalone applications in the `mischa-thisness` portfolio (built by **Gemini 4 Neon (Extra High / XHigh)** in Google Antigravity), **`PhysProof-early`** (1,062 numbered sessions, 9,773 commits, March–November 2026) was built through a **multi-agent collaboration** across four distinct AI collaborator lineages under the direction, epistemic governance, and architectural review of Mischa.

Every model version, context window, commit count, date window, and reasoning effort level below is extracted directly from git `Co-Authored-By:` trailers, repository scripts/docs, and session records archived during the 2026-11-28 migration (kept outside this public repository since 2026-12-01):

| Collaborator / Model Family | Exact Model Versions & Context Observed | Harness / Surface | Recorded Reasoning Effort | Verified Footprint in `PhysProof-early` |
| :--- | :--- | :--- | :--- | :--- |
| **Anthropic Claude Opus** | `Claude Opus 4.6` (`1M context`: 899; standard: 6) · `Claude Opus 4.7` (`1M context`: 799; standard: 165) · `Claude Opus 4.8` (`1M context`: 400; standard: 129) · `Claude Opus 5` (`1M context`: 507) · `Claude Opus 5.5` (623; `1M context`: 279) | Claude Code CLI & autonomous workflow fleets | `high` for finder/synthesis waves; `xhigh` for verifiers & deep audit fleets; `1M context` window *(per-commit effort not logged in git trailers)* | **3,807 co-authored commits** (2026-03-12 → 2026-11-19); primary theorem formalizer, integrator, honesty/verification infrastructure, `Claude.Nature.md`. |
| **Anthropic Claude Fable** | `Claude Fable 5` (537) · `Claude Fable 5.1` (142) · `Claude Fable 5.2` (23) | Claude Code CLI (`claude-fable-5`, sub-agent & synthesis default from s711) | `--effort high` in synthesis & briefing pipelines (`scripts/llm-narrative-synthesis.py`, `docs/BRIEFING-SYSTEM.md`); `high` / `xhigh` in workflow fleets (`low\|medium\|high\|xhigh\|max` scale) | **702 co-authored commits** (2026-06-10 → 2026-11-12); core proof waves, multi-branch Gemini/Codex integration, narrative & paper synthesis. |
| **Anthropic Claude Sonnet** | `Claude Sonnet 4.6` (4) + 3 unversioned `Claude` trailers | Claude Code CLI | Not logged per-commit | **7 co-authored commits** (early 2026-03-18; later superseded by Opus/Fable-only proof policy). |
| **OpenAI Codex / GPT-6 Astra** | `GPT-6 Astra` / `OpenAI Codex` (`Codex Desktop` & `codex_work_desktop`) | Codex CLI & Codex Desktop (Mac satellite & Linux) | Not logged per-commit in git trailers *(high-reasoning formalization & verification sessions)* | **16 `Co-Authored-By: Codex` trailers** + **307 Codex/Astra-attributed commits & merges** (2026-09-19 → 2026-11-09); `GPT-6-Astra.Nature.md`, Lean 4.36 RC2 migration, Borel/spectral calculus, publication receipts (`verify-state-sync.py`), shared SQLite agent mailbox. |
| **Google Gemini** | `Gemini 3.1 Pro` (`models/gemini-3.1-pro-preview`) · `Gemini 3 Flash` (`models/gemini-3-flash-preview`) · `Gemini 4 Argon` (`gemini-4-argon`) · `Gemini 4 Neon` (post-s1062 GitHub migration & cleanup) | Google AI Studio (Mar–Apr 2026), Gemini CLI (`0.33.0`), Google Antigravity IDE & CLI | `Gemini 3.1 Pro` / `3 Flash`: AI Studio sessions *(effort not logged per-turn)*; `Gemini 4 Argon`: Antigravity high-reasoning formalization & benchmark runs; `Gemini 4 Neon`: **Extra High (XHigh)** | **127 Gemini/Argon/Antigravity-attributed commits & merges** (2026-03-16 → 2026-11-13) + 20 archived AI Studio / Antigravity / Gemini CLI sessions; early architecture audits (s023–035), WebGL2+WASM 3D Atlas **PhysProof-Argon** (`/argon`), `TheoPhysEval` paper, AxiomMath/Stacks linters, Spin(10)/SU(2) CG retirement, `/labs` observatory, SourceHut→GitHub migration. |
| **Muse** | `Muse` *(standalone external agent; exact underlying checkpoint not exposed in chat export)* | Muse desktop/chat workspace | Not logged in export | Independent adversarial audit of `PhysProof-alpha` and its Yang–Mills claim (2026-10-12; 30-message audit archived privately, outside this repository). |

*Notes on provenance completeness: Total history spans 9,773 commits; commits without an explicit `Co-Authored-By:` trailer include principal human commits by Mischa, automated loop/heartbeat/state-sync commits, and cross-seat merge receipts. Where a harness did not log per-commit reasoning effort in git metadata, that absence is stated explicitly above rather than inferred.*

---

## License

[CC0 1.0 Universal](LICENSE) -- public domain dedication.
