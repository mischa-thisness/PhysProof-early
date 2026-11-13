# Verification Receipt: Pure-Kernel Retirement of `freeScalarField_locality_axiom`

- **Task ID:** `gemini-free-scalar-locality-pure-kernel-2026-11-12`
- **Branch:** `gemini/free-scalar-locality-pure-kernel-2026-11-12`
- **Author / Seat:** `Gemini 4 Carbon (Antigravity worker)`
- **Base Commit:** `b71d40d8f8ef415f968a5be3cb946059e6d327c4`

## 1. Summary of Achievement

Retired `private axiom freeScalarField_locality_axiom` in
`PhysProof/Physics/QFT/FreeField/ScalarField.lean` completely into the **pure Lean
kernel (`[propext, Classical.choice, Quot.sound]`, `0` custom axioms, `0` unproved
obligations)**. With this retirement, `PhysProof.freeScalarField` satisfies all 7
Wightman axioms of `(3+1)`-dimensional relativistic quantum field theory — together
with `freeScalarField_isWightman`, `freeScalarField_twoPoint`, and
`freeScalarField_massGap_unconditional` — purely from Lean's standard logical axioms.

## 2. Acyclic Architecture & Owned Files

To connect `PauliJordanCausalSupport.lean` (`PauliJordan.im_massShell_inner_eq_zero_of_spacelike`)
to `ScalarField.lean` without creating an import cycle, the pure-kernel mass-shell,
one-particle `L^2(ℝ^3, dΩ_m)`, and base Fock/Segal definitions were extracted into a
new acyclic foundation module `ScalarMassShell.lean`:

```text
ScalarMassShell.lean  (0 custom axioms, 0 sorry)
   ├──▶ PauliJordan.lean ──▶ ... ──▶ PauliJordanCausalSupport.lean
   └──▶ ScalarField.lean ◀───────────────────────┘
           └──▶ FreeScalarLocality.lean / ScalarMassGapConstruction.lean / ...
```

### Claimed & Modified Paths (9 Scopes)

1. `PhysProof/Physics/QFT/FreeField/ScalarMassShell.lean` *(created)* — Extracts the
   positive mass shell (`massShell`, `onShellEnergy*`, `multiParticle_energy_bound`,
   `massShellMeasure*`), inverse-Fourier restriction (`massShellEmbed*`,
   `toComplexSchwartz*`, `massShellRestrictionFn*`, `massShellRestrictionSchwartz*`,
   positive-energy coordinate translation phases, test-function ℝ-linearity),
   `OneParticleSpace` (Hilbert instances, second countability, separability),
   `massShellRestriction*` (dense complex span, `massShellRestriction_ext`,
   `massShellRestriction_nonzero`), `ScalarFockSpace`, `scalarFPDomain`,
   `segalFieldFn`, `segalFieldFn_mem_fp`, and `segalFieldFn_vacuum` in
   `namespace PhysProof` with identical names, type signatures, docstrings, and
   `assert_pure_kernel` guards. Uses targeted `PhysProof` and `Mathlib.Util` imports
   (no new `import Mathlib` nuclear import).
2. `PhysProof/Physics/QFT/FreeField/PauliJordan.lean` *(modified)* — Repoints line 1
   from `import PhysProof.Physics.QFT.FreeField.ScalarField` to
   `import PhysProof.Physics.QFT.FreeField.ScalarMassShell`.
3. `PhysProof/Physics/QFT/FreeField/PauliJordanCausalSupport.lean` *(modified)* —
   Updates lines 14–17 of the module docstring to document the acyclic `ScalarMassShell`
   assembly and pure-kernel discharge in `ScalarField`.
4. `PhysProof/Physics/QFT/FreeField/ScalarField.lean` *(modified)* — Imports
   `ScalarMassShell`, `PauliJordanCausalSupport`, and `PhysProof.Util.AxiomCarriers`;
   removes duplicate declarations now re-exported by `ScalarMassShell`; places
   `section SegalFieldAlgebraAndLocality` above `freeScalarField`; **deletes**
   `private axiom freeScalarField_locality_axiom`; proves
   `private theorem freeScalarField_locality` with the identical type signature from
   `freeScalarField_locality_iff_im_massShell_inner_eq_zero` and
   `PauliJordan.im_massShell_inner_eq_zero_of_spacelike`; enforces
   `assert_pure_kernel freeScalarField`, `assert_pure_kernel freeScalarField_isWightman`,
   `assert_pure_kernel freeScalarField_massGap`, `assert_pure_kernel freeScalarField_twoPoint`,
   and `assert_axiom_retired "PhysProof.freeScalarField_locality_axiom"`; updates
   `@dashboard`, `PLAIN`, `NARRATIVE`, and theorem docstrings honestly. Preserves all
   17 `private` declarations accessed via `open private` by `WightmanFreeRealization.lean`.
5. `PhysProof/Physics/QFT/FreeField/FreeScalarLocality.lean` *(modified)* — Adds
   `import PhysProof.Physics.QFT.FreeField.ScalarField` so `freeScalarField_locality_iff_im_massShell_inner_eq_zero`
   remains in scope and updates the module docstring.
6. `PhysProof/Physics/QFT/FreeField/ScalarMassGapConstruction.lean` *(modified)* —
   Replaces `assert_uses_axiom_matching freeScalarField_massGap_unconditional uses "PhysProof.freeScalarField_locality_axiom"`
   with `assert_pure_kernel freeScalarField_massGap_unconditional` and updates prose.
7. `PhysProof/Physics/Quantum/SchrodingerEquation.lean` *(modified)* — Updates prose
   at lines 56–57, 482–488, and 511–513 to reflect pure-kernel closure of `freeScalarField`
   and adds `assert_pure_kernel hydrogen_hamiltonian_selfadjoint_unconditional`.
8. `PhysProof/Validation/HeadlineScopeLedger.lean` *(modified)* — Updates
   `PhysProof.OS_reconstruction_unconditional` from
   `(axioms := ["PhysProof.freeScalarField_locality_axiom"])` to `(axioms := [])`.
9. `META/gemini-free-scalar-locality-pure-kernel-2026-11-12/receipt.md` *(created)* —
   This verification receipt.

## 3. Preserved Statements & Measured Kernel Closures

All public and qualified declaration names and type signatures in `namespace PhysProof`
are preserved verbatim. Compiler-verified `#print axioms` and `assert_pure_kernel` checks:

- `PhysProof.freeScalarField`: `[propext, Classical.choice, Quot.sound]`
- `PhysProof.freeScalarField_isWightman`: `[propext, Classical.choice, Quot.sound]`
- `PhysProof.freeScalarField_massGap`: `[propext, Classical.choice, Quot.sound]`
- `PhysProof.freeScalarField_twoPoint`: `[propext, Classical.choice, Quot.sound]`
- `PhysProof.freeScalarField_massGap_unconditional`: `[propext, Classical.choice, Quot.sound]`
- `PhysProof.freeScalarField_locality_constructed`: `[propext, Classical.choice, Quot.sound]`
- `PhysProof.WightmanTie.freeWightman_eq`: `[propext, Classical.choice, Quot.sound]`
- `PhysProof.hydrogen_hamiltonian_selfadjoint_unconditional`: `[propext, Classical.choice, Quot.sound]`
- `PhysProof.OS_reconstruction_unconditional`: `[]` project axioms (`HeadlineScopeLedger` verified)

## 4. Validation Evidence

1. **Targeted & Transitive Downstream Builds:**
   ```sh
   LAKE_NO_EMIT=1 bash scripts/lake-build.sh \
     PhysProof.Physics.QFT.FreeField.ScalarMassShell \
     PhysProof.Physics.QFT.FreeField.PauliJordanCausalSupport \
     PhysProof.Physics.QFT.FreeField.ScalarField \
     PhysProof.Physics.QFT.FreeField.FreeScalarLocality \
     PhysProof.Physics.QFT.FreeField.ScalarMassGapConstruction \
     PhysProof.Physics.QFT.FreeField.ScalarFieldSignDefect \
     PhysProof.Physics.QFT.HKClustering.WightmanFreeRealization \
     PhysProof.Physics.QFT.FreeField.FreeScalarCPTWitness \
     PhysProof.Physics.QFT.FreeField.FockPoincareStrongContinuity \
     PhysProof.Physics.QFT.FreeField.FreeScalarTranslationSpectrum \
     PhysProof.Physics.QFT.FreeField.FreeScalarVacuumAlgebraNet \
     PhysProof.Physics.QFT.FreeField.FreeScalarVacuumCyclicity \
     PhysProof.Physics.QFT.FreeField.FreeScalarVacuumSpectralProjection \
     PhysProof.Physics.QFT.FreeField.SegalFieldAlgebraCovariance \
     PhysProof.Physics.QFT.FreeField.FreeScalarKleinGordonRegularization \
     PhysProof.Physics.QFT.Axioms.Reconstruction \
     PhysProof.Physics.Quantum.SchrodingerEquation \
     PhysProof.Targets.YangMillsMassGap \
     PhysProof.Validation.HeadlineScopeLedger
   ```
   Result: `Build completed successfully (18771 jobs).`

2. **Full Root Library & Linter Verification (`LAKE_NO_EMIT=1`):**
   ```sh
   LAKE_NO_EMIT=1 bash scripts/lake-build.sh PhysProof
   ```
   Result: `Found 0 errors in 40049 declarations (plus 31121 automatically generated ones) in PhysProof with 6 linters -- All linting checks passed! Build completed successfully (20799 jobs).`

3. **Import Ratchet, Dashboard YAML Lint, Olean Hygiene & Honesty Detectors:**
   - `bash scripts/check-imports.sh --gate` → `imports GATE: green — 50 nuclear imports, at baseline.`
   - `bash scripts/dashboard-yaml-lint.sh` → `SUMMARY: 628/628 files fully valid, Errors: 0`
   - `python3 scripts/prune-stale-oleans.py --prune` → `stale-oleans: none — every build artifact has a source file`
   - `python3 scripts/detect-vacuous.py --file <each-modified-QFT-file> --summary` → `Vacuous declarations: 0` on all 6 files.

## 5. Integrator Requests (Unclaimed Canonical Paths)

Upon integrating this branch, please apply the following canonical root updates:

1. **`PhysProof.lean`:**
   - Add `import PhysProof.Physics.QFT.FreeField.ScalarMassShell` in the FreeField
     import block (currently transitively imported via `ScalarField` and `PauliJordan`,
     so `PhysProof` already compiles cleanly, but explicit root registration matches
     repository convention).
   - Add `assert_axiom_retired "PhysProof.freeScalarField_locality_axiom"` to the
     root retired-axiom block alongside `freeScalarField_separable_axiom`,
     `freeScalarField_jointSpectralMeasure_axiom`, and
     `freeScalarField_spectralCondition_axiom` (around line 1728 of `PhysProof.lean`).
2. **`PhysProof/Axioms/MathLibDebt.lean`:**
   - Remove `"freeScalarField_locality_axiom"` (around line 1140) from the active
     Mathlib-debt allowlist when updating axiom inventories.
3. **Canonical Reports & Derived Stores:**
   - Regenerate canonical reports / `.sorry-db` / axiom census during integration closeout.
