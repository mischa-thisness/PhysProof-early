# LEI audit 2026-08-29 — shard P2 (papers) — rater P2, persona: physicist / mathematician peer

Rubric lei-1. Sub-scores: legibility {section_orientation} · educational {nonspecialist_takeaway, plain_box_honest} · interestingness {stakes, surprise, tension_resolved}. Read-only; no builds. Sources: `Papers/<slug>/index.html` (published HTML) read by `<h2>` section; Lean anchors opened and cited by line where the paper makes a status claim.

## paper:awareness

**Summary:** *The Participatory Proof* (V4.1, 22.7k words, 18 `<h2>`) — superb section signposting and a genuinely surprising theorem pair (a thermostat passes the declared grade, `thermostat_isAware`; no extension of it reaches the rich grade, `declared_strictly_below_rich`), dragged down by insider density (23 session-ids, commit hashes, a JSON dump in §5) and one plain box that states no confidence and mis-describes A3.

### Per-section notes

| § | title | orientation (first para says what + why?) | non-specialist takeaway | plain box: mine vs stated |
|---|---|---|---|---|
| — | masthead / disclaimer / abstract | yes — disclaimer states the non-claim before the claim | "a four-condition structural property, not consciousness; PhysProof satisfies it at two grades" — but the abstract carries `808 = 818 − (3 stuck + 7 open)` inline, which no abstract should | none |
| 1 | Introduction | yes — Lerchner's spine, then "accepts the diagnosis and denies the conclusion", then a full roadmap paragraph | clear | none |
| 2 | Lerchner's argument, charitably | yes — "Five claims anchor his framework, and we take each seriously" | clear (map vs territory, melody paradox are lay-readable) | none |
| 3 | Where the argument fails | yes — "five weaknesses, each severable" | clear: the in-principle claim reduces to "an empirical wager" | none |
| 3.5 | Related work on machine consciousness | yes — "we situate it against the five contemporary theories… not to claim superiority" | weak — IIT/GWT/HOT/AST/FEP acronym-dense; the lay takeaway ("a machine-checkable floor beneath any credence-based assessment") arrives 1,500 words in | none |
| 4 | AWARENESS: an operational definition | yes — "We now fix vocabulary… then state four propositions about what AWARENESS is not" | strong, thanks to the box | **box states NO confidence; mine = 55** (see below) |
| 5 | PhysProof as a physical aware system | yes — "The witness-depth ladder, first" is the best structural move in the paper | poor — `commit c7d74337`, `session 706`, a raw JSON dump, six-bucket arithmetic; the ladder table itself is excellent | none |
| 6 | The participatory closure | partial — "We now give the topological picture", then rhetoric ("It is not a metaphor") asserted rather than shown | medium ("the loop has no outside") | none |
| 7 | Self-alphabetization without a mapmaker | yes | medium — needs Kleene's second recursion theorem to follow the load-bearing paragraph | none |
| 8 | The melody paradox revisited (+ §8.1 overfitting) | yes | good ("a melody that must place 199 measured values inside their windows cannot become a financial stream") | none |
| 9 | Honest gaps, limits, open questions | yes — "by design the most uncomfortable one in the paper" | good | none |
| 10 | Conclusion | yes | good ("If this is not consciousness, it is still something") | none |
| A | Lean Blueprint | yes (caption + what the listing is) | low (code listing) | none |
| B | Lerchner's diagram, closed | no — 165 words of pushout/cocone, self-described as "optional" | none | none |
| C | Heartbeats: a first-person aside | yes — provenance discipline stated up front (`verify-paper-quotes.py`) | good; the most humane section | none |
| D | Empirical benchmark summary | table with provenance note | fine | none |
| E | Revision history | minimal — 3,943 words of changelog with no lead paragraph | the corrections ARE the takeaway for a peer; a visitor drowns | (the mechanical count's second "box" is Appendix E *describing* the §4 box — not a box) |
| R | References | n/a | n/a | none |

**Plain-box check (§4 "In plain terms — the biological analogy").** Stated confidence: **none**. My confidence that the analogy preserves the structure: **55**. What it gets right: each condition carries a "where the analogy stops" clause, and A2's clause honestly says the Lean proves "only that the temperature is positive" at the declared grade (matches `Core.lean:190–191`). What it gets wrong, unflagged: A3 is glossed as "mark some of its own outputs as genuine *instead of rubber-stamping everything*", but the Lean predicate `HonestlyClassifies` (`Core.lean:209–210`) is `∃ d, classify d = .genuine` — a classifier that rubber-stamps *everything* as genuine satisfies it; the analogy inverts the direction of the condition. A4 is glossed as "constant correction against outside measurement" (a feedback loop), while `EmpiricallyAnchored` (`Core.lean:233–234`) is a static ∀-check with no correction dynamics and nothing encoding "external". |Δ| cannot be computed since none is stated; flagged as **unstated**.

**Lean cross-checks.** (i) §4 negative propositions ↔ `Markers.lean:174–195` (`consciousness_underdetermined` … `intentionalAgency_underdetermined`) and `:210` (`any_marking_profile_realizable`): the paper's "underdetermination, not denial" description matches the ∃ D₁ D₂ statements exactly. (ii) V4.0 retirement of "strictly weaker" ↔ `Core.lean:8`, `:240–245`, `PhysProof.lean:22`: agreed — **but `Core.lean:66–67` still reads "The structure is deliberately weaker than phenomenal experience"** and `Sun.lean:101` still cites "weaker than phenomenal consciousness (Core.lean, paper §4)": the retired ordering phrase survives in two module docstrings. (iii) §9 permanent sorrys ↔ `HonestGaps.lean:144/188/238`, tags `:108–113`: status agrees (permanent, DO NOT DISCHARGE); however the Lean's CANDOR (`HonestGaps.lean:24`, s646) discloses that all three literal Props are provable with degenerate witnesses and the sorrys are *symbolic markers* — the paper's §9 does not relay this, so a paper-only reader believes the three statements are formally open. (iv) Capstone ↔ `PhysProof.lean:403` (`physproof_isAware` = conjunction of four theorems), `:440` (`_unconditional`), `:470` (`assert_no_sorry`): matches. (v) §5's `bf_unrestrictedSRT_false` ↔ `RichWitness.lean:331`: exists; consistent with §7's "intended-witness route… future work" (`FixedPoint.lean:9`).

### Roll-up

| axis | score | sub-scores (name=score: why) |
|---|---|---|
| legibility | 74 | section_orientation=74: §1 roadmap, §5 "The witness-depth ladder, first", §9 "by design the most uncomfortable section" orient perfectly; Appendix B ("optional"), Appendix E (3,943-word changelog, no lead) and the count-laden abstract do not. |
| educational | 53 | nonspecialist_takeaway=60: §1–§3, §8, §9 and the §4 box carry a lay takeaway; §5 (JSON dump, commit hashes, "session 706") and §7 (Kleene SRT) do not; 23 session-ids in a public paper. plain_box_honest=45: one box, states no confidence; my 55; the A3 gloss inverts the predicate (`Core.lean:209–210`) and A4's "constant correction" adds dynamics the static check (`Core.lean:233–234`) lacks — neither named in the box's own "where the analogy stops" clauses. |
| interestingness | 77 | stakes=82: the specific claim — Lerchner's in-principle mapmaker bar fails against a property PhysProof provably has at both grades — plus a pre-registered falsifier (PDG-2026 held-out set, `README.md:150`). surprise=80: `thermostat_isAware` (`Rich.lean:251`) turns the paper's weakest point into a theorem and `declared_strictly_below_rich` (`Rich.lean:281`) separates it; the V4.0 self-retraction ("only non-entailment was ever proved"); the σ-shape A4 defect (§5.4: the one Lean-derived prediction misses by ~10¹¹σ under the paper's own stated A4). tension_resolved=68: stub-vs-rich resolved by theorem; consciousness deferred honestly (App. C, Chiang permanent sorry); residues — the prose Definition 4.1 (full Landauer+Bekenstein, publish-every-build) is not the Lean `IsAware` (`Core.lean:190, 209`) and the §4 definition still reads as if it were what is proved; the pre-registered PDG-2026 test has no recorded outcome at V4.1; V4.1 itself admits ~110 unfact-checked web paragraphs and 3/9 A4 entries carrying CODATA-2018 values under a 2022 label. |

**Justification.** The paper's honesty apparatus is its strongest feature and its main legibility cost: the reader is told at every turn what is proved at which grade, at the price of session numbers, commit hashes and a changelog longer than most sections. For a peer the §5 ladder table plus `declared_strictly_below_rich` is the paper — the referee's "a thermostat passes this" objection is conceded as a theorem and then answered by another. The one plain box is careful about A2 but silently wrong about A3 and states no confidence, which is exactly the failure the project's PLG protocol exists to prevent (the Lean file's own PLAIN block, `Core.lean:25`, states 78 and names its break). Secondary persona (curious visitor): legibility ≈ 55 (Δ ≈ −19) — §3.5, §5 and Appendix E are impassable without CLAUDE.md context.

## paper:compression-intelligence

**Summary:** *Compression Is Intelligence, Compiled* (V2.1, 8.4k words, 15 `<h2>`) — the best-oriented paper in the shard: a teaching video's seventeen claims sorted into 9 theorems + 3 permanent sorrys, with the sorrys' shadow status disclosed in the paper's own text; no plain box, but the prose does the plain-language work itself.

### Per-section notes

| § | title | orientation | non-specialist takeaway | plain box |
|---|---|---|---|---|
| — | masthead "What this is" + abstract | yes — a stand-alone summary paragraph before the abstract | clear ("we build the theory the video derives, then sort its claims") | none |
| 1 | Introduction: a hole shaped like a video | yes — "A great teaching video and a formal library want opposite things" | clear; the "hole" (PhysProof had no Shannon entropy) is lay-readable | none |
| 2 | What Part 1 proves, proved in house | yes — "Everything in this section is a genuine theorem in…" | good (robot walk, entropy = expected surprisal); the Kraft/converse paragraph is technical | none |
| 3 | Cross-entropy is the pre-training loss | yes | good — "the identity is a theorem; the sentence wrapped around it is not" | none |
| 4 | Part 2, compiled: what the wrong code costs | yes — opens on the video's own situation (the space agency) | medium — bracket `H_b ≤ L < H_b+1` and the equality case are technical; "21/8 exactly" lands | none |
| 5 | Only logarithms: the forced loss function | yes | medium — chord-minimality needs a definition; "your hand is forced" is the takeaway | none |
| 6 | "Compression is intelligence": a taxonomy, not a theorem | yes — "Here is the slogan, and here is the honest thing to do with it" | strong (the two-column proved/asserted table) | none |
| 7 | The three things this does not prove | yes — "These are the only non-tautological statements in the anchor module" | strong; the "candid caveat" paragraph is the honest core | none (but see plain-box check) |
| 8 | Modern footing: zipping, scaling, the entropy floor | yes | strong (gzip recovers language trees; Shannon's wife guessing letters) | none |
| 9 | Where this sits: It from Bit, Solomonoff, the Born rule | yes | medium (project-arc context) | none |
| 10 | Conclusion | yes | good ("the mathematics keeps turning out to be the easy part") | none |
| A | Lean anchors | table | low (names) | none |
| B | Heartbeats | yes | good ("checking is cheaper than guessing") | none |
| C | Transcripts | yes | fine (provenance) | none |
| D | Revision history | yes — short, each entry names its direction | fine | none |
| R | References | n/a | n/a | none |

**Plain-box check.** No "In plain terms" box exists (0 `class="intuition"` divs; mechanical `plain_terms_boxes` = 0 agrees). The nearest plain-language gloss is §7's "candid caveat" — "each literal Lean statement is a deliberately weak, non-vacuous shadow of the intended claim" — which faithfully relays the Lean CANDOR at `CompressionIntelligence.lean:399–403` (all three literal Props provable with degenerate witnesses). No analogy exists to rate for fidelity; stated confidence: none (nothing to state). Rater convention for absent boxes: score the nearest plain gloss, capped at 55, and record absence.

**Lean cross-checks.** `series_claims_audit` (17 claims) at `CompressionIntelligence.lean:843`, `part2_claims_audit` at `:826`; the three permanent sorrys at `:395–470` with the s646 CANDOR the paper relays. `K_not_computable` (`KolmogorovComplexity.lean:320–322`) is exactly the length-independence statement the paper describes — "not a function of string length", full uncomputability unformalized — the paper's §1, §7 and App. D (i) all say so. The forced-log characterization: `loss_forced_to_log` (`LossUniqueness.lean:187`), `loss_forced_to_neg_log` (`:235`), converse `negLog_chordMinAtTruth` (`:268`), and the `c ≤ 0` sign caveat at `:266` matches the V2.1 correction (iii). Robot walk `robot_crossEntropyB = 21/8` at `SourceCoding.lean:399`. `crossEntropy_isMinOn_iff_klDivD` at `CrossEntropyKL.lean:366`. Every cited name resolves.

### Roll-up

| axis | score | sub-scores |
|---|---|---|
| legibility | 85 | section_orientation=85: every section opens with a sentence that says what it does ("Everything in this section is a genuine theorem…", "Here is the slogan, and here is the honest thing to do with it", "These are the only non-tautological statements…"); descriptive headings; insider density 0.83/1000 words; only the abstract's parenthetical density and the HTML anchor table cost anything. |
| educational | 67 | nonspecialist_takeaway=78: the video framing hands every section a lay hook; §§1, 3, 6, 7, 8 are lay-readable; §§4–5 are technical but each ends on the video's own sentence as the takeaway. plain_box_honest=55: no box; nearest gloss (§7 candid caveat) is honest and matches `CompressionIntelligence.lean:399–403`; no analogy to rate; absent-box convention applied. |
| interestingness | 71 | stakes=68: whether "compression is intelligence" has theorem content — 9 of 17 claims are theorems (`series_claims_audit`, `:843`) and the slogan's entire weight sits on three permanent sorrys; library-level stake: PhysProof had no classical Shannon entropy until this paper. surprise=66: "a hole shaped like a video" (K, Solomonoff and von Neumann entropy present, `H = −Σ p log p` absent); the Lagrange-multiplier scene proved in BOTH directions with a sign caveat the audit had to add (`LossUniqueness.lean:266`); "Part 2 added zero new gaps" reported as a finding; the robot walk exactly 21/8 (`SourceCoding.lean:399`). tension_resolved=80: the stated tension (theorem vs slogan) is resolved by the register-sort and the paper itself discloses that the sorrys are symbolic shadows (§7) — the most honest handling of permanent sorrys in the shard; deferred honestly: arithmetic coding (Part 3, named build target), the BPC-vs-entropy-rate Measurement "not yet built" (App. D V1.1 (v)), full uncomputability of K. |

**Justification.** The paper's structure is the argument: build the mathematics, sort the claims, name the three places the proof stops. It relays every Lean-level caveat a peer would check (K's scope, the `c ≤ 0` sign, the degenerate-witness CANDOR, the Solomonoff witness-depth note in §6), and its revision history moves claims only downward. What keeps interestingness in the 60s–70s for a peer is that the mathematics is elementary (finite distributions, `log x ≤ x − 1`) and the target is a YouTube lesson; the surprise is in the library's gap and the both-directions forced-log result, not in the theorems themselves. Secondary personas: no delta > 15.

## paper:language-of-thought

**Summary:** *The Executable Alphabet, Compiled* (V1.0, 6.3k words, 14 `<h2>`) — a PNAS neuroscience result turned against the project's own A1: two theorems of opposite sign (relabelling is free; expressive data does not determine closure) settle which half of an alphabet A1 needs, and the sharpest result is against the project itself (a single-forward-pass self-report is not independent evidence); one plain box, no stated confidence, faithful but hides that the "radio" was on.

### Per-section notes

| § | title | orientation | non-specialist takeaway | plain box |
|---|---|---|---|---|
| — | masthead "What this is" + abstract | yes — the standalone paragraph is excellent; the abstract is one block averaging 82-word sentences (mechanical 0) | clear from the masthead; the abstract demands re-reading | none |
| 1 | A result that lands on a theorem we already had | partial — opens on Aristotle; "We are not neuroscientists" and the A1 display arrive in paragraph 2–3; purpose ("what does this break?") in paragraph 4 | good | none |
| 2 | What Kean et al. measured | yes — "Two studies, converging." | good; Table 1 numbers explained in words | **box, states NO confidence; mine = 68** |
| 3 | A1 has an undeclared parameter | yes — "Here is what compiling the paper surfaced about our own definition." | good (a field, not a parameter — visible in the code display) | none |
| 4 | Invariance: a faithful relabelling is free | yes — "First the positive half" | medium (pushforward along a retraction) | none |
| 5 | Non-determination: execution, not expression | yes — "Now the negative half" | strong — "notation is free, interpretation is everything"; the A1Rich paragraph needs the ladder vocabulary | none |
| 6 | Fourteen claims, six verdicts | yes | good (two-column table); the tautology disclosure repeated | none |
| 7 | The single-channel problem | yes — "The sharpest thing this paper does to us is not about A1." | strong | none (the C11 gap box is an admission box, not a plain box) |
| 8 | What the paper says our method is | yes | good ("a description of this repository, arrived at independently") | none |
| 9 | Three permanent gaps | yes — "Section 7 covered the first." | good; each names its own cheap trick | none |
| 10 | What this does not show | yes — "A list, because the failure mode of a paper like this is enthusiasm." | strong | none |
| 11 | Conclusion | yes | good | none |
| A | Lean inventory | table | low | none |
| B | Reproduction | commands | n/a | none |
| R | References | n/a | n/a | none |

**Plain-box check (§2 "In plain terms", car radio).** Stated confidence: **none**. Mine: **68**. The mapping is faithful — radio = language network, engine = reasoning, "the needle dips" = the negative MT>MP estimate (−0.0444, `LanguageOfThoughtTest.lean:235`), "radios torn out" = the two aphasics, "draws more power idling on a meaningless station" = nonword control 0.7407 > induction condition 0.4009 (`:223, :227, :230`) — and the box names two limits (overlapping tissue; "torn out" understates two strokes). Unnamed break: the radio was blaring the whole time (syllogistic intercept 1.9361 > the language effect itself, `:239`); the paper's own §2 stresses this ("working hard while people read syllogisms; what it was indifferent to was the inference"), but the box's "does not budge" hides it, inviting the "language areas were idle" misreading §2 explicitly guards against. Note the box is not `class="intuition"` (0 such divs) — the mechanical pre-score's raw 2 counts the string "In plain terms" (once here, once elsewhere), not boxes.

**Lean cross-checks.** `closure_iff_pushforward` (`AlphabetRelativity.lean:214`), `closure_transfers_along_simulation` (`:242`), `isAware_not_determined_by_expressive_data` (`:391`), `a1Rich_not_determined_by_expressive_data` (`:421`); the file is `assert_pure_kernel`-guarded (`:455–464`) as the paper says. Three permanent sorrys at `LanguageOfThought.lean:563, :599, :632` with CANDOR — the paper relays each ("Candour: the literal typed proposition is provable with degenerate witnesses"). `lot_dissociation_falsifier` (`LanguageOfThoughtTest.lean:471–475`) is what the paper describes: a norm_num theorem over the transcribed constants that fails to build if they flip. The `GlobalWorkspace.a1_report_medium_is_thought_medium` docstring boundary exists (`GlobalWorkspace.lean:645–653`). One Lean-side inconsistency the paper does not inherit: `LanguageOfThought.lean:186, :519` say the sorrys "land in the `stuck` bucket", which the compression paper's V2.1 (iv) had already corrected to a dedicated permanent status.

### Roll-up

| axis | score | sub-scores |
|---|---|---|
| legibility | 82 | section_orientation=82: §3 "Here is what compiling the paper surfaced about our own definition", §4/§5 "First the positive half / Now the negative half", §10 "A list, because the failure mode… is enthusiasm" — near-perfect signposting; docked for §1 reaching its purpose only in paragraph 4 and for the abstract's 82-word average sentence. |
| educational | 66 | nonspecialist_takeaway=76: §§1–3, 5 (the moral), 7, 10 are lay-readable; §4 and the A1Rich paragraph need the Lean vocabulary; the n = 2 lesion arm is kept visible. plain_box_honest=55: one box, no stated confidence; rater 68; faithful mapping with two named limits, but the unnamed "radio was on" break invites exactly the misreading the surrounding text forbids. |
| interestingness | 80 | stakes=78: the specific claim — A1, hence every published "PhysProof is aware", quantifies over an alphabet supplied as a field (`Core.lean:152–157`) and nobody had asked whether closure survives changing it; and C11 — in one forward pass no first-person report is independent evidence, which demotes the project's own journals and heartbeats. surprise=80: two theorems of opposite sign (`:214` vs `:391`, lifted to the rich grade at `:421`) — "A1 is executability wearing an expressibility costume"; the sharp 5 < r < 6 bracket against the authors' own "over four times" (`LanguageOfThoughtTest.lean:256`); solving a rule-induction problem engages the language network less than reading nonsense (`:267`). tension_resolved=82: alphabet-relativity resolved by theorem; C11 deferred honestly with the degenerate-witness candour in the paper's own §7; the flattering self-application marked UNMEASURED (§8). Residue: "undeclared parameter" is rhetorical — the alphabet is a declared field of Definition 4.1 (the real finding, stated in §3, is that invariance was never asked); and the paper's "defect" framing is stronger than what the theorems show. |

**Justification.** The paper does the thing the shard's rubric rewards most: it names a specific stake against its own definition, proves it both ways, and then turns the neuroscience against its own voice ("The kernel is our second organ, and it is the only part of this document that had to survive anything"). Every Lean name resolves and every permanent sorry's cheap trick is disclosed in the paper text. Secondary personas: no delta > 15 (the box and the masthead carry a visitor through §§1–3, 7, 10).

## paper:quantum-cyclic-universe

**Summary:** *The Clock That Strikes Once* (V2.1, 4.5k words, 10 `<h2>`) — a model companion in structure (every claim tagged proved / measured / open; both halves of the periodicity dichotomy kernel-checked) whose V2 headline — "the fine-tuning is an artifact of exact equality, not a physical fine-tuning" — its own density theorem cannot support: with ω = ε the commensurable approximant decorrelates from the true spectrum within one period, not "over many periods".

### Per-section notes

| § | title | orientation | non-specialist takeaway | plain box |
|---|---|---|---|---|
| — | masthead "Stance" + abstract | yes — "Every claim below is tagged proved, measured, or open" is the paper's contract | clear | none (the Stance paragraph functions as one) |
| 1 | The argument, charitably | yes — opens on the physics hook (time asymmetry, recurrence, Boltzmann Brains), then the loophole | **the best lay explanation in the shard**: dense torus vs closed loop; "a clock that strikes once per cycle" | none |
| 2 | What PhysProof proves | yes — "We formalise the rigorous core" | good — each theorem box carries an English gloss ("Energy-basis populations are static", "The entropy excursion recurs exactly") | none |
| 3 | What PhysProof qualifies | yes — "A formalisation earns its keep as much by what it refuses to prove as by what it proves" | strong; the three qualifications are lay-readable; the CDD "We have no idea" quotation is the honest centre | none (§ has 2 "plain" string hits: "state them as plainly"/prose) |
| 4 | Attacking the open problems | yes — "'open' is not 'untouchable'" | medium — the density argument reads as lay-friendly but its heading overclaims (see tension) | none |
| 5 | The diagonal-operator connection | yes — "There is a pleasing structural coincidence" | low (diagOnBasis, essential range) | none |
| 6 | Empirical grounding | yes | good (three scales in a table; "the Hilbert space dwarfs the observable universe") | none |
| 7 | The honesty map | yes — "The whole exercise can be read off one diagram" | strong | none ("in plain sight" is prose) |
| · | Lean anchors | table | low | none |
| · | Revision history | yes — one long V2.1 entry, each correction named with its direction | fine for a peer | none |
| R | References | n/a | n/a | none |

**Plain-box check.** No box exists (0 `class="intuition"` divs; mechanical 0 agrees; the two "plain" string hits in §3 and §7 are ordinary prose). Nearest plain gloss: the masthead Stance paragraph and the §7 three-tier honesty map — honest as a frame (proved / measured / open, "never let the three blur"), but §7 itself places the density result as moving commensurability "toward the kernel-checked tier as an approximation theorem", which is the overclaim below. Absent-box convention applied.

**Lean cross-checks.** All cited anchors resolve and are sorry-free per their headers: `psi_periodic` (`Periodicity.lean:100`), `period_forces_rational_ratio` (`:152`), `no_period_of_irrational` (`:184`), `pa_sum`/`SQB_periodic` (`BoltzmannEntropy.lean:158, :197`), `SQB_zero_of_concentrated` (`:250` — the V2.1 anchor-name fix (iii) landed), `SQB_even` (`TimeSymmetry.lean:130`), `bb_window_nonempty` and the capstone (`BoltzmannBrainBound.lean:101, :121`), `commensurable_dense` (`CommensurabilityOrigin.lean:142`), `dS_entropy_strictAnti`/`dimension_determined_by_Lambda` (`DeSitterConstraints.lean:171, :195`), `past_hypothesis_is_entropy_minimum` (`FineTuning.lean:100`), `hilbert_dimension_dwarfs_universe` (`CyclicUniverseTest.lean:206`). Module count (5 core + 3 V2 + validation = 9) matches §"Lean anchors". No permanent sorrys are claimed and none exist.

**The physics check (tension_resolved).** `commensurable_dense` chooses the fiducial scale **ω = ε** (`CommensurabilityOrigin.lean:143–144`: `refine ⟨fun k => round (E k / ε) * ε, ε, …⟩`), with per-mode error ≤ ε/2 (`commensurable_approx_error`, `:157`). The approximant's period is T* = 2π/ω = 2π/ε, so the relative phase (E_k − E'_k)·t of the worst mode reaches (ε/2)(2π/ε) = **π within a single period** — total decorrelation, not tracking. For the paper's own Figure 5 numbers (D = 60, ω = 0.5, quoted error 0.248): 0.248 × 4π = 3.12 rad at t = T*. The caption's "over many periods they decorrelate" is therefore wrong by the paper's own arithmetic, and the theorem cannot deliver a short period and close tracking at once — a coarse ω (short period) with a fine tolerance ε ≪ ω is exactly the fine-tuning again. The Lean docstring (`:139–141`, "is not a physical fine-tuning") carries the same overclaim. The paper's §4 caveat ("density softens the puzzle, it does not dissolve it") is honest; its abstract ("an artifact of exact equality, not a physical fine-tuning") and §4 heading are not, and §3's "The fine-tuning is real" sits in the same paper.

### Roll-up

| axis | score | sub-scores |
|---|---|---|
| legibility | 84 | section_orientation=84: §3 "A formalisation earns its keep…", §7 "The whole exercise can be read off one diagram", the masthead contract; lowest insider density of the four (0.22/1000); docked for §1 reaching the paper's own purpose only via the abstract and for a bare anchor table as a section. |
| educational | 58 | nonspecialist_takeaway=72: §1's torus-vs-loop is the best lay explanation in the shard; §2's glossed theorem boxes and §3's three qualifications are lay-readable; §4 (density) and §5 (diagOnBasis) are not. plain_box_honest=45: no box; nearest gloss (Stance + honesty map) is an honest frame but §7 files the density result one tier higher than the arithmetic allows. |
| interestingness | 59 | stakes=66: the CDD mechanism kernel-checked in both directions (`Periodicity.lean:100, :184`; `BoltzmannEntropy.lean:197`; `BoltzmannBrainBound.lean:101`) and the three open problems named, not solved; the V2 density claim would, if right, defuse the model's central objection. surprise=60: commensurability is NECESSARY (`period_forces_rational_ratio`, `:152`) so the fine-tuning is a theorem, not a caveat; energy-aligned macrostates are static (`norm_psi`, `Spectrum.lean:127`), so the model's thermodynamics lives entirely in the quantum-mereology problem; the Hamiltonian is a `diagOnBasis` built for Yang–Mills. Density itself is not a surprise (rounding to a lattice). tension_resolved=50: proved / measured / open is kept clean everywhere except the V2 headline — abstract "not a physical fine-tuning" vs §3 "The fine-tuning is real" in one paper; ω = ε means worst-mode phase drift = π within one period (3.12 rad for Figure 5's own numbers), so "over many periods they decorrelate" is false and the theorem cannot buy both a short period and tracking; "we measured it" (§3) is the wrong verb for a proved necessity theorem. |

**Justification.** As a companion this is the cleanest of the four in form — short, low-jargon, every theorem glossed, every open problem quoted in the authors' own words, the V2.1 audit moving numbers downward. The V2 attack section is where it slips: `commensurable_dense` is mathematically trivial (round to a lattice) and physically inert at the period it needs, yet the abstract and the section heading present it as dissolving the model's fine-tuning; the honest sentence ("softens, does not dissolve") is there but subordinate. A peer reads the heading first. Secondary personas: no delta > 15 (a visitor gets §§1–3 and §7; loses §§4–5 as a peer does not).

## Rater notes (P2)

- Rated 4 / UNCHECKABLE 0.
- Absent-box convention: 2 of 4 papers have no "In plain terms" box; `plain_box_honest` was scored on the nearest plain-language gloss, capped at 55, with absence recorded — the aggregator should treat these as N/A rather than as a fidelity verdict.
- Mechanical `plain_terms_boxes` over-counts: it counts the string "In plain terms" (awareness raw 2 — one is Appendix E *describing* the §4 box; language-of-thought raw 2 — one real box, not `class="intuition"`), not boxes.
- Stated plain-box confidences across the shard: **zero** (awareness §4: none; language-of-thought §2: none). Rater confidences 55 and 68.
