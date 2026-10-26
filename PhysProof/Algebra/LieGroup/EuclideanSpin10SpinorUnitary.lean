import PhysProof.Algebra.LieGroup.EuclideanSpin10Spinor
import Mathlib.LinearAlgebra.UnitaryGroup
import Mathlib.LinearAlgebra.Matrix.ToLin

/-!
# Unitary matrices for the actual Spin(10) spinors

The actual signed Clifford generators are Hermitian matrices. A unit vector
therefore acts by a Hermitian involution, and every actual Spin element acts
unitarily. The matrix coordinates are those of the preceding constructed action.
-/

noncomputable section
namespace PhysProof.EuclideanSpin10SpinorUnitary
open EuclideanSpin10Spinor

abbrev matrixOf : Module.End ℂ DiracSpace ≃ₐ[ℂ] Matrix BasisIndex BasisIndex ℂ :=
  LinearMap.toMatrixAlgEquiv'

/-- Kernel-checked phase conjugacy for every actual generator and occupation. -/
theorem rawPhase_adjoint : ∀ (i : Fin 10) (s : BasisIndex),
    star (rawPhase i (EuclideanSpin10Spinor.flip i s)) = rawPhase i s := by decide

theorem flip_eq_iff (i : Fin 10) (s t : BasisIndex) :
    flip i s = t ↔ flip i t = s := by
  constructor <;> intro h
  · simpa only [flip_square] using congrArg (flip i) h |>.symm
  · simpa only [flip_square] using congrArg (flip i) h |>.symm

theorem gamma_entry (i : Fin 10) (s t : BasisIndex) :
    matrixOf (gamma i) s t = if flip i s = t then (rawPhase i s : ℂ) else 0 := by
  simp [matrixOf,LinearMap.toMatrixAlgEquiv'_apply,gamma,Pi.single_apply,eq_comm]

theorem gamma_hermitian (i : Fin 10) : star (matrixOf (gamma i)) = matrixOf (gamma i) := by
  ext s t
  change star (matrixOf (gamma i) t s) = matrixOf (gamma i) s t
  rw [gamma_entry,gamma_entry]
  by_cases h : flip i s = t
  · have ht := (flip_eq_iff i s t).mp h
    simp only [h,ht,ite_true]
    rw [← h]
    change starRingEnd ℂ (GaussianInt.toComplex _) = _
    rw [← GaussianInt.toComplex_star,rawPhase_adjoint]
  · have ht : ¬ flip i t = s := fun ht => h ((flip_eq_iff i s t).mpr ht)
    simp [h,ht]

theorem vector_sum (v : Fin 10 → ℝ) : vector v = ∑ i, v i • gamma i := by
  simp [vector,Module.Basis.constr_apply_fintype]

theorem matrixOf_real_smul (r : ℝ) (f : Module.End ℂ DiracSpace) :
    matrixOf (r • f) = r • matrixOf f := by
  ext i j
  rfl

theorem vector_hermitian (v : Fin 10 → ℝ) :
    star (matrixOf (vector v)) = matrixOf (vector v) := by
  rw [vector_sum,map_sum]
  simp only [matrixOf_real_smul,star_sum,star_smul,
    star_trivial,gamma_hermitian]

theorem unit_vector_unitary (v : Fin 10 → ℝ)
    (hv : EuclideanSpin.quadraticForm 10 v = 1) :
    matrixOf (vector v) ∈ Matrix.unitaryGroup BasisIndex ℂ := by
  rw [Matrix.mem_unitaryGroup_iff',vector_hermitian,← map_mul,vector_square,hv]
  simp

/-- The original Dirac action expressed in its actual occupation coordinates. -/
def diracMatrix : EuclideanSpin.Spin 10 →* Matrix BasisIndex BasisIndex ℂ :=
  matrixOf.toMonoidHom.comp diracRep

theorem vectorWord_unitary (l : List (Fin 10 → ℝ))
    (hl : ∀ v ∈ l, EuclideanSpin.quadraticForm 10 v = 1) :
    matrixOf (cliffordRep (EuclideanSpin.vectorWord l)) ∈
      Matrix.unitaryGroup BasisIndex ℂ := by
  induction l with
  | nil => simp
  | cons v l ih =>
    rw [EuclideanSpin.vectorWord_cons,map_mul,map_mul,cliffordRep_vector]
    exact (Matrix.unitaryGroup BasisIndex ℂ).mul_mem
      (unit_vector_unitary v (hl v (by simp)))
      (ih (fun x hx => hl x (by simp [hx])))

theorem diracMatrix_unitary (g : EuclideanSpin.Spin 10) :
    diracMatrix g ∈ Matrix.unitaryGroup BasisIndex ℂ := by
  obtain ⟨l,hl,_,hg⟩ := EuclideanSpin.spin_even_unit_word g
  change matrixOf (cliffordRep g.val) ∈ _
  rw [hg]
  exact vectorWord_unitary l hl

/-- The actual Dirac representation takes values in the genuine unitary group. -/
def diracUnitary : EuclideanSpin.Spin 10 →* Matrix.unitaryGroup BasisIndex ℂ where
  toFun g := ⟨diracMatrix g,diracMatrix_unitary g⟩
  map_one' := by apply Subtype.ext; exact diracMatrix.map_one
  map_mul' g h := by apply Subtype.ext; exact diracMatrix.map_mul g h

abbrev ChiralIndex (b : Bool) := {s : BasisIndex // parity s = b}

/-- The same actual chiral actions in their sixteen occupation coordinates. -/
def chiralMatrix (b : Bool) : EuclideanSpin.Spin 10 →*
    Matrix (ChiralIndex b) (ChiralIndex b) ℂ :=
  LinearMap.toMatrixAlgEquiv'.toMonoidHom.comp
    (((chiralCoordinates b).conjAlgEquiv ℂ).toMonoidHom.comp (chiralRep b))

theorem chiral_single_coe (b : Bool) (t : ChiralIndex b) :
    ((chiralCoordinates b).symm (Pi.single t 1)).val = Pi.single t.val 1 := by
  funext s
  by_cases h : parity s = b
  · simp only [chiralCoordinates,LinearEquiv.coe_symm_mk,Pi.single_apply,h,dif_pos]
    simp only [Subtype.ext_iff]
  · have ht : s ≠ t.val := fun e => h (e ▸ t.property)
    simp [chiralCoordinates,h,Pi.single_apply,ht]

theorem chiralMatrix_entry (b : Bool) (g : EuclideanSpin.Spin 10)
    (s t : ChiralIndex b) : chiralMatrix b g s t = diracMatrix g s.val t.val := by
  change (diracRep g ((chiralCoordinates b).symm (Pi.single t 1)).val) s.val =
    (diracRep g (Pi.single t.val 1)) s.val
  rw [chiral_single_coe]

theorem diracMatrix_entry_zero (g : EuclideanSpin.Spin 10) (s t : BasisIndex)
    (h : parity s ≠ parity t) : diracMatrix g s t = 0 := by
  have ht : Pi.single t (1 : ℂ) ∈ chiral (parity t) := by
    intro u hu
    have hut : u ≠ t := fun e => hu (e ▸ rfl)
    simp [hut]
  exact dirac_preserves_chiral (parity t) g _ ht s h

theorem chiralMatrix_unitary (b : Bool) (g : EuclideanSpin.Spin 10) :
    chiralMatrix b g ∈ Matrix.unitaryGroup (ChiralIndex b) ℂ := by
  rw [Matrix.mem_unitaryGroup_iff']
  ext s t
  have h := congrArg (fun M : Matrix BasisIndex BasisIndex ℂ => M s.val t.val)
    ((Matrix.mem_unitaryGroup_iff').mp (diracMatrix_unitary g))
  change (star (diracMatrix g) * diracMatrix g) s.val t.val = _ at h
  rw [Matrix.mul_apply] at h ⊢
  have hs : (∑ k, star (diracMatrix g k s.val) * diracMatrix g k t.val) =
      ∑ k : ChiralIndex b, star (diracMatrix g k.val s.val) *
        diracMatrix g k.val t.val := by
    apply Finset.sum_congr_set {k : BasisIndex | parity k = b}
    · intro k hk; rfl
    · intro k hk
      have hks : parity k ≠ parity s.val := by simpa only [s.property] using hk
      rw [diracMatrix_entry_zero g k s.val hks,star_zero,zero_mul]
  change (∑ k, star (diracMatrix g k s.val) * diracMatrix g k t.val) = _ at h
  rw [hs] at h
  simpa only [Matrix.star_apply,chiralMatrix_entry,Matrix.one_apply,
    Subtype.ext_iff] using h

/-- Each genuine sixteen-dimensional chiral action is unitary. -/
def chiralUnitary (b : Bool) : EuclideanSpin.Spin 10 →*
    Matrix.unitaryGroup (ChiralIndex b) ℂ where
  toFun g := ⟨chiralMatrix b g,chiralMatrix_unitary b g⟩
  map_one' := by apply Subtype.ext; exact (chiralMatrix b).map_one
  map_mul' g h := by apply Subtype.ext; exact (chiralMatrix b).map_mul g h

theorem continuous_diracMatrix : Continuous diracMatrix := by
  apply continuous_pi
  intro s
  apply continuous_pi
  intro t
  exact (continuous_apply s).comp (continuous_dirac_vector (Pi.single t 1))

theorem continuous_chiralMatrix (b : Bool) : Continuous (chiralMatrix b) := by
  apply continuous_pi
  intro s
  apply continuous_pi
  intro t
  simp_rw [chiralMatrix_entry]
  exact (continuous_apply t.val).comp ((continuous_apply s.val).comp continuous_diracMatrix)

theorem continuous_diracUnitary : Continuous diracUnitary :=
  continuous_diracMatrix.subtype_mk _

theorem continuous_chiralUnitary (b : Bool) : Continuous (chiralUnitary b) :=
  (continuous_chiralMatrix b).subtype_mk _

/-- Preservation of the usual complex sesquilinear form, in all Dirac coordinates. -/
theorem dirac_inner_preserved (g : EuclideanSpin.Spin 10) (v w : DiracSpace) :
    star (diracRep g v) ⬝ᵥ diracRep g w = star v ⬝ᵥ w := by
  have he (u : DiracSpace) : diracMatrix g *ᵥ u = diracRep g u :=
    LinearMap.toMatrix'_mulVec _ _
  rw [← he v,← he w,Matrix.star_mulVec,Matrix.dotProduct_mulVec,
    Matrix.vecMul_vecMul]
  have hu := (Matrix.mem_unitaryGroup_iff').mp (diracMatrix_unitary g)
  change star v ᵥ* (star (diracMatrix g) * diracMatrix g) ⬝ᵥ w = _
  rw [hu,Matrix.vecMul_one]

/-- Restricting to either chiral subspace preserves that same form. -/
theorem chiral_inner_preserved (b : Bool) (g : EuclideanSpin.Spin 10)
    (v w : chiral b) :
    star (chiralRep b g v).val ⬝ᵥ (chiralRep b g w).val =
      star v.val ⬝ᵥ w.val := dirac_inner_preserved g v.val w.val

theorem diracMatrix_minusOne :
    diracMatrix (EuclideanSpin.minusOne (0 : Fin 10)) = -1 := by
  change matrixOf (diracRep _) = _
  rw [dirac_minusOne,map_neg,map_one]

theorem chiralMatrix_minusOne (b : Bool) :
    chiralMatrix b (EuclideanSpin.minusOne (0 : Fin 10)) = -1 := by
  change LinearMap.toMatrixAlgEquiv' ((chiralCoordinates b).conjAlgEquiv ℂ
    (chiralRep b _)) = _
  rw [chiral_minusOne,map_neg,map_one,map_neg,map_one]

theorem chiralMatrix_volume (b : Bool) : chiralMatrix b volume =
    (if b then -Complex.I else Complex.I) • 1 := by
  change LinearMap.toMatrixAlgEquiv' ((chiralCoordinates b).conjAlgEquiv ℂ
    (chiralRep b _)) = _
  rw [chiral_volume,map_smul,map_one,map_smul,map_one]

/-- The unitary actions retain the actual nontrivial central sign. -/
theorem chiralUnitary_nontrivial (b : Bool) :
    chiralUnitary b (EuclideanSpin.minusOne (0 : Fin 10)) ≠ 1 := by
  intro h
  have hm := congrArg Subtype.val h
  have he : chiralMatrix b (EuclideanSpin.minusOne (0 : Fin 10)) = 1 := hm
  have hlin := LinearMap.toMatrixAlgEquiv'.injective he
  have hrep := ((chiralCoordinates b).conjAlgEquiv ℂ).injective hlin
  exact chiral_minusOne_nontrivial b hrep

example : Continuous (chiralUnitary false) := continuous_chiralUnitary false
example : Continuous (chiralUnitary true) := continuous_chiralUnitary true
example : chiralMatrix false volume = Complex.I • 1 := chiralMatrix_volume false
example : chiralMatrix true volume = -Complex.I • 1 := chiralMatrix_volume true

#check diracUnitary
assert_pure_kernel continuous_diracMatrix
assert_pure_kernel continuous_chiralMatrix
assert_pure_kernel continuous_diracUnitary
assert_pure_kernel continuous_chiralUnitary
assert_pure_kernel dirac_inner_preserved
assert_pure_kernel chiral_inner_preserved
assert_pure_kernel diracMatrix_minusOne
assert_pure_kernel chiralMatrix_minusOne
assert_pure_kernel chiralMatrix_volume
assert_pure_kernel chiralUnitary_nontrivial
#print axioms continuous_chiralUnitary
#print axioms chiral_inner_preserved
#print axioms chiralUnitary_nontrivial
assert_pure_kernel ChiralIndex
assert_pure_kernel chiralMatrix
assert_pure_kernel chiral_single_coe
assert_pure_kernel chiralMatrix_entry
assert_pure_kernel diracMatrix_entry_zero
assert_pure_kernel chiralMatrix_unitary
assert_pure_kernel chiralUnitary
#print axioms chiralUnitary
assert_pure_kernel matrixOf
assert_pure_kernel rawPhase_adjoint
assert_pure_kernel flip_eq_iff
assert_pure_kernel gamma_entry
assert_pure_kernel gamma_hermitian
assert_pure_kernel vector_sum
assert_pure_kernel matrixOf_real_smul
assert_pure_kernel vector_hermitian
assert_pure_kernel unit_vector_unitary
assert_pure_kernel diracMatrix
assert_pure_kernel vectorWord_unitary
assert_pure_kernel diracMatrix_unitary
assert_pure_kernel diracUnitary
#print axioms gamma_hermitian
#print axioms diracMatrix_unitary
#print axioms diracUnitary
end PhysProof.EuclideanSpin10SpinorUnitary
