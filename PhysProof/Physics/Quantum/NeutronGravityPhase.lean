/- @dashboard
id: neutron_gravity_phase
label: Neutron gravity — phase, mass ratio and finite-speed correction
phase: 2
difficulty: medium
blocks: neutron_interferometry_test
blockedBy:
witness_level: declared
desc: Derives the rectangular two-arm phase from constant-momentum path integrals and an explicit energy balance. Connects the leading uniform-gravity phase to the gravitational/inertial mass ratio via de Broglie kinematics, with a signed finite-speed correction and bounded-offset inference. Arm cancellation, fixed geometry and the phase law are model assumptions; crystal dynamics are not derived.
relevance: Separates the gravitational response from the apparatus phase offset before using the COW measurement.
diffRationale: Integral evaluation, energy factorization, nonzero-reference division and a quantitative remainder bound, guarded by pure-kernel checks.
ref: Galiautdinov and Ryder (2017), Section 2, equations 1–7; distinct-mass and remainder extension here
url: https://doi.org/10.1007/s10714-017-2241-8
-/

/- PLAIN
A neutron wave follows two horizontal paths at different heights. In this declared model, gravity makes the upper path slower, so the two waves accumulate different phases. The derivation keeps that speed difference instead of discarding it: the correction raises the predicted phase. Dividing by a nonzero reference isolates the gravitational-to-inertial mass ratio, but an apparatus phase offset remains. A bound on that offset is needed before the measured phase can constrain the mass ratio.
confidence: 90
breaks: The drawing shows the assumed straight paths and their phase difference; it does not derive crystal diffraction or the cancellation of the other path segments.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <path d="M12 20 H62 M12 46 H62" stroke="var(--text2)"/>
  <path d="M30 20 L35 17 M30 20 L35 23 M40 46 L45 43 M40 46 L45 49" stroke="var(--text2)"/>
  <path d="M18 25 V41 M15 38 L18 41 L21 38" stroke="var(--text2)"/>
  <path d="M12 64 Q18 54 24 64 T36 64 T48 64" stroke="var(--green)"/>
  <path d="M24 64 Q30 54 36 64 T48 64 T60 64" stroke="var(--text2)"/>
</svg>
-/

import Mathlib.MeasureTheory.Integral.IntervalIntegral.Basic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Positivity
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

namespace PhysProof.NeutronGravityPhase

/-! # A declared two-arm model, not full interferometer dynamics

The phase law `integral p dx / hbar`, fixed horizontal arms, cancellation of the
other path segments, uniform gravitational potential `mg * g * height`, and
nonrelativistic kinetic energy `mi * v^2 / 2` are physical model inputs.
The energy-balance hypothesis below is not inferred from the observed phase.
We distinguish inertial mass `mi` from gravitational mass `mg`.

Galiautdinov–Ryder, Gen. Relativ. Gravit. 49, 82 (2017),
DOI 10.1007/s10714-017-2241-8, Sec. 2, Eqs. (1)–(7), gives the rectangular
momentum-phase and energy-balance construction at equal masses. This module
retains distinct masses and bounds the finite-speed replacement rather than
silently replacing the upper-arm speed by the lower-arm speed.

All real parameters are numerical values in one consistent unit system.
The signed area is horizontal-arm length times vertical separation; a tilted
loop uses the corresponding gravity-sensitive projection. Path deflection,
crystal thickness/dynamical diffraction, Sagnac phases, wavelength calibration,
and reconstruction of a phase from counts remain outside this model.
-/

/-- Spatial matter-wave phase along a straight segment of length `length`
with constant momentum, using the declared semiclassical phase law. -/
noncomputable def segmentPhase (momentum length hbar : ℝ) : ℝ :=
  (∫ _x in (0 : ℝ)..length, momentum) / hbar

/-- Lower-arm phase minus upper-arm phase, with the other segments assumed
cancelled and constant speeds on the two horizontal arms. -/
noncomputable def rectangularPhase (mi length lowerSpeed upperSpeed hbar : ℝ) : ℝ :=
  segmentPhase (mi * lowerSpeed) length hbar -
    segmentPhase (mi * upperSpeed) length hbar

/-- Evaluation of the path integrals, prior to imposing energy conservation. -/
theorem rectangularPhase_eq (mi length v u hbar : ℝ) :
    rectangularPhase mi length v u hbar = mi * (v - u) * length / hbar := by
  simp only [rectangularPhase, segmentPhase, intervalIntegral.integral_const,
    sub_zero, smul_eq_mul]
  ring

/-- Leading uniform-gravity phase, signed by the projected area orientation.
Its derivation from energy conservation uses the correction factor below. -/
noncomputable def leadingPhase (mg g area speed hbar : ℝ) : ℝ :=
  mg * g * area / (hbar * speed)

/-- Exact correction when the two arms have unequal speeds. -/
noncomputable def speedCorrection (v u : ℝ) : ℝ := 2 * v / (v + u)

/-- Energy conservation yields the leading phase times an exact correction.
The orientation is lower minus upper phase, and `height` is upper minus lower
height. The path cancellation and uniform-field energy model are explicit inputs. -/
theorem rectangularPhase_from_energy
    (mi mg g length height v u hbar : ℝ)
    (hv : v ≠ 0) (hsum : v + u ≠ 0) (hh : hbar ≠ 0)
    (henergy : mi * v ^ 2 / 2 - mi * u ^ 2 / 2 = mg * g * height) :
    rectangularPhase mi length v u hbar =
      leadingPhase mg g (length * height) v hbar * speedCorrection v u := by
  rw [rectangularPhase_eq]
  unfold leadingPhase speedCorrection
  field_simp
  nlinarith [congrArg (fun x : ℝ => 2 * length * x) henergy]

/-- The dimensionless potential-to-lower-kinetic-energy fraction, expressed
using the speeds related by energy conservation. -/
noncomputable def energyFraction (v u : ℝ) : ℝ := (v ^ 2 - u ^ 2) / v ^ 2

/-- With a nonnegative slower upper speed, the finite-speed correction is
upward, and its relative excess is bounded by the potential-energy fraction.
Thus `eta` is an independently bounded approximation error, not fitted data. -/
theorem speedCorrection_bounds {v u eta : ℝ}
    (hv : 0 < v) (hu : 0 ≤ u) (huv : u ≤ v)
    (heta : energyFraction v u ≤ eta) :
    1 ≤ speedCorrection v u ∧ speedCorrection v u ≤ 1 + eta := by
  have hs : 0 < v + u := by linarith
  have hv2 : 0 < v ^ 2 := sq_pos_of_pos hv
  constructor
  · unfold speedCorrection
    apply (le_div_iff₀ hs).2
    linarith
  · have hbase : speedCorrection v u ≤ 1 + energyFraction v u := by
      unfold speedCorrection energyFraction
      apply (div_le_iff₀ hs).2
      have heq : (1 + (v ^ 2 - u ^ 2) / v ^ 2) * (v + u) =
          ((2 * v ^ 2 - u ^ 2) * (v + u)) / v ^ 2 := by
        field_simp
        ring
      rw [heq, le_div_iff₀ hv2]
      have hp : 0 ≤ u * (v - u) * (2 * v + u) :=
        mul_nonneg (mul_nonneg hu (sub_nonneg.mpr huv)) (by linarith)
      nlinarith [hp]
    linarith

/-- The speed-based energy fraction is the potential/kinetic ratio once
energy conservation is imposed. Nonzero mass/speed exclude division by zero. -/
theorem energyFraction_from_energy
    (mi mg g height v u : ℝ) (hmi : mi ≠ 0) (hv : v ≠ 0)
    (henergy : mi * v ^ 2 / 2 - mi * u ^ 2 / 2 = mg * g * height) :
    energyFraction v u = 2 * mg * g * height / (mi * v ^ 2) := by
  unfold energyFraction
  field_simp
  nlinarith [henergy]

/-- Nonrelativistic de Broglie speed using Planck's `h`, not reduced `hbar`. -/
noncomputable def deBroglieSpeed (mi wavelength h : ℝ) : ℝ := h / (mi * wavelength)

/-- COW phase in wavelength coordinates, with distinct gravitational and
inertial masses. This is the leading phase, not a fitted phase estimate. -/
noncomputable def wavelengthPhase (mi mg g area wavelength h : ℝ) : ℝ :=
  2 * Real.pi * mi * mg * g * area * wavelength / h ^ 2

/-- Substituting de Broglie kinematics and `hbar = h/(2*pi)` derives the
wavelength form. Positive input values give a physical speed; this algebraic
identity also holds for signed nonzero inputs. -/
theorem leadingPhase_deBroglie (mi mg g area wavelength h : ℝ)
    (hmi : mi ≠ 0) (hlam : wavelength ≠ 0) (hh : h ≠ 0) :
    leadingPhase mg g area (deBroglieSpeed mi wavelength h) (h / (2 * Real.pi)) =
      wavelengthPhase mi mg g area wavelength h := by
  unfold leadingPhase deBroglieSpeed wavelengthPhase
  field_simp

/-- The reference uses the same inertial mass and geometry but imposes `mg=mi`.
It must be nonzero before it can be used to normalize a measured phase. -/
theorem wavelengthPhase_reference_pos {mi g area wavelength h : ℝ}
    (hmi : 0 < mi) (hg : 0 < g) (ha : 0 < area)
    (hlam : 0 < wavelength) (hh : 0 < h) :
    0 < wavelengthPhase mi mi g area wavelength h := by
  unfold wavelengthPhase
  positivity

/-- Geometry and wavelength cancel only for a shared, nonzero EP reference.
This is the mass-ratio observable; it is not itself an experimental EP proof. -/
theorem wavelengthPhase_ratio (mi mg g area wavelength h : ℝ)
    (hmi : mi ≠ 0)
    (href : wavelengthPhase mi mi g area wavelength h ≠ 0) :
    wavelengthPhase mi mg g area wavelength h /
      wavelengthPhase mi mi g area wavelength h = mg / mi := by
  apply (div_eq_iff href).2
  unfold wavelengthPhase
  field_simp

/-- Composition of the phase integrals, energy balance and de Broglie law.
The two kinematic equalities and energy balance are physical assumptions;
the resulting normalized phase is derived, rather than assumed. -/
theorem rectangularPhase_ratio_from_energy
    (mi mg g length height v u hbar wavelength h : ℝ)
    (hmi : mi ≠ 0) (hlam : wavelength ≠ 0) (hh : h ≠ 0)
    (hv : v ≠ 0) (hsum : v + u ≠ 0) (hhbar : hbar ≠ 0)
    (hkin : v = deBroglieSpeed mi wavelength h)
    (hplanck : hbar = h / (2 * Real.pi))
    (henergy : mi * v ^ 2 / 2 - mi * u ^ 2 / 2 = mg * g * height)
    (href : wavelengthPhase mi mi g (length * height) wavelength h ≠ 0) :
    rectangularPhase mi length v u hbar /
        wavelengthPhase mi mi g (length * height) wavelength h =
      mg / mi * speedCorrection v u := by
  rw [rectangularPhase_from_energy _ _ _ _ _ _ _ _ hv hsum hhbar henergy,
    hkin, hplanck, leadingPhase_deBroglie _ _ _ _ _ _ hmi hlam hh,
    mul_div_right_comm, wavelengthPhase_ratio _ _ _ _ _ _ hmi href]

/-- An uncorrected phase can include any apparatus offset `delta`; its
normalized contribution survives even when ideal geometry cancels. -/
theorem observed_ratio (mi mg g area wavelength h factor delta : ℝ)
    (hmi : mi ≠ 0)
    (href : wavelengthPhase mi mi g area wavelength h ≠ 0) :
    (wavelengthPhase mi mg g area wavelength h * factor + delta) /
      wavelengthPhase mi mi g area wavelength h =
      mg / mi * factor + delta / wavelengthPhase mi mi g area wavelength h := by
  rw [add_div, mul_div_right_comm, wavelengthPhase_ratio _ _ _ _ _ _ hmi href]

/-- A bounded normalized additive error expands a measured interval into an
interval for the modeled ratio. This uses an independent error bound, rather
than inferring the apparatus correction from the desired conclusion. -/
theorem ratio_mem_of_bounded_offset {ratio offset observed lo hi epsilon : ℝ}
    (hmodel : observed = ratio + offset) (hobs : observed ∈ Set.Icc lo hi)
    (hoffset : |offset| ≤ epsilon) :
    ratio ∈ Set.Icc (lo - epsilon) (hi + epsilon) := by
  rcases hobs with ⟨hl, hh⟩
  rcases abs_le.mp hoffset with ⟨hel, heh⟩
  constructor <;> linarith

/-- Inverting a multiplicative correction and an additive offset propagates
their independently supplied bounds into a mass-ratio interval. Nonnegative
mass ratio and a positive correction are essential for the inequality signs. -/
theorem mass_ratio_bounds_with_correction
    {ratio factor offset observed lo hi eta epsilon : ℝ}
    (hratio : 0 ≤ ratio) (heta : 0 ≤ eta)
    (hfactor : 1 ≤ factor ∧ factor ≤ 1 + eta)
    (hmodel : observed = ratio * factor + offset)
    (hobs : observed ∈ Set.Icc lo hi) (hoffset : |offset| ≤ epsilon) :
    ratio ∈ Set.Icc ((lo - epsilon) / (1 + eta)) (hi + epsilon) := by
  have hb := ratio_mem_of_bounded_offset hmodel hobs hoffset
  have hlow : ratio ≤ ratio * factor := by
    simpa using mul_le_mul_of_nonneg_left hfactor.1 hratio
  have hhigh : ratio * factor ≤ ratio * (1 + eta) :=
    mul_le_mul_of_nonneg_left hfactor.2 hratio
  constructor
  · apply (div_le_iff₀ (by linarith : 0 < 1 + eta)).2
    linarith [hb.1]
  · linarith [hb.2]

/-- Without an independent apparatus-offset bound, every candidate modeled
ratio can reproduce the same observed value. This is a falsifying control
against interpreting interval arithmetic as an unconditional EP determination. -/
theorem unbounded_offset_nonidentifiable (ratio observed : ℝ) :
    ∃ offset : ℝ, observed = ratio + offset := by
  exact ⟨observed - ratio, by ring⟩

/-- Zero area removes the gravitational signal; normalization would be invalid. -/
theorem wavelengthPhase_zero_area (mi mg g wavelength h : ℝ) :
    wavelengthPhase mi mg g 0 wavelength h = 0 := by simp [wavelengthPhase]

/-- Zero gravity removes the signal in the declared uniform-field model. -/
theorem wavelengthPhase_zero_gravity (mi mg area wavelength h : ℝ) :
    wavelengthPhase mi mg 0 area wavelength h = 0 := by simp [wavelengthPhase]

/-- Reversing the projected loop orientation reverses the gravitational phase. -/
theorem wavelengthPhase_reverse_area (mi mg g area wavelength h : ℝ) :
    wavelengthPhase mi mg g (-area) wavelength h =
      -wavelengthPhase mi mg g area wavelength h := by
  unfold wavelengthPhase
  ring

#check rectangularPhase_from_energy
#check speedCorrection_bounds
#check leadingPhase_deBroglie
#check rectangularPhase_ratio_from_energy
#check observed_ratio
#check mass_ratio_bounds_with_correction

example : speedCorrection 2 1 = (4 : ℝ) / 3 := by norm_num [speedCorrection]
example : energyFraction 2 1 = (3 : ℝ) / 4 := by norm_num [energyFraction]
example : ¬ speedCorrection 2 1 ≤ (1 : ℝ) := by norm_num [speedCorrection]

/-- A nonzero-height, nonzero-gravity energy-balance instance with a small
correction. These are dimensionally consistent model values, not fitted data. -/
example : (1 : ℝ) * 2001 ^ 2 / 2 - 1 * 2000 ^ 2 / 2 = 1 * (4001 / 2) * 1 ∧
    energyFraction 2001 2000 ≤ (1 : ℝ) / 1000 := by
  norm_num [energyFraction]

/-- Joint nondegeneracy control for the model assumptions. Both speeds,
gravity, height, wavelength and reference phase are nonzero in this example;
the de Broglie and Planck relations hold alongside energy conservation.
These illustrative unit-system values are not experimental parameters. -/
theorem declared_model_inputs_inhabited :
    deBroglieSpeed 1 (2 * Real.pi / 2001) (2 * Real.pi) = 2001 ∧
    (2 * Real.pi) / (2 * Real.pi) = 1 ∧
    (1 : ℝ) * 2001 ^ 2 / 2 - 1 * 2000 ^ 2 / 2 = 1 * (4001 / 2) * 1 ∧
    0 < 2 * Real.pi / 2001 ∧
    0 < wavelengthPhase 1 1 (4001 / 2) (1 * 1) (2 * Real.pi / 2001) (2 * Real.pi) := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · unfold deBroglieSpeed
    field_simp
  · exact div_self (mul_ne_zero (by norm_num) Real.pi_ne_zero)
  · norm_num
  · positivity
  · apply wavelengthPhase_reference_pos <;> positivity

assert_pure_kernel rectangularPhase_from_energy
assert_pure_kernel speedCorrection_bounds
assert_pure_kernel energyFraction_from_energy
assert_pure_kernel leadingPhase_deBroglie
assert_pure_kernel wavelengthPhase_ratio
assert_pure_kernel rectangularPhase_ratio_from_energy
assert_pure_kernel observed_ratio
assert_pure_kernel ratio_mem_of_bounded_offset
assert_pure_kernel mass_ratio_bounds_with_correction
assert_pure_kernel unbounded_offset_nonidentifiable
assert_pure_kernel wavelengthPhase_zero_area
assert_pure_kernel wavelengthPhase_zero_gravity
assert_pure_kernel wavelengthPhase_reverse_area
assert_pure_kernel declared_model_inputs_inhabited

end PhysProof.NeutronGravityPhase
