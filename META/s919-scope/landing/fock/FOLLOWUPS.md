# s919 landing (fock): follow-ups outside `FockSpace.lean`

Patch: `META/s919-scope/landing/fock/fock.patch` (one file,
`PhysProof/Physics/QFT/FreeField/FockSpace.lean`, +198/-69). `git apply --check` passes
from the repo root against the current working file, which is unmodified against HEAD.
The patch retires two private axiom families by proof. Names and statements are
unchanged, and no consumer was edited:

- `bosonGramPerm_cons_laplace`: private axiom → private theorem. It uses the new
  public generic lemma `PhysProof.permSum_cons_laplace`, which holds over any
  `CommSemiring`. The sweep called this lemma `permSum_cons_laplace_s919`.
- `fermionDualMapExt`: private axiom → private def. `_ιMulti`, `_add` and `_smul`:
  private axioms → private theorems. Three private helpers are added before them:
  `FermionConjTarget` with two instances, and `fermionDualMapAlt`. The sweep named
  that last helper `fermionDualAlt`. It is renamed here to match the name the file's
  "Construction strategy" step 4 already used.
- Import added: `PhysProof.Util.AssertPureKernel`. It imports only `Lean.Elab.Command`
  and `Lean.Util.CollectAxioms`, and 182 modules already import it. Any import-graph
  artifact (`.module-import-graph.json`) will pick it up when regenerated.

## 1. Root pins for `PhysProof.lean`

`assert_axiom_retired` is only non-vacuous at the root (see its docstring in
`PhysProof/Util/AxiomCarriers.lean`). The ident-form guards cannot name the five
retired declarations from the root because they are `private`. Their
`assert_no_sorry` and `assert_pure_kernel` guards are therefore in-file, in the patch's
guard section. Proposed block, to go after the s918 Nelson block that ends with
`assert_pure_kernel PhysProof.UnboundedOperator.numberOperator_isEssSelfAdjoint`
(currently PhysProof.lean:776):

```lean
-- ============================================================
-- Retirement by proof: FockSpace's last private axioms (session 919)
-- ============================================================
-- `bosonGramPerm_cons_laplace` (s235 Mathlib-debt axiom: first-row Laplace
-- expansion of the Gram permanent) is a theorem via the generic
-- `permSum_cons_laplace`; the `fermionDualMapExt` quartet (data + ιMulti + add +
-- smul) is constructed through the conjugate module and the ordinary linear
-- universal property of `exteriorPower`. Same names, same statements. The five are
-- private, so their no-sorry / pure-kernel guards live in FockSpace.lean; these
-- lines assert from the root that no axiom by any of the names exists again.
assert_axiom_retired "PhysProof.bosonGramPerm_cons_laplace"
assert_axiom_retired "PhysProof.fermionDualMapExt"
assert_axiom_retired "PhysProof.fermionDualMapExt_ιMulti"
assert_axiom_retired "PhysProof.fermionDualMapExt_add"
assert_axiom_retired "PhysProof.fermionDualMapExt_smul"
assert_no_sorry PhysProof.permSum_cons_laplace
assert_pure_kernel PhysProof.permSum_cons_laplace
assert_pure_kernel PhysProof.BoseFockSpace.ccr
assert_pure_kernel PhysProof.FermiFockSpace.car
assert_pure_kernel PhysProof.FermiFockSpace.pauli_exclusion
```

Both directions of the pins were measured:

- **Negated control.** `FockRootPinControl.lean` runs against the PRISTINE built olean.
  It exits 1 with exactly 9 errors, one per line. All five `assert_axiom_retired`
  lines fail and resolve the mangled `_private.…FockSpace.0.PhysProof.<name>`. The data
  pin `"PhysProof.fermionDualMapExt"` matches only the data axiom, not its `_add`/… siblings.
  All four `assert_pure_kernel` consumer pins (`creation_adjoint`, `ccr`, `car`,
  `pauli_exclusion`) fail.
- **Positive side.** `FockSpacePatchedPins.lean` is the patched copy with
  `PhysProof.Util.AxiomCarriers` imported and the five `assert_axiom_retired` lines
  appended. It exits 0 with 0 errors.

The two lines `assert_pure_kernel PhysProof.BoseFockSpace.ccr` / `FermiFockSpace.car`
duplicate in-file guards. They are optional at the root and listed only because the
root is where the project collects headline pins.

## 2. Ledger entries to remove: `PhysProof/Axioms/MathLibDebt.lean`

The entries form one contiguous block, **lines 994–1041 inclusive** (48 lines):

- `994:    "bosonGramPerm_cons_laplace",` and its comment block 995–1014. The block opens
  with `-- Session 235 (docstring-declared Mathlib debt; ledgered s711).` and ends with
  `--     Discharge specializes to the Gram-matrix entries.`. Its retirement plan was
  "PhysProof/Mathlib/Permanent.lean (NEW, ~300 LOC)". The actual retirement is about
  20 lines in place.
- `1015:    "fermionDualMapExt_add",`
- `1016:    "fermionDualMapExt_smul",` and its comment block 1017–1041. The block opens
  with `-- Session 235 arc (docstring-declared axiomatization; ledgered` and ends with
  `--     smul) with a def and three lemmas.`. Its retirement plan was
  "PhysProof/Mathlib/AntiExteriorDual.lean (NEW, ~700 LOC)". The actual retirement is
  about 40 lines in place, through the conjugate module.

Line 1042 (`"baez_huerta_commutative_axiom",`) is the next entry and stays.

A ready patch is `META/s919-scope/landing/fock/mathlibdebt-ledger.patch` (0+/48-), and
`git apply --check` passes on it. It was verified by compiling
`MathLibDebtLedgerPatched.lean`, which exits 0 with 0 errors. **`mathlibDebtCount` goes
from 53 to 50.** 53 was measured with `DebtCount.lean` against the current olean, and 50
in the patched copy, where `contains` is false for all three names.

## 3. Stale prose outside `FockSpace.lean`

Each item below is exact text that the patch makes false.

- `PhysProof/Physics/QFT/FreeField/ScalarField.lean:1067-1070`:
  `closure [propext, Classical.choice, Quot.sound, bosonGramPerm_cons_laplace]
  (the last is FockSpace's permanent inner-product-instance debt, unavoidable in any
  statement about this Fock space)`. After the patch the closure is the kernel three
  (derived, see §4).
- `ScalarField.lean:1330-1333`: `Closure: [propext, Classical.choice, Quot.sound,
  bosonGramPerm_cons_laplace] — the last is FockSpace's permanent
  inner-product-instance debt, ... which is why the guard is assert_no_sorry rather than
  assert_pure_kernel.`
- `ScalarField.lean:1660-1661` (guard-section comment): `(assert_pure_kernel is
  impossible here: bosonGramPerm_cons_laplace sits in the inner-product instance)`.
  **Follow-up:** after landing, upgrade the guards at 1654-1657 and 1662-1664 to add
  `assert_pure_kernel` for these names, which the derived census predicts become pure:
  - `freeScalarField_fieldMap_map_smul_axiom` (a private theorem)
  - `segalFieldFn_smul`
  - `creation_smul_full`
  - `annihilation_smul_full`
  - `freeScalarField_fieldMap_map_add_yields_false`
  - `segalFieldFn_map_add`
  - `segalFieldFn_mem_fp`

  `assert_pure_kernel` reaches ScalarField transitively through FockSpace's new import.
  Do NOT pin `freeScalarField`: it keeps the `freeScalarField_*` axioms. Confirm with
  the post-landing build. These closures are derived, not compiled; see §4.
- `PhysProof/Util/AxiomCarriers.lean:307-308` and `:469-470` both give "the
  (whole) `fermionDualMapExt` cluster (in `FockSpace.lean`)" as a current example of
  interesting private axioms. That is historical after the patch.
- `docs/STRATEGY.md:36`: the substring `(s911: 3 — two unclassified
  `fermionDualMapExt*` axioms and the drafted `spectral_theorem_bounded_self_adjoint`
  ledger entry, ...)`. The two `fermionDualMapExt*` YM release-audit blockers no longer
  exist. Re-run `python3 scripts/release-audit.py --what-blocks yang-mills` after
  landing and restate the count. The s711 sentence earlier on the same line, which lists
  `bosonGramPerm_cons_laplace` and `2 fermionDualMapExt_*` as ledgered in s711, is
  historical and can stay.
- `dashboard/src/html/glossary.js:1123`: `and the fermionic InnerProductSpace /
  NormedAddCommGroup instances are closed against the named fermionDualMapExt private
  axioms (the project's Mathlib-debt idiom) rather than left as sorrys`. After the
  patch they are closed against a construction with no axiom. This is a dashboard
  source file, so it needs `make deploy`, not just `make end`.
- `.refuted-axioms.json:80` (the `freeScalarField_fieldMap_map_add` record) says
  `Closure [propext, Classical.choice, Quot.sound, bosonGramPerm_cons_laplace]`. It is
  a historical record, so the follow-up is optional: annotate that the refutation is
  pure kernel since s919. ScalarField's `assert_pure_kernel` upgrade would make that
  checked.
- `tests/honesty-fraud-corpus/totalised_operator_axiom_fixture.lean:47-49`: the
  comment `the bosonGramPerm / fermionDualMapExt class` uses them as an example class.
  It is prose only and the fixture's semantics are unaffected. Optional.
- Leave untouched: historical narrative in `heartbeats.md` (31290, 31492-31692),
  `docs/milestones/LUCID-700-DONE.md:260` and `.proposals.json:1647`.
- Regenerate with tooling; do not hand-edit:
  - `.axiom-closure-census.json`
  - `.genuine-closure-report.json`
  - `.axiom-stratification.json` (`_add`/`_smul` L2 and the data axiom/`_ιMulti` L4
    entries disappear)
  - `.axiom-dependency-matrix.json`
  - `.trust-factors*.json`
  - `.sorry-db`, which has the stale record `"name": "def fermionDualMapExt"` at
    `.sorry-db:30764` (line 1283, status done) and the module body at 54878
  - `.signature-registry`
  - `.strategy-index.json`
  - `.file-confidence-shards/D.*`
  - `Papers/modules/PhysProof_Physics_QFT_FreeField_FockSpace.html` and `.papers-db`
  - `.lei-audit.json`
  - `data/progress-evidence.json`

Unrelated stale prose inside FockSpace.lean, deliberately left alone: lines 2189, 2249
and 2278 (pristine numbering) call `exterior_gramDet_quadForm_definite` a "Mathlib debt
axiom". It has been a theorem since s333 (`PhysProof/Axioms/MathLibDebt.lean:1608`).

The patched docstring cites
`META/s919-scope/axiom-sweep/fock-fermion-dual/FermionDualConstruct.lean`
(`eq_fermionDualMapExt'_of_spec`, the uniqueness theorem). That directory is currently
untracked, so commit it with the landing.

## 4. Measured closure changes

**In-file.** These are compiled copies with the lakefile options replicated, including
`linter.mathlibStandardSet`. Logs: `pristine.out`, `patched.out`; one-line summaries:
`pristine.axioms`, `patched.axioms`. A `run_cmd` collects axioms over every constant
the module adds.

| | constants | carrying a non-kernel axiom | per axiom |
|---|---|---|---|
| pristine copy | 588 | **236** | `fermionDualMapExt` 153, `_add` 140, `_ιMulti` 139, `_smul` 138, `bosonGramPerm_cons_laplace` 83 |
| patched copy | 601 | **0** | none |

`#print axioms`. Pristine values come from `pristine.axioms`. In the patched copy, all
22 lines read exactly `[propext, Classical.choice, Quot.sound]`.

| declaration | pristine (beyond kernel 3) | patched |
|---|---|---|
| `FermiFockSpace` | 4-axiom quartet | kernel 3 |
| `FermiFockSpace.car` | quartet | kernel 3 |
| `FermiFockSpace.pauli_exclusion` | quartet | kernel 3 |
| `FermiFockSpace.creation` / `.annihilation` / `.vacuum` | quartet | kernel 3 |
| `FermionNParticleSpace` | quartet | kernel 3 |
| `BoseFockSpace` | none (already kernel 3) | kernel 3 |
| `BoseFockSpace.ccr` | `bosonGramPerm_cons_laplace` | kernel 3 |
| `BoseFockSpace.creation_adjoint` | `bosonGramPerm_cons_laplace` | kernel 3 |
| `BoseFockSpace.annihilationComponent_adjoint` | `bosonGramPerm_cons_laplace` | kernel 3 |
| `BoseFockSpace.vacuum_norm` | none | kernel 3 |
| `BoseFockSpace.DomainEscaper.exists_creation_domain_escaper` | `bosonGramPerm_cons_laplace` | kernel 3 |
| `BoseFockSpace.DomainEscaper.segalFn_not_additive` | `bosonGramPerm_cons_laplace` | kernel 3 |
| `permSum_cons_laplace` (new, public) | — | kernel 3 |
| `bosonGramPerm_cons_laplace` (private) | itself (axiom) | kernel 3 |
| `fermionDualMapExt` / `_ιMulti` / `_add` / `_smul` (private) | themselves (axioms) | kernel 3 |
| `fermionExteriorInner`, `fermionSectorCore` (private) | quartet members | kernel 3 |

**Warnings.** Pristine has 170 and patched has 170. The multisets keyed by
(message, source-line text) are identical, so the patch adds no warning
(`warndiff.py`). Both copies have 0 errors and exit 0. The in-file guards
`assert_no_sorry` and `assert_pure_kernel` cover the six retired or new names and the
four headline consumers, and all of them passed in the patched copy.

**Library-wide** (`FockCarrierCensus.lean`, `census.out`). This was measured on the
current pristine built oleans by importing `PhysProof`. It scanned 28,926 PhysProof
constants: **262** carry at least one of the five, and the positive control found all
five axioms present.

Post-retirement closures are **derived**, not compiled: a carrier's present closure
minus the five names. This is sound because each of the five becomes a declaration
whose own closure is exactly the kernel three, as measured above. Derived result:
**250 of 262 become pure kernel**, and 12 keep other axioms, all of which are
`freeScalarField_*`. The library-wide per-axiom carrier counts are `fermionDualMapExt`
153, `_add` 140, `_ιMulti` 139, `_smul` 138 and `bosonGramPerm_cons_laplace` 109
(83 in-file + 26 outside).

| module | carriers | become pure |
|---|---|---|
| `Physics/QFT/FreeField/FockSpace` | 236 | 236 (matches the in-file scan: two instruments agree) |
| `Physics/QFT/FreeField/ScalarField` | 23 | 14 |
| `Physics/QFT/Axioms/Reconstruction` (`OS_reconstruction_unconditional`) | 1 | 0 |
| `Physics/Quantum/SchrodingerEquation` (`hydrogen_hamiltonian_selfadjoint_unconditional`) | 1 | 0 |
| `Targets/YangMillsMassGap` (`free_scalar_has_mass_gap`) | 1 | 0 |

The ScalarField carriers that become pure kernel are:

- `segalFieldFn`
- `segalFieldFn_smul`
- `segalFieldFn_map_add`
- `segalFieldFn_mem_fp`
- `segalFieldFn_vacuum`
- `creation_smul_full`
- `annihilation_smul_full`
- `freeScalarField_fieldMap_map_smul_axiom` (a theorem since s904)
- `freeScalarField_fieldMap_map_add_yields_false`
- the auxiliaries `freeScalarField._proof_4..8`

The 12 carriers that keep `freeScalarField_*` axioms are:

- `freeScalarField`
- `freeScalarField_isWightman` (+ `.match_1_1`)
- `freeScalarField._proof_10`
- `freeScalarField._proof_11`
- `freeScalarField_massGap`
- `freeScalarField_twoPoint`
- the axioms `freeScalarField_covariance_axiom` and `freeScalarField_locality_axiom`,
  whose types mention the Fock space
- `OS_reconstruction_unconditional`
- `hydrogen_hamiltonian_selfadjoint_unconditional`
- `free_scalar_has_mass_gap`

These figures should be re-measured after the landing build with `make axiom-carriers`
(and the census JSONs). `lake env lean` reads the oleans as built and ignores lakefile
options.

## Files in this directory

- `fock.patch`: the deliverable, for FockSpace.lean.
- `mathlibdebt-ledger.patch`: the ledger removal from §2.
- `FockSpace.orig.lean` (pristine source) and `FockSpace.new.lean` (the source after the
  patch, byte-identical to `git apply` output).
- `FockSpacePristine.lean` / `FockSpacePatched.lean`: compiled copies, with options and
  a measurement tail. `mkcopies.py` regenerates them.
- `FockSpacePatchedPins.lean`, `FockRootPinControl.lean`: the root-pin control pair.
- `FockCarrierCensus.lean`: the library-wide census.
- `DebtCount.lean` and `MathLibDebtLedgerPatched.lean`: the ledger count measured
  before and after.
- `*.out`, `*.axioms`: compile logs and summaries.
- `warndiff.py` and `axioms.py`: comparison helpers.
