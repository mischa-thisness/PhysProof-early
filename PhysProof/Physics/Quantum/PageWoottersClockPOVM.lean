/- @dashboard
id: page_wootters_clock_povm
label: Finite clock response and indistinguishable state noise
domain: quantum_info
phase: 10
difficulty: medium
blocks: unified_validation
blockedBy: page_wootters_conditioning
desc: Constructs finite clock POVMs and derives Born probabilities and phase-moment fringes.
relevance: Distinct states and clock responses can give the same complete restricted readout.
ref: Moreva et al., Time from quantum entanglement: an experimental illustration (2014)
url: https://arxiv.org/html/1310.4691v1
-/

/- PLAIN
A blurred clock can wash out a pattern, but a changed input can wash it out too.
Here the clock is an explicit quantum measurement with positive effects that
sum to the identity. Averaging two clock offsets produces exactly the same four
detector probabilities as a sharp clock reading a different mixed state, at every
setting. Those readings alone therefore cannot identify which change occurred.
confidence: 84
breaks: The finite response model does not calibrate the clock or the two-time estimator.
-/

import PhysProof.Physics.Quantum.PageWoottersConditioning
import PhysProof.Physics.Quantum.HOMMeasurementBridge

/-! # A finite clock response as an actual POVM

A setting θ is fixed by the experimenter. Its two clock outcomes are a finite
convex mixture of rotated orthogonal projectors. The offset law is an explicit
response model, independent of the input state; it is not inferred from data.
The joint detector probabilities are obtained from `POVM.measure` on an actual
density matrix, before conditioning on the positive clock event.

This single-time response model is not Moreva's GPPT initial-projection and
abstract-time-averaged two-time protocol. In arXiv:1310.4691v1 Eq. 11 the written
integral and its right side disagree at zero delay; no such equality is used.
-/

namespace PhysProof.Quantum.PageWoottersClockPOVM

noncomputable section
open Matrix Complex ComplexConjugate
open scoped BigOperators ComplexOrder RealInnerProductSpace
open PageWoottersConditioning
set_option autoImplicit false

/-- Rank-one positive effect; no normalization assumption is needed for positivity. -/
def rankOne {d : Type*} [Fintype d] (v : d → ℂ) : HermitianMat d ℂ :=
  ⟨Matrix.vecMulVec v (star v), (Matrix.PosSemidef.outer_self_conj v).1⟩

lemma rankOne_nonneg {d : Type*} [Fintype d] (v : d → ℂ) : 0 ≤ rankOne v :=
  HermitianMat.zero_le_iff.mpr (Matrix.PosSemidef.outer_self_conj v)

/-- False is the first clock vector; true its orthogonal complement. -/
def basisKet (b : Bool) (θ : ℝ) : Fin 2 → ℂ :=
  if b then systemKet θ else clockKet θ

lemma basis_complete (θ : ℝ) : ∑ b : Bool, rankOne (basisKet b θ) = 1 := by
  apply HermitianMat.ext
  simp only [HermitianMat.mat_finset_sum, HermitianMat.mat_one]
  ext i j
  have h := congrArg (fun M : Matrix (Fin 2) (Fin 2) ℂ => M i j)
    (rotation_unitary θ).2
  fin_cases i <;> fin_cases j <;>
    simpa [rankOne, basisKet, clockKet_formula, systemKet_formula,
      PageWoottersConditioning.rotation, Matrix.mul_apply, Fin.sum_univ_two,
      Matrix.conjTranspose_apply,
      Matrix.vecMulVec, add_comm, -HermitianMat.mat_apply,
      -Complex.ofReal_sin, -Complex.ofReal_cos] using h

/-- Finite normalized response weights and angular offsets. -/
structure Response (ι : Type*) [Fintype ι] where
  weight : ι → ℝ
  offset : ι → ℝ
  nonneg : ∀ k, 0 ≤ weight k
  normalized : ∑ k, weight k = 1

variable {ι : Type*} [Fintype ι]

/-- Clock effects at a fixed setting, with a hidden finite offset. -/
def effect (R : Response ι) (θ : ℝ) (b : Bool) : HermitianMat (Fin 2) ℂ :=
  ∑ k, R.weight k • rankOne (basisKet b (θ + R.offset k))

lemma effect_nonneg (R : Response ι) (θ : ℝ) (b : Bool) : 0 ≤ effect R θ b := by
  exact Finset.sum_nonneg fun k _ => smul_nonneg (R.nonneg k) (rankOne_nonneg _)

lemma effect_complete (R : Response ι) (θ : ℝ) : ∑ b, effect R θ b = 1 := by
  simp only [effect]
  rw [Finset.sum_comm]
  simp_rw [← Finset.smul_sum, basis_complete]
  rw [← Finset.sum_smul, R.normalized, one_smul]

/-- A genuine finite POVM, not a distribution postulated from a visibility formula. -/
def clockPOVM (R : Response ι) (θ : ℝ) : POVM Bool (Fin 2) where
  mats := effect R θ
  nonneg := effect_nonneg R θ
  normalized := effect_complete R θ

/-- Tensor-product ket for a clock vector and a computational system detector. -/
def jointKet (v : Fin 2 → ℂ) (j : Fin 2) : Fin 2 × Fin 2 → ℂ :=
  fun ij => if ij.2 = j then v ij.1 else 0

lemma joint_complete (θ : ℝ) :
    ∑ bj : Bool × Fin 2, rankOne (jointKet (basisKet bj.1 θ) bj.2) = 1 := by
  apply HermitianMat.ext
  simp only [HermitianMat.mat_finset_sum, HermitianMat.mat_one]
  ext ⟨i,j⟩ ⟨k,l⟩
  have h : (∑ b : Bool, basisKet b θ i * star (basisKet b θ k)) =
      (1 : Matrix (Fin 2) (Fin 2) ℂ) i k := by
    have hc := congrArg (fun M : HermitianMat (Fin 2) ℂ => M.mat i k)
      (basis_complete θ)
    simp only [HermitianMat.mat_finset_sum, HermitianMat.mat_one] at hc
    simpa [HermitianMat.mat_one, rankOne, Matrix.vecMulVec,
      -HermitianMat.mat_apply] using hc
  fin_cases j <;> fin_cases l
  · simpa [Fintype.sum_prod_type, Fin.sum_univ_two, rankOne, jointKet,
      Matrix.vecMulVec, Matrix.one_apply, -HermitianMat.mat_apply] using h
  · simp [Fintype.sum_prod_type, Fin.sum_univ_two, rankOne, jointKet,
      Matrix.vecMulVec, -HermitianMat.mat_apply]
  · simp [Fintype.sum_prod_type, Fin.sum_univ_two, rankOne, jointKet,
      Matrix.vecMulVec, -HermitianMat.mat_apply]
  · simpa [Fintype.sum_prod_type, Fin.sum_univ_two, rankOne, jointKet,
      Matrix.vecMulVec, Matrix.one_apply, -HermitianMat.mat_apply] using h

/-- The four joint effects resolve both the clock and the system detector. -/
def jointEffect (R : Response ι) (θ : ℝ) (bj : Bool × Fin 2) :
    HermitianMat (Fin 2 × Fin 2) ℂ :=
  ∑ k, R.weight k • rankOne (jointKet (basisKet bj.1 (θ + R.offset k)) bj.2)

def jointPOVM (R : Response ι) (θ : ℝ) : POVM (Bool × Fin 2) (Fin 2 × Fin 2) where
  mats := jointEffect R θ
  nonneg bj := Finset.sum_nonneg fun k _ =>
    smul_nonneg (R.nonneg k) (rankOne_nonneg _)
  normalized := by
    simp only [jointEffect]
    rw [Finset.sum_comm]
    simp_rw [← Finset.smul_sum, joint_complete]
    rw [← Finset.sum_smul, R.normalized, one_smul]

/-- Flatten the bipartite amplitude matrix without changing amplitudes. -/
def stateDensity (Ψ : State) (hΨ : mass Ψ = 1) : MState (Fin 2 × Fin 2) :=
  HOMMeasurementBridge.density (fun ij => Ψ ij.1 ij.2)
    (by simpa [mass, Fintype.sum_prod_type] using hΨ)

lemma rankOne_born (v : Fin 2 → ℂ) (j : Fin 2) (Ψ : State)
    (hΨ : mass Ψ = 1) :
    ⟪rankOne (jointKet v j), (stateDensity Ψ hΨ).M⟫ =
      normSq (conditioned Ψ v j) := by
  rw [HermitianMat.inner_eq_re_trace]
  simp only [rankOne, HermitianMat.mat_mk, Matrix.trace, Matrix.diag_apply,
    Matrix.mul_apply, stateDensity, MState.mat_M, HOMMeasurementBridge.density,
    MState.pure_apply, HOMMeasurementBridge.normalizedKet, Ket.apply,
    Fintype.sum_prod_type, Fin.sum_univ_two]
  fin_cases j <;>
    simp [jointKet, Matrix.vecMulVec, conditioned, Fin.sum_univ_two,
      Complex.normSq_apply, Complex.mul_re, Complex.mul_im] <;> ring

omit [Fintype ι] in
lemma hermitian_inner_sum {d : Type*} [Fintype d] (s : Finset ι)
    (A : ι → HermitianMat d ℂ) (B : HermitianMat d ℂ) :
    ⟪∑ k ∈ s, A k, B⟫ = ∑ k ∈ s, ⟪A k, B⟫ := by
  classical
  induction s using Finset.induction_on with
  | empty => simp
  | @insert a s ha ih => simp [Finset.sum_insert, ha, HermitianMat.inner_add_left, ih]

/-- Actual Born weights equal the finite average of unnormalized amplitudes. -/
theorem joint_born (R : Response ι) (θ : ℝ) (b : Bool) (j : Fin 2)
    (Ψ : State) (hΨ : mass Ψ = 1) :
    ((jointPOVM R θ).measure (stateDensity Ψ hΨ) (b,j) : ℝ) =
      ∑ k, R.weight k * normSq (conditioned Ψ (basisKet b (θ + R.offset k)) j) := by
  change ⟪jointEffect R θ (b,j), (stateDensity Ψ hΨ).M⟫ = _
  simp only [jointEffect, hermitian_inner_sum, HermitianMat.inner_smul_left, rankOne_born]

/-- The measured clock marginal sums the two joint system outcomes. -/
def clockProbability (R : Response ι) (θ : ℝ) (b : Bool)
    (ρ : MState (Fin 2 × Fin 2)) : ℝ :=
  ∑ j, (jointPOVM R θ).measure ρ (b,j)

/-- Conditional Born probability; later theorems establish a positive denominator. -/
def conditional (R : Response ι) (θ : ℝ) (b : Bool) (j : Fin 2)
    (ρ : MState (Fin 2 × Fin 2)) : ℝ :=
  (jointPOVM R θ).measure ρ (b,j) / clockProbability R θ b ρ

lemma singlet_basis_mass (b : Bool) (θ : ℝ) :
    clockMass singlet (basisKet b θ) = 1/2 := by
  cases b <;> simp [basisKet, singlet_clockMass, second_clockMass]

theorem singlet_clock_probability (R : Response ι) (θ : ℝ) (b : Bool) :
    clockProbability R θ b (stateDensity singlet singlet_normalized) = 1/2 := by
  simp only [clockProbability, joint_born]
  rw [Finset.sum_comm]
  simp_rw [← Finset.mul_sum]
  change ∑ k, R.weight k * clockMass singlet (basisKet b (θ + R.offset k)) = _
  simp_rw [singlet_basis_mass]
  rw [← Finset.sum_mul, R.normalized]
  ring

/-- The conditional first-clock H probability is the averaged squared sine. -/
theorem singlet_conditional_H (R : Response ι) (θ : ℝ) :
    conditional R θ false 0 (stateDensity singlet singlet_normalized) =
      ∑ k, R.weight k * Real.sin (θ + R.offset k) ^ 2 := by
  unfold conditional
  rw [singlet_clock_probability, joint_born]
  simp only [basisKet, Bool.false_eq_true, ↓reduceIte, conditioned_singlet,
    systemKet_formula, Matrix.cons_val_zero, normSq_mul, normSq_ofReal]
  have hr : r * r = (1:ℝ)/2 := by nlinarith [r_sq]
  simp_rw [hr]
  rw [Finset.sum_div]
  apply Finset.sum_congr rfl
  intro k _
  ring

/-- Cosine and sine moments of the doubled angular offset. -/
def cosineMoment (R : Response ι) : ℝ := ∑ k, R.weight k * Real.cos (2 * R.offset k)
def sineMoment (R : Response ι) : ℝ := ∑ k, R.weight k * Real.sin (2 * R.offset k)

lemma shifted_sine_square (θ δ : ℝ) :
    Real.sin (θ + δ)^2 =
      (1 - Real.cos (2*δ)*Real.cos (2*θ) + Real.sin (2*δ)*Real.sin (2*θ))/2 := by
  rw [Real.sin_sq_eq_half_sub, mul_add, Real.cos_add]
  ring

/-- Phase moments are derived from actual Born conditioning, not assumed visibility. -/
theorem phase_moment_law (R : Response ι) (θ : ℝ) :
    conditional R θ false 0 (stateDensity singlet singlet_normalized) =
      (1 - cosineMoment R * Real.cos (2*θ) + sineMoment R * Real.sin (2*θ))/2 := by
  rw [singlet_conditional_H]
  simp_rw [shifted_sine_square]
  simp only [cosineMoment, sineMoment, ← mul_div_assoc, mul_add, mul_sub, mul_one,
    ← Finset.sum_div, Finset.sum_add_distrib, Finset.sum_sub_distrib,
    ← mul_assoc, ← Finset.sum_mul, R.normalized]

/-- A sharp clock is included as an inhabited one-offset response. -/
def sharp : Response Unit where
  weight _ := 1
  offset _ := 0
  nonneg _ := by norm_num
  normalized := by simp

/-- The ideal projective conditioning is recovered exactly. -/
theorem sharp_conditional_H (θ : ℝ) :
    conditional sharp θ false 0 (stateDensity singlet singlet_normalized) =
      Real.sin θ ^ 2 := by
  rw [singlet_conditional_H]
  simp [sharp]

/-- Symmetric two-offset jitter, with no small-angle approximation. -/
def symmetric (δ : ℝ) : Response Bool where
  weight _ := 1/2
  offset b := if b then δ else -δ
  nonneg _ := by norm_num
  normalized := by norm_num [Fintype.sum_bool]

@[simp] theorem symmetric_cosine (δ : ℝ) : cosineMoment (symmetric δ) = Real.cos (2*δ) := by
  simp [cosineMoment, symmetric]
  ring

@[simp] theorem symmetric_sine (δ : ℝ) : sineMoment (symmetric δ) = 0 := by
  simp [sineMoment, symmetric]

/-- Nonzero finite resolution: equal offsets ±π/6 yield contrast one half. -/
def sixthTurn : Response Bool := symmetric (Real.pi/6)

@[simp] theorem sixthTurn_moments : cosineMoment sixthTurn = 1/2 ∧ sineMoment sixthTurn = 0 := by
  constructor
  · rw [sixthTurn, symmetric_cosine]
    convert Real.cos_pi_div_three using 1
    congr 1
    ring
  · exact symmetric_sine _

/-- A direct expression useful for all-setting nonidentification controls. -/
theorem sixthTurn_conditional_H (θ : ℝ) :
    conditional sixthTurn θ false 0 (stateDensity singlet singlet_normalized) =
      (1/2)*Real.sin θ^2 + 1/4 := by
  rw [phase_moment_law, sixthTurn_moments.1, sixthTurn_moments.2, Real.cos_two_mul]
  nlinarith [Real.sin_sq_add_cos_sq θ]

/-- Symmetric phase mixing is generally an effect rather than a projector. -/
theorem symmetric_effect_zero (δ : ℝ) :
    (effect (symmetric δ) 0 false).mat =
      !![(Real.cos δ : ℂ)^2, 0; 0, (Real.sin δ : ℂ)^2] := by
  simp only [effect, symmetric, Fintype.sum_bool, HermitianMat.mat_add,
    HermitianMat.mat_smul]
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [rankOne, basisKet, clockKet_formula, Matrix.vecMulVec,
      Complex.real_smul, -HermitianMat.mat_apply,
      -Complex.ofReal_sin, -Complex.ofReal_cos] <;> ring

/-- An explicit positive, complete and nonprojective clock response. -/
theorem sixthTurn_effect_zero : (effect sixthTurn 0 false).mat =
    !![(3:ℂ)/4, 0; 0, (1:ℂ)/4] := by
  rw [sixthTurn, symmetric_effect_zero]
  have hs : Real.sin (Real.pi/6)^2 = (1:ℝ)/4 := by norm_num
  have hc : Real.cos (Real.pi/6)^2 = (3:ℝ)/4 := by
    nlinarith [Real.sin_sq_add_cos_sq (Real.pi/6)]
  have hsc : (Real.sin (Real.pi/6):ℂ)^2 = (1:ℂ)/4 := by
    simpa only [Complex.ofReal_pow, Complex.ofReal_div, Complex.ofReal_one,
      Complex.ofReal_ofNat] using congrArg Complex.ofReal hs
  have hcc : (Real.cos (Real.pi/6):ℂ)^2 = (3:ℂ)/4 := by
    simpa only [Complex.ofReal_pow, Complex.ofReal_div, Complex.ofReal_ofNat]
      using congrArg Complex.ofReal hc
  rw [hsc, hcc]

theorem sixthTurn_not_projective :
    (effect sixthTurn 0 false).mat * (effect sixthTurn 0 false).mat ≠
      (effect sixthTurn 0 false).mat := by
  rw [sixthTurn_effect_zero]
  intro h
  have hh := congrArg (fun M : Matrix (Fin 2) (Fin 2) ℂ => M 0 0) h
  norm_num [Matrix.mul_apply, Fin.sum_univ_two] at hh

/-- A legitimate equal mixture of two normalized densities. -/
def halfMix (ρ σ : MState (Fin 2 × Fin 2)) : MState (Fin 2 × Fin 2) where
  M := (1/2:ℝ) • ρ.M + (1/2:ℝ) • σ.M
  nonneg := add_nonneg (smul_nonneg (by norm_num) ρ.nonneg)
    (smul_nonneg (by norm_num) σ.nonneg)
  tr := by norm_num [HermitianMat.trace_add, HermitianMat.trace_smul, ρ.tr, σ.tr]

/-- Linearity is derived at the actual POVM Born probability. -/
theorem measure_halfMix (R : Response ι) (θ : ℝ) (bj : Bool × Fin 2)
    (ρ σ : MState (Fin 2 × Fin 2)) :
    ((jointPOVM R θ).measure (halfMix ρ σ) bj : ℝ) =
      (1/2) * (jointPOVM R θ).measure ρ bj +
      (1/2) * (jointPOVM R θ).measure σ bj := by
  change ⟪jointEffect R θ bj, (1/2:ℝ) • ρ.M + (1/2:ℝ) • σ.M⟫ = _
  rw [HermitianMat.inner_add_right, HermitianMat.inner_smul_right,
    HermitianMat.inner_smul_right]
  rfl

/-- State noise used in the nonidentification control, with no missing probability. -/
def noisyState : MState (Fin 2 × Fin 2) :=
  halfMix (stateDensity singlet singlet_normalized)
    (stateDensity productEigen productEigen_normalized)

/-- The states differ even though the restricted measurements will agree. -/
theorem noisyState_ne_singlet : noisyState ≠ stateDensity singlet singlet_normalized := by
  intro h
  have hh := congrArg (fun ρ : MState (Fin 2 × Fin 2) => ρ.M.mat (0,0) (0,0)) h
  change (1/2:ℝ) • (singlet 0 0 * star (singlet 0 0)) +
    (1/2:ℝ) • (productEigen 0 0 * star (productEigen 0 0)) =
      singlet 0 0 * star (singlet 0 0) at hh
  norm_num [singlet, productEigen, Complex.real_smul] at hh


lemma singlet_joint_H (R : Response ι) (θ : ℝ) :
    ((jointPOVM R θ).measure (stateDensity singlet singlet_normalized) (false,0) : ℝ) =
      (1/2) * conditional R θ false 0 (stateDensity singlet singlet_normalized) := by
  unfold conditional
  rw [singlet_clock_probability]
  ring

lemma singlet_joint_V (R : Response ι) (θ : ℝ) :
    ((jointPOVM R θ).measure (stateDensity singlet singlet_normalized) (false,1) : ℝ) =
      1/2 - (jointPOVM R θ).measure (stateDensity singlet singlet_normalized) (false,0) := by
  have h := singlet_clock_probability R θ false
  simp only [clockProbability, Fin.sum_univ_two] at h
  linarith

lemma singlet_joint_swap (R : Response ι) (θ : ℝ) :
    ((jointPOVM R θ).measure (stateDensity singlet singlet_normalized) (true,1) : ℝ) =
      (jointPOVM R θ).measure (stateDensity singlet singlet_normalized) (false,0) ∧
    ((jointPOVM R θ).measure (stateDensity singlet singlet_normalized) (true,0) : ℝ) =
      (jointPOVM R θ).measure (stateDensity singlet singlet_normalized) (false,1) := by
  simp only [joint_born]
  constructor <;> apply Finset.sum_congr rfl <;> intro k hk <;>
    simp only [basisKet, Bool.false_eq_true, ↓reduceIte,
      conditioned_singlet, conditioned_second]
  all_goals simp [systemKet_formula, normSq_mul, normSq_ofReal,
    -Complex.ofReal_sin, -Complex.ofReal_cos]

lemma systemKet_as_clock (θ : ℝ) : systemKet θ = clockKet (θ - Real.pi/2) := by
  rw [systemKet_formula, clockKet_formula, Real.cos_sub_pi_div_two,
    Real.sin_sub_pi_div_two, Complex.ofReal_neg, neg_neg]

lemma productEigen_basis_joint (b : Bool) (θ : ℝ) (j : Fin 2) :
    normSq (conditioned productEigen (basisKet b θ) j) = 1/4 := by
  cases b
  · exact productEigen_joint θ j
  · change normSq (conditioned productEigen (systemKet θ) j) = _
    rw [systemKet_as_clock]
    exact productEigen_joint _ j

/-- The stationary product control has flat joint readout in both clock outputs. -/
theorem productEigen_joint_flat (R : Response ι) (θ : ℝ) (bj : Bool × Fin 2) :
    ((jointPOVM R θ).measure (stateDensity productEigen productEigen_normalized) bj : ℝ) =
      1/4 := by
  rcases bj with ⟨b,j⟩
  rw [joint_born]
  simp_rw [productEigen_basis_joint]
  rw [← Finset.sum_mul, R.normalized]
  ring

/-- Finite clock noise gives a nonzero-contrast affine mixture of ideal readouts. -/
theorem sixthTurn_joint_affine (θ : ℝ) (bj : Bool × Fin 2) :
    ((jointPOVM sixthTurn θ).measure (stateDensity singlet singlet_normalized) bj : ℝ) =
      (1/2) * (jointPOVM sharp θ).measure (stateDensity singlet singlet_normalized) bj + 1/8 := by
  have hH : ((jointPOVM sixthTurn θ).measure
      (stateDensity singlet singlet_normalized) (false,0) : ℝ) =
      (1/2) * (jointPOVM sharp θ).measure
        (stateDensity singlet singlet_normalized) (false,0) + 1/8 := by
    rw [singlet_joint_H, singlet_joint_H, sixthTurn_conditional_H, sharp_conditional_H]
    ring
  have hV : ((jointPOVM sixthTurn θ).measure
      (stateDensity singlet singlet_normalized) (false,1) : ℝ) =
      (1/2) * (jointPOVM sharp θ).measure
        (stateDensity singlet singlet_normalized) (false,1) + 1/8 := by
    rw [singlet_joint_V, singlet_joint_V, hH]
    ring
  rcases bj with ⟨b,j⟩
  cases b <;> fin_cases j
  · exact hH
  · exact hV
  · change ((jointPOVM sixthTurn θ).measure
      (stateDensity singlet singlet_normalized) (true,0) : ℝ) =
        (1/2) * (jointPOVM sharp θ).measure
          (stateDensity singlet singlet_normalized) (true,0) + 1/8
    rw [(singlet_joint_swap sixthTurn θ).2, (singlet_joint_swap sharp θ).2]
    exact hV
  · change ((jointPOVM sixthTurn θ).measure
      (stateDensity singlet singlet_normalized) (true,1) : ℝ) =
        (1/2) * (jointPOVM sharp θ).measure
          (stateDensity singlet singlet_normalized) (true,1) + 1/8
    rw [(singlet_joint_swap sixthTurn θ).1, (singlet_joint_swap sharp θ).1]
    exact hH

/-- The complete four-outcome law at every setting cannot distinguish finite
clock noise on the pure singlet from a sharp clock on a different mixed state. -/
theorem clock_state_noise_identical (θ : ℝ) (bj : Bool × Fin 2) :
    ((jointPOVM sixthTurn θ).measure (stateDensity singlet singlet_normalized) bj : ℝ) =
      (jointPOVM sharp θ).measure noisyState bj := by
  rw [noisyState, measure_halfMix, productEigen_joint_flat, sixthTurn_joint_affine]
  ring

/-- Every joint outcome of this nonidentification control has strictly positive mass. -/
theorem sixthTurn_joint_positive (θ : ℝ) (bj : Bool × Fin 2) :
    0 < ((jointPOVM sixthTurn θ).measure (stateDensity singlet singlet_normalized) bj : ℝ) := by
  rw [sixthTurn_joint_affine]
  have h : 0 ≤ ((jointPOVM sharp θ).measure (stateDensity singlet singlet_normalized) bj : ℝ) :=
    Prob.zero_le_coe
  linarith


#check clockPOVM
#check jointPOVM
#check phase_moment_law
#check clock_state_noise_identical

assert_pure_kernel rankOne_nonneg
assert_pure_kernel basis_complete
assert_pure_kernel effect_nonneg
assert_pure_kernel effect_complete
assert_pure_kernel joint_complete
assert_pure_kernel rankOne_born
assert_pure_kernel hermitian_inner_sum
assert_pure_kernel joint_born
assert_pure_kernel singlet_basis_mass
assert_pure_kernel singlet_clock_probability
assert_pure_kernel singlet_conditional_H
assert_pure_kernel shifted_sine_square
assert_pure_kernel phase_moment_law
assert_pure_kernel sharp_conditional_H
assert_pure_kernel symmetric_cosine
assert_pure_kernel symmetric_sine
assert_pure_kernel sixthTurn_moments
assert_pure_kernel sixthTurn_conditional_H
assert_pure_kernel symmetric_effect_zero
assert_pure_kernel sixthTurn_effect_zero
assert_pure_kernel sixthTurn_not_projective
assert_pure_kernel measure_halfMix
assert_pure_kernel noisyState_ne_singlet
assert_pure_kernel singlet_joint_H
assert_pure_kernel singlet_joint_V
assert_pure_kernel singlet_joint_swap
assert_pure_kernel systemKet_as_clock
assert_pure_kernel productEigen_basis_joint
assert_pure_kernel productEigen_joint_flat
assert_pure_kernel sixthTurn_joint_affine
assert_pure_kernel clock_state_noise_identical
assert_pure_kernel sixthTurn_joint_positive

end

end PhysProof.Quantum.PageWoottersClockPOVM
