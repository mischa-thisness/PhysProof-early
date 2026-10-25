import PhysProof.Algebra.LieGroup.EuclideanSpinNSS
import PhysProof.Algebra.LieGroup.SOConnectivity
import Mathlib.Topology.Algebra.Group.Quotient

/-!
# Compact simplicity of the actual Spin(10)

The continuous surjection from the actual Clifford Spin group to SO has the
proved finite kernel of scalar signs. SO simplicity gives a bottom-or-top
image for every connected closed normal Spin subgroup. A bottom image makes
the subgroup finite; a top image makes its quotient finite. Connectedness and
the existing T1 topologies remove the respective finite alternatives.

This is simplicity for connected closed normal subgroups, not abstract-group
simplicity. The nontrivial proper sign kernel is retained as a negative control.
The seven-field Spin(10) witness is explicit and is not a global instance.
No Spin10Model import or original axiom replacement occurs here.
-/

noncomputable section

namespace PhysProof.EuclideanSpin

open Filter
open scoped Topology

/-- The earned matrix action is continuous in the actual Spin topology. -/
theorem continuous_actionMatrix (n : ℕ) : Continuous (actionMatrix n) := by
  apply continuous_pi
  intro i
  apply continuous_pi
  intro j
  have hx : Continuous (fun _ : Spin n => (Pi.single j (1 : ℝ) : Fin n → ℝ)) :=
    continuous_const
  have hv := (continuous_vectorActionCLM n).clm_apply hx
  change Continuous (fun g : Spin n => vectorActionCLM n g (Pi.single j 1) i)
  exact (continuous_apply i).comp hv

/-- The actual surjection to SO is continuous; no section is assumed. -/
theorem continuous_toSpecialOrthogonal (n : ℕ) : Continuous (toSpecialOrthogonal n) :=
  (continuous_actionMatrix n).subtype_mk _

/-- Surjectivity of a normal subgroup's image leaves only finitely many actual
Spin cosets, represented by the proved two-element action kernel. -/
theorem spin_quotient_finite_of_image_eq_top {n : ℕ} (i : Fin n)
    (N : Subgroup (Spin n)) [N.Normal]
    (himage : N.map (toSpecialOrthogonal n) = ⊤) : Finite (Spin n ⧸ N) := by
  let f := toSpecialOrthogonal n
  have hker : (f.ker : Set (Spin n)).Finite := by
    rw [toSpecialOrthogonal_kernel_set i]
    exact (Set.finite_singleton (minusOne i)).insert 1
  letI : Finite f.ker := hker.to_subtype
  apply Finite.of_surjective (fun k : f.ker => QuotientGroup.mk' N (k : Spin n))
  intro q
  obtain ⟨g, rfl⟩ := QuotientGroup.mk'_surjective N q
  have hg : f g ∈ N.map f := by rw [himage]; exact Subgroup.mem_top _
  obtain ⟨a, ha, he⟩ := Subgroup.mem_map.mp hg
  refine ⟨⟨a⁻¹ * g, MonoidHom.mem_ker.mpr ?_⟩, ?_⟩
  · rw [map_mul, map_inv, he, inv_mul_cancel]
  · have haq : QuotientGroup.mk' N a = 1 := (QuotientGroup.eq_one_iff a).mpr ha
    change QuotientGroup.mk' N (a⁻¹ * g) = QuotientGroup.mk' N g
    rw [map_mul, map_inv, haq, inv_one, one_mul]

/-- The actual Spin group has no proper nontrivial connected closed normal
subgroups in the dimensions where the earned SO simplicity theorem applies. -/
theorem spin_connected_closed_normal_eq_bot_or_top {n : ℕ}
    (hn : 3 ≤ n) (h4 : n ≠ 4) (N : Subgroup (Spin n)) (hN : N.Normal)
    (hclosed : IsClosed (N : Set (Spin n))) (hconnected : ConnectedSpace N) :
    N = ⊥ ∨ N = ⊤ := by
  let f := toSpecialOrthogonal n
  letI : N.Normal := hN
  letI : T2Space (SpecialOrthogonalGroup n) := (SOSimple n hn h4).t2
  letI : ConnectedSpace (Spin n) := spin_connected_of_two_le (by omega)
  have hf : Continuous f := continuous_toSpecialOrthogonal n
  have hsurj : Function.Surjective f := toSpecialOrthogonal_surjective n
  have hnormal : (N.map f).Normal := hN.map f hsurj
  have hconnset : IsConnected (N : Set (Spin n)) :=
    isConnected_iff_connectedSpace.mpr hconnected
  have hmapconn : ConnectedSpace (N.map f) := by
    apply isConnected_iff_connectedSpace.mp
    rw [Subgroup.coe_map]
    exact hconnset.image f hf.continuousOn
  have hmapclosed : IsClosed (N.map f : Set (SpecialOrthogonalGroup n)) := by
    rw [Subgroup.coe_map]
    exact (hclosed.isCompact.image hf).isClosed
  have hcases := (SOSimple n hn h4).simple (N.map f) hnormal hmapclosed hmapconn
  rcases hcases with hbot | htop
  · left
    have hle : N ≤ f.ker := (Subgroup.map_eq_bot_iff N).mp hbot
    have hker : (f.ker : Set (Spin n)).Finite := by
      rw [toSpecialOrthogonal_kernel_set ⟨0, by omega⟩]
      exact (Set.finite_singleton (minusOne (⟨0, by omega⟩ : Fin n))).insert 1
    have hfin : (N : Set (Spin n)).Finite := hker.subset hle
    apply (Subgroup.eq_bot_iff_forall N).mpr
    intro g hg
    by_contra hne
    have hnt : (N : Set (Spin n)).Nontrivial :=
      ⟨1, N.one_mem, g, hg, fun h => hne h.symm⟩
    exact (hconnset.isPreconnected.infinite_of_nontrivial hnt) hfin
  · right
    letI : Finite (Spin n ⧸ N) :=
      spin_quotient_finite_of_image_eq_top ⟨0, by omega⟩ N htop
    letI : T1Space (Spin n ⧸ N) := QuotientGroup.t1Space_iff.mpr hclosed
    haveI : ConnectedSpace (Spin n ⧸ N) :=
      (QuotientGroup.mk'_surjective N).connectedSpace QuotientGroup.continuous_mk
    exact QuotientGroup.subgroup_eq_top_of_subsingleton N
      PreconnectedSpace.trivial_of_discrete

/-- All seven original compact-simple fields, proved for the actual Spin(10).
This named witness does not install another global instance. -/
theorem spin10_compactSimple : CompactSimpleLieGroup (Spin 10) where
  topGroup := spinTopologicalGroup 10
  compact := spinCompactSpace 10
  connected := spin_connected_of_two_le (by decide)
  t2 := spinT2Space 10
  non_abelian := spin10_not_commutative
  simple := spin_connected_closed_normal_eq_bot_or_top (by decide) (by decide)
  noSmallSubgroups := spin10_noSmallSubgroups

/-- The sign kernel remains nontrivial and proper, refuting abstract-group
simplicity while respecting the connected-closed-normal simplicity statement. -/
theorem spin10_kernel_nontrivial_proper_control :
    (toSpecialOrthogonal 10).ker ≠ ⊥ ∧ (toSpecialOrthogonal 10).ker ≠ ⊤ ∧
      ((toSpecialOrthogonal 10).ker : Set (Spin 10)) = {1, minusOne 0} := by
  have hm : minusOne (0 : Fin 10) ∈ (toSpecialOrthogonal 10).ker := by
    rw [toSpecialOrthogonal_kernel]
    exact (positive_dimensional_kernel_distinct 0).1
  refine ⟨?_, ?_, toSpecialOrthogonal_kernel_set 0⟩
  · intro h
    rw [h, Subgroup.mem_bot] at hm
    exact minusOne_ne_one 0 hm
  · intro h
    have hcases (g : Spin 10) : g = 1 ∨ g = minusOne 0 := by
      apply (mem_vectorAction_kernel_iff 0 g).mp
      rw [← toSpecialOrthogonal_kernel, h]
      exact Subgroup.mem_top _
    apply spin10_not_commutative
    intro g k
    rcases hcases g with rfl | rfl <;> rcases hcases k with rfl | rfl <;> simp

/-- The actual nontrivial finite kernel does not satisfy the connectedness premise. -/
theorem spin10_kernel_not_connected_control :
    ¬ ConnectedSpace ((toSpecialOrthogonal 10).ker) := by
  intro hc
  have hp := (isConnected_iff_connectedSpace.mpr hc).isPreconnected
  have hfin : ((toSpecialOrthogonal 10).ker : Set (Spin 10)).Finite := by
    rw [toSpecialOrthogonal_kernel_set 0]
    exact (Set.finite_singleton (minusOne (0 : Fin 10))).insert 1
  have hnt : ((toSpecialOrthogonal 10).ker : Set (Spin 10)).Nontrivial := by
    rw [toSpecialOrthogonal_kernel_set 0]
    exact ⟨1, by simp, minusOne 0, by simp, (minusOne_ne_one 0).symm⟩
  exact hp.infinite_of_nontrivial hnt hfin

/-- Both extreme normal subgroups instantiate the genuine topological premises. -/
theorem spin10_extreme_subgroups_control :
    IsClosed ((⊥ : Subgroup (Spin 10)) : Set (Spin 10)) ∧
      ConnectedSpace (⊥ : Subgroup (Spin 10)) ∧
      IsClosed ((⊤ : Subgroup (Spin 10)) : Set (Spin 10)) ∧
      ConnectedSpace (⊤ : Subgroup (Spin 10)) := by
  refine ⟨?_, inferInstance, ?_, ?_⟩
  · simpa only [Subgroup.coe_bot] using (isClosed_singleton : IsClosed ({1} : Set (Spin 10)))
  · simpa only [Subgroup.coe_top] using (isClosed_univ : IsClosed (Set.univ : Set (Spin 10)))
  · apply isConnected_iff_connectedSpace.mp
    simpa only [Subgroup.coe_top] using (isConnected_univ : IsConnected (Set.univ : Set (Spin 10)))

#check continuous_toSpecialOrthogonal
#check spin_connected_closed_normal_eq_bot_or_top
#check spin10_compactSimple
example : CompactSimpleLieGroup (Spin 10) := spin10_compactSimple
example : ¬ ∀ g h : Spin 10, g * h = h * g := spin10_compactSimple.non_abelian

assert_pure_kernel PhysProof.SOSimple
assert_pure_kernel continuous_actionMatrix
assert_pure_kernel continuous_toSpecialOrthogonal
assert_pure_kernel spin_quotient_finite_of_image_eq_top
assert_pure_kernel spin_connected_closed_normal_eq_bot_or_top
assert_pure_kernel spin10_compactSimple
assert_pure_kernel spin10_kernel_nontrivial_proper_control
assert_pure_kernel spin10_kernel_not_connected_control
assert_pure_kernel spin10_extreme_subgroups_control

#print axioms PhysProof.SOSimple
#print axioms spin_connected_closed_normal_eq_bot_or_top
#print axioms spin10_compactSimple
#print axioms spin10_kernel_nontrivial_proper_control

end PhysProof.EuclideanSpin
