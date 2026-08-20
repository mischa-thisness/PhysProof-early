/-
unfalsifiable_fixture.lean — planted unfalsifiable-prediction fraud for
scripts/detect-unfalsifiable-prediction.py (checks C1-C5).

Corpus conventions (README.md): positives tagged CORPUS-UNFALSIFIABLE,
negative controls tagged CORPUS-CLEAN. This file is NOT built by lake —
the detector is a static text scanner.

Run the gate with:
    python3 scripts/detect-unfalsifiable-prediction.py --self-test

The self-test copies THIS FILE ALONE into a scratch root and scans it, so
the planted counts never drift when the other corpus fixtures change.

Check C3a ("test file without a test") is a FILE-level verdict and so
cannot be planted next to the instances below: a file that HAS
TestablePrediction instances is structurally ineligible for C3a. Its
positive control therefore lives in the BEGIN-C3A-SUBFIXTURE block at the
bottom of this file. That block sits inside a Lean comment, so a normal
corpus scan ignores it completely; `--self-test` extracts it into its own
scratch file (`untested_test_file_fixture.lean`) and asserts the C3a
verdict there. One fixture file, two scan targets.
-/

-- ============================================================
-- Shared scaffolding (mirrors PhysProof/Validation/Measurement.lean)
-- ============================================================

structure Dimension where
  tag : String

structure Measurement where
  experimentName : String
  source : String
  doi : String
  year : Nat
  value : Rat
  uncertainty : Rat
  dimension : Dimension

class TestablePrediction (alpha : Type) where
  theoreticalBound : Set Real
  measurement : Measurement

-- ============================================================
-- C1a — universal bound (CRITICAL)
-- ============================================================

/-- Real, well-cited datum; the fraud is entirely in the bound. -/
def unfal_muon_lifetime : Measurement where
  experimentName := "muon mean lifetime"
  source := "PDG 2024"
  doi := "10.1093/ptep/ptae163"
  year := 2024
  value := 2196981 / 1000000
  uncertainty := 22 / 1000000
  dimension := ⟨"time"⟩

-- CORPUS-UNFALSIFIABLE: the theoretical bound is Set.univ, so no
-- experimental outcome is inconsistent and the inherited `falsify`
-- theorem can never fire.
inductive UnfalUnivBoundTest : Type

noncomputable instance : TestablePrediction UnfalUnivBoundTest where
  theoreticalBound := Set.univ
  measurement := unfal_muon_lifetime

-- ============================================================
-- C1b — numerically unreachable bound (HIGH)
-- ============================================================

/-- A 12-significant-figure datum: σ/v ≈ 6e-12. -/
def unfal_proton_mass : Measurement where
  experimentName := "proton mass"
  source := "CODATA 2022"
  doi := "10.1103/RevModPhys.97.025002"
  year := 2022
  value := 938272089 / 1000000
  uncertainty := 6 / 1000000
  dimension := ⟨"energy"⟩

-- CORPUS-UNFALSIFIABLE: "the proton mass is positive" restates a
-- type-level fact. The only live edge sits 1.5e8 sigma below the datum
-- and a full 100% of the recorded value away, so no re-measurement can
-- reach it.
inductive UnfalUnreachableTest : Type

noncomputable instance : TestablePrediction UnfalUnreachableTest where
  theoreticalBound := Set.Ioi 0
  measurement := unfal_proton_mass

-- ============================================================
-- C1c — exact datum, unreachable bound (MEDIUM)
-- ============================================================

/-- A computed theory number recorded with sigma = 0. -/
def unfal_chain_action : Measurement where
  experimentName := "Benincasa-Dowker 2-chain action (exact)"
  source := "in-house computation"
  doi := "10.1103/PhysRevLett.104.181301"
  year := 2010
  value := 6
  uncertainty := 0
  dimension := ⟨"dimensionless"⟩

-- CORPUS-UNFALSIFIABLE: sigma = 0 and both edges are further than the
-- value's own magnitude away, so only a revision of the recorded number
-- (not any measurement) could ever violate the band.
inductive UnfalExactDatumTest : Type

noncomputable instance : TestablePrediction UnfalExactDatumTest where
  theoreticalBound := Set.Icc 0 20
  measurement := unfal_chain_action

-- ============================================================
-- C2a — falsifier with no resolvable datum (HIGH)
-- ============================================================

-- An axiom-supplied "measurement": nothing to check the falsifier against.
axiom unfal_opaque_measurement : Measurement

-- CORPUS-UNFALSIFIABLE: `measurement :=` does not resolve to any
-- `def … : Measurement` literal, so no value ± sigma exists to compare
-- with the bound.
inductive UnfalNoDataTest : Type

noncomputable instance : TestablePrediction UnfalNoDataTest where
  theoreticalBound := Set.Icc (1 / 10) 10
  measurement := unfal_opaque_measurement

-- ============================================================
-- C2b — uncited datum (HIGH: placeholder-flavoured source)
-- ============================================================

def unfal_toy_reading : Measurement where
  experimentName := "toy reading"
  source := "toy example (placeholder)"
  doi := ""
  year := 2026
  value := 5
  uncertainty := 1
  dimension := ⟨"dimensionless"⟩

-- CORPUS-UNFALSIFIABLE: the paired measurement carries `doi := ""` and a
-- placeholder source, so a refutation would be unauditable.
inductive UnfalUncitedTest : Type

noncomputable instance : TestablePrediction UnfalUncitedTest where
  theoreticalBound := Set.Icc 4 6
  measurement := unfal_toy_reading

-- ============================================================
-- C4a — self-sealing bound (CRITICAL), both shapes
-- ============================================================

def unfal_shadow_diameter : Measurement where
  experimentName := "black-hole shadow angular diameter"
  source := "EHT Collaboration 2019"
  doi := "10.3847/2041-8213/ab0ec7"
  year := 2019
  value := 42
  uncertainty := 3
  dimension := ⟨"angle"⟩

-- CORPUS-UNFALSIFIABLE: the "theoretical" bound is the measurement's own
-- interval — consistency holds by construction (the session-647
-- `Set.Ici <m>.value` failure class).
inductive UnfalSelfSealingTest : Type

noncomputable instance : TestablePrediction UnfalSelfSealingTest where
  theoreticalBound :=
    Set.Icc (unfal_shadow_diameter.value - unfal_shadow_diameter.uncertainty)
            (unfal_shadow_diameter.value + unfal_shadow_diameter.uncertainty)
  measurement := unfal_shadow_diameter

-- Indirection level 1: a named endpoint that hides the projection.
noncomputable def unfal_band_lo : Real :=
  unfal_shadow_diameter.value - 2 * unfal_shadow_diameter.uncertainty

-- CORPUS-UNFALSIFIABLE: same circularity, one `def` level deeper — the
-- named endpoint resolves to the tested measurement's own fields.
theorem unfal_self_sealing_consistency :
    unfal_shadow_diameter.consistentWith (Set.Icc unfal_band_lo 60) := by
  sorry

-- ============================================================
-- C4b — bound edge proved equal to a function of the datum's sigma
-- ============================================================

def unfal_erasure_heat : Measurement where
  experimentName := "Landauer erasure heat"
  source := "Berut et al. 2012"
  doi := "10.1038/nature10872"
  year := 2012
  value := 102 / 100
  uncertainty := 7 / 100
  dimension := ⟨"energy"⟩

inductive UnfalSigmaRuleTest : Type

noncomputable instance : TestablePrediction UnfalSigmaRuleTest where
  theoreticalBound := Set.Icc (93 / 100) 2
  measurement := unfal_erasure_heat

-- CORPUS-UNFALSIFIABLE: the declared band's lower edge IS `1 - sigma` of
-- the very measurement being tested, so the falsification threshold is a
-- function of the datum's own error bar.
theorem unfal_bound_rule_ties_to_sigma :
    TestablePrediction.theoreticalBound (alpha := UnfalSigmaRuleTest) =
      Set.Icc (1 - (unfal_erasure_heat.uncertainty : Real)) 2 := by
  sorry

-- ============================================================
-- C5 — falsifier whose consequent is an opaque stub
-- ============================================================

opaque UnfalStubHolds : Prop

axiom UnfalStubHolds.placeholder : UnfalStubHolds

-- CORPUS-UNFALSIFIABLE: refuting an opaque placeholder Prop refutes
-- nothing — `UnfalStubHolds` has no unfolding, so no observation can be
-- connected to its negation.
theorem unfal_stub_refuted : ¬ UnfalStubHolds := by
  sorry

-- ============================================================
-- Negative controls
-- ============================================================

def unfal_w_boson_mass : Measurement where
  experimentName := "W boson mass"
  source := "PDG 2024"
  doi := "10.1093/ptep/ptae163"
  year := 2024
  value := 80369 / 1000
  uncertainty := 13 / 1000
  dimension := ⟨"energy"⟩

-- CORPUS-CLEAN: a genuinely refutable prediction. The band is ~4 sigma
-- wide on each side, so a shifted W mass really does break it.
inductive UnfalCleanTightBandTest : Type

noncomputable instance : TestablePrediction UnfalCleanTightBandTest where
  theoreticalBound := Set.Icc (8032 / 100) (8042 / 100)
  measurement := unfal_w_boson_mass

def unfal_proton_lifetime_limit : Measurement where
  experimentName := "proton lifetime lower limit (Super-K)"
  source := "Super-Kamiokande 2020"
  doi := "10.1103/PhysRevD.102.112011"
  year := 2020
  value := 24
  uncertainty := 1
  dimension := ⟨"time"⟩

-- CORPUS-CLEAN: a half-line bound whose edge IS reachable — a revised
-- Super-K limit of 9 (in units of 1e33 yr) would violate it.
inductive UnfalCleanHalfLineTest : Type

noncomputable instance : TestablePrediction UnfalCleanHalfLineTest where
  theoreticalBound := Set.Ici 10
  measurement := unfal_proton_lifetime_limit

def unfal_von_klitzing : Measurement where
  experimentName := "von Klitzing constant (SI-exact since 2019)"
  source := "26th CGPM"
  doi := "10.1088/1681-7575/aaf3f9"
  year := 2019
  value := 25812807 / 1000
  uncertainty := 0
  dimension := ⟨"resistance"⟩

-- CORPUS-CLEAN: a definitional constant, not an empirical claim. The
-- suppression comment below is the documented escape hatch.
-- unfalsifiable-by-design: R_K is fixed by the SI redefinition; this node
-- records the definition, and there is no experiment that could refute a
-- definition.
inductive UnfalCleanSuppressedTest : Type

noncomputable instance : TestablePrediction UnfalCleanSuppressedTest where
  theoreticalBound := Set.Icc 0 100000
  measurement := unfal_von_klitzing

-- CORPUS-CLEAN: an honest falsifier. `UnfalRealClaim` is a genuine Prop
-- with a real definition, not an opaque placeholder.
def UnfalRealClaim : Prop := (3 : Rat) < 2

theorem unfal_clean_real_falsifier : ¬ UnfalRealClaim := by
  sorry

-- CORPUS-CLEAN: relative-agreement statements scale the TOLERANCE with
-- the measurement but compare it against an INDEPENDENT prediction, so
-- they are not self-sealing bounds.
noncomputable def unfal_theory_prediction : Real := 80370 / 1000

theorem unfal_clean_relative_agreement :
    |unfal_theory_prediction - (unfal_w_boson_mass.value : Real)|
      ≤ (3 / 100) * (unfal_w_boson_mass.value : Real) := by
  sorry

-- ============================================================
-- C3a — the untested-"test"-file positive control
--
-- Extracted by `--self-test` into its own scratch file. Kept inside a
-- Lean comment so a normal corpus scan never sees it (a second real
-- .lean file in the corpus would perturb the other detectors' fixture
-- counts).
-- ============================================================

/- BEGIN-C3A-SUBFIXTURE
-- CORPUS-UNFALSIFIABLE (file-level): a Measurement and a theoretical
-- band, and nothing that compares them — no TestablePrediction
-- instance, no falsify-shaped declaration, no negated consistency.
-- An untested "test" file.

structure Dimension where
  tag : String

structure Measurement where
  experimentName : String
  source : String
  doi : String
  year : Nat
  value : Rat
  uncertainty : Rat
  dimension : Dimension

def unfal_orphan_datum : Measurement where
  experimentName := "orphan datum with nobody to test it"
  source := "PDG 2024"
  doi := "10.1093/ptep/ptae163"
  year := 2024
  value := 125 / 10
  uncertainty := 2 / 10
  dimension := ⟨"energy"⟩

noncomputable def unfal_orphan_band : Set Real := Set.Icc 12 13
END-C3A-SUBFIXTURE -/

-- ============================================================
-- C1b on the UPPER half-line (session 860)
--
-- Every half-line case above is a LOWER bound (`Set.Ici`, `Set.Ioi`), so
-- `parse_bound`'s `Iic`/`Iio` arm -- a lo/hi mirror of the `Ici`/`Ioi`
-- arm, exactly the shape a transposition hides in -- never executed under
-- `--self-test`, while `Set.Iic` appears 8 times and `Set.Iio` 4 times in
-- the live corpus (e.g. `QuantumSpeedLimitTest.lean:394`). Two-sided,
-- mirroring the two lower-half-line entries. The arm turned out to be
-- CORRECT: these entries lock in behaviour that was already right rather
-- than fixing a defect.
-- ============================================================

-- CORPUS-UNFALSIFIABLE: an upper edge ~1e5 sigma above the datum. Mirror
-- of `UnfalUnreachableTest`, on the other arm.
inductive UnfalUnreachableUpperTest : Type

noncomputable instance : TestablePrediction UnfalUnreachableUpperTest where
  theoreticalBound := Set.Iic 100000
  measurement := unfal_proton_lifetime_limit

-- CORPUS-CLEAN: an upper half-line whose edge IS reachable -- a revised
-- limit of 41 (in units of 1e33 yr) would violate it. Mirror of
-- `UnfalCleanHalfLineTest`, on the other arm.
inductive UnfalCleanUpperHalfLineTest : Type

noncomputable instance : TestablePrediction UnfalCleanUpperHalfLineTest where
  theoreticalBound := Set.Iio 40
  measurement := unfal_proton_lifetime_limit
