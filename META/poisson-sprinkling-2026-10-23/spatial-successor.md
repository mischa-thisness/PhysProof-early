# Next construction: finite spatial Poisson sampling

This is an API and proof plan from local Mathlib source inspection, not a
compiled theorem or an implementation receipt. The integrator authorized a
separate successor task after the count-law module is validated and submitted.

For a measurable space `X` and a probability measure `μ : Measure X`, use

```lean
Ω := ℕ × (ℕ → X)
P := (ProbabilityTheory.poissonMeasure r).prod
  (Measure.infinitePi (fun _ : ℕ => μ))
```

The first coordinate samples the number of retained points; the second samples
an independent sequence of positions. The random configuration retains its
first `N` positions. This is a concrete stochastic construction; the desired
expected count is not a structure field.

For measurable `A : Set X`, define the real count by the finite sum
`∑ i ∈ Finset.range ω.1, A.indicator (fun _ => (1 : ℝ)) (ω.2 i)`.
The target is

```lean
Integrable (countIn A) P
(∫ ω, countIn A ω ∂P) = (r : ℝ) * μ.real A
```

The independently constructed product law supplies iid placements, not merely
an expected count identity. Local Mathlib contains these exact APIs:

| API | File | Role |
| --- | --- | --- |
| `Measure.infinitePi` | `Mathlib/Probability/ProductMeasure.lean` | Probability measure on the sequence of positions. |
| `measurePreserving_eval_infinitePi` | same | Every coordinate has marginal law `μ`. |
| `Measure.infinitePi_map_restrict` | same | Each finite position block has the finite product law. |
| `Measure.infinitePi_pi` | same | Product probabilities on finite cylinder events. |
| `ProbabilityTheory.iIndepFun_infinitePi` | `Mathlib/Probability/Independence/InfinitePi.lean` | Independence of the coordinate samples. |
| `MeasureTheory.integral_indicator_one` | `Mathlib/MeasureTheory/Integral/Bochner/Set.lean` | The integral of `1_A` is `μ.real A`. |
| `MeasureTheory.integral_finset_sum` | `Mathlib/MeasureTheory/Integral/Bochner/Basic.lean` | The conditional expected count is `n * μ.real A`. |
| `MeasureTheory.integral_prod` | `Mathlib/MeasureTheory/Integral/Prod.lean` | Integrate the conditional mean over the Poisson count. |
| `measurable_from_prod_countable_right` | `Mathlib/MeasureTheory/MeasurableSpace/Constructions.lean` | Measurability by fixing the countable first coordinate. |
| `MeasureTheory.Integrable.comp_fst` | `Mathlib/MeasureTheory/Integral/Prod.lean` | Lift the integrable Poisson count to the joint law. |
| `MeasureTheory.MeasurePreserving.integrable_comp_of_integrable` | `Mathlib/MeasureTheory/Function/L1Space/Integrable.lean` | Lift integrable indicators through the position marginals. |
| `MeasureTheory.isProbabilityMeasureSMul` | `Mathlib/MeasureTheory/Measure/Typeclasses/Probability.lean` | Normalize nonzero finite spatial volume by its total mass. |

Proof order:

1. Prove measurability of the finite count, including its variable truncation
   index. A countable case split on the natural first coordinate is enough.
2. Prove pointwise `0 ≤ countIn A ω ≤ ω.1`. The bound proves integrability from
   the count-law first moment after transporting it through the product's first
   marginal. It avoids using Fubini on an unproved integrable function.
3. Compute the conditional mean at fixed `n` using the position marginals and
   the finite sum. Independence is available from the constructed law, although
   linearity of expectation itself only needs the marginals.
4. Apply Fubini and `PoissonCount.integral_count` to get `r * μ.real A`.
5. Instantiate a nonzero finite spatial volume `ν` by
   `μ = (ν Set.univ)⁻¹ • ν` and `r = density * (ν Set.univ).toNNReal`.
   Reduce the expectation to `density * ν.real A`. Treat zero total volume by
   the empty-configuration law separately.

The direct object is an ordered finite sample, or equivalently a finite counting
measure allowing multiplicity. To pass to `Finset X` without changing counts,
prove almost-sure noncollision under an atomless placement law. That obligation
must not be hidden behind a finite-set constructor that silently removes
duplicates.

Further boundaries remain: the law of each subregion should be proved Poisson,
independent counts in disjoint regions require a splitting theorem, extension
to infinite spacetime needs consistent restrictions/local finiteness, and
Lorentz covariance needs the actual invariant spacetime volume and its action.
None follows merely from an expectation identity. No additive-Poisson or
independent-increment theorem was found in the local Poisson distribution files;
their listed content consists of the basic law and the binomial Poisson limit.
