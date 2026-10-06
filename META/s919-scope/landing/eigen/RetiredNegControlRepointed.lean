import PhysProof.Util.AxiomCarriers
import PhysProof.Analysis.Measure.Cylindrical

set_option autoImplicit false

-- Proposed replacement subject for META/sturm-interlace-s906/probe_retired_negcontrol3.lean
-- (whose subject `hermitian_eigenvalues₀_continuous` is retired by the s919 eigen landing).
-- `minlos_extension_axiom` is declared (Cylindrical.lean:425), so this MUST error.
assert_axiom_retired "PhysProof.minlos_extension_axiom"
