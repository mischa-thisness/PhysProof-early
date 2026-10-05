# c15 skeptic checkpoint (2026-10-04)

Subject: /home/mischa/projects/PhysProof/META/schmidhuber-scope-2026-10-04/probes/c15.lean (384 lines read in full).

## 1. Recompile (REPRODUCED)
- Command: `timeout 300 lake env lean -DmaxHeartbeats=500000 -DautoImplicit=false -DrelaxedAutoImplicit=false probes/c15.lean`; exit 0, 2.8 s wall, no `error` line, no `sorry` warning. Output saved probes/c15_skeptic_recompile.out. sha256 of the probe at read time: 6b9306ae...df010512.
- Axioms reproduced exactly as the prober reported: nothing beyond propext / Classical.choice / Quot.sound; the two `decide +kernel` families read [propext]; `shortGapDetector_fuel_200_insufficient` and `it_from_bit_short_both_verdicts` read "no axioms". No native_decide (so no Lean.ofReduceBool / trustCompiler).
- `#eval flatCount` prints 30 and 102 (eval, not kernel).

# Resumed skeptic pass (2026-10-05)

## 2. Recompile re-verified
- probes/c15.lean recompiled by me again: exit 0, ~2 s, no error line; grep for sorry / native_decide / ^axiom / admit: 0 hits. All 15 `#print axioms` lines within propext / Classical.choice / Quot.sound (two read "does not depend on any axioms"). 30 and 102 are `#eval flatCount`, not kernel theorems.

## 3. Vacuity / conditional form / circularity: none found
- `finiteSpectrumHasGap_closed_form`, `hasGap_eq_gapFromPrefix`, `shortGapDetector_correct`, `it_from_bit_short` take NO hypotheses beyond `spec : List Nat`. Nothing to be unsatisfiable. Both verdicts occur (probe's `it_from_bit_short_both_verdicts`; my kernel `example`: hasGap [0,2] = true, [0,1,2] = false, [] = false, [0] = false, [5,0,5] = true with encoding [2,1,1,1,1,2]).
- `shortGapDetector_correct_of_vals` hypothesis `∀ v ∈ enc, v = 1 ∨ v = 2` is satisfiable and necessary (probe control [3,1,1], kernel).
- No new structure whose fields are the conclusion. `gapFromPrefix` is a new def, but the theorem relates it to the in-tree `hasGap` / `encodeUnary` (GapDetector.lean:197, :217), so not true-by-construction.
- Degenerate inputs: empty spectrum -> empty tape -> false on both sides; duplicates / unsorted lists handled (encodeUnary uses `contains`).

## 4. DEFECT OF STRENGTH (kernel-checked): the "three-byte" law is a TWO-byte law, and 30 is not near minimal
File: probes/c15_skeptic_twobyte.lean (copy of the probe + additions), output probes/c15_skeptic_twobyte.out, exit 0, no sorry / native_decide.
- Reason: the last cell of `encodeUnary spec` is always 2 (the maximum is a member). A tape of length exactly 2 therefore has cell 1 = 2 (`one_mem_of_length_two`), so "cell 1 = 1" already forces length >= 3. The third-cell existence test in `gapFromPrefix`, and the third `,` of the 30-instruction program, are redundant on the image of the encoding.
- `hasGap_eq_gapFromPrefix2 (spec) : hasGap spec = gapFromPrefix2 (encodeUnary spec)` with `gapFromPrefix2 (a :: b :: _) = (a == 2 && b == 1)`: PROVED, axioms [propext, Classical.choice, Quot.sound].
- `tinyGapDetector` = `,[-[,[--[+>+<]]]]>.` (19 instructions by `#eval flatCount`: prints (19, 30, 102)). `tinyGapDetector_correct_of_vals` (all {1,2}-tapes, fuel 100): PROVED [propext, Quot.sound]. `it_from_bit_tiny (spec) : (∃ Δ, FiniteSpectrumHasGap spec Δ) ↔ bfRunOnInput tinyGapDetector (encodeUnary spec) 100 = some [1]`: PROVED, standard three axioms.
- The probe's `[-]` before each `,` is dead code: Interpreter.lean:153-155 `,` overwrites the cell (writes 0 at end of input).
- Consequence: nothing false in the probe, but the NAME/claim "three-byte predicate" and the headline number 30 are not the strongest statement; found in ~10 minutes by hand. 19 is NOT claimed minimal either (not searched). Any landing that quotes "30" as "the" short law would be superseded immediately.
- Off the image the two closed forms differ: gapFromPrefix [2,1] = false, gapFromPrefix2 [2,1] = true (kernel `decide`). Evaluated (not kernel): 102-detector on [2,1] -> some [0]; on [3,1,1] -> some [0]; on [2,1,3] -> some [1]. So the three detectors (102 / 30 / 19) are pairwise inequivalent as functions on byte tapes ([3,1,1]: 102 gives 0, 30 gives 1; [2,1]: 30 gives 0, 19 gives 1); they agree only on the image of encodeUnary. "Same law, shorter program" is true only relative to the encoding.

## 5. Where the content sits (degenerate reading)
- The work is done by `encodeUnary`, which computes `spec.contains i` for every level (GapDetector.lean:217-222). The verdict is `contains 0 && !contains 1` plus nonemptiness above; the encoder has already evaluated two of the three clauses and written them in cells 0 and 1. The short detector is short because the encoder is the detector. The total description (encoder + detector) is not shown shorter; no statement in the file is about program length at all (30/102/19 are evaluated counts, no theorem mentions them).
- `finiteSpectrumHasGap_closed_form` is the Prop form of in-tree `gapDetectorDirect_eq_hasGap` (GapCorrectness.lean:215, :230) composed with `hasGap_iff_finiteSpectrumHasGap` (ItFromBit.lean:234). Fidelity report's duplication finding re-verified by reading those lines. Note also the existential over Δ in `FiniteSpectrumHasGap` (ItFromBit.lean:154) collapses to Δ = 2: the "physical predicate" never uses the size of the gap.
- No minimality statement, no compressor, no history: relation to the Schmidhuber paper is by analogy only (agree with fidelity report).

## 6. Per-theorem grades
- finiteSpectrumHasGap_closed_form: thin (true, unconditional; restates in-tree Boolean closed form).
- hasGap_eq_gapFromPrefix: content, but not sharpest (two bytes suffice; repair = hasGap_eq_gapFromPrefix2, kernel-checked).
- bfRun_addTail (+ bfRun_inputBuf_nil, bfExecOne_addTail): content; generic over programs, hypothesis (halts with nonempty leftover input) is the right one; new to tree per fidelity grep (not re-grepped by me).
- shortGapDetector_correct_of_vals / shortGapDetector_correct: content (general in spec, constant fuel; finite decide + tail lemma); about one concrete program; superseded by the 19-instruction one.
- it_from_bit_short / it_from_bit_short_fuel: content as corollaries (one rewrite from the previous); genuine, unconditional, non-vacuous.
- shortGapDetector_iff_gapDetectorUnaryAST: thin (two iffs composed).
- controls (off_alphabet, fuel_200, both_verdicts): finite kernel checks, fine.

## 7. Verdict
NOT refuted: every statement in probes/c15.lean is true as it stands, kernel-checked, unconditional and non-vacuous. Weakness: not the strongest statement of its kind (2 bytes, 19 instructions, fuel 100 all kernel-checked by me); the brevity is an artefact of the encoding; no theorem is about length or minimality. Unchecked: minimality of 19; whether the fidelity report's "bfRun_addTail not in tree" grep is complete; counts 156 / 42.
DONE
