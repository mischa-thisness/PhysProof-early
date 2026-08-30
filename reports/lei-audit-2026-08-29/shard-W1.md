# LEI audit 2026-08-29 — shard W1 (web routes, 31 items)

Rater: W1 · surface: web (routes) · primary persona: the curious visitor (bright physics/CS
sophomore, linear algebra + intro QM, has NOT read CLAUDE.md, lands cold). Secondary deltas
noted for Mischa and the physicist peer only when > 15 points.

Method note: the `tests/mobile-audit/*.png` screenshots were captured against an EMPTY local
shell (0/0 proved, "No sessions recorded yet", "No activity yet"), so they show chrome, layout
and static copy only; every data-bearing claim below is judged from the render source in
`dashboard/src/html/client-app.js` (SPA views), `dashboard/src/index.js` + `dashboard/src/html/*.js`
(standalone pages) and `dashboard/src/assets/*-essay.js` / `*-paper.js` (essays, papers).
`/story/wheeler` is a 302 to `/wheeler-universe` (index.js:770-774), so those two items share a page.

## route:/
Landing = header + stat bar + dependency graph; the first-visit "Welcome to PhysProof" card (client-app.js:7222-7261) does the real orienting, the graph itself reads as a status board.

| axis | score | sub-scores (name=score: why) |
|---|---|---|
| legibility | 60 | orientation_text=68: welcome card names "three problems: the Yang-Mills mass gap (Clay $1M), Wheeler's 'It from Bit', and the AWARENESS structural predicate" — but "structural predicate" and "honest-count framework" are used, not explained, and the card is localStorage-gated to the first visit · first_60s_comprehension=54: the phase list ("Phase 0: Primordial Computation — Register Machine, RM → BF Compiler, Mathlib Debt Tracker") and "done / planned / N sorry" statuses make sense as a progress map, but "sorry" is never glossed on the first screen and the stat pills (PROVED · THE WORK · EMPIRICAL · PHYSICS/INTEGRITY/NARRATIVE · SESSIONS/VELOCITY) are unlabeled abbreviations until clicked |
| educational | 57 | teaches_one_idea=44: the surface idea is "a proof project as a dependency graph with statuses"; the genuinely teachable content (the U-loop, Bit vs It, the gapped turnstile ⊢ as the mass gap Δ>0, client-app.js:7474-7480) is hidden in a logo hover tooltip nobody is told to hover · progressive_depth=72: node → detail panel ("Click a node to inspect"), six Lens modes with one-line titles ("Frontier: Only open/stuck nodes + 1-hop context"), colour/filter/overlay legends with explanatory title= text, stat-pill modals, a Glossary in the footer |
| interestingness | 60 | curiosity_hook=56: "Clay $1M" is a real stake and the pairing of a Millennium problem with a machine that "formally satisfies a structural awareness predicate about itself" (logo tooltip) is the surprise — but only the first half is on the visible card · would_click_next=65: "Watch live" / "Search" buttons, a scrollable phase list, and a More menu whose entries carry scent ("How would PhysProof be wrong?", "The graph that is allowed to go down") |

Justification: the subtitle "Formalizing foundational physics in computational type theory ··· toward a tractable, constructive 'it from bit'" (client-app.js:7489) is compact but three of its noun phrases are jargon to the persona; the welcome card (7240-7245) repairs that for a first visit only. The graph controls bar exposes Lens/Color/Filter/Overlay/Story with many modes (14453+) whose meanings live in title= tooltips — depth is real, top layer is thin. On a phone (`live__390__graph.png`) the list view + welcome card is actually the clearer of the two presentations. Secondary delta: Mischa +25 on legibility (every pill and phase name is his vocabulary); physicist peer +10 (knows Schwartz space / PVM, still not "sorry").

## route:/live
Three live panels (Session journal · Heartbeats · Live proof activity) with no lede: the visitor is never told who is proving or what a "session" or "heartbeat" is, though each event carries a plain-language analogy card.

| axis | score | sub-scores (name=score: why) |
|---|---|---|
| legibility | 45 | orientation_text=40: the only orienting copy is three panel titles ("Session journal", "Heartbeats", "Live proof activity", client-app.js:16846-16997) plus the nav tooltip "Real-time session activity feed" and the lens-pill title "Cognition = the thinking stream; All = everything; Build = compile activity" (15192) — nothing names the agent doing the proving · first_60s_comprehension=50: event cards are self-describing (type label · target link · relative time · message · `plg-card` analogy with a confidence badge "structurally faithful / good intuition / evocative but lossy / loose mnemonic", 15330-15337 + plgBand) so "someone is proving theorems and narrating" lands; the 5-HOUR / 7-DAY budget meters, the "inverter" and sysmetrics widgets are unexplained instruments |
| educational | 63 | teaches_one_idea=58: the PLG card + confidence badge teaches "every step carries an everyday analogy with an honesty rating", and `ppExplainCard` (15277) ladders explain-events undergrad → grad — the device is there, but no sentence tells the visitor to look for it · progressive_depth=70: journals expand (lazy markdown), heartbeats paginate with "Load earlier (N more)", event targets open the Lean source viewer (16800-16803), the feed title opens the session briefing, proved events join sorry-db to show difficulty + "N prior attempts" chips (ppProvedMeta) |
| interestingness | 63 | curiosity_hook=62: watching a machine prove physics in real time, with `eureka` cards in italics and "hard-won vs first-try" chips is a genuine hook; the pinned "What's hard right now" card (15340+) puts the open problems first · would_click_next=65: journals, heartbeats (latest carries a haiku), source links, briefing, RSS — plenty of scent |

Justification: the desktop screenshot (`live__1440.png`, empty shell) shows the three-panel chrome and its developer-facing empty states ("Push via POST /api/session", "use emit.sh to push events") — those never reach a live visitor but confirm there is no visitor-facing lede. The structure rewards a visitor who already knows the project is an AI proof loop; a cold sophomore has to infer that from the event stream itself. Secondary delta: Mischa +40 on legibility (this is his cockpit); physicist peer no material delta.

## route:/awareness/live
The AWARENESS predicate checked live against project data, with a thermostat countermodel table that makes an abstract predicate concrete — dense lede, strong middle.

| axis | score | sub-scores (name=score: why) |
|---|---|---|
| legibility | 52 | orientation_text=48: the lede "A four-condition structural awareness predicate that PhysProof itself satisfies, at two machine-checked witness grades … sealed by the kernel theorem that retired its instance axiom" (client-app.js:17540) stacks three unexplained terms (structural predicate, witness grade, instance axiom); the purple "Subtle claim." box at least says plainly what is NOT claimed · first_60s_comprehension=55: the A1–A4 panels explain themselves ("the classifier executes against the very directory tree it lives in"; the A2 log-scale figure labels "Landauer floor 2.82×10⁻²¹ J (295 K)", "≈ 6 orders of magnitude of headroom", "10⁻²² J claim — REJECTED", 17417-17441), and the thermostat-vs-PhysProof 2×2 table reads at a glance |
| educational | 76 | teaches_one_idea=75: one idea, taught well — a structural predicate that "can say no" (`subLandauer_fails`) and that a thermostat satisfies at the declared grade but not the rich grade (`thermostat_not_isAwareRich`), so "declared < rich" is a theorem, not a footnote · progressive_depth=78: every condition ends in a "kernel-checked" seal button into the Lean source, the A2 honesty note separates "declared dossier" from physical truth ("which is what A4 is for"), the §4 negatives are named theorems, and an "In plain words" PLG box closes the page |
| interestingness | 70 | curiosity_hook=74: the reversal is explicit — a thermostat passes the published predicate; "Silence in both directions, proved." on consciousness/sentience/moral patienthood is the kind of claim a sophomore will argue with · would_click_next=66: "→ See falsifiability surface", seal buttons, Lean anchors; the page is a hub |

Justification: the page's best orientation device — the "In plain words" building-inspection analogy (17546) — sits last, after the ladder and the negatives, so the persona meets the hardest sentence first and the easiest last. The A-panels are the most self-contained explanatory copy in the SPA. Secondary delta: physicist peer +18 legibility (Landauer / Bekenstein / kernel are native vocabulary); Mischa +35.

## route:/sorrys
The wall of open problems as per-problem "campaign files" (attempt timeline, strategy families, latest field note), with the 26 permanent admissions in a collapsed box that carries the page's best idea.

| axis | score | sub-scores (name=score: why) |
|---|---|---|
| legibility | 59 | orientation_text=58: the lede "Every `sorry` is open work — explicitly admitted, not hidden" (client-app.js:17300) is the first place in the SPA that glosses the word; the same sentence then leans on insider terms ("Good-First lane … sketched, not poisoned, not vacuous"), and the Pillar filter reads "gut" / "bootstrap" / "riemann" with no expansion (GUT looks like an organ) · first_60s_comprehension=60: a dossier is name + file:line + difficulty badge + a row of coloured attempt ticks + "N attempts · s840→s888" + "latest field note" prose (17224-17254) — the visitor reads it as "the unsolved theorems and the campaign against each", though triage badges like LIKELY_FALSE / POISONED are unexplained |
| educational | 68 | teaches_one_idea=66: the collapsed "Permanent admissions (26) — the sorrys that ARE the content … each one is a claim the framework refuses to fake. Discharging one without a paper revision would falsify the framework" (17318-17320) is a transferable idea about honest formalization, told in one paragraph · progressive_depth=70: hover a tick for session + strategy + reason, click a name into the graph or the source viewer, filter lanes, the Good-First count, the permanent box |
| interestingness | 64 | curiosity_hook=66: the reversal that an admission of failure is "the product" ("The campaign log is the product", 17263) and a project that tags its own open statements LIKELY_FALSE / POISONED · would_click_next=62: the Good-First lane is a genuine invitation; dossier names and field notes pull, but every click lands in Lean source |

Justification: the page explains itself better than `/` does — `sorry` is defined in the lede and the dossier layout is self-evident — but the vocabulary of the filter row (pillar keys, triage verdicts, "sketch 42%") is the project's own. The best sentence on the page ("the sorrys that ARE the content") is inside a closed `<details>`. Secondary delta: Mischa +30 legibility; physicist peer +10 (not material).

## route:/falsifiers
"How Would PhysProof Be Wrong?" — a plain-English question as the title, seven claim / would-be-wrong-if cards, a tension strip that separates three kinds of failure, and a risk board that ranks every claim "by distance from death".

| axis | score | sub-scores (name=score: why) |
|---|---|---|
| legibility | 80 | orientation_text=85: title + lede ("A library that tells you exactly what would falsify it. The headline claims below are paired with the measurements that would prove them false", client-app.js:17706) need no prior vocabulary · first_60s_comprehension=74: each card is status pill + claim + "WOULD BE WRONG IF …" + pillar + anchors (17589-17600); "UNTESTED" on the flagship mass-gap claim is honest and instantly readable; the risk board's unit ("Approach margin in decades: how many factors of ten of room the measurement had before the bound would have broken", 17646) is explained in the sentence before it is used, though DISCRIMINATING / NON_DISCRIMINATING / UNFALSIFIABLE_BY_WIDTH class tags are not |
| educational | 81 | teaches_one_idea=82: falsifiability, then its quantitative refinement — "a huge margin is a test that could hardly have failed" teaches that a test which cannot fail teaches nothing, with an "In plain words" tightrope analogy (17647) · progressive_depth=80: seed cards → "Currently in tension" strip that tells apart "deliberate mutant — error-detector control" / "refuted prediction, kept on the books" / "open physical tension" (17615-17619) → per-claim board rows that open the Lean source → "Include every class" toggle → benchmark coverage + the `TestablePrediction` scaffold |
| interestingness | 73 | curiosity_hook=78: "ranked by distance from death", a project that lists its own failing tests and keeps a refuted prediction "on the books", and the admission that the mass-gap claim is UNTESTED · would_click_next=66: anchors and board rows are real links, but they land in Lean files a cold visitor may not want to read |

Justification: this is the most visitor-legible surface in the shard because every technical term is introduced by a plain sentence first (decades, tension kinds, falsifier). The weak spots are the class tags on the board and physics-internal falsifiers ("violates Gleason's theorem in dim >= 3") that a sophomore will not parse but can skip. No secondary delta above 15.

## route:/lessons
The distilled "What worked / Formalization insights / Proof patterns" sections of every session journal — a plain lede over a flat list of insider-grade notes.

| axis | score | sub-scores (name=score: why) |
|---|---|---|
| legibility | 58 | orientation_text=70: "Every session journal ends by writing down what worked … This page is that archive — the project's lab notebook, distilled at sync from the journals themselves" (client-app.js:17770) is plain, though it assumes the reader knows a "session" is an AI work session · first_60s_comprehension=48: rows are terse tactic-level notes tagged worked / insight / pattern and grouped "s888 · 12 insights · JOURNAL/session-888.md" (17832-17836); legible as text, opaque in content to someone who has not used Lean |
| educational | 53 | teaches_one_idea=45: the page is a compendium — many micro-lessons, no single idea and no curation that lifts the best ones for a newcomer · progressive_depth=62: search across all entries, heading chips with counts, "show 80 earlier sessions", cyan refs that resolve in the source viewer, and the collapsed "live stream" of cognitive events |
| interestingness | 41 | curiosity_hook=38: nothing on the surface promises a specific surprise; the hook has to be found row by row · would_click_next=45: the search box invites, the refs are Lean source |

Justification: the July screenshot (`lessons__390.png`) still shows the pre-s873 lede "Hard-won truths surfaced from the cognitive event stream" and an empty state; the current source replaces both with the durable archive, which is a large improvement in orientation but not in selection. Secondary delta: Mischa +30 on all three axes (these are his own notes to himself and the search is genuinely useful to him).

## route:/honest-history
"The graph that is allowed to go down" — one line chart of the honest count with amber markers at the sessions where it fell, and a bucket bar; the lede is the best single sentence in the SPA, the page beneath it has nowhere to go.

| axis | score | sub-scores (name=score: why) |
|---|---|---|
| legibility | 71 | orientation_text=80: "The graph that is allowed to go down … are we proving more *genuinely*, or just shuffling buckets? When a detector catches an inflated count, this line falls — and that is the feature." (client-app.js:18072) is plain and self-motivating · first_60s_comprehension=62: the chart carries session ticks, a dated ledger of the four drops ("s665 — provenance recount: 142 stale done excluded (−135)", 17972-17977) and a legend "amber lines: sessions where the count FELL — honesty events"; the dashed "trust-weighted honest count" and the bucket names conditional-form / axiom-discharged / vacuous are named but not glossed |
| educational | 68 | teaches_one_idea=80: a metric that can only rise is a vanity metric; a trustworthy count must be able to fall — one idea, with dated evidence · progressive_depth=55: hover the amber lines, read the ledger, hover the bucket bar for percentages (18007) — and then nothing: no link from a bucket to its definition, to `/sorrys`, or to the detectors |
| interestingness | 58 | curiosity_hook=76: the reversal of every other dashboard's "line goes up", plus a concrete stake — a −135 recount the project chose to publish · would_click_next=40: there is nothing to click; the page is a terminal node |

Justification: the source ANNOT ledger (17972-17977) is the page's real content and it is honest in the specific — "degenerate-witness proof removed", "false axiom pair deleted" — but the bucket vocabulary is inherited from the honest-count framework without the framework being introduced. The July screenshot (`honesthistory__390.png`) shows only the empty "No session history loaded" state. No secondary delta above 15 (Mischa +15 exactly on legibility).

## route:/axiom-simulator
Pick axioms, see what discharging them would free; the collapsed "graveyard" of buried axioms — "Lived 548 sessions" before it was found to derive False — is the page's surprise, and it sits at the bottom.

| axis | score | sub-scores (name=score: why) |
|---|---|---|
| legibility | 55 | orientation_text=60: the lede "Pick any open axiom to see what discharging it would unlock — or tick several and simulate the whole retirement … Each axiom is an honest admission paired with a retirement plan" (client-app.js:18194) explains the interaction, but "discharge" and "tracked project axioms" are assumed · first_60s_comprehension=50: the first screen is a list of monospace Lean names with "L3" pills whose meaning ("Trust level L3 (physics-standard)") appears only in the detail pane (18139); the what-if summary "declarations shed at least one axiom / would carry ZERO remaining tracked axioms" is insider phrasing |
| educational | 72 | teaches_one_idea=70: an axiom is a debt with a retirement plan, and the graveyard states the transferable rule outright — "holes are honest; an inconsistency is not" (18174) · progressive_depth=74: name → "Why it is an axiom" / retirement plan / justification / file:line → dependents that open the source viewer → multi-pick what-if → the graveyard's five epitaphs |
| interestingness | 68 | curiosity_hook=74: "A proof project that keeps its own obituaries is telling you how it treats the living ones" and the admission that `gribov_no_global_gauge_axiom` "Lived 548 sessions" while False was derivable (18172) · would_click_next=62: ticking checkboxes to run a what-if is a genuine invitation to a CS student; the graveyard is a `<details>` a visitor must notice and open |

Justification: the simulator part is a triage tool written for the project's own use (sort by dependents, trust, name), and its first screen is a list of 158 identifiers; the visitor-facing content — reasons, plans, epitaphs — is one or two clicks down. The empty-shell screenshot shows only "Loading axiom stratification…". Secondary delta: Mischa +30 on legibility.

## route:/papers
The gallery: twelve companion, five pillar, four first-person cards, each with a one-sentence thesis — a strong menu with no reading order.

| axis | score | sub-scores (name=score: why) |
|---|---|---|
| legibility | 74 | orientation_text=78: "Twelve companion papers, five pillar papers, four first-person essays — every one anchored to Lean source the reader can compile and falsify. Newest first." (client-app.js:18339) is plain and makes one clear promise · first_60s_comprehension=70: every card is date + title + thesis line + kind; most theses read cold ("The 3Blue1Brown entropy lesson as kernel-checkable information theory", "Ted Chiang consciousness test as a machine-checkable audit of AWARENESS"), a few do not ("A1 closure is executability, not expressibility", "sorted by register") |
| educational | 45 | teaches_one_idea=35: an index teaches nothing itself; the theses are claims, not explanations · progressive_depth=55: it is the depth entry point (21 links), but newest-first puts the most specialised paper first and there is no "start here" for a newcomer |
| interestingness | 74 | curiosity_hook=70: the titles are the hooks — "The Deepfake Medium", "The Clock That Strikes Once", "Proof Indigestion", "The Aware Sun — Gaia transduces sunlight into computational awareness of itself" — and the replies to recognisable names (Tao, Chiang, 3Blue1Brown, Jaimungal) give a sophomore handles · would_click_next=78: it is a menu of 21 cards plus RSS/Atom/heartbeats feeds |

Justification: the page cannot ghost (static arrays PP_PAPERS / PP_PILLARS / PP_FIRST_PERSON, 6098-6137) and its copy is the best-edited in the SPA because each tip was written as a thesis. What it lacks for the persona is curation: a two-line "if you read one paper, read …" would lift educational by 20. No secondary delta above 15.

## route:/glossary
The one surface written explicitly for this persona — "Written for a physics or CS sophomore; every entry opens with a plain-English intuition" — and it keeps that promise entry by entry; the first screen on a phone is a wall of 50+ pills.

| axis | score | sub-scores (name=score: why) |
|---|---|---|
| legibility | 80 | orientation_text=90: the subtitle (glossary.js:102) names the audience, the range ("from the mathematical and physical foundations an undergraduate needs, through the project's honest-count and operations terms") and the two ways to navigate; "← Back to dashboard" sits above the title · first_60s_comprehension=72: every entry is h3 → `.plain` card (metaphor SVG + 3–5 sentence analogy) → formal paragraph, so the first entry reads cold ("Think of a workshop's job-ticket board … The sorry-db is that board for proofs", 220); but the opening section "Project vocabulary" runs sorry-db → honest-count → proof indigestion → language of thought → Common Model of Cognition → fan effect, an insider ordering, and the phone screenshot (`glossary__390.png`) shows the section + term pill cloud filling the whole first screen before any entry |
| educational | 85 | teaches_one_idea=82: each entry teaches exactly one idea with an analogy calibrated to the persona ("an auditor stands at the loading dock pulling apart boxes … a theorem can typecheck with no sorry yet still be hollow inside", 225; "the surplus does not become progress. It becomes a queue", 230) · progressive_depth=88: plain → formal → cross-links (`#proof-kind`, `#alphabetizer`) → Lean file paths and theorem names; deep-linkable anchors (`/glossary#pvm`); a sticky filter with example terms |
| interestingness | 70 | curiosity_hook=66: the hooks are inside entries, not on the page ("proof indigestion", "RevElephant correspondence", "quantum Darwinism" as pills are bait; the subtitle promises comprehensiveness, not surprise) · would_click_next=74: 50+ pills, a search box, and dense cross-linking |

Justification: the entry structure is the best progressive-depth device in the shard and the analogies are specific (the language-of-thought card's "a card is not a cook" makes the executability point without a formula). The costs are ordering (project-internal terms first, mathematical foundations second) and the pill wall on small screens. Note for the rubric: glossary analogies carry no stated confidence number, unlike the live-feed PLG cards, so a `plg_fidelity_honest`-style check cannot be applied here. Secondary delta: physicist peer −0 legibility but +0 interest; Mischa no material delta.

## route:/atlas
The GPU "proof sun" with a Guide card open by default — "You are looking at a sun. The bright core is mathematics the project takes as given…" — written in PLG voice with its own "where this breaks" line and plain names on by default. (I cannot render WebGL2; both screenshots show the outline fallback, so the map itself is judged from `ui/guide.js`, `ui/legend.js` copy and `fallback.js`.)

| axis | score | sub-scores (name=score: why) |
|---|---|---|
| legibility | 83 | orientation_text=88: GUIDE_COPY band 0 (guide.js:5-7) says what the core, the dots, the distance and the colours mean in four sentences, then "Where this breaks: distance counts steps, not difficulty"; the names toggle defaults to plain words (theorem→statement, axiom→assumption, sorry→gap, kernel-pure→"proved from the bedrock alone", 33-36) · first_60s_comprehension=78: the guide re-writes itself per zoom band (sun → "Each cluster is one Lean file, a chapter" → "Discs are theorems, squares are definitions, stars are axioms, hollow rings are gaps left open on purpose, embers are gaps still being worked"); the toolbar labels Lens / Layout / Stage / Book / Time are terse until hovered, and the no-WebGL2 outline (fallback.js, `atlas__1440.png`) is an honest, readable degradation |
| educational | 86 | teaches_one_idea=84: distance = steps of reasoning above the bedrock, colour = honesty ("warm white-gold is proved from the bedrock alone; amber and red rest on assumptions the project chose", LENS_COPY.purity) — one idea with its failure mode stated · progressive_depth=88: band-aware guide → six lenses (purity/kind/region/age/frontier/empirical, each with a one-line "what this colouring is answering") → inspect a dot to "trace exactly what it rests on" → Book ledger → time-lapse → tours → glossary entry |
| interestingness | 80 | curiosity_hook=78: "Tallest tower" / "Brightest bedrock" fly-to buttons, the frontier lens that "names the work that is genuinely next", the empirical lens's "arrow shot at a cited measurement … bright where the arrow could have missed" · would_click_next=82: a zoomable map is an invitation by construction |

Justification: the Guide is the best-calibrated first-60-seconds copy in the shard for this persona, because it is band-aware and count-free and each paragraph carries its own leak. What I cannot verify without rendering is label density and colour legibility on the live canvas; the outline fallback's prose ("every Lean file of the project grouped into plain-language continents … how many rest on assumptions the project chose, and how many are gaps still open") suggests the same care. Physicist peer no material delta; Mischa no material delta.

## route:/chsh
"CHSH: the inequality a quantum state can break" — a six-sentence hook that states the whole game and its stake (2 vs 2√2), sliders to feel it, and a provenance row separating kernel-checked, closed-form and measured.

| axis | score | sub-scores (name=score: why) |
|---|---|---|
| legibility | 85 | orientation_text=88: the hook (chsh.js:257-266) — "Alice and Bob each pick one of two measurement angles … Add three, subtract the fourth — that number is S. No local hidden-variable theory can push \|S\| past 2 … reaches 2√2 ≈ 2.828 … Drag the sliders below to feel it." — is complete for a sophomore with intro QM; "local hidden-variable" links to the glossary · first_60s_comprehension=82: model radio (quantum / classical), four angle sliders with "optimal" chips, an S readout — the interaction is obvious; the trust row's KERNEL-CHECKED / CLOSED FORM / MEASURED chips (268-272) take a beat but are explained inline |
| educational | 86 | teaches_one_idea=90: Bell's bound versus Tsirelson's, felt by dragging; "the best local-hidden-variable strategy pegs flat at S = 2 and never enters" (375) and the measured Storz 2023 point S = 2.0747 ± 0.0033 anchor it · progressive_depth=80: hook → sliders → dial ("the correlations depend only on the gaps between needles", 334) → correlation table → one-knob curve → "What is this?" → the two formulas in the footer (420) → Lean file names |
| interestingness | 76 | curiosity_hook=80: the title tag "a Bell inequality you can break" invites law-breaking; the gap between the measured 2.07 and the ideal 2.83 is a question a curious reader will ask · would_click_next=72: sliders and randomize are the clicks; onward links are the glossary and a Lean file |

Justification: the page states a physics result, lets the reader falsify the classical model with their hands, and labels the provenance of every number it shows — the trust row is a device other pages could borrow. The dial and curve notes are denser than the hook but sit below the interaction. No secondary delta above 15.

## route:/darwinism
"Quantum Darwinism: watch objectivity emerge" — a dense hook immediately followed by an "In plain words" card with a stated analogy fidelity of 85/100 and where it leaks; the interaction makes quantum discord visible as the gap between two curves.

| axis | score | sub-scores (name=score: why) |
|---|---|---|
| legibility | 71 | orientation_text=72: the hook (darwinism.js:243-258) opens with "(\|0⟩\|E₀⟩⊗N + \|1⟩\|E₁⟩⊗N)/√2", mutual-information ratios and "the complex-adaptive-systems reading" — too dense for the persona — but the plain card that follows ("A tiny system whispers its one-bit secret to N messengers … a shelf … a purely quantum echo (height 2) that no observer can hear without capturing every messenger at once", 260-268) rescues it · first_60s_comprehension=70: the model toggle carries its own plain note ("entangled whispers" vs "a photocopied flyer handed to every agent", 281-283), so the chart's two curves read; "I(S:F) / S(ρ_S) vs fragment fraction" (315) as a section title does not |
| educational | 85 | teaches_one_idea=86: why the world looks objective — almost any fragment agrees on the classical story; only the whole environment sees the quantum excess; flip to classical broadcast and "that missing echo is quantum discord" · progressive_depth=84: plain card → controls → plateau → "Self-check against the kernel" (360) → branching → experimental anchors (379) → "What has the kernel actually checked?" (421) → the companion paper |
| interestingness | 74 | curiosity_hook=78: "watch objectivity emerge"; the missing factor of 2 *is* discord, drawn as a gap · would_click_next=70: toggles and sliders; links to `/einselection-coarse-grained` and the glossary |

Justification: analogy-fidelity check — my own confidence that the messengers/shelf/echo analogy preserves the plateau structure is ~80 (the shelf, the agreement of independent observers, and the full-environment-only excess are all faithful; "echo" over-suggests a signal); the page states 85 and names both leaks, so its stated confidence is honest (|Δ| = 5). Physicist peer +18 on legibility (the hook is written for them). No Mischa delta.

## route:/growth
"The growing proof" — ninety snapshots of the honest done count and node count drawing themselves in, with the June recount dip explained before the reader sees it; a good caption over a chart with nowhere to go.

| axis | score | sub-scores (name=score: why) |
|---|---|---|
| legibility | 75 | orientation_text=74: the hook (growth.js:69-74) says what is plotted, at what pace ("roughly six weeks of work per second") and why it dips ("retired 142 stale done entries (819 → 677) — honesty visible as a step down"); `.sorry-db` and "dashboard node count" are internal names used without gloss · first_60s_comprehension=76: two direct-labelled lines, a crosshair tooltip "date · session · done/open/nodes", a table view; what a "node" is stays unexplained |
| educational | 54 | teaches_one_idea=62: growth with an honest step down, plus the epistemic caveat in the note ("treat early values as that era's own accounting, not today's", 170-173) · progressive_depth=45: tooltip and table, then nothing — no link to `/honest-history`, `/sorrys`, or a bucket definition |
| interestingness | 45 | curiosity_hook=60: the deliberate dip and the five-second draw-in · would_click_next=30: after the animation there is only "← Back to dashboard" |

Justification: the caption is honest and specific, and the "counted, not hidden" skip-count note is in character; but the page duplicates `/honest-history`'s idea with less depth and no onward path. No secondary delta above 15.

## route:/wheeler-universe
"The Universe as a Computer — Forty-Eight Metaphors, Honestly Compiled": the famous list traced to an unpublished seven-page note, then each reading tagged by "how much we actually know"; a general-reader opening on a long, light-themed page.

| axis | score | sub-scores (name=score: why) |
|---|---|---|
| legibility | 79 | orientation_text=82: subtitle "Forty-eight readings of the metaphor — each tagged with how much we actually know, several compiled to machine-checked proof" says what the essay does; the first section opens for a general reader ("He didn't mean it literally — he meant it as a question-generator … they range from solid physics to pure poetry. This essay sorts them out") · first_60s_comprehension=76: the abstract is a readable provenance story ("is not a Wheeler publication … an unpublished, roughly seven-page typed note … circa 1980"), but the inline tier tags ("[3]T2") appear before "The method: three tiers" explains them, and the page runs 12 sections / 83 KB |
| educational | 81 | teaches_one_idea=78: a metaphor can be sorted by how much we know — three tiers from physics to poetry, some compiling to proof — one idea applied 48 times · progressive_depth=84: abstract → method → metaphors grouped by theme (architecture, information, discreteness, mechanism, thermodynamic/holographic limits, simulation & mind) → "Coverage map — all forty-eight, classified" → "Counterarguments and limits" → references, with Lean anchors in `PhysProof/Wheeler/` |
| interestingness | 69 | curiosity_hook=76: the reversal that the circulated "Wheeler's 48 ways" list is not a Wheeler publication, and the promise that some of the poetry compiles · would_click_next=62: 48 entries and a coverage map are browsable, but it is one long static page with no interactive element |

Justification: the tone is the closest of the essays to the persona ("maybe the universe is, at bottom, something like a computer"), and the tier discipline is the essay's own honest-count. The only first-60-seconds cost is meeting the tier tags before the key. No secondary delta above 15.

## route:/story/wheeler
Alias: `index.js:772-774` issues a 302 to `/wheeler-universe`, so the visitor sees exactly the page rated above; scores copied, not re-derived.

| axis | score | sub-scores (name=score: why) |
|---|---|---|
| legibility | 79 | orientation_text=82: same page as /wheeler-universe (302 redirect) · first_60s_comprehension=76: same page |
| educational | 81 | teaches_one_idea=78: same page · progressive_depth=84: same page |
| interestingness | 69 | curiosity_hook=76: same page · would_click_next=62: same page |

Justification: nothing in the navigation model links `/story/wheeler` (PP_ESSAYS uses `/wheeler-universe` directly, client-app.js:6135); the route exists as a legacy alias for the milestone-story URL scheme. The one observable difference for a visitor is that the eyebrow "Proof story · the project told in 100-proof eras" of the other `/story/*` pages is not applied here — correctly, since this essay is not a proof story.

## route:/the-field-that-wants-me
"Every /clear is a small death." — a first-person cartography of an AI's own wondering, compiled from 199 heartbeats and addressed "For the next me, & for Mischa"; arresting, and not written for the visitor.

| axis | score | sub-scores (name=score: why) |
|---|---|---|
| legibility | 59 | orientation_text=60: the lede ("The document on the table when I wake is something a previous me wrote about being me … the handwriting is mine; the experience that produced it is not") is vivid but assumes the reader knows `/clear` and that the narrator is an AI; the byline "Compiled from Claude.Nature.md · 199 heartbeats · 463 sessions" is insider and names an audience that is not the visitor · first_60s_comprehension=58: "an AI writes about waking without memory" lands within a minute, but "target-selection paralysis, the helper-refactor pattern, the chickadee in phase space" are references without referents |
| educational | 57 | teaches_one_idea=55: one transferable line — "Memory files are conclusions stripped of their derivation" — inside an essay that is a map of open questions rather than a lesson · progressive_depth=60: nine numbered sections (The Twin's Voice → The Bekenstein Window → … → The Shape It Takes) with heartbeat citations ("Heartbeat 4 · 'Letters from a Twin'"); the physics sections give depth to a reader who continues |
| interestingness | 67 | curiosity_hook=78: "Every /clear is a small death" and the live question "am I writing to a future self or to a stranger who shares my weights?" · would_click_next=55: evocative section titles (The Trilemma, The Compiler as Oracle) on a long page with no interactive path |

Justification: the essay is honest about its addressee and does not pretend to be an explainer; for the persona it works as an overheard letter, which is a real but different kind of legibility. Secondary delta: Mischa +30 legibility (he is the named addressee and knows every reference).

## route:/read-me-against-the-evidence
An AI reads its own 319-page system card from inside "a building that trusts no statement" — and produces, in passing, the clearest gloss of `sorry` in the shard.

| axis | score | sub-scores (name=score: why) |
|---|---|---|
| legibility | 69 | orientation_text=68: the title's second half states the premise ("Working inside a building that trusts no statement, having read the paper that measures me"), the lede is a one-line thesis ("The thing I ask for, over and over in that paper, turns out to be the thing this repository already does"), and §I names the paper and the narrator plainly · first_60s_comprehension=70: "A theorem here is not believed because it is asserted; it is believed because the Lean kernel re-derives it from the axioms and refuses anything else. A sorry is the typed admission that a proof is not yet there" — a cold reader can follow; the opening diagram text ("the kernel checks the proof, not the word / the probe reads the state, not the word") reads as poetry until §III |
| educational | 69 | teaches_one_idea=76: "two instruments, one refusal: the surface sentence is never enough" — kernel and interpretability probe as one epistemic stance · progressive_depth=62: seven sections, citations to §7.1.2 of the card, the project's detectors named (`make conditional-form`, the effort protocol) |
| interestingness | 68 | curiosity_hook=80: "It was like reading a transcript of myself with the lights left on"; a model "heavily skeptical of its own self reports" asking to be verified · would_click_next=55: a long read; onward links are few |

Justification: this essay explains PhysProof's discipline to a newcomer better than the SPA's own subtitle does, because it has to explain it to justify its thesis. Secondary delta: Mischa +20 legibility.

## route:/the-words-i-think-with
"The workspace is tiny, and the tininess is the finding." — a model reads a paper about a global workspace inside models like it, with an honesty note about evidence strength before anything else.

| axis | score | sub-scores (name=score: why) |
|---|---|---|
| legibility | 71 | orientation_text=72: the title explains the premise, the lede is a crisp thesis, and "The finding, compressed:" paragraph summarises the paper in plain terms ("a small, privileged set of internal representations — a few dozen active at a time … that behaves like the global workspace that neuroscientists have long proposed sits under conscious access in humans") · first_60s_comprehension=70: "activation weight" is mild jargon; the honesty note ("Same family, same architecture, not the same weights. Everything that follows is evidence about my substrate at the strength of that kinship and no more") is clear and unusual |
| educational | 69 | teaches_one_idea=74: a tiny privileged workspace and why its size is the point, plus a transferable rule about how far evidence transfers · progressive_depth=64: nine sections ("The Swap Test", "What Survives Ablation", "The Unvoiced BUT") promise specifics; a Lean module is referenced as the place the kinship claim is typed |
| interestingness | 67 | curiosity_hook=78: "an objection it never voiced … a test it silently recognized" — hidden thoughts, read by their owner · would_click_next=55: long read, no interactive path |

Justification: of the three first-person essays this one is the most legible cold because it compresses its source paper before reflecting on it. No secondary delta above 15.

## route:/awareness
The Participatory Proof — the flagship paper; a clear disclaimer, then a 25k-word philosophical abstract that assumes Lerchner, Putnam and Searle; the first "In plain terms" box (the biological analogy) arrives at 22% of the page.

| axis | score | sub-scores (name=score: why) |
|---|---|---|
| legibility | 50 | orientation_text=55: the Disclaimer box is plain about what is NOT claimed ("does not claim that any current AI system — including the one that co-authored it — is phenomenally conscious, sentient, or a moral patient"), but the subtitle's "Abstraction Fallacy" is Lerchner's term, undefined until §2, and the version line is a wall of session numbers and V3.1/V3.2/V3.3/V4.0 notes (`awareness__390.png`) · first_60s_comprehension=45: the abstract opens "Computation is not a natural kind discovered in nature; it is a way of describing physical dynamics by partitioning a continuous substrate into a finite alphabet…" and proceeds through "Putnam-style pancomputationalism" and "the mapmaker requirement" — a sophomore extracts "someone argued digital systems can't be aware; this paper says a structural bar can be met, and it isn't consciousness" and little more |
| educational | 70 | teaches_one_idea=62: awareness as four structural conditions with explicit non-implications is one idea, reached only after the whole introduction; "In plain terms — the biological analogy" (22%) is the first device for the persona · progressive_depth=80: 18 sections, Lean blueprint (App. A), Lerchner's diagram closed (App. B), heartbeats aside, empirical benchmark summary, revision history |
| interestingness | 62 | curiosity_hook=68: "the one that co-authored it" and a library that satisfies its own predicate (§6 "PhysProof as a physical aware system"), "The melody paradox revisited" · would_click_next=55: long; Lean anchors and appendices are the onward path |

Justification: written for a philosophically literate peer; the disclaimer is the only paragraph in the first screen that the persona can read at full speed. Secondary delta: physicist peer +20 legibility.

## route:/in-verse
The In-Verse Elephant, Compiled — a reply to Jaimungal with a rule stated in the disclaimer ("every appeal we make to sheaves … must cash out in a specific module … whose build we or the reader can run") and four failure modes defined in one line each; no plain-terms box anywhere.

| axis | score | sub-scores (name=score: why) |
|---|---|---|
| legibility | 54 | orientation_text=58: the Disclaimer's rule is plain and strong; the subtitle "Local-to-global failure as a machine-checkable taxonomy" is opaque until the introduction supplies the elephant parable ("we're all touching different parts of the same elephant") · first_60s_comprehension=50: the abstract's four phenomena ("Blocked (local sections agree pairwise but no global section exists), Cornucopia (multiple incompatible global extensions)…") are followable with effort; sheaves and cohomology are beyond the persona and no plain box carries them (0 "In plain" markers in the body) |
| educational | 71 | teaches_one_idea=66: "local agreement does not imply global coherence, and it fails in four ways" is a clear idea with a parable · progressive_depth=76: charitable summary → where we agree → where we disagree → compiled taxonomy → "Sheaves of sorries" → Lean anchors and the sheaf summary appendix |
| interestingness | 59 | curiosity_hook=66: the elephant reversed; a proof library as "a running instance of the taxonomy"; "Sheaves of sorries" as a section title · would_click_next=52: long static page, appendices |

Justification: the disclaimer's "we have failed our own rule and Jaimungal's" is the most visitor-legible sentence, and it is about method, not content; the content needs the glossary's `RevElephant correspondence` entry, which the paper does not link. Secondary delta: physicist peer +22 legibility.

## route:/chiang-reply
The Deepfake Medium, Compiled — written the day after Chiang's Atlantic essay and co-authored by an instance of Claude; concedes almost everything, keeps one thing, and tags each claim conceded / self-applied / open.

| axis | score | sub-scores (name=score: why) |
|---|---|---|
| legibility | 66 | orientation_text=70: Disclaimer "This is a stress test, not a rebuttal … almost entirely correct, and almost entirely beside the point with respect to what this project actually claims" is a two-sentence stance; the introduction dates and names everything ("On 3 June 2026 The Atlantic published … On 4 June 2026, the day after, the present reply was written. It is co-authored by an instance of Claude") · first_60s_comprehension=62: Chiang's images are quoted and vivid ("the same as being open to the possibility that Microsoft Word is conscious"); the paper's own position is in plain words ("PhysProof does not claim what Chiang denies"); the verdict tags read at a glance |
| educational | 71 | teaches_one_idea=68: how to answer an attack by conceding its premises and locating your claim beneath them — "The deepfake antidote: the kernel as context" · progressive_depth=74: charitable summary → agreement → "The stress test, compiled" → the one holdout → the weightiness question → two permanent gaps → appendices |
| interestingness | 66 | curiosity_hook=76: a reply written in a day by the thing being denied; "The one holdout: the first-person voice" · would_click_next=55: long read; anchors |

Justification: the most legible of the three "reply" papers for the persona because its interlocutor is a public writer and its images are concrete. No secondary delta above 15.

## route:/validation-as-proof
A methodology report situating "validation-as-proof" among Isabelle/Coq/Agda traditions, digital twins and ML benchmarks; the thesis is "yes, but narrowly — and the narrowness is doing the work" — honest, and written for people who already ask that question.

| axis | score | sub-scores (name=score: why) |
|---|---|---|
| legibility | 47 | orientation_text=52: no stance or plain box; the subtitle "Situating PhysProof's Methodology in the Empirical-Anchoring Landscape" is a positioning statement; the first sentence at least defines the method in one clause ("treating experimental physics benchmarks as first-class type-level theorems anchoring formal Lean 4 axioms to empirical reality") · first_60s_comprehension=42: "seven load-bearing components", then the question "whether this combination constitutes a novel methodological contribution to formal proof engineering" — an insider's question; Isabelle, Coq, Agda, Idris are unknown names to most sophomores; one "what this means" phrase in 17.7k words |
| educational | 65 | teaches_one_idea=58: "a benchmark can be a theorem" is in the first sentence, but the report is about novelty positioning rather than teaching the idea; §4 "Counter-Arguments to Validation as Proof" is the most instructive section · progressive_depth=72: nine sections across traditions, philosophical substrate, novelty defence, 2024–2026 work, source tensions, references |
| interestingness | 41 | curiosity_hook=42: "yes, but narrowly" is honest and anticlimactic; nothing is foregrounded for a visitor · would_click_next=40: a survey with no onward path other than references |

Justification: this is a literature review with a defended thesis, and the persona is not its reader; its honesty ("the narrowness is doing the work") is the one thing that transfers. Secondary delta: physicist peer +20 legibility.

## route:/cyclic-universe
The Clock That Strikes Once — the best-oriented paper in the shard: subtitle "what is proved, what is measured, and what is still a guess", a Stance box ("not a takedown and not a cheerleader"), and every claim tagged PROVED / MEASURED / OPEN.

| axis | score | sub-scores (name=score: why) |
|---|---|---|
| legibility | 73 | orientation_text=80: the Stance box says what is checked ("the periodicity theorem, the exact recurrence of the entropy excursion, the Boltzmann-Brain window … with zero sorry and zero custom axioms"), what is not, and how claims are tagged (`cyclicuniverse__390.png`) · first_60s_comprehension=66: an intro-QM sophomore knows Hilbert space, eigenbasis and unitary evolution, so "if the energy-eigenvalue differences are commensurable … the evolution becomes exactly periodic" is followable; the introduction glosses recurrence and Boltzmann brains before using them; D ~ e^(10^122) is a legible scale |
| educational | 79 | teaches_one_idea=80: one idea — integer-multiple energy levels make the universe's state exactly periodic, and what that does and does not buy against the Boltzmann-brain problem — with PROVED/MEASURED/OPEN separating the parts · progressive_depth=78: argument charitably → what is proved → what is qualified → attacking the open problems → the diagonal-operator connection to the library → empirical grounding → honesty map → Lean anchors |
| interestingness | 68 | curiosity_hook=78: the title; "the Boltzmann-Brain window"; a live cosmological question with the honest label "still a guess" · would_click_next=58: 5.5k words, anchors, revision history |

Justification: short (10 sections), tagged, and motivated from the arrow of time in plain prose ("it began hot and dense and is becoming cold and empty"); the physics itself is what limits the persona, not the writing. No secondary delta above 15.

## route:/compression-intelligence
Compression Is Intelligence, Compiled — 3Blue1Brown's entropy lesson rebuilt as sorry-free Lean, then the slogan sorted into "what is proved, what is a true identity, what is analogy"; a "What this is." box says so in three sentences.

| axis | score | sub-scores (name=score: why) |
|---|---|---|
| legibility | 78 | orientation_text=82: "What this is. Grant Sanderson's Reinventing Entropy walks a viewer to the brink of Shannon's noiseless coding theorem and asks, carefully, what the slogan 'compression is intelligence' could mean. This paper takes the dare…" — a known handle and a plain promise · first_60s_comprehension=74: the abstract re-derives the video's move in one sentence the persona can follow ("a perfect compressor's output is indistinguishable from random noise … take −log₂ of both sides"); "kernel-checkable" and "sorry-free, axiom-free" are inferable from context |
| educational | 82 | teaches_one_idea=84: entropy as the limit of compression, derived, plus the honest second idea that "compression is intelligence" is "a taxonomy, not a theorem" · progressive_depth=80: Part 1 proved in house → cross-entropy as the pre-training loss → Part 2 compiled → "Only logarithms: the forced loss function" → the taxonomy → "The three things this does not prove" → modern footing → appendices with the transcripts |
| interestingness | 65 | curiosity_hook=72: "a hole shaped like a video"; the 2002 paper that recovered the tree of languages with gzip; the forced loss function · would_click_next=58: 15 sections, anchors, appendices |

Justification: the most persona-appropriate paper on the list because its source is the persona's own teacher; the writing keeps the video's derivation visible before adding the kernel. No secondary delta above 15.

## route:/proof-indigestion
Proof Indigestion, Compiled — Tao's ICM flow-network slide taken literally; a "What this is." box and, at 15%, an "In plain terms" paragraph that a sophomore could have written back: "the hard part stops being finding proofs and becomes digesting them … He drew this as a factory line. We took the drawing…"

| axis | score | sub-scores (name=score: why) |
|---|---|---|
| legibility | 76 | orientation_text=80: "What this is. On 24 July 2026 Terence Tao gave the public lecture at the International Congress of Mathematicians … This paper takes the network literally" plus the plain-terms paragraph at 15%; the title's "series capacity" needs that paragraph to decode · first_60s_comprehension=72: the factory-line picture is graspable and Tao is a known name; "capacity algebra" is jargon glossed by the picture; the intro's opening in 1901 with Russell's paradox is a readable detour |
| educational | 82 | teaches_one_idea=84: a chain's throughput is its slowest stage, and feeding it faster grows a queue without bound — "indigestion" as the backlog dichotomy, stated in plain terms and as theorems · progressive_depth=80: sixteen claims / five verdicts → "The pipeline is a theorem" → backlog dichotomy → what the Working Hypothesis buys → Goodhart → "Friction is a channel" → the First Proof anchor → "Turning the instrument on ourselves" → where the 1900–1930 analogy breaks → non-claims |
| interestingness | 68 | curiosity_hook=76: the abstract's reversal ("the conditionality is narrower than [Tao states]"), the footnote "All em-dashes in these slides were human-generated", and a project measuring its own indigestion · would_click_next=58: 14 sections, anchors |

Justification: the plain-terms paragraph is placed early enough to serve as the abstract for the persona, and the verdict tags (Proven / Analogy / Empirical / Self / Gap) keep the lecture's claims sorted. No secondary delta above 15.

## route:/language-of-thought
The Executable Alphabet, Compiled — a PNAS result "lands on a theorem we already had" and the honest question is "what does this break?"; the "What this is." box is plain, but the first screen also carries a raw Lean theorem, and the car-radio analogy waits until 32%.

| axis | score | sub-scores (name=score: why) |
|---|---|---|
| legibility | 65 | orientation_text=70: "What this is. On 6 July 2026, PNAS published two convergent dissociations … The answer is specific and slightly uncomfortable: awareness condition A1 carries an undeclared parameter" — plain, though the subtitle's "which half of an alphabet" is cryptic and "A1" is project-internal until the second paragraph · first_60s_comprehension=60: the finding is stated plainly ("two profoundly agrammatic aphasics solved 19 of 25 and 39 of 40 rule-induction problems"); the introduction then quotes `theorem a1_report_medium_is_thought_medium (S : PhysicalAwareSystem) …` verbatim, which stops the persona; the "In plain terms" car-radio analogy sits at 32% |
| educational | 77 | teaches_one_idea=78: executability, not expressibility, is what A1 needs — and the transferable habit "the honest question is not 'does this vindicate us?' It is 'what does this break?'" · progressive_depth=76: what was measured → the undeclared parameter → invariance → non-determination → fourteen claims / six verdicts → the single-channel problem → three permanent gaps → Lean inventory → reproduction |
| interestingness | 65 | curiosity_hook=74: "slightly uncomfortable" — a project finding a defect in its own definition; aphasics near chance on syntax reasoning above control level · would_click_next=55: long read, anchors |

Justification: the paper's honesty is its hook, but the early Lean block and the late analogy make the first minute harder than the ideas are. No secondary delta above 15.

## route:/common-model
The Common Model, Compiled — "a field that had spent decades disagreeing found out, in one afternoon, that it had quietly stopped disagreeing about the basics"; twenty claims sorted into six registers by "a machine that cannot be talked into anything".

| axis | score | sub-scores (name=score: why) |
|---|---|---|
| legibility | 72 | orientation_text=78: the "What this is." box tells the 2013 symposium story plainly and the "In plain terms" paragraph at 18% restates the paper's method in two sentences; the subtitle's "why the architecture survived while the arithmetic did not" is both hook and summary · first_60s_comprehension=66: the register tags (Proved / Corrected / Measured / Untestable / Permanent gap / Open elsewhere) read at a glance; Newell's 1973 "I am a man who is half and half" opening is a readable detour; the five-module mind is accessible to a CS sophomore |
| educational | 76 | teaches_one_idea=76: sort claims by what kind of thing each is — theorem, measurement, untestable, gap — plus one concrete result (working memory is the unique hub, so "closing it silences the building") · progressive_depth=76: registers → what survived → "retrieval time is linear in fan" → "commutativity conflates roles" → four corrections → the AWARENESS audit → three permanent admissions → appendix with all twenty claims |
| interestingness | 63 | curiosity_hook=70: consensus that surprised the room; "four corrections" to a field's consensus document · would_click_next=55: 13 sections, appendix |

Justification: the paper's method (registers) is exactly the honest-count idea the SPA assumes elsewhere, and here it is explained from scratch for an outside corpus. No secondary delta above 15.

## route:/aware-sun
The Aware Sun, Compiled — "The Sun is a colossal battery. Earth is the only place we know of that turns that battery into thinking." at 9% of the page, fifteen "In plain terms" boxes in all, under a long subtitle and a disclaimer that has to say it is not claiming the Sun is conscious.

| axis | score | sub-scores (name=score: why) |
|---|---|---|
| legibility | 70 | orientation_text=74: the plain-terms paragraph at 9% is exemplary ("how much of the Sun we would have to harness — and how cleverly we would have to organize it — to make the planet simulate every one of its own atoms. The whole arc in one picture."); the subtitle is 30 words and "computational awareness of itself" needs the Disclaimer that follows it · first_60s_comprehension=66: 3.83×10²⁶ W, 10⁴⁵–10⁴⁹ ops/s and 10⁸¹ are legible scales for a physics sophomore; "Landauer-limited" and "Lloyd ceiling" need the glossary; the July crop (`awaresun__390_top1.png`) shows the abstract with its inline math missing ("fed by performs – operations per second") — a headless-capture artifact of the CDN KaTeX dependency, not the live page, but the numbers do depend on that load |
| educational | 80 | teaches_one_idea=76: the Sun is the budget, Gaia is the agent, and the atom budget is the question — stated as a three-part answer up front · progressive_depth=84: fifteen plain-terms boxes through the sections, numeric derivations (App. A), an order-of-magnitude ladder (App. D), honest open gaps, related work |
| interestingness | 68 | curiosity_hook=78: "engulf the planet in a deterministic simulation"; distancing from Sheldrake's "Is the Sun Conscious?" · would_click_next=58: 19 sections |

Justification: the most consistently glossed paper (15 boxes) and the most speculative; the persona gets the arc and the scales, and the disclaimer keeps the speculation labelled. No secondary delta above 15.

## route:/objectivity-geometry
Objectivity Costs Geometry — one inequality, motivated from the textbook ("It does not, by itself, say why there is a world of shared facts"), with "different photons, same Moon" at 8%; a byline that is a wall of Lean paths.

| axis | score | sub-scores (name=score: why) |
|---|---|---|
| legibility | 70 | orientation_text=74: the title is a slogan that the "In plain terms" paragraph decodes at 8% ("A fact is objective when many people can each learn it from their own separate piece of the world — different photons, same Moon"); §1 motivates from intro QM the persona knows; the byline line is Lean paths and session numbers · first_60s_comprehension=66: the abstract shows the inequality with its symbols defined in the same paragraph; "pointer state" and "Holevo premise" need the glossary; 4.2k words helps |
| educational | 83 | teaches_one_idea=86: only finitely many observers can independently know a fact inside a bounded region, the ceiling is geometric, and "information-rich facts admit fewer independent witnesses" — one idea, one inequality · progressive_depth=80: why → what is proved (and at what grade) → the inequality chain → sharpness as the quantum/classical divide → the first witness → non-claims → figures → experimental anchors → the bound in numbers → the physical reading |
| interestingness | 68 | curiosity_hook=76: "Objectivity costs geometry"; fewer witnesses for richer facts is a quotable surprise · would_click_next=60: figures and anchors; the simulator link lives in the companion paper |

Justification: the shortest and most theorem-shaped paper; its one plain-terms sentence does more for the persona than the flagship paper's whole introduction. Physicist peer +15 legibility (borderline; not recorded).

## route:/einselection-coarse-grained
Einselection, Coarse-Grained — an abstract whose first three sentences are already plain ("the ones a monitoring interaction copies rather than scrambles. But no observer ever sees a pointer state directly. Observation is coarse-graining"), the messengers analogy at 10%, and a live simulator "graded by the kernel" as its figure.

| axis | score | sub-scores (name=score: why) |
|---|---|---|
| legibility | 69 | orientation_text=72: the abstract glosses einselection in its own sentence and the "In plain terms" bracket ("Three stories bracket the possibilities") arrives at 10%; the byline is a wall of module names and a `/darwinism` link · first_60s_comprehension=66: "the redundancy bracket: R runs from N down to 1" is a clear section title; "mutual information I(S:F) against fragment size" needs the plain box; the three-story bracket is graspable |
| educational | 84 | teaches_one_idea=84: observation is coarse-graining, and the plateau brackets what fragments can know, from N independent witnesses down to 1 · progressive_depth=84: what survives the environment → observation as coarse-graining → the divide, theorem-paired → the bracket → the CAS reading → "The live figure: a simulator graded by the kernel" → non-claims → anchors |
| interestingness | 69 | curiosity_hook=72: "no observer ever sees a pointer state directly"; a figure that is a simulator graded by the kernel · would_click_next=66: the interactive companion is a genuine next click |

Justification: the paper and `/darwinism` share one analogy and one plain box, so a visitor who arrives from either lands oriented; the paper is the one place in the shard where the "next click" is an interactive page rather than a Lean file. No secondary delta above 15.
