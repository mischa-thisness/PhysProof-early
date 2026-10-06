import Mathlib
set_option autoImplicit false

/-! Scratch copy of the RECOMMENDED ledger insertion for
`PhysProof/Axioms/MathLibDebt.lean` (insert after `frontierResearchCount`, HEAD line 1455,
before the `## Principled Mathlib Debt Axioms` section at HEAD line 1457). Compiled here
only to check syntax and line length; the orchestrator owns MathLibDebt.lean. -/

namespace PhysProof.Axioms

/-! ## Degenerate-statement register (session 919)

Axioms whose statement, as typed, is provable without them: a kernel-checked witness
proves the exact type with no project axiom beyond what the type itself mentions (probes
under `META/s919-scope/axiom-sweep/`, adversarially rechecked in the `*-verify/`
siblings). Each statement therefore fails to say what its name and docstring describe,
and each axiom's docstring opens with a `**DEGENERATE STATEMENT (s919).**` banner.

Owner decision (s919): KEEP these as axioms, relabelled, pending restatements filed as
build-queue items. Membership is a LABEL, not a level: `scripts/axiom-stratification.py`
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
  ]

/-- Number of axioms carrying the s919 degenerate-statement label. -/
def degenerateStatementCount : ℕ := degenerateStatementItems.length

end PhysProof.Axioms

example : PhysProof.Axioms.degenerateStatementCount = 9 := rfl
