/- @dashboard
id: band_gap
label: Band Gap = Mass Gap
phase: 1
difficulty: hard
blocks: spectral_hierarchy
blockedBy: tight_binding, bloch_theory, bf_bridge
milestone: true
desc: HasBandGap := HasMassGap -- the definitional equality that unifies QCD and condensed matter
relevance: MILESTONE: Band gap IS mass gap. Same predicate, different Hamiltonian. Connects transistors to Yang-Mills.
diffRationale: FILE IS SORRY-FREE. All 6 declarations proved: ssh_has_band_gap, silicon_has_band_gap, band_gap_it_from_bit, eigenspaceProjection, eigenspaceProjection_ne_zero_of_mem, finiteDimPVM. The SpectralMeasureSupportsSpectrum condition is taken as an explicit hypothesis (matching ItFromBitBridge convention); since s913 it is a theorem of every spectral measure (spectralMeasure_supportsSpectrum), so the binder can always be discharged.
ref: Ashcroft & Mermin Ch. 28; Su-Schrieffer-Heeger PRL 42 (1979)
url: https://en.wikipedia.org/wiki/Band_gap
links:
  - Band gap | https://en.wikipedia.org/wiki/Band_gap | wiki
  - Semiconductor | https://en.wikipedia.org/wiki/Semiconductor | wiki
  - Insulator (electricity) | https://en.wikipedia.org/wiki/Insulator_(electricity) | wiki
  - Su-Schrieffer-Heeger model | https://en.wikipedia.org/wiki/Su%E2%80%93Schrieffer%E2%80%93Heeger_model | wiki
  - Electronic band structure | https://en.wikipedia.org/wiki/Electronic_band_structure | wiki
  - Spectral gap (physics) | https://en.wikipedia.org/wiki/Spectral_gap_(physics) | wiki
  - Mathlib: Spectrum | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/Spectrum.html | mathlib
  - Ashcroft & Mermin, Solid State Physics | https://en.wikipedia.org/wiki/Ashcroft_and_Mermin | edu
  - Clay: Yang-Mills Mass Gap | https://www.claymath.org/millennium/yang-mills-the-maths-gap/ | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-17
---
# Band Gap = Mass Gap

This file establishes the central unifying observation of the PhysProof
condensed matter track: a [semiconductor](https://en.wikipedia.org/wiki/Semiconductor)
[band gap](https://en.wikipedia.org/wiki/Band_gap) is mathematically
identical to a [Yang-Mills mass gap](https://www.claymath.org/millennium/yang-mills-the-maths-gap/).
Both are instances of `HasMassGap` applied to different Hamiltonians.

## Main definitions

* `PhysProof.HasBandGap` -- definitionally equal to `HasMassGap`
* `PhysProof.ssh_has_band_gap` -- the [SSH model](https://en.wikipedia.org/wiki/Su%E2%80%93Schrieffer%E2%80%93Heeger_model) has a band gap (N ≥ 2)
* `PhysProof.silicon_has_band_gap` -- a band gap from silicon-motivated parameters
  (the witness is a generic 2-site chain, not the diamond lattice — see its docstring)
* `PhysProof.band_gap_it_from_bit` -- band gap detected by BF program (no sorry!)

## The nested hierarchy

    QCD mass gap (~200 MeV)  -->  stable hadrons  -->  atoms
         |                                               |
         v                                               v
    HasMassGap H_qcd ...          crystal lattices form
                                                         |
    Band gap (~1 eV)         <--  semiconductor  <-------+
         |
         v
    HasMassGap H_crystal ...  =  HasBandGap H_crystal ...
         |
         v
    transistor switching  -->  binary logic  -->  computation
         |
         v
    this proof assistant verifying HasMassGap

Both gaps are `HasMassGap`. Same definition. Same spectral measures.
Same `ItFromBit` bridge. Different Hamiltonian.

## Connection to Yang-Mills

This file is where QCD meets condensed matter. The
[Yang-Mills mass gap](https://www.claymath.org/millennium/yang-mills-the-maths-gap/)
(~200 MeV) creates stable hadrons which form atoms which form crystals.
The crystal [band gap](https://en.wikipedia.org/wiki/Band_gap) (~1 eV)
creates [semiconductors](https://en.wikipedia.org/wiki/Semiconductor) which
create transistors which create the computer verifying this theorem.
Both gaps are literally the same predicate: `HasMassGap`.

The [SSH model](https://en.wikipedia.org/wiki/Su%E2%80%93Schrieffer%E2%80%93Heeger_model)
(Su-Schrieffer-Heeger, 1979) is the simplest system with a topologically
protected band gap. It serves as the concrete test case for `HasBandGap`.
-/

/- PLAIN
Picture the energies an electron can have inside a crystal as rungs on a ladder — each rung is one eigenvalue of the crystal's matrix. A band gap is a stretch where the rungs are simply missing, so no electron can rest there; that empty stretch (the green span) is what lets a semiconductor switch on and off. This file shows the very same yardstick for spotting such a gap, a predicate it calls **HasMassGap**, is the one physicists invoke for the deep Yang-Mills mass gap, just pointed at a different machine. It builds that yardstick out of a matrix's eigenvectors and checks that a simple polymer-chain model and a two-atom silicon stand-in each really do have a gap.
confidence: 70
breaks: The ladder faithfully shows one machine's spectral gap, but the node's milestone — band gap = mass gap — is a definitional choice (same predicate by construction, not a derived equivalence), and the silicon case is a two-site stand-in, neither of which the single ladder depicts.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="26" y1="8" x2="26" y2="72" stroke="var(--text2)"/>
  <line x1="54" y1="8" x2="54" y2="72" stroke="var(--text2)"/>
  <line x1="26" y1="14" x2="54" y2="14" stroke="var(--text2)"/>
  <line x1="26" y1="20" x2="54" y2="20" stroke="var(--text2)"/>
  <line x1="26" y1="26" x2="54" y2="26" stroke="var(--text2)"/>
  <line x1="26" y1="54" x2="54" y2="54" stroke="var(--text2)"/>
  <line x1="26" y1="60" x2="54" y2="60" stroke="var(--text2)"/>
  <line x1="26" y1="66" x2="54" y2="66" stroke="var(--text2)"/>
  <line x1="40" y1="29" x2="40" y2="51" stroke="var(--green)" stroke-width="2.4"/>
  <polyline points="37,32 40,29 43,32" stroke="var(--green)" stroke-width="2.4"/>
  <polyline points="37,48 40,51 43,48" stroke="var(--green)" stroke-width="2.4"/>
</svg>
-/

/- REFERENCES
TEXTBOOK: Ashcroft & Mermin, Solid State Physics
  url: https://doi.org/10.1126/science.197.4305.753-a
  doi: 10.1126/science.197.4305.753-a
  cited_by: 1
  "Ch. 28: classification of solids by band gap — conductors, semiconductors, insulators"

PAPER: Su, Schrieffer & Heeger 1979
  url: https://doi.org/10.1103/PhysRevLett.42.1698
  doi: 10.29172/2ac8fe5c-f63f-4ae6-9b8e-753e85cb9c52
  "Solitons in polyacetylene — the SSH model, band gap 2|t1-t2|, and topological protection"

OPEN: Yang-Mills existence and mass gap
  url: https://www.claymath.org/millennium/yang-mills-the-maths-gap/
  doi: 10.2139/ssrn.4997374
  "The band gap in condensed matter and the mass gap in QFT are both instances of the same spectral gap predicate HasMassGap"

TEXTBOOK: Kittel, Introduction to Solid State Physics
  url: https://doi.org/10.1063/1.3060399
  doi: 10.1063/1.3060399
  cited_by: 69
  "Ch. 7-8: energy bands, semiconductors, and the role of band gaps in electronic properties"

PAPER: Linear algebra, orthogonal projections
  url: https://doi.org/10.1016/b978-0-12-348460-4.50006-1
  doi: 10.1016/b978-0-12-348460-4.50006-1
  arxiv: 2302.06824v1
  abstract: In this paper, we construct an estimator of an errors-in-variables linear regression model. The regression model leads to a constrained total least squares problems with row and column constraints. Although this problem can be numerically solved, ...
  open_access: https://doi.org/10.1016/j.laa.2023.12.015

PAPER: Mathlib OrthonormalBasis, InnerProductSpace.rankOne
  url: https://doi.org/10.46298/afm.13609
  doi: 10.46298/afm.13609
  cited_by: 1

PAPER: [Su, Schrieffer & Heeger, PRL 42, 1698 (1979)](https://scholar.google.com/scholar?q=Su%2C%20Schrieffer%20%26%20Heeger%2C%20PRL%2042%2C%201698%20%281979%29)
  url: https://scholar.google.com/scholar?q=Su%2C%20Schrieffer%20%26%20Heeger%2C%20PRL%2042%2C%201698%20%281979%29
  doi: 10.1103/physrevlett.42.1698
  cited_by: 5963

PAPER: [Harrison, *Electronic Structure* (1980)](https://scholar.google.com/scholar?q=Harrison%2C%20%2AElectronic%20Structure%2A%20%281980%29)
  url: https://scholar.google.com/scholar?q=Harrison%2C%20%2AElectronic%20Structure%2A%20%281980%29
  doi: 10.1142/4121
  cited_by: 362

PAPER: Reed & Simon, Methods of Modern Mathematical Physics Vol. I, Thm VII.2
  url: https://doi.org/10.1016/b978-0-12-585001-8.50004-0
  doi: 10.1016/b978-0-12-585001-8.50004-0
  cited_by: 5
-/

/- NARRATIVE
This file formalizes a striking unification: the band gap that makes semiconductors work
and the mass gap at the heart of the Yang-Mills Millennium Prize Problem are
mathematically the same predicate, HasMassGap, applied to different Hamiltonians.
Following Ashcroft and Mermin's classification of solids and the Su-Schrieffer-Heeger
model of polyacetylene (PRL 42, 1979), the proof strategy constructs finite-dimensional
projection-valued measures from eigenprojections of Hermitian matrices, then shows the
SSH Hamiltonian has a spectral gap via a trace-zero argument: since eigenvalues sum to
zero and the matrix is nonzero (guaranteed when hopping parameters differ and chain
length N >= 2), both positive and negative eigenvalues must exist, and the minimum
positive eigenvalue defines the gap. Silicon's band gap is proved concretely using a
2-site tight-binding model with eigenvalues plus-or-minus the hopping parameter, and a
separate theorem shows any gapped crystal Hamiltonian is detected by a Brainfuck program
through the ItFromBit bridge, closing a self-referential loop: the mass gap creates
stable matter, matter forms semiconductors, semiconductors enable transistors, and
transistors run the proof assistant verifying the mass gap. All six declarations are
fully proved: the SSH band gap theorem, silicon's band gap, eigenspace projection
idempotency and self-adjointness, the finite-dimensional PVM construction, and the
ItFromBit bridge theorem (which takes SpectralMeasureSupportsSpectrum as an explicit
hypothesis, following the convention in ItFromBitBridge.lean; since s913 that hypothesis
is a theorem, spectralMeasure_supportsSpectrum). FILE IS SORRY-FREE.
-/

import PhysProof.Physics.CondensedMatter.BlochTheory
import PhysProof.Physics.CondensedMatter.TightBinding
import PhysProof.Analysis.UnboundedOperator.PVMIntegration
import PhysProof.Targets.ItFromBitBridge
import Mathlib.Analysis.Matrix.Spectrum
import Mathlib.LinearAlgebra.Matrix.Hermitian
import Mathlib.Analysis.InnerProductSpace.Adjoint
import Mathlib.Util.AssertNoSorry
import PhysProof.Analysis.UnboundedOperator.ClampedIntegral
import PhysProof.Analysis.UnboundedOperator.DiagonalMassGap

set_option autoImplicit false

noncomputable section

namespace PhysProof

open Set InnerProductSpace

/-! ## Finite-dimensional spectral measures

We construct projection-valued measures for finite-dimensional Hermitian
operators by summing eigenprojections. Given a Hermitian matrix with
eigenvalues λ₁, ..., λₙ and orthonormal eigenvectors v₁, ..., vₙ, the
PVM is E(S) = Σ_{i : λᵢ ∈ S} |vᵢ⟩⟨vᵢ|. -/

section FiniteDimPVM

variable {n : Type*} [Fintype n] [DecidableEq n]

/-- The CLM underlying the eigenspace projection: sum of rank-1 projectors
    |vᵢ⟩⟨vᵢ| for eigenvalues λᵢ in the set S. Uses classical decidability. -/
private def eigenspaceProjectionCLM {A : Matrix n n ℂ} (hA : A.IsHermitian)
    (S : Set ℝ) : EuclideanSpace ℂ n →L[ℂ] EuclideanSpace ℂ n :=
  ∑ i : n, if Classical.dec (hA.eigenvalues i ∈ S) |>.decide
    then rankOne ℂ (hA.eigenvectorBasis i) (hA.eigenvectorBasis i)
    else 0

/-- The eigenspace projection for a Hermitian matrix on a set of eigenvalue
    indices. For each eigenvalue λᵢ ∈ S, include the rank-1 projector |vᵢ⟩⟨vᵢ|.
    This uses classical decidability for set membership. -/
private def eigenspaceProjection {A : Matrix n n ℂ} (hA : A.IsHermitian)
    (S : Set ℝ) : OrthogonalProjection (EuclideanSpace ℂ n) where
  toClm := eigenspaceProjectionCLM hA S
  idempotent := by
    -- P² = P for the eigenspace projection, using orthonormality of eigenvectors
    have hon := hA.eigenvectorBasis.orthonormal
    simp only [eigenspaceProjectionCLM]
    apply ContinuousLinearMap.ext; intro x
    simp only [ContinuousLinearMap.comp_apply, ContinuousLinearMap.sum_apply]
    -- LHS: Σ_i [cond_i ? (rankOne v_i v_i)(Σ_j [cond_j ? (rankOne v_j v_j) x : 0]) : 0]
    -- RHS: Σ_i [cond_i ? (rankOne v_i v_i) x : 0]
    apply Finset.sum_congr rfl; intro i _
    split_ifs with hi
    · -- Need: (rankOne v_i v_i)(Σ_j ...) = (rankOne v_i v_i) x
      -- rankOne_apply: rankOne v_i v_i y = ⟨v_i, y⟩ • v_i
      simp only [rankOne_apply]
      -- Need: ⟨v_i, Σ_j (if cond_j then ⟨v_j, x⟩ • v_j else 0)⟩ • v_i = ⟨v_i, x⟩ • v_i
      congr 1
      -- Need: ⟨v_i, Σ_j (...)⟩ = ⟨v_i, x⟩
      rw [inner_sum]
      -- Need: Σ_j ⟨v_i, (if cond_j then ⟨v_j, x⟩ • v_j else 0)⟩ = ⟨v_i, x⟩
      -- Goal: Σ_j ⟨v_i, (if cond_j then rankOne v_j v_j else 0) x⟩ = ⟨v_i, x⟩
      -- Push function application through ite, unfold rankOne, push inner through ite
      simp_rw [show ∀ (j : n),
        ((if (Classical.dec (hA.eigenvalues j ∈ S)).decide
          then rankOne ℂ (hA.eigenvectorBasis j) (hA.eigenvectorBasis j)
          else 0 : EuclideanSpace ℂ n →L[ℂ] EuclideanSpace ℂ n) x) =
        if (Classical.dec (hA.eigenvalues j ∈ S)).decide
          then (rankOne ℂ (hA.eigenvectorBasis j) (hA.eigenvectorBasis j)) x
          else 0 from fun j => by split_ifs <;> simp,
        rankOne_apply, apply_ite (@inner ℂ _ _ (hA.eigenvectorBasis i)),
        inner_smul_right, inner_zero_right]
      -- Now: Σ_j (if cond_j then ⟨v_j, x⟩ * ⟨v_i, v_j⟩ else 0) = ⟨v_i, x⟩
      have hort : ∀ j, @inner ℂ _ _ (hA.eigenvectorBasis i) (hA.eigenvectorBasis j) =
          if i = j then 1 else 0 :=
        fun j => (orthonormal_iff_ite.mp hon) i j
      simp_rw [hort, mul_ite, mul_one, mul_zero]
      -- Goal: Σ_j (if cond_j then (if i = j then ⟨v_j, x⟩ else 0) else 0) = ⟨v_i, x⟩
      -- The only contributing term is j = i (where both conditions hold).
      -- All other terms are 0 (either cond_j is false, or i ≠ j).
      conv_lhs =>
        arg 2; ext j
        rw [show (if (Classical.dec (hA.eigenvalues j ∈ S)).decide
          then (if i = j then @inner ℂ _ _ (hA.eigenvectorBasis j) x else 0)
          else 0) =
          if i = j ∧ (Classical.dec (hA.eigenvalues j ∈ S)).decide
          then @inner ℂ _ _ (hA.eigenvectorBasis j) x else 0
          from by split_ifs <;> simp_all]
      -- Sum has only one nonzero term: j = i (where both i = j and cond_i hold)
      rw [show (∑ j : n, if i = j ∧ (Classical.dec (hA.eigenvalues j ∈ S)).decide
          then @inner ℂ _ _ (hA.eigenvectorBasis j) x else 0) =
          @inner ℂ _ _ (hA.eigenvectorBasis i) x from by
        rw [← Finset.sum_filter]
        have : Finset.filter (fun j => i = j ∧ (Classical.dec (hA.eigenvalues j ∈ S)).decide)
          Finset.univ = {i} := by
          ext j; simp only [Finset.mem_filter, Finset.mem_univ, true_and,
            Finset.mem_singleton]
          constructor
          · rintro ⟨rfl, _⟩; rfl
          · intro heq; subst heq; exact ⟨rfl, hi⟩
        rw [this, Finset.sum_singleton]]
    · rfl
  self_adjoint := by
    -- Each rankOne v v is symmetric, and a sum of symmetric CLMs is symmetric.
    intro x y
    simp only [eigenspaceProjectionCLM, ContinuousLinearMap.sum_apply]
    rw [inner_sum, sum_inner]
    apply Finset.sum_congr rfl
    intro i _
    split_ifs with h
    · -- rankOne v_i v_i is symmetric: ⟨(rankOne v v) x, y⟩ = ⟨x, (rankOne v v) y⟩
      exact (InnerProductSpace.isSymmetric_rankOne_self (hA.eigenvectorBasis i)) x y
    · simp [inner_zero_left, inner_zero_right]

/-- The eigenspace projection on a set disjoint from all eigenvalues is zero.
    If no eigenvalue λᵢ lies in S, then E(S) = Σ_{i:∅} Pᵢ = 0. -/
private lemma eigenspaceProjection_eq_zero_of_disjoint {A : Matrix n n ℂ}
    (hA : A.IsHermitian) (S : Set ℝ)
    (hS : ∀ i : n, hA.eigenvalues i ∉ S) :
    eigenspaceProjection hA S = OrthogonalProjection.zero := by
  -- The projection is a sum of rank-1 projectors, but all terms are zero
  -- because no eigenvalue lies in S.
  have hclm : eigenspaceProjectionCLM hA S = 0 := by
    simp only [eigenspaceProjectionCLM]
    apply Finset.sum_eq_zero
    intro i _
    have : ¬(hA.eigenvalues i ∈ S) := hS i
    simp [show (Classical.dec (hA.eigenvalues i ∈ S) |>.decide) = false from by simp [this]]
  -- OrthogonalProjection equality: two projections with the same CLM are equal
  -- (the other fields are Prop, handled by proof irrelevance).
  show eigenspaceProjection hA S = OrthogonalProjection.zero
  unfold eigenspaceProjection OrthogonalProjection.zero
  congr 1

/-- The PVM for a finite-dimensional Hermitian matrix, built from
    eigenprojections. E(S) = Σ_{i : λᵢ ∈ S} |vᵢ⟩⟨vᵢ|. -/
private def finiteDimPVM {A : Matrix n n ℂ} (hA : A.IsHermitian) :
    ProjectionValuedMeasure (EuclideanSpace ℂ n) where
  proj := eigenspaceProjection hA
  proj_empty := eigenspaceProjection_eq_zero_of_disjoint hA ∅ (fun i => Set.notMem_empty _)
  proj_univ := by
    -- All eigenvalues in univ, so E(univ) = Σᵢ |vᵢ⟩⟨vᵢ| = I (completeness)
    -- Reduce to CLM equality (other fields are Prop, proof irrelevance)
    unfold eigenspaceProjection OrthogonalProjection.id; congr 1
    -- Goal: eigenspaceProjectionCLM hA univ = ContinuousLinearMap.id ℂ _
    simp only [eigenspaceProjectionCLM]
    -- Every eigenvalue is in univ, so all ifs are true
    have : ∀ i : n, (Classical.dec (hA.eigenvalues i ∈ (Set.univ : Set ℝ))).decide = true :=
      fun i => by simp [Set.mem_univ]
    simp_rw [this, ite_true]
    -- Now: ∑ i, rankOne ℂ (vi) (vi) = ContinuousLinearMap.id ℂ _
    exact hA.eigenvectorBasis.sum_rankOne_eq_id
  proj_inter := by
    -- E(S ∩ T) = E(S) ∘ E(T) by orthogonality of eigenprojections
    intro S T
    -- Both sides are CLMs; prove pointwise equality
    simp only [eigenspaceProjection, eigenspaceProjectionCLM]
    apply ContinuousLinearMap.ext; intro x
    simp only [ContinuousLinearMap.comp_apply, ContinuousLinearMap.sum_apply]
    have hon := hA.eigenvectorBasis.orthonormal
    -- Helper: the Classical.dec decide condition is equivalent to membership
    have hdec : ∀ (i : n) (U : Set ℝ),
        (Classical.dec (hA.eigenvalues i ∈ U)).decide = true ↔ hA.eigenvalues i ∈ U := by
      intro i U; simp
    -- Push application through ite for the inner sum on RHS
    simp_rw [show ∀ (j : n),
      ((if (Classical.dec (hA.eigenvalues j ∈ T)).decide
        then rankOne ℂ (hA.eigenvectorBasis j) (hA.eigenvectorBasis j)
        else 0 : EuclideanSpace ℂ n →L[ℂ] EuclideanSpace ℂ n) x) =
      if (Classical.dec (hA.eigenvalues j ∈ T)).decide
        then (rankOne ℂ (hA.eigenvectorBasis j) (hA.eigenvectorBasis j)) x
        else 0 from fun j => by split_ifs <;> simp]
    -- Push application through ite for the outer sum on RHS
    simp_rw [show ∀ (i : n),
      ((if (Classical.dec (hA.eigenvalues i ∈ S)).decide
        then rankOne ℂ (hA.eigenvectorBasis i) (hA.eigenvectorBasis i)
        else 0 : EuclideanSpace ℂ n →L[ℂ] EuclideanSpace ℂ n)
       (∑ j, if (Classical.dec (hA.eigenvalues j ∈ T)).decide
          then (rankOne ℂ (hA.eigenvectorBasis j) (hA.eigenvectorBasis j)) x
          else 0)) =
      if (Classical.dec (hA.eigenvalues i ∈ S)).decide
        then (rankOne ℂ (hA.eigenvectorBasis i) (hA.eigenvectorBasis i))
             (∑ j, if (Classical.dec (hA.eigenvalues j ∈ T)).decide
                then (rankOne ℂ (hA.eigenvectorBasis j) (hA.eigenvectorBasis j)) x
                else 0)
        else 0 from fun i => by split_ifs <;> simp]
    -- Expand rankOne on the inner sum, use orthonormality to collapse
    simp_rw [rankOne_apply, inner_sum, apply_ite (@inner ℂ _ _ _),
      inner_smul_right, inner_zero_right]
    have hort : ∀ i j : n, @inner ℂ _ _ (hA.eigenvectorBasis i) (hA.eigenvectorBasis j) =
        if i = j then 1 else 0 :=
      fun i j => (orthonormal_iff_ite.mp hon) i j
    simp_rw [hort, mul_ite, mul_one, mul_zero]
    -- Each term in the outer sum: collapse the inner sum to a single term
    -- RHS term i: if λ_i ∈ S then (Σ_j if λ_j ∈ T then (if i=j then ⟨v_j,x⟩ else 0) else 0) • v_i else 0
    -- The inner sum has only one nonzero term at j = i (if λ_i ∈ T)
    -- So it equals: if λ_i ∈ S ∧ λ_i ∈ T then ⟨v_i, x⟩ • v_i else 0
    apply Finset.sum_congr rfl; intro i _
    -- First, show the ite/decide condition equivalence for S ∩ T
    have hinter : (Classical.dec (hA.eigenvalues i ∈ S ∩ T)).decide =
        ((Classical.dec (hA.eigenvalues i ∈ S)).decide &&
         (Classical.dec (hA.eigenvalues i ∈ T)).decide) := by
      cases hS' : (Classical.dec (hA.eigenvalues i ∈ S)).decide <;>
        cases hT' : (Classical.dec (hA.eigenvalues i ∈ T)).decide <;>
        simp_all [Set.mem_inter_iff, decide_eq_true_eq, decide_eq_false_iff_not]
    -- Collapse inner sum on the RHS
    by_cases hS : (Classical.dec (hA.eigenvalues i ∈ S)).decide = true
    · -- λ_i ∈ S
      simp only [hS, ite_true]
      by_cases hT : (Classical.dec (hA.eigenvalues i ∈ T)).decide = true
      · -- λ_i ∈ S ∩ T: both sides give ⟨v_i, x⟩ • v_i
        have hST : (Classical.dec (hA.eigenvalues i ∈ S ∩ T)).decide = true := by
          rw [hinter]; simp [hS, hT]
        -- LHS: rankOne v_i v_i x = ⟨v_i, x⟩ • v_i
        rw [show ((if (Classical.dec (hA.eigenvalues i ∈ S ∩ T)).decide
            then rankOne ℂ (hA.eigenvectorBasis i) (hA.eigenvectorBasis i)
            else 0 : EuclideanSpace ℂ n →L[ℂ] EuclideanSpace ℂ n) x) =
          @inner ℂ _ _ (hA.eigenvectorBasis i) x • hA.eigenvectorBasis i
          from by rw [show (Classical.dec (hA.eigenvalues i ∈ S ∩ T)).decide = true from hST]; simp [rankOne_apply]]
        -- RHS inner sum: only j=i contributes
        rw [show (∑ j : n, if (Classical.dec (hA.eigenvalues j ∈ T)).decide
            then (if i = j then @inner ℂ _ _ (hA.eigenvectorBasis j) x else 0)
            else 0) = @inner ℂ _ _ (hA.eigenvectorBasis i) x from by
          have : ∀ j : n, (if (Classical.dec (hA.eigenvalues j ∈ T)).decide
              then (if i = j then @inner ℂ _ _ (hA.eigenvectorBasis j) x else 0)
              else 0) =
            if i = j ∧ (Classical.dec (hA.eigenvalues j ∈ T)).decide
              then @inner ℂ _ _ (hA.eigenvectorBasis j) x else 0 :=
            fun j => by split_ifs <;> simp_all
          simp_rw [this]
          rw [← Finset.sum_filter]
          have hfilt : Finset.filter
              (fun j => i = j ∧ (Classical.dec (hA.eigenvalues j ∈ T)).decide = true)
              Finset.univ = {i} := by
            ext j; simp only [Finset.mem_filter, Finset.mem_univ, true_and,
              Finset.mem_singleton]
            constructor
            · rintro ⟨rfl, _⟩; rfl
            · intro heq; subst heq; exact ⟨rfl, hT⟩
          rw [hfilt, Finset.sum_singleton]]
      · -- λ_i ∈ S but not T: both sides are 0
        have hST : (Classical.dec (hA.eigenvalues i ∈ S ∩ T)).decide = false := by
          simp only [Bool.eq_false_iff] at hT ⊢
          rw [hinter]; simp [hT]
        -- LHS: if false then rankOne v_i v_i x else 0 = 0
        -- RHS: (Σ_j ...) • v_i  where the inner sum collapses to 0
        rw [show ((if (Classical.dec (hA.eigenvalues i ∈ S ∩ T)).decide
            then rankOne ℂ (hA.eigenvectorBasis i) (hA.eigenvectorBasis i)
            else 0 : EuclideanSpace ℂ n →L[ℂ] EuclideanSpace ℂ n) x) = 0
          from by rw [show (Classical.dec (hA.eigenvalues i ∈ S ∩ T)).decide = false from hST]; simp]
        -- RHS sum: Σ_j (if λ_j ∈ T then (if i=j then ⟨v_j,x⟩ else 0) else 0)
        -- The only j that could contribute is j=i, but λ_i ∉ T
        symm; rw [show (∑ j : n, if (Classical.dec (hA.eigenvalues j ∈ T)).decide
          then (if i = j then @inner ℂ _ _ (hA.eigenvectorBasis j) x else 0)
          else 0) = (0 : ℂ) from by
            apply Finset.sum_eq_zero; intro j _
            split_ifs with hTj hij
            · subst hij; exact absurd hTj hT
            · rfl
            · rfl]
        simp
    · -- λ_i ∉ S: both sides are 0
      have hST : (Classical.dec (hA.eigenvalues i ∈ S ∩ T)).decide = false := by
        simp only [Bool.eq_false_iff] at hS ⊢
        rw [hinter]; simp [hS]
      simp [hS, hST]
  proj_iUnion_disjoint := by
    -- For a finite-dimensional PVM, the partial sums eventually stabilize.
    intro f hpw x
    simp only [eigenspaceProjection, eigenspaceProjectionCLM, ContinuousLinearMap.sum_apply]
    -- Build a bound N: for each eigenvalue in ⋃_i f(i), find which f(i) contains it.
    -- Use Classical decidability throughout
    have hdec_mem : ∀ (k : n) (U : Set ℝ),
        (Classical.dec (hA.eigenvalues k ∈ U)).decide = true ↔ hA.eigenvalues k ∈ U := by
      intro k U; simp
    -- For each eigenvalue, either it's in some f(i) or in none
    -- If in f(i_k), that's the only one (by disjointness)
    -- Build bound: for eigenvalue k, if ∃ i with λ_k ∈ f(i), set bound k = choose + 1, else 0
    have : ∀ k : n, ∃ i_k : ℕ,
        (hA.eigenvalues k ∈ ⋃ i, f i → hA.eigenvalues k ∈ f i_k) := by
      intro k
      by_cases h : hA.eigenvalues k ∈ ⋃ i, f i
      · exact ⟨(Set.mem_iUnion.mp h).choose, fun _ => (Set.mem_iUnion.mp h).choose_spec⟩
      · exact ⟨0, fun hmem => absurd hmem h⟩
    choose witness hwitness using this
    set N := Finset.sup Finset.univ (fun k => witness k + 1) with hN_def
    apply tendsto_atTop_of_eventually_const (i₀ := N)
    intro m hm
    -- Swap the sums on the LHS
    rw [Finset.sum_comm]
    -- Now both sides are ∑_k (...)
    apply Finset.sum_congr rfl; intro k _
    -- Push CLM application through ite on the LHS terms
    simp_rw [show ∀ (i : ℕ),
      ((if (Classical.dec (hA.eigenvalues k ∈ f i)).decide
        then rankOne ℂ (hA.eigenvectorBasis k) (hA.eigenvectorBasis k)
        else 0 : EuclideanSpace ℂ n →L[ℂ] EuclideanSpace ℂ n) x) =
      if (Classical.dec (hA.eigenvalues k ∈ f i)).decide
        then (rankOne ℂ (hA.eigenvectorBasis k) (hA.eigenvectorBasis k)) x
        else 0 from fun i => by split_ifs <;> simp]
    -- Also push through on the RHS (the union term)
    rw [show ((if (Classical.dec (hA.eigenvalues k ∈ ⋃ i, f i)).decide
        then rankOne ℂ (hA.eigenvectorBasis k) (hA.eigenvectorBasis k)
        else 0 : EuclideanSpace ℂ n →L[ℂ] EuclideanSpace ℂ n) x) =
      if (Classical.dec (hA.eigenvalues k ∈ ⋃ i, f i)).decide
        then (rankOne ℂ (hA.eigenvectorBasis k) (hA.eigenvectorBasis k)) x
        else 0 from by split_ifs <;> simp]
    by_cases hmem : hA.eigenvalues k ∈ ⋃ i, f i
    · -- λ_k ∈ ⋃_i f(i): exists unique i_k with λ_k ∈ f(i_k)
      set i_k := witness k
      have hi_k : hA.eigenvalues k ∈ f i_k := hwitness k hmem
      -- The RHS condition is true
      have hrhs : (Classical.dec (hA.eigenvalues k ∈ ⋃ i, f i)).decide = true :=
        (hdec_mem k _).mpr hmem
      simp only [hrhs, ite_true]
      -- i_k < m (since i_k + 1 ≤ N ≤ m)
      have hi_k_lt : i_k < m := by
        have : witness k + 1 ≤ N :=
          Finset.le_sup (f := fun k => witness k + 1) (Finset.mem_univ k)
        omega
      -- The LHS sum: only the i_k term contributes (by disjointness)
      rw [← Finset.sum_filter]
      have hfilt : Finset.filter
          (fun i => (Classical.dec (hA.eigenvalues k ∈ f i)).decide = true)
          (Finset.range m) = {i_k} := by
        ext j; simp only [Finset.mem_filter, Finset.mem_range, Finset.mem_singleton,
          decide_eq_true_eq]
        constructor
        · intro ⟨_, hj⟩
          by_contra hne
          exact Set.disjoint_left.mp (hpw (Ne.symm hne)) hi_k hj
        · intro heq; subst heq
          exact ⟨hi_k_lt, hi_k⟩
      rw [hfilt, Finset.sum_singleton]
    · -- λ_k ∉ ⋃_i f(i): both sides are 0
      have hrhs : (Classical.dec (hA.eigenvalues k ∈ ⋃ i, f i)).decide = false := by
        rw [Bool.eq_false_iff]; exact (hdec_mem k _).not.mpr hmem
      simp only [hrhs]
      -- All terms in the sum are 0 since λ_k ∉ f(i) for any i
      apply Finset.sum_eq_zero; intro i _
      have : hA.eigenvalues k ∉ f i := by
        intro hmem_i; exact hmem (Set.mem_iUnion.mpr ⟨i, hmem_i⟩)
      have : (Classical.dec (hA.eigenvalues k ∈ f i)).decide = false := by
        rw [Bool.eq_false_iff]; exact (hdec_mem k _).not.mpr this
      simp [this]

/-! #### The clamp-grade tie for the finite-dimensional witness (s771)

Since s771 `SpectralMeasure` carries a `represents : PVMRepresentsC T pvm`
field (approved prop-2026-07-27-001), so packaging `finiteDimPVM` for the
tight-binding Hamiltonian now costs a certificate. The route is transport,
not reconstruction: the Hermitian matrix action IS `diagOnBasis` over its
eigenvector Hilbert basis, and `finiteDimPVM` IS `diagPVM` there — so the
bounded clamp tie `diagGapOperator_representsC_raw` (`DiagonalMassGap.lean`)
carries over along two extensionality bridges. The general-purpose halves
(`diagOnBasis` on a basis vector; PVM/projection extensionality) are kept
private here — NOTE: promote to `DiagonalOnHilbertBasis.lean` /
`SpectralMeasure.lean` when a second consumer appears. -/

/-- Orthogonal projections are determined by their CLMs (the non-`proj`
fields are proofs). -/
private lemma projClmExt {H' : Type*} [NormedAddCommGroup H']
    [InnerProductSpace ℂ H'] [CompleteSpace H']
    {P Q : OrthogonalProjection H'} (h : P.toClm = Q.toClm) : P = Q := by
  cases P; cases Q
  simp only at h
  subst h
  rfl

/-- A PVM is determined by its `proj` function (the laws are proofs). -/
private lemma pvmExt {H' : Type*} [NormedAddCommGroup H']
    [InnerProductSpace ℂ H'] [CompleteSpace H']
    (E₁ E₂ : ProjectionValuedMeasure H') (h : E₁.proj = E₂.proj) :
    E₁ = E₂ := by
  cases E₁; cases E₂
  simp only at h
  subst h
  rfl

open UnboundedOperator in
/-- `diagOnBasis` scales each basis vector by its symbol value. -/
private lemma diagOnBasis_apply_basis {ι : Type*} [Nonempty ι] [DecidableEq ι]
    {H' : Type*} [NormedAddCommGroup H'] [InnerProductSpace ℂ H']
    [CompleteSpace H'] (b : HilbertBasis ι ℂ H') (c : ι → ℂ) (M : ℝ)
    (hM : ∀ i, ‖c i‖ ≤ M) (j : ι) :
    diagOnBasis b c M hM (b j) = c j • b j := by
  apply b.repr.injective
  apply lp.ext
  funext i
  have h1 : (b.repr (diagOnBasis b c M hM (b j)) : ∀ _ : ι, ℂ) i
      = c i * (b.repr (b j) : ∀ _ : ι, ℂ) i :=
    diagOnBasis_repr_apply b c M hM (b j) i
  rw [h1]
  simp only [map_smul, lp.coeFn_smul, Pi.smul_apply, HilbertBasis.repr_self,
    lp.single_apply, smul_eq_mul]
  rcases eq_or_ne i j with rfl | hne
  · simp
  · simp [Pi.single_eq_of_ne hne]

/-- The eigenvalue bound for the diagonal transport. -/
private noncomputable def hermitianEigBound [Nonempty n] {A : Matrix n n ℂ}
    (hA : A.IsHermitian) : ℝ :=
  Finset.univ.sup' Finset.univ_nonempty (fun j => |hA.eigenvalues j|)

private lemma hermitianEigBound_spec [Nonempty n] {A : Matrix n n ℂ}
    (hA : A.IsHermitian) (j : n) :
    ‖((hA.eigenvalues j : ℝ) : ℂ)‖ ≤ hermitianEigBound hA := by
  rw [Complex.norm_real, Real.norm_eq_abs]
  exact Finset.le_sup' (fun j => |hA.eigenvalues j|) (Finset.mem_univ j)

/-- The eigenvector Hilbert basis of a Hermitian matrix. -/
private noncomputable def hermitianEigenHilbertBasis {A : Matrix n n ℂ}
    (hA : A.IsHermitian) : HilbertBasis n ℂ (EuclideanSpace ℂ n) :=
  hA.eigenvectorBasis.toHilbertBasis

/-- The matrix action on an eigenvector, EuclideanSpace form. -/
private lemma toEuclideanLin_apply_eigenvectorBasis {A : Matrix n n ℂ}
    (hA : A.IsHermitian) (j : n) :
    Matrix.toEuclideanLin A (hA.eigenvectorBasis j)
      = (hA.eigenvalues j : ℂ) • hA.eigenvectorBasis j := by
  rw [Matrix.toEuclideanLin_apply, hA.mulVec_eigenvectorBasis j,
    WithLp.toLp_smul, WithLp.toLp_ofLp]
  ext i
  exact Complex.real_smul.symm

open UnboundedOperator in
/-- **Bridge 1**: any CLM acting as the matrix equals `diagOnBasis` over
the eigenvector Hilbert basis. -/
private lemma clm_eq_diagOnBasis [Nonempty n] {A : Matrix n n ℂ}
    (hA : A.IsHermitian) (f : EuclideanSpace ℂ n →L[ℂ] EuclideanSpace ℂ n)
    (hf : ∀ v, f v = Matrix.toEuclideanLin A v) :
    f = diagOnBasis (hermitianEigenHilbertBasis hA)
        (fun j => (hA.eigenvalues j : ℂ))
        (hermitianEigBound hA) (hermitianEigBound_spec hA) := by
  refine ContinuousLinearMap.ext (fun x => ?_)
  have hx : ∑ i, ((hA.eigenvectorBasis.repr x).ofLp i) • hA.eigenvectorBasis i
      = x := hA.eigenvectorBasis.sum_repr x
  calc f x
      = f (∑ i, ((hA.eigenvectorBasis.repr x).ofLp i) • hA.eigenvectorBasis i) := by
        rw [hx]
    _ = ∑ i, ((hA.eigenvectorBasis.repr x).ofLp i) •
          ((hA.eigenvalues i : ℂ) • hA.eigenvectorBasis i) := by
        rw [map_sum]
        refine Finset.sum_congr rfl (fun i _ => ?_)
        rw [map_smul, hf, toEuclideanLin_apply_eigenvectorBasis hA i]
    _ = ∑ i, ((hA.eigenvectorBasis.repr x).ofLp i) •
          (diagOnBasis (hermitianEigenHilbertBasis hA)
            (fun j => (hA.eigenvalues j : ℂ)) (hermitianEigBound hA)
            (hermitianEigBound_spec hA) (hA.eigenvectorBasis i)) := by
        refine Finset.sum_congr rfl (fun i _ => ?_)
        have hb : (hermitianEigenHilbertBasis hA) i = hA.eigenvectorBasis i :=
          congrFun (hA.eigenvectorBasis.coe_toHilbertBasis) i
        rw [← hb, diagOnBasis_apply_basis, hb]
    _ = diagOnBasis (hermitianEigenHilbertBasis hA)
          (fun j => (hA.eigenvalues j : ℂ)) (hermitianEigBound hA)
          (hermitianEigBound_spec hA) x := by
        conv_rhs => rw [← hx]
        rw [map_sum]
        exact Finset.sum_congr rfl (fun i _ => (map_smul _ _ _).symm)

open UnboundedOperator in
/-- **Bridge 2, CLM level**: the eigenprojection CLM IS the diagonal
window projection over the eigenvector Hilbert basis. -/
private lemma eigenspaceProjectionCLM_eq_diagProj [Nonempty n]
    {A : Matrix n n ℂ} (hA : A.IsHermitian) (S : Set ℝ) :
    eigenspaceProjectionCLM hA S
      = (diagProj (hermitianEigenHilbertBasis hA) hA.eigenvalues S).toClm := by
  refine ContinuousLinearMap.ext (fun x => ?_)
  apply (hermitianEigenHilbertBasis hA).repr.injective
  apply lp.ext
  funext i
  have hR : ((hermitianEigenHilbertBasis hA).repr
      ((diagProj (hermitianEigenHilbertBasis hA) hA.eigenvalues S).toClm x)
      : ∀ _ : n, ℂ) i
      = indSymbol hA.eigenvalues S i
        * ((hermitianEigenHilbertBasis hA).repr x : ∀ _ : n, ℂ) i :=
    diagProj_repr_apply (hermitianEigenHilbertBasis hA) hA.eigenvalues S x i
  rw [hR]
  have hb : ∀ j : n, (hermitianEigenHilbertBasis hA) j = hA.eigenvectorBasis j :=
    fun j => congrFun (hA.eigenvectorBasis.coe_toHilbertBasis) j
  have hL : eigenspaceProjectionCLM hA S x
      = ∑ j, if (Classical.dec (hA.eigenvalues j ∈ S)).decide
          then @inner ℂ _ _ (hA.eigenvectorBasis j) x • hA.eigenvectorBasis j
          else 0 := by
    simp only [eigenspaceProjectionCLM, ContinuousLinearMap.sum_apply]
    refine Finset.sum_congr rfl (fun j _ => ?_)
    by_cases hj : (Classical.dec (hA.eigenvalues j ∈ S)).decide
    · simp [hj, InnerProductSpace.rankOne_apply]
    · simp [hj]
  rw [hL, map_sum, lp.coeFn_sum, Finset.sum_apply]
  have hterm : ∀ j : n,
      (((hermitianEigenHilbertBasis hA).repr
        (if (Classical.dec (hA.eigenvalues j ∈ S)).decide
          then @inner ℂ _ _ (hA.eigenvectorBasis j) x • hA.eigenvectorBasis j
          else 0)) : ∀ _ : n, ℂ) i
        = (if (Classical.dec (hA.eigenvalues j ∈ S)).decide
            then @inner ℂ _ _ (hA.eigenvectorBasis j) x else 0)
          * (if i = j then 1 else 0) := by
    intro j
    by_cases hj : (Classical.dec (hA.eigenvalues j ∈ S)).decide
    · simp only [hj, if_true]
      rw [← hb j, map_smul]
      simp only [lp.coeFn_smul, Pi.smul_apply, HilbertBasis.repr_self,
        lp.single_apply, smul_eq_mul]
      rcases eq_or_ne i j with rfl | hne
      · simp
      · simp [Pi.single_eq_of_ne hne, if_neg hne]
    · simp only [hj, Bool.false_eq_true, if_false, map_zero, zero_mul]
      exact congrFun (lp.coeFn_zero _ _) i
  simp only [hterm]
  rw [Finset.sum_eq_single i]
  · simp only [if_pos rfl]
    have hxr : ((hermitianEigenHilbertBasis hA).repr x : ∀ _ : n, ℂ) i
        = @inner ℂ _ _ (hA.eigenvectorBasis i) x := by
      rw [hermitianEigenHilbertBasis, HilbertBasis.repr_apply_apply,
        OrthonormalBasis.coe_toHilbertBasis]
    rw [hxr]
    by_cases hi : hA.eigenvalues i ∈ S
    · simp [indSymbol_apply_mem hi, hi]
    · simp [indSymbol_apply_notMem hi, hi]
  · intro j _ hji
    simp [if_neg (Ne.symm hji)]
  · intro h; exact absurd (Finset.mem_univ i) h

open UnboundedOperator in
/-- **Bridge 2, PVM level**: `finiteDimPVM` IS `diagPVM` over the
eigenvector Hilbert basis. -/
private lemma finiteDimPVM_eq_diagPVM [Nonempty n] {A : Matrix n n ℂ}
    (hA : A.IsHermitian) :
    finiteDimPVM hA
      = diagPVM (hermitianEigenHilbertBasis hA) hA.eigenvalues := by
  refine pvmExt _ _ (funext fun S => ?_)
  refine projClmExt ?_
  show eigenspaceProjectionCLM hA S
    = ((diagPVM (hermitianEigenHilbertBasis hA) hA.eigenvalues).proj S).toClm
  rw [diagPVM_proj]
  exact eigenspaceProjectionCLM_eq_diagProj hA S

open UnboundedOperator in
/-- **The clamp-grade tie for the tight-binding witness**: transport of
`diagGapOperator_representsC_raw` along the two bridges. -/
private lemma tbHamiltonian_representsC {N : ℕ}
    (H_tb : TightBindingHamiltonian N) [Fact (0 < N)] :
    PVMRepresentsC H_tb.toUnboundedOperator
      (finiteDimPVM H_tb.matrix_isHermitian) := by
  haveI : Nonempty (Fin N) := ⟨⟨0, Fact.out⟩⟩
  change PVMRepresentsC (ofContinuousLinearMap H_tb.toCLM)
    (finiteDimPVM H_tb.matrix_isHermitian)
  rw [finiteDimPVM_eq_diagPVM H_tb.matrix_isHermitian,
    clm_eq_diagOnBasis H_tb.matrix_isHermitian H_tb.toCLM (fun _ => rfl)]
  exact diagGapOperator_representsC_raw
    (hermitianEigenHilbertBasis H_tb.matrix_isHermitian)
    H_tb.matrix_isHermitian.eigenvalues
    (hermitianEigBound H_tb.matrix_isHermitian)
    (hermitianEigBound_spec H_tb.matrix_isHermitian)

/-- The spectral measure for a tight-binding Hamiltonian, constructed
    from the eigenvector decomposition of the Hermitian matrix. Since
    s771 it carries the clamp-grade `represents` certificate
    (`tbHamiltonian_representsC` — the diagonal transport above). -/
private def tbSpectralMeasure {N : ℕ} (H_tb : TightBindingHamiltonian N)
    [Fact (0 < N)]
    (hsa : H_tb.toUnboundedOperator.IsSelfAdjoint) :
    SpectralMeasure H_tb.toUnboundedOperator hsa where
  pvm := finiteDimPVM H_tb.matrix_isHermitian
  represents := tbHamiltonian_representsC H_tb

/-- The eigenspace projection on a set containing some eigenvalue is nonzero.
    If λᵢ ∈ S for some i, then E(S)(vᵢ) = vᵢ ≠ 0. -/
private lemma eigenspaceProjection_ne_zero_of_mem {A : Matrix n n ℂ}
    (hA : A.IsHermitian) (S : Set ℝ) (i : n) (hi : hA.eigenvalues i ∈ S) :
    eigenspaceProjection hA S ≠ OrthogonalProjection.zero := by
  -- If E(S) = 0 as an OrthogonalProjection, then its CLM is also 0.
  intro h
  -- Extract CLM equality from the structure equality
  have hclm : (eigenspaceProjection hA S).toClm = 0 := by
    rw [h]; rfl
  -- Apply the CLM to eigenvector vᵢ
  set v := hA.eigenvectorBasis i
  have hv : eigenspaceProjectionCLM hA S v = 0 :=
    congr_arg (· v) hclm
  -- But eigenspaceProjectionCLM hA S v includes the term rankOne ℂ vᵢ vᵢ vᵢ
  -- which equals vᵢ (since vᵢ is a unit vector in an ONB).
  -- The sum Σⱼ [if λⱼ ∈ S then ⟨vⱼ, vᵢ⟩•vⱼ else 0] has term i giving
  -- ⟨vᵢ, vᵢ⟩•vᵢ = 1•vᵢ = vᵢ, and all other terms are 0 by orthogonality.
  -- So eigenspaceProjectionCLM hA S vᵢ = vᵢ ≠ 0.
  -- Show eigenspaceProjectionCLM hA S v = v, contradicting hv : ... = 0 and v ≠ 0.
  have hon := hA.eigenvectorBasis.orthonormal
  -- Compute eigenspaceProjectionCLM hA S v
  have heval : eigenspaceProjectionCLM hA S v = v := by
    simp only [eigenspaceProjectionCLM, ContinuousLinearMap.sum_apply, v]
    -- Σ_j (if cond_j then rankOne v_j v_j v_i else 0) = v_i
    -- Push function application through ite, apply rankOne
    simp_rw [show ∀ (j : n),
      ((if (Classical.dec (hA.eigenvalues j ∈ S)).decide
        then rankOne ℂ (hA.eigenvectorBasis j) (hA.eigenvectorBasis j)
        else 0 : EuclideanSpace ℂ n →L[ℂ] EuclideanSpace ℂ n)
        (hA.eigenvectorBasis i)) =
      if (Classical.dec (hA.eigenvalues j ∈ S)).decide
        then @inner ℂ _ _ (hA.eigenvectorBasis j) (hA.eigenvectorBasis i) •
             hA.eigenvectorBasis j
        else 0 from fun j => by split_ifs <;> simp [rankOne_apply]]
    -- Use orthonormality: ⟨v_j, v_i⟩ = δ_{ji}
    have hort : ∀ j, @inner ℂ _ _ (hA.eigenvectorBasis j) (hA.eigenvectorBasis i) =
        if j = i then 1 else 0 :=
      fun j => (orthonormal_iff_ite.mp hon) j i
    simp_rw [hort, ite_smul, one_smul, zero_smul]
    -- Σ_j (if cond_j then (if j = i then v_j else 0) else 0) = v_i
    -- Only j = i contributes, and cond_i holds by hypothesis hi
    conv_lhs =>
      arg 2; ext j
      rw [show (if (Classical.dec (hA.eigenvalues j ∈ S)).decide
        then (if j = i then hA.eigenvectorBasis j else 0)
        else 0) =
        if j = i ∧ (Classical.dec (hA.eigenvalues j ∈ S)).decide
        then hA.eigenvectorBasis j else 0
        from by split_ifs <;> simp_all]
    rw [show (∑ j : n, if j = i ∧ (Classical.dec (hA.eigenvalues j ∈ S)).decide
        then hA.eigenvectorBasis j else 0) =
        hA.eigenvectorBasis i from by
      rw [← Finset.sum_filter]
      have hfilt : Finset.filter
          (fun j => j = i ∧ (Classical.dec (hA.eigenvalues j ∈ S)).decide) Finset.univ = {i} := by
        ext j; simp only [Finset.mem_filter, Finset.mem_univ, true_and, Finset.mem_singleton]
        constructor
        · rintro ⟨rfl, _⟩; rfl
        · intro heq; subst heq
          exact ⟨rfl, by simp [hi]⟩
      rw [hfilt, Finset.sum_singleton]]
  -- Now: hv says eigenspaceProjectionCLM hA S v = 0, but heval says it = v
  rw [heval] at hv
  -- v = 0 contradicts v being in an orthonormal basis
  exact hon.ne_zero i hv

end FiniteDimPVM

/-! ## SSH(N=1) eigenvalue analysis

For the 2-site SSH model with t2=0, the matrix is [[0, t], [t, 0]].
Its trace is 0 and determinant is -t², so the eigenvalues are ±t.
We derive this from Mathlib's `trace_eq_sum_eigenvalues` and
`det_eq_prod_eigenvalues` for Hermitian matrices. -/

/-- The SSH(N=1, t2=0) Hamiltonian matrix. -/
private def ssh1Matrix (t : ℝ) : Matrix (Fin 2) (Fin 2) ℂ := (sshModel 1 t 0).toMatrix

set_option maxHeartbeats 400000 in
-- simp on sshModel/toMatrix needs extra heartbeats for unfolding nested definitions
/-- The trace of the 2-site SSH matrix is 0 (diagonal entries are zero). -/
private lemma ssh1Matrix_trace (t : ℝ) : Matrix.trace (ssh1Matrix t) = 0 := by
  rw [ssh1Matrix, Matrix.trace_fin_two]
  simp [sshModel, TightBindingHamiltonian.toMatrix, Matrix.of_apply]

set_option maxHeartbeats 400000 in
-- simp on sshModel/toMatrix needs extra heartbeats for unfolding nested definitions
/-- The determinant of the 2-site SSH matrix is -t² (off-diagonal product). -/
private lemma ssh1Matrix_det (t : ℝ) : Matrix.det (ssh1Matrix t) = -((t : ℂ)) ^ 2 := by
  rw [ssh1Matrix, Matrix.det_fin_two]
  simp [sshModel, TightBindingHamiltonian.toMatrix, Matrix.of_apply]
  ring

/-- The 2-site SSH matrix is Hermitian (real symmetric). -/
private def ssh1Herm (t : ℝ) : (ssh1Matrix t).IsHermitian :=
  (sshModel 1 t 0).matrix_isHermitian

set_option maxHeartbeats 800000 in
-- trace_eq_sum_eigenvalues + Complex.ofReal_injective need extra heartbeats
/-- The eigenvalues of the 2-site SSH matrix sum to 0 (from trace = 0). -/
private lemma ssh1_eigenvalues_sum_real (t : ℝ) :
    (ssh1Herm t).eigenvalues 0 + (ssh1Herm t).eigenvalues 1 = 0 := by
  set hA := ssh1Herm t
  have htrace := hA.trace_eq_sum_eigenvalues
  rw [ssh1Matrix_trace, Fin.sum_univ_two] at htrace
  exact Complex.ofReal_injective (by rw [Complex.ofReal_add]; exact htrace.symm)

set_option maxHeartbeats 800000 in
-- det_eq_prod_eigenvalues + Complex.ofReal_injective need extra heartbeats
/-- The eigenvalue product is -t² (from det = -t²). -/
private lemma ssh1_eigenvalues_prod_real (t : ℝ) :
    (ssh1Herm t).eigenvalues 0 * (ssh1Herm t).eigenvalues 1 = -(t ^ 2) := by
  set hA := ssh1Herm t
  have hdet := hA.det_eq_prod_eigenvalues
  rw [ssh1Matrix_det, Fin.prod_univ_two] at hdet
  exact Complex.ofReal_injective
    (by rw [Complex.ofReal_mul, Complex.ofReal_neg, Complex.ofReal_pow]; exact hdet.symm)

set_option maxHeartbeats 800000 in
-- eigenvalue characterization via sum/product needs extra heartbeats
/-- Each eigenvalue of the 2-site SSH matrix satisfies λ² = t². -/
private lemma ssh1_eigenvalue_sq (t : ℝ) (i : Fin 2) :
    (ssh1Herm t).eigenvalues i ^ 2 = t ^ 2 := by
  set hA := ssh1Herm t
  have hsum := ssh1_eigenvalues_sum_real t
  have hprod := ssh1_eigenvalues_prod_real t
  have hrel : hA.eigenvalues 1 = -hA.eigenvalues 0 := by linarith
  have hev0_sq : hA.eigenvalues 0 ^ 2 = t ^ 2 := by
    have : hA.eigenvalues 0 * (-hA.eigenvalues 0) = -(t ^ 2) := by rw [← hrel]; exact hprod
    nlinarith
  have hev1_sq : hA.eigenvalues 1 ^ 2 = t ^ 2 := by rw [hrel]; ring_nf; exact hev0_sq
  match i with
  | ⟨0, _⟩ => exact hev0_sq
  | ⟨1, _⟩ => exact hev1_sq

set_option maxHeartbeats 800000 in
-- eigenvalue gap exclusion needs extra heartbeats for ssh1_eigenvalue_sq
/-- No eigenvalue of the 2-site SSH matrix lies in (0, t) when t > 0.
    Proof: if λ ∈ (0, t) then λ² < t², contradicting λ² = t². -/
private lemma ssh1_eigenvalue_not_in_Ioo (t : ℝ) (_ht : 0 < t) (i : Fin 2) :
    (ssh1Herm t).eigenvalues i ∉ Set.Ioo 0 t := by
  intro ⟨hpos, hlt⟩
  have hsq := ssh1_eigenvalue_sq t i
  have : (ssh1Herm t).eigenvalues i ^ 2 < t ^ 2 := sq_lt_sq' (by linarith) hlt
  linarith

set_option maxHeartbeats 800000 in
-- eigenvalue existence in upper band needs extra heartbeats for ssh1_eigenvalue_sq
/-- Some eigenvalue of the 2-site SSH matrix is ≥ t when t > 0.
    Since eigenvalues are ±t (from λ² = t² and sum = 0), one of them equals t. -/
private lemma ssh1_eigenvalue_ge_t (t : ℝ) (_ht : 0 < t) :
    ∃ i : Fin 2, (ssh1Herm t).eigenvalues i ≥ t := by
  set hA := ssh1Herm t
  have hsq0 := ssh1_eigenvalue_sq t 0
  have hsum := ssh1_eigenvalues_sum_real t
  have h0 : hA.eigenvalues 0 = t ∨ hA.eigenvalues 0 = -t :=
    sq_eq_sq_iff_eq_or_eq_neg.mp hsq0
  cases h0 with
  | inl h => exact ⟨0, le_of_eq h.symm⟩
  | inr h =>
    have hrel : hA.eigenvalues 1 = -hA.eigenvalues 0 := by linarith
    exact ⟨1, by rw [hrel, h, neg_neg]⟩

/-! ## General SSH band gap infrastructure

Helper lemmas for the general SSH band gap theorem. The approach uses:
1. SSH matrix is nonzero when N ≥ 2, t1 ≠ t2
2. Nonzero Hermitian matrix has nonzero eigenvalue (spectral theorem)
3. Trace = 0 + nonzero eigenvalue → positive eigenvalue exists
4. Take Δ = min positive eigenvalue as the band gap -/

/-- The SSH matrix entry at position (0,1) is t1 for N ≥ 2. -/
private lemma ssh_entry_01 (N : ℕ) (t1 t2 : ℝ) (_hN : 1 < N) :
    (sshModel N t1 t2).toMatrix ⟨0, by omega⟩ ⟨1, by omega⟩ = (t1 : ℂ) := by
  simp [sshModel, TightBindingHamiltonian.toMatrix, Matrix.of_apply]

/-- The SSH matrix entry at position (1,2) is t2 for N ≥ 2. -/
private lemma ssh_entry_12 (N : ℕ) (t1 t2 : ℝ) (_hN : 1 < N) :
    (sshModel N t1 t2).toMatrix ⟨1, by omega⟩ ⟨2, by omega⟩ = (t2 : ℂ) := by
  simp [sshModel, TightBindingHamiltonian.toMatrix, Matrix.of_apply]

/-- The SSH matrix is nonzero when N ≥ 2 and t1 ≠ t2.
    For N ≥ 2, the chain has both t1 bonds (0→1) and t2 bonds (1→2).
    Since t1 ≠ t2, at least one is nonzero, making the matrix nonzero. -/
private lemma ssh_matrix_ne_zero (N : ℕ) (t1 t2 : ℝ)
    (hN : 1 < N) (hne : t1 ≠ t2) :
    (sshModel N t1 t2).toMatrix ≠ 0 := by
  intro h0
  have h01 : (sshModel N t1 t2).toMatrix ⟨0, by omega⟩ ⟨1, by omega⟩ = 0 := by
    rw [h0]; simp
  have h12 : (sshModel N t1 t2).toMatrix ⟨1, by omega⟩ ⟨2, by omega⟩ = 0 := by
    rw [h0]; simp
  rw [ssh_entry_01 N t1 t2 hN] at h01
  rw [ssh_entry_12 N t1 t2 hN] at h12
  exact hne (by
    rw [Complex.ofReal_eq_zero.mp h01, Complex.ofReal_eq_zero.mp h12])

set_option maxHeartbeats 800000 in
-- spectral_theorem unfolding + map_zero simp need extra heartbeats
/-- A nonzero Hermitian matrix has at least one nonzero eigenvalue.
    By the spectral theorem A = U diag(λ) U^*, if all λ_i = 0 then A = 0. -/
private lemma hermitian_ne_zero_has_nonzero_eigenvalue
    {m : Type*} [Fintype m] [DecidableEq m]
    {A : Matrix m m ℂ} (hA : A.IsHermitian) (hne : A ≠ 0) :
    ∃ i : m, hA.eigenvalues i ≠ 0 := by
  by_contra h; push_neg at h; apply hne
  have hdiag : (RCLike.ofReal ∘ hA.eigenvalues : m → ℂ) = 0 := by
    ext i; simp [Function.comp, h i]
  rw [hA.spectral_theorem, hdiag]; simp [map_zero]

/-- If a finite sum of reals equals 0 and some element is nonzero,
    then some element is positive. (Pigeonhole on signs.) -/
private lemma exists_pos_of_sum_zero_ne_zero
    {m : Type*} [Fintype m]
    (f : m → ℝ) (hsum : ∑ i, f i = 0) (i : m) (hi : f i ≠ 0) :
    ∃ j : m, f j > 0 := by
  classical
  by_contra h; push_neg at h
  have hall : ∀ j, f j = 0 := by
    intro j
    have hsplit : (∑ k, f k) =
        f j + ∑ k ∈ Finset.univ.erase j, f k := by
      rw [← Finset.add_sum_erase Finset.univ f (Finset.mem_univ j)]
    rw [hsum] at hsplit
    have hrest : ∑ k ∈ Finset.univ.erase j, f k ≤ 0 :=
      Finset.sum_nonpos (fun k _ => h k)
    have hle := h j
    linarith
  exact hi (hall i)

/-- The set of indices with positive eigenvalues for a Hermitian matrix. -/
private def posEigenvalueIndices
    {m : Type*} [Fintype m] [DecidableEq m]
    {A : Matrix m m ℂ} (hA : A.IsHermitian) : Finset m :=
  Finset.univ.filter (fun i => 0 < hA.eigenvalues i)

/-- The minimum positive eigenvalue of a Hermitian matrix. -/
private def minPosEigenvalue
    {m : Type*} [Fintype m] [DecidableEq m]
    {A : Matrix m m ℂ} (hA : A.IsHermitian)
    (hpos : (posEigenvalueIndices hA).Nonempty) : ℝ :=
  (posEigenvalueIndices hA).inf' hpos
    (fun i => hA.eigenvalues i)

/-- The minimum positive eigenvalue is positive. -/
private lemma minPosEigenvalue_pos
    {m : Type*} [Fintype m] [DecidableEq m]
    {A : Matrix m m ℂ} (hA : A.IsHermitian)
    (hpos : (posEigenvalueIndices hA).Nonempty) :
    0 < minPosEigenvalue hA hpos := by
  unfold minPosEigenvalue
  obtain ⟨j, hj_mem, hj_eq⟩ :=
    Finset.exists_mem_eq_inf' hpos (fun i => hA.eigenvalues i)
  rw [hj_eq]
  exact (Finset.mem_filter.mp hj_mem).2

/-- No eigenvalue lies in the open interval (0, minPosEigenvalue).
    By definition, minPosEigenvalue ≤ every positive eigenvalue. -/
private lemma no_eigenvalue_in_gap
    {m : Type*} [Fintype m] [DecidableEq m]
    {A : Matrix m m ℂ} (hA : A.IsHermitian)
    (hpos : (posEigenvalueIndices hA).Nonempty) (i : m) :
    hA.eigenvalues i ∉ Set.Ioo 0 (minPosEigenvalue hA hpos) := by
  intro ⟨h0, hlt⟩
  have hmem : i ∈ posEigenvalueIndices hA :=
    Finset.mem_filter.mpr ⟨Finset.mem_univ _, h0⟩
  exact not_le.mpr hlt (Finset.inf'_le _ hmem)

/-- Some eigenvalue is ≥ minPosEigenvalue (the minimum itself). -/
private lemma exists_eigenvalue_ge_min
    {m : Type*} [Fintype m] [DecidableEq m]
    {A : Matrix m m ℂ} (hA : A.IsHermitian)
    (hpos : (posEigenvalueIndices hA).Nonempty) :
    ∃ i : m, hA.eigenvalues i ∈ Set.Ici (minPosEigenvalue hA hpos) :=
  by
  obtain ⟨i, hi⟩ := hpos
  exact ⟨i, Set.mem_Ici.mpr (Finset.inf'_le _ hi)⟩

set_option maxHeartbeats 800000 in
-- trace_eq_sum_eigenvalues + SSH toMatrix simp need extra heartbeats
/-- The sum of eigenvalues of the SSH matrix is 0 (trace = 0). -/
private lemma ssh_eigenvalues_sum_zero_ℂ (N : ℕ) (t1 t2 : ℝ) :
    ∑ i : Fin (2 * N),
      ((sshModel N t1 t2).matrix_isHermitian.eigenvalues i : ℂ) = 0 :=
  by
  set hA := (sshModel N t1 t2).matrix_isHermitian
  have h1 := hA.trace_eq_sum_eigenvalues
  have h2 : Matrix.trace (sshModel N t1 t2).toMatrix = 0 := by
    simp [sshModel, TightBindingHamiltonian.toMatrix, Matrix.trace,
          Matrix.diag, Matrix.of_apply]
  rw [h2] at h1; exact h1.symm

/-- The sum of eigenvalues of the SSH matrix is 0 (real version). -/
private lemma ssh_eigenvalues_sum_zero (N : ℕ) (t1 t2 : ℝ) :
    ∑ i : Fin (2 * N),
      (sshModel N t1 t2).matrix_isHermitian.eigenvalues i = 0 := by
  have h := ssh_eigenvalues_sum_zero_ℂ N t1 t2
  exact_mod_cast h

/-- A band gap is a spectral gap of the crystal Hamiltonian.

This is not an analogy. It is not a metaphor. It is literally the
same `HasMassGap` predicate applied to a different operator.

- In QFT: T = the quantum Yang-Mills Hamiltonian, Delta ~ 200 MeV
- In QCD: T = the QCD Hamiltonian, Delta ~ 200 MeV
- In a crystal: T = the crystal Hamiltonian, Delta ~ 1 eV (silicon)
- For a free field: T = the free Hamiltonian, Delta = particle mass m

All four are `HasMassGap T hsa E Delta` with `Delta > 0`.

-- gemini-suggest: Formalize the density of states (DOS) rho(E) = sum_n integral dk delta(E - En(k))
-- and prove that a band gap corresponds to a region where rho(E) = 0.
-- STATUS: DEFERRED — DOS is useful but not on critical path.
-/
abbrev HasBandGap {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H] (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) (Δ : ℝ) : Prop :=
  HasMassGap T hsa E Δ

/-- The SSH model has a band gap when t1 ≠ t2, for chains with N ≥ 2 unit cells.

The Su-Schrieffer-Heeger model is the simplest system with a
topologically protected band gap. The gap closes only when t1 = t2
(the critical point), which is a quantum phase transition.

N ≥ 2 is required because the open-chain SSH model with N = 1 has only a single
t1 bond (no t2 bond exists), making the Hamiltonian independent of t2. With N = 1
and t1 = 0, the matrix is zero despite t1 ≠ t2, so no gap exists. For N ≥ 2,
both bond types are present and t1 ≠ t2 ensures a nonzero Hamiltonian with
trace 0, guaranteeing both positive and negative eigenvalues and hence a gap.

The gap Δ is existentially quantified rather than specified as 2|t1-t2| because
the minimum positive eigenvalue of the open-chain SSH Hamiltonian depends on N
and boundary effects. For large N with periodic BC, the gap approaches |t1-t2|.
For the open chain, the exact formula is more complex. -/
theorem ssh_has_band_gap (N : ℕ) (t1 t2 : ℝ)
    (_hN : 1 < N) (_hne : t1 ≠ t2)
    [Fact (0 < 2 * N)] :
    let H := (sshModel N t1 t2).toUnboundedOperator
    ∃ (hsa : H.IsSelfAdjoint),
    ∃ (E : SpectralMeasure H hsa),
    ∃ (Δ : ℝ),
    HasBandGap H hsa E Δ := by
  -- The SSH Hamiltonian is a Hermitian matrix, hence self-adjoint as an
  -- unbounded operator with domain = top (proved in TightBinding.lean).
  set H_ssh := sshModel N t1 t2
  set H_op := H_ssh.toUnboundedOperator
  have hsa : H_op.IsSelfAdjoint := H_ssh.isSelfAdjoint
  -- Construct the spectral measure from eigenvector decomposition
  set E := tbSpectralMeasure H_ssh hsa
  refine ⟨hsa, E, ?_⟩
  -- Step 1: SSH matrix is nonzero (N ≥ 2 ensures both bond types)
  have hne_mat := ssh_matrix_ne_zero N t1 t2 _hN _hne
  -- Step 2: Some eigenvalue is nonzero (spectral theorem)
  set hA := H_ssh.matrix_isHermitian
  obtain ⟨i, hi⟩ := hermitian_ne_zero_has_nonzero_eigenvalue hA hne_mat
  -- Step 3: Some eigenvalue is positive (trace = 0 + nonzero eigenvalue)
  have hsum := ssh_eigenvalues_sum_zero N t1 t2
  obtain ⟨j, hj⟩ := exists_pos_of_sum_zero_ne_zero hA.eigenvalues hsum i hi
  -- Step 4: posEigenvalueIndices is nonempty
  have hpos_ne : (posEigenvalueIndices hA).Nonempty :=
    ⟨j, Finset.mem_filter.mpr ⟨Finset.mem_univ _, hj⟩⟩
  -- Step 5: Take Δ = min positive eigenvalue
  refine ⟨minPosEigenvalue hA hpos_ne, ?_⟩
  -- HasMassGap: 0 < Δ, E((0,Δ)) = 0, E([Δ,∞)) ≠ 0
  refine ⟨minPosEigenvalue_pos hA hpos_ne, ?_, ?_⟩
  · -- No eigenvalue in (0, Δ) by minimality
    intro S hS
    apply eigenspaceProjection_eq_zero_of_disjoint
    intro k hk
    exact no_eigenvalue_in_gap hA hpos_ne k (hS hk)
  · -- Some eigenvalue ≥ Δ (the minimum positive eigenvalue itself)
    obtain ⟨k, hk⟩ := exists_eigenvalue_ge_min hA hpos_ne
    exact eigenspaceProjection_ne_zero_of_mem _ _ k hk

/-- Silicon parameters for the tight-binding model.
sp3 hybridisation with nearest-neighbour hopping. -/
structure SiliconParams where
  /-- Nearest-neighbour hopping integral (~1.6 eV) -/
  hopping : ℝ
  /-- On-site energy difference between s and p orbitals -/
  orbitalSplitting : ℝ
  /-- Hopping is positive -/
  hopping_pos : 0 < hopping

/-- A tight-binding Hamiltonian with silicon-motivated parameters has a band gap.

**Witness depth (read before citing).** The statement is a bare
existential and the witness is `sshModel 1 params.hopping 0` — a generic
2-site chain whose gap equals the hopping parameter. No diamond-lattice
geometry, no sp3 hybridisation, and no 1.1 eV value is formalized;
`SiliconParams.orbitalSplitting` is not used by the proof. What is
genuinely proved: *some* tight-binding Hamiltonian built from the given
positive hopping has a spectral gap in the `HasBandGap = HasMassGap`
sense. The silicon framing is the physical motivation only.

*Physics context (not proved content):* with standard sp3 parameters,
the tight-binding model for silicon's actual diamond lattice produces a
band gap of approximately 1.1 eV between the valence and conduction
bands — the gap that makes transistors possible. Formalizing that model
(8 orbitals per 2-atom basis on the diamond lattice) is an open target;
the theorem name is kept for reference stability across papers and
milestone docs. -/
theorem silicon_has_band_gap (params : SiliconParams) :
    -- There exists a tight-binding Hamiltonian for silicon with a band gap
    ∃ (N : ℕ),
    ∃ (_ : Fact (0 < N)),
    ∃ (H_si : TightBindingHamiltonian N),
    let H := H_si.toUnboundedOperator
    ∃ (hsa : H.IsSelfAdjoint),
    ∃ (E : SpectralMeasure H hsa),
    ∃ (Δ : ℝ),
    HasBandGap H hsa E Δ := by
  -- We construct a minimal 2-site tight-binding model with hopping t = params.hopping.
  -- The matrix [[0, t], [t, 0]] has eigenvalues ±t, giving a gap of t > 0.
  -- This uses the SSH model with N=1 as a concrete witness.
  have hfact : Fact (0 < 2 * 1) := ⟨by omega⟩
  refine ⟨2 * 1, hfact, sshModel 1 params.hopping 0, ?_⟩
  -- The SSH model with t2=0 gives a chain with hopping t1 on every other bond.
  -- For N=1 (2 sites), the matrix is [[0, t1], [t1, 0]] with eigenvalues ±t1.
  set H_si := sshModel 1 params.hopping 0
  set H_op := @TightBindingHamiltonian.toUnboundedOperator (2 * 1) H_si hfact
  -- Self-adjointness from the TightBinding module
  have hsa : H_op.IsSelfAdjoint := @TightBindingHamiltonian.isSelfAdjoint (2 * 1) H_si hfact
  -- Construct spectral measure from the finite-dim PVM
  set E := @tbSpectralMeasure (2 * 1) H_si hfact hsa
  refine ⟨hsa, E, params.hopping, ?_⟩
  -- HasMassGap: 0 < Δ, E((0,Δ)) = 0, E([Δ,∞)) ≠ 0
  -- For the 2-site model, eigenvalues are ±params.hopping.
  -- Gap = params.hopping > 0, no eigenvalue in (0, params.hopping),
  -- and eigenvalue params.hopping ∈ [params.hopping, ∞).
  refine ⟨params.hopping_pos, ?_, ?_⟩
  · -- E(S) = 0 for any S ⊆ (0, params.hopping)
    -- No eigenvalue of the 2-site Hamiltonian lies in (0, params.hopping).
    -- The eigenvalues are ±params.hopping (from ssh1_eigenvalue_sq),
    -- so there is nothing in the open interval (0, params.hopping).
    intro S hS
    apply eigenspaceProjection_eq_zero_of_disjoint
    intro i hi
    exact ssh1_eigenvalue_not_in_Ioo params.hopping params.hopping_pos i (hS hi)
  · -- E([Δ, ∞)) ≠ 0
    -- Some eigenvalue is ≥ params.hopping (one of ±t equals t ≥ t).
    obtain ⟨i, hi⟩ := ssh1_eigenvalue_ge_t params.hopping params.hopping_pos
    exact eigenspaceProjection_ne_zero_of_mem _ _ i (Set.mem_Ici.mpr hi)

/- The band gap of any gapped crystal Hamiltonian is detected by the
   ItFromBit gap detector, via the HasMassGap -> FiniteSpectrumHasGap
   bridge.

   This connects transistor physics to computation theory: the band gap
   (a physical "it") is equivalent to a BF program's output (a "bit").

   We expose this as an `example` rather than a `theorem` because
   `HasBandGap` is definitionally `HasMassGap` (it_from_bit_bridge takes
   the latter directly), so the specialization is pure forwarding with
   zero computational content. Keeping it as an example preserves the
   narrative bridge without inflating the "done" theorem count (the
   tautology audit correctly flagged the prior `theorem` form, session
   242). Callers should invoke `it_from_bit_bridge` directly. -/
example
    {H_space : Type*} [NormedAddCommGroup H_space]
    [InnerProductSpace ℂ H_space] [CompleteSpace H_space]
    (H_crystal : UnboundedOperator H_space)
    (hsa : H_crystal.IsSelfAdjoint)
    (E : SpectralMeasure H_crystal hsa)
    (Δ : ℝ)
    (hgap : HasBandGap H_crystal hsa E Δ)
    (spec : FiniteSpectrum)
    (hembed : FiniteSpectrumEmbedsInSpectrum spec H_crystal)
    (h0 : (0 : Nat) ∈ spec)
    (hexcited : ∃ e ∈ spec, 2 ≤ e)
    (hΔ_large : 1 < Δ)
    (hE_support : SpectralMeasureSupportsSpectrum E) :
    ∃ (Δ_fin : ℕ), FiniteSpectrumHasGap spec Δ_fin :=
  it_from_bit_bridge H_crystal hsa E spec hembed Δ hgap h0 hexcited hΔ_large hE_support

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry eigenspaceProjection
assert_no_sorry eigenspaceProjection_ne_zero_of_mem
assert_no_sorry finiteDimPVM
assert_no_sorry silicon_has_band_gap
assert_no_sorry ssh_has_band_gap
end PhysProof
-- ============================================================
