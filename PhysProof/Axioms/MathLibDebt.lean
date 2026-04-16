/- @dashboard
id: mathlib_debt
label: Mathlib Debt Tracker
phase: 0
difficulty: easy
blocks: fock
blockedBy:
desc: Principled axiom declarations tracking Mathlib gaps (SymmetricPower, ExteriorPower IPS) blocking FockSpace infrastructure
relevance: Documents 2 outstanding Mathlib gaps. When Mathlib fills these, multiple FockSpace sorrys become immediately provable.
diffRationale: Pure tracking. No proofs needed. 0 sorrys.
ref: Reed & Simon Vol. II, Ch. X.7
url: https://en.wikipedia.org/wiki/Inner_product_space
links:
  - Inner product space (Wikipedia) | https://en.wikipedia.org/wiki/Inner_product_space | wiki
  - Symmetric power (Wikipedia) | https://en.wikipedia.org/wiki/Symmetric_power | wiki
  - Exterior algebra (Wikipedia) | https://en.wikipedia.org/wiki/Exterior_algebra | wiki
  - Reed & Simon Vol. II | https://www.sciencedirect.com/book/9780125850025/fourier-analysis-selfadjointness | book
---
# Mathlib Debt Tracker

Documents outstanding Mathlib infrastructure gaps blocking PhysProof.

## Current Gaps (v4.30.0-rc1)

1. **SymmetricPower InnerProductSpace** -- blocks boson Fock sectors
2. **ExteriorPower InnerProductSpace** -- blocks fermion Fock sectors

## Connection to Yang-Mills

The FockSpace module needs InnerProductSpace instances on symmetric and exterior
powers of a Hilbert space. These are standard mathematical facts that Mathlib
has not yet formalized. When they arrive, multiple FockSpace sorrys become
immediately provable.
-/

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
