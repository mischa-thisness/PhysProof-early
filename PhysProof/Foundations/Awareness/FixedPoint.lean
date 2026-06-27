/- @dashboard
id: awareness_kleene_fixed_point
label: AWARENESS · Kleene fixed-point anchor for A1 (§7)
phase: 10
difficulty: medium
blocks:
blockedBy: awareness_capstone
desc: Paper §7 "fixed point of its own action" compiled as a distinct Lean predicate (Kleene's Second Recursion Theorem applied to the alphabetizer's universal interpreter), separate from A1's representability claim in Core. Since s647 the predicate quantifies only over code-computed operators (SRT's computability hypothesis, rendered in-system via ComputedByCode) — the earlier unrestricted quantifier was false for any non-degenerate interpreter. Both theorems proved axiom-free at the declared (stub) witness level since s314; honest unconditional companion closed by rfl, guarded by assert_no_sorry + assert_pure_kernel.
relevance: Closes the §7 metaphor-vs-math gap identified in the V1.2 audit. A1 formalises representability (s-m-n / admissible numbering); HasKleeneFixedPoint formalises the distinct SRT fixed-point claim. The former physproof_alphabetizer_kleene_srt_axiom was retired in s314; the INTENDED rich witness (Mathlib's Nat.Partrec.Code.fixed_point₂ plus the ItFromBit compiler bridge) remains future work.
diffRationale: Two definitions (ComputedByCode, added s647, + HasKleeneFixedPoint) + two theorems (the s314 retirement removed the original instance-specific axiom); both theorems closed at the declared witness level by rfl. Zero sorrys, zero axioms. Session-247 convention respected.
ref: Papers/awareness/ §7 (V2, April 2026); Kleene 1938; Moschovakis 2010; Yanofsky 2003; Mathlib Nat.Partrec.Code.fixed_point₂ (PartrecCode.lean:1022).
url: https://physproof.thisness.us/awareness
links:
  - The Participatory Proof (paper) | https://physproof.thisness.us/awareness | paper
  - Moschovakis · Kleene's amazing second recursion theorem | https://doi.org/10.2178/bsl/1275737008 | paper
  - Yanofsky · Universal approach to self-referential paradoxes | https://arxiv.org/abs/math/0305282 | paper
-/

/- NARRATIVE
This module pins down a slippery phrase from The Participatory Proof: the claim that PhysProof's "alphabetizer" is a fixed point of its own action. Version 1 of the paper used that phrase loosely, and a V1.2 audit noticed it conflates two genuinely different classical results. Representability (the s-m-n theorem / admissible numbering of Kleene 1938) says the alphabetizer has a code in its own alphabet, which AlphabetizationClosure in Core.lean already formalizes; Kleene's Second Recursion Theorem says every computable operator on codes has a fixed code. To keep these honestly distinct, the file defines a new predicate HasKleeneFixedPoint S, stating that for every operator F on code-lists that is itself computed by some code of the system (the ComputedByCode hypothesis, added in session 647 — SRT's computability hypothesis rendered in-system) there exists a code c whose interpreter behaviour matches that of F c, separate from the A1 representability claim. The session-647 audit showed the earlier unrestricted quantification over ALL operators was a misformalization of SRT: classically, any interpreter with two behaviourally distinct codes admits a non-computable operator with no fixed point, so the unrestricted predicate would have forced the interpreter to be behaviourally code-constant — true only of the stub witness, and unprovable at the intended level. Two theorems then establish it for physproofSystem: physproof_alphabetizer_has_kleene_fixed_point_unconditional, proved by taking c = [] and rfl, and physproof_alphabetizer_has_kleene_fixed_point, which simply reuses it. This is pure metatheoretic scaffolding with no direct experimental coupling. Critically, the proof holds only at the DECLARED witness level, where the stub interpreter returns [] for all inputs; the INTENDED level (the real Brainfuck gap-detector routed through Mathlib's Nat.Partrec.Code.fixed_point₂ via the ItFromBit bridge) remains open future work. The file contains zero proof-term sorrys and zero axioms; the former physproof_alphabetizer_kleene_srt_axiom was retired in session 314, and assert_pure_kernel plus assert_no_sorry guard both theorems.
-/

/- PLAIN
Imagine a labeling machine that prints a sticker for every part in a workshop — and the theorem here says there is always a sticker the machine can print **for itself**, one that loops back to describe the very machine doing the printing. This file pins down that "a thing can name and rebuild itself" guarantee, the formal license behind a system referring to its own description. The self-portrait on that sticker is still only a rough sketch here: the loop closes at a stub level, while the fully drawn machine is left as open work.
confidence: 64
breaks: The drawing implies a concrete self-printing machine, but the proof is a trivial stub fixed point (c = []) discharged via an invoked recursion theorem, not a constructed self-printer.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="14" y="30" width="24" height="26" rx="2" stroke="var(--text2)"/>
  <line x1="18" y1="37" x2="34" y2="37" stroke="var(--text2)"/>
  <line x1="38" y1="44" x2="44" y2="44" stroke="var(--green)"/>
  <rect x="44" y="36" width="22" height="16" rx="1.5" stroke="var(--green)"/>
  <rect x="48" y="39" width="10" height="10" rx="1" stroke="var(--amber)" stroke-dasharray="2.4 2.4"/>
  <circle cx="53" cy="44" r="1.4" fill="var(--amber)" stroke="var(--amber)"/>
  <polyline points="55,36 55,18 26,18 26,30" stroke="var(--green)" stroke-width="2"/>
  <line x1="23" y1="27" x2="26" y2="30" stroke="var(--green)"/>
  <line x1="29" y1="27" x2="26" y2="30" stroke="var(--green)"/>
</svg>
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
  behaviour. This is what `HasKleeneFixedPoint` below formalises — with
  the computability of `F` carried explicitly by the `ComputedByCode`
  hypothesis since session 647. (The pre-s647 version quantified over
  ALL operators, which is classically FALSE for any interpreter with two
  behaviourally distinct codes: `F c := if B c = B c₀ then c₁ else c₀`
  has no fixed point. The unrestricted predicate held for the stub
  witness only because the stub interpreter is behaviourally
  code-constant, and the intended `Nat.Partrec.Code.fixed_point₂`
  retirement path — which requires computable `F` — could never have
  applied to it.)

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
`Alphabetizer → Nat.Partrec.Code` embedding. The s647 quantifier
restriction makes this path well-posed for the first time:
`fixed_point₂` takes a `Partrec₂` (computability) hypothesis, which
`ComputedByCode` is the in-system rendering of — the pre-s647
unrestricted statement was unprovable for any real universal
interpreter. See `docs/WITNESS-DEPTH.md` for the protocol.
-/

namespace PhysProof.Awareness

/-- **In-system computability of a code operator.** `F` is computed by a
    code if some program `cF` realises it through the system's own
    universal interpreter: running `interp` on `cF` with a code `c` as
    input yields `F c`. This is the in-system rendering of "`F` is a
    total computable operator" — exactly the hypothesis Kleene's Second
    Recursion Theorem requires (Mathlib's
    `Nat.Partrec.Code.fixed_point₂` takes the corresponding `Partrec₂`
    hypothesis). Added session 647. -/
def ComputedByCode (S : PhysicalAwareSystem)
    (F : List S.A.sym → List S.A.sym) : Prop :=
  ∃ cF : List S.A.sym, ∀ c : List S.A.sym, S.f.interp cF c = F c

/-- **Kleene fixed-point property for an alphabetizer.**

    For every *code-computed* operator `F` on codes in the alphabet
    (hypothesis `ComputedByCode S F`), there exists a code `c` whose
    behaviour under the universal interpreter agrees with the behaviour
    of `F c`. This is Kleene's Second Recursion Theorem applied to the
    alphabetizer's own interpreter.

    **Why the computability hypothesis is load-bearing (s647 fix).**
    SRT holds only for computable operators on codes. The pre-s647
    version of this predicate quantified over ALL
    `F : List S.A.sym → List S.A.sym`, which is classically false for
    any interpreter with two behaviourally distinct codes `c₀, c₁`: the
    (non-computable) operator `F c := if B c = B c₀ then c₁ else c₀`
    has no fixed point, so the unrestricted predicate was equivalent to
    "the interpreter is behaviourally code-constant" — true of the stub
    witness, false for any real universal interpreter, and unprovable
    via `Nat.Partrec.Code.fixed_point₂` (which requires computable
    `F`). Restricting to `ComputedByCode` operators makes the predicate
    a faithful SRT statement and the documented retirement path
    possible.

    **Distinct from `AlphabetizationClosure`.** Representability says
    "`f` has a code"; SRT says "every computable operator has a fixed
    code." V1 of the paper conflated them in the §7 "fixed point of its
    own action" phrasing. V2 separates them. -/
def HasKleeneFixedPoint (S : PhysicalAwareSystem) : Prop :=
  ∀ F : List S.A.sym → List S.A.sym, ComputedByCode S F →
    ∃ c : List S.A.sym, ∀ input : List S.A.sym,
      S.f.interp c input = S.f.interp (F c) input

/-! ## Capstone theorems -/

/-- **Theorem (honest unconditional).** At the DECLARED witness level
    (the `detectorAlphabetizer` in `PhysProof.lean`, whose `interp`,
    `enc`, and `f` are all `fun _ => []` / `fun _ _ => []` stubs), the
    Kleene fixed-point claim is discharged by taking `c := []`: both
    `S.f.interp [] input` and `S.f.interp (F []) input` reduce to `[]`
    by the stubs' definitional behaviour, for any operator `F` and any
    input. (The `ComputedByCode` hypothesis is not needed at this
    witness level — the stub interpreter is behaviourally code-constant,
    so every operator has a trivial fixed code; the hypothesis becomes
    load-bearing at the intended witness level.)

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
  intro _F _hF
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
