# s912 unbounded-calculus scope — scout inventory (started)

## F1 (HEADLINE) — the truncation argument ALREADY EXISTS at ALL-SETS grade (SpectralMeasure.lean, s902, road-001 U4)
File PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean, lines ~3700-4250:
- 3660 norm_pvmBorelOp_apply_sq  (‖T_f x‖² = ∫‖f‖² dμ_x)  -- all-sets twin of norm_offDiagOpB_apply_sq
- 3725 symTrunc f n := if ‖f t‖ ≤ n then f t else 0   (HARD truncation by symbol norm, NOT f·1_[-n,n]; coincide for idℂ)
- 3728/3733/3739/3745 symTrunc_measurable / _norm_le / _eq_of_le / _tendsto (grade-free, pure ℝ→ℂ lemmas: reusable verbatim)
- 3752 pvmBorelOp_sub ; 3764 tendsto_tail_integral (dominated conv, stated over scalarPVMMeasure E x)
- 3802 norm_symTrunc_sub_le_of_ge (grade-free)
- 3822 cauchySeq_pvmBorelOp_symTrunc  <-- EXACTLY the s911 journal's "Cauchy on the domain" step
- 3915 scalarPVMMeasure_add_le ; 3922 pvmUnbDomain (Submodule: {x | Integrable ‖f‖² (scalarPVMMeasure E x)})
- 3945 exists_tendsto ; 3955 pvmUnbOp (limUnder) ; 3961 tendsto_pvmUnbOp ; 3971/3980 _add/_smul
- 3989 mem_pvmUnbDomain_of_bounded ; 4000 pvmUnbOp_eq_pvmBorelOp (extends bounded calculus)
- 4031 integrable_of_mem_pvmUnbDomain ; 4046 inner_pvmUnbOp_self (Born rule) ; 4096 pvmUnbOp_symmetric ; 4132 _nonneg
- 4167-4199 symBddSet, proj_mem_pvmUnbDomain, pvmUnbDomain_dense
- 4220 pvmUnbOperator : UnboundedOperator H   (the object PVMRepresentsBorel is stated over)
Docstrings say still open at this grade: closedness + unbounded self-adjointness (symmetric only).
=> The BorelPVM-grade unit is a PORT-BY-GRADE-TRANSFER of this ~550-line block, swapping pvmBorelOp->offDiagOpB, scalarPVMMeasure E x -> BorelPVM spectral measure μ_x.

## F2 — SpectralTheorem.lean domain predicate (the "domain axioms")
- 229 PVMRepresentsBorel T pvm := T.domain = (pvm.pvmUnbOperator idℂ _).domain ∧ inner agreement. ALL-SETS grade (pvm : ProjectionValuedMeasure H). No axioms in file header area; assert_pure_kernel on it.
- 269 SpectralMeasure.RepresentsBorel wraps it. Docstring: no model at SpectralMeasure level yet (needs self-adjointness of pvmUnbOperator).
- 970 constructSpectralPVM_domain_scalarMeasure_axiom_yields_false, 1009 domain_secondMoment_characterisation_yields_false: refutations of old domain characterisations (pushforward mass in (-1,1)).

## F3 — BorelPVM grade: what exists (no unbounded calculus yet, but the DOMAIN and FIRST-MOMENT ties exist)
- BorelGradeCalculus.lean (2236 lines, s907-s911): bounded only. offDiagOpB 685; offDiagOpB_sub 792; offDiagOpB_isSelfAdjoint 952; inner_offDiagOpB_self 1317 (diag Born); offDiagOpB_congr 1383; offDiagOpB_mul 1754; norm_offDiagOpB_apply_sq 1848. NO symTrunc / Unb / domain decl in file (grep empty).
- BoundedTransformLift.lean 1462 RepresentsB T hsa E := (∀x, x∈D(T) ↔ Integrable (λ²) (scalarPVMMeasureB E x)) ∧ energy ∫λ² dμ_x = ‖Tx‖².  => clause 1 IS the B-grade "domain {x | ∫‖idℂ‖² dμ_x<∞}" (since ‖(t:ℂ)‖² = t²): an IDENTIFICATION target, not a construction.
- SpectralUniqueness.lean 319 RepresentsBW := RepresentsB ∧ ∀ x y : T.domain, ⟪Tx,y⟫ = offDiagIntegralB E id x y   (y restricted to D(T), justified in docstring 300-318).
- SpectralUniqueness.lean 1810 spectral_theoremB : ∃! E : BorelPVM H, RepresentsBW T hsa E  (witness spectralBorelPVMUnbounded, BoundedTransformLift 175).
- SpectralUniqueness 460 proj_band_mem_domain, 477 integrable_id_of_representsB (|λ| ≤ 1+λ² trick at B grade = port of integrable_of_mem_pvmUnbDomain), 712 tendsto_stepApprox_id_of_representsBW.
- BoundedTransformLift §8-§13 (674 truncGram ... 1087 cauchySeq_cfcApply_truncGram, 1112 exists_limit_cfcApply_truncGram): a truncation-Cauchy ladder, but on the bounded-transform CFC side (pre-lift, Mathlib cfc of B), NOT the calculus ∫ f dE. Precedent only.
- B-grade ingredients for the port present: scalarPVMMeasureB_smul_measure (BorelPVM 625), scalarPVMMeasureB_parallelogram_measure (BorelPVM 653), scalarPVMMeasureB_proj (BoundedBorelIntegration 1433), tendsto_proj_Ico_to_id (BoundedBorelIntegration 585: windows [-n,n) -> id).
- B-grade ingredients apparently MISSING (grep): scalarPVMMeasureB_zero (all-sets twin SpectralMeasure 2652), a general tendsto_proj_iUnion_of_monotone for BorelPVM (all-sets SpectralMeasure 787). Density via symBddSet needs the latter; alternative: for f=idℂ symBddSet n = Icc(-n,n) ⊇ Ico, so tendsto_proj_Ico_to_id suffices for the identity symbol only.

## F4 — B-grade truncation-type argument ALREADY PROVED (window/step form), and an UNIDENTIFIED second spelling
- SpectralUniqueness.lean 712 tendsto_stepApprox_id_of_representsBW: for ANY E with RepresentsBW T hsa E and x ∈ D(T), BorelPVM.stepApprox E (t:ℂ) n x → T x. stepApprox = dyadic sampled identity on window [-n,n) (BorelPVM.lean 918). This IS a strong-convergence-of-windowed-truncations theorem at B grade, but for the SAMPLED symbol (step function), not the exact truncation id·1_[-n,n] through offDiagOpB, and it takes T as given (RepresentsBW) rather than constructing ∫ λ dE.
- Supporting: 600 window_diff_sq_eq, 542 norm_proj_toFun_sub_smul_sq, 460 proj_band_mem_domain (R4a), 499/523 R4b band ties.
- IDENTIFICATION GAP (the briefing's risk): at B grade there are two bounded calculi spelled differently and never related:
  * BoundedBorelIntegration.lean 1307 integralBoundedB E f C (uniformly-continuous symbols; limit of stepApprox) — consumed by SpectralUniqueness R4c/R5 (901, 1180) for the resolvent.
  * BorelGradeCalculus.lean 685 offDiagOpB (bounded measurable).
  grep finds NO theorem relating integralBoundedB to offDiagOpB, and no B-grade stepApprox = offDiagOpB (stepSymbol) twin. All-sets analogues exist: CalculusIdentification.lean 76 pvmBorelOp_eq_offDiagOp, 119 offDiagOp_eq_integralBoundedContinuous; SpectralMeasure 4360 pvmBorelOp_stepSymbol; PVMIntegration ~3603-3630 (stepSymbol -> integralBoundedContinuous bridge). Characterisation route (the CalculusIdentification trick): both satisfy ⟪x,Ty⟫ = offDiagIntegralB-type identity; check inner_integralBoundedB_eq_lim (BoundedBorelIntegration 1401) + eq_offDiagOpB_of_inner (BorelGradeCalculus 707).

## F5 — ALL-SETS grade already has TWO unbounded calculi + THREE spellings of one truncation
- ClampedIntegral.lean (s731): clampId N (135, continuous saturation max(-N,min(N,t))), clampIntegral (301, via integralBoundedContinuous), cauchySeq_clampIntegrals (438, monotone-inequality Cauchy), clampDomain (509: BddAbove of ‖clampIntegral E N x‖ — NOT ∫‖f‖²<∞), proj_window_mem_clampDomain (543), clampDomain_dense (565), clampedIntegralUnbounded (638, identity symbol ONLY), PVMRepresentsC (736), structure SpectralMeasure (779, all-sets, LEGACY per dashboard block: CH-unsatisfiable at continuous spectrum), HasMassGap (810), representsC lemmas 940/962. Grep: NO theorem identifies clampedIntegralUnbounded with pvmUnbOperator idℂ (second IDENTIFICATION gap, all-sets).
- Truncation spelled 3x, definitionally equal (docstring at SpectralTheorem 1150 admits it): symTrunc (SpectralMeasure 3725, live), truncFun (PVMIntegration 4549, orphaned consumer deleted s905), tfc (SpectralTheorem 1156). Also indicatorBdd (PVMIntegration ~4570), prodInd + product_tfc_factorization (SpectralTheorem 1800/1820, private).
- SpectralTheorem 1793 pvmUnbFunctionalCalculus T hsa E f := E.pvm.pvmUnbOperator f (all-sets, pure kernel).
- SpectralTheorem 1906 functionalCalculus_polynomial_borel: body = (hE.2 x hx_T hx_FC y).symm — conditional-form (projects hypothesis). Not a construction.
- NOTE on the s911 plan's "f·1_[−n,n]": the live all-sets construction truncates by symbol norm (symTrunc: ‖f t‖ ≤ n), not by spectral window. For f = idℂ they coincide pointwise (|t| ≤ n ⇔ t ∈ Icc(-n,n)); for general f symTrunc is the one whose sublevel sets exhaust ℝ (symBddSet_iUnion) — port symTrunc, not windows.

## F6 — StonesTheorem.lean: mixed-grade truncation pieces (all-sets E, B-grade measure via toBorelPVM)
- BorelPVM.lean 1156 ProjectionValuedMeasure.toBorelPVM (restriction all-sets -> B; "no map goes back"). Probes at 1170-1205 show scalarPVMMeasureB/offDiagComplexMeasureB/stepApprox of a restriction agree with originals. grep: NO theorem offDiagOpB E.toBorelPVM f = pvmBorelOp E f (restriction-compatibility of the two bounded calculi is UNSTATED; would make the B-grade unbounded calculus provably agree with pvmUnbOperator on restrictions — the consistency check).
- StonesTheorem 1499 inner_integralBoundedContinuous_self_eq_integral, 1527 norm_sq_integralBoundedContinuous_eq_integral (isometry for continuous calculus against scalarPVMMeasureB E.toBorelPVM).
- 1585 integrable_sq_of_bddAbove_clampIntegrals: clampDomain ⊆ {x | ∫ s² dμ_x < ∞} (Fatou). = one half of identifying clampDomain with pvmUnbDomain idℂ.
- 1671 tendsto_integral_sq_sub_clampId: ∫‖s − clampId N s‖² dμ_x → 0 (clamp-tail DCT; twin of tendsto_tail_integral).
- 1713 stone_quotient_L2_convergence, 1761 stone_quotient_eq_integral, 1823 stone_quotient_tendsto, 2059 spectral_stone_quot_conv.
- 2114/2156 spectralGenerator_extends_borel(_unconditional), 2167/2226 spectralGenerator_restriction_borel(_unconditional), 2239/2267 stones_theorem_forward_borel(_unconditional): over all-sets SpectralMeasure + RepresentsBorel (pvmUnbOperator). hE used only via hE.1 domain equality.
- 2950 axiom stones_theorem_bijection_nontrivial_axiom (live axiom; unrelated to calculus construction).

## F7 — PROBES (all run from main tree, lake env lean, import PhysProof)
- probes/AxiomInventory.lean: ALL of the following are pure kernel [propext, Classical.choice, Quot.sound]: cauchySeq_pvmBorelOp_symTrunc, pvmUnbOperator, inner_pvmUnbOp_self, pvmUnbOp_symmetric, pvmUnbDomain_dense, pvmUnbOp_eq_pvmBorelOp, PVMRepresentsBorel, BorelPVM.norm_offDiagOpB_apply_sq, offDiagOpB_mul, integralBoundedB, tendsto_proj_Ico_to_id, scalarPVMMeasureB_proj, BoundedTransformLift.spectral_theoremB, RepresentsBW, tendsto_stepApprox_id_of_representsBW, integrable_id_of_representsB, cauchySeq_cfcApply_truncGram, clampedIntegralUnbounded, integrable_sq_of_bddAbove_clampIntegrals, tendsto_integral_sq_sub_clampId, stones_theorem_forward_borel_unconditional, functionalCalculus_polynomial_borel, toBorelPVM.
- probes/BorelUnbPortProbe.lean: GREEN, pure kernel. The all-sets Cauchy leg (tendsto_tail_integral + cauchySeq_pvmBorelOp_symTrunc) ports to BorelPVM by RENAME ONLY (pvmBorelOp->offDiagOpB, scalarPVMMeasure->scalarPVMMeasureB, pvmBorelOp_sub->offDiagOpB_sub, norm_pvmBorelOp_apply_sq->norm_offDiagOpB_apply_sq); grade-free lemmas (symTrunc, symTrunc_measurable/_norm_le, norm_symTrunc_sub_le_of_ge) REUSED from ProjectionValuedMeasure namespace, not re-declared. Domain submodule unbDomainB ports verbatim given a 3-line scalarPVMMeasureB_zero (missing lemma, proved in probe from scalarPVMMeasureB_smul_measure). mem_unbDomainB_id_iff: B-grade domain at idℂ ⇔ Integrable (t²) μ_x = RepresentsB clause (1) verbatim (norm_real/sq_abs one-liner).
- probes/IntegralBoundedBIdentProbe.lean: GREEN, pure kernel. NEW identification theorem integralBoundedB_eq_offDiagOpB (≈20 lines): integralBoundedB E f C hC hf huc = offDiagOpB E f huc.continuous.measurable hf. Route: diagonal (inner_integralBoundedB_eq_lim at x=x + tendsto_pvmSumB_self_integral vs offDiagOpB_inner + offDiagIntegralB_self) then Mathlib inner_map_self_eq_zero. Closes the B-grade "two spellings" gap of F4 (the SpectralUniqueness resolvent R_E(z) is now also an offDiagOpB value). Not in the tree.

## F8 — other items checked (not unbounded calculi at either grade, or concrete-model only)
- SpectralTheorem.lean: 0 axioms. Its "domain axioms" = retired constructSpectralPVM_domain_scalarMeasure_axiom (.refuted-axioms.json retired[]; DO NOT rebuild) + refutations 970/1009 (integer-grid pushforward second-moment characterisation false for every PVM). Live replacements: B grade = RepresentsB clause (1); all-sets = PVMRepresentsBorel domain equality vs pvmUnbOperator.
- .refuted-axioms.json: axioms[] (live refuted) EMPTY; retired[] = adjointFieldMap_exists_axiom, constructSpectralPVM_domain_scalarMeasure_axiom, bisectLimit_is_eigenvalue_axiom, bisectNth_converges_to_ith_axiom, freeScalarField_fieldMap_map_add_axiom, integralBounded_indicatorBdd_tendsto_axiom, weighted_stepFun_L2_convergence.
- Only live axiom in Analysis/{UnboundedOperator,SpectralTheory}: PVMBridge.lean:565 private axiom spectralPVM_exists_axiom (all-sets bounded spectral PVM; ZFC-independent per s805). Any all-sets SpectralMeasure instantiation for continuous spectrum rides it or is CH-unsatisfiable; B grade avoids it.
- PVMIntegration.lean 158 pvmIntegralOp (all-sets, bounded, takes hconv as hypothesis; pure kernel); 3515 integralBoundedContinuous_eq_pvmIntegralOp. Bounded only.
- DyadicFiltration.lean (scalar Lévy upward / cellAvg L² convergence, grade-free, bounded symbols); DyadicAveragedSampling.lean (offsetApprox, pointPVM counterexamples; all-sets, bounded). Neither is unbounded.
- BorelSpectralMeasure.lean 127 SpectralMeasureB (pvm : BorelPVM, represents : RepresentsBW), 144 HasMassGapB, 154 canonicalSpectralMeasureB, 172 subsingleton. No calculus field.
- Concrete models with a truncation argument (all-sets diagPVM or L² side): UnboundedMultiplicationOnL2.lean 88 unbdMulDomain, 161 truncIndicator_tendsto (1_{‖φ‖≤n} — same sublevel truncation), 245 unbdMulDomain_dense, 313 unbdMulOp; UnboundedMultiplicationSelfAdjoint.lean 162 memLp_smul_of_mem_adjoint_domain (truncation x_n = 1_{‖φ‖≤n}φ̄g + MCT), 309 unbdMulOp_isSelfAdjoint — the ADJOINT-DOMAIN argument that pvmUnbOperator lacks at either grade. DiagonalRepresents 289 diagOpMax_domain_eq_clampedIntegralUnbounded_domain, 386 tendsto_clampIntegrals_diagOpMax; DiagonalMassGap 238/250 (clamp route on diag model).
- PVMMeasureIntegration 240 stepFunTrunc (ℝ≥0∞ lintegral step, unrelated).

## F9 — IMPORT GRAPH (identification risk is structural)
BorelGradeCalculus imports only BorelPVM + BoundedBorelIntegration; SpectralUniqueness (RepresentsBW, spectral_theoremB) imports BoundedTransformLift + BoundedBorelIntegration + DiagonalMassGap. NEITHER imports the other (only PhysProof.lean imports BorelGradeCalculus). Same sibling shape as the s906 CalculusIdentification finding. A B-grade unbounded calculus that is to be identified with T (spectral_theoremB's witness) must live in a NEW module importing BOTH BorelGradeCalculus and SpectralUniqueness.

## SCOPE VERDICT (for the construction unit)
1. PORT (mechanical, rename-only, probe-verified for Cauchy+domain): SpectralMeasure.lean 3700-4250 -> BorelPVM grade. Missing B-grade helpers: scalarPVMMeasureB_zero (3 lines, probe-proved), tendsto_proj_iUnion_of_monotone (~60 lines; BorelPVM.proj_finite_sum 175 + proj_iUnion_disjoint exist; needs MeasurableSet.disjointed witnesses) for density via symBddSet. Reuse symTrunc & grade-free lemmas from ProjectionValuedMeasure namespace (do NOT add a 4th spelling of the truncation).
2. IDENTIFY (the real new content, ~100-150 lines): for RepresentsBW T hsa E: T.domain = unbDomainB E idℂ (free: RepresentsB.1 + mem_unbDomainB_id_iff) and T x = unbOpB E idℂ x on D(T): ⟪y, T_n x⟫ = offDiagIntegralB E (symTrunc idℂ n) y x -> offDiagIntegralB E idℂ y x by L¹-dominated convergence on the four polarisation states (all in D(T) since it is a submodule; |t| integrable via integrable_id_of_representsB pattern) — NOTE existing offDiagIntegralB_tendsto_of_dominated (BorelGradeCalculus 1345) needs a UNIFORM bound, so an L¹-dominated variant is needed; then offDiagIntegralB_conj_symm (894, no boundedness needed) + RepresentsBW clause 2 + density of T.domain. Payoff: self-adjointness of the B-grade calculus at idℂ comes FREE from T's (the gap still open at all-sets grade per SpectralMeasure 3908).
3. OPTIONAL identifications found cheap: integralBoundedB_eq_offDiagOpB (probe green, ~20 lines); offDiagOpB E.toBorelPVM f = pvmBorelOp E f (unstated; via eq_offDiagOpB_of_inner + inner_pvmBorelOp + toBorelPVM measure agreement probes at BorelPVM 1170-1190) would make the B-grade unbounded calculus provably extend pvmUnbOperator on restrictions.
4. Existing B-grade truncation-type theorem to cite (not duplicate): tendsto_stepApprox_id_of_representsBW (SpectralUniqueness 712) — windowed sampled identity -> T x.
