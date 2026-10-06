import PhysProof.Util.AxiomCarriers
import PhysProof.Analysis.Measure.Cylindrical

-- NEGATED CONTROL for `assert_axiom_retired`, REFRESHED s919.
--
-- probe_retired_negcontrol3.lean was pinned to `hermitian_eigenvalues₀_continuous`.
-- Session 919 proved that axiom (Weyl's perturbation inequality, same name and
-- statement), so negcontrol3 now compiles CLEAN: it passes vacuously because its
-- subject no longer exists. That is the second control in this directory to decay
-- the same way (negcontrol2 decayed in s906); both are kept as the record.
--
-- `minlos_extension_axiom` IS declared (Analysis/Measure/Cylindrical.lean) and the
-- s919 soundness sweep classed it CONSISTENT_GENUINE, with a retirement priced in
-- the thousands of lines, so it should outlive the next few sessions. This module
-- is imported here, so the command must ERROR. If this file ever compiles clean,
-- either that axiom was retired (re-point this control at another live one) or the
-- gate has gone blind.
assert_axiom_retired "PhysProof.minlos_extension_axiom"
