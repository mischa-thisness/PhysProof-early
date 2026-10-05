/- @dashboard
id: short_gap_detector
label: Short Gap Detector (the encoding does the work)
phase: 10
difficulty: easy
blocks:
blockedBy: bf_it_from_bit, bf_gap_correctness, fuel_bounded_agree_bf
witness_level: intended
domain: information_theory
desc: Schmidhuber's "find a program that compresses the observed data better than the best previously known program" (2009, Section 1), applied by hand to the project's own It-from-Bit gap detector. Four parts. (1) TAIL INDEPENDENCE — bfRun_addTail: for ANY Brainfuck program, a fuel-bounded run that halts with unread input left over is unchanged by appending more input (helpers bfExecOne_inputBuf_nil, bfRun_inputBuf_nil, bfExecOne_addTail). This is the reusable lemma. (2) THE VERDICT IS TWO BYTES — hasGap_eq_gapFromPrefix2: under the in-tree unary tape encoding encodeUnary, the gap verdict of every finite spectrum is the predicate "cell 0 is 2 and cell 1 is 1" of the first two tape bytes; derived from the in-tree closed form gapDetectorDirect_eq_hasGap (restated in Prop as gapDetectorDirect_iff, thin). (3) A 19-INSTRUCTION PROGRAM — tinyGapDetector = ,[-[,[--[+>+<]]]]>. is correct on every {1,2}-valued tape at constant fuel 100 (tinyGapDetector_correct_of_vals), hence on every encodeUnary image (tinyGapDetector_correct), giving it_from_bit_tiny and it_from_bit_tiny_fuel: a spectrum has a gap iff the 19-instruction program prints 1. (4) CONTROLS AND COUNTS — the short program and the in-tree detector print the same output on every encodeUnary image (tinyGapDetector_agrees_on_encodings) and DIFFERENT outputs on the byte tape [2,1], which is no encoding (two_one_not_encoding, tinyGapDetector_differs_off_image, tinyGapDetector_differs_off_image_fuel); flatCount_tinyGapDetector = 19 and flatCount_gapDetectorUnaryAST = 102 are kernel-checked. The brevity comes from the encoding: encodeUnary has already evaluated the membership tests, so the detector only reads two answers. No lower bound, no minimality, no statement about description length.
relevance: The It-from-Bit capstone it_from_bit identifies a physical predicate (a finite spectrum has a gap) with the output bit of a concrete Brainfuck program. This module shows how much of that identification is carried by the tape encoding: on encodeUnary images the verdict is a function of two bytes, and a program less than a fifth as long (by flat instruction count, 19 against 102) decides it at constant fuel. The off-image control shows the two programs are different functions on byte tapes that coincide on the image of the encoding, so "same law, shorter program" holds only relative to the encoding. The tail-independence lemma is independent of the gap detector and reusable for any Brainfuck correctness proof that reads a bounded prefix.
diffRationale: Easy. bfRun_addTail is an induction on fuel over the in-tree interpreter (bfExecOne, bfRun). The two-byte form combines gapDetectorDirect_eq_hasGap, encodeUnary_getElem and spec_elem_lt_encodeLen with one observation: the last cell of an encoding is always 2, so "cell 1 is 1" already forces a third cell. Program correctness is 7 + 8 finite kernel evaluations (decide +kernel only, no compiled evaluation) lifted to all tapes by tail independence. Zero sorrys, zero axioms, every theorem assert_pure_kernel-guarded.
ref: Schmidhuber, "Simple Algorithmic Theory of Subjective Beauty, Novelty, Surprise, Interestingness, Attention, Curiosity, Creativity, Art, Science, Music, Jokes", Journal of the Society of Instrument and Control Engineers 48(1):21-32 (2009), Section 1; in-tree gapDetectorDirect_eq_hasGap and gapDetectorUnary_correct (Foundations/ItFromBit/GapCorrectness.lean), it_from_bit (Foundations/ItFromBit/ItFromBit.lean)
url: https://doi.org/10.11499/sicejl.48.21
links:
  - Schmidhuber 2009, Simple Algorithmic Theory of Subjective Beauty ... (J. SICE 48(1):21-32) | https://doi.org/10.11499/sicejl.48.21 | paper
  - Schmidhuber, Driven by Compression Progress (long version, arXiv:0812.4360) | https://arxiv.org/abs/0812.4360 | paper
-/

/- NARRATIVE
Section 1 of Schmidhuber's 2009 paper says: "Unfortunately there is no general
way of finding the shortest program computing any given data. Therefore
physicists have traditionally proceeded incrementally, [...] essentially trying
to find a program that compresses the observed data better than the best
previously known program." This module does that once, by hand, to the
project's own toy law: the Brainfuck gap detector behind `it_from_bit`. It is a
self-applied illustration of the activity the paper describes. It compiles no
claim of the paper and corrects none.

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

A 19-INSTRUCTION PROGRAM (`tinyGapDetector`, `tinyGapDetector_correct_of_vals`,
`tinyGapDetector_correct`, `it_from_bit_tiny`, `it_from_bit_tiny_fuel`). The
program `,[-[,[--[+>+<]]]]>.` reads two cells and prints the two-byte
predicate on every tape with cells in {1,2}, at constant fuel 100. So a finite
spectrum has a gap iff this program prints 1 on its encoding, at every fuel at
or above 100; the in-tree `it_from_bit` needs fuel growing with the tape.

CONTROLS AND COUNTS. `tinyGapDetector_agrees_on_encodings`: on every
`encodeUnary` image the short program and the in-tree `gapDetectorUnaryAST`
print the same output. `tinyGapDetector_differs_off_image` and
`tinyGapDetector_differs_off_image_fuel`: on the byte tape [2,1], which is not
the encoding of any spectrum (`two_one_not_encoding`), the short program
prints 1 and the in-tree one prints 0, at every sufficient fuel. The two
programs are different functions on byte tapes that coincide on the image of
the encoding. `tinyGapDetector_both_verdicts` is the non-vacuity check and
`tinyGapDetector_fuel_eighteen_insufficient` a fuel control.
`flatCount_tinyGapDetector` and `flatCount_gapDetectorUnaryAST` kernel-check
the flat instruction counts 19 and 102, and `tinyGapDetector_rendered_length`
that the rendered program text has 19 characters.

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
`c15_skeptic_twobyte.lean`). They are elementary: reading a positional
encoding and shortening a Brainfuck program by hand; no source in print was
found by a limited search and none is needed. The It-from-Bit framing is
Wheeler's 1990 essay (not consulted at source).

WHAT IS NOT CLAIMED. (1) Nothing here is a theorem about description length or
minimality. No lower bound is proved; 19 is an upper bound found by hand and
is not claimed minimal (no search was made); fuel 100 is sufficient and not
claimed minimal. The link to the paper's "shortest program" is by analogy
only: this is "a shorter program", and the paper's compression progress is
bits saved by an adaptive compressor on an observation history, which no
statement here models. (2) This module changes no public text. The project's
identity lines quote a 102-character detector; that 102 is a character count
of the rendered in-tree program, while 19 is a flat instruction count
(`flatCount`, defined here), so the two numbers are in different units and are
not directly comparable as quoted. For a same-unit reading this file
kernel-checks both programs under both measures; the tree also uses other
measures of the same program elsewhere, and this module does not adjudicate
between them. (3) No claim is made about physics: the gap predicate is the
toy finite-spectrum one of `ItFromBit.lean`.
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
breaks: the story suggests the short inspector is the best possible and that the whole procedure got cheaper; neither is proved. 19 instructions is a hand-found upper bound with no lower bound behind it, the encoder's cost is not counted at all, and "shorter instructions" here is a count of Brainfuck instructions, not a description length in the paper's sense.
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
  "Section 1: 'Unfortunately there is no general way of finding the shortest program computing any given data. Therefore physicists have traditionally proceeded incrementally, [...] essentially trying to find a program that compresses the observed data better than the best previously known program.' This module is an instance of that activity on the project's own toy law, by analogy only; the paper asserts nothing about Brainfuck, finite spectra or gap predicates."

PAPER: Schmidhuber, "Driven by Compression Progress", in Anticipatory Behavior in Adaptive Learning Systems, LNCS (LNAI) vol. 5499, pp. 48-76, Springer (2009)
  url: https://arxiv.org/abs/0812.4360
  doi: 10.1007/978-3-642-02565-5_4
  "The long version; its arXiv journal-ref names the SICE paper as the 'Short version'. Listed for orientation only: no statement of this module is taken from it."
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
Brainfuck program `,[-[,[--[+>+<]]]]>.` decides it at constant fuel 100; the
encoding does the work.
## Main definitions  `addTail`, `gapFromPrefix2`, `tinyGapDetector`, `instrCount`, `flatCount`
## Main results      `bfRun_addTail` — a run halting with unread input ignores appended input;
`hasGap_eq_gapFromPrefix2` — the verdict is a two-byte predicate of the encoding;
`tinyGapDetector_correct_of_vals`, `tinyGapDetector_correct` — the short program is correct;
`it_from_bit_tiny`, `it_from_bit_tiny_fuel` — gap iff the short program prints 1;
`tinyGapDetector_agrees_on_encodings`, `tinyGapDetector_differs_off_image` — same on images, different off them;
`flatCount_tinyGapDetector`, `flatCount_gapDetectorUnaryAST` — 19 and 102, kernel-checked.
## Why this matters  It measures how much of `it_from_bit` is carried by the
tape encoding, and supplies a generic input-tail lemma for the interpreter.
## Where it breaks   No lower bound and no minimality: 19 is a hand-found upper
bound. Nothing is a statement about description length. The short and long
programs agree only on `encodeUnary` images. The encoder's cost is not counted.
Provenance: 2026-10-05, scoping pass on Schmidhuber (2009); sources
`c15.lean` and `c15_skeptic_twobyte.lean` of that pass. -/

namespace PhysProof.ItFromBit.ShortGapDetector

open PhysProof

/-! ## Part 1 — input-tail independence for `bfRun` (any program) -/

/-- Append `t` to the unread input of a machine state. A definition, used only
    to state `bfRun_addTail`. -/
def addTail (s : BFState) (t : List UInt8) : BFState :=
  { s with inputBuf := s.inputBuf ++ t }

/-- One interpreter step keeps an empty input buffer empty. Bookkeeping: a case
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

/-- A fuel-bounded run that starts with an empty input buffer ends with an
    empty input buffer. Bookkeeping: induction on fuel over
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

/-- One interpreter step commutes with appending input, provided the buffer is
    nonempty before the step. Bookkeeping: a case split on the instruction; the
    hypothesis is needed only for `,`, which on an empty buffer would read the
    first appended byte instead of writing 0. -/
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

    The hypothesis `s'.inputBuf ≠ []` is the right one and cannot simply be
    dropped: a run that exhausts its input may execute `,` on the empty buffer
    (writing 0), and appending input would change that read. Generic over
    programs; it does not mention the gap detector. Elementary; the tracked
    tree has input-buffer lemmas for input-free programs and for appending
    PROGRAM text, but not this statement. -/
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
  simp [gapDetectorDirect, and_assoc]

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
    largest level plus one. Unfolds the in-tree `encodeUnary`; re-derived here
    because the in-tree length lemma is private to `GapCorrectness.lean`. -/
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
    has no stated meaning. Elementary; not found in print by a limited search. -/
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
      have := hlt e he; simp at this; omega
    · intro h; exact absurd h (by simp)
  | [a, b], _, hget, _, h2 =>
    have h1 : 1 ∈ spec := h2 rfl
    have hb : b = if spec.contains 1 then (2 : UInt8) else 1 := hget 1 (by simp)
    rw [if_pos (by simpa using h1)] at hb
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
      · rw [ha, if_pos (by simpa using h0)]
      · rw [hb, if_neg (by simpa using h1)]
    · rintro ⟨h2', h1⟩
      refine ⟨?_, ?_, h3'⟩
      · by_contra hc
        rw [ha, if_neg (by simpa using hc)] at h2'
        exact absurd h2' (by decide)
      · intro hc
        rw [hb, if_pos (by simpa using hc)] at h1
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
  rw [if_pos (by simpa using h1)] at hb
  exact absurd hb (by decide)

/-! ## Part 3 — the 19-instruction program -/

/-- The short program `,[-[,[--[+>+<]]]]>.` as an interpreter AST: read cell
    0; if it is neither 0 nor 1, read cell 1; if that is neither 0 nor 2, set
    the output cell to (a multiple of) 1; print the output cell. Two reads.
    Found by hand; a definition, with no claim that it is the shortest. -/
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
    short tapes the program halts within fuel 100 and prints the two-byte
    predicate. -/
theorem tinyGapDetector_on_tapesUpToTwo : tapesUpToTwo.all (fun enc =>
    bfRunOnInput tinyGapDetector enc 100 == some [if gapFromPrefix2 enc then 1 else 0]) = true := by
  decide +kernel

/-- Bookkeeping (finite kernel evaluation, `decide +kernel`): on each of the 8
    three-cell tapes the program halts within fuel 100, prints the two-byte
    predicate, AND leaves unread input (it reads at most two cells). The
    leftover-input clause is what lets `bfRun_addTail` extend the table to
    every longer tape. -/
theorem tinyGapDetector_on_tapesOfThree : tapesOfThree.all (fun enc =>
    (bfRun tinyGapDetector (BFState.initial enc) 100).map (fun s => (s.outputBuf, s.inputBuf.isEmpty))
      == some ([if gapFromPrefix2 enc then 1 else 0], false)) = true := by
  decide +kernel

/-- **Correctness of the short program on `{1,2}`-valued tapes.** On every
    byte tape whose cells are all 1 or 2, of any length, the 19-instruction
    program halts within fuel 100 and prints the two-byte predicate.

    Proof: 7 + 8 finite kernel evaluations, extended to all longer tapes by
    `bfRun_addTail`. The hypothesis on the cell values is used: the program
    tests "cell 0 is neither 0 nor 1" and "cell 1 is neither 0 nor 2", which
    agrees with "cell 0 is 2, cell 1 is 1" only on this alphabet. A statement
    about one concrete program; fuel 100 is sufficient, not claimed minimal. -/
theorem tinyGapDetector_correct_of_vals (enc : List UInt8) (hv : ∀ v ∈ enc, v = 1 ∨ v = 2) :
    bfRunOnInput tinyGapDetector enc 100 = some [if gapFromPrefix2 enc then 1 else 0] := by
  have short : ∀ e ∈ tapesUpToTwo,
      bfRunOnInput tinyGapDetector e 100 = some [if gapFromPrefix2 e then 1 else 0] := by
    intro e he
    simpa using List.all_eq_true.mp tinyGapDetector_on_tapesUpToTwo e he
  have long : ∀ (a b c : UInt8) (t : List UInt8), [a, b, c] ∈ tapesOfThree →
      bfRunOnInput tinyGapDetector (a :: b :: c :: t) 100
        = some [if gapFromPrefix2 (a :: b :: c :: t) then 1 else 0] := by
    intro a b c t h
    have h4 := List.all_eq_true.mp tinyGapDetector_on_tapesOfThree _ h
    have hg : gapFromPrefix2 (a :: b :: c :: t) = gapFromPrefix2 [a, b, c] := rfl
    rw [hg]
    match hrun : bfRun tinyGapDetector (BFState.initial [a, b, c]) 100 with
    | none => rw [hrun] at h4; simp at h4
    | some s' =>
      rw [hrun] at h4
      simp only [Option.map_some, beq_iff_eq, Option.some.injEq, Prod.mk.injEq] at h4
      have hne : s'.inputBuf ≠ [] := by
        intro h0; rw [h0] at h4; simp at h4
      have := bfRun_addTail t 100 _ _ _ hrun hne
      have hinit : addTail (BFState.initial [a, b, c]) t = BFState.initial (a :: b :: c :: t) := rfl
      rw [hinit] at this
      unfold bfRunOnInput
      rw [this]
      show some ((addTail s' t).outputBuf) = _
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

/-- **Correctness on encoded spectra.** On the unary encoding of every finite
    spectrum the 19-instruction program, at constant fuel 100, prints the gap
    verdict. A corollary of `tinyGapDetector_correct_of_vals`,
    `hasGap_eq_gapFromPrefix2` and the in-tree `encodeUnary_mem_val`. The
    encoding does the work: the program reads two answers the encoder wrote. -/
theorem tinyGapDetector_correct (spec : FiniteSpectrum) :
    bfRunOnInput tinyGapDetector (encodeUnary spec) 100 = some [if hasGap spec then 1 else 0] := by
  rw [hasGap_eq_gapFromPrefix2]
  exact tinyGapDetector_correct_of_vals _ (encodeUnary_mem_val spec)

/-- **It from bit, with the 19-instruction program.** A finite spectrum has a
    gap iff the short program prints 1 on its unary encoding, at fuel 100.

    Same left-hand side and same shape as the in-tree `it_from_bit`, with the
    102-character detector replaced by `tinyGapDetector` and the
    tape-length-dependent fuel bound replaced by a constant. A corollary (one
    rewrite from `tinyGapDetector_correct`). The brevity comes from the
    encoding, which has already done the classification; this is not a
    statement about description length, and 19 is not claimed minimal. -/
theorem it_from_bit_tiny (spec : FiniteSpectrum) :
    (∃ Δ : Nat, FiniteSpectrumHasGap spec Δ) ↔
      bfRunOnInput tinyGapDetector (encodeUnary spec) 100 = some [1] := by
  rw [← hasGap_iff_finiteSpectrumHasGap, tinyGapDetector_correct]
  cases hasGap spec <;> simp

/-- The same equivalence at every fuel at or above 100. A corollary of
    `tinyGapDetector_correct` and the in-tree fuel monotonicity lemma
    `PhysProof.Interpretability.bfRunOnInput_of_eq_some_of_le`. -/
theorem it_from_bit_tiny_fuel (spec : FiniteSpectrum) (fuel : Nat) (hfuel : 100 ≤ fuel) :
    (∃ Δ : Nat, FiniteSpectrumHasGap spec Δ) ↔
      bfRunOnInput tinyGapDetector (encodeUnary spec) fuel = some [1] := by
  have hc := PhysProof.Interpretability.bfRunOnInput_of_eq_some_of_le
    (tinyGapDetector_correct spec) hfuel
  rw [← hasGap_iff_finiteSpectrumHasGap, hc]
  cases hasGap spec <;> simp

/-! ## Part 4 — controls: same on images, different off them; counts -/

/-- Thin (two correctness theorems composed): on the unary encoding of every
    finite spectrum the short program at fuel 100 and the in-tree
    `gapDetectorUnaryAST` at any fuel meeting its in-tree bound print the same
    output. Agreement is on `encodeUnary` images only; see
    `tinyGapDetector_differs_off_image`. -/
theorem tinyGapDetector_agrees_on_encodings (spec : FiniteSpectrum) (fuel : Nat)
    (hfuel : (encodeUnary spec).length * 25 + 1200 ≤ fuel) :
    bfRunOnInput tinyGapDetector (encodeUnary spec) 100
      = bfRunOnInput gapDetectorUnaryAST (encodeUnary spec) fuel := by
  rw [tinyGapDetector_correct, gapDetectorUnary_correct spec fuel hfuel]

/-- **Off-image inequivalence control** (finite kernel evaluation). On the
    byte tape `[2, 1]`, which is not the encoding of any spectrum
    (`two_one_not_encoding`), the short program prints 1 and the in-tree
    detector prints 0. The two programs are different functions on byte tapes
    that coincide on `encodeUnary` images: "same law, shorter program" holds
    only relative to the encoding. -/
theorem tinyGapDetector_differs_off_image :
    bfRunOnInput tinyGapDetector [2, 1] 100 = some [1] ∧
    bfRunOnInput gapDetectorUnaryAST [2, 1] 1250 = some [0] := by
  decide +kernel

/-- The off-image disagreement at every common fuel at or above 1250: a
    corollary of `tinyGapDetector_differs_off_image` and fuel monotonicity, so
    the disagreement is not an artefact of the two fuel constants. -/
theorem tinyGapDetector_differs_off_image_fuel (fuel : Nat) (hfuel : 1250 ≤ fuel) :
    bfRunOnInput tinyGapDetector [2, 1] fuel ≠ bfRunOnInput gapDetectorUnaryAST [2, 1] fuel := by
  have h1 := PhysProof.Interpretability.bfRunOnInput_of_eq_some_of_le
    tinyGapDetector_differs_off_image.1 (show 100 ≤ fuel by omega)
  have h2 := PhysProof.Interpretability.bfRunOnInput_of_eq_some_of_le
    tinyGapDetector_differs_off_image.2 hfuel
  rw [h1, h2]
  decide

/-- Non-vacuity control (finite kernel evaluation): both verdicts occur. The
    spectrum `[0, 2]` has a gap and the program prints 1; `[0, 1, 2]` has none
    and it prints 0. -/
theorem tinyGapDetector_both_verdicts :
    bfRunOnInput tinyGapDetector (encodeUnary [0, 2]) 100 = some [1] ∧
    bfRunOnInput tinyGapDetector (encodeUnary [0, 1, 2]) 100 = some [0] := by
  decide +kernel

/-- Fuel control (finite kernel evaluation): fuel 18 is not enough on the
    encoding of `[0, 2]`, so the fuel hypothesis of `it_from_bit_tiny_fuel` is
    not idle. The least constant sufficient for ALL spectra is not determined
    here. -/
theorem tinyGapDetector_fuel_eighteen_insufficient :
    bfRunOnInput tinyGapDetector (encodeUnary [0, 2]) 18 = none := by
  decide +kernel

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
    under this convention; no lower bound is proved. -/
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

/-! ## Inline tests (CLAUDE.md principle 6) -/

#check (bfRun_addTail)
#check (hasGap_eq_gapFromPrefix2)
#check (tinyGapDetector_correct_of_vals)
#check (it_from_bit_tiny)
#check (tinyGapDetector_differs_off_image)

/-- Concrete instance: the rendered short program. -/
example : instrListToString tinyGapDetector = ",[-[,[--[+>+<]]]]>." := by decide

/-- Concrete instances of the two-byte law, including an unsorted spectrum
    with a repeated level: its encoding is `[2,1,1,1,1,2]` and the verdict is
    read off the first two cells. -/
example : encodeUnary [5, 0, 5] = [2, 1, 1, 1, 1, 2] := by decide
example : hasGap [5, 0, 5] = true := by decide
example : gapFromPrefix2 (encodeUnary [5, 0, 5]) = true := by
  rw [← hasGap_eq_gapFromPrefix2]; decide
example : hasGap [] = false ∧ hasGap [0] = false ∧ hasGap [0, 1, 2] = false := by decide

/-- Concrete instance of `it_from_bit_tiny`: the spectrum `[0, 3, 7]` has a
    gap, so the short program prints 1 on its encoding, at fuel 100 and at
    any larger fuel. -/
example : bfRunOnInput tinyGapDetector (encodeUnary [0, 3, 7]) 100 = some [1] :=
  (it_from_bit_tiny [0, 3, 7]).mp
    ((hasGap_iff_finiteSpectrumHasGap [0, 3, 7]).mp (by decide))
example : bfRunOnInput tinyGapDetector (encodeUnary [0, 3, 7]) 5000 = some [1] :=
  (it_from_bit_tiny_fuel [0, 3, 7] 5000 (by norm_num)).mp
    ((hasGap_iff_finiteSpectrumHasGap [0, 3, 7]).mp (by decide))

/-- Concrete instance of `tinyGapDetector_correct_of_vals` on a tape that is
    NOT an encoding but has cells in `{1,2}`: the theorem still applies. -/
example : bfRunOnInput tinyGapDetector [2, 1, 1, 1] 100 = some [1] :=
  tinyGapDetector_correct_of_vals [2, 1, 1, 1] (by decide)

/-- Concrete instance of `bfRun_addTail`: the run of the short program on
    `[2, 1, 2]` halts with unread input, so appending `[7, 7]` changes only
    the leftover buffer. -/
example (s' : BFState) (h : bfRun tinyGapDetector (BFState.initial [2, 1, 2]) 100 = some s')
    (hne : s'.inputBuf ≠ []) :
    bfRun tinyGapDetector (addTail (BFState.initial [2, 1, 2]) [7, 7]) 100
      = some (addTail s' [7, 7]) :=
  bfRun_addTail [7, 7] 100 _ _ _ h hne

/-- The two closed forms of the scoping pass differ off the image: a
    three-cell test rejects `[2, 1]`, the two-cell test accepts it. -/
example : gapFromPrefix2 [2, 1] = true := by decide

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
assert_no_sorry tinyGapDetector_correct_of_vals
assert_no_sorry tinyGapDetector_correct
assert_no_sorry it_from_bit_tiny
assert_no_sorry it_from_bit_tiny_fuel
assert_no_sorry tinyGapDetector_agrees_on_encodings
assert_no_sorry tinyGapDetector_differs_off_image
assert_no_sorry tinyGapDetector_differs_off_image_fuel
assert_no_sorry tinyGapDetector_both_verdicts
assert_no_sorry tinyGapDetector_fuel_eighteen_insufficient
assert_no_sorry flatCount_tinyGapDetector
assert_no_sorry flatCount_gapDetectorUnaryAST
assert_no_sorry tinyGapDetector_rendered_length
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
assert_pure_kernel tinyGapDetector_correct_of_vals
assert_pure_kernel tinyGapDetector_correct
assert_pure_kernel it_from_bit_tiny
assert_pure_kernel it_from_bit_tiny_fuel
assert_pure_kernel tinyGapDetector_agrees_on_encodings
assert_pure_kernel tinyGapDetector_differs_off_image
assert_pure_kernel tinyGapDetector_differs_off_image_fuel
assert_pure_kernel tinyGapDetector_both_verdicts
assert_pure_kernel tinyGapDetector_fuel_eighteen_insufficient
assert_pure_kernel flatCount_tinyGapDetector
assert_pure_kernel flatCount_gapDetectorUnaryAST
assert_pure_kernel tinyGapDetector_rendered_length
end PhysProof.ItFromBit.ShortGapDetector
-- ============================================================
