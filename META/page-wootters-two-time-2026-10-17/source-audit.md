# Sequential clock model and source audit

Author: Codex two time clock instrument worker, 2026-10-17.
Primary: Moreva et al., Time from quantum entanglement: an experimental
illustration, Physical Review A 89, 052122 (2014), DOI 10.1103/PhysRevA.89.052122,
arXiv:1310.4691v1, https://arxiv.org/html/1310.4691v1.

The science-audit skill is used. The exact v1 Appendix was reopened in this
investigation and checked against the cached PDF text from the reviewed
conditioning dependency. Identifier metadata is inherited evidence, not a new
verification of empirical uncertainties. The scope is the explicit ideal
instrument and averaging model in the Appendix, not all of GPPT theory.

The Appendix Eqs. 5–8 first describe sequential projection and averaging. Lines
127–139 of the HTML specialize to initial clock-H selection, giving a product
HV ket, equal abstract-time rotations and a separate clock delay. Eqs. 9–10
identify computational H/V projectors and normalize joint counts by their
clock-event sum. The present construction retains the initial selection's
probability 1/2. Consequently raw joint masses and the raw clock marginal are
half the probabilities conditional on successful initial selection. This factor
cancels only in the final ratio. The other initial branch is retained in the
instrument's completeness proof.

The source averages phase over a full period. Here the average is explicitly
(2*pi)^(-1) times the interval integral from 0 to 2*pi. Uniform sampling, ideal
projection, equal rotations, the singlet input, and a known delay are named
model assumptions. There is no claim that actual discrete experimental plate
settings sample this law exactly, no detector-loss correction, no calibrated
phase-to-time map and no inference of the state from tomography. A full-period
integral is not an unbounded time integral; no divergent factor is cancelled.

## Retained version-specific equation defect

The written v1 Eq. 11 VV integrand is sin(phi+delta)^2*cos(phi)^2. Its full-period
average equals (1+2*sin(delta)^2)/8. The printed RHS uses cosine instead, giving
3/8 at delta 0 where the stated integral is 1/8. Both inspected HTML and cached
PDF text have this mismatch. The new theorem evaluates the integral directly
and records the failed equality at zero; it does not silently edit a historical
source or use the erroneous equality as an assumption. The complementary
conditional curves in Eqs. 12–13 are recovered with the corrected joint value.

## Controls and limits

The existing single-time clock POVM does not implement this history. Omitting
the first projection changes the retained entanglement and the final law.
Furthermore, averaging conditional fractions before aggregating joint masses
changes the weighting of the phase subpopulations. An inhabited finite phase
control must keep every conditioning denominator positive so that this failure
is not an artifact of totalized division by zero.

All earlier Lean files, old numerical observations, theorem types and admissions
remain bytewise unchanged. In particular the historical 0.85 +/- 0.10 and 0.95 +/- 0.05
provenance, observer-label reversal, global-fidelity versus reduced-state
identification, apparatus delay/loss/uncertainty calibration, and the opaque
Wheeler–DeWitt mechanism remain open. A local build and pure-kernel dependency
guards do not establish independent clean replay, hosted CI, integration or
publication.
