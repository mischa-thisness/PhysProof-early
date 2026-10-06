# gauge-division repair: FOLLOWUPS (session 919)

Branch `worktree-wf_97f5dd96-6f2-1`, commit `56002727d` (base `f3b6e4ff3`; the only newer
main commit, `aef777dde`, touches META files and `.process-experiments.jsonl` only, so the
patch applies cleanly to main). Patch: `gauge-division.patch` in this directory
(`git apply` from the repo root).

Approved repair implemented as stated: `PrincipalBundle` gained the field
`division_continuous : HasContinuousDivision G proj`; inverse continuity is a theorem;
`gaugeElement_inv_continuous_axiom` is DELETED; the s919 counter-model stays a
kernel-checked refutation over a frozen copy of the old field set.

## What changed (4 Lean files)

* `PhysProof/Geometry/FiberBundle/PrincipalBundle.lean`
  * NEW `HasContinuousDivision (G) (proj)` (def, Prop): `∃ δ : P × P → G`, continuous on
    `{pq | proj pq.1 = proj pq.2}`, with `δ (p, q) • p = q` on it. Docstring cites
    Husemoller, *Fibre Bundles* (3rd ed.), Ch. 4 §2 (translation function).
  * NEW `hasContinuousDivision_of_local_coords`: open cover + continuous equivariant
    fibre coordinates + fibre transitivity ⇒ `HasContinuousDivision` (no bundle needed;
    the scout's local-triviality argument, generalised to raw chart coordinates).
  * NEW field `PrincipalBundle.division_continuous` (last field), with the s919 docstring.
  * NEW `PrincipalBundle.division`, `division_smul`, `continuousOn_division`, `eq_division`.
  * Prose: structure docstring (property 4, implementation note), module header, NARRATIVE
    (it previously claimed the structure carried "local triviality"; it never did).
* `PhysProof/Geometry/FiberBundle/GaugeTransformation.lean`
  * DELETED `private axiom gaugeElement_inv_continuous_axiom` and
    `gaugeElement_inv_continuous_axiom_yields_false`.
  * NEW `GaugeTransformation.gaugeElement_eq_division`, `continuous_gaugeElement`,
    `continuous_gaugeElement_inv_smul` (the deleted axiom's conclusion, verbatim).
  * `GaugeTransformation.inv'`: `continuous_toFun := f.continuous_gaugeElement_inv_smul`.
    The `Group (GaugeTransformation PB)` instance is unchanged and now axiom-free; it is the
    only such instance, so the scout's instance-leakage trap no longer applies.
  * Frozen record, namespace `GaugeInvRefutation`: NEW structures
    `PrincipalBundleWithoutDivision`, `GaugeTransformationWithoutDivision` (field blocks
    textually identical to the s918 `PrincipalBundle` / `GaugeTransformation`, checked by
    `diff` against `git show f3b6e4ff3:...`), `PrincipalBundleWithoutDivision.fiber_is_torsor`,
    `GaugeTransformationWithoutDivision.{gaugeElement, gaugeElement_spec,
    gaugeElement_unique, continuous_gaugeElement_inv_smul_of_division}`,
    `principalBundleEquiv : PrincipalBundle G P M ≃ {B // HasContinuousDivision G B.proj}`
    (both round trips `rfl`), `cexBundle_not_hasContinuousDivision`.
    `cexBundle` / `cexGauge` keep their names, retyped to the frozen structures.
  * `gaugeElement_inv_continuous_hypothesis_yields_false` keeps its NAME; its hypothesis is
    now the old axiom statement over the frozen structures (it cannot be stated over the
    new `PrincipalBundle`, where the statement is a theorem).
  * NEW `division_hypothesis_is_necessary` (modelled on `gribov_hypothesis_is_necessary`):
    `∃ B f, ¬ HasContinuousDivision CexG B.proj ∧ ¬ Continuous (p ↦ (f.gaugeElement p)⁻¹ • p)`.
  * Prose: PLAIN `breaks:`, NARRATIVE, s919 section docstring, `inv'` docstring.
* `PhysProof/Geometry/FiberBundle/LocalTriviality.lean`
  * `probeUnitBundle`: field supplied, `δ (p, q) = q * p⁻¹` (continuous everywhere).
  * NEW `PrincipalBundle.LocalTrivialization.division_eq_coord` (on a chart the field's δ is
    `c q * (c p)⁻¹`) + its `assert_no_sorry` guard.
  * PROBE 5 (`example`): every `LocallyTrivialPrincipalBundle`'s charts satisfy the
    hypotheses of `hasContinuousDivision_of_local_coords`.
* `PhysProof/Geometry/FiberBundle/CrossChartLift.lean`
  * `CrossChartWitness.trivBundle`: field supplied, `δ (p, q) = q.2 * p.2⁻¹`.

Constructor census (step 1): `grep` for the field-supplying lines over `PhysProof/`
found exactly three `PrincipalBundle` constructors: `GaugeInvRefutation.cexBundle`
(moved to the frozen structure), `probeUnitBundle`, `CrossChartWitness.trivBundle`.
`LocallyTrivialPrincipalBundle` is built at two sites,
`PrincipalBundle.Trivialization.toLocallyTrivial` and `CrossChartWitness.twoPatch`, and both
set `toPrincipalBundle :=` an existing bundle. No flat construction exists, so there was
nothing to derive from trivialisations; `hasContinuousDivision_of_local_coords` + PROBE 5
cover future ones. `HorizontalLiftGap.lean` reuses `probeUnitBundle` (unchanged).

## Root pins for PhysProof.lean

Replace lines 1031-1047 (the block headed
"`gaugeElement_inv_continuous_axiom` is kernel-refuted (session 919)", ending with
`assert_no_sorry PhysProof.gaugeElement_inv_continuous_axiom_yields_false`) by:

```lean
-- ============================================================
-- `gaugeElement_inv_continuous_axiom`: kernel-refuted, then RETIRED (session 919)
-- ============================================================
-- The s239 axiom asserted that every gauge transformation of every
-- `PrincipalBundle` has a continuous inverse. Through s918 `PrincipalBundle` did
-- not require the division map to be continuous, and on a bundle over a point with
-- a coset topology on `Perm ℚ` the inverse `p ↦ p σ` of the continuous gauge
-- transformation `p ↦ p σ⁻¹` (`σ x = 2x`) is discontinuous. Owner-approved repair
-- (s919): `PrincipalBundle` gained the field `division_continuous` (Husemoller,
-- Fibre Bundles, Ch. 4 §2: the translation function is continuous), the inverse's
-- continuity is the theorem `GaugeTransformation.continuous_gaugeElement_inv_smul`,
-- and the axiom is DELETED. The refutation stays kernel-checkable as a frozen record
-- over a verbatim copy of the s918 field set
-- (`GaugeInvRefutation.PrincipalBundleWithoutDivision`, related to the current
-- structure by `GaugeInvRefutation.principalBundleEquiv`), and
-- `division_hypothesis_is_necessary` shows the new field cannot be dropped.
-- The retirement gate below must sit HERE (the root), per its docstring.
assert_axiom_retired "PhysProof.gaugeElement_inv_continuous_axiom"
assert_pure_kernel PhysProof.GaugeTransformation.continuous_gaugeElement_inv_smul
assert_pure_kernel PhysProof.GaugeTransformation.inv'
assert_pure_kernel PhysProof.instGroupGaugeTransformation
assert_pure_kernel PhysProof.hasContinuousDivision_of_local_coords
assert_pure_kernel PhysProof.gaugeElement_inv_continuous_hypothesis_yields_false
assert_pure_kernel PhysProof.division_hypothesis_is_necessary
assert_pure_kernel PhysProof.GaugeInvRefutation.principalBundleEquiv
assert_pure_kernel PhysProof.GaugeInvRefutation.cexGauge
assert_pure_kernel PhysProof.GaugeInvRefutation.rmul_doubling_not_continuous
assert_pure_kernel PhysProof.GaugeInvRefutation.cexBundle_not_hasContinuousDivision
```

Pin changes against the current four:
* `assert_pure_kernel PhysProof.gaugeElement_inv_continuous_hypothesis_yields_false`: KEEP
  (same name; statement now over the frozen structures).
* `assert_pure_kernel PhysProof.GaugeInvRefutation.cexGauge`: KEEP (same name, frozen type).
* `assert_pure_kernel PhysProof.GaugeInvRefutation.rmul_doubling_not_continuous`: KEEP.
* `assert_no_sorry PhysProof.gaugeElement_inv_continuous_axiom_yields_false`: REMOVE (the
  declaration is deleted; this line makes the root build FAIL until removed).
* ADD `assert_axiom_retired "PhysProof.gaugeElement_inv_continuous_axiom"` plus the
  `assert_pure_kernel` lines above.

Verification: the block above was spliced into a scratch copy of PhysProof.lean and
elaborated against the worktree's built oleans: exit 0; every pin in the block passed, including `assert_axiom_retired`; the root's `#lint only vacuousDecl sorryInDef barePropField impossibleInstance synTaut checkUnivs in PhysProof` reported "Found 0 errors in 13852 declarations ... All linting checks passed!".
Negative control of the retirement gate: before the deletion, a probe importing
GaugeQuotient + AxiomCarriers with `assert_axiom_retired
"PhysProof.gaugeElement_inv_continuous_axiom"` FAILED, naming
`_private.PhysProof.Geometry.FiberBundle.GaugeTransformation.0.PhysProof.gaugeElement_inv_continuous_axiom`.
After the deletion the same line passes.

## MathLibDebt.lean ledger edit

`PhysProof/Axioms/MathLibDebt.lean:1120-1122`, inside `mathlibDebtItems`. Replace

```
    "gaugeElement_inv_continuous_axiom",
      -- Charter Layer 7 (principal bundles). Continuity of inversion in the
      -- gauge group. ~200-350 LOC.
```

with

```
    -- "gaugeElement_inv_continuous_axiom" — entry REMOVED s919: the private
    -- axiom (GaugeTransformation.lean, session 239; kernel-REFUTED s919 by
    -- `gaugeElement_inv_continuous_hypothesis_yields_false`) was DELETED once
    -- `PrincipalBundle` gained the field `division_continuous` (Husemoller's
    -- continuous translation function, Fibre Bundles Ch. 4 §2). Its conclusion
    -- is now the pure-kernel theorem
    -- `GaugeTransformation.continuous_gaugeElement_inv_smul`. The estimate
    -- (~200-350 LOC) was close: the repair is ~330 net added lines across four
    -- files, most of it the frozen-record refutation.
    -- `.refuted-axioms.json` carries it under `retired`.
```

`mathlibDebtCount` is `mathlibDebtItems.length` and nothing pins its value (grep), so
the count drops by one with no other edit.

## .refuted-axioms.json

If the axiom was added to `axioms[]` during s919, remove that entry. Append to `retired[]`:

```json
{
 "name": "gaugeElement_inv_continuous_axiom",
 "file": "PhysProof/Geometry/FiberBundle/GaugeTransformation.lean",
 "refuted_session": 919,
 "refuted_date": "2026-10-06",
 "deleted_session": 919,
 "deleted_date": "2026-10-06",
 "refutation": "gaugeElement_inv_continuous_hypothesis_yields_false (GaugeTransformation.lean, pure kernel: propext, Classical.choice, Quot.sound). It takes the axiom's statement as a hypothesis at Type; since the s919 repair it is stated over GaugeInvRefutation.PrincipalBundleWithoutDivision / GaugeTransformationWithoutDivision, verbatim copies of the s918 PrincipalBundle / GaugeTransformation field sets the axiom quantified over (GaugeInvRefutation.principalBundleEquiv: the current PrincipalBundle is exactly that field set plus HasContinuousDivision, both round trips rfl). Countermodel: a bundle over a point; structure group Perm Q (discrete); total space Perm Q acted on by left multiplication, a set open iff closed under right multiplication by the integer translations. The gauge transformation p -> p sigma^-1 (sigma x = 2x) is continuous; its gauge element is p sigma^-1 p^-1, so the inverse the axiom called continuous is p -> p sigma, which is not (rmul_doubling_not_continuous: the open set of integer translations pulls back to a set containing sigma^-1 but not sigma^-1 tau). ROOT CAUSE: the s239-s918 structure required freeness, transitivity and a continuous action but not a continuous division (translation) map, so a continuous gauge transformation can have a discontinuous gauge element; the s239 docstring's argument holds for locally trivial bundles only.",
 "refutation_decls": [
  "gaugeElement_inv_continuous_hypothesis_yields_false",
  "division_hypothesis_is_necessary",
  "GaugeInvRefutation.cexBundle_not_hasContinuousDivision",
  "GaugeInvRefutation.rmul_doubling_not_continuous",
  "GaugeInvRefutation.cexGauge_inv_map"
 ],
 "reproducer": "META/s919-scope/gauge-refute/GaugeInvRefute.lean",
 "resolution": "DELETED, by repairing the structure rather than rewiring consumers. PrincipalBundle gained the field division_continuous : HasContinuousDivision G proj (Husemoller, Fibre Bundles, 3rd ed., Ch. 4 s2: a principal G-space has a continuous translation function). The axiom's conclusion is now the pure-kernel theorem GaugeTransformation.continuous_gaugeElement_inv_smul (via continuous_gaugeElement), and GaugeTransformation.inv' uses it. The 7 former carriers (inv', instGroupGaugeTransformation, gaugeEquivalent_equiv, gaugeOrbit_eq_of_gaugeEquivalent, gribov_hypothesis_is_necessary, gaugeSetoid, GaugeQuotientSpace) close over the kernel three, plus the pre-existing LieAlgValued1FormIsSmooth.placeholder for the five whose statements mention ConnectionForm. Constructors supplied the field: probeUnitBundle (q * p^-1) and CrossChartWitness.trivBundle (q.2 * p.2^-1); both LocallyTrivialPrincipalBundle constructions in the tree reuse an existing PrincipalBundle, and hasContinuousDivision_of_local_coords derives the field from chart coordinates for future ones. The live form gaugeElement_inv_continuous_axiom_yields_false was deleted with the axiom. division_hypothesis_is_necessary (pure kernel) proves the field cannot be dropped; GaugeTransformationWithoutDivision.continuous_gaugeElement_inv_smul_of_division proves it suffices. Root gate: assert_axiom_retired \"PhysProof.gaugeElement_inv_continuous_axiom\".",
 "authorized_by": "owner approval, session 919: add a HasContinuousDivision field to PrincipalBundle, prove inverse continuity, delete the axiom; the s919 counter-model stays as a frozen-record refutation of the old structure"
}
```

## Stale prose outside my files (not edited)

* `PhysProof.lean:1031-1047`: pin block, see above.
* `PhysProof/Axioms/MathLibDebt.lean:1120-1122`: ledger entry, see above.
* `Papers/modules/PhysProof_Geometry_FiberBundle_GaugeTransformation.html:149`: "Continuity of
  the inverse gauge transformation ... Status: recorded as a Mathlib-debt axiom, not proved
  internally." Now proved from `division_continuous`.
* `Papers/modules/PhysProof_Geometry_FiberBundle_GaugeTransformation.html:215`: epistemic-status
  paragraph counts the inverse's continuity as axiom-carried.
* `Papers/modules/PhysProof_Geometry_FiberBundle_GaugeTransformation.html:94`: describes the
  bundle as "action is free and fibers are torsors"; add continuous division.
* `Papers/modules/PhysProof_Geometry_FiberBundle_PrincipalBundle.html:90, 100-101`: the field
  list (projection, freeness, fibre transitivity) lacks the new fifth condition.
* `dashboard/src/html/glossary.js:2215`: "(alongside `gaugeElement_inv_continuous_axiom`)" as
  live debt.
* `docs/MATHLIB-BLOCKERS-REPORT.md:444-448`: historical plan ("Add a Mathlib-debt axiom
  `gaugeElement_continuous`"); historical doc, add a banner or leave.
* `.references-db:11664`: cached copy of the old GaugeTransformation NARRATIVE (regenerated
  from source).
* Generated censuses naming the axiom (regenerate, do not hand-edit):
  `.axiom-closure-census.json`, `.axiom-dependency-matrix.json`, `.axiom-stratification.json`,
  `.genuine-closure-report.json`.
* Historical, leave as is: `JOURNAL/session-239.md:63`, `heartbeats.md:30990`.

## Measured #print axioms closures

Measured with `lake env lean -DmaxHeartbeats=500000` on probes importing the built modules
(before: worktree at `f3b6e4ff3` with warm cache; after: this commit, all touched modules
rebuilt with `scripts/lake-build.sh`). K3 = [propext, Classical.choice, Quot.sound];
AX = `PhysProof.gaugeElement_inv_continuous_axiom` (private); PH =
`LieAlgValued1FormIsSmooth.placeholder`.

| declaration | before | after |
|---|---|---|
| `GaugeTransformation.inv'` | K3 + AX | K3 |
| `instGroupGaugeTransformation` | K3 + AX | K3 |
| `gaugeEquivalent_equiv` | K3 + AX + PH | K3 + PH |
| `gaugeOrbit_eq_of_gaugeEquivalent` | K3 + AX + PH | K3 + PH |
| `gribov_hypothesis_is_necessary` | K3 + AX + PH | K3 + PH |
| `gaugeSetoid` | K3 + AX + PH | K3 + PH |
| `GaugeQuotientSpace` | K3 + AX + PH | K3 + PH |
| `gaugeElement_inv_continuous_hypothesis_yields_false` | K3 | K3 (restated over frozen structures) |
| `gaugeElement_inv_continuous_axiom_yields_false` | K3 + AX | deleted |
| `GaugeInvRefutation.cexGauge` / `cexBundle` / `cexGauge_inv_map` / `rmul_doubling_not_continuous` | K3 | K3 |
| NEW `GaugeTransformation.continuous_gaugeElement_inv_smul`, `continuous_gaugeElement`, `gaugeElement_eq_division` | n/a | K3 |
| NEW `hasContinuousDivision_of_local_coords`, `PrincipalBundle.division`, `division_smul`, `continuousOn_division`, `eq_division` | n/a | K3 |
| NEW `PrincipalBundle.LocalTrivialization.division_eq_coord` | n/a | K3 |
| NEW `division_hypothesis_is_necessary`, `GaugeInvRefutation.cexBundle_not_hasContinuousDivision`, `principalBundleEquiv`, `PrincipalBundleWithoutDivision.fiber_is_torsor`, `GaugeTransformationWithoutDivision.gaugeElement`, `continuous_gaugeElement_inv_smul_of_division` | n/a | K3 |
| `probeUnitBundle`, `CrossChartWitness.trivBundle`, `CrossChartWitness.twoPatch` | K3 | K3 |

PH enters the five ConnectionForm carriers through their statements
(`gaugeActionOnConnection` builds a `LieAlgValued1Form` whose `smooth` field uses the
placeholder), exactly as in the scout's sweep; it is not new.

## Build record

* `bash scripts/lake-build.sh PhysProof.Geometry.FiberBundle.PrincipalBundle`: success.
* `bash scripts/lake-build.sh PhysProof.Geometry.FiberBundle.GaugeQuotient` (rebuilds
  GaugeTransformation, the only other importer of it): success, 8269 jobs. Re-run after the
  last comment edit: success.
* `bash scripts/lake-build.sh PhysProof.Geometry.FiberBundle.CrossChartLift` (rebuilds
  LocalTriviality): success, 8269 jobs.
* `bash scripts/lake-build.sh PhysProof` (root; every transitive importer of
  PrincipalBundle): 8766 of 8768 jobs green. The single failure is the root module itself, at
  `PhysProof.lean:1047:16: Unknown constant
  PhysProof.gaugeElement_inv_continuous_axiom_yields_false`, the stale pin this patch cannot
  remove (PhysProof.lean is orchestrator-owned). In that same run the root's `#lint` reported
  0 errors in 13852 declarations. No other job failed (`grep -c` of failed-job markers in the
  log = 1).
* Scratch copy of PhysProof.lean with the replacement block above, elaborated with
  `lake env lean -DmaxHeartbeats=500000` against the built oleans: exit 0; every pin in the block passed, including `assert_axiom_retired`; the root's `#lint only vacuousDecl sorryInDef barePropField impossibleInstance synTaut checkUnivs in PhysProof` reported "Found 0 errors in 13852 declarations ... All linting checks passed!".
* New warnings: none in the touched files apart from long-line warnings on pre-existing
  lines (the only long line I added is the PLAIN `breaks:` metadata line, which is one line
  by format, as before). I changed one new `show` to `change` to avoid a style warning.
* Dot-files: the build wrapper rewrote `.last-build-emit`; it was restored with
  `git checkout` and is not in the commit.

