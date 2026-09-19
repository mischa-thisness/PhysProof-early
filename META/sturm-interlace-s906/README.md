# Cauchy interlacing (count form) — in-house construction, session 906

Target: retire the private axiom `countEigsBelow_eq_spectrum_count`
(`PhysProof/Foundations/ComputableAnalysis/FiniteDimSpectral.lean:591`) by
building the one piece of mathematics the tree does not have.

The s905 brick `sturm_count_of_unreducedTridiagonal` closes the Sturm count for
UNREDUCED TRIDIAGONAL matrices via the polynomial route (strict interlacing by
IVT). It cannot reach general Hermitian: its interlacing comes from the
three-term recurrence, and general Hermitian eigenvalues are only WEAKLY
interlaced and may repeat.

The missing piece, per the s905 design panel (plan 1, confidence 0.90,
`META/sturm-brick-s905/design-panel.json`): **weak Cauchy interlacing in COUNT
form**, proved directly by an inertia/dimension argument rather than from the
in-house Courant-Fischer file (whose helpers are stated for an abstract Hilbert
space and `LinearMap.IsSymmetric`, while `Matrix.IsHermitian.eigenvalues` goes
through an opaque `Fintype.equivOfCardEq` — the panel priced translation above
the direct proof).

The panel's matrix-route probes did not survive: their `probe_dir` was a tmpfs
scratchpad that no longer exists, and every matrix-route sublemma carries an
empty `probe_output`. So the "180 LOC compiled" figure was a planner estimate
with no artifact. These files are the artifact.

Probes here compile with:

    lake env lean -DmaxHeartbeats=500000 META/sturm-interlace-s906/<file>.lean

(`lake env lean`, not `lake build`: it takes no build lock, so probes run in
parallel, and it loads the whole PhysProof import in ~2s. It ignores lakefile
`leanOptions`, hence the explicit `-DmaxHeartbeats`.)
