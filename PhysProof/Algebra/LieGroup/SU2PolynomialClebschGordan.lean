import PhysProof.Algebra.LieGroup.SU2PolynomialTensorIntertwiners
import Mathlib.RingTheory.SimpleModule.Isotypic
import Mathlib.LinearAlgebra.Dimension.Constructions
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas

/-!
# Actual algebraic Clebsch–Gordan decomposition for native SU(2)

The sum map uses the previously constructed determinant-polarization injections.
Whole-sum independence precedes dimension counting. The labels n,m are twice-spin
labels, so the actual summand degrees are n+m-2r for 0 ≤ r ≤ min(n,m).
No orthogonality is assumed; the fundamental norm controls retain the needed rescaling.
-/

set_option autoImplicit false
noncomputable section
open scoped BigOperators TensorProduct MonoidAlgebra DirectSum
namespace PhysProof.SU2PolynomialClebschGordan
open SU2PolynomialRepresentation SU2PolynomialUnitarity SU2PolynomialTensorIntertwiners

abbrev Component (n m : ℕ) := Fin (min n m + 1)
abbrev Target (n m : ℕ) := Vec n ⊗[ℂ] Vec m

def componentDegree (n m : ℕ) (r : Component n m) : ℕ := degree n m r

theorem component_le_left (n m : ℕ) (r : Component n m) : r.val ≤ n :=
  (Nat.le_of_lt_succ r.isLt).trans (min_le_left _ _)

theorem component_le_right (n m : ℕ) (r : Component n m) : r.val ≤ m :=
  (Nat.le_of_lt_succ r.isLt).trans (min_le_right _ _)

/-- Distinct allowed labels have distinct actual source degrees. -/
theorem componentDegree_injective (n m : ℕ) : Function.Injective (componentDegree n m) := by
  intro r s h
  apply Fin.ext
  have hrn := component_le_left n m r
  have hrm := component_le_right n m r
  have hsn := component_le_left n m s
  have hsm := component_le_right n m s
  unfold componentDegree degree at h
  omega

def tensorRepresentation (n m : ℕ) : Representation ℂ SU2 (Target n m) :=
  Representation.tprod (normalizedRepresentation n) (normalizedRepresentation m)

/-- Each map is the previously proved actual native component injection. -/
def componentInjection (n m : ℕ) (r : Component n m) :
    Vec (componentDegree n m r) →ₗ[ℂ] Target n m :=
  injection n m r (component_le_left n m r) (component_le_right n m r)

def componentIntertwiner (n m : ℕ) (r : Component n m) :
    Representation.IntertwiningMap (normalizedRepresentation (componentDegree n m r))
      (tensorRepresentation n m) :=
  intertwiner n m r (component_le_left n m r) (component_le_right n m r)

theorem componentInjection_injective (n m : ℕ) (r : Component n m) :
    Function.Injective (componentInjection n m r) :=
  injection_injective n m r _ _

/-- The actual intertwiner induces a map over the native group algebra. -/
def componentModuleMap (n m : ℕ) (r : Component n m) :
    (normalizedRepresentation (componentDegree n m r)).asModule →ₗ[ℂ[SU2]]
      (tensorRepresentation n m).asModule :=
  Representation.IntertwiningMap.equivLinearMapAsModule _ _ (componentIntertwiner n m r)

theorem componentModuleMap_injective (n m : ℕ) (r : Component n m) :
    Function.Injective (componentModuleMap n m r) :=
  componentInjection_injective n m r

/-- Image submodules retain the full native group action. -/
def componentImage (n m : ℕ) (r : Component n m) :
    Submodule ℂ[SU2] (tensorRepresentation n m).asModule :=
  LinearMap.range (componentModuleMap n m r)

-- As in the primary simple-module APIs, unfold the representation-module instance aliases.
-- This changes elaboration transparency only, not proof trust or resource limits.
set_option backward.isDefEq.respectTransparency false in
instance componentImage_simple (n m : ℕ) (r : Component n m) :
    IsSimpleModule ℂ[SU2] (componentImage n m r) := by
  letI : AddCommGroup (normalizedRepresentation (componentDegree n m r)).asModule :=
    inferInstanceAs (AddCommGroup (Vec (componentDegree n m r)))
  letI : Module ℂ[SU2] (normalizedRepresentation (componentDegree n m r)).asModule :=
    Representation.instModuleMonoidAlgebraAsModule _
  letI := normalizedRepresentation_irreducible (componentDegree n m r)
  have e : (normalizedRepresentation (componentDegree n m r)).asModule ≃ₗ[ℂ[SU2]]
      componentImage n m r :=
    LinearEquiv.ofInjective (componentModuleMap n m r) (componentModuleMap_injective n m r)
  exact (e.isSimpleModule_iff).mp inferInstance

/-- The image dimension is earned from the actual injection. -/
theorem componentImage_finrank (n m : ℕ) (r : Component n m) :
    Module.finrank ℂ (componentImage n m r) = componentDegree n m r + 1 := by
  calc
    _ = Module.finrank ℂ (normalizedRepresentation (componentDegree n m r)).asModule :=
      ((LinearEquiv.ofInjective (componentModuleMap n m r)
        (componentModuleMap_injective n m r)).restrictScalars ℂ).finrank_eq.symm
    _ = Module.finrank ℂ (Vec (componentDegree n m r)) :=
      (normalizedRepresentation (componentDegree n m r)).asModuleEquiv.finrank_eq
    _ = _ := by simp [Vec]

/-- Distinct images cannot be equivalent as actual native group-algebra modules. -/
theorem componentImage_not_equiv (n m : ℕ) (r s : Component n m) (hrs : r ≠ s) :
    IsEmpty (componentImage n m r ≃ₗ[ℂ[SU2]] componentImage n m s) := by
  constructor
  intro e
  have h := (e.restrictScalars ℂ).finrank_eq
  rw [componentImage_finrank, componentImage_finrank] at h
  exact hrs (componentDegree_injective n m (Nat.add_right_cancel h))

set_option backward.isDefEq.respectTransparency false in
/-- Independence is against the whole sum of all other images. -/
theorem componentImage_independent (n m : ℕ) : iSupIndep (componentImage n m) := by
  letI : AddCommGroup (tensorRepresentation n m).asModule :=
    inferInstanceAs (AddCommGroup (Target n m))
  letI : Module ℂ[SU2] (tensorRepresentation n m).asModule :=
    Representation.instModuleMonoidAlgebraAsModule _
  rw [iSupIndep_def']
  intro r
  let s : Set (Submodule ℂ[SU2] (tensorRepresentation n m).asModule) :=
    componentImage n m '' {j | j ≠ r}
  letI : ∀ N : s, IsSimpleModule ℂ[SU2] N := fun N => by
    obtain ⟨j, hj, h⟩ := N.property
    rw [← h]
    infer_instance
  change Disjoint (componentImage n m r) (sSup s)
  rw [disjoint_iff]
  by_contra h
  have ha : IsAtom (componentImage n m r) :=
    (isSimpleModule_iff_isAtom (R := ℂ[SU2]) (m := componentImage n m r)).mp
      (componentImage_simple n m r)
  have he : componentImage n m r ⊓ sSup s = componentImage n m r :=
    (ha.le_iff_eq h).mp inf_le_left
  have hle : componentImage n m r ≤ sSup s := by rw [← he]; exact inf_le_right
  obtain ⟨N, hN, ⟨e⟩⟩ := Submodule.linearEquiv_of_le_sSup (R := ℂ[SU2]) (componentImage n m r) s hle
  obtain ⟨j, hj, rfl⟩ := hN
  exact (componentImage_not_equiv n m r j (Ne.symm hj)).false e

abbrev Components (n m : ℕ) := ⨁ r : Component n m, Vec (componentDegree n m r)

/-- The actual finite sum of the constructed component maps. -/
def sumMap (n m : ℕ) : Components n m →ₗ[ℂ] Target n m :=
  DirectSum.toModule ℂ (Component n m) (Target n m) (componentInjection n m)

@[simp] theorem sumMap_lof (n m : ℕ) (r : Component n m)
    (v : Vec (componentDegree n m r)) :
    sumMap n m (DirectSum.lof ℂ (Component n m) (fun r => Vec (componentDegree n m r)) r v) =
      componentInjection n m r v := DirectSum.toModule_lof _ _ _


/-- The universal sum map has the actual finite component-sum formula. -/
theorem sumMap_apply (n m : ℕ) (v : Components n m) :
    sumMap n m v = ∑ r, componentInjection n m r (v r) := by
  calc
    _ = sumMap n m (∑ r, DirectSum.of (fun r => Vec (componentDegree n m r)) r (v r)) :=
      congrArg (sumMap n m) (DirectSum.sum_univ_of v).symm
    _ = _ := by
      rw [map_sum]
      apply Finset.sum_congr rfl
      intro r _
      exact sumMap_lof n m r (v r)

set_option backward.isDefEq.respectTransparency false in
/-- Whole-sum independence makes this specific component sum injective. -/
theorem sumMap_injective (n m : ℕ) : Function.Injective (sumMap n m) := by
  rw [← LinearMap.ker_eq_bot, LinearMap.ker_eq_bot']
  intro v hv
  have hz : (∑ r, componentModuleMap n m r
      ((normalizedRepresentation (componentDegree n m r)).asModuleEquiv.symm (v r))) = 0 := by
    change (∑ r, componentInjection n m r (v r)) = 0
    rw [← sumMap_apply]
    exact hv
  have h := (iSupIndep_iff_finsetSum_eq_zero_imp_eq_zero (componentImage n m)).mp
    (componentImage_independent n m) Finset.univ
    (fun r => componentModuleMap n m r
      ((normalizedRepresentation (componentDegree n m r)).asModuleEquiv.symm (v r)))
    (fun r _ => ⟨_, rfl⟩) hz
  apply DFinsupp.ext
  intro r
  apply componentInjection_injective n m r
  simpa using! h r (Finset.mem_univ r)

/-- The actual sum of component dimensions is computed before using it. -/
theorem component_dimension_sum (n m : ℕ) :
    (∑ r : Component n m, (componentDegree n m r + 1)) = (n + 1) * (m + 1) := by
  induction n generalizing m with
  | zero =>
    change (∑ r : Fin (min 0 m + 1), (0 + m - 2 * (r : ℕ) + 1)) = _
    rw [Nat.zero_min]
    simp
  | succ n ih =>
    cases m with
    | zero =>
      change (∑ r : Fin (min (n + 1) 0 + 1), (n + 1 + 0 - 2 * (r : ℕ) + 1)) = _
      rw [Nat.min_zero]
      simp
    | succ m =>
      have hmin : min (n + 1) (m + 1) = min n m + 1 := by omega
      change (∑ r : Fin (min (n + 1) (m + 1) + 1),
        (n + 1 + (m + 1) - 2 * (r : ℕ) + 1)) = _
      rw [hmin]
      rw [Fin.sum_univ_succ]
      have hs : (∑ r : Fin (min n m + 1), (n + 1 + (m + 1) - 2 * (r.succ : ℕ) + 1)) =
          ∑ r : Component n m, (componentDegree n m r + 1) := by
        apply Finset.sum_congr rfl
        intro r _
        simp only [Fin.val_succ, componentDegree, degree]
        omega
      rw [hs, ih]
      simp only [Fin.val_zero, mul_zero, Nat.sub_zero]
      ring

/-- The source finrank is the earned component sum, not an assumed decomposition. -/
theorem components_finrank (n m : ℕ) :
    Module.finrank ℂ (Components n m) = (n + 1) * (m + 1) := by
  rw [Module.finrank_directSum]
  simp only [Vec, Module.finrank_pi, Fintype.card_fin]
  exact component_dimension_sum n m

/-- The target finrank comes from the actual tensor coordinate equivalence. -/
theorem target_finrank (n m : ℕ) :
    Module.finrank ℂ (Target n m) = (n + 1) * (m + 1) := by
  rw [(entries n m).finrank_eq]
  simp [BiVec, Vec, Module.finrank_pi_fintype, Nat.mul_comm]

/-- Equal actual dimensions now earn surjectivity of the actual sum map. -/
theorem sumMap_bijective (n m : ℕ) : Function.Bijective (sumMap n m) :=
  ⟨sumMap_injective n m,
    (LinearMap.injective_iff_surjective_of_finrank_eq_finrank
      ((components_finrank n m).trans (target_finrank n m).symm)).mp (sumMap_injective n m)⟩

/-- The native componentwise representation on the actual finite direct sum. -/
def sumRepresentation (n m : ℕ) : Representation ℂ SU2 (Components n m) :=
  Representation.directSum (fun r => normalizedRepresentation (componentDegree n m r))

/-- Native equivariance holds before bundling any equivalence. -/
theorem sumMap_equivariant (n m : ℕ) (U : SU2) (v : Components n m) :
    sumMap n m (sumRepresentation n m U v) = tensorRepresentation n m U (sumMap n m v) := by
  rw [sumMap_apply, sumMap_apply, map_sum]
  apply Finset.sum_congr rfl
  intro r _
  exact injection_equivariant n m r (component_le_left n m r) (component_le_right n m r) U _

/-- This actual intertwiner is the finite sum of the reviewed injections. -/
def sumIntertwiner (n m : ℕ) :
    Representation.IntertwiningMap (sumRepresentation n m) (tensorRepresentation n m) :=
  { sumMap n m with
    isIntertwining' U := by
      apply LinearMap.ext
      intro v
      exact sumMap_equivariant n m U v }

/-- The algebraic Clebsch–Gordan equivalence for the actual normalized native actions. -/
def equivariantEquiv (n m : ℕ) :
    Representation.Equiv (sumRepresentation n m) (tensorRepresentation n m) :=
  (sumIntertwiner n m).ofBijective (sumMap_bijective n m)

/-- The bundled equivalence is exactly the constructed finite sum. -/
@[simp] theorem equivariantEquiv_apply (n m : ℕ) (v : Components n m) :
    equivariantEquiv n m v = sumMap n m v := rfl

/-- Every actual tensor has a unique tuple of coupled vectors. -/
theorem existsUnique_decomposition (n m : ℕ) (w : Target n m) :
    ∃! v : Components n m, sumMap n m v = w := by
  obtain ⟨v, hv⟩ := (sumMap_bijective n m).2 w
  exact ⟨v, hv, fun u hu => (sumMap_injective n m) (hu.trans hv.symm)⟩

/-- The inverse reconstructs each actual input tensor. -/
theorem decomposition_reconstructs (n m : ℕ) (w : Target n m) :
    sumMap n m ((equivariantEquiv n m).toLinearEquiv.symm w) = w :=
  (equivariantEquiv n m).toLinearEquiv.apply_symm_apply w

/-- The inverse recovers the original actual component tuple. -/
theorem decomposition_recovers (n m : ℕ) (v : Components n m) :
    (equivariantEquiv n m).toLinearEquiv.symm (sumMap n m v) = v :=
  (equivariantEquiv n m).toLinearEquiv.symm_apply_apply v

/-- The descending determinant label equals the old ascending spin label. -/
theorem componentDegree_label (n m : ℕ) (r : Component n m) :
    componentDegree n m r = (max n m - min n m) + 2 * (min n m - r.val) := by
  have hr := r.isLt
  unfold componentDegree degree
  omega

/-- The old transparent combinatorial labels are exactly the actual source degrees. -/
theorem mem_clebschGordanRange_iff (n m k : ℕ) :
    k ∈ SU2Irreps.clebschGordanRange n m ↔ ∃ r : Component n m, componentDegree n m r = k := by
  constructor
  · intro hk
    obtain ⟨i, hi, rfl⟩ := Finset.mem_image.mp hk
    have hi' := Finset.mem_range.mp hi
    let r : Component n m := ⟨min n m - i, by omega⟩
    refine ⟨r, ?_⟩
    rw [componentDegree_label]
    dsimp [r]
    omega
  · rintro ⟨r, rfl⟩
    apply Finset.mem_image.mpr
    refine ⟨min n m - r.val, Finset.mem_range.mpr (by omega), ?_⟩
    exact (componentDegree_label n m r).symm

/-- Bijection with the actual existing twice-spin label set, not an opaque representation. -/
def componentLabelEquiv (n m : ℕ) :
    Component n m ≃ {k // k ∈ SU2Irreps.clebschGordanRange n m} :=
  Equiv.ofBijective (fun r => ⟨componentDegree n m r,
    (mem_clebschGordanRange_iff n m _).mpr ⟨r, rfl⟩⟩)
    ⟨fun r s h => componentDegree_injective n m (congrArg Subtype.val h), by
      intro k
      obtain ⟨r, hr⟩ := (mem_clebschGordanRange_iff n m k).mp k.property
      exact ⟨r, Subtype.ext hr⟩⟩

/-- The right scalar factor has its exact vector value, including degree zero. -/
theorem right_scalar_control (n : ℕ) (v : Vec n) :
    sumMap n 0 (DirectSum.lof ℂ (Component n 0) (fun r => Vec (componentDegree n 0 r)) 0 v) =
      v ⊗ₜ[ℂ] SU2PolynomialIrreducibility.basisVector 0 0 := by
  rw [sumMap_lof n 0 0 v]
  exact zero_right n v

/-- Normalized left scalar inclusion, with the degree equality made explicit. -/
theorem normalized_zero_left (m : ℕ) (v : Vec (degree 0 m 0)) :
    injection 0 m 0 (Nat.zero_le _) (Nat.zero_le _) v =
      SU2PolynomialIrreducibility.basisVector 0 0 ⊗ₜ[ℂ]
        (fun j : Fin (m + 1) => v ⟨j, by simpa [degree] using j.isLt⟩) := by
  rw [injection_apply]
  apply (tensorNormalization 0 m).injective
  rw [LinearEquiv.apply_symm_apply, raw_zero_left]
  change SU2PolynomialIrreducibility.basisVector 0 0 ⊗ₜ[ℂ] _ =
    normalization 0 (SU2PolynomialIrreducibility.basisVector 0 0) ⊗ₜ[ℂ] _
  rw [normalization_basisVector, scale_zero, one_smul]
  congr 1
  funext j
  change scale (degree 0 m 0) _ * _ = scale m j * _
  congr 1
  simp [degree, scale]

/-- The left scalar factor is the exact scalar-unit tensor inclusion. -/
theorem left_scalar_control (m : ℕ) (v : Vec (componentDegree 0 m 0)) :
    sumMap 0 m (DirectSum.lof ℂ (Component 0 m) (fun r => Vec (componentDegree 0 m r)) 0 v) =
      SU2PolynomialIrreducibility.basisVector 0 0 ⊗ₜ[ℂ]
        (fun j : Fin (m + 1) => v ⟨j, by simpa [componentDegree, degree] using j.isLt⟩) := by
  rw [sumMap_lof]
  exact normalized_zero_left m v

/-- The fundamental singlet is the previously earned ordered alternating tensor. -/
theorem fundamental_singlet (i j : Fin 2) :
    entries 1 1 (sumMap 1 1 (DirectSum.lof ℂ (Component 1 1)
      (fun r => Vec (componentDegree 1 1 r)) 1
      (SU2PolynomialIrreducibility.basisVector 0 0))) j i =
      if i = 0 ∧ j = 1 then 1 else if i = 1 ∧ j = 0 then -1 else 0 := by
  rw [sumMap_lof 1 1 1 (SU2PolynomialIrreducibility.basisVector 0 0)]
  exact singlet_entries i j

/-- Every ordered fundamental triplet coordinate is retained by this actual sum map. -/
theorem fundamental_triplet (k : Fin 3) (i j : Fin 2) :
    entries 1 1 (sumMap 1 1 (DirectSum.lof ℂ (Component 1 1)
      (fun r => Vec (componentDegree 1 1 r)) 0
      (SU2PolynomialIrreducibility.basisVector 2 k))) j i =
      if k = 0 then (if i = 0 ∧ j = 0 then 2 else 0)
      else if k = 1 then (if i ≠ j then sqrtTwo else 0)
      else (if i = 1 ∧ j = 1 then 2 else 0) := by
  rw [sumMap_lof 1 1 0 (SU2PolynomialIrreducibility.basisVector 2 k)]
  exact triplet_entries k i j

/-- The zero-degree product is a nonzero actual tensor. -/
theorem zero_product_nonzero :
    sumMap 0 0 (DirectSum.lof ℂ (Component 0 0)
      (fun r => Vec (componentDegree 0 0 r)) 0
      (SU2PolynomialIrreducibility.basisVector 0 0)) ≠ 0 := by
  rw [sumMap_lof 0 0 0 (SU2PolynomialIrreducibility.basisVector 0 0)]
  exact zero_component_nonzero

/-- The actual singlet norm remains two, so this sum map asserts no isometry. -/
theorem fundamental_singlet_norm :
    tensorCoefficientNormSq 1 1 (sumMap 1 1 (DirectSum.lof ℂ (Component 1 1)
      (fun r => Vec (componentDegree 1 1 r)) 1
      (SU2PolynomialIrreducibility.basisVector 0 0))) = 2 := by
  rw [sumMap_lof 1 1 1 (SU2PolynomialIrreducibility.basisVector 0 0)]
  exact singlet_norm_control

/-- The highest triplet norm remains four before any further normalization. -/
theorem fundamental_triplet_norm :
    tensorCoefficientNormSq 1 1 (sumMap 1 1 (DirectSum.lof ℂ (Component 1 1)
      (fun r => Vec (componentDegree 1 1 r)) 0
      (SU2PolynomialIrreducibility.basisVector 2 0))) = 4 := by
  rw [sumMap_lof 1 1 0 (SU2PolynomialIrreducibility.basisVector 2 0)]
  exact triplet_norm_control

/-- No nonzero vector in one actual summand lies in any other component image. -/
theorem component_not_mem_other_range (n m : ℕ) (r s : Component n m) (hrs : r ≠ s)
    (v : Vec (componentDegree n m s)) (hv : v ≠ 0) :
    componentInjection n m s v ∉ LinearMap.range (componentInjection n m r) := by
  rintro ⟨u, hu⟩
  have he : DirectSum.lof ℂ (Component n m) (fun i => Vec (componentDegree n m i)) r u =
      DirectSum.lof ℂ (Component n m) (fun i => Vec (componentDegree n m i)) s v := by
    apply sumMap_injective n m
    simpa only [sumMap_lof] using hu
  have h := congrArg (fun x : Components n m => x s) he
  simp only [DirectSum.lof_eq_of, DirectSum.of_eq_of_ne _ _ _ (Ne.symm hrs),
    DirectSum.of_eq_same] at h
  exact hv h.symm

/-- Omitting the singlet misses this explicit nonzero alternating tensor. -/
theorem singlet_not_in_triplet :
    componentInjection 1 1 1 (SU2PolynomialIrreducibility.basisVector 0 0) ∉
      LinearMap.range (componentInjection 1 1 0) :=
  component_not_mem_other_range 1 1 0 1 (by decide) _
    (SU2PolynomialIrreducibility.basisVector_ne_zero 0 0)

/-- The actual triplet alone is a proper subspace of the four-dimensional target. -/
theorem triplet_range_proper : LinearMap.range (componentInjection 1 1 0) < ⊤ := by
  apply lt_top_iff_ne_top.mpr
  intro h
  apply singlet_not_in_triplet
  rw [h]
  trivial

#check equivariantEquiv
#check componentLabelEquiv
assert_pure_kernel Component
assert_pure_kernel Target
assert_pure_kernel componentDegree
assert_pure_kernel component_le_left
assert_pure_kernel component_le_right
assert_pure_kernel componentDegree_injective
assert_pure_kernel tensorRepresentation
assert_pure_kernel componentInjection
assert_pure_kernel componentIntertwiner
assert_pure_kernel componentInjection_injective
assert_pure_kernel componentModuleMap
assert_pure_kernel componentModuleMap_injective
assert_pure_kernel componentImage
assert_pure_kernel componentImage_simple
assert_pure_kernel componentImage_finrank
assert_pure_kernel componentImage_not_equiv
assert_pure_kernel componentImage_independent
assert_pure_kernel Components
assert_pure_kernel sumMap
assert_pure_kernel sumMap_lof
assert_pure_kernel sumMap_apply
assert_pure_kernel sumMap_injective
assert_pure_kernel component_dimension_sum
assert_pure_kernel components_finrank
assert_pure_kernel target_finrank
assert_pure_kernel sumMap_bijective
assert_pure_kernel sumRepresentation
assert_pure_kernel sumMap_equivariant
assert_pure_kernel sumIntertwiner
assert_pure_kernel equivariantEquiv
assert_pure_kernel equivariantEquiv_apply
assert_pure_kernel existsUnique_decomposition
assert_pure_kernel decomposition_reconstructs
assert_pure_kernel decomposition_recovers
assert_pure_kernel componentDegree_label
assert_pure_kernel mem_clebschGordanRange_iff
assert_pure_kernel componentLabelEquiv
assert_pure_kernel right_scalar_control
assert_pure_kernel normalized_zero_left
assert_pure_kernel left_scalar_control
assert_pure_kernel fundamental_singlet
assert_pure_kernel fundamental_triplet
assert_pure_kernel zero_product_nonzero
assert_pure_kernel fundamental_singlet_norm
assert_pure_kernel fundamental_triplet_norm
assert_pure_kernel component_not_mem_other_range
assert_pure_kernel singlet_not_in_triplet
assert_pure_kernel triplet_range_proper
#print axioms PhysProof.SU2PolynomialClebschGordan.componentImage_independent
#print axioms PhysProof.SU2PolynomialClebschGordan.component_dimension_sum
#print axioms PhysProof.SU2PolynomialClebschGordan.sumMap_bijective
#print axioms PhysProof.SU2PolynomialClebschGordan.equivariantEquiv
#print axioms PhysProof.SU2PolynomialClebschGordan.existsUnique_decomposition
#print axioms PhysProof.SU2PolynomialClebschGordan.componentLabelEquiv
#print axioms PhysProof.SU2PolynomialClebschGordan.left_scalar_control
#print axioms PhysProof.SU2PolynomialClebschGordan.fundamental_triplet
#print axioms PhysProof.SU2PolynomialClebschGordan.singlet_not_in_triplet
#print axioms PhysProof.SU2PolynomialClebschGordan.triplet_range_proper
end PhysProof.SU2PolynomialClebschGordan
