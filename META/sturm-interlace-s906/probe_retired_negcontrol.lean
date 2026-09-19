import PhysProof.Util.AxiomCarriers
import PhysProof.Axioms.MathLibDebt

-- NEGATED CONTROL for `assert_axiom_retired` (s906).
-- The command must FAIL when an axiom matching the pattern IS declared.
-- `spectral_theorem_axiom` was deleted in s726, so it must PASS on that name,
-- and must FAIL on a name that is live today.
assert_axiom_retired "spectral_theorem_axiom"

-- This one is LIVE (150 axioms in the tree; this is one of them).
-- The command is expected to ERROR here. If this file compiles clean, the
-- gate cannot fail and is worthless.
assert_axiom_retired "countEigsBelow_eq_spectrum_count"
