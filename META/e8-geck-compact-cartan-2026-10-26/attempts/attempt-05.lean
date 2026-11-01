import PhysProof.Algebra.LieGroup.E8GeckCompactTangent
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Deriv

/-!
# The actual compact E8 Cartan subalgebra

The imaginary split Cartan is embedded in the actual compact block algebra.
Its dimension and self-centralizer are proved from the earned split Cartan.
The simple-root planes carry actual exponential rotations. No torus, integral
period lattice, maximal group torus or replacement of an old E8 carrier is assumed.
-/

noncomputable section
namespace PhysProof.E8GeckCompactCartan
open E8RootSystem E8SimpleBase E8GeckConstruction E8GeckRealStructure
open E8GeckRootIdentification E8GeckCompactDual E8GeckCompactAutomorphism
open E8GeckCompactDerivation E8GeckCompactExponential
open scoped Topology Manifold

open E8GeckCompactManifold
local instance : _root_.Group Carrier := inferInstanceAs (_root_.Group IdentityAut)
local instance : MetricSpace Model :=
  (inferInstance : NormedAddCommGroup Model).toMetricSpace
local instance : UniformSpace Model :=
  (inferInstance : NormedAddCommGroup Model).toUniformSpace
local instance : TopologicalSpace Model :=
  (inferInstance : NormedAddCommGroup Model).toUniformSpace.toTopologicalSpace
local instance : ContinuousSMul ℝ Model := by
  letI : IsBoundedSMul ℝ Model := NormedSpace.toIsBoundedSMul
  exact IsBoundedSMul.continuousSMul
local instance : CompleteSpace Model := FiniteDimensional.complete ℝ Model
local instance : NormedAlgebra ℚ (Space →L[ℝ] Space) :=
  NormedAlgebra.restrictScalars ℚ ℝ _

/-- Elements of the proved split Cartan commute in the actual split algebra. -/
theorem cartan_commutes (h k : Cartan) : ⁅(h : Algebra), (k : Algebra)⁆ = 0 := by
  exact congrArg Subtype.val (trivial_lie_zero Cartan Cartan h k)

/-- Multiplication by the imaginary unit is a Lie map on this abelian subalgebra. -/
def embedding : Cartan →ₗ⁅ℝ⁆ Compact where
  toFun h := element 0 h skewAlgebra.zero_mem (cartan_dagger_fixed h.property)
  map_add' h k := by
    apply Subtype.ext
    simpa only [zero_add] using block_add 0 h 0 k
  map_smul' t h := by
    apply Subtype.ext
    simpa only [smul_zero] using block_smul t 0 h
  map_lie' {h k} := by
    have hz : ⁅h,k⁆ = 0 := trivial_lie_zero Cartan Cartan h k
    apply Subtype.ext
    change block 0 (↑⁅h,k⁆) = ⁅block 0 h,block 0 k⁆
    rw [hz]
    change block 0 0 = ⁅block 0 h,block 0 k⁆
    rw [block_lie, cartan_commutes]
    simp only [lie_zero, zero_lie, sub_zero, add_zero, block_zero]

theorem embedding_injective : Function.Injective embedding := by
  intro h k he
  exact Subtype.ext (block_injective (congrArg Subtype.val he)).2

/-- This is a subalgebra of the actual compact E8 matrices. -/
def compactCartan : LieSubalgebra ℝ Compact := embedding.range

def rangeEquiv : Cartan ≃ₗ⁅ℝ⁆ compactCartan :=
  LieEquiv.ofInjective embedding embedding_injective

theorem compactCartan_dimension : Module.finrank ℝ compactCartan = 8 :=
  rangeEquiv.toLinearEquiv.finrank_eq.symm.trans cartan_dimension

theorem compactCartan_commutes (x y : compactCartan) : ⁅(x : Compact),(y : Compact)⁆ = 0 := by
  obtain ⟨h,hh⟩ := x.property
  obtain ⟨k,hk⟩ := y.property
  rw [← hh, ← hk]
  change ⁅embedding h,embedding k⁆ = 0
  rw [← embedding.map_lie]
  exact (congrArg embedding (trivial_lie_zero Cartan Cartan h k)).trans (map_zero embedding)

/-- Centralizing the actual split Cartan implies membership, by self-normalization. -/
theorem mem_cartan_of_commutes (x : Algebra) (hx : ∀ h : Cartan, ⁅x,(h : Algebra)⁆ = 0) :
    x ∈ Cartan := by
  rw [← LieSubalgebra.IsCartanSubalgebra.self_normalizing (H := Cartan)]
  apply (Cartan.mem_normalizer_iff' x).mpr
  intro h hh
  rw [← lie_skew, hx ⟨h,hh⟩, neg_zero]
  exact Cartan.zero_mem

/-- The compact Cartan is its own centralizer, inside the actual compact algebra. -/
theorem self_centralizer (x : Compact) :
    (∀ h : Cartan, ⁅x,embedding h⁆ = 0) ↔ x ∈ compactCartan := by
  constructor
  · intro hx
    obtain ⟨k,hk,p,hp,he⟩ := x.property
    have hb (h : Cartan) : block (-⁅p,(h : Algebra)⁆) ⁅k,(h : Algebra)⁆ = 0 := by
      have hh := congrArg Subtype.val (hx h)
      change ⁅x.val,block 0 h⁆ = 0 at hh
      rw [he, block_lie] at hh
      simpa only [lie_zero, zero_sub, add_zero] using hh
    have hkC : k ∈ Cartan := mem_cartan_of_commutes k fun h => (block_eq_zero.mp (hb h)).2
    have hpC : p ∈ Cartan := mem_cartan_of_commutes p fun h =>
      neg_eq_zero.mp (block_eq_zero.mp (hb h)).1
    have hk0 : k = 0 := by
      have hfixed := cartan_dagger_fixed hkC
      have hskew : dagger k = -k := hk
      have htwo : (2 : ℝ) • k = 0 := by
        rw [hfixed] at hskew
        simpa only [two_smul] using eq_neg_iff_add_eq_zero.mp hskew
      exact (smul_eq_zero.mp htwo).resolve_left (by norm_num)
    refine ⟨⟨p,hpC⟩, ?_⟩
    apply Subtype.ext
    change block 0 p = x.val
    rw [he, hk0]
  · rintro ⟨h,rfl⟩ k
    change ⁅embedding h,embedding k⁆ = 0
    rw [← embedding.map_lie]
    exact (congrArg embedding (trivial_lie_zero Cartan Cartan h k)).trans (map_zero embedding)


instance compactCartan_abelian : IsLieAbelian compactCartan :=
  ⟨fun x y => Subtype.ext (compactCartan_commutes x y)⟩

/-- Positive Killing geometry turns normalization into centralization. -/
theorem compactCartan_self_normalizing : compactCartan.normalizer = compactCartan := by
  apply le_antisymm _ compactCartan.le_normalizer
  intro x hx
  apply (self_centralizer x).mp
  intro h
  have hz := (compactCartan.mem_normalizer_iff' x).mp hx (embedding h) ⟨h,rfl⟩
  obtain ⟨k,hk⟩ := hz
  change embedding k = ⁅embedding h,x⁆ at hk
  have hb : ⁅toCompact.symm (embedding h),toCompact.symm x⁆ =
      toCompact.symm (embedding k) := by
    rw [← toCompact.symm.map_lie, ← hk]
  have hc : ⁅toCompact.symm (embedding h),toCompact.symm (embedding k)⁆ = 0 := by
    rw [← toCompact.symm.map_lie, ← embedding.map_lie,
      trivial_lie_zero Cartan Cartan, map_zero, map_zero]
  have hs := adjoint_inner_skew (toCompact.symm (embedding h)) (toCompact.symm x)
    (toCompact.symm (embedding k))
  rw [adjointOperator_apply, adjointOperator_apply, hb, hc, inner_zero_right, neg_zero] at hs
  have hk0 : embedding k = 0 := by
    apply toCompact.symm.injective
    rw [map_zero]
    exact inner_self_eq_zero.mp hs
  rw [← lie_skew, ← hk, hk0, neg_zero]

/-- A genuine Mathlib Cartan subalgebra of the actual compact E8 Lie algebra. -/
instance compactCartan_isCartan : compactCartan.IsCartanSubalgebra where
  nilpotent := inferInstance
  self_normalizing := compactCartan_self_normalizing

/-- The same subalgebra inside the genuine canonical tangent Lie algebra. -/
def tangentEmbedding : Cartan →ₗ⁅ℝ⁆ E8GeckCompactTangent.Tangent :=
  E8GeckCompactTangent.compactEquiv.symm.toLieHom.comp embedding

theorem tangentEmbedding_injective : Function.Injective tangentEmbedding :=
  E8GeckCompactTangent.compactEquiv.symm.injective.comp embedding_injective

/-- The actual simple coroot generator agrees with the block construction. -/
theorem embedding_generator (i : base.support) :
    embedding (generators.h' i) = compactCartanGenerator i := rfl

/-- The other axis of a compact simple-root plane. -/
def compactSymmetricGenerator (i : base.support) : Compact :=
  element 0 (generators.e i + generators.f i) skewAlgebra.zero_mem (generator_controls i).2.1

/-- The first axis rotates toward the imaginary symmetric axis, with the Cartan sign. -/
theorem bracket_skew (i j : base.support) :
    ⁅compactCartanGenerator i,compactSkewGenerator j⁆ =
      (generators.A j i : ℝ) • compactSymmetricGenerator j := by
  apply Subtype.ext
  change ⁅block 0 (generators.h i),block (generators.e j-generators.f j) 0⁆ =
    (generators.A j i : ℝ) • block 0 (generators.e j+generators.f j)
  rw [block_lie, ← block_smul]
  simp only [zero_lie, lie_zero, sub_zero, zero_add, smul_zero, lie_sub,
    generators.lie_h_e, generators.lie_h_f]
  congr 1
  simp only [Int.cast_smul_eq_zsmul, neg_smul, sub_neg_eq_add, smul_add]

/-- The second axis rotates with the opposite sign; this is an actual compact bracket. -/
theorem bracket_symmetric (i j : base.support) :
    ⁅compactCartanGenerator i,compactSymmetricGenerator j⁆ =
      -(generators.A j i : ℝ) • compactSkewGenerator j := by
  apply Subtype.ext
  change ⁅block 0 (generators.h i),block 0 (generators.e j+generators.f j)⁆ =
    -(generators.A j i : ℝ) • block (generators.e j-generators.f j) 0
  rw [block_lie, ← block_smul]
  simp only [zero_lie, lie_zero, zero_sub, add_zero, smul_zero, lie_add,
    generators.lie_h_e, generators.lie_h_f]
  congr 1
  simp only [Int.cast_smul_eq_zsmul, neg_smul, smul_sub]
  abel


/-- The eight simple coroots give concrete coordinates on the actual Cartan. -/
def splitBasis : Module.Basis (Fin 8) ℝ Cartan :=
  ((Module.Basis.span generators.linInd).map
    (LinearEquiv.ofEq _ _ generators.coe_cartan_eq_span).symm).reindex baseEquiv.symm

def coordinates : (Fin 8 → ℝ) ≃ₗ[ℝ] Cartan := splitBasis.equivFun.symm

/-- The compact Cartan in the named Killing norm. -/
def cartanLinear : (Fin 8 → ℝ) →ₗ[ℝ] Space :=
  toCompact.symm.toLinearMap.comp (embedding.toLinearMap.comp coordinates.toLinearMap)

def cartanContinuous : (Fin 8 → ℝ) →L[ℝ] Space := cartanLinear.toContinuousLinearMap

theorem cartanLinear_injective : Function.Injective cartanLinear :=
  toCompact.symm.injective.comp (embedding_injective.comp coordinates.injective)

theorem cartanLinear_commutes (a b : Fin 8 → ℝ) : ⁅cartanLinear a,cartanLinear b⁆ = 0 := by
  apply toCompact.injective
  change toCompact ⁅toCompact.symm (embedding (coordinates a)),
    toCompact.symm (embedding (coordinates b))⁆ = toCompact 0
  rw [toCompact.map_lie, toCompact.apply_symm_apply, toCompact.apply_symm_apply,
    ← embedding.map_lie, trivial_lie_zero Cartan Cartan, map_zero, map_zero]

/-- The actual exponential in the connected automorphism group. -/
def cartanExp (a : Fin 8 → ℝ) : IdentityAut :=
  ⟨expAut (innerEquiv (cartanLinear a)) 1, expAut_mem_identityComponent _ _⟩

@[simp] theorem cartanExp_operator (a : Fin 8 → ℝ) :
    (cartanExp a).val.val.val = NormedSpace.exp (adjointOperator (cartanLinear a)) := by
  change NormedSpace.exp (1 • continuousOperator (innerEquiv (cartanLinear a))) = _
  rw [one_smul, continuousOperator_inner]

theorem cartanExp_add (a b : Fin 8 → ℝ) : cartanExp (a+b) = cartanExp a * cartanExp b := by
  apply Subtype.ext
  apply Subtype.ext
  apply Units.ext
  change (cartanExp (a+b)).val.val.val = (cartanExp a).val.val.val * (cartanExp b).val.val.val
  rw [cartanExp_operator, cartanExp_operator, cartanExp_operator, map_add, map_add]
  apply NormedSpace.exp_add_of_commute
  apply sub_eq_zero.mp
  change ⁅adjointOperator (cartanLinear a),adjointOperator (cartanLinear b)⁆ = 0
  rw [← adjointOperator_lie, cartanLinear_commutes, map_zero]

theorem cartanExp_zero : cartanExp 0 = 1 := by
  apply Subtype.ext
  apply Subtype.ext
  apply Units.ext
  change (cartanExp 0).val.val.val = 1
  rw [cartanExp_operator, map_zero, map_zero, NormedSpace.exp_zero]

theorem continuous_cartanExp : Continuous cartanExp := by
  apply Continuous.subtype_mk
  apply Continuous.subtype_mk
  apply Units.continuous_iff.mpr
  constructor
  · change Continuous (fun a => NormedSpace.exp (1 • continuousOperator
      (innerEquiv (cartanLinear a))))
    simp only [one_smul, continuousOperator_inner]
    exact NormedSpace.exp_continuous.comp
      (adjointOperator.continuous.comp cartanContinuous.continuous)
  · change Continuous (fun a => NormedSpace.exp ((-1 : ℝ) • continuousOperator
      (innerEquiv (cartanLinear a))))
    simp only [continuousOperator_inner]
    exact NormedSpace.exp_continuous.comp
      ((adjointOperator.continuous.comp cartanContinuous.continuous).const_smul (-1))

/-- A faithful eight-dimensional infinitesimal family in the actual operator space. -/
def infinitesimal : (Fin 8 → ℝ) →L[ℝ] Space →L[ℝ] Space :=
  adjointOperator.comp cartanContinuous

theorem infinitesimal_injective : Function.Injective infinitesimal := by
  intro a b hab
  apply cartanLinear_injective
  apply innerEquiv.injective
  ext x
  change innerEquiv (cartanLinear a) x = innerEquiv (cartanLinear b) x
  rw [innerEquiv_apply, innerEquiv_apply]
  exact DFunLike.congr_fun hab x

theorem cartanExp_directional_derivative (a : Fin 8 → ℝ) :
    HasDerivAt (fun t : ℝ => (cartanExp (t • a)).val.val.val) (infinitesimal a) 0 := by
  have he : (fun t : ℝ => (cartanExp (t • a)).val.val.val) =
      expOperator (innerEquiv (cartanLinear a)) := by
    funext t
    rw [cartanExp_operator, map_smul, map_smul]
    rw [expOperator, continuousOperator_inner]
  rw [he]
  exact (expOperator_derivative_zero _).congr_deriv (continuousOperator_inner _)

/-- The additive Cartan parameter group acts through an actual group homomorphism. -/
def cartanHom : Multiplicative (Fin 8 → ℝ) →* IdentityAut where
  toFun a := cartanExp a.toAdd
  map_one' := cartanExp_zero
  map_mul' a b := cartanExp_add a.toAdd b.toAdd

/-- The full Frechet derivative of the faithful operator family at the origin. -/
theorem cartanExp_derivative :
    HasFDerivAt (fun a => (cartanExp a).val.val.val) infinitesimal 0 := by
  have h0 : HasFDerivAt NormedSpace.exp (1 : (Space →L[ℝ] Space) →L[ℝ] _)
      (infinitesimal 0) := by
    simpa only [map_zero] using
      (hasFDerivAt_exp_zero (𝕂 := ℝ) (𝔸 := Space →L[ℝ] Space))
  have h := h0.comp 0 infinitesimal.hasFDerivAt
  have he : (fun a => (cartanExp a).val.val.val) =
      fun a => NormedSpace.exp (infinitesimal a) := funext cartanExp_operator
  rw [he]
  simpa only [map_zero, ContinuousLinearMap.one_comp] using h

theorem infinitesimal_dimension : Module.finrank ℝ infinitesimal.toLinearMap.range = 8 := by
  rw [LinearMap.finrank_range_of_inj infinitesimal_injective]
  simp

private theorem exponential_solution (D : Derivation) (f : ℝ → Space)
    (hf : ∀ t, HasDerivAt f (D (f t)) t) (t : ℝ) :
    expOperator D t (f 0) = f t := by
  have hd (s : ℝ) : HasDerivAt (fun r => expOperator D (-r) (f r)) 0 s := by
    have hn : HasDerivAt (fun r => expOperator D (-r))
        (-(expOperator D (-s) * continuousOperator D)) s := by
      simpa only [expOperator, smul_neg, neg_smul, mul_neg] using
        hasDerivAt_exp_smul_const (-continuousOperator D) s
    convert hn.clm_apply (hf s) using 1
    change (0 : Space) = -(expOperator D (-s) (D (f s))) + expOperator D (-s) (D (f s))
    exact (neg_add_cancel _).symm
  have h := is_const_of_deriv_eq_zero (fun s => (hd s).differentiableAt)
    (fun s => (hd s).deriv) t 0
  simp only [neg_zero, expOperator_zero, ContinuousLinearMap.one_apply] at h
  have he := congrArg (expOperator D t) h
  have hi := DFunLike.congr_fun (expOperator_inverse D t) (f t)
  exact he.symm.trans hi

private theorem exponential_rotation (D : Derivation) (x y : Space) (a : ℝ)
    (hx : D x = a • y) (hy : D y = -a • x) (t : ℝ) :
    expOperator D t x = Real.cos (a*t) • x + Real.sin (a*t) • y := by
  have hf (s : ℝ) : HasDerivAt
      (fun r => Real.cos (a*r) • x + Real.sin (a*r) • y)
      (D (Real.cos (a*s) • x + Real.sin (a*s) • y)) s := by
    have ha := (hasDerivAt_id s).const_mul a
    convert (ha.cos.smul_const x).add (ha.sin.smul_const y) using 1
    rw [map_add, map_smul, map_smul, hx, hy]
    simp only [id_eq, mul_one]
    module
  have h := exponential_solution D _ hf t
  simpa only [mul_zero, Real.cos_zero, Real.sin_zero, one_smul, zero_smul, add_zero] using h

/-- Actual automorphism action, expressed back in the compact block matrices. -/
def cartanAction (h : Cartan) (t : ℝ) (x : Compact) : Compact :=
  toCompact (expOperator (innerEquiv (toCompact.symm (embedding h))) t (toCompact.symm x))

theorem rotation_skew (i j : base.support) (t : ℝ) :
    cartanAction (generators.h' i) t (compactSkewGenerator j) =
      Real.cos ((generators.A j i : ℝ)*t) • compactSkewGenerator j +
      Real.sin ((generators.A j i : ℝ)*t) • compactSymmetricGenerator j := by
  let D := innerEquiv (toCompact.symm (compactCartanGenerator i))
  have hx : D (toCompact.symm (compactSkewGenerator j)) =
      (generators.A j i : ℝ) • toCompact.symm (compactSymmetricGenerator j) := by
    dsimp only [D]
    rw [innerEquiv_apply]
    rw [← toCompact.symm.map_lie, bracket_skew, map_smul]
  have hy : D (toCompact.symm (compactSymmetricGenerator j)) =
      -(generators.A j i : ℝ) • toCompact.symm (compactSkewGenerator j) := by
    dsimp only [D]
    rw [innerEquiv_apply]
    rw [← toCompact.symm.map_lie, bracket_symmetric, map_smul]
  have h := congrArg toCompact (exponential_rotation D _ _ _ hx hy t)
  simpa only [map_add, map_smul, toCompact.apply_symm_apply] using h


theorem rotation_symmetric (i j : base.support) (t : ℝ) :
    cartanAction (generators.h' i) t (compactSymmetricGenerator j) =
      Real.cos ((generators.A j i : ℝ)*t) • compactSymmetricGenerator j -
      Real.sin ((generators.A j i : ℝ)*t) • compactSkewGenerator j := by
  let D := innerEquiv (toCompact.symm (compactCartanGenerator i))
  have hx : D (toCompact.symm (compactSymmetricGenerator j)) =
      (generators.A j i : ℝ) • (-toCompact.symm (compactSkewGenerator j)) := by
    dsimp only [D]
    rw [innerEquiv_apply]
    rw [← toCompact.symm.map_lie, bracket_symmetric, map_smul]
    simp only [neg_smul, smul_neg]
  have hy : D (-toCompact.symm (compactSkewGenerator j)) =
      -(generators.A j i : ℝ) • toCompact.symm (compactSymmetricGenerator j) := by
    dsimp only [D]
    rw [innerEquiv_apply]
    rw [lie_neg, ← toCompact.symm.map_lie, bracket_skew, map_smul, neg_smul]
  have h := congrArg toCompact (exponential_rotation D _ _ _ hx hy t)
  simpa only [map_add, map_smul, map_neg, toCompact.apply_symm_apply, smul_neg,
    sub_eq_add_neg] using h

/-- Every actual Cartan vector is fixed by every Cartan exponential. -/
theorem cartanAction_fixes (h k : Cartan) (t : ℝ) :
    cartanAction h t (embedding k) = embedding k := by
  let D := innerEquiv (toCompact.symm (embedding h))
  let x := toCompact.symm (embedding k)
  have hx : D x = 0 := by
    dsimp only [D, x]
    rw [innerEquiv_apply]
    rw [← toCompact.symm.map_lie, ← embedding.map_lie,
      trivial_lie_zero Cartan Cartan, map_zero, map_zero]
  have hs := exponential_solution D (fun _ => x)
    (fun t => (hasDerivAt_const t x).congr_deriv hx.symm) t
  exact (congrArg toCompact hs).trans (toCompact.apply_symm_apply _)

theorem skew_generator_ne_zero (i : base.support) : compactSkewGenerator i ≠ 0 := by
  intro h
  apply compact_nonzero_bracket i
  rw [h, zero_lie]

/-- A root-plane vector is genuinely outside the self-centralizing Cartan. -/
theorem skew_generator_not_mem (i : base.support) : compactSkewGenerator i ∉ compactCartan := by
  intro h
  exact compact_nonzero_bracket i
    ((self_centralizer _).mpr h (generators.h' i))

/-- The actual diagonal Cartan entry produces a quarter-turn at parameter pi/4. -/
theorem quarter_turn_control :
    cartanAction (generators.h' (baseIndex 0)) (Real.pi/4)
      (compactSkewGenerator (baseIndex 0)) = compactSymmetricGenerator (baseIndex 0) := by
  rw [rotation_skew, actual_cartan_matrix]
  have he : ((CartanMatrix.E₈ 0 0 : ℤ) : ℝ) * (Real.pi/4) = Real.pi/2 := by
    norm_num [CartanMatrix.E₈]
    ring
  rw [he, Real.cos_pi_div_two, Real.sin_pi_div_two, zero_smul, one_smul, zero_add]

/-- An adjacent root plane detects a nontrivial half-period of the coroot curve. -/
theorem adjacent_half_turn_control :
    cartanAction (generators.h' (baseIndex 2)) Real.pi
      (compactSkewGenerator (baseIndex 0)) = -compactSkewGenerator (baseIndex 0) ∧
    cartanAction (generators.h' (baseIndex 2)) Real.pi
      (compactSkewGenerator (baseIndex 0)) ≠ compactSkewGenerator (baseIndex 0) := by
  have h : cartanAction (generators.h' (baseIndex 2)) Real.pi
      (compactSkewGenerator (baseIndex 0)) = -compactSkewGenerator (baseIndex 0) := by
    rw [rotation_skew, actual_cartan_matrix]
    have hA : CartanMatrix.E₈ 0 2 = -1 := rfl
    rw [hA]
    norm_num
  refine ⟨h, ?_⟩
  rw [h]
  intro he
  apply skew_generator_ne_zero (baseIndex 0)
  have hz : (2 : ℝ) • compactSkewGenerator (baseIndex 0) = 0 := by
    simpa only [two_smul] using eq_neg_iff_add_eq_zero.mp he.symm
  exact (smul_eq_zero.mp hz).resolve_left (by norm_num)

/-- A zero Cartan entry fixes the other simple-root plane at every real time. -/
theorem orthogonal_plane_control (t : ℝ) :
    cartanAction (generators.h' (baseIndex 1)) t
      (compactSkewGenerator (baseIndex 0)) = compactSkewGenerator (baseIndex 0) := by
  rw [rotation_skew, actual_cartan_matrix]
  norm_num [CartanMatrix.E₈]

#check embedding
#check compactCartan_isCartan
#check tangentEmbedding
#check cartanHom
#check cartanExp_derivative
#check rotation_skew
#check rotation_symmetric

example : Module.finrank ℝ compactCartan = 8 := compactCartan_dimension
example : Function.Injective infinitesimal := infinitesimal_injective

assert_pure_kernel cartan_commutes
assert_pure_kernel embedding
assert_pure_kernel embedding_injective
assert_pure_kernel compactCartan
assert_pure_kernel rangeEquiv
assert_pure_kernel compactCartan_dimension
assert_pure_kernel compactCartan_commutes
assert_pure_kernel mem_cartan_of_commutes
assert_pure_kernel self_centralizer
assert_pure_kernel compactCartan_abelian
assert_pure_kernel compactCartan_self_normalizing
assert_pure_kernel compactCartan_isCartan
assert_pure_kernel tangentEmbedding
assert_pure_kernel tangentEmbedding_injective
assert_pure_kernel embedding_generator
assert_pure_kernel compactSymmetricGenerator
assert_pure_kernel bracket_skew
assert_pure_kernel bracket_symmetric
assert_pure_kernel splitBasis
assert_pure_kernel coordinates
assert_pure_kernel cartanLinear
assert_pure_kernel cartanContinuous
assert_pure_kernel cartanLinear_injective
assert_pure_kernel cartanLinear_commutes
assert_pure_kernel cartanExp
assert_pure_kernel cartanExp_operator
assert_pure_kernel cartanExp_add
assert_pure_kernel cartanExp_zero
assert_pure_kernel continuous_cartanExp
assert_pure_kernel infinitesimal
assert_pure_kernel infinitesimal_injective
assert_pure_kernel cartanExp_directional_derivative
assert_pure_kernel cartanHom
assert_pure_kernel cartanExp_derivative
assert_pure_kernel infinitesimal_dimension
assert_pure_kernel exponential_solution
assert_pure_kernel exponential_rotation
assert_pure_kernel cartanAction
assert_pure_kernel rotation_skew
assert_pure_kernel rotation_symmetric
assert_pure_kernel cartanAction_fixes
assert_pure_kernel skew_generator_ne_zero
assert_pure_kernel skew_generator_not_mem
assert_pure_kernel quarter_turn_control
assert_pure_kernel adjacent_half_turn_control
assert_pure_kernel orthogonal_plane_control
#print axioms compactCartan_isCartan
#print axioms compactCartan_dimension
#print axioms self_centralizer
#print axioms tangentEmbedding_injective
#print axioms cartanExp_add
#print axioms cartanExp_derivative
#print axioms infinitesimal_dimension
#print axioms rotation_symmetric
#print axioms adjacent_half_turn_control
end PhysProof.E8GeckCompactCartan
