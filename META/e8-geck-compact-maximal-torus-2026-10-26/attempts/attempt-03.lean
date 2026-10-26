import PhysProof.Algebra.LieGroup.E8GeckCompactTorus

/-!
# Maximality of the actual compact E8 torus

The target is maximality among connected abelian supergroups. The local chart
and the invariant Killing norm will identify small centralizing exponentials.
No global group-centralizer, rank or simply-connectedness assertion is assumed.
-/

noncomputable section
namespace PhysProof.E8GeckCompactMaximalTorus
open E8GeckCompactAutomorphism E8GeckCompactDerivation E8GeckCompactExponential
open E8GeckCompactCartan E8GeckCompactTorus E8GeckCompactManifold
open E8GeckConstruction E8GeckCompactDual
open scoped Topology

/-- The actual subgroup constructed from eight circles. -/
def torusSubgroup : Subgroup IdentityAut := torusHom.range

theorem mem_torus_iff (g : IdentityAut) :
    g ∈ torusSubgroup ↔ ∃ a : Fin 8 → ℝ, cartanExp a = g := by
  change g ∈ Set.range torusHom ↔ g ∈ Set.range cartanExp
  rw [torus_range]

theorem torus_commutes {g h : IdentityAut} (hg : g ∈ torusSubgroup)
    (hh : h ∈ torusSubgroup) : g*h = h*g := by
  obtain ⟨s, rfl⟩ := hg
  obtain ⟨t, rfl⟩ := hh
  rw [← map_mul, ← map_mul]
  exact congrArg torusHom (mul_comm s t)

/-- Connectedness belongs to the actual subgroup with its induced topology. -/
theorem torus_connected : ConnectedSpace torusSubgroup := by
  have h : IsConnected (Set.range cartanExp) := isConnected_range continuous_cartanExp
  rw [← torus_range] at h
  exact Subtype.connectedSpace h

theorem torus_closed : IsClosed (torusSubgroup : Set IdentityAut) :=
  torus_closedEmbedding.isClosed_range

/-- The half-turn makes the connected torus nontrivial. -/
theorem torus_ne_bot : torusSubgroup ≠ ⊥ := by
  intro h
  have hm : torusHom (Multiplicative.ofAdd (projection (Pi.single 2 Real.pi))) ∈
      torusSubgroup := ⟨_, rfl⟩
  rw [h, Subgroup.mem_bot] at hm
  exact torus_half_turn_control hm

/-- The actual nonabelian ambient group is strictly larger than this torus. -/
theorem torus_ne_top : torusSubgroup ≠ ⊤ := by
  intro h
  apply E8GeckCompactSimple.compactSimple.non_abelian
  intro g k
  apply torus_commutes
  · rw [h]; trivial
  · rw [h]; trivial

/-- Exponentiate a vector in the named Killing norm. -/
def expVector (x : Space) : IdentityAut :=
  ⟨expAut (innerEquiv x) 1, expAut_mem_identityComponent _ _⟩

theorem inner_model (X : Model) : innerEquiv (modelEquiv X) =
    E8GeckCompactLocalSlice.kernelDerivation X := innerEquiv.apply_symm_apply _

theorem exponential_model (X : Model) : exponential X = expVector (modelEquiv X) := by
  apply Subtype.ext
  change expAut (E8GeckCompactLocalSlice.kernelDerivation X) 1 =
    expAut (innerEquiv (modelEquiv X)) 1
  rw [inner_model]

theorem exponential_model_symm (x : Space) :
    exponential (modelEquiv.symm x) = expVector x := by
  rw [exponential_model, modelEquiv.apply_symm_apply]

theorem expVector_cartan (a : Fin 8 → ℝ) : expVector (cartanLinear a) = cartanExp a := rfl

/-- The actual exponential is injective on a sufficiently small Killing-norm ball. -/
theorem local_exp_injective : ∃ r : ℝ, 0 < r ∧
    ∀ x y : Space, ‖x‖ < r → ‖y‖ < r → expVector x = expVector y → x = y := by
  have ho : IsOpen (modelEquiv.symm ⁻¹' identityChart.target) :=
    identityChart.open_target.preimage modelEquiv.symm.continuous
  have h0 : (0 : Space) ∈ modelEquiv.symm ⁻¹' identityChart.target := by
    simpa only [Set.mem_preimage, map_zero] using zero_mem_identityChart_target
  obtain ⟨r, hr, hball⟩ := Metric.isOpen_iff.mp ho 0 h0
  refine ⟨r, hr, ?_⟩
  intro x y hx hy hxy
  apply modelEquiv.symm.injective
  apply identityChart.symm.injOn
    (hball (by simpa only [Metric.mem_ball, dist_zero_right] using hx))
    (hball (by simpa only [Metric.mem_ball, dist_zero_right] using hy))
  change exponential (modelEquiv.symm x) = exponential (modelEquiv.symm y)
  rw [exponential_model_symm, exponential_model_symm, hxy]

/-- Every actual Cartan direction exponentiates into the constructed torus. -/
theorem expVector_mem_of_cartan {x : Space} (hx : toCompact x ∈ compactCartan) :
    expVector x ∈ torusSubgroup := by
  obtain ⟨h, hh⟩ := hx
  apply (mem_torus_iff _).mpr
  refine ⟨coordinates.symm h, ?_⟩
  rw [← expVector_cartan]
  congr 1
  apply toCompact.injective
  change toCompact (toCompact.symm (embedding (coordinates (coordinates.symm h)))) = _
  rw [toCompact.apply_symm_apply, coordinates.apply_symm_apply]
  exact hh

/-- Every coroot line is contained in the actual torus at every real parameter. -/
theorem coroot_exp_mem (h : Cartan) (t : ℝ) :
    expVector (t • toCompact.symm (embedding h)) ∈ torusSubgroup := by
  apply expVector_mem_of_cartan
  rw [map_smul, toCompact.apply_symm_apply]
  exact compactCartan.smul_mem t ⟨h, rfl⟩

/-- The vector exponential along a line is the previously earned one-parameter group. -/
theorem expVector_line (x : Space) (t : ℝ) :
    (expVector (t • x)).val = expAut (innerEquiv x) t := by
  apply Subtype.ext
  apply Units.ext
  change expOperator (innerEquiv (t • x)) 1 = expOperator (innerEquiv x) t
  rw [expOperator, expOperator, one_smul, map_smul]
  congr 1
  ext z

/-- A vector fixed by the whole torus centralizes the actual compact Cartan. -/
theorem cartan_of_fixed {x : Space}
    (hx : ∀ g ∈ torusSubgroup, equiv g.val x = x) : toCompact x ∈ compactCartan := by
  apply (self_centralizer _).mp
  intro h
  let y := toCompact.symm (embedding h)
  have he (t : ℝ) : expOperator (innerEquiv y) t x = x := by
    have ht := hx (expVector (t • y)) (coroot_exp_mem h t)
    rw [expVector_line] at ht
    exact ht
  have hd := hasDerivAt_expOperator_apply (innerEquiv y) x 0
  have hz := hd.unique (by simpa only [he] using (hasDerivAt_const (0 : ℝ) x))
  simp only [expOperator_zero, ContinuousLinearMap.one_apply, innerEquiv_apply] at hz
  have hb : ⁅embedding h, toCompact x⁆ = 0 := by
    have hv := congrArg toCompact hz
    rw [toCompact.map_lie, map_zero] at hv
    simpa only [y, toCompact.apply_symm_apply] using hv
  rw [← lie_skew, hb, neg_zero]

/-- The fixed-vector space of the constructed torus is exactly the actual compact Cartan. -/
theorem torus_fixed_iff (x : Space) :
    (∀ g ∈ torusSubgroup, equiv g.val x = x) ↔ toCompact x ∈ compactCartan := by
  refine ⟨cartan_of_fixed, ?_⟩
  intro hx g hg
  obtain ⟨h, hh⟩ := hx
  have hh' : embedding h = toCompact x := hh
  obtain ⟨a, rfl⟩ := (mem_torus_iff g).mp hg
  apply toCompact.injective
  have he := cartanAction_fixes (coordinates a) h 1
  change toCompact (expOperator (innerEquiv (cartanLinear a)) 1
    (toCompact.symm (embedding h))) = embedding h at he
  rw [hh', toCompact.symm_apply_apply] at he
  exact he

/-- Conjugation of the genuine exponential in the actual identity component. -/
theorem expVector_conjugation (g : IdentityAut) (x : Space) :
    expVector (equiv g.val x) = g * expVector x * g⁻¹ := by
  apply Subtype.ext
  exact expAut_conjugation g.val x 1

/-- Local injectivity and the invariant norm turn group centralization into Cartan membership. -/
theorem small_centralizing_exp : ∃ r : ℝ, 0 < r ∧ ∀ x : Space, ‖x‖ < r →
    (∀ g ∈ torusSubgroup, g * expVector x = expVector x * g) →
      expVector x ∈ torusSubgroup := by
  obtain ⟨r, hr, hinj⟩ := local_exp_injective
  refine ⟨r, hr, fun x hx hc => expVector_mem_of_cartan (cartan_of_fixed ?_)⟩
  intro g hg
  apply hinj _ _ (by simpa only [equiv_norm] using hx) hx
  rw [expVector_conjugation, hc g hg, mul_inv_cancel_right]

/-- Nearby elements of the actual group centralizing the torus already lie in the torus. -/
theorem local_centralizer : ∃ U ∈ 𝓝 (1 : IdentityAut), ∀ g ∈ U,
    (∀ t ∈ torusSubgroup, t*g = g*t) → g ∈ torusSubgroup := by
  obtain ⟨r, hr, hsmall⟩ := small_centralizing_exp
  have hc : ContinuousAt (fun g : IdentityAut => modelEquiv (identityChart g)) 1 :=
    modelEquiv.continuous.continuousAt.comp
      (identityChart.continuousAt one_mem_identityChart_source)
  have hn : ∀ᶠ g : IdentityAut in 𝓝 1, ‖modelEquiv (identityChart g)‖ < r :=
    Filter.Tendsto.eventually_lt_const
      (by simpa only [identityChart_one, map_zero, norm_zero] using hr) hc.norm
  refine ⟨identityChart.source ∩ {g | ‖modelEquiv (identityChart g)‖ < r},
    Filter.inter_mem (identityChart.open_source.mem_nhds one_mem_identityChart_source) hn, ?_⟩
  intro g hg hcomm
  have he : expVector (modelEquiv (identityChart g)) = g :=
    (exponential_model _).symm.trans (identityChart.left_inv hg.1)
  rw [← he]
  apply hsmall _ hg.2
  intro t ht
  rw [he]
  exact hcomm t ht

/-- Any connected abelian subgroup containing the actual eight-circle torus equals it. -/
theorem maximal_connected_abelian (H : Subgroup IdentityAut) [ConnectedSpace H]
    (hTH : torusSubgroup ≤ H)
    (hcomm : ∀ g ∈ H, ∀ h ∈ H, g*h = h*g) : H = torusSubgroup := by
  let N : Subgroup H := torusSubgroup.comap H.subtype
  obtain ⟨U, hU, hlocal⟩ := local_centralizer
  have hN : (N : Set H) ∈ 𝓝 (1 : H) := by
    have hp : Subtype.val ⁻¹' U ∈ 𝓝 (1 : H) :=
      continuous_subtype_val.continuousAt.preimage_mem_nhds hU
    apply Filter.mem_of_superset hp
    intro g hg
    exact hlocal g.val hg (fun t ht => hcomm t (hTH ht) g.val g.property)
  have ho : IsOpen (N : Set H) := N.isOpen_of_mem_nhds hN
  have htop : N = ⊤ := by
    apply SetLike.coe_injective
    exact (show IsClopen (N : Set H) from ⟨N.isClosed_of_isOpen ho, ho⟩).eq_univ
      ⟨1, N.one_mem⟩
  apply le_antisymm _ hTH
  intro g hg
  have hm : (⟨g,hg⟩ : H) ∈ N := by rw [htop]; trivial
  exact hm

/-- The maximality statement applies to the constructed nontrivial connected subgroup itself. -/
theorem torus_maximal_control :
    ∀ H : Subgroup IdentityAut, ConnectedSpace H → torusSubgroup ≤ H →
      (∀ g ∈ H, ∀ h ∈ H, g*h = h*g) → H = torusSubgroup := by
  intro H hH hTH hc
  letI := hH
  exact maximal_connected_abelian H hTH hc

/-- A strictly larger connected subgroup must contain a noncommuting pair. -/
theorem larger_connected_nonabelian (H : Subgroup IdentityAut) [ConnectedSpace H]
    (hTH : torusSubgroup < H) : ∃ g ∈ H, ∃ h ∈ H, g*h ≠ h*g := by
  by_contra! hc
  exact hTH.ne (maximal_connected_abelian H hTH.le hc).symm

/-- The proper torus is not an open subgroup of the connected actual E8 group. -/
theorem torus_not_open : ¬ IsOpen (torusSubgroup : Set IdentityAut) := by
  intro ho
  apply torus_ne_top
  apply SetLike.coe_injective
  exact (show IsClopen (torusSubgroup : Set IdentityAut) from
    ⟨torusSubgroup.isClosed_of_isOpen ho, ho⟩).eq_univ ⟨1,torusSubgroup.one_mem⟩

#check torus_fixed_iff
#check local_centralizer
#check maximal_connected_abelian
example : torusSubgroup ≠ ⊥ ∧ torusSubgroup ≠ ⊤ := ⟨torus_ne_bot, torus_ne_top⟩
example : ConnectedSpace torusSubgroup := torus_connected
assert_pure_kernel torusSubgroup
assert_pure_kernel mem_torus_iff
assert_pure_kernel torus_commutes
assert_pure_kernel torus_connected
assert_pure_kernel torus_closed
assert_pure_kernel torus_ne_bot
assert_pure_kernel torus_ne_top
assert_pure_kernel expVector
assert_pure_kernel inner_model
assert_pure_kernel exponential_model
assert_pure_kernel exponential_model_symm
assert_pure_kernel expVector_cartan
assert_pure_kernel local_exp_injective
assert_pure_kernel expVector_mem_of_cartan
assert_pure_kernel coroot_exp_mem
assert_pure_kernel expVector_line
assert_pure_kernel cartan_of_fixed
assert_pure_kernel torus_fixed_iff
assert_pure_kernel expVector_conjugation
assert_pure_kernel small_centralizing_exp
assert_pure_kernel local_centralizer
assert_pure_kernel maximal_connected_abelian
assert_pure_kernel torus_maximal_control
assert_pure_kernel larger_connected_nonabelian
assert_pure_kernel torus_not_open
#print axioms torus_connected
#print axioms torus_ne_bot
#print axioms torus_ne_top
#print axioms torus_fixed_iff
#print axioms local_exp_injective
#print axioms local_centralizer
#print axioms maximal_connected_abelian
#print axioms larger_connected_nonabelian
#print axioms torus_not_open
end PhysProof.E8GeckCompactMaximalTorus
