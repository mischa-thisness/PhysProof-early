/-
  # PhysProof: Mathlib Debt Tracker

  Documents Mathlib gaps that block PhysProof infrastructure.
  The FockSpace module uses sorry'd instances for these gaps directly.
  When Mathlib adds the missing infrastructure, replace those sorrys
  with real instances. Run `make axiom-debt` to check status.

  ## Current Mathlib Gaps (as of v4.30.0-rc1, April 2026)

  1. **SymmetricPower InnerProductSpace**: Mathlib has `SymmetricPower` as a type
     but no `InnerProductSpace` instance. Blocks all FockSpace n-particle sector sorrys.
     Reference: Reed & Simon Vol. II, Ch. X.7.

  2. **ExteriorPower InnerProductSpace**: Same issue for fermionic sectors.
     Reference: Reed & Simon Vol. II, Ch. X.7.
-/

import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Topology.Algebra.Module.Basic

noncomputable section

namespace PhysProof.Axioms

/-! ## Debt Tracking Utilities -/

/-- List of outstanding Mathlib debt items for tracking. -/
def mathlibDebtItems : List String :=
  [ "SymmetricPower_normedAddCommGroup_innerProductSpace",
    "ExteriorPower_normedAddCommGroup_innerProductSpace" ]

/-- Number of outstanding Mathlib debt items. -/
def mathlibDebtCount : ℕ := mathlibDebtItems.length

end PhysProof.Axioms
