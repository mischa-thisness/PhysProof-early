# Read-only continuation triage: finite clock response

Author: Codex experimental derivation queue worker, 2026-10-17. Independent proposal: Codex metrology-detection worker. Status: analytical/source review only; no new Lean module, build, claim or experimental calibration was performed for this candidate. Recheck current claims and source before implementation.

The proposed dependency is the fixed conditioning submission `859b96dfef81e16890ff3da48723b809daeca0a7`. The reviewed existing source already derives ideal singlet conditioning, unitary dynamics, positive clock normalization, a stationary separable control and loss of contrast when the clock result is forgotten. Do not duplicate those results.

## Smallest substantive next derivation

Proposed paths are `PhysProof/Physics/Quantum/PageWoottersClockPOVM.lean` and `PhysProof/Validation/PageWoottersClockPOVMBridge.lean`. Neither path was claimed during this read-only triage; absence of an overlap now is not a future ownership guarantee.

For finite nonnegative weights w summing to one and phase offsets d, construct actual two-outcome effects E_b(theta) as the weighted sum of the rank-one projectors onto u_b(theta+d_k), using the existing clockKet and orthogonal systemKet. Prove positivity, completeness, and the joint clock/system Born law. Package a `QuantumInfo.Finite.POVM` for each setting theta. This is not a POVM whose outcomes range over all real settings.

The intended derived singlet probability is

    p(H | clock=0, theta) = (1 - C*cos(2*theta) + S*sin(2*theta))/2,
    C = sum_k w_k*cos(2*d_k), S = sum_k w_k*sin(2*d_k).

Derive the clock event probability 1/2 before dividing. For S=0 and C>=0, prove attained extrema (1-C)/2 and (1+C)/2 and hence contrast C. A useful optional bound is C >= 1 - 2*sum_k w_k*d_k^2. Call this a second-moment bound unless centeredness is also supplied.

Populate the model with equal weights at offsets +/-pi/6: E_0(0)=diag(3/4,1/4), a nonprojective effect, with contrast 1/2 and positive event normalization. Then prove a nonidentification control on all four joint outcomes at every real setting: the same law comes from a sharp clock measuring half the singlet density plus half the existing stationary productEigen density. The underlying states differ (HH density entry zero versus 1/8), even though both remain globally stationary. This would go beyond the already formalized flat forgotten-clock control.

Reuse the existing normalized-ket density construction and Mathlib rank-one positivity, scaling and finite sums. Search concrete APIs in the chosen dependency before editing; avoid relying on upstream admitted `pure_inner` or `measureForget_eq_kraus` results. Strict axiom-closure guards and inhabited controls remain required.

## Source defect to preserve, not import as an axiom

Primary source: [Moreva et al., arXiv:1310.4691v1](https://arxiv.org/html/1310.4691v1), Appendix Eqs. 7-13. The reviewer also checked the PDF extraction; root independently read HTML lines 128-139.

Eq. 11's displayed normalized integral is sin(phi+omega*tau)^2*cos(phi)^2 averaged over a full period, but its displayed right side uses (1+2*cos(omega*tau)^2)/8. At tau=0 the integral is 1/8, whereas that right side is 3/8. Direct trigonometric expansion gives (1+2*sin(omega*tau)^2)/8 for the stated P_32 detector pair. Eqs. 12-13 give the complementary conditional pair consistent with that corrected integral. Treat this as a version-specific equation/index inconsistency; derive detector-indexed masses from amplitudes rather than assuming Eq. 11's equality.

The source permits POVM conditioning and motivates normalization of joint detector counts. It does not identify a random setting-offset kernel with its initial-projection, abstract-time-averaged two-time protocol. The finite response kernel must remain an explicit model assumption, with apparatus calibration separate.

## Preserved boundaries

The GPPT estimator, delay and detector calibration, global tomography, opaque Wheeler-DeWitt claim, legacy observer-role reversal and unauthenticated 0.85+/-0.10 and 0.95+/-0.05 uncertainties remain open. Do not change the existing measurements, admissions or historical outcomes. This proposal has not been compiled or proved in Lean and establishes no experimental result.
