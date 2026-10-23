/- @dashboard
id: quantum_speed_limit_datum_test
label: Margolus-Levitin Falsifier Chain — the axiom made refutable in form
domain: information_theory
phase: 10
difficulty: easy
blocks:
blockedBy: measurement, consistency, falsifiability, margolus_levitin_foundations
desc: The empirical falsifier chain for the Margolus-Levitin action bound. Given any measurement whose interval is realized by actual orthogonalizing evolutions, the ML axiom predicts every value in it lies at or above pi*hbar/2; contrapositively, a measurement violating that floor refutes the realization premise. The datum stays universally quantified — no concrete action measurement in joule-seconds has been located, so the chain is stated in the one form that is falsifiable without being vacuous.
relevance: The s888 atlas seat found zero axioms in the kernel closure of any datum-bearing validation theorem, and docs/AXIOM-LEDGER.md section 4 asked whether that is structural. This file answers the question for the one zero-coverage axiom that is a real inequality. It is load-bearing in exactly one place — the physical-premise predicate, the hypothesis that measured values arise from genuine orthogonalizing evolutions — because every statement about rational literals is provable by arithmetic alone. The chain therefore shows both what empirical grounding of an axiom would look like and why it is so rare. Domain information_theory gains a falsifier chain but no experiment row.
diffRationale: Two theorems over an abstract Measurement plus positive axiom pins. The first discharges the ML wrapper under a realization hypothesis; the second is its modus tollens via Measurement.falsifies. No @experiment rows, no TestablePrediction instance, no concrete literals — deliberately, since no published quantum-speed-limit action datum quotes a scalar with an uncertainty in joule-seconds. Expected axiom closure is the kernel three plus two project axioms, asserted positively rather than with assert_pure_kernel.
ref: Margolus-Levitin Physica D 120 (1998); Ness et al., Sci. Adv. 7, eabj9119 (2021)
url: https://doi.org/10.1016/S0167-2789(98)00054-2
links:
  - Margolus & Levitin 1998: The maximum speed of dynamical evolution | https://doi.org/10.1016/S0167-2789(98)00054-2 | paper
  - Ness et al. 2021: Observing crossover between quantum speed limits | https://doi.org/10.1126/sciadv.abj9119 | paper
integrity: 100
findings: 0
contagion: 0
-/

/- PLAIN
The Margolus-Levitin bound says a quantum system needs a minimum amount of "energy times time" to change into something completely different — you cannot flip a state faster than its energy budget allows. In this library that bound is an assumption, not a proof, so the honest question is what measurement could ever knock it down. This file writes that trap: if someone hands us a measured energy-times-time value that dips below the floor, and if those measured values really do come from genuine state-flips, then the assumption is refuted. It is a spring-loaded trap built and left armed, with no bait in it yet — no published experiment quotes the number in the units the trap needs.
confidence: 84
breaks: The trap image undersells that the escape hatch is the realization premise, not the floor: a sub-floor reading would first be read as "those values did not come from real state-flips", and only a physicist, not the kernel, can decide which horn to take.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="10" y1="56" x2="70" y2="56" stroke="var(--text2)"/>
  <line x1="10" y1="40" x2="70" y2="40" stroke="var(--green)" stroke-width="2.4" stroke-dasharray="5 3"/>
  <text x="12" y="36" font-size="7" fill="var(--green)" stroke="none">πℏ/2</text>
  <rect x="24" y="26" width="12" height="14" stroke="var(--text2)"/>
  <rect x="46" y="18" width="12" height="22" stroke="var(--text2)"/>
  <path d="M30 62 L30 50" stroke="var(--amber)" stroke-width="2.2"/>
  <polyline points="26,54 30,50 34,54" stroke="var(--amber)" stroke-width="2.2"/>
  <circle cx="52" cy="66" r="3" stroke="var(--text2)" stroke-dasharray="2 2"/>
</svg>
-/
import PhysProof.Validation.TestablePrediction
import PhysProof.Validation.Falsifiability
import PhysProof.Foundations.InformationThermodynamics.MargolusLevitin
import PhysProof.Util.AssertNotAxiom
import PhysProof.Util.AssertPureKernel
import Mathlib.Util.AssertNoSorry

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- The @dashboard / PLAIN blocks above carry long prose lines (session 269).
set_option linter.style.longLine false
namespace PhysProof

open PhysProof.Axioms

/-! # Making the Margolus-Levitin axiom refutable in form

`margolus_levitin_action_lower_bound_axiom` (`Axioms/MathLibDebt.lean`) asserts that any
orthogonalizing evolution satisfies `⟨E⟩ · τ ≥ π ℏ / 2`. It is one of the project's
principled Mathlib-debt axioms, and — per `docs/AXIOM-LEDGER.md` §4 — the only
zero-coverage axiom that is a genuine inequality rather than an opaque placeholder.

**What empirical grounding of an axiom looks like.** A measured action value cannot refute
the axiom by itself, because nothing in the theory says a given number *came from* an
orthogonalizing evolution. `OrthogonalizingEvolution` carries an uninterpreted field
`arises : ArisesFromOrthogonalizingEvolution E τ`, and nothing inhabits it. So the honest
chain quantifies over the datum and takes the realization as an explicit premise:

    (∀ x in the datum's interval, some orthogonalizing evolution realizes x)
      → the datum lies at or above π ℏ / 2

and contrapositively, a datum dipping below the floor refutes that premise. This is the one
place the axiom is empirically load-bearing: every statement about rational literals in this
library is provable by arithmetic alone, so the *physical premise predicate* — not the
inequality — is where the world gets a vote.

**Why the datum stays abstract.** Fixing a concrete measurement would make the second
theorem's antecedent refutable in-file, which is the s725 vacuous-antecedent class (repaired
at `Validation/ParticlePhysics/SpectralTest.lean:419-431`, where a
`¬consistentWith → ¬T` shape was provable from the in-file consistency fact alone, leaving
the hypothesis as dead weight). Here the polarity is the reverse: because `m` is
universally quantified and no concrete measurement is fixed, the antecedent is genuinely
open, and the pair is falsifiable in form without being vacuous.

**What would close it (F1b).** An action datum in joule-seconds with a scalar and an
uncertainty, taken in the ML-limited regime — a saturating point would satisfy the positive
lock trivially. Ness et al. 2021 (Sci. Adv. 7, eabj9119) observe the MT/ML crossover but
publish no such scalar; Bason et al. 2012 was not obtained. Note also that
`piHbarHalfJouleSeconds` is exactly `π ℏ / 2 = h / 4` with the SI-exact `h`
(`piHbarHalfJouleSeconds_eq_planck_div_four`, s919), so the chain's floor carries no
rounding: a datum is adjudicated against the Margolus-Levitin floor itself, and a
saturating datum sits exactly on it. Until s919 this note called the constant a 5-digit
truncation; it was in fact `1.6566 × 10⁻³⁴` J·s, rounded UP about `5 × 10⁻⁵` relative
above `h / 4`, so a narrow datum at true saturation would have satisfied the hypothesis of
`ml_falsified_by_sub_threshold_datum` and wrongly refuted the realization premise.

## Theorems
- `ml_axiom_predicts_action_datum_in_Ici` : the positive direction, under the realization
  premise. Consumes the ML axiom through the Foundations wrapper.
- `ml_falsified_by_sub_threshold_datum` : the modus tollens, via `Measurement.falsifies`.

## Axiom closure
Deliberately NOT `assert_pure_kernel`. The pins below assert positively that both project
axioms appear: `margolus_levitin_action_lower_bound_axiom` enters through the wrapper, and
`ArisesFromOrthogonalizingEvolution` rides in through the `arises` field of the structure
named in the binder. A chain that did not carry them would not be testing the axiom.
-/

/-- **The ML axiom predicts that a realized action datum clears the floor.**

    If every value in the measurement's interval is the action product `⟨E⟩ · τ` of some
    genuine orthogonalizing evolution, then the whole interval lies in
    `[π ℏ / 2, ∞)` — the measurement is consistent with the Margolus-Levitin bound.

    The realization hypothesis `hT` is the physical content; the inequality itself comes
    from the axiom, through `InformationThermodynamics.margolus_levitin_action_lower_bound`. -/
theorem ml_axiom_predicts_action_datum_in_Ici (m : Measurement)
    (hT : ∀ x ∈ m.interval, ∃ e : OrthogonalizingEvolution,
      e.meanEnergyJoules * e.durationSeconds = x) :
    m.consistentWith (Set.Ici piHbarHalfJouleSeconds) := by
  intro x hx
  obtain ⟨e, he⟩ := hT x hx
  rw [Set.mem_Ici, ← he]
  exact InformationThermodynamics.margolus_levitin_action_lower_bound e

/-- **A sub-threshold action datum refutes the realization premise.**

    The modus tollens of the above, via `Measurement.falsifies`. If a measurement's interval
    is *not* contained in `[π ℏ / 2, ∞)` — some value dips below the Margolus-Levitin floor
    — then it is false that every value in that interval arises from an orthogonalizing
    evolution.

    **Reading the refutation honestly.** The conclusion negates the *premise*, not the
    axiom. A physicist facing a real sub-floor datum has two horns: the measured values did
    not come from genuine orthogonalizing evolutions (mis-measurement, wrong regime, an
    evolution that never reaches orthogonality), or the Margolus-Levitin bound itself fails.
    The kernel cannot choose between them; it can only certify that the conjunction is
    untenable. That is the most an axiom-grounding chain can honestly deliver. -/
theorem ml_falsified_by_sub_threshold_datum (m : Measurement)
    (hViolation : ¬ m.consistentWith (Set.Ici piHbarHalfJouleSeconds)) :
    ¬ (∀ x ∈ m.interval, ∃ e : OrthogonalizingEvolution,
      e.meanEnergyJoules * e.durationSeconds = x) :=
  Measurement.falsifies (fun hT => ml_axiom_predicts_action_datum_in_Ici m hT) hViolation

#check ml_axiom_predicts_action_datum_in_Ici
#check ml_falsified_by_sub_threshold_datum

/-! ## Pure-kernel derivation of the exact SI `h / 4` floor and datum characterization -/

/-- The exact 2019-SI Margolus–Levitin action floor `π ℏ / 2 = h / 4` in J·s,
    computed directly from `h = (662607015 / 10⁸) × 10⁻³⁴` J·s. -/
noncomputable def qsl_datum_planckActionFloorJouleSeconds : ℝ :=
  (662607015 / 100000000) * (10 : ℝ) ^ (-34 : ℤ) / 4

/-- **Derived SI `h / 4` floor and saturation-point lock (pure kernel).**
    Connects the threshold constant `piHbarHalfJouleSeconds` used in the datum
    falsifier chain to the exact SI `h / 4` formula
    `qsl_datum_planckActionFloorJouleSeconds`
    (`InformationThermodynamics.piHbarHalfJouleSeconds_eq_planck_div_four`),
    proves that the exact saturation point `h / 4` lies in the theoretical bound
    `Set.Ici piHbarHalfJouleSeconds` while sitting strictly below the pre-s919
    rounded-up value `1.6566 × 10⁻³⁴` J·s, and bundles the `> 10⁻³⁴` J·s
    magnitude floor and the rational `(π/2) × (2/π)` reciprocal lock. -/
theorem qsl_datum_planck_floor_threshold_matches_derived :
    piHbarHalfJouleSeconds = qsl_datum_planckActionFloorJouleSeconds ∧
    Set.Ici piHbarHalfJouleSeconds = Set.Ici qsl_datum_planckActionFloorJouleSeconds ∧
    qsl_datum_planckActionFloorJouleSeconds ∈ Set.Ici piHbarHalfJouleSeconds ∧
    qsl_datum_planckActionFloorJouleSeconds <
      (16566 / 10000) * (10 : ℝ) ^ (-34 : ℤ) ∧
    piHbarHalfJouleSeconds > (1 : ℝ) * (10 : ℝ) ^ (-34 : ℤ) ∧
    ((15708 : ℚ) / 10000) * ((6366 : ℚ) / 10000) ∈
      Set.Icc ((998 : ℚ) / 1000) ((1002 : ℚ) / 1000) := by
  have heq : piHbarHalfJouleSeconds = qsl_datum_planckActionFloorJouleSeconds :=
    InformationThermodynamics.piHbarHalfJouleSeconds_eq_planck_div_four
  refine ⟨heq, congrArg Set.Ici heq, ?_, ?_,
    InformationThermodynamics.margolus_levitin_threshold_above_one,
    InformationThermodynamics.lloyd_ceiling_from_margolus_levitin_rational⟩
  · rw [Set.mem_Ici, heq]
  · unfold qsl_datum_planckActionFloorJouleSeconds
    norm_num

/-- **Derived pure-kernel characterization of datum consistency and falsification
    at the exact SI `h / 4` floor.**
    For any `m : Measurement`, consistency with `Set.Ici piHbarHalfJouleSeconds`
    is equivalent to the lower 1σ edge `(m.value : ℝ) − m.uncertainty` clearing
    the derived `h / 4` floor `qsl_datum_planckActionFloorJouleSeconds`, and any
    violation implies the lower 1σ edge dips strictly below `h / 4`. -/
theorem qsl_datum_consistency_and_falsifier_matches_derived (m : Measurement) :
    (m.consistentWith (Set.Ici piHbarHalfJouleSeconds) ↔
      qsl_datum_planckActionFloorJouleSeconds ≤ (m.value : ℝ) - m.uncertainty) ∧
    (¬ m.consistentWith (Set.Ici piHbarHalfJouleSeconds) →
      (m.value : ℝ) - m.uncertainty < qsl_datum_planckActionFloorJouleSeconds) := by
  have heq : piHbarHalfJouleSeconds = qsl_datum_planckActionFloorJouleSeconds :=
    InformationThermodynamics.piHbarHalfJouleSeconds_eq_planck_div_four
  have hiff : m.consistentWith (Set.Ici piHbarHalfJouleSeconds) ↔
      qsl_datum_planckActionFloorJouleSeconds ≤ (m.value : ℝ) - m.uncertainty := by
    change Set.Icc ((m.value : ℝ) - m.uncertainty) ((m.value : ℝ) + m.uncertainty) ⊆
        Set.Ici piHbarHalfJouleSeconds ↔
      qsl_datum_planckActionFloorJouleSeconds ≤ (m.value : ℝ) - m.uncertainty
    rw [heq, Set.Icc_subset_Ici_iff m.interval_nonempty]
  refine ⟨hiff, fun hnot => lt_of_not_ge (mt hiff.mpr hnot)⟩

/-- The exact 2019-SI Planck constant `h = (662607015 / 10⁸) × 10⁻³⁴` J·s. -/
noncomputable def qsl_dat_w7_planckConstantJouleSeconds : ℝ :=
  (662607015 / 100000000) * (10 : ℝ) ^ (-34 : ℤ)

/-- The exact 2019-SI Lloyd reciprocal action factor `2 / (π ℏ) = 4 / h` in `(J·s)⁻¹`. -/
noncomputable def qsl_dat_w7_lloydReciprocalFloorPerJouleSecond : ℝ :=
  4 / qsl_dat_w7_planckConstantJouleSeconds

/-- **Derived 2019-SI Planck quarter-action and Lloyd reciprocity lock (pure kernel).**
    Connects `piHbarHalfJouleSeconds` to `qsl_dat_w7_planckConstantJouleSeconds / 4`,
    the fourfold action identity `4 * piHbarHalfJouleSeconds = h`, the exact reciprocal
    identity `piHbarHalfJouleSeconds * (4 / h) = 1`, the s919 positivity and rounding guards
    (`piHbarHalfJouleSeconds_pos`, `piHbarHalfJouleSeconds_le_planck_div_four`), and
    strict containment of `piHbarHalfJouleSeconds` in `(10⁻³⁴, 1.6566 × 10⁻³⁴)` J·s. -/
theorem qsl_dat_w7_si_planck_quarter_and_reciprocity_matches_derived :
    piHbarHalfJouleSeconds = qsl_dat_w7_planckConstantJouleSeconds / 4 ∧
    4 * piHbarHalfJouleSeconds = qsl_dat_w7_planckConstantJouleSeconds ∧
    piHbarHalfJouleSeconds * qsl_dat_w7_lloydReciprocalFloorPerJouleSecond = 1 ∧
    (0 : ℝ) < piHbarHalfJouleSeconds ∧
    piHbarHalfJouleSeconds ≤ qsl_dat_w7_planckConstantJouleSeconds / 4 ∧
    piHbarHalfJouleSeconds ∈
      Set.Ioo ((1 : ℝ) * (10 : ℝ) ^ (-34 : ℤ))
        ((16566 / 10000) * (10 : ℝ) ^ (-34 : ℤ)) := by
  have heq : piHbarHalfJouleSeconds = qsl_dat_w7_planckConstantJouleSeconds / 4 :=
    InformationThermodynamics.piHbarHalfJouleSeconds_eq_planck_div_four
  refine ⟨heq, ?_, ?_, InformationThermodynamics.piHbarHalfJouleSeconds_pos,
    InformationThermodynamics.piHbarHalfJouleSeconds_le_planck_div_four, ?_⟩
  · rw [heq]
    ring
  · rw [heq]
    unfold qsl_dat_w7_lloydReciprocalFloorPerJouleSecond qsl_dat_w7_planckConstantJouleSeconds
    norm_num
  · rw [Set.mem_Ioo]
    refine ⟨InformationThermodynamics.margolus_levitin_threshold_above_one, ?_⟩
    rw [heq]
    unfold qsl_dat_w7_planckConstantJouleSeconds
    norm_num

/-- **Derived saturating-datum and sub-threshold falsification equivalence (pure kernel).**
    For any `m : Measurement`, consistency with `Set.Ici piHbarHalfJouleSeconds` holds iff
    every point in `m.interval` clears `h / 4`, any datum whose lower 1σ edge saturates `h / 4`
    is consistent with `Set.Ici piHbarHalfJouleSeconds` and contains `piHbarHalfJouleSeconds`
    in `m.interval` while sitting strictly below the pre-s919 rounded-up value
    `1.6566 × 10⁻³⁴` J·s, and a sub-threshold lower 1σ edge is equivalent to
    `¬ m.consistentWith (Set.Ici piHbarHalfJouleSeconds)`. -/
theorem qsl_dat_w7_saturating_and_sub_threshold_datum_matches_derived (m : Measurement) :
    (m.consistentWith (Set.Ici piHbarHalfJouleSeconds) ↔
      ∀ x ∈ m.interval, qsl_dat_w7_planckConstantJouleSeconds / 4 ≤ x) ∧
    ((m.value : ℝ) - m.uncertainty = qsl_dat_w7_planckConstantJouleSeconds / 4 →
      m.consistentWith (Set.Ici piHbarHalfJouleSeconds) ∧
      piHbarHalfJouleSeconds ∈ m.interval ∧
      (m.value : ℝ) - m.uncertainty < (16566 / 10000) * (10 : ℝ) ^ (-34 : ℤ)) ∧
    ((m.value : ℝ) - m.uncertainty < qsl_dat_w7_planckConstantJouleSeconds / 4 ↔
      ¬ m.consistentWith (Set.Ici piHbarHalfJouleSeconds)) := by
  have heq : piHbarHalfJouleSeconds = qsl_dat_w7_planckConstantJouleSeconds / 4 :=
    InformationThermodynamics.piHbarHalfJouleSeconds_eq_planck_div_four
  have hcons := (qsl_datum_consistency_and_falsifier_matches_derived m).1
  change m.consistentWith (Set.Ici piHbarHalfJouleSeconds) ↔
    qsl_dat_w7_planckConstantJouleSeconds / 4 ≤ (m.value : ℝ) - m.uncertainty at hcons
  refine ⟨?_, ?_, ?_⟩
  · change (∀ x ∈ m.interval, x ∈ Set.Ici piHbarHalfJouleSeconds) ↔ _
    simp only [Set.mem_Ici, heq]
  · intro hsat
    refine ⟨hcons.mpr (le_of_eq hsat.symm), ?_, ?_⟩
    · rw [Measurement.interval, Set.mem_Icc, heq, hsat]
      have hu : (0 : ℝ) ≤ m.uncertainty := by exact_mod_cast m.uncertainty_nonneg
      refine ⟨le_refl _, ?_⟩
      linarith
    · rw [hsat]
      unfold qsl_dat_w7_planckConstantJouleSeconds
      norm_num
  · rw [hcons, not_le]

#check qsl_datum_planckActionFloorJouleSeconds
#check qsl_datum_planck_floor_threshold_matches_derived
#check qsl_datum_consistency_and_falsifier_matches_derived
#check qsl_dat_w7_planckConstantJouleSeconds
#check qsl_dat_w7_lloydReciprocalFloorPerJouleSecond
#check qsl_dat_w7_si_planck_quarter_and_reciprocity_matches_derived
#check qsl_dat_w7_saturating_and_sub_threshold_datum_matches_derived
example : piHbarHalfJouleSeconds = qsl_datum_planckActionFloorJouleSeconds :=
  qsl_datum_planck_floor_threshold_matches_derived.1
example : piHbarHalfJouleSeconds * qsl_dat_w7_lloydReciprocalFloorPerJouleSecond = 1 :=
  qsl_dat_w7_si_planck_quarter_and_reciprocity_matches_derived.2.2.1
assert_pure_kernel qsl_datum_planck_floor_threshold_matches_derived
assert_pure_kernel qsl_datum_consistency_and_falsifier_matches_derived
assert_pure_kernel qsl_dat_w7_planckConstantJouleSeconds
assert_pure_kernel qsl_dat_w7_lloydReciprocalFloorPerJouleSecond
assert_pure_kernel qsl_dat_w7_si_planck_quarter_and_reciprocity_matches_derived
assert_pure_kernel qsl_dat_w7_saturating_and_sub_threshold_datum_matches_derived

/-- Pure-kernel Margolus-Levitin minimum orthogonalization duration `τ_min(E) = (π ℏ / 2) / E`
    in seconds at mean energy `E` joules. -/
noncomputable def qsl_dat_s989_minDurationSeconds (E : ℝ) : ℝ :=
  piHbarHalfJouleSeconds / E

/-- Pure-kernel Lloyd maximum orthogonalization rate `R_max(E) = E / (π ℏ / 2)`
    in operations per second at mean energy `E` joules. -/
noncomputable def qsl_dat_s989_maxOpsPerSecond (E : ℝ) : ℝ :=
  E / piHbarHalfJouleSeconds

/-- Pre-s919 rounded-up action constant `1.6566 × 10⁻³⁴` J·s that sat `8.24625 × 10⁻³⁹` J·s
    above the exact SI `h / 4` floor. -/
noncomputable def qsl_dat_s989_legacyRoundedFloorJouleSeconds : ℝ :=
  (16566 / 10000) * (10 : ℝ) ^ (-34 : ℤ)

/-- **Derived Margolus-Levitin energy-duration reciprocity and unit-joule Lloyd rate enclosure (pure kernel).**
    Proves that `qsl_dat_s989_maxOpsPerSecond E = E * (4 / h)`, that for any `E ≠ 0`
    `E * τ_min(E) = π ℏ / 2` and `τ_min(E) * R_max(E) = 1`, and that the unit-joule
    Lloyd operation ceiling `4 / h` lies in `[6.03676 × 10³³, 6.03677 × 10³³]` `(J·s)⁻¹`. -/
theorem qsl_dat_s989_energy_time_reciprocity_and_unit_joule_rate_matches_derived :
    (∀ E : ℝ, qsl_dat_s989_maxOpsPerSecond E =
      E * qsl_dat_w7_lloydReciprocalFloorPerJouleSecond) ∧
    (∀ E : ℝ, E ≠ 0 →
      E * qsl_dat_s989_minDurationSeconds E = piHbarHalfJouleSeconds ∧
      qsl_dat_s989_minDurationSeconds E * qsl_dat_s989_maxOpsPerSecond E = 1) ∧
    qsl_dat_s989_maxOpsPerSecond 1 = qsl_dat_w7_lloydReciprocalFloorPerJouleSecond ∧
    qsl_dat_w7_lloydReciprocalFloorPerJouleSecond ∈
      Set.Icc ((603676 / 100000) * (10 : ℝ) ^ (33 : ℤ))
        ((603677 / 100000) * (10 : ℝ) ^ (33 : ℤ)) := by
  have heq : piHbarHalfJouleSeconds = qsl_dat_w7_planckConstantJouleSeconds / 4 :=
    InformationThermodynamics.piHbarHalfJouleSeconds_eq_planck_div_four
  have hpos : piHbarHalfJouleSeconds ≠ 0 :=
    ne_of_gt InformationThermodynamics.piHbarHalfJouleSeconds_pos
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro E
    unfold qsl_dat_s989_maxOpsPerSecond qsl_dat_w7_lloydReciprocalFloorPerJouleSecond
    rw [heq]
    ring
  · intro E hE
    unfold qsl_dat_s989_minDurationSeconds qsl_dat_s989_maxOpsPerSecond
    refine ⟨mul_div_cancel₀ _ hE, ?_⟩
    field_simp [hE, hpos]
  · unfold qsl_dat_s989_maxOpsPerSecond qsl_dat_w7_lloydReciprocalFloorPerJouleSecond
    rw [heq]
    ring
  · unfold qsl_dat_w7_lloydReciprocalFloorPerJouleSecond qsl_dat_w7_planckConstantJouleSeconds
    rw [Set.mem_Icc]
    constructor <;> norm_num

/-- **Derived pre-s919 rounding gap `8.24625 × 10⁻³⁹` J·s and false-rejection guard for saturating data (pure kernel).**
    Computes the exact upward rounding excess
    `1.6566 × 10⁻³⁴ − h / 4 = (824625 / 10¹⁰) × 10⁻³⁴` J·s of the pre-s919 constant and
    proves that any measurement `m` whose lower 1σ edge saturates the true `h / 4` floor
    is consistent with `Set.Ici piHbarHalfJouleSeconds` while failing consistency with
    `Set.Ici qsl_dat_s989_legacyRoundedFloorJouleSeconds`. -/
theorem qsl_dat_s989_legacy_rounding_gap_and_saturating_false_rejection_matches_derived
    (m : Measurement) :
    qsl_dat_s989_legacyRoundedFloorJouleSeconds - piHbarHalfJouleSeconds =
      (824625 / 10 ^ 10) * (10 : ℝ) ^ (-34 : ℤ) ∧
    piHbarHalfJouleSeconds < qsl_dat_s989_legacyRoundedFloorJouleSeconds ∧
    ((m.value : ℝ) - m.uncertainty = piHbarHalfJouleSeconds →
      m.consistentWith (Set.Ici piHbarHalfJouleSeconds) ∧
      ¬ m.consistentWith (Set.Ici qsl_dat_s989_legacyRoundedFloorJouleSeconds)) := by
  have heq : piHbarHalfJouleSeconds = qsl_dat_w7_planckConstantJouleSeconds / 4 :=
    InformationThermodynamics.piHbarHalfJouleSeconds_eq_planck_div_four
  have hlt : piHbarHalfJouleSeconds < qsl_dat_s989_legacyRoundedFloorJouleSeconds := by
    rw [heq]
    unfold qsl_dat_w7_planckConstantJouleSeconds qsl_dat_s989_legacyRoundedFloorJouleSeconds
    norm_num
  refine ⟨?_, hlt, ?_⟩
  · rw [heq]
    unfold qsl_dat_w7_planckConstantJouleSeconds qsl_dat_s989_legacyRoundedFloorJouleSeconds
    norm_num
  · intro hsat
    have hsat' : (m.value : ℝ) - m.uncertainty = qsl_dat_w7_planckConstantJouleSeconds / 4 := by
      rw [← heq]
      exact hsat
    refine ⟨((qsl_dat_w7_saturating_and_sub_threshold_datum_matches_derived m).2.1 hsat').1, ?_⟩
    intro hlegacy
    have hmem : (m.value : ℝ) - m.uncertainty ∈ m.interval := by
      rw [Measurement.interval, Set.mem_Icc]
      have hu : (0 : ℝ) ≤ m.uncertainty := by exact_mod_cast m.uncertainty_nonneg
      exact ⟨le_refl _, by linarith⟩
    have hge := hlegacy hmem
    rw [Set.mem_Ici, hsat] at hge
    linarith

#check qsl_dat_s989_minDurationSeconds
#check qsl_dat_s989_maxOpsPerSecond
#check qsl_dat_s989_legacyRoundedFloorJouleSeconds
#check qsl_dat_s989_energy_time_reciprocity_and_unit_joule_rate_matches_derived
#check qsl_dat_s989_legacy_rounding_gap_and_saturating_false_rejection_matches_derived
assert_pure_kernel qsl_dat_s989_minDurationSeconds
assert_pure_kernel qsl_dat_s989_maxOpsPerSecond
assert_pure_kernel qsl_dat_s989_legacyRoundedFloorJouleSeconds
assert_pure_kernel qsl_dat_s989_energy_time_reciprocity_and_unit_joule_rate_matches_derived
assert_pure_kernel qsl_dat_s989_legacy_rounding_gap_and_saturating_false_rejection_matches_derived

/-- **Derived inverse-energy duration scaling, four-step Planck-quantum identity, and `1` J minimum duration enclosure (pure kernel).**
    Proves that at unit energy `E = 1` J the Margolus-Levitin minimum orthogonalization
    duration equals the action floor (`qsl_dat_s989_minDurationSeconds 1 = piHbarHalfJouleSeconds`),
    four orthogonal steps at `1` J span one full Planck quantum
    (`4 * qsl_dat_s989_minDurationSeconds 1 = qsl_dat_w7_planckConstantJouleSeconds`),
    scaling the energy by any `k ≠ 0` scales the minimum duration by `1 / k` and the
    maximum rate by `k`, and the unit-joule minimum duration lies strictly inside
    `[1.656517537 × 10⁻³⁴, 1.656517538 × 10⁻³⁴]` s. -/
theorem qsl_dat_s993_min_duration_scaling_and_unit_energy_enclosure_matches_derived :
    qsl_dat_s989_minDurationSeconds 1 = piHbarHalfJouleSeconds ∧
    4 * qsl_dat_s989_minDurationSeconds 1 = qsl_dat_w7_planckConstantJouleSeconds ∧
    (∀ E k : ℝ, k ≠ 0 →
      qsl_dat_s989_minDurationSeconds (k * E) = qsl_dat_s989_minDurationSeconds E / k ∧
      qsl_dat_s989_maxOpsPerSecond (k * E) = k * qsl_dat_s989_maxOpsPerSecond E) ∧
    qsl_dat_s989_minDurationSeconds 1 ∈
      Set.Icc ((1656517537 / 10 ^ 9) * (10 : ℝ) ^ (-34 : ℤ))
        ((1656517538 / 10 ^ 9) * (10 : ℝ) ^ (-34 : ℤ)) := by
  have heq : piHbarHalfJouleSeconds = qsl_dat_w7_planckConstantJouleSeconds / 4 :=
    InformationThermodynamics.piHbarHalfJouleSeconds_eq_planck_div_four
  refine ⟨by unfold qsl_dat_s989_minDurationSeconds; ring, ?_, ?_, ?_⟩
  · unfold qsl_dat_s989_minDurationSeconds
    rw [heq]
    ring
  · intro E k _
    unfold qsl_dat_s989_minDurationSeconds qsl_dat_s989_maxOpsPerSecond
    constructor <;> ring
  · unfold qsl_dat_s989_minDurationSeconds
    rw [heq, Set.mem_Icc]
    unfold qsl_dat_w7_planckConstantJouleSeconds
    constructor <;> norm_num

/-- **Derived relative rounding excess (`6597 / 132521403 ≈ 4.978 × 10⁻⁵`) and strict-interior `[h/4, 1.6566 × 10⁻³⁴)` false-rejection guard (pure kernel).**
    Proves that the relative upward rounding error
    `(qsl_dat_s989_legacyRoundedFloorJouleSeconds - piHbarHalfJouleSeconds) / piHbarHalfJouleSeconds`
    equals `6597 / 132521403` and lies in `[4.978 × 10⁻⁵, 4.979 × 10⁻⁵]`, and that EVERY
    measurement `m` whose lower `1σ` edge lies in the half-open rounding gap
    `Set.Ico piHbarHalfJouleSeconds qsl_dat_s989_legacyRoundedFloorJouleSeconds` is consistent
    with the exact `h / 4` floor while failing consistency with the pre-s919 rounded constant. -/
theorem qsl_dat_s993_relative_rounding_excess_and_half_gap_datum_matches_derived
    (m : Measurement) :
    (qsl_dat_s989_legacyRoundedFloorJouleSeconds - piHbarHalfJouleSeconds) /
      piHbarHalfJouleSeconds = 6597 / 132521403 ∧
    (qsl_dat_s989_legacyRoundedFloorJouleSeconds - piHbarHalfJouleSeconds) /
      piHbarHalfJouleSeconds ∈ Set.Icc (4978 / 10 ^ 8 : ℝ) (4979 / 10 ^ 8 : ℝ) ∧
    ((m.value : ℝ) - m.uncertainty ∈
      Set.Ico piHbarHalfJouleSeconds qsl_dat_s989_legacyRoundedFloorJouleSeconds →
      m.consistentWith (Set.Ici piHbarHalfJouleSeconds) ∧
      ¬ m.consistentWith (Set.Ici qsl_dat_s989_legacyRoundedFloorJouleSeconds)) := by
  have heq : piHbarHalfJouleSeconds = qsl_dat_w7_planckConstantJouleSeconds / 4 :=
    InformationThermodynamics.piHbarHalfJouleSeconds_eq_planck_div_four
  refine ⟨?_, ?_, ?_⟩
  · rw [heq]
    unfold qsl_dat_w7_planckConstantJouleSeconds qsl_dat_s989_legacyRoundedFloorJouleSeconds
    norm_num
  · rw [heq, Set.mem_Icc]
    unfold qsl_dat_w7_planckConstantJouleSeconds qsl_dat_s989_legacyRoundedFloorJouleSeconds
    constructor <;> norm_num
  · intro hmem_ico
    rw [Set.mem_Ico] at hmem_ico
    refine ⟨?_, ?_⟩
    · intro x hx
      rw [Measurement.interval, Set.mem_Icc] at hx
      rw [Set.mem_Ici]
      linarith [hx.1, hmem_ico.1]
    · intro hlegacy
      have hmem : (m.value : ℝ) - m.uncertainty ∈ m.interval := by
        rw [Measurement.interval, Set.mem_Icc]
        have hu : (0 : ℝ) ≤ m.uncertainty := by exact_mod_cast m.uncertainty_nonneg
        exact ⟨le_refl _, by linarith⟩
      have hge := hlegacy hmem
      rw [Set.mem_Ici] at hge
      linarith [hmem_ico.2]

#check qsl_dat_s993_min_duration_scaling_and_unit_energy_enclosure_matches_derived
#check qsl_dat_s993_relative_rounding_excess_and_half_gap_datum_matches_derived
assert_pure_kernel qsl_dat_s993_min_duration_scaling_and_unit_energy_enclosure_matches_derived
assert_pure_kernel qsl_dat_s993_relative_rounding_excess_and_half_gap_datum_matches_derived

/-! ## Wave 19 (s997): Lloyd rate additivity, duration–rate reciprocal lock & midpoint gap datum -/

/-- **Derived additivity of `qsl_dat_s989_maxOpsPerSecond`, reciprocal duration–rate product, and `[1, 2]` J band.**
    Proves that `qsl_dat_s989_maxOpsPerSecond` is additive (`maxOps(E₁ + E₂) = maxOps(E₁) + maxOps(E₂)`)
    and homogeneous (`maxOps(α E) = α · maxOps(E)`), proves the exact reciprocal identity
    `qsl_dat_s989_minDurationSeconds ΔE * qsl_dat_s989_maxOpsPerSecond ΔE = 1` for every `ΔE ≠ 0`,
    and shows that across the `[1, 2]` J energy band `qsl_dat_s989_maxOpsPerSecond E` lies inside
    `[6.036760 × 10³³, 1.2073522 × 10³⁴]` ops/s. -/
theorem qsl_dat_s997_max_ops_additivity_and_duration_product_matches_derived :
    (∀ E₁ E₂ : ℝ,
      qsl_dat_s989_maxOpsPerSecond (E₁ + E₂) =
        qsl_dat_s989_maxOpsPerSecond E₁ + qsl_dat_s989_maxOpsPerSecond E₂) ∧
    (∀ α E : ℝ,
      qsl_dat_s989_maxOpsPerSecond (α * E) = α * qsl_dat_s989_maxOpsPerSecond E) ∧
    (∀ ΔE : ℝ, ΔE ≠ 0 →
      qsl_dat_s989_minDurationSeconds ΔE * qsl_dat_s989_maxOpsPerSecond ΔE = 1) ∧
    (∀ E ∈ Set.Icc (1 : ℝ) 2,
      qsl_dat_s989_maxOpsPerSecond E ∈
        Set.Icc (6036760 * 10 ^ 27 : ℝ) (12073522 * 10 ^ 27 : ℝ)) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro E₁ E₂
    unfold qsl_dat_s989_maxOpsPerSecond
    ring
  · intro α E
    unfold qsl_dat_s989_maxOpsPerSecond
    ring
  · intro ΔE hE
    exact (qsl_dat_s989_energy_time_reciprocity_and_unit_joule_rate_matches_derived.2.1 ΔE hE).2
  · intro E hE
    have hrate := qsl_dat_s989_energy_time_reciprocity_and_unit_joule_rate_matches_derived.1 E
    have htight :
        (6036760 * 10 ^ 27 : ℝ) ≤ qsl_dat_w7_lloydReciprocalFloorPerJouleSecond ∧
          qsl_dat_w7_lloydReciprocalFloorPerJouleSecond ≤ (6036761 * 10 ^ 27 : ℝ) := by
      unfold qsl_dat_w7_lloydReciprocalFloorPerJouleSecond qsl_dat_w7_planckConstantJouleSeconds
      constructor <;> norm_num
    rw [Set.mem_Icc] at hE ⊢
    rw [hrate]
    constructor <;> nlinarith [hE.1, hE.2, htight.1, htight.2]

/-- **Derived legacy-to-exact floor ratio (`132528000 / 132521403`) and rounding-gap midpoint witness.**
    Proves that `qsl_dat_s989_legacyRoundedFloorJouleSeconds / piHbarHalfJouleSeconds = 132528000 / 132521403`
    and lies in `[1.000049, 1.000050]`, evaluates the exact arithmetic midpoint of the s919
    rounding gap `(piHbarHalfJouleSeconds + qsl_dat_s989_legacyRoundedFloorJouleSeconds) / 2`
    to `265049403 / (16 * 10 ^ 41) ∈ [1.6565587 × 10⁻³⁴, 1.6565588 × 10⁻³⁴]` J·s, and proves
    that this midpoint satisfies the exact `h / 4` floor (`∈ Set.Ici piHbarHalfJouleSeconds`)
    while violating the pre-s919 rounded constant (`∉ Set.Ici qsl_dat_s989_legacyRoundedFloorJouleSeconds`). -/
theorem qsl_dat_s997_legacy_floor_ratio_and_midpoint_datum_witness_matches_derived :
    qsl_dat_s989_legacyRoundedFloorJouleSeconds / piHbarHalfJouleSeconds =
      132528000 / 132521403 ∧
    qsl_dat_s989_legacyRoundedFloorJouleSeconds / piHbarHalfJouleSeconds ∈
      Set.Icc (1000049 / 10 ^ 6 : ℝ) (1000050 / 10 ^ 6 : ℝ) ∧
    (piHbarHalfJouleSeconds + qsl_dat_s989_legacyRoundedFloorJouleSeconds) / 2 =
      265049403 / (16 * 10 ^ 41) ∧
    (piHbarHalfJouleSeconds + qsl_dat_s989_legacyRoundedFloorJouleSeconds) / 2 ∈
      Set.Icc (16565587 / 10 ^ 41 : ℝ) (16565588 / 10 ^ 41 : ℝ) ∧
    (piHbarHalfJouleSeconds + qsl_dat_s989_legacyRoundedFloorJouleSeconds) / 2 ∈
      Set.Ici piHbarHalfJouleSeconds ∧
    (piHbarHalfJouleSeconds + qsl_dat_s989_legacyRoundedFloorJouleSeconds) / 2 ∉
      Set.Ici qsl_dat_s989_legacyRoundedFloorJouleSeconds := by
  have heq : piHbarHalfJouleSeconds = qsl_dat_w7_planckConstantJouleSeconds / 4 :=
    InformationThermodynamics.piHbarHalfJouleSeconds_eq_planck_div_four
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · rw [heq]
    unfold qsl_dat_w7_planckConstantJouleSeconds qsl_dat_s989_legacyRoundedFloorJouleSeconds
    norm_num
  · rw [heq, Set.mem_Icc]
    unfold qsl_dat_w7_planckConstantJouleSeconds qsl_dat_s989_legacyRoundedFloorJouleSeconds
    constructor <;> norm_num
  · rw [heq]
    unfold qsl_dat_w7_planckConstantJouleSeconds qsl_dat_s989_legacyRoundedFloorJouleSeconds
    norm_num
  · rw [heq, Set.mem_Icc]
    unfold qsl_dat_w7_planckConstantJouleSeconds qsl_dat_s989_legacyRoundedFloorJouleSeconds
    constructor <;> norm_num
  · rw [Set.mem_Ici, heq]
    unfold qsl_dat_w7_planckConstantJouleSeconds qsl_dat_s989_legacyRoundedFloorJouleSeconds
    norm_num
  · rw [Set.mem_Ici, heq]
    unfold qsl_dat_w7_planckConstantJouleSeconds qsl_dat_s989_legacyRoundedFloorJouleSeconds
    norm_num

#check qsl_dat_s997_max_ops_additivity_and_duration_product_matches_derived
#check qsl_dat_s997_legacy_floor_ratio_and_midpoint_datum_witness_matches_derived
assert_pure_kernel qsl_dat_s997_max_ops_additivity_and_duration_product_matches_derived
assert_pure_kernel qsl_dat_s997_legacy_floor_ratio_and_midpoint_datum_witness_matches_derived

/-! ## Wave 23 (s1001): Two-energy minimum-duration difference (`1 → 2` J octave drop) & quartile gap witnesses -/

/-- **Derived two-energy minimum-duration difference and `1 → 2` J octave duration drop.**
    Proves that for any nonzero energy spreads `E₁, E₂ ≠ 0`,
    `qsl_dat_s989_minDurationSeconds E₁ − qsl_dat_s989_minDurationSeconds E₂ = piHbarHalfJouleSeconds · (E₂ − E₁) / (E₁ E₂)`,
    proves that doubling the energy spread halves the minimum orthogonalization duration
    (`minDuration(E) − minDuration(2 E) = (1 / 2) · minDuration(E)`), evaluates the exact
    `1 → 2` J duration drop `minDuration(1) − minDuration(2) = 132521403 / (16 × 10⁴¹)` s
    inside `[8.282587 × 10⁻³⁵, 8.282588 × 10⁻³⁵]` s, and shows that `2 · minDuration(2)`
    lies in `Set.Ici piHbarHalfJouleSeconds`. -/
theorem qsl_dat_s1001_min_duration_difference_and_octave_energy_drop_matches_derived :
    (∀ E₁ E₂ : ℝ, E₁ ≠ 0 → E₂ ≠ 0 →
      qsl_dat_s989_minDurationSeconds E₁ - qsl_dat_s989_minDurationSeconds E₂ =
        piHbarHalfJouleSeconds * (E₂ - E₁) / (E₁ * E₂)) ∧
    (∀ E : ℝ,
      qsl_dat_s989_minDurationSeconds E - qsl_dat_s989_minDurationSeconds (2 * E) =
        (1 / 2) * qsl_dat_s989_minDurationSeconds E) ∧
    qsl_dat_s989_minDurationSeconds 1 - qsl_dat_s989_minDurationSeconds 2 =
      132521403 / (16 * 10 ^ 41) ∧
    (qsl_dat_s989_minDurationSeconds 1 - qsl_dat_s989_minDurationSeconds 2) ∈
      Set.Icc (8282587 / 10 ^ 41 : ℝ) (8282588 / 10 ^ 41 : ℝ) ∧
    (2 * qsl_dat_s989_minDurationSeconds 2) ∈ Set.Ici piHbarHalfJouleSeconds := by
  have heq : piHbarHalfJouleSeconds = qsl_dat_w7_planckConstantJouleSeconds / 4 :=
    InformationThermodynamics.piHbarHalfJouleSeconds_eq_planck_div_four
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · intro E₁ E₂ hE₁ hE₂
    unfold qsl_dat_s989_minDurationSeconds
    rw [div_sub_div _ _ hE₁ hE₂]
    ring
  · intro E
    unfold qsl_dat_s989_minDurationSeconds
    ring
  · unfold qsl_dat_s989_minDurationSeconds
    rw [heq]
    unfold qsl_dat_w7_planckConstantJouleSeconds
    norm_num
  · unfold qsl_dat_s989_minDurationSeconds
    rw [heq, Set.mem_Icc]
    unfold qsl_dat_w7_planckConstantJouleSeconds
    constructor <;> norm_num
  · unfold qsl_dat_s989_minDurationSeconds
    rw [Set.mem_Ici, heq]
    unfold qsl_dat_w7_planckConstantJouleSeconds
    norm_num

/-- **Derived convex-interpolation excess over `h / 4` and quartile/three-quartile rounding-gap witnesses.**
    Proves that for any convex weight `w : ℝ`, the excess of
    `(1 − w) · piHbarHalfJouleSeconds + w · qsl_dat_s989_legacyRoundedFloorJouleSeconds`
    above `piHbarHalfJouleSeconds` equals `w · (qsl_dat_s989_legacyRoundedFloorJouleSeconds − piHbarHalfJouleSeconds)`,
    evaluates the quarter-gap (`w = 1/4`) and three-quarter-gap (`w = 3/4`) action datums to
    `530092209 / (32 × 10⁴¹)` and `530105403 / (32 × 10⁴¹)` J·s inside
    `[1.6565381 × 10⁻³⁴, 1.6565794 × 10⁻³⁴]` J·s, and proves that any zero-uncertainty
    measurement at the quarter-gap datum is `.consistentWith (Set.Ici piHbarHalfJouleSeconds)`
    while failing `.consistentWith (Set.Ici qsl_dat_s989_legacyRoundedFloorJouleSeconds)`. -/
theorem qsl_dat_s1001_quarter_and_three_quarter_gap_witnesses_matches_derived :
    (∀ w : ℝ,
      ((1 - w) * piHbarHalfJouleSeconds +
        w * qsl_dat_s989_legacyRoundedFloorJouleSeconds) -
        piHbarHalfJouleSeconds =
      w * (qsl_dat_s989_legacyRoundedFloorJouleSeconds - piHbarHalfJouleSeconds)) ∧
    (3 * piHbarHalfJouleSeconds + qsl_dat_s989_legacyRoundedFloorJouleSeconds) / 4 =
      530092209 / (32 * 10 ^ 41) ∧
    (piHbarHalfJouleSeconds + 3 * qsl_dat_s989_legacyRoundedFloorJouleSeconds) / 4 =
      530105403 / (32 * 10 ^ 41) ∧
    (3 * piHbarHalfJouleSeconds + qsl_dat_s989_legacyRoundedFloorJouleSeconds) / 4 ∈
      Set.Icc (16565381 / 10 ^ 41 : ℝ) (16565794 / 10 ^ 41 : ℝ) ∧
    (piHbarHalfJouleSeconds + 3 * qsl_dat_s989_legacyRoundedFloorJouleSeconds) / 4 ∈
      Set.Icc (16565381 / 10 ^ 41 : ℝ) (16565794 / 10 ^ 41 : ℝ) ∧
    (∀ m : Measurement,
      (m.value : ℝ) =
        (3 * piHbarHalfJouleSeconds + qsl_dat_s989_legacyRoundedFloorJouleSeconds) / 4 →
      m.uncertainty = 0 →
      m.consistentWith (Set.Ici piHbarHalfJouleSeconds) ∧
        ¬ m.consistentWith (Set.Ici qsl_dat_s989_legacyRoundedFloorJouleSeconds)) := by
  have heq : piHbarHalfJouleSeconds = qsl_dat_w7_planckConstantJouleSeconds / 4 :=
    InformationThermodynamics.piHbarHalfJouleSeconds_eq_planck_div_four
  refine ⟨fun w => by ring, ?_, ?_, ?_, ?_, ?_⟩
  · rw [heq]
    unfold qsl_dat_w7_planckConstantJouleSeconds qsl_dat_s989_legacyRoundedFloorJouleSeconds
    norm_num
  · rw [heq]
    unfold qsl_dat_w7_planckConstantJouleSeconds qsl_dat_s989_legacyRoundedFloorJouleSeconds
    norm_num
  · rw [heq, Set.mem_Icc]
    unfold qsl_dat_w7_planckConstantJouleSeconds qsl_dat_s989_legacyRoundedFloorJouleSeconds
    constructor <;> norm_num
  · rw [heq, Set.mem_Icc]
    unfold qsl_dat_w7_planckConstantJouleSeconds qsl_dat_s989_legacyRoundedFloorJouleSeconds
    constructor <;> norm_num
  · intro m hval hunc
    refine ⟨?_, ?_⟩
    · intro x hx
      rw [Measurement.interval, Set.mem_Icc] at hx
      rw [hunc] at hx
      push_cast at hx
      have hx_eq : x = (m.value : ℝ) := by linarith [hx.1, hx.2]
      rw [Set.mem_Ici, hx_eq, hval, heq]
      unfold qsl_dat_w7_planckConstantJouleSeconds qsl_dat_s989_legacyRoundedFloorJouleSeconds
      norm_num
    · intro hcons
      have hmem : (m.value : ℝ) ∈ m.interval := by
        rw [Measurement.interval, Set.mem_Icc, hunc]
        push_cast
        exact ⟨ by linarith, by linarith ⟩
      have hge := hcons hmem
      rw [Set.mem_Ici, hval, heq] at hge
      unfold qsl_dat_w7_planckConstantJouleSeconds qsl_dat_s989_legacyRoundedFloorJouleSeconds at hge
      norm_num at hge

#check qsl_dat_s1001_min_duration_difference_and_octave_energy_drop_matches_derived
#check qsl_dat_s1001_quarter_and_three_quarter_gap_witnesses_matches_derived
assert_pure_kernel qsl_dat_s1001_min_duration_difference_and_octave_energy_drop_matches_derived
assert_pure_kernel qsl_dat_s1001_quarter_and_three_quarter_gap_witnesses_matches_derived

/-! ## Wave 27 (s1005): Decade energy duration drop (`9/10`), rate convexity & three-quarter gap witness -/

/-- **Derived `qsl_dat_s989_maxOpsPerSecond` affine convexity and `1 → 10` J decade duration drop (`9/10`).**
    Proves that `qsl_dat_s989_maxOpsPerSecond` preserves affine combinations `w E₁ + (1 − w) E₂`
    in energy spread, proves that a tenfold energy increase reduces `qsl_dat_s989_minDurationSeconds`
    by `9 / 10` of its initial value (`minDuration(E) − minDuration(10 E) = (9 / 10) · minDuration(E)`),
    evaluates the `1 → 10` J duration drop `minDuration(1) − minDuration(10) = 1192692627 / (80 × 10⁴¹)` s
    inside `[1.4908657 × 10⁻³⁴, 1.4908658 × 10⁻³⁴]` s, and shows that `10 · minDuration(10)`
    lies in `Set.Ici piHbarHalfJouleSeconds`. -/
theorem qsl_dat_s1005_decade_energy_duration_drop_and_ops_convexity_matches_derived :
    (∀ w E₁ E₂ : ℝ,
      qsl_dat_s989_maxOpsPerSecond (w * E₁ + (1 - w) * E₂) =
        w * qsl_dat_s989_maxOpsPerSecond E₁ +
          (1 - w) * qsl_dat_s989_maxOpsPerSecond E₂) ∧
    (∀ E : ℝ,
      qsl_dat_s989_minDurationSeconds E - qsl_dat_s989_minDurationSeconds (10 * E) =
        (9 / 10) * qsl_dat_s989_minDurationSeconds E) ∧
    qsl_dat_s989_minDurationSeconds 1 - qsl_dat_s989_minDurationSeconds 10 =
      1192692627 / (80 * 10 ^ 41) ∧
    (qsl_dat_s989_minDurationSeconds 1 - qsl_dat_s989_minDurationSeconds 10) ∈
      Set.Icc (14908657 / 10 ^ 41 : ℝ) (14908658 / 10 ^ 41 : ℝ) ∧
    (10 * qsl_dat_s989_minDurationSeconds 10) ∈ Set.Ici piHbarHalfJouleSeconds := by
  have heq : piHbarHalfJouleSeconds = qsl_dat_w7_planckConstantJouleSeconds / 4 :=
    InformationThermodynamics.piHbarHalfJouleSeconds_eq_planck_div_four
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · intro w E₁ E₂
    unfold qsl_dat_s989_maxOpsPerSecond
    ring
  · intro E
    unfold qsl_dat_s989_minDurationSeconds
    ring
  · unfold qsl_dat_s989_minDurationSeconds
    rw [heq]
    unfold qsl_dat_w7_planckConstantJouleSeconds
    norm_num
  · unfold qsl_dat_s989_minDurationSeconds
    rw [heq, Set.mem_Icc]
    unfold qsl_dat_w7_planckConstantJouleSeconds
    constructor <;> norm_num
  · unfold qsl_dat_s989_minDurationSeconds
    rw [Set.mem_Ici, heq]
    unfold qsl_dat_w7_planckConstantJouleSeconds
    norm_num

/-- **Derived legacy-floor deficit complement, interquartile action-gap span, and three-quarter datum witness.**
    Proves that for any convex weight `w : ℝ`, the deficit of
    `(1 − w) · piHbarHalfJouleSeconds + w · qsl_dat_s989_legacyRoundedFloorJouleSeconds` below
    `qsl_dat_s989_legacyRoundedFloorJouleSeconds` equals
    `(1 − w) · (qsl_dat_s989_legacyRoundedFloorJouleSeconds − piHbarHalfJouleSeconds)`, evaluates the
    interquartile action-gap span (`w = 3/4` minus `w = 1/4`) to `6597 / (16 × 10⁴¹)` J·s inside
    `[4.12 × 10⁻³⁹, 4.13 × 10⁻³⁹]` J·s, and proves that any zero-uncertainty measurement at the
    three-quarter-gap datum is `.consistentWith (Set.Ici piHbarHalfJouleSeconds)` while failing
    `.consistentWith (Set.Ici qsl_dat_s989_legacyRoundedFloorJouleSeconds)`. -/
theorem qsl_dat_s1005_legacy_deficit_complement_and_three_quarter_witness_matches_derived :
    (∀ w : ℝ,
      qsl_dat_s989_legacyRoundedFloorJouleSeconds -
        ((1 - w) * piHbarHalfJouleSeconds +
          w * qsl_dat_s989_legacyRoundedFloorJouleSeconds) =
      (1 - w) * (qsl_dat_s989_legacyRoundedFloorJouleSeconds - piHbarHalfJouleSeconds)) ∧
    (piHbarHalfJouleSeconds + 3 * qsl_dat_s989_legacyRoundedFloorJouleSeconds) / 4 -
      (3 * piHbarHalfJouleSeconds + qsl_dat_s989_legacyRoundedFloorJouleSeconds) / 4 =
      6597 / (16 * 10 ^ 41) ∧
    ((piHbarHalfJouleSeconds + 3 * qsl_dat_s989_legacyRoundedFloorJouleSeconds) / 4 -
      (3 * piHbarHalfJouleSeconds + qsl_dat_s989_legacyRoundedFloorJouleSeconds) / 4) ∈
      Set.Icc (412 / 10 ^ 41 : ℝ) (413 / 10 ^ 41 : ℝ) ∧
    (∀ m : Measurement,
      (m.value : ℝ) =
        (piHbarHalfJouleSeconds + 3 * qsl_dat_s989_legacyRoundedFloorJouleSeconds) / 4 →
      m.uncertainty = 0 →
      m.consistentWith (Set.Ici piHbarHalfJouleSeconds) ∧
        ¬ m.consistentWith (Set.Ici qsl_dat_s989_legacyRoundedFloorJouleSeconds)) := by
  have heq : piHbarHalfJouleSeconds = qsl_dat_w7_planckConstantJouleSeconds / 4 :=
    InformationThermodynamics.piHbarHalfJouleSeconds_eq_planck_div_four
  refine ⟨fun w => by ring, ?_, ?_, ?_⟩
  · rw [heq]
    unfold qsl_dat_w7_planckConstantJouleSeconds qsl_dat_s989_legacyRoundedFloorJouleSeconds
    norm_num
  · rw [heq, Set.mem_Icc]
    unfold qsl_dat_w7_planckConstantJouleSeconds qsl_dat_s989_legacyRoundedFloorJouleSeconds
    constructor <;> norm_num
  · intro m hval hunc
    refine ⟨?_, ?_⟩
    · intro x hx
      rw [Measurement.interval, Set.mem_Icc] at hx
      rw [hunc] at hx
      push_cast at hx
      have hx_eq : x = (m.value : ℝ) := by linarith [hx.1, hx.2]
      rw [Set.mem_Ici, hx_eq, hval, heq]
      unfold qsl_dat_w7_planckConstantJouleSeconds qsl_dat_s989_legacyRoundedFloorJouleSeconds
      norm_num
    · intro hcons
      have hmem : (m.value : ℝ) ∈ m.interval := by
        rw [Measurement.interval, Set.mem_Icc, hunc]
        push_cast
        exact ⟨by linarith, by linarith⟩
      have hge := hcons hmem
      rw [Set.mem_Ici, hval, heq] at hge
      unfold qsl_dat_w7_planckConstantJouleSeconds qsl_dat_s989_legacyRoundedFloorJouleSeconds at hge
      norm_num at hge

#check qsl_dat_s1005_decade_energy_duration_drop_and_ops_convexity_matches_derived
#check qsl_dat_s1005_legacy_deficit_complement_and_three_quarter_witness_matches_derived
assert_pure_kernel qsl_dat_s1005_decade_energy_duration_drop_and_ops_convexity_matches_derived
assert_pure_kernel qsl_dat_s1005_legacy_deficit_complement_and_three_quarter_witness_matches_derived

/-! ## Wave 31 (s1009): Fivefold energy duration drop (`4/5`) & one-eighth / seven-eighths gap witnesses -/

/-- **Derived `1 → 5` J fivefold energy duration drop (`4/5`) and `qsl_dat_s989_maxOpsPerSecond` difference linearity.**
    Proves that `qsl_dat_s989_maxOpsPerSecond (E₂ − E₁) = maxOps(E₂) − maxOps(E₁)` for all `E₁, E₂ : ℝ`,
    proves that a fivefold energy increase reduces `qsl_dat_s989_minDurationSeconds` by `4 / 5` of its
    initial value (`minDuration(E) − minDuration(5 E) = (4 / 5) · minDuration(E)`), evaluates the
    `1 → 5` J duration drop `minDuration(1) − minDuration(5) = 132521403 / 10⁴²` s inside
    `[1.3252140 × 10⁻³⁴, 1.3252141 × 10⁻³⁴]` s, and shows that `5 · minDuration(5)` lies in
    `Set.Ici piHbarHalfJouleSeconds`. -/
theorem qsl_dat_s1009_fivefold_drop_matches_derived :
    (∀ E₁ E₂ : ℝ,
      qsl_dat_s989_maxOpsPerSecond E₂ - qsl_dat_s989_maxOpsPerSecond E₁ =
        qsl_dat_s989_maxOpsPerSecond (E₂ - E₁)) ∧
    (∀ E : ℝ,
      qsl_dat_s989_minDurationSeconds E - qsl_dat_s989_minDurationSeconds (5 * E) =
        (4 / 5) * qsl_dat_s989_minDurationSeconds E) ∧
    qsl_dat_s989_minDurationSeconds 1 - qsl_dat_s989_minDurationSeconds 5 =
      132521403 / 10 ^ 42 ∧
    (qsl_dat_s989_minDurationSeconds 1 - qsl_dat_s989_minDurationSeconds 5) ∈
      Set.Icc (13252140 / 10 ^ 41 : ℝ) (13252141 / 10 ^ 41 : ℝ) ∧
    (5 * qsl_dat_s989_minDurationSeconds 5) ∈ Set.Ici piHbarHalfJouleSeconds := by
  have heq : piHbarHalfJouleSeconds = qsl_dat_w7_planckConstantJouleSeconds / 4 :=
    InformationThermodynamics.piHbarHalfJouleSeconds_eq_planck_div_four
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · intro E₁ E₂
    unfold qsl_dat_s989_maxOpsPerSecond
    ring
  · intro E
    unfold qsl_dat_s989_minDurationSeconds
    ring
  · unfold qsl_dat_s989_minDurationSeconds
    rw [heq]
    unfold qsl_dat_w7_planckConstantJouleSeconds
    norm_num
  · unfold qsl_dat_s989_minDurationSeconds
    rw [heq, Set.mem_Icc]
    unfold qsl_dat_w7_planckConstantJouleSeconds
    constructor <;> norm_num
  · unfold qsl_dat_s989_minDurationSeconds
    rw [Set.mem_Ici, heq]
    unfold qsl_dat_w7_planckConstantJouleSeconds
    norm_num

/-- **Derived `7/8 − 1/8` inter-octile action-gap span (`19791 / (32 × 10⁴¹)`) and one-eighth datum witness.**
    Evaluates the inter-octile action-gap span between `(piHbarHalf + 7 · legacy) / 8` and
    `(7 · piHbarHalf + legacy) / 8` to `19791 / (32 × 10⁴¹)` J·s inside
    `[6.18 × 10⁻³⁹, 6.19 × 10⁻³⁹]` J·s, and proves that any zero-uncertainty measurement at the
    one-eighth-gap datum `(7 · piHbarHalf + legacy) / 8` is `.consistentWith (Set.Ici piHbarHalfJouleSeconds)`
    while failing `.consistentWith (Set.Ici qsl_dat_s989_legacyRoundedFloorJouleSeconds)`. -/
theorem qsl_dat_s1009_eighth_witness_matches_derived :
    (piHbarHalfJouleSeconds + 7 * qsl_dat_s989_legacyRoundedFloorJouleSeconds) / 8 -
      (7 * piHbarHalfJouleSeconds + qsl_dat_s989_legacyRoundedFloorJouleSeconds) / 8 =
      19791 / (32 * 10 ^ 41) ∧
    ((piHbarHalfJouleSeconds + 7 * qsl_dat_s989_legacyRoundedFloorJouleSeconds) / 8 -
      (7 * piHbarHalfJouleSeconds + qsl_dat_s989_legacyRoundedFloorJouleSeconds) / 8) ∈
      Set.Icc (618 / 10 ^ 41 : ℝ) (619 / 10 ^ 41 : ℝ) ∧
    (∀ m : Measurement,
      (m.value : ℝ) =
        (7 * piHbarHalfJouleSeconds + qsl_dat_s989_legacyRoundedFloorJouleSeconds) / 8 →
      m.uncertainty = 0 →
      m.consistentWith (Set.Ici piHbarHalfJouleSeconds) ∧
        ¬ m.consistentWith (Set.Ici qsl_dat_s989_legacyRoundedFloorJouleSeconds)) := by
  have heq : piHbarHalfJouleSeconds = qsl_dat_w7_planckConstantJouleSeconds / 4 :=
    InformationThermodynamics.piHbarHalfJouleSeconds_eq_planck_div_four
  refine ⟨?_, ?_, ?_⟩
  · rw [heq]
    unfold qsl_dat_w7_planckConstantJouleSeconds qsl_dat_s989_legacyRoundedFloorJouleSeconds
    norm_num
  · rw [heq, Set.mem_Icc]
    unfold qsl_dat_w7_planckConstantJouleSeconds qsl_dat_s989_legacyRoundedFloorJouleSeconds
    constructor <;> norm_num
  · intro m hval hunc
    refine ⟨?_, ?_⟩
    · intro x hx
      rw [Measurement.interval, Set.mem_Icc] at hx
      rw [hunc] at hx
      push_cast at hx
      have hx_eq : x = (m.value : ℝ) := by linarith [hx.1, hx.2]
      rw [Set.mem_Ici, hx_eq, hval, heq]
      unfold qsl_dat_w7_planckConstantJouleSeconds qsl_dat_s989_legacyRoundedFloorJouleSeconds
      norm_num
    · intro hcons
      have hmem : (m.value : ℝ) ∈ m.interval := by
        rw [Measurement.interval, Set.mem_Icc, hunc]
        push_cast
        exact ⟨by linarith, by linarith⟩
      have hge := hcons hmem
      rw [Set.mem_Ici, hval, heq] at hge
      unfold qsl_dat_w7_planckConstantJouleSeconds qsl_dat_s989_legacyRoundedFloorJouleSeconds at hge
      norm_num at hge

#check qsl_dat_s1009_fivefold_drop_matches_derived
#check qsl_dat_s1009_eighth_witness_matches_derived
assert_pure_kernel qsl_dat_s1009_fivefold_drop_matches_derived
assert_pure_kernel qsl_dat_s1009_eighth_witness_matches_derived

end PhysProof

-- Positive axiom pins: this chain MUST carry both project axioms, or it is not
-- testing the Margolus-Levitin assumption at all.
namespace PhysProof
assert_no_sorry ml_axiom_predicts_action_datum_in_Ici
assert_no_sorry ml_falsified_by_sub_threshold_datum
assert_uses_axiom_matching ml_axiom_predicts_action_datum_in_Ici uses
  "PhysProof.Axioms.margolus_levitin_action_lower_bound_axiom"
assert_uses_axiom_matching ml_axiom_predicts_action_datum_in_Ici uses
  "PhysProof.Axioms.ArisesFromOrthogonalizingEvolution"
assert_uses_axiom_matching ml_falsified_by_sub_threshold_datum uses
  "PhysProof.Axioms.margolus_levitin_action_lower_bound_axiom"
end PhysProof
