# freescalar-refute: follow-ups for the orchestrator (session 919)

The deliverable is a NEW module that records a kernel-checked joint inconsistency. It does not
patch `ScalarField.lean`, and it retires, deletes and changes no axiom.

- Source: `META/s919-scope/landing/freescalar-refute/ScalarFieldSignDefect.lean`
- Target: `PhysProof/Physics/QFT/FreeField/ScalarFieldSignDefect.lean`
- Patch: `freescalar-refute.patch`, a new-file diff. `git apply --check` from the repo root
  exits 0.
- Compile copy with the lakefile options inserted after the imports:
  `ScalarFieldSignDefectCheck.lean` / `.out`. It reports EXIT 0, 0 errors and 0 warnings
  under `linter.mathlibStandardSet` and the default `maxHeartbeats` of 200000, which is
  stricter than the lakefile's 500000.
  - All 19 in-file `assert_pure_kernel` and 9 `assert_no_sorry` guards pass.
- Per-declaration closures: `ScalarFieldSignDefectAxioms.lean` / `.out` (EXIT 0, 0 warnings).
  It prints `#print axioms` for all 33 declarations.
- Baseline: `ScalarFieldBaselineCheck.lean` / `.out` is pristine `ScalarField.lean` with the
  same options. It gives EXIT 0 and 16 warnings, which are the house-convention
  header long lines, one flexible `simp`, `push_neg` deprecation and the unscoped
  `maxHeartbeats` from the copy. The new module gets 0 warnings under the same options.
  Its @dashboard header values were shortened to 100 characters or fewer; URL lines are exempt.
- Consumer census: `ConsumerClosures.lean` / `.out` and `ConsumerPrintAxioms.lean` / `.out`
  (both EXIT 0).

## 1. PhysProof.lean: import

Add after line 243 (`import PhysProof.Physics.QFT.FreeField.ScalarField`):

```lean
import PhysProof.Physics.QFT.FreeField.ScalarFieldSignDefect
```

## 2. PhysProof.lean: root pins

There is no `assert_axiom_retired`, because nothing is retired. Insert after line 1047
(`assert_no_sorry PhysProof.gaugeElement_inv_continuous_axiom_yields_false`) and before
line 1049 (`-- Run PhysProof linters ...`). Line 10 already imports
`PhysProof.Util.AssertPureKernel`.

```lean
-- ============================================================
-- The free-scalar axiom family is jointly inconsistent (session 919)
-- ============================================================
-- Covariance at the vacuum, with Mathlib's Fourier kernel restricted to the FORWARD
-- mass shell in `massShellRestrictionFn`, forces the time translations to act on
-- one-particle states as exp(-2πitω_p). The Stone tie then gives P₀ a strictly negative
-- one-particle expectation, which the spectral condition forbids. The refutation is
-- JOINT over {vacuum_invariant, covariance, translations_generated,
-- jointSpectralMeasure, spectralCondition}: the exact statements of the spectral
-- condition, covariance and the Stone tie are each refuted by the rest. The repair
-- site is the sign in `def massShellRestrictionFn`. No axiom is changed; repairing,
-- restating or deleting the family is an owner decision. The hypothesis form survives
-- the deletion of any of the axioms. Its closure is the kernel three plus FockSpace's
-- `bosonGramPerm_cons_laplace` (the Fock inner product), so it is pinned
-- `assert_no_sorry` until that axiom is retired.
assert_no_sorry PhysProof.FreeScalarSignDefect.free_scalar_spectral_sign_inconsistent
assert_no_sorry PhysProof.FreeScalarSignDefect.free_scalar_axioms_derive_false
assert_no_sorry PhysProof.FreeScalarSignDefect.freeScalarField_wightman_derives_false
assert_no_sorry PhysProof.FreeScalarSignDefect.spectralCondition_stmt_refuted_by_rest
assert_no_sorry PhysProof.FreeScalarSignDefect.covariance_stmt_refuted_by_rest
assert_no_sorry PhysProof.FreeScalarSignDefect.translations_generated_stmt_refuted_by_rest
assert_pure_kernel PhysProof.FreeScalarSignDefect.massShellRestrictionFn_timeShift
assert_pure_kernel PhysProof.FreeScalarSignDefect.L2_quot_tendsto
assert_pure_kernel PhysProof.FreeScalarSignDefect.re_offDiag_id_nonneg
assert_pure_kernel PhysProof.FreeScalarSignDefect.re_inner_K_neg
```

(The module also carries in-file guards for all 19 pure lemmas and 9 `assert_no_sorry`
names. The four `assert_pure_kernel` root pins above are the load-bearing ones.)

**Conditional upgrade after the fock-boson-laplace landing.** The landing retires
`bosonGramPerm_cons_laplace` by proof. After it lands, re-measure and change these from
`assert_no_sorry` to `assert_pure_kernel`, in the module's guard section and at the root:

- `free_scalar_spectral_sign_inconsistent`
- `inner_oneP`
- `norm_oneP_quot`
- `oneP_succ_succ`

Measured today, each of these closures is the kernel three plus `bosonGramPerm_cons_laplace`
and nothing else. The module's guard-section comment already says so.

## 3. PhysProof/Axioms/MathLibDebt.lean: ledger

**No entries to remove.** No axiom is retired, deleted or restated. The 15 `freeScalarField_*`
private axioms remain declared. Dropping them from `mathlibDebtItems` would demote them to
"Unclassified axiom (default level 4)" in the stratification scanner. Stale prose in the
entries:

- **:898** `ω(p) = √(p² + m²) ≥ m — this is where the mass gap m of the free theory is actually
  located.`
  - Under the current sign the forced one-particle energy is NEGATIVE (`-2πω_p`).
  - After the sign repair, with Mathlib's `2π`-normalised kernel, it is `2πω_p ≥ 2πm`.
  - The gap is then `2πm`, not `m`.
- **:945-950** (covariance plan) `Γ(U) a(f) Γ(U)⁻¹ = a(Uf) intertwining ...; needs the
  one-particle rep acting on smeared solutions f̃ = restriction of f̂ to H_m`.
  - With `f̂` restricted to the FORWARD shell under Mathlib's kernel, no positive-energy `Γ(U)`
    satisfies this covariance.
  - Kernel evidence: `covariance_stmt_refuted_by_rest`.
  - The plan must start with the sign repair at `massShellRestrictionFn`.
- **:961-973** (translations_generated plan) `... then the tie discharges from the s797/s798
  unconditional Stone layer ... with no remaining hypothesis.`
  - While covariance and the spectral condition stand, the Stone tie's exact statement is
    refuted: `translations_generated_stmt_refuted_by_rest`.
  - The plan presupposes the sign repair.
- **:867-900** (the jointSpectralMeasure/spectralCondition entry). This entry should gain a
  cross-reference to `ScalarFieldSignDefect.lean`. The joint attribution belongs here rather
  than "spectralCondition is false". The verifier showed that spectralCondition alone is
  satisfiable: take `P = 0` with the PVM at `0 ∈ forwardLightCone`. That check is paper-level,
  not kernel-checked.
- **:820-821** `one of the 16 session-239 lifts of unused WightmanTheory structure fields`.
  The lifted fields are not inert: five of them jointly derive `False`.

## 4. Stale prose outside the new module (file:line, working tree)

`PhysProof/Physics/QFT/FreeField/ScalarField.lean`:

- **:9** (dashboard `relevance`) `Its mass gap is exactly m (the particle mass).` Under the
  current axioms the forced one-particle energy is negative. After the repair the gap is `2πm`
  in Mathlib's normalisation.
- **:474-481** and **:714-716** (`massShellRestrictionFn` / `massShellRestriction`
  docstrings) `f̃(p⃗) = (𝓕(f_ℂ))(ω_p, p₁, p₂, p₃)`. This is the REPAIR SITE. The docstrings
  should name the sign defect and point to `ScalarFieldSignDefect.lean`.
- **:767-783** (section header) `The 7 unused Poincare-invariance fields below are axiomatized
  — they are required to satisfy WightmanTheory's signature but no downstream proof depends on
  their specific values.` Five of these axioms jointly derive `False`.
- **:818, :873-882, :887-889, :1102-1111, :1123-1152** (the docstrings of vacuum_invariant,
  jointSpectralMeasure, spectralCondition, covariance and translations_generated). Each opens
  "**Mathlib debt axiom:**". Affected claims:
  - :878-881: "only the JOINT existence ... remains genuine debt".
  - :1131-1137: "Why an axiom and not a proof ... asserting it is the honest minimum".
  - :1108-1111: "The axiom's debt grew by exactly the pin its Streater-Wightman citation
    always claimed".

  Each docstring should open with the joint refutation, following the s919
  `gaugeElement_inv_continuous_axiom` precedent ("The axiom's docstring now opens with the
  refutation; its statement is unchanged").
- **:1180-1194** (`freeScalarField` docstring) and **:1363-1366**
  (`freeScalarField_isWightman`: "The Wightman axioms (W0-W7) are encoded in the
  WightmanTheory structure, which `freeScalarField` already constructs"). The construction
  rests on a jointly inconsistent axiom set.
- **:1444-1446** (`freeScalarField_massGap`: "The spectrum of H is σ(H) = {0} ∪ [m, ∞).")
- **:1614-1619** (`@audit` axiom-trace lines, "16 named project axioms"). The count is still
  accurate, but the lines should note that the set is inconsistent.

`PhysProof/Targets/YangMillsMassGap.lean`:

- **:27** (dashboard `diffRationale`) `free_scalar_has_mass_gap ... delegate to other files`.
- **:101** `free_scalar_has_mass_gap -- free field mass gap (sanity check)`.
- **:832-834** (docstring) `The free scalar field has a mass gap (sanity check / first
  target).`
- **:935-937** (`@audit` "+ 16 named project axioms"). The closure is jointly inconsistent.

`PhysProof/Physics/QFT/Axioms/Reconstruction.lean`:

- **:1537** and **:1556-1561** (`OS_reconstruction_unconditional`: "The free scalar field at
  unit mass inhabits the target predicate"). The witness is built on the inconsistent set.

`PhysProof/Physics/Quantum/SchrodingerEquation.lean`:

- **:442-445** `Axiom footprint. Relies on freeScalarField_energyMomentumOp_axiom +
  freeScalarField_momentum_selfAdjoint_axiom`.
  - STALE. The measured closure is all 16 project axioms (below), the five inconsistent
    ones included, because the witness goes through the value `freeScalarField 1 one_pos`.
  - Optional cheap repair (owner decision; it changes a proof, not a statement): the
    statement `∃ H T, T.IsSelfAdjoint` is witnessed in pure kernel by
    `UnboundedOperator.idOp` / `UnboundedOperator.idOp_isSelfAdjoint`. The s919 sweep probe
    `TrivialRepModel.lean` exhibits that witness on `ScalarFockSpace`. Using it on `ℂ` would
    remove the inconsistent set from this closure.

`PhysProof/Util/AxiomCooccurrence.lean`:

- **:364-369** "Heaviest carriers are the free-scalar-field cluster ... at 17 declared axioms
  each (16 since s904 ...)". The count is accurate, but the cluster should be noted as
  jointly inconsistent.

`docs/AXIOM-LEDGER.md`:

- **:50** `free_scalar_has_mass_gap additionally carries 17 freeScalarField_* axioms`.
  - Measured: 15 `freeScalarField_*` axioms plus `bosonGramPerm_cons_laplace`, 16 in all.
  - Five of them are jointly inconsistent.

`README.md`:

- **:535** (same line in HEAD) row 4 `no freeScalarField : WightmanTheory instance constructed
  yet`. STALE: the instance exists, it is axiom-built, and its axiom set is jointly
  inconsistent.

`.refuted-axioms.json` (registry consumed by `scripts/detect-warrant-empty.py`):

- `axioms` is `[]` today. The schema registers single axioms ("False is derivable from the
  axiom as stated") and has no notion of a jointly inconsistent SET. Two options, owner
  decision:
  - (a) Register the five members, each with `refutation_decls` listing
    `free_scalar_spectral_sign_inconsistent`, `free_scalar_axioms_derive_false`,
    `freeScalarField_wightman_derives_false` and the three `*_stmt_refuted_by_rest`, and
    `refutation_namespaces: ["PhysProof.FreeScalarSignDefect"]`. Then the module's own
    carriers are excluded as refutation artifacts.
  - (b) Extend the schema with a `joint_sets` field.
- Under (a) the warrant-empty set is the same whichever member is registered. Measured from
  the census: all eight free-scalar axioms carried by the inconsistency (the five plus
  poincareRep, energyMomentumOp, momentum_selfAdjoint) have the IDENTICAL 8-declaration
  carrier set listed in §5.

## 5. Measured closures

**Closure changes: none.** Nothing is retired, so no existing declaration's closure changes.
What was measured is which existing declarations carry the inconsistent set.

### Compiled `#print axioms`

From `ConsumerPrintAxioms.out`, against the oleans of the 2026-10-05/06 full build. No source
is newer than `PhysProof.olean`.

All seven declarations below have the IDENTICAL closure: the kernel three plus 16 project
axioms, and no `sorryAx`.

- `free_scalar_has_mass_gap`
- `OS_reconstruction_unconditional`
- `hydrogen_hamiltonian_selfadjoint_unconditional`
- `freeScalarField_isWightman`
- `freeScalarField_massGap`
- `freeScalarField_twoPoint`
- `freeScalarField`

The 16 project axioms are:

- `bosonGramPerm_cons_laplace`
- `freeScalarField_{covariance, energyMomentumOp, jointSpectralMeasure, locality,
  momentum_selfAdjoint, poincareRep, poincareRep_domain, poincareRep_mul, poincareRep_one,
  poincareRep_unitary, separable, spectralCondition, translations_generated, vacuum_invariant,
  vacuum_unique}_axiom`

### Env-wide reachability scan

From `ConsumerClosures.out`: `import PhysProof`, a memoised walk of the constant graph,
28926 PhysProof constants scanned. Exactly 9 constants reach
`freeScalarField_spectralCondition_axiom`:

- the axiom itself
- `freeScalarField`
- `freeScalarField_isWightman`
- `freeScalarField_isWightman.match_1_1`
- `freeScalarField_massGap`
- `freeScalarField_twoPoint`
- `free_scalar_has_mass_gap`
- `OS_reconstruction_unconditional`
- `hydrogen_hamiltonian_selfadjoint_unconditional`

Every one except the axiom itself carries all 5 of the inconsistent axioms. This agrees with
`.axiom-closure-census.json` (generated 2026-10-06T22:20Z), whose `carriers` entry for the
axiom lists the same 9.

### New module, per declaration (`ScalarFieldSignDefectAxioms.out`)

- **Kernel three only (23):**
  - `timeShift`, `poincareActTestFn_timeShift_apply`, `inner_timeShift_embed`,
    `massShellRestrictionFn_timeShift`
  - `vacuum_succ_zero`, `L2_norm_sq_eq_integral`, `memLp_two_integrable_sq`
  - `rMul`, `rMul_tg`, `memLp_K`, `Qm`, `Qm_continuous`, `Qm_bound`, `Qm_tendsto`,
    `Qm_sq_bound`, `Qm_sq_tendsto`
  - `sq_aesm`, `bound_integrable`, `integral_Qm_tendsto`, `msrL`, `L2_quot_tendsto`
  - `re_offDiag_id_nonneg`, `re_inner_K_neg`
- **Kernel three + `bosonGramPerm_cons_laplace` (5):** `oneP`, `oneP_succ_succ`, `inner_oneP`,
  `norm_oneP_quot`, `free_scalar_spectral_sign_inconsistent`.
- **`free_scalar_axioms_derive_false`:** kernel three + bosonGramPerm + 8:
  - the five inconsistent axioms: vacuum_invariant, covariance, translations_generated,
    jointSpectralMeasure, spectralCondition
  - the three data axioms: poincareRep, energyMomentumOp, momentum_selfAdjoint
- **`freeScalarField_wightman_derives_false`:** kernel three + all 16, because it goes
  through the structure value. It now reads covariance off the field
  `(freeScalarField m hm).covariance` rather than the private axiom, as the scout's
  docstring claimed but its code did not do.
- **`*_stmt_refuted_by_rest`:** each closure is kernel three + bosonGramPerm + 7 of the 8
  above, and OMITS the axiom it refutes. This is the kernel form of the joint attribution:
  - `spectralCondition_stmt_refuted_by_rest` omits spectralCondition.
  - `covariance_stmt_refuted_by_rest` omits covariance.
  - `translations_generated_stmt_refuted_by_rest` omits translations_generated.

### Census delta to expect after landing

The module adds 33 declarations, plus auxiliaries:

- 23 pure.
- 5 impure through `bosonGramPerm_cons_laplace` only. These become pure after the
  fock-boson-laplace landing.
- 5 carry free-scalar axioms. 4 of them carry spectralCondition, so its carrier list goes
  9 → 13. `spectralCondition_stmt_refuted_by_rest` does not carry it.

These are refutation artifacts, not consumers, so they should be excluded through the
registry's `refutation_namespaces`.

## 6. Owner decisions this record surfaces (none taken here)

- **(A) Sign repair** in `def massShellRestrictionFn`: evaluate `𝓕f` at `(-ω_p, p)`, or use
  `𝓕⁻`.
  - It changes the elaborated statement of `freeScalarField_covariance_axiom` (through
    `segalFieldFn`) and leaves spectralCondition's statement untouched.
  - `massShellRestriction_nonzero` (ScalarField.lean:1271) evaluates at
    `massShellEmbed m hm 0`. Its proof would need the reflected point.
  - `ScalarFieldSignDefect.lean` stops compiling after the repair, which is intended. It
    would then be retired, or rewritten as a consistency note.
- **(B)** Delete or restate the family (the s904 precedent applies).
- **(C)** Re-witness `hydrogen_hamiltonian_selfadjoint_unconditional` in pure kernel (see §4).
- Side finding (scout, not kernel-checked): with Mathlib's `2π`-normalised Fourier kernel, the
  physical gap after repair is `2πm`. `hasMassGap m` stays satisfiable but is not sharp.
