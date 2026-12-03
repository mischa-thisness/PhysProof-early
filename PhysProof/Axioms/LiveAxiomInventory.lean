/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: live_axiom_inventory
label: Live Axiom Inventory (environment-verifiable name ledger)
phase: 0
difficulty: easy
blocks:
blockedBy: mathlib_debt, degenerate_statements
desc: 3-stratum ledger of the 91 live axiom names (14 + 57 + 20). The root build compares it with the environment in both directions.
relevance: Lists every live `axiom` declared in a PhysProof module; `assert_live_axiom_inventory_matches_env`, run in PhysProof.lean, fails the root build on any mismatch (91 == 91 today).
diffRationale: Pure-kernel decidable ledger arithmetic, disjointness proofs, and Meta env checks.
ref: PhysProof/Axioms/MathLibDebt.lean; PhysProof/Axioms/DegenerateStatements.lean
---
# Complete Live Axiom Inventory

Kernel-checked partition of all 91 live `axiom` declarations in `PhysProof/`.
-/

/- NARRATIVE
`MathLibDebt.lean` tracks two historical registries: `mathlibDebtItems` (43 entries,
split into 14 live `activeMathlibDebtItems` and 29 `retiredMathlibDebtItems`) and
`frontierResearchItems` (59 entries, of which 57 remain live `axiom` declarations and
2 have been retired to pure-kernel `theorem`s). Across the entire `PhysProof/` tree,
however, 20 additional live `axiom` declarations stand outside both registries —
spanning constructive QFT thermodynamic-limit and Osterwalder–Schrader debt, compact
Lie/GUT structure and embedding axioms, the private Gribov gauge-fixing obstruction
axiom, Lean4Lean metatheory soundness/adapter axioms, and pregeometry / quantum
Darwinism axioms.

This module records those exact 20 declarations in `unlistedLiveAxiomItems` (both as a
single canonical list and decomposed into five domain-typed category sublists), defines
`frontierResearchAxiomNames` together with its 57/2 active-vs-retired split, assembles
the 91-element `allLiveAxiomItems` ledger, and proves `Nodup`, exact cardinalities,
category decomposition, and pairwise `List.Disjoint` theorems in pure kernel.
-/

import PhysProof.Axioms.MathLibDebt
import PhysProof.Axioms.DegenerateStatements
import Mathlib.Data.List.Basic
import Mathlib.Data.List.Nodup
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel
import PhysProof.Util.AssertNativeCount

/-!
# Complete Live Axiom Inventory

Kernel-checked partition of all 91 live `axiom` declarations in `PhysProof/` across
`activeMathlibDebtItems` (14), `activeFrontierResearchItems` (57), and
`unlistedLiveAxiomItems` (20).
-/

/-!
## Scope note (integration review, 2026-11-12)

Added when this module was integrated. It says what the declarations below state; nothing
in the module was changed.

* `allLiveAxiomItems` is a hand-typed `List String`. The kernel checks its length (91; it was 96 until `freeScalarField_locality_axiom`
  was retired on 2026-11-13, and 95 until the D2 retirements of 2026-11-14),
  `Nodup` and the disjointness of its three parts. Until 2026-11-13 nothing in the build
  compared the list with the axiom constants of the environment. On 2026-11-12 the
  integration review compared it with `.axiom-closure-census.json` by script and found the
  same 96 names.
* Since 2026-11-13 the root file `PhysProof.lean` runs
  `assert_live_axiom_inventory_matches_env`, so the root build fails when an axiom is
  added or retired without updating the lists. The check at the bottom of THIS module
  (`assert_imported_axioms_in_live_inventory`) sees no project axiom, because none is in
  scope at this layer; it is not the comparison.
* Update (2026-11-12): Added `assert_imported_axioms_in_live_inventory` (executed at the
  bottom of this L0 module) and `assert_live_axiom_inventory_matches_env` /
  `assert_live_axiom_inventory_synced` (two-sided 96 == 96 environment equality check across
  all `ConstantInfo.axiomInfo` declarations under `PhysProof.*`, including `private axiom`s,
  verified against `import PhysProof` in `tests/test-lean-linter-robustness.lean` and ready
  for root `PhysProof.lean` hookup).
-/

namespace PhysProof.Axioms

/-! ## 1. Categorized Unlisted Live Axioms (20 total) -/

/-- Constructive QFT and Osterwalder–Schrader axioms not listed in
`activeMathlibDebtItems` or `frontierResearchItems` (3 items). -/
def constructiveQftUnlistedAxioms : List String :=
  [ "OSHamiltonian_axiom",
      -- PhysProof/Analysis/FunctionalIntegral/ReflectionPositivity.lean:593
      -- Self-adjoint OS Hamiltonian extraction (also in degenerateStatementItems).
    "mathlib_debt_limit_cluster_decomposition",
      -- PhysProof/Physics/QFT/Constructive/ThermodynamicLimit.lean:1354
      -- Infinite-volume cluster decomposition transfer (also in degenerateStatementItems).
    "mathlib_debt_limit_temperedness"
      -- PhysProof/Physics/QFT/Constructive/ThermodynamicLimit.lean:1407
      -- Infinite-volume Schwinger temperedness bound (also in degenerateStatementItems).
  ]

/-- Lie-group classification and GUT subgroup-inclusion axioms not listed in
`activeMathlibDebtItems` or `frontierResearchItems` (2 items; `inclSU5_Spin10` and
`inclPS_Spin10` became concrete definitions on 2026-11-14). -/
def lieGutUnlistedAxioms : List String :=
  [ "KillingFormNegativeDefinite.placeholder",
      -- PhysProof/Algebra/LieGroup/CompactSimple.lean:320
      -- Negative-definiteness of the Killing form on compact semisimple Lie algebras.
    "compact_simple_classification",
      -- PhysProof/Algebra/LieGroup/CompactSimple.lean:854
      -- Cartan–Killing classification witness (also in degenerateStatementItems).
  ]

/-- Private fiber-bundle / gauge-theory axioms not listed in
`activeMathlibDebtItems` or `frontierResearchItems` (1 item). -/
def gaugePrivateUnlistedAxioms : List String :=
  [ "gribov_no_global_gauge_axiom"
      -- PhysProof/Geometry/FiberBundle/GaugeTransformation.lean:695 (`private axiom`)
      -- Singer–Gribov topological obstruction to global continuous Coulomb gauge fixing.
  ]

/-- Lean4Lean metatheory kernel-interface, adapter, and paper-§6 falsifier axioms
not listed in `activeMathlibDebtItems` or `frontierResearchItems` (11 items). -/
def metatheoryUnlistedAxioms : List String :=
  [ "IsDefEq",
      -- PhysProof/Foundations/Metatheory/Soundness.lean:201
      -- Abstract definitional-equality relation of the Lean4Lean kernel model.
    "IsDefEq.closedN'",
      -- PhysProof/Foundations/Metatheory/Soundness.lean:225
      -- Closedness under context bound for definitional equality.
    "IsDefEq.weakN",
      -- PhysProof/Foundations/Metatheory/Soundness.lean:250
      -- Weakening preservation for definitional equality.
    "IsDefEq.isType",
      -- PhysProof/Foundations/Metatheory/Soundness.lean:267
      -- Well-typedness of sides of a definitional equality judgment.
    "IsDefEq.uniq",
      -- PhysProof/Foundations/Metatheory/Soundness.lean:301
      -- Type uniqueness up to definitional equality.
    "typeCheck_sound",
      -- PhysProof/Foundations/Metatheory/Soundness.lean:355
      -- Soundness of fuel-bounded `typeCheck` (also in degenerateStatementItems).
    "closedN'_through_adapter",
      -- PhysProof/Foundations/Metatheory/Lean4LeanAdapter.lean:298
      -- Transport of `closedN'` across the Lean4Lean AST adapter.
    "weakN_through_adapter",
      -- PhysProof/Foundations/Metatheory/Lean4LeanAdapter.lean:314
      -- Transport of `weakN` across the Lean4Lean AST adapter.
    "isType_through_adapter",
      -- PhysProof/Foundations/Metatheory/Lean4LeanAdapter.lean:330
      -- Transport of `isType` across the Lean4Lean AST adapter.
    "correspondence_falsifier_specified_to_H1",
      -- PhysProof/Foundations/Metatheory/SheafOfSorries.lean:392
      -- Paper-§6 sheaf-of-sorries boundary witness at level H1.
    "correspondence_falsifier_axiom_discharged_to_H2"
      -- PhysProof/Foundations/Metatheory/SheafOfSorries.lean:440
      -- Paper-§6 sheaf-of-sorries boundary witness at level H2.
  ]

/-- Pregeometry (causal sets) and quantum Darwinism axioms not listed in
`activeMathlibDebtItems` or `frontierResearchItems` (3 items). -/
def foundationsUnlistedAxioms : List String :=
  [ "order_plus_number_eq_geometry",
      -- PhysProof/Foundations/Pregeometry/CausalSet.lean:314
      -- Sorkin's "order + number = geometry" causal-set reconstruction thesis.
    "bekenstein_constrains_causet_size",
      -- PhysProof/Foundations/Pregeometry/CausalSet.lean:350
      -- Bekenstein entropy bound on finite causal-set cardinality.
    "strong_qd_implies_approx_sbs"
      -- PhysProof/Foundations/QuantumDarwinism/SpectrumBroadcast.lean:505
      -- Horodecki–Korbicz–Horodecki theorem: strong quantum Darwinism implies approximate SBS.
  ]

/-- The exact 20 live `axiom` declarations in `PhysProof/**/*.lean` that appear in
neither `activeMathlibDebtItems` nor `frontierResearchItems`. -/
def unlistedLiveAxiomItems : List String :=
  [ -- Constructive QFT / OS Hamiltonian (3)
    "OSHamiltonian_axiom",
    "mathlib_debt_limit_cluster_decomposition",
    "mathlib_debt_limit_temperedness",
    -- Lie groups & GUT embeddings (2)
    "KillingFormNegativeDefinite.placeholder",
    "compact_simple_classification",
    -- Private fiber-bundle / gauge obstruction (1)
    "gribov_no_global_gauge_axiom",
    -- Metatheory / Lean4Lean & SheafOfSorries (11)
    "IsDefEq",
    "IsDefEq.closedN'",
    "IsDefEq.weakN",
    "IsDefEq.isType",
    "IsDefEq.uniq",
    "typeCheck_sound",
    "closedN'_through_adapter",
    "weakN_through_adapter",
    "isType_through_adapter",
    "correspondence_falsifier_specified_to_H1",
    "correspondence_falsifier_axiom_discharged_to_H2",
    -- Pregeometry & Quantum Darwinism (3)
    "order_plus_number_eq_geometry",
    "bekenstein_constrains_causet_size",
    "strong_qd_implies_approx_sbs"
  ]

/-- Count of unlisted live project axioms. -/
def unlistedLiveAxiomCount : ℕ := unlistedLiveAxiomItems.length

/-! ## 2. Frontier-Research Axiom Names & Active/Retired Split -/

/-- Canonical name list of all `frontierResearchItems` entries (59 total: 57 live
`axiom` declarations and 2 entries retired to pure-kernel `theorem`s). -/
abbrev frontierResearchAxiomNames : List String := frontierResearchItems

/-- The 2 entries in `frontierResearchItems` that have been retired from `axiom`
to pure-kernel `theorem` declarations in-tree (`Sprinkling.lean:353` and
`AnomalyCancellation.lean:358`). -/
def retiredFrontierResearchItems : List String :=
  [ "MyrheimMeyer2dHolds.placeholder",
    "Spin10SpinorAnomalyFreeHolds.placeholder" ]

/-- The 57 entries of `frontierResearchItems` that remain live `axiom` declarations. -/
def activeFrontierResearchItems : List String :=
  frontierResearchItems.filter (fun name => !retiredFrontierResearchItems.contains name)

/-- Complete ledger of all 91 live `axiom` declarations across `PhysProof/**/*.lean`,
assembled as the disjoint concatenation of the three live strata:
`activeMathlibDebtItems` (14) + `activeFrontierResearchItems` (57) +
`unlistedLiveAxiomItems` (20) = 91. -/
def allLiveAxiomItems : List String :=
  activeMathlibDebtItems ++ activeFrontierResearchItems ++ unlistedLiveAxiomItems

/-- Total count of live `axiom` declarations in `PhysProof/**/*.lean`. -/
def allLiveAxiomCount : ℕ := allLiveAxiomItems.length

/-! ## 3. Kernel-Checked Counts, Nodup, Category Partition & Disjointness -/

theorem unlistedLiveAxiomItems_eq_categories :
    unlistedLiveAxiomItems =
      constructiveQftUnlistedAxioms ++
      lieGutUnlistedAxioms ++
      gaugePrivateUnlistedAxioms ++
      metatheoryUnlistedAxioms ++
      foundationsUnlistedAxioms := by
  decide

theorem unlistedLiveAxiomCount_eq : unlistedLiveAxiomCount = 20 := by
  decide

theorem unlistedLiveAxiomItems_category_lengths :
    constructiveQftUnlistedAxioms.length = 3 ∧
    lieGutUnlistedAxioms.length = 2 ∧
    gaugePrivateUnlistedAxioms.length = 1 ∧
    metatheoryUnlistedAxioms.length = 11 ∧
    foundationsUnlistedAxioms.length = 3 := by
  decide

theorem unlistedLiveAxiomItems_nodup : unlistedLiveAxiomItems.Nodup := by
  decide

theorem activeMathlibDebtItems_nodup : activeMathlibDebtItems.Nodup := by
  decide

theorem frontierResearchAxiomNames_nodup : frontierResearchAxiomNames.Nodup := by
  decide

theorem retiredFrontierResearchItems_nodup : retiredFrontierResearchItems.Nodup := by
  decide

theorem activeFrontierResearchItems_length : activeFrontierResearchItems.length = 57 := by
  decide

theorem retiredFrontierResearchItems_length : retiredFrontierResearchItems.length = 2 := by
  decide

theorem retiredFrontierResearchItems_sub_frontier :
    ∀ x ∈ retiredFrontierResearchItems, x ∈ frontierResearchAxiomNames := by
  decide

theorem frontierResearchItems_partition (x : String) :
    x ∈ frontierResearchAxiomNames ↔
      (x ∈ activeFrontierResearchItems ∨ x ∈ retiredFrontierResearchItems) := by
  constructor
  · intro hx
    by_cases hr : x ∈ retiredFrontierResearchItems
    · exact Or.inr hr
    · left
      simp [activeFrontierResearchItems, hx, hr]
  · rintro (ha | hr)
    · simp only [activeFrontierResearchItems, List.mem_filter] at ha
      exact ha.1
    · exact retiredFrontierResearchItems_sub_frontier x hr

theorem active_retired_frontier_disjoint :
    List.Disjoint activeFrontierResearchItems retiredFrontierResearchItems := by
  rw [List.Disjoint]; decide

theorem disjoint_unlisted_activeMathlibDebt :
    List.Disjoint unlistedLiveAxiomItems activeMathlibDebtItems := by
  rw [List.Disjoint]; decide

theorem disjoint_unlisted_mathlibDebtAll :
    List.Disjoint unlistedLiveAxiomItems mathlibDebtItems := by
  rw [List.Disjoint]; decide

theorem disjoint_unlisted_frontierResearch :
    List.Disjoint unlistedLiveAxiomItems frontierResearchAxiomNames := by
  rw [List.Disjoint]; decide

theorem disjoint_unlisted_activeFrontierResearch :
    List.Disjoint unlistedLiveAxiomItems activeFrontierResearchItems := by
  rw [List.Disjoint]; decide

theorem disjoint_activeMathlibDebt_frontierResearch :
    List.Disjoint activeMathlibDebtItems frontierResearchAxiomNames := by
  rw [List.Disjoint]; decide

theorem allLiveAxiomCount_eq : allLiveAxiomCount = 91 := by
  decide

theorem allLiveAxiomItems_nodup : allLiveAxiomItems.Nodup := by
  decide

/-- Every entry of `degenerateStatementItems` (9 entries on `main`) is accounted for in
`allLiveAxiomItems`: 4 sit in `activeMathlibDebtItems`, 0 sit in
`activeFrontierResearchItems`, and 5 sit in `unlistedLiveAxiomItems` (verified below by
`degenerateStatementItems_stratum_counts`). -/
theorem degenerateStatementItems_subset_allLive :
    ∀ x ∈ degenerateStatementItems, x ∈ allLiveAxiomItems := by
  decide

/-- Exact per-stratum breakdown of the 9 entries in `degenerateStatementItems`:
4 in `activeMathlibDebtItems`, 0 in `activeFrontierResearchItems`, and 5 in
`unlistedLiveAxiomItems`. -/
theorem degenerateStatementItems_stratum_counts :
    degenerateStatementItems.length = 9 ∧
    (degenerateStatementItems.filter (· ∈ activeMathlibDebtItems)).length = 4 ∧
    (degenerateStatementItems.filter (· ∈ activeFrontierResearchItems)).length = 0 ∧
    (degenerateStatementItems.filter (· ∈ unlistedLiveAxiomItems)).length = 5 := by
  decide

/-! ## 4. Inline Checks & Examples -/

#check @unlistedLiveAxiomItems
#check @frontierResearchAxiomNames
#check @activeFrontierResearchItems
#check @allLiveAxiomItems
#check @disjoint_unlisted_activeMathlibDebt
#check @disjoint_unlisted_frontierResearch
#check @allLiveAxiomItems_nodup

example : "gribov_no_global_gauge_axiom" ∈ unlistedLiveAxiomItems := by decide
example : "OSHamiltonian_axiom" ∈ unlistedLiveAxiomItems := by decide
example : "riemann_hypothesis_axiom" ∈ activeFrontierResearchItems := by decide
example : "MyrheimMeyer2dHolds.placeholder" ∉ activeFrontierResearchItems := by decide
example :
    activeMathlibDebtItems.length +
      activeFrontierResearchItems.length +
      unlistedLiveAxiomItems.length = allLiveAxiomCount := by
  decide

end PhysProof.Axioms

-- ============================================================
-- Mechanical honesty guards: 0 sorrys, 0 custom axioms.
namespace PhysProof.Axioms
assert_no_sorry unlistedLiveAxiomItems
assert_no_sorry allLiveAxiomItems
assert_no_sorry unlistedLiveAxiomItems_eq_categories
assert_no_sorry unlistedLiveAxiomCount_eq
assert_no_sorry unlistedLiveAxiomItems_category_lengths
assert_no_sorry unlistedLiveAxiomItems_nodup
assert_no_sorry activeMathlibDebtItems_nodup
assert_no_sorry frontierResearchAxiomNames_nodup
assert_no_sorry activeFrontierResearchItems_length
assert_no_sorry frontierResearchItems_partition
assert_no_sorry active_retired_frontier_disjoint
assert_no_sorry disjoint_unlisted_activeMathlibDebt
assert_no_sorry disjoint_unlisted_mathlibDebtAll
assert_no_sorry disjoint_unlisted_frontierResearch
assert_no_sorry disjoint_unlisted_activeFrontierResearch
assert_no_sorry disjoint_activeMathlibDebt_frontierResearch
assert_no_sorry allLiveAxiomCount_eq
assert_no_sorry allLiveAxiomItems_nodup
assert_no_sorry degenerateStatementItems_subset_allLive
assert_no_sorry degenerateStatementItems_stratum_counts

assert_pure_kernel unlistedLiveAxiomItems_eq_categories
assert_pure_kernel unlistedLiveAxiomCount_eq
assert_pure_kernel unlistedLiveAxiomItems_category_lengths
assert_pure_kernel unlistedLiveAxiomItems_nodup
assert_pure_kernel activeMathlibDebtItems_nodup
assert_pure_kernel frontierResearchAxiomNames_nodup
assert_pure_kernel activeFrontierResearchItems_length
assert_pure_kernel frontierResearchItems_partition
assert_pure_kernel active_retired_frontier_disjoint
assert_pure_kernel disjoint_unlisted_activeMathlibDebt
assert_pure_kernel disjoint_unlisted_mathlibDebtAll
assert_pure_kernel disjoint_unlisted_frontierResearch
assert_pure_kernel disjoint_unlisted_activeFrontierResearch
assert_pure_kernel disjoint_activeMathlibDebt_frontierResearch
assert_pure_kernel allLiveAxiomCount_eq
assert_pure_kernel allLiveAxiomItems_nodup
assert_pure_kernel degenerateStatementItems_subset_allLive
assert_pure_kernel degenerateStatementItems_stratum_counts

/-! ## 5. Environment-Backed Axiom Inventory Verifiers -/

/-- Map a full `PhysProof.*` declaration `Name` (unwrapping `_private.<Module>.0.` for
`private axiom` declarations) to the canonical short registry string used in
`MathLibDebt.lean` and `LiveAxiomInventory.lean` (preserving `<Parent>.placeholder` and
`IsDefEq.<child>`). -/
def canonShortAxiomName (n : Lean.Name) : String :=
  let u := (Lean.privateToUserName? n).getD n |>.eraseMacroScopes
  match u with
  | .str (.str _ parent) "placeholder" => s!"{parent}.placeholder"
  | .str (.str _ "IsDefEq") child => s!"IsDefEq.{child}"
  | .str _ s => s
  | _ => u.toString

/-- Collect all non-`native_decide` `ConstantInfo.axiomInfo` declarations of the project
present in `env` (including `private axiom`s via `Lean.privateToUserName?`), returning
`(unwrappedFullName, canonicalShortName)` pairs.

"Of the project" is decided by the DECLARING MODULE, not by the name: an axiom counts when
it is declared in a module named `PhysProof` or `PhysProof.*`, or in the file being
elaborated. An axiom written outside the `PhysProof` namespace is therefore still seen.

Limit: an axiom whose name has the shape of a generated `native_decide` auxiliary (see
`PhysProof.NativeCount.isGeneratedNativeAxiom`) is skipped even if it was written by hand;
`assert_native_axiom_count` is the check that counts those. -/
def collectEnvPhysProofAxioms (env : Lean.Environment) : Array (Lean.Name × String) := Id.run do
  let mut acc : Array (Lean.Name × String) := #[]
  for (name, cinfo) in env.constants do
    if let .axiomInfo _ := cinfo then
      if !PhysProof.NativeCount.isGeneratedNativeAxiom env name then
        let inProject : Bool := match env.getModuleIdxFor? name with
          | some idx => (`PhysProof).isPrefixOf env.header.moduleNames[idx.toNat]!
          | none => true
        if inProject then
          let u := (Lean.privateToUserName? name).getD name
          acc := acc.push (u, canonShortAxiomName name)
  return acc

/-- Layer-L0-safe environment check: verifies that every `PhysProof.*` `axiom` currently
present in `Lean.getEnv` is listed in `allLiveAxiomItems`, and that zero `PhysProof.*`
`axiom`s in `Lean.getEnv` appear in `retiredMathlibDebtItems` or
`retiredFrontierResearchItems`. -/
elab "assert_imported_axioms_in_live_inventory" : command => do
  let env ← Lean.getEnv
  let envAxioms := collectEnvPhysProofAxioms env
  let retiredAll := retiredMathlibDebtItems ++ retiredFrontierResearchItems
  let mut retiredFound : Array String := #[]
  let mut unlistedInEnv : Array String := #[]
  for (fullName, shortName) in envAxioms do
    if retiredAll.contains shortName then
      retiredFound := retiredFound.push s!"{shortName} ({fullName})"
    if !allLiveAxiomItems.contains shortName then
      unlistedInEnv := unlistedInEnv.push s!"{shortName} ({fullName})"
  unless retiredFound.isEmpty do
    Lean.throwError
      m!"assert_imported_axioms_in_live_inventory failed: retired axiom(s) still declared as \
       `axiom` in environment: {retiredFound.toList}"
  unless unlistedInEnv.isEmpty do
    Lean.throwError
      m!"assert_imported_axioms_in_live_inventory failed: `PhysProof.*` axiom(s) in \
       environment missing from `allLiveAxiomItems`: {unlistedInEnv.toList}"

private def verifyFullLiveAxiomInventorySync : Lean.Elab.Command.CommandElabM Unit := do
  let env ← Lean.getEnv
  let envAxioms := collectEnvPhysProofAxioms env
  let envShorts := envAxioms.map Prod.snd
  let retiredAll := retiredMathlibDebtItems ++ retiredFrontierResearchItems
  let mut retiredFound : Array String := #[]
  let mut missingFromInventory : Array String := #[]
  for (fullName, shortName) in envAxioms do
    if retiredAll.contains shortName then
      retiredFound := retiredFound.push s!"{shortName} ({fullName})"
    if !allLiveAxiomItems.contains shortName then
      missingFromInventory := missingFromInventory.push s!"{shortName} ({fullName})"
  let staleDebt := activeMathlibDebtItems.filter fun s => !envShorts.contains s
  let staleFrontier := activeFrontierResearchItems.filter fun s => !envShorts.contains s
  let staleUnlisted := unlistedLiveAxiomItems.filter fun s => !envShorts.contains s
  let mut dupEnv : Array String := #[]
  let sortedEnv := envShorts.qsort (· < ·)
  for i in [:sortedEnv.size] do
    if i + 1 < sortedEnv.size && sortedEnv[i]! == sortedEnv[i + 1]! then
      dupEnv := dupEnv.push sortedEnv[i]!
  unless retiredFound.isEmpty do
    Lean.throwError
      m!"LiveAxiomInventory sync failed: retired entry/entries still declared as `axiom`: \
       {retiredFound.toList}"
  unless missingFromInventory.isEmpty do
    Lean.throwError
      m!"LiveAxiomInventory sync failed: environment `PhysProof.*` axiom(s) missing from \
       `allLiveAxiomItems`: {missingFromInventory.toList}"
  unless staleDebt.isEmpty && staleFrontier.isEmpty && staleUnlisted.isEmpty do
    Lean.throwError
      m!"LiveAxiomInventory sync failed: inventory entries not found as live `axiom`s in \
       environment — activeMathlibDebtItems: {staleDebt}, \
       activeFrontierResearchItems: {staleFrontier}, \
       unlistedLiveAxiomItems: {staleUnlisted}"
  unless dupEnv.isEmpty && envAxioms.size == allLiveAxiomItems.length do
    Lean.throwError
      m!"LiveAxiomInventory sync failed: expected {allLiveAxiomItems.length} distinct \
       `PhysProof.*` axioms, found {envAxioms.size} (duplicates: {dupEnv.toList})"

/-- Full two-sided environment equality check (invoke after `import PhysProof`): verifies
exact bijection (`91 == 91`) between all non-`native_decide` `ConstantInfo.axiomInfo`
constants under `PhysProof.*` (including `private axiom`s) and `allLiveAxiomItems`,
checking each stratum (`activeMathlibDebtItems`, `activeFrontierResearchItems`,
`unlistedLiveAxiomItems`) individually and confirming zero overlap with retired lists. -/
elab "assert_live_axiom_inventory_matches_env" : command =>
  verifyFullLiveAxiomInventorySync

/-- Alias for `assert_live_axiom_inventory_matches_env`. -/
elab "assert_live_axiom_inventory_synced" : command =>
  verifyFullLiveAxiomInventorySync

assert_imported_axioms_in_live_inventory

/-! ## 6. Vendored-Library Axioms (outside the 91)

The vendored Lean-QuantumInfo libraries (`vendor/lean-quantuminfo`, built as the `ClassicalInfo`
and `QuantumInfo` libraries of this package) are imported by the root module through
`QuantumInfo.Finite.Entanglement` → `QuantumInfo.Finite.Entropy` → `QuantumInfo.Finite.Entropy.DPI`.
Their axioms are therefore in the root environment, but `collectEnvPhysProofAxioms` counts only
axioms declared in `PhysProof` modules. This section keeps a separate ledger for them, so the
91-axiom count keeps its meaning and the vendored trusted base is still checked in both
directions by `assert_vendored_axioms_match_env` in `PhysProof.lean`. -/

/-- Root module names of the vendored libraries. Must name the same libraries as `VENDORED`
in `scripts/_lean_sources.py` (checked by `tests/test-lean-sources.py`). -/
def vendoredModuleRoots : List Lean.Name := [`ClassicalInfo, `QuantumInfo]

/-- Every live `axiom` declared in a vendored module, by canonical short name. Not part of
`allLiveAxiomItems`. `sandwichedRenyiEntropy_DPI_ax` restates the `sorry`'d theorem
`sandwichedRenyiEntropy_DPI` (sandwiched Rényi data-processing inequality, upstream TODO). -/
def vendoredLiveAxiomItems : List String := ["sandwichedRenyiEntropy_DPI_ax"]

theorem vendoredLiveAxiomItems_length : vendoredLiveAxiomItems.length = 1 := by
  decide

theorem vendoredLiveAxiomItems_nodup : vendoredLiveAxiomItems.Nodup := by
  decide

theorem disjoint_vendored_allLive :
    List.Disjoint vendoredLiveAxiomItems allLiveAxiomItems := by
  rw [List.Disjoint]; decide

assert_no_sorry vendoredLiveAxiomItems_length
assert_no_sorry vendoredLiveAxiomItems_nodup
assert_no_sorry disjoint_vendored_allLive
assert_pure_kernel vendoredLiveAxiomItems_length
assert_pure_kernel vendoredLiveAxiomItems_nodup
assert_pure_kernel disjoint_vendored_allLive

/-- Collect the non-`native_decide` axioms in `env` whose DECLARING MODULE belongs to a
vendored library (root in `vendoredModuleRoots`), as `(unwrappedFullName, canonicalShortName)`.
Declarations of the file being elaborated are never vendored. -/
def collectEnvVendoredAxioms (env : Lean.Environment) : Array (Lean.Name × String) := Id.run do
  let mut acc : Array (Lean.Name × String) := #[]
  for (name, cinfo) in env.constants do
    if let .axiomInfo _ := cinfo then
      if !PhysProof.NativeCount.isGeneratedNativeAxiom env name then
        if let some idx := env.getModuleIdxFor? name then
          if vendoredModuleRoots.contains (env.header.moduleNames[idx.toNat]!).getRoot then
            let u := (Lean.privateToUserName? name).getD name
            acc := acc.push (u, canonShortAxiomName name)
  return acc

/-- Two-sided check (invoke after `import PhysProof`): the vendored axioms in the environment
are exactly `vendoredLiveAxiomItems`. A new vendored axiom, or a listed one that disappears,
fails the build. -/
elab "assert_vendored_axioms_match_env" : command => do
  let env ← Lean.getEnv
  let envAxioms := collectEnvVendoredAxioms env
  let envShorts := envAxioms.map Prod.snd
  let unlisted := (envAxioms.filter fun (_, s) => !vendoredLiveAxiomItems.contains s).map
    fun (n, s) => s!"{s} ({n})"
  let found := envAxioms.map fun (n, s) => s!"{s} ({n})"
  let stale := vendoredLiveAxiomItems.filter fun s => !envShorts.contains s
  unless unlisted.isEmpty do
    Lean.throwError
      m!"assert_vendored_axioms_match_env failed: vendored axiom(s) in environment missing \
       from `vendoredLiveAxiomItems`: {unlisted.toList}"
  unless stale.isEmpty do
    Lean.throwError
      m!"assert_vendored_axioms_match_env failed: `vendoredLiveAxiomItems` entries not found \
       as vendored `axiom`s in environment: {stale}"
  unless envAxioms.size == vendoredLiveAxiomItems.length do
    Lean.throwError
      m!"assert_vendored_axioms_match_env failed: expected {vendoredLiveAxiomItems.length} \
       vendored axioms, found {envAxioms.size}: {found.toList}"

end PhysProof.Axioms
