# s919 axiom sweep — group analysis-debt

Probes compile with `bash META/s919-scope/axiom-sweep/probe.sh <file>` from the repo root.

## hermitian_eigenvalues₀_continuous — PROVABLE_AS_STATED
- Axiom: PhysProof/Foundations/ComputableAnalysis/NeuralGapDetection.lean:187
- Probe: META/s919-scope/axiom-sweep/analysis-debt/EigenvalueContinuity.lean (compiles, ~6 s)
- `eigenvalues₀` is Mathlib's canonical antitone-sorted eigenvalue vector (determined by the
  charpoly, `eigenvalues_eq_eigenvalues_iff`), so the statement is the genuine Weyl continuity fact,
  not degenerate. Proved for every n (not only n ≤ 4) by the inertia argument over ℝ:
  t-negative subspaces, `#{λᵢ(A) < t} ≤ #{λᵢ(B) < t+δ}`, transported to the antitone indexing,
  giving `|λₖ(B) − λₖ(A)| ≤ ‖toEuclideanCLM (B − A)‖`; then continuity via
  `LinearMap.continuous_of_finiteDimensional`.
- Exact tie: `theorem s919_hermitian_eigenvalues₀_continuous_exact : type_of% @PhysProof.hermitian_eigenvalues₀_continuous`.
- `#print axioms`: [propext, Classical.choice, Quot.sound] for both the proof and the exact tie.
- Retirement cost: ~300 LOC (the probe file), mostly a real-scalar restatement of the inertia
  lemmas already in Analysis/Hermitian/CauchyInterlacing.lean (which is over ℂ).

## ArisesFromOrthogonalizingEvolution — CONSISTENT_BY_CONSTRUCTION
- Axiom: PhysProof/Axioms/MathLibDebt.lean:1767 (`axiom … : ℝ → ℝ → Prop`)
- Probe: META/s919-scope/axiom-sweep/analysis-debt/MargolusLevitinModels.lean (compiles)
- A fresh opaque predicate; every predicate is a model of it alone. Used only as the `arises`
  field of `OrthogonalizingEvolution` (MathLibDebt.lean:1829); no producer anywhere, so every
  consumer (`margolus_levitin_action_lower_bound`, `wheeler_finite_energy_bounds_orthogonalization_time`,
  `wheeler_orthogonalization_time_pos`, `orthogonalizingEvolution_action_pos*`, and the hypothesis-form
  chain in Validation/QuantumSpeedLimitDatumTest.lean) quantifies over an unconstructible type.
- Docstring defect: "any model can read it as `fun _ _ => True`" is false JOINTLY with the ML axiom —
  the True reading refutes ML (`ml_fails_true_reading`, via the s801 tripwire). Joint models:
  threshold reading `fun E τ => c ≤ E*τ` and the `False` reading.

## margolus_levitin_action_lower_bound_axiom — CONSISTENT_BY_CONSTRUCTION (but FALSE in its intended reading)
- Axiom: PhysProof/Axioms/MathLibDebt.lean:1860
- Probe: same file. `live_axiom_iff` shows the axiom ≡ `MLFor ArisesFromOrthogonalizingEvolution`;
  `ml_holds_threshold_reading`, `ml_holds_false_reading` (models; kernel 3 only);
  `ml_fails_true_reading` (not provable without the axiom).
- NEW DEFECT: the constant is rounded UP past the true floor. `piHbarHalfJouleSeconds = 1.6566e-34`
  but `π ℏ / 2 = h/4 = 1.6565175375e-34` J·s with the exact SI h = 6.62607015e-34 (even the docstring's
  own inputs ℏ≈1.0545, π/2≈1.5708 give 1.65641). ML is attained (two-level gate, ML 1998 §3, cited
  in the consumer docstring), so under the predicate's documented meaning the axiom is false at every
  saturating evolution. Kernel-checked: `piHbarHalfSI_lt_constant`, `ml_fails_if_saturating_pair_arises`
  (kernel 3 only), and live form `live_axiom_forbids_one_joule_gate :
  ¬ ArisesFromOrthogonalizingEvolution 1 (h/4)` (closure = kernel 3 + both ML axioms).
  Not a Lean inconsistency (predicate is opaque) but the axiom can never be retired once the
  predicate is given its real definition. Fix: truncate DOWN (e.g. 16565/10000), or state with h/4.

## cameron_martin_withDensity_axiom — UNDETERMINED (independent of Lean's foundations; mis-stated)
- Axiom: PhysProof/Analysis/FunctionalIntegral/GaussianMeasure.lean:823 (private)
- Probe: META/s919-scope/axiom-sweep/analysis-debt/CameronMartinNonseparable.lean (compiles)
- Missing hypothesis: separability (`[SecondCountableTopology H]`). Mathlib's own
  `Measure.ext_of_charFun` needs it; char functionals do not determine Borel measures on
  non-separable Hilbert spaces in ZFC.
- Kernel-checked (hypothesis form, closure = kernel 3): `cm_statement_forbids_diffuse_discrete_measure` —
  the axiom's statement (verbatim, universe 0; tied by `example : CMStatement := cameron_martin_withDensity_axiom`
  via `open private … from`) implies no type with the discrete σ-algebra carries a diffuse
  probability measure. Corollary `cm_statement_forbids_rvm`; live form `live_axiom_forbids_rvm`
  (closure = kernel 3 + the CM axiom).
  Countermodel: H = ℓ²(Option κ), μ = ν.bind (a ↦ law of g·(δ_none + δ_some a), g ~ N(0,1)); every
  ⟪w,·⟫ is N(0,(w none)²) under μ (countable support + diffuse ν), so μ is a genuine
  `GaussianMeasure` (mean 0, covariance x ↦ x(none)·δ_none, all 8 fields proved); every μ-sample has
  ‖x‖² = 2⟪δ_none,x⟫², the translate by C δ_none = δ_none almost never does; the two sides of the
  axiom differ on that closed set (1 vs 0).
- Consequence: a diffuse probability on all subsets of a set = real-valued-measurable cardinal;
  consistent relative to a measurable cardinal (Solovay 1971, even on ℝ), and not refutable from
  ZFC. So the axiom is NOT provable in Lean (if measurable cardinals are consistent) and can never be
  retired as stated; it is also not refutable in Lean (true when no RVM cardinal exists, via
  Marczewski–Sikorski + the separable theorem). Not a Lean inconsistency.
- Fix: add `[SecondCountableTopology H]` (no consumers outside the file: only
  `cameron_martin_withDensity` and `cameron_martin` in the same file). The corrected statement is
  textbook (Bogachev, Gaussian Measures, Thm 2.4.5/Cor 2.4.3; Da Prato–Zabczyk Thm 1.2.x) and
  CONSISTENT_GENUINE; estimated in-house retirement ~500–1000 LOC (bivariate Gaussian law of
  (⟨ξ,·⟩,⟨k,·⟩) from the char-function field, the tilted char function, then `Measure.ext_of_charFun`).

## multivariate_continuous_to_shallow_relu_uat_axiom — PROVABLE_AS_STATED
- Axiom: PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean:694
- Probe: META/s919-scope/axiom-sweep/analysis-debt/ShallowReluUAT.lean (compiles)
- Statement is the genuine single-hidden-layer ReLU UAT on compact K ⊂ ℝⁿ (continuous f, any n
  including 0, K possibly empty); not degenerate. Proved WITHOUT Hahn–Banach / signed Riesz /
  discriminatory property: Stone–Weierstrass on C(K,ℝ) for the span of ridge cosines
  x ↦ cos(w·x + c) (a subalgebra by the product-to-sum formula; separates points), each ridge
  cosine approximated by the project's proved scalar UAT `universal_approximation_scalar_unconditional`
  (closure kernel 3) composed with x ↦ w·x; shallow nets closed under +, scalar ·, constants,
  uniform limits.
- Exact tie: `theorem s919_multivariate_uat_exact : type_of% @PhysProof.multivariate_continuous_to_shallow_relu_uat_axiom`.
- `#print axioms`: [propext, Classical.choice, Quot.sound].
- Retirement cost: ~270 LOC (the probe). Retiring it also frees every consumer
  (coordPolynomialFunction_uniform_relu_approximable → universal_approximation_certified_unconditional
  → neural_extends_bf_gap_detection_unconditional, together with the eigenvalue proof above).

## relu_discriminatory_axiom — PROVABLE_AS_STATED
- Axiom: PhysProof/Foundations/ComputableAnalysis/CybenkoLemma1.lean:215
- Probe: META/s919-scope/axiom-sweep/analysis-debt/ReluDiscriminatory.lean (compiles)
- The s-2026-08-06 repaired statement (compact support of both Jordan parts) is true and not
  degenerate. Proof: ramp differences relu(k(Lx−c)+1) − relu(k(Lx−c)) are bounded by 1 and → 1_{c ≤ Lx};
  dominated convergence gives P{c ≤ Lx} = N{c ≤ Lx} for all continuous linear L and c
  (ramps integrable because P, N are finite and concentrated on compact K); `Measure.ext_of_Ici`
  ⇒ P.map L = N.map L; `charFunDual_eq_charFun_map_one` + `Measure.ext_of_charFunDual` ⇒ P = N;
  P ⟂ N ⇒ P = N = 0 ⇒ μ = 0.
- Exact tie: `theorem s919_relu_discriminatory_exact : type_of% @PhysProof.CybenkoLemma1.relu_discriminatory_axiom`.
- `#print axioms`: [propext, Classical.choice, Quot.sound].
- Retirement cost: ~190 LOC (the probe).

## minlos_extension_axiom — CONSISTENT_GENUINE
- Axiom: PhysProof/Analysis/Measure/Cylindrical.lean:425
- Probe: META/s919-scope/axiom-sweep/analysis-debt/MinlosDegenerate.lean (compiles)
- Statement check: read `IsHilbertNuclear` (countable Hilbertian seminorms, `WithSeminorms`, successive
  HS embeddings: the standard countably-Hilbert nuclear definition), `CylindricalMeasure` (all
  finite-dim marginals, probability, consistent under every linear map), the cylinder σ-algebra on
  `WeakDual`, `charFn`, `Extends`. No missing field found. Degenerate models: the zero-seminorm
  (indiscrete) topology is allowed, but then WeakDual = {0}, continuity forces charFn ≡ 1 and the
  marginals to be δ₀, and ν = δ₀ works; non-Hausdorff E reduces to E/⋂ker pₙ. Kernel spot-check:
  `punit_isHilbertNuclear` and `minlos_conclusion_punit` (conclusion on E = PUnit WITHOUT the axiom),
  kernel 3 only.
- Textbook: Minlos 1959; Gel'fand–Vilenkin IV Ch. IV §2 Thm 3. Hypotheses match the Douglas–Hoback
  `bochner` statement per the docstring (not re-verified offline). Retirement ~4k LOC (Kolmogorov
  extension over `projectiveFamilyContent` + nuclear concentration + measurable projection).

## Summary
| axiom | verdict | probe |
|---|---|---|
| ArisesFromOrthogonalizingEvolution (MathLibDebt:1767) | CONSISTENT_BY_CONSTRUCTION | MargolusLevitinModels.lean |
| margolus_levitin_action_lower_bound_axiom (MathLibDebt:1860) | CONSISTENT_BY_CONSTRUCTION; false in intended reading (constant 1.6566e-34 > h/4) | MargolusLevitinModels.lean |
| hermitian_eigenvalues₀_continuous (NeuralGapDetection:187) | PROVABLE_AS_STATED (kernel 3) | EigenvalueContinuity.lean |
| relu_discriminatory_axiom (CybenkoLemma1:215) | PROVABLE_AS_STATED (kernel 3) | ReluDiscriminatory.lean |
| multivariate_continuous_to_shallow_relu_uat_axiom (NeuralApproximation:694) | PROVABLE_AS_STATED (kernel 3) | ShallowReluUAT.lean |
| cameron_martin_withDensity_axiom (GaussianMeasure:823) | UNDETERMINED = independent (implies ¬RVM cardinal; missing separability) | CameronMartinNonseparable.lean |
| minlos_extension_axiom (Cylindrical:425) | CONSISTENT_GENUINE | MinlosDegenerate.lean |

## Consumer closure (ConsumerClosure.lean)
`neural_extends_bf_gap_detection_unconditional` currently depends on exactly
{hermitian_eigenvalues₀_continuous, multivariate_continuous_to_shallow_relu_uat_axiom} + kernel 3;
`universal_approximation_certified_unconditional` on the UAT axiom + kernel 3. Landing the two
probe proofs (EigenvalueContinuity.lean, ShallowReluUAT.lean) makes both kernel-pure.
