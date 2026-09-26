/- @dashboard
id: qd_diagonal_energy
label: Diagonal Energy (Expectation of a Real-Diagonal Hamiltonian)
phase: 9
difficulty: easy
blocks: qd_region_capacity
blockedBy: qd_diagonal_entropy, qd_density_operator
domain: quantum_darwinism
witness_level: intended
desc: The energy expectation ⟨H⟩_ρ = Re Tr(ρ∘H) of a density operator against a real-diagonal Hamiltonian diag(h₁,…,hₙ) on ℂⁿ. Two theorems carry the content. energy_floor_diag: if every level hᵢ is at least λ then ⟨H⟩_ρ ≥ λ in EVERY state ρ (the diagonal weights ⟨eᵢ, ρ eᵢ⟩ are nonnegative and sum to 1). energyExp_diagonal: in the classical state diag(p) the expectation is Σ pᵢhᵢ exactly. The in-tree diagonalOp p is this operator at h = p.prob, by rfl, so there is one real-diagonal operator in the tree, not two.
relevance: Supplies the COMPUTED energy of the region-capacity witness (RegionCapacity.lean). A floor that holds in every state means no energy can be chosen by hand for a dual-rail record, and the trace identity ties a single-rail record's energy to the same distribution p that fixes the setup's entropy. The tree had no density-operator energy expectation before this module (HilbertSpaceQM.expectationValue is for pure states and bounded observables).
diffRationale: Easy. Trace in the coordinate orthonormal basis (LinearMap.trace_eq_sum_inner), a basis-vector eigen-identity for the diagonal operator, and positivity of ρ on basis vectors. Zero axioms, zero sorry.
ref: Nielsen & Chuang (2000), §2.4 (density operators, ⟨M⟩ = Tr(ρM)); von Neumann (1932), Ch. IV
url: https://en.wikipedia.org/wiki/Density_matrix
links:
  - Density matrix (Wikipedia) | https://en.wikipedia.org/wiki/Density_matrix | wiki
  - Expectation value (quantum mechanics) (Wikipedia) | https://en.wikipedia.org/wiki/Expectation_value_(quantum_mechanics) | wiki
  - Nielsen & Chuang, Quantum Computation (2000) | https://doi.org/10.1017/CBO9780511976667 | textbook
integrity: 100
findings: 0
contagion: 0
-/

/- NARRATIVE
Energy expectation for the tree's density operators, restricted to the case the
region-capacity witness needs: a Hamiltonian that is diagonal in the coordinate
basis with real levels h₁,…,hₙ. diagRealOp h multiplies coordinate i by hᵢ, and
energyExp ρ H is the real part of the trace of ρ∘H. The trace is expanded in
the coordinate orthonormal basis, where the diagonal operator sends each basis
vector eᵢ to hᵢ·eᵢ, so ⟨H⟩_ρ = Σ hᵢ·wᵢ with wᵢ = Re⟨eᵢ, ρ eᵢ⟩ (energyExp_diag).
Positivity of ρ makes every weight nonnegative and unit trace makes them sum to
one (sum_diag_weights), so ⟨H⟩_ρ is a convex combination of the levels. The
floor follows at once: if every level is at least λ, so is the expectation, in
every state (energy_floor_diag). This is the half the dual-rail carriers use.
The other half is the trace identity for classical states: the weight of the
diagonal state diag(p) on eᵢ is pᵢ (diagonal_weight), so its expectation is
Σ pᵢhᵢ (energyExp_diagonal), the formula the single-rail record's energy is
evaluated with. The in-tree diagonalOp p of DiagonalEntropy.lean is
diagRealOp p.prob by rfl (diagonalOp_eq_diagRealOp), so the probability operator
and the Hamiltonian are one construction at two arguments rather than two
parallel calculi.
-/

/- PLAIN
Picture a building whose floors have fixed heights, and a crowd spread over the
floors in some proportions. The crowd's average height is a weighted average of
the floor heights, with weights that are never negative and add up to one. So if
the lowest floor is at least ten metres up, the average is at least ten metres,
however the crowd is spread. That is the whole content of the floor theorem here:
the "floors" are the energy levels of a Hamiltonian written as a diagonal list,
the "crowd" is any quantum state, and the average is the energy expectation. The
second theorem says that when the state itself is a plain list of probabilities,
the average is exactly probability times level, summed.
confidence: 86
breaks: a quantum state is not a crowd split into definite floors — its
off-diagonal coherences exist but simply do not contribute to the expectation
of a DIAGONAL Hamiltonian, which is the special case this module covers; a
non-diagonal Hamiltonian would need its own eigenbasis.
-/

/-
# Energy expectation against a real-diagonal Hamiltonian

* `diagRealOp h` — the operator `x ↦ (hᵢ xᵢ)ᵢ` on `EuclideanSpace ℂ (Fin d)`.
* `diagonalOp_eq_diagRealOp` — the in-tree `diagonalOp p` is `diagRealOp p.prob`
  (`rfl`): ONE real-diagonal operator.
* `energyExp ρ H := Re Tr(ρ ∘ H)`.
* `energy_floor_diag` — every level `≥ λ` ⟹ `⟨H⟩_ρ ≥ λ` for EVERY `ρ`.
* `energyExp_diagonal` — `⟨diag h⟩_{diag p} = Σ pᵢ hᵢ`.
-/

import PhysProof.Foundations.QuantumDarwinism.DiagonalEntropy
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

namespace PhysProof

namespace QuantumDarwinism

open InformationTheory
open scoped BigOperators

variable {d : ℕ}

/-! ## Part I: One real-diagonal operator -/

/-- The real-diagonal operator `diag(h₁,…,h_d)` on `ℂ^d`: coordinatewise
    multiplication `x ↦ (hᵢ xᵢ)ᵢ`. With `h` a list of energy levels this is a
    Hamiltonian diagonal in the coordinate basis; with `h = p.prob` it is the
    in-tree `diagonalOp p`. -/
noncomputable def diagRealOp (h : Fin d → ℝ) :
    EuclideanSpace ℂ (Fin d) →ₗ[ℂ] EuclideanSpace ℂ (Fin d) where
  toFun x := WithLp.toLp 2 fun i => (h i : ℂ) * x i
  map_add' x y := by ext i; simp [mul_add]
  map_smul' c x := by ext i; simp; ring

@[simp] lemma diagRealOp_apply (h : Fin d → ℝ) (x : EuclideanSpace ℂ (Fin d)) (i : Fin d) :
    diagRealOp h x i = (h i : ℂ) * x i := rfl

/-- The in-tree `diagonalOp` IS the real-diagonal operator of the probability
    vector — definitionally, so no second diagonal calculus exists. -/
theorem diagonalOp_eq_diagRealOp (p : FinDist (Fin d)) : diagonalOp p = diagRealOp p.prob :=
  rfl

/-- Each coordinate basis vector is an eigenvector of `diagRealOp h` with
    eigenvalue `hᵢ`. -/
lemma diagRealOp_basisFun (h : Fin d → ℝ) (i : Fin d) :
    diagRealOp h (EuclideanSpace.basisFun (Fin d) ℂ i) =
      (h i : ℂ) • EuclideanSpace.basisFun (Fin d) ℂ i := by
  ext j
  simp only [diagRealOp_apply, EuclideanSpace.basisFun_apply, PiLp.smul_apply, smul_eq_mul]
  by_cases hij : j = i
  · subst hij; simp
  · simp [hij]

/-! ## Part II: Energy expectation -/

/-- **Energy expectation** `⟨H⟩_ρ = Re Tr(ρ ∘ H)` of a density operator `ρ`
    against a linear operator `H` on `ℂ^d`. -/
noncomputable def energyExp (ρ : DensityOperator (EuclideanSpace ℂ (Fin d)))
    (H : EuclideanSpace ℂ (Fin d) →ₗ[ℂ] EuclideanSpace ℂ (Fin d)) : ℝ :=
  (LinearMap.trace ℂ _ (ρ.op ∘ₗ H)).re

/-- Against a real-diagonal Hamiltonian, the expectation is the level-weighted
    sum of the state's diagonal weights `Re⟨eᵢ, ρ eᵢ⟩`. -/
theorem energyExp_diag (ρ : DensityOperator (EuclideanSpace ℂ (Fin d))) (h : Fin d → ℝ) :
    energyExp ρ (diagRealOp h) =
      ∑ i, h i * (inner ℂ (EuclideanSpace.basisFun (Fin d) ℂ i)
        (ρ.op (EuclideanSpace.basisFun (Fin d) ℂ i))).re := by
  unfold energyExp
  rw [LinearMap.trace_eq_sum_inner _ (EuclideanSpace.basisFun (Fin d) ℂ), Complex.re_sum]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [LinearMap.comp_apply, diagRealOp_basisFun, map_smul, inner_smul_right,
    Complex.re_ofReal_mul]

/-- The diagonal weights of any density operator sum to one (unit trace). -/
theorem sum_diag_weights (ρ : DensityOperator (EuclideanSpace ℂ (Fin d))) :
    ∑ i, (inner ℂ (EuclideanSpace.basisFun (Fin d) ℂ i)
        (ρ.op (EuclideanSpace.basisFun (Fin d) ℂ i))).re = 1 := by
  have h := LinearMap.trace_eq_sum_inner ρ.op (EuclideanSpace.basisFun (Fin d) ℂ)
  rw [ρ.trace_one] at h
  have := congrArg Complex.re h
  rw [Complex.re_sum] at this
  simpa using this.symm

/-- **THE EVERY-STATE ENERGY FLOOR.** If every level of a real-diagonal
    Hamiltonian is at least `lam`, then its expectation is at least `lam` in
    EVERY density operator: the expectation is a convex combination of the
    levels (nonnegative weights by positivity of `ρ`, summing to one by unit
    trace). -/
theorem energy_floor_diag (ρ : DensityOperator (EuclideanSpace ℂ (Fin d)))
    (h : Fin d → ℝ) (lam : ℝ) (hfl : ∀ i, lam ≤ h i) :
    lam ≤ energyExp ρ (diagRealOp h) := by
  rw [energyExp_diag]
  have hw := sum_diag_weights ρ
  calc lam = ∑ i, lam * (inner ℂ (EuclideanSpace.basisFun (Fin d) ℂ i)
        (ρ.op (EuclideanSpace.basisFun (Fin d) ℂ i))).re := by
          rw [← Finset.mul_sum, hw, mul_one]
    _ ≤ _ := by
          refine Finset.sum_le_sum fun i _ => ?_
          exact mul_le_mul_of_nonneg_right (hfl i) (ρ.pos _)

/-! ## Part III: The classical (diagonal) state -/

/-- The diagonal weight of the classical state `diag p` on `eᵢ` is `pᵢ`. -/
lemma diagonal_weight (p : FinDist (Fin d)) (i : Fin d) :
    (inner ℂ (EuclideanSpace.basisFun (Fin d) ℂ i)
      ((diagonalDensityOperator p).op (EuclideanSpace.basisFun (Fin d) ℂ i))).re = p.prob i := by
  rw [diagonalDensityOperator_op, diagonalOp_eq_diagRealOp, diagRealOp_basisFun, inner_smul_right]
  simp

/-- **Trace identity.** In the classical state `diag p`, the expectation of
    `diag h` is `Σ pᵢ hᵢ`. -/
theorem energyExp_diagonal (p : FinDist (Fin d)) (h : Fin d → ℝ) :
    energyExp (diagonalDensityOperator p) (diagRealOp h) = ∑ i, p.prob i * h i := by
  rw [energyExp_diag]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [diagonal_weight, mul_comm]

/-! ### Inline tests (CLAUDE.md principle 6) -/

-- The maximally mixed qubit against diag(1, 3) has energy exactly 2.
example : energyExp mixedQubit (diagRealOp ![1, 3]) = 2 := by
  rw [mixedQubit_eq_diagonal, energyExp_diagonal, Fin.sum_univ_two]
  simp only [uniformTwo_prob, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_fin_one]
  norm_num

-- The floor fires in an arbitrary state: every qubit state has ⟨diag(1, 3)⟩ ≥ 1.
example (ρ : DensityOperator (EuclideanSpace ℂ (Fin 2))) :
    1 ≤ energyExp ρ (diagRealOp ![1, 3]) := by
  apply energy_floor_diag
  intro i
  fin_cases i <;> norm_num

#check @diagRealOp
#check @diagonalOp_eq_diagRealOp
#check @energyExp
#check @energyExp_diag
#check @sum_diag_weights
#check @energy_floor_diag
#check @diagonal_weight
#check @energyExp_diagonal

end QuantumDarwinism

end PhysProof

-- ============================================================
-- Sorry regression guards
namespace PhysProof
assert_no_sorry QuantumDarwinism.diagonalOp_eq_diagRealOp
assert_no_sorry QuantumDarwinism.energyExp_diag
assert_no_sorry QuantumDarwinism.sum_diag_weights
assert_no_sorry QuantumDarwinism.energy_floor_diag
assert_no_sorry QuantumDarwinism.diagonal_weight
assert_no_sorry QuantumDarwinism.energyExp_diagonal
end PhysProof
-- ============================================================

-- ============================================================
-- Pure-kernel guards: the energy expectation rests on Mathlib's trace API
-- and the tree's diagonal density operator only.
namespace PhysProof.QuantumDarwinism
assert_pure_kernel energyExp_diag
assert_pure_kernel sum_diag_weights
assert_pure_kernel energy_floor_diag
assert_pure_kernel energyExp_diagonal
end PhysProof.QuantumDarwinism
-- ============================================================
