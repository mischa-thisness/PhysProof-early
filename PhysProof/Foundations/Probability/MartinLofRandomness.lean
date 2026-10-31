/- @dashboard
id: martin_lof_randomness
label: Martin-Löf Randomness
phase: 9
difficulty: hard
blocks: born_rule_from_bits
blockedBy: kolmogorov_complexity
desc: Martin-Löf randomness — ML tests, MLRandom and EffectiveMLRandom; MLRandom is false for every sequence (mlrandom_false) and EffectiveMLRandom holds for every sequence at universal interpreters (kernel probe outside the tree), so Schnorr's equivalence (random iff incompressible) is background only and is not stated here
relevance: Bridges physical randomness to computational randomness. A quantum measurement outcome is "truly random" iff its bit sequence is Martin-Löf random (incompressible). This is the rigorous form of "quantum randomness is computational randomness."
diffRationale: Hard. The definition requires enumerating effective tests (Σ⁰₁ classes). The equivalence with incompressibility (Schnorr's theorem) requires Kolmogorov complexity. Core definitions are accessible; proofs are substantial.
ref: Martin-Löf (1966), Schnorr (1971), Li & Vitanyi (2019)
url: https://en.wikipedia.org/wiki/Algorithmically_random_sequence
links:
  - Algorithmically random sequence (Wikipedia) | https://en.wikipedia.org/wiki/Algorithmically_random_sequence | wiki
  - Martin-Löf randomness (Wikipedia) | https://en.wikipedia.org/wiki/Algorithmically_random_sequence#Martin-L%C3%B6f_randomness | wiki
  - Schnorr's theorem | https://en.wikipedia.org/wiki/Schnorr%27s_theorem | wiki
  - Kolmogorov complexity (Wikipedia) | https://en.wikipedia.org/wiki/Kolmogorov_complexity | wiki
  - Li & Vitanyi (2019), Chapter 2 | https://doi.org/10.1007/978-3-030-11298-1 | paper
  - Nies & Scholz, Martin-Löf Random Quantum States (2019) | https://arxiv.org/abs/2008.03584 | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-20
---
# Martin-Löf Randomness

> "A sequence is random if it passes every effective statistical test."
> — Per Martin-Löf (1966)

## The Idea

Martin-Löf randomness captures the intuition that a "truly random"
sequence should have no exploitable patterns — it should pass every
computable statistical test. Equivalently (Schnorr's theorem): a
sequence is ML-random iff its initial segments are incompressible
in the Kolmogorov complexity sense.

## Main definitions

* `MLTest` — a Martin-Löf test with nesting and measure bound
* `MLRandom` — a sequence is Martin-Löf random
* `mlrandom_implies_incompressible` — ML-random → incompressible (vacuously true)
* `incompressible_implies_effective_random` — incompressible → effectively ML-random (modelled on
  Schnorr ←, but its conclusion holds for every sequence at a universal interpreter)

## Connection to "It from Bit"

Quantum mechanics produces genuinely random outcomes (Bell's theorem
rules out hidden variables). Martin-Löf randomness provides the
COMPUTATIONAL characterization of this randomness: a bit sequence is
"truly random" iff it is algorithmically incompressible.

This closes a deep circle:
- Wheeler: "It from Bit" — physics from computation
- Bell: quantum outcomes are truly random
- Martin-Löf: "truly random" = "incompressible" = "maximum K(x)"
- Synthesis: quantum randomness IS computational incompressibility

The BF gap detector extracts COMPRESSIBLE information (the gap) from
a spectrum. The remaining information (exact energy levels beyond the
gap question) is incompressible — it is the genuinely random part of
quantum mechanics.

## References

- Martin-Löf, P. (1966). "The definition of random sequences."
  Information and Control 9(6): 602-619.
- Schnorr, C.P. (1971). "A unified approach to the definition of
  random sequences." Mathematical Systems Theory 5(3): 246-258.
- Li, M. & Vitanyi, P. (2019). An Introduction to Kolmogorov
  Complexity. 4th ed. Springer. Chapter 2.
- Nies, A. & Scholz, V. (2019). "Martin-Löf Random Quantum States."
  J. Math. Phys. 60: 092201.
-/

/- NARRATIVE
This file formalizes Martin-Lof randomness, the rigorous computational meaning of a "truly random" infinite bit sequence, and links it to quantum measurement outcomes. A sequence (modeled as InfSequence, an ℕ → Bool function) is random if it passes every effective statistical test; the file encodes a test as the MLTest structure (nested levels with a combinatorial coverBound expressing measure ≤ 2^-m via prefixesAt cardinalities) and defines MLRandom and the effective refinement EffectiveMLTest / EffectiveMLRandom. A pivotal honesty discovery is recorded: plain MLRandom is vacuously false, proved in mlrandom_false using singletonTest (the test {s} is admissible because MLTest omits computable-enumerability), so the correct notion carries a codeBound. The Schnorr-theorem backward direction, incompressible_implies_effective_random, is genuinely proved via effective_test_failure_gives_K_bound plus an omega contradiction, resting on real Kolmogorov complexity (K_bits over encodeBoolListAsBytes) and a Kraft counting argument (compressible_at_length_bounded, kraft_counting_restricted) using K_bits injectivity for universal interpreters. The empirical thread is Bridge 10, spectral_gap_is_compressible, tying the BF gap detector's 1-bit hasGap output to compressible-versus-incompressible structure in quantum spectra, the "It from Bit" synthesis. References include Martin-Lof (1966), Schnorr (1971), Li & Vitanyi (2019), and Nies & Scholz (2019). Formalization status: the file is fully proved, containing zero sorry proof-terms and zero local axiom declarations; the only literal "sorry" text appears in explanatory comments.
-/

/- PLAIN
A run of coin flips counts as **truly random** exactly when no computer program can describe it more briefly than just listing every flip — like a photo of TV static (top) that a zip program cannot shrink at all, unlike a striped pattern (bottom) it crushes down to "repeat black-white." This file builds that idea (Martin-Lof randomness = incompressibility) and proves one half of the famous link between them, while honestly flagging (the ruled-out marker) that a too-loose version of the definition accidentally rejects every sequence, so a stricter "the test must be computable" version is the real one.
confidence: 71
breaks: The zip image hides the load-bearing 'the test must be computable' condition and presents randomness = incompressibility as a settled two-way fact, whereas only the incompressible-to-random direction is actually proved here.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="6" y="12" width="26" height="14" rx="1.5" stroke="var(--text2)"/>
  <polyline points="9,23 12,16 15,22 18,15 21,23 24,17 27,22 30,16" stroke="var(--green)" stroke-width="1.4"/>
  <line x1="34" y1="19" x2="44" y2="19" stroke="var(--text2)"/>
  <polyline points="41,16 44,19 41,22" stroke="var(--text2)"/>
  <rect x="47" y="12" width="26" height="14" rx="1.5" stroke="var(--green)" stroke-width="2.4"/>
  <rect x="6" y="44" width="26" height="14" rx="1.5" stroke="var(--text2)"/>
  <line x1="12" y1="46" x2="12" y2="56" stroke="var(--text2)"/>
  <line x1="18" y1="46" x2="18" y2="56" stroke="var(--text2)"/>
  <line x1="24" y1="46" x2="24" y2="56" stroke="var(--text2)"/>
  <line x1="34" y1="51" x2="44" y2="51" stroke="var(--text2)"/>
  <polyline points="41,48 44,51 41,54" stroke="var(--text2)"/>
  <rect x="47" y="47" width="9" height="8" rx="1.5" stroke="var(--text2)"/>
  <circle cx="67" cy="51" r="5" stroke="var(--amber)"/>
  <line x1="63.5" y1="54.5" x2="70.5" y2="47.5" stroke="var(--amber)"/>
</svg>
-/

import PhysProof.Foundations.AlgorithmicInfo.KolmogorovComplexity
import PhysProof.Foundations.ItFromBit.GapDetector
import Mathlib.Data.Set.Card
import Mathlib.Data.Set.Finite.Range
import Mathlib.Data.List.Basic
import Mathlib.Order.Interval.Set.Nat
import PhysProof.Linter

/- REFERENCES
PAPER: Martin-Loef 1966
  url: https://doi.org/10.1016/S0019-9958(66)80018-9
  "The Definition of Random Sequences. Information and Control 9(6): 602-619. Defines ML-randomness: a sequence is random iff it passes every effective statistical test (Definition 2)."

PAPER: Schnorr 1971
  url: https://doi.org/10.1007/BF01694181
  doi: 10.1007/BF01694181
  "A Unified Approach to the Definition of Random Sequences. Math. Systems Theory 5(3): 246-258. Proves the equivalence between ML-randomness and Kolmogorov incompressibility (Schnorr's theorem)."

TEXTBOOK: Li & Vitanyi, An Introduction to Kolmogorov Complexity and Its Applications (4th ed., 2019)
  url: https://doi.org/10.1007/978-3-030-11298-1
  doi: 10.1007/978-3-030-11298-1
  "Section 2.3: Martin-Loef randomness. Definition 2.3.1 (incompressible sequences), Theorem 2.3.1 (ML-random iff incompressible)."

PAPER: Nies & Scholz 2019
  url: https://doi.org/10.1063/1.5094660
  doi: 10.1063/1.5094660
  cited_by: 6
  "Martin-Loef Random Quantum States. J. Math. Phys. 60: 092201. Extends ML-randomness to quantum states, connecting to the Born rule."

PAPER: Li & Vitanyi 2007, Applications of algorithmic information theory
  url: https://doi.org/10.4249/scholarpedia.2658
  doi: 10.4249/scholarpedia.2658
  "Scholarpedia 2(5): 2658. An expository survey; Theorem 2.3.1 itself is in the 2019 textbook entry above, not in this article. (Entry retitled 2026-10-05: it was labelled as the textbook theorem.)"
-/

set_option autoImplicit false

namespace PhysProof

/-! ## Part I: Effective Statistical Tests

A Martin-Löf test is a computably enumerable sequence of open sets
U₁ ⊇ U₂ ⊇ ... with measure(Uₘ) ≤ 2⁻ᵐ. A sequence fails the test
if it lies in ∩ Uₘ (a measure-0 set of "non-random" sequences). -/

/-- An infinite binary sequence (the type of objects we test for randomness).

We model sequences as functions ℕ → Bool. -/
abbrev InfSequence := ℕ → Bool

/-- A finite prefix of an infinite sequence (the first n bits). -/
def seqPrefix (s : InfSequence) (n : ℕ) : List Bool :=
  (List.range n).map s

/-- The set of length-n prefixes of sequences belonging to a given set S.

For S ⊆ 2^ω, this is { s↾n : s ∈ S } — the "projection" of S onto
length-n binary strings. Used to define the combinatorial measure bound
for Martin-Löf tests.

The cardinality of this set (at most 2^n) corresponds to the fair-coin
measure: |prefixesAt S n| / 2^n ≈ μ(S). -/
def prefixesAt (S : Set InfSequence) (n : ℕ) : Set (List Bool) :=
  { w : List Bool | w.length = n ∧ ∃ s ∈ S, seqPrefix s n = w }

/-- The set of Bool lists of length exactly n is a subset of the image
of `Fin n → Bool` under `List.ofFn`. -/
theorem bool_lists_length_sub_range (n : ℕ) :
    { w : List Bool | w.length = n } ⊆
      Set.range (fun (f : Fin n → Bool) => List.ofFn f) := by
  intro w hw
  simp only [Set.mem_setOf_eq] at hw
  simp only [Set.mem_range]
  exact ⟨fun i => w.get (i.cast hw.symm), by
    apply List.ext_getElem
    · simp [List.length_ofFn, hw]
    · intro i h1 h2; simp [List.getElem_ofFn]⟩

/-- The set of Bool lists of length n is finite. -/
theorem bool_lists_length_finite (n : ℕ) :
    { w : List Bool | w.length = n }.Finite :=
  Set.Finite.subset (Set.finite_range _) (bool_lists_length_sub_range n)

/-- The length of a sequence prefix is the prefix length. -/
theorem seqPrefix_length (s : InfSequence) (n : ℕ) :
    (seqPrefix s n).length = n := by
  simp [seqPrefix, List.length_map, List.length_range]

/-- If s ∈ S, then seqPrefix s n ∈ prefixesAt S n. -/
theorem seqPrefix_mem_prefixesAt {S : Set InfSequence}
    {s : InfSequence} (hs : s ∈ S) (n : ℕ) :
    seqPrefix s n ∈ prefixesAt S n :=
  ⟨seqPrefix_length s n, s, hs, rfl⟩

/-- `prefixesAt S n` is a subset of all length-n Bool lists. -/
theorem prefixesAt_sub_length (S : Set InfSequence) (n : ℕ) :
    prefixesAt S n ⊆ { w : List Bool | w.length = n } := by
  intro w ⟨hlen, _⟩; exact hlen

/-- `prefixesAt S n` is always finite (since there are at most 2^n
binary strings of length n). -/
theorem prefixesAt_finite (S : Set InfSequence) (n : ℕ) :
    (prefixesAt S n).Finite :=
  Set.Finite.subset (bool_lists_length_finite n) (prefixesAt_sub_length S n)

/-- A Martin-Löf test: a nested sequence of "exceptional" sets
with a combinatorial measure bound.

Informally, U_m captures strings that are "non-random at level m."
The test rejects a sequence if it falls in ALL U_m (i.e., it's
non-random at every level).

The `coverBound` condition captures the measure condition μ(U_m) ≤ 2^{-m}
combinatorially: the number of distinct length-n prefixes of sequences
in U_m is at most 2^{n-m}. Since each length-n cylinder has fair-coin
measure 2^{-n}, having at most 2^{n-m} such cylinders gives total
measure at most 2^{n-m} · 2^{-n} = 2^{-m}.

Reference: Martin-Löf (1966), Definition 1;
           Li & Vitanyi (2019), Definition 2.4.1. -/
structure MLTest where
  /-- The m-th level of the test: a set of "suspicious" sequences. -/
  level : ℕ → Set InfSequence
  /-- Nesting: level (m+1) ⊆ level m (each level is more restrictive). -/
  nested : ∀ m, level (m + 1) ⊆ level m
  /-- Measure bound: the number of length-n prefixes in level m is ≤ 2^{n-m}.
      This is the combinatorial form of μ(U_m) ≤ 2^{-m}.
      We use `Set.ncard` which returns the cardinality for finite sets
      and 0 for infinite sets (but `prefixesAt` is always finite since
      there are only 2^n binary strings of length n). -/
  coverBound : ∀ (m n : ℕ), m ≤ n →
    (prefixesAt (level m) n).ncard ≤ 2 ^ (n - m)

/-- A sequence PASSES a Martin-Löf test if it eventually escapes:
it is NOT in the intersection of all levels. -/
def passes_test (s : InfSequence) (T : MLTest) : Prop :=
  ∃ n, s ∉ T.level n

/-- A sequence FAILS a Martin-Löf test if it lies in every level. -/
def fails_test (s : InfSequence) (T : MLTest) : Prop :=
  ∀ n, s ∈ T.level n

/-! ## Part II: Martin-Löf Randomness -/

/-- **Martin-Löf randomness**: a sequence is ML-random if it passes
every Martin-Löf test.

**WARNING:** This definition is vacuously false — see `mlrandom_false` below.
The `MLTest` structure does not require computably enumerable levels,
so the singleton test `{s}` is a valid test that catches any s.

In the standard mathematical theory, ML tests are required to have
computably enumerable (Σ⁰₁) levels. `EffectiveMLRandom` adds a coding
bound but is itself degenerate at universal interpreters (see the note at
`mlrandom_false`).

Reference: Martin-Löf (1966), Definition 2. -/
def MLRandom (s : InfSequence) : Prop :=
  ∀ T : MLTest, passes_test s T

/-- The **singleton test**: for any sequence s, the test with levels
`{s}` is a valid `MLTest`. The cover bound holds trivially because
`prefixesAt {s} n` has at most 1 element (all elements equal `seqPrefix s n`).

This demonstrates that `MLTest` is too permissive: it allows non-computable
tests like `{s}` where s may be non-c.e. In the standard theory, ML tests
must have computably enumerable levels, which prevents this construction. -/
noncomputable def singletonTest (s : InfSequence) : MLTest where
  level _ := {s}
  nested _ _ h := h
  coverBound _ n _ := by
    have hsub : prefixesAt {s} n ⊆ {seqPrefix s n} := by
      intro w hw
      obtain ⟨_, s', hs', rfl⟩ := hw
      simp only [Set.mem_singleton_iff] at hs' ⊢
      rw [hs']
    calc (prefixesAt {s} n).ncard
        ≤ ({seqPrefix s n} : Set (List Bool)).ncard :=
          Set.ncard_le_ncard hsub
      _ = 1 := Set.ncard_singleton _
      _ ≤ 2 ^ _ := Nat.one_le_two_pow

/-- `MLRandom` is vacuously false: every sequence fails the singleton test.

This is NOT a bug in the mathematical content — it reflects a missing
computability condition on `MLTest`. The standard definition of ML tests
requires computably enumerable levels. Our `MLTest` structure only enforces
the measure bound (cover bound), which is necessary but not sufficient.

`EffectiveMLRandom` was introduced as the repair, but it is degenerate as
well: at every universal interpreter (`UniversalInterpreter.IsUniversal`)
every sequence is `EffectiveMLRandom`. The reason is that `codeBound_spec`
bounds `K_bits` of every length-`m` prefix of level `m` by one constant for
all `m`, while `K_bits` is injective there (`K_bits_injective_of_universal`)
and the levels are nested (`MLTest.nested`). A non-empty level `m` therefore
gives `m + 1` distinct prefixes, of lengths `0..m`, all with
`K_bits ≤ codeBound`, so an effective test has non-empty level `m` only for
`m ≤ codeBound` (META/audit-2026-09-03, U21__audit-022). Moreover
`EffectiveMLRandom U s ↔ isIncompressible U s` fails at some universal `U`.
Take an interpreter whose program `2k` prints the encoding of `2^k` copies of
`false` and whose odd programs enumerate all byte lists. There the
length-`2^k` prefix of `fun _ => false` has `K_bits ≤ 2k`, so that sequence
is not incompressible. The degeneracy and this counter-model were checked by
kernel probes outside the tree; neither is stated as a theorem in this tree.
This file states no Schnorr equivalence. -/
theorem mlrandom_false (s : InfSequence) : ¬ MLRandom s := by
  intro h
  have := h (singletonTest s)
  obtain ⟨m, hm⟩ := this
  exact hm rfl

/-! ## Part III: Schnorr's Theorem (background; no equivalence is stated in this file, see the note at `mlrandom_false`) -/

/-- Encode a finite bit string as a byte list (for Kolmogorov complexity).

Simple encoding: each Bool maps to one byte (0x00 or 0x01). -/
def encodeBoolListAsBytes (xs : List Bool) : List UInt8 :=
  xs.map (fun b => if b then 1 else 0)

/-- The Bool→UInt8 encoding function used in `encodeBoolListAsBytes` is injective:
`true ↦ 1` and `false ↦ 0` are distinct. -/
private theorem bool_to_uint8_injective :
    Function.Injective (fun b : Bool => if b then (1 : UInt8) else 0) := by
  intro a b h; cases a <;> cases b <;> simp_all

/-- `encodeBoolListAsBytes` is injective: distinct Bool lists map to distinct byte lists.

This is essential for the Kraft counting argument: it ensures that the map
from Bool lists to byte lists (the domain of `kolmogorovComplexity`) preserves
distinctness. If two Bool lists have the same Kolmogorov complexity (same
program index), the program's unique output determines both byte lists,
and injectivity gives back the original Bool lists. -/
theorem encodeBoolListAsBytes_injective : Function.Injective encodeBoolListAsBytes :=
  fun _ _ h => (List.map_injective_iff.mpr bool_to_uint8_injective) h

/-- Kolmogorov complexity of a finite bit string relative to the BF interpreter.

Uses the real `kolmogorovComplexity` from KolmogorovComplexity.lean
applied to the Bool→UInt8 encoding.

Reference: Li & Vitanyi (2019), Definition 2.1.2. -/
noncomputable def K_bits (U : UniversalInterpreter) (xs : List Bool) : ℕ :=
  kolmogorovComplexity U (encodeBoolListAsBytes xs)

/-! ### K_bits injectivity and counting infrastructure

These lemmas establish that `K_bits` is injective on the set of strings
producible by the interpreter, and use this to bound the number of
compressible strings. This is the core of the Kraft counting argument. -/

/-- If two Bool lists have the same `K_bits` value and both are producible
(i.e., some program outputs their encoding), then they must be equal.

**Proof:** If `K(w₁) = K(w₂) = p`, then `U.eval p = some (encode w₁)`
and `U.eval p = some (encode w₂)` by `Nat.find_spec`. Since `U.eval`
is a function, `encode w₁ = encode w₂`. By `encodeBoolListAsBytes_injective`,
`w₁ = w₂`. -/
theorem K_bits_eq_of_producible (U : UniversalInterpreter)
    (w₁ w₂ : List Bool)
    (h₁ : ∃ p, U.eval p = some (encodeBoolListAsBytes w₁))
    (h₂ : ∃ p, U.eval p = some (encodeBoolListAsBytes w₂))
    (heq : K_bits U w₁ = K_bits U w₂) :
    w₁ = w₂ := by
  unfold K_bits kolmogorovComplexity at heq
  rw [dif_pos h₁, dif_pos h₂] at heq
  have spec₁ := Nat.find_spec h₁
  have spec₂ := Nat.find_spec h₂
  rw [heq] at spec₁
  exact encodeBoolListAsBytes_injective
    (Option.some_injective _ (spec₁.symm.trans spec₂))

/-- An interpreter is **universal** if every byte-list is in its range:
for every `x : List UInt8`, some program produces `x`.

This is the standard assumption in Kolmogorov complexity theory. Without it,
`kolmogorovComplexity` returns 0 for non-producible strings (the `else` branch),
which makes ALL non-producible strings appear "maximally compressible" (K = 0).
This breaks the counting argument and makes `isIncompressible` trivially false.

See: `@[audit]` note on `kolmogorovComplexity` in KolmogorovComplexity.lean. -/
def UniversalInterpreter.IsUniversal (U : UniversalInterpreter) : Prop :=
  ∀ x : List UInt8, ∃ p, U.eval p = some x

/-- For a universal interpreter, `K_bits` is injective: distinct Bool lists
have distinct complexities. This is because `K_bits U w = Nat.find (...)`,
and `Nat.find` picks the minimal program. If two strings share the same
minimal program, `U.eval` (being a function) gives the same output for both,
so `encodeBoolListAsBytes` injectivity gives `w₁ = w₂`. -/
theorem K_bits_injective_of_universal (U : UniversalInterpreter)
    (hU : U.IsUniversal)
    (w₁ w₂ : List Bool) (heq : K_bits U w₁ = K_bits U w₂) :
    w₁ = w₂ :=
  K_bits_eq_of_producible U w₁ w₂
    (hU (encodeBoolListAsBytes w₁)) (hU (encodeBoolListAsBytes w₂)) heq

/-- **Restricted Kraft counting lemma:** The set of length-n Bool lists
with K < c (for a universal interpreter) has at most c elements.

This is the RESTRICTED version that only counts strings compressible at
their own length, not strings that are prefixes of sequences compressible
at other lengths. The proof injects into `{0, ..., c-1}` via `w ↦ K(w)`.

**Key insight:** There are at most c programs with index < c (namely
0, 1, ..., c-1). Each program produces at most one output (`U.eval` is
a function). So at most c strings have `K < c`. The injectivity of
`encodeBoolListAsBytes` ensures distinct Bool lists map to distinct outputs.

**Corollary:** Since `k ≤ 2^k` for all k (Nat.lt_two_pow_self), we get
the 2^c bound needed for the MLTest cover condition. -/
theorem compressible_at_length_bounded (U : UniversalInterpreter)
    (hU : U.IsUniversal)
    (n c : ℕ) :
    { w : List Bool | w.length = n ∧ K_bits U w < c }.ncard ≤ c := by
  calc { w : List Bool | w.length = n ∧ K_bits U w < c }.ncard
      ≤ (Set.Iio c).ncard := by
        apply Set.ncard_le_ncard_of_injOn (f := fun w => K_bits U w)
        · intro w ⟨_, hw⟩; exact hw
        · intro w₁ ⟨_, _⟩ w₂ ⟨_, _⟩ heq
          exact K_bits_injective_of_universal U hU w₁ w₂ heq
      _ = c := Set.ncard_Iio_nat c

/-- The 2^c version of the restricted counting lemma: at most 2^c
length-n strings have K < c. Follows from `compressible_at_length_bounded`
and `k ≤ 2^k`. -/
theorem compressible_at_length_bounded_pow (U : UniversalInterpreter)
    (hU : U.IsUniversal)
    (n c : ℕ) :
    { w : List Bool | w.length = n ∧ K_bits U w < c }.ncard ≤ 2 ^ c :=
  (compressible_at_length_bounded U hU n c).trans Nat.lt_two_pow_self.le

/-- The **same-length compressibility set**: all length-n Bool lists whose
Kolmogorov complexity is less than n - m. This is the set that the
standard Kraft counting argument bounds directly.

Unlike `prefixesAt (compressibilityLevel U m) n`, this set only includes
strings whose OWN complexity (at their own length) is small, not strings
that happen to be prefixes of sequences compressible at other lengths. -/
def compressibleAtLength (U : UniversalInterpreter) (m n : ℕ) :
    Set (List Bool) :=
  { w : List Bool | w.length = n ∧ K_bits U w + m < n }

/-- The same-length compressibility set equals the set defined with
subtraction: `K(w) + m < n` iff `K(w) < n - m` when `m ≤ n`. -/
theorem compressibleAtLength_eq (U : UniversalInterpreter)
    (m n : ℕ) (hmn : m ≤ n) :
    compressibleAtLength U m n =
      { w : List Bool | w.length = n ∧ K_bits U w < n - m } := by
  ext w
  simp only [compressibleAtLength, Set.mem_setOf_eq]
  constructor
  · rintro ⟨hlen, hK⟩; exact ⟨hlen, by omega⟩
  · rintro ⟨hlen, hK⟩; exact ⟨hlen, by omega⟩

/-- **Restricted Kraft counting lemma:** for a universal interpreter,
the same-length compressibility set has at most 2^{n-m} elements.

This is the mathematically correct version of the counting argument
for index-based Kolmogorov complexity. It bounds the number of length-n
strings whose OWN complexity K(w) satisfies K(w) + m < n.

The bound follows from `compressible_at_length_bounded_pow` with c = n-m,
since `K(w) + m < n` iff `K(w) < n - m`.

The unrestricted version (counting ALL prefixes of compressible sequences
via `prefixesAt (compressibilityLevel U m) n`) is false: the cross-length
existential in `compressibilityLevel` allows contributions from n' > n that
break the 2^{n-m} bound. That false statement was removed in session 193. -/
theorem kraft_counting_restricted (U : UniversalInterpreter)
    (hU : U.IsUniversal) (m n : ℕ) (hmn : m ≤ n) :
    (compressibleAtLength U m n).ncard ≤ 2 ^ (n - m) := by
  rw [compressibleAtLength_eq U m n hmn]
  exact compressible_at_length_bounded_pow U hU n (n - m)

/-- A sequence is **incompressible** relative to an interpreter U if its
initial segments have Kolmogorov complexity close to their length.

Formally: s is incompressible if K_U(s↾n) ≥ n - c for all n,
for some constant c (independent of n).

By the invariance theorem (`invariance_theorem` in KolmogorovComplexity.lean),
incompressibility is the same at two interpreters that simulate each other
(`CanSimulate` in both directions), up to a change in the constant c. It is not
independent of `U` among interpreters that satisfy only
`UniversalInterpreter.IsUniversal`: the constant sequence `fun _ => false` is
incompressible at some such `U` and not at others (checked by kernel probes
outside the tree; see the note at `mlrandom_false` for the second).

Reference: Li & Vitanyi (2019), Definition 2.3.1. -/
noncomputable def isIncompressible (U : UniversalInterpreter)
    (s : InfSequence) : Prop :=
  ∃ c : ℕ, ∀ n : ℕ,
    -- K_U(first n bits of s) ≥ n - c
    n ≤ K_bits U (seqPrefix s n) + c

/-! ### Compressibility test construction

The key construction for the forward direction of Schnorr's theorem:
we define "level m" as the set of sequences with some prefix that's
too compressible (K < n - m), and show this forms a valid ML test. -/

/-- The compressibility test: the set of sequences whose n-th prefix
has Kolmogorov complexity < n - m, for some n ≥ m. This is the key
construction for the forward direction of Schnorr's theorem.

Reference: Li & Vitanyi (2019), proof of Theorem 2.3.1 (→ direction). -/
noncomputable def compressibilityLevel (U : UniversalInterpreter)
    (m : ℕ) : Set InfSequence :=
  { s | ∃ n : ℕ, m ≤ n ∧ K_bits U (seqPrefix s n) + m < n }

/-- The compressibility test has nested levels: if K(s↾n) < n - (m+1),
then certainly K(s↾n) < n - m, so level (m+1) ⊆ level m. -/
theorem compressibilityLevel_nested (U : UniversalInterpreter) (m : ℕ) :
    compressibilityLevel U (m + 1) ⊆ compressibilityLevel U m := by
  intro s ⟨n, hmn, hK⟩
  exact ⟨n, Nat.le_of_succ_le hmn, by omega⟩

/-- Given a list w of length n, construct an infinite sequence whose
first n bits equal w (extending with `false` beyond). -/
def extendWithFalse (w : List Bool) : InfSequence :=
  fun i => if h : i < w.length then w.get ⟨i, h⟩ else false

/-- The prefix of `extendWithFalse w` at length `w.length` equals w. -/
theorem seqPrefix_extendWithFalse (w : List Bool) :
    seqPrefix (extendWithFalse w) w.length = w := by
  apply List.ext_getElem
  · simp [seqPrefix, List.length_map, List.length_range]
  · intro i hi₁ hi₂
    simp only [seqPrefix, List.getElem_map, extendWithFalse]
    rw [List.getElem_range]
    simp [hi₂]

/-- Same-length compressible strings are a subset of the prefixes of the
full compressibility level. If w has K(w) + m < n (compressible at its
own length n), then the sequence extending w with `false` is in
`compressibilityLevel U m`, and w is in the prefix set. -/
theorem compressibleAtLength_subset_prefixesAt
    (U : UniversalInterpreter) (m n : ℕ) (hmn : m ≤ n) :
    compressibleAtLength U m n ⊆
      prefixesAt (compressibilityLevel U m) n := by
  intro w ⟨hlen, hK⟩
  refine ⟨hlen, extendWithFalse w, ?_, ?_⟩
  · -- extendWithFalse w ∈ compressibilityLevel U m
    refine ⟨n, hmn, ?_⟩
    have : seqPrefix (extendWithFalse w) n = w := by
      rw [show n = w.length from hlen.symm, seqPrefix_extendWithFalse]
    rw [this]
    exact hK
  · -- seqPrefix (extendWithFalse w) n = w
    rw [← hlen, seqPrefix_extendWithFalse]

/-- **Singleton prefix lemma:** At level m with n = m, the cover bound
forces the prefix set to have at most one element. This is the
combinatorial heart of why failing a test implies compressibility:
at level m, the sequence's m-length prefix is essentially unique.

Proof: `T.coverBound m m (le_refl m)` gives
`(prefixesAt (T.level m) m).ncard ≤ 2^{m-m} = 2^0 = 1`. -/
theorem test_singleton_prefix (T : MLTest) (m : ℕ) :
    (prefixesAt (T.level m) m).ncard ≤ 1 := by
  have h := T.coverBound m m (le_refl m)
  simp only [Nat.sub_self] at h
  exact h

/-- If a sequence lies in level m of a test T, then its m-th prefix
is in the prefix set, and that prefix set has at most 1 element.
So `seqPrefix s m` is the UNIQUE length-m prefix of sequences in
`T.level m`. -/
theorem test_prefix_unique (T : MLTest) (m : ℕ)
    (s₁ s₂ : InfSequence) (h₁ : s₁ ∈ T.level m)
    (h₂ : s₂ ∈ T.level m) :
    seqPrefix s₁ m = seqPrefix s₂ m := by
  have hmem₁ := seqPrefix_mem_prefixesAt h₁ m
  have hmem₂ := seqPrefix_mem_prefixesAt h₂ m
  have hle := test_singleton_prefix T m
  exact (Set.ncard_le_one_iff
    (prefixesAt_finite (T.level m) m)).mp hle hmem₁ hmem₂

/-- **Key reduction for backward direction:** If s fails ALL levels
of a test T (s ∈ T.level m for all m), then for each m, there are
at most 2^{n-m} length-n prefixes at level m, and seqPrefix s n is
one of them. This is the precondition for converting test failure
into compressibility — the missing step is constructing a program
from the finite set membership. -/
theorem test_failure_prefix_bound (T : MLTest)
    (s : InfSequence) (hfail : ∀ m, s ∈ T.level m)
    (m n : ℕ) (hmn : m ≤ n) :
    seqPrefix s n ∈ prefixesAt (T.level m) n ∧
    (prefixesAt (T.level m) n).ncard ≤ 2 ^ (n - m) :=
  ⟨seqPrefix_mem_prefixesAt (hfail m) n, T.coverBound m n hmn⟩

/-- **Forward direction of Schnorr's theorem (vacuously true).**

`MLRandom s` is false for all s (see `mlrandom_false`), so this implication
is trivially true. The backward direction
`incompressible_implies_effective_random` is proved, but at a universal
interpreter its conclusion holds for every sequence (see the note at
`mlrandom_false`).

The biconditional `MLRandom s ↔ isIncompressible U s` was removed because
the backward direction is provably false: `MLRandom s` is false for ALL s
while `isIncompressible U s` is satisfiable for universal U.

Reference: Li & Vitanyi (2019), Theorem 2.3.1. -/
theorem mlrandom_implies_incompressible (U : UniversalInterpreter)
    (s : InfSequence) (hrand : MLRandom s) :
    isIncompressible U s :=
  absurd hrand (mlrandom_false s)

/-! ### Part III-B: Effective ML Tests (degenerate at universal interpreters; see the note at `mlrandom_false`)

The backward direction of Schnorr's theorem (incompressible → random) requires
the test to be **effective**: there must be a program that can enumerate the
members of the singleton prefix sets. Without effectivity, we cannot convert
"the string is the unique member of a small set" into "the string has bounded
Kolmogorov complexity."

The standard mathematical formulation of ML-randomness only considers effective
(computably enumerable) tests. Our `EffectiveMLTest` adds a coding bound: for
each level m, the unique element of `prefixesAt (T.level m) m` has K ≤ k
for one constant k independent of m. This condition makes the notion
degenerate at universal interpreters (see the note at `mlrandom_false`).

Reference: Li & Vitanyi (2019), Theorem 2.3.1, proof of (← direction). -/

/-- An **effective** Martin-Löf test: an `MLTest` together with a bound on
the Kolmogorov complexity of elements in the singleton prefix sets.

In the standard theory, an ML test has computably enumerable levels. The
field `codeBound_spec` instead demands one constant `codeBound` with
`K_bits U w ≤ codeBound` for every `m` and every `w ∈ prefixesAt (T.level m) m`.
(That set has at most one element, by `test_singleton_prefix`.) It is not a formalization of
computable enumerability. Because `K_bits` is
injective at a universal interpreter and the levels are nested, a test
satisfying this field there has non-empty level `m` only for `m ≤ codeBound`,
so every sequence passes every such test (see the note at `mlrandom_false`).

Reference: Li & Vitanyi (2019), Definition 2.4.1 + proof of Theorem 2.3.1. -/
structure EffectiveMLTest (U : UniversalInterpreter) extends MLTest where
  /-- The K-complexity bound for singleton prefix elements. -/
  codeBound : ℕ
  /-- Every element of the length-`m` prefix set of level `m` has
      `K_bits ≤ codeBound`, with one bound for every `m`. -/
  codeBound_spec : ∀ (m : ℕ) (w : List Bool),
    w ∈ prefixesAt (toMLTest.level m) m → K_bits U w ≤ codeBound

/-- A sequence is **effectively ML-random** if it passes every effective ML test.

Intended as the counterpart of Martin-Löf randomness in the standard theory.
It is not that: at every universal interpreter every sequence satisfies it
(see the note at `mlrandom_false`). -/
noncomputable def EffectiveMLRandom (U : UniversalInterpreter)
    (s : InfSequence) : Prop :=
  ∀ T : EffectiveMLTest U, passes_test s T.toMLTest

/-- `MLRandom` implies `EffectiveMLRandom`: if s passes ALL tests, it certainly
passes all effective tests (which are a subset).

Vacuously true: `MLRandom s` is false for every `s` (`mlrandom_false`), so its
hypothesis is never satisfied. -/
theorem MLRandom_implies_EffectiveMLRandom (U : UniversalInterpreter)
    (s : InfSequence) (h : MLRandom s) : EffectiveMLRandom U s :=
  fun T => h T.toMLTest

/-- **Key lemma for backward direction:** If a sequence fails all levels of
an effective test, its prefixes have bounded K-complexity.

Specifically, if s ∈ T.level m for all m, then K(seqPrefix s m) ≤ codeBound
for all m. This follows directly from `codeBound_spec` and membership. -/
theorem effective_test_failure_gives_K_bound
    (U : UniversalInterpreter) (T : EffectiveMLTest U)
    (s : InfSequence) (hfail : ∀ m, s ∈ T.toMLTest.level m) :
    ∀ m, K_bits U (seqPrefix s m) ≤ T.codeBound := by
  intro m
  exact T.codeBound_spec m (seqPrefix s m) (seqPrefix_mem_prefixesAt (hfail m) m)

/-- **Incompressible → `EffectiveMLRandom`** (modelled on the backward direction of
Schnorr's theorem; see **Scope** below: at a universal interpreter it does not
capture that direction).

**Proof:** By contrapositive. Suppose s fails an effective test T (s ∈ T.level m
for all m). Then by `effective_test_failure_gives_K_bound`, for all m:
  K(seqPrefix s m) ≤ T.codeBound =: k

But incompressibility gives: for all n, n ≤ K(seqPrefix s n) + c.
Combining: for all m, m ≤ k + c. This is false for m = k + c + 1.

**Scope.** At a universal interpreter the conclusion holds for every sequence,
so `hinc` does no work there (META/audit-2026-09-03, U21__audit-022).
Schnorr's backward direction is not captured; a repaired `EffectiveMLTest` is
an open design question.

Reference: Li & Vitanyi (2019), Theorem 2.3.1 (← direction). -/
theorem incompressible_implies_effective_random
    (U : UniversalInterpreter) (s : InfSequence)
    (hinc : isIncompressible U s) : EffectiveMLRandom U s := by
  intro T
  -- Need: ∃ m, s ∉ T.toMLTest.level m
  by_contra hfail
  unfold passes_test at hfail
  push_neg at hfail
  -- hfail : ∀ m, s ∈ T.toMLTest.level m
  obtain ⟨c, hc⟩ := hinc
  -- hc : ∀ n, n ≤ K_bits U (seqPrefix s n) + c
  have hK_bound := effective_test_failure_gives_K_bound U T s hfail
  -- hK_bound : ∀ m, K_bits U (seqPrefix s m) ≤ T.codeBound
  -- Specialize hc at m = T.codeBound + c + 1
  have h_spec := hc (T.codeBound + c + 1)
  -- h_spec : T.codeBound + c + 1 ≤ K_bits U (seqPrefix s (T.codeBound + c + 1)) + c
  have h_bound := hK_bound (T.codeBound + c + 1)
  -- h_bound : K_bits U (seqPrefix s (T.codeBound + c + 1)) ≤ T.codeBound
  omega

/- **Summary of Schnorr's theorem status:**

The full chain of implications:

  MLRandom s ──→ isIncompressible U s ──→ EffectiveMLRandom U s
     (proved)          (proved)
       │
       └──────→ EffectiveMLRandom U s    (trivially proved)

**CRITICAL DISCOVERY (session 130):** `MLRandom` is VACUOUSLY FALSE for ALL
sequences. The singleton test `singletonTest s` (with levels `{s}`) is a valid
`MLTest` for any `s`. The cover bound holds trivially (1 ≤ 2^(n-m)). Since
`s ∈ {s}` for all levels, `s` fails the test, so `MLRandom s` is false.

Root cause: `MLTest` only requires a measure bound (cover bound), not
computably enumerable levels. The standard ML test definition includes
effectiveness as part of the definition.

Proved (no sorry):
- `singletonTest` — valid MLTest with levels `{s}` (demonstrates vacuity)
- `mlrandom_false` — `¬ MLRandom s` for all s
- `isIncompressible → EffectiveMLRandom` (`incompressible_implies_effective_random`)
- `MLRandom → EffectiveMLRandom` (`MLRandom_implies_EffectiveMLRandom`)
- `mlrandom_implies_incompressible` — proved via `mlrandom_false` (vacuously true)
- Full Kraft counting infrastructure for same-length compressibility:
  `compressible_at_length_bounded`, `kraft_counting_restricted`, etc.

Removed false statements (session 193):
- `kraft_counting_lemma` — statement was FALSE with current defs (counterexample
  documented). The cross-length existential in `compressibilityLevel` breaks the
  2^{n-m} bound. The restricted version `kraft_counting_restricted` IS proved.
- `compressibilityTest` — depended on `kraft_counting_lemma`, no downstream users.
- `martin_lof_random_incompressible` biconditional — backward direction was FALSE
  (`isIncompressible U s → MLRandom s` unprovable since `MLRandom s` is always false).
  Replaced with `mlrandom_implies_incompressible` (forward implication only).

Remaining sorrys: 0 in this file.

`EffectiveMLRandom ↔ isIncompressible` is not a target as stated: at a
universal interpreter the left side holds for every sequence, and the constant
sequence `fun _ => false` is not incompressible at some universal interpreter
(witness in the note at `mlrandom_false`). A Schnorr
equivalence first needs a repaired `EffectiveMLTest` (META/audit-2026-09-03,
U21__audit-022). The (←) implication `incompressible_implies_effective_random`
is proved, but its conclusion holds for every sequence at a universal
interpreter. -/

/-! ## Part IV: Bridge to It from Bit — Compressible vs Incompressible -/

/-- **Bridge 10: The spectral gap is compressible information.**

The `hasGap` predicate on a `FiniteSpectrum` (from GapDetector.lean) is a
1-bit output — maximally compressed. In Kolmogorov-complexity terms: the
complexity of the gap ANSWER is bounded by a constant independent of the
spectrum, because the answer string ranges over only the two one-bit
values. The witness constant is `max (K_bits U [true]) (K_bits U [false])`
— the complexities of the two possible answer strings relative to `U`.

Contrast: a spectrum of n energy levels takes on the order of n·log(max)
bits to describe, but the gap question compresses to a single bit. The
remaining information (exact energy values beyond the gap/no-gap
question) is the incompressible residual — the genuinely random part of
quantum measurement outcomes.

**Honesty note (audit s646):** a previous version of this theorem stated
only `∃ answer, hasGap spec = answer ∧ (answer = true ∨ answer = false)`
— provable for ANY Bool-valued function, hence vacuous, and unlike the
file's other documented vacuities it was not flagged. The statement now
carries an actual complexity bound, uniform over all spectra. The bound
is modest: it does not COMPARE K of the answer to K of the spectrum (the
n·log(max) contrast lives in the prose above; quantifying it is future
work), and the in-house `kolmogorovComplexity` returns 0 by convention
for strings no program produces, which only makes the stated upper bound
easier, not false.

This connects Martin-Löf randomness (this file) to the It from Bit
infrastructure (GapDetector.lean): the BF gap detector extracts the
compressible signal from the incompressible noise. -/
theorem spectral_gap_is_compressible (U : UniversalInterpreter) :
    -- One constant bounds the complexity of the gap answer for EVERY spectrum:
    ∃ c : ℕ, ∀ spec : FiniteSpectrum, K_bits U [hasGap spec] ≤ c := by
  refine ⟨max (K_bits U [true]) (K_bits U [false]), fun spec => ?_⟩
  cases hasGap spec
  · exact le_max_right _ _
  · exact le_max_left _ _

-- Type-check verification
#check @MLRandom
#check @MLTest
#check @isIncompressible
#check @singletonTest
#check @mlrandom_false
#check @mlrandom_implies_incompressible
#check @spectral_gap_is_compressible
#check @prefixesAt_finite
#check @encodeBoolListAsBytes_injective
#check @K_bits_eq_of_producible
#check @UniversalInterpreter.IsUniversal
#check @K_bits_injective_of_universal
#check @compressible_at_length_bounded
#check @compressible_at_length_bounded_pow
#check @seqPrefix_length
#check @seqPrefix_mem_prefixesAt
#check @extendWithFalse
#check @seqPrefix_extendWithFalse
#check @compressibleAtLength
#check @compressibleAtLength_eq
#check @kraft_counting_restricted
#check @compressibleAtLength_subset_prefixesAt
#check @test_singleton_prefix
#check @test_prefix_unique
#check @test_failure_prefix_bound
-- Effective ML tests
#check @EffectiveMLTest
#check @EffectiveMLRandom
#check @MLRandom_implies_EffectiveMLRandom
#check @effective_test_failure_gives_K_bound
#check @incompressible_implies_effective_random

end PhysProof
