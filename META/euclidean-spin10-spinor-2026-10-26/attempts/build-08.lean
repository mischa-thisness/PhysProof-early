import PhysProof.Algebra.LieGroup.EuclideanSpinConnected
import Mathlib.NumberTheory.Zsqrtd.GaussianInt

/-!
# Concrete complex spinors for the actual Euclidean Spin(10)

Signed bit flips give ten Clifford generators on a 32-dimensional complex space.
Parity will distinguish the two chiral summands. Anomaly cancellation and
irreducibility are separate obligations.
-/

namespace PhysProof.EuclideanSpin10Spinor

abbrev BasisIndex := Fin 5 → Bool
abbrev DiracSpace := BasisIndex → ℂ

def site (i : Fin 10) : Fin 5 := ⟨i.val / 2, by omega⟩

def flip (i : Fin 10) (s : BasisIndex) : BasisIndex :=
  Function.update s (site i) (!(s (site i)))

def rawPhase (i : Fin 10) (s : BasisIndex) : GaussianInt :=
  (-1) ^ (∑ j : Fin 5, if j < site i ∧ s j = true then 1 else 0) *
    if i.val % 2 = 0 then 1 else if s (site i) then ⟨0, 1⟩ else ⟨0, -1⟩

theorem flip_square (i : Fin 10) (s : BasisIndex) : flip i (flip i s) = s := by
  funext j
  by_cases h : j = site i <;> simp [flip, h]

theorem flip_commute (i j : Fin 10) (s : BasisIndex) :
    flip j (flip i s) = flip i (flip j s) := by
  funext k
  by_cases hi : k = site i <;> by_cases hj : k = site j <;>
    simp_all [flip, Function.update_apply]

theorem rawPhase_square : ∀ (i : Fin 10) (s : BasisIndex),
    rawPhase i s * rawPhase i (flip i s) = 1 := by
  decide

theorem rawPhase_anticommute : ∀ (i j : Fin 10), i ≠ j → ∀ s : BasisIndex,
    rawPhase i s * rawPhase j (flip i s) +
      rawPhase j s * rawPhase i (flip j s) = 0 := by
  decide

noncomputable section

def gamma (i : Fin 10) : Module.End ℂ DiracSpace where
  toFun v s := (rawPhase i s : ℂ) * v (flip i s)
  map_add' v w := by ext s; simp [mul_add]
  map_smul' c v := by ext s; simp [mul_left_comm]

theorem gamma_square (i : Fin 10) : gamma i * gamma i = 1 := by
  apply LinearMap.ext
  intro v
  funext s
  change (rawPhase i s : ℂ) * ((rawPhase i (flip i s) : ℂ) * v (flip i (flip i s))) = v s
  rw [flip_square, ← mul_assoc, ← map_mul GaussianInt.toComplex, rawPhase_square]
  simp

theorem gamma_anticommute (i j : Fin 10) (hij : i ≠ j) :
    gamma i * gamma j + gamma j * gamma i = 0 := by
  apply LinearMap.ext
  intro v
  funext s
  change (rawPhase i s : ℂ) * ((rawPhase j (flip i s) : ℂ) * v (flip j (flip i s))) +
    (rawPhase j s : ℂ) * ((rawPhase i (flip j s) : ℂ) * v (flip i (flip j s))) = 0
  rw [flip_commute, ← mul_assoc, ← mul_assoc, ← add_mul,
    ← map_mul GaussianInt.toComplex, ← map_mul GaussianInt.toComplex,
    ← map_add GaussianInt.toComplex, rawPhase_anticommute i j hij]
  simp

/-- The ten generators extend linearly to all actual Euclidean vectors. -/
def vector : (Fin 10 → ℝ) →ₗ[ℝ] Module.End ℂ DiracSpace :=
  (Pi.basisFun ℝ (Fin 10)).constr ℝ gamma

@[simp] theorem vector_basis (i : Fin 10) :
    vector ((Pi.basisFun ℝ (Fin 10)) i) = gamma i := by
  exact (Pi.basisFun ℝ (Fin 10)).constr_basis ℝ gamma i

theorem vector_square : ∀ v : Fin 10 → ℝ,
    vector v * vector v = algebraMap ℝ _ (EuclideanSpin.quadraticForm 10 v) := by
  have h2 : IsUnit (2 : Module.End ℂ DiracSpace) := by
    have h := (isUnit_iff_ne_zero.mpr (by norm_num : (2 : ℝ) ≠ 0)).map
      (algebraMap ℝ (Module.End ℂ DiracSpace))
    rw [map_ofNat] at h
    exact h
  apply (CliffordAlgebra.forall_mul_self_eq_iff
    (Q := EuclideanSpin.quadraticForm 10) h2 vector).mpr
  apply (Pi.basisFun ℝ (Fin 10)).ext
  intro i
  apply (Pi.basisFun ℝ (Fin 10)).ext
  intro j
  change vector ((Pi.basisFun ℝ (Fin 10)) i) *
      vector ((Pi.basisFun ℝ (Fin 10)) j) +
    vector ((Pi.basisFun ℝ (Fin 10)) j) *
      vector ((Pi.basisFun ℝ (Fin 10)) i) =
    algebraMap ℝ _ (QuadraticMap.polar (EuclideanSpin.quadraticForm 10)
      ((Pi.basisFun ℝ (Fin 10)) i) ((Pi.basisFun ℝ (Fin 10)) j))
  rw [vector_basis, vector_basis]
  simp only [Pi.basisFun_apply]
  change gamma i * gamma j + gamma j * gamma i =
    algebraMap ℝ _ (QuadraticMap.polar (EuclideanSpin.quadraticForm 10)
      (EuclideanSpin.axis i) (EuclideanSpin.axis j))
  by_cases hij : i = j
  · subst j
    rw [gamma_square, QuadraticMap.polar_self, EuclideanSpin.quadraticForm_axis]
    norm_num [map_ofNat]
  · rw [gamma_anticommute i j hij, (EuclideanSpin.axes_orthogonal i j hij).polar_eq_zero]
    simp

/-- A genuine real Clifford algebra action on a complex 32-dimensional space. -/
def cliffordRep : EuclideanSpin.Clifford 10 →ₐ[ℝ] Module.End ℂ DiracSpace :=
  CliffordAlgebra.lift (EuclideanSpin.quadraticForm 10) ⟨vector, vector_square⟩

@[simp] theorem cliffordRep_vector (v : Fin 10 → ℝ) :
    cliffordRep (CliffordAlgebra.ι (EuclideanSpin.quadraticForm 10) v) = vector v :=
  CliffordAlgebra.lift_ι_apply _ _ v

/-- Restriction to the actual Spin carrier gives the Dirac action. -/
def diracRep : EuclideanSpin.Spin 10 →* Module.End ℂ DiracSpace :=
  cliffordRep.toMonoidHom.comp (spinGroup
    (EuclideanSpin.quadraticForm 10)).subtype

theorem dirac_dimension : Module.finrank ℂ DiracSpace = 32 := by
  simp [DiracSpace, BasisIndex]

theorem dirac_minusOne : diracRep (EuclideanSpin.minusOne (0 : Fin 10)) = -1 := by
  change cliffordRep (-1) = -1
  simp

/-- Occupation parity splits the actual 32 coordinate spinors. -/
def parity (s : BasisIndex) : Bool :=
  (∑ j : Fin 5, if s j then 1 else 0) % 2 == 1

theorem parity_flip : ∀ (i : Fin 10) (s : BasisIndex),
    parity (flip i s) = !parity s := by decide

/-- The grading involution, acting by a sign on each occupation basis vector. -/
def grading : DiracSpace ≃ₗ[ℂ] DiracSpace where
  toFun v s := if parity s then -v s else v s
  invFun v s := if parity s then -v s else v s
  left_inv v := by funext s; cases h : parity s <;> simp [h]
  right_inv v := by funext s; cases h : parity s <;> simp [h]
  map_add' v w := by funext s; cases h : parity s <;> simp [h, add_comm]
  map_smul' c v := by funext s; cases h : parity s <;> simp [h]

theorem grading_gamma (i : Fin 10) :
    grading.conjAlgEquiv ℝ (gamma i) = -gamma i := by
  apply LinearMap.ext
  intro v
  funext s
  change (if parity s then -((rawPhase i s : ℂ) *
      (if parity (flip i s) then -v (flip i s) else v (flip i s)))
    else (rawPhase i s : ℂ) *
      (if parity (flip i s) then -v (flip i s) else v (flip i s))) =
    -((rawPhase i s : ℂ) * v (flip i s))
  rw [parity_flip]
  cases parity s <;> simp

theorem grading_clifford :
    (grading.conjAlgEquiv ℝ).toAlgHom.comp cliffordRep =
      cliffordRep.comp CliffordAlgebra.involute := by
  apply CliffordAlgebra.hom_ext
  apply (Pi.basisFun ℝ (Fin 10)).ext
  intro i
  change grading.conjAlgEquiv ℝ
    (cliffordRep (CliffordAlgebra.ι (EuclideanSpin.quadraticForm 10)
      ((Pi.basisFun ℝ (Fin 10)) i))) =
    cliffordRep (CliffordAlgebra.involute
      (CliffordAlgebra.ι (EuclideanSpin.quadraticForm 10)
        ((Pi.basisFun ℝ (Fin 10)) i)))
  rw [CliffordAlgebra.involute_ι, map_neg, cliffordRep_vector, vector_basis]
  exact grading_gamma i

theorem grading_dirac (g : EuclideanSpin.Spin 10) (v : DiracSpace) :
    grading (diracRep g v) = diracRep g (grading v) := by
  have h := DFunLike.congr_fun grading_clifford (g : EuclideanSpin.Clifford 10)
  change grading.conjAlgEquiv ℝ (diracRep g) =
    cliffordRep (CliffordAlgebra.involute (g : EuclideanSpin.Clifford 10)) at h
  rw [spinGroup.involute_eq g.property] at h
  have hv := LinearMap.congr_fun h (grading v)
  simpa only [LinearEquiv.conjAlgEquiv_apply, LinearMap.comp_apply,
    LinearEquiv.coe_coe, LinearEquiv.symm_apply_apply] using hv

/-- Spinors supported on one occupation parity. -/
def chiral (b : Bool) : Submodule ℂ DiracSpace where
  carrier := {v | ∀ s, parity s ≠ b → v s = 0}
  zero_mem' := by simp
  add_mem' hv hw s hs := by simp [hv s hs, hw s hs]
  smul_mem' c v hv s hs := by simp [hv s hs]

theorem mem_chiral_iff (b : Bool) (v : DiracSpace) :
    v ∈ chiral b ↔ grading v = (if b then (-1 : ℂ) else 1) • v := by
  constructor
  · intro hv
    funext s
    have h := hv s
    cases hp : parity s <;> cases b <;> simp_all [grading]
  · intro hv s hs
    have h := congrFun hv s
    clear hv
    change (if parity s then -v s else v s) =
      (if b then (-1 : ℂ) else 1) * v s at h
    cases b <;> cases hp : parity s <;> simp [hp] at h hs
    · linear_combination -h / 2
    · linear_combination h / 2

theorem dirac_preserves_chiral (b : Bool) (g : EuclideanSpin.Spin 10)
    (v : DiracSpace) (hv : v ∈ chiral b) : diracRep g v ∈ chiral b := by
  rw [mem_chiral_iff] at hv ⊢
  rw [grading_dirac, hv, map_smul]

/-- The two genuine chiral actions, restricted from the Clifford representation. -/
def chiralRep (b : Bool) : EuclideanSpin.Spin 10 →* Module.End ℂ (chiral b) where
  toFun g := (diracRep g).restrict (dirac_preserves_chiral b g)
  map_one' := by
    apply LinearMap.ext
    intro v
    apply Subtype.ext
    exact LinearMap.congr_fun (map_one diracRep) v
  map_mul' g h := by
    apply LinearMap.ext
    intro v
    apply Subtype.ext
    exact LinearMap.congr_fun (map_mul diracRep g h) v

/-- Restriction to the sixteen coordinates is an actual linear equivalence. -/
def chiralCoordinates (b : Bool) : chiral b ≃ₗ[ℂ] ({s : BasisIndex // parity s = b} → ℂ) where
  toFun v s := v.1 s.1
  invFun w := ⟨fun s => if h : parity s = b then w ⟨s, h⟩ else 0,
    by intro s hs; simp [hs]⟩
  left_inv v := by
    apply Subtype.ext
    funext s
    by_cases h : parity s = b
    · simp [h]
    · simp [h, v.property s h]
  right_inv w := by funext s; simp [s.property]
  map_add' _ _ := rfl
  map_smul' _ _ := rfl

theorem chiral_dimension (b : Bool) : Module.finrank ℂ (chiral b) = 16 := by
  rw [(chiralCoordinates b).finrank_eq, Module.finrank_fintype_fun_eq_card]
  cases b <;> decide

theorem chiral_minusOne (b : Bool) :
    chiralRep b (EuclideanSpin.minusOne (0 : Fin 10)) = -1 := by
  apply LinearMap.ext
  intro v
  apply Subtype.ext
  exact LinearMap.congr_fun dirac_minusOne v

#check chiralRep
assert_pure_kernel chiral
assert_pure_kernel mem_chiral_iff
assert_pure_kernel dirac_preserves_chiral
assert_pure_kernel chiralRep
assert_pure_kernel chiralCoordinates
assert_pure_kernel chiral_dimension
assert_pure_kernel chiral_minusOne
#print axioms chiralRep
#print axioms chiral_dimension
#print axioms chiral_minusOne

assert_pure_kernel parity
assert_pure_kernel parity_flip
assert_pure_kernel grading
assert_pure_kernel grading_gamma
assert_pure_kernel grading_clifford
assert_pure_kernel grading_dirac
#print axioms grading_dirac

#check cliffordRep
#check diracRep
assert_pure_kernel gamma_square
assert_pure_kernel gamma_anticommute
assert_pure_kernel vector_square
assert_pure_kernel cliffordRep
assert_pure_kernel diracRep
assert_pure_kernel dirac_dimension
assert_pure_kernel dirac_minusOne
#print axioms cliffordRep
#print axioms diracRep
#print axioms dirac_minusOne
end
end PhysProof.EuclideanSpin10Spinor
