# s919 landing `eigen`: `hermitian_eigenvalues₀_continuous` retired by proof

Apply from the repo root: `git apply META/s919-scope/landing/eigen/eigen.patch`
(`git apply --check` passes against the tree at HEAD aef777dde, where the file's
sha256 is `0b4b0ab3…610cb1`). The patch touches only
`PhysProof/Foundations/ComputableAnalysis/NeuralGapDetection.lean`. The clean
patched file is `staged/NeuralGapDetection.lean`.

## What the patch does

- `axiom hermitian_eigenvalues₀_continuous` becomes `theorem hermitian_eigenvalues₀_continuous`.
  It keeps the same name, and its signature lines are byte-identical: the only
  change is the keyword and the added ` := by` (checked by a diff of the
  extracted signatures). Its closure is `[propext, Classical.choice, Quot.sound]`.
  It contains no sorry, admit or native_decide.
- 20 public helpers sit just above the theorem in the new namespace
  `PhysProof.WeylPerturbation`, which is not used anywhere else in the tree. The
  helpers are `qf`, `espan`, `IsNeg`, the inertia lemmas
  `finrank_le_count_of_isNeg` and `exists_isNeg_finrank_eq_count`,
  `count_le_count`, `count_eq_count₀`, `antitone_lt_iff`, `eigenvalues₀_le`,
  `qf_sub_le`, `continuous_toEuclideanCLM`, and **`weyl`**:
  `|λₖ(B) − λₖ(A)| ≤ ‖toEuclideanCLM (B − A)‖`. A distinct sub-namespace is
  needed because `PhysProof.Hermitian.*` in `CauchyInterlacing.lean` already
  holds `toEuclideanLin_eigenvectorBasis` and similar names over ℂ, and the two
  would collide at the root import.
- `import PhysProof.Util.AssertPureKernel` is added explicitly. It was already in
  the transitive closure via NeuralApproximation.
- In-file guards are added to the existing `Sorry regression guards` block:
  `assert_no_sorry` for the theorem and for `WeylPerturbation.weyl`, and
  `assert_pure_kernel` for the theorem, `WeylPerturbation.weyl`,
  `continuous_gapExtendedScalar`, `continuous_gapExtended`,
  `spectralGapMatrix_continuous_unconditional`,
  `continuous_gapExtendedScalar_unconditional` and
  `continuous_gapExtended_unconditional`. The patch also adds
  `#print axioms PhysProof.hermitian_eigenvalues₀_continuous` to the audit list.
- Every docstring or comment in the file that called it an axiom or debt was
  rewritten to the past tense or the "an axiom until session 919" form. That
  covers the dashboard `desc`/`relevance`, the module doc, the NARRATIVE, the
  s344/345/346 slice docstrings, the n ≤ 4 section, the
  `_unconditional`/`_for_n_le_4` docstrings, the comment in
  `continuous_gapExtendedScalar`, the main-theorem docstring (whose stale
  `multivariate_UAT_relu_mlp_certified` "axiom" is now the current
  `universal_approximation_certified_unconditional`) and the `#print axioms`
  comments.

**Reuse of `Analysis/Hermitian/CauchyInterlacing.lean` was checked and not done.**
There is no import cycle: CauchyInterlacing imports only Mathlib and `Util`, and
it is not in NeuralGapDetection's closure. But every lemma there is stated for
`Matrix (Fin m) (Fin m) ℂ`. Applying it to a real symmetric matrix needs a
complexification bridge, namely the eigenvalue multiset of `A.map ofReal` against
that of `A`, via `charpoly_map` and `IsHermitian.charpoly_eq`. That bridge exists
nowhere, so the real-scalar inertia lemmas are restated in-file (the verified
probe route). Possible later dedupe (L2): generalise CauchyInterlacing to
`RCLike 𝕜` and derive both.

## Compile evidence (all via `probe.sh`)

| file | rc | result |
|---|---|---|
| `NeuralGapDetectionPristine.lean` | 0 | 3 warnings (`pristine.out`) |
| `NeuralGapDetectionPatched.lean` (patched + audit block) | 0 | 3 warnings, identical to pristine (`patched.out`) |
| `…PristineLint.lean` / `…PatchedLint.lean` (adds `relaxedAutoImplicit false` + `linter.mathlibStandardSet true`, as the lakefile does) | 0 / 0 | 23 / 23 warnings (see note 1) |
| `LintRunPristine.lean` / `LintRunPatched.lean` (project `#lint only vacuousDecl …` + Mathlib `#lint`) | 1 / 1 | project linters 0 / 0. Mathlib `#lint`: pristine 2 (docBlame on the axiom, unusedArguments `gapExtended`), patched 1 (`gapExtended` only, pre-existing) |
| `PinsOnPatched.lean` (proposed root pins + NeuralGapAxiomAudit's 3 pins, on the patched module) | 0 | all pass |
| `PinsOnPristineNegControl.lean` (same pins, on the pristine module) | 1 | negative control: 8 of the 9 proposed pins error (see note 2) |
| `RetiredNegControlRepointed.lean` | 1 | errors as required (see the negative-control section) |

1. The lint-mode warning lists differ only in the three pre-existing over-length
   header lines (dashboard `desc`, `relevance` and the NARRATIVE line), whose text
   changed. The patch adds no over-length line (checked with
   `awk 'length>100'`: the same 7 header lines in both files) and no unused
   variable.
2. The 8 pins that error on pristine are `assert_axiom_retired`, all 7
   `assert_pure_kernel` (one is the unknown `WeylPerturbation.weyl`), and none
   of the `assert_no_sorry` lines. `assert_no_sorry` on the axiom passes in both
   modules, as expected. So the proposed pins are load-bearing.

The audit block appended to `NeuralGapDetectionPatched.lean` (not part of the
patch) reports:

- `PhysProof.hermitian_eigenvalues₀_continuous is a THEOREM`
- `axioms named *hermitian_eigenvalues₀_continuous in env: []`

## Measured closure changes (`#print axioms`; K3 = propext, Classical.choice, Quot.sound)

| declaration | before (`pristine-closure.out`) | after (`patched.out`) |
|---|---|---|
| `PhysProof.hermitian_eigenvalues₀_continuous` | axiom (K3 + itself) | **K3** (theorem) |
| `PhysProof.continuous_gapExtendedScalar` | K3 + hermitian_eigenvalues₀_continuous | **K3** |
| `PhysProof.continuous_gapExtended` | K3 + hermitian_eigenvalues₀_continuous | **K3** |
| `PhysProof.spectralGapMatrix_continuous_unconditional` | K3 + hermitian_eigenvalues₀_continuous | **K3** |
| `PhysProof.continuous_gapExtendedScalar_unconditional` | K3 + hermitian_eigenvalues₀_continuous | **K3** |
| `PhysProof.continuous_gapExtended_unconditional` | K3 + hermitian_eigenvalues₀_continuous | **K3** |
| `PhysProof.neural_extends_bf_gap_detection_unconditional` | K3 + hermitian_eigenvalues₀_continuous + multivariate_continuous_to_shallow_relu_uat_axiom | K3 + **multivariate_continuous_to_shallow_relu_uat_axiom** only |
| `PhysProof.WeylPerturbation.weyl` (new) | — | K3 |

These 7 are exactly the carriers listed under
`PhysProof.hermitian_eigenvalues₀_continuous` in `.axiom-closure-census.json`.
After landing, that carrier key disappears and 6 of the 7 leave the impure set.
`neural_extends_bf_gap_detection_unconditional` stays impure until the
shallow-ReLU UAT landing also lands. If it does, add
`assert_pure_kernel PhysProof.neural_extends_bf_gap_detection_unconditional` to
the root. Regenerate the census with `make axiom-carriers` and
`.axiom-stratification.json` (lines 317, 1685, 1736 name the axiom) with their
generators. Do not hand-edit either.

## 1. `PhysProof.lean` root pins to add

Add these in the style of the s918 Nelson block (e.g. after it, or beside the
s913 retirements):

```lean
-- ============================================================
-- `hermitian_eigenvalues₀_continuous` is a theorem (session 919)
-- ============================================================
-- Weyl's eigenvalue continuity was a Mathlib-debt axiom from s250
-- (NeuralGapDetection.lean). s919 proved it for every n and k, under the same name
-- and with the same statement, by Weyl's perturbation inequality
-- (`WeylPerturbation.weyl`, the inertia / dimension-count argument over ℝ). The name
-- may not come back as an axiom, and the theorem and the five consumers that carried
-- it are pure kernel.
assert_axiom_retired "PhysProof.hermitian_eigenvalues₀_continuous"
assert_no_sorry PhysProof.hermitian_eigenvalues₀_continuous
assert_pure_kernel PhysProof.hermitian_eigenvalues₀_continuous
assert_pure_kernel PhysProof.WeylPerturbation.weyl
assert_pure_kernel PhysProof.continuous_gapExtendedScalar
assert_pure_kernel PhysProof.continuous_gapExtended
assert_pure_kernel PhysProof.spectralGapMatrix_continuous_unconditional
assert_pure_kernel PhysProof.continuous_gapExtendedScalar_unconditional
assert_pure_kernel PhysProof.continuous_gapExtended_unconditional
```

All 9 lines compile against the patched module (`PinsOnPatched.lean`, rc 0).

## 2. Ledger entry to remove from `PhysProof/Axioms/MathLibDebt.lean`

The entry is in `mathlibDebtItems`, **lines 247–265** at HEAD. Line numbers may
shift if the parallel relu/UAT landings edit lines 222 or 1158 first, so match
on the text. Remove exactly:

```
    "hermitian_eigenvalues₀_continuous",
      -- Weyl 1912 / Bhatia VI.2.1. Continuity of Hermitian eigenvalues in
      -- matrix entries. Closes neural_extends_bf_gap_detection_unconditional
      -- via the symmetrization bridge. Sessions 344+345 proved the slices
      -- k = ⟨n-1, _⟩ (smallest, s344) and k = ⟨0, _⟩ (largest, s345 Stream A)
      -- redundantly via Rayleigh-iInf/iSup.
      -- Charter (s397, in-house) retirement plan:
      --   * PhysProof/Analysis/Hermitian/CourantFischerMinMax.lean
      --     (NEW, ~200 LOC, charter Layer 1): Courant-Fischer min-max
      --     formula λₖ(A) = min_{V dim k+1} max_{x ∈ V, ‖x‖=1} ⟨x, Ax⟩
      --     for Hermitian A, with the subspace-restriction parametric
      --     form. Builds on Mathlib's Rayleigh quotient infrastructure
      --     (InnerProductSpace/Rayleigh.lean) which already covers
      --     smallest and largest cases. The intermediate-k case
      --     (related: the former courant_fischer_intermediate_k_axiom,
      --     discharged s396 and deleted by ST-A8) follows by
      --     induction on k via eigenvectorBasis + orthogonal-complement
      --     restriction. Closes via continuity of finite-dim min-max
      --     of continuous family of bounded operators.
```

Suggested replacement, a comment in the s913 `RETIRED` style:

```
    -- RETIRED s919: `hermitian_eigenvalues₀_continuous` (session 250; Weyl 1912 /
    -- Bhatia VI.2.1) is a THEOREM since s919, same name and same statement, in
    -- PhysProof/Foundations/ComputableAnalysis/NeuralGapDetection.lean. Route: Weyl's
    -- perturbation inequality `WeylPerturbation.weyl` by the inertia (dimension-count)
    -- argument over ℝ, not the Courant–Fischer plan above it; no new import.
```

`mathlibDebtCount` (`mathlibDebtItems.length`, line 1184) drops by one. No
`.lean` or `.py` file asserts its value.

## 3. Negative control that must be re-pointed

`META/sturm-interlace-s906/probe_retired_negcontrol3.lean` is a **tracked**
file. It is pinned to this axiom
(`assert_axiom_retired "hermitian_eigenvalues₀_continuous"` with
NeuralGapDetection imported), and its own comment says that if it ever compiles
clean, its subject was retired. After this landing it will compile clean
(vacuously): the same command passes in `PinsOnPatched.lean`. Re-point it at a
live axiom that no s919 landing is retiring. Recommended:
`PhysProof.minlos_extension_axiom`, which the sweep rates CONSISTENT_GENUINE with
a retirement cost of about 4k LOC, so it will stay. Replace the import of
NeuralGapDetection with `import PhysProof.Analysis.Measure.Cylindrical` and the
assertion with `assert_axiom_retired "PhysProof.minlos_extension_axiom"`.
`RetiredNegControlRepointed.lean` validates this: rc 1, with the required
`assert_axiom_retired failed … PhysProof.minlos_extension_axiom` error. The
fallback subject is `PhysProof.constructive_yang_mills_existence_axiom`
(Targets/YangMillsMassGap.lean), which has a heavier import. Keep the decayed
control's history in the comment, as was done for negcontrol2.

The prose that names the old subject also needs updating with the re-point:
`PhysProof/Util/AxiomCarriers.lean:592-595`, "`probe_retired_negcontrol3.lean`
is the live replacement, pinned to `hermitian_eigenvalues₀_continuous`, which is
still declared; …".

## 4. `PhysProof/Foundations/ComputableAnalysis/NeuralGapAxiomAudit.lean`: pins go vacuous

The three `assert_not_axiom … uses hermitian_eigenvalues₀_continuous` lines
(lines 68–70) still compile after landing, because the name resolves to the
theorem. But `collectAxioms` can never contain a theorem, so they can no longer
fail: they become gates that cannot fail (s852). Options for the owner:

- (a) Replace them with `assert_pure_kernel` on the same three `_for_n_le_4`
  theorems. These are pure K3 in the patched copy, and that is the stronger
  claim.
- (b) Retire the file, since the root pins in section 1 now cover the consumers.

The stale prose in that file is at lines 13–14 (dashboard `desc`/`relevance`),
22–25 (header) and 28–40 (NARRATIVE, which calls it "the Mathlib-debt axiom").

## 5. Stale prose outside the target file

- `PhysProof/Targets/NeuralVerification.lean`:
  - 1027 and 1033–1034: the `spectralGapMatrix_continuous_split` docstring says
    the n−2 slice "genuinely requires the Mathlib-debt axiom
    `hermitian_eigenvalues₀_continuous`" and that it is "Mathlib-debt axiom,
    still required for the second-smallest slice".
  - 1133–1134: a comment says "a new Mathlib-debt axiom
    `hermitian_eigenvalues₀_continuous`". Line 1133 also calls
    `multivariate_UAT_relu_mlp_certified` a Mathlib-debt axiom, which it has not
    been since its own earlier retirement.
  - 1298 and 1300: the same two claims ("Weyl perturbation, Mathlib-debt").
- `scripts/axiom-stratification.py`:
  - 139–140 and 396–397 use `hermitian_eigenvalues₀_continuous` in
    `NeuralGapDetection.lean` as the present-tense example of a debt axiom
    declared next to its consumer. Swap in another live example, such as
    `transferMatrix_spectral_square_root_exists` in `TransferMatrix.lean`, which
    is already cited there.
  - Line 69 is historical and can stay.
- `dashboard/src/html/glossary.js`:
  - 738 (Weyl entry: "carries one local Mathlib-debt axiom
    `hermitian_eigenvalues₀_continuous` (general n) … live only in the n ≥ 5
    fallback").
  - 1514 (UAT entry: "carries exactly one local axiom,
    `hermitian_eigenvalues₀_continuous` … live only in the n ≥ 5 fallback").
  - Code change: needs `make deploy`, not `make end`.
- `Papers/modules/PhysProof_Foundations_ComputableAnalysis_NeuralGapDetection.html`:
  - 109–114 ("axiom `hermitian_eigenvalues₀_continuous` … an honest
    assumption, not a proved theorem").
  - 229–233 ("Open problem (general mid-index continuity, n ≥ 5)", now solved).
  - Regenerate via the papers export (`scripts/export-papers-html.py` /
    `generate-papers.py`). Note that `.papers-db` lags module pages.
- `Papers/modules/PhysProof_Axioms_MathLibDebt.html:151` ("The axiom
  `hermitian_eigenvalues₀_continuous` asserts …").
- `Papers/modules/PhysProof_Targets_NeuralVerification.html:214` (mirrors the
  NeuralVerification prose).
- Historical, published, or record documents. Leave them as they are, or add a
  dated note only if the owner wants one:
  - `docs/milestones/LUCID-700-DONE.md:91,110,298`
  - `Papers/yang-mills/predrafting/03-axiom-use-counts.md:110,148`
  - `Papers/yang-mills/index.html:1188`
  - `Papers/awareness/figures/fig5-axiom-stratification.svg:42`
  - JOURNAL/heartbeat entries

## 6. Interaction with the parallel s919 landings

- The shallow-ReLU UAT landing (NeuralApproximation.lean) and the relu landing
  (CybenkoLemma1.lean) are independent of this patch. Neither touches
  NeuralGapDetection.lean.
- The main-theorem docstring now says the UAT closure "carried … when session
  919 measured it". That stays true whichever lands first.
- If the UAT axiom is retired, `neural_extends_bf_gap_detection_unconditional`
  becomes pure K3. Re-measure it and pin it at the root.
- The MathLibDebt ledger edits from all three landings are separate entries, at
  lines 222, 247 and 1158. Merge them from whole blobs, and do not trust a clean
  automerge (s917).
