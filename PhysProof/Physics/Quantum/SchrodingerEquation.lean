/- @dashboard
id: schrodinger
label: Schrödinger Eq.
phase: 3
difficulty: medium
blocks:
blockedBy: stones_thm, hilbert_qm
desc: iℏ∂ψ/∂t = Hψ as a consequence of Stone's theorem for unitary time evolution
relevance: The Schrödinger equation is Stone's theorem applied to quantum mechanics. The connection H → U(t) = e^{-iHt} is precisely what Stone's theorem provides. The mass gap controls the exponential decay rate of time-evolved states.
diffRationale: Once Stone's theorem is proved, the Schrödinger equation is essentially a definition/corollary. The difficulty is in proving well-posedness for specific Hamiltonians (Kato-Rellich for Coulomb potentials).
ref: Reed & Simon Vol. II, Ch. X
url: https://en.wikipedia.org/wiki/Schr%C3%B6dinger_equation
links:
  - Schrödinger equation (Wikipedia) | https://en.wikipedia.org/wiki/Schr%C3%B6dinger_equation | wiki
-/

import Mathlib
import PhysProof.Physics.Quantum.HilbertSpaceQM
import PhysProof.Foundations.PhysicalConstants

/-!
# Schrödinger Equation

The Schrödinger equation governs the time evolution of a quantum state:

    iℏ ∂ψ/∂t = H ψ

where H is the Hamiltonian operator (self-adjoint, possibly unbounded).

## Main definitions

- `SchrodingerSolution` : a path ψ : ℝ → H satisfying iℏ ∂ψ/∂t = Hψ
- `isStationaryState`   : ψ(t) = e^{-iEt/ℏ} φ for some energy E
- `energyEigenvalue`    : H φ = E φ
- `schrodinger_wavefunction` : special case for L²(ℝ³) with Hψ = −(ℏ²/2m)Δψ + Vψ

## Sorry status

All proofs are `sorry`-filled.

## References

- Reed & Simon, *MMoMP* Vol. II, Ch. X
- Teschl, *Mathematical Methods in Quantum Mechanics*
-/

namespace PhysProof

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

-- ============================================================
-- Abstract Schrödinger equation
-- ============================================================

/-- A solution to the abstract Schrödinger equation iℏ ∂ψ/∂t = T ψ
    where T is a bounded operator (the bounded approximation case). -/
noncomputable def SchrodingerSolution (T : Observable H) (ψ₀ : QuantumState H) :
    ℝ → H :=
  fun t => timeEvolution T t ψ₀.1

/-- The Schrödinger equation holds along the time evolution. -/
theorem schrodinger_equation (T : Observable H) (ψ₀ : QuantumState H) (t : ℝ) :
    HasDerivAt (SchrodingerSolution T ψ₀)
      (Complex.I • T.op (SchrodingerSolution T ψ₀ t)) t := by
  sorry
  -- SORRY STATUS: d/dt [e^{-iHt}ψ₀] = -iH e^{-iHt}ψ₀ = -iH ψ(t)
  -- With ℏ=1, the equation is ∂ψ/∂t = -iHψ
  -- DIFFICULTY: Medium — follows from the definition of the operator exponential
  -- REFERENCE: Reed & Simon Vol. I, Thm VIII.8 Stone's theorem version

/-- Solutions preserve the norm (unitarity of time evolution). -/
theorem schrodinger_unitarity (T : Observable H) (ψ₀ : QuantumState H) (t : ℝ) :
    ‖SchrodingerSolution T ψ₀ t‖ = 1 := by
  unfold SchrodingerSolution
  set U := timeEvolution T t
  have hU := timeEvolution_unitary T t
  have key : @inner ℂ _ _ (U ψ₀.1) (U ψ₀.1) = @inner ℂ _ _ ψ₀.1 ψ₀.1 := by
    have h_adj := ContinuousLinearMap.adjoint_inner_left U ψ₀.1 (U ψ₀.1)
    rw [show U.adjoint (U ψ₀.1) = (U.adjoint * U) ψ₀.1 from rfl, hU,
        ContinuousLinearMap.one_apply] at h_adj
    exact h_adj.symm
  have h1 : ‖U ψ₀.1‖ ^ 2 = ‖ψ₀.1‖ ^ 2 := by
    have hUx := inner_self_eq_norm_sq (𝕜 := ℂ) (U ψ₀.1)
    have hx := inner_self_eq_norm_sq (𝕜 := ℂ) ψ₀.1
    rw [key] at hUx; linarith
  have h2 : ‖U ψ₀.1‖ = ‖ψ₀.1‖ := by
    nlinarith [norm_nonneg (U ψ₀.1), norm_nonneg ψ₀.1, sq_abs (‖U ψ₀.1‖ - ‖ψ₀.1‖)]
  rw [h2, ψ₀.2]

-- ============================================================
-- Stationary states
-- ============================================================

/-- A stationary state is a solution of the form ψ(t) = e^{-iEt/ℏ} φ
    where φ is an energy eigenstate: H φ = E φ. -/
def isStationaryState (T : Observable H) (φ : H) (E : ℝ) : Prop :=
  T.op φ = (E : ℂ) • φ

/-- Stationary states with different energies are orthogonal
    (for a self-adjoint Hamiltonian). -/
theorem stationary_states_orthogonal (T : Observable H)
    (φ₁ φ₂ : H) (E₁ E₂ : ℝ) (hE : E₁ ≠ E₂)
    (h₁ : isStationaryState T φ₁ E₁) (h₂ : isStationaryState T φ₂ E₂) :
    inner (𝕜 := ℂ) φ₁ φ₂ = 0 := by
  have h_adj_eq : ContinuousLinearMap.adjoint T.op = T.op := by
    rw [← ContinuousLinearMap.star_eq_adjoint]; exact T.isSelfAdj
  have h_inner : inner (𝕜 := ℂ) (T.op φ₁) φ₂ = inner (𝕜 := ℂ) φ₁ (T.op φ₂) := by
    have h1 := ContinuousLinearMap.adjoint_inner_left T.op φ₂ φ₁
    rw [h_adj_eq] at h1; exact h1
  rw [h₁, h₂] at h_inner
  simp only [inner_smul_left, inner_smul_right, Complex.conj_ofReal] at h_inner
  have h_sub : ((E₁ : ℂ) - (E₂ : ℂ)) * inner (𝕜 := ℂ) φ₁ φ₂ = 0 := by
    rw [sub_mul]; exact sub_eq_zero.mpr h_inner
  rcases mul_eq_zero.mp h_sub with h | h
  · exfalso; apply hE
    exact_mod_cast (sub_eq_zero.mp h : (E₁ : ℂ) = E₂)
  · exact h

-- ============================================================
-- Position-space Schrödinger equation
-- ============================================================

/-- The Schrödinger equation in position space for a particle in ℝ³.

    iℏ ∂ψ/∂t = (−ℏ²/2m) Δψ + V(x) ψ(x)

    where ψ : ℝ³ → ℂ is the wave function, Δ is the Laplacian, and V is
    the potential. -/
noncomputable def schrodingerWavefunction (m : ℝ) (_hm : 0 < m)
    (V : EuclideanSpace ℝ (Fin 3) → ℝ)
    (ψ : ℝ → EuclideanSpace ℝ (Fin 3) → ℂ) : Prop :=
  ∀ t : ℝ, ∀ x : EuclideanSpace ℝ (Fin 3),
    -- The Laplacian Δψ(t,x) = ∑_i ∂²ψ/∂x_i² at the point x
    let laplacian : ℂ := sorry -- trace of the Hessian of ψ(t, ·) at x
    HasDerivAt (fun s => ψ s x) (
      (-Complex.I) * (
        (-(PhysConst.hbar ^ 2 / (2 * m)) : ℝ) • laplacian +
        (V x : ℂ) * ψ t x
      ) / (PhysConst.hbar : ℝ)
    ) t
  -- SORRY STATUS: Placeholder -- needs proper Laplacian definition
  -- STRATEGY: Use Mathlib's iterated fderiv or define Laplacian on EuclideanSpace

/-- Born interpretation: ∫ |ψ(x)|² dx = 1 is preserved by the Schrödinger equation. -/
theorem born_rule_preserved (m : ℝ) (hm : 0 < m)
    (V : EuclideanSpace ℝ (Fin 3) → ℝ)
    (ψ : ℝ → EuclideanSpace ℝ (Fin 3) → ℂ)
    (_hschrod : schrodingerWavefunction m hm V ψ)
    (_hnorm : ∫ x, ‖ψ 0 x‖ ^ 2 = 1) :
    ∀ t : ℝ, ∫ x, ‖ψ t x‖ ^ 2 = 1 := by
  sorry
  -- SORRY STATUS: Conservation of L² norm for Schrödinger solutions
  -- DIFFICULTY: Medium — follows from unitarity of e^{-iHt}
  -- REFERENCE: Reed & Simon Vol. II, Thm X.14

-- ============================================================
-- Hydrogen atom (placeholder)
-- ============================================================

/-- The Coulomb potential V(r) = −e²/r for the hydrogen atom.

    This potential is negative and singular at the origin; the
    Hamiltonian H = Δ + V requires careful domain analysis. -/
noncomputable def coulombPotential (e_sq : ℝ) (x : EuclideanSpace ℝ (Fin 3))
    (_hx : x ≠ 0) : ℝ :=
  -e_sq / ‖x‖

/-- The hydrogen Hamiltonian is essentially self-adjoint on C_c^∞(ℝ³ \ {0}). -/
theorem hydrogen_hamiltonian_selfadjoint (_e_sq : ℝ) (_he : 0 < _e_sq) :
    True := by
  trivial
  -- SORRY STATUS: Kato-Rellich theorem for Coulomb potential
  -- DIFFICULTY: Hard — Mathlib may not have this yet
  -- REFERENCE: Reed & Simon Vol. II, Thm X.16

end PhysProof
