# refute-identify-DIAG-01 — findings

Target: DIAG-01 [high] (unidentified-spelling). Repo HEAD 45a20ce86; landing commit 000be0c94;
both cited files unchanged between the two (`git log 000be0c94..HEAD -- <files>` empty).

## R-01 Core factual claims of DIAG-01 reproduce (refuted = false)

1. `noncomputable def diagGapOperator` is at DiagonalMassGap.lean:183; it is
   `ofContinuousLinearMap (diagOnBasis b lam)`, carries `diagGapOperator_representsC_raw :
   PVMRepresentsC (diagGapOperator b lam M hM) (diagPVM b lam)` (L261), is packaged as
   `diagSpectralMeasure`, and is the `T` of `hasMassGap_exists` (L322-333).
2. Import closure: BorelGradeUnbounded imports DiagonalRepresents (L126) and SpectralUniqueness
   (L123); DiagonalRepresents.lean:129 and SpectralUniqueness.lean:72 import DiagonalMassGap.
3. `grep -rn diagGapOperator PhysProof/ PhysProof.lean` outside DiagonalMassGap.lean: only prose
   (DiagonalRepresents:20,192,194; SpectralGeneralCaseAudit:1454) and BandGap.lean:527,714,724
   (transport of representsC_raw). No theorem equates diagGapOperator with unbOperatorB,
   pvmUnbOperator or clampedIntegralUnbounded.
4. Header BorelGradeUnbounded.lean:17-18: "identified with every other spelling of ∫ λ dE in the
   tree" — universal claim, verbatim.
5. Probe re-run: lensR_01_diaggap_repro.lean rc=0, no sorry. `diagGapOperator_eq_unbOperatorB_A`
   (identify lens's proof verbatim) and `diagOnBasis_eq_offDiagOpB`: #print axioms =
   [propext, Classical.choice, Quot.sound]. KERNEL-CHECKED.

## R-02 Overstatement: the identification is an INSTANCE of a landed generic mechanism

Same probe, KERNEL-CHECKED:
- Route B `diagGapOperator_eq_unbOperatorB_B := BorelPVM.eq_unbOperatorB_of_representsBW _
  (diagGapOperator_isSelfAdjoint ..) _ (SpectralMeasure.representsBW_toBorelPVM _ _
  (diagSpectralMeasure ..))` — two landed theorems (§4 L506, §8 L1039), the exact shape §9
  uses for diagOpMax (L1109-1113).
- Route C `eq_unbOperatorB_of_spectralMeasure (T hsa) (E : SpectralMeasure T hsa) :
  T = unbOperatorB E.pvm.toBorelPVM idℂ _` — same composition; the landing has it only as an
  internal `have hT` inside representsBW_toBorelPVM (L1043-1045), never exported by name.
So what is missing is a NAMED instance (and a named generic corollary), not an identification
path. Nearer "medium: real but local inaccuracy" than "high", though the rubric's literal
text ("an unidentified spelling exists") supports the lens's call.

## R-03 Scope of the false sentence is exactly one line
Dashboard desc (L8), NARRATIVE (L31-34) and the 000be0c94 commit message all use the enumerated
three-item list. Only L17-18 says "every other spelling". Location is correct and minimal.

## R-04 Why it was missed (context)
META/s912-unbounded-scope/skeptic.md:20-21 enumerated the unbounded spellings as pvmUnbOperator,
clampedIntegralUnbounded, diagOpMax, unbdMulOp; L73 "No other B-grade ∫ λ dE spelling found".
diagGapOperator never appeared in the scouting. Whether a bounded concrete model "is a spelling"
is a judgement call, but the landing itself counts diagOpMax (also not an integral by
construction), so the lens's reading matches the landing's usage.

## R-05 Not verified here
The parenthetical "(... closure diagOp)" — first four checked by name in the landed file; the
`closure diagOp` claim NOT checked. Reasoned, not kernel-checked; outside DIAG-01's scope.

## Verdict
refuted = false. Core claim reproduces exactly; severity arguably medium rather than high.
Cheapest fix: narrow L17-18 to the enumerated list, or land eq_unbOperatorB_of_spectralMeasure
(Route C, 3 lines) plus the diagGapOperator instance as a general-ι positive control in §9.
