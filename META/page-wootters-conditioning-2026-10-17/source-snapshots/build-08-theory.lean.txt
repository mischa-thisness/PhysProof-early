/- @dashboard
id: page_wootters_conditioning
label: Stationary singlet and clock-conditioned evolution
domain: quantum_info
phase: 10
difficulty: medium
blocks: page_wootters_conditioning_bridge
blockedBy:
desc: Derives clock-conditioned Born probabilities and dynamics from a stationary singlet.
relevance: Separates global stationarity, relational probabilities, and clock resolution.
ref: Moreva et al., Time from quantum entanglement: an experimental illustration (2014)
url: https://arxiv.org/abs/1310.4691
-/

/- PLAIN
A fixed book can contain an animation: choosing a page reveals a different
picture without changing the whole book. Here the clock chooses a conditional
quantum state from a globally stationary pair. The calculation includes the
probability of selecting each clock outcome. A stationary product state provides
a book whose selected picture never changes.
confidence: 76
breaks: A quantum pair has complex amplitudes and coherent entanglement, unlike ordinary book pages.
-/

import Mathlib.LinearAlgebra.Matrix.ConjTranspose
import Mathlib.LinearAlgebra.Matrix.Notation
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Deriv
import Mathlib.Analysis.Complex.RealDeriv
import Mathlib.Tactic
import PhysProof.Util.AssertPureKernel

/-!
# A finite Page–Wootters conditioning model

A two-photon amplitude matrix is a vector in C² ⊗ C² in its product basis.
The first index labels the clock. Local ket evolution is `U * Ψ * V.transpose`
(the right factor is a transpose, not an adjoint). We derive global stationarity
of the normalized singlet, its zero total-Hamiltonian constraint, and the Born
probabilities obtained by projecting the clock onto a rotating normalized ket.
The conditional system ket follows the same local unitary and Schrödinger ODE.

This is the ideal finite model of Moreva et al., arXiv:1310.4691, equations (1–2)
and the equal local Hamiltonians following (2), in units ℏ = ω = 1. It is not a
proof of cosmological Wheeler–DeWitt claims or the GPPT two-time, averaged
coincidence estimator. The ideal continuously chosen clock projection here is
not an assertion that the experimental two-outcome clock has perfect resolution.
Internal observers condition on the clock; the external super-observer tests
GLOBAL stationarity. Product states, unequal local generators, and discarded
clock outcomes below give explicit controls on these premises.

Primary source: https://arxiv.org/html/1310.4691v1 ; published as
Moreva et al., Phys. Rev. A 89, 052122 (2014), doi:10.1103/PhysRevA.89.052122.
No experimental value, uncertainty, or calibration is inferred by this module.
-/

set_option autoImplicit false

namespace PhysProof.Quantum.PageWoottersConditioning

open Matrix Complex

noncomputable section

attribute [-simp] Complex.ofReal_sin Complex.ofReal_cos

abbrev Ket := Fin 2 → ℂ
abbrev State := Matrix (Fin 2) (Fin 2) ℂ

/-- Normalization coefficient of the singlet, equal to `1 / sqrt 2`. -/
noncomputable def r : ℝ := Real.sqrt 2 / 2

lemma r_sq : r ^ 2 = 1 / 2 := by
  have h := Real.sq_sqrt (show (0 : ℝ) ≤ 2 by norm_num)
  dsimp [r]
  nlinarith

lemma r_pos : 0 < r := by
  exact div_pos (Real.sqrt_pos.2 (by norm_num)) (by norm_num)

lemma r_complex_sq : (r : ℂ) ^ 2 = 1 / 2 := by
  rw [← Complex.ofReal_pow, r_sq]
  norm_num

/-- The singlet coefficient matrix in the ordered H,V product basis. -/
noncomputable def singlet : State := !![0, (r : ℂ); -(r : ℂ), 0]

/-- Real polarization rotations represented as complex unitary matrices. -/
noncomputable def rotation (θ : ℝ) : State :=
  !![(Real.cos θ : ℂ), (Real.sin θ : ℂ); -(Real.sin θ : ℂ), (Real.cos θ : ℂ)]

/-- Product local evolution of a bipartite ket, in coefficient form. -/
def evolve (U V Ψ : State) : State := U * Ψ * V.transpose

/-- Total Born mass of a bipartite pure amplitude matrix. -/
def mass (Ψ : State) : ℝ := ∑ i, ∑ j, normSq (Ψ i j)

/-- Projection onto a clock ket; the complex conjugation implements the bra. -/
def conditioned (Ψ : State) (clock : Ket) : Ket :=
  fun j => ∑ i, star (clock i) * Ψ i j

/-- Born probability of obtaining the specified clock outcome. -/
def clockMass (Ψ : State) (clock : Ket) : ℝ :=
  ∑ j, normSq (conditioned Ψ clock j)

/-- Joint Born probability divided by the clock-event probability.
Operational use requires a strictly positive denominator. -/
def conditionalProb (Ψ : State) (clock : Ket) (j : Fin 2) : ℝ :=
  normSq (conditioned Ψ clock j) / clockMass Ψ clock

noncomputable def clockKet (θ : ℝ) : Ket := rotation θ *ᵥ ![1, 0]

noncomputable def systemKet (θ : ℝ) : Ket := rotation θ *ᵥ ![0, 1]

#check conditioned
#check conditionalProb

lemma trig_complex (θ : ℝ) :
    (Real.sin θ : ℂ) ^ 2 + (Real.cos θ : ℂ) ^ 2 = 1 := by
  exact_mod_cast Real.sin_sq_add_cos_sq θ

/-- Both inverse identities are checked, not assumed. -/
theorem rotation_unitary (θ : ℝ) :
    (rotation θ)ᴴ * rotation θ = 1 ∧ rotation θ * (rotation θ)ᴴ = 1 := by
  have h := trig_complex θ
  constructor <;> ext i j <;> fin_cases i <;> fin_cases j <;>
    simp [rotation, Matrix.mul_apply, Fin.sum_univ_two, Matrix.conjTranspose_apply] <;>
    ring_nf at * <;> assumption

/-- These matrices form a one-parameter group, so they are genuine evolution operators. -/
theorem rotation_add (θ φ : ℝ) : rotation (θ + φ) = rotation θ * rotation φ := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [rotation, Matrix.mul_apply, Fin.sum_univ_two, Real.sin_add, Real.cos_add] <;> ring

@[simp] theorem rotation_zero : rotation 0 = 1 := by
  ext i j
  fin_cases i <;> fin_cases j <;> simp [rotation]

theorem singlet_normalized : mass singlet = 1 := by
  simp [mass, singlet, Fin.sum_univ_two, normSq_neg, normSq_ofReal]
  nlinarith [r_sq]

/-- Global stationarity under equal local rotations. -/
theorem singlet_stationary (θ : ℝ) :
    evolve (rotation θ) (rotation θ) singlet = singlet := by
  have h := trig_complex θ
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [evolve, rotation, singlet, Matrix.mul_apply, Fin.sum_univ_two] <;>
    ring_nf
  · linear_combination (r : ℂ) * h
  · linear_combination -(r : ℂ) * h

/-- The local Hamiltonian `i (|H><V| - |V><H|)` in units ℏ = ω = 1. -/
def hamiltonian : State := !![0, I; -I, 0]

/-- The specified local generator is self-adjoint. -/
theorem hamiltonian_hermitian : hamiltonianᴴ = hamiltonian := by
  ext i j
  fin_cases i <;> fin_cases j <;> simp [hamiltonian, Matrix.conjTranspose_apply]

/-- The sum Hamiltonian annihilates the singlet, checked as an operator action. -/
theorem singlet_constraint :
    hamiltonian * singlet + singlet * hamiltonian.transpose = 0 := by
  ext i j
  simp only [Matrix.add_apply, Matrix.mul_apply, Matrix.transpose_apply, Fin.sum_univ_two]
  fin_cases i <;> fin_cases j <;> simp [hamiltonian, singlet] <;> ring

lemma clockKet_formula (θ : ℝ) :
    clockKet θ = ![(Real.cos θ : ℂ), -(Real.sin θ : ℂ)] := by
  ext i
  fin_cases i <;> simp [clockKet, rotation, Matrix.mulVec, dotProduct, Fin.sum_univ_two]

lemma systemKet_formula (θ : ℝ) :
    systemKet θ = ![(Real.sin θ : ℂ), (Real.cos θ : ℂ)] := by
  ext i
  fin_cases i <;> simp [systemKet, rotation, Matrix.mulVec, dotProduct, Fin.sum_univ_two]

theorem clockKet_normalized (θ : ℝ) : ∑ i, normSq (clockKet θ i) = 1 := by
  simp [clockKet_formula, Fin.sum_univ_two, normSq_ofReal]
  nlinarith [Real.sin_sq_add_cos_sq θ]

/-- Derivation of the unnormalized conditional ket from the bipartite amplitudes. -/
theorem conditioned_singlet (θ : ℝ) :
    conditioned singlet (clockKet θ) = fun j => (r : ℂ) * systemKet θ j := by
  ext j
  fin_cases j <;>
    simp [conditioned, singlet, clockKet_formula, systemKet_formula, Fin.sum_univ_two] <;> ring

/-- The clock event always has probability one half; normalization is never singular. -/
theorem singlet_clockMass (θ : ℝ) : clockMass singlet (clockKet θ) = 1 / 2 := by
  simp [clockMass, conditioned_singlet, systemKet_formula, Fin.sum_univ_two,
    normSq_mul, normSq_ofReal]
  nlinarith [r_sq, Real.sin_sq_add_cos_sq θ]

theorem singlet_clockMass_pos (θ : ℝ) : 0 < clockMass singlet (clockKet θ) := by
  rw [singlet_clockMass]
  norm_num

/-- Division by the positive amplitude coefficient gives a normalized evolving ket. -/
theorem normalized_conditioned (θ : ℝ) :
    (fun j => conditioned singlet (clockKet θ) j / (r : ℂ)) =
      rotation θ *ᵥ systemKet 0 := by
  ext j
  rw [conditioned_singlet]
  have hr : (r : ℂ) ≠ 0 := by exact_mod_cast ne_of_gt r_pos
  simp [systemKet, rotation_zero, hr]

/-- The conditional system ket satisfies the local Schrödinger equation componentwise. -/
theorem conditional_schrodinger (θ : ℝ) (j : Fin 2) :
    HasDerivAt (fun t => systemKet t j)
      (-I * (hamiltonian *ᵥ systemKet θ) j) θ := by
  fin_cases j
  · simpa [systemKet_formula, hamiltonian, Matrix.mulVec, dotProduct,
      Fin.sum_univ_two, ← mul_assoc] using (Real.hasDerivAt_sin θ).ofReal_comp
  · simpa [systemKet_formula, hamiltonian, Matrix.mulVec, dotProduct,
      Fin.sum_univ_two, ← mul_assoc] using (Real.hasDerivAt_cos θ).ofReal_comp

/-- Born conditioning yields the oscillation; it is not a visibility premise. -/
theorem singlet_prob_H (θ : ℝ) :
    conditionalProb singlet (clockKet θ) 0 = Real.sin θ ^ 2 := by
  simp [conditionalProb, singlet_clockMass, conditioned_singlet,
    systemKet_formula, normSq_mul, normSq_ofReal]
  nlinarith [r_sq]

theorem singlet_prob_V (θ : ℝ) :
    conditionalProb singlet (clockKet θ) 1 = Real.cos θ ^ 2 := by
  simp [conditionalProb, singlet_clockMass, conditioned_singlet,
    systemKet_formula, normSq_mul, normSq_ofReal]
  nlinarith [r_sq]

theorem conditional_distribution (θ : ℝ) :
    0 ≤ conditionalProb singlet (clockKet θ) 0 ∧
    0 ≤ conditionalProb singlet (clockKet θ) 1 ∧
    conditionalProb singlet (clockKet θ) 0 + conditionalProb singlet (clockKet θ) 1 = 1 := by
  rw [singlet_prob_H, singlet_prob_V]
  exact ⟨sq_nonneg _, sq_nonneg _, Real.sin_sq_add_cos_sq θ⟩

/-- An inhabited normalized state with distinct conditional probabilities. -/
theorem conditional_evolution_witness :
    mass singlet = 1 ∧ conditionalProb singlet (clockKet 0) 0 = 0 ∧
    conditionalProb singlet (clockKet (Real.pi / 2)) 0 = 1 := by
  simp [singlet_normalized, singlet_prob_H]

/-- The orthogonal clock outcome completes the projective clock measurement. -/
theorem clock_basis_orthogonal (θ : ℝ) :
    (∑ i, star (clockKet θ i) * systemKet θ i) = 0 := by
  simp [clockKet_formula, systemKet_formula, Fin.sum_univ_two]
  ring

theorem second_clock_normalized (θ : ℝ) : ∑ i, normSq (systemKet θ i) = 1 := by
  simp [systemKet_formula, Fin.sum_univ_two, normSq_ofReal]
  nlinarith [Real.sin_sq_add_cos_sq θ]

lemma conditioned_second (θ : ℝ) :
    conditioned singlet (systemKet θ) =
      ![-(r : ℂ) * (Real.cos θ : ℂ), (r : ℂ) * (Real.sin θ : ℂ)] := by
  ext j
  fin_cases j <;> simp [conditioned, systemKet_formula, singlet, Fin.sum_univ_two] <;> ring

theorem second_clockMass (θ : ℝ) : clockMass singlet (systemKet θ) = 1 / 2 := by
  simp [clockMass, conditioned_second, Fin.sum_univ_two, normSq_ofReal, normSq_mul]
  nlinarith [r_sq, Real.sin_sq_add_cos_sq θ]

/-- Coarsen the actual two orthogonal clock outcomes into one recorded event.
This sums joint Born masses BEFORE dividing; no conditional sinusoid is assumed. -/
def forgottenClockProb (Ψ : State) (θ : ℝ) (j : Fin 2) : ℝ :=
  (normSq (conditioned Ψ (clockKet θ) j) + normSq (conditioned Ψ (systemKet θ) j)) /
    (clockMass Ψ (clockKet θ) + clockMass Ψ (systemKet θ))

theorem forgotten_clock_flat (θ : ℝ) (j : Fin 2) :
    forgottenClockProb singlet θ j = 1 / 2 := by
  unfold forgottenClockProb
  rw [singlet_clockMass, second_clockMass, conditioned_singlet, conditioned_second]
  fin_cases j <;>
    simp [systemKet_formula, normSq_mul, normSq_ofReal] <;>
    nlinarith [r_sq, Real.sin_sq_add_cos_sq θ]

/-- A normalized product control with no system response to clock conditioning. -/
def productHH : State := !![1, 0; 0, 0]

theorem product_normalized : mass productHH = 1 := by
  norm_num [mass, productHH, Fin.sum_univ_two]

lemma product_conditioned (θ : ℝ) :
    conditioned productHH (clockKet θ) = ![(Real.cos θ : ℂ), 0] := by
  ext j
  fin_cases j <;> simp [conditioned, productHH, clockKet_formula, Fin.sum_univ_two]

lemma product_clockMass (θ : ℝ) : clockMass productHH (clockKet θ) = Real.cos θ ^ 2 := by
  simp [clockMass, product_conditioned, Fin.sum_univ_two, normSq_ofReal, pow_two]

theorem product_no_conditional_evolution (θ : ℝ) (h : Real.cos θ ≠ 0) :
    0 < clockMass productHH (clockKet θ) ∧
    conditionalProb productHH (clockKet θ) 0 = 1 ∧
    conditionalProb productHH (clockKet θ) 1 = 0 := by
  rw [product_clockMass]
  refine ⟨sq_pos_of_ne_zero h, ?_, ?_⟩
  · simp [conditionalProb, product_clockMass, product_conditioned, normSq_ofReal, pow_two, h]
  · simp [conditionalProb, product_conditioned]

/-- A null clock event is not a normalized conditional distribution.
Lean's totalized division returns zero here; operational conditioning is undefined. -/
theorem zero_clock_control :
    clockMass productHH (clockKet (Real.pi / 2)) = 0 ∧
    (∑ j, conditionalProb productHH (clockKet (Real.pi / 2)) j) = 0 := by
  simp [product_clockMass, conditionalProb]

/-- Opposite local-energy eigenstates form a normalized stationary product state. -/
def productEigen : State := !![1 / 2, -I / 2; I / 2, 1 / 2]

/-- Explicit factorization certifies separability, independently of stationarity. -/
theorem productEigen_factorized (i j : Fin 2) :
    productEigen i j = (![1, I] : Ket) i * (![1 / 2, -I / 2] : Ket) j := by
  fin_cases i <;> fin_cases j <;> norm_num [productEigen, ← mul_div_assoc]

theorem productEigen_normalized : mass productEigen = 1 := by
  norm_num [mass, productEigen, Fin.sum_univ_two, normSq_apply]

/-- Global stationarity by itself is insufficient for observable conditional motion. -/
theorem productEigen_stationary (θ : ℝ) :
    evolve (rotation θ) (rotation θ) productEigen = productEigen := by
  have h := trig_complex θ
  ext i j
  simp only [evolve, Matrix.mul_apply, Matrix.transpose_apply, Fin.sum_univ_two]
  fin_cases i <;> fin_cases j <;> simp [rotation, productEigen] <;> ring_nf
  · linear_combination h / 2
  · linear_combination -I * h / 2
  · linear_combination I * h / 2
  · linear_combination h / 2

lemma productEigen_joint (θ : ℝ) (j : Fin 2) :
    normSq (conditioned productEigen (clockKet θ) j) = 1 / 4 := by
  fin_cases j <;>
    simp [conditioned, productEigen, clockKet_formula, Fin.sum_univ_two, normSq_apply] <;>
    nlinarith [Real.sin_sq_add_cos_sq θ]

/-- A stationary, nonzero, separable control with valid conditioning at every angle. -/
theorem stationary_product_control (θ : ℝ) (j : Fin 2) :
    mass productEigen = 1 ∧
    evolve (rotation θ) (rotation θ) productEigen = productEigen ∧
    clockMass productEigen (clockKet θ) = 1 / 2 ∧
    conditionalProb productEigen (clockKet θ) j = 1 / 2 := by
  have hm : clockMass productEigen (clockKet θ) = 1 / 2 := by
    norm_num [clockMass, productEigen_joint, Fin.sum_univ_two]
  refine ⟨productEigen_normalized, productEigen_stationary θ, hm, ?_⟩
  norm_num [conditionalProb, productEigen_joint, hm]

/-- Squared pure-state overlap, meaningful as fidelity for normalized states. -/
def fidelity (Ψ Φ : State) : ℝ := normSq (∑ i, ∑ j, star (Ψ i j) * Φ i j)

theorem stationary_fidelity (θ : ℝ) :
    fidelity singlet (evolve (rotation θ) (rotation θ) singlet) = 1 := by
  rw [singlet_stationary]
  have h : (∑ i, ∑ j, star (singlet i j) * singlet i j) = 1 := by
    simp [singlet, Fin.sum_univ_two]
    linear_combination 2 * r_complex_sq
  unfold fidelity
  rw [h]
  norm_num

/-- At the same parameter time, generator rates 1 and 0 give unequal rotations. -/
lemma unequal_evolution :
    evolve (rotation (Real.pi / 2)) (rotation 0) singlet =
      !![-(r : ℂ), 0; 0, -(r : ℂ)] := by
  ext i j
  simp only [evolve, Matrix.mul_apply, Matrix.transpose_apply, Fin.sum_univ_two]
  fin_cases i <;> fin_cases j <;> simp [rotation, singlet]

/-- Unequal generators destroy global stationarity in a nonzero normalized example. -/
theorem unequal_generator_control :
    mass (evolve (rotation (Real.pi / 2)) (rotation 0) singlet) = 1 ∧
    fidelity singlet (evolve (rotation (Real.pi / 2)) (rotation 0) singlet) = 0 := by
  rw [unequal_evolution]
  constructor
  · simp [mass, Fin.sum_univ_two, normSq_ofReal]
    nlinarith [r_sq]
  · simp [fidelity, singlet, Fin.sum_univ_two]

/-- Stationarity alone does not entail an observed fringe after clock coarsening. -/
example (θ : ℝ) : evolve (rotation θ) (rotation θ) singlet = singlet ∧
    forgottenClockProb singlet θ 0 = 1 / 2 :=
  ⟨singlet_stationary θ, forgotten_clock_flat θ 0⟩

example : conditionalProb productHH (clockKet 0) 0 = 1 :=
  (product_no_conditional_evolution 0 (by simp)).2.1

assert_pure_kernel clock_basis_orthogonal
assert_pure_kernel second_clock_normalized
assert_pure_kernel forgotten_clock_flat
assert_pure_kernel product_normalized
assert_pure_kernel product_no_conditional_evolution
assert_pure_kernel zero_clock_control
assert_pure_kernel productEigen_factorized
assert_pure_kernel stationary_product_control
assert_pure_kernel stationary_fidelity
assert_pure_kernel unequal_generator_control

assert_pure_kernel rotation_unitary
assert_pure_kernel rotation_add
assert_pure_kernel singlet_normalized
assert_pure_kernel singlet_stationary
assert_pure_kernel hamiltonian_hermitian
assert_pure_kernel singlet_constraint
assert_pure_kernel conditioned_singlet
assert_pure_kernel singlet_clockMass
assert_pure_kernel normalized_conditioned
assert_pure_kernel conditional_schrodinger
assert_pure_kernel conditional_distribution
assert_pure_kernel conditional_evolution_witness

end

end PhysProof.Quantum.PageWoottersConditioning
