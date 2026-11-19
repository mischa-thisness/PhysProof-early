# s1063 RQ-4: the sign of the action is not the criterion for a symmetric transfer-matrix root

**Task:** `claude-rq4-zmod5-sign-not-criterion-2026-11-19` (session 1062 loop, wave 3;
Claude Code worker (Opus 5.5)).
**Informs decision:** `s919-degenerate-restatement-queue` (open;
`JOURNAL/continuity/97d8d920-3dd5-4d50-acb9-94a030043a1a.json`), item **RQ-4**
`s919-restate-transfer-sqrt` in `META/s919-scope/repair/degenerate-relabel/FOLLOWUPS.md`.
It informs that decision and does not decide it.
**Kind:** META evidence. No in-tree statement, axiom, sorry or count changes. Root import: none.

## The question

RQ-4 proposes restating the degenerate axiom
`PhysProof.Constructive.transferMatrix_spectral_square_root_exists` as a self-adjoint,
positive square root of the transfer matrix on L², and says the restatement needs a
hypothesis that makes the kernel positive-definite. `META/s1061-rq4-psd-necessity` made the
necessity kernel-checked on a two-configuration slice (`G = ℤ/2`). On that slice the
criterion it found, `exp(-β s1) ≤ exp(-β s0)`, is for `β > 0` the same as "`S` is minimised
on the diagonal". Its README then argued, numerically and not in Lean, that on `ℤ/5` a
symmetric, nonnegative, diagonal-minimised action gives a transfer matrix with a negative
mode. This directory checks that argument in Lean, carries it to the in-tree L² operator
`TransferMatrixL2.transferL2`, and adds a finite-group theorem saying what the right
criterion is on raw functions.

## What is proved (all sorry-free; `#print axioms` within propext, Classical.choice, Quot.sound)

Three files, namespace `PhysProof.S1063RQ4`. Each declaration carries `#print axioms` and an
`assert_pure_kernel` guard (75 in the first file, instances included; 20 in the second; 15
in the third, added in the repair round).
Both import `PhysProof.Util.AssertPureKernel`, not `AxiomCarriers` or `AssertNativeCount`.
No `native_decide`; the `decide` steps are kernel reductions on `Fin 5`.

### `TransferSignNotCriterion.lean` (the `ℤ/5` counterexample)

Model: `G = Multiplicative (ZMod 5)` with the discrete σ-algebra (Borel for the discrete
topology), `d = 2`, `L = 1` (one spatial link, five configurations labelled by `Fin 5`),
`μ = uniformOn Set.univ`, `β = 1`, and `S(U,V) = s(dist(U,V))`, where `dist` is the distance
on the 5-cycle (values `0, 1, 2`) and `s(0) = 0`, `s(1) = -log(9/10) ≈ 0.105`,
`s(2) = -log(1/100) = log 100 ≈ 4.61`.

| Declaration | Statement (informal) |
|---|---|
| `slicePairing`, `PairingSymmetric`, `form_nonneg_of_symmetric_sqrt`, `no_symmetric_sqrt_of_neg_form` | Verbatim copies (new namespace) of the s1061 generic part: for ANY map `T`, a pairing-symmetric bare-function square root forces `0 ≤ Re ⟪ψ, Tψ⟫` for all `ψ`. Copied because the s1061 file is META, outside main's build, and not present in this sparse worktree. |
| `S5_symm`, `S5_nonneg`, `S5_self`, `S5_diag_lt` | `S` is symmetric, nonnegative, `0` on the diagonal, and strictly larger off it. |
| `sAct_strictMono` | `s(0) < s(1) < s(2)`: `S` strictly increases with distance. |
| `kernel_eq` | The kernel weights `exp(-S)` are exactly `1, 9/10, 1/100` at distances `0, 1, 2` (via `Real.exp_log`); all strictly positive. |
| `transfer_apply`, `form_realState` | For ANY action and ANY `β` on this slice: `T ψ(U) = (1/5) Σ_k exp(-β S(U,k)) ψ(k)`, and the form at a real state is the `5 × 5` double sum over `25`. |
| **`form_testState`** | At `ψ = (1, -4/5, 3/10, 3/10, -4/5)`: `Re ⟪ψ, Tψ⟫ = -2767/62500` exactly (≈ -0.0443). |
| **`zmod5_no_symmetric_sqrt`** | The in-tree `transferMatrix G5 2 1 1 μ5 S5` has no pairing-symmetric square root, linear or not. |
| **`zmod5_sign_not_criterion`** | The bundle: symmetric, nonnegative, strictly diagonal-minimised, negative form, no symmetric root. |
| `naive_diagonal_minimised_restatement_false` | "Every symmetric, nonnegative, strictly diagonal-minimised action on this slice gives a transfer matrix with a pairing-symmetric root" is false. |
| `T5_eigen`, `eigState_ne_zero`, `eigLam_neg` | A nonzero exact eigenvector `(1, a, b, b, a)`, `a = -(1+√5)/4`, `b = (√5-1)/4` (the `j = 2` Fourier mode), with eigenvalue `(109 - 89√5)/1000 < 0`; an `example` checks it is below `-9/100`. |
| `T5_const`, `form_const` (positive control) | The constant state is an eigenvector with eigenvalue `141/250 = 0.564`, and the form there is `141/250 > 0`. The form is not negative everywhere; its sign depends on the state. |

### `TransferL2NotPositive.lean` (the same model on genuine L²; added in the repair round)

It imports the in-tree `PhysProof.Physics.QFT.Constructive.TransferMatrixL2` (on main at the
base) and instantiates its operator `transferL2` at the `ℤ/5` model. It adds no generic L²
theory.

| Declaration | Statement (informal) |
|---|---|
| `continuous_S5`, `T5L2`, `memLp_slice`, `toL2` | `S5` is jointly continuous (discrete space), so `T5L2 := transferL2 μ5 1 S5 _` is the bounded operator on `Lp ℂ 2`; every raw state is in `L²` and has a class `toL2 ψ`. |
| `inner_toL2` | For every raw `ψ`: `⟪toL2 ψ, T5L2 (toL2 ψ)⟫ = slicePairing μ5 ψ (T5 ψ)`, through the in-tree tie `transferL2_coeFn_ae_eq_transferMatrix`. |
| `zmod5_transferL2_form`, `zmod5_transferL2_form_const` | The L² form is `-2767/62500` at the test state and `141/250` at the constant state (positive control). |
| `zmod5_transferL2_isSelfAdjoint` | `T5L2` is self-adjoint (in-tree `transferL2_isSelfAdjoint`, symmetric action). |
| **`zmod5_transferL2_not_isPositive`** | `T5L2` is not positive in Mathlib's sense. |
| **`zmod5_transferL2_no_selfAdjoint_sqrt`**, `zmod5_transferL2_no_positive_sqrt` | No bounded self-adjoint `A` on this `Lp` space has `A * A = T5L2`; in particular no positive one. |
| `zmod5_sqrtTransferL2_eq_zero` | The in-tree `CFC.sqrt` root `sqrtTransferL2` of `T5L2` is Mathlib's junk value `0`. An `example` checks `T5L2 ≠ 0` (in-tree `transferL2_ne_zero`). |
| `naive_L2_restatement_false` | "Every jointly continuous, symmetric, nonnegative, strictly diagonal-minimised action on this slice gives a positive `transferL2`" is false. |
| `zmod5_transferL2_sign_not_criterion` | The bundle on L². |

### `FiniteGroupSqrtCriterion.lean` (the finite-group criterion; the stretch target)

Setting: any finite group `G` (any topology making it a topological group, so compact; any
σ-algebra with measurable singletons), `μ = uniformOn Set.univ`, any `d`, `L`, `β`.

| Declaration | Statement (informal) |
|---|---|
| `transferMatrix_eq_mulVec`, `slicePairing_eq_dotProduct` | The in-tree transfer matrix is multiplication by `kmat U V = c · exp(-β S(U,V))`, `c = |G|^(-N)`; the pairing is `c · (star φ ⬝ᵥ ψ)`. No symmetry needed. |
| `kmat_isHermitian`, `kmat_posSemidef` | `kmat` is Hermitian for symmetric `S`; with a nonnegative form it is positive semidefinite. |
| **`finite_exists_positive_symmetric_sqrt`** | Symmetric `S` and `0 ≤ Re ⟪ψ, Tψ⟫` for all `ψ` give `T = A ∘ A` with `A` pairing-symmetric, ℂ-linear and with nonnegative form: `A` is multiplication by `CFC.sqrt kmat` (Mathlib CFC, `MatrixOrder`). |
| **`finite_symmetric_sqrt_iff`** | For symmetric `S`: a pairing-symmetric square root exists iff the form is nonnegative for every `ψ`. |
| `exists_mul_self_eq_of_isHermitian`, **`finite_exists_linear_sqrt`** | For symmetric `S` a ℂ-LINEAR square root always exists, whatever the sign of the form (complex square roots of the eigenvalues, conjugated by the eigenvector unitary). |
| **`zmod5_has_linear_nonsymmetric_sqrt`** | The `ℤ/5` transfer matrix has a ℂ-linear square root, and it is not pairing-symmetric. |
| `zmod5_form_not_nonneg` | The `ℤ/5` action fails the criterion; an `example` rederives `zmod5_no_symmetric_sqrt` through the iff. |
| `zero_action_has_symmetric_sqrt` (control) | `S ≡ 0` on any finite group: the form is `c² |Σ ψ|² ≥ 0`, so a positive symmetric linear root exists. |
| `pairingSymmetric_comp_self` | `A ∘ A` is pairing-symmetric whenever `A` is, for any measure: only a pairing-symmetric `T` can have such a root. |

## What it means for RQ-4

1. **The sign of `S` is not the criterion.** An action can be symmetric, nonnegative,
   strictly minimised on the diagonal, even strictly increasing with distance, and still give
   a transfer matrix with a negative mode. The `ℤ/2` coincidence in s1061 was special to two
   configurations. Mechanism: the distance-one weight `9/10` is nearly as large as the
   diagonal weight `1`, while the distance-two weight `1/100` is tiny. The `j = 2` Fourier mode
   alternates sign between neighbours. It pays `2 · (9/10) cos(4π/5) ≈ -1.46` from the
   neighbours and gains only `1` from the diagonal, so its eigenvalue is about `-0.45/5 = -0.090`.
2. **On finite groups the right criterion is exactly positivity of the form.** For a
   symmetric action with the uniform measure, a pairing-symmetric root exists iff
   `Re ⟪ψ, Tψ⟫ ≥ 0` for every `ψ`, and then it can be taken positive and linear. This is a
   raw-function, finite-group special case of the in-tree L² criterion
   (`TransferMatrixL2.transferL2_isPositive_iff_scalarPositive` with
   `transferL2_isPositive_iff_exists_sqrt`), and the shape of the hypothesis RQ-4 must
   carry. The iff is about square roots: writing `T = e^{-H}` with a finite `H` needs strict
   positivity, which a positive semidefinite `T` with a zero eigenvalue lacks. For the
   Wilson action the positivity is reflection positivity, which Osterwalder–Seiler derive
   from the positive-type character expansion of `exp(-β S)`; that derivation is cited as
   the s1061 README and FOLLOWUPS.md record it (the primary source was not re-read in this
   run). In-tree, `TransferMatrixL2.wilsonTemporalGauge_transferL2_isPositive` already
   proves L² positivity for the temporal-gauge SU(N) kinetic term with any continuous
   potential (no Gauss-law projection). Nothing in this directory proves a Wilson
   positivity statement.
3. **The symmetry (or positivity) clause is what carries the content.** On `ℤ/5` a ℂ-linear
   square root exists anyway (`zmod5_has_linear_nonsymmetric_sqrt`), and s1062 showed a
   bare-function root exists for every action. A restatement that asks only for linearity
   holds here with no positivity hypothesis. RQ-4 must ask for `IsSelfAdjoint A` or `0 ≤ A`
   (as FOLLOWUPS.md proposes) and carry a positivity hypothesis on the kernel's quadratic
   form, not a sign condition on `S`. On L² this is now kernel-checked for the `ℤ/5`
   action: `zmod5_transferL2_no_selfAdjoint_sqrt` (no bounded self-adjoint root of the
   in-tree `transferL2`) and `naive_L2_restatement_false`; and
   `zmod5_sqrtTransferL2_eq_zero` shows that a `CFC.sqrt`-based statement without the
   positivity hypothesis would silently be about the zero operator there.
4. **Positivity improving is not positivity.** The `ℤ/5` kernel is pointwise strictly
   positive, so `T` is positivity improving. Numerically its largest eigenvalue `0.564`
   belongs to the positive constant mode, as Perron–Frobenius and Jentzsch predict, and that
   eigen-equation is kernel-checked (`T5_const`). The negative mode lives in the rest of the
   spectrum. In-tree, `KernelTransferJentzsch.kernelOperator_isPositivityImproving_of_pos`
   gives positivity improving from a positive kernel. That this conclusion cannot be
   strengthened to a positive operator was already kernel-checked in-tree, on `Bool` with
   the strictly positive symmetric kernel `exp(-σx σy)`:
   `TransferMatrixL2.kernelOp_boolAntiKernel_not_isPositive`,
   `kernelOp_boolAntiKernel_no_positive_sqrt`, `not_forall_symmetric_kernelOp_isPositive`
   and `KernelTransferJentzsch.boolAnti_not_nonneg`. The `ℤ/5` example is not the first
   such counterexample. It strengthens those: the `Bool` action `σx σy` is `1` on the
   diagonal and `-1` off it, so it is maximised on the diagonal and negative, while the
   `ℤ/5` action is nonnegative, strictly minimised on the diagonal and strictly increasing
   with distance, and the example sits on `Constructive.transferMatrix` and on its L²
   operator `transferL2` themselves.

## In-tree prose this witness bears on (reported, not edited)

* `PhysProof/Physics/QFT/Constructive/TransferMatrix.lean`, docstring of
  `transferMatrix_kernel_ne_zero` (docstring lines 203-212 at base `1b787c6a0`), item 3 (line 210): "**OS
  reconstruction:** the kernel positivity ensures reflection positivity", where "kernel
  positivity" is the docstring's subject, pointwise strict positivity of `exp(-β S)`. The
  `ℤ/5` kernel is pointwise strictly positive (`kernel_eq`), yet its quadratic form is
  negative (`form_testState`, and on L² `zmod5_transferL2_not_isPositive`). So pointwise
  positivity does not give positive-definiteness, which is the form of reflection
  positivity the same file's lines 439-441 ask for. The in-tree `Bool` control
  (`TransferMatrixL2.kernelOp_boolAntiKernel_not_isPositive`, see item 4 above) already
  refutes that sentence read literally; the `ℤ/5` witness strengthens the refutation to an
  action that is nonnegative and strictly minimised on the diagonal. It is prose, so no
  theorem is contradicted.
* Lines 424-429 of the same file (the docstring of `transferMatrix_spectral_square_root_exists`:
  "`T` acts as a bounded self-adjoint compact positive integral operator", with no
  hypothesis on the action) were already reported by s1061. `zmod5_sign_not_criterion` is a
  second counterexample, now with an action that is also minimised on the diagonal.
* The PLAIN block of the same file (line 68 at base `1b787c6a0`) says the file proves
  "that on a finite grid pressing it never leaves a negative shadow". The `ℤ/5` model is a
  finite grid whose transfer form is negative (`form_testState`). Read literally, that
  sentence holds only under the PSD hypothesis on the OS decomposition of
  `transferMatrix_kernel_quadratic_nonneg`. Reported, not edited.

## What is NOT proved

* **Nothing beyond finite groups, and the L² groundwork is not ours.** The L² groundwork
  for compact second-countable groups already exists in-tree in `TransferMatrixL2.lean`:
  the bounded operator `transferL2` tied to `transferMatrix`
  (`transferL2_coeFn_ae_eq_transferMatrix`), self-adjointness (`transferL2_isSelfAdjoint`),
  the positivity criterion (`transferL2_isPositive_iff_scalarPositive`) and the CFC root
  (`transferL2_isPositive_iff_exists_sqrt`), with a genuine positive instance
  (`wilsonTemporalGauge_transferL2_isPositive`). Only the restatement of the degenerate
  axiom, the RQ-4 build item, is untouched. The finite-group iff here is for finite groups
  with the uniform measure only.
* **The finite-group iff is on raw functions.** `SpatialLatticeHilbert` is the raw function
  type and the pairing is a Bochner integral. The `ℤ/5` non-existence result is now also
  kernel-checked on `Lp` (`TransferL2NotPositive.lean`: not positive, no self-adjoint
  root), so the earlier "argued, not kernel-checked" transfer is closed for this model.
  `finite_symmetric_sqrt_iff` itself is not restated on `Lp`; its `Lp` counterpart combines
  the in-tree `transferL2_isPositive_iff_scalarPositive` and
  `transferL2_isPositive_iff_exists_sqrt`.
* **The symmetry of `S` is used** in the finite-group iff, to make `kmat` Hermitian.
  Whether non-symmetric actions give a `T` that is not pairing-symmetric but has a
  nonnegative form is not explored.
* **Toy model.** One link, an abelian group, an action chosen by hand. Nothing here is about
  the Wilson action. Its reflection positivity (Osterwalder–Seiler) is cited, not proved
  here; the in-tree temporal-gauge instance is noted in item 2 of "What it means".
* The uniform measure is the normalised Haar measure of a finite group. This is standard
  and not restated in Lean.
* That `0.564` is the LARGEST eigenvalue, and that the spectrum is
  `{0.564, (109 ± 89√5)/1000 (each twice)}`, is numerical (numpy, recorded in `receipt.json`).
  Only the eigen-equations for `141/250` and `(109 - 89√5)/1000` are kernel-checked.
* `transferMatrix_spectral_square_root_exists` is neither used nor changed.

## Negative controls (each mutant has a passing twin)

In `controls/`. M1 to M3 import `TransferSignNotCriterion`, M4 imports
`TransferL2NotPositive` (both compiled with `--olean` first).

| File | Change from the twin | Expected | Observed |
|---|---|---|---|
| `M1PSDWeightTwin.lean` | none (weight `w1 = 9/10`, script of `form_testState_neg`) | pass | exit 0 |
| `M1PSDWeight.lean` | one line: distance-one weight `w1 = 1/2` | fail on arithmetic | exit 1: `unsolved goals ⊢ False` at the claim (the double sum evaluates to a positive number) |
| `M1PSDWeightValue.lean` | the mutant's definitions, claim replaced by the exact value | pass | exit 0: the mutant's form is `+1213/62500` |
| `M2PerronTestStateTwin.lean` | none (rational test state, script of `form_testState`) | pass | exit 0 |
| `M2PerronTestState.lean` | one line: test state `(1,1,1,1,1)` | fail on arithmetic | exit 1: `unsolved goals ⊢ False` (the form there is `141/250`, `form_const`) |
| `M3DropSymmetryTwin.lean` | none (claim keeps `PairingSymmetric μ5 A`) | pass | exit 0 |
| `M3DropSymmetry.lean` | drop the symmetry clause (plus the three edits it forces: the `rintro` pattern, `hA` → `?_`, a closing `· done`) | fail at the symmetry goal | exit 1: `unsolved goals … ⊢ PairingSymmetric μ5 A`; its claim is false by `zmod5_has_linear_nonsymmetric_sqrt` |
| `M4L2FormSignTwin.lean` | none (L² form at the test state `< 0`, script `rw [inner_toL2, form_testState]; norm_num`) | pass | exit 0 |
| `M4L2FormSign.lean` | one line: the claim's inequality flipped to `0 ≤` (what positivity of `T5L2` would give there) | fail on arithmetic | exit 1: `unsolved goals ⊢ False` |

For context, numpy gives the spectra of `T`. With weight `9/10` (the model) they are
`{-0.0900 (×2), 0.3080 (×2), 0.564}`. With weight `1/2` (mutant M1) they are
`{0.0394 (×2), 0.2586 (×2), 0.404}`, all positive, so by `finite_symmetric_sqrt_iff` that
action would have a symmetric root. The positivity of the second spectrum is numerical only.
It is not kernel-checked, and no theorem here relies on it.

## Reproduce

From the worktree root (main's build must match `origin/main`):

```
lean-check.sh <worktree> META/s1063-rq4-sign-not-criterion/TransferSignNotCriterion.lean --olean
lean-check.sh <worktree> META/s1063-rq4-sign-not-criterion/TransferL2NotPositive.lean --olean
lean-check.sh <worktree> META/s1063-rq4-sign-not-criterion/FiniteGroupSqrtCriterion.lean
lean-check.sh <worktree> META/s1063-rq4-sign-not-criterion/controls/<file>.lean
```

`lean-check.sh` is `/home/mischa/projects/PhysProof-scratch/loop-2026-11-15/lean-check.sh`. It
applies the lakefile options. `--olean` writes the first module into the worker overlay, so
the later files and the controls can import
`«META».«s1063-rq4-sign-not-criterion».TransferSignNotCriterion`. `receipt.json` records
commands, exit codes, output tails, axioms and hashes.

## Relation to neighbouring evidence

* `META/s1061-rq4-psd-necessity`: necessity on `ℤ/2`, the two-configuration iff, and the
  `ℤ/5` argument this directory checks in Lean. Its Part A is copied here verbatim.
* `META/s1062-transfer-sqrt-reverify`: the degenerate bare-function property holds for every
  action, so it cannot tell a negative kernel from a positive one.
* In-tree `TransferMatrixL2.lean` (rooted, on main at the base) is the L² groundwork for
  RQ-4. On `Lp ℂ 2` of product measure, for any compact second-countable Borel `G`, a
  probability measure and a jointly continuous action (so also finite groups with the
  uniform measure), it proves `transferL2_coeFn_ae_eq_transferMatrix` (the tie to
  `Constructive.transferMatrix`), `transferL2_isSelfAdjoint`,
  `transferL2_isPositive_iff_scalarPositive`, `transferL2_isPositive_iff_exists_sqrt`
  (positive iff exactly one positive square root, via `CFC.sqrt`) and
  `wilsonTemporalGauge_transferL2_isPositive`. Its `Bool` control
  (`kernelOp_boolAntiKernel_not_isPositive`) already shows a strictly positive symmetric
  kernel can give a non-positive operator. What this package adds beyond it: (a) it works
  on the raw-function `Constructive.transferMatrix` itself, where the degenerate axiom
  lives; (b) its necessity direction (from s1061 Part A) rules out non-linear
  `PairingSymmetric` roots, not only bounded self-adjoint ones; (c) the `ℤ/5` action is
  nonnegative, strictly diagonal-minimised and increasing with distance, so it defeats
  every sign condition, not only symmetry; (d) `TransferL2NotPositive.lean` instantiates
  `transferL2` at that action. `finite_symmetric_sqrt_iff` is a raw-function,
  finite-group special case of the in-tree L² criterion.
* In-tree `WilsonTransferL2SquareRoot.lean` builds a positive self-adjoint root by CFC on
  genuine L², for the glued Wilson reflection kernel operator; `TransferMatrixL2` shows it
  is an instance of `kernelOp` (`wilsonTransferL2_transfer_eq_kernelOp`). `TransferMatrix.lean:1117`
  (`transferMatrix_kernel_quadratic_nonneg`) proves a finite-sum quadratic form nonnegative
  from a PSD hypothesis on an OS decomposition, a candidate shape for RQ-4's hypothesis.

## Corrections to the first round's live-feed events (events are append-only)

* The `explain` event (`633a56e2`, 2026-11-19T04:45:09Z) said that on finite groups the kernel check proves the
  criterion "exactly right" for what licenses `T = e^{-H}`. What is proved is narrower: for a
  symmetric action, a pairing-symmetric square root exists iff the form is nonnegative
  (`finite_symmetric_sqrt_iff`). Writing `T = e^{-H}` with a finite `H` needs more, strict
  positivity: a positive semidefinite `T` with a zero eigenvalue has a symmetric square root
  but no logarithm.
* The `struggle` event (`d1317855`, 2026-11-19T04:46:58Z) called the `Lp` transfer on a Lie group "exactly the RQ-4
  build item" and did not mention the in-tree L² groundwork. The operator-level L²
  criterion already exists in `TransferMatrixL2.lean` (see "Relation to neighbouring
  evidence"); only the restatement of the axiom is the RQ-4 build item. The first round's
  README and commit `dd3ea5387` ("Boundary" paragraph) made the same omission; this README
  and the repair-round commit replace them.
