# s919 repair `berry-keating`: the Berry-Keating axiom restated as Mathlib's `RiemannHypothesis`

Apply from the repo root: `git apply META/s919-scope/repair/berry-keating/berry-keating.patch`.
`git apply --check` passes against HEAD `aef777dde`, where the target file's sha256 is
`19aee529…3874102`. The patch touches only `PhysProof/Targets/RiemannHypothesis.lean`
(+459 / -280 lines, from `git apply --numstat`). The clean patched file is `staged/RiemannHypothesis.lean`, sha256
`18006787…a63f`. Applying the patch to a scratch copy of the HEAD file gives a byte-identical
result (checked with `cmp`). The tree was not modified.

## What the patch does

- **The axiom is restated and renamed.** The old axiom was
  `axiom berry_keating_operator_existence_axiom : BerryKeatingOperatorExistenceProperty`.
  It becomes `axiom riemann_hypothesis_axiom : _root_.RiemannHypothesis` (staged :936). That is
  Mathlib's definition, verbatim: the audit copy checks
  `type_of% @riemann_hypothesis_axiom = RiemannHypothesis` by `rfl`. I renamed it because the old
  name asserts "operator existence", and the statement has no operator content. Every
  `#print axioms` line, the census and the ledger would keep repeating that claim.
- **The old name is now a deprecated theorem** with the old statement (staged :961-964):
  `@[deprecated berryKeatingOperatorExistenceProperty (since := "2026-10-06")] theorem
  berry_keating_operator_existence_axiom : BerryKeatingOperatorExistenceProperty`.
  It is proved from `riemann_hypothesis_axiom`, so it is **not** retired by proof. A pre-s919
  consumer still compiles and gets exactly one deprecation warning (`DeprecationControl.out`).
  This is the first `@[deprecated]` in the project. If you would rather keep the old name, see
  "Alternative" at the end.
- **The equivalence chain is in-tree and pure kernel.** These four theorems sit after the
  diagonal witness, which they need:
  - `re_pos_and_re_lt_one_of_riemannZeta_eq_zero` (:779). A zero that is not a trivial zero lies
    in the open strip. Unlike the scout version, it drops the unused `s ≠ 1` hypothesis.
  - `forall_nontrivialZetaZero_re_eq_half_iff_riemannHypothesis` (:856). Strip-RH ⇔ Mathlib RH.
  - `berryKeatingOperatorExistenceProperty_iff_forall_re_eq_half` (:880). Property ⇔ strip-RH,
    with the operator half supplied by `berryKeatingOperator_exists_diagonal`.
  - `berryKeatingOperatorExistenceProperty_iff_riemannHypothesis` (:898). This is the in-tree
    form of the scout's `bk_axiom_statement_iff_RH`.
- **`berryKeatingConjecture_unconditional` is re-proved** (:991) as
  `berryKeatingOperator_exists_diagonal`. The statement is unchanged and the closure is now the
  kernel three. Its conclusion is exactly the diagonal theorem's five-binder existential, so the
  re-proof needed no change to the statement.
- **`berryKeatingOperatorExistenceProperty`** (:949) keeps its statement. Its body is now
  `…_iff_riemannHypothesis.mpr riemann_hypothesis_axiom`.
- **Unchanged:** `BerryKeatingOperatorExistenceProperty` (def), all eight Path β projections,
  `berryKeatingConjecture`, `spectralBridge`, `riemannHypothesis_conditional`, the diagonal
  witness, and the Montgomery/Connes placeholders. No statement weakened.
- **Docstrings rewritten.** Nothing now claims operator content the statement lacks. The rewrites
  cover the dashboard `desc`, the module doc's Main definitions and Status, NARRATIVE, PLAIN
  (confidence 70 → 72), the `BerryKeatingOperator`/`berryKeatingConjecture` honesty notes, the
  property section and the def, the Path β intro, the `criticalLineDecomposition` and `toExistential`
  docstrings, the diagonal-section notes, and the `exists_diagonal` docstring.
  - `spectralBridge` and `riemannHypothesis_conditional` were titled "If the Berry-Keating operator
    exists, RH follows". Their operator argument is unused, and the docstrings now say so.
  - The Path β intro and the property docstring named type-level projections (`HilbertSpace`, …)
    that never existed. That is corrected.
- **Added `import PhysProof.Util.AssertPureKernel`**, which was already in the transitive closure.
- **New in-file pins.** Five `assert_pure_kernel` lines sit at the end of the inline-validation
  block (:1220-1224): `berryKeatingConjecture_unconditional` plus the four equivalence theorems.
  They are deliberately not in the auto-generated `Sorry regression guards` block, so
  `generate-guards.py` cannot drop them.

## Measured `#print axioms` closures (K3 = propext, Classical.choice, Quot.sound)

Before: `PristineAudit.out`. After: `PatchedAudit.out`.

| declaration | before | after |
|---|---|---|
| `PhysProof.RiemannHypothesis.berry_keating_operator_existence_axiom` | **AXIOM**, K3 + itself | **theorem** (deprecated), K3 + `riemann_hypothesis_axiom` |
| `PhysProof.RiemannHypothesis.riemann_hypothesis_axiom` | did not exist | **AXIOM**, K3 + itself (K3 comes from the type: `riemannZeta`) |
| `PhysProof.RiemannHypothesis.berryKeatingOperatorExistenceProperty` | K3 + `berry_keating_operator_existence_axiom` | K3 + `riemann_hypothesis_axiom` |
| `PhysProof.RiemannHypothesis.berryKeatingConjecture_unconditional` | K3 + `berry_keating_operator_existence_axiom` | **K3** |
| `…re_pos_and_re_lt_one_of_riemannZeta_eq_zero` (new) | did not exist | K3 |
| `…forall_nontrivialZetaZero_re_eq_half_iff_riemannHypothesis` (new) | did not exist | K3 |
| `…berryKeatingOperatorExistenceProperty_iff_forall_re_eq_half` (new) | did not exist | K3 |
| `…berryKeatingOperatorExistenceProperty_iff_riemannHypothesis` (new) | did not exist | K3 |

The following 17 declarations are unchanged and all K3: `BerryKeatingOperatorExistenceProperty`
and its 8 Path β projections, `berryKeatingConjecture`, `berryKeatingOperator_exists_diagonal`,
`diagonalBerryKeatingOperator`, `diagonalBKSpectralMeasure_representsC`, `spectralBridge` and
`riemannHypothesis_conditional`. `montgomeryPairCorrelation` and `connesTraceFormula` are also
unchanged, each resting on its own placeholder axiom.

Axioms declared under `PhysProof.RiemannHypothesis`:
- Before: `[ConnesTraceFormulaHolds.placeholder, berry_keating_operator_existence_axiom,
  MontgomeryPairCorrelationHolds.placeholder]`.
- After: `[riemann_hypothesis_axiom, ConnesTraceFormulaHolds.placeholder,
  MontgomeryPairCorrelationHolds.placeholder]`.

The axiom count is unchanged: one RH-strength axiom before, one after.

Tree-wide carriers. The census (`.axiom-closure-census.json`, generated 2026-10-06T22:20Z) lists
exactly three carriers of the old axiom: the axiom itself, `berryKeatingOperatorExistenceProperty`
and `berryKeatingConjecture_unconditional`. Only two Lean modules import
`Targets.RiemannHypothesis`: `PVMIntegrationAxiomAudit.lean` and `PhysProof.lean`. After the patch,
the carriers of `riemann_hypothesis_axiom` are the axiom, `berryKeatingOperatorExistenceProperty`
and the deprecated alias. The confinement pin below checks this in `PinsOnPatched` and in
`ImporterCompat`.

## Root pins to add to `PhysProof.lean`

These were exercised in module copies. `PinsOnPatched.out` passes all four, and so does
`ImporterCompat.out`, which compiles the patched module plus the whole body of
`PVMIntegrationAxiomAudit.lean`. `PinsOnPristineNegControl.out` errors on all four. Two of those
errors are load-bearing: `assert_axiom_retired` reports "IS declared", and `assert_pure_kernel`
names `berry_keating_operator_existence_axiom`. The other two fail as unknown constants.

```lean
-- s919: `berry_keating_operator_existence_axiom` (s250-s918) asserted
-- `BerryKeatingOperatorExistenceProperty`, which is pure-kernel equivalent to Mathlib's
-- `RiemannHypothesis` (`berryKeatingOperatorExistenceProperty_iff_riemannHypothesis`). It was
-- RESTATED and RENAMED, not retired by proof: the assumption lives on as
-- `riemann_hypothesis_axiom : RiemannHypothesis`, and the old name is a deprecated THEOREM with
-- the old statement, proved from it. This line asserts only that no AXIOM carries the old name.
assert_axiom_retired "PhysProof.RiemannHypothesis.berry_keating_operator_existence_axiom"
assert_pure_kernel PhysProof.RiemannHypothesis.berryKeatingConjecture_unconditional
assert_pure_kernel PhysProof.RiemannHypothesis.berryKeatingOperatorExistenceProperty_iff_riemannHypothesis
-- Optional: confine RH's reach. The gate's failure text says "recorded as false or suspect".
-- RH is neither (it is open), so the wording is off, but the two-direction confinement holds.
assert_axiom_carriers_confined
  PhysProof.RiemannHypothesis.riemann_hypothesis_axiom to
  PhysProof.RiemannHypothesis.riemann_hypothesis_axiom
  PhysProof.RiemannHypothesis.berryKeatingOperatorExistenceProperty
  PhysProof.RiemannHypothesis.berry_keating_operator_existence_axiom
```

The `assert_pure_kernel` lines repeat in-file pins, so they are optional at the root. Only
`assert_axiom_retired` needs root position, for the reason given at `PhysProof.lean:672`. Whatever
note sits next to it must not call this a retirement by proof.

## `PhysProof/Axioms/MathLibDebt.lean` ledger edit (owner decision on placement)

The ledger needs editing at `PhysProof/Axioms/MathLibDebt.lean:439-459`, in the
`mathlibDebtItems` entry that begins `"berry_keating_operator_existence_axiom",`. Its comment says
"the axiom asserts only operator EXISTENCE, not the spectral identification". That was false
before this patch: the statement was RH. Without an edit, `axiom-stratification.py` falls back to
its default level (4) for `riemann_hypothesis_axiom`.

**Placement is the owner's call.** Level 2 is defined in `scripts/axiom-stratification.py:9` as
"Mathlib Debt: Known math, principled gap-fill". RH is not known math. Moving the entry changes
the trust-weighted and pillar numbers.

**Option A (minimal: rename in place, stays level 2).** Replace lines 439-459 with:

```lean
    "riemann_hypothesis_axiom",
      -- RENAMED + RESTATED s919 (was "berry_keating_operator_existence_axiom", s250-s918).
      -- Statement: Mathlib's `RiemannHypothesis`, verbatim (Targets/RiemannHypothesis.lean).
      -- s919 proved, pure kernel, that the old statement `BerryKeatingOperatorExistenceProperty`
      -- is equivalent to RH (`berryKeatingOperatorExistenceProperty_iff_riemannHypothesis`):
      -- its operator half is the axiom-free diagonal witness
      -- `berryKeatingOperator_exists_diagonal`, and its critical-line half never mentions the
      -- operator. So this entry never tracked operator existence; it tracked RH. The old
      -- name survives as a deprecated theorem (same statement) proved from this axiom.
      -- Carriers: berryKeatingOperatorExistenceProperty and the deprecated alias.
      -- berryKeatingConjecture_unconditional is pure kernel since s919.
      -- Retirement plan: a proof of the Riemann Hypothesis. The s397 plan (build the
      -- Berry-Keating xp operator on L²(ℝ⁺), self-adjoint via Stone) would supply only the
      -- operator half, which was already free, and so retires nothing.
      -- CLASSIFICATION NOTE: listed here for tooling continuity; level 2 ("known math")
      -- overstates its warrant. RH is an open conjecture (Clay Millennium Prize).
```

**Option B (recommended: move to `frontierResearchItems`, level 4).**
1. Delete lines 439-459 from `mathlibDebtItems`.
2. Insert the entry into `frontierResearchItems`, before its closing `]` at :1452. The current last
   entry, `"ConstructorRetainsAbility.placeholder"` at :1447, needs a trailing comma added.
   Same comment as Option A, with the last two lines replaced by:
   `-- Open mathematical conjecture (Clay Millennium Prize), not infrastructure debt.`

The `frontierResearchItems` doc speaks of physics statements, so its doc paragraph (:1186-1212)
would want one sentence admitting an open mathematical conjecture. No `mathlibDebtCount` or
`frontierResearchCount` value is pinned anywhere (grep), so neither option breaks a build.

Also stale in the same file: `MathLibDebt.lean:390-391` says the transfer-matrix blocker "also
gates CPT, OS reconstruction, and Berry-Keating axioms". RH is not gated by it.

## `.refuted-axioms.json`

No entry. The axiom is not refuted. Its classification is UNDETERMINED: it is equivalent to RH, so
it can be neither proved nor refuted with current mathematics.

## Stale prose outside the patched file

- `docs/AXIOM-DISCHARGE-PROTOCOL.md:19`: lists `berry_keating_operator_existence_axiom (Riemann)` as
  a multi-session in-house build.
- `docs/AXIOM-DISCHARGE-PROTOCOL.md:145-147`: "Retires via the spectral bridge … once the
  unbounded-operator spectral story (charter Layer 1) closes". This is false: retiring it means
  proving RH.
- `dashboard/src/html/glossary.js:742`: "the Tier-5 Mathlib-debt `berry_keating_operator_existence_axiom`
  plus two placeholder axioms". Should name `riemann_hypothesis_axiom`, which is RH itself.
- `scripts/render-figure1-riemann.py:17, 131, 165, 170, 573`: Figure 1's "lone red node" is labelled
  `berry_keating_operator_existence_axiom`, and the figure draws `berryKeatingConjecture_unconditional`
  as its carrier. That theorem is no longer a carrier.
- `docs/pillar-criteria.json:239` (`referent_note`): still literally true, since the old name is no
  longer an axiom. Could add "(restated as `riemann_hypothesis_axiom`, s919)".
- `docs/PILLAR-COMPLETION-CRITERIA.md:115`: "`berryKeatingConjecture_unconditional` is the single
  existing positioning sorry". This was already stale before s919, and the theorem is now pure kernel.
- **Riemann paper (owner decision: revision or erratum).** The paper describes the axiom as
  operator existence, and s919 shows it is RH. Affected:
  - `Papers/riemann/drafts/08-bk-axiom.tex` (the whole chapter; statement at :90)
  - `drafts/06-stack.tex:709-787, 895-914`
  - `drafts/07-gaps.tex:98-124`
  - `drafts/02-contributions.tex:67`
  - `drafts/03-dag.tex:348, 377, 484`
  - `drafts/04-classifier.tex:196`
  - `CHAPTER-PLAN.md:298, 447, 509, 529-535, 627-644`
  - `Papers/riemann/index.html:133, 174, 184, 243, 371, 383, 487, 519, 529, 541, 765, 767, 782, 784,
    825, 829, 846, 870, 884, 888, 931, 943, 950, 966, 1195, 1213`
- **Other papers that name the axiom:** `Papers/awareness/index.html:547`,
  `Papers/awareness/figures/fig5-axiom-stratification.svg` and `Papers/yang-mills/index.html:1036, 1189`.
- **Generated, refreshed by tooling:**
  - `Papers/modules/PhysProof_Targets_RiemannHypothesis.html:157, 162`
  - `Papers/modules/PhysProof_Axioms_MathLibDebt.html:182`
  - `dashboard/src/assets/{riemann,awareness,yang-mills}-paper.js`
- **Historical, leave as is:** `docs/milestones/LUCID-700-DONE.md:117, 275, 305`, `JOURNAL/*` and
  `heartbeats.md`.
- **META scout:** `META/s919-scope/axiom-sweep/targets-meta/BerryKeatingIsRH.lean` should still
  compile after landing, because `type_of%` of the alias is the old property. It will now emit a
  deprecation warning.

Dot-files the tooling should regenerate:
- `.sorry-db`: the `berryKeatingConjecture_unconditional` record (s797 `axiom_discharged`, then
  closure K3), plus the 4 new theorems and the new axiom.
- `.axiom-closure-census.json`, `.axiom-stratification.json`, `.axiom-discharge-report.json`.
- `.conclusion-defeq-report.json`: its `obtain_rebuild_transitive` hit on
  `berryKeatingConjecture_unconditional` should clear.
- `.signature-registry`, `.witness-depth-report.json`, `.trust-factors.json` and `.papers-db`.

## Compile evidence (all via `probe.sh`; outputs in this directory)

| file | rc | result |
|---|---|---|
| `RiemannHypothesisPristine.lean` | 0 | 0 warnings (`Pristine.out`) |
| `RiemannHypothesisPatched.lean` (= staged) | 0 | 0 warnings, 0 errors (`Patched.out`) |
| `…PristineLint` / `…PatchedLint` (lakefile options: `relaxedAutoImplicit false`, `linter.mathlibStandardSet true`, `maxSynthPendingDepth 3`, `maxHeartbeats 500000`) | 0 / 0 | 11 / 11 warnings, identical messages (`*.warnings`): 10 over-length lines (dashboard header, PLAIN, svg, REFERENCES, guard comment) that only shifted line, plus the harness's own unscoped `maxHeartbeats` |
| `LintRunPristine` / `LintRunPatched` (root's `#lint only vacuousDecl sorryInDef barePropField impossibleInstance synTaut checkUnivs in PhysProof` + Mathlib `#lint`) | 1 / 1 | project linters 0 / 0 (1017 → 1022 declarations); Mathlib `#lint` 2 / 2, the same pre-existing docBlame on the Montgomery/Connes placeholder axioms |
| `RiemannHypothesisPristineAudit` / `…PatchedAudit` (closure audit appended) | 0 / 0 | see table above; patched also checks axiom/theorem kinds and the two `type_of%` equalities |
| `PinsOnPatched` / `PinsOnPristineNegControl` | 0 / 1 | 4 / 4 pins pass; 4 / 4 error on pristine |
| `DeprecationControl` (old-name consumer at the old type) | 0 | compiles; exactly 1 deprecation warning |
| `ImporterCompat` (patched module + full body of `PVMIntegrationAxiomAudit.lean` + the 4 root pins) | 0 | 0 warnings, 0 errors |

No line of more than 100 characters was added: the set of over-length lines is the same in
pristine and patched (`awk 'length>100'`). There is no `sorry`, `admit` or `native_decide`. The new
proof avoids the deprecated `push_neg` and uses `not_lt.mp` / `not_le.mp` instead.
`python3 -I mkcopies.py` regenerates every derived copy from pristine + staged + `appendix-*.txt`.

**Not checked:** a full `lake build` / root `PhysProof.lean` compile against the patched module.
`lake env` puts its own paths before a caller's `LEAN_PATH` (measured), so a staged-olean overlay
cannot go through `probe.sh`. `ImporterCompat` covers the one Lean importer besides the root, and
the root declares no theorems, only imports, pins and `#lint`.

## Alternative: keep the axiom name

If you prefer to keep the old name, do the following and drop `assert_axiom_retired`:
1. Rename `riemann_hypothesis_axiom` back to `berry_keating_operator_existence_axiom`, with
   statement `_root_.RiemannHypothesis`.
2. Delete the deprecated alias.
3. Leave the ledger string as is and rewrite only its comment.

The cost is that every `#print axioms` keeps reading "operator existence" for what is RH.
