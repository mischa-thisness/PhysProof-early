# Read-only successor scope

A concrete shrinking-cone weight is now the next useful ingredient. For T >= 0
and epsilon > 0, consider

```text
phi(s,y) = beta(s) * smoothTransition((T-s+epsilon)^2 - norm(y-x0)^2),
```

where beta is smooth, compactly supported in time and equal to one on a
neighborhood of [0,T]. Prove compact spacetime support and smoothness, with
`phi_t + norm(grad phi) <= 0` only for s in [0,T]. On the transition support,
nonnegativity of its argument bounds norm(y-x0) by T-s+epsilon. The actual norm
flux bound would then turn the submitted weighted identity into nonincrease
of E_phi on that interval. No globally compact-time monotonicity is proposed.

Inspected current Mathlib APIs:

- `Real.smoothTransition`: zero on nonpositive inputs, positive on positive
  inputs, smooth and monotone in
  `Mathlib/Analysis/SpecialFunctions/SmoothTransition.lean`.
- `Monotone.deriv_nonneg`,
  `Mathlib/Analysis/Calculus/Deriv/Slope.lean:191`.
- `antitoneOn_of_deriv_nonpos`,
  `Mathlib/Analysis/Calculus/Deriv/MeanValue.lean:478`.

The starting energy must be computed from the actual initial data, including
zero spatial gradient of u(0,.) and u_t(0,x)=2*pi*h(x). If h vanishes on the
initial weighted spatial ball, that gives E_phi(0)=0. Nonnegativity and the
interval estimate would force zero weighted energy at T; positivity of the
weight at the cone tip and positive mass then force u(T,x0)=0.

These steps are not yet implemented. They require explicit derivative formulas
for the weight, compact support with time localization, the flux pairing norm
bound, initial-energy calculation, and the zero-integral-to-pointwise argument.
Because the submitted weighted identity holds for arbitrary real Schwartz h,
this route may avoid a separate compact-test-density step at the classical
finite-propagation stage. The final time-slicing and spacelike-correlation
application must still be proved with the precise boundary behavior.
