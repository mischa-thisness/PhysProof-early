/- @dashboard
id: random_sat_first_moment
label: Random 3-SAT, First Moment (the 7/8 clause and its threshold)
phase: 10
difficulty: hard
blocks:
blockedBy:
witness_level: intended
domain: metamathematics
desc: The with-replacement random 3-SAT model — n variables, a clause is three independent uniform literals (Clause3 n = Literal n × Literal n × Literal n, so a clause may repeat a variable or contain a literal together with its negation), a formula is m independent clauses (Formula n m = Fin m → Clause3 n) — and the Franco–Paull first-moment bound on its satisfiable fraction, proved as finite counting over Fintype universes. (i) card_Clause3: there are (2n)³ clauses; litFalse_card: exactly n of the 2n literals are false under any fixed assignment σ; falsified_card: exactly n³ of the (2n)³ clauses are falsified by σ — a fraction of exactly 1/8 — and satisfied_card: the other 7n³ are satisfied. (ii) card_formula: |Formula n m| = ((2n)³)^m, and sat_by_card: exactly (7n³)^m formulas are satisfied by a fixed σ. (iii) The union bound satisfiable_card_le: at most 2^n (7n³)^m formulas are satisfiable at all, hence satProb_le: satProb n m ≤ 2^n (7/8)^m for every n ≥ 1 and every m, where satProb n m is the exact satisfiable fraction as a rational. (iv) first_moment_tendsto_zero: for every real α > log 2 / log(8/7) the bound 2^n (7/8)^(αn) → 0 as n → ∞, and first_moment_constant_bracket: that constant lies in (5.19, 5.20), from six Taylor terms of log(1 − 1/8) (Real.abs_log_sub_add_sum_range_le) against Mathlib's nine-digit bounds on log 2. (v) Three numeric cells at n = 60 that the session-904 experiment (scripts/sat-hardness.py, model W) tests — first_moment_n60_alpha55: at α = 5.5 the bound is below 0.085; first_moment_n60_alpha6: at α = 6 below 0.002; first_moment_n60_alpha7: 200 instances at α = 7 have expected satisfiable count below 10⁻³. (vi) The literature constants for the DISTINCT-variable model as documented ℚ defs — kkl_lower 3.52, mmz_cavity 4.2667, dkmp_upper 4.4898 — and bracket_consistent ordering them below first_moment_alpha 5.191. The bound gives the UNSAT side only; nothing here proves that a threshold exists. Zero sorrys, zero axioms.
relevance: Franco & Paull's 1983 first-moment argument is the oldest rigorous fact about random k-SAT and still the only elementary one — above clause density ≈ 5.19 almost every random 3-CNF is unsatisfiable. Mitchell, Selman & Levesque (AAAI 1992) and Kirkpatrick & Selman (Science 264, 1297) found the easy–hard–easy pattern with the hardest instances near density 4.26; Friedgut (J. AMS 12, 1017) proved the transition is sharp; Mézard, Parisi & Zecchina (Science 297, 812) predicted its location by the cavity method; Ding, Sly & Sun (Ann. Math. 196, 1) proved the satisfiability conjecture for all large k. For k = 3, distinct-variable threshold existence is now cited (Carenini 2026; OpenAI family 235); its exact numerical value and the local model-transfer proof are not supplied. The paper reads P versus NP as the polynomial-budget form of session 902's verification asymmetry, and the random-SAT phase transition is where that budget is measured experimentally. These theorems are the kernel-checked edge of that experiment: the exact 1/8 and the 2^n (7/8)^m bound are what Validation/SATHardnessTest.lean's TestablePrediction and its Popper cell (200 instances at α = 7, expected satisfiable count < 10⁻³) rest on.
diffRationale: Hard for the counting, not for the mathematics. The clause and formula counts are Finset combinatorics on a Pi type (Fintype.piFinset, Fintype.card_piFinset_const, Finset.card_biUnion_le, Finset.filter_product), and the exact 1/8 needs the false-literal count to be exactly n via an explicit embedding i ↦ (i, ¬σ i). The analytic part is rpow/exp bookkeeping (Real.rpow_def_of_pos, Real.tendsto_exp_atBot composed with Filter.Tendsto.atTop_mul_const_of_neg); the bracket is Real.abs_log_sub_add_sum_range_le at six terms plus Real.log_two_gt_d9 / Real.log_two_lt_d9 and linarith. The three numeric cells raise exponentiation.threshold to 1000 so norm_num may evaluate 7^420 — the option lifts a guard on numeral evaluation; nothing is assumed. Zero sorrys, zero axioms, every declaration assert_pure_kernel-guarded.
ref: Franco & Paull, Discrete Appl. Math. 5, 77 (1983); Chvátal & Reed, FOCS 1992; Mitchell, Selman & Levesque, AAAI 1992; Kirkpatrick & Selman, Science 264, 1297 (1994); Friedgut, J. AMS 12, 1017 (1999); Mézard, Parisi & Zecchina, Science 297, 812 (2002); Mertens, Mézard & Zecchina, Random Struct. Alg. 28, 340 (2006); Kaporis, Kirousis & Lalas, Random Struct. Alg. 28, 444 (2006); Díaz, Kirousis, Mitsche & Pérez-Giménez, Theor. Comput. Sci. 410, 2920 (2009); Ding, Sly & Sun, Ann. Math. 196, 1 (2022)
url: https://physproof.thisness.us/p-vs-np
links:
  - The Polynomial Haystack, Compiled (paper) | https://physproof.thisness.us/p-vs-np | paper
  - Kirkpatrick & Selman 1994, Critical behavior in the satisfiability of random Boolean expressions | https://doi.org/10.1126/science.264.5163.1297 | paper
  - Friedgut 1999, Sharp thresholds of graph properties, and the k-SAT problem | https://doi.org/10.1090/S0894-0347-99-00305-7 | paper
  - Mézard, Parisi & Zecchina 2002, Analytic and algorithmic solution of random satisfiability problems | https://doi.org/10.1126/science.1073287 | paper
  - Ding, Sly & Sun 2022, Proof of the satisfiability conjecture for large k | https://doi.org/10.4007/annals.2022.196.1.1 | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-09-11
-/

/- NARRATIVE
Random 3-SAT is the laboratory in which the cost of search is measured. Mitchell,
Selman & Levesque (AAAI 1992) and Kirkpatrick & Selman (Science 264, 1297) drew
the picture every later paper reproduces: fix n variables, draw m random
3-clauses, and plot the fraction of satisfiable formulas against the clause
density α = m/n. The fraction falls from one to zero across a narrow window near
α ≈ 4.26, and the running time of every complete solver peaks inside that window
— the easy–hard–easy pattern. Friedgut (J. AMS 12, 1017) proved the window is
sharp; Mézard, Parisi & Zecchina (Science 297, 812) located it at 4.267 by the
cavity method of spin-glass physics; Ding, Sly & Sun (Ann. Math. 196, 1) proved
that prediction for all large k. For k = 3, existence in the distinct-variable model is now a cited result
(Carenini 2026; OpenAI family 235). Its exact numerical value is not supplied,
and the transfer to this repeated-variable model is not formalized here. The
paper *The Polynomial Haystack, Compiled* (Papers/p-vs-np/) reads P versus NP as
the polynomial-budget form of session 902's verification asymmetry, and the phase
transition is where that budget is measured. This module proves the one part of
the picture that is elementary: the first-moment bound of Franco & Paull (1983).

THE MODEL, EXACTLY (`Literal`, `Clause3`, `Formula`, `satisfies`, `Formula.Sat`,
`satisfiable`, `satProb`). A literal is a variable with a sign, `Fin n × Bool`; a
clause is three literals, `Literal n × Literal n × Literal n`; a formula is
`Fin m → Clause3 n`. Every clause and every formula is drawn uniformly, so
counting formulas IS the probability model, and `satProb n m` is the exact
satisfiable fraction as a rational: the number of satisfiable formulas over
`((2n)³)^m`. This is the WITH-REPLACEMENT model — the three literals of a clause
are independent, so a clause may repeat a variable or contain a literal together
with its negation. It is exactly the model the session-904 experiment
`scripts/sat-hardness.py` samples as "model W", and the model every theorem in
this file is about.

THE 1/8 (`litFalse_card`, `falsified_card`, `satisfied_card`). Fix an assignment σ.
Of the 2n literals exactly n are false under σ — one per variable, the one with
the wrong sign — and a clause is falsified iff all three of its literals are
false, so exactly n³ of the (2n)³ clauses are falsified: a fraction of exactly
1/8, with 7n³ satisfied. The count is a cube because the three literal slots are
independent; that independence is what "with replacement" buys.

THE UNION BOUND (`sat_by_card`, `satisfiable_card_le`, `satProb_le`). Exactly
(7n³)^m formulas are satisfied by a fixed σ — a product over the m clause slots
(`Fintype.piFinset`). A satisfiable formula is satisfied by at least one of the
2^n assignments, so at most 2^n (7n³)^m formulas are satisfiable at all: the
first moment of the number of satisfying assignments bounds the probability
that there is one. Dividing by ((2n)³)^m gives satProb n m ≤ 2^n (7/8)^m, for
every n ≥ 1 and every m. Nothing probabilistic is assumed; the theorem is a
statement about finite sets.

WHAT THE LIMIT SAYS, AND DOES NOT (`first_moment_tendsto_zero`,
`first_moment_constant_bracket`, `first_moment_alpha`). Write m = αn. The bound
2^n (7/8)^(αn) = exp(n (log 2 − α log(8/7))) tends to zero exactly when
α > log 2 / log(8/7), and that constant is bracketed in (5.19, 5.20) by six
Taylor terms of log(1 − 1/8) against Mathlib's nine-digit bounds on log 2. So
above density 5.2 the satisfiable fraction vanishes as n grows: the UNSAT side of
the transition. Below 5.19 the bound says nothing — it is a ceiling, and a
ceiling above 1 is no information; it says nothing about where the transition
sits, and nothing about whether a sharp threshold exists for this model at all.
That existence is a permanent-by-design sorry in
`Foundations/Metatheory/PvsNPCompiled.lean`, not in this file.

THE THREE CELLS (`first_moment_n60_alpha55`, `first_moment_n60_alpha6`,
`first_moment_n60_alpha7`). At n = 60 the bound is a rational the kernel can
evaluate: 2^60 (7/8)^330 < 0.085 at α = 5.5, 2^60 (7/8)^360 < 0.002 at α = 6, and
200 · 2^60 (7/8)^420 < 10⁻³ at α = 7 — the expected number of satisfiable
formulas among 200 sampled instances is below one in a thousand. That last cell
is the Popper cell of `Validation/SATHardnessTest.lean`: a satisfiable instance
found at α = 7 means either the sampler is not model W or the theorem is wrong,
and the theorem is kernel-checked.

THE LITERATURE CONSTANTS (`kkl_lower`, `mmz_cavity`, `dkmp_upper`,
`bracket_consistent`). The rigorous bracket 3.52 ≤ α_c ≤ 4.4898 (Kaporis–
Kirousis–Lalas; Díaz–Kirousis–Mitsche–Pérez-Giménez) and the cavity prediction
4.2667 (Mertens–Mézard–Zecchina) are transcribed as ℚ defs with citations — the
s763 rule: literature constants are ℚ defs, not `Measurement` records — and
`bracket_consistent` orders them, 3.52 < 4.2667 < 4.4898 < 5.191. That is
arithmetic on four numbers and nothing more.

Honest scope. (1) The literature constants refer to the DISTINCT-VARIABLE model
(three distinct variables, random signs — the experiment's "model D"). The two
models are believed to share their threshold, but that equivalence is not
formalized here; `bracket_consistent` only orders the numbers. (2) The
first-moment bound is the UNSAT side only. Nothing here proves a threshold
exists, sharp or otherwise, for either model. (3) The experiment's finite-size
crossover at n ≤ 100, near α ≈ 4.24, is NOT the asymptotic threshold; it is a
finite-n effect the bound cannot see — at n = 60 the bound is below 1 only for
α above ≈ 5.19 (the inline test at α = 5 shows it above 1). (4) Everything is
finite counting, so `decide` could in principle close small instances; in
practice `Finset.univ` over a Pi type does not reduce, so the inline tests use
the theorems, and `native_decide` is used nowhere.
-/

/- PLAIN
Picture a haystack of every possible three-clause puzzle over n switches, and ask what fraction of the stack has at least one switch setting that satisfies every clause. This file counts instead of guessing. Any single switch setting breaks exactly one clause in eight — the clause whose three demands all point the wrong way — so it survives a random m-clause puzzle in exactly (7/8)^m of the stack, and since there are only 2^n settings to try, the fraction of solvable puzzles is at most 2^n × (7/8)^m. Once there are more than about 5.19 clauses per switch that ceiling shrinks to nothing as n grows: almost every puzzle is unsolvable, and no cleverness in the search can find what is not there. Below that density the count says nothing at all — it is a ceiling, not a floor — and the famous cliff near 4.27 clauses per switch, where real solvers slow to a crawl, lies well below it. The file also checks three concrete cells at n = 60 that a sampling experiment tests, and it transcribes the published estimates of where the cliff actually is, ordering them below the ceiling.
confidence: 82
breaks: the "haystack" is the with-replacement model, in which a clause may name the same switch twice or ask for a switch and its opposite — the published cliff numbers were measured on the distinct-variable model, and the file only orders the two sets of numbers, it does not prove the models agree; and "shrinks to nothing" is a limit in n, so at any fixed n the ceiling is a number, not zero.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="10" y1="66" x2="74" y2="66" stroke="var(--text3)"/>
  <line x1="10" y1="66" x2="10" y2="12" stroke="var(--text3)"/>
  <path d="M10 16 C 22 16, 26 17, 30 41 S 38 66, 74 66" stroke="var(--green)" stroke-width="2"/>
  <path d="M10 12 C 26 12, 38 34, 45 66" stroke="var(--red)" stroke-dasharray="2.5 2"/>
  <line x1="45" y1="66" x2="74" y2="66" stroke="var(--red)" stroke-dasharray="2.5 2"/>
  <line x1="30" y1="14" x2="30" y2="66" stroke="var(--amber)" stroke-dasharray="1.5 2" stroke-width="1.2"/>
  <text x="12" y="10" font-size="6" fill="var(--text3)" stroke="none">sat fraction</text>
  <text x="48" y="24" font-size="6" fill="var(--red)" stroke="none">2ⁿ(7/8)ᵐ</text>
  <text x="23" y="75" font-size="6" fill="var(--amber)" stroke="none">4.27</text>
  <text x="41" y="75" font-size="6" fill="var(--red)" stroke="none">5.19</text>
  <text x="64" y="75" font-size="6" fill="var(--text3)" stroke="none">α</text>
</svg>
-/

/- REFERENCES
PAPER: Franco & Paull, "Probabilistic analysis of the Davis Putnam procedure for solving the satisfiability problem", Discrete Appl. Math. 5, 77 (1983)
  url: https://doi.org/10.1016/0166-218X(83)90017-3
  doi: 10.1016/0166-218X(83)90017-3
  "The first-moment argument: the expected number of satisfying assignments of a random k-CNF is 2^n (1 − 2^(−k))^m, so above density log 2 / log(1 − 2^(−k))⁻¹ almost every formula is unsatisfiable. `satProb_le` is that bound for k = 3, as finite counting; `first_moment_tendsto_zero` is its limit."

PAPER: Chvátal & Reed, "Mick gets some (the odds are on his side)", Proc. 33rd FOCS, 620 (1992)
  url: https://doi.org/10.1109/SFCS.1992.267789
  doi: 10.1109/SFCS.1992.267789
  "The first rigorous two-sided bounds on the 3-SAT transition (satisfiable w.h.p. below 3.003, unsatisfiable above 5.19), the lower side by analysing a simple algorithm. Not formalized; the upper side is the first-moment bound this module proves."

PAPER: Mitchell, Selman & Levesque, "Hard and easy distributions of SAT problems", Proc. AAAI-92, 459 (1992)
  url: https://cdn.aaai.org/AAAI/1992/AAAI92-071.pdf
  "The easy–hard–easy pattern: random 3-SAT instances are hardest for complete solvers near the density where half of them are satisfiable. The empirical picture the session-904 experiment reproduces at n ≤ 100."

PAPER: Kirkpatrick & Selman, "Critical behavior in the satisfiability of random Boolean expressions", Science 264, 1297 (1994)
  url: https://doi.org/10.1126/science.264.5163.1297
  doi: 10.1126/science.264.5163.1297
  "Finite-size scaling of the random k-SAT transition, with the 3-SAT crossover located near α ≈ 4.26 and the window narrowing with n. The finite-size caveat in this module's honest scope is theirs."

PAPER: Friedgut, "Sharp thresholds of graph properties, and the k-SAT problem" (with an appendix by Bourgain), J. Amer. Math. Soc. 12, 1017 (1999)
  url: https://doi.org/10.1090/S0894-0347-99-00305-7
  doi: 10.1090/S0894-0347-99-00305-7
  "The transition is sharp: there is a sequence α_c(n) such that the satisfiable fraction jumps from 1 to 0 in a window of vanishing width around it. The existence of a limiting constant is NOT proved there and is not proved here; the repeated-variable threshold statement remains a permanent admission in `Foundations/Metatheory/PvsNPCompiled.lean`. C17a separately cites the new distinct-variable result."

PAPER: Mézard, Parisi & Zecchina, "Analytic and algorithmic solution of random satisfiability problems", Science 297, 812 (2002)
  url: https://doi.org/10.1126/science.1073287
  doi: 10.1126/science.1073287
  "The cavity-method (one-step replica-symmetry-breaking) prediction α_c ≈ 4.267 for 3-SAT and the survey-propagation algorithm. Non-rigorous; transcribed here through Mertens–Mézard–Zecchina's refined value `mmz_cavity`."

PAPER: Mertens, Mézard & Zecchina, "Threshold values of random K-SAT from the cavity method", Random Struct. Alg. 28, 340 (2006)
  url: https://doi.org/10.1002/rsa.20090
  doi: 10.1002/rsa.20090
  "The refined cavity value α_c ≈ 4.2667 for 3-SAT, the source of `mmz_cavity`. A prediction, not a theorem."

PAPER: Kaporis, Kirousis & Lalas, "The probabilistic analysis of a greedy satisfiability algorithm", Random Struct. Alg. 28, 444 (2006)
  url: https://doi.org/10.1002/rsa.20104
  doi: 10.1002/rsa.20104
  "Random 3-SAT is satisfiable w.h.p. below density 3.52 (independently Hajiaghayi & Sorkin 2003), by analysing a greedy algorithm — the best rigorous lower bound, the source of `kkl_lower`. Distinct-variable model."

PAPER: Díaz, Kirousis, Mitsche & Pérez-Giménez, "On the satisfiability threshold of formulas with three literals per clause", Theor. Comput. Sci. 410, 2920 (2009)
  url: https://doi.org/10.1016/j.tcs.2009.02.020
  doi: 10.1016/j.tcs.2009.02.020
  "Random 3-SAT is unsatisfiable w.h.p. above density 4.4898, by a weighted second-moment refinement of the first-moment count — the best rigorous upper bound, the source of `dkmp_upper`. Distinct-variable model."

PAPER: Ding, Sly & Sun, "Proof of the satisfiability conjecture for large k", Ann. of Math. 196, 1 (2022)
  url: https://doi.org/10.4007/annals.2022.196.1.1
  doi: 10.4007/annals.2022.196.1.1
  "For all k ≥ k₀ the random k-SAT threshold exists and equals the cavity-method prediction. k = 3 is not covered by that paper. Distinct-variable k = 3 existence is now cited from Carenini (2026) and OpenAI family 235; a repeated-variable model-transfer proof is absent here."

PAPER: Coja-Oghlan & Panagiotou, "The asymptotic k-SAT threshold", Adv. Math. 288, 985 (2016)
  url: https://doi.org/10.1016/j.aim.2015.11.007
  doi: 10.1016/j.aim.2015.11.007
  "The k-SAT threshold to within an additive error tending to zero as k → ∞, by a second-moment argument; the step between the first moment proved here and the Ding–Sly–Sun exact result."
-/

import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.Fintype.Pi
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Analysis.SpecialFunctions.Log.Deriv
import Mathlib.Analysis.Complex.ExponentialBounds
import Mathlib.Analysis.SpecificLimits.Normed
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

/-!
# PhysProof.Foundations.Complexity.RandomSAT

Random 3-SAT with replacement, and the Franco–Paull (1983) first-moment bound
on its satisfiable fraction, proved as finite counting. Companion paper:
*The Polynomial Haystack, Compiled* (`Papers/p-vs-np/`), which reads P versus NP
as the polynomial-budget form of session 902's verification asymmetry
(`Foundations/Interpretability/VerificationAsymmetry.lean`).

## The model — read this first

* **With replacement.** A clause is three *independent* uniform literals,
  `Clause3 n = Literal n × Literal n × Literal n` with `Literal n = Fin n × Bool`.
  A clause may therefore repeat a variable, and may contain a literal together
  with its negation (such a clause is satisfied by every assignment). A formula
  is `m` independent clauses, `Formula n m = Fin m → Clause3 n`. Uniform sampling
  of this finite type is the probability model, so `satProb n m` — the number of
  satisfiable formulas over `((2n)³)^m`, in `ℚ` — is the exact satisfiable
  fraction. This is the model the session-904 experiment
  `scripts/sat-hardness.py` samples as **model W**, and the model every theorem
  below is about. For a fixed assignment exactly `n³` of the `(2n)³` clauses are
  falsified (`falsified_card`): the probability `1/8` is exact, and the cube is
  what independence of the three slots buys.
* **The literature constants are for the other model.** `kkl_lower` (3.52),
  `mmz_cavity` (4.2667) and `dkmp_upper` (4.4898) were established for the
  **distinct-variable** model (three distinct variables, random signs — the
  experiment's **model D**). The two models are believed to share their
  threshold; that equivalence is not formalized here, and `bracket_consistent`
  only orders the four rational numbers.
* **UNSAT side only.** The first-moment bound says that above density
  `log 2 / log(8/7) ≈ 5.19` the satisfiable fraction tends to zero. It says
  nothing below that density, nothing about where the transition sits, and
  nothing about whether a threshold exists. The existence of a threshold for
  this model is a permanent-by-design sorry in
  `Foundations/Metatheory/PvsNPCompiled.lean`, not in this file.
* **No `decide` on `satisfiable`, no `native_decide` anywhere.** `Finset.univ`
  over the Pi type `Formula n m` does not reduce under `decide`; the inline
  tests instantiate the theorems instead. The three numeric cells at `n = 60`
  raise `exponentiation.threshold` (default 256) to 1000 so that `norm_num` is
  allowed to evaluate `7^420`; the option lifts a guard on numeral evaluation
  and assumes nothing.

## Main definitions

- `Literal n`, `Clause3 n`, `Formula n m` — the with-replacement model
- `litTrue σ l`, `satisfies σ c` — literal and clause evaluation under `σ`
- `Formula.Sat F σ` — every clause of `F` is satisfied by `σ` (decidable)
- `satisfiable n m` — the `Finset` of satisfiable formulas
- `satProb n m : ℚ` — the exact satisfiable fraction
- `kkl_lower`, `mmz_cavity`, `dkmp_upper`, `first_moment_alpha : ℚ` — the four
  documented constants (s763 rule: ℚ defs with citations, not `Measurement`s)

## Main results

| Theorem | Reading |
|---|---|
| `card_Clause3` | `(2n)³` clauses |
| `litFalse_card` | exactly `n` of the `2n` literals are false under a fixed `σ` |
| `card_filter_and3` | a conjunction of three coordinate predicates on a triple counts as a product |
| `falsified_card` | exactly `n³` clauses are falsified by a fixed `σ` — the `1/8` |
| `satisfied_card` | exactly `7n³` clauses are satisfied by a fixed `σ` |
| `card_formula` | `((2n)³)^m` formulas |
| `sat_by_card` | exactly `(7n³)^m` formulas are satisfied by a fixed `σ` |
| `satisfiable_card_le` | union bound: at most `2^n (7n³)^m` satisfiable formulas |
| `satProb_le` | `satProb n m ≤ 2^n (7/8)^m` for `n ≥ 1` |
| `first_moment_n60_alpha55` | `2^60 (7/8)^330 < 0.085` |
| `first_moment_n60_alpha6` | `2^60 (7/8)^360 < 0.002` |
| `first_moment_n60_alpha7` | `200 · 2^60 (7/8)^420 < 10⁻³` |
| `bracket_consistent` | `kkl_lower < mmz_cavity < dkmp_upper < first_moment_alpha` |
| `first_moment_tendsto_zero` | `α > log 2 / log(8/7)` ⟹ `2^n (7/8)^(αn) → 0` |
| `first_moment_constant_bracket` | `5.19 < log 2 / log(8/7) < 5.20` |

## What is not claimed

No threshold, no location of one, no statement below density `5.19`, no
statement about the distinct-variable model, and no statement about running
time. The finite-size crossover the experiment measures at `n ≤ 100`
(`α ≈ 4.24`) is a finite-`n` effect this bound cannot see.
-/

namespace PhysProof.RandomSAT

open Finset Filter Topology

/-! ## The with-replacement model -/

/-- A literal over `n` variables: a variable index and a sign. `(i, true)` is
    the positive literal `xᵢ`, `(i, false)` its negation `¬xᵢ`. There are
    `2n` literals. -/
abbrev Literal (n : ℕ) := Fin n × Bool

/-- A 3-clause **with replacement**: three independent literals. The three
    slots may name the same variable, and may hold a literal together with its
    negation. There are `(2n)³` clauses (`card_Clause3`), and uniform sampling
    of this type is the experiment's "model W" (`scripts/sat-hardness.py`). -/
abbrev Clause3 (n : ℕ) := Literal n × Literal n × Literal n

/-- A random 3-CNF with `m` clauses over `n` variables: `m` independent
    clauses. There are `((2n)³)^m` formulas (`card_formula`); uniform sampling
    of this type is the probability model. -/
abbrev Formula (n m : ℕ) := Fin m → Clause3 n

/-- A literal is true under the assignment `σ` when the variable's value agrees
    with the literal's sign. -/
def litTrue {n : ℕ} (σ : Fin n → Bool) (l : Literal n) : Bool := σ l.1 == l.2

/-- A clause is satisfied by `σ` when at least one of its three literals is
    true under `σ`. -/
def satisfies {n : ℕ} (σ : Fin n → Bool) (c : Clause3 n) : Bool :=
  litTrue σ c.1 || litTrue σ c.2.1 || litTrue σ c.2.2

/-- `F.Sat σ`: every clause of `F` is satisfied by `σ`. A finite conjunction of
    `Bool` equalities, hence decidable (`instDecidableFormulaSat`). -/
def Formula.Sat {n m : ℕ} (F : Formula n m) (σ : Fin n → Bool) : Prop :=
  ∀ i, satisfies σ (F i) = true

/-- Satisfaction of a fixed formula by a fixed assignment is decidable — a
    `Fintype`-bounded `∀` over `Fin m` of a `Bool` equality. (Decidability is
    data, so it is an instance, not a theorem.) -/
instance instDecidableFormulaSat {n m : ℕ} (F : Formula n m) (σ : Fin n → Bool) :
    Decidable (F.Sat σ) := by
  unfold Formula.Sat
  infer_instance

/-- The `Finset` of satisfiable formulas: those with at least one satisfying
    assignment among the `2^n`. Membership is decidable, but `Finset.univ` over
    the Pi type `Formula n m` does not reduce under `decide` — reason about this
    set through `satisfiable_card_le`, not by evaluation. -/
def satisfiable (n m : ℕ) : Finset (Formula n m) :=
  Finset.univ.filter (fun F => ∃ σ : Fin n → Bool, F.Sat σ)

/-- **The exact satisfiable fraction** of the with-replacement model: the
    number of satisfiable formulas over the number of formulas, in `ℚ`.
    Because every formula is equally likely, this rational IS the probability
    that a uniformly random `m`-clause 3-CNF over `n` variables is satisfiable.

    **Disclosure.** This is the WITH-REPLACEMENT model (`Clause3 n` is three
    independent uniform literals; a clause may repeat a variable or contain a
    literal and its negation) — the experiment's "model W". The literature
    constants `kkl_lower`, `mmz_cavity`, `dkmp_upper` refer to the
    distinct-variable model ("model D"); the two are believed to share their
    threshold, but that is not formalized here. The bound `satProb_le` is exact
    for this model because a fixed assignment falsifies exactly `n³` of the
    `(2n)³` clauses (`falsified_card`), i.e. with probability exactly `1/8`. -/
def satProb (n m : ℕ) : ℚ := (satisfiable n m).card / Fintype.card (Formula n m)

/-! ## Counting clauses -/

/-- **`(2n)³` clauses.** `Literal n` has `2n` elements and a clause is an
    ordered triple of literals. -/
theorem card_Clause3 (n : ℕ) : Fintype.card (Clause3 n) = (2 * n) ^ 3 := by
  simp only [Fintype.card_prod, Fintype.card_fin, Fintype.card_bool]
  ring

/-- **Exactly `n` literals are false under a fixed assignment.** For each
    variable `i` exactly one of `(i, true)`, `(i, false)` disagrees with `σ i`;
    the map `i ↦ (i, ¬σ i)` is an injection whose image is the set of false
    literals. Counts the `Finset` of literals `l` with `litTrue σ l = false`. -/
theorem litFalse_card {n : ℕ} (σ : Fin n → Bool) :
    (Finset.univ.filter (fun l : Literal n => litTrue σ l = false)).card = n := by
  have h : Finset.univ.filter (fun l : Literal n => litTrue σ l = false) =
      Finset.univ.map ⟨fun i : Fin n => ((i, !σ i) : Literal n),
        fun i j hij => (Prod.mk.inj hij).1⟩ := by
    apply Finset.ext
    rintro ⟨i, b⟩
    constructor
    · intro hl
      have hb := (Finset.mem_filter.mp hl).2
      refine Finset.mem_map.mpr ⟨i, Finset.mem_univ _, ?_⟩
      change (i, !σ i) = (i, b)
      cases b <;> cases hσ : σ i <;> simp_all [litTrue]
    · intro hl
      obtain ⟨j, _, he⟩ := Finset.mem_map.mp hl
      change (j, !σ j) = (i, b) at he
      rcases Prod.mk.inj he with ⟨rfl, rfl⟩
      exact Finset.mem_filter.mpr ⟨Finset.mem_univ _, by simp [litTrue]⟩
  rw [h, Finset.card_map, Finset.card_univ, Fintype.card_fin]

/-- **A conjunction of three coordinate predicates on a triple counts as a
    product.** The number of `(a, b, c)` with `p a ∧ q b ∧ r c` is the product
    of the three coordinate counts — `Finset.filter_product` twice. This is the
    combinatorial content of "the three literal slots are independent". -/
theorem card_filter_and3 {α β γ : Type*} [Fintype α] [Fintype β] [Fintype γ]
    (p : α → Prop) (q : β → Prop) (r : γ → Prop)
    [DecidablePred p] [DecidablePred q] [DecidablePred r] :
    (Finset.univ.filter (fun x : α × β × γ => p x.1 ∧ q x.2.1 ∧ r x.2.2)).card =
      (Finset.univ.filter p).card * ((Finset.univ.filter q).card * (Finset.univ.filter r).card) := by
  rw [← Finset.card_product, ← Finset.card_product, ← Finset.filter_product,
    ← Finset.filter_product, Finset.univ_product_univ, Finset.univ_product_univ]

/-- **The `1/8`: exactly `n³` clauses are falsified by a fixed assignment.**
    A clause is falsified iff all three of its literals are false
    (`Bool.or_eq_false_iff`), and each slot has exactly `n` false literals
    (`litFalse_card`), so the count is `n · n · n` (`card_filter_and3`). Out of
    `(2n)³` clauses (`card_Clause3`) that is a fraction of exactly `1/8`. Counts
    the `Finset` of clauses `c` with `satisfies σ c = false`. -/
theorem falsified_card {n : ℕ} (σ : Fin n → Bool) :
    (Finset.univ.filter (fun c : Clause3 n => satisfies σ c = false)).card = n ^ 3 := by
  have hpred : ∀ c : Clause3 n, satisfies σ c = false ↔
      (litTrue σ c.1 = false ∧ litTrue σ c.2.1 = false ∧ litTrue σ c.2.2 = false) := by
    intro c
    simp [satisfies, Bool.or_eq_false_iff, and_assoc]
  rw [Finset.filter_congr (fun c _ => hpred c),
    card_filter_and3 (fun l : Literal n => litTrue σ l = false)
      (fun l : Literal n => litTrue σ l = false) (fun l : Literal n => litTrue σ l = false),
    litFalse_card]
  ring

/-- **Exactly `7n³` clauses are satisfied by a fixed assignment.** The
    complement of `falsified_card` inside the `(2n)³ = 8n³` clauses
    (`Finset.card_filter_add_card_filter_not`). Counts the `Finset` of clauses
    `c` with `satisfies σ c = true`. -/
theorem satisfied_card {n : ℕ} (σ : Fin n → Bool) :
    (Finset.univ.filter (fun c : Clause3 n => satisfies σ c = true)).card = 7 * n ^ 3 := by
  have h := Finset.card_filter_add_card_filter_not
    (s := (Finset.univ : Finset (Clause3 n))) (p := fun c => satisfies σ c = true)
  simp only [Bool.not_eq_true] at h
  rw [falsified_card, Finset.card_univ, card_Clause3] at h
  have h8 : (2 * n) ^ 3 = 8 * n ^ 3 := by ring
  omega

/-! ## Counting formulas -/

/-- **`((2n)³)^m` formulas.** A formula is a function `Fin m → Clause3 n`
    (`Fintype.card_fun`). -/
theorem card_formula (n m : ℕ) : Fintype.card (Formula n m) = ((2 * n) ^ 3) ^ m := by
  rw [Fintype.card_fun, card_Clause3, Fintype.card_fin]

/-- **Exactly `(7n³)^m` formulas are satisfied by a fixed assignment.** `F.Sat σ`
    says each of the `m` clause slots holds one of the `7n³` clauses satisfied
    by `σ` (`satisfied_card`), so the satisfied formulas are the product
    `Fintype.piFinset` of `m` copies of that set
    (`Fintype.card_piFinset_const`). Counts the `Finset` of formulas `F` with
    `F.Sat σ`. -/
theorem sat_by_card {n m : ℕ} (σ : Fin n → Bool) :
    (Finset.univ.filter (fun F : Formula n m => F.Sat σ)).card = (7 * n ^ 3) ^ m := by
  have h : Finset.univ.filter (fun F : Formula n m => F.Sat σ) =
      Fintype.piFinset (fun _ : Fin m =>
        Finset.univ.filter (fun c : Clause3 n => satisfies σ c = true)) := by
    apply Finset.ext
    intro F
    constructor
    · intro h
      exact Fintype.mem_piFinset.mpr fun i =>
        Finset.mem_filter.mpr ⟨Finset.mem_univ _, (Finset.mem_filter.mp h).2 i⟩
    · intro h
      exact Finset.mem_filter.mpr ⟨Finset.mem_univ _, fun i =>
        (Finset.mem_filter.mp (Fintype.mem_piFinset.mp h i)).2⟩
  rw [h, Fintype.card_piFinset_const, satisfied_card]

/-- **The union bound: at most `2^n (7n³)^m` satisfiable formulas.** A
    satisfiable formula is satisfied by at least one of the `2^n` assignments
    `σ`, so `satisfiable n m` is contained in the union over `σ` of the sets
    counted by `sat_by_card`, and a union is at most the sum of its parts
    (`Finset.card_biUnion_le`). This is the first moment of the number of
    satisfying assignments — `E[#σ : F.Sat σ] = 2^n (7/8)^m` — read as a bound
    on the probability that the number is positive. -/
theorem satisfiable_card_le (n m : ℕ) :
    (satisfiable n m).card ≤ 2 ^ n * (7 * n ^ 3) ^ m := by
  have hsub : satisfiable n m ⊆
      Finset.univ.biUnion (fun σ : Fin n → Bool =>
        Finset.univ.filter (fun F : Formula n m => F.Sat σ)) := by
    intro F hF
    simp only [satisfiable, Finset.mem_filter, Finset.mem_univ, true_and] at hF
    obtain ⟨σ, hσ⟩ := hF
    simp only [Finset.mem_biUnion, Finset.mem_univ, true_and, Finset.mem_filter]
    exact ⟨σ, hσ⟩
  calc (satisfiable n m).card ≤ _ := Finset.card_le_card hsub
    _ ≤ ∑ σ : Fin n → Bool, (Finset.univ.filter (fun F : Formula n m => F.Sat σ)).card :=
        Finset.card_biUnion_le
    _ = ∑ _σ : Fin n → Bool, (7 * n ^ 3) ^ m := by simp only [sat_by_card]
    _ = 2 ^ n * (7 * n ^ 3) ^ m := by
        simp [Finset.sum_const, Finset.card_univ]

/-- **The Franco–Paull first-moment bound.** For `n ≥ 1` and every `m`,
    `satProb n m ≤ 2^n (7/8)^m`: divide `satisfiable_card_le` by the
    `((2n)³)^m` formulas of `card_formula` and use `7n³ = (7/8)(2n)³`. The
    hypothesis `0 < n` only keeps the denominator positive (with `n = 0` there
    are no literals and the model is empty). Exact for the with-replacement
    model because the `1/8` of `falsified_card` is exact; the bound is a
    ceiling, and says nothing where it exceeds `1` (every `m < 5.19 n`, roughly
    — see the inline test at `n = 60, m = 300`). -/
theorem satProb_le (n m : ℕ) (hn : 0 < n) : satProb n m ≤ 2 ^ n * (7 / 8 : ℚ) ^ m := by
  unfold satProb
  rw [card_formula, div_le_iff₀ (by positivity)]
  have hcast : ((satisfiable n m).card : ℚ) ≤ 2 ^ n * (7 * (n : ℚ) ^ 3) ^ m := by
    exact_mod_cast satisfiable_card_le n m
  calc ((satisfiable n m).card : ℚ) ≤ 2 ^ n * (7 * (n : ℚ) ^ 3) ^ m := hcast
    _ = 2 ^ n * ((7 / 8 : ℚ) * (2 * (n : ℚ)) ^ 3) ^ m := by
        rw [show (7 * (n : ℚ) ^ 3) = (7 / 8) * (2 * (n : ℚ)) ^ 3 by ring]
    _ = 2 ^ n * (7 / 8 : ℚ) ^ m * ((((2 * n) ^ 3) ^ m : ℕ) : ℚ) := by
        push_cast
        rw [mul_pow, mul_assoc]

/-! ## Numerics at the experiment's cells

The three cells the session-904 experiment (`scripts/sat-hardness.py`, model W)
tests at `n = 60`. Lean's default `exponentiation.threshold` is 256, which stops
`norm_num` from evaluating `7^330`, `7^360`, `7^420` and `8^420`; the option is
raised to 1000 for each theorem. It only lifts a guard on numeral evaluation —
the kernel still checks the arithmetic, and nothing is assumed. -/

set_option exponentiation.threshold 1000 in
/-- **Cell 1: `α = 5.5` at `n = 60`.** `2^60 (7/8)^330 < 0.085` — a random
    330-clause 3-CNF over 60 variables is satisfiable with probability below
    8.5 %. Exact rational arithmetic; the bound is tight to the third digit
    (its value is ≈ 0.0841). -/
theorem first_moment_n60_alpha55 : (2 : ℚ) ^ 60 * (7 / 8 : ℚ) ^ 330 < 85 / 1000 := by norm_num

set_option exponentiation.threshold 1000 in
/-- **Cell 2: `α = 6` at `n = 60`.** `2^60 (7/8)^360 < 0.002` — below 0.2 %. -/
theorem first_moment_n60_alpha6 : (2 : ℚ) ^ 60 * (7 / 8 : ℚ) ^ 360 < 2 / 1000 := by norm_num

set_option exponentiation.threshold 1000 in
/-- **Cell 3, the Popper cell: `α = 7` at `n = 60`, 200 instances.**
    `200 · 2^60 (7/8)^420 < 10⁻³` — among 200 independently sampled
    420-clause formulas over 60 variables the expected number of satisfiable
    ones is below one in a thousand. `Validation/SATHardnessTest.lean` tests
    this cell: a satisfiable instance found there means the sampler is not
    model W or this theorem is wrong. -/
theorem first_moment_n60_alpha7 : 200 * ((2 : ℚ) ^ 60 * (7 / 8 : ℚ) ^ 420) < 1 / 1000 := by
  norm_num

/-! ## The literature constants (distinct-variable model)

Four rational constants transcribed with citations — the s763 rule: literature
constants are ℚ `def`s, not `Measurement` records (a `Measurement` with
`uncertainty := 0` would assert an exactness these bounds and predictions do not
carry). The first three refer to the DISTINCT-VARIABLE model; the fourth is this
file's own constant. -/

/-- Kaporis–Kirousis–Lalas 2006 (Random Struct. Alg. 28, 444; independently
    Hajiaghayi–Sorkin 2003): random 3-SAT in the distinct-variable model is
    satisfiable w.h.p. below `α = 3.52`. A rigorous lower bound on the
    threshold, by analysing a greedy algorithm. -/
def kkl_lower : ℚ := 352 / 100

/-- Díaz–Kirousis–Mitsche–Pérez-Giménez 2009 (Theor. Comput. Sci. 410, 2920):
    random 3-SAT in the distinct-variable model is unsatisfiable w.h.p. above
    `α = 4.4898`. A rigorous upper bound on the threshold, by a weighted
    second-moment refinement of the first-moment count. -/
def dkmp_upper : ℚ := 44898 / 10000

/-- Mertens–Mézard–Zecchina 2006 (Random Struct. Alg. 28, 340): the
    cavity-method prediction `α_c ≈ 4.2667` for 3-SAT. Non-rigorous — a
    statistical-physics prediction, not a theorem. -/
def mmz_cavity : ℚ := 42667 / 10000

/-- The first-moment constant `log 2 / log(8/7) ≈ 5.191`, above which
    `satProb_le` forces the satisfiable fraction to `0` as `n → ∞`
    (`first_moment_tendsto_zero`); bracketed rigorously in `(5.19, 5.20)` by
    `first_moment_constant_bracket`. This is the one constant that belongs to
    the with-replacement model proved here. -/
def first_moment_alpha : ℚ := 5191 / 1000

/-- **The published numbers are ordered as the picture says.** Rigorous lower
    bound `<` cavity prediction `<` rigorous upper bound `<` first-moment
    constant: `3.52 < 4.2667 < 4.4898 < 5.191`. Arithmetic on four rationals;
    it does not identify the two models' thresholds. -/
theorem bracket_consistent :
    kkl_lower < mmz_cavity ∧ mmz_cavity < dkmp_upper ∧ dkmp_upper < first_moment_alpha := by
  unfold kkl_lower mmz_cavity dkmp_upper first_moment_alpha; norm_num

/-! ## The analytic threshold of the first-moment bound -/

/-- **Above `log 2 / log(8/7)` the first-moment bound vanishes.** For real
    `α > log 2 / log(8/7)`, `2^n (7/8)^(αn) → 0` as `n → ∞`: the bound equals
    `exp(n (log 2 − α log(8/7)))` (`Real.rpow_def_of_pos`, `Real.log_pow`) and
    the coefficient of `n` is negative, so `Real.tendsto_exp_atBot` composed with
    `Filter.Tendsto.atTop_mul_const_of_neg` finishes. Together with `satProb_le`
    this is the UNSAT side of the 3-SAT transition for the with-replacement
    model: above density ≈ 5.19 the satisfiable fraction tends to zero. It
    says nothing below that density. -/
theorem first_moment_tendsto_zero (α : ℝ) (hα : Real.log 2 / Real.log (8 / 7) < α) :
    Tendsto (fun n : ℕ => (2 : ℝ) ^ n * (7 / 8 : ℝ) ^ (α * n)) atTop (𝓝 0) := by
  have hlog : 0 < Real.log (8 / 7 : ℝ) := Real.log_pos (by norm_num)
  have hc : Real.log 2 - α * Real.log (8 / 7) < 0 := by
    rw [div_lt_iff₀ hlog] at hα
    linarith
  have hlog78 : Real.log (7 / 8 : ℝ) = - Real.log (8 / 7) := by
    rw [show (7 / 8 : ℝ) = (8 / 7)⁻¹ by norm_num, Real.log_inv]
  have key : ∀ n : ℕ, (2 : ℝ) ^ n * (7 / 8 : ℝ) ^ (α * n) =
      Real.exp ((n : ℝ) * (Real.log 2 - α * Real.log (8 / 7))) := by
    intro n
    rw [Real.rpow_def_of_pos (by norm_num : (0 : ℝ) < 7 / 8),
      ← Real.exp_log (by positivity : (0 : ℝ) < 2 ^ n), Real.log_pow, ← Real.exp_add, hlog78]
    congr 1
    ring
  simp_rw [key]
  exact Real.tendsto_exp_atBot.comp
    (Filter.Tendsto.atTop_mul_const_of_neg hc tendsto_natCast_atTop_atTop)

/-- **`5.19 < log 2 / log(8/7) < 5.20`.** Six Taylor terms of `log(1 − 1/8)`
    (`Real.abs_log_sub_add_sum_range_le` at `x = 1/8`, `n = 6`) pin
    `log(8/7) = −log(7/8)` to a rational window, Mathlib's nine-digit bounds
    `Real.log_two_gt_d9` / `Real.log_two_lt_d9` pin `log 2`, and `linarith`
    closes both inequalities after clearing the positive denominator. So the
    constant of `first_moment_tendsto_zero` is `≈ 5.191`, which is
    `first_moment_alpha`. -/
theorem first_moment_constant_bracket :
    (519 / 100 : ℝ) < Real.log 2 / Real.log (8 / 7) ∧ Real.log 2 / Real.log (8 / 7) < 52 / 10 := by
  have h2lo := Real.log_two_gt_d9
  have h2hi := Real.log_two_lt_d9
  have hx : |(1 / 8 : ℝ)| < 1 := by
    rw [abs_of_pos (by norm_num)]
    norm_num
  have hs := Real.abs_log_sub_add_sum_range_le hx 6
  rw [abs_of_pos (by norm_num : (0 : ℝ) < 1 / 8)] at hs
  simp only [Finset.sum_range_succ, Finset.sum_range_zero] at hs
  norm_num at hs
  have hlog78 : Real.log (7 / 8 : ℝ) = - Real.log (8 / 7) := by
    rw [show (7 / 8 : ℝ) = (8 / 7)⁻¹ by norm_num, Real.log_inv]
  rw [hlog78, abs_le] at hs
  obtain ⟨hs1, hs2⟩ := hs
  have hpos : 0 < Real.log (8 / 7 : ℝ) := Real.log_pos (by norm_num)
  constructor
  · rw [lt_div_iff₀ hpos]
    linarith
  · rw [div_lt_iff₀ hpos]
    linarith

/-! ## Axiom trace -/

-- @audit type:axiom-trace axioms:propext,Quot.sound,Classical.choice
#print axioms satProb_le
-- @audit type:axiom-trace axioms:propext,Quot.sound,Classical.choice
#print axioms first_moment_tendsto_zero
-- @audit type:axiom-trace axioms:propext,Quot.sound,Classical.choice
#print axioms first_moment_constant_bracket
-- @audit type:axiom-trace axioms:propext,Quot.sound,Classical.choice
#print axioms first_moment_n60_alpha7

/-! ## Inline tests (CLAUDE.md principle 6) -/

#check (satProb_le)
#check (first_moment_tendsto_zero)
#check (first_moment_constant_bracket)
#check (satisfiable_card_le)
#check (bracket_consistent)

/-- `(2·3)³ = 216` clauses over three variables. -/
example : Fintype.card (Clause3 3) = 216 := by rw [card_Clause3]; norm_num

/-- `64³ = 262144` three-clause formulas over two variables. -/
example : Fintype.card (Formula 2 3) = 262144 := by rw [card_formula]; norm_num

/-- With no clauses every formula is satisfiable: the fraction is `1`. -/
example : satProb 1 0 = 1 := by
  simp [satProb, satisfiable, Formula.Sat]

/-- The same at two variables — `Fintype.card (Formula 2 0) = 1`. -/
example : satProb 2 0 = 1 := by
  norm_num [satProb, satisfiable, Formula.Sat]

/-- The `1/8` at `n = 3`: `27` of the `216` clauses are falsified by any `σ`. -/
example (σ : Fin 3 → Bool) :
    (Finset.univ.filter (fun c : Clause3 3 => satisfies σ c = false)).card = 27 := by
  rw [falsified_card]; norm_num

/-- …and the other `189 = 7 · 27` are satisfied. -/
example (σ : Fin 3 → Bool) :
    (Finset.univ.filter (fun c : Clause3 3 => satisfies σ c = true)).card = 189 := by
  rw [satisfied_card]; norm_num

/-- A concrete satisfied formula: the one-clause formula `x₀ ∨ x₀ ∨ x₀` under
    `x₀ := true`. Closed by `decide` — `Fin 1` is small and no `Finset.univ`
    over a Pi type is involved. -/
example : Formula.Sat (fun _ : Fin 1 => ((0, true), (0, true), (0, true)) : Formula 1 1)
    (fun _ => true) := by decide

/-- Negative control: `¬x₀ ∨ ¬x₀ ∨ ¬x₀` is falsified by `x₀ := true`. -/
example : ¬ Formula.Sat (fun _ : Fin 1 => ((0, false), (0, false), (0, false)) : Formula 1 1)
    (fun _ => true) := by decide

/-- A clause holding a literal and its negation (allowed with replacement) is
    satisfied by every assignment. -/
example (σ : Fin 1 → Bool) :
    Formula.Sat (fun _ : Fin 1 => ((0, true), (0, false), (0, true)) : Formula 1 1) σ := by
  intro i
  cases h : σ 0 <;> simp [satisfies, litTrue, h]

/-- Membership in `satisfiable` through a witness, not by evaluating the set. -/
example : (fun _ : Fin 1 => ((0, true), (0, true), (0, true)) : Formula 1 1) ∈
    satisfiable 1 1 :=
  Finset.mem_filter.mpr ⟨Finset.mem_univ _, ⟨fun _ => true, by decide⟩⟩

/-- The bound instantiated: `satProb 3 2 ≤ 2³ (7/8)² = 49/8`. -/
example : satProb 3 2 ≤ 2 ^ 3 * (7 / 8 : ℚ) ^ 2 := satProb_le 3 2 (by norm_num)

/-- …and `49/8 > 1`: at low density the ceiling exceeds `1` and says nothing. -/
example : (1 : ℚ) < 2 ^ 3 * (7 / 8 : ℚ) ^ 2 := by norm_num

set_option exponentiation.threshold 1000 in
/-- Honesty check on the cells: at `n = 60, α = 5` (`m = 300`, below the
    first-moment constant) the bound is still above `1` — it carries no
    information there, which is why the experiment's crossover near `4.24` is
    invisible to it. -/
example : (1 : ℚ) < (2 : ℚ) ^ 60 * (7 / 8 : ℚ) ^ 300 := by norm_num

/-- The bracket's two halves, separately. -/
example : (519 / 100 : ℝ) < Real.log 2 / Real.log (8 / 7) := first_moment_constant_bracket.1
example : Real.log 2 / Real.log (8 / 7) < 52 / 10 := first_moment_constant_bracket.2

/-- `first_moment_alpha` sits inside the rigorous bracket. -/
example : (519 / 100 : ℚ) < first_moment_alpha ∧ first_moment_alpha < 52 / 10 := by
  unfold first_moment_alpha; norm_num

/-- Any `α ≥ 5.2` is above the constant, so the bound vanishes there. -/
example : Tendsto (fun n : ℕ => (2 : ℝ) ^ n * (7 / 8 : ℝ) ^ ((52 / 10 : ℝ) * n)) atTop (𝓝 0) :=
  first_moment_tendsto_zero _ first_moment_constant_bracket.2

end PhysProof.RandomSAT

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards
namespace PhysProof.RandomSAT
assert_no_sorry Literal
assert_no_sorry Clause3
assert_no_sorry Formula
assert_no_sorry litTrue
assert_no_sorry satisfies
assert_no_sorry Formula.Sat
assert_no_sorry instDecidableFormulaSat
assert_no_sorry satisfiable
assert_no_sorry satProb
assert_no_sorry card_Clause3
assert_no_sorry litFalse_card
assert_no_sorry card_filter_and3
assert_no_sorry falsified_card
assert_no_sorry satisfied_card
assert_no_sorry card_formula
assert_no_sorry sat_by_card
assert_no_sorry satisfiable_card_le
assert_no_sorry satProb_le
assert_no_sorry first_moment_n60_alpha55
assert_no_sorry first_moment_n60_alpha6
assert_no_sorry first_moment_n60_alpha7
assert_no_sorry kkl_lower
assert_no_sorry dkmp_upper
assert_no_sorry mmz_cavity
assert_no_sorry first_moment_alpha
assert_no_sorry bracket_consistent
assert_no_sorry first_moment_tendsto_zero
assert_no_sorry first_moment_constant_bracket
assert_pure_kernel Literal
assert_pure_kernel Clause3
assert_pure_kernel Formula
assert_pure_kernel litTrue
assert_pure_kernel satisfies
assert_pure_kernel Formula.Sat
assert_pure_kernel instDecidableFormulaSat
assert_pure_kernel satisfiable
assert_pure_kernel satProb
assert_pure_kernel card_Clause3
assert_pure_kernel litFalse_card
assert_pure_kernel card_filter_and3
assert_pure_kernel falsified_card
assert_pure_kernel satisfied_card
assert_pure_kernel card_formula
assert_pure_kernel sat_by_card
assert_pure_kernel satisfiable_card_le
assert_pure_kernel satProb_le
assert_pure_kernel first_moment_n60_alpha55
assert_pure_kernel first_moment_n60_alpha6
assert_pure_kernel first_moment_n60_alpha7
assert_pure_kernel kkl_lower
assert_pure_kernel dkmp_upper
assert_pure_kernel mmz_cavity
assert_pure_kernel first_moment_alpha
assert_pure_kernel bracket_consistent
assert_pure_kernel first_moment_tendsto_zero
assert_pure_kernel first_moment_constant_bracket
end PhysProof.RandomSAT
-- ============================================================
