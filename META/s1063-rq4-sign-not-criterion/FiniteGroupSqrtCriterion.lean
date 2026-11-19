import «META».«s1063-rq4-sign-not-criterion».TransferSignNotCriterion
import Mathlib.Analysis.Matrix.Order
import Mathlib.Analysis.Matrix.Spectrum
import Mathlib.Analysis.SpecialFunctions.Pow.Complex
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

/-!
# s1063 RQ-4: on a finite group, a symmetric transfer-matrix root exists iff the form is nonnegative

META evidence for the open decision `s919-degenerate-restatement-queue`, item RQ-4
`s919-restate-transfer-sqrt`. Companion to `TransferSignNotCriterion.lean` (same
directory), whose generic Part A (copied from `META/s1061-rq4-psd-necessity`) gives the
necessity direction.

## What is proved

Setting: `G` a finite group (`[Fintype G]`) with any topology making it a topological
group (it is then compact) and any σ-algebra with measurable singletons; `μ` the uniform
probability measure `uniformOn Set.univ` (on a finite group this is the normalised Haar
measure; that identification is standard and not restated here); any `d`, `L`, `β`; and
a temporal action `S` that is **symmetric**, `S U V = S V U`.

* `transferMatrix_eq_mulVec`, `slicePairing_eq_dotProduct`: the in-tree
  `Constructive.transferMatrix G d L β μ S` acts as the matrix
  `M U V = c · exp(-β S(U,V))`, `c = |G|^(-N)` (`N` the number of spatial links), and the
  μ-weighted pairing is `c · (star φ ⬝ᵥ ψ)`. No symmetry is needed for these two.
* `kmat_isHermitian`: `M` is Hermitian when `S` is symmetric.
* **`finite_exists_positive_symmetric_sqrt`**: if `S` is symmetric and
  `0 ≤ Re ⟪ψ, T ψ⟫` for every state `ψ`, then `T = A ∘ A` for a map `A` that is
  pairing-symmetric, ℂ-linear and has nonnegative form; `A` is multiplication by
  `CFC.sqrt M` (Mathlib's continuous functional calculus, `MatrixOrder`).
* **`finite_symmetric_sqrt_iff`**: for symmetric `S`, a pairing-symmetric square root of
  `T` exists iff `0 ≤ Re ⟪ψ, T ψ⟫` for every `ψ`. Forward is the generic necessity lemma;
  backward is the previous item. So on a finite group with the uniform measure and a
  symmetric action, nonnegativity of the transfer matrix's quadratic form is necessary
  AND sufficient; the sign of `S` enters only through that form.
* `exists_mul_self_eq_of_isHermitian`, **`finite_exists_linear_sqrt`**: for a symmetric
  action a ℂ-LINEAR square root of `T` always exists, whatever the sign of the form
  (conjugate the diagonal of complex square roots of the eigenvalues by the eigenvector
  unitary). So among linear roots it is the pairing-symmetry clause that the form decides.
* Instances: `zmod5_form_not_nonneg` (the `ℤ/5` action of the companion file fails the
  criterion, consistent with its no-root theorem); **`zmod5_has_linear_nonsymmetric_sqrt`**
  (that transfer matrix has a ℂ-linear square root, necessarily not pairing-symmetric);
  and `zero_action_has_symmetric_sqrt` (`S ≡ 0` on every finite group: the form is
  `c² |Σ ψ|² ≥ 0`, so a positive symmetric root exists).

## What is NOT proved

* Only finite groups and only the uniform measure, on raw functions. The L² groundwork
  for compact second-countable groups is already in-tree in `TransferMatrixL2.lean`: the
  bounded operator `transferL2`, tied to `transferMatrix` by
  `transferL2_coeFn_ae_eq_transferMatrix`, self-adjoint for symmetric actions
  (`transferL2_isSelfAdjoint`), the positivity criterion
  `transferL2_isPositive_iff_scalarPositive`, and the CFC root
  (`transferL2_isPositive_iff_exists_sqrt`: positive iff exactly one positive square root).
  `finite_symmetric_sqrt_iff` is a raw-function, finite-group special case of that
  criterion (with the discrete topology every action is continuous); its necessity
  direction is more general only in allowing non-linear pairing-symmetric roots (the
  s1061 Part A argument). Only the restatement of the axiom, the RQ-4 build item, is
  untouched.
* The symmetry hypothesis on `S` is used (it makes `M` Hermitian). Without it the iff is
  not claimed. `pairingSymmetric_comp_self` shows `A ∘ A` is pairing-symmetric whenever
  `A` is, so a `T` that is not pairing-symmetric has no pairing-symmetric root whatever
  its form; whether non-symmetric actions give such a `T` with nonnegative form is not
  explored here.
* Raw functions, not L² classes; on a finite set with the uniform measure they agree
  (full support), and `PairingSymmetric` is the raw-function form of self-adjointness.
* No in-tree statement, axiom or count is changed.
-/

namespace PhysProof.S1063RQ4

open MeasureTheory ProbabilityTheory PhysProof.Constructive Matrix Unitary
open scoped MatrixOrder ComplexOrder

section FiniteGroup

variable {G : Type*} [Group G] [Fintype G] [TopologicalSpace G] [IsTopologicalGroup G]
  [MeasurableSpace G] [MeasurableSingletonClass G]

omit [Group G] [Fintype G] [TopologicalSpace G] [IsTopologicalGroup G]
  [MeasurableSingletonClass G] in
/-- `A ∘ A` is pairing-symmetric whenever `A` is (any measure, any group): so only a
pairing-symmetric `T` can have a pairing-symmetric square root. -/
theorem pairingSymmetric_comp_self {d L : ℕ} (μ : Measure G) (A : Slice d L G → Slice d L G)
    (hA : PairingSymmetric μ A) : PairingSymmetric μ (fun ψ => A (A ψ)) := by
  intro φ ψ
  rw [hA, hA]

/-- The per-configuration mass of the product of uniform measures: `|G|^(-N)`. -/
noncomputable def cellMass (G : Type*) [Fintype G] (d L : ℕ) : ℝ :=
  ((Fintype.card G : ℝ)⁻¹) ^ ((d - 1) * L ^ (d - 1))

omit [TopologicalSpace G] [IsTopologicalGroup G] [MeasurableSpace G]
  [MeasurableSingletonClass G] in
lemma cellMass_pos (d L : ℕ) : 0 < cellMass G d L := by
  unfold cellMass
  have : (0 : ℝ) < Fintype.card G := by exact_mod_cast Fintype.card_pos
  positivity

omit [Group G] [TopologicalSpace G] [IsTopologicalGroup G] in
lemma uniform_singleton (g : G) : (uniformOn Set.univ : Measure G) {g} = (Fintype.card G : ENNReal)⁻¹ := by
  rw [uniformOn_univ, Measure.count_singleton, one_div]

omit [Group G] [TopologicalSpace G] [IsTopologicalGroup G] in
lemma pi_uniform_real_singleton [Nonempty G] (d L : ℕ) (V : Fin ((d - 1) * L ^ (d - 1)) → G) :
    (Measure.pi fun _ : Fin ((d - 1) * L ^ (d - 1)) =>
      (uniformOn Set.univ : Measure G)).real {V} = cellMass G d L := by
  rw [measureReal_def, Measure.pi_singleton]
  simp only [uniform_singleton, Finset.prod_const, Finset.card_univ, Fintype.card_fin]
  rw [ENNReal.toReal_pow, ENNReal.toReal_inv, ENNReal.toReal_natCast]
  rfl

omit [Group G] [TopologicalSpace G] [IsTopologicalGroup G] in
lemma integral_pi_uniform [Nonempty G] (d L : ℕ) (f : (Fin ((d - 1) * L ^ (d - 1)) → G) → ℂ) :
    ∫ V, f V ∂(Measure.pi fun _ : Fin ((d - 1) * L ^ (d - 1)) =>
      (uniformOn Set.univ : Measure G)) = (cellMass G d L : ℂ) * ∑ V, f V := by
  rw [integral_fintype Integrable.of_finite]
  simp only [pi_uniform_real_singleton, Complex.real_smul, Finset.mul_sum]

/-- The transfer matrix as a matrix: `M U V = c · exp(-β S(U,V))`. -/
noncomputable def kmat (G : Type*) [Fintype G] (d L : ℕ) (β : ℝ)
    (S : (Fin ((d - 1) * L ^ (d - 1)) → G) → (Fin ((d - 1) * L ^ (d - 1)) → G) → ℝ) :
    Matrix (Fin ((d - 1) * L ^ (d - 1)) → G) (Fin ((d - 1) * L ^ (d - 1)) → G) ℂ :=
  fun U V => ((cellMass G d L * Real.exp (-β * S U V) : ℝ) : ℂ)

/-- The in-tree transfer matrix on a finite group with the uniform measure, typed on raw
slice states. -/
noncomputable def TG (G : Type*) [Group G] [Fintype G] [TopologicalSpace G]
    [IsTopologicalGroup G] [MeasurableSpace G] (d L : ℕ) (β : ℝ)
    (S : (Fin ((d - 1) * L ^ (d - 1)) → G) → (Fin ((d - 1) * L ^ (d - 1)) → G) → ℝ) :
    Slice d L G → Slice d L G :=
  transferMatrix G d L β (uniformOn Set.univ) S

/-- **The transfer matrix is matrix multiplication by `kmat`** (no symmetry needed). -/
theorem transferMatrix_eq_mulVec (d L : ℕ) (β : ℝ)
    (S : (Fin ((d - 1) * L ^ (d - 1)) → G) → (Fin ((d - 1) * L ^ (d - 1)) → G) → ℝ)
    (ψ : Slice d L G) : TG G d L β S ψ = kmat G d L β S *ᵥ ψ := by
  funext U
  show ∫ V, Complex.exp (-(β : ℂ) * ((S U V : ℝ) : ℂ)) * ψ V
      ∂(Measure.pi fun _ : Fin ((d - 1) * L ^ (d - 1)) => (uniformOn Set.univ : Measure G)) = _
  rw [integral_pi_uniform]
  simp only [mulVec, dotProduct, kmat, cexp_eq, Finset.mul_sum]
  refine Finset.sum_congr rfl (fun V _ => ?_)
  push_cast
  ring

omit [TopologicalSpace G] [IsTopologicalGroup G] in
/-- **The μ-weighted pairing is `c · (star φ ⬝ᵥ ψ)`.** -/
theorem slicePairing_eq_dotProduct (d L : ℕ) (φ ψ : Slice d L G) :
    slicePairing (uniformOn Set.univ : Measure G) φ ψ = (cellMass G d L : ℂ) * (star φ ⬝ᵥ ψ) := by
  unfold slicePairing
  rw [integral_pi_uniform]
  rfl

omit [Group G] [TopologicalSpace G] [IsTopologicalGroup G] [MeasurableSpace G]
  [MeasurableSingletonClass G] in
/-- `kmat` is Hermitian when the action is symmetric. -/
theorem kmat_isHermitian (d L : ℕ) (β : ℝ)
    (S : (Fin ((d - 1) * L ^ (d - 1)) → G) → (Fin ((d - 1) * L ^ (d - 1)) → G) → ℝ)
    (hS : ∀ U V, S U V = S V U) : (kmat G d L β S).IsHermitian := by
  ext U V
  simp only [conjTranspose_apply, kmat, RCLike.star_def, Complex.conj_ofReal, hS V U]

/-- For a Hermitian matrix the quadratic form is real. -/
lemma im_form_eq_zero {n : Type*} [Fintype n] {M : Matrix n n ℂ} (hM : M.IsHermitian)
    (x : n → ℂ) : (star x ⬝ᵥ M *ᵥ x).im = 0 := by
  have h := congrArg Complex.im (hM.star_dotProduct_mulVec_comm x x)
  simp only [Complex.star_def, Complex.conj_im] at h
  linarith

/-- A nonnegative form on a symmetric action makes `kmat` positive semidefinite. -/
theorem kmat_posSemidef (d L : ℕ) (β : ℝ)
    (S : (Fin ((d - 1) * L ^ (d - 1)) → G) → (Fin ((d - 1) * L ^ (d - 1)) → G) → ℝ)
    (hS : ∀ U V, S U V = S V U)
    (hform : ∀ ψ : Slice d L G,
      0 ≤ (slicePairing (uniformOn Set.univ : Measure G) ψ (TG G d L β S ψ)).re) :
    (kmat G d L β S).PosSemidef := by
  have hH := kmat_isHermitian d L β S hS
  refine PosSemidef.of_dotProduct_mulVec_nonneg hH (fun x => ?_)
  have h := hform x
  rw [slicePairing_eq_dotProduct, transferMatrix_eq_mulVec, Complex.re_ofReal_mul] at h
  have hre : 0 ≤ (star x ⬝ᵥ kmat G d L β S *ᵥ x).re :=
    (mul_nonneg_iff_of_pos_left (cellMass_pos d L)).mp h
  exact Complex.nonneg_iff.mpr ⟨hre, (im_form_eq_zero hH x).symm⟩

/-- **Sufficiency on a finite group.** For a symmetric action whose transfer matrix has a
nonnegative quadratic form, `T = A ∘ A` with `A` pairing-symmetric, with nonnegative form
and ℂ-linear: `A` is multiplication by `CFC.sqrt (kmat …)`. -/
theorem finite_exists_positive_symmetric_sqrt (d L : ℕ) (β : ℝ)
    (S : (Fin ((d - 1) * L ^ (d - 1)) → G) → (Fin ((d - 1) * L ^ (d - 1)) → G) → ℝ)
    (hS : ∀ U V, S U V = S V U)
    (hform : ∀ ψ : SpatialLatticeHilbert d L G,
      0 ≤ (slicePairing (d := d) (L := L) (uniformOn Set.univ : Measure G) ψ
        (transferMatrix G d L β (uniformOn Set.univ) S ψ)).re) :
    ∃ A : SpatialLatticeHilbert d L G → SpatialLatticeHilbert d L G,
      PairingSymmetric (d := d) (L := L) (uniformOn Set.univ : Measure G) A ∧
      (∀ ψ, 0 ≤ (slicePairing (d := d) (L := L) (uniformOn Set.univ : Measure G) ψ (A ψ)).re) ∧
      (∀ (c : ℂ) (φ ψ : SpatialLatticeHilbert d L G),
        A (fun V => c * φ V + ψ V) = fun V => c * A φ V + A ψ V) ∧
      ∀ ψ, transferMatrix G d L β (uniformOn Set.univ) S ψ = A (A ψ) := by
  classical
  have hPSD := kmat_posSemidef d L β S hS hform
  have hM0 : 0 ≤ kmat G d L β S := nonneg_iff_posSemidef.mpr hPSD
  set B := CFC.sqrt (kmat G d L β S) with hB_def
  have hBpsd : B.PosSemidef := nonneg_iff_posSemidef.mp (CFC.sqrt_nonneg _)
  have hBB : B * B = kmat G d L β S := CFC.sqrt_mul_sqrt_self _ hM0
  refine ⟨fun ψ => B *ᵥ ψ, ?_, ?_, ?_, ?_⟩
  · intro φ ψ
    show slicePairing (uniformOn Set.univ : Measure G) (B *ᵥ φ) ψ =
      slicePairing (uniformOn Set.univ : Measure G) φ (B *ᵥ ψ)
    rw [slicePairing_eq_dotProduct, slicePairing_eq_dotProduct, star_mulVec,
      ← dotProduct_mulVec, hBpsd.isHermitian.eq]
  · intro ψ
    show 0 ≤ (slicePairing (uniformOn Set.univ : Measure G) ψ (B *ᵥ ψ)).re
    rw [slicePairing_eq_dotProduct, Complex.re_ofReal_mul]
    exact mul_nonneg (cellMass_pos d L).le
      (Complex.nonneg_iff.mp (hBpsd.dotProduct_mulVec_nonneg ψ)).1
  · intro c φ ψ
    funext U
    show ∑ V, B U V * (c * φ V + ψ V) = c * ∑ V, B U V * φ V + ∑ V, B U V * ψ V
    rw [Finset.mul_sum, ← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl (fun V _ => ?_)
    ring
  · show ∀ ψ : Slice d L G, TG G d L β S ψ = B *ᵥ (B *ᵥ ψ)
    intro ψ
    rw [mulVec_mulVec, hBB, transferMatrix_eq_mulVec]

/-- **The finite-group criterion.** For a symmetric action on a finite group with the
uniform measure, the in-tree transfer matrix has a pairing-symmetric square root iff its
quadratic form is nonnegative. -/
theorem finite_symmetric_sqrt_iff (d L : ℕ) (β : ℝ)
    (S : (Fin ((d - 1) * L ^ (d - 1)) → G) → (Fin ((d - 1) * L ^ (d - 1)) → G) → ℝ)
    (hS : ∀ U V, S U V = S V U) :
    (∃ A : SpatialLatticeHilbert d L G → SpatialLatticeHilbert d L G,
      PairingSymmetric (d := d) (L := L) (uniformOn Set.univ : Measure G) A ∧
      ∀ ψ, transferMatrix G d L β (uniformOn Set.univ) S ψ = A (A ψ)) ↔
    ∀ ψ : SpatialLatticeHilbert d L G,
      0 ≤ (slicePairing (d := d) (L := L) (uniformOn Set.univ : Measure G) ψ
        (transferMatrix G d L β (uniformOn Set.univ) S ψ)).re := by
  constructor
  · rintro ⟨A, hA, hT⟩ ψ
    exact form_nonneg_of_symmetric_sqrt _ (transferMatrix G d L β (uniformOn Set.univ) S)
      A hA hT ψ
  · intro hform
    obtain ⟨A, hA, -, -, hT⟩ := finite_exists_positive_symmetric_sqrt d L β S hS hform
    exact ⟨A, hA, hT⟩

/-- **Control: the zero action on any finite group.** The form is `c² |Σ ψ|² ≥ 0`, so a
pairing-symmetric, positive, ℂ-linear square root exists. -/
theorem zero_action_has_symmetric_sqrt (d L : ℕ) (β : ℝ) :
    ∃ A : SpatialLatticeHilbert d L G → SpatialLatticeHilbert d L G,
      PairingSymmetric (d := d) (L := L) (uniformOn Set.univ : Measure G) A ∧
      (∀ ψ, 0 ≤ (slicePairing (d := d) (L := L) (uniformOn Set.univ : Measure G) ψ (A ψ)).re) ∧
      (∀ (c : ℂ) (φ ψ : SpatialLatticeHilbert d L G),
        A (fun V => c * φ V + ψ V) = fun V => c * A φ V + A ψ V) ∧
      ∀ ψ, transferMatrix G d L β (uniformOn Set.univ) (fun _ _ => 0) ψ = A (A ψ) := by
  refine finite_exists_positive_symmetric_sqrt d L β _ (fun _ _ => rfl) ?_
  show ∀ ψ : Slice d L G,
    0 ≤ (slicePairing (uniformOn Set.univ : Measure G) ψ (TG G d L β (fun _ _ => 0) ψ)).re
  intro ψ
  rw [slicePairing_eq_dotProduct, transferMatrix_eq_mulVec, Complex.re_ofReal_mul]
  refine mul_nonneg (cellMass_pos d L).le ?_
  have h : star ψ ⬝ᵥ kmat G d L β (fun _ _ => 0) *ᵥ ψ =
      ((cellMass G d L : ℝ) : ℂ) * (star (∑ V, ψ V) * ∑ V, ψ V) := by
    simp only [dotProduct, mulVec, kmat, mul_zero, Real.exp_zero, mul_one, Pi.star_apply,
      star_sum, Finset.mul_sum, Finset.sum_mul]
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl (fun U _ => Finset.sum_congr rfl (fun V _ => ?_))
    ring
  rw [h, Complex.re_ofReal_mul]
  refine mul_nonneg (cellMass_pos d L).le ?_
  rw [RCLike.star_def, Complex.conj_mul']
  norm_cast
  positivity

/-- Every Hermitian complex matrix is the square of a complex matrix, Hermitian or not:
conjugate the diagonal of principal complex square roots of the eigenvalues by the
eigenvector unitary. -/
lemma exists_mul_self_eq_of_isHermitian {n : Type*} [Fintype n] [DecidableEq n]
    {M : Matrix n n ℂ} (hM : M.IsHermitian) : ∃ B : Matrix n n ℂ, B * B = M := by
  refine ⟨conjStarAlgAut ℂ _ hM.eigenvectorUnitary
    (diagonal fun i => ((hM.eigenvalues i : ℝ) : ℂ) ^ (2⁻¹ : ℂ)), ?_⟩
  rw [← map_mul, diagonal_mul_diagonal]
  conv_rhs => rw [hM.spectral_theorem]
  congr 2
  funext i
  rw [← sq, Complex.cpow_ofNat_inv_pow]
  rfl

/-- **A ℂ-linear root always exists** for a symmetric action on a finite group, whatever
the sign of the form: multiplication by any complex matrix square root of `kmat`. So the
pairing-symmetry clause, not linearity, is what the form decides. -/
theorem finite_exists_linear_sqrt (d L : ℕ) (β : ℝ)
    (S : (Fin ((d - 1) * L ^ (d - 1)) → G) → (Fin ((d - 1) * L ^ (d - 1)) → G) → ℝ)
    (hS : ∀ U V, S U V = S V U) :
    ∃ A : SpatialLatticeHilbert d L G → SpatialLatticeHilbert d L G,
      (∀ (c : ℂ) (φ ψ : SpatialLatticeHilbert d L G),
        A (fun V => c * φ V + ψ V) = fun V => c * A φ V + A ψ V) ∧
      ∀ ψ, transferMatrix G d L β (uniformOn Set.univ) S ψ = A (A ψ) := by
  classical
  obtain ⟨B, hBB⟩ := exists_mul_self_eq_of_isHermitian (kmat_isHermitian d L β S hS)
  refine ⟨fun ψ => B *ᵥ ψ, ?_, ?_⟩
  · intro c φ ψ
    funext U
    show ∑ V, B U V * (c * φ V + ψ V) = c * ∑ V, B U V * φ V + ∑ V, B U V * ψ V
    rw [Finset.mul_sum, ← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl (fun V _ => ?_)
    ring
  · show ∀ ψ : Slice d L G, TG G d L β S ψ = B *ᵥ (B *ᵥ ψ)
    intro ψ
    rw [mulVec_mulVec, hBB, transferMatrix_eq_mulVec]

end FiniteGroup

/-- The `ℤ/5` action of the companion file fails the finite-group criterion (its form is
negative at the rational test state), consistent with `zmod5_no_symmetric_sqrt`. -/
theorem zmod5_form_not_nonneg :
    ¬ ∀ ψ : SpatialLatticeHilbert 2 1 G5,
      0 ≤ (slicePairing (d := 2) (L := 1) (uniformOn Set.univ : Measure G5) ψ
        (transferMatrix G5 2 1 1 (uniformOn Set.univ) S5 ψ)).re :=
  fun h => absurd (h testState) (not_le.mpr form_testState_neg)

/-- The criterion and the direct proof agree on `ℤ/5`: the iff turns the failed form into
non-existence of a symmetric root. -/
example : ¬ ∃ A : SpatialLatticeHilbert 2 1 G5 → SpatialLatticeHilbert 2 1 G5,
    PairingSymmetric (d := 2) (L := 1) (uniformOn Set.univ : Measure G5) A ∧
    ∀ ψ, transferMatrix G5 2 1 1 (uniformOn Set.univ) S5 ψ = A (A ψ) :=
  fun h => zmod5_form_not_nonneg ((finite_symmetric_sqrt_iff 2 1 1 S5 S5_symm).mp h)

/-- **On `ℤ/5` the symmetry clause is load-bearing.** The transfer matrix of the
companion file has a ℂ-linear square root, and no such root is pairing-symmetric
(`zmod5_no_symmetric_sqrt`). A restatement asking only for a linear root would hold here
with no positivity hypothesis. -/
theorem zmod5_has_linear_nonsymmetric_sqrt :
    ∃ A : SpatialLatticeHilbert 2 1 G5 → SpatialLatticeHilbert 2 1 G5,
      (∀ (c : ℂ) (φ ψ : SpatialLatticeHilbert 2 1 G5),
        A (fun V => c * φ V + ψ V) = fun V => c * A φ V + A ψ V) ∧
      (∀ ψ, transferMatrix G5 2 1 1 μ5 S5 ψ = A (A ψ)) ∧
      ¬ PairingSymmetric (d := 2) (L := 1) μ5 A := by
  obtain ⟨A, hlin, hT⟩ := finite_exists_linear_sqrt (G := G5) 2 1 1 S5 S5_symm
  exact ⟨A, hlin, hT, fun hsym => zmod5_no_symmetric_sqrt ⟨A, hsym, hT⟩⟩

#check (finite_symmetric_sqrt_iff (G := G5) 2 1 1 S5 S5_symm)
#check (zero_action_has_symmetric_sqrt (G := G5) 2 1 1)

end PhysProof.S1063RQ4

/-! ## Kernel evidence (all 20 declarations of this file) -/

#print axioms PhysProof.S1063RQ4.pairingSymmetric_comp_self
#print axioms PhysProof.S1063RQ4.cellMass
#print axioms PhysProof.S1063RQ4.cellMass_pos
#print axioms PhysProof.S1063RQ4.uniform_singleton
#print axioms PhysProof.S1063RQ4.pi_uniform_real_singleton
#print axioms PhysProof.S1063RQ4.integral_pi_uniform
#print axioms PhysProof.S1063RQ4.kmat
#print axioms PhysProof.S1063RQ4.TG
#print axioms PhysProof.S1063RQ4.transferMatrix_eq_mulVec
#print axioms PhysProof.S1063RQ4.slicePairing_eq_dotProduct
#print axioms PhysProof.S1063RQ4.kmat_isHermitian
#print axioms PhysProof.S1063RQ4.im_form_eq_zero
#print axioms PhysProof.S1063RQ4.kmat_posSemidef
#print axioms PhysProof.S1063RQ4.finite_exists_positive_symmetric_sqrt
#print axioms PhysProof.S1063RQ4.finite_symmetric_sqrt_iff
#print axioms PhysProof.S1063RQ4.zero_action_has_symmetric_sqrt
#print axioms PhysProof.S1063RQ4.exists_mul_self_eq_of_isHermitian
#print axioms PhysProof.S1063RQ4.finite_exists_linear_sqrt
#print axioms PhysProof.S1063RQ4.zmod5_form_not_nonneg
#print axioms PhysProof.S1063RQ4.zmod5_has_linear_nonsymmetric_sqrt

assert_pure_kernel PhysProof.S1063RQ4.pairingSymmetric_comp_self
assert_pure_kernel PhysProof.S1063RQ4.cellMass
assert_pure_kernel PhysProof.S1063RQ4.cellMass_pos
assert_pure_kernel PhysProof.S1063RQ4.uniform_singleton
assert_pure_kernel PhysProof.S1063RQ4.pi_uniform_real_singleton
assert_pure_kernel PhysProof.S1063RQ4.integral_pi_uniform
assert_pure_kernel PhysProof.S1063RQ4.kmat
assert_pure_kernel PhysProof.S1063RQ4.TG
assert_pure_kernel PhysProof.S1063RQ4.transferMatrix_eq_mulVec
assert_pure_kernel PhysProof.S1063RQ4.slicePairing_eq_dotProduct
assert_pure_kernel PhysProof.S1063RQ4.kmat_isHermitian
assert_pure_kernel PhysProof.S1063RQ4.im_form_eq_zero
assert_pure_kernel PhysProof.S1063RQ4.kmat_posSemidef
assert_pure_kernel PhysProof.S1063RQ4.finite_exists_positive_symmetric_sqrt
assert_pure_kernel PhysProof.S1063RQ4.finite_symmetric_sqrt_iff
assert_pure_kernel PhysProof.S1063RQ4.zero_action_has_symmetric_sqrt
assert_pure_kernel PhysProof.S1063RQ4.exists_mul_self_eq_of_isHermitian
assert_pure_kernel PhysProof.S1063RQ4.finite_exists_linear_sqrt
assert_pure_kernel PhysProof.S1063RQ4.zmod5_form_not_nonneg
assert_pure_kernel PhysProof.S1063RQ4.zmod5_has_linear_nonsymmetric_sqrt
