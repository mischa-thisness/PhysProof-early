/- @dashboard
id: phys_constants
label: Physical Constants
phase: 1
difficulty: easy
blocks:
blockedBy: units
desc: Fundamental constants (hbar, c, G) as typed physical quantities with dimensional safety
relevance: Natural units (hbar=c=1) simplify QFT calculations. Typed constants prevent dimensional errors in the Yang-Mills Lagrangian and mass gap definition.
diffRationale: 0 sorrys. All constants defined and positivity theorems proved (hbar_pos, c_pos, G_pos). NaturalUnits and PlanckUnits typeclasses complete.
ref: CODATA fundamental constants
url: https://en.wikipedia.org/wiki/Physical_constant
links:
  - Physical constant (Wikipedia) | https://en.wikipedia.org/wiki/Physical_constant | wiki
  - Natural units (Wikipedia) | https://en.wikipedia.org/wiki/Natural_units | wiki
  - Planck units (Wikipedia) | https://en.wikipedia.org/wiki/Planck_units | wiki
  - CODATA recommended values (NIST) | https://physics.nist.gov/cuu/Constants/ | wiki
  - Reduced Planck constant (Wikipedia) | https://en.wikipedia.org/wiki/Planck_constant | wiki
  - Speed of light (Wikipedia) | https://en.wikipedia.org/wiki/Speed_of_light | wiki
  - Gravitational constant (Wikipedia) | https://en.wikipedia.org/wiki/Gravitational_constant | wiki
  - PhysLean: Digitalizing Physics in Lean 4 | https://physlean.com/ | lean
  - Dimensional analysis (Wikipedia) | https://en.wikipedia.org/wiki/Dimensional_analysis | wiki
---
# Physical Constants

Fundamental physical constants encoded as typed `Quantity` values.

## Main definitions

- `PhysConst.hbar` : reduced Planck constant hbar, dimension M L^2 T^{-1}
- `PhysConst.c` : speed of light c, dimension L T^{-1}
- `PhysConst.G` : gravitational constant G, dimension L^3 M^{-1} T^{-2}
- `PhysConst.e_charge` : elementary charge e, dimension I T
- `PhysConst.kB` : Boltzmann constant k_B, dimension M L^2 T^{-2} Theta^{-1}
- `NaturalUnits` : typeclass for hbar = c = 1
- `PlanckUnits` : typeclass extending NaturalUnits with G = 1

## Connection to Yang-Mills

The Yang-Mills coupling constant g has dimension depending on spacetime
dimension. In 4D with natural units, g is dimensionless and runs under
the renormalization group. The mass gap Delta has dimension of energy
(= mass in natural units). Typed constants ensure these dimensional
relationships are enforced at the type level.

## Natural units

The `NaturalUnits` typeclass captures settings where hbar = c = 1.
In natural units many formulas simplify; the class carries proofs that
the relevant constants equal 1.

## Implementation note

Constants are set to 1 (natural/Planck units). Only positivity is
load-bearing for downstream proofs; SI numerical values are recorded
in docstrings.

## References

* [CODATA Recommended Values of the Fundamental Physical Constants (NIST)](https://physics.nist.gov/cuu/Constants/)
* [Natural units (Wikipedia)](https://en.wikipedia.org/wiki/Natural_units)
* [Planck units (Wikipedia)](https://en.wikipedia.org/wiki/Planck_units)
-/

import Mathlib
import PhysProof.Foundations.Units

namespace PhysProof

namespace PhysConst

open Dimension

-- ============================================================
-- Reduced Planck constant
-- ============================================================

/-- The reduced Planck constant ℏ = h / (2π).

    Dimension: action = M L² T⁻¹.
    SI value: ℏ ≈ 1.054571817 × 10⁻³⁴ J·s. -/
noncomputable def hbar : Quantity action := 1

/-- ℏ is strictly positive. -/
theorem hbar_pos : (0 : ℝ) < hbar := by norm_num [hbar]

-- ============================================================
-- Speed of light
-- ============================================================

/-- The speed of light in vacuum c.

    Dimension: velocity = L T⁻¹.
    SI value: c = 299 792 458 m/s (exact by definition). -/
noncomputable def c : Quantity velocity := 1

/-- c is strictly positive. -/
theorem c_pos : (0 : ℝ) < c := by norm_num [c]

-- ============================================================
-- Gravitational constant
-- ============================================================

/-- The Newtonian gravitational constant G.

    Dimension: L³ M⁻¹ T⁻². -/
noncomputable def G_dim : Dimension := ⟨3, -1, -2, 0, 0, 0, 0⟩

/-- Newton's gravitational constant G ≈ 6.674 × 10⁻¹¹ m³ kg⁻¹ s⁻². -/
noncomputable def G : Quantity G_dim := 1

/-- G is strictly positive. -/
theorem G_pos : (0 : ℝ) < G := by norm_num [G]

-- ============================================================
-- Elementary charge
-- ============================================================

/-- Elementary charge e ≈ 1.602 × 10⁻¹⁹ C.

    Dimension: charge = I T. -/
noncomputable def e_charge : Quantity charge := 1

-- ============================================================
-- Boltzmann constant
-- ============================================================

/-- Boltzmann constant k_B.

    Dimension: energy / temperature = M L² T⁻² Θ⁻¹. -/
noncomputable def kB_dim : Dimension := ⟨2, 1, -2, 0, -1, 0, 0⟩

/-- Boltzmann constant k_B ≈ 1.381 × 10⁻²³ J/K. -/
noncomputable def kB : Quantity kB_dim := 1

end PhysConst

-- ============================================================
-- Natural units typeclass
-- ============================================================

/-- A setting of natural units where ℏ = c = 1 (dimensionlessly).

    In natural units the action and velocity dimensions coincide with
    the dimensionless dimension after the unit rescaling, so the
    constants are numerically equal to 1. -/
class NaturalUnits where
  /-- ℏ = 1 in natural units. -/
  hbar_eq_one : (PhysConst.hbar : ℝ) = 1
  /-- c = 1 in natural units. -/
  c_eq_one    : (PhysConst.c : ℝ) = 1

/-- In Planck units additionally G = 1. -/
class PlanckUnits extends NaturalUnits where
  /-- G = 1 in Planck units. -/
  G_eq_one : (PhysConst.G : ℝ) = 1

end PhysProof
