# refute-prose-F-P1-08 findings

## R-01 (info, REASONED) Evidence of F-P1-08 reproduces at the cited location
- HEAD a0d7bbc2f; BGU last touched by 460a785f1; working-tree diff on the file is empty.
- PhysProof/Analysis/UnboundedOperator/BorelGradeUnbounded.lean:151-152 reads
  "This module's PhysProof imports are `BorelGradeCalculus`, `SpectralUniqueness`,
  `SpectralTheorem`, `ClampedIntegral` and `DiagonalRepresents`".
- Import block :168-174 has SIX PhysProof imports: the five listed plus
  :173 `import PhysProof.Util.AssertPureKernel` (:174 is Mathlib.Util.AssertNoSorry, not PhysProof).
- Location file:line in the finding is correct; the claim is not mis-located and not already addressed.

## R-02 (info, REASONED) Earlier prose record vs relayed finding: line number
- META/s913-land-verify/prose/findings.md:89 cites BorelGradeUnbounded.lean:150; the sentence is at :151 (grep -n). The relayed F-P1-08 says :151, which is correct. Cosmetic drift in the earlier record only.
- The import at :173 is `PhysProof.Util.AssertPureKernel`; the pre-session tree (45a20ce86) already had the identical 7-line import block (:122-128 there) but NO "Placement" sentence, so the incomplete list was authored in 460a785f1 against an import block that already contained the guard.
- AssertPureKernel.lean imports only Lean.Elab.Command + Lean.Util.CollectAxioms (its :55-56), so adding it to the list keeps "none of whose closures reach StonesTheorem" true.
- `assert_pure_kernel` is used in BGU at :1881-1953 (73 pins), so the import is load-bearing, not dead.
- Repo-wide grep for "PhysProof imports": only one other prose use, BoundedMultiplication.lean:20/:38 "no PhysProof imports" (checked next for whether Util guards are conventionally excluded).

## R-03 (low, KERNEL-CHECKED via probe lensR08_01_bgu_imports.lean, rc=0, no "sorry" in output) F-P1-08 REPRODUCES; not refuted
- Olean header of BGU: 8 direct imports = Init + 6 PhysProof-prefixed (the five named at :151-152 PLUS PhysProof.Util.AssertPureKernel) + Mathlib.Util.AssertNoSorry.
- "AssertPureKernel is a direct PhysProof import: true"; closure contains StonesTheorem: false; HilleYosida: false (independent re-check of lensP_03).
- AssertPureKernel direct imports: #[Init, Lean.Elab.Command, Lean.Util.CollectAxioms] -> its closure cannot reach StonesTheorem; the sentence stays true if the guard is added to the list.
- axioms pin: PhysProof.eq_unbOperatorB_of_spectralMeasure depends on axioms: [propext, Classical.choice, Quot.sound].
- No repo convention excludes Util guards from a "PhysProof imports" list: the only other use (BoundedMultiplication.lean:20) is literally true (Mathlib-only imports, :74-77).
- Suggested fix is sound: "mathematical PhysProof imports" is accurate (AssertPureKernel is an elab command, not mathematics) and "add the guard module" also keeps the closure clause true. Neither cites a nonexistent declaration.
- Severity: low is right (a precise but harmless docstring omission; the load-bearing closure claim is true). Not high: the false part is a list count, not the closure claim.
