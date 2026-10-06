# Session 917 — 2026-09-25 to 2026-10-05 (two spectral axioms became theorems; Schmidhuber's essay entered mostly as textbook infrastructure)

## Goal

Session 917 is one session number covering three bodies of work on the Linux seat.
The first is the Linux seat's work committed under the working label `s913`. It
consists of 17 commits from `000be0c94` to `fa82c1040`, dated 2026-09-25 and
2026-09-29. The second is the two-seat merge of 2026-10-05 (`998a1ea5b`,
`b4725b17b`), performed by another Claude session on this machine (its record is signed
"Claude Fable (Linux seat)"; `847b3168f` calls that session physproof-23). The third is the
incorporation of J. Schmidhuber's 2009 essay on compression progress, which the
owner asked for ("how would you incorporate this paper into our project? what new
proofs?") and then authorised without check-ins. The numbering follows the merge
record: "Linux seat working label `s913` … **session 917**"
(`META/s913-mac-merge/MERGE-RECORD.md`, numbering map). Where commit subjects, META
directory names or Lean comments say `s913`, they mean this work, not the Mac seat's
session 913.

**Outcome:** two axioms are now theorems with the same names and statements, and
both are pure kernel:
- `mathlib_debt_spectralMeasure_vanishes_off_spectrum` (`460a785f1`), giving
  supp E ⊆ σ(T);
- `stones_theorem_bijection_nontrivial_axiom` (`b17079352`), the Stone bijection.

Both rest on a new unbounded Borel spectral calculus (`000be0c94`). The Mac seat
proved the same three results separately from the same plan. The merge kept
`main`'s declarations, holds the Mac seat's proofs of group uniqueness and of the Stone
bijection beside them as kernel-checked `example`s, and keeps its support module whole as
a second proof.

The Schmidhuber pass landed seven sorry-free, pure-kernel modules. The skeptics left
one family with real content: least-index Kolmogorov complexity of Mathlib's
`Nat.Partrec.Code` numbering is uncomputable. That is textbook mathematics, new to
this tree and not new to Lean. The remaining six modules are textbook Bayesian and
bookkeeping infrastructure, labelled as such. Exactly one correction of the essay
survives, and it is a sign wording the author repaired himself in 2010. The essay's
third thesis, curiosity as an agent maximising expected future progress, is
formalised nowhere.

Three items landed at the end of the session, in `efe996b27`:
- the claim register `SchmidhuberCompiled.lean`: fifty checkable claims of the essay,
  4 provenInHouse, 1 correctedInHouse, 6 definitionalReading, 16 scopeBoundary,
  1 citedTheorem, 1 permanentGap (a pointer to the existing is-ought gap, no new
  `sorry`), 4 notFormalized and 17 outOfScope, with 0 empiricallyAnchored and
  0 selfMeasured; `schmidhuber_claims_audit` closes by `decide`;
- the fifteenth companion paper, *The Steepness of the Learning Curve, Compiled*, V1.0,
  deployed and read back at `/learning-curve` (status flipped to LIVE in `40b26516c`);
- the Mercury Measurement re-check: Park et al. 2017's 42.9799 ± 0.0009″/century is
  the "Gravitoelectric (Schwarzschild-like)" row of their Table 3, a term computed
  inside JPL's MESSENGER-fitted PPN ephemeris, not a measured anomalous residual. The
  in-tree descriptions were wrong and are repaired; every statement and name stands.

## What we proved / What we advanced

### 1. The Linux seat's `s913` work (2026-09-25 and 2026-09-29)

- **The unbounded Borel spectral calculus** (`000be0c94`, new leaf
  `PhysProof/Analysis/UnboundedOperator/BorelGradeUnbounded.lean`, 1,211 lines at
  landing). `unbOperatorB E f` is ∫ f dE on the genuine domain
  {x | ∫ ‖f‖² dμ_x < ∞}, for every `BorelPVM` and every measurable symbol.
  `unbOperatorB_isSelfAdjoint` gives full self-adjointness for real symbols.
  `spectral_theoremB_operator` gives ∃! E with T = ∫ λ dE, and
  `spectral_correspondenceB` gives Borel PVMs ≃ self-adjoint operators. The operator
  was "born identified": the module proves `pvmUnbOperator = unbOperatorB ∘ toBorelPVM`
  and that `diagOpMax` is the `unbOperatorB` of its diagonal PVM, so the tree has one
  calculus rather than two. No axiom was retired by this commit.
- **supp E ⊆ σ(T)** (`460a785f1`). It retires
  `mathlib_debt_spectralMeasure_vanishes_off_spectrum` to a theorem of the same name
  and statement. The key estimate is a band estimate ‖(T−r)x‖ ≤ δ‖x‖ against the
  resolvent bound ‖x‖ ≤ C‖(T−r)x‖, with δ = 1/(2(C+1)). A countable cover then empties
  any spectrum-free interval. As a consequence `bit_implies_it_unconditional`, the
  reverse It-from-Bit bridge, is pure kernel. The commit also lands identifications
  found by the verify fleet (`META/s913-verify/`), for example `diagGapOperator = unbOperatorB`.
- **Stone's theorem, pure kernel, and σ(T) ∩ ℝ = supp E** (`b17079352`).
  - `StronglyContUnitaryGroup.eq_of_generator_eq` proves that two unitary groups with
    one generator are equal. The session-336 postmortem had called this step
    "essentially Stone's theorem in disguise"; the proof is about a hundred lines,
    using d/dt⟪w,w⟫ = 0 (heartbeat 681).
  - With the Borel-grade group `BorelPVM.stoneGroupB` and
    `BorelPVM.generator_stoneGroupB`, this retires
    `stones_theorem_bijection_nontrivial_axiom`.
  - `BorelPVM.mem_spectrum_unbOperatorB_idℂ_iff` gives the converse support.
    `spectralMeasure_supportsSpectrum` turns the session-85 support predicate into a
    theorem of every spectral measure.
  - The new `yang_mills_it_from_bit_of_hasMassGap` takes the mass gap as its only
    hypothesis. It still inherits the axiom `compact_simple_classification` from the
    setup. This is not progress on the Clay problem.
- **Also in the range:**
  - objectivity-geometry V1.2 (`9639d6d50`), the session-912 next-step item 3;
  - a narrative-synthesis fix so that the briefing reads the commit log since the
    newest journal (`2d9e7c6fb`, the subject of heartbeat 680);
  - the stratification-parser repair (`2d51f2aca`): the s913 ledger comment
    `[Nontrivial H]` had silently moved 42 live Mathlib-debt axioms from level 2 down to
    level 4 (39) or 5 (3), while the total moved by exactly the one retired axiom. The
    count 42 is the fix commit's measurement; the landing-verify lens that found the
    fault reasoned 44 (`META/s913-land-verify/counts/findings.md` F-C2d);
  - prose corrections to the bootstrap paper V0.2 (`75135d1ac`) and the ItFromBitBridge
    module page (`3edb8ba2b`);
  - heartbeats 672 and 673, renumbered 680 and 681 at the merge.

### 2. The two-seat merge (2026-10-05, session physproof-23)

`998a1ea5b` merged the following lines from fork point `93871365e`:
- the Linux line, 17 commits;
- the Mac seat's main line, 19 commits: 7 continuing its session 912 (2026-09-27) and
  12 from its sessions 913–916;
- the never-merged Codex branch, 6 commits.

The owner made three decisions on 2026-10-04: Mac numbers stand; the Codex branch
comes in with its history; the merge is pushed to `origin` and `sourcehut` with no
deploy.

In Lean, `main`'s declarations are canonical. Every declaration that only the other
lines had is kept under its own name. Where both seats proved the same statement, the
Mac proof is kept beside `main`'s as a kernel-checked `example`. Two `rfl` lemmas,
`expOp_eq_stoneOpB` and `unitaryGroup_eq_stoneGroupB`, identify the two seats' Stone
operators. The Mac `BorelSpectralSupport.lean` is kept whole as the second proof of
supp E ⊆ σ(T). The merge record reports:
- 880 declarations in the 14 changed Lean files, with 0 lost on any side;
- 147 axioms, none added;
- 18 headline declarations with standard axioms only.

Heartbeats were renumbered: 672 and 673 became 680 and 681; the Codex branch's 674–677
became 682–685. The record states what was not run: kernel replay, `make integrity`,
the live-site browser tests, deploy and `make end`. Its incident section records that a
verification agent's test run, between 2026-10-05T00:03:50Z and 00:04:03Z, queued eight
test payloads that reached the live feed, six of them visible at `/api/events`; they
were corrected by record and not deleted. `b4725b17b` rebuilt the continuity and
progress reports, and it bounded the `/live` continuity panel after the rebuilt report
squeezed the event feed to 0 px. Later the same day, per `847b3168f`, physproof-23 ran
the kernel replay at `59f70646a`. The untracked receipt `.envcheck-result` reads
"2026-10-05T17:35:25Z … Environment replay: CLEAN (454 modules verified)", i.e. 11:35
MDT.

### 3. Schmidhuber 2009, compression progress (2026-10-04 to 10-05)

The scoping produced 16 candidates. Each was kernel-checked by a prober, attacked by a
mathematical skeptic and by a fidelity skeptic, and then read by a completeness critic
(`META/schmidhuber-scope-2026-10-04/verdicts/critic.md`). The verdicts were 3 sound, 5
sound-but-trivial and 8 mixed. No Lean statement was false; the headline readings are
what failed. The landed modules are below. The counts are lines beginning `theorem` or
`lemma`, measured at HEAD `00d707139` (ShortGapDetector has one more, a `private
theorem`); every module has 0 `sorry` and 0 `axiom`.

| Module | Commit | Thms | What it is |
|---|---|---|---|
| `AlgorithmicInfo/KolmogorovUncomputable.lean` | `58ea7ba6b` | 87 | The one family with real content. `Kc_not_computable`, `no_computable_unbounded_lower_bound`, `no_computable_finder_up_to_additive_bits`, `K_not_computable_of_simulates`. The fuel-bounded approximation is antitone with no computable stopping rule (`permanent_not_re`). Charging log-fuel makes the cost computable again (`KT_computable`). The program is a `Code` index, which is not shown to be additively optimal. |
| `InformationTheory/BayesMixture.lean` | `58ea7ba6b` | 41 | `expected_bayesSurprise_eq_mutualInfo`; `boring_iff_live_hypotheses_agree` (Lindley 1956, Thm 1). Textbook. |
| `InformationTheory/CompressionProgress.lean` | `58ea7ba6b` | 30 | Accounting of the long version's eq. (5) reward. `discount_reverses_for_every_gamma` holds for every γ < 1. The one surviving correction is `printed_sign_interest_nonneg_iff` / `repaired_sign_interest_nonneg_iff`. Bookkeeping, labelled so. |
| `ItFromBit/ShortGapDetector.lean` | `58ea7ba6b` | 28 | The gap verdict depends only on the first two tape bytes (`hasGap_eq_gapFromPrefix2`). A 19-instruction program is correct on unary encodings at every fuel ≥ 19 (`it_from_bit_tiny_fuel`; the bound is exact, `it_from_bit_tiny_fuel_sharp`). No minimality claim, and no change to the public "102-character" text. |
| `InformationTheory/CuriosityRewards.lean` | `b2f27ced6` | 62 | The S2.1 assumption holds in the learner's own prior expectation and fails under a fixed true hypothesis (`saving_negative_under_truth`). The prediction-gain identity is Bellemare et al. 2016, Lemma 1. `known_joke_not_funny` holds for a deterministic punchline and has a noisy control. |
| `InformationTheory/PrequentialProgress.lean` | `b2f27ced6` | 51 | Exact progress from symbol counts (`stepReward_eq_sum_counts`, which answers the essay's S6 outlook item 2 for per-symbol codes). The dark room is treated as three conventions; in whole bits the reward is 0 from step 4 (`dark_integer_bits_zero`). |
| `InformationTheory/BayesLearnerProgress.lean` | `847b3168f` | 40 | A θ-free identity for the summed reward (graded thin). Off-class the reward is unbounded (`alt_total_reward_unbounded`). The in-class *expected* budget is left open, in prose and not as a `sorry`. |

`59f70646a` repaired grafted citation records in the REFERENCES blocks of four older
modules: AlgorithmicProbability, KolmogorovComplexity, MartinLofRandomness and
BornRuleFromBits. The worst case was "Schmidhuber 2000", whose identifiers belonged to
two Nuclear Physics B papers by Christof Schmidhuber. Each replacement was resolved
through Crossref (`lit/citation_hygiene.md`). Heartbeat 686 (`00d707139`) records the
deflation pattern. By its count, five of the eight mixed verdicts leaned on a convention
nobody had chosen on purpose: real-valued versus whole-bit code lengths, a charged
versus uncharged model, and discounted versus undiscounted reward. That count is the
heartbeat's and was not re-derived from the verdict files.

Landed at the end of the session (`efe996b27`, then `40b26516c`):
- **Claim register** `PhysProof/Foundations/Metatheory/SchmidhuberCompiled.lean`
  (82 declarations, pure kernel, guarded). The critic's corrections were applied and
  every row was then re-anchored on what actually landed: a row is provenInHouse,
  correctedInHouse or definitionalReading only if a landed theorem carries it.
  Integers: 4 / 1 / 6 / 16 / 1 / 0 / 0 / 1 / 4 / 17 (provenInHouse, correctedInHouse,
  definitionalReading, scopeBoundary, citedTheorem, empiricallyAnchored, selfMeasured,
  permanentGap, notFormalized, outOfScope). The third thesis, curiosity as an acting
  agent, is a notFormalized row. Implemented, then adversarially reviewed (14 of 15
  defects fixed there; the companion-paper URL set at landing).
- **Paper** *The Steepness of the Learning Curve, Compiled* (V1.0,
  `Papers/learning-curve/`) and its dashboard wiring, after the p-vs-np and
  extractable-fraction landings. Written, then reviewed twice (claims against the kernel;
  sources, prose and rendering); every finding applied. Deployed with `make deploy`
  (exit 0) and read back: `/learning-curve` returns 200, its 19 headings and 5 SVG
  figures match the committed source, and the homepage, glossary, sibling-paper links
  and `/paper-manifests` carry it.
- **Mercury** (`mercury_perihelion_residual` and the three theorems that use it, in
  `PhysProof/Validation/CosmologyGravity/ClassicalAndPTATest.lean`). Two independent
  readers of the publisher's PDF of Park et al., AJ 153:121 (2017), agree: 42.9799 ±
  0.0009″/century is Table 3's "Gravitoelectric (Schwarzschild-like)" row, computed by
  comparing the fitted ephemeris with a near-infinite speed of light; its ± comes from
  β (MESSENGER) and γ (Cassini) only; Park contrasts the method with Clemence's
  subtraction. The in-tree comparison with the 1PN formula therefore checks
  (2 − β + 2γ)/3 ≈ 1 plus conventions, not the existence of the anomaly.
  `mercuryGRPrecession_matches_measured` and every other statement stays true and keeps
  its name (the misnomers are disclosed in the docstrings); the descriptions, the
  `experimentName` string, the `@dashboard` relevance line, the published module page,
  its `.papers-db` record and a misattributed GM⊙ ("DE430") are corrected. At Park's
  fitted parameters the in-tree formula sits about 1.3σ to 2σ from Table 3's row, for a
  reason not identified.

## What worked / what didn't

- **Lock-free probe fleets with a mutation control per unit** worked for both bodies of
  Lean work. Every Stone-port and support-converse unit carried a mutant whose mutated
  statement is kernel-refuted (`META/s913-stone-port/skeptic/`,
  `META/s913-support-converse/skeptic/findings.md`). On the Schmidhuber side,
  every candidate was attacked twice before any implementation started.
- **What deflated the Schmidhuber headlines was mostly conventions, not falsity.** The
  scoping's most exciting sentences included "the curiosity budget is exactly the
  compressibility" and "the dark room pays forever". The first had its Kolmogorov floor
  supplied by a hypothesis. The second held only for real-valued, uncharged code
  lengths; in whole bits the reward is 0 from step 4. Fixing the convention removed the
  excitement, and the honest form of the dark-room result is a table of three
  conventions (PrequentialProgress Part 6).
- **A total that moves by exactly the expected amount is not evidence that nothing else
  moved.** The stratification total dropped by exactly the one retired axiom while 42
  axioms changed level underneath (`2d51f2aca`). The check that caught this compared
  per-level counts.
- **What did not work: verification that outlived its session.** A post-landing verify
  fleet wrote 242 files to `META/s913-stone-verify/` on 2026-09-29 between 11:34:31 and
  11:53 (file times), after the last s913 commit (`fa82c1040`, 11:34:04). The files were
  never committed, and the merge listed the directory only as untracked
  (`META/s913-mac-merge/main-checkout-untracked.txt`). Two of its stale-prose findings
  were corrected by the merge (the Stone entries of `docs/AXIOM-LEDGER.md` and
  `dashboard/src/html/glossary.js`); the record does not say whether the merge read the
  fleet. Findings still live at HEAD include:
  - a phantom live axiom named `has`, which the modesty-drift scanner harvests from a
    string-literal line beginning `axiom has taken` in
    `PhysProof/Util/AxiomCarriers.lean:616`. The fact-checker ran the scanner's own `split_lean` and
    `AXIOM_DECL_RE` on that file in memory, with no report written. They harvest `has`
    from :616, and also `was` from :495, a string literal there since 2026-08-09
    (`1dc051c05`) and so not introduced by s913;
  - stale Stone-axiom narration in `Papers/riemann/index.html`, which names
    `stones_theorem_bijection_nontrivial_axiom` on four lines; the same holds in
    `Papers/yang-mills/index.html` (:899, :1187) and the MathLibDebt module page (:156);
  - the "(Support hypothesis.)" block of the ItFromBitBridge module page (:115);
  - three copies of the same three helper lemmas (two private copies, one public) in
    SpectralMeasure, BorelGradeCalculus and BorelGradeUnbounded.

  Decision `s917-stone-verify-findings` carries these items.

- **A timestamp heuristic read the merge as stale.** The first `make deploy` stopped at
  the Proof Atlas preflight: seven merge-era `.ilean` files were older than their
  sources, because the merge checked the sources out after the oleans were built.
  `lake build --no-build` confirmed all seven up to date by hash, so only their
  timestamps were refreshed, and the second deploy passed. A preflight that compares
  modification times will raise this after every two-seat merge.

## Difficulty calibration

- Borel-grade unbounded calculus, Units 0–3. Session 912 predicted "MEDIUM … ~1,000–1,100
  lines in one leaf plus a 30-line move". Actual: 1,211 lines in the leaf plus 51 in
  `BorelGradeCalculus.lean`, landed in one commit. The 30-line Fatou move was not made,
  because it would have dragged a second Stones-only lemma; the Fatou half was re-proved
  below Stones instead (`000be0c94`).
- The vanishes-off-spectrum support lemma. Predicted "MEDIUM-HARD, 150–300 lines … the
  Lindelöf cover step is the unknown". Actual: it landed with the next commit, which
  changed the leaf by 790 inserted and 36 deleted lines. That figure also contains the
  verify fleet's identifications, so the support lemma's own size cannot be separated
  from it. The
  cover step is the countable `nhdsWithin` subcover.
- Group uniqueness from one generator. The session-336 postmortem expected it to be
  "essentially Stone's theorem in disguise". Actual: about a hundred lines of
  first-year calculus (heartbeat 681).
- Schmidhuber headline readings. The designers expected roughly ten proved-in-house
  rows and nine corrections of the paper (draft register, `design/merged.md` §3).
  Actual, after the critic: 3 proved-in-house and 1 correction (`critic.md` CP12, which
  labels its resulting integers "a proposal, not a finding"). The
  integration cost was the larger part: 8,879 lines of Lean across seven modules
  and two review rounds for the layer-1 modules, for one theorem family of content.

## Literature / Evidence

- J. Schmidhuber, "Simple Algorithmic Theory of Subjective Beauty, Novelty, Surprise,
  Interestingness, Attention, Curiosity, Creativity, Art, Science, Music, Jokes", J. SICE
  48(1):21-32 (2009), doi:10.11499/sicejl.48.21. The record was fetched from J-STAGE
  (`META/schmidhuber-scope-2026-10-04/lit/citation_hygiene.md` §1).
- The author's long version, arXiv:0812.4360 v2, and the 2010 author preprint "Formal
  Theory of Creativity, Fun, and Intrinsic Motivation (1990-2010)" were both fetched
  (`lit/formal_framework.md`). The IEEE version of record of the 2010 paper was not
  fetched, so no page range or DOI is given for it.
- D. V. Lindley, "On a Measure of the Information Provided by an Experiment", Ann. Math.
  Statist. 27(4):986-1005 (1956), doi:10.1214/aoms/1177728069, Theorem 1. The paper was
  fetched as a scan and OCR'd. The last page number was not read on the scan; the page
  range and DOI come from the Crossref metadata record (`lit/prior_art.md` c4 and the
  Crossref list). BayesMixture's
  `boring_iff_live_hypotheses_agree` is this theorem in a finite model.
- M. G. Bellemare et al., "Unifying Count-Based Exploration and Intrinsic Motivation",
  arXiv:1606.01868 v2, Theorem 1 and Lemma 1, fetched (`lit/prior_art.md` c2).
  CuriosityRewards' prediction-gain identity is their Lemma 1.
- A. Mittal and D. Gupta, arXiv:2606.11417 v1 (2026), already mechanise
  compression-progress telescoping in Lean 4 (fetched; only their Appendix B excerpt was
  read, not their sources). No priority is claimed for any accounting identity here.
- Merge: `META/s913-mac-merge/MERGE-RECORD.md` and `resolve/`. s913 evidence:
  `META/s913-verify/`, `META/s913-land-verify/`, `META/s913-stone-port/`,
  `META/s913-support-converse/`, `META/s913-integrate/`. The plan was
  `META/s912-unbounded-scope/PLAN.md`.

## In plain language

Think of a library catalogue in which some shelf cards read "IOU: this book will
arrive". During this session two IOU cards were replaced by the books themselves: Stone's
theorem and the fact that a spectral measure sits only on the spectrum. Another branch
of the library wrote its own copies of the same books from the same order slip. When
the branches merged, one copy went on the shelf and the other was kept beside it as a
check. Then a famous essay was donated, and the cataloguers drew up sixteen candidate
entries from it. Every entry they checked was accurate as written. Most turned out to
be short pamphlets of definitions, one misprint had already been corrected in the author's later edition,
and the chapter the essay is best known for, about curiosity as an agent acting in
order to learn, was not in the box at all.

Analogy confidence: 72/100

Breaks down where: replacing an IOU card adds a book, but a retired axiom keeps its name
and statement, and what changes is that Lean's kernel now checks a proof instead of
trusting the claim. "Pamphlet" undersells statements that are true theorems; the
deflation concerns what they say, not whether they hold.

## What should happen next

The open decisions are filed under `JOURNAL/continuity/` with stable ids:

- `s917-inclass-expected-bayes-budget`. Can the in-class expected lifetime curiosity
  budget, E[Σ reward] ≤ log(1/w θ) + (A − 1), be kernel-checked for a finite full-support
  i.i.d. class? The critic sketched it and checked it numerically only, with an
  estimated 300–500 lines (uncalibrated). A proof settles it, and so does a
  kernel-checked counterexample.
- `s917-curiosity-agent-thesis`. Should the library model an acting agent (a policy, an
  expectation over future observations) so that the essay's third thesis can be
  stated, or should the register keep it as out of scope? The observation that decides:
  is there one in-tree consumer besides this essay?
- `s917-published-citation-pages`. The published
  `Papers/modules/PhysProof_Foundations_AlgorithmicInfo_AlgorithmicProbability.html`
  still prints Levin 1974 with doi:10.1016/S0019-9958(74)80023-9, which is the grafted
  identifier that `59f70646a` removed from the Lean source.
  `KolmogorovComplexity.lean:98` still carries Kolmogorov 1965 at
  doi 10.1016/S0019-9958(65)90225-8, outside the repair. Checked 2026-10-05: doi.org and
  Crossref both return 404 for it, so the identifier does not exist.
- `s917-stone-verify-findings`. The untracked 2026-09-29 verify fleet listed under
  "What didn't" should be read, committed or discarded, and its live findings acted on.
- `session-917-allocation`, the merge's open decision. The Mac seat must not run
  `make session` until this close-out is pushed and pulled there. A follow-up is drafted
  for submission after `make end` pushes.
- `s917-mercury-gr-term-offset`. Park et al. 2017 settled what the figure is, so the
  description needed no decision. Two leftovers are recorded in
  `META/schmidhuber-scope-2026-10-04/closeout/mercury_stage.md`: the unexplained 1.3σ to
  2σ offset at the fitted parameters, and an optional β Measurement
  (`staging/mercury/optional/R12_park2017_ppn_beta.lean`, compiled, not landed), which
  would test what the source actually measures.

### Previous predictions

The list as session 912 closed it is quoted in the 2026-10-05 merge note of
`JOURNAL/session-912.md`:
- Item 1, the calculus: done, `000be0c94`.
- Item 2, the support probe: done, `460a785f1`.
- Item 3, objectivity-geometry non-claim 3: done, `9639d6d50`.

The Mac seat's replacement Stone item was done by this seat in `b17079352`
(2026-09-29). The Mac seat did it in `68b72f3cb` and `3af4a3c40` (2026-10-03/04).

## Session audit

What each level of check establishes, and who ran it:

- **Source inspection, by the drafter.** `git log`/`git show` of every commit named
  above, `MERGE-RECORD.md` in full, `critic.md` in full, and declaration and `sorry`
  counts of the seven modules at HEAD `00d707139`.
- **Fact-check, by a second agent (2026-10-05).** It re-checked every factual sentence
  against `git log`/`git show`, `git ls-tree`, the merge record, the heartbeats, the
  evidence files and the tree at HEAD. It corrected or qualified 18 statements; the list is in
  `META/schmidhuber-scope-2026-10-04/closeout/journal_review.md`.
- **Integrated builds, from commit messages.** Neither the drafter nor the fact-checker
  re-ran any of them.
  - `000be0c94`: 8,759 jobs.
  - `460a785f1` and `b17079352`: 8,759.
  - Merge: 8,760 (`resolve/build-final.tail.txt`).
  - `59f70646a`: 8,764. `b2f27ced6`: 8,766. `847b3168f`: 8,767.
- **Kernel replay.** The replay that `847b3168f` attributes to physproof-23 is CLEAN for
  454 modules, with receipt time 2026-10-05T17:35:25Z. Its receipt is the untracked `.envcheck-result`, which
  fingerprints build artifacts, not a commit. 454 matches 453 `PhysProof/*.lean` files at
  `59f70646a` plus the root. The three layer-2 modules (`b2f27ced6` at 11:38 and
  `847b3168f` at 11:52 MDT) postdate it and are **not** covered by any replay.
  A second full replay, run by the main session with `scripts/envcheck.sh --force` at
  HEAD `40b26516c` (whose Lean content is that of `efe996b27`), reads "CLEAN — all
  declarations accepted by fresh kernel. 458 modules", receipt
  2026-10-06T01:36:16Z (19:36 MDT on 2026-10-05). It covers the three layer-2 modules, the
  claim register and the repaired Mercury module.
- **Static gates, per the commit messages and `staging/gates/`, re-run by the main session
  after each landing including the register (`efe996b27`).** Green or at baseline:
  - architecture-layers, orphan-check, dashboard-yaml-lint, kernel-trust,
    conclusion-defeq, phantom-params: green;
  - degenerate-witness 25, name-claim 16, construction-tautology 85 undisclosed: equal
    to the pre-landing baseline.

  `JOURNAL/activity.log` has no record of a full `make integrity` run in session 917.
  The only integrity runs it records are the session-start pipeline's 21-check step,
  "all checks complete (0 failures)", on 2026-09-25 at 19:43 and on 2026-09-29 at 10:19.
  Both ran before the support and Stone landings.
- **Verified publication.** `make deploy` exited 0 on its second run ("Dashboard verified
  and live"). Read back from the public site on 2026-10-05: `/learning-curve` and
  `/learning-curve/` return 200 (181,663 bytes); the title, mast, og:title, the
  `/p-vs-np` sibling link in both directions, the homepage link, the two glossary
  entries and `/paper-manifests` are present, and the page's 19 headings and 5 SVG
  figures equal those of `Papers/learning-curve/index.html`. Heartbeat 686 was read back
  from `/api/heartbeats` (label 686, session 917, its title). This journal is published by
  `make end`; its read-back is not part of its own text.
- Some details in this journal are quoted from records rather than re-measured. δ =
  1/(2(C+1)) is quoted from the `460a785f1` message and the 42-axiom count from
  `2d51f2aca`. The 880 declarations, the 147 axioms and the 18 headline closures are
  quoted from `MERGE-RECORD.md`. The 242-file count was re-counted from the directory.
  The leaked-event incident is recorded in the merge record; nobody re-inspected the live
  feed.

## Sorry status changes

None. No declaration of the seven Schmidhuber modules was ever a `sorry`, so no
`.sorry-db` record and no public count changes. The s913 retirements changed axioms,
not sorrys. Stratification went 149 → 147, removing exactly the two names above
(`META/s913-land-verify/counts/findings.md` F-C2c/F-C2d, `2d51f2aca`, `MERGE-RECORD.md`
Verification). For the first retirement, the landing-verify count lens measured no
proof-kind bucket change, with headline done at 649 → 649 (F-C2b). The committed
`.proof-kind-summary.json` also reads 649, but it is the Mac line's file of
2026-10-04T23:29Z, which the merge kept; it has not been regenerated on the merged tree.
The claim register, the paper and the Mercury repair added and closed no `sorry`.
