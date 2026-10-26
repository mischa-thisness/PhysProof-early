import PhysProof.Algebra.LieGroup.E8GeckCompactCartan
import Mathlib.Topology.Instances.AddCircle.Real
import Mathlib.Algebra.BigOperators.Pi

/-!
# An actual eight-circle subgroup of the compact E8 automorphism group

Whole-algebra determination by the compact simple-root planes is proved before
using their rotations to establish periods. The integral period lattice is exactly
(2 pi Z)^8. Its eight-circle quotient is a faithful continuous closed embedding
into the actual connected compact E8 automorphism group.
-/

noncomputable section
namespace PhysProof.E8GeckCompactTorus
open E8RootSystem E8SimpleBase E8GeckConstruction E8GeckRealStructure
open E8GeckCompactDual E8GeckCompactAutomorphism E8GeckCompactDerivation
open E8GeckCompactExponential E8GeckCompactComplexification E8GeckCompactCartan
open TensorProduct
open scoped TensorProduct Topology Matrix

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
  rw [tmul_sub, map_sub] at hm
  have hp := splitEnd_forward f ((-Complex.I) ⊗ₜ[ℝ] compactSymmetricGenerator i)
  rw [complexHom_tmul, hY, symmetric_generator_image] at hp
  simp only [mul_neg, Complex.I_mul_I, neg_neg, tmul_add, map_add] at hp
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
      LinearEquiv.ofEq_symm, LinearEquiv.coe_ofEq_apply, Module.Basis.coe_span_apply]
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


/-- Root angles use the actual integral E8 Cartan matrix. -/
theorem angle_matrix (a : Fin 8 → ℝ) (j : Fin 8) :
    angle a (baseIndex j) = (E8CartanGeometry.cartan *ᵥ a) j := by
  simp only [angle, actual_cartan_matrix, Matrix.mulVec, dotProduct,
    E8CartanGeometry.cartan, Matrix.map_apply]

/-- The integral adjugate really is an inverse, using the proved E8 determinant one. -/
theorem integer_inverse : CartanMatrix.E₈.adjugate * CartanMatrix.E₈ = 1 := by
  rw [Matrix.adjugate_mul, E8CartanGeometry.integer_det, one_smul]

theorem real_inverse :
    (CartanMatrix.E₈.adjugate.map (Int.castRingHom ℝ)) * E8CartanGeometry.cartan = 1 := by
  change (CartanMatrix.E₈.adjugate.map (Int.castRingHom ℝ)) *
    (CartanMatrix.E₈.map (Int.castRingHom ℝ)) = 1
  rw [← Matrix.map_mul, integer_inverse, Matrix.map_one _ (map_zero _) (map_one _)]

/-- The concrete lattice of full turns in the eight simple-coroot coordinates. -/
def PeriodLattice (a : Fin 8 → ℝ) : Prop :=
  ∃ n : Fin 8 → ℤ, ∀ i, a i = (n i : ℝ) * (2 * Real.pi)

/-- Every identity parameter is an integral full turn in every coordinate. -/
theorem period_of_identity (a : Fin 8 → ℝ) (ha : cartanExp a = 1) : PeriodLattice a := by
  have hc (j : Fin 8) : Real.cos (angle a (baseIndex j)) = 1 := by
    have h := (cartanExp_rotates a (baseIndex j)).1
    rw [ha, compactAction_one] at h
    exact root_plane_coefficient _ _ _ h.symm
  choose n hn using fun j => (Real.cos_eq_one_iff _).mp (hc j)
  have he : E8CartanGeometry.cartan *ᵥ a = (2 * Real.pi) • (fun j => (n j : ℝ)) := by
    ext j
    rw [← angle_matrix, ← hn j]
    simp only [Pi.smul_apply, smul_eq_mul, mul_comm]
  refine ⟨CartanMatrix.E₈.adjugate *ᵥ n, ?_⟩
  have hi := congrArg (fun v => CartanMatrix.E₈.adjugate.map (Int.castRingHom ℝ) *ᵥ v) he
  dsimp only at hi
  rw [Matrix.mulVec_mulVec, real_inverse, Matrix.one_mulVec, Matrix.mulVec_smul] at hi
  intro i
  have hv := congrFun hi i
  change a i = (2 * Real.pi) *
    (CartanMatrix.E₈.adjugate.map (Int.castRingHom ℝ) *ᵥ (fun j => (n j : ℝ))) i at hv
  have hc : ((CartanMatrix.E₈.adjugate *ᵥ n) i : ℝ) =
      (CartanMatrix.E₈.adjugate.map (Int.castRingHom ℝ) *ᵥ (fun j => (n j : ℝ))) i :=
    RingHom.map_mulVec (Int.castRingHom ℝ) CartanMatrix.E₈.adjugate n i
  rw [← hc] at hv
  exact hv.trans (mul_comm _ _)

/-- Integral full turns fix the entire algebra, not only the displayed root planes. -/
theorem identity_of_period (a : Fin 8 → ℝ) (ha : PeriodLattice a) : cartanExp a = 1 := by
  obtain ⟨n, hn⟩ := ha
  have hp (j : base.support) :
      ∃ k : ℤ, angle a j = (k : ℝ)*(2*Real.pi) := by
    refine ⟨∑ i, generators.A j (baseIndex i) * n i, ?_⟩
    simp only [angle, hn, Int.cast_sum, Int.cast_mul, Finset.sum_mul, mul_assoc]
  have hc (j : base.support) : Real.cos (angle a j) = 1 ∧ Real.sin (angle a j) = 0 := by
    obtain ⟨k, hk⟩ := hp j
    rw [hk]
    exact ⟨Real.cos_int_mul_two_pi k,
      Real.sin_eq_zero_iff_cos_eq.mpr (Or.inl (Real.cos_int_mul_two_pi k))⟩
  have hX (j : base.support) :
      compactAction (cartanExp a) (compactSkewGenerator j) = compactSkewGenerator j := by
    have h := (cartanExp_rotates a j).1
    simpa only [(hc j).1, (hc j).2, one_smul, zero_smul, add_zero] using h
  have hY (j : base.support) :
      compactAction (cartanExp a) (compactSymmetricGenerator j) =
        compactSymmetricGenerator j := by
    have h := (cartanExp_rotates a j).2
    simpa only [(hc j).1, (hc j).2, one_smul, zero_smul, sub_zero] using h
  apply compactAction_faithful
  intro x
  rw [compactAction_one]
  exact determined_by_simple_planes (compactAction (cartanExp a)).toLieHom hX hY x

/-- The actual exponential kernel is exactly the integral eight-dimensional period lattice. -/
theorem cartanExp_eq_one_iff (a : Fin 8 → ℝ) : cartanExp a = 1 ↔ PeriodLattice a :=
  ⟨period_of_identity a, identity_of_period a⟩

/-- Full coordinate turns are actual identities on the entire compact group action. -/
theorem full_turn (i : Fin 8) : cartanExp (Pi.single i (2*Real.pi)) = 1 := by
  apply identity_of_period
  refine ⟨Pi.single i 1, ?_⟩
  intro j
  by_cases h : j = i
  · subst j; simp
  · simp [h]

/-- A half-turn of the adjacent coroot is genuinely nonidentity. -/
theorem half_turn_ne_one : cartanExp (Pi.single 2 Real.pi) ≠ 1 := by
  intro h
  have he := compactAction_single 2 Real.pi (compactSkewGenerator (baseIndex 0))
  rw [h, compactAction_one] at he
  exact adjacent_half_turn_control.2 he.symm


/-- The actual product of eight real circles, each with period 2 pi. -/
abbrev Torus := Fin 8 → AddCircle (2*Real.pi)

local instance : Fact (0 < 2*Real.pi) := ⟨by positivity⟩

/-- Coordinate quotient map onto the eight circles. -/
def projection (a : Fin 8 → ℝ) : Torus := fun i => (a i : AddCircle (2*Real.pi))

theorem projection_openQuotient : IsOpenQuotientMap projection :=
  IsOpenQuotientMap.piMap (fun _ : Fin 8 =>
    QuotientAddGroup.isOpenQuotientMap_mk (N := AddSubgroup.zmultiples (2*Real.pi)))

theorem projection_surjective : Function.Surjective projection :=
  projection_openQuotient.surjective

theorem projection_zero : projection 0 = 0 := rfl

theorem projection_add (a b : Fin 8 → ℝ) : projection (a+b) = projection a + projection b := rfl

theorem projection_sub (a b : Fin 8 → ℝ) : projection (a-b) = projection a - projection b := rfl

/-- The same explicit lattice is the kernel of the genuine circle quotient. -/
theorem projection_eq_zero_iff (a : Fin 8 → ℝ) : projection a = 0 ↔ PeriodLattice a := by
  constructor
  · intro h
    have he (i : Fin 8) : ∃ n : ℤ, (n : ℝ)*(2*Real.pi) = a i := by
      have hi := congrFun h i
      change (a i : AddCircle (2*Real.pi)) = 0 at hi
      simpa only [zsmul_eq_mul] using (AddCircle.coe_eq_zero_iff _).mp hi
    choose n hn using he
    exact ⟨n, fun i => (hn i).symm⟩
  · rintro ⟨n, hn⟩
    ext i
    change (a i : AddCircle (2*Real.pi)) = 0
    apply (AddCircle.coe_eq_zero_iff _).mpr
    exact ⟨n i, by simpa only [zsmul_eq_mul] using (hn i).symm⟩

/-- Equality of actual automorphisms is precisely equality in the eight-circle quotient. -/
theorem cartanExp_eq_iff (a b : Fin 8 → ℝ) :
    cartanExp a = cartanExp b ↔ projection a = projection b := by
  have he : cartanExp (a-b)*cartanExp b = cartanExp a := by
    rw [← cartanExp_add, sub_add_cancel]
  have heq : cartanExp a = cartanExp b ↔ cartanExp (a-b) = 1 := by
    constructor
    · intro h
      apply mul_right_cancel (b := cartanExp b)
      rw [he, one_mul, h]
    · intro h
      rw [← he, h, one_mul]
  rw [heq, cartanExp_eq_one_iff, ← projection_eq_zero_iff, projection_sub, sub_eq_zero]

/-- A chosen representative is only an algebraic device; its continuity is not assumed. -/
def representative (t : Torus) : Fin 8 → ℝ := (projection_surjective t).choose

theorem projection_representative (t : Torus) : projection (representative t) = t :=
  (projection_surjective t).choose_spec

/-- The actual group map on eight circles, well defined by the proved exact kernel. -/
def torusMap (t : Torus) : IdentityAut := cartanExp (representative t)

theorem torusMap_projection (a : Fin 8 → ℝ) : torusMap (projection a) = cartanExp a := by
  apply (cartanExp_eq_iff _ _).mpr
  exact projection_representative _

theorem torusMap_zero : torusMap 0 = 1 := by
  rw [← projection_zero, torusMap_projection, cartanExp_zero]

theorem torusMap_add (s t : Torus) : torusMap (s+t) = torusMap s * torusMap t := by
  obtain ⟨a, rfl⟩ := projection_surjective s
  obtain ⟨b, rfl⟩ := projection_surjective t
  rw [← projection_add, torusMap_projection, torusMap_projection, torusMap_projection,
    cartanExp_add]

theorem torusMap_injective : Function.Injective torusMap := by
  intro s t h
  have he := (cartanExp_eq_iff (representative s) (representative t)).mp h
  simpa only [projection_representative] using he

/-- Continuity follows through the open quotient map, with no continuous representative. -/
theorem continuous_torusMap : Continuous torusMap := by
  apply projection_openQuotient.continuous_comp_iff.mp
  have he : torusMap ∘ projection = cartanExp := funext torusMap_projection
  rw [he]
  exact continuous_cartanExp

/-- A faithful homomorphism from the actual product of eight circles. -/
def torusHom : Multiplicative Torus →* IdentityAut where
  toFun t := torusMap t.toAdd
  map_one' := torusMap_zero
  map_mul' s t := torusMap_add s.toAdd t.toAdd

theorem torusHom_injective : Function.Injective torusHom := torusMap_injective

theorem continuous_torusHom : Continuous torusHom := continuous_torusMap

/-- The torus is a closed embedded subgroup of the actual connected compact E8 group. -/
theorem torus_closedEmbedding : Topology.IsClosedEmbedding torusHom :=
  continuous_torusHom.isClosedEmbedding torusHom_injective

/-- The image carries exactly the eight-circle topology. -/
def torusHomeomorph : Multiplicative Torus ≃ₜ Set.range torusHom :=
  torus_closedEmbedding.isEmbedding.toHomeomorph

/-- Every actual Cartan exponential lies in the embedded torus, and conversely. -/
theorem torus_range : Set.range torusHom = Set.range cartanExp := by
  ext g
  constructor
  · rintro ⟨t, rfl⟩
    exact ⟨representative t.toAdd, rfl⟩
  · rintro ⟨a, rfl⟩
    exact ⟨Multiplicative.ofAdd (projection a), torusMap_projection a⟩

/-- The descended map preserves the previously detected nonidentity half-turn. -/
theorem torus_half_turn_control :
    torusHom (Multiplicative.ofAdd (projection (Pi.single 2 Real.pi))) ≠ 1 := by
  change torusMap (projection (Pi.single 2 Real.pi)) ≠ 1
  rw [torusMap_projection]
  exact half_turn_ne_one

#check determined_by_simple_planes
#check torusHom
#check torus_closedEmbedding
assert_pure_kernel complexHom
assert_pure_kernel complexHom_tmul
assert_pure_kernel splitEnd
assert_pure_kernel splitEnd_forward
assert_pure_kernel symmetric_generator_image
assert_pure_kernel splitEnd_fixes_generators
assert_pure_kernel splitEnd_fixes_real
assert_pure_kernel determined_by_simple_planes
assert_pure_kernel compactAction
assert_pure_kernel compactAction_one
assert_pure_kernel compactAction_mul
assert_pure_kernel compactAction_faithful
assert_pure_kernel coordinates_single
assert_pure_kernel compactAction_single
assert_pure_kernel angle
assert_pure_kernel angle_add
assert_pure_kernel angle_single
assert_pure_kernel Rotates
assert_pure_kernel rotates_mul
assert_pure_kernel cartanExp_rotates
assert_pure_kernel root_plane_coefficient
assert_pure_kernel angle_matrix
assert_pure_kernel integer_inverse
assert_pure_kernel real_inverse
assert_pure_kernel PeriodLattice
assert_pure_kernel period_of_identity
assert_pure_kernel identity_of_period
assert_pure_kernel cartanExp_eq_one_iff
assert_pure_kernel full_turn
assert_pure_kernel half_turn_ne_one
assert_pure_kernel Torus
assert_pure_kernel projection
assert_pure_kernel projection_openQuotient
assert_pure_kernel projection_surjective
assert_pure_kernel projection_zero
assert_pure_kernel projection_add
assert_pure_kernel projection_sub
assert_pure_kernel projection_eq_zero_iff
assert_pure_kernel cartanExp_eq_iff
assert_pure_kernel representative
assert_pure_kernel projection_representative
assert_pure_kernel torusMap
assert_pure_kernel torusMap_projection
assert_pure_kernel torusMap_zero
assert_pure_kernel torusMap_add
assert_pure_kernel torusMap_injective
assert_pure_kernel continuous_torusMap
assert_pure_kernel torusHom
assert_pure_kernel torusHom_injective
assert_pure_kernel continuous_torusHom
assert_pure_kernel torus_closedEmbedding
assert_pure_kernel torusHomeomorph
assert_pure_kernel torus_range
assert_pure_kernel torus_half_turn_control
#print axioms determined_by_simple_planes
#print axioms cartanExp_rotates
#print axioms cartanExp_eq_one_iff
#print axioms full_turn
#print axioms torusHom_injective
#print axioms continuous_torusHom
#print axioms torus_closedEmbedding
#print axioms torus_half_turn_control
end PhysProof.E8GeckCompactTorus
