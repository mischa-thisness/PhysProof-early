# Read-only successor: testwise causal support and spacelike correlation

A bounded new leaf can prove the actual spatial kernel vanishes on tests zero
on its causal ball:

```lean
theorem timeKernel_eq_zero_of_closedBall (m : ℝ) (hm : 0 < m)
    (t : ℝ) (h : SpatialSchwartz)
    (hzero : ∀ y ∈ Metric.closedBall (0 : Momentum) |t|, h y = 0) :
    timeKernel m hm t h = 0
```

The exact reflection bridge is important. Apply classical finite propagation
at center zero to `reflectedTranslation 0 h`; its data are `h(-y)`, still zero
on the same closed ball. Then
`classicalSolution_eq_timeKernel` evaluates the double reflected translation,
which equals h pointwise by `reflectedTranslation_apply` and double negation.
No time-kernel parity in space need be assumed.

For an arbitrary real four-dimensional Schwartz test f, the proposed actual
causal-support statement is:

```lean
theorem distribution_eq_zero_of_spacelike (m : ℝ) (hm : 0 < m)
    (f : SchwartzSpace4)
    (hspace : ∀ z : Position, f z ≠ 0 →
      lorentzInner (WithLp.ofLp z) (WithLp.ofLp z) > 0) :
    distribution m hm f = 0
```

At each real time t, `spatialSlice f t y` is
`f (massShellCoordinates.symm (t,y))`. For norm y <= |t| the Lorentz square is
`norm y^2 - t^2 <= 0`, so hspace forces that slice to vanish on its closed ball.
The actual time-kernel theorem then applies to every t. The existing
`distribution_eq_integral_timeKernel` already supplies the arbitrary-Schwartz
integrability/Fubini bridge, and the resulting integral is pointwise zero.
This avoids a compact-test density or tail premise and requires only a small
coordinate calculation for the actual Lorentz convention.

Applying this theorem to `correlation f g`, using the already proved
`correlation_spacelike`, and then `distribution_correlation`, gives the exact
imaginary mass-shell inner-product vanishing for the original spacelike
separation hypothesis. This is the analytical consequence needed for locality.
An inline nonzero spacelike Schwartz bump would control the support statement
if it remains within the bounded leaf.

No successor code or claim is part of this submission. In particular,
`PauliJordan.lean` imports ScalarField, while ScalarField contains the original
locality axiom. Actual retirement therefore needs a separately reviewed
acyclic extraction/assembly and foreign-owner coordination. ScalarField's
submitted upgrade claim must be preserved; no lease-age inference or old-leaf
edit is authorized by this construction handoff.
