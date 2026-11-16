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

File: `TransferSqrtPSDNecessity.lean` (namespace `PhysProof.S1061RQ4`). All 55 of its
declarations, the four instances included, carry `#print axioms` and an `assert_pure_kernel`
guard; the file imports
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
| **`zero_action_has_symmetric_sqrt`** (target 3, control) | `S ≡ 0`: `T` is the rank-one projection onto constants; it is symmetric, has a nonnegative form, is ℂ-linear and is its own square root. |
| `wilsonLike_action_has_symmetric_sqrt` (control) | `S = if U = V then 0 else 1` (nonnegative, minimised on the diagonal like Wilson's): a root exists that is symmetric, ℂ-linear and has a nonnegative form. |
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
3. Physically, on this two-configuration model: an action that rewards *changing*
   configuration between time slices over staying (`s1 < s0`, the antiferromagnetic sign)
   makes the transfer matrix negative on the odd mode, so there is no Hamiltonian `H` with
   `T = e^{-H}` for one time step. Here, and only here, the sign of `s1 − s0` and positivity
   of the kernel coincide. In general they do not: an action that is symmetric, nonnegative
   and minimised on the diagonal can still give a kernel with a negative mode (the `ZMod 5`
   example under "What is NOT proved"). The hypothesis RQ-4 needs is positivity of the
   kernel's quadratic form, not the sign or diagonal-minimality of `S`. For the Wilson action
   that positivity is reflection positivity, which Osterwalder–Seiler derive from the
   positive-type character expansion of `exp(−β S)`; it is cited here, not proved.
4. In-tree prose this witness refutes: `PhysProof/Physics/QFT/Constructive/TransferMatrix.lean`
   lines 424–429 (docstring of `transferMatrix_spectral_square_root_exists`) says that for
   `d ≥ 2` and `L ≥ 1` "the transfer matrix `T` acts as a bounded self-adjoint compact
   positive integral operator", with no hypothesis on the action. `nonneg_action_no_symmetric_sqrt`
   (`d = 2`, `L = 1`, `β = 1`) is a kernel-checked counterexample to the positivity part. The s919
   scope note just above that prose already calls it the intended content rather than the
   axiom's statement, so this is not a contradiction with the records; it is prose the RQ-4
   restatement must correct (it should carry the positivity hypothesis that lines 439–441 of the
   same docstring already mention).
5. Related in-tree results (none of them is this witness):
   `Constructive.transferMatrix_kernel_quadratic_nonneg` (`TransferMatrix.lean:1117`) proves a
   finite-sum quadratic form of `exp(-β S)` nonnegative from a PSD hypothesis `hkin_psd` on an
   OS kernel decomposition: a candidate shape for the RQ-4 hypothesis.
   `WilsonOSTransferKernel.lean` proves reflection positivity of the Wilson link-reflection Gram
   kernel (its docstring says: not positivity of the lattice transfer matrix).
   `WilsonTransferL2SquareRoot.lean` builds an honest positive, self-adjoint square root by
   the continuous functional calculus on genuine complex L², but for the glued Wilson
   reflection kernel operator `exp(−β S(glue X Y))` on half-configurations of the side-four
   torus (`WilsonTransferL2.transfer`), not for `Constructive.transferMatrix`.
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
* **The sign of `S` is not the criterion in general (argued, not kernel-checked).** Take
  `G = ZMod 5` (multiplicative), `d = 2`, `L = 1`, uniform `μ`, `β = 1`, and
  `S(U,V) = s(dist(U,V))` with `s(0) = 0`, `s(1) = −log 0.9 ≈ 0.105`, `s(2) = −log 0.01 ≈ 4.61`.
  This action is symmetric, nonnegative and strictly minimised on the diagonal. `T` is a
  circulant with eigenvalues `(1/5)(1 + 1.8 cos(2πj/5) + 0.02 cos(4πj/5))`; for `j = 2, 3`
  this is `≈ −0.090 < 0`. Every function on a finite set is integrable, so Part A applies
  and there is no symmetric square root. The arithmetic is checked numerically (recorded in
  `receipt.json`), not in Lean.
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

## Review repairs (session 1061, repair round)

An independent review found six minor issues; all are fixed here, and no statement was
weakened.

* `zero_action_has_symmetric_sqrt` and `wilsonLike_action_has_symmetric_sqrt` said "ℂ-linear"
  in their docstrings without stating it. Both now carry the linearity conjunct
  (`∀ c φ ψ, A (fun V => c * φ V + ψ V) = fun V => c * A φ V + A ψ V`), so the statements got
  stronger and match their docstrings.
* The `IsProbabilityMeasure μ2` instance was anonymous and unguarded. It is now named
  `instIsProbabilityMeasureμ2` and carries `#print axioms` and `assert_pure_kernel`, so all 55
  declarations are guarded. Its axioms were standard before and still are.
* The physics gloss (item 3 above) said in effect that the sign of `S` decides. That holds only
  on the two-configuration model; it is now scoped, with a `ZMod 5` counterexample to the
  general reading and Wilson reflection positivity marked as cited. The live-feed `explain`
  event from the first round (`cb05e1ba-abf4-4ee2-86b8-62759306eaee`, "that sign is what
  reflection positivity encodes") cannot be edited; this paragraph and `receipt.json`
  record the correction.
* The `figure` event attached to the first round's `proved` emit carries the caption "this
  pushes the boundary of what has been rigorously proved". That caption is the template
  default in `scripts/svg_physics_common.py` (the `frontier` entry), not a claim of this
  work, which is a kernel-checked two-configuration counterexample of textbook linear algebra.
  Changing the template is outside this claim's owned paths.
* `events_emitted` in the receipt now counts the auto-generated figure event.
* Item 4 above now names the `TransferMatrix.lean` prose that this witness refutes.
