# Design: the fifteenth "X, Compiled" paper — Schmidhuber 2009 (SICE 48(1):21-32)

Role: DESIGNER, lens compiled_paper. Read-only scoping pass, 2026-10-04, HEAD fa82c1040.
Checkpoint file: findings appended as they land. Nothing outside META/schmidhuber-scope-2026-10-04/ written.

## Checkpoint 0 — inputs read
- Paper text sicejl_48_21.txt lines 1-470 (all body text; reference list not read line by line).
- maps/compiled_idiom.md in full; probes idiom_01, awareness_01, instrument_00, self_data_01 in full.
- .claude/skills/papers-index/SKILL.md in full (fourteen entries; register-sort idiom).
- lit/src_arxiv_0812.4360v2.txt lines 740-929 (Appendix A, eqs 2-7) read directly.
- Rich.lean:225-300 (thermostat pair), RichWitness.lean:200-250 (NonDegenerate, A1Rich).
- Digest JSON for the other maps and lit reports (not re-opened unless cited below).

## Checkpoint 1 — two findings from reading the sources against each other

F1 (text-level, verified in lit/src_arxiv_0812.4360v2.txt:755-756, 773-774, 861):
the long version defines h(t) = [x(t), y(t), r(t)], r(t) = g(r_ext(t), r_int(t)), and
r_int(t+1) = f[C(p(t), h(<= t+1)), C(p(t+1), h(<= t+1))]   (eq. 5).
So r_int(t+1) is a component of h(t+1), which is an argument of the C that defines r_int(t+1).
As displayed, eq. (5) is a fixed-point equation for the reward, not a definition.
The asynchronous scheme (eq. 6, lines 884-901) evaluates on h_old = h(<= t) and emits the
reward at a later step tau, so it is well-founded when tau > t. The SICE paper inherits the
loop informally: principle 1 stores "the entire raw history of actions and sensory observations
including reward signals" (txt 77-78) and principle 3 generates "an intrinsic reward signal"
from the compressibility of that history (txt 103-108, 60-61).
The lit report (formal_framework) notes the self-reference "not analysed by the author".
Status: a definitional slip with an obvious repair (one-step delay); NOT a claim that any
implementation is broken.

F2 (self-data, ad hoc recount — NOT an official instrument): the number of distinct
non-kernel, non-sorryAx axioms named in `.axiom-closure-census.json` -> impure[*].axioms,
at each of the 16 commits that touched that file plus the working tree:
  4801e782f 2026-08-17: 199 | ffcd61956 08-26: 200 | 4b87d182d 08-27: 200 | 08fc3e9f9 09-01: 200
  5719059e9: 200 | 5089961c6: 200 | 3e91a01cb: 200 | d00cc333b 09-08: 198 | 1f2385d82: 198
  8742e4734 09-09: 196 | 53c9f56fd: 196 | a44af0465 09-19: 184 | a14d51a0e: 184
  1ad0ddb18 09-25: 183 | e4326b763 09-26: 183 | 93871365e 09-26: 183 | working tree (generated
  2026-09-29T16:44:14, uncommitted): 182.
Census `pure` over the same commits: 16523, 17200, 17192, 17868, 18005, 18044, 18060, 18060,
18512, 18545, 18547, 19412, 19466, 19582, 19755, 19896, 20028. `impure_count`: 758, 759, 750,
755, 756, 750, 747, 743, 746, 744, 744, 740, 740, 739, 739, 739, 737.
Against that, `.proof-kind-history.jsonl` rows 911, 912, 913 all read genuine 554, raw 649,
axiom_discharged 74, trust_weighted 597.5 (tail of the file, read directly).
Reading: over s911-s913 the headline counter registered zero on every column while the
trusted axiom base shrank 183 -> 182 and census-pure rose 19582 -> 20028. Two in-house
observers of the same commits disagree about whether anything happened.
Caveats: script at scratchpad/axbase.py (tmpfs; the counting rule is: union of impure[*].axioms
minus {propext, Classical.choice, Quot.sound, sorryAx}); one +1 step exists (199 -> 200 at
ffcd61956), so the series is non-increasing only from 2026-08-26 on; `pure` counts every
scanned declaration (instances, auto-generated), so it measures volume, not learning.

## Checkpoint 2 — AWARENESS bridge for S3.2: COMPILED
File: probes/design_compiled_paper_01_awareness_bridge.lean (imports Awareness.Rich + AlphabetRelativity only).
Compiled clean on first run with the prescribed `lake env lean` command (exit 0, no error / warning / sorry lines);
`#print axioms` on six headline theorems = [propext, Classical.choice, Quot.sound].
Core `IsAware`, A1..A4 untouched; everything is a side-definition.

Reading used: `enc p` = what the agent observes in state p; `f p` = what it emits; `interp code` = its fixed
decoder; `code` = the candidate self-symbol. Two-part ledger: rawHistoryCost = obsCost + actCost (store both
streams verbatim); selfModelCost = code.length + obsCost (store observations plus one self-code).
`selfModel_saves_iff : selfModelCost S code ps < rawHistoryCost S ps ↔ code.length < actCost S ps` (omega).

Two compiles of the S3.2 sentence "it will profit from creating some sort of internal 'symbol' or code ...
representing itself":
- UNIFORM  `SelfCodeProfits S := ∃ code, (∀ ps, replay S code ps = rawSelfHistory S ps) ∧
            ∀ B, ∃ ps, selfModelCost S code ps + B < rawHistoryCost S ps`
- HISTORY-WISE `HistorywiseProfit S := ∀ N, ∃ ps code, N ≤ ps.length ∧ replay S code ps = rawSelfHistory S ps ∧
            selfModelCost S code ps < rawHistoryCost S ps`

Kernel-checked results:
- (T1) `selfCodeProfits_iff : SelfCodeProfits S ↔ AlphabetizationClosure S ∧ ∃ p, S.f.f p ≠ []`.
  The uniform S3.2 criterion is EXACTLY A1 plus non-silence. Not a deep proof (replicate a non-silent state);
  the value is the exactness: it says what S3.2 adds to A1 (one emitted symbol) and nothing else.
- (T2) `historywiseProfit_independent_of_closure`: A1 without history-wise profit (the declared capstone stub
  `physproofSystem`), and history-wise profit without A1 (`tableSystem`, a lookup-table decoder over Nat states).
  So "compressing the history so far with a self-symbol" neither implies nor follows from A1.
- (T3) a three-rung ladder, both inclusions strict:
    A1Rich ⟹ SelfCodeProfits ⟹ AlphabetizationClosure
  `a1Rich_selfCodeProfits`, `selfCodeProfits_closure`; strict above by `hum_profits_not_rich` (a system emitting
  `[true]` forever: profitable self-symbol, not rich); strict below by `stub_not_selfCodeProfits`.
  `thermostat_not_selfCodeProfits` (the in-tree thermostat is silent); `rich_selfCodeProfits` (the BF witness).
- (T1') `selfCodeProfits_historywise`: uniform ⟹ history-wise.
- (T4) `selfCodeProfits_marker_silent (m)`: on the rich witness the profitable self-symbol holds and every §4
  marker is still free. TAUTOLOGY OF CONSTRUCTION (the marker is a free Bool field) — disclose.

Self-check notes: (i) disguise test — T1 says outright that the uniform criterion IS A1 in costume plus one bit;
that is the finding, not a hidden defect. (ii) degenerate model — `humSystem` (constant output, constant
interpreter) satisfies the uniform criterion, so the criterion is cheap: it sits strictly below the rich grade.
(iii) histories are arbitrary state lists, not orbits of `P.evolution` (that field is read by no A-condition;
awareness map T4) — the statement is about replayability of any finite record, and says so.

## Checkpoint 3 — three definition repairs: COMPILED
File: probes/design_compiled_paper_02_definition_repairs.lean (import Mathlib). Exit 0, one unused-variable
warning, no error lines; `#print axioms` on five names = [propext, Classical.choice, Quot.sound].
- R1 sign of beauty. `printed_sign_interest_nonneg_iff (c) (hc : 0 < c) (L : ℕ → ℝ) :
  (∀ t, 0 ≤ c * L (t+1) - c * L t) ↔ Monotone L` and `repaired_sign_interest_nonneg_iff ... ↔ Antitone L`;
  `printed_sign_learning_is_negative`. With the printed "proportional to the number of bits", interestingness
  is nonnegative exactly when the compressor never improves. The author's 2010 text says "the negative number
  of bits" (lit/formal_framework, fetched) — the repair, made without an erratum.
- R2 reward inside its own history (F1 above). `sync_reward_no_solution`, `sync_reward_two_solutions`
  (nonnegative code-length functions A, B of the reward entry for which r = A r - B r has no / two solutions),
  `sync_reward_unique_of_const` (if neither code length depends on the reward entry the loop is harmless),
  `delayed_reward_exists_unique` (a one-step delay makes the reward sequence exist uniquely, under the explicit
  hypothesis that F t reads only indices ≤ t). Verified in lit/src_ieee_tamd_2010_preprint.txt:104,146,172 that
  the 2010 revision KEEPS the loop (same triple, same g, same h(<= t+1)).
  Honest size: (i),(ii) are two-line possibility witnesses with invented A, B; (iii) is ordinary recursion.
  The content is the observation that eq. (5) is not a definition as displayed, plus the dichotomy with eq. (3):
  read literally C_l = l(p) ignores the history (loop harmless, reward data-independent); read as the 2010
  two-part code it depends on the reward entry (loop real).
- R3 Figure 1 caption. `fig1_slopes_pair_into_three_orthogonal_grids` (the six printed slopes pair into exactly
  the three perpendicular families the caption calls "three rotated, superimposed grids");
  `fig1_compression_breaks_orthogonality` (after the final 1 - 2^-4 vertical compression the product of paired
  slopes is -225/256). Arithmetic on the caption; garnish, not a finding.
- R4 S2 budget vs measured TV rate: `storage_arithmetic_is_an_equality`, `tv_lower_edge_exceeds_budget`
  (7.2x), `tv_centre_exceeds_budget` (20x). The TV literals (0.25 ± 0.16 Mbyte/s, Itti and Baldi 2009 Table 1)
  are as reported by the empirical lit agent from a tag-stripped author manuscript: UNVERIFIED by me; the Lean
  lines are arithmetic on those literals only.
So of three definitional defects found by compiling, the author's 2010 revision silently repairs two
(sign of B; C_l as a two-part code that extends to the grown history) and keeps the third.

## Checkpoint 4 — self-applied measurements: COMPILED (statistics of transcribed lists)
File: probes/design_compiled_paper_03_self_applied.lean. Exit 0, no error lines.
- `headline_large_moves_all_negative`: on the Linux-seat `genuine` series (329 rows, list copied from
  probes/self_data_01_reward_series.lean) exactly five steps move by 8 or more, all negative, summing to -188;
  no gain exceeds 5. (Python re-derivation of sorted deltas: -131, -20, -15, -14, -8, -5, -1 | ... | 5.)
- `axiom_base_census`: on the 17-point ad hoc axiom-base series (F2): 10 zero steps, 5 reductions
  (2, 2, 12, 1, 1), 1 increase (+1), net -17; largest single step -12 (commit a44af0465, whose title reads
  "road-001 U6 complete: the last kernel-refuted axiom is deleted").
- `two_observers_disagree_911_913`: last three headline rows [554, 554, 554]; last four axiom-base points
  [183, 183, 183, 182]; census-pure [19582, 19755, 19896, 20028] (+446). No axioms needed (decide).
- `two_pin_sign_split`: 554 < 557 and 557/657 < 554/649 — between the published pin (commit 2a36cb2d5,
  VericodingTest.lean:1354) and HEAD the count fell and the fraction rose.
- `census_pure_not_monotone`: the volume series has one decrease (17200 -> 17192).
What Lean does NOT check: that the lists equal the files. I re-read the jsonl tail (rows 905..913) and ran
the axiom recount myself; the 329-row list is the self_data map reader's transcription.

## Checkpoint 5 — register skeleton + permanent-sorry CANDOR test: COMPILED
File: probes/design_compiled_paper_04_register.lean (imports ProofEconomy.Goodhart + the two assert utilities).
Exit 0. `progress_claims_audit` depends on no axioms; `adjectives_compile_only_by_definition` on [propext].
- 30 claims, 9 verdicts: 9 provenInHouse · 2 correctedInHouse · 3 definitionalReading · 5 scopeBoundary ·
  1 citedTheorem · 4 empiricallyAnchored · 3 selfMeasured · 1 permanentGap · 2 outOfScope (`decide`).
- Second audit over claim KINDS (13 evaluative / 17 quantitative, split by a syntactic rule on the quoted
  sentence's main predicate): all 3 definitional readings are evaluative; provenInHouse splits 4 / 5.
- Lockstep example, Nodup example, length example.
- `RealisticWorldsRewardCuriosity` (the shape of the one proposed permanent sorry) closes degenerately
  (`example`, compiled): the CANDOR paragraph below is therefore true as written.
- `curiosity_can_kill_the_cat`: a two-policy world with more progress and less external value, not aligned.
  A constructed witness (Bool, two indicator functions) — a possibility proof, nothing about real curiosity.
All verdicts are DESIGN TARGETS and every audit count is a tautology of construction.

---

# THE DESIGN

## D1. Title, slug, thesis

Title options (house idiom "X, Compiled"):
1. *The Steepness of the Learning Curve, Compiled* (the paper's own gloss of eq. (1); recommended)
2. *Bits Saved, Compiled* (shortest; names the unit every surviving claim is in)
3. *The First Derivative of Beauty, Compiled* (the abstract's phrase; advertises the sign repair)
4. *The Bored Observer, Compiled* (S3.5-3.6; advertises the self-applied section)
Slug: `compression-progress`. Position: fifteenth "X, Compiled" paper; sequel to *Compression Is
Intelligence, Compiled* (static code length) — this one is about the DIFFERENCE of two code lengths.

Thesis. Schmidhuber 2009 is a definitions paper: neither it nor the two longer versions prove a theorem
(lit/formal_framework, fetched). Compiled, it splits three ways. (a) The reward calculus (principles 1-3,
S4.1-4.3, the S6 "does it vanish" question inside the model) becomes a ledger identity and its corollaries.
(b) The adjectives — beautiful, interesting, boring, funny, conscious — compile only as NAMES for a code
length or a difference of code lengths; nothing about the adjective is proved, and the paper's own S3.2
says as much for the last of them. (c) Compiling the printed definitions finds three places where they do
not typecheck; the author's 2010 revision repairs two without an erratum and keeps the third.

## D2. Candidate headline findings (ranked; H0 belongs to another lens)

H0 (accounting lens, already kernel-checked as instrument_00): cumulative curiosity reward = prequential
   surprisal paid minus hindsight code length. Prior art bounds it: Mittal and Gupta 2026 have the
   fixed-data case in Lean 4; the growing-history remainder was not found in print (lit/prior_art).
H1 (this lens): THREE REPAIRS. Sign of B ("proportional to the number of bits" makes interestingness
   nonnegative iff the compressor never improves); domain of C_l (eq. 3 does not depend on the history, eq. 5
   applies the old program to a longer one); and the reward sits inside the history it is computed from
   (eq. 2 + eq. 5 is a fixed-point equation with zero, one or several solutions). 2010 fixes the first two
   in words and keeps the third (verified in the 2010 preprint text).
H2 (this lens): THE SELF-SYMBOL IS A1 PLUS ONE EMITTED SYMBOL. Read uniformly, S3.2's profitable
   self-code is exactly `AlphabetizationClosure ∧ non-silence`; read history-by-history it is logically
   independent of A1. It sits strictly between the declared and the rich witness grade.
H3 (this lens, self-applied): THE HEADLINE COUNTER IS BLIND TO THE PROJECT'S LITERAL COMPRESSION
   PROGRESS. Over s911-s913 `genuine` read 554, 554, 554 while the trusted axiom base went 183 -> 182;
   every move of 8 or more in the counter's 328-step record is a loss. "The subjective observer as a
   parameter" (S3.8), demonstrated on two of our own instruments. The axiom-base series is an ad hoc recount
   and must be re-measured by an official instrument before it is published.

## D3. Verdict vocabulary (nine; all but one already in use in the series)
provenInHouse · correctedInHouse · scopeBoundary · citedTheorem · empiricallyAnchored · selfMeasured ·
permanentGap · outOfScope, plus ONE new verdict `definitionalReading`: the sentence is true because it
introduces a name (close to CompressionIntelligence's `trueIdentityModelingClaim`,
CompressionIntelligence.lean:232). Base the file on PvsNPCompiled.lean (newest template); no shared type.

## D4. Claim table (30 claims; "txt" = line of sicejl_48_21.txt)

Anchor status key: [C:file] compiled in that scoping file; [T] in tree at file:line; [U] uncompiled / not
checked by me. Verdicts marked * depend on a theorem another lens still has to land.

| # | constructor | § | quoted sentence (txt) | verdict | Lean anchor |
|---|---|---|---|---|---|
| 1 | universeHistoryComputable | S1 | "If the history of the entire universe were computable, and there is no evidence against this possibility" (38-40) | outOfScope | none. Note: its ref. 57 is the record `.references-db:3695-3708` that splices two Christof Schmidhuber papers (lit/citation_hygiene) — repair before citing |
| 2 | shortestProgramNotFindable | S1 | "there is no general way of finding the shortest program computing any given data" (41-43) | citedTheorem | NOT `K_not_computable` [T KolmogorovComplexity.lean:320] (no computability in its type). Toy in-house form `no_computable_last_progress_bound`, `remaining_progress_undecidable` [C:computability_01]; pointer `optimal_compressor_unrealizable` [T CompressionIntelligence.lean:462] |
| 3 | grIsProgressOnNewton | S1 | "Einstein's general relativity theory yields additional compression progress as it compactly explains many previously unexplained deviations from Newton's predictions" (24-27) | empiricallyAnchored | `mercury_perihelion_residual` [T ClassicalAndPTATest.lean:176], `mercuryGRPrecession_matches_measured` [T :421], `mercury_residual_ratio_bracket` [C:validation_01]; one-sided "at least 15 bits per datum at instrument resolution"; "compactly" (model cost) unpriced; GR itself misses Hulse-Taylor by 17/16 sigma [T PrecisionGRTest.lean:407,436] |
| 4 | storageArithmeticCloses | S2.1 | "there is still enough capacity to encode the lifelong sensory input stream with a rate of roughly 10^5 bits/s" (85-88) | provenInHouse | `storage_arithmetic_is_an_equality` [C:design_02] (an exact equality, so 10^5 was obtained by division); `schNeurons_below_azevedo_interval` [C:validation_02]; `brain_neuron_count` [T CognitiveArchitectureTest.lean:543]. Remark, not verdict: "comparable to the demands of a movie" vs `tv_lower_edge_exceeds_budget` [C:design_02, literals unverified] |
| 5 | rewardIsBitsSaved | S2.3 | "generate an intrinsic reward signal ... in proportion to the compression progress, that is, the number of saved bits" (106-108, 60-61) | provenInHouse | `cumulative_progress_eq_prequential_sub_hindsight` [C:instrument_00] |
| 6 | rewardInsideItsHistory | S2.1 + S3.4 | "store the entire raw history of actions and sensory observations including reward signals" (77-78); "Appendices of previous papers describe details of discrete time implementations" (174-176) | correctedInHouse | `sync_reward_no_solution`, `sync_reward_two_solutions`, `sync_reward_unique_of_const`, `delayed_reward_exists_unique` [C:design_02] |
| 7 | maximizeLearningCurveSteepness | S2.4 | "it will try to maximize the steepness of the compressor's learning curve" (72-74) | outOfScope* | no policy / RL object in tree; pointer `loss_minimization_is_not_agency` [T CompressionIntelligence.lean:496]. Upgrades to correctedInHouse if the accounting lens lands "for fixed endpoints the undiscounted total is monotone in prequential cost" (seed s1) [U] |
| 8 | pastExplanationHelpsFuture | S2.1 | "a better explanation of the past can only help to better predict the future ... ignoring the possibility that curiosity may actually be harmful" (121-126) | permanentGap | `realistic_worlds_reward_curiosity_open` (shape + CANDOR test [C:design_04]); `curiosity_can_kill_the_cat` [C:design_04]; `isMaxOn_iff_of_alignedOn` [T Goodhart.lean:177] |
| 9 | symbolsAreByproducts | S3.1 | "efficient compression can still be achieved by assigning short codes to events that are predictable with high probability" (138-141) | scopeBoundary | code-length half: `crossEntropy_coding_theorem` [T SourceCoding.lean:331], `appraisal_antitone` [T AppraisalSurprisal.lean:95]; "will automatically create ... symbols" half: pointer `language_as_compression_tool_uncompared` [T LanguageOfThought.lean:626] |
| 10 | selfCodeProfits | S3.2 | "it will profit from creating some sort of internal 'symbol' or code ... representing itself" (152-154) | scopeBoundary | `selfCodeProfits_iff`, `historywiseProfit_independent_of_closure`, `hum_profits_not_rich`, `stub_not_selfCodeProfits` [C:design_01]; `isAware_not_determined_by_expressive_data` [T AlphabetRelativity.lean:391]; pointer `a1_selfmodel_regress_unpriced_open` [T GaiaSimulation.lean:820] |
| 11 | selfCodeCalledConscious | S3.2 | "the agent could be called 'self-aware' or 'conscious.'" (155-158) | definitionalReading | `selfCodeProfits_marker_silent` [C:design_01]; `consciousness_underdetermined` [T Markers.lean:174]; `isAwareRich_underdetermines` [T Rich.lean:307]; pointer `first_person_voice_tension` [T ChiangTest.lean:435] |
| 12 | beautyProportionalToBits | S3.3 | "being proportional to the number of bits required to encode D" (122-123) | correctedInHouse | `printed_sign_interest_nonneg_iff`, `repaired_sign_interest_nonneg_iff`, `printed_sign_learning_is_negative` [C:design_02] |
| 13 | mostBeautifulIsShortest | S3.3 | "the subjectively most beautiful is the one with the simplest (shortest) description" (138-141) | definitionalReading | `mdl_minimizer_exists` [T ParetoMDL.lean:211]; `readingCost` [T ExpositionChannel.lean:192]; "comparable" presupposes a crisp class: pointer `vagueness_ontological_gap` [T HonestGaps.lean:238] |
| 14 | interestingnessIsDerivative | S3.4 | eq. (1), "the first derivative of subjective beauty" (166-169) | definitionalReading | the summand of row 5. Textual: "=" in SICE, "~" in arXiv v2 and in 2010 (lit, fetched). Fixed-data telescoping is Mittal-Gupta Theorem 1 (cite) |
| 15 | beautifulNotNecessarilyInteresting | S3.4 | "What's beautiful is not necessarily interesting." (152) | provenInHouse* | `no_expected_progress_once_known` [C:mdl_economy_hooks] (exact model: maximal beauty, progress ≤ 0); full sign-table witnesses (seed s9) [U] |
| 16 | darkRoomIsBoring | S3.5 | "always stays in the dark will experience an extremely compressible, soon totally predictable history" (195-198) | provenInHouse | `H_dirac` [T ShannonEntropy.lean:244], `mutualInfo_le_H_left` [T JointDistribution.lean:304], `expected_bayesSurprise_eq_mutualInfo` [C:shannon_01] |
| 17 | whiteNoiseIsBoring | S3.5 | "white noise ... the data is boring as it does not allow for further compression progress" (198-204) | scopeBoundary* | inside: `expected_bayesSurprise_prod` [C:shannon_01], `mutualInfo_prod` [T JointDistribution.lean:360]; outside: one-part in-sample memorizer earns about n bits from n noise bits (seed s2) [U]. Empirical colour: Itti-Baldi 2009 Table 1 (literals unverified) |
| 18 | shannonSurpriseRejected | S3.5 | "Therefore we reject the traditional notion of surprise." (204-205) | provenInHouse | `noise_surprising_but_not_interesting` [C:cognition_01] — a separation of two functionals; the no-update half is stipulated. In-tree docstring it disputes: AppraisalSurprisal.lean:93-94 |
| 19 | boredByApparentlyIncompressible | S3.6 | "bored by things that are currently incompressible but will apparently remain so, given the experience so far" (176-178) | scopeBoundary | `no_finite_test_certifies_aperiodicity` [T SuperTuring.lean:326] (ℝ-valued streams; generic-alphabet restatement [U]); `remaining_progress_undecidable` [C:computability_01] |
| 20 | discoveryIsLargeBreakthrough | S3.7 | "An unusually large compression breakthrough deserves the name discovery." (182-183) | selfMeasured | `headline_large_moves_all_negative`, `axiom_base_census` [C:design_03]; `goldilocks_width` [T StarvationBound.lean:297] as a toy discovery size |
| 21 | observerIsAParameter | S3.8 | "any objective theory of what is good art must take the subjective observer as a parameter" (219-221) | provenInHouse* | two-observer order reversal (seed s8) [U]; in-tree material `klDivD_asymm_witness` [T CrossEntropyKL.lean:486], `robot_wasted_bits` [T SourceCoding.lean:423]; self-applied twin `two_observers_disagree_911_913`, `two_pin_sign_split` [C:design_03]; "good": pointer `is_implies_ought_gap` [T HonestGaps.lean:144] |
| 22 | musicNeitherFamiliarNorWeird | S3.9 | "Not the one he just heard ten times in a row ... But also not the new weird one" (229-233) | empiricallyAnchored | Kidd, Piantadosi, Aslin 2012 Table 1 Cox coefficients (lit/empirical; infants and surprisal, so it supports the classical inverted U as much as compression progress). Literals unverified by me |
| 23 | wholeShorterThanParts | S3.11-13 | "the observer's subjective description of the result is shorter than the sum of the lengths of the descriptions of the parts, due to some previously unnoticed regularity shared by the parts" (255-259, 275-279) | provenInHouse* | Shannon grade: `crossEntropy_prod_marginals` [T JointDistribution.lean:323] + `mutualInfo_eq_klDivD_prod` [T :244] + `mutualInfo_nonneg` [T :270]; the one-line `joint_saving_eq_mutualInfo` [U]. Algorithmic (K) form not statable in tree (maps/algoinfo) |
| 24 | knownJokeNotFunny | S3.13 | "Once a joke is known, however, it is not funny any more, because additional compression progress is impossible." (279-281) | scopeBoundary* | inside: `no_expected_progress_once_known` [C:mdl_economy_hooks]; finite budget for a monotone ℕ-valued learner (seed s3) [U]; outside: a learner that forgets (Mittal-Gupta: clipped progress "farms forgetting/relearning cycles"). Textual: the sentence is in neither longer version (lit grep) |
| 25 | errorIsNotImprovement | S4.1-4.2 | "one should not focus on the errors of the predictor, but on its improvements" (307-309) | provenInHouse | row 5 read sideways (error total minus progress total = hindsight minus initial code length); `noise_surprising_but_not_interesting` [C:cognition_01] |
| 26 | klRewardIsInformationGain | S4.3 | "the relative entropy between its prior and posterior" (343-348) | provenInHouse | `expected_bayesSurprise_eq_mutualInfo`, `bayesSurprise_nonneg`, `expected_bayesSurprise_le_prior_entropy` [C:shannon_01] — Lindley 1956, formalization only. Historical note: the 1995 reward was a truncated KL between successive ML estimates, not posterior vs prior, and not the tabled variant (lit) |
| 27 | ittiBaldiSupports | S4.3 | "this approach explains certain patterns of human visual attention better than certain previous approaches" (348-351) | empiricallyAnchored | Itti-Baldi 2009 Table 2 as Measurements + `Measurement.disjointFrom_of_upper_lt_lower` [T Consistency.lean:177]; surprise 0.241 ± 0.006 vs saliency 0.205 ± 0.006, ceiling 0.679 ± 0.011 (all unverified by me; ref. 21's printed volume disagrees with the proceedings site, lit/citation_hygiene) |
| 28 | intrinsicSpeedsExternal | S4.5 | "the presence of intrinsic reward or curiosity reward actually can speed up the collection of external reward" (334-337) | selfMeasured | `physproof_generation_gains_absorbed` [T ProofEconomyTest.lean:418], `physproof_definitive_rate_eq_zero` [T :411] reused verbatim: at this project's measured profile no generation gain reaches the external stage |
| 29 | rewardStrongestAtFastestImprovement | S6 | "Is the reward indeed strongest when the predictions are improving most rapidly?" (445-447) | empiricallyAnchored | Ten et al. 2021 AIC advantage (passes Measurement form), Poli et al. 2020 (no SE in main text: prose only) — lit/empirical, unverified by me. In the model the answer is definitional (maps/cognition H8) |
| 30 | rewardVanishesAtPerfection | S6 | "Does the intrinsic reward indeed vanish as the predictions become perfect or do not improve any more?" (447-448) | selfMeasured | `reward_sign_census` [C:self_data_01] (308 zero / 13 positive / 7 negative of 328); pre-registered `SelfRewardSparsityExperiment` (D7). Human evidence contested: Modirshanechi et al. 2025 (only the exact control count 30 of 57 is Measurement-grade) |

Sections of the paper with no claim row: S3.10 (paintings, dance — same as S3.8), S3.14 (unsupervised
learning as compression; the factorial-code clause is `H_prod` [T JointDistribution.lean:341], a remark),
S4.4 (zero-sum betting), S4.6 (others), S5 figures (R3 arithmetic is a remark), S6 neuroscience outlook.

## D5. Permanent sorrys

Recommendation: AT MOST ONE new permanent sorry, and a zero-sorry variant is equally defensible
(CompressionIntelligence Part 2 added none; maps/compiled_idiom trap 2: 18 of 20 existing ones are
degenerately provable by their own CANDOR). The owner decides; both variants keep the lockstep example.

Proposed (variant A):

    structure CuriousWorld where
      Policy : Type
      progress : Policy → ℝ     -- expected intrinsic (compression-progress) reward of a policy
      value : Policy → ℝ        -- expected external reward of a policy

    /-- Gap 1 — the paper's own ignored possibility. PERMANENT honest-gap sorry. -/
    theorem realistic_worlds_reward_curiosity_open :
        ∃ Realistic : CuriousWorld → Prop, (∃ W, Realistic W) ∧
          ∀ W, Realistic W → PhysProof.ProofEconomy.AlignedOn W.progress W.value Set.univ := by sorry
    -- HONEST_OPEN_GAP (compression-progress). Permanent sorry. Do not discharge.

Source: S2.1, "An inherent assumption of this approach is that in realistic worlds a better explanation of
the past can only help to better predict the future, and to accelerate the search for solutions to
externally given tasks, ignoring the possibility that curiosity may actually be harmful and 'kill the cat.'"
(txt 121-126); the long version repeats it: "here we shall not worry about the possibility that curiosity
can be harmful" (lit/src_arxiv_0812.4360v2.txt:770-771).

CANDOR. The literal Prop is provable outright: take `Realistic W := AlignedOn W.progress W.value Set.univ`
and the one-point world with both functions zero (compiled as an `example` in
probes/design_compiled_paper_04_register.lean). The sorry therefore marks no open theorem. What it marks
is a published admission whose whole content is the word "realistic", which no type in the tree
interprets. The opposite possibility is a theorem of two lines (`curiosity_can_kill_the_cat`, same file),
and the exact condition under which maximizing the proxy maximizes the goal is already in tree
(`isMaxOn_iff_of_alignedOn`, Goodhart.lean:177). It is one more arrival at the family of
`HonestGaps.is_implies_ought_gap` (HonestGaps.lean:144): a descriptive quantity that does not fix a value.
Shape-tested at the subsingleton world (holds, vacuously aligned) and at the two-policy world (fails), so it
is neither false nor empty at the corner cases that broke two earlier gap statements
(CompressionIntelligence.lean:415-419, 485-488). DO NOT DISCHARGE.

Variant B (zero new sorrys): classify `pastExplanationHelpsFuture` as openElsewhere with pointer string
"PhysProof.Metatheory.HonestGaps.is_implies_ought_gap" (CommonModelCompiled.lean:474 idiom) and keep
`curiosity_can_kill_the_cat` as the bridge theorem.

Deliberately NOT a permanent sorry:
- S1 "no general way of finding the shortest program": a build-queue theorem (maps/computability gap:
  decoder with a Partrec field, time-bounded K, Berry/halting reduction, 300-600 lines estimated), cited
  until built. A permanent sorry here would misfile unbuilt mathematics as an admission.
- S3.2 consciousness: the paper itself attaches "no particular mystic value"; existing gaps cover it.
- S3.3 "we may identify" beauty with code length: a definition, sorted definitionalReading; its empirical
  side is carried by Measurements, not by a sorry.
- S6's two questions: empirical; carried by Validation records and a pre-registered self-measurement.

Pointers to existing permanent sorrys (no new sorry; cite in exhibit docstrings):
S1 → `optimal_compressor_unrealizable` (CompressionIntelligence.lean:462) · S2.4 →
`loss_minimization_is_not_agency` (:496) · S3.1 → `language_as_compression_tool_uncompared`
(LanguageOfThought.lean:626) and `compression_is_not_understanding` (CompressionIntelligence.lean:426) ·
S3.2 → `first_person_voice_tension` (ChiangTest.lean:435) and `a1_selfmodel_regress_unpriced_open`
(GaiaSimulation.lean:820) · S3.3 "comparable" → `vagueness_ontological_gap` (HonestGaps.lean:238) ·
S3.8 "good art" → `is_implies_ought_gap` (HonestGaps.lean:144).

## D6. File layout (proposal; nothing created)

| file | role | est. lines |
|---|---|---|
| PhysProof/Foundations/InformationTheory/CompressionProgress.lean | the reward calculus: two-index code length, ledger identity and corollaries, Bayesian-surprise layer (condSnd, bayesSurprise from probes/shannon_01), sign convention R1, reward-in-history R2. Owned by the accounting / Shannon lenses; this design consumes it | 300-500 |
| PhysProof/Foundations/Awareness/SelfSymbol.lean | S3.2 bridge: replay / ledger definitions, `selfCodeProfits_iff`, the ladder, the independence pair, marker silence. Imports Awareness.Rich + AlphabetRelativity; Core untouched | 200-260 (probe 01 is 215) |
| PhysProof/Foundations/Metatheory/SchmidhuberCompiled.lean | register-sort file in the PvsNPCompiled layout: ProgressClaim (30), ProgressVerdict (9), classifier, bridge theorems by reuse, `_verdict` rfl exhibits, two audits, the optional permanent sorry, lockstep, guards | 650-850 |
| PhysProof/Validation/CompressionProgressTest.lean | S2 arithmetic and its two cross-checks, Newton-to-GR ledger, Itti-Baldi and Kidd Measurements (only after re-reading the versions of record), self-measured pins, pre-registrations, `compressionProgressAnchoringScope` | 350-500 |
| PhysProof.lean | import lines for the four modules (a leaf's guards read only its own import closure) | 4 |
| Papers/compression-progress/{index.html, README.md, refs.bib} | newer paper shape, inline figures | — |
| dashboard registration (site-registry.js, paper-manifests.js, index.js route, bundle script, glossary), papers-index SKILL.md entry, CLAUDE.md "Fourteen" → "Fifteen" | not opened by me; list per maps/compiled_idiom §6.8 | — |
| .references-db "Schmidhuber 2000" record + AlgorithmicProbability.lean:106-113 header | prerequisite repair (the paper's ref. 57); tracked-file edit, owner's decision; four sibling grafted records in the same block (lit/citation_hygiene) | — |

## D7. Validation file and self-applied measurements

`Validation/CompressionProgressTest.lean`, sections:
1. S2 storage arithmetic as ℚ defs (the paper's numerals are assumptions, not Measurements):
   `storage_arithmetic_is_an_equality`; the in-tree Azevedo record shows 10^10 neurons is below the measured
   interval; at the interval's lower edge the affordable rate is above 7 x 10^5 bits/s (validation_02, compiled).
2. Two cross-checks of "roughly 10^5 bits/s": (i) the paper's own gloss "comparable to the demands of a movie
   with reasonable resolution" against Itti and Baldi 2009 Table 1, television after constant-quality MPEG-4 at
   0.25 ± 0.16 Mbyte/s — lower edge 7.2 x 10^5 bits/s, centre 2 x 10^6 (arithmetic compiled; literals
   unverified); (ii) Zheng and Meister's 10^9 bits/s sensory and 10 bits/s behavioural rates stay in PROSE
   (order-of-magnitude estimates with no uncertainty: no Measurement).
3. Newton-to-GR ledger (Mercury compiled; Hulse-Taylor compiled; PPN gamma uncompiled) — one-sided bit counts.
4. S4.3: Itti-Baldi 2009 Table 2 (three Measurements, disjointness theorem, "35 % of ceiling" as a ratio
   bracket) and Table 1 (TV vs snow: Shannon rate 1:20, surprise 17:1) — only after the version of record is read.
5. S3.5 / S3.9: Kidd 2012 Cox coefficients with standard errors (Measurement form); Gold 2019 and Cheung 2019
   in prose (abstract-level only).
6. S6: Poli 2020 and Ten 2021 percentages in prose; Ten's AIC advantage and Modirshanechi's 30-of-57 count
   are the only Measurement-grade numbers (lit/empirical).
7. Self-measured pins (zero-uncertainty Measurements with commit-pinned source strings, VericodingTest idiom):
   M-a headline reward census: 308 zero / 13 positive / 7 negative of 328 Linux-seat steps, cumulative -169.
   M-b large moves: five steps of magnitude ≥ 8, all negative (-131, -20, -15, -14, -8); largest gain 5.
   M-c two observers over s911-s913: headline 554, 554, 554; axiom base 183, 183, 183, 182.
   M-d two pins: 557/657 at 2a36cb2d5 vs 554/649 at fa82c1040 — count down, fraction up; the live fraction
       has left the published (84 %, 85 %) bracket of `physproof_extractable_fraction_bracket`
       (VericodingTest.lean:1487), which is stated on literals and so did not notice (maps/self_data).
   M-e axiom-base series (17 points, 199 → 182, one +1 step) — ONLY after an official instrument reproduces it.
   M-f external stage: reuse `physproof_generation_gains_absorbed` (ProofEconomyTest.lean:418).
8. Pre-registrations (written 2026-10-04, pinned to HEAD fa82c1040; the last history row is session 913):
   P1 sparsity: of the next 50 Linux-seat rows, between 5 and 50 have a positive `genuine` step.
      Base rate is 13/328 = 4.0 %, so P1 is expected to FAIL; it is the prediction the paper's
      principle 4 makes for an agent whose actions were selected by this reward. Falsifier: fewer than 5.
   P2 blindness recurs: among the next 10 commits that touch `.axiom-closure-census.json`, at least one
      lowers the axiom base while the bracketing history rows show `genuine` unchanged. Falsifier: none does.
   P3 the axiom base does not rise over those 10 commits. Falsifier: any increase.
   P4 the next headline step of magnitude ≥ 8 is negative. Falsifier: a single-row gain of 8 or more.
   Each becomes a `TestablePrediction` instance only when its rows exist; a refuted one is recorded as
   refuted (`sat3_p4_refuted_on_decisions`, SATHardnessTest.lean:753, is the precedent).
9. `compressionProgressAnchoringScope : List String` with the three slots PROVED / MEASURED / NOT CLAIMED
   (bare `anchoringScope` is taken, LanguageOfThoughtTest.lean:494). NOT CLAIMED must say: the headline
   counter is not a code length; the axiom base is a proxy for l(p), not C(p, h); nothing here is evidence
   that the project is or is not "interesting"; no human datum is filed under AWARENESS A4.

What would falsify the H3 reading (seed s16). The reading is: the s911-s913 plateau is an observer
limitation of the headline counter, not an absence of progress. It is refuted if (a) an official
axiom-carrier instrument, run at the same commits, does not reproduce 183, 183, 183, 182; or (b) the
s913 retirement turns out to have moved a `.sorry-db` record after all (then the counter was simply stale:
`axiom_discharged` read 74 on all three rows); or (c) P2 fails. It is NOT supported by census-pure rising —
that series counts every scanned declaration and has a decrease of its own (`census_pure_not_monotone`).

## D8. AWARENESS bridge for S3.2, and the A1-A4 census

Bridge (all compiled, probe 01; Core untouched):
- what S3.2 claims, compiled two ways (uniform / history-wise);
- T1 the uniform reading is exactly A1 plus non-silence; T2 the history-wise reading is independent of A1;
- T3 the ladder A1Rich ⟹ SelfCodeProfits ⟹ A1, strict both ways — the S3.2 criterion is a NEW rung
  between the declared and the rich witness grade (docs/WITNESS-DEPTH.md vocabulary), cheaper than rich:
  a system that hums one symbol forever passes it;
- T4 marker silence for "could be called 'self-aware' or 'conscious'": verdict definitionalReading, citing
  `consciousness_underdetermined` (Markers.lean:174) and `isAwareRich_underdetermines` (Rich.lean:307).
  The paper and AWARENESS agree here: S3.2 attaches "no particular mystic value", paper §4 denies the
  entailment. T4 is a tautology of construction and cannot be cited as "a self-modelling compressor is
  not conscious" (maps/awareness T8).
- prose only, no theorem: principles 1 + 3 put the intrinsic reward — a function of the compressor's own
  trajectory — into the history the compressor must compress. That is a concrete route by which a model
  of the compressor itself becomes useful for compression (S4.2's "model of the predictor's improvements"),
  sharper than S3.2's "the agent itself is involved in all its history". It is also the R2 loop.
  Cross-reference `a1_selfmodel_regress_unpriced_open`; do not discharge it.

Census (CommonModel paper idiom, but NOT added to `conditionArrivals`, which is defined over the CMCB
corpus — maps/cognition trap): does the paper independently arrive at A1-A4?
- A1: once, at S3.2 — bounded by T1/T2 (as expressive data it is not A1; AlphabetRelativity.lean:391).
- A2: zero. Body text (txt 1-461) contains no occurrence of energy, joule, thermo-, heat, watt, Landauer
  (grep, this pass); "temperature" occurs once, for bath sensors; costs are in bits, seconds and
  "elementary operations per second". Same finding as the CMC corpus. The in-house arithmetic exists as
  probes (thermo_01: the Landauer floor for the whole lifelong history at 310 K is more than 16 orders
  below 20 W x 3 x 10^9 s) — a remark for the paper, per the thermo map's own advice not to headline it.
- A3: no explicit arrival. Nearest: principle 1 ("the data is 'holy'") and the long version's "both the old
  and the new compressor have to be tested on the same data" — a losslessness discipline, which is what
  makes "bits saved" mean anything. PhysProof's own -131 and -20 recount steps are what a broken
  losslessness discipline costs when it is repaired. Prose; no theorem (A3 is `∃ d, classify d = genuine`).
- A4: once, at S6 (proposed experiments) and S4.3 (Itti-Baldi).

## D9. Non-claims (for the paper's §"What this does not say")
1. No position that any system is conscious, self-aware, curious or has aesthetic experience; S3.2's naming
   is recorded as a naming.
2. No claim that compression progress is, or is not, the right theory of human beauty, humour or art. The
   human evidence is mixed by the paper's own two S6 questions: the first partly supported, the second
   contested (lit/empirical); the inverted-U results support the classical account equally.
3. Not the first Lean formalization of compression progress: Mittal and Gupta 2026 (arXiv:2606.11417)
   mechanise fixed-data telescoping. Expected Bayesian surprise = mutual information is Lindley 1956.
4. The in-tree K is plain complexity in program-INDEX units over a decoder with no computability field;
   nothing here is a statement about prefix complexity, bits of program length, or the uncomputability of K.
5. The three "repairs" are defects of the printed definitions, not of any implementation; the reward loop
   has an obvious one-step-delay fix that the paper's own asynchronous scheme already has.
6. Mercury: a one-sided count of data bits at instrument resolution; the model cost of general relativity
   is not charged; GR's own 17/16-sigma miss on Hulse-Taylor is kept in view.
7. The S2 numerals are the paper's assumptions; only the arithmetic is checked.
8. Self-measurements: the headline counter is not a code length; the axiom base is an ad hoc recount until
   an instrument owns it; every self-count is a pinned snapshot that goes stale by design.
9. AIXI, the Gödel machine, optimal universal search and the zero-sum betting systems (S2.1, S4.4) are
   cited by the paper and not formalized here.
10. Every `_verdict` theorem and both audits are tautologies of construction.

## D10. Open items this design could not close
- Verdicts marked * in D4 wait on other lenses (rows 7, 15, 17, 21, 23, 24).
- All human-experiment literals are second-hand (lit/empirical, read from tag-stripped XML); nothing may be
  typed into Lean before the versions of record are read. No DOI in this file was fetched by me.
- The 329-row series is a transcription by the self_data map reader; I re-read only the last 8 rows.
- Whether ref. 54 / 60 of the SICE paper (the "Appendices of previous papers") carry eq. (5) in the same
  form as arXiv:0812.4360v2 — not checked; I read the arXiv long version and the 2010 preprint lines only.
- Dashboard files and Papers/ directory conventions: not opened (taken from maps/compiled_idiom).

---

# CANDIDATE SLATE (11; the theorems this design needs that other lenses are least likely to produce)

Final compile status (2026-10-04, prescribed `lake env lean` command, outputs saved as probes/*.out):
design_compiled_paper_01_awareness_bridge exit 0, 0 errors, 0 warnings ·
design_compiled_paper_02_definition_repairs exit 0, 0 errors, 1 unused-variable warning ·
design_compiled_paper_03_self_applied exit 0, 0 errors · design_compiled_paper_04_register exit 0, 0 errors.
Every `#print axioms` line is a subset of [propext, Classical.choice, Quot.sound].

### K1 `selfCodeProfits_iff` (+ ladder) — S3.2 — genuine-theorem — COMPILED (probe 01)
Compiles: "it will profit from creating some sort of internal 'symbol' or code ... representing itself."
Statement: `SelfCodeProfits S ↔ AlphabetizationClosure S ∧ ∃ p : S.P.state, S.f.f p ≠ []`, with
`a1Rich_selfCodeProfits`, `selfCodeProfits_closure`, `hum_profits_not_rich`, `stub_not_selfCodeProfits`,
`thermostat_not_selfCodeProfits`, `rich_selfCodeProfits`.
Self-check: both sides inhabited and refuted by named systems; (→) is one unfolding for the closure half,
the non-silence half is the content; Nat costs with `+ B` and strict `<`, no truncated subtraction;
histories are arbitrary state lists, not orbits. Counterexample search: two strengthening mutants PROVED
FALSE (`mutant_drop_nonsilence_false`, `mutant_rich_grade_false`). Degenerate model: the hum passes.
Novelty: new packaging (in-house definitions, elementary argument). Risk: read as "the" formalization of
S3.2 — it is one of two compiles and says nothing about learned neural codes.

### K2 `historywiseProfit_independent_of_closure` — S3.2 — counter-model — COMPILED (probe 01)
Statement: `(∃ S, AlphabetizationClosure S ∧ ¬ HistorywiseProfit S) ∧ (∃ S, HistorywiseProfit S ∧ ¬ AlphabetizationClosure S)`.
Witnesses: the declared stub; a lookup-table decoder over Nat states. Disclosure: the table system profits
on histories that REVISIT a state; on injective histories its table is as long as the record (hand
reasoning, uncompiled), so the definition quantifies ∀ N ∃ history, not ∀ history.
Novelty: extends the map reader's `finite_replay_does_not_imply_closure` with a cost clause and the
converse direction. Risk: both witnesses are constructions, like execSystem / inertSystem.

### K3 `selfCodeProfits_marker_silent` — S3.2 "could be called 'self-aware' or 'conscious'" — definitional — COMPILED (probe 01)
Tautology of construction (free marker field). Needed as the exhibit behind verdict definitionalReading.

### K4 `sync_reward_no_solution` / `sync_reward_liar_no_solution` / `sync_reward_two_solutions` / `delayed_reward_exists_unique` — S2 principles 1+3, long-version eqs (2),(5) — counter-model + elementary theorem — COMPILED (probe 02)
Statement: nonnegative (even bounded, integer-valued) code-length functions of the newest reward entry exist
for which r = A r − B r has no solution, and others for which it has two; with a one-step delay
(`hF`: F t reads indices ≤ t) the reward sequence exists uniquely. Controls: `delayed_reward_needs_locality`,
`sync_reward_unique_of_const`.
Self-check: witnesses are invented A, B (|r|+1; the liar step function; r²), not derived from a compressor;
conventions g = +, f = −, r_ext = 0 are the paper's own "e.g." choices; for continuous bounded A − B a
solution always exists by the intermediate value theorem (hand reasoning, uncompiled), so the no-solution
witnesses need unboundedness or a jump — integer bit counts jump.
Novelty: plausibly new as a remark on eq. (5) (lit: "Self-reference not analysed by the author"); trivial
mathematics. Risk: the intended reading plainly evaluates h before appending r_int; then this is a
notational slip and must be presented as one.

### K5 `printed_sign_interest_nonneg_iff` — S3.3 + eq. (1) — genuine-theorem (elementary) — COMPILED (probe 02)
Statement: for c > 0, `(∀ t, 0 ≤ c * L (t+1) - c * L t) ↔ Monotone L`; repaired twin with `Antitone L`.
Control `printed_sign_iff_fails_at_zero`. Risk: "proportional" tolerates a negative constant, in which case
2009 is underdetermined rather than wrong; other lenses will likely produce a version (seed s10).

### K6 `two_observers_disagree_911_913` + `two_pin_sign_split` + `axiom_base_census` — S3.8 self-applied — self-measurement — COMPILED (probe 03)
The lists are transcriptions; the axiom-base series is an ad hoc recount (F2). See D7 for the falsifiers.

### K7 `headline_large_moves_all_negative` — S3.7 self-applied — self-measurement — COMPILED (probe 03)
Five steps of magnitude ≥ 8, all negative, sum −188; no gain above 5. Causes of the −15, −14, −8 steps not
checked (maps/self_data); the −131 and −20 are attributed to re-classification in CLAUDE.md.

### K8 `SelfRewardSparsityExperiment` (P1) with P2-P4 — S6 question 2 — self-measurement, pre-registered — instance UNCOMPILED (no rows yet)
Baseline compiled by the self_data map reader (`reward_sign_census`). Band Set.Icc 5 50 over the next 50
Linux-seat rows; expected to fail at the 4.0 % base rate; recorded as refuted if it does.

### K9 `progress_claims_audit` + `adjectives_compile_only_by_definition` — register audit — definitional — COMPILED (probe 04)
30 claims / 9 verdicts; kind split 13 / 17 fixed by a syntactic rule before the verdicts. Tautology of
construction, disclosed.

### K10 `realistic_worlds_reward_curiosity_open` (permanent) + `curiosity_can_kill_the_cat` — S2.1 — permanent-gap — shape, CANDOR test and counter-model COMPILED (probe 04)
See D5. Zero-sorry variant B available.

### K11 `tv_lower_edge_exceeds_budget` — S2 "comparable to the demands of a movie with reasonable resolution" — validation-anchor — arithmetic COMPILED (probe 02) on UNVERIFIED literals
Lower edge of Itti-Baldi 2009 Table 1 (0.25 − 0.16 Mbyte/s) is 7.2 x 10^5 bits/s against the paper's 10^5;
centre 20x. Must not land before the version of record is read; "Mbyte" taken as 10^6 bytes.

DONE
