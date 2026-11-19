/- @dashboard
id: muonic_hydrogen_radial_superposition
label: Muonic hydrogen — every spherical proton is a sum of shells; the 2P level shifts only at higher order
domain: particle_physics
phase: 10
difficulty: medium
blocks:
blockedBy: muonic_hydrogen_proton_radius
desc: Extends the muonic-hydrogen finite-size node from a charged shell to every nonnegative spherical charge distribution (a charge density that changes sign is not covered), and settles the 2P level at the same order. A distribution is a finite measure ν on shell radii; its potential dent is the ν-superposition of shell dents, which is nonnegative, so Tonelli swaps the two integrals and the shell identity ∫4πr²δV dr = (2π/3)s² becomes (2π/3)∫s² dν for every finite ν with nonnegative support and finite second moment. The uniform ball (whose dent the superposition rebuilds, recovering the parent's ball identity for R > 0 without its polynomial integral) and the exponential (dipole) proton with ⟨r²⟩ = 12a² are instances; a shell at negative radius is a kernel counterexample to dropping the support condition. The 2P function r·e^{−r/2a} is proved to solve the l = 1 Coulomb equation at E = −α²m/8; its density vanishes at the origin, so for a, s > 0 a shell of radius s overlaps it by between e^{−s/a}(π/5)s⁴ and (π/5)s⁴: divided by s² this tends to 0 as s → 0⁺, while for 0 < s ≤ 0.003a the 2S overlap divided by s² stays above 0.99·8π/3. By superposition, every proton supported inside 0.004 a_μ (about 1.14 fm) has its first-order 2S shift within 1 % below c₀∫s² dν and its 2P shift at most ((R/a_μ)²/40)·c₀∫s² dν; for a uniformly charged proton with the extracted rms radius the 2P shift is below 2·10⁻⁶ meV.
relevance: Removes two items from the parent module's list of steps that were not formalised (superposition of shells; the 2P finite-size shift at this order) and extends its 1 % shell bracket to every distribution supported inside 0.004 a_μ (about 1.14 fm), including the uniform-ball proton of the extracted radius. First-order perturbation theory stays the definition, the potential of a distribution is taken as the superposition of shell potentials, and the 2P statements are non-relativistic.
diffRationale: Tonelli on a nonnegative integrand (Mathlib lintegral_lintegral_swap) with ENNReal/Bochner conversions, withDensity measures for the ball and the exponential proton, polynomial interval integrals, Mathlib's Gamma integral, HasDerivAt for the l = 1 radial equation, a squeeze for the s → 0⁺ limit, and exact rational bounds for the muonic numbers.
ref: Antognini et al., Ann. Phys. 331, 127 (2013) — the theory frame inherited from muonic_hydrogen_proton_radius; no new numerical values are cited here
-/

/- PLAIN
A proton is not a thin shell of charge but a cloud. This module proves that whatever
spherical shape the cloud has (with a finite mean-square radius and a charge density that is
nowhere negative), once it is built from thin shells, the leading-order rise of the muon's 2S
level per unit of mean-square radius is the one a single shell gives: the shells simply add.
For clouds that end inside about 1.14 fm the exact first-order rise is within 1 % of it; beyond
that leading order the shape can still matter, and nothing is proved here about the exact rise
for a cloud with an endless tail. A uniformly charged ball and the exponential cloud behind the "dipole" formula
are worked out as examples. It also proves why the 2P level, the other end of the measured
transition, barely moves: the 2P wave is zero at the centre, so a small cloud dents it by an
amount that shrinks like the fourth power of its size instead of the square. For a uniformly
charged proton of the measured size that is below two millionths of a meV, about a thousand
times smaller than the experiment's error bar.
confidence: 80
breaks: That an energy shift is the overlap of the dent with the wave's density is first-order perturbation theory, taken as the definition. That a cloud's electric potential is the sum of its shells' potentials is the input, not derived from Gauss's law here. The 2P statements are non-relativistic; relativistic finite-size effects on P states are not modelled. The 1 % bracket needs the cloud to end inside about 1.14 fm, so it covers the uniform ball but not the exponential cloud, whose tail never ends. A cloud whose charge density changes sign somewhere is not covered: the shells are added with nonnegative weights.
-/

import PhysProof.Validation.ParticlePhysics.MuonicHydrogenProtonRadius
import PhysProof.Util.AssertPureKernel
import Mathlib.MeasureTheory.Integral.Prod

/-!
# Muonic hydrogen: radial superposition of shells, and the 2P finite-size shift

One-line answer: for every finite measure `ν` on shell radii with nonnegative support and
finite second moment, the superposed potential dent obeys
`∫₀^∞ 4πr²·δV_ν(r) dr = (2π/3)·∫ s² dν(s)` (`radial_superposition_moment`); the 2P radial
function `r·e^{−r/(2a)}` solves the `l = 1` Coulomb equation at `E = −α²m/8`
(`psi2P_radial_equation`), and for `a, s > 0` its overlap with a shell of radius `s` lies
between `e^{−s/a}(π/5)s⁴` and `(π/5)s⁴` (`shell2P_bracket`), so divided by `s²` it tends to
`0` as `s → 0⁺` (`shell2P_div_sq_tendsto`).

## The physics

The parent module `MuonicHydrogenProtonRadius` proves the two ingredients of the leading
finite-size coefficient `c₀ = (1/12)·α⁴·m_r³/(ħc)²` for a *shell* of charge: the moment
`∫₀ˢ 4πr²(1/r − 1/s) dr = (2π/3)s²` and `|ψ_2S(0)|² = 1/(8πa³)`. Its "Where it breaks" lists
two steps as not formalised: the extension to an arbitrary spherical distribution by
superposition, and the vanishing of the 2P finite-size shift at this order. This module
proves both, inside the same model.

*Superposition.* A spherical distribution is a measure `ν` on shell radii (for a density
`ρ ≥ 0`, `ν(ds) = 4πs²ρ(s) ds`). Its dent is `δV_ν(r) = ∫ shellDent s r dν(s)` with
`shellDent s r = (1/r − 1/s)·1_{r<s}` in units of `αħc`. For `r > 0` the integrand is
nonnegative, so for any continuous weight `w ≥ 0` Tonelli gives
`∫₀^∞ 4πr²·w·δV_ν = ∫ (∫₀^∞ 4πr²·w·shellDent s) dν(s)` (`superposition_weighted`): the
overlap of a radial density with the distribution's dent is the `ν`-integral of its
overlaps with single shells. With `w = 1` and the shell identity this is the `(2π/3)⟨r²⟩`
law; with `w = psi2S²` it carries the parent's shell bracket to every distribution supported
inside `2a` (`superposition_2S_bracket`); with `w = psi2P²` it bounds the 2P overlap by
`(π/5)·∫ s⁴ dν` (`superposition_2P_bound`).

*The 2P level.* `psi2P a r = r·e^{−r/(2a)}` vanishes at the origin. Inside a shell of radius
`s ≪ a` its density `r²·e^{−r/a}` is of order `s²`, so the overlap with the dent is of order
`s⁴`, against `s²` for 2S. The shift is not zero (`shell2P_pos`); it is higher order.

## Main definitions

* `MuonicHydrogen.shellDent s r` — the dent of a shell of radius `s` at radius `r`.
* `MuonicHydrogen.superposedDent ν r` — the dent of the distribution `ν`.
* `MuonicHydrogen.ballShells R` — the uniformly charged ball as a shell measure.
* `MuonicHydrogen.dipoleShells a` — the exponential proton `e^{−r/a}/(8πa³)`.
* `MuonicHydrogen.psi2P a r` — the unnormalised 2P radial function `r·e^{−r/(2a)}`.
* `MuonicHydrogen.shell2PFirstOrderShift s` — the 2P counterpart of the parent's
  `shellFirstOrderShift`.
* `MuonicHydrogen.firstOrderShift2S ν`, `firstOrderShift2P ν` — the first-order 2S and 2P
  shifts (meV) of a proton with shell measure `ν` (they reduce to the shell functionals on
  `δ_s`: `firstOrderShift2S_dirac`, `firstOrderShift2P_dirac`).
* `MuonicHydrogen.ballProtonRadius` — the edge `√(5/3)·r_p` of a uniform-ball proton with
  the extracted rms radius.

## Main results

* `MuonicHydrogen.superposition_weighted` — the weighted superposition (Tonelli) theorem.
* `MuonicHydrogen.radial_superposition_moment` — the `(2π/3)·∫ s² dν` law for every finite
  `ν` with nonnegative support and finite second moment;
  `superposition_fails_for_negative_radius` — the support condition cannot be dropped.
* `MuonicHydrogen.superposedDent_ballShells` — the superposition rebuilds the ball's dent;
  `ball_moment_eq_two_pi_third_msr_via_superposition` — the parent's ball identity
  recovered for `R > 0`; `dipoleShells_second_moment` (`⟨r²⟩ = 12a²`), `dipole_superposition_moment`
  (`8πa²`); `ballShells_total`, `dipoleShells_total` — both carry total charge `1`.
* `MuonicHydrogen.psi2P_radial_equation` — the `l = 1` radial equation at `E = −α²m/8`;
  `psi2P_eq_zero_iff` — no radial node; `psi2P_norm` — `∫₀^∞ 4πr²·psi2P² = 96π a⁵`;
  `psi2P_not_l0_solution` — the centrifugal term cannot be dropped.
* `MuonicHydrogen.shell2P_bracket`, `shell2P_div_sq_tendsto`, `shell2P_pos` — the 2P shell
  overlap is positive, of order `s⁴`, and `o(s²)`; `shell2S_div_sq_ge` — the 2S overlap is
  not `o(s²)`.
* `MuonicHydrogen.shell2PFirstOrderShift_bounds` — for a shell of radius `r_p` (central
  value) the 2P shift is at most `((r_p/a_μ)²/40)·c₀·r_p² < 10⁻⁶` meV.
* `MuonicHydrogen.superposition_2S_bracket`, `superposition_2P_bound`,
  `superposition_2P_bound_support` — the shell results for general distributions.
* `MuonicHydrogen.firstOrderShift2S_bracket` — for every finite `ν` supported in `[0, R]`
  with `R ≤ 0.004·a_μ`, `0.99·c₀·∫ s² dν ≤ ΔE_2S(ν) ≤ c₀·∫ s² dν`;
  `firstOrderShift2P_le` — `0 ≤ ΔE_2P(ν) ≤ ((R/a_μ)²/40)·c₀·∫ s² dν` for every `R`.
* `MuonicHydrogen.ballProton_firstOrderShift2S_bracket`, `ballProton_firstOrderShift2P_lt` —
  a uniformly charged proton with the extracted rms radius: 2S shift in `[0.99, 1]·c₀·r_p²`,
  2P shift below `2·10⁻⁶` meV.

## Why this matters

The extracted proton radius rests on the coefficient of `⟨r²⟩` in the 2S–2P splitting. The
parent proved that coefficient's two ingredients only for a shell and cited the 2P side. Here
the leading-order moment `∫₀^∞ 4πr²·δV_ν` is shown to equal `(2π/3)·∫ s² dν` for every
spherical distribution of nonnegative charge with finite second moment (the shape enters that
moment only through `∫ s² dν`); the exact first-order 2S shift is pinned to within 1 % of
`c₀·∫ s² dν` only for distributions supported inside `0.004·a_μ`
(`firstOrderShift2S_bracket`), so beyond leading order the shape is not shown to drop out.
For every proton supported inside a radius `R`, the 2P level is shown to contribute at most
a fraction `(R/a_μ)²/40` of the leading 2S term. Within this first-order, non-relativistic model the
splitting's size dependence at this order is therefore the 2S shift alone.

## Where it breaks

* First-order perturbation theory is the frame: every "shift" is the overlap `∫ δV·|ψ|²`,
  taken as the definition (as in the parent), not derived from a Hilbert-space formalism.
* The dent of a distribution is *defined* as the superposition of shell dents. That this is
  its electrostatic potential (linearity, the shell theorem, Gauss's law) is the modelling
  input; it is not derived from Poisson's equation here.
* `ν` is any finite measure; the physical normalisation `ν(ℝ) = 1` (total charge `e`), under
  which `∫ s² dν = ⟨r²⟩`, is not assumed by the theorems and is checked only for the two
  instances (`ballShells_total`, `dipoleShells_total`).
* `ν` is a nonnegative measure: a charge density that changes sign is not covered. The
  superposition step is Tonelli on a nonnegative integrand (`lintegral_lintegral_swap`); a
  signed distribution would need Fubini with an integrability hypothesis (or a signed
  measure) instead, which is not done here.
* The 2P statements are non-relativistic Schrödinger statements for the radial function;
  the angular factor integrates to one for a spherical dent and is not formalised.
  Relativistic finite-size effects on P states are not modelled. `psi2P` is identified as
  the 2P state by its `l = 1` equation, energy and lack of a radial node; completeness of the
  Coulomb spectrum is not proved.
* The 2S bracket for general distributions needs compact support (`R ≤ 2a`, and
  `R ≤ 0.004·a_μ` for the 1 % statement). The exponential proton has unbounded support, so
  only its moment identity is proved here, not a bracket for its first-order shift.
* `shell2P_bracket` and `shell2P_div_sq_tendsto` are for a single shell. For a general
  distribution the 2P bound is `(π/5)·∫ s⁴ dν` (`superposition_2P_bound`); "higher order" then
  means the ratio bound `(R/a_μ)²/40` for support radius `R`
  (`superposition_2P_bound_support`, `firstOrderShift2P_le`), not a limit statement.
* The muonic numbers use the parent's encoded constants and its extracted `r_p`, which rests
  on cited Lamb-shift theory coefficients; `shell2PFirstOrderShift_bounds` and the ball-proton
  theorems are evaluated at the central radius only. The uniform ball is a model of the
  proton, not the proton.

Provenance: session 1062, task `claude-muonic-hydrogen-shell-superposition-2p-2026-11-19`.
-/

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

namespace PhysProof.MuonicHydrogen

open MeasureTheory Set

/-! ## Shell dents and their superposition -/

/-- **The dent of a charged shell**, in units of `αħc`. A spherical shell of radius `s`
    carrying the proton's charge replaces the point-Coulomb potential energy `−αħc/r` by
    `−αħc/s` inside the shell and leaves it unchanged outside, so the difference is
    `1/r − 1/s` for `r < s` and `0` for `r ≥ s` (the shell theorem, used as the model, as in
    the parent's `shell_potential_moment`). Only `r > 0` is physical. -/
noncomputable def shellDent (s r : ℝ) : ℝ := if r < s then 1 / r - 1 / s else 0

/-- **The dent of a general spherical charge distribution.** The distribution is a measure
    `ν` on shell radii (for a charge density `ρ ≥ 0`, `ν(ds) = 4πs²ρ(s) ds`; `ν` is a
    nonnegative measure, so a density that changes sign is not covered; `ν(ℝ)` is the total
    charge in units of `e`), and its dent is the superposition `∫ shellDent s r dν(s)`. That
    an electrostatic potential is the superposition of its shells' potentials (linearity and
    the shell theorem) is the modelling input; it is not derived here from Poisson's
    equation. Meaningful for `r > 0`. -/
noncomputable def superposedDent (ν : Measure ℝ) (r : ℝ) : ℝ := ∫ s, shellDent s r ∂ν

/-- Joint measurability of `(r, s) ↦ shellDent s r`, needed for Tonelli. -/
theorem measurable_shellDent : Measurable (fun p : ℝ × ℝ => shellDent p.2 p.1) := by
  unfold shellDent
  exact Measurable.ite (measurableSet_lt measurable_fst measurable_snd) (by fun_prop)
    measurable_const

/-- The dent is nonnegative at every `r > 0`: inside the shell `1/r ≥ 1/s`. -/
theorem shellDent_nonneg {r : ℝ} (hr : 0 < r) (s : ℝ) : 0 ≤ shellDent s r := by
  unfold shellDent
  split_ifs with h
  · have : 1 / s ≤ 1 / r := one_div_le_one_div_of_le hr h.le
    linarith
  · exact le_rfl

/-- The dent is at most `1/r` at `r > 0`, uniformly in `s`; so it is integrable against any
    finite measure on shell radii. -/
theorem shellDent_le {r : ℝ} (hr : 0 < r) (s : ℝ) : shellDent s r ≤ 1 / r := by
  unfold shellDent
  split_ifs with h
  · have : 0 < 1 / s := by have := hr.trans h; positivity
    linarith
  · positivity

/-- Outside (or on) the shell the dent vanishes. -/
theorem shellDent_eq_zero_of_le {r s : ℝ} (h : s ≤ r) : shellDent s r = 0 := by
  unfold shellDent; rw [ite_eq_right_iff.mpr (fun h' => absurd h' (not_lt.mpr h))]

/-- Inside the shell the dent is `1/r − 1/s`. -/
theorem shellDent_of_lt {r s : ℝ} (h : r < s) : shellDent s r = 1 / r - 1 / s := by
  unfold shellDent; simp [h]

/-- For a continuous weight `w`, `r ↦ 4πr²·w(r)·shellDent s r` is integrable on `(0, ∞)`: it
    vanishes for `r ≥ s` and equals the continuous `w(r)·(4πr − 4πr²/s)` on `(0, s)`. -/
theorem integrableOn_shell_weighted (w : ℝ → ℝ) (hw : Continuous w) (s : ℝ) :
    IntegrableOn (fun r => 4 * Real.pi * r ^ 2 * w r * shellDent s r) (Ioi 0) := by
  have hg : Continuous (fun r : ℝ => w r * (4 * Real.pi * r - 4 * Real.pi / s * r ^ 2)) := by
    fun_prop
  have h1 : IntegrableOn (fun r => 4 * Real.pi * r ^ 2 * w r * shellDent s r) (Ioo 0 s) := by
    refine (hg.integrableOn_Icc.mono_set Ioo_subset_Icc_self).congr_fun ?_ measurableSet_Ioo
    intro r hr
    have hr0 : r ≠ 0 := hr.1.ne'
    have hs : s ≠ 0 := (hr.1.trans hr.2).ne'
    simp only
    rw [shellDent_of_lt hr.2]
    field_simp
  refine h1.of_forall_sdiff_eq_zero measurableSet_Ioi ?_
  intro r hr
  have hr0 : 0 < r := hr.1
  have : s ≤ r := by
    by_contra h
    exact hr.2 ⟨hr0, lt_of_not_ge h⟩
  rw [shellDent_eq_zero_of_le this, mul_zero]

/-- **Shell identity on `(0, ∞)`**: for `s ≥ 0`, `∫₀^∞ 4πr²·shellDent s r dr = (2π/3)s²`.
    This is the parent's `shell_potential_moment` rewritten over `(0, ∞)`. For `s < 0` the
    left side is `0`, so `s ≥ 0` is needed. -/
theorem shellDent_moment (s : ℝ) (hs : 0 ≤ s) :
    ∫ r in Ioi (0 : ℝ), 4 * Real.pi * r ^ 2 * shellDent s r = 2 * Real.pi / 3 * s ^ 2 := by
  rw [setIntegral_eq_of_subset_of_forall_sdiff_eq_zero measurableSet_Ioi Ioo_subset_Ioi_self]
  · rw [← integral_Ioc_eq_integral_Ioo, ← intervalIntegral.integral_of_le hs,
      ← shell_potential_moment s]
    refine intervalIntegral.integral_congr_ae ?_
    refine Filter.Eventually.of_forall (fun r hr => ?_)
    rw [uIoc_of_le hs] at hr
    rcases eq_or_lt_of_le hr.2 with h | h
    · subst h; rw [shellDent_eq_zero_of_le le_rfl]; simp
    · rw [shellDent_of_lt h]
  · intro r hr
    have hr0 : 0 < r := hr.1
    have : s ≤ r := by
      by_contra h
      exact hr.2 ⟨hr0, lt_of_not_ge h⟩
    rw [shellDent_eq_zero_of_le this, mul_zero]

/-- **Superposition theorem (weighted Tonelli).** For a finite measure `ν` on shell radii and
    a continuous weight `w ≥ 0` (a radial density such as `ψ²`), the overlap of `w` with the
    superposed dent is the `ν`-integral of its overlaps with single shells:
    `∫₀^∞ 4πr²·w(r)·δV_ν(r) dr = ∫ (∫₀^∞ 4πr²·w(r)·shellDent s r dr) dν(s)`, and the
    left integrand is integrable. The integrand is nonnegative for `r > 0`, so the order of
    integration is swapped by Tonelli (`lintegral_lintegral_swap`). The hypothesis `hInt`
    (the single-shell overlaps are `ν`-integrable) is what gives integrability of the left
    side; the equality of the two integrals would also hold without it, by Lean's convention
    that a non-integrable function has integral `0`. No sign condition on the support of `ν`
    is needed here, since `shellDent s r = 0` whenever `s ≤ r`. -/
theorem superposition_weighted (ν : Measure ℝ) [IsFiniteMeasure ν]
    (w : ℝ → ℝ) (hw : Continuous w) (hw0 : ∀ r, 0 ≤ w r)
    (hInt : Integrable (fun s => ∫ r in Ioi (0 : ℝ), 4 * Real.pi * r ^ 2 * w r * shellDent s r) ν) :
    IntegrableOn (fun r => 4 * Real.pi * r ^ 2 * w r * superposedDent ν r) (Ioi 0) ∧
    ∫ r in Ioi (0 : ℝ), 4 * Real.pi * r ^ 2 * w r * superposedDent ν r =
      ∫ s, (∫ r in Ioi (0 : ℝ), 4 * Real.pi * r ^ 2 * w r * shellDent s r) ∂ν := by
  set F : ℝ → ℝ → ℝ := fun r s => 4 * Real.pi * r ^ 2 * w r * shellDent s r with hF
  have hFm : Measurable (fun p : ℝ × ℝ => F p.1 p.2) := by
    have h1 := measurable_shellDent
    have h2 : Measurable (fun p : ℝ × ℝ => 4 * Real.pi * p.1 ^ 2 * w p.1) := by
      have := hw.measurable; fun_prop
    exact h2.mul h1
  have hFnn : ∀ r, 0 < r → ∀ s, 0 ≤ F r s := fun r hr s => by
    have := shellDent_nonneg hr s; have := hw0 r; simp only [hF]; positivity
  have hFi : ∀ r, 0 < r → Integrable (fun s => F r s) ν := by
    intro r hr
    refine Integrable.mono' (integrable_const (4 * Real.pi * r ^ 2 * w r * (1 / r))) ?_ ?_
    · exact (hFm.comp (measurable_const.prodMk measurable_id)).aestronglyMeasurable
    · refine Filter.Eventually.of_forall (fun s => ?_)
      rw [Real.norm_of_nonneg (hFnn r hr s)]
      have : 0 ≤ 4 * Real.pi * r ^ 2 * w r := by have := hw0 r; positivity
      exact mul_le_mul_of_nonneg_left (shellDent_le hr s) this
  have hG : ∀ r, 4 * Real.pi * r ^ 2 * w r * superposedDent ν r = ∫ s, F r s ∂ν := by
    intro r; simp only [hF, superposedDent]; rw [integral_const_mul]
  have hDm : StronglyMeasurable (fun r => superposedDent ν r) := by
    have h : StronglyMeasurable (Function.uncurry fun r s => shellDent s r) :=
      measurable_shellDent.stronglyMeasurable
    exact h.integral_prod_right
  have hGm : AEStronglyMeasurable (fun r => 4 * Real.pi * r ^ 2 * w r * superposedDent ν r)
      (volume.restrict (Ioi 0)) := by
    have hc : Continuous (fun r : ℝ => 4 * Real.pi * r ^ 2 * w r) := by fun_prop
    exact (hc.stronglyMeasurable.mul hDm).aestronglyMeasurable
  have hGae : 0 ≤ᵐ[volume.restrict (Ioi 0)]
      (fun r => 4 * Real.pi * r ^ 2 * w r * superposedDent ν r) := by
    refine (ae_restrict_iff' measurableSet_Ioi).mpr (Filter.Eventually.of_forall (fun r hr => ?_))
    change 0 ≤ 4 * Real.pi * r ^ 2 * w r * superposedDent ν r
    rw [hG r]
    exact integral_nonneg (hFnn r hr)
  set inner : ℝ → ℝ := fun s => ∫ r in Ioi (0 : ℝ), F r s with hinner
  have hL : ∫⁻ r in Ioi (0 : ℝ), ENNReal.ofReal (4 * Real.pi * r ^ 2 * w r * superposedDent ν r)
      = ∫⁻ s, ENNReal.ofReal (inner s) ∂ν := by
    calc ∫⁻ r in Ioi (0 : ℝ), ENNReal.ofReal (4 * Real.pi * r ^ 2 * w r * superposedDent ν r)
        = ∫⁻ r in Ioi (0 : ℝ), ∫⁻ s, ENNReal.ofReal (F r s) ∂ν := by
          refine setLIntegral_congr_fun measurableSet_Ioi (fun r hr => ?_)
          rw [hG r, ofReal_integral_eq_lintegral_ofReal (hFi r hr)
            (Filter.Eventually.of_forall (hFnn r hr))]
      _ = ∫⁻ s, (∫⁻ r in Ioi (0 : ℝ), ENNReal.ofReal (F r s)) ∂ν :=
          lintegral_lintegral_swap (μ := volume.restrict (Ioi 0)) (ν := ν)
            (f := fun r s => ENNReal.ofReal (F r s))
            (ENNReal.measurable_ofReal.comp hFm).aemeasurable
      _ = ∫⁻ s, ENNReal.ofReal (inner s) ∂ν := by
          refine lintegral_congr (fun s => ?_)
          rw [ofReal_integral_eq_lintegral_ofReal (integrableOn_shell_weighted w hw s)]
          exact (ae_restrict_iff' measurableSet_Ioi).mpr
            (Filter.Eventually.of_forall (fun r hr => hFnn r hr s))
  have hInner_nn : 0 ≤ᵐ[ν] inner :=
    Filter.Eventually.of_forall (fun s => setIntegral_nonneg measurableSet_Ioi
      (fun r hr => hFnn r hr s))
  have hR : ∫⁻ s, ENNReal.ofReal (inner s) ∂ν = ENNReal.ofReal (∫ s, inner s ∂ν) :=
    (ofReal_integral_eq_lintegral_ofReal hInt hInner_nn).symm
  constructor
  · change Integrable _ (volume.restrict (Ioi 0))
    rw [← lintegral_ofReal_ne_top_iff_integrable hGm hGae, hL, hR]
    exact ENNReal.ofReal_ne_top
  · rw [integral_eq_lintegral_of_nonneg_ae hGae hGm, hL, hR,
      ENNReal.toReal_ofReal (integral_nonneg_of_ae hInner_nn)]

/-- **Every spherical distribution of nonnegative charge obeys the `(2π/3)·⟨r²⟩` law.** For
    a finite (nonnegative) measure `ν` on shell radii whose support is `ν`-almost everywhere
    nonnegative and whose second moment `∫ s² dν` is finite, `∫₀^∞ 4πr²·δV_ν(r) dr = (2π/3)·∫ s² dν(s)`, and the integrand is
    integrable on `(0, ∞)`. With `ν` normalised (`ν(ℝ) = 1`, total charge `e`) the right side
    is `(2π/3)·⟨r²⟩`. The proof is `superposition_weighted` with `w = 1` and the shell identity
    `shellDent_moment` under the integral. Nonnegative support is necessary
    (`superposition_fails_for_negative_radius`); the second moment gives the integrability. -/
theorem radial_superposition_moment (ν : Measure ℝ) [IsFiniteMeasure ν]
    (hpos : ∀ᵐ s ∂ν, 0 ≤ s) (h2 : Integrable (fun s => s ^ 2) ν) :
    IntegrableOn (fun r => 4 * Real.pi * r ^ 2 * superposedDent ν r) (Ioi 0) ∧
    ∫ r in Ioi (0 : ℝ), 4 * Real.pi * r ^ 2 * superposedDent ν r =
      2 * Real.pi / 3 * ∫ s, s ^ 2 ∂ν := by
  have hinner : ∀ᵐ s ∂ν, (∫ r in Ioi (0 : ℝ), 4 * Real.pi * r ^ 2 * (fun _ => (1 : ℝ)) r *
      shellDent s r) = 2 * Real.pi / 3 * s ^ 2 :=
    hpos.mono (fun s hs => by simpa only [mul_one] using shellDent_moment s hs)
  have hInt : Integrable (fun s => ∫ r in Ioi (0 : ℝ), 4 * Real.pi * r ^ 2 *
      (fun _ => (1 : ℝ)) r * shellDent s r) ν :=
    (h2.const_mul (2 * Real.pi / 3)).congr (hinner.mono fun s hs => hs.symm)
  obtain ⟨hI, hE⟩ := superposition_weighted ν (fun _ => 1) continuous_const
    (fun _ => zero_le_one) hInt
  refine ⟨by simpa only [mul_one] using hI, ?_⟩
  have hE' := hE
  simp only [mul_one] at hE'
  rw [hE', ← integral_const_mul]
  refine integral_congr_ae (hinner.mono fun s hs => ?_)
  simpa only [mul_one] using hs

/-! ## Instance: the uniformly charged ball -/

/-- **The uniformly charged ball of radius `R` as a shell measure**: shell-radius density
    `3s²/R³` on `(0, R]` (total mass `1` for `R > 0`, `ballShells_total`). -/
noncomputable def ballShells (R : ℝ) : Measure ℝ :=
  (volume.restrict (Ioc 0 R)).withDensity (fun s => ENNReal.ofReal (3 * s ^ 2 / R ^ 3))

/-- The ball's shell measure is finite (its density is bounded on a bounded interval). -/
instance ballShells_isFiniteMeasure (R : ℝ) : IsFiniteMeasure (ballShells R) := by
  unfold ballShells
  refine isFiniteMeasure_withDensity_ofReal ?_
  exact ((by fun_prop : Continuous fun s : ℝ => 3 * s ^ 2 / R ^ 3).integrableOn_Icc.mono_set
    Ioc_subset_Icc_self).hasFiniteIntegral

/-- The ball's shells lie in `(0, R]`. -/
theorem ballShells_ae_mem (R : ℝ) : ∀ᵐ s ∂(ballShells R), s ∈ Ioc 0 R :=
  (withDensity_absolutelyContinuous _ _).ae_le
    ((ae_restrict_iff' measurableSet_Ioc).mpr (Filter.Eventually.of_forall fun _ hs => hs))

/-- The ball's shells have nonnegative radius. -/
theorem ballShells_ae_nonneg (R : ℝ) : ∀ᵐ s ∂(ballShells R), 0 ≤ s :=
  (ballShells_ae_mem R).mono fun _ hs => hs.1.le

/-- Integrals against the ball's shell measure, for `R > 0`. -/
theorem integral_ballShells (R : ℝ) (hR : 0 < R) (g : ℝ → ℝ) :
    ∫ s, g s ∂(ballShells R) = ∫ s in Ioc 0 R, 3 * s ^ 2 / R ^ 3 * g s := by
  unfold ballShells
  rw [integral_withDensity_eq_integral_toReal_smul (by fun_prop)
    (Filter.Eventually.of_forall (fun _ => ENNReal.ofReal_lt_top))]
  refine integral_congr_ae (Filter.Eventually.of_forall (fun s => ?_))
  simp only [smul_eq_mul]
  rw [ENNReal.toReal_ofReal (div_nonneg (by positivity) (pow_nonneg hR.le 3))]

/-- The ball carries total charge `1` (in units of `e`): `∫ 1 d(ballShells R) = 1`. -/
theorem ballShells_total (R : ℝ) (hR : 0 < R) : ∫ _s, (1 : ℝ) ∂(ballShells R) = 1 := by
  rw [integral_ballShells R hR, ← intervalIntegral.integral_of_le hR.le]
  simp only [mul_one]
  have h : ∀ s : ℝ, 3 * s ^ 2 / R ^ 3 = 3 / R ^ 3 * s ^ 2 := fun s => by ring
  simp_rw [h]
  rw [intervalIntegral.integral_const_mul, integral_pow]
  field_simp
  ring

/-- The ball has finite second moment (its shells are bounded by `R`). -/
theorem ballShells_integrable_sq (R : ℝ) :
    Integrable (fun s => s ^ 2) (ballShells R) := by
  refine Integrable.mono' (integrable_const (R ^ 2)) (by fun_prop) ?_
  refine (ballShells_ae_mem R).mono fun s hs => ?_
  rw [Real.norm_of_nonneg (sq_nonneg s)]
  exact pow_le_pow_left₀ hs.1.le hs.2 2

/-- The ball's second moment, in the parent's form `∫₀ᴿ r²·(3r²/R³) dr`. -/
theorem ballShells_second_moment (R : ℝ) (hR : 0 < R) :
    ∫ s, s ^ 2 ∂(ballShells R) = ∫ r in (0 : ℝ)..R, r ^ 2 * (3 * r ^ 2 / R ^ 3) := by
  rw [integral_ballShells R hR, intervalIntegral.integral_of_le hR.le]
  refine setIntegral_congr_fun measurableSet_Ioc (fun s _ => ?_)
  ring

/-- **The superposition reproduces the ball's dent.** For `0 < r ≤ R`, superposing the ball's
    shells gives `1/r − (3R² − r²)/(2R³)`, the dent the parent's `ball_potential_moment` writes
    down from the ball's interior potential. -/
theorem superposedDent_ballShells (R : ℝ) (hR : 0 < R) {r : ℝ} (hr : 0 < r) (hrR : r ≤ R) :
    superposedDent (ballShells R) r = 1 / r - (3 * R ^ 2 - r ^ 2) / (2 * R ^ 3) := by
  unfold superposedDent
  rw [integral_ballShells R hR,
    setIntegral_eq_of_subset_of_forall_sdiff_eq_zero measurableSet_Ioc
      (Ioc_subset_Ioc_left hr.le)]
  · rw [setIntegral_congr_fun measurableSet_Ioc (g := fun s => 3 * s ^ 2 / R ^ 3 * (1 / r - 1 / s))
      (fun s hs => by simp only; rw [shellDent_of_lt hs.1]),
      ← intervalIntegral.integral_of_le hrR]
    have h : ∀ s : ℝ, 3 * s ^ 2 / R ^ 3 * (1 / r - 1 / s) =
        3 / (R ^ 3 * r) * s ^ 2 - 3 / R ^ 3 * s := by
      intro s
      rcases eq_or_ne s 0 with rfl | hs
      · simp
      · field_simp
    simp_rw [h]
    rw [intervalIntegral.integral_sub, intervalIntegral.integral_const_mul,
      intervalIntegral.integral_const_mul, integral_pow, integral_id]
    · field_simp
      ring
    · exact (continuous_const.mul (continuous_pow 2)).intervalIntegrable _ _
    · exact (continuous_const.mul continuous_id).intervalIntegrable _ _
  · intro s hs
    have hsr : s ≤ r := by
      by_contra h
      exact hs.2 ⟨lt_of_not_ge h, hs.1.2⟩
    rw [shellDent_eq_zero_of_le hsr, mul_zero]

/-- Outside the ball (`r > R`) the superposed dent vanishes. -/
theorem superposedDent_ballShells_outside (R : ℝ) (hR : 0 < R) {r : ℝ} (hrR : R < r) :
    superposedDent (ballShells R) r = 0 := by
  unfold superposedDent
  rw [integral_ballShells R hR]
  rw [setIntegral_congr_fun measurableSet_Ioc (g := fun _ => (0 : ℝ))
    (fun s hs => by simp only [shellDent_eq_zero_of_le (hs.2.trans hrR.le), mul_zero])]
  simp

/-- **The ball recovered from shells.** The statement of the parent's
    `ball_moment_eq_two_pi_third_msr`, `∫₀ᴿ 4πr²·δV_ball dr = (2π/3)·∫₀ᴿ r²·(3r²/R³) dr`,
    for `R > 0` only (the parent's theorem holds for every real `R`; here `hR : 0 < R` is
    needed because for `R ≤ 0` the interval `Ioc 0 R` is empty, `ballShells R` is the zero
    measure, and the superposition route says nothing about the reversed-orientation
    integrals),
    proved from `radial_superposition_moment` and `superposedDent_ballShells`, without the
    parent's `ball_potential_moment` polynomial integral. -/
theorem ball_moment_eq_two_pi_third_msr_via_superposition (R : ℝ) (hR : 0 < R) :
    ∫ r in (0 : ℝ)..R, 4 * Real.pi * r ^ 2 * (1 / r - (3 * R ^ 2 - r ^ 2) / (2 * R ^ 3)) =
      2 * Real.pi / 3 * ∫ r in (0 : ℝ)..R, r ^ 2 * (3 * r ^ 2 / R ^ 3) := by
  obtain ⟨-, hE⟩ := radial_superposition_moment (ballShells R) (ballShells_ae_nonneg R)
    (ballShells_integrable_sq R)
  rw [ballShells_second_moment R hR] at hE
  rw [← hE, setIntegral_eq_of_subset_of_forall_sdiff_eq_zero measurableSet_Ioi
    Ioc_subset_Ioi_self, intervalIntegral.integral_of_le hR.le]
  · refine setIntegral_congr_fun measurableSet_Ioc (fun r hr => ?_)
    rw [superposedDent_ballShells R hR hr.1 hr.2]
  · intro r hr
    have hRr : R < r := by
      by_contra h
      exact hr.2 ⟨hr.1, le_of_not_gt h⟩
    rw [superposedDent_ballShells_outside R hR hRr, mul_zero]

/-! ## Instance: the exponential (dipole) proton -/

/-- **The exponential proton** with length `a`: charge density `e^{−r/a}/(8πa³)`, so shell
    density `s²e^{−s/a}/(2a³)` on `(0, ∞)`. It is the density whose form factor is the dipole
    `(1 + q²a²)⁻²` (a standard Fourier-transform fact, not proved here). -/
noncomputable def dipoleShells (a : ℝ) : Measure ℝ :=
  (volume.restrict (Ioi 0)).withDensity
    (fun s => ENNReal.ofReal (s ^ 2 * Real.exp (-s / a) / (2 * a ^ 3)))

/-- The exponential proton's shell measure is finite for `a > 0`. -/
theorem dipoleShells_isFiniteMeasure (a : ℝ) (ha : 0 < a) : IsFiniteMeasure (dipoleShells a) := by
  unfold dipoleShells
  refine isFiniteMeasure_withDensity_ofReal ?_
  exact ((integrableOn_pow_mul_exp_neg_div 2 ha).div_const (2 * a ^ 3)).hasFiniteIntegral

/-- The exponential proton's shells have nonnegative radius. -/
theorem dipoleShells_ae_nonneg (a : ℝ) : ∀ᵐ s ∂(dipoleShells a), 0 ≤ s :=
  (withDensity_absolutelyContinuous _ _).ae_le
    ((ae_restrict_iff' measurableSet_Ioi).mpr (Filter.Eventually.of_forall fun _ hs => le_of_lt hs))

/-- Integrals against the exponential proton's shell measure, for `a > 0`. -/
theorem integral_dipoleShells (a : ℝ) (ha : 0 < a) (g : ℝ → ℝ) :
    ∫ s, g s ∂(dipoleShells a) =
      ∫ s in Ioi 0, s ^ 2 * Real.exp (-s / a) / (2 * a ^ 3) * g s := by
  unfold dipoleShells
  rw [integral_withDensity_eq_integral_toReal_smul (by fun_prop)
    (Filter.Eventually.of_forall (fun _ => ENNReal.ofReal_lt_top))]
  refine integral_congr_ae (Filter.Eventually.of_forall (fun s => ?_))
  simp only [smul_eq_mul]
  rw [ENNReal.toReal_ofReal (by positivity)]

/-- The exponential proton carries total charge `1`: `∫ 1 dν = (2a³)/(2a³) = 1`. -/
theorem dipoleShells_total (a : ℝ) (ha : 0 < a) : ∫ _s, (1 : ℝ) ∂(dipoleShells a) = 1 := by
  rw [integral_dipoleShells a ha]
  have h : ∀ s : ℝ, s ^ 2 * Real.exp (-s / a) / (2 * a ^ 3) * 1 =
      1 / (2 * a ^ 3) * (s ^ 2 * Real.exp (-s / a)) := fun s => by ring
  simp_rw [h]
  rw [integral_const_mul, integral_pow_mul_exp_neg_div 2 ha]
  simp only [Nat.factorial]
  field_simp
  ring

/-- The exponential proton has finite second moment. -/
theorem dipoleShells_integrable_sq (a : ℝ) (ha : 0 < a) :
    Integrable (fun s => s ^ 2) (dipoleShells a) := by
  unfold dipoleShells
  rw [integrable_withDensity_iff_integrable_smul' (by fun_prop)
    (Filter.Eventually.of_forall (fun _ => ENNReal.ofReal_lt_top))]
  refine IntegrableOn.congr_fun (f := fun s => 1 / (2 * a ^ 3) * (s ^ 4 * Real.exp (-s / a)))
    ((integrableOn_pow_mul_exp_neg_div 4 ha).const_mul (1 / (2 * a ^ 3)))
    (fun s _ => ?_) measurableSet_Ioi
  simp only [smul_eq_mul]
  rw [ENNReal.toReal_ofReal (by positivity)]
  ring

/-- `⟨r²⟩ = 12a²` for the exponential proton (`∫₀^∞ s⁴e^{−s/a} ds = 24a⁵`). -/
theorem dipoleShells_second_moment (a : ℝ) (ha : 0 < a) :
    ∫ s, s ^ 2 ∂(dipoleShells a) = 12 * a ^ 2 := by
  rw [integral_dipoleShells a ha]
  have h : ∀ s : ℝ, s ^ 2 * Real.exp (-s / a) / (2 * a ^ 3) * s ^ 2 =
      1 / (2 * a ^ 3) * (s ^ 4 * Real.exp (-s / a)) := fun s => by ring
  simp_rw [h]
  rw [integral_const_mul, integral_pow_mul_exp_neg_div 4 ha]
  simp only [Nat.factorial]
  field_simp
  ring

/-- **Exponential (dipole) instance.** `∫₀^∞ 4πr²·δV dr = (2π/3)·12a² = 8πa²`. -/
theorem dipole_superposition_moment (a : ℝ) (ha : 0 < a) :
    ∫ r in Ioi (0 : ℝ), 4 * Real.pi * r ^ 2 * superposedDent (dipoleShells a) r =
      8 * Real.pi * a ^ 2 := by
  have := dipoleShells_isFiniteMeasure a ha
  rw [(radial_superposition_moment (dipoleShells a) (dipoleShells_ae_nonneg a)
    (dipoleShells_integrable_sq a ha)).2, dipoleShells_second_moment a ha]
  ring

/-! ## A single shell, and a shell at negative radius -/

/-- A single shell is the Dirac measure: the superposed dent of `δ_s` is `shellDent s`. -/
theorem superposedDent_dirac (s r : ℝ) : superposedDent (Measure.dirac s) r = shellDent s r := by
  unfold superposedDent
  exact integral_dirac (fun t => shellDent t r) s

/-- **Negative control: nonnegative support is needed.** For `ν = δ_{−1}` the moment law fails:
    a "shell" at radius `−1` dents nothing at `r > 0`, so the left side is `0`, while the
    right side is `2π/3`. -/
theorem superposition_fails_for_negative_radius :
    ∫ r in Ioi (0 : ℝ), 4 * Real.pi * r ^ 2 * superposedDent (Measure.dirac (-1)) r ≠
      2 * Real.pi / 3 * ∫ s, s ^ 2 ∂(Measure.dirac (-1 : ℝ)) := by
  simp_rw [superposedDent_dirac]
  rw [integral_dirac]
  have h0 : ∫ r in Ioi (0 : ℝ), 4 * Real.pi * r ^ 2 * shellDent (-1) r = 0 := by
    rw [setIntegral_congr_fun measurableSet_Ioi (g := fun _ => (0 : ℝ))
      (fun r hr => by
        simp only
        rw [shellDent_eq_zero_of_le (by linarith [show (0:ℝ) < r from hr]), mul_zero])]
    simp
  rw [h0]
  have := Real.pi_pos
  norm_num
  positivity

/-! ## The 2P state -/

/-- The unnormalised hydrogen-like 2P radial function with Bohr radius `a`: `r·e^{−r/(2a)}`.
    It vanishes at the origin (`psi2P_zero`). -/
noncomputable def psi2P (a r : ℝ) : ℝ := r * Real.exp (-r / (2 * a))

/-- `psi2P² = r²·e^{−r/a}`. -/
theorem psi2P_sq (a r : ℝ) : psi2P a r ^ 2 = r ^ 2 * Real.exp (-r / a) := by
  rcases eq_or_ne a 0 with rfl | ha
  · simp [psi2P]
  unfold psi2P
  rw [mul_pow, ← Real.exp_nat_mul]
  congr 2
  push_cast
  field_simp

/-- The 2P radial function vanishes at the origin. -/
theorem psi2P_zero (a : ℝ) : psi2P a 0 = 0 := by simp [psi2P]

/-- The origin is the only zero of `psi2P`: the 2P state has no radial node. -/
theorem psi2P_eq_zero_iff (a r : ℝ) : psi2P a r = 0 ↔ r = 0 := by
  unfold psi2P
  rw [mul_eq_zero, or_iff_left (Real.exp_ne_zero _)]

/-- `psi2P' = e^{−r/(2a)}·(1 − r/(2a))`. -/
theorem psi2P_hasDerivAt (a r : ℝ) :
    HasDerivAt (psi2P a) (Real.exp (-r / (2 * a)) * (1 - r / (2 * a))) r := by
  have h2 : HasDerivAt (fun x : ℝ => Real.exp (-x / (2 * a)))
      (Real.exp (-r / (2 * a)) * (-1 / (2 * a))) r :=
    ((hasDerivAt_id r).neg.div_const (2 * a)).exp
  have h : HasDerivAt (fun x : ℝ => x * Real.exp (-x / (2 * a)))
      (1 * Real.exp (-r / (2 * a)) + r * (Real.exp (-r / (2 * a)) * (-1 / (2 * a)))) r :=
    (hasDerivAt_id' r).mul h2
  unfold psi2P
  convert h using 1
  ring

/-- The derivative of `psi2P` as a function. -/
theorem psi2P_deriv_eq (a : ℝ) :
    deriv (psi2P a) = fun r => Real.exp (-r / (2 * a)) * (1 - r / (2 * a)) :=
  funext fun r => (psi2P_hasDerivAt a r).deriv

/-- `psi2P'' = e^{−r/(2a)}·(r/(4a²) − 1/a)`. -/
theorem psi2P_deriv2 (a r : ℝ) :
    deriv (deriv (psi2P a)) r = Real.exp (-r / (2 * a)) * (r / (4 * a ^ 2) - 1 / a) := by
  rw [psi2P_deriv_eq a]
  have h2 : HasDerivAt (fun x : ℝ => Real.exp (-x / (2 * a)))
      (Real.exp (-r / (2 * a)) * (-1 / (2 * a))) r :=
    ((hasDerivAt_id r).neg.div_const (2 * a)).exp
  have h3 : HasDerivAt (fun x : ℝ => 1 - x / (2 * a)) (-(1 / (2 * a))) r :=
    ((hasDerivAt_id r).div_const (2 * a)).const_sub 1
  have h4 : HasDerivAt (fun x : ℝ => Real.exp (-x / (2 * a)) * (1 - x / (2 * a)))
      (Real.exp (-r / (2 * a)) * (-1 / (2 * a)) * (1 - r / (2 * a)) +
        Real.exp (-r / (2 * a)) * (-(1 / (2 * a)))) r := h2.mul h3
  rw [h4.deriv]
  ring

/-- **`psi2P` solves the 2P radial Coulomb equation.** In natural units (`ħ = c = 1`), with
    reduced mass `m`, coupling `α` and Bohr radius `a = 1/(αm)`, it solves the `l = 1` radial
    equation `−(1/(2m))·(ψ'' + (2/r)·ψ' − (2/r²)·ψ) − (α/r)·ψ = E·ψ` at every `r ≠ 0` with
    `E = −α²m/8`, the `n = 2` Bohr level it shares with 2S. Its identification as the 2P state
    rests on this equation, `l = 1` and the absence of a radial node (`psi2P_eq_zero_iff`);
    completeness of the Coulomb spectrum is not proved. -/
theorem psi2P_radial_equation (α m r : ℝ) (hm : m ≠ 0) (hr : r ≠ 0) :
    -(1 / (2 * m)) * (deriv (deriv (psi2P (1 / (α * m)))) r +
        2 / r * deriv (psi2P (1 / (α * m))) r - 2 / r ^ 2 * psi2P (1 / (α * m)) r) -
      α / r * psi2P (1 / (α * m)) r =
      -(α ^ 2 * m / 8) * psi2P (1 / (α * m)) r := by
  rw [psi2P_deriv2 _ r, (psi2P_hasDerivAt _ r).deriv]
  rcases eq_or_ne α 0 with rfl | hα
  · simp only [zero_mul, div_zero, mul_zero, neg_zero, Real.exp_zero, sub_zero, one_mul,
      psi2P, zero_div, ne_eq, OfNat.ofNat_ne_zero, not_false_eq_true, zero_pow]
    field_simp
    ring
  unfold psi2P
  field_simp
  ring

/-- **Normalisation integral of the 2P radial function**: `∫₀^∞ 4πr²·psi2P² dr = 96π a⁵`
    (`4π·24a⁵`, Mathlib's Gamma integral). -/
theorem psi2P_norm (a : ℝ) (ha : 0 < a) :
    ∫ r in Ioi (0 : ℝ), 4 * Real.pi * r ^ 2 * psi2P a r ^ 2 = 96 * Real.pi * a ^ 5 := by
  have hf : ∀ r : ℝ, 4 * Real.pi * r ^ 2 * psi2P a r ^ 2 =
      4 * Real.pi * (r ^ 4 * Real.exp (-r / a)) := by
    intro r; rw [psi2P_sq]; ring
  simp_rw [hf]
  rw [integral_const_mul, integral_pow_mul_exp_neg_div 4 ha]
  simp only [Nat.factorial]
  push_cast
  ring

/-! ## The 2P shell overlap is of order s⁴ -/

/-- `∫₀ˢ 4πr²·(1/r − 1/s)·r² dr = (π/5)·s⁴` (`π s⁴ − (4π/5) s⁴`). Stated for every real `s`. -/
theorem shell2P_moment (s : ℝ) :
    ∫ r in (0 : ℝ)..s, 4 * Real.pi * r ^ 2 * (1 / r - 1 / s) * r ^ 2 = Real.pi / 5 * s ^ 4 := by
  rcases eq_or_ne s 0 with rfl | hs
  · simp
  have h : ∀ r : ℝ, 4 * Real.pi * r ^ 2 * (1 / r - 1 / s) * r ^ 2 =
      4 * Real.pi * r ^ 3 - 4 * Real.pi / s * r ^ 4 := by
    intro r
    rcases eq_or_ne r 0 with rfl | hr
    · simp
    · field_simp
  simp_rw [h]
  rw [intervalIntegral.integral_sub, intervalIntegral.integral_const_mul,
    intervalIntegral.integral_const_mul, integral_pow, integral_pow]
  · field_simp
    ring
  · exact (continuous_const.mul (continuous_pow 3)).intervalIntegrable _ _
  · exact (continuous_const.mul (continuous_pow 4)).intervalIntegrable _ _

/-- **The 2P shell overlap is of order `s⁴`.** For `a, s > 0`,
    `e^{−s/a}·(π/5)s⁴ ≤ ∫₀ˢ 4πr²·(1/r − 1/s)·psi2P² dr ≤ (π/5)s⁴`, because
    `psi2P² = r²·e^{−r/a}` and `e^{−s/a} ≤ e^{−r/a} ≤ 1` on `[0, s]`. -/
theorem shell2P_bracket (a s : ℝ) (ha : 0 < a) (hs : 0 < s) :
    Real.exp (-s / a) * (Real.pi / 5 * s ^ 4) ≤
        ∫ r in (0 : ℝ)..s, 4 * Real.pi * r ^ 2 * (1 / r - 1 / s) * psi2P a r ^ 2 ∧
      ∫ r in (0 : ℝ)..s, 4 * Real.pi * r ^ 2 * (1 / r - 1 / s) * psi2P a r ^ 2 ≤
        Real.pi / 5 * s ^ 4 := by
  have hw : ∀ r : ℝ, 4 * Real.pi * r ^ 2 * (1 / r - 1 / s) =
      4 * Real.pi * r - 4 * Real.pi / s * r ^ 2 := by
    intro r
    rcases eq_or_ne r 0 with rfl | hr
    · simp
    · field_simp
  have hwc : Continuous (fun r : ℝ => 4 * Real.pi * r - 4 * Real.pi / s * r ^ 2) := by fun_prop
  have hpc : Continuous (psi2P a) := by unfold psi2P; fun_prop
  have hwnn : ∀ r ∈ Set.Icc (0 : ℝ) s, 0 ≤ 4 * Real.pi * r - 4 * Real.pi / s * r ^ 2 := by
    intro r hr
    have hrs : r / s ≤ 1 := by rw [div_le_iff₀ hs]; linarith [hr.2]
    have : 4 * Real.pi * r - 4 * Real.pi / s * r ^ 2 = 4 * Real.pi * r * (1 - r / s) := by
      field_simp
    rw [this]
    have := hr.1
    have : 0 ≤ 1 - r / s := by linarith
    positivity
  have hM := shell2P_moment s
  simp_rw [hw] at hM ⊢
  have hsq : ∀ r, psi2P a r ^ 2 = r ^ 2 * Real.exp (-r / a) := psi2P_sq a
  constructor
  · rw [← hM, ← intervalIntegral.integral_const_mul]
    apply intervalIntegral.integral_mono_on hs.le
    · exact (continuous_const.mul (hwc.mul (continuous_pow 2))).intervalIntegrable _ _
    · exact (hwc.mul (hpc.pow 2)).intervalIntegrable _ _
    · intro r hr
      rw [hsq r]
      have h1 : Real.exp (-s / a) ≤ Real.exp (-r / a) := by
        apply Real.exp_le_exp.mpr
        rw [neg_div, neg_div, neg_le_neg_iff]
        exact div_le_div_of_nonneg_right hr.2 ha.le
      have h2 := hwnn r hr
      have h3 : 0 ≤ (4 * Real.pi * r - 4 * Real.pi / s * r ^ 2) * r ^ 2 := by positivity
      nlinarith
  · rw [← hM]
    apply intervalIntegral.integral_mono_on hs.le
    · exact (hwc.mul (hpc.pow 2)).intervalIntegrable _ _
    · exact (hwc.mul (continuous_pow 2)).intervalIntegrable _ _
    · intro r hr
      rw [hsq r]
      have h1 : Real.exp (-r / a) ≤ 1 := by
        rw [Real.exp_le_one_iff, neg_div, neg_nonpos]
        exact div_nonneg hr.1 ha.le
      have h2 := hwnn r hr
      have h3 : 0 ≤ (4 * Real.pi * r - 4 * Real.pi / s * r ^ 2) * r ^ 2 := by positivity
      nlinarith

/-- **The 2P overlap vanishes at the order of the 2S coefficient.** Divided by `s²`, the 2P
    shell overlap tends to `0` as `s → 0⁺` (it is at most `(π/5)s²`). It is not zero: it is
    positive for every `s > 0` (`shell2P_pos`). -/
theorem shell2P_div_sq_tendsto (a : ℝ) (ha : 0 < a) :
    Filter.Tendsto
      (fun s => (∫ r in (0 : ℝ)..s, 4 * Real.pi * r ^ 2 * (1 / r - 1 / s) * psi2P a r ^ 2) /
        s ^ 2) (nhdsWithin 0 (Ioi 0)) (nhds 0) := by
  have hlim : Filter.Tendsto (fun s : ℝ => Real.pi / 5 * s ^ 2) (nhdsWithin 0 (Ioi 0))
      (nhds 0) := by
    have : Filter.Tendsto (fun s : ℝ => Real.pi / 5 * s ^ 2) (nhds 0) (nhds 0) := by
      have hc : Continuous fun s : ℝ => Real.pi / 5 * s ^ 2 := by fun_prop
      have h := hc.tendsto 0
      simp only [ne_eq, OfNat.ofNat_ne_zero, not_false_eq_true, zero_pow, mul_zero] at h
      exact h
    exact this.mono_left nhdsWithin_le_nhds
  refine tendsto_of_tendsto_of_tendsto_of_le_of_le' tendsto_const_nhds hlim ?_ ?_
  · refine eventually_nhdsWithin_of_forall (fun s hs => ?_)
    have hs' : (0 : ℝ) < s := hs
    obtain ⟨hlo, -⟩ := shell2P_bracket a s ha hs'
    have : 0 ≤ Real.exp (-s / a) * (Real.pi / 5 * s ^ 4) := by positivity
    exact div_nonneg (this.trans hlo) (sq_nonneg s)
  · refine eventually_nhdsWithin_of_forall (fun s hs => ?_)
    have hs' : (0 : ℝ) < s := hs
    obtain ⟨-, hhi⟩ := shell2P_bracket a s ha hs'
    rw [div_le_iff₀ (by positivity)]
    calc _ ≤ Real.pi / 5 * s ^ 4 := hhi
      _ = Real.pi / 5 * s ^ 2 * s ^ 2 := by ring

/-- **Contrast: the 2S overlap does not vanish at that order.** For `0 < s ≤ 0.003·a`, the 2S
    shell overlap divided by `s²` is at least `0.99·(8π/3)`, where `8π/3 = (2π/3)·psi2S(0)²`
    (from the parent's `shell_first_order_bracket` and `psi2S_sq_ge_of_small`). -/
theorem shell2S_div_sq_ge (a s : ℝ) (ha : 0 < a) (hs : 0 < s) (hsa : s ≤ 3 / 1000 * a) :
    99 / 100 * (8 * Real.pi / 3) ≤
      (∫ r in (0 : ℝ)..s, 4 * Real.pi * r ^ 2 * (1 / r - 1 / s) * psi2S a r ^ 2) / s ^ 2 := by
  have hsa2 : s ≤ 2 * a := by linarith
  obtain ⟨hlo, -⟩ := shell_first_order_bracket a s ha hs hsa2
  have hsmall := psi2S_sq_ge_of_small a s ha hsa
  have h0 : psi2S a 0 ^ 2 = 4 := by unfold psi2S; simp; norm_num
  rw [le_div_iff₀ (by positivity)]
  rw [h0] at hsmall
  have hm := mul_le_mul_of_nonneg_right hsmall
    (by positivity : (0 : ℝ) ≤ 2 * Real.pi / 3 * s ^ 2)
  linarith

/-! ## Muonic hydrogen: a shell proton's 2P shift -/

/-- First-order shift (meV) of the muonic-hydrogen 2P level for a shell-shaped proton of radius
    `s`, with the normalised 2P density: `α·ħc·∫₀ˢ 4πr²·δV·psi2P²/(96π a_μ⁵)·10⁹`. The 2P
    counterpart of the parent's `shellFirstOrderShift`; a model quantity (non-relativistic,
    first-order perturbation theory taken as the definition). -/
noncomputable def shell2PFirstOrderShift (s : ℝ) : ℝ :=
  (fineStructure : ℝ) * hbarcMeVfm * (1 / (96 * Real.pi * muonicBohrRadiusFm ^ 5)) *
    (∫ r in (0 : ℝ)..s,
      4 * Real.pi * r ^ 2 * (1 / r - 1 / s) * psi2P muonicBohrRadiusFm r ^ 2) * 10 ^ 9

/-- **At the extracted radius the shell proton's 2P shift is below `10⁻⁶` meV.** For a shell of
    radius `r_p = muonicRadius` (the central extracted value only):
    `0 ≤ ΔE_2P ≤ ((r_p/a_μ)²/40)·c₀·r_p² < 10⁻⁶` meV, with `c₀ = finiteSizeLeadingCoeff`.
    The factor `(r_p/a_μ)²/40` is below `2.3·10⁻⁷`, and `10⁻⁶` meV is below a thousandth of the
    measurement's 0.0023 meV uncertainty. -/
theorem shell2PFirstOrderShift_bounds :
    0 ≤ shell2PFirstOrderShift muonicRadius ∧
      shell2PFirstOrderShift muonicRadius ≤
        (muonicRadius / muonicBohrRadiusFm) ^ 2 / 40 *
          (finiteSizeLeadingCoeff * muonicRadius ^ 2) ∧
      shell2PFirstOrderShift muonicRadius < 1 / 1000000 := by
  obtain ⟨hr1, hr2⟩ := muonicRadius_bounds
  obtain ⟨ha1, _⟩ := muonicBohrRadiusFm_bounds
  obtain ⟨_, hc2⟩ := finiteSizeLeadingCoeff_bounds
  have hlt := proton_over_bohr_radius_lt
  have ha : (0 : ℝ) < muonicBohrRadiusFm := by linarith
  have hs : (0 : ℝ) < muonicRadius := by linarith
  obtain ⟨hlo, hhi⟩ := shell2P_bracket muonicBohrRadiusFm muonicRadius ha hs
  have hK : 0 < (fineStructure : ℝ) * hbarcMeVfm *
      (1 / (96 * Real.pi * muonicBohrRadiusFm ^ 5)) * 10 ^ 9 := by
    have := fineStructure_pos
    have : (0 : ℝ) < (fineStructure : ℝ) := by exact_mod_cast this
    have : (0 : ℝ) < hbarcMeVfm := by linarith [hbarcMeVfm_bounds.1]
    positivity
  set K := (fineStructure : ℝ) * hbarcMeVfm * (1 / (96 * Real.pi * muonicBohrRadiusFm ^ 5)) *
    10 ^ 9 with hKdef
  set I := ∫ r in (0 : ℝ)..muonicRadius,
    4 * Real.pi * r ^ 2 * (1 / r - 1 / muonicRadius) * psi2P muonicBohrRadiusFm r ^ 2 with hIdef
  have hS : shell2PFirstOrderShift muonicRadius = K * I := by
    unfold shell2PFirstOrderShift; rw [hKdef, hIdef]; ring
  have hI0 : 0 ≤ I := le_trans (by positivity) hlo
  -- the bound expression equals K * (π/5) r⁴
  have hB : (muonicRadius / muonicBohrRadiusFm) ^ 2 / 40 *
      (finiteSizeLeadingCoeff * muonicRadius ^ 2) = K * (Real.pi / 5 * muonicRadius ^ 4) := by
    rw [finiteSizeLeadingCoeff_eq_structural, hKdef]
    have : Real.pi ≠ 0 := Real.pi_ne_zero
    field_simp
    ring
  have hupper : shell2PFirstOrderShift muonicRadius ≤
      (muonicRadius / muonicBohrRadiusFm) ^ 2 / 40 *
        (finiteSizeLeadingCoeff * muonicRadius ^ 2) := by
    rw [hS, hB]; exact mul_le_mul_of_nonneg_left hhi hK.le
  refine ⟨by rw [hS]; positivity, hupper, lt_of_le_of_lt hupper ?_⟩
  -- (r/a)² < 9·10⁻⁶, c₀ < 5.19746, r² < 0.7071
  have hq : 0 ≤ muonicRadius / muonicBohrRadiusFm := by positivity
  have hq2 : (muonicRadius / muonicBohrRadiusFm) ^ 2 < (3 / 1000) ^ 2 := by
    exact pow_lt_pow_left₀ hlt hq (by norm_num)
  have hr2' : muonicRadius ^ 2 < (84088 / 100000) ^ 2 := pow_lt_pow_left₀ hr2 hs.le (by norm_num)
  have hc0 : 0 < finiteSizeLeadingCoeff := by linarith [finiteSizeLeadingCoeff_bounds.1]
  have hX : finiteSizeLeadingCoeff * muonicRadius ^ 2 < 519746 / 100000 * (84088 / 100000) ^ 2 := by
    calc finiteSizeLeadingCoeff * muonicRadius ^ 2
        < 519746 / 100000 * muonicRadius ^ 2 := by
          exact mul_lt_mul_of_pos_right hc2 (by positivity)
      _ ≤ 519746 / 100000 * (84088 / 100000) ^ 2 := by
          exact mul_le_mul_of_nonneg_left hr2'.le (by norm_num)
  have hX0 : 0 ≤ finiteSizeLeadingCoeff * muonicRadius ^ 2 := by positivity
  calc (muonicRadius / muonicBohrRadiusFm) ^ 2 / 40 * (finiteSizeLeadingCoeff * muonicRadius ^ 2)
      ≤ (3 / 1000) ^ 2 / 40 * (finiteSizeLeadingCoeff * muonicRadius ^ 2) := by
        apply mul_le_mul_of_nonneg_right _ hX0
        exact div_le_div_of_nonneg_right hq2.le (by norm_num)
    _ ≤ (3 / 1000) ^ 2 / 40 * (519746 / 100000 * (84088 / 100000) ^ 2) := by
        exact mul_le_mul_of_nonneg_left hX.le (by norm_num)
    _ < 1 / 1000000 := by norm_num

/-! ## General distributions: 2S bracket and 2P bound by superposition -/

/-- A weighted single-shell overlap as an interval integral: for `s ≥ 0`,
    `∫₀^∞ 4πr²·w(r)·shellDent s r dr = ∫₀ˢ 4πr²·(1/r − 1/s)·w(r) dr` (any weight `w`). -/
theorem shell_weighted_eq_interval (w : ℝ → ℝ) (s : ℝ) (hs : 0 ≤ s) :
    ∫ r in Ioi (0 : ℝ), 4 * Real.pi * r ^ 2 * w r * shellDent s r =
      ∫ r in (0 : ℝ)..s, 4 * Real.pi * r ^ 2 * (1 / r - 1 / s) * w r := by
  rw [setIntegral_eq_of_subset_of_forall_sdiff_eq_zero measurableSet_Ioi Ioo_subset_Ioi_self]
  · rw [← integral_Ioc_eq_integral_Ioo, ← intervalIntegral.integral_of_le hs]
    refine intervalIntegral.integral_congr_ae (Filter.Eventually.of_forall (fun r hr => ?_))
    rw [uIoc_of_le hs] at hr
    rcases eq_or_lt_of_le hr.2 with h | h
    · subst h; rw [shellDent_eq_zero_of_le le_rfl]; simp
    · rw [shellDent_of_lt h]; ring
  · intro r hr
    have hr0 : 0 < r := hr.1
    have : s ≤ r := by
      by_contra h
      exact hr.2 ⟨hr0, lt_of_not_ge h⟩
    rw [shellDent_eq_zero_of_le this, mul_zero]

/-- The single-shell overlap with a continuous weight is measurable in the shell radius. -/
theorem stronglyMeasurable_shell_weighted (w : ℝ → ℝ) (hw : Continuous w) :
    StronglyMeasurable
      (fun s => ∫ r in Ioi (0 : ℝ), 4 * Real.pi * r ^ 2 * w r * shellDent s r) := by
  have h2 : Measurable (fun p : ℝ × ℝ => 4 * Real.pi * p.1 ^ 2 * w p.1) := by
    have := hw.measurable; fun_prop
  have hFm : StronglyMeasurable
      (Function.uncurry fun r s => 4 * Real.pi * r ^ 2 * w r * shellDent s r) :=
    (h2.mul measurable_shellDent).stronglyMeasurable
  exact hFm.integral_prod_left (μ := volume.restrict (Ioi 0))

/-- **2P bound for every spherical distribution of nonnegative charge with finite `⟨r⁴⟩`.**
    For a finite (nonnegative) measure `ν` with `ν`-a.e. nonnegative support and finite
    `∫ s⁴ dν`, the 2P overlap with the superposed dent is integrable and lies in `[0, (π/5)·∫ s⁴ dν]`. -/
theorem superposition_2P_bound (a : ℝ) (ha : 0 < a) (ν : Measure ℝ) [IsFiniteMeasure ν]
    (hpos : ∀ᵐ s ∂ν, 0 ≤ s) (h4 : Integrable (fun s => s ^ 4) ν) :
    IntegrableOn (fun r => 4 * Real.pi * r ^ 2 * psi2P a r ^ 2 * superposedDent ν r) (Ioi 0) ∧
    0 ≤ ∫ r in Ioi (0 : ℝ), 4 * Real.pi * r ^ 2 * psi2P a r ^ 2 * superposedDent ν r ∧
    ∫ r in Ioi (0 : ℝ), 4 * Real.pi * r ^ 2 * psi2P a r ^ 2 * superposedDent ν r ≤
      Real.pi / 5 * ∫ s, s ^ 4 ∂ν := by
  have hwc : Continuous (fun r => psi2P a r ^ 2) := by unfold psi2P; fun_prop
  have hb : ∀ s, 0 ≤ s →
      0 ≤ (∫ r in Ioi (0 : ℝ), 4 * Real.pi * r ^ 2 * psi2P a r ^ 2 * shellDent s r) ∧
      (∫ r in Ioi (0 : ℝ), 4 * Real.pi * r ^ 2 * psi2P a r ^ 2 * shellDent s r) ≤
        Real.pi / 5 * s ^ 4 := by
    intro s hs
    have h := shell_weighted_eq_interval (fun r => psi2P a r ^ 2) s hs
    beta_reduce at h
    rw [h]
    rcases eq_or_lt_of_le hs with h0 | h0
    · subst h0; simp
    · obtain ⟨hlo, hhi⟩ := shell2P_bracket a s ha h0
      exact ⟨le_trans (by positivity) hlo, hhi⟩
  have hInt : Integrable (fun s => ∫ r in Ioi (0 : ℝ),
      4 * Real.pi * r ^ 2 * (fun r => psi2P a r ^ 2) r * shellDent s r) ν := by
    refine Integrable.mono' (h4.const_mul (Real.pi / 5))
      (stronglyMeasurable_shell_weighted _ hwc).aestronglyMeasurable ?_
    refine hpos.mono fun s hs => ?_
    obtain ⟨h1, h2⟩ := hb s hs
    rw [Real.norm_of_nonneg h1]; exact h2
  obtain ⟨hI, hE⟩ := superposition_weighted ν (fun r => psi2P a r ^ 2) hwc
    (fun r => sq_nonneg _) hInt
  refine ⟨hI, ?_, ?_⟩
  · rw [hE]; exact integral_nonneg_of_ae (hpos.mono fun s hs => (hb s hs).1)
  · rw [hE, ← integral_const_mul]
    exact integral_mono_ae hInt (h4.const_mul _) (hpos.mono fun s hs => (hb s hs).2)

/-- **The parent's shell bracket, extended by superposition to every distribution inside `2a`.**
    For `a > 0`, `R ≤ 2a` and a finite `ν` supported in `[0, R]`:
    `psi2S(R)²·(2π/3)∫ s² dν ≤ ∫₀^∞ 4πr²·psi2S²·δV_ν dr ≤ psi2S(0)²·(2π/3)∫ s² dν`.
    Compact support is assumed; the exponential proton is not covered. -/
theorem superposition_2S_bracket (a R : ℝ) (ha : 0 < a) (hR : R ≤ 2 * a)
    (ν : Measure ℝ) [IsFiniteMeasure ν] (hsupp : ∀ᵐ s ∂ν, s ∈ Icc 0 R) :
    psi2S a R ^ 2 * (2 * Real.pi / 3 * ∫ s, s ^ 2 ∂ν) ≤
        ∫ r in Ioi (0 : ℝ), 4 * Real.pi * r ^ 2 * psi2S a r ^ 2 * superposedDent ν r ∧
      ∫ r in Ioi (0 : ℝ), 4 * Real.pi * r ^ 2 * psi2S a r ^ 2 * superposedDent ν r ≤
        psi2S a 0 ^ 2 * (2 * Real.pi / 3 * ∫ s, s ^ 2 ∂ν) := by
  have hwc : Continuous (fun r => psi2S a r ^ 2) := by unfold psi2S; fun_prop
  have hb : ∀ s ∈ Icc 0 R,
      psi2S a R ^ 2 * (2 * Real.pi / 3 * s ^ 2) ≤
        (∫ r in Ioi (0 : ℝ), 4 * Real.pi * r ^ 2 * psi2S a r ^ 2 * shellDent s r) ∧
      (∫ r in Ioi (0 : ℝ), 4 * Real.pi * r ^ 2 * psi2S a r ^ 2 * shellDent s r) ≤
        psi2S a 0 ^ 2 * (2 * Real.pi / 3 * s ^ 2) := by
    intro s hs
    have h := shell_weighted_eq_interval (fun r => psi2S a r ^ 2) s hs.1
    beta_reduce at h
    rw [h]
    rcases eq_or_lt_of_le hs.1 with h0 | h0
    · subst h0; simp
    · obtain ⟨hlo, hhi⟩ := shell_first_order_bracket a s ha h0 (hs.2.trans hR)
      have hanti := psi2S_sq_antitone a s R ha hs.2 hR
      exact ⟨le_trans (mul_le_mul_of_nonneg_right hanti (by positivity)) hlo, hhi⟩
  have h2 : Integrable (fun s => s ^ 2) ν := by
    refine Integrable.mono' (integrable_const (R ^ 2)) (by fun_prop) ?_
    refine hsupp.mono fun s hs => ?_
    rw [Real.norm_of_nonneg (sq_nonneg s)]
    exact pow_le_pow_left₀ hs.1 hs.2 2
  have hInt : Integrable (fun s => ∫ r in Ioi (0 : ℝ),
      4 * Real.pi * r ^ 2 * (fun r => psi2S a r ^ 2) r * shellDent s r) ν := by
    refine Integrable.mono' (h2.const_mul (psi2S a 0 ^ 2 * (2 * Real.pi / 3)))
      (stronglyMeasurable_shell_weighted _ hwc).aestronglyMeasurable ?_
    refine hsupp.mono fun s hs => ?_
    obtain ⟨h1, h3⟩ := hb s hs
    have h0 : 0 ≤ psi2S a R ^ 2 * (2 * Real.pi / 3 * s ^ 2) := by positivity
    rw [Real.norm_of_nonneg (h0.trans h1)]
    calc _ ≤ psi2S a 0 ^ 2 * (2 * Real.pi / 3 * s ^ 2) := h3
      _ = psi2S a 0 ^ 2 * (2 * Real.pi / 3) * s ^ 2 := by ring
  obtain ⟨-, hE⟩ := superposition_weighted ν (fun r => psi2S a r ^ 2) hwc
    (fun r => sq_nonneg _) hInt
  rw [hE]
  constructor
  · rw [← integral_const_mul, ← integral_const_mul]
    exact integral_mono_ae ((h2.const_mul _).const_mul _) hInt
      (hsupp.mono fun s hs => (hb s hs).1)
  · rw [← integral_const_mul, ← integral_const_mul]
    exact integral_mono_ae hInt ((h2.const_mul _).const_mul _)
      (hsupp.mono fun s hs => (hb s hs).2)

/-- For a finite `ν` supported in `[0, R]`, the 2P overlap lies in `[0, R²·(π/5)·∫ s² dν]`
    (from `superposition_2P_bound` and `s⁴ ≤ R²·s²` on the support). -/
theorem superposition_2P_bound_support (a R : ℝ) (ha : 0 < a) (ν : Measure ℝ) [IsFiniteMeasure ν]
    (hsupp : ∀ᵐ s ∂ν, s ∈ Icc 0 R) :
    0 ≤ ∫ r in Ioi (0 : ℝ), 4 * Real.pi * r ^ 2 * psi2P a r ^ 2 * superposedDent ν r ∧
    ∫ r in Ioi (0 : ℝ), 4 * Real.pi * r ^ 2 * psi2P a r ^ 2 * superposedDent ν r ≤
      R ^ 2 * (Real.pi / 5 * ∫ s, s ^ 2 ∂ν) := by
  have h2 : Integrable (fun s => s ^ 2) ν := by
    refine Integrable.mono' (integrable_const (R ^ 2)) (by fun_prop) ?_
    refine hsupp.mono fun s hs => ?_
    rw [Real.norm_of_nonneg (sq_nonneg s)]
    exact pow_le_pow_left₀ hs.1 hs.2 2
  have h4 : Integrable (fun s => s ^ 4) ν := by
    refine Integrable.mono' (integrable_const (R ^ 4)) (by fun_prop) ?_
    refine hsupp.mono fun s hs => ?_
    rw [Real.norm_of_nonneg (by positivity)]
    exact pow_le_pow_left₀ hs.1 hs.2 4
  obtain ⟨-, h0, hle⟩ := superposition_2P_bound a ha ν (hsupp.mono fun s hs => hs.1) h4
  refine ⟨h0, hle.trans ?_⟩
  rw [← integral_const_mul, ← integral_const_mul, ← integral_const_mul]
  refine integral_mono_ae (h4.const_mul _) ((h2.const_mul _).const_mul _)
    (hsupp.mono fun s hs => ?_)
  change Real.pi / 5 * s ^ 4 ≤ R ^ 2 * (Real.pi / 5 * s ^ 2)
  have hs2 : s ^ 2 ≤ R ^ 2 := pow_le_pow_left₀ hs.1 hs.2 2
  have hpi := Real.pi_pos
  have : s ^ 4 = s ^ 2 * s ^ 2 := by ring
  rw [this]
  have hm := mul_le_mul_of_nonneg_right hs2 (by positivity : (0 : ℝ) ≤ Real.pi / 5 * s ^ 2)
  linarith

/-! ## Controls: the 2P overlap is not zero, and the centrifugal term matters -/

/-- **Control: the 2P shell overlap is not zero.** For `a, s > 0` it is strictly positive; the
    higher-order statement is a bound of order `s⁴`, not a vanishing. -/
theorem shell2P_pos (a s : ℝ) (ha : 0 < a) (hs : 0 < s) :
    0 < ∫ r in (0 : ℝ)..s, 4 * Real.pi * r ^ 2 * (1 / r - 1 / s) * psi2P a r ^ 2 :=
  lt_of_lt_of_le (by positivity) (shell2P_bracket a s ha hs).1

/-- **Control: the centrifugal term is load-bearing.** At `α = m = r = 1`, `psi2P` does not
    solve the `l = 0` radial equation at `E = −α²m/8`: dropping `−(2/r²)·ψ` from
    `psi2P_radial_equation` gives a false statement. -/
theorem psi2P_not_l0_solution :
    -(1 / (2 * 1)) * (deriv (deriv (psi2P (1 / (1 * 1)))) 1 +
        2 / 1 * deriv (psi2P (1 / (1 * 1))) 1) - 1 / 1 * psi2P (1 / (1 * 1)) 1 ≠
      -((1 : ℝ) ^ 2 * 1 / 8) * psi2P (1 / (1 * 1)) 1 := by
  intro h
  have h1 := psi2P_radial_equation 1 1 1 one_ne_zero one_ne_zero
  have hp : 0 < psi2P (1 / (1 * 1)) 1 := by unfold psi2P; positivity
  linarith

/-! ## Muonic hydrogen: every compactly supported proton, and the uniform-ball proton -/

/-- For `s ≤ 0.004·a`, `psi2S(s)² ≥ 0.99·psi2S(0)²` (`(2 − x)²e^{−x} ≥ 1.996²·0.996 > 3.96`).
    The parent's `psi2S_sq_ge_of_small` takes `0.003`, which excludes the uniform-ball proton's
    edge (`≈ 0.0038·a_μ`). -/
theorem psi2S_sq_ge_of_le_four_thousandths (a s : ℝ) (ha : 0 < a) (hsa : s ≤ 4 / 1000 * a) :
    99 / 100 * psi2S a 0 ^ 2 ≤ psi2S a s ^ 2 := by
  rw [psi2S_sq a s, psi2S_sq a 0]
  have hx : s / a ≤ 4 / 1000 := by rw [div_le_iff₀ ha]; linarith
  have he : 1 - s / a ≤ Real.exp (-s / a) := by
    have := Real.add_one_le_exp (-s / a)
    rw [neg_div] at this ⊢
    linarith
  have h1 : (2 - 4 / 1000 : ℝ) ^ 2 ≤ (2 - s / a) ^ 2 := by nlinarith
  have h2 : (1 - 4 / 1000 : ℝ) ≤ Real.exp (-s / a) := by linarith
  simp only [zero_div, sub_zero, neg_zero, Real.exp_zero, mul_one]
  have h3 : (2 - 4 / 1000 : ℝ) ^ 2 * (1 - 4 / 1000) ≤ (2 - s / a) ^ 2 * Real.exp (-s / a) :=
    mul_le_mul h1 h2 (by norm_num) (sq_nonneg _)
  nlinarith

/-- First-order shift (meV) of the muonic-hydrogen 2S level for a proton with shell measure
    `ν`, with the exact normalised 2S density: `α·ħc·∫₀^∞ 4πr²·psi2S²·δV_ν/(32π a_μ³)·10⁹`.
    For `ν = δ_s` it is the parent's `shellFirstOrderShift s` (`firstOrderShift2S_dirac`). A
    model quantity: first-order perturbation theory is the definition. -/
noncomputable def firstOrderShift2S (ν : Measure ℝ) : ℝ :=
  (fineStructure : ℝ) * hbarcMeVfm * (1 / (32 * Real.pi * muonicBohrRadiusFm ^ 3)) *
    (∫ r in Ioi (0 : ℝ), 4 * Real.pi * r ^ 2 * psi2S muonicBohrRadiusFm r ^ 2 *
      superposedDent ν r) * 10 ^ 9

/-- First-order shift (meV) of the muonic-hydrogen 2P level for a proton with shell measure
    `ν`: `α·ħc·∫₀^∞ 4πr²·psi2P²·δV_ν/(96π a_μ⁵)·10⁹`. For `ν = δ_s` it is
    `shell2PFirstOrderShift s` (`firstOrderShift2P_dirac`). Non-relativistic model quantity. -/
noncomputable def firstOrderShift2P (ν : Measure ℝ) : ℝ :=
  (fineStructure : ℝ) * hbarcMeVfm * (1 / (96 * Real.pi * muonicBohrRadiusFm ^ 5)) *
    (∫ r in Ioi (0 : ℝ), 4 * Real.pi * r ^ 2 * psi2P muonicBohrRadiusFm r ^ 2 *
      superposedDent ν r) * 10 ^ 9

/-- `α·ħc > 0` for the encoded constants. -/
theorem alpha_hbarc_pos : 0 < (fineStructure : ℝ) * hbarcMeVfm := by
  have := fineStructure_pos
  have : (0 : ℝ) < (fineStructure : ℝ) := by exact_mod_cast this
  have : (0 : ℝ) < hbarcMeVfm := by linarith [hbarcMeVfm_bounds.1]
  positivity

/-- **Leading order is good to 1 % for every proton supported inside `0.004·a_μ` (≈ 1.14 fm).**
    For a finite `ν` supported in `[0, R]` with `R ≤ 0.004·a_μ`:
    `0.99·c₀·∫ s² dν ≤ ΔE_2S(ν) ≤ c₀·∫ s² dν`, `c₀ = finiteSizeLeadingCoeff`; with `ν`
    normalised, `∫ s² dν = ⟨r²⟩`. This extends the parent's shell-model
    `shellFirstOrderShift_bracket` to every compactly supported distribution inside that
    radius. -/
theorem firstOrderShift2S_bracket (ν : Measure ℝ) [IsFiniteMeasure ν] (R : ℝ)
    (hR : R ≤ 4 / 1000 * muonicBohrRadiusFm) (hsupp : ∀ᵐ s ∂ν, s ∈ Icc 0 R) :
    99 / 100 * (finiteSizeLeadingCoeff * ∫ s, s ^ 2 ∂ν) ≤ firstOrderShift2S ν ∧
      firstOrderShift2S ν ≤ finiteSizeLeadingCoeff * ∫ s, s ^ 2 ∂ν := by
  obtain ⟨ha1, _⟩ := muonicBohrRadiusFm_bounds
  have ha : (0 : ℝ) < muonicBohrRadiusFm := by linarith
  have hR2 : R ≤ 2 * muonicBohrRadiusFm := by linarith
  obtain ⟨hlo, hhi⟩ := superposition_2S_bracket muonicBohrRadiusFm R ha hR2 ν hsupp
  have hsmall := psi2S_sq_ge_of_le_four_thousandths muonicBohrRadiusFm R ha hR
  have h0 : psi2S muonicBohrRadiusFm 0 ^ 2 = 4 := by unfold psi2S; simp; norm_num
  have hM : 0 ≤ ∫ s, s ^ 2 ∂ν := integral_nonneg (fun s => sq_nonneg s)
  have hK : 0 < (fineStructure : ℝ) * hbarcMeVfm *
      (1 / (32 * Real.pi * muonicBohrRadiusFm ^ 3)) * 10 ^ 9 := by
    have := alpha_hbarc_pos; positivity
  set K := (fineStructure : ℝ) * hbarcMeVfm *
    (1 / (32 * Real.pi * muonicBohrRadiusFm ^ 3)) * 10 ^ 9 with hKdef
  set M := ∫ s, s ^ 2 ∂ν
  set X := ∫ r in Ioi (0 : ℝ), 4 * Real.pi * r ^ 2 * psi2S muonicBohrRadiusFm r ^ 2 *
    superposedDent ν r
  have hc0 : finiteSizeLeadingCoeff * M =
      K * (psi2S muonicBohrRadiusFm 0 ^ 2 * (2 * Real.pi / 3 * M)) := by
    rw [finiteSizeLeadingCoeff_eq_structural, h0, hKdef]
    have : Real.pi ≠ 0 := Real.pi_ne_zero
    field_simp
    ring
  have hS : firstOrderShift2S ν = K * X := by unfold firstOrderShift2S; rw [hKdef]; ring
  rw [hc0, hS]
  have hQ : (0 : ℝ) ≤ 2 * Real.pi / 3 * M := by positivity
  constructor
  · have h1 := mul_le_mul_of_nonneg_right hsmall hQ
    have h2 : 99 / 100 * (psi2S muonicBohrRadiusFm 0 ^ 2 * (2 * Real.pi / 3 * M)) ≤ X := by
      linarith
    have h3 := mul_le_mul_of_nonneg_left h2 hK.le
    linarith
  · exact mul_le_mul_of_nonneg_left hhi hK.le

/-- **The 2P shift is higher order for every compactly supported proton.** For a finite `ν`
    supported in `[0, R]`: `0 ≤ ΔE_2P(ν) ≤ ((R/a_μ)²/40)·c₀·∫ s² dν`. -/
theorem firstOrderShift2P_le (ν : Measure ℝ) [IsFiniteMeasure ν] (R : ℝ)
    (hsupp : ∀ᵐ s ∂ν, s ∈ Icc 0 R) :
    0 ≤ firstOrderShift2P ν ∧
      firstOrderShift2P ν ≤ (R / muonicBohrRadiusFm) ^ 2 / 40 *
        (finiteSizeLeadingCoeff * ∫ s, s ^ 2 ∂ν) := by
  obtain ⟨ha1, _⟩ := muonicBohrRadiusFm_bounds
  have ha : (0 : ℝ) < muonicBohrRadiusFm := by linarith
  obtain ⟨h0, hle⟩ := superposition_2P_bound_support muonicBohrRadiusFm R ha ν hsupp
  have hK : 0 < (fineStructure : ℝ) * hbarcMeVfm *
      (1 / (96 * Real.pi * muonicBohrRadiusFm ^ 5)) * 10 ^ 9 := by
    have := alpha_hbarc_pos; positivity
  set K := (fineStructure : ℝ) * hbarcMeVfm *
    (1 / (96 * Real.pi * muonicBohrRadiusFm ^ 5)) * 10 ^ 9 with hKdef
  set M := ∫ s, s ^ 2 ∂ν
  set X := ∫ r in Ioi (0 : ℝ), 4 * Real.pi * r ^ 2 * psi2P muonicBohrRadiusFm r ^ 2 *
    superposedDent ν r
  have hS : firstOrderShift2P ν = K * X := by unfold firstOrderShift2P; rw [hKdef]; ring
  have hB : (R / muonicBohrRadiusFm) ^ 2 / 40 * (finiteSizeLeadingCoeff * M) =
      K * (R ^ 2 * (Real.pi / 5 * M)) := by
    rw [finiteSizeLeadingCoeff_eq_structural, hKdef]
    have : Real.pi ≠ 0 := Real.pi_ne_zero
    field_simp
    ring
  rw [hS, hB]
  exact ⟨mul_nonneg hK.le h0, mul_le_mul_of_nonneg_left hle hK.le⟩

/-- Edge radius (fm) of a uniformly charged proton with the extracted rms radius:
    `R = √(5/3)·r_p`, so that `⟨r²⟩ = (3/5)·R² = r_p²`. Numerically `1.0856…` fm. -/
noncomputable def ballProtonRadius : ℝ := Real.sqrt (5 / 3 * (muonicRadiusSq : ℝ))

/-- `0 < R_ball < 1.1` fm. -/
theorem ballProtonRadius_bounds : 0 < ballProtonRadius ∧ ballProtonRadius < 11 / 10 := by
  have hsq : ((muonicRadiusSq : ℚ) : ℝ) = 36962 / 52275 := by
    rw [muonicRadiusSq_eq]; push_cast; ring
  unfold ballProtonRadius
  rw [hsq]
  constructor
  · apply Real.sqrt_pos.mpr; norm_num
  · rw [Real.sqrt_lt' (by norm_num)]; norm_num

/-- The uniform-ball proton has `⟨r²⟩ = r_p²` (with `r_p = muonicRadius`). -/
theorem ballProton_mean_square_radius :
    ∫ s, s ^ 2 ∂(ballShells ballProtonRadius) = muonicRadius ^ 2 := by
  obtain ⟨hR, _⟩ := ballProtonRadius_bounds
  have h0 : (0 : ℝ) ≤ (muonicRadiusSq : ℝ) := by exact_mod_cast muonicRadiusSq_pos.le
  rw [ballShells_second_moment _ hR, ball_mean_square_radius]
  unfold ballProtonRadius muonicRadius
  rw [Real.sq_sqrt (by positivity), Real.sq_sqrt h0]
  ring

/-- **A uniformly charged proton of the extracted radius**: its first-order 2S shift with the
    exact 2S density lies in `[0.99, 1]·c₀·r_p²`. -/
theorem ballProton_firstOrderShift2S_bracket :
    99 / 100 * (finiteSizeLeadingCoeff * muonicRadius ^ 2) ≤
        firstOrderShift2S (ballShells ballProtonRadius) ∧
      firstOrderShift2S (ballShells ballProtonRadius) ≤
        finiteSizeLeadingCoeff * muonicRadius ^ 2 := by
  obtain ⟨_, hR⟩ := ballProtonRadius_bounds
  obtain ⟨ha1, _⟩ := muonicBohrRadiusFm_bounds
  have hR' : ballProtonRadius ≤ 4 / 1000 * muonicBohrRadiusFm := by linarith
  rw [← ballProton_mean_square_radius]
  exact firstOrderShift2S_bracket _ _ hR'
    ((ballShells_ae_mem _).mono fun _ hs => ⟨hs.1.le, hs.2⟩)

/-- **The uniform-ball proton's 2P shift is below `2·10⁻⁶` meV**, from
    `firstOrderShift2P_le` with `R_ball < 1.1` fm and `a_μ > 284.74` fm. -/
theorem ballProton_firstOrderShift2P_lt :
    0 ≤ firstOrderShift2P (ballShells ballProtonRadius) ∧
      firstOrderShift2P (ballShells ballProtonRadius) < 2 / 1000000 := by
  obtain ⟨hR0, hR⟩ := ballProtonRadius_bounds
  obtain ⟨ha1, _⟩ := muonicBohrRadiusFm_bounds
  obtain ⟨_, hc2⟩ := finiteSizeLeadingCoeff_bounds
  have ha : (0 : ℝ) < muonicBohrRadiusFm := by linarith
  obtain ⟨h0, hle⟩ := firstOrderShift2P_le (ballShells ballProtonRadius) ballProtonRadius
    ((ballShells_ae_mem _).mono fun _ hs => ⟨hs.1.le, hs.2⟩)
  rw [ballProton_mean_square_radius] at hle
  refine ⟨h0, lt_of_le_of_lt hle ?_⟩
  have hr2 : muonicRadius ^ 2 = 36962 / 52275 := by
    have h0 : (0 : ℝ) ≤ (muonicRadiusSq : ℝ) := by exact_mod_cast muonicRadiusSq_pos.le
    unfold muonicRadius
    rw [Real.sq_sqrt h0, muonicRadiusSq_eq]; push_cast; ring
  rw [hr2]
  have hq : ballProtonRadius / muonicBohrRadiusFm < 1100 / 284740 := by
    rw [div_lt_iff₀ ha]; nlinarith
  have hq0 : 0 ≤ ballProtonRadius / muonicBohrRadiusFm := by positivity
  have hq2 : (ballProtonRadius / muonicBohrRadiusFm) ^ 2 < (1100 / 284740) ^ 2 :=
    pow_lt_pow_left₀ hq hq0 (by norm_num)
  have hc0 : 0 < finiteSizeLeadingCoeff := by linarith [finiteSizeLeadingCoeff_bounds.1]
  calc (ballProtonRadius / muonicBohrRadiusFm) ^ 2 / 40 *
        (finiteSizeLeadingCoeff * (36962 / 52275))
      ≤ (1100 / 284740) ^ 2 / 40 * (finiteSizeLeadingCoeff * (36962 / 52275)) := by
        apply mul_le_mul_of_nonneg_right _ (by positivity)
        exact div_le_div_of_nonneg_right hq2.le (by norm_num)
    _ ≤ (1100 / 284740) ^ 2 / 40 * (519746 / 100000 * (36962 / 52275)) := by
        apply mul_le_mul_of_nonneg_left _ (by norm_num)
        exact mul_le_mul_of_nonneg_right hc2.le (by norm_num)
    _ < 2 / 1000000 := by norm_num

/-- **The general 2S functional reduces to the parent's shell model on a single shell**:
    `firstOrderShift2S δ_s = shellFirstOrderShift s` for `s ≥ 0`. -/
theorem firstOrderShift2S_dirac (s : ℝ) (hs : 0 ≤ s) :
    firstOrderShift2S (Measure.dirac s) = shellFirstOrderShift s := by
  unfold firstOrderShift2S shellFirstOrderShift
  simp_rw [superposedDent_dirac]
  have h := shell_weighted_eq_interval (fun r => psi2S muonicBohrRadiusFm r ^ 2) s hs
  beta_reduce at h
  rw [h]

/-- On a single shell the general 2P functional is `shell2PFirstOrderShift`. -/
theorem firstOrderShift2P_dirac (s : ℝ) (hs : 0 ≤ s) :
    firstOrderShift2P (Measure.dirac s) = shell2PFirstOrderShift s := by
  unfold firstOrderShift2P shell2PFirstOrderShift
  simp_rw [superposedDent_dirac]
  have h := shell_weighted_eq_interval (fun r => psi2P muonicBohrRadiusFm r ^ 2) s hs
  beta_reduce at h
  rw [h]

end PhysProof.MuonicHydrogen

/-! ## Checks -/

section Checks

open PhysProof PhysProof.MuonicHydrogen MeasureTheory Set

#check @superposition_weighted
#check @radial_superposition_moment
#check @superposition_fails_for_negative_radius
#check @superposedDent_ballShells
#check @ball_moment_eq_two_pi_third_msr_via_superposition
#check @dipoleShells_second_moment
#check @dipole_superposition_moment
#check @psi2P_radial_equation
#check @psi2P_norm
#check @psi2P_not_l0_solution
#check @shell2P_bracket
#check @shell2P_div_sq_tendsto
#check @shell2P_pos
#check @shell2S_div_sq_ge
#check @shell2PFirstOrderShift_bounds
#check @superposition_2P_bound
#check @superposition_2S_bracket
#check @superposition_2P_bound_support
#check @firstOrderShift2S_bracket
#check @firstOrderShift2P_le
#check @firstOrderShift2S_dirac
#check @firstOrderShift2P_dirac
#check @ballProton_firstOrderShift2S_bracket
#check @ballProton_firstOrderShift2P_lt

-- A single shell of radius 1, as the Dirac measure, gives back the shell identity.
example : ∫ r in Ioi (0 : ℝ), 4 * Real.pi * r ^ 2 * superposedDent (Measure.dirac 1) r =
    2 * Real.pi / 3 := by
  simp_rw [superposedDent_dirac]
  simpa using shellDent_moment 1 zero_le_one

-- The unit ball: (2π/3)·(3/5) = 2π/5, computed through the superposition theorem.
example : ∫ r in Ioi (0 : ℝ), 4 * Real.pi * r ^ 2 * superposedDent (ballShells 1) r =
    2 * Real.pi / 5 := by
  rw [(radial_superposition_moment (ballShells 1) (ballShells_ae_nonneg 1)
    (ballShells_integrable_sq 1)).2, ballShells_second_moment 1 one_pos,
    ball_mean_square_radius]
  ring

-- A ball of radius 2 carries total charge 1.
example : ∫ _s, (1 : ℝ) ∂(ballShells 2) = 1 := ballShells_total 2 two_pos

-- The exponential proton with a = 1: (2π/3)·12 = 8π.
example : ∫ r in Ioi (0 : ℝ), 4 * Real.pi * r ^ 2 * superposedDent (dipoleShells 1) r =
    8 * Real.pi := by
  simpa using dipole_superposition_moment 1 one_pos

-- The 2P radial equation at α = 1/137, m = 1, r = 2.
example : -(1 / (2 * 1)) * (deriv (deriv (psi2P (1 / ((1 / 137) * 1)))) 2 +
      2 / 2 * deriv (psi2P (1 / ((1 / 137) * 1))) 2 -
      2 / 2 ^ 2 * psi2P (1 / ((1 / 137) * 1)) 2) -
    (1 / 137) / 2 * psi2P (1 / ((1 / 137) * 1)) 2 =
    -((1 / 137) ^ 2 * 1 / 8) * psi2P (1 / ((1 / 137) * 1)) 2 :=
  psi2P_radial_equation (1 / 137) 1 2 one_ne_zero two_ne_zero

-- The 2P shell bracket at a = s = 1.
example : Real.exp (-1 / 1) * (Real.pi / 5 * 1 ^ 4) ≤
      ∫ r in (0 : ℝ)..1, 4 * Real.pi * r ^ 2 * (1 / r - 1 / 1) * psi2P 1 r ^ 2 ∧
    ∫ r in (0 : ℝ)..1, 4 * Real.pi * r ^ 2 * (1 / r - 1 / 1) * psi2P 1 r ^ 2 ≤
      Real.pi / 5 * 1 ^ 4 :=
  shell2P_bracket 1 1 one_pos one_pos

end Checks

assert_pure_kernel PhysProof.MuonicHydrogen.measurable_shellDent
assert_pure_kernel PhysProof.MuonicHydrogen.shellDent_nonneg
assert_pure_kernel PhysProof.MuonicHydrogen.shellDent_le
assert_pure_kernel PhysProof.MuonicHydrogen.shellDent_eq_zero_of_le
assert_pure_kernel PhysProof.MuonicHydrogen.shellDent_of_lt
assert_pure_kernel PhysProof.MuonicHydrogen.integrableOn_shell_weighted
assert_pure_kernel PhysProof.MuonicHydrogen.shellDent_moment
assert_pure_kernel PhysProof.MuonicHydrogen.superposition_weighted
assert_pure_kernel PhysProof.MuonicHydrogen.radial_superposition_moment
assert_pure_kernel PhysProof.MuonicHydrogen.ballShells_isFiniteMeasure
assert_pure_kernel PhysProof.MuonicHydrogen.ballShells_ae_mem
assert_pure_kernel PhysProof.MuonicHydrogen.ballShells_ae_nonneg
assert_pure_kernel PhysProof.MuonicHydrogen.integral_ballShells
assert_pure_kernel PhysProof.MuonicHydrogen.ballShells_total
assert_pure_kernel PhysProof.MuonicHydrogen.ballShells_integrable_sq
assert_pure_kernel PhysProof.MuonicHydrogen.ballShells_second_moment
assert_pure_kernel PhysProof.MuonicHydrogen.superposedDent_ballShells
assert_pure_kernel PhysProof.MuonicHydrogen.superposedDent_ballShells_outside
assert_pure_kernel PhysProof.MuonicHydrogen.ball_moment_eq_two_pi_third_msr_via_superposition
assert_pure_kernel PhysProof.MuonicHydrogen.dipoleShells_isFiniteMeasure
assert_pure_kernel PhysProof.MuonicHydrogen.dipoleShells_ae_nonneg
assert_pure_kernel PhysProof.MuonicHydrogen.integral_dipoleShells
assert_pure_kernel PhysProof.MuonicHydrogen.dipoleShells_total
assert_pure_kernel PhysProof.MuonicHydrogen.dipoleShells_integrable_sq
assert_pure_kernel PhysProof.MuonicHydrogen.dipoleShells_second_moment
assert_pure_kernel PhysProof.MuonicHydrogen.dipole_superposition_moment
assert_pure_kernel PhysProof.MuonicHydrogen.superposedDent_dirac
assert_pure_kernel PhysProof.MuonicHydrogen.superposition_fails_for_negative_radius
assert_pure_kernel PhysProof.MuonicHydrogen.psi2P_sq
assert_pure_kernel PhysProof.MuonicHydrogen.psi2P_zero
assert_pure_kernel PhysProof.MuonicHydrogen.psi2P_eq_zero_iff
assert_pure_kernel PhysProof.MuonicHydrogen.psi2P_hasDerivAt
assert_pure_kernel PhysProof.MuonicHydrogen.psi2P_deriv_eq
assert_pure_kernel PhysProof.MuonicHydrogen.psi2P_deriv2
assert_pure_kernel PhysProof.MuonicHydrogen.psi2P_radial_equation
assert_pure_kernel PhysProof.MuonicHydrogen.psi2P_norm
assert_pure_kernel PhysProof.MuonicHydrogen.shell2P_moment
assert_pure_kernel PhysProof.MuonicHydrogen.shell2P_bracket
assert_pure_kernel PhysProof.MuonicHydrogen.shell2P_div_sq_tendsto
assert_pure_kernel PhysProof.MuonicHydrogen.shell2S_div_sq_ge
assert_pure_kernel PhysProof.MuonicHydrogen.shell2PFirstOrderShift_bounds
assert_pure_kernel PhysProof.MuonicHydrogen.shell_weighted_eq_interval
assert_pure_kernel PhysProof.MuonicHydrogen.stronglyMeasurable_shell_weighted
assert_pure_kernel PhysProof.MuonicHydrogen.superposition_2P_bound
assert_pure_kernel PhysProof.MuonicHydrogen.superposition_2S_bracket
assert_pure_kernel PhysProof.MuonicHydrogen.superposition_2P_bound_support
assert_pure_kernel PhysProof.MuonicHydrogen.shell2P_pos
assert_pure_kernel PhysProof.MuonicHydrogen.psi2P_not_l0_solution
assert_pure_kernel PhysProof.MuonicHydrogen.psi2S_sq_ge_of_le_four_thousandths
assert_pure_kernel PhysProof.MuonicHydrogen.alpha_hbarc_pos
assert_pure_kernel PhysProof.MuonicHydrogen.firstOrderShift2S_bracket
assert_pure_kernel PhysProof.MuonicHydrogen.firstOrderShift2P_le
assert_pure_kernel PhysProof.MuonicHydrogen.ballProtonRadius_bounds
assert_pure_kernel PhysProof.MuonicHydrogen.ballProton_mean_square_radius
assert_pure_kernel PhysProof.MuonicHydrogen.ballProton_firstOrderShift2S_bracket
assert_pure_kernel PhysProof.MuonicHydrogen.ballProton_firstOrderShift2P_lt
assert_pure_kernel PhysProof.MuonicHydrogen.firstOrderShift2S_dirac
assert_pure_kernel PhysProof.MuonicHydrogen.firstOrderShift2P_dirac

#print axioms PhysProof.MuonicHydrogen.radial_superposition_moment
#print axioms PhysProof.MuonicHydrogen.superposition_weighted
#print axioms PhysProof.MuonicHydrogen.ball_moment_eq_two_pi_third_msr_via_superposition
#print axioms PhysProof.MuonicHydrogen.dipole_superposition_moment
#print axioms PhysProof.MuonicHydrogen.psi2P_radial_equation
#print axioms PhysProof.MuonicHydrogen.shell2P_bracket
#print axioms PhysProof.MuonicHydrogen.shell2P_div_sq_tendsto
#print axioms PhysProof.MuonicHydrogen.shell2PFirstOrderShift_bounds
#print axioms PhysProof.MuonicHydrogen.firstOrderShift2S_bracket
#print axioms PhysProof.MuonicHydrogen.firstOrderShift2P_le
#print axioms PhysProof.MuonicHydrogen.ballProton_firstOrderShift2S_bracket
#print axioms PhysProof.MuonicHydrogen.ballProton_firstOrderShift2P_lt
#print axioms PhysProof.MuonicHydrogen.superposition_fails_for_negative_radius
#print axioms PhysProof.MuonicHydrogen.psi2P_not_l0_solution
