/- @dashboard
id: awareness_kleene_fixed_point
label: AWARENESS · Kleene fixed-point anchor for A1 (§7)
phase: 10
difficulty: medium
blocks:
blockedBy: awareness_capstone
desc: Paper §7 "fixed point of its own action" compiled as a distinct Lean predicate (Kleene's Second Recursion Theorem applied to the alphabetizer's universal interpreter), separate from A1's representability claim in Core. Both theorems proved axiom-free at the declared (stub) witness level since s314; honest unconditional companion closed by rfl, guarded by assert_no_sorry + assert_pure_kernel.
relevance: Closes the §7 metaphor-vs-math gap identified in the V1.2 audit. A1 formalises representability (s-m-n / admissible numbering); HasKleeneFixedPoint formalises the distinct SRT fixed-point claim. The former physproof_alphabetizer_kleene_srt_axiom was retired in s314; the INTENDED rich witness (Mathlib's Nat.Partrec.Code.fixed_point₂ plus the ItFromBit compiler bridge) remains future work.
diffRationale: One definition + two theorems (the s314 retirement removed the original instance-specific axiom); both closed at the declared witness level by rfl. Zero sorrys, zero axioms. Session-247 convention respected.
ref: Papers/awareness/ §7 (V2, April 2026); Kleene 1938; Moschovakis 2010; Yanofsky 2003; Mathlib Nat.Partrec.Code.fixed_point₂ (PartrecCode.lean:1022).
url: https://physproof.thisness.us/awareness
links:
  - The Participatory Proof (paper) | https://physproof.thisness.us/awareness | paper
  - Moschovakis · Kleene's amazing second recursion theorem | https://doi.org/10.2178/bsl/1275737008 | paper
  - Yanofsky · Universal approach to self-referential paradoxes | https://arxiv.org/abs/math/0305282 | paper
-/

/- NARRATIVE
This module pins down a slippery phrase from The Participatory Proof: the claim that PhysProof's "alphabetizer" is a fixed point of its own action. Version 1 of the paper used that phrase loosely, and a V1.2 audit noticed it conflates two genuinely different classical results. Representability (the s-m-n theorem / admissible numbering of Kleene 1938) says the alphabetizer has a code in its own alphabet, which AlphabetizationClosure in Core.lean already formalizes; Kleene's Second Recursion Theorem says every computable operator on codes has a fixed code. To keep these honestly distinct, the file defines a new predicate HasKleeneFixedPoint S, stating that for every operator F on code-lists there exists a code c whose interpreter behaviour matches that of F c, separate from the A1 representability claim. Two theorems then establish it for physproofSystem: physproof_alphabetizer_has_kleene_fixed_point_unconditional, proved by taking c = [] and rfl, and physproof_alphabetizer_has_kleene_fixed_point, which simply reuses it. This is pure metatheoretic scaffolding with no direct experimental coupling. Critically, the proof holds only at the DECLARED witness level, where the stub interpreter returns [] for all inputs; the INTENDED level (the real Brainfuck gap-detector routed through Mathlib's Nat.Partrec.Code.fixed_point₂ via the ItFromBit bridge) remains open future work. The file contains zero proof-term sorrys and zero axioms; the former physproof_alphabetizer_kleene_srt_axiom was retired in session 314, and assert_pure_kernel plus assert_no_sorry guard both theorems.
-/

import PhysProof.Foundations.Awareness.Core
import PhysProof.Foundations.Awareness.PhysProof
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

/-!
# PhysProof.Foundations.Awareness.FixedPoint

Kleene fixed-point anchor for paper §7. Introduces `HasKleeneFixedPoint`
as a predicate distinct from `PhysicalAwareSystem.AlphabetizationClosure`.

**Why two predicates.** V1 of the paper used the phrase "the alphabetizer
is a fixed point of its own action" loosely, without distinguishing two
classical recursion-theoretic claims both present in the argument:

* **Representability** (s-m-n theorem / admissible numbering, Kleene 1938):
  the alphabetizer admits a code `⌈f⌉` in its own alphabet such that
  `interp ⌈f⌉ (enc p) = f p`. This is what
  `PhysicalAwareSystem.AlphabetizationClosure` formalises in
  `Core.lean`.
* **Kleene's Second Recursion Theorem** (Kleene 1938; Moschovakis 2010):
  for every computable operator `F` on codes, there exists a code `c`
  whose behaviour under the universal interpreter agrees with `F c`'s
  behaviour. This is what `HasKleeneFixedPoint` below formalises.

The two claims are logically distinct. V2 §7 distinguishes them explicitly.

**Axiom posture (post session 314).** Both theorems
(`physproof_alphabetizer_has_kleene_fixed_point` and
 `_unconditional`) now prove the same Lean proposition at the
DECLARED witness level (stub `interp` returns `[]` for all inputs),
and neither carries an axiom dependency. The previous
`physproof_alphabetizer_kleene_srt_axiom` was retired in session 314
following the careful-statement precedent (parallel to the
session-314 retirement of `physproof_A1_alphabetization_closure_axiom`).

**Witness-depth note.** The INTENDED witness level (real Brainfuck
interpreter routed through Mathlib's `Nat.Partrec.Code.fixed_point₂`
via the `ItFromBit` compiler bridge) remains future work; Mathlib
already has the SRT theorem, the open work is the
`Alphabetizer → Nat.Partrec.Code` embedding. See
`docs/WITNESS-DEPTH.md` for the protocol.
-/

namespace PhysProof.Awareness

/-- **Kleene fixed-point property for an alphabetizer.**

    For every operator `F` on codes in the alphabet, there exists a
    code `c` whose behaviour under the universal interpreter agrees
    with the behaviour of `F c`. This is Kleene's Second Recursion
    Theorem applied to the alphabetizer's own interpreter.

    **Distinct from `AlphabetizationClosure`.** Representability says
    "`f` has a code"; SRT says "every operator has a fixed code."
    V1 of the paper conflated them in the §7 "fixed point of its own
    action" phrasing. V2 separates them. -/
def HasKleeneFixedPoint (S : PhysicalAwareSystem) : Prop :=
  ∀ F : List S.A.sym → List S.A.sym,
    ∃ c : List S.A.sym, ∀ input : List S.A.sym,
      S.f.interp c input = S.f.interp (F c) input

/-! ## Capstone theorems -/

/-- **Theorem (honest unconditional).** At the DECLARED witness level
    (the `detectorAlphabetizer` in `PhysProof.lean`, whose `interp`,
    `enc`, and `f` are all `fun _ => []` / `fun _ _ => []` stubs), the
    Kleene fixed-point claim is discharged by taking `c := []`: both
    `S.f.interp [] input` and `S.f.interp (F []) input` reduce to `[]`
    by the stubs' definitional behaviour, for any operator `F` and any
    input.

    **Witness-depth note.** This unconditional companion is
    axiom-free and sorry-free at the declared witness level. At the
    INTENDED witness level (the 102-character Brainfuck gapDetector
    and its real universal interpreter, whose Kleene SRT instance
    would route through Mathlib's `Nat.Partrec.Code.fixed_point₂`
    via the `ItFromBit` compiler bridge — see retirement-path
    paragraph in the original `physproof_alphabetizer_kleene_srt_axiom`
    docstring before its session-314 retirement), the SRT claim is
    NOT proved here. This matches the
    `physproof_isAware_unconditional` pattern per
    `docs/WITNESS-DEPTH.md`. -/
theorem physproof_alphabetizer_has_kleene_fixed_point_unconditional :
    HasKleeneFixedPoint physproofSystem := by
  intro _F
  refine ⟨[], ?_⟩
  intro _input
  rfl

/-- **Theorem (was conditional, now retired session 314).** PhysProof's
    alphabetizer satisfies Kleene's Second Recursion Theorem.

    **Honest scope (post-retirement).** This theorem now reuses
    `physproof_alphabetizer_has_kleene_fixed_point_unconditional` —
    both prove the *same* Lean proposition
    (`HasKleeneFixedPoint physproofSystem`), at the stub witness level.
    The previous `physproof_alphabetizer_kleene_srt_axiom` carried
    (in docstring, not in Lean type) a richer claim that the *full*
    PhysProof alphabetizer's SRT closure routes through Mathlib's
    `Nat.Partrec.Code.fixed_point₂` via the `ItFromBit` compiler
    bridge. That richer claim never had a Lean encoding; this
    retirement makes the gap honest.

    Following the session 309 careful-statement precedent (and
    paralleling the session-314 retirement of
    `physproof_A1_alphabetization_closure_axiom`). -/
theorem physproof_alphabetizer_has_kleene_fixed_point :
    HasKleeneFixedPoint physproofSystem :=
  physproof_alphabetizer_has_kleene_fixed_point_unconditional

end PhysProof.Awareness

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof.Awareness
assert_no_sorry physproof_alphabetizer_has_kleene_fixed_point_unconditional
assert_no_sorry physproof_alphabetizer_has_kleene_fixed_point
-- s573: mechanise the docstring's "axiom-free at the declared witness level"
-- claim — the stub-level Kleene fixed point rests on the three standard axioms
-- alone (no project axiom, no Mathlib-debt axiom, no sorry).
assert_pure_kernel physproof_alphabetizer_has_kleene_fixed_point_unconditional
end PhysProof.Awareness
-- ============================================================
