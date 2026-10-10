# Independent review: hydrogen finite-mass correction

Author: Codex recoil reviewer. Session 936. Written 2026-10-10.
Scope: source inspection, independent algebra and numerical cross-check. No Lean
implementation, kernel replay, global lifecycle or publication was performed by
this reviewer.

The best bounded next step is to prove the effect of the **displayed quadratic
finite-mass correction** on the existing two-transition comparison. It cannot
close the current positive residual: its sign moves the calibrated prediction
downward. A quantitative enclosure should make the residual about 1.067169 GHz,
roughly 5.145 MHz larger than in the one-body Dirac model. These are conclusions
of the explicitly selected correction model; the omitted physical terms remain
an open obligation.

## Source and conventions

[CODATA 2022, III.1.1, Eqs. 28–30](https://arxiv.org/html/2409.03787v1#S3.SS1.SSS1)
uses the dimensionless one-body Dirac energy `f`, total mass `M = m_e + m_p`,
and reduced mass `mu = m_e*m_p/M`. Its displayed hydrogen terms are

```
E = M*c^2 + mu*c^2*(f - 1) - mu^2*c^2/(2*M)*(f - 1)^2
    + (1-delta_l0)/(kappa*(2*l+1)) * alpha^4*mu^3*c^2/(2*n^3*m_p^2)
    + omitted terms.
```

The ellipsis matters. Section III.1.2 separately treats relativistic recoil
starting at order alpha^5. Section III.1 explicitly excludes hyperfine structure.
The source also treats uncertainties correlated across levels; a rectangular
envelope here is a deterministic assumption and supplies no joint confidence
level. This source check supports the model transcription, not a derivation of
Eq. 30 from the repository's radial polynomial equations.

The existing `proton_electron_mass_ratio` record is 1836.152673426 with standard
uncertainty 0.000000032. This agrees with the [NIST CODATA listing](https://physics.nist.gov/cgi-bin/cuu/Value?mpsme%7Csearch_for=ratio).
Reuse that record, rather than introducing a duplicate experiment. It is a
recommended adjusted constant, not a new independent apparatus result.

## Algebra independently derived for this review

Let `x = alpha^2`, `rho = m_p/m_e`, `eta = mu/M = rho/(1+rho)^2`, and
`y = x*eta/2`. The existing theorem `energy_eq_scaledBinding` establishes
`f = 1 - x*b`. Therefore the displayed quadratic mass correction converts the
scaled positive binding from `b` to

```
B(b) = b + y*b^2.
```

The common scale is `mu*c^2*x/h`. This scale can still be eliminated by the
first measured transition, but the level-dependent square cannot. The new proof
should derive this rewrite from a named energy expression rather than inserting
a fitted frequency offset.

For the four existing radial states, write

```
b1 = scaledBinding x 0 1       -- 1S
b2 = scaledBinding x 1 1       -- 2S
p  = scaledBinding x 5 1       -- 6P(1/2)
q  = scaledBinding x 4 2       -- 6P(3/2)
c  = (p + 2*q)/3
v  = 2*(p-q)^2/9
t  = b1-b2
u  = b2-c
Q  = b1^2-b2^2
U  = b2^2-(p^2+2*q^2)/3
R0 = u/t
RM = (u+y*U)/(t+y*Q).
```

Two identities expose the sign without trusting numerical subtraction:

```
(p^2+2*q^2)/3 = c^2+v
RM-R0 = -y*((b1-c)*(b2-c)+v)/(t+y*Q).
```

The second identity requires `t != 0` and `t+y*Q != 0`. Existing exact binding
enclosures establish `b1>b2>c>0`, so both denominators are positive for `y>=0`.
For `y>0`, the ratio difference is strictly negative. This yields a useful
model-exclusion theorem for **every positive mass ratio**, without a narrow
numerical mass envelope. The quantitative theorem can separately use the
recorded mass interval. Positivity and the infinite-nuclear-mass limit `eta=0`
are good regression examples.

The displayed angular term vanishes for both S states. For the 6P centroid,
all factors except `1/kappa` are shared, and

```
(1/3)*(1/1) + (2/3)*(1/(-2)) = 0.
```

Consequently the exact weighted transition contains only the quadratic term
among the displayed non-common mass corrections. This cancellation depends on
the stated 1:2 fine-structure centroid; it does not assert cancellation in an
arbitrary measured hyperfine component or in omitted terms.

## Independent numerical sanity check

A separate Python `decimal` computation with 60-digit precision evaluated the
existing radical expression and the algebra above at the recorded central
values `alpha=0.0072973525643`, `rho=1836.152673426`,
`nu12=2466061413187018 Hz`, and `nu26=730690248610790 Hz`:

| Quantity | Independent central evaluation |
|---|---:|
| `eta` | 0.0005440242903497695615 |
| `y` | 0.00000001448501515678587241 |
| `R0` | 0.29629804946442375442 |
| `RM` | 0.29629804737806409042 |
| `(RM-R0)*nu12` | -5,145,091.0614185 Hz |
| `nu26-R0*nu12` | 1,062,023,996.1943274 Hz |
| `nu26-RM*nu12` | 1,067,169,087.2557460 Hz |

The direct difference and factorized sign identity agreed to approximately
`1.3e-60` in the dimensionless ratio. This is a sanity check only, not an
interval certificate or a proof of physical truncation error. A different
choice of central alpha explains small differences from previous exploratory
numbers; the formal authored envelope remains the comparison domain.

## Acceptance points for the implementation review

1. Keep the added physical premise visible. A theorem deriving consequences of
   the quadratic mass model is honest; calling it a derivation of the full
   two-body spectrum from the one-body radial equations would exceed the proof.
2. Prove the general sign identity and the angular centroid cancellation before
   bounding numbers. These are reusable mathematical content, not measurement
   transcription checks.
3. Preserve exact radial states and positive-scale first-line fit witnesses.
   Exclusion should consume the existing `RegularPolynomialLevel.energy_eq`
   bridge rather than a hypothetical energy formula assumed as a premise.
4. Distinguish an arithmetic enclosure from physical remainder control.
   Tight endpoint proofs do not bound the omitted alpha^5 recoil, radiative,
   nuclear-size, or hyperfine terms. The result does not refute full QED.
5. Compare after recalibrating the common scale with the first transition.
   Subtracting only the raw 2S–6P level correction misses the corresponding
   correction in the 1S–2S denominator and gives the wrong comparison.
6. Reuse the mass-ratio datum. If mapped through a rectangular box, say exactly
   which input intervals are assumed; do not label the resulting width a sigma
   level or claim independence from CODATA's spectroscopy inputs.
7. Retain the existing failed Rydberg and Dirac comparisons. A further failed
   model comparison increases diagnostic depth, not experiment count or
   project-axiom closure coverage.

Inspected implementation anchors: `CoulombDiracQuantization.lean`'s
`polynomial_energy`, `RegularPolynomialLevel.energy_eq`, and
`energy_eq_scaledBinding`; `HydrogenDiracEnclosure.lean`'s binding enclosures,
`transitionRatio_bounds`, and `centroid_scale_cancels`; and
`Hydrogen2026Test.lean`'s `hydrogen_additional_correction_required`,
`hydrogen2026_excludes_radial_model`, and `hydrogen_dirac_model_inhabited`.
