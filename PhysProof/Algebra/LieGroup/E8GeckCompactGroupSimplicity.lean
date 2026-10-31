import PhysProof.Algebra.LieGroup.E8GeckCompactLocalSlice
import Mathlib.Analysis.Calculus.Deriv.Slope
import Mathlib.GroupTheory.Subgroup.Simple
import Mathlib.Topology.Algebra.OpenSubgroup

/-!
# Normal subgroups of the actual compact E8 identity component

The span of the actual differences x-gx is invariant under the identity component.
Actual exponential derivatives turn it into a Lie ideal. Commutator curves and
the earned local slice supply the group-level openness argument. The actual identity
component is an abstract simple group with trivial center and explicit noncommuting
exponentials. No subgroup closedness premise is needed.
The original opaque E8 interfaces are unchanged.
-/

noncomputable section
namespace PhysProof.E8GeckCompactGroupSimplicity
open E8GeckCompactAutomorphism E8GeckCompactDerivation E8GeckCompactExponential
open E8GeckCompactLocalSlice
open Module
open scoped Topology

abbrev Group := IdentityAut

local instance : NormedAlgebra ℚ Operator := NormedAlgebra.restrictScalars ℚ ℝ _

instance spaceSimple : LieAlgebra.IsSimple ℝ Space := by
  letI : LieAlgebra.IsSimple ℝ E8GeckCompactDual.Compact := E8GeckCompactSimplicity.isSimple
  exact inferInstanceAs (LieAlgebra.IsSimple ℝ E8GeckCompactDual.Compact)

/-- The actual faithful action of the actual identity-component subgroup. -/
def act (g : Group) : Space ≃L[ℝ] Space := equiv g.val

@[simp] theorem act_one (x : Space) : act 1 x = x := rfl
@[simp] theorem act_mul (g h : Group) (x : Space) : act (g * h) x = act g (act h x) := rfl
@[simp] theorem act_inv_apply (g : Group) (x : Space) : act g⁻¹ (act g x) = x :=
  (act g).symm_apply_apply x

theorem act_injective : Function.Injective act := by
  intro g h he
  apply Subtype.ext
  apply Subtype.ext
  apply Units.ext
  ext x
  exact DFunLike.congr_fun he x

/-- Earned exponentials live in the actual identity component for every real parameter. -/
def expIdentity (x : Space) (t : ℝ) : Group :=
  ⟨expAut (innerEquiv x) t, expAut_mem_identityComponent _ _⟩

@[simp] theorem act_expIdentity (x : Space) (t : ℝ) (y : Space) :
    act (expIdentity x t) y = expOperator (innerEquiv x) t y := rfl

/-- Differences from actual subgroup elements, with no closure or density assumption. -/
def differences (N : Subgroup Group) : Set Space :=
  {y | ∃ g : Group, g ∈ N ∧ ∃ x : Space, y = x - act g x}

def differenceSpan (N : Subgroup Group) : Submodule ℝ Space :=
  Submodule.span ℝ (differences N)

theorem difference_mem (N : Subgroup Group) (g : Group) (hg : g ∈ N) (x : Space) :
    x - act g x ∈ differenceSpan N := Submodule.subset_span ⟨g, hg, x, rfl⟩

theorem differenceSpan_invariant (N : Subgroup Group) [N.Normal] (g : Group)
    {w : Space} (hw : w ∈ differenceSpan N) : act g w ∈ differenceSpan N := by
  induction hw using Submodule.span_induction with
  | mem y hy =>
    obtain ⟨h, hh, x, rfl⟩ := hy
    -- RC2: `Subgroup.Normal` is now a `class` (RC2 Mathlib/Algebra/Group/Subgroup/Defs.lean
    -- :606-608), so `conj_mem` takes its instance `[self : H.Normal]` implicitly; in 4.30 it was a
    -- `structure` with `attribute [class]` (4.30 Defs.lean:604-608) and `self` was explicit.
    have hm := difference_mem N (g * h * g⁻¹) (Subgroup.Normal.conj_mem h hh g)
      (act g x)
    simpa only [map_sub, act_mul, act_inv_apply] using hm
  | zero => simpa only [map_zero] using (differenceSpan N).zero_mem
  | add x y _ _ hx hy => simpa only [map_add] using (differenceSpan N).add_mem hx hy
  | smul c x _ hx => simpa only [map_smul] using (differenceSpan N).smul_mem c hx

/-- Closedness of the finite-dimensional span allows genuine exponential derivatives inside it. -/
theorem differenceSpan_lie (N : Subgroup Group) [N.Normal] (a w : Space)
    (hw : w ∈ differenceSpan N) : ⁅a, w⁆ ∈ differenceSpan N := by
  have hd : HasDerivAt (fun t : ℝ => expOperator (innerEquiv a) t w) ⁅a, w⁆ 0 := by
    simpa only [expOperator_zero, ContinuousLinearMap.one_apply, innerEquiv_apply] using
      hasDerivAt_expOperator_apply (innerEquiv a) w 0
  apply (differenceSpan N).closed_of_finiteDimensional.mem_of_tendsto hd.tendsto_slope_zero
  filter_upwards [] with t
  simp only [zero_add, expOperator_zero, ContinuousLinearMap.one_apply]
  apply (differenceSpan N).smul_mem
  apply (differenceSpan N).sub_mem _ hw
  exact differenceSpan_invariant N (expIdentity a t) hw

/-- Normality has now earned a genuine Lie ideal of the actual compact algebra. -/
def differenceIdeal (N : Subgroup Group) [N.Normal] : LieIdeal ℝ Space where
  __ := differenceSpan N
  lie_mem {x y} hy := differenceSpan_lie N x y hy

theorem differenceSpan_ne_bot (N : Subgroup Group) (hN : N ≠ ⊥) : differenceSpan N ≠ ⊥ := by
  intro hW
  apply hN
  apply le_antisymm ?_ bot_le
  intro g hg
  rw [Subgroup.mem_bot]
  apply act_injective
  ext x
  have hm := difference_mem N g hg x
  rw [hW, Submodule.mem_bot] at hm
  exact (sub_eq_zero.mp hm).symm

/-- Every nontrivial normal subgroup supplies actual differences spanning the full algebra. -/
theorem differences_span_top (N : Subgroup Group) [N.Normal] (hN : N ≠ ⊥) :
    differenceSpan N = ⊤ := by
  rcases LieAlgebra.IsSimple.eq_bot_or_eq_top (differenceIdeal N) with h | h
  · have hz := congrArg LieSubmodule.toSubmodule h
    exact False.elim (differenceSpan_ne_bot N hN hz)
  · exact congrArg LieSubmodule.toSubmodule h

/-- The actual faithful ambient operator homomorphism. -/
def operator : Group →* Operator where
  toFun g := g.val.val
  map_one' := rfl
  map_mul' _ _ := rfl

@[simp] theorem operator_apply (g : Group) (x : Space) : operator g x = act g x := rfl

theorem operator_injective : Function.Injective operator := by
  intro g h he
  apply act_injective
  ext x
  exact DFunLike.congr_fun he x

theorem continuous_operator : Continuous operator :=
  Units.continuous_val.comp (continuous_subtype_val.comp continuous_subtype_val)

theorem operator_lie (g : Group) (x y : Space) :
    operator g ⁅x, y⁆ = ⁅operator g x, operator g y⁆ := g.val.property x y

/-- A genuine subgroup-valued parametrization with the full kernel derivative earns openness.
This criterion is applied below to actual commutator products. -/
theorem open_of_parametrization (N : Subgroup Group) (F : Operator → Group)
    (hF0 : F 0 = 1)
    (hF : HasStrictFDerivAt (fun T => operator (F T)) projectKernel 0)
    (hFN : ∀ T, F T ∈ N) : IsOpen (N : Set Group) := by
  let f : Operator → Operator := fun T => operator (F T)
  let psi : Operator → Operator := fun T => f T * (1 + projectComplement T)
  have hf0 : f 0 = 1 := by simp [f, hF0]
  have hpsi0 : psi 0 = 1 := by simp [psi, hf0]
  have hp : HasStrictFDerivAt psi
      (ContinuousLinearEquiv.refl ℝ Operator : Operator →L[ℝ] Operator) 0 := by
    have hq : HasStrictFDerivAt (fun T => (1 : Operator) + projectComplement T)
        projectComplement 0 := by
      simpa using projectComplement.hasStrictFDerivAt.const_add (1 : Operator)
    convert hF.mul' hq using 1
    apply ContinuousLinearMap.ext
    intro T
    -- RC2: Lean core `simpa ... using e` now closes at reducible transparency
    -- (RC2 Lean/Elab/Tactic/Simpa.lean:121,164-166; Init/Tactics.lean:814-816); 4.30 closed at
    -- the ambient default (4.30 Simpa.lean:82). `↑(ContinuousLinearEquiv.refl ℝ Operator) T` and
    -- `(1 • projectComplement) T` agree with `T` and `projectComplement T` only by unfolding.
    -- `using!` is RC2's opt-in for the 4.30 close (Init/Tactics.lean:816).
    simpa only [hF0, map_one, map_zero, add_zero, one_smul,
      ContinuousLinearMap.add_apply, MulOpposite.op_one] using!
      (projection_sum T).symm.trans (add_comm _ _)
  let L := hp.localInverse psi (ContinuousLinearEquiv.refl ℝ Operator) 0
  have hL0 : L 1 = 0 := by simpa only [hpsi0] using hp.localInverse_apply_image
  have hLc : ContinuousAt L 1 := by simpa only [hpsi0] using hp.localInverse_continuousAt
  have hright : ∀ᶠ A in 𝓝 (1 : Operator), psi (L A) = A := by
    simpa only [hpsi0] using hp.eventually_right_inverse
  obtain ⟨r,hr,hrigid⟩ := complement_rigidity
  have hsmall : ∀ᶠ A in 𝓝 (1 : Operator), ‖projectComplement (L A)‖ < r := by
    have hc := projectComplement.continuous.continuousAt.comp hLc
    exact hc.norm.eventually (gt_mem_nhds (by
      simpa only [Function.comp_def, hL0, map_zero, norm_zero] using hr))
  have hcover : ∀ᶠ A in 𝓝 (1 : Operator),
      (∀ x y, A ⁅x, y⁆ = ⁅A x, A y⁆) → ∃ T, f T = A := by
    filter_upwards [hright, hsmall] with A hA hsmall hpres
    have hz : projectComplement (L A) = 0 := by
      apply hrigid _ (projectComplement_mem _) hsmall
      intro x y
      apply (act (F (L A))).injective
      change operator (F (L A)) _ = operator (F (L A)) _
      rw [operator_lie]
      have hh := hpres x y
      rw [← hA] at hh
      exact hh
    refine ⟨L A, ?_⟩
    calc
      f (L A) = psi (L A) := by simp only [psi, hz, add_zero, mul_one]
      _ = A := hA
  apply N.isOpen_of_mem_nhds (g := 1)
  have he := (continuous_operator.continuousAt (x := (1 : Group))).eventually hcover
  filter_upwards [he] with g hg
  obtain ⟨T,hT⟩ := hg (operator_lie g)
  have heq : F T = g := operator_injective hT
  exact heq ▸ hFN T

@[simp] theorem expIdentity_zero (x : Space) : expIdentity x 0 = 1 := by
  apply Subtype.ext
  exact expAut_zero _

theorem expIdentity_neg (x : Space) (t : ℝ) : expIdentity x (-t) = (expIdentity x t)⁻¹ := by
  apply Subtype.ext
  exact expAut_neg _ _

theorem expIdentity_conjugation (g : Group) (x : Space) (t : ℝ) :
    expIdentity (act g x) t = g * expIdentity x t * g⁻¹ := by
  apply Subtype.ext
  exact expAut_conjugation g.val x t

@[simp] theorem operator_expIdentity (x : Space) (t : ℝ) :
    operator (expIdentity x t) = expOperator (innerEquiv x) t := rfl

/-- A product of genuine exponentials equal to the actual commutator below. -/
def commutatorCurve (x : Space) (g : Group) (t : ℝ) : Group :=
  expIdentity x t * expIdentity (act g x) (-t)

theorem commutatorCurve_eq (x : Space) (g : Group) (t : ℝ) :
    commutatorCurve x g t = expIdentity x t * g * (expIdentity x t)⁻¹ * g⁻¹ := by
  rw [commutatorCurve, expIdentity_conjugation, expIdentity_neg]
  simp only [mul_assoc]

@[simp] theorem commutatorCurve_zero (x : Space) (g : Group) : commutatorCurve x g 0 = 1 := by
  simp [commutatorCurve]

theorem commutatorCurve_mem (N : Subgroup Group) [N.Normal]
    (x : Space) (g : Group) (hg : g ∈ N) (t : ℝ) : commutatorCurve x g t ∈ N := by
  rw [commutatorCurve_eq]
  -- RC2: `Subgroup.Normal.conj_mem` takes its instance implicitly; see `differenceSpan_invariant`.
  exact N.mul_mem (Subgroup.Normal.conj_mem g hg (expIdentity x t)) (N.inv_mem hg)

/-- The signed derivative is the actual adjoint of x-gx, not a postulated tangent vector. -/
theorem commutatorCurve_strict_derivative (x : Space) (g : Group) :
    HasStrictDerivAt (fun t => operator (commutatorCurve x g t))
      (adjointOperator (x - act g x)) 0 := by
  have hp : HasStrictDerivAt (fun t => operator (expIdentity x t)) (adjointOperator x) 0 := by
    simpa only [operator_expIdentity, expOperator, continuousOperator_inner,
      zero_smul, NormedSpace.exp_zero, one_mul] using
      hasStrictDerivAt_exp_smul_const (adjointOperator x) (0 : ℝ)
  have hn : HasStrictDerivAt (fun t => operator (expIdentity (act g x) (-t)))
      (-adjointOperator (act g x)) 0 := by
    simpa only [operator_expIdentity, expOperator, continuousOperator_inner,
      smul_neg, neg_smul, zero_smul, neg_zero, NormedSpace.exp_zero, one_mul] using
      hasStrictDerivAt_exp_smul_const (-adjointOperator (act g x)) (0 : ℝ)
  -- RC2: reducible `simpa` close (see `open_of_parametrization`): `(f * g)` and
  -- `fun t => f t * g t` agree only by unfolding.
  simpa only [commutatorCurve, map_mul, neg_zero, expIdentity_zero, map_one,
    mul_one, one_mul, map_sub, sub_eq_add_neg, map_add, map_neg] using! hp.mul hn

/-- The derivation-kernel projection gives an actual compact-algebra generator. -/
def kernelGenerator : Operator →L[ℝ] Space :=
  let kd : kernel →ₗ[ℝ] Derivation :=
    { toFun := kernelDerivation
      map_add' := fun _ _ => by ext x; rfl
      map_smul' := fun _ _ => by ext x; rfl }
  (innerEquiv.symm.toLinearEquiv.toLinearMap.comp
    (kd.comp kernelProjection.toLinearMap)).toContinuousLinearMap

theorem kernelGenerator_adjoint (T : Operator) :
    adjointOperator (kernelGenerator T) = projectKernel T := by
  rw [← continuousOperator_inner]
  change continuousOperator (innerEquiv (innerEquiv.symm (kernelDerivation _))) = _
  rw [innerEquiv.apply_symm_apply, continuousOperator_kernelDerivation]
  rfl

private theorem strict_product_at_one {ι : Type*} (l : List ι)
    (f : ι → Operator → Operator) (df : ι → Operator →L[ℝ] Operator)
    (h0 : ∀ i, f i 0 = 1) (hd : ∀ i, HasStrictFDerivAt (f i) (df i) 0) :
    HasStrictFDerivAt (fun T => (l.map (fun i => f i T)).prod) (l.map df).sum 0 := by
  induction l with
  | nil => simpa using hasStrictFDerivAt_const (𝕜 := ℝ) (1 : Operator) (0 : Operator)
  | cons i l ih =>
    have hz : (l.map (fun i => f i 0)).prod = 1 := by simp [h0]
    -- RC2: reducible `simpa` close (see `open_of_parametrization`): `f i * fun T => ..` vs
    -- `fun T => f i T * ..` and `1 • (List.map df l).sum` agree only by unfolding.
    simpa only [List.map_cons, List.prod_cons, List.sum_cons, hz, h0 i,
      one_smul, MulOpposite.op_one, add_comm] using! (hd i).mul' ih

/-- Finite products of actual normal-subgroup commutators provide every kernel direction. -/
theorem normal_parametrization (N : Subgroup Group) [N.Normal] (hN : N ≠ ⊥) :
    ∃ F : Operator → Group, F 0 = 1 ∧
      HasStrictFDerivAt (fun T => operator (F T)) projectKernel 0 ∧ ∀ T, F T ∈ N := by
  classical
  have hs : ⊤ ≤ Submodule.span ℝ (differences N) := le_of_eq (differences_span_top N hN).symm
  let ι := ↥((linearIndepOn_empty ℝ (id : Space → Space)).extend
    (Set.empty_subset (differences N)))
  let b : Basis ι ℝ Space := Basis.ofSpan hs
  letI := FiniteDimensional.fintypeBasisIndex b
  let e := Fintype.equivFin ι
  let v := b.reindex e
  have hv : ∀ i, ∃ g : Group, g ∈ N ∧ ∃ x : Space, v i = x - act g x := by
    intro i
    exact Basis.ofSpan_subset hs ⟨e.symm i, (b.reindex_apply e i).symm⟩
  choose g hg x hx using hv
  let c (i : Fin (Fintype.card ι)) : Operator →L[ℝ] ℝ :=
    (v.coord i).toContinuousLinearMap.comp kernelGenerator
  let F : Operator → Group := fun T =>
    (List.ofFn (fun i => commutatorCurve (x i) (g i) (c i T))).prod
  have hF0 : F 0 = 1 := by simp [F]
  have hFN : ∀ T, F T ∈ N := by
    intro T
    apply N.list_prod_mem
    intro a ha
    obtain ⟨i,rfl⟩ := List.mem_ofFn.mp ha
    exact commutatorCurve_mem N (x i) (g i) (hg i) _
  let df (i : Fin (Fintype.card ι)) : Operator →L[ℝ] Operator :=
    (c i).smulRight (adjointOperator (v i))
  have hd : ∀ i, HasStrictFDerivAt
      (fun T => operator (commutatorCurve (x i) (g i) (c i T))) (df i) 0 := by
    intro i
    have h := (commutatorCurve_strict_derivative (x i) (g i)).hasStrictFDerivAt
    have hc : HasStrictFDerivAt (fun t => operator (commutatorCurve (x i) (g i) t))
        (ContinuousLinearMap.toSpanSingleton ℝ (adjointOperator (x i - act (g i) (x i))))
        (c i 0) := by simpa only [map_zero] using h
    convert hc.comp 0 (c i).hasStrictFDerivAt using 1
    apply ContinuousLinearMap.ext
    intro T
    simp [df, hx, ContinuousLinearMap.comp_apply]
  have hsum : (List.ofFn df).sum = projectKernel := by
    rw [List.sum_ofFn]
    apply ContinuousLinearMap.ext
    intro T
    simp only [ContinuousLinearMap.sum_apply, df, ContinuousLinearMap.smulRight_apply,
      ← map_smul]
    rw [← map_sum]
    change adjointOperator (∑ i, v.repr (kernelGenerator T) i • v i) = _
    rw [v.sum_repr, kernelGenerator_adjoint]
  refine ⟨F, hF0, ?_, hFN⟩
  have hp := strict_product_at_one (List.ofFn (fun i : Fin (Fintype.card ι) => i))
    (fun i T => operator (commutatorCurve (x i) (g i) (c i T))) df
    (by intro i; simp) hd
  simpa only [F, map_list_prod, List.map_ofFn, Function.comp_def, hsum] using hp

/-- Nontrivial normal subgroups are open by the actual commutator parametrization. -/
theorem normal_isOpen (N : Subgroup Group) [N.Normal] (hN : N ≠ ⊥) :
    IsOpen (N : Set Group) := by
  obtain ⟨F,h0,hd,hm⟩ := normal_parametrization N hN
  exact open_of_parametrization N F h0 hd hm

/-- Connectedness is used only after local openness has been earned. -/
theorem open_subgroup_eq_top (N : Subgroup Group) (ho : IsOpen (N : Set Group)) : N = ⊤ := by
  apply SetLike.coe_injective
  exact (show IsClopen (N : Set Group) from ⟨N.isClosed_of_isOpen ho,ho⟩).eq_univ
    ⟨1,N.one_mem⟩

/-- Actual abstract group simplicity; no closedness assumption on the normal subgroup is needed. -/
theorem normal_subgroup_dichotomy (N : Subgroup Group) [N.Normal] : N = ⊥ ∨ N = ⊤ := by
  by_cases hn : N = ⊥
  · exact Or.inl hn
  · exact Or.inr (open_subgroup_eq_top N (normal_isOpen N hn))

instance groupNontrivial : Nontrivial Group := by
  obtain ⟨g,hg⟩ := identityComponent_nontrivial_control
  exact ⟨⟨g,1,hg⟩⟩

instance groupSimple : IsSimpleGroup Group where
  eq_bot_or_eq_top_of_normal N hN := by
    letI := hN
    exact normal_subgroup_dichotomy N

theorem adjointOperator_injective : Function.Injective adjointOperator := by
  intro x y h
  apply innerEquiv.injective
  ext z
  change innerEquiv x z = innerEquiv y z
  simpa only [innerEquiv_apply, adjointOperator_apply] using DFunLike.congr_fun h z

/-- The previously earned nonzero bracket gives an actually nonconstant commutator curve. -/
theorem nontrivial_commutator_control : ∃ t s : ℝ,
    commutatorCurve cartanVector (expIdentity skewVector t) s ≠ 1 := by
  obtain ⟨t,ht⟩ := nonidentity_motion_control
  refine ⟨t, ?_⟩
  by_contra! h
  have he : (fun s => operator (commutatorCurve cartanVector (expIdentity skewVector t) s)) =
      fun _ : ℝ => (1 : Operator) := by funext s; simp only [h s, map_one]
  have hd := (commutatorCurve_strict_derivative cartanVector (expIdentity skewVector t)).hasDerivAt
  rw [he] at hd
  have hz := hd.unique (hasDerivAt_const (0 : ℝ) (1 : Operator))
  have hv : cartanVector - act (expIdentity skewVector t) cartanVector = 0 :=
    adjointOperator_injective (hz.trans (map_zero adjointOperator).symm)
  exact ht (sub_eq_zero.mp hv).symm

/-- Two earned exponentials in the actual identity component fail to commute. -/
theorem noncommuting_control : ∃ g h : Group, g * h ≠ h * g := by
  obtain ⟨t,s,hs⟩ := nontrivial_commutator_control
  refine ⟨expIdentity cartanVector s, expIdentity skewVector t, ?_⟩
  intro hc
  apply hs
  rw [commutatorCurve_eq, hc]
  simp only [mul_assoc, mul_inv_cancel, one_mul]

/-- The actual compact identity component has trivial center. -/
theorem center_eq_bot : Subgroup.center Group = ⊥ := by
  rcases normal_subgroup_dichotomy (Subgroup.center Group) with h | h
  · exact h
  · obtain ⟨g,k,hgk⟩ := noncommuting_control
    have hk : k ∈ Subgroup.center Group := by rw [h]; trivial
    exact False.elim (hgk (Subgroup.mem_center_iff.mp hk g))

/-- The identity element supplies no commutator direction. -/
theorem identity_commutator_control (x : Space) (t : ℝ) :
    commutatorCurve x 1 t = 1 := by
  rw [commutatorCurve_eq]
  simp

/-- Nontrivial connectedness excludes the trivial subgroup from being open. -/
theorem trivial_subgroup_not_open : ¬ IsOpen ((⊥ : Subgroup Group) : Set Group) := by
  intro ho
  have h := open_subgroup_eq_top ⊥ ho
  exact bot_ne_top h

#check normal_subgroup_dichotomy
#check groupSimple
#check center_eq_bot
#check noncommuting_control

assert_pure_kernel Group
assert_pure_kernel spaceSimple
assert_pure_kernel act
assert_pure_kernel act_one
assert_pure_kernel act_mul
assert_pure_kernel act_inv_apply
assert_pure_kernel act_injective
assert_pure_kernel expIdentity
assert_pure_kernel act_expIdentity
assert_pure_kernel differences
assert_pure_kernel differenceSpan
assert_pure_kernel difference_mem
assert_pure_kernel differenceSpan_invariant
assert_pure_kernel differenceSpan_lie
assert_pure_kernel differenceIdeal
assert_pure_kernel differenceSpan_ne_bot
assert_pure_kernel differences_span_top
assert_pure_kernel operator
assert_pure_kernel operator_apply
assert_pure_kernel operator_injective
assert_pure_kernel continuous_operator
assert_pure_kernel operator_lie
assert_pure_kernel open_of_parametrization
assert_pure_kernel expIdentity_zero
assert_pure_kernel expIdentity_neg
assert_pure_kernel expIdentity_conjugation
assert_pure_kernel operator_expIdentity
assert_pure_kernel commutatorCurve
assert_pure_kernel commutatorCurve_eq
assert_pure_kernel commutatorCurve_zero
assert_pure_kernel commutatorCurve_mem
assert_pure_kernel commutatorCurve_strict_derivative
assert_pure_kernel kernelGenerator
assert_pure_kernel kernelGenerator_adjoint
assert_pure_kernel strict_product_at_one
assert_pure_kernel normal_parametrization
assert_pure_kernel normal_isOpen
assert_pure_kernel open_subgroup_eq_top
assert_pure_kernel normal_subgroup_dichotomy
assert_pure_kernel groupNontrivial
assert_pure_kernel groupSimple
assert_pure_kernel adjointOperator_injective
assert_pure_kernel nontrivial_commutator_control
assert_pure_kernel noncommuting_control
assert_pure_kernel center_eq_bot
assert_pure_kernel identity_commutator_control
assert_pure_kernel trivial_subgroup_not_open

#print axioms differenceSpan_lie
#print axioms differences_span_top
#print axioms commutatorCurve_strict_derivative
#print axioms normal_parametrization
#print axioms normal_isOpen
#print axioms groupSimple
#print axioms noncommuting_control
#print axioms center_eq_bot
#print axioms trivial_subgroup_not_open
end PhysProof.E8GeckCompactGroupSimplicity
