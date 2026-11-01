/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Algebra.LieGroup.EuclideanSpin10SpinorUnitary
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Deriv
import Mathlib.Analysis.Matrix.Normed
import Mathlib.Analysis.Complex.Basic

/-!
# Cubic traces of the actual Spin(10) bivector action

The Clifford matrices and both sixteen-dimensional chiral coordinate spaces are
the previously constructed ones. Transpose conjugacy gives the full Dirac trace
cancellation. A Clifford generator unused by each triple pairs the two chiral
traces. Trilinearity extends this to arbitrary complex combinations of all 45
coordinate bivectors.

Each generator is also the derivative at the identity of an actual curve in the
original Clifford spin group under the actual chiral representation. Its
quadratic trace is -16, providing a nonzero-action control.

This proves the concrete cubic tensor calculation. Irreducibility, identification
of the full canonical Lie algebra with this bivector space, and migration of the
original opaque anomaly interface remain separate obligations.
-/

set_option autoImplicit false

namespace PhysProof.EuclideanSpin10BivectorTrace
open EuclideanSpin10Spinor EuclideanSpin10SpinorUnitary
open scoped Matrix

def flipAll (s : BasisIndex) : BasisIndex := fun j => !(s j)

def rawCharge (s : BasisIndex) : GaussianInt :=
  (-1) ^ ((if s 1 then 1 else 0) + (if s 3 then 1 else 0))

def transposeSign (i : Fin 10) : GaussianInt := if i.val % 2 = 0 then 1 else -1

theorem flipAll_square (s : BasisIndex) : flipAll (flipAll s) = s := by
  funext j
  simp [flipAll]

theorem flipAll_flip : ∀ (i : Fin 10) (s : BasisIndex),
    flipAll (EuclideanSpin10Spinor.flip i s) =
      EuclideanSpin10Spinor.flip i (flipAll s) := by decide

theorem rawCharge_square : ∀ s : BasisIndex,
    rawCharge s * rawCharge (flipAll s) = 1 := by decide

theorem rawCharge_gamma : ∀ (i : Fin 10) (s : BasisIndex),
    rawCharge s * rawPhase i (flipAll s) =
      transposeSign i * (rawPhase i s * rawCharge (EuclideanSpin10Spinor.flip i s)) :=
  by decide

/-- By definition `transposeSign` is +1 on even axes and -1 on odd axes.
The kernel checks the actual Gaussian-integer phase identity over all 10 × 32 cases. -/
theorem rawPhase_flip_sign : ∀ (i : Fin 10) (s : BasisIndex),
    rawPhase i (EuclideanSpin10Spinor.flip i s) = transposeSign i * rawPhase i s :=
  by decide

noncomputable section

def charge : Module.End ℂ DiracSpace where
  toFun v s := (rawCharge s : ℂ) * v (flipAll s)
  map_add' v w := by ext s; simp [mul_add]
  map_smul' c v := by ext s; simp [mul_left_comm]

abbrev G (i : Fin 10) := matrixOf (gamma i)
abbrev C := matrixOf charge

theorem charge_square : charge * charge = 1 := by
  apply LinearMap.ext
  intro v
  funext s
  change (rawCharge s : ℂ) * ((rawCharge (flipAll s) : ℂ) *
    v (flipAll (flipAll s))) = v s
  rw [flipAll_square,← mul_assoc,← map_mul GaussianInt.toComplex,rawCharge_square]
  simp

theorem C_square : C * C = 1 := by rw [← map_mul,charge_square,map_one]

theorem gamma_transpose (i : Fin 10) : (G i)ᵀ = (transposeSign i : ℂ) • G i := by
  ext s t
  change G i t s = (transposeSign i : ℂ) * G i s t
  dsimp only [G]
  rw [gamma_entry,gamma_entry]
  by_cases h : EuclideanSpin10Spinor.flip i s = t
  · have ht := (flip_eq_iff i s t).mp h
    simp only [h,ht,ite_true]
    rw [← h,rawPhase_flip_sign,map_mul]
  · have ht : ¬ EuclideanSpin10Spinor.flip i t = s :=
      fun ht => h ((flip_eq_iff i s t).mpr ht)
    simp [h,ht]

theorem charge_gamma (i : Fin 10) : charge * gamma i =
    (transposeSign i : ℂ) • (gamma i * charge) := by
  apply LinearMap.ext
  intro v
  funext s
  change (rawCharge s : ℂ) * ((rawPhase i (flipAll s) : ℂ) *
    v (EuclideanSpin10Spinor.flip i (flipAll s))) =
    (transposeSign i : ℂ) * ((rawPhase i s : ℂ) * ((rawCharge
      (EuclideanSpin10Spinor.flip i s) : ℂ) *
      v (flipAll (EuclideanSpin10Spinor.flip i s))))
  rw [flipAll_flip,← mul_assoc,← map_mul GaussianInt.toComplex,rawCharge_gamma]
  simp only [map_mul]
  ring

theorem transpose_gamma_charge (i : Fin 10) : (G i)ᵀ * C = C * G i := by
  rw [gamma_transpose,Matrix.smul_mul,← map_mul,← map_mul,charge_gamma,map_smul]

/-- A genuine Clifford bivector, acting on the constructed Dirac space. -/
def bivector (i j : Fin 10) : Matrix BasisIndex BasisIndex ℂ := G i * G j

theorem bivector_transpose_charge (i j : Fin 10) (hij : i ≠ j) :
    (bivector i j)ᵀ * C = -(C * bivector i j) := by
  have ha : G j * G i = -(G i * G j) := by
    apply eq_neg_of_add_eq_zero_left
    rw [← map_mul,← map_mul,← map_add]
    exact congrArg matrixOf (gamma_anticommute j i (Ne.symm hij))
  rw [bivector,Matrix.transpose_mul,Matrix.mul_assoc,transpose_gamma_charge,
    ← Matrix.mul_assoc,transpose_gamma_charge,Matrix.mul_assoc,ha,mul_neg]

theorem C_mul_C_assoc (M : Matrix BasisIndex BasisIndex ℂ) : C * (C * M) = M := by
  rw [← Matrix.mul_assoc,C_square,one_mul]

theorem trace_C_conj (M : Matrix BasisIndex BasisIndex ℂ) :
    Matrix.trace (C * M * C) = Matrix.trace M := by
  rw [Matrix.trace_mul_cycle,C_square,one_mul]

theorem transpose_of_skew_charge (M : Matrix BasisIndex BasisIndex ℂ)
    (hM : Mᵀ * C = -(C * M)) : Mᵀ = -(C * M * C) := by
  calc
    Mᵀ = Mᵀ * (C * C) := by rw [C_square,mul_one]
    _ = -(C * M * C) := by rw [← Matrix.mul_assoc,hM,neg_mul]

theorem trace_triple_reverse (X Y Z : Matrix BasisIndex BasisIndex ℂ)
    (hX : Xᵀ * C = -(C * X)) (hY : Yᵀ * C = -(C * Y))
    (hZ : Zᵀ * C = -(C * Z)) :
    Matrix.trace (X * Y * Z) = -Matrix.trace (Z * Y * X) := by
  rw [← Matrix.trace_transpose (X * Y * Z),Matrix.transpose_mul,Matrix.transpose_mul,
    transpose_of_skew_charge X hX,transpose_of_skew_charge Y hY,
    transpose_of_skew_charge Z hZ]
  have he : -(C * Z * C) * (-(C * Y * C) * -(C * X * C)) =
      -(C * (Z * Y * X) * C) := by
    simp only [neg_mul,mul_neg,Matrix.mul_assoc,C_mul_C_assoc]
    exact neg_neg _
  rw [he,Matrix.trace_neg,trace_C_conj]

/-- The symmetric cubic trace vanishes on the genuine transpose-skew action.
This intermediate statement concerns the full Dirac space. -/
theorem dirac_symmetric_cubic (X Y Z : Matrix BasisIndex BasisIndex ℂ)
    (hX : Xᵀ * C = -(C * X)) (hY : Yᵀ * C = -(C * Y))
    (hZ : Zᵀ * C = -(C * Z)) :
    Matrix.trace (X * (Y * Z + Z * Y)) = 0 := by
  rw [mul_add,Matrix.trace_add,← Matrix.mul_assoc,← Matrix.mul_assoc,
    trace_triple_reverse X Y Z hX hY hZ,Matrix.trace_mul_cycle Z Y X]
  exact neg_add_cancel _

theorem gamma_single (i : Fin 10) (s : BasisIndex) :
    gamma i (Pi.single s 1) = (rawPhase i (EuclideanSpin10Spinor.flip i s) : ℂ) •
      (Pi.single (EuclideanSpin10Spinor.flip i s) 1 : DiracSpace) := by
  funext t
  by_cases h : t = EuclideanSpin10Spinor.flip i s
  · subst t
    change (rawPhase i (EuclideanSpin10Spinor.flip i s) : ℂ) *
      (Pi.single s 1 : DiracSpace) (EuclideanSpin10Spinor.flip i (EuclideanSpin10Spinor.flip i s)) =
      (rawPhase i (EuclideanSpin10Spinor.flip i s) : ℂ) *
        (Pi.single (EuclideanSpin10Spinor.flip i s) 1 : DiracSpace) (EuclideanSpin10Spinor.flip i s)
    rw [flip_square]
    simp
  · have ht : EuclideanSpin10Spinor.flip i t ≠ s := by
      intro ht
      exact h ((flip_eq_iff i t s).mp ht).symm
    simp [gamma,h,ht]

theorem gamma_sandwich_entry (i : Fin 10) (f : Module.End ℂ DiracSpace)
    (s : BasisIndex) : matrixOf (gamma i * f * gamma i) s s =
      matrixOf f (EuclideanSpin10Spinor.flip i s) (EuclideanSpin10Spinor.flip i s) := by
  change (rawPhase i s : ℂ) * f (gamma i (Pi.single s 1))
    (EuclideanSpin10Spinor.flip i s) = _
  rw [gamma_single,map_smul]
  change (rawPhase i s : ℂ) * ((rawPhase i (EuclideanSpin10Spinor.flip i s) : ℂ) *
    f (Pi.single (EuclideanSpin10Spinor.flip i s) 1) (EuclideanSpin10Spinor.flip i s)) = _
  rw [← mul_assoc,← map_mul GaussianInt.toComplex,rawPhase_square]
  simp [matrixOf,LinearMap.toMatrixAlgEquiv'_apply]

theorem G_square (i : Fin 10) : G i * G i = 1 := by
  rw [← map_mul,gamma_square,map_one]

theorem diagonal_flip_of_commute (i : Fin 10) (M : Matrix BasisIndex BasisIndex ℂ)
    (h : Commute (G i) M) (s : BasisIndex) :
    M (EuclideanSpin10Spinor.flip i s) (EuclideanSpin10Spinor.flip i s) = M s s := by
  have he : G i * M * G i = M := by
    rw [h.eq,Matrix.mul_assoc,G_square,mul_one]
  have hentry := gamma_sandwich_entry i (matrixOf.symm M) s
  rw [map_mul,map_mul,matrixOf.apply_symm_apply] at hentry
  rw [he] at hentry
  exact hentry.symm

def flipChiral (i : Fin 10) (b : Bool) : ChiralIndex b ≃ ChiralIndex (!b) where
  toFun s := ⟨EuclideanSpin10Spinor.flip i s.val,by rw [parity_flip,s.property]⟩
  invFun s := ⟨EuclideanSpin10Spinor.flip i s.val,by simp [parity_flip,s.property]⟩
  left_inv s := by apply Subtype.ext; exact flip_square i s.val
  right_inv s := by apply Subtype.ext; exact flip_square i s.val

/-- The actual diagonal trace on the sixteen coordinates of one chirality. -/
def chiralTrace (b : Bool) (M : Matrix BasisIndex BasisIndex ℂ) : ℂ :=
  ∑ s : ChiralIndex b, M s.val s.val

theorem chiralTrace_flip (i : Fin 10) (b : Bool) (M : Matrix BasisIndex BasisIndex ℂ)
    (h : Commute (G i) M) : chiralTrace b M = chiralTrace (!b) M := by
  exact Fintype.sum_equiv (flipChiral i b) _ _
    (fun s => (diagonal_flip_of_commute i M h s.val).symm)

theorem chiralTrace_split (M : Matrix BasisIndex BasisIndex ℂ) :
    chiralTrace false M + chiralTrace true M = Matrix.trace M := by
  have h := Fintype.sum_subtype_add_sum_subtype (fun s : BasisIndex => parity s = false)
    (fun s => M s s)
  simpa only [Bool.not_eq_false] using! h

theorem chiralTrace_zero_of_commute (i : Fin 10) (b : Bool)
    (M : Matrix BasisIndex BasisIndex ℂ) (h : Commute (G i) M)
    (ht : Matrix.trace M = 0) : chiralTrace b M = 0 := by
  have hs := chiralTrace_split M
  rw [ht] at hs
  have he := chiralTrace_flip i false M h
  change chiralTrace false M = chiralTrace true M at he
  cases b
  · linear_combination (hs + he) / 2
  · linear_combination (hs - he) / 2

theorem G_anticommute (i j : Fin 10) (h : i ≠ j) : G i * G j = -(G j * G i) := by
  apply eq_neg_of_add_eq_zero_left
  rw [← map_mul,← map_mul,← map_add]
  exact congrArg matrixOf (gamma_anticommute i j h)

theorem G_commutes_bivector (u i j : Fin 10) (hui : u ≠ i) (huj : u ≠ j) :
    Commute (G u) (bivector i j) := by
  change G u * (G i * G j) = (G i * G j) * G u
  rw [← Matrix.mul_assoc,G_anticommute u i hui,neg_mul,Matrix.mul_assoc,
    G_anticommute u j huj,mul_neg]
  exact (neg_neg _).trans (Matrix.mul_assoc _ _ _).symm

/-- Six axis indices cannot exhaust the ten genuine Clifford generators. -/
theorem unused_axis (i j k l m n : Fin 10) :
    ∃ u : Fin 10, u ≠ i ∧ u ≠ j ∧ u ≠ k ∧ u ≠ l ∧ u ≠ m ∧ u ≠ n := by
  let axes := [i,j,k,l,m,n]
  have hcard : axes.toFinset.card < (Finset.univ : Finset (Fin 10)).card := by
    have h := axes.toFinset_card_le
    simpa only [Finset.card_univ,Fintype.card_fin,List.length_cons,List.length_nil] using
      (lt_of_le_of_lt h (by decide : 6 < 10))
  obtain ⟨u,_,hu⟩ := Finset.exists_mem_notMem_of_card_lt_card hcard
  refine ⟨u,?_⟩
  simpa [axes] using hu

/-- Each of the two actual chiral traces vanishes on every generator triple. -/
theorem chiral_bivector_symmetric_cubic (b : Bool) (i j k l m n : Fin 10)
    (hij : i ≠ j) (hkl : k ≠ l) (hmn : m ≠ n) :
    chiralTrace b (bivector i j * (bivector k l * bivector m n +
      bivector m n * bivector k l)) = 0 := by
  obtain ⟨u,hui,huj,huk,hul,hum,hun⟩ := unused_axis i j k l m n
  have h1 := G_commutes_bivector u i j hui huj
  have h2 := G_commutes_bivector u k l huk hul
  have h3 := G_commutes_bivector u m n hum hun
  exact chiralTrace_zero_of_commute u b _
    (h1.mul_right ((h2.mul_right h3).add_right (h3.mul_right h2)))
    (dirac_symmetric_cubic _ _ _ (bivector_transpose_charge i j hij)
      (bivector_transpose_charge k l hkl) (bivector_transpose_charge m n hmn))

/-- The actual Clifford spin element formed from two unit coordinate axes. -/
def pairSpin (i j : Fin 10) : EuclideanSpin.Spin 10 :=
  EuclideanSpin.pair (EuclideanSpin.axis i) (EuclideanSpin.axis j)
    (EuclideanSpin.quadraticForm_axis _) (EuclideanSpin.quadraticForm_axis _)

theorem diracMatrix_pairSpin (i j : Fin 10) :
    diracMatrix (pairSpin i j) = bivector i j := by
  have he (u : Fin 10) : vector (EuclideanSpin.axis u) = gamma u := by
    simpa only [Pi.basisFun_apply] using! vector_basis u
  change matrixOf (cliffordRep (CliffordAlgebra.ι (EuclideanSpin.quadraticForm 10)
    (EuclideanSpin.axis i) * CliffordAlgebra.ι (EuclideanSpin.quadraticForm 10)
      (EuclideanSpin.axis j))) = _
  rw [map_mul,cliffordRep_vector,cliffordRep_vector,he,he,map_mul]
  rfl

/-- The same bivector on the actual sixteen-dimensional representation. -/
def chiralBivector (b : Bool) (i j : Fin 10) :
    Matrix (ChiralIndex b) (ChiralIndex b) ℂ := chiralMatrix b (pairSpin i j)

theorem trace_chiralMatrix (b : Bool) (g : EuclideanSpin.Spin 10) :
    Matrix.trace (chiralMatrix b g) = chiralTrace b (diracMatrix g) := by
  unfold Matrix.trace chiralTrace
  apply Finset.sum_congr rfl
  intro s _
  exact chiralMatrix_entry b g s s

theorem chiralTrace_add (b : Bool) (M N : Matrix BasisIndex BasisIndex ℂ) :
    chiralTrace b (M + N) = chiralTrace b M + chiralTrace b N := by
  simp [chiralTrace,Finset.sum_add_distrib]

theorem chiral_matrix_symmetric_cubic (b : Bool) (i j k l m n : Fin 10)
    (hij : i ≠ j) (hkl : k ≠ l) (hmn : m ≠ n) :
    Matrix.trace (chiralBivector b i j * (chiralBivector b k l * chiralBivector b m n +
      chiralBivector b m n * chiralBivector b k l)) = 0 := by
  have h := chiral_bivector_symmetric_cubic b i j k l m n hij hkl hmn
  rw [mul_add,chiralTrace_add] at h
  dsimp only [chiralBivector]
  rw [mul_add,Matrix.trace_add,← map_mul,← map_mul,← map_mul,← map_mul,
    trace_chiralMatrix,trace_chiralMatrix]
  simpa only [map_mul,diracMatrix_pairSpin] using h

/-- The symmetric cubic trace of three matrices in one fixed chirality. -/
def cubicTrace (b : Bool) (X Y Z : Matrix (ChiralIndex b) (ChiralIndex b) ℂ) : ℂ :=
  Matrix.trace (X * (Y * Z + Z * Y))

theorem cubicTrace_sum_left (b : Bool) {α : Type*} (s : Finset α)
    (X : α → Matrix (ChiralIndex b) (ChiralIndex b) ℂ)
    (Y Z : Matrix (ChiralIndex b) (ChiralIndex b) ℂ) :
    cubicTrace b (∑ a ∈ s, X a) Y Z = ∑ a ∈ s, cubicTrace b (X a) Y Z := by
  simp only [cubicTrace,Finset.sum_mul,Matrix.trace_sum]

theorem cubicTrace_sum_middle (b : Bool) {α : Type*} (s : Finset α)
    (X : Matrix (ChiralIndex b) (ChiralIndex b) ℂ)
    (Y : α → Matrix (ChiralIndex b) (ChiralIndex b) ℂ)
    (Z : Matrix (ChiralIndex b) (ChiralIndex b) ℂ) :
    cubicTrace b X (∑ a ∈ s, Y a) Z = ∑ a ∈ s, cubicTrace b X (Y a) Z := by
  simp only [cubicTrace,Finset.sum_mul,Finset.mul_sum,mul_add,
    Matrix.trace_sum,Matrix.trace_add,Finset.sum_add_distrib]

theorem cubicTrace_sum_right (b : Bool) {α : Type*} (s : Finset α)
    (X Y : Matrix (ChiralIndex b) (ChiralIndex b) ℂ)
    (Z : α → Matrix (ChiralIndex b) (ChiralIndex b) ℂ) :
    cubicTrace b X Y (∑ a ∈ s, Z a) = ∑ a ∈ s, cubicTrace b X Y (Z a) := by
  simp only [cubicTrace,Finset.sum_mul,Finset.mul_sum,mul_add,
    Matrix.trace_sum,Matrix.trace_add,Finset.sum_add_distrib]

theorem cubicTrace_smul_left (b : Bool) (r : ℂ)
    (X Y Z : Matrix (ChiralIndex b) (ChiralIndex b) ℂ) :
    cubicTrace b (r • X) Y Z = r * cubicTrace b X Y Z := by
  simp only [cubicTrace,Matrix.smul_mul,Matrix.trace_smul,smul_eq_mul]

theorem cubicTrace_smul_middle (b : Bool) (r : ℂ)
    (X Y Z : Matrix (ChiralIndex b) (ChiralIndex b) ℂ) :
    cubicTrace b X (r • Y) Z = r * cubicTrace b X Y Z := by
  simp only [cubicTrace,Matrix.smul_mul,Matrix.mul_smul,← smul_add,
    Matrix.trace_smul,smul_eq_mul]

theorem cubicTrace_smul_right (b : Bool) (r : ℂ)
    (X Y Z : Matrix (ChiralIndex b) (ChiralIndex b) ℂ) :
    cubicTrace b X Y (r • Z) = r * cubicTrace b X Y Z := by
  simp only [cubicTrace,Matrix.smul_mul,Matrix.mul_smul,← smul_add,
    Matrix.trace_smul,smul_eq_mul]

/-- The 45 independent coordinate bivector positions. -/
abbrev BivectorIndex := {p : Fin 10 × Fin 10 // p.1 < p.2}

theorem bivectorIndex_card : Fintype.card BivectorIndex = 45 := by decide

/-- Complex linear combinations of the actual coordinate bivectors. -/
def chiralBivectorAction (b : Bool) (c : BivectorIndex → ℂ) :
    Matrix (ChiralIndex b) (ChiralIndex b) ℂ :=
  ∑ p : BivectorIndex, c p • chiralBivector b p.val.1 p.val.2

/-- The full symmetric cubic tensor vanishes on the constructed chiral bivector
space, for arbitrary complex coefficients and either chirality. -/
theorem chiralBivectorAction_cubic_zero (b : Bool) (a c d : BivectorIndex → ℂ) :
    Matrix.trace (chiralBivectorAction b a *
      (chiralBivectorAction b c * chiralBivectorAction b d +
        chiralBivectorAction b d * chiralBivectorAction b c)) = 0 := by
  change cubicTrace b _ _ _ = 0
  unfold chiralBivectorAction
  rw [cubicTrace_sum_left]
  apply Finset.sum_eq_zero
  intro p _
  rw [cubicTrace_sum_middle]
  apply Finset.sum_eq_zero
  intro q _
  rw [cubicTrace_sum_right]
  apply Finset.sum_eq_zero
  intro r _
  rw [cubicTrace_smul_left,cubicTrace_smul_middle,cubicTrace_smul_right]
  have h := chiral_matrix_symmetric_cubic b p.val.1 p.val.2 q.val.1 q.val.2
    r.val.1 r.val.2 (ne_of_lt p.property) (ne_of_lt q.property) (ne_of_lt r.property)
  change cubicTrace b _ _ _ = 0 at h
  rw [h,mul_zero,mul_zero,mul_zero]

theorem pairSpin_square (i j : Fin 10) (hij : i ≠ j) :
    pairSpin i j * pairSpin i j = EuclideanSpin.minusOne (0 : Fin 10) := by
  apply Subtype.ext
  exact (pow_two _).symm.trans (EuclideanSpin.pair_sq_of_orthogonal _ _ _ _
    (EuclideanSpin.axes_orthogonal i j hij))

theorem chiralBivector_square (b : Bool) (i j : Fin 10) (hij : i ≠ j) :
    chiralBivector b i j * chiralBivector b i j = -1 := by
  rw [chiralBivector,← map_mul,pairSpin_square i j hij,chiralMatrix_minusOne]

theorem chiralIndex_card (b : Bool) : Fintype.card (ChiralIndex b) = 16 := by
  cases b <;> decide

/-- A nonzero quadratic trace distinguishes this action from the zero action. -/
theorem chiralBivector_quadratic_trace (b : Bool) (i j : Fin 10) (hij : i ≠ j) :
    Matrix.trace (chiralBivector b i j * chiralBivector b i j) = -16 := by
  rw [chiralBivector_square b i j hij,Matrix.trace_neg]
  simp [Matrix.trace_one,chiralIndex_card]

theorem chiralBivector_ne_zero (b : Bool) (i j : Fin 10) (hij : i ≠ j) :
    chiralBivector b i j ≠ 0 := by
  intro h
  have ht := chiralBivector_quadratic_trace b i j hij
  rw [h,zero_mul,Matrix.trace_zero] at ht
  norm_num at ht

example : Matrix.trace (chiralBivector false 0 1 * chiralBivector false 0 1) = -16 :=
  chiralBivector_quadratic_trace false 0 1 (by decide)
example : Matrix.trace (chiralBivector true 8 9 * chiralBivector true 8 9) = -16 :=
  chiralBivector_quadratic_trace true 8 9 (by decide)

/-- An actual unit vector moving in the coordinate two-plane. -/
def rotationAxis (i j : Fin 10) (t : ℝ) : Fin 10 → ℝ :=
  Real.cos t • EuclideanSpin.axis i + Real.sin t • EuclideanSpin.axis j

theorem rotationAxis_unit (i j : Fin 10) (hij : i ≠ j) (t : ℝ) :
    EuclideanSpin.quadraticForm 10 (rotationAxis i j t) = 1 := by
  unfold rotationAxis
  rw [QuadraticMap.map_add (EuclideanSpin.quadraticForm 10),
    QuadraticMap.polar_smul_left,QuadraticMap.polar_smul_right,
    (EuclideanSpin.axes_orthogonal i j hij).polar_eq_zero]
  simp only [QuadraticMap.map_smul,EuclideanSpin.quadraticForm_axis,
    smul_eq_mul,mul_one]
  nlinarith [Real.sin_sq_add_cos_sq t]

/-- A curve in the original Clifford spin group, through its identity. -/
def rotationSpin (i j : Fin 10) (hij : i ≠ j) (t : ℝ) : EuclideanSpin.Spin 10 :=
  EuclideanSpin.pair (EuclideanSpin.axis i) (rotationAxis i j t)
    (EuclideanSpin.quadraticForm_axis _) (rotationAxis_unit i j hij t)

theorem rotationSpin_zero (i j : Fin 10) (hij : i ≠ j) :
    rotationSpin i j hij 0 = 1 := by
  apply Subtype.ext
  change CliffordAlgebra.ι (EuclideanSpin.quadraticForm 10) (EuclideanSpin.axis i) *
    CliffordAlgebra.ι (EuclideanSpin.quadraticForm 10) (rotationAxis i j 0) = 1
  simp only [rotationAxis,Real.cos_zero,Real.sin_zero,one_smul,zero_smul,add_zero]
  rw [CliffordAlgebra.ι_sq_scalar,EuclideanSpin.quadraticForm_axis,map_one]

theorem diracMatrix_rotationSpin (i j : Fin 10) (hij : i ≠ j) (t : ℝ) :
    diracMatrix (rotationSpin i j hij t) =
      Real.cos t • (1 : Matrix BasisIndex BasisIndex ℂ) + Real.sin t • bivector i j := by
  have he (u : Fin 10) : vector (EuclideanSpin.axis u) = gamma u := by
    simpa only [Pi.basisFun_apply] using! vector_basis u
  change matrixOf (cliffordRep (CliffordAlgebra.ι (EuclideanSpin.quadraticForm 10)
    (EuclideanSpin.axis i) * CliffordAlgebra.ι (EuclideanSpin.quadraticForm 10)
      (rotationAxis i j t))) = _
  rw [map_mul,cliffordRep_vector,cliffordRep_vector,rotationAxis,map_add,map_smul,map_smul,
    he,he,mul_add,mul_smul_comm,mul_smul_comm,gamma_square,map_add,
    matrixOf_real_smul,matrixOf_real_smul,map_one,map_mul]
  rfl

theorem chiralMatrix_rotationSpin (b : Bool) (i j : Fin 10) (hij : i ≠ j) (t : ℝ) :
    chiralMatrix b (rotationSpin i j hij t) =
      Real.cos t • (1 : Matrix (ChiralIndex b) (ChiralIndex b) ℂ) +
        Real.sin t • chiralBivector b i j := by
  ext s u
  rw [chiralMatrix_entry,diracMatrix_rotationSpin]
  have hb := chiralMatrix_entry b (pairSpin i j) s u
  rw [diracMatrix_pairSpin] at hb
  change (Real.cos t • (1 : Matrix BasisIndex BasisIndex ℂ)) s.val u.val +
      (Real.sin t • bivector i j) s.val u.val =
    (Real.cos t • (1 : Matrix (ChiralIndex b) (ChiralIndex b) ℂ)) s u +
      (Real.sin t • chiralBivector b i j) s u
  simp only [Matrix.smul_apply,← hb]
  congr 2
  simp [Matrix.one_apply,Subtype.ext_iff]

open scoped Matrix.Norms.Operator

local instance realComplex_isBoundedSMul : IsBoundedSMul ℝ ℂ :=
  .of_norm_smul_le (fun r z => by
    change ‖(r : ℂ) * z‖ ≤ ‖r‖ * ‖z‖
    simp only [norm_mul,Complex.norm_real,Real.norm_eq_abs,le_refl])

local instance chiralMatrix_normedSpace (b : Bool) :
    NormedSpace ℝ (Matrix (ChiralIndex b) (ChiralIndex b) ℂ) :=
  Matrix.linftyOpNormedSpace

local instance chiralMatrix_isBoundedSMul (b : Bool) :
    IsBoundedSMul ℝ (Matrix (ChiralIndex b) (ChiralIndex b) ℂ) :=
  Matrix.linftyOpIsBoundedSMul

/-- The bivectors used in the cubic calculation are derivatives of actual spin
curves in the actual chiral representation, at the identity. -/
theorem chiralBivector_hasDerivAt (b : Bool) (i j : Fin 10) (hij : i ≠ j) :
    HasDerivAt (fun t : ℝ => chiralMatrix b (rotationSpin i j hij t))
      (chiralBivector b i j) 0 := by
  have hc := (ContinuousLinearMap.toSpanSingleton ℝ
    (1 : Matrix (ChiralIndex b) (ChiralIndex b) ℂ)).hasFDerivAt.comp_hasDerivAt 0
      (Real.hasDerivAt_cos 0)
  have hs := (ContinuousLinearMap.toSpanSingleton ℝ
    (chiralBivector b i j)).hasFDerivAt.comp_hasDerivAt 0 (Real.hasDerivAt_sin 0)
  have h := hc.add hs
  change HasDerivAt (fun t : ℝ =>
    Real.cos t • (1 : Matrix (ChiralIndex b) (ChiralIndex b) ℂ) +
      Real.sin t • chiralBivector b i j)
    ((-Real.sin 0) • (1 : Matrix (ChiralIndex b) (ChiralIndex b) ℂ) +
      Real.cos 0 • chiralBivector b i j) 0 at h
  simpa only [Real.sin_zero,Real.cos_zero,neg_zero,zero_smul,one_smul,zero_add,
    ← chiralMatrix_rotationSpin b i j hij] using h

assert_pure_kernel realComplex_isBoundedSMul
assert_pure_kernel chiralMatrix_normedSpace
assert_pure_kernel chiralMatrix_isBoundedSMul
assert_pure_kernel rotationAxis
assert_pure_kernel rotationAxis_unit
assert_pure_kernel rotationSpin
assert_pure_kernel rotationSpin_zero
assert_pure_kernel diracMatrix_rotationSpin
assert_pure_kernel chiralMatrix_rotationSpin
assert_pure_kernel chiralBivector_hasDerivAt
#print axioms chiralBivector_hasDerivAt

assert_pure_kernel cubicTrace
assert_pure_kernel cubicTrace_sum_left
assert_pure_kernel cubicTrace_sum_middle
assert_pure_kernel cubicTrace_sum_right
assert_pure_kernel cubicTrace_smul_left
assert_pure_kernel cubicTrace_smul_middle
assert_pure_kernel cubicTrace_smul_right
assert_pure_kernel BivectorIndex
assert_pure_kernel bivectorIndex_card
assert_pure_kernel chiralBivectorAction
assert_pure_kernel chiralBivectorAction_cubic_zero
assert_pure_kernel pairSpin_square
assert_pure_kernel chiralBivector_square
assert_pure_kernel chiralIndex_card
assert_pure_kernel chiralBivector_quadratic_trace
assert_pure_kernel chiralBivector_ne_zero
#print axioms chiralBivectorAction_cubic_zero
#print axioms chiralBivector_quadratic_trace

#check chiral_matrix_symmetric_cubic
assert_pure_kernel unused_axis
assert_pure_kernel chiral_bivector_symmetric_cubic
assert_pure_kernel pairSpin
assert_pure_kernel diracMatrix_pairSpin
assert_pure_kernel chiralBivector
assert_pure_kernel trace_chiralMatrix
assert_pure_kernel chiralTrace_add
assert_pure_kernel chiral_matrix_symmetric_cubic
#print axioms chiral_matrix_symmetric_cubic
#check bivector_transpose_charge
assert_pure_kernel chiralTrace_split
assert_pure_kernel chiralTrace_zero_of_commute
assert_pure_kernel G_anticommute
assert_pure_kernel G_commutes_bivector
assert_pure_kernel gamma_single
assert_pure_kernel gamma_sandwich_entry
assert_pure_kernel G_square
assert_pure_kernel diagonal_flip_of_commute
assert_pure_kernel flipChiral
assert_pure_kernel chiralTrace
assert_pure_kernel chiralTrace_flip
#print axioms chiralTrace_flip
assert_pure_kernel C_mul_C_assoc
assert_pure_kernel trace_C_conj
assert_pure_kernel transpose_of_skew_charge
assert_pure_kernel trace_triple_reverse
assert_pure_kernel dirac_symmetric_cubic
#print axioms dirac_symmetric_cubic
assert_pure_kernel flipAll
assert_pure_kernel rawCharge
assert_pure_kernel transposeSign
assert_pure_kernel flipAll_square
assert_pure_kernel flipAll_flip
assert_pure_kernel rawCharge_square
assert_pure_kernel rawCharge_gamma
assert_pure_kernel rawPhase_flip_sign
assert_pure_kernel charge
assert_pure_kernel G
assert_pure_kernel C
assert_pure_kernel charge_square
assert_pure_kernel C_square
assert_pure_kernel gamma_transpose
assert_pure_kernel charge_gamma
assert_pure_kernel transpose_gamma_charge
assert_pure_kernel bivector
assert_pure_kernel bivector_transpose_charge
#print axioms charge_gamma
#print axioms bivector_transpose_charge
end
end PhysProof.EuclideanSpin10BivectorTrace
