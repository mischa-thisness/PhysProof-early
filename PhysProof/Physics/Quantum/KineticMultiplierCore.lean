import PhysProof.Physics.Quantum.KineticResolvent

/-!
# Schwartz graph density for the maximal kinetic multiplier

The bounded map `g ↦ (B g, g - B g)`, where `B = (1 + M)⁻¹`, parametrizes
the graph of the maximal kinetic multiplier. Its values on embedded Schwartz
functions lie in the Schwartz test graph. Density of the embedding and
continuity of this map therefore give density of the test graph.

PLAIN: Approximating the input to a bounded inverse approximates both a
vector and its kinetic output at once. This is the extra requirement a core
must meet beyond ordinary density of test functions.
PLG confidence: 94 — the two outputs converge together in the product Hilbert space.
-/
noncomputable section
namespace PhysProof.HydrogenForm
open MeasureTheory CoulombAtom

def kineticMultiplier : UnboundedOperator CoulombHilbert :=
  UnboundedOperator.unbdMulUO (μ := volume) kineticSymbol_measurable

theorem kineticInverseSymbol_action (p : Space) :
    kineticSymbol p * kineticInverseSymbol p = 1 - kineticInverseSymbol p := by
  calc
    _ = (1 + kineticSymbol p) * kineticInverseSymbol p - kineticInverseSymbol p := by ring
    _ = _ := by rw [kineticInverseSymbol_cancel]

theorem kineticInverse_action_ae (g : CoulombHilbert) :
    (fun p => kineticSymbol p * (kineticInverse g : Space → ℂ) p) =ᵐ[volume]
      (g - kineticInverse g : CoulombHilbert) := by
  filter_upwards [UnboundedOperator.mulL2_coeFn kineticInverseSymbol_measurable
    (Filter.Eventually.of_forall kineticInverseSymbol_norm_le) zero_le_one g,
    Lp.coeFn_sub g (kineticInverse g)] with p hb hs
  change (kineticInverse g : Space → ℂ) p = kineticInverseSymbol p * (g : Space → ℂ) p at hb
  rw [hs, Pi.sub_apply, hb, ← mul_assoc, kineticInverseSymbol_action]
  ring

theorem kineticInverse_mem_domain (g : CoulombHilbert) :
    kineticInverse g ∈ kineticMultiplier.domain := by
  exact (memLp_congr_ae (kineticInverse_action_ae g)).mpr (Lp.memLp _)

theorem kineticInverse_action (g : CoulombHilbert) :
    kineticMultiplier.toFun ⟨kineticInverse g, kineticInverse_mem_domain g⟩ =
      g - kineticInverse g := by
  apply Lp.ext
  exact (UnboundedOperator.unbdMulOp_coeFn
    ⟨kineticInverse g, kineticInverse_mem_domain g⟩).trans (kineticInverse_action_ae g)

theorem kineticInverse_left (g : kineticMultiplier.domain) :
    kineticInverse ((g : CoulombHilbert) + kineticMultiplier.toFun g) = g := by
  apply Lp.ext
  filter_upwards [UnboundedOperator.mulL2_coeFn kineticInverseSymbol_measurable
    (Filter.Eventually.of_forall kineticInverseSymbol_norm_le) zero_le_one
    ((g : CoulombHilbert) + kineticMultiplier.toFun g),
    Lp.coeFn_add (g : CoulombHilbert) (kineticMultiplier.toFun g),
    UnboundedOperator.unbdMulOp_coeFn g] with p hb ha hm
  change (kineticInverse ((g : CoulombHilbert) + kineticMultiplier.toFun g) : Space → ℂ) p =
    kineticInverseSymbol p *
      (((g : CoulombHilbert) + kineticMultiplier.toFun g : CoulombHilbert) : Space → ℂ) p at hb
  change (kineticMultiplier.toFun g : Space → ℂ) p =
    kineticSymbol p * (g : CoulombHilbert) p at hm
  rw [hb, ha, Pi.add_apply, hm]
  calc
    _ = ((1 + kineticSymbol p) * kineticInverseSymbol p) * (g : CoulombHilbert) p := by ring
    _ = _ := by rw [kineticInverseSymbol_cancel, one_mul]

def kineticGraphParam : CoulombHilbert →L[ℂ] (CoulombHilbert × CoulombHilbert) :=
  kineticInverse.prod (ContinuousLinearMap.id ℂ CoulombHilbert - kineticInverse)

theorem kineticGraphParam_range : Set.range kineticGraphParam =
    (kineticMultiplier.graph : Set (CoulombHilbert × CoulombHilbert)) := by
  ext p
  constructor
  · rintro ⟨g, rfl⟩
    refine ⟨⟨kineticInverse g, kineticInverse_mem_domain g⟩, ?_⟩
    exact Prod.ext rfl (kineticInverse_action g)
  · rintro ⟨g, rfl⟩
    refine ⟨(g : CoulombHilbert) + kineticMultiplier.toFun g, ?_⟩
    change (kineticInverse ((g : CoulombHilbert) + kineticMultiplier.toFun g),
      (g : CoulombHilbert) + kineticMultiplier.toFun g -
        kineticInverse ((g : CoulombHilbert) + kineticMultiplier.toFun g)) = _
    rw [kineticInverse_left]
    exact Prod.ext rfl (by abel)

theorem kineticSymbol_temperate : kineticSymbol.HasTemperateGrowth := by
  unfold kineticSymbol
  fun_prop

def kineticSymbolTest (f : SchwartzMap Space ℂ) : SchwartzMap Space ℂ :=
  SchwartzMap.smulLeftCLM ℂ kineticSymbol f

theorem kineticSymbolTest_apply (f : SchwartzMap Space ℂ) (p : Space) :
    kineticSymbolTest f p = kineticSymbol p * f p :=
  SchwartzMap.smulLeftCLM_apply_apply kineticSymbol_temperate f p

theorem kineticInverseTest_action (f : SchwartzMap Space ℂ) :
    kineticSymbolTest (kineticInverseTest f) = f - kineticInverseTest f := by
  ext p
  simp only [kineticSymbolTest_apply, kineticInverseTest_apply, SchwartzMap.sub_apply,
    ← mul_assoc, kineticInverseSymbol_action]
  ring

def kineticTestGraph : Set (CoulombHilbert × CoulombHilbert) :=
  Set.range (fun f : SchwartzMap Space ℂ =>
    (schwartzEmbedding f, schwartzEmbedding (kineticSymbolTest f)))

theorem kineticGraphParam_test (f : SchwartzMap Space ℂ) :
    kineticGraphParam (schwartzEmbedding f) ∈ kineticTestGraph := by
  refine ⟨kineticInverseTest f, ?_⟩
  change (schwartzEmbedding (kineticInverseTest f),
    schwartzEmbedding (kineticSymbolTest (kineticInverseTest f))) =
    (kineticInverse (schwartzEmbedding f),
      schwartzEmbedding f - kineticInverse (schwartzEmbedding f))
  rw [kineticInverseTest_action, map_sub, kineticInverse_embedding]

theorem kineticTestGraph_dense_in_graph :
    (kineticMultiplier.graph : Set (CoulombHilbert × CoulombHilbert)) ⊆
      closure kineticTestGraph := by
  rw [← kineticGraphParam_range]
  have hd : Dense (Set.range schwartzEmbedding) := by
    exact SchwartzMap.denseRange_toLpCLM (F := ℂ) (μ := (volume : Measure Space))
      (p := 2) (by norm_num)
  apply (kineticGraphParam.continuous.range_subset_closure_image_dense hd).trans
  apply closure_mono
  rintro p ⟨_, ⟨f, rfl⟩, rfl⟩
  exact kineticGraphParam_test f

/-- Every Schwartz test is in the maximal multiplier domain. -/
theorem schwartz_mem_kineticMultiplier_domain (f : SchwartzMap Space ℂ) :
    schwartzEmbedding f ∈ kineticMultiplier.domain := by
  change MemLp (fun p => kineticSymbol p * (schwartzEmbedding f : Space → ℂ) p) 2 volume
  refine (memLp_congr_ae ?_).mpr ((kineticSymbolTest f).memLp 2 volume)
  filter_upwards [f.coeFn_toLp 2 volume] with p hp
  change kineticSymbol p * (f.toLp 2 volume : Space → ℂ) p = kineticSymbolTest f p
  rw [hp, kineticSymbolTest_apply]

/-- The maximal multiplier agrees with the Schwartz multiplication map. -/
theorem kineticMultiplier_apply_schwartz (f : SchwartzMap Space ℂ) :
    kineticMultiplier.toFun
      ⟨schwartzEmbedding f, schwartz_mem_kineticMultiplier_domain f⟩ =
        schwartzEmbedding (kineticSymbolTest f) := by
  apply Lp.ext
  filter_upwards [UnboundedOperator.unbdMulOp_coeFn
    ⟨schwartzEmbedding f, schwartz_mem_kineticMultiplier_domain f⟩,
    f.coeFn_toLp 2 volume, (kineticSymbolTest f).coeFn_toLp 2 volume] with p hm hf ht
  change (kineticMultiplier.toFun
    ⟨schwartzEmbedding f, schwartz_mem_kineticMultiplier_domain f⟩ : Space → ℂ) p =
      kineticSymbol p * (schwartzEmbedding f : Space → ℂ) p at hm
  rw [hm]
  change kineticSymbol p * (f.toLp 2 volume : Space → ℂ) p =
    ((kineticSymbolTest f).toLp 2 volume : Space → ℂ) p
  rw [hf, ht, kineticSymbolTest_apply]

/-- The Schwartz test graph closes to exactly the maximal multiplier graph. -/
theorem kineticTestGraph_closure : closure kineticTestGraph =
    (kineticMultiplier.graph : Set (CoulombHilbert × CoulombHilbert)) := by
  apply Set.Subset.antisymm _ kineticTestGraph_dense_in_graph
  apply closure_minimal
  · rintro p ⟨f, rfl⟩
    exact ⟨⟨schwartzEmbedding f, schwartz_mem_kineticMultiplier_domain f⟩,
      Prod.ext rfl (kineticMultiplier_apply_schwartz f)⟩
  · exact (UnboundedOperator.unbdMulUO_isSelfAdjoint kineticSymbol_measurable
      (Filter.Eventually.of_forall (fun p => Complex.conj_ofReal _))).isClosed

#check kineticTestGraph_dense_in_graph
assert_pure_kernel kineticInverseSymbol_action
assert_pure_kernel kineticInverse_action_ae
assert_pure_kernel kineticInverse_mem_domain
assert_pure_kernel kineticInverse_action
assert_pure_kernel kineticInverse_left
assert_pure_kernel kineticGraphParam_range
assert_pure_kernel kineticSymbol_temperate
assert_pure_kernel kineticSymbolTest_apply
assert_pure_kernel kineticInverseTest_action
assert_pure_kernel kineticGraphParam_test
assert_pure_kernel kineticTestGraph_dense_in_graph
assert_pure_kernel schwartz_mem_kineticMultiplier_domain
assert_pure_kernel kineticMultiplier_apply_schwartz
assert_pure_kernel kineticTestGraph_closure
end PhysProof.HydrogenForm
