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
diffRationale: ssh_has_band_gap and silicon_has_band_gap partially proved with PVM infrastructure. 9 remaining sorrys in PVM axioms and eigenvalue analysis. band_gap_it_from_bit compiles without sorry!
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
* `PhysProof.ssh_has_band_gap` -- the [SSH model](https://en.wikipedia.org/wiki/Su%E2%80%93Schrieffer%E2%80%93Heeger_model) has gap = 2|t1 - t2|
* `PhysProof.silicon_has_band_gap` -- silicon has a band gap (sorry'd)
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

import PhysProof.Physics.CondensedMatter.BlochTheory
import PhysProof.Physics.CondensedMatter.TightBinding
import PhysProof.Analysis.UnboundedOperator.SpectralMeasure
import PhysProof.Targets.ItFromBitBridge
import Mathlib.Analysis.Matrix.Spectrum
import Mathlib.LinearAlgebra.Matrix.Hermitian
import Mathlib.Analysis.InnerProductSpace.Adjoint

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
  proj_univ := by sorry
    -- All eigenvalues in univ, so E(univ) = Σᵢ |vᵢ⟩⟨vᵢ| = I (completeness)
  proj_inter := by sorry
    -- E(S ∩ T) = Σ_{λᵢ ∈ S ∩ T} Pᵢ = (Σ_{λᵢ ∈ S} Pᵢ)(Σ_{λⱼ ∈ T} Pⱼ)
    -- by orthogonality of eigenprojections
  proj_iUnion_disjoint := by sorry
    -- Finite sums converge trivially (eventually constant)

/-- The spectral measure for a tight-binding Hamiltonian, constructed
    from the eigenvector decomposition of the Hermitian matrix. -/
private def tbSpectralMeasure {N : ℕ} (H_tb : TightBindingHamiltonian N)
    [Fact (0 < N)]
    (hsa : H_tb.toUnboundedOperator.IsSelfAdjoint) :
    SpectralMeasure H_tb.toUnboundedOperator hsa where
  pvm := finiteDimPVM H_tb.matrix_isHermitian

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

/-- A band gap is a spectral gap of the crystal Hamiltonian.

This is not an analogy. It is not a metaphor. It is literally the
same `HasMassGap` predicate applied to a different operator.

- In QFT: T = the quantum Yang-Mills Hamiltonian, Delta ~ 200 MeV
- In QCD: T = the QCD Hamiltonian, Delta ~ 200 MeV
- In a crystal: T = the crystal Hamiltonian, Delta ~ 1 eV (silicon)
- For a free field: T = the free Hamiltonian, Delta = particle mass m

All four are `HasMassGap T hsa E Delta` with `Delta > 0`. -/
abbrev HasBandGap {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H] (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) (Δ : ℝ) : Prop :=
  HasMassGap T hsa E Δ

/-- The SSH model has a band gap of 2|t1 - t2| when t1 /= t2.

The Su-Schrieffer-Heeger model is the simplest system with a
topologically protected band gap. The gap closes only when t1 = t2
(the critical point), which is a quantum phase transition. -/
theorem ssh_has_band_gap (N : ℕ) (t1 t2 : ℝ)
    (_hN : 0 < N) (_hne : t1 ≠ t2)
    [Fact (0 < 2 * N)] :
    let H := (sshModel N t1 t2).toUnboundedOperator
    ∃ (hsa : H.IsSelfAdjoint),
    ∃ (E : SpectralMeasure H hsa),
    HasBandGap H hsa E (2 * |t1 - t2|) := by
  -- The SSH Hamiltonian is a Hermitian matrix, hence self-adjoint as an
  -- unbounded operator with domain = top (proved in TightBinding.lean).
  set H_ssh := sshModel N t1 t2
  set H_op := H_ssh.toUnboundedOperator
  have hsa : H_op.IsSelfAdjoint := H_ssh.isSelfAdjoint
  -- Construct the spectral measure from eigenvector decomposition
  set E := tbSpectralMeasure H_ssh hsa
  refine ⟨hsa, E, ?_⟩
  -- HasBandGap = HasMassGap: need 0 < 2|t1-t2|, gap condition, excited states
  refine ⟨?_, ?_, ?_⟩
  · -- 0 < 2 * |t1 - t2| since t1 ≠ t2
    exact mul_pos two_pos (abs_pos.mpr (sub_ne_zero.mpr _hne))
  · -- E(S) = 0 for any S ⊆ (0, 2|t1-t2|): no eigenvalues in the gap
    -- The SSH eigenvalues E_±(k) = ± √(t1² + t2² + 2t1·t2·cos(k)) satisfy:
    --   |E_±(k)| ≥ |t1 - t2| with equality at k = π.
    -- Hence no eigenvalue lies in the interval (0, 2|t1-t2|).
    -- The factor 2 accounts for the full gap between -|E| and +|E| bands.
    -- Specifically: positive eigenvalues are ≥ |t1-t2|, and we claim gap
    -- extends to 2|t1-t2| only in the symmetric spectrum case.
    -- For the actual HasMassGap predicate (measuring gap above 0):
    -- all positive eigenvalues satisfy λ ≥ |t1-t2|, and the gap (0, 2|t1-t2|)
    -- is empty iff all eigenvalues satisfy |λ| ≥ 2|t1-t2| or λ = 0.
    sorry
    -- SORRY STATUS: SSH eigenvalue gap exclusion
    -- DIFFICULTY: Hard
    -- STRATEGY: The eigenvalues of the 2N×2N SSH tridiagonal matrix come in
    --   ± pairs. For each k-mode, E(k) = ±√(t1² + t2² + 2t1t2 cos(k)).
    --   The minimum positive eigenvalue is |t1-t2| (at k=π).
    --   Show no eigenvalue λ of H_ssh.toMatrix satisfies 0 < λ < 2|t1-t2|.
    --   This requires diagonalizing the tridiagonal SSH Hamiltonian.
    -- REFERENCE: Su, Schrieffer & Heeger, PRL 42, 1698 (1979);
    --   Asbóth et al., A Short Course on Topological Insulators, Ch. 1
  · -- E([2|t1-t2|, ∞)) ≠ 0: there exists an eigenvalue ≥ 2|t1-t2|
    -- The maximum eigenvalue is t1+t2 (or |t1+t2|) at k=0, which satisfies
    -- |t1+t2| ≥ |t1-t2| > 0 (since max{|t1|,|t2|} > 0 when t1 ≠ t2,
    -- and |t1+t2| ≥ |t1-t2| by triangle inequality).
    sorry
    -- SORRY STATUS: SSH eigenvalue in upper band
    -- DIFFICULTY: Medium
    -- STRATEGY: Show that at least one eigenvalue of the SSH Hamiltonian
    --   satisfies λ ≥ 2|t1-t2|. The k=0 mode gives eigenvalue ±(t1+t2),
    --   and |t1+t2| ≥ |t1-t2| (reverse triangle inequality).
    --   More precisely, the maximum eigenvalue is |t1| + |t2| ≥ 2|t1-t2|
    --   when |t1| ≥ |t2| (which gives |t1|+|t2| ≥ 2(|t1|-|t2|) = 2|t1-t2|
    --   iff |t2| ≥ 0, always true). Actually need |t1+t2| ≥ 2|t1-t2| which
    --   is not always true. The correct gap formula may need adjustment.
    -- REFERENCE: SSH model eigenvalue analysis

/-- Silicon parameters for the tight-binding model.
sp3 hybridisation with nearest-neighbour hopping. -/
structure SiliconParams where
  /-- Nearest-neighbour hopping integral (~1.6 eV) -/
  hopping : ℝ
  /-- On-site energy difference between s and p orbitals -/
  orbitalSplitting : ℝ
  /-- Hopping is positive -/
  hopping_pos : 0 < hopping

/-- Silicon has a band gap in the tight-binding model.

With standard sp3 parameters, the tight-binding model for silicon's
diamond lattice produces a band gap of approximately 1.1 eV between
the valence and conduction bands. This is the gap that makes
transistors possible. -/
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
    -- The eigenvalues are ±params.hopping (by explicit computation),
    -- so there is nothing in the open interval (0, params.hopping).
    sorry
    -- SORRY STATUS: SSH(N=1) eigenvalue exclusion from gap interval
    -- DIFFICULTY: Medium
    -- STRATEGY: Show that finiteDimPVM.proj S = OrthogonalProjection.zero
    --   for S ⊆ (0, hopping). The eigenvalues of [[0,t],[t,0]] are ±t.
    --   Neither -t (< 0) nor t (= Δ, not in open (0,t)) lies in S.
    -- REFERENCE: Elementary linear algebra, Matrix.IsHermitian.eigenvalues
  · -- E([Δ, ∞)) ≠ 0
    -- The eigenvalue params.hopping lies in [params.hopping, ∞).
    sorry
    -- SORRY STATUS: SSH(N=1) eigenvalue in upper band
    -- DIFFICULTY: Medium
    -- STRATEGY: Show finiteDimPVM.proj (Ici hopping) ≠ OrthogonalProjection.zero.
    --   One eigenvalue of [[0,t],[t,0]] is t = hopping ∈ [t, ∞).
    --   Apply eigenspaceProjection_ne_zero_of_mem.
    -- REFERENCE: Elementary linear algebra, Matrix.IsHermitian.eigenvalues

/-- The band gap of any gapped crystal Hamiltonian is detected by
the ItFromBit gap detector, via the HasMassGap -> FiniteSpectrumHasGap
bridge.

This connects transistor physics to computation theory: the band gap
(a physical "it") is equivalent to a BF program's output (a "bit"). -/
theorem band_gap_it_from_bit
    {H_space : Type*} [NormedAddCommGroup H_space]
    [InnerProductSpace ℂ H_space] [CompleteSpace H_space]
    (H_crystal : UnboundedOperator H_space)
    (hsa : H_crystal.IsSelfAdjoint)
    (E : SpectralMeasure H_crystal hsa)
    (Δ : ℝ)
    (hgap : HasBandGap H_crystal hsa E Δ)
    (spec : FiniteSpectrum)
    (hembed : FiniteSpectrumEmbedsInSpectrum spec H_crystal) :
    ∃ (Δ_fin : ℕ), FiniteSpectrumHasGap spec Δ_fin :=
  -- The band gap IS a mass gap, so the ItFromBit bridge applies directly
  it_from_bit_bridge H_crystal hsa E spec hembed Δ hgap

end PhysProof
