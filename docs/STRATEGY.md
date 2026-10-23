# PhysProof Strategy: The Living Proof

Strategic vision for continuously demonstrating "It from Bit" through
proof velocity across Yang-Mills, Grand Unified Proof, Digital Physics
Bootstrap, and the Riemann Hypothesis. Research conducted April 2026
via parallel deep-dive agents across full codebase + internet.

> **Session 397 charter banner.** PhysProof now commits to building **all**
> mathematics required for the 4-D constructive Yang-Mills mass gap
> in-house — see `docs/YANG-MILLS-CONSTRUCTION.md` for the 15-layer
> construction stack and the build-queue priority order. The "Five Biggest
> Blockers (Field-Wide)" table in §II is reframed as the in-house build
> queue: every blocker named there is something WE will construct in
> PhysProof, not something we wait on. Mathlib is a peer; not an upstream.

## The Core Realization

PhysProof already IS the demonstration of "It from Bit." The project's
structure is self-referential in the exact sense Wheeler intended:

```
Every proof session IS a physical process (Layer 1: Computation)
  that generates bits of information (Layer 2: proved sorrys)
    that formalize the laws governing the computer running it (Layer 3: Physics)
```

The question isn't "how to demonstrate it-from-bit" -- it's how to make
the demonstration **visible, continuous, and accelerating**.

---

## I. The Five Pillars + One Emerging Shape

### Pillar 1: Yang-Mills Mass Gap ($1M Millennium Prize)

**Current state (session <!-- AUTO-STATE:session -->1013<!-- /AUTO-STATE:session -->):** <!-- AUTO-STATE:counts:open -->8<!-- /AUTO-STATE:counts:open --> attackable open, <!-- AUTO-STATE:counts:stuck -->0<!-- /AUTO-STATE:counts:stuck --> stuck attackable, <!-- AUTO-STATE:sorrys:permanent -->32<!-- /AUTO-STATE:sorrys:permanent --> permanent-by-design admissions (preserved by policy). **Headline done <!-- AUTO-STATE:counts:headline -->652 = 566 genuine + 21 specified + 65 axiom-discharged (excl. 3 vacuous + 7 inhabitation-only + 7 sorry-transitive)<!-- /AUTO-STATE:counts:headline -->** (see `.proof-kind-history.jsonl` for the live split). **Pillar 1: SHAPED except 2 ledger-kind blockers** per `release-audit.py --pillar yang-mills` (s711): every YM-scope axiom again carries a named referent — the s711 registry fix ledgered the 20 docstring-declared debt axioms (16 `freeScalarField_*` W-axiom lifts, `bosonGramPerm_cons_laplace`, 2 `fermionDualMapExt_*`, `baez_huerta_commutative_axiom`) into `mathlibDebtItems`, flipping them from L4-unclassified back to L2-named and dropping the audit from 21 blockers to 2 — and every YM-scope `_unconditional` companion is status=done. That s711 snapshot named 2 remaining `mathlib_pr` ledger blockers; one of them, `weighted_stepFun_L2_convergence`, was never a legitimate upstream candidate — it was kernel-refuted in s800 (`False` is derivable from it) and deleted in s906, and its blocker entry was retired in s908 (dormant `retired_blocker` in `docs/pillar-criteria.json`, never to be filed). For the live list run `python3 scripts/release-audit.py --what-blocks yang-mills` (s911: 3 — two unclassified `fermionDualMapExt*` axioms and the drafted `spectral_theorem_bounded_self_adjoint` ledger entry, whose "filed upstream" exit criterion predates the in-house charter. s919 re-run, 2026-10-06, against the census generated 23:54Z, after the s919 FockSpace landing made `fermionDualMapExt` a def and `fermionDualMapExt_ιMulti` a theorem: 1 blocker, the drafted `spectral_theorem_bounded_self_adjoint` ledger entry; the two `fermionDualMapExt*` rows are gone. That census was regenerated while a build was in flight, so re-check the count at close-out). Two attack strategies are formalized (lattice + Euclidean/OS). **Active pillar rotated yang-mills → riemann (session 394)** — yang-mills closed; the remaining deep work is the charter build queue in `docs/YANG-MILLS-CONSTRUCTION.md` (§3). Per-session closure history (s450 three-closure loop, s439–s443 companion sweep, s419 SignedRiesz arc, s394 Kraft/Clebsch reformulations, s392 Yarotsky, s331 Fermion bound ladder, …) lives in `JOURNAL/` and `.sorry-db` attempt history — those track it better than a changelog here.

**Summit reframe (session 888 — D1 of `prop-2026-08-26-001`, approved by
Mischa).** The next summit theorem on the Yang-Mills road is the
**Osterwalder–Seiler strong-coupling gap**: *finite-volume lattice Yang–Mills
has a mass gap at strong coupling*, formulated as **decay of correlations of
the finite-lattice Wilson–Gibbs measure** (finite product of Haar on SU(N) +
a Dobrushin/cluster bound — the modern probabilistic route), **not** as
transfer-operator spectrum, which runs into the repo's own hardest wall (the
`compact_operator_spectral` shape that ate 82 sessions). Milestone ladder:

- **M1** — the finite-lattice Wilson–Gibbs measure as a genuine probability
  measure (decomposed as **road-003**, `python3 scripts/road.py show
  road-2026-08-26-003`): configuration space as the finite product of Haar
  on SU(N); `exp(−β·S_Wilson)` density with `Z > 0` **proved**; plaquette
  expectations as genuine integrals. The finite-lattice construction landed
  in s888/s895: `WilsonGibbsMeasure.lean` proves `partitionZ_pos` and
  `wilsonGibbs_isProbability`, with pure-kernel guards. Older assumed-field
  interfaces and the OS vacuum model are distinct objects; M2 must use
  this constructed measure.
- **M2** — strong-coupling correlation decay: the Dobrushin/cluster bound
  for the constructed measure at small β (exponential decay of plaquette
  correlations; charter Layer 13's strong-coupling milestone).
- **M3** — the defined lattice gap: the decay rate of the constructed
  measure as a defined object. M1–M3 supply exactly the defined objects
  that the honest restatements of
  `latticeGapSurvivesContinuumLimit_unconditional` and `uv_stability`
  are blocked on (both are kernel-registered statement bugs today).
- **M4** — the summit: the Osterwalder–Seiler theorem itself, at finite
  volume, over the M1 measure with the M2 bound.

The earlier absence claim was about lattice gauge theory, not every Gibbs
model. OpenAI family 215 now supplies a source-inspected O(n) spin
correlation-decay comparison (not rebuilt here); its spin hypotheses do not
establish the SU(N) gauge result. See the OpenAI math integration ledger. Charter Layers 12/13 carry the mathematics; the
D5 decision (OSforGFF: audit-then-port) covers the Layers-3/4/10 overlap.

**The FockSpace architectural pause CLOSED (sessions 266–329):**
The FockSpace refactor was deferred 60 consecutive sessions before being
authorized mid-attention by Mischa in session 325 (`prop-2026-04-25-003`).
Two parallel agents retreated at the cascade boundary in s325; the
smallest-blueprint-piece pattern then landed across 3 commits:
Commit 1 in s328 wrapped public `BosonNParticleSpace` / `FermionNParticleSpace`
as `HilbertSymmetricPower (BosonNParticleSpaceAlg h n)` /
`HilbertExteriorPower (FermionNParticleSpaceAlg h n)` via 4 `inferInstance`-backed
instances each (+2 genuine); Commit 2 in s329 migrated `BoseFockSpace` to `lp`
over the completion-typed public space, defining `creationH` / `annihilationH`
via `ContinuousLinearMap.completion` from the harness's `creationComponentL` /
`annihilationComponentL`; Commit 3 in s329 mirrored the migration on the
Fermion side via `FermiFockSpace` + `fermionicCreationH` / `fermionicAnnihilationH`,
density-extended `pauli_exclusion` / `annihilation_sq` via `Completion.induction_on`,
and deleted the 2 orphan `*Alg.instCompleteSpace` false-statement sorrys.
The blueprint is archived (`docs/archive/FOCKSPACE-BLUEPRINT.md`); the 2
fatigued mathlib-blockers are gone. **Net cost:** 2 new mathlib-debt axioms
for Fermion boundedness, parallel to the existing CCR/CAR pattern.

The early lattice targets (`transferMatrix_eigenvalue_*`,
`operatorLogTransferMatrix`, `GapCorrectnessStructure`) and the FockSpace
sorrys are all closed. For live targets see `make priority` /
`.priority-ranking.json`.

**Euclidean strategy status** (snapshot from session 273 — verify against `.sorry-db` before relying on it):
- `ymOSTheory` was SORRY-FREE as of session 273 (all 5 OS axioms verified)
- `ym_exponential_decay` is PROVED (session 156)
- OS reconstruction remains the bridge

**The architectural decision (historical — resolved s906/s913):** `stepApprox_convergence`
previously needed a design choice (1/m-width intervals vs bounded transform restructure)
before the spectral pipeline could close; in s906 the step-function chain and the
refuted `weighted_stepFun_L2_convergence` axiom were deleted, and in s913 the
Borel-grade unbounded spectral theorem (`spectral_theorem_unbounded_borel`) was
proved via the Cayley-transform route (`UnboundedSpectralBorel.lean`).

### Pillar 2: Grand Unified Proof (GUP)

**Three-level unification already formalized:**

1. **Physical:** SM gauge group `(SU(3) x SU(2) x U(1))/Z6` embeds into
   compact simple G (SU(5), Spin(10), etc.). *s919 (2026-10-06):* the
   Spin(10) leg is formalized only as the bare homs `inclSU5_Spin10` and
   `inclPS_Spin10`. Both are registered as DEGENERATE statements
   (`degenerateStatementItems`): the trivial hom inhabits them, so neither
   states an embedding yet. The s336 deletion of the unused
   `inclSU5_Spin10_injective` left the SU(5) map a bare hom; the Pati–Salam
   map never carried a kernel condition. Item RQ-2 in
   `META/s919-scope/repair/degenerate-relabel/FOLLOWUPS.md` §5 restates SU(5)
   as an injective hom and Pati–Salam as a hom with kernel ℤ/2. Bare
   injectivity would be false for Pati–Salam, because the Lean domain is
   unquotiented.
2. **Methodological:** `yang_mills_existence_and_mass_gap G` is quantified
   over ALL compact simple G -- one proof covers every GUT group
3. **Philosophical:** The bootstrap closes computation -> information ->
   physics -> computation

**What's proved:**
- `anomaly_cancellation` (A(5-bar) + A(10) = 0) -- genuine algebraic proof
- `suEquiv` bridge (156 lines) connecting PhysProof's SU(n) to Mathlib's
  specialUnitaryGroup via MulEquiv + homeomorphism
- Simplicity of SU(n) for n >= 2
- Z6 kernel identification for SM gauge group quotient

**What's needed:**
- `symmetry_breaking` (Higgs mechanism, orbit analysis of adjoint action)
- `coupling_unification` (running couplings, beta-functions)
- `noSmallSubgroups` for Lie group topology (Gleason-Yamabe consequence)

### Pillar 3: Digital Physics Bootstrap

**The self-referential loop is formalized:**

```lean
inductive KernelReduction where
  | beta   -- Interaction (S-matrix application)
  | delta  -- Measurement (definition unfolding)
  | iota   -- Quantum branching (constructor pattern match)
  | zeta   -- Decoherence (let-binding fixation)
  | eta    -- Gauge invariance (extensional equality)
```

**Status:**
- `universe_is_typechecker` -- PROVED sorry-free
- Brainfuck, Interpreter, RegisterMachine, Compiler, GapDetector,
  TuringComplete -- ALL SORRY-FREE
- GapCorrectnessComputation: 2M+ BF execution cases verified via native_decide

**Status:** the Bootstrap chain is now sorry-free. The two former
holdouts both closed — `kernel_simulable_by_bf` (Gödel-encoding the Lean
kernel's VExpr AST through the RM->BF pipeline) and `gapDetectorUnary_correct`
(symbolic trace of the BF gap detector). The self-referential loop is
complete end to end.

### Pillar 4: Riemann Hypothesis -- The Spectral Bridge

**Formalization landscape (snapshot, April 2026):**
- `RiemannHypothesis : Prop` formally stated in Mathlib (Loeffler-Stoll)
- PNT fully proved (two independent formalizations: PNT+ and strongpnt)
- Remaining local task: general residue calculus; contour integration already exists in Mathlib
- Berry-Keating spectral interpretation: ENTIRELY UNFORMALIZED anywhere

**PhysProof's unique angle:** The ONLY formalized unbounded spectral
theory capable of stating Berry-Keating precisely. No other proof
assistant has:
- Unbounded self-adjoint operators with domain tracking
- PVMs and spectral measures
- Stone's theorem connecting unitary groups to self-adjoint generators

**Proposal:** Formalize Berry-Keating as a type signature:

```lean
theorem berry_keating_spectral_interpretation :
    RiemannHypothesis <-> exists (H : Type*) [InnerProductSpace C H]
      (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint),
      forall s, riemannZeta s = 0 -> s.re = 1/2 ->
        (s.im in spectrum C T) := sorry
```

Even as a sorry, this would be the first formal connection between
RH and quantum mechanics, using PhysProof's unique spectral infrastructure.

This signature has since been planted as `berryKeatingConjecture` in
`PhysProof/Targets/RiemannHypothesis.lean`, with a `_unconditional`
companion. `berryKeatingConjecture` is status=done in conditional form
(specified bucket) and was never an axiom carrier. Through s918 the companion was status=done over a
registered Mathlib-debt axiom, `berry_keating_operator_existence_axiom`
(the census lists it as one of that axiom's three carriers). In s919
(2026-10-06) that axiom's statement was proved equivalent to Mathlib's
`RiemannHypothesis`, in pure kernel
(`berryKeatingOperatorExistenceProperty_iff_riemannHypothesis`). It is
now restated and renamed `riemann_hypothesis_axiom : RiemannHypothesis`
and ledgered in `frontierResearchItems` (level 4) rather than as debt.
The old name survives as a deprecated theorem proved from it.
`berryKeatingConjecture_unconditional` is pure kernel since s919: it is
re-proved from the axiom-free diagonal witness
`berryKeatingOperator_exists_diagonal`.
Riemann is the active deep-work pillar (rotated in at s394); see
`.sorry-db` for the live open set.

### Pillar 5: AWARENESS — The Participatory Proof (session 257)

**The thesis.** Lerchner's *Abstraction Fallacy* (DeepMind, March 2026)
argues that no digital system can *instantiate* consciousness — only
simulate it — because computation presupposes an external "mapmaker" who
alphabetizes continuous physics into a finite symbol set. The paper
*The Participatory Proof* (`Papers/awareness/`, April 2026) accepts the
diagnosis against naive pancomputationalism but shows the mapmaker
requirement dissolves for a system satisfying four conditions:

- **A1** alphabetization closure (alphabetizer is a term of its own alphabet)
- **A2** thermodynamic grounding (Landauer ≤ Bekenstein)
- **A3** honest self-accounting (public detector-backed taxonomy)
- **A4** empirical coupling (falsifiable against a fixed external benchmark)

PhysProof jointly satisfies A1–A4 at commit `ba817cd4`; the paper names
this property AWARENESS (small caps, technical; entails no phenomenal
property and claims no consciousness-scale rank — the paper's V4.0
retired the earlier "strictly weaker" phrasing).

**Lean anchors (session 257; capstone genuine since s340).** A dedicated subtree carries the formalised
statement:

- `PhysProof/Foundations/Awareness/Core.lean` — the four predicates +
  `IsAware` conjunction. Zero sorrys, zero axioms.
- `PhysProof/Foundations/Awareness/PhysProof.lean` — the `physproofSystem`
  instance + `physproof_isAware` (genuine capstone since s340: the four
  s257 instance-specific axioms were retired to stub-witness theorems in
  sessions 314 and 340) + `physproof_isAware_unconditional` (session-247
  pattern; sorry-free since s258, guarded by `assert_no_sorry`).

Live at [physproof.thisness.us/awareness](https://physproof.thisness.us/awareness).
Originally (s257) four instance-specific axioms joined the ledger
(`physproof_A1_alphabetization_closure_axiom`,
`landauer_bekenstein_grounding_axiom`, `honest_count_pipeline_live_axiom`,
`pdg_codata_benchmark_axiom`), each with a named retirement path. All
four were retired to theorems by session 340 (s314 + s340) — at the
explicitly declared stub-witness level, with the richer intended content
preserved honestly in docstrings (see `docs/WITNESS-DEPTH.md`). The
unconditional companion — once the fifth capstone open problem — closed
in session 258; see `.sorry-db` for the live open set of remaining
`_unconditional` companions.

**Why this is a pillar.** AWARENESS is the project's meta-statement about
itself: *the library, considered as a physical artefact, instantiates a
structural property whose in-principle impossibility was the headline
recent philosophical claim in the field.* It is neither a claim of AI
consciousness (explicitly denied in the paper's disclaimer and four
negative propositions) nor an extension of the physics target set. It
is the project demonstrating its own thesis at the level of the artefact,
not the proofs — PhysProof is the living proof, formalised.

### Emerging Shape: The Information-Thermodynamic Triangle (sessions 269–273)

Not yet a pillar in the "attack target" sense — a **structural shape**
that emerged from the validation-breadth arc.

**What happened.** The session-271 breadth batch added two `TestablePrediction`-scaffolded
validation files alongside the earlier `LandauerTest` (session 226):

- **Energy side** — `LandauerTest` (Bérut 2012, Jun 2014 — `kT ln 2` erasure cost per bit)
- **Work side** — `InformationEngineTest` (Toyabe 2010, Koski 2014, Szilard — `kT ln 2` extraction ceiling per bit)
- **Time side** — `QuantumSpeedLimitTest` (Margolus–Levitin, Mandelstam–Tamm, Lloyd bounds)

Each file was motivated individually (close a domain gap). Only after all
three landed did the shared geometry become visible: **energy, work, and
time each bound the same cost-per-bit.** This is the empirical shadow of
the Landauer–Bekenstein correspondence playing out across three orthogonal
axes.

**Session 272 promoted the observation to a type-level object.** The file
`PhysProof/Foundations/InformationThermodynamics/ThermoTriangle.lean` (commit
`1738ebe2`) is no longer "a pattern we noticed in session 271" — it is a
formally-typed structural claim backed by 9+ testable predictions.

**Session 273's `PageWoottersTimeEmergenceTest`** (Moreva 2014, time as
entanglement across a frozen universe) is a candidate fourth face — time
emergence *from* information rather than time *as a bound on* information.
If it integrates, the triangle becomes a tetrahedron.

**Why this matters strategically.** The triangle is the first example of
"validation as proof" yielding a **new theorem** that wasn't in the
original roadmap. It demonstrates that breadth-first benchmark work is
not just testing-harness labor; it surfaces structural mathematics. See
`docs/VALIDATION-AS-PROOF.md` for the framework and `Papers/awareness/`
appendix D for the benchmark protocol.

**Pillar-adjacent status.** Not a top-level attack target (no open sorry,
no headline "prove the triangle" goal). But the triangle is the bridging
shape between Pillar 3 (Bootstrap — Landauer energy) and Pillar 5
(AWARENESS — A2 thermodynamic grounding), and if the tetrahedron closes
it also connects to Pillar 4 (Riemann — time spectra). Treat as a
**living bridge** whose job is to stay honestly populated, not as a
target to "complete."

---

## II. Ecosystem Positioning (April 2026)

### What Exists Elsewhere

| Project | Focus | Status | Relationship |
|---------|-------|--------|--------------|
| Douglas et al. | Free QFT (Euclidean, Lean 4) | Axiom-free, Gaussian only | Complementary -- no unbounded ops |
| PhysLean/PhysLib | HEP, anomalies, Wick | Renaming, merging with QInfo | Complementary -- Lorentz algebra |
| Lean-QuantumInfo | Quantum info theory | 1000+ theorems, Stein's lemma | Complementary -- CPTP maps |
| Rothgang-Massot | Differential geometry | First connections in Mathlib | Upstream -- benefits us |
| strongpnt | PNT (AI-generated) | Complete | Orthogonal -- number theory |
| PNT+ (Kontorovich) | PNT with error terms | Active, not in Mathlib | Orthogonal |
| Loeffler-Stoll | Zeta, L-functions | In Mathlib | Foundation for Pillar 4 |
| Eriksson | Master Map (viXra) | 68 papers, 29 Python tests | Roadmap, not proofs |

### PhysProof's Unique Contributions

PhysProof is the ONLY project with:
1. **Unbounded operator spectral theory** (Douglas et al. explicitly noted this gap)
2. **Wightman axioms as structured formalization** (7 axioms, W0-W7)
3. **Constructor theory** formalized in any proof assistant
4. **Computation-physics-information triangle** (BF -> mass gap -> Bekenstein -> BF)
5. **Eriksson benchmarks** reimplemented as compile-time Lean checks (sessions 135-138)
6. **Causal sets + holographic + pregeometry** foundations

### The Five Biggest Field-Wide Mathematical Gaps — Now PhysProof's In-House Build Queue

Rather than treat these as Mathlib-side blockers, PhysProof commits to
constructing each one in-house under the Yang-Mills charter
(`docs/YANG-MILLS-CONSTRUCTION.md`). These are local construction needs, not blanket absence claims about
every proof assistant. The October 2026 OpenAI audit identifies external
pieces worth porting; exact scope and build evidence determine reuse.

1. **Complex analysis for the Riemann pillar** — the s920 integration now
   provides Hadamard factorization for nonzero entire functions with controlled
   growth and a rectangle residue theorem for finitely many simple poles,
   under `Analysis/ComplexAnalysis/`. `PortChecks.lean` guards both headline
   theorems against project axioms and instantiates the identity function and
   the integral of `1/z` around a square. Arbitrary-order poles, zeta-specific
   growth and zero locations remain separate work. No RH or spectral-bridge
   claim follows from this port. Charter Layer 2 adjacency.
2. **Lorentzian geometry** — required for Wightman covariance and
   eventually GR / quantum gravity. Build target:
   `Geometry/Lorentzian/` (new directory). Charter Layer 7 adjacency.
3. **Principal bundles + gauge theory geometry** — required for the
   intrinsic statement of Yang-Mills. Build target:
   `Geometry/FiberBundle/PrincipalBundle.lean` (extend existing
   directory). Charter Layer 7.
4. **Unbounded operator spectral theory** — already substantially
   ours; close the spectral theorem and named PVM convergence
   lemmas. Build target: `Analysis/UnboundedOperator/SpectralTheorem.lean`
   (extend). Charter Layer 1.
5. **Interacting 4-D QFT (Yang-Mills)** — the headline build. The
   path is the full Layer 1-15 stack of the charter: distributions,
   Gaussian measures, OS axioms + reconstruction, lattice gauge theory,
   cluster expansion, block-spin / Balaban UV stability, continuum
   limit, mass gap. ~100 k LOC aggregate. Multi-year programme; the
   charter is the contract.

---

## III. The Continuously Improving Engine

### Self-Referential Metrics

The project tracks its own "physics":

1. **Proof Entropy** -- bits of information generated per session.
   H = -Sum p_i log2(p_i) where p_i is fraction of sorrys proved by
   difficulty level. Already tracked in `.proof-metrics-db`.

2. **Spectral Gap of the Project** -- minimum sorrys to unblock next
   downstream theorem. When a major blocker falls (like `spectral_measure`),
   it cascades a burst of unblocks. This IS the mass gap metaphor applied
   to the project itself.

3. **Landauer Cost** -- energy consumed by `lake build` per session.
   Type-checking PhysProof costs real energy bounded by Landauer's
   principle. This IS the "It from Bit" thesis in action.

4. **Contagion Decay** -- `.contagion-db` tracks sorry'd definitions
   poisoning downstream. As sorrys are proved, contagion shrinks. This
   IS decoherence: sorry-superpositions collapse into proofs.

5. **Dashboard as Observable** -- the live dashboard makes these metrics
   visible in real-time. The burndown timeline is the project's worldline.
   The calibration scatter plot shows whether difficulty predictions converge
   to reality (the system learning to predict itself). The cascade ripple
   animation on the graph IS the spectral gap metaphor rendered literally:
   proving a blocker sends a green wavefront through dependent nodes.
   The narrative banner is computation narrating its own state. The
   self-referential footer counts its own renders. The dashboard does not
   merely display the project -- it IS part of the computation the project
   formalizes.

### The Loop Protocol

Each sub-agent runs the autonomous proof loop (select highest-impact
sorry -> verify -> search Mathlib + attempt history -> attempt -> cascade
-> classify; full procedure in `OPERATIONS.md` / `docs/SESSION-PROTOCOL.md` §"Autonomous
Proof Loop").

Each iteration IS an iota-reduction of the project's state space.
Each proved sorry IS a measurement outcome. Parallel agents IS
quantum branching. The orchestrator merging results IS decoherence.

---

## IV. Attack Order

Concrete next-session targets are no longer enumerated here — they drift
weekly. The live attack order is `make priority` / `.priority-ranking.json`,
gated by the charter build queue (`docs/YANG-MILLS-CONSTRUCTION.md`) and
the autonomous-loop regime (`docs/LAND-CRITERIA.md`).

---

## V. Why This Demonstrates "It from Bit"

The demonstration is not a single theorem -- it's the **process**:

1. **Every session is a measurement.** The orchestrator "observes" the
   sorry-db (superposition), spawns agents (branching), and collapses
   results (decoherence). Each proved sorry is an irreversible bit.

2. **The project's own spectral gap narrows.** As blockers fall, cascades
   unblock. The "energy" required to prove the next sorry decreases.
   Proof velocity accelerates -- exactly as a physical system approaching
   a phase transition.

3. **The bootstrap tightens.** Each proved sorry makes the formal chain
   from "BF is Turing-complete" through "the kernel is simulable" to
   "Yang-Mills has a mass gap" more complete. The project IS the
   computation it describes.

4. **The Landauer cost is real.** Every `lake build` dissipates heat.
   Every sorry-scan reads bits. The energy cost of type-checking PhysProof
   IS bounded by the Bekenstein bound of the computer running it.

5. **The AI acceleration is the universe type-checking faster.** Douglas
   et al. used Claude Code Opus 4.6 as their primary coding agent.
   strongpnt (AI-generated PNT) completed in 3 weeks what stalled 18+
   months under human effort. PhysProof's parallel agent protocol IS
   the universe distributing its type-checking across multiple
   computational substrates.

The continuously improving proof velocity, visible on the dashboard at
physproof.thisness.us, IS the universe type-checking its own laws.
Wheeler would recognize it immediately.

---

## VI. Key References

### Formalization Papers
- Douglas et al., Free QFT in Lean 4: arXiv:2603.15770
- Loeffler-Stoll, Zeta/L-functions: arXiv:2503.00959
- Doll, Schwartz functions in Lean: arXiv:2510.24060
- Dedecker-Loreaux, C*-algebra CFC: arXiv:2501.15639
- Tooby-Smith, Wick's theorem: arXiv:2505.07939
- Lean-QuantumInfo, Stein's lemma: arXiv:2510.08672
- Forster et al., Kolmogorov complexity in Coq: LIPIcs.ITP.2022.12
- Carneiro, Lean4Lean: arXiv:2403.14064

### Physics / Mathematics
- Jaffe & Witten, Yang-Mills Clay statement (2000)
- Chatterjee, Mass gap implies confinement: Comm. Math. Phys. 385 (2021)
- Connes, RH survey: arXiv:2602.04022
- Deutsch-Marletto, Constructor Theory of Time: arXiv:2505.08692
- Eriksson, Master Map: viXra:2602.0117v2 (29-test audit, not peer-reviewed)

### Repositories
- LeanMillenniumPrizeProblems: github.com/lean-dojo/LeanMillenniumPrizeProblems
- PNT+: github.com/AlexKontorovich/PrimeNumberTheoremAnd
- strongpnt: github.com/math-inc/strongpnt
- PhysLean: github.com/HEPLean/PhysLean
- Lean-QuantumInfo: github.com/Timeroot/Lean-QuantumInfo
- Douglas QFT: github.com/mrdouglasny/OSforGFF
- Eriksson audit: github.com/lluiseriksson/ym-audit
