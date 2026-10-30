import PhysProof.Physics.QFT.Constructive.WilsonActivatedSwap
import PhysProof.Physics.QFT.Constructive.WilsonActivatedConnectivity
import Mathlib.Logic.Function.DependsOn
import Mathlib.Probability.Moments.Covariance
import Mathlib.MeasureTheory.Integral.Prod

/-!
# Covariance bounded by actual union-mark connection

The link cluster of the first observable's support selects a block exchange of
the two Wilson configurations. This measurable involution preserves the actual
union-mark law: each mark fiber lies in the closure event of its selected block.
On absence of a support connection, the exchange reverses the covariance
integrand. Bounded measurable observables therefore satisfy the factor-two
connection-probability comparison below. Direct overlap is retained in the
connection event; disjointness is not a hypothesis of the comparison.

These are finite-volume statements about the existing Wilson Gibbs and union
laws. No gauge invariance of arbitrary observables, connection tail, continuum
limit, or mass gap is asserted.
-/

set_option autoImplicit false
noncomputable section

namespace PhysProof.WilsonCovarianceComparison

open MeasureTheory ProbabilityTheory WilsonConfiguration WilsonGibbs
open LatticeRectangle WilsonPlaquetteGraph WilsonActivatedConnectivity
open scoped ENNReal

variable {N d L : ℕ} [NeZero L]

open Classical in
/-- The actual finite link cluster, used as a swap block. -/
def clusterBlock (C : Activation (torusPlaquettes d L)) (S : Finset (Edge d L)) :
    Finset (Edge d L) := (Cluster C S).toFinset

@[simp] theorem mem_clusterBlock (C : Activation (torusPlaquettes d L))
    (S : Finset (Edge d L)) (e : Edge d L) :
    e ∈ clusterBlock C S ↔ e ∈ Cluster C S := by
  classical
  exact Set.mem_toFinset

/-- Every active tuple is wholly exchanged or wholly retained. -/
theorem clusterBlock_closed (C : Activation (torusPlaquettes d L))
    (S : Finset (Edge d L)) : BlockClosed (clusterBlock C S) C := by
  intro t ht
  have htP := (Finset.mem_powerset.mp C.property) ht
  obtain ⟨p, rfl⟩ := (mem_torusPlaquettes t).mp htP
  have he (i : Fin 4) : (plaqTuple p i).1 ∈ plaqEdges p := by
    rw [plaqEdges_eq_image]
    exact Finset.mem_image.mpr ⟨i, Finset.mem_univ _, rfl⟩
  rcases active_wholly_inside_or_disjoint C S ht with hin | hout
  · exact Or.inl (fun i => (mem_clusterBlock C S _).mpr (hin (he i)))
  · exact Or.inr (fun i hi => Set.disjoint_left.mp hout (he i)
      ((mem_clusterBlock C S _).mp hi))

/-- Exchange the source cluster and retain its union mark. -/
def clusterSwap (S : Finset (Edge d L))
    (x : (ConfigSpace N (Edge d L) × ConfigSpace N (Edge d L)) ×
      Activation (torusPlaquettes d L)) :=
  (swapBlock (clusterBlock x.2 S) x.1, x.2)

theorem clusterSwap_involutive (S : Finset (Edge d L)) :
    Function.Involutive (clusterSwap (N := N) S) := by
  intro x
  exact Prod.ext (swapBlock_involutive _ x.1) rfl

theorem measurable_clusterSwap (S : Finset (Edge d L)) :
    Measurable (clusterSwap (N := N) S) := by
  apply measurable_from_prod_countable_left
  intro C
  exact (measurable_swapBlock (clusterBlock C S)).prodMk measurable_const

/-- The measurable equivalence keeps the finite mark coordinate fixed. -/
def clusterSwapEquiv (S : Finset (Edge d L)) :=
  MeasurableEquiv.ofInvolutive (clusterSwap (N := N) S)
    (clusterSwap_involutive S) (measurable_clusterSwap S)

#check @clusterBlock_closed
#check @clusterSwapEquiv

/-- Fiberwise fixed-block symmetry assembles to symmetry of the actual law. -/
theorem measurePreserving_clusterSwap (S : Finset (Edge d L)) {β : ℝ} (hβ : 0 ≤ β) :
    MeasurePreserving (clusterSwap (N := N) S)
      (unionJoint (torusPlaquettes d L) β) (unionJoint (torusPlaquettes d L) β) := by
  classical
  let κ := unionJoint (N := N) (torusPlaquettes d L) β
  let E : Activation (torusPlaquettes d L) → Set
      ((ConfigSpace N (Edge d L) × ConfigSpace N (Edge d L)) ×
        Activation (torusPlaquettes d L)) := fun C => {x | x.2 = C}
  have hE (C) : MeasurableSet (E C) :=
    (measurableSet_singleton C).preimage measurable_snd
  have hsub (C) : E C ⊆ blockClosedEvent (torusPlaquettes d L) (clusterBlock C S) := by
    intro x hx
    change BlockClosed (clusterBlock C S) x.2
    rw [show x.2 = C from hx]
    exact clusterBlock_closed C S
  have hfiber (C) : (κ.restrict (E C)).map (clusterSwap S) = κ.restrict (E C) := by
    have hp := (measurePreserving_swapUnionBlock_closed (N := N)
      (torusPlaquettes d L) (clusterBlock C S) hβ).restrict_preimage (hE C)
    have hpre : swapUnionBlock (N := N) (torusPlaquettes d L) (clusterBlock C S) ⁻¹'
        E C = E C := rfl
    rw [hpre, Measure.restrict_restrict_of_subset (hsub C)] at hp
    calc
      _ = (κ.restrict (E C)).map
          (swapUnionBlock (torusPlaquettes d L) (clusterBlock C S)) := by
        apply Measure.map_congr
        filter_upwards [ae_restrict_mem (hE C)] with x hx
        change (swapBlock (clusterBlock x.2 S) x.1, x.2) =
          (swapBlock (clusterBlock C S) x.1, x.2)
        rw [show x.2 = C from hx]
      _ = _ := hp.map_eq
  have hdisj : Pairwise (fun C D => Disjoint (E C) (E D)) := by
    intro C D hCD
    apply Set.disjoint_left.mpr
    intro x hx hy
    exact hCD (hx.symm.trans hy)
  have hcover : (⋃ C, E C) = Set.univ := by
    ext x
    simp only [Set.mem_iUnion, Set.mem_univ, iff_true]
    exact ⟨x.2, rfl⟩
  have hsum : κ = Measure.sum (fun C => κ.restrict (E C)) := by
    rw [← Measure.restrict_iUnion hdisj hE, hcover, Measure.restrict_univ]
  refine ⟨measurable_clusterSwap S, ?_⟩
  change κ.map (clusterSwap S) = κ
  calc
    _ = (Measure.sum fun C => κ.restrict (E C)).map (clusterSwap S) := by rw [← hsum]
    _ = Measure.sum (fun C => (κ.restrict (E C)).map (clusterSwap S)) :=
      Measure.map_sum (measurable_clusterSwap S).aemeasurable
    _ = Measure.sum (fun C => κ.restrict (E C)) := by simp_rw [hfiber]
    _ = κ := hsum.symm

/-- The support connection event, including direct overlap. -/
def connectionEvent (S T : Finset (Edge d L)) : Set
    ((ConfigSpace N (Edge d L) × ConfigSpace N (Edge d L)) ×
      Activation (torusPlaquettes d L)) :=
  Set.univ ×ˢ {C | Connected C S T}

theorem measurableSet_connectionEvent (S T : Finset (Edge d L)) :
    MeasurableSet (connectionEvent (N := N) S T) :=
  MeasurableSet.univ.prod (by trivial)

@[simp] theorem clusterSwap_preimage_connection (S T : Finset (Edge d L)) :
    clusterSwap (N := N) S ⁻¹' connectionEvent S T = connectionEvent S T := rfl

theorem measurePreserving_clusterSwap_noConnection (S T : Finset (Edge d L))
    {β : ℝ} (hβ : 0 ≤ β) :
    MeasurePreserving (clusterSwap (N := N) S)
      ((unionJoint (torusPlaquettes d L) β).restrict (connectionEvent S T)ᶜ)
      ((unionJoint (torusPlaquettes d L) β).restrict (connectionEvent S T)ᶜ) := by
  simpa only [Set.preimage_compl, clusterSwap_preimage_connection] using
    (measurePreserving_clusterSwap (N := N) S hβ).restrict_preimage
      (measurableSet_connectionEvent S T).compl

theorem dependsOn_clusterSwap_fst (S : Finset (Edge d L))
    {F : ConfigSpace N (Edge d L) → ℝ} (hF : DependsOn F (S : Set _))
    (x : (ConfigSpace N (Edge d L) × ConfigSpace N (Edge d L)) ×
      Activation (torusPlaquettes d L)) : F (clusterSwap S x).1.1 = F x.1.2 := by
  apply hF
  intro e he
  have hc : e ∈ clusterBlock x.2 S :=
    (mem_clusterBlock _ _ _).mpr (source_subset_cluster x.2 S he)
  simp [clusterSwap, swapBlock, hc]

theorem dependsOn_clusterSwap_snd (S : Finset (Edge d L))
    {F : ConfigSpace N (Edge d L) → ℝ} (hF : DependsOn F (S : Set _))
    (x : (ConfigSpace N (Edge d L) × ConfigSpace N (Edge d L)) ×
      Activation (torusPlaquettes d L)) : F (clusterSwap S x).1.2 = F x.1.1 := by
  apply hF
  intro e he
  have hc : e ∈ clusterBlock x.2 S :=
    (mem_clusterBlock _ _ _).mpr (source_subset_cluster x.2 S he)
  simp [clusterSwap, swapBlock, hc]

theorem dependsOn_clusterSwap_noConnection (S T : Finset (Edge d L))
    {G : ConfigSpace N (Edge d L) → ℝ} (hG : DependsOn G (T : Set _))
    (x : (ConfigSpace N (Edge d L) × ConfigSpace N (Edge d L)) ×
      Activation (torusPlaquettes d L)) (hx : ¬ Connected x.2 S T) :
    G (clusterSwap S x).1.1 = G x.1.1 := by
  apply hG
  intro e he
  have hc : e ∉ clusterBlock x.2 S := by
    intro h
    apply hx
    exact (connected_iff_cluster_inter x.2 S T).mpr
      ⟨e, (mem_clusterBlock _ _ _).mp h, he⟩
  simp [clusterSwap, swapBlock, hc]

/-- The asymmetric two-copy expression has precisely the covariance integral. -/
def covarianceIntegrand (F G : ConfigSpace N (Edge d L) → ℝ)
    (x : (ConfigSpace N (Edge d L) × ConfigSpace N (Edge d L)) ×
      Activation (torusPlaquettes d L)) : ℝ :=
  (F x.1.1 - F x.1.2) * G x.1.1

theorem covarianceIntegrand_swap_noConnection (S T : Finset (Edge d L))
    {F G : ConfigSpace N (Edge d L) → ℝ}
    (hF : DependsOn F (S : Set _)) (hG : DependsOn G (T : Set _))
    (x : (ConfigSpace N (Edge d L) × ConfigSpace N (Edge d L)) ×
      Activation (torusPlaquettes d L)) (hx : ¬ Connected x.2 S T) :
    covarianceIntegrand F G (clusterSwap S x) = -covarianceIntegrand F G x := by
  unfold covarianceIntegrand
  rw [dependsOn_clusterSwap_fst S hF, dependsOn_clusterSwap_snd S hF,
    dependsOn_clusterSwap_noConnection S T hG x hx]
  ring

/-- The integral cancels on the entire measurable no-connection event. -/
theorem integral_noConnection_eq_zero (S T : Finset (Edge d L)) {β : ℝ} (hβ : 0 ≤ β)
    {F G : ConfigSpace N (Edge d L) → ℝ}
    (hF : DependsOn F (S : Set _)) (hG : DependsOn G (T : Set _)) :
    ∫ x in (connectionEvent S T)ᶜ, covarianceIntegrand F G x
      ∂unionJoint (torusPlaquettes d L) β = 0 := by
  have hpres := (measurePreserving_clusterSwap_noConnection (N := N) S T hβ).integral_comp
    (clusterSwapEquiv S).measurableEmbedding (covarianceIntegrand F G)
  have hflip : (∫ x in (connectionEvent S T)ᶜ,
      covarianceIntegrand F G (clusterSwap S x) ∂unionJoint (torusPlaquettes d L) β) =
      -(∫ x in (connectionEvent S T)ᶜ,
        covarianceIntegrand F G x ∂unionJoint (torusPlaquettes d L) β) := by
    rw [← integral_neg]
    apply integral_congr_ae
    filter_upwards [ae_restrict_mem (measurableSet_connectionEvent S T).compl] with x hx
    apply covarianceIntegrand_swap_noConnection S T hF hG x
    simpa [connectionEvent] using hx
  linarith

theorem measurable_covarianceIntegrand {F G : ConfigSpace N (Edge d L) → ℝ}
    (hF : Measurable F) (hG : Measurable G) : Measurable (covarianceIntegrand F G) :=
  ((hF.comp (measurable_fst.comp measurable_fst)).sub
    (hF.comp (measurable_snd.comp measurable_fst))).mul
      (hG.comp (measurable_fst.comp measurable_fst))

/-- The pointwise factor two needs only the two observable bounds. -/
theorem abs_covarianceIntegrand_le {F G : ConfigSpace N (Edge d L) → ℝ}
    {MF MG : ℝ} (hMF : 0 ≤ MF) (_hMG : 0 ≤ MG)
    (hF : ∀ U, |F U| ≤ MF) (hG : ∀ U, |G U| ≤ MG)
    (x : (ConfigSpace N (Edge d L) × ConfigSpace N (Edge d L)) ×
      Activation (torusPlaquettes d L)) :
    |covarianceIntegrand F G x| ≤ 2 * MF * MG := by
  rw [covarianceIntegrand, abs_mul]
  have hd : |F x.1.1 - F x.1.2| ≤ 2 * MF :=
    (abs_sub _ _).trans (by linarith [hF x.1.1, hF x.1.2])
  exact mul_le_mul hd (hG _) (abs_nonneg _) (by positivity)

/-- Bounded measurable real observables belong to every finite-probability Lp space. -/
theorem bounded_memLp {α : Type*} [MeasurableSpace α] {μ : Measure α}
    [IsFiniteMeasure μ] {F : α → ℝ} (hF : Measurable F) {M : ℝ}
    (hbound : ∀ U, |F U| ≤ M) (p : ℝ≥0∞) : MemLp F p μ :=
  MemLp.of_bound hF.aestronglyMeasurable M
    (Filter.Eventually.of_forall fun U => by simpa only [Real.norm_eq_abs] using hbound U)

/-- The existing exact pair marginal gives the covariance, without any mark independence. -/
theorem integral_covarianceIntegrand {β : ℝ} (hβ : 0 ≤ β)
    {F G : ConfigSpace N (Edge d L) → ℝ} (hF : Measurable F) (hG : Measurable G)
    {MF MG : ℝ} (hMF : 0 ≤ MF) (hMG : 0 ≤ MG)
    (hFb : ∀ U, |F U| ≤ MF) (hGb : ∀ U, |G U| ≤ MG) :
    (∫ x, covarianceIntegrand F G x ∂unionJoint (torusPlaquettes d L) β) =
      covariance F G (wilsonGibbs (torusPlaquettes d L) β) := by
  let μ := wilsonGibbs (N := N) (torusPlaquettes d L) β
  letI : IsProbabilityMeasure μ := wilsonGibbs_isProbability _ _
  have hF2 : MemLp F 2 μ := bounded_memLp hF hFb 2
  have hG2 : MemLp G 2 μ := bounded_memLp hG hGb 2
  let H : ConfigSpace N (Edge d L) × ConfigSpace N (Edge d L) → ℝ :=
    fun W => (F W.1 - F W.2) * G W.1
  have hH : Measurable H :=
    ((hF.comp measurable_fst).sub (hF.comp measurable_snd)).mul (hG.comp measurable_fst)
  have hfirst : Integrable (fun W : ConfigSpace N (Edge d L) × ConfigSpace N (Edge d L) =>
      F W.1 * G W.1) (μ.prod μ) := by
    apply (bounded_memLp ((hF.comp measurable_fst).mul (hG.comp measurable_fst))
      (M := MF * MG) (fun W => ?_) 1).integrable le_rfl
    change |F W.1 * G W.1| ≤ MF * MG
    rw [abs_mul]
    exact mul_le_mul (hFb _) (hGb _) (abs_nonneg _) hMF
  have hcross : Integrable (fun W : ConfigSpace N (Edge d L) × ConfigSpace N (Edge d L) =>
      G W.1 * F W.2) (μ.prod μ) := by
    apply (bounded_memLp ((hG.comp measurable_fst).mul (hF.comp measurable_snd))
      (M := MG * MF) (fun W => ?_) 1).integrable le_rfl
    change |G W.1 * F W.2| ≤ MG * MF
    rw [abs_mul]
    exact mul_le_mul (hGb _) (hFb _) (abs_nonneg _) hMG
  calc
    _ = ∫ W, H W ∂(unionJoint (N := N) (torusPlaquettes d L) β).map Prod.fst :=
      (integral_map measurable_fst.aemeasurable hH.aestronglyMeasurable).symm
    _ = ∫ W, H W ∂μ.prod μ := by rw [unionJoint_fst _ hβ]
    _ = (∫ U, F U * G U ∂μ) - (∫ U, G U ∂μ) * (∫ U, F U ∂μ) := by
      have hpoint : H = fun W => F W.1 * G W.1 - G W.1 * F W.2 := by
        funext W
        dsimp [H]
        ring
      rw [hpoint, integral_sub hfirst hcross,
        integral_fun_fst (fun U => F U * G U), integral_prod_mul]
      simp
    _ = covariance F G μ := by rw [covariance_eq_sub hF2 hG2]; simp [mul_comm]

/-- Actual finite-volume Wilson covariance is controlled by actual union-mark connection. -/
theorem abs_covariance_le_connection (S T : Finset (Edge d L)) {β : ℝ} (hβ : 0 ≤ β)
    {F G : ConfigSpace N (Edge d L) → ℝ} (hF : Measurable F) (hG : Measurable G)
    (hFS : DependsOn F (S : Set _)) (hGT : DependsOn G (T : Set _))
    {MF MG : ℝ} (hMF : 0 ≤ MF) (hMG : 0 ≤ MG)
    (hFb : ∀ U, |F U| ≤ MF) (hGb : ∀ U, |G U| ≤ MG) :
    |covariance F G (wilsonGibbs (torusPlaquettes d L) β)| ≤
      2 * MF * MG * (unionJoint (N := N) (torusPlaquettes d L) β).real
        (Set.univ ×ˢ {C | Connected C S T}) := by
  letI := unionJoint_isProbability (N := N) (torusPlaquettes d L) hβ
  have hbound := abs_covarianceIntegrand_le hMF hMG hFb hGb
  have hi : Integrable (covarianceIntegrand F G)
      (unionJoint (torusPlaquettes d L) β) :=
    (bounded_memLp (measurable_covarianceIntegrand hF hG) hbound 1).integrable le_rfl
  rw [← integral_covarianceIntegrand hβ hF hG hMF hMG hFb hGb,
    ← integral_add_compl (measurableSet_connectionEvent S T) hi,
    integral_noConnection_eq_zero S T hβ hFS hGT, add_zero]
  simpa only [Real.norm_eq_abs, connectionEvent] using
    norm_setIntegral_le_of_norm_le_const
      (μ := unionJoint (N := N) (torusPlaquettes d L) β)
      (f := covarianceIntegrand F G) (C := 2 * MF * MG) (measure_lt_top _ _)
      (fun x (_ : x ∈ connectionEvent (N := N) S T) =>
        by simpa only [Real.norm_eq_abs] using hbound x)

/-- Null connection mass forces zero covariance, without dividing by event mass. -/
theorem covariance_eq_zero_of_connection_null (S T : Finset (Edge d L)) {β : ℝ}
    (hβ : 0 ≤ β) {F G : ConfigSpace N (Edge d L) → ℝ}
    (hF : Measurable F) (hG : Measurable G)
    (hFS : DependsOn F (S : Set _)) (hGT : DependsOn G (T : Set _))
    {MF MG : ℝ} (hMF : 0 ≤ MF) (hMG : 0 ≤ MG)
    (hFb : ∀ U, |F U| ≤ MF) (hGb : ∀ U, |G U| ≤ MG)
    (hnull : unionJoint (N := N) (torusPlaquettes d L) β (connectionEvent S T) = 0) :
    covariance F G (wilsonGibbs (torusPlaquettes d L) β) = 0 := by
  have h := abs_covariance_le_connection S T hβ hF hG hFS hGT hMF hMG hFb hGb
  have hm : (unionJoint (N := N) (torusPlaquettes d L) β).real
      (connectionEvent S T) = 0 := by simp [measureReal_def, hnull]
  change |covariance F G (wilsonGibbs (torusPlaquettes d L) β)| ≤
    2 * MF * MG * (unionJoint (N := N) (torusPlaquettes d L) β).real
      (connectionEvent S T) at h
  rw [hm, mul_zero] at h
  exact abs_eq_zero.mp (le_antisymm h (abs_nonneg _))

@[simp] theorem connectionEvent_empty_left (T : Finset (Edge d L)) :
    connectionEvent (N := N) ∅ T = ∅ := by
  ext x
  simp [connectionEvent]

@[simp] theorem connectionEvent_empty_right (S : Finset (Edge d L)) :
    connectionEvent (N := N) S ∅ = ∅ := by
  ext x
  simp [connectionEvent]

/-- Empty source support is a constant-observable endpoint of the comparison. -/
theorem covariance_empty_support {β : ℝ} (hβ : 0 ≤ β)
    {F G : ConfigSpace N (Edge d L) → ℝ} (hF : Measurable F) (hG : Measurable G)
    (hFS : DependsOn F ∅) {MF MG : ℝ} (hMF : 0 ≤ MF) (hMG : 0 ≤ MG)
    (hFb : ∀ U, |F U| ≤ MF) (hGb : ∀ U, |G U| ≤ MG) :
    covariance F G (wilsonGibbs (torusPlaquettes d L) β) = 0 := by
  apply covariance_eq_zero_of_connection_null ∅ Finset.univ hβ hF hG
    (by simpa using hFS) (by simpa using dependsOn_univ G) hMF hMG hFb hGb
  simp

/-- A zero observable bound is valid even when the support connection is certain. -/
theorem covariance_zero_bound (S T : Finset (Edge d L)) {β : ℝ} (hβ : 0 ≤ β)
    {F G : ConfigSpace N (Edge d L) → ℝ} (hF : Measurable F) (hG : Measurable G)
    (hFS : DependsOn F (S : Set _)) (hGT : DependsOn G (T : Set _))
    {MG : ℝ} (hMG : 0 ≤ MG) (hFb : ∀ U, |F U| ≤ 0) (hGb : ∀ U, |G U| ≤ MG) :
    covariance F G (wilsonGibbs (torusPlaquettes d L) β) = 0 := by
  have h := abs_covariance_le_connection S T hβ hF hG hFS hGT (le_refl 0) hMG hFb hGb
  simp only [mul_zero, zero_mul] at h
  exact abs_eq_zero.mp (le_antisymm h (abs_nonneg _))

/-- At zero coupling disjoint supports cannot connect under the actual law. -/
theorem connection_mass_zero_coupling (S T : Finset (Edge d L)) (hST : Disjoint S T) :
    unionJoint (N := N) (torusPlaquettes d L) 0 (connectionEvent S T) = 0 := by
  have hemb : Measurable (fun W : ConfigSpace N (Edge d L) × ConfigSpace N (Edge d L) =>
      (W, emptyActivation (torusPlaquettes d L))) := measurable_id.prodMk measurable_const
  rw [unionJoint_zero, Measure.map_apply hemb (measurableSet_connectionEvent S T)]
  have hp : (fun W : ConfigSpace N (Edge d L) × ConfigSpace N (Edge d L) =>
      (W, emptyActivation (torusPlaquettes d L))) ⁻¹' connectionEvent S T = ∅ := by
    ext W
    simp [connectionEvent, Finset.disjoint_iff_inter_eq_empty.mp hST]
  rw [hp, measure_empty]

/-- Zero-coupling independent link coordinates give zero disjoint-support covariance. -/
theorem covariance_zero_coupling (S T : Finset (Edge d L)) (hST : Disjoint S T)
    {F G : ConfigSpace N (Edge d L) → ℝ} (hF : Measurable F) (hG : Measurable G)
    (hFS : DependsOn F (S : Set _)) (hGT : DependsOn G (T : Set _))
    {MF MG : ℝ} (hMF : 0 ≤ MF) (hMG : 0 ≤ MG)
    (hFb : ∀ U, |F U| ≤ MF) (hGb : ∀ U, |G U| ≤ MG) :
    covariance F G (wilsonGibbs (torusPlaquettes d L) 0) = 0 :=
  covariance_eq_zero_of_connection_null S T (le_refl 0) hF hG hFS hGT hMF hMG hFb hGb
    (connection_mass_zero_coupling S T hST)

/-- Overlap makes connection certain, including at zero coupling. -/
theorem connectionEvent_of_overlap (S T : Finset (Edge d L)) (hST : (S ∩ T).Nonempty) :
    connectionEvent (N := N) S T = Set.univ := by
  ext x
  simp [connectionEvent, connected_of_overlap x.2 hST]

/-- The comparison's overlap endpoint has probability one, not a zero variance bound. -/
theorem connection_mass_overlap (S T : Finset (Edge d L)) (hST : (S ∩ T).Nonempty)
    {β : ℝ} (hβ : 0 ≤ β) :
    (unionJoint (N := N) (torusPlaquettes d L) β).real (connectionEvent S T) = 1 := by
  letI := unionJoint_isProbability (N := N) (torusPlaquettes d L) hβ
  rw [connectionEvent_of_overlap S T hST, probReal_univ]

example (e : Edge 2 2) :
    (unionJoint (N := 2) (torusPlaquettes 2 2) 0).real
      (connectionEvent {e} {e}) = 1 := by
  apply connection_mass_overlap _ _ _ (le_refl 0)
  exact ⟨e, by simp⟩

example (e f : Edge 2 2) (hef : e ≠ f) :
    unionJoint (N := 2) (torusPlaquettes 2 2) 0 (connectionEvent {e} {f}) = 0 := by
  apply connection_mass_zero_coupling
  simpa using hef

example (C : Activation (torusPlaquettes 2 2))
    (W : ConfigSpace 2 (Edge 2 2) × ConfigSpace 2 (Edge 2 2)) :
    clusterSwap ∅ (W, C) = (W, C) := by
  have hb : clusterBlock C ∅ = ∅ := by simp [clusterBlock]
  simp [clusterSwap, hb, swapBlock_empty]

#check @measurePreserving_clusterSwap
#check @integral_covarianceIntegrand
#check @abs_covariance_le_connection
#check @covariance_zero_coupling

assert_no_sorry clusterBlock_closed
assert_no_sorry measurePreserving_clusterSwap
assert_no_sorry integral_noConnection_eq_zero
assert_no_sorry integral_covarianceIntegrand
assert_no_sorry abs_covariance_le_connection
assert_no_sorry covariance_zero_coupling
assert_no_sorry connection_mass_overlap

assert_pure_kernel clusterBlock_closed
assert_pure_kernel clusterSwap_involutive
assert_pure_kernel measurable_clusterSwap
assert_pure_kernel measurePreserving_clusterSwap
assert_pure_kernel measurableSet_connectionEvent
assert_pure_kernel measurePreserving_clusterSwap_noConnection
assert_pure_kernel dependsOn_clusterSwap_fst
assert_pure_kernel dependsOn_clusterSwap_snd
assert_pure_kernel dependsOn_clusterSwap_noConnection
assert_pure_kernel covarianceIntegrand_swap_noConnection
assert_pure_kernel integral_noConnection_eq_zero
assert_pure_kernel abs_covarianceIntegrand_le
assert_pure_kernel bounded_memLp
assert_pure_kernel integral_covarianceIntegrand
assert_pure_kernel abs_covariance_le_connection
assert_pure_kernel covariance_eq_zero_of_connection_null
assert_pure_kernel covariance_empty_support
assert_pure_kernel covariance_zero_bound
assert_pure_kernel connection_mass_zero_coupling
assert_pure_kernel covariance_zero_coupling
assert_pure_kernel connection_mass_overlap

#print axioms measurePreserving_clusterSwap
#print axioms integral_covarianceIntegrand
#print axioms abs_covariance_le_connection
#print axioms covariance_zero_coupling

end PhysProof.WilsonCovarianceComparison
