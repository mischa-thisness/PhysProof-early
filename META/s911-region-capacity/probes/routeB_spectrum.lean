/-
ROUTE B probe 3 (s911 region-capacity): replace the `floor` premise by a
THEOREM about a concrete spectrum, for the hard-wall model.

The carrier's site Hamiltonian is a real-diagonal operator on ℂ^d whose
entries are the first d hard-wall modes of a massless quantum on a segment
of length ℓ: ω_n = (n+1)π/ℓ. Theorem: EVERY density operator ρ has
⟨H⟩_ρ = Re tr(ρ H) ≥ π/ℓ. The physics input is the model definition (the
textbook hard-wall spectrum); the floor over all states is proved.
-/
import Mathlib
import PhysProof.Foundations.QuantumDarwinism.DiagonalEntropy
import PhysProof.Foundations.QuantumDarwinism.ObjectivityBound

set_option autoImplicit false

namespace PhysProof
namespace RegionCapacityProbe

open QuantumDarwinism

variable {d : ℕ}

/-- Real-diagonal operator (x₁,…,x_d) ↦ (h₁x₁,…,h_dx_d) on ℂ^d. -/
noncomputable def diagHam (h : Fin d → ℝ) :
    EuclideanSpace ℂ (Fin d) →ₗ[ℂ] EuclideanSpace ℂ (Fin d) where
  toFun x := WithLp.toLp 2 fun i => (h i : ℂ) * x i
  map_add' x y := by
    ext i
    simp [mul_add]
  map_smul' c x := by
    ext i
    simp
    ring

@[simp] lemma diagHam_apply (h : Fin d → ℝ) (x : EuclideanSpace ℂ (Fin d))
    (i : Fin d) : diagHam h x i = (h i : ℂ) * x i := rfl

/-- Energy expectation ⟨H⟩_ρ := Re tr(ρ ∘ H). -/
noncomputable def energyExp (ρ : DensityOperator (EuclideanSpace ℂ (Fin d)))
    (H : EuclideanSpace ℂ (Fin d) →ₗ[ℂ] EuclideanSpace ℂ (Fin d)) : ℝ :=
  (LinearMap.trace ℂ _ (ρ.op ∘ₗ H)).re

/-- The diagonal operator acts on the coordinate basis by its entries. -/
lemma diagHam_basisFun (h : Fin d → ℝ) (i : Fin d) :
    diagHam h (EuclideanSpace.basisFun (Fin d) ℂ i) =
      (h i : ℂ) • EuclideanSpace.basisFun (Fin d) ℂ i := by
  ext j
  simp only [diagHam_apply, EuclideanSpace.basisFun_apply, PiLp.smul_apply,
    smul_eq_mul]
  by_cases hij : j = i
  · subst hij; simp
  · simp [hij]

/-- ⟨H⟩_ρ = Σᵢ hᵢ · Re⟪eᵢ, ρ eᵢ⟫ for diagonal H. -/
theorem energyExp_diag (ρ : DensityOperator (EuclideanSpace ℂ (Fin d)))
    (h : Fin d → ℝ) :
    energyExp ρ (diagHam h) =
      ∑ i, h i * (inner ℂ (EuclideanSpace.basisFun (Fin d) ℂ i)
        (ρ.op (EuclideanSpace.basisFun (Fin d) ℂ i))).re := by
  unfold energyExp
  rw [LinearMap.trace_eq_sum_inner _ (EuclideanSpace.basisFun (Fin d) ℂ)]
  rw [Complex.re_sum]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [LinearMap.comp_apply, diagHam_basisFun, map_smul, inner_smul_right,
    Complex.re_ofReal_mul]

/-- The diagonal weights Re⟪eᵢ, ρ eᵢ⟫ sum to Re tr ρ = 1. -/
theorem sum_diag_weights (ρ : DensityOperator (EuclideanSpace ℂ (Fin d))) :
    ∑ i, (inner ℂ (EuclideanSpace.basisFun (Fin d) ℂ i)
        (ρ.op (EuclideanSpace.basisFun (Fin d) ℂ i))).re = 1 := by
  have h := LinearMap.trace_eq_sum_inner ρ.op (EuclideanSpace.basisFun (Fin d) ℂ)
  rw [ρ.trace_one] at h
  have := congrArg Complex.re h
  rw [Complex.re_sum] at this
  simpa using this.symm

/-- **The concrete-spectrum floor**: every state of a diagonal Hamiltonian
whose entries are all ≥ λ₀ has energy ≥ λ₀. -/
theorem energy_floor_diag (ρ : DensityOperator (EuclideanSpace ℂ (Fin d)))
    (h : Fin d → ℝ) (lam : ℝ) (hfl : ∀ i, lam ≤ h i) :
    lam ≤ energyExp ρ (diagHam h) := by
  rw [energyExp_diag]
  have hw := sum_diag_weights ρ
  calc lam = ∑ i, lam * (inner ℂ (EuclideanSpace.basisFun (Fin d) ℂ i)
        (ρ.op (EuclideanSpace.basisFun (Fin d) ℂ i))).re := by
          rw [← Finset.mul_sum, hw, mul_one]
    _ ≤ _ := by
          refine Finset.sum_le_sum fun i _ => ?_
          exact mul_le_mul_of_nonneg_right (hfl i) (ρ.pos _)

/-- Hard-wall massless spectrum on a segment of length ℓ, first d modes:
ω_n = (n+1)·π/ℓ (Dirichlet modes sin((n+1)πx/ℓ), dispersion ω = |k|). -/
noncomputable def hardWallSpec (ℓ : ℝ) : Fin d → ℝ :=
  fun n => ((n : ℝ) + 1) * Real.pi / ℓ

/-- Every hard-wall mode is ≥ the fundamental π/ℓ. -/
lemma hardWallSpec_ge (ℓ : ℝ) (hℓ : 0 < ℓ) (n : Fin d) :
    Real.pi / ℓ ≤ hardWallSpec ℓ n := by
  unfold hardWallSpec
  apply div_le_div_of_nonneg_right _ hℓ.le
  have := Real.pi_pos
  have hn : (0 : ℝ) ≤ n := Nat.cast_nonneg _
  nlinarith

/-- **Localization floor as a THEOREM for the hard-wall carrier**: in every
state, a hard-wall carrier of segment length ℓ has energy ≥ π/ℓ. -/
theorem hardWall_floor (ℓ : ℝ) (hℓ : 0 < ℓ)
    (ρ : DensityOperator (EuclideanSpace ℂ (Fin d))) :
    Real.pi / ℓ ≤ energyExp ρ (diagHam (hardWallSpec ℓ)) :=
  energy_floor_diag ρ _ _ (hardWallSpec_ge ℓ hℓ)

/-- Diagonal weight of a diagonal density operator: Re⟪eᵢ, diag(p) eᵢ⟫ = pᵢ. -/
lemma diagonal_weight (p : InformationTheory.FinDist (Fin d)) (i : Fin d) :
    (inner ℂ (EuclideanSpace.basisFun (Fin d) ℂ i)
      ((diagonalDensityOperator p).op (EuclideanSpace.basisFun (Fin d) ℂ i))).re
      = p.prob i := by
  change (inner ℂ (EuclideanSpace.basisFun (Fin d) ℂ i)
    (diagHam p.prob (EuclideanSpace.basisFun (Fin d) ℂ i))).re = p.prob i
  rw [diagHam_basisFun, inner_smul_right, OrthonormalBasis.inner_eq_one, mul_one,
    Complex.ofReal_re]

/-- Anti-degeneracy check 1: the floor is ATTAINED by the ground state
|0⟩⟨0| = diag(dirac 0) — so the saturated configuration of the species
counterexample is realizable in this model. -/
example (ℓ : ℝ) :
    energyExp (diagonalDensityOperator (InformationTheory.dirac (0 : Fin 2)))
      (diagHam (hardWallSpec (d := 2) ℓ)) = Real.pi / ℓ := by
  rw [energyExp_diag, Fin.sum_univ_two, diagonal_weight, diagonal_weight]
  simp [InformationTheory.dirac, hardWallSpec]

/-- Anti-degeneracy check 2: the maximally mixed qubit (the environment
marginal of the classical broadcast / the T→∞ Gibbs state) has energy
(π/ℓ + 2π/ℓ)/2 = 3π/(2ℓ). -/
example (ℓ : ℝ) :
    energyExp mixedQubit (diagHam (hardWallSpec (d := 2) ℓ)) =
      3 * Real.pi / (2 * ℓ) := by
  rw [mixedQubit_eq_diagonal, energyExp_diag, Fin.sum_univ_two, diagonal_weight,
    diagonal_weight]
  simp [uniformTwo, hardWallSpec]
  ring

#print axioms energy_floor_diag
#print axioms hardWall_floor

end RegionCapacityProbe
end PhysProof
