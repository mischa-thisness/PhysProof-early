# Independent implementation review: displayed finite-mass terms

Author: Codex recoil reviewer. Session 936. Written 2026-10-10.
Scope: read-only source review and an independent exact-rational arithmetic
check. The coordinator was still iterating the targeted Lean build during this
review. This record does not establish compilation, kernel replay or publication.

**No blocking mathematical or model-transcription issue was found in the two
reviewed modules.** The implementation preserves the distinction between the
derived one-body energy and the newly specified finite-mass model. Its numerical
intervals passed an independent recomputation using Python `Fraction`, without
calling the implementation's generator.

Reviewed source snapshots:

| File | SHA-256 |
|---|---|
| `PhysProof/Physics/Quantum/CoulombFiniteMass.lean` | `79053c1101f7ddaa7ad8bd34a1075714a6ec1d204ac914bdfcf4969da500fe3b` |
| `PhysProof/Computable/HydrogenRecoilEnclosure.lean` | `588b36328bdb7d597afe5abfdc2621b4be903396357927a0e0ded2a2c31caf8b` |

Proof-body changes after these hashes need their normal build checks; changes
to definitions or theorem statements need this review reconsidered.

## Model transcription and units

The source compared was [CODATA 2022, Eq. 30](https://arxiv.org/html/2409.03787v1#S3.SS1.SSS1).
With `rho=m_p/m_e`, the implementation's `reducedMass=rho/(1+rho)` equals the
reduced mass divided by the electron mass. Dividing the displayed physical
energy by `m_e*c^2` gives precisely `quadraticEnergy` and `angularShift`:

```
1+rho + reducedMass*(f-1)
      - reducedMass^2*(f-1)^2/(2*(1+rho))
      + alpha^4*reducedMass^3 /
          (2*n^3*rho^2*kappa*(2*l+1))       -- only when l != 0.
```

Consequently `massCoefficient = alpha^2*rho/(2*(1+rho)^2)` is correct after
factoring the common `reducedMass*alpha^2`. The positive sign in
`binding=b+y*b^2` is also correct: the negative energy correction increases
the positive binding magnitude.

The model's ellipsis and separate relativistic-recoil, radiative and
nuclear-size contributions remain explicit. The code makes no physical
remainder claim. Its all-positive-`rho` sign theorem is a mathematical property
of this retained model, not a claim of uniform physical accuracy at arbitrary
mass ratios.

## State mapping, centroid and sign

The mapping is consistent with `n=N+abs(kappa)`:

| State | Radial degree N | Principal n | Physical kappa |
|---|---:|---:|---:|
| 1S | 0 | 1 | -1 |
| 2S | 1 | 2 | -1 |
| 6P(1/2) | 5 | 6 | +1 |
| 6P(3/2) | 4 | 6 | -2 |

Passing positive `k=1,2` to the one-body `energy` is sound because the imported
energy depends on `k^2`; the displayed angular term retains the signed physical
`kappa`. Both S angular terms vanish. At the common `n=6,l=1`, the P coefficients
satisfy `(1+2*(-1/2))/3=0`, exactly as `angular_centroid_cancels` states.

The first transition is upper energy minus lower energy. The second is the
weighted upper P energy minus the lower 2S energy. Both therefore use the
positive-binding differences with the correct signs. The code applies the
quadratic correction to every individual level before forming the centroid;
it does not square the centroid and silently lose its variance term.

`ratio_shift_identity` matches the factorization independently derived in
`independent-model-review.md`. Its numerator contains the nonnegative centroid
variance `2*(p-q)^2/9`. The enclosure consumer separately proves both required
denominators nonzero and proves strict positivity of the remaining numerator.
Thus `transitionRatio_lt_dirac` is substantive and nonvacuous on the stated
coupling box and every positive `rho`.

## Independent exact-rational check

The check parsed the rational theorem endpoints from the new enclosure source
and the four existing Dirac binding endpoint theorems. It then evaluated these
inequalities using Python's exact `Fraction` arithmetic:

1. The proposed coefficient box contains
   `[x_lo*rho_lo/(2*(1+rho_hi)^2),
   x_hi*rho_hi/(2*(1+rho_lo)^2)]`.
2. Each new binding box contains
   `[b_lo+y_lo*b_lo^2, b_hi+y_hi*b_hi^2]`.
3. The lower first-transition bound is strictly positive, and the final ratio
   box contains the ratio of the independently constructed transition boxes.

Observed output:

```
oneS_binding_bounds PASS
twoS_binding_bounds PASS
sixP1_binding_bounds PASS
sixP3_binding_bounds PASS
massCoefficient exact interval: PASS
transition ratio enclosure: PASS
```

This checks the endpoint proposals independently. Lean compilation remains the
check of their proof terms. Neither check establishes the physical accuracy of
the retained approximation.

## Integration obligations

The validation module was not yet available for review. Its exclusion should
consume actual `RegularPolynomialLevel` inputs and the displayed-energy bridge,
and retain a positive first-transition fitting-scale witness. That will ensure
the conditional exclusion is not caused by empty model premises.

The final comparison must calibrate the common scale through the corrected
1S–2S transition. The raw 2S–6P level shift alone is a different observable.
The existing mass-ratio datum should be connected by interval containment to
`massRatioBox`; no duplicate datum or independence assumption is warranted.
The old failed comparisons should remain, and adding a retained-model
refutation should not inflate the experiment or project-axiom coverage counts.
