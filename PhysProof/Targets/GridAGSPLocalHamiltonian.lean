/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: grid_agsp_local_hamiltonian
label: Grid AGSP Local Hamiltonian Cut-Rank Calculus
domain: quantum_info
phase: 6
difficulty: medium
blocks: grid_area_law
blockedBy: grid_agsp
desc: Pure-kernel operator cut-rank calculus across a bipartition (A, A^c), degree-m Richardson spectral-gap filter AGSP bounds from boundary bond decompositions, and non-product entangled Bell-dimer AGSP positive controls on L = 2, q = 2.
relevance: Connects local gapped Hamiltonians H = H_bulk + sum_{e in dA} h_e directly to quantitative IsCutOperatorAGSP certificates: decoupled bulk terms H_A x 1 + 1 x H_{A^c} merge with identity shifts at operator cut-rank <= 2, boundary-crossing bonds add |dA| * d_bond, and m-step Richardson filters contract (C . Omega)^perp exponentially with cut-rank <= (2 + |dA| * d_bond)^m. Validated on genuinely entangled Bell-dimer Hamiltonians (S(rho_A) = log 2 > 0) in 100% pure kernel while keeping uniform_area_law_unconditional honestly open.
ref: Arad, Kitaev, Landau & Vazirani (2013); Anshu, Arad & Vidick (2022); Hastings (2007)
url: https://arxiv.org/abs/1301.1162
links:
  - Arad, Kitaev, Landau, Vazirani, An area law and sub-exponential algorithm for 1D systems (2013) | https://arxiv.org/abs/1301.1162 | paper
  - Anshu, Arad, Vidick, Entanglement area law for 2D frustrated-free spin systems (2022) | https://arxiv.org/abs/2010.06522 | paper
  - Hastings, An area law for one-dimensional quantum systems (2007) | https://arxiv.org/abs/0705.2024 | paper
integrity: 100
findings: 0
contagion: 0
---
# Grid AGSP Local Hamiltonian Cut-Rank Calculus

Operator cut-rank algebra across `(A, Aᶜ)`, boundary-bond Richardson AGSP bounds,
and genuinely entangled Bell-dimer positive controls in pure kernel.
-/

/- NARRATIVE
This module supplies the algebraic operator cut-rank engine and boundary-bond
Richardson filter bridge on top of PhysProof/Targets/GridAGSP.lean. Across any
spatial region bipartition (A, A^c) of an L x L qudit square grid, an operator K
with HasCutSchmidtRankLe A K D decomposes into D tensor-product terms a_i x b_i.
Section 1 proves the complete operator cut-rank calculus: zero has cut-rank <= 0,
the identity and any purely interior (liftLocal A a) or exterior (liftLocal A^c b)
operator have cut-rank <= 1, decoupled bulk Hamiltonians H_A + H_{A^c} and their
affine identity shifts alpha * 1 + beta * (H_A + H_{A^c}) have cut-rank <= 2,
scalar multiplication preserves cut-rank, addition and finite sums are subadditive
via Fin.addCases (giving S.card * d_bond for S boundary bonds), and matrix
multiplication and powers K^m are submultiplicative via finProdFinEquiv (giving
D_1 * D_2 and D^m). Section 2 combines this calculus with GridAGSP.richardsonFilterCLM
by realizing the 1-step shifted Richardson operator K_1 = 1 - (2 / (E_max - E_0 + Delta)) * (H - E_0 * 1)
as an explicit matrix richardsonStepMatrix of cut-rank <= 2 + |dA| * d_bond, so
K_1^m simultaneously has cut-rank <= (2 + |dA| * d_bond)^m, fixes the ground state
Omega, and contracts (C . Omega)^perp by ((E_max - E_0 - Delta) / (E_max - E_0 + Delta))^m,
yielding IsCutOperatorAGSP directly from spectral gap + boundary bond decomposition
(including an automatic instantiation on every IsGridHamiltonian with exact boundary
edge count |boundaryEdges A| = boundary A and d_bond = q^2). Section 3 constructs
two non-product, genuinely entangled interacting Bell-dimer Hamiltonians on L = 2,
q = 2 whose unique normalized ground state originBellDimer has entanglement entropy
S(rho_A) = log 2 > 0 across A = {(0, 0)}: (a) the exact parent Hamiltonian
1 - |Phi^+><Phi^+| (E_0 = 0, Delta = 1, E_max = 1), whose 1-step Richardson filter
contracts excited states to zero in m = 1 step with cut-rank <= 4 (and provably NOT
cut-rank <= 1) and feeds area_law_of_exact_boundary_agsp; and (b) the nearest-neighbor
IsGridHamiltonian 2 Bell dimer (E_0 = 0, Delta = 1, E_max = 4), whose single crossing
bond yields an m-step (6^m, (3/5)^m) AGSP family. GridAreaLaw.uniform_area_law_unconditional
remains unmodified and genuinely open pending 2D spatial truncation and multi-scale
detectability coarse-graining.
-/

/- PLAIN
Picture two walled districts of a city keeping a joint accounting book: any trade that happens purely inside District A, plus any trade purely inside District B, together with a flat city-wide tax adjustment, can always be summarized on just **two** master lines of the joint ledger no matter how many internal streets each district has, whereas each bridge crossing the boundary adds a fixed handful of cross-border ledger lines. When we stamp that ledger repeatedly with a noise-canceling spectral filter **m** times, the cross-border line count multiplies at each pass as **(2 + bridges × bond-lines)^m** while background noise shrinks exponentially — and for a maximally paired twin-site bridge dimer, a single filter pass wipes out all excited noise while provably needing more than one ledger line because the two sides genuinely share one bit of entanglement.
confidence: 78
breaks: Accounting ledger lines capture finite rank across a spatial cut and why internal bulk terms compress into two lines, but omit complex Hilbert-space phases, self-adjoint Rayleigh polarization on the orthogonal complement, and why operator Schmidt rank squares state Schmidt rank for a pure projector.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="7" y="14" width="26" height="52" rx="4" stroke="var(--green)" stroke-width="2"/>
  <rect x="47" y="14" width="26" height="52" rx="4" stroke="var(--text2)" stroke-width="1.8"/>
  <line x1="40" y1="8" x2="40" y2="72" stroke="var(--amber)" stroke-dasharray="3 3"/>
  <circle cx="20" cy="28" r="3.2" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="60" cy="28" r="3.2" fill="var(--green)" stroke="var(--green)"/>
  <line x1="23.2" y1="28" x2="56.8" y2="28" stroke="var(--red)" stroke-width="2.4"/>
  <circle cx="20" cy="52" r="2.8" stroke="var(--green)"/>
  <circle cx="60" cy="52" r="2.8" stroke="var(--text2)"/>
  <path d="M 15 44 Q 20 39 25 44" stroke="var(--green)"/>
  <path d="M 55 44 Q 60 39 65 44" stroke="var(--text2)"/>
</svg>
-/

/- REFERENCES
PAPER: Arad, Kitaev, Landau, Vazirani, "An area law and sub-exponential algorithm for 1D systems", arXiv:1301.1162 (2013)
  url: https://arxiv.org/abs/1301.1162
  arxiv: 1301.1162
  "Approximate Ground State Projections (AGSP), polynomial Chebyshev/Richardson spectral filters, and cut Schmidt rank trade-offs"

PAPER: Anshu, Arad, Vidick, "Entanglement area law for 2D frustrated-free spin systems", Commun. Math. Phys. 393 (2022)
  url: https://arxiv.org/abs/2010.06522
  arxiv: 2010.06522
  doi: 10.1007/s00220-022-04381-y
  "Two-dimensional boundary-cut operator Schmidt rank bounds and AGSP entanglement area laws"

PAPER: Hastings, "An area law for one-dimensional quantum systems", J. Stat. Mech. (2007) P08024
  url: https://arxiv.org/abs/0705.2024
  arxiv: 0705.2024
  doi: 10.1088/1742-5468/2007/08/P08024
  "Foundational spectral-gap to boundary-entanglement area-law mechanism for local lattice Hamiltonians"
-/

import PhysProof.Targets.GridAGSP
import PhysProof.Physics.Quantum.GridParentHamiltonian

/-!
# Grid AGSP Local Hamiltonian Cut-Rank Calculus

This module proves the pure-kernel operator cut-rank calculus across a spatial
bipartition `(A, Aᶜ)`, derives degree-`m` boundary-bond Richardson spectral-gap
`IsCutOperatorAGSP` bounds, and constructs two non-product genuinely entangled
Bell-dimer AGSP positive controls on `L = 2, q = 2`.
-/

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

noncomputable section
open scoped BigOperators ComplexOrder Matrix Matrix.Norms.L2Operator
open Kronecker

namespace PhysProof.GridAreaLaw
open GridQuantumState

/-! ## 1. Algebraic operator cut-rank calculus across `(A, Aᶜ)` -/

/-- Left zero absorption for `liftCutProduct`. -/
@[simp] theorem liftCutProduct_zero_left {L q : ℕ} (A : Finset (Vertex L))
    (b : Matrix (RegionConfiguration q Aᶜ) (RegionConfiguration q Aᶜ) ℂ) :
    liftCutProduct A 0 b = 0 := by
  simp [liftCutProduct]

/-- Right zero absorption for `liftCutProduct`. -/
@[simp] theorem liftCutProduct_zero_right {L q : ℕ} (A : Finset (Vertex L))
    (a : Matrix (RegionConfiguration q A) (RegionConfiguration q A) ℂ) :
    liftCutProduct A a 0 = 0 := by
  simp [liftCutProduct]

/-- The tensor product `1_A ⊗ 1_{Aᶜ}` across `(A, Aᶜ)` is the global identity matrix. -/
@[simp] theorem liftCutProduct_one_one {L q : ℕ} (A : Finset (Vertex L)) :
    liftCutProduct A
      (1 : Matrix (RegionConfiguration q A) (RegionConfiguration q A) ℂ)
      (1 : Matrix (RegionConfiguration q Aᶜ) (RegionConfiguration q Aᶜ) ℂ) = 1 := by
  simp [liftCutProduct]

/-- An interior operator `liftLocal A a` is the single cut tensor product `a ⊗ 1_{Aᶜ}`. -/
theorem liftLocal_eq_liftCutProduct {L q : ℕ} (A : Finset (Vertex L))
    (a : Matrix (RegionConfiguration q A) (RegionConfiguration q A) ℂ) :
    liftLocal A a = liftCutProduct A a 1 := by
  simp [liftCutProduct]

/-- An exterior operator `liftLocal Aᶜ b` is the single cut tensor product `1_A ⊗ b`. -/
theorem liftLocal_compl_eq_liftCutProduct {L q : ℕ} (A : Finset (Vertex L))
    (b : Matrix (RegionConfiguration q Aᶜ) (RegionConfiguration q Aᶜ) ℂ) :
    liftLocal Aᶜ b = liftCutProduct A 1 b := by
  simp [liftCutProduct]

/-- Scalar multiplication pulls into the left tensor factor of `liftCutProduct`. -/
theorem smul_liftCutProduct {L q : ℕ} (A : Finset (Vertex L)) (c : ℂ)
    (a : Matrix (RegionConfiguration q A) (RegionConfiguration q A) ℂ)
    (b : Matrix (RegionConfiguration q Aᶜ) (RegionConfiguration q Aᶜ) ℂ) :
    c • liftCutProduct A a b = liftCutProduct A (c • a) b := by
  rw [liftCutProduct, liftCutProduct, liftLocal_smul, smul_mul_assoc]

/-- Product of two cut tensor operators multiplies the `A` and `Aᶜ` factors separately:
`(a₁ ⊗ b₁) * (a₂ ⊗ b₂) = (a₁ * a₂) ⊗ (b₁ * b₂)`. -/
theorem liftCutProduct_mul_liftCutProduct {L q : ℕ} (A : Finset (Vertex L))
    (a₁ a₂ : Matrix (RegionConfiguration q A) (RegionConfiguration q A) ℂ)
    (b₁ b₂ : Matrix (RegionConfiguration q Aᶜ) (RegionConfiguration q Aᶜ) ℂ) :
    liftCutProduct A a₁ b₁ * liftCutProduct A a₂ b₂ =
      liftCutProduct A (a₁ * a₂) (b₁ * b₂) := by
  apply splitOperator_injective A
  rw [splitOperator_mul, splitOperator_liftCutProduct, splitOperator_liftCutProduct,
    splitOperator_liftCutProduct, ← Matrix.mul_kronecker_mul]

/-- Linearity of `splitOperator` over arbitrary finite sums. -/
theorem splitOperator_sum {L q : ℕ} {ι : Type*} (A : Finset (Vertex L))
    (s : Finset ι) (f : ι → Operator L q) :
    splitOperator A (∑ i ∈ s, f i) = ∑ i ∈ s, splitOperator A (f i) := by
  classical
  induction s using Finset.induction_on with
  | empty => rfl
  | @insert i s hi ih =>
    rw [Finset.sum_insert hi, Finset.sum_insert hi, splitOperator_add, ih]

/-- The zero operator has cut Schmidt rank `≤ 0` across every region bipartition `(A, Aᶜ)`. -/
theorem hasCutSchmidtRankLe_zero {L q : ℕ} (A : Finset (Vertex L)) :
    HasCutSchmidtRankLe A (0 : Operator L q) 0 :=
  ⟨Fin.elim0, Fin.elim0, by simp⟩

/-- The zero operator has cut Schmidt rank `≤ D` for every `D : ℕ`. -/
theorem hasCutSchmidtRankLe_zero_of_nat {L q : ℕ} (A : Finset (Vertex L)) (D : ℕ) :
    HasCutSchmidtRankLe A (0 : Operator L q) D :=
  ⟨fun _ => 0, fun _ => 0, by simp⟩

/-- The global identity operator `1` (`1_A ⊗ 1_{Aᶜ}`) has cut Schmidt rank `≤ 1`. -/
theorem hasCutSchmidtRankLe_one {L q : ℕ} (A : Finset (Vertex L)) :
    HasCutSchmidtRankLe A (1 : Operator L q) 1 :=
  ⟨fun _ => 1, fun _ => 1, by simp⟩

/-- Any single tensor-product operator `liftCutProduct A a b` has cut Schmidt rank `≤ 1`. -/
theorem hasCutSchmidtRankLe_liftCutProduct {L q : ℕ} (A : Finset (Vertex L))
    (a : Matrix (RegionConfiguration q A) (RegionConfiguration q A) ℂ)
    (b : Matrix (RegionConfiguration q Aᶜ) (RegionConfiguration q Aᶜ) ℂ) :
    HasCutSchmidtRankLe A (liftCutProduct A a b) 1 :=
  ⟨fun _ => a, fun _ => b, by simp⟩

/-- Any purely interior operator `O_A ⊗ 1_{Aᶜ}` (`liftLocal A a`) has cut Schmidt rank `≤ 1`. -/
theorem hasCutSchmidtRankLe_liftLocal {L q : ℕ} (A : Finset (Vertex L))
    (a : Matrix (RegionConfiguration q A) (RegionConfiguration q A) ℂ) :
    HasCutSchmidtRankLe A (liftLocal A a) 1 := by
  rw [liftLocal_eq_liftCutProduct]
  exact hasCutSchmidtRankLe_liftCutProduct A a 1

/-- Any purely exterior operator `1_A ⊗ O_{Aᶜ}` (`liftLocal Aᶜ b`) has cut Schmidt rank `≤ 1`. -/
theorem hasCutSchmidtRankLe_liftLocal_compl {L q : ℕ} (A : Finset (Vertex L))
    (b : Matrix (RegionConfiguration q Aᶜ) (RegionConfiguration q Aᶜ) ℂ) :
    HasCutSchmidtRankLe A (liftLocal Aᶜ b) 1 := by
  rw [liftLocal_compl_eq_liftCutProduct]
  exact hasCutSchmidtRankLe_liftCutProduct A 1 b

/-- Any operator supported on a subset `S ⊆ A` has cut Schmidt rank `≤ 1` across `(A, Aᶜ)`. -/
theorem hasCutSchmidtRankLe_of_supportedOn_subset {L q : ℕ}
    {A S : Finset (Vertex L)} {K : Operator L q}
    (hK : SupportedOn K S) (hSA : S ⊆ A) :
    HasCutSchmidtRankLe A K 1 := by
  obtain ⟨a, rfl⟩ := hK.mono hSA
  exact hasCutSchmidtRankLe_liftLocal A a

/-- Any operator supported on a subset `S ⊆ Aᶜ` has cut Schmidt rank `≤ 1` across `(A, Aᶜ)`. -/
theorem hasCutSchmidtRankLe_of_supportedOn_subset_compl {L q : ℕ}
    {A S : Finset (Vertex L)} {K : Operator L q}
    (hK : SupportedOn K S) (hSAc : S ⊆ Aᶜ) :
    HasCutSchmidtRankLe A K 1 := by
  obtain ⟨b, rfl⟩ := hK.mono hSAc
  exact hasCutSchmidtRankLe_liftLocal_compl A b

/-- Scalar multiplication preserves operator cut Schmidt rank bounds. -/
theorem hasCutSchmidtRankLe_smul {L q : ℕ} {A : Finset (Vertex L)}
    {K : Operator L q} {D : ℕ} (c : ℂ) (hK : HasCutSchmidtRankLe A K D) :
    HasCutSchmidtRankLe A (c • K) D := by
  obtain ⟨a, b, rfl⟩ := hK
  refine ⟨fun i => c • a i, b, ?_⟩
  rw [Finset.smul_sum]
  exact Finset.sum_congr rfl fun i _ => smul_liftCutProduct A c (a i) (b i)

/-- Negation preserves operator cut Schmidt rank bounds. -/
theorem hasCutSchmidtRankLe_neg {L q : ℕ} {A : Finset (Vertex L)}
    {K : Operator L q} {D : ℕ} (hK : HasCutSchmidtRankLe A K D) :
    HasCutSchmidtRankLe A (-K) D := by
  simpa using hasCutSchmidtRankLe_smul (-1 : ℂ) hK

/-- **Subadditivity of Operator Cut Rank**: if `K₁` has cut-rank `≤ D₁` and `K₂` has
cut-rank `≤ D₂`, then `K₁ + K₂` has cut-rank `≤ D₁ + D₂` via `Fin.addCases`. -/
theorem hasCutSchmidtRankLe_add {L q : ℕ} {A : Finset (Vertex L)}
    {K₁ K₂ : Operator L q} {D₁ D₂ : ℕ}
    (h₁ : HasCutSchmidtRankLe A K₁ D₁) (h₂ : HasCutSchmidtRankLe A K₂ D₂) :
    HasCutSchmidtRankLe A (K₁ + K₂) (D₁ + D₂) := by
  obtain ⟨a₁, b₁, rfl⟩ := h₁
  obtain ⟨a₂, b₂, rfl⟩ := h₂
  refine ⟨Fin.addCases a₁ a₂, Fin.addCases b₁ b₂, ?_⟩
  rw [Fin.sum_univ_add]
  simp [Fin.addCases_left, Fin.addCases_right]

/-- Subtraction is subadditive in operator cut Schmidt rank. -/
theorem hasCutSchmidtRankLe_sub {L q : ℕ} {A : Finset (Vertex L)}
    {K₁ K₂ : Operator L q} {D₁ D₂ : ℕ}
    (h₁ : HasCutSchmidtRankLe A K₁ D₁) (h₂ : HasCutSchmidtRankLe A K₂ D₂) :
    HasCutSchmidtRankLe A (K₁ - K₂) (D₁ + D₂) := by
  rw [sub_eq_add_neg]
  exact hasCutSchmidtRankLe_add h₁ (hasCutSchmidtRankLe_neg h₂)

/-- Monotonicity of `HasCutSchmidtRankLe` in the rank bound `D₁ ≤ D₂`. -/
theorem hasCutSchmidtRankLe_mono {L q : ℕ} {A : Finset (Vertex L)}
    {K : Operator L q} {D₁ D₂ : ℕ}
    (hK : HasCutSchmidtRankLe A K D₁) (hD : D₁ ≤ D₂) :
    HasCutSchmidtRankLe A K D₂ := by
  have hsum := hasCutSchmidtRankLe_add hK (hasCutSchmidtRankLe_zero_of_nat A (D₂ - D₁))
  rwa [add_zero, Nat.add_sub_of_le hD] at hsum

/-- **Bulk Decoupled Hamiltonian Cut-Rank Bound (`≤ 2`)**: the sum
`H_A ⊗ 1_{Aᶜ} + 1_A ⊗ H_{Aᶜ}` of an arbitrary interior Hamiltonian and exterior
Hamiltonian has operator cut-rank at most `2`, independent of bulk volume. -/
theorem hasCutSchmidtRankLe_bulk_add {L q : ℕ} (A : Finset (Vertex L))
    (hA : Matrix (RegionConfiguration q A) (RegionConfiguration q A) ℂ)
    (hAc : Matrix (RegionConfiguration q Aᶜ) (RegionConfiguration q Aᶜ) ℂ) :
    HasCutSchmidtRankLe A (liftLocal A hA + liftLocal Aᶜ hAc) 2 :=
  hasCutSchmidtRankLe_add (hasCutSchmidtRankLe_liftLocal A hA)
    (hasCutSchmidtRankLe_liftLocal_compl A hAc)

/-- Any sum `H_A + H_Ac` with `SupportedOn H_A A` and `SupportedOn H_Ac Aᶜ` has
operator cut-rank at most `2`. -/
theorem hasCutSchmidtRankLe_supported_bulk {L q : ℕ} {A : Finset (Vertex L)}
    {H_A H_Ac : Operator L q}
    (hA : SupportedOn H_A A) (hAc : SupportedOn H_Ac Aᶜ) :
    HasCutSchmidtRankLe A (H_A + H_Ac) 2 :=
  hasCutSchmidtRankLe_add
    (hasCutSchmidtRankLe_of_supportedOn_subset hA subset_rfl)
    (hasCutSchmidtRankLe_of_supportedOn_subset_compl hAc subset_rfl)

/-- **Identity-Merged Bulk Affine Bound (`≤ 2`)**: any affine combination
`α • 1 + β • (H_A + H_Ac)` of the global identity with a bulk-decoupled Hamiltonian
merges `α • 1` into the interior factor `(α • 1_A + β • hA) ⊗ 1_{Aᶜ}` and therefore
still has operator cut-rank at most `2` (rather than `3`). -/
theorem hasCutSchmidtRankLe_affine_supported_bulk {L q : ℕ} {A : Finset (Vertex L)}
    {H_A H_Ac : Operator L q} (α β : ℂ)
    (hA : SupportedOn H_A A) (hAc : SupportedOn H_Ac Aᶜ) :
    HasCutSchmidtRankLe A (α • (1 : Operator L q) + β • (H_A + H_Ac)) 2 := by
  obtain ⟨mA, rfl⟩ := hA
  obtain ⟨mAc, rfl⟩ := hAc
  have hmerge : α • (1 : Operator L q) + β • (liftLocal A mA + liftLocal Aᶜ mAc) =
      liftLocal A (α • 1 + β • mA) + liftLocal Aᶜ (β • mAc) := by
    rw [liftLocal_add, liftLocal_smul, liftLocal_one, liftLocal_smul, liftLocal_smul,
      smul_add, add_assoc]
  rw [hmerge]
  exact hasCutSchmidtRankLe_bulk_add A (α • 1 + β • mA) (β • mAc)

/-- **Finite-Sum Subadditivity**: a finite sum `∑ x ∈ S, K x` of operators with
pointwise cut-rank `≤ d x` has cut-rank `≤ ∑ x ∈ S, d x`. -/
theorem hasCutSchmidtRankLe_sum {L q : ℕ} {ι : Type*}
    (S : Finset ι) (K : ι → Operator L q) (d : ι → ℕ) (A : Finset (Vertex L))
    (h : ∀ x ∈ S, HasCutSchmidtRankLe A (K x) (d x)) :
    HasCutSchmidtRankLe A (∑ x ∈ S, K x) (∑ x ∈ S, d x) := by
  classical
  induction S using Finset.induction_on with
  | empty =>
    simpa using hasCutSchmidtRankLe_zero (q := q) A
  | @insert x s hx ih =>
    rw [Finset.sum_insert hx, Finset.sum_insert hx]
    exact hasCutSchmidtRankLe_add (h x (Finset.mem_insert_self x s))
      (ih fun y hy => h y (Finset.mem_insert_of_mem hy))

/-- **Uniform Bond-Sum Cut-Rank Bound**: a finite sum `∑ b ∈ S, K b` of bond operators
each of cut-rank `≤ d_bond` has cut-rank `≤ S.card * d_bond`. -/
theorem hasCutSchmidtRankLe_sum_const {L q : ℕ} {ι : Type*}
    (S : Finset ι) (K : ι → Operator L q) (d_bond : ℕ) (A : Finset (Vertex L))
    (h : ∀ b ∈ S, HasCutSchmidtRankLe A (K b) d_bond) :
    HasCutSchmidtRankLe A (∑ b ∈ S, K b) (S.card * d_bond) := by
  have hsum := hasCutSchmidtRankLe_sum S K (fun _ => d_bond) A h
  simpa [Finset.sum_const, smul_eq_mul] using hsum

/-- **Submultiplicativity of Operator Cut Rank**: if `K₁` has cut-rank `≤ D₁` and `K₂`
has cut-rank `≤ D₂`, then `K₁ * K₂` (realizing `asMap K₁ ∘L asMap K₂`) has cut-rank
`≤ D₁ * D₂`, reindexing `Fin D₁ × Fin D₂` via `finProdFinEquiv`. -/
theorem hasCutSchmidtRankLe_mul {L q : ℕ} {A : Finset (Vertex L)}
    {K₁ K₂ : Operator L q} {D₁ D₂ : ℕ}
    (h₁ : HasCutSchmidtRankLe A K₁ D₁) (h₂ : HasCutSchmidtRankLe A K₂ D₂) :
    HasCutSchmidtRankLe A (K₁ * K₂) (D₁ * D₂) := by
  obtain ⟨a₁, b₁, rfl⟩ := h₁
  obtain ⟨a₂, b₂, rfl⟩ := h₂
  let e : Fin (D₁ * D₂) ≃ Fin D₁ × Fin D₂ := finProdFinEquiv.symm
  refine ⟨fun k => a₁ (e k).1 * a₂ (e k).2, fun k => b₁ (e k).1 * b₂ (e k).2, ?_⟩
  calc
    (∑ i : Fin D₁, liftCutProduct A (a₁ i) (b₁ i)) *
        (∑ j : Fin D₂, liftCutProduct A (a₂ j) (b₂ j))
      = ∑ i : Fin D₁, ∑ j : Fin D₂,
          liftCutProduct A (a₁ i) (b₁ i) * liftCutProduct A (a₂ j) (b₂ j) := by
          rw [Finset.sum_mul]
          exact Finset.sum_congr rfl fun i _ => Finset.mul_sum _ _ _
    _ = ∑ i : Fin D₁, ∑ j : Fin D₂,
          liftCutProduct A (a₁ i * a₂ j) (b₁ i * b₂ j) := by
          refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
          exact liftCutProduct_mul_liftCutProduct A (a₁ i) (a₂ j) (b₁ i) (b₂ j)
    _ = ∑ p : Fin D₁ × Fin D₂,
          liftCutProduct A (a₁ p.1 * a₂ p.2) (b₁ p.1 * b₂ p.2) :=
          (Fintype.sum_prod_type
            (fun p : Fin D₁ × Fin D₂ =>
              liftCutProduct A (a₁ p.1 * a₂ p.2) (b₁ p.1 * b₂ p.2))).symm
    _ = ∑ k : Fin (D₁ * D₂),
          liftCutProduct A (a₁ (e k).1 * a₂ (e k).2) (b₁ (e k).1 * b₂ (e k).2) :=
          (Equiv.sum_comp e
            (fun p => liftCutProduct A (a₁ p.1 * a₂ p.2) (b₁ p.1 * b₂ p.2))).symm

/-- **Power Cut-Rank Bound (`K ^ m` has cut-rank `≤ D ^ m`)**: iterating an operator
of cut-rank `≤ D` for `m` steps produces an operator of cut-rank `≤ D ^ m`. -/
theorem hasCutSchmidtRankLe_pow {L q : ℕ} {A : Finset (Vertex L)}
    {K : Operator L q} {D : ℕ}
    (hK : HasCutSchmidtRankLe A K D) (m : ℕ) :
    HasCutSchmidtRankLe A (K ^ m) (D ^ m) := by
  induction m with
  | zero => simpa using hasCutSchmidtRankLe_one (q := q) A
  | succ m ih =>
    rw [pow_succ, pow_succ]
    exact hasCutSchmidtRankLe_mul ih hK

/-- `asMap` homomorphically carries matrix multiplication to CLM composition (`*`)
and matrix powers `K ^ m` to CLM powers `asMap K ^ m`. -/
theorem asMap_mul_and_pow {L q : ℕ} (K₁ K₂ : Operator L q) (m : ℕ) :
    asMap (K₁ * K₂) = (asMap K₁).comp (asMap K₂) ∧
    asMap (K₁ ^ m) = asMap K₁ ^ m :=
  ⟨map_mul (Matrix.toEuclideanCLM (n := Configuration L q) (𝕜 := ℂ)) K₁ K₂,
    map_pow (Matrix.toEuclideanCLM (n := Configuration L q) (𝕜 := ℂ)) K₁ m⟩

/-! ## 2. Boundary-cut rank bounds for degree-`m` Richardson spectral-gap filters -/

/-- Matrix realization of the general affine spectral filter step
`(c • 1 - H) / (c - E₀)`. -/
def affineFilterStepMatrix {L q : ℕ} (H : Operator L q) (c E₀ : ℝ) : Operator L q :=
  (((c - E₀)⁻¹ : ℝ) : ℂ) • ((c : ℂ) • (1 : Operator L q) - H)

/-- Matrix realization of the optimal 1-step Richardson spectral-gap filter with
center `c = (E_max + E₀ + Δ) / 2`. -/
def richardsonStepMatrix {L q : ℕ} (H : Operator L q) (E₀ Δ E_max : ℝ) : Operator L q :=
  affineFilterStepMatrix H (richardsonCenter E₀ Δ E_max) E₀

/-- Equivalent shifted-identity form of `richardsonStepMatrix`: whenever
`E_max - E₀ + Δ ≠ 0`, `K₁ = 1 - (2 / (E_max - E₀ + Δ)) • (H - E₀ • 1)`. -/
theorem richardsonStepMatrix_eq_one_sub {L q : ℕ} (H : Operator L q)
    {E₀ Δ E_max : ℝ} (hden : E_max - E₀ + Δ ≠ 0) :
    richardsonStepMatrix H E₀ Δ E_max =
      (1 : Operator L q) -
        (((2 / (E_max - E₀ + Δ) : ℝ) : ℂ) • (H - (E₀ : ℂ) • (1 : Operator L q))) := by
  have hc_sub : richardsonCenter E₀ Δ E_max - E₀ = (E_max - E₀ + Δ) / 2 := by
    unfold richardsonCenter
    ring
  have hinv : ((richardsonCenter E₀ Δ E_max - E₀)⁻¹ : ℝ) = 2 / (E_max - E₀ + Δ) := by
    rw [hc_sub, inv_div]
  have hmul : (((2 / (E_max - E₀ + Δ) : ℝ) : ℂ) * ((richardsonCenter E₀ Δ E_max : ℂ) - (E₀ : ℂ))) = 1 := by
    norm_cast
    rw [hc_sub]
    field_simp [hden]
  ext x y
  simp only [richardsonStepMatrix, affineFilterStepMatrix, hinv, Matrix.smul_apply,
    Matrix.sub_apply, Matrix.one_apply, smul_eq_mul]
  calc
    ((2 / (E_max - E₀ + Δ) : ℝ) : ℂ) *
        ((richardsonCenter E₀ Δ E_max : ℂ) * (if x = y then 1 else 0) - H x y)
      = (((2 / (E_max - E₀ + Δ) : ℝ) : ℂ) * ((richardsonCenter E₀ Δ E_max : ℂ) - (E₀ : ℂ))) *
          (if x = y then 1 else 0) -
        ((2 / (E_max - E₀ + Δ) : ℝ) : ℂ) * (H x y - (E₀ : ℂ) * (if x = y then 1 else 0)) := by
          ring
    _ = (if x = y then 1 else 0) -
        ((2 / (E_max - E₀ + Δ) : ℝ) : ℂ) * (H x y - (E₀ : ℂ) * (if x = y then 1 else 0)) := by
          rw [hmul, one_mul]

/-- `asMap` sends `affineFilterStepMatrix` to `affineFilterStepCLM`. -/
theorem asMap_affineFilterStepMatrix {L q : ℕ} (H : Operator L q) (c E₀ : ℝ) :
    asMap (affineFilterStepMatrix H c E₀) = affineFilterStepCLM H c E₀ := by
  unfold affineFilterStepMatrix affineFilterStepCLM asMap
  rw [map_smul, map_sub, map_smul, map_one]
  rfl

/-- `asMap` sends `richardsonStepMatrix` to `richardsonFilterCLM`. -/
theorem asMap_richardsonStepMatrix {L q : ℕ} (H : Operator L q) (E₀ Δ E_max : ℝ) :
    asMap (richardsonStepMatrix H E₀ Δ E_max) = richardsonFilterCLM H E₀ Δ E_max :=
  asMap_affineFilterStepMatrix H (richardsonCenter E₀ Δ E_max) E₀

/-- `asMap` sends `(richardsonStepMatrix H E₀ Δ E_max) ^ m` to `richardsonFilterCLM H E₀ Δ E_max ^ m`. -/
theorem asMap_richardsonStepMatrix_pow {L q : ℕ} (H : Operator L q)
    (E₀ Δ E_max : ℝ) (m : ℕ) :
    asMap (richardsonStepMatrix H E₀ Δ E_max ^ m) =
      richardsonFilterCLM H E₀ Δ E_max ^ m := by
  rw [(asMap_mul_and_pow (richardsonStepMatrix H E₀ Δ E_max) 1 m).2,
    asMap_richardsonStepMatrix]

/-- **1-Step Boundary-Bond Affine Filter Cut-Rank Bound (`≤ 2 + |S| · d_bond`)**:
if `H = H_A + H_Ac + ∑ b ∈ S, h_bond b` splits into interior bulk `H_A`, exterior
bulk `H_Ac`, and `|S|` boundary-crossing terms each of cut-rank `≤ d_bond`, then
`affineFilterStepMatrix H c E₀` has operator cut-rank `≤ 2 + S.card * d_bond`
(and hence also `≤ 3 + S.card * d_bond`). -/
theorem hasCutSchmidtRankLe_affineFilterStepMatrix {L q : ℕ} {ι : Type*}
    {A : Finset (Vertex L)} {H H_A H_Ac : Operator L q}
    {S : Finset ι} {h_bond : ι → Operator L q} {d_bond : ℕ}
    (c E₀ : ℝ)
    (hA : SupportedOn H_A A) (hAc : SupportedOn H_Ac Aᶜ)
    (hbond : ∀ b ∈ S, HasCutSchmidtRankLe A (h_bond b) d_bond)
    (hdecomp : H = H_A + H_Ac + ∑ b ∈ S, h_bond b) :
    HasCutSchmidtRankLe A (affineFilterStepMatrix H c E₀) (2 + S.card * d_bond) := by
  let β : ℂ := -(((c - E₀)⁻¹ : ℝ) : ℂ)
  let α : ℂ := (((c - E₀)⁻¹ : ℝ) : ℂ) * (c : ℂ)
  have hrewrite : affineFilterStepMatrix H c E₀ =
      (α • (1 : Operator L q) + β • (H_A + H_Ac)) + ∑ b ∈ S, β • h_bond b := by
    rw [affineFilterStepMatrix, hdecomp, ← Finset.smul_sum]
    ext x y
    simp [α, β, Matrix.smul_apply, Matrix.sub_apply, Matrix.add_apply, smul_eq_mul]
    ring
  rw [hrewrite]
  exact hasCutSchmidtRankLe_add
    (hasCutSchmidtRankLe_affine_supported_bulk α β hA hAc)
    (hasCutSchmidtRankLe_sum_const S (fun b => β • h_bond b) d_bond A
      (fun b hb => hasCutSchmidtRankLe_smul β (hbond b hb)))

/-- **1-Step Richardson Filter Cut-Rank Bound (`≤ 2 + |S| · d_bond`)**. -/
theorem hasCutSchmidtRankLe_richardsonStepMatrix {L q : ℕ} {ι : Type*}
    {A : Finset (Vertex L)} {H H_A H_Ac : Operator L q}
    {S : Finset ι} {h_bond : ι → Operator L q} {d_bond : ℕ}
    (E₀ Δ E_max : ℝ)
    (hA : SupportedOn H_A A) (hAc : SupportedOn H_Ac Aᶜ)
    (hbond : ∀ b ∈ S, HasCutSchmidtRankLe A (h_bond b) d_bond)
    (hdecomp : H = H_A + H_Ac + ∑ b ∈ S, h_bond b) :
    HasCutSchmidtRankLe A (richardsonStepMatrix H E₀ Δ E_max) (2 + S.card * d_bond) :=
  hasCutSchmidtRankLe_affineFilterStepMatrix (richardsonCenter E₀ Δ E_max) E₀
    hA hAc hbond hdecomp

/-- **`m`-Step Richardson Filter Cut-Rank Bound (`≤ (2 + |S| · d_bond) ^ m`)**. -/
theorem hasCutSchmidtRankLe_richardsonStepMatrix_pow {L q : ℕ} {ι : Type*}
    {A : Finset (Vertex L)} {H H_A H_Ac : Operator L q}
    {S : Finset ι} {h_bond : ι → Operator L q} {d_bond : ℕ}
    (E₀ Δ E_max : ℝ) (m : ℕ)
    (hA : SupportedOn H_A A) (hAc : SupportedOn H_Ac Aᶜ)
    (hbond : ∀ b ∈ S, HasCutSchmidtRankLe A (h_bond b) d_bond)
    (hdecomp : H = H_A + H_Ac + ∑ b ∈ S, h_bond b) :
    HasCutSchmidtRankLe A (richardsonStepMatrix H E₀ Δ E_max ^ m)
      ((2 + S.card * d_bond) ^ m) :=
  hasCutSchmidtRankLe_pow
    (hasCutSchmidtRankLe_richardsonStepMatrix E₀ Δ E_max hA hAc hbond hdecomp) m

/-- **Quantitative Boundary-Bond Richardson `IsCutOperatorAGSP` Certificate**:
for any Hermitian gapped Hamiltonian `H = H_A + H_Ac + ∑ b ∈ S, h_bond b`, the `m`-step
Richardson matrix `K₁ ^ m` simultaneously satisfies:
1. Operator cut-rank `≤ (2 + S.card * d_bond) ^ m`,
2. Exact ground-state invariance `asMap (K₁ ^ m) Ω = Ω`,
3. Exponential orthogonal-complement contraction `‖asMap (K₁ ^ m) ψ‖ ≤ r ^ m * ‖ψ‖`
   with `r = (E_max - E₀ - Δ) / (E_max - E₀ + Δ)`,
hence `IsCutOperatorAGSP Ω A (K₁ ^ m) ((2 + S.card * d_bond) ^ m) (r ^ m)`. -/
theorem richardson_boundary_isCutOperatorAGSP {L q : ℕ} {ι : Type*}
    {A : Finset (Vertex L)} {H H_A H_Ac : Operator L q} {Ω : State L q}
    {E₀ Δ E_max : ℝ} {S : Finset ι} {h_bond : ι → Operator L q} {d_bond : ℕ}
    (hH : H.IsHermitian) (heigen : asMap H Ω = (E₀ : ℂ) • Ω)
    (hgap : FullSystemGap H Ω E₀ Δ) (hΔ : 0 < Δ)
    (hmax : ∀ φ : State L q, (inner ℂ φ (asMap H φ)).re ≤ E_max * ‖φ‖ ^ 2)
    (hceil : E₀ + Δ ≤ E_max)
    (hA : SupportedOn H_A A) (hAc : SupportedOn H_Ac Aᶜ)
    (hbond : ∀ b ∈ S, HasCutSchmidtRankLe A (h_bond b) d_bond)
    (hdecomp : H = H_A + H_Ac + ∑ b ∈ S, h_bond b) (m : ℕ) :
    let K_m := richardsonStepMatrix H E₀ Δ E_max ^ m
    HasCutSchmidtRankLe A K_m ((2 + S.card * d_bond) ^ m) ∧
    asMap K_m Ω = Ω ∧
    (∀ ψ : State L q, inner ℂ Ω ψ = 0 →
      ‖asMap K_m ψ‖ ≤ (richardsonRatio E₀ Δ E_max) ^ m * ‖ψ‖) ∧
    IsCutOperatorAGSP Ω A K_m ((2 + S.card * d_bond) ^ m)
      ((richardsonRatio E₀ Δ E_max) ^ m) := by
  dsimp only
  have hrank := hasCutSchmidtRankLe_richardsonStepMatrix_pow E₀ Δ E_max m
    hA hAc hbond hdecomp
  have hagsp := isCutOperatorAGSP_of_richardson hH heigen hgap hΔ hmax hceil
    (asMap_richardsonStepMatrix_pow H E₀ Δ E_max m) hrank
  exact ⟨hrank, hagsp.2.1, hagsp.2.2, hagsp⟩

/-! ### Square-grid boundary edges, `q ^ 2` crossing bond rank, and `IsGridHamiltonian` specialization -/

/-- Forward grid edges with one endpoint in `A` and the other in `Aᶜ`. -/
def boundaryEdges {L : ℕ} (A : Finset (Vertex L)) : Finset (Edge L) := by
  classical
  exact Finset.univ.filter fun e =>
    (e.val.1 ∈ A ∧ e.val.2 ∈ Aᶜ) ∨ (e.val.1 ∈ Aᶜ ∧ e.val.2 ∈ A)

private theorem forwardAdjacent_coord_sum {L : ℕ} {u v : Vertex L}
    (h : ForwardAdjacent u v) :
    u.1.val + u.2.val + 1 = v.1.val + v.2.val := by
  rcases h with ⟨h1, h2⟩ | ⟨h1, h2⟩
  · have hv := congrArg Fin.val h2
    omega
  · have hv := congrArg Fin.val h1
    omega

private theorem not_forwardAdjacent_symm {L : ℕ} {u v : Vertex L}
    (h1 : ForwardAdjacent u v) (h2 : ForwardAdjacent v u) : False := by
  have s1 := forwardAdjacent_coord_sum h1
  have s2 := forwardAdjacent_coord_sum h2
  omega

/-- The number of crossing forward edges `(boundaryEdges A).card` equals the graph-cut
perimeter `boundary A` (`Targets.HolographicEntropyCone.cut (grid L) A`). -/
theorem card_boundaryEdges_eq_boundary {L : ℕ} (A : Finset (Vertex L)) :
    ((boundaryEdges A).card : ℝ) = boundary A := by
  classical
  let crossingPairs : Finset (Vertex L × Vertex L) :=
    (A ×ˢ Aᶜ).filter fun p => (grid L).Adj p.1 p.2
  have hcut_eq : boundary A = (crossingPairs.card : ℝ) := by
    unfold boundary Targets.HolographicEntropyCone.cut crossingPairs
    rw [← Finset.sum_product']
    simp [Finset.sum_boole]
  rw [hcut_eq]
  norm_cast
  refine Finset.card_bij
    (fun e _ => if e.val.1 ∈ A then (e.val.1, e.val.2) else (e.val.2, e.val.1))
    ?_ ?_ ?_
  · intro e he
    have hmem : (e.val.1 ∈ A ∧ e.val.2 ∈ Aᶜ) ∨ (e.val.1 ∈ Aᶜ ∧ e.val.2 ∈ A) :=
      (Finset.mem_filter.mp he).2
    rcases hmem with ⟨h1, h2⟩ | ⟨h1, h2⟩
    · rw [ite_eq_left h1]
      exact Finset.mem_filter.mpr ⟨Finset.mem_product.mpr ⟨h1, h2⟩, Or.inl e.property⟩
    · have hn1 : e.val.1 ∉ A := Finset.mem_compl.mp h1
      rw [ite_eq_right hn1]
      exact Finset.mem_filter.mpr ⟨Finset.mem_product.mpr ⟨h2, h1⟩, Or.inr e.property⟩
  · intro e₁ he₁ e₂ he₂ heq
    by_cases h1 : e₁.val.1 ∈ A <;> by_cases h2 : e₂.val.1 ∈ A
    · simp only [h1, h2, ↓reduceIte, Prod.mk.injEq] at heq
      exact Subtype.ext (Prod.ext heq.1 heq.2)
    · simp only [h1, h2, ↓reduceIte, Prod.mk.injEq] at heq
      have hf2 : ForwardAdjacent e₁.val.2 e₁.val.1 := by
        simpa [heq.1, heq.2] using e₂.property
      exact (not_forwardAdjacent_symm e₁.property hf2).elim
    · simp only [h1, h2, ↓reduceIte, Prod.mk.injEq] at heq
      have hf1 : ForwardAdjacent e₂.val.2 e₂.val.1 := by
        simpa [← heq.1, ← heq.2] using e₁.property
      exact (not_forwardAdjacent_symm e₂.property hf1).elim
    · simp only [h1, h2, ↓reduceIte, Prod.mk.injEq] at heq
      exact Subtype.ext (Prod.ext heq.2 heq.1)
  · intro p hp
    obtain ⟨hp_prod, hadj⟩ := Finset.mem_filter.mp hp
    obtain ⟨hp1, hp2⟩ := Finset.mem_product.mp hp_prod
    have hadj' : ForwardAdjacent p.1 p.2 ∨ ForwardAdjacent p.2 p.1 := hadj
    rcases hadj' with hfwd | hrev
    · let e : Edge L := ⟨(p.1, p.2), hfwd⟩
      have he : e ∈ boundaryEdges A :=
        Finset.mem_filter.mpr ⟨Finset.mem_univ e, Or.inl ⟨hp1, hp2⟩⟩
      exact ⟨e, he, ite_eq_left hp1⟩
    · let e : Edge L := ⟨(p.2, p.1), hrev⟩
      have hn : p.2 ∉ A := Finset.mem_compl.mp hp2
      have he : e ∈ boundaryEdges A :=
        Finset.mem_filter.mpr ⟨Finset.mem_univ e, Or.inr ⟨hp2, hp1⟩⟩
      exact ⟨e, he, ite_eq_right hn⟩

/-- Any two-site operator supported on `{u, w}` with `u ∈ A` and `w ∈ Aᶜ` decomposes
into at most `q ^ 2` cut tensor-product operators across `(A, Aᶜ)`. -/
theorem hasCutSchmidtRankLe_pair_crossing {L q : ℕ} {A : Finset (Vertex L)}
    {u w : Vertex L} (hu : u ∈ A) (hw : w ∈ Aᶜ) {h : Operator L q}
    (hh : SupportedOn h {u, w}) :
    HasCutSchmidtRankLe A h (q ^ 2) := by
  classical
  obtain ⟨m, rfl⟩ := hh
  have hwnA : w ∉ A := Finset.mem_compl.mp hw
  have huw : u ≠ w := fun heq => hwnA (heq ▸ hu)
  let pairCfg (i : Fin q) (z : RegionConfiguration q Aᶜ) :
      RegionConfiguration q ({u, w} : Finset (Vertex L)) :=
    fun v => if v.val = u then i else z ⟨w, hw⟩
  let aPair (p : Fin q × Fin q) :
      Matrix (RegionConfiguration q A) (RegionConfiguration q A) ℂ :=
    fun xA yA =>
      if xA ⟨u, hu⟩ = p.1 ∧ yA ⟨u, hu⟩ = p.2 ∧
          (∀ v : {v // v ∈ A}, v.val ≠ u → xA v = yA v) then 1 else 0
  let bPair (p : Fin q × Fin q) :
      Matrix (RegionConfiguration q Aᶜ) (RegionConfiguration q Aᶜ) ℂ :=
    fun xAc yAc =>
      if ∀ v : {v // v ∈ Aᶜ}, v.val ≠ w → xAc v = yAc v then
        m (pairCfg p.1 xAc) (pairCfg p.2 yAc)
      else 0
  let eIdx : Fin (q ^ 2) ≃ Fin q × Fin q :=
    (finCongr (sq q)).trans finProdFinEquiv.symm
  refine ⟨fun k => aPair (eIdx k), fun k => bPair (eIdx k), ?_⟩
  apply splitOperator_injective A
  ext ⟨xA, xAc⟩ ⟨yA, yAc⟩
  rw [splitOperator_sum]
  simp only [Matrix.sum_apply, splitOperator_liftCutProduct, Matrix.kroneckerMap_apply]
  rw [Equiv.sum_comp eIdx (fun p => aPair p xA yA * bPair p xAc yAc)]
  rw [Fintype.sum_eq_single (xA ⟨u, hu⟩, yA ⟨u, hu⟩)]
  · have hout_iff :
        (∀ v : Vertex L, v ∉ ({u, w} : Finset (Vertex L)) →
          joinConfigurations A xA xAc v = joinConfigurations A yA yAc v) ↔
        (∀ v : {v // v ∈ A}, v.val ≠ u → xA v = yA v) ∧
        (∀ v : {v // v ∈ Aᶜ}, v.val ≠ w → xAc v = yAc v) := by
      constructor
      · intro hall
        refine ⟨fun v hvu => ?_, fun v hvw => ?_⟩
        · have hvnot : v.val ∉ ({u, w} : Finset (Vertex L)) := by
            simp only [Finset.mem_insert, Finset.mem_singleton, not_or]
            exact ⟨hvu, fun hvw => hwnA (hvw ▸ v.property)⟩
          simpa [joinConfigurations, v.property] using hall v.val hvnot
        · have hvnotA : v.val ∉ A := Finset.mem_compl.mp v.property
          have hvnot : v.val ∉ ({u, w} : Finset (Vertex L)) := by
            simp only [Finset.mem_insert, Finset.mem_singleton, not_or]
            exact ⟨fun hvu => hvnotA (hvu ▸ hu), hvw⟩
          simpa [joinConfigurations, hvnotA] using hall v.val hvnot
      · rintro ⟨hA_eq, hAc_eq⟩ v hvnot
        have hv_ne : v ≠ u ∧ v ≠ w := by
          simpa [Finset.mem_insert, Finset.mem_singleton, not_or] using hvnot
        by_cases hvA : v ∈ A
        · simpa [joinConfigurations, hvA] using hA_eq ⟨v, hvA⟩ hv_ne.1
        · have hvAc : v ∈ Aᶜ := Finset.mem_compl.mpr hvA
          simpa [joinConfigurations, hvA] using hAc_eq ⟨v, hvAc⟩ hv_ne.2
    have hcfg_x : (fun v : {v // v ∈ ({u, w} : Finset (Vertex L))} =>
        joinConfigurations A xA xAc v.val) = pairCfg (xA ⟨u, hu⟩) xAc := by
      funext ⟨v, hv⟩
      have hvw : v = u ∨ v = w := by simpa using hv
      rcases hvw with rfl | rfl
      · simp [pairCfg, joinConfigurations, hu]
      · simp [pairCfg, joinConfigurations, hwnA, huw.symm]
    have hcfg_y : (fun v : {v // v ∈ ({u, w} : Finset (Vertex L))} =>
        joinConfigurations A yA yAc v.val) = pairCfg (yA ⟨u, hu⟩) yAc := by
      funext ⟨v, hv⟩
      have hvw : v = u ∨ v = w := by simpa using hv
      rcases hvw with rfl | rfl
      · simp [pairCfg, joinConfigurations, hu]
      · simp [pairCfg, joinConfigurations, hwnA, huw.symm]
    change (if ∀ v, v ∉ ({u, w} : Finset (Vertex L)) →
        joinConfigurations A xA xAc v = joinConfigurations A yA yAc v then
        m (fun v => joinConfigurations A xA xAc v.val)
          (fun v => joinConfigurations A yA yAc v.val) else 0) =
      aPair (xA ⟨u, hu⟩, yA ⟨u, hu⟩) xA yA * bPair (xA ⟨u, hu⟩, yA ⟨u, hu⟩) xAc yAc
    rw [hcfg_x, hcfg_y]
    dsimp only [aPair, bPair]
    by_cases h0 : ∀ v : Vertex L, v ∉ ({u, w} : Finset (Vertex L)) →
        joinConfigurations A xA xAc v = joinConfigurations A yA yAc v
    · obtain ⟨h1, h2⟩ := hout_iff.mp h0
      rw [ite_eq_left h0, ite_eq_left ⟨rfl, rfl, h1⟩, ite_eq_left h2, one_mul]
    · rw [ite_eq_right h0]
      by_cases h1 : ∀ v : {v // v ∈ A}, v.val ≠ u → xA v = yA v
      · have h2 : ¬ ∀ v : {v // v ∈ Aᶜ}, v.val ≠ w → xAc v = yAc v :=
          fun h2 => h0 (hout_iff.mpr ⟨h1, h2⟩)
        rw [ite_eq_right h2, mul_zero]
      · have h1' : ¬ (xA ⟨u, hu⟩ = xA ⟨u, hu⟩ ∧ yA ⟨u, hu⟩ = yA ⟨u, hu⟩ ∧
            ∀ v : {v // v ∈ A}, v.val ≠ u → xA v = yA v) :=
          fun h => h1 h.2.2
        rw [ite_eq_right h1', zero_mul]
  · intro p hp
    have hnot : ¬ (xA ⟨u, hu⟩ = p.1 ∧ yA ⟨u, hu⟩ = p.2 ∧
        ∀ v : {v // v ∈ A}, v.val ≠ u → xA v = yA v) := by
      rintro ⟨h1, h2, _⟩
      exact hp (Prod.ext h1.symm h2.symm)
    change aPair p xA yA * bPair p xAc yAc = 0
    dsimp only [aPair]
    rw [ite_eq_right hnot, zero_mul]

/-- Every interaction operator supported on a crossing edge `e ∈ boundaryEdges A`
has operator cut Schmidt rank `≤ q ^ 2` across `(A, Aᶜ)`. -/
theorem hasCutSchmidtRankLe_of_boundaryEdge {L q : ℕ} {A : Finset (Vertex L)}
    {e : Edge L} {h : Operator L q}
    (he : e ∈ boundaryEdges A) (hh : SupportedOn h (EdgeSites e)) :
    HasCutSchmidtRankLe A h (q ^ 2) := by
  have hmem : (e.val.1 ∈ A ∧ e.val.2 ∈ Aᶜ) ∨ (e.val.1 ∈ Aᶜ ∧ e.val.2 ∈ A) := by
    simpa [boundaryEdges] using he
  rcases hmem with ⟨h1, h2⟩ | ⟨h1, h2⟩
  · exact hasCutSchmidtRankLe_pair_crossing h1 h2 hh
  · have hh' : SupportedOn h {e.val.2, e.val.1} := by
      simpa [EdgeSites, Finset.pair_comm] using hh
    exact hasCutSchmidtRankLe_pair_crossing h2 h1 hh'

/-- Interior bulk part of `Hamiltonian hv he`: onsite terms in `A` plus edges with
both endpoints in `A`. -/
def gridBulkInterior {L q : ℕ} (A : Finset (Vertex L))
    (hv : Vertex L → Operator L q) (he : Edge L → Operator L q) : Operator L q := by
  classical
  exact (∑ v ∈ A, hv v) +
    ∑ e ∈ Finset.univ.filter (fun e : Edge L => e.val.1 ∈ A ∧ e.val.2 ∈ A), he e

/-- Exterior bulk part of `Hamiltonian hv he`: onsite terms in `Aᶜ` plus edges with
both endpoints in `Aᶜ`. -/
def gridBulkExterior {L q : ℕ} (A : Finset (Vertex L))
    (hv : Vertex L → Operator L q) (he : Edge L → Operator L q) : Operator L q := by
  classical
  exact (∑ v ∈ Aᶜ, hv v) +
    ∑ e ∈ Finset.univ.filter (fun e : Edge L => e.val.1 ∈ Aᶜ ∧ e.val.2 ∈ Aᶜ), he e

/-- Exact spatial decomposition of any square-grid Hamiltonian across `(A, Aᶜ)` into
interior bulk `SupportedOn ... A`, exterior bulk `SupportedOn ... Aᶜ`, and crossing
boundary bonds `∑ e ∈ boundaryEdges A, he e`. -/
theorem hamiltonian_boundary_decomposition {L q : ℕ} (A : Finset (Vertex L))
    (hv : Vertex L → Operator L q) (he : Edge L → Operator L q)
    (hv_supp : ∀ v, SupportedOn (hv v) {v})
    (he_supp : ∀ e, SupportedOn (he e) (EdgeSites e)) :
    SupportedOn (gridBulkInterior A hv he) A ∧
    SupportedOn (gridBulkExterior A hv he) Aᶜ ∧
    Hamiltonian hv he =
      gridBulkInterior A hv he + gridBulkExterior A hv he +
        ∑ e ∈ boundaryEdges A, he e := by
  classical
  have hint_supp : SupportedOn (gridBulkInterior A hv he) A := by
    apply SupportedOn.add
    · apply SupportedOn.sum
      intro v hvA
      exact (hv_supp v).mono (Finset.singleton_subset_iff.mpr hvA)
    · apply SupportedOn.sum
      intro e heA
      have heA' : e.val.1 ∈ A ∧ e.val.2 ∈ A := (Finset.mem_filter.mp heA).2
      apply (he_supp e).mono
      intro u hu
      rcases Finset.mem_insert.mp hu with rfl | hu2
      · exact heA'.1
      · exact (Finset.mem_singleton.mp hu2) ▸ heA'.2
  have hext_supp : SupportedOn (gridBulkExterior A hv he) Aᶜ := by
    apply SupportedOn.add
    · apply SupportedOn.sum
      intro v hvAc
      exact (hv_supp v).mono (Finset.singleton_subset_iff.mpr hvAc)
    · apply SupportedOn.sum
      intro e heAc
      have heAc' : e.val.1 ∈ Aᶜ ∧ e.val.2 ∈ Aᶜ := (Finset.mem_filter.mp heAc).2
      apply (he_supp e).mono
      intro u hu
      rcases Finset.mem_insert.mp hu with rfl | hu2
      · exact heAc'.1
      · exact (Finset.mem_singleton.mp hu2) ▸ heAc'.2
  refine ⟨hint_supp, hext_supp, ?_⟩
  have hv_split : (∑ v : Vertex L, hv v) = (∑ v ∈ A, hv v) + ∑ v ∈ Aᶜ, hv v := by
    have hp := Finset.sum_filter_add_sum_filter_not (Finset.univ : Finset (Vertex L))
      (fun v => v ∈ A) hv
    have h1 : (Finset.univ : Finset (Vertex L)).filter (fun v => v ∈ A) = A := by
      ext v; simp
    have h2 : (Finset.univ : Finset (Vertex L)).filter (fun v => v ∉ A) = Aᶜ := by
      ext v; simp
    rw [h1, h2] at hp
    exact hp.symm
  have he_split : (∑ e : Edge L, he e) =
      (∑ e ∈ Finset.univ.filter (fun e : Edge L => e.val.1 ∈ A ∧ e.val.2 ∈ A), he e) +
      (∑ e ∈ Finset.univ.filter (fun e : Edge L => e.val.1 ∈ Aᶜ ∧ e.val.2 ∈ Aᶜ), he e) +
      ∑ e ∈ boundaryEdges A, he e := by
    ext x y
    unfold boundaryEdges
    simp only [Matrix.add_apply, Matrix.sum_apply, Finset.sum_filter]
    rw [← Finset.sum_add_distrib, ← Finset.sum_add_distrib]
    apply Finset.sum_congr rfl
    intro e _
    by_cases h1 : e.val.1 ∈ A <;> by_cases h2 : e.val.2 ∈ A <;>
      simp [h1, h2, Finset.mem_compl]
  unfold Hamiltonian gridBulkInterior gridBulkExterior
  rw [hv_split, he_split]
  abel

/-- **Automatic Square-Grid Local Hamiltonian Richardson AGSP Theorem**:
for any `1 ≤ L`, `2 ≤ q`, `IsGridHamiltonian J hv he` with `UniqueGround` and
`FullSystemGap` (`0 < Δ`), the `m`-step Richardson filter matrix at `E_max = 3 * L ^ 2 * J`
is an explicit `((2 + |boundaryEdges A| * q ^ 2) ^ m, r ^ m)` cut-operator AGSP across `A`,
where `|boundaryEdges A| = boundary A` and `0 ≤ r < 1`. -/
theorem grid_hamiltonian_richardson_isCutOperatorAGSP {L q : ℕ} {J E₀ Δ : ℝ}
    {hv : Vertex L → Operator L q} {he : Edge L → Operator L q}
    {Ω : State L q} (hL : 1 ≤ L) (hq : 2 ≤ q)
    (hH : IsGridHamiltonian J hv he)
    (hground : UniqueGround (Hamiltonian hv he) Ω E₀)
    (hgap : FullSystemGap (Hamiltonian hv he) Ω E₀ Δ) (hΔ : 0 < Δ)
    (A : Finset (Vertex L)) (m : ℕ) :
    let E_max := (3 * (L : ℝ) ^ 2) * J
    let K_m := richardsonStepMatrix (Hamiltonian hv he) E₀ Δ E_max ^ m
    IsCutOperatorAGSP Ω A K_m
      ((2 + (boundaryEdges A).card * q ^ 2) ^ m)
      ((richardsonRatio E₀ Δ E_max) ^ m) ∧
    ((boundaryEdges A).card : ℝ) = boundary A ∧
    0 ≤ richardsonRatio E₀ Δ E_max ∧
    richardsonRatio E₀ Δ E_max < 1 := by
  dsimp only
  let E_max := (3 * (L : ℝ) ^ 2) * J
  have hmax : ∀ φ : State L q,
      (inner ℂ φ (asMap (Hamiltonian hv he) φ)).re ≤ E_max * ‖φ‖ ^ 2 :=
    fun φ => (le_abs_self _).trans (abs_expectation_hamiltonian_le hH φ).2
  have hceil : E₀ + Δ ≤ E_max :=
    ground_add_gap_le_of_exists_orthogonal hgap hmax (exists_nonzero_orthogonal_grid hL hq Ω)
  obtain ⟨hint, hext, hdecomp⟩ := hamiltonian_boundary_decomposition A hv he
    (fun v => (hH.1 v).1) (fun e => (hH.2.1 e).1)
  have hcert := richardson_boundary_isCutOperatorAGSP hH.2.2 hground.2.1 hgap hΔ hmax hceil
    hint hext
    (fun e heA => hasCutSchmidtRankLe_of_boundaryEdge heA (hH.2.1 e).1)
    hdecomp m
  have hr := richardsonRatio_bounds hΔ hceil
  exact ⟨hcert.2.2.2, card_boundaryEdges_eq_boundary A, hr.1, hr.2⟩

/-! ## 3. Genuinely entangled non-product Bell-dimer positive controls (`L = 2, q = 2`) -/

/-- Rank-1 pure-state projector matrix `|Ψ⟩⟨Ψ|` on the grid configuration space. -/
def stateProjector {L q : ℕ} (Ψ : State L q) : Operator L q :=
  Matrix.vecMulVec (Ψ : Configuration L q → ℂ) (star (Ψ : Configuration L q → ℂ))

/-- **Projector Cut-Rank Square Law**: if a state `Ψ` has bipartite state Schmidt rank
`≤ r` across `(A, Aᶜ)`, then its pure-state projector `|Ψ⟩⟨Ψ|` has operator cut
Schmidt rank `≤ r * r` across `(A, Aᶜ)`. -/
theorem hasCutSchmidtRankLe_stateProjector {L q : ℕ} {A : Finset (Vertex L)}
    {Ψ : State L q} {r : ℕ} (hΨ : HasStateSchmidtRankLe A Ψ r) :
    HasCutSchmidtRankLe A (stateProjector Ψ) (r * r) := by
  obtain ⟨u, v, huv⟩ := (hasStateSchmidtRankLe_iff_sum_vecMulVec A Ψ r).mp hΨ
  let e : Fin (r * r) ≃ Fin r × Fin r := finProdFinEquiv.symm
  let a (k : Fin (r * r)) : Matrix (RegionConfiguration q A) (RegionConfiguration q A) ℂ :=
    Matrix.vecMulVec (u (e k).1) (star (u (e k).2))
  let b (k : Fin (r * r)) : Matrix (RegionConfiguration q Aᶜ) (RegionConfiguration q Aᶜ) ℂ :=
    Matrix.vecMulVec (v (e k).1) (star (v (e k).2))
  refine ⟨a, b, ?_⟩
  apply splitOperator_injective A
  ext ⟨xA, xAc⟩ ⟨yA, yAc⟩
  rw [splitOperator_sum]
  simp only [Matrix.sum_apply, splitOperator_liftCutProduct, Matrix.kroneckerMap_apply]
  rw [Equiv.sum_comp e (fun p =>
    Matrix.vecMulVec (u p.1) (star (u p.2)) xA yA *
      Matrix.vecMulVec (v p.1) (star (v p.2)) xAc yAc)]
  have hΨ_val (zA : RegionConfiguration q A) (zAc : RegionConfiguration q Aᶜ) :
      Ψ (configurationEquiv A (zA, zAc)) = ∑ i : Fin r, u i zA * v i zAc := by
    have h := congrFun (congrFun huv zA) zAc
    simpa [coefficientMatrix, configurationEquiv, Matrix.sum_apply,
      Matrix.vecMulVec_apply] using h
  change Ψ (configurationEquiv A (xA, xAc)) *
      star (Ψ (configurationEquiv A (yA, yAc))) = _
  rw [hΨ_val xA xAc, hΨ_val yA yAc, star_sum, Fintype.sum_prod_type]
  rw [Finset.sum_mul]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun j _ => ?_
  simp only [Matrix.vecMulVec_apply, Pi.star_apply, star_mul']
  ring

/-- Corner 1-qubit region `A = {(0, 0)}` on the `2 × 2` qubit grid, separating the two
endpoints `(0, 0)` and `(0, 1)` of `originHorizEdge`. -/
def originCornerCut : Finset (Vertex 2) := {(0, 0)}

/-- Explicit interacting Bell-dimer projector Hamiltonian `H_Bell = 1 - |Φ⁺⟩⟨Φ⁺|`
on `L = 2, q = 2`, where `|Φ⁺⟩ = originBellDimer` is maximally entangled across
`originCornerCut = {(0, 0)}`. -/
def bellDimerParentHamiltonian : Operator 2 2 :=
  parentHamiltonian originBellDimer

/-- `originBellDimer` has strictly nonzero overlap `1 / √2 ≠ 0` with the cut-product
all-zero basis state across `originCornerCut`. -/
theorem originBellDimer_overlap_zeroProduct_ne_zero :
    inner ℂ originBellDimer
      (regionProductState originCornerCut
        (Ket.basis (fun _ => (0 : Fin 2)))
        (Ket.basis (fun _ => (0 : Fin 2)))) ≠ 0 := by
  let φ := regionProductState originCornerCut
    (Ket.basis (fun _ => (0 : Fin 2)))
    (Ket.basis (fun _ => (0 : Fin 2)))
  have hφ_eq : φ = productGround (fun _ : Vertex 2 => (0 : Fin 2)) := by
    classical
    ext x
    have h00 : configurationEquiv (q := 2) originCornerCut ((fun _ => 0), (fun _ => 0)) =
        (fun _ => 0) := by
      funext v; simp [configurationEquiv, joinConfigurations]
    let p := (configurationEquiv (q := 2) originCornerCut).symm x
    have hiff : x = (fun _ => 0) ↔ p.1 = (fun _ => 0) ∧ p.2 = (fun _ => 0) := by
      constructor
      · rintro rfl
        exact ⟨rfl, rfl⟩
      · rintro ⟨h1, h2⟩
        have hp_eq : p = ((fun _ => 0), (fun _ => 0)) := Prod.ext h1 h2
        calc
          x = configurationEquiv (q := 2) originCornerCut p :=
            ((configurationEquiv (q := 2) originCornerCut).apply_symm_apply x).symm
          _ = (fun _ => 0) := by rw [hp_eq, h00]
    change (Ket.basis (fun _ => (0 : Fin 2)) ⊗ᵠ Ket.basis (fun _ => (0 : Fin 2))).vec p =
      productGround (fun _ : Vertex 2 => (0 : Fin 2)) x
    simp only [productGround, PiLp.single_apply, Ket.prod, Ket.basis, Ket.apply]
    by_cases hx : x = (fun _ => 0)
    · obtain ⟨h1, h2⟩ := hiff.mp hx
      rw [ite_eq_left hx, ite_eq_left h1.symm, ite_eq_left h2.symm, one_mul]
    · rw [ite_eq_right hx]
      by_cases h1 : p.1 = (fun _ => 0)
      · have h2 : p.2 ≠ (fun _ => 0) := fun h2 => hx (hiff.mpr ⟨h1, h2⟩)
        rw [ite_eq_right (Ne.symm h2), mul_zero]
      · rw [ite_eq_right (Ne.symm h1), zero_mul]
  change inner ℂ originBellDimer φ ≠ 0
  rw [hφ_eq, ← inner_conj_symm]
  simp only [starRingEnd_apply, star_ne_zero]
  have hin : inner ℂ (productGround (fun _ : Vertex 2 => (0 : Fin 2))) originBellDimer =
      originBellDimer (fun _ => 0) := by
    simp [productGround, EuclideanSpace.inner_single_left]
  rw [hin]
  have hval : originBellDimer (fun _ => 0) = (Ket.MES (Fin 2)).vec (0, 0) := by
    change (Ket.MES (Fin 2)).vec
        (edgeBellCoordinates originHorizEdge (fun _ => 0)) *
      (Ket.basis (fun _ : {v : Vertex 2 // v ∈ (EdgeSites originHorizEdge)ᶜ} =>
        (0 : Fin 2))).vec (fun _ => 0) = _
    have hc : edgeBellCoordinates originHorizEdge (fun _ => 0) = (0, 0) := rfl
    rw [hc]
    simp [Ket.basis]
  rw [hval]
  simp only [Ket.MES, Fintype.card_fin]
  exact one_div_ne_zero (Complex.ofReal_ne_zero.mpr (ne_of_gt (Real.sqrt_pos.mpr (by norm_num))))

/-- At `E₀ = 0, Δ = 1, E_max = 1`, the 1-step Richardson contraction factor vanishes
identically (`(1 - 0 - 1) / (1 - 0 + 1) = 0`), and `richardsonStepMatrix` equals
`stateProjector originBellDimer`. -/
theorem bellDimer_richardsonStep_eq_projector :
    richardsonRatio 0 1 1 = 0 ∧
    richardsonStepMatrix bellDimerParentHamiltonian 0 1 1 =
      stateProjector originBellDimer := by
  refine ⟨by unfold richardsonRatio; norm_num, ?_⟩
  ext x y
  simp [richardsonStepMatrix, affineFilterStepMatrix, richardsonCenter,
    bellDimerParentHamiltonian, parentHamiltonian, stateProjector]

/-- **Positive Control A (Exact Non-Product Entangled Bell-Dimer AGSP)**:
`bellDimerParentHamiltonian = 1 - |Φ⁺⟩⟨Φ⁺|` on `L = 2, q = 2` has `originBellDimer`
as its unique normalized ground state at `E₀ = 0` with spectral gap `Δ = 1` and
spectral ceiling `E_max = 1`; its 1-step Richardson filter `K₁` has contraction
factor `0`, satisfies `IsCutOperatorAGSP originBellDimer originCornerCut K₁ 4 0`,
provably fails `HasCutSchmidtRankLe originCornerCut K₁ 1` (since `S(ρ_A) = log 2 > 0`),
and directly feeds `area_law_of_exact_boundary_agsp` across `originCornerCut`. -/
theorem bellDimer_parent_hamiltonian_agsp_control :
    let K₁ := richardsonStepMatrix bellDimerParentHamiltonian 0 1 1
    UniqueGround bellDimerParentHamiltonian originBellDimer 0 ∧
    FullSystemGap bellDimerParentHamiltonian originBellDimer 0 1 ∧
    (∀ ψ : State 2 2, (inner ℂ ψ (asMap bellDimerParentHamiltonian ψ)).re ≤ 1 * ‖ψ‖ ^ 2) ∧
    IsCutOperatorAGSP originBellDimer originCornerCut K₁ 4 0 ∧
    ¬ HasCutSchmidtRankLe originCornerCut K₁ 1 ∧
    vonNeumannEntropy originBellDimer originCornerCut = Real.log 2 ∧
    vonNeumannEntropy originBellDimer originCornerCut ≤
      Real.log (2 : ℕ) * boundary originCornerCut := by
  dsimp only
  let K₁ := richardsonStepMatrix bellDimerParentHamiltonian 0 1 1
  have hnorm : ‖originBellDimer‖ = 1 := edgeBellState_norm originHorizEdge
  have hug : UniqueGround bellDimerParentHamiltonian originBellDimer 0 :=
    parentHamiltonian_uniqueGround originBellDimer hnorm
  have hgap : FullSystemGap bellDimerParentHamiltonian originBellDimer 0 1 :=
    parentHamiltonian_gap originBellDimer
  have hmax (ψ : State 2 2) :
      (inner ℂ ψ (asMap bellDimerParentHamiltonian ψ)).re ≤ 1 * ‖ψ‖ ^ 2 := by
    rw [bellDimerParentHamiltonian, parentHamiltonian_expectation]
    nlinarith [sq_nonneg ‖inner ℂ originBellDimer ψ‖]
  obtain ⟨hrat0, hK₁_proj⟩ := bellDimer_richardsonStep_eq_projector
  have hstate2 : HasStateSchmidtRankLe originCornerCut originBellDimer 2 :=
    bell_dimer_cutRank_control.2.1
  have hK₁_rank4 : HasCutSchmidtRankLe originCornerCut K₁ 4 := by
    rw [show K₁ = stateProjector originBellDimer from hK₁_proj]
    exact hasCutSchmidtRankLe_stateProjector hstate2
  have hagsp4 : IsCutOperatorAGSP originBellDimer originCornerCut K₁ 4 0 := by
    have hK₁_pow : asMap K₁ = richardsonFilterCLM bellDimerParentHamiltonian 0 1 1 ^ 1 := by
      simpa [K₁] using asMap_richardsonStepMatrix_pow bellDimerParentHamiltonian 0 1 1 1
    have h1 := isCutOperatorAGSP_of_richardson
      (parentHamiltonian_isHermitian originBellDimer)
      hug.2.1 hgap zero_lt_one hmax (by norm_num) hK₁_pow hK₁_rank4
    simpa [hrat0] using h1
  have hent : vonNeumannEntropy originBellDimer originCornerCut = Real.log 2 :=
    bell_dimer_cutRank_control.2.2.2.1
  have hoverlap := originBellDimer_overlap_zeroProduct_ne_zero
  have hnot_rank1 : ¬ HasCutSchmidtRankLe originCornerCut K₁ 1 := by
    intro hr1
    have hagsp1 : IsCutOperatorAGSP originBellDimer originCornerCut K₁ 1 0 :=
      ⟨hr1, hagsp4.2.1, hagsp4.2.2⟩
    have hzero_ent := area_law_of_exact_boundary_agsp
      (d_cut := 1) (k := 0) hnorm hagsp1 hoverlap (by norm_num)
      (by rw [originCornerCut, corner_boundary]; norm_num)
    simp only [Nat.cast_one, Real.log_one, zero_mul, hent] at hzero_ent
    linarith [Real.log_pos (by norm_num : (1 : ℝ) < 2)]
  have harea : vonNeumannEntropy originBellDimer originCornerCut ≤
      Real.log (2 : ℕ) * boundary originCornerCut :=
    area_law_of_exact_boundary_agsp
      (d_cut := 2) (k := 2) hnorm hagsp4 hoverlap (by norm_num)
      (by rw [originCornerCut, corner_boundary]; norm_num)
  exact ⟨hug, hgap, hmax, hagsp4, hnot_rank1, hent, harea⟩

/-- Local onsite terms for the nearest-neighbor `IsGridHamiltonian` Bell dimer on `L = 2, q = 2`. -/
def localBellDimerOnsite : Vertex 2 → Operator 2 2 :=
  edgeDressedOnsite (fun _ => 0) originHorizEdge

/-- Local nearest-neighbor edge terms for the `IsGridHamiltonian` Bell dimer on `L = 2, q = 2`,
nonvanishing only on the single crossing edge `originHorizEdge = ((0, 0), (0, 1))`. -/
def localBellDimerInteraction : Edge 2 → Operator 2 2 :=
  edgeDressedInteraction (fun _ => 0) originHorizEdge
    (liftLocalUnitary (EdgeSites originHorizEdge) (edgeBellGate originHorizEdge))

/-- Nearest-neighbor interacting Hamiltonian on `L = 2, q = 2` with unique entangled
ground state `originBellDimer`. -/
def localBellDimerHamiltonian : Operator 2 2 :=
  Hamiltonian localBellDimerOnsite localBellDimerInteraction

/-- **Positive Control B (Nearest-Neighbor `IsGridHamiltonian` Entangled Bell-Dimer AGSP Family)**:
`localBellDimerHamiltonian` satisfies `IsGridHamiltonian 2`, `UniqueGround ... originBellDimer 0`,
`FullSystemGap ... originBellDimer 0 1`, and spectral ceiling `E_max = 4`; across
`originCornerCut = {(0, 0)}`, its single active crossing bond `originHorizEdge` has
cut-rank `≤ 4`, so `richardson_boundary_isCutOperatorAGSP` produces an explicit
`(6 ^ m, (3 / 5) ^ m)` `IsCutOperatorAGSP` family for every `m : ℕ`. -/
theorem local_bellDimer_grid_agsp_control (m : ℕ) :
    IsGridHamiltonian 2 localBellDimerOnsite localBellDimerInteraction ∧
    UniqueGround localBellDimerHamiltonian originBellDimer 0 ∧
    FullSystemGap localBellDimerHamiltonian originBellDimer 0 1 ∧
    IsCutOperatorAGSP originBellDimer originCornerCut
      (richardsonStepMatrix localBellDimerHamiltonian 0 1 4 ^ m)
      (6 ^ m) ((3 / 5 : ℝ) ^ m) := by
  classical
  let c₀ : Configuration 2 2 := fun _ => 0
  let U := liftLocalUnitary (EdgeSites originHorizEdge) (edgeBellGate originHorizEdge)
  have hsU : SupportedOn U.val (EdgeSites originHorizEdge) :=
    ⟨(edgeBellGate originHorizEdge).val, rfl⟩
  have hgrid : IsGridHamiltonian 2 localBellDimerOnsite localBellDimerInteraction :=
    edgeDressed_isGrid c₀ originHorizEdge U hsU
  have hprep : unitaryStateEquiv U (productGround c₀) = originBellDimer :=
    edgeBellGate_prepares originHorizEdge
  obtain ⟨hug, hgap⟩ := edgeDressed_ground_gap c₀ originHorizEdge U hsU
  rw [hprep] at hug hgap
  have hmax (ψ : State 2 2) :
      (inner ℂ ψ (asMap localBellDimerHamiltonian ψ)).re ≤ 4 * ‖ψ‖ ^ 2 := by
    let φ := (unitaryStateEquiv U).symm ψ
    have hnorm_φ : ‖φ‖ = ‖ψ‖ := (unitaryStateEquiv U).symm.norm_map ψ
    have hexp : (inner ℂ ψ (asMap localBellDimerHamiltonian ψ)).re =
        ∑ x : Configuration 2 2, mismatchEnergy c₀ x * ‖φ x‖ ^ 2 := by
      change (inner ℂ ψ (asMap (Hamiltonian localBellDimerOnsite localBellDimerInteraction) ψ)).re = _
      rw [localBellDimerOnsite, localBellDimerInteraction,
        edgeDressed_total c₀ originHorizEdge U hsU,
        conjugateHamiltonian_expectation, productHamiltonian_expectation]
    rw [hexp, ← hnorm_φ, EuclideanSpace.norm_sq_eq, Finset.mul_sum]
    apply Finset.sum_le_sum
    intro x _
    have hm_le : mismatchEnergy c₀ x ≤ 4 := by
      have hcard : (Finset.univ : Finset (Vertex 2)).card = 4 := by decide
      calc
        mismatchEnergy c₀ x ≤ ∑ _v : Vertex 2, (1 : ℝ) :=
          Finset.sum_le_sum fun v _ => by split_ifs <;> norm_num
        _ = 4 := by simp [hcard]
    exact mul_le_mul_of_nonneg_right hm_le (sq_nonneg _)
  let H_A : Operator 2 2 := ∑ v ∈ originCornerCut, localBellDimerOnsite v
  let H_Ac : Operator 2 2 := ∑ v ∈ originCornerCutᶜ, localBellDimerOnsite v
  have hA_supp : SupportedOn H_A originCornerCut :=
    SupportedOn.sum _ _ _ fun v hv => (hgrid.1 v).1.mono (Finset.singleton_subset_iff.mpr hv)
  have hAc_supp : SupportedOn H_Ac originCornerCutᶜ :=
    SupportedOn.sum _ _ _ fun v hv => (hgrid.1 v).1.mono (Finset.singleton_subset_iff.mpr hv)
  have hdecomp : localBellDimerHamiltonian =
      H_A + H_Ac + ∑ e ∈ ({originHorizEdge} : Finset (Edge 2)), localBellDimerInteraction e := by
    have hv_split : (∑ v : Vertex 2, localBellDimerOnsite v) = H_A + H_Ac := by
      have hp := Finset.sum_filter_add_sum_filter_not (Finset.univ : Finset (Vertex 2))
        (fun v => v ∈ originCornerCut) localBellDimerOnsite
      have h1 : (Finset.univ : Finset (Vertex 2)).filter (fun v => v ∈ originCornerCut) =
          originCornerCut := by ext v; simp
      have h2 : (Finset.univ : Finset (Vertex 2)).filter (fun v => v ∉ originCornerCut) =
          originCornerCutᶜ := by ext v; simp
      rw [h1, h2] at hp
      exact hp.symm
    have he_single : (∑ e : Edge 2, localBellDimerInteraction e) =
        ∑ e ∈ ({originHorizEdge} : Finset (Edge 2)), localBellDimerInteraction e := by
      rw [Finset.sum_singleton, Finset.sum_eq_single originHorizEdge]
      · intro e _ hne
        simp [localBellDimerInteraction, edgeDressedInteraction, hne]
      · intro habs
        exact (habs (Finset.mem_univ _)).elim
    unfold localBellDimerHamiltonian Hamiltonian
    rw [hv_split, he_single]
  have hcross : originHorizEdge ∈ boundaryEdges originCornerCut := by
    have h1 : originHorizEdge.val.1 ∈ originCornerCut := by decide
    have h2 : originHorizEdge.val.2 ∈ originCornerCutᶜ := by decide
    exact Finset.mem_filter.mpr ⟨Finset.mem_univ _, Or.inl ⟨h1, h2⟩⟩
  have hbond_rank : ∀ e ∈ ({originHorizEdge} : Finset (Edge 2)),
      HasCutSchmidtRankLe originCornerCut (localBellDimerInteraction e) 4 := by
    intro e he_mem
    have rfl_e : e = originHorizEdge := Finset.mem_singleton.mp he_mem
    subst rfl_e
    simpa using hasCutSchmidtRankLe_of_boundaryEdge hcross (hgrid.2.1 originHorizEdge).1
  have hcert := (richardson_boundary_isCutOperatorAGSP
    hgrid.2.2 hug.2.1 hgap zero_lt_one hmax (by norm_num)
    hA_supp hAc_supp hbond_rank hdecomp m).2.2.2
  have hrat : richardsonRatio 0 1 4 = (3 / 5 : ℝ) := by
    unfold richardsonRatio
    norm_num
  have h6 : (2 + ({originHorizEdge} : Finset (Edge 2)).card * 4) ^ m = 6 ^ m := by
    rw [Finset.card_singleton]
  rw [h6, hrat] at hcert
  exact ⟨hgrid, hug, hgap, hcert⟩

/-! ## Inline concrete instantiations, `#check` probes, and pure-kernel guards -/

example : ((boundaryEdges originCornerCut).card : ℝ) = 2 := by
  rw [card_boundaryEdges_eq_boundary, originCornerCut, corner_boundary]

example : IsCutOperatorAGSP originBellDimer originCornerCut
    (richardsonStepMatrix bellDimerParentHamiltonian 0 1 1) 4 0 :=
  bellDimer_parent_hamiltonian_agsp_control.2.2.2.1

example : IsCutOperatorAGSP originBellDimer originCornerCut
    (richardsonStepMatrix localBellDimerHamiltonian 0 1 4 ^ 2) 36 (9 / 25 : ℝ) := by
  have h := (local_bellDimer_grid_agsp_control 2).2.2.2
  norm_num at h
  exact h

#check hasCutSchmidtRankLe_zero
#check hasCutSchmidtRankLe_one
#check hasCutSchmidtRankLe_bulk_add
#check hasCutSchmidtRankLe_affine_supported_bulk
#check hasCutSchmidtRankLe_add
#check hasCutSchmidtRankLe_sum_const
#check hasCutSchmidtRankLe_mul
#check hasCutSchmidtRankLe_pow
#check richardsonStepMatrix_eq_one_sub
#check hasCutSchmidtRankLe_richardsonStepMatrix_pow
#check richardson_boundary_isCutOperatorAGSP
#check card_boundaryEdges_eq_boundary
#check hasCutSchmidtRankLe_of_boundaryEdge
#check grid_hamiltonian_richardson_isCutOperatorAGSP
#check hasCutSchmidtRankLe_stateProjector
#check bellDimer_parent_hamiltonian_agsp_control
#check local_bellDimer_grid_agsp_control

-- Every theorem guarded by both `assert_no_sorry` and `assert_pure_kernel`
assert_no_sorry liftCutProduct_zero_left
assert_pure_kernel liftCutProduct_zero_left
assert_no_sorry liftCutProduct_zero_right
assert_pure_kernel liftCutProduct_zero_right
assert_no_sorry liftCutProduct_one_one
assert_pure_kernel liftCutProduct_one_one
assert_no_sorry liftLocal_eq_liftCutProduct
assert_pure_kernel liftLocal_eq_liftCutProduct
assert_no_sorry liftLocal_compl_eq_liftCutProduct
assert_pure_kernel liftLocal_compl_eq_liftCutProduct
assert_no_sorry smul_liftCutProduct
assert_pure_kernel smul_liftCutProduct
assert_no_sorry liftCutProduct_mul_liftCutProduct
assert_pure_kernel liftCutProduct_mul_liftCutProduct
assert_no_sorry splitOperator_sum
assert_pure_kernel splitOperator_sum
assert_no_sorry hasCutSchmidtRankLe_zero
assert_pure_kernel hasCutSchmidtRankLe_zero
assert_no_sorry hasCutSchmidtRankLe_zero_of_nat
assert_pure_kernel hasCutSchmidtRankLe_zero_of_nat
assert_no_sorry hasCutSchmidtRankLe_one
assert_pure_kernel hasCutSchmidtRankLe_one
assert_no_sorry hasCutSchmidtRankLe_liftCutProduct
assert_pure_kernel hasCutSchmidtRankLe_liftCutProduct
assert_no_sorry hasCutSchmidtRankLe_liftLocal
assert_pure_kernel hasCutSchmidtRankLe_liftLocal
assert_no_sorry hasCutSchmidtRankLe_liftLocal_compl
assert_pure_kernel hasCutSchmidtRankLe_liftLocal_compl
assert_no_sorry hasCutSchmidtRankLe_of_supportedOn_subset
assert_pure_kernel hasCutSchmidtRankLe_of_supportedOn_subset
assert_no_sorry hasCutSchmidtRankLe_of_supportedOn_subset_compl
assert_pure_kernel hasCutSchmidtRankLe_of_supportedOn_subset_compl
assert_no_sorry hasCutSchmidtRankLe_smul
assert_pure_kernel hasCutSchmidtRankLe_smul
assert_no_sorry hasCutSchmidtRankLe_neg
assert_pure_kernel hasCutSchmidtRankLe_neg
assert_no_sorry hasCutSchmidtRankLe_add
assert_pure_kernel hasCutSchmidtRankLe_add
assert_no_sorry hasCutSchmidtRankLe_sub
assert_pure_kernel hasCutSchmidtRankLe_sub
assert_no_sorry hasCutSchmidtRankLe_mono
assert_pure_kernel hasCutSchmidtRankLe_mono
assert_no_sorry hasCutSchmidtRankLe_bulk_add
assert_pure_kernel hasCutSchmidtRankLe_bulk_add
assert_no_sorry hasCutSchmidtRankLe_supported_bulk
assert_pure_kernel hasCutSchmidtRankLe_supported_bulk
assert_no_sorry hasCutSchmidtRankLe_affine_supported_bulk
assert_pure_kernel hasCutSchmidtRankLe_affine_supported_bulk
assert_no_sorry hasCutSchmidtRankLe_sum
assert_pure_kernel hasCutSchmidtRankLe_sum
assert_no_sorry hasCutSchmidtRankLe_sum_const
assert_pure_kernel hasCutSchmidtRankLe_sum_const
assert_no_sorry hasCutSchmidtRankLe_mul
assert_pure_kernel hasCutSchmidtRankLe_mul
assert_no_sorry hasCutSchmidtRankLe_pow
assert_pure_kernel hasCutSchmidtRankLe_pow
assert_no_sorry asMap_mul_and_pow
assert_pure_kernel asMap_mul_and_pow
assert_pure_kernel affineFilterStepMatrix
assert_pure_kernel richardsonStepMatrix
assert_no_sorry richardsonStepMatrix_eq_one_sub
assert_pure_kernel richardsonStepMatrix_eq_one_sub
assert_no_sorry asMap_affineFilterStepMatrix
assert_pure_kernel asMap_affineFilterStepMatrix
assert_no_sorry asMap_richardsonStepMatrix
assert_pure_kernel asMap_richardsonStepMatrix
assert_no_sorry asMap_richardsonStepMatrix_pow
assert_pure_kernel asMap_richardsonStepMatrix_pow
assert_no_sorry hasCutSchmidtRankLe_affineFilterStepMatrix
assert_pure_kernel hasCutSchmidtRankLe_affineFilterStepMatrix
assert_no_sorry hasCutSchmidtRankLe_richardsonStepMatrix
assert_pure_kernel hasCutSchmidtRankLe_richardsonStepMatrix
assert_no_sorry hasCutSchmidtRankLe_richardsonStepMatrix_pow
assert_pure_kernel hasCutSchmidtRankLe_richardsonStepMatrix_pow
assert_no_sorry richardson_boundary_isCutOperatorAGSP
assert_pure_kernel richardson_boundary_isCutOperatorAGSP
assert_pure_kernel boundaryEdges
assert_no_sorry forwardAdjacent_coord_sum
assert_pure_kernel forwardAdjacent_coord_sum
assert_no_sorry not_forwardAdjacent_symm
assert_pure_kernel not_forwardAdjacent_symm
assert_no_sorry card_boundaryEdges_eq_boundary
assert_pure_kernel card_boundaryEdges_eq_boundary
assert_no_sorry hasCutSchmidtRankLe_pair_crossing
assert_pure_kernel hasCutSchmidtRankLe_pair_crossing
assert_no_sorry hasCutSchmidtRankLe_of_boundaryEdge
assert_pure_kernel hasCutSchmidtRankLe_of_boundaryEdge
assert_pure_kernel gridBulkInterior
assert_pure_kernel gridBulkExterior
assert_no_sorry hamiltonian_boundary_decomposition
assert_pure_kernel hamiltonian_boundary_decomposition
assert_no_sorry grid_hamiltonian_richardson_isCutOperatorAGSP
assert_pure_kernel grid_hamiltonian_richardson_isCutOperatorAGSP
assert_pure_kernel stateProjector
assert_no_sorry hasCutSchmidtRankLe_stateProjector
assert_pure_kernel hasCutSchmidtRankLe_stateProjector
assert_pure_kernel originCornerCut
assert_pure_kernel bellDimerParentHamiltonian
assert_no_sorry originBellDimer_overlap_zeroProduct_ne_zero
assert_pure_kernel originBellDimer_overlap_zeroProduct_ne_zero
assert_no_sorry bellDimer_richardsonStep_eq_projector
assert_pure_kernel bellDimer_richardsonStep_eq_projector
assert_no_sorry bellDimer_parent_hamiltonian_agsp_control
assert_pure_kernel bellDimer_parent_hamiltonian_agsp_control
assert_pure_kernel localBellDimerOnsite
assert_pure_kernel localBellDimerInteraction
assert_pure_kernel localBellDimerHamiltonian
assert_no_sorry local_bellDimer_grid_agsp_control
assert_pure_kernel local_bellDimer_grid_agsp_control

#print axioms hasCutSchmidtRankLe_pow
#print axioms richardson_boundary_isCutOperatorAGSP
#print axioms grid_hamiltonian_richardson_isCutOperatorAGSP
#print axioms bellDimer_parent_hamiltonian_agsp_control
#print axioms local_bellDimer_grid_agsp_control

end PhysProof.GridAreaLaw
