/- @dashboard
id: bounded_verification_asymmetry
label: Bounded Verification Asymmetry (the polynomial haystack)
phase: 10
difficulty: medium
blocks:
blockedBy: verification_asymmetry
witness_level: intended
domain: metamathematics
desc: The verification asymmetry of session 902 under a polynomial budget — P versus NP as the bounded form of the needle and the haystack. (i) Certificates of length k form a space of exactly 2^k strings (certificate_space_card, Fintype.card (List.Vector Bool k) = 2^k), so the haystack of a verifier-form problem is finite but exponential; (ii) the verifier-form witness condition "some u of length k with V (x ++ u) = true" is a search over that finite space (np_witness_iff_vector), and on a fixed certificate length it is decidable by inference — a finite conjunction over List.Vector Bool k whose Decidable instance is Fintype.decidableExistsFintype (decidableBoundedWitness), packaged with the cardinality as bounded_search_is_finite; (iii) every polynomial with natural coefficients is eventually strictly below 2^n (Polynomial.exists_lt_two_pow, through the in-house bound Polynomial.eval_le_mul_pow, p.eval n ≤ C (n+1)^d), so exhaustive search of the haystack is not polynomial; (iv) two growth functions that agree at every n ≤ N can still split polynomial from exponential (agree_below_not_determine_growth, witnesses f n = n^2 and g n = if n ≤ N then n^2 else 2^n), so finitely many timing data points — including the companion paper's own SAT experiment — fix neither side of P versus NP; (v) the unbounded asymmetry of session 902 (check computable, search uncomputable for every input) is reused verbatim as the floor under the bounded question (unbounded_verification_asymmetry, body PhysProof.Interpretability.verification_asymmetry). Zero sorrys, zero axioms.
relevance: Gödel's letter to von Neumann of 20 March 1956 asked how fast the number of steps needed to decide whether a formula has a proof of length n grows with n — the first statement of what became P versus NP. The halting problem is the unbounded limit of that question, and session 902 proved both halves of the unbounded asymmetry from Mathlib (verification_asymmetry). P versus NP is the same asymmetry under a polynomial budget: a certificate of length p(|x|) is cheap to check, and the space of candidates has exactly 2^{p(|x|)} members. Baker, Gill and Solovay (1975) showed that the diagonalization which settles the unbounded case relativizes — there are oracles A and B with P^A = NP^A and P^B ≠ NP^B — so no relativizing argument can settle the bounded one. That is why the bounded question is open, and why this module proves only the finite-data and haystack facts around it, never a separation.
diffRationale: Medium. The haystack count is a Mathlib one-liner (card_vector); the decidability is inferred rather than proved; the polynomial-versus-exponential bound needs an in-house lemma (Polynomial.eval_le_mul_pow, by Polynomial.induction_on') feeding Mathlib's tendsto_pow_const_div_const_pow_of_one_lt through a cast from ℝ back to ℕ, which is where the care goes; the non-determination theorem is a two-witness construction on top of it; the floor is one line of reuse. Zero sorrys, zero axioms.
ref: Arora & Barak, Computational Complexity: A Modern Approach (Cambridge, 2009) Ch. 2; Baker, Gill & Solovay, SIAM J. Comput. 4, 431 (1975); Gödel to von Neumann, 20 March 1956; Cook, Proc. 3rd ACM STOC, 151 (1971); Turing, Proc. LMS s2-42, 230 (1936); Hartmanis & Stearns, Trans. AMS 117, 285 (1965)
url: https://physproof.thisness.us/p-vs-np
links:
  - The Polynomial Haystack, Compiled (paper) | https://physproof.thisness.us/p-vs-np | paper
  - Baker, Gill & Solovay 1975, Relativizations of the P =? NP question | https://doi.org/10.1137/0204037 | paper
  - Arora & Barak 2009, Computational Complexity: A Modern Approach (book page) | https://theory.cs.princeton.edu/complexity/ | paper
  - The Extractable Fraction, Compiled (paper) | https://physproof.thisness.us/extractable-fraction | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-09-11
-/

/- NARRATIVE
Session 902's VerificationAsymmetry proved, from Mathlib's computability library,
that checking a step-bounded certificate is computable while deciding whether one
exists is not — the needle and the haystack in their absolute form. That is the
unbounded limit of a question Gödel put to von Neumann on 20 March 1956: how fast
does the number of steps needed to decide "has a proof of length n" grow with n?
Under a polynomial budget the same asymmetry is P versus NP (Cook 1971; Arora and
Barak 2009, Chapter 2). This module states what the bounded form has that the
unbounded form lacks — a finite haystack with an exponential count — and proves the
facts around the open question without touching the question itself.

THE HAYSTACK IS FINITE AND EXPONENTIAL (`certificate_space_card`). A certificate of
length k is a bit string, and there are exactly 2^k of them: Fintype.card
(List.Vector Bool k) = 2^k, a one-line consequence of Mathlib's card_vector. In the
Arora–Barak convention (Definition 2.1: L is in NP when some polynomial-time
verifier V and polynomial p satisfy x ∈ L iff some u of length exactly p(|x|) has
V(x, u) = 1, the pair read here as the plain concatenation x ++ u), the candidate
space for an input x therefore has size 2^{p(|x|)}: finite, so exhaustive search
terminates, and exponential, so exhaustive search is not polynomial.

THE SEARCH IS DECIDABLE BY INFERENCE (`np_witness_iff_vector`,
`decidableBoundedWitness`, `bounded_search_is_finite`). The verifier-form condition
"some u of length k with V (x ++ u) = true" is the same proposition as a search over
List.Vector Bool k (np_witness_iff_vector), and on a fixed length that search is a
finite conjunction: its Decidable instance is Fintype.decidableExistsFintype,
inferred rather than proved — the bounded cousin of session 902's
instDecidableFuelBoundedAgree, with certificate length in the role fuel played
there. The two facts are packaged as bounded_search_is_finite. This is the informal
content of NP ⊆ EXP, stated for a fixed certificate length rather than a machine
model: finite means decidable, and 2^k means the decision procedure is exponential
in the certificate length.

EVERY POLYNOMIAL LOSES TO 2^n (`Polynomial.eval_le_mul_pow`,
`Polynomial.exists_lt_two_pow`). For p : Polynomial ℕ there are C and d with
p.eval n ≤ C (n+1)^d for all n — an in-house lemma by Polynomial.induction_on', no
Mathlib counterpart was found — and then for every M some n > M has
p.eval n < 2^n, from Mathlib's tendsto_pow_const_div_const_pow_of_one_lt cast back
from ℝ to ℕ. This is why "just search the haystack" is not a proof that P = NP: the
exhaustive search runs in time about 2^{p(|x|)}, and no polynomial bound catches up.

FINITE DATA DOES NOT FIX GROWTH (`agree_below_not_determine_growth`). For every N
there are f, g : ℕ → ℕ that agree at every n ≤ N, with f bounded by a polynomial and
g exceeding every polynomial. The witnesses are disclosed: f n = n^2, and g n = n^2
for n ≤ N but 2^n beyond it. A timing table with N rows — including the SAT
experiment the companion paper runs on its own tooling — is consistent with a
polynomial continuation and with an exponential one; no finite experiment bears on
P versus NP. The theorem is the reason the paper reports its measurements as
measurements and not as evidence about the question.

THE FLOOR (`unbounded_verification_asymmetry`). Session 902's packaged asymmetry
(check computable, search uncomputable for every input) is restated here by reuse
— the body is PhysProof.Interpretability.verification_asymmetry — so that the
bounded question sits visibly on top of the unbounded answer. Baker, Gill and
Solovay (1975) is why the two levels do not collapse: the diagonalization that
settles the unbounded case relativizes, and there are oracles A and B with
P^A = NP^A and P^B ≠ NP^B, so no relativizing argument settles the bounded case.

Honest scope. (1) Nothing here proves P ≠ NP, proves P = NP, or shows that any
problem lies outside P; the module proves the finite-data and haystack facts around
the open question. (2) Polynomial time is not formalized: the verifier
V : List Bool → Bool is an arbitrary Boolean function, and "polynomial" enters only
through Polynomial ℕ as a growth bound on step counts, never through a machine
model — so this is the search structure of NP, not the class NP. (3) The certificate
convention is Arora–Barak Definition 2.1 — length exactly p(|x|), the pair (x, u)
read as the plain concatenation x ++ u — chosen because it makes the haystack a
List.Vector; the "at most p(|x|)" convention differs by a padding argument that is
not formalized. (4) Relativization (Baker–Gill–Solovay) is cited, not formalized;
oracle machines are absent from Mathlib and from this repository. (5) The reuse
theorem adds no content beyond session 902's; it is here so that this module's
dependence on the unbounded result is a theorem and not a remark.
-/

/- PLAIN
Session 902's haystack had no bottom: whether a needle existed at all was undecidable. This file adds the bottom and counts the hay. Under a polynomial budget the certificate you are asked to check has a fixed length k, so the haystack is a bag of exactly 2^k strings — finite, which is why brute force always finishes, and doubling with every extra bit, which is why brute force is hopeless. Checking one straw is still cheap. The open question, P versus NP, is whether there is a way to find the needle that does not amount to shaking out the whole bag; this file does not answer it, and instead proves two things about why the answer is hard to reach. First, no polynomial ever keeps up with 2^n: past some point the bag outgrows any polynomial budget. Second — the one that bites experiments — a table of timings, however long, can be matched by a polynomial curve and by an exponential curve that agree on every row and split just past the last one, so no finite test can tell the two apart. Underneath sits session 902's unbounded result, reused as the floor: with no budget at all, search is not merely slow but impossible.
confidence: 78
breaks: the bag of straws makes the search sound as if it must be exhaustive, but P versus NP asks whether a cleverer search exists and this file proves nothing about clever searches; "polynomial budget" here is a growth bound on a step count (Polynomial ℕ), not a machine model, so "cheap to check" is not formalized as polynomial time; and the floor theorem is a restatement of session 902, not a new result.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <text x="4" y="12" font-size="7" fill="var(--text3)" stroke="none">haystack</text>
  <text x="9" y="40" font-size="8" fill="var(--text3)" stroke="none">2^k</text>
  <rect x="4" y="46" width="32" height="28" rx="2" stroke="var(--text2)" stroke-width="2"/>
  <g stroke="var(--amber)">
    <path d="M8 70 L14 52"/>
    <path d="M12 72 L22 50"/>
    <path d="M18 72 L16 54"/>
    <path d="M24 72 L32 54"/>
    <path d="M28 70 L20 58"/>
    <path d="M10 60 L30 64"/>
    <path d="M14 66 L34 58"/>
  </g>
  <line x1="22" y1="66" x2="26" y2="56" stroke="var(--green)" stroke-width="2"/>
  <text x="46" y="9" font-size="7" fill="var(--text3)" stroke="none">data</text>
  <line x1="44" y1="72" x2="77" y2="72" stroke="var(--text3)"/>
  <line x1="44" y1="72" x2="44" y2="10" stroke="var(--text3)"/>
  <path d="M44 68 C50 66 56 63 60 60" stroke="var(--text2)" stroke-width="2"/>
  <path d="M60 60 C66 57 71 53 76 48" stroke="var(--green)" stroke-width="2"/>
  <path d="M60 60 C64 55 68 40 72 14" stroke="var(--red)" stroke-width="2"/>
  <line x1="60" y1="74" x2="60" y2="12" stroke="var(--text3)" stroke-dasharray="2 2"/>
  <text x="62" y="18" font-size="7" fill="var(--text3)" stroke="none">N</text>
</svg>
-/

/- REFERENCES
PAPER: Gödel, letter to von Neumann, 20 March 1956; in Gödel, Collected Works, vol. V (Oxford, 2003)
  "Asks how fast the number of steps needed to decide whether a formula has a proof of length n grows with n — the bounded form of the needle-and-haystack asymmetry, before P versus NP had a name. This module proves the facts around that question; the question itself is not formalized."

PAPER: Baker, Gill & Solovay, "Relativizations of the P =? NP question", SIAM J. Comput. 4, 431–442 (1975)
  url: https://doi.org/10.1137/0204037
  doi: 10.1137/0204037
  "Oracles A and B with P^A = NP^A and P^B ≠ NP^B: the diagonalization that settles the unbounded case (`unbounded_verification_asymmetry`) relativizes and therefore cannot settle the bounded one. Cited, not formalized."

TEXTBOOK: Arora & Barak, "Computational Complexity: A Modern Approach", Cambridge University Press (2009), ISBN 978-0-521-42426-4, Chapter 2
  url: https://theory.cs.princeton.edu/complexity/
  "Definition 2.1 (NP): x ∈ L iff some certificate u of length exactly p(|x|) satisfies M(x, u) = 1 — the certificate convention behind `np_witness_iff_vector` and `certificate_space_card`; Chapter 2's NP ⊆ EXP is the informal reading of `bounded_search_is_finite`."

PAPER: Cook, "The complexity of theorem-proving procedures", Proc. 3rd ACM Symposium on Theory of Computing, 151–158 (1971)
  url: https://doi.org/10.1145/800157.805047
  doi: 10.1145/800157.805047
  "SAT is NP-complete and P versus NP is posed; the SAT experiment in the companion paper is the kind of instance `agree_below_not_determine_growth` says cannot bear on the question."

PAPER: Turing, "On computable numbers, with an application to the Entscheidungsproblem", Proc. London Math. Soc. s2-42, 230–265 (1936)
  url: https://doi.org/10.1112/plms/s2-42.1.230
  doi: 10.1112/plms/s2-42.1.230
  "The halting problem — the unbounded limit beneath the bounded question, reused here as `unbounded_verification_asymmetry` from session 902."

PAPER: Hartmanis & Stearns, "On the computational complexity of algorithms", Trans. Amer. Math. Soc. 117, 285–306 (1965)
  url: https://doi.org/10.1090/S0002-9947-1965-0170805-7
  doi: 10.1090/S0002-9947-1965-0170805-7
  "Time complexity classes and the time hierarchy: the reason `Polynomial.exists_lt_two_pow` has the shape it has — growth rates, not single timings, separate classes — and the origin of the vocabulary `agree_below_not_determine_growth` speaks in."
-/

import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Analysis.SpecificLimits.Normed
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel
import PhysProof.Foundations.Interpretability.VerificationAsymmetry

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

/-!
# PhysProof.Foundations.Complexity.BoundedVerificationAsymmetry

The polynomial haystack: session 902's verification asymmetry
(`PhysProof.Foundations.Interpretability.VerificationAsymmetry`) under a
polynomial budget. Companion paper: *The Polynomial Haystack, Compiled*
(`/p-vs-np`, session 904), the fourteenth companion paper.

Setting: verifiers `V : List Bool → Bool`, certificates `u : List.Vector Bool k`
read by plain concatenation `x ++ u.1` (Arora–Barak Definition 2.1: certificate
length exactly `p(|x|)`), growth bounds `p : Polynomial ℕ`, and Mathlib's
`Nat.Partrec.Code` for the reused unbounded floor.

## Main definitions

- `decidableBoundedWitness V k x` : the `Decidable` instance for
  `∃ u : List.Vector Bool k, V (x ++ u.1) = true`, inferred from
  `Fintype.decidableExistsFintype`

## Main results

| Theorem | Reading |
|---|---|
| `certificate_space_card` | `Fintype.card (List.Vector Bool k) = 2 ^ k`: the haystack is finite and exponential |
| `np_witness_iff_vector` | the verifier-form witness condition is a search over `List.Vector Bool k` |
| `bounded_search_is_finite` | the pair: search over the finite space ∧ its size is `2 ^ k` |
| `Polynomial.eval_le_mul_pow` | `p.eval n ≤ C * (n + 1) ^ d` for some `C d` (in-house helper) |
| `Polynomial.exists_lt_two_pow` | for every `M` some `n > M` has `p.eval n < 2 ^ n`: no polynomial keeps up with the haystack |
| `agree_below_not_determine_growth` | two growth functions agreeing at every `n ≤ N` can still split polynomial from exponential |
| `unbounded_verification_asymmetry` | session 902's (check computable) ∧ (search uncomputable, ∀ n), reused as the floor |

## What is not claimed

Nothing here proves `P ≠ NP`, proves `P = NP`, or shows that any problem lies
outside `P`. Polynomial time is not formalized — `V` is an arbitrary Boolean
function and "polynomial" enters only as a growth bound through `Polynomial ℕ`,
never through a machine model — so the module carries the search *structure* of
NP, not the class. Relativization (Baker–Gill–Solovay 1975) is cited, not
formalized. The certificate convention is Arora–Barak Definition 2.1 (length
exactly `p(|x|)`, plain concatenation); the "at most `p(|x|)`" convention differs
by a padding argument that is not formalized.
-/

namespace PhysProof.Complexity

open Filter Topology

/-! ## The haystack: finite and exponential -/

/-- **The haystack is finite and exponential.** A certificate of length `k` is a
    bit string, and there are exactly `2 ^ k` of them:
    `Fintype.card (List.Vector Bool k) = 2 ^ k` (Mathlib's `card_vector` at
    `Fintype.card Bool = 2`). In the Arora–Barak convention (Definition 2.1) a
    verifier for `L ∈ NP` reads certificates of length exactly `p(|x|)`, so the
    candidate space for an input `x` has `2 ^ p(|x|)` members: finite, so
    exhaustive search terminates; exponential, so exhaustive search is not a
    polynomial-time algorithm. This is the count session 902's unbounded haystack
    (`PhysProof.Interpretability.certificate_search_uncomputable`) did not have. -/
theorem certificate_space_card (k : ℕ) : Fintype.card (List.Vector Bool k) = 2 ^ k := by
  simp [card_vector]

/-! ## The search: decidable by inference -/

/-- **The verifier-form witness condition is a search over the finite space.** For
    a verifier `V : List Bool → Bool`, a certificate length `k`, and an input `x`,
    the Arora–Barak condition "some `u` of length `k` has `V (x ++ u) = true`" (the
    pair `(x, u)` read as the plain concatenation `x ++ u`) is the same proposition
    as "some `u : List.Vector Bool k` has `V (x ++ u.1) = true`". The right-hand
    side quantifies over the `Fintype` counted by `certificate_space_card`, which
    is what makes it decidable (`decidableBoundedWitness`). No polynomial-time
    bound on `V` is assumed — `V` is an arbitrary Boolean function — so this is
    the search structure of NP, not the class NP. -/
theorem np_witness_iff_vector (V : List Bool → Bool) (k : ℕ) (x : List Bool) :
    (∃ u : List Bool, u.length = k ∧ V (x ++ u) = true) ↔
      ∃ u : List.Vector Bool k, V (x ++ u.1) = true := by
  constructor
  · rintro ⟨u, hu, hV⟩
    exact ⟨⟨u, hu⟩, hV⟩
  · rintro ⟨⟨u, hu⟩, hV⟩
    exact ⟨u, hu, hV⟩

/-- **Bounded search is decidable by inference.** On a fixed certificate length
    `k` the witness condition is a finite conjunction over `List.Vector Bool k`,
    so its `Decidable` instance is `Fintype.decidableExistsFintype` — inferred,
    not proved. This is the bounded cousin of session 902's
    `instDecidableFuelBoundedAgree` (`PhysProof.Interpretability`): there the
    finite budget was fuel, here it is certificate length. The instance is an
    exhaustive search of `2 ^ k` candidates, which is the informal content of
    NP ⊆ EXP; whether a search that is not exhaustive exists is P versus NP and
    is not touched here. (Decidability is data, so it is an instance, not a
    theorem.) -/
instance decidableBoundedWitness (V : List Bool → Bool) (k : ℕ) (x : List Bool) :
    Decidable (∃ u : List.Vector Bool k, V (x ++ u.1) = true) :=
  Fintype.decidableExistsFintype

/-- **The packaged bounded search.** The witness condition is a search over
    `List.Vector Bool k` (`np_witness_iff_vector`), and that space has exactly
    `2 ^ k` members (`certificate_space_card`). Together with
    `decidableBoundedWitness` this is the bounded half of the asymmetry: a
    certificate of fixed length is cheap to check, and the space it lives in is
    finite — and exponential. Body: the pair of the two theorems. -/
theorem bounded_search_is_finite (V : List Bool → Bool) (k : ℕ) (x : List Bool) :
    ((∃ u : List Bool, u.length = k ∧ V (x ++ u) = true) ↔
      ∃ u : List.Vector Bool k, V (x ++ u.1) = true) ∧
    Fintype.card (List.Vector Bool k) = 2 ^ k :=
  ⟨np_witness_iff_vector V k x, certificate_space_card k⟩

/-! ## Polynomial versus exponential -/

/-- **A polynomial with natural coefficients is bounded by `C * (n + 1) ^ d`.**
    For every `p : Polynomial ℕ` there are `C d : ℕ` with
    `p.eval n ≤ C * (n + 1) ^ d` for all `n`, by `Polynomial.induction_on'`: a
    monomial `c • X ^ d` gives `C = c`, and a sum takes `C₁ + C₂` at the larger
    degree. In-house helper (no Mathlib counterpart was found); the `n + 1` rather
    than `n` keeps the bound true at `n = 0`. Feeds `Polynomial.exists_lt_two_pow`. -/
theorem Polynomial.eval_le_mul_pow (p : Polynomial ℕ) :
    ∃ C d : ℕ, ∀ n, p.eval n ≤ C * (n + 1) ^ d := by
  induction p using Polynomial.induction_on' with
  | add p q hp hq =>
    obtain ⟨C₁, d₁, h₁⟩ := hp
    obtain ⟨C₂, d₂, h₂⟩ := hq
    refine ⟨C₁ + C₂, max d₁ d₂, fun n => ?_⟩
    rw [Polynomial.eval_add, add_mul]
    have e1 : (n + 1) ^ d₁ ≤ (n + 1) ^ max d₁ d₂ :=
      Nat.pow_le_pow_right (Nat.succ_pos n) (le_max_left _ _)
    have e2 : (n + 1) ^ d₂ ≤ (n + 1) ^ max d₁ d₂ :=
      Nat.pow_le_pow_right (Nat.succ_pos n) (le_max_right _ _)
    calc p.eval n + q.eval n ≤ C₁ * (n + 1) ^ d₁ + C₂ * (n + 1) ^ d₂ :=
          Nat.add_le_add (h₁ n) (h₂ n)
      _ ≤ C₁ * (n + 1) ^ max d₁ d₂ + C₂ * (n + 1) ^ max d₁ d₂ :=
          Nat.add_le_add (Nat.mul_le_mul_left _ e1) (Nat.mul_le_mul_left _ e2)
  | monomial d c =>
    refine ⟨c, d, fun n => ?_⟩
    rw [Polynomial.eval_monomial]
    exact Nat.mul_le_mul_left _ (Nat.pow_le_pow_left (Nat.le_succ n) d)

/-- **Every polynomial is eventually strictly below `2 ^ n`.** For every
    `p : Polynomial ℕ` and threshold `M` there is `n > M` with `p.eval n < 2 ^ n`.
    Proof: bound `p` by `C * (n + 1) ^ d ≤ C * 2 ^ d * n ^ d`
    (`Polynomial.eval_le_mul_pow`), and use Mathlib's
    `tendsto_pow_const_div_const_pow_of_one_lt` — `n ^ d / 2 ^ n → 0` in `ℝ` — to
    pick `n` past `M` with `(C * 2 ^ d + 1) * n ^ d < 2 ^ n`, cast back to `ℕ`.
    This is why "search the whole haystack" (`decidableBoundedWitness`) is not a
    polynomial-time algorithm: its cost is about `2 ^ k`, and no polynomial catches
    up (Hartmanis–Stearns 1965 is where growth rates, not single timings, became
    the currency). In-house; no Mathlib counterpart was found. -/
theorem Polynomial.exists_lt_two_pow (p : Polynomial ℕ) (M : ℕ) :
    ∃ n, M < n ∧ p.eval n < 2 ^ n := by
  obtain ⟨C, d, hCd⟩ := Polynomial.eval_le_mul_pow p
  have hlim := tendsto_pow_const_div_const_pow_of_one_lt d (one_lt_two : (1 : ℝ) < 2)
  have hε : (0 : ℝ) < 1 / ((C : ℝ) * 2 ^ d + 1) := by positivity
  have hev : ∀ᶠ n : ℕ in atTop, (n : ℝ) ^ d / 2 ^ n < 1 / ((C : ℝ) * 2 ^ d + 1) :=
    hlim.eventually (gt_mem_nhds hε)
  obtain ⟨n, ⟨hn1, hn2⟩, hn3⟩ :=
    ((hev.and (Filter.eventually_gt_atTop M)).and (Filter.eventually_ge_atTop 1)).exists
  refine ⟨n, hn2, lt_of_le_of_lt (hCd n) ?_⟩
  have h2 : (n + 1) ^ d ≤ 2 ^ d * n ^ d := by
    rw [← mul_pow]
    exact Nat.pow_le_pow_left (by omega) d
  have h3 : (C * 2 ^ d + 1) * n ^ d < 2 ^ n := by
    have hpos : (0 : ℝ) < 2 ^ n := by positivity
    rw [div_lt_div_iff₀ hpos (by positivity), one_mul] at hn1
    have : (((C * 2 ^ d + 1) * n ^ d : ℕ) : ℝ) < ((2 ^ n : ℕ) : ℝ) := by
      push_cast
      linarith
    exact_mod_cast this
  calc C * (n + 1) ^ d ≤ C * (2 ^ d * n ^ d) := Nat.mul_le_mul_left _ h2
    _ = C * 2 ^ d * n ^ d := by ring
    _ ≤ (C * 2 ^ d + 1) * n ^ d := Nat.mul_le_mul_right _ (Nat.le_succ _)
    _ < 2 ^ n := h3

/-! ## Finite data does not fix growth -/

/-- **Finitely many agreeing data points fix neither polynomial nor exponential
    growth.** For every `N` there are `f g : ℕ → ℕ` that agree at every `n ≤ N`,
    with `f` bounded by a polynomial and `g` exceeding every polynomial. The
    witnesses are disclosed: `f n = n ^ 2` and
    `g n = if n ≤ N then n ^ 2 else 2 ^ n`; `f ≤ X ^ 2` everywhere, and for any
    `p` the point `n > N` supplied by `Polynomial.exists_lt_two_pow p N` has
    `p.eval n < 2 ^ n = g n`.

    Consequence: a timing table with `N` rows — including the SAT experiment the
    companion paper runs on its own tooling — is consistent with a polynomial
    continuation and with an exponential one, so no finite experiment bears on
    P versus NP. The theorem is the reason the paper reports its measurements as
    measurements, not as evidence about the question. -/
theorem agree_below_not_determine_growth (N : ℕ) :
    ∃ f g : ℕ → ℕ, (∀ n ≤ N, f n = g n) ∧
      (∃ p : Polynomial ℕ, ∀ n, f n ≤ p.eval n) ∧
      ∀ p : Polynomial ℕ, ∃ n, p.eval n < g n := by
  refine ⟨fun n => n ^ 2, fun n => if n ≤ N then n ^ 2 else 2 ^ n, ?_, ⟨Polynomial.X ^ 2, ?_⟩, ?_⟩
  · intro n hn
    simp [hn]
  · intro n
    simp
  · intro p
    obtain ⟨n, hn, hlt⟩ := Polynomial.exists_lt_two_pow p N
    refine ⟨n, ?_⟩
    simp only [not_le.mpr hn, if_false]
    exact hlt

/-! ## The floor: the unbounded asymmetry, reused -/

/-- **The unbounded asymmetry of session 902, restated here as the floor under the
    bounded question.** Checking a step-bounded certificate is computable;
    deciding whether one exists is not, for every input. Body:
    `PhysProof.Interpretability.verification_asymmetry` — reused, not re-proved,
    so that this module's dependence on the unbounded result is a theorem and not
    a remark. Baker, Gill and Solovay (1975) is why the two levels do not
    collapse: the diagonalization behind this theorem relativizes, and there are
    oracles `A` and `B` with `P^A = NP^A` and `P^B ≠ NP^B`, so no relativizing
    argument settles the bounded case. -/
theorem unbounded_verification_asymmetry :
    Computable (fun p : (ℕ × Nat.Partrec.Code) × ℕ => Nat.Partrec.Code.evaln p.1.1 p.1.2 p.2) ∧
    ∀ n, ¬ ComputablePred (fun c : Nat.Partrec.Code => (Nat.Partrec.Code.eval c n).Dom) :=
  PhysProof.Interpretability.verification_asymmetry

/-! ## Axiom trace -/

-- @audit type:axiom-trace axioms:propext,Quot.sound,Classical.choice
#print axioms certificate_space_card
-- @audit type:axiom-trace axioms:propext,Quot.sound,Classical.choice
#print axioms bounded_search_is_finite
-- @audit type:axiom-trace axioms:propext,Quot.sound,Classical.choice
#print axioms Polynomial.exists_lt_two_pow
-- @audit type:axiom-trace axioms:propext,Quot.sound,Classical.choice
#print axioms agree_below_not_determine_growth
-- @audit type:axiom-trace axioms:propext,Quot.sound,Classical.choice
#print axioms unbounded_verification_asymmetry

/-! ## Inline tests (CLAUDE.md principle 6) -/

#check (certificate_space_card)
#check (np_witness_iff_vector)
#check (decidableBoundedWitness)
#check (bounded_search_is_finite)
#check (Polynomial.eval_le_mul_pow)
#check (Polynomial.exists_lt_two_pow)
#check (agree_below_not_determine_growth)
#check (unbounded_verification_asymmetry)

/-- Three certificate bits: eight candidates. -/
example : Fintype.card (List.Vector Bool 3) = 8 := certificate_space_card 3

/-- Ten bits: 1024 candidates — the haystack doubles with every bit. -/
example : (2 : ℕ) ^ 10 = 1024 := by norm_num

/-- A bounded search that depends on the instance: with `x = [true]` the verifier
    `l == [true, false, true]` has the length-2 certificate `[false, true]`. The
    `Decidable` instance is passed explicitly as `decidableBoundedWitness`, and
    `decide` runs the exhaustive search it carries over the four candidates. -/
example : ∃ u : List.Vector Bool 2,
    (fun l : List Bool => l == [true, false, true]) ([true] ++ u.1) = true :=
  @of_decide_eq_true _
    (decidableBoundedWitness (fun l : List Bool => l == [true, false, true]) 2 [true])
    (by decide)

/-- The same witness, exhibited rather than searched for. -/
example : ∃ u : List.Vector Bool 2,
    (fun l : List Bool => l == [true, false, true]) ([true] ++ u.1) = true :=
  ⟨⟨[false, true], rfl⟩, rfl⟩

/-- Negative control: change the instance to `x = [false]` and no length-2
    certificate exists — the same exhaustive search fails on all four. -/
example : ¬ ∃ u : List.Vector Bool 2,
    (fun l : List Bool => l == [true, false, true]) ([false] ++ u.1) = true :=
  @of_decide_eq_false _
    (decidableBoundedWitness (fun l : List Bool => l == [true, false, true]) 2 [false])
    (by decide)

/-- Small `n` favours the polynomial: `3 ^ 2 = 9 > 8 = 2 ^ 3`. Finitely many rows
    of a timing table cannot separate the two (`agree_below_not_determine_growth`). -/
example : ¬ ((3 : ℕ) ^ 2 < 2 ^ 3) := by decide

/-- From `n = 5` on, `2 ^ n` wins: `25 < 32`. -/
example : (5 : ℕ) ^ 2 < 2 ^ 5 := by norm_num

/-- The polynomial `X ^ 2` evaluated at `5`, against `2 ^ 5`. -/
example : (Polynomial.X ^ 2 : Polynomial ℕ).eval 5 < 2 ^ 5 := by simp

/-- `Polynomial.exists_lt_two_pow` on a concrete polynomial and threshold. -/
example : ∃ n, 10 < n ∧ (Polynomial.X ^ 2 : Polynomial ℕ).eval n < 2 ^ n :=
  Polynomial.exists_lt_two_pow _ 10

/-- The disclosed witnesses of `agree_below_not_determine_growth` at `N = 3`
    agree at `n = 3` (`9 = 9`) … -/
example : (fun n : ℕ => if n ≤ 3 then n ^ 2 else 2 ^ n) 3 = 9 := by decide

/-- … and split at `n = 5` (`25` for `f`, `32` for `g`). -/
example : (fun n : ℕ => if n ≤ 3 then n ^ 2 else 2 ^ n) 5 = 32 := by decide

/-- The floor, on a needle: `zero` halts on `0`, certified with fuel `1` —
    session 902's `certificate_iff_halts`, reachable through this module's import. -/
example : (Nat.Partrec.Code.eval Nat.Partrec.Code.zero 0).Dom :=
  (PhysProof.Interpretability.certificate_iff_halts _ _).mpr
    ⟨1, 0, by simp [Nat.Partrec.Code.evaln]⟩

end PhysProof.Complexity

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards
namespace PhysProof.Complexity
assert_no_sorry certificate_space_card
assert_no_sorry np_witness_iff_vector
assert_no_sorry decidableBoundedWitness
assert_no_sorry bounded_search_is_finite
assert_no_sorry Polynomial.eval_le_mul_pow
assert_no_sorry Polynomial.exists_lt_two_pow
assert_no_sorry agree_below_not_determine_growth
assert_no_sorry unbounded_verification_asymmetry
assert_pure_kernel certificate_space_card
assert_pure_kernel np_witness_iff_vector
assert_pure_kernel decidableBoundedWitness
assert_pure_kernel bounded_search_is_finite
assert_pure_kernel Polynomial.eval_le_mul_pow
assert_pure_kernel Polynomial.exists_lt_two_pow
assert_pure_kernel agree_below_not_determine_growth
assert_pure_kernel unbounded_verification_asymmetry
end PhysProof.Complexity
-- ============================================================
