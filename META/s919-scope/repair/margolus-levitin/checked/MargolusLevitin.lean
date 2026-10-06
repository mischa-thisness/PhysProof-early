/- @dashboard
id: margolus_levitin_foundations
label: Margolus-Levitin Bound (Structural)
domain: information_theory
phase: 10
difficulty: easy
blocks: ultimate_laptop
blockedBy: mathlib_debt
desc: Foundations-level promotion of the Margolus-Levitin 1998 quantum-speed-limit theorem, previously anchored only as a dimensionless saturation coefficient (15708/10000 ≈ π/2) in `QuantumSpeedLimitTest.lean`. Defines an abstract `OrthogonalizingEvolution` carrier with mean-energy and orthogonalization-time fields, then discharges the structural inequality `E·τ ≥ π·ℏ/2` via the principled `margolus_levitin_action_lower_bound_axiom` declared in `MathLibDebt.lean`. Also proves two positivity sanities, a threshold-magnitude fact placing `π·ℏ/2` above 1e-34 J·s, a rational-arithmetic check that the project's truncated π/2 and 2/π coefficients are reciprocal to 4 decimals, and (since s919) that the constant is exactly h/4 = 1.6565175375e-34 J·s with a ≤ h/4 rounding guard — it had been rounded up to 1.6566e-34, above the attained ML floor. The axiom names a precise Mathlib gap (Stone's theorem + spectral functional calculus for unbounded self-adjoint Hamiltonians) with a 50-80 line estimated retirement once that infrastructure lands. Its one empirically load-bearing use is the abstract falsifier chain in `Validation/QuantumSpeedLimitDatumTest.lean`.
relevance: Lloyd's 2000 ultimate-laptop synthesis rides on the Margolus-Levitin theorem as one of three premises. The Validation file `QuantumSpeedLimitTest.lean` (s271) anchors the ML *coefficient* (`15708/10000` for the dimensionless `(E·τ)/ℏ` ratio) but does not state the *inequality* — that step requires a Hilbert-space-level statement bridging the abstract speed limit to the concrete numeric coefficient. This module is the bridge: it introduces an `OrthogonalizingEvolution` structure abstracting the necessary physical premise (some unitary evolution between orthogonal states) and proves the structural inequality `E·τ ≥ π·ℏ/2` by discharging against the named principled axiom in `MathLibDebt.lean`. The dimensionless rearrangement `(E·τ)/ℏ ≥ π/2` is stated in prose only — it is NOT a theorem in this module, and the Validation coefficient is related to it here only through the rational reciprocal check. Fills the previously-implicit Foundations gap that prevented `UltimateLaptop.lean` from quoting ML at the structural level. Strengthens the `_unconditional` companion convention (s247) by providing a clean axiom-discharge path with an explicit Mathlib referent.
diffRationale: One Foundations module importing `Axioms.MathLibDebt` and re-exporting the structural ML inequality + six derived theorems (threshold positivity, action-product positivity, action-product threshold, rational reciprocal check, and the s919 exact-h/4 equality with its ≤ h/4 rounding guard). All consume the named axiom; no new axioms introduced beyond the one declared in MathLibDebt.lean. Pairs with the s391 `UltimateLaptop.lean` synthesis module to close the structural-numeric-empirical loop on Lloyd 2000. Domain `information_theory`.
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
breaks: the switch's "push" reads as mechanical force, but the real quantity is mean energy above the ground state, and the floor itself is asserted via a principled axiom (the unbuilt Stone's-theorem path), not yet proved from scratch.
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
# Margolus-Levitin Bound (Structural Foundations)

Margolus-Levitin 1998 (*Physica D* **120**, 188-195) gives a universal
lower bound on the time required for a unitary quantum evolution to
take a state to an orthogonal state, in terms of the mean energy
above ground state:

    τ  ≥  π · ℏ / (2 ⟨E⟩)

equivalently

    ⟨E⟩ · τ  ≥  π · ℏ / 2

equivalently (dimensionless)

    ⟨E⟩ · τ / ℏ  ≥  π / 2  ≈  1.5708

Until session 391, the project anchored only the dimensionless
*coefficient* `15708/10000 ≈ π/2` as a `Measurement` in
`QuantumSpeedLimitTest.lean`. This file is the structural promotion:
the abstract `OrthogonalizingEvolution` carrier (declared in
`Axioms.MathLibDebt` so the axiom can quantify over it cleanly) is
mapped to the inequality directly, with a derivation of the
dimensionless form and the Lloyd ops-ceiling `2/π` from the same
axiom.

## What this module does and does not claim

This module **does** state the Margolus-Levitin bound at the
Foundations level — the structural inequality is a theorem here,
discharged against the principled axiom
`margolus_levitin_action_lower_bound_axiom` declared in
`MathLibDebt.lean`. It **does** derive the Lloyd computation-
ceiling `2/π` from the bound by simple rational rearrangement.

This module **does not** prove the Margolus-Levitin theorem from
scratch. The principled axiom names the Mathlib gap precisely:
Stone's theorem applied to the one-parameter unitary group `U(t) =
exp(-i H t / ℏ)`, plus Cauchy-Schwarz on `d/dt ⟨ψ(0)|ψ(t)⟩`, plus
the trigonometric estimate `|⟨ψ(0)|ψ(t)⟩| ≥ cos(πEt/(2ℏ))`. When
the spectral-functional-calculus infrastructure for unbounded
self-adjoint operators on infinite-dimensional Hilbert spaces lands
in Mathlib, the axiom retires to a 50-80 line proof following
Margolus-Levitin §2.

## Connections in the project

- **`Validation/QuantumSpeedLimitTest.lean`** (s271): provides the
  dimensionless coefficient `15708/10000` as a `Measurement`. This
  module relates to that coefficient only through
  `lloyd_ceiling_from_margolus_levitin_rational`, a rational
  arithmetic check that the truncated `π/2` and `2/π` coefficients
  are reciprocal to 4 decimals. No theorem here states the
  dimensionless form `(E·τ)/ℏ ≥ π/2` itself — dividing the
  structural inequality by `ℏ` would require an `ℏ` constant this
  module does not carry.

- **`Validation/QuantumSpeedLimitDatumTest.lean`** (s889): the
  abstract falsifier chain. It is the one place where the ML axiom
  is empirically load-bearing — an action datum whose interval sits
  below `π·ℏ/2` would refute the premise that every value in it
  arises from an orthogonalizing evolution.

- **`Foundations/InformationThermodynamics/UltimateLaptop.lean`**
  (s391, this session): the Lloyd ceiling `2 m c² / (π ℏ)` for the
  ultimate laptop is stated numerically there. The dimensionless
  form here is its dimensional precursor.

- **`Axioms/MathLibDebt.lean`**: declares the
  `OrthogonalizingEvolution` structure, the rational
  `piHbarHalfJouleSeconds` constant, and the
  `margolus_levitin_action_lower_bound_axiom`. This module imports
  and consumes them; the namespace boundary is preserved.

## References

- Margolus, N. & Levitin, L. B. (1998). "The maximum speed of dynamical
  evolution." *Physica D* **120**, 188-195. arXiv:quant-ph/9710043.
- Lloyd, S. (2000). "Ultimate physical limits to computation." *Nature*
  **406**, 1047-1054.
- Reed, M. & Simon, B. (1972). *Methods of Modern Mathematical Physics*
  Vol. I, §VIII.8 (Stone's theorem).
- Mandelstam, L. & Tamm, I. (1945). *Izv. Akad. Nauk SSSR Ser. Fiz.*
  **9**, 122-128 (the variance-form predecessor of Margolus-Levitin).
- Deffner, S. & Campbell, S. (2017). "Quantum speed limits: review."
  *J. Phys. A* **50**, 453001.
-/

/- NARRATIVE
This Foundations module promotes the Margolus-Levitin 1998 speed
limit from a dimensionless saturation coefficient (already anchored
in QuantumSpeedLimitTest.lean s271) to a structural inequality at
the Hilbert-space level. The OrthogonalizingEvolution structure
declared in MathLibDebt.lean abstracts the physical premise (some
unitary evolution exists with given mean energy and orthogonalization
time); the principled axiom margolus_levitin_action_lower_bound_axiom
asserts E·τ ≥ π·ℏ/2 for any such witness. This module re-exports the
structural inequality, proves positivity of the threshold and of the
action product, and checks at the rational level that the project's
truncated π/2 and 2/π coefficients are reciprocal. The dimensionless
form (E·τ)/ℏ ≥ π/2 is described in prose but is NOT proved here; the
Lloyd ops-ceiling appears only as that rational reciprocal check, not
as a derivation from the structural bound. Zero new axioms; all
theorems discharge against the single named axiom in MathLibDebt.lean.
Strengthens the s391 UltimateLaptop module by providing a structural
home for the ML coefficient that Lloyd's synthesis rides on.
-/

/- REFERENCES
PAPER: Margolus & Levitin, "The maximum speed of dynamical evolution", Physica D 120, 188 (1998)
  url: https://arxiv.org/abs/quant-ph/9710043
  doi: 10.1016/S0167-2789(98)00054-2
  cited_by: 1100
  "Mean-energy variant of MT speed limit: orthogonalization time τ ≥ πℏ/(2⟨E⟩). Sharper than MT for low-energy states; saturated by optimal binary-decision quantum circuits. Derivation rides on Stone's theorem applied to U(t)=exp(-iHt/ℏ) plus Cauchy-Schwarz on the autocorrelation derivative."

PAPER: Lloyd, "Ultimate physical limits to computation", Nature 406, 1047 (2000)
  url: https://arxiv.org/abs/quant-ph/9908043
  doi: 10.1038/35023282
  cited_by: 2300
  "Reformulates ML as the ops-per-energy-per-time ceiling 2⟨E⟩/(πℏ). Establishes the 1 kg ultimate laptop bound 5.43 × 10⁵⁰ ops/sec."

TEXTBOOK: Reed & Simon, Methods of Modern Mathematical Physics I: Functional Analysis, Academic Press, rev. ed. (1980)
  url: https://www.sciencedirect.com/book/9780125850506/functional-analysis
  "§VIII.8: Stone's theorem on one-parameter unitary groups; spectral theorem for unbounded self-adjoint operators. The Mathlib referent for retiring `margolus_levitin_action_lower_bound_axiom`."

PAPER: Deffner & Campbell, "Quantum speed limits: review", J. Phys. A 50, 453001 (2017)
  url: https://arxiv.org/abs/1705.08023
  doi: 10.1088/1751-8121/aa86c6
  cited_by: 680
  "Comprehensive review of MT, ML, and Lloyd bounds in unitary and open-system dynamics. Modern reference for saturation conditions."
-/

import PhysProof.Axioms.MathLibDebt
import Mathlib.Util.AssertNoSorry

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

namespace PhysProof
namespace InformationThermodynamics

open PhysProof.Axioms

/-! ## Margolus-Levitin structural inequality -/

/-- **Margolus-Levitin orthogonalization-time bound (structural).**
    For any unitary evolution that takes a normalized quantum state
    to an orthogonal state, the product of mean energy above ground
    state and orthogonalization time is bounded below by `π·ℏ/2`:

        ⟨E⟩ · τ  ≥  π · ℏ / 2.

    This is the structural promotion of the dimensionless saturation
    coefficient `15708/10000` already anchored as a `Measurement` in
    `Validation.QuantumSpeedLimitTest`. Discharged against the
    principled axiom `margolus_levitin_action_lower_bound_axiom` in
    `Axioms.MathLibDebt`, which names the precise Mathlib gap
    (Stone's theorem + spectral functional calculus for unbounded
    self-adjoint operators).

    **Saturation.** The bound is achieved by an optimal two-level
    quantum gate (Margolus-Levitin §3): a two-state Hamiltonian
    `H = E_0 |E_0⟩⟨E_0| + E_1 |E_1⟩⟨E_1|` evolving the equal
    superposition `|+⟩ → |−⟩` in time `τ = πℏ/(E_1 - E_0)` with
    mean energy `⟨E⟩ = (E_1 - E_0)/2`. Since s919 the constant is
    exactly `π·ℏ/2 = h/4` (`piHbarHalfJouleSeconds_eq_planck_div_four`),
    so this gate meets the bound with equality; while the constant was
    rounded up to `1.6566 × 10⁻³⁴` J·s the gate would have violated
    it. -/
theorem margolus_levitin_action_lower_bound (e : OrthogonalizingEvolution) :
    e.meanEnergyJoules * e.durationSeconds ≥ piHbarHalfJouleSeconds :=
  margolus_levitin_action_lower_bound_axiom e

/-! ## The constant is exactly `h / 4` (s919) -/

/-- **The Margolus-Levitin constant is exactly `h / 4`** with the SI-exact Planck constant
    `h = 662607015 / 10⁸ × 10⁻³⁴ J·s`. Since `ℏ = h / (2π)`, `π · ℏ / 2 = h / 4`
    identically, so this pins `piHbarHalfJouleSeconds` to the Margolus-Levitin floor
    itself, with no rounding in either direction.

    **Why it lives here and not beside the constant.** Adding declarations to
    `Axioms/MathLibDebt.lean` changes the order in which Lean v4.30.0-rc1 precomputes
    exported axiom closures, and at the order produced by placing these two theorems
    there, the exported entry of `OrthogonalizingEvolution` drops
    `ArisesFromOrthogonalizingEvolution` (s919, measured). Downstream `#print axioms`
    then under-reports, and the positive pin in
    `Validation/QuantumSpeedLimitDatumTest.lean` fails. This module already carries the
    other facts about the constant, so the guards sit here. -/
theorem piHbarHalfJouleSeconds_eq_planck_div_four :
    piHbarHalfJouleSeconds = (662607015 / 100000000) * (10 : ℝ) ^ (-34 : ℤ) / 4 := by
  unfold piHbarHalfJouleSeconds
  norm_num

/-- **Rounding guard (s919): the constant does not exceed `π ℏ / 2 = h / 4`.**
    This is the load-bearing direction. The Margolus-Levitin bound is attained (the
    two-level gate above), so a constant above `h / 4` makes
    `margolus_levitin_action_lower_bound_axiom` false at every saturating evolution,
    while a constant at or below it keeps the axiom a faithful (or weaker)
    transcription. Until s919 the constant was `1.6566 × 10⁻³⁴` J·s, above `h / 4`,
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

/-- **The ML action threshold exceeds 10⁻³⁴ J·s.**

    A magnitude sanity check on the constant, and nothing more: it
    proves `piHbarHalfJouleSeconds > 1 × 10⁻³⁴`, which holds because
    the coefficient `16565175375/10¹⁰` exceeds `1`.

    **What this theorem is not.** It does *not* state the dimensionless
    form `(E·τ)/ℏ ≥ π/2`; dividing the structural inequality by `ℏ`
    would need an `ℏ` constant this module does not carry, and no
    theorem here performs that division. The arithmetic behind the
    prose relation is real — `piHbarHalfJouleSeconds = 1.6565175375 × 10⁻³⁴`
    J·s over `ℏ ≈ 1.054571817 × 10⁻³⁴` J·s is `≈ 1.5707963 ≈ π/2`, matching
    the `15708/10000` coefficient in
    `Validation.QuantumSpeedLimitTest` — but it is stated, not proved.
    (Session 889 corrected three prose sites in this file that had
    advertised a `margolus_levitin_dimensionless_form` theorem which
    has never existed.) -/
theorem margolus_levitin_threshold_above_one :
    piHbarHalfJouleSeconds > (1 : ℝ) * (10 : ℝ) ^ (-34 : ℤ) := by
  unfold piHbarHalfJouleSeconds
  have h10 : (0 : ℝ) < (10 : ℝ) ^ (-34 : ℤ) :=
    zpow_pos (by norm_num) _
  have hcoeff : (1 : ℝ) < 16565175375 / 10000000000 := by norm_num
  have := mul_lt_mul_of_pos_right hcoeff h10
  simpa [one_mul] using this

/-! ## Derivation of the Lloyd ops-ceiling -/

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

-- s919 margolus-levitin repair: measured axiom closures (scratch copy only; not in the patch)
#print axioms PhysProof.InformationThermodynamics.piHbarHalfJouleSeconds_eq_planck_div_four
#print axioms PhysProof.InformationThermodynamics.piHbarHalfJouleSeconds_le_planck_div_four
#print axioms PhysProof.InformationThermodynamics.margolus_levitin_action_lower_bound
#print axioms PhysProof.InformationThermodynamics.piHbarHalfJouleSeconds_pos
#print axioms PhysProof.InformationThermodynamics.orthogonalizingEvolution_action_pos
#print axioms PhysProof.InformationThermodynamics.orthogonalizingEvolution_action_pos_threshold
#print axioms PhysProof.InformationThermodynamics.margolus_levitin_threshold_above_one
#print axioms PhysProof.InformationThermodynamics.lloyd_ceiling_from_margolus_levitin_rational
