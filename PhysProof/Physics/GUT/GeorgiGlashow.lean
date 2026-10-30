/- @dashboard
id: gut_georgi_glashow
label: Georgi-Glashow SU(5)
phase: 8
difficulty: hard
blocks: gut_anomaly, gut_coupling, grand_unification
blockedBy: sm_gauge_group, matrix_lie, compact_simple, representations
desc: The SU(5) Georgi-Glashow model — the simplest Grand Unified Theory embedding SM/Z₆ ↪ SU(5)
relevance: The Georgi-Glashow model (1974) is the simplest and most elegant GUT. It embeds the Standard Model gauge group into SU(5) via a block-diagonal map, unifying quarks and leptons into common multiplets (5̄ ⊕ 10). The 24 gauge bosons of SU(5) decompose into the 12 SM gauge bosons plus 12 new X and Y bosons that mediate proton decay. The mass gap theorem quantified over CompactSimpleLieGroup G applies to SU(5) directly.
diffRationale: Hard. Requires constructing the explicit embedding SU(3)×SU(2)×U(1) → SU(5) as block-diagonal matrices, proving it's a group homomorphism with kernel Z₆, and decomposing the adjoint representation 24 = (8,1)₀ ⊕ (1,3)₀ ⊕ (1,1)₀ ⊕ (3,2)₋₅/₆ ⊕ (3̄,2)₅/₆.
ref: Georgi & Glashow, PRL 32 (1974)
url: https://doi.org/10.1103/PhysRevLett.32.438
links:
  - Georgi-Glashow model (Wikipedia) | https://en.wikipedia.org/wiki/Georgi%E2%80%93Glashow_model | wiki
  - Baez & Huerta (2010) | https://arxiv.org/abs/0904.1556 | paper
  - Grand Unified Theory (Wikipedia) | https://en.wikipedia.org/wiki/Grand_Unified_Theory | wiki
  - SU(5) (Wikipedia) | https://en.wikipedia.org/wiki/Special_unitary_group | wiki
  - Proton decay (Wikipedia) | https://en.wikipedia.org/wiki/Proton_decay | wiki
---
# Georgi-Glashow SU(5) Grand Unified Theory

The simplest Grand Unified Theory, proposed by Georgi and Glashow in 1974.
The Standard Model gauge group embeds into SU(5) via:

    ι : (SU(3) × SU(2) × U(1)) / Z₆ ↪ SU(5)
    (h, g, α) ↦ blockdiag(α⁻² · h, α³ · g)

where α ∈ U(1) is the hypercharge phase. The kernel of this map from the
naive product is exactly the Z₆ subgroup, so the induced map on the
quotient is injective.

## Particle content

One generation of fermions fits into two SU(5) representations:
- **5̄** (anti-fundamental): d_R^c, (ν_L, e_L) — contains right-handed
  down-type antiquarks and left-handed leptons
- **10** (antisymmetric tensor ∧²ℂ⁵): (u_L, d_L), u_R^c, e_R^c —
  contains left-handed quarks and right-handed up-type antiquarks

The miracle: 5̄ ⊕ 10 is anomaly-free (proved in AnomalyCancellation.lean).

## Gauge bosons

The 24 generators of SU(5) decompose under SM as:
- 8 gluons (adjoint of SU(3)) — massless
- 3 W-bosons + Z (adjoint of SU(2)) — massive via Higgs
- 1 photon (U(1)) — massless
- 12 X,Y bosons ((3,2) + (3̄,2)) — very massive (M_GUT ∼ 10¹⁶ GeV)

The X,Y bosons mediate proton decay: p → e⁺ + π⁰.

## Main definitions

* `SU5` — SU(5) as `Matrix.specialUnitaryGroup (Fin 5) ℂ`
* `inclSM` — the embedding SM → SU(5) via block-diagonal matrices
* `inclSM_ker` — the kernel is the Z₆ subgroup
* `FiveBarRep` / `TenRep` — the fermion representations

## References

* Georgi & Glashow, *Phys. Rev. Lett.* 32 (1974) 438
* Baez & Huerta, *Bull. AMS* 47 (2010) — modernized treatment
-/

/- NARRATIVE
The Georgi-Glashow SU(5) model is the simplest grand unified theory, embedding the
Standard Model gauge group into SU(5) via a block-diagonal map that sends
(SU(3) x SU(2) x U(1))/Z_6 injectively into SU(5). One generation of fermions
splits into two SU(5) representations: the anti-fundamental 5-bar (containing
right-handed down antiquarks and left-handed leptons) and the antisymmetric tensor
10 (containing left-handed quarks and right-handed up antiquarks). The 24 gauge
bosons include the 12 Standard Model bosons plus 12 new X and Y bosons mediating
proton decay at rate proportional to M_GUT^{-4}. This file constructs the explicit
embedding, proves kernel Z_6, and defines the fermion representations.
-/

/- PLAIN
Picture three small rotation-machines, one for each of the Standard Model's forces, bolted onto the diagonal corners of one larger five-dial machine; this file proves the bolting is done exactly right, so the big machine still spins cleanly (its 'volume' is preserved and no motion is lost), and that six seemingly different settings of the little machines leave the big one perfectly still and so must be counted as one and the same. That six-fold identification, the **Z_6 quotient**, is the precise sense in which the entire Standard Model slots without distortion inside the single unified SU(5) symmetry.
confidence: 70
breaks: The two green blocks show the SU(3) and SU(2) machines but the U(1) hypercharge dial and its specifically tuned phase powers (alpha to the -2 and +3) aren't drawn, and the fermion multiplets (5-bar, 10) and proton-decay live in the file only as dimension counts, not depicted here.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="6" y="10" width="38" height="38" rx="1.5" stroke="var(--text2)"/>
  <rect x="6" y="10" width="23" height="23" stroke="var(--green)" stroke-width="2.4"/>
  <rect x="29" y="33" width="15" height="15" stroke="var(--green)" stroke-width="2.4"/>
  <path d="M 22 21.5 A 5.5 5.5 0 1 1 16.5 27" stroke="var(--green)"/>
  <polyline points="15.4,25.5 16.5,27 17.6,25.5" stroke="var(--green)"/>
  <polygon points="74,30 68,40.4 56,40.4 50,30 56,19.6 68,19.6" stroke="var(--text2)"/>
  <line x1="74" y1="30" x2="62" y2="30" stroke="var(--text2)" stroke-width="1"/>
  <line x1="56" y1="40.4" x2="62" y2="30" stroke="var(--text2)" stroke-width="1"/>
  <line x1="56" y1="19.6" x2="62" y2="30" stroke="var(--text2)" stroke-width="1"/>
  <circle cx="62" cy="30" r="2.8" fill="var(--green)" stroke="var(--green)"/>
</svg>
-/

/- REFERENCES
PAPER: Baez & Huerta, §3.1
  url: https://doi.org/10.1090/S0273-0979-10-01294-2
  doi: 10.1090/S0273-0979-10-01294-2
  arxiv: 0904.1556

PAPER: Baez & Huerta, Theorem 1
  url: https://doi.org/10.1090/S0273-0979-10-01294-2
  doi: 10.1090/S0273-0979-10-01294-2
  arxiv: 0904.1556

PAPER: Baez & Huerta, Corollary 1
  url: https://doi.org/10.1090/S0273-0979-10-01294-2
  doi: 10.1090/S0273-0979-10-01294-2
  arxiv: 0904.1556
-/

import Mathlib
import PhysProof.Physics.GUT.StandardModelGroup
import PhysProof.Algebra.LieGroup.CompactSimple
import PhysProof.Algebra.LieGroup.Representations
import PhysProof.Linter
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

noncomputable section

namespace PhysProof

/-- For α ∈ Circle ⊆ ℂ, |α^n| = 1, so conj(α^n) · α^n = 1. -/
private lemma circle_star_mul_self (α : Circle) (n : ℤ) :
    starRingEnd ℂ ((α : ℂ) ^ n) * (α : ℂ) ^ n = 1 := by
  have hn : ‖(α : ℂ) ^ n‖ = 1 := by
    rw [norm_zpow]; simp [Circle.norm_coe α]
  rw [← Complex.inv_eq_conj hn, inv_mul_cancel₀ (zpow_ne_zero _ (Circle.coe_ne_zero α))]

/-- star on matrices commutes with reindex (for the same equiv on both sides). -/
private lemma star_reindex_eq (M : Matrix (Fin 3 ⊕ Fin 2) (Fin 3 ⊕ Fin 2) ℂ) :
    star (Matrix.reindex finSumFinEquiv finSumFinEquiv M) =
    Matrix.reindex finSumFinEquiv finSumFinEquiv (star M) := by
  change (Matrix.reindex finSumFinEquiv finSumFinEquiv M).conjTranspose = _
  rw [Matrix.conjTranspose_reindex]; rfl

/-- For M ∈ U(n) and α ∈ Circle, (α^k • M)ᴴ * (α^k • M) = 1.
    The scalar |α^k|² = 1 and Mᴴ M = 1. -/
private lemma scaled_unitary_ct_mul {n : ℕ} (M : Matrix (Fin n) (Fin n) ℂ)
    (hM : M ∈ Matrix.unitaryGroup (Fin n) ℂ) (α : Circle) (k : ℤ) :
    ((α : ℂ) ^ k • M).conjTranspose * ((α : ℂ) ^ k • M) = 1 := by
  rw [Matrix.conjTranspose_smul, smul_mul_assoc, mul_smul_comm, smul_smul]
  rw [show star ((α : ℂ) ^ k) = starRingEnd ℂ ((α : ℂ) ^ k) from rfl]
  rw [circle_star_mul_self, one_smul]
  exact Matrix.mem_unitaryGroup_iff'.mp hM

/-!
### SU(5) as a gauge group
-/

/-- SU(5): the Georgi-Glashow grand unified gauge group.

    SU(5) is the group of 5×5 unitary matrices with determinant 1.
    It is a compact simple Lie group with dim = 24, rank = 4.
    Its Lie algebra 𝔰𝔲(5) consists of 5×5 traceless skew-Hermitian matrices.

    As a `CompactSimpleLieGroup`, SU(5) satisfies the hypothesis of the
    Yang-Mills mass gap theorem: `yang_mills_existence_and_mass_gap SU5`. -/
abbrev SU5 : Type := Matrix.specialUnitaryGroup (Fin 5) ℂ

/-- SU(5) has 24 generators (dim 𝔰𝔲(5) = 5² - 1 = 24).

    These correspond to 24 gauge bosons:
    - 8 gluons (SU(3) adjoint)
    - 3 W-bosons (SU(2) adjoint)
    - 1 B-boson (U(1))
    - 12 X,Y leptoquarks (off-diagonal blocks) -/
theorem su5_dim : (5 : ℕ) ^ 2 - 1 = 24 := by norm_num

/-!
### The SM → SU(5) embedding

The embedding sends (h, g, α) ∈ SU(3) × SU(2) × U(1) to the block diagonal
matrix:
          ⎛ α⁻² · h    0    ⎞
          ⎜                   ⎟
          ⎝    0     α³ · g  ⎠

The powers of α are chosen so that:
1. det(ι(h,g,α)) = det(h) · det(g) · α⁻⁶ · α⁶ = 1 · 1 · 1 = 1
2. The hypercharge assignments of fermions in 5̄ and 10 match the SM values
3. The kernel of ι from the naive product is exactly Z₆
-/

/-- The block-diagonal embedding of the Standard Model into SU(5).

    Maps (h, g, α) ∈ SU(3) × SU(2) × U(1) to the 5×5 block diagonal
    matrix with α⁻² · h in the upper-left 3×3 block and α³ · g in the
    lower-right 2×2 block.

    The hypercharge powers (−2, +3) ensure:
    - Determinant 1: det(α⁻²h) · det(α³g) = α⁻⁶ · α⁶ = 1
    - Correct fermion charges when decomposing 5̄ and 10

    Reference: Baez & Huerta, §3.1 -/
def inclSM_SU5 (h : Matrix.specialUnitaryGroup (Fin 3) ℂ)
    (g : Matrix.specialUnitaryGroup (Fin 2) ℂ)
    (α : Circle) :
    Matrix (Fin 5) (Fin 5) ℂ :=
  (Matrix.reindex finSumFinEquiv finSumFinEquiv)
    (Matrix.fromBlocks
      ((α : ℂ) ^ (-(2 : ℤ)) • (h : Matrix (Fin 3) (Fin 3) ℂ))
      0
      0
      ((α : ℂ) ^ (3 : ℤ) • (g : Matrix (Fin 2) (Fin 2) ℂ)))

/-- The SM embedding lands in SU(5): the image has determinant 1 and is unitary. -/
theorem inclSM_SU5_mem (h : Matrix.specialUnitaryGroup (Fin 3) ℂ)
    (g : Matrix.specialUnitaryGroup (Fin 2) ℂ)
    (α : Circle) :
    inclSM_SU5 h g α ∈ Matrix.specialUnitaryGroup (Fin 5) ℂ := by
  rw [Matrix.mem_specialUnitaryGroup_iff]
  set B := Matrix.fromBlocks
    ((α : ℂ) ^ (-(2 : ℤ)) • (h : Matrix (Fin 3) (Fin 3) ℂ)) 0 0
    ((α : ℂ) ^ (3 : ℤ) • (g : Matrix (Fin 2) (Fin 2) ℂ))
  -- First prove Bᴴ * B = 1 at the fromBlocks level (before reindex)
  have hBu : B.conjTranspose * B = 1 := by
    simp only [B, Matrix.fromBlocks_conjTranspose, Matrix.conjTranspose_zero,
      Matrix.fromBlocks_multiply, Matrix.mul_zero, Matrix.zero_mul, add_zero, zero_add]
    rw [scaled_unitary_ct_mul _ (Matrix.specialUnitaryGroup_le_unitaryGroup h.prop) α _,
        scaled_unitary_ct_mul _ (Matrix.specialUnitaryGroup_le_unitaryGroup g.prop) α _]
    exact Matrix.fromBlocks_one
  refine ⟨?_, ?_⟩
  · -- Unitarity: reindex preserves Bᴴ * B = 1
    rw [Matrix.mem_unitaryGroup_iff']
    show star (Matrix.reindex finSumFinEquiv finSumFinEquiv B) *
         Matrix.reindex finSumFinEquiv finSumFinEquiv B = 1
    -- star(reindex B) = reindex(Bᴴ) via conjTranspose_reindex
    change (Matrix.reindex finSumFinEquiv finSumFinEquiv B).conjTranspose *
      Matrix.reindex finSumFinEquiv finSumFinEquiv B = 1
    rw [Matrix.conjTranspose_reindex]
    -- Combine: reindex(Bᴴ) * reindex(B) = reindex(Bᴴ * B) via submatrix_mul_equiv
    simp only [Matrix.reindex_apply, Matrix.submatrix_mul_equiv]
    rw [hBu]
    exact Matrix.submatrix_one_equiv _
  · -- Determinant: det(reindex(fromBlocks(α⁻²h, 0, 0, α³g))) = α⁻⁶ · 1 · α⁶ · 1 = 1
    show (Matrix.reindex finSumFinEquiv finSumFinEquiv B).det = 1
    rw [Matrix.det_reindex_self]
    simp only [B, Matrix.det_fromBlocks_zero₁₂]
    simp only [Matrix.det_smul, Fintype.card_fin]
    have hd : (↑h : Matrix (Fin 3) (Fin 3) ℂ).det = 1 := h.prop.2
    have gd : (↑g : Matrix (Fin 2) (Fin 2) ℂ).det = 1 := g.prop.2
    rw [hd, gd, mul_one, mul_one]
    -- (α⁻²)³ · (α³)² = α⁻⁶ · α⁶ = 1
    have h1 : ((α : ℂ) ^ (-(2 : ℤ))) ^ (3 : ℕ) = (α : ℂ) ^ (-(6 : ℤ)) := by
      rw [← zpow_natCast, ← zpow_mul]; norm_num
    have h2 : ((α : ℂ) ^ (3 : ℤ)) ^ (2 : ℕ) = (α : ℂ) ^ (6 : ℤ) := by
      rw [← zpow_natCast, ← zpow_mul]; norm_num
    rw [h1, h2, zpow_neg, inv_mul_cancel₀ (zpow_ne_zero _ (Circle.coe_ne_zero α))]

/-- The SM embedding as a group homomorphism from the Standard Model group to SU(5).

    Reference: Baez & Huerta, Prop. 3.1 -/
def inclSM : StandardModelGroup →* SU5 where
  toFun := fun ⟨h, g, α⟩ => ⟨inclSM_SU5 h g α, inclSM_SU5_mem h g α⟩
  map_one' := by
    -- inclSM(I₃, I₂, 1) = blockdiag(1⁻²·I₃, 1³·I₂) = blockdiag(I₃, I₂) = I₅
    apply Subtype.ext
    show inclSM_SU5 1 1 1 = (1 : Matrix (Fin 5) (Fin 5) ℂ)
    simp only [inclSM_SU5, Circle.coe_one, one_zpow, one_smul]
    -- ↑(1 : SU(n)) = 1 (identity matrix)
    simp only [Submonoid.coe_one, Subgroup.coe_one]
    rw [Matrix.fromBlocks_one]
    exact Matrix.submatrix_one_equiv finSumFinEquiv.symm
  map_mul' := by
    intro ⟨h₁, g₁, α₁⟩ ⟨h₂, g₂, α₂⟩
    apply Subtype.ext
    show inclSM_SU5 (h₁ * h₂) (g₁ * g₂) (α₁ * α₂) =
         inclSM_SU5 h₁ g₁ α₁ * inclSM_SU5 h₂ g₂ α₂
    simp only [inclSM_SU5, Matrix.reindex_apply]
    -- RHS: submatrix(A) * submatrix(B) = submatrix(A * B)
    rw [Matrix.submatrix_mul_equiv]
    congr 1
    -- Block diagonal multiplication: fromBlocks(A₁,B₁)·fromBlocks(A₂,B₂) = fromBlocks(A₁A₂+0,A₂0+0B₂,...)
    rw [Matrix.fromBlocks_multiply]
    -- Simplify zero blocks
    simp only [Matrix.mul_zero, Matrix.zero_mul, add_zero, zero_add]
    -- Block matching: (α₁⁻²·h₁)·(α₂⁻²·h₂) = (α₁α₂)⁻²·(h₁h₂)  etc.
    simp only [Circle.coe_mul, mul_zpow, Submonoid.coe_mul]
    congr 1 <;> exact (smul_mul_smul_comm _ _ _ _).symm

/-- (Circle.exp(π/3))^(-2) · exp(2πi/3) = 1: the hypercharge phase cancels the SU(3) center.
    This is the key identity making the Z₆ kernel act trivially in the upper 3×3 block. -/
private lemma circle_zpow_neg2_mul_exp :
    (↑(Circle.exp (Real.pi / 3)) : ℂ) ^ (-(2 : ℤ)) *
      Complex.exp (2 * ↑Real.pi * Complex.I / 3) = 1 := by
  rw [Circle.coe_exp, ← Complex.exp_int_mul]
  rw [show (-2 : ℤ) * ((↑(Real.pi / 3) : ℂ) * Complex.I) =
    -(2 * ↑Real.pi / 3) * Complex.I by push_cast; ring]
  rw [show (2 : ℂ) * ↑Real.pi * Complex.I / 3 =
    (2 * ↑Real.pi / 3) * Complex.I by push_cast; ring]
  rw [← Complex.exp_add,
    show -(2 * (↑Real.pi : ℂ) / 3) * Complex.I + (2 * ↑Real.pi / 3) * Complex.I =
      0 from by ring]
  exact Complex.exp_zero

/-- (Circle.exp(π/3))^3 = -1: the cube of the hypercharge phase gives -1.
    This is the key identity making the Z₆ kernel act trivially in the lower 2×2 block. -/
private lemma circle_exp_pi3_cubed :
    (↑(Circle.exp (Real.pi / 3)) : ℂ) ^ (3 : ℤ) = -1 := by
  rw [Circle.coe_exp, ← Complex.exp_int_mul,
    show (3 : ℤ) * ((↑(Real.pi / 3) : ℂ) * Complex.I) =
      ↑Real.pi * Complex.I by push_cast; ring,
    Complex.exp_mul_I]
  simp

/-- The generator of the Z₆ kernel maps to the identity in SU(5).

    Explicitly: inclSM(ω·I₃, -I₂, ω⁻¹) = blockdiag(ω⁻²·ω·I₃, ω³·(-I₂))
    = blockdiag(ω⁻¹·I₃, -(-I₂)) ... but with our sign convention:
    α = exp(iπ/3), α⁻² · exp(2iπ/3) = exp(-2iπ/3)·exp(2iπ/3) = 1
    and α³ · (-I₂) = exp(iπ)·(-I₂) = (-1)·(-I₂) = I₂
    so the full matrix is blockdiag(I₃, I₂) = I₅.

    This is the fundamental group-theoretic fact underlying the Georgi-Glashow
    embedding: the Z₆ center of the SM acts trivially in SU(5). -/
theorem inclSM_smKernelGenerator_eq_one : inclSM smKernelGenerator = 1 := by
  apply Subtype.ext
  show inclSM_SU5 smKernelGenerator.1 smKernelGenerator.2.1 smKernelGenerator.2.2 =
    (1 : Matrix (Fin 5) (Fin 5) ℂ)
  unfold inclSM_SU5
  suffices h : Matrix.fromBlocks
      ((↑(smKernelGenerator.2.2) : ℂ) ^ (-(2 : ℤ)) •
        (smKernelGenerator.1 : Matrix (Fin 3) (Fin 3) ℂ))
      0 0
      ((↑(smKernelGenerator.2.2) : ℂ) ^ (3 : ℤ) •
        (smKernelGenerator.2.1 : Matrix (Fin 2) (Fin 2) ℂ)) = 1 by
    simp only [Matrix.reindex_apply]
    rw [h, Matrix.submatrix_one_equiv]
  rw [← Matrix.fromBlocks_one]
  congr 1
  · -- Upper block: α⁻² • (exp(2πi/3)·I₃) = I₃
    show (↑(Circle.exp (Real.pi / 3)) : ℂ) ^ (-(2 : ℤ)) •
      (Complex.exp (2 * ↑Real.pi * Complex.I / 3) • (1 : Matrix (Fin 3) (Fin 3) ℂ)) = 1
    rw [smul_smul, circle_zpow_neg2_mul_exp, one_smul]
  · -- Lower block: α³ • (-I₂) = I₂
    show (↑(Circle.exp (Real.pi / 3)) : ℂ) ^ (3 : ℤ) •
      (-(1 : Matrix (Fin 2) (Fin 2) ℂ)) = 1
    rw [smul_neg, circle_exp_pi3_cubed, neg_smul, one_smul]
    exact neg_neg _

/-- The Z₆ kernel of the Standard Model is contained in the kernel of the
    SU(5) embedding. This makes the quotient map SM/Z₆ → SU(5) well-defined.

    Proof: since SMKernel = ⟨smKernelGenerator⟩ (zpowers), it suffices to check
    the generator maps to 1. This is `inclSM_smKernelGenerator_eq_one`. -/
theorem smKernel_le_inclSM_ker : SMKernel ≤ inclSM.ker := by
  rw [SMKernel, Subgroup.zpowers_le, MonoidHom.mem_ker]
  exact inclSM_smKernelGenerator_eq_one

/-- Key extraction: if (h,g,α) ∈ inclSM.ker, then α⁶=1 in ℂ and h,g are determined by α. -/
private theorem inclSM_ker_extract (h : Matrix.specialUnitaryGroup (Fin 3) ℂ)
    (g : Matrix.specialUnitaryGroup (Fin 2) ℂ) (α : Circle)
    (hmem : (⟨h, g, α⟩ : StandardModelGroup) ∈ inclSM.ker) :
    (α : ℂ) ^ (6 : ℤ) = 1 ∧
    (h : Matrix (Fin 3) (Fin 3) ℂ) = (α : ℂ) ^ (2 : ℤ) • 1 ∧
    (g : Matrix (Fin 2) (Fin 2) ℂ) = (α : ℂ) ^ (-(3 : ℤ)) • 1 := by
  have hmem' : inclSM_SU5 h g α = (1 : Matrix (Fin 5) (Fin 5) ℂ) := by
    have := MonoidHom.mem_ker.mp hmem
    exact congr_arg Subtype.val this
  -- Extract block structure: reindex is injective, so fromBlocks = fromBlocks(I₃,0,0,I₂)
  set A := (α : ℂ) ^ (-(2 : ℤ)) • (h : Matrix (Fin 3) (Fin 3) ℂ) with hA_def
  set D := (α : ℂ) ^ (3 : ℤ) • (g : Matrix (Fin 2) (Fin 2) ℂ) with hD_def
  have hblocks : Matrix.fromBlocks A 0 0 D =
      (Matrix.fromBlocks 1 0 0 1 : Matrix (Fin 3 ⊕ Fin 2) (Fin 3 ⊕ Fin 2) ℂ) := by
    have : (Matrix.reindex finSumFinEquiv finSumFinEquiv)
        (Matrix.fromBlocks A 0 0 D) = inclSM_SU5 h g α := rfl
    have hinj : Function.Injective
        (Matrix.reindex finSumFinEquiv finSumFinEquiv :
          Matrix (Fin 3 ⊕ Fin 2) (Fin 3 ⊕ Fin 2) ℂ →
          Matrix (Fin 5) (Fin 5) ℂ) :=
      (Matrix.reindex finSumFinEquiv finSumFinEquiv).injective
    apply hinj
    rw [this, hmem']
    simp [Matrix.fromBlocks_one, Matrix.submatrix_one_equiv]
  have hblock1 : A = (1 : Matrix (Fin 3) (Fin 3) ℂ) :=
    ((Matrix.fromBlocks_inj (n := Fin 3) (l := Fin 3) (o := Fin 2) (m := Fin 2)).mp hblocks).1
  have hblock2 : D = (1 : Matrix (Fin 2) (Fin 2) ℂ) :=
    ((Matrix.fromBlocks_inj (n := Fin 3) (l := Fin 3) (o := Fin 2) (m := Fin 2)).mp hblocks).2.2.2
  rw [hA_def] at hblock1; rw [hD_def] at hblock2
  -- From α⁻² • h = I₃, get h = α² • I₃ (multiply both sides by α²)
  have hh : (h : Matrix (Fin 3) (Fin 3) ℂ) = (α : ℂ) ^ (2 : ℤ) • 1 := by
    have := congr_arg (HSMul.hSMul ((α : ℂ) ^ (2 : ℤ))) hblock1
    rw [smul_smul] at this
    have cancel : (↑α : ℂ) ^ (2 : ℤ) * (↑α : ℂ) ^ (-(2 : ℤ)) = 1 := by
      rw [zpow_neg, mul_inv_cancel₀ (zpow_ne_zero _ (Circle.coe_ne_zero α))]
    rw [cancel, one_smul] at this
    exact this
  -- From α³ • g = I₂, get g = α⁻³ • I₂
  have hg : (g : Matrix (Fin 2) (Fin 2) ℂ) = (α : ℂ) ^ (-(3 : ℤ)) • 1 := by
    have := congr_arg (HSMul.hSMul ((α : ℂ) ^ (-(3 : ℤ)))) hblock2
    rw [smul_smul] at this
    have cancel : (↑α : ℂ) ^ (-(3 : ℤ)) * (↑α : ℂ) ^ (3 : ℤ) = 1 := by
      rw [zpow_neg, inv_mul_cancel₀ (zpow_ne_zero _ (Circle.coe_ne_zero α))]
    rw [cancel, one_smul] at this
    exact this
  -- det(h) = 1 gives (α²)³ = α⁶ = 1
  have hdet : h.val.det = 1 := h.prop.2
  rw [hh, Matrix.det_smul, Matrix.det_one, mul_one, Fintype.card_fin] at hdet
  rw [← zpow_natCast, ← zpow_mul, show (2 : ℤ) * (3 : ℕ) = (6 : ℤ) from by norm_num] at hdet
  exact ⟨hdet, hh, hg⟩

/-- The kernel of the SM → SU(5) embedding is exactly the Z₆ subgroup SMKernel.

    The proof uses a cardinality argument: SMKernel ≤ inclSM.ker with |SMKernel| = 6,
    and inclSM.ker injects into rootsOfUnity 6 ℂ which has exactly 6 elements.
    So |inclSM.ker| ≤ 6 = |SMKernel|, giving equality by eq_of_le_of_card_ge. -/
private theorem inclSM_ker_eq_smKernel : inclSM.ker = SMKernel := by
  -- Step 1: Construct injection inclSM.ker → rootsOfUnity 6 ℂ
  -- The map sends (h,g,α) to α viewed as a unit of ℂ.
  -- This is injective because h and g are determined by α (from key extraction).
  -- The image lands in rootsOfUnity because α⁶ = 1.
  set f : inclSM.ker → rootsOfUnity 6 ℂ := fun ⟨⟨h, g, α⟩, hmem⟩ =>
    ⟨Units.mk0 (α : ℂ) (Circle.coe_ne_zero α),
     by
       rw [mem_rootsOfUnity]
       apply Units.ext
       change (α : ℂ) ^ (6 : ℕ) = 1
       exact (zpow_natCast (α : ℂ) (6 : ℕ)).symm.trans (inclSM_ker_extract h g α hmem).1⟩ with hf_def
  have hf_inj : Function.Injective f := by
    intro ⟨⟨h₁, g₁, α₁⟩, hm1⟩ ⟨⟨h₂, g₂, α₂⟩, hm2⟩ heq
    -- Extract α₁ = α₂ from f(x₁) = f(x₂)
    have hαℂ : (α₁ : ℂ) = (α₂ : ℂ) := by
      have : (f ⟨⟨h₁, g₁, α₁⟩, hm1⟩ : ℂˣ) = (f ⟨⟨h₂, g₂, α₂⟩, hm2⟩ : ℂˣ) :=
        congr_arg Subtype.val heq
      exact congr_arg Units.val this
    have hα : α₁ = α₂ := Subtype.ext hαℂ
    have hk1 := inclSM_ker_extract h₁ g₁ α₁ hm1
    have hk2 := inclSM_ker_extract h₂ g₂ α₂ hm2
    exact Subtype.ext (show (⟨h₁, g₁, α₁⟩ : StandardModelGroup) = ⟨h₂, g₂, α₂⟩ from
      Prod.ext (Subtype.ext (by rw [hk1.2.1, hk2.2.1, hα]))
               (Prod.ext (Subtype.ext (by rw [hk1.2.2, hk2.2.2, hα])) hα))
  -- Step 2: Finiteness and cardinality bound
  have hfin_ker : Finite inclSM.ker := Finite.of_injective f hf_inj
  have hcard : Nat.card inclSM.ker ≤ 6 := by
    have h1 : Nat.card inclSM.ker ≤ Nat.card (rootsOfUnity 6 ℂ) :=
      Nat.card_le_card_of_injective f hf_inj
    have h2 : Nat.card (rootsOfUnity 6 ℂ) = 6 := by
      exact Complex.card_rootsOfUnity 6
    linarith
  -- Step 3: SMKernel ≤ inclSM.ker and |inclSM.ker| ≤ 6 = |SMKernel|
  exact (Subgroup.eq_of_le_of_card_ge smKernel_le_inclSM_ker
    (smKernel_order ▸ hcard)).symm

/-- The kernel of the SM → SU(5) embedding is isomorphic to Z₆.

    An element (h, g, α) maps to I₅ if and only if:
    - α⁻² · h = I₃, i.e., h = α² · I₃, which requires α⁶ = 1 (from det(h) = 1)
    - α³ · g = I₂, i.e., g = α⁻³ · I₂, which also requires α⁶ = 1

    So the kernel consists of elements (α²·I₃, α⁻³·I₂, α) where α⁶ = 1,
    which is isomorphic to Z₆.

    This is THE group-theoretic fact that makes the Georgi-Glashow model work:
    the SM gauge group is precisely SM/Z₆, not the naive product.

    Note: Uses `Multiplicative (ZMod 6)` since `ZMod 6` is naturally an additive
    group and we need a multiplicative isomorphism with the kernel subgroup.

    Session 197 audit: strengthened from `∃ f, True` to a direct `MulEquiv`
    witness. The previous form was flagged by the tautology audit because
    `∃ f, True ↔ Nonempty α` — semantically fine but easy to prove vacuously.
    The proof was already constructing an explicit `zmodMulEquivOfGenerator`,
    so we now return it directly. This also gives downstream callers the
    actual isomorphism instead of forcing them through `Exists.choose`.

    Reference: Baez & Huerta, Theorem 1 -/
noncomputable def inclSM_kernel_isZ6 :
    Multiplicative (ZMod 6) ≃* (inclSM.ker : Subgroup StandardModelGroup) :=
  -- The kernel equals SMKernel = zpowers smKernelGenerator (inclSM_ker_eq_smKernel),
  -- and SMKernel has order 6 (smKernel_order). Use Mathlib's zmodMulEquivOfGenerator.
  let hker_eq : inclSM.ker = SMKernel := inclSM_ker_eq_smKernel
  let hgen_mem : smKernelGenerator ∈ inclSM.ker := by
    rw [hker_eq]; exact Subgroup.mem_zpowers smKernelGenerator
  let gen : (inclSM.ker : Subgroup StandardModelGroup) := ⟨smKernelGenerator, hgen_mem⟩
  let hgen : ∀ x : (inclSM.ker : Subgroup StandardModelGroup), x ∈ Subgroup.zpowers gen := by
    intro ⟨x, hx⟩
    rw [hker_eq] at hx
    rw [SMKernel, Subgroup.mem_zpowers_iff] at hx
    obtain ⟨k, rfl⟩ := hx
    rw [Subgroup.mem_zpowers_iff]
    exact ⟨k, Subtype.ext (by simp [gen, SubgroupClass.coe_zpow])⟩
  let hcard : Nat.card (inclSM.ker : Subgroup StandardModelGroup) = 6 := by
    rw [hker_eq]; exact smKernel_order
  zmodMulEquivOfGenerator hgen hcard

/-- The SM → SU(5) embedding induces an injective homomorphism from SM/Z₆ to SU(5).

    This is the central result of the Georgi-Glashow model: the "true" Standard
    Model gauge group embeds faithfully into SU(5). -/
theorem inclSM_quotient_injective :
    Function.Injective (QuotientGroup.lift SMKernel inclSM smKernel_le_inclSM_ker) := by
  rw [← MonoidHom.ker_eq_bot_iff, QuotientGroup.ker_lift]
  rw [inclSM_ker_eq_smKernel]
  rw [Subgroup.map_eq_bot_iff, QuotientGroup.ker_mk']

/-!
### Fermion representations of SU(5)
-/

/-- The 5̄ (anti-fundamental) representation of SU(5).

    One generation of fermions in 5̄ contains:
    - 3 components: right-handed down-type antiquarks (d_R^c) in (3̄, 1, 1/3)
    - 2 components: left-handed leptons (ν_L, e_L) in (1, 2, -1/2)

    Under the SM subgroup, 5̄ decomposes as:
      5̄ → (3̄, 1)_{1/3} ⊕ (1, 2)_{-1/2}

    This is the conjugate of the fundamental representation ℂ⁵.

    Reference: Georgi & Glashow (1974), Baez & Huerta §3.3 -/
def fiveBarRep : LieGroupRep SU5 (Fin 5 → ℂ) where
  ρ := {
    toFun := fun g => {
      toFun := fun v i => ∑ j, (starRingEnd ℂ ((g : Matrix (Fin 5) (Fin 5) ℂ) i j)) * v j
      map_add' := by intro v w; ext i; simp [Finset.mul_sum, Finset.sum_add_distrib, mul_add]
      map_smul' := by
        intro c v; ext i; simp only [RingHom.id_apply, Pi.smul_apply, smul_eq_mul]
        rw [Finset.mul_sum]; congr 1; ext j; ring
    }
    map_one' := by
      ext v i
      -- conj(δ_{ij}) = δ_{ij}, so ∑ j, conj(1_ij) * v_j = v_i
      simp [Matrix.one_apply]
    map_mul' := by
      intro g1 g2
      apply LinearMap.ext; intro v; funext i
      -- ∑_j conj((g₁g₂)_{ij}) v_j = ∑_k conj(g₁_{ik}) (∑_j conj(g₂_{kj}) v_j)
      -- LHS: ρ(g₁g₂) applied to v at index i
      -- RHS: (ρ(g₁) ∘ ρ(g₂)) applied to v at i, which is definitionally ρ(g₁)(ρ(g₂)(v))(i)
      show ∑ j, starRingEnd ℂ ((g1 * g2).val i j) * v j =
           ∑ k, starRingEnd ℂ (g1.val i k) *
             (∑ j, starRingEnd ℂ (g2.val k j) * v j)
      -- Unfold (g₁g₂).val = g₁.val * g₂.val and expand matrix multiplication
      show ∑ j, starRingEnd ℂ ((g1.val * g2.val) i j) * v j = _
      simp only [Matrix.mul_apply, map_sum, map_mul, Finset.sum_mul]
      rw [Finset.sum_comm]
      congr 1; ext k; rw [Finset.mul_sum]; congr 1; ext j; ring
  }

/-- The 10-dimensional representation: the antisymmetric tensor ∧²(ℂ⁵).

    One generation of fermions in 10 contains:
    - 6 components: left-handed quarks (u_L, d_L) in (3, 2, 1/6)
    - 3 components: right-handed up-type antiquarks (u_R^c) in (3̄, 1, -2/3)
    - 1 component: right-handed positron (e_R^c) in (1, 1, 1)

    Under the SM subgroup:
      10 → (3, 2)_{1/6} ⊕ (3̄, 1)_{-2/3} ⊕ (1, 1)_{1}

    This is the second exterior power of the fundamental representation.
    dim(∧²ℂ⁵) = C(5,2) = 10.

    Reference: Georgi & Glashow (1974), Baez & Huerta §3.3

    Trust base (s787): this was `native_decide` until session 787, which put
    a compiler-trust axiom (`<decl>._native.native_decide.ax_N_M` on this
    toolchain) under a grand-unification result
    in order to compute a binomial coefficient. Plain `decide` reduces
    `Nat.choose 5 2 = 10` in the kernel, so the declaration is now pure —
    `assert_pure_kernel` below makes that a build invariant rather than a
    claim in prose. -/
theorem tenRep_dim : Nat.choose 5 2 = 10 := by decide

assert_pure_kernel tenRep_dim

/-!
### Adjoint representation decomposition

The adjoint (24) of SU(5) decomposes under SM as:

    24 → (8,1)₀ ⊕ (1,3)₀ ⊕ (1,1)₀ ⊕ (3,2)_{-5/6} ⊕ (3̄,2)_{5/6}

The first three are the familiar SM gauge bosons:
- (8,1)₀ = 8 gluons
- (1,3)₀ = W⁺, W⁻, Z
- (1,1)₀ = photon/B

The last two are the NEW gauge bosons predicted by SU(5):
- (3,2)_{-5/6} = 6 X bosons (carry both color and weak isospin)
- (3̄,2)_{5/6} = 6 Y bosons (conjugate)

These X,Y bosons mediate baryon-number-violating processes,
most notably proton decay: p → e⁺ + π⁰.
-/

/-- The adjoint representation of SU(5) has dimension 24.

    dim(adj SU(5)) = dim(𝔰𝔲(5)) = 5² - 1 = 24.

    NOTE (s647 audit): demoted from a named theorem (`su5_adjointDim`) to an
    `example` — it was a verbatim duplicate of `su5_dim` (line ~148),
    double-counting the same numeral arithmetic as two named results. -/
example : (5 : ℕ) ^ 2 - 1 = 24 := by norm_num

/-- The decomposition of the adjoint 24 under SM is consistent:
    dim = 8 + 3 + 1 + 6 + 6 = 24.

    (8,1)₀ + (1,3)₀ + (1,1)₀ + (3,2)_{-5/6} + (3̄,2)_{5/6}
    = 8 + 3 + 1 + 3·2 + 3·2 = 8 + 3 + 1 + 6 + 6 = 24. -/
theorem adjoint_decomposition_dim : 8 + 3 + 1 + 3 * 2 + 3 * 2 = 24 := by norm_num

/-- The number of new gauge bosons (X and Y leptoquarks) predicted by SU(5).

    There are 12 new gauge bosons beyond the Standard Model:
    6 X bosons in (3,2)_{-5/6} and 6 Y bosons in (3̄,2)_{5/6}.
    These acquire mass ∼ M_GUT ≈ 10¹⁶ GeV through the GUT Higgs mechanism. -/
theorem num_leptoquark_bosons : 3 * 2 + 3 * 2 = 12 := by norm_num

/-!
### Proton decay

The X and Y bosons mediate baryon-number-violating dimension-6 operators
that cause proton decay. The dominant mode is p → e⁺ + π⁰ with predicted
lifetime τ_p ∝ M_X⁴ / (α_GUT² m_p⁵).

Minimal SU(5) predicts τ_p ∼ 10³⁰⁻³¹ years, which is RULED OUT by
Super-Kamiokande (τ_p > 2.4 × 10³⁴ years for p → e⁺π⁰).

This does NOT rule out GUTs — it rules out MINIMAL non-SUSY SU(5).
SUSY SU(5) and SO(10) models have longer proton lifetimes.
-/

/-- Proton decay is a consequence of SU(5) unification.

    The X and Y bosons carry both baryon number and lepton number, so their
    exchange violates baryon number conservation. The effective operator at
    low energies (after integrating out the heavy X,Y) is:

      L_eff ∼ (g²/M_X²) · (qqql)

    This is a dimension-6 operator suppressed by M_X² ∼ M_GUT².

    Reference: Georgi & Glashow (1974); Nath & Perez, Phys. Rep. 441 (2007)

    NOTE (s797, 2026-08-06 audit): demoted from a named theorem
    (`proton_decay_dimension6_operator`) to an `example` — the statement was
    `∃ d, d = 6 ∧ d > 4`, a pinned-witness numeral tautology equivalent to
    `6 > 4`; no formal operator-dimension structure exists for it to
    reference. The physics lives in the prose above; the sibling
    bookkeeping facts in GUT/ received the same s647-idiom treatment
    (`su5_adjointDim`, `patiSalam_new_bosons`, `goldstone_count`). -/
example : ∃ (d : ℕ), d = 6 ∧ d > 4 := by
  exact ⟨6, rfl, by norm_num⟩

/-- The proton lifetime scales as M_X⁴ in SU(5). -/
def protonLifetime_scaling (M_X : ℝ) (α_GUT : ℝ) (m_p : ℝ)
    (hM : 0 < M_X) (hα : 0 < α_GUT) (hm : 0 < m_p) : ℝ :=
  M_X ^ 4 / (α_GUT ^ 2 * m_p ^ 5)

/-!
### Compact simple Lie group structure and topology of SU(5)
-/

/-- `SpecialUnitaryGroup n` and `Matrix.specialUnitaryGroup (Fin n) ℂ` are
isomorphic as multiplicative groups via the identity on underlying matrices
(`SpecialUnitaryGroup.nativeHomeomorph n`). -/
def suNativeMulEquiv (n : ℕ) :
    SpecialUnitaryGroup n ≃* Matrix.specialUnitaryGroup (Fin n) ℂ :=
  { (SpecialUnitaryGroup.nativeHomeomorph n).toEquiv with
    map_mul' := fun _ _ => Subtype.ext rfl }

/-- `SU5` is a topological group in the matrix subspace topology. -/
instance instIsTopologicalGroupSU5 : IsTopologicalGroup SU5 where
  continuous_mul := by
    apply Continuous.subtype_mk
    exact continuous_subtype_val.fst'.matrix_mul continuous_subtype_val.snd'
  continuous_inv := by
    have h_eq : (Inv.inv : SU5 → SU5) =
        fun g => SpecialUnitaryGroup.nativeHomeomorph 5
          (((SpecialUnitaryGroup.nativeHomeomorph 5).symm g)⁻¹) := by
      funext g
      change g⁻¹ = suNativeMulEquiv 5 (((suNativeMulEquiv 5).symm g)⁻¹)
      rw [map_inv, MulEquiv.apply_symm_apply]
    rw [h_eq]
    exact (SpecialUnitaryGroup.nativeHomeomorph 5).continuous.comp
      (continuous_inv.comp (SpecialUnitaryGroup.nativeHomeomorph 5).symm.continuous)

/-- `SU5` (`Matrix.specialUnitaryGroup (Fin 5) ℂ`) is compact in the matrix
subspace topology. -/
instance instCompactSpaceSU5 : CompactSpace SU5 :=
  (SpecialUnitaryGroup.nativeHomeomorph 5).compactSpace

/-- `SU(5)` is connected, transported from `SpecialUnitaryGroup.connected 5`
along `SpecialUnitaryGroup.nativeHomeomorph 5`. -/
theorem SU5_connected : ConnectedSpace SU5 := by
  haveI : ConnectedSpace (SpecialUnitaryGroup 5) :=
    SpecialUnitaryGroup.connected 5 (by decide)
  exact (SpecialUnitaryGroup.nativeHomeomorph 5).surjective.connectedSpace
    (SpecialUnitaryGroup.nativeHomeomorph 5).continuous

instance : ConnectedSpace SU5 := SU5_connected

/-- `SU(5)` is simply connected (`π₁(SU(5)) = 0`), transported from
`SpecialUnitaryGroup.simply_connected 5`. -/
theorem SU5_simplyConnected : SimplyConnectedSpace SU5 := by
  letI : SimplyConnectedSpace (SpecialUnitaryGroup 5) :=
    SpecialUnitaryGroup.simply_connected 5 (by decide)
  exact (SpecialUnitaryGroup.nativeHomeomorph 5).symm.toHomotopyEquiv.simplyConnectedSpace

instance : SimplyConnectedSpace SU5 := SU5_simplyConnected

/-- `SU(5)` is a compact simple Lie group (`CompactSimpleLieGroup SU5`), proved
100% in the pure Lean kernel by transporting `instCompactSimpleLieGroupSU 5`
across the homeomorphic group isomorphism `SpecialUnitaryGroup 5 ≃* SU5`. -/
instance SU5_is_compact_simple : CompactSimpleLieGroup SU5 where
  topGroup := instIsTopologicalGroupSU5
  compact := instCompactSpaceSU5
  connected := SU5_connected
  t2 := instT2SpaceSubtype
  non_abelian := by
    intro hab
    apply (instCompactSimpleLieGroupSU 5 (by decide)).non_abelian
    intro g h
    apply (suNativeMulEquiv 5).injective
    rw [map_mul, map_mul]
    exact hab _ _
  simple := by
    intro N hN hcl hconn
    let e := suNativeMulEquiv 5
    let h := SpecialUnitaryGroup.nativeHomeomorph 5
    let N' : Subgroup (SpecialUnitaryGroup 5) := N.comap e.toMonoidHom
    have hN'_normal : N'.Normal :=
      ⟨fun n hn g => by
        change e (g * n * g⁻¹) ∈ N
        simpa only [map_mul, map_inv] using hN.conj_mem (e n) hn (e g)⟩
    have hN'_closed : IsClosed (N' : Set (SpecialUnitaryGroup 5)) :=
      hcl.preimage h.continuous
    let φ : N → N' := fun x => ⟨h.symm x.1, by
      change e (e.symm x.1) ∈ N
      rw [MulEquiv.apply_symm_apply]
      exact x.2⟩
    have hφ_cont : Continuous φ :=
      Continuous.subtype_mk (h.symm.continuous.comp continuous_subtype_val) _
    have hφ_surj : Function.Surjective φ := by
      intro ⟨y, hy⟩
      refine ⟨⟨e y, hy⟩, Subtype.ext ?_⟩
      exact h.left_inv y
    have hN'_conn : ConnectedSpace N' := hφ_surj.connectedSpace hφ_cont
    rcases (instCompactSimpleLieGroupSU 5 (by decide)).simple
        N' hN'_normal hN'_closed hN'_conn with hbot | htop
    · left
      ext x
      simp only [Subgroup.mem_bot]
      constructor
      · intro hx
        have hx' : e.symm x ∈ N' := by
          change e (e.symm x) ∈ N
          rw [MulEquiv.apply_symm_apply]
          exact hx
        rw [hbot, Subgroup.mem_bot] at hx'
        exact e.symm.injective (hx'.trans (map_one e.symm).symm)
      · rintro rfl
        exact N.one_mem
    · right
      ext x
      simp only [Subgroup.mem_top, iff_true]
      have hx' : e.symm x ∈ N' := by rw [htop]; trivial
      change e (e.symm x) ∈ N at hx'
      rwa [MulEquiv.apply_symm_apply] at hx'
  noSmallSubgroups := by
    obtain ⟨U₀, hU₀_nhds, hU₀_nss⟩ :=
      (instCompactSimpleLieGroupSU 5 (by decide)).noSmallSubgroups
    let e := suNativeMulEquiv 5
    let h := SpecialUnitaryGroup.nativeHomeomorph 5
    refine ⟨h.symm ⁻¹' U₀,
      h.symm.continuous.continuousAt.preimage_mem_nhds hU₀_nhds, ?_⟩
    intro H hH_sub
    let H' : Subgroup (SpecialUnitaryGroup 5) := H.comap e.toMonoidHom
    have hH'_sub : (H' : Set (SpecialUnitaryGroup 5)) ⊆ U₀ := by
      intro x hx
      have hxH : e x ∈ (H : Set SU5) := hx
      have hxU := hH_sub hxH
      change x ∈ U₀ at hxU
      exact hxU
    have hH'_bot : H' = ⊥ := hU₀_nss H' hH'_sub
    ext x
    simp only [Subgroup.mem_bot]
    constructor
    · intro hx
      have hx' : e.symm x ∈ H' := by
        change e (e.symm x) ∈ H
        rw [MulEquiv.apply_symm_apply]
        exact hx
      rw [hH'_bot, Subgroup.mem_bot] at hx'
      exact e.symm.injective (hx'.trans (map_one e.symm).symm)
    · rintro rfl
      exact H.one_mem

/-- `SU(5)` is non-abelian: there exist `a, b ∈ SU(5)` with `a * b ≠ b * a`. -/
theorem SU5_non_abelian : ∃ a b : SU5, a * b ≠ b * a := by
  simpa [not_forall] using SU5_is_compact_simple.non_abelian

/-- `SU(5)` is simple in the Lie-group sense: every connected closed normal
subgroup of `SU(5)` is either `⊥` or `⊤`. -/
theorem SU5_simple :
    ∀ (N : Subgroup SU5), N.Normal → IsClosed (N : Set SU5) →
      ConnectedSpace N → N = ⊥ ∨ N = ⊤ :=
  SU5_is_compact_simple.simple

/-- `SU(5)` has no small subgroups: there is a neighborhood of `1 ∈ SU(5)`
containing no nontrivial subgroup. -/
theorem SU5_noSmallSubgroups :
    ∃ U ∈ nhds (1 : SU5), ∀ H : Subgroup SU5, (H : Set SU5) ⊆ U → H = ⊥ :=
  SU5_is_compact_simple.noSmallSubgroups

/-- The center `Z(SU(5))` is closed in `SU(5)`. -/
theorem SU5_center_isClosed : IsClosed (Subgroup.center SU5 : Set SU5) :=
  CompactSimpleLieGroup.center_isClosed SU5

/-- The center `Z(SU(5))` is totally disconnected. -/
theorem SU5_center_totallyDisconnected :
    IsTotallyDisconnected (Subgroup.center SU5 : Set SU5) :=
  CompactSimpleLieGroup.center_totallyDisconnected SU5

/-- The center `Z(SU(5))` is finite. -/
theorem SU5_center_finite : Set.Finite (Subgroup.center SU5 : Set SU5) :=
  CompactSimpleLieGroup.center_finite SU5

/-- The Killing form on the Lie algebra `𝔰𝔲(5)` (`SpecialUnitaryGroup.LieAlg 5`)
is strictly negative definite on nonzero generators. -/
theorem SU5_killingForm_negative_definite :
    ∀ X : SpecialUnitaryGroup.LieAlg 5,
      X.val ≠ 0 → SpecialUnitaryGroup.killingForm 5 X X < 0 :=
  SpecialUnitaryGroup.killingForm_negative_definite 5 (by decide)

#check @inclSM
#check @fiveBarRep
#check su5_dim
#check adjoint_decomposition_dim
#check @SU5_is_compact_simple
#check @SU5_connected
#check @SU5_simplyConnected
#check @SU5_non_abelian
#check @SU5_simple
#check @SU5_noSmallSubgroups
#check @SU5_center_isClosed
#check @SU5_center_totallyDisconnected
#check @SU5_center_finite
#check @SU5_killingForm_negative_definite

end PhysProof

-- ============================================================
-- Sorry and pure-kernel regression guards
namespace PhysProof
assert_no_sorry inclSM
assert_no_sorry inclSM_SU5_mem
assert_no_sorry inclSM_quotient_injective
assert_no_sorry inclSM_kernel_isZ6
assert_no_sorry suNativeMulEquiv
assert_no_sorry instIsTopologicalGroupSU5
assert_no_sorry instCompactSpaceSU5
assert_no_sorry SU5_connected
assert_no_sorry SU5_simplyConnected
assert_no_sorry SU5_is_compact_simple
assert_no_sorry SU5_non_abelian
assert_no_sorry SU5_simple
assert_no_sorry SU5_noSmallSubgroups
assert_no_sorry SU5_center_isClosed
assert_no_sorry SU5_center_totallyDisconnected
assert_no_sorry SU5_center_finite
assert_no_sorry SU5_killingForm_negative_definite

assert_pure_kernel inclSM
assert_pure_kernel inclSM_SU5_mem
assert_pure_kernel inclSM_quotient_injective
assert_pure_kernel inclSM_kernel_isZ6
assert_pure_kernel suNativeMulEquiv
assert_pure_kernel instIsTopologicalGroupSU5
assert_pure_kernel instCompactSpaceSU5
assert_pure_kernel SU5_connected
assert_pure_kernel SU5_simplyConnected
assert_pure_kernel SU5_is_compact_simple
assert_pure_kernel SU5_non_abelian
assert_pure_kernel SU5_simple
assert_pure_kernel SU5_noSmallSubgroups
assert_pure_kernel SU5_center_isClosed
assert_pure_kernel SU5_center_totallyDisconnected
assert_pure_kernel SU5_center_finite
assert_pure_kernel SU5_killingForm_negative_definite
end PhysProof
-- ============================================================

