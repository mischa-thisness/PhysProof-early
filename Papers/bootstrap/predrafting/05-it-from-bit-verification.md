# §5 verification: `it_from_bit`

Verifies the Lean source-of-truth for Bootstrap paper §5 (the
"centre of mass"). Pinned to `PhysProof/Foundations/ItFromBit/ItFromBit.lean`
at the working-tree HEAD that produced this report.

## Line range of `it_from_bit`

- **Declaration**: `theorem it_from_bit` opens at
  `PhysProof/Foundations/ItFromBit/ItFromBit.lean:328` and closes at
  line **344**, inclusive.
- That is the proof body the CHAPTER-PLAN.md §5 spec asks to reproduce
  ("`ItFromBit.lean:328-344` (17 lines of Lean)" — line 298). Confirmed.
- Adjacent context: docstring `/-- **It from Bit: The Meta-Theorem** ... -/`
  begins at line 297. The companion `#print axioms it_from_bit` is at
  line 348.

Statement signature (verbatim, lines 328–332):

```lean
theorem it_from_bit (spec : FiniteSpectrum) (fuel : Nat)
    (hfuel : (encodeUnary spec).length * 25 + 1200 ≤ fuel) :
    (∃ Δ : Nat, FiniteSpectrumHasGap spec Δ) ↔
    bfRunOnInput gapDetectorUnaryAST (encodeUnary spec) fuel =
      some [1] := by
```

Proof body (lines 333–344): three tactic steps —
`rw [← hasGap_iff_finiteSpectrumHasGap]`,
`rw [gapDetectorUnary_correct spec fuel hfuel]`,
`cases h : hasGap spec with | false => simp | true => simp`.

## Sorry-free verdict

- `grep -n "sorry"` against `ItFromBit.lean` returns 0 hits *inside* the
  `it_from_bit` proof body (lines 328–344). Every "sorry" hit in the
  file is in dashboard YAML, the file-level docstring, or the trailing
  `-- assert_no_sorry it_from_bit` regression guard (line 355).
- `.sorry-db` entry `theorem it_from_bit` (line 12473) reports
  `status: "done"`, `sorry_count: 0`, `proof_kind: "genuine"`.
- The proof composes two sorry-free lemmas defined in the same module
  (`hasGap_iff_finiteSpectrumHasGap`, lines 239–288) and the BF correctness
  module (`gapDetectorUnary_correct` in
  `PhysProof/Foundations/ItFromBit/GapCorrectness.lean:325`).
- Transitive caveat: `gapDetectorUnary_correct` itself still carries a
  bitmap `native_decide` sorry chain — the `assert_no_sorry` for that
  lemma is commented at `GapCorrectness.lean:657` ("skip: transitive
  sorry"). Therefore `#print axioms it_from_bit` will print `sorryAx`
  from that transitive path. §5 must surface this honestly.

## Dependencies

Direct (named in the proof body):

1. `PhysProof.hasGap_iff_finiteSpectrumHasGap`
   (`ItFromBit.lean:239`, sorry-free, proved in the same file).
2. `PhysProof.gapDetectorUnary_correct`
   (`GapCorrectness.lean:325`, transitive sorry via bitmap
   `native_decide` cases).

Indirect (referenced in the signature/types):

- `FiniteSpectrum`, `FiniteSpectrumHasGap`, `hasGap`, `encodeUnary`,
  `bfRunOnInput`, `gapDetectorUnaryAST` (all from the ItFromBit module).

Axioms (from `#print axioms it_from_bit`, line 348): Lean standard
(`propext`, `Quot.sound`, `Classical.choice`) plus `sorryAx`
(transitively from `gapDetectorUnary_correct`'s `native_decide`
verification gap). No physics axioms enter.

## Single open sorry — discrepancy note

CHAPTER-PLAN.md §6.4 (line 376) and §8 metadata describe
`kernel_simulable_by_bf` as "the *only* open sorry in the Bootstrap pillar."
Reality at HEAD: `kernel_simulable_by_bf`
(`PhysProof/Targets/DigitalPhysicsBootstrap.lean:386`) is **closed** —
`assert_no_sorry kernel_simulable_by_bf` runs at line 888;
`.sorry-db` reports `status: "done"`, `sorry_count: 0`. The closure
uses a constant-program witness (single-`output` or `increment;output`),
and the file documents explicitly (lines 362–372) that the *strong*
"BF program depends on `computation`" version remains future work.

Net effect: there is no open `sorry` token attributable to the Bootstrap
pillar at HEAD. The actual open frontier is the transitive
`native_decide` chain inside `gapDetectorUnary_correct`. §5 should
reframe accordingly.

## Lean4Lean retirement plan (for the *strong* version)

Documented in `DigitalPhysicsBootstrap.lean:374-385` as the four/five-step
sketch: (1) Gödel-encode VExpr/VEnv (`Metatheory.godelEncode`),
(2) encode Lean4Lean's `typeCheck` as a register machine
(`Metatheory.typeCheck_rm_simulable`), (3) compile RM → BF
(`compile`, TuringComplete.lean), (4) compose
(`Metatheory.verified_typeCheck_bf_simulable`, Soundness.lean), (5) rely
on `typeCheck_sound` for kernel-faithful accept/reject. Reference:
Carneiro, *Lean4Lean*, arXiv:2403.14064. The named anchors resolve to
live modules: `PhysProof/Foundations/Metatheory/{VExpr.lean, Soundness.lean}`
(Soundness has 5 declared `axiom`s including `IsDefEq.*` —
`Soundness.lean:154, 178, 203, 220, 254` — that the plan would replace
with the Lean4Lean v4.30 adapter, per the in-file note at line 175).

## Conclusion

`it_from_bit` exists at `ItFromBit.lean:328–344`, is direct-sorry-free,
and composes two named lemmas. One transitive `sorryAx` enters via
`gapDetectorUnary_correct`'s bitmap chain — that, not
`kernel_simulable_by_bf`, is the live single-thread gap to disclose in
§5. The chapter-plan retirement-plan anchors (Lean4Lean, Carneiro
arXiv:2403.14064, the four-step Metatheory bridge) are present in the
codebase as the *strong-form* future path for `kernel_simulable_by_bf`,
not as the patch for `it_from_bit` itself.
