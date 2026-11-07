# Fredenhagen 1985 abstract: checkpoint log
Started 2026-11-04. Plan: tan-uniformizer + Hadamard three lines (geometric mean), BorelPVM generator, free-net instance.

## M1 (compiled, pure kernel): FredenhagenCore.lean
collar_decay_geom: F analytic on collarDomain r, bound Cp e^{-mu Im z} above, Cm e^{mu Im z} below => |F 0| <= e^{-mu r} sqrt(Cp Cm).
Route: z = i r tan s on |Re s|<pi/2, weight exp(mu r / cos s), Mathlib Hadamard three lines, a -> pi/2. Replaces Jensen.
Controls: collar_decay_geom_attained (equality on repo's sharp), collar_decay_geom_needs_analyticity.

## M2 (compiled, pure kernel): Fredenhagen.lean
Headline fredenhagen_1985 exact prefactor (A* O)(B O)(A O)(B* O) ^ 1/2, BorelPVM generator; fredenhagen_open (open interval), fredenhagen_centered (centered legs), vector_form (no operators), fredenhagen_1985_selfAdjoint, covariance_eq_zero_of_forall_commute.
Remaining: free-net instance, controls (finite-dim impossibility, negated premises).

## M3 (compiled, pure kernel): FredenhagenFreeNet.lean
free_gappedVacuum (mass 2 pi m, nondegeneracy = zero_energy_eq_rankOne), commutesOnCollar, free_net_fredenhagen, free_net_nonvacuous (every r>0: all premises, covariance nonzero).
Next: FredenhagenControls.lean (two-level: premises force cov=0; negated premises).

## M4 (compiled, pure kernel): FredenhagenControls.lean
twoLevel_gappedVacuum, not_gappedVacuum_mass_two, not_gappedVacuum_wrong_vector, commutation_load_bearing, nondegeneracy_load_bearing, number_commutes, number_nonscalar, twoLevel_premises_force_zero.
Finding: finite-dim control with nonzero covariance is impossible; proved on C^2. General bounded generator version next.

## M5 (compiled, pure kernel): FredenhagenSharp.lean (imports L3_Rate copy, unchanged)
free_not_gappedVacuum_above, support_load_bearing, free_gappedVacuum_iff (GappedVacuum E M vac <-> 0<M<=2 pi m), collar_of_bound.
Added to Fredenhagen.lean: fredenhagen_norms, sqrt_legs_le_norms, sqrt_mul_le_max.
Next: bounded-generator impossibility; net-level transfer with explicit representation.

## M6 (compiled, pure kernel): FredenhagenBounded.lean
bounded_generator_forces_zero: GappedVacuum + E(Ioi M)=0 + commutation on some interval => covariance = 0. Non-vacuity control with nonzero covariance needs an unbounded generator; the finite-dim example suggested in the task cannot exist.

## M7 (compiled, pure kernel): FredenhagenNet.lean
GappedRepresentation (explicit tie net/vacuum/representation), .commutes, .covariance_le, freeRepresentation, two_no_gappedRepresentation (two-point net has none), free_energy_unbounded, twoLevel_energy_bounded.

## M8 (compiled, pure kernel): FredenhagenOperator.lean
gappedVacuum_iff (GappedVacuum <-> real spectrum in {0}∪[m,inf), Omega unique normalized zero eigenvector of T), mem_ker_iff, support_iff, zero_eq_iff, fredenhagen_1985_verbatim.

## M9 (compiled, pure kernel): FredenhagenFinal.lean + all rebuilt via build.sh (build.log)
freeHamiltonian_premises, fredenhagen_1985_nonvacuous, free_net_sharpens_legs, collar_decay_recovered, group_generator_eq. 94 axiom prints, 0 nonstandard. leanchecker per-module replay exit 0 for all ten modules (module-local; imports not re-verified). A single multi-module leanchecker invocation core-dumped; separate invocations pass. Census: closure of fredenhagen_1985 has 14 names from the FreeScalarComplexTimeCorrelation namespace, all generic symbol lemmas, 0 Fock names.
