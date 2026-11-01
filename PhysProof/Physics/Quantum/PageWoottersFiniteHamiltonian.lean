/- @dashboard
id: page_wootters_finite_hamiltonian
label: Finite Hamiltonian relational dynamics
domain: quantum_info
phase: 10
difficulty: hard
blocks: page_wootters_conditioning_bridge
blockedBy: page_wootters_conditioning
desc: Derives conditional unitary evolution from an actual finite zero-energy constraint.
relevance: Distinguishes stationary states, nonzero generators, and positive Born events.
ref: Page and Wootters, Phys. Rev. D 27 (1983) 2885
url: https://doi.org/10.1103/PhysRevD.27.2885
-/

import Mathlib.Analysis.Normed.Algebra.MatrixExponential
import Mathlib.Analysis.SpecialFunctions.Exponential
import Mathlib.Analysis.InnerProductSpace.PiL2
import PhysProof.Physics.Quantum.PageWoottersConditioning

/-!
# Finite Hamiltonian Page--Wootters dynamics

The first index of a rectangular complex amplitude matrix labels a clock and
the second a system. The noninteracting constraint is
`HC * Ψ + Ψ * HS.transpose = 0`; the right factor is a transpose, not an adjoint.
The clock projection uses the conjugate bra. No positivity of either Hamiltonian
is assumed: opposite clock and system energies make the constraint nonvacuous.

This finite construction preserves the original opaque Wheeler--DeWitt interface.
An orbit of finite clock kets need not be orthogonal or a complete time POVM.
No ideal continuous clock, cosmological constraint, or infinite-dimensional result
is inferred. A zero constraint on a particular state does not make the total
Hamiltonian the zero operator and does not contradict Stone's theorem.
-/

set_option autoImplicit false
noncomputable section

namespace PhysProof.Quantum.PageWoottersFiniteHamiltonian

open Matrix Complex
open scoped Matrix.Norms.Operator

variable {C S : Type*} [Fintype C] [Fintype S] [DecidableEq C] [DecidableEq S]

/-- Actual bra projection of a bipartite amplitude matrix onto a clock ket. -/
def conditioned (Ψ : Matrix C S ℂ) (c : C → ℂ) : S → ℂ := star c ᵥ* Ψ

/-- Finite Hamiltonian evolution in units where Planck's constant is one. -/
def evolution (H : Matrix C C ℂ) (t : ℝ) : Matrix C C ℂ :=
  NormedSpace.exp ((-(t : ℂ) * Complex.I) • H)

/-- Exponential intertwining for genuinely rectangular matrices, obtained from
the convergent exponential series and the given generator intertwining. -/
theorem exp_intertwine (A : Matrix C C ℂ) (B : Matrix S S ℂ)
    (Ψ : Matrix C S ℂ) (h : A * Ψ = Ψ * B) :
    NormedSpace.exp A * Ψ = Ψ * NormedSpace.exp B := by
  have hp : ∀ k : ℕ, A ^ k * Ψ = Ψ * B ^ k := by
    intro k
    induction k with
    | zero => simp
    | succ k ih =>
        calc
          A ^ (k + 1) * Ψ = A * (A ^ k * Ψ) := by rw [pow_succ', Matrix.mul_assoc]
          _ = A * (Ψ * B ^ k) := by rw [ih]
          _ = (A * Ψ) * B ^ k := (Matrix.mul_assoc _ _ _).symm
          _ = (Ψ * B) * B ^ k := by rw [h]
          _ = Ψ * B ^ (k + 1) := by rw [Matrix.mul_assoc, ← pow_succ']
  have hL := (NormedSpace.exp_series_hasSum_exp' (𝕂 := ℂ) A).map
    (Matrix.addMonoidHomMulRight Ψ)
    (show Continuous (fun X : Matrix C C ℂ => X * Ψ) from
      continuous_id.matrix_mul continuous_const)
  have hR := (NormedSpace.exp_series_hasSum_exp' (𝕂 := ℂ) B).map
    (Matrix.addMonoidHomMulLeft Ψ)
    (show Continuous (fun Y : Matrix S S ℂ => Ψ * Y) from
      continuous_const.matrix_mul continuous_id)
  change HasSum (fun n : ℕ => ((Nat.factorial n : ℂ)⁻¹ • A ^ n) * Ψ)
    (NormedSpace.exp A * Ψ) at hL
  change HasSum (fun n : ℕ => Ψ * ((Nat.factorial n : ℂ)⁻¹ • B ^ n))
    (Ψ * NormedSpace.exp B) at hR
  simp only [Matrix.smul_mul, hp] at hL
  simp only [Matrix.mul_smul] at hR
  exact hL.unique hR

/-- Hermitian Hamiltonians produce actual unitary matrices. -/
theorem evolution_unitary (H : Matrix C C ℂ) (hH : H.IsHermitian) (t : ℝ) :
    (evolution H t)ᴴ * evolution H t = 1 ∧
      evolution H t * (evolution H t)ᴴ = 1 := by
  have hskew : (-(t : ℂ) * Complex.I) • H ∈ skewAdjoint (Matrix C C ℂ) := by
    rw [skewAdjoint.mem_iff]
    change (((-(t : ℂ) * Complex.I) • H)ᴴ) = -((-(t : ℂ) * Complex.I) • H)
    rw [Matrix.conjTranspose_smul, hH.eq]
    simp only [neg_mul, star_neg, star_mul', RCLike.star_def, conj_ofReal, conj_I,
      mul_neg, neg_neg, neg_smul]
  have hX : ((-(t : ℂ) * Complex.I) • H)ᴴ = -((-(t : ℂ) * Complex.I) • H) :=
    skewAdjoint.mem_iff.mp hskew
  have hc : Commute ((-(t : ℂ) * Complex.I) • H) ((-(t : ℂ) * Complex.I) • H) :=
    Commute.refl _
  unfold evolution
  rw [← Matrix.exp_conjTranspose, hX, ← Matrix.exp_add_of_commute _ _ hc.neg_left,
    ← Matrix.exp_add_of_commute _ _ hc.neg_right, neg_add_cancel, add_neg_cancel,
    NormedSpace.exp_zero]
  exact ⟨rfl, rfl⟩

/-- The clock bra changes the exponential sign before the constraint transfers
it to the system ket. System Hermiticity is not needed for this algebraic identity. -/
theorem clock_intertwine (HC : Matrix C C ℂ) (HS : Matrix S S ℂ)
    (Ψ : Matrix C S ℂ) (hHC : HC.IsHermitian)
    (hconstraint : HC * Ψ + Ψ * HS.transpose = 0) (t : ℝ) :
    (evolution HC t)ᴴ * Ψ = Ψ * (evolution HS t).transpose := by
  have he : HC * Ψ = -(Ψ * HS.transpose) := eq_neg_of_add_eq_zero_left hconstraint
  have hi : (((t : ℂ) * Complex.I) • HC) * Ψ =
      Ψ * ((-(t : ℂ) * Complex.I) • HS.transpose) := by
    simpa only [Matrix.smul_mul, Matrix.mul_smul, neg_mul, neg_smul, smul_neg, Matrix.mul_neg] using
      congrArg (fun X : Matrix C S ℂ => ((t : ℂ) * Complex.I) • X) he
  have hs : (((-(t : ℂ) * Complex.I) • HC)ᴴ) =
      ((t : ℂ) * Complex.I) • HC := by
    rw [Matrix.conjTranspose_smul, hHC.eq]
    simp
  calc
    (evolution HC t)ᴴ * Ψ = NormedSpace.exp (((t : ℂ) * Complex.I) • HC) * Ψ := by
      rw [evolution, ← Matrix.exp_conjTranspose, hs]
    _ = Ψ * NormedSpace.exp ((-(t : ℂ) * Complex.I) • HS.transpose) :=
      exp_intertwine _ _ Ψ hi
    _ = Ψ * (evolution HS t).transpose := by
      rw [← Matrix.transpose_smul, Matrix.exp_transpose]
      rfl

/-- Actual joint stationarity under the two local evolutions. This is a theorem
about the constrained state, not an assertion that its total generator is zero. -/
theorem constraint_implies_stationary (HC : Matrix C C ℂ) (HS : Matrix S S ℂ)
    (Ψ : Matrix C S ℂ) (hHC : HC.IsHermitian)
    (hconstraint : HC * Ψ + Ψ * HS.transpose = 0) (t : ℝ) :
    evolution HC t * Ψ * (evolution HS t).transpose = Ψ := by
  rw [Matrix.mul_assoc, ← clock_intertwine HC HS Ψ hHC hconstraint t,
    ← Matrix.mul_assoc, (evolution_unitary HC hHC t).2, Matrix.one_mul]

/-- The conditional system vector follows its own Hamiltonian, derived from
an actual noninteracting zero-energy constraint and the conjugate clock bra. -/
theorem conditioned_evolves (HC : Matrix C C ℂ) (HS : Matrix S S ℂ)
    (Ψ : Matrix C S ℂ) (hHC : HC.IsHermitian)
    (hconstraint : HC * Ψ + Ψ * HS.transpose = 0) (c₀ : C → ℂ) (t : ℝ) :
    conditioned Ψ (evolution HC t *ᵥ c₀) = evolution HS t *ᵥ conditioned Ψ c₀ := by
  unfold conditioned
  rw [Matrix.star_mulVec, Matrix.vecMul_vecMul,
    clock_intertwine HC HS Ψ hHC hconstraint t,
    ← Matrix.vecMul_vecMul, Matrix.vecMul_transpose]

/-- Squared Hilbert norm of a finite ket, with no normalization stipulated. -/
def ketMass (x : C → ℂ) : ℝ := ∑ i, Complex.normSq (x i)

/-- Born mass of the actual clock projection. -/
def clockMass (Ψ : Matrix C S ℂ) (c : C → ℂ) : ℝ := ketMass (conditioned Ψ c)

omit [DecidableEq C] in
lemma ketMass_nonneg (x : C → ℂ) : 0 ≤ ketMass x :=
  Finset.sum_nonneg fun i _ => Complex.normSq_nonneg (x i)

omit [DecidableEq C] in
lemma ketMass_cast (x : C → ℂ) : (ketMass x : ℂ) = star x ⬝ᵥ x := by
  simp only [ketMass, Complex.ofReal_sum, Complex.normSq_eq_conj_mul_self,
    dotProduct, Pi.star_apply, Complex.star_def]

/-- A unitary matrix preserves the actual sum of Born weights. -/
theorem ketMass_mulVec (U : Matrix C C ℂ) (hU : Uᴴ * U = 1) (x : C → ℂ) :
    ketMass (U *ᵥ x) = ketMass x := by
  apply Complex.ofReal_injective
  rw [ketMass_cast, ketMass_cast, Matrix.star_mulVec, Matrix.dotProduct_mulVec,
    Matrix.vecMul_vecMul, hU, Matrix.vecMul_one]

omit [DecidableEq S] in
/-- The probability of the moving clock event is constant along its orbit. -/
theorem clockMass_constant (HC : Matrix C C ℂ) (HS : Matrix S S ℂ)
    (Ψ : Matrix C S ℂ) (hHC : HC.IsHermitian) (hHS : HS.IsHermitian)
    (hconstraint : HC * Ψ + Ψ * HS.transpose = 0) (c₀ : C → ℂ) (t : ℝ) :
    clockMass Ψ (evolution HC t *ᵥ c₀) = clockMass Ψ c₀ := by
  classical
  unfold clockMass
  rw [conditioned_evolves HC HS Ψ hHC hconstraint c₀ t]
  exact ketMass_mulVec _ (evolution_unitary HS hHS t).1 _

omit [DecidableEq C] in
/-- A zero Born mass means that the actual finite vector is zero. -/
theorem ketMass_eq_zero_iff (x : C → ℂ) : ketMass x = 0 ↔ x = 0 := by
  constructor
  · intro h
    ext i
    exact Complex.normSq_eq_zero.mp
      ((Finset.sum_eq_zero_iff_of_nonneg (fun j _ => Complex.normSq_nonneg (x j))).mp h i
        (Finset.mem_univ i))
  · rintro rfl
    simp [ketMass]

omit [DecidableEq S] in
/-- A zero-probability clock event stays zero; it does not define a normalized
conditional state by dividing through a totalized zero denominator. -/
theorem conditioned_zero_of_clockMass_zero (HC : Matrix C C ℂ) (HS : Matrix S S ℂ)
    (Ψ : Matrix C S ℂ) (hHC : HC.IsHermitian)
    (hconstraint : HC * Ψ + Ψ * HS.transpose = 0) (c₀ : C → ℂ)
    (hzero : clockMass Ψ c₀ = 0) (t : ℝ) :
    conditioned Ψ (evolution HC t *ᵥ c₀) = 0 := by
  classical
  rw [conditioned_evolves HC HS Ψ hHC hconstraint c₀ t]
  have hz : conditioned Ψ c₀ = 0 := (ketMass_eq_zero_iff _).mp hzero
  rw [hz, Matrix.mulVec_zero]


/-- Real-parameter Schrödinger derivative of the actual matrix-exponential orbit. -/
theorem evolution_mulVec_hasDerivAt (H : Matrix C C ℂ) (x : C → ℂ) (t : ℝ) :
    HasDerivAt (fun u : ℝ => evolution H u *ᵥ x)
      ((-Complex.I) • (H *ᵥ (evolution H t *ᵥ x))) t := by
  let K : Matrix C C ℂ := (-Complex.I) • H
  have he (u : ℝ) : evolution H u = NormedSpace.exp (u • K) := by
    unfold evolution
    congr 1
    ext i j
    change (-(u : ℂ) * Complex.I) * H i j = (u : ℂ) * ((-Complex.I) * H i j)
    ring
  let L : Matrix C C ℂ →L[ℝ] (C → ℂ) :=
    LinearMap.toContinuousLinearMap ((Matrix.mulVecBilin ℝ ℝ).flip x)
  have hd := L.hasFDerivAt.comp_hasDerivAt t
    (hasDerivAt_exp_smul_const' (𝕂 := ℝ) K t)
  change HasDerivAt (fun u : ℝ => NormedSpace.exp (u • K) *ᵥ x)
    ((K * NormedSpace.exp (t • K)) *ᵥ x) t at hd
  simpa only [← he, K, Matrix.smul_mul, Matrix.smul_mulVec, Matrix.mulVec_mulVec] using hd

omit [DecidableEq S] in
/-- Conditioning obeys Schrödinger's equation, with the bra sign earned above. -/
theorem conditioned_hasDerivAt (HC : Matrix C C ℂ) (HS : Matrix S S ℂ)
    (Ψ : Matrix C S ℂ) (hHC : HC.IsHermitian)
    (hconstraint : HC * Ψ + Ψ * HS.transpose = 0) (c₀ : C → ℂ) (t : ℝ) :
    HasDerivAt (fun u : ℝ => conditioned Ψ (evolution HC u *ᵥ c₀))
      ((-Complex.I) • (HS *ᵥ conditioned Ψ (evolution HC t *ᵥ c₀))) t := by
  classical
  simp only [conditioned_evolves HC HS Ψ hHC hconstraint]
  exact evolution_mulVec_hasDerivAt HS (conditioned Ψ c₀) t

omit [DecidableEq C] in
lemma ketMass_smul (z : ℂ) (x : C → ℂ) :
    ketMass (z • x) = Complex.normSq z * ketMass x := by
  simp only [ketMass, Pi.smul_apply, smul_eq_mul, Complex.normSq_mul, Finset.mul_sum]

/-- Totalized formula; its physical normalized-state claim requires positive Born mass. -/
def normalizedConditioned (Ψ : Matrix C S ℂ) (c : C → ℂ) : S → ℂ :=
  ((Real.sqrt (clockMass Ψ c))⁻¹ : ℝ) • conditioned Ψ c

omit [DecidableEq C] [DecidableEq S] in
/-- Positive Born mass earns normalization; zero events are not covered by this statement. -/
theorem normalizedConditioned_mass (Ψ : Matrix C S ℂ) (c : C → ℂ)
    (hp : 0 < clockMass Ψ c) : ketMass (normalizedConditioned Ψ c) = 1 := by
  have hs : Real.sqrt (clockMass Ψ c) ≠ 0 := ne_of_gt (Real.sqrt_pos.2 hp)
  change ketMass (((((Real.sqrt (clockMass Ψ c))⁻¹ : ℝ) : ℂ)) • conditioned Ψ c) = 1
  rw [ketMass_smul, Complex.normSq_ofReal]
  change (Real.sqrt (clockMass Ψ c))⁻¹ * (Real.sqrt (clockMass Ψ c))⁻¹ * clockMass Ψ c = 1
  calc
    _ = (Real.sqrt (clockMass Ψ c))⁻¹ * (Real.sqrt (clockMass Ψ c))⁻¹ *
        (Real.sqrt (clockMass Ψ c) * Real.sqrt (clockMass Ψ c)) := by
      rw [Real.mul_self_sqrt (le_of_lt hp)]
    _ = 1 := by field_simp

omit [DecidableEq C] [DecidableEq S] in
/-- The totalized formula is exactly zero at zero-probability events. -/
theorem normalizedConditioned_zero (Ψ : Matrix C S ℂ) (c : C → ℂ)
    (hz : clockMass Ψ c = 0) : normalizedConditioned Ψ c = 0 := by
  ext j
  simp [normalizedConditioned, hz]

/-- Actual normalized conditional evolution on every positive clock event. -/
theorem normalizedConditioned_evolves (HC : Matrix C C ℂ) (HS : Matrix S S ℂ)
    (Ψ : Matrix C S ℂ) (hHC : HC.IsHermitian) (hHS : HS.IsHermitian)
    (hconstraint : HC * Ψ + Ψ * HS.transpose = 0) (c₀ : C → ℂ) (t : ℝ) :
    normalizedConditioned Ψ (evolution HC t *ᵥ c₀) =
      evolution HS t *ᵥ normalizedConditioned Ψ c₀ := by
  rw [normalizedConditioned, clockMass_constant HC HS Ψ hHC hHS hconstraint,
    conditioned_evolves HC HS Ψ hHC hconstraint]
  exact (Matrix.mulVec_smul _ _ _).symm

/-- Total Born weight of the rectangular joint pure state. -/
def jointMass (Ψ : Matrix C S ℂ) : ℝ := ∑ i, ∑ j, Complex.normSq (Ψ i j)

omit [DecidableEq C] [DecidableEq S] in
/-- Cauchy--Schwarz bounds the actual clock-event mass, including null events. -/
theorem clockMass_le (Ψ : Matrix C S ℂ) (c : C → ℂ) :
    clockMass Ψ c ≤ ketMass c * jointMass Ψ := by
  have hc (j : S) : Complex.normSq (conditioned Ψ c j) ≤
      ketMass c * ∑ i, Complex.normSq (Ψ i j) := by
    let x : EuclideanSpace ℂ C := WithLp.toLp 2 c
    let y : EuclideanSpace ℂ C := WithLp.toLp 2 (fun i => Ψ i j)
    have h := pow_le_pow_left₀ (norm_nonneg _)
      (norm_inner_le_norm (𝕜 := ℂ) x y) 2
    simpa [x, y, EuclideanSpace.inner_toLp_toLp, EuclideanSpace.norm_sq_eq,
      dotProduct, Pi.star_apply, Complex.star_def, mul_pow,
      ← Complex.normSq_eq_norm_sq, ketMass, conditioned, Matrix.vecMul, mul_comm] using h
  calc
    clockMass Ψ c ≤ ∑ j, ketMass c * ∑ i, Complex.normSq (Ψ i j) :=
      Finset.sum_le_sum fun j _ => hc j
    _ = ketMass c * jointMass Ψ := by rw [← Finset.mul_sum, Finset.sum_comm]; rfl

omit [DecidableEq C] [DecidableEq S] in
/-- Normalized joint and clock kets give an actual probability in `[0,1]`. -/
theorem clockMass_probability (Ψ : Matrix C S ℂ) (c : C → ℂ)
    (hΨ : jointMass Ψ = 1) (hc : ketMass c = 1) :
    0 ≤ clockMass Ψ c ∧ clockMass Ψ c ≤ 1 := by
  exact ⟨ketMass_nonneg _, by simpa [hΨ, hc] using clockMass_le Ψ c⟩

omit [DecidableEq S] in
/-- The normalized conditional vector satisfies the same real Schrödinger ODE.
Together with `normalizedConditioned_mass`, this applies to physical positive events. -/
theorem normalizedConditioned_hasDerivAt (HC : Matrix C C ℂ) (HS : Matrix S S ℂ)
    (Ψ : Matrix C S ℂ) (hHC : HC.IsHermitian) (hHS : HS.IsHermitian)
    (hconstraint : HC * Ψ + Ψ * HS.transpose = 0) (c₀ : C → ℂ) (t : ℝ) :
    HasDerivAt (fun u : ℝ => normalizedConditioned Ψ (evolution HC u *ᵥ c₀))
      ((-Complex.I) • (HS *ᵥ normalizedConditioned Ψ (evolution HC t *ᵥ c₀))) t := by
  classical
  simp only [normalizedConditioned_evolves HC HS Ψ hHC hHS hconstraint]
  exact evolution_mulVec_hasDerivAt HS (normalizedConditioned Ψ c₀) t

/-- Concrete singular rectangular example: three clock levels and two system levels. -/
def exampleClockH : Matrix (Fin 3) (Fin 3) ℂ := diagonal ![-1, 1, 0]
def exampleSystemH : Matrix (Fin 2) (Fin 2) ℂ := diagonal ![1, -1]
def exampleState : Matrix (Fin 3) (Fin 2) ℂ :=
  !![(PageWoottersConditioning.r : ℂ), 0; 0, (PageWoottersConditioning.r : ℂ); 0, 0]
def exampleClock : Fin 3 → ℂ :=
  ![(PageWoottersConditioning.r : ℂ), (PageWoottersConditioning.r : ℂ), 0]
def plusKet : Fin 2 → ℂ :=
  ![(PageWoottersConditioning.r : ℂ), (PageWoottersConditioning.r : ℂ)]
def minusKet : Fin 2 → ℂ :=
  ![(PageWoottersConditioning.r : ℂ), -(PageWoottersConditioning.r : ℂ)]

/-- Both generators are genuine Hermitian matrices. -/
theorem example_hermitian : exampleClockH.IsHermitian ∧ exampleSystemH.IsHermitian := by
  constructor
  · apply Matrix.isHermitian_diagonal_iff.mpr
    intro i
    fin_cases i <;> simp [isSelfAdjoint_iff]
  · apply Matrix.isHermitian_diagonal_iff.mpr
    intro i
    fin_cases i <;> simp [isSelfAdjoint_iff]

/-- Actual nonzero joint state is annihilated by the total Hamiltonian. -/
theorem example_constraint :
    exampleClockH * exampleState + exampleState * exampleSystemH.transpose = 0 := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [exampleClockH, exampleSystemH, exampleState, Matrix.diagonal_transpose,
      Matrix.vecMul, dotProduct, Fin.sum_univ_two]

/-- The joint state and all tested preparation/readout kets are normalized. -/
theorem example_normalized : jointMass exampleState = 1 ∧ ketMass exampleClock = 1 ∧
    ketMass plusKet = 1 ∧ ketMass minusKet = 1 := by
  have hr := PageWoottersConditioning.r_sq
  simp [jointMass, ketMass, exampleState, exampleClock, plusKet, minusKet,
    Fin.sum_univ_succ, Complex.normSq_ofReal, Complex.normSq_neg]
  nlinarith

/-- A nonzero two-by-two minor proves actual pure-state nonfactorization. -/
theorem example_entangled : ¬ ∃ a : Fin 3 → ℂ, ∃ b : Fin 2 → ℂ,
    exampleState = Matrix.vecMulVec a b := by
  have hm : exampleState 0 0 * exampleState 1 1 -
      exampleState 0 1 * exampleState 1 0 = (1 / 2 : ℂ) := by
    simpa [exampleState, pow_two] using PageWoottersConditioning.r_complex_sq
  rintro ⟨a, b, h⟩
  have hz : exampleState 0 0 * exampleState 1 1 -
      exampleState 0 1 * exampleState 1 0 = 0 := by
    rw [h]
    change (a 0 * b 0) * (a 1 * b 1) - (a 0 * b 1) * (a 1 * b 0) = 0
    ring
  rw [hm] at hz
  norm_num at hz

/-- The total generator is nonzero as an operator on rectangular amplitudes. -/
theorem example_total_generator_nonzero :
    (fun X : Matrix (Fin 3) (Fin 2) ℂ =>
      exampleClockH * X + X * exampleSystemH.transpose) ≠ 0 := by
  intro h
  have he := congrArg (fun f => f (!![0, 0; 0, 0; 1, 0] : Matrix (Fin 3) (Fin 2) ℂ) 2 0) h
  norm_num [exampleClockH, exampleSystemH, Matrix.diagonal_transpose,
    Matrix.vecMul, dotProduct, Fin.sum_univ_succ] at he

/-- Initial conditioning has probability one half, with no normalized-state premise. -/
theorem example_conditioned_zero : conditioned exampleState exampleClock = ![1/2, 1/2] := by
  ext j
  fin_cases j <;>
    simpa [conditioned, exampleState, exampleClock, Matrix.vecMul, dotProduct,
      Fin.sum_univ_succ, pow_two] using PageWoottersConditioning.r_complex_sq

theorem example_clockMass (t : ℝ) :
    clockMass exampleState (evolution exampleClockH t *ᵥ exampleClock) = 1 / 2 := by
  rw [clockMass_constant _ _ _ example_hermitian.1 example_hermitian.2 example_constraint]
  norm_num [clockMass, example_conditioned_zero, ketMass, Fin.sum_univ_two]

/-- Exponential of the actual diagonal system Hamiltonian, with its signed phases. -/
theorem example_system_evolution (t : ℝ) :
    evolution exampleSystemH t =
      diagonal ![Complex.exp (-(t : ℂ) * Complex.I), Complex.exp ((t : ℂ) * Complex.I)] := by
  unfold evolution exampleSystemH
  rw [← Matrix.diagonal_smul, Matrix.exp_diagonal, Pi.exp_def]
  congr 1
  ext j
  fin_cases j <;> simp [← Complex.exp_eq_exp_ℂ]

/-- The conditioned state has changing relative phases, not merely a global phase. -/
theorem example_conditioned (t : ℝ) :
    conditioned exampleState (evolution exampleClockH t *ᵥ exampleClock) =
      ![Complex.exp (-(t : ℂ) * Complex.I) / 2,
        Complex.exp ((t : ℂ) * Complex.I) / 2] := by
  rw [conditioned_evolves _ _ _ example_hermitian.1 example_constraint,
    example_conditioned_zero, example_system_evolution]
  ext j
  fin_cases j <;> simp [Matrix.mulVec, dotProduct, Fin.sum_univ_two, div_eq_mul_inv]

/-- Conditional probability of a normalized system readout on the actual moving clock event.
The general definition is totalized; the example's denominator is proved strictly positive. -/
def readoutProb (Ψ : Matrix C S ℂ) (c : C → ℂ) (v : S → ℂ) : ℝ :=
  Complex.normSq (star v ⬝ᵥ conditioned Ψ c) / clockMass Ψ c

/-- Actual plus/minus Born probabilities demonstrate nontrivial relational dynamics. -/
theorem example_readout (t : ℝ) :
    readoutProb exampleState (evolution exampleClockH t *ᵥ exampleClock) plusKet =
      Real.cos t ^ 2 ∧
    readoutProb exampleState (evolution exampleClockH t *ᵥ exampleClock) minusKet =
      Real.sin t ^ 2 := by
  have hp : star plusKet ⬝ᵥ
      conditioned exampleState (evolution exampleClockH t *ᵥ exampleClock) =
      (PageWoottersConditioning.r : ℂ) * (Real.cos t : ℂ) := by
    rw [example_conditioned]
    simp only [plusKet, dotProduct, Fin.sum_univ_two, Pi.star_apply, Complex.star_def,
      Matrix.cons_val_zero, Matrix.cons_val_one, Complex.conj_ofReal]
    rw [show -(t : ℂ) * Complex.I = ((-t : ℝ) : ℂ) * Complex.I by simp,
      Complex.exp_ofReal_mul_I, Complex.exp_ofReal_mul_I]
    simp only [Real.cos_neg, Real.sin_neg, Complex.ofReal_neg]
    ring
  have hm : star minusKet ⬝ᵥ
      conditioned exampleState (evolution exampleClockH t *ᵥ exampleClock) =
      -(PageWoottersConditioning.r : ℂ) * (Real.sin t : ℂ) * Complex.I := by
    rw [example_conditioned]
    simp only [minusKet, dotProduct, Fin.sum_univ_two, Pi.star_apply, Complex.star_def,
      Matrix.cons_val_zero, Matrix.cons_val_one, Complex.conj_ofReal,
      map_neg]
    rw [show -(t : ℂ) * Complex.I = ((-t : ℝ) : ℂ) * Complex.I by simp,
      Complex.exp_ofReal_mul_I, Complex.exp_ofReal_mul_I]
    simp only [Real.cos_neg, Real.sin_neg, Complex.ofReal_neg]
    ring
  have hr := PageWoottersConditioning.r_sq
  constructor <;>
    simp only [readoutProb, example_clockMass, hp, hm, Complex.normSq_mul,
      Complex.normSq_neg, Complex.normSq_I, Complex.normSq_ofReal] <;> nlinarith

/-- The plus readout changes from certainty to impossibility at two actual clock times. -/
theorem example_changing_observable :
    readoutProb exampleState (evolution exampleClockH 0 *ᵥ exampleClock) plusKet = 1 ∧
    readoutProb exampleState (evolution exampleClockH (Real.pi / 2) *ᵥ exampleClock)
      plusKet = 0 := by
  constructor
  · simpa using (example_readout 0).1
  · simpa using (example_readout (Real.pi / 2)).1

/-- A normalized third clock level has probability zero and no normalized conditional state. -/
theorem example_null_event (t : ℝ) :
    ketMass (![0, 0, 1] : Fin 3 → ℂ) = 1 ∧
    clockMass exampleState (evolution exampleClockH t *ᵥ ![0, 0, 1]) = 0 ∧
    normalizedConditioned exampleState (evolution exampleClockH t *ᵥ ![0, 0, 1]) = 0 := by
  have hz : clockMass exampleState (![0, 0, 1] : Fin 3 → ℂ) = 0 := by
    simp [clockMass, conditioned, exampleState, ketMass, Matrix.vecMul, dotProduct,
      Fin.sum_univ_succ]
  have ht := clockMass_constant _ _ _ example_hermitian.1 example_hermitian.2
    example_constraint (![0, 0, 1] : Fin 3 → ℂ) t
  rw [hz] at ht
  exact ⟨by simp [ketMass, Fin.sum_univ_succ], ht, normalizedConditioned_zero _ _ ht⟩

omit [Fintype S] [DecidableEq S] in
/-- Zero Hamiltonians give a static conditional ket. This definitional boundary check
unfolds `evolution` and uses `exp 0 = 1`; it is not a nonzero-generator dynamics proof. -/
theorem zero_generators_static (Ψ : Matrix C S ℂ) (c : C → ℂ) (t : ℝ) :
    conditioned Ψ (evolution (0 : Matrix C C ℂ) t *ᵥ c) = conditioned Ψ c := by
  simp [evolution]

/-- A stationary normalized product in the same nonzero Hamiltonians. -/
def productState : Matrix (Fin 3) (Fin 2) ℂ := !![1, 0; 0, 0; 0, 0]

theorem product_constraint :
    exampleClockH * productState + productState * exampleSystemH.transpose = 0 := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [exampleClockH, exampleSystemH, productState, Matrix.diagonal_transpose,
      Matrix.vecMul, dotProduct, Fin.sum_univ_two]

/-- This product's conditional ket acquires only a global phase. -/
theorem product_conditioned (t : ℝ) :
    conditioned productState (evolution exampleClockH t *ᵥ ![1, 0, 0]) =
      Complex.exp (-(t : ℂ) * Complex.I) • (![1, 0] : Fin 2 → ℂ) := by
  rw [conditioned_evolves _ _ _ example_hermitian.1 product_constraint,
    example_system_evolution]
  ext j
  fin_cases j <;>
    simp [conditioned, productState, Matrix.vecMul, Matrix.mulVec, dotProduct,
      Fin.sum_univ_succ]

/-- Normalized product, positive clock probability, and static system readout. -/
theorem product_static_readout (t : ℝ) :
    jointMass productState = 1 ∧
    clockMass productState (evolution exampleClockH t *ᵥ ![1, 0, 0]) = 1 ∧
    readoutProb productState (evolution exampleClockH t *ᵥ ![1, 0, 0]) ![1, 0] = 1 := by
  have hn : Complex.normSq (Complex.exp (-(t : ℂ) * Complex.I)) = 1 := by
    rw [Complex.normSq_eq_norm_sq, Complex.norm_exp]
    simp
  have hm : clockMass productState (evolution exampleClockH t *ᵥ ![1, 0, 0]) = 1 := by
    rw [clockMass, product_conditioned, ketMass_smul, hn]
    simp [ketMass, Fin.sum_univ_two]
  refine ⟨by simp [jointMass, productState, Fin.sum_univ_succ], hm, ?_⟩
  simpa [readoutProb, hm, product_conditioned, dotProduct, Fin.sum_univ_two] using hn

/-- Dropping the actual constraint gives a normalized positive-event countercontrol:
a static clock cannot create the nonzero system Schrödinger derivative. -/
theorem constraint_is_needed :
    ¬ HasDerivAt
      (fun t : ℝ => conditioned productState (evolution (0 : Matrix (Fin 3) (Fin 3) ℂ) t
        *ᵥ ![1, 0, 0]))
      ((-Complex.I) • (exampleSystemH *ᵥ conditioned productState ![1, 0, 0])) 0 := by
  intro hd
  have hc : HasDerivAt
      (fun t : ℝ => conditioned productState (evolution (0 : Matrix (Fin 3) (Fin 3) ℂ) t
        *ᵥ ![1, 0, 0])) 0 0 := by
    simpa only [zero_generators_static] using
      (hasDerivAt_const (0 : ℝ) (conditioned productState (![1, 0, 0] : Fin 3 → ℂ)))
  have hz := congrArg (fun x : Fin 2 → ℂ => x 0) (hd.unique hc)
  norm_num [conditioned, productState, exampleSystemH, Matrix.vecMul, Matrix.mulVec,
    dotProduct, Fin.sum_univ_succ] at hz
  change star (1 : ℂ) = 0 at hz
  norm_num at hz

/-- A normalized product superposition, used only to test the missing constraint. -/
def unconstrainedState : Matrix (Fin 3) (Fin 2) ℂ :=
  !![(PageWoottersConditioning.r : ℂ), (PageWoottersConditioning.r : ℂ); 0, 0; 0, 0]

/-- Here the actual clock is static and has probability one, but the proposed
system evolution changes the plus probability to zero. Thus dropping the
constraint can fail at the observable level, not just at the vector phase. -/
theorem constraint_needed_for_readout :
    jointMass unconstrainedState = 1 ∧
    clockMass unconstrainedState (![1, 0, 0] : Fin 3 → ℂ) = 1 ∧
    readoutProb unconstrainedState
      (evolution (0 : Matrix (Fin 3) (Fin 3) ℂ) (Real.pi / 2) *ᵥ ![1, 0, 0]) plusKet = 1 ∧
    Complex.normSq (star plusKet ⬝ᵥ (evolution exampleSystemH (Real.pi / 2) *ᵥ plusKet)) = 0 := by
  have hc : conditioned unconstrainedState (![1, 0, 0] : Fin 3 → ℂ) = plusKet := by
    ext j
    fin_cases j <;> simp [conditioned, unconstrainedState, plusKet, Matrix.vecMul,
      dotProduct, Fin.sum_univ_succ]
  have hm : clockMass unconstrainedState (![1, 0, 0] : Fin 3 → ℂ) = 1 := by
    rw [clockMass, hc]
    exact example_normalized.2.2.1
  have hj : jointMass unconstrainedState = 1 := by
    have hr := PageWoottersConditioning.r_sq
    simp [jointMass, unconstrainedState, Fin.sum_univ_succ, Complex.normSq_ofReal]
    nlinarith
  have hp : readoutProb unconstrainedState
      (evolution (0 : Matrix (Fin 3) (Fin 3) ℂ) (Real.pi / 2) *ᵥ ![1, 0, 0]) plusKet = 1 := by
    have hself : star plusKet ⬝ᵥ plusKet = 1 := by
      rw [← ketMass_cast, example_normalized.2.2.1]
      norm_num
    simp only [readoutProb, evolution, smul_zero, NormedSpace.exp_zero, Matrix.one_mulVec,
      hc, hm, hself, Complex.normSq_one, div_one]
  refine ⟨hj, hm, hp, ?_⟩
  have ep : Complex.exp (((Real.pi / 2 : ℝ) : ℂ) * Complex.I) = Complex.I := by
    rw [Complex.exp_ofReal_mul_I]
    simp
  have em : Complex.exp (-((Real.pi / 2 : ℝ) : ℂ) * Complex.I) = -Complex.I := by
    rw [show -((Real.pi / 2 : ℝ) : ℂ) * Complex.I =
      ((-(Real.pi / 2) : ℝ) : ℂ) * Complex.I by simp, Complex.exp_ofReal_mul_I]
    simp
  have hz : star plusKet ⬝ᵥ (evolution exampleSystemH (Real.pi / 2) *ᵥ plusKet) = 0 := by
    rw [example_system_evolution, ep, em]
    simp only [plusKet, dotProduct, Fin.sum_univ_two, Pi.star_apply, Complex.star_def,
      Matrix.cons_val_zero, Matrix.cons_val_one, Complex.conj_ofReal, Matrix.mulVec_diagonal]
    ring
  rw [hz, Complex.normSq_zero]

#check conditioned
#check evolution
assert_pure_kernel conditioned
assert_pure_kernel evolution
assert_pure_kernel exp_intertwine
assert_pure_kernel evolution_unitary
assert_pure_kernel clock_intertwine
assert_pure_kernel constraint_implies_stationary
assert_pure_kernel conditioned_evolves
assert_pure_kernel ketMass
assert_pure_kernel clockMass
assert_pure_kernel ketMass_nonneg
assert_pure_kernel ketMass_cast
assert_pure_kernel ketMass_mulVec
assert_pure_kernel clockMass_constant
assert_pure_kernel ketMass_eq_zero_iff
assert_pure_kernel conditioned_zero_of_clockMass_zero
assert_pure_kernel evolution_mulVec_hasDerivAt
assert_pure_kernel conditioned_hasDerivAt
assert_pure_kernel ketMass_smul
assert_pure_kernel normalizedConditioned
assert_pure_kernel normalizedConditioned_mass
assert_pure_kernel normalizedConditioned_zero
assert_pure_kernel normalizedConditioned_evolves
assert_pure_kernel jointMass
assert_pure_kernel clockMass_le
assert_pure_kernel clockMass_probability
assert_pure_kernel normalizedConditioned_hasDerivAt
assert_pure_kernel exampleClockH
assert_pure_kernel exampleSystemH
assert_pure_kernel exampleState
assert_pure_kernel exampleClock
assert_pure_kernel plusKet
assert_pure_kernel minusKet
assert_pure_kernel example_hermitian
assert_pure_kernel example_constraint
assert_pure_kernel example_normalized
assert_pure_kernel example_entangled
assert_pure_kernel example_total_generator_nonzero
assert_pure_kernel example_conditioned_zero
assert_pure_kernel example_clockMass
assert_pure_kernel example_system_evolution
assert_pure_kernel example_conditioned
assert_pure_kernel readoutProb
assert_pure_kernel example_readout
assert_pure_kernel example_changing_observable
assert_pure_kernel example_null_event
assert_pure_kernel zero_generators_static
assert_pure_kernel productState
assert_pure_kernel product_constraint
assert_pure_kernel product_conditioned
assert_pure_kernel product_static_readout
assert_pure_kernel constraint_is_needed
assert_pure_kernel unconstrainedState
assert_pure_kernel constraint_needed_for_readout
#print axioms constraint_needed_for_readout
#print axioms exp_intertwine
#print axioms conditioned_evolves
#print axioms conditioned_hasDerivAt
#print axioms normalizedConditioned_mass
#print axioms clockMass_probability
#print axioms example_entangled
#print axioms example_readout
#print axioms product_static_readout
#print axioms constraint_is_needed
#print axioms example_null_event
#print axioms clockMass_constant
#print axioms conditioned_zero_of_clockMass_zero

end PhysProof.Quantum.PageWoottersFiniteHamiltonian
