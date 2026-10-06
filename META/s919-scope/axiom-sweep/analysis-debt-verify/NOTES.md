# s919 axiom sweep — analysis-debt VERIFY (adversarial)

## multivariate_continuous_to_shallow_relu_uat_axiom — scout verdict PROVABLE_AS_STATED: CONFIRMED
- Axiom: PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean:694 (source unmodified in git;
  oleans 2026-10-05 newer than sources 2026-09-18, so `lake env lean` reads current declarations).
- Scout probe: META/s919-scope/axiom-sweep/analysis-debt/ShallowReluUAT.lean
- Recompiled copy: META/s919-scope/axiom-sweep/analysis-debt-verify/ShallowReluUATVerify.lean
  (compiles clean, rc=0, no errors, no warnings; grep: no sorry / admit / native_decide / axiom /
  implemented_by / extern / unsafe / csimp).
- Independent exact-statement checks appended to the copy:
  * `PhysProof.S919VerbatimUAT` = statement copied verbatim from lines 694-702, inside
    `namespace PhysProof` so `relu` resolves to `PhysProof.relu` (= `max 0 x`, Targets/NeuralVerification.lean:261).
  * `example : S919VerbatimUAT := @PhysProof.multivariate_continuous_to_shallow_relu_uat_axiom` and
    `example : S919VerbatimUAT = type_of% @…axiom := rfl` — copy tied to the original.
  * `s919v_verbatim_proved : S919VerbatimUAT := @S919UAT.multivariate_continuous_to_shallow_relu_uat_proved`.
  * `s919v_exact_applied` — fully applied tie using the axiom's own binders.
  * Non-vacuity instance: n=2, K = closedBall 0 1, f x = x 0 * x 1, ε = 1/1000.
- `#print axioms` (all): [propext, Classical.choice, Quot.sound] for
  `S919UAT.multivariate_continuous_to_shallow_relu_uat_proved`, `s919_multivariate_uat_exact`,
  `s919v_verbatim_proved`, `s919v_exact_applied`, `S919UAT.approx_ridge`,
  `S919UAT.ridgeAlg_separatesPoints`, and the reused `PhysProof.universal_approximation_scalar_unconditional`.
  No project axiom, no sorryAx, no Lean.ofReduceBool.
- Mutation control: META/s919-scope/axiom-sweep/analysis-debt-verify/ShallowReluUATMutant.lean —
  a term proving the `ε/2`-instantiation is REJECTED by `type_of% @…axiom` (Type mismatch, `≤ ε / 2`
  vs `≤ ε`), the identity tie is accepted; so the exact-statement check is load-bearing. (This file
  carries one intended error.)
- Attack surface tried, nothing found: universe levels (none in the statement), implicit vs explicit
  binders (the axiom's binders are all explicit; `type_of% @` and fully-applied ties both check),
  instance mismatch (defeq `rfl` against the verbatim copy), `relu` name resolution (verbatim copy
  inside `namespace PhysProof`), degeneracy (statement is the genuine one-hidden-layer ReLU UAT on
  compact K ⊂ ℝⁿ; n = 0 and K = ∅ are legitimately allowed edge cases, not the only content).
- Mathematics: Stone–Weierstrass (Mathlib `ContinuousMap.exists_mem_subalgebra_near_continuous_of_separatesPoints`)
  on the span of ridge cosines (closed under products by product-to-sum; contains 1; separates points
  with w = e_i/d, c = π/2 − y_i/d, giving cos(1+π/2) = −sin 1 ≠ 0 = cos(π/2)); each ridge cosine is a
  continuous profile of w·x on a compact interval, approximated by the proved scalar UAT and lifted
  by W₁ j l := W₁' j 0 * w l. Sound.
- Consequence for the docstring: its claim that the residual needs Hahn–Banach + signed Riesz is
  false; the axiom is retirable at ~275 LOC (the probe file).

## hermitian_eigenvalues₀_continuous — adversarial verify: scout's PROVABLE_AS_STATED CONFIRMED
- Axiom: PhysProof/Foundations/ComputableAnalysis/NeuralGapDetection.lean:187
- Scout probe: META/s919-scope/axiom-sweep/analysis-debt/EigenvalueContinuity.lean
- Recompiled copy: META/s919-scope/axiom-sweep/analysis-debt-verify/EigenContVerify.lean
  (namespace renamed S919EigContV; output in EigenContVerify.out; rc=0, no errors, no warnings, ~5 s)
- No sorry / admit / native_decide / kernel-bypass options; only `set_option autoImplicit false`
  and `pp.explicit` for the #check.
- Exact-statement ties, all compiled:
  * scout's `type_of% @PhysProof.hermitian_eigenvalues₀_continuous := @…_proved` (kept);
  * independent verbatim copy of the source statement, checked against the axiom itself
    (`example : <verbatim> := @PhysProof.hermitian_eigenvalues₀_continuous`) and proved
    axiom-free (`s919v_verbatim_copy_proved`);
  * pp.explicit #check: topology is `instTopologicalSpaceSubtype` over `instTopologicalSpaceMatrix`
    over the standard ℝ metric; `rfl` confirms it is the subspace topology of the Pi topology
    (no discrete/indiscrete stand-in); `eigenvalues₀` is Mathlib's
    `(isSymmetric_toEuclideanLin_iff.mpr hA).eigenvalues finrank_euclideanSpace` (antitone, genuine).
- Non-degeneracy: `s919v_eig_eq_trace` (n = 1: eigenvalues₀ k = trace) and `s919v_eig_nonconstant`
  (0 vs 1 give 0 vs 1), so the continuity claim is not vacuous.
- #print axioms: _proved, _exact, verbatim copy, weyl, nonconstant — all [propext, Classical.choice, Quot.sound].
- Could not refute: instances, implicit args and the conclusion match exactly; no other project
  axiom in the closure. Verdict PROVABLE_AS_STATED (not degenerate).
# s919 analysis-debt-verify — adversarial verification notes

## relu_discriminatory_axiom (PhysProof/Foundations/ComputableAnalysis/CybenkoLemma1.lean:215) — scout verdict PROVABLE_AS_STATED: CONFIRMED

- Scout probe: META/s919-scope/axiom-sweep/analysis-debt/ReluDiscriminatory.lean
- Verifier copy (byte-identical prefix + appended checks): META/s919-scope/axiom-sweep/analysis-debt-verify/ReluDiscriminatoryVerify.lean
  recompiled with probe.sh, rc=0, no errors. No sorry/admit/native_decide/unsafe/implemented_by/extern; only set_option is autoImplicit false.
- `#print axioms` (all three): [propext, Classical.choice, Quot.sound]
  - S919Relu.relu_discriminatory_proved
  - s919_relu_discriminatory_exact (scout's type_of% tie)
  - s919v_relu_verbatim (verifier's independent verbatim copy of lines 215-222, proved by the scout's theorem)
- Exact-statement checks (verifier, independent):
  - `example : type_of% @s919v_relu_verbatim := @PhysProof.CybenkoLemma1.relu_discriminatory_axiom` and the converse both elaborate (defeq both ways).
  - `run_meta` Expr-level comparison: `s919_relu_discriminatory_exact`.type == axiom.type -> true; `s919v_relu_verbatim`.type == axiom.type -> true; levelParams all []; the constant is an axiomInfo. So the proof closes the axiom's exact elaborated type (same implicit {n}, same pi MeasurableSpace instance, same Bochner integrals), syntactically, not merely up to defeq.
- Non-degeneracy (verifier): META/s919-scope/axiom-sweep/analysis-debt-verify/ReluNonVacuity.lean (rc=0, kernel 3 only):
  K = {0}, μ = δ₀ (as a signed measure via JordanDecomposition) satisfies hK, hKpos, hKneg and μ ≠ 0, and hμ fails at (w,b) = (0,1).
  So the conclusion is carried by the ramp hypothesis; the statement is the genuine Cybenko Lemma 1 (ReLU, compact support), not DEGENERATE_TRUE.
- Math audit of the route: ramp differences relu(k(Lx−c)+1) − relu(k(Lx−c)) are exactly two reluRamps (via clm_eq_sum), bounded by 1, converge pointwise to 1_{c ≤ Lx};
  integrability from compact support + finiteness of Jordan parts; DCT -> P{c≤L} = N{c≤L}; Measure.ext_of_Ici -> P.map L = N.map L;
  charFunDual_eq_charFun_map_one + Measure.ext_of_charFunDual (finite measures, Banach space Fin n → ℝ) -> P = N; P ⟂ N -> P = N = 0 -> μ = 0. No gap found.
- Could not refute. Retirement cost ~190 LOC (the scout probe), kernel-pure.
