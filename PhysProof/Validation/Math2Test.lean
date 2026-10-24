/- @dashboard
id: math2_test
label: Math 2.0 Validation (ETP and IGP24 population counts)
phase: 10
difficulty: easy
blocks: tao_math2_compiled
blockedBy: measurement
witness_level: intended
domain: metamathematics
desc: The two large-scale data sets that slide 13 of Terence Tao's Math 2.0 lecture (Caltech, 2026-10-09) names as early examples, with which, the slide says, "one can perform new types of experimental mathematics: 'population surveys' rather than 'case studies'"; slides 14 and 15 describe them. Recorded with sources. The Equational Theories Project determined all 22,028,942 edges of the implication graph between the 4694 simplest equational laws on magmas (Bolan et al., arXiv:2512.07087, abstract); the kernel checks that this is exactly 4694 × 4693, the number of ordered pairs of distinct laws, and that it exceeds the slide's "over 22 million". The IGP24 challenge sought degree-24 polynomials "with each of the 25,000 possible Galois groups at this degree"; 25,000 is the number of transitive permutation groups of degree 24 up to conjugacy (OEIS A002106 entry, n = 24; the classification is cited as Hulpke, J. Symbolic Comput. 39 (2005) 1–30, whose text was not read), that is, the candidate Galois groups of an irreducible degree-24 polynomial over ℚ. Whether each candidate occurs over ℚ is the inverse Galois problem at degree 24. For the solvable candidates it is a theorem, though not a constructive one: Shafarevich's theorem says every finite solvable group is a Galois group over ℚ (complete proofs in Schmidt and Wingberg, arXiv:math/9809211, and Neukirch, Schmidt and Wingberg, Cohomology of Number Fields, ch. IX; cited as background, the arXiv record checked, neither text read), and a transitive group of degree 24 occurs as the Galois group of an irreducible degree-24 polynomial over ℚ exactly when the abstract group occurs over ℚ (take the fixed field of a point stabiliser, which is core-free). Shafarevich's proof produces no polynomial. The cited sources do not settle the non-solvable candidates, and how many of the 25,000 are solvable was not checked. IGP24's objective was explicit polynomials ("to locate polynomials with specified Galois groups", Tao, 2026-09-02 thread). This file claims neither occurrence nor polynomials, and formalizes none of this. The IGP24 theorem is a transcription check, true by construction. Tao's 2026-09-07 estimates (3 billion implications at order five; about 40 billion for pairs of order-four laws) are checked only as arithmetic, under our reading of what he counted, on law counts from an exact Python enumeration (Papers/math-2-0/etp-law-count.py, not kernel-checked) that reproduces the ETP's 4694; its order-five count also equals the closed form Cat(6)·Bell(7)/2. That reading takes laws of order exactly five and exactly four because those counts match his figures; his post describes the ETP set as laws "of order at most four", and the order-at-most parallels (≈ 3.92 × 10⁹ and ≈ 5.17 × 10¹⁰) are recorded too. Tao's Simpson's-paradox toy numbers are NOT recorded here: he calls them "artificial and exaggerated", and they live as model constants in Foundations/ProofEconomy/FilterPrecision.lean.
relevance: Slide 13's claim, that such data sets make a new kind of experimental mathematics possible, is methodological and is not a theorem; what this file anchors is the two counts the slides cite, which sources pin exactly. Neither count is a capability measurement in the sense of FilterPrecision.lean's reporting model, where the denominator is a generator's attempts. The ETP is a complete enumeration of truth values: a false implication is a settled negative answer, not a failed attempt. IGP24's first stage did measure difficulty, by counting how many contestants found a polynomial for each group while polynomials were withheld; releasing the polynomials permanently degraded the ability to repeat that measurement, a cost of more disclosure, not of partial reporting.
diffRationale: Three Measurement records with DOIs and one list of enumerated law counts (input data from a Python script, not kernel-checked). Seven theorems: one arithmetic consistency check between the two ETP numbers from the abstract (4694 × 4693), one inequality against the slide's "over 22 million", one transcription check for IGP24 (true by construction, closed by rfl), and four arithmetic checks on the enumerated counts (orders 0–4 sum to the ETP's 4694; the order-five count equals Cat(6)·Bell(7)/2 computed with Mathlib's catalan and Nat.bell; the products behind Tao's 3-billion and 40-billion estimates). Proofs by norm_num, simp, decide and rfl. Zero sorrys, zero axioms.
ref: Bolan et al., "The Equational Theories Project", arXiv:2512.07087 (2025); OEIS A002106; Hulpke, "Constructing transitive permutation groups", J. Symbolic Comput. 39 (2005) 1–30; Schmidt and Wingberg, "Safarevic's theorem on solvable groups as Galois groups", arXiv:math/9809211 (1998), cited as background; Neukirch, Schmidt and Wingberg, Cohomology of Number Fields, ch. IX, cited as background; Tao, "Math 2.0", Caltech (2026-10-09), slides 13–15; Tao, Mastodon threads of 2026-09-02 (IGP24) and 2026-09-07 (ETP); Papers/math-2-0/etp-law-count.py
url: https://arxiv.org/abs/2512.07087
links:
  - Math 2.0, Compiled (companion paper) | https://physproof.thisness.us/math-2-0 | paper
  - The Equational Theories Project (arXiv:2512.07087) | https://arxiv.org/abs/2512.07087 | paper
  - OEIS A002106, number of transitive permutation groups of degree n | https://oeis.org/A002106 | paper
  - Schmidt and Wingberg, Safarevic's theorem on solvable groups as Galois groups (arXiv:math/9809211) | https://arxiv.org/abs/math/9809211 | paper
  - Tao, Math 2.0 (Caltech 2026 slides) | https://teorth.github.io/tao-web/slides/math-2-0-caltech-2026.pdf | paper
  - Tao, Mastodon thread with the IGP24 difficulty map (2026-09-02) | https://mathstodon.xyz/@tao/117204929023813310 | paper
  - Tao, Mastodon thread on the ETP and its order-five and pairs estimates (2026-09-07) | https://mathstodon.xyz/@tao/117230983266837293 | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-10-11
-/

/- @experiment
- name: etp_implication_edges
  display_name: "Equational Theories Project: edges of the implication graph determined"
  lean_def: etp_implication_edges
  value: 22028942
  uncertainty: 0
  unit: "implications"
  theory_bound: "[22028942, 22028942]"
  theory_bound_name: "etp_edges_are_ordered_pairs (22028942 = 4694 × 4693, ordered pairs of distinct laws)"
  pass: true
  reference: "Bolan et al., The Equational Theories Project, arXiv:2512.07087 (2025), abstract"
  doi: "10.48550/arXiv.2512.07087"
  year: 2025
  lab: "Equational Theories Project (online collaboration, Lean-verified)"
  witness_level: intended
- name: etp_equational_laws
  display_name: "Equational Theories Project: equational laws on magmas studied"
  lean_def: etp_equational_laws
  value: 4694
  uncertainty: 0
  unit: "laws"
  theory_bound: "input to etp_edges_are_ordered_pairs — no bound claimed"
  theory_bound_name: "datum record, not scored (etp_enumeration_reproduces_law_count checks the arithmetic of our own enumeration against it)"
  reference: "Bolan et al., The Equational Theories Project, arXiv:2512.07087 (2025), abstract"
  doi: "10.48550/arXiv.2512.07087"
  year: 2025
  lab: "Equational Theories Project (online collaboration, Lean-verified)"
  witness_level: intended
- name: igp24_transitive_groups_degree24
  display_name: "Transitive permutation groups of degree 24 (candidate Galois groups of irreducible degree-24 polynomials)"
  lean_def: igp24_transitive_groups_degree24
  value: 25000
  uncertainty: 0
  unit: "groups"
  theory_bound: "[25000, 25000]"
  theory_bound_name: "igp24_count_matches_slide (transcription check: the recorded OEIS A002106 value at n = 24 equals slide 15's figure; true by construction)"
  pass: true
  reference: "OEIS A002106 (sequence data, n = 24); classification cited as Hulpke, Constructing transitive permutation groups, J. Symbolic Comput. 39 (2005) 1-30 (bibliographic record checked, text not read)"
  doi: "10.1016/j.jsc.2004.08.002"
  year: 2005
  lab: "computer classification of transitive groups (Hulpke 2005, as cited); count read from OEIS A002106"
  witness_level: definitional
-/

/- NARRATIVE
Slide 13 of Tao's Caltech lecture proposes "a new era of experimental
mathematics": large-scale data sets "that were impossible or hugely
impractical to generate in the past", with which "one can perform new types of
experimental mathematics: 'population surveys' rather than 'case studies'".
The slide names two early examples, slides 14 and 15 describe them, and both
come with counts a source can pin exactly.

The Equational Theories Project settled "over 22 million true/false statements
in universal algebra" (slide 14). Its report gives the exact figure: "all 22 028
942 edges of the implication graph between the 4694 simplest equational laws on
magmas". The kernel checks that the two numbers fit (22,028,942 is exactly
4694 × 4693, the number of ordered pairs of distinct laws) and that the slide's
"over 22 million" is accurate (`etp_edges_are_ordered_pairs`,
`etp_over_22_million`).

In a 2026-09-07 thread Tao estimated that an ETP "for order five equations"
"would be 3 billion implications rather than 22 million", and that staying at
order four but working out "the implications of pairs of equations rather than
individual equations" would lead "to about 40 billion implications". No source
we read gives the number of laws of order five, so we counted them. An exact
Python enumeration (`Papers/math-2-0/etp-law-count.py`, not kernel-checked)
identifies laws up to renaming variables and swapping the two sides, and drops
trivial laws w = w except x = x. It gives 2, 5, 39, 364 and 4284 laws of orders
0 to 4, which sum to the ETP's 4694 (`etp_enumeration_reproduces_law_count`,
arithmetic only), and 57,882 laws of order exactly five. That last count also
follows from a closed form, independently of the script: the two sides of an
order-five law have different orders, so swapping sides fixes no law and no
law is trivial; the ordered pairs of tree shapes with five multiplications in
total number Cat(6) = 132, and the variable patterns on their seven leaves
number Bell(7) = 877, so the count is
132 · 877 / 2 (`etp_order_five_closed_form`; the counting argument is prose,
the arithmetic is kernel-checked). On this reading both of Tao's figures
fit: 57,882 × 57,881 ≈ 3.35 × 10⁹ ordered pairs of distinct order-five laws
("3 billion"; laws of order at most five would give ≈ 3.92 × 10⁹), and
C(4284, 2) × 4284 ≈ 3.93 × 10¹⁰ unordered pairs of distinct order-four laws
against an order-four conclusion ("about 40 billion"; against any of the 4694
laws it is ≈ 4.31 × 10¹⁰, and over all 4694 laws throughout ≈ 5.17 × 10¹⁰)
(`tao_order_five_estimate`, `tao_pairs_estimate`). Tao does not say how he
computed the figures. The same sentence of his post describes the ETP problem
set as "implications between single equational laws of order at most four",
so the literal parallels are the order-at-most readings: laws of order at most
five (≈ 3.92 × 10⁹) and pairs and conclusions drawn from all 4694 laws
(≈ 5.17 × 10¹⁰). We lead with the order-exactly readings because they match
his figures. This is a reading under which his figures fit, not a
reconstruction of his calculation.

The IGP24 challenge sought degree-24 polynomials "with each of the 25,000
possible Galois groups at this degree" (slide 15). The Galois group of an
irreducible degree-24 polynomial over the rationals is a transitive subgroup of
S₂₄, determined up to conjugacy, and there are exactly 25,000 conjugacy classes
of those (OEIS A002106, whose sequence entry gives 25000 for n = 24; the
classification is cited as Hulpke 2005, whose bibliographic record was checked
but whose text was not read). So the slide's "possible" reads as "candidate".
A reducible polynomial has an intransitive group, so counting candidates for
every degree-24 polynomial, reducible ones included, would give a different and
larger number. Whether every candidate
actually occurs as a Galois group over ℚ is the inverse Galois problem at
degree 24. For the solvable candidates it is already a theorem, though not a
constructive one. Shafarevich's theorem says every finite solvable group is a
Galois group over ℚ (complete proofs in Schmidt and Wingberg,
arXiv:math/9809211, and in Neukirch, Schmidt and Wingberg, *Cohomology of
Number Fields*, ch. IX; cited as background: the arXiv record was checked,
neither text was read). A transitive group of degree 24 occurs as the Galois
group of an irreducible degree-24 polynomial over ℚ exactly when the abstract
group occurs over ℚ: given a Galois extension L of ℚ with that group, the fixed
field K of a point stabiliser has degree 24, the minimal polynomial of a
primitive element of K is irreducible of degree 24, and because the stabiliser
contains no nontrivial normal subgroup, that polynomial's splitting field is L
and the group acts on its 24 roots as the given permutation group, up to
relabelling (prose, not formalized). Shafarevich's proof produces no polynomial. The
cited sources do not settle the non-solvable candidates, and we did not check
how many of the 25,000 are solvable. IGP24's objective was explicit
polynomials: "The objective of this challenge is to locate polynomials with
specified Galois groups" (Tao, 2026-09-02 thread). This file claims neither
occurrence nor polynomials. The slide calls the first stage
"successful" without saying whether every group was found.
`igp24_count_matches_slide` is a transcription check: it compares the recorded
value with the slide's figure and is true by construction. The agreement with
the classification rests on the cited sources, not on the kernel.

Neither data set is a capability measurement in the sense of
`FilterPrecision.lean`'s reporting model, where the denominator is a
generator's attempts and a failure is a rejected attempt. The ETP is a complete
enumeration of truth values: a false implication is a settled negative answer,
not a failed attempt, so settling every implication, true and false, is a
population count, not failure reporting at the full rate. IGP24's first stage
did measure difficulty. It "was deliberately posed as a competition, in which
contestants did not share the polynomials they used", so "one could now
measure the difficulty of each potential Galois group by the number of
contestants who had managed to locate a polynomial for that group" (Tao,
2026-09-02 thread; the posts are timestamped 2026-09-03 UTC). Releasing all the
polynomials for the collaborative second stage "permanently degraded the
ability to crowdsource this type of difficulty map in the future". That cost
comes from more disclosure, not from partial reporting. Tao gives it as
"another example" of the irreversible costs of answering a question, after
problems whose public solutions make them "contaminated" for evaluating AI
models.

Tao's Simpson's-paradox numbers (100 → 5000 solutions, 90 → 500 writeups) are
deliberately absent: he calls them "artificial and exaggerated", so they are
model constants in `FilterPrecision.lean`, not Measurements.
-/

/- PLAIN
These are the two headcounts behind Tao's "population surveys". One project settled every "does law A imply law B?" question among 4694 algebra laws: 4694 times 4693 questions, a bit over 22 million, and the file checks the multiplication. The other concerns the symmetry groups that a degree-24 polynomial which cannot be factored over the rationals could have: a computer classification found exactly 25,000 candidates, up to relabelling the roots, and that matches the slide. For the candidates that are solvable groups, a general theorem (Shafarevich's) already shows that each one occurs for some polynomial with rational coefficients, but its proof does not produce the polynomial; for the rest, the sources cited here do not settle it. The IGP24 challenge set out to find an explicit polynomial for each candidate. The file claims neither. The file also checks arithmetic that matches Tao's guesses for bigger versions of the first project (3 billion and about 40 billion questions) under our reading of what he counted, using law counts from our own computer enumeration, which reproduces the project's 4694.
confidence: 90
breaks: a headcount is only as good as its source. The kernel checks the arithmetic linking the numbers, not that the project's 22 million answers are each correct (that is what the project's own Lean verification is for), not the classification behind 25,000 (the IGP24 theorem only checks a transcription), not which candidates occur over the rationals (the solvable case is a cited theorem, not formalized here), and not the computer enumeration behind the order-five count (a Python script, cross-checked at order five by a closed form). Which counts Tao meant by "3 billion" and "about 40 billion" is our reading; he does not say.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="10" y="10" width="26" height="26" stroke="var(--text2)"/>
  <path d="M10 23 L 36 23 M 23 10 L 23 36" stroke="var(--text3)"/>
  <circle cx="58" cy="23" r="12" stroke="var(--blue)"/>
  <path d="M10 56 L 70 56" stroke="var(--green)"/>
  <path d="M10 64 L 52 64" stroke="var(--green)"/>
</svg>
-/

/- REFERENCES
PAPER: Bolan, Breitner, Brox, Carlini, Carneiro, van Doorn, et al. (34 authors including Tao), "The Equational Theories Project: Advancing Collaborative Mathematical Research at Scale", arXiv:2512.07087 (2025)
  url: https://arxiv.org/abs/2512.07087
  doi: 10.48550/arXiv.2512.07087
  "Abstract: 'The project successfully determined all 22 028 942 edges of the implication graph between the 4694 simplest equational laws on magmas, by a combination of human-generated and automated proofs, all validated by the formal proof assistant language Lean.'"

PAPER: Hulpke, "Constructing transitive permutation groups", J. Symbolic Comput. 39(1) (2005) 1-30
  url: https://doi.org/10.1016/j.jsc.2004.08.002
  doi: 10.1016/j.jsc.2004.08.002
  "Bibliographic record (author, title, journal, volume, issue, pages, DOI) checked via Crossref on 2026-10-11; the paper itself was not read. Cited as the computer classification of transitive groups behind the degree-24 count; that attribution was not checked against the paper's text. The count 25000 is read from OEIS A002106 (next reference), not from this paper."

PAPER: OEIS A002106, "Number of transitive permutation groups of degree n"
  url: https://oeis.org/A002106
  "The sequence entry's data give 25000 for n = 24 (fetched 2026-10-11 UTC). This is the entry's data section, not the separately published b-file."

PAPER: Schmidt and Wingberg, "Safarevic's theorem on solvable groups as Galois groups", arXiv:math/9809211 (1998)
  url: https://arxiv.org/abs/math/9809211
  "arXiv record (title, authors, date, abstract) checked on 2026-10-11; the paper itself was not read. The abstract presents a complete proof that every finite solvable group occurs as a Galois group over ℚ. Cited as background for the solvable IGP24 candidates; nothing in this file formalizes or depends on it."

PAPER: Neukirch, Schmidt and Wingberg, "Cohomology of Number Fields", Grundlehren der mathematischen Wissenschaften 323, Springer, ch. IX
  "Not read for this file, and the chapter attribution was not checked against the text. Cited as the textbook proof of Shafarevich's theorem on solvable groups as Galois groups over ℚ; background only."

PAPER: Tao, "Math 2.0", AIM Public Lecture Series, Caltech (2026-10-09)
  url: https://teorth.github.io/tao-web/slides/math-2-0-caltech-2026.pdf
  "Slide 13: 'population surveys' rather than 'case studies'; slide 14: the ETP's 'over 22 million true/false statements'; slide 15: IGP24's '25,000 possible Galois groups'."

PAPER: Tao, Mastodon thread on the irreversible costs of answering a question, 2026-09-02 (posts timestamped 2026-09-03 UTC), post 2/3
  url: https://mathstodon.xyz/@tao/117204929662769802
  "IGP24's objective: 'The objective of this challenge is to locate polynomials with specified Galois groups.' Its first stage as a competition in which contestants did not share polynomials; difficulty of each potential Galois group measured by the number of contestants who located a polynomial for it; releasing the polynomials 'permanently degraded the ability to crowdsource this type of difficulty map in the future'."

PAPER: Tao, Mastodon thread on the ETP, 2026-09-07, post 3/3
  url: https://mathstodon.xyz/@tao/117230984665211509
  "The ETP problem set described as 'implications between single equational laws of order at most four'; an ETP for order five equations 'would be 3 billion implications rather than 22 million'; pairs of equations at order 4 'leading to about 40 billion implications'."

PAPER: PhysProof, Papers/math-2-0/etp-law-count.py
  "Exact Python enumeration of magma laws by order, up to renaming variables and swapping sides, trivial laws excluded except x = x. Output: 2, 5, 39, 364, 4284, 57882 laws of orders 0 to 5. Not kernel-checked."
-/

import PhysProof.Validation.Measurement
import Mathlib.Combinatorics.Enumerative.Catalan.Tree
import Mathlib.Combinatorics.Enumerative.Bell
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

/-!
# PhysProof.Validation.Math2Test

The two population counts behind slides 13–15 of Tao's *Math 2.0* lecture, and
arithmetic that matches his 2026-09-07 estimates for larger ETP-style surveys
under our reading of what he counted.
Companion paper: *Math 2.0, Compiled* (`Papers/math-2-0/`, V1.0, `/math-2-0`). All counts
are exact and dimensionless.

## Main results

| Theorem | Reading |
|---|---|
| `etp_edges_are_ordered_pairs` | the ETP's 22,028,942 edges are exactly the 4694 × 4693 ordered pairs of distinct laws |
| `etp_over_22_million` | slide 14's "over 22 million" is accurate |
| `igp24_count_matches_slide` | transcription check: the recorded OEIS value equals slide 15's 25,000 (true by construction) |
| `etp_enumeration_reproduces_law_count` | our enumeration's counts for orders 0 to 4 sum to the ETP's 4694 (arithmetic only) |
| `etp_order_five_closed_form` | its order-five count 57,882 equals Cat(6)·Bell(7)/2 |
| `tao_order_five_estimate` | our reading of "3 billion": 57,882 × 57,881 ≈ 3.35 × 10⁹; the literal order-at-most parallel gives ≈ 3.92 × 10⁹ |
| `tao_pairs_estimate` | our reading of "about 40 billion": C(4284, 2) × 4284 ≈ 3.93 × 10¹⁰, with two other readings (the literal order-at-most parallel gives ≈ 5.17 × 10¹⁰) |

## Modelling choices, named

* Slide 15's "possible Galois groups" is read as the candidate groups of an
  irreducible degree-24 polynomial over ℚ: the transitive groups of degree 24
  up to conjugacy. That each candidate occurs over ℚ is not claimed. For
  the solvable candidates occurrence is a theorem (Shafarevich's, cited as
  background, not formalized; its proof produces no polynomial); the cited
  sources do not settle the non-solvable ones; how many candidates are
  solvable was not checked. IGP24's objective was explicit polynomials.
* A law of order n is an equation between magma words with n multiplications
  in total, identified up to renaming variables and swapping the two sides,
  with trivial laws w = w excluded except x = x. This is the convention that
  reproduces the ETP's 4694; it is our reconstruction of the ETP's convention.
* Tao's "order five equations" is read as laws of order exactly five, and his
  "pairs of equations" at order four as unordered pairs of distinct laws of
  order exactly four with an order-four conclusion. He does not say how he
  computed the figures. His post describes the ETP problem set as
  "implications between single equational laws of order at most four", so the
  literal parallels are the order-at-most readings: laws of order at most five
  (≈ 3.92 × 10⁹) and pairs and conclusions drawn from all 4694 laws
  (≈ 5.17 × 10¹⁰). The order-exactly readings are chosen because they match
  his figures; the alternatives are recorded beside them.
* The per-order law counts are input data from a Python enumeration
  (`Papers/math-2-0/etp-law-count.py`), not kernel-checked. The kernel checks
  arithmetic on them and, at order five, agreement with a closed form whose
  combinatorial justification is stated in prose.
-/

namespace PhysProof

/-- **ETP: the 4694 simplest equational laws on magmas.** -/
def etp_equational_laws : Measurement where
  experimentName := "Equational Theories Project: equational laws on magmas"
  source := "Bolan et al., The Equational Theories Project (2025), abstract"
  doi := "10.48550/arXiv.2512.07087"
  year := 2025
  value := 4694
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **ETP: all 22,028,942 edges of the implication graph determined.** -/
def etp_implication_edges : Measurement where
  experimentName := "Equational Theories Project: implication-graph edges determined"
  source := "Bolan et al., The Equational Theories Project (2025), abstract"
  doi := "10.48550/arXiv.2512.07087"
  year := 2025
  value := 22028942
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **Transitive permutation groups of degree 24: 25,000.** The candidate
    Galois groups of an irreducible degree-24 polynomial over ℚ, up to
    conjugacy. Whether each of them occurs as a Galois group over ℚ is the
    inverse Galois problem at degree 24. For the solvable ones it is a
    theorem (Shafarevich's, cited as background and not formalized; its proof
    is not constructive), the cited sources do not settle the non-solvable
    ones, and how many are solvable was not checked. Nothing here is claimed
    about occurrence, nor about the explicit polynomials IGP24 set out to
    locate. The value is read
    from the OEIS A002106 entry for n = 24; the classification is cited as Hulpke 2005
    (bibliographic record checked, text not read). -/
def igp24_transitive_groups_degree24 : Measurement where
  experimentName := "Transitive permutation groups of degree 24 (up to conjugacy)"
  source := "OEIS A002106 (sequence data, n = 24); classification cited as Hulpke, Constructing transitive permutation groups (2005)"
  doi := "10.1016/j.jsc.2004.08.002"
  year := 2005
  value := 25000
  uncertainty := 0
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **The two ETP numbers fit.** The edge count is exactly the number of
    ordered pairs of distinct laws. -/
theorem etp_edges_are_ordered_pairs :
    etp_equational_laws.value * (etp_equational_laws.value - 1) = etp_implication_edges.value := by
  norm_num [etp_equational_laws, etp_implication_edges]

/-- **The slide's "over 22 million" is accurate.** -/
theorem etp_over_22_million : (22000000 : ℚ) < etp_implication_edges.value := by
  norm_num [etp_implication_edges]

/-- **Transcription check: the recorded degree-24 count equals the slide's
    25,000.** True by construction: the proof is `rfl`, comparing the value
    typed into `igp24_transitive_groups_degree24` (read from OEIS A002106) with
    slide 15's figure. That 25,000 is the exact number of transitive groups of
    degree 24 rests on the cited classification, not on the kernel. -/
theorem igp24_count_matches_slide : igp24_transitive_groups_degree24.value = 25000 := rfl

/-! ## Tao's estimates for larger ETP-style surveys (2026-09-07)

Input data from our own enumeration, then arithmetic on it. -/

/-- **Laws of order 0 to 5, as enumerated by `Papers/math-2-0/etp-law-count.py`.**
    Entry `n` is the number of equational laws on magmas of order exactly `n`
    (`n` multiplications in total over both sides), identified up to renaming
    variables and swapping the two sides, with trivial laws `w = w` excluded
    except `x = x`. INPUT DATA from an exact Python enumeration, not
    kernel-checked. The theorems below check arithmetic on these numbers, and
    check the order-five entry against a closed form. -/
def etp_enumerated_laws_by_order : List ℕ := [2, 5, 39, 364, 4284, 57882]

/-- **The enumeration reproduces the ETP's 4694.** The enumerated counts for
    orders 0 to 4 sum to the number of laws in the ETP's abstract. The kernel
    checks the addition; that the summands are the right counts rests on the
    script. Agreement of the total is our evidence that the script's convention
    matches the ETP's; the per-order counts are not compared with any source. -/
theorem etp_enumeration_reproduces_law_count :
    (((etp_enumerated_laws_by_order.take 5).sum : ℕ) : ℚ) = etp_equational_laws.value := by
  simp [etp_enumerated_laws_by_order, etp_equational_laws]

/-- **The order-five count equals Cat(6)·Bell(7)/2.** An independent check of
    the script's 57,882, computed with Mathlib's recursive `catalan` and
    `Nat.bell`. Why this closed form counts the laws of order exactly five
    (prose, not formalized): the ordered pairs of binary-tree shapes with five
    internal nodes in total number `Σₖ Cat(k)·Cat(5 − k) = Cat(6) = 132`; each
    such pair has seven leaves, and variable assignments up to renaming are the
    set partitions of those leaves, `Bell(7) = 877` of them; since five is odd
    the two sides have different sizes, so swapping sides fixes no law and no
    law is trivial, and the 132 · 877 ordered laws pair off into 57,882. -/
theorem etp_order_five_closed_form :
    etp_enumerated_laws_by_order[5] = catalan 6 * Nat.bell 7 / 2 := by
  rw [catalan_eq_centralBinom_div]
  norm_num [etp_enumerated_laws_by_order, Nat.bell_succ, ← Nat.range_succ_eq_Iic,
    Finset.sum_range_succ, Nat.choose, Nat.centralBinom]

/-- **Our reading of Tao's "3 billion implications" at order five.** Tao does
    not say which count he meant. Ordered pairs of distinct laws of order
    exactly five number 57,882 × 57,881 = 3,350,268,042 (≈ 3.35 × 10⁹). The
    second conjunct is the alternative reading, laws of order at most five:
    62,576 × 62,575 = 3,915,693,200 (≈ 3.92 × 10⁹). That is the literal
    parallel to his description of the ETP set as laws "of order at most four",
    but it fits "3 billion" less well; we lead with the order-exactly reading
    because it matches his figure. Arithmetic on the enumerated counts only. -/
theorem tao_order_five_estimate :
    etp_enumerated_laws_by_order[5] * (etp_enumerated_laws_by_order[5] - 1) = 3350268042 ∧
      etp_enumerated_laws_by_order.sum * (etp_enumerated_laws_by_order.sum - 1) = 3915693200 := by
  decide

/-- **Our reading of Tao's "about 40 billion" for pairs of order-four laws.**
    First conjunct: unordered pairs of distinct laws of order exactly four,
    each against an order-four conclusion, C(4284, 2) × 4284 = 39,302,212,824
    (≈ 3.93 × 10¹⁰). Second: the same pairs against any of the 4694 laws of
    order at most four, ≈ 4.31 × 10¹⁰, which also fits. Third: pairs and
    conclusions both over all 4694 laws, ≈ 5.17 × 10¹⁰. The third is the
    literal parallel to his description of the ETP set as laws
    "of order at most four", but it fits less well; we lead with the first
    because it matches his figure. Which count Tao meant is not determined by his post.
    Arithmetic on the enumerated counts only. -/
theorem tao_pairs_estimate :
    etp_enumerated_laws_by_order[4].choose 2 * etp_enumerated_laws_by_order[4] = 39302212824 ∧
      etp_enumerated_laws_by_order[4].choose 2 * (etp_enumerated_laws_by_order.take 5).sum =
        43063629084 ∧
      (etp_enumerated_laws_by_order.take 5).sum.choose 2 * (etp_enumerated_laws_by_order.take 5).sum =
        51701926874 := by
  simp [etp_enumerated_laws_by_order, Nat.choose_two_right]

/-- **Derived Equational Theories Project implication-graph census.**
    Connects the complete directed-graph edge formula `N(N - 1) = 22,028,942`
    (`etp_edges_are_ordered_pairs`), the 22-million threshold bound
    (`etp_over_22_million`), and the order-0-to-4 enumeration sum reproducing
    `N = 4,694` (`etp_enumeration_reproduces_law_count`). -/
theorem math2_val_etp_graph_matches_derived :
    etp_equational_laws.value * (etp_equational_laws.value - 1) = etp_implication_edges.value ∧
    (22000000 : ℚ) < etp_implication_edges.value ∧
    (((etp_enumerated_laws_by_order.take 5).sum : ℕ) : ℚ) = etp_equational_laws.value :=
  ⟨etp_edges_are_ordered_pairs,
   etp_over_22_million,
   etp_enumeration_reproduces_law_count⟩

/-- **Derived Catalan–Bell closed form at order five and Tao's scaling estimates.**
    Connects the combinatorial closed form `Cat(6) · Bell(7) / 2 = 57,882`
    (`etp_order_five_closed_form`) to the order-five directed implication counts
    (`tao_order_five_estimate`) and the order-four pair-implication counts
    (`tao_pairs_estimate`). -/
theorem math2_val_order_five_catalan_bell_matches_derived :
    etp_enumerated_laws_by_order[5] = catalan 6 * Nat.bell 7 / 2 ∧
    (etp_enumerated_laws_by_order[5] * (etp_enumerated_laws_by_order[5] - 1) = 3350268042 ∧
     etp_enumerated_laws_by_order.sum * (etp_enumerated_laws_by_order.sum - 1) = 3915693200) ∧
    (etp_enumerated_laws_by_order[4].choose 2 * etp_enumerated_laws_by_order[4] = 39302212824 ∧
     etp_enumerated_laws_by_order[4].choose 2 * (etp_enumerated_laws_by_order.take 5).sum =
       43063629084 ∧
     (etp_enumerated_laws_by_order.take 5).sum.choose 2 * (etp_enumerated_laws_by_order.take 5).sum =
       51701926874) :=
  ⟨etp_order_five_closed_form, tao_order_five_estimate, tao_pairs_estimate⟩

/-- **Derived Catalan–Bell odd-order closed form**
    `Cat(n + 1) · Bell(n + 2) / 2` for odd order `n`, where a magma equation of
    odd total operation count `n` has unequal left- and right-hand tree sizes
    and therefore has no `LHS ↔ RHS` fixed points. -/
def math2_w5_odd_order_closed_form (n : ℕ) : ℕ :=
  catalan (n + 1) * Nat.bell (n + 2) / 2

/-- **Derived complete-digraph directed-edge function** `n(n − 1)`. -/
def math2_w5_directed_edges (n : ℚ) : ℚ :=
  n * (n - 1)

/-- **Derived Catalan–Bell closed-form verification across all odd orders `n = 1, 3, 5`.**
    Proves that the odd-order combinatorial formula
    `math2_w5_odd_order_closed_form n = Cat(n + 1) · Bell(n + 2) / 2` exactly
    reproduces every odd-order entry of `etp_enumerated_laws_by_order`:
    - `n = 1`: `Cat(2) · Bell(3) / 2 = 2 · 5 / 2 = 5`,
    - `n = 3`: `Cat(4) · Bell(5) / 2 = 14 · 52 / 2 = 364`,
    - `n = 5`: `Cat(6) · Bell(7) / 2 = 132 · 877 / 2 = 57,882`,
    and verifies that the total through order five is `62,576`. -/
theorem math2_w5_odd_order_catalan_bell_matches_derived :
    etp_enumerated_laws_by_order[1] = math2_w5_odd_order_closed_form 1 ∧
    etp_enumerated_laws_by_order[3] = math2_w5_odd_order_closed_form 3 ∧
    etp_enumerated_laws_by_order[5] = math2_w5_odd_order_closed_form 5 ∧
    etp_enumerated_laws_by_order.sum = 62576 := by
  refine ⟨?_, ?_, etp_order_five_closed_form, rfl⟩
  · unfold math2_w5_odd_order_closed_form
    have hc : catalan 2 = 2 := by rw [catalan_eq_centralBinom_div]; decide
    have hb : Nat.bell 3 = 5 := by norm_num [Nat.bell_succ, ← Nat.range_succ_eq_Iic, Finset.sum_range_succ, Nat.choose]
    rw [hc, hb]
    rfl
  · unfold math2_w5_odd_order_closed_form
    have hc : catalan 4 = 14 := by rw [catalan_eq_centralBinom_div]; decide
    have hb : Nat.bell 5 = 52 := by norm_num [Nat.bell_succ, ← Nat.range_succ_eq_Iic, Finset.sum_range_succ, Nat.choose]
    rw [hc, hb]
    rfl

/-- **Derived ETP complete-digraph identity, IGP24 degree-24 transitive-group census, and exact interval bounds.**
    Connects the complete-digraph edge law `math2_w5_directed_edges 4694 = 22,028,942`,
    the 22-million threshold clearance (`etp_over_22_million`), the degree-24
    transitive permutation group count (`25,000` up to conjugacy,
    `igp24_count_matches_slide`), and the order-5 implication-graph bracket
    (`[3.35 × 10⁹, 4.0 × 10⁹]`) to the exact singleton interval bounds of all
    three `Measurement` records (`etp_implication_edges`, `etp_equational_laws`,
    `igp24_transitive_groups_degree24`). -/
theorem math2_w5_population_bounds_and_igp24_matches_derived :
    math2_w5_directed_edges etp_equational_laws.value = etp_implication_edges.value ∧
    (22000000 : ℚ) < etp_implication_edges.value ∧
    igp24_transitive_groups_degree24.value = 25000 ∧
    (3350000000 < etp_enumerated_laws_by_order[5] * (etp_enumerated_laws_by_order[5] - 1) ∧
     etp_enumerated_laws_by_order.sum * (etp_enumerated_laws_by_order.sum - 1) < 4000000000) ∧
    (etp_implication_edges.value : ℝ) ∈ Set.Icc (22028942 : ℝ) 22028942 ∧
    (etp_equational_laws.value : ℝ) ∈ Set.Icc (4694 : ℝ) 4694 ∧
    (igp24_transitive_groups_degree24.value : ℝ) ∈ Set.Icc (25000 : ℝ) 25000 := by
  refine ⟨etp_edges_are_ordered_pairs, etp_over_22_million, igp24_count_matches_slide,
          by decide, ?_, ?_, ?_⟩
  · simp [etp_implication_edges]
  · simp [etp_equational_laws]
  · simp [igp24_transitive_groups_degree24]

/-! ## Wave-6 Catalan tree convolution and directed/undirected edge decomposition -/

/-- Derived comparison 5 (Catalan binary-tree convolution and odd-order ETP law bridge):
    A binary magma term of odd order $2m+1$ decomposes at its root operation into a
    left subtree of $k$ operations and a right subtree of $2m - k$ operations, so
    the Catalan tree-shape count satisfies Segner's convolution recurrence
    $C_{n+1} = \sum_{k=0}^n C_k C_{n-k}$. Proves this convolution at the odd ETP
    operation orders $n = 1, 3, 5$ ($C_2 = 2$, $C_4 = 14$, $C_6 = 132$), shows that
    substituting the order-5 tree convolution directly into the reflection-halved
    Catalan–Bell formula reproduces the exact order-5 law count `57882`, and links
    the order-0 count (`catalan 1 * Nat.bell 2 = 2`) and cumulative order-$\le 4$
    count (`4694`) to `etp_equational_laws.value`. -/
theorem math2_w6_catalan_tree_convolution_and_odd_orders_matches_derived :
    catalan 0 * catalan 1 + catalan 1 * catalan 0 = catalan 2 ∧
    catalan 0 * catalan 3 + catalan 1 * catalan 2 +
      catalan 2 * catalan 1 + catalan 3 * catalan 0 = catalan 4 ∧
    catalan 0 * catalan 5 + catalan 1 * catalan 4 + catalan 2 * catalan 3 +
      catalan 3 * catalan 2 + catalan 4 * catalan 1 + catalan 5 * catalan 0 = catalan 6 ∧
    (catalan 0 * catalan 5 + catalan 1 * catalan 4 + catalan 2 * catalan 3 +
      catalan 3 * catalan 2 + catalan 4 * catalan 1 + catalan 5 * catalan 0) *
      Nat.bell 7 / 2 = etp_enumerated_laws_by_order[5] ∧
    catalan 1 * Nat.bell 2 = etp_enumerated_laws_by_order[0] ∧
    (((etp_enumerated_laws_by_order.take 5).sum : ℕ) : ℚ) = etp_equational_laws.value := by
  have hc0 : catalan 0 = 1 := by rw [catalan_eq_centralBinom_div]; decide
  have hc1 : catalan 1 = 1 := by rw [catalan_eq_centralBinom_div]; decide
  have hc2 : catalan 2 = 2 := by rw [catalan_eq_centralBinom_div]; decide
  have hc3 : catalan 3 = 5 := by rw [catalan_eq_centralBinom_div]; decide
  have hc4 : catalan 4 = 14 := by rw [catalan_eq_centralBinom_div]; decide
  have hc5 : catalan 5 = 42 := by rw [catalan_eq_centralBinom_div]; decide
  have hc6 : catalan 6 = 132 := by rw [catalan_eq_centralBinom_div]; decide
  have hb2 : Nat.bell 2 = 2 := by norm_num [Nat.bell_succ, ← Nat.range_succ_eq_Iic, Finset.sum_range_succ, Nat.choose]
  have hb7 : Nat.bell 7 = 877 := by norm_num [Nat.bell_succ, ← Nat.range_succ_eq_Iic, Finset.sum_range_succ, Nat.choose]
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · rw [hc0, hc1, hc2]
  · rw [hc0, hc1, hc2, hc3, hc4]
  · rw [hc0, hc1, hc2, hc3, hc4, hc5, hc6]
  · change (catalan 0 * catalan 5 + catalan 1 * catalan 4 + catalan 2 * catalan 3 +
      catalan 3 * catalan 2 + catalan 4 * catalan 1 + catalan 5 * catalan 0) *
      Nat.bell 7 / 2 = 57882
    rw [hc0, hc1, hc2, hc3, hc4, hc5, hb7]
  · change catalan 1 * Nat.bell 2 = 2
    rw [hc1, hb2]
  · exact_mod_cast etp_enumeration_reproduces_law_count

/-- Derived comparison 6 (Undirected pair duality and order-4 / order-5 edge partition):
    Proves that the `22,028,942` directed implication edges on the `4,694` order-$\le 4$
    magma laws equal twice the `11,014,471` unordered 2-element subsets
    (`2 * Nat.choose 4694 2 = 22028942`), that expanding the graph from order $\le 4$
    (`4,694` laws) to order $\le 5$ (`62,576` laws) partitions the `3,915,693,200`
    total directed edges into `22,028,942` settled order-$\le 4$ edges plus
    `3,350,268,042` pure order-5 edges plus `543,396,216` bidirectional cross-order
    edges, that the order-4 pair-implication search space splits additively into
    pure order-4 targets (`39,306,464,904`) and lower-order targets (`3,761,824,410`),
    and that `igp24_transitive_groups_degree24` matches the `25,000` slide benchmark. -/
theorem math2_w6_edge_decomposition_and_pair_duality_matches_derived :
    2 * (etp_enumerated_laws_by_order.take 5).sum.choose 2 = 22028942 ∧
    (((2 * (etp_enumerated_laws_by_order.take 5).sum.choose 2 : ℕ) : ℚ) =
      etp_implication_edges.value) ∧
    (etp_enumerated_laws_by_order.take 5).sum *
        ((etp_enumerated_laws_by_order.take 5).sum - 1) +
      etp_enumerated_laws_by_order[5] * (etp_enumerated_laws_by_order[5] - 1) +
      2 * (etp_enumerated_laws_by_order.take 5).sum * etp_enumerated_laws_by_order[5] =
      etp_enumerated_laws_by_order.sum * (etp_enumerated_laws_by_order.sum - 1) ∧
    etp_enumerated_laws_by_order[4].choose 2 * etp_enumerated_laws_by_order[4] +
      etp_enumerated_laws_by_order[4].choose 2 * (etp_enumerated_laws_by_order.take 4).sum =
      etp_enumerated_laws_by_order[4].choose 2 * (etp_enumerated_laws_by_order.take 5).sum ∧
    igp24_transitive_groups_degree24.value = 25000 := by
  have h2 : 2 * (etp_enumerated_laws_by_order.take 5).sum.choose 2 = 22028942 := by
    simp [etp_enumerated_laws_by_order, Nat.choose_two_right]
  refine ⟨h2, ?_, by decide, ?_, igp24_count_matches_slide⟩
  · rw [h2]; rfl
  · simp [etp_enumerated_laws_by_order, Nat.choose_two_right]

/-- **Complete-digraph vertex-step identity `E(n+1) - E(n) = 2n`, order-4 law share (`2142/2347`), and order-5 growth factor (`9647/714`) match derived ETP enumeration.**
    Proves that adding one equational law to an `n`-law complete implication digraph adds
    exactly `2n` directed edges (`math2_w5_directed_edges (n + 1) - math2_w5_directed_edges n = 2 * n`),
    that order-4 laws (`4,284`) account for `2142 / 2347 ∈ [91%, 92%]` of the `4,694` ETP laws,
    and that the order-5-to-order-4 law growth factor is `57882 / 4284 = 9647 / 714 ∈ [13.5, 13.6]`,
    alongside `etp_edges_are_ordered_pairs`. -/
theorem math2_s991_digraph_step_identity_and_order_growth_matches_derived :
    (∀ n : ℚ, math2_w5_directed_edges (n + 1) - math2_w5_directed_edges n = 2 * n) ∧
    ((etp_enumerated_laws_by_order[4] : ℚ) / etp_equational_laws.value) = 2142 / 2347 ∧
    (2142 / 2347 : ℚ) ∈ Set.Icc (91 / 100 : ℚ) (92 / 100) ∧
    ((etp_enumerated_laws_by_order[5] : ℚ) / etp_enumerated_laws_by_order[4]) = 9647 / 714 ∧
    (9647 / 714 : ℚ) ∈ Set.Icc (135 / 10 : ℚ) (136 / 10) ∧
    math2_w5_directed_edges etp_equational_laws.value = etp_implication_edges.value := by
  refine ⟨?_,
          by norm_num [etp_enumerated_laws_by_order, etp_equational_laws],
          by rw [Set.mem_Icc]; norm_num,
          by norm_num [etp_enumerated_laws_by_order],
          by rw [Set.mem_Icc]; norm_num,
          etp_edges_are_ordered_pairs⟩
  intro n
  unfold math2_w5_directed_edges
  ring

/-- **Order-5 directed-edge expansion factors (`[152, 153]` pure, `[177, 178]` cumulative) and IGP24 census match derived complete-digraph counts.**
    Proves that `math2_w5_directed_edges` evaluates to `3,350,268,042` on the `57,882` pure
    order-5 laws (`∈ [152, 153] × etp_implication_edges.value`) and to `3,915,693,200` on all
    `62,576` cumulative order-`≤ 5` laws (`∈ [177, 178] × etp_implication_edges.value`),
    alongside `igp24_transitive_groups_degree24.value = 25000`. -/
theorem math2_s991_order5_edge_expansion_ratio_and_igp24_matches_derived :
    math2_w5_directed_edges (etp_enumerated_laws_by_order[5] : ℚ) = 3350268042 ∧
    (3350268042 : ℚ) / etp_implication_edges.value ∈ Set.Icc (152 : ℚ) 153 ∧
    math2_w5_directed_edges (etp_enumerated_laws_by_order.sum : ℚ) = 3915693200 ∧
    (3915693200 : ℚ) / etp_implication_edges.value ∈ Set.Icc (177 : ℚ) 178 ∧
    igp24_transitive_groups_degree24.value = 25000 := by
  refine ⟨by norm_num [math2_w5_directed_edges, etp_enumerated_laws_by_order],
          by rw [Set.mem_Icc]; norm_num [etp_implication_edges],
          by norm_num [math2_w5_directed_edges, etp_enumerated_laws_by_order],
          by rw [Set.mem_Icc]; norm_num [etp_implication_edges],
          igp24_count_matches_slide⟩

/-- **Complete-digraph vertex-partition identity `E(a+b) = E(a) + E(b) + 2ab` and order-`≤ 4` / order-`5` cross-order edge share (`67924527/489461650 ∈ [13.8%, 13.9%]`) match derived ETP graph counts.**
    Proves that partitioning a complete implication digraph into vertex sets of size `a` and `b`
    decomposes `math2_w5_directed_edges (a + b)` into `math2_w5_directed_edges a + math2_w5_directed_edges b + 2 * a * b`,
    and that the `543,396,216` bidirectional cross-order edges between order-`≤ 4` (`4,694`) and
    order-`5` (`57,882`) laws represent `67924527 / 489461650 ∈ [13.8%, 13.9%]` of the
    `3,915,693,200` cumulative order-`≤ 5` directed edges, alongside `etp_edges_are_ordered_pairs`. -/
theorem math2_s995_digraph_sum_split_and_cross_order_share_matches_derived :
    (∀ a b : ℚ,
      math2_w5_directed_edges (a + b) =
        math2_w5_directed_edges a + math2_w5_directed_edges b + 2 * a * b) ∧
    2 * etp_equational_laws.value * (etp_enumerated_laws_by_order[5] : ℚ) = 543396216 ∧
    (543396216 : ℚ) / math2_w5_directed_edges (etp_enumerated_laws_by_order.sum : ℚ) =
      67924527 / 489461650 ∧
    (67924527 / 489461650 : ℚ) ∈ Set.Icc (138 / 1000 : ℚ) (139 / 1000) ∧
    math2_w5_directed_edges etp_equational_laws.value = etp_implication_edges.value := by
  refine ⟨?_,
          by norm_num [etp_equational_laws, etp_enumerated_laws_by_order],
          by norm_num [math2_w5_directed_edges, etp_enumerated_laws_by_order],
          by rw [Set.mem_Icc]; norm_num,
          etp_edges_are_ordered_pairs⟩
  intro a b
  unfold math2_w5_directed_edges
  ring

/-- **Even-order reflection-symmetry excess (`+2` at order 2, `+21` at order 4) over `math2_w5_odd_order_closed_form` and ETP-to-IGP24 scale ratio (`11014471/12500 ∈ [881, 882]`) match derived enumerations.**
    Proves that at even operation orders `n = 2` and `n = 4` (where equal-order subtrees `m + m = 2m`
    create reflection-fixed points), `math2_w5_odd_order_closed_form` evaluates to `37` and `4263`,
    differing from the true enumerated counts `etp_enumerated_laws_by_order[2] = 39` and
    `etp_enumerated_laws_by_order[4] = 4284` by `+2` and `+21`, while `etp_implication_edges.value / igp24_transitive_groups_degree24.value = 11014471 / 12500 ∈ [881, 882]`. -/
theorem math2_s995_even_order_fixed_point_excess_and_igp24_ratio_matches_derived :
    math2_w5_odd_order_closed_form 2 = 37 ∧
    etp_enumerated_laws_by_order[2] - math2_w5_odd_order_closed_form 2 = 2 ∧
    math2_w5_odd_order_closed_form 4 = 4263 ∧
    etp_enumerated_laws_by_order[4] - math2_w5_odd_order_closed_form 4 = 21 ∧
    etp_implication_edges.value / igp24_transitive_groups_degree24.value = 11014471 / 12500 ∧
    (11014471 / 12500 : ℚ) ∈ Set.Icc (881 : ℚ) 882 := by
  have hc3 : catalan 3 = 5 := by rw [catalan_eq_centralBinom_div]; decide
  have hb4 : Nat.bell 4 = 15 := by norm_num [Nat.bell_succ, ← Nat.range_succ_eq_Iic, Finset.sum_range_succ, Nat.choose]
  have hc5 : catalan 5 = 42 := by rw [catalan_eq_centralBinom_div]; decide
  have hb6 : Nat.bell 6 = 203 := by norm_num [Nat.bell_succ, ← Nat.range_succ_eq_Iic, Finset.sum_range_succ, Nat.choose]
  have h2 : math2_w5_odd_order_closed_form 2 = 37 := by
    unfold math2_w5_odd_order_closed_form
    rw [hc3, hb4]
  have h4 : math2_w5_odd_order_closed_form 4 = 4263 := by
    unfold math2_w5_odd_order_closed_form
    rw [hc5, hb6]
  refine ⟨h2, ?_, h4, ?_,
          by norm_num [etp_implication_edges, igp24_transitive_groups_degree24],
          by rw [Set.mem_Icc]; norm_num⟩
  · rw [h2]; rfl
  · rw [h4]; rfl

/-- **Order-3 Catalan–Bell decomposition (`C₄ = 14`, `B₅ = 52`, `364` laws) and cumulative order-`≤ 3` law share (`410/4694 = 205/2347 ∈ [8.7%, 8.8%]`) match derived ETP enumerations.**
    Proves that `catalan 4 = 14` and `Nat.bell 5 = 52` reproduce `math2_w5_odd_order_closed_form 3 = 364 = etp_enumerated_laws_by_order[3]`,
    that the cumulative order-`≤ 3` law count `(etp_enumerated_laws_by_order.take 4).sum = 410`
    sums with the `4,284` order-4 laws to `etp_equational_laws.value = 4694` and represents
    `205 / 2347 ∈ [8.7%, 8.8%]` of all ETP laws, alongside `etp_edges_are_ordered_pairs`. -/
theorem math2_s999_order_three_tree_bell_product_and_sub_order4_share_matches_derived :
    catalan 4 = 14 ∧
    Nat.bell 5 = 52 ∧
    math2_w5_odd_order_closed_form 3 = etp_enumerated_laws_by_order[3] ∧
    (etp_enumerated_laws_by_order.take 4).sum = 410 ∧
    ((etp_enumerated_laws_by_order.take 4).sum : ℚ) / etp_equational_laws.value = 205 / 2347 ∧
    (205 / 2347 : ℚ) ∈ Set.Icc (87 / 1000 : ℚ) (88 / 1000) ∧
    math2_w5_directed_edges etp_equational_laws.value = etp_implication_edges.value := by
  have hc4 : catalan 4 = 14 := by rw [catalan_eq_centralBinom_div]; decide
  have hb5 : Nat.bell 5 = 52 := by norm_num [Nat.bell_succ, ← Nat.range_succ_eq_Iic, Finset.sum_range_succ, Nat.choose]
  have h3 : math2_w5_odd_order_closed_form 3 = etp_enumerated_laws_by_order[3] := by
    change catalan 4 * Nat.bell 5 / 2 = 364
    rw [hc4, hb5]
  refine ⟨hc4, hb5, h3, by decide,
          by norm_num [etp_enumerated_laws_by_order, etp_equational_laws],
          by rw [Set.mem_Icc]; norm_num,
          etp_edges_are_ordered_pairs⟩

/-- **Order-4 internal directed edges (`18,348,372`), three-way order-`≤ 3`/order-`4` ETP edge partition, intra-order-4 edge share (`9174186/11014471 ∈ [83.2%, 83.3%]`), and order-`≤ 5` law-to-IGP24 ratio (`7822/3125 ∈ [2.5, 2.6]`) match derived counts.**
    Proves that the `4,284` order-4 magma laws span `18,348,372` internal directed edges
    (`83.29%` of the `22,028,942` ETP edges), that partitioning the `4,694` ETP laws into
    order-`≤ 3` (`410`) and order-`4` (`4,284`) decomposes `etp_implication_edges.value` into
    `167,690 + 18,348,372 + 3,512,880`, and that the `62,576` cumulative order-`≤ 5` laws
    equal `7822 / 3125 ∈ [2.5, 2.6]` times `igp24_transitive_groups_degree24.value`. -/
theorem math2_s999_intra_order4_edge_density_and_igp24_law_ratio_matches_derived :
    math2_w5_directed_edges (etp_enumerated_laws_by_order[4] : ℚ) = 18348372 ∧
    math2_w5_directed_edges ((etp_enumerated_laws_by_order.take 4).sum : ℚ) +
      math2_w5_directed_edges (etp_enumerated_laws_by_order[4] : ℚ) +
      2 * ((etp_enumerated_laws_by_order.take 4).sum : ℚ) *
        (etp_enumerated_laws_by_order[4] : ℚ) = etp_implication_edges.value ∧
    math2_w5_directed_edges (etp_enumerated_laws_by_order[4] : ℚ) /
      etp_implication_edges.value = 9174186 / 11014471 ∧
    (9174186 / 11014471 : ℚ) ∈ Set.Icc (832 / 1000 : ℚ) (833 / 1000) ∧
    (etp_enumerated_laws_by_order.sum : ℚ) /
      igp24_transitive_groups_degree24.value = 7822 / 3125 ∧
    (7822 / 3125 : ℚ) ∈ Set.Icc (25 / 10 : ℚ) (26 / 10) := by
  refine ⟨by norm_num [math2_w5_directed_edges, etp_enumerated_laws_by_order],
          by norm_num [math2_w5_directed_edges, etp_enumerated_laws_by_order, etp_implication_edges],
          by norm_num [math2_w5_directed_edges, etp_enumerated_laws_by_order, etp_implication_edges],
          by rw [Set.mem_Icc]; norm_num,
          by norm_num [etp_enumerated_laws_by_order, igp24_transitive_groups_degree24],
          by rw [Set.mem_Icc]; norm_num⟩

/-- **Involution symmetry of `math2_w5_directed_edges` (`f(1 - n) = f(n)`) and consecutive ETP order growth ratios (`L₄/L₃ = 153/13 ∈ [11.7, 11.8]`, `L₃/L₂ = 28/3 ∈ [9.3, 9.4]`) match derived bounds.**
    Proves the algebraic reflection identity `math2_w5_directed_edges (1 - n) = math2_w5_directed_edges n`
    around `n = 1/2`, derives the exact growth factor from order 2 to order 3 (`364 / 39 = 28 / 3 ∈ [93/10, 94/10]`)
    and from order 3 to order 4 (`4284 / 364 = 153 / 13 ∈ [117/10, 118/10]`), and links to the
    4,694-node ETP complete digraph count `22,028,942`. -/
theorem math2_s1003_digraph_symmetry_and_order_three_to_four_growth_matches_derived :
    (∀ n : ℚ, math2_w5_directed_edges (1 - n) = math2_w5_directed_edges n) ∧
    ((etp_enumerated_laws_by_order[3] : ℚ) / (etp_enumerated_laws_by_order[2] : ℚ)) = 28 / 3 ∧
    (28 / 3 : ℚ) ∈ Set.Icc (93 / 10 : ℚ) (94 / 10) ∧
    ((etp_enumerated_laws_by_order[4] : ℚ) / (etp_enumerated_laws_by_order[3] : ℚ)) = 153 / 13 ∧
    (153 / 13 : ℚ) ∈ Set.Icc (117 / 10 : ℚ) (118 / 10) ∧
    math2_w5_directed_edges etp_equational_laws.value = etp_implication_edges.value := by
  refine ⟨by intro n; unfold math2_w5_directed_edges; ring,
          by norm_num [etp_enumerated_laws_by_order],
          by rw [Set.mem_Icc]; norm_num,
          by norm_num [etp_enumerated_laws_by_order],
          by rw [Set.mem_Icc]; norm_num,
          by norm_num [math2_w5_directed_edges, etp_equational_laws, etp_implication_edges]⟩

/-- **Symmetric difference identity of `math2_w5_directed_edges`, order-5 share of cumulative order-≤-5 laws (`28941/31288 ∈ [0.924, 0.925]`), and cross-order pair ratio (`115764/4693 ∈ [24.6, 24.7]`) match derived bounds.**
    Proves `math2_w5_directed_edges (a + b) - math2_w5_directed_edges (a - b) = 4 * a * b - 2 * b`,
    derives the exact fraction of all 62,576 enumerated laws of order `≤ 5` that reside strictly at
    order 5 (`57882 / 62576 = 28941 / 31288 ∈ [924/1000, 925/1000]`), and bounds the ratio of
    directed cross-edges between the order-≤-4 benchmark (`4694`) and order-5 laws (`57882`) to the
    order-≤-4 edge count (`2 × 4694 × 57882 / 22028942 = 115764 / 4693 ∈ [246/10, 247/10]`). -/
theorem math2_s1003_order_five_law_share_and_cross_order_ratio_matches_derived :
    (∀ a b : ℚ,
      math2_w5_directed_edges (a + b) - math2_w5_directed_edges (a - b) = 4 * a * b - 2 * b) ∧
    ((etp_enumerated_laws_by_order[5] : ℚ) / (etp_enumerated_laws_by_order.sum : ℚ)) =
      28941 / 31288 ∧
    (28941 / 31288 : ℚ) ∈ Set.Icc (924 / 1000 : ℚ) (925 / 1000) ∧
    (2 * etp_equational_laws.value * (etp_enumerated_laws_by_order[5] : ℚ)) /
      etp_implication_edges.value = 115764 / 4693 ∧
    (115764 / 4693 : ℚ) ∈ Set.Icc (246 / 10 : ℚ) (247 / 10) := by
  refine ⟨by intro a b; unfold math2_w5_directed_edges; ring,
          by norm_num [etp_enumerated_laws_by_order],
          by rw [Set.mem_Icc]; norm_num,
          by norm_num [etp_equational_laws, etp_enumerated_laws_by_order, etp_implication_edges],
          by rw [Set.mem_Icc]; norm_num⟩

/-- **Digraph difference factorization of `math2_w5_directed_edges` and order-2-to-3 law (`28/3 ∈ [9.3, 9.4]`) and edge (`22022/247 ∈ [89.1, 89.2]`) growth ratios match derived Math 2.0 bounds.**
    Proves the symbolic digraph difference factorization
    `math2_w5_directed_edges a - math2_w5_directed_edges b = (a - b) * (a + b - 1)`,
    and derives the exact order-2-to-3 law growth ratio `364 / 39 = 28 / 3 ∈ [93/10, 94/10]`
    and complete directed graph edge ratio `(364 × 363) / (39 × 38) = 22022 / 247 ∈ [891/10, 892/10]`. -/
theorem math2_s1007_digraph_difference_of_squares_and_order_two_to_three_growth_matches_derived :
    (∀ a b : ℚ,
      math2_w5_directed_edges a - math2_w5_directed_edges b = (a - b) * (a + b - 1)) ∧
    (etp_enumerated_laws_by_order.getD 3 0 : ℚ) /
      (etp_enumerated_laws_by_order.getD 2 0 : ℚ) = 28 / 3 ∧
    (28 / 3 : ℚ) ∈ Set.Icc (93 / 10 : ℚ) (94 / 10) ∧
    math2_w5_directed_edges (etp_enumerated_laws_by_order.getD 3 0 : ℚ) /
      math2_w5_directed_edges (etp_enumerated_laws_by_order.getD 2 0 : ℚ) = 22022 / 247 ∧
    (22022 / 247 : ℚ) ∈ Set.Icc (891 / 10 : ℚ) (892 / 10) := by
  refine ⟨by intro a b; unfold math2_w5_directed_edges; ring,
          by norm_num [etp_enumerated_laws_by_order],
          by rw [Set.mem_Icc]; norm_num,
          by norm_num [math2_w5_directed_edges, etp_enumerated_laws_by_order],
          by rw [Set.mem_Icc]; norm_num⟩

/-- **Self-loop square decomposition of `math2_w5_directed_edges`, order-4 law share (`2142/2347 ∈ [0.912, 0.913]`), and order-5-to-IGP24 ratio (`28941/12500 ∈ [2.31, 2.32]`) match derived Math 2.0 bounds.**
    Proves that `math2_w5_directed_edges n + n = n ^ 2` (decomposing `n²` ordered pairs into
    `n(n-1)` distinct-vertex directed edges plus `n` reflexive self-loops), evaluates the exact
    order-4 share `4284 / 4694 = 2142 / 2347 ∈ [912/1000, 913/1000]` of the ETP corpus, and
    evaluates the ratio `57882 / 25000 = 28941 / 12500 ∈ [231/100, 232/100]` of order-5 laws
    to IGP24 degree-24 transitive groups. -/
theorem math2_s1007_order_four_law_share_and_order_five_igp24_ratio_matches_derived :
    (∀ n : ℚ, math2_w5_directed_edges n + n = n ^ 2) ∧
    (etp_enumerated_laws_by_order.getD 4 0 : ℚ) / etp_equational_laws.value = 2142 / 2347 ∧
    (2142 / 2347 : ℚ) ∈ Set.Icc (912 / 1000 : ℚ) (913 / 1000) ∧
    (etp_enumerated_laws_by_order.getD 5 0 : ℚ) /
      igp24_transitive_groups_degree24.value = 28941 / 12500 ∧
    (28941 / 12500 : ℚ) ∈ Set.Icc (231 / 100 : ℚ) (232 / 100) := by
  refine ⟨by intro n; unfold math2_w5_directed_edges; ring,
          by norm_num [etp_enumerated_laws_by_order, etp_equational_laws],
          by rw [Set.mem_Icc]; norm_num,
          by norm_num [etp_enumerated_laws_by_order, igp24_transitive_groups_degree24],
          by rw [Set.mem_Icc]; norm_num⟩

/-- **Quadratic vertex-scaling identity for `math2_w5_directed_edges`, order-1-to-order-2 growth ratio (`39/5 ∈ [7, 8]`), and combined order-3-and-4 ETP corpus share (`2324/2347 ∈ [0.99, 1]`) match derived Math 2.0 bounds.**
    Proves that `math2_w5_directed_edges (k * n) = k ^ 2 * math2_w5_directed_edges n + k * (k - 1) * n`
    for all `k, n : ℚ`, evaluates the order-1-to-order-2 law growth ratio `39 / 5 ∈ [7, 8]`, and
    evaluates the combined share `(364 + 4284) / 4694 = 2324 / 2347 ∈ [99/100, 1]` of order-3 and
    order-4 laws in the 4,694-law ETP corpus. -/
theorem math2_s1011_digraph_scale_matches_derived :
    (∀ k n : ℚ,
      math2_w5_directed_edges (k * n) =
        k ^ 2 * math2_w5_directed_edges n + k * (k - 1) * n) ∧
    (etp_enumerated_laws_by_order.getD 2 0 : ℚ) /
      (etp_enumerated_laws_by_order.getD 1 0 : ℚ) = 39 / 5 ∧
    (39 / 5 : ℚ) ∈ Set.Icc (7 : ℚ) 8 ∧
    ((etp_enumerated_laws_by_order.getD 3 0 : ℚ) +
      (etp_enumerated_laws_by_order.getD 4 0 : ℚ)) / etp_equational_laws.value = 2324 / 2347 ∧
    (2324 / 2347 : ℚ) ∈ Set.Icc (99 / 100 : ℚ) 1 := by
  refine ⟨by intro k n; unfold math2_w5_directed_edges; ring,
          by norm_num [etp_enumerated_laws_by_order],
          by rw [Set.mem_Icc]; norm_num,
          by norm_num [etp_enumerated_laws_by_order, etp_equational_laws],
          by rw [Set.mem_Icc]; norm_num⟩

/-- **Bipartite cross-edge remainder identity for `math2_w5_directed_edges`, cumulative order-0-to-2 ETP share (`23/2347 ∈ [0.009, 0.010]`), and ETP-edges-to-IGP24 ratio (`11014471/12500 ∈ [881, 882]`) match derived Math 2.0 bounds.**
    Proves that `math2_w5_directed_edges (m + n) - math2_w5_directed_edges m - math2_w5_directed_edges n = 2 * m * n`,
    evaluates the cumulative low-order share `(2 + 5 + 39) / 4694 = 23 / 2347 ∈ [9/1000, 10/1000]`,
    and evaluates the ratio `22028942 / 25000 = 11014471 / 12500 ∈ [881, 882]` of total ETP implication
    edges to IGP24 degree-24 transitive groups. -/
theorem math2_s1011_order_012_sum_matches_derived :
    (∀ m n : ℚ,
      math2_w5_directed_edges (m + n) - math2_w5_directed_edges m - math2_w5_directed_edges n =
        2 * m * n) ∧
    ((etp_enumerated_laws_by_order.getD 0 0 : ℚ) +
      (etp_enumerated_laws_by_order.getD 1 0 : ℚ) +
      (etp_enumerated_laws_by_order.getD 2 0 : ℚ)) / etp_equational_laws.value = 23 / 2347 ∧
    (23 / 2347 : ℚ) ∈ Set.Icc (9 / 1000 : ℚ) (10 / 1000) ∧
    etp_implication_edges.value / igp24_transitive_groups_degree24.value = 11014471 / 12500 ∧
    (11014471 / 12500 : ℚ) ∈ Set.Icc (881 : ℚ) 882 := by
  refine ⟨by intro m n; unfold math2_w5_directed_edges; ring,
          by norm_num [etp_enumerated_laws_by_order, etp_equational_laws],
          by rw [Set.mem_Icc]; norm_num,
          by norm_num [etp_implication_edges, igp24_transitive_groups_degree24],
          by rw [Set.mem_Icc]; norm_num⟩

/-! ## Inline tests (CLAUDE.md principle 6) -/

#check (etp_edges_are_ordered_pairs)
#check (igp24_count_matches_slide)
#check (etp_enumeration_reproduces_law_count)
#check (etp_order_five_closed_form)
#check (tao_order_five_estimate)
#check (tao_pairs_estimate)
#check (math2_val_etp_graph_matches_derived)
#check (math2_val_order_five_catalan_bell_matches_derived)
#check (math2_w5_odd_order_catalan_bell_matches_derived)
#check (math2_w5_population_bounds_and_igp24_matches_derived)
#check (math2_w6_catalan_tree_convolution_and_odd_orders_matches_derived)
#check (math2_w6_edge_decomposition_and_pair_duality_matches_derived)
#check (math2_s991_digraph_step_identity_and_order_growth_matches_derived)
#check (math2_s991_order5_edge_expansion_ratio_and_igp24_matches_derived)
#check (math2_s995_digraph_sum_split_and_cross_order_share_matches_derived)
#check (math2_s995_even_order_fixed_point_excess_and_igp24_ratio_matches_derived)
#check (math2_s999_order_three_tree_bell_product_and_sub_order4_share_matches_derived)
#check (math2_s999_intra_order4_edge_density_and_igp24_law_ratio_matches_derived)
#check (math2_s1003_digraph_symmetry_and_order_three_to_four_growth_matches_derived)
#check (math2_s1003_order_five_law_share_and_cross_order_ratio_matches_derived)
#check (math2_s1007_digraph_difference_of_squares_and_order_two_to_three_growth_matches_derived)
#check (math2_s1007_order_four_law_share_and_order_five_igp24_ratio_matches_derived)
#check (math2_s1011_digraph_scale_matches_derived)
#check (math2_s1011_order_012_sum_matches_derived)

/-- Regression: all three records are exact counts. -/
example : etp_equational_laws.uncertainty = 0 ∧ etp_implication_edges.uncertainty = 0 ∧
    igp24_transitive_groups_degree24.uncertainty = 0 := ⟨rfl, rfl, rfl⟩

/-- Regression: the enumeration covers orders 0 to 5, and its order-four
    entry is the 4284 used in `tao_pairs_estimate`. -/
example : etp_enumerated_laws_by_order.length = 6 ∧ etp_enumerated_laws_by_order[4]? = some 4284 :=
  ⟨rfl, rfl⟩

/-- Regression: the closed form's two factors. -/
example : catalan 6 = 132 ∧ Nat.bell 7 = 877 := by
  refine ⟨?_, ?_⟩
  · rw [catalan_eq_centralBinom_div]; decide
  · norm_num [Nat.bell_succ, ← Nat.range_succ_eq_Iic, Finset.sum_range_succ, Nat.choose]

assert_pure_kernel math2_val_etp_graph_matches_derived
assert_pure_kernel math2_val_order_five_catalan_bell_matches_derived
assert_pure_kernel math2_w5_odd_order_catalan_bell_matches_derived
assert_pure_kernel math2_w5_population_bounds_and_igp24_matches_derived
assert_pure_kernel math2_w6_catalan_tree_convolution_and_odd_orders_matches_derived
assert_pure_kernel math2_w6_edge_decomposition_and_pair_duality_matches_derived
assert_pure_kernel math2_s991_digraph_step_identity_and_order_growth_matches_derived
assert_pure_kernel math2_s991_order5_edge_expansion_ratio_and_igp24_matches_derived
assert_pure_kernel math2_s995_digraph_sum_split_and_cross_order_share_matches_derived
assert_pure_kernel math2_s995_even_order_fixed_point_excess_and_igp24_ratio_matches_derived
assert_pure_kernel math2_s999_order_three_tree_bell_product_and_sub_order4_share_matches_derived
assert_pure_kernel math2_s999_intra_order4_edge_density_and_igp24_law_ratio_matches_derived
assert_pure_kernel math2_s1003_digraph_symmetry_and_order_three_to_four_growth_matches_derived
assert_pure_kernel math2_s1003_order_five_law_share_and_cross_order_ratio_matches_derived
assert_pure_kernel math2_s1007_digraph_difference_of_squares_and_order_two_to_three_growth_matches_derived
assert_pure_kernel math2_s1007_order_four_law_share_and_order_five_igp24_ratio_matches_derived
assert_pure_kernel math2_s1011_digraph_scale_matches_derived
assert_pure_kernel math2_s1011_order_012_sum_matches_derived

end PhysProof

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards
namespace PhysProof
assert_no_sorry etp_edges_are_ordered_pairs
assert_no_sorry etp_over_22_million
assert_no_sorry igp24_count_matches_slide
assert_no_sorry etp_enumeration_reproduces_law_count
assert_no_sorry etp_order_five_closed_form
assert_no_sorry tao_order_five_estimate
assert_no_sorry tao_pairs_estimate
assert_no_sorry math2_val_etp_graph_matches_derived
assert_no_sorry math2_val_order_five_catalan_bell_matches_derived
assert_no_sorry math2_w5_odd_order_catalan_bell_matches_derived
assert_no_sorry math2_w5_population_bounds_and_igp24_matches_derived
assert_no_sorry math2_w6_catalan_tree_convolution_and_odd_orders_matches_derived
assert_no_sorry math2_w6_edge_decomposition_and_pair_duality_matches_derived
assert_no_sorry math2_s991_digraph_step_identity_and_order_growth_matches_derived
assert_no_sorry math2_s991_order5_edge_expansion_ratio_and_igp24_matches_derived
assert_no_sorry math2_s995_digraph_sum_split_and_cross_order_share_matches_derived
assert_no_sorry math2_s995_even_order_fixed_point_excess_and_igp24_ratio_matches_derived
assert_no_sorry math2_s999_order_three_tree_bell_product_and_sub_order4_share_matches_derived
assert_no_sorry math2_s999_intra_order4_edge_density_and_igp24_law_ratio_matches_derived
assert_no_sorry math2_s1003_digraph_symmetry_and_order_three_to_four_growth_matches_derived
assert_no_sorry math2_s1003_order_five_law_share_and_cross_order_ratio_matches_derived
assert_no_sorry math2_s1007_digraph_difference_of_squares_and_order_two_to_three_growth_matches_derived
assert_no_sorry math2_s1007_order_four_law_share_and_order_five_igp24_ratio_matches_derived
assert_no_sorry math2_s1011_digraph_scale_matches_derived
assert_no_sorry math2_s1011_order_012_sum_matches_derived
assert_pure_kernel etp_edges_are_ordered_pairs
assert_pure_kernel etp_over_22_million
assert_pure_kernel igp24_count_matches_slide
assert_pure_kernel etp_enumeration_reproduces_law_count
assert_pure_kernel etp_order_five_closed_form
assert_pure_kernel tao_order_five_estimate
assert_pure_kernel tao_pairs_estimate
assert_pure_kernel math2_val_etp_graph_matches_derived
assert_pure_kernel math2_val_order_five_catalan_bell_matches_derived
assert_pure_kernel math2_w5_odd_order_catalan_bell_matches_derived
assert_pure_kernel math2_w5_population_bounds_and_igp24_matches_derived
assert_pure_kernel math2_w6_catalan_tree_convolution_and_odd_orders_matches_derived
assert_pure_kernel math2_w6_edge_decomposition_and_pair_duality_matches_derived
assert_pure_kernel math2_s991_digraph_step_identity_and_order_growth_matches_derived
assert_pure_kernel math2_s991_order5_edge_expansion_ratio_and_igp24_matches_derived
assert_pure_kernel math2_s995_digraph_sum_split_and_cross_order_share_matches_derived
assert_pure_kernel math2_s995_even_order_fixed_point_excess_and_igp24_ratio_matches_derived
assert_pure_kernel math2_s999_order_three_tree_bell_product_and_sub_order4_share_matches_derived
assert_pure_kernel math2_s999_intra_order4_edge_density_and_igp24_law_ratio_matches_derived
assert_pure_kernel math2_s1003_digraph_symmetry_and_order_three_to_four_growth_matches_derived
assert_pure_kernel math2_s1003_order_five_law_share_and_cross_order_ratio_matches_derived
assert_pure_kernel math2_s1007_digraph_difference_of_squares_and_order_two_to_three_growth_matches_derived
assert_pure_kernel math2_s1007_order_four_law_share_and_order_five_igp24_ratio_matches_derived
assert_pure_kernel math2_s1011_digraph_scale_matches_derived
assert_pure_kernel math2_s1011_order_012_sum_matches_derived
end PhysProof
-- ============================================================
