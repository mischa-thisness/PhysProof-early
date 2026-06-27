/- @dashboard
id: special_orthogonal
label: Special Orthogonal Groups
phase: 2
difficulty: medium
blocks: compact_simple
blockedBy: matrix_lie
desc: SO(n) as a matrix Lie group with the SU(2) to SO(3) double cover
relevance: SO(3) = SU(2)/Z_2 describes spatial rotations. The double cover SU(2) -> SO(3) is fundamental for spin in quantum mechanics.
diffRationale: Builds on SU(n) infrastructure from MatrixLieGroup.lean. The SU(2)->SO(3) double cover requires explicit construction via the adjoint representation.
ref: Hall, Lie Groups, Lie Algebras, and Representations, Ch. 1-3
url: https://en.wikipedia.org/wiki/Special_orthogonal_group
links:
  - Wikipedia: Special orthogonal group | https://en.wikipedia.org/wiki/Special_orthogonal_group | wikipedia
  - Hall, Lie Groups, Lie Algebras, and Representations | https://doi.org/10.1007/978-3-319-13467-3 | textbook
  - Hall 2003: An Elementary Introduction to Groups and Representations | https://arxiv.org/abs/math-ph/0005032 | paper
  - Pfeifer 2002: Quantum spin coverings and statistics | https://arxiv.org/abs/math/0208088 | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-17
---
# Special Orthogonal Groups: SO(n) and the SU(2) -> SO(3) double cover

This file defines SO(n) and proves the SU(2) double cover of SO(3).
See `PhysProof.Algebra.LieGroup.MatrixLieGroup` for SU(n) and helpers.
-/

/- NARRATIVE
The special orthogonal group SO(n) consists of n x n real orthogonal matrices with
determinant 1, representing rotations in n-dimensional Euclidean space. This file
defines SO(n) as a matrix subgroup and constructs the SU(2) -> SO(3) double cover
via the adjoint representation, which is the mathematical origin of spin in quantum
mechanics. The double cover means SO(3) has fundamental group Z/2, so half-integer
spin representations exist only for SU(2), not SO(3) -- explaining why fermions
(spin-1/2 particles) require a full 4pi rotation to return to their original state.
This infrastructure feeds into the CompactSimpleLieGroup classification needed for
the Yang-Mills mass gap theorem.
-/

/- PLAIN
Think of every way you can spin a globe about an axis so it still looks like the same globe in the same spot — no stretching, no flipping it inside out, just turning, with the poles staying fixed and the equator sweeping around. This file writes down, in a form a computer can check line by line, the complete rulebook for those **rotations** in any number of dimensions, and confirms the rulebook has no missing pages.
confidence: 80
breaks: Shows only a 3D globe-spin: the general-n dimensions and the SU(2) to SO(3) double cover (the file's main proof, and the origin of spin) are not depicted.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="40" y1="18" x2="40" y2="66" stroke="var(--text2)"/>
  <circle cx="40" cy="42" r="18" stroke="var(--green)" stroke-width="2.2"/>
  <path d="M22 42 A 18 6 0 0 0 58 42" stroke="var(--text2)" stroke-dasharray="3 3"/>
  <path d="M40 24 A 6 18 0 0 1 40 60" stroke="var(--text2)"/>
  <path d="M22 42 A 18 6 0 0 1 58 42" stroke="var(--green)" stroke-width="2.2"/>
  <polyline points="54 45 58 42 55 38" stroke="var(--green)" stroke-width="2.2"/>
  <circle cx="40" cy="24" r="2" fill="var(--green)" stroke="var(--green)"/>
</svg>
-/

/- REFERENCES
PAPER: Hall, Lie Groups, Lie Algebras, and Representations, Ch. 1-3
  url: https://doi.org/10.1007/978-3-319-13467-3
  doi: 10.1007/978-3-319-13467-3
  cited_by: 3200
  "Construction of SO(n) as matrix Lie group, SU(2)->SO(3) double cover via adjoint map"

PAPER: Brocker & tom Dieck, Representations of Compact Lie Groups, Ch. I
  url: https://doi.org/10.1007/978-3-662-12918-0
  doi: 10.1007/978-3-662-12918-0
  cited_by: 2100
  "Compact group structure of SO(n), maximal torus, Weyl group"
-/

import PhysProof.Algebra.LieGroup.MatrixLieGroup
import Mathlib.Util.AssertNoSorry

noncomputable section

namespace PhysProof

/-!
### Special orthogonal group SO(n)
-/

/-- The special orthogonal group SO(n).

    SO(n) = {A ∈ Mₙ(ℝ) | AᵀA = 1, det A = 1}

    As a smooth manifold, SO(n) has dimension n(n-1)/2.
    Special cases:
    - SO(2) ≅ S¹ = U(1) (circle group, rotations in a plane)
    - SO(3) ≅ SU(2)/ℤ₂ ≅ ℝP³ (rotations in 3D space)
    - SO(4) ≅ (SU(2) × SU(2)) / ℤ₂

    Note: Mathlib has `Matrix.specialOrthogonalGroup` -/
def SpecialOrthogonalGroup (n : ℕ) : Type :=
  { A : Matrix (Fin n) (Fin n) ℝ //
    A * Matrix.transpose A = 1 ∧ A.det = 1 }

-- SORRY STATUS: Check if Mathlib has this; if so, use an alias.
-- Mathlib has Matrix.SpecialOrthogonalGroup or similar.
-- DIFFICULTY: Easy.

namespace SpecialOrthogonalGroup

/-- SO(n) is a group under matrix multiplication -/
instance instGroup (n : ℕ) : Group (SpecialOrthogonalGroup n) where
  mul A B := ⟨A.val * B.val, by
    constructor
    · rw [Matrix.transpose_mul, Matrix.mul_assoc,
        ← Matrix.mul_assoc B.val, B.prop.1, Matrix.one_mul, A.prop.1]
    · simp [Matrix.det_mul, A.prop.2, B.prop.2]
    ⟩
  one := ⟨1, by
    constructor
    · simp [Matrix.transpose_one]
    · simp
    ⟩
  inv A := ⟨Matrix.transpose A.val, by
    constructor
    · rw [Matrix.transpose_transpose]; exact mul_eq_one_comm.mp A.prop.1
    · rw [Matrix.det_transpose]; exact A.prop.2
    ⟩
  mul_assoc := by
    intro ⟨A, _⟩ ⟨B, _⟩ ⟨C, _⟩
    apply Subtype.ext
    change A * B * C = A * (B * C)
    exact Matrix.mul_assoc A B C
  one_mul := by
    intro ⟨A, _⟩
    apply Subtype.ext
    change 1 * A = A
    exact Matrix.one_mul A
  mul_one := by
    intro ⟨A, _⟩
    apply Subtype.ext
    change A * 1 = A
    exact Matrix.mul_one A
  inv_mul_cancel := by
    intro ⟨A, hA⟩
    apply Subtype.ext
    change A.transpose * A = 1
    exact mul_eq_one_comm.mp hA.1

/-- SO(n) has a topology as a subspace of Mₙ(ℝ) -/
instance (n : ℕ) : TopologicalSpace (SpecialOrthogonalGroup n) :=
  instTopologicalSpaceSubtype

/-- SO(n) is compact (closed and bounded subset of Mₙ(ℝ)).
    Same strategy as SU(n): orthogonal matrices have entries bounded by 1,
    so SO(n) ⊆ (closedBall 0 1).matrix which is compact. SO(n) is closed
    as a preimage of {(1,1)} under continuous maps. -/
instance (n : ℕ) : CompactSpace (SpecialOrthogonalGroup n) := by
  -- The underlying set in the matrix space
  let S : Set (Matrix (Fin n) (Fin n) ℝ) :=
    {A | A * Matrix.transpose A = 1 ∧ A.det = 1}
  -- Step 1: S is closed
  have hS_closed : IsClosed S := by
    have h1 : IsClosed {A : Matrix (Fin n) (Fin n) ℝ | A * Matrix.transpose A = 1} := by
      have : (fun A : Matrix (Fin n) (Fin n) ℝ => A * A.transpose) =
             (fun A => A * Matrix.conjTranspose A) := by
        ext A; rw [Matrix.conjTranspose_eq_transpose_of_trivial]
      rw [show {A : Matrix (Fin n) (Fin n) ℝ | A * Matrix.transpose A = 1} =
              {A : Matrix (Fin n) (Fin n) ℝ | A * Matrix.conjTranspose A = 1} from by
        ext A; simp [Matrix.conjTranspose_eq_transpose_of_trivial]]
      apply isClosed_singleton.preimage
      exact continuous_id.matrix_mul continuous_id.matrix_conjTranspose
    have h2 : IsClosed {A : Matrix (Fin n) (Fin n) ℝ | A.det = 1} :=
      isClosed_singleton.preimage continuous_id.matrix_det
    exact h1.inter h2
  -- Step 2: S ⊆ (closedBall 0 1).matrix (every entry of an orthogonal matrix has norm ≤ 1)
  have hS_sub : S ⊆ (Metric.closedBall (0 : ℝ) 1).matrix := by
    intro A ⟨hO, _⟩ i j
    simp only [Metric.mem_closedBall, dist_zero_right]
    have hA_unitary : A ∈ Matrix.unitaryGroup (Fin n) ℝ := by
      rw [Matrix.mem_unitaryGroup_iff]
      rwa [show star A = A.conjTranspose from rfl,
           Matrix.conjTranspose_eq_transpose_of_trivial]
    exact entry_norm_bound_of_unitary hA_unitary i j
  -- Step 3: (closedBall 0 1).matrix is compact (compact entries → compact matrices)
  have hball_compact : IsCompact (Metric.closedBall (0 : ℝ) 1) := isCompact_closedBall 0 1
  have hmatrix_compact : IsCompact ((Metric.closedBall (0 : ℝ) 1).matrix :
      Set (Matrix (Fin n) (Fin n) ℝ)) := hball_compact.matrix
  -- Step 4: closed subset of compact is compact
  have hS_compact : IsCompact S :=
    hmatrix_compact.of_isClosed_subset hS_closed hS_sub
  -- Step 5: convert IsCompact to CompactSpace on the subtype
  exact isCompact_iff_compactSpace.mp hS_compact

/-- The Lie algebra of SO(n): skew-symmetric matrices
    𝔰𝔬(n) = {X ∈ Mₙ(ℝ) | Xᵀ = -X}
    This has dimension n(n-1)/2. -/
def LieAlg (n : ℕ) : Type :=
  { X : Matrix (Fin n) (Fin n) ℝ // Matrix.transpose X = -X }

/-- The Lie algebra 𝔰𝔬(n) has real dimension n(n-1)/2.

    The space of n×n real skew-symmetric matrices has dimension n(n-1)/2:
    the upper-triangular entries are free and the lower-triangular entries
    are determined by Xᵀ = -X, with zeros on the diagonal. -/
theorem liealgebra_dim' (n : ℕ) :
    -- 𝔰𝔬(n) as an ℝ-submodule of Mₙ(ℝ) has dimension n(n-1)/2.
    let soN : Submodule ℝ (Matrix (Fin n) (Fin n) ℝ) :=
      { carrier := { X | Matrix.transpose X = -X }
        zero_mem' := by simp [Matrix.transpose_zero]
        add_mem' := by
          intro a b ha hb
          show (a + b).transpose = -(a + b)
          rw [Matrix.transpose_add, ha, hb, neg_add]
        smul_mem' := by
          intro r X hX
          show (r • X).transpose = -(r • X)
          rw [Matrix.transpose_smul, hX, smul_neg] }
    Module.finrank ℝ soN = n * (n - 1) / 2 := by
  intro soN
  have hsoN : ∀ X : Matrix (Fin n) (Fin n) ℝ, X ∈ soN ↔ Matrix.transpose X = -X :=
    fun X => Iff.rfl
  rw [LinearEquiv.finrank_eq (soLinearEquiv' n soN hsoN), Module.finrank_pi_fintype]
  simp only [Module.finrank_self, Finset.sum_const, smul_eq_mul, mul_one, Finset.card_univ]
  exact card_strictUpperTri n

/-! ### SU(2) → SO(3) double cover construction

The adjoint action of SU(2) on its Lie algebra su(2) ≅ ℝ³ defines a surjective
group homomorphism ρ : SU(2) → SO(3) with kernel {±I}.

**Construction:**
For U ∈ SU(2), the adjoint action Ad(U)(X) = UXU† maps su(2) to itself.
Using the basis {T₁, T₂, T₃} of su(2), we extract 3 real coordinates from
each skew-Hermitian traceless 2×2 matrix:
  c₁ = -2·Im(X₀₁), c₂ = -2·Re(X₀₁), c₃ = -2·Im(X₀₀)
The map U ↦ (coordinate matrix of Ad(U) in this basis) gives ρ : SU(2) → SO(3).

**Key properties:**
- ρ preserves the inner product ⟨X,Y⟩ = -2Re(Tr(XY)) on su(2) ≅ ℝ³
- ρ(I) = I₃ (identity acts trivially)
- ρ(UV) = ρ(U)ρ(V) (homomorphism from associativity of matrix multiplication)
- ker(ρ) = Z(SU(2)) = {+I, -I} (center of SU(2))
- ρ is surjective (by dimension count: SU(2) connected, dim=3 = dim SO(3)) -/

/-- The adjoint action Ad(U)(X) = UXU† on 2×2 complex matrices. -/
private def adjointAction2 (U : SpecialUnitaryGroup 2)
    (X : Matrix (Fin 2) (Fin 2) ℂ) : Matrix (Fin 2) (Fin 2) ℂ :=
  U.val * X * (Matrix.conjTranspose U.val)

/-- The adjoint action preserves skew-Hermitianness: if X† = -X then (UXU†)† = -(UXU†). -/
private lemma adjointAction2_skewHerm (U : SpecialUnitaryGroup 2)
    (X : Matrix (Fin 2) (Fin 2) ℂ) (hX : Matrix.conjTranspose X = -X) :
    Matrix.conjTranspose (adjointAction2 U X) = -(adjointAction2 U X) := by
  unfold adjointAction2
  rw [Matrix.conjTranspose_mul, Matrix.conjTranspose_mul,
      Matrix.conjTranspose_conjTranspose]
  -- (UXU†)† = U††X†U† = U(-X)U† = -(UXU†)
  rw [hX]
  simp [neg_mul, Matrix.mul_assoc]

/-- The adjoint action preserves trace: Tr(UXU†) = Tr(X). -/
private lemma adjointAction2_trace (U : SpecialUnitaryGroup 2)
    (X : Matrix (Fin 2) (Fin 2) ℂ) :
    (adjointAction2 U X).trace = X.trace := by
  unfold adjointAction2
  rw [Matrix.trace_mul_comm (U.val * X) (Matrix.conjTranspose U.val),
      ← Matrix.mul_assoc]
  -- Now have Tr(U† * U * X) and we need U† * U = 1
  have hU : Matrix.conjTranspose U.val * U.val = 1 := by
    have := U.prop.1  -- U * U† = 1
    exact mul_eq_one_comm.mp this
  rw [hU, Matrix.one_mul]

/-- Extract coordinates from a skew-Hermitian traceless 2×2 matrix in the T₁,T₂,T₃ basis.
    For X = c₁T₁ + c₂T₂ + c₃T₃, we have:
    - X₀₁ = (-ic₁ - c₂)/2, so c₁ = -2·Im(X₀₁), c₂ = -2·Re(X₀₁)
    - X₀₀ = -ic₃/2, so c₃ = -2·Im(X₀₀) -/
private def su2Coords (X : Matrix (Fin 2) (Fin 2) ℂ) : Fin 3 → ℝ :=
  ![-2 * (X 0 1).im, -2 * (X 0 1).re, -2 * (X 0 0).im]

/-- The 3×3 matrix of the adjoint action of U in the su(2) coordinate basis.
    Row i, column j = the i-th coordinate of Ad(U)(Tⱼ), where Tⱼ is realized
    as a standard basis vector in ℝ³ mapped back to su(2). -/
private def adjointMatrix (U : SpecialUnitaryGroup 2) : Matrix (Fin 3) (Fin 3) ℝ :=
  -- For each standard basis vector eⱼ of ℝ³, construct the corresponding
  -- su(2) element, apply Ad(U), and extract coordinates
  -- For each standard basis vector eⱼ of ℝ³, construct the corresponding
  -- su(2) element Tⱼ, apply Ad(U), and extract coordinates.
  -- The (i,j) entry is the i-th coordinate of Ad(U)(Tⱼ).
  Matrix.of (fun i j =>
    su2Coords (adjointAction2 U
      (![SpecialUnitaryGroup.SU2.T₁.val,
         SpecialUnitaryGroup.SU2.T₂.val,
         SpecialUnitaryGroup.SU2.T₃.val] j)) i)

/-- The adjoint action preserves the trace bilinear form:
    Tr(Ad(U)(X) * Ad(U)(Y)) = Tr(X * Y) for all X, Y.
    This is because Ad(U)(X) * Ad(U)(Y) = UXU† * UYU† = U(XY)U†,
    so Tr(U(XY)U†) = Tr(XY) by the cyclic property of trace. -/
private lemma adjointAction2_trace_prod (U : SpecialUnitaryGroup 2)
    (X Y : Matrix (Fin 2) (Fin 2) ℂ) :
    (adjointAction2 U X * adjointAction2 U Y).trace = (X * Y).trace := by
  unfold adjointAction2
  -- (U * X * U†) * (U * Y * U†) = U * X * (U† * U) * Y * U† = U * X * Y * U†
  have hU : Matrix.conjTranspose U.val * U.val = 1 :=
    mul_eq_one_comm.mp U.prop.1
  -- After unfold, goal: Tr(U*X*U† * (U*Y*U†)) = Tr(X*Y)
  -- First simplify the matrix product to U*(X*Y)*U†
  suffices h : U.val * X * (Matrix.conjTranspose U.val) *
    (U.val * Y * (Matrix.conjTranspose U.val)) =
    U.val * (X * Y) * (Matrix.conjTranspose U.val) by
    rw [h]; exact adjointAction2_trace U (X * Y)
  -- Matrix algebra: use associativity and U†U = I
  calc U.val * X * (Matrix.conjTranspose U.val) *
       (U.val * Y * (Matrix.conjTranspose U.val))
      = U.val * X * ((Matrix.conjTranspose U.val) * U.val) * Y *
        (Matrix.conjTranspose U.val) := by
        simp only [Matrix.mul_assoc]
    _ = U.val * X * Y * (Matrix.conjTranspose U.val) := by
        rw [hU, Matrix.mul_one]
    _ = U.val * (X * Y) * (Matrix.conjTranspose U.val) := by
        simp only [Matrix.mul_assoc]

/-- The coordinate inner product on su(2) equals -2 Re Tr(XY).
    For skew-Hermitian traceless X, Y ∈ su(2):
    ∑ᵢ su2Coords(X)ᵢ · su2Coords(Y)ᵢ = -2 Re(Tr(X * Y)).

    This is because X = Σ cᵢTᵢ, Y = Σ dⱼTⱼ, and the Pauli matrices
    satisfy Tr(TᵢTⱼ) = -(1/2)δᵢⱼ, giving
    Tr(XY) = Σᵢⱼ cᵢdⱼTr(TᵢTⱼ) = -(1/2)Σᵢ cᵢdᵢ. -/
private lemma su2Coords_inner_eq_trace
    (X Y : Matrix (Fin 2) (Fin 2) ℂ)
    (hXskew : Matrix.conjTranspose X = -X) (hXtr : X.trace = 0)
    (hYskew : Matrix.conjTranspose Y = -Y) (hYtr : Y.trace = 0) :
    ∑ i : Fin 3, su2Coords X i * su2Coords Y i = -2 * (X * Y).trace.re := by
  -- Extract structure of skew-Hermitian traceless matrices
  have hXre00 : (X 0 0).re = 0 := skewHerm_diag_re hXskew 0
  have hYre00 : (Y 0 0).re = 0 := skewHerm_diag_re hYskew 0
  have hX10_re : (X 1 0).re = -(X 0 1).re := by
    have h := skewHerm_entry_conj hXskew 0 1
    have := congr_arg Complex.re h
    simp [Complex.conj_re] at this; linarith
  have hX10_im : (X 1 0).im = (X 0 1).im := by
    have h := skewHerm_entry_conj hXskew 0 1
    have := congr_arg Complex.im h
    simp [Complex.conj_im] at this; linarith
  have hY10_re : (Y 1 0).re = -(Y 0 1).re := by
    have h := skewHerm_entry_conj hYskew 0 1
    have := congr_arg Complex.re h
    simp [Complex.conj_re] at this; linarith
  have hY10_im : (Y 1 0).im = (Y 0 1).im := by
    have h := skewHerm_entry_conj hYskew 0 1
    have := congr_arg Complex.im h
    simp [Complex.conj_im] at this; linarith
  have hX11_re : (X 1 1).re = 0 := skewHerm_diag_re hXskew 1
  have hY11_re : (Y 1 1).re = 0 := skewHerm_diag_re hYskew 1
  have hX11_im : (X 1 1).im = -(X 0 0).im := by
    have h : X 0 0 + X 1 1 = 0 := by
      have := hXtr; simp [Matrix.trace, Matrix.diag, Fin.sum_univ_two] at this; exact this
    have := congr_arg Complex.im h
    simp [Complex.add_im] at this; linarith
  have hY11_im : (Y 1 1).im = -(Y 0 0).im := by
    have h : Y 0 0 + Y 1 1 = 0 := by
      have := hYtr; simp [Matrix.trace, Matrix.diag, Fin.sum_univ_two] at this; exact this
    have := congr_arg Complex.im h
    simp [Complex.add_im] at this; linarith
  -- LHS: expand ∑ᵢ su2Coords(X)ᵢ * su2Coords(Y)ᵢ
  -- su2Coords extracts: ![-2*(X 0 1).im, -2*(X 0 1).re, -2*(X 0 0).im]
  -- For the sum, we need to evaluate each component.
  -- Use su2Coords_add/smul style: directly compute
  have hLHS : ∑ i : Fin 3, su2Coords X i * su2Coords Y i =
    (-2 * (X 0 1).im) * (-2 * (Y 0 1).im) +
    (-2 * (X 0 1).re) * (-2 * (Y 0 1).re) +
    (-2 * (X 0 0).im) * (-2 * (Y 0 0).im) := by
    rw [Fin.sum_univ_three]; rfl
  rw [hLHS]
  -- RHS: -2 * Re(Tr(X*Y))
  -- Tr(X*Y) = (X*Y)₀₀ + (X*Y)₁₁
  -- (X*Y)ᵢⱼ = ∑ₖ Xᵢₖ * Yₖⱼ
  have hRHS : -2 * (X * Y).trace.re =
    -2 * ((X 0 0 * Y 0 0 + X 0 1 * Y 1 0).re +
          (X 1 0 * Y 0 1 + X 1 1 * Y 1 1).re) := by
    simp only [Matrix.trace, Matrix.diag, Fin.sum_univ_two, Matrix.mul_apply,
               Complex.add_re]
  rw [hRHS]
  -- Substitute the skew-Hermitian relations: X₁₀ = -conj(X₀₁), X₁₁ = -X₀₀, etc.
  -- Work with re/im parts directly
  simp only [Complex.mul_re, Complex.add_re]
  rw [hX10_re, hX10_im, hY10_re, hY10_im, hX11_re, hY11_re, hX11_im, hY11_im,
      hXre00, hYre00]
  ring

/-- Pauli basis orthogonality under the trace form:
    Tr(Tᵢ * Tⱼ) = -(1/2) δᵢⱼ. Equivalently, -2 Re Tr(Tᵢ * Tⱼ) = δᵢⱼ. -/
private lemma pauli_trace_orthogonal (i j : Fin 3) :
    -2 * (![SpecialUnitaryGroup.SU2.T₁.val,
             SpecialUnitaryGroup.SU2.T₂.val,
             SpecialUnitaryGroup.SU2.T₃.val] i *
           ![SpecialUnitaryGroup.SU2.T₁.val,
             SpecialUnitaryGroup.SU2.T₂.val,
             SpecialUnitaryGroup.SU2.T₃.val] j).trace.re =
    (1 : Matrix (Fin 3) (Fin 3) ℝ) i j := by
  fin_cases i <;> fin_cases j <;>
    simp [SpecialUnitaryGroup.SU2.T₁, SpecialUnitaryGroup.SU2.T₂,
          SpecialUnitaryGroup.SU2.T₃, Matrix.trace, Matrix.diag,
          Fin.sum_univ_two, Matrix.mul_apply, Matrix.one_apply] <;>
    norm_num [Complex.I_re, Complex.I_im, Complex.mul_re, Complex.mul_im,
              Complex.add_re, Complex.ofReal_re, Complex.ofReal_im]

private lemma adjointMatrix_transpose_mul (U : SpecialUnitaryGroup 2) :
    Matrix.transpose (adjointMatrix U) * adjointMatrix U = 1 := by
  -- (ρᵀρ)ᵢⱼ = ∑ₖ ρₖᵢ ρₖⱼ = ∑ₖ su2Coords(Ad(U)(Tᵢ))ₖ · su2Coords(Ad(U)(Tⱼ))ₖ
  -- = -2 Re Tr(Ad(U)(Tᵢ) · Ad(U)(Tⱼ)) [by su2Coords_inner_eq_trace]
  -- = -2 Re Tr(Tᵢ · Tⱼ)               [by adjointAction2_trace_prod]
  -- = δᵢⱼ                              [by pauli_trace_orthogonal]
  set basisVec := (![SpecialUnitaryGroup.SU2.T₁.val,
                      SpecialUnitaryGroup.SU2.T₂.val,
                      SpecialUnitaryGroup.SU2.T₃.val])
  ext i j
  rw [Matrix.mul_apply, Matrix.one_apply]
  simp only [Matrix.transpose_apply, adjointMatrix, Matrix.of_apply]
  have hskew_i : Matrix.conjTranspose (adjointAction2 U (basisVec i)) =
      -(adjointAction2 U (basisVec i)) := by
    apply adjointAction2_skewHerm
    fin_cases i <;> simp only [basisVec] <;>
      [exact SpecialUnitaryGroup.SU2.T₁.prop.1;
       exact SpecialUnitaryGroup.SU2.T₂.prop.1;
       exact SpecialUnitaryGroup.SU2.T₃.prop.1]
  have hskew_j : Matrix.conjTranspose (adjointAction2 U (basisVec j)) =
      -(adjointAction2 U (basisVec j)) := by
    apply adjointAction2_skewHerm
    fin_cases j <;> simp only [basisVec] <;>
      [exact SpecialUnitaryGroup.SU2.T₁.prop.1;
       exact SpecialUnitaryGroup.SU2.T₂.prop.1;
       exact SpecialUnitaryGroup.SU2.T₃.prop.1]
  have htr_i : (adjointAction2 U (basisVec i)).trace = 0 := by
    rw [adjointAction2_trace]
    fin_cases i <;> simp only [basisVec] <;>
      [exact SpecialUnitaryGroup.SU2.T₁.prop.2;
       exact SpecialUnitaryGroup.SU2.T₂.prop.2;
       exact SpecialUnitaryGroup.SU2.T₃.prop.2]
  have htr_j : (adjointAction2 U (basisVec j)).trace = 0 := by
    rw [adjointAction2_trace]
    fin_cases j <;> simp only [basisVec] <;>
      [exact SpecialUnitaryGroup.SU2.T₁.prop.2;
       exact SpecialUnitaryGroup.SU2.T₂.prop.2;
       exact SpecialUnitaryGroup.SU2.T₃.prop.2]
  rw [su2Coords_inner_eq_trace _ _ hskew_i htr_i hskew_j htr_j,
      adjointAction2_trace_prod]
  exact pauli_trace_orthogonal i j

lemma adjointMatrix_orthogonal (U : SpecialUnitaryGroup 2) :
    adjointMatrix U * Matrix.transpose (adjointMatrix U) = 1 :=
  mul_eq_one_comm.mp (adjointMatrix_transpose_mul U)

/-- Helper: the map U ↦ adjointMatrix U is continuous as a map from SU(2) to M₃(ℝ).
    Each entry is a polynomial in the real/imaginary parts of U's entries. -/
private lemma adjointMatrix_continuous :
    Continuous (fun U : SpecialUnitaryGroup 2 => adjointMatrix U) := by
  apply continuous_matrix
  intro i j
  -- Each entry is su2Coords(U.val * Tⱼ * U.val†) i, which extracts
  -- re/im parts of entries of a matrix product -- all continuous operations.
  simp only [adjointMatrix, Matrix.of_apply, adjointAction2, su2Coords]
  fin_cases i <;> fin_cases j <;> simp <;> fun_prop

/-- The adjoint matrix has determinant 1.

Since SU(2) is connected and ρ : SU(2) → O(3) is continuous with ρ(I) = I₃,
the image lies in SO(3) (the connected component of I₃ in O(3)). At the
identity, det(ρ(I)) = det(I₃) = 1, and since det ∘ ρ is continuous on the
connected space SU(2) with values in {±1}, it must be identically 1. -/
lemma adjointMatrix_det (U : SpecialUnitaryGroup 2) :
    (adjointMatrix U).det = 1 := by
  -- Step 1: det(ρ(U))² = 1 from orthogonality
  have hdet_sq : (adjointMatrix U).det ^ 2 = 1 := by
    have h1 := congr_arg Matrix.det (adjointMatrix_orthogonal U)
    rw [Matrix.det_mul, Matrix.det_transpose, Matrix.det_one] at h1
    nlinarith [sq_nonneg (adjointMatrix U).det]
  -- Step 2: det(ρ(I)) = 1
  have hdet_one : (adjointMatrix (1 : SpecialUnitaryGroup 2)).det = 1 := by
    -- First show adjointMatrix 1 = I₃ directly
    have h : adjointMatrix (1 : SpecialUnitaryGroup 2) = 1 := by
      ext i j
      have key : ∀ (X : Matrix (Fin 2) (Fin 2) ℂ),
          adjointAction2 (1 : SpecialUnitaryGroup 2) X = X := by
        intro X; unfold adjointAction2
        have : (1 : SpecialUnitaryGroup 2).val = (1 : Matrix (Fin 2) (Fin 2) ℂ) := rfl
        rw [this, Matrix.conjTranspose_one, Matrix.one_mul, Matrix.mul_one]
      simp only [adjointMatrix, Matrix.of_apply, key]
      fin_cases i <;> fin_cases j <;>
        simp [su2Coords, SpecialUnitaryGroup.SU2.T₁, SpecialUnitaryGroup.SU2.T₂,
              SpecialUnitaryGroup.SU2.T₃, Matrix.one_apply] <;>
        norm_num [Complex.I_re, Complex.I_im]
    rw [h, Matrix.det_one]
  -- Step 3: SU(2) is connected (sorry-free: uses expMap_surjective which is proved)
  haveI : ConnectedSpace (SpecialUnitaryGroup 2) :=
    SpecialUnitaryGroup.connected 2 (by omega)
  -- Step 4: det ∘ ρ is continuous
  have hcont : Continuous (fun V : SpecialUnitaryGroup 2 => (adjointMatrix V).det) :=
    adjointMatrix_continuous.matrix_det
  -- Step 5: det ∘ ρ maps into {1, -1}
  have hmaps : Set.MapsTo (fun V : SpecialUnitaryGroup 2 => (adjointMatrix V).det)
      Set.univ {(1 : ℝ), -1} := by
    intro V _
    have hsq : (adjointMatrix V).det ^ 2 = 1 := by
      have h1 := congr_arg Matrix.det (adjointMatrix_orthogonal V)
      rw [Matrix.det_mul, Matrix.det_transpose, Matrix.det_one] at h1
      nlinarith [sq_nonneg (adjointMatrix V).det]
    simp only [Set.mem_insert_iff, Set.mem_singleton_iff]
    have : ((adjointMatrix V).det - 1) * ((adjointMatrix V).det + 1) = 0 := by nlinarith
    rcases mul_eq_zero.mp this with h | h
    · left; linarith
    · right; linarith
  -- Step 6: {1, -1} is discrete in ℝ (finite set in T1 space)
  have hdiscrete : IsDiscrete ({(1 : ℝ), -1} : Set ℝ) :=
    (Set.Finite.insert 1 (Set.finite_singleton (-1))).isDiscrete
  -- Step 7: Apply constant_of_mapsTo: continuous map from connected space to
  -- discrete set is constant. So det(ρ(1)) = det(ρ(U)).
  have hconst := isPreconnected_univ.constant_of_mapsTo hdiscrete
    hcont.continuousOn hmaps (Set.mem_univ (1 : SpecialUnitaryGroup 2)) (Set.mem_univ U)
  rw [← hconst]
  exact hdet_one

/-- Construct the SO(3) element from the adjoint action of U ∈ SU(2). -/
private def adjointToSO3 (U : SpecialUnitaryGroup 2) : SpecialOrthogonalGroup 3 :=
  ⟨adjointMatrix U, adjointMatrix_orthogonal U, adjointMatrix_det U⟩

/-- Ad(UV)(X) = Ad(U)(Ad(V)(X)): the adjoint action is compatible with multiplication. -/
private lemma adjointAction2_mul (U V : SpecialUnitaryGroup 2)
    (X : Matrix (Fin 2) (Fin 2) ℂ) :
    adjointAction2 (U * V) X = adjointAction2 U (adjointAction2 V X) := by
  simp only [adjointAction2]
  -- Need: (U*V).val = U.val * V.val and conjTranspose distributes
  have hmul : (U * V).val = U.val * V.val := rfl
  rw [hmul, Matrix.conjTranspose_mul]
  -- Now: U.val * V.val * X * (V.val† * U.val†) = U.val * (V.val * X * V.val†) * U.val†
  simp only [Matrix.mul_assoc]

/-- su2Coords is an ℝ-linear map (both Re and Im parts of the relevant entries are linear
    in the matrix entries). -/
private lemma su2Coords_add (X Y : Matrix (Fin 2) (Fin 2) ℂ) :
    ∀ i : Fin 3, su2Coords (X + Y) i = su2Coords X i + su2Coords Y i := by
  intro i; fin_cases i <;> simp [su2Coords, Complex.add_re, Complex.add_im] <;> ring

private lemma su2Coords_smul (r : ℝ) (X : Matrix (Fin 2) (Fin 2) ℂ) :
    ∀ i : Fin 3, su2Coords (r • X) i = r * su2Coords X i := by
  intro i; fin_cases i <;>
    simp [su2Coords] <;> ring

/-- The coordinate expansion of a skew-Hermitian traceless 2×2 matrix in the T₁,T₂,T₃ basis.
    Any X ∈ su(2) equals Σⱼ su2Coords(X)ⱼ · Tⱼ.
    We only need the version without the su(2) constraint for the general computation. -/
private lemma su2_basis_expansion (X : Matrix (Fin 2) (Fin 2) ℂ)
    (hskew : Matrix.conjTranspose X = -X) (htr : X.trace = 0) :
    X = su2Coords X 0 • SpecialUnitaryGroup.SU2.T₁.val +
        su2Coords X 1 • SpecialUnitaryGroup.SU2.T₂.val +
        su2Coords X 2 • SpecialUnitaryGroup.SU2.T₃.val := by
  -- Strategy: verify entry-by-entry using skew-Hermitian + traceless conditions
  -- X is skew-Hermitian: X† = -X, so X_{ji} = -conj(X_{ij})
  -- X is traceless: X₀₀ + X₁₁ = 0, so X₁₁ = -X₀₀
  -- X₀₀.re = 0 (diagonal of skew-Hermitian is purely imaginary)
  have hre00 : (X 0 0).re = 0 := skewHerm_diag_re hskew 0
  have hre11 : (X 1 1).re = 0 := skewHerm_diag_re hskew 1
  have hconj10 : X 1 0 = -(starRingEnd ℂ (X 0 1)) := by
    have h := skewHerm_entry_conj hskew 0 1
    -- h : conj(X 0 1) = -X 1 0, so X 1 0 = -conj(X 0 1)
    rw [eq_comm, neg_eq_iff_eq_neg] at h; exact h
  have htrace : X 1 1 = -X 0 0 := by
    have h : X 0 0 + X 1 1 = 0 := by
      have := htr
      simp [Matrix.trace, Matrix.diag, Fin.sum_univ_two] at this
      exact this
    rw [← add_eq_zero_iff_eq_neg, add_comm]; exact h
  ext i j; fin_cases i <;> fin_cases j
  · -- (0,0): X₀₀ = 0 + 0 + su2Coords(X)₂ · T₃₀₀
    -- X₀₀ = (X 0 0).im * I (since re = 0)
    -- su2Coords(X)₂ = -2*(X 0 0).im, T₃₀₀ = -I/2
    -- so -2*(X 0 0).im * (-I/2) = (X 0 0).im * I = X₀₀
    simp only [su2Coords, SpecialUnitaryGroup.SU2.T₁, SpecialUnitaryGroup.SU2.T₂,
               SpecialUnitaryGroup.SU2.T₃, Matrix.smul_apply, Matrix.add_apply]
    apply Complex.ext <;> simp <;> linarith [hre00]
  · -- (0,1): X₀₁ = su2Coords(X)₀ · T₁₀₁ + su2Coords(X)₁ · T₂₀₁ + 0
    -- su2Coords(X)₀ = -2*(X 0 1).im, T₁₀₁ = -I/2
    -- su2Coords(X)₁ = -2*(X 0 1).re, T₂₀₁ = -1/2
    -- so -2*(X 0 1).im * (-I/2) + (-2*(X 0 1).re) * (-1/2)
    --  = (X 0 1).im * I + (X 0 1).re = X₀₁
    simp only [su2Coords, SpecialUnitaryGroup.SU2.T₁, SpecialUnitaryGroup.SU2.T₂,
               SpecialUnitaryGroup.SU2.T₃, Matrix.smul_apply, Matrix.add_apply]
    apply Complex.ext <;> simp <;> ring
  · -- (1,0): X₁₀ = -conj(X₀₁) by skew-Hermitian
    simp only [su2Coords, SpecialUnitaryGroup.SU2.T₁, SpecialUnitaryGroup.SU2.T₂,
               SpecialUnitaryGroup.SU2.T₃, Matrix.smul_apply, Matrix.add_apply]
    have h10 := hconj10
    apply Complex.ext
    · -- Real part
      simp; rw [show X (1 : Fin 2) (0 : Fin 2) = X 1 0 from rfl] at *
      rw [h10]; simp [Complex.neg_re, Complex.conj_re]; ring
    · -- Imaginary part
      simp; rw [show X (1 : Fin 2) (0 : Fin 2) = X 1 0 from rfl] at *
      rw [h10]; simp [Complex.neg_im, Complex.conj_im]; ring
  · -- (1,1): X₁₁ = -X₀₀ by tracelessness
    simp only [su2Coords, SpecialUnitaryGroup.SU2.T₁, SpecialUnitaryGroup.SU2.T₂,
               SpecialUnitaryGroup.SU2.T₃, Matrix.smul_apply, Matrix.add_apply]
    have h11 := htrace
    apply Complex.ext
    · -- Real part: both sides are 0
      simp; rw [show X (1 : Fin 2) (1 : Fin 2) = X 1 1 from rfl] at *
      rw [h11]; simp; linarith [hre00]
    · -- Imaginary part
      simp; rw [show X (1 : Fin 2) (1 : Fin 2) = X 1 1 from rfl] at *
      rw [h11]; simp; ring

/-- The adjoint action satisfies the linearity equation needed for the homomorphism proof:
    su2Coords(Ad(U)(X))_i = Σⱼ (adjointMatrix U)_{ij} * su2Coords(X)_j
    when X is a basis element Tⱼ. -/
private lemma adjointMatrix_acts_on_basis (U : SpecialUnitaryGroup 2) (j : Fin 3) :
    ∀ i : Fin 3,
    su2Coords (adjointAction2 U
      (![SpecialUnitaryGroup.SU2.T₁.val,
         SpecialUnitaryGroup.SU2.T₂.val,
         SpecialUnitaryGroup.SU2.T₃.val] j)) i =
    adjointMatrix U i j := by
  intro i
  simp [adjointMatrix, Matrix.of_apply]

/-- The adjoint action is linear in X: Ad(U)(rX) = r · Ad(U)(X). -/
private lemma adjointAction2_smul (U : SpecialUnitaryGroup 2) (r : ℝ)
    (X : Matrix (Fin 2) (Fin 2) ℂ) :
    adjointAction2 U (r • X) = r • adjointAction2 U X := by
  simp only [adjointAction2]
  rw [mul_smul_comm, smul_mul_assoc]

/-- The adjoint action is additive in X: Ad(U)(X + Y) = Ad(U)(X) + Ad(U)(Y). -/
private lemma adjointAction2_add (U : SpecialUnitaryGroup 2)
    (X Y : Matrix (Fin 2) (Fin 2) ℂ) :
    adjointAction2 U (X + Y) = adjointAction2 U X + adjointAction2 U Y := by
  simp only [adjointAction2, Matrix.mul_add, Matrix.add_mul]

/-- The adjoint action map ρ : SU(2) → GL(su(2)) is a group homomorphism:
    Ad(UV)(X) = (UV)X(UV)† = U(VXV†)U† = Ad(U)(Ad(V)(X)). -/
private lemma adjointToSO3_mul (U V : SpecialUnitaryGroup 2) :
    adjointToSO3 (U * V) = adjointToSO3 U * adjointToSO3 V := by
  -- It suffices to show the underlying 3×3 real matrices are equal
  apply Subtype.ext
  -- LHS.val = adjointMatrix (U*V), RHS.val = adjointMatrix U * adjointMatrix V
  -- Show these matrices are equal entry-by-entry
  have hLHS : (adjointToSO3 (U * V)).val = adjointMatrix (U * V) := rfl
  have hRHS : (adjointToSO3 U * adjointToSO3 V).val =
    adjointMatrix U * adjointMatrix V := rfl
  rw [hLHS, hRHS]
  ext i j
  rw [Matrix.mul_apply]
  -- Goal: adjointMatrix (U * V) i j = ∑ k, adjointMatrix U i k * adjointMatrix V k j
  -- Unfold adjointMatrix to get su2Coords ∘ adjointAction2
  unfold adjointMatrix
  dsimp only [Matrix.of_apply]
  -- LHS after simp: su2Coords(Ad(UV)(Tⱼ))_i
  -- Use Ad(UV)(Tⱼ) = Ad(U)(Ad(V)(Tⱼ))
  rw [adjointAction2_mul]
  -- Let Y = Ad(V)(Tⱼ). Y is skew-Hermitian and traceless
  set Tj := (![SpecialUnitaryGroup.SU2.T₁.val,
               SpecialUnitaryGroup.SU2.T₂.val,
               SpecialUnitaryGroup.SU2.T₃.val] j) with hTj_def
  set Y := adjointAction2 V Tj with hY_def
  -- Each Tⱼ is skew-Hermitian
  have hTj_skew : Matrix.conjTranspose Tj = -Tj := by
    fin_cases j <;>
      simp only [hTj_def] <;>
      [exact SpecialUnitaryGroup.SU2.T₁.prop.1;
       exact SpecialUnitaryGroup.SU2.T₂.prop.1;
       exact SpecialUnitaryGroup.SU2.T₃.prop.1]
  -- Each Tⱼ is traceless
  have hTj_tr : Tj.trace = 0 := by
    fin_cases j <;>
      simp only [hTj_def] <;>
      [exact SpecialUnitaryGroup.SU2.T₁.prop.2;
       exact SpecialUnitaryGroup.SU2.T₂.prop.2;
       exact SpecialUnitaryGroup.SU2.T₃.prop.2]
  have hY_skew : Matrix.conjTranspose Y = -Y :=
    adjointAction2_skewHerm V Tj hTj_skew
  have hY_tr : Y.trace = 0 := by
    rw [hY_def, adjointAction2_trace]; exact hTj_tr
  -- Expand Y in the T basis: Y = Σₖ cₖ · Tₖ
  have hY_expand := su2_basis_expansion Y hY_skew hY_tr
  -- Define the coefficients
  set c0 := su2Coords Y 0 with hc0
  set c1 := su2Coords Y 1 with hc1
  set c2 := su2Coords Y 2 with hc2
  -- Rewrite only on LHS: Y → c₀T₁ + c₁T₂ + c₂T₃
  conv_lhs => rw [hY_expand]
  -- Use linearity of adjoint action on LHS
  rw [adjointAction2_add, adjointAction2_add, adjointAction2_smul,
      adjointAction2_smul, adjointAction2_smul]
  -- Use linearity of su2Coords on LHS
  rw [su2Coords_add, su2Coords_add, su2Coords_smul, su2Coords_smul, su2Coords_smul]
  -- Expand the Fin 3 sum on RHS
  rw [Fin.sum_univ_three]
  -- Simplify ![T₁, T₂, T₃] k to the appropriate Tₖ on the RHS
  -- ![a, b, c] 2 needs special handling (it's the tail of the tail)
  have hv0 : (![SpecialUnitaryGroup.SU2.T₁.val, SpecialUnitaryGroup.SU2.T₂.val,
                 SpecialUnitaryGroup.SU2.T₃.val] : Fin 3 → _) 0 =
    SpecialUnitaryGroup.SU2.T₁.val := rfl
  have hv1 : (![SpecialUnitaryGroup.SU2.T₁.val, SpecialUnitaryGroup.SU2.T₂.val,
                 SpecialUnitaryGroup.SU2.T₃.val] : Fin 3 → _) 1 =
    SpecialUnitaryGroup.SU2.T₂.val := rfl
  have hv2 : (![SpecialUnitaryGroup.SU2.T₁.val, SpecialUnitaryGroup.SU2.T₂.val,
                 SpecialUnitaryGroup.SU2.T₃.val] : Fin 3 → _) 2 =
    SpecialUnitaryGroup.SU2.T₃.val := rfl
  rw [hv0, hv1, hv2]
  -- Now the c_k are `su2Coords Y k` and both sides match up to commutativity
  rw [hc0, hc1, hc2]
  ring

/-- The adjoint action of the identity is the identity. -/
private lemma adjointToSO3_one :
    adjointToSO3 (1 : SpecialUnitaryGroup 2) =
    (1 : SpecialOrthogonalGroup 3) := by
  apply Subtype.ext
  ext i j
  -- The identity in SU(2) has .val = 1 (identity matrix)
  -- So Ad(I)(X) = 1 * X * 1† = X, and su2Coords(Tⱼ)ᵢ = δᵢⱼ
  -- First simplify: (1 : SU(2)).val = 1 (the identity matrix)
  have hval_one : (1 : SpecialUnitaryGroup 2).val = (1 : Matrix (Fin 2) (Fin 2) ℂ) := rfl
  have key : ∀ (X : Matrix (Fin 2) (Fin 2) ℂ),
      adjointAction2 (1 : SpecialUnitaryGroup 2) X = X := by
    intro X
    simp [adjointAction2, hval_one]
  simp only [adjointToSO3, adjointMatrix, Matrix.of_apply, key]
  -- Now the goal involves su2Coords(Tⱼ)ᵢ = (1 : SO(3)).val i j
  -- The RHS is the SO(3) identity, whose .val = 1 (identity matrix)
  have hval_one3 : (1 : SpecialOrthogonalGroup 3).val = (1 : Matrix (Fin 3) (Fin 3) ℝ) := rfl
  simp only [hval_one3]
  fin_cases i <;> fin_cases j <;>
    simp [su2Coords, SpecialUnitaryGroup.SU2.T₁, SpecialUnitaryGroup.SU2.T₂,
          SpecialUnitaryGroup.SU2.T₃, Matrix.one_apply] <;>
    norm_num [Complex.I_re, Complex.I_im]

/-- The adjoint representation ρ : SU(2) →* SO(3). -/
private def SU2_to_SO3 : SpecialUnitaryGroup 2 →* SpecialOrthogonalGroup 3 where
  toFun := adjointToSO3
  map_one' := adjointToSO3_one
  map_mul' := adjointToSO3_mul

/-- -I ∈ SU(2): the matrix [[-1, 0], [0, -1]]. -/
private def negIdentitySU2 : SpecialUnitaryGroup 2 :=
  ⟨-1, by
    constructor
    · simp [Matrix.conjTranspose_neg, Matrix.conjTranspose_one]; exact neg_neg _
    · simp [Matrix.det_neg, Fintype.card_fin]⟩

/-- -I ≠ I in SU(2). -/
private lemma negIdentitySU2_ne_one : negIdentitySU2 ≠ (1 : SpecialUnitaryGroup 2) := by
  intro h
  have hval := congr_arg Subtype.val h
  -- negIdentitySU2.val = -1, (1 : SU(2)).val = 1 (as matrices)
  have h00 : (-1 : Matrix (Fin 2) (Fin 2) ℂ) 0 0 = (1 : Matrix (Fin 2) (Fin 2) ℂ) 0 0 :=
    congr_fun (congr_fun hval 0) 0
  -- h00 : (-1 : ℂ) = 1 (after extracting the (0,0) entry)
  norm_num at h00

/-- -I is in the kernel of ρ: (-I)X(-I)† = (-I)X(-I) = IXI = X. -/
private lemma negIdentitySU2_mem_ker : negIdentitySU2 ∈ SU2_to_SO3.ker := by
  rw [MonoidHom.mem_ker]
  -- Need: SU2_to_SO3 negIdentitySU2 = 1
  -- i.e., adjointToSO3 negIdentitySU2 = 1
  -- Since (-I) * X * (-I)† = (-1)X(-1)† = (-1)X(-1) = X,
  -- the adjoint action of -I is trivial, so ρ(-I) = I₃
  have key : ∀ (X : Matrix (Fin 2) (Fin 2) ℂ),
      adjointAction2 negIdentitySU2 X = X := by
    intro X
    simp only [adjointAction2, negIdentitySU2, Matrix.conjTranspose_neg,
               Matrix.conjTranspose_one, Matrix.neg_mul, Matrix.mul_neg,
               Matrix.one_mul, Matrix.mul_one]
    exact neg_neg _
  apply Subtype.ext
  ext i j
  simp only [SU2_to_SO3, MonoidHom.coe_mk, OneHom.coe_mk,
             adjointToSO3, adjointMatrix, Matrix.of_apply, key]
  have hval_one3 : (1 : SpecialOrthogonalGroup 3).val = (1 : Matrix (Fin 3) (Fin 3) ℝ) := rfl
  simp only [hval_one3]
  fin_cases i <;> fin_cases j <;>
    simp [su2Coords, SpecialUnitaryGroup.SU2.T₁, SpecialUnitaryGroup.SU2.T₂,
          SpecialUnitaryGroup.SU2.T₃, Matrix.one_apply] <;>
    norm_num [Complex.I_re, Complex.I_im]

/-- The kernel of ρ : SU(2) → SO(3) is contained in {I, -I}.

If UXU† = X for all X ∈ su(2), then U commutes with all 2×2 traceless
skew-Hermitian matrices. By Schur's lemma (the standard representation
of SU(2) on ℂ² is irreducible), U must be a scalar matrix: U = λI.
Since det(U) = 1, we need λ² = 1, so λ = ±1, giving U = ±I. -/
lemma ker_subset_pair :
    (SU2_to_SO3.ker : Set (SpecialUnitaryGroup 2)) ⊆
    {1, negIdentitySU2} := by
  intro U hU
  rw [Set.mem_insert_iff, Set.mem_singleton_iff]
  -- U ∈ ker(ρ) means ρ(U) = 1, i.e., adjointMatrix U = I₃
  have hker : SU2_to_SO3 U = 1 := MonoidHom.mem_ker.mp hU
  -- This means: for each basis element Tⱼ, Ad(U)(Tⱼ) has the same coordinates as Tⱼ
  -- i.e., UXU† = X for each X ∈ {T₁, T₂, T₃}
  -- From adjointMatrix U = I₃, we get su2Coords(U Tⱼ U†) = su2Coords(Tⱼ) for all j
  have hadj_eq : adjointMatrix U = (1 : Matrix (Fin 3) (Fin 3) ℝ) := by
    have := congr_arg Subtype.val hker
    exact this
  -- Extract: for each j, su2Coords(Ad(U)(Tⱼ))_i = δᵢⱼ, meaning Ad(U)(Tⱼ) = Tⱼ
  -- In particular, U commutes with T₃: U * T₃ * U† = T₃
  -- T₃ = [[-i/2, 0], [0, i/2]], so U T₃ U† = T₃ implies U is diagonal
  -- Then U commuting with T₁ forces the diagonal entries to be equal
  -- So U = λI, and det(λI) = λ² = 1, giving λ = ±1
  -- From hadj_eq, the adjoint action of U on each basis element is trivial:
  -- Ad(U)(Tⱼ) = Tⱼ, meaning U * Tⱼ * U† = Tⱼ, i.e., U commutes with Tⱼ.
  -- We extract this by comparing adjointMatrix entries to identity entries.
  -- Step 1: Show U.val * Tⱼ * U.val† = Tⱼ for each j
  have hU_dag : Matrix.conjTranspose U.val * U.val = 1 := mul_eq_one_comm.mp U.prop.1
  -- For j = 2 (T₃): extracting adjointMatrix entries shows Ad(U)(T₃) = T₃
  -- Using the basis expansion: if su2Coords(Ad(U)(Tⱼ))ₖ = δₖⱼ, then Ad(U)(Tⱼ) = Tⱼ
  -- We use a direct matrix computation approach instead.
  -- Step 2: Ad(U)(T₃) = T₃ means U * T₃ = T₃ * U (multiply right by U, use U†U = I)
  -- Step 3: Extract entry (0,1) of [U, T₃] = 0.
  -- T₃ = diag(-I/2, I/2). Then (UT₃)₀₁ = U₀₁·(I/2), (T₃U)₀₁ = (-I/2)·U₀₁
  -- So U₀₁·(I/2) = (-I/2)·U₀₁, giving U₀₁·I = 0, so U₀₁ = 0.

  -- First, derive Ad(U)(Tⱼ) = Tⱼ from hadj_eq, using basis_expansion
  have hAd : ∀ j : Fin 3, adjointAction2 U
      (![SpecialUnitaryGroup.SU2.T₁.val, SpecialUnitaryGroup.SU2.T₂.val,
         SpecialUnitaryGroup.SU2.T₃.val] j) =
      ![SpecialUnitaryGroup.SU2.T₁.val, SpecialUnitaryGroup.SU2.T₂.val,
         SpecialUnitaryGroup.SU2.T₃.val] j := by
    intro j
    set bv := (![SpecialUnitaryGroup.SU2.T₁.val, SpecialUnitaryGroup.SU2.T₂.val,
                  SpecialUnitaryGroup.SU2.T₃.val])
    have hskew : Matrix.conjTranspose (adjointAction2 U (bv j)) =
        -(adjointAction2 U (bv j)) := by
      apply adjointAction2_skewHerm
      fin_cases j <;> simp only [bv] <;>
        [exact SpecialUnitaryGroup.SU2.T₁.prop.1;
         exact SpecialUnitaryGroup.SU2.T₂.prop.1;
         exact SpecialUnitaryGroup.SU2.T₃.prop.1]
    have htr : (adjointAction2 U (bv j)).trace = 0 := by
      rw [adjointAction2_trace]
      fin_cases j <;> simp only [bv] <;>
        [exact SpecialUnitaryGroup.SU2.T₁.prop.2;
         exact SpecialUnitaryGroup.SU2.T₂.prop.2;
         exact SpecialUnitaryGroup.SU2.T₃.prop.2]
    -- The coordinates of bv j are: su2Coords(bv j) k = δ_{kj}
    have hcoord_bv : ∀ k : Fin 3, su2Coords (bv j) k = if k = j then 1 else 0 := by
      intro kk
      fin_cases j <;> fin_cases kk <;>
        simp [su2Coords, bv, SpecialUnitaryGroup.SU2.T₁, SpecialUnitaryGroup.SU2.T₂,
              SpecialUnitaryGroup.SU2.T₃] <;>
        norm_num [Complex.I_re, Complex.I_im]
    -- Both Ad(U)(bv j) and bv j are skew-Hermitian traceless with the same su2Coords.
    have hc : ∀ k : Fin 3, su2Coords (adjointAction2 U (bv j)) k = su2Coords (bv j) k := by
      intro k
      have h1 : (adjointMatrix U) k j = (1 : Matrix (Fin 3) (Fin 3) ℝ) k j := by rw [hadj_eq]
      rw [Matrix.one_apply] at h1
      simp only [adjointMatrix, Matrix.of_apply] at h1
      rw [h1]; symm; exact hcoord_bv k
    -- After rw [hexpand], the goal is:
    -- ∑ cₖ • Tₖ = bv j where cₖ = su2Coords(Ad(U)(bv j)) k
    -- After rw [hc 0, hc 1, hc 2], the cₖ become if-then-else expressions
    -- We need to evaluate the if-then-else and simplify the smul
    -- Both Ad(U)(bv j) and bv j are skew-Hermitian traceless with the same su2Coords.
    -- By su2_basis_expansion, two su(2) elements with the same coordinates are equal.
    have hskew_bv : Matrix.conjTranspose (bv j) = -(bv j) := by
      fin_cases j <;> simp [bv] <;>
        [exact SpecialUnitaryGroup.SU2.T₁.prop.1;
         exact SpecialUnitaryGroup.SU2.T₂.prop.1;
         exact SpecialUnitaryGroup.SU2.T₃.prop.1]
    have htr_bv : (bv j).trace = 0 := by
      fin_cases j <;> simp [bv] <;>
        [exact SpecialUnitaryGroup.SU2.T₁.prop.2;
         exact SpecialUnitaryGroup.SU2.T₂.prop.2;
         exact SpecialUnitaryGroup.SU2.T₃.prop.2]
    -- Both have the same basis expansion with the same coordinates.
    -- Since su2_basis_expansion is unique, and both sides have the same coordinates,
    -- they're equal.
    -- Use basis expansion to show equality from equal coordinates
    have h_lhs := su2_basis_expansion (adjointAction2 U (bv j)) hskew htr
    have h_rhs := su2_basis_expansion (bv j) hskew_bv htr_bv
    calc adjointAction2 U (bv j)
        = su2Coords (adjointAction2 U (bv j)) 0 • SpecialUnitaryGroup.SU2.T₁.val +
          su2Coords (adjointAction2 U (bv j)) 1 • SpecialUnitaryGroup.SU2.T₂.val +
          su2Coords (adjointAction2 U (bv j)) 2 • SpecialUnitaryGroup.SU2.T₃.val := h_lhs
      _ = su2Coords (bv j) 0 • SpecialUnitaryGroup.SU2.T₁.val +
          su2Coords (bv j) 1 • SpecialUnitaryGroup.SU2.T₂.val +
          su2Coords (bv j) 2 • SpecialUnitaryGroup.SU2.T₃.val := by rw [hc 0, hc 1, hc 2]
      _ = bv j := h_rhs.symm

  -- Helper: derive U*X = X*U from Ad(U)(X) = X (i.e., U*X*U† = X)
  have derive_comm : ∀ X : Matrix (Fin 2) (Fin 2) ℂ,
      adjointAction2 U X = X → U.val * X = X * U.val := by
    intro X hX
    unfold adjointAction2 at hX
    -- hX : U.val * X * U.val† = X
    -- Multiply right by U.val: U.val * X * U.val† * U.val = X * U.val
    -- U.val† * U.val = 1, so U.val * X * 1 = X * U.val
    calc U.val * X = U.val * X * 1 := by rw [Matrix.mul_one]
      _ = U.val * X * (Matrix.conjTranspose U.val * U.val) := by rw [hU_dag]
      _ = (U.val * X * Matrix.conjTranspose U.val) * U.val := by
          simp only [Matrix.mul_assoc]
      _ = X * U.val := by rw [hX]

  -- Step 2: Derive UT₃ = T₃U and UT₁ = T₁U
  have hcomm3 : U.val * SpecialUnitaryGroup.SU2.T₃.val =
      SpecialUnitaryGroup.SU2.T₃.val * U.val := derive_comm _ (hAd 2)

  have hcomm1 : U.val * SpecialUnitaryGroup.SU2.T₁.val =
      SpecialUnitaryGroup.SU2.T₁.val * U.val := derive_comm _ (hAd 0)

  -- Step 4: From [U, T₃] = 0, extract U₀₁ = 0 and U₁₀ = 0
  -- T₃ = !![(-I/2), 0; 0, (I/2)]
  have hU01 : U.val 0 1 = 0 := by
    have h01 := congr_fun (congr_fun hcomm3 0) 1
    simp only [Matrix.mul_apply, Fin.sum_univ_two,
               SpecialUnitaryGroup.SU2.T₃, Matrix.of_apply,
               Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.head_cons,
               mul_zero, zero_add, add_zero, zero_mul] at h01
    -- h01: U₀₁ * (I/2) = -(I/2) * U₀₁
    -- Since ℂ commutative: a*(I/2) = (I/2)*a, and h01 says (I/2)*a = -(I/2)*a
    -- So 2*(I/2)*a = 0, i.e., I*a = 0
    have : U.val 0 1 * Complex.I = 0 := by
      have h2 : U.val 0 1 * (Complex.I / 2) - (-(Complex.I / 2) * U.val 0 1) = 0 :=
        sub_eq_zero.mpr h01
      ring_nf at h2 ⊢; exact h2
    exact (mul_eq_zero.mp this).resolve_right Complex.I_ne_zero

  have hU10 : U.val 1 0 = 0 := by
    have h10 := congr_fun (congr_fun hcomm3 1) 0
    simp only [Matrix.mul_apply, Fin.sum_univ_two,
               SpecialUnitaryGroup.SU2.T₃, Matrix.of_apply,
               Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.head_cons,
               mul_zero, zero_add, add_zero, zero_mul] at h10
    have : U.val 1 0 * Complex.I = 0 := by
      have h2 : U.val 1 0 * (-(Complex.I / 2)) - (Complex.I / 2 * U.val 1 0) = 0 :=
        sub_eq_zero.mpr h10
      have h3 : -(U.val 1 0 * Complex.I) = 0 := by ring_nf; ring_nf at h2; exact h2
      exact neg_eq_zero.mp h3
    exact (mul_eq_zero.mp this).resolve_right Complex.I_ne_zero

  -- Step 5: From [U, T₁] = 0 and U diagonal, extract U₀₀ = U₁₁
  -- T₁ = !![0, (-I/2); (-I/2), 0]
  -- (UT₁)₀₁ = U₀₀*(-I/2), (T₁U)₀₁ = (-I/2)*U₁₁
  -- So U₀₀ * (-I/2) = (-I/2) * U₁₁, giving U₀₀ = U₁₁
  have hU_diag : U.val 0 0 = U.val 1 1 := by
    have h01 := congr_fun (congr_fun hcomm1 0) 1
    simp only [Matrix.mul_apply, Fin.sum_univ_two,
               SpecialUnitaryGroup.SU2.T₁, Matrix.of_apply,
               Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.head_cons,
               hU01, hU10, mul_zero, zero_mul, zero_add, add_zero] at h01
    -- h01: U₀₀ * (-I/2) = (-I/2) * U₁₁
    -- Since -I/2 ≠ 0, cancel it
    -- h01: U₀₀ * (-I/2) = (-I/2) * U₁₁
    -- Since ℂ is commutative, this gives (-I/2)*U₀₀ = (-I/2)*U₁₁
    -- Subtract to get (-I/2)*(U₀₀ - U₁₁) = 0, cancel (-I/2) ≠ 0
    have h : U.val 0 0 - U.val 1 1 = 0 := by
      have h2 : (-(Complex.I / 2)) * (U.val 0 0 - U.val 1 1) = 0 := by
        have : U.val 0 0 * (-(Complex.I / 2)) = (-(Complex.I / 2)) * U.val 1 1 := h01
        linear_combination this
      exact (mul_eq_zero.mp h2).resolve_left (by simp [Complex.I_ne_zero])
    exact sub_eq_zero.mp h

  -- Step 6: U = λI with det = 1, so λ² = 1, giving λ = ±1
  have hdet : U.val.det = 1 := U.prop.2
  rw [Matrix.det_fin_two, hU01, hU10] at hdet
  simp only [mul_zero, sub_zero] at hdet
  -- hdet : U₀₀ * U₁₁ = 1
  rw [hU_diag] at hdet
  -- hdet : U₁₁ * U₁₁ = 1, i.e., U₁₁² = 1
  have hU11_pm : U.val 1 1 = 1 ∨ U.val 1 1 = -1 := by
    have h_prod : (U.val 1 1 - 1) * (U.val 1 1 + 1) = 0 := by
      have : U.val 1 1 * U.val 1 1 - 1 = 0 := sub_eq_zero.mpr hdet
      linear_combination this
    rcases mul_eq_zero.mp h_prod with h | h
    · left; exact sub_eq_zero.mp h
    · right; have := add_eq_zero_iff_eq_neg.mp h; exact this
  rcases hU11_pm with h11 | h11
  · -- U = I
    left; apply Subtype.ext; ext i j; fin_cases i <;> fin_cases j
    · show U.val 0 0 = _; rw [hU_diag, h11]; rfl
    · show U.val 0 1 = _; rw [hU01]; rfl
    · show U.val 1 0 = _; rw [hU10]; rfl
    · show U.val 1 1 = _; rw [h11]; rfl
  · -- U = -I
    right; apply Subtype.ext; ext i j; fin_cases i <;> fin_cases j
    · show U.val 0 0 = _; rw [hU_diag, h11]; simp [negIdentitySU2]
    · show U.val 0 1 = _; rw [hU01]; simp [negIdentitySU2]
    · show U.val 1 0 = _; rw [hU10]; simp [negIdentitySU2]
    · show U.val 1 1 = _; rw [h11]; simp [negIdentitySU2]

/-- The kernel of ρ has exactly 2 elements: {I, -I}. -/
private lemma ker_ncard :
    Set.ncard (SU2_to_SO3.ker : Set (SpecialUnitaryGroup 2)) = 2 := by
  -- The kernel contains 1 and negIdentitySU2 (which are distinct)
  -- and is contained in {1, negIdentitySU2}
  have h1 : (1 : SpecialUnitaryGroup 2) ∈ SU2_to_SO3.ker :=
    SU2_to_SO3.ker.one_mem
  have h2 : negIdentitySU2 ∈ SU2_to_SO3.ker := negIdentitySU2_mem_ker
  have hne : (1 : SpecialUnitaryGroup 2) ≠ negIdentitySU2 :=
    Ne.symm negIdentitySU2_ne_one
  have hsub : (SU2_to_SO3.ker : Set (SpecialUnitaryGroup 2)) ⊆ {1, negIdentitySU2} :=
    ker_subset_pair
  have hpair_sub : {1, negIdentitySU2} ⊆
      (SU2_to_SO3.ker : Set (SpecialUnitaryGroup 2)) := by
    intro x hx
    simp only [Set.mem_insert_iff, Set.mem_singleton_iff] at hx
    rcases hx with rfl | rfl
    · exact h1
    · exact h2
  have heq : (SU2_to_SO3.ker : Set (SpecialUnitaryGroup 2)) = {1, negIdentitySU2} :=
    Set.Subset.antisymm hsub hpair_sub
  rw [heq, Set.ncard_pair hne]

/-! #### SU(2) rotation families for surjectivity proof

We define SU(2) elements parameterized by half-angle φ, corresponding to
rotations around the z-axis and y-axis by angle 2φ, and verify that their
adjoint matrices give the corresponding SO(3) rotations. Then we show every
SO(3) element is a product of such rotations (Euler angles). -/

/-- SU(2) element for z-axis rotation by angle 2φ (parameterized by half-angle φ):
    U_z(φ) = [[cos φ - i·sin φ, 0], [0, cos φ + i·sin φ]]
    This maps to R_z(2φ) ∈ SO(3) under the adjoint representation. -/
private def su2ZRot (φ : ℝ) : SpecialUnitaryGroup 2 :=
  ⟨!![⟨Real.cos φ, -(Real.sin φ)⟩, 0;
      0, ⟨Real.cos φ, Real.sin φ⟩], by
    constructor
    · ext i j; fin_cases i <;> fin_cases j <;>
        simp [Matrix.mul_apply, Fin.sum_univ_two, Matrix.conjTranspose_apply] <;>
        (try apply Complex.ext) <;> simp [Complex.mul_re, Complex.mul_im,
          Complex.add_re, Complex.add_im] <;>
        nlinarith [Real.sin_sq_add_cos_sq φ]
    · simp only [Matrix.det_fin_two]
      apply Complex.ext <;> simp [Complex.mul_re, Complex.mul_im] <;>
        nlinarith [Real.sin_sq_add_cos_sq φ]⟩

/-- SU(2) element for y-axis rotation by angle 2φ (parameterized by half-angle φ):
    U_y(φ) = [[cos φ, -sin φ], [sin φ, cos φ]]
    This maps to R_y(2φ) ∈ SO(3) under the adjoint representation. -/
private def su2YRot (φ : ℝ) : SpecialUnitaryGroup 2 :=
  ⟨!![⟨Real.cos φ, 0⟩, ⟨-Real.sin φ, 0⟩;
      ⟨Real.sin φ, 0⟩, ⟨Real.cos φ, 0⟩], by
    constructor
    · ext i j; fin_cases i <;> fin_cases j <;>
        simp [Matrix.mul_apply, Fin.sum_univ_two, Matrix.conjTranspose_apply] <;>
        (try apply Complex.ext) <;> simp [Complex.mul_re, Complex.mul_im,
          Complex.add_re, Complex.add_im] <;>
        nlinarith [Real.sin_sq_add_cos_sq φ]
    · simp only [Matrix.det_fin_two]
      apply Complex.ext <;> simp [Complex.mul_re, Complex.mul_im] <;>
        nlinarith [Real.sin_sq_add_cos_sq φ]⟩

/-- Construct an SU(2) element from unit quaternion coordinates (a, b, c, d)
    satisfying a² + b² + c² + d² = 1. The matrix is:
    [[a + bi, -c + di], [c + di, a - bi]]
    This satisfies U†U = I and det(U) = 1 when a² + b² + c² + d² = 1. -/
private def su2OfQuat (a b c d : ℝ) (h : a ^ 2 + b ^ 2 + c ^ 2 + d ^ 2 = 1) :
    SpecialUnitaryGroup 2 :=
  ⟨!![⟨a, b⟩, ⟨-c, d⟩; ⟨c, d⟩, ⟨a, -b⟩], by
    constructor
    · -- Unitarity: M * M† = I
      ext i j; fin_cases i <;> fin_cases j <;>
        simp [Matrix.mul_apply, Fin.sum_univ_two, Matrix.conjTranspose_apply] <;>
        (try apply Complex.ext) <;> simp [Complex.mul_re, Complex.mul_im,
          Complex.add_re, Complex.add_im] <;>
        nlinarith
    · -- det = a² + b² + c² + d² = 1
      simp only [Matrix.det_fin_two]
      apply Complex.ext <;> simp [Complex.mul_re, Complex.mul_im, Complex.sub_re, Complex.sub_im]
      · nlinarith  -- re: a² + b² + c² + d² = 1
      · ring⟩

/-- The adjoint matrix of su2OfQuat(a,b,c,d) equals the quaternion rotation matrix.

For su2OfQuat with U = [[a+bi, -c+di], [c+di, a-bi]], the adjoint matrix is:
R = [[a²+d²-b²-c²,  2(ab-cd),     2(ac+bd)],
     [-2(ab+cd),     a²-b²+c²-d²,  2(ad-bc)],
     [-2(ac-bd),     -2(ad+bc),     a²+b²-c²-d²]]

Note: this differs from the standard quaternion formula because our su2Coords
convention uses b for the σ₃ component and d for the σ₁ component. -/
private lemma adjointMatrix_su2OfQuat (a b c d : ℝ) (h : a ^ 2 + b ^ 2 + c ^ 2 + d ^ 2 = 1) :
    adjointMatrix (su2OfQuat a b c d h) = Matrix.of (fun i j : Fin 3 =>
      ![![a^2+d^2-b^2-c^2,  2*(a*b-c*d),   2*(a*c+b*d)],
        ![-2*(a*b+c*d),      a^2-b^2+c^2-d^2, 2*(a*d-b*c)],
        ![-2*(a*c-b*d),      -2*(a*d+b*c),  a^2+b^2-c^2-d^2]] i j) := by
  ext i j
  simp only [adjointMatrix, Matrix.of_apply, adjointAction2, su2Coords, su2OfQuat]
  fin_cases i <;> fin_cases j <;>
    simp [SpecialUnitaryGroup.SU2.T₁, SpecialUnitaryGroup.SU2.T₂,
          SpecialUnitaryGroup.SU2.T₃, Matrix.mul_apply, Fin.sum_univ_two,
          Matrix.conjTranspose_apply,
          Complex.mul_re, Complex.mul_im, Complex.add_re, Complex.add_im] <;>
    ring_nf <;> nlinarith

/-- The Frobenius norm squared of an orthogonal 3×3 matrix is 3. -/
private lemma frobenius_of_orthogonal (R : SpecialOrthogonalGroup 3) :
    ∑ i : Fin 3, ∑ j : Fin 3, R.val i j ^ 2 = 3 := by
  have hRRT : R.val * R.val.transpose = 1 := R.prop.1
  have : ∀ i : Fin 3, ∑ j : Fin 3, R.val i j ^ 2 = 1 := by
    intro i
    have h := congr_fun (congr_fun hRRT i) i
    simp only [Matrix.mul_apply, Matrix.transpose_apply, Matrix.one_apply_eq,
               Fin.sum_univ_three] at h
    rw [Fin.sum_univ_three]; simp only [sq]; linarith
  rw [Fin.sum_univ_three]; simp_rw [this]; norm_num

/-- For R ∈ SO(3), the sum of squared entries of the antisymmetric part
    equals (1 + trace)(3 - trace).
    Identity: (R₀₁-R₁₀)² + (R₀₂-R₂₀)² + (R₁₂-R₂₁)² = (1+tr)(3-tr) -/
private lemma antisym_sq_identity (R : SpecialOrthogonalGroup 3) :
    (R.val 0 1 - R.val 1 0) ^ 2 + (R.val 0 2 - R.val 2 0) ^ 2 +
    (R.val 1 2 - R.val 2 1) ^ 2 =
    (1 + (R.val 0 0 + R.val 1 1 + R.val 2 2)) *
    (3 - (R.val 0 0 + R.val 1 1 + R.val 2 2)) := by
  -- From orthogonality: ∑ij R²ij = 3 and trace(R²) = tr² - 2tr
  have hRRT : R.val * R.val.transpose = 1 := R.prop.1
  -- Row norms = 1
  have hrow0 : R.val 0 0 ^ 2 + R.val 0 1 ^ 2 + R.val 0 2 ^ 2 = 1 := by
    have h := congr_fun (congr_fun hRRT 0) 0
    simp [Matrix.mul_apply, Matrix.transpose_apply, Fin.sum_univ_three] at h
    simp only [sq]; linarith
  have hrow1 : R.val 1 0 ^ 2 + R.val 1 1 ^ 2 + R.val 1 2 ^ 2 = 1 := by
    have h := congr_fun (congr_fun hRRT 1) 1
    simp [Matrix.mul_apply, Matrix.transpose_apply, Fin.sum_univ_three] at h
    simp only [sq]; linarith
  have hrow2 : R.val 2 0 ^ 2 + R.val 2 1 ^ 2 + R.val 2 2 ^ 2 = 1 := by
    have h := congr_fun (congr_fun hRRT 2) 2
    simp [Matrix.mul_apply, Matrix.transpose_apply, Fin.sum_univ_three] at h
    simp only [sq]; linarith
  -- Row orthogonality
  have hort01 : R.val 0 0 * R.val 1 0 + R.val 0 1 * R.val 1 1 + R.val 0 2 * R.val 1 2 = 0 := by
    have h := congr_fun (congr_fun hRRT 0) 1
    simp [Matrix.mul_apply, Matrix.transpose_apply, Fin.sum_univ_three, Matrix.one_apply] at h
    linarith
  have hort02 : R.val 0 0 * R.val 2 0 + R.val 0 1 * R.val 2 1 + R.val 0 2 * R.val 2 2 = 0 := by
    have h := congr_fun (congr_fun hRRT 0) 2
    simp [Matrix.mul_apply, Matrix.transpose_apply, Fin.sum_univ_three, Matrix.one_apply] at h
    linarith
  have hort12 : R.val 1 0 * R.val 2 0 + R.val 1 1 * R.val 2 1 + R.val 1 2 * R.val 2 2 = 0 := by
    have h := congr_fun (congr_fun hRRT 1) 2
    simp [Matrix.mul_apply, Matrix.transpose_apply, Fin.sum_univ_three, Matrix.one_apply] at h
    linarith
  -- From R⁻¹ = Rᵀ and det(R)=1, the adjugate satisfies adj(R) = Rᵀ.
  -- This gives cofactor identities: R_{ii} = (minor at i,i).
  -- Equivalently: R₀₁R₁₀ = R₀₀R₁₁ - R₂₂ + (correction from det)
  -- Instead, we prove the identity by direct expansion using det(R)=1.
  have hdet := R.prop.2
  rw [Matrix.det_fin_three] at hdet
  -- From Cramer's rule / cofactor expansion:
  -- R⁻¹ = Rᵀ and det = 1 give: adj(R)ᵢⱼ = Rⱼᵢ
  -- In particular, the diagonal cofactors:
  have hRTR : R.val.transpose * R.val = 1 := mul_eq_one_comm.mp R.prop.1
  -- Extract cramer-type identities from the adjugate
  -- adj(R) = Rᵀ means: cofactor(i,j) = R(j,i)
  -- cofactor(2,2) = R₀₀R₁₁ - R₀₁R₁₀ → should equal R₂₂
  -- But this only holds up to signs from the full 3×3 determinant.
  -- Direct approach: compute the LHS-RHS difference and show it's 0 using all hypotheses
  have key : R.val 0 1 * R.val 1 0 + R.val 0 2 * R.val 2 0 + R.val 1 2 * R.val 2 1 =
      R.val 0 0 * R.val 1 1 + R.val 0 0 * R.val 2 2 + R.val 1 1 * R.val 2 2 -
      (R.val 0 0 + R.val 1 1 + R.val 2 2) := by
    -- This follows from the cofactor relations.
    -- From adj(R) = Rᵀ (since det=1):
    -- The (i,j) entry of adj(R) = (-1)^{i+j} * minor(j,i)
    -- For adj(R) = Rᵀ, we get:
    -- adj(R)(0,0) = R₁₁R₂₂-R₁₂R₂₁ = R₀₀
    -- adj(R)(1,1) = R₀₀R₂₂-R₀₂R₂₀ = R₁₁
    -- adj(R)(2,2) = R₀₀R₁₁-R₀₁R₁₀ = R₂₂
    -- Sum: R₀₁R₁₀+R₀₂R₂₀+R₁₂R₂₁ = R₀₀R₁₁+R₀₀R₂₂+R₁₁R₂₂ - (R₀₀+R₁₁+R₂₂)
    -- We derive these from the adjugate matrix identity.
    -- Since Lean doesn't have a direct adjugate API, we use Cramer's rule.
    -- Alternatively: from det(R-λI)=0 and Cayley-Hamilton, trace(R²) = tr² - 2·s₂
    -- where s₂ = sum of 2×2 principal minors. And s₂ = (tr²-trace(R²))/2.
    -- But we know trace(R²) = ∑ᵢ (R²)ᵢᵢ = ∑ᵢ∑ⱼ RᵢⱼRⱼᵢ.
    -- This sum = ∑ᵢ Rᵢᵢ² + 2∑_{i<j} RᵢⱼRⱼᵢ.
    -- And from Cayley-Hamilton for 3×3 with det=1:
    -- R³ - tr·R² + s₂·R - I = 0
    -- where s₂ = (tr² - tr(R²))/2 = (tr² - (∑Rᵢᵢ² + 2∑RᵢⱼRⱼᵢ))/2
    -- For orthogonal R: R² has (i,i) entry = ∑ⱼ RᵢⱼRⱼᵢ.
    -- trace(R²) = ∑ᵢⱼ RᵢⱼRⱼᵢ
    -- Also, from R·Rᵀ=I: ∑ⱼ Rᵢⱼ² = 1 (but this is ∑ⱼ RᵢⱼRᵢⱼ, not RᵢⱼRⱼᵢ)
    -- Let's use the adjugate identity directly.
    -- adj(R) · R = det(R) · I = I (since det=1)
    -- And adj(R) = Rᵀ (since R⁻¹ = Rᵀ and adj(R) = det(R)·R⁻¹)
    -- So the (2,2) entry of adj(R) = R₀₀R₁₁ - R₀₁R₁₀ = (Rᵀ)(2,2) = R₂₂
    -- Similarly for the other diagonal entries of adj.
    -- Let's extract these from det expansion.
    -- det(R) = R₀₀(R₁₁R₂₂-R₁₂R₂₁) - R₀₁(R₁₀R₂₂-R₁₂R₂₀) + R₀₂(R₁₀R₂₁-R₁₁R₂₀) = 1
    -- This is already in hdet.
    -- We also need: adj(R)ᵢᵢ = Rᵢᵢ, which translates to:
    -- R₁₁R₂₂ - R₁₂R₂₁ = R₀₀  ... (*)
    -- R₀₀R₂₂ - R₀₂R₂₀ = R₁₁  ... (**)
    -- R₀₀R₁₁ - R₀₁R₁₀ = R₂₂  ... (***)
    -- These follow from adj(R) = Rᵀ, which follows from det(R)·R⁻¹ = adj(R) and R⁻¹=Rᵀ.
    -- Since adj(R) = det(R)·R⁻¹ = Rᵀ, we have:
    -- cramerMap R i j = Rᵀ i j, i.e., the (i,j) cofactor of R = R(j,i).
    -- For Lean, let's prove (*), (**), (***) from R·Rᵀ = I.
    -- Actually, these are the diagonal entries of adj(R) = Rᵀ.
    -- But proving adj(R) = Rᵀ requires all 9 entries...
    -- Simpler: prove (*), (**), (***) directly from R·Rᵀ = I and det = 1.
    -- (*): R₁₁R₂₂ - R₁₂R₂₁ = R₀₀
    -- From the determinant: det = R₀₀(R₁₁R₂₂-R₁₂R₂₁) - R₀₁(R₁₀R₂₂-R₁₂R₂₀) + R₀₂(R₁₀R₂₁-R₁₁R₂₀) = 1
    -- If we set x = R₁₁R₂₂-R₁₂R₂₁, then det = R₀₀·x - R₀₁(...) + R₀₂(...) = 1
    -- We need additional equations. From row 0 norm: R₀₀²+R₀₁²+R₀₂² = 1
    -- And orthogonality with rows 1,2.
    -- This is getting too involved. Let me just use polyrith or prove it differently.
    -- APPROACH: use nlinarith with all 6 orthogonality relations + 3 row norms + det
    -- Use Mathlib's adjugate machinery: adj(R) = Rᵀ since det(R) = 1 and R⁻¹ = Rᵀ.
    -- From mul_adjugate: R * adj(R) = det(R) • I = 1 • I = I.
    -- From R * Rᵀ = I. By uniqueness of right inverse: adj(R) = Rᵀ.
    -- Then the diagonal entries of adj(R) give the cofactor identities.
    have hadj_eq : R.val.adjugate = R.val.transpose := by
      have h1 : R.val * R.val.adjugate = 1 := by
        have := Matrix.mul_adjugate R.val
        rw [R.prop.2, one_smul] at this; exact this
      have h2 : R.val.transpose * R.val = 1 := mul_eq_one_comm.mp R.prop.1
      -- Rᵀ * (R * adj(R)) = Rᵀ * I = Rᵀ
      -- (Rᵀ * R) * adj(R) = adj(R)
      calc R.val.adjugate = 1 * R.val.adjugate := (Matrix.one_mul _).symm
        _ = (R.val.transpose * R.val) * R.val.adjugate := by rw [h2]
        _ = R.val.transpose * (R.val * R.val.adjugate) := by rw [Matrix.mul_assoc]
        _ = R.val.transpose * 1 := by rw [h1]
        _ = R.val.transpose := Matrix.mul_one _
    -- Extract the three cofactor identities from adj(R)ᵢᵢ = Rᵢᵢ
    -- adj(R) is computed by adjugate_fin_three
    have hadj := Matrix.adjugate_fin_three R.val
    -- The (0,0) entry of adj(R): R₁₁R₂₂ - R₁₂R₂₁ = R₀₀
    have hcof00 : R.val 1 1 * R.val 2 2 - R.val 1 2 * R.val 2 1 = R.val 0 0 := by
      have h := congr_fun (congr_fun hadj_eq 0) 0
      rw [hadj] at h
      simp [Matrix.transpose_apply] at h; linarith
    -- The (1,1) entry: R₀₀R₂₂ - R₀₂R₂₀ = R₁₁
    have hcof11 : R.val 0 0 * R.val 2 2 - R.val 0 2 * R.val 2 0 = R.val 1 1 := by
      have h := congr_fun (congr_fun hadj_eq 1) 1
      rw [hadj] at h
      simp [Matrix.transpose_apply] at h; linarith
    -- The (2,2) entry: R₀₀R₁₁ - R₀₁R₁₀ = R₂₂
    have hcof22 : R.val 0 0 * R.val 1 1 - R.val 0 1 * R.val 1 0 = R.val 2 2 := by
      have h := congr_fun (congr_fun hadj_eq 2) 2
      rw [hadj] at h
      simp [Matrix.transpose_apply] at h; linarith
    -- Sum the three cofactor identities to get the key
    linarith
  -- Now the identity follows from key + row norms
  nlinarith [sq_nonneg (R.val 0 0 + R.val 1 1 + R.val 2 2)]

/-- Trace of SO(3) elements is bounded: -1 ≤ trace(R) ≤ 3. -/
private lemma trace_bound (R : SpecialOrthogonalGroup 3) :
    -1 ≤ R.val 0 0 + R.val 1 1 + R.val 2 2 ∧
    R.val 0 0 + R.val 1 1 + R.val 2 2 ≤ 3 := by
  have h := antisym_sq_identity R
  constructor
  · nlinarith [sq_nonneg (R.val 0 1 - R.val 1 0), sq_nonneg (R.val 0 2 - R.val 2 0),
               sq_nonneg (R.val 1 2 - R.val 2 1)]
  · have hRRT : R.val * R.val.transpose = 1 := R.prop.1
    have hrow0 : R.val 0 0 ^ 2 + R.val 0 1 ^ 2 + R.val 0 2 ^ 2 = 1 := by
      have h := congr_fun (congr_fun hRRT 0) 0
      simp [Matrix.mul_apply, Matrix.transpose_apply, Fin.sum_univ_three] at h
      simp only [sq]; linarith
    have hrow1 : R.val 1 0 ^ 2 + R.val 1 1 ^ 2 + R.val 1 2 ^ 2 = 1 := by
      have h := congr_fun (congr_fun hRRT 1) 1
      simp [Matrix.mul_apply, Matrix.transpose_apply, Fin.sum_univ_three] at h
      simp only [sq]; linarith
    have hrow2 : R.val 2 0 ^ 2 + R.val 2 1 ^ 2 + R.val 2 2 ^ 2 = 1 := by
      have h := congr_fun (congr_fun hRRT 2) 2
      simp [Matrix.mul_apply, Matrix.transpose_apply, Fin.sum_univ_three] at h
      simp only [sq]; linarith
    nlinarith [sq_nonneg (R.val 0 0 - 1), sq_nonneg (R.val 1 1 - 1), sq_nonneg (R.val 2 2 - 1)]

set_option maxHeartbeats 1600000 in
/-- For R ∈ SO(3) with 1 + trace(R) > 0, construct the SU(2) preimage. -/
lemma surj_of_trace_pos (R : SpecialOrthogonalGroup 3)
    (htr : 0 < 1 + R.val 0 0 + R.val 1 1 + R.val 2 2) :
    R ∈ Set.range SU2_to_SO3 := by
  set tr := R.val 0 0 + R.val 1 1 + R.val 2 2
  -- Define quaternion coordinates
  set a := Real.sqrt ((1 + tr) / 4) with ha_def
  have ha_pos : 0 < a := Real.sqrt_pos_of_pos (by linarith)
  have ha_sq : a ^ 2 = (1 + tr) / 4 := Real.sq_sqrt (by linarith)
  set b := (R.val 0 1 - R.val 1 0) / (4 * a) with hb_def
  set c := (R.val 0 2 - R.val 2 0) / (4 * a) with hc_def
  set d := (R.val 1 2 - R.val 2 1) / (4 * a) with hd_def
  -- Prove a² + b² + c² + d² = 1
  have hunit : a ^ 2 + b ^ 2 + c ^ 2 + d ^ 2 = 1 := by
    rw [ha_sq, hb_def, hc_def, hd_def]
    have ha4 : (4 * a) ^ 2 = 4 * (1 + tr) := by nlinarith [ha_sq]
    have ha4_ne : (4 * a) ≠ 0 := by positivity
    field_simp
    have h := antisym_sq_identity R
    nlinarith [ha_sq]
  -- Construct the SU(2) element
  set U := su2OfQuat a b c d hunit
  -- Show SU2_to_SO3 U = R, i.e., adjointMatrix U = R.val
  suffices h : adjointMatrix U = R.val from
    ⟨U, Subtype.ext h⟩
  rw [adjointMatrix_su2OfQuat]
  -- Extract orthogonality relations
  have hRRT : R.val * R.val.transpose = 1 := R.prop.1
  have hrow0 : R.val 0 0^2 + R.val 0 1^2 + R.val 0 2^2 = 1 := by
    have h := congr_fun (congr_fun hRRT 0) 0
    simp [Matrix.mul_apply, Matrix.transpose_apply, Fin.sum_univ_three] at h
    simp only [sq]; linarith
  have hrow1 : R.val 1 0^2 + R.val 1 1^2 + R.val 1 2^2 = 1 := by
    have h := congr_fun (congr_fun hRRT 1) 1
    simp [Matrix.mul_apply, Matrix.transpose_apply, Fin.sum_univ_three] at h
    simp only [sq]; linarith
  have hrow2 : R.val 2 0^2 + R.val 2 1^2 + R.val 2 2^2 = 1 := by
    have h := congr_fun (congr_fun hRRT 2) 2
    simp [Matrix.mul_apply, Matrix.transpose_apply, Fin.sum_univ_three] at h
    simp only [sq]; linarith
  -- Cofactor identities from adj(R) = Rᵀ
  have hRTR : R.val.transpose * R.val = 1 := mul_eq_one_comm.mp R.prop.1
  have hadj_eq : R.val.adjugate = R.val.transpose := by
    have h1 : R.val * R.val.adjugate = 1 := by
      have := Matrix.mul_adjugate R.val; rw [R.prop.2, one_smul] at this; exact this
    calc R.val.adjugate = 1 * R.val.adjugate := (Matrix.one_mul _).symm
      _ = (R.val.transpose * R.val) * R.val.adjugate := by rw [hRTR]
      _ = R.val.transpose * (R.val * R.val.adjugate) := by rw [Matrix.mul_assoc]
      _ = R.val.transpose * 1 := by rw [h1]
      _ = R.val.transpose := Matrix.mul_one _
  have hadj := Matrix.adjugate_fin_three R.val
  -- Extract all cofactor identities from hadj_eq: adj(R) = Rᵀ entry by entry
  -- Using: adj(R)(i,j) = Rᵀ(i,j) = R(j,i)
  -- adj_fin_three gives explicit formulas for the 9 entries
  have hcofs : ∀ i j : Fin 3,
      (Matrix.adjugate R.val) i j = R.val j i := by
    intros i j
    have h := congr_fun (congr_fun hadj_eq i) j
    rw [Matrix.transpose_apply] at h; exact h
  -- Now extract the specific cofactor identities we need
  -- For the diagonal: adj(k,k) = R(k,k)
  -- adj(0,0) = R₁₁R₂₂ - R₁₂R₂₁ = R₀₀
  have hcof00 : R.val 1 1 * R.val 2 2 - R.val 1 2 * R.val 2 1 = R.val 0 0 := by
    have h := hcofs 0 0; rw [hadj] at h
    simp at h; linarith
  have hcof11 : R.val 0 0 * R.val 2 2 - R.val 0 2 * R.val 2 0 = R.val 1 1 := by
    have h := hcofs 1 1; rw [hadj] at h
    simp at h; linarith
  have hcof22 : R.val 0 0 * R.val 1 1 - R.val 0 1 * R.val 1 0 = R.val 2 2 := by
    have h := hcofs 2 2; rw [hadj] at h
    simp at h; linarith
  -- Extract the 6 off-diagonal cofactor identities from adj(R) = Rᵀ
  -- adj(0,1) = R(1,0)
  have hcof01 : -(R.val 0 1 * R.val 2 2) + R.val 0 2 * R.val 2 1 = R.val 1 0 := by
    have h := hcofs 0 1; rw [hadj] at h; simp at h; linarith
  -- adj(0,2) = R(2,0)
  have hcof02 : R.val 0 1 * R.val 1 2 - R.val 0 2 * R.val 1 1 = R.val 2 0 := by
    have h := hcofs 0 2; rw [hadj] at h; simp at h; linarith
  -- adj(1,0) = R(0,1)
  have hcof10 : -(R.val 1 0 * R.val 2 2) + R.val 1 2 * R.val 2 0 = R.val 0 1 := by
    have h := hcofs 1 0; rw [hadj] at h; simp at h; linarith
  -- adj(1,2) = R(2,1)
  have hcof12 : -(R.val 0 0 * R.val 1 2) + R.val 0 2 * R.val 1 0 = R.val 2 1 := by
    have h := hcofs 1 2; rw [hadj] at h; simp at h; linarith
  -- adj(2,0) = R(0,2)
  have hcof20 : R.val 1 0 * R.val 2 1 - R.val 1 1 * R.val 2 0 = R.val 0 2 := by
    have h := hcofs 2 0; rw [hadj] at h; simp at h; linarith
  -- adj(2,1) = R(1,2)
  have hcof21 : -(R.val 0 0 * R.val 2 1) + R.val 0 1 * R.val 2 0 = R.val 1 2 := by
    have h := hcofs 2 1; rw [hadj] at h; simp at h; linarith
  -- Column orthogonality from RᵀR = I
  have hort01c : R.val 0 0 * R.val 0 1 + R.val 1 0 * R.val 1 1 + R.val 2 0 * R.val 2 1 = 0 := by
    have h := congr_fun (congr_fun hRTR 0) 1
    simp [Matrix.mul_apply, Matrix.transpose_apply, Fin.sum_univ_three, Matrix.one_apply] at h
    linarith
  have hort02c : R.val 0 0 * R.val 0 2 + R.val 1 0 * R.val 1 2 + R.val 2 0 * R.val 2 2 = 0 := by
    have h := congr_fun (congr_fun hRTR 0) 2
    simp [Matrix.mul_apply, Matrix.transpose_apply, Fin.sum_univ_three, Matrix.one_apply] at h
    linarith
  have hort12c : R.val 0 1 * R.val 0 2 + R.val 1 1 * R.val 1 2 + R.val 2 1 * R.val 2 2 = 0 := by
    have h := congr_fun (congr_fun hRTR 1) 2
    simp [Matrix.mul_apply, Matrix.transpose_apply, Fin.sum_univ_three, Matrix.one_apply] at h
    linarith
  -- Column norms from RᵀR = I
  have hcol0 : R.val 0 0 ^ 2 + R.val 1 0 ^ 2 + R.val 2 0 ^ 2 = 1 := by
    have h := congr_fun (congr_fun hRTR 0) 0
    simp [Matrix.mul_apply, Matrix.transpose_apply, Fin.sum_univ_three] at h
    simp only [sq]; linarith
  have hcol1 : R.val 0 1 ^ 2 + R.val 1 1 ^ 2 + R.val 2 1 ^ 2 = 1 := by
    have h := congr_fun (congr_fun hRTR 1) 1
    simp [Matrix.mul_apply, Matrix.transpose_apply, Fin.sum_univ_three] at h
    simp only [sq]; linarith
  have hcol2 : R.val 0 2 ^ 2 + R.val 1 2 ^ 2 + R.val 2 2 ^ 2 = 1 := by
    have h := congr_fun (congr_fun hRTR 2) 2
    simp [Matrix.mul_apply, Matrix.transpose_apply, Fin.sum_univ_three] at h
    simp only [sq]; linarith
  -- Row orthogonality from RRᵀ = I
  have hort01r : R.val 0 0 * R.val 1 0 + R.val 0 1 * R.val 1 1 + R.val 0 2 * R.val 1 2 = 0 := by
    have h := congr_fun (congr_fun hRRT 0) 1
    simp [Matrix.mul_apply, Matrix.transpose_apply, Fin.sum_univ_three, Matrix.one_apply] at h
    linarith
  have hort02r : R.val 0 0 * R.val 2 0 + R.val 0 1 * R.val 2 1 + R.val 0 2 * R.val 2 2 = 0 := by
    have h := congr_fun (congr_fun hRRT 0) 2
    simp [Matrix.mul_apply, Matrix.transpose_apply, Fin.sum_univ_three, Matrix.one_apply] at h
    linarith
  have hort12r : R.val 1 0 * R.val 2 0 + R.val 1 1 * R.val 2 1 + R.val 1 2 * R.val 2 2 = 0 := by
    have h := congr_fun (congr_fun hRRT 1) 2
    simp [Matrix.mul_apply, Matrix.transpose_apply, Fin.sum_univ_three, Matrix.one_apply] at h
    linarith
  -- Key: a ≠ 0, so we can clear denominators
  have ha_ne : a ≠ 0 := ne_of_gt ha_pos
  have h4a_ne : (4 * a) ≠ 0 := by positivity
  have h4a_sq : (4 * a) ^ 2 = 4 * (1 + tr) := by
    have := ha_sq; ring_nf; ring_nf at this; linarith
  -- Precompute key products (a cancels in a*b, a*c, a*d)
  have hab : a * b = (R.val 0 1 - R.val 1 0) / 4 := by
    rw [hb_def]; field_simp
  have hac : a * c = (R.val 0 2 - R.val 2 0) / 4 := by
    rw [hc_def]; field_simp
  have had' : a * d = (R.val 1 2 - R.val 2 1) / 4 := by
    rw [hd_def]; field_simp
  -- b², c², d² in terms of a² and R entries
  have hb_sq : b ^ 2 = (R.val 0 1 - R.val 1 0) ^ 2 / (4 * a) ^ 2 := by
    rw [hb_def]; ring
  have hc_sq : c ^ 2 = (R.val 0 2 - R.val 2 0) ^ 2 / (4 * a) ^ 2 := by
    rw [hc_def]; ring
  have hd_sq : d ^ 2 = (R.val 1 2 - R.val 2 1) ^ 2 / (4 * a) ^ 2 := by
    rw [hd_def]; ring
  -- Product c*d (denominator is (4a)² = 4(1+tr))
  have hcd : c * d = (R.val 0 2 - R.val 2 0) * (R.val 1 2 - R.val 2 1) / (4 * a) ^ 2 := by
    rw [hc_def, hd_def]; ring
  have hbc : b * c = (R.val 0 1 - R.val 1 0) * (R.val 0 2 - R.val 2 0) / (4 * a) ^ 2 := by
    rw [hb_def, hc_def]; ring
  have hbd : b * d = (R.val 0 1 - R.val 1 0) * (R.val 1 2 - R.val 2 1) / (4 * a) ^ 2 := by
    rw [hb_def, hd_def]; ring
  have hdet := R.prop.2
  rw [Matrix.det_fin_three] at hdet
  have htr_pos : 0 < 1 + tr := by linarith
  -- Verify entry by entry
  ext i j; fin_cases i <;> fin_cases j <;> simp only [Matrix.of_apply]
  -- Entry (0,0): a²+d²-b²-c² = R₀₀
  · -- First establish pure R-entry identity (no a,b,c,d)
    -- tr²-1+(R₁₂-R₂₁)² = 2R₀₀(1+tr), derived from hcol0+hrow1+hrow2+hcof00
    have hR12R21 : R.val 1 2 * R.val 2 1 = R.val 1 1 * R.val 2 2 - R.val 0 0 := by
      linarith [hcof00]
    have hpure : tr ^ 2 - 1 + (R.val 1 2 - R.val 2 1) ^ 2 = 2 * R.val 0 0 * (1 + tr) := by
      -- Expand (R₁₂-R₂₁)² using hR12R21, hrow1, hrow2.
      -- Then use hcol0 (R₀₀²+R₁₀²+R₂₀²=1) to finish.
      have hR12sq : R.val 1 2 ^ 2 = 1 - R.val 1 1 ^ 2 - R.val 1 0 ^ 2 := by linarith [hrow1]
      have hR21sq : R.val 2 1 ^ 2 = 1 - R.val 2 2 ^ 2 - R.val 2 0 ^ 2 := by linarith [hrow2]
      have hcol0' : R.val 1 0 ^ 2 + R.val 2 0 ^ 2 = 1 - R.val 0 0 ^ 2 := by linarith [hcol0]
      -- (R₁₂-R₂₁)² = R₁₂²+R₂₁²-2R₁₂R₂₁
      -- = (1-R₁₁²-R₁₀²)+(1-R₂₂²-R₂₀²)-2(R₁₁R₂₂-R₀₀)
      -- = 2+2R₀₀-R₁₁²-R₂₂²-2R₁₁R₂₂-(R₁₀²+R₂₀²)
      -- = 2+2R₀₀-(R₁₁+R₂₂)²-(1-R₀₀²)
      -- = 1+2R₀₀+R₀₀²-(R₁₁+R₂₂)²
      -- = (1+R₀₀)²-(R₁₁+R₂₂)²
      have hR12R21_exp : (R.val 1 2 - R.val 2 1) ^ 2 =
          (1 + R.val 0 0) ^ 2 - (R.val 1 1 + R.val 2 2) ^ 2 := by
        -- (R₁₂-R₂₁)² = R₁₂²+R₂₁²-2R₁₂R₂₁
        -- = (1-R₁₁²-R₁₀²) + (1-R₂₂²-R₂₀²) - 2(R₁₁R₂₂-R₀₀) [by hR12sq,hR21sq,hR12R21]
        -- = 2+2R₀₀-R₁₁²-R₂₂²-2R₁₁R₂₂-(R₁₀²+R₂₀²) [expand]
        -- = 2+2R₀₀-(R₁₁+R₂₂)²-(1-R₀₀²)        [by hcol0']
        -- = 1+2R₀₀+R₀₀²-(R₁₁+R₂₂)²
        -- = (1+R₀₀)²-(R₁₁+R₂₂)²
        -- Certificate: 1*hR12sq + 1*hR21sq + (-2)*hR12R21 + (-1)*hcol0'
        -- residual after substituting should be 0 by ring
        linear_combination hR12sq + hR21sq - 2 * hR12R21 - hcol0'
      -- Now: tr²-1+(1+R₀₀)²-(R₁₁+R₂₂)² = 2R₀₀(1+tr)
      -- tr=(R₀₀+R₁₁+R₂₂), so R₁₁+R₂₂=tr-R₀₀
      -- tr²-1+(1+R₀₀)²-(tr-R₀₀)²
      -- = tr²-1+1+2R₀₀+R₀₀²-tr²+2trR₀₀-R₀₀²
      -- = 2R₀₀+2trR₀₀ = 2R₀₀(1+tr) ✓
      rw [hR12R21_exp]; ring
    -- Now connect back: 2a²+2d²-1 = R₀₀
    -- Use hunit, ha_sq, had'
    have h2 : a ^ 2 + d ^ 2 - b ^ 2 - c ^ 2 = 2 * a ^ 2 + 2 * d ^ 2 - 1 := by linarith [hunit]
    rw [h2]
    -- Multiply by 4a² (positive): 8a⁴+8a²d²-4a² = 4a²R₀₀
    -- Using a⁴=(a²)²=((1+tr)/4)² and a²d²=(ad)²=((R₁₂-R₂₁)/4)²
    have ha2_ne : a ^ 2 ≠ 0 := by positivity
    suffices hmul : (2 * a ^ 2 + 2 * d ^ 2 - 1) * (4 * a ^ 2) = R.val 0 0 * (4 * a ^ 2) by
      have h4a2_ne : 4 * a ^ 2 ≠ 0 := by positivity
      exact mul_right_cancel₀ h4a2_ne hmul
    -- 8a⁴ + 8a²d² - 4a² = 4a²R₀₀
    -- = 8(a²)² + 8(ad)² - 4a²
    -- Using a²=(1+tr)/4: 8((1+tr)/4)² + 8((R₁₂-R₂₁)/4)² - (1+tr)
    -- = (1+tr)²/2 + (R₁₂-R₂₁)²/2 - (1+tr) = (1+tr)R₀₀
    -- i.e., (1+tr)² + (R₁₂-R₂₁)² - 2(1+tr) = 2(1+tr)R₀₀
    -- i.e., tr²+2tr+1+(R₁₂-R₂₁)²-2-2tr = 2R₀₀+2R₀₀tr
    -- i.e., tr²-1+(R₁₂-R₂₁)² = 2R₀₀(1+tr) ← this is hpure!
    -- Goal: (2a²+2d²-1)*4a² = R₀₀*4a²
    -- = 8a⁴+8a²d²-4a²  =  4a²R₀₀
    -- = 8(a²)²+8(ad)²-4a²  (since a²d²=(ad)²)
    -- Using ha_sq (a²=(1+tr)/4) and had' (ad=(R₁₂-R₂₁)/4):
    -- a⁴ = ((1+tr)/4)², (ad)² = ((R₁₂-R₂₁)/4)²
    -- LHS = 8((1+tr)/4)² + 8((R₁₂-R₂₁)/4)² - (1+tr)
    --     = (1+tr)²/2 + (R₁₂-R₂₁)²/2 - (1+tr)
    -- RHS = (1+tr)R₀₀
    -- So need: (1+tr)²+(R₁₂-R₂₁)²-2(1+tr) = 2(1+tr)R₀₀
    -- i.e., tr²-1+(R₁₂-R₂₁)² = 2(1+tr)R₀₀  ← hpure!
    -- Use linear_combination with the coefficient: (1/2)*hpure + 2*ha_sq*ha_sq + ...
    -- Actually just expand everything and use linear_combination:
    -- hmul: (2a²+2d²-1)*4a² = R₀₀*4a²
    -- ⟺  8a⁴+8a²d²-4a² - 4a²R₀₀ = 0
    -- Certificate:
    -- ha_sq: a² = (1+tr)/4  ⟹ 4a² = 1+tr ⟹ 4a²-(1+tr) = 0
    -- had': a*d = (R₁₂-R₂₁)/4  ⟹ 4ad-(R₁₂-R₂₁) = 0
    -- hpure: tr²-1+(R₁₂-R₂₁)²-2R₀₀(1+tr) = 0
    -- We need: 8a⁴+8a²d²-4a²-4a²R₀₀ = 0
    -- = 8a⁴+8(ad)²-4a²(1+R₀₀)
    -- Using 4a² = 1+tr:
    -- = 2(1+tr)·a²+8(ad)²-(1+tr)(1+R₀₀)  [since 8a⁴=8a²·a²=2·4a²·a²=2(1+tr)a²]
    -- Actually 8a⁴ = 8a²·a² = 2·(4a²)·a² = 2(1+tr)·a² = 2·(1+tr)·(1+tr)/4 = (1+tr)²/2
    -- And 8(ad)² = 8·(R₁₂-R₂₁)²/16 = (R₁₂-R₂₁)²/2
    -- And 4a²(1+R₀₀) = (1+tr)(1+R₀₀)
    -- So: (1+tr)²/2+(R₁₂-R₂₁)²/2-(1+tr)(1+R₀₀) = 0
    -- ⟺ (1+tr)²+(R₁₂-R₂₁)²-2(1+tr)(1+R₀₀) = 0
    -- ⟺ (1+tr)²-2(1+tr)+(R₁₂-R₂₁)²-2(1+tr)R₀₀ = 0
    -- ⟺ (1+tr)(tr-1)+(R₁₂-R₂₁)²-2R₀₀(1+tr) = 0
    -- ⟺ tr²-1+(R₁₂-R₂₁)²-2R₀₀(1+tr) = 0
    -- Which is exactly hpure rearranged. ✓
    -- Certificate: 2*a²*ha_sq + 2*had'² + (-1-R₀₀)*ha_sq + ... too complex for linear_combination
    -- Simpler: just prove it numerically
    have h4a2 : 4 * a ^ 2 = 1 + tr := by linarith [ha_sq]
    have had2 : (a * d) ^ 2 = (R.val 1 2 - R.val 2 1) ^ 2 / 16 := by
      rw [had']; ring
    -- Now: 8a⁴+8(ad)²-4a² - 4a²R₀₀ = 0
    -- = 2·(4a²)·a² + 8(ad)² - (4a²) - (4a²)R₀₀
    -- = 2(1+tr)·(1+tr)/4 + (R₁₂-R₂₁)²/2 - (1+tr) - (1+tr)R₀₀
    -- = (1+tr)²/2 + (R₁₂-R₂₁)²/2 - (1+tr)(1+R₀₀)
    -- = [(1+tr)²+(R₁₂-R₂₁)²-2(1+tr)(1+R₀₀)] / 2
    -- = [tr²-1+(R₁₂-R₂₁)²-2R₀₀(1+tr)] / 2  [since (1+tr)²-2(1+tr)=tr²-1]
    -- = hpure/2 = 0. ✓
    -- So: linear_combination should work with: 2*a²*ha_sq + ... hmm
    -- Direct calculation:
    -- (2a²+2d²-1)*4a² = 8a⁴+8a²d²-4a²
    -- = 2*(4a²)*a² + 8(ad)² - 4a²
    -- = 2*(1+tr)*((1+tr)/4) + 8*(R₁₂-R₂₁)²/16 - (1+tr)  [using h4a2, ha_sq, had2]
    -- = (1+tr)²/2 + (R₁₂-R₂₁)²/2 - (1+tr)
    -- And R₀₀*4a² = R₀₀*(1+tr) [using h4a2]
    -- So need: (1+tr)²/2+(R₁₂-R₂₁)²/2-(1+tr) = R₀₀(1+tr)
    -- i.e., (1+tr)²+(R₁₂-R₂₁)²-2(1+tr) = 2R₀₀(1+tr)
    -- i.e., tr²+2tr+1+(R₁₂-R₂₁)²-2-2tr = 2R₀₀(1+tr)
    -- i.e., tr²-1+(R₁₂-R₂₁)² = 2R₀₀(1+tr) ← hpure ✓
    -- a^4 = (a^2)^2 = ((1+tr)/4)^2
    have ha4 : a ^ 4 = (1 + tr) ^ 2 / 16 := by
      have h := ha_sq
      have h2 : a ^ 4 = a ^ 2 * a ^ 2 := by ring
      rw [h2, h]; ring
    -- d²*a² = (a*d)^2 = ((R₁₂-R₂₁)/4)^2 = (R₁₂-R₂₁)^2/16
    have hda2 : d ^ 2 * a ^ 2 = (R.val 1 2 - R.val 2 1) ^ 2 / 16 := by
      have h1 : d ^ 2 * a ^ 2 = (a * d) ^ 2 := by ring
      rw [h1, had']; ring
    -- Goal: hmul : (2*a²+2*d²-1)*4a² = R₀₀*4a²
    -- ⟺ 8a⁴+8d²a²-4a² = 4a²R₀₀
    -- Using ha4, hda2, h4a2:
    -- 8*(1+tr)²/16 + 8*(R₁₂-R₂₁)²/16 - (1+tr) = (1+tr)*R₀₀
    -- (1+tr)²/2 + (R₁₂-R₂₁)²/2 - (1+tr) = (1+tr)*R₀₀
    -- Multiply by 2: (1+tr)²+(R₁₂-R₂₁)²-2(1+tr) = 2(1+tr)*R₀₀
    -- = tr²-1+(R₁₂-R₂₁)² = 2R₀₀(1+tr) ← hpure
    -- Use linear_combination to combine the hypotheses
    linear_combination 8 * ha4 + 8 * hda2 - h4a2 - h4a2 * R.val 0 0 + (1/2) * hpure
  -- Entry (0,1): 2*(a*b - c*d) = R₀₁
  · -- Multiply by 4a² = (1+tr), use hab and hcd
    have h4a2 : 4 * a ^ 2 = 1 + tr := by linarith [ha_sq]
    have hcda2 : c * d * a ^ 2 = (R.val 0 2 - R.val 2 0) * (R.val 1 2 - R.val 2 1) / 16 := by
      have : c * d * a ^ 2 = (a * c) * (a * d) := by ring
      rw [this, hac, had']; ring
    -- Pure R identity: -(R₀₁+R₁₀)(1+tr) = (R₀₂-R₂₀)(R₁₂-R₂₁)
    have hpure : -(R.val 0 1 + R.val 1 0) * (1 + tr) =
        (R.val 0 2 - R.val 2 0) * (R.val 1 2 - R.val 2 1) := by
      -- Expand products using orthogonality and cofactors:
      -- R₀₂R₁₂ = -(R₀₀R₁₀+R₀₁R₁₁)  [from hort01r]
      -- R₂₀R₂₁ = -(R₀₀R₀₁+R₁₀R₁₁)  [from hort01c]
      -- R₀₂R₂₁ = R₁₀+R₀₁R₂₂         [from hcof01]
      -- R₁₂R₂₀ = R₀₁+R₁₀R₂₂         [from hcof10]
      have h1 : R.val 0 2 * R.val 1 2 = -(R.val 0 0 * R.val 1 0 + R.val 0 1 * R.val 1 1) := by linarith [hort01r]
      have h2 : R.val 2 0 * R.val 2 1 = -(R.val 0 0 * R.val 0 1 + R.val 1 0 * R.val 1 1) := by linarith [hort01c]
      have h3 : R.val 0 2 * R.val 2 1 = R.val 1 0 + R.val 0 1 * R.val 2 2 := by linarith [hcof01]
      have h4 : R.val 1 2 * R.val 2 0 = R.val 0 1 + R.val 1 0 * R.val 2 2 := by linarith [hcof10]
      -- (R₀₂-R₂₀)(R₁₂-R₂₁) = h1.rhs - h3.rhs - h4.rhs + h2.rhs
      -- = -(R₀₀+R₁₁+R₂₂)(R₀₁+R₁₀) - (R₀₁+R₁₀)
      -- = -(1+tr)(R₀₁+R₁₀) ... verified by hand
      have hexp : (R.val 0 2 - R.val 2 0) * (R.val 1 2 - R.val 2 1) =
          R.val 0 2 * R.val 1 2 - R.val 0 2 * R.val 2 1 -
          R.val 2 0 * R.val 1 2 + R.val 2 0 * R.val 2 1 := by ring
      rw [hexp]; linarith [h1, h2, h3, h4]
    -- Connect: 2(ab-cd)*4a² = R₀₁*4a²
    have ha2_ne : (4 : ℝ) * a ^ 2 ≠ 0 := by positivity
    suffices hmul : 2 * (a * b - c * d) * (4 * a ^ 2) = R.val 0 1 * (4 * a ^ 2) from
      mul_right_cancel₀ ha2_ne hmul
    -- LHS = 8a²(ab) - 8a²(cd) = 2(1+tr)(R₀₁-R₁₀)/4 - 8*hcda2
    --      = (1+tr)(R₀₁-R₁₀)/2 - (R₀₂-R₂₀)(R₁₂-R₂₁)/2
    -- RHS = (1+tr)R₀₁
    -- Need: (1+tr)(R₀₁-R₁₀)-(R₀₂-R₂₀)(R₁₂-R₂₁) = 2(1+tr)R₀₁
    -- i.e., -(1+tr)(R₀₁+R₁₀)-(R₀₂-R₂₀)(R₁₂-R₂₁) = 0 ... wait
    -- i.e., (1+tr)(R₀₁-R₁₀)-(R₀₂-R₂₀)(R₁₂-R₂₁)-2(1+tr)R₀₁ = 0
    -- = -(1+tr)(R₀₁+R₁₀)-(R₀₂-R₂₀)(R₁₂-R₂₁) = 0
    -- = -(1+tr)(R₀₁+R₁₀) = (R₀₂-R₂₀)(R₁₂-R₂₁) ← hpure
    -- Goal: 2*(a*b-c*d)*(4*a²) = R₀₁*(4*a²)
    -- a*b = (R₀₁-R₁₀)/4, c*d = (R₀₂-R₂₀)(R₁₂-R₂₁)/(16a²)
    -- 2*a*b = (R₀₁-R₁₀)/2
    -- 2*c*d = (R₀₂-R₂₀)(R₁₂-R₂₁)/(8a²) = (R₀₂-R₂₀)(R₁₂-R₂₁)/(2(1+tr))
    -- So 2(ab-cd) = (R₀₁-R₁₀)/2 - (R₀₂-R₂₀)(R₁₂-R₂₁)/(2(1+tr))
    -- Multiply by 4a² = 1+tr:
    -- = (R₀₁-R₁₀)(1+tr)/2 - (R₀₂-R₂₀)(R₁₂-R₂₁)/2
    -- Need this = R₀₁(1+tr)
    -- i.e., (R₀₁-R₁₀)(1+tr) - (R₀₂-R₂₀)(R₁₂-R₂₁) = 2R₀₁(1+tr)
    -- i.e., -(R₀₁+R₁₀)(1+tr) = (R₀₂-R₂₀)(R₁₂-R₂₁) ← hpure
    -- Direct: suffices to show (2*(a*b-c*d) - R₀₁) * (4*a²) = 0
    -- Since 4*a² > 0, suffices 2*(a*b-c*d) - R₀₁ = 0
    -- But we already have 2(ab-cd) expressed in terms of R and tr.
    -- Alternative: show 2(ab-cd) = R₀₁ directly.
    -- 2ab = (R₀₁-R₁₀)/2
    -- 2cd = (R₀₂-R₂₀)(R₁₂-R₂₁)/(8a²)
    -- 2(ab-cd) = (R₀₁-R₁₀)/2 - (R₀₂-R₂₀)(R₁₂-R₂₁)/(8a²)
    -- = [(R₀₁-R₁₀)·4a² - (R₀₂-R₂₀)(R₁₂-R₂₁)] / (8a²)
    -- = [(R₀₁-R₁₀)(1+tr) - (R₀₂-R₂₀)(R₁₂-R₂₁)] / (2(1+tr))
    -- Using hpure: (R₀₂-R₂₀)(R₁₂-R₂₁) = -(R₀₁+R₁₀)(1+tr)
    -- = [(R₀₁-R₁₀)(1+tr) + (R₀₁+R₁₀)(1+tr)] / (2(1+tr))
    -- = [2R₀₁(1+tr)] / (2(1+tr))
    -- = R₀₁ ✓
    -- So I don't even need to multiply by 4a², just prove 2(ab-cd) = R₀₁ directly!
    -- But I need to handle the division by a² in c*d.
    -- c*d = (ac)(ad)/a² ... hmm this introduces a division.
    -- Better: c*d*(4a²) = (ac)(ad)*4 = (R₀₂-R₂₀)(R₁₂-R₂₁)/4
    -- So 2(ab-cd)*4a² = 8a²*ab - 8a²*cd = 2(1+tr)*ab - 2·hcda2_scaled
    -- Let me just use the suffices at the higher level:
    -- (2(ab-cd)-R₀₁)*4a² = (2ab-2cd-R₀₁)*4a² = 8a²ab-8a²cd-4a²R₀₁
    -- = 2(1+tr)·(R₀₁-R₁₀)/4 - 8·(R₀₂-R₂₀)(R₁₂-R₂₁)/16 - (1+tr)R₀₁
    -- = (1+tr)(R₀₁-R₁₀)/2 - (R₀₂-R₂₀)(R₁₂-R₂₁)/2 - (1+tr)R₀₁
    -- = -(1+tr)(R₀₁+R₁₀)/2 - (R₀₂-R₂₀)(R₁₂-R₂₁)/2
    -- = -[(1+tr)(R₀₁+R₁₀) + (R₀₂-R₂₀)(R₁₂-R₂₁)]/2
    -- = -[-(R₀₂-R₂₀)(R₁₂-R₂₁) + (R₀₂-R₂₀)(R₁₂-R₂₁)]/2  [by hpure]
    -- = 0 ✓
    -- I need to prove: 8*a²*(a*b) = 2*(1+tr)*(R₀₁-R₁₀)/4 and 8*(c*d*a²) = (R₀₂-R₂₀)(R₁₂-R₂₁)/2
    have hab_a2 : 8 * a ^ 2 * (a * b) = (1 + tr) * (R.val 0 1 - R.val 1 0) / 2 := by
      rw [hab, ha_sq]; ring
    have hcd_a2 : 8 * (c * d * a ^ 2) = (R.val 0 2 - R.val 2 0) * (R.val 1 2 - R.val 2 1) / 2 := by
      rw [hcda2]; ring
    -- Now goal: 2*(a*b-c*d)*4*a² = R₀₁*4*a²
    -- Expand: 8a²·ab - 8·cda² = 4a²·R₀₁
    have hgoal_expand : 2 * (a * b - c * d) * (4 * a ^ 2) =
        8 * a ^ 2 * (a * b) - 8 * (c * d * a ^ 2) := by ring
    rw [hgoal_expand, hab_a2, hcd_a2, h4a2]; linarith [hpure]
  -- Entry (0,2): 2*(a*c + b*d) = R₀₂
  · have h4a2 : 4 * a ^ 2 = 1 + tr := by linarith [ha_sq]
    have hbda2 : b * d * a ^ 2 = (R.val 0 1 - R.val 1 0) * (R.val 1 2 - R.val 2 1) / 16 := by
      have : b * d * a ^ 2 = (a * b) * (a * d) := by ring
      rw [this, hab, had']; ring
    -- Pure R identity: (R₀₂+R₂₀)(1+tr) = (R₀₁-R₁₀)(R₁₂-R₂₁)
    have hpure : (R.val 0 2 + R.val 2 0) * (1 + tr) =
        (R.val 0 1 - R.val 1 0) * (R.val 1 2 - R.val 2 1) := by
      have h1 : R.val 0 1 * R.val 1 2 = R.val 2 0 + R.val 0 2 * R.val 1 1 := by linarith [hcof02]
      have h2 : R.val 1 0 * R.val 2 1 = R.val 0 2 + R.val 1 1 * R.val 2 0 := by linarith [hcof20]
      have h3 : R.val 0 1 * R.val 2 1 = -(R.val 0 0 * R.val 2 0 + R.val 0 2 * R.val 2 2) := by linarith [hort02r]
      have h4 : R.val 1 0 * R.val 1 2 = -(R.val 0 0 * R.val 0 2 + R.val 2 0 * R.val 2 2) := by linarith [hort02c]
      have hexp : (R.val 0 1 - R.val 1 0) * (R.val 1 2 - R.val 2 1) =
          R.val 0 1 * R.val 1 2 - R.val 0 1 * R.val 2 1 -
          R.val 1 0 * R.val 1 2 + R.val 1 0 * R.val 2 1 := by ring
      rw [hexp]; linarith [h1, h2, h3, h4]
    have ha2_ne : (4 : ℝ) * a ^ 2 ≠ 0 := by positivity
    suffices hmul : 2 * (a * c + b * d) * (4 * a ^ 2) = R.val 0 2 * (4 * a ^ 2) from
      mul_right_cancel₀ ha2_ne hmul
    have hac_a2 : 8 * a ^ 2 * (a * c) = (1 + tr) * (R.val 0 2 - R.val 2 0) / 2 := by
      rw [hac, ha_sq]; ring
    have hbd_a2 : 8 * (b * d * a ^ 2) = (R.val 0 1 - R.val 1 0) * (R.val 1 2 - R.val 2 1) / 2 := by
      rw [hbda2]; ring
    have hgoal_expand : 2 * (a * c + b * d) * (4 * a ^ 2) =
        8 * a ^ 2 * (a * c) + 8 * (b * d * a ^ 2) := by ring
    rw [hgoal_expand, hac_a2, hbd_a2, h4a2]; linarith [hpure]
  -- Entry (1,0): -2*(a*b + c*d) = R₁₀
  · have h4a2 : 4 * a ^ 2 = 1 + tr := by linarith [ha_sq]
    have hcda2 : c * d * a ^ 2 = (R.val 0 2 - R.val 2 0) * (R.val 1 2 - R.val 2 1) / 16 := by
      have : c * d * a ^ 2 = (a * c) * (a * d) := by ring
      rw [this, hac, had']; ring
    -- Same hpure as (0,1)
    have hpure : -(R.val 0 1 + R.val 1 0) * (1 + tr) =
        (R.val 0 2 - R.val 2 0) * (R.val 1 2 - R.val 2 1) := by
      have h1 : R.val 0 2 * R.val 1 2 = -(R.val 0 0 * R.val 1 0 + R.val 0 1 * R.val 1 1) := by linarith [hort01r]
      have h2 : R.val 2 0 * R.val 2 1 = -(R.val 0 0 * R.val 0 1 + R.val 1 0 * R.val 1 1) := by linarith [hort01c]
      have h3 : R.val 0 2 * R.val 2 1 = R.val 1 0 + R.val 0 1 * R.val 2 2 := by linarith [hcof01]
      have h4 : R.val 1 2 * R.val 2 0 = R.val 0 1 + R.val 1 0 * R.val 2 2 := by linarith [hcof10]
      have hexp : (R.val 0 2 - R.val 2 0) * (R.val 1 2 - R.val 2 1) =
          R.val 0 2 * R.val 1 2 - R.val 0 2 * R.val 2 1 -
          R.val 2 0 * R.val 1 2 + R.val 2 0 * R.val 2 1 := by ring
      rw [hexp]; linarith [h1, h2, h3, h4]
    have ha2_ne : (4 : ℝ) * a ^ 2 ≠ 0 := by positivity
    suffices hmul : -2 * (a * b + c * d) * (4 * a ^ 2) = R.val 1 0 * (4 * a ^ 2) from
      mul_right_cancel₀ ha2_ne hmul
    have hab_a2 : 8 * a ^ 2 * (a * b) = (1 + tr) * (R.val 0 1 - R.val 1 0) / 2 := by
      rw [hab, ha_sq]; ring
    have hcd_a2 : 8 * (c * d * a ^ 2) = (R.val 0 2 - R.val 2 0) * (R.val 1 2 - R.val 2 1) / 2 := by
      rw [hcda2]; ring
    have hgoal_expand : -2 * (a * b + c * d) * (4 * a ^ 2) =
        -(8 * a ^ 2 * (a * b)) - 8 * (c * d * a ^ 2) := by ring
    rw [hgoal_expand, hab_a2, hcd_a2, h4a2]; linarith [hpure]
  -- Entry (1,1): a²-b²+c²-d² = R₁₁
  · have hR12R21 : R.val 0 2 * R.val 2 0 = R.val 0 0 * R.val 2 2 - R.val 1 1 := by
      linarith [hcof11]
    have hR02sq : R.val 0 2 ^ 2 = 1 - R.val 0 0 ^ 2 - R.val 0 1 ^ 2 := by linarith [hrow0]
    have hR20sq : R.val 2 0 ^ 2 = 1 - R.val 2 2 ^ 2 - R.val 2 1 ^ 2 := by linarith [hrow2]
    have hcol1' : R.val 0 1 ^ 2 + R.val 2 1 ^ 2 = 1 - R.val 1 1 ^ 2 := by linarith [hcol1]
    have hR12R21_exp : (R.val 0 2 - R.val 2 0) ^ 2 =
        (1 + R.val 1 1) ^ 2 - (R.val 0 0 + R.val 2 2) ^ 2 := by
      linear_combination hR02sq + hR20sq - 2 * hR12R21 - hcol1'
    have hpure : tr ^ 2 - 1 + (R.val 0 2 - R.val 2 0) ^ 2 = 2 * R.val 1 1 * (1 + tr) := by
      rw [hR12R21_exp]; ring
    have h2 : a ^ 2 - b ^ 2 + c ^ 2 - d ^ 2 = 2 * a ^ 2 + 2 * c ^ 2 - 1 := by linarith [hunit]
    rw [h2]
    have ha2_ne : a ^ 2 ≠ 0 := by positivity
    have h4a2 : 4 * a ^ 2 = 1 + tr := by linarith [ha_sq]
    suffices hmul : (2 * a ^ 2 + 2 * c ^ 2 - 1) * (4 * a ^ 2) = R.val 1 1 * (4 * a ^ 2) from
      mul_right_cancel₀ (show (4 : ℝ) * a ^ 2 ≠ 0 by positivity) hmul
    have ha4 : a ^ 4 = (1 + tr) ^ 2 / 16 := by
      have h := ha_sq
      have h2 : a ^ 4 = a ^ 2 * a ^ 2 := by ring
      rw [h2, h]; ring
    have hca2 : c ^ 2 * a ^ 2 = (R.val 0 2 - R.val 2 0) ^ 2 / 16 := by
      have h1 : c ^ 2 * a ^ 2 = (a * c) ^ 2 := by ring
      rw [h1, hac]; ring
    linear_combination 8 * ha4 + 8 * hca2 - h4a2 - h4a2 * R.val 1 1 + (1/2) * hpure
  -- Entry (1,2): 2*(a*d - b*c) = R₁₂
  · have h4a2 : 4 * a ^ 2 = 1 + tr := by linarith [ha_sq]
    have hbca2 : b * c * a ^ 2 = (R.val 0 1 - R.val 1 0) * (R.val 0 2 - R.val 2 0) / 16 := by
      have : b * c * a ^ 2 = (a * b) * (a * c) := by ring
      rw [this, hab, hac]; ring
    have hpure : -(R.val 1 2 + R.val 2 1) * (1 + tr) =
        (R.val 0 1 - R.val 1 0) * (R.val 0 2 - R.val 2 0) := by
      have h1 : R.val 0 1 * R.val 0 2 = -(R.val 1 1 * R.val 1 2 + R.val 2 1 * R.val 2 2) := by linarith [hort12c]
      have h2 : R.val 1 0 * R.val 2 0 = -(R.val 1 1 * R.val 2 1 + R.val 1 2 * R.val 2 2) := by linarith [hort12r]
      have h3 : R.val 0 1 * R.val 2 0 = R.val 1 2 + R.val 0 0 * R.val 2 1 := by linarith [hcof21]
      have h4 : R.val 1 0 * R.val 0 2 = R.val 2 1 + R.val 0 0 * R.val 1 2 := by linarith [hcof12]
      have hexp : (R.val 0 1 - R.val 1 0) * (R.val 0 2 - R.val 2 0) =
          R.val 0 1 * R.val 0 2 - R.val 0 1 * R.val 2 0 -
          R.val 1 0 * R.val 0 2 + R.val 1 0 * R.val 2 0 := by ring
      rw [hexp]; linarith [h1, h2, h3, h4]
    have ha2_ne : (4 : ℝ) * a ^ 2 ≠ 0 := by positivity
    suffices hmul : 2 * (a * d - b * c) * (4 * a ^ 2) = R.val 1 2 * (4 * a ^ 2) from
      mul_right_cancel₀ ha2_ne hmul
    have had_a2 : 8 * a ^ 2 * (a * d) = (1 + tr) * (R.val 1 2 - R.val 2 1) / 2 := by
      rw [had', ha_sq]; ring
    have hbc_a2 : 8 * (b * c * a ^ 2) = (R.val 0 1 - R.val 1 0) * (R.val 0 2 - R.val 2 0) / 2 := by
      rw [hbca2]; ring
    have hgoal_expand : 2 * (a * d - b * c) * (4 * a ^ 2) =
        8 * a ^ 2 * (a * d) - 8 * (b * c * a ^ 2) := by ring
    rw [hgoal_expand, had_a2, hbc_a2, h4a2]; linarith [hpure]
  -- Entry (2,0): -2*(a*c - b*d) = R₂₀
  · have h4a2 : 4 * a ^ 2 = 1 + tr := by linarith [ha_sq]
    have hbda2 : b * d * a ^ 2 = (R.val 0 1 - R.val 1 0) * (R.val 1 2 - R.val 2 1) / 16 := by
      have : b * d * a ^ 2 = (a * b) * (a * d) := by ring
      rw [this, hab, had']; ring
    -- Same hpure as (0,2) but negated
    have hpure : (R.val 0 2 + R.val 2 0) * (1 + tr) =
        (R.val 0 1 - R.val 1 0) * (R.val 1 2 - R.val 2 1) := by
      have h1 : R.val 0 1 * R.val 1 2 = R.val 2 0 + R.val 0 2 * R.val 1 1 := by linarith [hcof02]
      have h2 : R.val 1 0 * R.val 2 1 = R.val 0 2 + R.val 1 1 * R.val 2 0 := by linarith [hcof20]
      have h3 : R.val 0 1 * R.val 2 1 = -(R.val 0 0 * R.val 2 0 + R.val 0 2 * R.val 2 2) := by linarith [hort02r]
      have h4 : R.val 1 0 * R.val 1 2 = -(R.val 0 0 * R.val 0 2 + R.val 2 0 * R.val 2 2) := by linarith [hort02c]
      have hexp : (R.val 0 1 - R.val 1 0) * (R.val 1 2 - R.val 2 1) =
          R.val 0 1 * R.val 1 2 - R.val 0 1 * R.val 2 1 -
          R.val 1 0 * R.val 1 2 + R.val 1 0 * R.val 2 1 := by ring
      rw [hexp]; linarith [h1, h2, h3, h4]
    have ha2_ne : (4 : ℝ) * a ^ 2 ≠ 0 := by positivity
    suffices hmul : -2 * (a * c - b * d) * (4 * a ^ 2) = R.val 2 0 * (4 * a ^ 2) from
      mul_right_cancel₀ ha2_ne hmul
    have hac_a2 : 8 * a ^ 2 * (a * c) = (1 + tr) * (R.val 0 2 - R.val 2 0) / 2 := by
      rw [hac, ha_sq]; ring
    have hbd_a2 : 8 * (b * d * a ^ 2) = (R.val 0 1 - R.val 1 0) * (R.val 1 2 - R.val 2 1) / 2 := by
      rw [hbda2]; ring
    have hgoal_expand : -2 * (a * c - b * d) * (4 * a ^ 2) =
        -(8 * a ^ 2 * (a * c)) + 8 * (b * d * a ^ 2) := by ring
    rw [hgoal_expand, hac_a2, hbd_a2, h4a2]; linarith [hpure]
  -- Entry (2,1): -2*(a*d + b*c) = R₂₁
  · have h4a2 : 4 * a ^ 2 = 1 + tr := by linarith [ha_sq]
    have hbca2 : b * c * a ^ 2 = (R.val 0 1 - R.val 1 0) * (R.val 0 2 - R.val 2 0) / 16 := by
      have : b * c * a ^ 2 = (a * b) * (a * c) := by ring
      rw [this, hab, hac]; ring
    -- Same hpure as (1,2)
    have hpure : -(R.val 1 2 + R.val 2 1) * (1 + tr) =
        (R.val 0 1 - R.val 1 0) * (R.val 0 2 - R.val 2 0) := by
      have h1 : R.val 0 1 * R.val 0 2 = -(R.val 1 1 * R.val 1 2 + R.val 2 1 * R.val 2 2) := by linarith [hort12c]
      have h2 : R.val 1 0 * R.val 2 0 = -(R.val 1 1 * R.val 2 1 + R.val 1 2 * R.val 2 2) := by linarith [hort12r]
      have h3 : R.val 0 1 * R.val 2 0 = R.val 1 2 + R.val 0 0 * R.val 2 1 := by linarith [hcof21]
      have h4 : R.val 1 0 * R.val 0 2 = R.val 2 1 + R.val 0 0 * R.val 1 2 := by linarith [hcof12]
      have hexp : (R.val 0 1 - R.val 1 0) * (R.val 0 2 - R.val 2 0) =
          R.val 0 1 * R.val 0 2 - R.val 0 1 * R.val 2 0 -
          R.val 1 0 * R.val 0 2 + R.val 1 0 * R.val 2 0 := by ring
      rw [hexp]; linarith [h1, h2, h3, h4]
    have ha2_ne : (4 : ℝ) * a ^ 2 ≠ 0 := by positivity
    suffices hmul : -2 * (a * d + b * c) * (4 * a ^ 2) = R.val 2 1 * (4 * a ^ 2) from
      mul_right_cancel₀ ha2_ne hmul
    have had_a2 : 8 * a ^ 2 * (a * d) = (1 + tr) * (R.val 1 2 - R.val 2 1) / 2 := by
      rw [had', ha_sq]; ring
    have hbc_a2 : 8 * (b * c * a ^ 2) = (R.val 0 1 - R.val 1 0) * (R.val 0 2 - R.val 2 0) / 2 := by
      rw [hbca2]; ring
    have hgoal_expand : -2 * (a * d + b * c) * (4 * a ^ 2) =
        -(8 * a ^ 2 * (a * d)) - 8 * (b * c * a ^ 2) := by ring
    rw [hgoal_expand, had_a2, hbc_a2, h4a2]; linarith [hpure]
  -- Entry (2,2): a²+b²-c²-d² = R₂₂
  · have hR01R10 : R.val 0 1 * R.val 1 0 = R.val 0 0 * R.val 1 1 - R.val 2 2 := by
      linarith [hcof22]
    have hR01sq : R.val 0 1 ^ 2 = 1 - R.val 0 0 ^ 2 - R.val 0 2 ^ 2 := by linarith [hrow0]
    have hR10sq : R.val 1 0 ^ 2 = 1 - R.val 1 1 ^ 2 - R.val 1 2 ^ 2 := by linarith [hrow1]
    have hcol2' : R.val 0 2 ^ 2 + R.val 1 2 ^ 2 = 1 - R.val 2 2 ^ 2 := by linarith [hcol2]
    have hR01R10_exp : (R.val 0 1 - R.val 1 0) ^ 2 =
        (1 + R.val 2 2) ^ 2 - (R.val 0 0 + R.val 1 1) ^ 2 := by
      linear_combination hR01sq + hR10sq - 2 * hR01R10 - hcol2'
    have hpure : tr ^ 2 - 1 + (R.val 0 1 - R.val 1 0) ^ 2 = 2 * R.val 2 2 * (1 + tr) := by
      rw [hR01R10_exp]; ring
    have h2 : a ^ 2 + b ^ 2 - c ^ 2 - d ^ 2 = 2 * a ^ 2 + 2 * b ^ 2 - 1 := by linarith [hunit]
    rw [h2]
    have ha2_ne : a ^ 2 ≠ 0 := by positivity
    have h4a2 : 4 * a ^ 2 = 1 + tr := by linarith [ha_sq]
    suffices hmul : (2 * a ^ 2 + 2 * b ^ 2 - 1) * (4 * a ^ 2) = R.val 2 2 * (4 * a ^ 2) from
      mul_right_cancel₀ (show (4 : ℝ) * a ^ 2 ≠ 0 by positivity) hmul
    have ha4 : a ^ 4 = (1 + tr) ^ 2 / 16 := by
      have h := ha_sq
      have h2 : a ^ 4 = a ^ 2 * a ^ 2 := by ring
      rw [h2, h]; ring
    have hba2 : b ^ 2 * a ^ 2 = (R.val 0 1 - R.val 1 0) ^ 2 / 16 := by
      have h1 : b ^ 2 * a ^ 2 = (a * b) ^ 2 := by ring
      rw [h1, hab]; ring
    linear_combination 8 * ha4 + 8 * hba2 - h4a2 - h4a2 * R.val 2 2 + (1/2) * hpure

set_option maxHeartbeats 6400000 in
/-- Helper for SU2_to_SO3_surjective: trace=-1 case when 1+R₂₂ > 0.
Constructs su2OfQuat(0, √((1+R₂₂)/2), -R₁₂/(2b), R₀₂/(2b)). -/
private lemma surj_of_trace_neg1_case22 (R : SpecialOrthogonalGroup 3)
    (htr_eq : R.val 0 0 + R.val 1 1 + R.val 2 2 = -1)
    (hsym01 : R.val 0 1 = R.val 1 0)
    (hsym02 : R.val 0 2 = R.val 2 0)
    (hsym12 : R.val 1 2 = R.val 2 1)
    (hrow0 : R.val 0 0 ^ 2 + R.val 0 1 ^ 2 + R.val 0 2 ^ 2 = 1)
    (hrow1 : R.val 1 0 ^ 2 + R.val 1 1 ^ 2 + R.val 1 2 ^ 2 = 1)
    (hrow2 : R.val 2 0 ^ 2 + R.val 2 1 ^ 2 + R.val 2 2 ^ 2 = 1)
    (hort01 : R.val 0 0 * R.val 0 1 + R.val 0 1 * R.val 1 1 + R.val 0 2 * R.val 1 2 = 0)
    (hort02 : R.val 0 0 * R.val 0 2 + R.val 0 1 * R.val 1 2 + R.val 0 2 * R.val 2 2 = 0)
    (hort12 : R.val 0 1 * R.val 0 2 + R.val 1 1 * R.val 1 2 + R.val 1 2 * R.val 2 2 = 0)
    (hcof00 : R.val 1 1 * R.val 2 2 - R.val 1 2 ^ 2 = R.val 0 0)
    (hcof11 : R.val 0 0 * R.val 2 2 - R.val 0 2 ^ 2 = R.val 1 1)
    (hcof22 : R.val 0 0 * R.val 1 1 - R.val 0 1 ^ 2 = R.val 2 2)
    (h22 : 0 < 1 + R.val 2 2) :
    R ∈ Set.range SU2_to_SO3 := by
  -- Set b = √((1+R₂₂)/2)
  set b := Real.sqrt ((1 + R.val 2 2) / 2) with hb_def
  have hb_pos : 0 < b := Real.sqrt_pos_of_pos (by linarith)
  have hb_sq : b ^ 2 = (1 + R.val 2 2) / 2 := Real.sq_sqrt (by linarith)
  have hb_ne : b ≠ 0 := ne_of_gt hb_pos
  have h2b_ne : (2 * b) ≠ 0 := by positivity
  -- Set c = -R₁₂/(2b) and d = R₀₂/(2b)
  set c := -(R.val 1 2) / (2 * b) with hc_def
  set d := R.val 0 2 / (2 * b) with hd_def
  -- Prove unit quaternion: 0² + b² + c² + d² = 1
  have hc_sq : c ^ 2 = R.val 1 2 ^ 2 / (4 * b ^ 2) := by rw [hc_def]; ring
  have hd_sq : d ^ 2 = R.val 0 2 ^ 2 / (4 * b ^ 2) := by rw [hd_def]; ring
  have hunit : (0 : ℝ) ^ 2 + b ^ 2 + c ^ 2 + d ^ 2 = 1 := by
    rw [hc_sq, hd_sq, hb_sq]
    have h4b2 : 4 * b ^ 2 = 2 * (1 + R.val 2 2) := by linarith [hb_sq]
    have h4b2_ne : (4 : ℝ) * b ^ 2 ≠ 0 := by positivity
    field_simp
    nlinarith [hrow2, hsym02, hsym12]
  -- Construct SU(2) element
  set U := su2OfQuat 0 b c d hunit
  -- Key products (a = 0)
  have hbc : b * c = -(R.val 1 2) / 2 := by rw [hc_def]; field_simp
  have hbd : b * d = R.val 0 2 / 2 := by rw [hd_def]; field_simp
  -- Product cd
  have hcd : c * d = -(R.val 1 2 * R.val 0 2) / (4 * b ^ 2) := by
    rw [hc_def, hd_def]; ring
  -- Verify c² = (1+R₁₁)/2
  have hc_sq' : c ^ 2 = (1 + R.val 1 1) / 2 := by
    rw [hc_sq, hb_sq]
    have h2R22 : 2 * ((1 + R.val 2 2) / 2) = 1 + R.val 2 2 := by ring
    field_simp
    -- Need: R₁₂² = (1+R₁₁)(1+R₂₂)
    -- From hcof00: R₁₁R₂₂ - R₁₂² = R₀₀, so R₁₂² = R₁₁R₂₂ - R₀₀
    -- = R₁₁R₂₂ - (-1-R₁₁-R₂₂) = R₁₁R₂₂ + 1 + R₁₁ + R₂₂ = (1+R₁₁)(1+R₂₂)
    nlinarith [hcof00]
  -- Verify d² = (1+R₀₀)/2
  have hd_sq' : d ^ 2 = (1 + R.val 0 0) / 2 := by
    rw [hd_sq, hb_sq]
    field_simp
    -- Need: R₀₂² = (1+R₀₀)(1+R₂₂)
    nlinarith [hcof11]
  -- Show SU2_to_SO3 U = R
  suffices h : adjointMatrix U = R.val from
    ⟨U, Subtype.ext h⟩
  rw [adjointMatrix_su2OfQuat]
  -- Precompute key identities
  have hort_key : R.val 0 2 * R.val 1 2 = R.val 0 1 * (1 + R.val 2 2) := by
    nlinarith [hort01]
  have h2b2 : 2 * b ^ 2 = 1 + R.val 2 2 := by linarith [hb_sq]
  -- After `simp only [Matrix.of_apply]`, the goals contain 0^2, 0*x terms.
  -- Use `simp` (full) to evaluate these, then close with linarith/nlinarith.
  have h2bc : 2 * (b * c) = -(R.val 1 2) := by nlinarith [hbc]
  have h2bd : 2 * (b * d) = R.val 0 2 := by nlinarith [hbd]
  -- For off-diagonal cd entry: 4b²cd = (2bc)(2bd) = -R₁₂*R₀₂
  have hcd4 : 4 * b ^ 2 * (c * d) = -(R.val 1 2 * R.val 0 2) := by
    have : 4 * b ^ 2 * (c * d) = (2 * (b * c)) * (2 * (b * d)) := by ring
    rw [this, h2bc, h2bd]; ring
  ext i j; fin_cases i <;> fin_cases j <;> simp [Matrix.of_apply]
  -- After `simp`, the 0^2, 0*x terms should be simplified
  -- (0,0): d²-b²-c² = R₀₀
  · linarith [hd_sq', hunit]
  -- (0,1): the goal after simp is an expression involving c*d = R₀₁
  · -- The goal should be something like -2*(c*d) = R₀₁ or -(c*d) = R₀₁
    -- Use: hcd4 + hort_key gives 4b²(cd) = -R₀₁(1+R₂₂) = -R₀₁*2b²
    -- So cd = -R₀₁/2, hence -2cd = R₀₁
    -- Multiply goal by 2b² to make it linear
    have h2b2_ne : (2 : ℝ) * b ^ 2 ≠ 0 := by positivity
    have hcd_val : 2 * (c * d) = -(R.val 0 1) := by
      have h4b2_eq : 4 * b ^ 2 = 2 * (1 + R.val 2 2) := by linarith [hb_sq]
      have h1 : 4 * b ^ 2 * (c * d) + R.val 0 1 * (1 + R.val 2 2) = 0 := by
        nlinarith [hort_key, hcd4]
      -- (1+R₂₂) * (2cd + R₀₁) = 0
      have h3 : (1 + R.val 2 2) * (2 * (c * d) + R.val 0 1) = 0 := by
        linear_combination h1 - (c * d) * h4b2_eq
      rcases mul_eq_zero.mp h3 with h4 | h4
      · exfalso; linarith [h22]
      · linarith
    linarith
  -- (0,2): b*d related to R₀₂
  · nlinarith [hbd]
  -- (1,0): similar to (0,1) with symmetry
  · have hcd_val : 2 * (c * d) = -(R.val 0 1) := by
      have h4b2_eq : 4 * b ^ 2 = 2 * (1 + R.val 2 2) := by linarith [hb_sq]
      have h1 : 4 * b ^ 2 * (c * d) + R.val 0 1 * (1 + R.val 2 2) = 0 := by
        nlinarith [hort_key, hcd4]
      have h3 : (1 + R.val 2 2) * (2 * (c * d) + R.val 0 1) = 0 := by
        linear_combination h1 - (c * d) * h4b2_eq
      rcases mul_eq_zero.mp h3 with h4 | h4
      · exfalso; linarith [h22]
      · linarith
    nlinarith [hsym01]
  -- (1,1): c²-d² (mod sign) = R₁₁
  · linarith [hc_sq', hunit]
  -- (1,2): -(b*c) = R₁₂ ... after simp might be -2*(b*c) = R₁₂
  · nlinarith [hbc]
  -- (2,0): b*d = R₂₀ = R₀₂
  · nlinarith [hbd, hsym02]
  -- (2,1): -(b*c) = R₂₁ = R₁₂
  · nlinarith [hbc, hsym12]
  -- (2,2): b²-c²-d² = R₂₂
  · linarith [hb_sq, hunit]

set_option maxHeartbeats 3200000 in
/-- Helper for SU2_to_SO3_surjective: trace=-1 case when R₂₂ = -1 and 1+R₁₁ > 0.
When R₂₂ = -1, column 2 gives R₀₂ = R₁₂ = 0, so R is block diagonal.
Constructs su2OfQuat(0, 0, √((1+R₁₁)/2), -R₀₁/(2c)). -/
private lemma surj_of_trace_neg1_case11 (R : SpecialOrthogonalGroup 3)
    (htr_eq : R.val 0 0 + R.val 1 1 + R.val 2 2 = -1)
    (hsym01 : R.val 0 1 = R.val 1 0)
    (hsym02 : R.val 0 2 = R.val 2 0)
    (hsym12 : R.val 1 2 = R.val 2 1)
    (hrow0 : R.val 0 0 ^ 2 + R.val 0 1 ^ 2 + R.val 0 2 ^ 2 = 1)
    (hort01 : R.val 0 0 * R.val 0 1 + R.val 0 1 * R.val 1 1 + R.val 0 2 * R.val 1 2 = 0)
    (hcof22 : R.val 0 0 * R.val 1 1 - R.val 0 1 ^ 2 = R.val 2 2)
    (h22_eq : R.val 2 2 = -1)
    (hR02_zero : R.val 0 2 = 0) (hR12_zero : R.val 1 2 = 0)
    (h11 : 0 < 1 + R.val 1 1) :
    R ∈ Set.range SU2_to_SO3 := by
  -- With R₂₂ = -1, R₀₂ = R₁₂ = 0, and R₀₀ + R₁₁ = 0
  have hR00R11 : R.val 0 0 = -(R.val 1 1) := by linarith
  -- Set c = √((1+R₁₁)/2), d from R₀₁
  set cv := Real.sqrt ((1 + R.val 1 1) / 2) with hc_def
  have hc_pos : 0 < cv := Real.sqrt_pos_of_pos (by linarith)
  have hc_sq : cv ^ 2 = (1 + R.val 1 1) / 2 := Real.sq_sqrt (by linarith)
  have hc_ne : cv ≠ 0 := ne_of_gt hc_pos
  -- d = -R₀₁/(2c) so that -2cd = R₀₁ (from the (0,1) entry formula with a=0, b=0)
  -- Actually, entry (0,1) = 2*(a*b - c*d) = -2cd (with a=0, b=0)
  -- We need -2cd = R₀₁, so d = -R₀₁/(2c)
  set dv := -(R.val 0 1) / (2 * cv) with hd_def
  -- Verify d² = (1+R₀₀)/2 = (1-R₁₁)/2 = (1+R₁₁-2R₁₁)/2 ... wait
  -- d² = R₀₁²/(4c²) = R₀₁²/(2(1+R₁₁))
  -- Need d² = (1+R₀₀)/2 = (1-R₁₁)/2  [since R₀₀ = -R₁₁]
  -- So R₀₁²/(2(1+R₁₁)) = (1-R₁₁)/2
  -- i.e., R₀₁² = (1-R₁₁)(1+R₁₁) = 1-R₁₁²
  -- i.e., R₀₁² + R₁₁² = 1
  -- From hrow0 with R₀₂=0: R₀₀² + R₀₁² = 1 → R₁₁² + R₀₁² = 1  [since R₀₀=-R₁₁] ✓
  have hd_sq : dv ^ 2 = R.val 0 1 ^ 2 / (4 * cv ^ 2) := by rw [hd_def]; ring
  have hunit : (0 : ℝ) ^ 2 + (0 : ℝ) ^ 2 + cv ^ 2 + dv ^ 2 = 1 := by
    simp only [zero_pow, ne_eq, OfNat.ofNat_ne_zero, not_false_eq_true, zero_add]
    rw [hd_sq, hc_sq]
    have h4c2_ne : (4 : ℝ) * cv ^ 2 ≠ 0 := by positivity
    field_simp
    nlinarith [hR02_zero]
  set U := su2OfQuat 0 0 cv dv hunit
  -- First compute the key products
  have hcvdv : cv * dv = -(R.val 0 1) / 2 := by rw [hd_def]; field_simp
  have hdv_sq' : dv ^ 2 = 1 - cv ^ 2 := by linarith [hunit]
  -- adjointMatrix(su2OfQuat 0 0 cv dv _) entry by entry
  suffices h : adjointMatrix U = R.val from ⟨U, Subtype.ext h⟩
  rw [adjointMatrix_su2OfQuat]
  -- Use symmetry to rewrite R entries involving transposed indices
  have hR10 : R.val 1 0 = R.val 0 1 := hsym01.symm
  have hR20 : R.val 2 0 = R.val 0 2 := hsym02.symm
  have hR21 : R.val 2 1 = R.val 1 2 := hsym12.symm
  -- Precompute products
  have h2cvdv : 2 * cv * dv = -(R.val 0 1) := by nlinarith [hcvdv]
  ext i j; fin_cases i <;> fin_cases j <;> simp [Matrix.of_apply]
  all_goals (first
    | linarith [hc_sq, hR00R11, hdv_sq']
    | nlinarith [h2cvdv]
    | linarith [hR02_zero]
    | linarith [hR12_zero]
    | linarith [hc_sq, hunit]
    | nlinarith [h2cvdv, hR10]
    | linarith [hR02_zero, hR20]
    | linarith [hR12_zero, hR21]
    | linarith [hunit, h22_eq])

set_option maxHeartbeats 3200000 in
/-- ρ : SU(2) → SO(3) is surjective.

For trace(R) > -1, this follows from `surj_of_trace_pos` which constructs the
quaternion preimage explicitly. For trace(R) = -1 (180-degree rotations),
R is symmetric (R² = I) and we extract the rotation axis from the diagonal,
then construct su2OfQuat(0, b, c, d) as the preimage. -/
lemma SU2_to_SO3_surjective : Function.Surjective SU2_to_SO3 := by
  intro R
  by_cases htr : 0 < 1 + R.val 0 0 + R.val 1 1 + R.val 2 2
  · exact surj_of_trace_pos R htr
  · -- trace(R) = -1: rotation by π. Direct construction of SU(2) preimage.
    push_neg at htr
    have htr_eq : R.val 0 0 + R.val 1 1 + R.val 2 2 = -1 := by
      have := (trace_bound R).1; linarith
    -- Step 1: R is symmetric when trace = -1.
    -- From antisym_sq_identity: (R₀₁-R₁₀)² + (R₀₂-R₂₀)² + (R₁₂-R₂₁)² = 2(1+tr) = 0
    have hasq := antisym_sq_identity R
    have hasq_zero : (R.val 0 1 - R.val 1 0) ^ 2 + (R.val 0 2 - R.val 2 0) ^ 2 +
        (R.val 1 2 - R.val 2 1) ^ 2 = 0 := by
      have : (1 + (R.val 0 0 + R.val 1 1 + R.val 2 2)) *
             (3 - (R.val 0 0 + R.val 1 1 + R.val 2 2)) = 0 := by
        rw [htr_eq]; ring
      linarith
    have hsq01 : (R.val 0 1 - R.val 1 0) ^ 2 = 0 := by
      nlinarith [sq_nonneg (R.val 0 2 - R.val 2 0), sq_nonneg (R.val 1 2 - R.val 2 1)]
    have hsq02 : (R.val 0 2 - R.val 2 0) ^ 2 = 0 := by
      nlinarith [sq_nonneg (R.val 0 1 - R.val 1 0), sq_nonneg (R.val 1 2 - R.val 2 1)]
    have hsq12 : (R.val 1 2 - R.val 2 1) ^ 2 = 0 := by
      nlinarith [sq_nonneg (R.val 0 1 - R.val 1 0), sq_nonneg (R.val 0 2 - R.val 2 0)]
    have hsym01 : R.val 0 1 = R.val 1 0 := sub_eq_zero.mp (sq_eq_zero_iff.mp hsq01)
    have hsym02 : R.val 0 2 = R.val 2 0 := sub_eq_zero.mp (sq_eq_zero_iff.mp hsq02)
    have hsym12 : R.val 1 2 = R.val 2 1 := sub_eq_zero.mp (sq_eq_zero_iff.mp hsq12)
    -- Step 2: Orthogonality relations
    have hRRT : R.val * R.val.transpose = 1 := R.prop.1
    have hRTR : R.val.transpose * R.val = 1 := mul_eq_one_comm.mp R.prop.1
    -- Row norms
    have hrow0 : R.val 0 0 ^ 2 + R.val 0 1 ^ 2 + R.val 0 2 ^ 2 = 1 := by
      have h := congr_fun (congr_fun hRRT 0) 0
      simp [Matrix.mul_apply, Matrix.transpose_apply, Fin.sum_univ_three] at h
      simp only [sq]; linarith
    have hrow1 : R.val 1 0 ^ 2 + R.val 1 1 ^ 2 + R.val 1 2 ^ 2 = 1 := by
      have h := congr_fun (congr_fun hRRT 1) 1
      simp [Matrix.mul_apply, Matrix.transpose_apply, Fin.sum_univ_three] at h
      simp only [sq]; linarith
    have hrow2 : R.val 2 0 ^ 2 + R.val 2 1 ^ 2 + R.val 2 2 ^ 2 = 1 := by
      have h := congr_fun (congr_fun hRRT 2) 2
      simp [Matrix.mul_apply, Matrix.transpose_apply, Fin.sum_univ_three] at h
      simp only [sq]; linarith
    -- Column norms (from RᵀR = I)
    have hcol0 : R.val 0 0 ^ 2 + R.val 1 0 ^ 2 + R.val 2 0 ^ 2 = 1 := by
      have h := congr_fun (congr_fun hRTR 0) 0
      simp [Matrix.mul_apply, Matrix.transpose_apply, Fin.sum_univ_three] at h
      simp only [sq]; linarith
    have hcol2 : R.val 0 2 ^ 2 + R.val 1 2 ^ 2 + R.val 2 2 ^ 2 = 1 := by
      have h := congr_fun (congr_fun hRTR 2) 2
      simp [Matrix.mul_apply, Matrix.transpose_apply, Fin.sum_univ_three] at h
      simp only [sq]; linarith
    -- Row orthogonality (using symmetry: Rij = Rji)
    have hort01 : R.val 0 0 * R.val 0 1 + R.val 0 1 * R.val 1 1 + R.val 0 2 * R.val 1 2 = 0 := by
      have h := congr_fun (congr_fun hRRT 0) 1
      simp [Matrix.mul_apply, Matrix.transpose_apply, Fin.sum_univ_three] at h
      -- h : R 0 0 * R 1 0 + R 0 1 * R 1 1 + R 0 2 * R 1 2 = 0
      rw [← hsym01] at h; linarith
    have hort02 : R.val 0 0 * R.val 0 2 + R.val 0 1 * R.val 1 2 + R.val 0 2 * R.val 2 2 = 0 := by
      have h := congr_fun (congr_fun hRRT 0) 2
      simp [Matrix.mul_apply, Matrix.transpose_apply, Fin.sum_univ_three] at h
      -- h : R 0 0 * R 2 0 + R 0 1 * R 2 1 + R 0 2 * R 2 2 = 0
      rw [← hsym02, ← hsym12] at h; linarith
    have hort12 : R.val 0 1 * R.val 0 2 + R.val 1 1 * R.val 1 2 + R.val 1 2 * R.val 2 2 = 0 := by
      have h := congr_fun (congr_fun hRRT 1) 2
      simp [Matrix.mul_apply, Matrix.transpose_apply, Fin.sum_univ_three] at h
      -- h : R 1 0 * R 2 0 + R 1 1 * R 2 1 + R 1 2 * R 2 2 = 0
      rw [← hsym01, ← hsym02, ← hsym12] at h; linarith
    -- Cofactor identities from adj(R) = Rᵀ = R (since R is symmetric)
    have hadj_eq : R.val.adjugate = R.val.transpose := by
      have h1 : R.val * R.val.adjugate = 1 := by
        have := Matrix.mul_adjugate R.val; rw [R.prop.2, one_smul] at this; exact this
      calc R.val.adjugate = 1 * R.val.adjugate := (Matrix.one_mul _).symm
        _ = (R.val.transpose * R.val) * R.val.adjugate := by rw [hRTR]
        _ = R.val.transpose * (R.val * R.val.adjugate) := by rw [Matrix.mul_assoc]
        _ = R.val.transpose * 1 := by rw [h1]
        _ = R.val.transpose := Matrix.mul_one _
    have hadj := Matrix.adjugate_fin_three R.val
    -- Diagonal cofactors: R₁₁R₂₂ - R₁₂² = R₀₀, etc.
    have hcof00 : R.val 1 1 * R.val 2 2 - R.val 1 2 ^ 2 = R.val 0 0 := by
      have h := congr_fun (congr_fun hadj_eq 0) 0
      rw [hadj] at h; simp [Matrix.transpose_apply] at h
      -- h : R 1 1 * R 2 2 - R 1 2 * R 2 1 = R 0 0
      rw [← hsym12] at h; nlinarith
    have hcof11 : R.val 0 0 * R.val 2 2 - R.val 0 2 ^ 2 = R.val 1 1 := by
      have h := congr_fun (congr_fun hadj_eq 1) 1
      rw [hadj] at h; simp [Matrix.transpose_apply] at h
      -- h : R 0 0 * R 2 2 - R 0 2 * R 2 0 = R 1 1
      rw [← hsym02] at h; nlinarith
    have hcof22 : R.val 0 0 * R.val 1 1 - R.val 0 1 ^ 2 = R.val 2 2 := by
      have h := congr_fun (congr_fun hadj_eq 2) 2
      rw [hadj] at h; simp [Matrix.transpose_apply] at h
      -- h : R 0 0 * R 1 1 - R 0 1 * R 1 0 = R 2 2
      rw [← hsym01] at h; nlinarith
    -- Step 3: At least one of (1+R₀₀), (1+R₁₁), (1+R₂₂) > 0
    -- They sum to 2, each ≥ 0
    have hdiag_sum : (1 + R.val 0 0) + (1 + R.val 1 1) + (1 + R.val 2 2) = 2 := by linarith
    have hd0 : 0 ≤ 1 + R.val 0 0 := by nlinarith [sq_nonneg (R.val 0 1), sq_nonneg (R.val 0 2)]
    have hd1 : 0 ≤ 1 + R.val 1 1 := by nlinarith [sq_nonneg (R.val 1 0), sq_nonneg (R.val 1 2)]
    have hd2 : 0 ≤ 1 + R.val 2 2 := by nlinarith [sq_nonneg (R.val 2 0), sq_nonneg (R.val 2 1)]
    -- Case split on which diagonal entry gives a positive axis component
    by_cases h22 : 0 < 1 + R.val 2 2
    · -- Case 1: 1 + R₂₂ > 0. Set b = √((1+R₂₂)/2), extract c and d from off-diagonals.
      exact surj_of_trace_neg1_case22 R htr_eq hsym01 hsym02 hsym12
        hrow0 hrow1 hrow2 hort01 hort02 hort12
        hcof00 hcof11 hcof22 h22
    · push_neg at h22
      have h22_eq : R.val 2 2 = -1 := by linarith
      -- R₂₂ = -1 → column 2: R₀₂² + R₁₂² = 0 → R₀₂ = R₁₂ = 0
      -- From hrow2 + h22_eq: R₂₀² + R₂₁² = 0, by symmetry R₀₂ = R₁₂ = 0
      have hrow2_zero : R.val 2 0 ^ 2 + R.val 2 1 ^ 2 = 0 := by nlinarith
      have hR20_zero : R.val 2 0 = 0 := by
        have := sq_nonneg (R.val 2 1); nlinarith [sq_nonneg (R.val 2 0)]
      have hR21_zero : R.val 2 1 = 0 := by
        have := sq_nonneg (R.val 2 0); nlinarith [sq_nonneg (R.val 2 1)]
      have hR02_zero : R.val 0 2 = 0 := by linarith [hsym02]
      have hR12_zero : R.val 1 2 = 0 := by linarith [hsym12]
      by_cases h11 : 0 < 1 + R.val 1 1
      · -- Case 2: R₂₂ = -1 and 1 + R₁₁ > 0
        exact surj_of_trace_neg1_case11 R htr_eq hsym01 hsym02 hsym12
          hrow0 hort01 hcof22 h22_eq hR02_zero hR12_zero h11
      · push_neg at h11
        have h11_eq : R.val 1 1 = -1 := by linarith
        -- Case 3: R₂₂ = -1, R₁₁ = -1 → R₀₀ = 1
        have h00_eq : R.val 0 0 = 1 := by linarith
        -- R₀₁ = 0 from row 0 norm: 1 + R₀₁² + 0 = 1
        have hR01_zero : R.val 0 1 = 0 := by nlinarith [sq_nonneg (R.val 0 1)]
        -- R = diag(1, -1, -1). Preimage: su2OfQuat 0 0 0 1
        have hunit : (0:ℝ) ^ 2 + (0:ℝ) ^ 2 + (0:ℝ) ^ 2 + (1:ℝ) ^ 2 = 1 := by norm_num
        -- Construct SU(2) element and show it maps to R = diag(1,-1,-1)
        refine ⟨su2OfQuat 0 0 0 1 hunit, Subtype.ext ?_⟩
        show adjointMatrix (su2OfQuat 0 0 0 1 hunit) = R.val
        rw [adjointMatrix_su2OfQuat]
        -- All R entries are known: R₀₀=1, R₁₁=-1, R₂₂=-1, off-diags=0
        have hR10 : R.val 1 0 = 0 := by linarith [hsym01]
        have hR20 : R.val 2 0 = 0 := by linarith [hsym02]
        have hR21 : R.val 2 1 = 0 := by linarith [hsym12]
        ext i j; fin_cases i <;> fin_cases j <;> simp [Matrix.of_apply] <;>
          linarith [h00_eq, h11_eq, h22_eq, hR01_zero, hR02_zero, hR12_zero,
                    hR10, hR20, hR21]

/-- There exists a surjective group homomorphism SU(2) → SO(3) whose kernel
    has exactly two elements ({±I}). This is the double cover of SO(3) by SU(2).

    In physics: spinors (SU(2) representations) vs vectors (SO(3) representations).
    The map is defined by the adjoint action: for A ∈ SU(2), the map
    X ↦ AXA† on 𝔰𝔲(2) ≅ ℝ³ preserves the Killing form, hence acts as
    a rotation in SO(3). -/
theorem SU2_double_covers_SO3 :
    ∃ (ρ : SpecialUnitaryGroup 2 →* SpecialOrthogonalGroup 3),
      Function.Surjective ρ ∧ Set.ncard (ρ.ker : Set (SpecialUnitaryGroup 2)) = 2 :=
  ⟨SU2_to_SO3, SU2_to_SO3_surjective, ker_ncard⟩

end SpecialOrthogonalGroup

/-- The inclusion SO(n) ↪ O(n) -/
def SO_into_O (n : ℕ) (A : SpecialOrthogonalGroup n) :
    { B : Matrix (Fin n) (Fin n) ℝ // B * Matrix.transpose B = 1 } :=
  ⟨A.val, A.prop.1⟩

-- NOTE: IsTopologicalGroup instances for SU(n) are now proved for all n in
-- CompactSimple.lean (instIsTopologicalGroupSU). The sorry'd instances that
-- were here for SU(2) and SU(3) have been removed to avoid a typeclass diamond
-- where the sorry'd specific instances would shadow the proved general instance.
-- See session 046 audit.
/-! ## Bakry-Émery Curvature and Log-Sobolev Inequality

The Ricci curvature of SU(N) with the bi-invariant (Killing) metric
⟨X,Y⟩ = -2tr(XY) is proportional to the metric itself:

  Ric(X, X) = (N/4) · ‖X‖²

This is a consequence of the general formula for compact simple Lie groups:
  Ric(X, X) = -(1/4) · B(X, X)
where B is the Killing form B(X,Y) = tr(ad_X ∘ ad_Y), and for SU(N):
  B(X, Y) = 2N · tr(XY)

Combined with our metric ⟨X,Y⟩ = -2tr(XY), this gives:
  Ric(X, X) = -(1/4) · 2N · tr(XX) = -(N/2) · tr(XX) = (N/4) · (-2tr(XX)) = (N/4) · ‖X‖²

By the Bakry-Émery criterion, this yields a log-Sobolev inequality for
the Haar measure with optimal constant ρ = N/4.

**Honesty note (session 647 audit):** none of the analytic chain above —
the bi-invariant metric, the Ricci tensor, Haar measure, the Dirichlet
form, the entropy inequality, or the Bakry-Émery criterion itself — is
formalized in this file. The definitions below record the *literature
values* of the constants only; the theorems about them are arithmetic
(positivity, specializations, and one definitional unfolding). Nothing
here proves that Haar measure on SU(N) satisfies a log-Sobolev
inequality.

Reference: Bakry & Émery, Diffusions hypercontractives (1985);
Ledoux, Concentration of measure (2001);
Eriksson, Infrastructure layer audit, Section 14.1. -/

/-- The Bakry-Émery curvature constant for SU(N): the literature value ρ
in Ric_{SU(N)} = ρ · g, where ρ = N/4 and g is the bi-invariant metric.
(Named constant only — the Ricci computation is not formalized here; see
the section-header honesty note.) -/
def bakryEmeryCurvature_SUN (N : ℕ) : ℝ := N / 4

/-- The Bakry-Émery curvature constant is positive for N ≥ 1. -/
theorem bakryEmeryCurvature_SUN_pos (N : ℕ) (hN : 1 ≤ N) :
    0 < bakryEmeryCurvature_SUN N := by
  unfold bakryEmeryCurvature_SUN
  exact div_pos (Nat.cast_pos.mpr hN) (by norm_num)

/-- The literature value of the log-Sobolev constant for Haar measure on
SU(N): by the Bakry-Émery criterion, ρ_LSI(Haar) = Ric_min = N/4.

**Honesty note (session 647 audit):** this is a *named real constant*,
defined as `bakryEmeryCurvature_SUN N`. The log-Sobolev inequality itself
— and the Bakry-Émery criterion (Ricci lower bound ⇒ LSI) that justifies
the value — is NOT formalized: no measure, Dirichlet form, or entropy
inequality appears anywhere in this development. Nothing here proves that
Haar measure on SU(N) satisfies an LSI with this (or any) constant. -/
def logSobolevConstant_SUN (N : ℕ) : ℝ := bakryEmeryCurvature_SUN N

/-- Definitional unfolding: `logSobolevConstant_SUN` is *defined* as the
curvature constant, so this is `rfl` — bookkeeping, NOT the Bakry-Émery
theorem. The genuine Bakry-Émery statement (Ric ≥ ρ·g ⇒ Haar measure
satisfies a log-Sobolev inequality with constant ρ) is a deep analytic
result that is not formalized anywhere in this development (session 647
audit; see the docstring on `logSobolevConstant_SUN`). -/
theorem logSobolevConstant_eq_curvature (N : ℕ) :
    logSobolevConstant_SUN N = bakryEmeryCurvature_SUN N := rfl

/-- The log-Sobolev constant is positive for N ≥ 1. -/
theorem logSobolevConstant_SUN_pos (N : ℕ) (hN : 1 ≤ N) :
    0 < logSobolevConstant_SUN N :=
  bakryEmeryCurvature_SUN_pos N hN

/-- Specialization: for SU(2), ρ = 1/2. -/
theorem bakryEmeryCurvature_SU2 :
    bakryEmeryCurvature_SUN 2 = 1 / 2 := by
  unfold bakryEmeryCurvature_SUN; norm_num

/-- Specialization: for SU(3) (QCD), ρ = 3/4. -/
theorem bakryEmeryCurvature_SU3 :
    bakryEmeryCurvature_SUN 3 = 3 / 4 := by
  unfold bakryEmeryCurvature_SUN; norm_num

/-- The Killing form coefficient for SU(N): B(X,Y) = 2N · tr(XY).
This is used in the Ricci curvature computation. -/
def killingFormCoefficient_SUN (N : ℕ) : ℝ := 2 * N

end PhysProof

end

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry SpecialOrthogonalGroup.adjointMatrix_orthogonal
-- NOTE: adjointMatrix_det, ker_subset_pair, surj_of_trace_pos, SU2_to_SO3_surjective,
-- and expMap_surjective are all sorry-free now (verified via #print axioms on
-- SU2_double_covers_SO3), but they are private and cannot be referenced by assert_no_sorry.
assert_no_sorry SpecialOrthogonalGroup.SU2_double_covers_SO3
assert_no_sorry SpecialOrthogonalGroup.SU2_to_SO3_surjective
assert_no_sorry SpecialOrthogonalGroup.adjointMatrix_det
assert_no_sorry SpecialOrthogonalGroup.ker_subset_pair
assert_no_sorry SpecialOrthogonalGroup.surj_of_trace_pos
end PhysProof
-- ============================================================
