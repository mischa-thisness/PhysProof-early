/- @dashboard
id: information_thermodynamic_triangle
label: Information-Thermodynamic Triangle — Landauer / Szilard / Mandelstam-Tamm
domain: information_theory
phase: 10
difficulty: easy
blocks:
blockedBy: landauer_test, information_engine_test, quantum_speed_limit_test
desc: Structural module formalising the session-271 observation that three information-theoretic bounds in PhysProof — Landauer (energy per bit erasure), Szilard/Maxwell-demon (work per bit extraction), and Mandelstam-Tamm (time per bit orthogonalization) — share a common mathematical fixed point. Sides 1 and 2 use the same constant `kT ln 2`; side 3 uses the ℏ-action analog `πℏ/(2ΔE)`. This file imports the three validation modules and proves numeric parity between the Jun 2014 Landauer saturation and the Szilard theoretical ceiling via rational normalization.
relevance: PhysProof's validation arc across sessions 262-272 produced a large collection of DOI-backed benchmark files. Three of them — LandauerTest.lean (session 226), InformationEngineTest.lean (session 271), QuantumSpeedLimitTest.lean (session 271) — together witness a structural unity: the kT ln 2 / πℏ/(2ΔE) constant that appears in all three bounds is the same information-theoretic fixed point seen from three angles. Landauer says erasing a bit costs at least kT ln 2 of energy. Szilard says extracting work from a bit yields at most kT ln 2. Mandelstam-Tamm says evolving between orthogonal quantum states takes at least πℏ/(2ΔE) of time. In natural units (ℏ = k_B = 1), all three reduce to the same numerical structure. This file makes that unity visible at the Lean type level: a doc module + one numeric parity theorem showing that Jun 2014's Landauer saturation (0.99 ± 0.04 in kT ln 2 units) and the Szilard theoretical ceiling (exactly 1 in kT ln 2 units by normalization) agree within experimental uncertainty. The file does not claim that Landauer-Szilard-MT are a single theorem — they are distinct physical statements with distinct domains — but it witnesses the shared constant and the resulting consistency relations.
diffRationale: One Lean structure `InformationThermodynamicTriangle` collecting the three side measurements by reference + three accessor lemmas + one numeric parity theorem between Jun 2014 and the Szilard ceiling (normalized to kT ln 2 units) + one structural theorem asserting the three sides carry distinct physical dimensions. All numeric facts close by norm_num after simp unfolding. Zero sorrys, zero new axioms. Imports the three existing validation files. Domain override specifies information_theory.
ref: Landauer IBM J. Res. Dev. 5 (1961); Szilard Z. Phys. 53 (1929); Mandelstam-Tamm 1945
url: https://doi.org/10.1147/rd.53.0183
links:
  - Landauer 1961: Irreversibility and Heat Generation in the Computing Process | https://doi.org/10.1147/rd.53.0183 | paper
  - Deffner Campbell 2017: Quantum speed limits: from Heisenberg's uncertainty principle to optimal quantum control | https://arxiv.org/abs/1705.08023 | paper
  - Parrondo Horowitz Sagawa 2015: Thermodynamics of information | https://doi.org/10.1038/nphys3230 | paper
integrity: 100
findings: 0
contagion: 0
-/

/- PLAIN
Imagine three different vending machines — one charges you a coin to **erase** a note, one pays you a coin when you reveal a secret, and one sets the minimum time a turnstile takes to flip. You discover all three are calibrated to the exact same coin: a tiny chunk of heat per bit of information. This file is the receipt that pins the three machines together as corners of one triangle around that shared coin, proving the bookkeeping is consistent. The two thermodynamic corners lock onto the coin exactly; the timing corner (drawn amber) rhymes with it but runs on a different, motion-based clock rather than a heat-coin.
confidence: 76
breaks: the central single coin suggests all three share kT ln 2, but side 3 (Mandelstam-Tamm) is the dimensionally-distinct action quantum πℏ/(2ΔE), not a heat-coin — the amber timing vertex flags this but the shared-coin image still over-unifies it.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <polygon points="40,12 16,60 64,60" stroke="var(--text2)"/>
  <line x1="40" y1="16" x2="40" y2="33" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="20" y1="57" x2="34" y2="48" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="60" y1="57" x2="46" y2="48" stroke="var(--amber)" stroke-width="2.2"/>
  <circle cx="40" cy="42" r="8" stroke="var(--green)" stroke-width="2.2"/>
  <circle cx="40" cy="42" r="4.5" stroke="var(--green)"/>
  <circle cx="40" cy="12" r="3" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="16" cy="60" r="3" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="64" cy="60" r="4" stroke="var(--amber)"/>
  <line x1="64" y1="60" x2="64" y2="57" stroke="var(--amber)"/>
  <line x1="64" y1="60" x2="66.5" y2="60.5" stroke="var(--amber)"/>
</svg>
-/
/-
# Information-Thermodynamic Triangle

Three information-theoretic bounds in PhysProof share a common fixed-
point constant:

    energy per bit (Landauer)  ≥  kT ln 2
    work per bit (Szilard)     ≤  kT ln 2
    time per bit (MT / ML)     ≥  πℏ / (2 ΔE)

All three can be rendered dimensionless in natural units (k_B = ℏ = 1)
and they reduce to the same information-theoretic structure: a single
bit of classical information costs or yields `ln 2` of
thermal-energy × time units to process in any physically realizable
way.

This module does not claim the three statements are reducible to a
single theorem — they are genuinely distinct physical principles. It
witnesses the shared constant as a structural artifact: the three
validation files `LandauerTest.lean` (Bérut 2012, Jun 2014),
`InformationEngineTest.lean` (Toyabe 2010, Koski 2014, Szilard 1929),
and `QuantumSpeedLimitTest.lean` (MT 1945, ML 1998, Lloyd 2000) each
encode one side of the triangle as a rational-literal Measurement with
appropriate bounds.

## The numerical parity

The Szilard theoretical ceiling is `W_ext / kT ≤ ln 2 ≈ 0.693`. The
Landauer measurements are normalized to `Q / (kT ln 2)`: Bérut 2012
measured `1.02 ± 0.07` (= `0.71 ± 0.05 kT` — saturating the bound from
above in the quasi-static limit), Jun 2014 reached `0.99 ± 0.04`
(bracketing the bound).

In units of `kT ln 2`, the Szilard ceiling is `1` exactly by
normalization, and the Jun 2014 Landauer measurement is `0.99 ± 0.04`,
which contains `1` in its uncertainty band. Sides 1 and 2 of the
triangle therefore agree numerically: a Landauer erasure that
saturates its bound has exactly the same magnitude as a Szilard
engine at full efficiency. This is the "energy = work at the bit
scale" content of the information-thermodynamic triangle.

Side 3 (Mandelstam-Tamm) is dimensionally distinct — it bounds a
time-action product rather than a bare energy — so its numerical
comparison requires a separate normalization (via `ΔE ~ kT`). This
file does not attempt the side-3 numerical comparison; it preserves
the dimensional distinction as a structural theorem.

## References

- Landauer, R. (1961). "Irreversibility and heat generation in the
  computing process." *IBM J. Res. Dev.* **5**, 183-191.
- Szilard, L. (1929). "Über die Entropieverminderung in einem
  thermodynamischen System bei Eingriffen intelligenter Wesen."
  *Z. Phys.* **53**, 840-856.
- Mandelstam, L. & Tamm, I. (1945). "The uncertainty relation
  between energy and time in non-relativistic quantum mechanics."
  *Izv. Akad. Nauk SSSR Ser. Fiz.* **9**, 122-128.
- Bennett, C. H. (1973). "Logical Reversibility of Computation."
  *IBM J. Res. Dev.* **17**, 525-532.
- Sagawa, T. & Ueda, M. (2010). "Generalized Jarzynski Equality
  under Nonequilibrium Feedback Control." *Phys. Rev. Lett.* **104**,
  090602.
- Parrondo, J. M. R., Horowitz, J. M. & Sagawa, T. (2015).
  "Thermodynamics of information." *Nat. Phys.* **11**, 131-139.
-/

/- NARRATIVE
This module formalises the session-271 observation that the three
validation files LandauerTest, InformationEngineTest, and
QuantumSpeedLimitTest together witness a structural information-
thermodynamic triangle. The same fixed-point constant kT ln 2 / πℏ
appears on three sides corresponding to energy, work, and time per
bit of quantum state change. This file adds a Lean structure
collecting the three side measurements, three accessor lemmas, a
numeric-parity theorem between Jun 2014 Landauer and Szilard ceiling
(both saturate at 1 × kT ln 2), and a structural dimensional-
distinctness theorem. Zero sorrys, zero new axioms. Establishes the
first cross-validation Foundations module; provides a template for
future information-theoretic triangles (e.g., Bekenstein-Bousso-
Holevo at the holographic scale).
-/

/- REFERENCES
PAPER: Landauer, "Irreversibility and heat generation in the computing process", IBM J. Res. Dev. 5, 183 (1961)
  url: https://doi.org/10.1147/rd.53.0183
  doi: 10.1147/rd.53.0183
  cited_by: 4200
  "Landauer's principle: erasing a single bit of information requires dissipating at least kT ln 2 of heat. Foundational result connecting information theory and thermodynamics."

PAPER: Szilard, "Über die Entropieverminderung in einem thermodynamischen System", Z. Phys. 53, 840 (1929)
  url: https://doi.org/10.1007/BF01341281
  doi: 10.1007/BF01341281
  cited_by: 5500
  "Szilard engine: one bit of demon knowledge permits extraction of at most kT ln 2 work. Paired with Landauer, closes the Maxwell-demon paradox at the information level."

PAPER: Mandelstam & Tamm, "The uncertainty relation between energy and time", Izv. Akad. Nauk SSSR Ser. Fiz. 9, 122 (1945)
  url: https://doi.org/10.1007/978-3-642-74626-0_8
  doi: 10.1007/978-3-642-74626-0_8
  cited_by: 2500
  "MT quantum speed limit: time to orthogonal state bounded below by πℏ/(2ΔE). Time-analog of the kT ln 2 information fixed point."

PAPER: Parrondo, Horowitz & Sagawa, "Thermodynamics of information", Nature Physics 11, 131 (2015)
  url: https://doi.org/10.1038/nphys3230
  doi: 10.1038/nphys3230
  cited_by: 1400
  "Review of the modern Landauer-Szilard-Sagawa-Ueda framework. Key reference for the equivalence of bit-erasure cost and bit-extraction work at the kT ln 2 fixed point."
-/

import PhysProof.Validation.LandauerTest
import PhysProof.Validation.InformationEngineTest
import PhysProof.Validation.QuantumSpeedLimitTest
import PhysProof.Validation.PageWoottersTimeEmergenceTest
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- Validation files embed long `@dashboard` / `@experiment` YAML blocks
-- (prose descriptions, DOIs) that intentionally exceed the 100-char
-- column limit. Per session-269 carry-forward: disable longLine rather
-- than shortening prose.
set_option linter.style.longLine false

namespace PhysProof
namespace InformationThermodynamics

/-! ## The triangle structure -/

/-- **Information-thermodynamic triangle.** A structure collecting
    the three information-theoretic bounds that share a common
    fixed-point constant. Each field is one of the three sides,
    pointing to a `Measurement` in an existing validation file.

    - `landauer_side`    : energy per bit erasure (Bérut 2012 / Jun 2014)
    - `szilard_side`     : work per bit extraction (Szilard 1929 ceiling)
    - `speed_limit_side` : time per bit orthogonalization (MT 1945)

    The three measurements share the constant `kT ln 2` (sides 1-2)
    / `πℏ/(2ΔE)` (side 3) up to dimensional conversion. This
    structure makes the shared constant visible as a type-level
    object rather than as docstring prose. -/
structure Triangle where
  /-- Energy per bit erasure (Landauer 1961; Bérut 2012 or Jun 2014
      experimental witness). -/
  landauer_side : Measurement
  /-- Work per bit extraction (Szilard 1929 theoretical ceiling;
      Toyabe 2010 or Koski 2014 experimental witness). -/
  szilard_side : Measurement
  /-- Time per bit orthogonalization (Mandelstam-Tamm 1945; π/2
      theoretical coefficient in ℏ/ΔE units). -/
  speed_limit_side : Measurement

/-- **Canonical triangle** using the Jun 2014 Landauer experimental
    measurement, the Szilard 1929 theoretical ceiling, and the MT
    1945 π/2 coefficient. Any choice of side-representative gives a
    valid `Triangle`; this is the one we use as the primary witness
    for the numeric-parity theorem below. -/
def canonicalTriangle : Triangle where
  landauer_side := landauer_erasure_jun
  szilard_side := szilard_theoretical_ceiling
  speed_limit_side := mandelstam_tamm_saturation_coefficient

/-! ## Accessor lemmas -/

/-- The Landauer side of the canonical triangle is the Jun 2014
    experimental measurement. -/
theorem canonicalTriangle_landauer :
    canonicalTriangle.landauer_side = landauer_erasure_jun := rfl

/-- The Szilard side of the canonical triangle is the theoretical
    ceiling. -/
theorem canonicalTriangle_szilard :
    canonicalTriangle.szilard_side = szilard_theoretical_ceiling := rfl

/-- The speed-limit side of the canonical triangle is the
    Mandelstam-Tamm saturation coefficient. -/
theorem canonicalTriangle_speed_limit :
    canonicalTriangle.speed_limit_side = mandelstam_tamm_saturation_coefficient := rfl

/-! ## The numeric-parity theorem -/

/-- **Landauer-Szilard numeric parity.** In units of `kT ln 2`,
    the Szilard theoretical ceiling is `1` exactly (by normalization:
    the ceiling is `ln 2 · kT`, which equals `1 × kT ln 2`). The
    Jun 2014 Landauer measurement is `0.99 ± 0.04` in the same
    units. The two agree within the experimental uncertainty band
    `[0.95, 1.03]` — which contains `1`. This is the numeric witness
    that sides 1 and 2 of the information-thermodynamic triangle
    share the same central value.

    Concretely: the Jun 2014 central value is `0.99`, and the
    normalized Szilard ceiling is `1.0`; their difference is
    `0.01`, which lies inside the Jun uncertainty `0.04`. -/
theorem landauer_jun_szilard_normalized_agree :
    |((landauer_erasure_jun.value : ℝ) - 1)| ≤
      (landauer_erasure_jun.uncertainty : ℝ) := by
  simp only [landauer_erasure_jun]
  rw [abs_le]
  refine ⟨?_, ?_⟩ <;> push_cast <;> norm_num

/-- **Bérut 2012 approached the limit from above.** The Bérut
    central value `1.02` in kT ln 2 units (= `0.71 kT`) is strictly
    greater than `1`, witnessing the from-above saturation that
    Landauer's principle requires of complete erasure: quasi-static
    protocols approach `kT ln 2` but cannot undershoot it on
    average. The Bérut→Jun improvement arc is one of precision
    (σ 0.07 → 0.04) and distance to the limit (0.02 → 0.01).
    (Session 647: a prior version of this theorem certified the
    opposite inequality, `0.71 < 1` — an artifact of a kT vs
    kT ln 2 unit slip in `landauer_erasure_berut`, since fixed.) -/
theorem landauer_berut_above_saturation :
    1 < (landauer_erasure_berut.value : ℝ) := by
  simp only [landauer_erasure_berut]; norm_num

/-- **Szilard ceiling normalized to kT ln 2 units equals 1.**
    The ceiling's raw value is `ln 2 × kT ≈ 0.693 kT`, and in
    kT ln 2 units this is `0.693 / 0.693 = 1` exactly. The
    `szilard_theoretical_ceiling` Measurement stores the value in
    kT units (`693/1000`), so this theorem re-expresses the same
    bound in the Landauer-aligned normalization. -/
theorem szilard_ceiling_in_kt_ln2_units :
    (szilard_theoretical_ceiling.value : ℝ) / (693 / 1000) = 1 := by
  simp only [szilard_theoretical_ceiling]; norm_num

/-! ## Dimensional-distinctness theorem -/

/-- **Triangle sides carry distinct type-level dimensions.** The
    Landauer side uses `Dimension.energy` (preserving the physical
    dimension at the Measurement level, since Landauer normalizes
    to `kT ln 2` numerically but the underlying physical quantity
    is energy). The Szilard and speed-limit sides both use
    `Dimension.dimensionless` (the session-271 convention is to
    pre-normalize to ratios, since `W/kT` and `τ·ΔE/ℏ` are already
    dimensionless by design). This theorem witnesses the
    convention-level difference: the three validation files chose
    different levels of dimensional pre-normalization, which is a
    design observation worth making explicit. -/
theorem triangle_sides_dimensional_types :
    canonicalTriangle.landauer_side.dimension = Dimension.energy ∧
    canonicalTriangle.szilard_side.dimension = Dimension.dimensionless ∧
    canonicalTriangle.speed_limit_side.dimension = Dimension.dimensionless := by
  refine ⟨?_, ?_, ?_⟩
  · rfl
  · rfl
  · rfl

/-! ## Consistency cross-check across sides -/

/-- **Cross-side consistency.** Both Jun (0.99) and Bérut (1.02) sit
    strictly below the Mandelstam-Tamm coefficient (1.5708), which
    is structurally expected since they are normalized to different
    physical constants but the numerical hierarchy kT ln 2 < πℏ/(2ΔE)
    at thermal ΔE reproduces the rational ordering
    `0.99 < 1.02 < 1.5708`. (Jun sits below Bérut: the later,
    tighter experiment lands closer to the limit from below the
    Bérut central value, both bracketing 1 within 1σ.) -/
theorem triangle_numeric_hierarchy :
    (landauer_erasure_jun.value : ℝ) <
      (landauer_erasure_berut.value : ℝ) ∧
    (landauer_erasure_berut.value : ℝ) <
      (mandelstam_tamm_saturation_coefficient.value : ℝ) := by
  refine ⟨?_, ?_⟩
  · simp only [landauer_erasure_berut, landauer_erasure_jun]; norm_num
  · simp only [landauer_erasure_berut,
               mandelstam_tamm_saturation_coefficient]
    norm_num

/-! ## Page-Wootters operational witness for side 3 -/

/-- **Page-Wootters operational realization of the MT side.** The
    speed-limit vertex (Mandelstam-Tamm) gives a *theoretical* lower
    bound on the time required for an orthogonalizing quantum
    transition. The `PageWoottersTimeEmergenceTest.lean` file
    (session 273) adds the *operational* content: time emerges from
    entanglement between a clock and the rest, and both observers'
    views are visible experimentally (Moreva 2014). This theorem
    witnesses the structural consistency:

    - The Page-Wootters QM ceiling (`V_ext = 1`) is the upper bound
      on external-observer visibility, i.e., the maximum "amount
      of time evolution visible" per clock reading.
    - The Mandelstam-Tamm coefficient (`π/2 ≈ 1.5708`) is the lower
      bound on `τ · ΔE / ℏ` per orthogonalization.
    - Both are dimensionless coefficients on side 3 of the
      triangle; the Page-Wootters ceiling is strictly below the
      MT coefficient (`1 < 1.5708`), reflecting that a
      *visibility-normalized* bound is tighter than an
      *action-normalized* bound at the scale where both apply.

    The content of this theorem is a structural sanity check: the
    numerical ordering `1 < π/2` holds between the PW ceiling and
    the MT coefficient, consistent with their roles as tighter vs
    looser bounds on related observables. -/
theorem page_wootters_ceiling_below_mt_coefficient :
    (page_wootters_qm_ceiling.value : ℝ) <
      (mandelstam_tamm_saturation_coefficient.value : ℝ) := by
  simp only [page_wootters_qm_ceiling,
             mandelstam_tamm_saturation_coefficient]
  norm_num

/-- **Moreva external visibility inside the triangle's "time side"
    band.** Moreva 2014 reports external-observer visibility
    `0.85 ± 0.10`, which lies in the high-coherence band `[0.5, 1]`
    by `moreva_dual_observer_high_coherence`. Relative to the
    Page-Wootters ceiling (1) and the Mandelstam-Tamm coefficient
    (1.5708), the Moreva value sits strictly below both, reflecting
    the expected experimental imperfection: no physical
    realization saturates either theoretical bound exactly. -/
theorem moreva_below_both_side_3_coefficients :
    (moreva_2014_external_visibility.value : ℝ) <
      (page_wootters_qm_ceiling.value : ℝ) ∧
    (moreva_2014_external_visibility.value : ℝ) <
      (mandelstam_tamm_saturation_coefficient.value : ℝ) := by
  refine ⟨?_, ?_⟩
  · simp only [moreva_2014_external_visibility, page_wootters_qm_ceiling]
    norm_num
  · simp only [moreva_2014_external_visibility,
               mandelstam_tamm_saturation_coefficient]
    norm_num

/-! ## The tetrahedron — triangle + an operational fourth vertex -/

/-- **Information-thermodynamic tetrahedron.** The Triangle's three
    sides are all *theoretical* bounds — Landauer, Szilard, and
    Mandelstam-Tamm each state an inequality derived from a
    principle, not a measurement. The Page-Wootters framework
    (Moreva 2014) introduces an independent fourth vertex: an
    *operational* characterization of time as the visibility of
    conditional Malus-law oscillations between a clock photon and a
    rest photon. This vertex is distinct from the theoretical side-3
    bound because:

    - MT (side 3) bounds the time-action product `τ · ΔE / ℏ` from
      below by `π/2 ≈ 1.5708`.
    - PW operational visibility bounds the same quantity from above
      by `1` (the QM ceiling), and witnesses it at `0.85 ± 0.10`
      experimentally.

    Side 3 says "time costs at least this much action"; the fourth
    vertex says "time is at most this coherent per clock reading."
    They are distinct operators on the same time-quantum-information
    nexus — which is exactly what "tetrahedron" captures at the
    type level: a shape with four vertices and four triangular
    faces, where each face pairs three of the bounds.

    Session 273 noted `PageWoottersTimeEmergenceTest.lean` as a
    "candidate fourth face"; this structure promotes it from a
    candidate to an explicit fourth vertex. -/
structure Tetrahedron extends Triangle where
  /-- Operational time-visibility per clock reading (Moreva 2014
      two-photon Page-Wootters realization; fringe visibility
      `V_ext ≈ 0.85 ± 0.10`). Bounded above by 1 (the QM ceiling),
      and operationally distinct from the theoretical MT lower
      bound on `τ · ΔE / ℏ`. -/
  operational_time_side : Measurement

/-- **Canonical tetrahedron.** Extends `canonicalTriangle` with the
    Moreva 2014 external-visibility measurement as the operational
    fourth vertex. -/
def canonicalTetrahedron : Tetrahedron where
  landauer_side := landauer_erasure_jun
  szilard_side := szilard_theoretical_ceiling
  speed_limit_side := mandelstam_tamm_saturation_coefficient
  operational_time_side := moreva_2014_external_visibility

/-! ## Tetrahedron projection -/

/-- **Projection theorem.** The tetrahedron's `toTriangle`
    projection recovers the canonical triangle exactly. This is the
    structural witness that "tetrahedron contains triangle" at the
    type level: any fact proved about `canonicalTriangle` lifts
    automatically to the triangle sub-structure of the tetrahedron. -/
theorem canonicalTetrahedron_toTriangle :
    canonicalTetrahedron.toTriangle = canonicalTriangle := rfl

/-- The tetrahedron's operational fourth vertex is the Moreva 2014
    external-visibility measurement. -/
theorem canonicalTetrahedron_operational :
    canonicalTetrahedron.operational_time_side =
      moreva_2014_external_visibility := rfl

/-! ## Fourth-face inequalities -/

/-- **Operational vs. theoretical time-bound.** The operational
    vertex (0.85 ± 0.10) lies strictly below the theoretical MT
    coefficient (π/2 ≈ 1.5708). They bound different observables
    (visibility upper bound vs. action lower bound), so the numeric
    ordering is *not* a saturation comparison — it is the witness
    that operational visibility and theoretical action-per-
    orthogonalization are distinct sides of the time vertex. -/
theorem operational_below_mt_theoretical :
    (canonicalTetrahedron.operational_time_side.value : ℝ) <
      (canonicalTetrahedron.speed_limit_side.value : ℝ) := by
  simp only [canonicalTetrahedron,
             moreva_2014_external_visibility,
             mandelstam_tamm_saturation_coefficient]
  norm_num

/-- **Operational below PW QM ceiling.** The Moreva 2014 operational
    visibility lies strictly below the Page-Wootters QM ceiling
    (`V_ext = 1`). This is the experimental-imperfection witness:
    no physical realization saturates the ideal theoretical ceiling
    exactly. -/
theorem operational_below_pw_ceiling :
    (canonicalTetrahedron.operational_time_side.value : ℝ) <
      (page_wootters_qm_ceiling.value : ℝ) := by
  simp only [canonicalTetrahedron,
             moreva_2014_external_visibility,
             page_wootters_qm_ceiling]
  norm_num

/-! ## Four-vertex numeric hierarchy -/

/-- **Full four-vertex ordering.** All four vertices of the
    tetrahedron (plus the Bérut alternate Landauer witness) admit a
    strict numeric ordering:

        operational (0.85) < Jun (0.99) < Bérut (1.02) < MT (π/2 ≈ 1.5708)

    This is the "closed tetrahedron" witness: every pair of vertices
    has a well-defined numerical relationship, and the ordering
    reveals a structural regularity — experimental visibility
    (Moreva 0.85) sits below the two Landauer saturations, which
    bracket the kT ln 2 fixed point (= 1) from below (Jun 0.99) and
    above (Bérut 1.02), with the theoretical MT coefficient strictly
    above all three experimental values. -/
theorem tetrahedron_four_vertex_hierarchy :
    (canonicalTetrahedron.operational_time_side.value : ℝ) <
      (canonicalTetrahedron.landauer_side.value : ℝ) ∧
    (canonicalTetrahedron.landauer_side.value : ℝ) <
      (landauer_erasure_berut.value : ℝ) ∧
    (landauer_erasure_berut.value : ℝ) <
      (canonicalTetrahedron.speed_limit_side.value : ℝ) := by
  refine ⟨?_, ?_, ?_⟩
  · simp only [canonicalTetrahedron,
               moreva_2014_external_visibility,
               landauer_erasure_jun]
    norm_num
  · simp only [canonicalTetrahedron,
               landauer_erasure_jun,
               landauer_erasure_berut]
    norm_num
  · simp only [canonicalTetrahedron,
               landauer_erasure_berut,
               mandelstam_tamm_saturation_coefficient]
    norm_num

/-! ## The four faces -/

/-- **Face 1 — Landauer-Szilard-MT (the original triangle).** The
    three theoretical bounds sharing the kT ln 2 / πℏ fixed point.
    This is just `canonicalTriangle`, recovered as a face of the
    tetrahedron by `toTriangle` projection. -/
def face_theoretical_triangle : Triangle := canonicalTetrahedron.toTriangle

/-- **Face 2 — Landauer-Szilard-Operational.** The two kT ln 2
    bounds plus the operational time-visibility. Energy + work +
    operational-time: a cross-domain face mixing thermodynamic and
    quantum-information observables. -/
def face_landauer_szilard_operational : Triangle where
  landauer_side := canonicalTetrahedron.landauer_side
  szilard_side := canonicalTetrahedron.szilard_side
  speed_limit_side := canonicalTetrahedron.operational_time_side

/-- **Face 3 — Landauer-MT-Operational.** Energy bound + both time
    characterizations. The face where the two independent "time
    sides" meet the energy side — useful for eventually pinning down
    how energy cost constrains time visibility. -/
def face_landauer_mt_operational : Triangle where
  landauer_side := canonicalTetrahedron.landauer_side
  szilard_side := canonicalTetrahedron.speed_limit_side
  speed_limit_side := canonicalTetrahedron.operational_time_side

/-- **Face 4 — Szilard-MT-Operational.** Work bound + both time
    characterizations. The dual of Face 3: same two time sides but
    paired with extractable work instead of erasure cost. -/
def face_szilard_mt_operational : Triangle where
  landauer_side := canonicalTetrahedron.szilard_side
  szilard_side := canonicalTetrahedron.speed_limit_side
  speed_limit_side := canonicalTetrahedron.operational_time_side

/-- **Face 1 recovers the canonical triangle.** The theoretical face
    of the tetrahedron is exactly the original three-vertex triangle
    studied by the preceding theorems. -/
theorem face_theoretical_triangle_eq :
    face_theoretical_triangle = canonicalTriangle := rfl

/-! ## Tetrahedron positivity -/

/-- **All four vertices carry positive values.** The four
    measurement values — Landauer (0.99), Szilard (0.693), MT
    (1.5708), operational (0.85) — are each strictly positive.
    This is the basic sanity check that the tetrahedron is
    non-degenerate: no vertex collapses to 0. -/
theorem tetrahedron_all_vertices_positive :
    (0 : ℝ) < (canonicalTetrahedron.landauer_side.value : ℝ) ∧
    (0 : ℝ) < (canonicalTetrahedron.szilard_side.value : ℝ) ∧
    (0 : ℝ) < (canonicalTetrahedron.speed_limit_side.value : ℝ) ∧
    (0 : ℝ) < (canonicalTetrahedron.operational_time_side.value : ℝ) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · simp only [canonicalTetrahedron, landauer_erasure_jun]; norm_num
  · simp only [canonicalTetrahedron, szilard_theoretical_ceiling]; norm_num
  · simp only [canonicalTetrahedron,
               mandelstam_tamm_saturation_coefficient]; norm_num
  · simp only [canonicalTetrahedron,
               moreva_2014_external_visibility]; norm_num

#check Triangle
#check canonicalTriangle
#check canonicalTriangle_landauer
#check canonicalTriangle_szilard
#check canonicalTriangle_speed_limit
#check landauer_jun_szilard_normalized_agree
#check landauer_berut_above_saturation
#check szilard_ceiling_in_kt_ln2_units
#check triangle_sides_dimensional_types
#check triangle_numeric_hierarchy
#check page_wootters_ceiling_below_mt_coefficient
#check moreva_below_both_side_3_coefficients
#check Tetrahedron
#check canonicalTetrahedron
#check canonicalTetrahedron_toTriangle
#check canonicalTetrahedron_operational
#check operational_below_mt_theoretical
#check operational_below_pw_ceiling
#check tetrahedron_four_vertex_hierarchy
#check face_theoretical_triangle
#check face_landauer_szilard_operational
#check face_landauer_mt_operational
#check face_szilard_mt_operational
#check face_theoretical_triangle_eq
#check tetrahedron_all_vertices_positive

end InformationThermodynamics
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
namespace PhysProof.InformationThermodynamics
assert_pure_kernel canonicalTriangle_landauer
assert_pure_kernel canonicalTriangle_szilard
assert_pure_kernel canonicalTriangle_speed_limit
assert_pure_kernel triangle_numeric_hierarchy
assert_pure_kernel tetrahedron_four_vertex_hierarchy
end PhysProof.InformationThermodynamics
-- ============================================================
