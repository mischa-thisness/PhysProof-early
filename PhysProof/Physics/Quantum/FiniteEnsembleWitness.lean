/- @dashboard
id: finite_ensemble_witness
label: Finite mixtures as density operators and fidelity measurements
domain: quantum_info
phase: 3
difficulty: medium
blocks: qd_density_witness_bridge
blockedBy: branching_state_cuts
desc: Constructs density mixtures and target POVMs with a direct matrix Born identity.
relevance: Connects overlap bounds to actual quantum states and an ideal observable.
ref: Bourennane et al. (2004), witness Eq.1 and Appendix
url: https://arxiv.org/html/quant-ph/0309043
-/
/- PLAIN
Different preparation lists can describe the same mixed state. We construct that
state and a yes-or-no test for a normalized target. Its yes probability is the
weighted squared overlap, derived from the matrix Born rule. A witness subtracts
that probability from a target-dependent ceiling.
confidence: 100
breaks: Local tomography settings, calibration and statistical errors need separate models.
-/
import PhysProof.Physics.Quantum.BranchingStateCuts
import QuantumInfo.Finite.POVM

/-!
Finite normalized mixtures and an explicit target-projector measurement.
The trace identity is proved here without `MState.pure_inner`, which is an
unproved declaration in the pinned dependency. No arbitrary measured density is
assumed to have a particular product decomposition.
-/

set_option autoImplicit false
set_option relaxedAutoImplicit false

open scoped BigOperators ComplexConjugate RealInnerProductSpace

namespace PhysProof.FiniteEnsembleWitness

variable {d : Type*} [Fintype d] [DecidableEq d]

/-- Preserve every coordinate of an existing unit Euclidean vector. -/
noncomputable def ket (v : EuclideanSpace ℂ d) (hv : ‖v‖ = 1) : Ket d where
  vec := v
  normalized' := by simp only [← EuclideanSpace.norm_sq_eq, hv, one_pow]

noncomputable def density (v : EuclideanSpace ℂ d) (hv : ‖v‖ = 1) : MState d :=
  MState.pure (ket v hv)

theorem density_matrix (v : EuclideanSpace ℂ d) (hv : ‖v‖ = 1) :
    (density v hv).M.mat = Matrix.vecMulVec (v : d → ℂ) (star (v : d → ℂ)) := by
  rfl

omit [DecidableEq d] in
/-- Direct matrix trace calculation, before specializing to normalized vectors. -/
theorem rankOne_trace (v w : EuclideanSpace ℂ d) :
    (Matrix.vecMulVec (v : d → ℂ) (star (v : d → ℂ)) *
      Matrix.vecMulVec (w : d → ℂ) (star (w : d → ℂ))).trace =
      inner ℂ v w * star (inner ℂ v w) := by
  rw [Matrix.vecMulVec_mul_vecMulVec, Matrix.trace_vecMulVec, dotProduct_smul]
  have h₁ : star (v : d → ℂ) ⬝ᵥ (w : d → ℂ) = inner ℂ v w := by
    simp [dotProduct, PiLp.inner_apply, mul_comm]
  have h₂ : (v : d → ℂ) ⬝ᵥ star (w : d → ℂ) = star (inner ℂ v w) := by
    simp [dotProduct, PiLp.inner_apply, mul_comm]
  rw [h₁, h₂]
  rfl

/-- The Hilbert--Schmidt Born overlap equals the squared amplitude overlap. -/
theorem density_inner (v w : EuclideanSpace ℂ d) (hv : ‖v‖ = 1) (hw : ‖w‖ = 1) :
    ⟪(density v hv).M, (density w hw).M⟫ = GHZFidelityWitness.pureFidelity v w := by
  rw [HermitianMat.inner_eq_re_trace, density_matrix, density_matrix, rankOne_trace]
  change (inner ℂ v w * star (inner ℂ v w)).re = ‖inner ℂ v w‖ ^ 2
  rw [Complex.star_def, Complex.mul_conj, Complex.ofReal_re, Complex.normSq_eq_norm_sq]

/-- The complement is positive because a normalized density is at most identity. -/
noncomputable def targetPOVM (v : EuclideanSpace ℂ d) (hv : ‖v‖ = 1) : POVM Bool d where
  mats b := if b then (density v hv).M else 1 - (density v hv).M
  nonneg b := by
    cases b
    · exact sub_nonneg.mpr (MState.le_one _)
    · exact (density v hv).nonneg
  normalized := by simp

/-- Actual positive normalized Born probability for an arbitrary mixed input. -/
noncomputable def acceptance (v : EuclideanSpace ℂ d) (hv : ‖v‖ = 1)
    (ρ : MState d) : ℝ := (targetPOVM v hv).measure ρ true

theorem acceptance_eq_inner (v : EuclideanSpace ℂ d) (hv : ‖v‖ = 1) (ρ : MState d) :
    acceptance v hv ρ = ⟪(density v hv).M, ρ.M⟫ := rfl

theorem acceptance_bounds (v : EuclideanSpace ℂ d) (hv : ‖v‖ = 1) (ρ : MState d) :
    0 ≤ acceptance v hv ρ ∧ acceptance v hv ρ ≤ 1 :=
  ⟨Prob.zero_le_coe, Prob.coe_le_one⟩

theorem acceptance_pure (v w : EuclideanSpace ℂ d) (hv : ‖v‖ = 1) (hw : ‖w‖ = 1) :
    acceptance v hv (density w hw) = GHZFidelityWitness.pureFidelity v w :=
  density_inner v w hv hw

theorem trace_sum {J : Type*} (s : Finset J) (A : J → HermitianMat d ℂ) :
    (∑ j ∈ s, A j).trace = ∑ j ∈ s, (A j).trace := by
  classical
  induction s using Finset.induction_on with
  | empty => simp
  | @insert j s hj ih => simp [Finset.sum_insert, hj, HermitianMat.trace_add, ih]

theorem inner_sum {J : Type*} (A : HermitianMat d ℂ) (s : Finset J)
    (B : J → HermitianMat d ℂ) : ⟪A, ∑ j ∈ s, B j⟫ = ∑ j ∈ s, ⟪A, B j⟫ := by
  classical
  induction s using Finset.induction_on with
  | empty => simp
  | @insert j s hj ih => simp [Finset.sum_insert, hj, HermitianMat.inner_add_right, ih]

/-- A genuine density operator, constructed from arbitrary finite normalized weights. -/
noncomputable def mixture {J : Type*} [Fintype J] (p : J → ℝ) (ρ : J → MState d)
    (hp : ∀ j, 0 ≤ p j) (hs : ∑ j, p j = 1) : MState d where
  M := ∑ j, p j • (ρ j).M
  nonneg := Finset.sum_nonneg (fun j _ => smul_nonneg (hp j) (ρ j).nonneg)
  tr := by simpa only [trace_sum, HermitianMat.trace_smul, MState.tr, mul_one] using hs

/-- Linearity follows at the actual Born measurement, not from a fidelity premise. -/
theorem acceptance_mixture {J : Type*} [Fintype J]
    (v : EuclideanSpace ℂ d) (hv : ‖v‖ = 1) (p : J → ℝ) (ρ : J → MState d)
    (hp : ∀ j, 0 ≤ p j) (hs : ∑ j, p j = 1) :
    acceptance v hv (mixture p ρ hp hs) = ∑ j, p j * acceptance v hv (ρ j) := by
  simp only [acceptance_eq_inner, mixture, inner_sum, HermitianMat.inner_smul_right]

theorem acceptance_ensemble {J : Type*} [Fintype J]
    (v : EuclideanSpace ℂ d) (hv : ‖v‖ = 1) (p : J → ℝ)
    (w : J → EuclideanSpace ℂ d) (hw : ∀ j, ‖w j‖ = 1)
    (hp : ∀ j, 0 ≤ p j) (hs : ∑ j, p j = 1) :
    acceptance v hv (mixture p (fun j => density (w j) (hw j)) hp hs) =
      GHZFidelityWitness.ensembleFidelity v p w := by
  simp only [acceptance_mixture, acceptance_pure, GHZFidelityWitness.ensembleFidelity]

/-- A target witness is Hermitian; it need not itself be a positive effect. -/
noncomputable def witness (v : EuclideanSpace ℂ d) (hv : ‖v‖ = 1) (c : ℝ) :
    HermitianMat d ℂ := c • 1 - (density v hv).M

theorem witness_expectation (v : EuclideanSpace ℂ d) (hv : ‖v‖ = 1)
    (c : ℝ) (ρ : MState d) :
    ⟪witness v hv c, ρ.M⟫ = c - acceptance v hv ρ := by
  rw [witness, HermitianMat.inner_sub_right, HermitianMat.inner_smul_left,
    HermitianMat.one_inner, ρ.tr, mul_one, acceptance_eq_inner]

open GHZBipartitionMap

/-- Every component has a physical nonempty proper cut, unit local factors,
and a nonnegative normalized weight. No overlap bound is a structure field. -/
structure CutEnsemble (n N : ℕ) where
  cut : Fin N → NontrivialCut n
  weight : Fin N → ℝ
  left : (j : Fin N) → LeftSpace (cut j).val
  right : (j : Fin N) → RightSpace (cut j).val
  nonneg : ∀ j, 0 ≤ weight j
  normalized : ∑ j, weight j = 1
  left_unit : ∀ j, ‖left j‖ = 1
  right_unit : ∀ j, ‖right j‖ = 1

noncomputable def CutEnsemble.vector {n N : ℕ} (E : CutEnsemble n N) (j : Fin N) :
    Register n := cutProduct (E.cut j).val (E.left j) (E.right j)

theorem CutEnsemble.vector_unit {n N : ℕ} (E : CutEnsemble n N) (j : Fin N) :
    ‖E.vector j‖ = 1 := cutProduct_norm _ _ _ (E.left_unit j) (E.right_unit j)

noncomputable def CutEnsemble.toDensity {n N : ℕ} (E : CutEnsemble n N) :
    MState (Fin n → Bool) :=
  mixture E.weight (fun j => density (E.vector j) (E.vector_unit j)) E.nonneg E.normalized

/-- Explicit finite product-mixture representability of a density operator.
No claim about an experimental reconstruction is built into this predicate. -/
def RepresentedBiseparable {n : ℕ} (ρ : MState (Fin n → Bool)) : Prop :=
  ∃ N, ∃ E : CutEnsemble n N, E.toDensity = ρ

theorem CutEnsemble.acceptance {n N : ℕ} (E : CutEnsemble n N)
    (v : Register n) (hv : ‖v‖ = 1) :
    acceptance v hv E.toDensity = GHZFidelityWitness.ensembleFidelity v E.weight E.vector :=
  acceptance_ensemble v hv E.weight E.vector E.vector_unit E.nonneg E.normalized

example (v : EuclideanSpace ℂ d) (hv : ‖v‖ = 1) :
    acceptance v hv (density v hv) = 1 := by
  simp [acceptance_pure, GHZFidelityWitness.pureFidelity, inner_self_eq_norm_sq_to_K, hv]

#check mixture
#check targetPOVM
#check RepresentedBiseparable
assert_pure_kernel rankOne_trace
assert_pure_kernel density_inner
assert_pure_kernel targetPOVM
assert_pure_kernel acceptance_bounds
assert_pure_kernel acceptance_pure
assert_pure_kernel mixture
assert_pure_kernel acceptance_mixture
assert_pure_kernel acceptance_ensemble
assert_pure_kernel witness_expectation
assert_pure_kernel CutEnsemble.vector_unit
assert_pure_kernel CutEnsemble.acceptance

end PhysProof.FiniteEnsembleWitness
