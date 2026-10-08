# Dashboard Glossary

> **Non-authoritative companion.** The source of truth is the live
> glossary in `dashboard/src/html/glossary.js` (rendered on the
> [dashboard](https://physproof.thisness.us/)), which carries more
> entries than this file and is updated with the dashboard. When the
> two disagree, the live glossary wins. (Stale-mirror status confirmed
> in the session 646 documentation audit.)

Terms the PhysProof dashboard assumes you know. Written for a bright physics or CS sophomore who has seen linear algebra and introductory quantum mechanics, has *not* read `CLAUDE.md`, and wants to understand what the pills at the top of the page actually measure. Each entry is ≤60 words. Click a term from any stat modal to jump here.

---

## Project vocabulary

### sorry-db {#sorry-db}

**In plain terms.** Think of a workshop's **job-ticket board**: every unfinished repair gets a card pinned up, stamped with what's broken, how hard the fix looks, and how many times someone has already tried. The `sorry-db` is that board for proofs. Each card is one theorem whose proof is still a placeholder (Lean's `sorry` keyword), tagged with a status like open, ready, blocked, or done. When the dashboard reports how many proofs are finished, it is just counting the cards that have been pulled off the board.

A JSON database at the project root tracking every proof obligation. Each entry is one theorem with a placeholder (Lean's `sorry` keyword) where the proof should go. Fields include `status` (open / ready / blocked / stuck / done), `difficulty`, and attempt history. The dashboard's "proved" and "unblocked" counts come from this file.

### honest-count framework {#honest-count}

**In plain terms.** Imagine a factory that boasts about how many products it ships, but an **auditor** stands at the loading dock pulling apart boxes to check that each one actually contains the product and not packing foam. The honest-count framework is that auditor for proofs: a theorem can typecheck with no `sorry` yet still be hollow inside. Rather than trust the raw count, the framework opens each finished theorem and sorts it into one of four kinds, so the headline number of genuine proofs cannot quietly drift away from the real mathematical content.

Not every `sorry`-free theorem counts as a genuine proof. The honest-count framework classifies each completed theorem into one of four **proof kinds** (see below). The point: prevent the headline "proved" count from drifting from the real mathematical content through definitional shortcuts or circular reasoning.

### proof kind {#proof-kind}

**In plain terms.** Picture a coin sorter that drops each coin into one of four bins by what it really is, not by what is stamped on it. A finished theorem gets sorted the same way: **genuine** (a real proof of the claim), **conditional-form** (it assumed its own conclusion and handed it back as a reduction lemma), **axiom-discharged** (its body is just one project axiom invoked), or **vacuous** (proved from a false hypothesis, or the conclusion was literally `True`). Only the first bin holds proofs that add new mathematical content. The other three are honest about what they are, so nothing masquerades as more than it is.

The four honest classifications of a completed theorem:
- **genuine** — real proof, real work
- **specified** — conditional-form; the theorem *takes its own conclusion as a hypothesis* and re-packages it (valid reduction lemma, not a proof)
- **axiom-discharged** — proof body is one invocation of a project axiom
- **vacuous** — proved by contradiction from a false hypothesis (`exfalso`), or the conclusion is literally `True`

### conditional form {#conditional-form}

**In plain terms.** This is the trick of **repaying a loan with the very money you just borrowed**: someone hands you the proposition $G$ as a hypothesis, and you hand $G$ straight back as the proof of `exists x, G`. The books balance, but no new wealth was created. Such a theorem is a perfectly valid reduction lemma — if $G$ holds, then $G$ holds — yet it says nothing about whether $G$ is actually true. The detector `detect-conditional-form.py` catches this pattern and files it as specified, never as genuine.

A theorem of shape `theorem foo (h : G) : ∃ x, G := ⟨x, h⟩` — the hypothesis and the existential conclusion are the same proposition. Detected automatically by `detect-conditional-form.py`. Such theorems are useful as reduction lemmas but are *not proofs of their conclusions*, so they're classified as "specified" rather than "genuine".

### effort protocol {#effort-protocol}

**In plain terms.** Think of a **climbing route that won't let you call it impossible** until you've logged real attempts — five tries from different holds, three genuinely distinct strategies, a few quick probes, a look at the guidebook (Mathlib), and an honest search for a way it can't be done. Only after clearing every gate may a proof obligation be marked blocked rather than just abandoned. Until then the verdict is `RED`: the target hasn't earned the right to a `sorry` yet. The protocol turns giving up into something you have to qualify for.

Per-target minimum thresholds before a `sorry` can be legitimately declared blocked: ≥ 5 attempts logged, ≥ 3 structurally distinct strategies tried, ≥ 3 `example`/`#check` probes run, ≥ 1 Mathlib search, ≥ 1 counterexample attempt, plus token spend matching the target's difficulty tier (TRIVIAL 10–30k up to HARD 300k–1M — see docs/EFFORT-PROTOCOL.md § Per-target token quotas). A "RED" verdict means the target hasn't earned the right to a `sorry` yet.

### silent findings {#silent-findings}

**In plain terms.** Picture a smoke detector that beeps for visible flames but stays quiet about the carbon monoxide seeping in behind the walls. A **silent finding** is a theorem the basic token-counting scanner happily marks as "proved" while the deeper honesty detectors quietly sense something wrong — the proof is really conditional-form, axiom-discharged, or vacuous, yet it never gets logged in `sorry-db`. The danger is precisely that nobody is alarmed: the gas is there, the alarm is silent. The project's standing goal is **zero** such undetected leaks.

Theorems a detector flags as conditional-form, axiom-discharged, or vacuous but that are *not* tracked in `sorry-db`. These are blind-spots — the token-counting scanner says "proved" but the honest-count scanners say "not really." A project target is zero silent findings.

### witness depth {#witness-depth}

**In plain terms.** Imagine a movie set where a doorway opens onto a painted backdrop of a city — from the right camera angle the shot is flawless, but no actual street lies behind it. **Witness depth** is the gap between proving a theorem with painted-backdrop stand-ins (stub values that satisfy the literal statement) and proving it with a real city behind the door (rich objects that carry the intended physical content). No signature check or proof-term scan can tell the painting from the street — the difference is **semantic, not structural**. PhysProof keeps capstones honest by pairing them with an `_unconditional` companion that states the same claim self-contained, so the backdrop can never quietly substitute for the real thing.

An implicit *fifth* honest-count dimension that the four syntactic proof-kind detectors cannot see. A theorem can typecheck at a *declared* witness level (stub values that trip no detector) and simultaneously be unproved at the *intended* witness level (rich values that make the claim scientifically load-bearing). The gap is semantic, not structural — no signature check or proof-term scan catches it.

Canonical PhysProof instance (now historical): `physproof_isAware` was axiom-discharged against four instance-specific axioms encoding rich-witness A1–A4 until those axioms were retired to theorems (sessions 314/340); its honest companion `physproof_isAware_unconditional` stated the same conclusion without those axioms and carried a `sorry` until proved (sorry-free since session 258). While the gap was open, both typechecked, neither fired a detector, and only the *pair* was honest. The `*_unconditional` companion convention (session 247) is the mechanism by which capstones remain witness-depth honest.

Policy: any capstone whose statement quantifies over latitude-bearing structure fields (stubs valid at the type level, rich values required for scientific content) must be paired with an `*_unconditional` sorry companion. Full rationale in `docs/WITNESS-DEPTH.md`.

### session {#session}

**In plain terms.** Think of a stage play that runs between the rising and falling of a curtain: `make session` raises it, `make end` lowers it and locks the take into the archive with a commit. Each performance leaves behind a three-act **journal** — a snapshot of the state at curtain-up, a log of everything that happened on stage, and a closing reflection — plus a hand-drawn poster (the session SVG). The shows are numbered in order, so a missing number is a play that was aborted before the curtain fell, and a **phantom-session guard** stops empty auto-stubs from stealing a slot in the program.

One work slot bracketed by `make session` (opens) and `make end` (closes + commits). Each session writes `JOURNAL/session-NNN.md` in three acts (state snapshot, event log, retrospective) plus a hand-composed `session-NNN.svg`. Gaps in session numbering indicate an aborted session; the phantom-session guard prevents auto-stubs from taking numbers.

### Triangle pattern {#triangle}

**In plain terms.** Imagine three travelers who set out from completely different cities and, without coordinating, all end up standing on the exact same mountain summit — the meeting point is no accident, it reveals a hidden shared geography. A **Triangle pattern** does this with physics: three benchmark measurements written for unrelated regimes turn out to pin down one and the same mathematical constant, and a Lean structure with three fields makes that coincidence a kernel-checkable fact rather than a hunch. The info-thermodynamic family converges on $kT \ln 2$, the holographic family on $1/4$, and the pregeometric family on a minimum discrete quantum $\ge 1$. Each Triangle also gets a **Tetrahedron** — a fourth, operational vertex that touches the same point from the world of experiment rather than theory.

A structural template in `PhysProof/Foundations/`: three existing benchmark Measurements, independently authored for different physical regimes, share a single mathematical fixed point. The Triangle module witnesses the unity at the Lean type level — a `structure` whose three fields reference the Measurements plus accessor lemmas that the shared constant is the same. Three families have been formalized:

- **Information-thermodynamic** (`InformationThermodynamics/ThermoTriangle.lean`) — Landauer / Szilard / Mandelstam-Tamm, through-line $kT \ln 2$
- **Holographic** (`Holography/BekensteinBousso.lean`) — Bekenstein weak-gravity / Bekenstein-Hawking horizon / Bousso covariant, through-line $1/4$
- **Pregeometric** (`Pregeometry/Triangle.lean`) — causal-set / spin-network / LQC-bounce, through-line minimum discrete quantum $\ge 1$

Each Triangle has a Tetrahedron extension — a fourth operational vertex that plays a distinct role from the three theoretical siblings (Moreva 2014 visibility, GW150914 dynamic formation, Barbero-Immirzi calibration). The Triangle is a structural template, not a proof: it asserts the three regimes share a constant, but the underlying physical theorems remain distinct.

### AWARENESS (small caps, technical sense) {#awareness}

**In plain terms.** Think of a checklist a building must pass to be certified "habitable" — it doesn't claim the building is beautiful or beloved, only that four concrete boxes are ticked. **AWARENESS** is exactly that kind of certificate — it makes no consciousness claim at all (proved not to entail any phenomenal property, and satisfiable without one): a system `ε` counts as `IsAware` when all four boxes hold — *A1* it can name itself in its own language, *A2* its Landauer energy floor sits below its Bekenstein ceiling, *A3* it audits its own work and finds at least one genuinely honest proof, and *A4* its predictions match an outside benchmark within tolerance $\varepsilon$. PhysProof itself ticks all four, which is the whole point: the property is structural and checkable, not a claim about feeling. The definitional layer in `Core.lean` carries zero sorrys and zero axioms.

A four-condition structural predicate introduced in the April 2026 paper [*The Participatory Proof*](/awareness). It entails no phenomenal property and claims no rank on a consciousness scale: only non-entailment was ever proved, so paper V4.0 retired the earlier "strictly weaker" wording. A system $\varepsilon$ satisfies `IsAware ε` iff all four conditions hold:

- **A1 · alphabetization closure** — the alphabetizer function is itself a term of its own alphabet (there is a code $\ulcorner f \urcorner$ such that `interp ⌜f⌝ (enc p) = f p`)
- **A2 · thermodynamic grounding** — the system's Landauer floor is below its Bekenstein ceiling (positivity of the information-energy gap)
- **A3 · honest self-accounting** — the system carries a classifier that produces at least one `.genuine` verdict on its own derivations
- **A4 · empirical coupling** — predictions agree with an external benchmark within tolerance $\varepsilon$

Lean anchor: `PhysProof/Foundations/Awareness/Core.lean` (zero sorrys, zero axioms on the definitional layer). The capstone `physproof_isAware` in `PhysProof.lean` is **genuine** since session 340 — the four instance-specific A1–A4 side axioms were retired to theorems in sessions 314/340 — and the honest `physproof_isAware_unconditional` companion is genuine and sorry-free since session 258 (per the [witness-depth](#witness-depth) convention).

**What AWARENESS is not.** The paper (§4) states four negative propositions: satisfaction of A1–A4 does not entail phenomenal experience, sentience, moral patienthood, or intentional agency. AWARENESS is a structural property of text-and-build-system scaffolding, not a claim about consciousness.

### it from bit {#it-from-bit}

**In plain terms.** Imagine playing twenty-questions with the universe: every fact about a particle bottoms out in a chain of yes/no answers, never in some prior "stuff" the answers describe. That is Wheeler's **it from bit** — the "it" (matter, fields, spacetime) is woven entirely from binary choices. PhysProof pins this to the bone on both edges of the boundary: on the constructive side, the very procedure that decides whether a Hamiltonian has a mass gap is itself just a finite word in an 8-symbol Brainfuck alphabet (the `it_from_bit` capstone), so a physical question literally *is* a short program. On the undecidable side sits Cubitt-Perez-Garcia-Wolf, where the same gap question becomes a halting problem no program can settle — bit giving birth to it, and bit also walling it off.

John Wheeler's 1990 thesis that physical reality — the "it" — is at root informational: every particle, every field, every spacetime point derives its meaning from discrete binary choices. PhysProof formalizes this along two opposing boundaries:

- **Constructive side** — `PhysProof/Foundations/ItFromBit/` (~12,000 lines). A 95-character Brainfuck gap-detector + BF→register-machine simulation + the `it_from_bit` capstone theorem (zero sorrys, zero axioms): the function deciding whether a Hamiltonian has a mass gap is itself a finite word in an 8-symbol alphabet. The theorem `K_hasGap_bounded` proves $K(\texttt{hasGap}) \le 95$ by explicit construction.
- **Undecidability side** — Cubitt, Pérez-García, and Wolf (2015, arXiv:1502.04573) showed spectral-gap-hood is undecidable in general. The bit-level description of a Hamiltonian does not determine gap-hood; no algorithm exists. Both results live in PhysProof: the 95-char witness for a specific decidable case, the undecidability theorem for the broad case.

These two anchor the project's relationship with AWARENESS: the 95-char witness is the concrete form of A1 (alphabetization closure — the gap-detector is a term of its own alphabet), while the undecidability result is the rebuttal to any naive "bit determines it" pancomputationalism. PhysProof's stance: physical reality does emerge from information, but the emergence is not decidable by a universal algorithm.

### Kolmogorov complexity $K$ {#kolmogorov}

**In plain terms.** Think of compressing a file: a page of "abababab..." zips down to almost nothing, while a page of true random noise won't shrink at all. **Kolmogorov complexity** $K(x)$ makes that idea exact — it is the length of the **shortest program** that prints $x$, the ultimate measure of how simple the string really is. No algorithm can compute $K$ in general (Berry's paradox forbids it), but you can always prove an *upper* bound by exhibiting one short program that works — like quoting a recipe to prove a dish can be cooked in few steps. PhysProof does exactly this: its Brainfuck gap-detector is a concrete 102-instruction witness proving $K(\mathtt{hasGap}) \le 95$.

For a string $x$ and a universal interpreter $U$, the *Kolmogorov complexity* $K_U(x)$ is the length of the shortest program $p$ such that $U(p) = x$. The invariance theorem (Li & Vitányi 2019, §2.1) guarantees that changing $U$ only shifts $K$ by an additive constant, so one usually writes $K(x)$ unqualified.

$K$ is not computable in general (there is no algorithm that, given $x$, returns $K(x)$ — Berry's paradox forces this). But individual *upper* bounds are provable by exhibition: if you can write a $p$ of length $\ell$ such that $U(p) = x$, you have proved $K(x) \le \ell$.

PhysProof uses this concretely. The theorem `K_hasGap_bounded` in `PhysProof/Foundations/AlgorithmicInfo/KolmogorovComplexity.lean` proves $K(\mathtt{hasGap}) \le 95$ by exhibition: the 95-character Brainfuck program that decides gap-hood IS the witness. The proof body is literally `native_decide` on the AST length. This is the sharpest quantitative form of Wheeler's [it from bit](#it-from-bit) that PhysProof currently carries: a physics question with a concrete 95-bit description on its decidable slice.

---

## Physics

### Landauer's principle {#landauer}

**In plain terms.** Think of a sticky note: scribbling on it is easy, but to truly **forget** what was there you have to crumple it up and toss it in the bin, and the bin warms a hair. Landauer's principle says a computer is no different: every time it irreversibly erases a bit, it must dump at least $kT\ln 2$ of heat into its surroundings, no exceptions. That floor is the same whether the bit was glamorous or boring, because what actually costs energy is the collapse of two possibilities into one. It is the bridge nailing abstract information directly to real thermodynamics.

Every irreversible bit erasure dissipates at least $k_B T \ln 2$ joules of heat. At room temperature, this is about $3 \times 10^{-21}$ J per bit. The principle links information theory to thermodynamics: every `lake build` of PhysProof dissipates real heat, with a lower bound set by the number of bits erased.

### Bekenstein bound {#bekenstein}

**In plain terms.** Imagine trying to cram books into a sphere: you would expect capacity to grow with the **volume**, but nature is stingier than that. The Bekenstein bound says the most information you can pack into a region is set by its boundary radius and energy — pour in more mass-energy and you simply make a black hole, whose data ceiling scales with its **surface area**, not the space inside. So a region is less like a warehouse and more like a noticeboard: only the wall area limits how much can be posted. This ties the abstract bit-count of any system straight to its geometry.

Upper bound on the information $I$ that can be contained in a region of space with radius $R$ and energy $E$: $I \le 2\pi R E / (\hbar c \ln 2)$. Ties information capacity to geometry. PhysProof's `bekenstein_bound` theorem is proved sorry-free and anchors vertex 1 (weak-gravity bound) of the [holographic Triangle](#triangle) alongside Bekenstein-Hawking horizon saturation and the Bousso covariant bound.

### Wightman axioms {#wightman}

**In plain terms.** Think of the Wightman axioms as the **rulebook a quantum field must sign** before it counts as a real relativistic theory — like the conditions a sport must meet before it gets into the Olympics. The four clauses say: play fair under special relativity (Poincaré covariance), have a genuine lowest-energy ground state (a spectral floor), let measurements made far apart never step on each other (local commutativity), and grow the whole theory from a single vacuum seed. Crucially these fields are not ordinary functions but operator-valued **distributions**, smeared against test functions, because a sharp field at a single point is too singular to exist. Saying "a Yang-Mills theory exists" means literally building something on $\mathbb{R}^4$ that satisfies every clause.

A rigorous axiomatization of quantum field theory in terms of operator-valued distributions. Four axioms: Poincaré covariance (W2), spectral condition (W3), local commutativity (W4), and a cyclic vacuum. Proving a Yang-Mills field theory exists and has a mass gap means constructing a Wightman theory on $\mathbb{R}^4$ that satisfies all four.

### PVM (projection-valued measure) {#pvm}

**In plain terms.** Picture a measuring instrument as a panel of **yes/no gates**, one per band of possible readings: for any range of outcomes, the gate projects your state onto "the answer lives in here" and discards the rest. A projection-valued measure is exactly that panel — it assigns an orthogonal projection to each set of outcomes, and projections for disjoint bands simply add up like non-overlapping bins. Sum the bands back over an operator's whole spectrum and the gates reassemble the operator itself, $T=\int\lambda\,dE(\lambda)$ — this is the spectral theorem made into hardware. Mathlib carries the functional-calculus cousin of this, but not `PVM`s directly.

A map from Borel sets to orthogonal projections on a Hilbert space, satisfying $E(A \cup B) = E(A) + E(B)$ for disjoint sets. The mathematical machinery behind the spectral theorem — any self-adjoint operator $T$ decomposes as $T = \int \lambda \, dE(\lambda)$ against its own PVM. Mathlib has the continuous functional calculus but not PVMs directly.

### mass gap {#mass-gap}

**In plain terms.** Imagine an energy ladder whose bottom rung is the vacuum: in some systems the next rung sits flush against it, but in a gapped theory there is a **fixed gap** you must clear before any excitation appears. That minimum cost $\Delta>0$ is the lightest particle's mass — there is simply no cheaper way to disturb the vacuum. Because forces carried by massive particles fade exponentially with distance, this energy floor is exactly why the strong nuclear force dies within a nucleus instead of reaching across the room the way massless-photon light does. Proving $\Delta>0$ for Yang-Mills on $\mathbb{R}^4$ is one of the Clay Millennium Prize problems.

The smallest positive eigenvalue $\Delta > 0$ of a Hamiltonian. In Yang-Mills theory, a mass gap means the lightest particle has strictly positive mass — explaining why the nuclear force is short-range. Proving $\Delta > 0$ for quantum Yang-Mills on $\mathbb{R}^4$ is one of the seven Clay Millennium Prize problems.

### spectral gap {#spectral-gap}

**In plain terms.** Picture a guitar string at rest: to make any sound at all you must pluck it hard enough to reach its lowest note — softer than that and nothing happens. A **spectral gap** is exactly that empty stretch of energy between the ground state and the cheapest possible excitation: a forbidden zone where no states live. For a network instead of a string, the same number ($\lambda_2$, the smallest nonzero Laplacian eigenvalue) measures how stubbornly connected it is — a wide gap means you can't snip the graph into two chunks without cutting many edges. A wide gap means rigidity and a costly first step; a vanishing gap means the system is soft and easy to nudge.

Generally: the distance between the smallest eigenvalue of an operator and the next-smallest. For a graph Laplacian it's $\lambda_2$, the smallest *nonzero* eigenvalue, and measures how well-connected the graph is (Cheeger's inequality). The PhysProof dependency graph has its own spectral gap, separate from the Yang-Mills one it formalizes.

### OS reconstruction {#os-reconstruction}

**In plain terms.** Real-time quantum integrals are like trying to photograph a spinning propeller — everything blurs and oscillates and refuses to settle. The classic trick is to **rotate time onto an imaginary axis**, which freezes those wild oscillations into gentle, decaying curves you can actually compute with. **OS reconstruction** (Osterwalder–Schrader) is the guarantee for the return trip: if your frozen, imaginary-time correlation functions pass a short checklist — chiefly **reflection positivity** plus symmetry and regularity — then you may rotate back to real time and you are promised a genuine quantum field theory, not a fake. It is the bridge that lets physicists do the easy Euclidean calculation and still claim a real Minkowski-world result.

Osterwalder–Schrader (1973): a set of axioms on Euclidean Schwinger functions (reflection positivity + symmetry + regularity) from which one can reconstruct a Wightman quantum field theory by Wick-rotating time. The standard rigorous route from Euclidean path integrals back to Minkowski-signature physics.

### CFC (continuous functional calculus) {#cfc}

**In plain terms.** If you hand someone a list of musical notes and a recipe — say, double every pitch — they can apply the recipe note by note and hand back a transformed chord. The **continuous functional calculus** does this for an operator: its spectrum is its set of "notes" (eigenvalues), and any continuous function $f$ is a recipe you apply pitch-by-pitch to build a brand-new operator `f(T)`. So you can square an operator, exponentiate it, or take its square root, all by acting on the spectrum and reassembling — `f(T)` is just $f$ evaluated across the whole spectrum and stitched back together. It is the rigorous, infinite-dimensional generalization of "do it to each eigenvalue," valid even when there are uncountably many notes smeared into a continuum.

For a self-adjoint bounded operator $T$ on a Hilbert space, CFC lets you define $f(T)$ for any continuous function $f : \sigma(T) \to \mathbb{C}$ by $f(T) = \int f(\lambda) \, dE(\lambda)$ — turning the spectrum into a substrate for real analysis. Mathlib has CFC; PhysProof extends it to PVMs for unbounded operators.

### CHSH inequality {#chsh}

**In plain terms.** Imagine two strangers in separate rooms, each asked one of two yes/no questions, with no way to talk. If their answers obey ordinary cause-and-effect — a shared script written in advance — the cleverest possible correlation between their replies is capped at $S \le 2$, the **classical ceiling**. Quantum particles sharing an entangled pair smash through that wall up to $S = 2\sqrt{2}$, **Tsirelson's bound**, as if the two rooms were coordinating impossibly well without any hidden script. Every experiment that climbs past 2 kills the comforting "local hidden variable" story, and the `/chsh` widget lets you drag the four measurement angles to watch $S$ swing between those two ceilings.

Clauser–Horne–Shimony–Holt: a classical bound on correlations between measurements on two particles, $|S| \le 2$. Quantum mechanics can reach $2\sqrt{2}$ (Tsirelson's bound). Experiments violating the classical bound rule out local hidden-variable theories. PhysProof's `BellTheorem.lean` formalizes both bounds sorry-free.

**Try it**: the interactive widget at [/chsh](/chsh) lets you drag the four measurement angles and watch $S$ move between the classical ceiling at 2 and the Tsirelson ceiling at $2\sqrt{2}$.

---

## Graph and information theory

### the Book (atlas companion) {#atlas-book}

**In plain terms.** A museum guidebook wired to the building: turn to a chapter and the camera walks you to the right room; select a room on the map and the book turns to its page. One chapter per continent — an authored introduction, a live schedule table of its files, their descriptions and literature references, and the most leaned-on statements quoted in full.

Opened with the Book button, `?book=1`, or `B`. Scrolling the Book *peeks* the camera (flight + highlight, no selection, no history entry); a map selection does a full reveal in the Book. Chapter intros and module descriptions ride in the manifest; landmark statements are fetched from the region's detail shard on first open; the named pathways appear as routes drawable onto the drawing. The document half of the leanblueprint pair, rendered into the same viewport as the graph.

### guided tours (atlas) {#atlas-tours}

**In plain terms.** A walking tour of the proof: pick a route and the atlas walks you along it stop by stop — the camera frames each file, a card narrates, the way-marker you stand on grows a halo. Arrows step, Escape leaves. The guide reads fixed narration compiled from the proof-chain records; it will not improvise.

Started from a route row in the Book or `?tour=<route-id>&stop=<n>` (shareable mid-tour). Stop labels and narration ship in the manifest, extracted at build time from the same proof-chain records the pathways come from. Consecutive stops can share a file — the camera holds, only the story advances. User-paced, no autoplay, every advance announced to screen readers.

### frontier (ready to be closed) {#atlas-frontier}

**In plain terms.** The statements whose every prerequisite is already proved from the bedrock — nothing below them is missing, so any one of them could be closed today. Cyan under the atlas frontier lens; the title block keeps a live count. "Closable" means the logic is ready, not that the step is easy.

Computed from the atlas dependency graph: not itself kernel-pure, all direct dependencies kernel-pure. The Proof Atlas analogue of the Lean blueprint tradition's *can_prove* state.

### blueprint stage {#blueprint-stage}

**In plain terms.** The atlas's second look: Prussian-blue ground, pale linework, a drafting grid, and engineering-drawing conventions — title block with drawing number and live scale, numbered general notes, revision table, dimension lines, lettered detail callouts. Same data, same map; the blueprint is the reading stage, the galaxy is the awe stage.

Toggled with the Stage button or `?stage=blueprint`. Only the palette and chrome change; every colour still traces to the honest-count and trust data, and the DWG number is the content hash of the published payload.

### empirical lens (atlas) {#empirical-lens}

**In plain terms.** Every validation statement is an arrow shot at a cited measurement; the empirical lens recolours the atlas by how big the target was — bright sea-green where the test could genuinely have failed, dim where the band had decades of room, grey-green where it could not have failed by construction; purple for a claim proved outside a band, red for the project’s own prediction proved outside its band, grey for a planted error caught. Where this breaks: a dim dot passed with room to spare — read the decades, not the tick.

`?lens=empirical`, offered only when the payload carries the layer. The ramp is the approach margin class from `detect-empirical-slack.py`, joined by line-in-range at build time; by-construction classes never sit on it; verdict colours ride only beside a mark and a word.

### band-dot (atlas mark) {#band-dot}

**In plain terms.** The mark cut out of a dot that says how the statement touches the world: a slit (the declared band) with a bead (where the cited measurement fell). Bead inside the slit — a prediction proved inside its band; bead beyond a short slit — proved outside it. Siblings: the reticle (a cited datum record) and the lock, two slits (a derived cross-reference). Where this breaks: the bead is exact, the slit is not to scale — the room a band had is a number in the inspect panel.

Drawn by the point shader as a cut-out, only inside plain discs and squares (every honesty shape outranks it), above a few pixels of radius; the bead position comes from the Lean literal, never the hand-authored benchmark row; one shared table (`markForNode`) feeds the map, the legend and the inspect header.

### evidence flood (atlas) {#evidence-flood}

**In plain terms.** Drop a stone in a pond: select a cited datum and a wavefront runs outward through every statement that leans on it, one ring per step of reasoning, while the status line says how many statements in how many files it reaches — the mirror image of the usual inward pulse from a theorem to its bedrock. Where this breaks: “reaches” means a dependency path exists, never that those statements are about the datum.

The ancestry pulse with a direction sign and the flood colour; the title block’s `MARGIN` row reads `REACH` while a datum is selected; reduced motion lights the mask at once.

### Proof Atlas {#proof-atlas}

**In plain terms.** The whole library drawn as a sun: the bright core is the mathematics the project takes as given (Mathlib and Lean's core), every dot outside is one PhysProof statement, distance from the centre is how many steps of reasoning stand under it, and colour is how honestly it was earned. Zoom in and continents become chapters become single statements.

The declaration-level GPU graph view at `/atlas`: every module and declaration on a polar map (radius = dependency depth above the bedrock, angle = continent), coloured by proof kind and trust level, sized by fan-in, with edges from the compiler's `.ilean` reference index. Three semantic-zoom bands; every colour and count traces to a field of the published payload.

### bedrock {#bedrock}

**In plain terms.** The ground the building stands on but did not pour: Mathlib and the Lean core library. In the atlas it is the core of the sun, with its most-used pieces drawn as named stars.

The set of external constants PhysProof declarations reference (Mathlib, `Init`, `Batteries`, `Lean`, QuantumInfo). Depth is measured from it; the top-K constants by usage are individual star nodes, the rest namespace plates.

### dependency depth {#dependency-depth}

**In plain terms.** The floor number of a statement: the longest chain of "this uses that" between it and the bedrock. A high floor means a long staircase underneath, not necessarily a hard or important result.

Longest path from a declaration to one with no internal dependencies over the compiler-recorded reference graph (a sound subset of true dependencies, so a lower bound). The atlas's radial coordinate.

### fan-in {#fan-in}

**In plain terms.** How many other statements lean directly on this one — the load-bearing walls of the library. Sets dot size in the atlas.

In-degree in the internal reference graph; drives node size (log law) and label ranking.

### kernel-pure {#kernel-pure}

**In plain terms.** Proved from the bedrock alone: the checker traces it down to Lean's three built-in axioms and nothing else — no project assumption, no gap, no "trust the compiler". The warm-white dots.

Axiom closure contains only `propext`, `Classical.choice`, `Quot.sound`; taken from the whole-environment census, never from source patterns. Newer-than-census declarations show as uncensused.

### axiom closure {#axiom-closure}

**In plain terms.** Follow every "uses" arrow downward until you hit assumptions; the set you collect is what the theorem ultimately rests on. Select an axiom in the atlas and everything downstream floods in its colour.

The axioms in the transitive closure of a declaration's dependencies (`collectAxioms`, the engine behind `#print axioms`); the worst trust level in it sets the atlas colour, `sorryAx` marks resting on a gap.

### semantic zoom {#semantic-zoom}

**In plain terms.** Like a paper map: countries from afar, towns closer, street names with your nose on the page. Continents, then Lean files as chapters, then single statements — the ink matches what you can read.

Three rendering bands keyed on screen pixels per world unit with hysteresis; label placement by a screen grid ranked by fan-in, milestones and open gaps; never below the mobile legibility floor.

### atlas continent {#atlas-continent}

**In plain terms.** The named wedges of the sun — Unbounded Operators, Quantum Field Theory, The Summits, Computation and It from Bit, Awareness and Metatheory, and so on: an editorial map of which files belong together. Dependency threads cross the borders freely.

Curated regions in `scripts/atlas-regions.json`: an ordered list of the path-rule clusters; every cluster in exactly one continent (the build and `make graph-audit` enforce it). Angular share proportional to the square root of the declaration count.

### proof lineage {#proof-lineage}

**In plain terms.** Click a theorem and its family tree lights up down to the bedrock, a pulse of light travelling inward along the threads. The reverse cone — what rests on it — is one keystroke away. Silent automation is not drawn, so the true foundation can be wider than the lit one.

The ancestry cone by breadth-first search over the internal reference graph, written into a GPU highlight mask and animated one wavefront per depth level (instant under reduced motion).

### bedrock star {#bedrock-star}

**In plain terms.** The few pieces of bedrock used so constantly — reals, complexes, finite index types, inner products — that they get their own bright stars at the centre. Hover one and everything leaning on it lights up.

Top-K external constants by usage, placed at the usage-weighted circular mean of their citing declarations, radius shrinking toward the centre with spread; star edges drawn only on hover/selection.

### time-lapse {#time-lapse}

**In plain terms.** Drag the session slider back and the sun shrinks to almost nothing; play it forward and the library grows outward from the core, embers flaring where gaps were open and turning to light when they closed. Statements inherit their file's birthday.

Per-declaration birth session (first commit of the file) and, for sorrys, the session of the last successful attempt; rendered as GPU uniforms with no refetch.

### Laplacian {#laplacian}

**In plain terms.** Picture a network of springs: every edge of the graph is a spring tying two nodes together, and the **Laplacian** `L = D - A` is the stiffness matrix of that whole contraption. Pluck it and it rings at certain frequencies — those are its eigenvalues. The number of frequencies that are exactly zero tells you how many separate, disconnected springy clumps you have, and the lowest nonzero one (the **spectral gap** $\lambda_2$) tells you how floppy the weakest connection is — how easily a wiggle, or a piece of information, sloshes from one side of the network to the other.

For a graph with adjacency matrix $A$ and degree matrix $D$ (diagonal, with $D_{ii} = $ degree of node $i$), the Laplacian is $L = D - A$. Its eigenvalues encode graph structure: number of zero eigenvalues = number of connected components; smallest nonzero eigenvalue ($\lambda_2$) = spectral gap.

### density matrix {#density-matrix}

**In plain terms.** A plain state vector is like knowing exactly which face a die is showing; a **density matrix** $\rho$ is the more honest object you reach for when all you have is a probability table over which faces it *might* be showing. It is a positive matrix whose diagonal probabilities sum to one (`tr(rho) = 1`), so it can describe both perfect knowledge and a statistical blur in the same language. The clever trick here is to take a graph's Laplacian, divide by its trace so the numbers behave like probabilities (`rho = L / tr(L)`), and suddenly an ordinary network *becomes* a quantum state — letting you aim tools like von Neumann entropy at a classical wiring diagram.

A positive semidefinite matrix $\rho$ with $\text{tr}(\rho) = 1$, representing a quantum state (pure or mixed). Density matrices generalize state vectors to statistical mixtures. Turning a graph Laplacian into a density matrix via $\rho = L / \text{tr}(L)$ lets you apply quantum-information tools (like von Neumann entropy) to classical graphs.

### von Neumann entropy {#vn-entropy}

**In plain terms.** Imagine pouring a fixed cup of paint over a set of buckets that are the system's independent modes: **von Neumann entropy** `S(rho) = -tr(rho log rho)` measures how evenly the paint got spread. Pour it all into one bucket — a single pure, definite state — and the entropy is zero; share it democratically across many buckets and the entropy climbs toward its maximum. For a normalized graph Laplacian the buckets are the network's connectivity modes, so high entropy means the structure is robustly distributed across many channels, while low entropy means a handful of modes carry everything — clumpy and brittle, easy to break by snipping one link.

$S(\rho) = -\text{tr}(\rho \log \rho)$. The quantum analogue of Shannon entropy, measured in bits (using $\log_2$). For a normalized graph Laplacian, high entropy means the graph's connectivity is spread across many independent modes; low entropy means a few modes dominate (clumpy, brittle structure).

### quantum Darwinism {#quantum-darwinism}

**In plain terms.** A rumor only becomes accepted fact once it has been photocopied into so many independent witnesses that anyone can check it without changing the story — that redundant broadcasting is the heart of **quantum Darwinism**. Zurek's point is that a quantum property turns classical and objective precisely when the environment stamps out *many redundant copies* of it, so a crowd of observers all read the same answer. On the PhysProof proof graph the same logic applies: a definition becomes bedrock when so many other modules depend on it that it has been redundantly imprinted across the whole library — the more witnesses, the more load-bearing and unshakeable it is.

Zurek's account of the quantum-to-classical transition: a fact becomes classical (objective, agreed-upon by many observers) when the environment contains many redundant copies of it. On the PhysProof proof graph, a definition becomes "classical" when many other modules depend on it — the more witnesses, the more load-bearing it is.

### redundancy R {#redundancy}

**In plain terms.** Think of a node as a load-bearing column and ask the building-inspector's question: how many beams rest on it? **Redundancy** `R(v)` is exactly that headcount — the number of modules whose `blockedBy` list names `v`, i.e. how many things would come crashing down if you pulled it out. A column holding up half the structure has high $R$ and is a true pillar; a node with nobody leaning on it is a leaf that could vanish unnoticed. Once $R \ge 5$ the node is called **classical** — so widely supported, in the quantum-Darwinism sense, that it has become bedrock.

For a node $v$ in the dependency graph, $R(v) = |\{u : v \in \text{blockedBy}(u)\}|$ — the count of modules that depend on $v$. High $R$ means the node is structurally load-bearing; low $R$ means it's a leaf. Nodes with $R \ge 5$ are called **classical** (in the quantum-Darwinism sense).

### Cheeger inequality {#cheeger}

**In plain terms.** Imagine a city split into two neighborhoods joined by bridges. The **narrowest set of bridges** you'd have to close to cut the city in half measures how easy it is to sever — that's the Cheeger constant $h(G)$. Remarkably, this purely combinatorial bottleneck is squeezed between two functions of the **spectral gap** $\lambda_2$ (the second-smallest Laplacian eigenvalue), so you can estimate the worst chokepoint just by listening to how the graph vibrates. A large gap guarantees there is no thin place where the network snaps, meaning no single dependency can cripple the whole proof graph.

Connects the spectral gap of a graph Laplacian to its worst-case bottleneck: $\lambda_2 / 2 \le h(G) \le \sqrt{2 \lambda_2}$, where $h(G)$ is the minimum edge-cut ratio. A large spectral gap means no single dependency can cripple the graph. Useful for reasoning about proof-graph resilience.

---

## Data sources

### PDG {#pdg}

**In plain terms.** Think of the **PDG** as the world's official record book for the subatomic zoo — a thick almanac, re-issued every cycle, listing each particle's mass, lifetime, and decay habits the way a sports almanac lists every athlete's stats. When PhysProof wants to check itself against reality, it doesn't guess; it looks up the entry. `ParticleZooTest.lean` copies these PDG 2024 numbers in as theorems, and the dashboard's "validated" badge lights up only when a formal bound actually clears the recorded measurement.

The Particle Data Group publishes the *Review of Particle Physics*, the canonical reference for particle masses, widths, branching ratios, and fundamental constants. `ParticleZooTest.lean` encodes PDG 2024 values as formal theorems; the dashboard's "validated" pill checks whether PhysProof's formal bounds clear the real measurements.

### CODATA {#codata}

**In plain terms.** Imagine a panel of master jewelers who, every four years, gather every independent weighing of the same gemstones and publish one agreed-upon set of weights for the world to use. That is **CODATA** — it doesn't run new experiments, it reconciles all the existing measurements of the fundamental constants like $c$, $\hbar$, and $G$ into a single trusted table. `FundamentalConstantsTest.lean` bottles the CODATA 2022 values as theorems, and can even prove how much a constant shifted between editions — such as the $3.1\sigma$ drift in the fine-structure constant from 2018 to 2022.

Committee on Data for Science and Technology — publishes evaluated values of fundamental constants ($c$, $\hbar$, $G$, $k_B$, fine structure constant, etc.) approximately every four years. `FundamentalConstantsTest.lean` encodes CODATA 2022 values and proves, for example, the $3.1\sigma$ shift in the fine structure constant between the 2018 and 2022 tables.

### arXiv {#arxiv}

**In plain terms.** Think of **arXiv** as the global bulletin board where physicists pin up their papers the moment they're written, each one stamped with a unique tracking number so anyone can find that exact sheet again. PhysProof uses those numbers as permanent address labels: when a Lean file cites `arXiv:1502.04573`, it is nailing its theorem directly to the original paper that reported the measurement or bound — here, the Cubitt–Pérez-García–Wolf result that the spectral gap is undecidable. The ID is the thread that ties a formal claim back to its published source.

The preprint server at arxiv.org. Many PhysProof validation files cite an arXiv ID directly — e.g., the Cubitt–Pérez-García–Wolf spectral-gap undecidability result at arXiv:1502.04573 — tying the Lean theorem to the original paper's measurement or bound.

---

## Operations

### build-queue {#build-queue}

**In plain terms.** Think of a master carpenter who refuses to wait for a hardware store to stock the special joint she needs — she keeps a **shop backlog** of parts to fabricate herself, in priority order, and turns to it whenever the main job is blocked. That backlog is the build-queue: the list of mathematical infrastructure PhysProof will construct in-house rather than treating as an outside dependency. The key reframing is that a missing Mathlib result is not a wall to wait behind but the **next item to build**. When there are no ready-to-attack open proofs left, working down this queue is the default job — the shop never idles waiting on a supplier.

The in-house construction backlog (`make build-queue`) of mathematics PhysProof will build itself, per the [charter](#charter). Replaces the older "Mathlib-blocked" framing: a missing piece of infrastructure is a build-queue item to construct here, not an upstream dependency to wait on.

### Yang-Mills Construction Charter {#charter}

**In plain terms.** A homesteader settling far from any town signs a pledge to **build every structure on the property herself** — well, barn, fences, the lot — rather than counting on a neighbor's deliveries that may never come. The Yang-Mills Construction Charter is exactly that pledge for the mathematics of constructive 4-D quantum field theory: a fifteen-layer stack, roughly a hundred thousand lines, all to be built in this repository regardless of what Mathlib has. Its slogan, "the Clay Prize has no Mathlib clause," reminds you that the prize problem cannot be solved by waiting on someone else's library. So before you ever label a gap **Mathlib-blocked**, the charter says: on this road there are no blockers, only things you have not built yet.

The session-397 commitment (`docs/YANG-MILLS-CONSTRUCTION.md`) that PhysProof builds *every* layer of constructive 4-D QFT mathematics in-house — a 15-layer stack — regardless of Mathlib status. Mathlib is a peer, not an upstream.

### Mathlib-debt {#mathlib-debt}

**In plain terms.** Imagine an honest contractor who, every time he uses a part he has not actually made yet, writes a line in a **ledger**: which house it goes in, how many board-feet it will take, and which construction phase will finally produce it. Mathlib-debt is that ledger for axioms — each assumed result is logged with a target file, an estimated line count, and the charter layer that will eventually discharge it in-house. Because the entries show up under `#print axioms` and on the dashboard, the true cost of every shortcut stays **visible rather than hidden**. It is a promise to pay, not a free pass.

The registry of axioms each tagged with a target PhysProof file, estimated LOC, and a charter layer — the in-house construction each axiom will be discharged against. Surfaced in `#print axioms` and the dashboard axiom ledger.

### axiom-discharge {#axiom-discharge}

**In plain terms.** Picture a clerk who "answers" a question by stamping it **Approved — per company policy #12**: the policy is real and written down, so it is legitimate bookkeeping, but no fresh work was done — the proof body is literally one citation of an assumption you already declared. That is an axiom-discharge: a theorem whose entire body is a single named project axiom, kept in its own bucket so the headline count never confuses "**assumed via a tracked axiom**" with "proved from scratch." A capstone closed this way still carries an honest `_unconditional` companion to mark the gap. It is sharply distinct from a *circular* discharge, where the cited axiom is the very conclusion in disguise — that one is a forbidden self-stamp.

Closing a theorem whose body is a single invocation of a named project axiom. Detected by `detect-axiom-discharge.py` and classified as the axiom-discharged proof-kind — kept separate from *genuine*. A capstone discharged this way carries an honest `*_unconditional` witness-depth companion.

### exfalso (vacuous close) {#exfalso}

**In plain terms.** If a witness claims it was both **noon and midnight at the same instant**, you can "derive" any verdict you like from their story — but only because the story can never be true, so you have learned nothing real. That is an ex-falso close: a goal proved by squeezing it out of premises that can never all hold at once, true in the empty sense that the situation simply **never arises**. PhysProof's rule is that this is honest only when the contradiction is genuine; otherwise it is an empty win and you should leave a `sorry`. A detector flags such closures and files them as *vacuous*, kept well clear of real proofs.

Closing a goal from a false/unsatisfiable hypothesis (`False` implies anything). It yields no information. Detected by `detect-exfalso-vacuous.py` and classified *vacuous*. Policy: use `exfalso` only on a genuine contradiction.

### supersession {#supersession}

**In plain terms.** Think of the difference between flipping the lights on in your workshop versus the full opening-of-the-shop ritual: sweep the floors, recalibrate every instrument, re-inventory the shelves, and reprint the wall charts before a single bolt is turned. The `make supersession` command is that heavier ritual — it does everything `make session` does, plus a **full rebuild, every honesty and integrity audit, difficulty recalibration, and a from-scratch dashboard regeneration**. You start the day knowing the whole machine is clean and self-consistent, not just unlocked. Its end-of-day mirror image is `make superend`.

The comprehensive session-start command (`make supersession`): full build + honest-count scan + full integrity audit + difficulty recalibration + dashboard regeneration + briefing. Close-out counterpart: `make superend`.

### TestablePrediction {#testable-prediction}

**In plain terms.** Imagine a courtroom where an experimental measurement is the witness and the theory is the charge: instead of just letting the witness testify, you bundle the **measured value with its error bars, the theoretical bound it must fit inside, and a sealed proof that the error interval really lies within that bound** — checked not by a human but by Lean's kernel. A `TestablePrediction` also carries a Popper-style falsifier (the experiment that would convict the theory) and a citation pointing back to the real data. So a passing benchmark is not just a green checkmark from a test runner; it is a kernel-verified fact, standing alongside any other theorem in the library. Across <!-- AUTO-STATE:validation-files -->78<!-- /AUTO-STATE:validation-files --> files, <!-- AUTO-STATE:experiments -->329<!-- /AUTO-STATE:experiments --> such predictions anchor the formal work to PDG and CODATA measurements.

The `Validation/` scaffold that makes a benchmark a theorem: measurement + theoretical bound + machine-checked consistency proof + Popper falsifier + cross-reference. <!-- AUTO-STATE:experiments -->329<!-- /AUTO-STATE:experiments --> experiments across <!-- AUTO-STATE:validation-files -->78<!-- /AUTO-STATE:validation-files --> files (<!-- AUTO-STATE:experiments-passfail -->324 pass / 5 fail<!-- /AUTO-STATE:experiments-passfail -->) ground the formal work against PDG/CODATA. See `docs/VALIDATION-AS-PROOF.md`.

### Tetrahedron {#tetrahedron}

**In plain terms.** Picture three surveyors who each measured the same mountain from a different theoretical hillside — that shared peak is the **Triangle**. The **Tetrahedron** adds a fourth surveyor standing on entirely different ground: not another theoretical viewpoint, but a real instrument planted in the field — an **empirical or calibration anchor** that ties the three abstract sightings to the world. Each of the three physics families has exactly one such fourth vertex: Moreva 2014 visibility, GW150914's dynamic black-hole formation, and the Barbero-Immirzi parameter. The fourth point lifts a flat triangle of theory into a solid that touches reality.

A [Triangle](#triangle) plus a fourth *operational* vertex (an empirical/calibration anchor) playing a distinct role from the three theoretical siblings: Moreva 2014 visibility, GW150914 dynamic formation, Barbero-Immirzi calibration.

---

## Physics & information theory (extended)

### Stone's theorem {#stones-theorem}

**In plain terms.** Think of a clockmaker who can hand you either the spring (the energy stored in the mechanism) or the spinning of the hands (how the clock advances through time) — and from either one, the other is completely determined. **Stone's theorem** is exactly this guarantee for quantum systems: every self-adjoint Hamiltonian `H` (the energy operator) winds up a unique smooth flow $U(t)=e^{-iHt}$ that pushes states forward in time, and every such flow unwinds back to exactly one `H`. The subtlety it handles is that `H` is usually **unbounded** (energy has no ceiling), so the spring can store arbitrarily much tension, yet the correspondence stays exact. It is the rigorous bridge from "here is the energy" to "here is how the system moves."

The correspondence between self-adjoint operators H and strongly-continuous unitary groups U(t) = exp(−iHt). The bridge from a Hamiltonian to time evolution; backbone of the unbounded-operator library and Wightman reconstruction.

### lattice gauge theory {#lattice-gauge}

**In plain terms.** A continuous gauge-field path integral is like trying to add up the contribution of every point on a smooth landscape — infinitely many points, and the sum refuses to make sense. **Lattice gauge theory** first lays a finite grid over the landscape, so now you are adding up a big-but-honest pile of values (the Wilson action lives on the grid's edges), and only afterward shrinks the grid spacing $a \to 0$ to recover the smooth picture. The crucial honesty: **gauge invariance is exact at every spacing**, baked into the grid from the start, while the lost rotational/relativistic symmetry is rebuilt in the continuum limit. It is the Clay-endorsed on-ramp to the Yang-Mills mass gap.

Discretizing a gauge field onto a finite lattice (Wilson action), then taking spacing a → 0. The Clay-endorsed constructive route to the mass gap; gauge invariance exact at every spacing, Poincaré covariance recovered in the continuum via OS reconstruction.

### transfer matrix {#transfer-matrix}

**In plain terms.** Picture a flip-book animation: one fixed stamp redraws the picture for the next page, and flipping through repeatedly plays the whole movie. The **transfer matrix** is that single stamp — the operator that advances a lattice system by exactly one time slice — so running time just means applying it over and over. Its two largest eigenvalues set the rhythm, and the **logarithm of their ratio is the mass gap**: a wide gap means correlations fade fast, a vanishing gap means a massless mode. The payoff is dramatic — the hard "does a gap exist?" question collapses into one eigenvalue comparison, which is exactly how the 2-D SU(N) solution lands $\Delta = g^2 N/2$.

The operator evolving a lattice system one time slice; the log-ratio of its two largest eigenvalues is the lattice mass gap. The mechanism behind the proved 2-D SU(N) exact solution (Δ = g²N/2).

### reflection positivity {#reflection-positivity}

**In plain terms.** To make a hard path integral tractable, physicists rotate time into imaginary time, turning the quantum problem into a tame statistical-mechanics model — like photographing a moving scene from a frozen angle. But not every statistical model can be rotated back into honest quantum mechanics; some give negative "probabilities," which is nonsense. **Reflection positivity** (the Osterwalder-Schrader axiom OS3) is the mirror test: when you fold the Euclidean theory across a time-reflection, the resulting overlaps must come out **non-negative**, which is exactly what guarantees the reconstructed quantum inner product is positive-definite. Pass this test and the round trip back to real quantum mechanics — a genuine Hilbert space — is safe.

The Osterwalder-Schrader axiom (OS3) guaranteeing the reconstructed Hilbert space has a positive-definite inner product — what makes OS reconstruction produce real quantum mechanics.

### cluster expansion / KP criterion {#cluster-expansion}

**In plain terms.** When a crowd is sparse, people cluster into small chatting knots that barely notice each other, so you can tally each knot's noise separately instead of modeling the whole room at once. The **cluster expansion** does this to a lattice partition function: it breaks the tangled sum into **polymers** — localized blobs of interaction — whose contributions can be added one at a time. The **Kotecky-Preiss (KP) criterion** is the headcount rule telling you the crowd is sparse enough that this term-by-term sum actually converges. When it holds, distant regions are nearly independent, correlations decay exponentially, and that exponential decay is precisely a mass gap.

A convergent polymer expansion of the lattice partition function; the Kotecký-Preiss criterion is the convergence condition. Proves exponential correlation decay (a gap) in the strong-coupling regime.

### renormalization group / asymptotic freedom {#renormalization-group}

**In plain terms.** Imagine a photograph of a crowd. Step back and squint, and the individual faces blur into blobs; step back again and the blobs merge into a single mass. The **renormalization group** does this same repeated blurring to a physical theory, and asks how the apparent **strength of the interaction** changes as you zoom out. For 4-D Yang-Mills the surprise is that the force gets *weaker* the closer you look — **asymptotic freedom** — so the short-distance behaviour is gentle enough to take a clean continuum limit, with a 2^(4k) link cancellation that is precisely why dimension four works.

Block-spin RG coarse-grains short-distance degrees of freedom; for 4-D Yang-Mills the coupling runs to zero at short distance (asymptotic freedom), making the continuum limit controllable.

### constructor theory {#constructor-theory}

**In plain terms.** Most physics tells a story of **trajectories**: give me a starting state and the laws, and I predict where the ball lands. **Constructor theory** flips the question — instead of tracing paths, it asks which **tasks are possible and which are impossible**, the way a recipe book lists what a kitchen can and cannot make. PhysProof recasts the mass gap in exactly this language: producing a particle lighter than $\Delta$ from the vacuum is declared an **impossible task**, a forbidden recipe. The same possible-versus-impossible lens distinguishes classical information (freely copyable) from quantum information (no faithful copy allowed).

Deutsch & Marletto's reframing of physics around which *tasks* are possible vs impossible. PhysProof restates the mass gap as an impossibility task and distinguishes classical from quantum information media by copyability.

### Brainfuck / BF {#brainfuck}

**In plain terms.** **Brainfuck** is a programming language stripped to the bone — just **eight one-character commands** shuffling values on a tape, like a Turing machine you can type. Despite this austerity it is fully **Turing-complete**, so anything computable can be written in it, however painfully. PhysProof exploits the minimalism: a tiny 102-character `BF` program decides whether a finite spectrum has a gap, pinning that decision's **Kolmogorov complexity** to a small bound (K ≤ 95). That short program is the concrete witness that the gap is genuinely computable — the seed of *it from bit* and of A1 of AWARENESS.

A minimal 8-symbol Turing-complete language. The 102-character BF gap-detector decides whether a finite spectrum has a gap (K(hasGap) ≤ 95), the concrete witness for [it from bit](#it-from-bit) and A1 of AWARENESS.

### Solomonoff prior {#solomonoff}

**In plain terms.** Picture every possible computer program as a **voter** trying to explain the data you see, but the votes are weighted: a program of length L casts a ballot worth $2^{-L}$, so a one-line explanation outweighs a thousand long-winded ones. The **Solomonoff prior** is the tally over all programs that output a given string — a formal, all-encompassing version of **Occam's razor** where simplicity literally means shortness. Because it spreads weight over *every* computable hypothesis, PhysProof proves it **dominates** any single computable measure (`solomonoff_dominance`), making it an idealized universal learner. It is also one of PhysProof's routes to deriving the Born rule.

The universal prior over computable hypotheses: probability summed over generating programs weighted by 2^(−length). Proved to dominate computable measures; one route to the Born rule.

### Kraft inequality {#kraft}

**In plain terms.** Think of building a phone-number system where no number is allowed to be the **prefix** of another, so the moment you hear a complete number you know to stop dialing. **Kraft's inequality** says such a scheme runs on a fixed budget: a short codeword is greedy, because choosing it forbids a whole sub-tree of longer ones. Add up $2^{-\text{length}}$ over every codeword and the total can never spill past $1$ — overspend and two codewords would collide. This budget rule is the combinatorial spine that keeps the **Solomonoff sum a genuine sub-probability** and underpins Kolmogorov coding arguments.

For any prefix-free code, the sum over codewords of 2^(−length) is ≤ 1. The combinatorial backbone of the algorithmic-probability bounds and Kolmogorov coding arguments.

### Born rule {#born-rule}

**In plain terms.** Imagine a guitar string vibrating in a blend of two notes at once: the wavefunction `ψ` records how much of each note is mixed in, including a phase, like a sound engineer's mixing board. When you finally listen, you don't hear the raw mixing-knob settings — you hear **loudness**, which is the square of the amplitude. The **Born rule** says the chance of seeing an outcome is exactly that squared amplitude, $p = |\psi|^2$, the bridge from the silent mixing board to the one note you actually catch. PhysProof doesn't just assume this loudness law; it earns it from information principles (algorithmic probability and Zurek's envariance symmetry).

The measurement postulate p = |ψ|². Derived here two ways — from algorithmic probability and from Zurek's envariance — connecting probability to information rather than positing it.

### Bell's theorem / Tsirelson bound {#bell-theorem}

**In plain terms.** Picture two friends mailed sealed envelopes, then sent to opposite cities to open them and shout colors — if the envelopes were stuffed in advance, there's a hard ceiling on how often their shouts can agree across different questions, a fairness budget of **S ≤ 2**. Quantum entangled particles blow past that budget, hitting **S = 2√2** (the **Tsirelson bound**), as if the envelopes had no contents until the moment each was opened. **Bell's theorem** proves no pre-stuffed-envelope (local hidden variable) story can explain the surplus correlation. This is why Wheeler's "bit" is *created* at measurement, not a value secretly carried all along — ruling out the clockwork-universe misreading.

No local-hidden-variable model reproduces quantum correlations: LHV obeys CHSH S ≤ 2, QM reaches 2√2 (Tsirelson). Proved sorry-free. Load-bearing for it-from-bit: Wheeler's "bit" is created by measurement, not a pre-existing hidden value.

### pregeometry {#pregeometry}

**In plain terms.** Think of a sweater: up close it's nothing but loops of yarn knotted together, yet step back and you see a smooth, drapable fabric with shape and curvature. **Pregeometry** asks whether spacetime is like that — not a smooth sheet handed to us, but something **knitted** from a more primitive substrate of bits, causal links, or network nodes. The smooth distances and curvature of geometry would then be the large-scale pattern that emerges from countless tiny relations, Wheeler's slogan *"law without law."* PhysProof knits this several ways — causal sets, Regge calculus, spin networks, tensor networks — each with a statement of how the fabric reappears in the continuum limit.

Wheeler's program: spacetime geometry is emergent from a pre-metric structure ("law without law"). Substrates formalized: causal sets, Regge calculus, spin networks, tensor networks.

### causal set {#causal-set}

**In plain terms.** Strip spacetime down to a family tree where the only fact recorded is **who descends from whom** — each "this event could have caused that one" arrow is a single bit, and nothing else (no distances, no clocks) is stored. That bare web of ancestry is a **causal set**: a locally-finite partial order, where between any two related events there are only finitely many in between. To get smooth Lorentzian spacetime back, you **sprinkle** points randomly and densely into the order, like scattering grains of sand whose ancestry pattern, viewed from afar, reconstitutes a continuous geometry. PhysProof formalizes this in Lean using Mathlib's `LocallyFiniteOrder` — a project first.

Spacetime as a locally-finite partial order; each causal relation is one bit. Continuum geometry recovered via faithful (sprinkling) embedding. Formalized using Mathlib's `LocallyFiniteOrder`.

### Regge calculus {#regge}

**In plain terms.** A geodesic dome fakes a smooth sphere with flat triangular panels, and all the "roundness" lives in the sharp creases where panels meet. **Regge calculus** does the same trick for curved spacetime: build it from flat simplices and pack all the curvature into a **deficit angle** at each hinge — the wedge of angle missing when you try to lay the surrounding flat pieces flat. Add up these crease-bends with the Regge action and, as you refine the mesh into ever-tinier triangles, it converges to the smooth Einstein–Hilbert action of general relativity. It's the discrete-geometry leg of the pregeometry program, where gravity is bookkeeping over hinges.

Discrete GR on a simplicial complex: curvature concentrated as deficit angles at hinges; the Regge action converges to Einstein-Hilbert under refinement.

### LCQFT {#lcqft}

**In plain terms.** Imagine a master chef who refuses to write a menu for just one restaurant. Instead they hand out a single **universal recipe** that automatically yields the right dish for any kitchen — and guarantees that if one kitchen is a corner of a bigger one, the small kitchen's dishes appear unchanged inside the big kitchen's spread. LCQFT is that recipe machine: a `functor` from the category of spacetimes to the category of observable algebras, assigning quantum observables to every spacetime at once while respecting how small patches embed into larger ones. That embedding-respecting bookkeeping is precisely what **background independence** means on curved spacetime, generalizing the flat-space Haag-Kastler axioms.

Locally covariant QFT (Brunetti-Fredenhagen-Verch): a functor Loc → Obs encoding background independence categorically. Extends Haag-Kastler to curved spacetime; first formalization in a proof assistant.

### Wheeler-DeWitt equation {#wheeler-dewitt}

**In plain terms.** Picture trying to film the entire universe from the outside — but there is no outside, so there is no wall clock to time the footage against. Without an external clock, the usual rule "energy times the wavefunction equals how fast it changes in time" loses its right-hand side and **collapses to zero**: $H\Psi = 0$. The wavefunction of the cosmos is annihilated by its own Hamiltonian, so the whole thing just *is*, frozen, with change hidden inside the relations between its parts rather than ticking against any background time. This timelessness is the notorious **problem of time** in quantum gravity, which PhysProof formalizes in the simplified minisuperspace setting.

The canonical quantum-gravity constraint HΨ = 0: no external time parameter (the "problem of time"). Minisuperspace version formalized, connected to dimensional emergence.

### Ryu-Takayanagi / holographic entropy {#holographic-entropy}

**In plain terms.** Suppose you want to know how tangled up a stretch of coastline is with the rest of the world, but you can only measure it indirectly. The **Ryu-Takayanagi** rule says: find the *smallest soap-film surface* that dips down into the bulk interior and exactly seals off that boundary region, then read its **area** — divided by $4G$ — as the region's entanglement entropy. Geometry literally bookkeeps entanglement: a curved minimal surface in the interior is the ledger for quantum correlations on the edge. The recurring factor is the same $1/4$ that sets black-hole entropy, which is why this anchors the Holographic Triangle.

Boundary entanglement entropy = bulk minimal-surface area / 4G — geometry from entanglement. With the Bousso bound, anchors the Holographic Triangle (shared constant 1/4).

### Bousso bound {#bousso}

**In plain terms.** Think of a glowing surface as a doorway, and shine beams of light straight off it into a converging "light-sheet." The **Bousso bound** says the total information (entropy) carried by everything those beams sweep through can never exceed the doorway's **area** divided by $4G$ — not its volume, just its area. It is the most general, frame-independent form of the rule that *storage is capped by boundary area, not interior size*, taming the cases where naive volume-counting would break down. As the most covariant version of the Bekenstein-type limit, it serves as the "covariant" vertex of the Holographic Triangle.

The covariant entropy bound: entropy on a light-sheet ≤ its area / 4G. The most general holographic limit; the "covariant" vertex of the Holographic Triangle.

### Barbero-Immirzi parameter {#barbero-immirzi}

**In plain terms.** Imagine a radio with one mystery tuning dial that the manufacturer left unlabeled: the physics doesn't fix it from first principles, so you turn it until a known station comes in clearly. The **Barbero-Immirzi parameter** is loop quantum gravity's single such dial — you rotate it until the theory's count of black-hole microstates reproduces the established Bekenstein-Hawking entropy $S = A/4$. Because it is set by *matching* a known answer rather than predicting one, it is a **calibration knob**, not a genuine forecast. That calibration role is exactly why it sits as the operational fourth vertex of the Pregeometric Tetrahedron, distinct from its three theoretical siblings.

A dimensionless LQG constant fixed by matching black-hole entropy to Bekenstein-Hawking. The operational fourth vertex of the Pregeometric Tetrahedron.

### GUT / grand unification {#gut}

**In plain terms.** Imagine three brothers who look like strangers in the chilly outdoors, bundled in different coats, but who turn out to be one family once you step into a warm room. A **Grand Unified Theory** bets that the Standard Model's three forces are exactly like that: distinct at the low energies we live in, but a single force at scorching high energies where one larger symmetry group reigns. The magic is in the packing: a single `Spin(10)` spinor representation holds precisely one generation of matter — every quark and lepton, no leftovers, no missing seats. PhysProof states the chain $\mathrm{SU}(5)\to\mathrm{Spin}(10)$ (so far with maps too weak to promise a true embedding into $\mathrm{Spin}(10)$, a gap flagged in session 919) along with how that one symmetry breaks apart as things cool down.

The Standard Model gauge group embeds into a simple group, SU(5) → Spin(10), one spinor per generation. PhysProof formalizes the Standard Model's embedding into SU(5), anomaly cancellation, symmetry breaking, coupling unification. The SU(5) and Pati-Salam inclusions into Spin(10) are homomorphism axioms that session 919 registered as degenerate statements: no injectivity or kernel condition yet, so no embedding into Spin(10) is asserted.

### anomaly cancellation {#anomaly}

**In plain terms.** Picture a perfectly balanced mobile hanging over a crib: every arm cancels every other so the whole thing hangs level. A **gauge anomaly** is what happens when a symmetry that balanced perfectly in the classical theory secretly tips over the moment you switch on quantum mechanics — and a gauge theory with a tilted mobile is mathematically inconsistent, it cannot hang at all. What looks like a near-miracle is that the Standard Model's contributions, charges and hypercharges summed over all the quarks and leptons, add to **exactly zero** — generation by generation, with nothing left dangling. PhysProof proves this delicate cancellation rather than assuming it.

A chiral gauge theory is consistent only if its anomalies sum to zero. That the Standard Model's anomalies cancel per generation is proved in the GUT track.

### Lean4Lean {#lean4lean}

**In plain terms.** Think of a locksmith who, instead of asking you to simply trust his keys, hands you a certificate proving the very machine that cuts his keys was itself inspected and certified. **Lean4Lean** is the Lean 4 proof-checking kernel rewritten in Lean and then proved correct in Lean — the inspector inspecting its own toolbox. This matters because PhysProof's claim to truth rests on whatever program checks its proofs; if that checker is itself machine-verified, the chain of trust has no unchecked link. PhysProof ports Lean4Lean's core types and runs its executable frontend, `lean4checker`, every session so the loop stays sound.

Carneiro 2024's Lean-4-kernel-in-Lean, proved correct. Anchors the bootstrap's trust: the checker verifying PhysProof is itself machine-verified. PhysProof runs `lean4checker` (its frontend) every session.

### digital-physics bootstrap {#bootstrap}

**In plain terms.** Imagine a video camera pointed at the very monitor showing its own feed — a picture containing the act of making that picture, folding back on itself forever. The **digital-physics bootstrap** is that loop made rigorous: the proof that physics is computation is itself run as a physical computation, since the Lean kernel checking it is a real physical process whose behavior is Brainfuck-computable. The capstone `universe_is_typechecker` carries no direct gap but honestly inherits one transitive `sorryAx` from the `it_from_bit` clause it closes with — the loop's single un-closed joint, named in plain sight rather than hidden. Lean4Lean supplies the verified kernel this self-reference leans on.

The self-referential capstone: the proof that physics is computation is itself a physical computation (the kernel type-checking it is a physical process whose spectral properties are BF-computable). `universe_is_typechecker` is proved zero-sorry.

---

*This glossary is edited alongside the dashboard. If a term on a stat modal isn't here, that's a bug — open an issue.*

*Last updated:
<!-- AUTO-STATE:session -->
920
<!-- /AUTO-STATE:session -->
(refilled by `scripts/update-doc-state.py` on every `make end`).*
