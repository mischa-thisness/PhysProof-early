/- @dashboard
id: landauer_ladder_test
label: Landauer Ladder — Hong 2016, Jun 2014 (corrected), Gaudenzi 2018 against the derived kT ln 2 floor
domain: information_theory
phase: 10
difficulty: easy
blocks:
blockedBy: testable_prediction, landauer_test, awareness_thermo, margolus_levitin_foundations
witness_level: intended
desc: Three Landauer-erasure data that the repo did not carry, each transcribed from its primary source and placed against the one floor the library already states — Hong, Lambson, Dhuey and Bokor 2016 (nanomagnetic memory bits at 300 K, (6.09 ± 1.43) zJ = (1.45 ± 0.35) k_B T per erasure, = 2.09 ± 0.50 in kT ln 2 units), Jun, Gavrilov and Bechhoefer 2014 at the value the paper actually supports ((0.71 ± 0.03) kT asymptotic full-erasure work, Table I, = 1.024 ± 0.043 in kT ln 2 units; the older `landauer_erasure_jun` row carries 0.99 ± 0.04, which the source does not support), and Gaudenzi, Burzurí, Maegawa, van der Zant and Luis 2018 (Fe8 molecular nanomagnets at 1 K, W = (1.1828 ± 0.3322)·10⁻¹⁶ erg over k_B T ln 2 = 0.9570·10⁻¹⁶ erg, = 1.24 ± 0.35). The floor's ratio form `1 ≤ Q/(k_B T ln 2)` is derived from the in-house Landauer inequality `k_B T ln 2 ≤ Q` (Awareness.LandauerAccounted.real_bound), every unit conversion into kT ln 2 units is kernel-checked against Mathlib's nine-digit ln 2 brackets and the SI-exact k_B, and the Gaudenzi energy-time product W·τ = 2.31e-30 J·s is checked against the Margolus-Levitin constant h/4 by a factor above 10⁴. Hong's whole 1σ interval sits above the floor (and refutes the sub-Landauer rival band); Jun's and Gaudenzi's 1σ intervals straddle the floor, which the file states as theorems rather than hiding behind a widened band.
relevance: Session 921's experimental-validation ledger (META/experimental-validation-2026-10-07) found that the repo's only Landauer rows were Bérut 2012 and a Jun 2014 value (0.99 ± 0.04) the paper does not print, and that the ThermoTriangle narrative "Jun lands closer to the limit from below" rests on that number. Hong 2016 is the first Landauer test in a real storage technology, Gaudenzi 2018 the first at cryogenic temperature with a quantum (molecular-spin) register, and the corrected Jun value is the precision anchor of the ladder. Placing all three against the same derived floor turns the Landauer side of the information-thermodynamic triangle from two rows (one defective) into a five-rung ladder across four orders of magnitude in temperature and three physical platforms, with every rung's band edge tied to a theorem rather than a literal. The file does not edit the older rows; the value defect is recorded for the owner.
diffRationale: Three Measurement records with exact rationals, three TestablePrediction instances, three consistency theorems in the omnibus shape, three encoding theorems that machine-check the unit conversions against Real.log_two_gt_d9 / Real.log_two_lt_d9 and the exact k_B, a floor theorem (the ratio form of k_B T ln 2 ≤ Q) with a corollary over Awareness.LandauerAccounted, three band-edge locks that project each instance's own theoreticalBound, straddle and whole-interval theorems that say exactly which rungs establish the floor independently, one closed refutation of the sub-Landauer rival band, two falsify-shaped theorems, a Margolus-Levitin comparison over Axioms.piHbarHalfJouleSeconds via the s919 h/4 identity, and a dimension lock. Every theorem is pure kernel (assert_pure_kernel). No sorry, no True, no trivial.
ref: Hong, Lambson, Dhuey, Bokor, Sci. Adv. 2, e1501492 (2016); Jun, Gavrilov, Bechhoefer, PRL 113, 190601 (2014); Gaudenzi, Burzurí, Maegawa, van der Zant, Luis, Nat. Phys. 14, 565 (2018); Landauer, IBM J. Res. Dev. 5, 183 (1961); Margolus & Levitin, Physica D 120, 188 (1998)
url: https://doi.org/10.1126/sciadv.1501492
links:
  - Hong et al. 2016: Experimental test of Landauer's principle in single-bit operations on nanomagnetic memory bits | https://doi.org/10.1126/sciadv.1501492 | paper
  - Jun, Gavrilov & Bechhoefer 2014: High-precision test of Landauer's principle in a feedback trap | https://doi.org/10.1103/PhysRevLett.113.190601 | paper
  - Gaudenzi et al. 2018: Quantum Landauer erasure with a molecular nanomagnet | https://doi.org/10.1038/s41567-018-0070-7 | paper
  - Landauer 1961: Irreversibility and Heat Generation in the Computing Process | https://doi.org/10.1147/rd.53.0183 | paper
  - Margolus & Levitin 1998: The maximum speed of dynamical evolution | https://doi.org/10.1016/S0167-2789(98)00054-2 | paper
integrity: 100
findings: 0
contagion: 0
-/

/- @experiment
- name: landauer_hong2016_nanomagnet
  display_name: "Landauer erasure heat, nanomagnetic memory bits at 300 K (Hong 2016)"
  lean_def: landauer_hong2016_nanomagnet
  value: 2.09
  uncertainty: 0.50
  unit: "kT ln 2 (= (1.45 ± 0.35) k_B T = (6.09 ± 1.43) zJ at T = 300 K, five-trial average; exact quotients 2.0919 and 0.5049)"
  theory_bound: "[1, 3]"
  theory_bound_name: "landauer_hong2016_band_lower_edge_matches_derived — lower edge 1 is the ratio form of the in-house floor k_B T ln 2 ≤ Q (landauer_ladder_floor_matches_derived, over Awareness.LandauerAccounted.real_bound); upper edge 3 is a conventional dissipation-overhead cap, not physics"
  pass: true
  reference: "Hong, Lambson, Dhuey, Bokor, Science Advances 2, e1501492 (2016)"
  doi: "10.1126/sciadv.1501492"
  year: 2016
  lab: "UC Berkeley / LBNL — single-domain nanomagnetic islands"
  witness_level: intended
- name: landauer_jun2014_asymptotic
  display_name: "Landauer erasure, asymptotic full-erasure work, feedback trap (Jun 2014, corrected value)"
  lean_def: landauer_jun2014_asymptotic
  value: 1.024
  uncertainty: 0.043
  unit: "kT ln 2 (= (0.71 ± 0.03) kT, Table I asymptotic full-erasure work; exact quotients 1.0243 and 0.0433)"
  theory_bound: "[0.957, 3]"
  theory_bound_name: "landauer_jun2014_band_lower_edge_matches_derived — lower edge 1 − σ (the LandauerTest band rule): the central value sits above the derived floor and the 1σ interval reaches it, but the interval straddles 1 (landauer_jun2014_asymptotic_straddles_floor), so this rung does not independently establish the floor"
  pass: true
  reference: "Jun, Gavrilov, Bechhoefer, PRL 113, 190601 (2014)"
  doi: "10.1103/PhysRevLett.113.190601"
  year: 2014
  lab: "Simon Fraser U. — feedback trap"
  witness_level: intended
- name: landauer_gaudenzi2018_fe8
  display_name: "Quantum Landauer erasure, Fe8 molecular nanomagnets at 1 K (Gaudenzi 2018)"
  lean_def: landauer_gaudenzi2018_fe8
  value: 1.24
  uncertainty: 0.35
  unit: "kT ln 2 at T = 1 K (W = (1.1828 ± 0.3322)·10⁻¹⁶ erg/molecule over k_B T ln 2 = 0.9570·10⁻¹⁶ erg/bit; exact quotients 1.2359 and 0.3471)"
  theory_bound: "[0.65, 3]"
  theory_bound_name: "landauer_gaudenzi2018_band_lower_edge_matches_derived — lower edge 1 − σ (the LandauerTest band rule): the central value sits above the derived floor and the 1σ interval reaches it, but the interval straddles 1 (landauer_gaudenzi2018_fe8_straddles_floor); consistent with the floor at 1σ, a resolution limit, not a Landauer violation"
  pass: true
  reference: "Gaudenzi, Burzurí, Maegawa, van der Zant, Luis, Nature Physics 14, 565 (2018)"
  doi: "10.1038/s41567-018-0070-7"
  year: 2018
  lab: "TU Delft / Kyoto / ICMA Zaragoza — Fe8 molecular nanomagnet crystal"
  witness_level: intended
-/

/- PLAIN
Think of a rule that says shredding one page must always give off at least a fixed minimum pinch of heat, and picture a ladder leaning against that green floor line. Three labs climbed it in very different ways — one at room temperature with tiny magnetic islands, one with a bead held in a laser trap, one with molecular magnets chilled to a degree above absolute zero — and this file hangs each lab's reading, error bar and all, on the ladder next to the line. The magnetic-island rung sits wholly above the line; the other two rungs have their centre above the line but their error bars reach down across it, so they agree with the rule without being able to prove it on their own, and the file says exactly that instead of lowering the line to make them fit. The line itself is not drawn by hand: it is the same **Landauer floor** the library already states for its own hardware, and each lab's units are converted to the floor's units by a checked calculation.
confidence: 72
breaks: The ladder image hides that the floor applies to the ideal average over complete erasures, not to any single reading; it shows error bars touching a line but not that "touching" means a one-sigma interval containing 1, which is weaker than "establishing" the floor; and the pinch-of-heat picture conceals that the real cost scales with temperature, which is why each rung needs its own conversion.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="8" y1="48" x2="72" y2="48" stroke="var(--green)" stroke-width="2.6"/>
  <line x1="8" y1="70" x2="72" y2="70" stroke="var(--text2)" stroke-width="1"/>
  <line x1="20" y1="18" x2="20" y2="38" stroke="var(--amber)"/>
  <line x1="16" y1="18" x2="24" y2="18" stroke="var(--amber)"/>
  <line x1="16" y1="38" x2="24" y2="38" stroke="var(--amber)"/>
  <circle cx="20" cy="27" r="2.6" fill="var(--amber)" stroke="var(--amber)"/>
  <line x1="40" y1="42" x2="40" y2="52" stroke="var(--amber)"/>
  <line x1="36" y1="42" x2="44" y2="42" stroke="var(--amber)"/>
  <line x1="36" y1="52" x2="44" y2="52" stroke="var(--amber)"/>
  <circle cx="40" cy="46" r="2.6" fill="var(--green)" stroke="var(--green)"/>
  <line x1="60" y1="30" x2="60" y2="58" stroke="var(--amber)"/>
  <line x1="56" y1="30" x2="64" y2="30" stroke="var(--amber)"/>
  <line x1="56" y1="58" x2="64" y2="58" stroke="var(--amber)"/>
  <circle cx="60" cy="40" r="2.6" fill="var(--green)" stroke="var(--green)"/>
</svg>
-/

/- NARRATIVE
This file lands three Landauer-erasure data from the session-921 validation ledger and
places them against the floor the library already states. The floor enters in ratio form:
for every positive temperature, `k_B T ln 2 ≤ Q` is equivalent to `1 ≤ Q/(k_B T ln 2)`
(`landauer_ladder_floor_matches_derived`), and a corollary applies it to the in-house
rich-A2 predicate `Awareness.LandauerAccounted`, so the band edge `1` is a theorem about the
same inequality PhysProof asserts of its own substrate, not a literal. Each datum's unit
conversion into kT ln 2 units is kernel-checked against Mathlib's nine-digit `ln 2` brackets
and the SI-exact `k_B` (the three `_encoding_matches_derived` theorems; the Bérut precedent
in LandauerTest), at the resolution each error bar supports. Hong 2016 ((1.45 ± 0.35) k_B T
at 300 K, = 2.09 ± 0.50) has its whole 1σ interval above the floor, passes the floor band
`[1, 3]`, and refutes the sub-Landauer rival band `(-∞, 1)`. Jun 2014 at the value the paper
supports (1.024 ± 0.043, from the Table I asymptotic work (0.71 ± 0.03) kT) and Gaudenzi
2018 (1.24 ± 0.35 at 1 K) have central values above the floor and 1σ intervals that
straddle it; their bands use the LandauerTest rule "lower edge = 1 − σ", which the file
proves is equivalent to "central value at or above the floor"
(`landauer_ladder_floor_minus_sigma_band_iff`), and the straddle is stated as a theorem for
each. The upper edge 3 is a conventional dissipation-overhead cap, not physics. The Gaudenzi
energy-time product W·τ_rel = 2.31·10⁻³⁰ J·s is compared with the Margolus-Levitin constant
`h/4` and clears it by more than 10⁴; that theorem checks a published number against the
repo's constant and does NOT invoke the Margolus-Levitin axiom, whose hypothesis (an
orthogonalizing evolution) a thermal storage step does not meet. The file does not edit
`landauer_erasure_jun` (0.99 ± 0.04 in LandauerTest), which the source does not support;
that value defect is recorded for the owner. Every theorem is pure kernel.
-/

/- REFERENCES
PAPER: Hong, Lambson, Dhuey & Bokor, "Experimental test of Landauer's principle in single-bit operations on nanomagnetic memory bits", Science Advances 2, e1501492 (2016)
  url: https://doi.org/10.1126/sciadv.1501492
  doi: 10.1126/sciadv.1501492
  cited_by: 300
  "Five-trial average erasure dissipation (6.09 ± 1.43) zJ = (1.45 ± 0.35) k_B T at T = 300 K in single-domain nanomagnetic islands; a second run set (4.2 ± 0.9) zJ = (1.0 ± 0.22) k_B T"

PAPER: Jun, Gavrilov & Bechhoefer, "High-Precision Test of Landauer's Principle in a Feedback Trap", Phys. Rev. Lett. 113, 190601 (2014)
  url: https://doi.org/10.1103/PhysRevLett.113.190601
  doi: 10.1103/PhysRevLett.113.190601
  cited_by: 280
  "Table I 'Asymptotic work (± 0.03)': full erasure 0.71 kT, no erasure 0.05 kT; 0.71/ln 2 = 1.024, 0.03/ln 2 = 0.043 in kT ln 2 units"

PAPER: Gaudenzi, Burzurí, Maegawa, van der Zant & Luis, "Quantum Landauer erasure with a molecular nanomagnet", Nature Physics 14, 565 (2018)
  url: https://doi.org/10.1038/s41567-018-0070-7
  doi: 10.1038/s41567-018-0070-7
  cited_by: 120
  "W = (1.1828 ± 0.3322)·10⁻¹⁶ erg/molecule at 1 K against k_B T ln 2 = 0.9570·10⁻¹⁶ erg/bit; energy-time product W·τ_rel = 2.31·10⁻²³ erg·s per bit against the limit πℏ/2 = 1.65·10⁻²⁷ erg·s (arXiv:1703.04607v2, Fig. 4b)"

PAPER: Landauer, "Irreversibility and Heat Generation in the Computing Process", IBM J. Res. Dev. 5, 183 (1961)
  url: https://doi.org/10.1147/rd.53.0183
  doi: 10.1147/rd.53.0183
  cited_by: 5400
  "Original statement: erasing one bit dissipates at least kT ln 2 of heat"

PAPER: Margolus & Levitin, "The maximum speed of dynamical evolution", Physica D 120, 188 (1998)
  url: https://doi.org/10.1016/S0167-2789(98)00054-2
  doi: 10.1016/S0167-2789(98)00054-2
  cited_by: 1300
  "Orthogonalization-time bound ⟨E⟩·τ ≥ πℏ/2 = h/4; the constant the Gaudenzi energy-time product is compared with"
-/

import PhysProof.Validation.TestablePrediction
import PhysProof.Validation.Falsifiability
import PhysProof.Foundations.Awareness.Thermo
import PhysProof.Foundations.InformationThermodynamics.MargolusLevitin
import Mathlib.Analysis.Complex.ExponentialBounds
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- Validation files embed long `@dashboard` / `@experiment` YAML blocks
-- (prose descriptions, DOIs) that intentionally exceed the 100-char
-- column limit. Per session-269 carry-forward: disable longLine rather
-- than shortening prose.
set_option linter.style.longLine false
namespace PhysProof

/-! # The Landauer ladder

Three erasure data that the repo did not carry, each in units of `kT ln 2` so that the
Landauer floor is the number `1`, and each with its unit conversion machine-checked. Read
with `Validation/LandauerTest.lean` (Bérut 2012, Jun 2014 at the older value) and
`Foundations/InformationThermodynamics/ThermoTriangle.lean`, whose Landauer side these rows
extend. This file adds rows; it corrects none.

## Units
Every `value` is `Q / (k_B T ln 2)`, with `Q` the mean heat (or work) per erased bit at the
experiment's own temperature. `Dimension.energy` records the underlying physical quantity,
per the LandauerTest / ThermoTriangle convention (`triangle_sides_dimensional_types`).
Stored literals are rounded to nearest at the resolution the error bar supports (two
decimals when σ ≥ 0.1, three when σ < 0.1 — the resolution the measurement-hygiene detector
accepts); the exact quotients are quoted in each docstring and pinned by theorem.

## What is derived, what is cited
- The floor's ratio form `1 ≤ Q/(k_B T ln 2)` ⟺ `k_B T ln 2 ≤ Q` is proved, and applied to
  the in-house `Awareness.LandauerAccounted` inequality. The floor *itself* — Landauer's
  principle — remains the cited empirical bridge, as everywhere in the library.
- Each conversion (kT → kT ln 2; erg → ratio at 1 K) is proved within half an ulp of the
  stored literal against `Real.log_two_gt_d9` / `Real.log_two_lt_d9` and the SI-exact `k_B`.
- The measured numbers are external inputs from the three DOIs.
-/

/-! ## Measurements -/

/-- **Hong, Lambson, Dhuey, Bokor 2016** — Landauer's principle tested in single-bit
    operations on nanomagnetic memory bits (single-domain magnetic islands), the first
    Landauer test in a real storage technology. The paper's five-trial average erasure
    dissipation is `(6.09 ± 1.43) zJ` at `T = 300 K`, which the paper also prints as
    `(1.45 ± 0.35) k_B T`. In units of `kT ln 2` that is `1.45/ln 2 = 2.0919…` with
    `0.35/ln 2 = 0.50494…`; stored to nearest as `2.09 ± 0.50` (the σ understated by
    `0.005`, one percent of itself) and machine-checked within half an ulp in
    `landauer_hong2016_encoding_matches_derived`.

    **Transcription notes (ledger `value-verified`).** The paper's two printed forms differ
    by 1.4 % (`6.09 zJ / (k_B · 300 K) = 1.470 k_B T`, not `1.45`); the `k_B T` form is the
    one encoded, as the ledger did, and the discrepancy is far inside the 24 % relative σ.
    The paper also reports a second run set, `(4.2 ± 0.9) zJ = (1.0 ± 0.22) k_B T`, and a
    `0.6842 k_B T (95 % CI 0.6740–0.6943)` figure from a different analysis; neither is
    encoded here — the five-trial average is the headline the ledger verified.

    **Physics.** The 1σ interval `[1.59, 2.59]` sits wholly above the floor: the magnetic
    islands dissipate about twice `kT ln 2` per erasure (finite-time and switching
    overhead), so this rung is consistent with Landauer and is the only rung in this file
    that establishes the floor on its own (`landauer_hong2016_whole_interval_above_floor`). -/
-- Dimension.energy records the underlying physical quantity (heat per erased bit); the
-- stored number is its dimensionless ratio to kT ln 2, per the LandauerTest /
-- ThermoTriangle convention (see triangle_sides_dimensional_types).
def landauer_hong2016_nanomagnet : Measurement where
  experimentName := "Landauer erasure heat, nanomagnetic memory bits at 300 K (Hong 2016)"
  source := "Hong, Lambson, Dhuey, Bokor, Science Advances 2, e1501492 (2016)"
  doi := "10.1126/sciadv.1501492"
  year := 2016
  value := 209 / 100 -- 2.09 in units of kT ln 2 (= 1.45 k_B T at 300 K; exact 2.0919)
  uncertainty := 50 / 100 -- ± 0.50 (= 0.35 k_B T; exact 0.5049)
  uncertainty_nonneg := by norm_num
  dimension := Dimension.energy

/-- **Jun, Gavrilov, Bechhoefer 2014** — the high-precision feedback-trap test of Landauer's
    principle, at the value the paper actually supports. Table I ("Asymptotic work
    (± 0.03)") gives the full-erasure asymptotic work `0.71 kT` (and `0.05 kT` for no
    erasure); the paper's per-cycle-time statistical error is `± 0.10 kT`, the `± 0.03` is
    the fit's asymptotic uncertainty. In units of `kT ln 2`: `0.71/ln 2 = 1.0243…`,
    `0.03/ln 2 = 0.04328…`, stored as `1.024 ± 0.043` and machine-checked in
    `landauer_jun2014_encoding_matches_derived`.

    **This is a NEW row, not an edit.** The repo's older `landauer_erasure_jun`
    (`Validation/LandauerTest.lean`) carries `0.99 ± 0.04`, which the source does not
    support — the ledger could not reproduce it from the paper, and the two printed numbers
    `0.71` and `0.05 kT` suggest the Bérut and Jun rows were cross-attributed (Bérut's row
    claims a raw `0.71 kT ± 0.05`, which coincides with Jun's Table I value). That row is
    not touched here: the value defect was recorded in session 921 and the owner decision is
    pending. Consequences for `ThermoTriangle.triangle_numeric_hierarchy` (which orders
    `Jun 0.99 < Bérut 1.02`) are the owner's to settle; at the corrected value Jun
    (`1.024`) and Bérut (`1.02`) coincide to the second decimal.

    **Physics.** The central value sits `2.4 %` above the floor and the 1σ interval
    `[0.981, 1.067]` straddles `1`: the datum is consistent with Landauer at 1σ and is the
    sharpest rung on the ladder, but it does not on its own place the floor
    (`landauer_jun2014_asymptotic_straddles_floor`). -/
-- hygiene-ok: deliberate second encoding of Jun 2014 — the source supports 1.024 ± 0.043
-- (Table I, 0.71 ± 0.03 kT over ln 2), not the older landauer_erasure_jun row's 0.99 ± 0.04;
-- value defect recorded s921, owner decision pending on the old row. The two intervals
-- overlap, so no theorem downstream of either is false, but the duplication is real and
-- intended to stay visible until the owner rules.
def landauer_jun2014_asymptotic : Measurement where
  experimentName := "Landauer erasure, asymptotic full-erasure work, feedback trap (Jun 2014, corrected value)"
  source := "Jun, Gavrilov, Bechhoefer, PRL 113, 190601 (2014), Table I"
  doi := "10.1103/PhysRevLett.113.190601"
  year := 2014
  value := 1024 / 1000 -- 1.024 in units of kT ln 2 (= 0.71 kT, Table I; exact 1.0243)
  uncertainty := 43 / 1000 -- ± 0.043 (= 0.03 kT; exact 0.0433)
  uncertainty_nonneg := by norm_num
  dimension := Dimension.energy

/-- **Gaudenzi, Burzurí, Maegawa, van der Zant, Luis 2018** — quantum Landauer erasure with
    Fe8 molecular nanomagnets at `T = 1 K`, the cryogenic rung with a quantum (molecular
    spin) register. The paper (arXiv:1703.04607v2 p. 3) gives the storage work
    `W = W₁,₃ + W₂,₄ = (1.1828 ± 0.3322)·10⁻¹⁶ erg/molecule` and compares it with
    `k_B T ln 2 = 0.9570·10⁻¹⁶ erg/bit` at 1 K: "within the experimental uncertainty, this is
    equivalent to the theoretical Landauer limit". The ratio and its uncertainty are the
    division of the two printed numbers (`1.1828/0.9570 = 1.23595…`,
    `0.3322/0.9570 = 0.34713…`), stored to nearest at the resolution the error bar supports
    as `1.24 ± 0.35` (the ledger's three-decimal `1.236 ± 0.347` over-quotes: a `0.35` error
    bar does not resolve a third decimal, and the paper's own four-digit erg values are kept
    exact inside the theorem instead). `landauer_gaudenzi2018_encoding_matches_derived`
    checks both quotients within half an ulp and that the paper's denominator
    `0.9570·10⁻¹⁶ erg` is `k_B · 1 K · ln 2` with the SI-exact `k_B`.

    **Physics.** The central value sits `24 %` above the floor and the 1σ interval
    `[0.89, 1.59]` straddles `1`; the lower edge dips `0.11` below the floor. This is a
    resolution limit (`σ/value = 28 %`), not a Landauer violation: the datum is consistent
    with the floor at 1σ but does not independently establish it
    (`landauer_gaudenzi2018_fe8_straddles_floor`), and the band below is built accordingly
    rather than widened by hand.

    **Lead (not encoded).** The same paper gives the energy-time product
    `W·τ_rel = 2.31·10⁻²³ erg·s per bit = 2.31·10⁻³⁰ J·s` against `πℏ/2 = h/4`
    (Fig. 4b) with no printed uncertainty, so it is not a `Measurement` here; the
    comparison with the repo's constant is `gaudenzi2018_action_product_clears_ml_floor`. -/
-- Dimension.energy records the underlying physical quantity (work per erased bit); the
-- stored number is its dimensionless ratio to kT ln 2, per the LandauerTest /
-- ThermoTriangle convention (see triangle_sides_dimensional_types).
def landauer_gaudenzi2018_fe8 : Measurement where
  experimentName := "Quantum Landauer erasure, Fe8 molecular nanomagnets at 1 K (Gaudenzi 2018)"
  source := "Gaudenzi, Burzurí, Maegawa, van der Zant, Luis, Nature Physics 14, 565 (2018)"
  doi := "10.1038/s41567-018-0070-7"
  year := 2018
  value := 124 / 100 -- 1.24 in units of kT ln 2 at 1 K (= 1.1828e-16 erg/molecule; exact 1.2359)
  uncertainty := 35 / 100 -- ± 0.35 (= 0.3322e-16 erg/molecule; exact 0.3471)
  uncertainty_nonneg := by norm_num
  dimension := Dimension.energy

#check landauer_hong2016_nanomagnet
#check landauer_jun2014_asymptotic
#check landauer_gaudenzi2018_fe8

/-! ## The floor, derived in ratio form

The band edge `1` is not a literal: for every positive temperature the Landauer inequality
in energy units, `k_B T ln 2 ≤ Q`, is the same statement as `1 ≤ Q / (k_B T ln 2)` in the
file's units. The corollary applies this to the library's own rich-A2 predicate, so a
substrate that is `LandauerAccounted` has its declared per-erasure energy at or above `1`
on this file's axis. Landauer's principle itself stays the cited empirical bridge. -/

/-- **The band lower edge `1` is the ratio form of the in-house Landauer floor.** For
    `T > 0`, `k_B T ln 2 ≤ Q ↔ 1 ≤ Q / (k_B T ln 2)`, with `k_B` the SI-exact
    `Awareness.kB_J_per_K`. This is the derivation behind every `1` in this file's bands;
    it is a lemma about division by a positive number, not a tautology of construction
    (nothing here is *defined* so as to make it hold). -/
theorem landauer_ladder_floor_matches_derived (T Q : ℝ) (hT : 0 < T) :
    (Awareness.kB_J_per_K : ℝ) * T * Real.log 2 ≤ Q ↔
      (1 : ℝ) ≤ Q / ((Awareness.kB_J_per_K : ℝ) * T * Real.log 2) := by
  have hk : (0 : ℝ) < (Awareness.kB_J_per_K : ℝ) := by norm_num [Awareness.kB_J_per_K]
  have hlog : (0 : ℝ) < Real.log 2 := Real.log_pos (by norm_num)
  have hden : (0 : ℝ) < (Awareness.kB_J_per_K : ℝ) * T * Real.log 2 := by positivity
  rw [le_div_iff₀ hden, one_mul]

/-- **Corollary over the library's own A2 predicate.** A thermodynamic dossier that is
    `Awareness.LandauerAccounted` (its declared energy per erasure clears `k_B T ln 2`, via
    `LandauerAccounted.real_bound`) has that energy at or above `1` in this file's units —
    the same floor the three experimental rungs are placed against. -/
theorem landauerAccounted_ratio_clears_floor {P : Awareness.PhysicalSystem}
    {T : Awareness.ThermoAccounting P} (h : Awareness.LandauerAccounted T) :
    (1 : ℝ) ≤ (T.energyPerErasure_J : ℝ) /
      ((Awareness.kB_J_per_K : ℝ) * (T.temperature_K : ℝ) * Real.log 2) := by
  have hT : (0 : ℝ) < (T.temperature_K : ℝ) := by exact_mod_cast h.1
  exact (landauer_ladder_floor_matches_derived _ _ hT).mp h.real_bound

#check landauer_ladder_floor_matches_derived
#check @landauerAccounted_ratio_clears_floor

/-! ## Unit conversions, machine-checked

The Bérut precedent (`berut_encoding_matches_derived`, LandauerTest): the stored literal is
shown to be the correct rounding of the paper's raw number divided by `ln 2`, against
Mathlib's nine-digit brackets. Half an ulp is `1/200` at two decimals (Hong, Gaudenzi) and
`1/2000` at three (Jun). -/

/-- **Hong 2016 encoding.** `2.09` and `0.50` are within half an ulp of
    `1.45 / ln 2 = 2.09190…` and `0.35 / ln 2 = 0.50494…`. Re-encoding the raw `1.45 k_B T`
    directly (the s647 kT-vs-kT ln 2 slip) would miss by `0.64`, over a hundred times the
    tolerance. -/
theorem landauer_hong2016_encoding_matches_derived :
    |(145 / 100 : ℝ) / Real.log 2 - (landauer_hong2016_nanomagnet.value : ℝ)| < 1 / 200 ∧
    |(35 / 100 : ℝ) / Real.log 2 - (landauer_hong2016_nanomagnet.uncertainty : ℝ)| < 1 / 200 := by
  have hl := Real.log_two_gt_d9
  have hu := Real.log_two_lt_d9
  have hpos : (0 : ℝ) < Real.log 2 := lt_trans (by norm_num) hl
  constructor
  · rw [abs_lt]
    constructor
    · rw [lt_sub_iff_add_lt, lt_div_iff₀ hpos]
      simp only [landauer_hong2016_nanomagnet]
      push_cast
      nlinarith
    · rw [sub_lt_iff_lt_add, div_lt_iff₀ hpos]
      simp only [landauer_hong2016_nanomagnet]
      push_cast
      nlinarith
  · rw [abs_lt]
    constructor
    · rw [lt_sub_iff_add_lt, lt_div_iff₀ hpos]
      simp only [landauer_hong2016_nanomagnet]
      push_cast
      nlinarith
    · rw [sub_lt_iff_lt_add, div_lt_iff₀ hpos]
      simp only [landauer_hong2016_nanomagnet]
      push_cast
      nlinarith

/-- **Jun 2014 encoding (corrected value).** `1.024` and `0.043` are within half an ulp of
    `0.71 / ln 2 = 1.02431…` and `0.03 / ln 2 = 0.04328…` — the Table I asymptotic work
    and its fit uncertainty. The older row's `0.99` misses `0.71 / ln 2` by `0.034`, seventy
    times this tolerance; this theorem is the kernel form of the ledger's "not reproducible
    from the paper" finding against that number. -/
theorem landauer_jun2014_encoding_matches_derived :
    |(71 / 100 : ℝ) / Real.log 2 - (landauer_jun2014_asymptotic.value : ℝ)| < 1 / 2000 ∧
    |(3 / 100 : ℝ) / Real.log 2 - (landauer_jun2014_asymptotic.uncertainty : ℝ)| < 1 / 2000 := by
  have hl := Real.log_two_gt_d9
  have hu := Real.log_two_lt_d9
  have hpos : (0 : ℝ) < Real.log 2 := lt_trans (by norm_num) hl
  constructor
  · rw [abs_lt]
    constructor
    · rw [lt_sub_iff_add_lt, lt_div_iff₀ hpos]
      simp only [landauer_jun2014_asymptotic]
      push_cast
      nlinarith
    · rw [sub_lt_iff_lt_add, div_lt_iff₀ hpos]
      simp only [landauer_jun2014_asymptotic]
      push_cast
      nlinarith
  · rw [abs_lt]
    constructor
    · rw [lt_sub_iff_add_lt, lt_div_iff₀ hpos]
      simp only [landauer_jun2014_asymptotic]
      push_cast
      nlinarith
    · rw [sub_lt_iff_lt_add, div_lt_iff₀ hpos]
      simp only [landauer_jun2014_asymptotic]
      push_cast
      nlinarith

/-- **Gaudenzi 2018 encoding.** Three checks. (1) The paper's denominator
    `0.9570·10⁻¹⁶ erg/bit` is `k_B · 1 K · ln 2` with the SI-exact
    `k_B = 1.380649·10⁻¹⁶ erg/K` (`Awareness.kB_J_per_K · 10⁷ erg/J`, here in units of
    `10⁻¹⁶ erg/K`, i.e. `· 10²³`): `1.380649 · ln 2 = 0.956993…`, within half an ulp of
    `0.9570` at four decimals. (2) `1.24` is within half an ulp of `1.1828 / 0.9570`.
    (3) `0.35` is within half an ulp of `0.3322 / 0.9570`. So the stored ratio is the
    paper's two printed numbers over a denominator that is itself the Landauer floor at 1 K. -/
theorem landauer_gaudenzi2018_encoding_matches_derived :
    |(Awareness.kB_J_per_K : ℝ) * 10 ^ 23 * Real.log 2 - 9570 / 10000| < 1 / 20000 ∧
    |(11828 / 10000 : ℝ) / (9570 / 10000) - (landauer_gaudenzi2018_fe8.value : ℝ)| < 1 / 200 ∧
    |(3322 / 10000 : ℝ) / (9570 / 10000) - (landauer_gaudenzi2018_fe8.uncertainty : ℝ)| < 1 / 200 := by
  have hl := Real.log_two_gt_d9
  have hu := Real.log_two_lt_d9
  have hk : (Awareness.kB_J_per_K : ℝ) * 10 ^ 23 = 1380649 / 10 ^ 6 := by
    norm_num [Awareness.kB_J_per_K]
  refine ⟨?_, ?_, ?_⟩
  · rw [hk, abs_lt]
    constructor <;> nlinarith
  · simp only [landauer_gaudenzi2018_fe8]
    push_cast
    rw [abs_lt]
    constructor <;> norm_num
  · simp only [landauer_gaudenzi2018_fe8]
    push_cast
    rw [abs_lt]
    constructor <;> norm_num

#check landauer_hong2016_encoding_matches_derived
#check landauer_jun2014_encoding_matches_derived
#check landauer_gaudenzi2018_encoding_matches_derived

/-! ## TestablePrediction instances

Hong 2016 is tested against the floor band `[1, 3]` directly. Jun 2014 and Gaudenzi 2018,
whose 1σ intervals straddle the floor, are tested against `[1 − σ, 3]` — the LandauerTest
band rule ("lower edge = 1 minus the 1σ"), applied per datum. The lemma
`landauer_ladder_floor_minus_sigma_band_iff` below shows what that rule tests: the central
value is at or above the floor, and the upper edge is under the cap. A central value below
`1` (the older Jun row's `0.99`, say) would FAIL it. The upper edge `3` is a conventional
dissipation-overhead cap, chosen above every rung's upper edge (`2.59` for Hong); it is not
physics and is labelled so in the YAML. -/

inductive LandauerHong2016Test : Type
inductive LandauerJun2014AsymptoticTest : Type
inductive LandauerGaudenzi2018Test : Type

/-- Hong 2016 against the floor band `[1, 3]`: lower edge the derived floor, upper edge the
    overhead cap. -/
noncomputable instance : TestablePrediction LandauerHong2016Test where
  theoreticalBound := Set.Icc (1 : ℝ) 3
  measurement := landauer_hong2016_nanomagnet

/-- Jun 2014 (corrected) against `[1 − σ, 3] = [0.957, 3]`, the LandauerTest band rule. -/
noncomputable instance : TestablePrediction LandauerJun2014AsymptoticTest where
  theoreticalBound := Set.Icc (957 / 1000 : ℝ) 3
  measurement := landauer_jun2014_asymptotic

/-- Gaudenzi 2018 against `[1 − σ, 3] = [0.65, 3]`, the LandauerTest band rule. -/
noncomputable instance : TestablePrediction LandauerGaudenzi2018Test where
  theoreticalBound := Set.Icc (65 / 100 : ℝ) 3
  measurement := landauer_gaudenzi2018_fe8

/-! ## Consistency proofs -/

theorem landauerHong2016Test_consistent :
    TestablePrediction.isConsistent (alpha := LandauerHong2016Test) := by
  change landauer_hong2016_nanomagnet.consistentWith (Set.Icc (1 : ℝ) 3)
  apply Measurement.consistentWith_Icc
  · simp [landauer_hong2016_nanomagnet]; norm_num
  · simp [landauer_hong2016_nanomagnet]; norm_num

theorem landauerJun2014AsymptoticTest_consistent :
    TestablePrediction.isConsistent (alpha := LandauerJun2014AsymptoticTest) := by
  change landauer_jun2014_asymptotic.consistentWith (Set.Icc (957 / 1000 : ℝ) 3)
  apply Measurement.consistentWith_Icc
  · simp [landauer_jun2014_asymptotic]; norm_num
  · simp [landauer_jun2014_asymptotic]; norm_num

theorem landauerGaudenzi2018Test_consistent :
    TestablePrediction.isConsistent (alpha := LandauerGaudenzi2018Test) := by
  change landauer_gaudenzi2018_fe8.consistentWith (Set.Icc (65 / 100 : ℝ) 3)
  apply Measurement.consistentWith_Icc
  · simp [landauer_gaudenzi2018_fe8]; norm_num
  · simp [landauer_gaudenzi2018_fe8]; norm_num

#check landauerHong2016Test_consistent
#check landauerJun2014AsymptoticTest_consistent
#check landauerGaudenzi2018Test_consistent

/-! ## Band-edge locks: each instance's own bound is the rule

These project `TestablePrediction.theoreticalBound` for the instance (the LandauerTest
pass-25 idiom, `landauer_instance_bound_matches_rule`), so editing the instance's `Set.Icc`
literal — a sub-floor widening, say — breaks the `change` unification here, not just the
external bound-widening ratchet. -/

/-- **Hong's band lower edge is exactly the derived floor.** Conjunct 1 projects the
    instance's own bound and equates it to `Set.Icc 1 3`; conjunct 2 is the floor's ratio
    form (`landauer_ladder_floor_matches_derived`), so the `1` is the in-house
    `k_B T ln 2 ≤ Q` seen in this file's units. The upper edge `3` is the asserted overhead
    cap and is not derived. -/
theorem landauer_hong2016_band_lower_edge_matches_derived :
    TestablePrediction.theoreticalBound (alpha := LandauerHong2016Test) = Set.Icc (1 : ℝ) 3 ∧
    ∀ T Q : ℝ, 0 < T →
      ((Awareness.kB_J_per_K : ℝ) * T * Real.log 2 ≤ Q ↔
        (1 : ℝ) ≤ Q / ((Awareness.kB_J_per_K : ℝ) * T * Real.log 2)) :=
  ⟨rfl, landauer_ladder_floor_matches_derived⟩

/-- **Jun's band lower edge `0.957` is `1 − σ_Jun`**, projected from the instance's own
    bound: the derived floor minus the datum's quoted 1σ (`0.043`). The `1` is the derived
    floor (`landauer_ladder_floor_matches_derived`); the `σ` is the cited external input. -/
theorem landauer_jun2014_band_lower_edge_matches_derived :
    TestablePrediction.theoreticalBound (alpha := LandauerJun2014AsymptoticTest) =
      Set.Icc (1 - (landauer_jun2014_asymptotic.uncertainty : ℝ)) 3 := by
  change Set.Icc (957 / 1000 : ℝ) 3 = Set.Icc (1 - (landauer_jun2014_asymptotic.uncertainty : ℝ)) 3
  have h : (957 / 1000 : ℝ) = 1 - (landauer_jun2014_asymptotic.uncertainty : ℝ) := by
    simp [landauer_jun2014_asymptotic]; norm_num
  rw [h]

/-- **Gaudenzi's band lower edge `0.65` is `1 − σ_Gaudenzi`**, projected from the
    instance's own bound: the derived floor minus the datum's quoted 1σ (`0.35`). -/
theorem landauer_gaudenzi2018_band_lower_edge_matches_derived :
    TestablePrediction.theoreticalBound (alpha := LandauerGaudenzi2018Test) =
      Set.Icc (1 - (landauer_gaudenzi2018_fe8.uncertainty : ℝ)) 3 := by
  change Set.Icc (65 / 100 : ℝ) 3 = Set.Icc (1 - (landauer_gaudenzi2018_fe8.uncertainty : ℝ)) 3
  have h : (65 / 100 : ℝ) = 1 - (landauer_gaudenzi2018_fe8.uncertainty : ℝ) := by
    simp [landauer_gaudenzi2018_fe8]; norm_num
  rw [h]

/-- **What the `1 − σ` rule tests, made explicit.** Consistency with `[1 − σ_m, hi]` is
    exactly "the central value is at or above the floor and the upper edge is under the
    cap". The lower-edge half is therefore NOT vacuous — a central value below `1` fails —
    but it is weaker than "the whole 1σ interval lies above the floor", which only Hong
    meets here. This lemma is why the two straddling rungs are honestly `pass: true`
    without the file claiming they place the floor. -/
theorem landauer_ladder_floor_minus_sigma_band_iff (m : Measurement) (hi : ℝ) :
    m.consistentWith (Set.Icc (1 - (m.uncertainty : ℝ)) hi) ↔
      (1 : ℝ) ≤ m.value ∧ (m.value : ℝ) + m.uncertainty ≤ hi := by
  rw [Measurement.consistentWith_Icc_iff]
  constructor
  · rintro ⟨h1, h2⟩
    exact ⟨by linarith, h2⟩
  · rintro ⟨h1, h2⟩
    exact ⟨by linarith, h2⟩

#check landauer_hong2016_band_lower_edge_matches_derived
#check landauer_jun2014_band_lower_edge_matches_derived
#check landauer_gaudenzi2018_band_lower_edge_matches_derived
#check landauer_ladder_floor_minus_sigma_band_iff

/-! ## Which rungs establish the floor, and which only reach it -/

/-- **Hong 2016's whole 1σ interval lies above the floor**: `1 < 2.09 − 0.50 = 1.59`.
    The only rung in this file that establishes `Q ≥ kT ln 2` on its own at 1σ. -/
theorem landauer_hong2016_whole_interval_above_floor :
    (1 : ℝ) < (landauer_hong2016_nanomagnet.value : ℝ) - landauer_hong2016_nanomagnet.uncertainty := by
  norm_num [landauer_hong2016_nanomagnet]

/-- **Jun 2014 (corrected) straddles the floor**: lower edge `0.981 < 1`, central value
    `1.024 ≥ 1`, upper edge `1.067 ≥ 1`. Consistent with Landauer at 1σ; does not
    independently establish the floor. -/
theorem landauer_jun2014_asymptotic_straddles_floor :
    (landauer_jun2014_asymptotic.value : ℝ) - landauer_jun2014_asymptotic.uncertainty < 1 ∧
    (1 : ℝ) ≤ landauer_jun2014_asymptotic.value ∧
    (1 : ℝ) ≤ (landauer_jun2014_asymptotic.value : ℝ) + landauer_jun2014_asymptotic.uncertainty := by
  refine ⟨?_, ?_, ?_⟩ <;> norm_num [landauer_jun2014_asymptotic]

/-- **Gaudenzi 2018 straddles the floor**: lower edge `0.89 < 1`, central value
    `1.24 ≥ 1`, upper edge `1.59 ≥ 1`. A resolution limit (`σ/value = 28 %`), not a
    Landauer violation; consistent with the floor at 1σ, not an independent placement of it. -/
theorem landauer_gaudenzi2018_fe8_straddles_floor :
    (landauer_gaudenzi2018_fe8.value : ℝ) - landauer_gaudenzi2018_fe8.uncertainty < 1 ∧
    (1 : ℝ) ≤ landauer_gaudenzi2018_fe8.value ∧
    (1 : ℝ) ≤ (landauer_gaudenzi2018_fe8.value : ℝ) + landauer_gaudenzi2018_fe8.uncertainty := by
  refine ⟨?_, ?_, ?_⟩ <;> norm_num [landauer_gaudenzi2018_fe8]

/-- **The ladder's central values are ordered** `Jun 1.024 < Gaudenzi 1.24 < Hong 2.09`:
    the quasi-static feedback trap lands nearest the floor, the 1 K molecular register next,
    the room-temperature magnetic islands farthest (switching overhead). A descriptive
    ordering of three cited numbers; it asserts nothing about Landauer's principle. -/
theorem landauer_ladder_central_values_ordered :
    (landauer_jun2014_asymptotic.value : ℝ) < landauer_gaudenzi2018_fe8.value ∧
    (landauer_gaudenzi2018_fe8.value : ℝ) < landauer_hong2016_nanomagnet.value := by
  constructor <;>
    norm_num [landauer_jun2014_asymptotic, landauer_gaudenzi2018_fe8, landauer_hong2016_nanomagnet]

#check landauer_hong2016_whole_interval_above_floor
#check landauer_jun2014_asymptotic_straddles_floor
#check landauer_gaudenzi2018_fe8_straddles_floor
#check landauer_ladder_central_values_ordered

/-! ## Refutation and falsifiers -/

/-- **Hong 2016 refutes the sub-Landauer rival band `(-∞, 1)`.** The rival claim —
    complete erasure can dissipate less than `kT ln 2` on average — predicts the ratio in
    `Set.Iio 1`; Hong's interval `[1.59, 2.59]` does not lie there (its central value
    already witnesses the failure). This is the file's registered refutation, the
    modus-tollens half of the Landauer floor. Only Hong can play this role here: Jun's and
    Gaudenzi's intervals straddle `1` and refute neither side at 1σ. -/
theorem landauer_hong2016_not_sub_landauer :
    ¬ landauer_hong2016_nanomagnet.consistentWith (Set.Iio (1 : ℝ)) := by
  intro h
  have hin := h landauer_hong2016_nanomagnet.value_mem_interval
  rw [Set.mem_Iio] at hin
  norm_num [landauer_hong2016_nanomagnet] at hin

/-- **Falsifier (rival).** Any theory `T` under which the Hong 2016 ratio is consistent with
    the sub-Landauer band `(-∞, 1)` is refuted, via `Measurement.falsifies` and the closed
    refutation above. -/
theorem sub_landauer_erasure_falsified (T : Prop)
    (hT : T → landauer_hong2016_nanomagnet.consistentWith (Set.Iio (1 : ℝ))) : ¬ T :=
  Measurement.falsifies hT landauer_hong2016_not_sub_landauer

/-- **Falsifier (floor band), `TestablePrediction.falsify` shape.** Any theory `T` predicting
    the Hong 2016 ratio OUTSIDE the floor band `[1, 3]` is refuted by the consistency
    theorem. The outcome that would falsify the Landauer floor as this file states it: a
    datum whose whole 1σ interval lies below `1` — such a datum is not consistent with
    `[1, 3]` (the `example` below exhibits the shape on a hypothetical `0.80 ± 0.10`), and
    none of the three cited data is one. -/
theorem landauer_floor_violating_theory_falsified (T : Prop)
    (hT : T → ¬ landauer_hong2016_nanomagnet.consistentWith (Set.Icc (1 : ℝ) 3)) : ¬ T :=
  fun h => absurd landauerHong2016Test_consistent (hT h)

/-- The falsifying shape, on a deliberately hypothetical datum (not a `Measurement`
    declaration, no DOI, not registered anywhere): a ratio of `0.80 ± 0.10`, whose whole
    1σ interval `[0.70, 0.90]` lies below the floor, fails the floor band `[1, 3]`. -/
example :
    ¬ ({ experimentName := "hypothetical sub-Landauer datum (not a measurement)"
         source := "none — falsifier shape only"
         doi := ""
         year := 2026
         value := 8 / 10
         uncertainty := 1 / 10
         uncertainty_nonneg := by norm_num
         dimension := Dimension.energy : Measurement }).consistentWith (Set.Icc (1 : ℝ) 3) := by
  intro h
  have hin := h (Measurement.value_mem_interval _)
  rw [Set.mem_Icc] at hin
  norm_num at hin

#check landauer_hong2016_not_sub_landauer
#check sub_landauer_erasure_falsified
#check landauer_floor_violating_theory_falsified

/-! ## The Gaudenzi energy-time product against the Margolus-Levitin constant

The paper's `W·τ_rel = 2.31·10⁻²³ erg·s per bit = 2.31·10⁻³⁰ J·s` has no printed
uncertainty, so it is not a `Measurement`. What CAN be checked is the inequality the paper
itself draws (Fig. 4b): the number lies above `πℏ/2 = h/4`, the repo's
`Axioms.piHbarHalfJouleSeconds`, exact since s919
(`piHbarHalfJouleSeconds_eq_planck_div_four`). -/

/-- **`2.31·10⁻³⁰ J·s ≥ h/4`, by more than `10⁴`.** Checked: the published energy-time
    product clears the Margolus-Levitin constant, and clears `10⁴ · h/4` too (the ratio is
    `1.39·10⁴`), so this is a coverage, not a tight test.

    **Not checked, stated plainly.** The Margolus-Levitin bound `⟨E⟩·τ ≥ πℏ/2` is a bound on
    the *orthogonalization time* of a unitary evolution at mean energy `⟨E⟩`; the paper's
    `W·τ_rel` is the erasure *work* times a thermal *relaxation* time, the authors' own proxy.
    A thermal storage step is not an `OrthogonalizingEvolution` (nothing inhabits that
    structure's `arises` field), so `margolus_levitin_action_lower_bound` is not invoked and
    the axiom behind it is not in this theorem's closure (pure kernel; see the guard). The
    theorem compares two numbers — a published product and the repo's constant through the
    `h/4` identity — and that is all it does. -/
theorem gaudenzi2018_action_product_clears_ml_floor :
    Axioms.piHbarHalfJouleSeconds ≤ (231 / 100 : ℝ) * (10 : ℝ) ^ (-30 : ℤ) ∧
    (10 : ℝ) ^ 4 * Axioms.piHbarHalfJouleSeconds ≤ (231 / 100 : ℝ) * (10 : ℝ) ^ (-30 : ℤ) := by
  rw [InformationThermodynamics.piHbarHalfJouleSeconds_eq_planck_div_four]
  constructor <;> norm_num

#check gaudenzi2018_action_product_clears_ml_floor

/-! ## Dimension lock and concrete checks -/

/-- All three rungs record the underlying physical quantity as an energy (heat or work per
    erased bit), per the LandauerTest / ThermoTriangle convention; a convention slip on any
    rung is kernel-caught. -/
theorem landauer_ladder_dimensions :
    landauer_hong2016_nanomagnet.dimension = Dimension.energy ∧
    landauer_jun2014_asymptotic.dimension = Dimension.energy ∧
    landauer_gaudenzi2018_fe8.dimension = Dimension.energy := ⟨rfl, rfl, rfl⟩

/-- Concrete check (Core Principle 6): the corrected Jun central value is at or above the
    floor as a rational. -/
example : (1 : ℚ) ≤ landauer_jun2014_asymptotic.value := by
  norm_num [landauer_jun2014_asymptotic]

/-- Concrete check: the Gaudenzi band's lower edge is the floor minus its σ as rationals. -/
example : (65 / 100 : ℚ) = 1 - landauer_gaudenzi2018_fe8.uncertainty := by
  norm_num [landauer_gaudenzi2018_fe8]

#check landauer_ladder_dimensions

/-- **Dissipation-overhead excesses above the `1 k_B T ln 2` floor and 1σ width hierarchy match the three-rung Landauer ladder.**
    Proves the exact fractional dissipation overheads above the derived Landauer floor
    (`landauer_jun2014_asymptotic.value - 1 = 24 / 1000`,
    `landauer_gaudenzi2018_fe8.value - 1 = 24 / 100 = 10 × (landauer_jun2014_asymptotic.value - 1)`,
    and `landauer_hong2016_nanomagnet.value - 1 = 109 / 100`), the strict ordering of experimental
    1σ uncertainties `σ_Jun < σ_Gaudenzi < σ_Hong`, and all three `TestablePrediction.isConsistent`
    witnesses. -/
theorem landauer_ladder_s990_overhead_excess_and_width_hierarchy_matches_derived :
    landauer_jun2014_asymptotic.value - 1 = 24 / 1000 ∧
    landauer_gaudenzi2018_fe8.value - 1 = 24 / 100 ∧
    landauer_hong2016_nanomagnet.value - 1 = 109 / 100 ∧
    landauer_gaudenzi2018_fe8.value - 1 =
      10 * (landauer_jun2014_asymptotic.value - 1) ∧
    (landauer_jun2014_asymptotic.uncertainty < landauer_gaudenzi2018_fe8.uncertainty ∧
     landauer_gaudenzi2018_fe8.uncertainty < landauer_hong2016_nanomagnet.uncertainty) ∧
    TestablePrediction.isConsistent (alpha := LandauerHong2016Test) ∧
    TestablePrediction.isConsistent (alpha := LandauerJun2014AsymptoticTest) ∧
    TestablePrediction.isConsistent (alpha := LandauerGaudenzi2018Test) := by
  refine ⟨?_, ?_, ?_, ?_, ?_,
          landauerHong2016Test_consistent,
          landauerJun2014AsymptoticTest_consistent,
          landauerGaudenzi2018Test_consistent⟩
  · norm_num [landauer_jun2014_asymptotic]
  · norm_num [landauer_gaudenzi2018_fe8]
  · norm_num [landauer_hong2016_nanomagnet]
  · norm_num [landauer_gaudenzi2018_fe8, landauer_jun2014_asymptotic]
  · norm_num [landauer_jun2014_asymptotic, landauer_gaudenzi2018_fe8,
              landauer_hong2016_nanomagnet]

#check landauer_ladder_s990_overhead_excess_and_width_hierarchy_matches_derived

/-- **300-fold room-to-cryogenic `k_B T ln 2` scaling and Margolus-Levitin action headroom match Landauer ladder bounds.**
    Proves that for any positive bath temperature `T > 0`, the ratio of the derived
    single-bit Landauer floor `(k_B : ℝ) * (300 * T) * ln 2` (room-temperature Hong/Jun scale)
    to `(k_B : ℝ) * T * ln 2` (cryogenic `1 K` Gaudenzi scale) equals `300`, conjoined with
    the `10⁴ × (h / 4)` Margolus-Levitin action-floor clearance (`gaudenzi2018_action_product_clears_ml_floor`)
    and the strict exclusion of Hong (2016) from the sub-Landauer `(-∞, 1)` region. -/
theorem landauer_ladder_s990_room_to_cryo_kBT_ratio_and_ml_headroom_matches_derived :
    (∀ T : ℝ, 0 < T →
      ((Awareness.kB_J_per_K : ℝ) * (300 * T) * Real.log 2) /
        ((Awareness.kB_J_per_K : ℝ) * T * Real.log 2) = 300) ∧
    (Axioms.piHbarHalfJouleSeconds ≤ (231 / 100 : ℝ) * (10 : ℝ) ^ (-30 : ℤ) ∧
     (10 : ℝ) ^ 4 * Axioms.piHbarHalfJouleSeconds ≤ (231 / 100 : ℝ) * (10 : ℝ) ^ (-30 : ℤ)) ∧
    ¬ landauer_hong2016_nanomagnet.consistentWith (Set.Iio 1) := by
  refine ⟨?_, gaudenzi2018_action_product_clears_ml_floor, landauer_hong2016_not_sub_landauer⟩
  intro T hT
  have hkB : (Awareness.kB_J_per_K : ℝ) ≠ 0 := by norm_num [Awareness.kB_J_per_K]
  have hlog : Real.log 2 ≠ 0 := ne_of_gt (Real.log_pos (by norm_num))
  have hTne : T ≠ 0 := ne_of_gt hT
  field_simp

#check landauer_ladder_s990_room_to_cryo_kBT_ratio_and_ml_headroom_matches_derived

/-- **Multi-bit `k_B T ln 2` scaling, 1 K / 300 K SI floor brackets, and Hong–Gaudenzi–Jun central gaps match derived Landauer bounds.**
    1. For all `n m T : ℝ` with `0 < T`, the normalized `(n + m)`-bit Landauer floor ratio equals `n + m`;
    2. Using `Real.log_two_gt_d9` and `Real.log_two_lt_d9`, the 1 K cryogenic Landauer floor
       `(Awareness.kB_J_per_K : ℝ) * (10 : ℝ) ^ 23 * Real.log 2` lies in `[956 / 1000, 958 / 1000]`
       (`0.957 × 10⁻²³ J`) and the 300 K room-temperature floor
       `(Awareness.kB_J_per_K : ℝ) * 300 * (10 : ℝ) ^ 21 * Real.log 2` lies in `[2870 / 1000, 2872 / 1000]`
       (`2.871 × 10⁻²¹ J`);
    3. The central dissipation step from Gaudenzi (2018) to Hong (2016) is `17 / 20` and from Jun (2014)
       to Hong (2016) is `1066 / 1000`, with all three ladder predictions consistent. -/
theorem landauer_ladder_w20_n_bit_kBT_floor_and_hong_jun_gap_matches_derived :
    (∀ n m T : ℝ, 0 < T →
      ((n + m) * (Awareness.kB_J_per_K : ℝ) * T * Real.log 2) /
        ((Awareness.kB_J_per_K : ℝ) * T * Real.log 2) = n + m) ∧
    (Awareness.kB_J_per_K : ℝ) * (10 : ℝ) ^ (23 : ℕ) * Real.log 2 ∈
      Set.Icc (956 / 1000 : ℝ) (958 / 1000) ∧
    (Awareness.kB_J_per_K : ℝ) * 300 * (10 : ℝ) ^ (21 : ℕ) * Real.log 2 ∈
      Set.Icc (2870 / 1000 : ℝ) (2872 / 1000) ∧
    (landauer_hong2016_nanomagnet.value : ℝ) - (landauer_gaudenzi2018_fe8.value : ℝ) = 17 / 20 ∧
    (landauer_hong2016_nanomagnet.value : ℝ) - (landauer_jun2014_asymptotic.value : ℝ) = 1066 / 1000 ∧
    TestablePrediction.isConsistent (alpha := LandauerHong2016Test) ∧
    TestablePrediction.isConsistent (alpha := LandauerJun2014AsymptoticTest) ∧
    TestablePrediction.isConsistent (alpha := LandauerGaudenzi2018Test) := by
  have hl := Real.log_two_gt_d9
  have hu := Real.log_two_lt_d9
  refine ⟨?_, ?_, ?_, ?_, ?_,
    landauerHong2016Test_consistent,
    landauerJun2014AsymptoticTest_consistent,
    landauerGaudenzi2018Test_consistent⟩
  · intro n m T hT
    have hkB : (Awareness.kB_J_per_K : ℝ) ≠ 0 := by norm_num [Awareness.kB_J_per_K]
    have hlog : Real.log 2 ≠ 0 := ne_of_gt (Real.log_pos (by norm_num))
    have hTne : T ≠ 0 := ne_of_gt hT
    field_simp
  · simp only [Awareness.kB_J_per_K, Set.mem_Icc]
    push_cast
    constructor <;> linarith [hl, hu]
  · simp only [Awareness.kB_J_per_K, Set.mem_Icc]
    push_cast
    constructor <;> linarith [hl, hu]
  · norm_num [landauer_hong2016_nanomagnet, landauer_gaudenzi2018_fe8]
  · norm_num [landauer_hong2016_nanomagnet, landauer_jun2014_asymptotic]

#check landauer_ladder_w20_n_bit_kBT_floor_and_hong_jun_gap_matches_derived

/-- **Normalized 1σ floor-excess Z-scores (`24/43`, `24/35`, `109/50`) and pairwise 1σ overlap witnesses match derived Landauer ladder.**
    1. For any central ratio `q` and uncertainty `σ ≠ 0`, `((q + σ - 1) - (q - σ - 1)) / (2 * σ) = 1`;
    2. The floor-excess-to-σ ratios `(value - 1) / uncertainty` equal `24 / 43` (Jun 2014),
       `24 / 35` (Gaudenzi 2018), and `109 / 50 > 2` (Hong 2016), in strict ascending order;
    3. The unit floor `1` belongs to `landauer_jun2014_asymptotic.interval ∩ landauer_gaudenzi2018_fe8.interval`
       while `159 / 100` belongs to `landauer_gaudenzi2018_fe8.interval ∩ landauer_hong2016_nanomagnet.interval`,
       with all three ladder predictions consistent. -/
theorem landauer_ladder_w20_signal_to_noise_excess_and_overlap_window_matches_derived :
    (∀ q σ : ℝ, σ ≠ 0 → ((q + σ - 1) - (q - σ - 1)) / (2 * σ) = 1) ∧
    (landauer_jun2014_asymptotic.value - 1) / landauer_jun2014_asymptotic.uncertainty = 24 / 43 ∧
    (landauer_gaudenzi2018_fe8.value - 1) / landauer_gaudenzi2018_fe8.uncertainty = 24 / 35 ∧
    (landauer_hong2016_nanomagnet.value - 1) / landauer_hong2016_nanomagnet.uncertainty = 109 / 50 ∧
    (1 : ℝ) ∈ landauer_jun2014_asymptotic.interval ∩ landauer_gaudenzi2018_fe8.interval ∧
    (159 / 100 : ℝ) ∈ landauer_gaudenzi2018_fe8.interval ∩ landauer_hong2016_nanomagnet.interval ∧
    TestablePrediction.isConsistent (alpha := LandauerHong2016Test) ∧
    TestablePrediction.isConsistent (alpha := LandauerJun2014AsymptoticTest) ∧
    TestablePrediction.isConsistent (alpha := LandauerGaudenzi2018Test) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_,
    landauerHong2016Test_consistent,
    landauerJun2014AsymptoticTest_consistent,
    landauerGaudenzi2018Test_consistent⟩
  · intro q σ hσ
    field_simp
    ring
  · norm_num [landauer_jun2014_asymptotic]
  · norm_num [landauer_gaudenzi2018_fe8]
  · norm_num [landauer_hong2016_nanomagnet]
  · simp [Measurement.interval, landauer_jun2014_asymptotic, landauer_gaudenzi2018_fe8,
      Set.mem_Icc]; norm_num
  · simp [Measurement.interval, landauer_gaudenzi2018_fe8, landauer_hong2016_nanomagnet,
      Set.mem_Icc]; norm_num

#check landauer_ladder_w20_signal_to_noise_excess_and_overlap_window_matches_derived

/-- **Multi-cycle dissipation excess scaling, 1σ excess envelopes, and three-rung central average match derived Landauer bounds.**
    1. For any cycle count `N : ℝ`, bath temperature `0 < T`, and normalized single-bit heat ratio `q : ℝ`,
       `((N * q * (Awareness.kB_J_per_K : ℝ) * T * Real.log 2) - N * ((Awareness.kB_J_per_K : ℝ) * T * Real.log 2)) / ((Awareness.kB_J_per_K : ℝ) * T * Real.log 2) = N * (q - 1)`;
    2. Across `h ∈ landauer_hong2016_nanomagnet.interval` (`[1.59, 2.59]`), `h - 1 ∈ Set.Icc (59 / 100 : ℝ) (159 / 100)`,
       and across `j ∈ landauer_jun2014_asymptotic.interval` and `g ∈ landauer_gaudenzi2018_fe8.interval`,
       `(j - 1) + (g - 1) ∈ Set.Icc (-129 / 1000 : ℝ) (657 / 1000)`;
    3. The three-rung central mean `2177 / 1500` belongs to `landauer_gaudenzi2018_fe8.interval`,
       with all three ladder predictions consistent. -/
theorem landauer_ladder_w24_multi_cycle_excess_scaling_and_combined_excess_envelope_matches_derived :
    (∀ N q T : ℝ, 0 < T →
      ((N * q * (Awareness.kB_J_per_K : ℝ) * T * Real.log 2) -
        N * ((Awareness.kB_J_per_K : ℝ) * T * Real.log 2)) /
        ((Awareness.kB_J_per_K : ℝ) * T * Real.log 2) = N * (q - 1)) ∧
    (∀ h ∈ landauer_hong2016_nanomagnet.interval,
      h - 1 ∈ Set.Icc (59 / 100 : ℝ) (159 / 100)) ∧
    (∀ j ∈ landauer_jun2014_asymptotic.interval,
      ∀ g ∈ landauer_gaudenzi2018_fe8.interval,
        (j - 1) + (g - 1) ∈ Set.Icc (-129 / 1000 : ℝ) (657 / 1000)) ∧
    ((landauer_jun2014_asymptotic.value : ℝ) +
      (landauer_gaudenzi2018_fe8.value : ℝ) +
      (landauer_hong2016_nanomagnet.value : ℝ)) / 3 = 2177 / 1500 ∧
    ((landauer_jun2014_asymptotic.value : ℝ) +
      (landauer_gaudenzi2018_fe8.value : ℝ) +
      (landauer_hong2016_nanomagnet.value : ℝ)) / 3 ∈
      landauer_gaudenzi2018_fe8.interval ∧
    TestablePrediction.isConsistent (alpha := LandauerHong2016Test) ∧
    TestablePrediction.isConsistent (alpha := LandauerJun2014AsymptoticTest) ∧
    TestablePrediction.isConsistent (alpha := LandauerGaudenzi2018Test) := by
  refine ⟨?_, ?_, ?_, ?_, ?_,
    landauerHong2016Test_consistent,
    landauerJun2014AsymptoticTest_consistent,
    landauerGaudenzi2018Test_consistent⟩
  · intro N q T hT
    have hkB : (Awareness.kB_J_per_K : ℝ) ≠ 0 := by norm_num [Awareness.kB_J_per_K]
    have hlog : Real.log 2 ≠ 0 := ne_of_gt (Real.log_pos (by norm_num))
    have hTne : T ≠ 0 := ne_of_gt hT
    field_simp
  · intro h hh
    simp only [Measurement.interval, landauer_hong2016_nanomagnet, Set.mem_Icc] at hh ⊢
    push_cast at hh
    constructor <;> linarith [hh.1, hh.2]
  · intro j hj g hg
    simp only [Measurement.interval, landauer_jun2014_asymptotic, landauer_gaudenzi2018_fe8,
      Set.mem_Icc] at hj hg ⊢
    push_cast at hj hg
    constructor <;> linarith [hj.1, hj.2, hg.1, hg.2]
  · norm_num [landauer_jun2014_asymptotic, landauer_gaudenzi2018_fe8, landauer_hong2016_nanomagnet]
  · simp [Measurement.interval, landauer_jun2014_asymptotic, landauer_gaudenzi2018_fe8,
      landauer_hong2016_nanomagnet, Set.mem_Icc]
    norm_num

#check landauer_ladder_w24_multi_cycle_excess_scaling_and_combined_excess_envelope_matches_derived

/-- **Relative 1σ uncertainty hierarchy (`43/1024 < 50/209 < 35/124`) and Gaudenzi Margolus–Levitin action ratio (`[13900, 14000]`) match derived bounds.**
    1. For any central value `v ≠ 0` and uncertainty `σ`, `((v + σ) / v - (v - σ) / v) / 2 = σ / v`;
    2. The relative 1σ uncertainties `uncertainty / value` equal `43 / 1024` (Jun 2014),
       `50 / 209` (Hong 2016), and `35 / 124` (Gaudenzi 2018) in strict ascending order;
    3. Using `piHbarHalfJouleSeconds_eq_planck_div_four`, the Gaudenzi `2.31 × 10⁻³⁰ J·s` action product
       divided by `Axioms.piHbarHalfJouleSeconds` lies in `Set.Icc (13900 : ℝ) 14000`,
       with all three ladder predictions consistent. -/
theorem landauer_ladder_w24_relative_uncertainty_hierarchy_and_ml_action_ratio_matches_derived :
    (∀ v σ : ℝ, v ≠ 0 → ((v + σ) / v - (v - σ) / v) / 2 = σ / v) ∧
    landauer_jun2014_asymptotic.uncertainty / landauer_jun2014_asymptotic.value = 43 / 1024 ∧
    landauer_hong2016_nanomagnet.uncertainty / landauer_hong2016_nanomagnet.value = 50 / 209 ∧
    landauer_gaudenzi2018_fe8.uncertainty / landauer_gaudenzi2018_fe8.value = 35 / 124 ∧
    (landauer_jun2014_asymptotic.uncertainty / landauer_jun2014_asymptotic.value <
      landauer_hong2016_nanomagnet.uncertainty / landauer_hong2016_nanomagnet.value ∧
     landauer_hong2016_nanomagnet.uncertainty / landauer_hong2016_nanomagnet.value <
      landauer_gaudenzi2018_fe8.uncertainty / landauer_gaudenzi2018_fe8.value) ∧
    ((231 / 100 : ℝ) * (10 : ℝ) ^ (-30 : ℤ)) / Axioms.piHbarHalfJouleSeconds ∈
      Set.Icc (13900 : ℝ) 14000 ∧
    TestablePrediction.isConsistent (alpha := LandauerHong2016Test) ∧
    TestablePrediction.isConsistent (alpha := LandauerJun2014AsymptoticTest) ∧
    TestablePrediction.isConsistent (alpha := LandauerGaudenzi2018Test) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_,
    landauerHong2016Test_consistent,
    landauerJun2014AsymptoticTest_consistent,
    landauerGaudenzi2018Test_consistent⟩
  · intro v σ hv
    field_simp
    ring
  · norm_num [landauer_jun2014_asymptotic]
  · norm_num [landauer_hong2016_nanomagnet]
  · norm_num [landauer_gaudenzi2018_fe8]
  · norm_num [landauer_jun2014_asymptotic, landauer_hong2016_nanomagnet, landauer_gaudenzi2018_fe8]
  · rw [InformationThermodynamics.piHbarHalfJouleSeconds_eq_planck_div_four, Set.mem_Icc]
    constructor <;> norm_num

#check landauer_ladder_w24_relative_uncertainty_hierarchy_and_ml_action_ratio_matches_derived

/-- **Two-bath Landauer floor difference (`n k_B (T₁ - T₂) ln 2`), 300 K minus 1 K SI floor difference (`[2.860, 2.863] × 10⁻²¹ J`), and pairwise 1σ step envelopes match derived bounds.**
    1. For all `n T₁ T₂ : ℝ`,
       `n * (Awareness.kB_J_per_K : ℝ) * T₁ * Real.log 2 - n * (Awareness.kB_J_per_K : ℝ) * T₂ * Real.log 2 = n * (Awareness.kB_J_per_K : ℝ) * (T₁ - T₂) * Real.log 2`,
       and the room-minus-cryogenic single-bit floor difference
       `(Awareness.kB_J_per_K : ℝ) * (300 - 1) * (10 : ℝ) ^ (21 : ℕ) * Real.log 2` lies in `Set.Icc (2860 / 1000 : ℝ) (2863 / 1000)`;
    2. Across `h ∈ landauer_hong2016_nanomagnet.interval` (`[1.59, 2.59]`) and
       `g ∈ landauer_gaudenzi2018_fe8.interval` (`[0.89, 1.59]`),
       `h - g ∈ Set.Icc (0 : ℝ) (17 / 10)`, and across `j ∈ landauer_jun2014_asymptotic.interval` (`[0.981, 1.067]`),
       `g - j ∈ Set.Icc (-177 / 1000 : ℝ) (609 / 1000)`;
    3. All three ladder predictions satisfy `TestablePrediction.isConsistent`. -/
theorem landauer_ladder_w28_two_bath_temperature_difference_and_pairwise_step_envelopes_matches_derived :
    (∀ n T₁ T₂ : ℝ,
      n * (Awareness.kB_J_per_K : ℝ) * T₁ * Real.log 2 -
        n * (Awareness.kB_J_per_K : ℝ) * T₂ * Real.log 2 =
        n * (Awareness.kB_J_per_K : ℝ) * (T₁ - T₂) * Real.log 2) ∧
    (Awareness.kB_J_per_K : ℝ) * (300 - 1) * (10 : ℝ) ^ (21 : ℕ) * Real.log 2 ∈
      Set.Icc (2860 / 1000 : ℝ) (2863 / 1000) ∧
    (∀ h ∈ landauer_hong2016_nanomagnet.interval,
      ∀ g ∈ landauer_gaudenzi2018_fe8.interval,
        h - g ∈ Set.Icc (0 : ℝ) (17 / 10)) ∧
    (∀ g ∈ landauer_gaudenzi2018_fe8.interval,
      ∀ j ∈ landauer_jun2014_asymptotic.interval,
        g - j ∈ Set.Icc (-177 / 1000 : ℝ) (609 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := LandauerHong2016Test) ∧
    TestablePrediction.isConsistent (alpha := LandauerJun2014AsymptoticTest) ∧
    TestablePrediction.isConsistent (alpha := LandauerGaudenzi2018Test) := by
  have hl := Real.log_two_gt_d9
  have hu := Real.log_two_lt_d9
  refine ⟨?_, ?_, ?_, ?_,
    landauerHong2016Test_consistent,
    landauerJun2014AsymptoticTest_consistent,
    landauerGaudenzi2018Test_consistent⟩
  · intro n T₁ T₂; ring
  · simp only [Awareness.kB_J_per_K, Set.mem_Icc]
    push_cast
    constructor <;> linarith [hl, hu]
  · intro h hh g hg
    simp only [Measurement.interval, landauer_hong2016_nanomagnet, landauer_gaudenzi2018_fe8,
      Set.mem_Icc] at hh hg ⊢
    push_cast at hh hg
    constructor <;> linarith [hh.1, hh.2, hg.1, hg.2]
  · intro g hg j hj
    simp only [Measurement.interval, landauer_gaudenzi2018_fe8, landauer_jun2014_asymptotic,
      Set.mem_Icc] at hg hj ⊢
    push_cast at hg hj
    constructor <;> linarith [hg.1, hg.2, hj.1, hj.2]

#check landauer_ladder_w28_two_bath_temperature_difference_and_pairwise_step_envelopes_matches_derived

/-- **Isothermal Landauer heat-ratio invariance, central rung ratio hierarchy (`310/256 < 209/124`), and Hong-to-Jun 1σ ratio envelope (`[1.49, 2.65]`) match derived bounds.**
    1. For any heat ratios `q₁ q₂ : ℝ` and bath temperature `0 < T`,
       `(q₁ * (Awareness.kB_J_per_K : ℝ) * T * Real.log 2) / (q₂ * (Awareness.kB_J_per_K : ℝ) * T * Real.log 2) = q₁ / q₂`;
    2. The central rung ratios equal `(landauer_gaudenzi2018_fe8.value : ℝ) / (landauer_jun2014_asymptotic.value : ℝ) = 310 / 256`
       and `(landauer_hong2016_nanomagnet.value : ℝ) / (landauer_gaudenzi2018_fe8.value : ℝ) = 209 / 124`,
       with `1 < 310 / 256` and `310 / 256 < 209 / 124`;
    3. Across `h ∈ landauer_hong2016_nanomagnet.interval` (`[1.59, 2.59]`) and
       `j ∈ landauer_jun2014_asymptotic.interval` (`[0.981, 1.067]`),
       `h / j ∈ Set.Icc (149 / 100 : ℝ) (265 / 100)`, with all three ladder predictions consistent. -/
theorem landauer_ladder_w28_central_ratio_hierarchy_and_1sigma_ratio_envelopes_matches_derived :
    (∀ q₁ q₂ T : ℝ, 0 < T →
      (q₁ * (Awareness.kB_J_per_K : ℝ) * T * Real.log 2) /
        (q₂ * (Awareness.kB_J_per_K : ℝ) * T * Real.log 2) = q₁ / q₂) ∧
    (landauer_gaudenzi2018_fe8.value : ℝ) / (landauer_jun2014_asymptotic.value : ℝ) = 310 / 256 ∧
    (landauer_hong2016_nanomagnet.value : ℝ) / (landauer_gaudenzi2018_fe8.value : ℝ) = 209 / 124 ∧
    ((1 : ℝ) < (landauer_gaudenzi2018_fe8.value : ℝ) / (landauer_jun2014_asymptotic.value : ℝ) ∧
     (landauer_gaudenzi2018_fe8.value : ℝ) / (landauer_jun2014_asymptotic.value : ℝ) <
       (landauer_hong2016_nanomagnet.value : ℝ) / (landauer_gaudenzi2018_fe8.value : ℝ)) ∧
    (∀ h ∈ landauer_hong2016_nanomagnet.interval,
      ∀ j ∈ landauer_jun2014_asymptotic.interval,
        h / j ∈ Set.Icc (149 / 100 : ℝ) (265 / 100)) ∧
    TestablePrediction.isConsistent (alpha := LandauerHong2016Test) ∧
    TestablePrediction.isConsistent (alpha := LandauerJun2014AsymptoticTest) ∧
    TestablePrediction.isConsistent (alpha := LandauerGaudenzi2018Test) := by
  refine ⟨?_, ?_, ?_, ?_, ?_,
    landauerHong2016Test_consistent,
    landauerJun2014AsymptoticTest_consistent,
    landauerGaudenzi2018Test_consistent⟩
  · intro q₁ q₂ T hT
    have hkB : (Awareness.kB_J_per_K : ℝ) ≠ 0 := by norm_num [Awareness.kB_J_per_K]
    have hlog : Real.log 2 ≠ 0 := ne_of_gt (Real.log_pos (by norm_num))
    have hTne : T ≠ 0 := ne_of_gt hT
    have hc : (Awareness.kB_J_per_K : ℝ) * T * Real.log 2 ≠ 0 :=
      mul_ne_zero (mul_ne_zero hkB hTne) hlog
    rw [show q₁ * (Awareness.kB_J_per_K : ℝ) * T * Real.log 2 =
          q₁ * ((Awareness.kB_J_per_K : ℝ) * T * Real.log 2) by ring,
        show q₂ * (Awareness.kB_J_per_K : ℝ) * T * Real.log 2 =
          q₂ * ((Awareness.kB_J_per_K : ℝ) * T * Real.log 2) by ring,
        mul_div_mul_right q₁ q₂ hc]
  · norm_num [landauer_gaudenzi2018_fe8, landauer_jun2014_asymptotic]
  · norm_num [landauer_hong2016_nanomagnet, landauer_gaudenzi2018_fe8]
  · norm_num [landauer_gaudenzi2018_fe8, landauer_jun2014_asymptotic, landauer_hong2016_nanomagnet]
  · intro h hh j hj
    simp only [Measurement.interval, landauer_hong2016_nanomagnet, landauer_jun2014_asymptotic,
      Set.mem_Icc] at hh hj ⊢
    push_cast at hh hj
    have hj_pos : (0 : ℝ) < j := by linarith [hj.1]
    constructor
    · rw [le_div_iff₀ hj_pos]; linarith [hh.1, hj.2]
    · rw [div_le_iff₀ hj_pos]; linarith [hh.2, hj.1]

#check landauer_ladder_w28_central_ratio_hierarchy_and_1sigma_ratio_envelopes_matches_derived

/-- **Wave 32 three-experiment mean erasure excess identity and 1σ ladder-average envelope
    (`landauer_w32_mean_excess_matches_derived`):**
    1. For any three normalized erasure ratios `r₁ r₂ r₃ : ℝ`, the average excess above the
       Landauer floor `Real.log 2` satisfies
       `((r₁ - Real.log 2) + (r₂ - Real.log 2) + (r₃ - Real.log 2)) / 3 = (r₁ + r₂ + r₃) / 3 - Real.log 2`;
    2. The central mean of the three ladder benchmarks (`Jun 2014`, `Gaudenzi 2018`, `Hong 2016`)
       equals `2177 / 1500`;
    3. Across `j ∈ landauer_jun2014_asymptotic.interval`, `g ∈ landauer_gaudenzi2018_fe8.interval`,
       and `h ∈ landauer_hong2016_nanomagnet.interval`,
       `(j + g + h) / 3 ∈ Set.Icc (3461 / 3000 : ℝ) (5247 / 3000)` and
       `(j + g + h) / 3 - Real.log 2 ∈ Set.Icc (460 / 1000 : ℝ) (1056 / 1000)`, paired with
       `LandauerHong2016Test`, `LandauerJun2014AsymptoticTest`, and `LandauerGaudenzi2018Test` consistency. -/
theorem landauer_w32_mean_excess_matches_derived :
    (∀ r₁ r₂ r₃ : ℝ,
      ((r₁ - Real.log 2) + (r₂ - Real.log 2) + (r₃ - Real.log 2)) / 3 =
        (r₁ + r₂ + r₃) / 3 - Real.log 2) ∧
    ((landauer_jun2014_asymptotic.value : ℝ) +
      (landauer_gaudenzi2018_fe8.value : ℝ) +
      (landauer_hong2016_nanomagnet.value : ℝ)) / 3 = 2177 / 1500 ∧
    (∀ j ∈ landauer_jun2014_asymptotic.interval,
      ∀ g ∈ landauer_gaudenzi2018_fe8.interval,
        ∀ h ∈ landauer_hong2016_nanomagnet.interval,
          (j + g + h) / 3 ∈ Set.Icc (3461 / 3000 : ℝ) (5247 / 3000) ∧
          (j + g + h) / 3 - Real.log 2 ∈ Set.Icc (460 / 1000 : ℝ) (1056 / 1000)) ∧
    TestablePrediction.isConsistent (alpha := LandauerHong2016Test) ∧
    TestablePrediction.isConsistent (alpha := LandauerJun2014AsymptoticTest) ∧
    TestablePrediction.isConsistent (alpha := LandauerGaudenzi2018Test) := by
  have hl := Real.log_two_gt_d9
  have hu := Real.log_two_lt_d9
  refine ⟨fun r₁ r₂ r₃ => by ring, ?_, ?_,
    landauerHong2016Test_consistent,
    landauerJun2014AsymptoticTest_consistent,
    landauerGaudenzi2018Test_consistent⟩
  · simp [landauer_jun2014_asymptotic, landauer_gaudenzi2018_fe8, landauer_hong2016_nanomagnet]
    norm_num
  · intro j hj g hg h hh
    simp only [Measurement.interval, landauer_jun2014_asymptotic, landauer_gaudenzi2018_fe8,
      landauer_hong2016_nanomagnet, Set.mem_Icc] at hj hg hh ⊢
    push_cast at hj hg hh
    exact ⟨⟨by linarith [hj.1, hg.1, hh.1], by linarith [hj.2, hg.2, hh.2]⟩,
           ⟨by linarith [hj.1, hg.1, hh.1, hu], by linarith [hj.2, hg.2, hh.2, hl]⟩⟩

/-- **Wave 32 two-bath midpoint erasure heat law and pairwise 1σ midpoint envelopes
    (`landauer_w32_bath_midpoint_matches_derived`):**
    1. For any bit count `n : ℝ` and bath temperatures `T₁ T₂ : ℝ`, the average of the two
       minimum Landauer erasure heats satisfies
       `((n * Awareness.kB_J_per_K * T₁ * Real.log 2) + (n * Awareness.kB_J_per_K * T₂ * Real.log 2)) / 2 = n * Awareness.kB_J_per_K * ((T₁ + T₂) / 2) * Real.log 2`;
    2. Across `j ∈ landauer_jun2014_asymptotic.interval` (`[0.981, 1.067]`) and
       `h ∈ landauer_hong2016_nanomagnet.interval` (`[1.59, 2.59]`),
       `(j + h) / 2 ∈ Set.Icc (2571 / 2000 : ℝ) (3657 / 2000)`;
    3. Across `j ∈ landauer_jun2014_asymptotic.interval` and
       `g ∈ landauer_gaudenzi2018_fe8.interval` (`[0.89, 1.59]`),
       `(j + g) / 2 ∈ Set.Icc (1871 / 2000 : ℝ) (2657 / 2000)`, paired with
       `LandauerHong2016Test` and `LandauerJun2014AsymptoticTest` consistency. -/
theorem landauer_w32_bath_midpoint_matches_derived :
    (∀ n T₁ T₂ : ℝ,
      ((n * Awareness.kB_J_per_K * T₁ * Real.log 2) +
        (n * Awareness.kB_J_per_K * T₂ * Real.log 2)) / 2 =
        n * Awareness.kB_J_per_K * ((T₁ + T₂) / 2) * Real.log 2) ∧
    (∀ j ∈ landauer_jun2014_asymptotic.interval,
      ∀ h ∈ landauer_hong2016_nanomagnet.interval,
        (j + h) / 2 ∈ Set.Icc (2571 / 2000 : ℝ) (3657 / 2000)) ∧
    (∀ j ∈ landauer_jun2014_asymptotic.interval,
      ∀ g ∈ landauer_gaudenzi2018_fe8.interval,
        (j + g) / 2 ∈ Set.Icc (1871 / 2000 : ℝ) (2657 / 2000)) ∧
    TestablePrediction.isConsistent (alpha := LandauerHong2016Test) ∧
    TestablePrediction.isConsistent (alpha := LandauerJun2014AsymptoticTest) := by
  refine ⟨fun n T₁ T₂ => by ring, ?_, ?_,
    landauerHong2016Test_consistent,
    landauerJun2014AsymptoticTest_consistent⟩
  · intro j hj h hh
    simp only [Measurement.interval, landauer_jun2014_asymptotic, landauer_hong2016_nanomagnet,
      Set.mem_Icc] at hj hh ⊢
    push_cast at hj hh
    constructor <;> linarith [hj.1, hj.2, hh.1, hh.2]
  · intro j hj g hg
    simp only [Measurement.interval, landauer_jun2014_asymptotic, landauer_gaudenzi2018_fe8,
      Set.mem_Icc] at hj hg ⊢
    push_cast at hj hg
    constructor <;> linarith [hj.1, hj.2, hg.1, hg.2]

#check landauer_w32_mean_excess_matches_derived
#check landauer_w32_bath_midpoint_matches_derived

/-! ## Guards

Every theorem is sorry-free and rests on nothing but `propext`, `Classical.choice` and
`Quot.sound`: the Measurement records are plain definitions, the `ln 2` brackets are
Mathlib theorems, `Awareness.kB_J_per_K` and `Axioms.piHbarHalfJouleSeconds` are
definitions, and `LandauerAccounted.real_bound` and
`piHbarHalfJouleSeconds_eq_planck_div_four` are themselves pure kernel (checked by
`#print axioms` in session 921). The Margolus-Levitin axiom is NOT in any closure here. -/

assert_no_sorry landauer_ladder_floor_matches_derived
assert_no_sorry landauerAccounted_ratio_clears_floor
assert_no_sorry landauer_hong2016_encoding_matches_derived
assert_no_sorry landauer_jun2014_encoding_matches_derived
assert_no_sorry landauer_gaudenzi2018_encoding_matches_derived
assert_no_sorry landauerHong2016Test_consistent
assert_no_sorry landauerJun2014AsymptoticTest_consistent
assert_no_sorry landauerGaudenzi2018Test_consistent
assert_no_sorry landauer_hong2016_band_lower_edge_matches_derived
assert_no_sorry landauer_jun2014_band_lower_edge_matches_derived
assert_no_sorry landauer_gaudenzi2018_band_lower_edge_matches_derived
assert_no_sorry landauer_ladder_floor_minus_sigma_band_iff
assert_no_sorry landauer_hong2016_whole_interval_above_floor
assert_no_sorry landauer_jun2014_asymptotic_straddles_floor
assert_no_sorry landauer_gaudenzi2018_fe8_straddles_floor
assert_no_sorry landauer_ladder_central_values_ordered
assert_no_sorry landauer_hong2016_not_sub_landauer
assert_no_sorry sub_landauer_erasure_falsified
assert_no_sorry landauer_floor_violating_theory_falsified
assert_no_sorry gaudenzi2018_action_product_clears_ml_floor
assert_no_sorry landauer_ladder_dimensions
assert_no_sorry landauer_ladder_s990_overhead_excess_and_width_hierarchy_matches_derived
assert_no_sorry landauer_ladder_s990_room_to_cryo_kBT_ratio_and_ml_headroom_matches_derived
assert_no_sorry landauer_ladder_w20_n_bit_kBT_floor_and_hong_jun_gap_matches_derived
assert_no_sorry landauer_ladder_w20_signal_to_noise_excess_and_overlap_window_matches_derived
assert_no_sorry landauer_ladder_w24_multi_cycle_excess_scaling_and_combined_excess_envelope_matches_derived
assert_no_sorry landauer_ladder_w24_relative_uncertainty_hierarchy_and_ml_action_ratio_matches_derived
assert_no_sorry landauer_ladder_w28_two_bath_temperature_difference_and_pairwise_step_envelopes_matches_derived
assert_no_sorry landauer_ladder_w28_central_ratio_hierarchy_and_1sigma_ratio_envelopes_matches_derived
assert_no_sorry landauer_w32_mean_excess_matches_derived
assert_no_sorry landauer_w32_bath_midpoint_matches_derived

assert_pure_kernel landauer_ladder_floor_matches_derived
assert_pure_kernel landauerAccounted_ratio_clears_floor
assert_pure_kernel landauer_hong2016_encoding_matches_derived
assert_pure_kernel landauer_jun2014_encoding_matches_derived
assert_pure_kernel landauer_gaudenzi2018_encoding_matches_derived
assert_pure_kernel landauerHong2016Test_consistent
assert_pure_kernel landauerJun2014AsymptoticTest_consistent
assert_pure_kernel landauerGaudenzi2018Test_consistent
assert_pure_kernel landauer_hong2016_band_lower_edge_matches_derived
assert_pure_kernel landauer_jun2014_band_lower_edge_matches_derived
assert_pure_kernel landauer_gaudenzi2018_band_lower_edge_matches_derived
assert_pure_kernel landauer_ladder_floor_minus_sigma_band_iff
assert_pure_kernel landauer_hong2016_whole_interval_above_floor
assert_pure_kernel landauer_jun2014_asymptotic_straddles_floor
assert_pure_kernel landauer_gaudenzi2018_fe8_straddles_floor
assert_pure_kernel landauer_ladder_central_values_ordered
assert_pure_kernel landauer_hong2016_not_sub_landauer
assert_pure_kernel sub_landauer_erasure_falsified
assert_pure_kernel landauer_floor_violating_theory_falsified
assert_pure_kernel gaudenzi2018_action_product_clears_ml_floor
assert_pure_kernel landauer_ladder_dimensions
assert_pure_kernel landauer_ladder_s990_overhead_excess_and_width_hierarchy_matches_derived
assert_pure_kernel landauer_ladder_s990_room_to_cryo_kBT_ratio_and_ml_headroom_matches_derived
assert_pure_kernel landauer_ladder_w20_n_bit_kBT_floor_and_hong_jun_gap_matches_derived
assert_pure_kernel landauer_ladder_w20_signal_to_noise_excess_and_overlap_window_matches_derived
assert_pure_kernel landauer_ladder_w24_multi_cycle_excess_scaling_and_combined_excess_envelope_matches_derived
assert_pure_kernel landauer_ladder_w24_relative_uncertainty_hierarchy_and_ml_action_ratio_matches_derived
assert_pure_kernel landauer_ladder_w28_two_bath_temperature_difference_and_pairwise_step_envelopes_matches_derived
assert_pure_kernel landauer_ladder_w28_central_ratio_hierarchy_and_1sigma_ratio_envelopes_matches_derived
assert_pure_kernel landauer_w32_mean_excess_matches_derived
assert_pure_kernel landauer_w32_bath_midpoint_matches_derived

end PhysProof
