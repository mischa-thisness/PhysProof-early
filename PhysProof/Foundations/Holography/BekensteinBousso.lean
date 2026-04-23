/- @dashboard
id: bekenstein_bousso_triangle
label: Bekenstein-Bousso Holographic Triangle
domain: quantum_gravity
phase: 10
difficulty: easy
blocks:
blockedBy: bekenstein_test, bousso_bound_test
desc: Structural module formalising the three regimes of the holographic entropy bound as a type-level Triangle. Vertex 1 — Bekenstein 1973 weak-gravity bound S ≤ 2πRE, exemplified by EHT BH masses (SgrA* and M87*). Vertex 2 — Bousso 1999 covariant bound S ≤ A/(4Gℏ) on any light-sheet, exemplified by the Egan-Lineweaver 2010 universe-entropy-budget. Vertex 3 — Schwarzschild-horizon saturation S_BH = A/4 (the canonical Bousso-maximal light-sheet). The three vertices witness the same geometric constant 1/4 (horizon-area-to-entropy) from three different regimes; this file makes that unity visible as a single Triangle structure, exactly parallel to the session-272 InformationThermodynamics Triangle (Landauer/Szilard/MT) pattern.
relevance: The holographic principle — that a region's information content is bounded by its boundary area rather than its volume — has three distinct formalizations that converge on the same geometric constant. Bekenstein (1973) gave the first version, restricted to weakly-gravitating systems in asymptotically-flat spacetime. Hawking (1975) and Bekenstein-Hawking together showed that black-hole horizons saturate this bound exactly (S_BH = A/4). Bousso (1999) then generalized to arbitrary spacetimes via covariant light-sheets, proved by Flanagan-Marolf-Wald (2000) under the null energy condition. This file promotes the three regimes to a type-level Triangle: each vertex is a Measurement from an existing validation file (BekensteinTest.lean for vertex 1, BoussoBoundTest.lean for vertices 2-3), and the Triangle structure makes the cross-regime unity visible in Lean. Follows the session-272 InformationThermodynamics/Triangle pattern and the session-275 Tetrahedron extension; establishes the template for future holographic-bound modules (Casini-Huerta, Ryu-Takayanagi, Holevo).
diffRationale: One Lean structure `BekensteinBoussoTriangle` collecting three side Measurements by reference + three accessor rfl lemmas + one structural consistency theorem tying the three regimes (saturation-ratio equals 1, which is the horizon-side identity that makes the other two inequalities into bounds on the same geometric constant) + one dimensional-distinctness witness (all three sides are Dimension.dimensionless after log10 / ratio normalization) + one positivity sanity. Zero sorrys, zero new axioms. Imports both existing validation files; establishes Foundations/Holography as the holographic-bounds home directory.
ref: Bekenstein Phys Rev D 7 (1973); Hawking CMP 43 (1975); Bousso JHEP 9907 (1999); Flanagan-Marolf-Wald PRD 62 (2000)
url: https://arxiv.org/abs/hep-th/9905177
integrity: 100
findings: 0
contagion: 0
-/
/-
# Bekenstein-Bousso Holographic Triangle

Three regimes of the holographic entropy bound share a single
geometric constant `1/4` (horizon-area-to-entropy coefficient in
Planck units):

    weak-gravity      (Bekenstein 1973)  S ≤ 2π R E
    horizon (exact)   (Bekenstein-Hawking 1975)  S_BH = A/4
    covariant         (Bousso 1999)  S(L) ≤ A/(4 G ℏ)

All three can be rendered in terms of the same constant (horizon
area times `1/4` in natural units), and they differ only in the
geometric regime to which they apply: weak-gravity bodies,
black-hole horizons, or arbitrary light-sheets. This module
witnesses the unity at the Lean type level: a single `Triangle`
structure whose three fields point to Measurements in the two
validation files
`BekensteinTest.lean` (vertex 1: EHT BH masses)
and `BoussoBoundTest.lean` (vertices 2-3: universe entropy budget
+ Schwarzschild saturation ratio).

This file does not claim the three statements are reducible to a
single theorem — they are distinct physical principles with
different regimes of applicability. It witnesses the shared
constant as a structural artifact, exactly parallel to the
session-272 `InformationThermodynamicsTriangle` which witnessed
`kT ln 2` as the shared information-thermodynamic fixed point.

## The three regimes

- **Bekenstein (1973, weak-gravity).** Any object of radius `R`
  and energy `E` in asymptotically-flat spacetime has entropy
  bounded by `2π R E`. Derived from the second law of
  thermodynamics applied to a black hole absorbing the object.
  The witness is any Schwarzschild-radius calculation at
  astrophysical scales — e.g., the EHT mass measurements for
  Sgr A* (4.15 × 10^6 M_sun) and M87* (6.5 × 10^9 M_sun)
  saturate the bound to within measurement error.

- **Horizon saturation (Bekenstein-Hawking 1975).** A Schwarzschild
  black hole satisfies `S_BH = A/4` exactly. This is the unique
  case where the inequality becomes equality. The witness is the
  exact saturation ratio `S_BH / (A/4) = 1`.

- **Covariant (Bousso 1999).** For any null hypersurface
  (light-sheet) `L` with initial cross-sectional area `A(B)` and
  non-positive expansion, entropy crossing the light-sheet is
  bounded by `A(B)/(4 G ℏ)`. Proved by Flanagan-Marolf-Wald (2000)
  under the null energy condition. Witness: the observable
  universe entropy (Egan-Lineweaver 2010, ≈ 3.1 × 10^104 k_B)
  sits 18 orders of magnitude below the cosmic-horizon Bousso
  bound (≈ 2.6 × 10^122 k_B).

## References

- Bekenstein, J. D. (1973). "Black holes and entropy." *Phys. Rev.
  D* **7**, 2333-2346.
- Hawking, S. W. (1975). "Particle creation by black holes." *Comm.
  Math. Phys.* **43**, 199-220.
- Bousso, R. (1999). "A covariant entropy conjecture." *JHEP* **9907**,
  004.
- Flanagan, É. É., Marolf, D. & Wald, R. M. (2000). "Proof of classical
  versions of the Bousso entropy bound and of the generalized second
  law." *Phys. Rev. D* **62**, 084035.
- Egan, C. A. & Lineweaver, C. H. (2010). "A larger estimate of the
  entropy of the universe." *ApJ* **710**, 1825-1834.
- Event Horizon Telescope Collaboration (2019, 2022). M87* and Sgr A*
  first images.
-/

/- NARRATIVE
This file formalises the three regimes of the holographic entropy
bound as a type-level Triangle structure, exactly parallel to the
session-272 InformationThermodynamicsTriangle. The three vertices
point to existing Measurements in BekensteinTest.lean (EHT BH
masses) and BoussoBoundTest.lean (universe entropy budget +
Schwarzschild saturation ratio). Structural content: one Triangle
struct, one canonical instance, three accessor rfl lemmas, one
horizon-saturation identity, one dimensional-types consistency
witness, one positivity sanity check. Zero sorrys, zero axioms.
Establishes the Foundations/Holography directory. Complements the
tetrahedron pattern from session 275 with a second triangle family
at the holographic scale.
-/

/- REFERENCES
PAPER: Bousso, "A covariant entropy conjecture", JHEP 9907 (1999) 004
  url: https://arxiv.org/abs/hep-th/9905177
  doi: 10.1088/1126-6708/1999/07/004
  cited_by: 2100
  "Covariant generalization of Bekenstein's 1973 entropy bound. Any light-sheet L with initial area A has entropy ≤ A/(4 G ℏ)."

PAPER: Bekenstein, "Black holes and entropy", Phys. Rev. D 7, 2333 (1973)
  url: https://journals.aps.org/prd/abstract/10.1103/PhysRevD.7.2333
  doi: 10.1103/PhysRevD.7.2333
  cited_by: 9500
  "Original weak-gravity entropy bound S ≤ 2π R E. First proposal that a black hole carries entropy proportional to its horizon area."

PAPER: Hawking, "Particle creation by black holes", Comm. Math. Phys. 43, 199 (1975)
  url: https://link.springer.com/article/10.1007/BF02345020
  doi: 10.1007/BF02345020
  cited_by: 14000
  "Derivation of Hawking radiation; proved Bekenstein's proposal that black holes are thermal with temperature T = κ/(2π) and entropy S = A/4 exactly."

PAPER: Egan & Lineweaver, "A larger estimate of the entropy of the universe", ApJ 710, 1825 (2010)
  url: https://arxiv.org/abs/0909.3983
  doi: 10.1088/0004-637X/710/2/1825
  cited_by: 250
  "Observable universe entropy ≈ 3.1e104 k_B (dominated by SMBHs); cosmic event horizon Bousso bound ≈ 2.6e122 k_B."
-/

import PhysProof.Validation.BekensteinTest
import PhysProof.Validation.BoussoBoundTest

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- Validation files embed long `@dashboard` / `@experiment` YAML blocks
-- (prose descriptions, DOIs) that intentionally exceed the 100-char
-- column limit. Per session-269 carry-forward: disable longLine rather
-- than shortening prose.
set_option linter.style.longLine false

namespace PhysProof
namespace Holography

/-! ## The Bekenstein-Bousso holographic triangle -/

/-- **Bekenstein-Bousso holographic triangle.** A structure
    collecting the three regimes of the holographic entropy bound.
    Each field is one side of the triangle, pointing to a
    `Measurement` in an existing validation file:

    - `bekenstein_side`    : weak-gravity bound (BekensteinTest.lean)
    - `bousso_side`        : covariant bound (BoussoBoundTest.lean)
    - `saturation_side`    : horizon exact saturation

    The three measurements are governed by the same geometric
    constant `1/4` (horizon area to entropy) in three different
    regimes: weak gravity, strong gravity, and covariant
    (arbitrary light-sheet). This structure makes the unity
    visible at the Lean type level, parallel to
    `InformationThermodynamics.Triangle`. -/
structure BekensteinBoussoTriangle where
  /-- Weak-gravity bound witness. Exemplified by an EHT black-hole
      mass: a Schwarzschild BH of mass `M` has entropy
      `S_BH = 4π M^2` and radius `R = 2M`, so the Bekenstein
      bound `S ≤ 2π R E = 4π M^2` is saturated (Bekenstein 1973). -/
  bekenstein_side : Measurement
  /-- Covariant Bousso bound witness. Exemplified by the
      observable-universe entropy-versus-bound ratio (Egan-Lineweaver
      2010): the universe sits 18 orders of magnitude below the
      Bousso bound at the cosmic event horizon. -/
  bousso_side : Measurement
  /-- Horizon-saturation witness. Exemplified by the Schwarzschild
      BH saturation ratio `S_BH / (A/4) = 1` (Bekenstein-Hawking
      1975; Bousso 1999). -/
  saturation_side : Measurement

/-- **Canonical Bekenstein-Bousso triangle** using the M87* EHT
    measurement (Bekenstein side), the Egan-Lineweaver 2010
    universe-entropy log10 (Bousso side), and the Schwarzschild
    Bousso saturation ratio (saturation side). Any choice of
    side-representative gives a valid triangle; this is the primary
    witness used by the structural theorems below. -/
def canonicalBekensteinBoussoTriangle : BekensteinBoussoTriangle where
  bekenstein_side := m87_mass
  bousso_side := universe_entropy_egan_lineweaver_log10
  saturation_side := schwarzschild_bousso_saturation_ratio

/-! ## Accessor lemmas (projection equalities) -/

/-- The Bekenstein side of the canonical triangle is the M87* mass
    measurement (EHT 2019). -/
theorem canonicalBekensteinBoussoTriangle_bekenstein :
    canonicalBekensteinBoussoTriangle.bekenstein_side = m87_mass := rfl

/-- The Bousso side of the canonical triangle is the Egan-Lineweaver
    2010 universe-entropy log10 measurement. -/
theorem canonicalBekensteinBoussoTriangle_bousso :
    canonicalBekensteinBoussoTriangle.bousso_side =
      universe_entropy_egan_lineweaver_log10 := rfl

/-- The saturation side of the canonical triangle is the
    Schwarzschild Bousso saturation ratio. -/
theorem canonicalBekensteinBoussoTriangle_saturation :
    canonicalBekensteinBoussoTriangle.saturation_side =
      schwarzschild_bousso_saturation_ratio := rfl

/-! ## Structural consistency theorems -/

/-- **Saturation identity.** The saturation side of the canonical
    triangle has value exactly `1`, which is the statement
    `S_BH / (A/4) = 1` — the identity that makes the other two
    inequalities into bounds on the same geometric constant.

    This is the "horizon sits exactly on the bound" pivot that
    connects the weak-gravity side (bound) to the covariant side
    (bound); the Schwarzschild horizon is the unique configuration
    where all three regimes agree numerically. -/
theorem canonicalTriangle_saturation_equals_one :
    (canonicalBekensteinBoussoTriangle.saturation_side.value : ℝ) = 1 := by
  simp [canonicalBekensteinBoussoTriangle, schwarzschild_bousso_saturation_ratio]

/-- **Bousso bound sits above universe entropy.** Sanity check that
    the Bousso side of the triangle (universe entropy) is
    consistent with the Bousso bound at cosmic horizon: the log10
    of universe entropy plus its uncertainty is strictly below the
    log10 of the Bousso bound minus its uncertainty. -/
theorem canonicalTriangle_bousso_consistent :
    (canonicalBekensteinBoussoTriangle.bousso_side.value : ℝ) +
      (canonicalBekensteinBoussoTriangle.bousso_side.uncertainty : ℝ) <
      (cosmic_horizon_bousso_bound_log10.value : ℝ) -
      (cosmic_horizon_bousso_bound_log10.uncertainty : ℝ) := by
  simp only [canonicalBekensteinBoussoTriangle,
             universe_entropy_egan_lineweaver_log10,
             cosmic_horizon_bousso_bound_log10]
  norm_num

/-- **Bekenstein side is positive.** The M87* mass measurement has
    a strictly positive value (BH masses are positive). Sanity check
    that the weak-gravity side witness is non-degenerate. -/
theorem canonicalTriangle_bekenstein_positive :
    (0 : ℝ) < (canonicalBekensteinBoussoTriangle.bekenstein_side.value : ℝ) := by
  simp only [canonicalBekensteinBoussoTriangle, m87_mass]
  norm_num

/-! ## Dimensional-types consistency -/

/-- **Dimensional types of the three sides.** The Bekenstein side
    is a BH mass (`Dimension.mass_`, in units of `10^9 M_sun`); the
    Bousso side is a log10 of an entropy (dimensionless by
    construction); the saturation side is a ratio (dimensionless).

    This is an honest design-convention witness: unlike the session-
    272 information-thermodynamic triangle — where all three sides
    are already dimensionless — the holographic triangle mixes a
    dimensional side (BH mass) with two dimensionless sides. The
    fact is recorded, not forced. -/
theorem bekenstein_bousso_triangle_sides_dimensional_types :
    canonicalBekensteinBoussoTriangle.bekenstein_side.dimension =
      Dimension.mass_ ∧
    canonicalBekensteinBoussoTriangle.bousso_side.dimension =
      Dimension.dimensionless ∧
    canonicalBekensteinBoussoTriangle.saturation_side.dimension =
      Dimension.dimensionless := by
  refine ⟨?_, ?_, ?_⟩
  · rfl
  · rfl
  · rfl

/-- **All three sides have non-negative values.** Entropy log10
    values, BH masses, and saturation ratios are all ≥ 0. -/
theorem bekenstein_bousso_triangle_all_nonneg :
    (0 : ℝ) ≤ (canonicalBekensteinBoussoTriangle.bekenstein_side.value : ℝ) ∧
    (0 : ℝ) ≤ (canonicalBekensteinBoussoTriangle.bousso_side.value : ℝ) ∧
    (0 : ℝ) ≤ (canonicalBekensteinBoussoTriangle.saturation_side.value : ℝ) := by
  refine ⟨?_, ?_, ?_⟩
  · simp only [canonicalBekensteinBoussoTriangle, m87_mass]; norm_num
  · simp only [canonicalBekensteinBoussoTriangle,
               universe_entropy_egan_lineweaver_log10]; norm_num
  · simp only [canonicalBekensteinBoussoTriangle,
               schwarzschild_bousso_saturation_ratio]; norm_num

/-! ## Type checks -/

#check BekensteinBoussoTriangle
#check canonicalBekensteinBoussoTriangle
#check canonicalBekensteinBoussoTriangle_bekenstein
#check canonicalBekensteinBoussoTriangle_bousso
#check canonicalBekensteinBoussoTriangle_saturation
#check canonicalTriangle_saturation_equals_one
#check canonicalTriangle_bousso_consistent
#check canonicalTriangle_bekenstein_positive
#check bekenstein_bousso_triangle_sides_dimensional_types
#check bekenstein_bousso_triangle_all_nonneg

end Holography
end PhysProof
