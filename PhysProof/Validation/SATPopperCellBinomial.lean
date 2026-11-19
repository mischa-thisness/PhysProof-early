/- @dashboard
id: sat_popper_cell_binomial
label: Random 3-SAT Popper cell, sampling step in the kernel (iid count, Bernoulli, union-bound tail)
domain: information_theory
phase: 10
difficulty: medium
blocks:
blockedBy: sat_hardness_test, random_sat_first_moment
desc: The Popper cell of Validation/SATHardnessTest.lean (200 random 3-SAT formulas at n = 60, α = 7, none satisfiable) rested on a cited step, "Markov's inequality itself is cited, not formalized" (sat3_markov_falsifier). This module does that step by counting. Two hundred independent uniform draws from a finite type A are one uniform point of the function type Fin 200 → A, so the probability that the sample hits a set S is a ratio of finite cardinalities. Proved for every finite type A, every S ⊆ A and every N (no nonemptiness or size hypotheses) — (i) hitTuples_card and hitFraction_eq: exactly |A|^N − (|A| − |S|)^N tuples hit S, a fraction of exactly 1 − (1 − |S|/|A|)^N; (ii) one_sub_one_sub_pow_le: 1 − (1 − p)^N ≤ N·p for every p ≤ 2 (Bernoulli via Mathlib's one_add_mul_le_pow), so the hit fraction is at most N·|S|/|A|; (iii) tailTuples_card_le and tailFraction_le: at most C(N,k)·|S|^k·|A|^(N−k) tuples hit S at least k times (union over the k-subsets of positions). Specialized to model W (S = RandomSAT.satisfiable 60 420): popper_hitFraction_eq gives the exact 1 − (1 − satProb 60 420)^200, popper_hitFraction_lt bounds it below 10⁻³ through satProb_le and first_moment_n60_alpha7, and popper_tail_le_markov_form proves, for every k ≥ 1, the inequality P(count ≥ k) ≤ E/k that sat3_markov_falsifier used, with E = 200·2^60·(7/8)^420 the first-moment ceiling, as a union bound (P(count ≥ k) ≤ E^k), not through Markov's inequality (Mathlib's measure-theoretic MeasureTheory.mul_meas_ge_le_lintegral₀ is not invoked; this finite counting model is not connected to it). Sat3PopperCellTest registers the α = 7 count row against the band [0, 0.999], and popper_band_exit_fraction_lt proves that a count leaves that band exactly when some sampled formula is satisfiable, an event of probability below 10⁻³ under model W. At α = 5.5, a55_tailFraction_lt gives P(count ≥ 45) ≤ C(200,45)·0.085^45 < 10⁻³, and Sat3TailBandN60A55Test registers that count row against [0, 44], not against the row's expectation band [0, 16.81]: from that first-moment ceiling Markov's inequality gives only P(count ≥ 17) ≤ 16.81/17 ≈ 0.99, a tail bound at a useless level, and at 10⁻³ it certifies no band [0, K] with K < 200, since 16.81/k ≥ 0.084 for every k ≤ 200 (arithmetic only; Markov is not invoked here). Controls: the level 10⁻⁴ is not certified (the ceiling is 1.014·10⁻⁴), no band [0, K] with K ≤ 43 is certified at 10⁻³ with the constant satProb 60 330 ≤ 0.085 (tail_bands_le_43_not_certified, all 44 cases evaluated), Bernoulli fails without p ≤ 2 (p = 4, N = 3), and the union bound is not an equality in general (exact 3/4 against the bound 1 at |A| = 2, |S| = 1, N = 2). That the sampler scripts/sat-hardness.py draws iid model-W formulas, and that its DPLL solver reports satisfiability correctly, are empirical assumptions, not theorems. Zero sorrys, zero axioms.
relevance: A falsification test is only as strong as the probability statement behind its band. Before this module the α = 7 cell's band was justified by an expected value plus a cited inequality; now the probability that the band is exited under the model is a kernel-checked rational inequality, and the only things the lab supplies are the count itself and the claim that the generator samples the model. The same counting lemma gives a tail band for any count row, which is the honest replacement for registering an expectation as if it were a prediction interval.
diffRationale: Finite counting on a Pi type (Fintype.piFinset, Fintype.card_piFinset_const, Finset.card_compl, Finset.prod_ite, Finset.card_biUnion_le over Finset.powersetCard), Bernoulli from Mathlib's one_add_mul_le_pow, the binomial ceiling C(N,k) ≤ N^k (Nat.choose_le_pow), and exact rational arithmetic: C(200,45) is evaluated through Nat.choose_eq_descFactorial_div_factorial and norm_num's factorial extension. The model enters only through RandomSAT.satProb, satProb_le and the two in-tree numeric cells. Zero sorrys, zero axioms.
ref: Franco & Paull, Discrete Appl. Math. 5, 77 (1983); Popper, The Logic of Scientific Discovery (1959); PhysProof scripts/sat-hardness.py (seed 20260910, session 904)
url: https://physproof.thisness.us/p-vs-np
links:
  - The Polynomial Haystack, Compiled (paper) | https://physproof.thisness.us/p-vs-np | paper
  - Franco & Paull 1983, Probabilistic analysis of the Davis Putnam procedure | https://doi.org/10.1016/0166-218X(83)90017-3 | paper
-/

/- NARRATIVE
The Popper cell of the session-904 experiment is the one cell built to fail. At
n = 60 variables and α = 7 clauses per variable, the with-replacement model W of
`Foundations/Complexity/RandomSAT.lean` makes satisfiable formulas so rare that
200 sampled instances should contain none; the experiment found none. The
in-tree support for "should" was a number and a citation: the first-moment
ceiling on the expected count, 200 · 2^60 (7/8)^420 < 10⁻³
(`sat3_expected_count_tiny`), and Markov's inequality, cited, to turn an
expectation into a probability (`sat3_markov_falsifier`).

THE STEP, BY COUNTING. Sampling 200 formulas independently and uniformly is the
same thing as sampling one uniform element of `Fin 200 → Formula 60 420`. Every
probability about the sample is then a ratio of two finite cardinalities, and
the kernel can count. The tuples that miss a set S form a product box, the
`Fintype.piFinset` of N copies of Sᶜ, with (|A| − |S|)^N elements
(`missTuples_card`); the tuples that hit S are its complement
(`hitTuples_card`). So the hit fraction is exactly 1 − (1 − |S|/|A|)^N
(`hitFraction_eq`), for every finite type, every S and every N, including
the empty type, where both sides are 0 under ℚ's convention x/0 = 0.
Bernoulli's inequality (`one_sub_one_sub_pow_le`, from Mathlib's
`one_add_mul_le_pow`) bounds that by N·|S|/|A| (`hitFraction_le`).

THE TAIL. For "at least k hits", cover the event by the C(N,k) boxes "positions
I all hit", one per k-subset I of the N positions; each box has
|S|^k·|A|^(N−k) elements (`card_piFinset_ite`), so the event has at most
C(N,k)·|S|^k·|A|^(N−k) elements (`tailTuples_card_le`) and probability at most
C(N,k)·(|S|/|A|)^k (`tailFraction_le`). At k = 1 the event is the hit event
(`tailTuples_one`) and the bound is the Bernoulli bound again.

THE CELL. With S = `RandomSAT.satisfiable 60 420`, the ratio |S|/|A| is
`RandomSAT.satProb 60 420` by definition (`satProb_eq_ratio`), so
P(some sampled formula is satisfiable) = 1 − (1 − satProb 60 420)^200
(`popper_hitFraction_eq`) ≤ 200 · satProb 60 420 ≤ 200 · 2^60 (7/8)^420 < 10⁻³
(`popper_hitFraction_lt`). For every k ≥ 1, C(200,k) ≤ 200^k turns the tail
bound into P(count ≥ k) ≤ E^k with E = 200 · 2^60 (7/8)^420
(`popper_tail_le_pow`), and since E < 10⁻³ that is below E/k
(`popper_tail_le_markov_form`), the inequality `sat3_markov_falsifier` used.
It is proved here as a union bound. Markov's inequality is formalized in Mathlib
(`MeasureTheory.mul_meas_ge_le_lintegral₀`, a measure-theoretic statement), but
it is not invoked here: this finite counting model is not connected to Mathlib's
measure theory, and for this cell the union bound replaces the Markov step.
E is the first-moment ceiling,
not the exact expected count 200 · satProb 60 420, which no theorem here
evaluates.

THE BANDS. `Sat3PopperCellTest` registers the α = 7 count row
(`sat3_sat_count_n60_a70`, 0 ± 0) against [0, 0.999], the row's own band. A
natural-number count lies in [0, 0.999] exactly when it is 0
(`count_mem_popper_band_iff`), so the band is exited exactly when some sampled
formula is satisfiable (`popper_band_exit_iff`), and under model W that has
probability below 10⁻³ (`popper_band_exit_fraction_lt`): the band is a 99.9 %
prediction region, proved. At α = 5.5 the first-moment ceiling on satProb is
about 0.084, too large for the k = 1 bound to say anything (200 · 0.085 = 17).
From the expectation ceiling 16.81, Markov's inequality gives only
P(count ≥ 17) ≤ 16.81/17 ≈ 0.99, a tail bound at a useless level, and no band
[0, K] with K < 200 at 10⁻³ (16.81/k ≥ 0.084 for k ≤ 200), so that row's
expectation band [0, 16.81] is not a prediction interval and is not
registered here. The tail bound does give one: P(count ≥ 45) ≤ C(200,45)·0.085^45
< 10⁻³ (`a55_tailFraction_lt`), and `Sat3TailBandN60A55Test` registers the α = 5.5
count row (0 ± 0) against [0, 44]. It is a weak test, since a count of 45 would be
far outside anything the experiment saw, but it is the one this route can
certify at 10⁻³ with the constant 0.085: no band [0, K] with K ≤ 43 is
certified (`tail_bands_le_43_not_certified`, every case evaluated; the k = 44
case alone is `tail_band_43_not_certified`).

WHAT THE LAB SUPPLIES, SAID PLAINLY. The theorems are about model W and iid
sampling. That `scripts/sat-hardness.py` realizes it — one
`random.Random(f"{seed}|W|{n}|{m}|{i}")` stream per instance, three
`randrange(1, n + 1)` variables with `random() < 0.5` signs per clause, m = 420
clauses — is an empirical assumption: seeded pseudo-random streams are treated
as independent uniform draws. That the recorded count is the number of
satisfiable instances assumes the script's DPLL solver is correct (it is
self-tested against brute force on 300 small instances, which is evidence, not
proof). A satisfiable instance at α = 7 would refute, at the 10⁻³ level, the
conjunction "the sampler draws iid model W, the solver is correct"; it would
not touch the theorems.

SCOPE. Self-measurement rows only (domain information_theory); nothing here
bears on P vs NP, for the reasons `satHardnessAnchoringScope` records. The
probabilities are ceilings: the true chance that 200 formulas at α = 7 contain
a satisfiable one may be far smaller, and nothing here computes it.
-/

/- PLAIN
Imagine a factory that prints puzzles, each one a list of 420 rules about 60
on-off switches, every rule saying "at least one of these three switches must be
set my way". With seven rules per switch, a solvable puzzle is a freak: at most
about one puzzle in two million has any switch setting that obeys every rule.
The experiment printed 200 puzzles and found no solvable one. This file
works out exactly how surprised we should have been had it found one. Printing
200 puzzles at random is the same as picking one entry from a giant catalogue of
all possible stacks of 200 puzzles, so "the chance of a solvable puzzle in the
stack" is just the share of catalogue entries that contain one. The file counts
that share exactly, then shows it is at most 200 times the single-puzzle chance,
which comes to about one in ten thousand and is proved to be below one in a
thousand. The same counting gives a bound for "k or more solvable
puzzles", and that closes a step the earlier file had only quoted from a
textbook.
confidence: 80
breaks: "Printing at random" means a perfectly fair, independent printer; the real experiment used a seeded pseudo-random number generator, and treating it as fair is an assumption, not something checked here. "Found no solvable one" also trusts the solving program. And "about one in ten thousand" is a ceiling: the true chance may be much smaller, and the file does not compute it.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="8" y="10" width="64" height="44" stroke="var(--text3)"/>
  <rect x="8" y="10" width="54" height="34" stroke="var(--green)" fill="none"/>
  <text x="12" y="30" font-size="6" fill="var(--green)" stroke="none">miss box</text>
  <text x="12" y="38" font-size="5" fill="var(--green)" stroke="none">(|A|−|S|)^N</text>
  <path d="M62 10 L72 10 L72 54 L8 54 L8 44 L62 44 Z" stroke="var(--red)" fill="none" stroke-dasharray="2 1.5"/>
  <text x="44" y="51" font-size="5" fill="var(--red)" stroke="none">hit ≤ N·p</text>
  <text x="8" y="66" font-size="6" fill="var(--text3)" stroke="none">1 − (1 − p)^200 &lt; 10⁻³</text>
  <text x="8" y="75" font-size="5" fill="var(--text3)" stroke="none">α = 7, n = 60, 200 draws</text>
</svg>
-/

/- REFERENCES
PAPER: Franco, J., Paull, M. — "Probabilistic analysis of the Davis Putnam procedure for solving the satisfiability problem" (1983)
  url: https://doi.org/10.1016/0166-218X(83)90017-3
  doi: 10.1016/0166-218X(83)90017-3
  cited_by: popper_hitFraction_lt, popper_tail_le_pow, a55_tailFraction_lt
  "The first-moment argument whose with-replacement form RandomSAT.satProb_le formalizes; this module turns that single-formula ceiling into probability statements about a sample of 200 formulas."

TEXTBOOK: Popper, K. — "The Logic of Scientific Discovery" (1959)
  url: https://doi.org/10.4324/9780203994627
  doi: 10.4324/9780203994627
  cited_by: Sat3PopperCellTest, popper_band_excludes_any_sat
  "Falsifiability as the mark of an empirical claim; the α = 7 band is a region that a single satisfiable instance would exit, and this module proves the probability of that exit under the model."

PAPER: PhysProof — "scripts/sat-hardness.py, seed 20260910, .sat-hardness.json (session 904)" (2026)
  url: https://physproof.thisness.us/p-vs-np
  cited_by: Sat3PopperCellTest, Sat3TailBandN60A55Test
  "The instrument whose model-W sampler (one seeded random.Random stream per instance, three randrange variables with fair-coin signs per clause) is assumed, not proved, to realize iid uniform sampling of RandomSAT.Formula 60 m."
-/

import PhysProof.Validation.SATHardnessTest
import Mathlib.Data.Nat.Choose.Bounds
import Mathlib.Tactic.NormNum.NatFactorial
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

/-!
# PhysProof.Validation.SATPopperCellBinomial

The sampling step of the random-3-SAT Popper cell, in the kernel. The companion
`Validation/SATHardnessTest.lean` records the session-904 experiment and bounds
the expected number of satisfiable formulas among 200 at `(n, m) = (60, 420)`;
the step from that expectation to a probability was cited
(`sat3_markov_falsifier`). Here the step is finite counting.

## The sampling model

`N` independent uniform draws from a finite type `A` are one uniform element of
`Fin N → A`. A probability about the sample is the cardinality of a `Finset` of
tuples over `Fintype.card (Fin N → A) = |A|^N`. This module calls those ratios
`hitFraction` and `tailFraction`; reading them as probabilities of the
experiment's outcomes requires the empirical assumption that the sampler draws
iid uniform elements of `RandomSAT.Formula 60 m` (stated in the NARRATIVE).

## Main results

| Theorem | Reading |
|---|---|
| `hitTuples_card` | exactly `|A|^N − (|A| − |S|)^N` tuples hit `S` |
| `hitFraction_eq` | the hit fraction is exactly `1 − (1 − |S|/|A|)^N` (no hypotheses) |
| `one_sub_one_sub_pow_le` | Bernoulli: `1 − (1 − p)^N ≤ N·p` for `p ≤ 2` |
| `hitFraction_le` | the hit fraction is at most `N·|S|/|A|` |
| `tailTuples_card_le` | at most `C(N,k)·|S|^k·|A|^(N−k)` tuples hit `S` at least `k` times |
| `tailFraction_le` | the `≥ k` fraction is at most `C(N,k)·(|S|/|A|)^k` |
| `popper_hitFraction_eq` | `P(some of 200 is satisfiable) = 1 − (1 − satProb 60 420)^200` |
| `popper_hitFraction_lt` | that probability is below `10⁻³` |
| `popper_tail_le_markov_form` | `P(count ≥ k) ≤ E/k` for `k ≥ 1`, `E = 200·2^60·(7/8)^420` |
| `popper_band_exit_fraction_lt` | `[0, 0.999]` exited iff some sample is satisfiable; `P < 10⁻³` |
| `sat3PopperCellTest_consistent` | the α = 7 count (0 ± 0) lies in `[0, 0.999]` |
| `a55_tailFraction_lt` | at α = 5.5, `P(count ≥ 45) < 10⁻³` |
| `sat3TailBandN60A55Test_consistent` | the α = 5.5 count (0 ± 0) lies in `[0, 44]` |
| `tail_bands_le_43_not_certified` | ceiling `0.085`: no `[0, K]`, `K ≤ 43`, certified at `10⁻³` |

## What is not claimed

Markov's inequality (formalized in Mathlib as
`MeasureTheory.mul_meas_ge_le_lintegral₀`) is not invoked: the finite counting
model here is not connected to Mathlib's measure theory, and for this cell the
union bound replaces the Markov step. The exact expected count `200 · satProb 60 420` and the exact
satisfiable probability are not evaluated; only ceilings are. Nothing is proved
about the pseudo-random generator or the DPLL solver of `scripts/sat-hardness.py`.
The α = 5.5 expectation band `[0, 16.81]` of `SATHardnessTest` is not registered
as a prediction here.
-/

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

namespace PhysProof.SatPopperCell

open Finset PhysProof.RandomSAT

/-! ## A. Independent uniform draws as one uniform tuple: the exact hit count -/

section IID

variable {α : Type*} [Fintype α] [DecidableEq α]

/-- The number of positions `i` at which the tuple `t` lands in `S`: the count
    of "successes" among `N` draws. -/
def hitCount {N : ℕ} (S : Finset α) (t : Fin N → α) : ℕ :=
  (univ.filter (fun i => t i ∈ S)).card

/-- The tuples of length `N` with at least one entry in `S`. -/
def hitTuples (S : Finset α) (N : ℕ) : Finset (Fin N → α) :=
  univ.filter (fun t => ∃ i, t i ∈ S)

/-- The tuples of length `N` with no entry in `S`. -/
def missTuples (S : Finset α) (N : ℕ) : Finset (Fin N → α) :=
  univ.filter (fun t => ∀ i, t i ∉ S)

/-- **The miss event is a product box.** The tuples avoiding `S` are exactly the
    `Fintype.piFinset` of `N` copies of `Sᶜ`, so there are `(|A| − |S|)^N` of
    them. This is where independence enters: the box is a product. -/
theorem missTuples_card (S : Finset α) (N : ℕ) :
    (missTuples S N).card = (Fintype.card α - S.card) ^ N := by
  have h : missTuples S N = Fintype.piFinset (fun _ : Fin N => Sᶜ) := by
    ext t
    simp [missTuples, Fintype.mem_piFinset]
  rw [h, Fintype.card_piFinset_const, card_compl]

/-- The hit tuples are the complement of the miss tuples. -/
theorem hitTuples_eq_compl (S : Finset α) (N : ℕ) :
    hitTuples S N = (missTuples S N)ᶜ := by
  ext t
  simp [hitTuples, missTuples]

/-- **Exact hit count.** For every finite type `A`, every `S : Finset A` and every
    `N`, exactly `|A|^N − (|A| − |S|)^N` of the `|A|^N` tuples `Fin N → A` have an
    entry in `S` (natural-number subtraction; the subtrahend never exceeds the
    minuend). -/
theorem hitTuples_card (S : Finset α) (N : ℕ) :
    (hitTuples S N).card = Fintype.card α ^ N - (Fintype.card α - S.card) ^ N := by
  rw [hitTuples_eq_compl, card_compl, missTuples_card, Fintype.card_fun, Fintype.card_fin]

/-- The fraction of `N`-tuples that hit `S`: under `N` independent uniform draws
    from `A`, the probability that at least one draw lands in `S`. -/
def hitFraction (S : Finset α) (N : ℕ) : ℚ :=
  (hitTuples S N).card / Fintype.card (Fin N → α)

/-- **The iid hit probability, exactly:** `1 − (1 − |S|/|A|)^N`. No hypotheses:
    for an empty `A` (and `N ≥ 1`) both sides are `0` under ℚ's convention
    `x / 0 = 0`, and for `N = 0` both sides are `0`. -/
theorem hitFraction_eq (S : Finset α) (N : ℕ) :
    hitFraction S N = 1 - (1 - (S.card : ℚ) / Fintype.card α) ^ N := by
  unfold hitFraction
  rw [hitTuples_card, Fintype.card_fun, Fintype.card_fin]
  have hs : S.card ≤ Fintype.card α := card_le_univ S
  have hpow : (Fintype.card α - S.card) ^ N ≤ Fintype.card α ^ N :=
    Nat.pow_le_pow_left (Nat.sub_le _ _) N
  rw [Nat.cast_sub hpow, Nat.cast_pow, Nat.cast_pow, Nat.cast_sub hs]
  rcases Nat.eq_zero_or_pos (Fintype.card α) with hc | hc
  · have hs0 : S.card = 0 := by omega
    rw [hc, hs0]
    simp
  · have hc' : (Fintype.card α : ℚ) ≠ 0 := by positivity
    rw [one_sub_div hc', div_pow, sub_div, div_self (pow_ne_zero _ hc')]

/-! ## B. Bernoulli: the hit probability is at most `N·p` -/

/-- **Bernoulli's inequality, in the form the sampling bound needs:**
    `1 − (1 − p)^N ≤ N·p` for every `p ≤ 2` in a linearly ordered commutative
    ring, in particular for every probability `p ∈ [0, 1]`. From Mathlib's
    `one_add_mul_le_pow` at `a = −p`. The hypothesis cannot be dropped: at
    `p = 4, N = 3` the left side is `28` and the right side `12`
    (`bernoulli_needs_hypothesis`). -/
theorem one_sub_one_sub_pow_le {R : Type*} [CommRing R] [LinearOrder R] [IsStrictOrderedRing R]
    {p : R} (hp : p ≤ 2) (N : ℕ) : 1 - (1 - p) ^ N ≤ N * p := by
  have h := one_add_mul_le_pow (a := -p) (by linarith) N
  have he : (1 : R) + -p = 1 - p := by ring
  rw [he] at h
  linarith

/-- **The iid union bound:** the probability that at least one of `N` independent
    uniform draws lands in `S` is at most `N·|S|/|A|`. -/
theorem hitFraction_le (S : Finset α) (N : ℕ) :
    hitFraction S N ≤ N * ((S.card : ℚ) / Fintype.card α) := by
  rw [hitFraction_eq]
  apply one_sub_one_sub_pow_le
  have : (S.card : ℚ) / Fintype.card α ≤ 1 :=
    div_le_one_of_le₀ (by exact_mod_cast card_le_univ S) (by positivity)
  linarith

/-! ## C. The union-bound tail: at least `k` hits -/

/-- The tuples of length `N` with at least `k` entries in `S`. -/
def tailTuples (S : Finset α) (N k : ℕ) : Finset (Fin N → α) :=
  univ.filter (fun t => k ≤ hitCount S t)

omit [DecidableEq α] in
/-- The box "every position in `I` lands in `S`" has `|S|^|I| · |A|^(N − |I|)`
    elements. -/
theorem card_piFinset_ite (S : Finset α) {N : ℕ} (I : Finset (Fin N)) :
    (Fintype.piFinset (fun i : Fin N => if i ∈ I then S else univ)).card =
      S.card ^ I.card * Fintype.card α ^ (N - I.card) := by
  rw [Fintype.card_piFinset]
  simp only [apply_ite Finset.card, card_univ]
  rw [prod_ite, prod_const, prod_const]
  have h1 : (univ.filter (fun i : Fin N => i ∈ I)) = I := by ext i; simp
  have h2 : (univ.filter (fun i : Fin N => ¬ i ∈ I)) = Iᶜ := by ext i; simp
  rw [h1, h2, card_compl, Fintype.card_fin]

/-- **The tail count.** At most `C(N,k)·|S|^k·|A|^(N−k)` tuples have at least `k`
    entries in `S`: such a tuple has a `k`-subset `I` of hitting positions
    (`Finset.exists_subset_card_eq`), so it lies in the box of `I`
    (`card_piFinset_ite`), and there are `C(N,k)` boxes
    (`Finset.card_powersetCard`). For `k > N` both sides are `0`. -/
theorem tailTuples_card_le (S : Finset α) (N k : ℕ) :
    (tailTuples S N k).card ≤ N.choose k * (S.card ^ k * Fintype.card α ^ (N - k)) := by
  have hsub : tailTuples S N k ⊆ (univ.powersetCard k).biUnion
      (fun I : Finset (Fin N) => Fintype.piFinset (fun i => if i ∈ I then S else univ)) := by
    intro t ht
    have ht' : k ≤ (univ.filter (fun i => t i ∈ S)).card := (mem_filter.mp ht).2
    obtain ⟨I, hI, hIcard⟩ := exists_subset_card_eq ht'
    simp only [mem_biUnion, mem_powersetCard, subset_univ, true_and, Fintype.mem_piFinset]
    refine ⟨I, hIcard, fun i => ?_⟩
    split_ifs with hi
    · exact (mem_filter.mp (hI hi)).2
    · exact mem_univ _
  calc (tailTuples S N k).card ≤ _ := card_le_card hsub
    _ ≤ ∑ I ∈ univ.powersetCard k,
          (Fintype.piFinset (fun i => if i ∈ I then S else univ)).card := card_biUnion_le
    _ = ∑ _I ∈ (univ : Finset (Fin N)).powersetCard k, S.card ^ k * Fintype.card α ^ (N - k) := by
        apply sum_congr rfl
        intro I hI
        rw [mem_powersetCard] at hI
        rw [card_piFinset_ite, hI.2]
    _ = N.choose k * (S.card ^ k * Fintype.card α ^ (N - k)) := by
        rw [sum_const, card_powersetCard, card_univ, Fintype.card_fin, smul_eq_mul]

/-- The fraction of `N`-tuples with at least `k` entries in `S`: under `N`
    independent uniform draws, the probability of at least `k` successes. -/
def tailFraction (S : Finset α) (N k : ℕ) : ℚ :=
  (tailTuples S N k).card / Fintype.card (Fin N → α)

/-- **The union-bound tail probability:** `P(at least k of N draws land in S) ≤
    C(N,k)·(|S|/|A|)^k`, for every `N` and `k` (both sides vanish for `k > N`,
    and the degenerate empty-type cases hold under `x / 0 = 0`). -/
theorem tailFraction_le (S : Finset α) (N k : ℕ) :
    tailFraction S N k ≤ N.choose k * ((S.card : ℚ) / Fintype.card α) ^ k := by
  unfold tailFraction
  rw [Fintype.card_fun, Fintype.card_fin, Nat.cast_pow]
  have hcard : ((tailTuples S N k).card : ℚ) ≤
      N.choose k * ((S.card : ℚ) ^ k * (Fintype.card α : ℚ) ^ (N - k)) := by
    exact_mod_cast tailTuples_card_le S N k
  rcases lt_or_ge N k with hk | hk
  · have h0 : ((tailTuples S N k).card : ℚ) = 0 := by
      rw [Nat.choose_eq_zero_of_lt hk, Nat.cast_zero, zero_mul] at hcard
      exact le_antisymm hcard (Nat.cast_nonneg _)
    rw [h0, zero_div, Nat.choose_eq_zero_of_lt hk, Nat.cast_zero, zero_mul]
  · rcases Nat.eq_zero_or_pos (Fintype.card α) with hc | hc
    · have hs0 : S.card = 0 := by have := card_le_univ S; omega
      rcases Nat.eq_zero_or_pos N with hN | hN
      · subst hN
        have hk0 : k = 0 := by omega
        subst hk0
        simpa using hcard
      · rw [hc, Nat.cast_zero, zero_pow (Nat.pos_iff_ne_zero.mp hN), div_zero]
        positivity
    · have hc' : (0 : ℚ) < Fintype.card α := by exact_mod_cast hc
      rw [div_le_iff₀ (by positivity)]
      have hN : (Fintype.card α : ℚ) ^ N =
          (Fintype.card α : ℚ) ^ k * (Fintype.card α : ℚ) ^ (N - k) := by
        rw [← pow_add, Nat.add_sub_cancel' hk]
      calc ((tailTuples S N k).card : ℚ) ≤ _ := hcard
        _ = N.choose k * ((S.card : ℚ) / Fintype.card α) ^ k * (Fintype.card α : ℚ) ^ N := by
          rw [hN, div_pow]
          field_simp

/-- At `k = 1` the tail event is the hit event. -/
theorem tailTuples_one (S : Finset α) (N : ℕ) : tailTuples S N 1 = hitTuples S N := by
  ext t
  simp [tailTuples, hitTuples, hitCount, Nat.one_le_iff_ne_zero, card_eq_zero,
    filter_eq_empty_iff]

omit [Fintype α] in
/-- A tuple has hit count `0` exactly when it misses `S` everywhere. -/
theorem hitCount_eq_zero_iff (S : Finset α) {N : ℕ} (t : Fin N → α) :
    hitCount S t = 0 ↔ ∀ i, t i ∉ S := by
  simp [hitCount, card_eq_zero, filter_eq_empty_iff]

/-- A natural-number count lies in the real interval `[0, 0.999]` exactly when it
    is `0`: the band admits no count other than zero. -/
theorem count_mem_popper_band_iff (c : ℕ) :
    (c : ℝ) ∈ Set.Icc (0 : ℝ) (999 / 1000) ↔ c = 0 := by
  constructor
  · rintro ⟨_, h⟩
    by_contra hc
    have : (1 : ℝ) ≤ c := by exact_mod_cast Nat.one_le_iff_ne_zero.mpr hc
    linarith
  · rintro rfl
    norm_num

/-- The `[0, 0.999]` band read on a hit count: the count leaves the band exactly
    when the tuple hits `S` (through `count_mem_popper_band_iff`). -/
theorem popper_band_exit_iff (S : Finset α) {N : ℕ} (t : Fin N → α) :
    (hitCount S t : ℝ) ∉ Set.Icc (0 : ℝ) (999 / 1000) ↔ t ∈ hitTuples S N := by
  rw [count_mem_popper_band_iff, hitCount_eq_zero_iff]
  simp [hitTuples]

/-- The `[0, K]` band read on a hit count: the count leaves the band exactly when
    the tuple has at least `K + 1` entries in `S`. -/
theorem tail_band_exit_iff (S : Finset α) {N : ℕ} (t : Fin N → α) (K : ℕ) :
    (hitCount S t : ℝ) ∉ Set.Icc (0 : ℝ) K ↔ t ∈ tailTuples S N (K + 1) := by
  have key : (hitCount S t : ℝ) ∈ Set.Icc (0 : ℝ) K ↔ hitCount S t ≤ K := by
    constructor
    · rintro ⟨_, h⟩
      exact_mod_cast h
    · intro h
      exact ⟨by positivity, by exact_mod_cast h⟩
  rw [key]
  simp [tailTuples]

end IID

/-! ## D. Model W: the sample of formulas -/

/-- `satProb` is, by definition, the ratio `|satisfiable n m| / |Formula n m|`
    that the generic lemmas take as `|S|/|A|`. -/
theorem satProb_eq_ratio (n m : ℕ) :
    satProb n m = ((satisfiable n m).card : ℚ) / Fintype.card (Formula n m) := rfl

/-- A probability is non-negative. -/
theorem satProb_nonneg (n m : ℕ) : 0 ≤ satProb n m := by
  unfold satProb
  positivity

/-- **N independent model-W formulas:** the probability that at least one is
    satisfiable is exactly `1 − (1 − satProb n m)^N`. -/
theorem hitFraction_satisfiable_eq (n m N : ℕ) :
    hitFraction (satisfiable n m) N = 1 - (1 - satProb n m) ^ N := by
  rw [hitFraction_eq, satProb_eq_ratio]

/-- …and at most `N · satProb n m`. -/
theorem hitFraction_satisfiable_le (n m N : ℕ) :
    hitFraction (satisfiable n m) N ≤ N * satProb n m := by
  rw [satProb_eq_ratio]
  exact hitFraction_le (satisfiable n m) N

/-- The probability that at least `k` of `N` independent model-W formulas are
    satisfiable is at most `C(N,k) · satProb n m ^ k`. -/
theorem tailFraction_satisfiable_le (n m N k : ℕ) :
    tailFraction (satisfiable n m) N k ≤ N.choose k * satProb n m ^ k := by
  rw [satProb_eq_ratio]
  exact tailFraction_le (satisfiable n m) N k

/-! ## E. The Popper cell: α = 7, n = 60, 200 formulas -/

/-- **The Popper cell, exactly:** among 200 independent uniform formulas of
    `Formula 60 420`, the probability that at least one is satisfiable is
    `1 − (1 − satProb 60 420)^200`. -/
theorem popper_hitFraction_eq :
    hitFraction (satisfiable 60 420) 200 = 1 - (1 - satProb 60 420) ^ 200 :=
  hitFraction_satisfiable_eq 60 420 200

/-- …which is at most `200 · satProb 60 420`. -/
theorem popper_hitFraction_le_first_moment :
    hitFraction (satisfiable 60 420) 200 ≤ 200 * satProb 60 420 := by
  have h := hitFraction_satisfiable_le 60 420 200
  simpa only [Nat.cast_ofNat] using h

/-- **The Popper cell's probability, kernel-checked:** under model W with iid
    sampling, the probability that 200 formulas at `(n, m) = (60, 420)` contain a
    satisfiable one is below `10⁻³`. The chain is `popper_hitFraction_le_first_moment`,
    `RandomSAT.satProb_le` and `RandomSAT.first_moment_n60_alpha7`. -/
theorem popper_hitFraction_lt : hitFraction (satisfiable 60 420) 200 < 1 / 1000 :=
  calc hitFraction (satisfiable 60 420) 200 ≤ 200 * satProb 60 420 :=
        popper_hitFraction_le_first_moment
    _ ≤ 200 * ((2 : ℚ) ^ 60 * (7 / 8 : ℚ) ^ 420) :=
        mul_le_mul_of_nonneg_left (satProb_le 60 420 (by norm_num)) (by norm_num)
    _ < 1 / 1000 := first_moment_n60_alpha7

/-- The first-moment ceiling `E = 200 · 2^60 (7/8)^420` is non-negative. -/
theorem sat3_expected_sat_count_n60_a70_nonneg : 0 ≤ sat3_expected_sat_count_n60_a70 := by
  unfold sat3_expected_sat_count_n60_a70
  positivity

/-- **The tail at α = 7, every k:** `P(at least k of 200 are satisfiable) ≤ E^k`
    with `E = sat3_expected_sat_count_n60_a70 = 200 · 2^60 (7/8)^420`, from
    `tailFraction_satisfiable_le`, `C(200,k) ≤ 200^k` (`Nat.choose_le_pow`) and
    `RandomSAT.satProb_le`. Holds for every `k`, including `k = 0` (`1 ≤ 1`). -/
theorem popper_tail_le_pow (k : ℕ) :
    tailFraction (satisfiable 60 420) 200 k ≤ sat3_expected_sat_count_n60_a70 ^ k := by
  have hp := satProb_nonneg 60 420
  calc tailFraction (satisfiable 60 420) 200 k
        ≤ (Nat.choose 200 k : ℚ) * satProb 60 420 ^ k := tailFraction_satisfiable_le 60 420 200 k
    _ ≤ (200 : ℚ) ^ k * satProb 60 420 ^ k := by
        apply mul_le_mul_of_nonneg_right _ (pow_nonneg hp _)
        exact_mod_cast Nat.choose_le_pow 200 k
    _ = (200 * satProb 60 420) ^ k := (mul_pow _ _ _).symm
    _ ≤ sat3_expected_sat_count_n60_a70 ^ k := by
        apply pow_le_pow_left₀ (by positivity)
        unfold sat3_expected_sat_count_n60_a70
        exact mul_le_mul_of_nonneg_left (satProb_le 60 420 (by norm_num)) (by norm_num)

/-- For every `k ≥ 1`, `P(at least k of 200 are satisfiable) < (10⁻³)^k`. The
    hypothesis `k ≥ 1` is needed: at `k = 0` the event is certain. -/
theorem popper_tail_lt_pow (k : ℕ) (hk : 1 ≤ k) :
    tailFraction (satisfiable 60 420) 200 k < (1 / 1000) ^ k :=
  lt_of_le_of_lt (popper_tail_le_pow k)
    (pow_lt_pow_left₀ sat3_expected_count_tiny sat3_expected_sat_count_n60_a70_nonneg
      (by omega))

/-- **The step `sat3_markov_falsifier` cited, proved for this cell.** For every
    `k ≥ 1`, under model W with iid sampling,
    `P(at least k of the 200 formulas at (60, 420) are satisfiable) ≤ E/k`, with
    `E = sat3_expected_sat_count_n60_a70` the first-moment ceiling on the expected
    count. This is the inequality Markov's inequality would give from `E`; it is
    proved here as a union bound (`popper_tail_le_pow`: the probability is at most
    `E^k`, and `E^k ≤ E/k` because `E ≤ 10⁻³` and `k ≤ 1000^(k−1)`). Markov's
    inequality (formalized in Mathlib as `MeasureTheory.mul_meas_ge_le_lintegral₀`)
    is not invoked: this finite counting model is not connected to Mathlib's
    measure theory. `k ≥ 1` is needed: at `k = 0` the left side is `1` and
    `E/0 = 0`. -/
theorem popper_tail_le_markov_form (k : ℕ) (hk : 1 ≤ k) :
    tailFraction (satisfiable 60 420) 200 k ≤ sat3_expected_sat_count_n60_a70 / k := by
  have hE0 := sat3_expected_sat_count_n60_a70_nonneg
  have hE1 : sat3_expected_sat_count_n60_a70 ≤ 1 / 1000 := le_of_lt sat3_expected_count_tiny
  obtain ⟨j, rfl⟩ : ∃ j, k = j + 1 := ⟨k - 1, by omega⟩
  have hkj : ((j + 1 : ℕ) : ℚ) ≤ 1000 ^ j := by
    have h2 : j + 1 ≤ 2 ^ j := Nat.lt_two_pow_self
    have h3 : 2 ^ j ≤ 1000 ^ j := Nat.pow_le_pow_left (by norm_num) j
    exact_mod_cast h2.trans h3
  have hsmall : (1 / 1000 : ℚ) ^ j * ((j + 1 : ℕ) : ℚ) ≤ 1 := by
    rw [one_div_pow, div_mul_eq_mul_div, one_mul, div_le_one (by positivity)]
    exact hkj
  calc tailFraction (satisfiable 60 420) 200 (j + 1)
        ≤ sat3_expected_sat_count_n60_a70 ^ (j + 1) := popper_tail_le_pow (j + 1)
    _ = sat3_expected_sat_count_n60_a70 * sat3_expected_sat_count_n60_a70 ^ j := by ring
    _ ≤ sat3_expected_sat_count_n60_a70 * (1 / 1000) ^ j :=
        mul_le_mul_of_nonneg_left (pow_le_pow_left₀ hE0 hE1 j) hE0
    _ ≤ sat3_expected_sat_count_n60_a70 / ((j + 1 : ℕ) : ℚ) := by
        rw [le_div_iff₀ (by positivity)]
        nlinarith

/-! ## F. The α = 7 band as a TestablePrediction -/

/-- The test type: the α = 7 satisfiable count against the 99.9 % band. -/
inductive Sat3PopperCellTest : Type

/-- TestablePrediction: at `(n, m) = (60, 420)` the number of satisfiable
    formulas among 200 must lie in `[0, 0.999]`, i.e. must be `0`. The band is the
    `sat3_sat_count_n60_a70` row's own band. Its exit probability under model W
    with iid sampling is below `10⁻³` (`popper_band_exit_fraction_lt`); the lower
    edge `0` is a construction floor (counts are non-negative). Measurement:
    `sat3_sat_count_n60_a70`, the exact count `0 ± 0` from `scripts/sat-hardness.py`
    (seed 20260910), a self-measurement with `doi := ""`. -/
noncomputable instance : TestablePrediction Sat3PopperCellTest where
  theoreticalBound := Set.Icc (0 : ℝ) (999 / 1000)
  measurement := sat3_sat_count_n60_a70

/-- **The Popper cell, confirmed:** the recorded count `0 ± 0` lies in `[0, 0.999]`. -/
theorem sat3PopperCellTest_consistent :
    TestablePrediction.isConsistent (alpha := Sat3PopperCellTest) := by
  change sat3_sat_count_n60_a70.consistentWith (Set.Icc (0 : ℝ) (999 / 1000))
  apply Measurement.consistentWith_Icc
  · norm_num [sat3_sat_count_n60_a70]
  · norm_num [sat3_sat_count_n60_a70]

/-- **The band is a 99.9 % prediction region, proved.** For every 200-tuple of
    model-W formulas at `(60, 420)`, its satisfiable count leaves the registered
    band exactly when some formula in it is satisfiable, and the fraction of such
    tuples, the probability under iid uniform sampling, is below `10⁻³`. -/
theorem popper_band_exit_fraction_lt :
    (∀ t : Fin 200 → Formula 60 420,
      (hitCount (satisfiable 60 420) t : ℝ) ∉
          TestablePrediction.theoreticalBound (alpha := Sat3PopperCellTest) ↔
        t ∈ hitTuples (satisfiable 60 420) 200) ∧
    hitFraction (satisfiable 60 420) 200 < 1 / 1000 :=
  ⟨fun t => popper_band_exit_iff (satisfiable 60 420) t, popper_hitFraction_lt⟩

/-- **The refuting reading, written down.** Any recorded count `c ≥ 1` at the
    Popper cell lies outside the registered band; under model W such a reading has
    probability below `10⁻³` (`popper_band_exit_fraction_lt`). One satisfiable
    instance excludes the conjunction "the sampler draws iid model W and the
    solver is correct" at that level. -/
theorem popper_band_excludes_any_sat (c : ℕ) (hc : 1 ≤ c) :
    (c : ℝ) ∉ TestablePrediction.theoreticalBound (alpha := Sat3PopperCellTest) := by
  change (c : ℝ) ∉ Set.Icc (0 : ℝ) (999 / 1000)
  rintro ⟨_, h⟩
  have : (1 : ℝ) ≤ c := by exact_mod_cast hc
  linarith

/-! ## G. The α = 5.5 count row: a union-bound tail band, not the expectation -/

/-- `C(200,45) · 0.085^45 < 10⁻³`: exact rational arithmetic, with `C(200,45)`
    evaluated as `200!/(155!·45!)` through `Nat.choose_eq_descFactorial_div_factorial`. -/
theorem choose_200_45_bound : (Nat.choose 200 45 : ℚ) * (85 / 1000) ^ 45 < 1 / 1000 := by
  rw [Nat.choose_eq_descFactorial_div_factorial]
  norm_num

/-- **The α = 5.5 tail:** under model W with iid sampling, the probability that at
    least 45 of 200 formulas at `(60, 330)` are satisfiable is below `10⁻³`, from
    `tailFraction_satisfiable_le`, `satProb 60 330 ≤ 0.085`
    (`sat3_bound_edge_is_theorem_backed`) and `choose_200_45_bound`. -/
theorem a55_tailFraction_lt : tailFraction (satisfiable 60 330) 200 45 < 1 / 1000 :=
  calc tailFraction (satisfiable 60 330) 200 45
        ≤ (Nat.choose 200 45 : ℚ) * satProb 60 330 ^ 45 :=
          tailFraction_satisfiable_le 60 330 200 45
    _ ≤ (Nat.choose 200 45 : ℚ) * (85 / 1000) ^ 45 :=
        mul_le_mul_of_nonneg_left
          (pow_le_pow_left₀ (satProb_nonneg 60 330) sat3_bound_edge_is_theorem_backed 45)
          (Nat.cast_nonneg _)
    _ < 1 / 1000 := choose_200_45_bound

/-- The test type: the α = 5.5 satisfiable count against its union-bound tail band. -/
inductive Sat3TailBandN60A55Test : Type

/-- TestablePrediction: at `(n, m) = (60, 330)` the number of satisfiable formulas
    among 200 must lie in `[0, 44]`. Exit means a count of at least 45, which has
    probability below `10⁻³` under model W with iid sampling
    (`a55_tail_band_exit_fraction_lt`). This band replaces nothing in
    `SATHardnessTest`: the row's YAML band `[0, 16.81]` is a ceiling on the
    expected count. From it Markov's inequality gives only
    `P(count ≥ 17) ≤ 16.81/17 ≈ 0.99`, a tail bound at a useless level, and no band
    `[0, K]` with `K < 200` at `10⁻³` (`16.81/k ≥ 0.084` for `k ≤ 200`), so it is
    not a prediction interval and it is not registered. Measurement:
    `sat3_sat_count_n60_a55`, the exact count `0 ± 0` (self-measurement,
    `doi := ""`). -/
noncomputable instance : TestablePrediction Sat3TailBandN60A55Test where
  theoreticalBound := Set.Icc (0 : ℝ) 44
  measurement := sat3_sat_count_n60_a55

/-- The recorded α = 5.5 count `0 ± 0` lies in `[0, 44]`. -/
theorem sat3TailBandN60A55Test_consistent :
    TestablePrediction.isConsistent (alpha := Sat3TailBandN60A55Test) := by
  change sat3_sat_count_n60_a55.consistentWith (Set.Icc (0 : ℝ) 44)
  apply Measurement.consistentWith_Icc
  · norm_num [sat3_sat_count_n60_a55]
  · norm_num [sat3_sat_count_n60_a55]

/-- **The α = 5.5 band is a 99.9 % prediction region, proved.** A 200-tuple's
    satisfiable count leaves `[0, 44]` exactly when at least 45 of its formulas are
    satisfiable, and the probability of that is below `10⁻³`. -/
theorem a55_tail_band_exit_fraction_lt :
    (∀ t : Fin 200 → Formula 60 330,
      (hitCount (satisfiable 60 330) t : ℝ) ∉
          TestablePrediction.theoreticalBound (alpha := Sat3TailBandN60A55Test) ↔
        t ∈ tailTuples (satisfiable 60 330) 200 45) ∧
    tailFraction (satisfiable 60 330) 200 45 < 1 / 1000 := by
  refine ⟨fun t => ?_, a55_tailFraction_lt⟩
  change (hitCount (satisfiable 60 330) t : ℝ) ∉ Set.Icc (0 : ℝ) ((44 : ℕ) : ℝ) ↔
    t ∈ tailTuples (satisfiable 60 330) 200 (44 + 1)
  exact tail_band_exit_iff (satisfiable 60 330) t 44

/-- **The refuting reading at α = 5.5.** Any recorded count `c ≥ 45` lies outside
    `[0, 44]`. -/
theorem a55_tail_band_excludes (c : ℕ) (hc : 45 ≤ c) :
    (c : ℝ) ∉ TestablePrediction.theoreticalBound (alpha := Sat3TailBandN60A55Test) := by
  change (c : ℝ) ∉ Set.Icc (0 : ℝ) 44
  rintro ⟨_, h⟩
  have : (45 : ℝ) ≤ c := by exact_mod_cast hc
  linarith

/-! ## H. Controls: what fails, and where the route stops -/

/-- **Bernoulli needs its hypothesis.** Without `p ≤ 2` the inequality is false:
    at `p = 4, N = 3`, `1 − (1 − 4)^3 = 28 > 12 = 3·4`. -/
theorem bernoulli_needs_hypothesis :
    ¬ ∀ (p : ℚ) (N : ℕ), 1 - (1 - p) ^ N ≤ N * p := by
  intro h
  have := h 4 3
  norm_num at this

/-- **The union bound is not an equality.** At `|A| = 2`, `|S| = 1`, `N = 2` the
    exact hit probability is `3/4` (`hitFraction_eq`), strictly below the bound
    `N·|S|/|A| = 1`. -/
theorem union_bound_strict_example :
    hitFraction ({true} : Finset Bool) 2 = 3 / 4 ∧
    hitFraction ({true} : Finset Bool) 2 <
      (2 : ℕ) * (({true} : Finset Bool).card / Fintype.card Bool : ℚ) := by
  have h : hitFraction ({true} : Finset Bool) 2 = 3 / 4 := by
    rw [hitFraction_eq]
    norm_num
  refine ⟨h, ?_⟩
  rw [h]
  norm_num

set_option exponentiation.threshold 1000 in
/-- **The 10⁻⁴ level is not certified.** The first-moment ceiling at the Popper
    cell is `200 · 2^60 (7/8)^420 ≈ 1.014 · 10⁻⁴`, so this route proves the
    10⁻³ level and cannot prove 10⁻⁴. -/
theorem popper_level_1e4_not_certified :
    ¬ (200 * ((2 : ℚ) ^ 60 * (7 / 8 : ℚ) ^ 420) < 1 / 10000) := by
  norm_num

/-- **The band `[0, 43]` is not certified at 10⁻³ by this route.** With
    `satProb 60 330 ≤ 0.085` the union-bound tail at `k = 44` is at least `10⁻³`
    (`C(200,44)·0.085^44 ≈ 3.1·10⁻³`). This is the single case `k = 44`; that every
    narrower band fails too is `tail_bands_le_43_not_certified`. -/
theorem tail_band_43_not_certified :
    ¬ ((Nat.choose 200 44 : ℚ) * (85 / 1000) ^ 44 < 1 / 1000) := by
  rw [Nat.choose_eq_descFactorial_div_factorial]
  norm_num

/-- **`[0, 44]` is the narrowest band `[0, K]` this route certifies.** For every
    `K ≤ 43` the union-bound ceiling `C(200, K+1)·0.085^(K+1)` on
    `P(count ≥ K+1)` is at least `10⁻³`, so no band `[0, K]` with `K ≤ 43` is
    certified at `10⁻³` with the constant `satProb 60 330 ≤ 0.085`. All 44 cases
    are evaluated in exact rational arithmetic (no monotonicity argument is used).
    Scope: this is about the constant `0.085`; nothing here rules out a narrower
    band certified by a sharper ceiling on `satProb 60 330` or by a different
    tail inequality. -/
theorem tail_bands_le_43_not_certified (K : ℕ) (hK : K ≤ 43) :
    ¬ ((Nat.choose 200 (K + 1) : ℚ) * (85 / 1000) ^ (K + 1) < 1 / 1000) := by
  interval_cases K <;> rw [Nat.choose_eq_descFactorial_div_factorial] <;> norm_num

/-- **At α = 5.5 the `k = 1` bound says nothing.** `200 · 0.085 = 17 > 1`, so the
    Popper construction of §E does not transfer to that cell, which is why its row
    gets a tail band at `k = 45` instead. -/
theorem a55_first_moment_k1_vacuous : (1 : ℚ) < 200 * (85 / 1000) := by norm_num

/-! ## I. The verdict in one statement -/

/-- **The Popper cell, sampling step included.** Under model W with iid sampling
    of 200 formulas at `(60, 420)`: the probability of a satisfiable one is exactly
    `1 − (1 − satProb 60 420)^200` and is below `10⁻³`; for every `k ≥ 1` the
    probability of at least `k` is at most `E/k`; the recorded count lies in the
    registered band; and at `(60, 330)` the probability of 45 or more satisfiable
    formulas is below `10⁻³`, with the recorded count inside `[0, 44]`. The link
    from these model probabilities to the experiment is the empirical assumption
    that the sampler realizes the model. -/
theorem sat_popper_cell_binomial_verdict :
    hitFraction (satisfiable 60 420) 200 = 1 - (1 - satProb 60 420) ^ 200 ∧
    hitFraction (satisfiable 60 420) 200 < 1 / 1000 ∧
    (∀ k : ℕ, 1 ≤ k →
      tailFraction (satisfiable 60 420) 200 k ≤ sat3_expected_sat_count_n60_a70 / k) ∧
    TestablePrediction.isConsistent (alpha := Sat3PopperCellTest) ∧
    tailFraction (satisfiable 60 330) 200 45 < 1 / 1000 ∧
    TestablePrediction.isConsistent (alpha := Sat3TailBandN60A55Test) :=
  ⟨popper_hitFraction_eq, popper_hitFraction_lt, popper_tail_le_markov_form,
   sat3PopperCellTest_consistent, a55_tailFraction_lt, sat3TailBandN60A55Test_consistent⟩

/-! ## Axiom trace -/

-- @audit type:axiom-trace axioms:propext,Quot.sound,Classical.choice
#print axioms hitFraction_eq
-- @audit type:axiom-trace axioms:propext,Quot.sound,Classical.choice
#print axioms tailFraction_le
-- @audit type:axiom-trace axioms:propext,Quot.sound,Classical.choice
#print axioms popper_hitFraction_lt
-- @audit type:axiom-trace axioms:propext,Quot.sound,Classical.choice
#print axioms popper_tail_le_markov_form
-- @audit type:axiom-trace axioms:propext,Quot.sound,Classical.choice
#print axioms sat_popper_cell_binomial_verdict

/-! ## Inline tests -/

#check (hitTuples_card)
#check (hitFraction_eq)
#check (one_sub_one_sub_pow_le)
#check (tailFraction_le)
#check (popper_hitFraction_lt)
#check (popper_tail_le_markov_form)
#check (popper_band_exit_fraction_lt)
#check (sat3PopperCellTest_consistent)
#check (a55_tail_band_exit_fraction_lt)
#check (sat_popper_cell_binomial_verdict)
#check (count_mem_popper_band_iff)
#check (tail_bands_le_43_not_certified)

/-- Instantiation: a count of `1` is outside `[0, 0.999]`, a count of `0` inside. -/
example : ((1 : ℕ) : ℝ) ∉ Set.Icc (0 : ℝ) (999 / 1000) ∧
    ((0 : ℕ) : ℝ) ∈ Set.Icc (0 : ℝ) (999 / 1000) :=
  ⟨fun h => one_ne_zero ((count_mem_popper_band_iff 1).mp h),
   (count_mem_popper_band_iff 0).mpr rfl⟩

/-- Instantiation of the narrowness control at `K = 15` (near the peak of
    `C(200,k)·0.085^k`) and at `K = 43`. -/
example : ¬ ((Nat.choose 200 16 : ℚ) * (85 / 1000) ^ 16 < 1 / 1000) ∧
    ¬ ((Nat.choose 200 44 : ℚ) * (85 / 1000) ^ 44 < 1 / 1000) :=
  ⟨tail_bands_le_43_not_certified 15 (by norm_num),
   tail_bands_le_43_not_certified 43 le_rfl⟩

/-- Instantiation: three dice faces out of six, two rolls. `36 − 9 = 27` of the
    `36` ordered pairs show at least one of the three faces. -/
example : (hitTuples (({0, 1, 2} : Finset (Fin 6))) 2).card = 27 := by
  rw [hitTuples_card]
  simp

/-- Instantiation: the same as a fraction, `1 − (1/2)^2 = 3/4`. -/
example : hitFraction (({0, 1, 2} : Finset (Fin 6))) 2 = 3 / 4 := by
  rw [hitFraction_eq]
  norm_num

/-- Instantiation of the tail count: at least 2 of 3 draws from `Fin 4` in a
    one-element set: at most `C(3,2)·1²·4 = 12` of the 64 triples (the true
    number is `3·3 + 1 = 10`). -/
example : (tailTuples (({0} : Finset (Fin 4))) 3 2).card ≤ 12 := by
  have h := tailTuples_card_le (({0} : Finset (Fin 4))) 3 2
  simpa using h

/-- With no draws nothing can be hit: the hit fraction at `N = 0` is `0`. -/
example (S : Finset Bool) : hitFraction S 0 = 0 := by
  rw [hitFraction_eq]
  simp

/-- The `k = 1` tail is the hit event, so the two bounds agree there. -/
example : tailFraction (satisfiable 60 420) 200 1 = hitFraction (satisfiable 60 420) 200 := by
  unfold tailFraction hitFraction
  rw [tailTuples_one]

/-- The Markov-form bound at `k = 1, 2, 5`. -/
example : tailFraction (satisfiable 60 420) 200 1 ≤ sat3_expected_sat_count_n60_a70 / 1 := by
  simpa using popper_tail_le_markov_form 1 le_rfl
example : tailFraction (satisfiable 60 420) 200 2 ≤ sat3_expected_sat_count_n60_a70 / 2 := by
  simpa using popper_tail_le_markov_form 2 (by norm_num)
example : tailFraction (satisfiable 60 420) 200 5 < (1 / 1000) ^ 5 :=
  popper_tail_lt_pow 5 (by norm_num)

/-- Negative control: a reading of one satisfiable instance at α = 7 is outside
    the band. -/
example : (1 : ℝ) ∉ TestablePrediction.theoreticalBound (alpha := Sat3PopperCellTest) := by
  simpa using popper_band_excludes_any_sat 1 le_rfl

/-- Negative control: a reading of 45 at α = 5.5 is outside the tail band, and 44
    is inside it. -/
example : (45 : ℝ) ∉ TestablePrediction.theoreticalBound (alpha := Sat3TailBandN60A55Test) := by
  simpa using a55_tail_band_excludes 45 le_rfl
example : (44 : ℝ) ∈ TestablePrediction.theoreticalBound (alpha := Sat3TailBandN60A55Test) := by
  change (44 : ℝ) ∈ Set.Icc (0 : ℝ) 44
  norm_num

/-- Regression: the two registered measurements are the exact counts `0 ± 0`. -/
example : sat3_sat_count_n60_a70.value = 0 ∧ sat3_sat_count_n60_a70.uncertainty = 0 ∧
    sat3_sat_count_n60_a55.value = 0 ∧ sat3_sat_count_n60_a55.uncertainty = 0 :=
  ⟨rfl, rfl, rfl, rfl⟩

end PhysProof.SatPopperCell

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards
namespace PhysProof.SatPopperCell
assert_no_sorry hitCount
assert_no_sorry hitTuples
assert_no_sorry missTuples
assert_no_sorry missTuples_card
assert_no_sorry hitTuples_eq_compl
assert_no_sorry hitTuples_card
assert_no_sorry hitFraction
assert_no_sorry hitFraction_eq
assert_no_sorry one_sub_one_sub_pow_le
assert_no_sorry hitFraction_le
assert_no_sorry tailTuples
assert_no_sorry card_piFinset_ite
assert_no_sorry tailTuples_card_le
assert_no_sorry tailFraction
assert_no_sorry tailFraction_le
assert_no_sorry tailTuples_one
assert_no_sorry hitCount_eq_zero_iff
assert_no_sorry count_mem_popper_band_iff
assert_no_sorry popper_band_exit_iff
assert_no_sorry tail_band_exit_iff
assert_no_sorry satProb_eq_ratio
assert_no_sorry satProb_nonneg
assert_no_sorry hitFraction_satisfiable_eq
assert_no_sorry hitFraction_satisfiable_le
assert_no_sorry tailFraction_satisfiable_le
assert_no_sorry popper_hitFraction_eq
assert_no_sorry popper_hitFraction_le_first_moment
assert_no_sorry popper_hitFraction_lt
assert_no_sorry sat3_expected_sat_count_n60_a70_nonneg
assert_no_sorry popper_tail_le_pow
assert_no_sorry popper_tail_lt_pow
assert_no_sorry popper_tail_le_markov_form
assert_no_sorry sat3PopperCellTest_consistent
assert_no_sorry popper_band_exit_fraction_lt
assert_no_sorry popper_band_excludes_any_sat
assert_no_sorry choose_200_45_bound
assert_no_sorry a55_tailFraction_lt
assert_no_sorry sat3TailBandN60A55Test_consistent
assert_no_sorry a55_tail_band_exit_fraction_lt
assert_no_sorry a55_tail_band_excludes
assert_no_sorry bernoulli_needs_hypothesis
assert_no_sorry union_bound_strict_example
assert_no_sorry popper_level_1e4_not_certified
assert_no_sorry tail_band_43_not_certified
assert_no_sorry tail_bands_le_43_not_certified
assert_no_sorry a55_first_moment_k1_vacuous
assert_no_sorry sat_popper_cell_binomial_verdict
assert_pure_kernel hitCount
assert_pure_kernel hitTuples
assert_pure_kernel missTuples
assert_pure_kernel missTuples_card
assert_pure_kernel hitTuples_eq_compl
assert_pure_kernel hitTuples_card
assert_pure_kernel hitFraction
assert_pure_kernel hitFraction_eq
assert_pure_kernel one_sub_one_sub_pow_le
assert_pure_kernel hitFraction_le
assert_pure_kernel tailTuples
assert_pure_kernel card_piFinset_ite
assert_pure_kernel tailTuples_card_le
assert_pure_kernel tailFraction
assert_pure_kernel tailFraction_le
assert_pure_kernel tailTuples_one
assert_pure_kernel hitCount_eq_zero_iff
assert_pure_kernel count_mem_popper_band_iff
assert_pure_kernel popper_band_exit_iff
assert_pure_kernel tail_band_exit_iff
assert_pure_kernel satProb_eq_ratio
assert_pure_kernel satProb_nonneg
assert_pure_kernel hitFraction_satisfiable_eq
assert_pure_kernel hitFraction_satisfiable_le
assert_pure_kernel tailFraction_satisfiable_le
assert_pure_kernel popper_hitFraction_eq
assert_pure_kernel popper_hitFraction_le_first_moment
assert_pure_kernel popper_hitFraction_lt
assert_pure_kernel sat3_expected_sat_count_n60_a70_nonneg
assert_pure_kernel popper_tail_le_pow
assert_pure_kernel popper_tail_lt_pow
assert_pure_kernel popper_tail_le_markov_form
assert_pure_kernel sat3PopperCellTest_consistent
assert_pure_kernel popper_band_exit_fraction_lt
assert_pure_kernel popper_band_excludes_any_sat
assert_pure_kernel choose_200_45_bound
assert_pure_kernel a55_tailFraction_lt
assert_pure_kernel sat3TailBandN60A55Test_consistent
assert_pure_kernel a55_tail_band_exit_fraction_lt
assert_pure_kernel a55_tail_band_excludes
assert_pure_kernel bernoulli_needs_hypothesis
assert_pure_kernel union_bound_strict_example
assert_pure_kernel popper_level_1e4_not_certified
assert_pure_kernel tail_band_43_not_certified
assert_pure_kernel tail_bands_le_43_not_certified
assert_pure_kernel a55_first_moment_k1_vacuous
assert_pure_kernel sat_popper_cell_binomial_verdict
end PhysProof.SatPopperCell
-- ============================================================
