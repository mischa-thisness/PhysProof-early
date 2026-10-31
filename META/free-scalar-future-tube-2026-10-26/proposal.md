# Actual free-scalar future tube: intended proof contract

Recorded before implementation, 2026-10-26 UTC. Worker: Codex GPT-6 analytic proof worker, assigned session 1025. Root authorized this exact dependent two-leaf construction. Exact reviewed base: `2da32b76994446e4ce38a79f046f787147c89f50`. Task: `free-scalar-future-tube-2026-10-26`; branch of the same name prefixed by `codex/`. Owned source paths are `PhysProof/Analysis/SpectralTheory/BorelPVM4FunctionalCalculus.lean` and `PhysProof/Physics/QFT/FreeField/FreeScalarFutureTubeCorrelation.lean`, with this META directory. The proof contract below uses provisional names and suppresses routine measurability and bound proof arguments only where specified.

## Joint Borel calculus

For a complete complex Hilbert space H and E : BorelPVM4 H, construct measurable `code : (Fin 4 → ℝ) → ℝ` and `decode : ℝ → (Fin 4 → ℝ)` from Mathlib's standard-Borel embedding. Prove `decode (code q) = q`. Push E forward along code using its original four PVM laws. Define `scalarMeasure E v := Measure.map decode (scalarPVMMeasureB (encoded E) v)` and `boundedOp E f hf hb := offDiagOpB (encoded E) (f ∘ decode) ... ...`.

Required content-bearing signatures:

```lean
scalarMeasure_apply (S) (hS : MeasurableSet S) (v : H) :
  scalarMeasure E v S = ENNReal.ofReal (‖(E.proj S hS).toClm v‖ ^ 2)
scalarMeasure_univ (v : H) : scalarMeasure E v Set.univ = ENNReal.ofReal (‖v‖ ^ 2)
boundedOp_indicator (S) (hS : MeasurableSet S) :
  boundedOp E (S.indicator (fun _ => (1 : ℂ))) ... ... = (E.proj S hS).toClm
boundedOp_inner (f) (hf : Measurable f) (hb : ∀ q, ‖f q‖ ≤ C) (u v : H) :
  inner ℂ u (boundedOp E f hf hb v) = integral E f u v
norm_boundedOp_le (hC : 0 ≤ C) (hf) (hb) : ‖boundedOp E f hf hb‖ ≤ C
boundedOp_mul (hf) (hg) (hb) (hc) :
  boundedOp E (fun q => f q * g q) ... ... =
    (boundedOp E f hf hb).comp (boundedOp E g hg hc)
boundedOp_coordinate (i : Fin 4) (hf : Measurable f) (hb) :
  boundedOp E (fun q => f (q i)) ... ... = offDiagOpB (E.marginalPVMB i) f hf hb
norm_boundedOp_apply_sq (hf) (hb) (v : H) :
  ‖boundedOp E f hf hb v‖ ^ 2 = ∫ q, ‖f q‖ ^ 2 ∂scalarMeasure E v
```

Here `integral E f u v` is exactly the four-positive-measure complex polarization of the Bochner integrals of f against the joint scalar measures. Boundedness gives integrability. Original joint indicator recovery and intrinsic scalar-measure equality are essential: an auxiliary encoding alone is not the target. Values of decode off its image are irrelevant under the pushed measure. Add the constant, subtraction/congruence and pushforward identities needed for the actual application. No all-sets PVM assertion or new spectral axiom.

## Actual tube and operator

Use the actual `FreeScalarMassiveJointSupport.massiveBand m`, actual `momentumPVM m hm`, `Q := FreeScalarEuclideanDecay.centered m hm`, and κ = 2πm. Write Z = Fin 4 → ℂ with its Pi norm. Let y = Im z, x = Re z, spatialPart as in the predecessor. Define

- `futureTube = {z | ‖spatialPart (Im z)‖ < (Im z) 0}`;
- `closedFutureTube = {z | ‖spatialPart (Im z)‖ ≤ (Im z) 0}`;
- `cutSymbol m z q = (massiveBand m).indicator (fun q => exp (I * ∑ i, (q i : ℂ) * z i)) q`;
- `operator m hm (z : closedFutureTube) = boundedOp (momentumPVM m hm) (cutSymbol m z) ... ...`;
- `correlation m hm u v z = integral (momentumPVM m hm) (cutSymbol m z) (Q u) (Q v)`.

The correlation is a total definition; claims requiring convergence are restricted to the closed/open tube and proved without moment or finite-particle assumptions.

Required operator and coefficient endpoints:

```lean
operator_real (x : Fin 4 → ℝ) :
  operator m hm ⟨ofRealSpace x, ...⟩ = (FockAntiunitary.translation m hm x).comp Q
operator_zero : operator m hm ⟨0, ...⟩ = Q
operator_add (z w : closedFutureTube) :
  operator m hm ⟨z + w, ...⟩ = (operator m hm z).comp (operator m hm w)
norm_operator_le (z : closedFutureTube) :
  ‖operator m hm z‖ ≤ exp (-κ * sqrt (-minkowskiInner (Im z) (Im z)))
continuous_operator_apply (v : H) : Continuous (fun z : closedFutureTube => operator m hm z v)
norm_correlation_le (hz : z ∈ closedFutureTube) :
  ‖correlation m hm u v z‖ ≤
    exp (-κ * sqrt (-minkowskiInner (Im z) (Im z))) * ‖Q u‖ * ‖Q v‖
correlation_real (x) : correlation m hm u v (ofRealSpace x) =
  inner ℂ u (FockAntiunitary.translation m hm x v) - inner ℂ u Ω * inner ℂ Ω v
hasFDerivAt_correlation (hz : z ∈ futureTube) :
  HasFDerivAt (correlation m hm u v) (correlationDerivative m hm u v z) z
analyticOnNhd_line (z h : Z) :
  AnalyticOnNhd ℂ (fun w : ℂ => correlation m hm u v (z + w • h))
    {w | z + w • h ∈ futureTube}
```

The displayed Lorentz-form identifier is schematic; implementation will use the exact existing `minkowskiMetric` API with signature (-,+,+,+). The exponential phase has a plus spatial sign, as the actual public translation does. Prove the real boundary by factorizing the four coordinate exponentials, earned marginal compatibility, and the public group action. Prove the centered factor from the original joint-PVM indicator theorem and the predecessor's massive projection equality. Do not assume joint exponentiation represents translation.

Strong continuity uses the squared-norm integral for symbol differences and finite scalar measures, uniformly dominated by 4. The damping bound extends the predecessor's strict-timelike inequality to the closed cone; there is no strictly positive null-direction gap claim.

## Differentiability obligation

At an interior point take γ = Im(z)₀ - ‖Im(z)_sp‖ > 0 and a = γ/2. In a neighborhood with margin at least a, massive support gives phase ≥ a*q₀, |qᵢ| ≤ q₀ and q₀ ≥ 0. For `ell q h = I * ∑ i, (q i : ℂ) * h i`, prove `‖ell q‖ ≤ 4*q₀`. The derivative is `cutSymbol m z q • ell q`, uniformly bounded by 4/a because q₀ exp(-a q₀) ≤ 1/a. Measurability into the finite-dimensional continuous-linear-map space and integrability follow; apply Mathlib's full Fréchet dominated parametric-integral theorem to each positive scalar measure, then polarize. No energy moments are assumed.

The precise analytic grade is joint complex Fréchet differentiability and analyticity on every complex affine line. Mathlib's one-variable differentiable-to-analytic theorem applies to these line restrictions. A multivariable power-series certificate is not asserted without an additional proof.

## Controls and scope

Recover the old temporal-axis complex-time coefficient and centered Euclidean evolution where applicable. Prove the actual vacuum is killed and an actual nonzero one-particle state is fixed by the boundary Q. Use the existing positive-variance nonscalar bounded local observable to give a nonzero coefficient at zero and, by continuity, for sufficiently small positive imaginary time. Retain the distinction between the pointwise null shell control and a low-frequency spectral projection.

This advances actual joint dynamics and coefficient regularity. It does not prove the original geometry-independent Haag–Kastler correlation majorant: an imaginary-tube bound still needs locality matching and the stronger analytic propagation required for arbitrary region geometry. The original HK and OS signatures and axioms remain byte-identical; generic OS quotient construction remains paused.

## Validation and evidence

CPU affinity 22,23; assigned session 1025; private .lake; unchanged wrapper/configs; LAKE_NO_EMIT=1. Preserve each attempted source, raw output and terminal receipt. Guard every named export and print representative full axiom closures. Verify exact-base tracked Lean/config baselines, dependency pins, relevant input/artifact hashes, scoped honesty scans and controls. Freeze complete source/evidence for independent mathematical review before signing, pushing and registry submission. Root alone integrates and publishes.
