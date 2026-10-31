import PhysProof.Algebra.LieGroup.E8GeckCompactDerivation
import Mathlib.Analysis.SpecialFunctions.Exponential
import Mathlib.Analysis.Calculus.MeanValue

/-!
# Exponentials of the actual compact E8 derivations

The actual operator exponential preserves the compact Lie bracket, by a
zero-derivative argument using the earned derivation identity. It yields
continuous one-parameter subgroups in the identity component of the actual
automorphism group. The operator derivative is identified; no manifold tangent
algebra or connectedness of the full automorphism group is asserted.
-/

noncomputable section
namespace PhysProof.E8GeckCompactExponential
open E8GeckCompactAutomorphism E8GeckCompactDerivation
open scoped Topology

local instance : NormedAlgebra ℚ (Space →L[ℝ] Space) :=
  NormedAlgebra.restrictScalars ℚ ℝ _

/-- The Banach-algebra exponential of the actual continuous derivation. -/
def expOperator (D : Derivation) (t : ℝ) : Space →L[ℝ] Space :=
  NormedSpace.exp (t • continuousOperator D)

@[simp] theorem expOperator_zero (D : Derivation) : expOperator D 0 = 1 := by
  simp [expOperator]

theorem expOperator_add (D : Derivation) (s t : ℝ) :
    expOperator D (s+t) = expOperator D s * expOperator D t := by
  unfold expOperator
  rw [add_smul]
  exact NormedSpace.exp_add_of_commute
    (((Commute.refl (continuousOperator D)).smul_left s).smul_right t)

theorem expOperator_inverse (D : Derivation) (t : ℝ) :
    expOperator D t * expOperator D (-t) = 1 := by
  rw [← expOperator_add, add_neg_cancel, expOperator_zero]

theorem expOperator_inverse_left (D : Derivation) (t : ℝ) :
    expOperator D (-t) * expOperator D t = 1 := by
  rw [← expOperator_add, neg_add_cancel, expOperator_zero]

theorem hasDerivAt_expOperator (D : Derivation) (t : ℝ) :
    HasDerivAt (expOperator D) (continuousOperator D * expOperator D t) t :=
  hasDerivAt_exp_smul_const' _ _

theorem hasDerivAt_expOperator_apply (D : Derivation) (x : Space) (t : ℝ) :
    HasDerivAt (fun s => expOperator D s x) (D (expOperator D t x)) t := by
  simpa using (hasDerivAt_expOperator D t).clm_apply (hasDerivAt_const t x)

private theorem transported_derivative (D : Derivation) (x y : Space) (t : ℝ) :
    HasDerivAt (fun s => expOperator D (-s) ⁅expOperator D s x,expOperator D s y⁆) 0 t := by
  have hb := continuousBracket.hasDerivAt_of_bilinear
    (fun _ => hasDerivAt_expOperator_apply D x t)
    (fun _ => hasDerivAt_expOperator_apply D y t)
  have hn : HasDerivAt (fun s => expOperator D (-s))
      (-(expOperator D (-t) * continuousOperator D)) t := by
    simpa only [expOperator, smul_neg, neg_smul, mul_neg] using
      hasDerivAt_exp_smul_const (-continuousOperator D) t
  have h := hn.clm_apply hb
  -- RC2: Mathlib `convert` now runs `congr!` with `Convert.CheapConfig`, whose postTransparency
  -- is `.reducible` (Mathlib/Tactic/Convert.lean:80-86,119-125), so the
  -- function goal `(fun s => .. ⁅a,b⁆) = fun s => .. (continuousBracket a b)` is no longer
  -- closed by `rfl`. `convert!` is RC2's opt-in for the 4.30 default-transparency close
  -- (Convert.ExpensiveConfig, Mathlib/Tactic/Convert.lean:104-109,182-183).
  convert! h using 1
  change (0 : Space) = -(expOperator D (-t) (D ⁅expOperator D t x,expOperator D t y⁆)) +
    expOperator D (-t) (⁅expOperator D t x,D (expOperator D t y)⁆ +
      ⁅D (expOperator D t x),expOperator D t y⁆)
  rw [D.apply_lie_eq_add, neg_add_cancel]

/-- The operator exponential genuinely preserves the actual compact E8 bracket. -/
theorem expOperator_lie (D : Derivation) (t : ℝ) (x y : Space) :
    expOperator D t ⁅x,y⁆ = ⁅expOperator D t x,expOperator D t y⁆ := by
  have h := is_const_of_deriv_eq_zero
    (fun s => (transported_derivative D x y s).differentiableAt)
    (fun s => (transported_derivative D x y s).deriv) t 0
  -- RC2: `ContinuousLinearMap.one_apply` is a deprecated alias of `_root_.one_apply_eq_self`
  -- (Mathlib/Topology/Algebra/Module/ContinuousLinearMap/Basic.lean:406).
  simp only [neg_zero, expOperator_zero, one_apply_eq_self] at h
  have he := congrArg (expOperator D t) h
  have hi := DFunLike.congr_fun (expOperator_inverse D t)
    ⁅expOperator D t x,expOperator D t y⁆
  change expOperator D t (expOperator D (-t) _) = _ at hi
  exact he.symm.trans hi

/-- The explicit opposite-time operator supplies both inverse identities. -/
def expUnit (D : Derivation) (t : ℝ) : (Space →L[ℝ] Space)ˣ where
  val := expOperator D t
  inv := expOperator D (-t)
  val_inv := expOperator_inverse D t
  inv_val := expOperator_inverse_left D t

/-- A curve in the actual automorphism subgroup, with no assumed bracket property. -/
def expAut (D : Derivation) (t : ℝ) : Aut :=
  ⟨expUnit D t, expOperator_lie D t⟩

@[simp] theorem expAut_apply (D : Derivation) (t : ℝ) (x : Space) :
    equiv (expAut D t) x = expOperator D t x := rfl

@[simp] theorem expAut_zero (D : Derivation) : expAut D 0 = 1 := by
  apply Subtype.ext
  apply Units.ext
  exact expOperator_zero D

theorem expAut_add (D : Derivation) (s t : ℝ) :
    expAut D (s+t) = expAut D s * expAut D t := by
  apply Subtype.ext
  apply Units.ext
  exact expOperator_add D s t

theorem expAut_neg (D : Derivation) (t : ℝ) : expAut D (-t) = (expAut D t)⁻¹ := by
  apply Subtype.ext
  apply Units.ext
  rfl

theorem continuous_expOperator (D : Derivation) : Continuous (expOperator D) :=
  continuous_iff_continuousAt.mpr fun s => (hasDerivAt_expOperator D s).continuousAt

theorem continuous_expAut (D : Derivation) : Continuous (expAut D) := by
  apply Continuous.subtype_mk
  apply Units.continuous_iff.mpr
  exact ⟨continuous_expOperator D, (continuous_expOperator D).comp continuous_neg⟩

/-- Every point lies in the actual connected identity component. -/
theorem expAut_mem_identityComponent (D : Derivation) (t : ℝ) :
    expAut D t ∈ Subgroup.connectedComponentOfOne Aut := by
  have ht : t ∈ connectedComponent (0 : ℝ) := by
    rw [PreconnectedSpace.connectedComponent_eq_univ]
    trivial
  have h := (continuous_expAut D).mapsTo_connectedComponent 0 ht
  -- RC2: Lean core `simpa ... using e` now closes against the goal at reducible transparency
  -- (Lean/Elab/Tactic/Simpa.lean:119-121,164-166), where 4.30 used the ambient default;
  -- `x ∈ connectedComponent 1` and `x ∈ Subgroup.connectedComponentOfOne Aut` agree only after
  -- unfolding the subgroup's carrier. `using!` is RC2's documented opt-in for the 4.30
  -- default-transparency close (Init/Tactics.lean:816).
  simpa only [expAut_zero] using! h

/-- The actual operator derivative at zero recovers the original derivation. -/
theorem expOperator_derivative_zero (D : Derivation) :
    HasDerivAt (expOperator D) (continuousOperator D) 0 := by
  simpa only [expOperator_zero, mul_one] using hasDerivAt_expOperator D 0

theorem zero_derivation_control (t : ℝ) : expAut 0 t = 1 := by
  apply Subtype.ext
  apply Units.ext
  change NormedSpace.exp (t • continuousOperator 0) = 1
  have h : continuousOperator 0 = 0 := by ext x; rfl
  simp [h]

/-- A concrete compact skew generator moves a concrete compact Cartan vector. -/
theorem nonidentity_motion_control :
    ∃ t : ℝ, equiv (expAut (innerEquiv skewVector) t) cartanVector ≠ cartanVector := by
  by_contra h
  push Not at h
  have he : (fun t => expOperator (innerEquiv skewVector) t cartanVector) =
      fun _ : ℝ => cartanVector := funext h
  have hd := hasDerivAt_expOperator_apply (innerEquiv skewVector) cartanVector 0
  rw [he] at hd
  have hz := hd.unique (hasDerivAt_const (0 : ℝ) cartanVector)
  -- RC2: deprecated alias `ContinuousLinearMap.one_apply` replaced by its target (as above).
  simp only [expOperator_zero, one_apply_eq_self, innerEquiv_apply] at hz
  exact bracket_control hz

/-- The earned automorphism property also supplies exact Killing-norm preservation. -/
theorem expAut_norm (D : Derivation) (t : ℝ) (x : Space) :
    ‖expOperator D t x‖ = ‖x‖ := equiv_norm (expAut D t) x

/-- Distinct actual derivations give distinct whole one-parameter curves. -/
theorem expAut_family_injective : Function.Injective (fun D : Derivation => expAut D) := by
  intro D E h
  have he : expOperator D = expOperator E := by
    funext t
    exact congrArg (fun g : Aut => (g.val : Space →L[ℝ] Space)) (congrFun h t)
  have hd := expOperator_derivative_zero D
  rw [he] at hd
  have ho := hd.unique (expOperator_derivative_zero E)
  ext x
  exact DFunLike.congr_fun ho x

/-- Actual automorphism conjugation transports the exponential's adjoint generator. -/
theorem expOperator_conjugation (g : Aut) (x : Space) (t : ℝ) :
    expOperator (innerEquiv (equiv g x)) t =
      (g.val : Space →L[ℝ] Space) * expOperator (innerEquiv x) t * ↑g.val⁻¹ := by
  have hc : t • continuousOperator (innerEquiv (equiv g x)) =
      (g.val : Space →L[ℝ] Space) * (t • continuousOperator (innerEquiv x)) * ↑g.val⁻¹ := by
    rw [continuousOperator_inner, continuousOperator_inner, adjoint_conjugation]
    change t • ((g.val : Space →L[ℝ] Space) * adjointOperator x * ↑g.val⁻¹) = _
    simp only [smul_mul_assoc, mul_smul_comm]
  unfold expOperator
  rw [hc]
  exact NormedSpace.exp_units_conj g.val _

theorem expAut_conjugation (g : Aut) (x : Space) (t : ℝ) :
    expAut (innerEquiv (equiv g x)) t = g * expAut (innerEquiv x) t * g⁻¹ := by
  apply Subtype.ext
  apply Units.ext
  exact expOperator_conjugation g x t

/-- The identity component of the actual compact automorphism group. -/
abbrev IdentityAut := ↥(Subgroup.connectedComponentOfOne Aut)

instance identityAutCompact : CompactSpace IdentityAut :=
  isCompact_iff_compactSpace.mp isClosed_connectedComponent.isCompact

instance identityAutConnected : ConnectedSpace IdentityAut :=
  isConnected_iff_connectedSpace.mp isConnected_connectedComponent

instance identityAutT2 : T2Space IdentityAut := inferInstance
instance identityAutTopologicalGroup : IsTopologicalGroup IdentityAut := inferInstance

/-- The constructed motion makes the actual identity component nontrivial. -/
theorem identityComponent_nontrivial_control : ∃ g : IdentityAut, g ≠ 1 := by
  obtain ⟨t, ht⟩ := nonidentity_motion_control
  refine ⟨⟨expAut (innerEquiv skewVector) t,
    expAut_mem_identityComponent _ _⟩, ?_⟩
  intro h
  apply ht
  have he : expAut (innerEquiv skewVector) t = 1 := congrArg Subtype.val h
  rw [he]
  rfl

#check expOperator_lie
#check continuous_expAut
#check expAut_mem_identityComponent
#check nonidentity_motion_control
assert_pure_kernel expOperator
assert_pure_kernel expOperator_zero
assert_pure_kernel expOperator_add
assert_pure_kernel expOperator_inverse
assert_pure_kernel expOperator_inverse_left
assert_pure_kernel hasDerivAt_expOperator
assert_pure_kernel hasDerivAt_expOperator_apply
assert_pure_kernel transported_derivative
assert_pure_kernel expOperator_lie
assert_pure_kernel expUnit
assert_pure_kernel expAut
assert_pure_kernel expAut_apply
assert_pure_kernel expAut_zero
assert_pure_kernel expAut_add
assert_pure_kernel expAut_neg
assert_pure_kernel continuous_expOperator
assert_pure_kernel continuous_expAut
assert_pure_kernel expAut_mem_identityComponent
assert_pure_kernel expOperator_derivative_zero
assert_pure_kernel zero_derivation_control
assert_pure_kernel nonidentity_motion_control
assert_pure_kernel expAut_norm
assert_pure_kernel expAut_family_injective
assert_pure_kernel expOperator_conjugation
assert_pure_kernel expAut_conjugation
assert_pure_kernel IdentityAut
assert_pure_kernel identityAutCompact
assert_pure_kernel identityAutConnected
assert_pure_kernel identityAutT2
assert_pure_kernel identityAutTopologicalGroup
assert_pure_kernel identityComponent_nontrivial_control
#print axioms expOperator_lie
#print axioms expAut_add
#print axioms expAut_mem_identityComponent
#print axioms expOperator_derivative_zero
#print axioms expAut_family_injective
#print axioms expAut_conjugation
#print axioms zero_derivation_control
#print axioms nonidentity_motion_control
#print axioms identityComponent_nontrivial_control
end PhysProof.E8GeckCompactExponential
