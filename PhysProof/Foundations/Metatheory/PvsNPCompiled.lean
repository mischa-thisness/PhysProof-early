/- @dashboard
id: p_vs_np_compiled
label: P versus NP, Compiled (the polynomial haystack)
phase: 10
difficulty: medium
blocks:
blockedBy: poly_time, bounded_verification_asymmetry, random_sat_first_moment, physical_search_budget, verification_asymmetry, sat_hardness_test, honest_gaps
witness_level: intended
domain: metamathematics
desc: The P versus NP question compiled into a machine-checkable register-sort of twenty-four claims across seven verdicts — 11 provenInHouse · 5 citedTheorem · 1 empiricallyAnchored · 2 selfMeasured · 2 openProblem · 1 permanentGap · 2 outOfScope (pvsnp_claims_audit, closed by decide). The eleven bridge theorems are genuine proofs imported by reuse from Foundations/Complexity/ (P ⊆ NP and P = NP ↔ NP ⊆ P over Mathlib's TM2 model; the unbounded asymmetry of session 902; the 2^k haystack and its decidability; every polynomial below 2^n; finitely many data points fix no growth law; one clause in eight falsified; the first-moment bound satProb ≤ 2^n (7/8)^m with its threshold constant in (5.19, 5.20); brute force leaves the universe at n ≥ 399 and a lifetime laptop at n ≥ 228). The conjecture P ≠ NP is a typed Prop and a PERMANENT sorry (p_ne_np_open) — one of the first two sorrys in this repository whose CANDOR says NOT degenerately provable — beside two more permanent admissions (three_sat_threshold_constant_open, which says the same, and physical_np_hardness_open, which does not). Cook–Levin, Karp, model robustness, the rigorous 3-SAT bracket and BBBV are cited, not formalized. Nothing here proves or disproves P = NP.
relevance: Mischa asked what P = NP is and how PhysProof solves it. The honest compiled answer — it does not, and nobody has — is a theorem-shaped object only if what IS known sits beside what is not with the seam visible. Session 902 proved the unbounded verification asymmetry (checking a certificate is computable, searching for one is not); P versus NP is the same asymmetry under a polynomial budget, and Baker–Gill–Solovay 1975 is why the technique that settled the unbounded case cannot settle the bounded one. This module is the seam: every claim the paper makes has a verdict, every verdict a citation or a theorem, and the conjecture itself is a sorry with a docstring that says what would close it.
diffRationale: inductive PvsNPClaim (24) + PvsNPVerdict (7) + total classifier + 24 rfl-exhibits + 11 proved-by-reuse bridge theorems + the audit by decide + three permanent sorrys with CANDOR paragraphs. The classifier is a tautology of construction (disclosed); the weight is in the exhibit docstrings, the bridges and the three admissions.
ref: Cook, STOC 1971; Karp 1972; Levin 1973; Baker, Gill & Solovay, SIAM J. Comput. 4, 431 (1975); Razborov & Rudich, JCSS 55, 24 (1997); Aaronson & Wigderson, ACM TOCT 1, 2 (2009); Ladner, J. ACM 22, 155 (1975); Hartmanis & Stearns 1965; Williams, STOC 2025; Aaronson, SIGACT News 36(1), 30 (2005); Bennett, Bernstein, Brassard & Vazirani, SIAM J. Comput. 26, 1510 (1997); Friedgut, J. AMS 12, 1017 (1999); Ding, Sly & Sun, Ann. Math. 196, 1 (2022); Mertens, Mézard & Zecchina 2006; Cook, The P versus NP problem, Clay Mathematics Institute (2000); Arora & Barak 2009
url: https://physproof.thisness.us/p-vs-np
links:
  - The Polynomial Haystack, Compiled (paper) | https://physproof.thisness.us/p-vs-np | paper
  - Clay Mathematics Institute, the P versus NP problem (Cook 2000) | https://www.claymath.org/millennium/p-vs-np/ | paper
  - Baker, Gill & Solovay 1975, Relativizations of the P =? NP question | https://doi.org/10.1137/0204037 | paper
  - Razborov & Rudich 1997, Natural proofs | https://doi.org/10.1006/jcss.1997.1494 | paper
  - Aaronson & Wigderson 2009, Algebrization | https://doi.org/10.1145/1490270.1490272 | paper
  - Aaronson 2005, NP-complete problems and physical reality | https://doi.org/10.1145/1052796.1052804 | paper
  - The Extractable Fraction, Compiled (the unbounded asymmetry) | https://physproof.thisness.us/extractable-fraction | paper
  - The In-Verse Elephant, Compiled (the permanent-sorry idiom) | https://physproof.thisness.us/in-verse-elephant | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-09-11
-/

/- NARRATIVE
"What is P = NP, and how does PhysProof solve it?" The first half has a textbook
answer and the second half has an honest one: it does not, and nobody has. This
module compiles both halves into the form this repository uses for a body of
claims it wants to be audited on — a register-sort, in the idiom of
`RevElephantTaxonomy`, `ChiangTest`, `CompressionIntelligence`, `TaoICM`,
`LanguageOfThought`, `CommonModelCompiled` and `TegmarkIPAM`. Twenty-four claims,
seven verdicts, one classifier, and the CLASSIFIER IS A TAUTOLOGY OF CONSTRUCTION:
`classifyPvsNPClaim` is *defined* to return these verdicts, so the twenty-four
`rfl`-exhibits carry no surprise. The load-bearing content is (a) the per-claim
docstring citations, (b) the eleven bridge theorems whose bodies are genuine
proofs imported by reuse from `Foundations/Complexity/`, and (c) the three
permanent sorrys read together with their CANDOR paragraphs.

THE QUESTION. P is the class of decision problems a machine decides in a number of
steps polynomial in the input length; NP is the class whose YES instances have
certificates that such a machine can check. Here both are defined over Mathlib's
multi-stack machine model (`Turing.TM2ComputableInPolyTime`), NP in the verifier
form of Arora and Barak's Definition 2.1 with certificates of length exactly
p(|x|). P ⊆ NP is a theorem (`p_within_np`: the empty certificate). "NP ⊆ P" is
equivalent to "P = NP" (`p_eq_np_iff_np_within_p`). The conjecture P ≠ NP is the
typed Prop `PNeNP`, and it is the first of the three permanent sorrys.

WHY IT IS THE BOUNDED ASYMMETRY. Session 902 proved, from Mathlib's computability
library, that checking a step-bounded certificate is computable while deciding
whether any certificate exists is the halting problem
(`unbounded_needle_and_haystack`). Put a polynomial budget on both sides and the
question becomes P versus NP: the haystack is finite — 2^k certificates of length
k, and the search over them is decidable by inference
(`polynomial_haystack_is_finite`) — but "finite" is not "polynomial", and whether
the exponential haystack can always be replaced by a polynomial search is exactly
what is open. Baker, Gill and Solovay showed in 1975 that the diagonalization
which settles the unbounded case relativizes and therefore cannot settle the
bounded one; Razborov and Rudich (natural proofs) and Aaronson and Wigderson
(algebrization) closed the next two doors. Those three barriers are cited in the
paper, not formalized here.

WHAT IS PROVED AROUND THE QUESTION. Every polynomial is eventually below 2^n
(`every_polynomial_falls_below_two_pow`); two growth functions agreeing below any
N can still split polynomial from exponential
(`finite_table_does_not_fix_growth`), which is why no experiment — including the
paper's own — bears on the conjecture. For random 3-SAT in the with-replacement
model, a fixed assignment falsifies exactly one clause in eight
(`one_clause_in_eight_is_falsified`), so the satisfiable probability is at most
2^n (7/8)^m (`first_moment_bound_holds`) and tends to zero above the clause
density log 2 / log(8/7), bracketed in (5.19, 5.20)
(`first_moment_threshold_bracketed`). And brute force over 2^n candidates leaves
Lloyd's 10^120-operation universe at n ≥ 399 and a lifetime ultimate laptop at
n ≥ 228 (`brute_force_leaves_the_universe`, `brute_force_leaves_the_laptop`) —
arithmetic about published budgets, not physics.

WHAT IS MEASURED. `Validation/SATHardnessTest.lean` records one seeded DPLL
experiment on the same model at n = 60: easy–hard–easy across the clause density
(claim 18, empirically anchored against Mitchell–Selman–Levesque), the
theorem-backed cell at α = 5.5 (claim 19, a TestablePrediction whose bound edge is
the kernel-checked first moment), and the search/verify ratio (claim 20), where
the pre-registered prediction was refuted on its own units and holds only
like-for-like. Those verdicts say "measured", never "therefore".

THE THREE ADMISSIONS. `p_ne_np_open` is the conjecture; unlike every permanent
sorry this repository carried before this session — and together with
`three_sat_threshold_constant_open` below — its CANDOR says it is NOT
degenerately provable — the literal Prop is the question, up to the cited robustness of the
machine model. `three_sat_threshold_constant_open` is the satisfiability
threshold conjecture for this model (Friedgut proved sharpness in 1999; Ding, Sly
and Sun located the constant for large k in 2022). For distinct-variable
clauses, C17a is now a cited result (Carenini 2026; OpenAI family 235).
C17b retains the exact repeated-variable statement and its permanent admission;
a model-transfer proof is not present here.
`physical_np_hardness_open` is Aaronson's NP Hardness Assumption as a physical
principle, and there the vocabulary fails: "physically realizable" is not
expressible here, so the literal Prop closes degenerately and the sorry is a
symbolic marker, in the HonestGaps idiom.

WHAT THIS MODULE DOES NOT CLAIM. It does not prove P ≠ NP or P = NP. It does not
formalize Cook–Levin, Karp's reductions, Ladner's theorem, the time hierarchy, the
three barriers or BBBV optimality (all cited). It does not show any problem
outside P (no bridge from TM2 to `Nat.Partrec` is built). It does not claim the
experiment's finite-size crossover is the literature's threshold, or that any
measured number is evidence about the conjecture.
-/

/- PLAIN
Take a locked box with a combination of n dials. Checking a combination someone hands you takes one turn of the handle; finding one by trying every setting takes up to 2^n turns. "P versus NP" asks whether every puzzle whose answers are quick to check is also quick to solve — whether there is always a trick that avoids trying the settings one by one. Nobody knows. This file is a ledger: for each of twenty-four things one might say about that question, it records whether the repository proved it, cites who did, measured it, or admits it is open. The single most important line in the ledger is the one that says "open", and it is written so that the build would notice if anyone quietly tried to close it.
confidence: 82
breaks: The dial-box picture makes the haystack look like brute force is the only way, which is exactly what is not known — a polynomial "trick" would mean P = NP; and "quick" hides that polynomial means n^100 as well as n^2. The ledger metaphor is faithful: the classifier really is a lookup table whose content lives in the citations and the reused proofs.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <ellipse cx="26" cy="40" rx="20" ry="26" stroke="var(--text2)"/>
  <ellipse cx="26" cy="46" rx="11" ry="13" stroke="var(--green)"/>
  <text x="21" y="50" font-size="7" fill="var(--green)" stroke="none">P</text>
  <text x="19" y="22" font-size="7" fill="var(--text2)" stroke="none">NP</text>
  <line x1="50" y1="40" x2="66" y2="40" stroke="var(--red)" stroke-dasharray="3 2"/>
  <text x="54" y="35" font-size="9" fill="var(--red)" stroke="none">?</text>
  <path d="M60 52 l4 4 l8 -8" stroke="var(--green)"/>
  <text x="56" y="70" font-size="5.5" fill="var(--text3)" stroke="none">P ⊆ NP</text>
  <text x="6" y="76" font-size="5.5" fill="var(--text3)" stroke="none">24 claims · 3 open</text>
</svg>
-/

/- REFERENCES
PAPER: Cook, S. A. — "The complexity of theorem-proving procedures" (1971)
  url: https://doi.org/10.1145/800157.805047
  doi: 10.1145/800157.805047
  "SAT is NP-complete; cited for claim 4 (Cook–Levin), not formalized — Balbach's Isabelle/AFP entry and Gäher–Kunze's Coq development are the mechanizations the build-queue item would follow."

PAPER: Karp, R. M. — "Reducibility among combinatorial problems" (1972)
  url: https://doi.org/10.1007/978-1-4684-2001-2_9
  doi: 10.1007/978-1-4684-2001-2_9
  "Twenty-one NP-complete problems including 3-SAT; cited for claim 5."

PAPER: Levin, L. A. — "Universal sequential search problems" (1973)
  url: http://www.mathnet.ru/eng/ppi914
  doi:
  "The independent discovery of NP-completeness; cited with Cook for claim 4."

PAPER: Baker, T., Gill, J., Solovay, R. — "Relativizations of the P =? NP question" (1975)
  url: https://doi.org/10.1137/0204037
  doi: 10.1137/0204037
  "Oracles A and B with P^A = NP^A and P^B ≠ NP^B: relativizing techniques, including the diagonalization behind session 902's unbounded asymmetry, cannot settle the bounded question. The reason the seam in this module is where it is."

PAPER: Razborov, A. A., Rudich, S. — "Natural proofs" (1997)
  url: https://doi.org/10.1006/jcss.1997.1494
  doi: 10.1006/jcss.1997.1494
  "Under standard cryptographic assumptions, no 'natural' circuit lower bound separates P from NP; cited in the paper's barriers section."

PAPER: Aaronson, S., Wigderson, A. — "Algebrization: a new barrier in complexity theory" (2009)
  url: https://doi.org/10.1145/1490270.1490272
  doi: 10.1145/1490270.1490272
  "The third barrier: techniques that algebrize cannot separate P from NP; cited."

PAPER: Ladner, R. E. — "On the structure of polynomial time reducibility" (1975)
  url: https://doi.org/10.1145/321864.321877
  doi: 10.1145/321864.321877
  "If P ≠ NP there are NP problems neither in P nor NP-complete; cited in the paper, out of the register."

PAPER: Williams, R. R. — "Simulating time with square-root space" (2025)
  url: https://doi.org/10.1145/3717823.3718225
  doi: 10.1145/3717823.3718225
  "TIME[t] ⊆ SPACE[√(t log t)]; the 2025 state of the art on time versus space, cited in the paper's what-is-known section."

PAPER: Aaronson, S. — "NP-complete problems and physical reality" (2005)
  url: https://doi.org/10.1145/1052796.1052804
  doi: 10.1145/1052796.1052804
  "The NP Hardness Assumption as a principle about physics — soap bubbles, protein folding, adiabatic gaps, closed timelike curves; claim 24 and the third permanent sorry."

PAPER: Bennett, C. H., Bernstein, E., Brassard, G., Vazirani, U. — "Strengths and weaknesses of quantum computing" (1997)
  url: https://doi.org/10.1137/S0097539796300933
  doi: 10.1137/S0097539796300933
  "Black-box quantum search needs Ω(√N) queries, so Grover's √N is optimal; claim 23, cited; the in-house arithmetic sqrt_search_exceeds_universe uses it."

PAPER: Friedgut, E. — "Sharp thresholds of graph properties, and the k-SAT problem" (1999)
  url: https://doi.org/10.1090/S0894-0347-99-00305-7
  doi: 10.1090/S0894-0347-99-00305-7
  "Random k-SAT has a sharp threshold sequence α_c(n); whether it converges to a constant is claim 17, the second permanent sorry."

PAPER: Ding, J., Sly, A., Sun, N. — "Proof of the satisfiability conjecture for large k" (2022)
  url: https://doi.org/10.4007/annals.2022.196.1.1
  doi: 10.4007/annals.2022.196.1.1
  "The threshold constant exists and equals the cavity prediction for k ≥ k₀. For k = 3, the distinct-variable existence result is now cited separately as C17a; no exact numerical value is asserted."

PAPER: Mertens, S., Mézard, M., Zecchina, R. — "Threshold values of random K-SAT from the cavity method" (2006)
  url: https://doi.org/10.1002/rsa.20090
  doi: 10.1002/rsa.20090
  "α_c ≈ 4.2667 for 3-SAT by the cavity method; claim 16, out of scope as non-rigorous physics."

PAPER: Cook, S. — "The P versus NP problem" (2000)
  url: https://www.claymath.org/millennium/p-vs-np/
  doi:
  "The Clay Mathematics Institute problem statement; the specification this module's p_ne_np_open types."

TEXTBOOK: Arora, S., Barak, B. — "Computational Complexity: A Modern Approach" (2009)
  url: https://theory.cs.princeton.edu/complexity/
  doi:
  "Definition 2.1 (NP, verifier form, certificate length p(|x|)) and Chapter 1's model-robustness thesis (claim 6, cited)."
-/

import PhysProof.Foundations.Complexity.PolyTime
import PhysProof.Foundations.Complexity.PolyTimeClosure
import PhysProof.Foundations.Complexity.BoundedVerificationAsymmetry
import PhysProof.Foundations.Complexity.RandomSAT
import PhysProof.Foundations.Complexity.PhysicalSearchBudget
import PhysProof.Foundations.Interpretability.VerificationAsymmetry
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

/-!
# PhysProof.Foundations.Metatheory.PvsNPCompiled

P versus NP compiled into a machine-checkable register-sort. Companion paper:
*The Polynomial Haystack, Compiled* (`Papers/p-vs-np/`, session 904).

## The twenty-four claims and their verdicts

| # | Claim | Verdict | Anchor |
|---|-------|---------|--------|
| 1 | P ⊆ NP | `provenInHouse` | `p_within_np` |
| 2 | P = NP iff NP ⊆ P | `provenInHouse` | `p_eq_np_iff_np_within_p` |
| 3 | P ≠ NP | `openProblem` | permanent sorry `p_ne_np_open` |
| 4 | Cook–Levin: SAT is NP-complete | `citedTheorem` | Cook 1971, Levin 1973 |
| 5 | Karp: 3-SAT is NP-complete | `citedTheorem` | Karp 1972 |
| 6 | the TM2 model's P is the textbook P | `citedTheorem` | Arora–Barak Ch. 1 |
| 7 | closure of P under composition and complement | `outOfScope` | Mathlib `proof_wanted` |
| 8 | the unbounded asymmetry (s902) | `provenInHouse` | `unbounded_needle_and_haystack` |
| 9 | the bounded haystack is finite and decidable | `provenInHouse` | `polynomial_haystack_is_finite` |
| 10 | finite data does not fix growth | `provenInHouse` | `finite_table_does_not_fix_growth` |
| 11 | every polynomial is below 2^n eventually | `provenInHouse` | `every_polynomial_falls_below_two_pow` |
| 12 | one clause in eight is falsified | `provenInHouse` | `one_clause_in_eight_is_falsified` |
| 13 | satProb ≤ 2^n (7/8)^m | `provenInHouse` | `first_moment_bound_holds` |
| 14 | the first-moment threshold, bracketed | `provenInHouse` | `first_moment_threshold_bracketed` |
| 15 | the rigorous 3-SAT bracket [3.52, 4.4898] | `citedTheorem` | KKL 2006, DKMP 2009 |
| 16 | the cavity prediction 4.2667 | `outOfScope` | MMZ 2006 |
| 17b | a threshold constant exists for the repeated-variable model W | `openProblem` | permanent sorry `three_sat_threshold_constant_open` |
| 18 | easy–hard–easy | `empiricallyAnchored` | `Validation/SATHardnessTest.lean` |
| 19 | the theorem-backed cell at n = 60 | `selfMeasured` | `sat3FirstMomentN60Test_consistent` |
| 20 | search costs more than verification | `selfMeasured` | P4 refuted as registered; like-for-like 215×–323× |
| 21 | brute force exceeds the universe at n ≥ 399 | `provenInHouse` | `brute_force_leaves_the_universe` |
| 22 | brute force exceeds a lifetime laptop at n ≥ 228 | `provenInHouse` | `brute_force_leaves_the_laptop` |
| 23 | Grover's √N is optimal | `citedTheorem` | BBBV 1997 |
| 24 | NP-hardness as a physical principle | `permanentGap` | permanent sorry `physical_np_hardness_open` |

Distribution: **11 provenInHouse · 5 citedTheorem · 1 empiricallyAnchored ·
2 selfMeasured · 2 openProblem · 1 permanentGap · 2 outOfScope**
(`pvsnp_claims_audit`).

## Reading guide — what "theorem" means here

**Every `*_verdict` theorem below is a tautology of construction.**
`classifyPvsNPClaim` is *defined* to produce these verdicts; the twenty-four
exhibits reduce to `rfl` because each unfolds one step. The exceptions are the
eleven bridge theorems, whose bodies are genuine proofs imported by reuse from
`Foundations/Complexity/` and `Foundations/Interpretability/`. Read those, the
per-claim docstrings, and the three sorrys — then decide how much this module
is worth.

## Policy: the three sorrys are PERMANENT (HonestGaps.lean idiom)

Typed `sorry`, not `axiom`, so they stay visible in `.sorry-db` and land in the
`permanent` bucket. Tagged `p-vs-np` / `permanent-by-design` / `DO NOT DISCHARGE`.

CANDOR, per the s646 convention, with one inversion. `physical_np_hardness_open`
closes degenerately with the witness named in its docstring — the vocabulary
cannot express physical realizability, and the sorry is the symbolic marker of
an admission that lives in prose. `p_ne_np_open` and
`three_sat_threshold_constant_open` are the OPPOSITE case: their literal Props
are the open questions themselves (up to the cited robustness of the machine
model, and up to the unformalized equivalence of the two 3-SAT models). Nobody
can discharge them without solving the problem; a proof of P = NP would refute
the first through `pNeNP_iff`. Either event is a paper revision.
-/

namespace PhysProof.Metatheory.PvsNPCompiled

open PhysProof.Complexity
open PhysProof.RandomSAT
open Filter Topology

/-! ## The twenty-four claims and the seven verdicts -/

/-- Claims about P versus NP, in the order the paper makes them. Each carries no
    payload; the content is the constructor docstring and the corresponding
    exhibit below. -/
inductive PvsNPClaim
  /-- C1 (Arora–Barak Thm 2.2 direction (i)): every problem decidable in polynomial
      time has polynomial-size certificates — P ⊆ NP. -/
  | pSubsetNP
  /-- C2: P = NP is equivalent to NP ⊆ P. -/
  | pEqNPIffNPSubsetP
  /-- C3 (Cook 2000, the Clay statement): P ≠ NP. -/
  | pNeNP
  /-- C4 (Cook 1971, Levin 1973): SAT is NP-complete. -/
  | cookLevin
  /-- C5 (Karp 1972): 3-SAT is NP-complete. -/
  | karpThreeSat
  /-- C6 (Arora–Barak Ch. 1): the polynomial-time class is the same for every
      reasonable machine model, in particular for Mathlib's multi-stack `FinTM2`. -/
  | modelRobustness
  /-- C7: P is closed under composition and complement. -/
  | closureProperties
  /-- C8 (session 902): checking a certificate is computable; searching for one is not. -/
  | unboundedAsymmetry
  /-- C9: with the certificate length fixed at k the search space has 2^k elements and
      the existence question is decidable by inference. -/
  | boundedSearchIsFinite
  /-- C10: two growth functions agreeing below any N can still be one polynomial and
      one exponential — no finite table fixes a growth law. -/
  | finiteDataDoesNotFixGrowth
  /-- C11: every polynomial is eventually below 2^n. -/
  | polynomialBelowExponential
  /-- C12 (Franco–Paull 1983): under a fixed assignment, exactly one clause in eight of
      the with-replacement model is falsified. -/
  | clauseFalsifiedOneEighth
  /-- C13 (Franco–Paull 1983): the satisfiable probability is at most 2^n (7/8)^m. -/
  | firstMomentBound
  /-- C14: that bound tends to zero above α = log 2 / log(8/7) ∈ (5.19, 5.20). -/
  | firstMomentThreshold
  /-- C15 (Kaporis–Kirousis–Lalas 2006; Díaz–Kirousis–Mitsche–Pérez-Giménez 2009):
      random 3-SAT is satisfiable w.h.p. below 3.52 and unsatisfiable w.h.p. above 4.4898. -/
  | rigorousBracket
  /-- C16 (Mertens–Mézard–Zecchina 2006): the cavity method predicts α_c ≈ 4.2667. -/
  | cavityPrediction
  /-- C17b: a threshold constant for the repeated-variable model W. The
      distinct-variable cited companion C17a has a separate scoped register below. -/
  | thresholdConstantExists
  /-- C18 (Mitchell–Selman–Levesque 1992; Kirkpatrick–Selman 1994): search cost peaks at
      the crossover — easy–hard–easy. -/
  | easyHardEasy
  /-- C19: at n = 60, α = 5.5 the observed satisfiable fraction lies within the
      kernel-checked first-moment bound. -/
  | firstMomentCellN60
  /-- C20: at the hard band, search costs more than verification. -/
  | searchVerifyRatio
  /-- C21 (Lloyd 2002): brute force over 2^n candidates exceeds the universe's
      10^120 operations from n = 399. -/
  | bruteForceExceedsUniverse
  /-- C22 (Lloyd 2000): brute force exceeds a 1 kg ultimate laptop run for the age of
      the universe from n = 228. -/
  | bruteForceExceedsLaptop
  /-- C23 (BBBV 1997): Grover's √N black-box search is optimal. -/
  | groverOptimal
  /-- C24 (Aaronson 2005): no physically realizable process solves NP-hard problems in
      polynomial resources — the NP Hardness Assumption as a physical principle. -/
  | physicalNPHardness
  deriving DecidableEq, Inhabited, Repr, BEq

/-- The seven dispositions this framework can take toward a claim. -/
inductive PvsNPVerdict
  /-- A genuine in-house Lean theorem establishes the claim. -/
  | provenInHouse
  /-- A theorem of the literature this repository cites and does not re-prove. -/
  | citedTheorem
  /-- A published empirical phenomenon anchored by a `Validation/` Measurement here. -/
  | empiricallyAnchored
  /-- A number only this repository's own instrument measured, recorded with its
      uncertainty and its pre-registration outcome. -/
  | selfMeasured
  /-- An open mathematical or model-transfer obligation for the exact statement
      formalized here, recorded as a permanent sorry. A cited result in another
      sampling model does not discharge this obligation. -/
  | openProblem
  /-- An admission the typed vocabulary cannot express; recorded as a permanent
      sorry that closes degenerately (CANDOR in its docstring). -/
  | permanentGap
  /-- Cited, not adjudicated: a non-rigorous prediction, or a fact whose
      formalization is a named build-queue item. -/
  | outOfScope
  deriving DecidableEq, Inhabited, Repr, BEq

/-- The register-sort. TAUTOLOGY OF CONSTRUCTION: this `def` is the audit's
    content-free skeleton; the weight is in the exhibit docstrings, the eleven
    bridge theorems, and the three permanent sorrys. -/
def classifyPvsNPClaim : PvsNPClaim → PvsNPVerdict
  | .pSubsetNP                  => .provenInHouse
  | .pEqNPIffNPSubsetP          => .provenInHouse
  | .pNeNP                      => .openProblem
  | .cookLevin                  => .citedTheorem
  | .karpThreeSat               => .citedTheorem
  | .modelRobustness            => .citedTheorem
  | .closureProperties          => .outOfScope
  | .unboundedAsymmetry         => .provenInHouse
  | .boundedSearchIsFinite      => .provenInHouse
  | .finiteDataDoesNotFixGrowth => .provenInHouse
  | .polynomialBelowExponential => .provenInHouse
  | .clauseFalsifiedOneEighth   => .provenInHouse
  | .firstMomentBound           => .provenInHouse
  | .firstMomentThreshold       => .provenInHouse
  | .rigorousBracket            => .citedTheorem
  | .cavityPrediction           => .outOfScope
  | .thresholdConstantExists    => .openProblem
  | .easyHardEasy               => .empiricallyAnchored
  | .firstMomentCellN60         => .selfMeasured
  | .searchVerifyRatio          => .selfMeasured
  | .bruteForceExceedsUniverse  => .provenInHouse
  | .bruteForceExceedsLaptop    => .provenInHouse
  | .groverOptimal              => .citedTheorem
  | .physicalNPHardness         => .permanentGap

/-! ## C17 split by sampling model (2026-10-07)

The original 24-entry register and its audit remain intact; its C17 row is C17b.
This two-entry companion makes the additional cited C17a explicit. These are
classification exhibits, not proofs of the threshold theorem. Sources:
https://eccc.weizmann.ac.il/report/2026/229/ and the pinned OpenAI family 235
scope and `ComparatorChallenges/FixedClauseThreshold.lean`. Clauses in that
statement have distinct variables; whole clauses are sampled with replacement.
No exact value of the limiting threshold is claimed. No local replay was run.
-/

inductive ThresholdSampling
  | distinctVariables
  | repeatedVariables
  deriving DecidableEq

/-- Each exact sampling model has its own evidence disposition. -/
def classifyThresholdSampling : ThresholdSampling → PvsNPVerdict
  | .distinctVariables => .citedTheorem
  | .repeatedVariables => .openProblem

/-- C17a is cited; C17b is the retained local model-transfer obligation.
This conjunction audits the classification, not either mathematical claim. -/
theorem threshold_models_audit :
    classifyThresholdSampling .distinctVariables = .citedTheorem ∧
    classifyThresholdSampling .repeatedVariables = .openProblem := by
  exact ⟨rfl, rfl⟩

#check threshold_models_audit
assert_pure_kernel threshold_models_audit

/-! ## The bridge theorems — genuine proofs by reuse -/

/-- **Bridge 1 — P ⊆ NP.** Every polynomial-time language has the empty
    certificate: `p := 0`, `V := L`. Reuse of `Complexity.p_subset_np`. -/
theorem p_within_np : ∀ L : DecisionProblem, InP L → InNP L := p_subset_np

/-- **Bridge 2 — P = NP iff NP ⊆ P.** Reuse of `Complexity.p_eq_np_iff`. -/
theorem p_eq_np_iff_np_within_p :
    (∀ L : DecisionProblem, InNP L → InP L) ↔ (∀ L : DecisionProblem, InP L ↔ InNP L) :=
  p_eq_np_iff

/-- **Bridge 8 — the unbounded asymmetry (session 902).** Checking a step-bounded
    certificate is computable; deciding whether any exists is the halting
    problem. Reuse of `Interpretability.verification_asymmetry`. -/
theorem unbounded_needle_and_haystack :
    Computable (fun p : (ℕ × Nat.Partrec.Code) × ℕ => Nat.Partrec.Code.evaln p.1.1 p.1.2 p.2) ∧
    ∀ n, ¬ ComputablePred (fun c : Nat.Partrec.Code => (Nat.Partrec.Code.eval c n).Dom) :=
  PhysProof.Interpretability.verification_asymmetry

/-- **Bridge 9 — the polynomial haystack is finite.** The verifier-form witness
    condition at certificate length k is a search over `List.Vector Bool k`, which
    has 2^k elements. Reuse of `Complexity.bounded_search_is_finite`. -/
theorem polynomial_haystack_is_finite (V : List Bool → Bool) (k : ℕ) (x : List Bool) :
    ((∃ u : List Bool, u.length = k ∧ V (x ++ u) = true) ↔
      ∃ u : List.Vector Bool k, V (x ++ u.1) = true) ∧
    Fintype.card (List.Vector Bool k) = 2 ^ k :=
  bounded_search_is_finite V k x

/-- **Bridge 10 — a finite table fixes no growth law.** For every N there are `f`
    and `g` agreeing on all n ≤ N with `f` polynomially bounded and `g` above
    every polynomial (witnesses n² and n² / 2^n). Reuse of
    `Complexity.agree_below_not_determine_growth`. This is why no experiment,
    including the paper's own, bears on P vs NP. -/
theorem finite_table_does_not_fix_growth (N : ℕ) :
    ∃ f g : ℕ → ℕ, (∀ n ≤ N, f n = g n) ∧
      (∃ p : Polynomial ℕ, ∀ n, f n ≤ p.eval n) ∧
      ∀ p : Polynomial ℕ, ∃ n, p.eval n < g n :=
  agree_below_not_determine_growth N

/-- **Bridge 11 — every polynomial falls below 2^n.** Reuse of
    `Complexity.Polynomial.exists_lt_two_pow`. -/
theorem every_polynomial_falls_below_two_pow (p : Polynomial ℕ) (M : ℕ) :
    ∃ n, M < n ∧ p.eval n < 2 ^ n :=
  Polynomial.exists_lt_two_pow p M

/-- **Bridge 12 — one clause in eight is falsified.** Under any assignment of n
    variables, exactly n³ of the (2n)³ with-replacement clauses are false, i.e.
    eight times the falsified count is the clause count. From
    `RandomSAT.falsified_card` and `RandomSAT.card_Clause3`. -/
theorem one_clause_in_eight_is_falsified (n : ℕ) (σ : Fin n → Bool) :
    8 * (Finset.univ.filter (fun c : Clause3 n => satisfies σ c = false)).card =
      Fintype.card (Clause3 n) := by
  rw [falsified_card, card_Clause3]
  ring

/-- **Bridge 13 — the first-moment bound.** Reuse of `RandomSAT.satProb_le`. -/
theorem first_moment_bound_holds (n m : ℕ) (hn : 0 < n) :
    satProb n m ≤ 2 ^ n * (7 / 8 : ℚ) ^ m :=
  satProb_le n m hn

/-- **Bridge 14 — the first-moment threshold, bracketed.** Above
    α = log 2 / log(8/7) the bound tends to zero, and that constant lies in
    (5.19, 5.20). Reuse of `RandomSAT.first_moment_tendsto_zero` and
    `RandomSAT.first_moment_constant_bracket`. -/
theorem first_moment_threshold_bracketed :
    (∀ α : ℝ, Real.log 2 / Real.log (8 / 7) < α →
      Tendsto (fun n : ℕ => (2 : ℝ) ^ n * (7 / 8 : ℝ) ^ (α * n)) atTop (𝓝 0)) ∧
    ((519 / 100 : ℝ) < Real.log 2 / Real.log (8 / 7) ∧ Real.log 2 / Real.log (8 / 7) < 52 / 10) :=
  ⟨fun α hα => first_moment_tendsto_zero α hα, first_moment_constant_bracket⟩

/-- **Bridge 21 — brute force leaves the universe.** From n = 399 the 2^n
    candidates exceed Lloyd's 10^120 operations. Reuse of
    `Complexity.brute_force_exceeds_universe`. -/
theorem brute_force_leaves_the_universe (n : ℕ) (hn : 399 ≤ n) :
    universeOps_lloyd2002 < 2 ^ n :=
  brute_force_exceeds_universe n hn

/-- **Bridge 22 — brute force leaves the laptop.** From n = 228 the 2^n candidates
    exceed a 1 kg ultimate laptop run for the age of the universe. Reuse of
    `Complexity.brute_force_exceeds_laptop_lifetime`. -/
theorem brute_force_leaves_the_laptop (n : ℕ) (hn : 228 ≤ n) :
    laptopLifetimeOps < 2 ^ n :=
  brute_force_exceeds_laptop_lifetime n hn

/-! ## The exhibits — one per claim, each a `rfl`, each carrying its citation -/

/-- **C1 — P ⊆ NP → proven in house.** Arora–Barak Theorem 2.2 (i) with the empty
    certificate. Bridge: `p_within_np`. -/
theorem pSubsetNP_verdict : classifyPvsNPClaim .pSubsetNP = .provenInHouse := rfl

/-- **C2 — P = NP iff NP ⊆ P → proven in house.** One direction is C1. Bridge:
    `p_eq_np_iff_np_within_p`. -/
theorem pEqNPIffNPSubsetP_verdict :
    classifyPvsNPClaim .pEqNPIffNPSubsetP = .provenInHouse := rfl

/-- **C3 — P ≠ NP → open problem.** Cook, "The P versus NP problem", Clay
    Mathematics Institute (2000). Typed as `Complexity.PNeNP`; the permanent sorry
    `p_ne_np_open` below is the question itself. -/
theorem pNeNP_verdict : classifyPvsNPClaim .pNeNP = .openProblem := rfl

/-- **C4 — Cook–Levin → cited theorem.** Cook, STOC 1971, doi 10.1145/800157.805047;
    Levin, Problemy Peredachi Informatsii 9(3), 115 (1973). Mechanized in
    Isabelle/AFP (`Cook_Levin`, Balbach 2023) and in Coq (Gäher–Kunze, ITP 2021).
    Not formalized here: a named build-queue item (`Complexity/CookLevin.lean`,
    of order 8 k lines on Balbach's model). -/
theorem cookLevin_verdict : classifyPvsNPClaim .cookLevin = .citedTheorem := rfl

/-- **C5 — Karp's 3-SAT → cited theorem.** Karp 1972, doi 10.1007/978-1-4684-2001-2_9.
    SAT ∈ NP at the machine level is not proved here either (`Complexity/SATInNP.lean`,
    a TM2 CNF evaluator, is the build-queue item). -/
theorem karpThreeSat_verdict : classifyPvsNPClaim .karpThreeSat = .citedTheorem := rfl

/-- **C6 — model robustness → cited theorem.** Arora–Barak Chapter 1: the class P is
    invariant under reasonable changes of machine model. `Complexity.InP` uses
    Mathlib's `FinTM2`; that its P is the textbook P is cited, and the CANDOR of
    `p_ne_np_open` is stated up to this claim. -/
theorem modelRobustness_verdict :
    classifyPvsNPClaim .modelRobustness = .citedTheorem := rfl

/-- **C7 — original register: out of scope.** Preserved as the original
    publication verdict. Since s920, `closureProperties_now` below proves both
    closure properties on the same InP definition. No historical count or
    original verdict is silently rewritten. -/
theorem closureProperties_verdict :
    classifyPvsNPClaim .closureProperties = .outOfScope := rfl

/-- Dated C7 followup (2026-10-08 UTC): actual machine-level closure proofs.
The first clause is complement; the second is polynomial-time preprocessing. -/
theorem closureProperties_now :
    (∀ L : DecisionProblem, InP L → InP (fun x => !(L x))) ∧
    (∀ (L : DecisionProblem) (f : List Bool → List Bool), InP L →
      Nonempty (Turing.TM2ComputableInPolyTime id id f) → InP (L ∘ f)) := by
  constructor
  · exact fun _ h => h.complement
  · rintro L f hL ⟨hf⟩
    exact hL.precompose hf

assert_pure_kernel closureProperties_now

/-- **C8 — the unbounded asymmetry → proven in house.** Session 902,
    `Interpretability/VerificationAsymmetry.lean`: `primrec_evaln` and
    `ComputablePred.halting_problem`. Bridge: `unbounded_needle_and_haystack`. -/
theorem unboundedAsymmetry_verdict :
    classifyPvsNPClaim .unboundedAsymmetry = .provenInHouse := rfl

/-- **C9 — the bounded haystack is finite → proven in house.** 2^k certificates;
    `Fintype.decidableExistsFintype`. Bridge: `polynomial_haystack_is_finite`. -/
theorem boundedSearchIsFinite_verdict :
    classifyPvsNPClaim .boundedSearchIsFinite = .provenInHouse := rfl

/-- **C10 — finite data fixes no growth law → proven in house.** Bridge:
    `finite_table_does_not_fix_growth`. The reason claims 18–20 are "measured" and
    never "therefore". -/
theorem finiteDataDoesNotFixGrowth_verdict :
    classifyPvsNPClaim .finiteDataDoesNotFixGrowth = .provenInHouse := rfl

/-- **C11 — polynomial below exponential → proven in house.** Bridge:
    `every_polynomial_falls_below_two_pow`. -/
theorem polynomialBelowExponential_verdict :
    classifyPvsNPClaim .polynomialBelowExponential = .provenInHouse := rfl

/-- **C12 — one clause in eight → proven in house.** Franco–Paull 1983, the
    counting behind the first moment. Bridge: `one_clause_in_eight_is_falsified`. -/
theorem clauseFalsifiedOneEighth_verdict :
    classifyPvsNPClaim .clauseFalsifiedOneEighth = .provenInHouse := rfl

/-- **C13 — the first-moment bound → proven in house.** Franco–Paull 1983,
    doi 10.1016/0166-218X(83)90017-3. Bridge: `first_moment_bound_holds`. -/
theorem firstMomentBound_verdict :
    classifyPvsNPClaim .firstMomentBound = .provenInHouse := rfl

/-- **C14 — the first-moment threshold → proven in house.** log 2 / log(8/7) ∈
    (5.19, 5.20). Bridge: `first_moment_threshold_bracketed`. -/
theorem firstMomentThreshold_verdict :
    classifyPvsNPClaim .firstMomentThreshold = .provenInHouse := rfl

/-- **C15 — the rigorous bracket → cited theorem.** Kaporis, Kirousis & Lalas,
    Random Struct. Alg. 28, 444 (2006) and Hajiaghayi & Sorkin (2003) for 3.52;
    Díaz, Kirousis, Mitsche & Pérez-Giménez, Theor. Comput. Sci. 410, 2920 (2009)
    for 4.4898 — both in the distinct-variable model. The numbers are recorded as
    `RandomSAT.kkl_lower` and `RandomSAT.dkmp_upper`; their ordering is
    `RandomSAT.bracket_consistent`. -/
theorem rigorousBracket_verdict :
    classifyPvsNPClaim .rigorousBracket = .citedTheorem := rfl

/-- **C16 — the cavity prediction → out of scope.** Mertens, Mézard & Zecchina 2006,
    doi 10.1002/rsa.20090: α_c ≈ 4.2667 by a non-rigorous method; recorded as
    `RandomSAT.mmz_cavity`, not adjudicated. -/
theorem cavityPrediction_verdict :
    classifyPvsNPClaim .cavityPrediction = .outOfScope := rfl

/-- **C17b — the repeated-variable threshold → retained open obligation.**
    C17a cites a limiting threshold for distinct-variable clauses (Carenini 2026;
    OpenAI family 235, pinned adc7f124). That is not the sampling type of
    `RandomSAT.satProb`. The permanent statement remains unchanged pending an
    explicit transfer argument and a corresponding revision of its admission. -/
theorem thresholdConstantExists_verdict :
    classifyPvsNPClaim .thresholdConstantExists = .openProblem := rfl

/-- **C18 — easy–hard–easy → empirically anchored.** Mitchell, Selman & Levesque
    (AAAI 1992); Kirkpatrick & Selman (Science 1994). Anchored by
    `Validation/SATHardnessTest.lean` (`sat3_easy_hard_easy_n60`): at n = 60 the
    median-decision interval at α = 4.26 is disjoint from those at α = 3.0 and 6.0. -/
theorem easyHardEasy_verdict :
    classifyPvsNPClaim .easyHardEasy = .empiricallyAnchored := rfl

/-- **C19 — the theorem-backed cell → self-measured.** Zero of 200 instances
    satisfiable at (60, 5.5); the TestablePrediction
    `sat3FirstMomentN60Test_consistent` has bound [0, 0.085] whose upper edge is
    `RandomSAT.first_moment_n60_alpha55`. Pre-registered as P2; confirmed. -/
theorem firstMomentCellN60_verdict :
    classifyPvsNPClaim .firstMomentCellN60 = .selfMeasured := rfl

/-- **C20 — search exceeds verification → self-measured.** Pre-registered P4
    (100× on decisions and propagations) was REFUTED
    (`sat3_p4_refuted_on_decisions`, `sat3_p4_refuted_on_propagations`); on the
    like-for-like unit, literal evaluations, search exceeds verification by
    215×–323× (`sat3_visits_ratio_bracket`) — descriptive, one solver. -/
theorem searchVerifyRatio_verdict :
    classifyPvsNPClaim .searchVerifyRatio = .selfMeasured := rfl

/-- **C21 — brute force exceeds the universe → proven in house.** Lloyd, PRL 88,
    237901 (2002). Bridge: `brute_force_leaves_the_universe`. -/
theorem bruteForceExceedsUniverse_verdict :
    classifyPvsNPClaim .bruteForceExceedsUniverse = .provenInHouse := rfl

/-- **C22 — brute force exceeds the laptop → proven in house.** Lloyd, Nature 406,
    1047 (2000); the in-house `liter_laptop_lloyd_ceiling`. Bridge:
    `brute_force_leaves_the_laptop`. -/
theorem bruteForceExceedsLaptop_verdict :
    classifyPvsNPClaim .bruteForceExceedsLaptop = .provenInHouse := rfl

/-- **C23 — Grover is optimal → cited theorem.** Bennett, Bernstein, Brassard &
    Vazirani, SIAM J. Comput. 26, 1510 (1997). The in-house arithmetic that uses it,
    `Complexity.sqrt_search_exceeds_universe` (n ≥ 798), is a theorem; the
    optimality it leans on is cited. -/
theorem groverOptimal_verdict : classifyPvsNPClaim .groverOptimal = .citedTheorem := rfl

/-- **C24 — NP-hardness as a physical principle → permanent gap.** Aaronson,
    SIGACT News 36(1), 30 (2005). The permanent sorry `physical_np_hardness_open`
    below; its vocabulary cannot say "physically realizable". -/
theorem physicalNPHardness_verdict :
    classifyPvsNPClaim .physicalNPHardness = .permanentGap := rfl

/-! ## The audit -/

/-- All twenty-four claims, in order. -/
def allPvsNPClaims : List PvsNPClaim :=
  [ .pSubsetNP
  , .pEqNPIffNPSubsetP
  , .pNeNP
  , .cookLevin
  , .karpThreeSat
  , .modelRobustness
  , .closureProperties
  , .unboundedAsymmetry
  , .boundedSearchIsFinite
  , .finiteDataDoesNotFixGrowth
  , .polynomialBelowExponential
  , .clauseFalsifiedOneEighth
  , .firstMomentBound
  , .firstMomentThreshold
  , .rigorousBracket
  , .cavityPrediction
  , .thresholdConstantExists
  , .easyHardEasy
  , .firstMomentCellN60
  , .searchVerifyRatio
  , .bruteForceExceedsUniverse
  , .bruteForceExceedsLaptop
  , .groverOptimal
  , .physicalNPHardness ]

/-- **The register-sort audit.** 11 provenInHouse · 5 citedTheorem ·
    1 empiricallyAnchored · 2 selfMeasured · 2 openProblem · 1 permanentGap ·
    2 outOfScope, closed by `decide` (kernel, no `native_decide`). -/
theorem pvsnp_claims_audit :
    (allPvsNPClaims.filter (fun c => classifyPvsNPClaim c == .provenInHouse)).length = 11 ∧
    (allPvsNPClaims.filter (fun c => classifyPvsNPClaim c == .citedTheorem)).length = 5 ∧
    (allPvsNPClaims.filter (fun c => classifyPvsNPClaim c == .empiricallyAnchored)).length = 1 ∧
    (allPvsNPClaims.filter (fun c => classifyPvsNPClaim c == .selfMeasured)).length = 2 ∧
    (allPvsNPClaims.filter (fun c => classifyPvsNPClaim c == .openProblem)).length = 2 ∧
    (allPvsNPClaims.filter (fun c => classifyPvsNPClaim c == .permanentGap)).length = 1 ∧
    (allPvsNPClaims.filter (fun c => classifyPvsNPClaim c == .outOfScope)).length = 2 := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> decide

/-! ## The three permanent honest-gap sorrys (HonestGaps.lean idiom)

**Two of the three are the open questions themselves; one is an admission the
vocabulary cannot express.** `p_ne_np_open` is the conjecture on Mathlib's TM2
model; `three_sat_threshold_constant_open` is the satisfiability-threshold
conjecture for the with-replacement model; `physical_np_hardness_open` is
Aaronson's NP Hardness Assumption, whose "physically realizable" has no typed
counterpart here.

**CANDOR.** For the first two, the literal Prop is NOT degenerately provable as
far as anyone knows: discharging either is a research result, and discharging
the first in the other direction (a proof of P = NP) refutes it through
`pNeNP_iff`. For the third, the literal Prop closes with the degenerate witness
named in its docstring; the sorry is the permanent symbolic marker of the
intended claim being open, not of the literal one. -/

/-- **Gap 1 — P ≠ NP. PERMANENT honest-gap sorry.**

    Cook, "The P versus NP problem", Clay Mathematics Institute (2000): "Does
    P = NP?" — the question, on Mathlib's multi-stack machine model, in the
    verifier form of NP (Arora–Barak Def. 2.1). `Complexity.PNeNP` is
    `∃ L, InNP L ∧ ¬ InP L`.

    The shape: a language with polynomial-size certificates and no polynomial-time
    decider. Every candidate — SAT above all — is in NP (cited: Cook 1971), and no
    one has shown any of them outside P.

    CANDOR (the inverted case): this literal Prop is NOT degenerately provable.
    Up to the cited robustness of the machine model (claim 6), it is the
    conjecture itself. It closes only with a proof of P ≠ NP; a proof of P = NP
    refutes it via `pNeNP_iff`. Either event is a paper revision.

    DO NOT DISCHARGE — the sorry is the marker of the open problem. -/
theorem p_ne_np_open : PNeNP := by
  sorry
  -- HONEST_OPEN_GAP (p-vs-np). Permanent sorry. Do not discharge.
  -- The Clay Millennium question on Mathlib's TM2 model; not degenerately provable.
  -- REFERENCE: Cook, "The P versus NP problem", Clay Mathematics Institute (2000);
  -- Arora & Barak, Computational Complexity (2009), Def. 2.1 and Ch. 2.
  -- NOTE: the literal Prop is the open question; a proof of either direction
  -- is a paper revision, not a sorry-closure — see the docstring CANDOR.

/-- **Gap 2 — a satisfiability threshold constant for k = 3. PERMANENT honest-gap
    sorry.**

    Friedgut (J. AMS 12, 1017, 1999) proved that random k-SAT has a sharp threshold
    sequence; Ding, Sly & Sun (Ann. Math. 196, 1, 2022) proved the sequence
    converges to the cavity constant for all k ≥ k₀. The distinct-variable
    k = 3 existence result is now cited as C17a (Carenini 2026 and the pinned
    OpenAI release). This C17b statement uses repeated-variable clauses. The
    numerical value 4.2667 remains a prediction (claim 16).

    The shape: a constant α_c such that below (α_c − ε)n clauses the
    satisfiable probability tends to one and above (α_c + ε)n it tends to zero,
    for the with-replacement model `RandomSAT.satProb`. The first moment gives only
    the second limit for α_c + ε > 5.19 (`first_moment_threshold_bracketed`).

    CANDOR: NOT degenerately provable — the two limits for small ε are the sharp
    threshold. The equivalence of this model with the literature's
    distinct-variable model is not formalized here. The now-cited k = 3
    distinct-variable result still needs that bridge before it establishes this
    exact statement. The permanent sorry is preserved, not silently discharged.

    DO NOT DISCHARGE — the sorry is the marker of the open problem. -/
theorem three_sat_threshold_constant_open :
    ∃ αc : ℝ, 0 < αc ∧ ∀ ε > 0,
      Tendsto (fun n : ℕ => (satProb n ⌊(αc - ε) * n⌋₊ : ℝ)) atTop (𝓝 1) ∧
      Tendsto (fun n : ℕ => (satProb n ⌊(αc + ε) * n⌋₊ : ℝ)) atTop (𝓝 0) := by
  sorry
  -- HONEST_OPEN_GAP (p-vs-np). Permanent sorry. Do not discharge.
  -- The satisfiability-threshold conjecture for random 3-SAT, with-replacement model.
  -- REFERENCE: Friedgut, J. AMS 12, 1017 (1999); Ding, Sly & Sun, Ann. Math. 196, 1 (2022);
  -- Mertens, Mézard & Zecchina, Random Struct. Alg. 28, 340 (2006).
  -- NOTE: not degenerately provable; the model-equivalence bridge is unformalized —
  -- see the docstring CANDOR.

/-- A model of physical computation, at the only resolution this vocabulary has:
    a class of decision problems it solves in polynomial resources, containing P. -/
structure PhysicalModel where
  /-- The problems the model solves within polynomial resources. -/
  solvesPoly : DecisionProblem → Prop
  /-- Every polynomial-time language is solved (the model is at least a Turing machine). -/
  extendsP : ∀ L, InP L → solvesPoly L

/-- **Gap 3 — NP-hardness as a physical principle. PERMANENT honest-gap sorry.**

    Aaronson, "NP-complete problems and physical reality", SIGACT News 36(1), 30
    (2005): the NP Hardness Assumption — "there is no physical means to solve
    NP-complete problems in polynomial time" — proposed as a principle on a par
    with the second law, tested against soap bubbles, protein folding, adiabatic
    quantum computation, relativity and closed timelike curves.

    The shape: a realizability predicate on physical models, satisfied by some
    model, under which any NP problem a realizable model solves in polynomial
    resources is already in P.

    CANDOR: the literal Prop closes degenerately with
    `Realizable M := ∀ L, M.solvesPoly L ↔ InP L` and `M := ⟨InP, fun _ h => h⟩`.
    What the vocabulary cannot express is *physical realizability* — a property
    of the world, not of a predicate on languages. The admission lives in this
    prose and in the paper's physics section; the `sorry` is its marker.

    DO NOT DISCHARGE — the sorry is the marker of the admission. -/
theorem physical_np_hardness_open :
    ∃ (Realizable : PhysicalModel → Prop), (∃ M, Realizable M) ∧
      -- Weak shadow: "physically realizable" is not formalizable here
      -- (see CANDOR in the docstring — the Prop closes degenerately).
      ∀ M, Realizable M → ∀ L, InNP L → M.solvesPoly L → InP L := by
  sorry
  -- HONEST_OPEN_GAP (p-vs-np). Permanent sorry. Do not discharge.
  -- Aaronson's NP Hardness Assumption as a principle about physics; not ours to close.
  -- REFERENCE: Aaronson, SIGACT News 36(1), 30–52 (2005), doi 10.1145/1052796.1052804.
  -- NOTE: literal Prop provable with degenerate witnesses; the sorry is
  -- symbolic — see the docstring CANDOR.

/-- The three permanent gaps, by name — kept in lockstep with the classifier by
    the inline test below (openProblem + permanentGap = 3). -/
def pvsnpPermanentGaps : List String :=
  [ "p_ne_np_open"                        -- C3  (the conjecture)
  , "three_sat_threshold_constant_open"   -- C17 (the k = 3 threshold constant)
  , "physical_np_hardness_open" ]         -- C24 (physical realizability)

/-! ## Inline tests (CLAUDE.md principle 6) -/

#check (classifyPvsNPClaim)
#check (pvsnp_claims_audit)
#check (p_within_np)
#check (p_eq_np_iff_np_within_p)
#check (unbounded_needle_and_haystack)
#check (polynomial_haystack_is_finite)
#check (finite_table_does_not_fix_growth)
#check (every_polynomial_falls_below_two_pow)
#check (one_clause_in_eight_is_falsified)
#check (first_moment_bound_holds)
#check (first_moment_threshold_bracketed)
#check (brute_force_leaves_the_universe)
#check (brute_force_leaves_the_laptop)
#check (p_ne_np_open)

/-- Regression: the classifier is total on all twenty-four claims. -/
example : ∀ c : PvsNPClaim, ∃ v : PvsNPVerdict, classifyPvsNPClaim c = v :=
  fun c => ⟨classifyPvsNPClaim c, rfl⟩

/-- Regression: all twenty-four claims are registered. -/
example : allPvsNPClaims.length = 24 := rfl

/-- Regression: the open-problem and permanent-gap counts together match the
    recorded gap list — the classifier and the sorry inventory cannot drift apart
    silently. -/
example :
    (allPvsNPClaims.filter (fun c =>
      (classifyPvsNPClaim c == .openProblem) || (classifyPvsNPClaim c == .permanentGap))).length =
      pvsnpPermanentGaps.length := by decide

/-- Regression: the seven verdict counts sum to twenty-four. -/
example : 11 + 5 + 1 + 2 + 2 + 1 + 2 = 24 := by decide

/-- Regression: exactly fourteen claims have machine-checked standing here (eleven
    theorems, one anchored measurement, two self-measurements). -/
example :
    (allPvsNPClaims.filter (fun c =>
      (classifyPvsNPClaim c == .provenInHouse) ||
      (classifyPvsNPClaim c == .empiricallyAnchored) ||
      (classifyPvsNPClaim c == .selfMeasured))).length = 14 := by decide

/-- Regression: the conjecture is a Prop of the expected shape. -/
example : PNeNP ↔ ¬ (∀ L : DecisionProblem, InNP L → InP L) := pNeNP_iff

/-- Regression: the physical model that is exactly P is a `PhysicalModel`. -/
example : PhysicalModel := ⟨InP, fun _ h => h⟩

-- If PvsNPClaim gains a 25th constructor, `classifyPvsNPClaim` will not
-- typecheck until a 25th arm is added — a deliberate regression fence.

-- @audit type:axiom-trace
#print axioms pvsnp_claims_audit
#print axioms p_within_np
#print axioms first_moment_threshold_bracketed
#print axioms brute_force_leaves_the_universe

end PhysProof.Metatheory.PvsNPCompiled

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards
-- (applied ONLY to the sorry-free declarations; the three permanent
--  sorrys are deliberately UNguarded)
namespace PhysProof.Metatheory.PvsNPCompiled
assert_no_sorry classifyPvsNPClaim
assert_no_sorry pvsnp_claims_audit
assert_no_sorry p_within_np
assert_no_sorry p_eq_np_iff_np_within_p
assert_no_sorry unbounded_needle_and_haystack
assert_no_sorry polynomial_haystack_is_finite
assert_no_sorry finite_table_does_not_fix_growth
assert_no_sorry every_polynomial_falls_below_two_pow
assert_no_sorry one_clause_in_eight_is_falsified
assert_no_sorry first_moment_bound_holds
assert_no_sorry first_moment_threshold_bracketed
assert_no_sorry brute_force_leaves_the_universe
assert_no_sorry brute_force_leaves_the_laptop
assert_pure_kernel classifyPvsNPClaim
assert_pure_kernel pvsnp_claims_audit
assert_pure_kernel p_within_np
assert_pure_kernel p_eq_np_iff_np_within_p
assert_pure_kernel unbounded_needle_and_haystack
assert_pure_kernel polynomial_haystack_is_finite
assert_pure_kernel finite_table_does_not_fix_growth
assert_pure_kernel every_polynomial_falls_below_two_pow
assert_pure_kernel one_clause_in_eight_is_falsified
assert_pure_kernel first_moment_bound_holds
assert_pure_kernel first_moment_threshold_bracketed
assert_pure_kernel brute_force_leaves_the_universe
assert_pure_kernel brute_force_leaves_the_laptop
end PhysProof.Metatheory.PvsNPCompiled
-- ============================================================
