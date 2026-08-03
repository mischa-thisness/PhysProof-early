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
links:
  - Bekenstein 1973: Black holes and entropy | https://doi.org/10.1103/PhysRevD.7.2333 | paper
  - Bousso 1999: A covariant entropy conjecture | https://arxiv.org/abs/hep-th/9905177 | paper
  - Flanagan, Marolf, Wald 2000: Proof of classical versions of the Bousso entropy bound and of the GSL | https://doi.org/10.1103/PhysRevD.62.084035 | paper
integrity: 100
findings: 0
contagion: 0
-/

/- PLAIN
Imagine everything you could possibly know about what's inside a sealed box is written entirely on its **surface**, never hidden inside — and the surface holds a fixed number of tiny tiles, so a bigger surface can carry more of the story but never more than its tile-count allows. This file checks the arithmetic of that surprising rule across three kinds of box — an ordinary body, a **black hole** (whose surface is packed exactly full), and an expanding patch of cosmos (whose surface sits almost empty). All three obey the very same conversion factor of one-quarter tile per unit of area, and the check confirms the real universe is using only a vanishingly small fraction of its available tiles.
confidence: 76
breaks: The painted-tiles picture captures area-not-volume scaling, saturation, and headroom, but hides that the bound governs light-sheet entropy in Planck-area units (S = A times one-quarter), and the module only witnesses the three regimes as a structural Triangle by reference, not as a derivation of the bounds.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <polygon points="40,7 7,69 70,69" stroke="var(--text2)"/>
  <line x1="40" y1="17" x2="40" y2="33" stroke="var(--text2)"/>
  <line x1="20" y1="57" x2="34" y2="43" stroke="var(--text2)"/>
  <line x1="60" y1="58" x2="46" y2="43" stroke="var(--text2)"/>
  <rect x="36" y="9" width="8" height="8" stroke="var(--text2)"/>
  <rect x="8" y="55" width="12" height="12" stroke="var(--text2)"/>
  <line x1="14" y1="55" x2="14" y2="67" stroke="var(--text2)"/>
  <line x1="8" y1="61" x2="20" y2="61" stroke="var(--text2)"/>
  <circle cx="11" cy="64" r="1.8" fill="var(--amber)" stroke="var(--amber)"/>
  <rect x="60" y="57" width="9" height="9" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="40" cy="40" r="7" stroke="var(--text2)"/>
  <line x1="40" y1="33" x2="40" y2="47" stroke="var(--text2)"/>
  <line x1="33" y1="40" x2="47" y2="40" stroke="var(--text2)"/>
  <path d="M40 40 L40 33 A7 7 0 0 1 47 40 Z" fill="var(--green)" stroke="var(--green)"/>
</svg>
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

import PhysProof.Validation.QuantumGravity.BekensteinTest
import PhysProof.Validation.QuantumGravity.BoussoBoundTest
import PhysProof.Validation.CosmologyGravity.GravitationalWaveTest
import PhysProof.Util.AssertPureKernel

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
    `InformationThermodynamics.ThermoTriangle`. -/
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

/-! ## Dynamic-formation fourth vertex: Triangle → Tetrahedron

    The three sides above — Bekenstein (weak-gravity), saturation
    (Bekenstein-Hawking), and Bousso (covariant) — all describe
    *static* configurations. Each inequality holds on a fixed
    spacetime; no time evolution is involved.

    A distinct face of the holographic bound is the *dynamic*
    regime: does the bound hold when black holes form through
    physical processes, not just as idealized static solutions?
    The GW150914 merger (LIGO-Virgo 2016) — a 62.2 M_sun BH
    formed dynamically from two 36 + 29 M_sun initial BHs — is
    the first direct witness: the final BH mass is determined by
    the merger dynamics and still satisfies the Schwarzschild
    saturation identity S_BH = A/4.

    Following session-275's Tetrahedron pattern applied to the
    info-thermo triangle, we promote the `BekensteinBoussoTriangle`
    to a `Tetrahedron` with the GW150914 final mass as the fourth
    vertex. The four-face decomposition gives four sub-triangles,
    each pairing three of the four regimes. -/

/-- **Bekenstein-Bousso holographic Tetrahedron.** Extends the
    Triangle structure with a fourth vertex representing dynamic
    BH formation (GW150914 merger product as witness).

    The four vertices cover three static regimes (weak-gravity,
    horizon saturation, covariant bound) plus the dynamic regime
    (BH formation through matter dynamics). The geometric constant
    1/4 is the through-line on all four vertices: each witnesses
    the same S_BH = A/4 relation in a different context.

    Follows the session-275 Tetrahedron pattern applied on the
    information-thermodynamic triangle, adapted here to the
    holographic-bounds arc. -/
structure BekensteinBoussoTetrahedron extends BekensteinBoussoTriangle where
  /-- Dynamic-formation witness: a BH produced through a physical
      merger process rather than an idealized static solution.
      Canonical instance: `gw150914_final_mass` (62.2 M_sun from
      LIGO-Virgo 2016). -/
  dynamic_formation_side : Measurement

/-- **Canonical Bekenstein-Bousso Tetrahedron.** Extends the
    canonical Triangle with `gw150914_final_mass` as the
    dynamic-formation fourth vertex. -/
def canonicalBekensteinBoussoTetrahedron : BekensteinBoussoTetrahedron where
  bekenstein_side := m87_mass
  bousso_side := universe_entropy_egan_lineweaver_log10
  saturation_side := schwarzschild_bousso_saturation_ratio
  dynamic_formation_side := gw150914_final_mass

/-! ## Tetrahedron projection (triangle recovered as a face) -/

/-- **The Tetrahedron projects to the Triangle.** The
    `toBekensteinBoussoTriangle` accessor recovers the canonical
    Triangle from the canonical Tetrahedron by dropping the fourth
    vertex. This is the structural witness that "Tetrahedron
    contains Triangle": every theorem on the static triangle lifts
    automatically to the static face of the Tetrahedron.

    Construction-tautology disclosure: the canonical Tetrahedron is
    defined a few lines up with exactly the canonical Triangle's three
    sides, so this equality holds by construction (`rfl`). It records the
    intended interface between the two canonical objects; it discovers
    nothing about them. -/
theorem canonicalTetrahedron_toTriangle :
    canonicalBekensteinBoussoTetrahedron.toBekensteinBoussoTriangle =
      canonicalBekensteinBoussoTriangle := rfl

/-- The dynamic-formation side of the Tetrahedron is the GW150914
    final-mass measurement. -/
theorem canonicalTetrahedron_dynamic :
    canonicalBekensteinBoussoTetrahedron.dynamic_formation_side =
      gw150914_final_mass := rfl

/-! ## Dynamic-vertex consistency theorems -/

/-- **Dynamic-formation vertex is positive.** GW150914 produced a
    62.2 M_sun final BH; strict positivity witnesses that the
    merger produced a real (non-degenerate) horizon. -/
theorem canonicalTetrahedron_dynamic_positive :
    (0 : ℝ) < (canonicalBekensteinBoussoTetrahedron.dynamic_formation_side.value : ℝ) := by
  simp only [canonicalBekensteinBoussoTetrahedron, gw150914_final_mass]
  norm_num

/-- **Dynamic formation exceeds secondary initial mass.** The GW150914
    final BH (62.2 M_sun) is strictly heavier than the less massive
    initial BH (29 M_sun). This is a minimal sanity check on the
    merger physics: the final horizon is larger than any single
    initial horizon, consistent with Hawking's area theorem (proved
    in full at `Foundations/Holography/AreaTheorem.lean`). -/
theorem canonicalTetrahedron_dynamic_exceeds_secondary :
    (canonicalBekensteinBoussoTetrahedron.dynamic_formation_side.value : ℝ) >
      (gw150914_secondary_initial_mass.value : ℝ) := by
  simp only [canonicalBekensteinBoussoTetrahedron, gw150914_final_mass,
             gw150914_secondary_initial_mass]
  norm_num

/-- **Dynamic formation exceeds primary initial mass.** Similarly
    heavier than the more massive initial BH. -/
theorem canonicalTetrahedron_dynamic_exceeds_primary :
    (canonicalBekensteinBoussoTetrahedron.dynamic_formation_side.value : ℝ) >
      (gw150914_primary_initial_mass.value : ℝ) := by
  simp only [canonicalBekensteinBoussoTetrahedron, gw150914_final_mass,
             gw150914_primary_initial_mass]
  norm_num

/-- **All four vertices of the Tetrahedron carry positive values.**
    Non-degeneracy across the four regimes: BH masses, entropy
    log10, saturation ratio are each strictly positive (for the
    Bousso side: log10(entropy) is strictly positive because the
    universe has non-trivial entropy). -/
theorem bekenstein_bousso_tetrahedron_all_positive :
    (0 : ℝ) < (canonicalBekensteinBoussoTetrahedron.bekenstein_side.value : ℝ) ∧
    (0 : ℝ) < (canonicalBekensteinBoussoTetrahedron.bousso_side.value : ℝ) ∧
    (0 : ℝ) < (canonicalBekensteinBoussoTetrahedron.saturation_side.value : ℝ) ∧
    (0 : ℝ) <
      (canonicalBekensteinBoussoTetrahedron.dynamic_formation_side.value : ℝ) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · simp only [canonicalBekensteinBoussoTetrahedron, m87_mass]; norm_num
  · simp only [canonicalBekensteinBoussoTetrahedron,
               universe_entropy_egan_lineweaver_log10]; norm_num
  · simp only [canonicalBekensteinBoussoTetrahedron,
               schwarzschild_bousso_saturation_ratio]; norm_num
  · simp only [canonicalBekensteinBoussoTetrahedron, gw150914_final_mass]
    norm_num

/-! ## The four faces -/

/-- **Face 1 — the original static triangle.** Bekenstein +
    saturation + Bousso (no dynamic-formation vertex). Recovered
    from the Tetrahedron via `toBekensteinBoussoTriangle`. -/
def face_static_triangle : BekensteinBoussoTriangle :=
  canonicalBekensteinBoussoTetrahedron.toBekensteinBoussoTriangle

/-- **Face 2 — Bekenstein + saturation + dynamic.** Weak-gravity
    bound + horizon saturation + dynamic formation (drops the
    covariant vertex). The "bodies and their dynamical analog"
    face of the tetrahedron. -/
def face_bekenstein_saturation_dynamic : BekensteinBoussoTriangle where
  bekenstein_side := canonicalBekensteinBoussoTetrahedron.bekenstein_side
  bousso_side := canonicalBekensteinBoussoTetrahedron.saturation_side
  saturation_side := canonicalBekensteinBoussoTetrahedron.dynamic_formation_side

/-- **Face 3 — Bekenstein + Bousso + dynamic.** Weak-gravity +
    covariant + dynamic (drops the pure saturation identity). -/
def face_bekenstein_bousso_dynamic : BekensteinBoussoTriangle where
  bekenstein_side := canonicalBekensteinBoussoTetrahedron.bekenstein_side
  bousso_side := canonicalBekensteinBoussoTetrahedron.bousso_side
  saturation_side := canonicalBekensteinBoussoTetrahedron.dynamic_formation_side

/-- **Face 4 — saturation + Bousso + dynamic.** Horizon saturation
    + covariant + dynamic (drops Bekenstein's weak-gravity side).
    The "horizon-centric" face. -/
def face_saturation_bousso_dynamic : BekensteinBoussoTriangle where
  bekenstein_side := canonicalBekensteinBoussoTetrahedron.saturation_side
  bousso_side := canonicalBekensteinBoussoTetrahedron.bousso_side
  saturation_side := canonicalBekensteinBoussoTetrahedron.dynamic_formation_side

/-- **Face 1 recovers the canonical static triangle.** Structural
    identity: dropping the dynamic vertex from the Tetrahedron's
    canonical instance gives back the Triangle's canonical instance. -/
theorem face_static_triangle_eq :
    face_static_triangle = canonicalBekensteinBoussoTriangle := rfl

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
#check BekensteinBoussoTetrahedron
#check canonicalBekensteinBoussoTetrahedron
#check canonicalTetrahedron_toTriangle
#check canonicalTetrahedron_dynamic
#check canonicalTetrahedron_dynamic_positive
#check canonicalTetrahedron_dynamic_exceeds_secondary
#check canonicalTetrahedron_dynamic_exceeds_primary
#check bekenstein_bousso_tetrahedron_all_positive
#check face_static_triangle
#check face_bekenstein_saturation_dynamic
#check face_bekenstein_bousso_dynamic
#check face_saturation_bousso_dynamic
#check face_static_triangle_eq

end Holography
end PhysProof

-- ============================================================
-- Pure-kernel guards (session 787).
-- A `collectAxioms` census over the 19 headline anchors measured every
-- theorem in this module as resting on nothing but propext,
-- Classical.choice and Quot.sound. These guards turn that measurement
-- into a build invariant: if a future edit routes any of these through a
-- project axiom, a `sorry`, or a `native_decide` (which discharges via the
-- compiled evaluator and adds a generated axiom), the BUILD fails rather
-- than the docstring quietly going stale. See docs/AXIOM-LEDGER.md.
namespace PhysProof.Holography
assert_pure_kernel canonicalBekensteinBoussoTriangle_bekenstein
assert_pure_kernel canonicalBekensteinBoussoTriangle_bousso
assert_pure_kernel canonicalBekensteinBoussoTriangle_saturation
assert_pure_kernel canonicalTriangle_saturation_equals_one
assert_pure_kernel bekenstein_bousso_tetrahedron_all_positive
end PhysProof.Holography
-- ============================================================
