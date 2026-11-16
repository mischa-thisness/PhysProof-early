import PhysProof.Geometry.FiberBundle.GaugeQuotient
-- s1062 port (Lean 4.36-rc2), three changes, each marked `s1062 port` below:
-- (1) `open private` is Batteries syntax, no longer reached through the import above;
-- (2) `PrincipalBundle` gained the field `division_continuous` in s919 (the repair of the
--     refuted `gaugeElement_inv_continuous_axiom`), so the Finding B counter-model is no
--     longer a `PrincipalBundle`. It is retargeted to the tree's frozen s918 field set
--     `GaugeInvRefutation.PrincipalBundleWithoutDivision` / `GaugeTransformationWithoutDivision`,
--     and `not_admissible_concrete` moves to `probeUnitBundle` over the same group;
-- (3) `show T from e` now elaborates to a `have` that `group` cannot see through, so three
--     `group` calls are replaced by group identities stated on plain `Equiv.Perm ℚ`.
import Batteries.Tactic.OpenPrivate
import PhysProof.Geometry.FiberBundle.LocalTriviality

/-!
# s919 gauge-positive: which carriers of `gaugeElement_inv_continuous_axiom` need it?

Live carriers (GaugeCarriers.lean): `GaugeTransformation.inv'`,
`instGroupGaugeTransformation`, `gaugeEquivalent_equiv`,
`gaugeOrbit_eq_of_gaugeEquivalent`, `gribov_hypothesis_is_necessary` (all
GaugeTransformation.lean), `gaugeSetoid`, `GaugeQuotientSpace` (GaugeQuotient.lean),
plus the s919 live refutation `gaugeElement_inv_continuous_axiom_yields_false`.

Finding A. `ConnectionForm G P M PB` is a SUBSINGLETON (indeed `Unique`): the placeholder
`reproduces_fundamental` + `linear_in_coords` force `ω.form.apply q v = ⟨v.coords⟩` for
every `ω`. Hence `GaugeEquivalent` is the total relation and every orbit/quotient result
is provable without any inverse, so the five orbit-level carriers do NOT need the axiom
(re-proved below against their exact statements, axiom-free).

Finding B. `inv'` and the `Group` instance DO need inverse continuity: in the s919
counter-model the gauge transformation `p ↦ p σ⁻¹` has no left inverse among gauge
transformations, so no group structure whose product is composition exists.

Finding C. Because every topology admits a continuous gauge slice (Finding A), the
repaired `gribov_no_global_gauge_axiom` is equivalent to
`¬ GribovAdmissibleTopology τ` for every τ whenever `G` is non-abelian. It is consistent
(model: the opaque predicate is `fun _ => False`, the only model at non-abelian `G`), but
it does not state Singer's theorem.
-/

set_option autoImplicit false

open PhysProof

open private gribov_no_global_gauge_axiom from PhysProof.Geometry.FiberBundle.GaugeTransformation

namespace GaugeCarrierRepairs

variable {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
variable {P M : Type*} [TopologicalSpace P] [MulAction G P] [TopologicalSpace M]
variable {PB : PrincipalBundle G P M}

/-! ### Finding A: the placeholder connection space is a subsingleton -/

theorem connectionForm_apply_eq (ω : ConnectionForm G P M PB) (q : P) (v : TangentData P) :
    ω.form.apply q v = ⟨v.coords⟩ := by
  rw [ω.form_apply_basePoint_indep q v]
  exact ω.reproduces_fundamental ⟨v.coords⟩ q

theorem connectionForm_subsingleton : Subsingleton (ConnectionForm G P M PB) :=
  ⟨fun ω₁ ω₂ => ConnectionForm.ext' _ _ (LieAlgValued1Form.ext' _ _
    (funext fun q => funext fun v =>
      (connectionForm_apply_eq ω₁ q v).trans (connectionForm_apply_eq ω₂ q v).symm))⟩

/-- And it is inhabited, for every principal bundle. -/
noncomputable def theConnection (PB : PrincipalBundle G P M) : ConnectionForm G P M PB where
  form := { apply := fun _ v => ⟨v.coords⟩, linear_in_coords := fun _ _ _ => rfl }
  reproduces_fundamental := fun _ _ => rfl
  equivariant := fun _ _ _ => rfl

theorem gaugeEquivalent_total (ω₁ ω₂ : ConnectionForm G P M PB) : GaugeEquivalent ω₁ ω₂ :=
  ⟨GaugeTransformation.one', (gaugeAction_one ω₁).trans
    (connectionForm_subsingleton.elim ω₁ ω₂)⟩

/-- `gaugeEquivalent_equiv`, re-proved without `gaugeElement_inv_continuous_axiom`. -/
theorem gaugeEquivalent_equiv' : Equivalence (@GaugeEquivalent G _ _ _ P M _ _ _ PB) :=
  ⟨fun ω => gaugeEquivalent_total ω ω, fun {_ _} _ => gaugeEquivalent_total _ _,
    fun {_ _ _} _ _ => gaugeEquivalent_total _ _⟩

theorem gaugeEquivalent_equiv_exact : type_of% @PhysProof.gaugeEquivalent_equiv := by
  intros; exact gaugeEquivalent_equiv'

/-- `gaugeOrbit_eq_of_gaugeEquivalent`, exact statement, without the axiom. -/
theorem gaugeOrbit_eq_of_gaugeEquivalent_exact :
    type_of% @PhysProof.gaugeOrbit_eq_of_gaugeEquivalent := by
  intros
  ext ω
  exact ⟨fun _ => gaugeEquivalent_total _ _, fun _ => gaugeEquivalent_total _ _⟩

/-- `gaugeSetoid` is the same object when rebuilt from the axiom-free proof
    (proof irrelevance), so the carrier is removable without changing any type. -/
example (PB : PrincipalBundle G P M) :
    gaugeSetoid PB = ⟨GaugeEquivalent, gaugeEquivalent_equiv'⟩ := rfl

example (PB : PrincipalBundle G P M) :
    GaugeQuotientSpace PB = @Quotient (ConnectionForm G P M PB)
      ⟨GaugeEquivalent, gaugeEquivalent_equiv'⟩ := rfl

/-- The gauge quotient has exactly one point. -/
theorem gaugeQuotient_subsingleton (PB : PrincipalBundle G P M) :
    Subsingleton (GaugeQuotientSpace PB) :=
  ⟨fun a b => Quotient.inductionOn₂ (s₁ := gaugeSetoid PB) (s₂ := gaugeSetoid PB) a b
    fun ω₁ ω₂ => Quotient.sound (gaugeEquivalent_total ω₁ ω₂)⟩

/-! ### Finding C: every topology admits a continuous gauge slice -/

/-- For EVERY topology τ on the connection space there is a continuous gauge slice
    (`Set.univ`, selection map `id`). Axiom-free. -/
theorem continuousGaugeSlice_exists (τ : TopologicalSpace (ConnectionForm G P M PB)) :
    ∃ S : Set (ConnectionForm G P M PB), IsContinuousGaugeSlice τ S := by
  refine ⟨Set.univ, ?_, id, fun ω => ⟨Set.mem_univ _, gaugeEquivalent_total _ _⟩,
    continuous_id⟩
  intro ω
  exact ⟨ω, ⟨Set.mem_univ _, gaugeEquivalent_total _ _⟩,
    fun ω' _ => connectionForm_subsingleton.elim _ _⟩

/-- `gribov_hypothesis_is_necessary`, exact statement, without the axiom. -/
theorem gribov_hypothesis_is_necessary_exact :
    type_of% @PhysProof.gribov_hypothesis_is_necessary := by
  intros
  exact ⟨⊥, continuousGaugeSlice_exists ⊥⟩

/-- **What the repaired Gribov axiom says**, axiom-free: its conclusion at τ holds iff
    τ is not admissible. -/
theorem gribov_statement_iff (τ : TopologicalSpace (ConnectionForm G P M PB)) :
    (GribovAdmissibleTopology τ → ¬ ∃ S, IsContinuousGaugeSlice τ S) ↔
      ¬ GribovAdmissibleTopology τ :=
  ⟨fun h hτ => h hτ (continuousGaugeSlice_exists τ), fun h hτ => (h hτ).elim⟩

/-- Live form: the repaired axiom pins `GribovAdmissibleTopology` to `False` at every
    topology, for every bundle of every non-abelian structure group. -/
theorem not_admissible_of_nonabelian (τ : TopologicalSpace (ConnectionForm G P M PB))
    (hG : ¬ ∀ g h : G, g * h = h * g) : ¬ GribovAdmissibleTopology τ :=
  fun hτ => gribov_no_global_gauge_axiom τ hτ hG (continuousGaugeSlice_exists τ)

/-- Hypothesis form of the axiom's statement, for an arbitrary predicate `A` in place of
    the opaque one, at fixed `G P M PB`: it holds iff `A` is everywhere false when `G` is
    non-abelian. So `A := fun _ => False` is a model, and the only one at non-abelian `G`. -/
theorem gribov_shape_iff (A : TopologicalSpace (ConnectionForm G P M PB) → Prop) :
    (∀ τ, A τ → (¬ ∀ g h : G, g * h = h * g) → ¬ ∃ S, IsContinuousGaugeSlice τ S) ↔
      ((¬ ∀ g h : G, g * h = h * g) → ∀ τ, ¬ A τ) :=
  ⟨fun h hG τ hA => h τ hA hG (continuousGaugeSlice_exists τ),
    fun h τ hA hG => ((h hG τ) hA).elim⟩

/-- The model `A := fun _ => False` satisfies the shape. -/
example : ∀ τ : TopologicalSpace (ConnectionForm G P M PB), (fun _ => False) τ →
    (¬ ∀ g h : G, g * h = h * g) → ¬ ∃ S, IsContinuousGaugeSlice τ S :=
  fun _ h => h.elim

/-- Statement copy checked against the private axiom. -/
example (τ : TopologicalSpace (ConnectionForm G P M PB)) (hτ : GribovAdmissibleTopology τ)
    (hG : ¬ ∀ g h : G, g * h = h * g) :
    ¬ ∃ S : Set (ConnectionForm G P M PB), IsContinuousGaugeSlice τ S :=
  gribov_no_global_gauge_axiom τ hτ hG

end GaugeCarrierRepairs

/-! ### Finding B: `inv'` and the Group instance genuinely need inverse continuity

Counter-model copied verbatim from META/s919-scope/gauge-refute/GaugeInvRefute.lean
(self-contained, so it does not depend on the in-flux working-tree copy). -/

namespace GaugeNoGroup

def G : Type := Equiv.Perm ℚ
instance : Group G := inferInstanceAs (Group (Equiv.Perm ℚ))
instance : TopologicalSpace G := ⊥
instance : DiscreteTopology G := ⟨rfl⟩

def P : Type := Equiv.Perm ℚ

def Htr : Set (Equiv.Perm ℚ) := {h | ∃ n : ℤ, ∀ x, h x = x + n}

def rmul (p : P) (h : Equiv.Perm ℚ) : P := (show Equiv.Perm ℚ from p) * h

instance : MulAction G P where
  smul g p := (show Equiv.Perm ℚ from g) * (show Equiv.Perm ℚ from p)
  one_smul p := one_mul (show Equiv.Perm ℚ from p)
  mul_smul g h p := mul_assoc (show Equiv.Perm ℚ from g) h p

instance topP : TopologicalSpace P where
  IsOpen U := ∀ x ∈ U, ∀ h ∈ Htr, rmul x h ∈ U
  isOpen_univ := fun _ _ _ _ => Set.mem_univ _
  isOpen_inter := fun _ _ hU hV x hx h hh => ⟨hU x hx.1 h hh, hV x hx.2 h hh⟩
  isOpen_sUnion := fun S hS x hx h hh => by
    obtain ⟨U, hUS, hxU⟩ := hx
    exact ⟨U, hUS, hS U hUS x hxU h hh⟩

theorem isOpen_P {U : Set P} : IsOpen U ↔ ∀ x ∈ U, ∀ h ∈ Htr, rmul x h ∈ U := Iff.rfl

def σ : Equiv.Perm ℚ where
  toFun x := 2 * x
  invFun x := x / 2
  left_inv x := by simp
  right_inv x := by simp only; ring

def τ : Equiv.Perm ℚ := Equiv.addRight 1

theorem σ_apply (x : ℚ) : σ x = 2 * x := rfl
theorem σ_inv_apply (x : ℚ) : σ⁻¹ x = x / 2 := rfl
theorem τ_apply (x : ℚ) : τ x = x + 1 := rfl
theorem τ_mem : τ ∈ Htr := ⟨1, fun x => by simp [τ_apply]⟩
theorem one_mem : (1 : Equiv.Perm ℚ) ∈ Htr := ⟨0, fun x => by simp⟩

theorem conj_mem {h : Equiv.Perm ℚ} (hh : h ∈ Htr) : σ * h * σ⁻¹ ∈ Htr := by
  obtain ⟨n, hn⟩ := hh
  refine ⟨2 * n, fun x => ?_⟩
  simp only [Equiv.Perm.mul_apply, σ_inv_apply, hn, σ_apply]
  push_cast; ring

theorem conj_not_mem : σ⁻¹ * τ * σ ∉ Htr := by
  rintro ⟨n, hn⟩
  have h0 := hn 0
  simp only [Equiv.Perm.mul_apply, σ_apply, τ_apply, σ_inv_apply] at h0
  norm_num at h0
  have h2 : ((2 * n : ℤ) : ℚ) = 1 := by push_cast; linarith
  have : 2 * n = 1 := by exact_mod_cast h2
  omega

-- s1062 port: `PrincipalBundle` now has `division_continuous`, which this counter-model
-- fails (the tree's own copy proves it: `GaugeInvRefutation.cexBundle_not_hasContinuousDivision`).
-- Retargeted to the tree's frozen s918 field set, which the tree states is the old
-- `PrincipalBundle` verbatim (`GaugeInvRefutation.principalBundleEquiv`).
noncomputable def PB : GaugeInvRefutation.PrincipalBundleWithoutDivision G P Unit where
  proj := fun _ => ()
  proj_continuous := continuous_const
  proj_surjective := fun _ => ⟨(1 : Equiv.Perm ℚ), rfl⟩
  action_continuous := by
    refine continuous_prod_of_discrete_left.mpr fun g => ?_
    refine continuous_def.mpr fun U hU => ?_
    rw [isOpen_P] at hU ⊢
    intro x hx h hh
    have := hU _ hx h hh
    simp only [Set.mem_preimage] at hx ⊢
    change (show Equiv.Perm ℚ from g) * ((show Equiv.Perm ℚ from x) * h) ∈ U
    change (show Equiv.Perm ℚ from g) * (show Equiv.Perm ℚ from x) * h ∈ U at this
    rwa [mul_assoc] at this
  action_preserves_fiber := fun _ _ => rfl
  action_free := fun p g hg => by
    change (show Equiv.Perm ℚ from g) * (show Equiv.Perm ℚ from p) = p at hg
    exact mul_eq_right.mp hg
  action_transitive := fun p q _ =>
    ⟨(show Equiv.Perm ℚ from q) * (show Equiv.Perm ℚ from p)⁻¹, by
      change (show Equiv.Perm ℚ from q) * (show Equiv.Perm ℚ from p)⁻¹ *
        (show Equiv.Perm ℚ from p) = q
      -- s1062 port: was `group`
      exact inv_mul_cancel_right (G := Equiv.Perm ℚ) q p⟩

-- s1062 port: was `GaugeTransformation PB` (see `PB`).
noncomputable def f : GaugeInvRefutation.GaugeTransformationWithoutDivision PB where
  toFun p := rmul p σ⁻¹
  continuous_toFun := by
    refine continuous_def.mpr fun U hU => ?_
    rw [isOpen_P] at hU ⊢
    intro x hx h hh
    simp only [Set.mem_preimage] at hx ⊢
    have := hU _ hx _ (conj_mem hh)
    change (show Equiv.Perm ℚ from x) * σ⁻¹ * (σ * h * σ⁻¹) ∈ U at this
    change (show Equiv.Perm ℚ from x) * h * σ⁻¹ ∈ U
    convert this using 1
    -- s1062 port: was `group`
    have hmul (a b c : Equiv.Perm ℚ) : a * c * b⁻¹ = a * b⁻¹ * (b * c * b⁻¹) := by group
    exact hmul x σ h
  covers_id := fun _ => rfl
  equivariant := fun p g => by
    change (show Equiv.Perm ℚ from g) * (show Equiv.Perm ℚ from p) * σ⁻¹ =
      (show Equiv.Perm ℚ from g) * ((show Equiv.Perm ℚ from p) * σ⁻¹)
    exact mul_assoc _ _ _

theorem rmul_σ_not_continuous : ¬ Continuous (fun p : P => rmul p σ) := by
  intro hc
  have hopen : IsOpen (show Set P from Htr) := by
    rw [isOpen_P]
    rintro x ⟨m, hm⟩ h ⟨n, hn⟩
    refine ⟨m + n, fun y => ?_⟩
    change (show Equiv.Perm ℚ from x) (h y) = y + ((m + n : ℤ) : ℚ)
    rw [hn, hm]; push_cast; ring
  have hpre := hc.isOpen_preimage _ hopen
  rw [isOpen_P] at hpre
  have hmem : (show P from (σ⁻¹ : Equiv.Perm ℚ)) ∈
      (fun p : P => rmul p σ) ⁻¹' (show Set P from Htr) := by
    simp only [Set.mem_preimage]
    change σ⁻¹ * σ ∈ Htr
    rw [inv_mul_cancel]; exact one_mem
  have := hpre _ hmem τ τ_mem
  simp only [Set.mem_preimage] at this
  exact conj_not_mem this

/-- `f` has no left inverse among gauge transformations of `PB`. -/
theorem no_left_inverse :
    ¬ ∃ g : GaugeInvRefutation.GaugeTransformationWithoutDivision PB,
      g.toFun ∘ f.toFun = id := by -- s1062 port: was `GaugeTransformation PB`
  rintro ⟨g, hg⟩
  apply rmul_σ_not_continuous
  have heq : g.toFun = fun p : P => rmul p σ := by
    funext q
    have h1 := congr_fun hg (rmul q σ)
    have h2 : f.toFun (rmul q σ) = q := by
      change (show Equiv.Perm ℚ from q) * σ * σ⁻¹ = q
      -- s1062 port: was `group`
      exact mul_inv_cancel_right (G := Equiv.Perm ℚ) q σ
    simp only [Function.comp, h2, id] at h1
    exact h1
  rw [← heq]
  exact g.continuous_toFun

/-- Hence NO group structure on `GaugeTransformation PB` with product = composition and
    unit = identity exists: the tree's `instGroupGaugeTransformation` genuinely needs
    inverse continuity (equivalently here, local triviality / division continuity). -/
-- s1062 port: `GaugeTransformation PB` → `GaugeTransformationWithoutDivision PB` (three places).
theorem no_group_with_comp
    (inst : Group (GaugeInvRefutation.GaugeTransformationWithoutDivision PB))
    (hmul : ∀ a b : GaugeInvRefutation.GaugeTransformationWithoutDivision PB,
      (a * b).toFun = a.toFun ∘ b.toFun)
    (hone : (1 : GaugeInvRefutation.GaugeTransformationWithoutDivision PB).toFun = id) :
    False :=
  no_left_inverse ⟨f⁻¹, by rw [← hmul, inv_mul_cancel, hone]⟩

end GaugeNoGroup

/-- The repaired Gribov axiom is not idle: at a concrete non-abelian structure group (the
    counter-model's `Perm ℚ`, discrete) it pins the opaque predicate to `False` at EVERY
    topology on the connection space. -/
-- s1062 port: the counter-model `PB` is no longer a `PrincipalBundle`; the same discrete,
-- non-abelian structure group `Perm ℚ` acting on itself over a point
-- (`PhysProof.probeUnitBundle`, LocalTriviality.lean) supplies the concrete bundle.
theorem GaugeNoGroup.not_admissible_concrete
    (τ' : TopologicalSpace (ConnectionForm GaugeNoGroup.G GaugeNoGroup.G Unit
      (probeUnitBundle (G := GaugeNoGroup.G)))) :
    ¬ GribovAdmissibleTopology τ' := by
  refine GaugeCarrierRepairs.not_admissible_of_nonabelian τ' ?_
  intro hcomm
  have h := congrArg (fun e : Equiv.Perm ℚ => e 0)
    (hcomm (show GaugeNoGroup.G from GaugeNoGroup.σ) (show GaugeNoGroup.G from GaugeNoGroup.τ))
  change GaugeNoGroup.σ (GaugeNoGroup.τ 0) = GaugeNoGroup.τ (GaugeNoGroup.σ 0) at h
  rw [GaugeNoGroup.σ_apply, GaugeNoGroup.τ_apply, GaugeNoGroup.τ_apply,
    GaugeNoGroup.σ_apply] at h
  norm_num at h

#print axioms GaugeNoGroup.not_admissible_concrete
#print axioms GaugeCarrierRepairs.connectionForm_subsingleton
#print axioms GaugeCarrierRepairs.gaugeEquivalent_total
#print axioms GaugeCarrierRepairs.gaugeEquivalent_equiv'
#print axioms GaugeCarrierRepairs.gaugeQuotient_subsingleton
#print axioms GaugeCarrierRepairs.continuousGaugeSlice_exists
#print axioms GaugeCarrierRepairs.gribov_statement_iff
#print axioms GaugeCarrierRepairs.not_admissible_of_nonabelian
#print axioms GaugeCarrierRepairs.gribov_shape_iff
#print axioms GaugeCarrierRepairs.theConnection
#print axioms GaugeCarrierRepairs.gaugeEquivalent_equiv_exact
#print axioms GaugeCarrierRepairs.gaugeOrbit_eq_of_gaugeEquivalent_exact
#print axioms GaugeCarrierRepairs.gribov_hypothesis_is_necessary_exact
#check @GaugeCarrierRepairs.gaugeEquivalent_equiv_exact
#check @GaugeCarrierRepairs.gribov_hypothesis_is_necessary_exact
#print axioms GaugeNoGroup.no_left_inverse
#print axioms GaugeNoGroup.no_group_with_comp
