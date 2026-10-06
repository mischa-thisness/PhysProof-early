# refute-identify-I3 — findings (adversarial refuter of identify-lens F-I3)

## R-I3-1 (info, KERNEL-CHECKED) The finding's evidence reproduces exactly
`refI3_01_reproduce.lean` (byte copy of `identify/lensI_03_resolventAtI.lean`) rc=0, no sorry;
`#print axioms` = [propext, Classical.choice, Quot.sound] for all three:
lensI_resolventAtI_eq_offDiagOpB, lensI_gramResolvent_eq_offDiagOpB,
lensI_T_comp_gramResolvent_clm_eq_offDiagOpB. Imported only BorelGradeUnbounded (so
`resolventAtI` etc. ARE in its import closure via SpectralTheorem → PVMBridge: a §11c there is placeable).
Every lemma the probe cites exists in the tree: resolvent_eq_offDiagOpB_spectralBorelPVMUnbounded
(BorelGradeUnbounded.lean:1893, requires [Nontrivial H]), offDiagOpB_bound_irrel,
offDiagOpB_adjoint_comp_self, offDiagOpB_const_smul, offDiagOpB_sub, resolventSymbol_*.
Symbols check: (t−i)⁻¹ ✓, ‖(t−i)⁻¹‖² = |t−i|⁻² ✓, (t−i)⁻¹ − i·|t−i|⁻² ✓.

## R-I3-2 (info, REASONED) Cited locations and prose are accurate; nothing already in the tree
- Header sentence is BorelGradeUnbounded.lean:161-164 (finding cites :160 — off by one line; same paragraph).
- Definitions: PVMBridge.lean:671 resolventAtI, :739 gramResolvent, :869 gramSqrt (= CFC.sqrt gramResolvent),
  :1061 T_comp_gramResolvent_clm; diagResolvent is DiagonalOperatorSpectrum.lean:596.
- grep: no theorem anywhere in PhysProof/ relates resolventAtI/gramResolvent/gramSqrt/T_comp_gramResolvent_clm
  to offDiagOpB (only SpectralGeneralCaseAudit pins + BoundedTransformLift uses of gramSqrt). The
  header's "not yet identified … left to a later commit" is TRUE prose, not stale.
- Root pins PhysProof.lean:918-919 (B19 resolvent_eq_offDiagOpB_of_representsBW, B20
  boundedTransformClm_eq_offDiagOpB) present as the finding says.
- Not a "born identified" policy breach: the family are pre-s913 spellings (PVMBridge era), named in the header.

## R-I3-3 (low, KERNEL-CHECKED) The suggested fix's gramSqrt clause names the wrong route; gramSqrt is ALSO ~30 lines
Fix text: "gramSqrt needs §11's real-symbol CFC bridge at sqrt ∘ |t−i|⁻²". §11
(`cfcApply_eq_offDiagOpB_spectralBorelPVM`) identifies `g(B)` with the Borel calculus of the RMK PVM
of the BOUNDED operator B itself, never with E_T; a symbol "on E_T" is not something §11 takes. Applied
literally to gramSqrt = CFC.sqrt(gramResolvent) it yields ∫ √ dE_{gramResolvent}, and the tree has no
tie between E_{gramResolvent} and E_T. The route that exists is B20's: `gramSqrt_eq_cfcApply`
(PVMBridge.lean:2321: gramSqrt = cfcApply √(1−s²) of boundedTransform), §11 at √(1−s²) on E_B, then
the lift pushforward diagonal identity (`integral_scalarPVMMeasureB_lift` + `inv_fwd_compose_eq_id`
off the null junk set `scalarPVMMeasureB_junk_eq_zero`), verbatim the `unitClip` argument of
`boundedTransformClm_eq_offDiagOpB` (BorelGradeUnbounded.lean:1935-1970).
Probe `refI3_02_gramSqrt.lean` rc=0 (attempt 2; attempt 1 failed only on an implicit `g` in the lift
rewrite), no sorry: `refI3_gramSqrt_eq_offDiagOpB [Nontrivial H] : gramSqrt T hsa = offDiagOpB
(spectralBorelPVMUnbounded T hsa) (fun t => √(1 − ψ(t)²)) _ _` with ψ = invBoundedTransformFun,
i.e. (1+t²)^{-1/2}; #print axioms = [propext, Classical.choice, Quot.sound].
So the finding's "gramSqrt … feasible but outside a few lines" is over-cautious and its route is
mis-described; the whole family (4 of the 4 PVMBridge names in the header) is a ~90-line §11c.

## R-I3-4 (low, REASONED) Minor imprecisions in the finding text
- "~40 lines": the probe is 87 lines, ~60 lines of declarations (3 theorems + 6 symbol helpers).
- The three identifications carry `[Nontrivial H]` (inherited from B19 at spectralBorelPVMUnbounded);
  the claim text omits the hypothesis.
- The T_comp symbol (t−i)⁻¹ − i|t−i|⁻² simplifies to t/(1+t²) (= T(1+T²)⁻¹); a landed §11c would
  likely want that spelling (REASONED, not probed).
- diagResolvent (also named in the header) is untouched by the finding and by this refutation.

## Verdict
NOT refuted. Claim true and reproduced; header prose accurate; suggested fix correct for the three
theorems, wrong-route/over-cautious for gramSqrt (now also kernel-checked). Severity: the rubric
class "missing identification" is medium, but the gap is declared in the landed header, nothing
landed is false or stale, and the fix is a cheap follow-up → corrected severity LOW.
Probe files: refI3_01_reproduce.lean rc=0 · refI3_02_gramSqrt.lean rc=0. No tracked file touched.
