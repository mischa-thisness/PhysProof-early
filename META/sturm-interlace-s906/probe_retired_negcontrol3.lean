import PhysProof.Util.AxiomCarriers
import PhysProof.Foundations.ComputableAnalysis.NeuralGapDetection

-- DECAYED s919: `hermitian_eigenvalues₀_continuous` was proved in session 919, so
-- this control now compiles clean (vacuously). Kept as the record; the live
-- replacement is probe_retired_negcontrol4.lean (pinned to `minlos_extension_axiom`).
--
-- NEGATED CONTROL for `assert_axiom_retired`, REFRESHED s906.
--
-- The original control (probe_retired_negcontrol2.lean) used
-- `countEigsBelow_eq_spectrum_count`, which was a live axiom when that probe was
-- written and is a THEOREM by the end of the same session (road-2026-09-19-001
-- unit I7). So that probe no longer demonstrates what it was written to
-- demonstrate: with the axiom gone, it now PASSES — vacuously, and for the very
-- reason the gate's docstring warns about.
--
-- That decay is worth keeping visible rather than editing away: it is a control
-- that stopped controlling because the tree moved under it. This file is the
-- live replacement, pinned to an axiom that is still declared.
--
-- `hermitian_eigenvalues₀_continuous` IS declared (NeuralGapDetection.lean:187),
-- and this module is imported here, so the command must ERROR. If this file ever
-- compiles clean, either that axiom was retired — in which case re-point this
-- control at another live one — or the gate has gone blind.
assert_axiom_retired "hermitian_eigenvalues₀_continuous"
