/- @dashboard
id: awareness_rich_witness
label: AWARENESS · rich A1 witness (real BF gap detector wired in)
phase: 10
difficulty: hard
blocks:
blockedBy: awareness_capstone, bf_gap_correctness
witness_level: intended
desc: The genuine A1 substrate the capstone's docstrings have promised since s258 — the 102-instruction Brainfuck gap detector, its verified fuel-bounded interpreter, and the unary spectrum encoding — packaged as a real Alphabetizer over the UInt8 alphabet. NonDegenerate + A1Rich definitions exclude the constant-map stub (stub_fails_A1Rich is a THEOREM); bf_unrestrictedSRT_false machine-checks why the pre-s647 unrestricted SRT quantifier was false for any real interpreter.
relevance: WITNESS-DEPTH.md concedes Lean cannot see the stub/intended gap because both levels prove the same proposition. This module ends that: A1Rich is a DIFFERENT proposition, the stub provably fails it, and the intended witness (gapDetectorUnary_correct, sorry-free since the 2026-06 audit) provably satisfies its closure half. The in-repo "Phase 2.2 BF-alphabet restructure" carry-forward (PhysProof.lean) is executed here additively — physproofSystem itself is untouched.
diffRationale: One decode bridge (bytes → bfParse), one fuel-policy interpreter, the closure theorem routed through gapDetectorUnary_correct, two non-degeneracy probes, the stub-exclusion pair, and the unrestricted-SRT refutation. decodeProgram_gapCode is decide +kernel since s787 (it was native_decide, mirroring parse_unary's idiom, on the false premise that WF-recursive bfParse is beyond the kernel); it and bfInterp_empty_probe now carry assert_pure_kernel too.
ref: gapDetectorUnary_correct (GapCorrectness.lean:313); parse_unary (GapDetector.lean:592); docs/WITNESS-DEPTH.md; Papers/awareness/ §5.1
url: https://physproof.thisness.us/awareness
links:
  - The Participatory Proof (paper) | https://physproof.thisness.us/awareness | paper
  - Wheeler, It from Bit | https://en.wikipedia.org/wiki/John_Archibald_Wheeler#It_from_bit | wiki
-/

/- NARRATIVE
Since session 258 the AWARENESS capstone's docstrings have named their intended A1
witness — the 102-instruction Brainfuck gap detector — while the proved theorem
used a constant-empty stub, and docs/WITNESS-DEPTH.md conceded the type system
cannot tell the two apart because they prove the same proposition. This module
dissolves that concession by making the intended level a DIFFERENT proposition.
It defines NonDegenerate (the alphabetizer is not behaviourally constant: two
states with different outputs, two codes with different interpreter behaviour)
and A1Rich := AlphabetizationClosure ∧ NonDegenerate, then proves both halves of
the separation. Downward: the declared stub physproofSystem provably FAILS A1Rich
(stub_fails_A1Rich) — the first time the witness-depth gap is a theorem rather
than a docstring. Upward: the real substrate satisfies it — bfInterp is a genuine
fuel-bounded interpreter (bytes decode through the verified bfParse via the
byteToChar bridge; the fuel policy 25·n+1200 is exactly the bound
gapDetectorUnary_correct proves sufficient), and bfInterp_gapCode_closure shows
running the gap detector's own code word on any encoded spectrum reproduces the
hasGap verdict — a real symbolic-execution fact, not an rfl on constants.
The module also lands bf_unrestrictedSRT_false: for this interpreter, the
pre-s647 UNRESTRICTED Kleene-fixed-point quantifier is refutable via the explicit
diagonal operator srtDiagonal — machine-checking, on the actual rich instance,
the s647 audit's classical argument for why ComputedByCode restriction was
necessary and not cosmetic. Honesty posture, revised s787: decodeProgram_gapCode
was closed by native_decide, mirroring parse_unary's idiom in GapDetector.lean,
and this paragraph used to say its downstream theorems "trust the compiler" and
therefore deliberately carried assert_no_sorry but NOT assert_pure_kernel. That
was measured and the premise did not hold — decide +kernel closes it, and
bfInterp_empty_probe, with axiom traces of exactly propext, Classical.choice,
Quot.sound. Both now carry assert_pure_kernel. An earlier revision of this same
paragraph then claimed the residual compiler trust was irreducible — the fuelled
interpreter runs reached through gapDetectorUnary_correct, 23 generated axioms
from the BF execution lemmas. That was the session's FOURTH false trust-claim and
it fell the same afternoon: fuel is an upper bound, not a step count, so plain
kernel `decide` closes those runs in about a second each. physproof_isAwareRich
is now pure (33 axioms to 3), as is it_from_bit, and NOTHING in the rich A1
chain is compiler-trusted. See docs/AXIOM-LEDGER.md and heartbeat 513. The interpreter is TOTAL by fuel
bounding — this is stated openly: it is not a universal partial interpreter, and
the Partrec/SRT embedding remains blocked by exactly that total-vs-partial
signature mismatch (see FixedPoint.lean's witness-depth note).
-/

/- PLAIN
The old awareness certificate said "this kitchen can reproduce its own recipe
book" but demonstrated it with a blank book — technically self-reproducing,
because blank copies blank. This module writes the real demonstration: a genuine
102-step recipe (the Brainfuck gap detector) that, run through a genuine kitchen
(the verified interpreter with a measured time budget), reproduces the house
verdict on every menu you feed it. And it adds the rule the blank book can never
pass: a **real** recipe book must contain at least two different recipes that
cook differently. The blank-book kitchen provably fails that rule — so "stub
pass" and "real pass" are now two different exams, not one exam with two moods.
confidence: 85
breaks: the recipe metaphor underplays the fuel bound — the kitchen only guarantees dishes that finish within a pre-declared time budget, which is exactly why this interpreter is honest-but-not-universal (the total-vs-partial boundary the SRT embedding is blocked on).
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="8" y="14" width="22" height="30" rx="2" stroke="var(--text2)" stroke-dasharray="3 3"/>
  <line x1="13" y1="24" x2="25" y2="24" stroke="var(--text2)" stroke-dasharray="2 3"/>
  <line x1="34" y1="29" x2="44" y2="29" stroke="var(--red)"/>
  <line x1="39" y1="24" x2="39" y2="34" stroke="var(--red)"/>
  <rect x="50" y="14" width="22" height="30" rx="2" stroke="var(--green)"/>
  <line x1="54" y1="22" x2="68" y2="22" stroke="var(--green)"/>
  <line x1="54" y1="28" x2="66" y2="28" stroke="var(--amber)"/>
  <line x1="54" y1="34" x2="68" y2="34" stroke="var(--green)"/>
  <line x1="54" y1="40" x2="63" y2="40" stroke="var(--amber)"/>
  <path d="M18 52 q22 16 44 0" stroke="var(--green)"/>
  <path d="M58 50 l4 4 l-4 4" stroke="var(--green)"/>
  <text x="40" y="72" font-size="8" fill="var(--text2)" stroke="none" text-anchor="middle">0 1 1 0 1</text>
</svg>
-/

import PhysProof.Foundations.Awareness.Core
import PhysProof.Foundations.Awareness.PhysProof
import PhysProof.Foundations.ItFromBit.GapCorrectness
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option linter.style.longLine false

/-!
# PhysProof.Foundations.Awareness.RichWitness

**The rich A1 substrate**: the real Brainfuck gap detector wired into a genuine
`Alphabetizer`, plus the `NonDegenerate`/`A1Rich` predicates that make the
stub/intended witness distinction a *type-level* distinction.

**What is proved here.**
1. `bfInterp_gapCode_closure` — the gap detector's code word, run through the
   real fuel-bounded interpreter on any encoded spectrum, reproduces the
   `hasGap` verdict. This is `gapDetectorUnary_correct` repackaged as the A1
   closure equation; the mathematical content is the s-era symbolic-execution
   proof, not an `rfl` on constants.
2. `stub_fails_A1Rich` — the declared-witness capstone system `physproofSystem`
   provably fails the rich predicate. The witness-depth gap, previously prose,
   is now a theorem.
3. `bf_unrestrictedSRT_false` — the pre-s647 unrestricted SRT quantifier is
   FALSE for this interpreter (explicit diagonal operator), vindicating the
   s647 `ComputedByCode` restriction on the actual rich instance.

**What is NOT claimed.** `bfInterp` is total by fuel policy (25·n + 1200, the
exact bound `gapDetectorUnary_correct` proves sufficient); it is not a universal
partial interpreter, and no Kleene-SRT positive claim is made at this level —
the `Alphabetizer → Nat.Partrec.Code` embedding stays open for the structural
total-vs-partial reason documented in `FixedPoint.lean`.
-/

namespace PhysProof.Awareness

open PhysicalAwareSystem

/-! ## The byte↔char bridge and the fuel-bounded interpreter -/

/-- Bytes to characters (ASCII range only in practice; BF source uses 8 symbols). -/
def byteToChar (b : UInt8) : Char := Char.ofNat b.toNat

/-- Characters to bytes (the code words below only ever use the 8 ASCII BF chars). -/
def charToByte (c : Char) : UInt8 := UInt8.ofNat c.toNat

/-- Decode a code word (bytes) to a BF program through the repo's verified parser
    `bfParse` (roundtrip theorem `parse_instrListToString`, Brainfuck.lean). -/
def decodeProgram (code : List UInt8) : Option (List BFInstruction) :=
  bfParse (String.ofList (code.map byteToChar))

/-- The interpreter's fuel policy: `25·|input| + 1200`, the exact linear bound
    `gapDetectorUnary_correct` proves sufficient for the gap detector on unary
    encodings. Making the policy input-dependent keeps `bfInterp` total —
    honestly documented as fuel-bounded totality, NOT universality. -/
def bfFuelPolicy (input : List UInt8) : Nat := input.length * 25 + 1200

/-- **The rich universal-ish interpreter** (fuel-bounded, hence total): decode
    the code word via `bfParse`, run the verified BF interpreter under the fuel
    policy, return the output (or `[]` on parse failure / fuel exhaustion).

    The `[]` fallback is a design commitment, stated openly: a non-program or a
    non-terminating-within-fuel program behaves like the silent program. The
    closure and non-degeneracy theorems below never hide in the fallback — the
    gap-detector runs complete within policy fuel by `gapDetectorUnary_correct`. -/
def bfInterp (code input : List UInt8) : List UInt8 :=
  ((decodeProgram code).bind fun prog =>
    bfRunOnInput prog input (bfFuelPolicy input)).getD []

/-- The gap detector's code word: the 102-character BF source, as bytes. -/
def gapCode : List UInt8 := gapDetectorUnaryStr.toList.map charToByte

/-- The intended alphabetizer output: the `hasGap` verdict as a one-byte word. -/
def gapOutput (spec : FiniteSpectrum) : List UInt8 :=
  [if hasGap spec then 1 else 0]

/-- Decoding the gap detector's byte word recovers its AST.

    Trust base, corrected in session 787. This was `native_decide`, on the
    reasoning that a concrete-literal parse fact through well-founded-recursive
    `bfParse` was out of the kernel's reach. It is not: `decide +kernel` closes
    it and the re-proved axiom trace is exactly
    `[propext, Classical.choice, Quot.sound]`. Plain `decide` does not suffice —
    well-founded recursion blocks the elaborator's definitional unfolding — but
    `decide +kernel` routes the `Decidable` instance through the kernel's own
    evaluator. This theorem is therefore kernel-checked and now carries
    `assert_pure_kernel` rather than the compiler-trust caveat it used to. -/
theorem decodeProgram_gapCode :
    decodeProgram gapCode = some gapDetectorUnaryAST := by
  decide +kernel

/-! ## The closure theorem (rich A1, existential half) -/

/-- **Rich alphabetization closure, concretely.** Running the gap detector's own
    code word through the real interpreter on any encoded spectrum reproduces
    the `hasGap` verdict. The content is `gapDetectorUnary_correct` — the
    sorry-free symbolic-execution theorem — reaching the A1 equation shape for
    the first time. -/
theorem bfInterp_gapCode_closure (spec : FiniteSpectrum) :
    bfInterp gapCode (encodeUnary spec) = gapOutput spec := by
  have hrun := gapDetectorUnary_correct spec (bfFuelPolicy (encodeUnary spec))
    (by unfold bfFuelPolicy; exact le_rfl)
  unfold bfInterp
  rw [decodeProgram_gapCode]
  show (bfRunOnInput gapDetectorUnaryAST (encodeUnary spec)
    (bfFuelPolicy (encodeUnary spec))).getD [] = gapOutput spec
  rw [hrun]
  rfl

/-! ## Non-degeneracy: the predicate the stub cannot satisfy -/

/-- **Non-degeneracy of an aware system's alphabetizer.** Two conjuncts, each
    refutable for constant-map models:
    1. the alphabetizer output distinguishes at least two states;
    2. the interpreter realises at least two behaviourally distinct codes.

    Both fail for the constant-`[]` stub (`stub_not_nonDegenerate`) and for any
    thermostat-style constant model. **Honest scope**: this excludes the
    *canonical constant models*, not every adversarial re-encoding — the paper
    §8.1 Putnam/Goodhart concession stands unchanged. -/
def NonDegenerate (S : PhysicalAwareSystem) : Prop :=
  (∃ p q : S.P.state, S.f.f p ≠ S.f.f q) ∧
  (∃ c₀ c₁ x : List S.A.sym, S.f.interp c₀ x ≠ S.f.interp c₁ x)

/-- **A1 at the rich witness grade**: closure (the Core A1) *and* non-degeneracy.
    This is a strictly stronger proposition than `AlphabetizationClosure` — the
    stub satisfies the latter and refutes the former (`stub_fails_A1Rich`). -/
def A1Rich (S : PhysicalAwareSystem) : Prop :=
  PhysicalAwareSystem.AlphabetizationClosure S ∧ NonDegenerate S

/-- Rich A1 implies the Core A1 — the grade ladder points downward. -/
theorem A1Rich.toClosure {S : PhysicalAwareSystem} (h : A1Rich S) :
    PhysicalAwareSystem.AlphabetizationClosure S := h.1

/-- Any system whose alphabetizer output is constant fails `NonDegenerate`. -/
theorem not_nonDegenerate_of_constant_f (S : PhysicalAwareSystem)
    (hf : ∀ p q : S.P.state, S.f.f p = S.f.f q) : ¬ NonDegenerate S := by
  rintro ⟨⟨p, q, hpq⟩, -⟩
  exact hpq (hf p q)

/-- **The declared-witness stub fails non-degeneracy.** `physproofSystem`'s
    alphabetizer maps every state to `[]`, so no two states are distinguished. -/
theorem stub_not_nonDegenerate : ¬ NonDegenerate physproofSystem :=
  not_nonDegenerate_of_constant_f _ (fun _ _ => rfl)

/-- **The witness-depth gap, as a theorem.** The system witnessing the declared
    capstone `physproof_isAware` provably FAILS the rich A1 predicate. Until
    this module, the stub/intended distinction lived in docstrings and
    `docs/WITNESS-DEPTH.md` ("the type system cannot distinguish these two
    levels"); `A1Rich` is the type-level distinction, and this is the
    separation's downward half. The upward half (a system satisfying `A1Rich`)
    is assembled in `Rich.lean` from `bfInterp_gapCode_closure` +
    `bf_nondegenerate_*` below. -/
theorem stub_fails_A1Rich : ¬ A1Rich physproofSystem :=
  fun h => stub_not_nonDegenerate h.2

/-! ## The BF substrate satisfies both non-degeneracy conjuncts -/

/-- Probe input: the encoded spectrum `{0, 2}` — ground state present, level 1
    absent, level 2 present — the canonical gapped spectrum. -/
def probeInput : List UInt8 := encodeUnary [0, 2]

/-- The verdict function distinguishes the gapped spectrum `[0,2]` from the
    gapless `[0]` — conjunct 1 of `NonDegenerate` for the BF substrate. -/
theorem gapOutput_nonconstant : gapOutput [0, 2] ≠ gapOutput [0] := by
  decide

/-- The empty program produces no output on the probe — computed fact.
    Was `native_decide` on the ground that `bfParse` (inside `decodeProgram`)
    uses well-founded recursion "the kernel cannot reduce definitionally".
    Half right, corrected s787: it blocks the *elaborator's* definitional
    unfolding, so plain `decide` fails, but `decide +kernel` closes it and the
    axiom trace comes back `[propext, Classical.choice, Quot.sound]`. -/
theorem bfInterp_empty_probe : bfInterp [] probeInput = [] := by
  decide +kernel

/-- The gap detector answers `[1]` (gap present) on the probe. -/
theorem bfInterp_gapCode_probe : bfInterp gapCode probeInput = [1] := by
  have h := bfInterp_gapCode_closure [0, 2]
  rw [show gapOutput [0, 2] = [1] from by decide] at h
  exact h

/-- The interpreter realises two behaviourally distinct codes — conjunct 2 of
    `NonDegenerate` for the BF substrate. (Contrast: the stub interpreter is
    behaviourally code-constant, which is exactly why the pre-s647 unrestricted
    SRT predicate held for it and only it.) -/
theorem bfInterp_two_distinct_codes :
    bfInterp gapCode probeInput ≠ bfInterp [] probeInput := by
  rw [bfInterp_gapCode_probe, bfInterp_empty_probe]
  decide

/-! ## The packaged substrate (assembled into a full system in `Rich.lean`) -/

/-- The rich physical substrate: states are finite spectra (the gap detector's
    input domain), evolution is trivial (unused by A1–A4; stated openly), and
    the temperature is the 295 K silicon ambient the declared instance uses. -/
def bfSubstrate : PhysicalSystem where
  state := FiniteSpectrum
  evolution := id
  temperature := 295

/-- The byte alphabet. `UInt8` has decidable equality; BF source, unary
    encodings, and verdict bytes all live in one alphabet — no Char detour. -/
def bfAlphabet : DiscreteAlphabet where
  sym := UInt8
  decEq := inferInstance

/-- **The rich alphabetizer**: the real interpreter, the real unary encoder, the
    real `hasGap` verdict. Every field is a computable function with a verified
    correctness theorem behind it — no constant maps. -/
def bfAlphabetizer : Alphabetizer bfSubstrate bfAlphabet where
  interp := bfInterp
  enc := encodeUnary
  f := gapOutput

/-- The A1 closure equation, packaged at the `Alphabetizer` level for
    `Rich.lean`'s system assembly: the gap detector's code word is the `⌈f⌉`
    the Core docstring has always described. -/
theorem bfAlphabetizer_closure :
    ∃ code : List UInt8, ∀ spec : FiniteSpectrum,
      bfAlphabetizer.interp code (bfAlphabetizer.enc spec) =
        bfAlphabetizer.f spec :=
  ⟨gapCode, bfInterp_gapCode_closure⟩

/-! ## The unrestricted-SRT refutation (vindicating the s647 fix) -/

/-- The explicit diagonal operator from the s647 audit's classical argument,
    instantiated on the rich interpreter: swap behaviour classes at the probe. -/
def srtDiagonal (c : List UInt8) : List UInt8 :=
  if bfInterp c probeInput = [] then gapCode else []

/-- **The pre-s647 unrestricted SRT quantifier is FALSE for the rich
    interpreter.** `srtDiagonal` has no fixed code: any candidate `c` is silent
    on the probe exactly when its image is loud, and conversely.

    This machine-checks, on the actual rich instance, the classical argument
    recorded in `FixedPoint.lean` for why the s647 `ComputedByCode` restriction
    was necessary — the unrestricted predicate held for the stub only because
    the stub interpreter is behaviourally code-constant. It also reclassifies
    the FixedPoint witness-depth note: the intended-level SRT claim is not
    merely "future work"; without the computability hypothesis it is
    *refutable*, and with it, it awaits the `Alphabetizer → Nat.Partrec.Code`
    embedding that the total-vs-partial signature mismatch blocks. -/
theorem bf_unrestrictedSRT_false :
    ¬ ∀ F : List UInt8 → List UInt8,
        ∃ c : List UInt8, ∀ input : List UInt8,
          bfInterp c input = bfInterp (F c) input := by
  intro hall
  obtain ⟨c, hc⟩ := hall srtDiagonal
  have h := hc probeInput
  by_cases hce : bfInterp c probeInput = []
  · have hFc : srtDiagonal c = gapCode := by unfold srtDiagonal; rw [if_pos hce]
    rw [hFc, bfInterp_gapCode_probe, hce] at h
    exact absurd h (by decide)
  · have hFc : srtDiagonal c = [] := by unfold srtDiagonal; rw [if_neg hce]
    rw [hFc, bfInterp_empty_probe] at h
    exact hce h

-- Inline probes (CLAUDE.md Core Principle 6).
#check bfInterp_gapCode_closure
#check stub_fails_A1Rich
example : hasGap [0, 2] = true := by decide
example : hasGap [0] = false := by decide
example : gapCode.length = 102 := by decide
example : bfInterp gapCode (encodeUnary [0, 5, 7]) = [1] := by
  rw [bfInterp_gapCode_closure [0, 5, 7]]
  decide

end PhysProof.Awareness

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards.
-- Pure-kernel is asserted ONLY for results not routed through
-- decodeProgram_gapCode's native_decide (compiler-trust posture
-- disclosed in the NARRATIVE block and the theorem docstring).
namespace PhysProof.Awareness
assert_no_sorry decodeProgram_gapCode
assert_no_sorry bfInterp_gapCode_closure
assert_no_sorry stub_not_nonDegenerate
assert_no_sorry stub_fails_A1Rich
assert_no_sorry gapOutput_nonconstant
assert_no_sorry bfInterp_empty_probe
assert_no_sorry bfInterp_gapCode_probe
assert_no_sorry bfInterp_two_distinct_codes
assert_no_sorry bfAlphabetizer_closure
assert_no_sorry bf_unrestrictedSRT_false
assert_no_sorry not_nonDegenerate_of_constant_f
assert_pure_kernel stub_not_nonDegenerate
assert_pure_kernel stub_fails_A1Rich
assert_pure_kernel not_nonDegenerate_of_constant_f
assert_pure_kernel gapOutput_nonconstant
-- s787: kernel-checked via `decide +kernel`; purity now build-enforced.
assert_pure_kernel decodeProgram_gapCode
assert_pure_kernel bfInterp_empty_probe
end PhysProof.Awareness
-- ============================================================
