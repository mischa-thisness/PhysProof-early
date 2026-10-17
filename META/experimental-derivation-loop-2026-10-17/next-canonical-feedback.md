# Next-lane statement audit — 2026-10-17

Independent read-only review found a substantive gap at pinned base
`5dd1fec875bca46e4a78c1936f4999d69168072e`: InformationEngineTest's lines 394 onward
derive a numerical log-two ceiling but explicitly retain the feedback-work
inequality as a cited premise. This candidate is not yet claimed or proved.

Proposed source: `PhysProof/Foundations/InformationThermodynamics/CanonicalFeedback.lean`,
plus an additive InformationEngineTest bridge and its own evidence directory.
Recheck architecture, existing declarations and ownership before selecting it.

## Proposed finite model

For finite nonempty X, finite measurement outcomes M and beta > 0, define

    Z(E) = sum_x exp(-beta E(x)),     F(E) = -log(Z(E))/beta
    p0(x) = exp(-beta E0(x))/Z(E0)
    d(m,x) = p0(x) K(m|x),           r(m) = sum_x d(m,x)
    W(m,x) = Em(fm(x)) - E0(x),      DeltaF(m) = F(Em) - F(E0)
    R(m,x) = r(m) qm(fm(x)).

K is a normalized channel; each fm is a permutation; qm is the terminal Gibbs
reference, not an assumed actual equilibrated final law. Derive normalization of
R by bijectivity, absolute continuity, and the exact identity

    KL(d || R) = mutualInfo(d) + beta * (E_d W - E_r DeltaF).

KL nonnegativity then gives the work bound. Cyclic Hamiltonians and binary
outcomes specialize it to extracted work at most log(2)/beta. Keep the
outcome-dependent free-energy change inside its average.

This is a finite adaptation of the ideal nondisturbing measurement and
volume-preserving dynamics setup in
[Sagawa 2011, sections II–III](https://arxiv.org/html/1105.5888), equations 3–20.
The source's fluctuation-equality derivation explicitly requires nonzero channel
likelihoods. The proposed KL inequality can allow zero likelihoods; it must not
silently inherit the stronger equality. Controller energy costs and apparatus
calibration remain outside this model.

## Reusable declarations checked by the reviewer

- `Bayes.mixJoint`, `Bayes.snd_mixJoint` in
  `PhysProof/Foundations/InformationTheory/BayesMixture.lean` near line 237.
- `klDivD_nonneg_of_absolutelyContinuous`, `mutualInfo_eq_klDivD_prod`,
  `mutualInfo_le_H_left` in the adjacent JointDistribution module, near lines
  224, 244 and 304.
- `H_le_log_card` in ShannonEntropy near line 199.
- `Bayes.expected_bayesSurprise_eq_mutualInfo` near line 489 is an alternate
  posterior route, though the normalized joint R avoids that infrastructure.
- Mathlib's `Real.log_exp`, `Real.log_div`, `Real.exp_log`, `Equiv.sum_comp` and
  `Fintype.sum_equiv` are available in the pinned dependency source.

## Controls to prove with the model

Use beta=1 and energies (0,log3), giving canonical probabilities (3/4,1/4).
Perfect measurement followed by a swap only on the excited outcome extracts
log3/4 > 0 and acquires nonzero binary information. Identity feedback with no
measurement gives zero work and information. An illegal constant reset with no
measurement would claim positive extraction at zero information: this is the
control for the lost permutation premise. The perfect-measurement model's
exponential average is 3/4, so it also controls the missing full-support condition
in a proposed Jarzynski equality. These are proposed exact checks, not completed
Lean theorems in this receipt.

Preserve the existing Toyabe efficiency-versus-work admission and all recorded
data. A new binary work bound cannot repair a mismatched experimental quantity.
The next worker should retain the measurement value and source issue unless a
separately scoped, source-backed correction is explicitly selected.

Reviewer: Codex FQHE worker, read-only feasibility audit. Root separately read
the primary Sagawa setup and support condition. No proof, build, claim or
experimental authentication is asserted for this candidate.
