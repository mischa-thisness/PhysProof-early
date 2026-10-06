import PhysProof.Validation.QuantumSpeedLimitDatumTest
import PhysProof.Wheeler.Thermodynamics

set_option autoImplicit false

/-! s919 margolus-levitin repair: `#print axioms` closures BEFORE the repair, measured against
the built oleans of HEAD (and, run through `overlay-compile.sh`, AFTER it). -/

#print axioms PhysProof.Axioms.piHbarHalfJouleSeconds
#print axioms PhysProof.Axioms.margolus_levitin_bare_positivity_yields_false
#print axioms PhysProof.Axioms.margolus_levitin_action_lower_bound_axiom
#print axioms PhysProof.InformationThermodynamics.margolus_levitin_action_lower_bound
#print axioms PhysProof.InformationThermodynamics.piHbarHalfJouleSeconds_pos
#print axioms PhysProof.InformationThermodynamics.orthogonalizingEvolution_action_pos
#print axioms PhysProof.InformationThermodynamics.orthogonalizingEvolution_action_pos_threshold
#print axioms PhysProof.InformationThermodynamics.margolus_levitin_threshold_above_one
#print axioms PhysProof.InformationThermodynamics.lloyd_ceiling_from_margolus_levitin_rational
#print axioms PhysProof.ml_axiom_predicts_action_datum_in_Ici
#print axioms PhysProof.ml_falsified_by_sub_threshold_datum
#print axioms PhysProof.Wheeler.wheeler_finite_energy_bounds_orthogonalization_time
#print axioms PhysProof.Wheeler.wheeler_orthogonalization_time_pos
#print PhysProof.Axioms.piHbarHalfJouleSeconds
