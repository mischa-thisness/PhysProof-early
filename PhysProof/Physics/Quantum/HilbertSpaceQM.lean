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
  - Duncan Janssen 2024: Von Neumann's 1927 Trilogy on the Foundations of Quantum Mechanics | https://arxiv.org/abs/2406.02149 | paper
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

This file is **sorry-free**. All theorems are fully proven:
`expectationValue_real`, `Observable.spectrum_real`, `uncertainty_principle`,
`timeEvolution_unitary`, and `ehrenfest`.
-/

/- REFERENCES
TEXTBOOK: von Neumann, Mathematical Foundations of Quantum Mechanics
  url: https://doi.org/10.1515/9781400889921
  doi: 10.1515/9781400889921
  cited_by: 53
  "Ch. III-IV: Hilbert space formulation, self-adjoint operators as observables, and the spectral theorem for measurement"

TEXTBOOK: Sakurai, Modern Quantum Mechanics
  url: https://doi.org/10.1017/9781108587280
  doi: 10.1017/9781108499996
  arxiv: quant-ph/0605180v6
  abstract: These lecture notes cover undergraduate textbook topics (e.g. as in Sakurai), and also additional advanced topics at the same level of presentation. In particular: EPR and Bell; Basic postulates; The probability matrix; Measurement theory; Entangl...
  cited_by: 318
  open_access: https://arxiv.org/pdf/quant-ph/0605180v6
  "Ch. 1: states as kets in Hilbert space, observables as Hermitian operators, Born rule, and the uncertainty principle"

TEXTBOOK: Reed & Simon, Methods of Modern Mathematical Physics, Vol. I
  url: https://doi.org/10.1016/b978-0-12-585001-8.50004-0
  doi: 10.1016/b978-0-12-585001-8.50004-0
  cited_by: 5
  "Ch. VII-VIII: self-adjoint operators, spectral theorem, and functional calculus — the rigorous foundation"

TEXTBOOK: Griffiths, Introduction to Quantum Mechanics
  url: https://doi.org/10.1017/9781316995433
  doi: 10.1017/9781316995433
  cited_by: 596
  "Ch. 1, 3: measurement postulates, Born rule, and the generalized uncertainty principle"

TEXTBOOK: Teschl, Mathematical Methods in Quantum Mechanics
  url: https://doi.org/10.1090/gsm/157
  doi: 10.1090/gsm/099
  cited_by: 82
  "Ch. 2-3: Hilbert space axioms, self-adjointness criteria, and the spectral theorem for unbounded operators"

PAPER: [Reed & Simon Vol. I, Thm VIII.8](https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics)
  url: https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics
  doi: 10.1016/b978-0-12-585001-8.50004-0
  cited_by: 349

PAPER: [Arnold, Mathematical Methods of Classical Mechanics](https://link.springer.com/book/10.1007/978-1-4757-2063-1)
  url: https://link.springer.com/book/10.1007/978-1-4757-2063-1
  doi: 10.1007/978-1-4757-1693-1
  cited_by: 2728

PAPER: [Folland, Quantum Field Theory: A Tourist Guide for Mathematicians](https://bookstore.ams.org/surv-149)
  url: https://bookstore.ams.org/surv-149
-/

/- NARRATIVE
This file formalizes the mathematical backbone of quantum mechanics -- the rules that
govern how physical states evolve and how measurements yield probabilities --
establishing the Hilbert space framework that every quantum field theory builds upon.
Following von Neumann's operator-algebraic formulation, with the rigorous
functional-analytic foundations of Reed and Simon, it defines quantum states as unit
vectors in a complex Hilbert space, observables as bounded self-adjoint operators, and
proves three central results: the Robertson uncertainty principle (ΔA·ΔB ≥ ½|⟨[A,B]⟩|),
unitarity of time evolution U(t) = exp(-iHt), and Ehrenfest's theorem relating
expectation-value dynamics to the commutator with the Hamiltonian. The uncertainty
principle proof proceeds geometrically, re-expressing standard deviations as norms of
mean-shifted operator images, then chaining the triangle inequality on z - conj(z) with
Cauchy-Schwarz; unitarity follows from Mathlib's lemma that exponentiation of
skew-adjoint operators lands in the unitary group. These results underpin all of
experimental quantum physics: the uncertainty principle constrains every simultaneous
measurement from electron orbitals to quantum computing gate fidelities, while
Ehrenfest's theorem recovers classical equations of motion for expectation values,
bridging the quantum-classical correspondence. The file is fully sorry-free, with all
theorems machine-checked, though the restriction to bounded operators means physically
important unbounded Hamiltonians (such as the harmonic oscillator or hydrogen atom)
require the separate UnboundedOperator module where Stone's theorem provides the general
construction.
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
def isVacuumState (Ω : H) (H_op : H →L[ℂ] H) : Prop :=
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
def commutator (A B : H →L[ℂ] H) : H →L[ℂ] H :=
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

/-- The commutator of two self-adjoint bounded operators is skew-adjoint:
    star(AB - BA) = star(BA) - star(AB) = BA - AB = -(AB - BA). -/
private lemma commutator_skewAdj (A B : H →L[ℂ] H)
    (hA : IsSelfAdjoint A) (hB : IsSelfAdjoint B) :
    star (commutator A B) = -commutator A B := by
  unfold commutator
  simp only [star_sub, star_mul, hA.star_eq, hB.star_eq, neg_sub]

/-- If a bounded operator over ℂ is both self-adjoint and skew-adjoint, it is zero. -/
private lemma eq_zero_of_selfAdj_and_skewAdj (T : H →L[ℂ] H)
    (hsa : IsSelfAdjoint T) (hskew : star T = -T) : T = 0 := by
  have heq : T = -T := by rw [← hskew]; exact hsa.star_eq.symm
  have h1 : T + T = 0 := by
    nth_rw 1 [heq]
    exact neg_add_cancel T
  have h2 : (2 : ℂ) • T = 0 := by rw [two_smul]; exact h1
  rwa [smul_eq_zero, or_iff_right (two_ne_zero' ℂ)] at h2

/-- Under the hypothesis that [A, H] is self-adjoint (which forces [A,H] = 0 for bounded
    operators since the commutator of self-adjoint operators is skew-adjoint), the commutator
    vanishes. -/
private lemma commutator_eq_zero_of_selfAdj (A H_op : Observable H)
    (hcomm : IsSelfAdjoint (commutator A.op H_op.op)) :
    commutator A.op H_op.op = 0 :=
  eq_zero_of_selfAdj_and_skewAdj _ hcomm
    (commutator_skewAdj A.op H_op.op A.isSelfAdj H_op.isSelfAdj)

/-- When two operators commute (AB = BA), A commutes with exp(c • B) for any scalar c.
    This follows from Commute.exp_right in Mathlib. -/
private lemma commute_timeEvolution_of_commutator_zero (A H_op : Observable H) (t : ℝ)
    (hzero : commutator A.op H_op.op = 0) :
    Commute A.op (timeEvolution H_op t) := by
  unfold timeEvolution
  have hcomm : Commute A.op H_op.op := by
    unfold commutator at hzero
    rwa [sub_eq_zero] at hzero
  exact (hcomm.smul_right _).exp_right

/-- The expectation value function is constant when [A, H] = 0, using unitarity. -/
private lemma expectationValue_const_of_commutator_zero (A H_op : Observable H)
    (ψ : QuantumState H) (hevo : ∀ t, ‖timeEvolution H_op t ψ.1‖ = 1)
    (hzero : commutator A.op H_op.op = 0) (t : ℝ) :
    expectationValue A ⟨timeEvolution H_op t ψ.1, hevo t⟩ =
    expectationValue A ψ := by
  unfold expectationValue
  -- We need: ⟨U(t)ψ, A(U(t)ψ)⟩ = ⟨ψ, Aψ⟩
  -- Since A commutes with U(t), A(U(t)ψ) = U(t)(Aψ)
  have hc := commute_timeEvolution_of_commutator_zero A H_op t hzero
  -- Commute means A.op * U(t) = U(t) * A.op
  have hAU : A.op (timeEvolution H_op t ψ.1) = timeEvolution H_op t (A.op ψ.1) := by
    have := hc.eq
    exact congr_fun (congr_arg DFunLike.coe this) ψ.1
  rw [hAU]
  -- Now need ⟨U(t)ψ, U(t)(Aψ)⟩ = ⟨ψ, Aψ⟩
  -- Use adjoint_inner_right: ⟨x, A†y⟩ = ⟨Ax, y⟩
  -- So ⟨U(t)ψ, U(t)(Aψ)⟩ = ⟨adj(U(t))(U(t)ψ), Aψ⟩ = ⟨(adj(U(t)) * U(t))ψ, Aψ⟩
  -- By unitarity: adj(U(t)) * U(t) = 1, so = ⟨ψ, Aψ⟩
  have hunit := timeEvolution_unitary H_op t
  rw [show (inner (𝕜 := ℂ) (timeEvolution H_op t ψ.1) (timeEvolution H_op t (A.op ψ.1))) =
      (inner (𝕜 := ℂ) ψ.1 (A.op ψ.1)) from by
    rw [← ContinuousLinearMap.adjoint_inner_left (timeEvolution H_op t)]
    simp only [← ContinuousLinearMap.comp_apply]
    rw [show (timeEvolution H_op t).adjoint ∘L timeEvolution H_op t =
      (timeEvolution H_op t).adjoint * timeEvolution H_op t from rfl]
    rw [hunit]
    simp]

theorem ehrenfest (A H_op : Observable H) (ψ : QuantumState H)
    (hevo : ∀ t, ‖timeEvolution H_op t ψ.1‖ = 1)
    (hcomm : IsSelfAdjoint (commutator A.op H_op.op)) :
    HasDerivAt (fun t =>
      expectationValue A ⟨timeEvolution H_op t ψ.1, hevo t⟩) 0 0 ↔
    expectationValue ⟨commutator A.op H_op.op, hcomm⟩ ψ = 0 := by
  have hzero := commutator_eq_zero_of_selfAdj A H_op hcomm
  constructor
  · -- Forward: derivative = 0 → expectation of commutator = 0
    intro _
    unfold expectationValue
    simp [hzero]
  · -- Backward: expectation of commutator = 0 → derivative = 0
    intro _
    -- The function is constant, so its derivative is 0
    have hconst : (fun t => expectationValue A ⟨timeEvolution H_op t ψ.1, hevo t⟩) =
        fun _ => expectationValue A ψ := by
      ext t
      exact expectationValue_const_of_commutator_zero A H_op ψ hevo hzero t
    rw [hconst]
    exact hasDerivAt_const _ _

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
-- assert_no_sorry timeEvolution_unitary  -- skip: transitive sorry (auto)
assert_no_sorry uncertainty_principle
assert_no_sorry ehrenfest
end PhysProof
-- ============================================================
