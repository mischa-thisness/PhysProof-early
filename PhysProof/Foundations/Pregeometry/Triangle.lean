/- @dashboard
id: pregeometry_discrete_minimum_triangle
label: Pregeometry Triangle — Discrete-Minimum Discretizations
domain: quantum_gravity
phase: 10
difficulty: easy
blocks:
blockedBy: benincasa_dowker_test, spin_network_test, loop_quantum_cosmology_bounce_test
desc: Third Triangle family in PhysProof's structural-foundations catalogue. Three approaches to discretized spacetime — causal sets (Benincasa-Dowker 2010), spin networks (Rovelli-Smolin 1995 / Meissner 2004), and loop quantum cosmology (Ashtekar-Lewandowski 2004 / Bojowald 2001) — each characterized by a minimum quantum. The causal-set side uses the BD 2-chain action (= 6); the spin-network side uses the minimum non-zero spin label (= 1, i.e. spin ½); the LQC-bounce side uses the area gap in Planck units (≈ 5.17). Parallels session-272's InformationThermodynamics/Triangle and session-276's Holography/BekensteinBousso. Pattern: three existing Validation/ Measurements + structure + canonical instance + accessor rfls + positivity + dimensional types + structural unity commentary.
relevance: A consistent pattern has emerged across three distinct physics families — information-thermodynamic (Landauer / Szilard / Mandelstam-Tamm, session 272), holographic (Bekenstein / Bekenstein-Hawking / Bousso, session 276), and now pregeometric (causal-set / spin-network / LQC-bounce). Each family has three canonical vertices that witness the same physical principle from different angles. For info-thermo: the kT ln 2 fixed point. For holography: the geometric constant 1/4. For pregeometry: the existence of a minimum discrete quantum of spacetime. This third Triangle establishes the pattern as a genuine template rather than a coincidence of the first two families. Future Foundations-of-physics work can ask: is there a Triangle here? If three existing Measurements witness the same structural unity, the Triangle is the type-level way to make it visible.
diffRationale: Three existing-Measurement accessors via a new Triangle structure, a canonical instance, three accessor rfls, one dimensional-types witness, one all-positive sanity theorem, one discreteness-unity commentary theorem tying the three minima together (all three are ≥ 1 in their natural units — discrete minima are always at least 1 quantum). All proofs close by rfl or simp + norm_num. Zero sorrys, zero axioms. Imports the three existing Validation/ files. Domain override in @dashboard specifies quantum_gravity.
ref: Benincasa & Dowker PRL 104 (2010); Rovelli & Smolin PRD 52 (1995); Ashtekar & Lewandowski CQG 21 (2004)
url: https://doi.org/10.1103/PhysRevLett.104.181301
links:
  - Benincasa & Dowker 2010: The scalar curvature of a causal set | https://doi.org/10.1103/PhysRevLett.104.181301 | paper
  - Rovelli & Smolin 1995: Discreteness of area and volume in quantum gravity | https://arxiv.org/abs/gr-qc/9411005 | paper
  - Ashtekar & Lewandowski 2004: Background independent quantum gravity — a status report | https://arxiv.org/abs/gr-qc/0404018 | paper
integrity: 100
findings: 0
contagion: 0
-/

/- PLAIN
Picture a triangle whose three corners each name the smallest indivisible building block of a different recipe for chopping space and time into pieces — causal sets, spin networks, and loop quantum cosmology, like three brands of construction toy that each have a tiniest brick you cannot cut in half. This file proves all three corners sit on or above a one-unit floor line — each minimum block is at least one unit in its own scale — then adds a fourth corner, a tuning parameter that dips below the floor, to show it is a different kind of thing than a smallest **minimum quantum**, turning the triangle into a tetrahedron.
confidence: 76
breaks: The three corners look interchangeable, hiding that causal sets, spin networks, and LQC are deeply different theories, and the shared 'at least one unit' floor is partly a choice of units rather than one derived law.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="8" y1="46" x2="72" y2="46" stroke="var(--text2)" stroke-dasharray="3 2"/>
  <line x1="40" y1="12" x2="40" y2="64" stroke="var(--amber)" stroke-width="1.3" stroke-dasharray="2 2"/>
  <line x1="18" y1="22" x2="40" y2="64" stroke="var(--amber)" stroke-width="1.3" stroke-dasharray="2 2"/>
  <line x1="60" y1="34" x2="40" y2="64" stroke="var(--amber)" stroke-width="1.3" stroke-dasharray="2 2"/>
  <line x1="40" y1="12" x2="18" y2="22" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="18" y1="22" x2="60" y2="34" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="60" y1="34" x2="40" y2="12" stroke="var(--green)" stroke-width="2.2"/>
  <circle cx="40" cy="12" r="3.4" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="18" cy="22" r="3.4" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="60" cy="34" r="3.4" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="40" cy="64" r="3.4" fill="var(--amber)" stroke="var(--amber)"/>
</svg>
-/
/-
# Pregeometry Triangle — Discrete-Minimum Discretizations

Three approaches to discretized spacetime — causal sets, spin
networks, and loop quantum cosmology — each postulate a *minimum
quantum* below which space or time has no further subdivisions.
The three minimum quanta are:

- **Causal set**: the BD 2-chain action value `6` (the minimum
  possible value of the Benincasa-Dowker 2D action on a discrete
  set with exactly 2 causally-related elements).
- **Spin network**: the minimum non-zero spin label `1` (corresponding
  to spin `½`, the smallest non-trivial irreducible representation
  of SU(2); Ashtekar-Lewandowski 1997).
- **LQC bounce**: the area gap `Δ / ℓ_P² ≈ 5.17` (the smallest
  non-zero area eigenvalue in Planck units; Ashtekar-Lewandowski
  2004, Meissner 2004).

All three share the structural role "the smallest possible quantum
of a discretized spacetime" even though they differ in *what* is
being discretized: causal-set theory discretizes events and their
causal relations, spin networks discretize spatial area and volume
via SU(2) representations, and LQC discretizes the evolution
parameter that replaces the singularity with a bounce.

## Relation to the other two Triangle families

This module completes a trio of structural Triangle families in
`PhysProof/Foundations/`:

| Family | File | Shared through-line |
|--------|------|-------------------|
| Information-thermodynamic | `InformationThermodynamics/ThermoTriangle.lean` (session 272) | `kT ln 2` fixed point |
| Holographic | `Holography/BekensteinBousso.lean` (session 276) | geometric constant `1/4` |
| Pregeometric | `Pregeometry/Triangle.lean` (this file, session 280) | minimum discrete quantum |

Each Triangle takes three existing Validation/ Measurements and
makes their structural unity visible at the Lean type level. The
pattern is now proven three times.

## References

- Benincasa, D. M. T. & Dowker, F. (2010). "The scalar curvature
  of a causal set." *Phys. Rev. Lett.* **104**, 181301.
- Rovelli, C. & Smolin, L. (1995). "Discreteness of area and
  volume in quantum gravity." *Phys. Rev. D* **52**, 5743-5759.
- Ashtekar, A. & Lewandowski, J. (2004). "Background independent
  quantum gravity: a status report." *Class. Quantum Grav.* **21**,
  R53-R152.
- Bojowald, M. (2001). "Absence of a singularity in loop quantum
  cosmology." *Phys. Rev. Lett.* **86**, 5227-5230.
-/

/- NARRATIVE
This file completes the Triangle-family trio in PhysProof
Foundations. Pregeometric version (third family, after session-272's
info-thermo and session-276's holographic triangles). Three existing
Validation/ Measurements — bd_2d_chain_action (causal set), lqg_min_
nonzero_spin_label (spin network), lqc_area_gap_over_planck_squared
(LQC) — serve as the three sides, each representing a minimum
quantum of a different spacetime-discretization scheme. Zero
sorrys, zero axioms. Concludes the Triangle-pattern demonstration
at 3/3 families; the pattern is now a proven template for future
foundations modules rather than a one-off extraction.
-/

/- REFERENCES
PAPER: Benincasa & Dowker, "The scalar curvature of a causal set", Phys. Rev. Lett. 104, 181301 (2010)
  url: https://journals.aps.org/prl/abstract/10.1103/PhysRevLett.104.181301
  doi: 10.1103/PhysRevLett.104.181301
  cited_by: 180
  "Benincasa-Dowker scalar curvature for causal sets. Discrete analogue of the Einstein-Hilbert action. BD 2D action on a 2-chain evaluates to exactly 6."

PAPER: Rovelli & Smolin, "Discreteness of area and volume in quantum gravity", Phys. Rev. D 52, 5743 (1995)
  url: https://journals.aps.org/prd/abstract/10.1103/PhysRevD.52.5743
  doi: 10.1103/PhysRevD.52.5743
  cited_by: 2400
  "Discrete spectra for area and volume operators in loop quantum gravity. Minimum non-zero spin label is 1 (spin ½), corresponding to the smallest non-trivial SU(2) irrep."

PAPER: Ashtekar & Lewandowski, "Background independent quantum gravity: a status report", Class. Quantum Grav. 21, R53 (2004)
  url: https://iopscience.iop.org/article/10.1088/0264-9381/21/15/R01
  doi: 10.1088/0264-9381/21/15/R01
  cited_by: 1100
  "Comprehensive LQG review. Area gap Δ = 4√3 π γ ≈ 5.17 ℓ_P² (with Barbero-Immirzi γ ≈ 0.2375) is the minimum non-zero area eigenvalue."

PAPER: Bojowald, "Absence of a singularity in loop quantum cosmology", Phys. Rev. Lett. 86, 5227 (2001)
  url: https://journals.aps.org/prl/abstract/10.1103/PhysRevLett.86.5227
  doi: 10.1103/PhysRevLett.86.5227
  cited_by: 900
  "LQC bounce: the Big Bang singularity is replaced by a bounce at critical energy density. Foundational for LQC as a discretized quantum-cosmology model."
-/

import PhysProof.Validation.QuantumGravity.BenincasaDowkerTest
import PhysProof.Validation.QuantumGravity.SpinNetworkTest
import PhysProof.Validation.QuantumGravity.LoopQuantumCosmologyBounceTest
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- Validation / foundations files embed long `@dashboard` / `@experiment`
-- YAML blocks (prose descriptions, DOIs) that intentionally exceed the
-- 100-char column limit. Per session-269 carry-forward: disable longLine.
set_option linter.style.longLine false

namespace PhysProof
namespace Pregeometry

/-! ## The pregeometric Triangle -/

/-- **Pregeometric Triangle.** A structure collecting three approaches
    to discretized spacetime, each characterized by its minimum
    quantum. All three sides point to existing Validation/
    Measurements:

    - `causal_set_side`    : BD 2-chain action (`bd_2d_chain_action`)
    - `spin_network_side`  : minimum non-zero spin label (`lqg_min_nonzero_spin_label`)
    - `lqc_bounce_side`    : area gap over Planck² (`lqc_area_gap_over_planck_squared`)

    The three measurements witness the same structural role — "the
    smallest possible quantum of a discretized spacetime" — in
    three different discretization schemes. This is the third
    Triangle family in `PhysProof/Foundations/`, following
    session-272's `InformationThermodynamicsTriangle` and
    session-276's `BekensteinBoussoTriangle`. -/
structure Triangle where
  /-- Causal-set discretization: the BD 2D scalar-curvature action
      evaluated on the smallest non-trivial causal set (a 2-element
      chain). Value `6` (Benincasa-Dowker 2010). -/
  causal_set_side : Measurement
  /-- Spin-network discretization: the minimum non-zero SU(2)
      spin label (twice-spin). Value `1` (spin `½`, Rovelli-Smolin
      1995 / Ashtekar-Lewandowski 1997). -/
  spin_network_side : Measurement
  /-- LQC-bounce discretization: the area gap in Planck units.
      Value `≈ 5.17 ± 0.02` (Ashtekar-Lewandowski 2004). -/
  lqc_bounce_side : Measurement

/-- **Canonical pregeometric Triangle** using the three standard
    representatives from their respective Validation/ files. -/
def canonicalTriangle : Triangle where
  causal_set_side := bd_2d_chain_action
  spin_network_side := lqg_min_nonzero_spin_label
  lqc_bounce_side := lqc_area_gap_over_planck_squared

/-! ## Accessor lemmas -/

/-- The causal-set side of the canonical Triangle is the BD 2-chain
    action. -/
theorem canonicalTriangle_causal_set :
    canonicalTriangle.causal_set_side = bd_2d_chain_action := rfl

/-- The spin-network side of the canonical Triangle is the minimum
    non-zero spin label. -/
theorem canonicalTriangle_spin_network :
    canonicalTriangle.spin_network_side = lqg_min_nonzero_spin_label := rfl

/-- The LQC-bounce side of the canonical Triangle is the area gap
    over Planck squared. -/
theorem canonicalTriangle_lqc_bounce :
    canonicalTriangle.lqc_bounce_side = lqc_area_gap_over_planck_squared := rfl

/-! ## Value identities -/

/-- Causal-set side value is exactly `6` (BD 2-chain action). -/
theorem causal_set_value_eq_six :
    (canonicalTriangle.causal_set_side.value : ℝ) = 6 := by
  simp [canonicalTriangle, bd_2d_chain_action]

/-- Spin-network side value is exactly `1` (minimum non-zero spin
    label, corresponding to spin `½`). -/
theorem spin_network_value_eq_one :
    (canonicalTriangle.spin_network_side.value : ℝ) = 1 := by
  simp [canonicalTriangle, lqg_min_nonzero_spin_label]

/-- LQC bounce side value is `5.17` in Planck² units. -/
theorem lqc_bounce_value_eq_five_seventeen :
    (canonicalTriangle.lqc_bounce_side.value : ℝ) = 517 / 100 := by
  simp [canonicalTriangle, lqc_area_gap_over_planck_squared]

/-! ## Discreteness unity -/

/-- **Minimum-quantum witness.** All three discrete-minimum values
    are at least `1` in their natural units. This is the "there
    is a smallest quantum" content: none of the three
    discretizations admit sub-unit sub-divisions in their native
    scales. Concrete values are `6`, `1`, `5.17`; all are ≥ 1.

    This is the pregeometric Triangle's structural-unity
    statement, parallel to the info-thermo Triangle's
    `landauer_jun_szilard_normalized_agree` (both at the kT ln 2
    fixed point) and the holographic Triangle's
    `canonicalTriangle_saturation_equals_one` (Schwarzschild
    saturates). -/
theorem triangle_minimum_quantum :
    (canonicalTriangle.causal_set_side.value : ℝ) ≥ 1 ∧
    (canonicalTriangle.spin_network_side.value : ℝ) ≥ 1 ∧
    (canonicalTriangle.lqc_bounce_side.value : ℝ) ≥ 1 := by
  refine ⟨?_, ?_, ?_⟩
  · simp only [canonicalTriangle, bd_2d_chain_action]; norm_num
  · simp only [canonicalTriangle, lqg_min_nonzero_spin_label]; norm_num
  · simp only [canonicalTriangle, lqc_area_gap_over_planck_squared]; norm_num

/-- **All three sides have strictly positive values.** Non-
    degeneracy sanity across the three pregeometric sides. -/
theorem triangle_all_positive :
    (0 : ℝ) < (canonicalTriangle.causal_set_side.value : ℝ) ∧
    (0 : ℝ) < (canonicalTriangle.spin_network_side.value : ℝ) ∧
    (0 : ℝ) < (canonicalTriangle.lqc_bounce_side.value : ℝ) := by
  refine ⟨?_, ?_, ?_⟩
  · simp only [canonicalTriangle, bd_2d_chain_action]; norm_num
  · simp only [canonicalTriangle, lqg_min_nonzero_spin_label]; norm_num
  · simp only [canonicalTriangle, lqc_area_gap_over_planck_squared]; norm_num

/-! ## Dimensional-types consistency -/

/-- **All three sides are dimensionless.** The three pregeometric
    Measurements are all ratios or pure numbers in natural units,
    so they share `Dimension.dimensionless`. This contrasts with
    the holographic Triangle (which has a mixed-dimension
    `mass_` + `dimensionless` + `dimensionless` signature per
    session 276) and matches the info-thermo Triangle's fully
    dimensionless signature. -/
theorem triangle_sides_dimensional_types :
    canonicalTriangle.causal_set_side.dimension = Dimension.dimensionless ∧
    canonicalTriangle.spin_network_side.dimension = Dimension.dimensionless ∧
    canonicalTriangle.lqc_bounce_side.dimension = Dimension.dimensionless := by
  refine ⟨?_, ?_, ?_⟩
  · rfl
  · rfl
  · rfl

/-! ## Operational fourth vertex: Triangle → Tetrahedron

    The three Triangle sides (causal-set action, minimum spin label,
    area gap) are all *theoretical* minimum quanta — each is the
    smallest quantum that a particular discretization scheme admits.
    A structurally distinct fourth vertex is the *operational*
    parameter that makes the discretization agree with experiment:
    the Barbero-Immirzi parameter `γ ≈ 0.2375` (Meissner 2004;
    Domagala-Lewandowski 2004).

    The Barbero-Immirzi parameter is fixed by demanding that LQG's
    predicted Bekenstein-Hawking entropy `S_BH = A/(4 G ℏ)` match
    the classical value on a Schwarzschild horizon. It is not a
    minimum quantum (it is dimensionless and has value
    `≈ 0.2375`, which is `< 1`); rather, it is an operational
    calibration that ties the spin-network area gap to the
    Schwarzschild entropy of classical gravity. This distinct
    role warrants a fourth vertex.

    Mirrors session-275's info-thermo Tetrahedron (Moreva 2014
    operational visibility as 4th vertex) and session-279's
    holographic Tetrahedron (GW150914 dynamic formation as 4th
    vertex). Completes the Triangle → Tetrahedron extension
    pattern across all three families. -/

/-- **Pregeometric Tetrahedron.** Extends the `Triangle` structure
    with a fourth vertex representing the operational calibration
    that makes LQG-style discretization match observed BH entropy.
    Canonical witness: the Barbero-Immirzi parameter `γ ≈ 0.2375`
    (Meissner 2004). -/
structure Tetrahedron extends Triangle where
  /-- Operational calibration witness. The Barbero-Immirzi parameter
      is fixed by requiring LQG's predicted BH entropy to match the
      classical `A/4` formula; it is not a minimum quantum but an
      operational parameter tying discrete spin-networks to classical
      gravity. Canonical value: `≈ 0.2375` (Meissner 2004). -/
  operational_calibration_side : Measurement

/-- **Canonical pregeometric Tetrahedron.** Extends the canonical
    Triangle with `lqg_barbero_immirzi_parameter` as the operational
    fourth vertex. -/
def canonicalTetrahedron : Tetrahedron where
  causal_set_side := bd_2d_chain_action
  spin_network_side := lqg_min_nonzero_spin_label
  lqc_bounce_side := lqc_area_gap_over_planck_squared
  operational_calibration_side := lqg_barbero_immirzi_parameter

/-! ## Tetrahedron projection -/

/-- **Projection theorem.** The Tetrahedron's `toTriangle` accessor
    recovers the canonical Triangle from the canonical Tetrahedron
    by dropping the operational vertex. -/
theorem canonicalTetrahedron_toTriangle :
    canonicalTetrahedron.toTriangle = canonicalTriangle := rfl

/-- The operational-calibration side of the canonical Tetrahedron
    is the Barbero-Immirzi parameter measurement. -/
theorem canonicalTetrahedron_operational :
    canonicalTetrahedron.operational_calibration_side =
      lqg_barbero_immirzi_parameter := rfl

/-! ## Operational-vertex properties -/

/-- **Operational calibration value is positive.** `γ ≈ 0.2375 > 0`. -/
theorem canonicalTetrahedron_operational_positive :
    (0 : ℝ) <
      (canonicalTetrahedron.operational_calibration_side.value : ℝ) := by
  simp only [canonicalTetrahedron, lqg_barbero_immirzi_parameter]
  norm_num

/-- **Operational calibration is strictly less than 1.** Unlike
    the three minimum-quantum sides (all ≥ 1), the operational
    vertex is `< 1`. This is the structural witness that the
    fourth vertex plays a *distinct* role from the three Triangle
    vertices: it is a calibration parameter, not a minimum
    quantum, so its value need not respect the `≥ 1` unity. -/
theorem operational_below_minimum_quantum_threshold :
    (canonicalTetrahedron.operational_calibration_side.value : ℝ) < 1 := by
  simp only [canonicalTetrahedron, lqg_barbero_immirzi_parameter]
  norm_num

/-- **All four Tetrahedron vertices are strictly positive.**
    Non-degeneracy across the four regimes. -/
theorem tetrahedron_all_positive :
    (0 : ℝ) < (canonicalTetrahedron.causal_set_side.value : ℝ) ∧
    (0 : ℝ) < (canonicalTetrahedron.spin_network_side.value : ℝ) ∧
    (0 : ℝ) < (canonicalTetrahedron.lqc_bounce_side.value : ℝ) ∧
    (0 : ℝ) <
      (canonicalTetrahedron.operational_calibration_side.value : ℝ) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · simp only [canonicalTetrahedron, bd_2d_chain_action]; norm_num
  · simp only [canonicalTetrahedron, lqg_min_nonzero_spin_label]; norm_num
  · simp only [canonicalTetrahedron, lqc_area_gap_over_planck_squared]
    norm_num
  · simp only [canonicalTetrahedron, lqg_barbero_immirzi_parameter]
    norm_num

/-! ## Type checks -/

#check Triangle
#check canonicalTriangle
#check canonicalTriangle_causal_set
#check canonicalTriangle_spin_network
#check canonicalTriangle_lqc_bounce
#check causal_set_value_eq_six
#check spin_network_value_eq_one
#check lqc_bounce_value_eq_five_seventeen
#check triangle_minimum_quantum
#check triangle_all_positive
#check triangle_sides_dimensional_types
#check Tetrahedron
#check canonicalTetrahedron
#check canonicalTetrahedron_toTriangle
#check canonicalTetrahedron_operational
#check canonicalTetrahedron_operational_positive
#check operational_below_minimum_quantum_threshold
#check tetrahedron_all_positive

end Pregeometry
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
namespace PhysProof.Pregeometry
assert_pure_kernel canonicalTriangle_causal_set
assert_pure_kernel canonicalTriangle_spin_network
assert_pure_kernel canonicalTriangle_lqc_bounce
assert_pure_kernel triangle_minimum_quantum
assert_pure_kernel tetrahedron_all_positive
end PhysProof.Pregeometry
-- ============================================================
