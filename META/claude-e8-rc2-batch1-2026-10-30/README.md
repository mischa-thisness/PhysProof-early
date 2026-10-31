# E8 Batch 1 on the Lean RC2 candidate

This is the evidence for registry task `claude-e8-rc2-batch1-2026-10-30`. It ports
the five-file E8 root chain to Lean v4.36.0-rc2 and Mathlib v4.36.0-rc2 on the
shared RC2 candidate.

| Field | Value |
|---|---|
| Author / model | Claude Code worker (Opus 5.5), Claude's seat in the three-way RC2 upgrade (Mischa, 2026-10-29/30) |
| Base | `1f5cd4b37190a7696ff7f14e2a3adc7d012343c5`, the shared RC2 candidate. It is GPG-signed, has main cutoff `52e2b955` as an ancestor, and its 24 E8 sources are byte-identical to the cutoff |
| Branch | `claude/e8-rc2-batch1-2026-10-30` |
| Source commit | `f22ea7c931b7f74f7fb75da2518e1d0cfaa7eea0` (signed). This evidence is in the commit after it |
| Owned paths | `PhysProof/Algebra/LieGroup/E8{CartanGeometry,SimpleRootGeometry,FiniteRoots,RootOrbitCertificate,RootSystem}.lean`, this directory |
| Session | none assigned, none invented. The build ran with `LAKE_NO_EMIT=1` |

## What changed (`batch1.patch`, 15 insertions and 9 deletions in 4 files)

Every edit is in a proof body or an import. E8RootOrbitCertificate is unchanged.

| Module | Declaration | Edit | RC2 cause |
|---|---|---|---|
| E8CartanGeometry | imports | `Mathlib.Data.Matrix.Cartan` → `Mathlib.LinearAlgebra.Matrix.Cartan.Basic`; `Mathlib.Data.Real.StarOrdered` → `Mathlib.Algebra.Order.Star.Real` | Both old modules are deprecated re-export stubs |
| E8CartanGeometry | `lower_det` | `Matrix.det_of_lowerTriangular` → `Matrix.det_of_isLowerTriangular` | Deprecated alias. `IsLowerTriangular` abbreviates `BlockTriangular toDual` |
| E8CartanGeometry | `factorization`, `orthogonal_control` | simp set `CartanMatrix.E₈` → `CartanMatrix.E_eight_eq` | `E₈` is now `@[deprecated] abbrev E₈ := E 8` over the if-formula family `CartanMatrix.E n` (RC2 `Mathlib/LinearAlgebra/Matrix/Cartan/Basic.lean:57-107`). The 4.30 Bourbaki literal (`Mathlib/Data/Matrix/Cartan.lean:73-81`) is now the lemma `E_eight_eq`, proved by decide |
| E8CartanGeometry | `integer_det` | intermediate `have` names `CartanMatrix.E 8` | rename inside the proof. The statement still reads `CartanMatrix.E₈.det = 1` |
| E8SimpleRootGeometry | `gram` | simp set `CartanMatrix.E₈` → `CartanMatrix.E_eight_eq` | same as above |
| E8SimpleRootGeometry | `reflected_root_mem_lattice` | intermediate `have` names `CartanMatrix.E 8 i j` | rename inside the proof |
| E8FiniteRoots | `simple_mem` | `change ∀ i : Fin 8, (fun j => simple i j) ∈ doubledRoots` before `decide +kernel` | Lean core. `Meta.checkTypesAndAssign` now checks assignment types at `.implicit` transparency (option `backward.isDefEq.respectTransparency.types`, RC2 `Lean/Meta/ExprDefEq.lean:57-61, 666-667`). 4.30 used `withInferTypeConfig` (`.default`). Pattern unification eta-reduces `?a i =?= simple i` to `?a := simple`, and `Matrix (Fin 8) (Fin 8) ℤ` no longer unfolds to `Fin 8 → Fin 8 → ℤ` there, so `Decidable` synthesis failed. The eta-expanded goal is definitionally the original statement (checked `with_reducible rfl` in RC2 and 4.30) |
| E8RootSystem | `pairing_reduced` | `change x.val = y.val` before the existing `simpa only [this, one_smul] using ha` | Lean core. `simpa ... using h` now closes at reducible transparency (RC2 `Lean/Elab/Tactic/Simpa.lean`; `simpa using! h` restores the old behaviour) |

## Validation

- **Build:** `LAKE_NO_EMIT=1 bash scripts/lake-build.sh PhysProof.Algebra.LieGroup.E8RootSystem`
  reported `Build completed successfully (5225 jobs).`, exit 0, in 3 min 32 s
  (`build-receipt.json`, `build.log`). There were 0 errors, so all 77
  `assert_pure_kernel` guards in the five files pass. All 19 `#print axioms`
  lines show `[propext, Classical.choice, Quot.sound]`. E8FiniteRoots alone
  needs about 2–3 min and ~20 GB peak RSS (`decide +kernel` over the 240-root
  table, `Elab.async false` unchanged).
- **Statement preservation** (`preservation-receipt.json`, all modules `preserved: true`):
  - Every declaration of the Lake-built modules has the same structural type
    hash as the cutoff source compiled with the same Lean and Mathlib
    (`dump-rc2-original.jsonl`; 121 declarations in all).
  - The same declarations have the same pretty-printed type as the Lean 4.30
    build of the cutoff in the main checkout (`dump-v430-original.jsonl`).
  - Every declaration header is text-identical to the base, the
    `assert_pure_kernel` sets are identical, and there are no new
    sorry/admit/native_decide/axiom/implemented_by tokens.
  - The header check caught two planted statement mutants (negative control).
  - Rerunning `tools/preserve.py` from this directory reproduces the receipt
    exactly.
- **Remaining warnings,** none of them errors:
  - 20 lake notes advising `module` on files that import module-system Mathlib files (RC2, project-wide).
  - 5 new RC2 header-linter "Copyright too short" notes (project-wide).
  - 15 long-line lints.
  - 4 deprecation warnings for `CartanMatrix.E₈` inside the data of `cartan`, the statements of `integer_det` and `integer_isUnit`, and an `example`. These stay as written because statements are preserved verbatim. `E₈` is a reducible abbreviation of `E 8`.

## How the receipts were produced

- `.lake/packages` was a copy-on-write (`--reflink`) copy of Codex's RC2-prep
  packages, at the revisions the candidate manifest pins. `.lake/build`
  started empty.
- The RC2 reference dump of the original source was compiled from the cutoff
  files with `tools/ForceFrontend.lean.txt`. That is a probe frontend that
  writes oleans even when there are errors; it is not build evidence.
- All dumps come from `tools/DumpTypes.lean.txt`. The Lean helpers are
  committed as `.txt` so no repository Lean scan treats them as library code.

## Scientific limits

These modules prove finite E8 root geometry only:
- the Bourbaki Cartan matrix and its LDL factorization;
- the 240 doubled-integer roots and their orbit certificate;
- an irreducible, reduced, crystallographic root system.

Nothing here identifies a Serre quotient, a 248-dimensional algebra or a
compact group. The port changes no admission.

## Follow-up (not in this submission)

- Mathlib RC2 now proves `CartanMatrix.E₈_det : (E 8).det = 1`. In 4.30 that
  was a `proof_wanted`. The `integer_det` docstring's remark about
  "Mathlib's unproved determinant placeholder" is historical in RC2. Keeping
  the in-house LDL proof is still valid. A docstring update is a separate,
  reviewable change.
- Batch 2 is `E8GeckConstruction`. Mathlib redesigned `LieAlgebra.Basis`, so
  the Cartan subalgebra is now a parameter. That needs the basis-parameter
  restatement Mischa approved on 2026-10-30, followed by the 14 downstream
  E8Geck modules, which depend on `PositiveAdjointMatrixLieAlgebra` and
  `E8GeckContravariantForm`.
- Proposed integration order: this batch first. It depends only on the
  candidate.
