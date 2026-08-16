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

/- PLAIN
Picture every possible state of a quantum system as an arrow of exactly length one, pointing somewhere in a vast space of directions (the circle); this file pins down that picture, calling each such arrow a **QuantumState** and each fair measuring rule a self-adjoint **Observable**. It proves that the readings such a rule can give are always ordinary real numbers, that two perpendicular rules can never both be made perfectly sharp at once (squeeze one spread narrow and its partner must widen — the uncertainty principle is an exact tradeoff), and that letting time pass spins the arrow around the circle without ever stretching or shrinking it. It also honestly flags that one early statement of the 'how-averages-change-over-time' law was secretly trivial, and supplies the genuinely non-trivial version alongside.
confidence: 70
breaks: The two unequal spread-bars suggest a tradeoff but not the exact half-times-|commutator-expectation| bound; 'spin without stretch' hides the skew-adjoint generator, and a circle of unit arrows doesn't show why outcomes land on the real line.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="40" cy="40" r="23" stroke="var(--text2)"/>
  <circle cx="40" cy="40" r="1.8" fill="var(--text2)" stroke="var(--text2)"/>
  <line x1="40" y1="40" x2="58.5" y2="27" stroke="var(--green)" stroke-width="2.4"/>
  <polyline points="53.8,25.8 58.5,27 56.6,31.3" stroke="var(--green)"/>
  <path d="M 22 18.6 A 28 28 0 0 1 37.6 12.1" stroke="var(--green)"/>
  <polyline points="33.6,12.4 37.6,12.1 36.3,15.9" stroke="var(--green)"/>
  <line x1="24" y1="55" x2="44" y2="55" stroke="var(--amber)"/>
  <line x1="24" y1="52" x2="24" y2="58" stroke="var(--amber)"/>
  <line x1="44" y1="52" x2="44" y2="58" stroke="var(--amber)"/>
  <line x1="50" y1="48" x2="50" y2="58" stroke="var(--amber)"/>
  <line x1="47.5" y1="48" x2="52.5" y2="48" stroke="var(--amber)"/>
  <line x1="47.5" y1="58" x2="52.5" y2="58" stroke="var(--amber)"/>
</svg>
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
This file formalizes the mathematical backbone of quantum mechanics — how states live, how observables are measured, and how time evolves them — establishing the Hilbert space framework on which every quantum field theory is built. Following von Neumann's operator formulation with the functional-analytic rigor of Reed and Simon, it defines QuantumState as a unit vector in a complex Hilbert space, Observable as a bounded self-adjoint operator, and derives expectationValue, variance, stdDev, the commutator, and the Born-rule scaffolding. The headline results are all proved: Observable.spectrum_real (the spectrum of a self-adjoint operator is real), expectationValue_real (⟨ψ,Aψ⟩ has vanishing imaginary part), the Robertson uncertainty_principle (ΔA·ΔB ≥ ½|⟨[A,B]⟩|), timeEvolution_unitary (U(t)=exp(-iHt) is unitary via skew-adjointness and exp_mem_unitary_of_mem_skewAdjoint), and ehrenfest, linking expectation-value dynamics to the commutator with the Hamiltonian. The uncertainty proof is geometric: private lemmas norm_sq_shifted and stdDev_eq_norm_shifted recast standard deviations as norms of mean-shifted operator images, then commutator_inner_eq plus a triangle-inequality bound on z−conj(z) and Cauchy-Schwarz close it. These underpin experimental physics, from measurement limits in quantum computing to the classical limit Ehrenfest recovers. As to formalization status, the file is fully sorry-free and declares no local axioms; three theorems carry assert_no_sorry regression guards. The restriction to bounded operators means unbounded Hamiltonians live in the separate UnboundedOperator module where Stone's theorem applies.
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

/-- **The identity observable — the first named `Observable` producer in
the tree.** The s845 witness census (`make witness-census`) found
`Observable` quantified over at 55 binder sites across three files with
NO term-level producer anywhere: every theorem about observables ranged
over a type nothing inhabited by name. The identity operator — measure
"is the system there?", answer always 1 — is the canonical inhabitant,
self-adjoint for free, and universe-polymorphic in H, so it witnesses
inhabitation for every Hilbert space at once. -/
noncomputable def identityObservable : Observable H where
  op := 1
  isSelfAdj := IsSelfAdjoint.one (H →L[ℂ] H)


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

/-- The identity observable's expectation value is 1 in every state —
⟨ψ, 1ψ⟩ = ‖ψ‖² = 1. The witness is nondegenerate: it exercises
`expectationValue` on a concrete observable and pins the Born-rule
normalization. -/
theorem identityObservable_expectation (ψ : QuantumState H) :
    expectationValue identityObservable ψ = 1 := by
  unfold expectationValue identityObservable
  simp only [ContinuousLinearMap.one_apply]
  show RCLike.re (inner (𝕜 := ℂ) ψ.1 ψ.1) = 1
  rw [inner_self_eq_norm_sq]
  simp [ψ.2]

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

/-! ### General Ehrenfest theorem (non-degenerate)

The `ehrenfest` lemma above is, by construction, degenerate: its hypothesis
`IsSelfAdjoint (commutator A.op H_op.op)` forces `[A, H] = 0` (the commutator of
two bounded self-adjoint operators is skew-adjoint, and an operator that is both
self- and skew-adjoint vanishes), so it only ever speaks about the static case
`d⟨A⟩/dt = 0`.  The results below carry the genuinely *nonzero* right-hand side
and assume nothing about the commutator: they are the honest general Ehrenfest
theorem `d⟨A⟩/dt = (i/ℏ)⟨[H, A]⟩`, the operator-level Schrödinger equation it
rests on, and the expectation-value (real) corollary.  Units: `ℏ = 1`.
-/

-- The ℝ-module structure on `H` and on the operator algebra is global
-- (`NormedSpace.complexToReal`), but the ℝ-over-ℂ scalar-tower compatibility is not a
-- global instance; supply it (true by construction — `r •_ℝ x = (algebraMap ℝ ℂ r) •_ℂ x`).
private instance : IsScalarTower ℝ ℂ H := IsScalarTower.of_algebraMap_smul fun _ _ => rfl
private instance : IsScalarTower ℝ ℂ (H →L[ℂ] H) :=
  IsScalarTower.of_algebraMap_smul fun _ _ => rfl

/-- **Propagator Schrödinger equation.**  The time-evolution operator solves the
operator-valued ODE `dU/dt = -i · U(t) · H` (equivalently `-i · H · U(t)`, since
`U(t)` commutes with its generator).  Proved by the chain rule on
`U(t) = exp((-i·t) • H)`: the operator-exponential derivative
`hasDerivAt_exp_smul_const` composed with `t ↦ -i·t`. -/
theorem timeEvolution_hasDerivAt (H_op : Observable H) (t : ℝ) :
    HasDerivAt (fun s : ℝ => timeEvolution H_op s)
      ((-Complex.I) • (timeEvolution H_op t * H_op.op)) t := by
  -- reparametrise `U(s) = exp((-i·s)•H) = exp(s • B)` with real `s` and `B = (-i)•H`,
  -- so the real-scalar operator-exponential derivative applies directly.
  have hsmul : ∀ s : ℝ,
      (-Complex.I * (↑s : ℂ)) • H_op.op = s • ((-Complex.I) • H_op.op) := fun s => by
    rw [← smul_assoc, Complex.real_smul, mul_comm]
  have hexp : NormedSpace.exp (t • ((-Complex.I) • H_op.op)) = timeEvolution H_op t := by
    rw [timeEvolution, hsmul t]
  have key : (fun s : ℝ => timeEvolution H_op s)
      = fun s : ℝ => NormedSpace.exp (s • ((-Complex.I) • H_op.op)) := by
    funext s; rw [timeEvolution, hsmul s]
  rw [key, show ((-Complex.I) • (timeEvolution H_op t * H_op.op))
      = NormedSpace.exp (t • ((-Complex.I) • H_op.op)) * ((-Complex.I) • H_op.op) from by
        rw [hexp, mul_smul_comm]]
  exact hasDerivAt_exp_smul_const ((-Complex.I) • H_op.op) t

/-- Apply a (ℂ-linear) bounded operator `L` to a real-parametrised differentiable
curve: `d/dt L(g t) = L(g'(t))`.  The operator is ℂ-linear while the curve is
differentiated over ℝ, so we `restrictScalars ℝ` the operator to an ℝ-linear map (which
`HasDerivAt.clm_apply` accepts — it needs the operator over the *derivative* field ℝ). -/
private theorem hasDerivAt_clm_comp {F G : Type*} [NormedAddCommGroup F]
    [NormedSpace ℝ F] [NormedSpace ℂ F] [IsScalarTower ℝ ℂ F]
    [NormedAddCommGroup G] [NormedSpace ℝ G] [NormedSpace ℂ G] [IsScalarTower ℝ ℂ G]
    (L : F →L[ℂ] G) {g : ℝ → F} {g' : F} {t : ℝ} (hg : HasDerivAt g g' t) :
    HasDerivAt (fun s => L (g s)) (L g') t := by
  have h := (hasDerivAt_const t (L.restrictScalars ℝ)).clm_apply hg
  simpa using h

/-- `dU/dt` evaluated on a fixed state: `d/dt (U(t)ψ) = -i · H · (U(t)ψ)`.  This is
the Schrödinger equation `iℏ ∂ₜψ = Hψ` for the evolved state. -/
theorem timeEvolution_hasDerivAt_apply (H_op : Observable H) (ψ : QuantumState H) (t : ℝ) :
    HasDerivAt (fun s : ℝ => timeEvolution H_op s ψ.1)
      ((-Complex.I) • (H_op.op (timeEvolution H_op t ψ.1))) t := by
  -- `U(t)` commutes with its generator `H`, so `U(t)(Hψ) = H(U(t)ψ)`.
  have hC : Commute (timeEvolution H_op t) H_op.op := by
    change Commute (NormedSpace.exp ((-Complex.I * (↑t : ℂ)) • H_op.op)) H_op.op
    exact ((Commute.refl H_op.op).smul_left (-Complex.I * (↑t : ℂ))).exp_left
  have hcomm_U : timeEvolution H_op t (H_op.op ψ.1) = H_op.op (timeEvolution H_op t ψ.1) := by
    simpa [ContinuousLinearMap.mul_apply] using congr_fun (congr_arg DFunLike.coe hC.eq) ψ.1
  -- differentiate the operator curve, then evaluate at `ψ` via the application CLM
  have h0 := hasDerivAt_clm_comp (ContinuousLinearMap.apply ℂ H ψ.1)
    (timeEvolution_hasDerivAt H_op t)
  simp only [ContinuousLinearMap.apply_apply, ContinuousLinearMap.smul_apply,
    ContinuousLinearMap.mul_apply] at h0
  rwa [hcomm_U] at h0

/-- **Ehrenfest's theorem (general, non-degenerate form).**  For a bounded
self-adjoint Hamiltonian `H` and bounded observable `A`, the expectation value
in the Schrödinger-evolved state `ψ(t) = U(t)ψ` obeys
`d/dt ⟪ψ(t), A ψ(t)⟫ = i · ⟪ψ(t), [H, A] ψ(t)⟫`  (`ℏ = 1`).
No assumption is made on `[A, H]`; the right-hand side is genuinely nonzero
whenever `A` fails to commute with `H`.  This is the live derivative law the
degenerate `ehrenfest` above could not state. -/
theorem ehrenfest_general (A H_op : Observable H) (ψ : QuantumState H) (t : ℝ) :
    HasDerivAt
      (fun s : ℝ => inner (𝕜 := ℂ) (timeEvolution H_op s ψ.1) (A.op (timeEvolution H_op s ψ.1)))
      (Complex.I * inner (𝕜 := ℂ) (timeEvolution H_op t ψ.1)
        (commutator H_op.op A.op (timeEvolution H_op t ψ.1))) t := by
  have h_adjH : ContinuousLinearMap.adjoint H_op.op = H_op.op := by
    rw [← ContinuousLinearMap.star_eq_adjoint]; exact H_op.isSelfAdj
  -- the two component curves `s ↦ U(s)ψ` and `s ↦ A(U(s)ψ)`, and their derivatives
  have hf : HasDerivAt (fun s : ℝ => timeEvolution H_op s ψ.1)
      ((-Complex.I) • (H_op.op (timeEvolution H_op t ψ.1))) t :=
    timeEvolution_hasDerivAt_apply H_op ψ t
  have hAf : HasDerivAt (fun s : ℝ => A.op (timeEvolution H_op s ψ.1))
      (A.op ((-Complex.I) • (H_op.op (timeEvolution H_op t ψ.1)))) t :=
    hasDerivAt_clm_comp A.op hf
  -- the derivative produced by the product rule equals `i⟪ψ(t), [H,A]ψ(t)⟫`
  have key : Complex.I * inner (𝕜 := ℂ) (timeEvolution H_op t ψ.1)
        (commutator H_op.op A.op (timeEvolution H_op t ψ.1))
      = inner (𝕜 := ℂ) (timeEvolution H_op t ψ.1)
          (A.op ((-Complex.I) • (H_op.op (timeEvolution H_op t ψ.1))))
        + inner (𝕜 := ℂ) ((-Complex.I) • (H_op.op (timeEvolution H_op t ψ.1)))
          (A.op (timeEvolution H_op t ψ.1)) := by
    set U := timeEvolution H_op t ψ.1
    have hcomm_apply : commutator H_op.op A.op U = H_op.op (A.op U) - A.op (H_op.op U) := by
      simp only [commutator, ContinuousLinearMap.sub_apply, ContinuousLinearMap.mul_apply]
    have hHA : inner (𝕜 := ℂ) (H_op.op U) (A.op U) = inner (𝕜 := ℂ) U (H_op.op (A.op U)) := by
      have h := ContinuousLinearMap.adjoint_inner_left H_op.op (A.op U) U
      rwa [h_adjH] at h
    rw [hcomm_apply, inner_sub_right, map_smul, inner_smul_right, inner_smul_left, hHA]
    simp only [map_neg, Complex.conj_I, neg_neg]
    ring
  rw [key]
  exact hf.inner ℂ hAf

/-- The real expectation-value form of Ehrenfest: `d/dt ⟨A⟩_{ψ(t)} = Re(i⟪ψ(t),[H,A]ψ(t)⟫)`.
Obtained from `ehrenfest_general` by composing with the (ℝ-linear) real-part map.
Since `[H, A]` is skew-adjoint, the right-hand side is a real number. -/
theorem ehrenfest_general_expectation (A H_op : Observable H) (ψ : QuantumState H)
    (hevo : ∀ s, ‖timeEvolution H_op s ψ.1‖ = 1) (t : ℝ) :
    HasDerivAt (fun s : ℝ => expectationValue A ⟨timeEvolution H_op s ψ.1, hevo s⟩)
      (Complex.I * inner (𝕜 := ℂ) (timeEvolution H_op t ψ.1)
        (commutator H_op.op A.op (timeEvolution H_op t ψ.1))).re t := by
  have h := (hasDerivAt_const t Complex.reCLM).clm_apply (ehrenfest_general A H_op ψ t)
  simpa [expectationValue, Complex.reCLM_apply] using h

-- The general Ehrenfest law has the genuine commutator RHS, unlike the degenerate
-- `ehrenfest` whose hypothesis forces `[A, H] = 0` (so its RHS is always `0`).
#check @ehrenfest_general
#check @ehrenfest_general_expectation

/-! ### Survival amplitude and the Mandelstam–Tamm evolution speed

The Mandelstam–Tamm quantum-speed-limit inequality `τ·ΔE ≥ πℏ/2` is proved by
differentiating the **survival amplitude** `A(t) = ⟪ψ, U(t)ψ⟫` — the overlap of the
time-evolved state with the initial state — and bounding how fast its modulus can
decay.  The results below construct that amplitude as a Lean object, prove its
evolution law `A'(t) = -i⟪ψ, H U(t)ψ⟫` (the `ehrenfest_general` companion with the
*fixed* state `ψ` frozen in the conjugate-linear first slot), the initial slope
`A'(0) = -i⟨H⟩`, and the **Anandan–Aharonov constant-speed identity**
`‖d/dt(U(t)ψ)‖ = ‖Hψ‖` — the evolved state traverses Hilbert space at a constant
rate fixed by the energy spread.  Units: `ℏ = 1`.

SCOPE (prose corrected s797 — 2026-08-06 audit: code had outrun the
documentation; this block previously called the cos² bound "the remaining
work"): the results in this section are the *substrate bricks*, and the
Mandelstam–Tamm inequality itself is ALSO proved, further down in this file
(s700): the cos² bound `|A(t)|² ≥ cos²(ΔE·t)` for `ΔE·t ≤ π/2` is
`survivalProbability_ge_cosSq`, and the speed limit `π/2 ≤ ΔE·τ` at
orthogonalization is `orthogonalization_time_bound` — both closed via the
geodesic (arccos) bound `arccos_survivalProbability_le`, not the `arcsin`
integration this comment once named.  The energy-*mean* Margolus–Levitin bound
is a distinct inequality and stays the asserted axiom
`margolus_levitin_action_lower_bound_axiom` (`MathLibDebt.lean`).  (The
companion node `MandelstamTammConstant` derives the saturation *constant*
`π/2`; the general Ehrenfest bridge its docstring once named as the missing
first piece is now `ehrenfest_general`, s696.) -/

/-- The **survival amplitude** `A(t) = ⟪ψ, U(t)ψ⟫`: the overlap of the time-evolved
state with the initial state.  Its modulus-squared `|A(t)|²` is the survival
probability that the Mandelstam–Tamm bound governs. -/
noncomputable def survivalAmplitude (H_op : Observable H) (ψ : QuantumState H) (t : ℝ) : ℂ :=
  inner (𝕜 := ℂ) ψ.1 (timeEvolution H_op t ψ.1)

/-- `U(0) = 1`: time evolution by zero is the identity (the operator exponential of `0`). -/
private lemma timeEvolution_zero (H_op : Observable H) : timeEvolution H_op 0 = 1 := by
  unfold timeEvolution
  simp [NormedSpace.exp_zero]

/-- The survival amplitude starts at `1`: `A(0) = ⟪ψ, ψ⟫ = ‖ψ‖² = 1`. -/
theorem survivalAmplitude_zero (H_op : Observable H) (ψ : QuantumState H) :
    survivalAmplitude H_op ψ 0 = 1 := by
  unfold survivalAmplitude
  rw [timeEvolution_zero, ContinuousLinearMap.one_apply, inner_self_eq_norm_sq_to_K, ψ.2]
  norm_num

/-- **Survival-amplitude evolution law.**  `d/dt ⟪ψ, U(t)ψ⟫ = -i⟪ψ, H U(t)ψ⟫`.  Only
the second factor is differentiated — the fixed initial state `ψ` sits in the
conjugate-linear first slot — the survival-amplitude companion of `ehrenfest_general`
(an independent product-rule derivation, not a special case, with the initial state
held fixed in the first slot).  This is the derivative the MT bound integrates. -/
theorem survivalAmplitude_hasDerivAt (H_op : Observable H) (ψ : QuantumState H) (t : ℝ) :
    HasDerivAt (survivalAmplitude H_op ψ)
      (-Complex.I * inner (𝕜 := ℂ) ψ.1 (H_op.op (timeEvolution H_op t ψ.1))) t := by
  have hf : HasDerivAt (fun _ : ℝ => ψ.1) 0 t := hasDerivAt_const t ψ.1
  have hg : HasDerivAt (fun s : ℝ => timeEvolution H_op s ψ.1)
      ((-Complex.I) • (H_op.op (timeEvolution H_op t ψ.1))) t :=
    timeEvolution_hasDerivAt_apply H_op ψ t
  have h := hf.inner ℂ hg
  simpa only [survivalAmplitude, inner_smul_right, inner_zero_left, add_zero] using h

/-- The **initial slope** of the survival amplitude is `-i⟨H⟩`: `A'(0) = -i·⟨H⟩_ψ`.
A corollary of `survivalAmplitude_hasDerivAt` at `t = 0` with the reality of
`⟪ψ, Hψ⟫` (so it equals `⟨H⟩` as a complex number). -/
theorem survivalAmplitude_hasDerivAt_zero (H_op : Observable H) (ψ : QuantumState H) :
    HasDerivAt (survivalAmplitude H_op ψ)
      (-Complex.I * (expectationValue H_op ψ : ℂ)) 0 := by
  have h := survivalAmplitude_hasDerivAt H_op ψ 0
  rw [timeEvolution_zero] at h
  simp only [ContinuousLinearMap.one_apply] at h
  have hreal : inner (𝕜 := ℂ) ψ.1 (H_op.op ψ.1) = (expectationValue H_op ψ : ℂ) := by
    apply Complex.ext
    · simp [expectationValue]
    · simp [expectationValue_real H_op ψ]
  rwa [hreal] at h

/-- Time evolution preserves inner products: `⟪U(t)x, U(t)y⟫ = ⟪x, y⟫` (it is
unitary, `U(t)†U(t) = 1`). -/
theorem timeEvolution_inner_map (H_op : Observable H) (t : ℝ) (x y : H) :
    inner (𝕜 := ℂ) (timeEvolution H_op t x) (timeEvolution H_op t y)
      = inner (𝕜 := ℂ) x y := by
  have hkey : (timeEvolution H_op t).adjoint (timeEvolution H_op t x) = x := by
    have h := congr_fun (congr_arg DFunLike.coe (timeEvolution_unitary H_op t)) x
    simpa [ContinuousLinearMap.mul_apply] using h
  rw [← ContinuousLinearMap.adjoint_inner_left (timeEvolution H_op t) y
        (timeEvolution H_op t x), hkey]

/-- Time evolution is an isometry: `‖U(t)x‖ = ‖x‖`. -/
theorem timeEvolution_isometry (H_op : Observable H) (t : ℝ) (x : H) :
    ‖timeEvolution H_op t x‖ = ‖x‖ := by
  rw [norm_eq_sqrt_re_inner (𝕜 := ℂ) (timeEvolution H_op t x),
      norm_eq_sqrt_re_inner (𝕜 := ℂ) x, timeEvolution_inner_map]

/-- **Constant evolution speed.**  For any state vector `x`, the norm of the velocity
`d/dt(U(t)x) = -i·H·U(t)x` (the derivative from `timeEvolution_hasDerivAt_apply`,
at `x = ψ.1`) equals `‖Hx‖` for every `t` — the evolved state traverses Hilbert
space at a *constant* rate `‖Hx‖ = √⟨H²⟩` (the phase-inclusive speed).  The canonical
Anandan–Aharonov **projective** speed is `ΔE = ‖(H − ⟨H⟩)x‖` (this file's `stdDev`,
via `stdDev_eq_norm_shifted`) — the same identity applied to the mean-shifted
Hamiltonian `H − ⟨H⟩`; that `ΔE` corollary is `timeEvolution_projective_speed`
below (s698). -/
theorem timeEvolution_speed (H_op : Observable H) (x : H) (t : ℝ) :
    ‖(-Complex.I) • (H_op.op (timeEvolution H_op t x))‖ = ‖H_op.op x‖ := by
  have hcomm : H_op.op (timeEvolution H_op t x)
      = timeEvolution H_op t (H_op.op x) := by
    have hC : Commute (timeEvolution H_op t) H_op.op := by
      change Commute (NormedSpace.exp ((-Complex.I * (↑t : ℂ)) • H_op.op)) H_op.op
      exact ((Commute.refl H_op.op).smul_left (-Complex.I * (↑t : ℂ))).exp_left
    simpa [ContinuousLinearMap.mul_apply] using
      (congr_fun (congr_arg DFunLike.coe hC.eq) x).symm
  rw [hcomm, norm_smul, timeEvolution_isometry]
  simp [Complex.norm_I]

/-- **Constant projective (Anandan–Aharonov) speed.**  The rate at which the *ray*
`[U(t)ψ]` moves in projective Hilbert space under the Fubini–Study metric — the
norm of the velocity component orthogonal to the current state — is the energy
spread `ΔE = stdDev H ψ`, and it is *constant* in `t`.  Concretely
`‖(H − ⟨H⟩)·U(t)ψ‖ = ΔE`.

Proof: the mean-shifted Hamiltonian `H − ⟨H⟩·1` commutes with the propagator
`U(t)` (because `H` does), so the shifted velocity at time `t` is `U(t)` applied to
the shifted *initial* state; isometry then carries its norm back to `t = 0`, where
`stdDev_eq_norm_shifted` identifies it with `ΔE`.  (The mean `⟨H⟩` is conserved, so
the shift may legitimately be taken in the initial state for every `t`.)

This is the *projective* companion of `timeEvolution_speed`: that lemma's
*phase-inclusive* speed is `‖Hψ‖ = √⟨H²⟩`, whereas this one is the gauge-invariant
`ΔE = √(⟨H²⟩ − ⟨H⟩²)` — the same identity applied to `H − ⟨H⟩` instead of `H`.  It is
the geodesic-length ingredient of the Mandelstam–Tamm cos² survival bound: the
Fubini–Study arc length the state sweeps out up to time `t` is `∫₀ᵗ ΔE = ΔE·t`, and
`arccos|A(t)| ≤ ΔE·t` is the remaining (multi-session) analytic step.  Units: `ℏ = 1`. -/
theorem timeEvolution_projective_speed (H_op : Observable H) (ψ : QuantumState H) (t : ℝ) :
    ‖H_op.op (timeEvolution H_op t ψ.1)
        - (↑(expectationValue H_op ψ) : ℂ) • timeEvolution H_op t ψ.1‖
      = stdDev H_op ψ := by
  -- `H` commutes with its own propagator `U(t)` (same Commute.exp_left lever as
  -- `timeEvolution_speed`), so it passes through `U(t)`.
  have hcomm : H_op.op (timeEvolution H_op t ψ.1)
      = timeEvolution H_op t (H_op.op ψ.1) := by
    have hC : Commute (timeEvolution H_op t) H_op.op := by
      change Commute (NormedSpace.exp ((-Complex.I * (↑t : ℂ)) • H_op.op)) H_op.op
      exact ((Commute.refl H_op.op).smul_left (-Complex.I * (↑t : ℂ))).exp_left
    simpa [ContinuousLinearMap.mul_apply] using
      (congr_fun (congr_arg DFunLike.coe hC.eq) ψ.1).symm
  -- the mean-shifted velocity at time `t` is `U(t)` applied to the mean-shifted
  -- *initial* state — `U(t)` is ℂ-linear, so it distributes over the `(H − ⟨H⟩)` shift.
  have hshift : H_op.op (timeEvolution H_op t ψ.1)
        - (↑(expectationValue H_op ψ) : ℂ) • timeEvolution H_op t ψ.1
      = timeEvolution H_op t
          (H_op.op ψ.1 - (↑(expectationValue H_op ψ) : ℂ) • ψ.1) := by
    rw [map_sub, map_smul, hcomm]
  rw [hshift, timeEvolution_isometry]
  exact (stdDev_eq_norm_shifted H_op ψ).symm

/-- **The survival amplitude is a contraction:** `|A(t)| ≤ 1`.  The overlap of a
unit state with its unitary evolute never exceeds `1` — Cauchy–Schwarz
(`norm_inner_le_norm`) bounds `|⟪ψ, U(t)ψ⟫|` by `‖ψ‖·‖U(t)ψ‖`, and both factors are
`1` (`ψ` is a unit vector; `U(t)` is an isometry).  This is what makes the
Fubini–Study angle `arccos|A(t)|` the MT bound integrates well-defined, and it bounds
the survival probability into `[0, 1]`. -/
theorem survivalAmplitude_norm_le_one (H_op : Observable H) (ψ : QuantumState H) (t : ℝ) :
    ‖survivalAmplitude H_op ψ t‖ ≤ 1 := by
  unfold survivalAmplitude
  calc ‖inner (𝕜 := ℂ) ψ.1 (timeEvolution H_op t ψ.1)‖
      ≤ ‖ψ.1‖ * ‖timeEvolution H_op t ψ.1‖ := norm_inner_le_norm _ _
    _ = 1 := by rw [timeEvolution_isometry, ψ.2]; ring

/-- The **survival probability** `P(t) = |A(t)|²`: the probability of finding the
system back in its initial state at time `t`.  This is the quantity the
Mandelstam–Tamm quantum-speed-limit bounds from below by `cos²(ΔE·t)` (for
`ΔE·t ≤ π/2`); `survivalAmplitude` is its amplitude. -/
noncomputable def survivalProbability (H_op : Observable H) (ψ : QuantumState H) (t : ℝ) : ℝ :=
  ‖survivalAmplitude H_op ψ t‖ ^ 2

/-- The survival probability starts at `1`: `P(0) = |A(0)|² = 1`. -/
theorem survivalProbability_zero (H_op : Observable H) (ψ : QuantumState H) :
    survivalProbability H_op ψ 0 = 1 := by
  unfold survivalProbability
  rw [survivalAmplitude_zero]
  simp

/-- The survival probability is nonnegative: `0 ≤ P(t)` (it is a squared modulus).
With `survivalProbability_le_one` this brackets `P(t) ∈ [0, 1]` — the band the
Mandelstam–Tamm `cos²(ΔE·t)` lower bound lives inside. -/
theorem survivalProbability_nonneg (H_op : Observable H) (ψ : QuantumState H) (t : ℝ) :
    0 ≤ survivalProbability H_op ψ t := by
  unfold survivalProbability
  positivity

/-- The survival probability is a genuine probability: `P(t) ≤ 1` (from `|A(t)| ≤ 1`).
The Mandelstam–Tamm bound `P(t) ≥ cos²(ΔE·t)` squeezes it from below; this is the
matching upper bound. -/
theorem survivalProbability_le_one (H_op : Observable H) (ψ : QuantumState H) (t : ℝ) :
    survivalProbability H_op ψ t ≤ 1 := by
  unfold survivalProbability
  exact pow_le_one₀ (norm_nonneg _) (survivalAmplitude_norm_le_one H_op ψ t)

/-- **Closing transfer for the cos² survival bound** (pure real analysis,
route-agnostic).  If the Fubini–Study angle `arccos r` of a modulus `r ∈ [-1,1]` is
at most an angle `θ ∈ [0, π/2]`, then `cos²θ ≤ r²`.  This is the *final* reduction of
the Mandelstam–Tamm bound: once a future session establishes
`arccos‖A(t)‖ ≤ ΔE·t` (the projective geodesic ≤ path-length step), instantiating
`r := ‖A(t)‖` (in `[0,1]` by `survivalAmplitude_norm_le_one`) and `θ := ΔE·t` yields
`P(t) = ‖A(t)‖² ≥ cos²(ΔE·t)` directly.  Proof: `cos` is antitone on `[0,π]`, so
`cos θ ≤ cos (arccos r) = r`; with `cos θ ≥ 0` on `[0,π/2]`, squaring preserves the
inequality (`nlinarith`).  The `θ ≤ π/2` hypothesis is load-bearing — drop it and the
square step fails for `θ ∈ (π/2, π]` where `cos θ < 0`. -/
theorem cosSq_le_of_arccos_le {r θ : ℝ} (hr1 : -1 ≤ r) (hr2 : r ≤ 1)
    (hθ0 : 0 ≤ θ) (hθ : θ ≤ Real.pi / 2) (hang : Real.arccos r ≤ θ) :
    Real.cos θ ^ 2 ≤ r ^ 2 := by
  have hθπ : θ ≤ Real.pi := by have := Real.pi_pos; linarith
  have hmono : Real.cos θ ≤ Real.cos (Real.arccos r) :=
    Real.cos_le_cos_of_nonneg_of_le_pi (Real.arccos_nonneg r) hθπ hang
  rw [Real.cos_arccos hr1 hr2] at hmono
  have hcos0 : 0 ≤ Real.cos θ := Real.cos_nonneg_of_mem_Icc ⟨by linarith, hθ⟩
  nlinarith [hmono, hcos0]

/-- **Pythagorean split of the survival amplitude.**  Decomposing the evolved state
`U(t)ψ` into its component along the initial ray and the part orthogonal to it,
`‖U(t)ψ − A(t)·ψ‖² = 1 − |A(t)|²`.  Geometrically `|A(t)| = cos(FS-angle)` and this
orthogonal remainder has norm `sin(FS-angle) = √(1 − |A(t)|²)` — the factor that
appears in the projective derivative inequality `|d‖A‖/dt| ≤ ΔE·√(1 − ‖A‖²)`, the
analytic heart of the cos² bound still to come.  Proof: `norm_sub_sq` plus
`⟪U(t)ψ, A(t)·ψ⟫ = A(t)·conj A(t) = |A(t)|²` (real) and the isometry/unit-norm facts. -/
theorem survivalAmplitude_orthogonal_norm (H_op : Observable H) (ψ : QuantumState H) (t : ℝ) :
    ‖timeEvolution H_op t ψ.1 - (survivalAmplitude H_op ψ t) • ψ.1‖ ^ 2
      = 1 - ‖survivalAmplitude H_op ψ t‖ ^ 2 := by
  have hiso : ‖timeEvolution H_op t ψ.1‖ = 1 := by rw [timeEvolution_isometry, ψ.2]
  have hcross_re : RCLike.re (inner (𝕜 := ℂ) (timeEvolution H_op t ψ.1)
        (survivalAmplitude H_op ψ t • ψ.1)) = ‖survivalAmplitude H_op ψ t‖ ^ 2 := by
    rw [inner_smul_right,
        show inner (𝕜 := ℂ) (timeEvolution H_op t ψ.1) ψ.1
          = starRingEnd ℂ (survivalAmplitude H_op ψ t) from by
          rw [survivalAmplitude, ← inner_conj_symm],
        RCLike.mul_conj]
    norm_cast
  rw [@norm_sub_sq ℂ, hcross_re, hiso, norm_smul, ψ.2]
  ring

/-- **The mean-shifted velocity is orthogonal to the state:** `⟪(H − ⟨H⟩)ψ, ψ⟫ = 0`.
Subtracting the mean energy makes `(H − ⟨H⟩)ψ` the component of `Hψ` perpendicular to
`ψ` — the conserved-energy fact `⟨H − ⟨H⟩⟩ = 0` expressed as a genuine orthogonality.
This is the support lemma that turns the Cauchy–Schwarz step in the (forthcoming)
`|d‖A‖/dt| ≤ ΔE·√(1 − ‖A‖²)` bound into the projective `ΔE` factor rather than the
phase-inclusive `√⟨H²⟩` one. -/
theorem shifted_velocity_orthogonal (H_op : Observable H) (ψ : QuantumState H) :
    inner (𝕜 := ℂ) (H_op.op ψ.1 - (↑(expectationValue H_op ψ) : ℂ) • ψ.1) ψ.1 = 0 := by
  have hreal : inner (𝕜 := ℂ) ψ.1 (H_op.op ψ.1) = (↑(expectationValue H_op ψ) : ℂ) := by
    apply Complex.ext
    · simp [expectationValue]
    · simp [expectationValue_real H_op ψ]
  have h1 : inner (𝕜 := ℂ) (H_op.op ψ.1) ψ.1 = (↑(expectationValue H_op ψ) : ℂ) := by
    rw [← inner_conj_symm, hreal, Complex.conj_ofReal]
  have h2 : inner (𝕜 := ℂ) ψ.1 ψ.1 = (1 : ℂ) := by
    rw [inner_self_eq_norm_sq_to_K, ψ.2]; norm_num
  rw [inner_sub_left, inner_smul_left, h1, h2, Complex.conj_ofReal]
  ring

/-- **The survival probability is differentiable**, with
`d/dt P(t) = 2·⟪A(t), A'(t)⟫_ℝ` (the real inner product of the survival amplitude with
its derivative).  Immediate from `HasDerivAt.norm_sq` applied to
`survivalAmplitude_hasDerivAt`, since `P = ‖A·‖²`.  This is the first genuinely
*analytic* (as opposed to algebraic) brick of the Mandelstam–Tamm `cos²` interior:
the rate at which the survival probability changes is now a differentiable quantity
with an explicit derivative. -/
theorem survivalProbability_hasDerivAt (H_op : Observable H) (ψ : QuantumState H) (t : ℝ) :
    HasDerivAt (survivalProbability H_op ψ)
      (2 * inner (𝕜 := ℝ) (survivalAmplitude H_op ψ t)
        (-Complex.I * inner (𝕜 := ℂ) ψ.1 (H_op.op (timeEvolution H_op t ψ.1)))) t := by
  have h := (survivalAmplitude_hasDerivAt H_op ψ t).norm_sq
  simpa [survivalProbability] using h

/-- **Mandelstam–Tamm rate inequality** (the analytic heart): the survival
probability changes no faster than the energy spread allows,
`|d/dt P(t)| ≤ 2·ΔE·√(P(t)·(1 − P(t)))`.  This is the differential inequality the
quantum-speed-limit integrates — bound the derivative value `2⟪A(t), A'(t)⟫_ℝ` from
`survivalProbability_hasDerivAt`.

The proof is the textbook geometric argument made rigorous: write
`A'(t) = -i⟪ψ, H U(t)ψ⟫`, split `H = (H − ⟨H⟩) + ⟨H⟩`.  The mean-energy `⟨H⟩` part is a
pure phase — it contributes `-i⟨H⟩|A(t)|²`, which is purely imaginary, so it drops
from the *real* inner product `⟪A, A'⟫_ℝ = Re(A'·conj A)`.  What remains is the
mean-shifted part `⟪ψ, (H−⟨H⟩)U(t)ψ⟫ = ⟪(H−⟨H⟩)ψ, U(t)ψ⟫`; since `(H−⟨H⟩)ψ ⟂ ψ`
(`shifted_velocity_orthogonal`) only the component of `U(t)ψ` orthogonal to `ψ`
survives, and Cauchy–Schwarz against it gives `‖(H−⟨H⟩)ψ‖·‖U(t)ψ − A·ψ‖ = ΔE·√(1−P)`
(`stdDev_eq_norm_shifted` × `survivalAmplitude_orthogonal_norm`).  Multiplying by the
`|A(t)| = √P` from `conj A` closes it.  The next (multi-session) step substitutes
`P = cos²θ` and integrates this to `arccos√P ≤ ΔE·t`, which `cosSq_le_of_arccos_le`
turns into the `cos²` survival bound. -/
theorem survivalProbability_deriv_abs_le (H_op : Observable H) (ψ : QuantumState H) (t : ℝ) :
    |2 * inner (𝕜 := ℝ) (survivalAmplitude H_op ψ t)
        (-Complex.I * inner (𝕜 := ℂ) ψ.1 (H_op.op (timeEvolution H_op t ψ.1)))|
      ≤ 2 * stdDev H_op ψ
          * Real.sqrt (survivalProbability H_op ψ t * (1 - survivalProbability H_op ψ t)) := by
  have core : |inner (𝕜 := ℝ) (survivalAmplitude H_op ψ t)
        (-Complex.I * inner (𝕜 := ℂ) ψ.1 (H_op.op (timeEvolution H_op t ψ.1)))|
      ≤ stdDev H_op ψ
          * Real.sqrt (survivalProbability H_op ψ t * (1 - survivalProbability H_op ψ t)) := by
    set Ut := timeEvolution H_op t ψ.1 with hUt
    set A := survivalAmplitude H_op ψ t with hA
    set e := (↑(expectationValue H_op ψ) : ℂ) with he
    set s := H_op.op ψ.1 - e • ψ.1 with hs
    set r := Ut - A • ψ.1 with hr
    set P := survivalProbability H_op ψ t with hP
    have hPA : P = ‖A‖ ^ 2 := by rw [hP, hA]; rfl
    have hPnn : 0 ≤ P := by rw [hP]; exact survivalProbability_nonneg H_op ψ t
    have hsnorm : ‖s‖ = stdDev H_op ψ := (stdDev_eq_norm_shifted H_op ψ).symm
    have hrnorm : ‖r‖ = Real.sqrt (1 - P) := by
      have h := survivalAmplitude_orthogonal_norm H_op ψ t
      rw [hPA, ← h, Real.sqrt_sq (norm_nonneg _)]
    have hAnorm : ‖A‖ = Real.sqrt P := by rw [hPA, Real.sqrt_sq (norm_nonneg _)]
    have hsψ : inner (𝕜 := ℂ) s ψ.1 = 0 := by rw [hs]; exact shifted_velocity_orthogonal H_op ψ
    have hAeq : A = inner (𝕜 := ℂ) ψ.1 Ut := by rw [hA, hUt, survivalAmplitude]
    have hsUt : inner (𝕜 := ℂ) s Ut = inner (𝕜 := ℂ) s r := by
      rw [hr, inner_sub_right, inner_smul_right, hsψ, mul_zero, sub_zero]
    have hHUt : inner (𝕜 := ℂ) ψ.1 (H_op.op Ut) = inner (𝕜 := ℂ) s Ut + e * A := by
      have hadj : ContinuousLinearMap.adjoint H_op.op = H_op.op := by
        rw [← ContinuousLinearMap.star_eq_adjoint]; exact H_op.isSelfAdj
      have hHself : inner (𝕜 := ℂ) (H_op.op ψ.1) Ut = inner (𝕜 := ℂ) ψ.1 (H_op.op Ut) := by
        rw [← ContinuousLinearMap.adjoint_inner_left H_op.op Ut ψ.1, hadj]
      rw [hs, inner_sub_left, inner_smul_left, hHself, hAeq,
          show (starRingEnd ℂ) e = e from by rw [he]; exact Complex.conj_ofReal _]
      ring
    have hbridge : inner (𝕜 := ℝ) A (-Complex.I * inner (𝕜 := ℂ) ψ.1 (H_op.op Ut))
        = ((-Complex.I * inner (𝕜 := ℂ) ψ.1 (H_op.op Ut)) * starRingEnd ℂ A).re := by
      rw [real_inner_eq_re_inner ℂ, RCLike.inner_apply]; rfl
    have hD : (-Complex.I * inner (𝕜 := ℂ) ψ.1 (H_op.op Ut)) * starRingEnd ℂ A
        = -Complex.I * inner (𝕜 := ℂ) s r * starRingEnd ℂ A
          + (-Complex.I * e * (A * starRingEnd ℂ A)) := by
      rw [hHUt, hsUt]; ring
    have h2 : (-Complex.I * e * (A * starRingEnd ℂ A)).re = 0 := by
      rw [Complex.mul_conj, he]; simp
    have hreD : ((-Complex.I * inner (𝕜 := ℂ) ψ.1 (H_op.op Ut)) * starRingEnd ℂ A).re
        = (-Complex.I * inner (𝕜 := ℂ) s r * starRingEnd ℂ A).re := by
      rw [hD, Complex.add_re, h2, add_zero]
    rw [hbridge, hreD]
    calc |(-Complex.I * inner (𝕜 := ℂ) s r * starRingEnd ℂ A).re|
        ≤ ‖-Complex.I * inner (𝕜 := ℂ) s r * starRingEnd ℂ A‖ := Complex.abs_re_le_norm _
      _ = ‖inner (𝕜 := ℂ) s r‖ * ‖A‖ := by
          rw [norm_mul, norm_mul, norm_neg, Complex.norm_I, one_mul, RCLike.norm_conj]
      _ ≤ (stdDev H_op ψ * Real.sqrt (1 - P)) * Real.sqrt P := by
          apply mul_le_mul _ (le_of_eq hAnorm) (norm_nonneg _)
            (by rw [← hsnorm, ← hrnorm]; positivity)
          rw [← hsnorm, ← hrnorm]; exact norm_inner_le_norm _ _
      _ = stdDev H_op ψ * Real.sqrt (P * (1 - P)) := by rw [Real.sqrt_mul hPnn]; ring
  rw [abs_mul, abs_two, mul_assoc]
  exact mul_le_mul_of_nonneg_left core (by norm_num)

#check @survivalAmplitude_hasDerivAt
#check @survivalAmplitude_hasDerivAt_zero
#check @timeEvolution_speed
#check @timeEvolution_projective_speed
#check @survivalAmplitude_norm_le_one
#check @survivalProbability_le_one
#check @cosSq_le_of_arccos_le
#check @survivalAmplitude_orthogonal_norm
#check @shifted_velocity_orthogonal
#check @survivalProbability_hasDerivAt
#check @survivalProbability_deriv_abs_le

-- ============================================================
-- Mandelstam–Tamm quantum speed limit: integrating the rate inequality
-- (Gröwall / arccos comparison) to the survival bound `P(t) ≥ cos²(ΔE·t)`
-- and the orthogonalization-time bound `τ·ΔE ≥ π/2`.
-- ============================================================

open Filter Topology Set in
/-- The energy spread is nonnegative (it is a norm via `stdDev_eq_norm_shifted`). -/
theorem stdDev_nonneg (A : Observable H) (ψ : QuantumState H) : 0 ≤ stdDev A ψ :=
  Real.sqrt_nonneg _

open Filter Topology Set in
/-- `P(t)` is continuous (it has a derivative everywhere by
`survivalProbability_hasDerivAt`). -/
theorem survivalProbability_continuous (H_op : Observable H) (ψ : QuantumState H) :
    Continuous (survivalProbability H_op ψ) :=
  continuous_iff_continuousAt.2 fun t => (survivalProbability_hasDerivAt H_op ψ t).continuousAt

open Filter Topology Set in
/-- **Interior derivative of the Fubini–Study angle.**  On the open lobe `0 < P(t) < 1`,
the angle `θ(t) = arccos √P(t)` is differentiable and its rate is bounded by the energy
spread, `|θ'(t)| ≤ ΔE`.  Chain rule (`hasDerivAt_arccos` ∘ `HasDerivAt.sqrt` ∘
`survivalProbability_hasDerivAt`) gives `θ'(t) = −P'(t)/(2√(P(1−P)))`; the rate inequality
`survivalProbability_deriv_abs_le` (`|P'| ≤ 2ΔE√(P(1−P))`) then pins `|θ'| ≤ ΔE`.  This is the
smooth-interior half of the boundary estimate the Mandelstam–Tamm fencing argument needs. -/
theorem survivalAngle_hasDerivAt_lobe (H_op : Observable H) (ψ : QuantumState H) (t : ℝ)
    (hpos : 0 < survivalProbability H_op ψ t) (hlt : survivalProbability H_op ψ t < 1) :
    ∃ d : ℝ, HasDerivAt (fun s => Real.arccos (Real.sqrt (survivalProbability H_op ψ s))) d t
      ∧ |d| ≤ stdDev H_op ψ := by
  set P := survivalProbability H_op ψ with hPdef
  set D := 2 * inner (𝕜 := ℝ) (survivalAmplitude H_op ψ t)
        (-Complex.I * inner (𝕜 := ℂ) ψ.1 (H_op.op (timeEvolution H_op t ψ.1))) with hDdef
  have hP : HasDerivAt P D t := survivalProbability_hasDerivAt H_op ψ t
  have hPt_ne : P t ≠ 0 := ne_of_gt hpos
  have hsqrt : HasDerivAt (fun s => Real.sqrt (P s)) (D / (2 * Real.sqrt (P t))) t :=
    hP.sqrt hPt_ne
  have hsPt_pos : 0 < Real.sqrt (P t) := Real.sqrt_pos.mpr hpos
  have hsPt_ne1 : Real.sqrt (P t) ≠ 1 := by
    intro h
    have : P t = 1 := by
      have := Real.sq_sqrt hpos.le
      rw [h] at this; simpa using this.symm
    linarith
  have hsPt_ne_neg1 : Real.sqrt (P t) ≠ -1 := by
    have := hsPt_pos; intro h; rw [h] at this; linarith
  have harccos : HasDerivAt Real.arccos
      (-(1 / Real.sqrt (1 - (Real.sqrt (P t)) ^ 2))) (Real.sqrt (P t)) :=
    Real.hasDerivAt_arccos hsPt_ne_neg1 hsPt_ne1
  have hcomp := harccos.comp t hsqrt
  have hsq : (Real.sqrt (P t)) ^ 2 = P t := Real.sq_sqrt hpos.le
  have h1mP_pos : 0 < 1 - P t := by linarith
  have hs1mP_pos : 0 < Real.sqrt (1 - P t) := Real.sqrt_pos.mpr h1mP_pos
  refine ⟨-(1 / Real.sqrt (1 - (Real.sqrt (P t)) ^ 2)) * (D / (2 * Real.sqrt (P t))), ?_, ?_⟩
  · simpa [Function.comp] using hcomp
  · rw [hsq]
    have hbound : |D| ≤ 2 * stdDev H_op ψ * Real.sqrt (P t * (1 - P t)) := by
      have := survivalProbability_deriv_abs_le H_op ψ t
      simpa [hDdef, hPdef] using this
    have hsplit : Real.sqrt (P t * (1 - P t)) = Real.sqrt (P t) * Real.sqrt (1 - P t) :=
      Real.sqrt_mul hpos.le _
    have habs : |(-(1 / Real.sqrt (1 - P t)) * (D / (2 * Real.sqrt (P t))))|
        = |D| / (2 * Real.sqrt (P t) * Real.sqrt (1 - P t)) := by
      rw [abs_mul, abs_neg, abs_div, abs_div]
      rw [abs_of_pos hs1mP_pos, abs_of_pos (by positivity : (0:ℝ) < 2 * Real.sqrt (P t))]
      rw [abs_one]
      field_simp
    rw [habs]
    rw [div_le_iff₀ (by positivity)]
    calc |D| ≤ 2 * stdDev H_op ψ * Real.sqrt (P t * (1 - P t)) := hbound
      _ = stdDev H_op ψ * (2 * Real.sqrt (P t) * Real.sqrt (1 - P t)) := by
          rw [hsplit]; ring

open Filter Topology Set in
/-- **Local nonlinear Grönwall at a revival point** (the analytic core).  From a time `x`
where the survival probability has fully revived (`P(x) = 1`), the orthogonal-component norm
`√(1 − P(z)) = sin θ(z)` grows no faster than `ΔE·(z − x)`.  Mathlib has no nonlinear
(Osgood/Bihari) Grönwall, so this is proved directly: back up to the last revival
`m = sSup {s ∈ [x,z] : P s = 1}` (closed, so `P m = 1`), on `(m, z]` the function `√(1−P)` is
differentiable with `|derivative| ≤ ΔE` (the rate inequality divided by `2√(1−P)`), and a
segment mean-value bound on `[m+ε, z]` followed by `ε → 0⁺` gives `√(1−P(z)) ≤ ΔE·(z−m) ≤
ΔE·(z−x)`.  This is the piece that the smooth interior brick cannot reach — `√(1−P)` (equally,
`arccos √P`) is the non-differentiable endpoint exactly where `P = 1`. -/
theorem sqrt_one_sub_survivalProbability_le (H_op : Observable H) (ψ : QuantumState H) {x z : ℝ}
    (hP1 : survivalProbability H_op ψ x = 1) (hxz : x ≤ z) :
    Real.sqrt (1 - survivalProbability H_op ψ z) ≤ stdDev H_op ψ * (z - x) := by
  set P := survivalProbability H_op ψ with hPdef
  set ΔE := stdDev H_op ψ with hΔE
  have hΔE0 : 0 ≤ ΔE := stdDev_nonneg H_op ψ
  set g : ℝ → ℝ := fun s => Real.sqrt (1 - P s) with hg_def
  have hP_cont : Continuous P := survivalProbability_continuous H_op ψ
  have hg_cont : Continuous g := Real.continuous_sqrt.comp (continuous_const.sub hP_cont)
  have hg_brick : ∀ s, P s < 1 → ∃ d, HasDerivAt g d s ∧ |d| ≤ ΔE := by
    intro s hs
    have hPs_nn : 0 ≤ P s := survivalProbability_nonneg H_op ψ s
    have h1mP_pos : 0 < 1 - P s := by linarith
    have hP_d : HasDerivAt P
        (2 * inner (𝕜 := ℝ) (survivalAmplitude H_op ψ s)
          (-Complex.I * inner (𝕜 := ℂ) ψ.1 (H_op.op (timeEvolution H_op s ψ.1)))) s :=
      survivalProbability_hasDerivAt H_op ψ s
    set D := 2 * inner (𝕜 := ℝ) (survivalAmplitude H_op ψ s)
          (-Complex.I * inner (𝕜 := ℂ) ψ.1 (H_op.op (timeEvolution H_op s ψ.1))) with hD
    have hbound : |D| ≤ 2 * ΔE * Real.sqrt (P s * (1 - P s)) :=
      survivalProbability_deriv_abs_le H_op ψ s
    have h1mP_d : HasDerivAt (fun u => 1 - P u) (-D) s := by
      simpa using (hasDerivAt_const s (1:ℝ)).sub hP_d
    have hg_d : HasDerivAt g (-D / (2 * Real.sqrt (1 - P s))) s :=
      h1mP_d.sqrt (ne_of_gt h1mP_pos)
    refine ⟨-D / (2 * Real.sqrt (1 - P s)), hg_d, ?_⟩
    have hs1mP_pos : 0 < Real.sqrt (1 - P s) := Real.sqrt_pos.mpr h1mP_pos
    have hsplit : Real.sqrt (P s * (1 - P s)) = Real.sqrt (P s) * Real.sqrt (1 - P s) :=
      Real.sqrt_mul hPs_nn _
    have hsqrtPs_le : Real.sqrt (P s) ≤ 1 := by
      rw [show (1:ℝ) = Real.sqrt 1 from Real.sqrt_one.symm]
      exact Real.sqrt_le_sqrt (survivalProbability_le_one H_op ψ s)
    rw [abs_div, abs_neg, abs_of_pos (by positivity : (0:ℝ) < 2 * Real.sqrt (1 - P s))]
    rw [div_le_iff₀ (by positivity)]
    calc |D| ≤ 2 * ΔE * Real.sqrt (P s * (1 - P s)) := hbound
      _ = 2 * ΔE * (Real.sqrt (P s) * Real.sqrt (1 - P s)) := by rw [hsplit]
      _ ≤ 2 * ΔE * (1 * Real.sqrt (1 - P s)) := by gcongr
      _ = ΔE * (2 * Real.sqrt (1 - P s)) := by ring
  rcases eq_or_lt_of_le hxz with rfl | hxz'
  · rw [hP1]; simp
  · set S := Icc x z ∩ {s | P s = 1} with hS_def
    have hSne : S.Nonempty := ⟨x, ⟨left_mem_Icc.mpr hxz, hP1⟩⟩
    have hSclosed : IsClosed S := isClosed_Icc.inter (isClosed_eq hP_cont continuous_const)
    have hSbdd : BddAbove S := bddAbove_Icc.mono inter_subset_left
    set m := sSup S with hm_def
    have hmS : m ∈ S := hSclosed.csSup_mem hSne hSbdd
    have hxm : x ≤ m := hmS.1.1
    have hmz : m ≤ z := hmS.1.2
    have hPm : P m = 1 := hmS.2
    have hgm : g m = 0 := by show Real.sqrt (1 - P m) = 0; rw [hPm, sub_self, Real.sqrt_zero]
    have hPlt_on : ∀ s, m < s → s ≤ z → P s < 1 := by
      intro s hms hsz
      rcases lt_or_eq_of_le (survivalProbability_le_one H_op ψ s) with h | h
      · exact h
      · exact absurd (le_csSup hSbdd ⟨⟨le_trans hxm hms.le, hsz⟩, h⟩) (by linarith)
    rcases eq_or_lt_of_le hmz with hmeqz | hmz'
    · show Real.sqrt (1 - P z) ≤ ΔE * (z - x)
      have hPz1 : P z = 1 := by rw [← hmeqz]; exact hPm
      rw [hPz1, sub_self, Real.sqrt_zero]
      exact mul_nonneg hΔE0 (by linarith)
    · have hbound_eps : ∀ ε, 0 < ε → ε < z - m →
          g z ≤ g (m + ε) + ΔE * (z - (m + ε)) := by
        intro ε hε hεz
        have hmε_z : m + ε ≤ z := by linarith
        have hmε_lt_z : m + ε < z := by linarith
        have huniq : UniqueDiffOn ℝ (Icc (m + ε) z) := uniqueDiffOn_Icc hmε_lt_z
        have hPlt_seg : ∀ s ∈ Icc (m + ε) z, P s < 1 := fun s hs =>
          hPlt_on s (by linarith [hs.1]) hs.2
        have hDiff : DifferentiableOn ℝ g (Icc (m + ε) z) := by
          intro s hs
          obtain ⟨d, hd, _⟩ := hg_brick s (hPlt_seg s hs)
          exact hd.differentiableAt.differentiableWithinAt
        have hbd : ∀ s ∈ Ico (m + ε) z, ‖derivWithin g (Icc (m + ε) z) s‖ ≤ ΔE := by
          intro s hs
          obtain ⟨d, hd, hdle⟩ := hg_brick s (hPlt_seg s (Ico_subset_Icc_self hs))
          rw [(hd.hasDerivWithinAt).derivWithin (huniq s (Ico_subset_Icc_self hs)),
            Real.norm_eq_abs]
          exact hdle
        have hmvt := norm_image_sub_le_of_norm_deriv_le_segment hDiff hbd z
          (right_mem_Icc.mpr hmε_z)
        rw [Real.norm_eq_abs] at hmvt
        have : g z - g (m + ε) ≤ ΔE * (z - (m + ε)) := (le_abs_self _).trans hmvt
        linarith
      have hlim : Tendsto (fun ε => g (m + ε) + ΔE * (z - (m + ε))) (𝓝[>] 0)
          (𝓝 (ΔE * (z - m))) := by
        have h1 : Tendsto (fun ε => g (m + ε)) (𝓝[>] (0:ℝ)) (𝓝 (g m)) := by
          have hc : Continuous (fun ε => g (m + ε)) :=
            hg_cont.comp (continuous_const.add continuous_id)
          have := (hc.tendsto 0).mono_left (nhdsWithin_le_nhds (s := Set.Ioi (0:ℝ)))
          simpa using this
        have h2 : Tendsto (fun ε => ΔE * (z - (m + ε))) (𝓝[>] (0:ℝ))
            (𝓝 (ΔE * (z - m))) := by
          have hc : Continuous (fun ε : ℝ => ΔE * (z - (m + ε))) := by fun_prop
          have := (hc.tendsto 0).mono_left (nhdsWithin_le_nhds (s := Set.Ioi (0:ℝ)))
          simpa using this
        rw [hgm] at h1
        have := h1.add h2
        rwa [zero_add] at this
      have hev : ∀ᶠ ε in 𝓝[>] (0:ℝ), g z ≤ g (m + ε) + ΔE * (z - (m + ε)) := by
        have hzm : (0:ℝ) < z - m := by linarith
        have hp : ∀ᶠ ε in 𝓝[>] (0:ℝ), (0:ℝ) < ε := eventually_mem_nhdsWithin
        have hq : ∀ᶠ ε in 𝓝[>] (0:ℝ), ε < z - m :=
          (eventually_of_mem (Iio_mem_nhds hzm) fun ε h => h).filter_mono nhdsWithin_le_nhds
        filter_upwards [hp, hq] with ε hε hεz using hbound_eps ε hε hεz
      have hgz_le : g z ≤ ΔE * (z - m) := ge_of_tendsto hlim hev
      show Real.sqrt (1 - P z) ≤ ΔE * (z - x)
      calc Real.sqrt (1 - P z) = g z := rfl
        _ ≤ ΔE * (z - m) := hgz_le
        _ ≤ ΔE * (z - x) := by apply mul_le_mul_of_nonneg_left (by linarith) hΔE0

open Filter Topology Set in
/-- **Boundary estimate at a revival point** (`P = 1`).  Where the survival probability has
fully revived, the right-hand lower Dini slope of the Fubini–Study angle `θ = arccos √P` is
still bounded by the energy spread `ΔE`.  `arccos √·` is non-differentiable exactly here, so
this is reduced to the local Grönwall via `θ ≤ tan θ` (`Real.le_tan`) and
`tan(arccos √P z) = √(1 − P z)/√(P z)` (`Real.tan_arccos`): near `x` the modulus `√P → 1`, so
`θ(z) ≤ √(1−P z)/√(P z) ≤ ΔE(z−x)/√(P z)` and the slope tends below any `r > ΔE`. -/
theorem survivalAngle_right_slope_le_at_one (H_op : Observable H) (ψ : QuantumState H) (x : ℝ)
    (hP1 : survivalProbability H_op ψ x = 1) (r : ℝ) (hr : stdDev H_op ψ < r) :
    ∃ᶠ z in 𝓝[>] x,
      slope (fun s => Real.arccos (Real.sqrt (survivalProbability H_op ψ s))) x z < r := by
  set P := survivalProbability H_op ψ with hPdef
  set ΔE := stdDev H_op ψ with hΔE
  have hr0 : 0 < r := lt_of_le_of_lt (stdDev_nonneg H_op ψ) hr
  have hsqrtP_cont : Continuous (fun s => Real.sqrt (P s)) :=
    Real.continuous_sqrt.comp (survivalProbability_continuous H_op ψ)
  have htend : Tendsto (fun s => Real.sqrt (P s)) (𝓝 x) (𝓝 1) := by
    have hval : Real.sqrt (P x) = 1 := by rw [hP1, Real.sqrt_one]
    have hc := hsqrtP_cont.continuousAt (x := x)
    rw [← hval]
    exact hc.tendsto
  have hΔEr : ΔE / r < 1 := by rw [div_lt_one hr0]; exact hr
  have hev1 : ∀ᶠ s in 𝓝 x, ΔE / r < Real.sqrt (P s) := htend.eventually_const_lt hΔEr
  have hev2 : ∀ᶠ s in 𝓝 x, (0 : ℝ) < Real.sqrt (P s) :=
    htend.eventually_const_lt (by positivity)
  apply Filter.Eventually.frequently
  have hev1' := hev1.filter_mono (nhdsWithin_le_nhds (s := Ioi x))
  have hev2' := hev2.filter_mono (nhdsWithin_le_nhds (s := Ioi x))
  have hevz : ∀ᶠ z in 𝓝[>] x, x < z := eventually_mem_nhdsWithin
  filter_upwards [hev1', hev2', hevz] with z hz1 hz2 hzx
  have hzx0 : 0 < z - x := by linarith
  have hsPz_pos : 0 < Real.sqrt (P z) := hz2
  have hfz_lt : Real.arccos (Real.sqrt (P z)) < Real.pi / 2 := by
    rw [Real.arccos_lt_pi_div_two]; exact hsPz_pos
  have hfz_nonneg : 0 ≤ Real.arccos (Real.sqrt (P z)) := Real.arccos_nonneg _
  have htan : Real.arccos (Real.sqrt (P z)) ≤ Real.sqrt (1 - P z) / Real.sqrt (P z) := by
    have h := Real.le_tan hfz_nonneg hfz_lt
    rw [Real.tan_arccos] at h
    rwa [Real.sq_sqrt (survivalProbability_nonneg H_op ψ z)] at h
  have hfx0 : Real.arccos (Real.sqrt (P x)) = 0 := by
    rw [hP1, Real.sqrt_one, Real.arccos_one]
  have hgron : Real.sqrt (1 - P z) ≤ ΔE * (z - x) :=
    sqrt_one_sub_survivalProbability_le H_op ψ hP1 hzx.le
  rw [slope_def_field]
  simp only [hfx0, sub_zero]
  rw [div_lt_iff₀ hzx0]
  have hstep : Real.arccos (Real.sqrt (P z)) * Real.sqrt (P z) ≤ ΔE * (z - x) := by
    calc Real.arccos (Real.sqrt (P z)) * Real.sqrt (P z)
        ≤ (Real.sqrt (1 - P z) / Real.sqrt (P z)) * Real.sqrt (P z) :=
          mul_le_mul_of_nonneg_right htan hsPz_pos.le
      _ = Real.sqrt (1 - P z) := by field_simp
      _ ≤ ΔE * (z - x) := hgron
  have hΔE_lt : ΔE < r * Real.sqrt (P z) := by
    have h := (div_lt_iff₀ hr0).mp hz1
    linarith
  have hchain : Real.arccos (Real.sqrt (P z)) * Real.sqrt (P z)
      < (r * (z - x)) * Real.sqrt (P z) := by
    calc Real.arccos (Real.sqrt (P z)) * Real.sqrt (P z)
        ≤ ΔE * (z - x) := hstep
      _ < (r * Real.sqrt (P z)) * (z - x) := mul_lt_mul_of_pos_right hΔE_lt hzx0
      _ = (r * (z - x)) * Real.sqrt (P z) := by ring
  exact lt_of_mul_lt_mul_right hchain hsPz_pos.le

open Filter Topology Set in
/-- **Mandelstam–Tamm geodesic bound** — the projective distance integral of the rate
inequality.  The Fubini–Study angle `arccos ‖A(t)‖ = arccos √P(t)` between the initial state
and its evolute never exceeds the energy spread times elapsed time, `arccos √P(t) ≤ ΔE·t` for
`t ≥ 0`.  Proof: the fencing theorem `image_le_of_liminf_slope_right_le_deriv_boundary` against
the straight barrier `B(t) = ΔE·t`, whose right-slope hypothesis `liminf-slope θ ≤ ΔE` is
verified by the value of `P`: the orthogonal floor `P = 0` (θ at its ceiling `π/2`, slope `≤ 0`),
the revival `P = 1` (`survivalAngle_right_slope_le_at_one`), and the smooth interior `0 < P < 1`
(`survivalAngle_hasDerivAt_lobe`, `|θ'| ≤ ΔE`). -/
theorem arccos_survivalProbability_le (H_op : Observable H) (ψ : QuantumState H) {t : ℝ}
    (ht : 0 ≤ t) :
    Real.arccos (Real.sqrt (survivalProbability H_op ψ t)) ≤ stdDev H_op ψ * t := by
  set f : ℝ → ℝ := fun s => Real.arccos (Real.sqrt (survivalProbability H_op ψ s)) with hf_def
  set ΔE := stdDev H_op ψ with hΔE
  have key : ∀ ⦃x⦄, x ∈ Icc 0 t → f x ≤ ΔE * x := by
    apply image_le_of_liminf_slope_right_le_deriv_boundary
        (f := f) (B := fun s => ΔE * s) (B' := fun _ => ΔE)
    · exact (Real.continuous_arccos.comp
        (Real.continuous_sqrt.comp (survivalProbability_continuous H_op ψ))).continuousOn
    · simp only [hf_def, survivalProbability_zero, Real.sqrt_one, Real.arccos_one, mul_zero,
        le_refl]
    · exact (continuous_const.mul continuous_id).continuousOn
    · intro x _
      simpa using (((hasDerivAt_id x).const_mul ΔE).hasDerivWithinAt :
        HasDerivWithinAt _ _ (Ici x) x)
    · intro x _ r hr
      rcases eq_or_lt_of_le (survivalProbability_nonneg H_op ψ x) with hP0 | hPpos
      · apply Filter.Eventually.frequently
        apply eventually_nhdsWithin_of_forall
        intro z hz
        have hzx : x < z := hz
        rw [slope_def_field]
        have hfx : f x = Real.pi / 2 := by
          simp only [hf_def, ← hP0, Real.sqrt_zero, Real.arccos_zero]
        have hfz_le : f z ≤ Real.pi / 2 := by
          simp only [hf_def]
          rw [show Real.pi / 2 = Real.arccos 0 from (Real.arccos_zero).symm]
          exact Real.arccos_le_arccos (Real.sqrt_nonneg _)
        have hnum : f z - f x ≤ 0 := by rw [hfx]; linarith
        have hden : 0 < z - x := by linarith
        have hquot : (f z - f x) / (z - x) ≤ 0 := div_nonpos_iff.mpr (Or.inr ⟨hnum, hden.le⟩)
        have hr0 : 0 ≤ ΔE := stdDev_nonneg H_op ψ
        linarith [hr, hquot]
      · rcases eq_or_lt_of_le (survivalProbability_le_one H_op ψ x) with hP1 | hPlt
        · exact survivalAngle_right_slope_le_at_one H_op ψ x hP1 r hr
        · obtain ⟨d, hd, hdle⟩ := survivalAngle_hasDerivAt_lobe H_op ψ x hPpos hPlt
          have hdr : d < r := lt_of_le_of_lt ((le_abs_self d).trans hdle) hr
          exact (hd.hasDerivWithinAt).liminf_right_slope_le hdr
  have := key (Set.right_mem_Icc.mpr ht)
  simpa [hf_def] using this

open Filter Topology Set in
/-- **Mandelstam–Tamm survival bound** `P(t) ≥ cos²(ΔE·t)` for `ΔE·t ≤ π/2`: the survival
probability stays above the squared cosine of the geodesic angle the energy spread permits.
Immediate from the geodesic bound `arccos √P(t) ≤ ΔE·t` and the closing transfer
`cosSq_le_of_arccos_le`. -/
theorem survivalProbability_ge_cosSq (H_op : Observable H) (ψ : QuantumState H) {t : ℝ}
    (ht : 0 ≤ t) (htπ : stdDev H_op ψ * t ≤ Real.pi / 2) :
    Real.cos (stdDev H_op ψ * t) ^ 2 ≤ survivalProbability H_op ψ t := by
  have hgeo := arccos_survivalProbability_le H_op ψ ht
  have hPnn := survivalProbability_nonneg H_op ψ t
  have hr2 : Real.sqrt (survivalProbability H_op ψ t) ≤ 1 := by
    rw [show (1 : ℝ) = Real.sqrt 1 from Real.sqrt_one.symm]
    exact Real.sqrt_le_sqrt (survivalProbability_le_one H_op ψ t)
  have h0θ : 0 ≤ stdDev H_op ψ * t := mul_nonneg (stdDev_nonneg H_op ψ) ht
  have hcs := cosSq_le_of_arccos_le (r := Real.sqrt (survivalProbability H_op ψ t))
    (θ := stdDev H_op ψ * t)
    (by have := Real.sqrt_nonneg (survivalProbability H_op ψ t); linarith) hr2 h0θ htπ hgeo
  rwa [Real.sq_sqrt hPnn] at hcs

open Filter Topology Set in
/-- **The Mandelstam–Tamm quantum speed limit** `τ·ΔE ≥ π/2`: a state needs at least
`π/(2·ΔE)` to reach an orthogonal (perfectly distinguishable) state.  If the survival
probability vanishes at time `τ` (`P(τ) = 0`, orthogonality), then `π/2 ≤ ΔE·τ`.  Proof: the
geodesic bound at `τ` reads `arccos √0 = arccos 0 = π/2 ≤ ΔE·τ`.

This is the energy-*variance* (Mandelstam–Tamm 1945) form of the quantum speed limit, distinct
from the energy-*mean* (Margolus–Levitin) bound `⟨E⟩·τ ≥ π/2` carried separately as the asserted
`margolus_levitin_action_lower_bound_axiom`; the two are independent inequalities. -/
theorem orthogonalization_time_bound (H_op : Observable H) (ψ : QuantumState H) {τ : ℝ}
    (hτ : 0 ≤ τ) (horth : survivalProbability H_op ψ τ = 0) :
    Real.pi / 2 ≤ stdDev H_op ψ * τ := by
  have hgeo := arccos_survivalProbability_le H_op ψ hτ
  rwa [horth, Real.sqrt_zero, Real.arccos_zero] at hgeo

#check @stdDev_nonneg
#check @survivalAngle_hasDerivAt_lobe
#check @sqrt_one_sub_survivalProbability_le
#check @survivalAngle_right_slope_le_at_one
#check @arccos_survivalProbability_le
#check @survivalProbability_ge_cosSq
#check @orthogonalization_time_bound

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry timeEvolution_unitary
assert_no_sorry uncertainty_principle
assert_no_sorry ehrenfest
assert_no_sorry timeEvolution_hasDerivAt
assert_no_sorry identityObservable_expectation
assert_no_sorry timeEvolution_hasDerivAt_apply
assert_no_sorry ehrenfest_general
assert_no_sorry ehrenfest_general_expectation
assert_no_sorry survivalAmplitude_zero
assert_no_sorry survivalAmplitude_hasDerivAt
assert_no_sorry survivalAmplitude_hasDerivAt_zero
assert_no_sorry timeEvolution_inner_map
assert_no_sorry timeEvolution_isometry
assert_no_sorry timeEvolution_speed
assert_no_sorry timeEvolution_projective_speed
assert_no_sorry survivalAmplitude_norm_le_one
assert_no_sorry survivalProbability_zero
assert_no_sorry survivalProbability_nonneg
assert_no_sorry survivalProbability_le_one
assert_no_sorry cosSq_le_of_arccos_le
assert_no_sorry survivalAmplitude_orthogonal_norm
assert_no_sorry shifted_velocity_orthogonal
assert_no_sorry survivalProbability_hasDerivAt
assert_no_sorry survivalProbability_deriv_abs_le
assert_no_sorry stdDev_nonneg
assert_no_sorry survivalProbability_continuous
assert_no_sorry survivalAngle_hasDerivAt_lobe
assert_no_sorry sqrt_one_sub_survivalProbability_le
assert_no_sorry survivalAngle_right_slope_le_at_one
assert_no_sorry arccos_survivalProbability_le
assert_no_sorry survivalProbability_ge_cosSq
assert_no_sorry orthogonalization_time_bound
end PhysProof
-- ============================================================
