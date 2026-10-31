import PhysProof.Algebra.LieGroup.E8GeckCompactComplexification
import PhysProof.Algebra.LieGroup.E8GeckScalarCentroid
import Mathlib.LinearAlgebra.Projection

/-!
# Simplicity of the actual compact real E8 algebra

The split real scalar centroid controls the complex adjoint endomorphisms by
their real and imaginary parts. The earned complex Lie equivalence transports
the Killing-complement projection of any compact ideal into that centroid.
Idempotence forces the projection to be zero or identity. This argument uses
the actual Lie bracket, rather than transporting simplicity along a real
linear equivalence.
-/

noncomputable section
namespace PhysProof.E8GeckCompactSimplicity
open E8RootSystem E8SimpleBase E8GeckConstruction E8GeckCompactDual
open E8GeckCompactComplexification TensorProduct Submodule
open scoped TensorProduct

local instance : LieRing SplitComplex := splitLieRing
local instance : LieAlgebra ℂ SplitComplex := splitLieAlgebra
local instance : LieRingModule SplitComplex SplitComplex := lieRingSelfModule
local instance : LieModule ℂ SplitComplex SplitComplex := lieAlgebraSelfModule

abbrev ComplexAdjointEnd := SplitComplex →ₗ⁅ℂ, SplitComplex⁆ SplitComplex

/-- Real coefficient extraction on the actual split complexification. -/
def realPart : SplitComplex →ₗ[ℝ] Algebra :=
  (TensorProduct.lid ℝ Algebra).toLinearMap.comp
    (TensorProduct.map Complex.reLm LinearMap.id)

/-- Imaginary coefficient extraction on the actual split complexification. -/
def imagPart : SplitComplex →ₗ[ℝ] Algebra :=
  (TensorProduct.lid ℝ Algebra).toLinearMap.comp
    (TensorProduct.map Complex.imLm LinearMap.id)

@[simp] theorem realPart_tmul (z : ℂ) (x : Algebra) :
    realPart (z ⊗ₜ[ℝ] x) = z.re • x := rfl

@[simp] theorem imagPart_tmul (z : ℂ) (x : Algebra) :
    imagPart (z ⊗ₜ[ℝ] x) = z.im • x := rfl

set_option backward.isDefEq.respectTransparency false in
theorem real_imag_decomposition (u : SplitComplex) :
    (1 : ℂ) ⊗ₜ[ℝ] realPart u + Complex.I ⊗ₜ[ℝ] imagPart u = u := by
  induction u using TensorProduct.induction_on with
  | zero => simp
  | tmul z x =>
    rw [realPart_tmul, imagPart_tmul, ← smul_tmul, ← smul_tmul, ← add_tmul]
    simpa only [Complex.real_smul, mul_one] using
      congrArg (fun c : ℂ => c ⊗ₜ[ℝ] x) (Complex.re_add_im z)
  | add u v hu hv =>
    simp only [map_add, tmul_add]
    rw [add_add_add_comm, hu, hv]

set_option backward.isDefEq.respectTransparency false in
theorem realPart_lie (x : Algebra) (u : SplitComplex) :
    realPart ⁅(1 : ℂ) ⊗ₜ[ℝ] x, u⁆ = ⁅x, realPart u⁆ := by
  induction u using TensorProduct.induction_on with
  | zero => simp
  | tmul z y => simp [LieAlgebra.ExtendScalars.bracket_tmul, lie_smul]
  | add u v hu hv => simp only [lie_add, map_add, hu, hv]

set_option backward.isDefEq.respectTransparency false in
theorem imagPart_lie (x : Algebra) (u : SplitComplex) :
    imagPart ⁅(1 : ℂ) ⊗ₜ[ℝ] x, u⁆ = ⁅x, imagPart u⁆ := by
  induction u using TensorProduct.induction_on with
  | zero => simp
  | tmul z y => simp [LieAlgebra.ExtendScalars.bracket_tmul, lie_smul]
  | add u v hu hv => simp only [lie_add, map_add, hu, hv]

set_option backward.isDefEq.respectTransparency false in
private def realEnd (T : ComplexAdjointEnd) : E8GeckScalarCentroid.AdjointEnd where
  toLinearMap := realPart.comp
    (T.toLinearMap.restrictScalars ℝ |>.comp (TensorProduct.mk ℝ ℂ Algebra 1))
  map_lie' := by
    intro x y
    change realPart (T ((1 : ℂ) ⊗ₜ[ℝ] ⁅x,y⁆)) =
      ⁅x, realPart (T ((1 : ℂ) ⊗ₜ[ℝ] y))⁆
    rw [show (1 : ℂ) ⊗ₜ[ℝ] ⁅x,y⁆ = ⁅(1 : ℂ) ⊗ₜ[ℝ] x, (1 : ℂ) ⊗ₜ[ℝ] y⁆ by
      simp [LieAlgebra.ExtendScalars.bracket_tmul], T.map_lie, realPart_lie]

set_option backward.isDefEq.respectTransparency false in
private def imagEnd (T : ComplexAdjointEnd) : E8GeckScalarCentroid.AdjointEnd where
  toLinearMap := imagPart.comp
    (T.toLinearMap.restrictScalars ℝ |>.comp (TensorProduct.mk ℝ ℂ Algebra 1))
  map_lie' := by
    intro x y
    change imagPart (T ((1 : ℂ) ⊗ₜ[ℝ] ⁅x,y⁆)) =
      ⁅x, imagPart (T ((1 : ℂ) ⊗ₜ[ℝ] y))⁆
    rw [show (1 : ℂ) ⊗ₜ[ℝ] ⁅x,y⁆ = ⁅(1 : ℂ) ⊗ₜ[ℝ] x, (1 : ℂ) ⊗ₜ[ℝ] y⁆ by
      simp [LieAlgebra.ExtendScalars.bracket_tmul], T.map_lie, imagPart_lie]

set_option backward.isDefEq.respectTransparency false in
/-- The actual split complexification also has only scalar adjoint endomorphisms. -/
theorem complex_exists_scalar (T : ComplexAdjointEnd) :
    ∃ z : ℂ, ∀ u : SplitComplex, T u = z • u := by
  obtain ⟨a, ha⟩ := E8GeckScalarCentroid.exists_scalar (realEnd T)
  obtain ⟨b, hb⟩ := E8GeckScalarCentroid.exists_scalar (imagEnd T)
  have hreal (x : Algebra) : realPart (T ((1 : ℂ) ⊗ₜ[ℝ] x)) = a • x :=
    congrArg (fun F : E8GeckScalarCentroid.AdjointEnd => F x) ha
  have himag (x : Algebra) : imagPart (T ((1 : ℂ) ⊗ₜ[ℝ] x)) = b • x :=
    congrArg (fun F : E8GeckScalarCentroid.AdjointEnd => F x) hb
  let z : ℂ := a + b * Complex.I
  have hone (x : Algebra) : T ((1 : ℂ) ⊗ₜ[ℝ] x) = z ⊗ₜ[ℝ] x := by
    rw [← real_imag_decomposition (T ((1 : ℂ) ⊗ₜ[ℝ] x)), hreal, himag,
      ← smul_tmul, ← smul_tmul, ← add_tmul]
    congr 1
    simp [z, Complex.real_smul]
  refine ⟨z, fun u => ?_⟩
  induction u using TensorProduct.induction_on with
  | zero => simp
  | tmul c x =>
    have h := map_smul T c ((1 : ℂ) ⊗ₜ[ℝ] x)
    simpa only [smul_tmul', smul_eq_mul, mul_one, hone, mul_comm] using h
  | add u v hu hv => simp only [map_add, hu, hv, smul_add]

theorem split_root_nonzero :
    (1 : ℂ) ⊗ₜ[ℝ] generators.e (baseIndex 0) ≠ (0 : SplitComplex) := by
  intro h
  exact (generators.sl2 (baseIndex 0)).e_ne_zero
    ((Module.FaithfullyFlat.one_tmul_eq_zero_iff ℝ Algebra (A := ℂ) _).mp h)

theorem complex_idempotent_dichotomy (T : ComplexAdjointEnd)
    (hT : ∀ u, T (T u) = T u) :
    (∀ u, T u = 0) ∨ (∀ u, T u = u) := by
  obtain ⟨z, hz⟩ := complex_exists_scalar T
  have he : (z*z-z) • ((1 : ℂ) ⊗ₜ[ℝ] generators.e (baseIndex 0)) = 0 := by
    rw [sub_smul, mul_smul]
    exact sub_eq_zero.mpr (by simpa only [hz] using
      (hT ((1 : ℂ) ⊗ₜ[ℝ] generators.e (baseIndex 0))))
  have hh : z*z-z = 0 := (smul_eq_zero.mp he).resolve_right split_root_nonzero
  have hf : z*(z-1) = 0 := by calc
    z*(z-1) = z*z-z := by ring
    _ = 0 := hh
  rcases mul_eq_zero.mp hf with h | h
  · left; intro u; simp [hz, h]
  · right; intro u; simp [hz, sub_eq_zero.mp h]

local instance : LieAlgebra.IsKilling ℝ Compact := compact_isKilling

private theorem ideal_complement (I : LieIdeal ℝ Compact) :
    IsCompl I.toSubmodule I.killingCompl.toSubmodule :=
  LieSubmodule.isCompl_toSubmodule.mpr I.isCompl_killingCompl

/-- Projection along the actual Killing complement of a compact ideal. -/
def idealProjection (I : LieIdeal ℝ Compact) : Compact →ₗ⁅ℝ, Compact⁆ Compact where
  toLinearMap := (ideal_complement I).projection
  map_lie' := by
    intro x y
    let h := ideal_complement I
    -- RC2: 4.30 `Submodule.IsCompl.projection` (implicit `{p q}`, Projection.lean:144,150) is now
    -- `Submodule.projection p q hpq` with `p q` explicit (RC2 Projection.lean:38,137, same body
    -- up to the `linearProjOfIsCompl` -> `projectionOnto` rename). Its deprecated alias (:795)
    -- keeps `p q` explicit, so dot notation (Lean Elab/App.lean addLValArg) places `h` as a
    -- named argument and `h.projection y` feeds `y` to `p`; name the successor instead.
    change projection _ _ h ⁅x,y⁆ = ⁅x,projection _ _ h y⁆
    have hp : projection _ _ h ⁅x,projection _ _ h y⁆ = ⁅x,projection _ _ h y⁆ :=
      (h.projection_eq_self_iff _).mpr (I.lie_mem (h.projection_apply_mem y))
    have hq : projection _ _ h ⁅x,projection _ _ h.symm y⁆ = 0 :=
      h.projection_apply_eq_zero_iff.mpr (I.killingCompl.lie_mem
        (h.symm.projection_apply_mem y))
    calc
      projection _ _ h ⁅x,y⁆ =
          projection _ _ h ⁅x,projection _ _ h y + projection _ _ h.symm y⁆ := by
        rw [h.projection_add_projection_eq_self]
      _ = ⁅x,projection _ _ h y⁆ := by rw [lie_add, map_add, hp, hq, add_zero]

theorem idealProjection_idempotent (I : LieIdeal ℝ Compact) (x : Compact) :
    idealProjection I (idealProjection I x) = idealProjection I x :=
  (ideal_complement I).projection_eq_self_iff _ |>.mpr
    ((ideal_complement I).projection_apply_mem x)

local instance : LieRing CompactComplex := compactLieRing
local instance : LieAlgebra ℂ CompactComplex := compactLieAlgebra
local instance : LieRingModule CompactComplex CompactComplex := lieRingSelfModule
local instance : LieModule ℂ CompactComplex CompactComplex := lieAlgebraSelfModule

set_option backward.isDefEq.respectTransparency false in
/-- Base change preserves the actual adjoint-module identity of the projection. -/
def extendedProjection (I : LieIdeal ℝ Compact) :
    CompactComplex →ₗ⁅ℂ, CompactComplex⁆ CompactComplex where
  toLinearMap := (idealProjection I).toLinearMap.baseChange ℂ
  map_lie' := by
    intro u v
    change (idealProjection I).toLinearMap.baseChange ℂ ⁅u,v⁆ =
      ⁅u,(idealProjection I).toLinearMap.baseChange ℂ v⁆
    induction u using TensorProduct.induction_on with
    | zero => simp
    | tmul a x =>
      induction v using TensorProduct.induction_on with
      | zero => simp
      | tmul b y =>
        simp only [LieAlgebra.ExtendScalars.bracket_tmul, LinearMap.baseChange_tmul,
          LieModuleHom.map_lie, LieModuleHom.coe_toLinearMap]
      | add v w hv hw => simp only [lie_add, map_add, hv, hw]
    | add u v hu hv => simp only [add_lie, map_add, hu, hv]

@[simp] theorem extendedProjection_tmul (I : LieIdeal ℝ Compact) (z : ℂ) (x : Compact) :
    extendedProjection I (z ⊗ₜ[ℝ] x) = z ⊗ₜ[ℝ] idealProjection I x := rfl

theorem extendedProjection_idempotent (I : LieIdeal ℝ Compact) (u : CompactComplex) :
    extendedProjection I (extendedProjection I u) = extendedProjection I u := by
  induction u using TensorProduct.induction_on with
  | zero => simp
  | tmul z x => simp only [extendedProjection_tmul, idealProjection_idempotent]
  | add u v hu hv => simp only [map_add, hu, hv]

set_option backward.isDefEq.respectTransparency false in
/-- Transport uses the actual complex Lie equivalence, including its bracket law. -/
def transportedProjection (I : LieIdeal ℝ Compact) : ComplexAdjointEnd where
  toLinearMap := lieEquivalence.toLinearMap.comp
    ((extendedProjection I).toLinearMap.comp lieEquivalence.symm.toLinearMap)
  map_lie' := by
    intro x y
    change lieEquivalence (extendedProjection I (lieEquivalence.symm ⁅x,y⁆)) =
      ⁅x,lieEquivalence (extendedProjection I (lieEquivalence.symm y))⁆
    rw [lieEquivalence.symm.map_lie, LieModuleHom.map_lie, lieEquivalence.map_lie,
      lieEquivalence.apply_symm_apply]

theorem transportedProjection_idempotent (I : LieIdeal ℝ Compact) (u : SplitComplex) :
    transportedProjection I (transportedProjection I u) = transportedProjection I u := by
  change lieEquivalence (extendedProjection I (lieEquivalence.symm
    (lieEquivalence (extendedProjection I (lieEquivalence.symm u))))) =
    lieEquivalence (extendedProjection I (lieEquivalence.symm u))
  rw [lieEquivalence.symm_apply_apply, extendedProjection_idempotent]

set_option backward.isDefEq.respectTransparency false in
/-- Faithful scalar extension brings the scalar idempotent dichotomy back to real ideals. -/
theorem idealProjection_dichotomy (I : LieIdeal ℝ Compact) :
    (∀ x, idealProjection I x = 0) ∨ (∀ x, idealProjection I x = x) := by
  have hinj : Function.Injective (fun x : Compact => (1 : ℂ) ⊗ₜ[ℝ] x) := by
    intro x y h
    change (1 : ℂ) ⊗ₜ[ℝ] x = (1 : ℂ) ⊗ₜ[ℝ] y at h
    have hh : (1 : ℂ) ⊗ₜ[ℝ] (x-y) = 0 := by rw [tmul_sub, h, sub_self]
    exact sub_eq_zero.mp
      ((Module.FaithfullyFlat.one_tmul_eq_zero_iff ℝ Compact (A := ℂ) _).mp hh)
  rcases complex_idempotent_dichotomy (transportedProjection I)
    (transportedProjection_idempotent I) with h | h
  · left; intro x
    have hx := h (lieEquivalence ((1 : ℂ) ⊗ₜ[ℝ] x))
    change lieEquivalence (extendedProjection I
      (lieEquivalence.symm (lieEquivalence ((1 : ℂ) ⊗ₜ[ℝ] x)))) = 0 at hx
    rw [lieEquivalence.symm_apply_apply] at hx
    have hh := lieEquivalence.injective (hx.trans (map_zero lieEquivalence).symm)
    exact hinj (by simpa only [extendedProjection_tmul, tmul_zero] using hh)
  · right; intro x
    have hx := h (lieEquivalence ((1 : ℂ) ⊗ₜ[ℝ] x))
    change lieEquivalence (extendedProjection I
      (lieEquivalence.symm (lieEquivalence ((1 : ℂ) ⊗ₜ[ℝ] x)))) =
      lieEquivalence ((1 : ℂ) ⊗ₜ[ℝ] x) at hx
    rw [lieEquivalence.symm_apply_apply] at hx
    exact hinj (lieEquivalence.injective hx)

/-- Every actual compact real E8 ideal is zero or the entire algebra. -/
theorem ideal_dichotomy (I : LieIdeal ℝ Compact) : I = ⊥ ∨ I = ⊤ := by
  rcases idealProjection_dichotomy I with h | h
  · left
    apply (LieSubmodule.eq_bot_iff I).mpr
    intro x hx
    have hp : idealProjection I x = x :=
      ((ideal_complement I).projection_eq_self_iff x).mpr hx
    exact hp.symm.trans (h x)
  · right
    apply top_unique
    intro x _
    have hx := (ideal_complement I).projection_apply_mem x
    change idealProjection I x ∈ I at hx
    rwa [h x] at hx

/-- Simplicity is earned from the genuine compact bracket and ideal dichotomy. -/
theorem isSimple : LieAlgebra.IsSimple ℝ Compact where
  eq_bot_or_eq_top := ideal_dichotomy
  non_abelian := by
    intro h
    exact compact_nonzero_bracket (baseIndex 0) (h.1 _ _)

/-- Every nonzero actual compact element generates the full Lie ideal. -/
theorem lieSpan_singleton (x : Compact) (hx : x ≠ 0) :
    LieSubmodule.lieSpan ℝ Compact ({x} : Set Compact) = ⊤ := by
  rcases ideal_dichotomy (LieSubmodule.lieSpan ℝ Compact ({x} : Set Compact)) with h | h
  · have hm : x ∈ LieSubmodule.lieSpan ℝ Compact ({x} : Set Compact) :=
      LieSubmodule.subset_lieSpan (Set.mem_singleton x)
    rw [h, LieSubmodule.mem_bot] at hm
    exact False.elim (hx hm)
  · exact h

/-- An actual compact Cartan generator generates the entire compact ideal. -/
theorem cartan_generator_ideal_control :
    LieSubmodule.lieSpan ℝ Compact
      ({compactCartanGenerator (baseIndex 0)} : Set Compact) = ⊤ :=
  lieSpan_singleton _ (compactCartanGenerator_ne_zero _)

theorem nonabelian_control :
    ⁅compactSkewGenerator (baseIndex 0), compactCartanGenerator (baseIndex 0)⁆ ≠ 0 :=
  compact_nonzero_bracket _

theorem zero_projection_control (x : Compact) : idealProjection ⊥ x = 0 := by
  have h := (ideal_complement ⊥).projection_apply_mem x
  exact h

theorem top_projection_control (x : Compact) : idealProjection ⊤ x = x :=
  ((ideal_complement ⊤).projection_eq_self_iff x).mpr (LieSubmodule.mem_top x)

/-- Two genuine compact E8 factors have a proper nonzero ideal. -/
theorem product_ideal_control :
    (LieHom.fst ℝ Compact Compact).ker ≠ ⊥ ∧
      (LieHom.fst ℝ Compact Compact).ker ≠ ⊤ := by
  have hh := compactCartanGenerator_ne_zero (baseIndex 0)
  constructor
  · intro he
    have hm : (0, compactCartanGenerator (baseIndex 0)) ∈
        (LieHom.fst ℝ Compact Compact).ker := by rw [LieHom.mem_ker]; rfl
    rw [he, LieSubmodule.mem_bot] at hm
    exact hh (congrArg Prod.snd hm)
  · intro he
    have hm : (compactCartanGenerator (baseIndex 0), 0) ∈
        (LieHom.fst ℝ Compact Compact).ker := by rw [he]; exact LieSubmodule.mem_top _
    rw [LieHom.mem_ker] at hm
    exact hh hm

theorem product_not_simple : ¬ LieAlgebra.IsSimple ℝ (Compact × Compact) := by
  intro h
  letI := h
  rcases LieAlgebra.IsSimple.eq_bot_or_eq_top (LieHom.fst ℝ Compact Compact).ker with h | h
  · exact product_ideal_control.1 h
  · exact product_ideal_control.2 h

#check isSimple
#check ideal_dichotomy
#check cartan_generator_ideal_control
#check product_not_simple

assert_pure_kernel ComplexAdjointEnd
assert_pure_kernel realPart
assert_pure_kernel imagPart
assert_pure_kernel realPart_tmul
assert_pure_kernel imagPart_tmul
assert_pure_kernel real_imag_decomposition
assert_pure_kernel realPart_lie
assert_pure_kernel imagPart_lie
assert_pure_kernel complex_exists_scalar
assert_pure_kernel split_root_nonzero
assert_pure_kernel complex_idempotent_dichotomy
assert_pure_kernel idealProjection
assert_pure_kernel idealProjection_idempotent
assert_pure_kernel extendedProjection
assert_pure_kernel extendedProjection_tmul
assert_pure_kernel extendedProjection_idempotent
assert_pure_kernel transportedProjection
assert_pure_kernel transportedProjection_idempotent
assert_pure_kernel idealProjection_dichotomy
assert_pure_kernel ideal_dichotomy
assert_pure_kernel isSimple
assert_pure_kernel lieSpan_singleton
assert_pure_kernel cartan_generator_ideal_control
assert_pure_kernel nonabelian_control
assert_pure_kernel zero_projection_control
assert_pure_kernel top_projection_control
assert_pure_kernel product_ideal_control
assert_pure_kernel product_not_simple
assert_pure_kernel realEnd
assert_pure_kernel imagEnd
#print axioms complex_exists_scalar
#print axioms complex_idempotent_dichotomy
#print axioms idealProjection
#print axioms ideal_dichotomy
#print axioms isSimple
#print axioms cartan_generator_ideal_control
#print axioms nonabelian_control
#print axioms product_not_simple
end PhysProof.E8GeckCompactSimplicity
