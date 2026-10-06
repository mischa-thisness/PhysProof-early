# s919 landing, KEY uat: follow-ups outside `NeuralApproximation.lean`

The retirement covers `PhysProof.multivariate_continuous_to_shallow_relu_uat_axiom`
(`PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean:694`). The patch is
`META/s919-scope/landing/uat/uat.patch`, and it touches only that file. No tracked file was modified.

## 1. Root pins to add in `PhysProof.lean`

Where: a new block after the s919 gauge block. That block ends at `PhysProof.lean:1029`
(`assert_no_sorry PhysProof.gaugeElement_inv_continuous_axiom_yields_false`), and the new block
goes before the `-- Run PhysProof linters ...` comment at :1031. All six names are public. The
patched compile copy checked each closure as exactly `[propext, Classical.choice, Quot.sound]`.

```lean
-- ============================================================
-- The shallow-ReLU UAT: the s348 Mathlib-debt axiom is a theorem (s919)
-- ============================================================
-- `multivariate_continuous_to_shallow_relu_uat_axiom` (NeuralApproximation.lean) was an
-- axiom from session 348 to session 918. It is now a THEOREM with the same name and the
-- same statement: Stone-Weierstrass in the ridge-cosine subalgebra of C(K, ℝ), each ridge
-- cosine approximated by the s249 scalar UAT, and shallow nets closed under sums, scalar
-- multiples and uniform limits (namespace ShallowRelu). There is no Hahn-Banach, signed
-- Riesz or discriminatory property in the closure. Its three consumers in the module are
-- pure kernel with it. The pins sit here for the same reason as the blocks above: only the
-- root sees the whole library.
assert_axiom_retired "PhysProof.multivariate_continuous_to_shallow_relu_uat_axiom"
assert_no_sorry PhysProof.multivariate_continuous_to_shallow_relu_uat_axiom
assert_pure_kernel PhysProof.multivariate_continuous_to_shallow_relu_uat_axiom
assert_pure_kernel PhysProof.ShallowRelu.approx_of_continuous
assert_pure_kernel PhysProof.coordPolynomialFunction_uniform_relu_approximable
assert_pure_kernel PhysProof.multivariate_UAT_relu_mlp_certified
assert_pure_kernel PhysProof.universal_approximation_certified_unconditional
```

`PhysProof.lean` already imports `NeuralApproximation` (it is in the importer list), so the root
`assert_axiom_retired` is not vacuous. Do not pin `neural_extends_bf_gap_detection_unconditional`
as pure kernel. It still carries `hermitian_eigenvalues₀_continuous` (see §4).

## 2. Ledger: `PhysProof/Axioms/MathLibDebt.lean` (`mathlibDebtItems`)

Remove the entry string at **:222** and its comment block at **:223-246**. The removed text,
verbatim:

```
:222    "multivariate_continuous_to_shallow_relu_uat_axiom",
:223      -- Cybenko 1989 / Hornik 1991 / Leshno-Lin-Pinkus 1993. Single-output
:224      -- continuous target → single-hidden-layer ReLU MLP universal
:225      -- approximation theorem. Strictly weaker than the retired residual
:226      -- (single-output, no `CertifiedNeuralApprox` wrapping).
:227      -- Charter (s397, in-house) retirement plan:
:228      --   * PhysProof/Analysis/Measure/SignedRiesz.lean (NEW, ~400 LOC,
:229      --     charter Layer 3): Hahn-Jordan-based signed RMK extension
:230      --     over Mathlib's positive-functional rieszMeasure
:231      --     (RieszMarkovKakutani.Real). Decomposes a bounded linear
:232      --     functional φ : C(K, ℝ) → ℝ as φ⁺ - φ⁻ via Hahn decomposition,
:233      --     then applies positive-Riesz to each piece. Builds on
:234      --     Mathlib's SignedMeasure (VectorMeasure/Basic.lean) and
:235      --     Hahn decomposition (VectorMeasure/Decomposition/Hahn.lean).
:236      --   * PhysProof/Foundations/ComputableAnalysis/CybenkoLemma1.lean
:237      --     (NEW, ~150 LOC, charter Layer 4-bridge): the ReLU
:238      --     discriminatory property — ∫ relu(w·x + b) dμ = 0 ∀ w, b ⇒
:239      --     μ = 0 (Cybenko 1989 Lemma 1, direct because ReLU is
:240      --     non-zero on a half-space).
:241      -- Discharge: Hahn-Banach (Mathlib's exists_extension_norm_eq) +
:242      -- signed-RMK + ReLU-discriminatory contradicts a non-zero φ
:243      -- vanishing on the closure of span{σ(w·x+b)}, so the closure is
:244      -- all of C(K, ℝ). Phases A-E (sessions 345-348, ~1100 LOC)
:245      -- supplied the polynomial-decomposition content; this axiom
:246      -- closes the depth → shallow lift.
```

Also correct the lead-in comment at **:220-221**. It reads "It now composes Hahn-Banach (in
Mathlib) with the new principled sub-axiom below." That was never true: the s348 proof of
`coordPolynomialFunction_uniform_relu_approximable` stacks the scalar statement with
`mlpConcat*` and has no Hahn-Banach in it.

A suggested replacement, following the s913/s918 "RETIRED sNNN ... kept verbatim as the record"
pattern at :266-286 and :693-710. Every line is at most 100 characters. Entries prefixed `-- |`
are comments, so `_ledger_lists.entry_lines` does not count them.

```
    -- Session 346 iter 10 (Stream C, Phase F): the iter-1
    -- `coordPolynomialFunction_uniform_relu_approximable` residual axiom
    -- has been RETIRED to a theorem. It stacks the scalar statement below
    -- with mlpConcat* (no Hahn-Banach).
    -- RETIRED s919: `multivariate_continuous_to_shallow_relu_uat_axiom` (session 348) —
    -- Cybenko 1989 / Hornik 1991 / Leshno-Lin-Pinkus 1993, single-output shallow ReLU
    -- universal approximation on a compact K ⊂ ℝⁿ — is a THEOREM since s919, same name
    -- and same statement, in Foundations/ComputableAnalysis/NeuralApproximation.lean
    -- (namespace ShallowRelu; no new imports). Route: Stone-Weierstrass in the
    -- ridge-cosine subalgebra of C(K, ℝ) (closed under products by product-to-sum,
    -- separates points), each ridge cosine approximated by the s249 scalar UAT composed
    -- with x ↦ w·x, shallow nets closed under +, scalar ·, constants and uniform limits.
    -- The s397 plan below (SignedRiesz.lean + CybenkoLemma1.lean) was not needed. Pure
    -- kernel, as are coordPolynomialFunction_uniform_relu_approximable,
    -- multivariate_UAT_relu_mlp_certified and universal_approximation_certified_unconditional;
    -- pinned in PhysProof.lean (assert_axiom_retired / assert_no_sorry /
    -- assert_pure_kernel). The s348 entry, kept verbatim as the record:
    -- | "multivariate_continuous_to_shallow_relu_uat_axiom",
    -- |   -- (lines :223-246 above, each prefixed `-- | `)
```

The `.planning/multivariate_uat_retirement_plan.md` path cited at :216-217 is history. Leave it.

## 3. Stale prose outside the target file

These statements become false once the patch lands. They are listed here and not edited.

Lean sources, ordered from most to least wrong:
- `PhysProof/Foundations/ComputableAnalysis/NeuralGapDetection.lean:184-186`: "(`multivariate_UAT_relu_mlp_certified`, also Mathlib-debt)". It is a theorem and now axiom-free.
- `PhysProof/Foundations/ComputableAnalysis/NeuralGapDetection.lean:1748-1750`: "Proof composes two Mathlib-debt axioms: * `multivariate_UAT_relu_mlp_certified` ...". After the patch only `hermitian_eigenvalues₀_continuous` remains.
- `PhysProof/Targets/NeuralVerification.lean:1131-1134`: "multivariate Universal Approximation Theorem (session 250 Mathlib-debt axiom `multivariate_UAT_relu_mlp_certified`)".
- `PhysProof/Targets/NeuralVerification.lean:1296-1299`: "The multivariate UAT is closed via Mathlib-debt axiom `multivariate_UAT_relu_mlp_certified`".
- `PhysProof/Foundations/ComputableAnalysis/CybenkoLemma1.lean:15` (header `relevance:`): "...for retiring the universal-approximation axiom multivariate_continuous_to_shallow_relu_uat_axiom in MathLibDebt.lean ... Estimated retirement ~150 LOC". Also the module docstring at `:58-64`, which calls the file the "second prerequisite for the retirement of `multivariate_continuous_to_shallow_relu_uat_axiom`". The retirement no longer goes through this file. `relu_discriminatory_axiom` is still worth having on its own terms.
- `PhysProof/Analysis/Measure/SignedRiesz.lean:15` (header `relevance:`), `:32-33` (NARRATIVE: "the measure-theoretic half of the in-house retirement path for the Cybenko universal-approximation axiom") and `:71-74` (module docstring): "the retirement path for `multivariate_continuous_to_shallow_relu_uat_axiom`". Same situation as CybenkoLemma1.
- `PhysProof/Physics/QFT/Axioms/HaagKastler.lean:675` cites `multivariate_UAT_relu_mlp_certified` as a "session-250 template". It is historical and probably fine as is.

Docs, dashboard and papers:
- `dashboard/src/html/glossary.js:1514`: "The supporting `NeuralApproximation.lean` and `CybenkoLemma1.lean` are still in progress". NeuralApproximation will have no axiom and no sorry token in a proof.
- `Papers/yang-mills/predrafting/03-axiom-use-counts.md:113`, `Papers/yang-mills/index.html:1190` and `dashboard/src/assets/yang-mills-paper.js` list the axiom in the axiom-use table. This is published paper content, so it needs a paper revision (owner decision), not a silent edit.
- `Papers/theorem-shorts/signed-riesz/CHAPTER-PLAN.md:17`, `Papers/theorem-shorts/signed-riesz/index.html:144,332,341` and `dashboard/src/assets/signed-riesz-paper.js` describe signed Riesz as the UAT retirement's prerequisite ("half-discharged"). Same: published, owner decision.
- `README.md:527` (the s408-419 signed-Riesz sentence) names the "retirement plan (`multivariate_continuous_to_shallow_relu_uat_axiom`)". It is accurate as history and optional to touch.
- Generated surfaces refresh from source and need no hand edit: `Papers/modules/PhysProof_Axioms_MathLibDebt.html:182`, `Papers/modules/PhysProof_Foundations_ComputableAnalysis_NeuralApproximation.html`, `.papers-db`, `.narratives-db`, `.axiom-stratification.json:341` (level 2 "Mathlib Debt", line 694), `.axiom-closure-census.json`, `.axiom-dependency-matrix.json`, `.genuine-closure-report.json`, and `.sorry-db:11537ff` (whose description text still reads "— OPEN."; it is extracted from the old docstring).
- History, immutable, leave alone: `heartbeats.md:20968,21078,22966`, `docs/milestones/BUILDING-800-DONE.md:27`, `JOURNAL/`, `META/`.

Pre-existing stale prose inside the target file. The patch leaves it alone because it is not about this axiom:
- Header `diffRationale:` (`:9`): "NeuralVerification.lean's sorry'd universal_approximation_scalar". The scalar UAT has been proved since s249.
- The `universal_approximation_certified` docstring (`:182-185`): "The proof (sorry'd) would follow ...". This is a conditional-form theorem with no sorry.
- Many "residual axiom" mentions of `coordPolynomialFunction_uniform_relu_approximable` (s345-s347 Phase B-E docstrings). It has been a theorem since s348. The s345 section doc now carries a "Status (session 919)" note that covers them.

## 4. Measured closure changes

Each `#print axioms` was run via `probe.sh`. "Before" is the pristine copy
(`NeuralApproximationPristine.lean` → `pristine.out`). "After" is the patched copy
(`NeuralApproximationPatched.lean` → `patched.out`). For the downstream row, "after" comes from the
patched module with `NeuralGapDetection.lean`'s body concatenated
(`DownstreamGapDetection.lean` → `downstream.out`), and "before" from `ClosureBaseline.lean` →
`closure-baseline.out` (current oleans).

| declaration | before | after |
|---|---|---|
| `multivariate_continuous_to_shallow_relu_uat_axiom` | itself (axiom) | kernel 3 |
| `coordPolynomialFunction_uniform_relu_approximable` | kernel 3 + UAT axiom | kernel 3 |
| `multivariate_UAT_relu_mlp_certified` | kernel 3 + UAT axiom | kernel 3 |
| `universal_approximation_certified_unconditional` | kernel 3 + UAT axiom | kernel 3 |
| `ShallowRelu.approx_of_continuous` (new) | n/a | kernel 3 |
| `neural_extends_bf_gap_detection_unconditional` (NeuralGapDetection) | kernel 3 + `hermitian_eigenvalues₀_continuous` + UAT axiom | kernel 3 + `hermitian_eigenvalues₀_continuous` |

`.axiom-closure-census.json` (generated 2026-10-06T22:20:50Z: scanned 21782, impure 734) lists six
carriers of the UAT axiom:
- the axiom itself
- `coordPolynomialFunction_uniform_relu_approximable`
- `multivariate_UAT_relu_mlp_certified`
- `universal_approximation_certified_unconditional`
- `universal_approximation_certified_unconditional.universal_approximation_certified_unconditional_general`
- `neural_extends_bf_gap_detection_unconditional`

The first five carry only this axiom, so they should become pure. The sixth keeps
`hermitian_eigenvalues₀_continuous`, so it stays impure. If no other change lands, the expected
census change is impure -5 (734 → 729), scanned +17 (the new `ShallowRelu.*` declarations, all
pure), and 0 carriers for this axiom. This is a prediction. Re-measure with the census after the
full build, because other s919 landings move the same numbers.

## 5. Notes for the lander

- New public declarations in `PhysProof.ShallowRelu` (17): `netEval`, `Approx`,
  `approx_const`, `approx_add`, `approx_smul`, `approx_of_near`, `approx_ridge`, `cosRidge`,
  `cosRidge_apply`, `cosRidge_mul`, `ridgeSpan`, `one_mem_ridgeSpan`, `mul_mem_ridgeSpan`,
  `ridgeAlg`, `ridgeAlg_separatesPoints`, `approx_of_mem_ridgeSpan`, `approx_of_continuous`.
  The patch adds no new imports. `Mathlib.Topology.ContinuousMap.StoneWeierstrass` and
  `PhysProof.Targets.NeuralVerification` (the scalar UAT) were already imported.
- In-file guards were added inside the existing "Sorry regression guards" section:
  `assert_no_sorry` and `assert_pure_kernel` on the retired name, and `assert_pure_kernel` on
  `ShallowRelu.approx_of_continuous` and the three consumers. `generate-guards.py --prune`
  keeps hand-written guards. It warns that they are "unknown to sorry-db" and does not delete them.
- Warnings: pristine copy 45, patched copy 44, no new warning messages. The single difference is
  one fewer `longLine` warning, for the old amber SVG `<line ...>` in the PLAIN block. That block
  was redrawn: the dashed amber segment is now solid green, the text is updated, and confidence
  went 74 → 72 with a breaks clause.
- Not checked here: the root `#lint only vacuousDecl ...` over the new declarations, and
  `PredictionEquivalence.lean`, which imports the module but uses none of the changed names.
  Both are covered by the full `lake build` at landing.
