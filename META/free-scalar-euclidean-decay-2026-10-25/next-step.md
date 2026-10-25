# Read-only next-step audit: actual complex-time connected correlation

No successor source, claim or compiler has been started. The coordinator has reserved the worker's next slot for independent E8FiniteRoots review. The following is a proposal only, after this fixed submission is reviewed.

A bounded useful successor would construct `FreeScalarComplexTimeCorrelation.lean` on this exact reviewed dependency. Let `E` be the same actual energy PVM, `Δ = 2πm > 0`, `C = id - PΩ`, and set

`k_z(λ) = 1_[Δ,∞)(λ) * exp (I * z * λ)`.

Define `F(u,v,z)` using the existing polarized spectral integral `BorelPVM.offDiagIntegralB E k_z (C u) (C v)`. The target is an actual function, with no analyticity premise. For `Im z ≥ 0` the symbol bound is `exp(-Δ Im z)`. Establish continuity on the closed upper half-plane, complex differentiability on its interior, and the two exact axis identities:

- `F(u,v,t) = ⟨C u, U(t) C v⟩`, where `U(t)` is the public temporal translation already identified with `E.expOp t`.
- `F(u,v,I*τ) = connected m hm u v τ hτ` for `τ≥0`.

Also prove `‖F(u,v,z)‖ ≤ exp(-Δ Im z) * ‖C u‖ * ‖C v‖`. The earned above-threshold action on `C v`, together with `offDiagOpB_proj_right_of`, identifies the truncated symbol with the actual evolution at each axis. This avoids assuming a new support or continuation statement.

Inspected APIs: `BorelGradeCalculus.lean` gives the actual `offDiagOpB_inner`, polarized finite scalar measures, sharp symbol norm bound, multiplication and projection laws. `BorelPVM.lean:386` computes each scalar spectral measure on measurable sets, and its total mass is finite. Mathlib's `Analysis/Calculus/ParametricIntegral.lean:289` provides `hasDerivAt_integral_of_dominated_loc_of_deriv_le`, including complex parameters. Around `z₀` with positive imaginary part, choose a neighborhood with `Im z ≥ Im z₀/2`. On positive λ the derivative has norm `λ exp(-Im z * λ) ≤ 2 / Im z₀`. The derivative bound is constant-integrable against each of the four finite positive measures in the polarization. Closed-half-plane continuity uses dominated convergence with the constant symbol bound one. These are named convergence obligations, not bare integral rewrites.

The present real-test one-particle control gives `F(Ψ,Ψ,0) ≠ 0`, while its imaginary-axis norm strictly drops at every positive time. It supplies a meaningful check on the continuation's normalization and sign. No claim of optimal threshold is needed.

This would supply one analytic ingredient toward spacelike clustering. It does not prove the remaining locality-based gluing across a real interval, a complex-analysis exponential cluster estimate, or the full geometrical reduction of separated regions. It does not discharge the generic Wightman-to-HK reconstruction or gap-transfer axioms, identify the private historical ScalarField representation, or resume paused generic Schwartz OS quotient work.
