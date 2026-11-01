import PhysProof.Algebra.LieGroup.EuclideanSpin10BivectorTrace
import Mathlib.RepresentationTheory.Irreducible

/-!
# Irreducibility of the actual Spin(10) chiral representations

The five genuine coordinate Spin pairs act diagonally and distinguish every
occupation coordinate. Their linear combinations isolate a coordinate of any
invariant subspace. Actual even Clifford words transport coordinates within
one chirality. All representations and their carrier spaces are unchanged.

This leaf does not identify the full canonical Spin Lie algebra or migrate the
original opaque anomaly interface.
-/

set_option autoImplicit false

namespace PhysProof.EuclideanSpin10SpinorIrreducible
open EuclideanSpin10Spinor EuclideanSpin10BivectorTrace

/-- The previously defined pair phase is -i on an occupied site and +i otherwise;
ordinary kernel computation checks the actual Gaussian formula on 5 × 32 cases. -/
theorem pairPhase_value : ∀ (k : Fin 5) (s : BasisIndex),
    pairPhase k s = if s k then (⟨0,-1⟩ : GaussianInt) else ⟨0,1⟩ := by decide

noncomputable section

/-- A Dirac submodule stable under the existing actual Spin representation. -/
def Invariant (N : Submodule ℂ DiracSpace) : Prop :=
  ∀ (g : EuclideanSpin.Spin 10) (v : DiracSpace), v ∈ N → diracRep g v ∈ N

/-- A genuine spectral filter formed from the actual group element `basisPair k`. -/
def bitFilter (s : BasisIndex) (k : Fin 5) (v : DiracSpace) : DiracSpace :=
  (2 : ℂ)⁻¹ • (v - (pairPhase k s : ℂ) • diracRep (basisPair k) v)

theorem bitFilter_apply (s : BasisIndex) (k : Fin 5) (v : DiracSpace)
    (t : BasisIndex) : bitFilter s k v t = if t k = s k then v t else 0 := by
  change (2 : ℂ)⁻¹ * (v t - (pairPhase k s : ℂ) * diracRep (basisPair k) v t) = _
  rw [dirac_basisPair_apply,pairPhase_value,pairPhase_value]
  cases s k <;> cases t k <;>
    simp [GaussianInt.toComplex] <;> ring_nf <;> simp [Complex.I_sq] <;> ring

theorem bitFilter_mem (N : Submodule ℂ DiracSpace) (hN : Invariant N)
    (s : BasisIndex) (k : Fin 5) (v : DiracSpace) (hv : v ∈ N) :
    bitFilter s k v ∈ N :=
  N.smul_mem _ (N.sub_mem hv (N.smul_mem _ (hN (basisPair k) v hv)))

/-- Five actual Spin spectral filters isolate one occupation coordinate. -/
def coordinateFilter (s : BasisIndex) (v : DiracSpace) : DiracSpace :=
  bitFilter s 0 (bitFilter s 1 (bitFilter s 2 (bitFilter s 3 (bitFilter s 4 v))))

theorem coordinateFilter_eq (s : BasisIndex) (v : DiracSpace) :
    coordinateFilter s v = Pi.single s (v s) := by
  classical
  funext t
  by_cases h : t = s
  · subst t
    simp [coordinateFilter,bitFilter_apply]
  · have hex : ∃ k, t k ≠ s k := by
      by_contra! hn
      exact h (funext hn)
    obtain ⟨k,hk⟩ := hex
    fin_cases k <;> simp_all [coordinateFilter,bitFilter_apply]

theorem coordinateFilter_mem (N : Submodule ℂ DiracSpace) (hN : Invariant N)
    (s : BasisIndex) (v : DiracSpace) (hv : v ∈ N) : coordinateFilter s v ∈ N :=
  bitFilter_mem N hN s 0 _ (bitFilter_mem N hN s 1 _ (bitFilter_mem N hN s 2 _
    (bitFilter_mem N hN s 3 _ (bitFilter_mem N hN s 4 v hv))))

theorem single_mem_of_coordinate_ne_zero (N : Submodule ℂ DiracSpace)
    (hN : Invariant N) (v : DiracSpace) (hv : v ∈ N) (s : BasisIndex)
    (hs : v s ≠ 0) : (Pi.single s 1 : DiracSpace) ∈ N := by
  have h := N.smul_mem (v s)⁻¹ (coordinateFilter_mem N hN s v hv)
  rw [coordinateFilter_eq] at h
  simpa only [← Pi.single_smul',smul_eq_mul,inv_mul_cancel₀ hs] using h

theorem rawPhase_complex_ne_zero (i : Fin 10) (s : BasisIndex) :
    (rawPhase i s : ℂ) ≠ 0 := by
  have h := congrArg GaussianInt.toComplex (rawPhase_square i s)
  rw [map_mul,map_one] at h
  intro hz
  rw [hz,zero_mul] at h
  exact zero_ne_one h

theorem diracRep_pairSpin (i j : Fin 10) :
    diracRep (pairSpin i j) = gamma i * gamma j := by
  apply EuclideanSpin10SpinorUnitary.matrixOf.injective
  rw [map_mul]
  exact diracMatrix_pairSpin i j

theorem single_mem_flip_pair (N : Submodule ℂ DiracSpace) (hN : Invariant N)
    (s : BasisIndex) (hs : (Pi.single s 1 : DiracSpace) ∈ N) (i j : Fin 10) :
    (Pi.single (EuclideanSpin10Spinor.flip i (EuclideanSpin10Spinor.flip j s)) 1 :
      DiracSpace) ∈ N := by
  have h := hN (pairSpin i j) (Pi.single s 1) hs
  rw [diracRep_pairSpin,Module.End.mul_apply,gamma_single,map_smul,gamma_single,
    smul_smul] at h
  have hc : (rawPhase j (EuclideanSpin10Spinor.flip j s) : ℂ) *
      (rawPhase i (EuclideanSpin10Spinor.flip i (EuclideanSpin10Spinor.flip j s)) : ℂ)
        ≠ 0 := mul_ne_zero (rawPhase_complex_ne_zero _ _) (rawPhase_complex_ne_zero _ _)
  have hi := N.smul_mem ((rawPhase j (EuclideanSpin10Spinor.flip j s) : ℂ) *
      (rawPhase i (EuclideanSpin10Spinor.flip i (EuclideanSpin10Spinor.flip j s)) : ℂ))⁻¹ h
  simpa only [smul_smul,inv_mul_cancel₀ hc,one_smul] using hi

/-- Choose actual two-axis flips at the first four differing occupation sites. -/
def route (s t : BasisIndex) : List (Fin 5) :=
  [0,1,2,3].filter (fun k => s k ≠ t k)

def routeIndex (l : List (Fin 5)) (s : BasisIndex) : BasisIndex :=
  l.foldl (fun u k => EuclideanSpin10Spinor.flip (evenIndex k)
    (EuclideanSpin10Spinor.flip 8 u)) s

/-- Ordinary finite kernel computation checks the explicit route on all pairs
of occupations. Equal parity forces the remaining fifth bit to match. -/
theorem route_matches : ∀ (s t : BasisIndex), parity s = parity t →
    routeIndex (route s t) s = t := by decide

theorem single_mem_route (N : Submodule ℂ DiracSpace) (hN : Invariant N)
    (l : List (Fin 5)) (s : BasisIndex) (hs : (Pi.single s 1 : DiracSpace) ∈ N) :
    (Pi.single (routeIndex l s) 1 : DiracSpace) ∈ N := by
  induction l generalizing s with
  | nil => exact hs
  | cons k l ih =>
    exact ih _ (single_mem_flip_pair N hN s hs (evenIndex k) 8)

theorem single_mem_same_parity (N : Submodule ℂ DiracSpace) (hN : Invariant N)
    (s t : BasisIndex) (hs : (Pi.single s 1 : DiracSpace) ∈ N)
    (hp : parity s = parity t) : (Pi.single t 1 : DiracSpace) ∈ N := by
  rw [← route_matches s t hp]
  exact single_mem_route N hN (route s t) s hs

/-- Any invariant submodule containing a nonzero spinor of one chirality
contains that entire actual chiral space. -/
theorem chiral_le_of_invariant_nonzero (N : Submodule ℂ DiracSpace)
    (hN : Invariant N) (b : Bool) (v : DiracSpace) (hv : v ∈ N)
    (hb : v ∈ chiral b) (hne : v ≠ 0) : chiral b ≤ N := by
  classical
  obtain ⟨s,hs⟩ : ∃ s, v s ≠ 0 := by
    by_contra! h
    exact hne (funext h)
  have hp : parity s = b := by
    by_contra h
    exact hs (hb s h)
  have hsingle := single_mem_of_coordinate_ne_zero N hN v hv s hs
  intro w hw
  rw [← Finset.univ_sum_single w]
  apply N.sum_mem
  intro t _
  by_cases ht : parity t = b
  · have h := single_mem_same_parity N hN s t hsingle (hp.trans ht.symm)
    simpa only [← Pi.single_smul',smul_eq_mul,mul_one] using N.smul_mem (w t) h
  · simp [hw t ht]

/-- Both previously constructed sixteen-dimensional representations of the
actual Clifford Spin group are irreducible in Mathlib's subrepresentation sense. -/
theorem chiralRep_isIrreducible (b : Bool) :
    Representation.IsIrreducible (chiralRep b) := by
  letI : Nontrivial (chiral b) := Module.nontrivial_of_finrank_pos (R := ℂ)
    (by rw [chiral_dimension]; norm_num)
  letI : Nontrivial (Subrepresentation (chiralRep b)) :=
    ⟨⟨⊥,⊤,fun h => (bot_ne_top : (⊥ : Submodule ℂ (chiral b)) ≠ ⊤)
      (congrArg Subrepresentation.toSubmodule h)⟩⟩
  apply IsSimpleOrder.of_forall_eq_top
  intro W hW
  have hWn : W.toSubmodule ≠ ⊥ := by
    intro h
    apply hW
    apply Subrepresentation.toSubmodule_injective
    exact h
  obtain ⟨v,hv,hv0⟩ := Submodule.exists_mem_ne_zero_of_ne_bot hWn
  let N : Submodule ℂ DiracSpace := W.toSubmodule.map (chiral b).subtype
  have hN : Invariant N := by
    intro g w hw
    obtain ⟨u,hu,rfl⟩ := Submodule.mem_map.mp hw
    exact Submodule.mem_map.mpr ⟨chiralRep b g u,W.apply_mem_toSubmodule g hu,rfl⟩
  have hvN : (v : DiracSpace) ∈ N := Submodule.mem_map.mpr ⟨v,hv,rfl⟩
  have hv0' : (v : DiracSpace) ≠ 0 := fun h => hv0 (Subtype.ext h)
  have hle := chiral_le_of_invariant_nonzero N hN b v hvN v.property hv0'
  apply le_antisymm le_top
  intro w _
  obtain ⟨u,hu,he⟩ := Submodule.mem_map.mp (hle w.property)
  have e : u = w := Subtype.ext he
  exact e ▸ hu

example : Representation.IsIrreducible (chiralRep false) := chiralRep_isIrreducible false
example : Representation.IsIrreducible (chiralRep true) := chiralRep_isIrreducible true

#check coordinateFilter_eq
#check single_mem_of_coordinate_ne_zero
assert_pure_kernel pairPhase_value
assert_pure_kernel Invariant
assert_pure_kernel bitFilter
assert_pure_kernel bitFilter_apply
assert_pure_kernel bitFilter_mem
assert_pure_kernel coordinateFilter
assert_pure_kernel coordinateFilter_eq
assert_pure_kernel coordinateFilter_mem
assert_pure_kernel single_mem_of_coordinate_ne_zero
assert_pure_kernel rawPhase_complex_ne_zero
assert_pure_kernel diracRep_pairSpin
assert_pure_kernel single_mem_flip_pair
assert_pure_kernel route
assert_pure_kernel routeIndex
assert_pure_kernel route_matches
assert_pure_kernel single_mem_route
assert_pure_kernel single_mem_same_parity
assert_pure_kernel chiral_le_of_invariant_nonzero
assert_pure_kernel chiralRep_isIrreducible
#print axioms coordinateFilter_eq
#print axioms single_mem_of_coordinate_ne_zero
#print axioms single_mem_same_parity
#print axioms chiralRep_isIrreducible

end
end PhysProof.EuclideanSpin10SpinorIrreducible
