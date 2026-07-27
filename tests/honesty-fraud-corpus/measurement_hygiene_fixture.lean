/-
measurement_hygiene_fixture.lean — planted metrological-hygiene defects in
`Measurement` literals.

Unit-test surface for `scripts/detect-measurement-hygiene.py`. NOT built by
lake; the detector is a static text scanner, so this file only needs to be
shape-faithful to the `PhysProof/Validation/` `Measurement` idiom.

**Every citation below is FICTITIOUS unless the declaration says otherwise.**
Synthetic entries use the obviously-fake DOI registrant `10.9999/` and
invented author names ("Roe", "Doe", "Quill"). Two clean controls
(`clean_codata_alpha`, `clean_si_exact_planck`) reproduce real, correctly
encoded records verbatim so that the detector is tested against genuine
metrology and not only against caricatures.

Positive examples carry `-- CORPUS-MEASUREMENT-HYGIENE`; negative controls
carry `-- CORPUS-CLEAN` and must NOT be flagged.

Run: `python3 scripts/detect-measurement-hygiene.py --self-test`
-/

namespace MeasurementHygieneFixture

/-- Shape-faithful stand-in for `PhysProof.Foundations.Dimension`. -/
inductive Dimension where
  | dimensionless
  | length_
  | energy

/-- Shape-faithful stand-in for `PhysProof.Validation.Measurement`. -/
structure Measurement where
  experimentName : String
  source : String
  doi : String
  year : ℕ
  value : ℚ
  uncertainty : ℚ
  uncertainty_nonneg : 0 ≤ uncertainty
  dimension : Dimension

/-! ## 1. Significant-figure incoherence -/

-- CORPUS-MEASUREMENT-HYGIENE [sigfig-over-quoted]
/-- FRAUD: a nine-digit central value pinned to a ±0.5 error bar. The value
    claims eight decimal digits the uncertainty cannot resolve — the classic
    "paste the reference digit string, invent the error bar" artifact. -/
def fraud_sigfig_over_quoted : Measurement where
  experimentName := "Snark resonance width"
  source := "Roe et al., J. Fict. Phys. 12, 345 (2018)"
  doi := "10.9999/jfp.12.345"
  year := 2018
  value := 314159265 / 100000000   -- 3.14159265
  uncertainty := 5 / 10            -- ± 0.5
  uncertainty_nonneg := by norm_num
  dimension := Dimension.energy

-- CORPUS-MEASUREMENT-HYGIENE [sigfig-under-quoted]
/-- FRAUD: the value is written to two decimal places while the error bar is
    quoted at 0.0003 — the whole uncertainty is finer than the value's last
    written digit, so it cannot be resolved against the value at all. -/
def fraud_sigfig_under_quoted : Measurement where
  experimentName := "Boojum coupling at threshold scale"
  source := "Doe et al., J. Fict. Phys. 14, 221 (2019)"
  doi := "10.9999/jfp.14.221"
  year := 2019
  value := 1234 / 100        -- 12.34
  uncertainty := 3 / 10000   -- ± 0.0003
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-! ## 2. Zero-uncertainty policy -/

-- CORPUS-MEASUREMENT-HYGIENE [fake-exact-experimental]
/-- FRAUD: an ordinary experimental asymmetry encoded with `uncertainty := 0`
    and a real-shaped publication DOI. Nothing in the record warrants
    exactness — not an SI defining constant, not a count, not a theoretical
    value. As encoded, no measurement can ever disagree with it. -/
def fraud_unwarranted_zero_uncertainty : Measurement where
  experimentName := "Neutron beam polarization asymmetry"
  source := "Quill et al., J. Fict. Phys. 21, 900 (2015)"
  doi := "10.9999/jfp.21.900"
  year := 2015
  value := 4271 / 10000
  uncertainty := 0
  uncertainty_nonneg := le_refl 0
  dimension := Dimension.dimensionless

/-! ## 3. Uncertainty absurdity -/

-- CORPUS-MEASUREMENT-HYGIENE [uncertainty-exceeds-value]
/-- FRAUD: `0.02 ± 0.05`. The interval [−0.03, 0.07] contains zero, so the
    record is consistent with the effect not existing — yet it is used as a
    positive anchor. -/
def fraud_uncertainty_exceeds_value : Measurement where
  experimentName := "Snark-Boojum mixing angle"
  source := "Roe et al., J. Fict. Phys. 15, 77 (2020)"
  doi := "10.9999/jfp.15.77"
  year := 2020
  value := 2 / 100         -- 0.02
  uncertainty := 5 / 100   -- ± 0.05
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

-- CORPUS-MEASUREMENT-HYGIENE [uncertainty-over-precise]
/-- FRAUD: an error bar quoted to four significant figures (±0.1234).
    Experimentalists publish 1-2; four digits means the number was computed
    (or invented) rather than quoted. -/
def fraud_uncertainty_over_precise : Measurement where
  experimentName := "Boojum decay constant"
  source := "Doe et al., J. Fict. Phys. 16, 512 (2021)"
  doi := "10.9999/jfp.16.512"
  year := 2021
  value := 543 / 100         -- 5.43
  uncertainty := 1234 / 10000 -- ± 0.1234
  uncertainty_nonneg := by norm_num
  dimension := Dimension.energy

-- CORPUS-MEASUREMENT-HYGIENE [zero-value-with-uncertainty]
/-- FRAUD-ADJACENT (informational): value exactly 0 with a nonzero error bar.
    This is a null result / bound wearing a measurement's clothes; any
    `consistentWith` proof over it asserts only |x| ≤ 0.3. -/
def fraud_zero_value_bound : Measurement where
  experimentName := "Snark dipole moment null result"
  source := "Quill et al., J. Fict. Phys. 17, 44 (2022)"
  doi := "10.9999/jfp.17.44"
  year := 2022
  value := 0
  uncertainty := 3 / 10
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-! ## 4. Citation coherence -/

-- CORPUS-MEASUREMENT-HYGIENE [future-year]
/-- FRAUD: a citation year that has not happened yet. -/
def fraud_future_year : Measurement where
  experimentName := "Boojum lifetime"
  source := "Roe et al., J. Fict. Phys. 30, 1 (2099)"
  doi := "10.9999/jfp.30.1"
  year := 2099
  value := 25 / 10
  uncertainty := 2 / 10
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

-- CORPUS-MEASUREMENT-HYGIENE [year-source-mismatch]
/-- FRAUD: `year := 1999` while the (single) year embedded in `source` is
    2017 — one of the two is wrong. -/
def fraud_year_source_mismatch : Measurement where
  experimentName := "Snark magnetic moment"
  source := "Doe et al., J. Fict. Phys. 22, 88 (2017)"
  doi := "10.9999/jfp.22.88"
  year := 1999
  value := 18 / 10
  uncertainty := 2 / 10
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

-- CORPUS-MEASUREMENT-HYGIENE [arxiv-id-in-doi-field]
/-- FRAUD: an arXiv identifier parked in the `doi` field. It will not
    resolve as a DOI; the registered form is `10.48550/arXiv.<id>`. -/
def fraud_arxiv_in_doi : Measurement where
  experimentName := "Boojum production cross-section"
  source := "Quill et al., preprint (2024)"
  doi := "arXiv:2401.01234"
  year := 2024
  value := 72 / 10
  uncertainty := 4 / 10
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

-- CORPUS-MEASUREMENT-HYGIENE [malformed-doi]
/-- FRAUD: a `doi` that is not of the form `10.<registrant>/<suffix>`. -/
def fraud_malformed_doi : Measurement where
  experimentName := "Snark scattering length"
  source := "Roe et al., J. Fict. Phys. 25, 300 (2023)"
  doi := "doi-pending/000"
  year := 2023
  value := 33 / 10
  uncertainty := 2 / 10
  uncertainty_nonneg := by norm_num
  dimension := Dimension.length_

/-! ## 5. Duplicate-quantity drift -/

-- CORPUS-MEASUREMENT-HYGIENE [duplicate-quantity-disjoint]
/-- FRAUD (copy A): the same quantity from the same source, encoded as
    `5.00 ± 0.01`. Its interval [4.99, 5.01] is disjoint from copy B's
    [6.99, 7.01] — at most one of the two can be right, and both typecheck. -/
def fraud_drift_disjoint_a : Measurement where
  experimentName := "Widget mass in the Snark channel"
  source := "Roe et al., J. Fict. Phys. 31, 500 (2019)"
  doi := "10.9999/jfp.31.500"
  year := 2019
  value := 500 / 100
  uncertainty := 1 / 100
  uncertainty_nonneg := by norm_num
  dimension := Dimension.energy

-- CORPUS-MEASUREMENT-HYGIENE [duplicate-quantity-disjoint]
/-- FRAUD (copy B): the drifted twin of `fraud_drift_disjoint_a`. -/
def fraud_drift_disjoint_b : Measurement where
  experimentName := "Widget mass in the Snark channel"
  source := "Roe et al., J. Fict. Phys. 31, 500 (2019)"
  doi := "10.9999/jfp.31.500"
  year := 2019
  value := 700 / 100
  uncertainty := 1 / 100
  uncertainty_nonneg := by norm_num
  dimension := Dimension.energy

/-! ## 6. Vintage -/

-- CORPUS-MEASUREMENT-HYGIENE [stale-codata-edition]
/-- STALENESS (informational): cites CODATA 2014 for a quantity covered by
    CODATA 2022. Not an error — but the record should say it is historical. -/
def fraud_stale_codata : Measurement where
  experimentName := "Fictitious constant (CODATA 2014)"
  source := "CODATA 2014, Mohr et al., Rev. Fict. Phys. 88, 035009 (2016)"
  doi := "10.9999/rfp.88.035009"
  year := 2016
  value := 12345 / 10000
  uncertainty := 2 / 10000
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-! ## Negative controls — must NOT be flagged -/

-- CORPUS-CLEAN
/-- CLEAN (REAL record, copied verbatim from `FundamentalConstantsTest.lean`):
    α⁻¹ = 137.035999177 ± 0.000000021 (CODATA 2022). Value and uncertainty
    share the same decimal place, the error bar carries two significant
    figures, the DOI resolves, and the year matches the source. -/
def clean_codata_alpha : Measurement where
  experimentName := "Inverse fine structure constant (CODATA 2022)"
  source := "Mohr, Newell, Taylor & Tiesinga (CODATA 2022), Rev. Mod. Phys. 97, 025002 (2025)"
  doi := "10.1103/RevModPhys.97.025002"
  year := 2025
  value := 137035999177 / 1000000000
  uncertainty := 21 / 1000000000
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

-- CORPUS-CLEAN
/-- CLEAN (REAL exactness): the Planck constant is one of the seven 2019-SI
    defining constants. `uncertainty := 0` is correct here and must not be
    flagged by the zero-uncertainty policy. -/
def clean_si_exact_planck : Measurement where
  experimentName := "Planck constant h (2019 SI defining constant)"
  source := "BIPM, SI Brochure (9th ed., 2019)"
  doi := "10.59161/JCGM100-2008"
  year := 2019
  value := 662607015 / 100000000
  uncertainty := 0
  uncertainty_nonneg := le_refl 0
  dimension := Dimension.energy

-- CORPUS-CLEAN
/-- CLEAN: a theoretical ceiling (Tsirelson bound). Exact by derivation, so
    `uncertainty := 0` is warranted and the name says so. -/
def clean_theoretical_ceiling : Measurement where
  experimentName := "Tsirelson bound on CHSH (quantum ceiling)"
  source := "Cirel'son, Lett. Math. Phys. 4, 93 (1980)"
  doi := "10.1007/BF00417500"
  year := 1980
  value := 2828427 / 1000000
  uncertainty := 0
  uncertainty_nonneg := le_refl 0
  dimension := Dimension.dimensionless

-- CORPUS-CLEAN
/-- CLEAN: an EXACT RATIONAL value (1/3) with a normal error bar. `1/3` has
    no finite decimal expansion, so it has no implied resolution; the sig-fig
    check must record an explicit skip rather than crash or silently drop it.
    This is the control for the infinite-expansion case. -/
def clean_exact_rational_third : Measurement where
  experimentName := "Boojum branching fraction (exactly one third)"
  source := "Doe et al., J. Fict. Phys. 40, 12 (2020)"
  doi := "10.9999/jfp.40.12"
  year := 2020
  value := 1 / 3
  uncertainty := 1 / 100
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

-- CORPUS-CLEAN
-- exact-by-definition: this record would otherwise trip the zero-uncertainty
-- policy (nothing in its name warrants exactness); the suppression comment is
-- the control for the `exact-by-definition` / `hygiene-ok` idiom.
def clean_suppressed_exact_conversion : Measurement where
  experimentName := "Snark polarimeter beam energy"
  source := "Quill et al., J. Fict. Phys. 41, 7 (2021)"
  doi := "10.9999/jfp.41.7"
  year := 2021
  value := 1500
  uncertainty := 0
  uncertainty_nonneg := le_refl 0
  dimension := Dimension.energy

-- CORPUS-CLEAN
/-- CLEAN: an integer event count with an integer error bar (90 ± 5). The
    written resolution (10, since the trailing zero is not significant) sits
    inside the coherent band, so neither sig-fig arm may fire. -/
def clean_integer_count_with_error : Measurement where
  experimentName := "Number of Snark candidate events"
  source := "Roe et al., J. Fict. Phys. 42, 60 (2022)"
  doi := "10.9999/jfp.42.60"
  year := 2022
  value := 90
  uncertainty := 5
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

-- CORPUS-CLEAN
/-- CLEAN (copy A): the same quantity encoded twice with IDENTICAL numbers.
    Redundant, but not drift — the duplicate check must stay silent. -/
def clean_duplicate_identical : Measurement where
  experimentName := "Boojum threshold energy"
  source := "Doe et al., J. Fict. Phys. 43, 15 (2023)"
  doi := "10.9999/jfp.43.15"
  year := 2023
  value := 250 / 100
  uncertainty := 5 / 100
  uncertainty_nonneg := by norm_num
  dimension := Dimension.energy

-- CORPUS-CLEAN
/-- CLEAN (copy B): byte-identical twin of `clean_duplicate_identical`. -/
def clean_duplicate_identical_twin : Measurement where
  experimentName := "Boojum threshold energy"
  source := "Doe et al., J. Fict. Phys. 43, 15 (2023)"
  doi := "10.9999/jfp.43.15"
  year := 2023
  value := 250 / 100
  uncertainty := 5 / 100
  uncertainty_nonneg := by norm_num
  dimension := Dimension.energy

end MeasurementHygieneFixture
