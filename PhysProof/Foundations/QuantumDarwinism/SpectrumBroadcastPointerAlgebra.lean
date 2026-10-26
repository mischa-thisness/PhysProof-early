/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Foundations.QuantumDarwinism.SpectrumBroadcastCommonPointer
import Mathlib.Analysis.InnerProductSpace.JointEigenspace

/- @dashboard
id: spectrum_broadcast_pointer_algebra
label: Common pointer operator algebra
phase: 6
difficulty: hard
blocks:
blockedBy: spectrum_broadcast_common_pointer
desc: Vanishing actual common pointer loss is equivalent to commuting local system coefficients.
relevance: Gives an operator criterion for one common pointer basis and actual saturated SBS.
integrity: 100
findings: 0
contagion: 0
---
Adjoint closure and simultaneous Hermitian diagonalization earn the common basis.
A singular mixed Z/X record state has zero individual projective discords but
positive attained common loss. It explicitly fails local information saturation.
Original opaque Quantum Darwinism interfaces and axioms remain unchanged.
-/

/-!
# The actual common pointer algebra

System coefficient matrices of all three actual local density matrices must
share one diagonalizing basis. Their adjoint-closed algebra gives a criterion
that includes singular states and degenerate system marginals.
-/

set_option autoImplicit false
noncomputable section
open scoped BigOperators RealInnerProductSpace Matrix ComplexOrder MatrixOrder Kronecker

namespace PhysProof.QuantumDarwinism.SpectrumBroadcastPointerAlgebra
open SpectrumBroadcastCommonPointer FiniteQuantumProjectiveDiscord
open SpectrumBroadcastConditionalIndependence SpectrumBroadcastInformationLoss
open SpectrumBroadcastPointerDephasing SpectrumBroadcastQuantumCriterion
open SpectrumBroadcastQuantumApproximation FiniteQuantumHolevoSaturation
open SpectrumBroadcastDiagonalCriterion
  (fairWeights fairWeights_apply FixedPointerSBS3 totalCorrelation)
open FiniteQuantumRecordNondisturbance

variable {ι a b c : Type*} [Fintype ι] [DecidableEq ι]
  [Fintype a] [DecidableEq a] [Fintype b] [DecidableEq b]
  [Fintype c] [DecidableEq c]

/-- An environment matrix coefficient, retaining the actual system operator. -/
def systemBlock (ρ : MState (ι × a)) (x y : a) : Matrix ι ι ℂ :=
  fun i j => ρ.m (i,x) (j,y)

/-- Hermiticity makes the complete coefficient family closed under adjoints. -/
theorem systemBlock_star (ρ : MState (ι × a)) (x y : a) :
    (systemBlock ρ x y).conjTranspose = systemBlock ρ y x := by
  ext i j
  exact ρ.M.H.apply (i,y) (j,x)

/-- A system rotation conjugates each actual coefficient by that same unitary. -/
theorem systemBlock_rotated (ρ : MState (ι × a)) (U : Matrix.unitaryGroup ι ℂ)
    (x y : a) : systemBlock (rotated ρ U) x y =
      Unitary.conjStarAlgAut ℂ (Matrix ι ι ℂ) U (systemBlock ρ x y) := by
  ext i j
  rw [systemBlock,rotated_apply]
  change _ = (U.val * systemBlock ρ x y * U.val.conjTranspose) i j
  simp only [Matrix.mul_apply,Matrix.conjTranspose_apply,Finset.sum_mul,systemBlock]
  rw [Finset.sum_comm]

/-- Pointer dephasing fixes a local state exactly when all its coefficients are diagonal. -/
theorem pointer_fixed_iff_blocks_diagonal (ρ : MState (ι × a)) :
    pointerDephase ρ = ρ ↔ ∀ x y, (systemBlock ρ x y).IsDiag := by
  constructor
  · intro h x y i j hij
    have he := congrArg (fun σ : MState (ι × a) => σ.m (i,x) (j,y)) h
    dsimp only at he
    rw [pointerDephase_apply,if_neg hij] at he
    exact he.symm
  · intro h
    apply MState.ext_m
    ext ⟨i,x⟩ ⟨j,y⟩
    rw [pointerDephase_apply]
    split_ifs with hij
    · rfl
    · exact (h x y hij).symm

/-- Index all environment coefficients from all three actual reductions together. -/
abbrev BlockIndex (a b c : Type*) := (a × a) ⊕ (b × b) ⊕ (c × c)

/-- One coefficient family, with the same system index for every fragment. -/
def localSystemBlock (ρ : MState (ι × (a × b × c))) :
    BlockIndex a b c → Matrix ι ι ℂ :=
  Sum.elim (fun p => systemBlock (firstFragment ρ) p.1 p.2)
    (Sum.elim (fun p => systemBlock (secondFragment ρ) p.1 p.2)
      (fun p => systemBlock (thirdFragment ρ) p.1 p.2))

/-- Swap the two environment indices without changing the fragment. -/
def swapBlock : BlockIndex a b c → BlockIndex a b c :=
  Sum.map Prod.swap (Sum.map Prod.swap Prod.swap)

theorem localSystemBlock_star (ρ : MState (ι × (a × b × c)))
    (k : BlockIndex a b c) :
    (localSystemBlock ρ k).conjTranspose = localSystemBlock ρ (swapBlock k) := by
  rcases k with p | (p | p) <;> exact systemBlock_star _ _ _

theorem localSystemBlock_rotated (ρ : MState (ι × (a × b × c)))
    (U : Matrix.unitaryGroup ι ℂ) (k : BlockIndex a b c) :
    localSystemBlock (rotated ρ U) k =
      Unitary.conjStarAlgAut ℂ (Matrix ι ι ℂ) U (localSystemBlock ρ k) := by
  rcases k with p | (p | p)
  · simpa only [localSystemBlock,Sum.elim_inl,(fragment_rotated ρ U).1]
      using systemBlock_rotated (firstFragment ρ) U p.1 p.2
  · simpa only [localSystemBlock,Sum.elim_inr,Sum.elim_inl,(fragment_rotated ρ U).2.2.1]
      using systemBlock_rotated (secondFragment ρ) U p.1 p.2
  · simpa only [localSystemBlock,Sum.elim_inr,(fragment_rotated ρ U).2.2.2]
      using systemBlock_rotated (thirdFragment ρ) U p.1 p.2

theorem local_fixed_iff_blocks_diagonal (ρ : MState (ι × (a × b × c))) :
    LocalPointerFixed ρ ↔ ∀ k, (localSystemBlock ρ k).IsDiag := by
  simp only [LocalPointerFixed,pointer_fixed_iff_blocks_diagonal]
  constructor
  · rintro ⟨h₁,h₂,h₃⟩ (p | (p | p))
    · exact h₁ _ _
    · exact h₂ _ _
    · exact h₃ _ _
  · intro h
    exact ⟨fun x y => h (.inl (x,y)),fun x y => h (.inr (.inl (x,y))),
      fun x y => h (.inr (.inr (x,y)))⟩

/-- The finite actual coefficient algebra is commutative, including adjoints. -/
def BlocksCommute (ρ : MState (ι × (a × b × c))) : Prop :=
  ∀ k l, Commute (localSystemBlock ρ k) (localSystemBlock ρ l)

omit [DecidableEq ι] in
theorem diagonal_commute {A B : Matrix ι ι ℂ} (hA : A.IsDiag) (hB : B.IsDiag) :
    Commute A B := by
  classical
  rw [← hA.diagonal_diag,← hB.diagonal_diag]
  exact Matrix.commute_diagonal _ _

/-- A common pointer basis forces every cross-fragment pair of coefficients to commute. -/
theorem blocks_commute_of_common_pointer (ρ : MState (ι × (a × b × c)))
    (h : commonPointerLoss ρ = 0) : BlocksCommute ρ := by
  obtain ⟨U,hU⟩ := (common_loss_zero_iff ρ).mp h
  have hd := (local_fixed_iff_blocks_diagonal _).mp hU
  intro k l
  have hc := diagonal_commute (hd k) (hd l)
  rw [localSystemBlock_rotated,localSystemBlock_rotated] at hc
  exact hc.of_map (Unitary.conjStarAlgAut ℂ (Matrix ι ι ℂ) U).injective

/-- Twice the Hermitian real part and twice the negative Hermitian imaginary part. -/
def hermitianParts {κ : Type*} (A : κ → Matrix ι ι ℂ) :
    κ × Bool → Matrix ι ι ℂ :=
  fun k => if k.2 then A k.1 + (A k.1).conjTranspose
    else Complex.I • (A k.1 - (A k.1).conjTranspose)

omit [Fintype ι] [DecidableEq ι] in
theorem hermitianParts_hermitian {κ : Type*} (A : κ → Matrix ι ι ℂ)
    (k : κ × Bool) : (hermitianParts A k).IsHermitian := by
  rcases k with ⟨k,b⟩
  cases b
  · change (Complex.I • (A k - (A k).conjTranspose)).conjTranspose =
      Complex.I • (A k - (A k).conjTranspose)
    simp only [Matrix.conjTranspose_smul,Matrix.conjTranspose_sub,
      Matrix.conjTranspose_conjTranspose,Complex.star_def,Complex.conj_I,
      neg_smul,smul_sub]
    abel
  · change (A k + (A k).conjTranspose).conjTranspose = A k + (A k).conjTranspose
    simp only [Matrix.conjTranspose_add,Matrix.conjTranspose_conjTranspose,add_comm]

omit [DecidableEq ι] in
theorem commute_smul_left (r : ℂ) {A B : Matrix ι ι ℂ} (h : Commute A B) :
    Commute (r • A) B := by
  change (r • A) * B = B * (r • A)
  rw [Matrix.smul_mul,Matrix.mul_smul,h.eq]

omit [DecidableEq ι] in
theorem commute_smul_right (r : ℂ) {A B : Matrix ι ι ℂ} (h : Commute A B) :
    Commute A (r • B) := (commute_smul_left r h.symm).symm

omit [DecidableEq ι] in
theorem hermitianParts_commute {κ : Type*} (A : κ → Matrix ι ι ℂ)
    (swap : κ → κ) (hstar : ∀ k, (A k).conjTranspose = A (swap k))
    (h : ∀ k l, Commute (A k) (A l)) :
    ∀ k l, Commute (hermitianParts A k) (hermitianParts A l) := by
  rintro ⟨k,x⟩ ⟨l,y⟩
  cases x <;> cases y <;> simp only [hermitianParts,Bool.false_eq_true,if_false,if_true,hstar]
  · exact commute_smul_right _ (commute_smul_left _
      (((h k l).sub_right (h k (swap l))).sub_left
        ((h (swap k) l).sub_right (h (swap k) (swap l)))))
  · exact commute_smul_left _
      (((h k l).add_right (h k (swap l))).sub_left
        ((h (swap k) l).add_right (h (swap k) (swap l))))
  · exact commute_smul_right _
      (((h k l).sub_right (h k (swap l))).add_left
        ((h (swap k) l).sub_right (h (swap k) (swap l))))
  · exact ((h k l).add_right (h k (swap l))).add_left
      ((h (swap k) l).add_right (h (swap k) (swap l)))

/-- A commuting Hermitian family has one actual unitary diagonalizing every member. -/
theorem simultaneous_hermitian_diagonalization {κ : Type*}
    (B : κ → Matrix ι ι ℂ) (hB : ∀ k, (B k).IsHermitian)
    (hC : ∀ k l, Commute (B k) (B l)) :
    ∃ U : Matrix.unitaryGroup ι ℂ,
      ∀ k, (Unitary.conjStarAlgAut ℂ (Matrix ι ι ℂ) U (B k)).IsDiag := by
  classical
  let E := EuclideanSpace ℂ ι
  let e : OrthonormalBasis ι ℂ E := EuclideanSpace.basisFun ι ℂ
  let Φ : Matrix ι ι ℂ ≃ₐ[ℂ] Module.End ℂ E := Matrix.toLinAlgEquiv e.toBasis
  let T : κ → Module.End ℂ E := fun k => Φ (B k)
  have hT : ∀ k, (T k).IsSymmetric := by
    intro k
    change (Matrix.toEuclideanLin (B k)).IsSymmetric
    exact Matrix.isSymmetric_toEuclideanLin_iff.mpr (hB k)
  have hTC : Pairwise (fun k l => Commute (T k) (T l)) := by
    intro k l _
    exact (hC k l).map Φ
  let W : (κ → ℂ) → Submodule ℂ E :=
    fun χ => ⨅ k, Module.End.eigenspace (T k) (χ k)
  have hO : OrthogonalFamily ℂ (fun χ => W χ) (fun χ => (W χ).subtypeₗᵢ) :=
    LinearMap.IsSymmetric.orthogonalFamily_iInf_eigenspaces hT
  have hspan : (⨆ χ, W χ) = ⊤ :=
    LinearMap.IsSymmetric.iSup_iInf_eq_top_of_commute hT hTC
  have hW : DirectSum.IsInternal W := by
    apply hO.isInternal_iff.mpr
    rw [hspan,Submodule.top_orthogonal_eq_bot]
  let J := {χ : κ → ℂ // W χ ≠ ⊥}
  letI : Fintype J := hW.submodule_iSupIndep.fintypeNeBotOfFiniteDimensional
  let W' : J → Submodule ℂ E := fun χ => W χ.val
  have hW' : DirectSum.IsInternal W' := DirectSum.isInternal_ne_bot_iff.mpr hW
  have hO' : OrthogonalFamily ℂ (fun χ : J => W' χ)
      (fun χ => (W' χ).subtypeₗᵢ) := hO.comp Subtype.val_injective
  have hn : Module.finrank ℂ E = Fintype.card ι := finrank_euclideanSpace
  let b₀ := hW'.subordinateOrthonormalBasis hn hO'
  let q : Fin (Fintype.card ι) ≃ ι := Fintype.equivOfCardEq (Fintype.card_fin _)
  let v : OrthonormalBasis ι ℂ E := b₀.reindex q
  let χ (j : ι) : κ → ℂ := (hW'.subordinateOrthonormalBasisIndex hn (q.symm j) hO').val
  have heig (k : κ) (j : ι) : T k (v j) = χ j k • v j := by
    apply Module.End.mem_eigenspace_iff.mp
    dsimp only [v]
    rw [OrthonormalBasis.reindex_apply]
    exact (Submodule.mem_iInf _).mp
      (hW'.subordinateOrthonormalBasis_subordinate hn (q.symm j) hO') k
  have hev (k : κ) (j : ι) : B k *ᵥ ⇑(v j) = χ j k • ⇑(v j) := by
    funext i
    have h := congrArg (fun x : E => x i) (heig k j)
    change (B k *ᵥ ⇑(v j)) i = (χ j k • ⇑(v j)) i at h
    exact h
  let V : Matrix.unitaryGroup ι ℂ :=
    ⟨e.toBasis.toMatrix v.toBasis,e.toMatrix_orthonormalBasis_mem_unitary v⟩
  have hVcol (j : ι) : V.val *ᵥ Pi.single j 1 = ⇑(v j) := by
    rw [Matrix.mulVec_single_one]
    rfl
  have hVstar (j : ι) : V.val.conjTranspose *ᵥ ⇑(v j) = Pi.single j 1 := by
    rw [← hVcol j,Matrix.mulVec_mulVec]
    rw [show V.val.conjTranspose * V.val = 1 from V.property.1,Matrix.one_mulVec]
  refine ⟨star V,?_⟩
  intro k
  rw [Unitary.conjStarAlgAut_star_apply]
  intro i j hij
  have hcol : (V.val.conjTranspose * B k * V.val) *ᵥ Pi.single j 1 =
      χ j k • (Pi.single j 1 : ι → ℂ) := by
    rw [← Matrix.mulVec_mulVec,← Matrix.mulVec_mulVec,hVcol,hev,
      Matrix.mulVec_smul,hVstar]
  rw [Matrix.mulVec_single_one] at hcol
  have h := congrFun hcol i
  change (V.val.conjTranspose * B k * V.val) i j =
    (χ j k • (Pi.single j 1 : ι → ℂ)) i at h
  simpa [hij,Ne.symm hij] using h

omit [Fintype ι] [DecidableEq ι] in
/-- Recover each complex coefficient from its two Hermitian generators. -/
theorem hermitianParts_reconstruct {κ : Type*} (A : κ → Matrix ι ι ℂ) (k : κ) :
    A k = (1/2 : ℂ) •
      (hermitianParts A (k,true) - Complex.I • hermitianParts A (k,false)) := by
  ext i j
  simp only [hermitianParts,if_true,Bool.false_eq_true,if_false,Matrix.add_apply,
    Matrix.sub_apply,Matrix.smul_apply,smul_eq_mul]
  linear_combination (norm := ring_nf) (A k i j - (A k).conjTranspose i j) / 2 *
    Complex.I_mul_I

/-- Adjoint closure supplies the real and imaginary parts needed for joint diagonalization. -/
theorem simultaneous_star_closed_diagonalization {κ : Type*}
    (A : κ → Matrix ι ι ℂ) (swap : κ → κ)
    (hstar : ∀ k, (A k).conjTranspose = A (swap k))
    (h : ∀ k l, Commute (A k) (A l)) :
    ∃ U : Matrix.unitaryGroup ι ℂ,
      ∀ k, (Unitary.conjStarAlgAut ℂ (Matrix ι ι ℂ) U (A k)).IsDiag := by
  obtain ⟨U,hU⟩ := simultaneous_hermitian_diagonalization (hermitianParts A)
    (hermitianParts_hermitian A) (hermitianParts_commute A swap hstar h)
  refine ⟨U,fun k => ?_⟩
  rw [hermitianParts_reconstruct A k,map_smul,map_sub,map_smul]
  exact ((hU (k,true)).sub ((hU (k,false)).smul Complex.I)).smul (1/2 : ℂ)

/-- The actual common pointer loss vanishes exactly for a commutative coefficient algebra. -/
theorem common_loss_zero_iff_blocks_commute (ρ : MState (ι × (a × b × c))) :
    commonPointerLoss ρ = 0 ↔ BlocksCommute ρ := by
  refine ⟨blocks_commute_of_common_pointer ρ,fun h => ?_⟩
  obtain ⟨U,hU⟩ := simultaneous_star_closed_diagonalization (localSystemBlock ρ)
    swapBlock (localSystemBlock_star ρ) h
  apply (common_loss_zero_iff ρ).mpr
  refine ⟨U,(local_fixed_iff_blocks_diagonal _).mpr ?_⟩
  intro k
  rw [localSystemBlock_rotated]
  exact hU k

/-- Under the original saturation premise, the operator criterion earns actual SBS. -/
theorem exists_basis_sbs_iff_blocks_commute (ρ : MState (ι × (a × b × c)))
    (hs : OriginalLocalSaturation ρ) :
    (∃ U, FixedPointerSBS3 (pointerPrior (rotated ρ U)) (rotated ρ U)) ↔
      BlocksCommute ρ ∧ conditionalTotalCorrelation ρ = 0 := by
  rw [exists_basis_sbs_iff ρ hs,common_loss_zero_iff_blocks_commute]

/-- A maximally mixed qubit gives a degenerate system spectrum. -/
def uniformQubit : MState (Fin 2) := MState.ofClassical fairWeights

/-- A pair of perfectly correlated coordinate records. -/
def zPair : MState (Fin 2 × Fin 2) := cqState fairWeights basisRecord

/-- Rotate both record systems by the actual Hadamard unitary. -/
def doubleHadamard : Matrix.unitaryGroup (Fin 2 × Fin 2) ℂ :=
  ⟨Qubit.H.val ⊗ₖ Qubit.H.val, Matrix.kronecker_mem_unitary Qubit.H.property Qubit.H.property⟩

/-- The corresponding X-basis record pair. -/
def xPair : MState (Fin 2 × Fin 2) := zPair.U_conj doubleHadamard

/-- A positive mixture: Z records in fragment one or X records in fragment two. -/
def zxMixture : MState (Fin 2 × (Fin 2 × Fin 2)) :=
  ensembleMean fairWeights ![(zPair.prod uniformQubit).assoc,
    ((xPair.prod uniformQubit).assoc).relabel
      ((Equiv.refl (Fin 2)).prodCongr (Equiv.prodComm (Fin 2) (Fin 2)))]

/-- Add a pure third spectator; the full state is allowed to be singular. -/
def zxState : MState (Fin 2 × (Fin 2 × Fin 2 × Fin 2)) :=
  ((zxMixture.assoc'.prod (basisRecord 0)).assoc).assoc

theorem fairWeights_complex (k : Fin 2) : (fairWeights k : ℂ) = 1/2 := by
  rw [fairWeights_apply]
  norm_num

theorem uniformQubit_matrix : uniformQubit.m = (1/2 : ℂ) • (1 : Matrix (Fin 2) (Fin 2) ℂ) := by
  ext i j
  rw [uniformQubit,SpectrumBroadcastIndependenceBoundary.classical_apply]
  by_cases h : i=j
  · simp [h,Matrix.smul_apply]
  · simp [h,Matrix.smul_apply]

theorem zPair_matrix : zPair.m =
    (1/4 : ℂ) • (1 + Qubit.Z.val ⊗ₖ Qubit.Z.val) := by
  ext ⟨s,x⟩ ⟨t,y⟩
  rw [zPair,quantum_cq_blocks]
  fin_cases s <;> fin_cases t <;> fin_cases x <;> fin_cases y <;>
    norm_num [basisRecord,SpectrumBroadcastIndependenceBoundary.classical_apply,
      ProbDistribution.constant,fairWeights_complex,Matrix.smul_apply,Matrix.add_apply,
      Matrix.one_apply,Matrix.kroneckerMap_apply,Qubit.Z]

/-- The actual Hadamard gate rotates Z into X and X into Z. -/
theorem hadamard_pauli :
    Qubit.H.val * Qubit.Z.val * Qubit.H.val.conjTranspose = Qubit.X.val ∧
    Qubit.H.val * Qubit.X.val * Qubit.H.val.conjTranspose = Qubit.Z.val := by
  constructor
  · have h := congrArg Subtype.val Qubit.H_mul_Z_eq_X_mul_H
    change Qubit.H.val * Qubit.Z.val = Qubit.X.val * Qubit.H.val at h
    rw [h,Matrix.mul_assoc,show Qubit.H.val * Qubit.H.val.conjTranspose = 1 from
      Qubit.H.property.2,Matrix.mul_one]
  · have h := congrArg Subtype.val Qubit.H_mul_X_eq_Z_mul_H
    change Qubit.H.val * Qubit.X.val = Qubit.Z.val * Qubit.H.val at h
    rw [h,Matrix.mul_assoc,show Qubit.H.val * Qubit.H.val.conjTranspose = 1 from
      Qubit.H.property.2,Matrix.mul_one]

theorem xPair_matrix : xPair.m =
    (1/4 : ℂ) • (1 + Qubit.X.val ⊗ₖ Qubit.X.val) := by
  change Unitary.conjStarAlgAut ℂ (Matrix (Fin 2 × Fin 2) (Fin 2 × Fin 2) ℂ)
    doubleHadamard zPair.m = _
  rw [zPair_matrix,map_smul,map_add,map_one]
  congr 2
  change (Qubit.H.val ⊗ₖ Qubit.H.val) * (Qubit.Z.val ⊗ₖ Qubit.Z.val) *
    (Qubit.H.val ⊗ₖ Qubit.H.val).conjTranspose = _
  rw [Matrix.conjTranspose_kronecker,← Matrix.mul_kronecker_mul,
    ← Matrix.mul_kronecker_mul,hadamard_pauli.1]

/-- Actual reduced Z and X states, with independent white noise mixed in. -/
def noisyZ : MState (Fin 2 × Fin 2) :=
  ensembleMean fairWeights ![zPair,uniformQubit.prod uniformQubit]

def noisyX : MState (Fin 2 × Fin 2) :=
  ensembleMean fairWeights ![xPair,uniformQubit.prod uniformQubit]

theorem product_matrix (σ : MState ι) (τ : MState a) :
    (σ.prod τ).m = σ.m ⊗ₖ τ.m := rfl

theorem noisyZ_matrix : noisyZ.m =
    (1/4 : ℂ) • 1 + (1/8 : ℂ) • (Qubit.Z.val ⊗ₖ Qubit.Z.val) := by
  ext ⟨s,x⟩ ⟨t,y⟩
  rw [noisyZ,ensembleMean_apply]
  simp only [Fin.sum_univ_two,Matrix.cons_val_zero,Matrix.cons_val_one,
    Matrix.cons_val_fin_one,fairWeights_complex,zPair_matrix]
  fin_cases s <;> fin_cases t <;> fin_cases x <;> fin_cases y <;>
    norm_num [product_matrix,uniformQubit_matrix,Matrix.kroneckerMap_apply,
      Matrix.one_apply,Matrix.smul_apply,Matrix.add_apply,Qubit.Z]

theorem noisyX_matrix : noisyX.m =
    (1/4 : ℂ) • 1 + (1/8 : ℂ) • (Qubit.X.val ⊗ₖ Qubit.X.val) := by
  ext ⟨s,x⟩ ⟨t,y⟩
  rw [noisyX,ensembleMean_apply]
  simp only [Fin.sum_univ_two,Matrix.cons_val_zero,Matrix.cons_val_one,
    Matrix.cons_val_fin_one,fairWeights_complex,xPair_matrix]
  fin_cases s <;> fin_cases t <;> fin_cases x <;> fin_cases y <;>
    norm_num [product_matrix,uniformQubit_matrix,Matrix.kroneckerMap_apply,
      Matrix.one_apply,Matrix.smul_apply,Matrix.add_apply,Qubit.X]

theorem zxMixture_apply (s t x y u v : Fin 2) :
    zxMixture.m (s,x,y) (t,u,v) =
      (1/2 : ℂ) * (zPair.m (s,x) (t,u) * uniformQubit.m y v) +
      (1/2 : ℂ) * (xPair.m (s,y) (t,v) * uniformQubit.m x u) := by
  rw [zxMixture,ensembleMean_apply]
  simp only [Fin.sum_univ_two,Matrix.cons_val_zero,Matrix.cons_val_one,
    Matrix.cons_val_fin_one,fairWeights_complex]
  rfl

theorem zxState_apply (s t x y z u v w : Fin 2) :
    zxState.m (s,x,y,z) (t,u,v,w) =
      zxMixture.m (s,x,y) (t,u,v) * (basisRecord 0).m z w := rfl

/-- All three reductions are computed from the positive mixture, not prescribed. -/
theorem zx_fragments : firstFragment zxState = noisyZ ∧
    secondFragment zxState = noisyX ∧
      thirdFragment zxState = uniformQubit.prod (basisRecord 0) := by
  refine ⟨?_,?_,?_⟩
  · apply MState.ext_m
    ext ⟨s,x⟩ ⟨t,y⟩
    change (∑ z : Fin 2 × Fin 2, zxState.m (s,x,z) (t,y,z)) = noisyZ.m (s,x) (t,y)
    simp only [Fintype.sum_prod_type,zxState_apply,zxMixture_apply]
    fin_cases s <;> fin_cases t <;> fin_cases x <;> fin_cases y <;>
      norm_num [Fin.sum_univ_two,zPair_matrix,xPair_matrix,uniformQubit_matrix,
        noisyZ_matrix,Matrix.kroneckerMap_apply,Matrix.smul_apply,Matrix.add_apply,
        Matrix.one_apply,Qubit.X,Qubit.Z,basisRecord,
        SpectrumBroadcastIndependenceBoundary.classical_apply,ProbDistribution.constant]
  · apply MState.ext_m
    ext ⟨s,x⟩ ⟨t,y⟩
    change (∑ z : Fin 2, ∑ u : Fin 2,
      zxState.m (s,u,x,z) (t,u,y,z)) = noisyX.m (s,x) (t,y)
    simp only [zxState_apply,zxMixture_apply]
    fin_cases s <;> fin_cases t <;> fin_cases x <;> fin_cases y <;>
      norm_num [Fin.sum_univ_two,zPair_matrix,xPair_matrix,uniformQubit_matrix,
        noisyX_matrix,Matrix.kroneckerMap_apply,Matrix.smul_apply,Matrix.add_apply,
        Matrix.one_apply,Qubit.X,Qubit.Z,basisRecord,
        SpectrumBroadcastIndependenceBoundary.classical_apply,ProbDistribution.constant]
  · apply MState.ext_m
    ext ⟨s,x⟩ ⟨t,y⟩
    change (∑ z : Fin 2, ∑ u : Fin 2,
      zxState.m (s,u,z,x) (t,u,z,y)) = uniformQubit.m s t * (basisRecord 0).m x y
    simp only [zxState_apply,zxMixture_apply]
    fin_cases s <;> fin_cases t <;> fin_cases x <;> fin_cases y <;>
      norm_num [Fin.sum_univ_two,zPair_matrix,xPair_matrix,uniformQubit_matrix,
        Matrix.kroneckerMap_apply,Matrix.smul_apply,Matrix.add_apply,
        Matrix.one_apply,Qubit.X,Qubit.Z,basisRecord,
        SpectrumBroadcastIndependenceBoundary.classical_apply,ProbDistribution.constant]

theorem zx_system_marginal : zxState.traceRight = uniformQubit := by
  rw [← (fragment_pointer_marginals zxState).1,zx_fragments.1]
  apply MState.ext_m
  ext s t
  change (∑ x, noisyZ.m (s,x) (t,x)) = uniformQubit.m s t
  fin_cases s <;> fin_cases t <;>
    norm_num [Fin.sum_univ_two,noisyZ_matrix,uniformQubit_matrix,Matrix.kroneckerMap_apply,
      Matrix.smul_apply,Matrix.add_apply,Matrix.one_apply,Qubit.Z]

theorem noisyZ_fixed : pointerDephase noisyZ = noisyZ := by
  apply (pointer_fixed_iff_blocks_diagonal _).mpr
  intro x y i j hij
  change noisyZ.m (i,x) (j,y) = 0
  rw [noisyZ_matrix]
  fin_cases i <;> fin_cases j <;>
    simp_all [Matrix.smul_apply,Matrix.add_apply,Matrix.kroneckerMap_apply,Qubit.Z]

theorem noisyX_rotated_matrix : (rotated noisyX Qubit.H).m =
    (1/4 : ℂ) • 1 + (1/8 : ℂ) • (Qubit.Z.val ⊗ₖ Qubit.X.val) := by
  have h : Unitary.conjStarAlgAut ℂ (Matrix (Fin 2 × Fin 2) (Fin 2 × Fin 2) ℂ)
      (liftedUnitary Qubit.H) (Qubit.X.val ⊗ₖ Qubit.X.val) =
        Qubit.Z.val ⊗ₖ Qubit.X.val := by
    change (Qubit.H.val ⊗ₖ (1 : Matrix (Fin 2) (Fin 2) ℂ)) *
      (Qubit.X.val ⊗ₖ Qubit.X.val) * (Qubit.H.val ⊗ₖ 1).conjTranspose = _
    rw [Matrix.conjTranspose_kronecker,← Matrix.mul_kronecker_mul,
      ← Matrix.mul_kronecker_mul,hadamard_pauli.2]
    simp
  change Unitary.conjStarAlgAut ℂ (Matrix (Fin 2 × Fin 2) (Fin 2 × Fin 2) ℂ)
    (liftedUnitary Qubit.H) noisyX.m = _
  rw [noisyX_matrix,map_add,map_smul,map_smul,map_one,h]

theorem noisyX_rotated_fixed : pointerDephase (rotated noisyX Qubit.H) =
    rotated noisyX Qubit.H := by
  apply (pointer_fixed_iff_blocks_diagonal _).mpr
  intro x y i j hij
  change (rotated noisyX Qubit.H).m (i,x) (j,y) = 0
  rw [noisyX_rotated_matrix]
  fin_cases i <;> fin_cases j <;>
    simp_all [Matrix.smul_apply,Matrix.add_apply,Matrix.kroneckerMap_apply,Qubit.Z]

/-- A concrete pointer-fixed rotation witnesses zero optimized first-factor discord. -/
theorem discord_zero_of_rotated_fixed (σ : MState (ι × a)) (U : Matrix.unitaryGroup ι ℂ)
    (hf : pointerDephase (rotated σ U) = rotated σ U) : projectiveDiscord σ = 0 := by
  have hJ : projectiveInformation σ U = qMutualInfo σ := by
    rw [projectiveInformation,hf,rotated_information]
  change qMutualInfo σ - projectiveClassicalCorrelation σ = 0
  apply sub_eq_zero.mpr
  apply le_antisymm
  · rw [← hJ]
    exact information_le_correlation σ U
  · exact (correlation_bounds σ).2.1

theorem zx_individual_discord_zero :
    projectiveDiscord (firstFragment zxState) = 0 ∧
    projectiveDiscord (secondFragment zxState) = 0 ∧
    projectiveDiscord (thirdFragment zxState) = 0 := by
  rw [zx_fragments.1,zx_fragments.2.1,zx_fragments.2.2]
  refine ⟨discord_zero_of_rotated_fixed noisyZ 1 ?_,
    discord_zero_of_rotated_fixed noisyX Qubit.H noisyX_rotated_fixed,?_⟩
  · simpa only [rotated_one] using noisyZ_fixed
  · exact (FiniteQuantumProjectiveDiscord.product_control uniformQubit (basisRecord 0)).2.2

/-- Two actual cross-fragment coefficients have unequal ordered products. -/
theorem zx_cross_products :
    (localSystemBlock zxState (.inl (0,0)) *
      localSystemBlock zxState (.inr (.inl (0,1)))) 0 1 = 3/64 ∧
    (localSystemBlock zxState (.inr (.inl (0,1))) *
      localSystemBlock zxState (.inl (0,0))) 0 1 = 1/64 := by
  norm_num [localSystemBlock,systemBlock,zx_fragments.1,zx_fragments.2.1,
    Matrix.mul_apply,Fin.sum_univ_two,noisyZ_matrix,noisyX_matrix,
    Matrix.smul_apply,Matrix.add_apply,Matrix.one_apply,Matrix.kroneckerMap_apply,Qubit.Z,Qubit.X]

theorem zx_not_blocks_commute : ¬ BlocksCommute zxState := by
  intro h
  have he := congrArg (fun M : Matrix (Fin 2) (Fin 2) ℂ => M 0 1)
    (h (.inl (0,0)) (.inr (.inl (0,1)))).eq
  dsimp only at he
  rw [zx_cross_products.1,zx_cross_products.2] at he
  norm_num at he

/-- Compact attainment makes the incompatible records' common loss strictly positive. -/
theorem zx_common_loss_pos : 0 < commonPointerLoss zxState := by
  apply lt_of_le_of_ne (common_loss_nonneg zxState)
  intro h
  exact zx_not_blocks_commute ((common_loss_zero_iff_blocks_commute zxState).mp h.symm)

theorem uniformQubit_rotation (U : Matrix.unitaryGroup (Fin 2) ℂ) :
    uniformQubit.U_conj U = uniformQubit := by
  apply MState.ext_m
  change Unitary.conjStarAlgAut ℂ (Matrix (Fin 2) (Fin 2) ℂ) U uniformQubit.m = uniformQubit.m
  rw [uniformQubit_matrix,map_smul,map_one]

/-- The degenerate system spectrum allows every basis; it does not remove incompatibility. -/
theorem zx_every_basis_admissible (U : Matrix.unitaryGroup (Fin 2) ℂ) :
    AdmissiblePointer zxState U := by
  have hm : (rotated zxState U).traceRight = uniformQubit := by
    rw [rotated_traceRight,zx_system_marginal,uniformQubit_rotation]
  change (pointerDephase (rotated zxState U)).traceRight = (rotated zxState U).traceRight
  rw [dephase_traceRight]
  apply MState.ext_m
  ext i j
  rw [SpectrumBroadcastIndependenceBoundary.classical_apply]
  by_cases hij : i = j
  · subst j
    rw [if_pos rfl]
    exact (pointerPrior_diagonal (rotated zxState U) i).symm
  · rw [if_neg hij,hm,uniformQubit_matrix]
    simp [Matrix.smul_apply,hij]

theorem zx_system_entropy : Sᵥₙ zxState.traceRight = Real.log 2 := by
  rw [zx_system_marginal,uniformQubit,Sᵥₙ_ofClassical,
    SpectrumBroadcastDiagonalCriterion.fairWeights,Hₛ_uniform]
  simp

/-- The unread third spectator explicitly fails the local saturation premise. -/
theorem zx_not_saturated : ¬ OriginalLocalSaturation zxState := by
  intro hs
  have hz : qMutualInfo (thirdFragment zxState) = 0 := by
    rw [zx_fragments.2.2]
    exact (mutualInfo_zero_iff_product _).mpr (by simp)
  have he := hs.2.2
  rw [hz,zx_system_entropy] at he
  exact (ne_of_gt (Real.log_pos (by norm_num : (1 : ℝ) < 2))) he.symm

/-- Incompatible mixed records have individually zero discord and positive attained common loss. -/
theorem zx_incompatible_record_control :
    projectiveDiscord (firstFragment zxState) = 0 ∧
    projectiveDiscord (secondFragment zxState) = 0 ∧
    projectiveDiscord (thirdFragment zxState) = 0 ∧
    0 < commonPointerLoss zxState ∧
    (∃ U, AdmissiblePointer zxState U ∧ commonPointerLoss zxState = localLossSum zxState U) ∧
    (∀ U, AdmissiblePointer zxState U) ∧ ¬ OriginalLocalSaturation zxState :=
  ⟨zx_individual_discord_zero.1,zx_individual_discord_zero.2.1,
    zx_individual_discord_zero.2.2,zx_common_loss_pos,common_loss_attained zxState,
    zx_every_basis_admissible,zx_not_saturated⟩

/-- The state is neither a pure projector nor full rank; both properties are calculated. -/
theorem zx_mixed_singular_control :
    zxState.m (0,0,0,0) (0,0,0,0) = 3/16 ∧
    (zxState.m * zxState.m) (0,0,0,0) (0,0,0,0) = 5/128 ∧
    zxState.m * zxState.m ≠ zxState.m ∧
    zxState.m (0,0,0,1) (0,0,0,1) = 0 := by
  have hd : zxState.m (0,0,0,0) (0,0,0,0) = 3/16 := by
    norm_num [zxState_apply,zxMixture_apply,zPair_matrix,xPair_matrix,uniformQubit_matrix,
      Matrix.smul_apply,Matrix.add_apply,Matrix.one_apply,Matrix.kroneckerMap_apply,
      Qubit.Z,Qubit.X,basisRecord,SpectrumBroadcastIndependenceBoundary.classical_apply,
      ProbDistribution.constant]
  have hs : (zxState.m * zxState.m) (0,0,0,0) (0,0,0,0) = 5/128 := by
    norm_num [Matrix.mul_apply,Fintype.sum_prod_type,Fin.sum_univ_two,
      zxState_apply,zxMixture_apply,zPair_matrix,xPair_matrix,uniformQubit_matrix,
      Matrix.smul_apply,Matrix.add_apply,Matrix.one_apply,Matrix.kroneckerMap_apply,
      Qubit.Z,Qubit.X,basisRecord,SpectrumBroadcastIndependenceBoundary.classical_apply,
      ProbDistribution.constant]
  refine ⟨hd,hs,?_,?_⟩
  · intro h
    have he := congrArg (fun M : Matrix (Fin 2 × (Fin 2 × Fin 2 × Fin 2))
      (Fin 2 × (Fin 2 × Fin 2 × Fin 2)) ℂ => M (0,0,0,0) (0,0,0,0)) h
    dsimp only at he
    rw [hs,hd] at he
    norm_num at he
  · simp [zxState_apply,basisRecord,SpectrumBroadcastIndependenceBoundary.classical_apply,
      ProbDistribution.constant]

/-- The actual pure spectator supplies an entire zero row and hence a singular density matrix. -/
theorem zx_determinant_zero : zxState.m.det = 0 := by
  apply Matrix.det_eq_zero_of_row_eq_zero (0,0,0,1)
  rintro ⟨s,x,y,z⟩
  simp [zxState_apply,basisRecord,SpectrumBroadcastIndependenceBoundary.classical_apply,
    ProbDistribution.constant]

/-- Positive-prior mixed records instantiate the commuting algebra and actual SBS criterion. -/
theorem mixed_commuting_control :
    BlocksCommute (cqState (ProbDistribution.uniform : ProbDistribution (Fin 3)) mixedTriple) ∧
    OriginalLocalSaturation (cqState ProbDistribution.uniform mixedTriple) ∧
    conditionalTotalCorrelation (cqState ProbDistribution.uniform mixedTriple) = 0 ∧
    (∃ U, FixedPointerSBS3
      (pointerPrior (rotated (cqState ProbDistribution.uniform mixedTriple) U))
      (rotated (cqState ProbDistribution.uniform mixedTriple) U)) ∧
    ∀ i, (FiniteQuantumPerfectRecords.blockRecord i).m *
      (FiniteQuantumPerfectRecords.blockRecord i).m ≠
        (FiniteQuantumPerfectRecords.blockRecord i).m := by
  obtain ⟨hl,hs,hc,hb,hm⟩ := mixed_common_pointer_control
  exact ⟨(common_loss_zero_iff_blocks_commute _).mp hl,hs,hc,hb,hm⟩

/-- Inactive conditional overlap and entanglement do not obstruct the realized algebra. -/
theorem inactive_commuting_control :
    BlocksCommute (cqState (ProbDistribution.constant (0 : Fin 2)) inactiveQuantumBlocks) ∧
    principalBlock (cqState (ProbDistribution.constant (0 : Fin 2)) inactiveQuantumBlocks) 1 = 0 ∧
    0 < totalCorrelation (inactiveQuantumBlocks 1) ∧
    (inactiveQuantumBlocks 0).traceRight.m * (inactiveQuantumBlocks 1).traceRight.m ≠ 0 := by
  obtain ⟨hl,_,hz,he,ho⟩ := inactive_common_pointer_control
  exact ⟨(common_loss_zero_iff_blocks_commute _).mp hl,hz,he,ho⟩

/-- A coherent coordinate state can still have a commutative common-pointer algebra. -/
theorem coherent_commuting_control :
    BlocksCommute coherentProductTriple ∧
    conditionalTotalCorrelation coherentProductTriple = 0 ∧
    0 < dephasingGap coherentProductTriple ∧
    ¬ LocalPointerFixed coherentProductTriple ∧
    (∃ U, FixedPointerSBS3
      (pointerPrior (rotated coherentProductTriple U))
      (rotated coherentProductTriple U)) := by
  obtain ⟨hl,hc,hgap,hn,hb⟩ := coherent_product_basis_control
  exact ⟨(common_loss_zero_iff_blocks_commute _).mp hl,hc,hgap,hn,hb⟩

#check systemBlock
#check common_loss_zero_iff_blocks_commute
#check exists_basis_sbs_iff_blocks_commute

assert_pure_kernel systemBlock
assert_pure_kernel systemBlock_star
assert_pure_kernel systemBlock_rotated
assert_pure_kernel pointer_fixed_iff_blocks_diagonal
assert_pure_kernel BlockIndex
assert_pure_kernel localSystemBlock
assert_pure_kernel swapBlock
assert_pure_kernel localSystemBlock_star
assert_pure_kernel localSystemBlock_rotated
assert_pure_kernel local_fixed_iff_blocks_diagonal
assert_pure_kernel BlocksCommute
assert_pure_kernel diagonal_commute
assert_pure_kernel blocks_commute_of_common_pointer
assert_pure_kernel hermitianParts
assert_pure_kernel hermitianParts_hermitian
assert_pure_kernel commute_smul_left
assert_pure_kernel commute_smul_right
assert_pure_kernel hermitianParts_commute
assert_pure_kernel simultaneous_hermitian_diagonalization
assert_pure_kernel hermitianParts_reconstruct
assert_pure_kernel simultaneous_star_closed_diagonalization
assert_pure_kernel common_loss_zero_iff_blocks_commute
assert_pure_kernel exists_basis_sbs_iff_blocks_commute
assert_pure_kernel uniformQubit
assert_pure_kernel zPair
assert_pure_kernel doubleHadamard
assert_pure_kernel xPair
assert_pure_kernel zxMixture
assert_pure_kernel zxState
assert_pure_kernel fairWeights_complex
assert_pure_kernel uniformQubit_matrix
assert_pure_kernel zPair_matrix
assert_pure_kernel hadamard_pauli
assert_pure_kernel xPair_matrix
assert_pure_kernel noisyZ
assert_pure_kernel noisyX
assert_pure_kernel product_matrix
assert_pure_kernel noisyZ_matrix
assert_pure_kernel noisyX_matrix
assert_pure_kernel zxMixture_apply
assert_pure_kernel zxState_apply
assert_pure_kernel zx_fragments
assert_pure_kernel zx_system_marginal
assert_pure_kernel noisyZ_fixed
assert_pure_kernel noisyX_rotated_matrix
assert_pure_kernel noisyX_rotated_fixed
assert_pure_kernel discord_zero_of_rotated_fixed
assert_pure_kernel zx_individual_discord_zero
assert_pure_kernel zx_cross_products
assert_pure_kernel zx_not_blocks_commute
assert_pure_kernel zx_common_loss_pos
assert_pure_kernel uniformQubit_rotation
assert_pure_kernel zx_every_basis_admissible
assert_pure_kernel zx_system_entropy
assert_pure_kernel zx_not_saturated
assert_pure_kernel zx_incompatible_record_control
assert_pure_kernel zx_mixed_singular_control
assert_pure_kernel zx_determinant_zero
assert_pure_kernel mixed_commuting_control
assert_pure_kernel inactive_commuting_control
assert_pure_kernel coherent_commuting_control

#print axioms simultaneous_hermitian_diagonalization
#print axioms simultaneous_star_closed_diagonalization
#print axioms common_loss_zero_iff_blocks_commute
#print axioms exists_basis_sbs_iff_blocks_commute
#print axioms zx_cross_products
#print axioms zx_incompatible_record_control
#print axioms zx_mixed_singular_control
#print axioms zx_determinant_zero
#print axioms mixed_commuting_control
#print axioms inactive_commuting_control
#print axioms coherent_commuting_control

end PhysProof.QuantumDarwinism.SpectrumBroadcastPointerAlgebra
