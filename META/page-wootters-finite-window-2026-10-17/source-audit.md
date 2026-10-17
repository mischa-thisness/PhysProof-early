# Finite phase-window source and model audit

Author: Codex finite clock window worker, 2026-10-17.
Primary: Moreva et al., Time from quantum entanglement: an experimental
illustration, PRA 89, 052122 (2014), DOI 10.1103/PhysRevA.89.052122,
[arXiv 1310.4691v1](https://arxiv.org/html/1310.4691v1).

The science-audit workflow reopened the exact v1 Appendix in this lane and
rehashed the cached primary PDF and text. Fresh identifier resolution is
retained separately. The paragraph after Eq.8 describes random phase-plate-A
values between runs. Eqs.9–10 specify joint detector populations and final
clock conditioning. Eq.11 writes a full-period phase integral; its printed
cosine RHS conflicts with the stated sine integrand at zero delay, as the
predecessor explicitly proves. The corresponding complementary conditional
curves in Eqs.12–13 remain the reference laws.

These source statements do not establish continuous uniform sampling over a
particular finite window. The new interval [a,a+L] is a stipulated ideal-model
extension, with dimensionless phase length L and arbitrary starting phase a.
No distribution of actual experimental plate settings, phase-to-time map,
delay uncertainty, detector correction or measured precision is inferred.

The model reuses the predecessor's ordered sequential instrument and actual
Born masses, whose equality to density-update traces and completeness are
already proved. Initial H selection still has raw probability one half.
All four raw final populations are averaged BEFORE their clock marginal is
used as a denominator. A Fourier identity is derived from the actual joint
formula. Exact cosine integrals give boundary contributions at frequencies
two and four, with no asymptotic or empirical fitting premise.

The triangle bound yields raw-joint error at most 9/(32L), and the clock
marginal error at most 1/(4L), for L>0. Thus L>1 is a sufficient condition for
clock mass at least (L−1)/(4L)>0, and conditioning gives a normalized law.
The derived ratio bound 17/(8(L−1)) is conservative, not claimed sharp. A
positive integer number of complete periods recovers the exact predecessor
law for every starting phase. No unbounded integral is cancelled.

The length-32 example has a nontrivial error certificate and positive clock
mass. A short window [0,pi/4] at zero delay yields a different exact conditional
probability with both clock marginals positive. It falsifies replacing this
window by a complete-period average; it does not diagnose experimental bias
or show a failure of GPPT in its full constrained setting.

Fourteen inherited files preserve all old values and admissions bytewise,
including the historical fidelity/uncertainty provenance, observer labels,
state-identification limits and opaque Wheeler–DeWitt mechanism. No cosmological
or constrained-clock theorem, tomography reconstruction, apparatus calibration,
clean kernel replay, hosted CI, integration or publication is claimed.
