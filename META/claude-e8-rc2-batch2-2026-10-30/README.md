# E8 Batch 2 on the Lean RC2 candidate

This is the evidence for registry task `claude-e8-rc2-batch2-2026-10-30`. It
ports 11 E8 / Geck modules to Lean v4.36.0-rc2 and Mathlib v4.36.0-rc2. That
includes the `LieAlgebra.Basis` basis-parameter update to
`E8GeckConstruction`, which Mischa approved on 2026-10-30.

| Field | Value |
|---|---|
| Author / model | Claude Code worker (Opus 5.5) |
| Base | `b8939d0e90247e1d63c2680bda0bcfbd3f516402`, the tip of batch 1 (`claude-e8-rc2-batch1-2026-10-30`, submitted), which sits on shared candidate `1f5cd4b37`. The predecessor is used because batch 2 imports the batch-1 modules. It is recorded as a registry dependency |
| Branch | `claude/e8-rc2-batch2-2026-10-30` |
| Owned paths | `PhysProof/Algebra/LieGroup/{E8SimpleBaseCertificate, E8SimpleBase, PositiveAdjointMatrixLieAlgebra, E8GeckConstruction, E8GeckContravariantForm, E8GeckRealStructure, E8GeckKillingForm, E8GeckCompactDual, E8GeckRootIdentification, E8GeckSimplicity, E8GeckScalarCentroid}.lean`, this directory |
| Session | none assigned, none invented. The build ran with `LAKE_NO_EMIT=1` |

Three files are unchanged and are owned here so they are validated against
the new upstream: E8SimpleBaseCertificate, E8GeckRealStructure and
E8GeckKillingForm.

## The approved statement change (E8GeckConstruction)

Mathlib RC2 redesigned `LieAlgebra.Basis`:
- 4.30 had `structure Basis (ι R L : Type*)` with a `cartan : LieSubalgebra R L` field (4.30 `Mathlib/Algebra/Lie/Basis.lean:54,64`).
- RC2 has `structure Basis (ι : Type*) {R L : Type*} ... (H : LieSubalgebra R L)`, with the Cartan subalgebra as a parameter (RC2 `Mathlib/Algebra/Lie/Basis/Basic.lean:52-62`).

The statement `def generators : LieAlgebra.Basis base.support ℝ Algebra`
cannot be written in RC2. Each changed line carries the marker
`-- RC2 STATEMENT CHANGE (approved by Mischa, 2026-10-30):`.

| Declaration | 4.30 | RC2 |
|---|---|---|
| `Cartan` | `abbrev Cartan := generators.cartan` (after `generators`) | `abbrev Cartan : LieSubalgebra ℝ Algebra := RootPairing.GeckConstruction.cartanSubalgebra' base` (before `generators`) |
| `generators` | `def generators : LieAlgebra.Basis base.support ℝ Algebra := RootPairing.GeckConstruction.basis base` | `def generators : LieAlgebra.Basis base.support Cartan := RootPairing.GeckConstruction.basis base` (same body) |
| `cartan_isCartanSubalgebra` | Mathlib global `instance [IsNoetherian R L] : b.cartan.IsCartanSubalgebra` (4.30 `Basis.lean:480`) | new `instance cartan_isCartanSubalgebra : Cartan.IsCartanSubalgebra := generators.isCartanSubalgebra` (RC2 demoted the Mathlib instance to a theorem, `Basis/Basic.lean:490`) |
| `cartan_isLieAbelian` | Mathlib global `instance : IsLieAbelian b.cartan` (4.30 `Basis.lean:94`) | new `instance cartan_isLieAbelian : IsLieAbelian Cartan := generators.isLieAbelian_cartan` (RC2 `Basis/Basic.lean:93` is a theorem) |

Both versions name the same objects. The kernel checks in `sameness/` pass
(`*.out.txt`: exit 0, axioms only propext, Classical.choice, Quot.sound):
- 4.30: `Cartan = cartanSubalgebra' base`, `generators = basis base` and `generators.A = base.cartanMatrix`, all by `rfl`.
- RC2: the same three equalities by `rfl`, plus both instances resolving by `inferInstance`.

`cartanSubalgebra'` has the same definition text in both Mathlib versions:
`(cartanSubalgebra b).comap (lieAlgebra b).incl`, with `cartanSubalgebra`
the span of `range h`. `basis` carries the same `A`, `h`, `e`, `f` data.
Every downstream statement keeps its 4.30 text and pretty-printed type.

## Other edits (proof bodies, imports or local instance attributes only)

| Module | Declaration | Edit | RC2 cause |
|---|---|---|---|
| PositiveAdjointMatrixLieAlgebra, E8GeckConstruction, E8GeckContravariantForm, E8GeckCompactDual | module | `attribute [local instance 100] LieRing.ofAssociativeRing` | The 4.30 global `instance (priority := 100) ofAssociativeRing` (4.30 `Mathlib/Algebra/Lie/OfAssociative.lean:49`) is now an `@[instance_reducible] def`, made a local instance by each consumer (RC2 `:45-63`). The local attribute reproduces the 4.30 instance route. See `tools/route-*.txt` |
| E8SimpleBase, E8GeckConstruction | `cartan_matrix`, `actual_complementary_cartan_det` | `CartanMatrix.E₈` → `CartanMatrix.E 8` inside proof terms | `E₈` is a deprecated abbreviation of `E 8` (RC2 `Mathlib/LinearAlgebra/Matrix/Cartan/Basic.lean:57-107`) |
| E8GeckConstruction | `orthogonal_control` | `norm_num [CartanMatrix.E₈]` → `norm_num [CartanMatrix.E]` | same; entries are evaluated through the if-formula |
| E8GeckConstruction | `cartan_dimension` | `change ... ↥generators.cartan.toSubmodule` → `↥Cartan.toSubmodule` | follows the approved restatement |
| E8GeckContravariantForm | `finiteGram_factorization` | simp set `E₈` → `E_eight_eq` | same Cartan change |
| E8GeckContravariantForm | `raising_lowering_adjoint` | `mul_apply` → `Matrix.mul_apply` (4 sites), `zero_apply` → `Matrix.zero_apply` | RC2 adds `Mathlib/Algebra/Group/IsApply.lean`, with root-namespace `@[simp]` aliases `zero_apply` and `mul_apply` that shadow the `Matrix` lemmas under `open Matrix` |
| E8GeckContravariantForm | `gram_symmetric` | `simpa only [IsHermitian, conjTranspose_eq_transpose_of_trivial] using ...` | Lean core: `simpa ... using h` now closes at reducible transparency (RC2 `Lean/Elab/Tactic/Simpa.lean`) |
| E8GeckRootIdentification | `pairing_controls` | simp set `E₈` → `E_eight_eq` | Cartan change |
| E8GeckRootIdentification | `rootFamily_spans` | `simpa [...] using hχ` → `using! hχ` | Lean core `simpa` transparency; `using!` restores the 4.30 default-transparency close |
| E8GeckSimplicity | `actual_root_irreducible` | `RootPairing.Equiv.weightEquiv pairing Q rootEquivalence` → `RootPairing.Equiv.weightEquiv rootEquivalence` | RC2 `Mathlib/LinearAlgebra/RootSystem/Hom.lean:280-285` makes `P Q` implicit in `namespace Equiv`. Same definition body |
| E8GeckScalarCentroid | `scalar_on_root` | `finrank_eq_one_iff_of_nonzero'` → `finrank_eq_one_iff_of_ne_zero'` | deprecated alias (RC2 `Mathlib/LinearAlgebra/FiniteDimensional/Basic.lean:605-611`); hygiene, not an error fix |

## Validation

- **Build:** `LAKE_NO_EMIT=1 bash scripts/lake-build.sh PhysProof.Algebra.LieGroup.E8GeckScalarCentroid PhysProof.Algebra.LieGroup.E8GeckCompactDual`.
  Those are the two leaves of the batch's import graph, so the build covers
  all 11 modules and batch 1. It reported `Build completed successfully (6557 jobs).`,
  exit 0, 0 errors, in 48 s (`build-receipt.json`, `build.log`). All 187
  `assert_pure_kernel` guards in the 11 files pass. All 76 `#print axioms`
  lines (76 declarations) show `[propext, Classical.choice, Quot.sound]` or a subset.
- **Statement preservation** (`preservation-receipt.json`; `all_preserved: true`, rerunnable with `tools/preserve.py`):
  - Every declaration outside the four approved changes keeps its 4.30
    pretty-printed type, and its header text is identical to the base.
  - The `assert_pure_kernel` sets are identical, and there are no new
    sorry/admit/native_decide/axiom tokens.
  - Most E8Geck modules could not be compiled as an RC2 original at all: the
    missing LieRing instance and the Basis redesign stopped them. Such
    declarations are listed as `rc2_original_had_sorry_type` or missing, and
    they are judged against 4.30.
  - Four declarations elaborated in the RC2 original through a different
    instance route because the LieRing instance was absent (PositiveAdjoint
    `adjoint_lie` and `tracePair_lie`, ContravariantForm `adjoint_lie`,
    ScalarCentroid `AdjointEnd`, whose RC2 original even picked up stray
    universe parameters). `tools/RouteCheck.lean.txt` shows that their
    ported types use the same constants as 4.30. The only difference is
    Mathlib's own `Semiring → AddCommMonoid` projection path in one
    declaration.
  - The allowlist cannot hide anything else: two planted statement mutants
    in E8GeckConstruction outside the approved set were caught.
  - Limit of the cross-version comparison: the instance terms *inside*
    elaborated types and data differ between 4.30 and RC2 wherever Mathlib
    or Lean reprioritized instances. Verifiers traced three:
    - `Semiring.toModule` went from priority 910 to 1100, and Semiring's
      parents were reordered;
    - `SubmonoidClass.toMonoid` lost `priority := 75`;
    - core `instSMulOfMul` went from 910 to 1100.
    These are Mathlib/Lean-internal, they do not change what a statement
    says, and a port cannot avoid them. For example, the value of
    `E8GeckScalarCentroid.AdjointEnd` (`Algebra →ₗ⁅ℝ, Algebra⁆ Algebra`) is
    reached through a different module-instance path. For that reason
    cross-version sameness is judged on pretty-printed text plus the
    route check, never on raw expression hashes.

## Scientific limits

This batch carries over:
- the Geck construction of the E8 Lie algebra inside 248×248 real matrices;
- its contravariant form, real structure and Killing-form positivity;
- the root identification, simplicity and scalar-centroid results.

It proves nothing new about compact groups, exponentials or local slices;
those are the eight E8GeckCompact* modules in the next batch. No admission
changes.

## Follow-up

- Batch 3 covers the remaining eight modules: CompactComplexification,
  CompactSimplicity, CompactAutomorphism, CompactDerivation,
  CompactExponential, CompactLocalSlice, CompactGroupSimplicity and
  CompactSimple. They are being ported in the scratch overlay with
  adversarial verification and will be submitted with this batch as their
  dependency.
- Six newer E8Geck modules are submitted by Codex but not yet on the
  candidate (CompactCartan, CompactManifold, CompactMaximalTorus,
  CompactTangent, CompactTorus, CompactTorusCentralizer). They will need the
  same `Cartan`/`generators` API once integrated.
- Proposed integration order: batch 1, then this batch.
