# Hydrogen corrections selected by experiment

The two stored hydrogen intervals demand a correction combination of
5.385444266148 GHz, with deterministic radius 483.259259 Hz. The one-body
Coulomb–Dirac model supplies 4.323419–4.323422 GHz on the chosen coupling envelope.
After calibrating its common scale to the 1S–2S interval, another
1.062022–1.062026 GHz is still required. The latter is an experimentally imposed
budget for additional effects, not a fitted prediction or an isolated Lamb shift.
The numerical statements are proved in `Hydrogen2026Test.lean`.

## Measurements and conventions

The 2026 centroid is 730690248610790(480) Hz. Its 6P fine-structure components
have weights 1/3 and 2/3 **after** hyperfine corrections, including the specified
off-diagonal terms; applying these corrections again would double count them.
The paper itself pairs its result with Parthey 2011. This repository deliberately
retains its already encoded Matveev 2013 datum instead.
[Maisenbacher et al., Table 1 and Methods Eqs. 13–17](https://arxiv.org/html/2602.14980v1).

Matveev's 2466061413187018(11) Hz is the hyperfine centroid inferred from the
F=1 to F=1 component, not the uncorrected component frequency. This is stated
immediately after Eq. 1 in the published paper. The journal endpoint was
unavailable during this check; the author-uploaded full paper was inspected.
[Published DOI](https://doi.org/10.1103/PhysRevLett.110.230801),
[author-uploaded paper](https://www.researchgate.net/publication/258085880_Precision_Measurement_of_the_Hydrogen_1S-2S_Frequency_via_a_920-km_Fiber_Link).

Uncertainties remain externally encoded quantities. Taking the rectangular
product of the intervals and propagating it deterministically assigns no joint
confidence level and assumes no covariance matrix.

## Derivation and its boundary

Set rest energy, c and hbar to one. For potential -a/r, factor radial components
as r^gamma exp(-lambda r) times polynomials p and q. The model equations are

    r p' + (gamma+kappa)p - lambda r p - (E+1)r q - a q = 0
    r q' + (gamma-kappa)q - lambda r q + (E-1)r p + a p = 0.

These conventions agree with the separated equations in
[Ciftci, Hall and Saad, PRA 72, 022101 (2005), Eqs. 2.4–2.10](https://arxiv.org/pdf/math-ph/0505069).
Our Lean proof extracts polynomial coefficients: termination at degree N gives
E²+lambda²=1 and aE=lambda(N+gamma); the nonzero constant coefficient gives
gamma²=kappa²-a². Positivity selects

    d = N + sqrt(kappa²-a²),   E = d / sqrt(d²+a²).

These are consequences of explicit coupled equations, not an assumed energy
formula or a correction fitted to spectroscopy. The construction uses degrees
0, 1, 5 and 4 with kappa -1, -1, +1 and -2 for 1S, 2S, 6P(1/2) and 6P(3/2).
The companion witness module constructs nonzero finite solutions of those
equations. This finite polynomial result does not establish self-adjointness,
angular separation, wavefunction normalization or completeness of the full
operator spectrum. The positive exponent and decay rate are explicit premises.

## Numerical certification

With x=a², define s=sqrt(d²+x) and b=1/[s(s+d)]. Rationalization gives
E=1-xb exactly. Cancelling x and the common mass scale before division gives

    rho = [b(2S) - (b(6P1/2)+2b(6P3/2))/3] / [b(1S)-b(2S)].

The denominator is proved positive. Integer square roots propose 24-decimal
rational enclosures; Lean checks each endpoint by exact squaring, then proves
monotonic product and quotient bounds. The generator is an untrusted proposer,
not part of the proof's trusted computing base. Its `--check` mode verifies that
the stored certificates match the reproducible proposals.

The authored squared-coupling envelope is [0.0000532513540,0.0000532513549].
It contains the squares of alpha values in [0.00729735255,0.00729735259]; the stored CODATA inverse-alpha
interval is separately proved to map inside it. The wider envelope also allows
for the discrepant rubidium and cesium recoil determinations. It is not a
published confidence interval. CODATA is an adjusted collection of constants,
and recoil determinations use auxiliary inputs; full statistical independence
from every hydrogen-related input is not asserted.
[CODATA 2022](https://arxiv.org/html/2409.03787v1),
[Morel et al., rubidium 2020](https://doi.org/10.1038/s41586-020-2964-7),
[Parker et al., cesium 2018](https://arxiv.org/abs/1812.04130).

On the complete input envelope, the proved ratio is
[0.29629804946397,0.29629804946488]. This controls numerical evaluation and
parameter variation of the **entire one-body formula**. No Taylor terms are
discarded. It does not bound physical effects absent from that formula.

## What the failed comparison requires next

A common reduced-mass substitution cancels from the ratio. True two-body recoil
does more than that: CODATA Eqs. 28–30 distinguish the one-body spectrum from
additional finite-mass terms. Therefore the positive remaining budget includes
radiative, recoil, finite-size and any still-relevant convention corrections.
Calling all of it a measured Lamb shift would overstate this result.
[CODATA 2022, bound-state theory](https://arxiv.org/html/2409.03787v1).

The next physical theorem must predict those state-dependent contributions with
controlled remainder and a defensible joint measurement model. A free parameter
chosen to equal this budget would be calibration. It would add no successful
prediction. The prior failed Rydberg comparison remains in the registry, and
the new Dirac-only failure is added alongside it. No new experiment is counted
for either the derived residual or the repeated use of these two observations.
