/- @dashboard
id: sat_hardness_test
label: Random 3-SAT Hardness Validation (the P versus NP paper's experiment)
phase: 10
difficulty: easy
blocks:
blockedBy: testable_prediction, random_sat_first_moment
witness_level: intended
domain: information_theory
desc: The empirical anchor for "The Polynomial Haystack, Compiled" (session 904). A seeded, self-tested DPLL experiment (scripts/sat-hardness.py, seed 20260910, 200 instances per cell) samples random 3-SAT in the with-replacement model that Foundations/Complexity/RandomSAT.lean formalizes and records, at n = 60 variables, the satisfiable counts and the median search cost across the clause density α = m/n. Three things are checked against theorems and one against the pre-registration: (i) the TestablePrediction — at α = 5.5 the satisfiable fraction lies in [0, 0.085], whose upper edge is the kernel-checked first-moment bound satProb 60 330 ≤ 2^60 (7/8)^330 < 0.085 (sat3FirstMomentN60Test_consistent, sat3_bound_edge_is_theorem_backed); (ii) the Popper cell — at α = 7 the expected satisfiable count over 200 instances is below 10⁻³ (sat3_expected_count_tiny), so a single satisfiable instance would have refuted the model at that level; none was seen; (iii) easy–hard–easy — the median decision count at α = 4.26 (55, 95 % CI [48, 65]) is disjoint from both α = 3.0 (11) and α = 6.0 (30), and the UNSAT side decreases monotonically 4.26 → 5.5 → 6.0 → 7.0 (sat3_easy_hard_easy_n60, sat3_unsat_side_decreases); (iv) the pre-registered search/verify ratio P4 is REFUTED on the decisions unit (65 < 768 = 3m, sat3_p4_refuted_on_decisions) and holds only on the like-for-like literal-evaluation unit, where search exceeds verification by 215×–323× (sat3_visits_ratio_bracket). The finite-size crossover α₁/₂(60) = 4.24 and the growth slope 0.078 (median decisions double every 12–14 variables) are recorded descriptively and are NOT tested against the asymptotic threshold or against P vs NP — agree_below_not_determine_growth is why. Zero sorrys, zero axioms.
relevance: Session 902 proved the unbounded verification asymmetry; the paper asks what the bounded (polynomial) version looks like in the one place it can be measured, a random-3-SAT instance family. The point of this file is not that the numbers bear on P vs NP — no finite experiment can, and the Complexity subtree proves that — but that every number the paper prints is a Measurement record with a stated uncertainty, a pinned seed and commit, a theorem-backed bound where one exists, and a named falsifier. The one theorem-backed cell is a genuine test: had the generator not sampled the Lean model, the fraction at α = 5.5 could have exceeded 0.085 and the build would be red.
diffRationale: Twenty Measurement records from one JSON run (exact counts with uncertainty 0; medians with the distribution-free order-statistic 95 % half-width rounded up to two significant figures; binomial fractions with 2σ; the k = 0 rule-of-three interval [0, 3/N] recorded as its midpoint ± half-width), one TestablePrediction whose bound edge is discharged from RandomSAT.satProb_le and first_moment_n60_alpha55, a Markov falsifier for the Popper cell, disjointness theorems by norm_num over exact rationals, and the three-line anchoring scope. Zero sorrys, zero axioms.
ref: Mitchell, Selman & Levesque, AAAI 1992; Kirkpatrick & Selman, Science 264, 1297 (1994); Franco & Paull, Discrete Appl. Math. 5, 77 (1983); Davis, Logemann & Loveland, CACM 5, 394 (1962); Cheeseman, Kanefsky & Taylor, IJCAI 1991; Selman, Mitchell & Levesque, Artif. Intell. 81, 17 (1996); Popper, The Logic of Scientific Discovery (1959); PhysProof scripts/sat-hardness.py (seed 20260910, session 904)
url: https://physproof.thisness.us/p-vs-np
links:
  - The Polynomial Haystack, Compiled (paper) | https://physproof.thisness.us/p-vs-np | paper
  - Kirkpatrick & Selman 1994, Critical behavior in the satisfiability of random Boolean expressions | https://doi.org/10.1126/science.264.5163.1297 | paper
  - Mitchell, Selman & Levesque 1992, Hard and easy distributions of SAT problems | https://cdn.aaai.org/AAAI/1992/AAAI92-071.pdf | paper
  - Davis, Logemann & Loveland 1962, A machine program for theorem-proving | https://doi.org/10.1145/368273.368557 | paper
  - Validation as Proof (methodology paper) | https://physproof.thisness.us/validation-as-proof | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-09-11
-/

/- @experiment
- name: sat3_sat_fraction_n60_a55
  display_name: "Random 3-SAT (model W), n = 60, α = 5.5 — satisfiable fraction"
  lean_def: sat3_sat_fraction_n60_a55
  value: 0.0075
  uncertainty: 0.0075
  unit: "fraction"
  theory_bound: "[0, 0.085]"
  theory_bound_name: "sat3FirstMomentN60Test_consistent — upper edge is RandomSAT.satProb 60 330 ≤ 2^60 (7/8)^330 < 0.085 (sat3_bound_edge_is_theorem_backed); the k = 0 rule-of-three interval [0, 0.015] recorded as 0.0075 ± 0.0075"
  pass: true
  reference: "PhysProof, scripts/sat-hardness.py (seed 20260910, 200 instances), session 904 (2026-09-11)"
  doi: ""
  year: 2026
  lab: "PhysProof (self-measurement)"
  witness_level: intended
- name: sat3_sat_count_n60_a55
  display_name: "Random 3-SAT (model W), n = 60, α = 5.5 — satisfiable instances of 200"
  lean_def: sat3_sat_count_n60_a55
  value: 0
  uncertainty: 0
  unit: "count"
  theory_bound: "[0, 16.81]"
  theory_bound_name: "sat3_expected_count_n60_a55_lt — the first-moment expected count 200 · 2^60 (7/8)^330 < 16.81; a count of 0 is consistent, a count above 16 would not be"
  pass: true
  reference: "PhysProof, scripts/sat-hardness.py (seed 20260910, 200 instances), session 904 (2026-09-11)"
  doi: ""
  year: 2026
  lab: "PhysProof (self-measurement)"
  witness_level: intended
- name: sat3_sat_count_n60_a70
  display_name: "Random 3-SAT (model W), n = 60, α = 7 — satisfiable instances of 200 (the Popper cell)"
  lean_def: sat3_sat_count_n60_a70
  value: 0
  uncertainty: 0
  unit: "count"
  theory_bound: "[0, 0.999]"
  theory_bound_name: "sat3_expected_count_tiny and sat3_markov_falsifier — expected count 200 · 2^60 (7/8)^420 < 10⁻³, so one satisfiable instance would refute the model at the 10⁻³ level"
  pass: true
  reference: "PhysProof, scripts/sat-hardness.py (seed 20260910, 200 instances), session 904 (2026-09-11)"
  doi: ""
  year: 2026
  lab: "PhysProof (self-measurement)"
  witness_level: intended
- name: sat3_median_decisions_n60_a30
  display_name: "Random 3-SAT (model W), n = 60, α = 3.0 — median DPLL decisions"
  lean_def: sat3_median_decisions_n60_a30
  value: 11
  uncertainty: 1
  unit: "count"
  theory_bound: "[0, 44]"
  theory_bound_name: "sat3_easy_hard_easy_n60 — the easy side lies strictly below the α = 4.26 interval's lower edge 45"
  pass: true
  reference: "PhysProof, scripts/sat-hardness.py (seed 20260910, 200 instances), session 904 (2026-09-11)"
  doi: ""
  year: 2026
  lab: "PhysProof (self-measurement)"
  witness_level: intended
- name: sat3_median_decisions_n60_a426
  display_name: "Random 3-SAT (model W), n = 60, α = 4.26 — median DPLL decisions (the hard band)"
  lean_def: sat3_median_decisions_n60_a426
  value: 55
  uncertainty: 10
  unit: "count"
  theory_bound: "[34, 2000000]"
  theory_bound_name: "sat3_easy_hard_easy_n60 — lower edge above both neighbours' upper edges (12 at α = 3.0, 33 at α = 6.0); upper edge is the per-instance decision cap 2·10⁶ (no instance was censored)"
  pass: true
  reference: "PhysProof, scripts/sat-hardness.py (seed 20260910, 200 instances), session 904 (2026-09-11)"
  doi: ""
  year: 2026
  lab: "PhysProof (self-measurement)"
  witness_level: intended
- name: sat3_median_decisions_n60_a60
  display_name: "Random 3-SAT (model W), n = 60, α = 6.0 — median DPLL decisions"
  lean_def: sat3_median_decisions_n60_a60
  value: 30
  uncertainty: 3
  unit: "count"
  theory_bound: "[13, 44]"
  theory_bound_name: "sat3_easy_hard_easy_n60 and sat3_unsat_side_harder — above the α = 3.0 interval's upper edge 12, below the α = 4.26 interval's lower edge 45"
  pass: true
  reference: "PhysProof, scripts/sat-hardness.py (seed 20260910, 200 instances), session 904 (2026-09-11)"
  doi: ""
  year: 2026
  lab: "PhysProof (self-measurement)"
  witness_level: intended
- name: sat3_median_visits_n60_a426
  display_name: "Random 3-SAT (model W), n = 60, α = 4.26 — median literal evaluations during search"
  lean_def: sat3_median_visits_n60_a426
  value: 206344
  uncertainty: 41000
  unit: "count"
  theory_bound: "[76800, 10000000]"
  theory_bound_name: "sat3_search_exceeds_verify_100x — lower edge 100 × the 3m = 768 literal evaluations that verify a certificate; the upper edge 10⁷ is a loose ceiling (about 13 000 × the verify cost) so the row is a one-sided test"
  pass: true
  reference: "PhysProof, scripts/sat-hardness.py (seed 20260910, 200 instances), session 904 (2026-09-11)"
  doi: ""
  year: 2026
  lab: "PhysProof (self-measurement)"
  witness_level: intended
- name: sat3_scaling_slope_w
  display_name: "Random 3-SAT (model W), α = 4.26, n = 20…100 — slope of log₂(median decisions) per variable"
  lean_def: sat3_scaling_slope_w
  value: 0.0778
  uncertainty: 0.0034
  unit: "ratio"
  theory_bound: "[0.0714, 0.0834]"
  theory_bound_name: "sat3_doubling_between_12_and_14 — descriptive bracket [1/14, 1/12]: the median doubles every 12–14 variables over the measured range; NOT a claim about asymptotics (Complexity.agree_below_not_determine_growth)"
  pass: true
  reference: "PhysProof, scripts/sat-hardness.py (seed 20260910, 200 instances per cell, bootstrap CI on the slope), session 904 (2026-09-11)"
  doi: ""
  year: 2026
  lab: "PhysProof (self-measurement)"
  witness_level: intended
-/

/- NARRATIVE
This module is the empirical half of "The Polynomial Haystack, Compiled". The
paper's formal half — `Foundations/Complexity/` — defines P and NP over Mathlib's
multi-stack machines, proves P ⊆ NP, counts the 2^k certificates of the bounded
haystack, proves that every polynomial is eventually below 2^n and that finitely
many data points cannot separate the two growth laws, and proves the random-3-SAT
first-moment bound satProb n m ≤ 2^n (7/8)^m with its threshold constant
log 2 / log(8/7) bracketed in (5.19, 5.20). This module records what one seeded
experiment on one laptop saw when it sampled that model, and says exactly which
of those numbers a theorem touches.

THE EXPERIMENT. `scripts/sat-hardness.py` (seed 20260910, pure Python, self-tested
against brute force on 300 small instances) samples random 3-SAT in two models:
model W, three independent uniform literals per clause — the Lean model — and
model D, three distinct variables with random signs, the literature's model. For
each cell (model, n, α) it generates 200 instances with m = ⌊αn⌋ clauses, runs a
DPLL solver (unit propagation, pure-literal elimination, branch on the most
frequent unassigned variable) with a decision cap of 2·10⁶, and verifies every
satisfying assignment it returns. It records the satisfiable count, the medians of
decisions, propagations and literal evaluations ("visits") with distribution-free
95 % confidence intervals on the median, and the verification cost. Only model W
reaches this file; model D feeds the paper's literature-comparison figure.

FOUR PRE-REGISTERED PREDICTIONS, written in the script's docstring before the run.
P1, easy–hard–easy: for n ≥ 30 the median decision count at α = 4.26 exceeds the
counts at α = 3.0 and α = 6.0. Confirmed; at n = 60 the intervals are disjoint
(`sat3_easy_hard_easy_n60`) and the UNSAT side descends monotonically through
α = 5.5, 6.0, 7.0 (`sat3_unsat_side_decreases`). P2, the theorem-backed cell: the
satisfiable fraction at (n = 60, α = 5.5) lies in [0, 0.085], the upper edge being
the kernel-checked bound 2^60 (7/8)^330 < 0.085. Confirmed: zero of 200
(`sat3FirstMomentN60Test_consistent`). P3, the Popper cell: at (n = 60, α = 7) the
expected number of satisfiable instances among 200 is below 10⁻³
(`sat3_expected_count_tiny`), so one satisfiable instance would have refuted the
generator's model-exactness at that level. None was seen
(`sat3_popper_cell_observed_zero`). P4, the search/verify ratio: search cost at
n = 60 was predicted to exceed verification cost by 100× on the decisions and
propagations units. REFUTED: the median decision count 55 (CI [48, 65]) is below
the 768 literal evaluations that verify a certificate (`sat3_p4_refuted_on_decisions`),
and the propagation median 974 is barely above it. The prediction had compared a
count of branch nodes with a count of literal evaluations — different units. On
the like-for-like unit, literal evaluations during search against literal
evaluations during verification, search exceeds verification by between 215× and
323× (`sat3_visits_ratio_bracket`). This unit was added after a pilot and before
the full run, and is reported as descriptive, not as a confirmed prediction.

UNCERTAINTY CONVENTIONS. Exact counts carry `uncertainty := 0` and say "count".
Medians carry the distribution-free order-statistic 95 % interval (ranks
⌊(N − 1.96√N)/2⌋ and N minus that plus one, N = 200 → [86, 115]), recorded as the
larger distance from the median, rounded UP to two significant figures. Binomial
fractions k/N carry 2√(p̂(1 − p̂)/N) rounded up to two significant figures. A k = 0
cell's rule-of-three interval [0, 3/N] = [0, 0.015] is recorded as its midpoint
± half-width, 0.0075 ± 0.0075, so that the recorded interval IS the interval; the
point estimate 0 is recorded separately as an exact count. Crossovers α₁/₂(n) are
the linear interpolation between the last grid point with fraction above ½ and
the first below, with the half-width reaching to the farther bracket end. Every
quantity is a count or a ratio of counts, hence `Dimension.dimensionless`.

FINITE SIZE, SAID PLAINLY. The crossover drifts downward with n — 4.58 at n = 20,
4.24 at n = 60, 4.25 at n = 100 (`sat3_crossover_drifts_down`,
`sat3_crossover_flattens`) — as Kirkpatrick and Selman's finite-size scaling
predicts, from above. It is NOT compared with the asymptotic bracket
[3.52, 4.4898] or with the cavity value 4.2667: those numbers belong to the
distinct-variable model and to the limit n → ∞, and a consistency theorem
between a finite crossover and an asymptotic bracket would be a fabricated test.
The growth slope 0.078 per variable (doubling every 12–14 variables,
`sat3_doubling_between_12_and_14`) describes n = 20…100 under one solver; it says
nothing about n → ∞ — `agree_below_not_determine_growth` proves that no finite
table can.

FALSIFIERS. `sat3_falsifies_no_peak` is Popper's form: any theory implying that
the α = 4.26 median does not exceed the α = 3.0 median is refuted by the record.
`sat3_markov_falsifier` bounds, by Markov's inequality, the probability of seeing
k or more satisfiable instances at α = 7 by 10⁻³/k. The refutation in the other
direction is a rerun with the same seed: the script is deterministic, and a run
that produces different counts refutes the record's provenance, not the model.

HONEST SCOPE, three times. First: nothing here bears on P vs NP; the paper's
Complexity theorems say why, and `satHardnessAnchoringScope` says so on the
record. Second: one solver, one machine, one seed, n ≤ 100 — "search cost" means
this DPLL's cost, not the complexity of the problem. Third: the with-replacement
model W is the one the theorems are about; its crossover is not the literature's
threshold, and no theorem here pretends otherwise.
-/

/- PLAIN
Think of a jar of 60 coins that must be flipped to satisfy a list of rules, each rule saying "at least one of these three coins must land my way". With few rules almost any arrangement works and the search is over in a moment; with very many rules the first few contradictions prove no arrangement exists, and that is quick too. In between — about 4.3 rules per coin — the puzzle is balanced on a knife-edge and the search takes longest. This file writes down what one program measured on that knife-edge, with error bars, and checks the one number a theorem can reach: with 5.5 rules per coin, fewer than 8.5 % of puzzles can be solvable, and the program found none. Checking a proposed arrangement is 768 coin-looks; finding one took the search a few hundred times more looks.
confidence: 80
breaks: "Knife-edge" suggests a sharp line at a fixed density, but for 60 coins the edge is a band a few tenths wide and it moves as the jar grows; and "a few hundred times more looks" is this one search program on this one laptop, not a law — a different program moves the number, and no number of coins measured here says anything about the unbounded question the paper is about.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="8" y1="66" x2="74" y2="66" stroke="var(--text3)"/>
  <line x1="8" y1="66" x2="8" y2="12" stroke="var(--text3)"/>
  <path d="M10 60 C 22 58, 30 50, 36 28 C 40 16, 44 16, 48 30 C 54 48, 62 56, 72 60" stroke="var(--amber)" stroke-width="2"/>
  <line x1="42" y1="66" x2="42" y2="14" stroke="var(--red)" stroke-dasharray="2 2"/>
  <circle cx="42" cy="20" r="2.2" fill="var(--red)" stroke="var(--red)"/>
  <rect x="58" y="22" width="12" height="6" stroke="var(--green)" fill="none"/>
  <text x="59" y="27" font-size="4.5" fill="var(--green)" stroke="none">≤ 8.5%</text>
  <text x="10" y="76" font-size="5.5" fill="var(--text3)" stroke="none">easy</text>
  <text x="36" y="76" font-size="5.5" fill="var(--red)" stroke="none">hard</text>
  <text x="62" y="76" font-size="5.5" fill="var(--text3)" stroke="none">easy</text>
  <text x="3" y="10" font-size="5" fill="var(--text3)" stroke="none">cost</text>
</svg>
-/

/- REFERENCES
PAPER: Mitchell, D., Selman, B., Levesque, H. — "Hard and easy distributions of SAT problems" (1992)
  url: https://cdn.aaai.org/AAAI/1992/AAAI92-071.pdf
  cited_by: sat3_easy_hard_easy_n60, sat3_falsifies_no_peak
  "The easy–hard–easy pattern in random 3-SAT, with the hardest instances near 4.3 clauses per variable; the pattern this file's α-sweep at n = 60 reproduces."

PAPER: Kirkpatrick, S., Selman, B. — "Critical behavior in the satisfiability of random Boolean expressions" (1994)
  url: https://doi.org/10.1126/science.264.5163.1297
  doi: 10.1126/science.264.5163.1297
  cited_by: sat3_crossover_drifts_down, sat3_crossover_flattens
  "Finite-size scaling of the satisfiability transition: the crossover approaches the threshold from above as n grows, which is what the recorded crossovers 4.58 → 4.24 → 4.25 show; the reason no finite crossover is compared with the asymptotic bracket."

PAPER: Franco, J., Paull, M. — "Probabilistic analysis of the Davis Putnam procedure for solving the satisfiability problem" (1983)
  url: https://doi.org/10.1016/0166-218X(83)90017-3
  doi: 10.1016/0166-218X(83)90017-3
  cited_by: sat3FirstMomentN60Test_consistent, sat3_bound_edge_is_theorem_backed
  "The first-moment argument — expected number of satisfying assignments 2^n (7/8)^m — that RandomSAT.satProb_le formalizes and this file's TestablePrediction tests at n = 60."

PAPER: Davis, M., Logemann, G., Loveland, D. — "A machine program for theorem-proving" (1962)
  url: https://doi.org/10.1145/368273.368557
  doi: 10.1145/368273.368557
  cited_by: sat3_median_decisions_n60_a426, sat3_search_exceeds_verify_100x
  "The DPLL procedure — unit propagation, pure-literal elimination, splitting — that scripts/sat-hardness.py implements; 'decisions' are its splitting steps."

PAPER: Cheeseman, P., Kanefsky, B., Taylor, W. M. — "Where the really hard problems are" (1991)
  url: https://www.ijcai.org/Proceedings/91-1/Papers/052.pdf
  cited_by: sat3_easy_hard_easy_n60
  "The observation that the hardest instances of NP-complete problems cluster at a phase boundary of an order parameter; the frame in which easy–hard–easy is read."

PAPER: Selman, B., Mitchell, D. G., Levesque, H. J. — "Generating hard satisfiability problems" (1996)
  url: https://doi.org/10.1016/0004-3702(95)00045-3
  doi: 10.1016/0004-3702(95)00045-3
  cited_by: sat3_scaling_slope_w, sat3_doubling_between_12_and_14
  "Exponential growth of DPLL cost with n at the threshold density; this file's doubling-every-12–14-variables slope is one solver's instance of it over n = 20…100."

TEXTBOOK: Popper, K. — "The Logic of Scientific Discovery" (1959)
  url: https://doi.org/10.4324/9780203994627
  doi: 10.4324/9780203994627
  cited_by: sat3_falsifies_no_peak, sat3_markov_falsifier
  "Falsifiability as the mark of an empirical claim; the two falsifier theorems are stated in its form."

PAPER: PhysProof — "scripts/sat-hardness.py, seed 20260910, .sat-hardness.json (session 904)" (2026)
  url: https://physproof.thisness.us/p-vs-np
  cited_by: sat3_sat_fraction_n60_a55, sat3_sat_count_n60_a70, sat3_median_decisions_n60_a426, sat3_median_visits_n60_a426, sat3_alpha_half_n60, sat3_scaling_slope_w, satHardnessAnchoringScope
  "The instrument: a pure-Python DPLL with a self-test (--self-test: determinism, brute-force agreement on 300 instances, verifier cost = 3m), 241 cells, 625 s wall on an arm64 laptop; every Measurement here is read from its summary_pins block, and a rerun with the same seed reproduces the summary byte for byte."
-/

import PhysProof.Validation.TestablePrediction
import PhysProof.Validation.Consistency
import PhysProof.Foundations.Complexity.RandomSAT
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

/-!
# PhysProof.Validation.SATHardnessTest

Empirical anchor for *The Polynomial Haystack, Compiled* (`Papers/p-vs-np/`),
the session-904 paper on P versus NP as the polynomial-budget form of the
verification asymmetry. Every record here is read from one run of
`scripts/sat-hardness.py` (seed 20260910; `.sat-hardness.json`, block
`summary_pins`; report `reports/sat-hardness-20260911.md`). Model W only — the
with-replacement model that `Foundations/Complexity/RandomSAT.lean` formalizes.

## Units and uncertainties

Every number is a count of instances, decisions or literal evaluations, or a
ratio of such counts (a fraction, a clause density, a slope of log₂ counts per
variable). All are dimensionless, so every `Measurement` carries
`Dimension.dimensionless` (`-- dimensionless-by-design`).

* exact counts: `uncertainty := 0`, "count" in the name;
* medians: value = the sample median; uncertainty = the larger distance from the
  median to the ends of the distribution-free order-statistic 95 % interval
  (N = 200 → ranks 86 and 115), rounded UP to two significant figures;
* binomial fractions k/N: 2√(p̂(1 − p̂)/N), rounded up to two significant figures;
* k = 0 fractions: the rule-of-three interval [0, 3/N] recorded as its midpoint
  ± half-width (0.0075 ± 0.0075), so the recorded interval is the interval;
* crossovers: linear interpolation across the grid step that straddles ½, with
  the uncertainty reaching the farther end of that step, rounded up;
* the scaling slope: least-squares slope of log₂(median decisions) against n
  over n ∈ {20, 30, 40, 50, 60, 70, 80, 100} at α = 4.26, with a 2000-sample
  bootstrap 95 % interval over the per-cell decision samples.

## What is tested and what is described

Tested against a theorem: the α = 5.5 fraction (TestablePrediction; the bound
edge is `RandomSAT.satProb_le` + `RandomSAT.first_moment_n60_alpha55`) and the
α = 7 Popper cell (`RandomSAT.first_moment_n60_alpha7`, Markov). Tested against
the pre-registration: easy–hard–easy (confirmed) and the search/verify ratio P4
(refuted on the decisions unit; the like-for-like unit added after the pilot is
descriptive). Described only: the crossovers and the growth slope. Nothing here
is evidence about P vs NP; `satHardnessAnchoringScope` says so on the record.

## Self-measurement provenance

`doi := ""` and a `source` naming the script, seed, cell size and session, the
`ProofEconomyTest.lean` / `VericodingTest.lean` idiom. A rerun with the same seed
reproduces `summary_pins` byte for byte (the script's `--self-test` checks
determinism); the numbers are pinned to the run recorded in
`.sat-hardness.json`.
-/

namespace PhysProof

open PhysProof.RandomSAT

/-! ## A. The provenance string, once -/

/-- The instrument, the seed and the cell size, shared by every record below. -/
def sat3_source : String :=
  "PhysProof scripts/sat-hardness.py, seed 20260910, model W (with replacement), n = 60, 200 instances per cell, DPLL with unit propagation and pure-literal elimination, decision cap 2·10⁶ (no instance censored); session 904, 2026-09-11; .sat-hardness.json summary_pins"

/-- Literal evaluations needed to verify a certificate of an `m`-clause 3-SAT formula
    in the worst case: three per clause. The script's verifier counts exactly this
    (`--self-test` checks `verify cost = 3m` on a satisfying assignment). -/
def sat3_verifyCost (m : ℕ) : ℕ := 3 * m

/-! ## B. Exact counts — satisfiable instances per cell (`uncertainty := 0`) -/

/-- **α = 3.0 (m = 180): 200 of 200 satisfiable.** Exact count. -/
def sat3_sat_count_n60_a30 : Measurement where
  experimentName := "random 3-SAT model W, n = 60, α = 3.0: satisfiable count of 200"
  source := sat3_source
  doi := ""
  year := 2026
  value := 200
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless  -- dimensionless-by-design: a count

/-- **α = 4.26 (m = 256): 94 of 200 satisfiable.** Exact count; the cell whose
    fraction straddles ½ (`sat3_a426_straddles_half`). -/
def sat3_sat_count_n60_a426 : Measurement where
  experimentName := "random 3-SAT model W, n = 60, α = 4.26: satisfiable count of 200"
  source := sat3_source
  doi := ""
  year := 2026
  value := 94
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless  -- dimensionless-by-design: a count

/-- **α = 5.5 (m = 330): 0 of 200 satisfiable.** Exact count; the theorem-backed
    cell — the first-moment bound puts the expected count below 16.81
    (`sat3_expected_count_n60_a55_lt`). -/
def sat3_sat_count_n60_a55 : Measurement where
  experimentName := "random 3-SAT model W, n = 60, α = 5.5: satisfiable count of 200"
  source := sat3_source
  doi := ""
  year := 2026
  value := 0
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless  -- dimensionless-by-design: a count

/-- **α = 6.0 (m = 360): 0 of 200 satisfiable.** Exact count. -/
def sat3_sat_count_n60_a60 : Measurement where
  experimentName := "random 3-SAT model W, n = 60, α = 6.0: satisfiable count of 200"
  source := sat3_source
  doi := ""
  year := 2026
  value := 0
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless  -- dimensionless-by-design: a count

/-- **α = 7.0 (m = 420): 0 of 200 satisfiable — the Popper cell.** Exact count.
    Under the model the expected count is below 10⁻³ (`sat3_expected_count_tiny`);
    a single satisfiable instance would have refuted the generator's
    model-exactness at that level. -/
def sat3_sat_count_n60_a70 : Measurement where
  experimentName := "random 3-SAT model W, n = 60, α = 7.0: satisfiable count of 200 (Popper cell)"
  source := sat3_source
  doi := ""
  year := 2026
  value := 0
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless  -- dimensionless-by-design: a count

/-! ## C. Binomial fractions -/

/-- **α = 4.26: satisfiable fraction 0.47 ± 0.071** (94/200; 2σ = 2√(0.47·0.53/200)
    = 0.0706, rounded up). -/
def sat3_sat_fraction_n60_a426 : Measurement where
  experimentName := "random 3-SAT model W, n = 60, α = 4.26: satisfiable fraction"
  source := sat3_source
  doi := ""
  year := 2026
  value := 47 / 100
  uncertainty := 71 / 1000
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless  -- dimensionless-by-design: a fraction

/-- **α = 5.5: satisfiable fraction, rule-of-three interval [0, 0.015] recorded as
    0.0075 ± 0.0075.** The point estimate is 0 (see `sat3_sat_count_n60_a55`); the
    recorded interval is the 95 % upper-bound interval for a 0-of-200 cell. The
    TestablePrediction below compares this interval with the theorem-backed bound
    [0, 0.085]. -/
def sat3_sat_fraction_n60_a55 : Measurement where
  experimentName := "random 3-SAT model W, n = 60, α = 5.5: satisfiable fraction (rule-of-three interval)"
  source := sat3_source
  doi := ""
  year := 2026
  value := 3 / 400
  uncertainty := 3 / 400
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless  -- dimensionless-by-design: a fraction

/-! ## D. Median search cost — DPLL decisions (branch nodes) -/

/-- **α = 3.0: median decisions 11, 95 % CI [11, 12].** -/
def sat3_median_decisions_n60_a30 : Measurement where
  experimentName := "random 3-SAT model W, n = 60, α = 3.0: median DPLL decisions"
  source := sat3_source
  doi := ""
  year := 2026
  value := 11
  uncertainty := 1
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless  -- dimensionless-by-design: a count

/-- **α = 4.26: median decisions 55, 95 % CI [48, 65].** The hard band. -/
def sat3_median_decisions_n60_a426 : Measurement where
  experimentName := "random 3-SAT model W, n = 60, α = 4.26: median DPLL decisions"
  source := sat3_source
  doi := ""
  year := 2026
  value := 55
  uncertainty := 10
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless  -- dimensionless-by-design: a count

/-- **α = 5.5: median decisions 39, 95 % CI [35, 42].** -/
def sat3_median_decisions_n60_a55 : Measurement where
  experimentName := "random 3-SAT model W, n = 60, α = 5.5: median DPLL decisions"
  source := sat3_source
  doi := ""
  year := 2026
  value := 39
  uncertainty := 4
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless  -- dimensionless-by-design: a count

/-- **α = 6.0: median decisions 30, 95 % CI [27, 32].** -/
def sat3_median_decisions_n60_a60 : Measurement where
  experimentName := "random 3-SAT model W, n = 60, α = 6.0: median DPLL decisions"
  source := sat3_source
  doi := ""
  year := 2026
  value := 30
  uncertainty := 3
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless  -- dimensionless-by-design: a count

/-- **α = 7.0: median decisions 20, 95 % CI [19, 21].** -/
def sat3_median_decisions_n60_a70 : Measurement where
  experimentName := "random 3-SAT model W, n = 60, α = 7.0: median DPLL decisions"
  source := sat3_source
  doi := ""
  year := 2026
  value := 20
  uncertainty := 1
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless  -- dimensionless-by-design: a count

/-! ## E. Median search cost — literal evaluations ("visits"), the like-for-like unit -/

/-- **α = 3.0: median literal evaluations 26 836.5, 95 % CI [26 356, 27 694].** -/
def sat3_median_visits_n60_a30 : Measurement where
  experimentName := "random 3-SAT model W, n = 60, α = 3.0: median literal evaluations during search"
  source := sat3_source
  doi := ""
  year := 2026
  value := 53673 / 2
  uncertainty := 860
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless  -- dimensionless-by-design: a count

/-- **α = 4.26: median literal evaluations 206 344, 95 % CI [180 237, 246 910].**
    Against the 768 literal evaluations that verify a certificate of a 256-clause
    formula, search exceeds verification by 215×–323× (`sat3_visits_ratio_bracket`). -/
def sat3_median_visits_n60_a426 : Measurement where
  experimentName := "random 3-SAT model W, n = 60, α = 4.26: median literal evaluations during search"
  source := sat3_source
  doi := ""
  year := 2026
  value := 206344
  uncertainty := 41000
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless  -- dimensionless-by-design: a count

/-- **α = 6.0: median literal evaluations 139 789.5, 95 % CI [128 757, 151 662].** -/
def sat3_median_visits_n60_a60 : Measurement where
  experimentName := "random 3-SAT model W, n = 60, α = 6.0: median literal evaluations during search"
  source := sat3_source
  doi := ""
  year := 2026
  value := 279579 / 2
  uncertainty := 12000
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless  -- dimensionless-by-design: a count

/-- **α = 4.26: median unit propagations 974, 95 % CI [815, 1174].** Recorded because
    the pre-registered P4 named this unit; it sits barely above the verify cost 768. -/
def sat3_median_propagations_n60_a426 : Measurement where
  experimentName := "random 3-SAT model W, n = 60, α = 4.26: median unit propagations during search"
  source := sat3_source
  doi := ""
  year := 2026
  value := 974
  uncertainty := 200
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless  -- dimensionless-by-design: a count

/-! ## F. Descriptive records — crossovers and the growth slope -/

/-- **Crossover α₁/₂ at n = 20: 4.582 ± 0.082** (grid step [4.5, 4.6]; fractions 0.545
    and 0.49). Recorded to exhibit finite-size drift; not a threshold estimate. -/
def sat3_alpha_half_n20 : Measurement where
  experimentName := "random 3-SAT model W, n = 20: clause density at which the satisfiable fraction crosses 1/2"
  source := sat3_source
  doi := ""
  year := 2026
  value := 252 / 55
  uncertainty := 82 / 1000
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless  -- dimensionless-by-design: a clause density m/n

/-- **Crossover α₁/₂ at n = 60: 4.2375 ± 0.038** (grid step [4.2, 4.26]; fractions 0.55
    and 0.47). Recorded descriptively; NOT compared with the asymptotic bracket or the
    cavity value, which belong to another model and to n → ∞. -/
def sat3_alpha_half_n60 : Measurement where
  experimentName := "random 3-SAT model W, n = 60: clause density at which the satisfiable fraction crosses 1/2"
  source := sat3_source
  doi := ""
  year := 2026
  value := 339 / 80
  uncertainty := 38 / 1000
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless  -- dimensionless-by-design: a clause density m/n

/-- **Crossover α₁/₂ at n = 100: 4.2525 ± 0.053** (grid step [4.2, 4.26]; fractions 0.605
    and 0.485). -/
def sat3_alpha_half_n100 : Measurement where
  experimentName := "random 3-SAT model W, n = 100: clause density at which the satisfiable fraction crosses 1/2"
  source := sat3_source
  doi := ""
  year := 2026
  value := 1701 / 400
  uncertainty := 53 / 1000
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless  -- dimensionless-by-design: a clause density m/n

/-- **Growth slope at α = 4.26: 0.0778 ± 0.0034 per variable** — the least-squares
    slope of log₂(median decisions) against n over n = 20…100, bootstrap 95 % CI
    [0.0744, 0.0808]. The median doubles every 1/0.0778 ≈ 12.8 variables. One
    solver, one range; no asymptotic content (`Complexity.agree_below_not_determine_growth`). -/
def sat3_scaling_slope_w : Measurement where
  experimentName := "random 3-SAT model W, α = 4.26, n = 20…100: slope of log₂(median decisions) per variable"
  source := sat3_source
  doi := ""
  year := 2026
  value := 389 / 5000
  uncertainty := 17 / 5000
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless  -- dimensionless-by-design: log₂ of a count, per variable

/-! ## G. The theorem-backed cell — a TestablePrediction -/

/-- The test type: the α = 5.5 satisfiable fraction against the kernel-checked
    first-moment bound. -/
inductive Sat3FirstMomentN60Test : Type

/-- TestablePrediction: at n = 60, m = 330 the satisfiable fraction must lie in
    [0, 0.085]. The lower edge 0 is a construction floor (fractions are
    non-negative); the upper edge is `RandomSAT.satProb 60 330 ≤ 2^60 (7/8)^330 < 0.085`
    (`sat3_bound_edge_is_theorem_backed`). The bound is independent of the
    measurement's own interval and is discriminating: a fraction of 0.2 fails it
    (see the inline test). -/
noncomputable instance : TestablePrediction Sat3FirstMomentN60Test where
  theoreticalBound := Set.Icc (0 : ℝ) (85 / 1000)
  measurement := sat3_sat_fraction_n60_a55

/-- **P2, confirmed:** the rule-of-three interval [0, 0.015] lies inside [0, 0.085]. -/
theorem sat3FirstMomentN60Test_consistent :
    TestablePrediction.isConsistent (alpha := Sat3FirstMomentN60Test) := by
  change sat3_sat_fraction_n60_a55.consistentWith (Set.Icc (0 : ℝ) (85 / 1000))
  apply Measurement.consistentWith_Icc
  · norm_num [sat3_sat_fraction_n60_a55]
  · norm_num [sat3_sat_fraction_n60_a55]

/-- **The bound's upper edge is a theorem, not a choice.** The satisfiable
    probability of the with-replacement model at (n, m) = (60, 330) is at most
    2^60 (7/8)^330 (`RandomSAT.satProb_le`), which `norm_num` evaluates below 0.085
    (`RandomSAT.first_moment_n60_alpha55`). -/
theorem sat3_bound_edge_is_theorem_backed : satProb 60 330 ≤ 85 / 1000 :=
  le_trans (satProb_le 60 330 (by norm_num)) (le_of_lt first_moment_n60_alpha55)

-- Lean's default `exponentiation.threshold` (256) stops `norm_num` from evaluating
-- 7^330; raising it lifts a guard on numeral evaluation and assumes nothing.
set_option exponentiation.threshold 1000 in
/-- The expected satisfiable count among 200 instances at α = 5.5 is below 16.81 —
    the first-moment bound times the cell size; a count of 0 is consistent with it. -/
theorem sat3_expected_count_n60_a55_lt :
    200 * ((2 : ℚ) ^ 60 * (7 / 8 : ℚ) ^ 330) < 1681 / 100 := by
  norm_num

/-! ## H. The Popper cell -/

/-- The expected number of satisfiable instances among 200 at (n, m) = (60, 420),
    under the first-moment bound. -/
def sat3_expected_sat_count_n60_a70 : ℚ := 200 * ((2 : ℚ) ^ 60 * (7 / 8 : ℚ) ^ 420)

/-- **P3, the pre-registered Popper cell:** the expected count is below 10⁻³
    (`RandomSAT.first_moment_n60_alpha7`). -/
theorem sat3_expected_count_tiny : sat3_expected_sat_count_n60_a70 < 1 / 1000 := by
  unfold sat3_expected_sat_count_n60_a70
  exact first_moment_n60_alpha7

/-- **Markov's inequality, applied:** for any k ≥ 1 the probability of observing k
    or more satisfiable instances at α = 7 is at most E/k < 10⁻³/k. Markov's
    inequality itself is cited, not formalized; the arithmetic is. -/
theorem sat3_markov_falsifier (k : ℕ) (hk : 1 ≤ k) :
    sat3_expected_sat_count_n60_a70 / k < 1 / 1000 := by
  have hE : 0 ≤ sat3_expected_sat_count_n60_a70 := by
    unfold sat3_expected_sat_count_n60_a70
    positivity
  have hk' : (1 : ℚ) ≤ k := by exact_mod_cast hk
  exact lt_of_le_of_lt (div_le_self hE hk') sat3_expected_count_tiny

/-- **Observed:** zero satisfiable instances at the Popper cell. -/
theorem sat3_popper_cell_observed_zero : sat3_sat_count_n60_a70.value = 0 := rfl

/-! ## I. Easy–hard–easy (P1, confirmed) -/

/-- **P1 at n = 60:** the α = 4.26 median-decision interval [45, 65] is disjoint from
    the α = 3.0 interval [10, 12] and from the α = 6.0 interval [27, 33]. -/
theorem sat3_easy_hard_easy_n60 :
    sat3_median_decisions_n60_a30.disjointFrom sat3_median_decisions_n60_a426 ∧
    sat3_median_decisions_n60_a60.disjointFrom sat3_median_decisions_n60_a426 :=
  ⟨Measurement.disjointFrom_of_upper_lt_lower _ _
      (by norm_num [sat3_median_decisions_n60_a30, sat3_median_decisions_n60_a426]),
   Measurement.disjointFrom_of_upper_lt_lower _ _
      (by norm_num [sat3_median_decisions_n60_a60, sat3_median_decisions_n60_a426])⟩

/-- **The UNSAT side is harder than the SAT side:** at α = 6.0 every instance is
    unsatisfiable and DPLL must exhaust the tree — the interval [27, 33] lies above
    the α = 3.0 interval [10, 12]. -/
theorem sat3_unsat_side_harder :
    sat3_median_decisions_n60_a30.disjointFrom sat3_median_decisions_n60_a60 :=
  Measurement.disjointFrom_of_upper_lt_lower _ _
    (by norm_num [sat3_median_decisions_n60_a30, sat3_median_decisions_n60_a60])

/-- **The UNSAT side descends monotonically:** 4.26 → 5.5 → 6.0 → 7.0 gives
    pairwise-disjoint, decreasing median-decision intervals [45, 65] > [35, 43] >
    [27, 33] > [19, 21]. More clauses make refutation cheaper. -/
theorem sat3_unsat_side_decreases :
    sat3_median_decisions_n60_a55.disjointFrom sat3_median_decisions_n60_a426 ∧
    sat3_median_decisions_n60_a60.disjointFrom sat3_median_decisions_n60_a55 ∧
    sat3_median_decisions_n60_a70.disjointFrom sat3_median_decisions_n60_a60 :=
  ⟨Measurement.disjointFrom_of_upper_lt_lower _ _
      (by norm_num [sat3_median_decisions_n60_a55, sat3_median_decisions_n60_a426]),
   Measurement.disjointFrom_of_upper_lt_lower _ _
      (by norm_num [sat3_median_decisions_n60_a60, sat3_median_decisions_n60_a55]),
   Measurement.disjointFrom_of_upper_lt_lower _ _
      (by norm_num [sat3_median_decisions_n60_a70, sat3_median_decisions_n60_a60])⟩

/-- **Easy–hard–easy on the like-for-like unit too:** literal evaluations at α = 4.26
    ([165 344, 247 344]) lie above both α = 3.0 ([25 976.5, 27 696.5]) and α = 6.0
    ([127 789.5, 151 789.5]). -/
theorem sat3_easy_hard_easy_visits_n60 :
    sat3_median_visits_n60_a30.disjointFrom sat3_median_visits_n60_a426 ∧
    sat3_median_visits_n60_a60.disjointFrom sat3_median_visits_n60_a426 :=
  ⟨Measurement.disjointFrom_of_upper_lt_lower _ _
      (by norm_num [sat3_median_visits_n60_a30, sat3_median_visits_n60_a426]),
   Measurement.disjointFrom_of_upper_lt_lower _ _
      (by norm_num [sat3_median_visits_n60_a60, sat3_median_visits_n60_a426])⟩

/-- **Popper's form:** any theory implying that the α = 4.26 median does not exceed
    the α = 3.0 median is refuted by the record (55 > 11). -/
theorem sat3_falsifies_no_peak (T : Prop)
    (hT : T → sat3_median_decisions_n60_a426.value ≤ sat3_median_decisions_n60_a30.value) :
    ¬ T := fun t => by
  have h := hT t
  norm_num [sat3_median_decisions_n60_a426, sat3_median_decisions_n60_a30] at h

/-- The α = 4.26 cell is the crossover cell: its 2σ fraction interval [0.399, 0.541]
    contains ½. -/
theorem sat3_a426_straddles_half : (1 / 2 : ℝ) ∈ sat3_sat_fraction_n60_a426.interval := by
  simp only [Measurement.interval, Set.mem_Icc, sat3_sat_fraction_n60_a426]
  norm_num

/-! ## J. Search against verification (P4 refuted as registered; like-for-like descriptive) -/

/-- Verifying a certificate of the 256-clause formula costs 768 literal evaluations. -/
theorem sat3_verify_n60_a426 : sat3_verifyCost 256 = 768 := rfl

/-- **P4 as pre-registered is REFUTED on the decisions unit:** the whole
    median-decision interval [45, 65] lies below the 768 literal evaluations of one
    verification, let alone 100× that. The registered comparison mixed units. -/
theorem sat3_p4_refuted_on_decisions :
    sat3_median_decisions_n60_a426.value + sat3_median_decisions_n60_a426.uncertainty <
      (sat3_verifyCost 256 : ℚ) := by
  norm_num [sat3_median_decisions_n60_a426, sat3_verifyCost]

/-- **P4 is refuted on the propagations unit as well:** the propagation interval
    [774, 1174] is below 100 × 768. -/
theorem sat3_p4_refuted_on_propagations :
    sat3_median_propagations_n60_a426.value + sat3_median_propagations_n60_a426.uncertainty <
      100 * (sat3_verifyCost 256 : ℚ) := by
  norm_num [sat3_median_propagations_n60_a426, sat3_verifyCost]

/-- **Like-for-like:** literal evaluations during search exceed 100 × the literal
    evaluations of one verification — the lower edge 165 344 of the search interval
    is above 76 800. -/
theorem sat3_search_exceeds_verify_100x :
    100 * (sat3_verifyCost 256 : ℚ) <
      sat3_median_visits_n60_a426.value - sat3_median_visits_n60_a426.uncertainty := by
  norm_num [sat3_median_visits_n60_a426, sat3_verifyCost]

/-- **The like-for-like ratio, bracketed:** between 215× and 323× at n = 60, α = 4.26,
    for this solver. -/
theorem sat3_visits_ratio_bracket :
    (215 : ℚ) < (sat3_median_visits_n60_a426.value - sat3_median_visits_n60_a426.uncertainty) /
        sat3_verifyCost 256 ∧
    (sat3_median_visits_n60_a426.value + sat3_median_visits_n60_a426.uncertainty) /
        sat3_verifyCost 256 < 323 := by
  constructor <;> norm_num [sat3_median_visits_n60_a426, sat3_verifyCost]

/-! ## K. Finite-size drift and growth, described -/

/-- **The crossover drifts down with n:** the n = 60 interval [4.1995, 4.2755] lies
    below the n = 20 interval [4.4998, 4.6638] — Kirkpatrick–Selman finite-size
    scaling, from above. -/
theorem sat3_crossover_drifts_down :
    sat3_alpha_half_n60.disjointFrom sat3_alpha_half_n20 :=
  Measurement.disjointFrom_of_upper_lt_lower _ _
    (by norm_num [sat3_alpha_half_n60, sat3_alpha_half_n20])

/-- **…and flattens:** the n = 60 central value 4.2375 lies inside the n = 100
    interval [4.1995, 4.3055]. -/
theorem sat3_crossover_flattens :
    (sat3_alpha_half_n60.value : ℝ) ∈ sat3_alpha_half_n100.interval := by
  simp only [Measurement.interval, Set.mem_Icc, sat3_alpha_half_n60, sat3_alpha_half_n100]
  norm_num

/-- **The slope is positive with margin:** the whole interval [0.0744, 0.0812] lies
    above 0 — the median cost grows exponentially in n over the measured range. -/
theorem sat3_slope_positive :
    0 < (sat3_scaling_slope_w.value : ℝ) - sat3_scaling_slope_w.uncertainty := by
  norm_num [sat3_scaling_slope_w]

/-- **Doubling every 12–14 variables:** the slope interval lies inside [1/14, 1/12].
    Descriptive of n = 20…100 under one solver; not a claim about n → ∞. -/
theorem sat3_doubling_between_12_and_14 :
    (1 / 14 : ℝ) ≤ (sat3_scaling_slope_w.value : ℝ) - sat3_scaling_slope_w.uncertainty ∧
    (sat3_scaling_slope_w.value : ℝ) + sat3_scaling_slope_w.uncertainty ≤ 1 / 12 := by
  constructor <;> norm_num [sat3_scaling_slope_w]

/-! ## L. What is anchored, and what is not -/

/-- **The anchoring scope, on the record.** The paper's formal claims are proved in
    `Foundations/Complexity/` and stand on their own; the measurements above stand
    on their own; no implication runs from the second to the first. -/
def satHardnessAnchoringScope : List String :=
  [ "PROVED, independent of any measurement: P ⊆ NP over Mathlib's TM2 model; the 2^k certificate count and the decidability of bounded search; every polynomial eventually below 2^n; finitely many agreeing data points fix neither growth law; the with-replacement 3-SAT first-moment bound satProb n m ≤ 2^n (7/8)^m and its threshold constant in (5.19, 5.20); the brute-force crossovers n ≥ 399 (universe) and n ≥ 228 (lifetime laptop). None of these uses a number from this file."
  , "MEASURED, independent of any theorem: one DPLL solver's satisfiable counts and median costs on model W at n = 60 (seed 20260910, 200 instances per cell), the crossovers at n = 20, 60, 100 and the growth slope over n = 20…100. One cell is tested against a theorem (α = 5.5 against 2^60 (7/8)^330 < 0.085) and one against a Markov bound (α = 7); the pre-registered P4 was refuted on its own units and holds only like-for-like."
  , "NOT CLAIMED: that any measurement here bears on P vs NP — Complexity.agree_below_not_determine_growth is the theorem that says no finite table can; that model W's finite-size crossover 4.24 is the literature's threshold 4.27 or lies in the rigorous bracket [3.52, 4.4898], which belong to the distinct-variable model and to n → ∞; that 'search cost' means anything beyond this solver on this machine." ]

/-! ## Inline tests (CLAUDE.md principle 6) -/

#check (sat3_sat_fraction_n60_a55)
#check (sat3FirstMomentN60Test_consistent)
#check (sat3_bound_edge_is_theorem_backed)
#check (sat3_expected_count_tiny)
#check (sat3_markov_falsifier)
#check (sat3_easy_hard_easy_n60)
#check (sat3_p4_refuted_on_decisions)
#check (sat3_visits_ratio_bracket)
#check (satHardnessAnchoringScope)

/-- Regression: the rule-of-three interval for 0 of 200 is [0, 0.015]. -/
example : (3 : ℚ) / 400 - 3 / 400 = 0 ∧ (3 : ℚ) / 400 + 3 / 400 = 3 / 200 := by norm_num

/-- Regression: the bound is discriminating — a fraction of 0.2 (40 of 200) would
    fail it, and so would the whole 2σ interval around 0.2. -/
example : (2 / 10 : ℝ) ∉ Set.Icc (0 : ℝ) (85 / 1000) := by norm_num [Set.mem_Icc]

/-- Regression: the clause counts behind the cells. -/
example : (3 : ℕ) * 60 = 180 ∧ (426 : ℕ) * 60 / 100 = 255 ∧ (55 : ℕ) * 60 / 10 = 330 ∧
    (6 : ℕ) * 60 = 360 ∧ (7 : ℕ) * 60 = 420 := by decide

/-- Regression: the α = 4.26 cell has m = ⌊4.26 · 60⌋ = 255 by pure floor arithmetic,
    but the script rounds m = round(α n) = 256; the record says 256 and this test
    pins the convention. -/
example : (426 * 60 + 50) / 100 = 256 := by decide

/-- Regression: the 2σ half-width at 94/200 rounds up to 0.071. -/
example : (4 * (47 / 100 : ℚ) * (53 / 100) / 200) < (71 / 1000) ^ 2 := by norm_num

/-- Regression: every Measurement in this file is dimensionless. -/
example :
    sat3_sat_fraction_n60_a55.dimension = Dimension.dimensionless ∧
    sat3_median_visits_n60_a426.dimension = Dimension.dimensionless ∧
    sat3_scaling_slope_w.dimension = Dimension.dimensionless :=
  ⟨rfl, rfl, rfl⟩

/-- Regression: the three-line anchoring scope is on record. -/
example : satHardnessAnchoringScope.length = 3 := rfl

/-- Regression: the verify cost is linear in m. -/
example : sat3_verifyCost 180 = 540 ∧ sat3_verifyCost 420 = 1260 := ⟨rfl, rfl⟩

/-! ## 12. Derived first-moment, verifier-cost, and phase-transition links -/

/-- **Random 3-SAT first-moment Markov bound matches derived expectation and rule-of-three cell.**
    Links the foundations Markov inequality `satProb 60 330 ≤ 2^60 · (7/8)^330 ≤ 85/1000`
    at `(n, m) = (60, 330)` (`α = 5.5`) to the rule-of-three upper endpoint
    `sat3_sat_fraction_n60_a55.value + sat3_sat_fraction_n60_a55.uncertainty = 15/1000`
    and the `TestablePrediction.isConsistent` certificate for `Sat3FirstMomentN60Test`. -/
theorem sat_hardness_first_moment_bound_matches_derived :
    satProb 60 330 ≤ (2 : ℚ) ^ 60 * (7 / 8 : ℚ) ^ 330 ∧
    satProb 60 330 ≤ 85 / 1000 ∧
    sat3_sat_fraction_n60_a55.value + sat3_sat_fraction_n60_a55.uncertainty = 15 / 1000 ∧
    TestablePrediction.isConsistent (alpha := Sat3FirstMomentN60Test) :=
  ⟨satProb_le 60 330 (by norm_num),
   sat3_bound_edge_is_theorem_backed,
   by unfold sat3_sat_fraction_n60_a55; norm_num,
   sat3FirstMomentN60Test_consistent⟩

/-- **Search-versus-verify cost asymmetry matches derived linear verifier cost at α = 4.26.**
    Connects the exact verifier evaluation cost `sat3_verifyCost 256 = 768` at
    `(n, m) = (60, 256)` to the P4 refutation on decisions (`185 + 9 < 768`) and the
    like-for-like 215×–323× literal-visit ratio bracket on `sat3_median_visits_n60_a426`. -/
theorem sat_hardness_verify_cost_asymmetry_matches_derived :
    sat3_verifyCost 256 = 768 ∧
    sat3_median_decisions_n60_a426.value + sat3_median_decisions_n60_a426.uncertainty <
      (sat3_verifyCost 256 : ℚ) ∧
    ((215 : ℚ) < (sat3_median_visits_n60_a426.value - sat3_median_visits_n60_a426.uncertainty) /
        sat3_verifyCost 256 ∧
     (sat3_median_visits_n60_a426.value + sat3_median_visits_n60_a426.uncertainty) /
        sat3_verifyCost 256 < 323) ∧
    sat3_median_visits_n60_a426.consistentWith
      (Set.Icc (215 * (sat3_verifyCost 256 : ℝ)) (323 * (sat3_verifyCost 256 : ℝ))) :=
  ⟨sat3_verify_n60_a426,
   sat3_p4_refuted_on_decisions,
   sat3_visits_ratio_bracket,
   Measurement.consistentWith_Icc _ _ _
     (by norm_num [sat3_median_visits_n60_a426, sat3_verifyCost])
     (by norm_num [sat3_median_visits_n60_a426, sat3_verifyCost])⟩

/-- **Phase-transition hardness profile matches derived easy–hard–easy separation and exponential slope.**
    Combines the disjoint easy–hard–easy decision separation at `n = 60` (`α = 3.0` vs
    `α = 4.26` vs `α = 6.0`), the threshold crossover straddling `1/2` at `α = 4.26`,
    and the doubling-every-12-to-14-variables scaling interval on `sat3_scaling_slope_w`. -/
theorem sat_hardness_phase_transition_profile_matches_derived :
    (sat3_median_decisions_n60_a30.disjointFrom sat3_median_decisions_n60_a426 ∧
     sat3_median_decisions_n60_a60.disjointFrom sat3_median_decisions_n60_a426) ∧
    (1 / 2 : ℝ) ∈ sat3_sat_fraction_n60_a426.interval ∧
    sat3_scaling_slope_w.consistentWith (Set.Icc (1 / 14 : ℝ) (1 / 12)) :=
  ⟨sat3_easy_hard_easy_n60,
   sat3_a426_straddles_half,
   Measurement.consistentWith_Icc _ _ _
     sat3_doubling_between_12_and_14.1
     sat3_doubling_between_12_and_14.2⟩

/-- **Popper cell at α = 7.0 matches derived first-moment probability and Markov bound.**
    Links the foundations first-moment inequality `satProb 60 420 ≤ 2^60 · (7/8)^420`
    at `(n, m) = (60, 420)` to the 200-instance expected count bound
    `200 * satProb 60 420 ≤ sat3_expected_sat_count_n60_a70 < 1/1000`, the `k = 1`
    Markov falsifier, the observed zero count `sat3_sat_count_n60_a70.value = 0`, and
    the exact verifier cost `sat3_verifyCost 420 = 1260`. -/
theorem sat_hardness_popper_cell_markov_matches_derived :
    satProb 60 420 ≤ (2 : ℚ) ^ 60 * (7 / 8 : ℚ) ^ 420 ∧
    200 * satProb 60 420 < 1 / 1000 ∧
    sat3_expected_sat_count_n60_a70 < 1 / 1000 ∧
    sat3_sat_count_n60_a70.value = 0 ∧
    sat3_sat_count_n60_a70.consistentWith (Set.Icc (0 : ℝ) (999 / 1000)) ∧
    sat3_verifyCost 420 = 1260 := by
  have hprob : satProb 60 420 ≤ (2 : ℚ) ^ 60 * (7 / 8 : ℚ) ^ 420 :=
    satProb_le 60 420 (by norm_num)
  have hexp : 200 * satProb 60 420 ≤ sat3_expected_sat_count_n60_a70 := by
    unfold sat3_expected_sat_count_n60_a70
    linarith
  refine ⟨hprob, lt_of_le_of_lt hexp sat3_expected_count_tiny,
          sat3_expected_count_tiny, sat3_popper_cell_observed_zero,
          Measurement.consistentWith_Icc _ _ _
            (by norm_num [sat3_sat_count_n60_a70])
            (by norm_num [sat3_sat_count_n60_a70]),
          rfl⟩

/-- **UNSAT-side decision descent, visit separation, and finite-size crossover drift match derived clause scaling.**
    Links the exact verifier costs `sat3_verifyCost m = 3m` across the `n = 60` sweep
    (`m ∈ {180, 256, 330, 360, 420}`), the pairwise-disjoint monotonic decrease of
    median decisions on the UNSAT branch (`4.26 → 5.5 → 6.0 → 7.0`), the disjoint
    visit separation at `α = 4.26`, and the finite-size crossover drift and flattening
    across `n = 20, 60, 100`. -/
theorem sat_hardness_unsat_descent_and_crossover_matches_derived :
    (sat3_verifyCost 180 = 540 ∧ sat3_verifyCost 256 = 768 ∧
     sat3_verifyCost 330 = 990 ∧ sat3_verifyCost 360 = 1080 ∧
     sat3_verifyCost 420 = 1260) ∧
    (sat3_median_decisions_n60_a55.disjointFrom sat3_median_decisions_n60_a426 ∧
     sat3_median_decisions_n60_a60.disjointFrom sat3_median_decisions_n60_a55 ∧
     sat3_median_decisions_n60_a70.disjointFrom sat3_median_decisions_n60_a60) ∧
    (sat3_median_visits_n60_a30.disjointFrom sat3_median_visits_n60_a426 ∧
     sat3_median_visits_n60_a60.disjointFrom sat3_median_visits_n60_a426) ∧
    sat3_alpha_half_n60.disjointFrom sat3_alpha_half_n20 ∧
    (sat3_alpha_half_n60.value : ℝ) ∈ sat3_alpha_half_n100.interval :=
  ⟨⟨rfl, rfl, rfl, rfl, rfl⟩,
   sat3_unsat_side_decreases,
   sat3_easy_hard_easy_visits_n60,
   sat3_crossover_drifts_down,
   sat3_crossover_flattens⟩

/-- **α = 6.0 first-moment bound, expected count ceiling, and empirical count ratios match derived values.**
    Links the foundations first-moment inequality `satProb 60 360 ≤ 2^60 · (7/8)^360 < 2/1000`
    at `(n, m) = (60, 360)` (`α = 6.0`, `first_moment_n60_alpha6`) to the 200-instance
    expected count ceiling `200 * satProb 60 360 < 2/5`, the empirical fraction identity
    `sat3_sat_count_n60_a426.value / 200 = sat3_sat_fraction_n60_a426.value` (`94/200 = 47/100`),
    the `α = 5.5` count consistency with `[0, 16.81]`, and the observed zero count at `α = 6.0`. -/
theorem sat_hardness_alpha60_first_moment_and_counts_matches_derived :
    satProb 60 360 ≤ (2 : ℚ) ^ 60 * (7 / 8 : ℚ) ^ 360 ∧
    satProb 60 360 < 2 / 1000 ∧
    200 * satProb 60 360 < 2 / 5 ∧
    sat3_sat_count_n60_a426.value / 200 = sat3_sat_fraction_n60_a426.value ∧
    sat3_sat_count_n60_a55.consistentWith (Set.Icc (0 : ℝ) (1681 / 100)) ∧
    sat3_sat_count_n60_a60.value = 0 := by
  have hle : satProb 60 360 ≤ (2 : ℚ) ^ 60 * (7 / 8 : ℚ) ^ 360 :=
    satProb_le 60 360 (by norm_num)
  have hlt : satProb 60 360 < 2 / 1000 := lt_of_le_of_lt hle first_moment_n60_alpha6
  refine ⟨hle, hlt, by linarith,
          by unfold sat3_sat_count_n60_a426 sat3_sat_fraction_n60_a426; norm_num,
          Measurement.consistentWith_Icc _ _ _
            (by norm_num [sat3_sat_count_n60_a55])
            (by norm_num [sat3_sat_count_n60_a55]),
          rfl⟩

/-- **Analytic first-moment threshold bracket, literature constant ordering, and P4 propagation refutation match derived bounds.**
    Conjoins the rigorous Taylor/d9 bracket `5.19 < log 2 / log(8/7) < 5.20`
    (`first_moment_constant_bracket`), the literature threshold ordering
    `kkl_lower < mmz_cavity < dkmp_upper < first_moment_alpha` (`bracket_consistent`),
    the P4 unit-propagation refutation `sat3_p4_refuted_on_propagations`, and the
    `consistentWith` certificates of the three `n = 60` decision cells (`α = 3.0, 4.26, 6.0`). -/
theorem sat_hardness_threshold_bracket_and_propagations_matches_derived :
    ((519 / 100 : ℝ) < Real.log 2 / Real.log (8 / 7) ∧
      Real.log 2 / Real.log (8 / 7) < 52 / 10) ∧
    (kkl_lower < mmz_cavity ∧ mmz_cavity < dkmp_upper ∧ dkmp_upper < first_moment_alpha) ∧
    sat3_median_propagations_n60_a426.value + sat3_median_propagations_n60_a426.uncertainty <
      100 * (sat3_verifyCost 256 : ℚ) ∧
    sat3_median_decisions_n60_a30.consistentWith (Set.Icc (0 : ℝ) 44) ∧
    sat3_median_decisions_n60_a426.consistentWith (Set.Icc (34 : ℝ) 2000000) ∧
    sat3_median_decisions_n60_a60.consistentWith (Set.Icc (13 : ℝ) 44) :=
  ⟨first_moment_constant_bracket,
   bracket_consistent,
   sat3_p4_refuted_on_propagations,
   Measurement.consistentWith_Icc _ _ _
     (by norm_num [sat3_median_decisions_n60_a30])
     (by norm_num [sat3_median_decisions_n60_a30]),
   Measurement.consistentWith_Icc _ _ _
     (by norm_num [sat3_median_decisions_n60_a426])
     (by norm_num [sat3_median_decisions_n60_a426]),
   Measurement.consistentWith_Icc _ _ _
     (by norm_num [sat3_median_decisions_n60_a60])
     (by norm_num [sat3_median_decisions_n60_a60])⟩

/-- **With-replacement clause/formula combinatorics, 1/8 falsification law, and α = 3.0 cell match derived counts.**
    (1) for every `n : ℕ` and assignment `σ : Fin n → Bool`, `Fintype.card (Clause3 n) = (2 * n) ^ 3`
    (`card_Clause3`), `(Finset.univ.filter (fun c : Clause3 n => satisfies σ c = false)).card = n ^ 3`
    (`falsified_card`), and `(Finset.univ.filter (fun c : Clause3 n => satisfies σ c = true)).card = 7 * n ^ 3`
    (`satisfied_card`), with `Fintype.card (Clause3 60) = 1728000`;
    (2) for every `n m : ℕ` and `σ : Fin n → Bool`, `Fintype.card (Formula n m) = ((2 * n) ^ 3) ^ m`
    (`card_formula`), `(Finset.univ.filter (fun F : Formula n m => F.Sat σ)).card = (7 * n ^ 3) ^ m`
    (`sat_by_card`), and `(satisfiable n m).card ≤ 2 ^ n * (7 * n ^ 3) ^ m` (`satisfiable_card_le`);
    (3) at `(n, α) = (60, 3.0)`, `sat3_sat_count_n60_a30.value / 200 = 1`, and
    `sat3_sat_count_n60_a30` and `sat3_sat_fraction_n60_a426` satisfy tight bilateral `.consistentWith`
    checks. -/
theorem sat_hardness_clause_and_formula_combinatorics_matches_derived :
    (∀ (n : ℕ) (σ : Fin n → Bool),
      Fintype.card (Clause3 n) = (2 * n) ^ 3 ∧
      (Finset.univ.filter (fun c : Clause3 n => satisfies σ c = false)).card = n ^ 3 ∧
      (Finset.univ.filter (fun c : Clause3 n => satisfies σ c = true)).card = 7 * n ^ 3) ∧
    Fintype.card (Clause3 60) = 1728000 ∧
    (∀ (n m : ℕ) (σ : Fin n → Bool),
      Fintype.card (Formula n m) = ((2 * n) ^ 3) ^ m ∧
      (Finset.univ.filter (fun F : Formula n m => F.Sat σ)).card = (7 * n ^ 3) ^ m ∧
      (satisfiable n m).card ≤ 2 ^ n * (7 * n ^ 3) ^ m) ∧
    sat3_sat_count_n60_a30.value / 200 = 1 ∧
    sat3_sat_count_n60_a30.consistentWith (Set.Icc (200 : ℝ) 200) ∧
    sat3_sat_fraction_n60_a426.consistentWith (Set.Icc (399 / 1000 : ℝ) (541 / 1000)) :=
  ⟨fun n σ => ⟨card_Clause3 n, falsified_card σ, satisfied_card σ⟩,
   by rw [card_Clause3]; norm_num,
   fun n m σ => ⟨card_formula n m, sat_by_card σ, satisfiable_card_le n m⟩,
   by norm_num [sat3_sat_count_n60_a30],
   Measurement.consistentWith_Icc _ _ _
     (by norm_num [sat3_sat_count_n60_a30]) (by norm_num [sat3_sat_count_n60_a30]),
   Measurement.consistentWith_Icc _ _ _
     (by norm_num [sat3_sat_fraction_n60_a426]) (by norm_num [sat3_sat_fraction_n60_a426])⟩

/-- **Unit-propagation-to-verify ratio bracket, SAT-vs-UNSAT cost asymmetry, and crossover intervals match derived bounds.**
    (1) at `(n, m) = (60, 256)` (`α = 4.26`), the median unit-propagation interval `[774, 1174]`
    strictly exceeds one verifier sweep `sat3_verifyCost 256 = 768`, with propagation-to-verify
    ratio bracketed in `(1, 2)` and literal-visit search exceeding `100 * sat3_verifyCost 256`
    (`sat3_search_exceeds_verify_100x`);
    (2) the UNSAT side at `α = 6.0` is strictly harder than the SAT side at `α = 3.0` on both
    decisions (`sat3_unsat_side_harder`) and literal visits
    (`sat3_median_visits_n60_a30.disjointFrom sat3_median_visits_n60_a60`);
    (3) the three finite-size crossover records `sat3_alpha_half_n20`, `sat3_alpha_half_n60`,
    and `sat3_alpha_half_n100` and `sat3_median_propagations_n60_a426` satisfy tight bilateral
    `.consistentWith` checks. -/
theorem sat_hardness_propagation_to_verify_and_crossover_brackets_matches_derived :
    ((1 : ℚ) <
      (sat3_median_propagations_n60_a426.value -
        sat3_median_propagations_n60_a426.uncertainty) / sat3_verifyCost 256 ∧
     (sat3_median_propagations_n60_a426.value +
        sat3_median_propagations_n60_a426.uncertainty) / sat3_verifyCost 256 < 2) ∧
    100 * (sat3_verifyCost 256 : ℚ) <
      sat3_median_visits_n60_a426.value - sat3_median_visits_n60_a426.uncertainty ∧
    sat3_median_decisions_n60_a30.disjointFrom sat3_median_decisions_n60_a60 ∧
    sat3_median_visits_n60_a30.disjointFrom sat3_median_visits_n60_a60 ∧
    sat3_median_propagations_n60_a426.consistentWith (Set.Icc (774 : ℝ) 1174) ∧
    sat3_alpha_half_n20.consistentWith (Set.Icc (24749 / 5500 : ℝ) (25651 / 5500)) ∧
    sat3_alpha_half_n60.consistentWith (Set.Icc (8399 / 2000 : ℝ) (8551 / 2000)) ∧
    sat3_alpha_half_n100.consistentWith (Set.Icc (8399 / 2000 : ℝ) (8611 / 2000)) :=
  ⟨⟨by norm_num [sat3_median_propagations_n60_a426, sat3_verifyCost],
    by norm_num [sat3_median_propagations_n60_a426, sat3_verifyCost]⟩,
   sat3_search_exceeds_verify_100x,
   sat3_unsat_side_harder,
   Measurement.disjointFrom_of_upper_lt_lower _ _
     (by norm_num [sat3_median_visits_n60_a30, sat3_median_visits_n60_a60]),
   Measurement.consistentWith_Icc _ _ _
     (by norm_num [sat3_median_propagations_n60_a426])
     (by norm_num [sat3_median_propagations_n60_a426]),
   Measurement.consistentWith_Icc _ _ _
     (by norm_num [sat3_alpha_half_n20]) (by norm_num [sat3_alpha_half_n20]),
   Measurement.consistentWith_Icc _ _ _
     (by norm_num [sat3_alpha_half_n60]) (by norm_num [sat3_alpha_half_n60]),
   Measurement.consistentWith_Icc _ _ _
     (by norm_num [sat3_alpha_half_n100]) (by norm_num [sat3_alpha_half_n100])⟩

/-- **Linearity of verifier cost `sat3_verifyCost`, sweep increments, and visits-per-decision ratio at `α = 4.26`
    (`sat_hardness_visits_per_decision_and_verify_linearity_matches_derived`):**
    (1) for every `m₁ m₂ k : ℕ`, `sat3_verifyCost (m₁ + m₂) = sat3_verifyCost m₁ + sat3_verifyCost m₂`
    and `sat3_verifyCost (k * m₁) = k * sat3_verifyCost m₁`, with `n = 60` sweep increments
    `228, 222, 90, 180`;
    (2) at `(n, α) = (60, 4.26)`, the median literal-visits-per-decision ratio is
    `sat3_median_visits_n60_a426.value / sat3_median_decisions_n60_a426.value = 206344 / 55 ∈ Set.Icc (3751 : ℚ) 3752`,
    and the median propagation-per-decision ratio is `974 / 55 ∈ Set.Icc (17 : ℚ) 18`;
    (3) `sat3_median_decisions_n60_a426`, `sat3_median_visits_n60_a426`, and
    `sat3_median_propagations_n60_a426` satisfy tight bilateral `.consistentWith` bounds. -/
theorem sat_hardness_visits_per_decision_and_verify_linearity_matches_derived :
    (∀ m₁ m₂ k : ℕ,
      sat3_verifyCost (m₁ + m₂) = sat3_verifyCost m₁ + sat3_verifyCost m₂ ∧
      sat3_verifyCost (k * m₁) = k * sat3_verifyCost m₁) ∧
    (sat3_verifyCost 256 - sat3_verifyCost 180 = 228 ∧
     sat3_verifyCost 330 - sat3_verifyCost 256 = 222 ∧
     sat3_verifyCost 360 - sat3_verifyCost 330 = 90 ∧
     sat3_verifyCost 420 - sat3_verifyCost 360 = 180) ∧
    sat3_median_visits_n60_a426.value / sat3_median_decisions_n60_a426.value = 206344 / 55 ∧
    (sat3_median_visits_n60_a426.value / sat3_median_decisions_n60_a426.value) ∈
      Set.Icc (3751 : ℚ) 3752 ∧
    sat3_median_propagations_n60_a426.value / sat3_median_decisions_n60_a426.value = 974 / 55 ∧
    (sat3_median_propagations_n60_a426.value / sat3_median_decisions_n60_a426.value) ∈
      Set.Icc (17 : ℚ) 18 ∧
    sat3_median_decisions_n60_a426.consistentWith (Set.Icc (45 : ℝ) 65) ∧
    sat3_median_visits_n60_a426.consistentWith (Set.Icc (165344 : ℝ) 247344) ∧
    sat3_median_propagations_n60_a426.consistentWith (Set.Icc (774 : ℝ) 1174) :=
  ⟨fun m₁ m₂ k => by unfold sat3_verifyCost; constructor <;> ring,
   ⟨rfl, rfl, rfl, rfl⟩,
   by norm_num [sat3_median_visits_n60_a426, sat3_median_decisions_n60_a426],
   by norm_num [Set.mem_Icc, sat3_median_visits_n60_a426, sat3_median_decisions_n60_a426],
   by norm_num [sat3_median_propagations_n60_a426, sat3_median_decisions_n60_a426],
   by norm_num [Set.mem_Icc, sat3_median_propagations_n60_a426, sat3_median_decisions_n60_a426],
   Measurement.consistentWith_Icc _ _ _
     (by norm_num [sat3_median_decisions_n60_a426])
     (by norm_num [sat3_median_decisions_n60_a426]),
   Measurement.consistentWith_Icc _ _ _
     (by norm_num [sat3_median_visits_n60_a426])
     (by norm_num [sat3_median_visits_n60_a426]),
   Measurement.consistentWith_Icc _ _ _
     (by norm_num [sat3_median_propagations_n60_a426])
     (by norm_num [sat3_median_propagations_n60_a426])⟩

/-- **Markov falsifier scaling, `α = 5.5` rule-of-three headroom, and UNSAT decision inter-band gaps
    (`sat_hardness_markov_scaling_and_unsat_decision_gaps_matches_derived`):**
    (1) for every `k ≥ 1`, `sat3_expected_sat_count_n60_a70 / k < 1 / 1000` (`sat3_markov_falsifier`),
    and at `α = 5.5` (`m = 330`), `200 * satProb 60 330 < 1681 / 100` with rule-of-three headroom
    `(85 / 1000 : ℚ) - (sat3_sat_fraction_n60_a55.value + sat3_sat_fraction_n60_a55.uncertainty) = 7 / 100`;
    (2) the consecutive inter-band gaps along the `n = 60` UNSAT decision descent (`4.26 → 5.5 → 6.0 → 7.0`)
    equal `2`, `2`, and `6`;
    (3) `sat3_median_decisions_n60_a55`, `sat3_median_decisions_n60_a70`, and `sat3_sat_fraction_n60_a55`
    satisfy tight bilateral `.consistentWith` checks. -/
theorem sat_hardness_markov_scaling_and_unsat_decision_gaps_matches_derived :
    (∀ k : ℕ, 1 ≤ k → sat3_expected_sat_count_n60_a70 / k < 1 / 1000) ∧
    200 * satProb 60 330 < 1681 / 100 ∧
    (85 / 1000 : ℚ) - (sat3_sat_fraction_n60_a55.value + sat3_sat_fraction_n60_a55.uncertainty) =
      7 / 100 ∧
    ((sat3_median_decisions_n60_a426.value - sat3_median_decisions_n60_a426.uncertainty) -
      (sat3_median_decisions_n60_a55.value + sat3_median_decisions_n60_a55.uncertainty) = 2 ∧
     (sat3_median_decisions_n60_a55.value - sat3_median_decisions_n60_a55.uncertainty) -
      (sat3_median_decisions_n60_a60.value + sat3_median_decisions_n60_a60.uncertainty) = 2 ∧
     (sat3_median_decisions_n60_a60.value - sat3_median_decisions_n60_a60.uncertainty) -
      (sat3_median_decisions_n60_a70.value + sat3_median_decisions_n60_a70.uncertainty) = 6) ∧
    sat3_median_decisions_n60_a55.consistentWith (Set.Icc (35 : ℝ) 43) ∧
    sat3_median_decisions_n60_a70.consistentWith (Set.Icc (19 : ℝ) 21) ∧
    sat3_sat_fraction_n60_a55.consistentWith (Set.Icc (0 : ℝ) (15 / 1000)) := by
  have hle330 : satProb 60 330 ≤ (2 : ℚ) ^ 60 * (7 / 8 : ℚ) ^ 330 :=
    satProb_le 60 330 (by norm_num)
  have hlt330 : 200 * satProb 60 330 < 1681 / 100 :=
    lt_of_le_of_lt (by linarith [hle330]) sat3_expected_count_n60_a55_lt
  refine ⟨sat3_markov_falsifier, hlt330,
    by norm_num [sat3_sat_fraction_n60_a55],
    ⟨by norm_num [sat3_median_decisions_n60_a426, sat3_median_decisions_n60_a55],
     by norm_num [sat3_median_decisions_n60_a55, sat3_median_decisions_n60_a60],
     by norm_num [sat3_median_decisions_n60_a60, sat3_median_decisions_n60_a70]⟩,
    Measurement.consistentWith_Icc _ _ _
      (by norm_num [sat3_median_decisions_n60_a55])
      (by norm_num [sat3_median_decisions_n60_a55]),
    Measurement.consistentWith_Icc _ _ _
      (by norm_num [sat3_median_decisions_n60_a70])
      (by norm_num [sat3_median_decisions_n60_a70]),
    Measurement.consistentWith_Icc _ _ _
      (by norm_num [sat3_sat_fraction_n60_a55])
      (by norm_num [sat3_sat_fraction_n60_a55])⟩

/-- **Search-to-verify literal ratio profile across `α ∈ {3.0, 4.26, 6.0}` and variable-doubling period
    (`sat_hardness_visits_to_verify_sweep_and_doubling_window_matches_derived`):**
    (1) relative to `sat3_verifyCost 180 = 540` and `sat3_verifyCost 360 = 1080`, the literal-visit
    search-to-verify ratio lies in `(48, 52)` at `α = 3.0`, rises to `(215, 323)` at `α = 4.26`,
    and recedes to `(118, 141)` at `α = 6.0`;
    (2) the reciprocal doubling period `1 / sat3_scaling_slope_w.value = 5000 / 389` and its 1σ
    reciprocal endpoints `2500 / 203` and `1250 / 93` all lie in `Set.Icc (12 : ℚ) 14`;
    (3) `sat3_median_visits_n60_a30`, `sat3_median_visits_n60_a60`, and `sat3_scaling_slope_w`
    satisfy tight bilateral `.consistentWith` witnesses. -/
theorem sat_hardness_visits_to_verify_sweep_and_doubling_window_matches_derived :
    ((48 : ℚ) <
      (sat3_median_visits_n60_a30.value - sat3_median_visits_n60_a30.uncertainty) /
        sat3_verifyCost 180 ∧
     (sat3_median_visits_n60_a30.value + sat3_median_visits_n60_a30.uncertainty) /
        sat3_verifyCost 180 < 52) ∧
    ((118 : ℚ) <
      (sat3_median_visits_n60_a60.value - sat3_median_visits_n60_a60.uncertainty) /
        sat3_verifyCost 360 ∧
     (sat3_median_visits_n60_a60.value + sat3_median_visits_n60_a60.uncertainty) /
        sat3_verifyCost 360 < 141) ∧
    1 / sat3_scaling_slope_w.value = 5000 / 389 ∧
    1 / (sat3_scaling_slope_w.value + sat3_scaling_slope_w.uncertainty) = 2500 / 203 ∧
    1 / (sat3_scaling_slope_w.value - sat3_scaling_slope_w.uncertainty) = 1250 / 93 ∧
    (12 : ℚ) ≤ 1 / (sat3_scaling_slope_w.value + sat3_scaling_slope_w.uncertainty) ∧
    1 / (sat3_scaling_slope_w.value - sat3_scaling_slope_w.uncertainty) ≤ 14 ∧
    sat3_median_visits_n60_a30.consistentWith (Set.Icc (51953 / 2 : ℝ) (55393 / 2)) ∧
    sat3_median_visits_n60_a60.consistentWith (Set.Icc (255579 / 2 : ℝ) (303579 / 2)) ∧
    sat3_scaling_slope_w.consistentWith (Set.Icc (372 / 5000 : ℝ) (406 / 5000)) :=
  ⟨⟨by norm_num [sat3_median_visits_n60_a30, sat3_verifyCost],
    by norm_num [sat3_median_visits_n60_a30, sat3_verifyCost]⟩,
   ⟨by norm_num [sat3_median_visits_n60_a60, sat3_verifyCost],
    by norm_num [sat3_median_visits_n60_a60, sat3_verifyCost]⟩,
   by norm_num [sat3_scaling_slope_w],
   by norm_num [sat3_scaling_slope_w],
   by norm_num [sat3_scaling_slope_w],
   by norm_num [sat3_scaling_slope_w],
   by norm_num [sat3_scaling_slope_w],
   Measurement.consistentWith_Icc _ _ _
     (by norm_num [sat3_median_visits_n60_a30])
     (by norm_num [sat3_median_visits_n60_a30]),
   Measurement.consistentWith_Icc _ _ _
     (by norm_num [sat3_median_visits_n60_a60])
     (by norm_num [sat3_median_visits_n60_a60]),
   Measurement.consistentWith_Icc _ _ _
     (by norm_num [sat3_scaling_slope_w])
     (by norm_num [sat3_scaling_slope_w])⟩

/-- **UNSAT first-moment expectation decay (`α = 5.5, 6.0, 7.0`), literature constant gaps, and mutual `n = 60, 100` crossover containment
    (`sat_hardness_first_moment_decay_hierarchy_and_crossover_shifts_matches_derived`):**
    (1) across `m ∈ {330, 360, 420}` at `n = 60`, the 200-instance first-moment upper bounds satisfy
    `200 * satProb 60 420 < 1 / 1000 < 2 / 5` (`m = 420`), `200 * satProb 60 360 < 2 / 5 < 1681 / 100` (`m = 360`),
    and `200 * satProb 60 330 < 1681 / 100` (`m = 330`);
    (2) the consecutive literature threshold gaps are `mmz_cavity - kkl_lower = 7467 / 10000`,
    `dkmp_upper - mmz_cavity = 2231 / 10000`, and `first_moment_alpha - dkmp_upper = 7012 / 10000`;
    (3) the finite-size crossover shifts satisfy `sat3_alpha_half_n20.value - sat3_alpha_half_n60.value = 303 / 880`
    and `sat3_alpha_half_n100.value - sat3_alpha_half_n60.value = 3 / 200`, with mutual central-value
    containment `(sat3_alpha_half_n60.value : ℝ) ∈ sat3_alpha_half_n100.interval ∧ (sat3_alpha_half_n100.value : ℝ) ∈ sat3_alpha_half_n60.interval`,
    and `Sat3FirstMomentN60Test` is consistent. -/
theorem sat_hardness_first_moment_decay_hierarchy_and_crossover_shifts_matches_derived :
    (200 * satProb 60 420 < 1 / 1000 ∧
     200 * satProb 60 360 < 2 / 5 ∧
     200 * satProb 60 330 < 1681 / 100) ∧
    (mmz_cavity - kkl_lower = 7467 / 10000 ∧
     dkmp_upper - mmz_cavity = 2231 / 10000 ∧
     first_moment_alpha - dkmp_upper = 7012 / 10000) ∧
    sat3_alpha_half_n20.value - sat3_alpha_half_n60.value = 303 / 880 ∧
    sat3_alpha_half_n100.value - sat3_alpha_half_n60.value = 3 / 200 ∧
    (sat3_alpha_half_n60.value : ℝ) ∈ sat3_alpha_half_n100.interval ∧
    (sat3_alpha_half_n100.value : ℝ) ∈ sat3_alpha_half_n60.interval ∧
    TestablePrediction.isConsistent (alpha := Sat3FirstMomentN60Test) :=
  ⟨⟨sat_hardness_popper_cell_markov_matches_derived.2.1,
    sat_hardness_alpha60_first_moment_and_counts_matches_derived.2.2.1,
    sat_hardness_markov_scaling_and_unsat_decision_gaps_matches_derived.2.1⟩,
   ⟨by norm_num [mmz_cavity, kkl_lower],
    by norm_num [dkmp_upper, mmz_cavity],
    by norm_num [first_moment_alpha, dkmp_upper]⟩,
   by norm_num [sat3_alpha_half_n20, sat3_alpha_half_n60],
   by norm_num [sat3_alpha_half_n100, sat3_alpha_half_n60],
   sat3_crossover_flattens,
   by simp only [Measurement.interval, Set.mem_Icc, sat3_alpha_half_n60, sat3_alpha_half_n100]; norm_num,
   sat3FirstMomentN60Test_consistent⟩

/-- **Easy–hard–easy 1σ inter-band gaps and peak-to-wing ratios on decisions and literal visits
    (`sat_hardness_easy_hard_easy_decision_visit_gaps_and_ratios_matches_derived`):**
    (1) across `α ∈ {3.0, 4.26, 6.0}` at `n = 60`, the 1σ inter-band decision gaps equal `33` (`45 - 12`)
    on the rising branch and `12` (`45 - 33`) on the falling branch, with peak-to-wing central-value
    ratios `sat3_median_decisions_n60_a426.value / sat3_median_decisions_n60_a30.value = 5` and
    `sat3_median_decisions_n60_a426.value / sat3_median_decisions_n60_a60.value = 11 / 6`;
    (2) on literal evaluations (`visits`), the 1σ inter-band gaps equal `275295 / 2` (`α = 3.0 → 4.26`)
    and `27109 / 2` (`α = 4.26 → 6.0`);
    (3) `sat3_median_decisions_n60_a30`, `sat3_median_decisions_n60_a426`, and
    `sat3_median_decisions_n60_a60` satisfy tight bilateral `.consistentWith` bounds. -/
theorem sat_hardness_easy_hard_easy_decision_visit_gaps_and_ratios_matches_derived :
    (sat3_median_decisions_n60_a426.value - sat3_median_decisions_n60_a426.uncertainty) -
      (sat3_median_decisions_n60_a30.value + sat3_median_decisions_n60_a30.uncertainty) = 33 ∧
    (sat3_median_decisions_n60_a426.value - sat3_median_decisions_n60_a426.uncertainty) -
      (sat3_median_decisions_n60_a60.value + sat3_median_decisions_n60_a60.uncertainty) = 12 ∧
    sat3_median_decisions_n60_a426.value / sat3_median_decisions_n60_a30.value = 5 ∧
    sat3_median_decisions_n60_a426.value / sat3_median_decisions_n60_a60.value = 11 / 6 ∧
    (sat3_median_visits_n60_a426.value - sat3_median_visits_n60_a426.uncertainty) -
      (sat3_median_visits_n60_a30.value + sat3_median_visits_n60_a30.uncertainty) = 275295 / 2 ∧
    (sat3_median_visits_n60_a426.value - sat3_median_visits_n60_a426.uncertainty) -
      (sat3_median_visits_n60_a60.value + sat3_median_visits_n60_a60.uncertainty) = 27109 / 2 ∧
    sat3_median_decisions_n60_a30.consistentWith (Set.Icc (10 : ℝ) 12) ∧
    sat3_median_decisions_n60_a426.consistentWith (Set.Icc (45 : ℝ) 65) ∧
    sat3_median_decisions_n60_a60.consistentWith (Set.Icc (27 : ℝ) 33) :=
  ⟨by norm_num [sat3_median_decisions_n60_a426, sat3_median_decisions_n60_a30],
   by norm_num [sat3_median_decisions_n60_a426, sat3_median_decisions_n60_a60],
   by norm_num [sat3_median_decisions_n60_a426, sat3_median_decisions_n60_a30],
   by norm_num [sat3_median_decisions_n60_a426, sat3_median_decisions_n60_a60],
   by norm_num [sat3_median_visits_n60_a426, sat3_median_visits_n60_a30],
   by norm_num [sat3_median_visits_n60_a426, sat3_median_visits_n60_a60],
   Measurement.consistentWith_Icc _ _ _
     (by norm_num [sat3_median_decisions_n60_a30]) (by norm_num [sat3_median_decisions_n60_a30]),
   Measurement.consistentWith_Icc _ _ _
     (by norm_num [sat3_median_decisions_n60_a426]) (by norm_num [sat3_median_decisions_n60_a426]),
   Measurement.consistentWith_Icc _ _ _
     (by norm_num [sat3_median_decisions_n60_a60]) (by norm_num [sat3_median_decisions_n60_a60])⟩

/-- **Verifier-to-decision 1σ upper-edge excess across the `n = 60` sweep and `n = 20 → 60` crossover gap
    (`sat_hardness_unsat_verify_excess_and_crossover_span_matches_derived`):**
    (1) across `m ∈ {180, 256, 330, 360, 420}`, the verifier cost `sat3_verifyCost m = 3 * m` exceeds
    the 1σ upper edge of the corresponding median-decision interval by `528`, `703`, `947`, `1047`,
    and `1239` respectively;
    (2) the 1σ inter-band separation between the finite-size crossovers `sat3_alpha_half_n20` and
    `sat3_alpha_half_n60` equals `987 / 4400`;
    (3) `sat3_median_decisions_n60_a55` and `sat3_median_decisions_n60_a70` satisfy tight bilateral
    `.consistentWith` bounds and `Sat3FirstMomentN60Test` is consistent. -/
theorem sat_hardness_unsat_verify_excess_and_crossover_span_matches_derived :
    (sat3_verifyCost 180 : ℚ) -
      (sat3_median_decisions_n60_a30.value + sat3_median_decisions_n60_a30.uncertainty) = 528 ∧
    (sat3_verifyCost 256 : ℚ) -
      (sat3_median_decisions_n60_a426.value + sat3_median_decisions_n60_a426.uncertainty) = 703 ∧
    (sat3_verifyCost 330 : ℚ) -
      (sat3_median_decisions_n60_a55.value + sat3_median_decisions_n60_a55.uncertainty) = 947 ∧
    (sat3_verifyCost 360 : ℚ) -
      (sat3_median_decisions_n60_a60.value + sat3_median_decisions_n60_a60.uncertainty) = 1047 ∧
    (sat3_verifyCost 420 : ℚ) -
      (sat3_median_decisions_n60_a70.value + sat3_median_decisions_n60_a70.uncertainty) = 1239 ∧
    (sat3_alpha_half_n20.value - sat3_alpha_half_n20.uncertainty) -
      (sat3_alpha_half_n60.value + sat3_alpha_half_n60.uncertainty) = 987 / 4400 ∧
    sat3_median_decisions_n60_a55.consistentWith (Set.Icc (35 : ℝ) 43) ∧
    sat3_median_decisions_n60_a70.consistentWith (Set.Icc (19 : ℝ) 21) ∧
    TestablePrediction.isConsistent (alpha := Sat3FirstMomentN60Test) :=
  ⟨by norm_num [sat3_verifyCost, sat3_median_decisions_n60_a30],
   by norm_num [sat3_verifyCost, sat3_median_decisions_n60_a426],
   by norm_num [sat3_verifyCost, sat3_median_decisions_n60_a55],
   by norm_num [sat3_verifyCost, sat3_median_decisions_n60_a60],
   by norm_num [sat3_verifyCost, sat3_median_decisions_n60_a70],
   by norm_num [sat3_alpha_half_n20, sat3_alpha_half_n60],
   Measurement.consistentWith_Icc _ _ _
     (by norm_num [sat3_median_decisions_n60_a55]) (by norm_num [sat3_median_decisions_n60_a55]),
   Measurement.consistentWith_Icc _ _ _
     (by norm_num [sat3_median_decisions_n60_a70]) (by norm_num [sat3_median_decisions_n60_a70]),
   sat3FirstMomentN60Test_consistent⟩

/-- **Verifier doubling/step identities and UNSAT 1σ squared-decision span decay (`α = 4.26 → 5.5 → 6.0 → 7.0`)
    (`sat_hardness_sq_decision_matches_derived`):**
    (1) for every `m : ℕ`, `sat3_verifyCost (2 * m) = 2 * sat3_verifyCost m` and
    `sat3_verifyCost (m + 1) - sat3_verifyCost m = 3`, with `sat3_verifyCost 360 = 2 * sat3_verifyCost 180`;
    (2) along the `n = 60` descent `α ∈ {4.26, 5.5, 6.0, 7.0}`, the squared 1σ decision spans
    `(m.value + m.uncertainty) ^ 2 - (m.value - m.uncertainty) ^ 2` decay monotonically as
    `2200`, `624`, `360`, and `80`;
    (3) `sat3_median_decisions_n60_a426` and `sat3_median_decisions_n60_a60` satisfy tight bilateral
    `.consistentWith` bounds. -/
theorem sat_hardness_sq_decision_matches_derived :
    (∀ m : ℕ,
      sat3_verifyCost (2 * m) = 2 * sat3_verifyCost m ∧
      sat3_verifyCost (m + 1) - sat3_verifyCost m = 3) ∧
    sat3_verifyCost 360 = 2 * sat3_verifyCost 180 ∧
    (sat3_median_decisions_n60_a426.value + sat3_median_decisions_n60_a426.uncertainty) ^ 2 -
      (sat3_median_decisions_n60_a426.value - sat3_median_decisions_n60_a426.uncertainty) ^ 2 = 2200 ∧
    (sat3_median_decisions_n60_a55.value + sat3_median_decisions_n60_a55.uncertainty) ^ 2 -
      (sat3_median_decisions_n60_a55.value - sat3_median_decisions_n60_a55.uncertainty) ^ 2 = 624 ∧
    (sat3_median_decisions_n60_a60.value + sat3_median_decisions_n60_a60.uncertainty) ^ 2 -
      (sat3_median_decisions_n60_a60.value - sat3_median_decisions_n60_a60.uncertainty) ^ 2 = 360 ∧
    (sat3_median_decisions_n60_a70.value + sat3_median_decisions_n60_a70.uncertainty) ^ 2 -
      (sat3_median_decisions_n60_a70.value - sat3_median_decisions_n60_a70.uncertainty) ^ 2 = 80 ∧
    sat3_median_decisions_n60_a426.consistentWith (Set.Icc (45 : ℝ) 65) ∧
    sat3_median_decisions_n60_a60.consistentWith (Set.Icc (27 : ℝ) 33) :=
  ⟨fun m => by unfold sat3_verifyCost; omega,
   rfl,
   by norm_num [sat3_median_decisions_n60_a426],
   by norm_num [sat3_median_decisions_n60_a55],
   by norm_num [sat3_median_decisions_n60_a60],
   by norm_num [sat3_median_decisions_n60_a70],
   Measurement.consistentWith_Icc _ _ _
     (by norm_num [sat3_median_decisions_n60_a426]) (by norm_num [sat3_median_decisions_n60_a426]),
   Measurement.consistentWith_Icc _ _ _
     (by norm_num [sat3_median_decisions_n60_a60]) (by norm_num [sat3_median_decisions_n60_a60])⟩

/-- **Clause partition and `7:1` satisfied-to-falsified ratio, propagation excess over verifier cost, and total threshold span
    (`sat_hardness_clause_ratio_matches_derived`):**
    (1) for every `n : ℕ` and assignment `σ : Fin n → Bool`, the satisfied and falsified 3-clauses
    partition `Clause3 n` (`card_satisfied + card_falsified = Fintype.card (Clause3 n)`) with exact
    `7 : 1` ratio (`card_satisfied = 7 * card_falsified`);
    (2) at `(n, m) = (60, 256)` (`α = 4.26`), the 1σ unit-propagation endpoints `[774, 1174]` exceed
    one verifier sweep `sat3_verifyCost 256 = 768` by `6` and `406`, and the total literature threshold
    span `first_moment_alpha - kkl_lower` equals `1671 / 1000`;
    (3) `sat3_median_propagations_n60_a426` satisfies its tight bilateral `.consistentWith` check and
    `Sat3FirstMomentN60Test` is consistent. -/
theorem sat_hardness_clause_ratio_matches_derived :
    (∀ (n : ℕ) (σ : Fin n → Bool),
      (Finset.univ.filter (fun c : Clause3 n => satisfies σ c = true)).card +
        (Finset.univ.filter (fun c : Clause3 n => satisfies σ c = false)).card =
        Fintype.card (Clause3 n) ∧
      (Finset.univ.filter (fun c : Clause3 n => satisfies σ c = true)).card =
        7 * (Finset.univ.filter (fun c : Clause3 n => satisfies σ c = false)).card) ∧
    (sat3_median_propagations_n60_a426.value - sat3_median_propagations_n60_a426.uncertainty) -
      (sat3_verifyCost 256 : ℚ) = 6 ∧
    (sat3_median_propagations_n60_a426.value + sat3_median_propagations_n60_a426.uncertainty) -
      (sat3_verifyCost 256 : ℚ) = 406 ∧
    first_moment_alpha - kkl_lower = 1671 / 1000 ∧
    sat3_median_propagations_n60_a426.consistentWith (Set.Icc (774 : ℝ) 1174) ∧
    TestablePrediction.isConsistent (alpha := Sat3FirstMomentN60Test) :=
  ⟨fun n σ => by
      rw [satisfied_card σ, falsified_card σ, card_Clause3 n]
      exact ⟨by ring, rfl⟩,
   by norm_num [sat3_median_propagations_n60_a426, sat3_verifyCost],
   by norm_num [sat3_median_propagations_n60_a426, sat3_verifyCost],
   by norm_num [first_moment_alpha, kkl_lower],
   Measurement.consistentWith_Icc _ _ _
     (by norm_num [sat3_median_propagations_n60_a426])
     (by norm_num [sat3_median_propagations_n60_a426]),
   sat3FirstMomentN60Test_consistent⟩

#check sat_hardness_first_moment_bound_matches_derived
#check sat_hardness_verify_cost_asymmetry_matches_derived
#check sat_hardness_phase_transition_profile_matches_derived
#check sat_hardness_popper_cell_markov_matches_derived
#check sat_hardness_unsat_descent_and_crossover_matches_derived
#check sat_hardness_alpha60_first_moment_and_counts_matches_derived
#check sat_hardness_threshold_bracket_and_propagations_matches_derived
#check sat_hardness_clause_and_formula_combinatorics_matches_derived
#check sat_hardness_propagation_to_verify_and_crossover_brackets_matches_derived
#check sat_hardness_visits_per_decision_and_verify_linearity_matches_derived
#check sat_hardness_markov_scaling_and_unsat_decision_gaps_matches_derived
#check sat_hardness_visits_to_verify_sweep_and_doubling_window_matches_derived
#check sat_hardness_first_moment_decay_hierarchy_and_crossover_shifts_matches_derived
#check sat_hardness_easy_hard_easy_decision_visit_gaps_and_ratios_matches_derived
#check sat_hardness_unsat_verify_excess_and_crossover_span_matches_derived
#check sat_hardness_sq_decision_matches_derived
#check sat_hardness_clause_ratio_matches_derived

end PhysProof

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards
namespace PhysProof
assert_no_sorry sat3FirstMomentN60Test_consistent
assert_no_sorry sat3_bound_edge_is_theorem_backed
assert_no_sorry sat3_expected_count_n60_a55_lt
assert_no_sorry sat3_expected_count_tiny
assert_no_sorry sat3_markov_falsifier
assert_no_sorry sat3_popper_cell_observed_zero
assert_no_sorry sat3_easy_hard_easy_n60
assert_no_sorry sat3_unsat_side_harder
assert_no_sorry sat3_unsat_side_decreases
assert_no_sorry sat3_easy_hard_easy_visits_n60
assert_no_sorry sat3_falsifies_no_peak
assert_no_sorry sat3_a426_straddles_half
assert_no_sorry sat3_verify_n60_a426
assert_no_sorry sat3_p4_refuted_on_decisions
assert_no_sorry sat3_p4_refuted_on_propagations
assert_no_sorry sat3_search_exceeds_verify_100x
assert_no_sorry sat3_visits_ratio_bracket
assert_no_sorry sat3_crossover_drifts_down
assert_no_sorry sat3_crossover_flattens
assert_no_sorry sat3_slope_positive
assert_no_sorry sat3_doubling_between_12_and_14
assert_no_sorry sat_hardness_first_moment_bound_matches_derived
assert_no_sorry sat_hardness_verify_cost_asymmetry_matches_derived
assert_no_sorry sat_hardness_phase_transition_profile_matches_derived
assert_no_sorry sat_hardness_popper_cell_markov_matches_derived
assert_no_sorry sat_hardness_unsat_descent_and_crossover_matches_derived
assert_no_sorry sat_hardness_alpha60_first_moment_and_counts_matches_derived
assert_no_sorry sat_hardness_threshold_bracket_and_propagations_matches_derived
assert_no_sorry sat_hardness_clause_and_formula_combinatorics_matches_derived
assert_no_sorry sat_hardness_propagation_to_verify_and_crossover_brackets_matches_derived
assert_no_sorry sat_hardness_visits_per_decision_and_verify_linearity_matches_derived
assert_no_sorry sat_hardness_markov_scaling_and_unsat_decision_gaps_matches_derived
assert_no_sorry sat_hardness_visits_to_verify_sweep_and_doubling_window_matches_derived
assert_no_sorry sat_hardness_first_moment_decay_hierarchy_and_crossover_shifts_matches_derived
assert_no_sorry sat_hardness_easy_hard_easy_decision_visit_gaps_and_ratios_matches_derived
assert_no_sorry sat_hardness_unsat_verify_excess_and_crossover_span_matches_derived
assert_no_sorry sat_hardness_sq_decision_matches_derived
assert_no_sorry sat_hardness_clause_ratio_matches_derived
assert_pure_kernel sat3FirstMomentN60Test_consistent
assert_pure_kernel sat3_bound_edge_is_theorem_backed
assert_pure_kernel sat3_expected_count_n60_a55_lt
assert_pure_kernel sat3_expected_count_tiny
assert_pure_kernel sat3_markov_falsifier
assert_pure_kernel sat3_popper_cell_observed_zero
assert_pure_kernel sat3_easy_hard_easy_n60
assert_pure_kernel sat3_unsat_side_harder
assert_pure_kernel sat3_unsat_side_decreases
assert_pure_kernel sat3_easy_hard_easy_visits_n60
assert_pure_kernel sat3_falsifies_no_peak
assert_pure_kernel sat3_a426_straddles_half
assert_pure_kernel sat3_verify_n60_a426
assert_pure_kernel sat3_p4_refuted_on_decisions
assert_pure_kernel sat3_p4_refuted_on_propagations
assert_pure_kernel sat3_search_exceeds_verify_100x
assert_pure_kernel sat3_visits_ratio_bracket
assert_pure_kernel sat3_crossover_drifts_down
assert_pure_kernel sat3_crossover_flattens
assert_pure_kernel sat3_slope_positive
assert_pure_kernel sat3_doubling_between_12_and_14
assert_pure_kernel sat_hardness_first_moment_bound_matches_derived
assert_pure_kernel sat_hardness_verify_cost_asymmetry_matches_derived
assert_pure_kernel sat_hardness_phase_transition_profile_matches_derived
assert_pure_kernel sat_hardness_popper_cell_markov_matches_derived
assert_pure_kernel sat_hardness_unsat_descent_and_crossover_matches_derived
assert_pure_kernel sat_hardness_alpha60_first_moment_and_counts_matches_derived
assert_pure_kernel sat_hardness_threshold_bracket_and_propagations_matches_derived
assert_pure_kernel sat_hardness_clause_and_formula_combinatorics_matches_derived
assert_pure_kernel sat_hardness_propagation_to_verify_and_crossover_brackets_matches_derived
assert_pure_kernel sat_hardness_visits_per_decision_and_verify_linearity_matches_derived
assert_pure_kernel sat_hardness_markov_scaling_and_unsat_decision_gaps_matches_derived
assert_pure_kernel sat_hardness_visits_to_verify_sweep_and_doubling_window_matches_derived
assert_pure_kernel sat_hardness_first_moment_decay_hierarchy_and_crossover_shifts_matches_derived
assert_pure_kernel sat_hardness_easy_hard_easy_decision_visit_gaps_and_ratios_matches_derived
assert_pure_kernel sat_hardness_unsat_verify_excess_and_crossover_span_matches_derived
assert_pure_kernel sat_hardness_sq_decision_matches_derived
assert_pure_kernel sat_hardness_clause_ratio_matches_derived
end PhysProof
-- ============================================================
