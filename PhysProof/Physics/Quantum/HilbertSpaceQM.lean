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
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-17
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

`expectationValue_real`, `Observable.spectrum_real`, `uncertainty_principle`,
and `timeEvolution_unitary` are fully proven.
`stationary_states_orthogonal` (in SchrodingerEquation.lean) is fully proven.
Remaining proof (`ehrenfest`) is `sorry`-filled.
-/

import Mathlib
import Mathlib.Util.AssertNoSorry

namespace PhysProof

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-! ### States -/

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

/-! ### Observables (bounded approximation) -/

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

/-! ### Expectation value and Born rule -/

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

/-! ### Commutator -/

/-- The commutator [A, B] = AB − BA of two bounded operators. -/
noncomputable def commutator (A B : H →L[ℂ] H) : H →L[ℂ] H :=
  A * B - B * A

/-- Two observables are compatible (simultaneously measurable) iff [A,B] = 0. -/
def isCompatible (A B : Observable H) : Prop :=
  commutator A.op B.op = 0

/-! ### Heisenberg uncertainty principle -/

/-- For a self-adjoint A, the inner product ⟪ψ, Aψ⟫ is real, i.e., equal to
    the real cast of its real part. -/
private lemma inner_eq_ofReal_re (A : Observable H) (ψ : QuantumState H) :
    inner (𝕜 := ℂ) ψ.1 (A.op ψ.1) = ↑((inner (𝕜 := ℂ) ψ.1 (A.op ψ.1)).re) :=
  Complex.ext (by simp) (by simp [expectationValue_real A ψ])

/-- The variance equals the squared norm of the shifted operator applied to the
    state: Var(A)_ψ = ‖(A − ⟨A⟩)ψ‖². This is the key identity connecting the
    algebraic variance to a geometric (norm) quantity. -/
private lemma norm_sq_shifted (A : Observable H) (ψ : QuantumState H) :
    ‖A.op ψ.1 - (↑(expectationValue A ψ) : ℂ) • ψ.1‖^2 = variance A ψ := by
  have h_unit := ψ.2
  have h_adj : ContinuousLinearMap.adjoint A.op = A.op := by
    rw [← ContinuousLinearMap.star_eq_adjoint]; exact A.isSelfAdj
  unfold variance expectationValue
  simp only [ContinuousLinearMap.mul_apply]
  rw [sq, ← @inner_self_eq_norm_mul_norm ℂ H]
  simp only [inner_sub_left, inner_sub_right, inner_smul_left, inner_smul_right]
  rw [show inner (𝕜 := ℂ) ψ.1 ψ.1 = (1 : ℂ) from by
    rw [inner_self_eq_norm_sq_to_K]; simp [h_unit]]
  rw [show inner (𝕜 := ℂ) (A.op ψ.1) ψ.1 =
    starRingEnd ℂ (inner (𝕜 := ℂ) ψ.1 (A.op ψ.1)) from by rw [inner_conj_symm]]
  rw [show inner (𝕜 := ℂ) (A.op ψ.1) (A.op ψ.1) =
    inner (𝕜 := ℂ) ψ.1 (A.op (A.op ψ.1)) from by
    rw [← ContinuousLinearMap.adjoint_inner_right A.op ψ.1 (A.op ψ.1), h_adj]]
  rw [inner_eq_ofReal_re A ψ]
  simp [Complex.conj_ofReal, mul_one]
  ring

/-- The standard deviation equals the norm of the shifted operator applied to
    the state: ΔA = ‖(A − ⟨A⟩)ψ‖. -/
private lemma stdDev_eq_norm_shifted (A : Observable H) (ψ : QuantumState H) :
    stdDev A ψ = ‖A.op ψ.1 - (↑(expectationValue A ψ) : ℂ) • ψ.1‖ := by
  unfold stdDev
  rw [← norm_sq_shifted]
  exact Real.sqrt_sq (norm_nonneg _)

/-- For self-adjoint A, B and unit vector x:
    ⟪x, (AB − BA)x⟫ = ⟪Ax, Bx⟫ − ⟪Bx, Ax⟫. -/
private lemma commutator_inner_selfAdj (A B : H →L[ℂ] H) (hA : IsSelfAdjoint A)
    (hB : IsSelfAdjoint B) (x : H) :
    inner (𝕜 := ℂ) x ((A * B - B * A) x) =
    inner (𝕜 := ℂ) (A x) (B x) - inner (𝕜 := ℂ) (B x) (A x) := by
  have hA_adj : ContinuousLinearMap.adjoint A = A := by
    rw [← ContinuousLinearMap.star_eq_adjoint]; exact hA
  have hB_adj : ContinuousLinearMap.adjoint B = B := by
    rw [← ContinuousLinearMap.star_eq_adjoint]; exact hB
  simp only [ContinuousLinearMap.sub_apply, ContinuousLinearMap.mul_apply, inner_sub_right]
  congr 1
  · rw [← ContinuousLinearMap.adjoint_inner_right A, hA_adj]
  · rw [← ContinuousLinearMap.adjoint_inner_right B, hB_adj]

/-- The commutator expectation value equals the difference of an inner product
    and its conjugate, evaluated on the shifted operators:
    ⟪ψ, [A,B]ψ⟫ = ⟪A'ψ, B'ψ⟫ − conj(⟪A'ψ, B'ψ⟫)
    where A' = A − ⟨A⟩, B' = B − ⟨B⟩. This uses [A', B'] = [A, B]. -/
private lemma commutator_inner_eq (A B : Observable H) (ψ : QuantumState H) :
    inner (𝕜 := ℂ) ψ.1 (commutator A.op B.op ψ.1) =
    inner (𝕜 := ℂ) (A.op ψ.1 - (↑(expectationValue A ψ) : ℂ) • ψ.1)
      (B.op ψ.1 - (↑(expectationValue B ψ) : ℂ) • ψ.1) -
    starRingEnd ℂ (inner (𝕜 := ℂ) (A.op ψ.1 - (↑(expectationValue A ψ) : ℂ) • ψ.1)
      (B.op ψ.1 - (↑(expectationValue B ψ) : ℂ) • ψ.1)) := by
  set A' := A.op - (↑(expectationValue A ψ) : ℂ) • (1 : H →L[ℂ] H)
  set B' := B.op - (↑(expectationValue B ψ) : ℂ) • (1 : H →L[ℂ] H)
  have hA' : IsSelfAdjoint A' := by
    apply IsSelfAdjoint.sub A.isSelfAdj
    rw [IsSelfAdjoint, star_smul, star_one]; congr 1; exact RCLike.conj_ofReal _
  have hB' : IsSelfAdjoint B' := by
    apply IsSelfAdjoint.sub B.isSelfAdj
    rw [IsSelfAdjoint, star_smul, star_one]; congr 1; exact RCLike.conj_ofReal _
  have h_comm : A' * B' - B' * A' = A.op * B.op - B.op * A.op := by
    ext x
    simp only [A', B', ContinuousLinearMap.sub_apply, ContinuousLinearMap.mul_apply,
      ContinuousLinearMap.smul_apply, ContinuousLinearMap.one_apply,
      map_sub, map_smul]
    module
  unfold commutator
  rw [← h_comm, commutator_inner_selfAdj A' B' hA' hB' ψ.1]
  -- A' ψ.1 = A.op ψ.1 − ⟨A⟩ • ψ.1 by definition
  rw [show A' ψ.1 = A.op ψ.1 - (↑(expectationValue A ψ) : ℂ) • ψ.1 from rfl]
  rw [show B' ψ.1 = B.op ψ.1 - (↑(expectationValue B ψ) : ℂ) • ψ.1 from rfl]
  -- ⟪v, u⟫ = conj(⟪u, v⟫) by inner_conj_symm
  congr 1
  rw [inner_conj_symm]

/-- The Robertson uncertainty relation:
    ΔA · ΔB ≥ ½ |⟨[A, B]⟩_ψ|

    Proof strategy:
    1. Express stdDev as norms of shifted operators: ΔA = ‖A'ψ‖
    2. Use the commutator identity: ⟪ψ,[A,B]ψ⟫ = ⟪A'ψ,B'ψ⟫ − conj(⟪A'ψ,B'ψ⟫)
    3. Bound ‖z − conj(z)‖ ≤ 2‖z‖ (triangle inequality)
    4. Apply Cauchy-Schwarz: ‖⟪A'ψ,B'ψ⟫‖ ≤ ‖A'ψ‖·‖B'ψ‖ -/
theorem uncertainty_principle (A B : Observable H) (ψ : QuantumState H) :
    stdDev A ψ * stdDev B ψ ≥
    (1 / 2) * ‖(inner (𝕜 := ℂ) ψ.1 (commutator A.op B.op ψ.1) : ℂ)‖ := by
  rw [stdDev_eq_norm_shifted A ψ, stdDev_eq_norm_shifted B ψ]
  set u := A.op ψ.1 - (↑(expectationValue A ψ) : ℂ) • ψ.1
  set v := B.op ψ.1 - (↑(expectationValue B ψ) : ℂ) • ψ.1
  -- Step 1: ⟪ψ,[A,B]ψ⟫ = ⟪u,v⟫ − conj(⟪u,v⟫)
  have h_comm := commutator_inner_eq A B ψ
  -- Step 2: ‖z − conj(z)‖ ≤ 2·‖z‖
  have h_bound : ‖(inner (𝕜 := ℂ) ψ.1 (commutator A.op B.op ψ.1) : ℂ)‖ ≤
      2 * ‖(inner (𝕜 := ℂ) u v : ℂ)‖ := by
    rw [h_comm]
    calc ‖(inner (𝕜 := ℂ) u v : ℂ) - starRingEnd ℂ (inner (𝕜 := ℂ) u v)‖
        ≤ ‖(inner (𝕜 := ℂ) u v : ℂ)‖ + ‖starRingEnd ℂ (inner (𝕜 := ℂ) u v)‖ := norm_sub_le _ _
      _ = 2 * ‖(inner (𝕜 := ℂ) u v : ℂ)‖ := by rw [RCLike.norm_conj]; ring
  -- Step 3: Cauchy-Schwarz: ‖⟪u,v⟫‖ ≤ ‖u‖·‖v‖
  have h_cs := norm_inner_le_norm (𝕜 := ℂ) u v
  -- Combine: (1/2)·‖⟪ψ,[A,B]ψ⟫‖ ≤ ‖⟪u,v⟫‖ ≤ ‖u‖·‖v‖
  linarith

/-! ### Time evolution (unitary group) -/

/-- The time-evolution operator U(t) = e^{-iHt/ℏ}.

    For a bounded Hamiltonian H, U(t) is the exponential map.
    For unbounded H, this requires Stone's theorem. -/
noncomputable def timeEvolution (H_op : Observable H) (t : ℝ) : H →L[ℂ] H :=
  NormedSpace.exp ((-Complex.I * ↑t) • H_op.op)

/-- The argument of the operator exponential in time evolution is skew-adjoint:
    star((-iHt) • A) = -(-iHt) • A when A is self-adjoint.
    This is the key ingredient for unitarity. -/
private lemma timeEvolution_arg_skewAdj (H_op : Observable H) (t : ℝ) :
    ((-Complex.I * ↑t) • H_op.op) ∈ skewAdjoint (H →L[ℂ] H) := by
  rw [skewAdjoint.mem_iff, star_smul, H_op.isSelfAdj.star_eq]
  simp [Complex.conj_ofReal, Complex.conj_I]

/-- NormedAlgebra ℚ instance for the operator algebra, needed for
    `exp_mem_unitary_of_mem_skewAdjoint`. -/
private noncomputable instance : NormedAlgebra ℚ (H →L[ℂ] H) :=
  NormedAlgebra.restrictScalars ℚ ℂ (H →L[ℂ] H)

/-- Time evolution is unitary: U(t)†U(t) = 1.

    Proof: The exponent −iHt is skew-adjoint (since H is self-adjoint
    and −i is purely imaginary), so exp(−iHt) is unitary by the
    Mathlib lemma `exp_mem_unitary_of_mem_skewAdjoint`. -/
theorem timeEvolution_unitary (H_op : Observable H) (t : ℝ) :
    (timeEvolution H_op t).adjoint * timeEvolution H_op t = 1 := by
  have hmem := NormedSpace.exp_mem_unitary_of_mem_skewAdjoint
    (timeEvolution_arg_skewAdj H_op t)
  rw [Unitary.mem_iff] at hmem
  simp only [ContinuousLinearMap.star_eq_adjoint] at hmem
  exact hmem.1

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
  -- DIFFICULTY: Hard -- requires differentiating operator exponentials
  -- STRATEGY: Compute d/dt ⟨U(t)ψ, A U(t)ψ⟩ using product rule and
  --   Leibniz rule for exp, then evaluate at t=0 using U(0) = I.
  --   The derivative of exp(tX) at t=0 is X, so d/dt⟨A⟩ = ⟨[A,H]⟩/i.
  -- REFERENCE: [Sakurai, *Modern Quantum Mechanics*](https://doi.org/10.1017/9781108587280), Ch. 2
  -- DEPENDENCIES: Needs HasDerivAt for NormedSpace.exp applied to operators

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry timeEvolution_unitary
assert_no_sorry uncertainty_principle
end PhysProof
-- ============================================================
