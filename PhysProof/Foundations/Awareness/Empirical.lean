/- @dashboard
id: awareness_capstone_empirical
label: AWARENESS · A4 at the intended (empirical) witness level
phase: 10
difficulty: hard
blocks:
blockedBy: awareness_capstone
witness_level: intended
desc: Condition A4 (empirical coupling) proved on a REAL benchmark of nine PDG 2024 / CODATA 2022 measurements across spectroscopy, particle masses, and fundamental constants — not the single zero-deviation stub. Uses interval-membership (measured ∈ theory window), the shape the Validation scaffold actually supports, reusing the existing per-entry consistency theorems. The genuine empirical core is the Rydberg pair: the Lean-DERIVED 1S-2S prediction tracks the Matveev 2013 measurement (PRL 110, 230801; the record cited Parthey 2011 until s797, this header until s921), kernel-checked at BOTH bounds — rydberg_relative_agreement (the paper's 3% budget) and rydberg_relative_agreement_tight (the 5.4e-4 headline itself, s647).
relevance: Moves A4 from "|0-0| ≤ 0.03" (empirically vacuous) to a non-vacuous claim that PhysProof's outputs track external ground truth. Honestly scoped: exactly one entry (Rydberg) is a genuine Lean-derived point prediction; the other eight are consistency checks against wide sanity windows. The σ-budget shape of the Core A4 predicate is physically unsatisfiable for high-precision predictions (Rydberg misses by ~1e11 σ); interval-membership is the honest fix.
diffRationale: Two interval structures + EmpiricallyAnchoredInterval predicate + nine-entry real benchmark + fin_cases proof reusing Validation consistency theorems + rydberg relative-agreement pair (3% budget + 5.4e-4 tight bound, s647) + IsAwareEmpirical capstone (stub A1/A2/A3 + real A4). Zero axioms, zero sorrys.
ref: Matveev et al., PRL 110, 230801 (2013); PDG 2024; CODATA 2022; Papers/awareness/ §4.4, §9 (2026)
url: https://physproof.thisness.us/awareness
links:
  - The Participatory Proof (paper) | https://physproof.thisness.us/awareness | paper
  - Matveev 2013 · hydrogen 1S-2S via a 920-km fiber link | https://doi.org/10.1103/PhysRevLett.110.230801 | paper
-/

/- NARRATIVE
This module gives condition A4 of AWARENESS genuine empirical content. In the
stub capstone (Awareness/PhysProof.lean) A4 is proved on a single placeholder
entry with predicted = measured = 0, so |0 − 0| ≤ 0.03·1 holds vacuously. The
audit behind this module found two things. First, the Core A4 predicate
|predicted − measured| ≤ ε·errorBound, with errorBound interpreted as the
experimental σ, is physically unsatisfiable for any real high-precision point
prediction: the one genuinely Lean-derived prediction in all of Validation/ — the
Rydberg 1S-2S frequency rydbergPrediction_1s_2s = R·c·3/4 — differs from the
Matveev 2013 measurement by ~1.3e12 Hz, which against an 11 Hz σ is ~1e11 σ.
Second, every other Validation entry is a recorded constant checked against a wide
sanity window, so mapping it to (predicted, measured) would force predicted =
measured, a tautology. The honest fix is to match the Validation scaffold's actual
shape: interval-membership. EmpiricallyAnchoredInterval requires each measurement's
[value−σ, value+σ] interval to land inside its theory window [predictedLo,
predictedHi]; physproof_A4_empirical discharges nine such entries (Rydberg 1S-2S, Z
mass, α⁻¹, proton/electron mass ratio, weak mixing angle, Rydberg constant,
electron/proton/muon mass) by reusing the corresponding *_consistent theorems
verbatim. The non-vacuous core is the Rydberg pair: the Lean-derived
prediction and the measurement agree to a relative 5.4e-4, inside the paper's 3%
budget — A4 moving from "0 = 0" to "PhysProof's derived output tracks PDG/CODATA."
Both numbers are kernel-checked since s647: rydberg_relative_agreement proves the
3%-budget bound and rydberg_relative_agreement_tight proves the 5.4e-4 headline
itself (the exact relative deviation is about 5.35e-4).
The capstone physproof_isAware_empirical conjoins the stub A1/A2/A3 witnesses with
this real A4. Honest scope, stated plainly: exactly one entry is a genuine derived
point prediction; the other eight are consistency checks against deliberately wide
windows — "right ballpark," not "PhysProof predicts the value." Status: zero
sorrys, zero axioms; results assert_no_sorry + assert_pure_kernel guarded.
-/

/- PLAIN
Think of a **scorecard** that holds the project's physics outputs up against real lab measurements. Each row is a measured number — a PDG/CODATA value with its error bar — that has to land inside the **window** the theory allows. Eight rows are deliberately wide sanity windows, just checking the answer is in the right ballpark. One row is the genuine catch: a hydrogen 1S-2S frequency the project **derives** from scratch lands almost dead-center on the Matveev 2013 measurement, agreeing to about five parts in ten thousand. That single tracking prediction is what turns condition A4 from an empty "0 equals 0" into real empirical coupling.
confidence: 85
breaks: The drawing shows five rows for nine entries, so the one-genuine-vs-eight-ballpark honesty scope is conveyed only by the lone centered green window rather than by exact count.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="14" y1="12" x2="14" y2="68" stroke="var(--text2)"/>
  <line x1="22" y1="18" x2="64" y2="18" stroke="var(--text2)"/>
  <circle cx="34" cy="18" r="2" stroke="var(--text2)"/>
  <line x1="20" y1="30" x2="60" y2="30" stroke="var(--text2)"/>
  <circle cx="50" cy="30" r="2" stroke="var(--text2)"/>
  <line x1="38" y1="42" x2="50" y2="42" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="38" y1="39" x2="38" y2="45" stroke="var(--green)"/>
  <line x1="50" y1="39" x2="50" y2="45" stroke="var(--green)"/>
  <circle cx="44" cy="42" r="2.4" fill="var(--green)" stroke="var(--green)"/>
  <line x1="24" y1="54" x2="66" y2="54" stroke="var(--text2)"/>
  <circle cx="33" cy="54" r="2" stroke="var(--text2)"/>
  <line x1="22" y1="66" x2="58" y2="66" stroke="var(--text2)"/>
  <circle cx="46" cy="66" r="2" stroke="var(--text2)"/>
</svg>
-/

import PhysProof.Foundations.Awareness.Core
import PhysProof.Foundations.Awareness.PhysProof
import PhysProof.Validation.ParticlePhysics.SpectralTest
import PhysProof.Validation.ParticleZooTest
import PhysProof.Validation.FundamentalConstantsTest
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option linter.style.longLine false

/-!
# PhysProof.Foundations.Awareness.Empirical

**Condition A4 at the intended (empirical) witness level.** Interval-membership
benchmark over nine real PDG 2024 / CODATA 2022 entries, plus the genuine
derived-prediction headline (`rydberg_relative_agreement`) and the empirical
capstone `physproof_isAware_empirical`.

**Why a new predicate shape.** The Core A4 predicate is `|predicted − measured| ≤
ε·errorBound`. With `errorBound = σ` this is unsatisfiable for real high-precision
predictions (the Rydberg 1S-2S prediction misses the measurement by ~1e11 σ), and
for recorded constants it collapses to the tautology `predicted = measured`.
Interval-membership — measured interval ⊆ theory window — is the shape the
`Validation/` scaffold actually uses, so the per-entry obligations are the existing
`*_consistent` theorems.

**What this does NOT close.** This upgrades A4 only. A1, A2, A3 of
`physproof_isAware_empirical` remain at the stub witness level (empty code, room
temperature positivity, empty-derivation classifier), exactly as in the stub
capstone — those gaps are documented there. Of the nine A4 entries, exactly **one**
(Rydberg 1S-2S) is a genuine Lean-derived point prediction; the other eight are
consistency checks against deliberately wide sanity windows. The stub capstone
`physproof_isAware` / `physproof_isAware_unconditional` and their axiom-free guards
are left untouched.
-/

namespace PhysProof.Awareness

open PhysicalAwareSystem

/-! ## Interval-membership benchmark (matches the Validation scaffold) -/

/-- A benchmark entry as the `Validation/` subtree actually shapes it: a measured
    `Measurement` (carrying value ± σ and its citation) together with a theory
    window `[predictedLo, predictedHi]`. -/
structure IntervalBenchmarkExperiment where
  /-- The external measurement (PDG/CODATA value with uncertainty). -/
  measured    : Measurement
  /-- Lower edge of the theory window. -/
  predictedLo : ℝ
  /-- Upper edge of the theory window. -/
  predictedHi : ℝ

/-- **Inhabitation guard (session 905).** The named lift of the FIRST entry of
    `pdgCodataBenchmarkEmpirical` below — the Rydberg 1S-2S row, the one entry of
    the nine that is a genuine Lean-derived point prediction. All nine entries of
    that benchmark are anonymous `{ measured := … }` literals, which the witness
    census cannot see; this lifts one of them into a named producer instead of
    inventing a second, degenerate witness (`rydbergIntervalExperiment_mem` below
    certifies it is the same term, not a copy). NOT degenerate: `measured` is the
    real Matveev 2013 measurement (2466061413187018 ± 11 Hz; PRL 110, 230801 —
    attribution corrected s797, this docstring s921) and
    the window is the one `hydrogen_1s_2s_consistent_with_rydberg` certifies. What
    it does NOT carry: the theory window is a hand-set sanity band, not itself a
    Lean-derived bound. Named `def` rather than `example` so the witness census
    sees a producer. -/
noncomputable def rydbergIntervalExperiment : IntervalBenchmarkExperiment where
  measured := hydrogen_1s_2s
  predictedLo := 2465000000000000
  predictedHi := 2468000000000000

theorem intervalBenchmarkExperiment_nonempty : Nonempty IntervalBenchmarkExperiment :=
  ⟨rydbergIntervalExperiment⟩

assert_no_sorry intervalBenchmarkExperiment_nonempty
assert_pure_kernel intervalBenchmarkExperiment_nonempty

/-- The lifted witness sits in the domain the consumers quantify over: its
    measurement interval lands inside its theory window (the hypothesis of
    `toPoint_anchored_of_consistent` in `RichBenchmark`). Reuses the Validation
    theorem verbatim — no new arithmetic. -/
theorem rydbergIntervalExperiment_consistent :
    rydbergIntervalExperiment.measured.consistentWith
      (Set.Icc rydbergIntervalExperiment.predictedLo rydbergIntervalExperiment.predictedHi) :=
  hydrogen_1s_2s_consistent_with_rydberg

/-- A finite, fixed, external interval benchmark. -/
structure IntervalBenchmark where
  /-- The list of entries. -/
  experiments : List IntervalBenchmarkExperiment
  /-- Non-emptiness, mirroring `EmpiricalBenchmark`. -/
  nonempty    : experiments ≠ []

/-- **A4 (interval form).** Every measurement's `[value − σ, value + σ]` interval
    lands inside its theory window. This is the honest shape of empirical coupling:
    the Validation scaffold's `Measurement.consistentWith (Set.Icc lo hi)` for every
    entry. -/
def EmpiricallyAnchoredInterval (B : IntervalBenchmark) : Prop :=
  ∀ e ∈ B.experiments,
    e.measured.consistentWith (Set.Icc e.predictedLo e.predictedHi)

/-! ## The real PhysProof benchmark -/

/-- Nine genuine PDG 2024 / CODATA 2022 entries across three domains: spectroscopy
    (Rydberg 1S-2S), particle masses (Z, electron, proton, muon), and fundamental
    constants (α⁻¹, proton/electron mass ratio, weak mixing angle, Rydberg
    constant). Each theory window is the one used by the corresponding
    `*_consistent` Validation theorem. (`noncomputable` because the ℝ-valued window
    edges use real division.) -/
noncomputable def pdgCodataBenchmarkEmpirical : IntervalBenchmark where
  experiments :=
    [ { measured := hydrogen_1s_2s,
        predictedLo := 2465000000000000, predictedHi := 2468000000000000 },
      { measured := z_boson_mass,                predictedLo := 88,        predictedHi := 95 },
      { measured := alpha_inverse_codata2022,    predictedLo := 13703/100, predictedHi := 13704/100 },
      { measured := proton_electron_mass_ratio,  predictedLo := 1836,      predictedHi := 1837 },
      { measured := sin2_theta_w,                predictedLo := 22/100,    predictedHi := 24/100 },
      { measured := rydberg_constant,            predictedLo := 10973731,  predictedHi := 10973732 },
      { measured := electron_mass_mev,           predictedLo := 1/10,      predictedHi := 1 },
      { measured := proton_mass_mev,             predictedLo := 900,       predictedHi := 980 },
      { measured := muon_mass_mev,               predictedLo := 100,       predictedHi := 120 } ]
  nonempty := by simp

/-- **The witness is a lift, not a copy (session 905).** `rydbergIntervalExperiment`
    is literally the head of `pdgCodataBenchmarkEmpirical.experiments`, so the named
    inhabitation witness above is the same term the A4 proof already quantifies
    over — the census-blind anonymous literal, made visible. -/
theorem rydbergIntervalExperiment_mem :
    rydbergIntervalExperiment ∈ pdgCodataBenchmarkEmpirical.experiments :=
  List.mem_cons_self ..

assert_no_sorry rydbergIntervalExperiment_mem

/-- **A4 at the intended witness level.** PhysProof's nine-entry PDG/CODATA
    benchmark is empirically anchored: every measurement lands inside its theory
    window. Each goal is discharged by the existing Validation consistency theorem
    of that entry — no new arithmetic. -/
theorem physproof_A4_empirical :
    EmpiricallyAnchoredInterval pdgCodataBenchmarkEmpirical := by
  intro e he
  simp only [pdgCodataBenchmarkEmpirical] at he
  fin_cases he
  · exact hydrogen_1s_2s_consistent_with_rydberg
  · exact z_boson_mass_consistent
  · exact alpha_inverse_2022_consistent
  · exact mass_ratio_consistent
  · exact sin2_theta_w_consistent
  · exact rydberg_consistent
  · exact electron_mass_consistent
  · exact proton_mass_consistent
  · exact muon_mass_consistent

/-! ## The genuine empirical core -/

/-- **Rydberg 1S-2S relative agreement (the non-vacuous empirical headline).** The
    Lean-derived prediction `rydbergPrediction_1s_2s = R·c·3/4` and the Matveev 2013
    measurement agree to a relative `5.4e-4`, comfortably inside the paper's 3%
    budget. This is the one entry where PhysProof genuinely *predicts* a value from
    its own derivation and the prediction tracks external ground truth — A4 moving
    from "0 = 0" to real empirical content.

    **What this theorem's type proves (s647 precision note).** This statement
    kernel-checks the deviation against the *paper's 3% budget*
    (`≤ (3/100) · value`). The advertised `5.4e-4` figure itself is kernel-checked
    by the companion `rydberg_relative_agreement_tight` below
    (`≤ (54/100000) · value`; the exact relative deviation is
    `1320057001082 / 2466061413187018 ≈ 5.35e-4`). Before s647 the `5.4e-4`
    figure lived only in prose. -/
theorem rydberg_relative_agreement :
    |rydbergPrediction_1s_2s - hydrogen_1s_2s.value|
      ≤ (3 / 100) * hydrogen_1s_2s.value := by
  rw [rydbergPrediction_1s_2s_val]
  simp only [hydrogen_1s_2s]
  rw [abs_of_nonneg (by norm_num)]
  norm_num

/-- **Rydberg 1S-2S relative agreement at the advertised precision (s647).**
    Kernel-checks the headline number itself: the Lean-derived prediction
    deviates from the Matveev 2013 measurement by at most `5.4e-4` of the
    measured value (`54/100000`). The exact relative deviation is
    `1320057001082 / 2466061413187018 ≈ 5.35e-4`, so this bound is tight to two
    significant figures. Companion to `rydberg_relative_agreement`, which
    records the same deviation against the paper's stated 3% budget. -/
theorem rydberg_relative_agreement_tight :
    |rydbergPrediction_1s_2s - hydrogen_1s_2s.value|
      ≤ (54 / 100000) * hydrogen_1s_2s.value := by
  rw [rydbergPrediction_1s_2s_val]
  simp only [hydrogen_1s_2s]
  rw [abs_of_nonneg (by norm_num)]
  norm_num

/-! ## Empirical capstone -/

/-- AWARENESS with A4 at the intended (empirical) witness level: A1, A2, A3 at the
    stub level (as in the stub capstone) and A4 over a real interval benchmark. -/
def IsAwareEmpirical (S : PhysicalAwareSystem) (B : IntervalBenchmark) : Prop :=
  AlphabetizationClosure S ∧
  ThermodynamicGrounding S ∧
  HonestlyClassifies S ∧
  EmpiricallyAnchoredInterval B

/-- **Empirical capstone.** PhysProof satisfies `IsAwareEmpirical` over its real
    nine-entry PDG/CODATA benchmark: the stub A1/A2/A3 witnesses conjoined with the
    genuine empirical A4. Honest scope: A1/A2/A3 are stub-level (see the stub
    capstone's docstrings); A4 is real, with exactly one genuine derived prediction
    (Rydberg, `rydberg_relative_agreement`) among nine entries. -/
theorem physproof_isAware_empirical :
    IsAwareEmpirical physproofSystem pdgCodataBenchmarkEmpirical :=
  ⟨physproof_A1_alphabetization_closure,
   landauer_bekenstein_grounding,
   honest_count_pipeline_live,
   physproof_A4_empirical⟩

end PhysProof.Awareness

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards
namespace PhysProof.Awareness
assert_no_sorry physproof_A4_empirical
assert_no_sorry rydberg_relative_agreement
assert_no_sorry rydberg_relative_agreement_tight
assert_no_sorry physproof_isAware_empirical
assert_pure_kernel physproof_A4_empirical
assert_pure_kernel rydberg_relative_agreement
assert_pure_kernel rydberg_relative_agreement_tight
assert_pure_kernel physproof_isAware_empirical
end PhysProof.Awareness
-- ============================================================
