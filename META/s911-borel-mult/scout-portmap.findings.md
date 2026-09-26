# scout-portmap findings (s911)

F1. All-sets chain read (SpectralMeasure.lean 2700-3562). pvmBorelOp_mul does NOT call adjoint_pvmBorelOp;
    it uses only generic ContinuousLinearMap.adjoint_inner_left (move T_f to left slot). Direct deps of pvmBorelOp_mul:
    mulThrough_all, pvmBorelOp_tendsto_weak, mul_bound, pvmBorelOp_congr', SimpleFunc.approxOn/norm_approxOn_y0_le/tendsto_approxOn.
    mulThrough_all deps: pvmBorelOp_mul_const_indicator, pvmBorelOp_add, pvmBorelOp_congr', simpleFunc_bounded, mul_bound.
    mul_const_indicator deps: pvmBorelOp_const_smul, pvmBorelOp_indicator, pvmBorelOp_proj_right_of, pvmBorelOp_congr',
    private helpers indicator_const_eq_smul, one_indicator_meas, one_indicator_bound, indicator_mul_meas, indicator_mul_bound.
    proj_right_of -> proj_right -> proj_sandwich (+ proj_idem, proj_compl_mul, pvmBorelOp_add, pvmBorelOp_congr, indicator_split).
    proj_sandwich -> scalarPVMMeasure_proj (uses E.proj_inter), inner_pvmBorelOp_self (offDiagIntegral_self),
    (E.proj S).self_adjoint, integral_indicator, indicator_mul_eq, inner_map_self_eq_zero.
    tendsto_weak -> offDiagIntegral_tendsto_of_dominated -> integral_scalarPVMMeasure_tendsto_of_dominated.

F2. BorelGradeCalculus.lean read in full. EXISTS counterparts (by name): offDiagOpB_inner (~inner_pvmBorelOp),
    eq_offDiagOpB_of_inner, offDiagOpB_bound_irrel (same f only), offDiagOpB_add (~pvmBorelOp_add, same arg order
    E f g hmf hbf hmg hbg hms hbs), offDiagOpB_const_smul (~pvmBorelOp_const_smul, same arg order), offDiagOpB_indicator
    (~pvmBorelOp_indicator; takes hS explicitly, returns (E.proj S hS).toClm), offDiagOpB_one, offDiagOpB_adjoint,
    offDiagOpB_isSelfAdjoint, indicatorB_one_measurable (~one_indicator_meas), indicatorB_one_bdd (~one_indicator_bound),
    tendsto_offDiagIntegralB_approxBounded (ONLY for the approxBounded sequence of a single symbol),
    tendsto_integral_scalarPVMMeasureB_approxBounded, offDiagIntegralB_simpleFunc (fibre sum formula).
F3. SIBLING B-GRADE MODULE: PhysProof/Analysis/SpectralTheory/BoundedBorelIntegration.lean (imports only BorelPVM;
    NOT imported by BorelGradeCalculus, and vice versa). It already has scalarPVMMeasureB_proj (:1433)
    `scalarPVMMeasureB E ((E.proj S hS).toClm w) = (scalarPVMMeasureB E w).restrict S` -- the exact B twin of
    scalarPVMMeasure_proj. Also proj_subset/proj_commute/proj_subset_zero (:68-86), BorelPVM.ext.
    Its proj_apply_proj_eq_zero_of_inter_empty (:905) is PRIVATE. Using scalarPVMMeasureB_proj requires adding
    `import PhysProof.Analysis.SpectralTheory.BoundedBorelIntegration` to BorelGradeCalculus (no cycle: BBI imports
    only BorelPVM + Mathlib) or duplicating its 10-line proof.
F4. MISSING at B grade (tree-wide grep, zero hits): offDiagIntegralB_self (diagonal ∫ f dμ_{x,x} = ∫ f dμ_x),
    any inner_offDiagOpB_self, any general dominated-convergence lemma for offDiagIntegralB / offDiagOpB weak
    tendsto, proj_idem/proj_mul_compl/proj_compl_mul by name at B grade (BorelPVM.proj_compl gives E(Sᶜ)x = x - E(S)x,
    and OrthogonalProjection.apply_apply gives idempotence), offDiagOpB_proj_sandwich/_right/_left, offDiagOpB_mul*.
F5. BorelPVM imports SpectralMeasure, so PUBLIC grade-agnostic symbol lemmas are reusable in BorelGradeCalculus:
    ProjectionValuedMeasure.indicator_mul_eq (public). The helpers indicator_mul_bound/meas/split,
    indicator_const_eq_smul, simpleFunc_bounded, mul_bound, MulThrough, mulThrough_all are PRIVATE -> must be re-stated.

F6. PROBE portmap_exists.lean (META/s911-borel-mult/probes/) GREEN, 0 errors, ~4s: all 35 #checks elaborate
    (offDiagOpB_{inner,add,const_smul,indicator,one,adjoint,isSelfAdjoint,bound_irrel}, eq_offDiagOpB_of_inner,
    indicatorB_one_{measurable,bdd}, tendsto_offDiagIntegralB_approxBounded, offDiagIntegralB_simpleFunc,
    scalarPVMMeasureB_proj [from sibling BoundedBorelIntegration], proj_compl, proj_congr, inner_proj_disjoint,
    proj_commute [sibling], integral_scalarPVMMeasureB_smul, scalarPVMMeasureB_smul_measure,
    scalarPVMMeasureB_integrable_of_bounded, offDiagIntegralB_add_of_bounded, OrthogonalProjection.self_adjoint/apply_apply,
    ProjectionValuedMeasure.indicator_mul_eq, Mathlib approxBounded/approxOn/SimpleFunc.induction/inner_map_self_eq_zero).
    Arg-order note: offDiagOpB_add/const_smul have IDENTICAL argument order to pvmBorelOp_add/const_smul -> mechanical port.
    offDiagOpB_indicator takes hS BEFORE {C} hm hb (pvmBorelOp_indicator E hS hm1 hb1 -> offDiagOpB_indicator E hS hm1 hb1: same).
F7. (a) approxBounded vs approxOn: tendsto_offDiagIntegralB_approxBounded covers ONLY the left-slot limit
    (∫ s_n dμ_{Tf* x, y} -> ∫ g dμ). The right-slot limit is over the PRODUCT symbols s_n * f, which are not an
    approxBounded sequence of anything, so a GENERAL dominated-convergence lemma for offDiagIntegralB is still
    required (MISSING, ~25 lines: port integral_scalarPVMMeasure_tendsto_of_dominated + offDiagIntegral_tendsto_of_dominated
    verbatim with scalarPVMMeasureB; scalarPVMMeasureB has an IsFiniteMeasure instance so integrable_const works).
    Once the general lemma exists, approxBounded CAN replace approxOn and is strictly nicer: s_n := hmg.stronglyMeasurable.approxBounded Cg n
    is a SimpleFunc ℝ ℂ with ‖s_n t‖ ≤ Cg (needs 0 ≤ Cg, available from hbg 0) instead of 2*Cg -> no widened bounds hbg2/hbp2.

F8. PROBE portmap_missing.lean GREEN (0 errors, ~5s; only `declaration uses sorry` warnings). All 16 MISSING B-grade
    statements elaborate against the real API, incl. the target offDiagOpB_mul (verbatim pvmBorelOp_mul shape) and a
    non-vacuity example instantiating it at f=1, g=1_S for an arbitrary BorelPVM.
    PROVED on first try inside the probe (verbatim ports, no sorry): integral_scalarPVMMeasureB_tendsto_of_dominated,
    offDiagIntegralB_tendsto_of_dominated, offDiagOpB_tendsto_weak, offDiagOpB_congr' (subst + offDiagOpB_bound_irrel),
    proj_idemB (= OrthogonalProjection.apply_apply), inner_offDiagOpB_self (modulo offDiagIntegralB_self).
    Still sorry in probe: scalarPVMMeasureB_zero', offDiagIntegralB_self, proj_mul_complB, proj_compl_mulB,
    offDiagOpB_proj_sandwich, offDiagOpB_proj_right_of, offDiagOpB_mul_const_indicator, mulThroughB_all, offDiagOpB_mul.

F9. PROBE portmap_attempt.lean GREEN (~3s): (b) DE-RISKED. Verbatim ports now PROVED with no sorry:
    scalarPVMMeasureB_zero' (from scalarPVMMeasureB_smul_measure E 0 0; simpa), offDiagIntegralB_self
    (uses integral_scalarPVMMeasureB_smul with x-x = 0•x, so no zero-measure lemma needed), proj_mul_complB /
    proj_compl_mulB (proj_inter + proj_congr to ∅ + proj_empty), offDiagOpB_proj_sandwich (inner_map_self_eq_zero
    route; uses (E.proj S hS).self_adjoint, inner_offDiagOpB_self, scalarPVMMeasureB_proj [SIBLING import],
    integral_indicator, ProjectionValuedMeasure.indicator_mul_eq). The proj_right analogue needs from BorelPVM only:
    proj_inter, proj_empty, proj_congr, OrthogonalProjection.self_adjoint/apply_apply -- all present.

F10. PROBE portmap_attempt.lean (415 lines incl. scaffolding) GREEN and SORRY-FREE (~2.5s): the ENTIRE chain ported
    verbatim and closed: offDiagOpB_proj_right_of, offDiagOpB_mul_const_indicator, MulThroughB + mulThroughB_all
    (SimpleFunc.induction), and the target offDiagOpB_mul with the approxBounded sequence (bound Cg, no 2*Cg widening).
    `#print axioms` on offDiagOpB_mul / proj_right_of / mulThroughB_all / offDiagIntegralB_self:
    [propext, Classical.choice, Quot.sound] -> PURE KERNEL. Statement is verbatim pvmBorelOp_mul with offDiagOpB
    (independent Cf Cg Cp), no extra hypotheses. adjoint law NOT needed (generic ContinuousLinearMap.adjoint_inner_left).
    Name-collision grep: all 21 new names have 0 hits tree-wide. BorelGradeCalculus is imported only by PhysProof.lean.
    RISK: scalarPVMMeasureB_proj lives in sibling BoundedBorelIntegration; do NOT copy it under the same name into
    BorelGradeCalculus (PhysProof.lean imports both -> duplicate-declaration error). Import BBI instead (no cycle), or
    inline the 8-line Measure.ext proof as a private/renamed lemma.
