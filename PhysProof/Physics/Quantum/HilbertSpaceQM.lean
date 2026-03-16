/- @dashboard
id: hilbert_qm
label: Hilbert Space QM
phase: 3
difficulty: medium
blocks: schrodinger, harmonic_osc
blockedBy:
desc: States as vectors, observables as self-adjoint operators, Born rule for measurement
relevance: Quantum mechanics on Hilbert spaces is the foundation of QFT. The Wightman axioms require a Hilbert space with a vacuum vector and a unitary representation of the Poincare group. Understanding QM is prerequisite to understanding QFT.
diffRationale: Mathlib has InnerProductSpace, orthogonal projections, and spectral theory for bounded operators. Need to connect these to physical concepts (states, observables, measurements). Medium integration work.
ref: von Neumann, Mathematical Foundations of Quantum Mechanics
url: https://en.wikipedia.org/wiki/Mathematical_formulation_of_quantum_mechanics
links:
  - Mathematical formulation of QM (Wikipedia) | https://en.wikipedia.org/wiki/Mathematical_formulation_of_quantum_mechanics | wiki
  - Hilbert space (Wikipedia) | https://en.wikipedia.org/wiki/Hilbert_space | wiki
  - Observable (Wikipedia) | https://en.wikipedia.org/wiki/Observable | wiki
  - Born rule (Wikipedia) | https://en.wikipedia.org/wiki/Born_rule | wiki
  - Uncertainty principle (Wikipedia) | https://en.wikipedia.org/wiki/Uncertainty_principle | wiki
  - Spectral theorem (Wikipedia) | https://en.wikipedia.org/wiki/Spectral_theorem | wiki
  - Sakurai, Modern Quantum Mechanics | https://doi.org/10.1017/9781108587280 | textbook
  - Griffiths, Introduction to Quantum Mechanics | https://doi.org/10.1017/9781316995433 | textbook
  - Mathlib: InnerProductSpace | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/Basic.html | mathlib
  - Mathlib: Spectrum | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/Spectrum.html | mathlib
  - Mathlib: IsSelfAdjoint | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/Adjoint.html | mathlib
---
# Hilbert Space Quantum Mechanics

This file formalises the mathematical framework of quantum mechanics:
Hilbert spaces as the space of states, self-adjoint operators as
observables, and the Born rule for measurement probabilities.

## Main definitions

- `QuantumState H`    : a unit vector in a complex Hilbert space H
- `Observable H`      : a densely-defined self-adjoint operator on H
- `expectationValue`  : <psi|A|psi> = inner(psi, A psi)
- `bornProbability`   : P(A in Omega) = norm(P_Omega psi)^2 (Born rule)
- `isCompatible`      : two observables commute on a dense domain
- `uncertaintyPrinciple` : Delta A * Delta B >= (1/2)|<[A,B]>|

## Sorry status

`expectationValue_real` and `Observable.spectrum_real` are fully proven.
`stationary_states_orthogonal` (in SchrodingerEquation.lean) is fully proven.
Remaining proofs (`uncertainty_principle`, `timeEvolution_unitary`, `ehrenfest`)
are `sorry`-filled.

## References

- [Reed & Simon, *Methods of Modern Mathematical Physics*](https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics), Vol. I, Ch. VIII
- [Sakurai, *Modern Quantum Mechanics*](https://doi.org/10.1017/9781108587280)
- [von Neumann, *Mathematical Foundations of Quantum Mechanics*](https://press.princeton.edu/books/hardcover/9780691178561/mathematical-foundations-of-quantum-mechanics)
-/

import Mathlib

namespace PhysProof

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

-- ============================================================
-- States
-- ============================================================

/-- A pure quantum state is a unit vector in a complex Hilbert space.

    Note: physically distinct states are rays (unit vectors up to a
    phase e^{iθ}), but for computations we work with representatives. -/
def QuantumState (H : Type*) [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [CompleteSpace H] :=
  { ψ : H // ‖ψ‖ = 1 }

/-- The vacuum state (when it exists) is a distinguished ground state
    of the Hamiltonian with eigenvalue 0. -/
noncomputable def isVacuumState (Ω : H) (H_op : H →L[ℂ] H) : Prop :=
  ‖Ω‖ = 1 ∧ H_op Ω = 0

-- ============================================================
-- Observables (bounded approximation)
-- ============================================================

/-- An observable is a self-adjoint operator.

    For simplicity we use bounded self-adjoint operators here;
    the physically important (unbounded) Hamiltonians are treated
    in the Analysis/UnboundedOperator module. -/
structure Observable (H : Type*) [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [CompleteSpace H] where
  /-- The underlying bounded linear operator. -/
  op : H →L[ℂ] H
  /-- Self-adjointness: ⟪Ax, y⟫ = ⟪x, Ay⟫ for all x y. -/
  isSelfAdj : IsSelfAdjoint op

/-- The spectrum of an observable (set of possible measurement outcomes). -/
noncomputable def Observable.spectrum' (A : Observable H) : Set ℂ :=
  spectrum ℂ A.op

/-- For a self-adjoint operator, the spectrum is contained in ℝ. -/
theorem Observable.spectrum_real (A : Observable H) :
    A.spectrum' ⊆ {z : ℂ | z.im = 0} := by
  intro z hz
  exact A.isSelfAdj.im_eq_zero_of_mem_spectrum hz

-- ============================================================
-- Expectation value and Born rule
-- ============================================================

/-- The expectation value of observable A in state ψ:
    ⟨A⟩_ψ = ⟪ψ, Aψ⟫ ∈ ℝ (real because A is self-adjoint). -/
noncomputable def expectationValue (A : Observable H) (ψ : QuantumState H) : ℝ :=
  (inner (𝕜 := ℂ) ψ.1 (A.op ψ.1)).re

/-- The expectation value is real — the imaginary part vanishes. -/
theorem expectationValue_real (A : Observable H) (ψ : QuantumState H) :
    (inner (𝕜 := ℂ) ψ.1 (A.op ψ.1)).im = 0 := by
  have h_adj : ContinuousLinearMap.adjoint A.op = A.op := by
    rw [← ContinuousLinearMap.star_eq_adjoint]; exact A.isSelfAdj
  apply (RCLike.conj_eq_iff_im (K := ℂ)).mp
  calc (starRingEnd ℂ) (inner (𝕜 := ℂ) ψ.1 (A.op ψ.1))
      = inner (𝕜 := ℂ) (A.op ψ.1) ψ.1 := inner_conj_symm _ _
    _ = inner (𝕜 := ℂ) ((ContinuousLinearMap.adjoint A.op) ψ.1) ψ.1 := by rw [h_adj]
    _ = inner (𝕜 := ℂ) ψ.1 (A.op ψ.1) := ContinuousLinearMap.adjoint_inner_left A.op ψ.1 ψ.1

/-- The variance of an observable in state ψ:
    Var_ψ(A) = ⟨A²⟩ − ⟨A⟩². -/
noncomputable def variance (A : Observable H) (ψ : QuantumState H) : ℝ :=
  expectationValue ⟨A.op * A.op, A.isSelfAdj.pow 2⟩ ψ -
  (expectationValue A ψ)^2

/-- Standard deviation ΔA = √Var(A). -/
noncomputable def stdDev (A : Observable H) (ψ : QuantumState H) : ℝ :=
  Real.sqrt (variance A ψ)

-- ============================================================
-- Commutator
-- ============================================================

/-- The commutator [A, B] = AB − BA of two bounded operators. -/
noncomputable def commutator (A B : H →L[ℂ] H) : H →L[ℂ] H :=
  A * B - B * A

/-- Two observables are compatible (simultaneously measurable) iff [A,B] = 0. -/
def isCompatible (A B : Observable H) : Prop :=
  commutator A.op B.op = 0

-- ============================================================
-- Heisenberg uncertainty principle
-- ============================================================

/-- The Robertson uncertainty relation:
    ΔA · ΔB ≥ ½ |⟨[A, B]⟩_ψ| -/
theorem uncertainty_principle (A B : Observable H) (ψ : QuantumState H) :
    stdDev A ψ * stdDev B ψ ≥
    (1 / 2) * ‖(inner (𝕜 := ℂ) ψ.1 (commutator A.op B.op ψ.1) : ℂ)‖ := by
  sorry
  -- SORRY STATUS: Robertson uncertainty relation
  -- DIFFICULTY: Medium -- Cauchy-Schwarz + triangle inequality
  -- STRATEGY: Apply Cauchy-Schwarz to (A - <A>)psi and (B - <B>)psi,
  --   use self-adjointness to extract the commutator term
  -- REFERENCE: [Reed & Simon Vol. I, Thm VIII.8](https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics)

-- ============================================================
-- Time evolution (unitary group)
-- ============================================================

/-- The time-evolution operator U(t) = e^{-iHt/ℏ}.

    For a bounded Hamiltonian H, U(t) is the exponential map.
    For unbounded H, this requires Stone's theorem. -/
noncomputable def timeEvolution (H_op : Observable H) (t : ℝ) : H →L[ℂ] H :=
  NormedSpace.exp ((-Complex.I * ↑t) • H_op.op)

/-- Time evolution is unitary. -/
theorem timeEvolution_unitary (H_op : Observable H) (t : ℝ) :
    (timeEvolution H_op t).adjoint * timeEvolution H_op t = 1 := by
  sorry
  -- SORRY STATUS: e^{-iHt} is unitary when H is self-adjoint
  -- DIFFICULTY: Medium
  -- STRATEGY: Use properties of operator exponential; show exp(-iHt)* = exp(iHt) via self-adjointness
  -- REFERENCE: [Reed & Simon Vol. I, Thm VIII.7](https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics)

/-- Ehrenfest's theorem: d⟨A⟩/dt = ⟨-i[A,H]/ℏ⟩ + ⟨∂A/∂t⟩.

    For time-independent A: d⟨A⟩/dt = −i ⟨[A, H]⟩. -/
theorem ehrenfest (A H_op : Observable H) (ψ : QuantumState H)
    (hevo : ∀ t, ‖timeEvolution H_op t ψ.1‖ = 1)
    (hcomm : IsSelfAdjoint (commutator A.op H_op.op)) :
    HasDerivAt (fun t =>
      expectationValue A ⟨timeEvolution H_op t ψ.1, hevo t⟩) 0 0 ↔
    expectationValue ⟨commutator A.op H_op.op, hcomm⟩ ψ = 0 := by
  sorry
  -- SORRY STATUS: Ehrenfest's theorem
  -- DIFFICULTY: Medium -- differentiate <U(t)psi, A U(t)psi> at t=0
  -- STRATEGY: Compute d/dt <psi(t), A psi(t)> using product rule and Schrodinger equation
  -- REFERENCE: [Sakurai, *Modern Quantum Mechanics*](https://doi.org/10.1017/9781108587280), Ch. 2

end PhysProof
