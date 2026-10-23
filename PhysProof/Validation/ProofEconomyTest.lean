/- @dashboard
id: proof_economy_test
label: Proof Economy Validation (First Proof + self-measurement)
phase: 10
difficulty: easy
blocks:
blockedBy: testable_prediction, proof_pipeline, tao_icm_compiled
witness_level: intended
domain: metamathematics
desc: The empirical anchor for "Proof Indigestion, Compiled". Records the First Proof second-batch results (arXiv:2606.18119 — ten problems, four systems, thirty-nine graded submissions, seven problems with at least one passing grade, per-submission costs from $8 to $951, testing 2026-05-28 to 06-01, grading 2026-06-04 to 06-08 by roughly thirty referees) as Measurements, and records PhysProof's OWN stage profile along Tao's pipeline: 682 provenance-verified proofs, 13 published papers, 0 external referee reports, 0 results incorporated into anyone else's definitive theory. Instantiating the saturation theorem at that profile gives the honest verdict — this project's rate of contributing DEFINITIVE mathematics is exactly zero, because its canonicalization capacity is.
relevance: Tao's slide 14 cites First Proof as the one capability data point he is willing to lean on; slides 30 and 47 make claims about AI exposition and about the generation/digestion imbalance. This module puts numbers with sources on all three, and then turns the same instrument on PhysProof. The self-measurement is deliberately unflattering: it is the evidence for the two selfApplied verdicts in TaoICM.lean, and the falsifier is stated so that a single external referee report would move it.
diffRationale: Six Measurement records with DOIs/arXiv ids, a TestablePrediction instance for the weak-capability reading of the batch, and five arithmetic theorems (majority solved, two-order cost spread, monotone stage profile, definitive rate = 0, falsifier). Zero sorrys, zero axioms.
ref: Abouzaid, Srivastava, Ward & Williams, "First Proof Second Batch", arXiv:2606.18119 (2026); Tao, ICM 2026 public lecture (2026-07-24), slides 14, 30, 47; PhysProof .sorry-db, 2026-07-26
url: https://arxiv.org/abs/2606.18119
links:
  - Proof Indigestion, Compiled (paper) | https://physproof.thisness.us/proof-indigestion | paper
  - First Proof Second Batch (arXiv:2606.18119) | https://arxiv.org/abs/2606.18119 | paper
  - First Proof Project | https://1stproof.org/ | node
  - Validation as Proof (methodology paper) | https://physproof.thisness.us/validation-as-proof | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-07-26
-/

/- @experiment
- name: firstProof_passing_problems
  display_name: "First Proof second batch: problems with at least one passing grade (of 10)"
  lean_def: firstProof_passing_problems
  value: 7
  uncertainty: 0
  unit: "problems"
  theory_bound: "(5, 10]"
  theory_bound_name: "firstProof_majority_solved (and the Fin 1 TestablePrediction floor [1, inf))"
  pass: true
  reference: "Abouzaid, Srivastava, Ward & Williams, First Proof Second Batch, arXiv:2606.18119 (2026) §1.3"
  doi: "10.48550/arXiv.2606.18119"
  year: 2026
  lab: "First Proof Foundation (about thirty referees, double blind)"
  witness_level: intended
- name: firstProof_min_cost_usd
  display_name: "First Proof second batch: minimum per-submission compute cost (USD)"
  lean_def: firstProof_min_cost_usd
  value: 8
  uncertainty: 0
  unit: "USD (recorded dimensionless)"
  theory_bound: "(0, 10)"
  theory_bound_name: "slide-14 bracket regression (< 10) and firstProof_cost_spread_two_orders"
  pass: true
  reference: "Abouzaid, Srivastava, Ward & Williams, First Proof Second Batch, arXiv:2606.18119 (2026) Table 4"
  doi: "10.48550/arXiv.2606.18119"
  year: 2026
  lab: "First Proof Foundation"
  witness_level: intended
- name: firstProof_max_cost_usd
  display_name: "First Proof second batch: maximum per-submission compute cost (USD)"
  lean_def: firstProof_max_cost_usd
  value: 951
  uncertainty: 0
  unit: "USD (recorded dimensionless)"
  theory_bound: "[800, 1000)"
  theory_bound_name: "firstProof_cost_spread_two_orders (>= 100 x minimum) and the < 1000 regression"
  pass: true
  reference: "Abouzaid, Srivastava, Ward & Williams, First Proof Second Batch, arXiv:2606.18119 (2026) Table 4"
  doi: "10.48550/arXiv.2606.18119"
  year: 2026
  lab: "First Proof Foundation"
  witness_level: intended
- name: physproof_verified_declarations
  display_name: "PhysProof provenance-verified proofs (.sorry-db stats.done, 2026-07-26)"
  lean_def: physproof_verified_declarations
  value: 682
  uncertainty: 0
  unit: "declarations"
  theory_bound: "(13, inf)"
  theory_bound_name: "physproof_stage_profile_monotone (published 13 < verified)"
  pass: true
  reference: "PhysProof .sorry-db, stats.done, 2026-07-26 (internal instrument)"
  doi: ""
  year: 2026
  lab: "PhysProof (self-measurement)"
  witness_level: intended
- name: physproof_published_papers
  display_name: "PhysProof published papers (dashboard routes, 2026-07-26)"
  lean_def: physproof_published_papers
  value: 13
  uncertainty: 0
  unit: "papers"
  theory_bound: "(0, 682)"
  theory_bound_name: "physproof_stage_profile_monotone (referee reports 0 < published < verified 682)"
  pass: true
  reference: "PhysProof dashboard routes, 2026-07-26"
  doi: ""
  year: 2026
  lab: "PhysProof (self-measurement)"
  witness_level: intended
- name: physproof_external_referee_reports
  display_name: "PhysProof external referee reports (2026-07-26)"
  lean_def: physproof_external_referee_reports
  value: 0
  uncertainty: 0
  unit: "reports"
  theory_bound: "[0, 0]"
  theory_bound_name: "physproof_indigestion_falsifier (holds exactly while this is 0)"
  pass: true
  reference: "PhysProof project record, 2026-07-26"
  doi: ""
  year: 2026
  lab: "PhysProof (self-measurement)"
  witness_level: intended
- name: physproof_canonicalized_results
  display_name: "PhysProof results incorporated into another library (2026-07-26)"
  lean_def: physproof_canonicalized_results
  value: 0
  uncertainty: 0
  unit: "results"
  theory_bound: "[0, 0]"
  theory_bound_name: "physproof_definitive_rate_eq_zero (taoChain capacity = 0 at this profile)"
  pass: true
  reference: "PhysProof project record + docs/UPSTREAM-STRATEGY.md, 2026-07-26"
  doi: ""
  year: 2026
  lab: "PhysProof (self-measurement)"
  witness_level: intended
-/

/- NARRATIVE
Two measurements, one instrument.

THE FIRST PROOF SECOND BATCH is the only capability data point Tao's lecture
leans on, and he describes it accurately: ten novel research-level problems,
tested under controlled conditions against four AI systems, refereed for
correctness and exposition, seven of the ten receiving at least one passing
grade, compute costs "from 10 to 1000 USD per problem". The report's own tables
give the exact figures recorded here: per-submission costs ranged from $8
(System C on Problems 9 and 10) to $951 (System A on Problem 4), a spread of
more than two orders of magnitude for the same benchmark; per-system totals for
all ten problems ranged from $117 to $4,799; wall clock from 5.8 to 23.1 hours.
Thirty-nine submissions were graded, each by two or three of roughly thirty
expert referees, in a double-blind journal-review model. One problem (metric
geometry) saw no substantial progress from any system.

The report also supplies the empirical anchor for the exposition claim, and it
is worth quoting because it is the same failure mode `ExpositionChannel.lean`
proves is worse than silence: "AI solutions tended to handle routine parts of an
argument in meticulous detail while glossing over the most difficult steps,
sometimes asserting that a key claim follows from 'standard arguments' without
justification, or citing papers that do not actually contain the claimed
results." And on attribution: several solutions reused a prior paper's phrasing,
terminology and labels without citing it — "if a human had submitted such a
solution it would have been flagged for plagiarism."

THE SELF-MEASUREMENT turns the same instrument on this repository, and it is
meant to be uncomfortable. PhysProof has 682 provenance-verified proofs, every
one replayed by the Lean kernel; thirteen published papers; and, as of
2026-07-26, zero external referee reports and zero results incorporated into any
other library's definitive theory. Plugging that profile into
`taoChain_le_canonicalization` gives `physproof_definitive_rate_eq_zero`: this
project's rate of producing *definitive* mathematics, in Tao's sense, is exactly
zero — not small, zero — because the last stage of its chain is empty.

Two honest qualifications. First, the zero at canonicalization is partly BY
DESIGN: the Yang-Mills construction charter (session 397) deliberately builds
in-house rather than through anyone's PR queue, so "nothing upstreamed" is a
policy outcome, not a failure of effort. That does not change the arithmetic —
the definitive-output rate is still zero — but it changes what the number means.
Second, the count of 682 is the project's own provenance-verified figure from
`.sorry-db`, produced by the project's own scanner; it is an internal
measurement, which is exactly the category slide 38 says cannot substitute for
external acceptance. Recording it here does not launder it.

FALSIFIER, stated in the `Validation/` idiom: `physproof_indigestion_falsifier`
holds as long as the external-digestion and canonicalization counts are zero. One
external referee report on the corpus, or one PhysProof result incorporated
elsewhere, breaks it — and should. The prediction is cheap to refute and has not
been refuted, which is the honest state of affairs and not a boast.
-/

/- PLAIN
This file writes down two report cards with their sources attached. The first is somebody else's: a panel of mathematicians gave ten genuinely new research problems to four AI systems under controlled conditions, had about thirty experts grade the answers, and found that **seven of the ten** got at least one answer good enough to publish with minor fixes — at prices per answer ranging from eight dollars to nine hundred and fifty-one. The second report card is this project's own, and it is worse: 682 proofs that a machine has checked line by line, thirteen papers put on the internet, and **zero** outside experts who have read and vouched for any of it. Feed those numbers into the factory-line arithmetic from earlier in the library and you get a blunt answer: the rate at which this project turns out *settled, textbook* mathematics is zero, because the last machine on the line has never been switched on. The file also says exactly what would prove that wrong — one outside referee report.
confidence: 93
breaks: the "report card" framing implies both numbers were measured the same way, but the First Proof figures come from an independent refereed study while the 682 comes from this project's own scanner — an internal count, which is precisely the kind of self-report the paper argues cannot substitute for outside review.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="6" y="8" width="30" height="40" rx="2" stroke="var(--text2)"/>
  <rect x="44" y="8" width="30" height="40" rx="2" stroke="var(--text2)"/>
  <line x1="11" y1="18" x2="31" y2="18" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="11" y1="26" x2="27" y2="26" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="11" y1="34" x2="24" y2="34" stroke="var(--amber)" stroke-width="2.4"/>
  <line x1="11" y1="42" x2="18" y2="42" stroke="var(--amber)" stroke-width="2.4"/>
  <line x1="49" y1="18" x2="69" y2="18" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="49" y1="26" x2="69" y2="26" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="49" y1="34" x2="53" y2="34" stroke="var(--amber)" stroke-width="2.4"/>
  <circle cx="50" cy="42" r="2.6" stroke="var(--red)"/>
  <text x="8" y="58" font-size="7.5" fill="var(--text3)" stroke="none">First Proof</text>
  <text x="46" y="58" font-size="7.5" fill="var(--text3)" stroke="none">PhysProof</text>
  <line x1="6" y1="66" x2="74" y2="66" stroke="var(--text3)" stroke-dasharray="2 3"/>
  <text x="24" y="76" font-size="8" fill="var(--red)" stroke="none">rate = 0</text>
</svg>
-/

/- REFERENCES
PAPER: Abouzaid, Srivastava, Ward & Williams, "First Proof Second Batch", arXiv:2606.18119 (2026)
  url: https://arxiv.org/abs/2606.18119
  "Every First Proof number in this file. Section 1.3: seven of ten problems drew at least one passing grade, two more drew a major-revisions rating, one (metric geometry) saw no substantial progress; 39 submissions graded, two to three referees each from a pool of roughly thirty. Table 1: batch-1 vs batch-2 methodology. Table 4: per-submission costs $8 (System C, P9/P10) to $951 (System A, P4), per-system totals $117-$4799, wall clock 5.8-23.1 h. Section 4: the four systems (IMProofBench ProofCouncil, UCLA Moonshot, ChatGPT 5.5 Pro, Princeton Momus)."

PAPER: First Proof Project
  url: https://1stproof.org/
  "The project Tao cites on slide 14 as 'an independent assessment of the state of frontier AI models and harnesses'. Run by the First Proof Foundation; unrestricted donations from Anthropic and OpenAI are disclosed in the report's section 2.4."

PAPER: Tao, "Mathematics in the age of AI", ICM 2026 public lecture (2026-07-24)
  url: https://teorth.github.io/tao-web/slides/age-of-ai-icm-2026.pdf
  "Slide 14 summarizes this batch; slide 47 is the recommendation that this file's self-measurement scores the project against ('decrease the emphasis on proof generation ... increase the emphasis on proof digestion')."

PAPER: Popper, The Logic of Scientific Discovery (1959)
  "The falsifier convention this file follows, via PhysProof/Validation/TestablePrediction.lean. `physproof_indigestion_falsifier` is refuted by one external referee report on the corpus."
-/

import PhysProof.Validation.TestablePrediction
import PhysProof.Foundations.ProofEconomy.Pipeline
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

/-!
# PhysProof.Validation.ProofEconomyTest

Empirical anchor for *Proof Indigestion, Compiled*
(`Papers/proof-indigestion/`): the First Proof second-batch results, and
PhysProof's own stage profile along Tao's pipeline.

All counts are dimensionless. Dollar amounts are recorded as dimensionless
too — currency is not one of the seven SI slots in `Units.lean`, and inventing
a dimension for it would be worse than saying so.
-/

namespace PhysProof

/-! ## The First Proof second batch (arXiv:2606.18119) -/

/-- **Problems receiving at least one passing grade, First Proof second batch.**
    Seven of ten problems drew at least one submission rated *essentially
    flawless* or *requiring only minor revisions* across the four systems
    tested. Two further problems drew at least one *major revisions* rating;
    one (Problem 4, metric geometry) saw no substantial progress from any
    system.

    Testing 2026-05-28 to 2026-06-01; grading 2026-06-04 to 2026-06-08, double
    blind, two to three referees per submission from a pool of roughly thirty
    experts. Thirty-nine submissions were graded (System A produced no solution
    to Problem 6 for technical reasons).

    Exact count, so the uncertainty is zero. -/
def firstProof_passing_problems : Measurement where
  experimentName := "First Proof second batch: problems with ≥1 passing grade"
  source := "Abouzaid, Srivastava, Ward & Williams, First Proof Second Batch (2026), §1.3"
  doi := "10.48550/arXiv.2606.18119"
  year := 2026
  value := 7
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Cheapest submission, First Proof second batch: $8.** System C (OpenAI
    ChatGPT 5.5 Pro) on Problems 9 and 10, vendor-billed. Table 4. -/
def firstProof_min_cost_usd : Measurement where
  experimentName := "First Proof second batch: minimum per-submission compute cost"
  source := "Abouzaid, Srivastava, Ward & Williams, First Proof Second Batch (2026), Table 4"
  doi := "10.48550/arXiv.2606.18119"
  year := 2026
  value := 8
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Dearest submission, First Proof second batch: $951.** System A
    (IMProofBench ProofCouncil) on Problem 4 — the metric-geometry problem no
    system solved. Table 4. -/
def firstProof_max_cost_usd : Measurement where
  experimentName := "First Proof second batch: maximum per-submission compute cost"
  source := "Abouzaid, Srivastava, Ward & Williams, First Proof Second Batch (2026), Table 4"
  doi := "10.48550/arXiv.2606.18119"
  year := 2026
  value := 951
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **A clear majority of the batch drew a publication-quality solution.**
    Seven of ten is more than half — the sense in which Tao's slide 14 is a
    data point *for* rather than against the weak forms of the AI Capability
    Conjecture. -/
theorem firstProof_majority_solved :
    (5 : ℝ) < (firstProof_passing_problems.value : ℝ) ∧
    (firstProof_passing_problems.value : ℝ) ≤ 10 := by
  constructor <;> norm_num [firstProof_passing_problems]

/-- **The cost spread exceeds two orders of magnitude on the same benchmark.**
    `951 ≥ 100 × 8`. Tao's "10 to 1000 USD per problem" is a rounding of this;
    the sharper reading is that per-problem cost is not yet a stable quantity,
    which is a caution about any capability claim priced in dollars. -/
theorem firstProof_cost_spread_two_orders :
    100 * (firstProof_min_cost_usd.value : ℝ) ≤ (firstProof_max_cost_usd.value : ℝ) := by
  norm_num [firstProof_min_cost_usd, firstProof_max_cost_usd]

/-- The weak reading of the batch as a testable prediction: *some* AI system
    solves *at least one* research-level problem at publication quality under
    controlled conditions. The theoretical bound is `[1, ∞)`; the measurement
    is `7 ± 0`, so the prediction is consistent — and would have been refuted
    by a batch score of zero.

    Honest scope: consistency here refutes only the strongest denial. It does
    not establish any particular form of the AI Capability Conjecture; the
    conjectures are not even totally ordered
    (`TaoICM.capability_order_not_total`). -/
noncomputable instance : TestablePrediction (Fin 1) where
  theoreticalBound := Set.Ici 1
  measurement := firstProof_passing_problems

/-! ## PhysProof's own stage profile along Tao's pipeline

Measured 2026-07-26. The generation and verification figures come from the
project's own `.sorry-db` scanner — an internal instrument, which is exactly
the category slide 38 says cannot substitute for external acceptance. -/

/-- **Generation and verification: 682.** Provenance-verified proofs in
    `.sorry-db` as of 2026-07-26 (`stats.done`, with 683 `present` in the
    provenance census). Every one is replayed by the Lean kernel on each build,
    so for this project generation and verification capacity coincide. -/
def physproof_verified_declarations : Measurement where
  experimentName := "PhysProof provenance-verified proofs"
  source := "PhysProof .sorry-db, stats.done, 2026-07-26"
  doi := ""
  year := 2026
  value := 682
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Publication: 13.** Papers served at physproof.thisness.us as of
    2026-07-26 (routed paper paths in `dashboard/src/index.js`; four further
    routes are essays and one is the glossary). -/
def physproof_published_papers : Measurement where
  experimentName := "PhysProof published papers"
  source := "PhysProof dashboard routes, 2026-07-26"
  doi := ""
  year := 2026
  value := 13
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **External digestion: 0.** Referee reports on the PhysProof corpus written
    by an expert outside the project, as of 2026-07-26. The project's
    docstrings, Plain-Language Glosses and node-inspect narratives are
    author-side artifacts and are not counted here — that distinction is the
    whole content of the measurement. -/
def physproof_external_referee_reports : Measurement where
  experimentName := "PhysProof external referee reports"
  source := "PhysProof project record, 2026-07-26"
  doi := ""
  year := 2026
  value := 0
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Canonicalization: 0.** PhysProof results incorporated into another
    library's definitive theory (Mathlib or otherwise) as of 2026-07-26.

    Partly by design: the Yang-Mills construction charter (session 397,
    `docs/YANG-MILLS-CONSTRUCTION.md`) commits the project to building in-house
    rather than depending on anyone's PR queue, and `docs/UPSTREAM-STRATEGY.md`
    records upstream PRs as "nice-to-have accelerants, not load-bearing
    dependencies". Policy, not neglect — but the arithmetic below is unaffected
    by which it is. -/
def physproof_canonicalized_results : Measurement where
  experimentName := "PhysProof results incorporated into another library"
  source := "PhysProof project record + docs/UPSTREAM-STRATEGY.md, 2026-07-26"
  doi := ""
  year := 2026
  value := 0
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **The stage profile decreases monotonically along Tao's chain**, with two
    strict drops: 682 verified, 13 published, 0 externally digested, 0
    canonicalized.

    This is the measured shape of slide 47's warning, on one live system. -/
theorem physproof_stage_profile_monotone :
    (physproof_canonicalized_results.value : ℝ) ≤ (physproof_external_referee_reports.value : ℝ) ∧
    (physproof_external_referee_reports.value : ℝ) < (physproof_published_papers.value : ℝ) ∧
    (physproof_published_papers.value : ℝ) < (physproof_verified_declarations.value : ℝ) := by
  refine ⟨?_, ?_, ?_⟩ <;>
    norm_num [physproof_canonicalized_results, physproof_external_referee_reports,
      physproof_published_papers, physproof_verified_declarations]

/-- **The verdict, by the project's own saturation theorem.** Instantiating
    `taoChain` at the measured profile — generation 682, verification 682,
    exposition 682, publication 13, canonicalization 0 — the end-to-end capacity
    is exactly zero.

    PhysProof's rate of contributing *definitive* mathematics in Tao's sense is
    not small. It is zero, and it will stay zero until the last stage is
    non-empty, no matter what happens upstream. That is the impedance mismatch
    measured on the system writing about it. -/
theorem physproof_definitive_rate_eq_zero :
    (ProofEconomy.taoChain 682 682 682 13 0).capacity = 0 := by
  norm_num [ProofEconomy.taoChain_capacity]

/-- **And no upstream improvement changes it.** However large the generation
    capacity grows, the end-to-end capacity stays at zero while the last stage
    is empty — `Net.saturation` applied to the measured profile. -/
theorem physproof_generation_gains_absorbed :
    ∀ gen' : ℝ, (ProofEconomy.taoChain gen' 682 682 13 0).capacity ≤ 0 := by
  intro gen'
  exact ProofEconomy.taoChain_le_canonicalization gen' 682 682 13 0

/-- **The falsifier.** The self-applied verdict of
    `TaoICM.digestionIsUnderweightedVsGeneration_exhibit` holds exactly while
    both digestion counts are zero. One external referee report on the corpus,
    or one PhysProof result incorporated into another library, refutes it — and
    would be the best possible news for this paper's thesis to receive. -/
theorem physproof_indigestion_falsifier :
    (physproof_external_referee_reports.value : ℝ) = 0 ∧
    (physproof_canonicalized_results.value : ℝ) = 0 := by
  constructor <;>
    norm_num [physproof_external_referee_reports, physproof_canonicalized_results]

/-- **Derived Tao-chain pipeline saturation on the measured PhysProof profile.**
    Connects the monotonic stage-profile decay (`physproof_stage_profile_monotone`),
    the zero end-to-end capacity of `ProofEconomy.taoChain` at the measured
    profile (`physproof_definitive_rate_eq_zero`), and the absorption of arbitrary
    upstream generation gains (`physproof_generation_gains_absorbed`). -/
theorem proof_econ_pipeline_saturation_matches_derived :
    ((physproof_canonicalized_results.value : ℝ) ≤ (physproof_external_referee_reports.value : ℝ) ∧
     (physproof_external_referee_reports.value : ℝ) < (physproof_published_papers.value : ℝ) ∧
     (physproof_published_papers.value : ℝ) < (physproof_verified_declarations.value : ℝ)) ∧
    (ProofEconomy.taoChain 682 682 682 13 0).capacity = 0 ∧
    (∀ gen' : ℝ, (ProofEconomy.taoChain gen' 682 682 13 0).capacity ≤ 0) :=
  ⟨physproof_stage_profile_monotone,
   physproof_definitive_rate_eq_zero,
   physproof_generation_gains_absorbed⟩

/-- **Derived First Proof second-batch solve majority, cost spread, and consistency.**
    Connects the 7-of-10 majority solve certificate (`firstProof_majority_solved`),
    the two-order-of-magnitude per-submission cost ratio (`firstProof_cost_spread_two_orders`),
    and the testable-prediction consistency certificate on `Fin 1`. -/
theorem proof_econ_first_proof_batch_matches_derived :
    ((5 : ℝ) < (firstProof_passing_problems.value : ℝ) ∧
     (firstProof_passing_problems.value : ℝ) ≤ 10) ∧
    100 * (firstProof_min_cost_usd.value : ℝ) ≤ (firstProof_max_cost_usd.value : ℝ) ∧
    TestablePrediction.isConsistent (alpha := Fin 1) := by
  refine ⟨firstProof_majority_solved, firstProof_cost_spread_two_orders, ?_⟩
  change firstProof_passing_problems.consistentWith (Set.Ici 1)
  intro x hx
  simp only [Measurement.interval, firstProof_passing_problems, Set.mem_Icc, Set.mem_Ici] at hx ⊢
  norm_num at hx
  linarith

/-- Tao's full slide-43 network (`taoNet`, including the dotted digestion bypass
    of capacity `dig`) instantiated at PhysProof's measured stage profile. -/
noncomputable def proof_econ_w5_measured_taoNet (dig : ℝ) : ProofEconomy.Net :=
  ProofEconomy.taoNet
    (physproof_verified_declarations.value : ℝ)
    (physproof_verified_declarations.value : ℝ)
    (physproof_verified_declarations.value : ℝ)
    (physproof_published_papers.value : ℝ)
    (physproof_canonicalized_results.value : ℝ)
    dig

/-- **Derived min-cut chain characterization, digestion-bypass capacity, and stage bounds.**
    Connects the chain min-cut theorem (`ProofEconomy.Net.chain_capacity_isLeast`),
    the exact digestion-bypass capacity `(proof_econ_w5_measured_taoNet dig).capacity = min 682 dig`
    for `0 ≤ dig` when canonicalization is zero (`physproof_canonicalized_results.value = 0`),
    and the interval consistency of `physproof_external_referee_reports`,
    `physproof_canonicalized_results`, and `physproof_published_papers`. -/
theorem proof_econ_w5_digestion_bypass_and_min_cut_matches_derived :
    IsLeast
      {c : ℝ | c ∈ (ProofEconomy.taoChain 682 682 682 13 0).stageCaps}
      (ProofEconomy.taoChain 682 682 682 13 0).capacity ∧
    (∀ dig : ℝ, 0 ≤ dig → dig ≤ 682 →
      (proof_econ_w5_measured_taoNet dig).capacity = dig) ∧
    physproof_external_referee_reports.consistentWith (Set.Icc (0 : ℝ) 0) ∧
    physproof_canonicalized_results.consistentWith (Set.Icc (0 : ℝ) 0) ∧
    physproof_published_papers.consistentWith (Set.Icc (1 : ℝ) 681) := by
  refine ⟨ProofEconomy.Net.chain_capacity_isLeast (ProofEconomy.taoChain_isChain 682 682 682 13 0),
          ?_, ?_, ?_, ?_⟩
  · intro dig h0 hle
    simp only [proof_econ_w5_measured_taoNet, ProofEconomy.taoNet_capacity,
      physproof_verified_declarations, physproof_published_papers,
      physproof_canonicalized_results]
    norm_num
    exact hle
  · exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [physproof_external_referee_reports])
      (by norm_num [physproof_external_referee_reports])
  · exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [physproof_canonicalized_results])
      (by norm_num [physproof_canonicalized_results])
  · exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [physproof_published_papers])
      (by norm_num [physproof_published_papers])

/-- **Derived discrete backlog growth on PhysProof's stage profile and First Proof cost bounds.**
    Connects the discrete backlog recurrence theorems (`ProofEconomy.backlog_eq_zero_of_le`,
    `ProofEconomy.backlog_ge_linear`) to PhysProof's measured stage profile —
    zero verification backlog (`backlog 682 682 k = 0`), linear publication
    backlog (`669 · k ≤ backlog 682 13 k`), and linear referee-digestion backlog
    (`13 · k ≤ backlog 13 0 k`) — alongside interval consistency for
    `firstProof_passing_problems`, `firstProof_min_cost_usd`, and `firstProof_max_cost_usd`. -/
theorem proof_econ_w5_backlog_indigestion_and_cost_matches_derived :
    (∀ k : ℕ,
      ProofEconomy.backlog
        (physproof_verified_declarations.value : ℝ)
        (physproof_verified_declarations.value : ℝ) k = 0) ∧
    (∀ k : ℕ,
      (k : ℝ) * 669 ≤
        ProofEconomy.backlog
          (physproof_verified_declarations.value : ℝ)
          (physproof_published_papers.value : ℝ) k) ∧
    (∀ k : ℕ,
      (k : ℝ) * 13 ≤
        ProofEconomy.backlog
          (physproof_published_papers.value : ℝ)
          (physproof_external_referee_reports.value : ℝ) k) ∧
    firstProof_passing_problems.consistentWith (Set.Icc (6 : ℝ) 10) ∧
    firstProof_min_cost_usd.consistentWith (Set.Icc (1 : ℝ) 9) ∧
    firstProof_max_cost_usd.consistentWith (Set.Icc (800 : ℝ) 999) := by
  refine ⟨ProofEconomy.backlog_eq_zero_of_le le_rfl, ?_, ?_, ?_, ?_, ?_⟩
  · intro k
    have h := ProofEconomy.backlog_ge_linear
      (arrival := (physproof_verified_declarations.value : ℝ))
      (service := (physproof_published_papers.value : ℝ))
      (by norm_num [physproof_verified_declarations, physproof_published_papers]) k
    have hdiff :
        (physproof_verified_declarations.value : ℝ) -
          (physproof_published_papers.value : ℝ) = 669 := by
      norm_num [physproof_verified_declarations, physproof_published_papers]
    rw [hdiff] at h
    exact h
  · intro k
    have h := ProofEconomy.backlog_ge_linear
      (arrival := (physproof_published_papers.value : ℝ))
      (service := (physproof_external_referee_reports.value : ℝ))
      (by norm_num [physproof_published_papers, physproof_external_referee_reports]) k
    have hdiff :
        (physproof_published_papers.value : ℝ) -
          (physproof_external_referee_reports.value : ℝ) = 13 := by
      norm_num [physproof_published_papers, physproof_external_referee_reports]
    rw [hdiff] at h
    exact h
  · exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [firstProof_passing_problems])
      (by norm_num [firstProof_passing_problems])
  · exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [firstProof_min_cost_usd])
      (by norm_num [firstProof_min_cost_usd])
  · exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [firstProof_max_cost_usd])
      (by norm_num [firstProof_max_cost_usd])

/-- **Bottleneck migration under generation scaling and Amdahl's law match derived pipeline laws.**
    Connects `ProofEconomy.bottleneck_migrates` instantiated at the PhysProof pipeline
    (`g = 682` declarations vs `d = 13` published papers),
    `ProofEconomy.taoChain_generation_saturates` (for all `gen' : ℝ`, `taoChain gen' 682 682 13 0`
    is bounded by the downstream minimum), the verification upper bound
    `ProofEconomy.taoNet_le_verification`, and the indigestion falsifier
    `physproof_indigestion_falsifier`. -/
theorem proof_econ_w4_bottleneck_migration_and_amdahl_matches_derived :
    ((ProofEconomy.Net.series
        (.stage "generation" (physproof_verified_declarations.value : ℝ))
        (.stage "downstream" (physproof_published_papers.value : ℝ))).capacity =
       (physproof_published_papers.value : ℝ) ∧
     ∀ g' : ℝ, (physproof_published_papers.value : ℝ) ≤ g' →
       (ProofEconomy.Net.series
          (.stage "generation" g')
          (.stage "downstream" (physproof_published_papers.value : ℝ))).capacity =
         (physproof_published_papers.value : ℝ)) ∧
    (∀ gen' : ℝ,
      (ProofEconomy.taoChain gen'
         (physproof_verified_declarations.value : ℝ)
         (physproof_verified_declarations.value : ℝ)
         (physproof_published_papers.value : ℝ)
         (physproof_external_referee_reports.value : ℝ)).capacity ≤
        min (physproof_verified_declarations.value : ℝ)
          (min (physproof_verified_declarations.value : ℝ)
            (min (physproof_published_papers.value : ℝ)
              (physproof_external_referee_reports.value : ℝ)))) ∧
    (∀ gen ver expo pub canon dig : ℝ,
      (ProofEconomy.taoNet gen ver expo pub canon dig).capacity ≤ ver) ∧
    ((physproof_external_referee_reports.value : ℝ) = 0 ∧
     (physproof_canonicalized_results.value : ℝ) = 0) := by
  refine ⟨⟨(ProofEconomy.bottleneck_migrates
              (physproof_verified_declarations.value : ℝ)
              (physproof_published_papers.value : ℝ)).2.1
            (by norm_num [physproof_published_papers, physproof_verified_declarations]),
           (ProofEconomy.bottleneck_migrates
              (physproof_verified_declarations.value : ℝ)
              (physproof_published_papers.value : ℝ)).2.2⟩,
          ProofEconomy.taoChain_generation_saturates _ _ _ _,
          ProofEconomy.taoNet_le_verification,
          physproof_indigestion_falsifier⟩

/-- **Unbounded backlog growth and stage compression ratios match derived queueing bounds.**
    Proves from `ProofEconomy.backlog_unbounded` that both the verification-to-publication
    backlog (`arrival = 682 > 13 = service`) and the publication-to-refereeing backlog
    (`arrival = 13 > 0 = service`) exceed any arbitrary threshold `B : ℝ` after sufficiently
    many sessions `k : ℕ`, links the stage compression ratio
    `physproof_verified_declarations.value / physproof_published_papers.value = 682 / 13 ∈ (52, 53)`
    and the First Proof cost ratio `950 / 8 ∈ (118, 119)`, and verifies exact-point interval
    consistency of `physproof_verified_declarations`, `physproof_published_papers`, and
    `physproof_external_referee_reports`. -/
theorem proof_econ_w4_unbounded_indigestion_and_stage_ratios_matches_derived :
    (∀ B : ℝ, ∃ k : ℕ,
      B < ProofEconomy.backlog
        (physproof_verified_declarations.value : ℝ)
        (physproof_published_papers.value : ℝ) k) ∧
    (∀ B : ℝ, ∃ k : ℕ,
      B < ProofEconomy.backlog
        (physproof_published_papers.value : ℝ)
        (physproof_external_referee_reports.value : ℝ) k) ∧
    ((52 : ℚ) < physproof_verified_declarations.value / physproof_published_papers.value ∧
     physproof_verified_declarations.value / physproof_published_papers.value < 53) ∧
    ((118 : ℚ) < firstProof_max_cost_usd.value / firstProof_min_cost_usd.value ∧
     firstProof_max_cost_usd.value / firstProof_min_cost_usd.value < 119) ∧
    physproof_verified_declarations.consistentWith (Set.Icc (682 : ℝ) 682) ∧
    physproof_published_papers.consistentWith (Set.Icc (13 : ℝ) 13) ∧
    physproof_external_referee_reports.consistentWith (Set.Icc (0 : ℝ) 0) := by
  refine ⟨?_, ?_,
          ⟨by norm_num [physproof_verified_declarations, physproof_published_papers],
           by norm_num [physproof_verified_declarations, physproof_published_papers]⟩,
          ⟨by norm_num [firstProof_max_cost_usd, firstProof_min_cost_usd],
           by norm_num [firstProof_max_cost_usd, firstProof_min_cost_usd]⟩,
          ?_, ?_, ?_⟩
  · exact ProofEconomy.backlog_unbounded
      (by norm_num [physproof_verified_declarations, physproof_published_papers])
  · exact ProofEconomy.backlog_unbounded
      (by norm_num [physproof_published_papers, physproof_external_referee_reports])
  · exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [physproof_verified_declarations])
      (by norm_num [physproof_verified_declarations])
  · exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [physproof_published_papers])
      (by norm_num [physproof_published_papers])
  · exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [physproof_external_referee_reports])
      (by norm_num [physproof_external_referee_reports])

/-- Absolute per-submission cost range `max_usd - min_usd` on the First Proof
    second-batch benchmark. -/
def proof_econ_w12_cost_spread_usd (min_usd max_usd : ℚ) : ℚ :=
  max_usd - min_usd

/-- Count of verified declarations not yet represented as a standalone companion paper
    (`682 - 13 = 669`). -/
def proof_econ_w12_unpublished_declarations : ℚ :=
  physproof_verified_declarations.value - physproof_published_papers.value

/-- **Derived digestion-bypass upper saturation at verification capacity and First Proof batch metrics.**
    Proves that:
    1. once the digestion bypass `dig` reaches or exceeds the upstream verification capacity `682`,
       `(proof_econ_w5_measured_taoNet dig).capacity` saturates identically at `682` (completing the
       piecewise `min 682 dig` characterization alongside `proof_econ_w5_digestion_bypass_and_min_cut_matches_derived`);
    2. on the 10-problem First Proof second batch, the solve rate is `7 / 10`, the unsolved fraction
       is `3 / 10`, the cost range is `951 - 8 = 943` USD, and the exact cost ratio is `951 / 8`;
    3. `firstProof_passing_problems`, `firstProof_min_cost_usd`, and `firstProof_max_cost_usd`
       satisfy exact-point interval consistency, alongside `TestablePrediction.isConsistent (alpha := Fin 1)`. -/
theorem proof_econ_w12_bypass_saturation_above_verification_and_firstproof_rates_matches_derived :
    (∀ dig : ℝ, 682 ≤ dig → (proof_econ_w5_measured_taoNet dig).capacity = 682) ∧
    (firstProof_passing_problems.value / 10 = 7 / 10 ∧
     1 - firstProof_passing_problems.value / 10 = 3 / 10 ∧
     proof_econ_w12_cost_spread_usd firstProof_min_cost_usd.value firstProof_max_cost_usd.value =
       943 ∧
     firstProof_max_cost_usd.value / firstProof_min_cost_usd.value = 951 / 8) ∧
    firstProof_passing_problems.consistentWith (Set.Icc (7 : ℝ) 7) ∧
    firstProof_min_cost_usd.consistentWith (Set.Icc (8 : ℝ) 8) ∧
    firstProof_max_cost_usd.consistentWith (Set.Icc (951 : ℝ) 951) ∧
    TestablePrediction.isConsistent (alpha := Fin 1) := by
  refine ⟨?_,
          ⟨by norm_num [firstProof_passing_problems],
           by norm_num [firstProof_passing_problems],
           by norm_num [proof_econ_w12_cost_spread_usd,
                 firstProof_min_cost_usd, firstProof_max_cost_usd],
           by norm_num [firstProof_max_cost_usd, firstProof_min_cost_usd]⟩,
          ?_, ?_, ?_, proof_econ_first_proof_batch_matches_derived.2.2⟩
  · intro dig hge
    simp only [proof_econ_w5_measured_taoNet, ProofEconomy.taoNet_capacity,
      physproof_verified_declarations, physproof_published_papers,
      physproof_canonicalized_results]
    norm_num
    linarith
  · exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [firstProof_passing_problems])
      (by norm_num [firstProof_passing_problems])
  · exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [firstProof_min_cost_usd])
      (by norm_num [firstProof_min_cost_usd])
  · exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [firstProof_max_cost_usd])
      (by norm_num [firstProof_max_cost_usd])

/-- **Derived stage-attrition conversion fraction, Euclidean division, and canonicalization bottleneck law.**
    Proves that:
    1. `proof_econ_w12_unpublished_declarations = 669`, the publication-to-verification ratio
       `13 / 682` lies in `[0.019, 0.020]` with complement `669 / 682` summing to `1`, and
       `682 = 52 * 13 + 6`;
    2. for any canonicalization capacity `canon ∈ [0, 13]`, `(ProofEconomy.taoChain 682 682 682 13 canon).capacity = canon`;
    3. `physproof_verified_declarations`, `physproof_published_papers`,
       `physproof_external_referee_reports`, and `physproof_canonicalized_results` satisfy
       exact-point interval consistency. -/
theorem proof_econ_w12_stage_attrition_and_declarations_per_paper_matches_derived :
    (proof_econ_w12_unpublished_declarations = 669 ∧
     physproof_published_papers.value / physproof_verified_declarations.value ∈
       Set.Icc (19 / 1000 : ℚ) (20 / 1000) ∧
     physproof_published_papers.value / physproof_verified_declarations.value +
       proof_econ_w12_unpublished_declarations / physproof_verified_declarations.value = 1 ∧
     physproof_verified_declarations.value = 52 * physproof_published_papers.value + 6) ∧
    (∀ canon : ℝ, 0 ≤ canon → canon ≤ 13 →
       (ProofEconomy.taoChain 682 682 682 13 canon).capacity = canon) ∧
    physproof_verified_declarations.consistentWith (Set.Icc (682 : ℝ) 682) ∧
    physproof_published_papers.consistentWith (Set.Icc (13 : ℝ) 13) ∧
    physproof_external_referee_reports.consistentWith (Set.Icc (0 : ℝ) 0) ∧
    physproof_canonicalized_results.consistentWith (Set.Icc (0 : ℝ) 0) := by
  refine ⟨⟨by norm_num [proof_econ_w12_unpublished_declarations,
                 physproof_verified_declarations, physproof_published_papers],
           by simp only [physproof_published_papers, physproof_verified_declarations, Set.mem_Icc]
              constructor <;> norm_num,
           by norm_num [proof_econ_w12_unpublished_declarations,
                 physproof_verified_declarations, physproof_published_papers],
           by norm_num [physproof_verified_declarations, physproof_published_papers]⟩,
          ?_, ?_, ?_, ?_, ?_⟩
  · intro canon _h0 hle
    simp only [ProofEconomy.taoChain_capacity]
    have h1 : min (13 : ℝ) canon = canon := min_eq_right hle
    have h2 : min (682 : ℝ) canon = canon := min_eq_right (by linarith)
    rw [h1, h2, h2, h2]
  · exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [physproof_verified_declarations])
      (by norm_num [physproof_verified_declarations])
  · exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [physproof_published_papers])
      (by norm_num [physproof_published_papers])
  · exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [physproof_external_referee_reports])
      (by norm_num [physproof_external_referee_reports])
  · exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [physproof_canonicalized_results])
      (by norm_num [physproof_canonicalized_results])

/-- Midpoint per-submission compute cost `(min_c + max_c) / 2` across the First Proof
    second-batch cost range. -/
def proof_econ_w19_batchMidpointCost (min_c max_c : ℚ) : ℚ :=
  (min_c + max_c) / 2

/-- **Derived Amdahl speedup ceiling `682 / 13`, upper canonicalization saturation at `13`,
    and additive digestion-plus-canonicalization capacity.**
    Proves from `ProofEconomy.Net.speedup_le_amdahl` that accelerating a two-stage chain with
    initial bottleneck `13` (`physproof_published_papers`) and downstream cap `682`
    (`physproof_verified_declarations`) yields a speedup at most `682 / 13`, proves that
    `(ProofEconomy.taoChain 682 682 682 13 canon).capacity = 13` for all `canon ≥ 13`, proves
    `(ProofEconomy.taoNet 682 682 682 13 canon dig).capacity = canon + dig` whenever
    `0 ≤ canon ≤ 13`, `0 ≤ dig`, and `canon + dig ≤ 682`, and conjoins interval consistency of
    `physproof_verified_declarations`, `physproof_published_papers`,
    `physproof_external_referee_reports`, and `physproof_canonicalized_results`. -/
theorem proof_econ_w19_amdahl_speedup_ceiling_and_canonicalization_cap_matches_derived :
    (∀ a' : ProofEconomy.Net,
      (ProofEconomy.Net.series a'
        (.stage "verified" (physproof_verified_declarations.value : ℝ))).capacity /
      (ProofEconomy.Net.series
        (.stage "published" (physproof_published_papers.value : ℝ))
        (.stage "verified" (physproof_verified_declarations.value : ℝ))).capacity ≤
        (physproof_verified_declarations.value : ℝ) /
          (physproof_published_papers.value : ℝ)) ∧
    (∀ canon : ℝ, 13 ≤ canon →
      (ProofEconomy.taoChain 682 682 682 13 canon).capacity = 13) ∧
    (∀ canon dig : ℝ, 0 ≤ canon → canon ≤ 13 → 0 ≤ dig → canon + dig ≤ 682 →
      (ProofEconomy.taoNet 682 682 682 13 canon dig).capacity = canon + dig) ∧
    physproof_verified_declarations.consistentWith (Set.Icc (682 : ℝ) 682) ∧
    physproof_published_papers.consistentWith (Set.Icc (13 : ℝ) 13) ∧
    physproof_external_referee_reports.consistentWith (Set.Icc (0 : ℝ) 0) ∧
    physproof_canonicalized_results.consistentWith (Set.Icc (0 : ℝ) 0) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro a'
    exact ProofEconomy.Net.speedup_le_amdahl
      (a := .stage "published" (physproof_published_papers.value : ℝ))
      (b := .stage "verified" (physproof_verified_declarations.value : ℝ))
      a'
      (by simp [ProofEconomy.Net.capacity, physproof_published_papers])
      (by norm_num [ProofEconomy.Net.capacity, physproof_published_papers,
            physproof_verified_declarations])
  · intro canon hge
    simp only [ProofEconomy.taoChain_capacity]
    have h1 : min (13 : ℝ) canon = 13 := min_eq_left hge
    have h2 : min (682 : ℝ) 13 = 13 := by norm_num
    rw [h1, h2, h2, h2]
  · intro canon dig _hc0 hcle13 _hd0 hsum
    simp only [ProofEconomy.taoNet_capacity]
    have hmin682 : min (682 : ℝ) 682 = 682 := by norm_num
    have h1 : min (13 : ℝ) canon = canon := min_eq_right hcle13
    have h2 : min (682 : ℝ) canon = canon := min_eq_right (by linarith)
    have h3 : min (682 : ℝ) (canon + dig) = canon + dig := min_eq_right hsum
    rw [hmin682, h1, h2, h3]
  · exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [physproof_verified_declarations])
      (by norm_num [physproof_verified_declarations])
  · exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [physproof_published_papers])
      (by norm_num [physproof_published_papers])
  · exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [physproof_external_referee_reports])
      (by norm_num [physproof_external_referee_reports])
  · exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [physproof_canonicalized_results])
      (by norm_num [physproof_canonicalized_results])

/-- **Derived exact 1-step and 2-step queue backlogs and First Proof batch midpoint cost
    and passing odds ratio.**
    Evaluates the exact discrete queue values `backlog 682 13 1 = 669`, `backlog 682 13 2 = 1338`,
    `backlog 13 0 1 = 13`, and `backlog 13 0 2 = 26` on PhysProof's measured stage profile,
    proves that the First Proof cost range midpoint is `959 / 2 = 479.5` USD (`∈ [479, 480]`)
    and the passing-to-unsolved problem odds ratio is `7 / 3 ∈ [2.33, 2.34]`, and conjoins
    `firstProof_passing_problems`, `firstProof_min_cost_usd`, and `firstProof_max_cost_usd`
    consistency alongside `TestablePrediction.isConsistent (alpha := Fin 1)`. -/
theorem proof_econ_w19_exact_one_step_backlog_and_firstproof_cost_per_pass_matches_derived :
    (ProofEconomy.backlog
       (physproof_verified_declarations.value : ℝ)
       (physproof_published_papers.value : ℝ) 1 = 669 ∧
     ProofEconomy.backlog
       (physproof_verified_declarations.value : ℝ)
       (physproof_published_papers.value : ℝ) 2 = 1338 ∧
     ProofEconomy.backlog
       (physproof_published_papers.value : ℝ)
       (physproof_external_referee_reports.value : ℝ) 1 = 13 ∧
     ProofEconomy.backlog
       (physproof_published_papers.value : ℝ)
       (physproof_external_referee_reports.value : ℝ) 2 = 26) ∧
    (proof_econ_w19_batchMidpointCost
       firstProof_min_cost_usd.value firstProof_max_cost_usd.value = 959 / 2 ∧
     proof_econ_w19_batchMidpointCost
       firstProof_min_cost_usd.value firstProof_max_cost_usd.value ∈
       Set.Icc (479 : ℚ) 480 ∧
     firstProof_passing_problems.value / (10 - firstProof_passing_problems.value) = 7 / 3 ∧
     firstProof_passing_problems.value / (10 - firstProof_passing_problems.value) ∈
       Set.Icc (233 / 100 : ℚ) (234 / 100)) ∧
    firstProof_passing_problems.consistentWith (Set.Icc (7 : ℝ) 7) ∧
    firstProof_min_cost_usd.consistentWith (Set.Icc (8 : ℝ) 8) ∧
    firstProof_max_cost_usd.consistentWith (Set.Icc (951 : ℝ) 951) ∧
    TestablePrediction.isConsistent (alpha := Fin 1) := by
  refine ⟨⟨by simp [ProofEconomy.backlog, physproof_verified_declarations,
                 physproof_published_papers]; norm_num,
           by simp [ProofEconomy.backlog, physproof_verified_declarations,
                 physproof_published_papers]; norm_num,
           by simp [ProofEconomy.backlog, physproof_published_papers,
                 physproof_external_referee_reports],
           by simp [ProofEconomy.backlog, physproof_published_papers,
                 physproof_external_referee_reports]; norm_num⟩,
          ⟨by norm_num [proof_econ_w19_batchMidpointCost,
                 firstProof_min_cost_usd, firstProof_max_cost_usd],
           by simp only [proof_econ_w19_batchMidpointCost,
                 firstProof_min_cost_usd, firstProof_max_cost_usd, Set.mem_Icc]
              constructor <;> norm_num,
           by norm_num [firstProof_passing_problems],
           by simp only [firstProof_passing_problems, Set.mem_Icc]
              constructor <;> norm_num⟩,
          ?_, ?_, ?_, proof_econ_first_proof_batch_matches_derived.2.2⟩
  · exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [firstProof_passing_problems])
      (by norm_num [firstProof_passing_problems])
  · exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [firstProof_min_cost_usd])
      (by norm_num [firstProof_min_cost_usd])
  · exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [firstProof_max_cost_usd])
      (by norm_num [firstProof_max_cost_usd])

/-- Amortized 10-problem batch compute cost per solved problem `(10 · c) / passing` (USD). -/
def proof_econ_w23_tenProblemBatchCostPerPass (cost_per_problem passing : ℚ) : ℚ :=
  (10 * cost_per_problem) / passing

/-- **Derived 10-problem batch amortized compute cost per solved problem (`80/7`, `685`, `9510/7` USD).**
    Proves that the amortized 10-problem batch cost per solved problem `proof_econ_w23_tenProblemBatchCostPerPass`
    commutes with `proof_econ_w19_batchMidpointCost`, evaluates to `80 / 7 ∈ [11.42, 11.43]` USD at the
    minimum cost (`8` USD), `9510 / 7 ∈ [1358.5, 1358.6]` USD at the maximum cost (`951` USD), and
    an exact integer `685` USD at the midpoint (`959 / 2 = 7 · 137 / 2` USD), and conjoins
    `firstProof_passing_problems`, `firstProof_min_cost_usd`, and `firstProof_max_cost_usd`
    consistency alongside `TestablePrediction.isConsistent (alpha := Fin 1)`. -/
theorem proof_econ_w23_ten_problem_amortized_cost_per_pass_matches_derived :
    (∀ c_min c_max p : ℚ,
      proof_econ_w23_tenProblemBatchCostPerPass
        (proof_econ_w19_batchMidpointCost c_min c_max) p =
        (proof_econ_w23_tenProblemBatchCostPerPass c_min p +
          proof_econ_w23_tenProblemBatchCostPerPass c_max p) / 2) ∧
    proof_econ_w23_tenProblemBatchCostPerPass
      firstProof_min_cost_usd.value firstProof_passing_problems.value = 80 / 7 ∧
    proof_econ_w23_tenProblemBatchCostPerPass
      firstProof_min_cost_usd.value firstProof_passing_problems.value ∈
      Set.Icc (1142 / 100 : ℚ) (1143 / 100) ∧
    proof_econ_w23_tenProblemBatchCostPerPass
      firstProof_max_cost_usd.value firstProof_passing_problems.value = 9510 / 7 ∧
    proof_econ_w23_tenProblemBatchCostPerPass
      firstProof_max_cost_usd.value firstProof_passing_problems.value ∈
      Set.Icc (13585 / 10 : ℚ) (13586 / 10) ∧
    proof_econ_w23_tenProblemBatchCostPerPass
      (proof_econ_w19_batchMidpointCost
        firstProof_min_cost_usd.value firstProof_max_cost_usd.value)
      firstProof_passing_problems.value = 685 ∧
    firstProof_passing_problems.consistentWith (Set.Icc (7 : ℝ) 7) ∧
    firstProof_min_cost_usd.consistentWith (Set.Icc (8 : ℝ) 8) ∧
    firstProof_max_cost_usd.consistentWith (Set.Icc (951 : ℝ) 951) ∧
    TestablePrediction.isConsistent (alpha := Fin 1) := by
  refine ⟨fun c_min c_max p => by
            unfold proof_econ_w23_tenProblemBatchCostPerPass proof_econ_w19_batchMidpointCost
            ring,
          by norm_num [proof_econ_w23_tenProblemBatchCostPerPass,
               firstProof_min_cost_usd, firstProof_passing_problems],
          by simp only [proof_econ_w23_tenProblemBatchCostPerPass,
               firstProof_min_cost_usd, firstProof_passing_problems, Set.mem_Icc]
             constructor <;> norm_num,
          by norm_num [proof_econ_w23_tenProblemBatchCostPerPass,
               firstProof_max_cost_usd, firstProof_passing_problems],
          by simp only [proof_econ_w23_tenProblemBatchCostPerPass,
               firstProof_max_cost_usd, firstProof_passing_problems, Set.mem_Icc]
             constructor <;> norm_num,
          by norm_num [proof_econ_w23_tenProblemBatchCostPerPass,
               proof_econ_w19_batchMidpointCost, firstProof_min_cost_usd,
               firstProof_max_cost_usd, firstProof_passing_problems],
          ?_, ?_, ?_, proof_econ_first_proof_batch_matches_derived.2.2⟩
  · exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [firstProof_passing_problems])
      (by norm_num [firstProof_passing_problems])
  · exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [firstProof_min_cost_usd])
      (by norm_num [firstProof_min_cost_usd])
  · exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [firstProof_max_cost_usd])
      (by norm_num [firstProof_max_cost_usd])

/-- **Derived `13 + dig` capacity above canonicalization saturation and single-step
    backlog ratio `669 / 13 ∈ [51.46, 51.47]`.**
    Proves that once canonicalization reaches `canon ≥ 13`, `(ProofEconomy.taoNet 682 682 682 13 canon dig).capacity`
    equals `13 + dig` for all `dig ≤ 669` (saturating at `682` already at `dig = 669 = proof_econ_w12_unpublished_declarations`),
    proves that the ratio of single-step verification-to-publication backlog (`669`) to
    publication-to-refereeing backlog (`13`) is `669 / 13 ∈ [51.46, 51.47]`, and conjoins
    interval consistency of `physproof_verified_declarations`, `physproof_published_papers`,
    `physproof_external_referee_reports`, and `physproof_canonicalized_results`. -/
theorem proof_econ_w23_saturated_publication_plus_digestion_and_backlog_ratio_matches_derived :
    (∀ canon dig : ℝ, 13 ≤ canon → 13 + dig ≤ 682 →
      (ProofEconomy.taoNet 682 682 682 13 canon dig).capacity = 13 + dig) ∧
    (∀ canon : ℝ, 13 ≤ canon →
      (ProofEconomy.taoNet 682 682 682 13 canon 669).capacity = 682) ∧
    ProofEconomy.backlog
      (physproof_verified_declarations.value : ℝ)
      (physproof_published_papers.value : ℝ) 1 /
      ProofEconomy.backlog
        (physproof_published_papers.value : ℝ)
        (physproof_external_referee_reports.value : ℝ) 1 = 669 / 13 ∧
    ProofEconomy.backlog
      (physproof_verified_declarations.value : ℝ)
      (physproof_published_papers.value : ℝ) 1 /
      ProofEconomy.backlog
        (physproof_published_papers.value : ℝ)
        (physproof_external_referee_reports.value : ℝ) 1 ∈
      Set.Icc (5146 / 100 : ℝ) (5147 / 100) ∧
    physproof_verified_declarations.consistentWith (Set.Icc (682 : ℝ) 682) ∧
    physproof_published_papers.consistentWith (Set.Icc (13 : ℝ) 13) ∧
    physproof_external_referee_reports.consistentWith (Set.Icc (0 : ℝ) 0) ∧
    physproof_canonicalized_results.consistentWith (Set.Icc (0 : ℝ) 0) := by
  have hcap : ∀ canon dig : ℝ, 13 ≤ canon → 13 + dig ≤ 682 →
      (ProofEconomy.taoNet 682 682 682 13 canon dig).capacity = 13 + dig := by
    intro canon dig hge13 hsum
    simp only [ProofEconomy.taoNet_capacity]
    have hmin682 : min (682 : ℝ) 682 = 682 := by norm_num
    have h1 : min (13 : ℝ) canon = 13 := min_eq_left hge13
    have h2 : min (682 : ℝ) 13 = 13 := by norm_num
    have h3 : min (682 : ℝ) (13 + dig) = 13 + dig := min_eq_right hsum
    rw [hmin682, h1, h2, h3]
  refine ⟨hcap, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro canon hge13
    have h := hcap canon 669 hge13 (by norm_num)
    linarith
  · simp [ProofEconomy.backlog, physproof_verified_declarations,
      physproof_published_papers, physproof_external_referee_reports]; norm_num
  · simp only [ProofEconomy.backlog, physproof_verified_declarations,
      physproof_published_papers, physproof_external_referee_reports, Set.mem_Icc]
    constructor <;> norm_num
  · exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [physproof_verified_declarations])
      (by norm_num [physproof_verified_declarations])
  · exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [physproof_published_papers])
      (by norm_num [physproof_published_papers])
  · exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [physproof_external_referee_reports])
      (by norm_num [physproof_external_referee_reports])
  · exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [physproof_canonicalized_results])
      (by norm_num [physproof_canonicalized_results])

/-- Half-width `(c_max - c_min) / 2` of the First Proof per-problem compute cost range (USD). -/
def proof_econ_w27_costRangeHalfWidth (c_min c_max : ℚ) : ℚ :=
  (c_max - c_min) / 2

/-- Queue drain horizon `B₀ / (d - u)` required to clear an initial backlog `B₀` when
    downstream capacity `d` exceeds upstream arrival rate `u`. -/
noncomputable def proof_econ_w27_drainHorizon (initial_backlog upstream_rate downstream_rate : ℝ) : ℝ :=
  initial_backlog / (downstream_rate - upstream_rate)

/-- **Derived First Proof cost-range half-width (`943/2` USD), relative dispersion (`943/959`),
    and max-to-min cost ratio (`951/8`).**
    Proves the exact midpoint/half-width reconstruction identities `midpoint - halfWidth = c_min`,
    `midpoint + halfWidth = c_max`, and amortized batch-cost difference
    `batchCost(c_max, p) - batchCost(c_min, p) = 2 · batchCost(halfWidth, p)`, evaluates the
    First Proof cost half-width `943 / 2 = 471.5` USD, relative cost dispersion
    `943 / 959 ∈ [0.983, 0.984]`, and max-to-min ratio `951 / 8 ∈ [118.8, 118.9]`, and conjoins
    `firstProof_passing_problems`, `firstProof_min_cost_usd`, and `firstProof_max_cost_usd`
    consistency alongside `TestablePrediction.isConsistent (alpha := Fin 1)`. -/
theorem proof_econ_w27_firstproof_cost_dispersion_and_log_spread_matches_derived :
    (∀ c_min c_max : ℚ,
      proof_econ_w19_batchMidpointCost c_min c_max -
        proof_econ_w27_costRangeHalfWidth c_min c_max = c_min ∧
      proof_econ_w19_batchMidpointCost c_min c_max +
        proof_econ_w27_costRangeHalfWidth c_min c_max = c_max) ∧
    (∀ c_min c_max p : ℚ,
      proof_econ_w23_tenProblemBatchCostPerPass c_max p -
        proof_econ_w23_tenProblemBatchCostPerPass c_min p =
        2 * proof_econ_w23_tenProblemBatchCostPerPass
          (proof_econ_w27_costRangeHalfWidth c_min c_max) p) ∧
    proof_econ_w27_costRangeHalfWidth
      firstProof_min_cost_usd.value firstProof_max_cost_usd.value = 943 / 2 ∧
    proof_econ_w27_costRangeHalfWidth
      firstProof_min_cost_usd.value firstProof_max_cost_usd.value /
      proof_econ_w19_batchMidpointCost
        firstProof_min_cost_usd.value firstProof_max_cost_usd.value = 943 / 959 ∧
    proof_econ_w27_costRangeHalfWidth
      firstProof_min_cost_usd.value firstProof_max_cost_usd.value /
      proof_econ_w19_batchMidpointCost
        firstProof_min_cost_usd.value firstProof_max_cost_usd.value ∈
      Set.Icc (983 / 1000 : ℚ) (984 / 1000) ∧
    firstProof_max_cost_usd.value / firstProof_min_cost_usd.value = 951 / 8 ∧
    firstProof_max_cost_usd.value / firstProof_min_cost_usd.value ∈
      Set.Icc (1188 / 10 : ℚ) (1189 / 10) ∧
    firstProof_passing_problems.consistentWith (Set.Icc (7 : ℝ) 7) ∧
    firstProof_min_cost_usd.consistentWith (Set.Icc (8 : ℝ) 8) ∧
    firstProof_max_cost_usd.consistentWith (Set.Icc (951 : ℝ) 951) ∧
    TestablePrediction.isConsistent (alpha := Fin 1) := by
  refine ⟨fun c_min c_max => ⟨by unfold proof_econ_w19_batchMidpointCost proof_econ_w27_costRangeHalfWidth; ring,
                              by unfold proof_econ_w19_batchMidpointCost proof_econ_w27_costRangeHalfWidth; ring⟩,
          fun c_min c_max p => by
            unfold proof_econ_w23_tenProblemBatchCostPerPass proof_econ_w27_costRangeHalfWidth
            ring,
          by norm_num [proof_econ_w27_costRangeHalfWidth, firstProof_min_cost_usd, firstProof_max_cost_usd],
          by norm_num [proof_econ_w27_costRangeHalfWidth, proof_econ_w19_batchMidpointCost,
               firstProof_min_cost_usd, firstProof_max_cost_usd],
          by simp only [proof_econ_w27_costRangeHalfWidth, proof_econ_w19_batchMidpointCost,
               firstProof_min_cost_usd, firstProof_max_cost_usd, Set.mem_Icc]
             constructor <;> norm_num,
          by norm_num [firstProof_max_cost_usd, firstProof_min_cost_usd],
          by simp only [firstProof_max_cost_usd, firstProof_min_cost_usd, Set.mem_Icc]
             constructor <;> norm_num,
          ?_, ?_, ?_, proof_econ_first_proof_batch_matches_derived.2.2⟩
  · exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [firstProof_passing_problems])
      (by norm_num [firstProof_passing_problems])
  · exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [firstProof_min_cost_usd])
      (by norm_num [firstProof_min_cost_usd])
  · exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [firstProof_max_cost_usd])
      (by norm_num [firstProof_max_cost_usd])

/-- **Derived queue drain horizon `T_drain = B₀ / (d - u)` and two-stage telescoping 1-step
    backlog partition (`669 + 13 = 682`).**
    Proves the exact linear queue-clearing identity `B₀ + (u - d) · (B₀ / (d - u)) = 0` when
    `d ≠ u` and the two-stage net-rate telescoping `(r₁ - r₂) + (r₂ - r₃) = r₁ - r₃`, evaluates
    the PhysProof 1-step verification-to-refereeing backlog `682 = 669 + 13` and the
    verification-to-publication backlog share `669 / 682 ∈ [0.980, 0.981]`, and conjoins interval
    consistency of `physproof_verified_declarations`, `physproof_published_papers`,
    `physproof_external_referee_reports`, and `physproof_canonicalized_results`. -/
theorem proof_econ_w27_queue_drain_horizon_and_two_stage_backlog_sum_matches_derived :
    (∀ B u d : ℝ, d - u ≠ 0 →
      B + (u - d) * proof_econ_w27_drainHorizon B u d = 0) ∧
    (∀ r1 r2 r3 : ℝ, (r1 - r2) + (r2 - r3) = r1 - r3) ∧
    ProofEconomy.backlog
      (physproof_verified_declarations.value : ℝ)
      (physproof_external_referee_reports.value : ℝ) 1 = 682 ∧
    ProofEconomy.backlog
      (physproof_verified_declarations.value : ℝ)
      (physproof_published_papers.value : ℝ) 1 +
      ProofEconomy.backlog
        (physproof_published_papers.value : ℝ)
        (physproof_external_referee_reports.value : ℝ) 1 =
      ProofEconomy.backlog
        (physproof_verified_declarations.value : ℝ)
        (physproof_external_referee_reports.value : ℝ) 1 ∧
    ProofEconomy.backlog
      (physproof_verified_declarations.value : ℝ)
      (physproof_published_papers.value : ℝ) 1 /
      ProofEconomy.backlog
        (physproof_verified_declarations.value : ℝ)
        (physproof_external_referee_reports.value : ℝ) 1 = 669 / 682 ∧
    ProofEconomy.backlog
      (physproof_verified_declarations.value : ℝ)
      (physproof_published_papers.value : ℝ) 1 /
      ProofEconomy.backlog
        (physproof_verified_declarations.value : ℝ)
        (physproof_external_referee_reports.value : ℝ) 1 ∈
      Set.Icc (980 / 1000 : ℝ) (981 / 1000) ∧
    physproof_verified_declarations.consistentWith (Set.Icc (682 : ℝ) 682) ∧
    physproof_published_papers.consistentWith (Set.Icc (13 : ℝ) 13) ∧
    physproof_external_referee_reports.consistentWith (Set.Icc (0 : ℝ) 0) ∧
    physproof_canonicalized_results.consistentWith (Set.Icc (0 : ℝ) 0) := by
  refine ⟨?_,
          fun r1 r2 r3 => by ring,
          by simp [ProofEconomy.backlog, physproof_verified_declarations,
               physproof_external_referee_reports],
          by simp [ProofEconomy.backlog, physproof_verified_declarations,
               physproof_published_papers, physproof_external_referee_reports]; norm_num,
          by simp [ProofEconomy.backlog, physproof_verified_declarations,
               physproof_published_papers, physproof_external_referee_reports]; norm_num,
          by simp only [ProofEconomy.backlog, physproof_verified_declarations,
               physproof_published_papers, physproof_external_referee_reports, Set.mem_Icc]
             constructor <;> norm_num,
          ?_, ?_, ?_, ?_⟩
  · intro B u d hdu
    unfold proof_econ_w27_drainHorizon
    field_simp
    ring
  · exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [physproof_verified_declarations])
      (by norm_num [physproof_verified_declarations])
  · exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [physproof_published_papers])
      (by norm_num [physproof_published_papers])
  · exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [physproof_external_referee_reports])
      (by norm_num [physproof_external_referee_reports])
  · exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [physproof_canonicalized_results])
      (by norm_num [physproof_canonicalized_results])

/-- **Derived queue drain horizon linearity, multi-step scaling, and PhysProof
    publication-catchup horizons (`669 / 13` and `682 / 13` epochs).**
    Proves that `proof_econ_w27_drainHorizon` is additive and homogeneous in the initial backlog,
    evaluates the catch-up drain horizon at net publication rate `13` papers/epoch for the 1-step
    (`669 / 13`) and 2-step (`1338 / 13 = 2 · (669 / 13)`) verification-to-publication backlogs
    and for the combined verification-to-refereeing backlog (`682 / 13 ∈ [52.46, 52.47]`), and
    conjoins interval consistency of all four PhysProof stage measurements. -/
theorem proof_econ_w31_drain_horizon_matches_derived :
    (∀ B1 B2 u d : ℝ,
      proof_econ_w27_drainHorizon (B1 + B2) u d =
        proof_econ_w27_drainHorizon B1 u d + proof_econ_w27_drainHorizon B2 u d) ∧
    (∀ c B u d : ℝ,
      proof_econ_w27_drainHorizon (c * B) u d =
        c * proof_econ_w27_drainHorizon B u d) ∧
    proof_econ_w27_drainHorizon
      (ProofEconomy.backlog
        (physproof_verified_declarations.value : ℝ)
        (physproof_published_papers.value : ℝ) 1)
      0 (physproof_published_papers.value : ℝ) = 669 / 13 ∧
    proof_econ_w27_drainHorizon
      (ProofEconomy.backlog
        (physproof_verified_declarations.value : ℝ)
        (physproof_published_papers.value : ℝ) 2)
      0 (physproof_published_papers.value : ℝ) = 1338 / 13 ∧
    proof_econ_w27_drainHorizon
      (ProofEconomy.backlog
        (physproof_verified_declarations.value : ℝ)
        (physproof_external_referee_reports.value : ℝ) 1)
      0 (physproof_published_papers.value : ℝ) = 682 / 13 ∧
    proof_econ_w27_drainHorizon
      (ProofEconomy.backlog
        (physproof_verified_declarations.value : ℝ)
        (physproof_external_referee_reports.value : ℝ) 1)
      0 (physproof_published_papers.value : ℝ) ∈ Set.Icc (5246 / 100 : ℝ) (5247 / 100) ∧
    physproof_verified_declarations.consistentWith (Set.Icc (682 : ℝ) 682) ∧
    physproof_published_papers.consistentWith (Set.Icc (13 : ℝ) 13) ∧
    physproof_external_referee_reports.consistentWith (Set.Icc (0 : ℝ) 0) ∧
    physproof_canonicalized_results.consistentWith (Set.Icc (0 : ℝ) 0) := by
  refine ⟨fun B1 B2 u d => by unfold proof_econ_w27_drainHorizon; ring,
          fun c B u d => by unfold proof_econ_w27_drainHorizon; ring,
          by simp only [proof_econ_w27_drainHorizon, ProofEconomy.backlog,
               physproof_verified_declarations, physproof_published_papers]; norm_num,
          by simp only [proof_econ_w27_drainHorizon, ProofEconomy.backlog,
               physproof_verified_declarations, physproof_published_papers]; norm_num,
          by simp only [proof_econ_w27_drainHorizon, ProofEconomy.backlog,
               physproof_verified_declarations, physproof_external_referee_reports,
               physproof_published_papers]; norm_num,
          by simp only [proof_econ_w27_drainHorizon, ProofEconomy.backlog,
               physproof_verified_declarations, physproof_external_referee_reports,
               physproof_published_papers, Set.mem_Icc]
             constructor <;> norm_num,
          ?_, ?_, ?_, ?_⟩
  · exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [physproof_verified_declarations])
      (by norm_num [physproof_verified_declarations])
  · exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [physproof_published_papers])
      (by norm_num [physproof_published_papers])
  · exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [physproof_external_referee_reports])
      (by norm_num [physproof_external_referee_reports])
  · exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [physproof_canonicalized_results])
      (by norm_num [physproof_canonicalized_results])

/-- **Derived First Proof unsolved-problem cost overhead `(10 - p) c / p` and marginal pass-rate
    cost reduction (`24/7`, `411/2`, `2853/7` USD).**
    Proves that the excess of `proof_econ_w23_tenProblemBatchCostPerPass c p` over the raw
    per-problem cost `c` equals `c * (10 - p) / p` and that solving one additional problem reduces
    the amortized cost per pass by `10 * c / (p * (p + 1))`, evaluates the First Proof (`p = 7`)
    unsolved-problem cost overhead to `24 / 7 ∈ [3.42, 3.43]` USD at `c_min = 8`, `411 / 2 = 205.5` USD
    at the midpoint `959 / 2`, and `2853 / 7 ∈ [407.5, 407.6]` USD at `c_max = 951`, and conjoins
    `firstProof_passing_problems`, `firstProof_min_cost_usd`, and `firstProof_max_cost_usd`
    consistency alongside `TestablePrediction.isConsistent (alpha := Fin 1)`. -/
theorem proof_econ_w31_cost_drop_matches_derived :
    (∀ c p : ℚ, p ≠ 0 →
      proof_econ_w23_tenProblemBatchCostPerPass c p - c = c * (10 - p) / p) ∧
    (∀ c p : ℚ, p ≠ 0 → p + 1 ≠ 0 →
      proof_econ_w23_tenProblemBatchCostPerPass c p -
        proof_econ_w23_tenProblemBatchCostPerPass c (p + 1) =
        10 * c / (p * (p + 1))) ∧
    proof_econ_w23_tenProblemBatchCostPerPass
      firstProof_min_cost_usd.value firstProof_passing_problems.value -
      firstProof_min_cost_usd.value = 24 / 7 ∧
    proof_econ_w23_tenProblemBatchCostPerPass
      firstProof_min_cost_usd.value firstProof_passing_problems.value -
      firstProof_min_cost_usd.value ∈ Set.Icc (342 / 100 : ℚ) (343 / 100) ∧
    proof_econ_w23_tenProblemBatchCostPerPass
      (proof_econ_w19_batchMidpointCost
        firstProof_min_cost_usd.value firstProof_max_cost_usd.value)
      firstProof_passing_problems.value -
      proof_econ_w19_batchMidpointCost
        firstProof_min_cost_usd.value firstProof_max_cost_usd.value = 411 / 2 ∧
    proof_econ_w23_tenProblemBatchCostPerPass
      firstProof_max_cost_usd.value firstProof_passing_problems.value -
      firstProof_max_cost_usd.value = 2853 / 7 ∧
    proof_econ_w23_tenProblemBatchCostPerPass
      firstProof_max_cost_usd.value firstProof_passing_problems.value -
      firstProof_max_cost_usd.value ∈ Set.Icc (4075 / 10 : ℚ) (4076 / 10) ∧
    firstProof_passing_problems.consistentWith (Set.Icc (7 : ℝ) 7) ∧
    firstProof_min_cost_usd.consistentWith (Set.Icc (8 : ℝ) 8) ∧
    firstProof_max_cost_usd.consistentWith (Set.Icc (951 : ℝ) 951) ∧
    TestablePrediction.isConsistent (alpha := Fin 1) := by
  refine ⟨?_, ?_,
          by norm_num [proof_econ_w23_tenProblemBatchCostPerPass,
               firstProof_min_cost_usd, firstProof_passing_problems],
          by simp only [proof_econ_w23_tenProblemBatchCostPerPass,
               firstProof_min_cost_usd, firstProof_passing_problems, Set.mem_Icc]
             constructor <;> norm_num,
          by norm_num [proof_econ_w23_tenProblemBatchCostPerPass,
               proof_econ_w19_batchMidpointCost, firstProof_min_cost_usd,
               firstProof_max_cost_usd, firstProof_passing_problems],
          by norm_num [proof_econ_w23_tenProblemBatchCostPerPass,
               firstProof_max_cost_usd, firstProof_passing_problems],
          by simp only [proof_econ_w23_tenProblemBatchCostPerPass,
               firstProof_max_cost_usd, firstProof_passing_problems, Set.mem_Icc]
             constructor <;> norm_num,
          ?_, ?_, ?_, proof_econ_first_proof_batch_matches_derived.2.2⟩
  · intro c p hp
    unfold proof_econ_w23_tenProblemBatchCostPerPass
    field_simp
  · intro c p hp hp1
    unfold proof_econ_w23_tenProblemBatchCostPerPass
    field_simp
    ring
  · exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [firstProof_passing_problems])
      (by norm_num [firstProof_passing_problems])
  · exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [firstProof_min_cost_usd])
      (by norm_num [firstProof_min_cost_usd])
  · exact Measurement.consistentWith_Icc _ _ _
      (by norm_num [firstProof_max_cost_usd])
      (by norm_num [firstProof_max_cost_usd])

/-! ## Inline tests (CLAUDE.md principle 6) -/

#check (firstProof_majority_solved)
#check (physproof_definitive_rate_eq_zero)
#check (physproof_indigestion_falsifier)
#check (proof_econ_pipeline_saturation_matches_derived)
#check (proof_econ_first_proof_batch_matches_derived)
#check (proof_econ_w5_digestion_bypass_and_min_cut_matches_derived)
#check (proof_econ_w5_backlog_indigestion_and_cost_matches_derived)
#check (proof_econ_w4_bottleneck_migration_and_amdahl_matches_derived)
#check (proof_econ_w4_unbounded_indigestion_and_stage_ratios_matches_derived)
#check (proof_econ_w12_bypass_saturation_above_verification_and_firstproof_rates_matches_derived)
#check (proof_econ_w12_stage_attrition_and_declarations_per_paper_matches_derived)
#check (proof_econ_w19_batchMidpointCost)
#check (proof_econ_w19_amdahl_speedup_ceiling_and_canonicalization_cap_matches_derived)
#check (proof_econ_w19_exact_one_step_backlog_and_firstproof_cost_per_pass_matches_derived)
#check (proof_econ_w23_tenProblemBatchCostPerPass)
#check (proof_econ_w23_ten_problem_amortized_cost_per_pass_matches_derived)
#check (proof_econ_w23_saturated_publication_plus_digestion_and_backlog_ratio_matches_derived)
#check (proof_econ_w27_costRangeHalfWidth)
#check (proof_econ_w27_drainHorizon)
#check (proof_econ_w27_firstproof_cost_dispersion_and_log_spread_matches_derived)
#check (proof_econ_w27_queue_drain_horizon_and_two_stage_backlog_sum_matches_derived)
#check (proof_econ_w31_drain_horizon_matches_derived)
#check (proof_econ_w31_cost_drop_matches_derived)

/-- Regression: the cheapest submission really is under ten dollars and the
    dearest really is under a thousand — Tao's slide-14 bracket, checked. -/
example :
    (firstProof_min_cost_usd.value : ℝ) < 10 ∧ (firstProof_max_cost_usd.value : ℝ) < 1000 := by
  constructor <;> norm_num [firstProof_min_cost_usd, firstProof_max_cost_usd]

/-- Regression: raising the publication capacity alone does not help either,
    while canonicalization is zero. -/
example : ∀ pub' : ℝ, (ProofEconomy.taoChain 682 682 682 pub' 0).capacity ≤ 0 :=
  fun pub' => ProofEconomy.taoChain_le_canonicalization 682 682 682 pub' 0

assert_pure_kernel proof_econ_pipeline_saturation_matches_derived
assert_pure_kernel proof_econ_first_proof_batch_matches_derived
assert_pure_kernel proof_econ_w5_digestion_bypass_and_min_cut_matches_derived
assert_pure_kernel proof_econ_w5_backlog_indigestion_and_cost_matches_derived
assert_pure_kernel proof_econ_w4_bottleneck_migration_and_amdahl_matches_derived
assert_pure_kernel proof_econ_w4_unbounded_indigestion_and_stage_ratios_matches_derived
assert_pure_kernel proof_econ_w12_bypass_saturation_above_verification_and_firstproof_rates_matches_derived
assert_pure_kernel proof_econ_w12_stage_attrition_and_declarations_per_paper_matches_derived
assert_pure_kernel proof_econ_w19_amdahl_speedup_ceiling_and_canonicalization_cap_matches_derived
assert_pure_kernel proof_econ_w19_exact_one_step_backlog_and_firstproof_cost_per_pass_matches_derived
assert_pure_kernel proof_econ_w23_ten_problem_amortized_cost_per_pass_matches_derived
assert_pure_kernel proof_econ_w23_saturated_publication_plus_digestion_and_backlog_ratio_matches_derived
assert_pure_kernel proof_econ_w27_firstproof_cost_dispersion_and_log_spread_matches_derived
assert_pure_kernel proof_econ_w27_queue_drain_horizon_and_two_stage_backlog_sum_matches_derived
assert_pure_kernel proof_econ_w31_drain_horizon_matches_derived
assert_pure_kernel proof_econ_w31_cost_drop_matches_derived

end PhysProof

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards
namespace PhysProof
assert_no_sorry firstProof_majority_solved
assert_no_sorry firstProof_cost_spread_two_orders
assert_no_sorry physproof_stage_profile_monotone
assert_no_sorry physproof_definitive_rate_eq_zero
assert_no_sorry physproof_generation_gains_absorbed
assert_no_sorry physproof_indigestion_falsifier
assert_no_sorry proof_econ_pipeline_saturation_matches_derived
assert_no_sorry proof_econ_first_proof_batch_matches_derived
assert_no_sorry proof_econ_w5_digestion_bypass_and_min_cut_matches_derived
assert_no_sorry proof_econ_w5_backlog_indigestion_and_cost_matches_derived
assert_no_sorry proof_econ_w4_bottleneck_migration_and_amdahl_matches_derived
assert_no_sorry proof_econ_w4_unbounded_indigestion_and_stage_ratios_matches_derived
assert_no_sorry proof_econ_w12_bypass_saturation_above_verification_and_firstproof_rates_matches_derived
assert_no_sorry proof_econ_w12_stage_attrition_and_declarations_per_paper_matches_derived
assert_no_sorry proof_econ_w19_amdahl_speedup_ceiling_and_canonicalization_cap_matches_derived
assert_no_sorry proof_econ_w19_exact_one_step_backlog_and_firstproof_cost_per_pass_matches_derived
assert_no_sorry proof_econ_w23_ten_problem_amortized_cost_per_pass_matches_derived
assert_no_sorry proof_econ_w23_saturated_publication_plus_digestion_and_backlog_ratio_matches_derived
assert_no_sorry proof_econ_w27_firstproof_cost_dispersion_and_log_spread_matches_derived
assert_no_sorry proof_econ_w27_queue_drain_horizon_and_two_stage_backlog_sum_matches_derived
assert_no_sorry proof_econ_w31_drain_horizon_matches_derived
assert_no_sorry proof_econ_w31_cost_drop_matches_derived
assert_pure_kernel firstProof_majority_solved
assert_pure_kernel physproof_stage_profile_monotone
assert_pure_kernel physproof_definitive_rate_eq_zero
assert_pure_kernel physproof_indigestion_falsifier
assert_pure_kernel proof_econ_pipeline_saturation_matches_derived
assert_pure_kernel proof_econ_first_proof_batch_matches_derived
assert_pure_kernel proof_econ_w5_digestion_bypass_and_min_cut_matches_derived
assert_pure_kernel proof_econ_w5_backlog_indigestion_and_cost_matches_derived
assert_pure_kernel proof_econ_w4_bottleneck_migration_and_amdahl_matches_derived
assert_pure_kernel proof_econ_w4_unbounded_indigestion_and_stage_ratios_matches_derived
assert_pure_kernel proof_econ_w12_bypass_saturation_above_verification_and_firstproof_rates_matches_derived
assert_pure_kernel proof_econ_w12_stage_attrition_and_declarations_per_paper_matches_derived
assert_pure_kernel proof_econ_w19_amdahl_speedup_ceiling_and_canonicalization_cap_matches_derived
assert_pure_kernel proof_econ_w19_exact_one_step_backlog_and_firstproof_cost_per_pass_matches_derived
assert_pure_kernel proof_econ_w23_ten_problem_amortized_cost_per_pass_matches_derived
assert_pure_kernel proof_econ_w23_saturated_publication_plus_digestion_and_backlog_ratio_matches_derived
assert_pure_kernel proof_econ_w27_firstproof_cost_dispersion_and_log_spread_matches_derived
assert_pure_kernel proof_econ_w27_queue_drain_horizon_and_two_stage_backlog_sum_matches_derived
assert_pure_kernel proof_econ_w31_drain_horizon_matches_derived
assert_pure_kernel proof_econ_w31_cost_drop_matches_derived
end PhysProof
-- ============================================================

