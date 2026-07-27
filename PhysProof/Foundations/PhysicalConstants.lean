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
  - Mohr et al. 2024: CODATA Recommended Values of the Fundamental Physical Constants: 2022 | https://arxiv.org/abs/2409.03787 | paper
  - Mohr et al. 2025: CODATA recommended values of the fundamental physical constants: 2022 (RMP) | https://doi.org/10.1103/RevModPhys.97.025002 | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-17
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
(= mass in natural units). Typed constants carry these dimensions in their
types, and since session 739 that typing is load-bearing: `Quantity` is a
structure, so an expression mixing two dimensions does not elaborate.

What the type system enforces is narrow and worth stating exactly, because
the earlier wording here overstated it. It enforces that addition happens
only within one dimension, that multiplication is graded, and that the index
moves only by `Quantity.cast` along a proved `Dimension` equality. It does
NOT check the dimension of any `Measurement` record (those carry `dimension`
as plain data -- see `make dimension-lint`), and it does not know that the
Yang-Mills action is dimensionless; that remains a statement about the
physics, not a fact the elaborator can refuse.

## Natural units

The `NaturalUnits` typeclass captures settings where hbar = c = 1.
In natural units many formulas simplify; the class carries proofs that
the relevant constants equal 1.

## Implementation note

Constants are set to 1 (natural/Planck units). Only positivity is
load-bearing for downstream proofs; SI numerical values are recorded
in docstrings.
-/

/- NARRATIVE
This file encodes the fundamental physical constants -- reduced Planck constant hbar, speed of
light c, gravitational constant G, elementary charge e, and Boltzmann constant k_B -- as typed
Quantity values carrying their SI dimensions at the type level. Since session 739 that phrase is
literally true: Quantity is a structure, so mixing an energy with a length fails to elaborate.
Before session 739 it was not -- Quantity was an abbrev to R with a phantom index, every
dimension was the same type, and this narrative claimed a compile-time guarantee the elaborator
never provided. What IS enforced is exactly this: two quantities add only at a shared dimension,
multiplication is graded (Quantity.mul : Quantity d -> Quantity e -> Quantity (d + e)), and the
index changes only by Quantity.cast along a proved Dimension equality. The constants are set to 1
(natural/Planck units) since only their positivity properties (hbar_pos, c_pos, G_pos) are
load-bearing for downstream proofs; SI numerical values are recorded in docstrings for reference.
The NaturalUnits typeclass captures the standard QFT convention hbar = c = 1 where energy, mass,
and inverse length become interchangeable, and PlanckUnits extends this with G = 1, reaching the
regime where quantum gravity effects become order-one. These typeclasses propagate through the
library: the Yang-Mills action S[A] = (1/4g^2) integral Tr(F wedge *F) must be dimensionless,
the mass gap Delta carries dimension of energy (M L^2 T^{-2}), and the gauge coupling constant's
running under the renormalization group is constrained by its dimension. Those three are
physics facts recorded in prose here, NOT obligations the elaborator checks -- the type system
in Units.lean enforces same-dimension addition, graded multiplication, and cast-along-a-proof,
and nothing beyond that. The file is entirely sorry-free.
-/

/- PLAIN
Think of this file as setting the **ruler and clock** before any measuring begins: instead of meters and seconds, it picks a tidy "house" unit system where the two deepest speed-and-quantum dials are both turned to "1," so later calculations stay clean. The only thing it actually insists on is that these dials point in the positive direction, not their exact factory readings.
confidence: 82
breaks: the two dials suggest exact numeric readings, but the file deliberately discards the SI numbers and keeps only positivity plus the set-to-one convention.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <path d="M 13 38 A 11 11 0 0 1 35 38" stroke="var(--text2)"/>
  <circle cx="24" cy="38" r="2" stroke="var(--text2)"/>
  <line x1="24" y1="38" x2="24" y2="27" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="24" y1="21" x2="24" y2="24" stroke="var(--green)"/>
  <path d="M 45 38 A 11 11 0 0 1 67 38" stroke="var(--text2)"/>
  <circle cx="56" cy="38" r="2" stroke="var(--text2)"/>
  <line x1="56" y1="38" x2="56" y2="27" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="56" y1="21" x2="56" y2="24" stroke="var(--green)"/>
  <line x1="14" y1="64" x2="60" y2="64" stroke="var(--text2)"/>
  <circle cx="14" cy="64" r="2" stroke="var(--text2)"/>
  <polyline points="56 60 62 64 56 68" stroke="var(--green)" stroke-width="2.4"/>
</svg>
-/

import Mathlib
import PhysProof.Foundations.Units

/- REFERENCES
EXPERIMENT: CODATA 2018 Recommended Values of the Fundamental Physical Constants
  url: https://physics.nist.gov/cuu/Constants/
  doi: 10.6028/nist.sp.961r2015
  cited_by: 53
  "NIST database of fundamental constants: hbar = 1.054571817e-34 J*s, c = 299792458 m/s (exact), G = 6.67430e-11 m^3 kg^-1 s^-2. Constants are set to 1 (natural/Planck units) in this formalization; only positivity is load-bearing."

TEXTBOOK: Weinberg, The Quantum Theory of Fields, Vol. I (1995)
  url: https://doi.org/10.1017/CBO9781139644167
  doi: 10.1017/cbo9781139644198
  cited_by: 301
  "Section 1.1: Natural units where hbar = c = 1. All QFT formulas use natural units; the NaturalUnits typeclass captures this."

TEXTBOOK: Peskin & Schroeder, An Introduction to Quantum Field Theory (1995)
  url: https://doi.org/10.1201/9780429503559
  doi: 10.1201/9780429503559
  cited_by: 359
  "Inside front cover: unit conversions and fundamental constants. The Yang-Mills coupling constant g is dimensionless in 4D natural units."
-/

namespace PhysProof

namespace PhysConst

open Dimension

/-! ### Reduced Planck constant -/

/-- The reduced Planck constant ℏ = h / (2π).

    Dimension: action = M L² T⁻¹.
    SI value: ℏ ≈ 1.054571817 × 10⁻³⁴ J·s. -/
def hbar : Quantity action := Quantity.ofReal action 1

/-- ℏ is strictly positive. -/
theorem hbar_pos : (0 : ℝ) < hbar.val := by norm_num [hbar]

/-! ### Speed of light -/

/-- The speed of light in vacuum c.

    Dimension: velocity = L T⁻¹.
    SI value: c = 299 792 458 m/s (exact by definition). -/
def c : Quantity velocity := Quantity.ofReal velocity 1

/-- c is strictly positive. -/
theorem c_pos : (0 : ℝ) < c.val := by norm_num [c]

/-! ### Gravitational constant -/

/-- The Newtonian gravitational constant G.

    Dimension: L³ M⁻¹ T⁻². -/
def G_dim : Dimension := ⟨3, -1, -2, 0, 0, 0, 0⟩

/-- Newton's gravitational constant G ≈ 6.674 × 10⁻¹¹ m³ kg⁻¹ s⁻². -/
def G : Quantity G_dim := Quantity.ofReal G_dim 1

/-- G is strictly positive. -/
theorem G_pos : (0 : ℝ) < G.val := by norm_num [G]

/-! ### Elementary charge -/

/-- Elementary charge e ≈ 1.602 × 10⁻¹⁹ C.

    Dimension: charge = I T. -/
def e_charge : Quantity charge := Quantity.ofReal charge 1

/-! ### Boltzmann constant -/

/-- Boltzmann constant k_B.

    Dimension: energy / temperature = M L² T⁻² Θ⁻¹. -/
def kB_dim : Dimension := ⟨2, 1, -2, 0, -1, 0, 0⟩

/-- Boltzmann constant k_B ≈ 1.381 × 10⁻²³ J/K. -/
def kB : Quantity kB_dim := Quantity.ofReal kB_dim 1

end PhysConst

/-! ### Natural units typeclass -/

/-- A setting of natural units where ℏ = c = 1 (dimensionlessly).

    In natural units the action and velocity dimensions coincide with
    the dimensionless dimension after the unit rescaling, so the
    constants are numerically equal to 1. -/
class NaturalUnits where
  /-- ℏ = 1 in natural units. -/
  hbar_eq_one : PhysConst.hbar.val = 1
  /-- c = 1 in natural units. -/
  c_eq_one    : PhysConst.c.val = 1

/-- In Planck units additionally G = 1. -/
class PlanckUnits extends NaturalUnits where
  /-- G = 1 in Planck units. -/
  G_eq_one : PhysConst.G.val = 1

end PhysProof
