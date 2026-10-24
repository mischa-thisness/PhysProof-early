/- @dashboard
id: josephson_two_mode
label: Effective Josephson two-mode dynamics
domain: condensed_matter
phase: 10
difficulty: medium
blocks: josephson_dynamics_bridge
blockedBy:
desc: Derives population transfer and local relative-phase dynamics from coupled complex amplitudes.
relevance: Exposes the population-imbalance correction omitted by a prescribed affine phase.
ref: Josephson (1962), Possible new effects in superconductive tunnelling
url: https://doi.org/10.1016/0031-9163(62)91369-0
integrity: 100
findings: 0
contagion: 0
-/

/- PLAIN
Two coupled quantum amplitudes exchange population. Their relative phase drives
that exchange, while unequal populations also change how the phase evolves.
The equations below derive both effects and exhibit a solution where the phase
moves despite zero energy bias. Applying this finite model to a superconducting
junction requires a separate effective-model and calibration argument.
confidence: 92
breaks: This is a closed two-mode model, without reservoirs, dissipation,
microscopic BCS pairing, or a measured Shapiro-step calibration.
-/

import Mathlib.Analysis.SpecialFunctions.Complex.LogDeriv
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Deriv
import Mathlib.Analysis.Complex.RealDeriv
import Mathlib.Analysis.Calculus.MeanValue
import Mathlib.Tactic
import PhysProof.Util.AssertPureKernel

/-!
# Coupled amplitudes, population current and phase dynamics

The model is `i ℏ a' = E_L a - K b`, `i ℏ b' = E_R b - K a`, with
real energies/coupling and positive physical ℏ. `CoupledAt` states those
linear ODEs in solved derivative form; `schrodinger_form` checks the unsolved Schrödinger form.
Population is the actual squared complex norm, not an independent current law.
Current is oriented L → R and expressed in population per unit time; multiplying
by a carrier charge is a separate physical identification.

`relative_phase_hasDerivAt` differentiates the actual principal arguments on
local slit-plane charts. It gives the energy-bias term plus
`(K/ℏ) Re(conj(a)*b) (1/|b|² - 1/|a|²)`. Neither the phase velocity nor its
correction is assumed. A branch cut is a coordinate issue; no global smoothness
of the principal argument is asserted. The polar formula uses nonzero radii.

Josephson's 1962 paper, Physics Letters 1, 251–253,
DOI 10.1016/0031-9163(62)91369-0, uses a tunnelling Hamiltonian and a perturbative
current operator (equations 2–3). Its pair-transfer interpretation motivates
this effective model, but does not establish that this closed two-mode ODE is
a full microscopic junction model. In particular, voltage-clamped reservoirs
and their electrochemical phase relation are separate from population exchange
in a finite closed system. The existing `JosephsonRelation` and experimental
records are preserved unchanged. No experimental number is introduced here.

For a directly comparable effective two-mode equation, see A. Smerzi et al.,
*Quantum Coherent Atomic Tunneling between Two Trapped Bose-Einstein Condensates*,
Phys. Rev. Lett. 79, 4950 (1997), DOI 10.1103/PhysRevLett.79.4950,
https://arxiv.org/abs/cond-mat/9706221, equations 2–3: our constant-energy
linear model is the zero-self-interaction specialization. The paper distinguishes
this mathematical limit from realistic interacting condensates. Its equation 12
is an approximate large-bias phase law, not an exact identity for every solution.
Our L → R population-current convention is fixed by `population_transfer`.
-/

set_option autoImplicit false

namespace PhysProof.CondensedMatter.JosephsonTwoMode

open Complex

noncomputable def velocity (ω κ : ℝ) (a b : ℂ) : ℂ :=
  -(ω : ℂ) * I * a + (κ : ℂ) * I * b

/-- The linear Schrödinger ODE, with all final observable laws left to derive. -/
def CoupledAt (h EL ER K : ℝ) (a b : ℝ → ℂ) (t : ℝ) : Prop :=
  HasDerivAt a (velocity (EL / h) (K / h) (a t) (b t)) t ∧
  HasDerivAt b (velocity (ER / h) (K / h) (b t) (a t)) t

noncomputable def population (a : ℂ) : ℝ := normSq a
noncomputable def coherence (a b : ℂ) : ℂ := star a * b
noncomputable def transferCurrent (h K : ℝ) (a b : ℂ) : ℝ :=
  2 * (K / h) * (coherence a b).im

#check CoupledAt
#check population
#check transferCurrent

theorem schrodinger_form (h E K : ℝ) (hh : h ≠ 0) (a b : ℂ) :
    I * (h : ℂ) * velocity (E / h) (K / h) a b = (E : ℂ) * a - (K : ℂ) * b := by
  have hc : (h : ℂ) ≠ 0 := by exact_mod_cast hh
  simp only [velocity, ofReal_div]
  field_simp
  simp [I_sq]
  ring

private theorem hasDerivAt_re {a : ℝ → ℂ} {da : ℂ} {t : ℝ}
    (ha : HasDerivAt a da t) : HasDerivAt (fun s => (a s).re) da.re t :=
  reCLM.hasFDerivAt.comp_hasDerivAt t ha

private theorem hasDerivAt_im {a : ℝ → ℂ} {da : ℂ} {t : ℝ}
    (ha : HasDerivAt a da t) : HasDerivAt (fun s => (a s).im) da.im t :=
  imCLM.hasFDerivAt.comp_hasDerivAt t ha

/-- Squared-norm derivative from the two real coordinates. -/
theorem population_hasDerivAt {a : ℝ → ℂ} {da : ℂ} {t : ℝ}
    (ha : HasDerivAt a da t) :
    HasDerivAt (fun s => population (a s)) (2 * (star (a t) * da).re) t := by
  have hr := (hasDerivAt_re ha).mul (hasDerivAt_re ha)
  have hi := (hasDerivAt_im ha).mul (hasDerivAt_im ha)
  convert hr.add hi using 1 <;> try rfl
  simp [mul_re]
  ring

private theorem velocity_population (ω κ : ℝ) (a b : ℂ) :
    2 * (star a * velocity ω κ a b).re = -2 * κ * (coherence a b).im := by
  simp [velocity, coherence, mul_re, mul_im]
  ring

/-- L → R current is the loss of left population and gain of right population. -/
theorem population_transfer {h EL ER K t : ℝ} {a b : ℝ → ℂ}
    (hab : CoupledAt h EL ER K a b t) :
    HasDerivAt (fun s => population (a s)) (-transferCurrent h K (a t) (b t)) t ∧
    HasDerivAt (fun s => population (b s)) (transferCurrent h K (a t) (b t)) t := by
  constructor
  · convert population_hasDerivAt hab.1 using 1
    rw [velocity_population]
    simp [transferCurrent]
  · convert population_hasDerivAt hab.2 using 1
    rw [velocity_population]
    simp [transferCurrent, coherence, mul_im]; ring

/-- Equal real coupling makes the two population derivatives cancel. -/
theorem total_population_hasDerivAt {h EL ER K t : ℝ} {a b : ℝ → ℂ}
    (hab : CoupledAt h EL ER K a b t) :
    HasDerivAt (fun s => population (a s) + population (b s)) 0 t := by
  convert (population_transfer hab).1.add (population_transfer hab).2 using 1 <;>
    first | rfl | simp

theorem total_population_conserved {h EL ER K : ℝ} {a b : ℝ → ℂ}
    (hab : ∀ t, CoupledAt h EL ER K a b t) (s t : ℝ) :
    population (a s) + population (b s) = population (a t) + population (b t) :=
  is_const_of_deriv_eq_zero
    (fun u => (total_population_hasDerivAt (hab u)).differentiableAt)
    (fun u => (total_population_hasDerivAt (hab u)).deriv) s t

private theorem velocity_phase (ω κ : ℝ) (a b : ℂ) (ha : a ≠ 0) :
    (velocity ω κ a b / a).im = -ω + κ * (coherence a b).re / population a := by
  have hn : normSq a ≠ 0 := ne_of_gt (normSq_pos.mpr ha)
  simp [velocity, coherence, population, div_im, mul_re, mul_im]
  field_simp
  simp only [normSq_apply]
  ring

/-- Actual local argument derivative; the slit-plane hypothesis supplies a smooth chart. -/
theorem arg_hasDerivAt {a : ℝ → ℂ} {da : ℂ} {t : ℝ}
    (ha : HasDerivAt a da t) (hc : a t ∈ slitPlane) :
    HasDerivAt (fun s => (a s).arg) (da / a t).im t := by
  simpa only [log_im] using hasDerivAt_im (ha.clog_real hc)

/-- Energy bias plus the finite-population correction, with no assumed phase law. -/
theorem relative_phase_hasDerivAt {h EL ER K t : ℝ} {a b : ℝ → ℂ}
    (hab : CoupledAt h EL ER K a b t)
    (ha : a t ∈ slitPlane) (hb : b t ∈ slitPlane) :
    HasDerivAt (fun s => (b s).arg - (a s).arg)
      ((EL - ER) / h + (K / h) * (coherence (a t) (b t)).re *
        (1 / population (b t) - 1 / population (a t))) t := by
  convert (arg_hasDerivAt hab.2 hb).sub (arg_hasDerivAt hab.1 ha) using 1
  rw [velocity_phase _ _ _ _ (slitPlane_ne_zero hb),
    velocity_phase _ _ _ _ (slitPlane_ne_zero ha)]
  simp [coherence, mul_re]
  ring

/-- Balanced populations are sufficient for the energy-bias phase law locally. -/
theorem balanced_relative_phase {h EL ER K t : ℝ} {a b : ℝ → ℂ}
    (hab : CoupledAt h EL ER K a b t) (ha : a t ∈ slitPlane) (hb : b t ∈ slitPlane)
    (heq : population (a t) = population (b t)) :
    HasDerivAt (fun s => (b s).arg - (a s).arg) ((EL - ER) / h) t := by
  simpa only [heq, sub_self, mul_zero, add_zero] using relative_phase_hasDerivAt hab ha hb

/-- Polar coordinates, with radii interpreted as nonnegative amplitudes in applications. -/
noncomputable def polar (r θ : ℝ) : ℂ := (r * Real.cos θ : ℝ) + (r * Real.sin θ : ℝ) * I

@[simp] theorem polar_re (r θ : ℝ) : (polar r θ).re = r * Real.cos θ := by
  simp only [polar, add_re, ofReal_re, ofReal_im, mul_re, I_re, I_im]
  ring

@[simp] theorem polar_im (r θ : ℝ) : (polar r θ).im = r * Real.sin θ := by
  simp only [polar, add_im, ofReal_re, ofReal_im, mul_im, I_re, I_im]
  ring

@[simp] theorem population_polar (r θ : ℝ) : population (polar r θ) = r ^ 2 := by
  simp only [population, normSq_apply, polar_re, polar_im]
  calc
    _ = r ^ 2 * (Real.sin θ ^ 2 + Real.cos θ ^ 2) := by ring
    _ = r ^ 2 := by rw [Real.sin_sq_add_cos_sq]; ring

theorem coherence_polar (r s θ φ : ℝ) :
    (coherence (polar r θ) (polar s φ)).re = r * s * Real.cos (φ - θ) ∧
    (coherence (polar r θ) (polar s φ)).im = r * s * Real.sin (φ - θ) := by
  simp only [coherence, mul_re, mul_im, star_def, conj_re, conj_im, polar_re, polar_im,
    Real.cos_sub, Real.sin_sub]
  constructor <;> ring

theorem sinusoidal_current (h K r s θ φ : ℝ) :
    transferCurrent h K (polar r θ) (polar s φ) =
      2 * (K / h) * r * s * Real.sin (φ - θ) := by
  rw [transferCurrent, (coherence_polar r s θ φ).2]
  ring

theorem polar_phase_correction (h K r s θ φ : ℝ) (hr : r ≠ 0) (hs : s ≠ 0) :
    (K / h) * (coherence (polar r θ) (polar s φ)).re *
        (1 / population (polar s φ) - 1 / population (polar r θ)) =
      (K / h) * (r ^ 2 - s ^ 2) / (r * s) * Real.cos (φ - θ) := by
  rw [(coherence_polar r s θ φ).1, population_polar, population_polar]
  field_simp

/-- Explicit resonant solutions inhabit the ODE, not just its scalar consequences. -/
noncomputable def resonant (a₀ b₀ : ℂ) (t : ℝ) : ℂ :=
  (Real.cos t : ℂ) * a₀ + I * (Real.sin t : ℂ) * b₀

@[simp] theorem resonant_zero (a₀ b₀ : ℂ) : resonant a₀ b₀ 0 = a₀ := by
  simp [resonant]

theorem resonant_hasDerivAt (a₀ b₀ : ℂ) (t : ℝ) :
    HasDerivAt (resonant a₀ b₀) (I * resonant b₀ a₀ t) t := by
  convert ((Real.hasDerivAt_cos t).ofReal_comp.mul_const a₀).add
    (((Real.hasDerivAt_sin t).ofReal_comp.const_mul I).mul_const b₀) using 1 <;> try rfl
  simp [resonant]
  ring_nf
  simp [I_sq, sub_eq_add_neg]

theorem resonant_solution (a₀ b₀ : ℂ) (t : ℝ) :
    CoupledAt 1 0 0 1 (resonant a₀ b₀) (resonant b₀ a₀) t := by
  constructor <;> simpa [velocity] using resonant_hasDerivAt _ _ t

/-- Nonzero populations and nonzero transfer occur in an actual solution. -/
theorem populated_transfer_example :
    CoupledAt 1 0 0 1 (resonant 1 I) (resonant I 1) 0 ∧
    population (resonant 1 I 0) = 1 ∧ population (resonant I 1 0) = 1 ∧
    transferCurrent 1 1 (resonant 1 I 0) (resonant I 1 0) = 2 := by
  refine ⟨resonant_solution _ _ _, ?_⟩
  norm_num [population, transferCurrent, coherence, normSq_apply]

/-- Zero coupling and zero imaginary coherence suppress transfer. -/
theorem zero_transfer_controls (h K : ℝ) (a b : ℂ) :
    transferCurrent h 0 a b = 0 ∧
    ((coherence a b).im = 0 → transferCurrent h K a b = 0) := by
  constructor
  · simp [transferCurrent]
  · intro hc
    simp [transferCurrent, hc]

/-- At zero bias, populated unequal modes have a nonzero relative phase derivative. -/
theorem imbalance_counterexample :
    CoupledAt 1 0 0 1 (resonant 1 2) (resonant 2 1) 0 ∧
    population (resonant 1 2 0) = 1 ∧ population (resonant 2 1 0) = 4 ∧
    HasDerivAt (fun t => (resonant 2 1 t).arg - (resonant 1 2 t).arg) (-3 / 2) 0 := by
  refine ⟨resonant_solution _ _ _, ?_, ?_, ?_⟩
  · norm_num [population, normSq_apply]
  · norm_num [population, normSq_apply]
  · have ha : resonant 1 2 0 ∈ slitPlane := by simp [slitPlane]
    have hb : resonant 2 1 0 ∈ slitPlane := by simp [slitPlane]
    convert relative_phase_hasDerivAt (resonant_solution 1 2 0) ha hb using 1
    norm_num [population, coherence, normSq_apply]

theorem unconditional_affine_phase_fails :
    ¬ HasDerivAt (fun t => (resonant 2 1 t).arg - (resonant 1 2 t).arg) 0 0 := by
  intro hz
  have heq := imbalance_counterexample.2.2.2.unique hz
  norm_num at heq

/-- An empty mode has no smooth principal phase chart at that instant. -/
theorem empty_mode_control (h K : ℝ) (a : ℂ) :
    transferCurrent h K a 0 = 0 ∧ (0 : ℂ) ∉ slitPlane := by
  simp [transferCurrent, coherence, slitPlane]

example (t : ℝ) : CoupledAt 1 0 0 0 (fun _ => 1) (fun _ => I) t := by
  constructor <;> simpa [velocity] using hasDerivAt_const t (_ : ℂ)

example : transferCurrent 1 1 (resonant 1 2 0) (resonant 2 1 0) = 0 := by
  norm_num [transferCurrent, coherence]

#check population_transfer
#check relative_phase_hasDerivAt
#check sinusoidal_current
#check imbalance_counterexample

end PhysProof.CondensedMatter.JosephsonTwoMode

assert_pure_kernel PhysProof.CondensedMatter.JosephsonTwoMode.schrodinger_form
assert_pure_kernel PhysProof.CondensedMatter.JosephsonTwoMode.population_transfer
assert_pure_kernel PhysProof.CondensedMatter.JosephsonTwoMode.total_population_conserved
assert_pure_kernel PhysProof.CondensedMatter.JosephsonTwoMode.relative_phase_hasDerivAt
assert_pure_kernel PhysProof.CondensedMatter.JosephsonTwoMode.balanced_relative_phase
assert_pure_kernel PhysProof.CondensedMatter.JosephsonTwoMode.sinusoidal_current
assert_pure_kernel PhysProof.CondensedMatter.JosephsonTwoMode.polar_phase_correction
assert_pure_kernel PhysProof.CondensedMatter.JosephsonTwoMode.resonant_solution
assert_pure_kernel PhysProof.CondensedMatter.JosephsonTwoMode.populated_transfer_example
assert_pure_kernel PhysProof.CondensedMatter.JosephsonTwoMode.zero_transfer_controls
assert_pure_kernel PhysProof.CondensedMatter.JosephsonTwoMode.imbalance_counterexample
assert_pure_kernel PhysProof.CondensedMatter.JosephsonTwoMode.unconditional_affine_phase_fails

assert_pure_kernel PhysProof.CondensedMatter.JosephsonTwoMode.empty_mode_control
