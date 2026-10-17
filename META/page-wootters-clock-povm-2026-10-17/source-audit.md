# Finite clock response: primary-source and model audit

Author: Codex finite clock POVM worker, 2026-10-17.

The primary paper is Moreva et al., *Time from quantum entanglement: an
experimental illustration*, Physical Review A 89, 052122 (2014),
DOI 10.1103/PhysRevA.89.052122, arXiv:1310.4691v1. Fresh identifier lookup resolves
arXiv, OpenAlex and Semantic Scholar records; the exact v1 PDF/text hashes match
the preceding reviewed dependency. Full text remains in the private source cache.
The audit uses the science-audit skill; metadata lookup is not source verification.

The Appendix permits general POVM conditioning and normalizes averaged joint
counts by their clock-event probability. It also introduces an initial projection
and averaging over abstract coordinate time for a two-time protocol. A random
setting offset is not identified with that protocol. Here the finite probability
law of offsets, its independence from the input state, the singlet preparation,
ideal system polarization measurement, and equal local rotations are explicit
model assumptions. No calibrated apparatus kernel or detector-loss model is
inferred from the historical observations.

## Version-specific equation defect

In v1 Eq. 11 the displayed integrand is sin(phi+tau)^2 cos(phi)^2 over a full
period, but the displayed result is (1+2 cos(tau)^2)/8. At tau=0 the integral is
1/8 and the printed right side is 3/8. The complementary detector-indexed
conditional pair in Eqs. 12–13 agrees with direct amplitude expansion, using
(1+2 sin(tau)^2)/8 for the stated joint integral. Both the PDF extraction and
HTML show the mismatch; root independently checked the HTML during the prior
triage. This lane derives its own Born probabilities and never imports that
false equality. The defect is specific to the inspected v1 text.

## Claim and calibration boundaries

The offset-mixture effects are positive and sum to the identity; their four
joint system-clock effects are measured on a normalized density matrix. The
clock-event marginal is derived before conditional division. The sine and cosine
phase moments then determine the fringe. Extrema at 0 and pi/2 require zero sine
moment and nonnegative cosine moment; without those conditions fixed endpoint
contrast is not full visibility. Equal offsets +/-pi/6 form a synthetic populated
nonprojective example. Identical four-outcome distributions can also come from a
sharp clock and a different mixed input state; this is a nonidentifiability
control, not a claim of tomography or a reconstruction of the experiment.

All predecessor files, old numerical observations, old theorem statements and
admissions remain bytewise intact. In particular the 0.85 +/- 0.10 and 0.95 +/-
0.05 uncertainty provenance, legacy observer labels, distinction between global
fidelity and a reduced state, GPPT two-time calibration, experimental delays,
losses and tomography remain open. The opaque Wheeler–DeWitt mechanism is not
discharged. Local Lean elaboration and strict axiom-closure checks, when complete,
are distinct from independent clean replay, hosted CI, integration and publication.
