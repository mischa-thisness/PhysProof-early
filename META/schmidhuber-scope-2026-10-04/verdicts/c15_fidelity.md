# c15 fidelity / duplication / novelty skeptic (2026-10-04)

## Re-run
- probes/c15.lean re-compiled by me: exit 0, no error lines; axioms as the prober reported (nothing beyond propext, Classical.choice, Quot.sound; no native_decide).

## Fidelity: about-the-paper-not-in-it
- Paper sentences (sicejl_48_21.txt lines 38-50, left column): "If the history of the entire universe were computable, and there is no evidence against this possibility, then its simplest explanation would be the shortest program that computes it. Unfortunately there is no general way of finding the shortest program computing any given data. Therefore physicists have traditionally proceeded incrementally ... essentially trying to find a program that compresses the observed data better than the best previously known program."
- The paper asserts nothing about Brainfuck, finite spectra or gap predicates. c15 is an INSTANCE of the paper's activity (a shorter program for the same law) applied to PhysProof's own toy. It compiles no claim of the paper and corrects none.
- "Compression progress" in the paper's sense is bits saved encoding an observation history by an adaptive compressor (S2 principle 3). c15 shortens a decision program for a predicate; that is program-size reduction, a neighbour by analogy only. No reward, no history, no compressor in the statement.
- Minimality ("shortest program") is not proved, so even the S1 analogy is "a shorter program", not "the shortest".

## Duplicate in tree: PARTIAL
- The closed form is already in tree in Boolean form: PhysProof/Foundations/ItFromBit/GapCorrectness.lean:215 `gapDetectorDirect spec := spec.contains 0 && !(spec.contains 1) && spec.any (· ≥ 2)` and :230 `gapDetectorDirect_eq_hasGap`; docstring :227 states "min(positives) > 1 ↔ (1 ∉ spec ∧ ∃ e ∈ spec, e ≥ 2)". With ItFromBit.lean:234 `hasGap_iff_finiteSpectrumHasGap`, `finiteSpectrumHasGap_closed_form` is a Prop restatement of in-tree content. c15.lean and c15_probe.md never mention gapDetectorDirect (grep: 0 hits).
- Input-buffer lemmas exist but none is bfRun_addTail: GapCorrectnessStructureNative.lean:448-456 (`BFState.agreeModInput`, non-input instructions only); GapCorrectnessStructureScanChecks.lean:557 `bfRun_noInput_preserves_inputBuf` (input-free programs only); GapCorrectnessComputation.lean:267 `bfRun_append` (appends PROGRAM, not input). bfRun_addTail (any program, halting with nonempty buffer) is not in tree: new.
- Not found in tree: gapFromPrefix, shortGapDetector, any detector shorter than gapDetectorUnaryAST, any "first three bytes" statement. Searches (git grep -i over PhysProof/): addTail, "inputBuf ++", gapFromPrefix, shortGapDetector, tail.indep, closed_form, "theorem .*(prefix|append|suffix|tail)" in ItFromBit+Interpretability, "shorter (detector|program)", "minimal detector", "three (bytes|cells)", "first three", "1 ∉ spec".

## Mathlib overlap: none
- grep -rni brainfuck over .lake/packages/mathlib/Mathlib: 0 hits. BFState/bfRun are in-house types. Only generic List lemmas are used.

## Prior art: new-packaging (elementary)
- That "0 present, 1 absent, something >= 2" is a 3-cell test under a positional encoding is immediate from the encoding (GapDetector.lean:217: cell i = 2 if i in spec else 1; length = max+1). Code-golfing a BF program is folklore-level CS. No literature source needed or found in lit/*.md (grep for brainfuck/golf: 0 relevant hits). No web fetch made: nothing to look up.
- The in-tree specific facts (30-instruction program correct on all encoded spectra at constant fuel; generic append-input lemma) are new to this tree, not to mathematics.

## Honest-count bucket if merged as is: genuine
- No hypotheses on it_from_bit_short; not conditional-form; no axiom; non-vacuous (it_from_bit_short_both_verdicts); negative controls kernel-checked (off-alphabet, fuel 200).
- Register verdict: genuine kernel theorem about the toy model; as a "proof compiled from the Schmidhuber paper" it is self-application / illustration, not a compiled claim. Should not be counted as a paper-derived theorem.

## Numbers
- 102: VERIFIED as CHARACTER count. My probe probes/c15_fidelity_counts.lean: `example : gapDetectorUnaryStr.length = 102 := by decide` kernel-checks; #eval prints 102. Exact count, denominator = the string printed by instrListToString gapDetectorUnaryAST.
- 30: hand-counted by me, the string `,[-[[-],[--[[-],[[-]>+<]]]]]>.` has 30 characters; matches the prober's #eval flatCount = 30. Not a kernel theorem in c15.lean (a `decide` on the rendered string would make it one). Verified by count, uncompiled as a theorem.
- "72 shorter" = 102 - 30: arithmetic consistent.
- In-tree naming is inconsistent about the unit: CLAUDE.md:16 "102-character", README.md:41 "102-instruction", README.md:261 "K(hasGap) ≤ 95", KolmogorovComplexity.lean:238-240 `gapDetectorLength ≤ 95` with comment "29 top-level nodes" (my #eval of gapDetectorUnaryAST.length = 29). A landing must say which measure; under top-level node count the short program is 4 nodes vs 29, under characters 30 vs 102.
- 2000 (fuel): sufficiency is a kernel theorem (it_from_bit_short_fuel); minimality not claimed; 200 insufficient kernel-checked.
- 156 spectra / 42 gapped / 15 tapes / 16 tapes: from designer/prober reports; 15 = 2+4+8+1 (lengths 0-3 over {1,2}) and 16 = 2^4 are consistent; 156 and 42 not re-counted by me (unverified).
- No number from the paper appears in the statement.

## Skeptic notes
- The three-byte result is a property of encodeUnary, not of the physics predicate: the encoding already sorts levels by position, so the "law" is read off cells 0-2 and the third read only tests length >= 3. The 102-char detector scans the tape; the short one does not need to. An honest docstring should say the encoding does the work.
- The short program is NOT extensionally equal to the predicate off the {1,2} alphabet (kernel-checked control), so "same law, shorter program" holds only on the image of encodeUnary. Behaviour of the 102-char program off-alphabet: not checked.
- finiteSpectrumHasGap_closed_form should be derived from / cite gapDetectorDirect_eq_hasGap when landed, not presented as new.

DONE
