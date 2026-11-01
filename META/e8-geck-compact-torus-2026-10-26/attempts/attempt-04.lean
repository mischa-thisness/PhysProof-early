import PhysProof.Algebra.LieGroup.E8GeckCompactCartan
import Mathlib.Topology.Instances.AddCircle.Defs
import Mathlib.Algebra.BigOperators.Pi

/-!
# An actual eight-circle subgroup of the compact E8 automorphism group

Whole-algebra determination by the compact simple-root planes is proved before
using their rotations to establish periods. The integral period lattice and
faithful continuous circle quotient are construction targets, not assumptions.
-/

noncomputable section
namespace PhysProof.E8GeckCompactTorus
open E8RootSystem E8SimpleBase E8GeckConstruction E8GeckRealStructure
open E8GeckCompactDual E8GeckCompactAutomorphism E8GeckCompactDerivation
open E8GeckCompactExponential E8GeckCompactComplexification E8GeckCompactCartan
open TensorProduct
open scoped TensorProduct Topology

-- The named tensor Lie instances reduce to Mathlib's scalar-extension instances.
set_option backward.isDefEq.respectTransparency false in
/-- Extend an actual compact Lie endomorphism complex-linearly. -/
def complexHom (f : Compact →ₗ⁅ℝ⁆ Compact) : CompactComplex →ₗ⁅ℂ⁆ CompactComplex where
  __ := f.toLinearMap.baseChange ℂ
  map_lie' {x y} := by
    change f.toLinearMap.baseChange ℂ ⁅x,y⁆ =
      ⁅f.toLinearMap.baseChange ℂ x, f.toLinearMap.baseChange ℂ y⁆
    induction x using TensorProduct.induction_on with
    | zero => simp only [zero_lie, map_zero]
    | tmul z x =>
      induction y using TensorProduct.induction_on with
      | zero => simp only [lie_zero, map_zero]
      | tmul w y =>
        change (z*w) ⊗ₜ[ℝ] f ⁅x,y⁆ = (z*w) ⊗ₜ[ℝ] ⁅f x,f y⁆
        rw [f.map_lie]
      | add y v hy hv => simp only [lie_add, map_add, hy, hv]
    | add x v hx hv => simp only [add_lie, map_add, hx, hv]

@[simp] theorem complexHom_tmul (f : Compact →ₗ⁅ℝ⁆ Compact) (z : ℂ) (x : Compact) :
    complexHom f (z ⊗ₜ[ℝ] x) = z ⊗ₜ[ℝ] f x := rfl

/-- Conjugate through the earned complex Lie equivalence, not a real linear equivalence. -/
def splitEnd (f : Compact →ₗ⁅ℝ⁆ Compact) : SplitComplex →ₗ⁅ℂ⁆ SplitComplex :=
  lieEquivalence.toLieHom.comp ((complexHom f).comp lieEquivalence.symm.toLieHom)

theorem splitEnd_forward (f : Compact →ₗ⁅ℝ⁆ Compact) (x : CompactComplex) :
    splitEnd f (lieEquivalence x) = lieEquivalence (complexHom f x) := by
  change lieEquivalence (complexHom f (lieEquivalence.symm (lieEquivalence x))) = _
  rw [lieEquivalence.symm_apply_apply]

theorem symmetric_generator_image (z : ℂ) (i : base.support) :
    lieEquivalence (z ⊗ₜ[ℝ] compactSymmetricGenerator i) =
      (Complex.I*z) ⊗ₜ[ℝ] (generators.e i + generators.f i) := by
  change forward _ = _
  simp only [compactSymmetricGenerator, forward_element, tmul_zero, zero_add]

-- Unfold the named scalar-extension instances when matching Lie-hom coercions.
set_option backward.isDefEq.respectTransparency false in
/-- Fixing the two actual real axes fixes each split Chevalley generator after complexification. -/
theorem splitEnd_fixes_generators (f : Compact →ₗ⁅ℝ⁆ Compact)
    (hX : ∀ i, f (compactSkewGenerator i) = compactSkewGenerator i)
    (hY : ∀ i, f (compactSymmetricGenerator i) = compactSymmetricGenerator i)
    (i : base.support) :
    splitEnd f ((1 : ℂ) ⊗ₜ[ℝ] generators.e i) = (1 : ℂ) ⊗ₜ[ℝ] generators.e i ∧
    splitEnd f ((1 : ℂ) ⊗ₜ[ℝ] generators.f i) = (1 : ℂ) ⊗ₜ[ℝ] generators.f i := by
  have hm := splitEnd_forward f ((1 : ℂ) ⊗ₜ[ℝ] compactSkewGenerator i)
  rw [complexHom_tmul, hX, skew_generator_control] at hm
  rw [tmul_sub, (splitEnd f).toLinearMap.map_sub] at hm
  have hp := splitEnd_forward f ((-Complex.I) ⊗ₜ[ℝ] compactSymmetricGenerator i)
  rw [complexHom_tmul, hY, symmetric_generator_image] at hp
  simp only [mul_neg, Complex.I_mul_I, neg_neg, tmul_add, (splitEnd f).toLinearMap.map_add] at hp
  have he2 : (2 : ℂ) • splitEnd f ((1 : ℂ) ⊗ₜ[ℝ] generators.e i) =
      (2 : ℂ) • ((1 : ℂ) ⊗ₜ[ℝ] generators.e i) := by
    calc
      _ = (splitEnd f ((1 : ℂ) ⊗ₜ[ℝ] generators.e i) -
          splitEnd f ((1 : ℂ) ⊗ₜ[ℝ] generators.f i)) +
          (splitEnd f ((1 : ℂ) ⊗ₜ[ℝ] generators.e i) +
          splitEnd f ((1 : ℂ) ⊗ₜ[ℝ] generators.f i)) := by module
      _ = (((1 : ℂ) ⊗ₜ[ℝ] generators.e i) - ((1 : ℂ) ⊗ₜ[ℝ] generators.f i)) +
          (((1 : ℂ) ⊗ₜ[ℝ] generators.e i) + ((1 : ℂ) ⊗ₜ[ℝ] generators.f i)) := by
        rw [hm, hp]
      _ = _ := by module
  have he : splitEnd f ((1 : ℂ) ⊗ₜ[ℝ] generators.e i) =
      (1 : ℂ) ⊗ₜ[ℝ] generators.e i := by
    apply sub_eq_zero.mp
    have hz : (2 : ℂ) • (splitEnd f ((1 : ℂ) ⊗ₜ[ℝ] generators.e i) -
        ((1 : ℂ) ⊗ₜ[ℝ] generators.e i)) = 0 := by rw [smul_sub, he2, sub_self]
    exact (smul_eq_zero.mp hz).resolve_left (by norm_num)
  refine ⟨he, ?_⟩
  rw [he] at hm
  have hh := congrArg (fun v => ((1 : ℂ) ⊗ₜ[ℝ] generators.e i) - v) hm
  simpa only [sub_sub_cancel] using hh

-- Match the named tensor bracket with the underlying scalar-extension bracket.
set_option backward.isDefEq.respectTransparency false in
/-- The actual split-generator theorem extends this equality to every real split vector. -/
theorem splitEnd_fixes_real (f : Compact →ₗ⁅ℝ⁆ Compact)
    (hX : ∀ i, f (compactSkewGenerator i) = compactSkewGenerator i)
    (hY : ∀ i, f (compactSymmetricGenerator i) = compactSymmetricGenerator i)
    (x : Algebra) : splitEnd f ((1 : ℂ) ⊗ₜ[ℝ] x) = (1 : ℂ) ⊗ₜ[ℝ] x := by
  have hx : x ∈ LieSubalgebra.lieSpan ℝ Algebra
      (Set.range generators.e ∪ Set.range generators.f) := by
    rw [generators.span_ef]
    trivial
  induction hx using LieSubalgebra.lieSpan_induction with
  | mem x hx =>
    rcases hx with ⟨i,rfl⟩ | ⟨i,rfl⟩
    · exact (splitEnd_fixes_generators f hX hY i).1
    · exact (splitEnd_fixes_generators f hX hY i).2
  | zero =>
    simp only [tmul_zero]
    exact (splitEnd f).toLinearMap.map_zero
  | add x y _ _ hx hy => simp only [tmul_add, map_add, hx, hy]
  | smul r x _ hx =>
    rw [tmul_smul]
    change (splitEnd f).toLinearMap.restrictScalars ℝ (r • ((1 : ℂ) ⊗ₜ[ℝ] x)) = _
    rw [map_smul]
    change r • splitEnd f ((1 : ℂ) ⊗ₜ[ℝ] x) = _
    rw [hx]
  | lie x y _ _ hx hy =>
    have ht : ((1 : ℂ) ⊗ₜ[ℝ] ⁅x,y⁆) =
        ⁅(1 : ℂ) ⊗ₜ[ℝ] x,(1 : ℂ) ⊗ₜ[ℝ] y⁆ := by
      rw [LieAlgebra.ExtendScalars.bracket_tmul, one_mul]
    rw [ht, (splitEnd f).map_lie, hx, hy]

/-- The compact simple-root axes determine an actual endomorphism on the entire algebra. -/
theorem determined_by_simple_planes (f : Compact →ₗ⁅ℝ⁆ Compact)
    (hX : ∀ i, f (compactSkewGenerator i) = compactSkewGenerator i)
    (hY : ∀ i, f (compactSymmetricGenerator i) = compactSymmetricGenerator i) :
    ∀ x, f x = x := by
  have hall (z : SplitComplex) : splitEnd f z = z := by
    induction z using TensorProduct.induction_on with
    | zero => exact (splitEnd f).toLinearMap.map_zero
    | tmul z x =>
      have ht : z ⊗ₜ[ℝ] x = z • ((1 : ℂ) ⊗ₜ[ℝ] x) := by
        rw [smul_tmul', smul_eq_mul, mul_one]
      rw [ht, map_smul, splitEnd_fixes_real f hX hY]
    | add z w hz hw => rw [map_add, hz, hw]
  intro x
  have h := hall (lieEquivalence ((1 : ℂ) ⊗ₜ[ℝ] x))
  rw [splitEnd_forward, complexHom_tmul] at h
  have ht := lieEquivalence.injective h
  have hz : ((1 : ℂ) ⊗ₜ[ℝ] (f x-x)) = 0 := by rw [tmul_sub, ht, sub_self]
  exact sub_eq_zero.mp ((Module.FaithfullyFlat.one_tmul_eq_zero_iff ℝ Compact _).mp hz)


/-- Actual action transported only between the two named copies of the compact algebra. -/
def compactAction (g : IdentityAut) : Compact ≃ₗ⁅ℝ⁆ Compact :=
  toCompact.symm.trans ((lieEquiv g.val).trans toCompact)

@[simp] theorem compactAction_one (x : Compact) : compactAction 1 x = x :=
  toCompact.apply_symm_apply x

theorem compactAction_mul (g h : IdentityAut) (x : Compact) :
    compactAction (g*h) x = compactAction g (compactAction h x) := by
  change toCompact (g.val.val.val (h.val.val.val (toCompact.symm x))) =
    toCompact (g.val.val.val (toCompact.symm
      (toCompact (h.val.val.val (toCompact.symm x)))))
  rw [toCompact.symm_apply_apply]

theorem compactAction_faithful (g h : IdentityAut)
    (he : ∀ x, compactAction g x = compactAction h x) : g = h := by
  apply Subtype.ext
  apply Subtype.ext
  apply Units.ext
  ext x
  have hh := he (toCompact x)
  change toCompact (g.val.val.val (toCompact.symm (toCompact x))) =
    toCompact (h.val.val.val (toCompact.symm (toCompact x))) at hh
  rw [toCompact.symm_apply_apply] at hh
  exact toCompact.injective hh

/-- The coordinate basis is the actual simple-coroot basis, with its fixed ordering. -/
theorem coordinates_single (i : Fin 8) (t : ℝ) :
    coordinates (Pi.single i t) = t • generators.h' (baseIndex i) := by
  have hu : coordinates (Pi.single i 1) = generators.h' (baseIndex i) := by
    change splitBasis.equivFun.symm (Pi.single i 1) = _
    rw [Basis.equivFun_symm_single]
    apply Subtype.ext
    simp only [splitBasis, Module.Basis.reindex_apply, Module.Basis.map_apply,
      LinearEquiv.ofEq_symm, LinearEquiv.ofEq_apply, Module.Basis.coe_span_apply]
    rfl
  have hs : Pi.single i t = t • (Pi.single i 1 : Fin 8 → ℝ) := by
    ext j
    by_cases h : j = i
    · subst j; simp
    · simp [h]
  rw [hs, map_smul, hu]

/-- The coordinate exponential agrees with the already proved actual coroot curve. -/
theorem compactAction_single (i : Fin 8) (t : ℝ) (x : Compact) :
    compactAction (cartanExp (Pi.single i t)) x =
      cartanAction (generators.h' (baseIndex i)) t x := by
  change toCompact ((cartanExp (Pi.single i t)).val.val.val (toCompact.symm x)) = _
  rw [cartanExp_operator]
  change toCompact (NormedSpace.exp (adjointOperator
    (toCompact.symm (embedding (coordinates (Pi.single i t))))) (toCompact.symm x)) = _
  rw [coordinates_single, map_smul, map_smul, map_smul]
  change _ = toCompact (expOperator
    (innerEquiv (toCompact.symm (embedding (generators.h' (baseIndex i))))) t
      (toCompact.symm x))
  rw [expOperator, continuousOperator_inner]


/-- The actual angle on a simple root plane in simple-coroot coordinates. -/
def angle (a : Fin 8 → ℝ) (j : base.support) : ℝ :=
  ∑ i, (generators.A j (baseIndex i) : ℝ) * a i

theorem angle_add (a b : Fin 8 → ℝ) (j : base.support) :
    angle (a+b) j = angle a j + angle b j := by
  simp only [angle, Pi.add_apply, mul_add, Finset.sum_add_distrib]

theorem angle_single (i : Fin 8) (t : ℝ) (j : base.support) :
    angle (Pi.single i t) j = (generators.A j (baseIndex i) : ℝ)*t := by
  classical
  simp [angle, Pi.single_apply]

/-- Both axes, with their orientation, are included in a plane rotation certificate. -/
def Rotates (g : IdentityAut) (j : base.support) (t : ℝ) : Prop :=
  compactAction g (compactSkewGenerator j) =
    Real.cos t • compactSkewGenerator j + Real.sin t • compactSymmetricGenerator j ∧
  compactAction g (compactSymmetricGenerator j) =
    Real.cos t • compactSymmetricGenerator j - Real.sin t • compactSkewGenerator j

theorem rotates_mul {g h : IdentityAut} {j : base.support} {s t : ℝ}
    (hg : Rotates g j s) (hh : Rotates h j t) : Rotates (g*h) j (s+t) := by
  constructor
  · rw [compactAction_mul, hh.1, map_add, map_smul, map_smul, hg.1, hg.2,
      Real.cos_add, Real.sin_add]
    module
  · rw [compactAction_mul, hh.2, map_sub, map_smul, map_smul, hg.1, hg.2,
      Real.cos_add, Real.sin_add]
    module

/-- Every real coordinate vector has its full action on all eight simple root planes. -/
theorem cartanExp_rotates (a : Fin 8 → ℝ) (j : base.support) :
    Rotates (cartanExp a) j (angle a j) := by
  classical
  induction a using Pi.single_induction with
  | zero => simp [Rotates, cartanExp_zero, angle]
  | add a b ha hb =>
    rw [cartanExp_add, angle_add]
    exact rotates_mul ha hb
  | single i t =>
    rw [angle_single]
    exact ⟨(compactAction_single i t _).trans (rotation_skew _ j t),
      (compactAction_single i t _).trans (rotation_symmetric _ j t)⟩

/-- Equality on an actual root plane forces the cosine coefficient to be one. -/
theorem root_plane_coefficient (j : base.support) (c s : ℝ)
    (h : c • compactSkewGenerator j + s • compactSymmetricGenerator j =
      compactSkewGenerator j) : c = 1 := by
  have hv := congrArg Subtype.val h
  change c • block (generators.e j-generators.f j) 0 +
    s • block 0 (generators.e j+generators.f j) = block (generators.e j-generators.f j) 0 at hv
  rw [← block_smul, ← block_smul, ← block_add] at hv
  simp only [smul_zero, add_zero, zero_add] at hv
  have hk := (block_injective hv).1
  have hn : generators.e j-generators.f j ≠ 0 := by
    intro hz
    apply skew_generator_ne_zero j
    apply Subtype.ext
    change block (generators.e j-generators.f j) 0 = 0
    rw [hz, block_zero]
  have hz : (c-1) • (generators.e j-generators.f j) = 0 := by
    rw [sub_smul, one_smul, hk, sub_self]
  exact sub_eq_zero.mp ((smul_eq_zero.mp hz).resolve_right hn)

#check determined_by_simple_planes
assert_pure_kernel cartanExp_rotates
assert_pure_kernel root_plane_coefficient
assert_pure_kernel compactAction_faithful
assert_pure_kernel coordinates_single
assert_pure_kernel compactAction_single
assert_pure_kernel complexHom
assert_pure_kernel splitEnd_fixes_generators
assert_pure_kernel splitEnd_fixes_real
assert_pure_kernel determined_by_simple_planes
#print axioms determined_by_simple_planes
#print axioms cartanExp_rotates
end PhysProof.E8GeckCompactTorus
