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
  rfl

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

#check local_exp_injective
#check cartan_of_fixed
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
#print axioms local_exp_injective
#print axioms cartan_of_fixed
end PhysProof.E8GeckCompactMaximalTorus
