/- @dashboard
id: margolus_levitin_foundations
label: Margolus-Levitin Bound (Spectral Construction)
domain: information_theory
phase: 10
difficulty: easy
blocks: ultimate_laptop
blockedBy: mathlib_debt
desc: Proves the exact energy-time bound E·τ ≥ πℏ/2 = h/4 from positive-energy spectral probability data. The arbitrary-spectrum L² model has a strongly continuous unitary evolution, finite mean energy, and zero overlap at the orthogonalization time. Equal two-level states attain the bound. Strict kernel guards exclude project axioms and admissions.
relevance: Supplies the structural quantum speed limit, its dimensionless form, and the reciprocal operation-rate bound. Experimental identification with the spectral model remains an explicit premise in QuantumSpeedLimitDatumTest.lean.
diffRationale: The original action inequality and exact SI constant are preserved. The former opaque predicate is replaced by actual spectral data, and the former inequality axiom is proved by integrating the global Margolus-Levitin trigonometric estimate.
ref: Margolus-Levitin Physica D 120 (1998); Lloyd Nature 406 (2000); Reed-Simon VIII.8
url: https://arxiv.org/abs/quant-ph/9710043
links:
  - Margolus & Levitin 1998: The maximum speed of dynamical evolution | https://arxiv.org/abs/quant-ph/9710043 | paper
  - Lloyd 2000: Ultimate physical limits to computation | https://arxiv.org/abs/quant-ph/9908043 | paper
  - Deffner & Campbell 2017: Quantum speed limits — from Heisenberg's uncertainty principle to optimal quantum control | https://doi.org/10.1088/1751-8121/aa86c6 | paper
integrity: 100
findings: 0
contagion: 0
-/

/- PLAIN
Think of flipping a switch: no matter how cleverly built, a switch needs a minimum amount of "push" (energy) and time to swing cleanly from its on-state into a perfectly different, **distinguishable** off-state (drawn here as a quarter-turn to a perpendicular direction) — and you can't dip below that floor. This file writes down that **speed limit** for the universe's tiniest switches and shows it sets the absolute fastest rate any computer could ever run.
confidence: 80
breaks: The switch analogy covers time-independent positive-energy unitary evolution to an orthogonal state. It does not establish a speed limit for every open-system process, nor identify an experimental datum with this model.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="20" cy="58" r="2.2" fill="var(--text2)" stroke="var(--text2)"/>
  <line x1="20" y1="58" x2="54" y2="58" stroke="var(--text2)"/>
  <polyline points="50,55 54,58 50,61" stroke="var(--text2)"/>
  <line x1="20" y1="58" x2="20" y2="24" stroke="var(--green)" stroke-width="2.4"/>
  <polyline points="17,28 20,24 23,28" stroke="var(--green)" stroke-width="2.4"/>
  <path d="M28 58 L28 50 L20 50" stroke="var(--text2)"/>
  <path d="M54 58 A34 34 0 0 0 20 24" stroke="var(--green)"/>
  <line x1="12" y1="72" x2="68" y2="72" stroke="var(--amber)" stroke-width="2.4"/>
  <line x1="22" y1="72" x2="18" y2="76" stroke="var(--amber)"/>
  <line x1="40" y1="72" x2="36" y2="76" stroke="var(--amber)"/>
  <line x1="58" y1="72" x2="54" y2="76" stroke="var(--amber)"/>
</svg>
-/
/-
# Margolus-Levitin bound from a spectral construction

For a normalized positive-energy spectral distribution with finite first moment,
vanishing survival overlap at positive time τ implies Eτ ≥ πℏ/2. The analytic
proof uses the global scalar inequality cos x ≥ 1 - (2/π)(x + sin x) for x ≥ 0,
then integrates its two sides. Both trigonometric moments vanish by orthogonality.

`Analysis.OrthogonalizingSpectralEvolution` realizes the distribution in complex
L² as an actual strongly continuous unitary group. It allows continuous and
unbounded spectra; a finite second moment is not required. Equal weight on
energies 0 and 2E gives a normalized state that moves to an orthogonal state at
τ = πℏ/(2E), proving nonvacuity and sharpness.

The public carrier, action-bound statement, and rational SI threshold are
preserved. `Axioms.margolus_levitin_action_lower_bound_axiom` (now hosted in
`Analysis.OrthogonalizingSpectralEvolution` inside `namespace PhysProof.Axioms`
so `Axioms.MathLibDebt` stays in Layer L0) retains its historical name for
compatibility and is a pure-kernel theorem. Its former opaque realization
predicate is now a definition, with actual two-level constructors.

The dimensionless action bound and reciprocal rate bound below follow from the
same structural theorem. The existing rational-coefficient check remains an
arithmetic comparison, separate from those real-number inequalities.
Experimental identification of a measured system with this spectral model is
still a physical premise; the abstract datum implication in
`Validation.QuantumSpeedLimitDatumTest` retains that premise.
-/

/- NARRATIVE
The Margolus-Levitin action bound is now derived from the spectrum and vanishing
survival overlap of a genuine unitary evolution. It covers any nonnegative
spectral probability measure with finite mean energy, not just a two-level toy
model. Two-level states supply sharp witnesses for every positive mean energy.
The exact SI threshold is h/4, and the original downstream action statement is
unchanged. Kernel guards require the whole proof chain to be free of project
axioms and admissions. Relating the model to an experiment remains separate.
-/

/- REFERENCES
PAPER: Margolus & Levitin, "The maximum speed of dynamical evolution", Physica D 120, 188 (1998)
  url: https://arxiv.org/abs/quant-ph/9710043
  doi: 10.1016/S0167-2789(98)00054-2
  cited_by: 1100
  "Mean-energy variant of MT speed limit: orthogonalization time τ ≥ πℏ/(2⟨E⟩). Sharper than MT for low-energy states; saturated by optimal binary-decision quantum circuits. The proof integrates a global trigonometric estimate against the spectral energy distribution."

PAPER: Lloyd, "Ultimate physical limits to computation", Nature 406, 1047 (2000)
  url: https://arxiv.org/abs/quant-ph/9908043
  doi: 10.1038/35023282
  cited_by: 2300
  "Reformulates ML as the ops-per-energy-per-time ceiling 2⟨E⟩/(πℏ). Establishes the 1 kg ultimate laptop bound 5.43 × 10⁵⁰ ops/sec."

TEXTBOOK: Reed & Simon, Methods of Modern Mathematical Physics I: Functional Analysis, Academic Press, rev. ed. (1980)
  url: https://www.sciencedirect.com/book/9780125850506/functional-analysis
  "§VIII.8: Stone's theorem on one-parameter unitary groups; spectral theorem for unbounded self-adjoint operators. Background for the spectral representation of unitary dynamics."

PAPER: Deffner & Campbell, "Quantum speed limits: review", J. Phys. A 50, 453001 (2017)
  url: https://arxiv.org/abs/1705.08023
  doi: 10.1088/1751-8121/aa86c6
  cited_by: 680
  "Comprehensive review of MT, ML, and Lloyd bounds in unitary and open-system dynamics. Modern reference for saturation conditions."
-/

import PhysProof.Axioms.MathLibDebt
import PhysProof.Analysis.OrthogonalizingSpectralEvolution
import Mathlib.Util.AssertNoSorry

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

namespace PhysProof
namespace InformationThermodynamics

open PhysProof.Axioms

/-! ## Margolus-Levitin structural inequality -/

/-- The exact action bound for the spectral unitary realization carried by `e`.
The equal two-level construction attains this threshold for every positive mean
energy; the hypothesis does not include the desired inequality. -/
theorem margolus_levitin_action_lower_bound (e : OrthogonalizingEvolution) :
    e.meanEnergyJoules * e.durationSeconds ≥ piHbarHalfJouleSeconds :=
  margolus_levitin_action_lower_bound_axiom e

/-! ## The constant is exactly `h / 4` (s919) -/

/-- **The Margolus-Levitin constant is exactly `h / 4`** with the SI-exact Planck constant
    `h = 662607015 / 10⁸ × 10⁻³⁴ J·s`. Since `ℏ = h / (2π)`, `π · ℏ / 2 = h / 4`
    identically, so this pins `piHbarHalfJouleSeconds` to the Margolus-Levitin floor
    itself, with no rounding in either direction.

    Historical note: these arithmetic guards were placed here in s919 to avoid
    an exported-axiom-closure issue in Lean 4.30.0-rc1. The former project axioms
    have since been retired; strict kernel guards now check the public chain. -/
theorem piHbarHalfJouleSeconds_eq_planck_div_four :
    piHbarHalfJouleSeconds = (662607015 / 100000000) * (10 : ℝ) ^ (-34 : ℤ) / 4 := by
  unfold piHbarHalfJouleSeconds
  norm_num

/-- **Rounding guard (s919): the constant does not exceed `π ℏ / 2 = h / 4`.**
    This is the load-bearing direction. The Margolus-Levitin bound is attained (the
    two-level gate above), so a constant above `h / 4` would break
    `pi_mul_reducedPlanck_div_two` and with it the proof of the (now) theorem
    `margolus_levitin_action_lower_bound_axiom`, whose bound `twoLevel_action`
    shows is attained exactly at `h / 4`. Until s919 the constant was `1.6566 × 10⁻³⁴` J·s, above `h / 4`,
    and this theorem would have been false. It is proved directly by `norm_num`,
    independently of the equality above, so rounding the coefficient up again breaks
    it even if the equality is edited too. -/
theorem piHbarHalfJouleSeconds_le_planck_div_four :
    piHbarHalfJouleSeconds ≤ (662607015 / 100000000) * (10 : ℝ) ^ (-34 : ℤ) / 4 := by
  unfold piHbarHalfJouleSeconds
  norm_num

/-! ## Positivity -/

/-- **The Margolus-Levitin lower bound is strictly positive.** Since
    `π · ℏ / 2 = h / 4 = 1.6565175375 × 10⁻³⁴ J·s > 0`, the action-product threshold
    is non-degenerate. -/
theorem piHbarHalfJouleSeconds_pos :
    (0 : ℝ) < piHbarHalfJouleSeconds := by
  unfold piHbarHalfJouleSeconds
  positivity

/-- **Action product is strictly positive for any orthogonalizing
    evolution.** Mean energy and duration are both strictly positive
    by structure invariants, so their product is too. -/
theorem orthogonalizingEvolution_action_pos (e : OrthogonalizingEvolution) :
    (0 : ℝ) < e.meanEnergyJoules * e.durationSeconds :=
  mul_pos e.meanEnergyJoules_pos e.durationSeconds_pos

/-- **Action product reaches the threshold.** Combining the
    Margolus-Levitin bound with positivity: every orthogonalizing
    evolution's action product is at least the strictly-positive
    threshold `π·ℏ/2 > 0`. Trivial chaining; useful as a
    canonicalized statement. -/
theorem orthogonalizingEvolution_action_pos_threshold (e : OrthogonalizingEvolution) :
    (0 : ℝ) < e.meanEnergyJoules * e.durationSeconds ∧
      e.meanEnergyJoules * e.durationSeconds ≥ piHbarHalfJouleSeconds :=
  ⟨orthogonalizingEvolution_action_pos e,
   margolus_levitin_action_lower_bound e⟩

/-! ## Connection to the Validation coefficient -/

/-- The exact SI action threshold exceeds 10⁻³⁴ J·s. This is a magnitude
sanity check; the structural and dimensionless inequalities are proved separately. -/
theorem margolus_levitin_threshold_above_one :
    piHbarHalfJouleSeconds > (1 : ℝ) * (10 : ℝ) ^ (-34 : ℤ) := by
  unfold piHbarHalfJouleSeconds
  have h10 : (0 : ℝ) < (10 : ℝ) ^ (-34 : ℤ) :=
    zpow_pos (by norm_num) _
  have hcoeff : (1 : ℝ) < 16565175375 / 10000000000 := by norm_num
  have := mul_lt_mul_of_pos_right hcoeff h10
  simpa [one_mul] using this

/-! ## Real-valued dimensionless and reciprocal bounds -/

/-- The exact dimensionless Margolus-Levitin bound, without decimal truncation. -/
theorem margolus_levitin_dimensionless_form (e : OrthogonalizingEvolution) :
    Real.pi / 2 ≤ (e.meanEnergyJoules * e.durationSeconds) / reducedPlanckJouleSeconds := by
  apply (le_div_iff₀ reducedPlanckJouleSeconds_pos).2
  have h := margolus_levitin_action_lower_bound e
  rw [← pi_mul_reducedPlanck_div_two] at h
  nlinarith only [h]

/-- Orthogonalizing operation rate is at most `2E/(πℏ)` for this evolution. -/
theorem lloyd_operation_rate_bound (e : OrthogonalizingEvolution) :
    1 / e.durationSeconds ≤ 2 * e.meanEnergyJoules / (Real.pi * reducedPlanckJouleSeconds) := by
  apply (div_le_div_iff₀ e.durationSeconds_pos
    (mul_pos Real.pi_pos reducedPlanckJouleSeconds_pos)).2
  have h := margolus_levitin_action_lower_bound e
  rw [← pi_mul_reducedPlanck_div_two] at h
  nlinarith only [h]

/-- The minimum orthogonalization time at the specified mean energy. -/
theorem margolus_levitin_duration_lower_bound (e : OrthogonalizingEvolution) :
    Real.pi * reducedPlanckJouleSeconds / (2 * e.meanEnergyJoules) ≤ e.durationSeconds := by
  apply (div_le_iff₀ (mul_pos (by norm_num) e.meanEnergyJoules_pos)).2
  have h := margolus_levitin_action_lower_bound e
  rw [← pi_mul_reducedPlanck_div_two] at h
  nlinarith only [h]

assert_pure_kernel margolus_levitin_action_lower_bound
assert_pure_kernel margolus_levitin_dimensionless_form
assert_pure_kernel margolus_levitin_duration_lower_bound
assert_pure_kernel lloyd_operation_rate_bound

/-! ## Rational coefficient comparison -/



/-- **Lloyd ops-ceiling derivation.** Lloyd 2000 reformulates the ML
    bound as a ceiling on logical operations per unit
    `⟨E⟩·τ/ℏ`-action: `ops / (⟨E⟩·τ/ℏ) ≤ 2/π`. The dimensionless
    form `⟨E⟩·τ/ℏ ≥ π/2` of the ML bound, when read as "every
    orthogonalizing operation costs at least `π/2` units of action,"
    immediately gives the inverse ceiling: at most `1/(π/2) = 2/π`
    operations per unit action. This theorem witnesses the
    rational arithmetic identity `(π/2) × (2/π) = 1` at the rational
    truncation level used by the project (`15708/10000 × 6366/10000
    ≈ 1.0000` to 4-decimal precision).

    The `998/1000 ≤ product ≤ 1002/1000` band reflects the rational
    truncation: `(15708 × 6366) / 10⁸ = 99,997,128 / 10⁸ = 0.99997128`,
    which rounds to `1.000` at 3 decimal places. -/
theorem lloyd_ceiling_from_margolus_levitin_rational :
    ((15708 : ℚ) / 10000) * ((6366 : ℚ) / 10000) ∈
      Set.Icc ((998 : ℚ) / 1000) ((1002 : ℚ) / 1000) := by
  refine ⟨?_, ?_⟩ <;> norm_num

#check OrthogonalizingEvolution
#check piHbarHalfJouleSeconds
#check margolus_levitin_action_lower_bound
#check piHbarHalfJouleSeconds_eq_planck_div_four
#check piHbarHalfJouleSeconds_le_planck_div_four
#check piHbarHalfJouleSeconds_pos
#check orthogonalizingEvolution_action_pos
#check orthogonalizingEvolution_action_pos_threshold
#check margolus_levitin_threshold_above_one
#check lloyd_ceiling_from_margolus_levitin_rational

end InformationThermodynamics
end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry InformationThermodynamics.margolus_levitin_action_lower_bound
end PhysProof
-- ============================================================
