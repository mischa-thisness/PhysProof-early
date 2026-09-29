# refute-identify-I3-B20 — findings

## R-01 (info, KERNEL-CHECKED) — the I3-B20 probe REPRODUCES independently
Copied identify/lensX_04_B20_boundedTransform.lean verbatim to refute-identify-I3-B20/lensR_01_rerun_B20.lean
(only the run-line comment changed) and compiled with the mandated command. rc=0, 0 "sorry" hits in output, 1.56 s wall.
#print axioms: 'PhysProof.lensX_diag', 'PhysProof.lensX_boundedTransformClm_eq_offDiagOpB',
'PhysProof.lensX_boundedTransform_toClm_eq_offDiagOpB' all depend on [propext, Classical.choice, Quot.sound].
Statement (probe lines 62-66): boundedTransformClm T hsa = BorelPVM.offDiagOpB (spectralBorelPVMUnbounded T hsa)
(fun t => ((invBoundedTransformFun t : ℝ) : ℂ)) _ _ for T self-adjoint, [Nontrivial H]. Probe imports ONLY
PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded. The finding's headline claim stands.

## R-02 (info, REASONED) — oleans current; probe read the landed tree
.lake/build/lib/lean/PhysProof/Analysis/UnboundedOperator/BorelGradeUnbounded.olean mtime 10:32:20 > source mtime 10:32:07;
source last touched by 460a785f1. The 1.6 s compile is a genuine elaboration against 460a785f1 oleans, not a stale read.

## R-03 (info, REASONED) — every cited location and every route lemma exists as stated
PVMBridge.lean:1668 `noncomputable def boundedTransformClm`; :2019 `noncomputable def boundedTransform` (BoundedSelfAdjoint packaging).
BGU header sentence "The sweep's residual unidentified pairs ... (the resolvent as an operator equality, the bounded transform),
each reasoned only." spans :147-149 (finding cites :148-149 — off by one at the start, cosmetic).
SpectralTheorem.lean:297 `invBoundedTransformFun := fun t => t / Real.sqrt (1 + t ^ 2)` — the finding's ψ = λ/√(1+λ²) is right.
Route lemmas: cfcApply_id PVMBridge:316, cfcApply_congr :417, abs_le_one_of_mem_spectrum_boundedTransform :2107,
eq_offDiagOpB_of_inner BorelGradeCalculus:710, inner_eq_offDiagIntegralB_of_diag :2136, scalarPVMMeasureB_junk_eq_zero
BoundedTransformLift:363, integral_scalarPVMMeasureB_lift :385 (matches table.md B20 row's citation), inv_fwd_compose_eq_id
SpectralTheorem:451, cfcApply_eq_offDiagOpB_spectralBorelPVM BGU:1797 (§11 header at :1780; Guards at :1819).
META/s913-verify/identify/table.md:50 row B20 reads "**MISSING** | reasoned, not probed" — the row the fix wants flipped exists.

## R-04 (info, REASONED) — the "bounded C(ℝ,ℝ), not C_c" claim about the CFC lemma is correct, and the lemma is in the landing
BGU:1797-1801: `cfcApply_eq_offDiagOpB_spectralBorelPVM (T : BoundedSelfAdjoint H) [Nontrivial H] (g : C(ℝ, ℝ)) {C : ℝ}
(hb : ∀ t, ‖((g t : ℝ) : ℂ)‖ ≤ C)`. `git diff 45a20ce86 460a785f1` adds 4 lines naming it. clip is continuous, bounded by 1,
not compactly supported — so the finding's remark that the C(ℝ,ℝ) class is what makes B20 go through is accurate.

## R-05 (info, REASONED) — the statement is not narrowed by `[Nontrivial H]`, and not already in the tree
BoundedTransformLift.lean:175-178: `spectralBorelPVMUnbounded (T) (hsa) [Nontrivial H] : BorelPVM H := BorelPVM.pushforward
(RMKSpectral.spectralBorelPVM (boundedTransform T hsa)) fwdBoundedTransformFun _` — the RHS of B20 does not typecheck without
Nontrivial, so the binder is forced. Tree grep (quoted glob; the fish `--include=*.lean` form silently matches nothing):
no theorem/def in PhysProof/ relates boundedTransformClm or boundedTransform to offDiagOpB / integralBoundedB / pvmBorelOp,
at operator or diagonal level (the only boundedTransform-symbol lemmas are BorelPVM.lean:1066 abs_..._lt_one and :1073
pushforward_..._collapses, plus BoundedTransformLift:1563 re_inner_gramSqrt_boundedTransform). The identification is absent.

## R-06 (info, REASONED) — the suggested fix's three parts each name real things
(a) "Land in BGU §11": §11 exists (BGU:1780-1818), the probe imports only BGU, so the import closure suffices.
(b) "pin it": `assert_pure_kernel` (PhysProof/Util/AssertPureKernel.lean) is the live root-pin command, 53 uses in PhysProof.lean,
including :905 eq_unbOperatorB_of_spectralMeasure and :911 the very CFC lemma the route uses.
(c) "table.md row B20 to KC": META/s913-verify/identify/table.md:50 exists (tracked status checked in R-07).
Evidence-credibility side note: Mathlib has `compl_mem_ae_iff` (MeasureTheory/OuterMeasure/AE.lean:81) and NO
`measure_zero_iff_ae_notMem`, consistent with the finding's account of attempt 1.

## R-07 (info, REASONED) — table.md is tracked
`git ls-files META/s913-verify/identify/table.md` prints it: the fix's third part ("row B20 to KC") edits a tracked file, which is
in scope for the landing session (not for this verify fleet). Coherent.

## R-08 (info, KERNEL-CHECKED) — B20 is non-vacuous AND its zero-symbol mutant is a genuine FALSITY CONTROL
Probe META/s913-land-verify/refute-identify-I3-B20/lensR_02_vacuity_mutant.lean (attempt 1, rc=0, 0 "sorry" in output).
It reproduces lensX_04 verbatim, then:
- `lensR_instance_bounded [Nontrivial H] (f : H →L[ℂ] H) (hf : IsSelfAdjoint f)`: B20 at `T = ofContinuousLinearMap f`
  (the whole bounded self-adjoint family) — hypothesis class inhabited, statement not vacuous.
- `lensR_instance_id`: B20 at `H = ℂ`, `T = ofContinuousLinearMap 1`.
- `lensR_mutant_zero_symbol_refuted : ¬ (∀ (T : UnboundedOperator ℂ) hsa, boundedTransformClm T hsa =
  offDiagOpB (spectralBorelPVMUnbounded T hsa) (fun _ => 0) _ _)` — proof: offDiagOpB_zero forces B = 0 at T = id,
  boundedTransformClm_apply (rfl) turns `B 1 = 0` into `gramSqrt 1 = 0`, norm_sq_energy then reads `0 + 0 = ‖(1:ℂ)‖²`, False.
#print axioms: 'PhysProof.lensX_boundedTransformClm_eq_offDiagOpB', 'PhysProof.lensR_instance_bounded',
'PhysProof.lensR_instance_id', 'PhysProof.lensR_mutant_zero_symbol_refuted' all depend on [propext, Classical.choice, Quot.sound].
So the identification is load-bearing in its symbol: mutating ψ to 0 yields a kernel-FALSE statement (falsity control, not a
route-sensitivity kill). The finding's claim survives an adversarial mutation, not just a re-run.

## R-09 (low, REASONED) — two cosmetic imprecisions in the finding; severity and fix otherwise stand
(a) LOCATION cites BGU:148-149; the sentence begins at :147 ("The sweep's residual unidentified pairs ..."). Use :147-149.
(b) "~60 lines": the probe's Lean content is 66 lines (probe :18-83), i.e. accurate to the tilde.
Severity check against the scale: the header sentence was TRUE at landing time (the landing's own sweep had B20 as
"reasoned, not probed") and became stale only when the verify fleet's probe closed it; a missing identification between two
live spellings (boundedTransformClm ↔ offDiagOpB of the pushforward PVM) is the scale's own example of medium. Medium stands.

## VERDICT: NOT REFUTED. Claim reproduces (R-01), oleans current (R-02), locations/route lemmas real (R-03), CFC-class remark
right (R-04), not narrowed and not already in the tree (R-05), fix names real mechanisms (R-06, R-07), non-vacuous with a
kernel-refuted mutant (R-08). Corrections: line ref :147-149; fix should land ALL of clip + lensX_diag + operator eq + toClm
packaging in BGU §11 between :1818 and the Guards block :1819, pin with assert_pure_kernel beside PhysProof.lean:911, rewrite
BGU:147-149, flip META/s913-verify/identify/table.md:50; optionally also land lensR_mutant_zero_symbol_refuted as a §11
negative control (BGU already carries §9b/§5 negative controls in this style).
