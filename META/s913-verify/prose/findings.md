# findings (prose lens, s913)

## P-00 Reading and name census (info)
- Read BorelGradeUnbounded.lean lines 1-1211 in full and the s913 block of BorelGradeCalculus.lean (2114-2167).
- Every declaration name mentioned in the leaf's prose exists in the tree (grep census, 55 names). The only "MISSING" hits were `weighted_stepFun_L2_convergence` and `integralBounded_indicatorBdd_tendsto`, which the s913 block of BorelGradeCalculus.lean itself calls "retired"; both names are present in `.refuted-axioms.json`, so "retired" is accurate. `RepresentsBorel` resolves to `SpectralMeasure.RepresentsBorel` (SpectralTheorem.lean:269).
- Dashboard ids `borel_grade_calculus` (BorelGradeCalculus.lean:2270) and `spectral_measure_uniqueness` (SpectralUniqueness.lean:2) exist, so `blockedBy:` resolves.

## P-01 "none of whose closures reach StonesTheorem" — TRUE (measured, not kernel-checked)
- Python import-closure walk over `^import PhysProof.` lines: closure of BorelGradeUnbounded = 31 modules, StonesTheorem NOT in it; DiagonalRepresents closure (24) and SpectralUniqueness closure (24) do not reach StonesTheorem either. DiagonalRepresents imports SpectralTheorem + ClampedIntegral (DiagonalRepresents.lean:127-132), confirming the commit-message correction of the s912 plan (which had said it imports StonesTheorem).
- Script: scratchpad closure.py (re-runnable). Evidence: header lines 107-112 accurate.

## P-02 "retires no axiom" — TRUE
- `git show --stat HEAD`: only PhysProof.lean (+41), BorelGradeCalculus.lean (+51), BorelGradeUnbounded.lean (+1211) touched; no axiom removed. The leaf declares no `axiom`. Consistent with PLAN.md §4.

## P-03 s902 open-item / SpectralTheorem "model not yet available" claims — TRUE
- SpectralTheorem.lean:263-268 literally says the `SpectralMeasure`-level model "is not yet available: it needs self-adjointness of `pvmUnbOperator` (the open s902 item (a)) and a `PVMRepresentsC` tie for it". The leaf's docstring on `SpectralMeasure.ofBorelCalculus` (1056-1059) reports this faithfully. JOURNAL/session-904.md:407 confirms "Self-adjointness of `pvmUnbOperator` (s902 item (a))" as the open item.

## P-04 "every declaration's closure is propext, Classical.choice, Quot.sound" — KERNEL-CHECKED
- Probe `lensP_01_fatou_twin_and_axioms.lean`: rc=0, no sorry. `#print axioms` on the 14 leaf declarations NOT pinned by the file's own `assert_pure_kernel` list (scalarPVMMeasureB_add_le, scalarPVMMeasureB_zero_state, mem_unbDomainB, unbOpB_add, unbOpB_smul, mem_unbDomainB_of_bounded, integrable_of_mem_unbDomainB, tendsto_integral_symTruncB, proj_mem_unbDomainB, norm_idℂ_sq, idℂ_real, norm_clampIntegral_apply_sq, norm_clampId_sub_symTrunc_le, SpectralMeasure.ofBorelCalculus_pvm) plus the 3 s913 declarations in BorelGradeCalculus and the two headlines: all exactly [propext, Classical.choice, Quot.sound]. Together with the 47 in-file pins, "every declaration" holds.

## P-05 "integrable_sq_of_bddAbove_clampIntegrals states the same fact at the restricted measure" — KERNEL-CHECKED
- Same probe: `lensP_stones_from_leaf` derives StonesTheorem's lemma from `integrable_sq_of_mem_clampDomain` by `rw [← scalarPVMMeasure_eq_toBorelPVM]`, and `lensP_leaf_from_stones` derives the leaf's lemma from StonesTheorem's by the forward rewrite. Both pure kernel. The header (110-112) and the docstring (860-863) are accurate, including "equal to this one by `scalarPVMMeasure_eq_toBorelPVM`".

## P-06 Citations
- [2] Schmüdgen GTM 265: Crossref resolves 10.1007/978-94-007-4753-1 to "Unbounded Self-adjoint Operators on Hilbert Space", Konrad Schmüdgen, Springer Netherlands, Graduate Texts in Mathematics, 2012, ISBN 9789400747524/9789400747531. Book TOC (publisher PDF, pp. xiii-xiv): Ch. 4 "Spectral Measures and Spectral Integrals", §4.3.2 "Integrals of Unbounded Measurable Functions"; Ch. 5 "Spectral Decompositions of Self-adjoint and Normal Operators", §5.2 "Spectral Theorem for Unbounded Self-adjoint Operators". The preface names Sects. 4.1-4.3 and 5.2-5.3 as "spectral integrals and the spectral theorem for unbounded self-adjoint operators". CONFIRMED as cited (Ch. 4 for unbounded spectral integrals and the domain, Ch. 5 for the theorem).
- [1] Reed & Simon Vol. I: Crossref resolves 10.1016/B978-0-12-585001-8.X5001-6 to "Methods of Modern Mathematical Physics", Elsevier, 1972, ISBN 9780125850018 (the Vol. I first-edition ISBN; the Crossref record carries no author field and is typed "edited-book" — sparse publisher metadata, not a mis-citation). doi.org redirects to linkinghub.elsevier.com PII B9780125850018X50016 (ScienceDirect itself returned 403 to the fetcher). §VIII.3 = "The spectral theorem" confirmed on the Revised Edition (1980) TOC (ProofWiki). The 1972 printing's section numbering was not independently confirmed; I have no evidence it differs. LOW: the file cites "(1972)" with the first-edition DOI while the TOC check is on the 1980 revised edition — acceptable, flagged for honesty.

## P-07 History claims (s906 / s907 / s911 / s912) — TRUE with one soft gloss
- "Session 906 found pvmBorelOp and offDiagOp were one operator built twice": JOURNAL/session-906.md §2 "The two bounded Borel calculi are one operator (commit 054b59ccf)", theorem `pvmBorelOp_eq_offDiagOp`. TRUE.
- "s907, s911 and s912 each found another unidentified parallel construction": s911 journal (line 178-181): "s906 found two calculi built twice, s907 found the bridge built a mile upstream, s911 found the whole multiplicativity argument one grade up"; s912 PLAN.md table: `integralBoundedB` "never identified with offDiagOpB" and the clamp calculus as a third all-sets spelling. s907's and s911's finds were pre-existing constructions the plan did not know of, rather than duplicates of the same object; "unidentified parallel construction" is a fair gloss (LOW, no edit required).
- "complete by session 911" (NARRATIVE) matches BorelGradeCalculus dashboard ("offDiagOpB_mul, s911").

## P-08 `[Nontrivial H]` gate omitted in two summaries — LOW
- @dashboard desc line 8 "the bijection between Borel PVMs and self-adjoint operators" and NARRATIVE line 29-30 "the identity symbol recovers every self-adjoint operator from its unique spectral measure": both `spectral_theoremB_operator` and `spectral_correspondenceB` carry `[Nontrivial H]` (lines 542, 752); the header item 5 says so, the two summaries do not. Suggest "(nontrivial H)" in each.

## P-09 Other in-file claims checked TRUE
- `RepresentsBW`'s tie quantifies over `D × D` (SpectralUniqueness.lean:319-324: `∀ (x y : T.domain)`).
- `UnboundedOperator.IsSelfAdjoint` = domain equality as sets + value agreement (Adjoint.lean:330-335).
- `domain_secondMoment_characterisation_yields_false` exists (SpectralTheorem.lean:1009); the retired domain axiom is in `.refuted-axioms.json`.
- `spectralPVM_exists_axiom` concludes `∃ (E : ProjectionValuedMeasure H)` (PVMBridge.lean:565-569): "all-sets existential" TRUE.
- `SpectralMeasure.represents : PVMRepresentsC T pvm` (ClampedIntegral.lean:779-784): §8 header claim TRUE; the Stone `_borel` twins take `(hE : E.RepresentsBorel A hsa)` (StonesTheorem 2115, 2157, 2168, 2227, 2240, 2269): "binder of the Stone _borel twins" TRUE. `HasMassGap` lives in ClampedIntegral over `SpectralMeasure` (line 786): TRUE.
- The s913 block of BorelGradeCalculus.lean: `integralBoundedB` consumed by SpectralUniqueness/WickRotation (PLAN table); the two "retired" route names are in `.refuted-axioms.json`; `inner_integralBoundedB_eq_lim` and `tendsto_pvmSumB_self_integral` exist in BoundedBorelIntegration.lean. TRUE.

## P-10 Stale prose elsewhere — see edits.md (E1-E15)
- HIGH: SpectralMeasure.lean:3908 ("Still open in U4: closedness and self-adjointness"); SpectralTheorem.lean:263-268 ("model ... not yet available"); StonesTheorem.lean:2899-2902 ("sorry'd dominated-convergence step"; "gap is Mathlib's lack of a BorelFunctionalCalculus"); StonesTheorem.lean:2934-2941 (Mathlib-gated retirement path).
- MEDIUM: SpectralMeasure.lean:4076-4079; StonesTheorem.lean:2914-2919, 2974-2981 (s336 "essentially Stone's theorem"), 2991-2999; MathLibDebt.lean:266-276; ItFromBitBridge.lean:458-463; docs/YANG-MILLS-CONSTRUCTION.md:95-99 and 611-613.
- LOW/INFO: BorelGradeCalculus.lean:1262-1264 and 16-18 ("no map goes back" — still TRUE for PVMs; add forward-transfer note); StonesTheorem.lean:3017-3020, 3333-3337, 2873-2874; CLAUDE.md Next Priority (auto-state); SpectralMeasure.lean:3160-3161 (pre-s913 stale).
