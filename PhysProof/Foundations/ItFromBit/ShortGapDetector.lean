/- @dashboard
id: short_gap_detector
label: Short Gap Detector (the encoding does the work)
phase: 10
difficulty: easy
blocks:
blockedBy: bf_it_from_bit, bf_gap_correctness, fuel_bounded_agree_bf
witness_level: intended
domain: information_theory
desc: Schmidhuber's "find a program that compresses the observed data better than the best previously known program" (2009, Section 1), applied by analogy and by hand to the project's own It-from-Bit gap detector. Four parts. (1) TAIL INDEPENDENCE — bfRun_addTail: for ANY Brainfuck program, a fuel-bounded run that halts with unread input left over is unchanged by appending more input (helpers bfExecOne_inputBuf_nil, bfRun_inputBuf_nil, bfExecOne_addTail). This is the reusable lemma. (2) THE VERDICT IS TWO BYTES — hasGap_eq_gapFromPrefix2: under the in-tree unary tape encoding encodeUnary, the gap verdict of every finite spectrum is the predicate "cell 0 is 2 and cell 1 is 1" of the first two tape bytes; derived from the in-tree closed form gapDetectorDirect_eq_hasGap (restated in Prop as gapDetectorDirect_iff, thin). (3) A 19-INSTRUCTION PROGRAM — tinyGapDetector = ,[-[,[--[+>+<]]]]>. prints the two-byte predicate on every {1,2}-valued tape at every fuel from 19 up (tinyGapDetector_correct_of_vals_fuel; at fuel 100, tinyGapDetector_correct_of_vals), hence the gap verdict on every encodeUnary image (tinyGapDetector_correct_on_encodings), giving it_from_bit_tiny (fuel 100) and it_from_bit_tiny_fuel (every fuel from 19 up): a spectrum has a gap iff the 19-instruction program prints 1; the step bound 19 is exact for this program (it_from_bit_tiny_fuel_sharp). (4) CONTROLS AND COUNTS — the short program and the in-tree detector print the same output on every encodeUnary image (tinyGapDetector_agrees_on_encodings) and DIFFERENT outputs on the byte tape [2,1], which is no encoding (two_one_not_encoding, tinyGapDetector_differs_off_image, tinyGapDetector_differs_off_image_fuel); off the {1,2} alphabet the short program prints 1 where the two-byte predicate is false (tinyGapDetector_wrong_off_alphabet); the flat instruction counts 19 and 102 and the rendered lengths 19 and 102 are kernel-checked (flatCount_tinyGapDetector, flatCount_gapDetectorUnaryAST, tinyGapDetector_rendered_length, gapDetectorUnaryAST_rendered_length). The brevity comes from the encoding: encodeUnary has already evaluated the membership tests, so the detector only reads two answers. No lower bound on program size, no minimality, no statement about description length.
relevance: The It-from-Bit capstone it_from_bit identifies a physical predicate (a finite spectrum has a gap) with the output bit of a concrete Brainfuck program. This module shows how much of that identification is carried by the tape encoding: on encodeUnary images the verdict is a function of two bytes, and a program less than a fifth as long (by flat instruction count, 19 against 102, both kernel-checked here) decides it at constant fuel. The off-image control shows the two programs are different functions on byte tapes that coincide on the image of the encoding, so "same law, shorter program" holds only relative to the encoding. The tail-independence lemma is independent of the gap detector and reusable for any Brainfuck correctness proof that reads a bounded prefix.
diffRationale: Easy. bfRun_addTail is an induction on fuel over the in-tree interpreter (bfExecOne, bfRun). The two-byte form combines gapDetectorDirect_eq_hasGap, encodeUnary_getElem and spec_elem_lt_encodeLen with one observation: the last cell of an encoding is always 2, so "cell 1 is 1" already forces a third cell. Program correctness is 7 + 8 finite kernel evaluations at fuel 19 (decide +kernel only, no compiled evaluation) lifted to all tapes by tail independence and to all larger fuel by the in-tree fuel monotonicity lemma bfRunOnInput_of_eq_some_of_le. Zero sorrys, zero axioms, every theorem assert_pure_kernel-guarded.
ref: Schmidhuber, "Simple Algorithmic Theory of Subjective Beauty, Novelty, Surprise, Interestingness, Attention, Curiosity, Creativity, Art, Science, Music, Jokes", Journal of the Society of Instrument and Control Engineers 48(1):21-32 (2009), Section 1; in-tree gapDetectorDirect_eq_hasGap and gapDetectorUnary_correct (Foundations/ItFromBit/GapCorrectness.lean), it_from_bit (Foundations/ItFromBit/ItFromBit.lean)
url: https://doi.org/10.11499/sicejl.48.21
links:
  - Schmidhuber 2009, Simple Algorithmic Theory of Subjective Beauty ... (J. SICE 48(1):21-32) | https://doi.org/10.11499/sicejl.48.21 | paper
  - Schmidhuber, Driven by Compression Progress (long version, arXiv:0812.4360) | https://arxiv.org/abs/0812.4360 | paper
-/

/- NARRATIVE
Section 1 of Schmidhuber's 2009 paper says (reference marks omitted):
"Unfortunately there is no general way of finding the shortest program
computing any given data. Therefore physicists have traditionally proceeded
incrementally, [...] essentially trying to find a program that compresses the
observed data better than the best previously known program." This module does
the analogous thing once, by hand, for the project's own toy law: it exhibits
a shorter Brainfuck program than the in-tree gap detector behind `it_from_bit`
that decides the same predicate on encoded spectra. It is a self-applied
illustration of the activity the paper describes, by analogy only (a decision
program is shortened; no data is compressed). It compiles no claim of the
paper and corrects none.

TAIL INDEPENDENCE (`bfRun_addTail`, with `bfExecOne_inputBuf_nil`,
`bfRun_inputBuf_nil`, `bfExecOne_addTail`). For any program: the input buffer
only shrinks and an empty buffer stays empty, so a run that halts with unread
input never executed `,` on an empty buffer, and appending more input changes
nothing but the leftover buffer. This is the reusable lemma of the module; it
turns a finite table of kernel evaluations into a theorem about all tapes.

THE VERDICT IS TWO BYTES (`hasGap_eq_gapFromPrefix2`). The in-tree closed form
`gapDetectorDirect_eq_hasGap` (`Foundations/ItFromBit/GapCorrectness.lean`)
already says the verdict is "0 present, 1 absent, something at or above 2
present"; `gapDetectorDirect_iff` only restates it in `Prop` and is not new.
Under `encodeUnary`, cell i holds 2 if level i is in the spectrum and 1 if not,
and the tape is as long as the largest level plus one, so the last cell is
always 2 (`one_mem_of_length_two` is the length-two case). Hence "cell 1 is 1"
already forces a third cell, and the three-clause law collapses to a predicate
of the first two bytes: `gapFromPrefix2`.

A 19-INSTRUCTION PROGRAM (`tinyGapDetector`,
`tinyGapDetector_correct_of_vals_fuel`, `tinyGapDetector_correct_of_vals`,
`tinyGapDetector_correct_on_encodings`, `it_from_bit_tiny`,
`it_from_bit_tiny_fuel`, `it_from_bit_tiny_fuel_sharp`). The program
`,[-[,[--[+>+<]]]]>.` reads two cells and prints the two-byte predicate on
every tape with cells in {1,2}, at every fuel from 19 up. So a finite spectrum
has a gap iff this program prints 1 on its encoding: at fuel 100
(`it_from_bit_tiny`) and at every fuel from 19 up (`it_from_bit_tiny_fuel`).
The bound 19 is exact for this program (`it_from_bit_tiny_fuel_sharp`: at fuel
18 the run on the encoding of [0,2] has not halted). The in-tree `it_from_bit`
is stated with a fuel bound that grows with the tape length. The fuel 19 counts
interpreter steps of this one program; it is a different quantity from the
instruction count 19 and says nothing about any other program.

CONTROLS AND COUNTS. `tinyGapDetector_agrees_on_encodings`: on every
`encodeUnary` image the short program and the in-tree `gapDetectorUnaryAST`
print the same output. `tinyGapDetector_differs_off_image` and
`tinyGapDetector_differs_off_image_fuel`: on the byte tape [2,1], which is not
the encoding of any spectrum (`two_one_not_encoding`), the short program
prints 1 and the in-tree one prints 0, at every sufficient fuel. The two
programs are different functions on byte tapes that coincide on the image of
the encoding. `tinyGapDetector_wrong_off_alphabet`: on [3,1] the short program
prints 1 although the two-byte predicate is false, so the {1,2} hypothesis of
the correctness theorem cannot be dropped. `tinyGapDetector_both_verdicts` is
the non-vacuity check and `tinyGapDetector_fuel_eighteen_insufficient` the
fuel control. `flatCount_tinyGapDetector` and `flatCount_gapDetectorUnaryAST`
kernel-check the flat instruction counts 19 and 102;
`tinyGapDetector_rendered_length` and `gapDetectorUnaryAST_rendered_length`
kernel-check that the rendered program texts have 19 and 102 characters.

THE ENCODING DOES THE WORK. The short program is short because `encodeUnary`
has already done the classification: it evaluates `spec.contains i` for every
level i and writes the answers at positions 0 and 1 of the tape. The detector
reads two answers that the encoder computed. Encoder plus detector is not
shown to be any shorter than before, and "same law, shorter program" is true
only relative to this encoding.

ATTRIBUTION. The interpreter, encoding, 102-character detector and its
correctness proof are the project's own in-tree work. The two-byte observation
and the 19-instruction program come from the 2026-10-05 scoping pass on the
Schmidhuber paper (prober and skeptic files `c15.lean`,
`c15_skeptic_twobyte.lean`); the fuel bound 19 and the off-alphabet control
were added at review on the same date. All of it is elementary and
folklore-level: reading a positional encoding and shortening a Brainfuck
program by hand. No source in print was looked for beyond the scoping pass's
own literature notes, and none is needed. The It-from-Bit framing is Wheeler's,
as cited in the in-tree `ItFromBit.lean` (not consulted at source).

WHAT IS NOT CLAIMED. (1) Nothing here is a theorem about description length or
minimality. No lower bound on program size is proved; 19 instructions is an
upper bound found by hand and is not claimed minimal (no search was made). The
one exactness statement, `it_from_bit_tiny_fuel_sharp`, is about interpreter
steps of this one program, not about program size. The link to the paper's
"shortest program" is by analogy only: this is "a shorter program", and the
paper's compression progress is bits saved by an adaptive compressor on an
observation history, which no statement here models. (2) This module changes
no public text. The project's identity lines quote a 102-character detector
(other public lines say 102-instruction); that 102 is a character count of the
rendered in-tree program, while 19 is a flat instruction count (`flatCount`,
defined here), so the two numbers are in different units and are not directly
comparable as quoted. The same-unit readings are kernel-checked here for these
two programs only: 102 against 19 by flat instruction count, and 102 against
19 by rendered characters; no general lemma relating the two conventions is
proved. The tree also uses a
top-level node count for the same program elsewhere (`gapDetectorLength` in
`Foundations/AlgorithmicInfo/KolmogorovComplexity.lean`), under which the
numbers are different again (29 and 4, checked as examples below); this module
does not adjudicate between the conventions. (3) No claim is made about
physics: the gap predicate is the toy finite-spectrum one of `ItFromBit.lean`,
whose existential over the gap width is witnessed by width 2 whenever it holds
(checked as an example below), so the predicate never uses the size of the
gap.
-/

/- PLAIN
A clerk fills in a long form about a building: one box per floor, ticked "in
use" or "empty", and the form stops at the highest floor in use. An inspector
must decide one thing: is the ground floor in use, the first floor empty, and
something above that in use? The old inspector walks down the whole form, box
by box, and takes longer the longer the form is. The new inspector looks at
the first two boxes and stops. That is enough, because the form always ends on
a ticked box: if box one is empty, the form cannot have ended there, so there
must be a ticked box further down. Both inspectors give the same answer on
every form a clerk could have filled in. Hand them a sheet no clerk would
produce (two boxes, the second one empty) and they disagree. The new
inspector's instructions are shorter, but the clerk's work did not get any
smaller: the clerk had already checked every floor.
confidence: 82
breaks: the story suggests the short inspector is the best possible and that the whole procedure got cheaper; neither is proved. 19 instructions is a hand-found upper bound with no lower bound behind it, the encoder's cost is not counted at all, and "shorter instructions" here is a count of Brainfuck instructions, not a description length in the paper's sense. That the old inspector takes longer on a longer form rests on the in-tree fuel bound, which grows with the tape but is only an upper bound; no lower bound on its running time is proved here.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="6" y="34" width="12" height="14" rx="1.5" stroke="var(--green)" stroke-width="2"/>
  <rect x="18" y="34" width="12" height="14" rx="1.5" stroke="var(--green)" stroke-width="2"/>
  <rect x="30" y="34" width="12" height="14" rx="1.5" stroke="var(--text3)"/>
  <rect x="42" y="34" width="12" height="14" rx="1.5" stroke="var(--text3)"/>
  <rect x="54" y="34" width="12" height="14" rx="1.5" stroke="var(--text3)"/>
  <rect x="66" y="34" width="8" height="14" rx="1.5" stroke="var(--text3)" stroke-dasharray="2 2"/>
  <text x="9.5" y="44" font-size="7" fill="var(--green)" stroke="none">2</text>
  <text x="21.5" y="44" font-size="7" fill="var(--green)" stroke="none">1</text>
  <path d="M8 26 L8 20 L28 20 L28 26" stroke="var(--green)" stroke-width="2"/>
  <text x="11" y="15" font-size="6" fill="var(--green)" stroke="none">19</text>
  <path d="M8 56 L8 62 L72 62 L72 56" stroke="var(--amber)"/>
  <text x="33" y="72" font-size="6" fill="var(--amber)" stroke="none">102</text>
  <line x1="33" y1="41" x2="39" y2="41" stroke="var(--text3)"/>
  <line x1="45" y1="41" x2="51" y2="41" stroke="var(--text3)"/>
  <line x1="57" y1="41" x2="63" y2="41" stroke="var(--text3)"/>
</svg>
-/

/- REFERENCES
PAPER: Schmidhuber, "Simple Algorithmic Theory of Subjective Beauty, Novelty, Surprise, Interestingness, Attention, Curiosity, Creativity, Art, Science, Music, Jokes", Journal of the Society of Instrument and Control Engineers 48(1):21-32 (2009)
  url: https://doi.org/10.11499/sicejl.48.21
  doi: 10.11499/sicejl.48.21
  "Section 1 (reference marks omitted): 'Unfortunately there is no general way of finding the shortest program computing any given data. Therefore physicists have traditionally proceeded incrementally, [...] essentially trying to find a program that compresses the observed data better than the best previously known program.' This module is an instance of that activity on the project's own toy law, by analogy only; the paper asserts nothing about Brainfuck, finite spectra or gap predicates."

PAPER: Schmidhuber, "Driven by Compression Progress", in Anticipatory Behavior in Adaptive Learning Systems, LNCS (LNAI) vol. 5499, pp. 48-76, Springer (2009)
  url: https://arxiv.org/abs/0812.4360
  doi: 10.1007/978-3-642-02565-5_4
  "The long version; its arXiv journal-ref names the SICE paper as the 'Short version'. The title is given in the short form used by the scoping pass's literature notes (the subtitle is omitted), and only the bibliographic record was checked: the printed LNCS text was not consulted. Listed for orientation only: no statement of this module is taken from it."
-/

import PhysProof.Foundations.ItFromBit.ItFromBit
import PhysProof.Foundations.Interpretability.FuelBoundedAgreeBF
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

/-! # PhysProof.Foundations.ItFromBit.ShortGapDetector
One-line answer: under the in-tree unary encoding the gap verdict of a finite
spectrum is a predicate of the first two tape bytes, and the 19-instruction
Brainfuck program `,[-[,[--[+>+<]]]]>.` decides it at every fuel from 19 up; the
encoding does the work.
## Main definitions  `addTail`, `gapFromPrefix2`, `tinyGapDetector`, `instrCount`, `flatCount`
## Main results      `bfRun_addTail` — a run halting with unread input ignores appended input;
`hasGap_eq_gapFromPrefix2` — the verdict is a two-byte predicate of the encoding;
`tinyGapDetector_correct_of_vals_fuel`, `tinyGapDetector_correct_of_vals` — the short program prints the two-byte predicate on `{1,2}`-valued tapes;
`tinyGapDetector_correct_on_encodings` — hence the gap verdict on `encodeUnary` images;
`it_from_bit_tiny`, `it_from_bit_tiny_fuel`, `it_from_bit_tiny_fuel_sharp` — gap iff the short program prints 1, exactly from fuel 19;
`tinyGapDetector_agrees_on_encodings`, `tinyGapDetector_differs_off_image` — same on images, different off them;
`flatCount_tinyGapDetector`, `flatCount_gapDetectorUnaryAST` — 19 and 102, kernel-checked.
## Why this matters  It measures how much of `it_from_bit` is carried by the
tape encoding, and supplies a generic input-tail lemma for the interpreter.
## Where it breaks   No lower bound on program size and no minimality: 19
instructions is a hand-found upper bound. Nothing is a statement about
description length. The short and long programs agree only on `encodeUnary`
images. The encoder's cost is not counted.
Provenance: 2026-10-05, scoping pass on Schmidhuber (2009); sources
`c15.lean` and `c15_skeptic_twobyte.lean` of that pass, plus review additions
of the same date (fuel bound 19, off-alphabet control). -/

namespace PhysProof.ItFromBit.ShortGapDetector

/-! ## Part 1 — input-tail independence for `bfRun` (any program) -/

/-- Append `t` to the unread input of a machine state. A definition, used only
    to state `bfRun_addTail`. -/
def addTail (s : BFState) (t : List UInt8) : BFState :=
  { s with inputBuf := s.inputBuf ++ t }

/-- Bookkeeping: one interpreter step keeps an empty input buffer empty. A case
    split on the instruction (`,` on an empty buffer writes 0 and leaves the
    buffer empty). -/
theorem bfExecOne_inputBuf_nil {prog p' : List BFInstruction} {s s1 : BFState}
    (h : bfExecOne prog s = some (p', s1)) (hs : s.inputBuf = []) : s1.inputBuf = [] := by
  match prog with
  | [] => simp [bfExecOne] at h
  | .moveRight :: rest | .moveLeft :: rest | .increment :: rest
  | .decrement :: rest | .output :: rest =>
    simp only [bfExecOne, Option.some.injEq, Prod.mk.injEq] at h
    rw [← h.2]; simpa [BFState.write] using hs
  | .input :: rest =>
    simp only [bfExecOne, hs, Option.some.injEq, Prod.mk.injEq] at h
    rw [← h.2]; simpa [BFState.write] using hs
  | .loop body :: rest =>
    simp only [bfExecOne] at h
    split at h <;>
      (simp only [Option.some.injEq, Prod.mk.injEq] at h; rw [← h.2]; exact hs)

/-- Bookkeeping: a fuel-bounded run that starts with an empty input buffer ends
    with an empty input buffer. Induction on fuel over
    `bfExecOne_inputBuf_nil`. Used contrapositively: a run that ends with
    unread input had unread input at every earlier step. -/
theorem bfRun_inputBuf_nil (n : Nat) : ∀ (prog : List BFInstruction) (s s' : BFState),
    bfRun prog s n = some s' → s.inputBuf = [] → s'.inputBuf = [] := by
  induction n with
  | zero =>
    intro prog s s' h hs
    simp only [bfRun] at h
    split at h
    · cases h; exact hs
    · cases h
  | succ n ih =>
    intro prog s s' h hs
    unfold bfRun at h
    match hx : bfExecOne prog s with
    | none => rw [hx] at h; cases h; exact hs
    | some (p', s1) =>
      rw [hx] at h
      exact ih p' s1 s' h (bfExecOne_inputBuf_nil hx hs)

/-- Bookkeeping: one interpreter step commutes with appending input, provided
    the buffer is nonempty before the step. A case split on the instruction;
    the hypothesis is needed only for `,`, which on an empty buffer would read
    the first appended byte instead of writing 0. -/
theorem bfExecOne_addTail (prog : List BFInstruction) (s : BFState) (t : List UInt8)
    (hs : s.inputBuf ≠ []) :
    bfExecOne prog (addTail s t)
      = (bfExecOne prog s).map (fun ps => (ps.1, addTail ps.2 t)) := by
  match prog with
  | [] => rfl
  | .moveRight :: rest | .moveLeft :: rest | .increment :: rest
  | .decrement :: rest | .output :: rest => rfl
  | .input :: rest =>
    match hb : s.inputBuf with
    | [] => exact absurd hb hs
    | b :: bs =>
      simp [bfExecOne, addTail, hb, BFState.write]
  | .loop body :: rest =>
    simp only [bfExecOne]
    have hc : (addTail s t).current = s.current := rfl
    rw [hc]
    split <;> rfl

/-- **Tail independence.** For any Brainfuck program: a fuel-bounded run that
    halts with unread input left over is unchanged by appending more input,
    except that the appended bytes sit at the end of the leftover buffer.

    The hypothesis `s'.inputBuf ≠ []` cannot simply be dropped: a run that
    exhausts its input may execute `,` on the empty buffer (writing 0), and
    appending input would change that read (the program `,.` on the empty
    tape, checked as an example below). It is a sufficient condition; no
    claim is made that it is the weakest one. Generic over programs; it does
    not mention the gap detector. Elementary; by a grep on 2026-10-05 the
    tracked tree has input-buffer lemmas for input-free programs
    (`bfRun_noInput_preserves_inputBuf`) and for appending PROGRAM text
    (`bfRun_append`), but not this statement. -/
theorem bfRun_addTail (t : List UInt8) (n : Nat) :
    ∀ (prog : List BFInstruction) (s s' : BFState),
      bfRun prog s n = some s' → s'.inputBuf ≠ [] →
      bfRun prog (addTail s t) n = some (addTail s' t) := by
  induction n with
  | zero =>
    intro prog s s' h _
    simp only [bfRun] at h ⊢
    split at h
    · rename_i hp; cases h; rw [if_pos hp]
    · cases h
  | succ n ih =>
    intro prog s s' h hne
    have hs : s.inputBuf ≠ [] := fun h0 => hne (bfRun_inputBuf_nil (n + 1) prog s s' h h0)
    unfold bfRun at h ⊢
    rw [bfExecOne_addTail prog s t hs]
    match hx : bfExecOne prog s with
    | none => rw [hx] at h; cases h; rfl
    | some (p', s1) =>
      rw [hx] at h
      exact ih p' s1 s' h hne

/-! ## Part 2 — the gap verdict is a predicate of the first two tape bytes -/

/-- The two-byte predicate on a byte tape: cell 0 is 2 ("level 0 present") and
    cell 1 is 1 ("level 1 absent"). A definition on arbitrary byte tapes; it
    is related to the in-tree `hasGap` only on `encodeUnary` images, by
    `hasGap_eq_gapFromPrefix2`. -/
def gapFromPrefix2 (enc : List UInt8) : Bool :=
  match enc with
  | a :: b :: _ => a == 2 && b == 1
  | _ => false

/-- Thin: the `Prop` reading of the in-tree Boolean closed form
    `gapDetectorDirect` (`Foundations/ItFromBit/GapCorrectness.lean`): ground
    level present, level 1 absent, some level at or above 2 present. Not new;
    it unfolds the in-tree definition and is here only so that
    `hasGap_eq_gapFromPrefix2` can cite `gapDetectorDirect_eq_hasGap`. -/
theorem gapDetectorDirect_iff (spec : FiniteSpectrum) :
    gapDetectorDirect spec = true ↔ (0 ∈ spec ∧ 1 ∉ spec ∧ ∃ e ∈ spec, 2 ≤ e) := by
  simp only [gapDetectorDirect, List.contains_eq_mem, ge_iff_le, Bool.and_eq_true,
    decide_eq_true_eq, Bool.not_eq_eq_eq_not, Bool.not_true, decide_eq_false_iff_not,
    List.any_eq_true, and_assoc]

/-- Bookkeeping (private helper): a running maximum is either its initial value
    or one of the folded elements. -/
private theorem foldl_max_eq_or_mem (x : Nat) (xs : List Nat) :
    xs.foldl Nat.max x = x ∨ xs.foldl Nat.max x ∈ xs := by
  induction xs generalizing x with
  | nil => left; rfl
  | cons y ys ih =>
    simp only [List.foldl_cons]
    rcases ih (Nat.max x y) with h | h
    · rw [h]
      rcases Nat.le_total x y with hxy | hxy
      · right
        have h' : Nat.max x y = y := Nat.max_eq_right hxy
        rw [h']; exact List.mem_cons_self
      · left
        exact (Nat.max_eq_left hxy : Nat.max x y = x)
    · right; exact List.mem_cons_of_mem _ h

/-- Bookkeeping: the length of the encoding of a nonempty spectrum is its
    largest level plus one. Unfolds the in-tree `encodeUnary`; re-derived here,
    with the same proof, because the in-tree length lemma
    (`encodeUnary_length'`) is private to `GapCorrectness.lean`. -/
theorem encodeUnary_length_cons (a : Nat) (as : List Nat) :
    (encodeUnary (a :: as)).length = as.foldl Nat.max a + 1 := by
  change (List.range (List.foldl Nat.max a as + 1) |>.map fun i =>
    if (a :: as).contains i then (2 : UInt8) else 1).length = _
  simp [List.length_map, List.length_range]

/-- Bookkeeping: an encoding with at least three cells comes from a spectrum
    with a level at or above 2 (its largest level). -/
theorem exists_ge_two_of_three_le_length (spec : FiniteSpectrum)
    (h : 3 ≤ (encodeUnary spec).length) : ∃ e ∈ spec, 2 ≤ e := by
  cases spec with
  | nil => simp [encodeUnary_nil] at h
  | cons a as =>
    rw [encodeUnary_length_cons] at h
    rcases foldl_max_eq_or_mem a as with hm | hm
    · exact ⟨a, List.mem_cons_self, by omega⟩
    · exact ⟨_, List.mem_cons_of_mem _ hm, by omega⟩

/-- Bookkeeping, and the observation that makes two bytes enough: the last
    cell of an encoding marks the largest level, which is present. So an
    encoding of length exactly two comes from a spectrum containing level 1,
    and "cell 1 is 1" can only happen on a tape with a third cell. -/
theorem one_mem_of_length_two (spec : FiniteSpectrum)
    (h : (encodeUnary spec).length = 2) : 1 ∈ spec := by
  cases spec with
  | nil => simp [encodeUnary_nil] at h
  | cons a as =>
    rw [encodeUnary_length_cons] at h
    rcases foldl_max_eq_or_mem a as with hm | hm
    · have : a = 1 := by omega
      subst this; exact List.mem_cons_self
    · have h1 : List.foldl Nat.max a as = 1 := by omega
      rw [h1] at hm; exact List.mem_cons_of_mem _ hm

/-- **The gap verdict is a predicate of the first two tape bytes.** For every
    finite spectrum, `hasGap spec` equals "cell 0 is 2 and cell 1 is 1" read
    off `encodeUnary spec`.

    The encoding does the work: `encodeUnary` writes `spec.contains 0` and
    `spec.contains 1` into cells 0 and 1, and its length convention (last cell
    always 2, `one_mem_of_length_two`) supplies the third clause of the
    in-tree closed form `gapDetectorDirect_eq_hasGap`, from which this is
    derived. This is a property of the encoding as much as of the gap
    predicate; off the image of `encodeUnary` the predicate `gapFromPrefix2`
    has no stated meaning. Elementary (reading a positional encoding); no
    source in print was looked for beyond the scoping pass's own notes. -/
theorem hasGap_eq_gapFromPrefix2 (spec : FiniteSpectrum) :
    hasGap spec = gapFromPrefix2 (encodeUnary spec) := by
  rw [← gapDetectorDirect_eq_hasGap, Bool.eq_iff_iff, gapDetectorDirect_iff]
  have hlt : ∀ x ∈ spec, x < (encodeUnary spec).length := spec_elem_lt_encodeLen spec
  have hget := encodeUnary_getElem spec
  have h3 := exists_ge_two_of_three_le_length spec
  have h2 := one_mem_of_length_two spec
  generalize encodeUnary spec = enc at hlt hget h3 h2
  match enc, hlt, hget, h3, h2 with
  | [], hlt, _, _, _ =>
    simp only [gapFromPrefix2]
    constructor
    · rintro ⟨h0, _, _⟩; exact absurd (hlt 0 h0) (by simp)
    · intro h; exact absurd h (by simp)
  | [_], hlt, _, _, _ =>
    simp only [gapFromPrefix2]
    constructor
    · rintro ⟨_, _, e, he, hle⟩
      have : e < 1 := hlt e he
      omega
    · intro h; exact absurd h (by simp)
  | [a, b], _, hget, _, h2 =>
    have h1 : 1 ∈ spec := h2 rfl
    have hb : b = if spec.contains 1 then (2 : UInt8) else 1 := hget 1 (by simp)
    rw [if_pos (List.contains_iff_mem.mpr h1)] at hb
    subst hb
    simp only [gapFromPrefix2, Bool.and_eq_true, beq_iff_eq]
    constructor
    · rintro ⟨_, h1', _⟩; exact absurd h1 h1'
    · rintro ⟨_, hc⟩; exact absurd hc (by decide)
  | a :: b :: c :: t, _, hget, h3, _ =>
    have ha : a = if spec.contains 0 then (2 : UInt8) else 1 := hget 0 (by simp)
    have hb : b = if spec.contains 1 then (2 : UInt8) else 1 := hget 1 (by simp)
    have h3' := h3 (by simp)
    simp only [gapFromPrefix2, Bool.and_eq_true, beq_iff_eq]
    constructor
    · rintro ⟨h0, h1, _⟩
      refine ⟨?_, ?_⟩
      · rw [ha, if_pos (List.contains_iff_mem.mpr h0)]
      · rw [hb, if_neg (fun hc => h1 (List.contains_iff_mem.mp hc))]
    · rintro ⟨h2', h1⟩
      refine ⟨?_, ?_, h3'⟩
      · by_contra hc
        rw [ha, if_neg (fun h => hc (List.contains_iff_mem.mp h))] at h2'
        exact absurd h2' (by decide)
      · intro hc
        rw [hb, if_pos (List.contains_iff_mem.mpr hc)] at h1
        exact absurd h1 (by decide)

/-- Bookkeeping: the byte tape `[2, 1]` is not the encoding of any spectrum
    (an encoding of length two has cell 1 equal to 2). This is what makes
    `[2, 1]` an OFF-IMAGE control tape in Part 4. -/
theorem two_one_not_encoding (spec : FiniteSpectrum) : encodeUnary spec ≠ [2, 1] := by
  intro h
  have h1 : 1 ∈ spec := one_mem_of_length_two spec (by rw [h]; rfl)
  have hget := encodeUnary_getElem spec
  generalize encodeUnary spec = enc at h hget
  subst h
  have hb := hget 1 (by simp)
  rw [if_pos (List.contains_iff_mem.mpr h1)] at hb
  exact absurd hb (by decide)

/-! ## Part 3 — the 19-instruction program -/

/-- The short program `,[-[,[--[+>+<]]]]>.` as an interpreter AST: read cell
    0; if it is neither 0 nor 1, read cell 1 (overwriting the working cell);
    if that is neither 0 nor 2, count the output cell up once per pass while
    the working cell counts up to 0 (a single pass, leaving 1, when the byte
    read was 1); print the output cell. Two reads. Found by hand; a
    definition, with no claim that it is the shortest. -/
def tinyGapDetector : List BFInstruction :=
  [ .input,
    .loop [ .decrement,
      .loop [ .input,
        .loop [ .decrement, .decrement,
          .loop [ .increment, .moveRight, .increment, .moveLeft ] ] ] ],
    .moveRight, .output ]

/-- The 7 tapes of length at most 2 with cells in `{1,2}`. Proof scaffolding. -/
def tapesUpToTwo : List (List UInt8) :=
  let xs : List UInt8 := [1, 2]
  [[]] ++ xs.map (fun a => [a]) ++ (xs.flatMap fun a => xs.map fun b => [a, b])

/-- The 8 tapes of length exactly 3 with cells in `{1,2}`. Proof scaffolding. -/
def tapesOfThree : List (List UInt8) :=
  let xs : List UInt8 := [1, 2]
  xs.flatMap fun a => xs.flatMap fun b => xs.map fun c => [a, b, c]

/-- Bookkeeping (finite kernel evaluation, `decide +kernel`): on each of the 7
    short tapes the program halts within fuel 19 and prints the two-byte
    predicate. -/
theorem tinyGapDetector_on_tapesUpToTwo : tapesUpToTwo.all (fun enc =>
    bfRunOnInput tinyGapDetector enc 19 == some [if gapFromPrefix2 enc then 1 else 0]) = true := by
  decide +kernel

/-- Bookkeeping (finite kernel evaluation, `decide +kernel`): on each of the 8
    three-cell tapes the program halts within fuel 19, prints the two-byte
    predicate, AND leaves unread input (it reads at most two cells). The
    leftover-input clause is what lets `bfRun_addTail` extend the table to
    every longer tape. -/
theorem tinyGapDetector_on_tapesOfThree : tapesOfThree.all (fun enc =>
    (bfRun tinyGapDetector (BFState.initial enc) 19).map (fun s => (s.outputBuf, s.inputBuf.isEmpty))
      == some ([if gapFromPrefix2 enc then 1 else 0], false)) = true := by
  decide +kernel

/-- **Correctness of the short program on `{1,2}`-valued tapes, at every fuel
    from 19 up.** On every byte tape whose cells are all 1 or 2, of any
    length, the 19-instruction program halts within 19 interpreter steps and
    prints the two-byte predicate.

    Proof: 7 + 8 finite kernel evaluations at fuel 19, extended to all longer
    tapes by `bfRun_addTail` and to all larger fuel by the in-tree
    `PhysProof.Interpretability.bfRunOnInput_of_eq_some_of_le`. The hypothesis
    on the cell values is used and cannot be dropped
    (`tinyGapDetector_wrong_off_alphabet`): the program tests "cell 0 is
    neither 0 nor 1" and "cell 1 is neither 0 nor 2", which is the same test
    as "cell 0 is 2, cell 1 is 1" on this alphabet and not in general. A
    statement about one concrete program. Fuel 18 is not enough
    (`tinyGapDetector_fuel_eighteen_insufficient`); the bound counts
    interpreter steps and says nothing about program size. -/
theorem tinyGapDetector_correct_of_vals_fuel (enc : List UInt8) (hv : ∀ v ∈ enc, v = 1 ∨ v = 2)
    (fuel : Nat) (hfuel : 19 ≤ fuel) :
    bfRunOnInput tinyGapDetector enc fuel = some [if gapFromPrefix2 enc then 1 else 0] := by
  refine PhysProof.Interpretability.bfRunOnInput_of_eq_some_of_le (k := 19) ?_ hfuel
  have short : ∀ e ∈ tapesUpToTwo,
      bfRunOnInput tinyGapDetector e 19 = some [if gapFromPrefix2 e then 1 else 0] := by
    intro e he
    simpa using List.all_eq_true.mp tinyGapDetector_on_tapesUpToTwo e he
  have long : ∀ (a b c : UInt8) (t : List UInt8), [a, b, c] ∈ tapesOfThree →
      bfRunOnInput tinyGapDetector (a :: b :: c :: t) 19
        = some [if gapFromPrefix2 (a :: b :: c :: t) then 1 else 0] := by
    intro a b c t h
    have h4 := List.all_eq_true.mp tinyGapDetector_on_tapesOfThree _ h
    have hg : gapFromPrefix2 (a :: b :: c :: t) = gapFromPrefix2 [a, b, c] := rfl
    rw [hg]
    match hrun : bfRun tinyGapDetector (BFState.initial [a, b, c]) 19 with
    | none => rw [hrun] at h4; simp at h4
    | some s' =>
      rw [hrun] at h4
      simp only [Option.map_some, beq_iff_eq, Option.some.injEq, Prod.mk.injEq] at h4
      have hne : s'.inputBuf ≠ [] := by
        intro h0; rw [h0] at h4; simp at h4
      have := bfRun_addTail t 19 _ _ _ hrun hne
      have hinit : addTail (BFState.initial [a, b, c]) t = BFState.initial (a :: b :: c :: t) := rfl
      rw [hinit] at this
      unfold bfRunOnInput
      rw [this]
      change some ((addTail s' t).outputBuf) = _
      have ho : (addTail s' t).outputBuf = s'.outputBuf := rfl
      rw [ho, h4.1]
  match enc, hv with
  | [], _ => exact short _ (by decide)
  | [a], hv =>
    rcases hv a (by simp) with rfl | rfl <;> exact short _ (by decide)
  | [a, b], hv =>
    rcases hv a (by simp) with rfl | rfl <;> rcases hv b (by simp) with rfl | rfl <;>
      exact short _ (by decide)
  | a :: b :: c :: t, hv =>
    rcases hv a (by simp) with rfl | rfl <;> rcases hv b (by simp) with rfl | rfl <;>
      rcases hv c (by simp) with rfl | rfl <;> exact long _ _ _ t (by decide)

/-- Thin (the fuel-100 instance of `tinyGapDetector_correct_of_vals_fuel`):
    correctness of the short program on `{1,2}`-valued tapes at fuel 100.
    Kept under this name because fuel 100 is the constant at which the
    scoping pass first kernel-checked the statement; fuel 100 is sufficient
    and not least (19 is). -/
theorem tinyGapDetector_correct_of_vals (enc : List UInt8) (hv : ∀ v ∈ enc, v = 1 ∨ v = 2) :
    bfRunOnInput tinyGapDetector enc 100 = some [if gapFromPrefix2 enc then 1 else 0] :=
  tinyGapDetector_correct_of_vals_fuel enc hv 100 (by decide)

/-- **Correctness on encoded spectra.** On the unary encoding of every finite
    spectrum the 19-instruction program, at every fuel from 19 up, prints the
    gap verdict. A corollary of `tinyGapDetector_correct_of_vals_fuel`,
    `hasGap_eq_gapFromPrefix2` and the in-tree `encodeUnary_mem_val`.

    The statement is about `encodeUnary` images only; off them the program
    and the in-tree detector differ (`tinyGapDetector_differs_off_image`).
    The encoding does the work: the program reads two answers the encoder
    wrote. -/
theorem tinyGapDetector_correct_on_encodings (spec : FiniteSpectrum) (fuel : Nat)
    (hfuel : 19 ≤ fuel) :
    bfRunOnInput tinyGapDetector (encodeUnary spec) fuel = some [if hasGap spec then 1 else 0] := by
  rw [hasGap_eq_gapFromPrefix2]
  exact tinyGapDetector_correct_of_vals_fuel _ (encodeUnary_mem_val spec) fuel hfuel

/-- **It from bit, with the 19-instruction program.** A finite spectrum has a
    gap iff the short program prints 1 on its unary encoding, at fuel 100.

    Same left-hand side and same shape as the in-tree `it_from_bit`, with the
    102-character detector replaced by `tinyGapDetector` and the
    tape-length-dependent fuel bound of that statement replaced by a constant.
    A corollary (one rewrite from `tinyGapDetector_correct_on_encodings`).
    The brevity comes from the encoding, which has already done the
    classification; this is not a statement about description length, and 19
    instructions (also 19 characters rendered, `tinyGapDetector_rendered_length`,
    the unit of the public 102) is not claimed minimal. The left-hand side is the in-tree toy
    predicate: its existential over the gap width is witnessed by width 2
    whenever it holds, so it never uses the size of the gap. -/
theorem it_from_bit_tiny (spec : FiniteSpectrum) :
    (∃ Δ : Nat, FiniteSpectrumHasGap spec Δ) ↔
      bfRunOnInput tinyGapDetector (encodeUnary spec) 100 = some [1] := by
  rw [← hasGap_iff_finiteSpectrumHasGap,
    tinyGapDetector_correct_on_encodings spec 100 (by decide)]
  cases hasGap spec <;> simp

/-- The same equivalence at every fuel from 19 up. A corollary (one rewrite
    from `tinyGapDetector_correct_on_encodings`); the bound 19 is exact, see
    `it_from_bit_tiny_fuel_sharp`. -/
theorem it_from_bit_tiny_fuel (spec : FiniteSpectrum) (fuel : Nat) (hfuel : 19 ≤ fuel) :
    (∃ Δ : Nat, FiniteSpectrumHasGap spec Δ) ↔
      bfRunOnInput tinyGapDetector (encodeUnary spec) fuel = some [1] := by
  rw [← hasGap_iff_finiteSpectrumHasGap, tinyGapDetector_correct_on_encodings spec fuel hfuel]
  cases hasGap spec <;> simp

/-! ## Part 4 — controls: same on images, different off them; fuel; counts -/

/-- Thin (two correctness theorems composed): on the unary encoding of every
    finite spectrum the short program and the in-tree `gapDetectorUnaryAST`
    print the same output, at every common fuel meeting the in-tree bound of
    `gapDetectorUnary_correct`. Agreement is on `encodeUnary` images only; see
    `tinyGapDetector_differs_off_image`. -/
theorem tinyGapDetector_agrees_on_encodings (spec : FiniteSpectrum) (fuel : Nat)
    (hfuel : (encodeUnary spec).length * 25 + 1200 ≤ fuel) :
    bfRunOnInput tinyGapDetector (encodeUnary spec) fuel
      = bfRunOnInput gapDetectorUnaryAST (encodeUnary spec) fuel := by
  rw [tinyGapDetector_correct_on_encodings spec fuel (by omega),
    gapDetectorUnary_correct spec fuel hfuel]

/-- Thin (one finite kernel evaluation): the off-image inequivalence control.
    On the byte tape `[2, 1]`, which is not the encoding of any spectrum
    (`two_one_not_encoding`), the short program prints 1 and the in-tree
    detector prints 0. The two programs are different functions on byte tapes
    that coincide on `encodeUnary` images: "same law, shorter program" holds
    only relative to the encoding. -/
theorem tinyGapDetector_differs_off_image :
    bfRunOnInput tinyGapDetector [2, 1] 100 = some [1] ∧
    bfRunOnInput gapDetectorUnaryAST [2, 1] 1250 = some [0] := by
  decide +kernel

/-- Thin (a corollary of `tinyGapDetector_differs_off_image` and fuel
    monotonicity): the off-image disagreement holds at every common fuel at
    or above 1250, so it is not an artefact of the two fuel constants. -/
theorem tinyGapDetector_differs_off_image_fuel (fuel : Nat) (hfuel : 1250 ≤ fuel) :
    bfRunOnInput tinyGapDetector [2, 1] fuel ≠ bfRunOnInput gapDetectorUnaryAST [2, 1] fuel := by
  have h1 := PhysProof.Interpretability.bfRunOnInput_of_eq_some_of_le
    tinyGapDetector_differs_off_image.1 (show 100 ≤ fuel by omega)
  have h2 := PhysProof.Interpretability.bfRunOnInput_of_eq_some_of_le
    tinyGapDetector_differs_off_image.2 hfuel
  rw [h1, h2]
  decide

/-- Thin (one finite kernel evaluation): the off-alphabet control. On the byte
    tape `[3, 1]` the short program prints 1 although the two-byte predicate
    is false, so the hypothesis "all cells are 1 or 2" of
    `tinyGapDetector_correct_of_vals_fuel` cannot be dropped. -/
theorem tinyGapDetector_wrong_off_alphabet :
    bfRunOnInput tinyGapDetector [3, 1] 100 = some [1] ∧ gapFromPrefix2 [3, 1] = false := by
  decide +kernel

/-- Thin (one finite kernel evaluation): the non-vacuity control. Both
    verdicts occur: the spectrum `[0, 2]` has a gap and the program prints 1;
    `[0, 1, 2]` has none and it prints 0. -/
theorem tinyGapDetector_both_verdicts :
    bfRunOnInput tinyGapDetector (encodeUnary [0, 2]) 100 = some [1] ∧
    bfRunOnInput tinyGapDetector (encodeUnary [0, 1, 2]) 100 = some [0] := by
  decide +kernel

/-- Thin (one finite kernel evaluation): the fuel control. At fuel 18 the run
    on the encoding of `[0, 2]` has not halted, so the fuel hypothesis of
    `it_from_bit_tiny_fuel` is not idle. -/
theorem tinyGapDetector_fuel_eighteen_insufficient :
    bfRunOnInput tinyGapDetector (encodeUnary [0, 2]) 18 = none := by
  decide +kernel

/-- Thin (fuel monotonicity plus `tinyGapDetector_fuel_eighteen_insufficient`):
    the fuel bound 19 of `it_from_bit_tiny_fuel` is exact. The equivalence
    "gap iff the short program prints 1" holds for every finite spectrum at a
    given fuel exactly when that fuel is at least 19.

    This is a statement about interpreter steps of this one program. It is
    not a statement about program size, and it gives no bound for any other
    program. -/
theorem it_from_bit_tiny_fuel_sharp (fuel : Nat) :
    (∀ spec : FiniteSpectrum, (∃ Δ : Nat, FiniteSpectrumHasGap spec Δ) ↔
      bfRunOnInput tinyGapDetector (encodeUnary spec) fuel = some [1]) ↔ 19 ≤ fuel := by
  constructor
  · intro h
    by_contra hlt
    have hgap : ∃ Δ : Nat, FiniteSpectrumHasGap [0, 2] Δ :=
      (hasGap_iff_finiteSpectrumHasGap [0, 2]).mp (by decide)
    have h18 := PhysProof.Interpretability.bfRunOnInput_of_eq_some_of_le
      ((h [0, 2]).mp hgap) (show fuel ≤ 18 by omega)
    rw [tinyGapDetector_fuel_eighteen_insufficient] at h18
    exact absurd h18 (by decide)
  · exact fun hfuel spec => it_from_bit_tiny_fuel spec fuel hfuel

mutual
/-- Flat size of one Brainfuck instruction: a non-loop instruction counts 1
    and a loop counts 2 (its two brackets) plus the flat count of its body.
    A definition (structural recursion, so `decide` evaluates it). -/
def instrCount : BFInstruction → Nat
  | .loop body => 2 + flatCount body
  | _ => 1
/-- Flat instruction count of a Brainfuck AST: the sum of `instrCount` over
    the program. A definition; it is ONE convention for program size among
    several (the tree also uses the character count of the rendered program
    and a top-level node count), and it is not a description length. -/
def flatCount : List BFInstruction → Nat
  | [] => 0
  | i :: rest => instrCount i + flatCount rest
end

/-- Bookkeeping (kernel-checked count): the short program has flat instruction
    count 19. An upper bound found by hand on the size of a correct detector
    under this convention; no lower bound is proved. The public figure 102
    for the in-tree detector is quoted as a character count and this 19 is an
    instruction count, so the two numbers as quoted are in different units
    and are not directly comparable; the same-unit companions are
    `flatCount_gapDetectorUnaryAST` and the two rendered-length theorems.
    This theorem changes no public text. -/
theorem flatCount_tinyGapDetector : flatCount tinyGapDetector = 19 := by
  decide

/-- Bookkeeping (kernel-checked count): the in-tree detector has flat
    instruction count 102 under the same convention. The project's identity
    lines quote 102 as a CHARACTER count of the rendered program; this theorem
    is the same-unit companion of `flatCount_tinyGapDetector` and changes no
    public text. -/
theorem flatCount_gapDetectorUnaryAST : flatCount gapDetectorUnaryAST = 102 := by
  decide

/-- Bookkeeping (kernel-checked count): the rendered text of the short program
    has 19 characters, so under the character-count convention of the public
    102 the short program also reads 19. -/
theorem tinyGapDetector_rendered_length : (instrListToString tinyGapDetector).length = 19 := by
  decide

/-- Bookkeeping (kernel-checked count): the rendered text of the in-tree
    detector has 102 characters. This is the public character count itself,
    recorded here so that both programs are counted under both conventions in
    one file; the tree checks the same number on a derived byte list
    (`gapCode.length = 102` in `Foundations/Awareness/RichWitness.lean`). -/
theorem gapDetectorUnaryAST_rendered_length :
    (instrListToString gapDetectorUnaryAST).length = 102 := by
  decide

/-! ## Inline tests (CLAUDE.md principle 6) -/

#check (bfRun_addTail)
#check (hasGap_eq_gapFromPrefix2)
#check (tinyGapDetector_correct_of_vals_fuel)
#check (it_from_bit_tiny)
#check (it_from_bit_tiny_fuel_sharp)
#check (tinyGapDetector_differs_off_image)

/-- Concrete instance: the rendered short program. -/
example : instrListToString tinyGapDetector = ",[-[,[--[+>+<]]]]>." := by decide

/-- Bookkeeping, definitional: the two proof-scaffolding tables have 7 and 8
    entries, read back by `decide`. -/
example : tapesUpToTwo.length = 7 ∧ tapesOfThree.length = 8 := by decide

/-- Concrete instances of the two-byte law, including an unsorted spectrum
    with a repeated level: its encoding is `[2,1,1,1,1,2]` and the verdict is
    read off the first two cells. This first one is definitional: the
    encoding is evaluated by `decide`. -/
example : encodeUnary [5, 0, 5] = [2, 1, 1, 1, 1, 2] := by decide
-- Definitional check: the in-tree `hasGap` evaluated by `decide`.
example : hasGap [5, 0, 5] = true := by decide
example : gapFromPrefix2 (encodeUnary [5, 0, 5]) = true := by
  rw [← hasGap_eq_gapFromPrefix2]; decide
-- Definitional checks: the in-tree `hasGap` evaluated by `decide` on three
-- spectra without a gap (empty, ground level only, no empty band).
example : hasGap [] = false ∧ hasGap [0] = false ∧ hasGap [0, 1, 2] = false := by decide

/-- Concrete instance of `it_from_bit_tiny`: the spectrum `[0, 3, 7]` has a
    gap, so the short program prints 1 on its encoding, at fuel 100, at fuel
    19 and at any larger fuel. -/
example : bfRunOnInput tinyGapDetector (encodeUnary [0, 3, 7]) 100 = some [1] :=
  (it_from_bit_tiny [0, 3, 7]).mp
    ((hasGap_iff_finiteSpectrumHasGap [0, 3, 7]).mp (by decide))
example : bfRunOnInput tinyGapDetector (encodeUnary [0, 3, 7]) 19 = some [1] :=
  (it_from_bit_tiny_fuel [0, 3, 7] 19 (Nat.le_refl 19)).mp
    ((hasGap_iff_finiteSpectrumHasGap [0, 3, 7]).mp (by decide))
example : bfRunOnInput tinyGapDetector (encodeUnary [0, 3, 7]) 5000 = some [1] :=
  (it_from_bit_tiny_fuel [0, 3, 7] 5000 (by decide)).mp
    ((hasGap_iff_finiteSpectrumHasGap [0, 3, 7]).mp (by decide))

/-- Concrete instance of `it_from_bit_tiny_fuel_sharp`: at fuel 18 the
    equivalence fails for some spectrum. -/
example : ¬ ∀ spec : FiniteSpectrum, (∃ Δ : Nat, FiniteSpectrumHasGap spec Δ) ↔
    bfRunOnInput tinyGapDetector (encodeUnary spec) 18 = some [1] :=
  fun h => absurd ((it_from_bit_tiny_fuel_sharp 18).mp h) (by decide)

/-- Concrete instance of `tinyGapDetector_correct_of_vals` on a tape that is
    NOT an encoding but has cells in `{1,2}`: the theorem still applies. -/
example : bfRunOnInput tinyGapDetector [2, 1, 1, 1] 100 = some [1] :=
  tinyGapDetector_correct_of_vals [2, 1, 1, 1] (by decide)

/-- Non-vacuity of `bfRun_addTail`: the run of the short program on
    `[2, 1, 2]` halts with the unread byte `2` left over, so both hypotheses
    hold, and the theorem gives the run on `[2, 1, 2, 7, 7]`. -/
example : ∃ s', bfRun tinyGapDetector (BFState.initial [2, 1, 2]) 19 = some s' ∧
    s'.inputBuf = [2] ∧
    bfRun tinyGapDetector (BFState.initial [2, 1, 2, 7, 7]) 19 = some (addTail s' [7, 7]) := by
  have hk : (bfRun tinyGapDetector (BFState.initial [2, 1, 2]) 19).map (·.inputBuf)
      = some [2] := by decide +kernel
  match h : bfRun tinyGapDetector (BFState.initial [2, 1, 2]) 19 with
  | none => rw [h] at hk; exact absurd hk (by decide)
  | some s' =>
    rw [h] at hk
    have hb : s'.inputBuf = [2] := Option.some.inj hk
    exact ⟨s', rfl, hb,
      bfRun_addTail [7, 7] 19 _ _ _ h (by rw [hb]; exact List.cons_ne_nil _ _)⟩

/-- The leftover-input hypothesis of `bfRun_addTail` cannot be dropped. The
    program `,.` on the empty tape halts with an empty input buffer and
    output `[0]`; with `[5]` appended to the input the output is `[5]`. Since
    `addTail` does not touch the output buffer, the conclusion of
    `bfRun_addTail` fails for this run. -/
example :
    (bfRun [.input, .output] (BFState.initial []) 10).map
        (fun s => (s.outputBuf, s.inputBuf)) = some ([0], []) ∧
    (bfRun [.input, .output] (addTail (BFState.initial []) [5]) 10).map
        (fun s => s.outputBuf) = some [5] := by
  decide +kernel

/-- The two-byte predicate accepts the off-image tape `[2, 1]`; the in-tree
    detector prints 0 on it (`tinyGapDetector_differs_off_image`). A
    definitional check, evaluated by `decide`. -/
example : gapFromPrefix2 [2, 1] = true := by decide

/-- A third size convention, the top-level node count the tree uses for
    `gapDetectorLength`: 4 for the short program and 29 for the in-tree one.
    Recorded so the prose above is checked; no convention is preferred here.
    Definitional: the lengths are read back by `decide`. -/
example : tinyGapDetector.length = 4 ∧ gapDetectorUnaryAST.length = 29 := by decide

/-- The in-tree gap predicate never uses the size of the gap: its existential
    over the width is witnessed by width 2 whenever it holds. A remark on the
    in-tree definition `FiniteSpectrumHasGap`, which is left untouched. -/
example (spec : FiniteSpectrum) :
    (∃ Δ : Nat, FiniteSpectrumHasGap spec Δ) ↔ FiniteSpectrumHasGap spec 2 := by
  constructor
  · rintro ⟨Δ, h0, hΔ, hall, e, he, hle⟩
    exact ⟨h0, Nat.le_refl 2, fun x hx => (hall x hx).imp id (Nat.le_trans hΔ),
      e, he, Nat.le_trans hΔ hle⟩
  · exact fun h => ⟨2, h⟩

end PhysProof.ItFromBit.ShortGapDetector

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards
namespace PhysProof.ItFromBit.ShortGapDetector
assert_no_sorry bfExecOne_inputBuf_nil
assert_no_sorry bfRun_inputBuf_nil
assert_no_sorry bfExecOne_addTail
assert_no_sorry bfRun_addTail
assert_no_sorry gapDetectorDirect_iff
assert_no_sorry foldl_max_eq_or_mem
assert_no_sorry encodeUnary_length_cons
assert_no_sorry exists_ge_two_of_three_le_length
assert_no_sorry one_mem_of_length_two
assert_no_sorry hasGap_eq_gapFromPrefix2
assert_no_sorry two_one_not_encoding
assert_no_sorry tinyGapDetector_on_tapesUpToTwo
assert_no_sorry tinyGapDetector_on_tapesOfThree
assert_no_sorry tinyGapDetector_correct_of_vals_fuel
assert_no_sorry tinyGapDetector_correct_of_vals
assert_no_sorry tinyGapDetector_correct_on_encodings
assert_no_sorry it_from_bit_tiny
assert_no_sorry it_from_bit_tiny_fuel
assert_no_sorry tinyGapDetector_agrees_on_encodings
assert_no_sorry tinyGapDetector_differs_off_image
assert_no_sorry tinyGapDetector_differs_off_image_fuel
assert_no_sorry tinyGapDetector_wrong_off_alphabet
assert_no_sorry tinyGapDetector_both_verdicts
assert_no_sorry tinyGapDetector_fuel_eighteen_insufficient
assert_no_sorry it_from_bit_tiny_fuel_sharp
assert_no_sorry flatCount_tinyGapDetector
assert_no_sorry flatCount_gapDetectorUnaryAST
assert_no_sorry tinyGapDetector_rendered_length
assert_no_sorry gapDetectorUnaryAST_rendered_length
assert_pure_kernel bfExecOne_inputBuf_nil
assert_pure_kernel bfRun_inputBuf_nil
assert_pure_kernel bfExecOne_addTail
assert_pure_kernel bfRun_addTail
assert_pure_kernel gapDetectorDirect_iff
assert_pure_kernel foldl_max_eq_or_mem
assert_pure_kernel encodeUnary_length_cons
assert_pure_kernel exists_ge_two_of_three_le_length
assert_pure_kernel one_mem_of_length_two
assert_pure_kernel hasGap_eq_gapFromPrefix2
assert_pure_kernel two_one_not_encoding
assert_pure_kernel tinyGapDetector_on_tapesUpToTwo
assert_pure_kernel tinyGapDetector_on_tapesOfThree
assert_pure_kernel tinyGapDetector_correct_of_vals_fuel
assert_pure_kernel tinyGapDetector_correct_of_vals
assert_pure_kernel tinyGapDetector_correct_on_encodings
assert_pure_kernel it_from_bit_tiny
assert_pure_kernel it_from_bit_tiny_fuel
assert_pure_kernel tinyGapDetector_agrees_on_encodings
assert_pure_kernel tinyGapDetector_differs_off_image
assert_pure_kernel tinyGapDetector_differs_off_image_fuel
assert_pure_kernel tinyGapDetector_wrong_off_alphabet
assert_pure_kernel tinyGapDetector_both_verdicts
assert_pure_kernel tinyGapDetector_fuel_eighteen_insufficient
assert_pure_kernel it_from_bit_tiny_fuel_sharp
assert_pure_kernel flatCount_tinyGapDetector
assert_pure_kernel flatCount_gapDetectorUnaryAST
assert_pure_kernel tinyGapDetector_rendered_length
assert_pure_kernel gapDetectorUnaryAST_rendered_length
end PhysProof.ItFromBit.ShortGapDetector
-- ============================================================
