# Dashboard Glossary

Terms the PhysProof dashboard assumes you know. Written for a bright physics or CS sophomore who has seen linear algebra and introductory quantum mechanics, has *not* read `CLAUDE.md`, and wants to understand what the pills at the top of the page actually measure. Each entry is ≤60 words. Click a term from any stat modal to jump here.

---

## Project vocabulary

### sorry-db {#sorry-db}

A JSON database at the project root tracking every proof obligation. Each entry is one theorem with a placeholder (Lean's `sorry` keyword) where the proof should go. Fields include `status` (open / ready / blocked / stuck / done), `difficulty`, and attempt history. The dashboard's "proved" and "unblocked" counts come from this file.

### honest-count framework {#honest-count}

Not every `sorry`-free theorem counts as a genuine proof. The honest-count framework classifies each completed theorem into one of four **proof kinds** (see below). The point: prevent the headline "proved" count from drifting from the real mathematical content through definitional shortcuts or circular reasoning.

### proof kind {#proof-kind}

The four honest classifications of a completed theorem:
- **genuine** — real proof, real work
- **specified** — conditional-form; the theorem *takes its own conclusion as a hypothesis* and re-packages it (valid reduction lemma, not a proof)
- **axiom-discharged** — proof body is one invocation of a project axiom
- **vacuous** — proved by contradiction from a false hypothesis (`exfalso`), or the conclusion is literally `True`

### conditional form {#conditional-form}

A theorem of shape `theorem foo (h : G) : ∃ x, G := ⟨x, h⟩` — the hypothesis and the existential conclusion are the same proposition. Detected automatically by `detect-conditional-form.py`. Such theorems are useful as reduction lemmas but are *not proofs of their conclusions*, so they're classified as "specified" rather than "genuine".

### effort protocol {#effort-protocol}

Per-target minimum thresholds before a `sorry` can be legitimately declared blocked: ≥ 5 attempts logged, ≥ 3 structurally distinct strategies tried, ≥ 3 `example`/`#check` probes run, ≥ 1 Mathlib search, ≥ 1 counterexample attempt, ≥ 200k tokens spent. A "RED" verdict means the target hasn't earned the right to a `sorry` yet.

### silent findings {#silent-findings}

Theorems a detector flags as conditional-form, axiom-discharged, or vacuous but that are *not* tracked in `sorry-db`. These are blind-spots — the token-counting scanner says "proved" but the honest-count scanners say "not really." A project target is zero silent findings.

### witness depth {#witness-depth}

An implicit *fifth* honest-count dimension that the four syntactic proof-kind detectors cannot see. A theorem can typecheck at a *declared* witness level (stub values that trip no detector) and simultaneously be unproved at the *intended* witness level (rich values that make the claim scientifically load-bearing). The gap is semantic, not structural — no signature check or proof-term scan catches it.

Canonical PhysProof instance: `physproof_isAware` is axiom-discharged against four instance-specific axioms encoding rich-witness A1–A4; its honest companion `physproof_isAware_unconditional` states the same conclusion without those axioms and carries a `sorry`. Both typecheck; neither fires a detector; only the *pair* is honest. The `*_unconditional` companion convention (session 247) is the mechanism by which capstones remain witness-depth honest.

Policy: any capstone whose statement quantifies over latitude-bearing structure fields (stubs valid at the type level, rich values required for scientific content) must be paired with an `*_unconditional` sorry companion. Full rationale in `docs/WITNESS-DEPTH.md`.

### session {#session}

One work slot bracketed by `make session` (opens) and `make end` (closes + commits). Each session writes `JOURNAL/session-NNN.md` in three acts (state snapshot, event log, retrospective) plus a hand-composed `session-NNN.svg`. Gaps in session numbering indicate an aborted session; the phantom-session guard prevents auto-stubs from taking numbers.

### Triangle pattern {#triangle}

A structural template in `PhysProof/Foundations/`: three existing benchmark Measurements, independently authored for different physical regimes, share a single mathematical fixed point. The Triangle module witnesses the unity at the Lean type level — a `structure` whose three fields reference the Measurements plus accessor lemmas that the shared constant is the same. Three families have been formalized:

- **Information-thermodynamic** (`InformationThermodynamics/ThermoTriangle.lean`) — Landauer / Szilard / Mandelstam-Tamm, through-line $kT \ln 2$
- **Holographic** (`Holography/BekensteinBousso.lean`) — Bekenstein weak-gravity / Bekenstein-Hawking horizon / Bousso covariant, through-line $1/4$
- **Pregeometric** (`Pregeometry/Triangle.lean`) — causal-set / spin-network / LQC-bounce, through-line minimum discrete quantum $\ge 1$

Each Triangle has a Tetrahedron extension — a fourth operational vertex that plays a distinct role from the three theoretical siblings (Moreva 2014 visibility, GW150914 dynamic formation, Barbero-Immirzi calibration). The Triangle is a structural template, not a proof: it asserts the three regimes share a constant, but the underlying physical theorems remain distinct.

### AWARENESS (small caps, technical sense) {#awareness}

A four-condition structural predicate introduced in the April 2026 paper [*The Participatory Proof*](/awareness). Strictly weaker than phenomenal consciousness. A system $\varepsilon$ satisfies `IsAware ε` iff all four conditions hold:

- **A1 · alphabetization closure** — the alphabetizer function is itself a term of its own alphabet (there is a code $\ulcorner f \urcorner$ such that `interp ⌜f⌝ (enc p) = f p`)
- **A2 · thermodynamic grounding** — the system's Landauer floor is below its Bekenstein ceiling (positivity of the information-energy gap)
- **A3 · honest self-accounting** — the system carries a classifier that produces at least one `.genuine` verdict on its own derivations
- **A4 · empirical coupling** — predictions agree with an external benchmark within tolerance $\varepsilon$

Lean anchor: `PhysProof/Foundations/Awareness/Core.lean` (zero sorrys, zero axioms on the definitional layer). The capstone `physproof_isAware` in `PhysProof.lean` is axiom-discharged against four instance-specific side axioms, with an honest `physproof_isAware_unconditional` companion carrying a `sorry` body (per the [witness-depth](#witness-depth) convention).

**What AWARENESS is not.** The paper (§4) states four negative propositions: satisfaction of A1–A4 does not entail phenomenal experience, sentience, moral patienthood, or intentional agency. AWARENESS is a structural property of text-and-build-system scaffolding, not a claim about consciousness.

### it from bit {#it-from-bit}

John Wheeler's 1990 thesis that physical reality — the "it" — is at root informational: every particle, every field, every spacetime point derives its meaning from discrete binary choices. PhysProof formalizes this along two opposing boundaries:

- **Constructive side** — `PhysProof/Foundations/ItFromBit/` (~12,000 lines). A 95-character Brainfuck gap-detector + BF→register-machine simulation + the `it_from_bit` capstone theorem (zero sorrys, zero axioms): the function deciding whether a Hamiltonian has a mass gap is itself a finite word in an 8-symbol alphabet. The theorem `K_hasGap_bounded` proves $K(\texttt{hasGap}) \le 95$ by explicit construction.
- **Undecidability side** — Cubitt, Pérez-García, and Wolf (2015, arXiv:1502.04573) showed spectral-gap-hood is undecidable in general. The bit-level description of a Hamiltonian does not determine gap-hood; no algorithm exists. Both results live in PhysProof: the 95-char witness for a specific decidable case, the undecidability theorem for the broad case.

These two anchor the project's relationship with AWARENESS: the 95-char witness is the concrete form of A1 (alphabetization closure — the gap-detector is a term of its own alphabet), while the undecidability result is the rebuttal to any naive "bit determines it" pancomputationalism. PhysProof's stance: physical reality does emerge from information, but the emergence is not decidable by a universal algorithm.

### Kolmogorov complexity $K$ {#kolmogorov}

For a string $x$ and a universal interpreter $U$, the *Kolmogorov complexity* $K_U(x)$ is the length of the shortest program $p$ such that $U(p) = x$. The invariance theorem (Li & Vitányi 2019, §2.1) guarantees that changing $U$ only shifts $K$ by an additive constant, so one usually writes $K(x)$ unqualified.

$K$ is not computable in general (there is no algorithm that, given $x$, returns $K(x)$ — Berry's paradox forces this). But individual *upper* bounds are provable by exhibition: if you can write a $p$ of length $\ell$ such that $U(p) = x$, you have proved $K(x) \le \ell$.

PhysProof uses this concretely. The theorem `K_hasGap_bounded` in `PhysProof/Foundations/AlgorithmicInfo/KolmogorovComplexity.lean` proves $K(\mathtt{hasGap}) \le 95$ by exhibition: the 95-character Brainfuck program that decides gap-hood IS the witness. The proof body is literally `native_decide` on the AST length. This is the sharpest quantitative form of Wheeler's [it from bit](#it-from-bit) that PhysProof currently carries: a physics question with a concrete 95-bit description on its decidable slice.

---

## Physics

### Landauer's principle {#landauer}

Every irreversible bit erasure dissipates at least $k_B T \ln 2$ joules of heat. At room temperature, this is about $3 \times 10^{-21}$ J per bit. The principle links information theory to thermodynamics: every `lake build` of PhysProof dissipates real heat, with a lower bound set by the number of bits erased.

### Bekenstein bound {#bekenstein}

Upper bound on the information $I$ that can be contained in a region of space with radius $R$ and energy $E$: $I \le 2\pi R E / (\hbar c \ln 2)$. Ties information capacity to geometry. PhysProof's `bekenstein_bound` theorem is proved sorry-free and anchors vertex 1 (weak-gravity bound) of the [holographic Triangle](#triangle) alongside Bekenstein-Hawking horizon saturation and the Bousso covariant bound.

### Wightman axioms {#wightman}

A rigorous axiomatization of quantum field theory in terms of operator-valued distributions. Four axioms: Poincaré covariance (W2), spectral condition (W3), local commutativity (W4), and a cyclic vacuum. Proving a Yang-Mills field theory exists and has a mass gap means constructing a Wightman theory on $\mathbb{R}^4$ that satisfies all four.

### PVM (projection-valued measure) {#pvm}

A map from Borel sets to orthogonal projections on a Hilbert space, satisfying $E(A \cup B) = E(A) + E(B)$ for disjoint sets. The mathematical machinery behind the spectral theorem — any self-adjoint operator $T$ decomposes as $T = \int \lambda \, dE(\lambda)$ against its own PVM. Mathlib has the continuous functional calculus but not PVMs directly.

### mass gap {#mass-gap}

The smallest positive eigenvalue $\Delta > 0$ of a Hamiltonian. In Yang-Mills theory, a mass gap means the lightest particle has strictly positive mass — explaining why the nuclear force is short-range. Proving $\Delta > 0$ for quantum Yang-Mills on $\mathbb{R}^4$ is one of the seven Clay Millennium Prize problems.

### spectral gap {#spectral-gap}

Generally: the distance between the smallest eigenvalue of an operator and the next-smallest. For a graph Laplacian it's $\lambda_2$, the smallest *nonzero* eigenvalue, and measures how well-connected the graph is (Cheeger's inequality). The PhysProof dependency graph has its own spectral gap, separate from the Yang-Mills one it formalizes.

### OS reconstruction {#os-reconstruction}

Osterwalder–Schrader (1973): a set of axioms on Euclidean Schwinger functions (reflection positivity + symmetry + regularity) from which one can reconstruct a Wightman quantum field theory by Wick-rotating time. The standard rigorous route from Euclidean path integrals back to Minkowski-signature physics.

### CFC (continuous functional calculus) {#cfc}

For a self-adjoint bounded operator $T$ on a Hilbert space, CFC lets you define $f(T)$ for any continuous function $f : \sigma(T) \to \mathbb{C}$ by $f(T) = \int f(\lambda) \, dE(\lambda)$ — turning the spectrum into a substrate for real analysis. Mathlib has CFC; PhysProof extends it to PVMs for unbounded operators.

### CHSH inequality {#chsh}

Clauser–Horne–Shimony–Holt: a classical bound on correlations between measurements on two particles, $|S| \le 2$. Quantum mechanics can reach $2\sqrt{2}$ (Tsirelson's bound). Experiments violating the classical bound rule out local hidden-variable theories. PhysProof's `BellTheorem.lean` formalizes both bounds sorry-free.

**Try it**: the interactive widget at [/chsh](/chsh) lets you drag the four measurement angles and watch $S$ move between the classical ceiling at 2 and the Tsirelson ceiling at $2\sqrt{2}$.

---

## Graph and information theory

### Laplacian {#laplacian}

For a graph with adjacency matrix $A$ and degree matrix $D$ (diagonal, with $D_{ii} = $ degree of node $i$), the Laplacian is $L = D - A$. Its eigenvalues encode graph structure: number of zero eigenvalues = number of connected components; smallest nonzero eigenvalue ($\lambda_2$) = spectral gap.

### density matrix {#density-matrix}

A positive semidefinite matrix $\rho$ with $\text{tr}(\rho) = 1$, representing a quantum state (pure or mixed). Density matrices generalize state vectors to statistical mixtures. Turning a graph Laplacian into a density matrix via $\rho = L / \text{tr}(L)$ lets you apply quantum-information tools (like von Neumann entropy) to classical graphs.

### von Neumann entropy {#vn-entropy}

$S(\rho) = -\text{tr}(\rho \log \rho)$. The quantum analogue of Shannon entropy, measured in bits (using $\log_2$). For a normalized graph Laplacian, high entropy means the graph's connectivity is spread across many independent modes; low entropy means a few modes dominate (clumpy, brittle structure).

### quantum Darwinism {#quantum-darwinism}

Zurek's account of the quantum-to-classical transition: a fact becomes classical (objective, agreed-upon by many observers) when the environment contains many redundant copies of it. On the PhysProof proof graph, a definition becomes "classical" when many other modules depend on it — the more witnesses, the more load-bearing it is.

### redundancy R {#redundancy}

For a node $v$ in the dependency graph, $R(v) = |\{u : v \in \text{blockedBy}(u)\}|$ — the count of modules that depend on $v$. High $R$ means the node is structurally load-bearing; low $R$ means it's a leaf. Nodes with $R \ge 5$ are called **classical** (in the quantum-Darwinism sense).

### Cheeger inequality {#cheeger}

Connects the spectral gap of a graph Laplacian to its worst-case bottleneck: $\lambda_2 / 2 \le h(G) \le \sqrt{2 \lambda_2}$, where $h(G)$ is the minimum edge-cut ratio. A large spectral gap means no single dependency can cripple the graph. Useful for reasoning about proof-graph resilience.

---

## Data sources

### PDG {#pdg}

The Particle Data Group publishes the *Review of Particle Physics*, the canonical reference for particle masses, widths, branching ratios, and fundamental constants. `ParticleZooTest.lean` encodes PDG 2024 values as formal theorems; the dashboard's "validated" pill checks whether PhysProof's formal bounds clear the real measurements.

### CODATA {#codata}

Committee on Data for Science and Technology — publishes evaluated values of fundamental constants ($c$, $\hbar$, $G$, $k_B$, fine structure constant, etc.) approximately every four years. `FundamentalConstantsTest.lean` encodes CODATA 2022 values and proves, for example, the $3.1\sigma$ shift in the fine structure constant between the 2018 and 2022 tables.

### arXiv {#arxiv}

The preprint server at arxiv.org. Many PhysProof validation files cite an arXiv ID directly — e.g., the Cubitt–Pérez-García–Wolf spectral-gap undecidability result at arXiv:1502.04573 — tying the Lean theorem to the original paper's measurement or bound.

---

## Autopilot & operations

### OTS / Operation Tranquil Stallman {#ots}

The project's named multi-session deliverable plan (established session 468), tracked in `.operation-tranquil-stallman.json`. The OTS *autopilot* (`scripts/ots-autopilot.sh`) is a supervisor loop that, while Mischa is away, picks the next actionable deliverable and — as of session 574 — spawns a fresh headless Claude each iteration (`make ots-start`) to do the actual proof work, pausing itself when cycles stop producing source changes. Before s574 the default path did file-mechanics only and never invoked a Claude, producing phantom cycles.

### phantom cycle {#phantom-cycle}

An autopilot iteration that commits only state-file churn with no change to a source file — no real work landed. The `.ots-phantom-streak` counter escalates after 3 consecutive phantom cycles, setting a pause flag. The 2026-05-27 forensic audit found the loop spinning ~45 phantom cycles/hour around an "empty chair"; the s574 fix makes spawning a real Claude the default.

### build-queue {#build-queue}

The in-house construction backlog (`make build-queue`) of mathematics PhysProof will build itself, per the [charter](#charter). Replaces the older "Mathlib-blocked" framing: a missing piece of infrastructure is a build-queue item to construct here, not an upstream dependency to wait on.

### Yang-Mills Construction Charter {#charter}

The session-397 commitment (`docs/YANG-MILLS-CONSTRUCTION.md`) that PhysProof builds *every* layer of constructive 4-D QFT mathematics in-house — a 15-layer stack — regardless of Mathlib status. Mathlib is a peer, not an upstream.

### Mathlib-debt {#mathlib-debt}

The registry of axioms each tagged with a target PhysProof file, estimated LOC, and a charter layer — the in-house construction each axiom will be discharged against. Surfaced in `#print axioms` and the dashboard axiom ledger.

### axiom-discharge {#axiom-discharge}

Closing a theorem whose body is a single invocation of a named project axiom. Detected by `detect-axiom-discharge.py` and classified as the axiom-discharged proof-kind — kept separate from *genuine*. A capstone discharged this way carries an honest `*_unconditional` witness-depth companion.

### exfalso (vacuous close) {#exfalso}

Closing a goal from a false/unsatisfiable hypothesis (`False` implies anything). It yields no information. Detected by `detect-exfalso-vacuous.py` and classified *vacuous*. Policy: use `exfalso` only on a genuine contradiction.

### supersession {#supersession}

The comprehensive session-start command (`make supersession`): full build + honest-count scan + 23-dimension integrity audit + difficulty recalibration + dashboard regeneration + briefing. Close-out counterpart: `make superend`.

### TestablePrediction {#testable-prediction}

The `Validation/` scaffold that makes a benchmark a theorem: measurement + theoretical bound + machine-checked consistency proof + Popper falsifier + cross-reference. 199 experiments across 61 files (197 pass) ground the formal work against PDG/CODATA. See `docs/VALIDATION-AS-PROOF.md`.

### Tetrahedron {#tetrahedron}

A [Triangle](#triangle) plus a fourth *operational* vertex (an empirical/calibration anchor) playing a distinct role from the three theoretical siblings: Moreva 2014 visibility, GW150914 dynamic formation, Barbero-Immirzi calibration.

---

## Physics & information theory (extended)

### Stone's theorem {#stones-theorem}

The correspondence between self-adjoint operators H and strongly-continuous unitary groups U(t) = exp(−iHt). The bridge from a Hamiltonian to time evolution; backbone of the unbounded-operator library and Wightman reconstruction.

### lattice gauge theory {#lattice-gauge}

Discretizing a gauge field onto a finite lattice (Wilson action), then taking spacing a → 0. The Clay-endorsed constructive route to the mass gap; gauge invariance exact at every spacing, Poincaré covariance recovered in the continuum via OS reconstruction.

### transfer matrix {#transfer-matrix}

The operator evolving a lattice system one time slice; the log-ratio of its two largest eigenvalues is the lattice mass gap. The mechanism behind the proved 2-D SU(N) exact solution (Δ = g²N/2).

### reflection positivity {#reflection-positivity}

The Osterwalder-Schrader axiom (OS3) guaranteeing the reconstructed Hilbert space has a positive-definite inner product — what makes OS reconstruction produce real quantum mechanics.

### cluster expansion / KP criterion {#cluster-expansion}

A convergent polymer expansion of the lattice partition function; the Kotecký-Preiss criterion is the convergence condition. Proves exponential correlation decay (a gap) in the strong-coupling regime.

### renormalization group / asymptotic freedom {#renormalization-group}

Block-spin RG coarse-grains short-distance degrees of freedom; for 4-D Yang-Mills the coupling runs to zero at short distance (asymptotic freedom), making the continuum limit controllable.

### constructor theory {#constructor-theory}

Deutsch & Marletto's reframing of physics around which *tasks* are possible vs impossible. PhysProof restates the mass gap as an impossibility task and distinguishes classical from quantum information media by copyability.

### Brainfuck / BF {#brainfuck}

A minimal 8-symbol Turing-complete language. The 102-character BF gap-detector decides whether a finite spectrum has a gap (K(hasGap) ≤ 95), the concrete witness for [it from bit](#it-from-bit) and A1 of AWARENESS.

### Solomonoff prior {#solomonoff}

The universal prior over computable hypotheses: probability summed over generating programs weighted by 2^(−length). Proved to dominate computable measures; one route to the Born rule.

### Kraft inequality {#kraft}

For any prefix-free code, the sum over codewords of 2^(−length) is ≤ 1. The combinatorial backbone of the algorithmic-probability bounds and Kolmogorov coding arguments.

### Born rule {#born-rule}

The measurement postulate p = |ψ|². Derived here two ways — from algorithmic probability and from Zurek's envariance — connecting probability to information rather than positing it.

### Bell's theorem / Tsirelson bound {#bell-theorem}

No local-hidden-variable model reproduces quantum correlations: LHV obeys CHSH S ≤ 2, QM reaches 2√2 (Tsirelson). Proved sorry-free. Load-bearing for it-from-bit: Wheeler's "bit" is created by measurement, not a pre-existing hidden value.

### pregeometry {#pregeometry}

Wheeler's program: spacetime geometry is emergent from a pre-metric structure ("law without law"). Substrates formalized: causal sets, Regge calculus, spin networks, tensor networks.

### causal set {#causal-set}

Spacetime as a locally-finite partial order; each causal relation is one bit. Continuum geometry recovered via faithful (sprinkling) embedding. Formalized using Mathlib's `LocallyFiniteOrder`.

### Regge calculus {#regge}

Discrete GR on a simplicial complex: curvature concentrated as deficit angles at hinges; the Regge action converges to Einstein-Hilbert under refinement.

### LCQFT {#lcqft}

Locally covariant QFT (Brunetti-Fredenhagen-Verch): a functor Loc → Obs encoding background independence categorically. Extends Haag-Kastler to curved spacetime; first formalization in a proof assistant.

### Wheeler-DeWitt equation {#wheeler-dewitt}

The canonical quantum-gravity constraint HΨ = 0: no external time parameter (the "problem of time"). Minisuperspace version formalized, connected to dimensional emergence.

### Ryu-Takayanagi / holographic entropy {#holographic-entropy}

Boundary entanglement entropy = bulk minimal-surface area / 4G — geometry from entanglement. With the Bousso bound, anchors the Holographic Triangle (shared constant 1/4).

### Bousso bound {#bousso}

The covariant entropy bound: entropy on a light-sheet ≤ its area / 4G. The most general holographic limit; the "covariant" vertex of the Holographic Triangle.

### Barbero-Immirzi parameter {#barbero-immirzi}

A dimensionless LQG constant fixed by matching black-hole entropy to Bekenstein-Hawking. The operational fourth vertex of the Pregeometric Tetrahedron.

### GUT / grand unification {#gut}

The Standard Model gauge group embeds into a simple group, SU(5) → Spin(10), one spinor per generation. PhysProof formalizes embeddings, anomaly cancellation, symmetry breaking, coupling unification.

### anomaly cancellation {#anomaly}

A chiral gauge theory is consistent only if its anomalies sum to zero. That the Standard Model's anomalies cancel per generation is proved in the GUT track.

### Lean4Lean {#lean4lean}

Carneiro 2024's Lean-4-kernel-in-Lean, proved correct. Anchors the bootstrap's trust: the checker verifying PhysProof is itself machine-verified. PhysProof runs `lean4checker` (its frontend) every session.

### digital-physics bootstrap {#bootstrap}

The self-referential capstone: the proof that physics is computation is itself a physical computation (the kernel type-checking it is a physical process whose spectral properties are BF-computable). `universe_is_typechecker` is proved zero-sorry.

---

*This glossary is edited alongside the dashboard. If a term on a stat modal isn't here, that's a bug — open an issue.*

*Last updated:
<!-- AUTO-STATE:session -->
575
<!-- /AUTO-STATE:session -->
(refilled by `scripts/update-doc-state.py` on every `make end`).*
