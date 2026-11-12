/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: live_axiom_inventory
label: Live Axiom Inventory (hand-maintained name list)
phase: 0
difficulty: easy
blocks:
blockedBy: mathlib_debt, degenerate_statements
desc: A hand-maintained list of the 96 live project axiom names in 3 classes. The kernel checks that the lists are duplicate-free and disjoint; nothing in the build checks them against the environment.
relevance: Accounts for every live `axiom` declaration across PhysProof/**/*.lean in pure kernel.
diffRationale: Pure-kernel decidable ledger arithmetic and list disjointness proofs.
ref: PhysProof/Axioms/MathLibDebt.lean; PhysProof/Axioms/DegenerateStatements.lean
---
# Complete Live Axiom Inventory

Kernel-checked partition of all 96 live `axiom` declarations in `PhysProof/`.
-/

/- NARRATIVE
`MathLibDebt.lean` tracks two historical registries: `mathlibDebtItems` (43 entries,
split into 17 live `activeMathlibDebtItems` and 26 `retiredMathlibDebtItems`) and
`frontierResearchItems` (59 entries, of which 57 remain live `axiom` declarations and
2 have been retired to pure-kernel `theorem`s). Across the entire `PhysProof/` tree,
however, 22 additional live `axiom` declarations stand outside both registries —
spanning constructive QFT thermodynamic-limit and Osterwalder–Schrader debt, compact
Lie/GUT structure and embedding axioms, the private Gribov gauge-fixing obstruction
axiom, Lean4Lean metatheory soundness/adapter axioms, and pregeometry / quantum
Darwinism axioms.

This module records those exact 22 declarations in `unlistedLiveAxiomItems` (both as a
single canonical list and decomposed into five domain-typed category sublists), defines
`frontierResearchAxiomNames` together with its 57/2 active-vs-retired split, assembles
the 96-element `allLiveAxiomItems` ledger, and proves `Nodup`, exact cardinalities,
category decomposition, and pairwise `List.Disjoint` theorems in pure kernel.
-/

import PhysProof.Axioms.MathLibDebt
import PhysProof.Axioms.DegenerateStatements
import Mathlib.Data.List.Basic
import Mathlib.Data.List.Nodup
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

/-!
# Complete Live Axiom Inventory

Kernel-checked partition of all 96 live `axiom` declarations in `PhysProof/` across
`activeMathlibDebtItems` (17), `activeFrontierResearchItems` (57), and
`unlistedLiveAxiomItems` (22).
-/

/-!
## Scope note (integration review, 2026-11-12)

Added when this module was integrated. It says what the declarations below state; nothing
in the module was changed.

* `allLiveAxiomItems` is a hand-typed `List String`. The kernel checks its length (96),
  `Nodup` and the disjointness of its three parts. Nothing in the build compares the list
  with the axiom constants of the environment, so it goes stale without any error when an
  axiom is added or retired. On 2026-11-12 the integration review compared it with
  `.axiom-closure-census.json` by script and found the same 96 names.
-/

namespace PhysProof.Axioms

/-! ## 1. Categorized Unlisted Live Axioms (22 total) -/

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
`activeMathlibDebtItems` or `frontierResearchItems` (4 items). -/
def lieGutUnlistedAxioms : List String :=
  [ "KillingFormNegativeDefinite.placeholder",
      -- PhysProof/Algebra/LieGroup/CompactSimple.lean:320
      -- Negative-definiteness of the Killing form on compact semisimple Lie algebras.
    "compact_simple_classification",
      -- PhysProof/Algebra/LieGroup/CompactSimple.lean:854
      -- Cartan–Killing classification witness (also in degenerateStatementItems).
    "inclSU5_Spin10",
      -- PhysProof/Physics/GUT/Spin10Model.lean:282
      -- Georgi–Glashow SU(5) →* Spin(10) group inclusion (also in degenerateStatementItems).
    "inclPS_Spin10"
      -- PhysProof/Physics/GUT/Spin10Model.lean:305
      -- Pati–Salam →* Spin(10) group inclusion (also in degenerateStatementItems).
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

/-- The exact 22 live `axiom` declarations in `PhysProof/**/*.lean` that appear in
neither `activeMathlibDebtItems` nor `frontierResearchItems`. -/
def unlistedLiveAxiomItems : List String :=
  [ -- Constructive QFT / OS Hamiltonian (3)
    "OSHamiltonian_axiom",
    "mathlib_debt_limit_cluster_decomposition",
    "mathlib_debt_limit_temperedness",
    -- Lie groups & GUT embeddings (4)
    "KillingFormNegativeDefinite.placeholder",
    "compact_simple_classification",
    "inclSU5_Spin10",
    "inclPS_Spin10",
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

/-- Complete ledger of all 96 live `axiom` declarations across `PhysProof/**/*.lean`,
assembled as the disjoint concatenation of the three live strata:
`activeMathlibDebtItems` (17) + `activeFrontierResearchItems` (57) +
`unlistedLiveAxiomItems` (22) = 96. -/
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

theorem unlistedLiveAxiomCount_eq : unlistedLiveAxiomCount = 22 := by
  decide

theorem unlistedLiveAxiomItems_category_lengths :
    constructiveQftUnlistedAxioms.length = 3 ∧
    lieGutUnlistedAxioms.length = 4 ∧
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

theorem allLiveAxiomCount_eq : allLiveAxiomCount = 96 := by
  decide

theorem allLiveAxiomItems_nodup : allLiveAxiomItems.Nodup := by
  decide

/-- Every entry of `degenerateStatementItems` (the 9 s919 relabelled axioms) is
accounted for in `allLiveAxiomItems`: 3 sit in `activeMathlibDebtItems` and 6 sit in
`unlistedLiveAxiomItems`. -/
theorem degenerateStatementItems_subset_allLive :
    ∀ x ∈ degenerateStatementItems, x ∈ allLiveAxiomItems := by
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
end PhysProof.Axioms
