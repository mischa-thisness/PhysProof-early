# Page–Wootters finite-window protocol audit

Read-only mathematical/source audit. No source edits, builds, lifecycle, claims or Git mutations. This is a conceptual review, not a compiler receipt. Reviewed predecessor d96a5a63cf8f2767d92df261b32d028761e827a5 and the initial successor theory; final bridge and frozen successful source review remain pending.

The predecessor constructs the sequential instrument before assigning joint probabilities. Its initial clock-H selection retains raw mass 1/2. A finite window must average those raw joint and marginal masses before division, retaining that selection factor. Uniform phase over [a,a+L], L>0, is an explicitly supplied model law.

For clock H/system V, m=(1+2cos²δ)/16 and the exact joint mass is m+cos(2φ+2δ)/8+cos(2φ)/8+cos(4φ+2δ)/16. Its primitive is mφ+sin(2φ+2δ)/16+sin(2φ)/16+sin(4φ+2δ)/64. Each sine endpoint difference is at most2, yielding |J_L−m|≤9/(32L), uniformly in a and δ. The other three outcomes have the same absolute bound through sign changes. Clock H has primitive φ/4+sin(2φ+2δ)/8, hence |D_L−1/4|≤1/(4L). Clock V has the opposite oscillatory term and the same bound. Therefore L>1 implies D_L≥(L−1)/(4L)>0; L≥2 implies D_L≥1/8. Positive integer full periods recover the predecessor law exactly for arbitrary starting phase.

The current conservative ratio bound17/(8(L−1)) is valid: |P∞|≤1 and the numerator error is at most17/(32L), divided by the derived denominator lower bound. The optional stronger constant15 follows from P∞≤3/4 but is not necessary for this scope. This is a sufficient long-window condition; it must not be presented as necessary for every finite window.

Populated short-window falsifier: a=δ=0 and L=π/4. The four raw joint averages (HH,HV,VH,VV) are (1/16,3/16+1/(2π),3/16−1/(2π),1/16), all strictly positive because π>3. The clock-H marginal is1/4+1/(2π); the conditional HV probability is (3π+8)/(4π+8)>3/4. This demonstrates finite-window bias with a positive denominator and no discarded final outcomes. The sufficient L>1 theorem does not cover this short window; prove its positivity directly.

Pinned proof route: intervalIntegral.integral_eq_sub_of_hasDerivAt, FundThmCalculus.lean:1149, with continuous integrand intervalIntegrable and explicit sine primitives. Real.abs_sin_le_one bounds boundary terms. Real.pi_gt_three is in Mathlib/Analysis/Real/Pi/Bounds.lean:155. These APIs were inspected; no compilation was attempted.

Primary source: Moreva et al., Time from quantum entanglement: an experimental illustration, arXiv1310.4691v1, https://arxiv.org/html/1310.4691v1, DOI https://doi.org/10.1103/PhysRevA.89.052122. Appendix Eq7–10 averages the post-first-projection state and then forms a joint/marginal ratio. Eq8 describes varying phase plates between runs; Eq11 uses a full phase period. A continuous uniform finite window is a new ideal protocol, not an authenticated description of the experimental sampling. The printed Eq11 cosine/sine inconsistency remains visible in the cached primary text and must stay disclosed. Existing uncertainty, calibration, tomography and constrained-dynamics gaps are unchanged.

Current successor theory conceptual review: PASS. The all-four Fourier signs, initial mass1/2, full-period recovery, error bounds and denominator derivation are sound. This does not attest to final compiled proof terms or apparatus correspondence.
