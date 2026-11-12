/- @dashboard
id: degenerate_statements
label: Degenerate-statement register (s919)
phase: 0
difficulty: easy
blocks:
blockedBy:
desc: Register of the eleven project axioms whose statements are provable as typed (nine from the s919 axiom soundness sweep, two registered 2026-11-12). A label, not a level.
relevance: Lists the axioms kept by owner decision with a DEGENERATE STATEMENT banner, pending restatement. Read by scripts/axiom-stratification.py for its degenerate_statement flag.
diffRationale: Pure tracking, split from MathLibDebt.lean in s919 (see the module docstring). 0 sorrys, 0 axioms.
ref: META/s919-scope/axiom-sweep/DIGEST.md; META/s919-scope/repair/degenerate-relabel/FOLLOWUPS.md
links:
  - s919 axiom sweep digest | META/s919-scope/axiom-sweep/DIGEST.md | doc
---
# Degenerate-statement register

Eleven axioms whose statements, as typed, are provable without them.
-/

/- NARRATIVE
The s919 axiom soundness sweep found nine project axioms whose statements say less than
their names and docstrings claim: each is inhabited by a trivial witness (the trivial
group hom, the identity function, a constant analytic function, the A1 root system,
a checker stub that never accepts). The owner kept them as axioms, relabelled, pending
restatement; this file is the register of that label. It is a separate module, not a
list inside MathLibDebt.lean, because adding two declarations to MathLibDebt.lean
reordered its constants and tripped a Lean v4.30.0-rc1 axiom-cache defect that dropped
an axiom from the cached closure of the Margolus-Levitin inductive (the in-build pin in
Validation/QuantumSpeedLimitDatumTest.lean caught it; that pin was retired with the axiom on
2026-10-23 and the file now carries assert_pure_kernel guards). This file declares no inductive,
so it cannot trigger that defect.
-/

/- PLAIN
Think of a library shelf of **labelled jars** where eleven labels promise a rare spice but the jar
holds only salt: the salt is real, and the jar is not empty, yet the label says more than the
contents. This file is the list of those eleven jars, kept on the shelf with a sticker saying
"label oversells contents" until someone refills them with what the label names.
confidence: 72
breaks: The jars hold provable statements, not nothing, and "refilling" means restating the axiom so it carries its intended content, which may then be unprovable or even false; the list itself changes no level or count.
-/

/-! The register is plain data; it needs no imports. -/

namespace PhysProof.Axioms

/-! ## Degenerate-statement register (session 919)

Axioms whose statement, as typed, is provable without them: a kernel-checked witness
proves the exact type with no project axiom beyond what the type itself mentions (probes
under `META/s919-scope/axiom-sweep/`, adversarially rechecked in the `*-verify/`
siblings). Each statement therefore fails to say what its name and docstring describe,
and each axiom's docstring opens with a `**DEGENERATE STATEMENT (s919).**` banner.

Owner decision (s919): KEEP these as axioms, relabelled, pending restatements filed as
build-queue items (continuity decision `s919-degenerate-restatement-queue`). Membership is a LABEL, not a level: `scripts/axiom-stratification.py`
keeps every axiom at the level its other rules assign and only adds the flag
`degenerate_statement`, so no count moves. An entry leaves this list when its axiom is
restated (and the restatement re-tested) or retired. -/
def degenerateStatementItems : List String :=
  [ -- Lie theory / GUT
    "compact_simple_classification",
      -- HasDynkinType never mentions G; the A₁ root system in ℝ¹ inhabits the exact type.
      -- META/s919-scope/axiom-sweep/lie-gut/ClassificationRecheck.lean
    "inclSU5_Spin10",
      -- Bare SU5 →* Spin10, no injectivity; the trivial hom 1 inhabits it.
      -- META/s919-scope/axiom-sweep/lie-gut/Spin10Model.lean (inclSU5_trivial)
    "inclPS_Spin10",
      -- Bare PatiSalamGroup →* Spin10, no kernel condition; the trivial hom 1 inhabits it.
      -- META/s919-scope/axiom-sweep/lie-gut/Spin10Model.lean (inclPS_trivial)
    -- Metatheory
    "typeCheck_sound",
      -- The hypothesis is the constant .outOfFuel stub, never .accepted.
      -- META/s919-scope/axiom-sweep/targets-meta/MetatheoryModels.lean
    -- Constructive QFT
    "transferMatrix_spectral_square_root_exists",
      -- The square root is a bare function; every ℂ-homogeneous self-map has one.
      -- META/s919-scope/axiom-sweep/lattice-transfer/TransferSqrtProvable.lean
    "wightman_forward_tube_analyticity_axiom",
      -- F is never tied to the smeared Wightman function; a constant F proves it.
      -- META/s919-scope/axiom-sweep/qft-axioms/ForwardTubeDegenerate.lean
    "OSHamiltonian_axiom",
      -- The type is a bare endofunction, inhabited by id.
      -- META/s919-scope/axiom-sweep/qft-axioms/OSHamiltonianDegenerate.lean
    "mathlib_debt_limit_cluster_decomposition",
      -- hdec's constant sits outside ∀ f, so the family is constant from L = 1.
      -- META/s919-scope/axiom-sweep/qft-axioms/ThermoLimitCollapse.lean
    "mathlib_debt_limit_temperedness",
      -- Same collapse as the cluster-decomposition axiom.
      -- META/s919-scope/axiom-sweep/qft-axioms/ThermoLimitCollapse.lean
    -- Haag-Kastler bridge (registered 2026-11-12, hasMassGap review)
    "borchers_wightman_hk_net",
      -- Data axiom of an inhabited type; the one-point net inhabits it and ties nothing to qft.
      -- META/s919-scope/axiom-sweep/qft-axioms/HKTrivialNet.lean
    "borchers_wightman_hk_gap_transfer",
      -- Joint model with the one-point net (hk_pair_satisfiable); intended reading refuted for
      -- the free field (TubeDensity.free_scalar_not_hasMassGap).
      -- META/s919-scope/axiom-sweep/qft-axioms/HKTrivialNet.lean
  ]

/-- Number of axioms carrying the s919 degenerate-statement label. -/
def degenerateStatementCount : Nat := degenerateStatementItems.length

end PhysProof.Axioms

example : PhysProof.Axioms.degenerateStatementCount = 11 := rfl
