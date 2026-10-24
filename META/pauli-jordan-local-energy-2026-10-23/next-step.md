# Read-only successor audit: localized energy

The next bounded ingredient can avoid a new moving-sphere transport theorem.
For a smooth compactly supported spacetime weight phi, prove for the actual
energy and flux:

```text
E_phi(t) = integral_x phi(t,x)*e(t,x)
E_phi'(t) = integral_x (phi_t(t,x)*e(t,x) + grad_x phi(t,x) dot J(t,x)).
```

The hypotheses would concern only the chosen weight's regularity and compact
support, not the solution's equation or conservation. The local identity and
actual smooth energy/flux come from this submitted leaf. Prove all three
products in spatial integration by parts integrable from continuity and compact
support before using the integral identity. For differentiation under the
integral, bound the derivative on a common compact spatial support over a small
closed time interval and use an integrable constant-times-indicator majorant.
A fixed smooth compact spacetime weight supplies this support automatically.

Available current Mathlib APIs inspected:

- `MeasureTheory.integral_mul_fderiv_eq_neg_fderiv_mul_of_integrable`,
  `Mathlib/Analysis/Calculus/LineDeriv/IntegrationByParts.lean:225`. Its three
  integrability assumptions are explicit; it does not justify a bare formal
  integral rewrite.
- `hasDerivAt_integral_of_dominated_loc_of_deriv_le`,
  `Mathlib/Analysis/Calculus/ParametricIntegral.lean:289`. It requires local
  measurability, initial integrability, derivative measurability, an integrable
  local majorant and actual pointwise derivatives.

The norm-flux bound would then yield nonincrease where
`phi_t + norm(grad phi) <= 0` and phi is nonnegative. A genuine shrinking-cone
weight still needs to be constructed and checked. One possible form uses a
smooth nondecreasing cutoff of `(T-t+epsilon)^2 - norm(x-x0)^2`, together with
appropriate time localization. Its derivative inequality, endpoint handling,
initial zero energy and final vanishing conclusion remain separate proof work.
No such weight, integrated identity, monotonicity or finite-propagation theorem
is claimed by the current submission. A globally compact-in-time nonzero weight
cannot satisfy the desired one-sided condition for all times; the condition
must be restricted to the interval where the cutoff is used.
