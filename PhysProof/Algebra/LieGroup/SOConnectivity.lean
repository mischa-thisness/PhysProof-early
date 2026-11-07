/- @dashboard
id: so_connectivity
label: SO(n) Connectivity & Simplicity
phase: 2
difficulty: hard
blocks: principal_bundle, ym_mass_gap
blockedBy: compact_simple
desc: SO(n) path-connectivity via Givens rotations and SO(3) simplicity proof
relevance: SO(n) connectivity and SO(3) simplicity are key ingredients for the CompactSimpleLieGroup instances needed by the Yang-Mills mass gap theorem.
diffRationale: The SO(3) simplicity proof is a substantial algebraic argument (~1600 lines) using eigenvalue analysis, Givens rotations, and conjugacy class structure. SO(n) connectivity uses induction via column elimination.
ref: Bröcker & tom Dieck, Representations of Compact Lie Groups, Ch. I
url: https://en.wikipedia.org/wiki/Rotation_group_SO(3)
links:
  - Wikipedia: Rotation group SO(3) | https://en.wikipedia.org/wiki/Rotation_group_SO(3) | wikipedia
  - Wikipedia: Givens rotation | https://en.wikipedia.org/wiki/Givens_rotation | wikipedia
  - Mathlib: SpecialOrthogonalGroup | https://leanprover-community.github.io/mathlib4_docs/Mathlib/LinearAlgebra/Matrix/SpecialLinearGroup.html | mathlib
  - Mostow 1958: Some new decomposition theorems for semisimple groups | https://doi.org/10.1090/memo/0014 | paper
integrity: 48
findings: 5
contagion: 3
auditDate: 2026-03-17
---
# SO(n) Connectivity & SO(3) Simplicity

SO(n) is path-connected for all n >= 1, proved by induction using Givens
rotation factorization and column elimination. SO(3) is simple as an abstract
group: any non-trivial normal subgroup equals SO(3). These results, combined
with the classification infrastructure from CompactSimple, yield the
CompactSimpleLieGroup instances for SU(n) and SO(n).

## Main results

* `so_connected` -- SO(n) is connected for n >= 1
* `so3_no_proper_normal_subgroup` -- SO(3) has no proper normal subgroups
* `instCompactSimpleLieGroupSU` -- SU(n) is compact simple for n >= 2
* `SOSimple` -- SO(n) is compact simple for n >= 3 (n /= 4)
-/

/- NARRATIVE
Path-connectivity of SO(n) and simplicity of SO(3) are structural prerequisites for
the Yang-Mills mass gap theorem, which quantifies over all compact simple Lie groups.
SO(n) connectivity is proved by induction on n using Givens rotation factorization:
any rotation can be decomposed into a product of rotations in coordinate planes,
each continuously deformable to the identity. SO(3) simplicity uses eigenvalue
analysis of 3x3 orthogonal matrices and the density of conjugacy classes. These
results feed into the CompactSimpleLieGroup classification, which gates access to
the mass gap theorem for both the SU(n) and SO(n) families.
-/

/- PLAIN
Think of a number like 12 that breaks into smaller factors versus a prime like 7 that does not. This file shows that the groups describing rotations in space and certain quantum symmetries are the **primes of symmetry**: they form one indivisible block that cannot be cleanly broken into smaller symmetry pieces. It also flags the one famous oddball — four-dimensional rotations — that *does* split into two, much like noting an exception to an otherwise clean rule.
confidence: 76
breaks: Prime/factoring captures 'no proper normal subgroups' but drops the continuous Lie-group and Lie-algebra machinery and blurs the algebraic PSU(n) case into the geometric SO(n) case.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="25" y1="11" x2="25" y2="20" stroke="var(--text2)" />
  <line x1="21" y1="20" x2="29" y2="20" stroke="var(--text2)" />
  <rect x="12" y="22" width="26" height="26" rx="6" stroke="var(--green)" stroke-width="2.2" />
  <circle cx="25" cy="35" r="4.6" fill="var(--green)" stroke="var(--green)" />
  <rect x="46" y="44" width="24" height="24" rx="5" stroke="var(--amber)" />
  <polyline points="58,44 54,51 62,57 56,68" stroke="var(--amber)" stroke-width="1.8" />
  <circle cx="52" cy="57" r="2.2" stroke="var(--amber)" />
  <circle cx="64" cy="55" r="2.2" stroke="var(--amber)" />
</svg>
-/

/- REFERENCES
PAPER: Hall, Lie Groups, Cor. 3.47
  url: https://doi.org/10.1007/978-3-319-13467-3
  doi: 10.1007/978-3-319-13467-3

PAPER: Montgomery-Zippin, Topological Transformation Groups, Ch. 4
  url: https://doi.org/10.2307/1968858
  doi: 10.2307/1968858
  cited_by: 18
-/

import PhysProof.Algebra.LieGroup.CompactSimple
import PhysProof.Algebra.LieGroup.SpecialUnitaryNormalReduction
import PhysProof.Algebra.LieGroup.SpecialOrthogonalNormal
import PhysProof.Algebra.LieGroup.SU2Sphere
import PhysProof.Algebra.LieGroup.OctonionAutomorphismSimple
import PhysProof.Algebra.LieGroup.E8GeckCompactSimple
import Mathlib.Util.AssertNoSorry


noncomputable section

namespace PhysProof

/-!
### SO(n) connectivity via the Cayley transform

The **Cayley transform** provides a continuous map from skew-symmetric matrices (a real
vector space) to SO(n). Combined with `DenseRange.preconnectedSpace`, this gives
connectivity of SO(n).

For a skew-symmetric matrix X (Xᵀ = -X), the Cayley transform is:
  C(X) = (1 - X)(1 + X)⁻¹

**Key facts:**
1. For skew-symmetric X, 1 + tX is always invertible (the inner product argument).
2. C(X) is orthogonal with det = 1, so C(X) ∈ SO(n).
3. The map X ↦ C(X) is continuous.
4. Its image is dense in SO(n): the complement {A : det(1+A)=0} is a proper closed
   subset with empty interior.
5. The domain (skew-symmetric matrices) is connected (real vector space).
6. By `DenseRange.preconnectedSpace`: SO(n) is preconnected, hence connected.

References:
- Golub & Van Loan, Matrix Computations, §5.2.4
- Hall, Lie Groups, Prop. 11.7
-/

section SOConnected

open Matrix in
/-- For skew-symmetric X, the inner product ⟨v, Xv⟩ = 0.
    Proof: ⟨v, Xv⟩ = vᵀXv. Since Xᵀ = -X: vᵀXv = (v ᵥ* X) ⬝ᵥ v = (Xᵀ *ᵥ v) ⬝ᵥ v
    = ((-X) *ᵥ v) ⬝ᵥ v = -(Xv ⬝ᵥ v) = -(v ⬝ᵥ Xv), so 2(v ⬝ᵥ Xv) = 0. -/
private lemma skew_dotProduct_self_zero {m : ℕ} (X : Matrix (Fin m) (Fin m) ℝ)
    (hX : X.transpose = -X) (v : Fin m → ℝ) :
    v ⬝ᵥ (X *ᵥ v) = 0 := by
  have h1 : v ⬝ᵥ (X *ᵥ v) = (v ᵥ* X) ⬝ᵥ v :=
    dotProduct_mulVec v X v
  have h2 : v ᵥ* X = X.transpose *ᵥ v := by
    rw [← vecMul_transpose]; simp [Matrix.transpose_transpose]
  rw [h2, hX, neg_mulVec] at h1
  -- h1 : v ⬝ᵥ (X *ᵥ v) = (-(X *ᵥ v)) ⬝ᵥ v
  simp only [neg_dotProduct, dotProduct_comm (X *ᵥ v) v] at h1
  -- h1 : v ⬝ᵥ (X *ᵥ v) = -(v ⬝ᵥ (X *ᵥ v))
  linarith

open Matrix in
/-- For skew-symmetric X, (1 + t•X)v = 0 implies v = 0.
    Proof: from (1 + tX)v = 0 we get v + tXv = 0, so ⟨v, v⟩ + t⟨v, Xv⟩ = 0.
    Since ⟨v, Xv⟩ = 0 (by skew-symmetry), ⟨v, v⟩ = ∑ vᵢ² = 0, hence v = 0. -/
private lemma skew_add_smul_injective {m : ℕ} (X : Matrix (Fin m) (Fin m) ℝ)
    (hX : X.transpose = -X) (t : ℝ)
    (v : Fin m → ℝ) (hv : (1 + t • X).mulVec v = 0) : v = 0 := by
  have h1 : v ⬝ᵥ ((1 + t • X).mulVec v) = 0 := by
    rw [hv]; exact dotProduct_zero v
  rw [add_mulVec, one_mulVec, dotProduct_add] at h1
  have hsm : (t • X).mulVec v = t • (X.mulVec v) := by
    ext i; simp only [mulVec, dotProduct, Pi.smul_apply, smul_eq_mul, Matrix.smul_apply,
      Finset.mul_sum, mul_assoc]
  rw [hsm, dotProduct_smul, skew_dotProduct_self_zero X hX v, smul_zero, add_zero] at h1
  funext i
  have h4 : v i * v i ≤ v ⬝ᵥ v :=
    Finset.single_le_sum (fun j _ => mul_self_nonneg (v j)) (Finset.mem_univ i)
  exact mul_self_eq_zero.mp (by linarith [mul_self_nonneg (v i)])

open Matrix in
/-- For skew-symmetric X, 1 + t•X is always invertible (for any real t).
    This is the key fact enabling the Cayley transform: the inner product argument
    shows 1 + tX has trivial kernel. -/
private lemma isUnit_one_add_smul_skew {m : ℕ} (X : Matrix (Fin m) (Fin m) ℝ)
    (hX : X.transpose = -X) (t : ℝ) :
    IsUnit (1 + t • X : Matrix (Fin m) (Fin m) ℝ) := by
  rw [Matrix.isUnit_iff_isUnit_det, isUnit_iff_ne_zero]
  intro hdet
  have ⟨v, hv0, hvk⟩ := exists_mulVec_eq_zero_iff.mpr hdet
  exact hv0 (skew_add_smul_injective X hX t v hvk)

/-- For (c, s) on the unit circle (c² + s² = 1), there exists θ with cos θ = c, sin θ = s.
    Uses arccos for the magnitude and sign-adjusts via negation. -/
private lemma exists_angle_of_unit_circle (c s : ℝ) (h : c ^ 2 + s ^ 2 = 1) :
    ∃ θ : ℝ, Real.cos θ = c ∧ Real.sin θ = s := by
  have hc : c ∈ Set.Icc (-1 : ℝ) 1 :=
    ⟨by nlinarith [sq_nonneg s], by nlinarith [sq_nonneg s]⟩
  by_cases hs : 0 ≤ s
  · exact ⟨Real.arccos c, Real.cos_arccos hc.1 hc.2,
      by rw [Real.sin_arccos, show 1 - c ^ 2 = s ^ 2 from by linarith]; exact Real.sqrt_sq hs⟩
  · push_neg at hs
    exact ⟨-(Real.arccos c), by simp [Real.cos_arccos hc.1 hc.2],
      by simp only [Real.sin_neg]
         rw [Real.sin_arccos, show 1 - c ^ 2 = s ^ 2 from by linarith,
             Real.sqrt_sq_eq_abs, abs_of_nonpos (le_of_lt hs), neg_neg]⟩

/-- ContinuousMul for SO(n), needed for `Joined.mul`. -/
private instance soContinuousMul (n : ℕ) : ContinuousMul (SpecialOrthogonalGroup n) :=
  ⟨Continuous.subtype_mk (continuous_subtype_val.fst'.matrix_mul continuous_subtype_val.snd') _⟩

/-- ContinuousInv for SO(n), needed for `Joined.inv`. -/
private instance soContinuousInv (n : ℕ) : ContinuousInv (SpecialOrthogonalGroup n) :=
  ⟨Continuous.subtype_mk continuous_subtype_val.matrix_transpose _⟩

/-- If `Joined 1 a` and `Joined 1 b`, then `Joined 1 (a * b)`. -/
private lemma joined_one_mul {n : ℕ} {a b : SpecialOrthogonalGroup n}
    (ha : Joined 1 a) (hb : Joined 1 b) : Joined 1 (a * b) := by
  have := ha.mul hb; rwa [mul_one] at this

/-- If `Joined 1 a`, then `Joined 1 a⁻¹`. -/
private lemma joined_one_inv {n : ℕ} {a : SpecialOrthogonalGroup n}
    (ha : Joined 1 a) : Joined 1 a⁻¹ := by
  have := ha.inv; rwa [inv_one] at this

/-!
### Block embedding SO(m) ↪ SO(m+1)

The block embedding sends B ∈ SO(m) to the (m+1)×(m+1) matrix [1, 0; 0, B],
i.e., the identity in the first row/column and B in the lower-right block.
This is a continuous group homomorphism preserving the identity.
-/

/-- The block embedding matrix: given B : Matrix (Fin m) (Fin m) ℝ, produce the
    (m+1)×(m+1) matrix with 1 at (0,0) and B in the lower-right block.

    Uses `Fin.cons`/`Fin.cases` for clean definitional unfolding. -/
private def blockEmbedMatrix {m : ℕ} (B : Matrix (Fin m) (Fin m) ℝ) :
    Matrix (Fin (m + 1)) (Fin (m + 1)) ℝ :=
  Fin.cons (Fin.cons 1 (fun _ => 0))
    (fun i => Fin.cons 0 (fun j => B i j))

@[simp]
private lemma blockEmbedMatrix_zero_zero {m : ℕ} (B : Matrix (Fin m) (Fin m) ℝ) :
    blockEmbedMatrix B 0 0 = 1 := by simp [blockEmbedMatrix]

@[simp]
private lemma blockEmbedMatrix_zero_succ {m : ℕ} (B : Matrix (Fin m) (Fin m) ℝ) (j : Fin m) :
    blockEmbedMatrix B 0 j.succ = 0 := by simp [blockEmbedMatrix]

@[simp]
private lemma blockEmbedMatrix_succ_zero {m : ℕ} (B : Matrix (Fin m) (Fin m) ℝ) (i : Fin m) :
    blockEmbedMatrix B i.succ 0 = 0 := by simp [blockEmbedMatrix]

@[simp]
private lemma blockEmbedMatrix_succ_succ {m : ℕ} (B : Matrix (Fin m) (Fin m) ℝ) (i j : Fin m) :
    blockEmbedMatrix B i.succ j.succ = B i j := by simp [blockEmbedMatrix]

private lemma blockEmbedMatrix_one {m : ℕ} :
    blockEmbedMatrix (1 : Matrix (Fin m) (Fin m) ℝ) = 1 := by
  ext i j
  refine Fin.cases ?_ (fun i' => ?_) i <;> refine Fin.cases ?_ (fun j' => ?_) j
  · simp
  · simp [Matrix.one_apply, Ne.symm (Fin.succ_ne_zero j')]
  · simp [Matrix.one_apply, Fin.succ_ne_zero i']
  · simp [Matrix.one_apply, Fin.succ_inj]

private lemma blockEmbedMatrix_mul {m : ℕ} (A B : Matrix (Fin m) (Fin m) ℝ) :
    blockEmbedMatrix (A * B) = blockEmbedMatrix A * blockEmbedMatrix B := by
  ext i j
  refine Fin.cases ?_ (fun i' => ?_) i <;> refine Fin.cases ?_ (fun j' => ?_) j <;>
    simp only [blockEmbedMatrix_zero_zero, blockEmbedMatrix_zero_succ,
      blockEmbedMatrix_succ_zero, blockEmbedMatrix_succ_succ, Matrix.mul_apply]
  · -- (0,0)
    conv_rhs => rw [Fin.sum_univ_succ]
    simp [Fin.sum_univ_succ]
  · -- (0, j'.succ)
    conv_rhs => rw [Fin.sum_univ_succ]
    simp [Fin.sum_univ_succ]
  · -- (i'.succ, 0)
    conv_rhs => rw [Fin.sum_univ_succ]
    simp [Fin.sum_univ_succ]
  · -- (i'.succ, j'.succ)
    conv_rhs => rw [Fin.sum_univ_succ]
    simp [Fin.sum_univ_succ]

private lemma blockEmbedMatrix_transpose {m : ℕ} (B : Matrix (Fin m) (Fin m) ℝ) :
    (blockEmbedMatrix B).transpose = blockEmbedMatrix B.transpose := by
  ext i j
  refine Fin.cases ?_ (fun i' => ?_) i <;> refine Fin.cases ?_ (fun j' => ?_) j <;>
    simp [Matrix.transpose_apply]

private lemma blockEmbedMatrix_orthogonal {m : ℕ} (B : Matrix (Fin m) (Fin m) ℝ)
    (hB : B * B.transpose = 1) :
    blockEmbedMatrix B * (blockEmbedMatrix B).transpose = 1 := by
  rw [blockEmbedMatrix_transpose, ← blockEmbedMatrix_mul, hB, blockEmbedMatrix_one]

section
set_option maxHeartbeats 800000
private lemma blockEmbedMatrix_det {m : ℕ} (B : Matrix (Fin m) (Fin m) ℝ) :
    (blockEmbedMatrix B).det = B.det := by
  -- Use the orthogonality + topological argument:
  -- det(blockEmbedMatrix B) = det(B) because the map B ↦ blockEmbedMatrix B
  -- satisfies blockEmbedMatrix(AB) = blockEmbedMatrix(A) * blockEmbedMatrix(B)
  -- and blockEmbedMatrix(1) = 1, so det ∘ blockEmbedMatrix is a group homomorphism.
  -- More directly: expand det along the first row.
  -- det(blockEmbed B) = det(B) via multiplicativity
  -- blockEmbed(1) = 1, so det(blockEmbed(1)) = 1 = det(1).
  -- blockEmbed(AB) = blockEmbed(A) * blockEmbed(B) implies
  -- det(blockEmbed(AB)) = det(blockEmbed(A)) * det(blockEmbed(B)).
  -- But we prove it directly by expansion along the first row.
  rw [Matrix.det_succ_row_zero]
  -- After expansion: sum over j : Fin (m+1) of (-1)^j * A(0,j) * det(minor)
  -- Split sum: first term (j=0) + rest
  rw [Fin.sum_univ_succ]
  -- j=0 term: (-1)^0 * 1 * det(minor) = det(minor)
  simp only [Fin.val_zero, pow_zero, one_mul, blockEmbedMatrix_zero_zero]
  -- j ≥ 1 terms all vanish because blockEmbedMatrix B 0 j.succ = 0
  have hrest : (∑ j : Fin m, (-1) ^ (j.succ : Fin (m + 1)).val *
      blockEmbedMatrix B 0 j.succ *
      ((blockEmbedMatrix B).submatrix Fin.succ j.succ.succAbove).det) = 0 :=
    Finset.sum_eq_zero (fun j _ => by simp [blockEmbedMatrix_zero_succ])
  rw [hrest, add_zero]; congr 1
end

/-- The block embedding SO(m) ↪ SO(m+1): B ↦ [1, 0; 0, B]. -/
private def blockEmbedSO {m : ℕ} (B : SpecialOrthogonalGroup m) :
    SpecialOrthogonalGroup (m + 1) :=
  ⟨blockEmbedMatrix B.val,
   blockEmbedMatrix_orthogonal B.val B.prop.1,
   by rw [blockEmbedMatrix_det]; exact B.prop.2⟩

private lemma blockEmbedSO_one {m : ℕ} :
    blockEmbedSO (⟨1, by simp [Matrix.transpose_one], by simp⟩ : SpecialOrthogonalGroup m) =
    ⟨1, by simp [Matrix.transpose_one], by simp⟩ := by
  apply Subtype.ext; exact blockEmbedMatrix_one

private lemma blockEmbedSO_continuous {m : ℕ} :
    Continuous (blockEmbedSO : SpecialOrthogonalGroup m → SpecialOrthogonalGroup (m + 1)) := by
  apply Continuous.subtype_mk
  apply continuous_matrix; intro i j
  show Continuous (fun B : SpecialOrthogonalGroup m => (blockEmbedMatrix B.val) i j)
  refine Fin.cases ?_ (fun i' => ?_) i <;> refine Fin.cases ?_ (fun j' => ?_) j
  · simp only [blockEmbedMatrix_zero_zero]; exact continuous_const
  · simp only [blockEmbedMatrix_zero_succ]; exact continuous_const
  · simp only [blockEmbedMatrix_succ_zero]; exact continuous_const
  · simp only [blockEmbedMatrix_succ_succ]
    exact continuous_subtype_val.matrix_elem i' j'

/-- If Joined 1 B in SO(m), then Joined 1 (blockEmbedSO B) in SO(m+1). -/
private lemma blockEmbedSO_joined {m : ℕ} {B : SpecialOrthogonalGroup m}
    (hB : Joined (⟨1, by simp [Matrix.transpose_one], by simp⟩ : SpecialOrthogonalGroup m) B) :
    Joined (⟨1, by simp [Matrix.transpose_one], by simp⟩ : SpecialOrthogonalGroup (m + 1))
           (blockEmbedSO B) := by
  obtain ⟨p⟩ := hB
  rw [← blockEmbedSO_one]
  exact ⟨p.map blockEmbedSO_continuous⟩

/-!
### Extracting the lower-right block

If C ∈ SO(m+1) has first column = e₀, then C = blockEmbedSO(B) for B ∈ SO(m).
-/

/-- Given C ∈ SO(m+1) with first column e₀, its first row is also e₀ᵀ.
    This follows from CᵀC = I. -/
private lemma first_col_implies_first_row {m : ℕ} (C : SpecialOrthogonalGroup (m + 1))
    (hcol : ∀ i : Fin (m + 1), C.val i 0 = if i = 0 then 1 else 0) :
    ∀ j : Fin (m + 1), C.val 0 j = if j = 0 then 1 else 0 := by
  intro j
  have hTOC : C.val.transpose * C.val = 1 := mul_eq_one_comm.mp C.prop.1
  have h0j := congr_fun (congr_fun hTOC 0) j
  simp only [Matrix.mul_apply, Matrix.transpose_apply, Matrix.one_apply] at h0j
  -- h0j : ∑ x, C x 0 * C x j = if 0 = j then 1 else 0
  -- The sum reduces to C(0,j) since C(k,0) = δ(k,0)
  have hsum : (∑ x, C.val x 0 * C.val x j) = C.val 0 j := by
    rw [Fin.sum_univ_succ]
    simp only [hcol, ite_true, one_mul]
    convert add_zero _
    apply Finset.sum_eq_zero; intro k _
    simp [hcol, Fin.succ_ne_zero]
  rw [hsum] at h0j
  -- h0j : C 0 j = if 0 = j then 1 else 0
  rw [h0j]; simp only [eq_comm]

/-- If C ∈ SO(m+1) has first column = e₀, then C = blockEmbedSO(B) for some B ∈ SO(m). -/
private lemma first_col_e0_eq_blockEmbed {m : ℕ} (C : SpecialOrthogonalGroup (m + 1))
    (hcol : ∀ i : Fin (m + 1), C.val i 0 = if i = 0 then 1 else 0) :
    ∃ B : SpecialOrthogonalGroup m, C = blockEmbedSO B := by
  have hrow := first_col_implies_first_row C hcol
  -- The lower-right block B = C[1:, 1:]
  set B : Matrix (Fin m) (Fin m) ℝ := fun i j => C.val i.succ j.succ
  -- B is orthogonal
  have hBorth : B * B.transpose = 1 := by
    ext i j
    simp only [Matrix.mul_apply, Matrix.transpose_apply, B, Matrix.one_apply]
    have hOT : C.val * C.val.transpose = 1 := C.prop.1
    have := congr_fun (congr_fun hOT i.succ) j.succ
    simp only [Matrix.mul_apply, Matrix.transpose_apply, Matrix.one_apply] at this
    rw [Fin.sum_univ_succ] at this
    simp only [hcol, Fin.succ_ne_zero, ite_false, zero_mul, zero_add] at this
    convert this using 1 <;> first | rfl | simp [Fin.succ_inj]
  -- det B = 1
  have hBdet : B.det = 1 := by
    have hCeq : C.val = blockEmbedMatrix B := by
      ext i j
      refine Fin.cases ?_ (fun i' => ?_) i <;> refine Fin.cases ?_ (fun j' => ?_) j
      · simp [hrow]
      · simp [hrow, Fin.succ_ne_zero]
      · simp [hcol, Fin.succ_ne_zero]
      · rfl
    have := C.prop.2; rw [hCeq, blockEmbedMatrix_det] at this; exact this
  exact ⟨⟨B, hBorth, hBdet⟩,
    Subtype.ext (by
      ext i j
      refine Fin.cases ?_ (fun i' => ?_) i <;> refine Fin.cases ?_ (fun j' => ?_) j
      · simp [blockEmbedSO, hrow]
      · simp [blockEmbedSO, hrow, Fin.succ_ne_zero]
      · simp [blockEmbedSO, hcol, Fin.succ_ne_zero]
      · rfl)⟩

/-!
### Givens column elimination

For the SO(n) connectivity proof, we iteratively apply Givens rotations
G(0, k, θ_k) for k = 1, ..., n-1 to zero out the first column.
Each rotation is Joined to 1, and the result has first column e₀.
-/

/-- Givens zeroing: for a, b with a² + b² > 0, there exists θ such that
    cos θ · a + sin θ · b = √(a² + b²)  and  -sin θ · a + cos θ · b = 0. -/
private lemma givens_zero_entry (a b : ℝ) (hab : 0 < a ^ 2 + b ^ 2) :
    ∃ θ : ℝ, Real.cos θ * a + Real.sin θ * b = Real.sqrt (a ^ 2 + b ^ 2) ∧
             -(Real.sin θ) * a + Real.cos θ * b = 0 := by
  set r := Real.sqrt (a ^ 2 + b ^ 2)
  have hr_pos : 0 < r := Real.sqrt_pos_of_pos hab
  have hr_sq : r ^ 2 = a ^ 2 + b ^ 2 := Real.sq_sqrt (le_of_lt hab)
  have hunit : (a / r) ^ 2 + (b / r) ^ 2 = 1 := by
    field_simp; linarith [hr_sq]
  obtain ⟨θ, hcos, hsin⟩ := exists_angle_of_unit_circle (a / r) (b / r) hunit
  exact ⟨θ,
    by rw [hcos, hsin]; field_simp; linarith [hr_sq],
    by rw [hcos, hsin]; ring⟩

section
set_option maxHeartbeats 400000
set_option maxRecDepth 4096

/-- After applying G(0, k, θ) to C, entry (0, 0) becomes cos θ · C(0,0) - sin θ · C(k,0). -/
private lemma givens_mul_entry_00 {m : ℕ} (k : Fin (m + 1)) (hk : (0 : Fin (m + 1)) ≠ k)
    (θ : ℝ) (C : Matrix (Fin (m + 1)) (Fin (m + 1)) ℝ) :
    (givensRotation 0 k θ * C) 0 0 = Real.cos θ * C 0 0 - Real.sin θ * C k 0 := by
  simp only [Matrix.mul_apply]
  rw [finsum_pair hk (fun j => givensRotation (0 : Fin (m + 1)) k θ 0 j * C j 0)
    (fun j hj0 hjk => by
      have : givensRotation (0 : Fin (m + 1)) k θ 0 j = 0 := by
        unfold givensRotation; simp [hj0, hjk, hk, Ne.symm hk, Ne.symm hj0, Ne.symm hjk]
      simp [this])]
  unfold givensRotation; simp [hk, Ne.symm hk]; ring

/-- After applying G(0, k, θ) to C, entry (k, 0) becomes sin θ · C(0,0) + cos θ · C(k,0). -/
private lemma givens_mul_entry_k0 {m : ℕ} (k : Fin (m + 1)) (hk : (0 : Fin (m + 1)) ≠ k)
    (θ : ℝ) (C : Matrix (Fin (m + 1)) (Fin (m + 1)) ℝ) :
    (givensRotation 0 k θ * C) k 0 = Real.sin θ * C 0 0 + Real.cos θ * C k 0 := by
  simp only [Matrix.mul_apply]
  rw [finsum_pair hk (fun j => givensRotation (0 : Fin (m + 1)) k θ k j * C j 0)
    (fun j hj0 hjk => by
      have : givensRotation (0 : Fin (m + 1)) k θ k j = 0 := by
        unfold givensRotation; simp [hj0, hjk, hk, Ne.symm hk, Ne.symm hj0, Ne.symm hjk]
      simp [this])]
  unfold givensRotation; simp [hk, Ne.symm hk]

/-- G(0, k, θ) preserves entries (i, 0) for i ∉ {0, k}. -/
private lemma givens_mul_preserves_col0 {m : ℕ} (k : Fin (m + 1))
    (hk : (0 : Fin (m + 1)) ≠ k)
    (θ : ℝ) (C : Matrix (Fin (m + 1)) (Fin (m + 1)) ℝ) (i : Fin (m + 1))
    (hi0 : i ≠ 0) (hik : i ≠ k) :
    (givensRotation 0 k θ * C) i 0 = C i 0 := by
  simp only [Matrix.mul_apply]
  have hG : ∀ j, j ≠ i → givensRotation (0 : Fin (m + 1)) k θ i j * C j 0 = 0 := by
    intro j hji; unfold givensRotation; simp [hi0, hik, hji, Ne.symm hji]
  have hGi : givensRotation (0 : Fin (m + 1)) k θ i i = 1 := by
    unfold givensRotation; simp [hi0, hik]
  rw [Finset.sum_eq_single i (fun j _ hji => hG j hji)
    (fun h => absurd (Finset.mem_univ i) h)]
  simp [hGi]

end

/-- Every element of SO(n) is Joined to I, proved by induction on n.

    **Base cases:**
    - SO(0): subsingleton (no indices).
    - SO(1): every 1×1 orthogonal matrix with det 1 equals [1].
    - SO(2): every element is a single Givens rotation G(0,1,θ).

    **Inductive step (n ≥ 3):** Given C ∈ SO(n), apply Givens rotations
    G(0,n-1,θ_{n-1}), ..., G(0,1,θ₁) to reduce the first column of C to e₀.
    The resulting matrix G·C has first column (1,0,...,0), so its lower-right
    (n-1)×(n-1) block B is in SO(n-1). By induction, B is Joined to I.
    Embedding B back to SO(n) and composing with the Givens rotation paths
    shows C is Joined to I.

    References:
    - Golub & Van Loan, Matrix Computations, §5.1 (Givens rotations)
    - Bröcker & tom Dieck, Representations of Compact Lie Groups, Prop. I.3.10 -/
private lemma so_joined_all :
    ∀ n : ℕ, ∀ C : SpecialOrthogonalGroup n,
      Joined (⟨1, by simp [Matrix.transpose_one], by simp⟩ : SpecialOrthogonalGroup n) C := by
  intro n
  -- We use strong induction on n (via Nat.strongRecOn pattern)
  -- Base cases: n ≤ 1 (subsingleton), n = 2 (Givens rotation)
  -- Inductive step: n ≥ 3, reduce to SO(n-1) via column elimination
  suffices key : ∀ k : ℕ, ∀ C : SpecialOrthogonalGroup k,
      Joined (⟨1, by simp [Matrix.transpose_one], by simp⟩ : SpecialOrthogonalGroup k) C from
    fun C => key n C
  intro k
  induction k using Nat.strongRecOn with
  | ind k ih =>
  intro C
  match k with
  | 0 =>
    -- SO(0): subsingleton
    have : C = ⟨1, by simp [Matrix.transpose_one], by simp⟩ := by
      apply Subtype.ext; ext i; exact Fin.elim0 i
    rw [this]
  | 1 =>
    -- SO(1): singleton
    have hC : C = ⟨1, by simp [Matrix.transpose_one], by simp⟩ := by
      apply Subtype.ext; ext i j; fin_cases i; fin_cases j
      have := C.prop.2; simp at this; exact this
    rw [hC]
  | 2 =>
    -- SO(2): every element is a single Givens rotation
    set c := C.val 0 0 with hc_def
    set s := C.val 1 0 with hs_def
    -- First column is a unit vector: c² + s² = 1
    have hcs : c ^ 2 + s ^ 2 = 1 := by
      have hOT : C.val.transpose * C.val = 1 := mul_eq_one_comm.mp C.prop.1
      have h00 := congr_fun (congr_fun hOT 0) (0 : Fin 2)
      simp only [Matrix.mul_apply, Matrix.transpose_apply, Matrix.one_apply,
        ite_true, Fin.sum_univ_two] at h00
      nlinarith [sq_nonneg c, sq_nonneg s]
    obtain ⟨θ, hcos, hsin⟩ := exists_angle_of_unit_circle c s hcs
    -- Extract orthogonality between columns 0 and 1
    have h_orth : c * C.val 0 1 + s * C.val 1 1 = 0 := by
      have hOT : C.val.transpose * C.val = 1 := mul_eq_one_comm.mp C.prop.1
      have h01 := congr_fun (congr_fun hOT 0) (1 : Fin 2)
      simp only [Matrix.mul_apply, Matrix.transpose_apply, Matrix.one_apply,
        Fin.sum_univ_two, Fin.isValue, Fin.val_zero, Fin.val_one] at h01
      norm_num at h01
      linarith
    -- Extract determinant
    have h_det : c * C.val 1 1 - C.val 0 1 * s = 1 := by
      have := C.prop.2; simp only [Matrix.det_fin_two] at this; linarith
    -- Solve for C(0,1) and C(1,1) via Cramer's rule
    -- Key: from 2×2 system c*x + s*y = 0 and c*y - x*s = 1 with c²+s²=1,
    -- we get x = -s, y = c by multiplying and adding.
    have h01 : C.val 0 1 = -(Real.sin θ) := by
      -- c * (c*x + s*y) = 0 gives c²x + csy = 0
      have hA : c * (c * C.val 0 1 + s * C.val 1 1) = 0 := by rw [h_orth]; ring
      -- (-s) * (c*y - x*s - 1) = 0 gives -csy + s²x + s = 0 → s²x = csy - s
      -- Combine: (c²+s²)x + s = 0
      have hB : s * (c * C.val 1 1 - C.val 0 1 * s) = s := by rw [h_det]; ring
      have : (c ^ 2 + s ^ 2) * C.val 0 1 = -s := by ring_nf; ring_nf at hA hB; linarith
      rw [hcs, one_mul] at this; rw [this, hsin]
    have h11 : C.val 1 1 = Real.cos θ := by
      have hA : s * (c * C.val 0 1 + s * C.val 1 1) = 0 := by rw [h_orth]; ring
      have hB : c * (c * C.val 1 1 - C.val 0 1 * s) = c := by rw [h_det]; ring
      have : (c ^ 2 + s ^ 2) * C.val 1 1 = c := by ring_nf; ring_nf at hA hB; linarith
      rw [hcs, one_mul] at this; rw [this, hcos]
    -- C equals the Givens rotation
    have hCeq : C.val = givensRotation 0 1 θ := by
      ext i j; fin_cases i <;> fin_cases j <;>
        simp [givensRotation, c, s, hcos, hsin, h01, h11]
    have hpq : (0 : Fin 2) ≠ 1 := by omega
    rw [show C = givensRotationSO 0 1 hpq θ from Subtype.ext hCeq]
    exact ⟨givensPath 0 1 hpq θ⟩
  | (n + 3) =>
    -- SO(n+3): inductive step via Givens column elimination + block decomposition
    -- Strategy: Zero out first column below (0,0), extract block, apply IH
    --
    -- Step 1: Column elimination lemma
    -- For each entry k = 1, ..., n+2 in the first column, apply G(0,k,-θ) to zero it out.
    -- (We use -θ because our givensRotation convention has (q,p)=sinθ, so
    --  (G*C)(k,0) = sin θ * C(0,0) + cos θ * C(k,0); using -θ gives
    --  -sin θ * C(0,0) + cos θ * C(k,0) = 0 by givens_zero_entry.)
    suffices hcol_elim : ∀ D : SpecialOrthogonalGroup (n + 3),
        ∃ G : SpecialOrthogonalGroup (n + 3),
          Joined (⟨1, by simp [Matrix.transpose_one], by simp⟩) G ∧
          (∀ i : Fin (n + 3), (G * D).val i 0 = if i = 0 then 1 else 0) by
      obtain ⟨G, hGJ, hGcol⟩ := hcol_elim C
      obtain ⟨B, hGCeq⟩ := first_col_e0_eq_blockEmbed (G * C) hGcol
      have hBJ := ih (n + 2) (by omega) B
      rw [show C = G⁻¹ * (G * C) from by rw [inv_mul_cancel_left], hGCeq]
      exact joined_one_mul (joined_one_inv hGJ) (blockEmbedSO_joined hBJ)
    -- Prove column elimination by sub-induction on j (entries zeroed so far)
    intro D
    -- Sub-lemma: after zeroing entries 1..j, ∃ G Joined to 1 with those entries = 0
    -- and (G*D)(0,0) ≥ 0 (needed to resolve the ±1 ambiguity at the end).
    have hsub : ∀ j : ℕ, j ≤ n + 2 →
        ∃ G : SpecialOrthogonalGroup (n + 3),
          Joined (⟨1, by simp [Matrix.transpose_one], by simp⟩) G ∧
          (∀ i : Fin (n + 3), 1 ≤ i.val → i.val ≤ j → (G * D).val i 0 = 0) ∧
          0 ≤ (G * D).val 0 0 := by
      intro j
      induction j with
      | zero =>
        intro _
        -- Need 0 ≤ D(0,0). Not necessarily true! But we can apply a single Givens rotation.
        -- Actually, for j=0 we use G = I if D(0,0) ≥ 0, or G = G(0,1,π) if D(0,0) < 0.
        -- G(0,1,π) flips sign of row 0 and row 1.
        -- Simpler: use G(0,1,-θ) where θ is chosen by givens_zero_entry for (D(0,0), D(1,0)).
        -- This gives (G*D)(0,0) = sqrt(D(0,0)²+D(1,0)²) ≥ 0 and (G*D)(1,0) = 0.
        -- But then we've already zeroed entry 1, not just entry 0.
        -- Let's handle j=0 more simply: we don't need any entries zeroed.
        by_cases h0 : 0 ≤ D.val 0 0
        · exact ⟨1, Joined.refl _, fun _ h1 h2 => absurd h2 (by omega), by simpa⟩
        · push_neg at h0
          -- Apply G(0, 1, π) to flip the sign
          have h01 : (0 : Fin (n + 3)) ≠ ⟨1, by omega⟩ := by simp [Fin.ext_iff]
          set Gflip := givensRotationSO 0 ⟨1, by omega⟩ h01 Real.pi
          have hflipJ : Joined (⟨1, by simp [Matrix.transpose_one], by simp⟩) Gflip :=
            ⟨givensPath 0 ⟨1, by omega⟩ h01 Real.pi⟩
          refine ⟨Gflip, hflipJ, fun _ h1 h2 => absurd h2 (by omega), ?_⟩
          -- (Gflip * D)(0,0) = cos π * D(0,0) - sin π * D(1,0) = -D(0,0) > 0
          have hval : (Gflip * D).val 0 0 =
              (givensRotation (0 : Fin (n + 3)) ⟨1, by omega⟩ Real.pi * D.val) 0 0 := rfl
          rw [hval, givens_mul_entry_00 ⟨1, by omega⟩ h01 Real.pi D.val]
          simp only [Real.cos_pi, Real.sin_pi]; linarith
      | succ j' ihj =>
        intro hj
        obtain ⟨G', hG'J, hG'zero, hG'pos⟩ := ihj (by omega)
        set idx : Fin (n + 3) := ⟨j' + 1, by omega⟩
        set a := (G' * D).val 0 0
        set b := (G' * D).val idx 0
        by_cases hb : b = 0
        · exact ⟨G', hG'J, fun i h1 hi => by
            rcases Nat.eq_or_lt_of_le hi with heq | hlt
            · have : i = idx := Fin.ext heq; subst this; exact hb
            · exact hG'zero i h1 (by omega), hG'pos⟩
        · -- b ≠ 0: apply G(0, idx, -θ) where θ comes from givens_zero_entry
          have hab : 0 < a ^ 2 + b ^ 2 := by positivity
          obtain ⟨θ, hcos_eq, hsin_eq⟩ := givens_zero_entry a b hab
          have h0idx : (0 : Fin (n + 3)) ≠ idx := by simp [idx]
          set Gk := givensRotationSO 0 idx h0idx (-θ)
          have hGkJ : Joined (⟨1, by simp [Matrix.transpose_one], by simp⟩) Gk :=
            ⟨givensPath 0 idx h0idx (-θ)⟩
          have hGk_mul : (Gk * G' * D).val = Gk.val * (G' * D).val :=
            Matrix.mul_assoc Gk.val G'.val D.val
          refine ⟨Gk * G', joined_one_mul hGkJ hG'J, fun i h1 hi => ?_, ?_⟩
          · -- Show (Gk * G' * D)(i, 0) = 0 for 1 ≤ i ≤ j'+1
            change (Gk * G' * D).val i 0 = 0
            rw [hGk_mul]
            change (givensRotation 0 idx (-θ) * (G' * D).val) i 0 = 0
            rcases Nat.eq_or_lt_of_le hi with heq | hlt
            · -- i = idx: the entry we're zeroing
              have : i = idx := Fin.ext heq; subst this
              rw [givens_mul_entry_k0 idx h0idx (-θ) (G' * D).val]
              simp only [Real.sin_neg, Real.cos_neg, neg_mul]; linarith
            · -- i < idx: already zeroed, preserved by G
              have hi0' : i ≠ (0 : Fin (n + 3)) := by
                intro h; subst h; simp at h1
              have hiidx : i ≠ idx := by
                intro h; subst h; exact absurd hlt (Nat.not_lt.mpr (Nat.le_refl _))
              rw [givens_mul_preserves_col0 idx h0idx (-θ) (G' * D).val i hi0' hiidx]
              exact hG'zero i h1 (Nat.le_of_lt_succ hlt)
          · -- (Gk * G' * D)(0,0) = sqrt(a² + b²) ≥ 0
            change 0 ≤ (Gk * G' * D).val 0 0
            rw [hGk_mul]
            change 0 ≤ (givensRotation 0 idx (-θ) * (G' * D).val) 0 0
            rw [givens_mul_entry_00 idx h0idx (-θ) (G' * D).val]
            simp only [Real.cos_neg, Real.sin_neg, neg_neg, neg_mul, sub_neg_eq_add]
            -- cos θ * a + sin θ * b = sqrt(a² + b²) ≥ 0
            rw [hcos_eq]; exact Real.sqrt_nonneg _
    -- Apply hsub with j = n+2 to get G zeroing entries 1..n+2, with (G*D)(0,0) ≥ 0
    obtain ⟨G, hGJ, hGzero, hGpos⟩ := hsub (n + 2) (le_refl _)
    refine ⟨G, hGJ, fun i => ?_⟩
    split_ifs with hi
    · -- i = 0: show (G*D)(0,0) = 1 using unit norm + non-negativity
      subst hi
      -- First column has unit norm: ∑ k, (G*D)(k,0)² = 1
      have hOT : (G * D).val.transpose * (G * D).val = 1 :=
        mul_eq_one_comm.mp (G * D).prop.1
      have h00 := congr_fun (congr_fun hOT 0) 0
      simp only [Matrix.mul_apply, Matrix.transpose_apply, Matrix.one_apply, ite_true] at h00
      rw [Fin.sum_univ_succ] at h00
      -- All entries k ≥ 1 are zero
      have hrest : ∀ k : Fin (n + 2),
          (G * D).val k.succ 0 * (G * D).val k.succ 0 = 0 := by
        intro k
        have h1 : (1 : ℕ) ≤ (k.succ : Fin (n + 3)).val := by simp [Fin.val_succ]
        have h2 : (k.succ : Fin (n + 3)).val ≤ n + 2 := by
          simp [Fin.val_succ]; exact Nat.lt_succ_iff.mp k.isLt
        simp [hGzero k.succ h1 h2]
      simp only [Finset.sum_eq_zero (fun k _ => hrest k), add_zero] at h00
      -- h00 : (G*D)(0,0)² = 1, hGpos : 0 ≤ (G*D)(0,0)
      nlinarith [sq_nonneg ((G * D).val 0 0)]
    · -- i ≠ 0: entry (G*D)(i,0) = 0
      have h1 : (1 : ℕ) ≤ i.val := Nat.one_le_iff_ne_zero.mpr (Fin.val_ne_of_ne hi)
      have h2 : i.val ≤ n + 2 := by exact Nat.le_of_lt_succ i.isLt
      exact hGzero i h1 h2

/-- SO(n) is connected for n ≥ 1.

    **Proof:** Follows from `so_joined_all` which shows every element is path-connected
    to the identity via Givens rotation factorization.

    References:
    - Bröcker & tom Dieck, Representations of Compact Lie Groups, Prop. I.3.10
    - Golub & Van Loan, Matrix Computations, §5.1 (Givens rotations) -/
private theorem so_connected (n : ℕ) (_hn : 1 ≤ n) :
    ConnectedSpace (SpecialOrthogonalGroup n) := by
  suffices PathConnectedSpace (SpecialOrthogonalGroup n) from
    PathConnectedSpace.connectedSpace
  constructor
  · exact ⟨⟨1, by simp [Matrix.transpose_one], by simp⟩⟩
  · intro A B
    exact (so_joined_all n A).symm.trans (so_joined_all n B)

end SOConnected

/-!
### Simplicity infrastructure

Key helper lemmas for proving that the classical groups have no proper
non-trivial connected closed normal subgroups.
-/

/-!
### SO(3) simplicity helpers

The key algebraic ingredients for proving SO(3) is simple as an abstract group.
The proof strategy:
1. Every R ∈ SO(3) with R ≠ I has eigenvalue 1 (via det(R-I) = 0).
2. By normality, if N contains one rotation by angle θ, it contains ALL
   rotations by angle θ (conjugation acts transitively on axes).
3. Products of two rotations by angle θ with appropriately chosen axes
   can produce rotations by any angle in [0, 2θ].
4. Iterating gives angles up to 2^k·θ, eventually reaching π.
5. Products of π-rotations generate all of SO(3).
-/

section SO3Simplicity

/-- For R ∈ SO(3), det(R - I) = 0, i.e., 1 is an eigenvalue.

    Proof: For R ∈ SO(n) with n odd, det(R-I) = det(Rᵀ)det(R-I) = det(RᵀR - Rᵀ)
    = det(I - Rᵀ) = det(I - R)ᵀ = det(I - R) = (-1)ⁿdet(R - I) = -det(R - I).
    So det(R - I) = 0. -/
private lemma so3_det_sub_one_eq_zero (R : SpecialOrthogonalGroup 3) :
    (R.val - 1).det = 0 := by
  have hort : R.val * R.val.transpose = 1 := R.prop.1
  have hdet : R.val.det = 1 := R.prop.2
  -- RᵀR = I (from R·Rᵀ=I via mul_eq_one_comm for square matrices)
  have hort' : R.val.transpose * R.val = 1 :=
    mul_eq_one_comm.mp hort
  -- Step 1: det(R-I) = det(Rᵀ)·det(R-I) = det(Rᵀ(R-I))
  --        = det(RᵀR - Rᵀ) = det(I - Rᵀ)
  have step1 : (R.val - 1).det = (1 - R.val.transpose).det := by
    have h : R.val.transpose.det * (R.val - 1).det =
        (1 - R.val.transpose).det := by
      rw [← Matrix.det_mul]; congr 1
      rw [Matrix.mul_sub, Matrix.mul_one, hort']
    have hdetT : R.val.transpose.det = 1 :=
      (Matrix.det_transpose _).trans hdet
    rw [hdetT, one_mul] at h; exact h
  -- Step 2: det(I-Rᵀ) = det((I-R)ᵀ) = det(I-R)
  have step2 : (1 - R.val.transpose).det = (1 - R.val).det := by
    have : (1 : Matrix (Fin 3) (Fin 3) ℝ) - R.val.transpose =
        ((1 : Matrix (Fin 3) (Fin 3) ℝ) - R.val).transpose := by
      simp [Matrix.transpose_sub, Matrix.transpose_one]
    rw [this, Matrix.det_transpose]
  -- Step 3: det(I-R) = (-1)³ det(R-I) = -det(R-I)
  have step3 : (1 - R.val).det = -(R.val - 1).det := by
    have : (1 : Matrix (Fin 3) (Fin 3) ℝ) - R.val =
        (-1 : ℝ) • (R.val - 1) := by
      ext i j; simp [Matrix.smul_apply, Matrix.sub_apply,
        Matrix.one_apply, mul_comm]
    rw [this, Matrix.det_smul, Fintype.card_fin]; norm_num
  -- Combine: det(R-I) = -det(R-I), so 2·det(R-I) = 0
  linarith [step1, step2, step3]

/-- An explicit Givens rotation (rotation in the (0,1)-plane by angle θ) as an SO(3) element.
    This is the standard z-axis rotation matrix. -/
private def givensRotation12 (θ : ℝ) : SpecialOrthogonalGroup 3 :=
  givensRotationSO (0 : Fin 3) (1 : Fin 3) (by decide) θ

/-- Conjugation in SO(3) preserves the trace.
    This is immediate from trace(gRg⁻¹) = trace(R). -/
private lemma so3_trace_conj (R g : SpecialOrthogonalGroup 3) :
    Matrix.trace (g * R * g⁻¹).val = Matrix.trace R.val := by
  -- g⁻¹.val = g.valᵀ (for orthogonal matrices, inverse = transpose)
  have hinv : (g⁻¹ : SpecialOrthogonalGroup 3).val =
      g.val.transpose := by
    show star g.val = g.val.transpose
    exact Matrix.conjTranspose_eq_transpose_of_trivial g.val
  -- Expand group multiplication to matrix multiplication
  change Matrix.trace (g.val * R.val * (g⁻¹).val) =
    Matrix.trace R.val
  rw [hinv]
  -- trace(g·R·gᵀ) = trace(gᵀ·(g·R)) by trace_mul_comm
  rw [Matrix.trace_mul_comm]
  -- gᵀ·(g·R) = (gᵀ·g)·R = I·R = R
  rw [← Matrix.mul_assoc, mul_eq_one_comm.mp g.prop.1,
    Matrix.one_mul]

/-- The trace of a Givens rotation G₁₂(θ) is 1 + 2cos(θ). -/
private lemma so3_trace_givens12 (θ : ℝ) :
    Matrix.trace (givensRotation12 θ).val = 1 + 2 * Real.cos θ := by
  -- Unfold to the raw Givens rotation matrix
  show Matrix.trace (givensRotation (0 : Fin 3) (1 : Fin 3) θ) = 1 + 2 * Real.cos θ
  -- Trace = ∑ i : Fin 3, M i i
  simp only [Matrix.trace, Matrix.diag_apply, Fin.sum_univ_three]
  -- Compute each diagonal entry directly
  have h0 : givensRotation (0 : Fin 3) (1 : Fin 3) θ 0 0 = Real.cos θ := by
    simp [givensRotation]
  have h1 : givensRotation (0 : Fin 3) (1 : Fin 3) θ 1 1 = Real.cos θ := by
    simp [givensRotation]
  have h2 : givensRotation (0 : Fin 3) (1 : Fin 3) θ 2 2 = 1 := by
    simp [givensRotation]
  rw [h0, h1, h2]; ring

/-- The canonical x-axis π-rotation: diag(1, -1, -1) = rotation by π around e₁.
    This is givensRotation23(π), i.e., rotation by π in the (1,2)-plane. -/
private def piRotX : SpecialOrthogonalGroup 3 :=
  givensRotationSO (1 : Fin 3) (2 : Fin 3) (by decide) Real.pi

/-- The canonical z-axis π-rotation: diag(-1, -1, 1) = rotation by π around e₃.
    This is givensRotation12(π), i.e., rotation by π in the (0,1)-plane. -/
private def piRotZ : SpecialOrthogonalGroup 3 :=
  givensRotation12 Real.pi

/-- adj(M) = Mᵀ for orthogonal M with det 1: both are right inverses of the
    invertible M, hence equal. -/
private lemma adjugate_eq_transpose_of_so' {n : ℕ} (M : Matrix (Fin n) (Fin n) ℝ)
    (hort : M * M.transpose = 1) (hdet : M.det = 1) :
    M.adjugate = M.transpose := by
  have h1 : M * M.adjugate = 1 := by rw [Matrix.mul_adjugate, hdet, one_smul]
  have hort' : M.transpose * M = 1 :=
    (mul_eq_one_comm (M := Matrix (Fin n) (Fin n) ℝ)).mp hort
  calc M.adjugate
    _ = 1 * M.adjugate := by rw [Matrix.one_mul]
    _ = (M.transpose * M) * M.adjugate := by rw [hort']
    _ = M.transpose * (M * M.adjugate) := by rw [Matrix.mul_assoc]
    _ = M.transpose * 1 := by rw [h1]
    _ = M.transpose := by rw [Matrix.mul_one]

/-- Sum of real squares = 0 implies all terms are 0. -/
private lemma sum_sq_zero_implies_all_zero' {ι : Type*} [Fintype ι]
    (f : ι → ℝ) (h : ∑ i, f i ^ 2 = 0) : ∀ i, f i = 0 := by
  intro i
  have hi : f i ^ 2 ≤ ∑ j, f j ^ 2 :=
    Finset.single_le_sum (fun j _ => sq_nonneg (f j)) (Finset.mem_univ i)
  have : f i ^ 2 = 0 := le_antisymm (by linarith) (sq_nonneg _)
  exact pow_eq_zero_iff (by norm_num : 2 ≠ 0) |>.mp this

set_option maxHeartbeats 800000 in
/-- For R ∈ SO(3) with trace(R) = -1, R² = I.

    **Proof:** A π-rotation is a symmetric matrix. Indeed:
    1. Newton's identity for 3×3 gives trace(M²) = trace(M)² - 2·trace(adj M).
    2. For SO(3): adj(M) = Mᵀ (both are right inverses), so trace(adj M) = trace(M) = -1.
    3. Hence trace(M²) = 1 - 2·(-1) = 3.
    4. The Frobenius norm ||M - Mᵀ||² = 2·∑M_{ij}² - 2·trace(M²) = 6 - 6 = 0.
    5. So M = Mᵀ (symmetric), and M² = M·Mᵀ = I. -/
private lemma so3_trace_neg1_sq_eq_one (R : SpecialOrthogonalGroup 3)
    (htr : Matrix.trace R.val = -1) :
    R.val * R.val = 1 := by
  set M := R.val with hM_def
  have hort : M * M.transpose = 1 := R.prop.1
  have hdet : M.det = 1 := R.prop.2
  -- Suffices to show M is symmetric (M = Mᵀ): then M*M = M*Mᵀ = I
  suffices hsymm : M = M.transpose by
    rw [show M * M = M * M.transpose from by rw [← hsymm]]; exact hort
  -- adj(M) = Mᵀ
  have hadj := adjugate_eq_transpose_of_so' M hort hdet
  have htr_adj : Matrix.trace M.adjugate = -1 := by
    rw [hadj, Matrix.trace_transpose, htr]
  -- Newton identity for 3×3: trace(M²) = trace(M)² - 2·trace(adj M)
  have newton : Matrix.trace (M * M) =
      Matrix.trace M ^ 2 - 2 * Matrix.trace M.adjugate := by
    have hadj3 := Matrix.adjugate_fin_three M
    simp only [Matrix.trace, Matrix.diag_apply, Matrix.mul_apply, Fin.sum_univ_three]
    have ha00 : M.adjugate 0 0 = M 1 1 * M 2 2 - M 1 2 * M 2 1 := by rw [hadj3]; simp
    have ha11 : M.adjugate 1 1 = M 0 0 * M 2 2 - M 0 2 * M 2 0 := by rw [hadj3]; simp
    have ha22 : M.adjugate 2 2 = M 0 0 * M 1 1 - M 0 1 * M 1 0 := by rw [hadj3]; simp
    rw [ha00, ha11, ha22]; ring
  -- trace(M²) = 3
  have htr_sq : Matrix.trace (M * M) = 3 := by rw [newton, htr, htr_adj]; ring
  -- ∑_{ij} M(i,j)² = 3 (from row orthonormality)
  have hfrob_sq : ∑ i : Fin 3, ∑ j : Fin 3, M i j ^ 2 = 3 := by
    have : ∀ i : Fin 3, (∑ j : Fin 3, M i j ^ 2 : ℝ) = 1 := by
      intro i
      have h := congr_fun (congr_fun hort i) i
      simp only [Matrix.mul_apply, Matrix.transpose_apply, Matrix.one_apply, ite_true] at h
      convert h using 1; congr 1; ext j; ring
    simp only [Fin.sum_univ_three] at this ⊢; linarith [this 0, this 1, this 2]
  -- ||M - Mᵀ||² = 2·∑M_{ij}² - 2·trace(M²) = 6 - 6 = 0
  have hfrob_diff : ∑ i : Fin 3, ∑ j : Fin 3, (M i j - M j i) ^ 2 = 0 := by
    have hexp : ∑ i : Fin 3, ∑ j : Fin 3, (M i j - M j i) ^ 2 =
        2 * (∑ i, ∑ j, M i j ^ 2) - 2 * Matrix.trace (M * M) := by
      simp only [Matrix.trace, Matrix.diag_apply, Matrix.mul_apply, Fin.sum_univ_three]; ring
    rw [hexp, hfrob_sq, htr_sq]; ring
  -- Extract: M(i,j) = M(j,i) for all i,j
  ext i j; simp only [Matrix.transpose_apply]
  have hnn : ∀ i' : Fin 3, 0 ≤ ∑ j' : Fin 3, (M i' j' - M j' i') ^ 2 :=
    fun i' => Finset.sum_nonneg fun k _ => sq_nonneg _
  have h3 : ∑ j' : Fin 3, (M i j' - M j' i) ^ 2 = 0 := by
    have h_le := Finset.single_le_sum (fun k _ => hnn k) (Finset.mem_univ i)
    linarith [hnn i]
  exact sub_eq_zero.mp (sum_sq_zero_implies_all_zero' _ h3 j)

/-- R ∈ SO(3) with trace = -1 is symmetric (R = Rᵀ). Extracted from the proof
    of so3_trace_neg1_sq_eq_one which establishes this as an intermediate step. -/
private lemma so3_trace_neg1_symmetric (R : SpecialOrthogonalGroup 3)
    (htr : Matrix.trace R.val = -1) :
    R.val = R.val.transpose := by
  set M := R.val with hM_def
  have hort : M * M.transpose = 1 := R.prop.1
  have hdet : M.det = 1 := R.prop.2
  have hadj := adjugate_eq_transpose_of_so' M hort hdet
  have htr_adj : Matrix.trace M.adjugate = -1 := by
    rw [hadj, Matrix.trace_transpose, htr]
  have newton : Matrix.trace (M * M) =
      Matrix.trace M ^ 2 - 2 * Matrix.trace M.adjugate := by
    have hadj3 := Matrix.adjugate_fin_three M
    simp only [Matrix.trace, Matrix.diag_apply, Matrix.mul_apply, Fin.sum_univ_three]
    have ha00 : M.adjugate 0 0 = M 1 1 * M 2 2 - M 1 2 * M 2 1 := by rw [hadj3]; simp
    have ha11 : M.adjugate 1 1 = M 0 0 * M 2 2 - M 0 2 * M 2 0 := by rw [hadj3]; simp
    have ha22 : M.adjugate 2 2 = M 0 0 * M 1 1 - M 0 1 * M 1 0 := by rw [hadj3]; simp
    rw [ha00, ha11, ha22]; ring
  have htr_sq : Matrix.trace (M * M) = 3 := by rw [newton, htr, htr_adj]; ring
  have hfrob_sq : ∑ i : Fin 3, ∑ j : Fin 3, M i j ^ 2 = 3 := by
    have : ∀ i : Fin 3, (∑ j : Fin 3, M i j ^ 2 : ℝ) = 1 := by
      intro i
      have h := congr_fun (congr_fun hort i) i
      simp only [Matrix.mul_apply, Matrix.transpose_apply, Matrix.one_apply, ite_true] at h
      convert h using 1; congr 1; ext j; ring
    simp only [Fin.sum_univ_three] at this ⊢; linarith [this 0, this 1, this 2]
  have hfrob_diff : ∑ i : Fin 3, ∑ j : Fin 3, (M i j - M j i) ^ 2 = 0 := by
    have hexp : ∑ i : Fin 3, ∑ j : Fin 3, (M i j - M j i) ^ 2 =
        2 * (∑ i, ∑ j, M i j ^ 2) - 2 * Matrix.trace (M * M) := by
      simp only [Matrix.trace, Matrix.diag_apply, Matrix.mul_apply, Fin.sum_univ_three]; ring
    rw [hexp, hfrob_sq, htr_sq]; ring
  ext i j; simp only [Matrix.transpose_apply]
  have hnn : ∀ i' : Fin 3, 0 ≤ ∑ j' : Fin 3, (M i' j' - M j' i') ^ 2 :=
    fun i' => Finset.sum_nonneg fun k _ => sq_nonneg _
  have h3 : ∑ j' : Fin 3, (M i j' - M j' i) ^ 2 = 0 := by
    have h_le := Finset.single_le_sum (fun k _ => hnn k) (Finset.mem_univ i)
    linarith [hnn i]
  exact sub_eq_zero.mp (sum_sq_zero_implies_all_zero' _ h3 j)

/-- R ∈ SO(3) with trace = -1 is IsHermitian (for real matrices, this is symmetry). -/
private lemma so3_trace_neg1_isHermitian (R : SpecialOrthogonalGroup 3)
    (htr : Matrix.trace R.val = -1) :
    R.val.IsHermitian := by
  show R.val.conjTranspose = R.val
  rw [Matrix.conjTranspose_eq_transpose_of_trivial]
  exact (so3_trace_neg1_symmetric R htr).symm

-- Givens elimination + Fin 3 case analysis needs extra heartbeats
set_option maxHeartbeats 1200000 in
/-- For R ∈ SO(3) with tr(R) = -1, R = 2uuᵀ - I where u is a unit vector
    in ker(R - I). Equivalently, gRgᵀ = 2(gu)(gu)ᵀ - I for any g ∈ SO(3).
    This means two π-rotations are conjugate iff there exists a rotation
    mapping one axis to the other.

    **Self-contained proof:** R symmetric + R² = I + trace = -1 implies
    R has eigenvalues {1, -1, -1}. From R² = I we get (R+I)(R-I) = 0,
    so im(R+I) ⊆ ker(R-I). Since trace(R+I) = 2 > 0, im(R+I) ≠ 0.
    Since R is symmetric, R+I is symmetric with eigenvalues {2,0,0},
    so rank(R+I) = 1. Thus ker(R-I) = im(R+I) is 1-dimensional.
    For any nonzero u ∈ ker(R-I) with ‖u‖ = 1: R·u = u and
    R acts as -I on u⊥ (2-dimensional). So R = 2uuᵀ - I.
    Then gRgᵀ = 2(gu)(gu)ᵀ - I. Setting gu = v (axis of S) gives gRgᵀ = S.
    SO(3) transitivity on unit vectors provides the required g. -/
private lemma so3_pi_rotations_conjugate (R S : SpecialOrthogonalGroup 3)
    (hR : Matrix.trace R.val = -1) (hS : Matrix.trace S.val = -1) :
    ∃ g : SpecialOrthogonalGroup 3, g * R * g⁻¹ = S := by
  -- Both R and S are involutions (R² = I, S² = I)
  have hR_inv := so3_trace_neg1_sq_eq_one R hR
  have hS_inv := so3_trace_neg1_sq_eq_one S hS
  -- Both are symmetric
  have hR_symm := so3_trace_neg1_symmetric R hR
  have hS_symm := so3_trace_neg1_symmetric S hS
  -- Key: both R and S are conjugate to piRotX.
  -- It suffices to show each is conjugate to piRotX in SO(3).
  suffices h : ∀ M : SpecialOrthogonalGroup 3, Matrix.trace M.val = -1 →
      ∃ g : SpecialOrthogonalGroup 3, g * M * g⁻¹ = piRotX by
    obtain ⟨gR, hgR⟩ := h R hR
    obtain ⟨gS, hgS⟩ := h S hS
    -- R = gR⁻¹ * piRotX * gR, S = gS⁻¹ * piRotX * gS
    -- g := gS⁻¹ * gR conjugates R to S
    refine ⟨gS⁻¹ * gR, ?_⟩
    -- gS⁻¹ * gR * R * (gS⁻¹ * gR)⁻¹ = gS⁻¹ * gR * R * gR⁻¹ * gS
    -- = gS⁻¹ * piRotX * gS = S
    have : gR * R * gR⁻¹ = piRotX := hgR
    have : gS * S * gS⁻¹ = piRotX := hgS
    rw [show (gS⁻¹ * gR)⁻¹ = gR⁻¹ * gS from by group]
    rw [show gS⁻¹ * gR * R * (gR⁻¹ * gS) =
        gS⁻¹ * (gR * R * gR⁻¹) * gS from by group]
    rw [hgR, show gS⁻¹ * piRotX * gS = gS⁻¹ * (gS * S * gS⁻¹) * gS from by rw [hgS]]
    group
  -- Now prove: every trace=-1 element in SO(3) is conjugate to piRotX.
  intro M hM
  have hM_inv := so3_trace_neg1_sq_eq_one M hM
  have hM_symm := so3_trace_neg1_symmetric M hM
  have hM_herm := so3_trace_neg1_isHermitian M hM
  -- Step 1: Each eigenvalue is ±1 (from M² = I via eigenvector argument)
  have hev_pm1 : ∀ i : Fin 3,
      hM_herm.eigenvalues i = 1 ∨ hM_herm.eigenvalues i = -1 := by
    intro i
    set ei := hM_herm.eigenvalues i
    set vi : Fin 3 → ℝ := ⇑(hM_herm.eigenvectorBasis i)
    have hne : vi ≠ 0 := by
      intro h
      exact hM_herm.eigenvectorBasis.orthonormal.ne_zero i
        (show hM_herm.eigenvectorBasis i = 0 from by ext k; exact congr_fun h k)
    have hev : M.val.mulVec vi = ei • vi := hM_herm.mulVec_eigenvectorBasis i
    have hev2 : M.val.mulVec (M.val.mulVec vi) = (ei * ei) • vi := by
      rw [hev, Matrix.mulVec_smul, hev, smul_smul]
    have hev_id : M.val.mulVec (M.val.mulVec vi) = vi := by
      rw [Matrix.mulVec_mulVec, hM_inv, Matrix.one_mulVec]
    have hsq : ei * ei = 1 := by
      have : (ei * ei - 1) • vi = 0 := by
        rw [sub_smul, one_smul, sub_eq_zero, ← hev2, hev_id]
      exact sub_eq_zero.mp (smul_eq_zero.mp this |>.resolve_right hne)
    exact sq_eq_one_iff.mp (by rw [sq]; exact hsq)
  -- Step 2: Sum of eigenvalues = trace = -1
  have hsum : ∑ i : Fin 3, hM_herm.eigenvalues i = -1 := by
    have h := hM_herm.trace_eq_sum_eigenvalues
    simp only [RCLike.ofReal_real_eq_id, id] at h
    linarith [hM]
  -- Step 3: Product of eigenvalues = det = 1
  have hprod : ∏ i : Fin 3, hM_herm.eigenvalues i = 1 := by
    have h := hM_herm.det_eq_prod_eigenvalues
    simp only [RCLike.ofReal_real_eq_id, id] at h
    linarith [M.prop.2]
  -- Step 4: Eigenvalues are (1,-1,-1) up to permutation
  -- (from ±1 values, sum=-1, product=1, there are exactly 3 values)
  set a := hM_herm.eigenvalues 0
  set b := hM_herm.eigenvalues 1
  set c := hM_herm.eigenvalues 2
  have ha := hev_pm1 0; have hb := hev_pm1 1; have hc := hev_pm1 2
  have habcsum : a + b + c = -1 := by
    have := hsum; simp [Fin.sum_univ_three] at this; linarith
  have habcprod : a * b * c = 1 := by
    have := hprod; simp [Fin.prod_univ_three] at this; linarith
  -- Step 5: Use M² = I + M symmetric + trace = -1 to construct conjugation.
  -- Strategy: find a +1 eigenvector u, then g ∈ SO(3) mapping u ↦ e₁ gives
  -- g·M·g⁻¹ = piRotX (because both are symmetric involutions fixing e₁ with tr=-1).

  -- From M² = I: (M+I)(M-I) = 0, so im(M+I) ⊆ ker(M-I) = (+1 eigenspace)
  set MI := M.val + (1 : Matrix (Fin 3) (Fin 3) ℝ)
  -- MI ≠ 0 (trace(MI) = -1 + 3 = 2)
  have hMI_ne : MI ≠ 0 := by
    intro heq
    have h1 : Matrix.trace MI = 2 := by
      show Matrix.trace (M.val + 1) = 2
      rw [Matrix.trace_add, hM, Matrix.trace_one]; norm_num
    rw [heq] at h1; simp [Matrix.trace] at h1
  -- M * (MI * v) = MI * v for all v (columns of MI are +1 eigenvectors)
  have hMI_ev : ∀ v, M.val.mulVec (MI.mulVec v) = MI.mulVec v := by
    intro v
    show M.val.mulVec ((M.val + 1).mulVec v) = (M.val + 1).mulVec v
    simp only [Matrix.add_mulVec, Matrix.one_mulVec, Matrix.mulVec_add,
      Matrix.mulVec_mulVec, hM_inv, Matrix.one_mulVec, add_comm]
  -- Find a nonzero column of MI
  obtain ⟨j₀, hj₀⟩ : ∃ j : Fin 3, MI.mulVec (Pi.single j 1) ≠ 0 := by
    by_contra hall; push_neg at hall; apply hMI_ne; ext i j
    have := congr_fun (hall j) i; rwa [Matrix.mulVec_single_one] at this
  set w := MI.mulVec (Pi.single j₀ 1)
  have hMw : M.val.mulVec w = w := hMI_ev _
  have hw_ne : w ≠ 0 := hj₀
  -- Normalize u using the Euclidean norm (dotProduct) rather than the sup norm,
  -- so that dotProduct u u = 1. This is essential for the SO(3) transitivity step.
  have hw_dot_pos : (0 : ℝ) < dotProduct w w := by
    simp only [dotProduct, Fin.sum_univ_three]
    have : w 0 ^ 2 + w 1 ^ 2 + w 2 ^ 2 > 0 := by
      by_contra h; push_neg at h
      have h0 : w 0 = 0 := by nlinarith [sq_nonneg (w 0), sq_nonneg (w 1), sq_nonneg (w 2)]
      have h1 : w 1 = 0 := by nlinarith [sq_nonneg (w 0), sq_nonneg (w 1), sq_nonneg (w 2)]
      have h2 : w 2 = 0 := by nlinarith [sq_nonneg (w 0), sq_nonneg (w 1), sq_nonneg (w 2)]
      exact hw_ne (funext fun i => by fin_cases i <;> assumption)
    nlinarith [sq_nonneg (w 0), sq_nonneg (w 1), sq_nonneg (w 2)]
  have hw_sqrt_pos : (0 : ℝ) < Real.sqrt (dotProduct w w) :=
    Real.sqrt_pos_of_pos hw_dot_pos
  set u := (Real.sqrt (dotProduct w w))⁻¹ • w
  have hu_dot : dotProduct u u = 1 := by
    -- u = s⁻¹ • w where s = √(dotProduct w w). So dotProduct u u = s⁻² * dot(w,w) = 1.
    have hs_ne : Real.sqrt (dotProduct w w) ≠ 0 := ne_of_gt hw_sqrt_pos
    have hfactor : dotProduct ((Real.sqrt (dotProduct w w))⁻¹ • w)
        ((Real.sqrt (dotProduct w w))⁻¹ • w) =
      (Real.sqrt (dotProduct w w))⁻¹ ^ 2 * dotProduct w w := by
      simp only [dotProduct, Pi.smul_apply, smul_eq_mul, Fin.sum_univ_three]; ring
    rw [hfactor]
    have hsq : Real.sqrt (dotProduct w w) ^ 2 = dotProduct w w :=
      Real.sq_sqrt (le_of_lt hw_dot_pos)
    rw [show (Real.sqrt (dotProduct w w))⁻¹ ^ 2 * dotProduct w w =
      dotProduct w w / Real.sqrt (dotProduct w w) ^ 2 from by ring]
    rw [hsq, div_self (ne_of_gt hw_dot_pos)]
  have hMu : M.val.mulVec u = u := by
    show M.val.mulVec ((Real.sqrt (dotProduct w w))⁻¹ • w) =
      (Real.sqrt (dotProduct w w))⁻¹ • w
    rw [Matrix.mulVec_smul, hMw]

  -- Main claim: if g ∈ SO(3) maps u to e₁, then gMg⁻¹ = piRotX
  suffices htrans : ∃ g : SpecialOrthogonalGroup 3,
      g.val.mulVec u = Pi.single (0 : Fin 3) 1 by
    obtain ⟨g, hgu⟩ := htrans; refine ⟨g, ?_⟩
    apply Subtype.ext
    -- In SO(3), g⁻¹ = gᵀ, so g * M * g⁻¹ = g.val * M.val * g.val.transpose
    change g.val * M.val * g.val.transpose = piRotX.val
    have hgTg : g.val.transpose * g.val = 1 := mul_eq_one_comm.mp g.prop.1
    -- g^T * e₁ = u (since g * u = e₁ and g is orthogonal)
    have hgT_e1 : g.val.transpose.mulVec (Pi.single (0 : Fin 3) 1) = u := by
      have hinj : Function.Injective g.val.mulVec := by
        intro x y hxy
        have h1 := congr_arg g.val.transpose.mulVec hxy
        rwa [Matrix.mulVec_mulVec, Matrix.mulVec_mulVec, hgTg,
          Matrix.one_mulVec, Matrix.one_mulVec] at h1
      apply hinj
      rw [Matrix.mulVec_mulVec, g.prop.1, Matrix.one_mulVec, hgu]
    -- Set B = g * M * g^T, show B = piRotX by entry analysis
    set B := g.val * M.val * g.val.transpose
    -- (1) B fixes e₁
    have hfix : B.mulVec (Pi.single (0 : Fin 3) 1) = Pi.single 0 1 := by
      show (g.val * M.val * g.val.transpose).mulVec (Pi.single 0 1) = Pi.single 0 1
      simp only [← Matrix.mulVec_mulVec]; rw [hgT_e1, hMu, hgu]
    -- (2) B is symmetric (since M is symmetric and g is orthogonal)
    have hBsymm : B = B.transpose := by
      show g.val * M.val * g.val.transpose =
        (g.val * M.val * g.val.transpose).transpose
      rw [show g.val * M.val * g.val.transpose =
        (g.val * M.val) * g.val.transpose from rfl,
        Matrix.transpose_mul, Matrix.transpose_transpose,
        Matrix.transpose_mul, ← hM_symm, ← Matrix.mul_assoc]
    -- (3) B² = I
    have hBsq : B * B = 1 := by
      show g.val * M.val * g.val.transpose *
        (g.val * M.val * g.val.transpose) = 1
      have : g.val * M.val * g.val.transpose *
          (g.val * M.val * g.val.transpose) =
          g.val * (M.val * (g.val.transpose * g.val) * M.val) *
          g.val.transpose := by simp only [Matrix.mul_assoc]
      rw [this, hgTg, Matrix.mul_one, hM_inv, Matrix.mul_one, g.prop.1]
    -- (4) trace B = -1
    have hBtr : Matrix.trace B = -1 := by
      show Matrix.trace (g.val * M.val * g.val.transpose) = -1
      rw [show g.val * M.val * g.val.transpose =
        (g.val * M.val) * g.val.transpose from rfl,
        Matrix.trace_mul_comm, ← Matrix.mul_assoc, hgTg, Matrix.one_mul]
      exact hM
    -- Extract entries from B * e₁ = e₁ (first column = e₁)
    have hB00 : B 0 0 = 1 := by
      have := congr_fun hfix (0 : Fin 3)
      simp [Matrix.mulVec, dotProduct, Pi.single, Fin.sum_univ_three] at this
      linarith
    have hB10 : B 1 0 = 0 := by
      have := congr_fun hfix (1 : Fin 3)
      simp [Matrix.mulVec, dotProduct, Pi.single, Fin.sum_univ_three] at this
      linarith
    have hB20 : B 2 0 = 0 := by
      have := congr_fun hfix (2 : Fin 3)
      simp [Matrix.mulVec, dotProduct, Pi.single, Fin.sum_univ_three] at this
      linarith
    -- From B symmetric: first row = first column
    have hB01 : B 0 1 = 0 := by
      have := congr_fun (congr_fun hBsymm 0) 1
      simp [Matrix.transpose_apply] at this; linarith [hB10]
    have hB02 : B 0 2 = 0 := by
      have := congr_fun (congr_fun hBsymm 0) 2
      simp [Matrix.transpose_apply] at this; linarith [hB20]
    have hB21_eq : B 2 1 = B 1 2 := by
      have := congr_fun (congr_fun hBsymm 1) 2
      simp [Matrix.transpose_apply] at this; exact this.symm
    -- From B² = I with known zeros:
    -- (1,1) entry: B11² + B12² = 1 (using B symmetric + B10 = 0)
    have hsq11 : B 1 1 ^ 2 + B 1 2 ^ 2 = 1 := by
      have h := congr_fun (congr_fun hBsq 1) 1
      simp [Matrix.mul_apply, Fin.sum_univ_three] at h
      rw [hB10, hB21_eq] at h; nlinarith
    -- (2,2) entry: B12² + B22² = 1
    have hsq22 : B 1 2 ^ 2 + B 2 2 ^ 2 = 1 := by
      have h := congr_fun (congr_fun hBsq 2) 2
      simp [Matrix.mul_apply, Fin.sum_univ_three] at h
      rw [hB20, hB21_eq] at h; nlinarith
    -- trace: B11 + B22 = -2
    have htr' : B 1 1 + B 2 2 = -2 := by
      have h := hBtr
      simp [Matrix.trace, Matrix.diag_apply, Fin.sum_univ_three] at h
      linarith [hB00]
    -- Deduce B11 = B22 = -1, B12 = 0
    have hB11_eq_B22 : B 1 1 = B 2 2 := by
      have : B 1 1 ^ 2 = B 2 2 ^ 2 := by linarith
      rcases sq_eq_sq_iff_eq_or_eq_neg.mp this with h | h
      · exact h
      · exfalso; linarith
    have hB11 : B 1 1 = -1 := by linarith
    have hB22 : B 2 2 = -1 := by linarith
    have hB12 : B 1 2 = 0 := by nlinarith
    -- B = piRotX.val (entry by entry)
    ext i j
    change B i j = piRotX.val i j
    change B i j = givensRotation (1 : Fin 3) (2 : Fin 3) Real.pi i j
    fin_cases i <;> fin_cases j <;>
      simp only [givensRotation, Real.cos_pi, Real.sin_pi] <;>
      simp (config := { decide := true }) <;>
      first
      | exact hB00 | exact hB01 | exact hB02
      | exact hB10 | exact hB11 | exact hB12
      | exact hB20 | exact hB21_eq.symm ▸ hB12 | exact hB22

  -- ══════════════════════════════════════════════════════════════
  -- SO(3) acts transitively on Euclidean unit vectors in ℝ³.
  -- Construct g ∈ SO(3) with g.val.mulVec u = e₀ using Givens rotations.
  --
  -- Strategy: Two Givens rotations.
  --   Step 1: G(0,2,-θ₁) zeros out u₂, giving u' with u'₂ = 0.
  --   Step 2: G(0,1,-θ₂) zeros out u'₁, giving u'' = (1,0,0) = e₀.
  -- Each Givens rotation is in SO(3), so g = G₂ * G₁ ∈ SO(3).
  -- ══════════════════════════════════════════════════════════════
  set u0 := u 0; set u1 := u 1; set u2 := u 2
  have hu_sq : u0 ^ 2 + u1 ^ 2 + u2 ^ 2 = 1 := by
    have := hu_dot; simp [dotProduct, Fin.sum_univ_three] at this; nlinarith
  -- Helper: Pi.single evaluation
  have e0_0 : (Pi.single (0 : Fin 3) (1 : ℝ) : Fin 3 → ℝ) 0 = 1 := by
    simp [Pi.single]
  have e0_1 : (Pi.single (0 : Fin 3) (1 : ℝ) : Fin 3 → ℝ) 1 = 0 := by
    simp [Pi.single, Function.update, show (1 : Fin 3) ≠ 0 from by decide]
  have e0_2 : (Pi.single (0 : Fin 3) (1 : ℝ) : Fin 3 → ℝ) 2 = 0 := by
    simp [Pi.single, Function.update, show (2 : Fin 3) ≠ 0 from by decide]
  -- Tactic macro: expand (givensRotation p q θ).mulVec v at Fin 3
  -- The givensRotation p q θ is a 3x3 matrix with entries determined
  -- by if-then-else on index comparisons, expanded via Fin.sum_univ_three.
  by_cases h02 : u0 ^ 2 + u2 ^ 2 = 0
  · -- u₀ = u₂ = 0, so u₁² = 1, u = (0, ±1, 0)
    have hu0 : u0 = 0 := by nlinarith [sq_nonneg u0, sq_nonneg u2]
    have hu2 : u2 = 0 := by nlinarith [sq_nonneg u0, sq_nonneg u2]
    have hu1_sq : u1 ^ 2 = 1 := by linarith
    -- Single Givens G(0,1,-θ₂) suffices
    have h01_pos : (0 : ℝ) < u0 ^ 2 + u1 ^ 2 := by
      nlinarith [sq_nonneg u1]
    obtain ⟨θ₂, hcos₂, hsin₂⟩ := givens_zero_entry u0 u1 h01_pos
    -- hcos₂: cos θ₂ * u0 + sin θ₂ * u1 = √(u0² + u1²)
    -- hsin₂: -sin θ₂ * u0 + cos θ₂ * u1 = 0
    -- With u0 = 0: cos becomes sin θ₂ * u1 = √(u1²) and sin becomes cos θ₂ * u1 = 0
    -- √(u0² + u1²) = √(0 + u1²) = √(u1²) = |u1| = 1 (from u1² = 1)
    have hsqrt_val : Real.sqrt (u0 ^ 2 + u1 ^ 2) = 1 := by
      rw [hu0, zero_pow (by norm_num : 2 ≠ 0), zero_add]
      rw [Real.sqrt_eq_one]; exact hu1_sq
    -- So: cos θ₂ * u0 + sin θ₂ * u1 = 1 and -sin θ₂ * u0 + cos θ₂ * u1 = 0
    rw [hsqrt_val] at hcos₂
    set G₂ := givensRotationSO (0 : Fin 3) (1 : Fin 3)
      (show (0 : Fin 3) ≠ 1 from by decide) (-θ₂)
    refine ⟨G₂, ?_⟩
    -- Change goal to use u0, u1, u2 instead of u 0, u 1, u 2
    -- so that linarith can match hypotheses directly.
    suffices h : G₂.val.mulVec u = (Pi.single (0 : Fin 3) (1 : ℝ) :
        Fin 3 → ℝ) from h
    have hu_expand : u = ![u0, u1, u2] := by
      ext k; fin_cases k <;> rfl
    rw [hu_expand]
    ext i; fin_cases i <;>
      simp only [G₂, givensRotationSO, Matrix.mulVec, dotProduct,
        Fin.sum_univ_three, givensRotation, Pi.single, Function.update,
        Real.cos_neg, Real.sin_neg, Fin.isValue, Matrix.cons_val_zero,
        Matrix.cons_val_one, Matrix.head_cons, Matrix.head_fin_const] <;>
      simp (config := { decide := true }) <;>
      linarith [hcos₂, hsin₂, hu0, hu2]
  · -- u₀² + u₂² > 0
    have h02_pos : (0 : ℝ) < u0 ^ 2 + u2 ^ 2 :=
      lt_of_le_of_ne (by positivity) (Ne.symm h02)
    obtain ⟨θ₁, hcos₁, hsin₁⟩ := givens_zero_entry u0 u2 h02_pos
    set r₁ := Real.sqrt (u0 ^ 2 + u2 ^ 2)
    set G₁ := givensRotationSO (0 : Fin 3) (2 : Fin 3)
      (show (0 : Fin 3) ≠ 2 from by decide) (-θ₁)
    have hr1_sq : r₁ ^ 2 = u0 ^ 2 + u2 ^ 2 :=
      Real.sq_sqrt (le_of_lt h02_pos)
    have h_r1u1_sq : r₁ ^ 2 + u1 ^ 2 = 1 := by linarith
    have h_r1u1_pos : (0 : ℝ) < r₁ ^ 2 + u1 ^ 2 := by linarith
    obtain ⟨θ₂, hcos₂, hsin₂⟩ := givens_zero_entry r₁ u1 h_r1u1_pos
    set G₂ := givensRotationSO (0 : Fin 3) (1 : Fin 3)
      (show (0 : Fin 3) ≠ 1 from by decide) (-θ₂)
    refine ⟨G₂ * G₁, ?_⟩
    -- (G₂ * G₁).val.mulVec u = G₂.val.mulVec (G₁.val.mulVec u)
    have hfact : (G₂ * G₁).val.mulVec u =
        G₂.val.mulVec (G₁.val.mulVec u) := by
      show (G₂.val * G₁.val).mulVec u = _; rw [Matrix.mulVec_mulVec]
    rw [hfact]
    -- Compute G₁.val.mulVec u componentwise
    have hu'0 : (G₁.val.mulVec u) 0 = r₁ := by
      simp only [G₁, givensRotationSO, Matrix.mulVec, dotProduct,
        Fin.sum_univ_three, givensRotation, Real.cos_neg, Real.sin_neg,
        Fin.isValue]
      simp (config := { decide := true })
      nlinarith [hcos₁, (show u 0 = u0 from rfl), (show u 2 = u2 from rfl)]
    have hu'1 : (G₁.val.mulVec u) 1 = u1 := by
      simp only [G₁, givensRotationSO, Matrix.mulVec, dotProduct,
        Fin.sum_univ_three, givensRotation, Real.cos_neg, Real.sin_neg,
        Fin.isValue]
      simp (config := { decide := true })
      exact (show u 1 = u1 from rfl)
    have hu'2 : (G₁.val.mulVec u) 2 = 0 := by
      simp only [G₁, givensRotationSO, Matrix.mulVec, dotProduct,
        Fin.sum_univ_three, givensRotation, Real.cos_neg, Real.sin_neg,
        Fin.isValue]
      simp (config := { decide := true })
      nlinarith [hsin₁, (show u 0 = u0 from rfl), (show u 2 = u2 from rfl)]
    -- Compute G₂.val.mulVec (G₁.val.mulVec u) and show it equals e₀
    -- Key facts for nlinarith:
    have hcos₂' := hcos₂  -- cos θ₂ * r₁ + sin θ₂ * u₁ = √(r₁² + u₁²)
    rw [h_r1u1_sq, Real.sqrt_one] at hcos₂'
    -- Use hu' lemmas to rewrite G₁.val.mulVec u before expanding G₂
    -- This avoids double-expansion of Givens matrices (prevents timeout).
    have hv_eq : G₁.val.mulVec u = ![r₁, u1, 0] := by
      ext k; fin_cases k
      · exact hu'0
      · exact hu'1
      · exact hu'2
    -- Instead of expanding both G₁ and G₂, substitute the known u' values
    -- directly. After hv_eq, the expression is G₂ applied to ![r₁, u1, 0].
    rw [hv_eq]
    -- Now manually compute each component of G₂ * ![r₁, u1, 0]
    ext i; fin_cases i
    · -- Component 0: cos θ₂ * r₁ + sin θ₂ * u1 = 1
      change (G₂.val.mulVec ![r₁, u1, 0]) 0 = _
      simp only [G₂, givensRotationSO, Matrix.mulVec, dotProduct,
        Fin.sum_univ_three, givensRotation, Real.cos_neg, Real.sin_neg,
        Fin.isValue, Matrix.cons_val_zero, Matrix.cons_val_one,
        Matrix.head_cons, Matrix.head_fin_const, Pi.single,
        Function.update]
      simp (config := { decide := true })
      linarith [hcos₂']
    · -- Component 1: -sin θ₂ * r₁ + cos θ₂ * u1 = 0
      change (G₂.val.mulVec ![r₁, u1, 0]) 1 = _
      simp only [G₂, givensRotationSO, Matrix.mulVec, dotProduct,
        Fin.sum_univ_three, givensRotation, Real.cos_neg, Real.sin_neg,
        Fin.isValue, Matrix.cons_val_zero, Matrix.cons_val_one,
        Matrix.head_cons, Matrix.head_fin_const, Pi.single,
        Function.update]
      simp (config := { decide := true })
      linarith [hsin₂]
    · -- Component 2: 0 = 0
      change (G₂.val.mulVec ![r₁, u1, 0]) 2 = _
      simp only [G₂, givensRotationSO, Matrix.mulVec, dotProduct,
        Fin.sum_univ_three, givensRotation, Real.cos_neg, Real.sin_neg,
        Fin.isValue, Matrix.cons_val_zero, Matrix.cons_val_one,
        Matrix.head_cons, Matrix.head_fin_const, Pi.single,
        Function.update]
      simp (config := { decide := true })

/-- The inverse of givensRotation12(alpha) is givensRotation12(-alpha). -/
private lemma givensRotation12_inv (alpha : ℝ) :
    (givensRotation12 alpha)⁻¹ = givensRotation12 (-alpha) := by
  -- Both sides define the same SO(3) element. We go via the multiplication characterization.
  -- givensRotation12(alpha) * givensRotation12(-alpha) = givensRotation12(0) = 1
  have h : givensRotation12 alpha * givensRotation12 (-alpha) = 1 := by
    apply Subtype.ext
    show givensRotation (0 : Fin 3) (1 : Fin 3) alpha *
      givensRotation (0 : Fin 3) (1 : Fin 3) (-alpha) = 1
    ext i j; fin_cases i <;> fin_cases j <;>
      simp [givensRotation, Matrix.mul_apply, Fin.sum_univ_three,
        Matrix.one_apply, Real.cos_neg, Real.sin_neg] <;>
      nlinarith [Real.sin_sq_add_cos_sq alpha]
  exact DivisionMonoid.inv_eq_of_mul _ _ h

/-- givensRotation12 is a group homomorphism: G₁₂(θ) · G₁₂(φ) = G₁₂(θ + φ).
    This is the angle addition formula for rotation matrices. -/
private lemma givensRotation12_mul (θ φ : ℝ) :
    givensRotation12 θ * givensRotation12 φ = givensRotation12 (θ + φ) := by
  apply Subtype.ext
  show givensRotation (0 : Fin 3) (1 : Fin 3) θ *
    givensRotation (0 : Fin 3) (1 : Fin 3) φ =
    givensRotation (0 : Fin 3) (1 : Fin 3) (θ + φ)
  ext i j; fin_cases i <;> fin_cases j <;>
    simp [givensRotation, Matrix.mul_apply, Fin.sum_univ_three,
      Real.cos_add, Real.sin_add] <;>
    ring

/-- givensRotation12(n · θ) = (givensRotation12 θ)^n by induction. -/
private lemma givensRotation12_pow (θ : ℝ) (n : ℕ) :
    givensRotation12 (n * θ) = (givensRotation12 θ) ^ n := by
  induction n with
  | zero =>
    simp only [Nat.zero_eq, Nat.cast_zero, zero_mul, pow_zero]
    show givensRotationSO (0 : Fin 3) (1 : Fin 3) (by decide) 0 = 1
    exact Subtype.ext (givensRotation_zero _ _)
  | succ k ih =>
    have : (↑(k + 1) : ℝ) * θ = ↑k * θ + θ := by push_cast; ring
    rw [this, ← givensRotation12_mul, ih, pow_succ]

/-- Helper: entry (i,j) of givensRotation p q θ can be computed by case analysis. -/
private lemma givensRotation_entry {n : ℕ} (p q : Fin n) (θ : ℝ) (i j : Fin n) :
    givensRotation p q θ i j =
      if i = p ∧ j = p then Real.cos θ
      else if i = p ∧ j = q then -(Real.sin θ)
      else if i = q ∧ j = p then Real.sin θ
      else if i = q ∧ j = q then Real.cos θ
      else if i = j then 1
      else 0 := rfl

set_option maxHeartbeats 1600000 in
private lemma so3_pi_product_trace (alpha : ℝ) :
    Matrix.trace (piRotX * (givensRotation12 alpha * piRotX *
      (givensRotation12 alpha)⁻¹)).val =
    1 + 2 * Real.cos (2 * alpha) := by
  rw [givensRotation12_inv]
  -- Reduce to raw Givens rotation matrices
  show Matrix.trace
    (givensRotation (1 : Fin 3) (2 : Fin 3) Real.pi *
     (givensRotation (0 : Fin 3) (1 : Fin 3) alpha *
      givensRotation (1 : Fin 3) (2 : Fin 3) Real.pi *
      givensRotation (0 : Fin 3) (1 : Fin 3) (-alpha))) =
    1 + 2 * Real.cos (2 * alpha)
  -- Expand trace = sum of diagonal entries, expand matrix products
  simp only [Matrix.trace, Matrix.diag_apply, Fin.sum_univ_three,
    Matrix.mul_apply, Fin.sum_univ_three, givensRotation,
    Real.cos_pi, Real.sin_pi, Real.cos_neg, Real.sin_neg]
  -- Evaluate Fin 3 comparisons (0≠1, 0≠2, 1≠2, etc.) by decidability
  simp (config := { decide := true })
  -- Remaining: trig identity cos²α - sin²α + cos²α - sin²α + 1 = 1 + 2cos(2α)
  nlinarith [Real.sin_sq_add_cos_sq alpha, Real.cos_two_mul alpha]

set_option maxHeartbeats 6400000 in
/-- Half-turn decomposition: piRotX * conjugated piRotX
    equals a Givens rotation by -2α in the (0,1)-plane.
    This means givensRotation12(-2α) is in any normal
    subgroup containing piRotX. -/
private lemma so3_pi_product_is_rotation (alpha : ℝ) :
    (piRotX * (givensRotation12 alpha * piRotX *
      (givensRotation12 alpha)⁻¹)).val =
      givensRotation (0 : Fin 3) (1 : Fin 3) (-(2 * alpha)) := by
  rw [givensRotation12_inv]
  show (givensRotation (1 : Fin 3) (2 : Fin 3) Real.pi *
     (givensRotation (0 : Fin 3) (1 : Fin 3) alpha *
      givensRotation (1 : Fin 3) (2 : Fin 3) Real.pi *
      givensRotation (0 : Fin 3) (1 : Fin 3) (-alpha))) =
    givensRotation (0 : Fin 3) (1 : Fin 3) (-(2 * alpha))
  have hsc := Real.sin_sq_add_cos_sq alpha
  ext i j
  simp only [givensRotation, Matrix.mul_apply,
    Fin.sum_univ_three, Real.cos_pi, Real.sin_pi,
    Real.cos_neg, Real.sin_neg, Fin.isValue]
  fin_cases i <;> fin_cases j <;>
    simp (config := { decide := true })
  -- 4 remaining trig identities (simp already resolved cos_neg/sin_neg):
  -- cos²α - sin²α = cos(2α), and ±2sinαcosα = ±sin(2α)
  all_goals first
    | (rw [Real.cos_two_mul]; nlinarith [hsc])
    | (rw [Real.sin_two_mul]; ring)

/-- The cyclic permutation (0→1→2→0) as an SO(3) element.
    Matrix: [[0,0,1],[1,0,0],[0,1,0]]
    Maps e₀→e₁, e₁→e₂, e₂→e₀. Det = +1 (3-cycle = even perm). -/
private def cyclePerm3 : SpecialOrthogonalGroup 3 :=
  ⟨!![(0:ℝ), 0, 1; 1, 0, 0; 0, 1, 0],
   by ext i j; fin_cases i <;> fin_cases j <;>
      simp [Matrix.mul_apply, Matrix.transpose_apply,
        Fin.sum_univ_three],
   by simp [Matrix.det_fin_three]⟩

set_option maxHeartbeats 3200000 in
/-- Conjugating a (0,1)-Givens by cyclePerm3 gives a (1,2)-Givens.
    The cycle (0→1→2→0) maps the (0,1)-plane to the (1,2)-plane. -/
private lemma conj_givens12_by_cycle (θ : ℝ) :
    cyclePerm3 * givensRotation12 θ * cyclePerm3⁻¹ =
      givensRotationSO (1 : Fin 3) (2 : Fin 3)
        (show (1 : Fin 3) ≠ 2 from by decide) θ := by
  apply Subtype.ext
  -- cyclePerm3⁻¹ = cyclePerm3ᵀ (orthogonal)
  have hPinv : (cyclePerm3⁻¹ : SpecialOrthogonalGroup 3).val =
      cyclePerm3.val.transpose := by
    change star cyclePerm3.val = cyclePerm3.val.transpose
    exact Matrix.conjTranspose_eq_transpose_of_trivial cyclePerm3.val
  -- Expand to raw matrices and compute entry-by-entry
  change cyclePerm3.val *
    (givensRotation (0 : Fin 3) (1 : Fin 3) θ) *
    cyclePerm3⁻¹.val =
    givensRotation (1 : Fin 3) (2 : Fin 3) θ
  rw [hPinv]
  ext i j
  simp only [cyclePerm3, Matrix.mul_apply, Fin.sum_univ_three,
    givensRotation, Matrix.transpose_apply, Fin.isValue]
  fin_cases i <;> fin_cases j <;>
    simp (config := { decide := true }) <;> ring

/-- If B ∈ SO(3) fixes e₀, then B is in any normal subgroup that
    contains all (0,1)-plane Givens rotations.
    The proof shows B = givensRotation(1,2,θ) for some θ,
    which is a conjugate of givensRotation12(θ) by cyclePerm3. -/
private lemma so3_fixes_e0_mem_of_givens12
    (B : SpecialOrthogonalGroup 3)
    (hfix : B.val.mulVec (Pi.single (0 : Fin 3) 1) =
      Pi.single (0 : Fin 3) 1)
    (N : Subgroup (SpecialOrthogonalGroup 3)) (hN : N.Normal)
    (hg12 : ∀ θ : ℝ, givensRotation12 θ ∈ N) :
    B ∈ N := by
  -- Extract: first column of B is e₀
  have hB00 : B.val 0 0 = 1 := by
    have := congr_fun hfix (0 : Fin 3)
    simp [Matrix.mulVec, dotProduct, Pi.single,
      Fin.sum_univ_three, Function.update] at this
    linarith
  have hB10 : B.val 1 0 = 0 := by
    have := congr_fun hfix (1 : Fin 3)
    simp [Matrix.mulVec, dotProduct, Pi.single,
      Fin.sum_univ_three, Function.update] at this
    linarith
  have hB20 : B.val 2 0 = 0 := by
    have := congr_fun hfix (2 : Fin 3)
    simp [Matrix.mulVec, dotProduct, Pi.single,
      Fin.sum_univ_three, Function.update] at this
    linarith
  -- From orthogonality: first row is also e₀ᵀ
  have hort : B.val * B.val.transpose = 1 := B.prop.1
  -- From M*Mᵀ=I: extract off-diagonal/diagonal entries
  -- Each entry (i,j) gives ∑_k M(i,k)*M(j,k) = δ(i,j)
  -- With known column 0: B00=1, B10=0, B20=0
  have hB01 : B.val 0 1 = 0 := by
    have h := congr_fun (congr_fun hort 0) 1
    simp only [Matrix.mul_apply, Matrix.transpose_apply,
      Fin.sum_univ_three, Matrix.one_apply] at h
    -- h: B00*B10 + B01*B11 + B02*B12 = 0
    -- With B00=1, B10=0: B01*B11 + B02*B12 = 0
    -- From (0,0) entry: B00²+B01²+B02²=1, so B01²+B02²=0
    have h00 := congr_fun (congr_fun hort 0) 0
    simp only [Matrix.mul_apply, Matrix.transpose_apply,
      Fin.sum_univ_three, Matrix.one_apply, ite_true] at h00
    nlinarith [sq_nonneg (B.val 0 1), sq_nonneg (B.val 0 2)]
  have hB02 : B.val 0 2 = 0 := by
    have h00 := congr_fun (congr_fun hort 0) 0
    simp only [Matrix.mul_apply, Matrix.transpose_apply,
      Fin.sum_univ_three, Matrix.one_apply, ite_true] at h00
    nlinarith [sq_nonneg (B.val 0 1), sq_nonneg (B.val 0 2)]
  -- Row 1 has unit norm: B11² + B12² = 1
  have hrow1 : B.val 1 1 ^ 2 + B.val 1 2 ^ 2 = 1 := by
    have h := congr_fun (congr_fun hort 1) 1
    simp only [Matrix.mul_apply, Matrix.transpose_apply,
      Fin.sum_univ_three, Matrix.one_apply, ite_true] at h
    nlinarith [sq_nonneg (B.val 1 0)]
  -- Row 2 has unit norm: B21² + B22² = 1
  have hrow2 : B.val 2 1 ^ 2 + B.val 2 2 ^ 2 = 1 := by
    have h := congr_fun (congr_fun hort 2) 2
    simp only [Matrix.mul_apply, Matrix.transpose_apply,
      Fin.sum_univ_three, Matrix.one_apply, ite_true] at h
    nlinarith [sq_nonneg (B.val 2 0)]
  -- Rows orthogonal: B11*B21 + B12*B22 = 0
  have horth12 :
      B.val 1 1 * B.val 2 1 + B.val 1 2 * B.val 2 2 = 0 := by
    have h := congr_fun (congr_fun hort 1) 2
    simp only [Matrix.mul_apply, Matrix.transpose_apply,
      Fin.sum_univ_three, Matrix.one_apply, Fin.isValue] at h
    simp (config := { decide := true }) at h
    nlinarith
  -- Det = 1: expand using known zeros to reduce to 2x2 block
  have hdet :
      B.val 1 1 * B.val 2 2 - B.val 1 2 * B.val 2 1 = 1 := by
    have h := B.prop.2
    simp only [Matrix.det_fin_three, Fin.isValue] at h
    -- Substitute known entries
    rw [hB00, hB01, hB02, hB10, hB20] at h
    linarith
  -- KEY: (B22-B11)² + (B21+B12)² = 0
  -- Proof: expand = (B11²+B12²) + (B21²+B22²) - 2(B11*B22-B12*B21) = 1+1-2 = 0
  have hsumsq :
      (B.val 2 2 - B.val 1 1) ^ 2 +
        (B.val 2 1 + B.val 1 2) ^ 2 = 0 := by nlinarith
  have hB22_eq : B.val 2 2 = B.val 1 1 := by
    nlinarith [sq_nonneg (B.val 2 2 - B.val 1 1),
      sq_nonneg (B.val 2 1 + B.val 1 2)]
  have hB21_eq : B.val 2 1 = -(B.val 1 2) := by
    nlinarith [sq_nonneg (B.val 2 2 - B.val 1 1),
      sq_nonneg (B.val 2 1 + B.val 1 2)]
  -- Find θ with cos θ = B11, sin θ = -B12 (= B21)
  have hunit : B.val 1 1 ^ 2 + (-(B.val 1 2)) ^ 2 = 1 := by
    nlinarith [hrow1]
  obtain ⟨θ, hcos, hsin⟩ :=
    exists_angle_of_unit_circle (B.val 1 1) (-(B.val 1 2)) hunit
  -- B = givensRotation(1,2,θ) (entry-by-entry)
  have hBeq : B = givensRotationSO (1 : Fin 3) (2 : Fin 3)
      (show (1 : Fin 3) ≠ 2 from by decide) θ := by
    apply Subtype.ext
    ext i j
    change B.val i j = givensRotation (1 : Fin 3) (2 : Fin 3) θ i j
    fin_cases i <;> fin_cases j <;>
      simp only [givensRotation, Fin.isValue] <;>
      simp (config := { decide := true })
    -- 9 goals: match each entry
    · exact hB00    -- (0,0): 1
    · exact hB01    -- (0,1): 0
    · exact hB02    -- (0,2): 0
    · exact hB10    -- (1,0): 0
    · linarith      -- (1,1): cos θ = B11
    · linarith      -- (1,2): -sin θ = B12
    · exact hB20    -- (2,0): 0
    · linarith [hB21_eq]  -- (2,1): sin θ = B21 = -B12
    · linarith [hB22_eq]  -- (2,2): cos θ = B22 = B11
  -- B = cyclePerm3 * givensRotation12(θ) * cyclePerm3⁻¹
  rw [hBeq, ← conj_givens12_by_cycle θ]
  exact hN.conj_mem (givensRotation12 θ) (hg12 θ) cyclePerm3

set_option maxHeartbeats 1600000 in
/-- SO(3) acts transitively on Euclidean unit vectors in ℝ³:
    for any u with dotProduct u u = 1, there exists g ∈ SO(3)
    mapping u to e₀ = (1,0,0). Proof by two Givens rotations. -/
private lemma so3_transitivity_to_e0
    (u : Fin 3 → ℝ) (hu_dot : dotProduct u u = 1) :
    ∃ g : SpecialOrthogonalGroup 3,
      g.val.mulVec u = Pi.single (0 : Fin 3) 1 := by
  set u0 := u 0; set u1 := u 1; set u2 := u 2
  have hu_sq : u0 ^ 2 + u1 ^ 2 + u2 ^ 2 = 1 := by
    have := hu_dot
    simp [dotProduct, Fin.sum_univ_three] at this; nlinarith
  by_cases h02 : u0 ^ 2 + u2 ^ 2 = 0
  · -- u₀ = u₂ = 0, so u = (0, ±1, 0)
    have hu0 : u0 = 0 := by
      nlinarith [sq_nonneg u0, sq_nonneg u2]
    have hu2 : u2 = 0 := by
      nlinarith [sq_nonneg u0, sq_nonneg u2]
    have hu1_sq : u1 ^ 2 = 1 := by linarith
    have h01_pos : (0 : ℝ) < u0 ^ 2 + u1 ^ 2 := by
      nlinarith [sq_nonneg u1]
    obtain ⟨θ₂, hcos₂, hsin₂⟩ := givens_zero_entry u0 u1 h01_pos
    have hsqrt_val : Real.sqrt (u0 ^ 2 + u1 ^ 2) = 1 := by
      rw [hu0, zero_pow (by norm_num : 2 ≠ 0), zero_add]
      rw [Real.sqrt_eq_one]; exact hu1_sq
    rw [hsqrt_val] at hcos₂
    set G₂ := givensRotationSO (0 : Fin 3) (1 : Fin 3)
      (show (0 : Fin 3) ≠ 1 from by decide) (-θ₂)
    refine ⟨G₂, ?_⟩
    have hu_expand : u = ![u0, u1, u2] := by
      ext k; fin_cases k <;> rfl
    rw [hu_expand]
    ext i; fin_cases i <;>
      simp only [G₂, givensRotationSO, Matrix.mulVec, dotProduct,
        Fin.sum_univ_three, givensRotation, Pi.single,
        Function.update, Real.cos_neg, Real.sin_neg,
        Fin.isValue, Matrix.cons_val_zero,
        Matrix.cons_val_one, Matrix.head_cons,
        Matrix.head_fin_const] <;>
      simp (config := { decide := true }) <;>
      linarith [hcos₂, hsin₂, hu0, hu2]
  · -- u₀² + u₂² > 0
    have h02_pos : (0 : ℝ) < u0 ^ 2 + u2 ^ 2 :=
      lt_of_le_of_ne (by positivity) (Ne.symm h02)
    obtain ⟨θ₁, hcos₁, hsin₁⟩ := givens_zero_entry u0 u2 h02_pos
    set r₁ := Real.sqrt (u0 ^ 2 + u2 ^ 2)
    set G₁ := givensRotationSO (0 : Fin 3) (2 : Fin 3)
      (show (0 : Fin 3) ≠ 2 from by decide) (-θ₁)
    have hr1_sq : r₁ ^ 2 = u0 ^ 2 + u2 ^ 2 :=
      Real.sq_sqrt (le_of_lt h02_pos)
    have h_r1u1_sq : r₁ ^ 2 + u1 ^ 2 = 1 := by linarith
    have h_r1u1_pos : (0 : ℝ) < r₁ ^ 2 + u1 ^ 2 := by
      linarith
    obtain ⟨θ₂, hcos₂, hsin₂⟩ :=
      givens_zero_entry r₁ u1 h_r1u1_pos
    set G₂ := givensRotationSO (0 : Fin 3) (1 : Fin 3)
      (show (0 : Fin 3) ≠ 1 from by decide) (-θ₂)
    refine ⟨G₂ * G₁, ?_⟩
    have hfact : (G₂ * G₁).val.mulVec u =
        G₂.val.mulVec (G₁.val.mulVec u) := by
      change (G₂.val * G₁.val).mulVec u = _
      rw [Matrix.mulVec_mulVec]
    rw [hfact]
    -- Compute G₁.val.mulVec u componentwise
    have hu'0 : (G₁.val.mulVec u) 0 = r₁ := by
      simp only [G₁, givensRotationSO, Matrix.mulVec, dotProduct,
        Fin.sum_univ_three, givensRotation, Real.cos_neg,
        Real.sin_neg, Fin.isValue]
      simp (config := { decide := true })
      nlinarith [hcos₁, (show u 0 = u0 from rfl),
        (show u 2 = u2 from rfl)]
    have hu'1 : (G₁.val.mulVec u) 1 = u1 := by
      simp only [G₁, givensRotationSO, Matrix.mulVec, dotProduct,
        Fin.sum_univ_three, givensRotation, Real.cos_neg,
        Real.sin_neg, Fin.isValue]
      simp (config := { decide := true })
      exact (show u 1 = u1 from rfl)
    have hu'2 : (G₁.val.mulVec u) 2 = 0 := by
      simp only [G₁, givensRotationSO, Matrix.mulVec, dotProduct,
        Fin.sum_univ_three, givensRotation, Real.cos_neg,
        Real.sin_neg, Fin.isValue]
      simp (config := { decide := true })
      nlinarith [hsin₁, (show u 0 = u0 from rfl),
        (show u 2 = u2 from rfl)]
    have hcos₂' := hcos₂
    rw [h_r1u1_sq, Real.sqrt_one] at hcos₂'
    have hv_eq : G₁.val.mulVec u = ![r₁, u1, 0] := by
      ext k; fin_cases k
      · exact hu'0
      · exact hu'1
      · exact hu'2
    rw [hv_eq]
    ext i; fin_cases i
    · -- Component 0: cos θ₂ * r₁ + sin θ₂ * u1 = 1
      change (G₂.val.mulVec ![r₁, u1, 0]) 0 = _
      simp only [G₂, givensRotationSO, Matrix.mulVec, dotProduct,
        Fin.sum_univ_three, givensRotation, Real.cos_neg,
        Real.sin_neg, Fin.isValue, Matrix.cons_val_zero,
        Matrix.cons_val_one, Matrix.head_cons,
        Matrix.head_fin_const, Pi.single, Function.update]
      simp (config := { decide := true })
      linarith [hcos₂']
    · -- Component 1: -sin θ₂ * r₁ + cos θ₂ * u1 = 0
      change (G₂.val.mulVec ![r₁, u1, 0]) 1 = _
      simp only [G₂, givensRotationSO, Matrix.mulVec, dotProduct,
        Fin.sum_univ_three, givensRotation, Real.cos_neg,
        Real.sin_neg, Fin.isValue, Matrix.cons_val_zero,
        Matrix.cons_val_one, Matrix.head_cons,
        Matrix.head_fin_const, Pi.single, Function.update]
      simp (config := { decide := true })
      linarith [hsin₂]
    · -- Component 2: 0 = 0
      change (G₂.val.mulVec ![r₁, u1, 0]) 2 = _
      simp only [G₂, givensRotationSO, Matrix.mulVec, dotProduct,
        Fin.sum_univ_three, givensRotation, Real.cos_neg,
        Real.sin_neg, Fin.isValue, Matrix.cons_val_zero,
        Matrix.cons_val_one, Matrix.head_cons,
        Matrix.head_fin_const, Pi.single, Function.update]
      simp (config := { decide := true })

private lemma so3_pi_rotations_cover_all_traces
    (N : Subgroup (SpecialOrthogonalGroup 3)) (hN : N.Normal)
    (hpi : ∃ R ∈ N, Matrix.trace R.val = -1) :
    N = ⊤ := by
  -- Step 1: Extract the π-rotation from N
  obtain ⟨A, hAN, hAtr⟩ := hpi
  -- Step 2: piRotX is conjugate to A, hence piRotX ∈ N
  -- (by so3_pi_rotations_conjugate: all π-rotations are conjugate in SO(3))
  have hPX_tr : Matrix.trace piRotX.val = -1 := by
    show Matrix.trace (givensRotation (1 : Fin 3) (2 : Fin 3) Real.pi) = -1
    simp only [Matrix.trace, Matrix.diag_apply, Fin.sum_univ_three,
      givensRotation, Real.cos_pi, Real.sin_pi]
    simp (config := { decide := true })
  obtain ⟨g, hgconj⟩ := so3_pi_rotations_conjugate A piRotX hAtr hPX_tr
  have hPX : piRotX ∈ N := by
    rw [← hgconj]; exact hN.conj_mem A hAN g
  -- Step 3: For any alpha, the conjugated π-rotation is in N
  have hconj_in_N : ∀ alpha : ℝ,
      givensRotation12 alpha * piRotX * (givensRotation12 alpha)⁻¹ ∈ N :=
    fun alpha => hN.conj_mem piRotX hPX (givensRotation12 alpha)
  -- Step 4: Products of two π-rotations give elements of N with arbitrary trace
  -- The product piRotX * conj_alpha has trace 1 + 2*cos(2*alpha) by so3_pi_product_trace
  -- As alpha varies from 0 to π/2, the trace ranges from 3 to -1.
  have hprod_in_N : ∀ alpha : ℝ,
      piRotX * (givensRotation12 alpha * piRotX * (givensRotation12 alpha)⁻¹) ∈ N :=
    fun alpha => N.mul_mem hPX (hconj_in_N alpha)
  -- Step 5: For any R ∈ SO(3) with trace = -1 (π-rotation), R ∈ N by normality
  have hpi_in_N : ∀ R : SpecialOrthogonalGroup 3,
      Matrix.trace R.val = -1 → R ∈ N := by
    intro R hR
    obtain ⟨h, hhconj⟩ := so3_pi_rotations_conjugate piRotX R hPX_tr hR
    rw [← hhconj]; exact hN.conj_mem piRotX hPX h
  -- Step 6: givensRotation12(θ) ∈ N for all θ.
  -- From so3_pi_product_is_rotation: the product equals givensRotation(0)(1)(-2α).
  -- So givensRotation12(-2α) ∈ N for all α, hence givensRotation12(θ) ∈ N for all θ.
  have hgivens12_in_N : ∀ θ : ℝ, givensRotation12 θ ∈ N := by
    intro θ
    -- Product piRotX * conj(piRotX) = givensRotation12(-(2 * (-θ/2))) = givensRotation12(θ)
    have hprod := hprod_in_N (-θ / 2)
    have heq : piRotX * (givensRotation12 (-θ / 2) * piRotX *
        (givensRotation12 (-θ / 2))⁻¹) = givensRotation12 θ := by
      apply Subtype.ext
      rw [so3_pi_product_is_rotation]
      show givensRotation (0 : Fin 3) (1 : Fin 3) (-(2 * (-θ / 2))) =
        givensRotation (0 : Fin 3) (1 : Fin 3) θ
      congr 1; ring
    rw [← heq]; exact hprod
  -- Step 7: Every element of SO(3) is conjugate to some givensRotation12(θ).
  -- Strategy: R has eigenvalue 1 (det(R-I)=0), find eigenvector, conjugate to fix e₀,
  -- then the result is a (1,2)-plane rotation, which is conjugate to (0,1)-plane rotation.
  -- This gives R = g⁻¹ * h⁻¹ * givensRotation12(θ) * h * g, which is in N by normality.
  rw [eq_top_iff]; intro R _
  -- Handle R = 1 separately
  by_cases hR1 : R = 1
  · rw [hR1]; exact N.one_mem
  -- R ≠ 1: Find eigenvector for eigenvalue 1 using det(R-I) = 0
  have hdet := so3_det_sub_one_eq_zero R
  obtain ⟨v, hv_ne, hv_zero⟩ :=
    Matrix.exists_mulVec_eq_zero_iff.mpr hdet
  -- v ≠ 0 and (R-I)*v = 0, i.e., R*v = v
  have hRv : R.val.mulVec v = v := by
    have h : (R.val - 1).mulVec v = 0 := hv_zero
    rw [Matrix.sub_mulVec, Matrix.one_mulVec] at h
    exact sub_eq_zero.mp h
  -- Step 7a: Normalize v to unit vector u
  have hv_dot_pos : (0 : ℝ) < dotProduct v v := by
    simp only [dotProduct, Fin.sum_univ_three]
    have : v 0 ^ 2 + v 1 ^ 2 + v 2 ^ 2 > 0 := by
      by_contra h; push_neg at h
      have h0 : v 0 = 0 := by
        nlinarith [sq_nonneg (v 0), sq_nonneg (v 1), sq_nonneg (v 2)]
      have h1 : v 1 = 0 := by
        nlinarith [sq_nonneg (v 0), sq_nonneg (v 1), sq_nonneg (v 2)]
      have h2 : v 2 = 0 := by
        nlinarith [sq_nonneg (v 0), sq_nonneg (v 1), sq_nonneg (v 2)]
      exact hv_ne (funext fun i => by fin_cases i <;> assumption)
    nlinarith [sq_nonneg (v 0), sq_nonneg (v 1), sq_nonneg (v 2)]
  have hv_sqrt_pos : (0 : ℝ) < Real.sqrt (dotProduct v v) :=
    Real.sqrt_pos_of_pos hv_dot_pos
  set u := (Real.sqrt (dotProduct v v))⁻¹ • v
  have hu_dot : dotProduct u u = 1 := by
    have hs_ne : Real.sqrt (dotProduct v v) ≠ 0 :=
      ne_of_gt hv_sqrt_pos
    have hfactor :
        dotProduct ((Real.sqrt (dotProduct v v))⁻¹ • v)
          ((Real.sqrt (dotProduct v v))⁻¹ • v) =
        (Real.sqrt (dotProduct v v))⁻¹ ^ 2 *
          dotProduct v v := by
      simp only [dotProduct, Pi.smul_apply, smul_eq_mul,
        Fin.sum_univ_three]; ring
    rw [hfactor]
    have hsq : Real.sqrt (dotProduct v v) ^ 2 =
        dotProduct v v :=
      Real.sq_sqrt (le_of_lt hv_dot_pos)
    rw [show (Real.sqrt (dotProduct v v))⁻¹ ^ 2 *
        dotProduct v v =
      dotProduct v v /
        Real.sqrt (dotProduct v v) ^ 2 from by ring]
    rw [hsq, div_self (ne_of_gt hv_dot_pos)]
  have hRu : R.val.mulVec u = u := by
    change R.val.mulVec
      ((Real.sqrt (dotProduct v v))⁻¹ • v) =
      (Real.sqrt (dotProduct v v))⁻¹ • v
    rw [Matrix.mulVec_smul, hRv]
  -- Step 7b: Find g ∈ SO(3) mapping u to e₀
  obtain ⟨g, hgu⟩ := so3_transitivity_to_e0 u hu_dot
  -- g⁻¹ = gᵀ in SO(3)
  have hginv :
      (g⁻¹ : SpecialOrthogonalGroup 3).val =
        g.val.transpose := by
    change star g.val = g.val.transpose
    exact Matrix.conjTranspose_eq_transpose_of_trivial g.val
  have hgTg : g.val.transpose * g.val = 1 :=
    mul_eq_one_comm.mp g.prop.1
  -- gᵀ · e₀ = u
  have hgT_e0 :
      g.val.transpose.mulVec (Pi.single (0 : Fin 3) 1) =
        u := by
    have hinj : Function.Injective g.val.mulVec := by
      intro x y hxy
      have h1 := congr_arg g.val.transpose.mulVec hxy
      rwa [Matrix.mulVec_mulVec, Matrix.mulVec_mulVec,
        hgTg, Matrix.one_mulVec,
        Matrix.one_mulVec] at h1
    apply hinj
    rw [Matrix.mulVec_mulVec, g.prop.1,
      Matrix.one_mulVec, hgu]
  -- Step 7c: B = g * R * g⁻¹ fixes e₀
  set B := g * R * g⁻¹
  -- B.val = g.val * R.val * g.val.transpose
  have hBval : B.val = g.val * R.val * g.val.transpose := by
    show g.val * R.val *
      (g⁻¹ : SpecialOrthogonalGroup 3).val =
      g.val * R.val * g.val.transpose
    rw [hginv]
  have hBfix :
      B.val.mulVec (Pi.single (0 : Fin 3) 1) =
        Pi.single (0 : Fin 3) 1 := by
    rw [hBval]
    show (g.val * R.val * g.val.transpose).mulVec
      (Pi.single 0 1) = Pi.single 0 1
    simp only [← Matrix.mulVec_mulVec]
    rw [hgT_e0, hRu, hgu]
  -- Step 7d: B ∈ N
  have hBN : B ∈ N :=
    so3_fixes_e0_mem_of_givens12 B hBfix N hN hgivens12_in_N
  -- Step 7e: R = g⁻¹ * B * (g⁻¹)⁻¹ ∈ N by normality
  have hR_eq : R = g⁻¹ * B * (g⁻¹)⁻¹ := by
    simp only [B]; group
  rw [hR_eq]
  exact hN.conj_mem B hBN g⁻¹

-- NOTE (session 130): so3_trace_doubling was dead code — the simplicity proof
-- took a different path through so3_iterate_to_pi_rotation + so3_pi_rotations_cover_all_traces.
-- Removed in session 130 cleanup.

-- Trace identity for product of rotation with its axis-conjugate
set_option maxHeartbeats 6400000 in
private lemma so3_product_trace_formula (θ α : ℝ) :
    Matrix.trace (givensRotation12 θ *
      (givensRotationSO (0 : Fin 3) (2 : Fin 3) (by decide) α *
       givensRotation12 θ *
       (givensRotationSO (0 : Fin 3) (2 : Fin 3) (by decide) α)⁻¹)).val =
    -1 + ((1 - Real.cos θ) * Real.cos α - (1 + Real.cos θ)) ^ 2 := by
  -- Unfold the inverse: G(α)⁻¹ = G(-α) via G(α) * G(-α) = 1
  have hinv : (givensRotationSO (0 : Fin 3) (2 : Fin 3)
      (show (0 : Fin 3) ≠ 2 from by decide) α)⁻¹ =
      givensRotationSO (0 : Fin 3) (2 : Fin 3)
        (show (0 : Fin 3) ≠ 2 from by decide) (-α) := by
    have hmul : givensRotationSO (0 : Fin 3) (2 : Fin 3) (by decide) α *
        givensRotationSO (0 : Fin 3) (2 : Fin 3) (by decide) (-α) = 1 := by
      apply Subtype.ext
      show givensRotation (0 : Fin 3) (2 : Fin 3) α *
        givensRotation (0 : Fin 3) (2 : Fin 3) (-α) = 1
      ext i j; fin_cases i <;> fin_cases j <;>
        simp [givensRotation, Matrix.mul_apply, Fin.sum_univ_three,
          Matrix.one_apply, Real.cos_neg, Real.sin_neg] <;>
        nlinarith [Real.sin_sq_add_cos_sq α]
    exact DivisionMonoid.inv_eq_of_mul _ _ hmul
  rw [hinv]
  -- Unfold to raw matrix multiplication and trace
  show Matrix.trace
    (givensRotation (0 : Fin 3) (1 : Fin 3) θ *
     (givensRotation (0 : Fin 3) (2 : Fin 3) α *
      givensRotation (0 : Fin 3) (1 : Fin 3) θ *
      givensRotation (0 : Fin 3) (2 : Fin 3) (-α))) =
    -1 + ((1 - Real.cos θ) * Real.cos α - (1 + Real.cos θ)) ^ 2
  -- Expand trace and matrix products
  simp only [Matrix.trace, Matrix.diag_apply, Fin.sum_univ_three,
    Matrix.mul_apply, Fin.sum_univ_three, givensRotation,
    Real.cos_neg, Real.sin_neg]
  -- Evaluate Fin 3 comparisons by decidability
  simp (config := { decide := true })
  -- The goal is now a polynomial identity in cos θ, sin θ, cos α, sin α
  -- modulo sin²x + cos²x = 1.
  set c := Real.cos θ with hc_def; set s := Real.sin θ with hs_def
  set a := Real.cos α with ha_def; set b := Real.sin α with hb_def
  have hsc : s * s + c * c = 1 := by
    have := Real.sin_sq_add_cos_sq θ; nlinarith [sq_abs s, sq_abs c]
  have hab : b * b + a * a = 1 := by
    have := Real.sin_sq_add_cos_sq α; nlinarith [sq_abs b, sq_abs a]
  -- Rewrite the goal: show LHS = RHS
  -- LHS = c*(a*c*a + b*b) - s*(s*a) - s*(a*s) + c*c + b*c*b + a*a
  -- RHS = -1 + ((1-c)*a - (1+c))^2
  -- We prove sufficiency: LHS - RHS = 0 using the Pythagorean relations
  suffices h : c * (a * c * a + b * b) + -(s * (s * a)) +
    (-(s * (a * s)) + c * c) + (b * c * b + a * a) =
    -1 + ((1 - c) * a - (1 + c)) ^ 2 from h
  -- Expand and simplify using s²+c²=1 and b²+a²=1
  have hs2 : s * s = 1 - c * c := by linarith
  have hb2 : b * b = 1 - a * a := by linarith
  -- LHS = c*(a*c*a + (1-a*a)) - 2*s*s*a + c*c + (1-a*a)*c + a*a
  --     = c*a²*c + c - c*a² - 2*(1-c²)*a + c² + c - c*a² + a²
  -- Actually, let's just use nlinarith with enough hints after substitution
  nlinarith [hs2, hb2, sq_nonneg (c * a - a + c + 1),
    sq_nonneg (c * a + a - c - 1),
    sq_nonneg (c * a - 1), sq_nonneg (a - 1),
    mul_comm s a, mul_comm a s, mul_comm b c, mul_comm c b,
    mul_self_nonneg (a * c - a - c - 1)]

-- Helper: if givensRotation12(θ) ∈ N with cosθ ≤ 0, produce π-rotation in N
-- Uses so3_product_trace_formula with α = arccos((1+c)/(1-c))
set_option maxHeartbeats 1600000 in
private lemma so3_pi_from_half_turn
    (N : Subgroup (SpecialOrthogonalGroup 3)) (hN : N.Normal)
    (θ : ℝ) (hθ_in_N : givensRotation12 θ ∈ N)
    (hc_le : Real.cos θ ≤ 0) (hc_ne : Real.cos θ ≠ -1 ∨ Real.sin θ ≠ 0) :
    ∃ R ∈ N, Matrix.trace R.val = -1 := by
  -- We use so3_product_trace_formula with α chosen so that
  -- (1-cosθ)*cosα = (1+cosθ), giving trace = -1.
  -- When cosθ ≤ 0: (1+cosθ)/(1-cosθ) ∈ [0, 1], so α = arccos(...) works.
  set c := Real.cos θ with hc_def
  set ratio := (1 + c) / (1 - c)
  have hc_le_one : c ≤ 1 := Real.cos_le_one θ
  have h1mc_pos : (0 : ℝ) < 1 - c := by linarith
  have hratio_ge : -1 ≤ ratio := by
    have hnum : 0 ≤ 1 + c := by linarith [Real.neg_one_le_cos θ]
    exact le_trans (by linarith) (div_nonneg hnum (le_of_lt h1mc_pos))
  have hratio_le_one : ratio ≤ 1 := by
    rw [show ratio = (1 + c) / (1 - c) from rfl, div_le_one h1mc_pos]
    linarith
  -- Take α = arccos(ratio)
  set α := Real.arccos ratio
  have hcos_α : Real.cos α = ratio :=
    Real.cos_arccos hratio_ge hratio_le_one
  -- The product element is in N
  let G := givensRotationSO (0 : Fin 3) (2 : Fin 3)
    (show (0 : Fin 3) ≠ 2 from by decide) α
  have hconj_in_N : G * givensRotation12 θ * G⁻¹ ∈ N :=
    hN.conj_mem _ hθ_in_N G
  let P := givensRotation12 θ * (G * givensRotation12 θ * G⁻¹)
  have hP_in_N : P ∈ N := N.mul_mem hθ_in_N hconj_in_N
  -- The trace of P is -1 by the trace formula
  have hP_trace : Matrix.trace P.val = -1 := by
    have hform := so3_product_trace_formula θ α
    -- hform gives trace = -1 + ((1-cosθ)*cosα - (1+cosθ))^2
    -- We show the square term is 0
    have hkey : (1 - c) * Real.cos α - (1 + c) = 0 := by
      rw [hcos_α, show ratio = (1 + c) / (1 - c) from rfl]
      rw [mul_div_cancel₀ _ (ne_of_gt h1mc_pos)]
      ring
    rw [show ((1 - Real.cos θ) * Real.cos α -
      (1 + Real.cos θ)) = (1 - c) * Real.cos α - (1 + c) from rfl] at hform
    rw [hkey] at hform
    simp at hform
    exact hform
  exact ⟨P, hP_in_N, hP_trace⟩

-- Every non-identity R ∈ SO(3) is conjugate to givensRotation12(θ) for some θ
-- with cos(θ) = (trace(R) - 1) / 2
set_option maxHeartbeats 3200000 in
private lemma so3_conjugate_to_givens12
    (R : SpecialOrthogonalGroup 3) (hR : R ≠ 1) :
    ∃ θ : ℝ, ∃ g : SpecialOrthogonalGroup 3,
      g * R * g⁻¹ = givensRotation12 θ ∧
      Matrix.trace R.val = 1 + 2 * Real.cos θ := by
  -- Step 1: R has eigenvalue 1 (det(R-I) = 0 for SO(3))
  have hdet := so3_det_sub_one_eq_zero R
  obtain ⟨v, hv_ne, hv_zero⟩ := Matrix.exists_mulVec_eq_zero_iff.mpr hdet
  -- v ≠ 0 and (R-I)*v = 0, i.e., R*v = v
  have hRv : R.val.mulVec v = v := by
    have h : (R.val - 1).mulVec v = 0 := hv_zero
    rw [Matrix.sub_mulVec, Matrix.one_mulVec] at h
    exact sub_eq_zero.mp h
  -- Step 2: Normalize v to unit vector u
  have hv_dot_pos : (0 : ℝ) < dotProduct v v := by
    simp only [dotProduct, Fin.sum_univ_three]
    have : v 0 ^ 2 + v 1 ^ 2 + v 2 ^ 2 > 0 := by
      by_contra h; push_neg at h
      have h0 : v 0 = 0 := by nlinarith [sq_nonneg (v 0), sq_nonneg (v 1), sq_nonneg (v 2)]
      have h1 : v 1 = 0 := by nlinarith [sq_nonneg (v 0), sq_nonneg (v 1), sq_nonneg (v 2)]
      have h2 : v 2 = 0 := by nlinarith [sq_nonneg (v 0), sq_nonneg (v 1), sq_nonneg (v 2)]
      exact hv_ne (funext fun i => by fin_cases i <;> assumption)
    nlinarith [sq_nonneg (v 0), sq_nonneg (v 1), sq_nonneg (v 2)]
  have hv_sqrt_pos : (0 : ℝ) < Real.sqrt (dotProduct v v) :=
    Real.sqrt_pos_of_pos hv_dot_pos
  set u := (Real.sqrt (dotProduct v v))⁻¹ • v
  have hu_dot : dotProduct u u = 1 := by
    have hs_ne : Real.sqrt (dotProduct v v) ≠ 0 := ne_of_gt hv_sqrt_pos
    have hfactor : dotProduct ((Real.sqrt (dotProduct v v))⁻¹ • v)
        ((Real.sqrt (dotProduct v v))⁻¹ • v) =
        (Real.sqrt (dotProduct v v))⁻¹ ^ 2 * dotProduct v v := by
      simp only [dotProduct, Pi.smul_apply, smul_eq_mul, Fin.sum_univ_three]; ring
    rw [hfactor]
    have hsq : Real.sqrt (dotProduct v v) ^ 2 = dotProduct v v :=
      Real.sq_sqrt (le_of_lt hv_dot_pos)
    rw [show (Real.sqrt (dotProduct v v))⁻¹ ^ 2 * dotProduct v v =
      dotProduct v v / Real.sqrt (dotProduct v v) ^ 2 from by ring]
    rw [hsq, div_self (ne_of_gt hv_dot_pos)]
  have hRu : R.val.mulVec u = u := by
    change R.val.mulVec ((Real.sqrt (dotProduct v v))⁻¹ • v) =
      (Real.sqrt (dotProduct v v))⁻¹ • v
    rw [Matrix.mulVec_smul, hRv]
  -- Step 3: Find g₀ ∈ SO(3) mapping u to e₀
  obtain ⟨g₀, hg₀u⟩ := so3_transitivity_to_e0 u hu_dot
  -- g₀⁻¹ = g₀ᵀ in SO(3)
  have hg₀inv : (g₀⁻¹ : SpecialOrthogonalGroup 3).val = g₀.val.transpose := by
    change star g₀.val = g₀.val.transpose
    exact Matrix.conjTranspose_eq_transpose_of_trivial g₀.val
  have hg₀Tg₀ : g₀.val.transpose * g₀.val = 1 := mul_eq_one_comm.mp g₀.prop.1
  -- g₀ᵀ · e₀ = u
  have hg₀T_e0 : g₀.val.transpose.mulVec (Pi.single (0 : Fin 3) 1) = u := by
    have hinj : Function.Injective g₀.val.mulVec := by
      intro x y hxy
      have h1 := congr_arg g₀.val.transpose.mulVec hxy
      rwa [Matrix.mulVec_mulVec, Matrix.mulVec_mulVec, hg₀Tg₀,
        Matrix.one_mulVec, Matrix.one_mulVec] at h1
    apply hinj
    rw [Matrix.mulVec_mulVec, g₀.prop.1, Matrix.one_mulVec, hg₀u]
  -- Step 4: B = g₀ * R * g₀⁻¹ fixes e₀
  set B := g₀ * R * g₀⁻¹
  have hBval : B.val = g₀.val * R.val * g₀.val.transpose := by
    show g₀.val * R.val * (g₀⁻¹ : SpecialOrthogonalGroup 3).val =
      g₀.val * R.val * g₀.val.transpose
    rw [hg₀inv]
  have hBfix : B.val.mulVec (Pi.single (0 : Fin 3) 1) = Pi.single (0 : Fin 3) 1 := by
    rw [hBval]
    show (g₀.val * R.val * g₀.val.transpose).mulVec (Pi.single 0 1) = Pi.single 0 1
    simp only [← Matrix.mulVec_mulVec]
    rw [hg₀T_e0, hRu, hg₀u]
  -- Step 5: B fixes e₀ ⟹ B = givensRotationSO(1,2,θ) for some θ
  -- (extract from so3_fixes_e0_mem_of_givens12 proof)
  have hB00 : B.val 0 0 = 1 := by
    have := congr_fun hBfix (0 : Fin 3)
    simp [Matrix.mulVec, dotProduct, Pi.single, Fin.sum_univ_three, Function.update] at this
    linarith
  have hB10 : B.val 1 0 = 0 := by
    have := congr_fun hBfix (1 : Fin 3)
    simp [Matrix.mulVec, dotProduct, Pi.single, Fin.sum_univ_three, Function.update] at this
    linarith
  have hB20 : B.val 2 0 = 0 := by
    have := congr_fun hBfix (2 : Fin 3)
    simp [Matrix.mulVec, dotProduct, Pi.single, Fin.sum_univ_three, Function.update] at this
    linarith
  have hort : B.val * B.val.transpose = 1 := B.prop.1
  have hB01 : B.val 0 1 = 0 := by
    have h := congr_fun (congr_fun hort 0) 1
    simp only [Matrix.mul_apply, Matrix.transpose_apply, Fin.sum_univ_three,
      Matrix.one_apply] at h
    have h00 := congr_fun (congr_fun hort 0) 0
    simp only [Matrix.mul_apply, Matrix.transpose_apply, Fin.sum_univ_three,
      Matrix.one_apply, ite_true] at h00
    nlinarith [sq_nonneg (B.val 0 1), sq_nonneg (B.val 0 2)]
  have hB02 : B.val 0 2 = 0 := by
    have h00 := congr_fun (congr_fun hort 0) 0
    simp only [Matrix.mul_apply, Matrix.transpose_apply, Fin.sum_univ_three,
      Matrix.one_apply, ite_true] at h00
    nlinarith [sq_nonneg (B.val 0 1), sq_nonneg (B.val 0 2)]
  have hrow1 : B.val 1 1 ^ 2 + B.val 1 2 ^ 2 = 1 := by
    have h := congr_fun (congr_fun hort 1) 1
    simp only [Matrix.mul_apply, Matrix.transpose_apply, Fin.sum_univ_three,
      Matrix.one_apply, ite_true] at h
    nlinarith [sq_nonneg (B.val 1 0)]
  have hrow2 : B.val 2 1 ^ 2 + B.val 2 2 ^ 2 = 1 := by
    have h := congr_fun (congr_fun hort 2) 2
    simp only [Matrix.mul_apply, Matrix.transpose_apply, Fin.sum_univ_three,
      Matrix.one_apply, ite_true] at h
    nlinarith [sq_nonneg (B.val 2 0)]
  have horth12 : B.val 1 1 * B.val 2 1 + B.val 1 2 * B.val 2 2 = 0 := by
    have h := congr_fun (congr_fun hort 1) 2
    simp only [Matrix.mul_apply, Matrix.transpose_apply, Fin.sum_univ_three,
      Matrix.one_apply, Fin.isValue] at h
    simp (config := { decide := true }) at h
    nlinarith
  have hdet_B : B.val 1 1 * B.val 2 2 - B.val 1 2 * B.val 2 1 = 1 := by
    have h := B.prop.2
    simp only [Matrix.det_fin_three, Fin.isValue] at h
    rw [hB00, hB01, hB02, hB10, hB20] at h
    linarith
  have hsumsq : (B.val 2 2 - B.val 1 1) ^ 2 + (B.val 2 1 + B.val 1 2) ^ 2 = 0 := by
    nlinarith
  have hB22_eq : B.val 2 2 = B.val 1 1 := by
    nlinarith [sq_nonneg (B.val 2 2 - B.val 1 1), sq_nonneg (B.val 2 1 + B.val 1 2)]
  have hB21_eq : B.val 2 1 = -(B.val 1 2) := by
    nlinarith [sq_nonneg (B.val 2 2 - B.val 1 1), sq_nonneg (B.val 2 1 + B.val 1 2)]
  -- Find θ with cos θ = B11, sin θ = -B12
  have hunit : B.val 1 1 ^ 2 + (-(B.val 1 2)) ^ 2 = 1 := by nlinarith [hrow1]
  obtain ⟨θ, hcos, hsin⟩ := exists_angle_of_unit_circle (B.val 1 1) (-(B.val 1 2)) hunit
  -- B = givensRotationSO(1,2,θ)
  have hBeq : B = givensRotationSO (1 : Fin 3) (2 : Fin 3)
      (show (1 : Fin 3) ≠ 2 from by decide) θ := by
    apply Subtype.ext
    ext i j
    change B.val i j = givensRotation (1 : Fin 3) (2 : Fin 3) θ i j
    fin_cases i <;> fin_cases j <;>
      simp only [givensRotation, Fin.isValue] <;>
      simp (config := { decide := true })
    · exact hB00
    · exact hB01
    · exact hB02
    · exact hB10
    · linarith
    · linarith
    · exact hB20
    · linarith [hB21_eq]
    · linarith [hB22_eq]
  -- Step 6: B = cyclePerm3 * givensRotation12(θ) * cyclePerm3⁻¹
  -- So givensRotation12(θ) = cyclePerm3⁻¹ * B * cyclePerm3
  have hB_eq_conj : B = cyclePerm3 * givensRotation12 θ * cyclePerm3⁻¹ := by
    rw [hBeq, ← conj_givens12_by_cycle θ]
  -- g₀ * R * g₀⁻¹ = cyclePerm3 * givensRotation12(θ) * cyclePerm3⁻¹
  -- So (cyclePerm3⁻¹ * g₀) * R * (cyclePerm3⁻¹ * g₀)⁻¹ = givensRotation12(θ)
  set h := cyclePerm3⁻¹ * g₀
  refine ⟨θ, h, ?_, ?_⟩
  · -- h * R * h⁻¹ = givensRotation12(θ)
    show cyclePerm3⁻¹ * g₀ * R * (cyclePerm3⁻¹ * g₀)⁻¹ = givensRotation12 θ
    rw [mul_inv_rev, inv_inv]
    -- cyclePerm3⁻¹ * g₀ * R * (g₀⁻¹ * cyclePerm3)
    -- = cyclePerm3⁻¹ * (g₀ * R * g₀⁻¹) * cyclePerm3
    have : cyclePerm3⁻¹ * g₀ * R * (g₀⁻¹ * cyclePerm3) =
        cyclePerm3⁻¹ * (g₀ * R * g₀⁻¹) * cyclePerm3 := by group
    rw [this, show g₀ * R * g₀⁻¹ = B from rfl, hB_eq_conj]
    group
  · -- trace R = 1 + 2 cos θ
    calc Matrix.trace R.val
      _ = Matrix.trace (g₀ * R * g₀⁻¹).val := (so3_trace_conj R g₀).symm
      _ = Matrix.trace B.val := rfl
      _ = Matrix.trace (givensRotation12 θ).val := by
            rw [hB_eq_conj]; exact so3_trace_conj (givensRotation12 θ) cyclePerm3
      _ = 1 + 2 * Real.cos θ := so3_trace_givens12 θ

set_option maxHeartbeats 3200000 in
private lemma so3_iterate_to_pi_rotation
    (N : Subgroup (SpecialOrthogonalGroup 3)) (hN : N.Normal)
    (hne : ∃ R ∈ N, R ≠ 1) :
    ∃ R ∈ N, Matrix.trace R.val = -1 := by
  -- Step 1: Extract R ∈ N with R ≠ 1
  obtain ⟨R, hR_mem, hR_ne⟩ := hne
  -- Step 2: If trace = -1, done
  by_cases htr : Matrix.trace R.val = -1
  · exact ⟨R, hR_mem, htr⟩
  -- Step 3: R ≠ 1, so R is conjugate to givensRotation12(θ)
  obtain ⟨θ, g, hconj, htrace_eq⟩ := so3_conjugate_to_givens12 R hR_ne
  -- givensRotation12(θ) ∈ N by normality
  have hg12_in_N : givensRotation12 θ ∈ N := by
    rw [← hconj]; exact hN.conj_mem R hR_mem g
  -- Step 4: Case split on cos(θ)
  by_cases hc : Real.cos θ ≤ 0
  · -- cos(θ) ≤ 0: directly apply so3_pi_from_half_turn
    have hc_ne_cond : Real.cos θ ≠ -1 ∨ Real.sin θ ≠ 0 := by
      -- If cos θ = -1 and sin θ = 0, then θ = π, trace = -1, contradiction
      by_contra h; push_neg at h
      have : Matrix.trace R.val = -1 := by
        rw [htrace_eq, h.1]; ring
      exact htr this
    exact so3_pi_from_half_turn N hN θ hg12_in_N hc hc_ne_cond
  · -- cos(θ) > 0: use Chebyshev doubling to reach cos ≤ 0
    push_neg at hc
    -- Key fact: cos θ < 1 (otherwise givensRotation12(θ) = I, R = I)
    have hc_lt : Real.cos θ < 1 := by
      by_contra h; push_neg at h
      have hcos1 : Real.cos θ = 1 := le_antisymm (Real.cos_le_one θ) h
      -- sin θ = 0 from sin²+cos²=1 with cos=1
      have hsin0 : Real.sin θ = 0 := by
        have := Real.sin_sq_add_cos_sq θ
        nlinarith [sq_nonneg (Real.sin θ)]
      -- givensRotation12(θ) = I
      have hg12_id : givensRotation12 θ = 1 := by
        apply Subtype.ext
        change givensRotation (0 : Fin 3) (1 : Fin 3) θ = 1
        ext i j; fin_cases i <;> fin_cases j <;>
          simp [givensRotation, hcos1, hsin0, Matrix.one_apply]
      -- R = g⁻¹ * I * g = I
      have hconj1 : g * R * g⁻¹ = 1 := by rw [hconj, hg12_id]
      have hR1 : R = 1 := by
        have h1 : g⁻¹ * (g * R * g⁻¹) * g = R := by group
        rw [hconj1] at h1
        simp only [mul_one, inv_mul_cancel] at h1
        exact h1.symm
      exact hR_ne hR1
    -- sin θ ≠ 0 (since cos²θ + sin²θ = 1 and cos θ ∈ (0,1))
    have hsin_ne : Real.sin θ ≠ 0 := by
      intro hsin
      have hsq := Real.sin_sq_add_cos_sq θ
      rw [hsin, zero_pow (Nat.succ_ne_zero 1), zero_add] at hsq
      -- cos²θ = 1 and cos θ ∈ (0, 1), contradiction
      have : Real.cos θ = 1 := by nlinarith [sq_nonneg (Real.cos θ - 1)]
      linarith
    -- Define the doubling sequence: c_k = cos(2^k · θ)
    -- Claim: ∃ k, cos(2^k · θ) ≤ 0
    -- Proof: by contradiction. If ∀ k, cos(2^k θ) > 0, then
    --   1 - cos(2^(k+1) θ) = 2(1 - cos(2^k θ))(1 + cos(2^k θ)) ≥ 2(1 - cos(2^k θ))
    --   By induction: 1 - cos(2^k θ) ≥ 2^k(1 - cos θ)
    --   For large k: 2^k(1 - cos θ) > 1, contradicting cos(2^k θ) > 0 (⟹ 1 - cos < 1)
    have hexists : ∃ k : ℕ, Real.cos (2 ^ k * θ) ≤ 0 := by
      by_contra hall
      push_neg at hall
      -- All iterates have cos > 0
      -- Show by induction: 1 - cos(2^k θ) ≥ 2^k * (1 - cos θ)
      have hbound : ∀ k : ℕ, 1 - Real.cos (2 ^ k * θ) ≥
          (2 : ℝ) ^ k * (1 - Real.cos θ) := by
        intro k
        induction k with
        | zero => simp
        | succ n ih =>
          have hpos_n := hall n
          -- cos(2^(n+1) θ) = 2 cos²(2^n θ) - 1
          have hdouble : Real.cos (2 ^ (n + 1) * θ) =
              2 * (Real.cos (2 ^ n * θ)) ^ 2 - 1 := by
            have : 2 ^ (n + 1) * θ = 2 * (2 ^ n * θ) := by ring
            rw [this, Real.cos_two_mul]
          rw [hdouble]
          -- 1 - (2c² - 1) = 2(1 - c²) = 2(1-c)(1+c)
          have h1mc : 1 - (2 * (Real.cos (2 ^ n * θ)) ^ 2 - 1) =
              2 * (1 - Real.cos (2 ^ n * θ)) *
                (1 + Real.cos (2 ^ n * θ)) := by ring
          rw [h1mc]
          -- Since cos > 0: 1 + cos > 1, so 2(1-c)(1+c) ≥ 2(1-c)
          have hge : 2 * (1 - Real.cos (2 ^ n * θ)) *
              (1 + Real.cos (2 ^ n * θ)) ≥
              2 * (1 - Real.cos (2 ^ n * θ)) := by
            have : 1 + Real.cos (2 ^ n * θ) ≥ 1 := by linarith
            nlinarith [Real.cos_le_one (2 ^ n * θ)]
          calc 2 * (1 - Real.cos (2 ^ n * θ)) *
                (1 + Real.cos (2 ^ n * θ))
              ≥ 2 * (1 - Real.cos (2 ^ n * θ)) := hge
            _ ≥ 2 * ((2 : ℝ) ^ n * (1 - Real.cos θ)) := by
                nlinarith
            _ = (2 : ℝ) ^ (n + 1) * (1 - Real.cos θ) := by
                rw [pow_succ]; ring
      -- For k large enough, 2^k (1 - cos θ) > 1
      have h1mc_pos : (0 : ℝ) < 1 - Real.cos θ := by linarith
      -- (1/2)^k → 0, so ∃ k with (1/2)^k < 1 - cos θ
      obtain ⟨k, hk⟩ := exists_pow_lt_of_lt_one h1mc_pos
        (show (1 : ℝ) / 2 < 1 from by norm_num)
      -- (1/2)^k < 1 - cos θ ⟹ 2^k (1 - cos θ) > 1
      have h2k_pos : (0 : ℝ) < (2 : ℝ) ^ k := by positivity
      have hgt1 : (2 : ℝ) ^ k * (1 - Real.cos θ) > 1 := by
        have hinv : ((1 : ℝ) / 2) ^ k = ((2 : ℝ) ^ k)⁻¹ := by
          rw [one_div, inv_pow]
        rw [hinv] at hk
        -- (2^k)⁻¹ < 1 - cos θ and 2^k > 0
        -- multiply both sides by 2^k
        calc (1 : ℝ) = (2 : ℝ) ^ k * ((2 : ℝ) ^ k)⁻¹ :=
              (mul_inv_cancel₀ (ne_of_gt h2k_pos)).symm
          _ < (2 : ℝ) ^ k * (1 - Real.cos θ) :=
              mul_lt_mul_of_pos_left hk h2k_pos
      -- But 1 - cos(2^k θ) ≥ 2^k(1-cosθ) > 1,
      -- so cos(2^k θ) < 0, contradicting hall k
      have := hbound k
      linarith [hall k]
    -- Extract the k and the element
    obtain ⟨k, hk_cos⟩ := hexists
    -- Convert: (2:ℝ)^k = ↑((2:ℕ)^k) for consistency with givensRotation12_pow
    set n := (2 : ℕ) ^ k with hn_def
    have hcast : (2 : ℝ) ^ k = (↑n : ℝ) := by
      simp [hn_def, Nat.cast_pow]
    rw [hcast] at hk_cos
    -- givensRotation12(n * θ) = (givensRotation12 θ)^n ∈ N
    have hpow_in_N : givensRotation12 (↑n * θ) ∈ N := by
      rw [givensRotation12_pow]
      exact Subgroup.pow_mem N hg12_in_N n
    -- Split: either trace is already -1, or cos ≠ -1 and we apply so3_pi_from_half_turn
    set ψ := (↑n : ℝ) * θ with hψ_def
    by_cases hcos_m1 : Real.cos ψ = -1
    · -- trace = 1 + 2*(-1) = -1, done
      have htr : Matrix.trace (givensRotation12 ψ).val = -1 := by
        rw [so3_trace_givens12, hcos_m1]; ring
      exact ⟨givensRotation12 ψ, hpow_in_N, htr⟩
    · -- cos ≠ -1: apply so3_pi_from_half_turn
      exact so3_pi_from_half_turn N hN ψ
        hpow_in_N hk_cos (Or.inl hcos_m1)

end SO3Simplicity

/-- A connected topological group has no proper closed subgroup of finite index.

    **Proof:** A closed subgroup of finite index is open (by
    `isOpen_of_isClosed_of_finiteIndex`), hence clopen. In a connected space,
    a nonempty clopen set is the whole space (`IsClopen.eq_univ`). Since
    every subgroup contains 1, the subgroup equals the whole group.

    **Application:** This is the key step for proving SU(2) simplicity via the
    double cover SU(2) → SO(3). If ρ(N) = SO(3) and -I ∉ N, then
    [SU(2):N] = 2, but SU(2) is connected, contradicting this lemma.

    Reference: Bröcker & tom Dieck, Representations of Compact Lie Groups, I.1 -/
private lemma connected_group_no_proper_finite_index
    {G : Type*} [TopologicalSpace G] [Group G]
    [IsTopologicalGroup G] [ConnectedSpace G]
    (H : Subgroup G) [H.FiniteIndex]
    (hclosed : IsClosed (H : Set G)) :
    H = ⊤ := by
  -- H is closed with finite index, so H is open
  have hopen : IsOpen (H : Set G) :=
    Subgroup.isOpen_of_isClosed_of_finiteIndex H hclosed
  -- H is clopen (IsClosed ∧ IsOpen)
  have hclopen : IsClopen (H : Set G) := ⟨hclosed, hopen⟩
  -- H is nonempty (contains 1)
  have hne : (H : Set G).Nonempty := ⟨1, H.one_mem⟩
  -- In a connected space, a nonempty clopen set is the whole space
  have huniv : (H : Set G) = Set.univ := hclopen.eq_univ hne
  -- Convert from set equality to subgroup equality
  rw [eq_top_iff]
  intro x _
  show x ∈ H
  rw [← SetLike.mem_coe]
  rw [huniv]
  exact Set.mem_univ x

/-- SO(3) has no proper non-trivial normal subgroups.

    This is a classical result: SO(3) is simple as an abstract group.
    The proof uses the fact that the conjugacy class of any rotation
    by angle θ contains ALL rotations by angle θ (around all axes).
    Products of rotations by the same angle around different axes
    generate rotations by all angles, hence all of SO(3).

    **Proof sketch** (not yet formalized):
    1. If N ◁ SO(3) contains R ≠ I, R is a rotation by angle θ.
    2. By normality, N contains all rotations by angle θ (all axes).
    3. Products of two rotations by π around axes at angle α give
       a rotation by 2α. So if θ = π, N contains all rotation angles.
    4. For general θ: the powers {kθ mod 2π : k ∈ ℤ} either:
       (a) are dense in [0, 2π) (θ/π irrational), or
       (b) include a rotation by angle mπ for some m (θ/π rational),
           reducing to case 3.
    5. In all cases, N = SO(3).

    Reference: Artin, Algebra, Ch. 5 (rotations and SO(3) structure) -/
private lemma so3_no_proper_normal_subgroup
    (N : Subgroup (SpecialOrthogonalGroup 3))
    (hN : N.Normal) (hne : N ≠ ⊥) : N = ⊤ := by
  -- Step 1: Extract a non-identity element from N
  have ⟨R, hR_mem, hR_ne⟩ : ∃ R ∈ N, R ≠ 1 := by
    by_contra h
    push_neg at h
    apply hne
    ext x
    simp only [Subgroup.mem_bot]
    constructor
    · intro hx; exact h x hx
    · intro hx; rw [hx]; exact N.one_mem
  -- Step 2: Show N contains a π-rotation (trace = -1)
  have hpi := so3_iterate_to_pi_rotation N hN ⟨R, hR_mem, hR_ne⟩
  -- Step 3: π-rotations in a normal subgroup generate all of SO(3)
  exact so3_pi_rotations_cover_all_traces N hN hpi

/-!
### SU(2) simplicity via the double cover to SO(3)
-/

/-- SU(2) has no proper non-trivial connected closed normal subgroups.

    **Proof:** Let N be a connected closed normal subgroup of SU(2).
    Using the double cover ρ : SU(2) → SO(3):
    - ρ(N) is normal in SO(3) (image of normal under surjective homomorphism)
    - By SO(3) simplicity: ρ(N) = ⊥ or ρ(N) = ⊤

    Case ρ(N) = ⊥: N ≤ ker(ρ) = {±I}. Since ker(ρ) is finite and SU(2) is T1,
    a connected subspace of a finite T1 space is a subsingleton. So N = ⊥.

    Case ρ(N) = ⊤: For every g ∈ SU(2), there exists n ∈ N with ρ(n) = ρ(g),
    so g = n · k for some k ∈ ker(ρ). Since ker(ρ) = {1, -I}, there are at
    most 2 cosets of N, giving [SU(2):N] ≤ 2. If N ≠ SU(2), the index is 2,
    but SU(2) is connected, contradicting `connected_group_no_proper_finite_index`.

    Reference: Adams, Lectures on Lie Groups, p.5 -/
private lemma su2_simple
    (N : Subgroup (SpecialUnitaryGroup 2)) (hN : N.Normal)
    (hcl : IsClosed (N : Set (SpecialUnitaryGroup 2)))
    (hconn : ConnectedSpace N) :
    N = ⊥ ∨ N = ⊤ := by
  -- Get the double cover ρ : SU(2) →* SO(3)
  obtain ⟨ρ, hρ_surj, hker_card⟩ := SpecialOrthogonalGroup.SU2_double_covers_SO3
  -- ρ(N) is normal in SO(3)
  have hρN_normal : (N.map ρ).Normal := hN.map ρ hρ_surj
  -- ker(ρ) is finite (has 2 elements)
  have hker_fin : Set.Finite (ρ.ker : Set (SpecialUnitaryGroup 2)) :=
    Set.finite_of_ncard_ne_zero (by rw [hker_card]; omega)
  -- Apply SO(3) simplicity: ρ(N) = ⊥ or ρ(N) = ⊤
  by_cases hbot : N.map ρ = ⊥
  · -- Case 1: ρ(N) = ⊥, so N ≤ ker(ρ)
    left
    rw [Subgroup.map_eq_bot_iff] at hbot
    -- N ≤ ker(ρ), and ker(ρ) is finite, so N is finite
    have hN_fin : Set.Finite (N : Set (SpecialUnitaryGroup 2)) :=
      hker_fin.subset hbot
    -- N is connected ⟹ preconnected; finite + preconnected + T1 ⟹ subsingleton
    rw [eq_bot_iff]
    intro x hx
    rw [Subgroup.mem_bot]
    by_contra hne
    -- x ∈ N, x ≠ 1, so N has ≥ 2 elements (nontrivial)
    have hnt : Set.Nontrivial (N : Set (SpecialUnitaryGroup 2)) :=
      ⟨1, N.one_mem, x, hx, fun h => hne h.symm⟩
    -- Connected subtype ⟹ preconnected set
    have hpc : IsPreconnected (N : Set (SpecialUnitaryGroup 2)) :=
      isPreconnected_iff_preconnectedSpace.mpr hconn.toPreconnectedSpace
    -- Preconnected + nontrivial + T1 ⟹ infinite — contradicts finite
    haveI : T2Space (SpecialUnitaryGroup 2) := instT2SpaceSubtype
    exact (hpc.infinite_of_nontrivial hnt).not_finite hN_fin
  · -- Case 2: ρ(N) ≠ ⊥, so by SO(3) simplicity, ρ(N) = ⊤
    right
    have hρN_top : N.map ρ = ⊤ :=
      so3_no_proper_normal_subgroup (N.map ρ) hρN_normal hbot
    -- Show N has finite index: the quotient SU(2)/N is finite
    -- Map ker(ρ) → SU(2)/N is surjective (for any g, ∃ n ∈ N with ρ(n) = ρ(g),
    -- so n⁻¹g ∈ ker(ρ) and gN = (n⁻¹g)N)
    have hfin_quot : Finite (SpecialUnitaryGroup 2 ⧸ N) := by
      haveI : Finite ρ.ker := hker_fin.to_subtype
      apply Finite.of_surjective
        (fun (k : ρ.ker) =>
          QuotientGroup.mk' N (k : SpecialUnitaryGroup 2))
      intro q
      -- For any coset q, find k ∈ ker(ρ) representing it
      obtain ⟨g, rfl⟩ := QuotientGroup.mk'_surjective N q
      -- Since ρ(N) = SO(3), ∃ n ∈ N with ρ(n) = ρ(g)
      have hg_in : ρ g ∈ N.map ρ := by
        rw [hρN_top]; exact Subgroup.mem_top _
      obtain ⟨n, hn_mem, hn_eq⟩ := Subgroup.mem_map.mp hg_in
      -- k = n⁻¹ * g ∈ ker(ρ)
      refine ⟨⟨n⁻¹ * g, MonoidHom.mem_ker.mpr ?_⟩, ?_⟩
      · rw [map_mul, map_inv, hn_eq, inv_mul_cancel]
      · -- mk' N (n⁻¹ * g) = mk' N g
        -- mk'_eq_mk': mk' N x = mk' N y ↔ ∃ z ∈ N, x * z = y
        rw [QuotientGroup.mk'_eq_mk']
        -- z = g⁻¹ * n * g ∈ N by normality
        have hmem : g⁻¹ * n * g ∈ N := by
          have := hN.conj_mem n hn_mem g⁻¹
          rwa [inv_inv] at this
        exact ⟨g⁻¹ * n * g, hmem, by group⟩
    -- N has finite index
    haveI : N.FiniteIndex := ⟨Subgroup.index_ne_zero_of_finite⟩
    -- SU(2) is connected and topological group
    haveI : IsTopologicalGroup (SpecialUnitaryGroup 2) :=
      { continuous_mul := by
          apply Continuous.subtype_mk
          exact continuous_subtype_val.fst'.matrix_mul
            continuous_subtype_val.snd'
        continuous_inv := by
          apply Continuous.subtype_mk
          exact continuous_subtype_val.matrix_conjTranspose }
    haveI : ConnectedSpace (SpecialUnitaryGroup 2) :=
      SpecialUnitaryGroup.connected 2 (by omega)
    exact connected_group_no_proper_finite_index N hcl

-- Unitarity + det proofs for the Givens rotation involve large
-- case splits; 1600000 heartbeats needed.
set_option maxHeartbeats 1600000 in
/-- The center of SU(n) (n >= 2) is finite.

    Center elements are scalar matrices (diagonal with all entries
    equal) where the common entry is an n-th root of unity (det = 1).
    The scalar characterization follows from commuting with specific
    SU(n) matrices:
    - Diagonal sign-flip matrices force off-diagonal entries to 0.
    - Givens rotations force all diagonal entries to be equal.
    Then det(cI) = c^n = 1, giving at most n choices for c.
    Inject into nthRootsFinset (Fintype in Mathlib).

    Note: A shorter proof using Schur's lemma for the irreducible
    fundamental rep exists, but is blocked by circular imports
    (Representations.lean imports CompactSimple.lean).

    Reference: Hall, Lie Groups, Prop. 3.23 -/
private lemma sun_center_finite (n : ℕ) (hn : 2 ≤ n) :
    Finite (Subgroup.center (SpecialUnitaryGroup n)) := by
  haveI : NeZero n := ⟨by omega⟩
  -- Inject center(SU(n)) into center(SL(n, ℂ)),
  -- which Mathlib proves is ≅ rootsOfUnity n ℂ (finite).
  -- Step 1: The SU(n) ↪ SL(n, ℂ) inclusion
  let suToSL (g : SpecialUnitaryGroup n) :
      Matrix.SpecialLinearGroup (Fin n) ℂ :=
    ⟨g.val, g.prop.2⟩
  have hsuToSL_inj : Function.Injective suToSL := by
    intro g h hgh
    have := congr_arg Subtype.val hgh
    exact Subtype.ext this
  -- Step 2: center(SL(n, ℂ)) is finite (≅ rootsOfUnity)
  haveI : Finite (Subgroup.center
      (Matrix.SpecialLinearGroup (Fin n) ℂ)) := by
    exact Finite.of_equiv _
      (Matrix.SpecialLinearGroup.center_equiv_rootsOfUnity'
        (R := ℂ) (n := Fin n)
        ⟨0, by omega⟩).symm.toEquiv
  -- Step 3: Inject center(SU(n)) into center(SL(n, ℂ))
  -- Key: center(SU(n)) maps into center(SL(n, ℂ)) because
  -- any element commuting with all of SU(n) is necessarily
  -- a scalar matrix (commuting with SU(n) diagonal/rotation
  -- matrices is sufficient), and scalar matrices commute with
  -- everything in SL(n, ℂ).
  apply Finite.of_injective
    (f := fun (g : Subgroup.center
        (SpecialUnitaryGroup n)) =>
      (⟨suToSL g, by
        have hcomm_su : ∀ h : SpecialUnitaryGroup n,
            h.val * g.val.val = g.val.val * h.val :=
          fun h => congr_arg Subtype.val
            (Subgroup.mem_center_iff.mp g.prop h)
        -- Off-diagonal entries are 0 (diagonal SU(n) witnesses)
        have hoff : ∀ (r s : Fin n), r ≠ s → g.val.val r s = 0 := by
          intro r s hrs
          let dv : Fin n → ℂ := fun k =>
            if k = r then Complex.I
            else if k = s then -Complex.I else 1
          have hDu : Matrix.diagonal dv *
              Matrix.conjTranspose (Matrix.diagonal dv) = 1 := by
            rw [Matrix.diagonal_conjTranspose, Matrix.diagonal_mul_diagonal]
            ext a b
            simp only [Pi.star_apply, Pi.mul_apply,
              Matrix.diagonal_apply, Matrix.one_apply]
            split_ifs with hab
            · subst hab; simp only [dv]
              split_ifs <;> simp [Complex.mul_conj']
              all_goals norm_num [Complex.normSq, Complex.I_re, Complex.I_im]
            · rfl
          have hDd : (Matrix.diagonal dv).det = 1 := by
            simp only [Matrix.det_diagonal]
            have hmr := Finset.mem_univ r
            have hms : s ∈ Finset.univ.erase r :=
              Finset.mem_erase.mpr ⟨hrs.symm, Finset.mem_univ s⟩
            calc ∏ k, dv k
                = dv r * ∏ k ∈ Finset.univ.erase r, dv k := by
                  rw [← Finset.mul_prod_erase _ _ hmr]
              _ = dv r * (dv s * ∏ k ∈
                    (Finset.univ.erase r).erase s, dv k) := by
                  congr 1; rw [← Finset.mul_prod_erase _ _ hms]
              _ = 1 := by
                  simp only [dv, if_pos rfl, if_neg hrs,
                    if_neg (Ne.symm hrs), ite_true, ite_false]
                  rw [Finset.prod_eq_one (fun k hk => by
                    simp only [Finset.mem_erase] at hk
                    simp [dv, hk.1, hk.2.1])]
                  simp [Complex.I_sq]
          let D : SpecialUnitaryGroup n :=
            ⟨Matrix.diagonal dv, hDu, hDd⟩
          have h1 := congr_fun (congr_fun (hcomm_su D) r) s
          simp only [Matrix.mul_apply] at h1
          rw [show ∑ k, (Matrix.diagonal dv) r k * g.val.val k s =
            dv r * g.val.val r s from by
            simp [Matrix.diagonal_apply, Finset.sum_ite_eq',
              Finset.mem_univ]] at h1
          rw [show ∑ k, g.val.val r k * (Matrix.diagonal dv) k s =
            g.val.val r s * dv s from by
            simp [Matrix.diagonal_apply, Finset.sum_ite_eq',
              Finset.mem_univ]] at h1
          simp only [dv, if_pos rfl, if_neg hrs,
            if_neg (Ne.symm hrs), ite_true, ite_false] at h1
          have h2 : (2 : ℂ) * (Complex.I * g.val.val r s) = 0 := by
            have : Complex.I * g.val.val r s +
              Complex.I * g.val.val r s = 0 := by
              linear_combination h1
            linear_combination this
          rcases mul_eq_zero.mp h2 with h | h
          · norm_num at h
          · exact (mul_eq_zero.mp h).resolve_left Complex.I_ne_zero
        -- All diagonal entries equal (Givens rotation witnesses)
        have hdiag : ∀ (r s : Fin n),
            g.val.val r r = g.val.val s s := by
          intro r s; by_cases hrs : r = s
          · subst hrs; rfl
          · -- g diagonal + commutes with all SU(n) implies
            -- g_{rr} = g_{ss}. Use Givens rotation witness.
            -- Step 1: diagonal commutativity extraction
            -- For diagonal g and any h in SU(n):
            --   (h*g)_{rs} = h_{rs}*g_{ss},
            --   (g*h)_{rs} = g_{rr}*h_{rs}.
            -- Commutativity forces g_{rr}*h_{rs} = h_{rs}*g_{ss}.
            have key : ∀ h : SpecialUnitaryGroup n,
                g.val.val r r * h.val r s =
                h.val r s * g.val.val s s := by
              intro h
              have hc := congr_fun (congr_fun (hcomm_su h) r) s
              simp only [Matrix.mul_apply] at hc
              -- Simplify LHS sum using g diagonal
              have lhs_eq : ∀ k, h.val r k * g.val.val k s =
                  if k = s then h.val r s * g.val.val s s
                  else 0 := fun k => by
                by_cases hk : k = s
                · rw [hk, if_pos rfl]
                · rw [hoff k s hk, mul_zero, if_neg hk]
              have rhs_eq : ∀ k, g.val.val r k * h.val k s =
                  if k = r then g.val.val r r * h.val r s
                  else 0 := fun k => by
                by_cases hk : k = r
                · rw [hk, if_pos rfl]
                · rw [hoff r k (Ne.symm hk), zero_mul, if_neg hk]
              have hlhs : ∑ k, h.val r k * g.val.val k s =
                  h.val r s * g.val.val s s :=
                (Finset.sum_eq_single s
                  (fun k _ hk => by rw [lhs_eq, if_neg hk])
                  (fun h => absurd (Finset.mem_univ s) h)).trans
                  (by rw [lhs_eq, if_pos rfl])
              have hrhs : ∑ k, g.val.val r k * h.val k s =
                  g.val.val r r * h.val r s :=
                (Finset.sum_eq_single r
                  (fun k _ hk => by rw [rhs_eq, if_neg hk])
                  (fun h => absurd (Finset.mem_univ r) h)).trans
                  (by rw [rhs_eq, if_pos rfl])
              rw [hlhs, hrhs] at hc; exact hc.symm
            -- Step 2: Givens rotation R in (r,s)-plane
            -- Use `set` to keep R opaque in the goal
            set R : Matrix (Fin n) (Fin n) ℂ := fun a b =>
              if a = r ∧ b = s then 1
              else if a = s ∧ b = r then -1
              else if a = b ∧ a ≠ r ∧ a ≠ s then 1
              else 0 with hR_def
            -- Helper: simplified row form of R
            have hR_entry : ∀ a k, R a k =
                if a = r ∧ k = s then 1
                else if a = s ∧ k = r then -1
                else if a = k ∧ a ≠ r ∧ a ≠ s then 1
                else 0 := fun a k => by rw [hR_def]
            -- Step 3: R has real entries (star = id)
            have hRreal : ∀ a b,
                star (R a b) = R a b := fun a b => by
              simp only [hR_entry]; split_ifs <;> simp
            -- Step 4: R*Rstar = 1 (unitarity)
            have hRu : R * Matrix.conjTranspose R = 1 := by
              ext a b
              simp only [Matrix.mul_apply, Matrix.conjTranspose_apply,
                Matrix.one_apply]
              simp_rw [hRreal]
              -- Each entry of R*R^T = delta_{ab}
              -- Use the row structure: each row has exactly one
              -- nonzero entry, and different rows hit different
              -- columns.
              -- Use R*R^T computed entry-by-entry
              -- Each row has exactly one nonzero entry,
              -- so (R*R^T)_{ab} = delta_{ab}.
              -- Column structure of R:
              --   Column r: R(s,r)=-1, rest 0
              --   Column s: R(r,s)=1, rest 0
              --   Column c: R(c,c)=1, rest 0 (c/=r,s)
              -- So R^T*R = 1 as well (columns orthonormal).
              -- We use a direct Finset.sum calculation.
              have hRsq : ∀ a b, ∑ k, R a k * R b k =
                  if a = b then 1 else 0 := by
                intro a b
                by_cases hab : a = b
                · rw [if_pos hab, hab]
                  -- ||row b||^2 = 1
                  have hsub : ∀ k, R b k * R b k =
                      if b = r then (if k = s then 1 else 0)
                      else if b = s then (if k = r then 1 else 0)
                      else (if b = k then 1 else 0) := by
                    intro k; simp only [hR_def]
                    by_cases hbr : b = r <;> by_cases hbs : b = s <;>
                      by_cases hkr : k = r <;> by_cases hks : k = s <;>
                      simp_all <;> ring
                  simp_rw [hsub]
                  split_ifs with hbr hbs
                  · exact Fintype.sum_ite_eq' s _
                  · exact Fintype.sum_ite_eq' r _
                  · -- sum of if b = k: rewrite to if k = b
                    have : (fun k => if b = k then (1:ℂ) else 0) =
                        fun k => if k = b then 1 else 0 := by
                      ext k; exact if_congr eq_comm rfl rfl
                    rw [this]; exact Fintype.sum_ite_eq' b _
                · rw [if_neg hab]
                  apply Finset.sum_eq_zero
                  intro k _; simp only [hR_def]
                  by_cases har : a = r <;> by_cases hbr : b = r <;>
                    by_cases has' : a = s <;> by_cases hbs : b = s <;>
                    by_cases hkr : k = r <;> by_cases hks : k = s
                  all_goals simp_all
                  all_goals first | ring | (intro h; simp_all)
              simp_rw [hRsq]
            -- Step 5: det R = 1
            have hRd : R.det = 1 := by
              rw [Matrix.det_apply',
                ← Finset.add_sum_erase _ _
                  (Finset.mem_univ (Equiv.swap r s))]
              -- All σ /= swap(r,s) have zero product
              rw [show ∑ σ ∈ Finset.univ.erase (Equiv.swap r s),
                ↑(Equiv.Perm.sign σ) * ∏ i, R (σ i) i = 0 from by
                apply Finset.sum_eq_zero; intro σ hσ
                rw [Finset.mem_erase] at hσ
                suffices ∏ i, R (σ i) i = 0 by
                  rw [this, mul_zero]
                by_contra hne
                exact hσ.1 (Equiv.ext fun i => by
                  have hpi : R (σ i) i ≠ 0 := fun h0 =>
                    hne (Finset.prod_eq_zero (Finset.mem_univ i) h0)
                  -- R(σ(i), i) /= 0 forces σ(i) to be the
                  -- unique nonzero row in column i
                  by_cases hir : i = r
                  · -- Column r: only R(s,r) = -1 is nonzero
                    rw [hir]; rw [hir] at hpi
                    rw [Equiv.swap_apply_left]
                    by_contra hne2
                    apply hpi
                    rw [hR_entry]
                    simp [hrs, Ne.symm hrs, hne2]
                  · by_cases his : i = s
                    · -- Column s: only R(r,s) = 1 is nonzero
                      rw [his]; rw [his] at hpi
                      rw [Equiv.swap_apply_right]
                      by_contra hne2
                      apply hpi
                      rw [hR_entry]
                      simp [hrs, Ne.symm hrs, hne2]
                    · -- Column i (i/=r,s): only R(i,i) = 1
                      rw [Equiv.swap_apply_of_ne_of_ne hir his]
                      by_contra hne2
                      apply hpi
                      rw [hR_entry]
                      simp [hir, his, hne2])]
              rw [add_zero, Equiv.Perm.sign_swap hrs]
              simp only [Units.val_neg, Units.val_one,
                Int.cast_neg, Int.cast_one]
              rw [← Finset.mul_prod_erase _ _
                    (Finset.mem_univ r),
                ← Finset.mul_prod_erase _ _
                  (Finset.mem_erase.mpr
                    ⟨Ne.symm hrs, Finset.mem_univ s⟩)]
              simp only [Equiv.swap_apply_left,
                Equiv.swap_apply_right, hR_entry]
              simp only [hrs, Ne.symm hrs, and_self, ite_true,
                and_true, ite_false, and_false, not_true,
                not_false_eq_true]
              rw [Finset.prod_eq_one fun k hk => by
                simp only [Finset.mem_erase] at hk
                have hks : k ≠ s := hk.1
                have hkr : k ≠ r := hk.2.1
                rw [Equiv.swap_apply_of_ne_of_ne hkr hks]
                simp only [hR_def]
                simp [hkr, hks]]
              ring
            -- Step 6: Construct Rsu in SU(n) and extract
            let Rsu : SpecialUnitaryGroup n := ⟨R, hRu, hRd⟩
            have hRrs : Rsu.val r s = 1 := by
              show R r s = 1
              rw [hR_entry]; simp [hrs]
            have := key Rsu
            rw [hRrs, mul_one, one_mul] at this; exact this
        -- g is scalar
        have hscalar : g.val.val ∈
            Set.range (Matrix.scalar (Fin n)) :=
          ⟨g.val.val ⟨0, by omega⟩ ⟨0, by omega⟩,
           Matrix.ext fun a b => by
            simp only [Matrix.scalar_apply, Matrix.diagonal_apply]
            split_ifs with hab
            · subst hab; exact (hdiag _ _).symm
            · exact (hoff a b hab).symm⟩
        obtain ⟨c, hc⟩ := hscalar
        rw [Subgroup.mem_center_iff]; intro k
        apply Subtype.ext
        simp only [Matrix.SpecialLinearGroup.coe_mul]
        rw [← hc]
        exact (Matrix.scalar_commute c
          (Commute.all c) k.val).symm⟩ :
        Subgroup.center
          (Matrix.SpecialLinearGroup (Fin n) ℂ)))
  intro ⟨g, hg⟩ ⟨h, hh⟩ heq
  simp only [Subtype.mk.injEq] at heq
  exact Subtype.ext (hsuToSL_inj heq)

/-!
### Pure-kernel algebraic simplicity of PSU(2) and center structure of SO(3), SU(2), PSU(2)
-/

/-- In any group `G`, a normal subgroup `K` of cardinality 2 is contained in the center of `G`.

    **Proof:** Any element `k ∈ K` is either `1` (which commutes with all of `G`) or the unique
    non-identity element of `K`. By normality, every conjugate `g * k * g⁻¹` lies in `K` and is
    non-identity when `k ≠ 1`, so `g * k * g⁻¹ = k`, i.e., `g * k = k * g`. -/
theorem normal_subgroup_ncard_two_le_center {G : Type*} [Group G]
    (K : Subgroup G) [hK : K.Normal] (hcard : Set.ncard (K : Set G) = 2) :
    K ≤ Subgroup.center G := by
  intro k hk
  rw [Subgroup.mem_center_iff]
  intro g
  by_cases hk1 : k = 1
  · subst hk1; simp
  · have hpair_sub : ({1, k} : Set G) ⊆ (K : Set G) := by
      intro x hx
      rcases Set.mem_insert_iff.mp hx with rfl | hxk
      · exact K.one_mem
      · rw [Set.mem_singleton_iff.mp hxk]; exact hk
    have hK_fin : Set.Finite (K : Set G) :=
      Set.finite_of_ncard_ne_zero (by rw [hcard]; omega)
    have hpair_card : Set.ncard ({1, k} : Set G) = 2 :=
      Set.ncard_pair (Ne.symm hk1)
    have hpair_eq : ({1, k} : Set G) = (K : Set G) :=
      Set.eq_of_subset_of_ncard_le hpair_sub (by rw [hcard, hpair_card]) hK_fin
    have hconj_mem : g * k * g⁻¹ ∈ ({1, k} : Set G) := by
      rw [hpair_eq]
      exact hK.conj_mem k hk g
    rcases Set.mem_insert_iff.mp hconj_mem with hconj1 | hconjk
    · exfalso
      apply hk1
      calc k = g⁻¹ * (g * k * g⁻¹) * g := by group
        _ = g⁻¹ * 1 * g := by rw [hconj1]
        _ = 1 := by group
    · have hgk : g * k * g⁻¹ = k := Set.mem_singleton_iff.mp hconjk
      calc g * k = (g * k * g⁻¹) * g := by group
        _ = k * g := by rw [hgk]

#check @normal_subgroup_ncard_two_le_center

/-- The center of `SO(3)` is trivial (`⊥`).

    **Proof:** The center is a normal subgroup of `SO(3)`. By algebraic simplicity of `SO(3)`
    (`so3_no_proper_normal_subgroup`), if the center were non-trivial it would equal `⊤`, making
    `SO(3)` abelian — contradicting `so_non_abelian 3`. -/
theorem so3_center_eq_bot :
    Subgroup.center (SpecialOrthogonalGroup 3) = ⊥ := by
  by_contra hne
  have htop : Subgroup.center (SpecialOrthogonalGroup 3) = ⊤ :=
    so3_no_proper_normal_subgroup _ inferInstance hne
  apply so_non_abelian 3 (by omega)
  intro g h
  have hg : g ∈ Subgroup.center (SpecialOrthogonalGroup 3) := by
    rw [htop]; exact Subgroup.mem_top g
  exact (Subgroup.mem_center_iff.mp hg h).symm

#check @so3_center_eq_bot
example : (1 : SpecialOrthogonalGroup 3) ∈ Subgroup.center (SpecialOrthogonalGroup 3) :=
  (Subgroup.center (SpecialOrthogonalGroup 3)).one_mem

/-- The center of `SU(2)` has cardinality 2 (`{I, -I}`).

    **Proof:** For the double cover `ρ : SU(2) →* SO(3)` (`SU2_double_covers_SO3`),
    `ker(ρ)` is a normal subgroup of cardinality 2, so `ker(ρ) ≤ Z(SU(2))` by
    `normal_subgroup_ncard_two_le_center`. Conversely, `ρ` maps `Z(SU(2))` into `Z(SO(3))`
    since `ρ` is surjective, and `Z(SO(3)) = ⊥` by `so3_center_eq_bot`, so `Z(SU(2)) ≤ ker(ρ)`.
    Hence `Z(SU(2)) = ker(ρ)` has cardinality 2. -/
theorem su2_center_ncard :
    Set.ncard (Subgroup.center (SpecialUnitaryGroup 2) : Set (SpecialUnitaryGroup 2)) = 2 := by
  obtain ⟨ρ, hρ_surj, hker_card⟩ := SpecialOrthogonalGroup.SU2_double_covers_SO3
  have hker_eq : ρ.ker = Subgroup.center (SpecialUnitaryGroup 2) := by
    apply le_antisymm
    · exact normal_subgroup_ncard_two_le_center ρ.ker hker_card
    · intro z hz
      rw [MonoidHom.mem_ker, ← Subgroup.mem_bot, ← so3_center_eq_bot, Subgroup.mem_center_iff]
      intro y
      obtain ⟨g, rfl⟩ := hρ_surj y
      rw [← map_mul, Subgroup.mem_center_iff.mp hz g, map_mul]
  rw [← hker_eq]
  exact hker_card

#check @su2_center_ncard

/-- **Falsifier (SU(2) vs PSU(2) algebraic simplicity):**
    The center `Z(SU(2))` is a proper non-trivial normal subgroup of `SU(2)`:
    `Z(SU(2)) ≠ ⊥` and `Z(SU(2)) ≠ ⊤`. Thus `SU(2)` is NOT simple as an abstract group
    (unlike `SO(3)` and `PSU(2)`), which is why `CompactSimpleLieGroup` restricts simplicity
    to *connected* closed normal subgroups (`su2_simple`). -/
theorem su2_center_ne_bot_and_ne_top :
    Subgroup.center (SpecialUnitaryGroup 2) ≠ ⊥ ∧
      Subgroup.center (SpecialUnitaryGroup 2) ≠ ⊤ := by
  constructor
  · intro hbot
    have hcard := su2_center_ncard
    rw [hbot, Subgroup.coe_bot, Set.ncard_singleton] at hcard
    omega
  · intro htop
    apply su_non_abelian 2 (by omega)
    intro g h
    have hg : g ∈ Subgroup.center (SpecialUnitaryGroup 2) := by
      rw [htop]; exact Subgroup.mem_top g
    exact (Subgroup.mem_center_iff.mp hg h).symm

#check @su2_center_ne_bot_and_ne_top

/-- Every normal subgroup `N` of `SU(2)` containing the center `Z(SU(2))` is either
    `Z(SU(2))` itself or the whole group `⊤`.

    **Proof:** Under the surjective double cover `ρ : SU(2) →* SO(3)` with `ker(ρ) = Z(SU(2))`,
    the image `ρ(N)` is a normal subgroup of `SO(3)`. By algebraic simplicity of `SO(3)`
    (`so3_no_proper_normal_subgroup`), either `ρ(N) = ⊥` (so `N ≤ ker(ρ) = Z(SU(2))`, giving
    `N = Z(SU(2))`) or `ρ(N) = ⊤` (so `N · ker(ρ) = ⊤`, and since `ker(ρ) ≤ Z(SU(2)) ≤ N`,
    `N = ⊤`). -/
theorem su2_normal_above_center_dichotomy
    (N : Subgroup (SpecialUnitaryGroup 2)) (hN : N.Normal)
    (hZ : Subgroup.center (SpecialUnitaryGroup 2) ≤ N) :
    N = Subgroup.center (SpecialUnitaryGroup 2) ∨ N = ⊤ := by
  obtain ⟨ρ, hρ_surj, hker_card⟩ := SpecialOrthogonalGroup.SU2_double_covers_SO3
  have hker_le_Z : ρ.ker ≤ Subgroup.center (SpecialUnitaryGroup 2) :=
    normal_subgroup_ncard_two_le_center ρ.ker hker_card
  have hρN_normal : (N.map ρ).Normal := hN.map ρ hρ_surj
  by_cases hbot : N.map ρ = ⊥
  · left
    rw [Subgroup.map_eq_bot_iff] at hbot
    exact le_antisymm (hbot.trans hker_le_Z) hZ
  · right
    have htop : N.map ρ = ⊤ := so3_no_proper_normal_subgroup (N.map ρ) hρN_normal hbot
    rw [eq_top_iff]
    intro g _
    have hg_in : ρ g ∈ N.map ρ := by rw [htop]; exact Subgroup.mem_top _
    obtain ⟨n, hn_mem, hn_eq⟩ := Subgroup.mem_map.mp hg_in
    have hker_mem : n⁻¹ * g ∈ ρ.ker := by
      rw [MonoidHom.mem_ker, map_mul, map_inv, hn_eq, inv_mul_cancel]
    have hg_eq : g = n * (n⁻¹ * g) := by group
    rw [hg_eq]
    exact N.mul_mem hn_mem (hZ (hker_le_Z hker_mem))

#check @su2_normal_above_center_dichotomy

/-- `PSU(2) = SU(2) / Z(SU(2))` is algebraically simple: every normal subgroup is `⊥` or `⊤`.

    **Proof:** Let `π : SU(2) →* PSU(2)` be the canonical quotient map and `M` a normal
    subgroup of `PSU(2)`. Its preimage `N = M.comap π` is a normal subgroup of `SU(2)`
    containing `ker(π) = Z(SU(2))`. By `su2_normal_above_center_dichotomy`, either
    `N = Z(SU(2))` (so `M = π(N) = ⊥`) or `N = ⊤` (so `M = π(⊤) = ⊤` by surjectivity of `π`).
    This establishes the `n = 2` case of `psu_simple_axiom` in the pure Lean kernel. -/
theorem psu2_simple :
    ∀ (M : Subgroup (SpecialUnitaryGroup 2 ⧸ Subgroup.center
        (SpecialUnitaryGroup 2))),
      M.Normal → M = ⊥ ∨ M = ⊤ := by
  intro M hM
  set Z := Subgroup.center (SpecialUnitaryGroup 2)
  let π := QuotientGroup.mk' Z
  have hπ_surj : Function.Surjective π := QuotientGroup.mk'_surjective Z
  have hπ_ker : π.ker = Z := QuotientGroup.ker_mk' Z
  have hN_normal : (M.comap π).Normal := hM.comap π
  have hker_le : π.ker ≤ M.comap π := fun z hz => by
    rw [Subgroup.mem_comap, MonoidHom.mem_ker.mp hz]
    exact M.one_mem
  have hZ_le : Z ≤ M.comap π := (le_of_eq hπ_ker.symm).trans hker_le
  have hmap_comap : (M.comap π).map π = M :=
    Subgroup.map_comap_eq_self_of_surjective hπ_surj M
  rcases su2_normal_above_center_dichotomy (M.comap π) hN_normal hZ_le with hN_eq_Z | hN_eq_top
  · left
    rw [← hmap_comap, hN_eq_Z, Subgroup.map_eq_bot_iff]
    exact le_of_eq hπ_ker.symm
  · right
    rw [← hmap_comap, hN_eq_top]
    exact Subgroup.map_top_of_surjective π hπ_surj

#check @psu2_simple

/-- Every non-trivial normal subgroup of `PSU(2)` equals the whole group `⊤`. -/
theorem psu2_normal_ne_bot_eq_top
    (M : Subgroup (SpecialUnitaryGroup 2 ⧸ Subgroup.center (SpecialUnitaryGroup 2)))
    (hM : M.Normal) (hne : M ≠ ⊥) : M = ⊤ :=
  (psu2_simple M hM).resolve_left hne

#check @psu2_normal_ne_bot_eq_top

/-- `PSU(2) = SU(2) / Z(SU(2))` is non-abelian.

    **Proof:** If `PSU(2)` were abelian, every commutator `(h * g)⁻¹ * (g * h)` in `SU(2)`
    would lie in `Z(SU(2))`. Since `ρ : SU(2) →* SO(3)` maps `Z(SU(2))` into `Z(SO(3)) = ⊥`,
    `ρ(g)` and `ρ(h)` would commute for all `g, h ∈ SU(2)`. By surjectivity of `ρ`, `SO(3)`
    would be abelian, contradicting `so_non_abelian 3`. -/
theorem psu2_non_abelian :
    ¬ ∀ (x y : SpecialUnitaryGroup 2 ⧸ Subgroup.center (SpecialUnitaryGroup 2)),
      x * y = y * x := by
  intro hcomm
  obtain ⟨ρ, hρ_surj, _⟩ := SpecialOrthogonalGroup.SU2_double_covers_SO3
  have hZ_le_ker : Subgroup.center (SpecialUnitaryGroup 2) ≤ ρ.ker := by
    intro z hz
    rw [MonoidHom.mem_ker, ← Subgroup.mem_bot, ← so3_center_eq_bot, Subgroup.mem_center_iff]
    intro y
    obtain ⟨g, rfl⟩ := hρ_surj y
    rw [← map_mul, Subgroup.mem_center_iff.mp hz g, map_mul]
  apply so_non_abelian 3 (by omega)
  intro A B
  obtain ⟨g, rfl⟩ := hρ_surj A
  obtain ⟨h, rfl⟩ := hρ_surj B
  let Z := Subgroup.center (SpecialUnitaryGroup 2)
  let π := QuotientGroup.mk' Z
  have hπ_eq : π (h * g) = π (g * h) := by
    rw [map_mul, map_mul, hcomm (π h) (π g)]
  obtain ⟨z, hz_mem, hz_eq⟩ := (QuotientGroup.mk'_eq_mk' Z).mp hπ_eq
  have hρz : ρ z = 1 := MonoidHom.mem_ker.mp (hZ_le_ker hz_mem)
  calc ρ g * ρ h = ρ (g * h) := (map_mul ρ g h).symm
    _ = ρ (h * g * z) := by rw [hz_eq]
    _ = ρ (h * g) * ρ z := map_mul ρ (h * g) z
    _ = ρ h * ρ g := by rw [hρz, mul_one, map_mul]

#check @psu2_non_abelian

/-- The center of `PSU(2) = SU(2) / Z(SU(2))` is trivial (`⊥`).

    **Proof:** The center of `PSU(2)` is a normal subgroup. By `psu2_simple`, it is either
    `⊥` or `⊤`. It cannot be `⊤` since `PSU(2)` is non-abelian (`psu2_non_abelian`). -/
theorem psu2_center_eq_bot :
    Subgroup.center (SpecialUnitaryGroup 2 ⧸ Subgroup.center (SpecialUnitaryGroup 2)) = ⊥ := by
  rcases psu2_simple
      (Subgroup.center (SpecialUnitaryGroup 2 ⧸ Subgroup.center (SpecialUnitaryGroup 2)))
      inferInstance with hbot | htop
  · exact hbot
  · exfalso
    apply psu2_non_abelian
    intro x y
    have hx : x ∈ Subgroup.center
        (SpecialUnitaryGroup 2 ⧸ Subgroup.center (SpecialUnitaryGroup 2)) := by
      rw [htop]; exact Subgroup.mem_top x
    exact (Subgroup.mem_center_iff.mp hx y).symm

#check @psu2_center_eq_bot

/-- Every special unitary matrix of size two admits a square root. The root is
obtained by halving its global axis-angle parameter. -/
theorem su2_square_surjective :
    Function.Surjective (fun U : SpecialUnitaryGroup 2 => U ^ 2) := by
  intro U
  obtain ⟨n, θ, hn, _, _, hU, _⟩ :=
    SpecialUnitaryGroup.SU2.exists_unit_axis_angle_toR4 U
  let u : SpecialUnitaryGroup.SU2.S2 :=
    ⟨n, mem_sphere_zero_iff_norm.mpr hn⟩
  refine ⟨SpecialUnitaryGroup.SU2.su2AxisAngle u (θ / 2), ?_⟩
  change SpecialUnitaryGroup.SU2.su2AxisAngle u (θ / 2) ^ 2 = U
  rw [pow_two, ← SpecialUnitaryGroup.SU2.su2AxisAngle_add,
    show θ / 2 + θ / 2 = θ by ring]
  apply SpecialUnitaryGroup.SU2.toR4_injective
  rw [SpecialUnitaryGroup.SU2.toR4_su2AxisAngle]
  exact hU.symm

/-- Every element of the center of `SU(2)` squares to one. -/
theorem su2_center_sq_eq_one (z : SpecialUnitaryGroup 2)
    (hz : z ∈ Subgroup.center (SpecialUnitaryGroup 2)) : z ^ 2 = 1 := by
  have hcard : Nat.card (Subgroup.center (SpecialUnitaryGroup 2)) = 2 :=
    su2_center_ncard
  have h := @pow_card_eq_one' (Subgroup.center (SpecialUnitaryGroup 2)) _
    ⟨z, hz⟩
  rw [hcard] at h
  exact congrArg Subtype.val h

/-- Every normal subgroup of `SU(2)` that is not contained in the center is
all of `SU(2)`. The finite central obstruction disappears because every element
has a square root; no topological closure hypothesis is required. -/
theorem su2_normal_noncentral_eq_top
    (N : Subgroup (SpecialUnitaryGroup 2)) (hN : N.Normal)
    (hcentral : ¬ N ≤ Subgroup.center (SpecialUnitaryGroup 2)) : N = ⊤ := by
  let π := QuotientGroup.mk' (Subgroup.center (SpecialUnitaryGroup 2))
  have hmap : N.map π = ⊤ := by
    rcases psu2_simple (N.map π)
        (hN.map π (QuotientGroup.mk'_surjective _)) with hbot | htop
    · exact False.elim (hcentral (by
        rwa [Subgroup.map_eq_bot_iff, QuotientGroup.ker_mk'] at hbot))
    · exact htop
  exact SpecialUnitaryNormalReduction.eq_top_of_map_center_eq_top N 2
    su2_square_surjective su2_center_sq_eq_one hmap

#check @su2_square_surjective
#check @su2_normal_noncentral_eq_top
assert_pure_kernel su2_square_surjective
assert_pure_kernel su2_center_sq_eq_one
assert_pure_kernel su2_normal_noncentral_eq_top

/-- In every dimension at least two, a noncentral normal subgroup of SU(n)
is the whole group. This is algebraic simplicity modulo the center, with no
closedness or connectedness assumption on the normal subgroup. -/
theorem sun_normal_noncentral_eq_top (n : ℕ) (hn : 2 ≤ n)
    (N : Subgroup (SpecialUnitaryGroup n)) (hN : N.Normal)
    (hcentral : ¬ N ≤ Subgroup.center (SpecialUnitaryGroup n)) : N = ⊤ := by
  letI : N.Normal := hN
  exact SpecialUnitaryNormalReduction.normal_noncentral_eq_top_of_su2
    su2_normal_noncentral_eq_top hn N hcentral

/-- PSU(n) is algebraically simple for every n ≥ 2, preserving the original
session-236 declaration type. The proof uses spectral diagonalization,
two-coordinate SU(2) commutators, and finite diagonal phase factorization. -/
private theorem psu_simple_axiom (n : ℕ) (_hn : 2 ≤ n) :
    ∀ (M : Subgroup (SpecialUnitaryGroup n ⧸ Subgroup.center
        (SpecialUnitaryGroup n))), M.Normal → M = ⊥ ∨ M = ⊤ := by
  exact SpecialUnitaryNormalReduction.quotient_center_simple_of_normal_dichotomy
    (sun_normal_noncentral_eq_top n _hn)

/-- Algebraic simplicity of PSU(n), proved by the coordinate SU(2) argument. -/
private lemma psu_simple (n : ℕ) (hn : 2 ≤ n) :
    ∀ (M : Subgroup (SpecialUnitaryGroup n ⧸ Subgroup.center
        (SpecialUnitaryGroup n))), M.Normal → M = ⊥ ∨ M = ⊤ :=
  psu_simple_axiom n hn

/-- Every abstract normal subgroup of PSU(n) is trivial or the whole group. -/
theorem psu_algebraically_simple (n : ℕ) (hn : 2 ≤ n) :
    ∀ (M : Subgroup (SpecialUnitaryGroup n ⧸ Subgroup.center
        (SpecialUnitaryGroup n))), M.Normal → M = ⊥ ∨ M = ⊤ :=
  psu_simple n hn

example : ∀ M : Subgroup (SpecialUnitaryGroup 3 ⧸ Subgroup.center
    (SpecialUnitaryGroup 3)), M.Normal → M = ⊥ ∨ M = ⊤ :=
  psu_algebraically_simple 3 (by norm_num)

/-- The quotient by the center is essential: SU(2) itself has a proper,
nontrivial normal subgroup. -/
example : ∃ N : Subgroup (SpecialUnitaryGroup 2),
    N.Normal ∧ N ≠ ⊥ ∧ N ≠ ⊤ :=
  ⟨Subgroup.center _, inferInstance, su2_center_ne_bot_and_ne_top⟩

assert_pure_kernel sun_normal_noncentral_eq_top
assert_pure_kernel psu_simple_axiom
assert_pure_kernel psu_simple
assert_pure_kernel psu_algebraically_simple
#print axioms psu_algebraically_simple

/-- SU(n) simplicity for n ≥ 3: every connected closed normal
    subgroup is ⊥ or ⊤. Reduces to `psu_simple` (algebraic
    simplicity of PSU(n) = SU(n)/Z) via the center quotient:
    - If π(N) = ⊥ in PSU(n), then N ≤ Z (finite center),
      contradicting N infinite (connected + T2 + nontrivial).
    - If π(N) = PSU(n), then [SU(n):N] ≤ |Z| = n (finite
      index), so N = SU(n) by `connected_group_no_proper_
      finite_index`.
    Reference: Knapp, Lie Groups Beyond an Introduction,
      Thm IV.8 -/
private lemma sun_simple (n : ℕ) (hn : 3 ≤ n) :
    ∀ (N : Subgroup (SpecialUnitaryGroup n)), N.Normal →
      IsClosed (N : Set (SpecialUnitaryGroup n)) →
      ConnectedSpace N → N = ⊥ ∨ N = ⊤ := by
  intro N hN hcl hconn
  -- Case split: N = ⊥ or N contains a non-identity element
  by_cases hbot : N = ⊥
  · exact Or.inl hbot
  · right
    -- N ≠ ⊥, so there exists a non-identity element in N
    have ⟨g, hg_mem, hg_ne⟩ : ∃ g ∈ N, g ≠ 1 := by
      by_contra h; push_neg at h; apply hbot
      ext x; simp only [Subgroup.mem_bot]
      exact ⟨fun hx => h x hx, fun hx => hx ▸ N.one_mem⟩
    -- N is connected, T2, and nontrivial, so N is infinite
    have hN_inf : Set.Infinite (N : Set (SpecialUnitaryGroup n)) := by
      have hnt : Set.Nontrivial (N : Set (SpecialUnitaryGroup n)) :=
        ⟨1, N.one_mem, g, hg_mem, fun h => hg_ne h.symm⟩
      have hpc : IsPreconnected (N : Set (SpecialUnitaryGroup n)) :=
        isPreconnected_iff_preconnectedSpace.mpr
          hconn.toPreconnectedSpace
      haveI : T2Space (SpecialUnitaryGroup n) := instT2SpaceSubtype
      exact hpc.infinite_of_nontrivial hnt
    -- Key infrastructure
    haveI : IsTopologicalGroup (SpecialUnitaryGroup n) :=
      { continuous_mul := by
          apply Continuous.subtype_mk
          exact continuous_subtype_val.fst'.matrix_mul
            continuous_subtype_val.snd'
        continuous_inv := by
          apply Continuous.subtype_mk
          exact continuous_subtype_val.matrix_conjTranspose }
    haveI : ConnectedSpace (SpecialUnitaryGroup n) :=
      SpecialUnitaryGroup.connected n (by omega)
    -- Let Z = center of SU(n) and π : SU(n) → PSU(n) = SU(n)/Z
    set Z := Subgroup.center (SpecialUnitaryGroup n)
    let π := QuotientGroup.mk' Z
    -- π(N) is a normal subgroup of PSU(n)
    have hπN_normal : (N.map π).Normal :=
      hN.map π (QuotientGroup.mk'_surjective Z)
    -- Z(SU(n)) = {ωI : ωⁿ = 1} is finite (n elements).
    -- Proof: central elements are scalar (Schur's lemma for
    -- the standard representation), and ωI ∈ SU(n) requires
    -- ωⁿ = 1 (det = 1). The n-th roots of unity are finite.
    haveI : Finite Z := sun_center_finite n (by omega)
    -- By PSU(n) simplicity: π(N) = ⊥ or π(N) = ⊤
    rcases psu_simple n (by omega) (N.map π) hπN_normal with
      hπbot | hπtop
    · -- Case π(N) = ⊥: N ≤ Z (center)
      exfalso
      rw [Subgroup.map_eq_bot_iff] at hπbot
      rw [QuotientGroup.ker_mk'] at hπbot
      have hN_le_Z : (N : Set (SpecialUnitaryGroup n)) ⊆ Z :=
        hπbot
      exact hN_inf (Set.toFinite (Z : Set _) |>.subset hN_le_Z)
    · -- Case π(N) = PSU(n) (= ⊤)
      -- For every g ∈ SU(n), π(g) ∈ π(N), so ∃ n_g ∈ N with
      -- π(n_g) = π(g), meaning g = n_g · z for some z ∈ Z.
      -- So every coset of N is of the form z·N for z ∈ Z.
      -- Since Z is finite, SU(n)/N is finite.
      have hfin_quot : Finite (SpecialUnitaryGroup n ⧸ N) := by
        -- Build a surjection Z → SU(n)/N: z ↦ z·N
        -- For any coset q, lift to g ∈ SU(n), find n_g ∈ N
        -- with π(n_g) = π(g), then g = n_g * z for z ∈ Z,
        -- and q = z·N.
        apply Finite.of_surjective
          (fun (z : Z) => QuotientGroup.mk' N (z : SpecialUnitaryGroup n))
        intro q
        obtain ⟨g, rfl⟩ := QuotientGroup.mk'_surjective N q
        -- π(g) ∈ π(N) = ⊤ since π(N) = ⊤
        have hg_in : π g ∈ N.map π := by
          rw [hπtop]; exact Subgroup.mem_top _
        obtain ⟨a, ha_mem, ha_eq⟩ :=
          Subgroup.mem_map.mp hg_in
        -- π(a) = π(g) means a⁻¹g ∈ ker(π) = Z
        have hmem : a⁻¹ * g ∈ Z := by
          have hker : (QuotientGroup.mk' Z).ker = Z :=
            QuotientGroup.ker_mk' Z
          rw [← hker, MonoidHom.mem_ker, map_mul, map_inv,
            ha_eq, inv_mul_cancel]
        refine ⟨⟨a⁻¹ * g, hmem⟩, ?_⟩
        rw [QuotientGroup.mk'_eq_mk']
        refine ⟨g⁻¹ * a * g, ?_, by group⟩
        have := hN.conj_mem a ha_mem g⁻¹
        rwa [inv_inv] at this
      haveI : N.FiniteIndex :=
        ⟨Subgroup.index_ne_zero_of_finite⟩
      exact connected_group_no_proper_finite_index N hcl

/-!
### No-small-subgroups for matrix groups

The matrix exponential is a local homeomorphism near 0 (by the inverse function
theorem), and `exp(n • X) = (exp X) ^ n`. Any subgroup contained in the image of
a small ball around 0 must be trivial, since non-zero `X` would give `n • X` escaping
the ball. We use the L2 operator norm (`Matrix.Norms.L2Operator`), which is
topology-compatible with the existing product topology on matrices.
-/

section MatrixNSS
open scoped Matrix.Norms.L2Operator

/-- No small subgroups for matrix groups over ℝ: there exists a neighborhood of `1` in
    `Matrix (Fin m) (Fin m) ℝ` such that any subgroup of `Matrix (Fin m) (Fin m) ℝ`
    (under multiplication) contained in that neighborhood is trivial.

    This is the key technical lemma used for both SO(n) and SU(n).
    The proof uses the inverse function theorem on the matrix exponential. -/
private lemma matrix_noSmallSubgroups_real (m : ℕ) :
    ∃ U ∈ nhds (1 : Matrix (Fin m) (Fin m) ℝ),
      ∀ (X : Matrix (Fin m) (Fin m) ℝ), (∀ k : ℕ, X ^ k ∈ U) → X = 1 := by
  -- Provide NormedAlgebra ℚ instance needed by exp_nsmul
  haveI : NormedAlgebra ℚ (Matrix (Fin m) (Fin m) ℝ) :=
    NormedAlgebra.restrictScalars ℚ ℝ _
  -- The matrix exponential has strict Frechet derivative Id at 0.
  have hexp : HasStrictFDerivAt NormedSpace.exp
      (ContinuousLinearEquiv.refl ℝ (Matrix (Fin m) (Fin m) ℝ) :
        Matrix (Fin m) (Fin m) ℝ →L[ℝ] Matrix (Fin m) (Fin m) ℝ)
      (0 : Matrix (Fin m) (Fin m) ℝ) := by
    convert @hasStrictFDerivAt_exp_zero ℝ (Matrix (Fin m) (Fin m) ℝ) _ _ _ _ <;> rfl
  -- By the IFT, exp is a local homeomorphism near 0.
  let e := hexp.toOpenPartialHomeomorph NormedSpace.exp
  -- e.source is open, contains 0; exp is injective on e.source.
  have h0_src : (0 : Matrix (Fin m) (Fin m) ℝ) ∈ e.source :=
    hexp.mem_toOpenPartialHomeomorph_source
  have h1_tgt : NormedSpace.exp (0 : Matrix (Fin m) (Fin m) ℝ) ∈ e.target :=
    hexp.image_mem_toOpenPartialHomeomorph_target
  rw [NormedSpace.exp_zero] at h1_tgt
  -- Find r > 0 with Metric.ball 0 r ⊆ e.source
  obtain ⟨r, hr_pos, hr_sub⟩ : ∃ r > 0, Metric.ball 0 r ⊆ e.source := by
    rcases Metric.isOpen_iff.mp e.open_source 0 h0_src with ⟨r, hr, hr_sub⟩
    exact ⟨r, hr, hr_sub⟩
  -- Define U = exp(Metric.ball 0 (r/2)).
  -- Since exp is a homeomorphism from e.source to e.target, and
  -- Metric.ball 0 (r/2) ⊆ e.source, its image is open in the matrix topology.
  set halfr := r / 2 with halfr_def
  have halfr_pos : 0 < halfr := by positivity
  have ball_sub : Metric.ball 0 halfr ⊆ e.source := by
    intro x hx; apply hr_sub
    rw [Metric.mem_ball] at hx ⊢; linarith
  -- U is the image of the half-ball under exp (via the partial homeomorphism)
  set U := e '' (Metric.ball (0 : Matrix (Fin m) (Fin m) ℝ) halfr) with U_def
  -- U is open: e maps open subsets of its source to open sets
  have hU_open : IsOpen U := by
    apply e.isOpen_image_of_subset_source (Metric.isOpen_ball) ball_sub
  -- 1 ∈ U (since exp(0) = 1 and 0 ∈ ball)
  have h1_U : (1 : Matrix (Fin m) (Fin m) ℝ) ∈ U := by
    rw [U_def]; exact ⟨0, Metric.mem_ball_self halfr_pos,
      (hexp.toOpenPartialHomeomorph_coe ▸ NormedSpace.exp_zero)⟩
  -- U is a neighborhood of 1
  refine ⟨U, hU_open.mem_nhds h1_U, ?_⟩
  -- Now prove: if all powers of X are in U, then X = 1
  intro X hX_pow
  -- X = X^1 ∈ U, so X = exp(Y) for some Y in the half-ball
  obtain ⟨Y, hY_ball, hY_eq⟩ : ∃ Y ∈ Metric.ball (0 : Matrix (Fin m) (Fin m) ℝ) halfr,
      e Y = X := by
    obtain ⟨Y, hY, hYe⟩ := hX_pow 1
    rw [pow_one] at hYe
    exact ⟨Y, hY, hYe⟩
  -- Also X^0 = 1 ∈ U. We don't need this but it's useful context.
  -- The key: X^k = exp(k • Y) for all k.
  -- We use: e Y = exp(Y) (since e = exp on source)
  have hY_src : Y ∈ e.source := ball_sub hY_ball
  have hY_exp : NormedSpace.exp Y = X := by
    rwa [← hexp.toOpenPartialHomeomorph_coe]
  -- Claim: for all k, k • Y ∈ Metric.ball 0 halfr.
  -- This is proved by induction using the NSS argument.
  suffices hsmall : ∀ k : ℕ, k • Y ∈ Metric.ball (0 : Matrix (Fin m) (Fin m) ℝ) halfr by
    -- If Y ≠ 0, then ‖k • Y‖ → ∞, contradicting membership in the ball.
    by_contra hY_ne
    push_neg at hY_ne
    -- Y ≠ 0 means ‖Y‖ > 0
    have hY_norm_pos : 0 < ‖Y‖ := norm_pos_iff.mpr (fun h => by
      apply hY_ne; rw [← hY_exp, h, NormedSpace.exp_zero])
    -- Choose k large enough that k * ‖Y‖ ≥ halfr
    obtain ⟨k, hk⟩ := exists_nat_gt (halfr / ‖Y‖)
    have hk_bound : halfr < k * ‖Y‖ := by
      rwa [div_lt_iff₀ hY_norm_pos] at hk
    -- But k • Y ∈ ball 0 halfr means ‖k • Y‖ < halfr
    have := Metric.mem_ball.mp (hsmall k)
    simp only [dist_zero_right] at this
    -- ‖k • Y‖ = k * ‖Y‖ (using the NormedSpace structure)
    rw [RCLike.norm_nsmul (K := ℝ), nsmul_eq_mul] at this
    linarith
  -- Prove all k, k • Y in ball 0 halfr by induction.
  intro k; induction k with
  | zero =>
    simp only [zero_smul]
    exact Metric.mem_ball.mpr (by simp [halfr_pos])
  | succ k ih =>
    -- We know X^(k+1) in U, so X^(k+1) = e(Z) for some Z in ball 0 halfr.
    obtain ⟨Z, hZ_ball, hZ_eq⟩ := hX_pow (k + 1)
    -- X^(k+1) = exp((k+1) • Y) by exp_nsmul.
    have hpow_exp : X ^ (k + 1) = NormedSpace.exp ((k + 1) • Y) := by
      rw [← hY_exp, ← NormedSpace.exp_nsmul]
    -- (k+1) • Y in e.source: norm < r since k•Y and Y are each < r/2
    have hk_norm : (k : ℝ) * ‖Y‖ < halfr := by
      have h1 := Metric.mem_ball.mp ih
      rwa [dist_zero_right, RCLike.norm_nsmul (K := ℝ), nsmul_eq_mul] at h1
    have hY_norm : ‖Y‖ < halfr := by
      rwa [Metric.mem_ball, dist_zero_right] at hY_ball
    have hsucc_src : (k + 1) • Y ∈ e.source := by
      apply hr_sub; rw [Metric.mem_ball, dist_zero_right]
      rw [RCLike.norm_nsmul (K := ℝ), nsmul_eq_mul, Nat.cast_succ, add_mul, one_mul]
      linarith
    -- Z ∈ e.source
    have hZ_src : Z ∈ e.source := ball_sub hZ_ball
    -- e(Z) = X^(k+1) = exp((k+1)•Y) = e((k+1)•Y)
    have heq : e Z = e ((k + 1) • Y) := by
      rw [hZ_eq, hpow_exp, hexp.toOpenPartialHomeomorph_coe]
    -- By injectivity of e on e.source: Z = (k+1)•Y
    have hinj := e.injOn hZ_src hsucc_src heq
    -- So (k+1)•Y = Z ∈ ball 0 halfr
    rw [← hinj]; exact hZ_ball

/-- No small subgroups for matrix groups over ℂ: parallel to the real case. -/
private lemma matrix_noSmallSubgroups_complex (m : ℕ) :
    ∃ U ∈ nhds (1 : Matrix (Fin m) (Fin m) ℂ),
      ∀ (X : Matrix (Fin m) (Fin m) ℂ), (∀ k : ℕ, X ^ k ∈ U) → X = 1 := by
  haveI : NormedAlgebra ℚ (Matrix (Fin m) (Fin m) ℂ) :=
    NormedAlgebra.restrictScalars ℚ ℂ _
  have hexp : HasStrictFDerivAt NormedSpace.exp
      (ContinuousLinearEquiv.refl ℂ (Matrix (Fin m) (Fin m) ℂ) :
        Matrix (Fin m) (Fin m) ℂ →L[ℂ] Matrix (Fin m) (Fin m) ℂ)
      (0 : Matrix (Fin m) (Fin m) ℂ) := by
    convert @hasStrictFDerivAt_exp_zero ℂ (Matrix (Fin m) (Fin m) ℂ) _ _ _ _ <;> rfl
  let e := hexp.toOpenPartialHomeomorph NormedSpace.exp
  have h0_src : (0 : Matrix (Fin m) (Fin m) ℂ) ∈ e.source :=
    hexp.mem_toOpenPartialHomeomorph_source
  obtain ⟨r, hr_pos, hr_sub⟩ : ∃ r > 0, Metric.ball 0 r ⊆ e.source := by
    rcases Metric.isOpen_iff.mp e.open_source 0 h0_src with ⟨r, hr, hr_sub⟩
    exact ⟨r, hr, hr_sub⟩
  set halfr := r / 2 with halfr_def
  have halfr_pos : 0 < halfr := by positivity
  have ball_sub : Metric.ball 0 halfr ⊆ e.source := by
    intro x hx; apply hr_sub; rw [Metric.mem_ball] at hx ⊢; linarith
  set U := e '' (Metric.ball (0 : Matrix (Fin m) (Fin m) ℂ) halfr)
  have hU_open : IsOpen U :=
    e.isOpen_image_of_subset_source Metric.isOpen_ball ball_sub
  have h1_U : (1 : Matrix (Fin m) (Fin m) ℂ) ∈ U :=
    ⟨0, Metric.mem_ball_self halfr_pos,
      hexp.toOpenPartialHomeomorph_coe ▸ NormedSpace.exp_zero⟩
  refine ⟨U, hU_open.mem_nhds h1_U, ?_⟩
  intro X hX_pow
  obtain ⟨Y, hY_ball, hY_eq⟩ : ∃ Y ∈ Metric.ball (0 : Matrix (Fin m) (Fin m) ℂ) halfr,
      e Y = X := by
    obtain ⟨Y, hY, hYe⟩ := hX_pow 1; rw [pow_one] at hYe; exact ⟨Y, hY, hYe⟩
  have hY_src : Y ∈ e.source := ball_sub hY_ball
  have hY_exp : NormedSpace.exp Y = X := by
    rwa [← hexp.toOpenPartialHomeomorph_coe]
  suffices hsmall : ∀ k : ℕ, k • Y ∈ Metric.ball (0 : Matrix (Fin m) (Fin m) ℂ) halfr by
    by_contra hY_ne; push_neg at hY_ne
    have hY_norm_pos : 0 < ‖Y‖ := norm_pos_iff.mpr (fun h => by
      apply hY_ne; rw [← hY_exp, h, NormedSpace.exp_zero])
    obtain ⟨k, hk⟩ := exists_nat_gt (halfr / ‖Y‖)
    have hk_bound : halfr < k * ‖Y‖ := by rwa [div_lt_iff₀ hY_norm_pos] at hk
    have := Metric.mem_ball.mp (hsmall k)
    simp only [dist_zero_right] at this
    rw [RCLike.norm_nsmul (K := ℂ), nsmul_eq_mul] at this
    linarith
  intro k; induction k with
  | zero =>
    simp only [zero_smul]
    exact Metric.mem_ball.mpr (by simp [halfr_pos])
  | succ k ih =>
    obtain ⟨Z, hZ_ball, hZ_eq⟩ := hX_pow (k + 1)
    have hpow_exp : X ^ (k + 1) = NormedSpace.exp ((k + 1) • Y) := by
      rw [← hY_exp, ← NormedSpace.exp_nsmul]
    have hk_norm : (k : ℝ) * ‖Y‖ < halfr := by
      have h1 := Metric.mem_ball.mp ih
      rwa [dist_zero_right, RCLike.norm_nsmul (K := ℂ), nsmul_eq_mul] at h1
    have hY_norm : ‖Y‖ < halfr := by
      rwa [Metric.mem_ball, dist_zero_right] at hY_ball
    have hsucc_src : (k + 1) • Y ∈ e.source := by
      apply hr_sub; rw [Metric.mem_ball, dist_zero_right]
      rw [RCLike.norm_nsmul (K := ℂ), nsmul_eq_mul, Nat.cast_succ, add_mul, one_mul]
      linarith
    have hZ_src : Z ∈ e.source := ball_sub hZ_ball
    have heq : e Z = e ((k + 1) • Y) := by
      rw [hZ_eq, hpow_exp, hexp.toOpenPartialHomeomorph_coe]
    rw [← e.injOn hZ_src hsucc_src heq]; exact hZ_ball

end MatrixNSS

/-!
### Simplicity of the classical groups
-/

/-- SU(n) is a topological group: matrix multiplication and conjugate transpose
    inversion are continuous in the subspace topology. -/
instance instIsTopologicalGroupSU (n : ℕ) : IsTopologicalGroup (SpecialUnitaryGroup n) where
  continuous_mul := by
    apply Continuous.subtype_mk
    exact continuous_subtype_val.fst'.matrix_mul continuous_subtype_val.snd'
  continuous_inv := by
    apply Continuous.subtype_mk
    exact continuous_subtype_val.matrix_conjTranspose

/-- `SU(n)` has no small subgroups: there is a neighborhood `U ∈ nhds 1` containing no
    nontrivial subgroup, obtained by pulling back `matrix_noSmallSubgroups_complex n`. -/
private lemma su_noSmallSubgroups (n : ℕ) :
    ∃ U ∈ @nhds (SpecialUnitaryGroup n) _ 1,
      ∀ H : Subgroup (SpecialUnitaryGroup n), (H : Set (SpecialUnitaryGroup n)) ⊆ U → H = ⊥ := by
  obtain ⟨U_mat, hU_nhds, hU_triv⟩ := matrix_noSmallSubgroups_complex n
  refine ⟨Subtype.val ⁻¹' U_mat,
    continuous_subtype_val.continuousAt.preimage_mem_nhds (by
      convert hU_nhds using 1), ?_⟩
  intro H hH_sub
  ext g
  simp only [Subgroup.mem_bot]
  constructor
  · intro hg_mem
    have hval_pow : ∀ k : ℕ, (g ^ k).val = g.val ^ k := by
      intro k; induction k with
      | zero => rfl
      | succ k ih => rw [pow_succ, pow_succ]; exact congr_arg (· * g.val) ih
    have hpow : ∀ k : ℕ, g.val ^ k ∈ U_mat := by
      intro k
      have hk_sub := hH_sub (H.pow_mem hg_mem k)
      change (g ^ k).val ∈ U_mat at hk_sub
      rw [hval_pow] at hk_sub
      exact hk_sub
    exact Subtype.ext (hU_triv g.val hpow)
  · intro h; rw [h]; exact H.one_mem

/-- SU(n) is a compact simple Lie group for n >= 2. -/
-- The explicit bound is supplied by callers; it is not synthesizable as an instance.
def instCompactSimpleLieGroupSU (n : ℕ) (hn : 2 ≤ n) :
    CompactSimpleLieGroup (SpecialUnitaryGroup n) where
  topGroup := instIsTopologicalGroupSU n
  compact := inferInstance
  connected := SpecialUnitaryGroup.connected n (by omega)
  t2 := instT2SpaceSubtype
  non_abelian := su_non_abelian n hn
  simple := by
    intro N hN_normal hN_closed hN_conn
    -- Case split: n = 2 or n ≥ 3
    rcases eq_or_lt_of_le hn with h2 | h3
    · -- n = 2: use su2_simple (via double cover to SO(3))
      subst h2
      exact su2_simple N hN_normal hN_closed hN_conn
    · -- n ≥ 3: use sun_simple
      exact sun_simple n h3 N hN_normal hN_closed hN_conn
  noSmallSubgroups := su_noSmallSubgroups n

/-- SO(n) simplicity for n ≥ 5, with the original session-236 statement
preserved. Retired on 2026-10-18 by the explicit SO(3) reduction: moved-line
commutators in odd dimension, vector stabilizers in even dimension, subspace
conjugacy, and Cartan–Dieudonné reflection-pair generation. Connectedness removes
the finite scalar center; closedness remains in the historical interface.
The independent three-dimensional proof above supplies the only base case. -/
private theorem son_simple_axiom (n : ℕ) (_hn : 5 ≤ n) :
    ∀ (N : Subgroup (SpecialOrthogonalGroup n)), N.Normal →
      IsClosed (N : Set (SpecialOrthogonalGroup n)) →
      ConnectedSpace N → N = ⊥ ∨ N = ⊤ := by
  intro N hN _hclosed hconnected
  letI : N.Normal := hN
  letI : ConnectedSpace N := hconnected
  exact SpecialOrthogonalNormal.connected_normal_eq_bot_or_top
    so3_no_proper_normal_subgroup _hn N

/-- The stronger abstract subgroup conclusion behind SO(n) simplicity:
every normal subgroup, including nonclosed ones, is central or the whole group. -/
theorem so_normal_le_center_or_eq_top {n : ℕ} (hn : 5 ≤ n)
    (N : Subgroup (SpecialOrthogonalGroup n)) [N.Normal] :
    N ≤ Subgroup.center (SpecialOrthogonalGroup n) ∨ N = ⊤ :=
  SpecialOrthogonalNormal.normal_le_center_or_eq_top so3_no_proper_normal_subgroup hn N

/-- SO(n) simplicity for n ≥ 5, now supplied by the checked theorem above.
The s649 historical review correctly identified the former axiom-discharge body;
the 2026-10-18 construction replaces that debt without changing the interface. -/
private lemma son_simple (n : ℕ) (hn : 5 ≤ n) :
    ∀ (N : Subgroup (SpecialOrthogonalGroup n)), N.Normal →
      IsClosed (N : Set (SpecialOrthogonalGroup n)) →
      ConnectedSpace N → N = ⊥ ∨ N = ⊤ :=
  son_simple_axiom n hn

/-- SO(n) is a topological group: matrix multiplication and transpose
    inversion are continuous in the subspace topology. -/
instance instIsTopologicalGroupSO (n : ℕ) : IsTopologicalGroup (SpecialOrthogonalGroup n) where
  continuous_mul := by
    apply Continuous.subtype_mk
    exact continuous_subtype_val.fst'.matrix_mul continuous_subtype_val.snd'
  continuous_inv := by
    apply Continuous.subtype_mk
    exact continuous_subtype_val.matrix_transpose

/-- `SO(n)` has no small subgroups: there is a neighborhood `U ∈ nhds 1` containing no
    nontrivial subgroup, obtained by pulling back `matrix_noSmallSubgroups_real n`. -/
private lemma so_noSmallSubgroups (n : ℕ) :
    ∃ U ∈ @nhds (SpecialOrthogonalGroup n) _ 1,
      ∀ H : Subgroup (SpecialOrthogonalGroup n),
        (H : Set (SpecialOrthogonalGroup n)) ⊆ U → H = ⊥ := by
  obtain ⟨U_mat, hU_nhds, hU_triv⟩ := matrix_noSmallSubgroups_real n
  refine ⟨Subtype.val ⁻¹' U_mat,
    continuous_subtype_val.continuousAt.preimage_mem_nhds (by
      convert hU_nhds using 1), ?_⟩
  intro H hH_sub
  ext g
  simp only [Subgroup.mem_bot]
  constructor
  · intro hg_mem
    have hval_pow : ∀ k : ℕ, (g ^ k).val = g.val ^ k := by
      intro k; induction k with
      | zero => rfl
      | succ k ih => rw [pow_succ, pow_succ]; exact congr_arg (· * g.val) ih
    have hpow : ∀ k : ℕ, g.val ^ k ∈ U_mat := by
      intro k
      have hk_sub := hH_sub (H.pow_mem hg_mem k)
      change (g ^ k).val ∈ U_mat at hk_sub
      rw [hval_pow] at hk_sub
      exact hk_sub
    exact Subtype.ext (hU_triv g.val hpow)
  · intro h; rw [h]; exact H.one_mem

/-- SO(n) is a compact simple Lie group for n >= 3 (and n /= 4). -/
-- The explicit bounds are supplied by callers; they are not synthesizable as an instance.
def SOSimple (n : ℕ) (hn : 3 ≤ n) (h4 : n ≠ 4) :
    CompactSimpleLieGroup (SpecialOrthogonalGroup n) where
  topGroup := instIsTopologicalGroupSO n
  compact := inferInstance
  t2 := instT2SpaceSubtype
  connected := so_connected n (by omega)
  non_abelian := so_non_abelian n hn
  simple := by
    intro N hN_normal hN_closed hN_conn
    -- Case split: n = 3, or n ≥ 5 (n = 4 excluded by hypothesis h4)
    rcases eq_or_lt_of_le hn with h3 | h4plus
    · -- n = 3: use so3_no_proper_normal_subgroup (fully proved!)
      subst h3
      -- so3_no_proper_normal_subgroup gives: N.Normal → N ≠ ⊥ → N = ⊤
      -- (doesn't even need ConnectedSpace N — SO(3) simplicity is absolute)
      by_cases hbot : N = ⊥
      · exact Or.inl hbot
      · exact Or.inr (so3_no_proper_normal_subgroup N hN_normal hbot)
    · -- n ≥ 5 (since n ≥ 4 and n ≠ 4): use son_simple
      have h5 : 5 ≤ n := by omega
      exact son_simple n h5 N hN_normal hN_closed hN_conn
  noSmallSubgroups := so_noSmallSubgroups n

/-- Odd-dimensional concrete control for the general SO(n) construction. -/
theorem SO5_is_compact_simple : CompactSimpleLieGroup (SpecialOrthogonalGroup 5) :=
  SOSimple 5 (by omega) (by decide)

/-- Even-dimensional concrete control for the general SO(n) construction. -/
theorem SO6_is_compact_simple : CompactSimpleLieGroup (SpecialOrthogonalGroup 6) :=
  SOSimple 6 (by omega) (by decide)

/-!
### The exceptional groups
-/

/-- The exceptional group G₂, constructed as all real linear automorphisms of
    the Cayley–Dickson octonion algebra. Its compact-simple structure is
    constructed from these concrete automorphisms below. -/
def G₂ : Type := Octonion.Aut

/-- The canonical subspace topology from invertible continuous endomorphisms
    of the eight-dimensional real octonion space. -/
@[implicit_reducible] def instTopologicalSpaceG₂ : TopologicalSpace G₂ :=
  inferInstanceAs (TopologicalSpace Octonion.Aut)

attribute [instance] instTopologicalSpaceG₂

/-- Group operations are composition and inversion of octonion automorphisms. -/
@[implicit_reducible] def instGroupG₂ : Group G₂ := inferInstanceAs (Group Octonion.Aut)

attribute [instance] instGroupG₂

/-- G₂ is compact simple by the concrete octonion automorphism construction:
    norm preservation gives compactness, explicit quaternion families give
    connectedness and simplicity, and the operator topology gives NSS. -/
theorem instCompactSimpleLieGroupG₂ : CompactSimpleLieGroup G₂ where
  topGroup := Octonion.instIsTopologicalGroupAut
  compact := Octonion.instCompactSpaceAut
  connected := Octonion.aut_connected
  t2 := Octonion.instT2SpaceAut
  non_abelian := Octonion.not_commutative
  simple := fun N hN _ hconn => @Octonion.normal_connected_eq_bot_or_top N hN hconn
  noSmallSubgroups := Octonion.noSmallSubgroups

attribute [instance] instCompactSimpleLieGroupG₂

/-- G₂ is Hausdorff by its concrete endomorphism topology. -/
instance instT2SpaceG₂ : T2Space G₂ := Octonion.instT2SpaceAut

/-- Composition and inversion are continuous in the concrete G₂ topology. -/
instance instIsTopologicalGroupG₂ : IsTopologicalGroup G₂ :=
  Octonion.instIsTopologicalGroupAut

/-- A concrete nonidentity G₂ automorphism. -/
theorem G₂_nontrivial : ∃ g : G₂, g ≠ 1 :=
  ⟨Octonion.gradingAut, Octonion.gradingAut_ne_one⟩

#check @instCompactSimpleLieGroupG₂
example : CompactSimpleLieGroup G₂ := inferInstance

/-- The exceptional Lie group E₈, constructed as the connected identity
    component of the automorphism group of the 248-dimensional compact real
    E₈ Lie algebra (`E8GeckCompactSimple.Carrier`). -/
def E₈ : Type := E8GeckCompactSimple.Carrier
-- Construction route: Mathlib's Geck construction for `CartanMatrix.E₈`
-- (`E8GeckConstruction`, `E8GeckCompactSimple`); the earlier gemini-suggest
-- Serre-construction route was not used. G₂ is `Octonion.Aut`.

/-- The canonical subspace topology on E₈ inherited from continuous linear
    equivalences of the compact real E₈ Lie algebra. -/
@[implicit_reducible] def instTopologicalSpaceE₈ : TopologicalSpace E₈ :=
  inferInstanceAs (TopologicalSpace E8GeckCompactSimple.Carrier)

attribute [instance] instTopologicalSpaceE₈

/-- Group operations on E₈ are composition and inversion of Lie algebra
    automorphisms in the connected identity component. -/
@[implicit_reducible] def instGroupE₈ : Group E₈ :=
  inferInstanceAs (Group E8GeckCompactSimple.Carrier)

attribute [instance] instGroupE₈

/-- E₈ is compact simple by the concrete Geck compact-form automorphism
    construction (`E8GeckCompactSimple.compactSimple`): Killing-norm
    preservation gives compactness, the connected identity component gives
    connectedness, Lie-ideal invariance of the simple compact algebra plus the
    local slice gives the normal-subgroup dichotomy, and the faithful ambient
    operator homomorphism gives NSS. -/
theorem instCompactSimpleLieGroupE₈ : CompactSimpleLieGroup E₈ :=
  E8GeckCompactSimple.compactSimple

attribute [instance] instCompactSimpleLieGroupE₈

/-- E₈ is Hausdorff. Until session 919 this was its own axiom, declared before
    `instCompactSimpleLieGroupE₈`; the s919 axiom sweep projected the `t2`
    field, which now rests on the pure-kernel `identityAutT2` proof. -/
instance instT2SpaceE₈ : T2Space E₈ := instCompactSimpleLieGroupE₈.t2

/-- Composition and inversion are continuous in the concrete E₈ topology. -/
instance instIsTopologicalGroupE₈ : IsTopologicalGroup E₈ :=
  E8GeckCompactExponential.identityAutTopologicalGroup

/-- E₈ has a nonidentity element; this follows (non-constructively) from non-abelianness. -/
theorem E₈_nontrivial : ∃ g : E₈, g ≠ 1 := by
  by_contra! hall
  apply instCompactSimpleLieGroupE₈.non_abelian
  intro g h
  rw [hall g, hall h]

#check @E₈
#check @instTopologicalSpaceE₈
#check @instGroupE₈
#check @instCompactSimpleLieGroupE₈
#check @instIsTopologicalGroupE₈
#check @E₈_nontrivial
example : CompactSimpleLieGroup E₈ := inferInstance

/-- For the Yang-Mills mass gap problem: `SU(2)` is a compact simple Lie group,
    proved 100% pure-kernel directly via `su2_simple` (the `SU(2) → SO(3)` double
    cover) and `su_noSmallSubgroups 2`. This direct construction remains independent
    of the general-dimensional coordinate-block proof. -/
theorem SU2_is_compact_simple : CompactSimpleLieGroup (SpecialUnitaryGroup 2) where
  topGroup := instIsTopologicalGroupSU 2
  compact := inferInstance
  connected := SpecialUnitaryGroup.connected 2 (by omega)
  t2 := instT2SpaceSubtype
  non_abelian := su_non_abelian 2 (by omega)
  simple := fun N hN hcl hconn => su2_simple N hN hcl hconn
  noSmallSubgroups := su_noSmallSubgroups 2

#check @SU2_is_compact_simple

/-- `SO(3)` is a compact simple Lie group, proved 100% pure-kernel directly via
    `so3_no_proper_normal_subgroup`, `so_connected 3`, and `so_noSmallSubgroups 3`,
    avoiding the `n ≥ 5` branch of `SOSimple` so `son_simple_axiom` does not enter its
    axiom closure. -/
theorem SO3_is_compact_simple : CompactSimpleLieGroup (SpecialOrthogonalGroup 3) where
  topGroup := instIsTopologicalGroupSO 3
  compact := inferInstance
  t2 := instT2SpaceSubtype
  connected := so_connected 3 (by omega)
  non_abelian := so_non_abelian 3 (by omega)
  simple := fun N hN _ _ => by
    by_cases hbot : N = ⊥
    · exact Or.inl hbot
    · exact Or.inr (so3_no_proper_normal_subgroup N hN hbot)
  noSmallSubgroups := so_noSmallSubgroups 3

#check @SO3_is_compact_simple

theorem SU3_is_compact_simple : CompactSimpleLieGroup (SpecialUnitaryGroup 3) :=
  instCompactSimpleLieGroupSU 3 (by omega)

end PhysProof

end

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry so_joined_all
assert_no_sorry E₈
assert_no_sorry so3_no_proper_normal_subgroup
assert_no_sorry so3_pi_rotations_cover_all_traces
assert_no_sorry so3_trace_givens12
assert_no_sorry so3_pi_rotations_conjugate
assert_no_sorry so3_conjugate_to_givens12
assert_no_sorry so3_iterate_to_pi_rotation
-- Session 647 restored the no-sorry guards; session 977 gave pure-kernel
-- proofs of PSU(2), SU(2), and SO(3) simplicity. The coordinate SU(2) argument
-- now retires psu_simple_axiom in every dimension, so the general SU(n) instance
-- and SU(3) specialization also have strict standard-axiom guards. The subsequent
-- reflection/stabilizer construction also retires son_simple_axiom, so the
-- general SO(n) instance and odd/even concrete cases have the same strict guards.
assert_no_sorry SU2_is_compact_simple
assert_no_sorry SO3_is_compact_simple
assert_no_sorry SU3_is_compact_simple
assert_no_sorry sun_simple
assert_no_sorry sun_center_finite
assert_no_sorry psu_simple
assert_no_sorry son_simple
assert_pure_kernel normal_subgroup_ncard_two_le_center
assert_pure_kernel so3_center_eq_bot
assert_pure_kernel su2_center_ncard
assert_pure_kernel su2_center_ne_bot_and_ne_top
assert_pure_kernel su2_normal_above_center_dichotomy
assert_pure_kernel psu2_simple
assert_pure_kernel psu2_normal_ne_bot_eq_top
assert_pure_kernel psu2_non_abelian
assert_pure_kernel psu2_center_eq_bot
assert_pure_kernel sun_simple
assert_pure_kernel instCompactSimpleLieGroupSU
assert_pure_kernel SU3_is_compact_simple
assert_pure_kernel SU2_is_compact_simple
assert_pure_kernel SO3_is_compact_simple
assert_pure_kernel son_simple_axiom
assert_pure_kernel son_simple
assert_pure_kernel so_normal_le_center_or_eq_top
assert_pure_kernel SOSimple
assert_pure_kernel SO5_is_compact_simple
assert_pure_kernel SO6_is_compact_simple
assert_pure_kernel G₂
assert_pure_kernel instTopologicalSpaceG₂
assert_pure_kernel instGroupG₂
assert_pure_kernel instCompactSimpleLieGroupG₂
assert_not_axiom instCompactSimpleLieGroupG₂ uses instCompactSimpleLieGroupG₂
#print axioms instCompactSimpleLieGroupG₂
assert_pure_kernel instT2SpaceG₂
assert_pure_kernel instIsTopologicalGroupG₂
assert_pure_kernel G₂_nontrivial
assert_pure_kernel E₈
assert_pure_kernel instTopologicalSpaceE₈
assert_pure_kernel instGroupE₈
assert_pure_kernel instCompactSimpleLieGroupE₈
assert_not_axiom instCompactSimpleLieGroupE₈ uses instCompactSimpleLieGroupE₈
#print axioms E₈
#print axioms instTopologicalSpaceE₈
#print axioms instGroupE₈
#print axioms instCompactSimpleLieGroupE₈
assert_pure_kernel instT2SpaceE₈
assert_pure_kernel instIsTopologicalGroupE₈
assert_pure_kernel E₈_nontrivial
#print axioms instT2SpaceE₈
#print axioms instIsTopologicalGroupE₈
#print axioms E₈_nontrivial
end PhysProof
-- ============================================================
