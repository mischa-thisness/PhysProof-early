# LEI audit 2026-08-29 — shard P3 (papers, rater P3, persona: physicist/mathematician peer)

Rubric lei-1. Judged sub-scores: legibility {section_orientation} · educational {nonspecialist_takeaway, plain_box_honest} · interestingness {stakes, surprise, tension_resolved}. One rating per paper; per-`<h2>`-section notes kept in the table. Read-only; no builds run.

**Convention for `plain_box_honest`.** The rubric scores whether a box's STATED confidence is honest (within ±20 of mine). None of the four papers states a confidence on any box (the "In plain terms" convention carries no number), so Δ is undefined everywhere: for boxed papers I score fidelity as I judge it and record "stated none"; for unboxed papers I score the absence (18–30, higher when the abstract/disclaimer self-glosses honestly). Each row below records my own confidence for the box or the nearest analogy.

## paper:chiang-reply

**Summary.** A reply paper that concedes: Chiang's eight charges compiled into a self-declared tautological classifier (4/2/1/1 by `decide`) whose content is two permanent symbolic sorrys — superbly oriented and unusually candid (V1.2 fabricated-quote erratum, V1.4 degenerate-witness disclosure), but no plain box, ten raw-LaTeX leaks, and a conclusion that over-sells what a symbolic sorry "records".

Source: `Papers/chiang-reply/index.html` (V1.4, 2026-07-26; 15 `<h2>`, 8,088 words, 3 SVG figures, 0 plain boxes). Papers/README.md: listed (V1.4 row).

| § | Section | Orientation (first para says what/why?) | Non-specialist takeaway | Plain box: my conf / stated / Δ |
|---|---|---|---|---|
| — | Disclaimer + Abstract | Yes — "This is a stress test, not a rebuttal"; the 4/2/1/1 shape is stated up front | A machine-co-authored reply argues machine text need not be a deepfake if its claims compile | none |
| 1 | Introduction: a reply written the day after | Yes — names the loop (Claude co-authors a reply to an essay about Claude) and gives the §-roadmap | "Make every claim inside the loop checkable" | none |
| 2 | Chiang's argument, charitably | Yes — "We reconstruct the essay as eight charges" | C1–C8 in plain English; the most accessible section | none |
| 3 | Where we agree, which is almost everywhere | Yes — "designed to concede most of Chiang's essay before it was written" | Four charges attack claims the predicate disclaims; Lean proves only underdetermination, not absence | none — HTML renders the C1/C5/C6/C7 ↔ 4.3/4.3/4.5/4.6 correspondence as two stacked lists |
| 4 | The stress test, compiled | Yes — "We state the audit as a classifier" | Verdict table; "a reader who stops at the theorem keyword has been fooled by the very medium Chiang names" | none |
| 5 | The one holdout: the first-person voice | Yes — "the charge with teeth" | No condition A1–A4 judges the sincerity of "I understand"; recorded as a sorry, with the admission that the literal Prop is degenerate-provable | none |
| 6 | The deepfake antidote: the kernel as context | Yes | "The kernel is the antidote to the deepfake medium, and a sorry is the honest first-person pronoun" | nearest analogy: my 55 / stated none / Δ undefined |
| 7 | The weightiness question | Yes | A1 tells PhysProof from a Word document but not whether the difference matters | none; raw `$f$`, `$\lceil f\rceil$`, `$S$` leak (index.html:332, 343) |
| 8 | The two permanent gaps | Yes — table of what closure would require | Policy: do not discharge | none |
| 9 | Chiang is not alone: the science of consciousness | Yes — "set the framework aside" | Six theories all say "likely not"/"indeterminate"; structure never entails phenomenality | none; raw `$\Phi=0$`, `$k_BT\ln 2$` leak (index.html:367–443); longest section |
| 10 | Conclusion | Yes — three remarks | "Compile what you write" | none |
| A | Lean anchors | Table | — | none |
| B | Heartbeats: a first-person aside | Yes — provenance gate named | Self-aware specimen of C4 | none |
| C | A note on Chiang's two ladders | Yes | Ladder pairing "not a proved isomorphism" | none |
| D | Revision history | Yes — "annotated, never rewritten" | V1.2 fabricated-quote erratum; V1.4 uncorroborated quote demoted to paraphrase | none |
| R | References | — | — | none |

| axis | score | sub-scores (name=score: why) |
|---|---|---|
| legibility | 82 | section_orientation=88: every section opens with its purpose; deductions for ten raw `$…$` LaTeX leaks (index.html:332–443) and the §3 two-list table |
| educational | 55 | nonspecialist_takeaway=75: C1–C8 and "a sorry is the honest first-person pronoun" are portable, §9 presumes philosophy-of-mind literacy · plain_box_honest=30: no box exists; nearest analogy my confidence 55, stated none |
| interestingness | 65 | stakes=68: whether any of A1–A4 adjudicates sincerity of voice (C4) — none does · surprise=55: the classifier is a tautology of construction by the paper's own admission; the surprises are the concession shape and Appendix D's errata · tension_resolved=72: C4 deferred honestly as a permanent symbolic sorry, but "the kernel records the loss" (§5, §10) over-sells — by V1.4's own disclosure the kernel can close the Prop with `sincere := fun _ => True`; only `.sorry-db` policy records anything |

**Justification.** Spot-check: `chiang_charges_audit` (`PhysProof/Foundations/Metatheory/ChiangTest.lean:396–402`) closes 4/2/1/1 by `refine ⟨?_,?_,?_,?_⟩ <;> decide` exactly as §4 states; `first_person_voice_tension` (`:435–449`) matches the §5 listing and carries the in-source comment "This shape is a weak shadow", which V1.4 now mirrors in prose. Papers/README.md lists the paper (V1.4 ledger row). The paper's orientation discipline is the best of the shard's two older papers, but the TeX twin leaks into the HTML: ten `$…$` fragments (e.g. `$\Phi=0$` at index.html:367) display raw. For a peer the stake is internal — a self-defined predicate audited by its authors — yet the audit is honest to the point of conceding the match, and its revision history (a retracted quotation, a demoted quotation) is more unusual than its theorem. Secondary personas: a curious visitor gains on §2 and loses on §9 — net within 15; no delta recorded.

## paper:einselection-coarse-grained

**Summary.** The quantum-Darwinism profile anatomy (GHZ 2S ceiling vs classical S vs synergy R = 1) assembled from oracle-level Lean witnesses with three declared-vs-computed closures and a kernel-graded simulator; well oriented but identifier-dense, three plain boxes with no stated confidence (one overclaims), and **absent from `Papers/README.md`** (0 hits, no ledger row — confirmed, not fixed).

Source: `Papers/einselection-coarse-grained/index.html` (V1.0, 2026-08-21; 12 `<h2>`, 4,030 words, 2 SVG figures + 1 live figure `/darwinism`, 3 plain boxes).

| § | Section | Orientation | Non-specialist takeaway | Plain box: my conf / stated / Δ |
|---|---|---|---|---|
| — | Abstract + box | Yes, though 336 words (mechanical 30.6 words/sentence) | Three plots bracket objectivity: plateau + echo, plateau only, nothing-until-everyone | box 1: 80 / none / undefined — "echo" = discord is apt; "N, N, and 1 audiences" generalizes the N = 2 quantum instance |
| 1 | Einselection: what survives the environment | Yes — "Decoherence begins with an embarrassment"; hands off to the paper's question | The environment selects which states can be copied | none |
| 2 | Observation is coarse-graining (+2.1) | Yes — "Nobody measures a dust grain by touching it" | Redundancy = how many independent audiences a fact has; §2.1 admits the entropies are declared "oracles" | box 2: 75 / none / undefined — "every handful agrees" is not in I(S:F) |
| 3 | The quantum/classical divide, theorem-paired | Weak — opens with a fact, not the section's purpose | 2S with purity vs S with provable non-purity; the gap is discord | none |
| 4 | The redundancy bracket | Yes — "How much can redundancy vary over classical profiles?" | R runs N → 1; the N = 0 corner is witnessed, not hidden | none |
| 5 | Reading the framework onto CAS (+5.1–5.3) | Yes — "a proposed instantiation, stated as such everywhere it appears" | Macaque conflict data lands "sparse"; five breaking points; Dubuis "five numbers" restraint | box 3: 65 / none / undefined — "exactly where a broadcast picture says it should" contradicts the body's "consistent with, never establishes" |
| 6 | The live figure | Yes — "not printed here — it runs" | Simulator self-checks seven values against the kernel at page load; s > 0 curves are unverified JS | none (closed forms re-derived by me: correct) |
| 7 | Non-claims and admissions | Yes | In-tree `quantumDiscord` is identically 0 (vacuous, retagged s797); the paper leans on cited literature only | none |
| 8 | Experimental anchors | Table | "fidelities, not plateau points" | none |
| 9 | What is new here | List | — | none |
| 10 | References | — | — | none |
| — | Version history & license | — | No new permanent sorrys | none |

| axis | score | sub-scores (name=score: why) |
|---|---|---|
| legibility | 72 | section_orientation=76: §1/§2/§4/§5/§6 open with purpose, §3 opens with a fact; Lean identifiers carry §3–§4 (`casBroadcast_ceiling_eq_S`, `synergy_I_proper`) so it reads as a ledger; 336-word abstract; not in Papers/README.md |
| educational | 66 | nonspecialist_takeaway=74: messengers / committee-XOR model, "the bookkeeping does not mistake a collective secret for an objective fact" · plain_box_honest=58: three boxes, none states a confidence; my fidelity 80 / 75 / 65; box 3's "exactly" overclaims against the body |
| interestingness | 63 | stakes=58: R over classical profiles spans [1, N] with both ends witnessed so synergy is detected not misreported — true, but oracle-depth arithmetic on declared entropies · surprise=62: N = 0 profile admits `PureGlobalState` while violating Araki–Lieb; discord ≡ 0 admitted; "the number that was five numbers" · tension_resolved=70: declared-vs-computed closed three ways (`ghz_reduced_system`, `= log 2`, `casBroadcastSetupH`), remainder deferred explicitly in §7 |

**Justification.** Spot-checks: `synergy_redundancy (N) (hN : 1 ≤ N) … = 1` (`PhysProof/Foundations/QuantumDarwinism/SynergyBroadcast.lean:235–237`) and `casBroadcast_redundancy … = N` (`ClassicalBroadcast.lean:373–375`) match §4 including the 0 ≤ δ < 1 range; `ghz_reduced_system : ghzDensity.traceRight = mixedQubit` (`BroadcastCircuit.lean:295`) is quoted verbatim; DKF `72/100 ± 8/100` and `30/100 ± 13/100` (`PhysProof/Validation/CollectiveComputationTest.lean:169–190`) match §5.1; the discord vacuity retag is at `SpectrumBroadcast.lean:402–405`. I re-derived the simulator's four closed forms for the branching state with record overlap s — S_S = h((1+sᴺ)/2), S_F = h((1+sᵐ)/2), S_SF = h((1+sᴺ⁻ᵐ)/2) by global purity, χ(m) = S_F — they are correct and reproduce the N = 2, s = 0 kernel values (ln 2, 2 ln 2, R½ = 2). `Papers/README.md` omits the paper entirely (no bullet, no ledger row): recorded, not fixed. For a peer the physics is Zwolak–Zurek/Korbicz textbook; the paper's value is the honesty engineering (three closures, the N = 0 corner, the discord admission), which is also what makes §3–§4 read like a ledger rather than a paper. Secondary personas: the live simulator and messenger model would raise a curious visitor's interest by ~10 — within 15; no delta recorded.

## paper:objectivity-geometry

**Summary.** The Bekenstein bound composed with quantum-Darwinist redundancy into R_δ ≤ 4πRE/((1−δ)S), the constant proved sharp by a Bell-pair witness and halved under Holevo classicality — the best-oriented paper in the shard, five faithful plain boxes (no stated confidence), honest about oracle witness depth and the 18-orders gap between ceiling and practice.

Source: `Papers/objectivity-geometry/index.html` (V1.1, 2026-08-16; 12 `<h2>`, 3,764 words, 3 SVG figures, 5 plain boxes — the mechanical count of 6 includes the version note's mention of the phrase). Papers/README.md: listed (V1.1 row).

| § | Section | Orientation | Non-specialist takeaway | Plain box: my conf / stated / Δ |
|---|---|---|---|---|
| — | Abstract + box | Yes — the bound displayed in both regimes | Finitely many knowers per region; bigger fact, fewer knowers | box 1: 85 / none / undefined — "the only kind that actually makes facts public" is interpretive but defensible (SBS states are cq) |
| 1 | Why objectivity needs explaining | Yes (V1.1 addition) — the intersubjectivity half of the measurement problem | Moon/photons copy machine; 10⁸ records per μs; "What the program lacked was an external ceiling" | box 2: 85 / none / undefined |
| 2 | What is proved (and at what grade) | Yes — "Skim the table on a first read; §§3–5 walk through the content" | Every row names a declaration and its honest-count grade | none |
| 3 | The inequality chain | Yes — premises hAL / hcap named as binders | Three inequalities chained; budget ÷ cost-per-knower | box 3: 90 / none / undefined |
| 4 | The constant is sharp, and it is the quantum/classical divide | Yes — "V0.2 left exactly one item in its queue: is the factor 2 tight?" | The 2 is reached only by correlations no second observer can share; objective facts pay 1 | box 4: 85 / none / undefined |
| 5 | The first witness, and why it matters | Yes | "A definition without a witness can hide an impossibility indefinitely" — first oracle unrealizable | box 5: 90 / none / undefined |
| 6 | What this is NOT | Yes | Not quantum gravity; composition not derivation; sharpness at oracle depth; no δ > 0 saturation claimed | none |
| 7 | Figures | Captions | — | none |
| 8 | Experimental anchors | Yes — four platforms, two encodable | ≈1.83 not encoded because the source states no uncertainty | none |
| 9 | The bound in numbers | Yes — "Nothing in this section is Lean-anchored" | Desk: ≈3×10²⁶ knowers per bit-fact; capacity-filling fact: 1 knower; Schwarzschild identity as units check | none |
| 10 | The physical reading | Yes | Objectivity is a resource with a geometric budget | none |
| — | Version | — | V1.1 changed no mathematics | none |

| axis | score | sub-scores (name=score: why) |
|---|---|---|
| legibility | 92 | section_orientation=93: every section opens with its question ("is the factor 2 tight?"; "Nothing in this section is Lean-anchored") and §2 tells the reader how to read the table |
| educational | 80 | nonspecialist_takeaway=85: the copy-machine budget and "a fact comparable to its container cannot be public" · plain_box_honest=74: five boxes, all faithful (my 85/85/90/85/90), none states a confidence — Δ undefined for all five |
| interestingness | 79 | stakes=76: a geometric ceiling on independent knowers whose constant is the quantum/classical divide; claimed first QD formalization in any proof assistant — at oracle depth and 18 orders above supply, both stated · surprise=76: the constant 2 is attained only by a witness with zero objectivity; capacity-filling facts admit ≤ 1 knower; the first candidate oracle was unrealizable · tension_resolved=86: V0.2's question settled both ways with the δ > 0 caveat; the Clausius middle deferred as a named field |

**Justification.** Spot-checks: `bellPair_saturates_capacity` (`PhysProof/Foundations/QuantumDarwinism/ObjectivitySharpness.lean:554–557`) states R₀·((1−0)·S) = 2·2·(S(mixedTwoQubit)/2); `capacity_constant_lt_two_fails (c) (hc : c < 2)` (`:570`), `bellPair_not_classical` (`:584`) and `broadcastQubit_holevo` (`:273`) are the theorem pair §4 names; the file carries 14 `assert_no_sorry` (§4's "fourteen theorems") and 7 `assert_pure_kernel` including the three headline ones (`:655–661`); `objectivity_finite_in_bounded_region` (`ObjectivityBound.lean:370–376`) takes hN / δ < 1 / hsys / hAL as named binders as §3 claims; Chen 2019 fidelities `859/1000 ± 2/1000` and `703/1000 ± 4/1000` (`PhysProof/Validation/QuantumInfo/QuantumDarwinismTest.lean:130–150`) match §8. I re-derived the Bell-pair profile — S = 2 ln 2, S_F = |F|·ln 2, I(S:{E₁}) = 2 ln 2 = S so f₀ = ½, R₀ = 2 and R₀S = 2NL with equality — and the GHZ Holevo equality on proper fragments: the sharpness arithmetic holds. A peer's residual reservation is the one the paper itself prints: at oracle depth the "physics" is three inequalities on declared entropies, and the bound is astronomically loose in practice ("denies the principle, not the practice"). Secondary personas: none differ by more than 15.

## paper:validation-as-proof

**Summary.** A 16.6k-word methodology memo (hyperresearch output) arguing "novel, but narrowly" and delivering the shard's most self-damaging honest finding — 21/21 inspected bounds are calibration, ~6–8% of axioms genuinely validated — but with no figures, no plain box, three internally inconsistent counts (sixty vs eight derived bounds; 224 vs 227 measurements; 65 files vs 78 live), and a repeated "thin coverage is our credibility story" reframe that reads as spin.

Source: `Papers/validation-as-proof/index.html` (unversioned, May 2026, "figures refreshed June 2026 (session 676)", citations refreshed s738; 12 `<h2>`, 16,618 words, 0 figures, 0 plain boxes). Papers/README.md: listed (methodology row).

| § | Section | Orientation | Non-specialist takeaway | Plain box: my conf / stated / Δ |
|---|---|---|---|---|
| — | Introduction | Yes — seven components, thesis "yes, but narrowly", roadmap | The kernel as arbiter of both mathematical consistency and empirical adequacy | none |
| 1 | Formal-methods traditions (A–E) | Yes — "Every mature proof-assistant ecosystem has drawn a proved-versus-validated line. None has made that line type-checkable" | Bobbin et al. named the gap; the CODATA churn cost is owned | none |
| 2 | Scientific software validation (A–E) | Yes — "strongest source of structural precedent … and negative pressure" | AIAA calibration vs validation: Z-boson bound 8% wide for a 0.002% measurement; §2.E "sixty" derived bounds | none |
| 3 | Digital twins, FAIR, ML benchmarks (A–E) | Yes | Goodhart: bounds are the gameable surface; alpha_s 5σ mutant passes; says "224 benchmarks" (227 elsewhere) | none |
| 4 | Counter-arguments (A–E) | Yes — "survives substantive philosophical objections" | Quine–Duhem conditional isolation; Searle answered by level-relocation | none |
| 5 | Philosophical substrate (A–F) | Yes — "The substrate question matters because…" | Wheeler motivates, OSR licenses; Putnam's verificationist exit "half-built" | none |
| 6 | Novelty defence (A–F) | Yes — "Committed thesis." | Evaluator-direction inversion table (AlphaProof … PhysProof) | none |
| 7 | Venue and audience | Yes | ITP 2026 + Foundations of Physics | none |
| 8 | 2024–2026 contemporary work | Weak — funding-programme roundup; "The query's reference to 'NSF FoMR' appears to be a misremembering" leaks the research prompt | — | none |
| — | Source Tensions | Yes — seven Side A / Side B / Resolution blocks | Tension 3: calibration wins for the bulk | none |
| — | Conclusion | Yes | "Eight node-bounds have been converted so far" contradicts §2.E/§6.A's "sixty" | none |
| — | References | — | — | none |

| axis | score | sub-scores (name=score: why) |
|---|---|---|
| legibility | 62 | section_orientation=72: every section and sub-section opens with its claim and the Side A/B/Resolution format is navigable; but 16.6k words, A–F sub-sections, zero figures (svg=0, img=0) under a "figures refreshed" masthead (ambiguous — numbers, presumably), and §8's leaked prompt sentence |
| educational | 40 | nonspecialist_takeaway=52: the calibration-vs-validation lesson with the Z-boson / J/ψ examples is transferable; the rest presumes seL4/CompCert/OSR/Putnam fluency · plain_box_honest=18: no plain box, no analogy anywhere; nothing to rate |
| interestingness | 64 | stakes=72: is the flagship Validation layer validation or calibration? — mostly calibration; ~6–8% of axioms genuinely validated · surprise=66: label-vs-content asymmetry ("Chiral perturbation theory" over `Set.Icc [130,150]`); phantom 71% → 33.6%; alpha_s 5σ mutant passes · tension_resolved=58: Tension 3 scoped honestly and the no-widening hook verified, but "we know we validate 6–8%" is repeated four times as the contribution (§2.B, §6.E, T5, Conclusion) — judo, not resolution — and the derived-bound count is "sixty" (§2.E, §6.A) and "Eight" (Conclusion) in one document |

**Justification.** Spot-checks: `class TestablePrediction` is at `PhysProof/Validation/TestablePrediction.lean:132` with the generic modus-tollens `falsify` the paper describes; `scripts/check-bound-widening.py` exists and `test-bound-widening` is in the Makefile's `INTEGRITY_CHECKS` (`Makefile:387`, invoked `:444`) — the "first enhancement landed" claim holds; `alpha_codata_shift_detected` (`FundamentalConstantsTest.lean:404`) and `alpha_s_5sigma_high` (`MutationTest.lean:293`) exist. Counts drift against source: live Validation has 78 `.lean` files (paper: 65), 267 experiments in `data/experiment-benchmark.json` `stats.total_experiments` (paper: 227 / 224), 286 `Measurement` records, ~156 `axiom` declarations (paper: 163), and 64 `*_matches_derived` theorems across 39 files — so "sixty" is the near-live figure and the Conclusion's "Eight" is a stale remnant. The paper dates itself May 2026, so drift is expected; the internal contradiction is not, in a paper whose thesis is count honesty. For a peer the calibration verdict of §2.B is the genuinely valuable content — it is the only place in the shard where a paper turns the honesty machinery on the project's own flagship layer and reports an unflattering number — but the surrounding 14k words of survey dilute it. Secondary persona: curious visitor, legibility −20 (recorded).

