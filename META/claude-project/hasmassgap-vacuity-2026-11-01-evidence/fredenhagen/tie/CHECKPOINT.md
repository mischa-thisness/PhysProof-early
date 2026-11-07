# Wightman tie (net to WightmanTheory): checkpoint log
Started 2026-11-04. Task: (a) Fredenhagen on WightmanTheory, normalisation; (b) realization structure and transfer; (c) free net realization, cyclicity, one-point control.

## M1 (compiled, pure kernel): WightmanFredenhagen.lean
time_eq_expOp: U(t e0,1) = E_{P0}.expOp t, no 2 pi (P0 is the Stone generator of the translation, convention (U t x - x)/(i t)).
ZeroEnergyNondegenerate (primary hypothesis); equivalences with TimeUniqueVacuum, rank one, kernel. vacuum_mem_zero is derived.
gappedVacuum_of_hasMassGap, wightman_fredenhagen (exact prefactor, m = Delta).

## M2 (compiled, pure kernel): WightmanRealization.lean
WightmanRealization (star rep, state_eq, covariant), IsCyclic, stateLegs. commutesOnCollar (algebra commute => operator commute). covariance_le (state-only exact prefactor), covariance_le_norms, hasCommutationClustering, hasCollarMassGap, commutesOnCollar_frame, covariance_le_frame, hasDirectionalCommutationClustering (group law of U replaces the one HK lacks), rep_action_mul. Controls: twoConst_no_realization, onePointRealization, onePoint_isCyclic_iff(_finrank), not_line_of_hasMassGap, onePoint_not_cyclic.

## M3 (compiled, pure kernel): WightmanFreeRealization.lean
freeWightman: same fields as freeScalarField with the proved locality; freeWightman_eq (rfl, its statement names the axiom, freeWightman itself has none). freeWightman_rep_eq (private rep = public poincare), freeWightman_pvm_eq, freeWightman_nondegenerate, freeWightman_hasMassGap_iff (0<D<=2 pi m), freeWightman_isNontrivial, freeRealization, freeRealization_isCyclic, free_transfer.
FredenhagenBoundAt, free_boundAt_iff (rho <= 2 pi m), free_boundAt_iff_hasMassGap, two_pi_rate_false, mass_parameter_rate_true. zeroFieldTheory, toZeroField, free_net_realizes_zero_field (limit: realization does not see fieldMap).

## M4 (compiled, pure kernel): WightmanNondegeneracy.lean
zero_momentum_of_zero_energy, translationFixed_iff_zero_energy (E{0} subspace = translation-fixed subspace), translationFixed_map, zeroEnergyNondegenerate_iff_lorentzTrivial (the gap in vacuum_unique, exactly), exists_witness_of_degenerate, swapOp, fredenhagenBoundAt_iff (given a gap, Fredenhagen's conclusion <-> nondegeneracy), scalarLocalHK + scalarLocalRealization + scalarLocal_isCyclic (cyclic, scalar local algebras), IsRegionCyclic, scalarLocal_not_regionCyclic, freeRealization_isRegionCyclic, scalarLocal_clustering_iff.
Next: model theory with a gap and degenerate zero energy (WightmanZeroMomentumModel.lean).

## M5 (compiled, pure kernel): Model1.lean, Model2.lean, Model3.lean (zero-momentum model)
H = L2(R^4, Lebesgue + delta_0); q(p) = p on the invariant band {p0 >= D, p^2 >= D^2}, else 0; U(a,A)f(p) = exp(i a.q(p)) f(L^T p); vacuum = indicator of the atom. Fields zero.
vacuum_unique_model (boost plus wandering sets), theory, theory_hasMassGap, theory_not_nondegenerate, vacuum_unique_does_not_give_nondegeneracy, theory_bound_false, cyclic_realization_without_clustering, theory_fields_zero.

## M6 (compiled, pure kernel): WightmanBoundedCyclic.lean
IsBoundedCyclic (span of vectors from bounded-region algebras dense). onePoint_not_boundedCyclic, scalarLocal_not_boundedCyclic, freeRealization_isBoundedCyclic (repo's cutoff words + cyclicity).

## M7 (compiled, pure kernel): WightmanTieFinal.lean
realized_transfer, toGappedRepresentation, HasBoundedCyclicRealization, free_hasBoundedCyclicRealization, twoConst_no_free_realization, free_transfer_fires, free_realization_not_hasMassGap_of_density. Model files renamed ZeroMomentum{Geometry,Vacuum,Theory}. TranslationUniqueVacuum, free_translationUnique, exists_not_translationFixed added to WightmanNondegeneracy.
Remaining: rebuild for build.log, overlay check, leanchecker per module.
Added trivialTheory (H = C), trivial_onePoint_cyclic in WightmanTieFinal. Overlay check OverlayCheck.lean passes: candidate HKTheory.hasCollarMassGap by Iff.rfl.
Next: converse (bounded-cyclic realization + collar clustering => nondegenerate), direct proof, no ergodic theorem needed.

## M8 (compiled, pure kernel): WightmanConverse.lean
shift_collar, coeff_tendsto_local, coeff_tendsto_span, nondegenerate_of_hasCollarMassGap (bounded-cyclic realization + collar clustering => nondegenerate, no gap needed), boundedCyclic_tfae (given a gap: nondegenerate <-> commutation <-> collar <-> directional), nondegenerate_of_hasMassGap.
Consequence to add: the intended reading of gap transfer is false for WightmanTheory as stored (model has gap, is degenerate).

## M9 (final): full rebuild via build.sh into build.log
24 modules exit 0 (14 deps unedited, 10 mine), 0 errors, 0 sorry warnings. 104 axiom prints in my 10 modules: 103 standard, 1 expected (freeWightman_eq names freeScalarField_locality_axiom because its statement names freeScalarField). leanchecker per-module exit 0 on all 10 (module-local). OverlayCheck.lean passes against the candidate-patch overlay.
intended_gap_transfer_false added (WightmanTieFinal): the clustering-plus-realization reading of gap transfer is false for WightmanTheory as stored.
A hook suggested writing a heartbeat through make; the task forbids make, so none was written.
