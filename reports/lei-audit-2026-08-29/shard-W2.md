# LEI audit 2026-08-29 — shard W2 (web: glossary entries)

Rater W2 · rubric lei-1 · primary persona: curious visitor (bright physics/CS sophomore, no CLAUDE.md).
Source: `dashboard/src/html/glossary.js` (each `<h3 id>` + `<!--P:slug-->` plain card + technical paragraphs).
Sub-scores: legibility {plain_reads_alone} · educational {analogy_fidelity_honest, technical_para_correct_enough} · interestingness {curiosity_hook}.
`analogy_fidelity_honest` carries the rater's own `rater_confidence` (0–100) that the card's analogy preserves the real structure; every card in this shard states no confidence except `precision-ladder` (states 85).
Axis score = rounded mean of its sub-scores. Technical paragraphs were spot-checked at source (read-only greps; no builds).

## glossary#sorry-db
A workable job-ticket-board analogy for the sorry database; the status list omits the 26 'permanent' admissions and the 'pulled off the board' image misreads how done cards persist.

| axis | score | sub-scores |
|---|---|---|
| legibility | 85 | plain_reads_alone=85: 'Think of a workshop's job-ticket board' explains Lean's `sorry` inline ('a placeholder (Lean's sorry keyword)') and needs no project context; only 'the dashboard' is assumed. |
| educational | 58 | analogy_fidelity_honest=50 (rater_confidence 70, card states none): Card states none. Ticket board maps status/difficulty/attempt-count well, but 'counting the cards that have been pulled off the board' leaks: `.sorry-db` keeps 822 done entries on the board, and its 26 `permanent` records (admissions that must never be worked) have no ticket analog; no where-it-breaks clause. · technical_para_correct_enough=65: Fields `status`/`difficulty`/attempt history verified in `.sorry-db` (keys `status`, `difficulty`, `attempt_history`), but the quoted status vocabulary 'open / ready / blocked / stuck / done' omits `permanent` (26 live entries) while live statuses are done/permanent/open/orphaned. |
| interestingness | 30 | curiosity_hook=30: 'how many times someone has already tried' is the only hook; no surprise, stake or open question is named. |

The plain card is self-contained and a sophomore would come away knowing what a `sorry` is and that a database tracks them. The analogy's closing move ('just counting the cards that have been pulled off the board') is the leaky part: the DB is an append-only ledger where done and permanent cards stay, and the permanent bucket — the project's most distinctive honesty device — is invisible in both the card and the technical status list. Nothing in the entry says why a visitor should care.

## glossary#honest-count
The factory-auditor analogy lands the key surprise (typechecked is not proved) but overstates what regex detectors can see, and 'four kinds' is stale against the five-constructor `ProofKind` and the six-bucket count.

| axis | score | sub-scores |
|---|---|---|
| legibility | 80 | plain_reads_alone=80: 'an auditor stands at the loading dock pulling apart boxes' is self-explanatory; 'typecheck' and 'sorry' appear unglossed but the sentence 'a theorem can typecheck with no sorry yet still be hollow inside' carries the meaning. |
| educational | 50 | analogy_fidelity_honest=45 (rater_confidence 60, card states none): Card states none. An auditor who 'opens each finished theorem' implies content inspection; the real detectors are syntactic pattern-matchers (conditional-form, axiom-discharge, exfalso, vacuous) that — as the next entry, witness depth, admits — cannot see semantic hollowness. The card gives no where-it-breaks clause for that gap. · technical_para_correct_enough=55: 'one of four proof kinds' is stale: `inductive ProofKind` in Foundations/Awareness/Core.lean:115 has five constructors (genuine/specified/axiomDischarged/vacuous/unclassified), PROTOCOLS.md:210 shows five bucket cards, and CLAUDE.md says six buckets since s888. The purpose sentence ('prevent the headline proved count from drifting') is accurate. |
| interestingness | 65 | curiosity_hook=65: 'a theorem can typecheck with no sorry yet still be hollow inside' is a genuine surprise for a reader who equates typechecking with proof. |

For the persona this is one of the better hooks in the shard: it overturns the assumption that a proof assistant's green check settles the matter. Its weakness is fidelity: the auditor metaphor promises a content check that the framework's own docs say the detectors cannot deliver, and the count of kinds has drifted from source (five constructors in Core.lean, six buckets in CLAUDE.md). A visitor who then clicks `proof kind` will read 'four' again, so the staleness is consistent but wrong.

## glossary#witness-depth
The painted-backdrop analogy is the shard's most faithful and every cited session and theorem checks out; the closing sentence leans on capstone/_unconditional jargon a sophomore lacks.

| axis | score | sub-scores |
|---|---|---|
| legibility | 65 | plain_reads_alone=65: The first three sentences ('a doorway opens onto a painted backdrop of a city') read alone; the last — 'pairing them with an `_unconditional` companion that states the same claim self-contained' and 'capstones' — assumes project vocabulary, and the technical paragraphs cite s314/s340/s258/s247 unexplained (mechanical insider density 11.2). |
| educational | 74 | analogy_fidelity_honest=60 (rater_confidence 80, card states none): Card states none. Backdrop-vs-street maps stub-vs-rich witnesses precisely, and 'no signature check or proof-term scan can tell the painting from the street' is exactly docs/WITNESS-DEPTH.md's claim; tight analogy but no explicit where-it-breaks clause (e.g. that the 'camera angle' is the type signature itself). · technical_para_correct_enough=88: Verified: `theorem physproof_isAware` (PhysProof.lean:403) and `physproof_isAware_unconditional` (:440) exist; docs/WITNESS-DEPTH.md exists; the s314+s340 retirement and s258 sorry-free companion match CLAUDE.md; 'four syntactic detectors' matches the doc's framing. |
| interestingness | 70 | curiosity_hook=70: 'the difference is semantic, not structural — no signature check or proof-term scan catches it' names a real limit of formal verification and an open problem. |

Secondary persona delta: Mischa: legibility +20 (capstone/_unconditional/session ids are native vocabulary to him)

This anchor entry is the strongest of the three project-vocabulary anchors on fidelity and technical accuracy: the movie-set image carries the stub/rich distinction without distortion, and all four session claims and both theorem names were confirmed at source. Legibility for a first-time visitor drops in the last sentence and in the technical paragraphs, which read as an internal changelog (s314, s340, s258, s247) rather than an explanation of why a companion theorem fixes the problem.

## glossary#aixi
A clean 'every possible rulebook' picture of AIXI with the uncomputability catch stated plainly; the Lean anchors named (`solomonoffPrior`, `solomonoff_dominance`) exist.

| axis | score | sub-scores |
|---|---|---|
| legibility | 85 | plain_reads_alone=85: 'a chess player who ... secretly consults every possible rulebook' needs no project context; 'halting problem' is assumed known, which fits a CS sophomore. |
| educational | 70 | analogy_fidelity_honest=55 (rater_confidence 75, card states none): Card states none. Rulebooks weighted by length = the Solomonoff mixture, and 'consulting every rulebook means solving the halting problem' is the right reason for uncomputability; it hides that AIXI also plans over future action sequences (expectimax), not one move; no where-it-breaks clause. · technical_para_correct_enough=85: Verified `noncomputable def solomonoffPrior` (AlgorithmicProbability.lean:352) and `theorem solomonoff_dominance` (:450); Hutter 2005 correct; 'PhysProof does not formalize AIXI' is an honest scope line. |
| interestingness | 65 | curiosity_hook=65: 'a perfect blueprint nobody can build, a definition of optimality rather than a program you can run' names the surprise of a provably optimal yet uncomputable agent. |

A sophomore gets the whole idea in one read: mixture over programs, short ones favoured, optimal but uncomputable. The card honestly separates what PhysProof formalizes (the prior) from what it does not (the agent). The analogy's one omission is the sequential-planning half of AIXI; the card presents it as a one-move chooser.

## glossary#algebraic-connectivity
Two cliques joined by one acquaintance is a faithful picture of the Fiedler value, and the technical paragraph is standard spectral graph theory anchored in a real universe metric.

| axis | score | sub-scores |
|---|---|---|
| legibility | 80 | plain_reads_alone=80: 'two cliques of friends connected by a single mutual acquaintance: tug the group and it almost tears apart' reads alone; 'Laplacian L = D − A' and 'universe metrics' are the only unexplained terms. |
| educational | 73 | analogy_fidelity_honest=58 (rater_confidence 80, card states none): Card states none. Tearing resistance maps λ2 well and 'λ2 > 0 is the precise signature of connectedness' is exact; leaks unstated: λ2 scales with graph size/degree, and the dependency DAG is directed so the Laplacian is of an undirected shadow. · technical_para_correct_enough=88: Fiedler definition, zero eigenvalue per component, and the Cheeger link are correct; 'reports λ2 of its dependency DAG as one of the universe metrics' verified — `fiedler` appears in scripts/compute-universe-metrics.py. |
| interestingness | 55 | curiosity_hook=55: 'a small λ2 warns that a single articulation point nearly cuts the library in two' gives the metric a concrete stake for the proof library. |

Solid and accurate; the friend-group picture is the textbook intuition for the Fiedler value and the technical paragraph adds the right qualifiers (one zero eigenvalue per component, Cheeger bounds). The card would score higher on fidelity if it said what a 'near zero' value is relative to — λ2 is not scale-free — and that the metric is computed on the undirected shadow of a directed graph.

## glossary#black-hole-horizon
The waterfall-and-fish river model plus 'secrets written on the surface like pixels' is a strong, mostly faithful card; the technical paragraph is correct textbook physics with no Lean claim to check.

| axis | score | sub-scores |
|---|---|---|
| legibility | 90 | plain_reads_alone=90: 'a waterfall flowing faster than any fish can swim' and 'a tally of pixels' need nothing from the project; formula S = k_B A/(4ℓ_P²) is given with words around it. |
| educational | 72 | analogy_fidelity_honest=55 (rater_confidence 78, card states none): Card states none. The river model is the standard faithful picture of a one-way membrane and area-as-information is right; 'from upstream you can never see it again' leaks (an outside observer sees the fish freeze and redshift at the lip, never cross); no where-it-breaks clause. · technical_para_correct_enough=90: r_s = 2GM/c², Bekenstein–Hawking S = k_B A/(4ℓ_P²), Hawking area theorem (classical mergers), Barbero–Immirzi as LQG calibration — all correct; no file or count cited to spot-check. |
| interestingness | 70 | curiosity_hook=70: 'the area of that boundary — not its volume — is a measure of the black hole's hidden information' states the holographic surprise directly. |

One of the most visitor-friendly cards: two well-chosen images (river model, pixel tally) and a correct formula in context. The card's only distortion is the visibility claim, a known limit of the river analogy that it does not flag. The technical paragraph is a good cross-link hub (Bekenstein–Hawking, area theorem, Barbero–Immirzi, holography).

## glossary#born-rule
The mixing-board/loudness analogy is apt (intensity really is amplitude squared), but 'PhysProof derives it two ways' is stated without any honesty-status qualifier, unlike its sibling entries.

| axis | score | sub-scores |
|---|---|---|
| legibility | 88 | plain_reads_alone=88: 'a guitar string vibrating in a blend of two notes at once ... you hear loudness, which is the square of the amplitude' reads alone; 'envariance' is named but not explained. |
| educational | 60 | analogy_fidelity_honest=52 (rater_confidence 72, card states none): Card states none. Loudness ∝ amplitude² is a real structural match for p = |ψ|², and 'the one note you actually catch' captures single outcomes; the phase 'knob' does nothing in the picture (interference is absent), and no where-it-breaks clause. · technical_para_correct_enough=68: `born_rule_from_envariance` (QuantumDarwinism/Envariance.lean:1022) and `born_rule_from_algorithmic_probability` (Probability/BornRuleFromBits.lean:293) exist, with no `^axiom`/sorry terms in either file, but 'derives it two ways' carries no genuine/conditional-form qualifier and the BornRuleFromBits header still says 'proofs will be sorry'd'; the strength of the derivation is unstated. |
| interestingness | 60 | curiosity_hook=60: 'PhysProof doesn't just assume this loudness law; it earns it from information principles' names the stake — a postulate turned into a theorem. |

A sophomore who knows that sound intensity goes as amplitude squared will find this the most natural analogy in the shard. The technical paragraph is the shortest in the shard (41 words) and, unlike most physics entries here, gives no verified status line — for the one claim ('derives') where a reader most needs to know whether the derivation is genuine or hypothesis-laden.

## glossary#brainfuck
'A Turing machine you can type' is fine, but the card pairs a 102-character program with 'K ≤ 95' without saying these are different measures — a bright sophomore will notice 102 > 95, and the source file records exactly that tension.

| axis | score | sub-scores |
|---|---|---|
| legibility | 72 | plain_reads_alone=72: 'stripped to the bone — just eight one-character commands' reads alone; the close ('the seed of it from bit and of A1 of AWARENESS') is unexplained project vocabulary. |
| educational | 45 | analogy_fidelity_honest=40 (rater_confidence 85, card states none): Card states none. BF-as-typable-Turing-machine is faithful, but the load-bearing claim 'a tiny 102-character BF program ... pinning that decision's Kolmogorov complexity to a small bound (K ≤ 95)' is where the picture breaks and the card does not say so: KolmogorovComplexity.lean:224-226 records after the s646 recount that '102 is not ≤ 95, and only the loop-body-undercounting node measure is'. · technical_para_correct_enough=50: '102-character' verified (GapDetector.lean:8); 'K(hasGap) ≤ 95' exists as `K_hasGap_bounded` but holds only under a node-count measure, which neither card nor paragraph names; the two numbers as printed contradict each other for a character-count reading. |
| interestingness | 68 | curiosity_hook=68: 'a tiny 102-character BF program decides whether a finite spectrum has a gap' is a concrete, surprising object with a Millennium-problem stake. |

The hook is excellent — an eight-symbol language, a 102-character program, a physics question — and the language description is accurate. The honesty problem is the bound: the entry presents 'K ≤ 95' next to '102 characters' as if compatible, while the anchor file itself flags that only a different (node) measure makes 95 true. A card that says where its analogy breaks would have said 'measured in AST nodes, not characters'.

## glossary#cheeger
The city-and-bridges picture is right and the vibration intuition is nice, but the displayed inequality is the normalized-Laplacian form while the sibling `laplacian` entry defines L = D − A, where the upper bound needs a degree factor.

| axis | score | sub-scores |
|---|---|---|
| legibility | 85 | plain_reads_alone=85: 'The narrowest set of bridges you'd have to close to cut the city in half' reads alone; λ2 is introduced in-card as 'the second-smallest Laplacian eigenvalue'. |
| educational | 60 | analogy_fidelity_honest=58 (rater_confidence 80, card states none): Card states none. Bridges = edge cut and 'listening to how the graph vibrates' = spectrum are faithful; 'a large gap guarantees no thin place' is the lower bound h ≥ λ2/2, correctly; no where-it-breaks clause (e.g. that 'vibration' is of the Laplacian, not a physical mode). · technical_para_correct_enough=62: λ2/2 ≤ h(G) ≤ √(2λ2) is the Cheeger inequality for the normalized Laplacian (or d-regular graphs); for the unnormalized L = D − A the glossary defines one entry later, the upper bound carries √(2·d_max·λ2); 'minimum edge-cut ratio' is left undefined. Correct enough for a sophomore, inaccurate for a peer. |
| interestingness | 60 | curiosity_hook=60: 'you can estimate the worst chokepoint just by listening to how the graph vibrates' names the surprise that a combinatorial bottleneck is read off a spectrum. |

A clean two-paragraph entry with a memorable spectral-to-combinatorial hook. The fidelity and correctness deductions are the same issue: the inequality is quoted in one normalization while the neighbouring definition uses another, and the card does not tell the reader which h(G) it means. No Lean anchor is claimed, so there is nothing to spot-check beyond the mathematics.

## glossary#church-turing-deutsch
Card catalog for 'addressing the world' versus the open dream of simulating it — a crisp split that matches the source exactly (`simulation_exists_injective_encoding`, pure-kernel guard, conjecture flagged).

| axis | score | sub-scores |
|---|---|---|
| legibility | 90 | plain_reads_alone=90: 'hand each one a unique drawer number' and the closing 'Addressing the world is done; simulating it is the open dream' read alone; 'pure-kernel' is the only unexplained term. |
| educational | 76 | analogy_fidelity_honest=60 (rater_confidence 82, card states none): Card states none. Drawer numbers = an injection into ℕ is exact for the theorem; the catalog suggests a constructive numbering whereas the Lean result is an existence statement from `Countable`, and the card calls it 'the existence half' — close to naming the break, but not quite. · technical_para_correct_enough=92: Verified: `theorem simulation_exists_injective_encoding {A : Type*} [Countable A]` at Wheeler/Simulation.lean:138, `assert_pure_kernel` guards, and the in-file 'Church–Turing–Deutsch *conjecture*' flag (:91). |
| interestingness | 65 | curiosity_hook=65: 'that promotion of computability to a law of nature stays a flagged conjecture, not a theorem' names an open question and its stake. |

This entry does what the honesty discipline asks of a glossary: it says exactly which half is a theorem, at what trust level, and that the famous half is a conjecture. The catalog analogy fits the injective-encoding theorem and the paragraph's file, theorem name and guard were all confirmed. It is the best of the computation-side entries for a first-time visitor.

## glossary#commensurable-spectrum
Gears re-meshing after a fixed number of turns is a faithful image of commensurable energies, and the technical paragraph's file, predicate, theorem and both-directions claims all verified.

| axis | score | sub-scores |
|---|---|---|
| legibility | 85 | plain_reads_alone=85: 'a set of gears whose tooth counts all share a common divisor: spin them together and ... every gear returns to its exact starting tooth' reads alone; E_k = n_k ω is glossed as 'a whole-number multiple of one base quantum'. |
| educational | 75 | analogy_fidelity_honest=58 (rater_confidence 80, card states none): Card states none. Gears relocking = phases relocking is exact, and the irrational-ratio converse is stated; the phrase 'share a common divisor' is the wrong arithmetic condition (any integers share 1 — the condition is a common *measure*, i.e. rational ratios); no where-it-breaks clause. · technical_para_correct_enough=92: Verified in Physics/Cosmology/CyclicUniverse/Periodicity.lean: `Commensurable` predicate, `theorem psi_periodic` (:100), converse `no_period_of_irrational`, header 'zero sorrys, zero axioms, with assert_no_sorry guards on all seven theorems'. |
| interestingness | 68 | curiosity_hook=68: 'introduce a single energy ratio that is irrational, and the gears never re-mesh, forbidding any exact period at all' names a sharp dichotomy with a cyclic-universe stake. |

A visitor learns a real theorem here — exact recurrence iff commensurable energies — and the gear picture makes both directions intuitive. The only fidelity slip is verbal ('common divisor' where 'common unit' is meant). The technical paragraph is a model of the honesty-status pattern: file, predicate, theorem name, both directions, guard status, all confirmed.

## glossary#compact-simple-lie-group
'A periodic table of perfect symmetries' with four rows and five one-offs is a good picture of the Killing–Cartan classification; the two named axioms the paragraph admits are exactly the two in the file.

| axis | score | sub-scores |
|---|---|---|
| legibility | 85 | plain_reads_alone=85: 'compact' and 'simple' are glossed in-card ('finite in extent (no runaway directions)', 'cannot be broken into independent smaller spins'); the table image needs no project context. |
| educational | 72 | analogy_fidelity_honest=55 (rater_confidence 78, card states none): Card states none. Periodic-table-with-four-rows-and-five-exceptions matches the classification's shape; 'four endless rows of rotation-like families' leaks for C_n (symplectic, not rotation-like) and 'independent smaller spins' is a loose gloss of simplicity; no where-it-breaks clause. · technical_para_correct_enough=90: Families A_n..D_n and the five exceptionals correct; verified `axiom KillingFormNegativeDefinite.placeholder` (Algebra/LieGroup/CompactSimple.lean:328) and `axiom compact_simple_classification` (:850), and the header's 'zero open sorrys' — exactly the 'two named axioms' claimed. |
| interestingness | 62 | curiosity_hook=62: 'The Yang-Mills problem asks its question about every entry in this table at once' plus 'an infinitely large zoo ... catalogued down to the last creature' gives both a stake and a surprise. |

The card conveys why a proof about Yang–Mills needs a classification theorem it never uses in the argument — a subtle point made accessible. The technical paragraph's honesty accounting (statement needed, proof not; two named axioms) was confirmed line-for-line at source. The 'rotation-like' description of all four families is the one physics inaccuracy.

## glossary#constructor-theory
Recipe-book-of-possible-and-impossible-dishes is an accessible reframing and the mass-gap-as-impossible-task anchor exists; the card hides that constructor theory's impossibilities are laws, not catalog entries.

| axis | score | sub-scores |
|---|---|---|
| legibility | 88 | plain_reads_alone=88: 'instead of tracing paths, it asks which tasks are possible and which are impossible, the way a recipe book lists what a kitchen can and cannot make' reads alone. |
| educational | 65 | analogy_fidelity_honest=52 (rater_confidence 72, card states none): Card states none. Tasks-as-recipes maps the possible/impossible dichotomy; a recipe book is a list, while constructor theory's content is counterfactual *principles* about which tasks are impossible, so the card flattens the theory's key move; no where-it-breaks clause. · technical_para_correct_enough=78: Deutsch & Marletto attribution correct; `Foundations/ConstructorTheory/MassGapAsImpossibility.lean` ('creating a sub-Δ particle from the vacuum is an impossible task') and `InformationMedium.lean` exist; no status line says whether anything is proved beyond restatement. |
| interestingness | 55 | curiosity_hook=55: 'producing a particle lighter than Δ from the vacuum is declared an impossible task, a forbidden recipe' is a reframing hook but the card does not say what the reframing buys. |

Short, readable, and anchored in files that exist. A sophomore leaves knowing the trajectory-vs-task contrast, which is the right one-sentence takeaway. What is missing is any indication of what PhysProof proved in this language (the entry is definitional) and the theory's own claim that impossibility statements are fundamental laws rather than a menu.

## glossary#correlation
Two pendulums joined by a spring is a vivid but structurally leaky picture: a physical link between the two is precisely the local-hidden-variable story that the same card then says Bell rules out.

| axis | score | sub-scores |
|---|---|---|
| legibility | 88 | plain_reads_alone=88: 'do these two things move together?' and 'tighten the spring and they shadow each other; cut it and each swings alone' read alone; the formula ⟨AB⟩ − ⟨A⟩⟨B⟩ is given with words. |
| educational | 65 | analogy_fidelity_honest=42 (rater_confidence 60, card states none): Card states none. The spring is a causal, local mechanism producing correlation — exactly the local-hidden-variable picture that CHSH/Bell (invoked two sentences earlier) excludes for quantum correlations; 'knows about' also suggests signalling. The card names no place where the analogy breaks. · technical_para_correct_enough=88: Centered correlation, connected two-point function with exponential decay under a mass gap, CHSH/Bell, cluster expansion and Wick rotation are all stated correctly; no file or count cited to spot-check. |
| interestingness | 50 | curiosity_hook=50: 'ruling out local hidden variables when the link is too strong' is a hook but is asserted, not explained. |

The definitional content is accurate and the QFT link (gap ⇒ exponential decay of the two-point function) is exactly the right thing for a visitor to take away. The analogy chosen undercuts the entry's own Bell sentence: coupled pendulums are the textbook *classical* correlation model, so a reader is handed the picture Bell forbids without being told so.

## glossary#cross-entropy-kl
Packing for the wrong weather is an exact, textbook-faithful picture of cross-entropy and KL, and the Gibbs anchor file verified sorry-free and axiom-free with guards.

| axis | score | sub-scores |
|---|---|---|
| legibility | 90 | plain_reads_alone=90: 'Cross-entropy is the total baggage bill you pay encoding real events ... KL divergence is the surcharge' reads alone and the LM-training sentence lands without jargon. |
| educational | 77 | analogy_fidelity_honest=62 (rater_confidence 88, card states none): Card states none. Expected code length under the wrong code (cross-entropy) and the excess over the optimum (KL) is the literal information-theoretic reading, so the analogy is nearly exact; 'an umbrella every day' is one wrong decision rather than a code, a small leak; no where-it-breaks clause. · technical_para_correct_enough=92: H(p,q), D_KL = H(p,q) − H(p), Gibbs' inequality correct; verified Foundations/InformationTheory/CrossEntropyKL.lean header 'Zero axioms, zero sorry' and `assert_no_sorry` guards on `gibbs_inequality`, `klDivD_nonneg`, `klDivD_eq_zero_iff` (:524-533). |
| interestingness | 60 | curiosity_hook=60: 'you can never come in under the true entropy by guessing wrong' and 'driving that surcharge toward zero is precisely what training a language model does' name a stake the persona cares about. |

This is what a glossary card should be: the analogy is the actual meaning of the quantity, the formulas follow, and the Lean status line was confirmed at source including the guard names. The LM-training tie-in is accurate (minimizing cross-entropy) and gives a CS sophomore a reason to care.

## glossary#dependency-dag
IKEA instructions are an exact analogy for a DAG with a topological order; accurate and readable, with little to make a visitor curious.

| axis | score | sub-scores |
|---|---|---|
| legibility | 92 | plain_reads_alone=92: 'you must attach the legs before the seat, and you can never be told to undo a finished step' reads alone; 'declarations' and 'Lean elaborates' are the only technical words. |
| educational | 75 | analogy_fidelity_honest=62 (rater_confidence 88, card states none): Card states none. Assembly steps with no loops = DAG; 'you can always read off a valid build order' = topological sort, exact. Leak: an IKEA sheet is one fixed linear order while a DAG admits many; unstated. · technical_para_correct_enough=88: DAG, topological order and Lean's elaboration order are correct; the dashboard claims (graph lenses, universe metrics, pillars as sub-DAGs) are consistent with the rest of the glossary; nothing file-level to spot-check. |
| interestingness | 35 | curiosity_hook=35: 'each pillar is a connected piece of it aimed at a single target' is the only stake; no surprise or open question. |

Correct and instantly graspable. The card is purely definitional and does not tell the reader anything they could not have guessed from 'directed acyclic graph' once explained; that is fine for a glossary but earns no interestingness.

## glossary#deriv-fderiv
Zoom-in-until-it-looks-straight is the right picture and the Mathlib definitions are stated correctly; a reference entry with no hook.

| axis | score | sub-scores |
|---|---|---|
| legibility | 78 | plain_reads_alone=78: 'Zoom in close enough on any smooth curve and it stops looking curved' reads alone; the second half ('ContinuousLinearMap', 'HasFDerivAt', 'normed spaces') is Lean/Mathlib vocabulary, linked but not glossed. |
| educational | 77 | analogy_fidelity_honest=62 (rater_confidence 88, card states none): Card states none. Tangent-line zoom = best linear approximation is the definition; 'the grown-up version returning the whole best linear map' correctly distinguishes fderiv; no leak of note, no where-it-breaks clause. · technical_para_correct_enough=92: `deriv f x : 𝕜`, Fréchet derivative as the unique CLM with f(x+h) = f(x) + Lh + o(‖h‖), and `HasDerivAt`/`HasFDerivAt` as the characterising propositions are all correct Mathlib. |
| interestingness | 25 | curiosity_hook=25: No surprise or stake; the Euler–Lagrange mention is the only pointer to why the project needs this. |

Accurate reference material. The plain card's second sentence drifts into Lean identifiers that a first-time visitor cannot parse, which is why legibility is not higher. Nothing here would make a reader click further.

## glossary#determinant
The unit-square-to-parallelogram picture is exact, and the 'no single volume factor in infinite dimensions' remark correctly motivates the operator-spectrum definition PhysProof uses.

| axis | score | sub-scores |
|---|---|---|
| legibility | 90 | plain_reads_alone=90: 'watch what happens to the little unit square ... the determinant is the factor by which its area or volume changed' reads alone. |
| educational | 78 | analogy_fidelity_honest=65 (rater_confidence 90, card states none): Card states none. Signed volume scaling, zero = collapse = no inverse, det(T − λI) = 0 for eigenvalues — all literal; the closing infinite-dimensional caveat is itself a where-it-breaks note for the picture, which lifts the score. · technical_para_correct_enough=92: det as signed volume, singular iff det = 0, characteristic polynomial, spectrum via failure of bounded inverse, `Matrix.det` in Mathlib — all correct. |
| interestingness | 40 | curiosity_hook=40: 'In infinite dimensions no single volume factor exists, so PhysProof instead detects collapse directly' is a modest but real surprise. |

Textbook-correct and unusually careful about the finite/infinite boundary, which is the point where a sophomore's intuition needs adjusting. The card is longer than most (143 words) but every sentence earns its place.

## glossary#distribution
The running-average-thermometer analogy is good and the Wightman motivation correct, but the paragraph's 'PhysProof does not yet have a standalone distribution-theory module' is false: `Analysis/Distribution/` holds two ~450-line modules.

| axis | score | sub-scores |
|---|---|---|
| legibility | 88 | plain_reads_alone=88: 'a doctor who can never measure your exact temperature at a single instant, only the running average a thermometer reports' reads alone; ∫δ(x)φ(x)dx = φ(0) is given with words. |
| educational | 50 | analogy_fidelity_honest=55 (rater_confidence 78, card states none): Card states none. Averaging against a smooth window = pairing with test functions is faithful and the delta as 'mascot' is apt; a thermometer has one fixed kernel while a distribution is probed by *all* test functions, and the derivative hand-off has no thermometer analog; no where-it-breaks clause. · technical_para_correct_enough=45: Definition, ⟨T′,φ⟩ = −⟨T,φ′⟩ and operator-valued fields are correct, but the closing claim is stale: `PhysProof/Analysis/Distribution/TemperedDistribution.lean` (444 lines, '@dashboard id: tempered_dist', Dirac delta included) and `OperatorValuedDistribution.lean` (463 lines) exist. |
| interestingness | 50 | curiosity_hook=50: 'no honest function is infinite at one point and zero elsewhere, but the rule ... always returns a sensible number' names the delta paradox and its resolution. |

Good pedagogy undone by a stale status sentence. A visitor told 'the concept is carried implicitly' would not look for the tempered-distribution module that actually exists and is a prerequisite of the Wightman layer. The mathematics and the physics motivation are otherwise sound.

## glossary#effort-protocol
'A climbing route that won't let you call it impossible until you've logged real attempts' is a faithful picture of the attempt ladder; one threshold (≥200k tokens) was retired in s713 per the doc itself.

| axis | score | sub-scores |
|---|---|---|
| legibility | 75 | plain_reads_alone=75: The climbing image reads alone and 'The protocol turns giving up into something you have to qualify for' is clear; 'proof obligation', 'RED', 'Mathlib' and 'sorry' are unglossed. |
| educational | 66 | analogy_fidelity_honest=60 (rater_confidence 82, card states none): Card states none. Route-with-gates = per-target minimums, and each gate in the card corresponds to a row of the doc's table; the analogy has no notable leak but no where-it-breaks clause either. · technical_para_correct_enough=72: ≥5 attempts, ≥3 families, ≥3 probes, ≥1 Mathlib search, ≥1 counterexample match docs/EFFORT-PROTOCOL.md:50-54; '≥ 200k tokens spent' is stale — line 55 replaces it with per-tier quotas and notes 's713 fix: the old blanket ≥200k here contradicted the quota table'. |
| interestingness | 55 | curiosity_hook=55: 'the target hasn't earned the right to a sorry yet' and 'turns giving up into something you have to qualify for' invert the usual meaning of giving up — a real hook. |

A process entry that a visitor can actually enjoy, because the inversion (you must qualify to give up) is genuinely unusual. The gates listed match the doc except the token floor, which the doc explicitly retired; the technical paragraph also needs 'RED' explained rather than quoted.

## glossary#empirical-pill
Departures-board-as-lapel-badge describes the UI element accurately and the card is explicit that 'the pill itself proves nothing'; low stakes for a visitor, honest scoping.

| axis | score | sub-scores |
|---|---|---|
| legibility | 82 | plain_reads_alone=82: 'the departures board at an airport, compressed into a lapel badge' reads alone; 'TestablePrediction modules' and '1σ bounds check' are unglossed. |
| educational | 72 | analogy_fidelity_honest=62 (rater_confidence 80, card states none): Card states none, but 'a headline, not a proof. The pill itself proves nothing' is an explicit scope clause that plays the where-it-breaks role; the board image maps headline count, per-domain skyline and amber flag one-to-one; a departures board is live while the pill aggregates static results (minor). · technical_para_correct_enough=82: Describes a header element (count, per-domain silhouette, failing-row count, strict 1σ cross-join in the modal) consistent with dashboard/src/atlas/ui/margin.js and the validation framework; 'status: N/A (display tally)' is the honest label; not pixel-verified. |
| interestingness | 45 | curiosity_hook=45: 'math checked against nature' is a stake, but the card promises no surprise beyond a scoreboard. |

A UI-element entry that is careful not to overclaim — the disclaimer sentence is exactly what a reader needs before trusting a badge. The technical paragraph is descriptive and consistent with the atlas sources; there is no Lean claim to check and little to draw a visitor in.

## glossary#evidence-flood
A ripple-outward picture with a precise 'Where the picture breaks' clause (reach ≠ aboutness); the technical paragraph is shader-level implementation notes (`u_pulseDir`, MARGIN→REACH) that verified but teach a visitor nothing.

| axis | score | sub-scores |
|---|---|---|
| legibility | 62 | plain_reads_alone=62: 'Drop a stone in a pond and watch the rings spread' reads alone, but 'a cited datum on the Proof Atlas', 'selection pulse', 'bedrock' and the title-block MARGIN/REACH rows assume the atlas UI; a first-time visitor has no referent. |
| educational | 85 | analogy_fidelity_honest=85 (rater_confidence 85, card states none): Card states none numerically but names the break precisely: '"reaches" means a dependency path exists, never that the datum is what those statements are about; a datum mentioned once in a lemma's working reaches everything downstream'. That is exactly the leak of forward reachability, so the card is honest about its own picture. · technical_para_correct_enough=85: `u_pulseDir` verified in dashboard/src/atlas/gl/points.js:58 ('+1 inward (ancestry), -1 outward (the evidence flood)'); MARGIN→REACH verified in atlas/main.js:524 and atlas/ui/margin.js:88; reduced-motion behaviour not verified. |
| interestingness | 40 | curiosity_hook=40: 'the mirror image of the usual selection pulse' is the only hook; the honest 'nothing is being proved by it' correctly deflates stakes. |

Secondary persona delta: Mischa: legibility +20 (atlas vocabulary is his own)

The breaks clause here is the model the rest of the shard lacks — one sentence that says what the animation does *not* mean. Against that, the entry is written for someone already standing in the atlas: the technical paragraph names a GLSL uniform and a title-block row, which is documentation for the maintainer, not education for the visitor. Note the mechanical `where_breaks` detector scored this 0 because its regex lacks the phrase 'where the picture breaks'.

## glossary#falsifiability-decomposition
Counterfeit-bill (watermark glance vs endless ledger search) carries the decidable/semi-decidable split well, and the card's own 'The catch' sentence names the noncomputability limit; the Separation.lean claims verified.

| axis | score | sub-scores |
|---|---|---|
| legibility | 70 | plain_reads_alone=70: 'Spotting a bad watermark is one finite glance' vs 'finding one valid witness in an endless ledger' read alone; the A1–A4 labels ('cold substrate', 'off measurement', 'self-encoding') are project shorthand the persona has not met. |
| educational | 82 | analogy_fidelity_honest=72 (rater_confidence 78, card states none): Card states none, but 'The catch: even the "decidable" half is honestly noncomputable, resolving through classical real-comparison oracles' is a where-it-breaks clause for the watermark half. Leak left unstated: 'you can confirm a success but never finish ruling it out' assumes an enumerable, checkable witness set, which the card treats as automatic. · technical_para_correct_enough=92: Verified in Foundations/Awareness/Separation.lean: `theorem isAware_iff_core_and_witnessed` (:163), `noncomputable def decidableThermodynamicGrounding` (:178) and `decidableEmpiricallyAnchored` (:188), header 'Zero axioms, zero sorrys', `assert_no_sorry` guards (:198-201); 'the iff itself is a trivial reassociation' is an honest self-assessment. |
| interestingness | 68 | curiosity_hook=68: 'even the "decidable" half is honestly noncomputable' is a real reversal, and 'confirm-but-can't-exhaust asymmetry is precisely Popperian falsifiability' ties it to a stake the persona knows. |

A demanding idea (semi-decidable vs decidable cores of a predicate) made concrete with a well-chosen two-speed analogy, and the entry is candid twice over — the iff is 'a trivial reassociation', and the decidable half is classical, not algorithmic. The A1–A4 shorthand in the card is the barrier for a first visit.

## glossary#fine-structure-constant
A 'master volume knob' for electromagnetism, with the exact rational, the CODATA shift theorems and the 3.1σ claim all found at source; the card hides that α runs with energy.

| axis | score | sub-scores |
|---|---|---|
| legibility | 90 | plain_reads_alone=90: 'a single master volume knob that sets how loudly light and electric charge talk to each other' reads alone; 'pure number with no units' is explained. |
| educational | 68 | analogy_fidelity_honest=50 (rater_confidence 70, card states none): Card states none. Coupling-as-volume-knob is apt for a dimensionless coupling, but 'the same knob whether you are in a lab on Earth or a galaxy far away ... for every observer alike' hides that α runs with energy scale (≈1/128 at the Z mass), a leak a physics sophomore may already know; no where-it-breaks clause. · technical_para_correct_enough=85: Verified in Validation/FundamentalConstantsTest.lean: `value := 137035999177 / 1000000000` (:213), `alpha_codata_shift_detected` (:404) and `alpha_codata_shift_is_3_1_sigma` (:426); CODATA 2022 value correct. The quoted interval '[137, 137.04]' is looser than the file's YAML theory_bound '[137.03, 137.04]', and 'traced to the Northwestern g-2' follows the file's own attribution. |
| interestingness | 70 | curiosity_hook=70: 'proves the 2018 and 2022 measurement intervals are disjoint, capturing a real 3.1σ shift as a theorem' is a surprising use of a proof assistant — metrology tension as a kernel-checked fact. |

The strongest 'why would you formalize that?' answer in the shard: two official values of the same constant, proved not to overlap. The technical paragraph's numbers and theorem claims were confirmed. The knob analogy would be honest with one clause about running couplings; as written it asserts a constancy across observers that is true of spatial location but not of energy scale.

## glossary#first-person-voice-tension
'The single locked door the framework refuses to pick' is a strong image and the file facts (exactly two sorry terms, zero axioms, DO NOT DISCHARGE) verified; the card is dense with permanent-sorry/degenerate-witness jargon for a first visit.

| axis | score | sub-scores |
|---|---|---|
| legibility | 58 | plain_reads_alone=58: The thesis sentence reads alone ('when a machine writes "I understand," none of the four conditions can adjudicate whether that "I" is sincere'), but 'typed Prop', 'degenerate witness', 'permanent-by-design sorry tagged DO NOT DISCHARGE', 'docstring' are four unglossed project/Lean terms in one card. |
| educational | 81 | analogy_fidelity_honest=70 (rater_confidence 80, card states none): Card states none, but it names the twist in its own picture: the door 'could be closed cheaply with a degenerate witness — but discharging it would erase the marker rather than answer the question', i.e. the lock is deliberate, which is the where-it-breaks note a reader needs. · technical_para_correct_enough=92: Verified in Foundations/Metatheory/ChiangTest.lean: `first_person_voice_tension` is one of exactly two bare `sorry` proof terms (:445, :485), zero `^axiom` declarations, `DO NOT DISCHARGE` tag (:147). |
| interestingness | 75 | curiosity_hook=75: 'the closest the project comes to the hard problem of consciousness, and it deliberately stops at the threshold: the open gap is the honest answer' names the stake and the deliberate refusal. |

Secondary persona delta: Mischa: legibility +25 (permanent-sorry and CANDOR vocabulary are his own conventions)

For the persona this is the most intriguing entry in the shard — a proof that is kept unproved on purpose, at the edge of the hard problem — and the file claims behind it are exact. It is also the least self-contained: a sophomore has to guess what a typed Prop, a degenerate witness and a permanent sorry are before the punchline ('leaving the door shut is the statement') can land.

## glossary#gaussian-measure
A bell curve stretched over a space of whole functions is the right mental image and the file status (zero sorry terms, s347 unconditional witness, one private axiom) verified exactly; the card omits that infinite-dimensional Gaussians have no density and that most translations are singular.

| axis | score | sub-scores |
|---|---|---|
| legibility | 65 | plain_reads_alone=65: 'the familiar bell curve ... stretched over an infinite-dimensional space of whole functions' reads alone, but 'covariance operator C = (−Δ+m²)⁻¹', 'generating functional μ̂(ξ)' and 'Cameron-Martin theorem' arrive unglossed within four sentences. |
| educational | 70 | analogy_fidelity_honest=48 (rater_confidence 70, card states none): Card states none. Bulge widths = covariance and 'a free QFT literally is one of these giant bell curves' are faithful; 'slide this bell along certain directions and it stays recognizably the same shape, just reweighted' hides the whole point of Cameron–Martin — in almost all directions the translate is *singular*, and there is no bell-curve density at all in infinite dimensions; no where-it-breaks clause. · technical_para_correct_enough=92: Characteristic functional and free-field covariance correct; verified Analysis/FunctionalIntegral/GaussianMeasure.lean: 'zero sorry proof-terms' header, `theorem GaussianCharFunctionHolds.placeholder_unconditional` (:431, 'closed session 347 iter 4'), `private axiom cameron_martin_withDensity_axiom` (:781). |
| interestingness | 58 | curiosity_hook=58: 'A non-interacting quantum field theory, written as a Euclidean path integral, literally is one of these giant bell curves' is a genuine surprise for a sophomore who has seen only finite Gaussians. |

Technically the most carefully verified entry in this batch — the session number, the theorem name and the lone private axiom all match the file. The analogy earns its surprise (free QFT = a Gaussian) but then reassures the reader precisely where infinite dimensions bite: 'stays the same shape' is what fails for all but the Cameron–Martin directions.

## glossary#hamiltonian
Clock-mainspring-as-energy-and-driver is a memorable two-in-one image; the physics paragraph is correct and links Stone's theorem and essential self-adjointness to the mass gap cleanly.

| axis | score | sub-scores |
|---|---|---|
| legibility | 82 | plain_reads_alone=82: 'read it as a dial and it shows the system's allowed energies; let it run and that same object drives how the state turns' reads alone; 'essential self-adjointness' and 'Stone's theorem' are named, not explained. |
| educational | 70 | analogy_fidelity_honest=50 (rater_confidence 70, card states none): Card states none. Mainspring tension that both *is* stored energy and *causes* the hands to sweep captures H as spectrum-and-generator; the leak is that a mainspring unwinds (energy spent, dissipative) while H is conserved and evolution is unitary; no where-it-breaks clause. · technical_para_correct_enough=90: Self-adjoint H, Schrödinger equation, e^{−iHt/ℏ} as a one-parameter unitary group, Stone's theorem, essential self-adjointness for unbounded H, mass gap as strictly positive jump above the ground state — all correct; nothing file-level cited. |
| interestingness | 55 | curiosity_hook=55: 'energy and time-flow are two faces of one operator' and 'the whole prize sits in the bottom of its spectrum' give a stake but no surprise beyond the standard story. |

A well-built bridge entry: it takes a term every physics sophomore has met and points it at the one property (the bottom of σ(H)) that the project's headline problem is about. The mainspring picture is vivid but dissipative where the Hamiltonian is not, and the card does not say so.

## glossary#harmonic-oscillator
The bowl/ladder/elevator-button picture is good, but the technical paragraph's status ('two analytic leaf lemmas remain open ... 14 sorry tokens ... do not call the file sorry-free') is stale: the file header now says 'Remaining sorry: NONE ... zero sorry tokens' and all 20 sorry-db entries for it are done.

| axis | score | sub-scores |
|---|---|---|
| legibility | 88 | plain_reads_alone=88: 'a ball in a perfectly parabolic bowl, but a quantum one: it can only sit on a ladder of evenly spaced energy rungs' and 'elevator buttons' read alone; [a,a†] = 1 is glossed as 'their mismatch'. |
| educational | 52 | analogy_fidelity_honest=58 (rater_confidence 80, card states none): Card states none. Evenly spaced rungs, zero-point floor, a†/a as up/down buttons, Hermite functions as the rung-states are all faithful; 'a ball in a bowl' suggests a localized object where the stationary states are delocalized standing waves; no where-it-breaks clause. · technical_para_correct_enough=45: CCR, number operator, Hermite basis correct and `theorem ccr` (:274) / `hermiteFunction_eigenstate` (:527) exist, but the status is stale in the under-claiming direction: Physics/Quantum/HarmonicOscillator.lean:66-69 reads 'Remaining sorry: NONE ... all three are fully proved, the file contains zero `sorry` tokens', and `.sorry-db` lists `creation_annihilation_L2_adjoint`, `hermiteFunction_orthonormal`, `coherentState_eigenstate` (the 'open' lemmas) as done; '14 sorry tokens' and '16 of 18' no longer hold. |
| interestingness | 55 | curiosity_hook=55: 'even the bottom rung floats a little above the floor (the zero-point energy)' and 'physics' most reused solvable model' are the hooks. |

Pedagogically one of the cleanest physics cards, and its error is the honest kind — it understates what is proved. But a status paragraph whose specific counts (14 tokens, 16 of 18, two open lemmas) contradict the anchor file's own header is exactly what a glossary reader would take as current, and the instruction 'do not call the file sorry-free' is now wrong.

## glossary#higgs-symmetry-breaking
The balanced-pencil picture is standard and readable; it leaks in the usual way (spatial vs internal direction; gauge symmetry cannot break, per Elitzur — which the file itself carries as an axiom) and the card does not say so; the two named axioms verified.

| axis | score | sub-scores |
|---|---|---|
| legibility | 90 | plain_reads_alone=90: 'Balance a pencil perfectly on its tip ... it must topple some way, and the moment it does, the all-directions-alike symmetry is hidden' reads alone; 'adjoint Higgs' and 'SU(5)' are named, not explained. |
| educational | 67 | analogy_fidelity_honest=42 (rater_confidence 62, card states none): Card states none. The pencil breaks a *global* rotation in *physical* space; the Higgs VEV picks a direction in internal gauge space, and by Elitzur's theorem a gauge symmetry does not spontaneously break at all — the file cites `ElitzurTheoremHolds.placeholder` for precisely this — yet the card offers no where-it-breaks clause. · technical_para_correct_enough=92: 24 − 12 = 12 massive bosons correct; verified Physics/GUT/SymmetryBreaking.lean: `axiom ElitzurTheoremHolds.placeholder` (:688), `axiom FmsMechanismHolds.placeholder` (:713), `assert_no_sorry` on `gutBreakingVEV_hermitian`/`_traceless`/`stabilizer_is_standard_model` (:760-762), no code sorry. |
| interestingness | 55 | curiosity_hook=55: 'the choice of which way to fall is what hands certain bosons their mass' is the stake; the doublet-triplet mention in the paragraph is the real open problem but is not explained. |

The technical paragraph is a model of honest accounting (what is proved, what rides on which named axiom), confirmed line by line. The card uses the most common Higgs analogy and inherits its most common flaw: it presents a gauge phenomenon as a global one, and the very theorem that says why that is subtle (Elitzur) is the file's first axiom.

## glossary#honesty-self-test
Smoke detectors tested with a controlled match is an exact picture of a regression test on fraud detectors; script, corpus (five fixtures) and results file all exist.

| axis | score | sub-scores |
|---|---|---|
| legibility | 80 | plain_reads_alone=80: 'once a month you walk around lighting a controlled match under each one to confirm it still shrieks' reads alone; 'exfalso dodge' and 'circular axiom discharge' are unglossed but framed as 'known fakes'. |
| educational | 72 | analogy_fidelity_honest=62 (rater_confidence 88, card states none): Card states none. Planted fakes + clean controls = positive and negative test cases; 'alarm-on-the-alarms' is the literal design; no leak of note, no where-it-breaks clause. · technical_para_correct_enough=82: Verified: scripts/test-honesty-detectors.py (CORPUS_DIR = tests/honesty-fraud-corpus), five fixtures on disk (axiom_discharge, conditional_form, conjunct_independence, construction_tautology, degenerate_witness), `.honesty-self-test.json`; the paragraph's detector list (unused-hypothesis, totalised-operator-axiom, tautology) was not matched one-to-one against fixtures. |
| interestingness | 58 | curiosity_hook=58: 'A detector that has quietly stopped sounding against its own planted fake is itself the emergency' names the stake — a silent regression in the honesty machinery. |

A process entry that explains itself: what is planted, what must fire, what must stay silent, and why that protects every other claim. The script and corpus exist. It is candid that this is 'a Python test of the tooling, not a Lean theorem'.

## glossary#implicit-arguments
The coffee-order analogy maps explicit/implicit/instance/strict-implicit binders accurately; correct Lean, no hook.

| axis | score | sub-scores |
|---|---|---|
| legibility | 85 | plain_reads_alone=85: 'you say "large oat latte" out loud but the barista silently infers the cup size band and that it goes on your usual tab' reads alone for a CS sophomore; binder syntax is shown with each role named. |
| educational | 76 | analogy_fidelity_honest=60 (rater_confidence 85, card states none): Card states none. Stated/inferred/usual-tab = explicit/implicit/instance is faithful and strict-implicit 'held back until something forces it' is the actual semantics; no where-it-breaks clause. · technical_para_correct_enough=92: () / {} / [] / ⦃⦄ semantics, elaborator vs caller, coercion insertion and the instance-diamond hazard are all correct. |
| interestingness | 30 | curiosity_hook=30: 'why a Mathlib call often looks far shorter than its full signature' is the only mild hook. |

Accurate Lean reference with a friendly analogy. Nothing here surprises, which is appropriate for a syntax entry.

## glossary#isaware-predicate
A four-station inspection with no partial credit is an exact picture of the A1–A4 conjunction; every claim about Core.lean (A2 = 0 < T, zero sorrys, zero axioms) verified.

| axis | score | sub-scores |
|---|---|---|
| legibility | 85 | plain_reads_alone=85: Each station is put in plain words — 'does it run somewhere warm enough that erasing a bit actually costs energy (A2)', 'do its predictions land on the real measurements within a tolerance' — and 'no averaging, no partial credit' explains the conjunction. |
| educational | 80 | analogy_fidelity_honest=68 (rater_confidence 85, card states none): Card states none, but 'this is a deliberately modest structural test — it is explicitly not a claim of consciousness or sentience' is a scope clause that names where 'certificate' could mislead; the four paraphrases match the definitions. · technical_para_correct_enough=92: Verified Foundations/Awareness/Core.lean: `def ThermodynamicGrounding` (:190) is strictly positive temperature per the header, `def IsAware` (:249) is the conjunction, header states 'zero proof-term sorrys and zero axiom declarations'. |
| interestingness | 50 | curiosity_hook=50: The hook is the disclaimer itself — a formal 'awareness' predicate that disowns consciousness — but the card does not say what passing it would mean for a machine. |

The clearest of the AWARENESS-cluster entries for a first visit: four stations, plain words, a conjunction, and an explicit disclaimer. Verified at source. It would be more interesting if it said that PhysProof itself is claimed to pass the inspection (that appears only under `witness depth`).

## glossary#laplacian
Spring-network stiffness matrix is the literally correct picture of L = D − A; short, accurate, low stakes.

| axis | score | sub-scores |
|---|---|---|
| legibility | 88 | plain_reads_alone=88: 'every edge of the graph is a spring tying two nodes together, and the Laplacian L = D − A is the stiffness matrix of that whole contraption' reads alone. |
| educational | 78 | analogy_fidelity_honest=65 (rater_confidence 90, card states none): Card states none. L *is* the stiffness matrix of unit springs, zero eigenvalues count components, λ2 measures the floppiest connection — the analogy is the mathematics; no where-it-breaks clause needed for the picture, only for the 'information sloshing' flourish. · technical_para_correct_enough=90: Definition L = D − A, zero eigenvalues = components, λ2 = spectral gap — correct; nothing file-level to check. |
| interestingness | 40 | curiosity_hook=40: 'how easily a wiggle, or a piece of information, sloshes from one side of the network to the other' hints at a stake without naming one. |

Correct and compact. Read next to `cheeger` and `algebraic connectivity` it forms a coherent mini-course, though the three entries do not agree on Laplacian normalization.

## glossary#logarithm
The question-counter (twenty questions) is an exact picture of log₂ and the nats/bits rescaling to Landauer's ln 2 is correct.

| axis | score | sub-scores |
|---|---|---|
| legibility | 92 | plain_reads_alone=92: 'Playing twenty-questions on 8 equally likely options takes exactly 3 yes/no splits because 2³ = 8' reads alone. |
| educational | 78 | analogy_fidelity_honest=65 (rater_confidence 92, card states none): Card states none. Number of halvings = log₂ is the definition of information in bits; 'only the unit on the steps changes' is exact for base change; no meaningful leak. · technical_para_correct_enough=92: log₂N = ln N / ln 2, 1 nat = 1/ln 2 ≈ 1.4427 bits, and the ln 2 in Landauer's bound — all correct; 'no single Lean anchor of its own' is an honest scope line. |
| interestingness | 45 | curiosity_hook=45: 'the specific factor ln 2 is the very constant that surfaces in Landauer's bound' is a small, real connection. |

A foundational entry done right: an analogy that is the definition, a correct conversion, and one thread to the project's thermodynamic through-line.

## glossary#lp-space
Infinitely many faders with finite total energy is exact for ℓ²; the DiagonalOperator.lean claims (ℓ² carrier, axiom-free Stone isometry s584, Nelson axiom only for essential self-adjointness) verified.

| axis | score | sub-scores |
|---|---|---|
| legibility | 78 | plain_reads_alone=78: 'a music mixing board with infinitely many faders ... whose total energy Σ|aₙ|² stays finite' reads alone; the last sentence's `lp (fun _ : ℕ => ℂ) 2` and 'unbounded diagonal operator' are unglossed. |
| educational | 78 | analogy_fidelity_honest=65 (rater_confidence 90, card states none): Card states none. Square-summable fader levels is the definition of ℓ²; 'the far-out faders trail off fast enough' is the convergence condition; no meaningful leak. · technical_para_correct_enough=92: Verified Analysis/UnboundedOperator/DiagonalOperator.lean: carrier `lp (fun _ : ℕ => ℂ) 2` (:8), 'unconditional global Stone isometry' 'axiom-free (s584)' (:71), essential self-adjointness 'via the Nelson axiom' explicitly not retired (:31). |
| interestingness | 40 | curiosity_hook=40: 'the carrier on which it builds its first genuinely unbounded diagonal operator' hints at a milestone without saying why unboundedness is hard. |

Definition-exact analogy and a status paragraph whose three distinct trust claims (sorry-free, axiom-free isometry, axiom-dependent self-adjointness) each match the file. The persona would need one sentence on why 'unbounded' is the interesting word.

## glossary#mass-gap
Energy ladder with a gap above the vacuum is the right picture and the Clay stake is named; 'why the strong nuclear force dies within a nucleus' conflates the YM glueball gap with pion-mediated nuclear range, unflagged.

| axis | score | sub-scores |
|---|---|---|
| legibility | 92 | plain_reads_alone=92: 'an energy ladder whose bottom rung is the vacuum ... a fixed gap you must clear before any excitation appears' reads alone; Δ > 0 is explained as 'the lightest particle's mass'. |
| educational | 62 | analogy_fidelity_honest=45 (rater_confidence 65, card states none): Card states none. Ladder-with-gap = spectral gap is exact and 'massive carriers fade exponentially' is Yukawa; the leak is 'exactly why the strong nuclear force dies within a nucleus' — nuclear range is set by the pion mass (chiral symmetry breaking), while the YM gap is about glueballs/confinement, and the card offers no where-it-breaks clause. · technical_para_correct_enough=78: 'The smallest positive eigenvalue Δ > 0 of a Hamiltonian' should be the infimum of the spectrum above the vacuum (not necessarily an eigenvalue), acceptable for the persona; the Clay link is right; no Lean anchor cited in an entry for the project's headline problem. |
| interestingness | 62 | curiosity_hook=62: 'there is simply no cheaper way to disturb the vacuum' plus the Millennium Prize stake is a real hook. |

The single most important term in the project gets a clear, short card that a sophomore can read in thirty seconds. Two things hold it back: the nuclear-force sentence repeats a popular conflation a physicist would flag, and — uniquely among the physics entries with Lean anchors — this one names no file, so the reader is not pointed to `hasMassGap` or the 2D SU(N) toy model.

## glossary#matrioshka-brain
Nesting-doll shells cascading waste heat outward is a faithful picture of the Landauer-limited stellar computer; the card is honest that there is no Lean anchor.

| axis | score | sub-scores |
|---|---|---|
| legibility | 90 | plain_reads_alone=90: 'each doll is a shell wrapped around a star: the innermost shell drinks the raw sunlight ... then radiates its waste heat outward, where the next, cooler shell catches it' reads alone. |
| educational | 72 | analogy_fidelity_honest=60 (rater_confidence 82, card states none): Card states none. Cooler shell ⇒ cheaper erasure per Landauer is correct and 'the limit ... is pure thermodynamics' matches; the card does not say that Carnot efficiency between shells, not Landauer alone, sets the work budget; no where-it-breaks clause. · technical_para_correct_enough=85: Landauer bound, temperature-gradient framing, contrast with the ultimate laptop (mass-energy and c) correct; 'PhysProof has no Lean anchor for this concept' is an honest scope statement. |
| interestingness | 55 | curiosity_hook=55: 'the limit on this machine is not how cleverly you build it but pure thermodynamics' names a surprise for a reader who expects engineering limits. |

A well-chosen 'reference context' entry: readable, physically sound, and explicit that it anchors intuition for A2 rather than a theorem. The persona will enjoy it and correctly not expect to find it in the code.

## glossary#module-dag
Files-as-dots with backward reachability turning plumbing into 'an ordered space you can do real topology on' is faithful to the Alexandrov reading; `ModuleDAG`/`ImportLE` verified, but 'opaque axiom-schemas ... research skeleton' is partly stale since s711/s713.

| axis | score | sub-scores |
|---|---|---|
| legibility | 62 | plain_reads_alone=62: The dots-and-arrows opening reads alone, but 'contagion', 'sheaf of sorries' and 'Alexandrov topology' arrive in one sentence with no gloss; a sophomore can picture the graph and not the topology claim. |
| educational | 62 | analogy_fidelity_honest=55 (rater_confidence 78, card states none): Card states none. Reverse-reachability inducing a preorder, and a preorder giving an Alexandrov topology with 'near' and 'downstream', is the actual construction; the card does not say the topology is trivial as geometry (every up-set open) so 'real topology' overpromises; no where-it-breaks clause. · technical_para_correct_enough=70: Verified `structure ModuleDAG` (SheafOfSorries.lean:140) and `def ImportLE` (:151); 'opaque axiom-schemas and permanent sorrys ... research skeleton' is partly stale — since s711/s713 the three H-propositions are definitional Props with proved `_unconditional` witnesses; what remains are the two paper-§6 falsifier axioms (`axiom correspondence_falsifier_specified_to_H1` :392) and their honest-sorry companions (:428). |
| interestingness | 50 | curiosity_hook=50: 'the import graph stops being mere plumbing and becomes a geometric object' is a hook, though the card does not say what question the geometry answers. |

Secondary persona delta: Mischa: legibility +20 (sheaf/contagion are his own terms)

The definitions cited are real and the entry is careful to call them 'honest and well-formed'. The framing of the surrounding module as a research skeleton predates the s711/s713 promotion of the cohomology propositions; the two falsifier axioms it alludes to do remain. For the persona the card stops one sentence short of saying what 'doing topology on the import graph' is for.

## glossary#node-temperature
Stovetop-burner glow is a fine picture and the card honestly says 'no real heat, no physical law', but both card and paragraph describe the metric as edit churn while `compute_temperature` measures sorry-elimination rate (proofs per session, 20-session window).

| axis | score | sub-scores |
|---|---|---|
| legibility | 90 | plain_reads_alone=90: 'a stovetop burner just after cooking: a ring you stirred a lot a moment ago still radiates heat, while one untouched all evening is stone cold' reads alone. |
| educational | 50 | analogy_fidelity_honest=55 (rater_confidence 60, card states none): Card states none, but 'no real heat, no physical law, just a script measuring edit churn' is a where-it-breaks clause; the stated mapping is wrong, though — the script counts proofs completed per session from `.sorry-db` attempt_history, not edits — so the burner glow tracks proving activity, not editing. · technical_para_correct_enough=45: 'measuring how recently and how intensely a module has been edited' mischaracterizes the metric: scripts/compute-universe-metrics.py:781-819 `compute_temperature` is documented as 'rate of sorry elimination per module over recent sessions' and computes recent successful proofs / 20-session window. 'Not a physical temperature or a Lean theorem' is right. |
| interestingness | 30 | curiosity_hook=30: 'the burner glow of the codebase, telling you where the cooking is happening' is the only hook; no stake. |

The entry is admirably candid that the thermodynamic dressing is borrowed, and the analogy would fit the real metric as well as the stated one. But a glossary is where a visitor learns what a dashboard number *is*, and this one says 'edit churn' for a quantity the script computes from proof completions. The mechanical pre-score (legibility 92) does not see this.

## glossary#nonempty-inhabited
Two boxes — one merely known non-empty, one with a chosen default marble — is an exact picture of `Nonempty` vs `Inhabited`, and the vacuity motivation is the right one for this project.

| axis | score | sub-scores |
|---|---|---|
| legibility | 85 | plain_reads_alone=85: 'one is empty, the other has at least one marble inside, and you've even pointed at a specific marble as your go-to default' reads alone; 'proof-irrelevant proposition' is glossed as 'you know something is in there, but not which'. |
| educational | 78 | analogy_fidelity_honest=65 (rater_confidence 90, card states none): Card states none. Known-nonempty vs pointed-default is the Prop/Type distinction exactly; the vacuous-quantifier motivation is correct; no meaningful leak. · technical_para_correct_enough=92: `Nonempty α : Prop` as propositional truncation, `Classical.choice : Nonempty α → α`, `Inhabited` bundling `default`, and the empty-type reading of ∀ — all correct. |
| interestingness | 45 | curiosity_hook=45: 'the embarrassing vacuous case where ... any claim about "all of its elements" is true for free' gives the persona a real reason the distinction matters. |

A Lean-idiom entry that connects to the project's honesty theme (vacuity) rather than staying syntactic, which makes it more useful than its siblings. Verified as standard Lean.

