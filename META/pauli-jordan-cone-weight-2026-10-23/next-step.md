# Read-only successor: initial energy and cone-tip vanishing

A bounded next leaf can now prove the actual initial energy formula

```text
e(0,x) = (2*pi*h(x))^2 / 2.
```

Use `classicalSolution_zero`, `hasDerivAt_classicalSolution_zero`,
`hasDerivAt_energyField_time`, and the spatial-slice derivative bridge. The
initial spatial gradient must be proved zero from the identically zero
initial displacement, rather than assumed.

For T >= 0 and epsilon > 0, if h vanishes on
`closedBall(x0,T+epsilon)`, the submitted initial-support theorem makes the
actual initial localized energy zero. Interval nonincrease plus nonnegativity
then makes its final value zero. If the field at `(T,x0)` were nonzero, positive
mass would make local energy strictly positive there. The actual positive tip
weight and continuity would make its weighted integral strictly positive,
contradicting the zero final value. This uses the same positive-integral API as
the concrete controls and avoids an unproved zero-integral-to-pointwise shortcut.

That argument first gives a positive-radius-margin result. To reach the exact
closed-cone radius T from h vanishing on `closedBall(x0,T)`, apply it at each
s<T with a smaller positive margin, then use the earned time continuity at T.
Handle T=0 from the actual initial displacement. The estimates apply to arbitrary
real Schwartz h, so compact-test density is not a premise at this stage.

Negative-time propagation still needs an actual time-reflection/oddness bridge.
No such time-kernel theorem was found among the current PauliJordan leaves.
`spatialInverseFourier_neg` and the existing shell-measure reflection identity
are promising inputs for a direct conjugation proof, but it is not implemented.
The eventual spacetime distribution and spacelike-correlation applications also
remain separate proof work. No pointwise vanishing or causal support is claimed
by the present submission.
