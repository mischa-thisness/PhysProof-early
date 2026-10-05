# Map: subsystem "algoinfo" (Schmidhuber scope, 2026-10-04)

Read in full: `PhysProof/Foundations/AlgorithmicInfo/KolmogorovComplexity.lean` (467 lines),
`PhysProof/Foundations/AlgorithmicInfo/AlgorithmicProbability.lean` (568),
`PhysProof/Foundations/Probability/MartinLofRandomness.lean` (802),
`PhysProof/Foundations/Probability/BornRuleFromBits.lean` (444).
All paths relative to `/home/mischa/projects/PhysProof`. Everything is in `namespace PhysProof`.

Status words: "compiled" = kernel-checked by me in
`META/schmidhuber-scope-2026-10-04/probes/algoinfo_01_checks.lean` (exit 0, no errors, every
printed axiom set = `[propext, Classical.choice, Quot.sound]`). "uncompiled" = a statement I
wrote down but did not run. "not checked" = I did not look.

Sorry/axiom status of the four files as far as the files show: no `sorry` proof term, no
`axiom` declaration, no live `native_decide` (grep for `^\s*(axiom|sorry)|:= sorry|by sorry|native_decide`
hits only comments, KolmogorovComplexity.lean:132,215,241,242). I did not run `#print axioms`
on the in-tree declarations themselves, only on my probe theorems that consume them.

Consumers: `grep -rlE "kolmogorovComplexity|K_bits|solomonoffPrior|UniversalInterpreter|isIncompressible|CanSimulate" PhysProof --include='*.lean'`
returns exactly these four files. Nothing else in the tree uses this subsystem's definitions by
identifier (docstring mentions elsewhere: not checked).

---------------------------------------------------------------------------------------------

## 0. The five answers the task asked for

1. **How K is defined.** `kolmogorovComplexity (U : UniversalInterpreter) (x : List UInt8) : ℕ`
   (KolmogorovComplexity.lean:176) is `Nat.find` of the least program NUMBER `p` with
   `U.eval p = some x`, and `0` when no program produces `x`. `UniversalInterpreter`
   (line 159) is a one-field structure `eval : ℕ → Option (List UInt8)` with NO universality,
   NO computability and NO length function. So:
   - it is **plain** (not prefix) complexity;
   - over **byte strings** `List UInt8`; bit strings go through `K_bits` (MartinLofRandomness.lean:332)
     via `encodeBoolListAsBytes` (one byte per bit);
   - its unit is the **program index, not the program length**. In the usual identification
     index ≈ 2^length. Every "+ c" in this subsystem is additive in the index.
2. **IsUniversal / CanSimulate.** `UniversalInterpreter.IsUniversal U := ∀ x, ∃ p, U.eval p = some x`
   (MartinLofRandomness.lean:371) is SURJECTIVITY onto byte strings, nothing more — no simulation
   of other machines. `CanSimulate U V c` (KolmogorovComplexity.lean:345) is
   `∀ p x, V.eval p = some x → ∃ q, U.eval q = some x ∧ q ≤ p + c` — additive index overhead.
   Together they give `kolmogorov_simulate_le` (line 356) and `invariance_theorem` (line 407).
   Neither is tied to the other, and neither mentions Turing machines or `Nat.Partrec`.
3. **K_not_computable** (KolmogorovComplexity.lean:320) states
   `¬ ∃ f : ℕ → ℕ, ∀ (U : UniversalInterpreter) (x : List UInt8), kolmogorovComplexity U x = f x.length`.
   No notion of "computable" appears at all: `f` is an arbitrary function, and `U` is universally
   quantified INSIDE, so the refutation uses the private two-point interpreter `auxInterp`
   (line 271; `K [0] = 1`, `K [1] = 0`). It proves "K is not a function of string length,
   uniformly over all interpreters". The file's own docstring (lines 300-319) says so and says the
   real theorem is unformalized. `Mathlib.Computability.Halting` is imported (line 93) but no
   identifier from it is used in the four files (grep for `Partrec|Computable|Primrec` in code: none).
4. **Incompressibility counting.** Present, in index units, for `IsUniversal` U:
   `K_bits_eq_of_producible` (:348), `K_bits_injective_of_universal` (:379),
   `compressible_at_length_bounded` (:400, at most `c` length-n strings with `K < c`),
   `compressible_at_length_bounded_pow` (:415, the same weakened to `2^c`),
   `kraft_counting_restricted` (:458). Note the first is the true strength: because K is an
   injective index, at most `c` strings OF ALL LENGTHS have `K < c` (compiled, `K_lt_card`).
   There is no "there exists an incompressible string of each length" theorem (see gaps).
5. **Missing entirely** (tree-wide grep for
   `conditionalComplexity|condK|K_cond|[uU]pperSemicomput|[lL]owerSemicomput` returns nothing;
   `subadditiv` hits only QuantumDarwinism and SignedRiesz, unrelated):
   conditional complexity K(x|y); subadditivity K(xy) ≤ K(x)+K(y)+c; upper semicomputability
   of K; any two-part-code / MDL bound stated against K; any length-based or prefix K;
   the link between `kolmogorovComplexity` and `solomonoffPrior` (coding theorem, either direction).

**Is "a compressor is any computable code; its length upper-bounds K up to the compressor
description" statable today?**
- The **upper-bound half is statable and provable today, in index units**, with the decoder
  modelled as a second interpreter `V`. Compiled (`K_le_of_eval`, `K_le_compressor`):
  `U.eval p = some x → kolmogorovComplexity U x ≤ p` and
  `CanSimulate U V c → V.eval p = some x → kolmogorovComplexity U x ≤ p + c`.
  Neither lemma exists in-tree under any name; each is 5 lines.
- The **"computable" half is not statable today**: no interpreter in the subsystem carries a
  computability predicate. "Any" decoder `V` is any function, and the bound is conditional on a
  `CanSimulate` hypothesis that nothing in the tree produces for a non-trivial pair (the only
  instances available are reflexivity/transitivity, compiled as `canSimulate_refl/_trans`).
- The **"compressor description" half is not statable in the right unit**: `c` is an additive
  INDEX offset. A real compiler overhead of k bits is multiplicative in the index (q ≈ 2^k·p),
  which `CanSimulate` cannot express. A length-level statement needs a new definition.

---------------------------------------------------------------------------------------------

## 1. Assets

Import path for 1.1: `import PhysProof.Foundations.AlgorithmicInfo.KolmogorovComplexity`.
For 1.2: `import PhysProof.Foundations.Probability.MartinLofRandomness`.
For 1.3: `import PhysProof.Foundations.AlgorithmicInfo.AlgorithmicProbability`.
For 1.4: `import PhysProof.Foundations.Probability.BornRuleFromBits`.
Import cost note: KolmogorovComplexity imports `ItFromBit.{GapDetector,Brainfuck,ItFromBit}`
(lines 90-92), so anything importing K drags the Brainfuck stack.

### 1.1 KolmogorovComplexity.lean

| name | line | exact signature | status | use |
|---|---|---|---|---|
| `UniversalInterpreter` | 159 | `structure UniversalInterpreter where eval : ℕ → Option (List UInt8)` | def | the decoder type; a Schmidhuber "compressor at step s" can be a family `ℕ → UniversalInterpreter` |
| `kolmogorovComplexity` | 176 | `noncomputable def kolmogorovComplexity (U : UniversalInterpreter) (x : List UInt8) : ℕ := open Classical in if h : ∃ p, U.eval p = some x then Nat.find h else 0` | def | the hindsight-optimal code index; floor for any code length |
| `bfInterpreter` | 195 | `noncomputable def bfInterpreter : UniversalInterpreter where eval := fun p => none` | def, **placeholder** | do not use (see traps) |
| `gapDetectorLength` | 206 | `def gapDetectorLength : ℕ := gapDetectorUnaryAST.length` | def | none for this paper |
| `K_hasGap_bounded` | 238 | `theorem K_hasGap_bounded : gapDetectorLength ≤ 95` | proved by `decide` | none; name promises a K bound, type has no K |
| `K_not_computable` | 320 | `theorem K_not_computable : ¬ ∃ (f : ℕ → ℕ), ∀ (U : UniversalInterpreter) (x : List UInt8), kolmogorovComplexity U x = f x.length` | proved; `assert_no_sorry` :464 | cite only with its caveat; NOT the paper's S1 "no general way to find the shortest program" |
| `CanSimulate` | 345 | `def CanSimulate (U V : UniversalInterpreter) (c : ℕ) : Prop := ∀ (p : ℕ) (x : List UInt8), V.eval p = some x → ∃ (q : ℕ), U.eval q = some x ∧ q ≤ p + c` | def | "reference machine can run the compressor's decoder" |
| `kolmogorov_simulate_le` | 356 | `theorem kolmogorov_simulate_le (U V : UniversalInterpreter) (c : ℕ) (hsim : CanSimulate U V c) (x : List UInt8) (hV : ∃ p, V.eval p = some x) : kolmogorovComplexity U x ≤ kolmogorovComplexity V x + c` | proved | core of the "compressor bounds K" lemma |
| `invariance_theorem` | 407 | `theorem invariance_theorem (U₁ U₂ : UniversalInterpreter) (c₁₂ : ℕ) (c₂₁ : ℕ) (hsim₁₂ : CanSimulate U₁ U₂ c₁₂) (hsim₂₁ : CanSimulate U₂ U₁ c₂₁) : ∃ (c : ℕ), ∀ (x : List UInt8), (∃ p, U₁.eval p = some x) → (∃ p, U₂.eval p = some x) → ((kolmogorovComplexity U₁ x : ℤ) - kolmogorovComplexity U₂ x ≤ c) ∧ ((kolmogorovComplexity U₂ x : ℤ) - kolmogorovComplexity U₁ x ≤ c)` | proved; `assert_no_sorry` :465 | observer-relativity of beauty up to a constant (paper S3.8-3.10), in index units |
| `K_hasGap_witnesses_it_from_bit` | 443 | `theorem K_hasGap_witnesses_it_from_bit (spec : FiniteSpectrum) (fuel : ℕ) (hfuel : (encodeUnary spec).length * 25 + 1200 ≤ fuel) : gapDetectorLength ≤ 95 ∧ ((∃ Δ : ℕ, FiniteSpectrumHasGap spec Δ) ↔ bfRunOnInput gapDetectorUnaryAST (encodeUnary spec) fuel = some [1])` | proved | none |

`auxInterp`, `K_auxInterp_zero`, `K_auxInterp_one` (271, 275, 291) are `private`.

### 1.2 MartinLofRandomness.lean

| name | line | exact signature | status | use |
|---|---|---|---|---|
| `InfSequence` | 150 | `abbrev InfSequence := ℕ → Bool` | def | the observation stream |
| `seqPrefix` | 153 | `def seqPrefix (s : InfSequence) (n : ℕ) : List Bool := (List.range n).map s` | def | the length-t history h(≤t); plugs into the `C s t` of instrument_00 |
| `prefixesAt` | 164 | `def prefixesAt (S : Set InfSequence) (n : ℕ) : Set (List Bool) := { w : List Bool \| w.length = n ∧ ∃ s ∈ S, seqPrefix s n = w }` | def | counting |
| `bool_lists_length_finite` | 181 | `theorem bool_lists_length_finite (n : ℕ) : { w : List Bool \| w.length = n }.Finite` | proved | finiteness for counting |
| `seqPrefix_length` | 186 | `theorem seqPrefix_length (s : InfSequence) (n : ℕ) : (seqPrefix s n).length = n` | proved | everywhere |
| `prefixesAt_finite` | 203 | `theorem prefixesAt_finite (S : Set InfSequence) (n : ℕ) : (prefixesAt S n).Finite` | proved | counting |
| `MLTest` | 222 | `structure MLTest where level : ℕ → Set InfSequence; nested : ∀ m, level (m + 1) ⊆ level m; coverBound : ∀ (m n : ℕ), m ≤ n → (prefixesAt (level m) n).ncard ≤ 2 ^ (n - m)` | def | avoid as a hypothesis carrier |
| `passes_test` / `fails_test` | 237 / 241 | `def passes_test (s : InfSequence) (T : MLTest) : Prop := ∃ n, s ∉ T.level n` ; `def fails_test (s : InfSequence) (T : MLTest) : Prop := ∀ n, s ∈ T.level n` | def | — |
| `MLRandom` | 260 | `def MLRandom (s : InfSequence) : Prop := ∀ T : MLTest, passes_test s T` | def, **empty predicate** | never as a hypothesis |
| `singletonTest` | 270 | `noncomputable def singletonTest (s : InfSequence) : MLTest` | def | the witness that kills MLRandom |
| `mlrandom_false` | 296 | `theorem mlrandom_false (s : InfSequence) : ¬ MLRandom s` | proved | the tripwire |
| `encodeBoolListAsBytes` | 307 | `def encodeBoolListAsBytes (xs : List Bool) : List UInt8 := xs.map (fun b => if b then 1 else 0)` | def | bits → bytes |
| `encodeBoolListAsBytes_injective` | 323 | `theorem encodeBoolListAsBytes_injective : Function.Injective encodeBoolListAsBytes` | proved | counting |
| `K_bits` | 332 | `noncomputable def K_bits (U : UniversalInterpreter) (xs : List Bool) : ℕ := kolmogorovComplexity U (encodeBoolListAsBytes xs)` | def | K of a history prefix |
| `K_bits_eq_of_producible` | 348 | `theorem K_bits_eq_of_producible (U : UniversalInterpreter) (w₁ w₂ : List Bool) (h₁ : ∃ p, U.eval p = some (encodeBoolListAsBytes w₁)) (h₂ : ∃ p, U.eval p = some (encodeBoolListAsBytes w₂)) (heq : K_bits U w₁ = K_bits U w₂) : w₁ = w₂` | proved | counting |
| `UniversalInterpreter.IsUniversal` | 371 | `def UniversalInterpreter.IsUniversal (U : UniversalInterpreter) : Prop := ∀ x : List UInt8, ∃ p, U.eval p = some x` | def | surjectivity hypothesis |
| `K_bits_injective_of_universal` | 379 | `theorem K_bits_injective_of_universal (U : UniversalInterpreter) (hU : U.IsUniversal) (w₁ w₂ : List Bool) (heq : K_bits U w₁ = K_bits U w₂) : w₁ = w₂` | proved | counting; also the source of the degeneracy in trap T4 |
| `compressible_at_length_bounded` | 400 | `theorem compressible_at_length_bounded (U : UniversalInterpreter) (hU : U.IsUniversal) (n c : ℕ) : { w : List Bool \| w.length = n ∧ K_bits U w < c }.ncard ≤ c` | proved | "few strings are compressible" — the white-noise half of S3.5 |
| `compressible_at_length_bounded_pow` | 415 | `theorem compressible_at_length_bounded_pow (U : UniversalInterpreter) (hU : U.IsUniversal) (n c : ℕ) : { w : List Bool \| w.length = n ∧ K_bits U w < c }.ncard ≤ 2 ^ c` | proved | same, textbook-shaped |
| `compressibleAtLength` | 428 | `def compressibleAtLength (U : UniversalInterpreter) (m n : ℕ) : Set (List Bool) := { w : List Bool \| w.length = n ∧ K_bits U w + m < n }` | def | — |
| `compressibleAtLength_eq` | 434 | `theorem compressibleAtLength_eq (U : UniversalInterpreter) (m n : ℕ) (hmn : m ≤ n) : compressibleAtLength U m n = { w : List Bool \| w.length = n ∧ K_bits U w < n - m }` | proved | — |
| `kraft_counting_restricted` | 458 | `theorem kraft_counting_restricted (U : UniversalInterpreter) (hU : U.IsUniversal) (m n : ℕ) (hmn : m ≤ n) : (compressibleAtLength U m n).ncard ≤ 2 ^ (n - m)` | proved | — |
| `isIncompressible` | 474 | `noncomputable def isIncompressible (U : UniversalInterpreter) (s : InfSequence) : Prop := ∃ c : ℕ, ∀ n : ℕ, n ≤ K_bits U (seqPrefix s n) + c` | def | "white noise" stream, but see trap T5 (index units make it far weaker than the name) |
| `compressibilityLevel` | 491 | `noncomputable def compressibilityLevel (U : UniversalInterpreter) (m : ℕ) : Set InfSequence := { s \| ∃ n : ℕ, m ≤ n ∧ K_bits U (seqPrefix s n) + m < n }` | def | — |
| `compressibilityLevel_nested` | 497 | `theorem compressibilityLevel_nested (U : UniversalInterpreter) (m : ℕ) : compressibilityLevel U (m + 1) ⊆ compressibilityLevel U m` | proved | — |
| `extendWithFalse` / `seqPrefix_extendWithFalse` | 504 / 508 | `def extendWithFalse (w : List Bool) : InfSequence` ; `theorem seqPrefix_extendWithFalse (w : List Bool) : seqPrefix (extendWithFalse w) w.length = w` | proved | finite history → stream |
| `compressibleAtLength_subset_prefixesAt` | 521 | `theorem compressibleAtLength_subset_prefixesAt (U : UniversalInterpreter) (m n : ℕ) (hmn : m ≤ n) : compressibleAtLength U m n ⊆ prefixesAt (compressibilityLevel U m) n` | proved | — |
| `test_singleton_prefix` | 543 | `theorem test_singleton_prefix (T : MLTest) (m : ℕ) : (prefixesAt (T.level m) m).ncard ≤ 1` | proved | — |
| `test_prefix_unique` | 553 | `theorem test_prefix_unique (T : MLTest) (m : ℕ) (s₁ s₂ : InfSequence) (h₁ : s₁ ∈ T.level m) (h₂ : s₂ ∈ T.level m) : seqPrefix s₁ m = seqPrefix s₂ m` | proved | — |
| `test_failure_prefix_bound` | 569 | `theorem test_failure_prefix_bound (T : MLTest) (s : InfSequence) (hfail : ∀ m, s ∈ T.level m) (m n : ℕ) (hmn : m ≤ n) : seqPrefix s n ∈ prefixesAt (T.level m) n ∧ (prefixesAt (T.level m) n).ncard ≤ 2 ^ (n - m)` | proved | — |
| `mlrandom_implies_incompressible` | 587 | `theorem mlrandom_implies_incompressible (U : UniversalInterpreter) (s : InfSequence) (hrand : MLRandom s) : isIncompressible U s` | proved **vacuously** (`absurd hrand (mlrandom_false s)`) | none |
| `EffectiveMLTest` | 621 | `structure EffectiveMLTest (U : UniversalInterpreter) extends MLTest where codeBound : ℕ; codeBound_spec : ∀ (m : ℕ) (w : List Bool), w ∈ prefixesAt (toMLTest.level m) m → K_bits U w ≤ codeBound` | def | see trap T4 |
| `EffectiveMLRandom` | 635 | `noncomputable def EffectiveMLRandom (U : UniversalInterpreter) (s : InfSequence) : Prop := ∀ T : EffectiveMLTest U, passes_test s T.toMLTest` | def, **degenerate** | see trap T4 |
| `MLRandom_implies_EffectiveMLRandom` | 641 | `theorem MLRandom_implies_EffectiveMLRandom (U : UniversalInterpreter) (s : InfSequence) (h : MLRandom s) : EffectiveMLRandom U s` | proved, vacuous premise | none |
| `effective_test_failure_gives_K_bound` | 650 | `theorem effective_test_failure_gives_K_bound (U : UniversalInterpreter) (T : EffectiveMLTest U) (s : InfSequence) (hfail : ∀ m, s ∈ T.toMLTest.level m) : ∀ m, K_bits U (seqPrefix s m) ≤ T.codeBound` | proved | used in my degeneracy check |
| `incompressible_implies_effective_random` | 668 | `theorem incompressible_implies_effective_random (U : UniversalInterpreter) (s : InfSequence) (hinc : isIncompressible U s) : EffectiveMLRandom U s` | proved | see trap T4: its conclusion already holds for every s when U is universal |
| `spectral_gap_is_compressible` | 761 | `theorem spectral_gap_is_compressible (U : UniversalInterpreter) : ∃ c : ℕ, ∀ spec : FiniteSpectrum, K_bits U [hasGap spec] ≤ c` | proved | template for "a one-bit answer has bounded K" |

### 1.3 AlgorithmicProbability.lean

| name | line | exact signature | status | use |
|---|---|---|---|---|
| `KraftInequalityHolds` | 197 | `def KraftInequalityHolds (programs : Set ℕ) (length : ℕ → ℕ) : Prop := (∑' (p : programs), (1 / 2 : ℝ) ^ (length p.val)) ≤ 1` | def | the only place a code LENGTH function exists in the subsystem |
| `KraftInequalityHolds.empty_programs` | 205 | `theorem KraftInequalityHolds.empty_programs (length : ℕ → ℕ) : KraftInequalityHolds (∅ : Set ℕ) length` | proved | — |
| `KraftInequalityHolds.of_summable_le_one` | 221 | `theorem KraftInequalityHolds.of_summable_le_one (programs : Set ℕ) (length : ℕ → ℕ) (h : (∑' (p : programs), (1 / 2 : ℝ) ^ (length p.val)) ≤ 1) : KraftInequalityHolds programs length` | proved (`:= h`, identity) | — |
| `KraftInequalityHolds.placeholder_unconditional` | 248 | `theorem KraftInequalityHolds.placeholder_unconditional (programs : Set ℕ) (length : ℕ → ℕ) (h_codeword_bridge : ∃ (α : Type) (_ : Fintype α) (_ : Nonempty α) (S : Finset (List α)) (f : programs ≃ S), InformationTheory.UniquelyDecodable (S : Set (List α)) ∧ Fintype.card α = 2 ∧ ∀ p : programs, (f p).val.length = length p.val) : KraftInequalityHolds programs length` | proved via Mathlib `kraft_mcmillan_inequality`; `assert_no_sorry` :566 | a finite uniquely-decodable compressor code satisfies Kraft — the bridge to Shannon code lengths |
| `KraftInequalityHolds.placeholder` | 293 | same signature as above | alias | — |
| `PrefixFreeSet` | 311 | `structure PrefixFreeSet where programs : Set ℕ; length : ℕ → ℕ; kraft_inequality : KraftInequalityHolds programs length` (carries `@[nolint vacuousDecl]`) | def | name promises prefix-freeness; type has only the Kraft sum (trap T7) |
| `PrefixFreeInterpreter` | 328 | `structure PrefixFreeInterpreter extends PrefixFreeSet where eval : ℕ → Option (List UInt8)` | def | a coded decoder with lengths |
| `unaryKraft` | 338 | `theorem unaryKraft : KraftInequalityHolds Set.univ (fun p => p + 1)` | proved | worked example |
| `unaryPrefixFreeInterpreter` | 360 | `noncomputable def unaryPrefixFreeInterpreter : PrefixFreeInterpreter` (programs `Set.univ`, length `p + 1`, eval `some (List.replicate p 0)`) | def | a concrete non-degenerate compressor: `0^n` costs `n+1` bits — a ready "dark room" toy |
| `prefixFreeInterpreter_nonempty` | 366 | `theorem prefixFreeInterpreter_nonempty : Nonempty PrefixFreeInterpreter` | proved; `assert_pure_kernel` :370 | — |
| `solomonoffPrior` | 393 | `noncomputable def solomonoffPrior (U : PrefixFreeInterpreter) (x : List UInt8) : ℝ := ∑' (p : ℕ), if U.eval p = some x then (2 : ℝ) ^ (-(U.length p : ℤ)) else 0` | def | M(x); see trap T6 before using |
| `solomonoffPrior_nonneg` | 397 | `theorem solomonoffPrior_nonneg (U : PrefixFreeInterpreter) (x : List UInt8) : 0 ≤ solomonoffPrior U x` | proved | — |
| `ComputableMeasure` | 429 | `structure ComputableMeasure (U : PrefixFreeInterpreter) where prob : List UInt8 → ℝ; nonneg : ∀ x, 0 ≤ prob x; descriptionLength : ℕ; dominated_by_prior : ∀ x, prob x ≤ (2 : ℝ) ^ (descriptionLength : ℤ) * solomonoffPrior U x` | def | name promises computability; type carries none (trap T8) |
| `priorComputableMeasure` | 469 | `noncomputable def priorComputableMeasure (U : PrefixFreeInterpreter) : ComputableMeasure U` | def | inhabitation only |
| `computableMeasure_nonempty` | 476 | `theorem computableMeasure_nonempty (U : PrefixFreeInterpreter) : Nonempty (ComputableMeasure U)` | proved; `assert_pure_kernel` :481 | — |
| `solomonoff_dominance` | 522 | `theorem solomonoff_dominance : ∀ (U : PrefixFreeInterpreter) (μ : ComputableMeasure U), ∃ (c : ℝ) (_ : 0 < c), ∀ (x : List UInt8), solomonoffPrior U x ≥ c * μ.prob x` | proved; definitional repackaging per its own docstring :513-519 | do not present as the Li-Vitanyi theorem |

### 1.4 BornRuleFromBits.lean

Only two declarations touch this subsystem; the rest is Hilbert-space Born-rule material
(`bornProbability` :195, `sorkin_third_order_vanishes` :259, `EnvariancePrinciple` :297 — a
`def : Prop` that is never proved or assumed in this file) and is not relevant to the paper.

| name | line | exact signature | status | use |
|---|---|---|---|---|
| `born_rule_from_algorithmic_probability` | 347 | `theorem born_rule_from_algorithmic_probability (U : PrefixFreeInterpreter) (n : ℕ) (amplitudes : Fin n → ℂ) (encode : Fin n → List UInt8) (μ : ComputableMeasure U) (h_born : ∀ i, μ.prob (encode i) = Complex.normSq (amplitudes i)) : ∃ C : ℝ, 0 < C ∧ ∀ i, Complex.normSq (amplitudes i) ≤ C * solomonoffPrior U (encode i)` | proved; inherits the repackaging status of `solomonoff_dominance` | none for this paper |
| `solomonoff_bounds_born_probability` | 404 | `theorem solomonoff_bounds_born_probability (U : PrefixFreeInterpreter) (n : ℕ) (amplitudes : Fin n → ℂ) (encode : Fin n → List UInt8) (μ : ComputableMeasure U) (h_born : ∀ i, μ.prob (encode i) = Complex.normSq (amplitudes i)) : ∀ i, 0 < Complex.normSq (amplitudes i) → 0 < solomonoffPrior U (encode i)` | proved | none |

### 1.5 New lemmas compiled in this pass (scratch, not in tree)

File: `META/schmidhuber-scope-2026-10-04/probes/algoinfo_01_checks.lean`, namespace
`PhysProof.SchmidhuberScope`. One deprecation warning (`push_neg`), zero errors.

| name | statement | role |
|---|---|---|
| `K_le_of_eval` | `U.eval p = some x → kolmogorovComplexity U x ≤ p` | any code word upper-bounds K |
| `K_le_compressor` | `CanSimulate U V c → V.eval p = some x → kolmogorovComplexity U x ≤ p + c` | the "compressor bounds K" lemma, index units |
| `canSimulate_refl`, `canSimulate_trans` | `CanSimulate U U 0`; constants add under composition | preorder structure |
| `seqPrefix_inj_len` | `seqPrefix s m = seqPrefix s n → m = n` | helper |
| `effectiveMLRandom_of_universal` | `U.IsUniversal → ∀ s, EffectiveMLRandom U s` | degeneracy (trap T4) |
| `not_effectiveMLRandom_null` | for `eval := fun _ => none`, `∀ s, ¬ EffectiveMLRandom nullInterp s` | degeneracy, other side |
| `not_isIncompressible_null` | same interpreter, `∀ s, ¬ isIncompressible nullInterp s` | degenerate model check |
| `badPF_prior_zero` + `badPF_halts` | a `PrefixFreeInterpreter` with `eval 0 = some []` and `solomonoffPrior badPF [] = 0` | trap T6 |
| `K_lt_card` | `U.IsUniversal → { w : List Bool \| K_bits U w < c }.ncard ≤ c` | K is an index (trap T1) |

---------------------------------------------------------------------------------------------

## 2. Traps

**T1. K is a program index, not a length.** `kolmogorovComplexity` returns the least `p : ℕ`.
For universal U it is injective on strings (`K_bits_injective_of_universal` :379), so at most `c`
strings in total have `K < c` (compiled `K_lt_card`). Every statement of the paper is in BITS
("number of bits saved", "fewer and fewer bits"). Using this K directly would silently put the
compression-progress reward on an exponential scale. The file's docstring at :166-168 says
"the natural number p itself, which corresponds to description length via standard encoding" —
that correspondence is not formalized anywhere.

**T2. K = 0 for unproducible strings.** The `else 0` branch (:181) makes a string no program
outputs look maximally compressible. Any Schmidhuber-style statement "compressor improved, so
code got shorter" is falsified by an interpreter that simply stops producing the history. Every
new statement needs a producibility hypothesis or an `Option`/`WithTop`-valued code length.

**T3. `K_not_computable` is not uncomputability** (:320). No computability predicate; arbitrary
`f`; `U` quantified inside. It cannot support the paper's S1 claim. Its name is kept for
historical stability and the caveat is in its docstring.

**T4. `EffectiveMLRandom` is degenerate in both directions (new, compiled).**
For any `IsUniversal` U, EVERY sequence is `EffectiveMLRandom U` (`effectiveMLRandom_of_universal`):
a failing effective test would force infinitely many distinct prefixes into the finite set
`{w | K_bits U w ≤ codeBound}`, contradicting injectivity of K. For the never-halting interpreter
NO sequence is (`not_effectiveMLRandom_null`, via `singletonTest` with `codeBound := 0`).
Consequences: (a) `incompressible_implies_effective_random` (:668) has a conclusion that holds
without its hypothesis whenever U is universal; (b) the "correct Schnorr equivalence
`EffectiveMLRandom ↔ isIncompressible`" announced at :726-728 would, for universal U, assert every
sequence is incompressible — the (→) direction listed there as future work should be refuted or
re-stated before anyone attempts it (I did not prove it false; whether some universal U has a
compressible sequence in index units is not checked). The file's narrative (:76) calls
`EffectiveMLRandom` "the correct notion". Do not use it to model "white noise".
This is a finding about a tracked file; I changed nothing.

**T5. `isIncompressible` in index units is much weaker than its name.** It asks
`n ≤ K(s↾n) + c` with K an index. A length-lexicographic enumerator has K(w) ≥ 2^|w| − 1, so
there every sequence, including all-zeros, would satisfy it (reasoning only, uncompiled). The
predicate cannot separate the paper's "dark room" from "white noise".

**T6. `solomonoffPrior` ignores `programs` and Kraft gives no summability.** The sum (:394) ranges
over all `p : ℕ` with `U.eval p = some x`, not over `p ∈ U.programs`; `KraftInequalityHolds` is a
`tsum ≤ 1`, true by default when the series diverges. Compiled counterexample: `badPF` has a
halting program for `[]` and prior `0` on `[]`. So "M(x) ≥ 2^{-|p|} whenever p outputs x", and
with it any coding-theorem direction, is FALSE as typed. The docstring property list (:387-390)
marks these "not yet proved"; the first and third are not provable for the structure as defined.

**T7. `PrefixFreeSet` does not say prefix-free.** Fields: a set, a length function, a Kraft sum.
No codewords, no prefix relation, no link between a program number and its length
(`@[nolint vacuousDecl]` at :310).

**T8. `ComputableMeasure` carries no computability, and `solomonoff_dominance` is its field
divided by 2^k** (docstring :513-519; established upstream of this task). The same applies to
both BornRuleFromBits theorems.

**T9. `bfInterpreter` is the never-halting interpreter** (:195-200, `eval := fun p => none`,
self-described placeholder). The name and the `K_bits` docstring ("relative to the BF
interpreter", :326) suggest a concrete reference machine exists. It does not: K relative to
`bfInterpreter` is identically 0. There is no concrete universal interpreter in the subsystem,
and no proof that any `UniversalInterpreter` satisfies `IsUniversal` (grep: no producer;
constructing one, e.g. a bijection ℕ ≃ List UInt8, is a few lines — uncompiled).

**T10. `MLRandom` is empty** (`mlrandom_false` :296; established upstream). Two in-file theorems
(:587, :641) take it as a hypothesis and are vacuous.

**T11. `CanSimulate` has no non-trivial producer.** Nothing in the tree proves `CanSimulate U V c`
for a specific pair. `invariance_theorem` is therefore a conditional whose hypotheses are only
known inhabited by `U₁ = U₂` (compiled refl). And by T1 the additive-index form is the wrong
shape for a compiler overhead of k bits.

**T12. Header vs body drift.** KolmogorovComplexity.lean header (:9, :39, :45) says the BF program
is "95 characters" and (:132) "verified by native_decide"; the body (:210-245) corrects this to
29 top-level nodes / 102 instructions and `decide`. MartinLofRandomness.lean desc (:8) says
"random iff ... iff incompressible"; the body proves one direction of a degenerate predicate.
Quote bodies, not headers.

---------------------------------------------------------------------------------------------

## 3. Gaps (what a compression-progress development needs and does not find here)

Line estimates are my guesses, not measurements.

G1. **Length-valued code/compressor type.** A structure with a decoder on bit strings
`dec : List Bool → Option (List Bool)` and code length = `List.length` of the code word, or
equivalently `Nat.size` of the index. ~40-80 lines for the definition, `len ≤` lemma, and the
relation `Klen U x = Nat.size (kolmogorovComplexity U x)`-style bridge. Without it nothing in the
paper is in bits.

G2. **Named `K_le_of_eval` / `K_le_compressor`.** Compiled here; 15 lines to land.

G3. **Existence of incompressible strings.** For universal U and every n, some length-n `w` has
`K_bits U w ≥ 2^n − 1` (index form) / code length ≥ n (length form). Needs
`{w | w.length = n}.ncard = 2^n` (not in these files; `bool_lists_length_finite` :181 gives only
finiteness) plus `compressible_at_length_bounded` :400. ~30-50 lines. Uncompiled.

G4. **A concrete `IsUniversal` interpreter** and a concrete non-trivial `CanSimulate` pair.
~20-40 lines for an enumeration-based one. Without it every theorem with `hU : U.IsUniversal`
has an uninhabited-as-far-as-the-tree-shows hypothesis (satisfiable in principle, obviously).

G5. **Conditional complexity K(x|y)**: needs an interpreter with a side-input,
`eval : ℕ → List UInt8 → Option (List UInt8)`. Definition + `K(x|y) ≤ K(x) + c` under a
simulation hypothesis: ~60-100 lines. Needed for B(D | O, t) if "given O's current knowledge"
is read as conditioning.

G6. **Subadditivity K(xy) ≤ K(x)+K(y)+c.** False for plain K without a log term in the standard
theory; in this tree it is not even statable in the right unit (T1). A hypothesis-form version
("U has a pairing combinator with overhead c") is ~40 lines; the honest standard statement needs
prefix codes or the `+ 2 log` term: ~150+ lines on top of G1. This is the lemma the paper's
S3.11-3.13 ("shorter than the sum of the lengths of the descriptions of the parts") leans on.

G7. **Real uncomputability of K, upper semicomputability.** Requires tying an interpreter to
`Nat.Partrec.Code.eval` (Mathlib) and a Berry-paradox or halting reduction. I estimate 300-600
lines; this is the only item here that is a genuine build-queue project rather than plumbing.
The paper's S1 sentence "there is no general way of finding the shortest program" compiles to
exactly this and cannot be cited from `K_not_computable`.

G8. **Repair of `solomonoffPrior`** (sum over `programs`, summability from a real prefix-free
code) before any coding-theorem statement `K(x) ≈ −log M(x)`. Changing a published definition is
a tracked-file edit with downstream consumers in BornRuleFromBits; out of scope here.

G9. **Time-indexed compressor.** Nothing here has a family of interpreters indexed by time; the
instrument_00 identity uses an abstract `C : ℕ → ℕ → ℝ`. A bridge
`C s t := (code length of seqPrefix h t under compressor s)` needs G1.

---------------------------------------------------------------------------------------------

## 4. Hooks (theorem ideas this subsystem enables, with the paper section each would compile)

All uncompiled unless marked.

H1. **Compressor code length upper-bounds K** — S1/S2 principle 2 ("the shortest program is the
ideal; a compressor approximates it from above"). Compiled today in index units
(`K_le_compressor`). Honest label: holds for ANY decoder the reference machine simulates;
computability plays no role in the statement.

H2. **Compression progress is bounded by the gap to K** — S3.4/S3.13/S6 ("additional compression
progress is impossible"; "does the intrinsic reward vanish as predictions become perfect").
With `C s t` = code index/length of the length-t history under compressor s, each dominated via
H1 by `K + c`: total progress on a FIXED datum D from step 0 to n is
`C 0 D − C n D ≤ C 0 D − K_U(D) + c` (integers; note the `+ c` cannot be dropped). Corollary: a
ℕ-valued non-increasing code length has only finitely many strict improvements, at most `C 0 D`
of them — "a known joke is not funny any more" as a finiteness theorem. The corollary needs no K
at all (well-foundedness of ℕ), which should be said plainly; the K version adds the sharper
budget. ~30 lines on top of G2.

H3. **Dark room is boring** — S3.5. For the concrete `unaryPrefixFreeInterpreter` (:360) the
all-zeros history `0^n` has code length exactly `n+1` under a fixed compressor and the
compressor never changes: progress identically 0. Better: a one-line decoder gives it bounded
code length, so the lifetime progress budget from H2 is a constant independent of n. Needs G1
for the bit-unit statement.

H4. **White noise is boring** — S3.5. For universal U, all but at most `c` strings of length n
have `K ≥ c` (`compressible_at_length_bounded` :400, in-tree, proved). Combined with H1 run
backwards (uncompiled): any compressor V simulated with overhead c₀ can give a V-code below `m`
only to strings with `K_U < m + c₀`, of which there are at most `m + c₀`; so the fraction of length-n data on which ANY simulated compressor can
ever make large progress is small. This is the counting form of "apparently incompressible data
yields no progress"; it is a statement about most strings, not about a random source, and avoids
`MLRandom`/`EffectiveMLRandom` entirely (T4, T10). Index units today; bit units after G1.

H5. **Observer-relativity up to a constant** — S3.8-3.10 ("any objective theory of what is good
art must take the subjective observer as a parameter"). `invariance_theorem` (:407) says two
mutually-simulating observers disagree about K by a bounded amount; the paper's point is the
contrapositive regime: observers with DIFFERENT current compressors (no bounded mutual
simulation) can disagree unboundedly. A two-interpreter witness in the style of `auxInterp`
(:271) gives an explicit pair where the same datum has code 0 for one and arbitrarily large for
the other. ~25 lines. Honest label: construction, not a theorem about real observers.

H6. **Subadditivity as a DEFINITION of "creative" data, not a theorem** — S3.11-3.13. Since
K-subadditivity is unavailable (G6), define `IsCompressionGain C x y := C (x ++ y) < C x + C y`
for an abstract code-length function and prove it is (i) observer-dependent (H5-style witness),
(ii) impossible when C is additive over concatenation (e.g. the per-symbol code of
`encodeBoolListAsBytes`-like compressors). Keeps the paper's claim typed without asserting a
false or unprovable inequality about K.

H7. **Tripwire theorems to land alongside any new module** — not from the paper, from T4/T6:
`effectiveMLRandom_of_universal` and `badPF_prior_zero` are compiled and could be placed in-tree
as guards so no compression-progress statement is ever hung on `EffectiveMLRandom` or on a
`solomonoffPrior` lower bound. Requires the owner's decision (tracked-file change).

H8. **What should NOT be compiled from here**: S1 "no general way to find the shortest program"
(G7 missing; `K_not_computable` is not it); S3.2 consciousness (no hook in this subsystem);
anything of the form "MLRandom s → no progress" (vacuous by `mlrandom_false`); anything citing
`solomonoff_dominance` as support for "the compressor converges to the true distribution".

DONE
