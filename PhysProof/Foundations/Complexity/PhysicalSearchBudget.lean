/- @dashboard
id: physical_search_budget
label: Physical Search Budget (2^n against the universe)
phase: 10
difficulty: easy
blocks:
blockedBy: ultimate_laptop
witness_level: intended
domain: information_theory
desc: Brute-force search priced against two published physical operation budgets, as rational arithmetic. (i) universeOps_lloyd2002 = 10^120, Lloyd's 2002 bound on the elementary operations the observable universe can have performed since the big bang; (ii) universeAge_s = 4.351 × 10^17 s, the Planck 2018 age 13.787 Gyr in Julian years; (iii) laptopLifetimeOps = liter_laptop.ops_per_second_ceiling × universeAge_s = 236076558 × 10^60 ≈ 2.36 × 10^68, a 1 kg ultimate laptop at the Margolus–Levitin ceiling run for the age of the universe (laptopLifetimeOps_eq); (iv) the crossovers 2^398 < 10^120 < 2^399 (two_pow_crossover_universe) and 2^227 < laptopLifetimeOps < 2^228 (two_pow_crossover_laptop); (v) the monotone forms — for every n ≥ 399, 10^120 < 2^n (brute_force_exceeds_universe), and for every n ≥ 228, laptopLifetimeOps < 2^n (brute_force_exceeds_laptop_lifetime); (vi) the Grover-speed form — for every n ≥ 798, 10^120 < 2^(n/2) (sqrt_search_exceeds_universe), with BBBV optimality cited, not formalized. Arithmetic about published budgets, not theorems of physics; nothing about P versus NP. Zero sorrys, zero axioms.
relevance: Aaronson's "NP-complete problems and physical reality" (SIGACT News 36(1), 30, 2005) proposes, in the spirit of the extended Church–Turing thesis, that no physical process solves NP-hard problems in polynomial resources. If exhaustion is the only method, the budget arithmetic here says exactly how small an instance must be to fit inside physics: n ≤ 398 bits for the whole universe's operation count (Lloyd 2002), n ≤ 227 for a 1 kg laptop at the Margolus–Levitin ceiling run for the age of the universe (Lloyd 2000), n ≤ 797 for a Grover-speed √(2^n) search (Grover 1996, BBBV 1997). Session 902's VerificationAsymmetry proved the check/search asymmetry in its absolute, undecidable form; this module prices its polynomial-budget form — the physical edge of the P versus NP question — without touching P versus NP itself, which a polynomial algorithm would sidestep entirely.
diffRationale: Easy. Three rational literals and six short proofs: norm_num closes both crossovers once exponentiation.threshold is raised from its default 256 to 1000 (a guard on numeral evaluation that would otherwise refuse to compute 2^398 — nothing is assumed), pow_le_pow_right₀ turns each crossover into its monotone form, and omega handles the n/2 bookkeeping of the Grover-speed form. Zero sorrys, zero axioms; #print axioms on every theorem is the standard three.
ref: Lloyd, Nature 406, 1047 (2000); Lloyd, PRL 88, 237901 (2002); Margolus & Levitin, Physica D 120, 188 (1998); Planck 2018 results VI, A&A 641, A6 (2020); Aaronson, SIGACT News 36(1), 30 (2005); Bennett, Bernstein, Brassard & Vazirani, SIAM J. Comput. 26, 1510 (1997); Grover, STOC 1996
url: https://physproof.thisness.us/p-vs-np
links:
  - The Polynomial Haystack, Compiled (paper) | https://physproof.thisness.us/p-vs-np | paper
  - Lloyd 2000, Ultimate physical limits to computation | https://doi.org/10.1038/35023282 | paper
  - Lloyd 2002, Computational capacity of the universe | https://doi.org/10.1103/PhysRevLett.88.237901 | paper
  - Aaronson 2005, NP-complete problems and physical reality | https://doi.org/10.1145/1052796.1052804 | paper
  - Bennett, Bernstein, Brassard & Vazirani 1997, Strengths and weaknesses of quantum computing | https://doi.org/10.1137/S0097539796300933 | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-09-11
-/

/- NARRATIVE
Session 902's VerificationAsymmetry.lean proved the needle-and-haystack asymmetry
in its absolute form: checking a certificate is computable, deciding whether one
exists is not, and both are statements about one predicate. P versus NP is the same
asymmetry under a polynomial budget — the question Gödel put to von Neumann in
March 1956, whether finding a proof can be made to cost only polynomially more than
checking it. This module does not touch that question. It asks the physical one
underneath it: if the search is brute force, how large a haystack fits inside the
universe at all?

THE BUDGETS (`universeOps_lloyd2002`, `universeAge_s`, `laptopLifetimeOps`). Lloyd
(PRL 88, 237901, 2002) bounds the number of elementary operations the observable
universe can have performed since the big bang at about 10^120, on about 10^90 bits
— an order-of-magnitude figure, entered here as the exact rational 10^120. The
second budget is a single kilogram. Lloyd's 2000 ultimate laptop (Nature 406, 1047)
runs at the Margolus–Levitin ceiling 2mc²/(πℏ) ≈ 5.4258 × 10^50 operations per
second — the in-house constant `liter_laptop.ops_per_second_ceiling`, pinned by
`liter_laptop_lloyd_ceiling` in UltimateLaptop.lean — and here it runs for the age
of the universe: 13.787 Gyr (Planck 2018 results VI) × 3.15576 × 10^7 s per Julian
year = 4.351 × 10^17 s, so `laptopLifetimeOps = 236076558 × 10^60 ≈ 2.36 × 10^68`
(`laptopLifetimeOps_eq`). Both budgets are published literature constants, so both
are documented ℚ definitions carrying their citations, not `Measurement` records:
Lloyd 2002 prints an order of magnitude with no error bar, and a `Measurement` would
have to invent one (the s763 rule for literature constants). Nothing here is a
benchmark against an error bar.

THE CROSSOVERS (`two_pow_crossover_universe`, `two_pow_crossover_laptop`). A haystack
of n bits has 2^n straws, and brute force looks at every one. 2^398 < 10^120 < 2^399,
so the universe's whole operation count runs out at 399 bits; 2^227 < laptopLifetimeOps
< 2^228, so a lifetime of the laptop runs out at 228. Both close by norm_num. The
first needs Lean's `exponentiation.threshold` raised from its default 256 to 1000:
the default stops the evaluator at 2^398, and raising it lifts a guard on numeral
evaluation while assuming nothing.

THE MONOTONE FORMS (`brute_force_exceeds_universe`, `brute_force_exceeds_laptop_lifetime`).
For every n ≥ 399, 10^120 < 2^n; for every n ≥ 228, laptopLifetimeOps < 2^n — each
crossover composed with `pow_le_pow_right₀`. These are the statements the companion
paper uses: a brute-force search over 399 or more bits is not merely slow, it exceeds
what the universe can have done; over 228 or more, it exceeds what one kilogram can do
in the lifetime of the universe.

THE QUANTUM FORM (`sqrt_search_exceeds_universe`). Grover's algorithm (STOC 1996)
searches 2^n candidates in about 2^(n/2) queries, and Bennett, Bernstein, Brassard
and Vazirani (SIAM J. Comput. 26, 1510, 1997) proved that the square root is the best
any quantum black-box search can do. So the quantum-speed haystack leaves the universe
at n ≥ 798 — `brute_force_exceeds_universe` applied at n/2, with `omega` doing the
bookkeeping; the floor in ℕ division only makes the count conservative. BBBV's
optimality is CITED here, not formalized: the theorem prices a 2^(n/2)-query search
and says nothing about whether anything beats it.

WHY IT MATTERS (Aaronson 2005). "NP-complete problems and physical reality" (SIGACT
News 36(1), 30) asks whether any physical process can solve NP-hard problems in
polynomial resources and proposes the negative answer as a principle in the spirit
of the extended Church–Turing thesis. The arithmetic here is the quantitative edge of
that principle for exhaustive search: if the only method is exhaustion, the instances
that fit inside physics are n ≤ 398 for the universe, n ≤ 227 for a lifetime laptop,
n ≤ 797 for Grover-speed search. PhysProof's own kernel-checked exhaustion sits far
inside those bounds on the same axis: docs/AXIOM-LEDGER.md §3 measures `decide`
giving out between 10^3 and 10^6 interpreter steps, and 2^20 ≈ 10^6, so the kernel's
haystacks are about twenty bits wide.

Honest scope. (1) These are arithmetic facts about published budgets, not theorems of
physics: 10^120 is Lloyd's order-of-magnitude estimate, the age of the universe is a
measured value rounded to four significant figures, and the crossover theorems are
insensitive to that rounding (2^227 ≈ 2.156 × 10^68 and 2^228 ≈ 4.312 × 10^68
bracket 2.361 × 10^68 with room on both sides; the ±0.020 Gyr error bar moves the
product by 0.15 %). (2) Nothing here bears on P versus NP. A polynomial-time
algorithm would sidestep the haystack entirely — that is the whole question — and
this module prices only exhaustion. (3) The model is brute force over 2^n candidates,
the worst case with no structure exploited, at one elementary operation per
candidate; real solvers exploit structure and real checks cost more than one
operation, and the bounds say nothing about either. (4) Landauer (1961) and Bennett
(1973) change the energy accounting of a search — reversible computation avoids the
kT ln 2 per erased bit — but not the operation count, which is what Lloyd's budgets
measure. (5) BBBV optimality is cited, not formalized.
-/

/- PLAIN
Picture a combination lock with n switches, each either up or down, and a thief who knows no trick except trying every setting. That thief needs 2^n tries: twenty switches is a million, forty is a trillion, and each extra switch doubles the job. This file asks the blunt physical question underneath — how many tries can there be at all? Two ceilings from the literature: the whole observable universe has had time for about 10^120 elementary operations since the big bang, and a single kilogram of matter computing as fast as physics allows, from the big bang until now, manages about 2.4 × 10^68. The theorems just do the multiplication and the comparison. A 399-switch lock defeats the universe, a 228-switch lock defeats the lifetime kilogram, and even a quantum thief who can, by Grover's trick, get away with the square root of the tries is defeated at 798 switches. What the file does not say is that there is no trick: a clever thief who reads the lock's structure instead of trying settings is exactly the P versus NP question, and this file prices only brute force.
confidence: 86
breaks: one try is counted as one elementary operation, whereas checking a candidate usually costs many (which would only strengthen the bound, but is not modelled); the 10^120 ceiling is Lloyd's order-of-magnitude estimate rather than a hard count; and the lock image suggests every setting is equally likely to be the answer, which brute force assumes but structured problems need not obey.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="10" y1="70" x2="74" y2="70" stroke="var(--text3)"/>
  <line x1="10" y1="70" x2="10" y2="8" stroke="var(--text3)"/>
  <line x1="10" y1="26" x2="74" y2="26" stroke="var(--red)" stroke-dasharray="3 3"/>
  <text x="44" y="23" font-size="7" fill="var(--red)" stroke="none">10^120</text>
  <polyline points="10,68 20,67 30,65 38,61 44,55 49,46 53,36 57,26 61,15 64,6" stroke="var(--amber)" stroke-width="2"/>
  <circle cx="57" cy="26" r="2.2" fill="var(--green)" stroke="var(--green)"/>
  <line x1="57" y1="28" x2="57" y2="70" stroke="var(--green)" stroke-dasharray="2 2"/>
  <text x="50" y="78" font-size="7" fill="var(--text3)" stroke="none">n=399</text>
  <text x="14" y="15" font-size="7" fill="var(--amber)" stroke="none">2^n</text>
  <text x="14" y="60" font-size="7" fill="var(--text3)" stroke="none">tries</text>
</svg>
-/

/- REFERENCES
PAPER: Lloyd, "Ultimate physical limits to computation", Nature 406, 1047–1054 (2000)
  url: https://arxiv.org/abs/quant-ph/9908043
  doi: 10.1038/35023282
  "The 1 kg / 1 L ultimate laptop at the Margolus–Levitin ceiling 2mc²/(πℏ) ≈ 5.4258 × 10^50 operations per second — the in-house `liter_laptop.ops_per_second_ceiling` that `laptopLifetimeOps` multiplies by the age of the universe."

PAPER: Lloyd, "Computational capacity of the universe", Phys. Rev. Lett. 88, 237901 (2002)
  url: https://arxiv.org/abs/quant-ph/0110141
  doi: 10.1103/PhysRevLett.88.237901
  "The observable universe can have performed about 10^120 elementary operations on about 10^90 bits since the big bang — the order-of-magnitude budget entered here as `universeOps_lloyd2002`."

PAPER: Margolus & Levitin, "The maximum speed of dynamical evolution", Physica D 120, 188–195 (1998)
  url: https://arxiv.org/abs/quant-ph/9710043
  doi: 10.1016/S0167-2789(98)00054-2
  "Orthogonalization time τ ≥ πℏ/(2⟨E⟩): the per-system operation-rate ceiling behind both of Lloyd's budgets."

PAPER: Planck Collaboration, "Planck 2018 results. VI. Cosmological parameters", Astron. Astrophys. 641, A6 (2020)
  url: https://doi.org/10.1051/0004-6361/201833910
  doi: 10.1051/0004-6361/201833910
  "Age of the universe 13.787 ± 0.020 Gyr (TT,TE,EE+lowE+lensing+BAO); times 3.15576 × 10^7 s per Julian year, rounded to four significant figures, it is `universeAge_s`."

PAPER: Aaronson, "NP-complete problems and physical reality", ACM SIGACT News 36(1), 30–52 (2005)
  url: https://arxiv.org/abs/quant-ph/0502072
  doi: 10.1145/1052796.1052804
  "Proposes that no physical process solves NP-hard problems in polynomial resources, surveying soap bubbles, protein folding, quantum computing, relativity and closed timelike curves; the budget theorems here are the quantitative edge of that principle for exhaustive search."

PAPER: Bennett, Bernstein, Brassard & Vazirani, "Strengths and weaknesses of quantum computing", SIAM J. Comput. 26, 1510–1523 (1997)
  url: https://doi.org/10.1137/S0097539796300933
  doi: 10.1137/S0097539796300933
  "Any quantum black-box search over N candidates needs Ω(√N) queries, so Grover's √N is optimal; cited to justify the 2^(n/2) cost in `sqrt_search_exceeds_universe`, not formalized."

PAPER: Grover, "A fast quantum mechanical algorithm for database search", Proc. 28th ACM STOC, 212–219 (1996)
  url: https://arxiv.org/abs/quant-ph/9605043
  doi: 10.1145/237814.237866
  "Unstructured search over N candidates in O(√N) queries — the 2^(n/2)-query search that `sqrt_search_exceeds_universe` prices."

PAPER: Landauer, "Irreversibility and heat generation in the computing process", IBM J. Res. Dev. 5, 183–191 (1961)
  url: https://doi.org/10.1147/rd.53.0183
  doi: 10.1147/rd.53.0183
  "Each irreversible bit erasure costs at least kT ln 2 — the energy accounting of a search, which the operation counts here do not touch."

PAPER: Bennett, "Logical reversibility of computation", IBM J. Res. Dev. 17, 525–532 (1973)
  url: https://doi.org/10.1147/rd.176.0525
  doi: 10.1147/rd.176.0525
  "Any computation can be made logically reversible, avoiding Landauer's cost — which changes the energy of a brute-force search but not its operation count."
-/

import PhysProof.Foundations.InformationThermodynamics.UltimateLaptop
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

/-!
# PhysProof.Foundations.Complexity.PhysicalSearchBudget

Brute force against the universe: a haystack of `n` bits has `2^n` straws, and
this module prices exhausting it against two published operation budgets.
Companion paper: *The Polynomial Haystack, Compiled* (session 904,
https://physproof.thisness.us/p-vs-np), on P versus NP as the polynomial-budget
form of session 902's verification asymmetry
(`PhysProof.Interpretability.verification_asymmetry` in
`Foundations/Interpretability/VerificationAsymmetry.lean`; cross-referenced by
name only — this module imports only `UltimateLaptop`).

Setting: rational arithmetic over cited literature constants. Every number is a
documented `ℚ` definition carrying its citation; none is a `Measurement`
record, because the sources print an order of magnitude or a point value and a
`Measurement` would have to invent an error bar (the s763 rule for literature
constants).

## Main definitions

- `universeOps_lloyd2002 : ℚ` — `10^120`, Lloyd 2002
- `universeAge_s : ℚ` — `4351 × 10^14` s, Planck 2018 in Julian years
- `laptopLifetimeOps : ℚ` — `liter_laptop.ops_per_second_ceiling × universeAge_s`

## Main results

| Theorem | Reading |
|---|---|
| `two_pow_crossover_universe` | `2^398 < 10^120 < 2^399` |
| `brute_force_exceeds_universe` | `399 ≤ n → 10^120 < 2^n` |
| `laptopLifetimeOps_eq` | `laptopLifetimeOps = 236076558 × 10^60` |
| `two_pow_crossover_laptop` | `2^227 < laptopLifetimeOps < 2^228` |
| `brute_force_exceeds_laptop_lifetime` | `228 ≤ n → laptopLifetimeOps < 2^n` |
| `sqrt_search_exceeds_universe` | `798 ≤ n → 10^120 < 2^(n/2)` |

## What is not claimed

These are arithmetic facts about published budgets, not theorems of physics.
Nothing here bears on P versus NP: a polynomial-time algorithm would sidestep
the haystack entirely, and this module prices only exhaustion — brute force
over `2^n` candidates, the worst case with no structure exploited, at one
elementary operation per candidate. BBBV optimality of the Grover-speed
`2^(n/2)` is cited, not formalized. Landauer (1961) and Bennett (1973) change
the energy accounting of a search, not the operation count these budgets
measure.
-/

namespace PhysProof.Complexity

open PhysProof.InformationThermodynamics

/-! ## The budgets -/

/-- **The universe's operation budget** (Lloyd, PRL 88, 237901 (2002)). The
    number of elementary operations the observable universe can have performed
    since the big bang: about `10^120`, on about `10^90` bits — Lloyd's
    order-of-magnitude estimate from the Margolus–Levitin bound applied to the
    energy within the horizon, entered here as the exact rational `10^120`.
    A literature constant printed without an error bar, so a documented `ℚ`
    definition rather than a `Measurement` record. -/
def universeOps_lloyd2002 : ℚ := 10 ^ 120

/-- **Age of the universe in seconds.** Planck 2018 results VI (A&A 641, A6
    (2020)) gives `13.787 ± 0.020 Gyr`; at `3.15576 × 10^7` s per Julian year
    the product is `4.35085 × 10^17` s, rounded here to four significant figures
    as `4351 × 10^14`. The rounding is deliberate and harmless: the crossover
    theorems below are insensitive to it (`2^227 ≈ 2.156 × 10^68` and
    `2^228 ≈ 4.312 × 10^68` bracket the resulting `laptopLifetimeOps ≈ 2.361 ×
    10^68` with room on both sides, and the `±0.020 Gyr` error bar moves the
    product by 0.15 %). -/
def universeAge_s : ℚ := 4351 * 10 ^ 14

/-- **A lifetime of the ultimate laptop.** Lloyd's 1 kg / 1 L laptop (Nature
    406, 1047 (2000)) runs at the Margolus–Levitin ceiling `2mc²/(πℏ) ≈ 5.4258 ×
    10^50` operations per second — the in-house constant
    `liter_laptop.ops_per_second_ceiling`, pinned by `liter_laptop_lloyd_ceiling`
    in `UltimateLaptop.lean` — and here it runs for the age of the universe.
    The product is `236076558 × 10^60 ≈ 2.36 × 10^68` operations
    (`laptopLifetimeOps_eq`): the second budget, fifty-two orders of magnitude
    below the universe's. -/
def laptopLifetimeOps : ℚ := liter_laptop.ops_per_second_ceiling * universeAge_s

/-! ## The universe's crossover: 399 bits -/

-- Lean's default `exponentiation.threshold` is 256: `norm_num` refuses to
-- evaluate `2 ^ 398` beyond it. Raising the threshold lifts a guard on numeral
-- evaluation; nothing is assumed.
set_option exponentiation.threshold 1000 in
/-- **The universe's crossover.** `2^398 < 10^120 < 2^399`: a haystack of 398
    bits still fits inside Lloyd's budget (`2^398 ≈ 6.456 × 10^119`), a haystack
    of 399 bits does not (`2^399 ≈ 1.291 × 10^120`). Closed by `norm_num` once
    the exponentiation guard is lifted. -/
theorem two_pow_crossover_universe : (2 : ℚ) ^ 398 < 10 ^ 120 ∧ (10 : ℚ) ^ 120 < 2 ^ 399 := by
  norm_num

set_option exponentiation.threshold 1000 in
/-- **Brute force leaves the universe at 399 bits.** For every `n ≥ 399`,
    exhausting `2^n` candidates takes more elementary operations than the
    observable universe can have performed since the big bang: the crossover
    composed with monotonicity of `2 ^ ·` (`pow_le_pow_right₀`). This is the
    statement the companion paper uses — a brute-force search over 399 or more
    bits is not merely slow, it exceeds what the universe can have done. -/
theorem brute_force_exceeds_universe (n : ℕ) (hn : 399 ≤ n) :
    universeOps_lloyd2002 < 2 ^ n := by
  unfold universeOps_lloyd2002
  calc (10 : ℚ) ^ 120 < 2 ^ 399 := by norm_num
    _ ≤ 2 ^ n := pow_le_pow_right₀ (by norm_num) hn

/-! ## The laptop's crossover: 228 bits -/

/-- **The lifetime budget as a literal.** `laptopLifetimeOps = 236076558 × 10^60`:
    `54258 × 10^46` operations per second times `4351 × 10^14` seconds. -/
theorem laptopLifetimeOps_eq : laptopLifetimeOps = 236076558 * 10 ^ 60 := by
  unfold laptopLifetimeOps universeAge_s
  simp only [liter_laptop]
  norm_num

/-- **The laptop's crossover.** `2^227 < laptopLifetimeOps < 2^228`: a haystack
    of 227 bits fits inside a lifetime of the ultimate laptop
    (`2^227 ≈ 2.156 × 10^68` against `2.361 × 10^68`), a haystack of 228 bits
    does not (`2^228 ≈ 4.312 × 10^68`). No threshold change is needed here —
    every exponent stays below 256. -/
theorem two_pow_crossover_laptop :
    (2 : ℚ) ^ 227 < laptopLifetimeOps ∧ laptopLifetimeOps < 2 ^ 228 := by
  rw [laptopLifetimeOps_eq]
  norm_num

/-- **Brute force leaves the lifetime laptop at 228 bits.** For every `n ≥ 228`,
    exhausting `2^n` candidates takes more operations than a 1 kg ultimate
    laptop performs at the Margolus–Levitin ceiling over the age of the
    universe. -/
theorem brute_force_exceeds_laptop_lifetime (n : ℕ) (hn : 228 ≤ n) :
    laptopLifetimeOps < 2 ^ n := by
  rw [laptopLifetimeOps_eq]
  calc (236076558 * 10 ^ 60 : ℚ) < 2 ^ 228 := by norm_num
    _ ≤ 2 ^ n := pow_le_pow_right₀ (by norm_num) hn

/-! ## The Grover-speed crossover: 798 bits -/

/-- **Grover-speed search leaves the universe at 798 bits.** Grover's algorithm
    (STOC 1996) searches `2^n` candidates in about `2^(n/2)` queries, and
    Bennett, Bernstein, Brassard and Vazirani (SIAM J. Comput. 26, 1510 (1997))
    proved the square root is the best any quantum black-box search can do.
    So the quantum-speed haystack exceeds Lloyd's budget once `n/2 ≥ 399`,
    i.e. `n ≥ 798` — `brute_force_exceeds_universe` at `n/2`, with `omega`
    doing the bookkeeping; the floor in `ℕ` division only makes the count
    conservative. BBBV optimality is cited, not formalized: this theorem prices
    a `2^(n/2)`-query search and says nothing about whether anything beats it. -/
theorem sqrt_search_exceeds_universe (n : ℕ) (hn : 798 ≤ n) :
    universeOps_lloyd2002 < 2 ^ (n / 2) :=
  brute_force_exceeds_universe (n / 2) (by omega)

/-! ## Axiom traces -/

-- @audit type:axiom-trace axioms:propext,Quot.sound,Classical.choice
#print axioms brute_force_exceeds_universe
-- @audit type:axiom-trace axioms:propext,Quot.sound,Classical.choice
#print axioms brute_force_exceeds_laptop_lifetime
-- @audit type:axiom-trace axioms:propext,Quot.sound,Classical.choice
#print axioms sqrt_search_exceeds_universe

/-! ## Inline tests (CLAUDE.md principle 6) -/

#check (universeOps_lloyd2002)
#check (universeAge_s)
#check (laptopLifetimeOps)
#check (two_pow_crossover_universe)
#check (brute_force_exceeds_universe)
#check (laptopLifetimeOps_eq)
#check (two_pow_crossover_laptop)
#check (brute_force_exceeds_laptop_lifetime)
#check (sqrt_search_exceeds_universe)

/-- `norm_num` evaluates a power below the default threshold as expected. -/
example : (2 : ℚ) ^ 10 = 1024 := by norm_num

/-- The universe's budget is the literal `10^120`. -/
example : universeOps_lloyd2002 = 10 ^ 120 := rfl

/-- The age of the universe is the literal `4351 × 10^14` s. -/
example : universeAge_s = 4351 * 10 ^ 14 := rfl

/-- A 400-bit haystack exceeds the universe. -/
example : universeOps_lloyd2002 < 2 ^ 400 := brute_force_exceeds_universe 400 (by norm_num)

/-- A 300-bit haystack exceeds a lifetime of the ultimate laptop. -/
example : laptopLifetimeOps < 2 ^ 300 := brute_force_exceeds_laptop_lifetime 300 (by norm_num)

/-- Grover-speed search over 1600 bits (`2^800` queries) exceeds the universe. -/
example : universeOps_lloyd2002 < 2 ^ (1600 / 2) :=
  sqrt_search_exceeds_universe 1600 (by norm_num)

set_option exponentiation.threshold 1000 in
/-- Sharpness, negative control: 398 bits still fit — `10^120` is not below
    `2^398`. -/
example : ¬ universeOps_lloyd2002 < 2 ^ 398 := by
  unfold universeOps_lloyd2002
  exact not_lt.mpr two_pow_crossover_universe.1.le

/-- Sharpness, negative control: 227 bits still fit inside the lifetime laptop. -/
example : ¬ laptopLifetimeOps < 2 ^ 227 :=
  not_lt.mpr two_pow_crossover_laptop.1.le

/-- The laptop budget sits fifty-two orders of magnitude below the universe's. -/
example : laptopLifetimeOps < universeOps_lloyd2002 := by
  rw [laptopLifetimeOps_eq]
  unfold universeOps_lloyd2002
  norm_num

end PhysProof.Complexity

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards
namespace PhysProof.Complexity
assert_no_sorry universeOps_lloyd2002
assert_no_sorry universeAge_s
assert_no_sorry laptopLifetimeOps
assert_no_sorry two_pow_crossover_universe
assert_no_sorry brute_force_exceeds_universe
assert_no_sorry laptopLifetimeOps_eq
assert_no_sorry two_pow_crossover_laptop
assert_no_sorry brute_force_exceeds_laptop_lifetime
assert_no_sorry sqrt_search_exceeds_universe
assert_pure_kernel universeOps_lloyd2002
assert_pure_kernel universeAge_s
assert_pure_kernel laptopLifetimeOps
assert_pure_kernel two_pow_crossover_universe
assert_pure_kernel brute_force_exceeds_universe
assert_pure_kernel laptopLifetimeOps_eq
assert_pure_kernel two_pow_crossover_laptop
assert_pure_kernel brute_force_exceeds_laptop_lifetime
assert_pure_kernel sqrt_search_exceeds_universe
end PhysProof.Complexity
-- ============================================================
