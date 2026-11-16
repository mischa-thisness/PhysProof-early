# s1061 RQ-4: the positivity hypothesis is necessary for a symmetric transfer-matrix square root

**Task:** `claude-rq4-psd-hypothesis-necessity-witness-2026-11-15` (session 1061, Claude Code
worker (Opus 5.5)).
**Informs decision:** `s919-degenerate-restatement-queue` (open; `JOURNAL/continuity/97d8d920-3dd5-4d50-acb9-94a030043a1a.json`),
item **RQ-4** `s919-restate-transfer-sqrt` in
`META/s919-scope/repair/degenerate-relabel/FOLLOWUPS.md`.
**Kind:** META evidence. No in-tree statement, axiom, sorry or count changes. Root import: none.

## The question

RQ-4 proposes replacing the degenerate axiom
`PhysProof.Constructive.transferMatrix_spectral_square_root_exists` (a bare-function square
root, provable as typed) with an honest statement: a self-adjoint, positive square root of the
transfer matrix on L². Its prose says the restated claim needs a positive-definiteness
hypothesis on the kernel, and "without one, the restated claim is **false** for a general
symmetric action". Until now that sentence was prose only. This directory makes it
kernel-checked, on the in-tree definition `PhysProof.Constructive.transferMatrix`.

## What is proved (all sorry-free; `#print axioms` = propext, Classical.choice, Quot.sound)

File: `TransferSqrtPSDNecessity.lean` (namespace `PhysProof.S1061RQ4`). Every one of its 54
declarations carries `#print axioms` and an `assert_pure_kernel` guard; the file imports
`PhysProof.Util.AssertPureKernel`, not `AxiomCarriers` or `AssertNativeCount`.

| Declaration | Statement (informal) |
|---|---|
| `form_nonneg_of_symmetric_sqrt` | For ANY map `T` and ANY measure: if a bare function `A` is symmetric for the μ-weighted pairing `⟪φ,ψ⟫ = ∫ conj φ · ψ d(μ^⊗N)` and `T = A ∘ A`, then `Re ⟪ψ, Tψ⟫ ≥ 0` for all `ψ`. No linearity of `A` is assumed. |
| `transferMatrix_form_nonneg_of_symmetric_sqrt` | The same, stated on the in-tree `transferMatrix G d L β μ S` for every compact group, `d`, `L`, `β`, `μ`, `S`. |
| `T2_apply` | Toy model (`G = Multiplicative (ZMod 2)`, `d = 2`, `L = 1`, uniform probability `μ`, action `S(U,V) = s0` if `U = V` else `s1`): `T ψ = e^{-β s1} · mean ψ + (e^{-β s0} - e^{-β s1})/2 · ψ`. |
| `form_oddState` | On the odd state (`+1`, `-1`), `⟪ψ, Tψ⟫ = (e^{-β s0} - e^{-β s1})/2`. |
| `twoValued_symmetric_sqrt_iff` | On the toy model: a pairing-symmetric square root exists **iff** `e^{-β s1} ≤ e^{-β s0}`, i.e. iff the 2×2 kernel matrix is positive semidefinite. |
| `twoValued_symmetric_sqrt_iff_of_pos` | For `β > 0` the criterion is `s0 ≤ s1`. |
| `twoValued_exists_positive_symmetric_sqrt` | When the criterion holds, the root can be taken symmetric, positive and ℂ-linear (`A = a·mean + b·Id`, `a, b ≥ 0`). |
| **`nonneg_action_no_symmetric_sqrt`** (target 1) | `S = if U = V then 1 else 0` is symmetric AND nonnegative, yet at `β = 1` the transfer matrix has no symmetric square root. Odd eigenvalue `(e⁻¹ − 1)/2 < 0`. |
| **`scout_negative_action_no_symmetric_sqrt`** (target 1, scout's action) | `S = if U = V then 0 else -1`: no symmetric square root. Odd eigenvalue `(1 − e)/2 < 0`. |
| `naive_symmetric_nonneg_restatement_false` | "Every symmetric, nonnegative action gives a transfer matrix with a symmetric square root" is false. |
| **`zero_action_has_symmetric_sqrt`** (target 3, control) | `S ≡ 0`: `T` is the rank-one projection onto constants; it is symmetric, positive and its own square root. |
| `wilsonLike_action_has_symmetric_sqrt` (control) | `S = if U = V then 0 else 1` (nonnegative, minimised on the diagonal like Wilson's): a positive symmetric root exists. |
| `nonneg_action_has_linear_nonsymmetric_sqrt` (control on the symmetry clause) | For the target-1 action a ℂ-**linear** square root exists (coefficient `i·√((1 − e⁻¹)/2)` on the odd mode) and is necessarily not symmetric. |
| `nonneg_action_transferMatrixSquareRootProperty` | The in-tree degenerate property holds for the target-1 action, proved here without the axiom. |

## What it means for RQ-4

1. **The positivity hypothesis is necessary.** Symmetry of the action does not suffice, and
   neither does symmetry plus nonnegativity: the nonnegative, symmetric action `[U = V]` has no
   symmetric root. Nonnegativity is not the discriminant either way: the nonnegative action
   `[U ≠ V]` does have one. What decides is the sign of the kernel's quadratic form, here the
   odd eigenvalue `(e^{-β s0} − e^{-β s1})/2`.
2. **The self-adjointness (or positivity) clause is the load-bearing one.** A restatement that
   asked only for a *linear* square root would still hold for the target-1 action, with no
   positivity hypothesis. So the honest RQ-4 statement must ask for `IsSelfAdjoint A` or
   `0 ≤ A` (as FOLLOWUPS.md proposes), and must carry a reflection-positivity hypothesis on the
   kernel.
3. Physically: an action that rewards *changing* configuration between time slices over
   staying (the antiferromagnetic sign) makes the transfer matrix negative on the odd mode, so
   there is no Hamiltonian `H` with `T = e^{-H}` for one time step. The Wilson action has the
   opposite (ferromagnetic) sign, which is why its reflection positivity (Osterwalder–Seiler)
   is the kind of hypothesis RQ-4 needs.
4. Related in-tree results (none of them is this witness):
   `Constructive.transferMatrix_kernel_quadratic_nonneg` (`TransferMatrix.lean:1117`) proves a
   finite-sum quadratic form of `exp(-β S)` nonnegative from a PSD hypothesis `hkin_psd` on an
   OS kernel decomposition: a candidate shape for the RQ-4 hypothesis.
   `WilsonOSTransferKernel.lean` proves reflection positivity of the Wilson link-reflection Gram
   kernel (its docstring says: not positivity of the lattice transfer matrix).
   `WilsonTransferSquareRoot.lean` gives a ℂ-homogeneous root for separated actions
   `S(U,V) = s(U) + s(V)`, which do not couple adjacent slices; `S ≡ 0` is such a case, while
   the two-valued actions with `s0 ≠ s1` here do couple them.

## What is NOT proved

* **No sufficiency claim beyond the toy model.** The iff holds only for the two-configuration
  slice. Whether reflection positivity plus symmetry yields the honest RQ-4 statement on
  `L²(G^N, Haar)` for a compact Lie group is the RQ-4 build item and is untouched here.
* **Raw functions, not L².** `SpatialLatticeHilbert` is the raw function type, and the pairing
  is a Bochner integral, which is `0` on non-integrable integrands; on a general group Part A is
  informative only for square-integrable states. On the toy model every function is integrable
  and the uniform measure has full support, so raw functions and L² classes agree.
  `PairingSymmetric` asks for less than `IsSelfAdjoint A ∧ 0 ≤ A` on `Lp`, so non-existence of
  a symmetric root implies non-existence of a self-adjoint one; the transfer to an `Lp`-typed
  statement is argued here, not kernel-checked.
* The uniform measure on `ZMod 2` is the normalised Haar measure (standard; not restated in Lean).
* `transferMatrix_spectral_square_root_exists` is neither used nor changed; it stays as the s919
  owner decision left it.

## Negative controls (each a mutant with a passing twin)

In `controls/`. Each mutant differs from its twin in one place.

| Mutant | Change | Expected | Observed |
|---|---|---|---|
| `M1WilsonOddState.lean` | action `[U ≠ V]` instead of `[U = V]`, same route and tactic | fail | fails: `linarith failed`, goal `0 ≤ (1 - Real.exp (-1)) / 2` cannot be refuted |
| `M1WilsonOddStateTwin.lean` | the unmutated script | pass | exit 0 |
| `M2DropSymmetry.lean` | drop the `PairingSymmetric` clause, claim no root at all | fail | fails exactly at `⊢ PairingSymmetric μ2 A` (and the main file proves a linear root exists) |
| `M2DropSymmetryTwin.lean` | keep the clause | pass | exit 0 |
| `M3EvenTestState.lean` | constant test state instead of the odd one | fail | fails: form is `(Real.exp (-1) + 1) / 2 > 0` |

## Reproduce

From the worktree root (main's build must match `origin/main`):

```
lean-check.sh <worktree> META/s1061-rq4-psd-necessity/TransferSqrtPSDNecessity.lean --olean
lean-check.sh <worktree> META/s1061-rq4-psd-necessity/controls/<file>.lean
```

`lean-check.sh` is `/home/mischa/projects/PhysProof-scratch/loop-2026-11-15/lean-check.sh`; it
applies the lakefile options. `--olean` writes the module into the worker overlay so the
controls can `import «META».«s1061-rq4-psd-necessity».TransferSqrtPSDNecessity`.
The receipt `receipt.json` records commands, exit codes, output tails, axioms and hashes.
