/- @dashboard
id: fuel_bounded_agree_bf
label: Fuel-Bounded Agreement on the Brainfuck Interpreter (it_from_bit as an instance)
phase: 10
difficulty: medium
blocks:
blockedBy: verification_asymmetry, bf_it_from_bit, bf_gap_correctness, bf_interpreter
witness_level: intended
domain: metamathematics
desc: The decidable half of the verification asymmetry stated DIRECTLY on PhysProof's fuel-bounded Brainfuck interpreter, so that it_from_bit is literally an instance of it rather than an analogue. (i) BFFuelBoundedAgree S fuel p p' — two BF programs agree on every input in a finite set S within a fuel budget — is a finite conjunction of Option (List UInt8) equalities and its Decidable instance is inferred; it is reflexive, symmetric, transitive and antitone in S. (ii) The specification gap in miniature, with its one exception named: at fuel 0 every pair of NONEMPTY programs agrees vacuously (bfFuelBoundedAgree_zero_of_ne_nil), because bfRun p s 0 = none for p ≠ [] — but the empty program halts at fuel 0 with output [] (bfRunOnInput_nil_zero). (iii) A halted run is stable under more fuel: bfRun p s k = some t → bfRun p s (k + n) = some t (bfRun_add_of_eq_some, induction on fuel), with corollaries for bfRunOnInput and for agreement of halted runs (bfFuelBoundedAgree_of_le). (iv) BFFuelBoundedMeets S enc fuel p oracle — a program meets a specification, written on the physics side and reached through an encoder — is decidable for the same reason; two programs meeting one oracle agree on the encoded set. (v) THE INSTANCE: with gapOracle spec := some [if hasGap spec then 1 else 0], the 102-instruction gap detector meets gapOracle on every finite set of spectra at every fuel above each member's bound (gapDetector_meets_gapOracle, from gapDetectorUnary_correct); meeting gapOracle is exactly the it_from_bit equivalence for any program (it_from_bit_of_meets); and it_from_bit itself is recovered statement-for-statement through the layer (it_from_bit_via_meets). (vi) The decidable half made literal — gapDetector_meets_gapOracle_three_spectra closes by pure-kernel decide on three spectra at fuel 1400 in about 70 ms of kernel time. (vii) The limit: agreement on every finite set at every budget is extensional equality of bfRunOnInput (bfRunOnInput_eq_iff_forall_bfFuelBoundedAgree). (viii) THE BITMAP INSTANCE (s905): the equivalence is encoder-general (it_from_bit_of_meets', pure kernel, from which the unary form is re-derived), and the 32-byte bitmap detector meets gapOracle on every finite set of spectra whose levels are below 256 at every fuel of at least 40000 (gapDetectorBitmap_meets_gapOracle, from gapDetectorBitmap_correct, with it_from_bit_bitmap_on_finset and it_from_bit_via_meets_bitmap as the twins of the unary chain and a kernel-executed instance on [0, 2] in about a second) — but those three theorems are COMPILER-TRUSTED, inheriting 17 native_decide sites (23 at s905) through gapDetectorBitmap_correct, so they carry assert_no_sorry and assert_native_axiom_count (not assert_pure_kernel), while the encoder-general theorem, the unary instance and the bitmap fuel-monotonicity twin are pure kernel. Zero sorrys; no axiom declared and no native_decide in this file; every theorem except the three that go through gapDetectorBitmap_correct is assert_pure_kernel-guarded.
relevance: VerificationAsymmetry (s902) proved the needle/haystack asymmetry for Mathlib's partial-recursive codes and said, in its narrative, that it_from_bit lives in the finite decidable regime "by analogy" — the Brainfuck interpreter was never the object of FuelBoundedAgree. TegmarkIPAM's bridge C25 (a_self_exported_algorithm_exists) rests on that analogy. This module removes it: the agreement predicate is stated on bfRunOnInput itself, the gap detector is shown to meet a specification written on FiniteSpectrum through the unary encoder, and it_from_bit is re-derived as the singleton instance. Because bfRun is structural recursion on fuel, the kernel executes the interpreter under decide — the path Mathlib's well-founded evaln cannot take — so the "decidable half" is not just decidable in principle but kernel-checked in practice, with the wall-time measured and recorded.
diffRationale: Medium by the carry-forward's own estimate; in the event every statement closed on its first probe. The one named risk — fuel monotonicity of a halted run — is a two-case induction on fuel generalising program and state, because bfRun is structural on fuel and bfRun p s 0 = some t forces p = []. The it_from_bit instance is an eta-expansion of gapDetectorUnary_correct once the specification predicate is generalised over an encoder, which is what lets the oracle live on spectra (where hasGap is defined) while the program runs on bytes — no decode-of-unary lemma is needed. Zero sorrys, zero axioms. The s905 bitmap instance is the same eta-expansion on gapDetectorBitmap_correct with the e < 256 side condition carried on the members of the Finset; its trust grade is that theorem's (17 native_decide sites, 23 at s905), not this file's, and the guards say so.
ref: Tegmark, IPAM 2026 lecture (YouTube nRrt7AczYV4) 37:03–38:36 and 42:14–43:15; Tegmark & Omohundro, arXiv:2309.01933 (2023); Dalrymple et al., arXiv:2405.06624 (2024); Wheeler, Information, Physics, Quantum (1990); Winskel, The Formal Semantics of Programming Languages (1993) ch. 4; PhysProof docs/AXIOM-LEDGER.md §3 (s787)
url: https://physproof.thisness.us/extractable-fraction
links:
  - The Extractable Fraction, Compiled (paper) | https://physproof.thisness.us/extractable-fraction | paper
  - Tegmark & Omohundro 2023, Provably safe systems | https://arxiv.org/abs/2309.01933 | paper
  - Dalrymple et al. 2024, Towards Guaranteed Safe AI | https://arxiv.org/abs/2405.06624 | paper
  - Tegmark, IPAM 2026 lecture (YouTube nRrt7AczYV4) | https://www.youtube.com/watch?v=nRrt7AczYV4 | paper
  - Wheeler 1990, Information, Physics, Quantum | https://philpapers.org/rec/WHEIPQ | paper
  - Brainfuck | https://en.wikipedia.org/wiki/Brainfuck | wiki
-/

/- NARRATIVE
VerificationAsymmetry (session 902) proved both halves of Tegmark's needle/haystack
asymmetry for Mathlib's partial-recursive codes, and its decidable half —
FuelBoundedAgree S k c c' := ∀ n ∈ S, evaln k c n = evaln k c' n — was the finite
regime in which, the narrative said, PhysProof's own it_from_bit lives. That was an
analogy: evaln is Mathlib's step-bounded evaluator for Nat.Partrec.Code, and the
102-instruction Brainfuck gap detector is run by a different machine, bfRun, whose
fuel is a different fuel. TegmarkIPAM's bridge C25, a_self_exported_algorithm_exists,
inherits the analogy. This module states fuel-bounded agreement on the Brainfuck
interpreter itself and shows that it_from_bit is an instance of it — literally, by
re-deriving it through the new layer — without encoding Brainfuck programs as
partial-recursive codes (the carry-forward named that encoding as the risk to avoid).

AGREEMENT ON THE INTERPRETER (`BFFuelBoundedAgree`, `instDecidableBFFuelBoundedAgree`,
`bfFuelBoundedAgree_refl`, `_symm`, `_trans`, `_mono`). Two programs p, p' agree on a
finite set S of input byte-lists within fuel budget `fuel` when bfRunOnInput p inp fuel
= bfRunOnInput p' inp fuel for every inp ∈ S. This is a Finset-bounded conjunction of
equalities in Option (List UInt8), so its Decidable instance is inferred by unfolding.
It is an equivalence relation on programs for each (S, fuel), and antitone in S.

THE SPECIFICATION GAP, WITH ITS EXCEPTION (`bfRun_zero_of_ne_nil`,
`bfRunOnInput_zero_of_ne_nil`, `bfFuelBoundedAgree_zero_of_ne_nil`,
`bfRunOnInput_nil_zero`). Mathlib's evaln 0 c n is none for every code, so on that
side every pair agrees at fuel 0. On the Brainfuck side the statement is true of every
NONEMPTY program — bfRun p s 0 = none when p ≠ [] — and false of exactly one program:
the empty one, which halts at fuel 0 with output []. The vacuity theorem carries both
ne_nil hypotheses and the exception is recorded as a theorem of its own rather than
absorbed into a weaker statement. Dalrymple et al.'s "substantial gap between what was
specified and what was intended" is the content of the first; the honesty of the
second is that a zero-step budget does certify one thing.

A HALTED RUN IS STABLE UNDER MORE FUEL (`bfRun_nil`, `bfRun_add_of_eq_some`,
`bfRun_of_eq_some_of_le`, `bfRunOnInput_of_eq_some_of_le`, `bfFuelBoundedAgree_of_le`).
This was the carry-forward's named risk and it closed on the first probe: bfRun is
structural recursion on fuel, so induction on k generalising the program and the state
works, with the base case forced to p = [] by bfRun p s 0 = some t, and the step case
a single case split on bfExecOne p s. So a certificate at fuel k is a certificate at
every larger fuel, and two halted runs that agree keep agreeing. The inline test uses
this to lift a kernel-checked run at fuel 1400 to fuel 5000 without re-running the
interpreter.

MEETING A SPECIFICATION THROUGH AN ENCODER (`BFFuelBoundedMeets`,
`instDecidableBFFuelBoundedMeets`, `bfFuelBoundedAgree_of_meets`,
`bfFuelBoundedMeets_of_le`). The specification is written on the physics side — an
oracle α → Option (List UInt8) on a type α of physical objects — and the program is
graded through an encoder α → List UInt8. Decidable for the same reason as agreement;
two programs meeting one oracle agree on the encoded set; and a met specification
whose values are all `some` stays met at every larger fuel. The generalisation over
the encoder is the whole trick: it is exactly the shape of gapDetectorUnary_correct,
so no decode-of-unary lemma is needed.

THE INSTANCE (`gapOracle`, `gapOracle_isSome`, `gapDetector_meets_gapOracle`,
`it_from_bit_of_meets`, `it_from_bit_on_finset`, `it_from_bit_via_meets`,
`gapDetector_meets_gapOracle_of_le`). With gapOracle spec := some [if hasGap spec then 1
else 0], the gap detector meets gapOracle on every finite set of spectra at every fuel
above each member's bound — that is gapDetectorUnary_correct, member by member. Meeting
gapOracle is exactly the it_from_bit equivalence, for ANY program: hasGap_iff_
finiteSpectrumHasGap turns the oracle's Boolean into the propositional gap. And
it_from_bit itself is recovered statement-for-statement as the singleton instance.
So TegmarkIPAM's C25 no longer rests on an analogy between two fuels: the self-exported
algorithm meets a decidable, fuel-bounded specification on the very interpreter that
runs it.

THE DECIDABLE HALF, LITERALLY (`gapDetector_meets_gapOracle_three_spectra`). Three
spectra — [0, 2], [0, 1, 2], [0, 3, 5, 7] — at fuel 1400, closed by pure-kernel decide
and locked by assert_pure_kernel. Measured: about 70 ms of kernel type-checking for the
whole statement, against the ~1 s per run recorded in session 787 — fuel is an upper
bound and the detector halts after a few hundred steps. The same fact is proved a
second time from the theorem, with the fuel hypothesis discharged by decide, so the
executed run and the proved bound are seen to agree.

THE BITMAP INSTANCE, AND ITS TRUST GRADE (`it_from_bit_of_meets'`,
`gapDetectorBitmap_meets_gapOracle`, `it_from_bit_bitmap_on_finset`,
`it_from_bit_via_meets_bitmap`, `gapDetectorBitmap_meets_gapOracle_of_le`; session 905).
The proof of it_from_bit_of_meets never used anything about encodeUnary, so the
equivalence is now stated for any encoder and the unary theorem is re-derived from it.
The 32-byte bitmap detector then meets gapOracle through encodeBitmap on every finite
set of spectra whose levels are all below 256, at every fuel of at least 40000 — that is
gapDetectorBitmap_correct member by member, with the side condition carried on the
members of the Finset rather than folded into the encoder. The trust grade differs, and
is stated rather than smoothed over: #print axioms on gapDetectorBitmap_correct lists 17
generated native_decide axioms beyond the standard three (2 in GapCorrectnessComputation,
1 in GapCorrectnessStructureNative, 14 in GapCorrectnessStructureScanChecks; measured on
2026-11-09 and pinned by assert_native_axiom_count at the end of this file; session 905
counted 23, and session 904 and 2026-11-09 conversions to kernel decide brought it down; the
measurements behind their retention are in docs/AXIOM-LEDGER.md §3), so the three theorems that go
through it are compiler-trusted and carry assert_no_sorry and assert_native_axiom_count
(not assert_pure_kernel), while the encoder-general
theorem and the fuel-monotonicity twin — which name the bitmap program but never its
correctness proof — are pure kernel like the unary instance. The kernel-executed
instance on [0, 2] at fuel 40000 closes by decide +kernel in about a second: fuel is an
upper bound, and the bitmap program halts after a few thousand steps.

THE LIMIT (`bfRunOnInput_eq_iff_forall_bfFuelBoundedAgree`). Agreement on every finite
set at every budget is extensional equality of bfRunOnInput — the Brainfuck form of
eval_eq_of_forall_fuelBoundedAgree. The undecidable predicate is the limit of the
decidable ones here too; this module does not prove a Rice theorem for Brainfuck and
does not claim one.

Honest scope. (1) Nothing here encodes Brainfuck into Nat.Partrec.Code; the two
FuelBoundedAgree predicates are siblings, not one predicate. (2) The oracle is on
FiniteSpectrum, not on byte-lists; a program that meets gapOracle through encodeUnary
or encodeBitmap is certified on encoded inputs only, and this module says nothing about
its behaviour on byte-lists that are not encodings. (3) The fuel-0 exception is real and
is stated, not smoothed over. (4) Nothing is claimed about the extractable fraction,
intelligence, or the truth of Tegmark's conjecture; the module makes one bridge theorem
literal. (5) The bitmap instance is compiler-trusted through gapDetectorBitmap_correct and
is guarded as such; nothing here converts those native_decide sites to kernel decide.
-/

/- PLAIN
Last session proved that checking a program's answer is cheap and finding one is not, but it proved it about a textbook machine, and then said "and our toy computer lives in the same cheap-to-check world" — a comparison, not a theorem. This file makes the comparison a theorem by grading the toy computer in its own language. Pick a finite list of inputs and a step budget; two programs agree if they give the same answer on every listed input within the budget, and a program meets a specification if its answers match an answer key. Because the toy computer's step counter is a plain countdown, the proof checker itself can run the programs and grade them — three physics spectra, graded in about a fourteenth of a second. Three smaller facts sit alongside: a program that has already stopped does not change its mind when given more time; a zero-step budget certifies nothing about any real program, so all real programs "agree" — except the empty program, which is honestly finished before it starts; and agreeing on every finite list at every budget is the same as being the same function. The payoff is that the repository's flagship result — a physics question answered by a 102-instruction program — is now literally one line on this answer sheet, not a program that merely resembles one.
confidence: 82
breaks: "grading" here is equality of Option (List UInt8) values on a Finset, and "the checker runs the program" means the kernel reduces a structurally fuel-recursive interpreter under decide; the answer key lives on spectra and is reached through an encoder, so the grade certifies the program only on encoded inputs, and nothing is said about inputs that are not encodings.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="6" y="14" width="18" height="12" rx="2" stroke="var(--text2)"/>
  <text x="9" y="23" font-size="7" fill="var(--text3)" stroke="none">BF</text>
  <rect x="6" y="54" width="18" height="12" rx="2" stroke="var(--text2)"/>
  <text x="9" y="63" font-size="7" fill="var(--text3)" stroke="none">BF'</text>
  <line x1="24" y1="20" x2="40" y2="20" stroke="var(--text2)"/>
  <line x1="24" y1="60" x2="40" y2="60" stroke="var(--text2)"/>
  <line x1="40" y1="20" x2="40" y2="60" stroke="var(--text2)"/>
  <circle cx="40" cy="28" r="2" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="40" cy="40" r="2" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="40" cy="52" r="2" fill="var(--green)" stroke="var(--green)"/>
  <line x1="48" y1="28" x2="60" y2="28" stroke="var(--green)"/>
  <line x1="48" y1="40" x2="60" y2="40" stroke="var(--green)"/>
  <line x1="48" y1="52" x2="60" y2="52" stroke="var(--green)"/>
  <path d="M64 12 a10 10 0 1 1 -0.1 0" stroke="var(--amber)"/>
  <line x1="64" y1="12" x2="64" y2="8" stroke="var(--amber)"/>
  <line x1="64" y1="12" x2="69" y2="15" stroke="var(--amber)" stroke-width="2"/>
  <text x="56" y="70" font-size="7" fill="var(--text3)" stroke="none">fuel</text>
</svg>
-/

/- REFERENCES
PAPER: Tegmark, "Neural network interpretability: symmetry, geometry and formal verification", IPAM lecture, recorded 2026-09-01 (YouTube nRrt7AczYV4)
  url: https://www.youtube.com/watch?v=nRrt7AczYV4
  "42:14–43:15: the needle/haystack asymmetry; 37:03–38:36: the Asymptotic Internal Transparency Conjecture. The decidable half of the asymmetry is here stated on the interpreter that runs PhysProof's own self-exported algorithm."

PAPER: Tegmark & Omohundro, "Provably safe systems: the only path to controllable AGI", arXiv:2309.01933 (2023)
  url: https://arxiv.org/abs/2309.01933
  doi: 10.48550/arXiv.2309.01933
  "§5: proofs 'are fast and simple to verify'. `gapDetector_meets_gapOracle_three_spectra` is the fast verification, executed by the kernel: about 70 ms for three spectra."

PAPER: Dalrymple, Skalse, Bengio, Russell, Tegmark, Seshia, Omohundro, Szegedy, Goldhaber, Ammann, Abate, Halpern, Barrett, Zhao, Zhi-Xuan, Wing, Tenenbaum, "Towards Guaranteed Safe AI: A Framework for Ensuring Robust and Reliable AI Systems", arXiv:2405.06624 (2024)
  url: https://arxiv.org/abs/2405.06624
  doi: 10.48550/arXiv.2405.06624
  "The specification gap — 'a substantial gap between what was specified and what was intended' — is `bfFuelBoundedAgree_zero_of_ne_nil`, with its one exception `bfRunOnInput_nil_zero` stated rather than hidden."

PAPER: Wheeler, "Information, Physics, Quantum: The Search for Links", in Zurek (ed.), Complexity, Entropy, and the Physics of Information, Addison-Wesley (1990)
  url: https://philpapers.org/rec/WHEIPQ
  "It from bit. `it_from_bit_via_meets` recovers PhysProof.it_from_bit statement-for-statement as the singleton instance of `BFFuelBoundedMeets`."

TEXTBOOK: Winskel, The Formal Semantics of Programming Languages (1993)
  url: https://doi.org/10.7551/mitpress/3054.001.0001
  doi: 10.7551/mitpress/3054.001.0001
  "Chapter 4: induction on the structure of an evaluation. `bfRun_add_of_eq_some` is an induction on the fuel of a structurally fuel-recursive interpreter."
-/

import PhysProof.Foundations.ItFromBit.ItFromBit
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel
import PhysProof.Util.AssertNativeCount

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

/-!
# PhysProof.Foundations.Interpretability.FuelBoundedAgreeBF

Fuel-bounded agreement stated directly on PhysProof's Brainfuck interpreter
(`bfRun` / `bfRunOnInput`, `Foundations/ItFromBit/Interpreter.lean`), and
`PhysProof.it_from_bit` as an instance of it. Companion to
`VerificationAsymmetry`, which states the same decidable half for Mathlib's
`Nat.Partrec.Code`; the two predicates are siblings, and nothing here encodes
Brainfuck into partial-recursive codes.

## Main definitions

- `BFFuelBoundedAgree S fuel p p'` : `∀ inp ∈ S, bfRunOnInput p inp fuel = bfRunOnInput p' inp fuel` — decidable
- `BFFuelBoundedMeets S enc fuel p oracle` : `∀ a ∈ S, bfRunOnInput p (enc a) fuel = oracle a` — decidable
- `gapOracle spec` : `some [if hasGap spec then 1 else 0]` — the specification the gap detector meets

## Main results

| Theorem | Reading |
|---|---|
| `bfFuelBoundedAgree_zero_of_ne_nil` | at fuel `0` every pair of nonempty programs agrees: the specification gap |
| `bfRunOnInput_nil_zero` | the one exception: the empty program halts at fuel `0` with output `[]` |
| `bfRun_add_of_eq_some` | a halted run is stable under more fuel |
| `bfFuelBoundedAgree_of_le` | agreement of halted runs is stable under more fuel |
| `bfFuelBoundedAgree_of_meets` | two programs meeting one oracle agree on the encoded set |
| `gapDetector_meets_gapOracle` | the gap detector meets `gapOracle` on every finite set of spectra |
| `it_from_bit_of_meets` | meeting `gapOracle` is the `it_from_bit` equivalence, for any program |
| `it_from_bit_via_meets` | `PhysProof.it_from_bit`, recovered through the layer |
| `gapDetector_meets_gapOracle_three_spectra` | the decidable half, executed by the kernel |
| `bfRunOnInput_eq_iff_forall_bfFuelBoundedAgree` | agreement at every finite budget is extensional equality |
| `it_from_bit_of_meets'` | the same equivalence for any encoder (pure kernel; the unary form is its instance) |
| `gapDetectorBitmap_meets_gapOracle` | the bitmap detector meets `gapOracle` on spectra below `256` — compiler-trusted |
| `it_from_bit_via_meets_bitmap` | the bitmap sibling of `it_from_bit`, through the layer — compiler-trusted |
| `gapDetectorBitmap_meets_gapOracle_of_le` | fuel monotonicity for the bitmap instance (pure kernel) |

## What is not claimed

No Rice theorem for Brainfuck. No statement about either gap detector on
byte-lists that are not unary or bitmap encodings. The bitmap instance is
compiler-trusted (17 `native_decide` sites through `gapDetectorBitmap_correct`,
pinned by `assert_native_axiom_count` below; session 905 counted 23); this module
does not convert them, and the guards below record the split. Nothing about the extractable
fraction or Tegmark's conjecture; the module makes the C25 bridge in
`Foundations/Metatheory/TegmarkIPAM.lean` (`a_self_exported_algorithm_exists`)
literal, where it was an analogy between two different fuels.
-/

namespace PhysProof.Interpretability

open PhysProof

/-! ## Fuel-bounded agreement on the interpreter -/

/-- **Fuel-bounded agreement on a finite input set, on the Brainfuck interpreter.**
    Programs `p`, `p'` agree on every input `inp ∈ S` within fuel budget `fuel`:
    `bfRunOnInput p inp fuel = bfRunOnInput p' inp fuel`. The Brainfuck sibling of
    `VerificationAsymmetry.FuelBoundedAgree`, stated on `bfRunOnInput` itself
    rather than on `Nat.Partrec.Code.evaln`. A finite conjunction of equalities in
    `Option (List UInt8)`, so its `Decidable` instance is inferred
    (`instDecidableBFFuelBoundedAgree`) — and, because `bfRun` is structural
    recursion on fuel, the kernel can execute the interpreter under `decide`. -/
def BFFuelBoundedAgree (S : Finset (List UInt8)) (fuel : ℕ) (p p' : List BFInstruction) : Prop :=
  ∀ inp ∈ S, bfRunOnInput p inp fuel = bfRunOnInput p' inp fuel

/-- Agreement on a finite set within a fixed fuel budget is decidable: a
    `Finset`-bounded `∀` over a `DecidableEq` on `Option (List UInt8)`.
    (Decidability is data, so it is an instance, not a theorem.) -/
instance instDecidableBFFuelBoundedAgree (S : Finset (List UInt8)) (fuel : ℕ)
    (p p' : List BFInstruction) : Decidable (BFFuelBoundedAgree S fuel p p') := by
  unfold BFFuelBoundedAgree; infer_instance

/-- Every program agrees with itself on every finite set at every budget. -/
theorem bfFuelBoundedAgree_refl (S : Finset (List UInt8)) (fuel : ℕ) (p : List BFInstruction) :
    BFFuelBoundedAgree S fuel p p :=
  fun _ _ => rfl

/-- Agreement is symmetric. -/
theorem bfFuelBoundedAgree_symm {S : Finset (List UInt8)} {fuel : ℕ} {p p' : List BFInstruction}
    (h : BFFuelBoundedAgree S fuel p p') : BFFuelBoundedAgree S fuel p' p :=
  fun inp hinp => (h inp hinp).symm

/-- Agreement is transitive. -/
theorem bfFuelBoundedAgree_trans {S : Finset (List UInt8)} {fuel : ℕ}
    {p p' p'' : List BFInstruction}
    (h : BFFuelBoundedAgree S fuel p p') (h' : BFFuelBoundedAgree S fuel p' p'') :
    BFFuelBoundedAgree S fuel p p'' :=
  fun inp hinp => (h inp hinp).trans (h' inp hinp)

/-- Agreement is antitone in the input set: agreeing on `S'` implies agreeing on
    any `S ⊆ S'`. -/
theorem bfFuelBoundedAgree_mono {S S' : Finset (List UInt8)} (hS : S ⊆ S') {fuel : ℕ}
    {p p' : List BFInstruction} (h : BFFuelBoundedAgree S' fuel p p') :
    BFFuelBoundedAgree S fuel p p' :=
  fun inp hinp => h inp (hS hinp)

/-! ## The specification gap: fuel `0` -/

/-- A nonempty program does not halt within fuel `0`. -/
theorem bfRun_zero_of_ne_nil (p : List BFInstruction) (hp : p ≠ []) (s : BFState) :
    bfRun p s 0 = none := by
  simp [bfRun, hp]

/-- A nonempty program produces no output within fuel `0`, on any input. -/
theorem bfRunOnInput_zero_of_ne_nil (p : List BFInstruction) (hp : p ≠ []) (inp : List UInt8) :
    bfRunOnInput p inp 0 = none := by
  simp [bfRunOnInput, bfRun_zero_of_ne_nil p hp]

/-- **The specification gap in miniature, on the Brainfuck side.** With fuel `0`
    the interpreter certifies nothing about any nonempty program
    (`bfRun p s 0 = none` for `p ≠ []`), so any two nonempty programs agree on
    every input set. Dalrymple et al.'s "substantial gap between what was
    specified and what was intended" (arXiv:2405.06624), as a theorem.

    Honest exception: unlike Mathlib's `evaln 0 c n = none` for every code, the
    statement is not universal here — the empty program `[]` halts at fuel `0`
    with output `[]` (`bfRunOnInput_nil_zero`), so both `ne_nil` hypotheses are
    load-bearing. `[]` and any nonempty program disagree at fuel `0`
    (`some [] ≠ none`). -/
theorem bfFuelBoundedAgree_zero_of_ne_nil (S : Finset (List UInt8)) {p p' : List BFInstruction}
    (hp : p ≠ []) (hp' : p' ≠ []) : BFFuelBoundedAgree S 0 p p' := by
  intro inp _
  rw [bfRunOnInput_zero_of_ne_nil p hp, bfRunOnInput_zero_of_ne_nil p' hp']

/-- **The one exception.** The empty program is already halted, so fuel `0`
    does certify its (empty) output. This is why
    `bfFuelBoundedAgree_zero_of_ne_nil` carries its `ne_nil` hypotheses. -/
theorem bfRunOnInput_nil_zero (inp : List UInt8) : bfRunOnInput [] inp 0 = some [] := by
  simp [bfRunOnInput, bfRun, BFState.initial]

/-! ## A halted run is stable under more fuel -/

/-- The empty program halts at once, at every fuel, in the state it was given. -/
theorem bfRun_nil (s : BFState) : ∀ n : ℕ, bfRun [] s n = some s
  | 0 => by simp [bfRun]
  | _ + 1 => by simp [bfRun, bfExecOne]

/-- **Fuel monotonicity of a halted run.** If `p` halts from `s` within fuel `k`
    in state `t`, it halts in the same state within any larger fuel `k + n`.
    Induction on `k` generalising `p` and `s`: the base case
    `bfRun p s 0 = some t` forces `p = []`, and the step case is a single case
    split on `bfExecOne p s`. `bfRun` is structural recursion on fuel, which is
    what makes this a two-case induction rather than a well-founded argument. -/
theorem bfRun_add_of_eq_some :
    ∀ (k : ℕ) (p : List BFInstruction) (s t : BFState),
      bfRun p s k = some t → ∀ n : ℕ, bfRun p s (k + n) = some t
  | 0, p, s, t, h, n => by
    simp only [bfRun] at h
    split at h
    · rename_i hp
      have hp' : p = [] := List.isEmpty_iff.mp hp
      subst hp'
      cases h
      rw [Nat.zero_add]
      exact bfRun_nil s n
    · exact absurd h (by simp)
  | k + 1, p, s, t, h, n => by
    simp only [bfRun] at h
    rw [show k + 1 + n = (k + n) + 1 by omega]
    simp only [bfRun]
    cases hx : bfExecOne p s with
    | none => rw [hx] at h; exact h
    | some ps => rw [hx] at h; exact bfRun_add_of_eq_some k ps.1 ps.2 t h n

/-- `bfRun_add_of_eq_some` in `≤` form: a certificate at fuel `k` is a
    certificate at every fuel `k' ≥ k`. -/
theorem bfRun_of_eq_some_of_le {p : List BFInstruction} {s t : BFState} {k : ℕ}
    (h : bfRun p s k = some t) {k' : ℕ} (hk : k ≤ k') : bfRun p s k' = some t := by
  obtain ⟨n, rfl⟩ := Nat.exists_eq_add_of_le hk
  exact bfRun_add_of_eq_some k p s t h n

/-- Fuel monotonicity for `bfRunOnInput`: an output certified at fuel `k` is
    the output at every fuel `k' ≥ k`. -/
theorem bfRunOnInput_of_eq_some_of_le {p : List BFInstruction} {inp out : List UInt8} {k : ℕ}
    (h : bfRunOnInput p inp k = some out) {k' : ℕ} (hk : k ≤ k') :
    bfRunOnInput p inp k' = some out := by
  unfold bfRunOnInput at h ⊢
  obtain ⟨t, ht, rfl⟩ := Option.map_eq_some_iff.mp h
  rw [bfRun_of_eq_some_of_le ht hk]
  rfl

/-- **Agreement of halted runs is stable under more fuel.** If `p` and `p'`
    agree on `S` within fuel `fuel` and `p` halts on every input of `S` within
    that fuel, they agree on `S` within every larger fuel. The halting
    hypothesis is necessary: two programs may both time out at `fuel` (agreeing
    on `none`) and halt with different outputs later. -/
theorem bfFuelBoundedAgree_of_le {S : Finset (List UInt8)} {fuel : ℕ} {p p' : List BFInstruction}
    (h : BFFuelBoundedAgree S fuel p p') (hhalt : ∀ inp ∈ S, (bfRunOnInput p inp fuel).isSome)
    {fuel' : ℕ} (hk : fuel ≤ fuel') : BFFuelBoundedAgree S fuel' p p' := by
  intro inp hinp
  obtain ⟨out, hout⟩ := Option.isSome_iff_exists.mp (hhalt inp hinp)
  have hout' : bfRunOnInput p' inp fuel = some out := by rw [← h inp hinp, hout]
  rw [bfRunOnInput_of_eq_some_of_le hout hk, bfRunOnInput_of_eq_some_of_le hout' hk]

/-! ## Meeting a specification through an encoder -/

/-- **A program meets a specification on a finite set, through an encoder.** The
    specification `oracle : α → Option (List UInt8)` is written on the physics
    side — a type `α` of physical objects — and the program is graded on the
    encoded inputs `enc a`: `∀ a ∈ S, bfRunOnInput p (enc a) fuel = oracle a`.
    Generalising over the encoder is what lets `gapOracle` live on
    `FiniteSpectrum`, where `hasGap` is defined, while the program runs on
    bytes; it is exactly the shape of `gapDetectorUnary_correct`. Decidable for
    the same reason as `BFFuelBoundedAgree`. -/
def BFFuelBoundedMeets {α : Type} (S : Finset α) (enc : α → List UInt8) (fuel : ℕ)
    (p : List BFInstruction) (oracle : α → Option (List UInt8)) : Prop :=
  ∀ a ∈ S, bfRunOnInput p (enc a) fuel = oracle a

/-- Meeting a specification on a finite set within a fixed fuel budget is
    decidable. -/
instance instDecidableBFFuelBoundedMeets {α : Type} (S : Finset α) (enc : α → List UInt8)
    (fuel : ℕ) (p : List BFInstruction) (oracle : α → Option (List UInt8)) :
    Decidable (BFFuelBoundedMeets S enc fuel p oracle) := by
  unfold BFFuelBoundedMeets; infer_instance

/-- Two programs that meet the same oracle on `S` agree on the encoded set
    `S.image enc`. -/
theorem bfFuelBoundedAgree_of_meets {α : Type} {S : Finset α} {enc : α → List UInt8} {fuel : ℕ}
    {p p' : List BFInstruction} {oracle : α → Option (List UInt8)}
    (h : BFFuelBoundedMeets S enc fuel p oracle) (h' : BFFuelBoundedMeets S enc fuel p' oracle) :
    BFFuelBoundedAgree (S.image enc) fuel p p' := by
  intro inp hinp
  obtain ⟨a, ha, rfl⟩ := Finset.mem_image.mp hinp
  rw [h a ha, h' a ha]

/-- A met specification whose values are all `some` stays met at every larger
    fuel (`bfRunOnInput_of_eq_some_of_le`, member by member). -/
theorem bfFuelBoundedMeets_of_le {α : Type} {S : Finset α} {enc : α → List UInt8} {fuel : ℕ}
    {p : List BFInstruction} {oracle : α → Option (List UInt8)}
    (h : BFFuelBoundedMeets S enc fuel p oracle) (hsome : ∀ a ∈ S, (oracle a).isSome)
    {fuel' : ℕ} (hk : fuel ≤ fuel') : BFFuelBoundedMeets S enc fuel' p oracle := by
  intro a ha
  obtain ⟨out, hout⟩ := Option.isSome_iff_exists.mp (hsome a ha)
  rw [hout]
  exact bfRunOnInput_of_eq_some_of_le (by rw [h a ha, hout]) hk

/-! ## The `it_from_bit` instance -/

/-- **The gap oracle.** The specification the gap detector is graded against:
    on a finite spectrum, the single output byte `1` if `hasGap spec`, else `0`.
    This is the right-hand side of `gapDetectorUnary_correct`, copied, not
    guessed. -/
def gapOracle (spec : FiniteSpectrum) : Option (List UInt8) :=
  some [if hasGap spec then 1 else 0]

/-- The gap oracle always answers. -/
theorem gapOracle_isSome (spec : FiniteSpectrum) : (gapOracle spec).isSome := rfl

/-- **The gap detector meets the gap oracle** on every finite set `T` of
    spectra, at every fuel above each member's bound
    `(encodeUnary spec).length * 25 + 1200`. This is `gapDetectorUnary_correct`
    (`Foundations/ItFromBit/GapCorrectness.lean`), member by member — the
    102-instruction program of `it_from_bit` as an instance of
    `BFFuelBoundedMeets`. -/
theorem gapDetector_meets_gapOracle (T : Finset FiniteSpectrum) (fuel : ℕ)
    (hfuel : ∀ spec ∈ T, (encodeUnary spec).length * 25 + 1200 ≤ fuel) :
    BFFuelBoundedMeets T encodeUnary fuel gapDetectorUnaryAST gapOracle :=
  fun spec hs => gapDetectorUnary_correct spec fuel (hfuel spec hs)

/-- **Meeting the gap oracle is the `it_from_bit` equivalence — for any program
    and any encoder.** If a program `p` meets `gapOracle` on `T` through an
    arbitrary encoder `enc`, then for every spectrum in `T` the physical property
    (some `Δ` with `FiniteSpectrumHasGap spec Δ`) holds iff `p` outputs `[1]` on
    `enc spec`. `hasGap_iff_finiteSpectrumHasGap` turns the oracle's Boolean into
    the propositional gap; the program and the encoder are otherwise arbitrary.
    Session 903's unary proof never used anything about `encodeUnary`, which is
    why this generalisation is free: `it_from_bit_of_meets` is its instance at
    `enc = encodeUnary`, and `it_from_bit_bitmap_on_finset` below is its instance
    at `enc = encodeBitmap`. Pure kernel. -/
theorem it_from_bit_of_meets' {T : Finset FiniteSpectrum} {enc : FiniteSpectrum → List UInt8}
    {fuel : ℕ} {p : List BFInstruction}
    (h : BFFuelBoundedMeets T enc fuel p gapOracle) :
    ∀ spec ∈ T, (∃ Δ : Nat, FiniteSpectrumHasGap spec Δ) ↔
      bfRunOnInput p (enc spec) fuel = some [1] := by
  intro spec hs
  rw [← hasGap_iff_finiteSpectrumHasGap, h spec hs]
  unfold gapOracle
  cases hasGap spec <;> simp

/-- **Meeting the gap oracle is the `it_from_bit` equivalence — for any program.**
    If a program `p` meets `gapOracle` on `T` through the unary encoder, then for
    every spectrum in `T` the physical property (some `Δ` with
    `FiniteSpectrumHasGap spec Δ`) holds iff `p` outputs `[1]` on the encoding.
    `hasGap_iff_finiteSpectrumHasGap` turns the oracle's Boolean into the
    propositional gap; the program is otherwise arbitrary. Since session 905 the
    proof is the `enc = encodeUnary` instance of `it_from_bit_of_meets'`; the
    statement is unchanged. -/
theorem it_from_bit_of_meets {T : Finset FiniteSpectrum} {fuel : ℕ} {p : List BFInstruction}
    (h : BFFuelBoundedMeets T encodeUnary fuel p gapOracle) :
    ∀ spec ∈ T, (∃ Δ : Nat, FiniteSpectrumHasGap spec Δ) ↔
      bfRunOnInput p (encodeUnary spec) fuel = some [1] :=
  it_from_bit_of_meets' h

/-- `it_from_bit` on a finite set of spectra: the composition of
    `gapDetector_meets_gapOracle` and `it_from_bit_of_meets`. -/
theorem it_from_bit_on_finset (T : Finset FiniteSpectrum) (fuel : ℕ)
    (hfuel : ∀ spec ∈ T, (encodeUnary spec).length * 25 + 1200 ≤ fuel) :
    ∀ spec ∈ T, (∃ Δ : Nat, FiniteSpectrumHasGap spec Δ) ↔
      bfRunOnInput gapDetectorUnaryAST (encodeUnary spec) fuel = some [1] :=
  it_from_bit_of_meets (gapDetector_meets_gapOracle T fuel hfuel)

/-- **`PhysProof.it_from_bit`, recovered through the agreement layer.** The
    statement is `it_from_bit`'s, verbatim; the proof is the singleton instance
    `T = {spec}` of `it_from_bit_on_finset`. This is what makes TegmarkIPAM's
    bridge C25 (`a_self_exported_algorithm_exists`) literal rather than
    analogical: the self-exported algorithm meets a decidable, fuel-bounded
    specification on the interpreter that runs it, and `it_from_bit` is that
    fact read on one spectrum. -/
theorem it_from_bit_via_meets (spec : FiniteSpectrum) (fuel : Nat)
    (hfuel : (encodeUnary spec).length * 25 + 1200 ≤ fuel) :
    (∃ Δ : Nat, FiniteSpectrumHasGap spec Δ) ↔
      bfRunOnInput gapDetectorUnaryAST (encodeUnary spec) fuel = some [1] :=
  it_from_bit_on_finset {spec} fuel
    (fun s hs => by rw [Finset.mem_singleton] at hs; subst hs; exact hfuel)
    spec (Finset.mem_singleton_self spec)

/-- A met gap specification propagates to every larger fuel by fuel
    monotonicity alone, without re-invoking `gapDetectorUnary_correct`'s bound. -/
theorem gapDetector_meets_gapOracle_of_le (T : Finset FiniteSpectrum) {fuel fuel' : ℕ}
    (h : BFFuelBoundedMeets T encodeUnary fuel gapDetectorUnaryAST gapOracle)
    (hk : fuel ≤ fuel') : BFFuelBoundedMeets T encodeUnary fuel' gapDetectorUnaryAST gapOracle :=
  bfFuelBoundedMeets_of_le h (fun spec _ => gapOracle_isSome spec) hk

/-! ## The bitmap instance, and its trust grade -/

/-- **The bitmap gap detector meets the gap oracle** on every finite set `T` of
    spectra whose levels are all below `256`, at every fuel of at least `40000`.
    This is `gapDetectorBitmap_correct` (`Foundations/ItFromBit/GapCorrectness.lean`),
    member by member; the `e < 256` side condition is carried as a hypothesis on
    the members of `T` — the set of spectra is restricted, the encoder is not
    changed. The bitmap twin of `gapDetector_meets_gapOracle`.

    **Trust grade — compiler-trusted, unlike the unary instance.** `#print axioms
    PhysProof.gapDetectorBitmap_correct` lists, beyond the standard three, 17
    generated `native_decide` axioms: 2 in `GapCorrectnessComputation`
    (`bitmap_correct_zero_tail`, `bitmap_correct_nonzero_tail`), 1 in
    `GapCorrectnessStructureNative` and 14 in `GapCorrectnessStructureScanChecks`
    (measured 2026-11-09 and pinned by `assert_native_axiom_count` below; session
    905 counted 23 before sites converted to kernel `decide`; `docs/AXIOM-LEDGER.md`
    §3 records the measurements behind the retention of the rest).
    This theorem inherits all 17, so it is guarded by `assert_no_sorry` and
    `assert_native_axiom_count` (pinned at 17), not by `assert_pure_kernel`; an
    `assert_pure_kernel` on it would fail the build. The unary instance is pure
    kernel. Deliberate, disclosed here, accepted: compiler-trusted-by-design. -/
theorem gapDetectorBitmap_meets_gapOracle (T : Finset FiniteSpectrum)
    (hbound : ∀ spec ∈ T, ∀ e ∈ spec, e < 256) (fuel : ℕ) (hfuel : 40000 ≤ fuel) :
    BFFuelBoundedMeets T encodeBitmap fuel gapDetectorBitmapAST gapOracle :=
  fun spec hs => gapDetectorBitmap_correct spec (hbound spec hs) fuel hfuel

/-- `it_from_bit` on a finite set of spectra, through the bitmap encoder: the
    composition of `gapDetectorBitmap_meets_gapOracle` and the encoder-general
    `it_from_bit_of_meets'`. The bitmap twin of `it_from_bit_on_finset`.
    Inherits the 17 `native_decide` sites of `gapDetectorBitmap_correct`;
    `assert_no_sorry` and `assert_native_axiom_count`, not `assert_pure_kernel` —
    compiler-trusted-by-design. -/
theorem it_from_bit_bitmap_on_finset (T : Finset FiniteSpectrum)
    (hbound : ∀ spec ∈ T, ∀ e ∈ spec, e < 256) (fuel : ℕ) (hfuel : 40000 ≤ fuel) :
    ∀ spec ∈ T, (∃ Δ : Nat, FiniteSpectrumHasGap spec Δ) ↔
      bfRunOnInput gapDetectorBitmapAST (encodeBitmap spec) fuel = some [1] :=
  it_from_bit_of_meets' (gapDetectorBitmap_meets_gapOracle T hbound fuel hfuel)

/-- **The bitmap sibling of `it_from_bit`, through the agreement layer.**
    `ItFromBit.lean` states `it_from_bit` for the unary detector only, so this is
    not a re-derivation of an existing statement but its bitmap form, obtained
    as the singleton instance `T = {spec}` of `it_from_bit_bitmap_on_finset`.
    The bitmap twin of `it_from_bit_via_meets`. Inherits the 17 `native_decide`
    sites of `gapDetectorBitmap_correct`; `assert_no_sorry` and
    `assert_native_axiom_count`, not `assert_pure_kernel` —
    compiler-trusted-by-design. -/
theorem it_from_bit_via_meets_bitmap (spec : FiniteSpectrum) (hbound : ∀ e ∈ spec, e < 256)
    (fuel : Nat) (hfuel : 40000 ≤ fuel) :
    (∃ Δ : Nat, FiniteSpectrumHasGap spec Δ) ↔
      bfRunOnInput gapDetectorBitmapAST (encodeBitmap spec) fuel = some [1] :=
  it_from_bit_bitmap_on_finset {spec}
    (fun s hs => by rw [Finset.mem_singleton] at hs; subst hs; exact hbound)
    fuel hfuel spec (Finset.mem_singleton_self spec)

/-- A met bitmap gap specification propagates to every larger fuel by fuel
    monotonicity alone. The bitmap twin of `gapDetector_meets_gapOracle_of_le` —
    and, because it takes the met specification as a hypothesis and never
    invokes `gapDetectorBitmap_correct`, it is pure kernel although it names the
    bitmap program: the trust grade attaches to the correctness proof, not to
    the program. -/
theorem gapDetectorBitmap_meets_gapOracle_of_le (T : Finset FiniteSpectrum) {fuel fuel' : ℕ}
    (h : BFFuelBoundedMeets T encodeBitmap fuel gapDetectorBitmapAST gapOracle)
    (hk : fuel ≤ fuel') : BFFuelBoundedMeets T encodeBitmap fuel' gapDetectorBitmapAST gapOracle :=
  bfFuelBoundedMeets_of_le h (fun spec _ => gapOracle_isSome spec) hk

/-! ## The decidable half, literally -/

/-- **The decidable half, executed by the kernel.** The gap detector meets the
    gap oracle on `[0, 2]`, `[0, 1, 2]` and `[0, 3, 5, 7]` at fuel `1400` — just
    above the largest member's bound `8 * 25 + 1200 = 1400` — by pure-kernel
    `decide`: the kernel runs the interpreter three times and compares bytes.
    Measured at about 70 ms of kernel type-checking for the whole statement
    (session 903; the ~1 s per run of session 787 was for a longer program
    trace) — fuel is an upper bound and the detector halts after a few hundred
    steps. No `native_decide`; the `assert_pure_kernel` guard below locks this. -/
theorem gapDetector_meets_gapOracle_three_spectra :
    BFFuelBoundedMeets ({[0, 2], [0, 1, 2], [0, 3, 5, 7]} : Finset FiniteSpectrum)
      encodeUnary 1400 gapDetectorUnaryAST gapOracle := by
  decide +kernel

/-! ## The limit -/

/-- **Agreement at every finite budget is extensional equality.** Two programs
    agree on every finite input set at every fuel iff `bfRunOnInput p =
    bfRunOnInput p'`. The Brainfuck form of
    `VerificationAsymmetry.eval_eq_of_forall_fuelBoundedAgree`, in both
    directions: `←` is a rewrite, `→` takes `S = {inp}` and `funext`. -/
theorem bfRunOnInput_eq_iff_forall_bfFuelBoundedAgree (p p' : List BFInstruction) :
    (∀ (S : Finset (List UInt8)) (fuel : ℕ), BFFuelBoundedAgree S fuel p p') ↔
      bfRunOnInput p = bfRunOnInput p' := by
  constructor
  · intro h
    funext inp fuel
    exact h {inp} fuel inp (Finset.mem_singleton_self inp)
  · intro h S fuel inp _
    rw [h]

/-! ## Inline tests (CLAUDE.md principle 6) -/

#check (bfFuelBoundedAgree_zero_of_ne_nil)
#check (bfRun_add_of_eq_some)
#check (gapDetector_meets_gapOracle)
#check (it_from_bit_of_meets)
#check (it_from_bit_via_meets)
#check (bfRunOnInput_eq_iff_forall_bfFuelBoundedAgree)
#check (it_from_bit_of_meets')
#check (gapDetectorBitmap_meets_gapOracle)
#check (it_from_bit_bitmap_on_finset)
#check (it_from_bit_via_meets_bitmap)
#check (gapDetectorBitmap_meets_gapOracle_of_le)

/-- The gap detector is not the empty program. -/
private theorem gapDetectorUnaryAST_ne_nil : gapDetectorUnaryAST ≠ [] := by decide

/-- Reflexively: the gap detector agrees with itself. -/
example : BFFuelBoundedAgree {encodeUnary [0, 2]} 1400 gapDetectorUnaryAST gapDetectorUnaryAST :=
  bfFuelBoundedAgree_refl _ _ _

/-- Negative control: the gap detector and the empty program disagree on the
    encoding of `[0, 2]` at fuel `1400` (`some [1] ≠ some []`), by kernel `decide`. -/
example : ¬ BFFuelBoundedAgree {encodeUnary [0, 2]} 1400 gapDetectorUnaryAST [] := by
  decide +kernel

/-- The specification gap: at fuel `0` the gap detector "agrees" with a single
    `+` — nothing has been certified. -/
example : BFFuelBoundedAgree {encodeUnary [0, 2]} 0 gapDetectorUnaryAST [BFInstruction.increment] :=
  bfFuelBoundedAgree_zero_of_ne_nil _ gapDetectorUnaryAST_ne_nil (List.cons_ne_nil _ _)

/-- The exception: the empty program is certified at fuel `0`. -/
example : bfRunOnInput [] (encodeUnary [0, 2]) 0 = some [] :=
  bfRunOnInput_nil_zero _

/-- The empty program and the gap detector disagree at fuel `0`. -/
example : ¬ BFFuelBoundedAgree {encodeUnary [0, 2]} 0 [] gapDetectorUnaryAST := by
  intro h
  have h0 := h (encodeUnary [0, 2]) (Finset.mem_singleton_self _)
  rw [bfRunOnInput_nil_zero, bfRunOnInput_zero_of_ne_nil _ gapDetectorUnaryAST_ne_nil] at h0
  exact Option.some_ne_none _ h0

/-- Fuel monotonicity in use: a kernel-checked run at fuel `1400` is lifted to
    fuel `5000` without running the interpreter at `5000`. -/
example : bfRunOnInput gapDetectorUnaryAST (encodeUnary [0, 2]) 5000 = some [1] :=
  bfRunOnInput_of_eq_some_of_le (k := 1400) (by decide +kernel) (by norm_num)

/-- The fuel hypothesis of `gapDetector_meets_gapOracle` on the three test
    spectra is itself decidable. -/
example : ∀ spec ∈ ({[0, 2], [0, 1, 2], [0, 3, 5, 7]} : Finset FiniteSpectrum),
    (encodeUnary spec).length * 25 + 1200 ≤ 1400 := by decide

/-- The same fact as `gapDetector_meets_gapOracle_three_spectra`, from the
    theorem rather than from the kernel's run: the executed program and the
    proved bound agree. -/
example : BFFuelBoundedMeets ({[0, 2], [0, 1, 2], [0, 3, 5, 7]} : Finset FiniteSpectrum)
    encodeUnary 1400 gapDetectorUnaryAST gapOracle :=
  gapDetector_meets_gapOracle _ 1400 (by decide)

/-- Plain `decide` (elaborator evaluation, then kernel re-check) also closes a
    single-spectrum instance; `+kernel` is used above because it is the path the
    sibling `ItFromBit` module standardised in session 787. -/
example : BFFuelBoundedMeets ({[0, 2]} : Finset FiniteSpectrum)
    encodeUnary 1400 gapDetectorUnaryAST gapOracle := by decide

/-- Negative control: the empty program does not meet the gap oracle. -/
example : ¬ BFFuelBoundedMeets ({[0, 2]} : Finset FiniteSpectrum)
    encodeUnary 1400 [] gapOracle := by decide +kernel

/-- It from bit, run: the physical fact — `[0, 2]` has a spectral gap — obtained
    from the kernel's execution of the program, through `it_from_bit_via_meets`. -/
example : ∃ Δ : Nat, FiniteSpectrumHasGap [0, 2] Δ :=
  (it_from_bit_via_meets [0, 2] 1275 (by decide)).mpr (by decide +kernel)

/-- And the negative: `[0, 1, 2]` has no gap, because the program outputs `[0]`. -/
example : ¬ ∃ Δ : Nat, FiniteSpectrumHasGap [0, 1, 2] Δ := by
  rw [it_from_bit_via_meets [0, 1, 2] 1275 (by decide)]
  decide +kernel

/-- **The bitmap instance, executed by the kernel.** The bitmap detector meets
    the gap oracle on `[0, 2]` at fuel `40000` by `decide +kernel`, in about a
    second of elaboration (session 905: 0.94 s user for the scratch file, import
    load included; 4.4 s wall) — fuel is an upper bound, and the bitmap program
    halts after a few thousand steps. No `native_decide` here: the kernel runs
    the bitmap program itself. Only the general theorems that go through
    `gapDetectorBitmap_correct` are compiler-trusted. -/
example : BFFuelBoundedMeets ({[0, 2]} : Finset FiniteSpectrum)
    encodeBitmap 40000 gapDetectorBitmapAST gapOracle := by decide +kernel

/-- The same fact from `gapDetectorBitmap_meets_gapOracle`, with the `e < 256`
    side condition discharged by `decide`: the executed run and the proved
    (compiler-trusted) bound agree. -/
example : BFFuelBoundedMeets ({[0, 2]} : Finset FiniteSpectrum)
    encodeBitmap 40000 gapDetectorBitmapAST gapOracle :=
  gapDetectorBitmap_meets_gapOracle _ (by decide) 40000 le_rfl

/-- Negative control: the empty program does not meet the gap oracle through
    the bitmap encoder either. -/
example : ¬ BFFuelBoundedMeets ({[0, 2]} : Finset FiniteSpectrum)
    encodeBitmap 40000 [] gapOracle := by decide +kernel

/-- And through the bitmap encoder, `[0, 1, 2]` has no gap: the bitmap program
    outputs `[0]`. The rewrite is the theorem's, hence compiler-trusted; the run
    itself is the kernel's. -/
example : ¬ ∃ Δ : Nat, FiniteSpectrumHasGap [0, 1, 2] Δ := by
  rw [it_from_bit_via_meets_bitmap [0, 1, 2] (by decide) 40000 le_rfl]
  decide +kernel

end PhysProof.Interpretability

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards
namespace PhysProof.Interpretability
assert_no_sorry bfFuelBoundedAgree_refl
assert_no_sorry bfFuelBoundedAgree_symm
assert_no_sorry bfFuelBoundedAgree_trans
assert_no_sorry bfFuelBoundedAgree_mono
assert_no_sorry bfRun_zero_of_ne_nil
assert_no_sorry bfRunOnInput_zero_of_ne_nil
assert_no_sorry bfFuelBoundedAgree_zero_of_ne_nil
assert_no_sorry bfRunOnInput_nil_zero
assert_no_sorry bfRun_nil
assert_no_sorry bfRun_add_of_eq_some
assert_no_sorry bfRun_of_eq_some_of_le
assert_no_sorry bfRunOnInput_of_eq_some_of_le
assert_no_sorry bfFuelBoundedAgree_of_le
assert_no_sorry bfFuelBoundedAgree_of_meets
assert_no_sorry bfFuelBoundedMeets_of_le
assert_no_sorry gapOracle_isSome
assert_no_sorry gapDetector_meets_gapOracle
assert_no_sorry it_from_bit_of_meets
assert_no_sorry it_from_bit_on_finset
assert_no_sorry it_from_bit_via_meets
assert_no_sorry gapDetector_meets_gapOracle_of_le
assert_no_sorry gapDetector_meets_gapOracle_three_spectra
assert_no_sorry bfRunOnInput_eq_iff_forall_bfFuelBoundedAgree
assert_no_sorry it_from_bit_of_meets'
assert_no_sorry gapDetectorBitmap_meets_gapOracle
assert_no_sorry it_from_bit_bitmap_on_finset
assert_no_sorry it_from_bit_via_meets_bitmap
assert_no_sorry gapDetectorBitmap_meets_gapOracle_of_le
assert_pure_kernel bfFuelBoundedAgree_refl
assert_pure_kernel bfFuelBoundedAgree_symm
assert_pure_kernel bfFuelBoundedAgree_trans
assert_pure_kernel bfFuelBoundedAgree_mono
assert_pure_kernel bfRun_zero_of_ne_nil
assert_pure_kernel bfRunOnInput_zero_of_ne_nil
assert_pure_kernel bfFuelBoundedAgree_zero_of_ne_nil
assert_pure_kernel bfRunOnInput_nil_zero
assert_pure_kernel bfRun_nil
assert_pure_kernel bfRun_add_of_eq_some
assert_pure_kernel bfRun_of_eq_some_of_le
assert_pure_kernel bfRunOnInput_of_eq_some_of_le
assert_pure_kernel bfFuelBoundedAgree_of_le
assert_pure_kernel bfFuelBoundedAgree_of_meets
assert_pure_kernel bfFuelBoundedMeets_of_le
assert_pure_kernel gapOracle_isSome
assert_pure_kernel gapDetector_meets_gapOracle
assert_pure_kernel it_from_bit_of_meets
assert_pure_kernel it_from_bit_on_finset
assert_pure_kernel it_from_bit_via_meets
assert_pure_kernel gapDetector_meets_gapOracle_of_le
assert_pure_kernel gapDetector_meets_gapOracle_three_spectra
assert_pure_kernel bfRunOnInput_eq_iff_forall_bfFuelBoundedAgree
assert_pure_kernel it_from_bit_of_meets'
assert_pure_kernel gapDetectorBitmap_meets_gapOracle_of_le
-- Deliberately NOT assert_pure_kernel-guarded (s905, compiler-trusted-by-design):
-- gapDetectorBitmap_meets_gapOracle, it_from_bit_bitmap_on_finset and
-- it_from_bit_via_meets_bitmap go through gapDetectorBitmap_correct, whose
-- closure carries 17 generated native_decide axioms (23 at s905; pinned below);
-- an assert_pure_kernel on any of the three would fail the build. They are
-- assert_no_sorry-guarded above. The unary instance stays pure kernel.
-- The trust grade the docstrings state, pinned (2026-11-09): each count below
-- is the number of axioms of the generated native-evaluation shape in the
-- closure, and the build fails if it drifts or if any other non-standard axiom
-- enters. The pin reads Lean's imported axiom tables, which can drop an axiom
-- (leanprover/lean4#15226); the census's table-free cross-check audits them.
assert_native_axiom_count gapDetectorBitmap_correct = 17
assert_native_axiom_count gapDetectorBitmap_meets_gapOracle = 17
assert_native_axiom_count it_from_bit_bitmap_on_finset = 17
assert_native_axiom_count it_from_bit_via_meets_bitmap = 17
end PhysProof.Interpretability
-- ============================================================
