/- @dashboard
id: margolus_levitin_finite
label: Margolus-Levitin — Finite-State Derivation
domain: quantum_info
phase: 10
difficulty: medium
blocks: quantum_speed_limit_test
blockedBy:
desc: Derives the mean-energy action bound πℏ/2 ≤ <E>t for every normalized finite complex state with nonnegative fixed spectral energies, positive ℏ, nonnegative time and orthogonal evolved state. Verifies norm preservation, the coordinate Schrödinger equation and an attaining two-level state.
relevance: Connects the Margolus-Levitin coefficient to concrete finite Hilbert-space evolution and a sharp witness. The general-carrier bound became a theorem on 2026-10-22 (margolus_levitin_action_lower_bound_axiom, historical name retained, proved from a spectral probability measure); this finite-spectrum result is a separate derivation. No apparatus measurement or infinite-dimensional extension is claimed.
ref: Margolus and Levitin, Physica D 120 (1998), 188-195, equations 6-11
url: https://arxiv.org/abs/quant-ph/9710043
integrity: 100
findings: 0
contagion: 0
-/

/- PLAIN
Imagine weighted clock hands all starting at noon. Each turns at a speed set by its energy. For
their weighted arrows to cancel completely, their average turn must reach at least a quarter
circle. Two equally weighted hands, one stationary and one making a half turn, attain the limit.
The proof translates these rotating arrows into a normalized quantum state's overlap with its
initial state.
confidence: 90
breaks: The arrows represent relative complex phases and Born probabilities; they are not literal moving objects. The proof covers finitely many fixed energies and isolated unitary evolution.
-/

import Mathlib.Analysis.SpecialFunctions.Trigonometric.Bounds
import Mathlib.Analysis.Complex.Exponential
import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Analysis.Complex.RealDeriv
import PhysProof.Util.AssertPureKernel

/-!
# Margolus–Levitin bound for finite spectral evolutions

The energies are measured above a lower spectral bound and the probabilities
are normalized. Orthogonality is the vanishing of the actual complex spectral
overlap. We derive the mean-energy action bound, including its sharp two-level
instance, without the project's `OrthogonalizingEvolution` carrier. The bound over
that carrier was itself proved on 2026-10-22 from a spectral probability measure
(`Analysis/MargolusLevitinBound.lean`; the historical name
`margolus_levitin_action_lower_bound_axiom` is retained); this finite-spectrum
result is a separate derivation and retires nothing by itself.

Reference: Margolus and Levitin, Physica D 120 (1998), 188–195, §2.1,
https://arxiv.org/html/quant-ph/9710043v2 (equations 6–11).
-/

set_option autoImplicit false

namespace PhysProof.Quantum.MargolusLevitinFinite

open scoped BigOperators
open Real Set

/-- The scalar trigonometric inequality used in the mean-energy proof. -/
theorem cosine_lower_bound {x : ℝ} (hx : 0 ≤ x) :
    1 - 2 / Real.pi * (x + Real.sin x) ≤ Real.cos x := by
  have hp : 0 < Real.pi := Real.pi_pos
  have hc : 0 ≤ 2 / Real.pi := by positivity
  by_cases hfirst : x ≤ Real.pi / 2
  · have hcos := Real.one_sub_mul_le_cos hx hfirst
    have hsin := Real.sin_nonneg_of_nonneg_of_le_pi hx (by linarith)
    nlinarith [mul_nonneg hc hsin]
  by_cases hlast : Real.pi ≤ x
  · have hsin := Real.sin_le (show 0 ≤ x - Real.pi by linarith)
    have hcos := Real.cos_le_one (x - Real.pi)
    rw [Real.sin_sub_pi] at hsin
    rw [Real.cos_sub_pi] at hcos
    have hid : (2 / Real.pi) * Real.pi = 2 := by field_simp
    nlinarith [mul_nonneg hc (show 0 ≤ x - Real.pi + Real.sin x by linarith)]
  · let f : ℝ → ℝ := fun y => Real.cos y - 1 + 2 / Real.pi * (y + Real.sin y)
    have hd (y : ℝ) : HasDerivAt f
        (-Real.sin y + 2 / Real.pi * (1 + Real.cos y)) y := by
      simpa [f] using ((Real.hasDerivAt_cos y).sub_const 1).add
        (((hasDerivAt_id y).add (Real.hasDerivAt_sin y)).const_mul (2 / Real.pi))
    have hanti : AntitoneOn f (Icc (Real.pi / 2) Real.pi) := by
      apply antitoneOn_of_hasDerivWithinAt_nonpos (convex_Icc _ _)
        (fun y _ => (hd y).continuousAt.continuousWithinAt)
        (fun y _ => (hd y).hasDerivWithinAt)
      intro y hy
      rw [interior_Icc] at hy
      have hs := Real.sin_nonneg_of_nonneg_of_le_pi (show 0 ≤ y by linarith [hy.1]) hy.2.le
      have hcos := Real.cos_nonpos_of_pi_div_two_le_of_le hy.1.le (by linarith [hy.2])
      have hcoslo := Real.neg_one_le_cos y
      have hnorm := Real.sin_sq_add_cos_sq y
      have hsc : 1 + Real.cos y ≤ Real.sin y := by
        nlinarith [mul_nonpos_of_nonneg_of_nonpos hs hcos]
      have hcoeff : 2 / Real.pi ≤ 1 := (div_le_one hp).2 Real.two_le_pi
      nlinarith [mul_le_mul_of_nonneg_left hsc hc,
        mul_le_mul_of_nonneg_right hcoeff hs]
    have h := hanti ⟨(le_of_not_ge hfirst), (le_of_not_ge hlast)⟩
      ⟨by linarith, le_rfl⟩ (le_of_not_ge hlast)
    have hfpi : f Real.pi = 0 := by norm_num [f, hp.ne']
    rw [hfpi] at h
    dsimp [f] at h
    linarith

#check cosine_lower_bound

example : 1 - 2 / Real.pi * (Real.pi + Real.sin Real.pi) = Real.cos Real.pi := by
  norm_num [Real.pi_ne_zero]

/-- Normalized positive spectral weights cannot have vanishing sine and cosine
moments below a mean phase of `π/2`. -/
theorem mean_phase_bound {ι : Type*} [Fintype ι] (p x : ι → ℝ)
    (hp : ∀ i, 0 ≤ p i) (hx : ∀ i, 0 ≤ x i) (hn : ∑ i, p i = 1)
    (hcos : ∑ i, p i * Real.cos (x i) = 0)
    (hsin : ∑ i, p i * Real.sin (x i) = 0) :
    Real.pi / 2 ≤ ∑ i, p i * x i := by
  have hs := Finset.sum_le_sum (s := Finset.univ) (fun i _ =>
    mul_le_mul_of_nonneg_left (cosine_lower_bound (hx i)) (hp i))
  have heq : (∑ i, p i * (1 - 2 / Real.pi * (x i + Real.sin (x i)))) =
      (∑ i, p i) - 2 / Real.pi *
        ((∑ i, p i * x i) + ∑ i, p i * Real.sin (x i)) := by
    rw [mul_add, Finset.mul_sum, Finset.mul_sum,
      ← Finset.sum_add_distrib, ← Finset.sum_sub_distrib]
    apply Finset.sum_congr rfl
    intro i _
    ring
  rw [heq, hn, hsin, hcos] at hs
  have hmul := mul_le_mul_of_nonneg_left hs Real.pi_pos.le
  have heq' : Real.pi * (1 - 2 / Real.pi * ((∑ i, p i * x i) + 0)) =
      Real.pi - 2 * (∑ i, p i * x i) := by field_simp; ring
  rw [heq'] at hmul
  linarith

/-- The survival amplitude of a finite energy distribution, with the usual
Schrödinger phase `exp(-i E t / ℏ)`. -/
noncomputable def overlap {ι : Type*} [Fintype ι]
    (p E : ι → ℝ) (hbar t : ℝ) : ℂ :=
  ∑ i, (p i : ℂ) * Complex.exp (((-(E i * t / hbar) : ℝ) : ℂ) * Complex.I)

/-- Mean energy above the chosen lower bound of the spectrum. -/
noncomputable def meanEnergy {ι : Type*} [Fintype ι] (p E : ι → ℝ) : ℝ :=
  ∑ i, p i * E i

/-- Finite-spectrum Margolus–Levitin: actual orthogonality of the spectral
evolution forces the mean-energy action to be at least `π ℏ / 2`. -/
theorem action_bound {ι : Type*} [Fintype ι] (p E : ι → ℝ)
    (hp : ∀ i, 0 ≤ p i) (hE : ∀ i, 0 ≤ E i) (hn : ∑ i, p i = 1)
    {hbar t : ℝ} (hhbar : 0 < hbar) (ht : 0 ≤ t)
    (horth : overlap p E hbar t = 0) :
    Real.pi * hbar / 2 ≤ meanEnergy p E * t := by
  have hc : ∑ i, p i * Real.cos (E i * t / hbar) = 0 := by
    simpa [overlap, Complex.exp_re] using congrArg Complex.re horth
  have hs : ∑ i, p i * Real.sin (E i * t / hbar) = 0 := by
    have h : -(∑ i, p i * Real.sin (E i * t / hbar)) = 0 := by
      simpa [overlap, Complex.exp_im] using congrArg Complex.im horth
    linarith
  have h := mean_phase_bound p (fun i => E i * t / hbar) hp
    (fun i => div_nonneg (mul_nonneg (hE i) ht) hhbar.le) hn hc (by linarith)
  have heq : (∑ i, p i * (E i * t / hbar)) = meanEnergy p E * t / hbar := by
    simp only [meanEnergy, Finset.sum_div, Finset.sum_mul]
    apply Finset.sum_congr rfl
    intro i _
    ring
  rw [heq] at h
  have := (le_div_iff₀ hhbar).1 h
  nlinarith

/-- A sub-threshold action cannot produce an orthogonal state in this model. -/
theorem overlap_ne_zero_of_action_lt {ι : Type*} [Fintype ι] (p E : ι → ℝ)
    (hp : ∀ i, 0 ≤ p i) (hE : ∀ i, 0 ≤ E i) (hn : ∑ i, p i = 1)
    {hbar t : ℝ} (hhbar : 0 < hbar) (ht : 0 ≤ t)
    (hsmall : meanEnergy p E * t < Real.pi * hbar / 2) :
    overlap p E hbar t ≠ 0 := by
  intro horth
  exact (not_le_of_gt hsmall) (action_bound p E hp hE hn hhbar ht horth)

#check action_bound
#check overlap_ne_zero_of_action_lt

/-- Born populations in a finite orthonormal energy basis. -/
noncomputable def populations {ι : Type*} [Fintype ι]
    (ψ : EuclideanSpace ℂ ι) (i : ι) : ℝ := Complex.normSq (ψ i)

/-- Diagonal unitary evolution in an energy eigenbasis. -/
noncomputable def evolve {ι : Type*} [Fintype ι]
    (E : ι → ℝ) (hbar t : ℝ) (ψ : EuclideanSpace ℂ ι) : EuclideanSpace ℂ ι :=
  WithLp.toLp 2 (fun i => ψ i *
    Complex.exp (((-(E i * t / hbar) : ℝ) : ℂ) * Complex.I))

/-- The defined evolution solves the diagonal Schrödinger equation coordinate
by coordinate: `dψᵢ/dt = -(i Eᵢ/ℏ) ψᵢ`. -/
theorem evolve_hasDerivAt {ι : Type*} [Fintype ι]
    (E : ι → ℝ) (hbar t : ℝ) (ψ : EuclideanSpace ℂ ι) (i : ι) :
    HasDerivAt (fun s => evolve E hbar s ψ i)
      (((-(E i / hbar) : ℝ) : ℂ) * Complex.I * evolve E hbar t ψ i) t := by
  have hphase : HasDerivAt
      (fun s : ℝ => ((-(E i * s / hbar) : ℝ) : ℂ) * Complex.I)
      (((-(E i / hbar) : ℝ) : ℂ) * Complex.I) t := by
    have hr := (((hasDerivAt_id t).const_mul (E i)).div_const hbar).neg
    simpa using hr.ofReal_comp.mul_const Complex.I
  have h := hphase.cexp.const_mul (ψ i)
  convert h using 1
  simp only [evolve]
  ring

/-- The spectral overlap is the actual Hilbert-space inner product. -/
theorem inner_evolve {ι : Type*} [Fintype ι]
    (E : ι → ℝ) (hbar t : ℝ) (ψ : EuclideanSpace ℂ ι) :
    inner ℂ ψ (evolve E hbar t ψ) = overlap (populations ψ) E hbar t := by
  rw [EuclideanSpace.inner_eq_star_dotProduct]
  unfold dotProduct overlap populations evolve
  apply Finset.sum_congr rfl
  intro i _
  simp only [Pi.star_apply, Complex.star_def,
    Complex.normSq_eq_conj_mul_self]
  ring

/-- Diagonal evolution preserves the norm, so a unit state stays a unit state. -/
theorem norm_evolve {ι : Type*} [Fintype ι]
    (E : ι → ℝ) (hbar t : ℝ) (ψ : EuclideanSpace ℂ ι) :
    ‖evolve E hbar t ψ‖ = ‖ψ‖ := by
  have heq : ‖evolve E hbar t ψ‖ ^ 2 = ‖ψ‖ ^ 2 := by
    simp only [PiLp.norm_sq_eq_of_L2, evolve,
      norm_mul, Complex.norm_exp_ofReal_mul_I, mul_one]
  nlinarith [norm_nonneg (evolve E hbar t ψ), norm_nonneg ψ]

/-- The mean-energy bound for every normalized finite-dimensional state under
the explicit diagonal Schrödinger evolution. All hypotheses have mathematical
content; in particular, orthogonality is an inner-product equation. -/
theorem state_action_bound {ι : Type*} [Fintype ι]
    (E : ι → ℝ) (ψ : EuclideanSpace ℂ ι)
    (hE : ∀ i, 0 ≤ E i) (hψ : ‖ψ‖ = 1)
    {hbar t : ℝ} (hhbar : 0 < hbar) (ht : 0 ≤ t)
    (horth : inner ℂ ψ (evolve E hbar t ψ) = 0) :
    Real.pi * hbar / 2 ≤ meanEnergy (populations ψ) E * t := by
  apply action_bound (populations ψ) E (fun i => Complex.normSq_nonneg _) hE
  · simpa [populations, Complex.normSq_eq_norm_sq, hψ] using
      (PiLp.norm_sq_eq_of_L2 (fun _ : ι => ℂ) ψ).symm
  · exact hhbar
  · exact ht
  · rwa [inner_evolve] at horth

/-- An equal-population ground/excited pair attains the action floor exactly
in natural units. This witnesses both orthogonality and sharpness. -/
theorem two_level_saturation :
    overlap (fun _ : Fin 2 => (1 / 2 : ℝ)) (fun i => (i.val : ℝ)) 1 Real.pi = 0 ∧
    meanEnergy (fun _ : Fin 2 => (1 / 2 : ℝ)) (fun i => (i.val : ℝ)) * Real.pi =
      Real.pi / 2 := by
  constructor
  · norm_num [overlap, Fin.sum_univ_two, neg_mul, Complex.exp_neg, Complex.exp_pi_mul_I]
  · norm_num [meanEnergy, Fin.sum_univ_two]
    ring

#check state_action_bound
#check two_level_saturation

/-- The normalized equal-amplitude qubit used by the sharpness witness. -/
noncomputable def balancedState : EuclideanSpace ℂ (Fin 2) :=
  WithLp.toLp 2 (fun _ => (Real.sqrt (1 / 2) : ℂ))

/-- The balanced state's Born populations are exactly one half. -/
theorem balancedState_populations : populations balancedState = fun _ => 1 / 2 := by
  funext i
  simp [populations, balancedState, Complex.normSq_ofReal]

/-- A concrete unit vector attains orthogonality and the ML floor. -/
theorem balancedState_saturates :
    ‖balancedState‖ = 1 ∧
    inner ℂ balancedState (evolve (fun i : Fin 2 => (i.val : ℝ)) 1 Real.pi balancedState) = 0 ∧
    meanEnergy (populations balancedState) (fun i => (i.val : ℝ)) * Real.pi = Real.pi / 2 := by
  have hsq := PiLp.norm_sq_eq_of_L2 (fun _ : Fin 2 => ℂ) balancedState
  have hpop : ∑ i, populations balancedState i = 1 := by
    rw [balancedState_populations]
    norm_num [Fin.sum_univ_two]
  simp only [populations, Complex.normSq_eq_norm_sq] at hpop
  refine ⟨by nlinarith [norm_nonneg balancedState], ?_, ?_⟩
  · rw [inner_evolve, balancedState_populations]
    exact two_level_saturation.1
  · rw [balancedState_populations]
    exact two_level_saturation.2

example : (fun i : Fin 2 => (i.val : ℝ)) 0 = 0 := by norm_num
example : (fun i : Fin 2 => (i.val : ℝ)) 1 = 1 := by norm_num

end PhysProof.Quantum.MargolusLevitinFinite

assert_pure_kernel PhysProof.Quantum.MargolusLevitinFinite.cosine_lower_bound
assert_pure_kernel PhysProof.Quantum.MargolusLevitinFinite.action_bound
assert_pure_kernel PhysProof.Quantum.MargolusLevitinFinite.overlap_ne_zero_of_action_lt
assert_pure_kernel PhysProof.Quantum.MargolusLevitinFinite.state_action_bound
assert_pure_kernel PhysProof.Quantum.MargolusLevitinFinite.norm_evolve
assert_pure_kernel PhysProof.Quantum.MargolusLevitinFinite.evolve_hasDerivAt
assert_pure_kernel PhysProof.Quantum.MargolusLevitinFinite.two_level_saturation
assert_pure_kernel PhysProof.Quantum.MargolusLevitinFinite.balancedState_saturates
