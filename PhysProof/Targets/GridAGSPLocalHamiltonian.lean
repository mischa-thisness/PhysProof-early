/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: PhysProof Contributors
-/

/- @dashboard
id: grid_agsp_local_hamiltonian
label: Operator Cut-Rank Upper-Bound Rules and Grid Richardson AGSP Bounds
domain: quantum_info
phase: 6
difficulty: medium
blocks:
blockedBy: grid_agsp
desc: Pure-kernel upper-bound rules for HasCutSchmidtRankLe across a bipartition (A, A^c), degree-m Richardson matrix IsCutOperatorAGSP certificates from CrossingEdge boundary decompositions, delta > 0 seed-state and Weyl-Holder von Neumann entropy perturbation compositions, and multi-qubit cut Bell-dimer positive/rejecting controls on L = 2 and L = 3.
relevance: Provides upper-bound algebra for operator Schmidt rank across a grid cut, derives ((2 + |CrossingEdge A| * q^2)^m, r^m) IsCutOperatorAGSP certificates for m-th powers of the one-step shifted-center Richardson matrix of any gapped IsGridHamiltonian, composes delta > 0 AGSPs with seed-state approximation and finite-dimensional Weyl-Holder entropy bounds, and validates sub-maximal cut ranks on 2-qubit (6 < 16 and 10 < 16, paired with a rank-16 rejecting SWAP control) and 4-qubit (6 < 256 and 18 < 256) cuts. Because the bulk ceiling E_max = 3 * L^2 * J makes degree m grow with L^2 at fixed contraction and the perturbation tail carries q^|A|, these bounds are finite-size polynomial-filter estimates; GridAreaLaw.uniform_area_law_unconditional remains open and this module does not bear on it.
ref: Arad, Kitaev, Landau & Vazirani (2013); Hastings (2007)
url: https://arxiv.org/abs/1301.1162
links:
  - Arad, Kitaev, Landau, Vazirani, An area law and sub-exponential algorithm for 1D systems (2013) | https://arxiv.org/abs/1301.1162 | paper
  - Hastings, An area law for one-dimensional quantum systems (2007) | https://arxiv.org/abs/0705.2024 | paper
integrity: 100
findings: 0
contagion: 0
---
# Operator Cut-Rank Upper-Bound Rules and Grid Richardson AGSP Bounds

Upper-bound rules for `HasCutSchmidtRankLe` across `(A, Aᶜ)`, boundary-bond degree-`m`
Richardson `IsCutOperatorAGSP` bounds, `δ > 0` entropy perturbation composition, and
sub-maximal multi-qubit cut controls in pure kernel.
-/

/- NARRATIVE
This module builds on PhysProof/Targets/GridAGSP.lean to formalize operator Schmidt-rank
upper-bound rules across a square-grid bipartition (A, A^c), degree-m Richardson matrix
IsCutOperatorAGSP bounds for local grid Hamiltonians, delta > 0 seed-state and entropy
perturbation compositions, and sub-maximal multi-qubit cut controls. Section 1 proves
upper-bound rules for HasCutSchmidtRankLe (zero, identity, interior/exterior local
operators, affine identity shifts alpha * 1 + beta * (H_A + H_{A^c}) of decoupled bulk
Hamiltonians at cut-rank <= 2 independent of bulk volume, scalar multiples, sums via
Fin.addCases, products via finProdFinEquiv, and powers K^m at cut-rank <= D^m; companion
realignment rank lower bounds live in GridAGSP.reshuffleCutMatrix_rank_le_of_hasCutSchmidtRankLe).
Section 2 realizes the 1-step shifted-center Richardson operator as richardsonStepMatrix,
uses the existing CrossingEdge bijection from GridCircuitBoundary.lean (|CrossingEdge A| = boundary A)
to prove that m-th powers of richardsonStepMatrix for any gapped IsGridHamiltonian form
a ((2 + |CrossingEdge A| * q^2)^m, r^m) IsCutOperatorAGSP, and composes this delta = r^m > 0
family directly with GridAGSP's seed-state approximation and Weyl-Holder von Neumann
entropy perturbation theorems (including asymptotic tail decay as m -> infinity). Because
E_max = 3 * L^2 * J makes the contraction ratio 1 - r = O(Delta / (L^2 * J)), achieving a
fixed contraction error requires polynomial degree m scaling with lattice volume L^2, so
the resulting log-rank term m * log(2 + boundary A * q^2) scales with volume rather than
giving a uniform area law. Section 3 constructs entangled Bell-dimer positive controls
across 2-qubit (rowZeroCut on L = 2, generic operator rank ceiling 16, certifying 1-step
cut ranks 6 < 16 and 10 < 16 alongside the rank-16 rejecting SWAP control from GridAGSP)
and 4-qubit (corner2x2Cut3 on L = 3, generic operator rank ceiling 256, certifying 1-step
cut ranks 6 < 256 and 18 < 256) cuts, plus rejecting IsCutOperatorAGSP controls.
GridAreaLaw.uniform_area_law_unconditional remains open; this module does not bear on it.
-/

/- PLAIN
Picture two districts of a city keeping a joint ledger across their shared border: any adjustment purely inside District A, plus any adjustment purely inside District B, together with a uniform city-wide shift, compresses into at most **two** cross-border ledger lines regardless of district size, while each bridge crossing the border adds at most **q²** lines. Stamping that one-step filter matrix **m** times multiplies the line budget to **(2 + bridges × q²)^m** while shrinking orthogonal excitations by **r^m** — certifying genuinely sub-maximal cross-border rank on multi-qubit cuts (such as **6** or **10** lines out of **16** across a two-qubit cut, and **18** out of **256** across a four-qubit cut), though shrinking global bulk noise on an **L × L** grid still needs **m** proportional to **L²**.
confidence: 78
breaks: Ledger-line counting captures upper bounds on bipartite operator Schmidt rank and why bulk terms merge into two lines, but omits why global spectral bandwidth forces polynomial degree m to grow with lattice volume L^2 and why finite-dimensional eigenvalue perturbation carries a subsystem dimension factor q^|A|.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="7" y="14" width="26" height="52" rx="4" stroke="var(--green)" stroke-width="2"/>
  <rect x="47" y="14" width="26" height="52" rx="4" stroke="var(--text2)" stroke-width="1.8"/>
  <line x1="40" y1="8" x2="40" y2="72" stroke="var(--amber)" stroke-dasharray="3 3"/>
  <circle cx="20" y="28" r="3.2" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="60" y="28" r="3.2" fill="var(--green)" stroke="var(--green)"/>
  <line x1="23.2" y1="28" x2="56.8" y2="28" stroke="var(--red)" stroke-width="2.4"/>
  <circle cx="20" y="52" r="2.8" stroke="var(--green)"/>
  <circle cx="60" y="52" r="2.8" stroke="var(--text2)"/>
  <path d="M 15 44 Q 20 39 25 44" stroke="var(--green)"/>
  <path d="M 55 44 Q 60 39 65 44" stroke="var(--text2)"/>
</svg>
-/

/- REFERENCES
PAPER: Arad, Kitaev, Landau, Vazirani, "An area law and sub-exponential algorithm for 1D systems", arXiv:1301.1162 (2013)
  url: https://arxiv.org/abs/1301.1162
  arxiv: 1301.1162
  "Approximate Ground State Projections (AGSP), polynomial spectral filters, and bipartite cut Schmidt rank bounds"

PAPER: Hastings, "An area law for one-dimensional quantum systems", J. Stat. Mech. (2007) P08024
  url: https://arxiv.org/abs/0705.2024
  arxiv: 0705.2024
  doi: 10.1088/1742-5468/2007/08/P08024
  "Spectral-gap to entanglement-entropy framework for gapped local lattice Hamiltonians"
-/

import PhysProof.Targets.GridAGSP
import PhysProof.Physics.Quantum.GridParentHamiltonian

/-!
# Operator Cut-Rank Upper-Bound Rules and Grid Richardson AGSP Bounds

This module proves pure-kernel upper-bound rules for `HasCutSchmidtRankLe` across a spatial
bipartition `(A, Aᶜ)`, derives degree-`m` boundary-bond Richardson `IsCutOperatorAGSP`
certificates for local grid Hamiltonians (reusing `CrossingEdge` and `card_crossingEdge`
from `PhysProof/Targets/GridCircuitBoundary.lean`), composes the resulting `δ = r ^ m > 0`
AGSP family with the seed-state approximation and Weyl–Hölder von Neumann entropy
perturbation bounds in `PhysProof/Targets/GridAGSP.lean`, and validates sub-maximal
multi-qubit cut controls on `L = 2` (`6 < 16` and `10 < 16`) and `L = 3` (`6 < 256` and
`18 < 256`) alongside rejecting `¬ IsCutOperatorAGSP` controls.

**Scope disclosure**: At fixed contraction `r ^ m`, the bulk bandwidth `E_max = 3 * L ^ 2 * J`
requires polynomial degree `m` growing with volume `L ^ 2`, and the Weyl–Hölder entropy
perturbation tail scales with `q ^ A.card`. `GridAreaLaw.uniform_area_law_unconditional`
remains open; this module does not bear on it.
-/

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

noncomputable section
open scoped BigOperators ComplexOrder Matrix Matrix.Norms.L2Operator
open Kronecker

namespace PhysProof.GridAreaLaw
open GridQuantumState

/-!
## Scope note (integration review, 2026-11-14)

Added when this module was integrated (Gemini's seat was no longer available to revise it).
It says what the declarations below state; no statement was changed.

* The degree-`m` Richardson certificates are real: the cut rank is derived from
  `IsGridHamiltonian`, not assumed, and the 2- and 4-qubit controls certify ranks below the
  generic ceiling of their cut (6 and 10 of 16, 6 and 18 of 256).
* Composed with the positive-`δ` entropy bridge, the bound needs `m` to grow with the
  lattice volume `L ^ 2`, so it is not an area law, as the header says.
* `exists_richardson_degree_entropy_within_eps` follows from the volume bound alone; see its
  docstring.
* Nothing here touches the open `uniform_area_law` sorry in `GridAreaLaw.lean`.
-/

/-! ## 1. Upper-bound rules for operator cut Schmidt rank across `(A, Aᶜ)`

Section 1 establishes upper-bound closure rules (zero, identity, interior/exterior local
support, scalar multiplication, addition, finite sums, products, and powers) for
`HasCutSchmidtRankLe`. For the companion matrix-realignment lower-bound principle, see
`reshuffleCutMatrix_rank_le_of_hasCutSchmidtRankLe` in `PhysProof/Targets/GridAGSP.lean`. -/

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

/-- Scalar multiplication preserves operator cut Schmidt rank upper bounds. -/
theorem hasCutSchmidtRankLe_smul {L q : ℕ} {A : Finset (Vertex L)}
    {K : Operator L q} {D : ℕ} (c : ℂ) (hK : HasCutSchmidtRankLe A K D) :
    HasCutSchmidtRankLe A (c • K) D := by
  obtain ⟨a, b, rfl⟩ := hK
  refine ⟨fun i => c • a i, b, ?_⟩
  rw [Finset.smul_sum]
  exact Finset.sum_congr rfl fun i _ => smul_liftCutProduct A c (a i) (b i)

/-- Negation preserves operator cut Schmidt rank upper bounds. -/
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

/-- Monotonicity of `HasCutSchmidtRankLe` in the rank upper bound `D₁ ≤ D₂`. -/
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
has cut-rank `≤ D₂`, then `K₁ * K₂` (realizing `(asMap K₁).comp (asMap K₂)`) has cut-rank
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

/-- `asMap` homomorphically carries matrix multiplication to CLM composition and matrix
powers `K ^ m` to CLM powers `asMap K ^ m`. -/
theorem asMap_mul_and_pow {L q : ℕ} (K₁ K₂ : Operator L q) (m : ℕ) :
    asMap (K₁ * K₂) = (asMap K₁).comp (asMap K₂) ∧
    asMap (K₁ ^ m) = asMap K₁ ^ m :=
  ⟨map_mul (Matrix.toEuclideanCLM (n := Configuration L q) (𝕜 := ℂ)) K₁ K₂,
    map_pow (Matrix.toEuclideanCLM (n := Configuration L q) (𝕜 := ℂ)) K₁ m⟩

/-! ## 2. Boundary-cut rank bounds and `δ > 0` entropy composition for degree-`m` Richardson filters -/

/-- Matrix realization of the general affine spectral filter step
`(c • 1 - H) / (c - E₀)`. -/
def affineFilterStepMatrix {L q : ℕ} (H : Operator L q) (c E₀ : ℝ) : Operator L q :=
  (((c - E₀)⁻¹ : ℝ) : ℂ) • ((c : ℂ) • (1 : Operator L q) - H)

/-- Matrix realization of the 1-step shifted-center Richardson spectral-gap filter with
center `c = richardsonCenter E₀ Δ E_max = (E_max + E₀ + Δ) / 2`. -/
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
`affineFilterStepMatrix H c E₀` has operator cut-rank `≤ 2 + S.card * d_bond`. -/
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

/-- **1-Step Shifted-Center Richardson Filter Cut-Rank Bound (`≤ 2 + |S| · d_bond`)**. -/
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

/-- **`m`-Step Shifted-Center Richardson Filter Cut-Rank Bound (`≤ (2 + |S| · d_bond) ^ m`)**. -/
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

/-- **Boundary-Bond Richardson `IsCutOperatorAGSP` Certificate**:
for any Hermitian gapped Hamiltonian `H = H_A + H_Ac + ∑ b ∈ S, h_bond b`, the `m`-step
shifted-center Richardson matrix `richardsonStepMatrix H E₀ Δ E_max ^ m` satisfies
`IsCutOperatorAGSP Ω A (K₁ ^ m) ((2 + S.card * d_bond) ^ m) ((richardsonRatio E₀ Δ E_max) ^ m)`. -/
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
    IsCutOperatorAGSP Ω A (richardsonStepMatrix H E₀ Δ E_max ^ m)
      ((2 + S.card * d_bond) ^ m)
      ((richardsonRatio E₀ Δ E_max) ^ m) :=
  isCutOperatorAGSP_of_richardson hH heigen hgap hΔ hmax hceil
    (asMap_richardsonStepMatrix_pow H E₀ Δ E_max m)
    (hasCutSchmidtRankLe_richardsonStepMatrix_pow E₀ Δ E_max m hA hAc hbond hdecomp)

/-- **`δ > 0` Boundary-Bond Richardson Entropy Perturbation Composition**:
composing `richardson_boundary_isCutOperatorAGSP` with `vonNeumannEntropy_le_of_approximate_cutAGSP`
turns a degree-`m` boundary-bond Richardson filter (`δ = r ^ m ≥ 0`) applied to a rank-`1`
seed `φ` (`c = inner ℂ Ω φ ≠ 0`, `r ^ m * ‖φ‖ / ‖c‖ < 1`) into a direct bound on
`vonNeumannEntropy Ω A`. -/
theorem richardson_boundary_entropy_le_of_seed {L q : ℕ} {ι : Type*}
    {A : Finset (Vertex L)} {H H_A H_Ac : Operator L q} {Ω φ : State L q}
    {E₀ Δ E_max : ℝ} {S : Finset ι} {h_bond : ι → Operator L q} {d_bond : ℕ}
    (hΩ : ‖Ω‖ = 1) (hH : H.IsHermitian) (heigen : asMap H Ω = (E₀ : ℂ) • Ω)
    (hgap : FullSystemGap H Ω E₀ Δ) (hΔ : 0 < Δ)
    (hmax : ∀ ψ : State L q, (inner ℂ ψ (asMap H ψ)).re ≤ E_max * ‖ψ‖ ^ 2)
    (hceil : E₀ + Δ ≤ E_max)
    (hA : SupportedOn H_A A) (hAc : SupportedOn H_Ac Aᶜ)
    (hbond : ∀ b ∈ S, HasCutSchmidtRankLe A (h_bond b) d_bond)
    (hdecomp : H = H_A + H_Ac + ∑ b ∈ S, h_bond b)
    (hφ : HasStateSchmidtRankLe A φ 1) (hc : inner ℂ Ω φ ≠ 0)
    (m : ℕ) (hsmall : (richardsonRatio E₀ Δ E_max) ^ m * ‖φ‖ / ‖inner ℂ Ω φ‖ < 1) :
    vonNeumannEntropy Ω A ≤
      (m : ℝ) * Real.log (2 + S.card * d_bond : ℕ) +
        2 * (q ^ A.card : ℝ) *
          Real.sqrt (4 * ((richardsonRatio E₀ Δ E_max) ^ m * ‖φ‖ / ‖inner ℂ Ω φ‖)) := by
  have hagsp := richardson_boundary_isCutOperatorAGSP hH heigen hgap hΔ hmax hceil
    hA hAc hbond hdecomp m
  have hr_nonneg : 0 ≤ (richardsonRatio E₀ Δ E_max) ^ m :=
    pow_nonneg (richardsonRatio_bounds hΔ hceil).1 m
  have hbound := vonNeumannEntropy_le_of_approximate_cutAGSP hΩ hagsp hr_nonneg hφ hc hsmall
  rwa [Nat.cast_pow, Real.log_pow] at hbound

/-! ### Square-grid `CrossingEdge` bond rank, `IsGridHamiltonian` AGSPs, and `δ > 0` entropy bounds

Crossing forward edges are typed via `Crosses` and `CrossingEdge A` from
`PhysProof/Targets/GridCircuitBoundary.lean`, whose cardinality already satisfies
`card_crossingEdge A : (Fintype.card (CrossingEdge A) : ℝ) = boundary A`. -/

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

/-- Every interaction operator supported on an edge `e` with `Crosses e A` has operator cut
Schmidt rank `≤ q ^ 2` across `(A, Aᶜ)`. -/
theorem hasCutSchmidtRankLe_of_crosses {L q : ℕ} {A : Finset (Vertex L)}
    {e : Edge L} {h : Operator L q}
    (hc : Crosses e A) (hh : SupportedOn h (EdgeSites e)) :
    HasCutSchmidtRankLe A h (q ^ 2) := by
  rcases hc with ⟨h1, h2⟩ | ⟨h1, h2⟩
  · exact hasCutSchmidtRankLe_pair_crossing h1 (Finset.mem_compl.mpr h2) hh
  · have hh' : SupportedOn h {e.val.2, e.val.1} := by
      simpa [EdgeSites, Finset.pair_comm] using hh
    exact hasCutSchmidtRankLe_pair_crossing h2 (Finset.mem_compl.mpr h1) hh'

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

/-- Spatial decomposition of any square-grid Hamiltonian across `(A, Aᶜ)` into interior
bulk `SupportedOn ... A`, exterior bulk `SupportedOn ... Aᶜ`, and crossing boundary bonds
`∑ e : CrossingEdge A, he e.val` (using `CrossingEdge A` from `GridCircuitBoundary.lean`). -/
theorem hamiltonian_boundary_decomposition {L q : ℕ} (A : Finset (Vertex L))
    (hv : Vertex L → Operator L q) (he : Edge L → Operator L q)
    (hv_supp : ∀ v, SupportedOn (hv v) {v})
    (he_supp : ∀ e, SupportedOn (he e) (EdgeSites e)) :
    SupportedOn (gridBulkInterior A hv he) A ∧
    SupportedOn (gridBulkExterior A hv he) Aᶜ ∧
    Hamiltonian hv he =
      gridBulkInterior A hv he + gridBulkExterior A hv he +
        ∑ e : CrossingEdge A, he e.val := by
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
  have hcross_sub : (∑ e ∈ Finset.univ.filter (fun e : Edge L => Crosses e A), he e) =
      ∑ e : CrossingEdge A, he e.val := by
    exact Finset.sum_subtype (Finset.univ.filter (fun e : Edge L => Crosses e A))
      (fun _ => Finset.mem_filter.trans (and_iff_right (Finset.mem_univ _))) he
  have he_split : (∑ e : Edge L, he e) =
      (∑ e ∈ Finset.univ.filter (fun e : Edge L => e.val.1 ∈ A ∧ e.val.2 ∈ A), he e) +
      (∑ e ∈ Finset.univ.filter (fun e : Edge L => e.val.1 ∈ Aᶜ ∧ e.val.2 ∈ Aᶜ), he e) +
      ∑ e : CrossingEdge A, he e.val := by
    rw [← hcross_sub]
    ext x y
    simp only [Matrix.add_apply, Matrix.sum_apply, Finset.sum_filter]
    rw [← Finset.sum_add_distrib, ← Finset.sum_add_distrib]
    apply Finset.sum_congr rfl
    intro e _
    dsimp only [Crosses]
    by_cases h1 : e.val.1 ∈ A <;> by_cases h2 : e.val.2 ∈ A <;>
      simp [h1, h2, Finset.mem_compl]
  unfold Hamiltonian gridBulkInterior gridBulkExterior
  rw [hv_split, he_split]
  abel

/-- **Square-Grid Local Hamiltonian Richardson `IsCutOperatorAGSP` Theorem**:
for any `1 ≤ L`, `2 ≤ q`, `IsGridHamiltonian J hv he` with `UniqueGround` and
`FullSystemGap` (`0 < Δ`), the `m`-step shifted-center Richardson filter matrix at
`E_max = 3 * L ^ 2 * J` is a `((2 + Fintype.card (CrossingEdge A) * q ^ 2) ^ m, r ^ m)`
cut-operator AGSP across `A`, where `(Fintype.card (CrossingEdge A) : ℝ) = boundary A`
(`card_crossingEdge A`) and `0 ≤ r < 1`. -/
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
      ((2 + Fintype.card (CrossingEdge A) * q ^ 2) ^ m)
      ((richardsonRatio E₀ Δ E_max) ^ m) ∧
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
  have hdecomp' : Hamiltonian hv he =
      gridBulkInterior A hv he + gridBulkExterior A hv he +
        ∑ e ∈ (Finset.univ : Finset (CrossingEdge A)), he e.val := hdecomp
  have hcert := richardson_boundary_isCutOperatorAGSP hH.2.2 hground.2.1 hgap hΔ hmax hceil
    hint hext
    (fun e _ => hasCutSchmidtRankLe_of_crosses e.property (hH.2.1 e.val).1)
    hdecomp' m
  rw [Finset.card_univ] at hcert
  have hr := richardsonRatio_bounds hΔ hceil
  exact ⟨hcert, hr.1, hr.2⟩

/-- **`δ > 0` Normalized Seed-State Approximation for `IsGridHamiltonian`**:
applying the `m`-step Richardson matrix of a gapped `IsGridHamiltonian` to any rank-`1`
seed `φ` (`c = inner ℂ Ω φ ≠ 0`) in the perturbative regime `r ^ m * ‖φ‖ / ‖c‖ < 1`
produces a normalized state `ψ_hat` of cut Schmidt rank at most
`(2 + Fintype.card (CrossingEdge A) * q ^ 2) ^ m`, entropy at most
`m * log (2 + Fintype.card (CrossingEdge A) * q ^ 2)`, and distance
`‖ψ_hat - Ω‖ ≤ 2 * (r ^ m * ‖φ‖ / ‖c‖)` from the true ground state `Ω`. -/
theorem grid_hamiltonian_richardson_seed_approx {L q : ℕ} {J E₀ Δ : ℝ}
    {hv : Vertex L → Operator L q} {he : Edge L → Operator L q}
    {Ω φ : State L q} (hL : 1 ≤ L) (hq : 2 ≤ q)
    (hH : IsGridHamiltonian J hv he)
    (hground : UniqueGround (Hamiltonian hv he) Ω E₀)
    (hgap : FullSystemGap (Hamiltonian hv he) Ω E₀ Δ) (hΔ : 0 < Δ)
    (A : Finset (Vertex L)) (hφ : HasStateSchmidtRankLe A φ 1)
    (hc : inner ℂ Ω φ ≠ 0) (m : ℕ)
    (hsmall : (richardsonRatio E₀ Δ ((3 * (L : ℝ) ^ 2) * J)) ^ m * ‖φ‖ / ‖inner ℂ Ω φ‖ < 1) :
    let E_max := (3 * (L : ℝ) ^ 2) * J
    let K_m := richardsonStepMatrix (Hamiltonian hv he) E₀ Δ E_max ^ m
    let c := inner ℂ Ω φ
    let ψ := c⁻¹ • asMap K_m φ
    let ψ_hat := (‖ψ‖⁻¹ : ℝ) • ψ
    ‖ψ_hat‖ = 1 ∧
    HasStateSchmidtRankLe A ψ_hat ((2 + Fintype.card (CrossingEdge A) * q ^ 2) ^ m) ∧
    vonNeumannEntropy ψ_hat A ≤
      (m : ℝ) * Real.log (2 + Fintype.card (CrossingEdge A) * q ^ 2 : ℕ) ∧
    ‖ψ_hat - Ω‖ ≤ 2 * ((richardsonRatio E₀ Δ E_max) ^ m * ‖φ‖ / ‖c‖) := by
  dsimp only
  obtain ⟨hagsp, hr0, _⟩ := grid_hamiltonian_richardson_isCutOperatorAGSP
    hL hq hH hground hgap hΔ A m
  obtain ⟨hnorm_hat, hrank_hat, hent_hat, hdist_hat⟩ :=
    agsp_normalized_state_approx hground.1 hagsp (pow_nonneg hr0 m) hφ hc hsmall
  rw [Nat.cast_pow, Real.log_pow] at hent_hat
  exact ⟨hnorm_hat, hrank_hat, hent_hat, hdist_hat⟩

/-- **`δ > 0` Ground-State Entropy Bound for `IsGridHamiltonian` (Explicit Seed)**:
composing `grid_hamiltonian_richardson_isCutOperatorAGSP` with
`vonNeumannEntropy_le_of_approximate_cutAGSP` bounds `vonNeumannEntropy Ω A` directly
from `IsGridHamiltonian`, `UniqueGround`, `FullSystemGap`, and any rank-`1` seed `φ`
satisfying `r ^ m * ‖φ‖ / ‖inner ℂ Ω φ‖ < 1`. -/
theorem grid_hamiltonian_richardson_entropy_le {L q : ℕ} {J E₀ Δ : ℝ}
    {hv : Vertex L → Operator L q} {he : Edge L → Operator L q}
    {Ω φ : State L q} (hL : 1 ≤ L) (hq : 2 ≤ q)
    (hH : IsGridHamiltonian J hv he)
    (hground : UniqueGround (Hamiltonian hv he) Ω E₀)
    (hgap : FullSystemGap (Hamiltonian hv he) Ω E₀ Δ) (hΔ : 0 < Δ)
    (A : Finset (Vertex L)) (hφ : HasStateSchmidtRankLe A φ 1)
    (hc : inner ℂ Ω φ ≠ 0) (m : ℕ)
    (hsmall : (richardsonRatio E₀ Δ ((3 * (L : ℝ) ^ 2) * J)) ^ m * ‖φ‖ / ‖inner ℂ Ω φ‖ < 1) :
    let E_max := (3 * (L : ℝ) ^ 2) * J
    vonNeumannEntropy Ω A ≤
      (m : ℝ) * Real.log (2 + Fintype.card (CrossingEdge A) * q ^ 2 : ℕ) +
        2 * (q ^ A.card : ℝ) *
          Real.sqrt (4 * ((richardsonRatio E₀ Δ E_max) ^ m * ‖φ‖ / ‖inner ℂ Ω φ‖)) := by
  dsimp only
  obtain ⟨hagsp, hr0, _⟩ := grid_hamiltonian_richardson_isCutOperatorAGSP
    hL hq hH hground hgap hΔ A m
  have hbound := vonNeumannEntropy_le_of_approximate_cutAGSP
    hground.1 hagsp (pow_nonneg hr0 m) hφ hc hsmall
  rwa [Nat.cast_pow, Real.log_pow] at hbound

/-- **`δ > 0` Ground-State Entropy Bound for `IsGridHamiltonian` (Seed-Free via Parseval)**:
combining `grid_hamiltonian_richardson_isCutOperatorAGSP` with
`vonNeumannEntropy_le_of_approximate_cutAGSP_autoSeed` removes the seed argument `φ`
whenever `r ^ m * √(q ^ L ^ 2) < 1`. -/
theorem grid_hamiltonian_richardson_entropy_le_autoSeed {L q : ℕ} {J E₀ Δ : ℝ}
    {hv : Vertex L → Operator L q} {he : Edge L → Operator L q}
    {Ω : State L q} (hL : 1 ≤ L) (hq : 2 ≤ q)
    (hH : IsGridHamiltonian J hv he)
    (hground : UniqueGround (Hamiltonian hv he) Ω E₀)
    (hgap : FullSystemGap (Hamiltonian hv he) Ω E₀ Δ) (hΔ : 0 < Δ)
    (A : Finset (Vertex L)) (m : ℕ)
    (hsmall : (richardsonRatio E₀ Δ ((3 * (L : ℝ) ^ 2) * J)) ^ m *
        Real.sqrt ((q : ℝ) ^ (L ^ 2)) < 1) :
    let E_max := (3 * (L : ℝ) ^ 2) * J
    vonNeumannEntropy Ω A ≤
      (m : ℝ) * Real.log (2 + Fintype.card (CrossingEdge A) * q ^ 2 : ℕ) +
        2 * (q ^ A.card : ℝ) *
          Real.sqrt (4 * ((richardsonRatio E₀ Δ E_max) ^ m * Real.sqrt ((q : ℝ) ^ (L ^ 2)))) := by
  dsimp only
  obtain ⟨hagsp, hr0, _⟩ := grid_hamiltonian_richardson_isCutOperatorAGSP
    hL hq hH hground hgap hΔ A m
  have hbound := vonNeumannEntropy_le_of_approximate_cutAGSP_autoSeed
    hground.1 hagsp (pow_nonneg hr0 m) hsmall
  rwa [Nat.cast_pow, Real.log_pow] at hbound

/-- **Asymptotic Finite-Degree Perturbation Tail Decay (`r < 1`)**:
for every gapped `IsGridHamiltonian` (`1 ≤ L`, `2 ≤ q`, `0 < Δ`), every region `A`,
and every error tolerance `0 < ε`, because `0 ≤ r < 1` there exists a finite polynomial
degree `m : ℕ` (depending on `L, q, J, Δ, ε` and growing with lattice volume `L ^ 2`)
such that the Weyl–Hölder perturbation tail falls below `ε`, giving
`vonNeumannEntropy Ω A ≤ m * log (2 + Fintype.card (CrossingEdge A) * q ^ 2) + ε`.

Scope (integration review, 2026-11-14): because `m` is existentially quantified and
unbounded, this conclusion already follows from the volume bound
`vonNeumannEntropy_le_volume` alone, with no Hamiltonian, gap or AGSP (a probe derived it
that way). It carries no entropy information beyond that bound, and the module's only
instantiation holds at `m = 1`. -/
theorem exists_richardson_degree_entropy_within_eps {L q : ℕ} {J E₀ Δ : ℝ}
    {hv : Vertex L → Operator L q} {he : Edge L → Operator L q}
    {Ω : State L q} (hL : 1 ≤ L) (hq : 2 ≤ q)
    (hH : IsGridHamiltonian J hv he)
    (hground : UniqueGround (Hamiltonian hv he) Ω E₀)
    (hgap : FullSystemGap (Hamiltonian hv he) Ω E₀ Δ) (hΔ : 0 < Δ)
    (A : Finset (Vertex L)) {ε : ℝ} (hε : 0 < ε) :
    ∃ m : ℕ,
      (richardsonRatio E₀ Δ ((3 * (L : ℝ) ^ 2) * J)) ^ m *
          Real.sqrt ((q : ℝ) ^ (L ^ 2)) < 1 ∧
      vonNeumannEntropy Ω A ≤
        (m : ℝ) * Real.log (2 + Fintype.card (CrossingEdge A) * q ^ 2 : ℕ) + ε := by
  let E_max := (3 * (L : ℝ) ^ 2) * J
  let r := richardsonRatio E₀ Δ E_max
  let M := Real.sqrt ((q : ℝ) ^ (L ^ 2))
  let K := 2 * (q ^ A.card : ℝ)
  obtain ⟨_, hr0, hr1⟩ := grid_hamiltonian_richardson_isCutOperatorAGSP
    hL hq hH hground hgap hΔ A 1
  have hq_pos : (0 : ℝ) < (q : ℝ) := by exact_mod_cast (by omega : 0 < q)
  have hM_pos : 0 < M := Real.sqrt_pos.mpr (pow_pos hq_pos (L ^ 2))
  have hK_pos : 0 < K := mul_pos two_pos (by exact_mod_cast pow_pos (by omega : 0 < q) A.card)
  have hεK_pos : 0 < ε / K := div_pos hε hK_pos
  let δ_target : ℝ := min (1 / (2 * M)) ((ε / K) ^ 2 / (4 * M))
  have hδ_pos : 0 < δ_target := by
    apply lt_min
    · positivity
    · exact div_pos (sq_pos_of_pos hεK_pos) (by positivity)
  obtain ⟨m, hm⟩ := exists_pow_lt_of_lt_one hδ_pos hr1
  have hm1 : r ^ m < 1 / (2 * M) := lt_of_lt_of_le hm (min_le_left _ _)
  have hm2 : r ^ m ≤ (ε / K) ^ 2 / (4 * M) := le_of_lt (lt_of_lt_of_le hm (min_le_right _ _))
  have hsmall : r ^ m * M < 1 := by
    have hlt : r ^ m * M < (1 / (2 * M)) * M := mul_lt_mul_of_pos_right hm1 hM_pos
    have hhalf : (1 / (2 * M)) * M = (1 / 2 : ℝ) := by field_simp [ne_of_gt hM_pos]
    linarith
  have h4_le : 4 * (r ^ m * M) ≤ (ε / K) ^ 2 := by
    have hmul := mul_le_mul_of_nonneg_right hm2 (by positivity : 0 ≤ 4 * M)
    have hsimp : ((ε / K) ^ 2 / (4 * M)) * (4 * M) = (ε / K) ^ 2 := by
      field_simp [ne_of_gt hM_pos]
    nlinarith [hmul, hsimp]
  have hsqrt_le : Real.sqrt (4 * (r ^ m * M)) ≤ ε / K := by
    rw [← Real.sqrt_sq (by positivity : 0 ≤ ε / K)]
    exact Real.sqrt_le_sqrt h4_le
  have htail_le : K * Real.sqrt (4 * (r ^ m * M)) ≤ ε := by
    calc
      K * Real.sqrt (4 * (r ^ m * M)) ≤ K * (ε / K) :=
        mul_le_mul_of_nonneg_left hsqrt_le (le_of_lt hK_pos)
      _ = ε := by field_simp [ne_of_gt hK_pos]
  refine ⟨m, hsmall, ?_⟩
  have hmain := grid_hamiltonian_richardson_entropy_le_autoSeed
    hL hq hH hground hgap hΔ A m hsmall
  exact hmain.trans (add_le_add_right htail_le _)

/-! ## 3. Multi-qubit cut Bell-dimer positive controls and rejecting `IsCutOperatorAGSP` controls -/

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

/-- Local onsite terms for the nearest-neighbor `IsGridHamiltonian 2` Bell dimer on any
lattice edge `e : Edge L` (`q = 2`). -/
def edgeBellOnsite {L : ℕ} (e : Edge L) : Vertex L → Operator L 2 :=
  edgeDressedOnsite (fun _ => 0) e

/-- Local nearest-neighbor interaction terms for the `IsGridHamiltonian 2` Bell dimer on
`e : Edge L`, supported solely on `EdgeSites e`. -/
def edgeBellInteraction {L : ℕ} (e : Edge L) : Edge L → Operator L 2 :=
  edgeDressedInteraction (fun _ => 0) e
    (liftLocalUnitary (EdgeSites e) (edgeBellGate e))

/-- Nearest-neighbor local Hamiltonian on `L × L` qubits whose unique ground state is
`edgeBellState e` at `E₀ = 0` with spectral gap `Δ = 1`. -/
def edgeBellHamiltonian {L : ℕ} (e : Edge L) : Operator L 2 :=
  Hamiltonian (edgeBellOnsite e) (edgeBellInteraction e)

/-- Across **every** region `A : Finset (Vertex L)` crossed by `e : Edge L` (`Crosses e A`),
the Bell-dimer state `edgeBellState e` has exact entanglement entropy `Real.log 2`. -/
theorem edgeBellState_entropy_of_crosses {L : ℕ} (e : Edge L) (A : Finset (Vertex L))
    (hc : Crosses e A) :
    vonNeumannEntropy (edgeBellState e) A = Real.log 2 := by
  have hn : ‖edgeBellState e‖ = 1 := edgeBellState_norm e
  have hadd := vonNeumannEntropy_eq_add_of_pure_region
    (edgeBellState e) hn A (EdgeSites e) (edgeBellKet e) (edgeBellState_reduction e)
  have hsub : A \ EdgeSites e ⊆ (EdgeSites e)ᶜ := by
    intro v hv
    exact Finset.mem_compl.mpr (Finset.mem_sdiff.mp hv).2
  have hp : reducedMState (edgeBellState e) hn (EdgeSites e)ᶜ =
      MState.pure (Ket.basis (fun _ => (0 : Fin 2))) := by
    rw [reducedMState_compl_eq_traceLeft]
    change (MState.pure (splitKet (regionProductState _ _ _) _ _)).traceLeft = _
    rw [splitKet_regionProductState, MState.pure_prod_pure, MState.traceLeft_prod_eq]
  let c₀ : Configuration L 2 := fun _ => 0
  have hp' : reducedMState (edgeBellState e) hn (EdgeSites e)ᶜ =
      reducedMState (productGround c₀) (productGround_norm c₀) (EdgeSites e)ᶜ := by
    rw [hp, reducedMState_productGround]
  have heq : reducedMState (edgeBellState e) hn (A \ EdgeSites e) =
      reducedMState (productGround c₀) (productGround_norm c₀) (A \ EdgeSites e) := by
    rw [← reducedMState_partition_traceRight (edgeBellState e) hn
      (A \ EdgeSites e) ((EdgeSites e)ᶜ \ (A \ EdgeSites e)) (EdgeSites e)ᶜ
      Finset.disjoint_sdiff (Finset.union_sdiff_of_subset hsub),
      hp', reducedMState_partition_traceRight]
  have hzero : vonNeumannEntropy (edgeBellState e) (A \ EdgeSites e) = 0 := by
    rw [vonNeumannEntropy_eq_library _ hn, heq,
      reducedMState_productGround, Sᵥₙ_of_pure_zero]
  rcases hc with ⟨h1, h2⟩ | ⟨h1, h2⟩
  · have hint : A ∩ EdgeSites e = {e.val.1} := by
      ext v
      simp only [EdgeSites, Finset.mem_inter, Finset.mem_insert, Finset.mem_singleton]
      constructor
      · rintro ⟨hvA, rfl | rfl⟩
        · rfl
        · exact (h2 hvA).elim
      · rintro rfl
        exact ⟨h1, Or.inl rfl⟩
    rw [hadd, hint, hzero, add_zero, edgeBellState_entropy_left]
  · have hint : A ∩ EdgeSites e = {e.val.2} := by
      ext v
      simp only [EdgeSites, Finset.mem_inter, Finset.mem_insert, Finset.mem_singleton]
      constructor
      · rintro ⟨hvA, rfl | rfl⟩
        · exact (h1 hvA).elim
        · rfl
      · rintro rfl
        exact ⟨h2, Or.inr rfl⟩
    rw [hadd, hint, hzero, add_zero, edgeBellState_entropy_right]

/-- General single-active-bond Richardson AGSP theorem for `edgeBellHamiltonian e` across
any region `A` crossed by `e` on an `L × L` qubit grid (`1 ≤ L`): at spectral ceiling
`E_max = L ^ 2`, the `m`-step Richardson matrix has cut Schmidt rank `≤ 6 ^ m` and
contraction factor `((L ^ 2 - 1) / (L ^ 2 + 1)) ^ m`. -/
theorem edgeBellHamiltonian_active_bond_agsp {L : ℕ} (hL : 1 ≤ L)
    (e : Edge L) (A : Finset (Vertex L)) (hc : Crosses e A) (m : ℕ) :
    IsGridHamiltonian 2 (edgeBellOnsite e) (edgeBellInteraction e) ∧
    UniqueGround (edgeBellHamiltonian e) (edgeBellState e) 0 ∧
    FullSystemGap (edgeBellHamiltonian e) (edgeBellState e) 0 1 ∧
    IsCutOperatorAGSP (edgeBellState e) A
      (richardsonStepMatrix (edgeBellHamiltonian e) 0 1 ((L : ℝ) ^ 2) ^ m)
      (6 ^ m) ((((L : ℝ) ^ 2 - 1) / ((L : ℝ) ^ 2 + 1)) ^ m) := by
  classical
  let c₀ : Configuration L 2 := fun _ => 0
  let U := liftLocalUnitary (EdgeSites e) (edgeBellGate e)
  have hsU : SupportedOn U.val (EdgeSites e) := ⟨(edgeBellGate e).val, rfl⟩
  have hgrid : IsGridHamiltonian 2 (edgeBellOnsite e) (edgeBellInteraction e) :=
    edgeDressed_isGrid c₀ e U hsU
  have hprep : unitaryStateEquiv U (productGround c₀) = edgeBellState e :=
    edgeBellGate_prepares e
  obtain ⟨hug, hgap⟩ := edgeDressed_ground_gap c₀ e U hsU
  rw [hprep] at hug hgap
  have hmax (ψ : State L 2) :
      (inner ℂ ψ (asMap (edgeBellHamiltonian e) ψ)).re ≤ ((L : ℝ) ^ 2) * ‖ψ‖ ^ 2 := by
    let φ := (unitaryStateEquiv U).symm ψ
    have hnorm_φ : ‖φ‖ = ‖ψ‖ := (unitaryStateEquiv U).symm.norm_map ψ
    have hexp : (inner ℂ ψ (asMap (edgeBellHamiltonian e) ψ)).re =
        ∑ x : Configuration L 2, mismatchEnergy c₀ x * ‖φ x‖ ^ 2 := by
      change (inner ℂ ψ (asMap (Hamiltonian (edgeBellOnsite e) (edgeBellInteraction e)) ψ)).re = _
      rw [edgeBellOnsite, edgeBellInteraction, edgeDressed_total c₀ e U hsU,
        conjugateHamiltonian_expectation, productHamiltonian_expectation]
    rw [hexp, ← hnorm_φ, EuclideanSpace.norm_sq_eq, Finset.mul_sum]
    apply Finset.sum_le_sum
    intro x _
    have hm_le : mismatchEnergy c₀ x ≤ (L : ℝ) ^ 2 := by
      have hcard : (Finset.univ : Finset (Vertex L)).card = L ^ 2 := by
        simp [Vertex, sq]
      calc
        mismatchEnergy c₀ x ≤ ∑ _v : Vertex L, (1 : ℝ) :=
          Finset.sum_le_sum fun v _ => by split_ifs <;> norm_num
        _ = (L : ℝ) ^ 2 := by simp [hcard]
    exact mul_le_mul_of_nonneg_right hm_le (sq_nonneg _)
  have hceil : (0 : ℝ) + 1 ≤ (L : ℝ) ^ 2 := by
    have h1 : (1 : ℝ) ≤ (L : ℝ) ^ 2 := by exact_mod_cast Nat.one_le_pow 2 L hL
    linarith
  let H_A : Operator L 2 := ∑ v ∈ A, edgeBellOnsite e v
  let H_Ac : Operator L 2 := ∑ v ∈ Aᶜ, edgeBellOnsite e v
  have hA_supp : SupportedOn H_A A :=
    SupportedOn.sum _ _ _ fun v hv => (hgrid.1 v).1.mono (Finset.singleton_subset_iff.mpr hv)
  have hAc_supp : SupportedOn H_Ac Aᶜ :=
    SupportedOn.sum _ _ _ fun v hv => (hgrid.1 v).1.mono (Finset.singleton_subset_iff.mpr hv)
  have hdecomp : edgeBellHamiltonian e =
      H_A + H_Ac + ∑ b ∈ ({e} : Finset (Edge L)), edgeBellInteraction e b := by
    have hv_split : (∑ v : Vertex L, edgeBellOnsite e v) = H_A + H_Ac := by
      have hp := Finset.sum_filter_add_sum_filter_not (Finset.univ : Finset (Vertex L))
        (fun v => v ∈ A) (edgeBellOnsite e)
      have h1 : (Finset.univ : Finset (Vertex L)).filter (fun v => v ∈ A) = A := by ext v; simp
      have h2 : (Finset.univ : Finset (Vertex L)).filter (fun v => v ∉ A) = Aᶜ := by ext v; simp
      rw [h1, h2] at hp
      exact hp.symm
    have he_single : (∑ b : Edge L, edgeBellInteraction e b) =
        ∑ b ∈ ({e} : Finset (Edge L)), edgeBellInteraction e b := by
      rw [Finset.sum_singleton, Finset.sum_eq_single e]
      · intro b _ hne
        simp [edgeBellInteraction, edgeDressedInteraction, hne]
      · intro habs
        exact (habs (Finset.mem_univ _)).elim
    unfold edgeBellHamiltonian Hamiltonian
    rw [hv_split, he_single]
  have hbond_rank : ∀ b ∈ ({e} : Finset (Edge L)),
      HasCutSchmidtRankLe A (edgeBellInteraction e b) 4 := by
    intro b hb_mem
    have hb_eq : b = e := Finset.mem_singleton.mp hb_mem
    rw [hb_eq]
    simpa using hasCutSchmidtRankLe_of_crosses hc (hgrid.2.1 e).1
  have hcert := richardson_boundary_isCutOperatorAGSP
    hgrid.2.2 hug.2.1 hgap zero_lt_one hmax hceil
    hA_supp hAc_supp hbond_rank hdecomp m
  have hrat : richardsonRatio 0 1 ((L : ℝ) ^ 2) = ((L : ℝ) ^ 2 - 1) / ((L : ℝ) ^ 2 + 1) := by
    unfold richardsonRatio
    ring
  have h6 : (2 + ({e} : Finset (Edge L)).card * 4) ^ m = 6 ^ m := by
    rw [Finset.card_singleton]
  rw [h6, hrat] at hcert
  exact ⟨hgrid, hug, hgap, hcert⟩

/-- Exact graph-cut perimeter `boundary rowZeroCut = 2` on `L = 2`. -/
theorem rowZeroCut_boundary : boundary rowZeroCut = 2 := by
  norm_num [rowZeroCut, boundary, Targets.HolographicEntropyCone.cut, grid, ForwardAdjacent,
    Fintype.sum_prod_type, Fin.sum_univ_two]
  norm_cast

/-- Corner 1-qubit region `A = {(0, 0)}` on the `2 × 2` qubit grid. -/
def originCornerCut : Finset (Vertex 2) := {(0, 0)}

/-- Global projector parent Hamiltonian `H_Bell = 1 - |Φ⁺⟩⟨Φ⁺|` on `L = 2, q = 2`,
where `|Φ⁺⟩ = originBellDimer` is entangled across `originCornerCut = {(0, 0)}`. -/
def bellDimerParentHamiltonian : Operator 2 2 :=
  parentHamiltonian originBellDimer

/-- Flat-band identity (`E_max = E₀ + Δ`): at `E₀ = 0, Δ = 1, E_max = 1`,
`richardsonRatio 0 1 1 = 0` and `richardsonStepMatrix` equals `stateProjector originBellDimer`. -/
theorem bellDimer_richardsonStep_eq_projector :
    richardsonRatio 0 1 1 = 0 ∧
    richardsonStepMatrix bellDimerParentHamiltonian 0 1 1 =
      stateProjector originBellDimer := by
  refine ⟨by unfold richardsonRatio; norm_num, ?_⟩
  ext x y
  simp [richardsonStepMatrix, affineFilterStepMatrix, richardsonCenter,
    bellDimerParentHamiltonian, parentHamiltonian, stateProjector]

/-- **Control A (Flat-Band `δ = 0` Parent Projector Check on `originCornerCut`)**:
`bellDimerParentHamiltonian = 1 - |Φ⁺⟩⟨Φ⁺|` is a global 4-site projector Hamiltonian with
unique ground state `originBellDimer` (`E₀ = 0, Δ = 1, E_max = 1`) whose 1-step Richardson
matrix `K₁` equals `|Φ⁺⟩⟨Φ⁺|`, satisfies `IsCutOperatorAGSP originBellDimer originCornerCut K₁ 4 0`,
and fails `HasCutSchmidtRankLe originCornerCut K₁ 1` because `S(ρ_A) = log 2 > 0`.
(Across a 1-qubit cut, every operator already has cut rank `≤ 4`; sub-maximal cut-rank
controls live on multi-qubit cuts in `rowZeroCut_local_bellDimer_agsp_control` and
`corner2x2Cut3_local_bellDimer_agsp_control` below.) -/
theorem bellDimer_parent_hamiltonian_agsp_control :
    let K₁ := richardsonStepMatrix bellDimerParentHamiltonian 0 1 1
    UniqueGround bellDimerParentHamiltonian originBellDimer 0 ∧
    FullSystemGap bellDimerParentHamiltonian originBellDimer 0 1 ∧
    (∀ ψ : State 2 2, (inner ℂ ψ (asMap bellDimerParentHamiltonian ψ)).re ≤ 1 * ‖ψ‖ ^ 2) ∧
    IsCutOperatorAGSP originBellDimer originCornerCut K₁ 4 0 ∧
    ¬ HasCutSchmidtRankLe originCornerCut K₁ 1 ∧
    vonNeumannEntropy originBellDimer originCornerCut = Real.log 2 := by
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
  have hnot_rank1 : ¬ HasCutSchmidtRankLe originCornerCut K₁ 1 := by
    intro hr1
    have hagsp1 : IsCutOperatorAGSP originBellDimer originCornerCut K₁ 1 0 :=
      ⟨hr1, hagsp4.2.1, hagsp4.2.2⟩
    have hzero_ent := vonNeumannEntropy_le_boundary_of_zero_error_cutAGSP
      (d_cut := 1) (k := 0) hnorm hagsp1 (by norm_num)
      (by rw [originCornerCut, corner_boundary]; norm_num)
    simp only [Nat.cast_one, Real.log_one, zero_mul, hent] at hzero_ent
    linarith [Real.log_pos (by norm_num : (1 : ℝ) < 2)]
  exact ⟨hug, hgap, hmax, hagsp4, hnot_rank1, hent⟩

/-- Specialization of `edgeBellHamiltonian_active_bond_agsp` to `originHorizEdge` and
`originCornerCut` on `L = 2, q = 2` (note that across the 1-qubit cut `originCornerCut`,
the generic operator Schmidt rank ceiling is `4`). -/
theorem local_bellDimer_grid_agsp_control (m : ℕ) :
    IsGridHamiltonian 2 (edgeBellOnsite originHorizEdge) (edgeBellInteraction originHorizEdge) ∧
    UniqueGround (edgeBellHamiltonian originHorizEdge) originBellDimer 0 ∧
    FullSystemGap (edgeBellHamiltonian originHorizEdge) originBellDimer 0 1 ∧
    IsCutOperatorAGSP originBellDimer originCornerCut
      (richardsonStepMatrix (edgeBellHamiltonian originHorizEdge) 0 1 4 ^ m)
      (6 ^ m) ((3 / 5 : ℝ) ^ m) := by
  have hc : Crosses originHorizEdge originCornerCut :=
    Or.inl ⟨by simp [originHorizEdge, originCornerCut], by simp [originHorizEdge, originCornerCut]⟩
  have h := edgeBellHamiltonian_active_bond_agsp (by norm_num : 1 ≤ 2)
    originHorizEdge originCornerCut hc m
  norm_num at h
  exact h

/-- Vertical nearest-neighbor edge `((0, 0), (1, 0))` crossing the 2-qubit half-cut
`rowZeroCut = {(0, 0), (0, 1)}` on `L = 2, q = 2`. -/
def originVertEdge : Edge 2 :=
  ⟨((0, 0), (1, 0)), Or.inl ⟨rfl, rfl⟩⟩

/-- Entangled Bell-dimer state on `originVertEdge` (`L = 2, q = 2`), sharing 1 ebit across
the 2-qubit half-cut `rowZeroCut = {(0, 0), (0, 1)}`. -/
def vertBellDimer : State 2 2 :=
  edgeBellState originVertEdge

/-- **Control B (Sub-Maximal 2-Qubit Cut `rowZeroCut` on `L = 2, q = 2`, Ceiling `16`)**:
across the 2-qubit half-cut `rowZeroCut = {(0, 0), (0, 1)}` (where generic bipartite
operators have Schmidt rank up to `4 ^ 2 = 16`, attained by `rowSwapOperator`):
1. `edgeBellHamiltonian originVertEdge` satisfies `IsGridHamiltonian 2`, `UniqueGround` at
   `vertBellDimer` (`E₀ = 0`), and `FullSystemGap` (`Δ = 1`), with genuinely entangled
   ground-state entropy `vonNeumannEntropy vertBellDimer rowZeroCut = Real.log 2 > 0`;
2. `Fintype.card (CrossingEdge rowZeroCut) = 2` (`boundary rowZeroCut = 2`);
3. Single-active-bond 1-step Richardson filtering certifies cut Schmidt rank **`6 < 16`**
   (`(6 ^ m, (3 / 5) ^ m)` family for all `m : ℕ`);
4. Full-boundary `grid_hamiltonian_richardson_isCutOperatorAGSP` certifies 1-step cut
   Schmidt rank **`10 < 16`** (`(10 ^ m, (23 / 25) ^ m)` family for all `m : ℕ`);
5. Rejecting controls on the exact same `(vertBellDimer, rowZeroCut)` pair: `rowSwapOperator`
   fails `IsCutOperatorAGSP vertBellDimer rowZeroCut rowSwapOperator D δ` for all `D < 16`
   and all `δ : ℝ`, and the identity fails `IsCutOperatorAGSP vertBellDimer rowZeroCut 1 D δ`
   for all `D : ℕ` and all `δ < 1`. -/
theorem rowZeroCut_local_bellDimer_agsp_control (m : ℕ) :
    IsGridHamiltonian 2 (edgeBellOnsite originVertEdge) (edgeBellInteraction originVertEdge) ∧
    UniqueGround (edgeBellHamiltonian originVertEdge) vertBellDimer 0 ∧
    FullSystemGap (edgeBellHamiltonian originVertEdge) vertBellDimer 0 1 ∧
    vonNeumannEntropy vertBellDimer rowZeroCut = Real.log 2 ∧
    Fintype.card (CrossingEdge rowZeroCut) = 2 ∧
    IsCutOperatorAGSP vertBellDimer rowZeroCut
      (richardsonStepMatrix (edgeBellHamiltonian originVertEdge) 0 1 4 ^ m)
      (6 ^ m) ((3 / 5 : ℝ) ^ m) ∧
    IsCutOperatorAGSP vertBellDimer rowZeroCut
      (richardsonStepMatrix (edgeBellHamiltonian originVertEdge) 0 1 24 ^ m)
      (10 ^ m) ((23 / 25 : ℝ) ^ m) ∧
    (∀ D : ℕ, D < 16 → ∀ δ : ℝ,
      ¬ IsCutOperatorAGSP vertBellDimer rowZeroCut rowSwapOperator D δ) ∧
    (∀ D : ℕ, ∀ δ : ℝ, δ < 1 →
      ¬ IsCutOperatorAGSP vertBellDimer rowZeroCut (1 : Operator 2 2) D δ) := by
  have hc : Crosses originVertEdge rowZeroCut :=
    Or.inl ⟨by simp [originVertEdge, rowZeroCut], by simp [originVertEdge, rowZeroCut]⟩
  have hact := edgeBellHamiltonian_active_bond_agsp (by norm_num : 1 ≤ 2)
    originVertEdge rowZeroCut hc m
  norm_num at hact
  obtain ⟨hgrid, hug, hgap, hagsp6⟩ := hact
  have hent : vonNeumannEntropy vertBellDimer rowZeroCut = Real.log 2 :=
    edgeBellState_entropy_of_crosses originVertEdge rowZeroCut hc
  have hcard : Fintype.card (CrossingEdge rowZeroCut) = 2 := by
    have hb := card_crossingEdge rowZeroCut
    rw [rowZeroCut_boundary] at hb
    exact_mod_cast hb
  have hfull := (grid_hamiltonian_richardson_isCutOperatorAGSP
    (by norm_num : 1 ≤ 2) (by norm_num : 2 ≤ 2)
    hgrid hug hgap zero_lt_one rowZeroCut m).1
  rw [hcard] at hfull
  have hfull' : IsCutOperatorAGSP vertBellDimer rowZeroCut
      (richardsonStepMatrix (edgeBellHamiltonian originVertEdge) 0 1 24 ^ m)
      (10 ^ m) ((23 / 25 : ℝ) ^ m) := by
    unfold richardsonRatio at hfull
    norm_num at hfull
    exact hfull
  refine ⟨hgrid, hug, hgap, hent, hcard, hagsp6, hfull', ?_, ?_⟩
  · intro D hD δ
    exact not_isCutOperatorAGSP_rowSwapOperator vertBellDimer hD δ
  · intro D δ hδ
    exact not_isCutOperatorAGSP_identity_of_delta_lt_one
      (by norm_num) (by norm_num) vertBellDimer rowZeroCut D hδ

/-- Four-qubit `2 × 2` corner block `{(0, 0), (0, 1), (1, 0), (1, 1)}` inside the `3 × 3`
qubit grid (`L = 3, q = 2`; `|A| = 4`, `|Aᶜ| = 5`, so generic bipartite operators across
`corner2x2Cut3` have Schmidt rank ceiling `4 ^ 4 = 256`). -/
def corner2x2Cut3 : Finset (Vertex 3) :=
  {(0, 0), (0, 1), (1, 0), (1, 1)}

/-- Exact graph-cut perimeter `boundary corner2x2Cut3 = 4` on `L = 3`. -/
theorem corner2x2Cut3_boundary : boundary corner2x2Cut3 = 4 := by
  norm_num [corner2x2Cut3, boundary, Targets.HolographicEntropyCone.cut, grid, ForwardAdjacent,
    Fintype.sum_prod_type, Fin.sum_univ_three]
  norm_cast

/-- Horizontal crossing edge `((0, 1), (0, 2))` across `corner2x2Cut3` on `L = 3`. -/
def horizBridgeEdge3 : Edge 3 :=
  ⟨((0, 1), (0, 2)), Or.inr ⟨rfl, rfl⟩⟩

/-- **Control C (Sub-Maximal 4-Qubit Cut `corner2x2Cut3` on `L = 3, q = 2`, Ceiling `256`)**:
across the 4-qubit `2 × 2` corner region `corner2x2Cut3` on `L = 3, q = 2` (generic
bipartite operator Schmidt rank ceiling `4 ^ 4 = 256`):
1. `edgeBellHamiltonian horizBridgeEdge3` satisfies `IsGridHamiltonian 2`, `UniqueGround`,
   and `FullSystemGap` (`Δ = 1`) with entangled ground-state entropy `Real.log 2 > 0`;
2. `Fintype.card (CrossingEdge corner2x2Cut3) = 4` (`boundary corner2x2Cut3 = 4`);
3. Active-bond Richardson filtering certifies 1-step cut Schmidt rank **`6 < 256`**
   (`(6 ^ m, (4 / 5) ^ m)` family, and `6 ^ 2 = 36 < 256` at `m = 2`);
4. Full-boundary `grid_hamiltonian_richardson_isCutOperatorAGSP` (`4` crossing edges,
   `E_max = 54`) certifies 1-step cut Schmidt rank **`2 + 4 * 4 = 18 < 256`**
   (`(18 ^ m, (53 / 55) ^ m)` family). -/
theorem corner2x2Cut3_local_bellDimer_agsp_control (m : ℕ) :
    IsGridHamiltonian 2 (edgeBellOnsite horizBridgeEdge3) (edgeBellInteraction horizBridgeEdge3) ∧
    UniqueGround (edgeBellHamiltonian horizBridgeEdge3) (edgeBellState horizBridgeEdge3) 0 ∧
    FullSystemGap (edgeBellHamiltonian horizBridgeEdge3) (edgeBellState horizBridgeEdge3) 0 1 ∧
    vonNeumannEntropy (edgeBellState horizBridgeEdge3) corner2x2Cut3 = Real.log 2 ∧
    Fintype.card (CrossingEdge corner2x2Cut3) = 4 ∧
    IsCutOperatorAGSP (edgeBellState horizBridgeEdge3) corner2x2Cut3
      (richardsonStepMatrix (edgeBellHamiltonian horizBridgeEdge3) 0 1 9 ^ m)
      (6 ^ m) ((4 / 5 : ℝ) ^ m) ∧
    IsCutOperatorAGSP (edgeBellState horizBridgeEdge3) corner2x2Cut3
      (richardsonStepMatrix (edgeBellHamiltonian horizBridgeEdge3) 0 1 54 ^ m)
      (18 ^ m) ((53 / 55 : ℝ) ^ m) := by
  have hc : Crosses horizBridgeEdge3 corner2x2Cut3 :=
    Or.inl ⟨by simp [horizBridgeEdge3, corner2x2Cut3], by simp [horizBridgeEdge3, corner2x2Cut3]⟩
  have hact := edgeBellHamiltonian_active_bond_agsp (by norm_num : 1 ≤ 3)
    horizBridgeEdge3 corner2x2Cut3 hc m
  norm_num at hact
  obtain ⟨hgrid, hug, hgap, hagsp6⟩ := hact
  have hent : vonNeumannEntropy (edgeBellState horizBridgeEdge3) corner2x2Cut3 = Real.log 2 :=
    edgeBellState_entropy_of_crosses horizBridgeEdge3 corner2x2Cut3 hc
  have hcard : Fintype.card (CrossingEdge corner2x2Cut3) = 4 := by
    have hb := card_crossingEdge corner2x2Cut3
    rw [corner2x2Cut3_boundary] at hb
    exact_mod_cast hb
  have hfull := (grid_hamiltonian_richardson_isCutOperatorAGSP
    (by norm_num : 1 ≤ 3) (by norm_num : 2 ≤ 2)
    hgrid hug hgap zero_lt_one corner2x2Cut3 m).1
  rw [hcard] at hfull
  have hfull' : IsCutOperatorAGSP (edgeBellState horizBridgeEdge3) corner2x2Cut3
      (richardsonStepMatrix (edgeBellHamiltonian horizBridgeEdge3) 0 1 54 ^ m)
      (18 ^ m) ((53 / 55 : ℝ) ^ m) := by
    unfold richardsonRatio at hfull
    norm_num at hfull
    exact hfull
  exact ⟨hgrid, hug, hgap, hent, hcard, hagsp6, hfull'⟩

/-! ## Inline concrete instantiations and `#check` probes -/

example : boundary rowZeroCut = 2 := by
  rw [← card_crossingEdge rowZeroCut, (rowZeroCut_local_bellDimer_agsp_control 1).2.2.2.2.1]
  norm_num

example : boundary corner2x2Cut3 = 4 := by
  rw [← card_crossingEdge corner2x2Cut3, (corner2x2Cut3_local_bellDimer_agsp_control 1).2.2.2.2.1]
  norm_num

example : IsCutOperatorAGSP vertBellDimer rowZeroCut
    (richardsonStepMatrix (edgeBellHamiltonian originVertEdge) 0 1 24) 10 (23 / 25 : ℝ) := by
  simpa using (rowZeroCut_local_bellDimer_agsp_control 1).2.2.2.2.2.2.1

example : ¬ IsCutOperatorAGSP vertBellDimer rowZeroCut rowSwapOperator 10 (23 / 25 : ℝ) :=
  (rowZeroCut_local_bellDimer_agsp_control 1).2.2.2.2.2.2.2.1 10 (by norm_num) (23 / 25 : ℝ)

example : IsCutOperatorAGSP (edgeBellState horizBridgeEdge3) corner2x2Cut3
    (richardsonStepMatrix (edgeBellHamiltonian horizBridgeEdge3) 0 1 54) 18 (53 / 55 : ℝ) := by
  simpa using (corner2x2Cut3_local_bellDimer_agsp_control 1).2.2.2.2.2.2

example : ∃ m : ℕ,
    vonNeumannEntropy vertBellDimer rowZeroCut ≤
      (m : ℝ) * Real.log (10 : ℕ) + (1 / 10 : ℝ) := by
  obtain ⟨hgrid, hug, hgap, _, hcard, _, _, _, _⟩ := rowZeroCut_local_bellDimer_agsp_control 1
  obtain ⟨m, _, hbound⟩ := exists_richardson_degree_entropy_within_eps
    (by norm_num : 1 ≤ 2) (by norm_num : 2 ≤ 2)
    hgrid hug hgap zero_lt_one rowZeroCut (by norm_num : (0 : ℝ) < 1 / 10)
  rw [hcard] at hbound
  exact ⟨m, by simpa using hbound⟩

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
#check richardson_boundary_entropy_le_of_seed
#check hasCutSchmidtRankLe_of_crosses
#check hamiltonian_boundary_decomposition
#check grid_hamiltonian_richardson_isCutOperatorAGSP
#check grid_hamiltonian_richardson_seed_approx
#check grid_hamiltonian_richardson_entropy_le
#check grid_hamiltonian_richardson_entropy_le_autoSeed
#check exists_richardson_degree_entropy_within_eps
#check hasCutSchmidtRankLe_stateProjector
#check edgeBellState_entropy_of_crosses
#check edgeBellHamiltonian_active_bond_agsp
#check bellDimer_parent_hamiltonian_agsp_control
#check local_bellDimer_grid_agsp_control
#check rowZeroCut_local_bellDimer_agsp_control
#check corner2x2Cut3_local_bellDimer_agsp_control

-- Every theorem guarded by `assert_no_sorry` and every declaration by `assert_pure_kernel`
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
assert_no_sorry richardson_boundary_entropy_le_of_seed
assert_pure_kernel richardson_boundary_entropy_le_of_seed
assert_no_sorry hasCutSchmidtRankLe_pair_crossing
assert_pure_kernel hasCutSchmidtRankLe_pair_crossing
assert_no_sorry hasCutSchmidtRankLe_of_crosses
assert_pure_kernel hasCutSchmidtRankLe_of_crosses
assert_pure_kernel gridBulkInterior
assert_pure_kernel gridBulkExterior
assert_no_sorry hamiltonian_boundary_decomposition
assert_pure_kernel hamiltonian_boundary_decomposition
assert_no_sorry grid_hamiltonian_richardson_isCutOperatorAGSP
assert_pure_kernel grid_hamiltonian_richardson_isCutOperatorAGSP
assert_no_sorry grid_hamiltonian_richardson_seed_approx
assert_pure_kernel grid_hamiltonian_richardson_seed_approx
assert_no_sorry grid_hamiltonian_richardson_entropy_le
assert_pure_kernel grid_hamiltonian_richardson_entropy_le
assert_no_sorry grid_hamiltonian_richardson_entropy_le_autoSeed
assert_pure_kernel grid_hamiltonian_richardson_entropy_le_autoSeed
assert_no_sorry exists_richardson_degree_entropy_within_eps
assert_pure_kernel exists_richardson_degree_entropy_within_eps
assert_pure_kernel stateProjector
assert_no_sorry hasCutSchmidtRankLe_stateProjector
assert_pure_kernel hasCutSchmidtRankLe_stateProjector
assert_pure_kernel edgeBellOnsite
assert_pure_kernel edgeBellInteraction
assert_pure_kernel edgeBellHamiltonian
assert_no_sorry edgeBellState_entropy_of_crosses
assert_pure_kernel edgeBellState_entropy_of_crosses
assert_no_sorry edgeBellHamiltonian_active_bond_agsp
assert_pure_kernel edgeBellHamiltonian_active_bond_agsp
assert_no_sorry rowZeroCut_boundary
assert_pure_kernel rowZeroCut_boundary
assert_pure_kernel originCornerCut
assert_pure_kernel bellDimerParentHamiltonian
assert_no_sorry bellDimer_richardsonStep_eq_projector
assert_pure_kernel bellDimer_richardsonStep_eq_projector
assert_no_sorry bellDimer_parent_hamiltonian_agsp_control
assert_pure_kernel bellDimer_parent_hamiltonian_agsp_control
assert_no_sorry local_bellDimer_grid_agsp_control
assert_pure_kernel local_bellDimer_grid_agsp_control
assert_pure_kernel originVertEdge
assert_pure_kernel vertBellDimer
assert_no_sorry rowZeroCut_local_bellDimer_agsp_control
assert_pure_kernel rowZeroCut_local_bellDimer_agsp_control
assert_pure_kernel corner2x2Cut3
assert_no_sorry corner2x2Cut3_boundary
assert_pure_kernel corner2x2Cut3_boundary
assert_pure_kernel horizBridgeEdge3
assert_no_sorry corner2x2Cut3_local_bellDimer_agsp_control
assert_pure_kernel corner2x2Cut3_local_bellDimer_agsp_control

#print axioms hasCutSchmidtRankLe_pow
#print axioms richardson_boundary_isCutOperatorAGSP
#print axioms grid_hamiltonian_richardson_isCutOperatorAGSP
#print axioms grid_hamiltonian_richardson_entropy_le
#print axioms exists_richardson_degree_entropy_within_eps
#print axioms rowZeroCut_local_bellDimer_agsp_control
#print axioms corner2x2Cut3_local_bellDimer_agsp_control

end PhysProof.GridAreaLaw
