/-
Copyright (c) 2026 PhysProof Contributors.
Released under CC0 1.0 Universal as described in the file LICENSE.
-/

import PhysProof.Analysis.UnboundedOperator.PhaseMultiplicationOnL2
import PhysProof.Analysis.UnboundedOperator.StonesTheorem
import PhysProof.Analysis.SpectralTheory.BorelSpectralMeasure
import PhysProof.Util.AssertPureKernel

/-!
# Spectral projections of measurable maps on L²

Multiplication by measurable indicator functions gives actual orthogonal
projections on L² of an arbitrary measure. Pulling sets back through a
measurable real or four-component map gives a Borel projection-valued measure.
The bounded Borel calculus is identified with pointwise multiplication,
including its positive-frequency spectral exponential. This is the ambient
multiplication model; no Fock-subspace or specified-generator tie is assumed.
-/

noncomputable section
open MeasureTheory Set Function Filter Topology
open scoped InnerProductSpace ENNReal

namespace PhysProof.MeasurableMapPVMOnL2

open UnboundedOperator

variable {α : Type*} [MeasurableSpace α] {μ : Measure α}

/-- The indicator multiplier on the completed L² space. -/
def indicatorOp (S : Set α) (hS : MeasurableSet S) : Lp ℂ 2 μ →L[ℂ] Lp ℂ 2 μ :=
  mulL2 (φ := S.indicator (fun _ => (1 : ℂ))) (measurable_const.indicator hS)
    (ae_of_all _ fun x => by
      by_cases hx : x ∈ S <;> simp [hx]) zero_le_one

/-- The defining identity holds almost everywhere for actual L² representatives. -/
theorem indicatorOp_coeFn (S : Set α) (hS : MeasurableSet S) (f : Lp ℂ 2 μ) :
    indicatorOp S hS f =ᵐ[μ] S.indicator f := by
  filter_upwards [mulL2_coeFn (φ := S.indicator (fun _ => (1 : ℂ))) (measurable_const.indicator hS)
    (ae_of_all μ fun x => by
      by_cases hx : x ∈ S <;> simp [hx]) zero_le_one f] with x hx
  change indicatorOp S hS f x = _ at hx
  rw [hx]
  by_cases hxS : x ∈ S <;> simp [hxS]

theorem indicatorOp_congr {S T : Set α} (h : S = T)
    (hS : MeasurableSet S) (hT : MeasurableSet T) :
    indicatorOp (μ := μ) S hS = indicatorOp T hT := by subst h; rfl

@[simp] theorem indicatorOp_empty : indicatorOp (μ := μ) ∅ MeasurableSet.empty = 0 := by
  ext1 f
  apply Lp.ext
  filter_upwards [indicatorOp_coeFn ∅ MeasurableSet.empty f, Lp.coeFn_zero ℂ 2 μ] with x hx hz
  change indicatorOp ∅ MeasurableSet.empty f x = (0 : Lp ℂ 2 μ) x
  exact (by simpa using hx : indicatorOp ∅ MeasurableSet.empty f x = (0 : ℂ)).trans hz.symm

@[simp] theorem indicatorOp_univ :
    indicatorOp (μ := μ) univ MeasurableSet.univ = ContinuousLinearMap.id ℂ _ := by
  ext1 f
  apply Lp.ext
  filter_upwards [indicatorOp_coeFn univ MeasurableSet.univ f] with x hx
  simpa using hx

/-- Multiplying indicators intersects their measurable sets. -/
theorem indicatorOp_inter (S T : Set α) (hS : MeasurableSet S) (hT : MeasurableSet T) :
    indicatorOp (μ := μ) (S ∩ T) (hS.inter hT) =
      (indicatorOp S hS).comp (indicatorOp T hT) := by
  ext1 f
  apply Lp.ext
  filter_upwards [indicatorOp_coeFn (S ∩ T) (hS.inter hT) f,
    indicatorOp_coeFn S hS (indicatorOp T hT f), indicatorOp_coeFn T hT f] with x hst hs ht
  change _ = indicatorOp S hS (indicatorOp T hT f) x
  rw [hst, hs]
  by_cases hxS : x ∈ S <;> by_cases hxT : x ∈ T <;>
    simp [hxS, hxT, ht]

/-- The indicator multiplier is an orthogonal projection. -/
def indicatorProjection (S : Set α) (hS : MeasurableSet S) :
    OrthogonalProjection (Lp ℂ 2 μ) where
  toClm := indicatorOp S hS
  idempotent := by
    rw [← indicatorOp_inter]
    exact indicatorOp_congr (Set.inter_self S) _ _
  self_adjoint := by
    intro f g
    rw [L2.inner_def, L2.inner_def]
    apply integral_congr_ae
    filter_upwards [indicatorOp_coeFn S hS f, indicatorOp_coeFn S hS g] with x hf hg
    rw [hf, hg]
    by_cases hx : x ∈ S <;> simp [hx]

/-- Null support is enough; the underlying measure need not be finite. -/
theorem indicatorOp_eq_zero_of_ae (S : Set α) (hS : MeasurableSet S)
    (h : ∀ᵐ x ∂μ, x ∉ S) : indicatorOp (μ := μ) S hS = 0 := by
  ext1 f
  apply Lp.ext
  filter_upwards [indicatorOp_coeFn S hS f, h, Lp.coeFn_zero ℂ 2 μ] with x hx hnot hz
  change indicatorOp S hS f x = (0 : Lp ℂ 2 μ) x
  exact (by simpa [hnot] using hx : indicatorOp S hS f x = (0 : ℂ)).trans hz.symm

/-- Disjoint union is addition of the two actual bounded operators. -/
theorem indicatorOp_union (S T : Set α) (hS : MeasurableSet S) (hT : MeasurableSet T)
    (hdis : Disjoint S T) : indicatorOp (μ := μ) (S ∪ T) (hS.union hT) =
      indicatorOp S hS + indicatorOp T hT := by
  ext1 f
  apply Lp.ext
  filter_upwards [indicatorOp_coeFn (S ∪ T) (hS.union hT) f,
    indicatorOp_coeFn S hS f, indicatorOp_coeFn T hT f,
    Lp.coeFn_add (indicatorOp S hS f) (indicatorOp T hT f)] with x hu hs ht hadd
  change _ = (indicatorOp S hS f + indicatorOp T hT f) x
  rw [hu, hadd, Pi.add_apply, hs, ht]
  by_cases hxS : x ∈ S <;> by_cases hxT : x ∈ T
  · exact False.elim (Set.disjoint_left.mp hdis hxS hxT)
  all_goals simp [hxS, hxT]

/-- Dominated convergence for indicators whose membership stabilizes pointwise.
The dominating function is the square of the given L² vector. -/
theorem tendsto_indicatorOp_of_membership (S : ℕ → Set α)
    (hS : ∀ n, MeasurableSet (S n)) (T : Set α) (hT : MeasurableSet T)
    (h : ∀ x, ∀ᶠ n in atTop, x ∈ S n ↔ x ∈ T) (f : Lp ℂ 2 μ) :
    Tendsto (fun n => indicatorOp (S n) (hS n) f) atTop
      (𝓝 (indicatorOp T hT f)) := by
  rw [tendsto_iff_norm_sub_tendsto_zero]
  have heq (n : ℕ) : ‖indicatorOp (S n) (hS n) f - indicatorOp T hT f‖ ^ 2 =
      ∫ x, ‖(S n).indicator f x - T.indicator f x‖ ^ 2 ∂μ := by
    rw [lp2_norm_sq_integral]
    apply integral_congr_ae
    filter_upwards [Lp.coeFn_sub (indicatorOp (S n) (hS n) f) (indicatorOp T hT f),
      indicatorOp_coeFn (S n) (hS n) f, indicatorOp_coeFn T hT f] with x hsub hs ht
    simp only [hsub, Pi.sub_apply, hs, ht]
  have hlim : Tendsto (fun n => ∫ x, ‖(S n).indicator f x - T.indicator f x‖ ^ 2 ∂μ)
      atTop (𝓝 (∫ _x : α, (0 : ℝ) ∂μ)) := by
    apply tendsto_integral_of_dominated_convergence (fun x => ‖f x‖ ^ 2)
    · intro n
      exact (((Lp.aestronglyMeasurable f).indicator (hS n)).sub
        ((Lp.aestronglyMeasurable f).indicator hT)).norm.pow 2
    · simpa only [real_inner_self_eq_norm_sq] using L2.integrable_inner (𝕜 := ℝ) f f
    · intro n
      refine ae_of_all _ fun x => ?_
      by_cases hs : x ∈ S n <;> by_cases ht : x ∈ T <;> simp [hs, ht]
    · refine ae_of_all _ fun x => ?_
      apply tendsto_const_nhds.congr'
      filter_upwards [h x] with n hn
      by_cases hx : x ∈ T
      · simp [hx, hn.mpr hx]
      · have hn' : x ∉ S n := fun hs => hx (hn.mp hs)
        simp [hx, hn']
  simp only [integral_zero] at hlim
  have hsqrt := Real.continuous_sqrt.continuousAt.tendsto.comp hlim
  simpa only [Function.comp_def, ← heq, Real.sqrt_sq_eq_abs, abs_norm,
    Real.sqrt_zero] using hsqrt

/-- A finite disjoint union is the finite sum of its indicator operators. -/
theorem indicatorOp_biUnion_finset (S : ℕ → Set α) (hS : ∀ n, MeasurableSet (S n))
    (hdis : Pairwise (Disjoint on S)) (s : Finset ℕ)
    (hU : MeasurableSet (⋃ i ∈ s, S i)) :
    indicatorOp (μ := μ) (⋃ i ∈ s, S i) hU = ∑ i ∈ s, indicatorOp (S i) (hS i) := by
  classical
  induction s using Finset.induction_on with
  | empty => simp
  | @insert i s hi ih =>
    have hsub : MeasurableSet (⋃ j ∈ s, S j) :=
      MeasurableSet.iUnion fun j => MeasurableSet.iUnion fun _ => hS j
    have hu : (⋃ j ∈ insert i s, S j) = S i ∪ ⋃ j ∈ s, S j := by simp
    rw [indicatorOp_congr hu hU ((hS i).union hsub)]
    rw [indicatorOp_union _ _ (hS i) hsub, ih hsub, Finset.sum_insert hi]
    exact Set.disjoint_iUnion_right.mpr fun j =>
      Set.disjoint_iUnion_right.mpr fun hj => hdis (by aesop)

/-- Countable disjoint additivity is strong convergence in the completed L²
norm, proved using genuine L² integrability for domination. -/
theorem indicatorOp_iUnion_disjoint (S : ℕ → Set α) (hS : ∀ n, MeasurableSet (S n))
    (hdis : Pairwise (Disjoint on S)) (f : Lp ℂ 2 μ) :
    Tendsto (fun n => ∑ i ∈ Finset.range n, indicatorOp (S i) (hS i) f) atTop
      (𝓝 (indicatorOp (⋃ i, S i) (MeasurableSet.iUnion hS) f)) := by
  let T (n : ℕ) : Set α := ⋃ i ∈ Finset.range n, S i
  have hT (n : ℕ) : MeasurableSet (T n) :=
    MeasurableSet.iUnion fun i => MeasurableSet.iUnion fun _ => hS i
  have hmem (x : α) : ∀ᶠ n in atTop, x ∈ T n ↔ x ∈ ⋃ i, S i := by
    by_cases hx : x ∈ ⋃ i, S i
    · obtain ⟨i, hi⟩ := Set.mem_iUnion.mp hx
      filter_upwards [eventually_gt_atTop i] with n hn
      exact iff_of_true (by
        simp only [T, Set.mem_iUnion]
        exact ⟨i, Finset.mem_range.mpr hn, hi⟩) hx
    · exact Eventually.of_forall fun n => iff_of_false
        (by
          intro ht
          obtain ⟨i, hi⟩ := Set.mem_iUnion.mp ht
          obtain ⟨_, hi⟩ := Set.mem_iUnion.mp hi
          exact hx (Set.mem_iUnion.mpr ⟨i, hi⟩)) hx
  have hlim := tendsto_indicatorOp_of_membership T hT _ (MeasurableSet.iUnion hS) hmem f
  convert hlim using 1
  funext n
  rw [indicatorOp_biUnion_finset S hS hdis (Finset.range n) (hT n)]
  simp

/-- Pullback transports the strong countable-additivity limit exactly. -/
theorem indicatorOp_preimage_iUnion_disjoint {β : Type*} [MeasurableSpace β]
    (q : α → β) (hq : Measurable q) (S : ℕ → Set β)
    (hS : ∀ n, MeasurableSet (S n)) (hdis : Pairwise (Disjoint on S)) (f : Lp ℂ 2 μ) :
    Tendsto (fun n => ∑ i ∈ Finset.range n,
      indicatorOp (q ⁻¹' S i) ((hS i).preimage hq) f) atTop
      (𝓝 (indicatorOp (q ⁻¹' ⋃ i, S i) ((MeasurableSet.iUnion hS).preimage hq) f)) := by
  have hd : Pairwise (Disjoint on fun n => q ⁻¹' S n) :=
    fun i j hij => (hdis hij).preimage q
  have hlim := indicatorOp_iUnion_disjoint (fun n => q ⁻¹' S n)
    (fun n => (hS n).preimage hq) hd f
  have heop : indicatorOp (μ := μ) (q ⁻¹' ⋃ i, S i)
      ((MeasurableSet.iUnion hS).preimage hq) =
      indicatorOp (⋃ i, q ⁻¹' S i) (MeasurableSet.iUnion fun i => (hS i).preimage hq) :=
    indicatorOp_congr Set.preimage_iUnion _ _
  exact heop.symm ▸ hlim

private theorem projection_ext {P Q : OrthogonalProjection (Lp ℂ 2 μ)}
    (h : P.toClm = Q.toClm) : P = Q := by
  cases P
  cases Q
  cases h
  rfl

/-- The spectral measure obtained by pulling real Borel sets back through an
actual measurable function. -/
def borelPVM (q : α → ℝ) (hq : Measurable q) : BorelPVM (Lp ℂ 2 μ) where
  proj S hS := indicatorProjection (q ⁻¹' S) (hS.preimage hq)
  proj_empty := by
    apply projection_ext
    change indicatorOp (q ⁻¹' ∅) (MeasurableSet.empty.preimage hq) = 0
    exact (indicatorOp_congr Set.preimage_empty (MeasurableSet.empty.preimage hq)
      MeasurableSet.empty).trans indicatorOp_empty
  proj_univ := by
    apply projection_ext
    change indicatorOp (q ⁻¹' univ) (MeasurableSet.univ.preimage hq) = ContinuousLinearMap.id ℂ _
    exact (indicatorOp_congr Set.preimage_univ (MeasurableSet.univ.preimage hq)
      MeasurableSet.univ).trans indicatorOp_univ
  proj_inter S T hS hT :=
    indicatorOp_inter (q ⁻¹' S) (q ⁻¹' T) (hS.preimage hq) (hT.preimage hq)
  proj_iUnion_disjoint S hS hdis f :=
    indicatorOp_preimage_iUnion_disjoint q hq S hS hdis f

/-- The genuine four-component ambient PVM, with arbitrary Borel sets rather
than only rectangles in its domain. -/
def borelPVM4 (q : α → Fin 4 → ℝ) (hq : Measurable q) : BorelPVM4 (Lp ℂ 2 μ) where
  proj S hS := indicatorProjection (q ⁻¹' S) (hS.preimage hq)
  proj_empty := by
    apply projection_ext
    change indicatorOp (q ⁻¹' ∅) (MeasurableSet.empty.preimage hq) = 0
    exact (indicatorOp_congr Set.preimage_empty (MeasurableSet.empty.preimage hq)
      MeasurableSet.empty).trans indicatorOp_empty
  proj_univ := by
    apply projection_ext
    change indicatorOp (q ⁻¹' univ) (MeasurableSet.univ.preimage hq) = ContinuousLinearMap.id ℂ _
    exact (indicatorOp_congr Set.preimage_univ (MeasurableSet.univ.preimage hq)
      MeasurableSet.univ).trans indicatorOp_univ
  proj_inter S T hS hT :=
    indicatorOp_inter (q ⁻¹' S) (q ⁻¹' T) (hS.preimage hq) (hT.preimage hq)
  proj_iUnion_disjoint S hS hdis f :=
    indicatorOp_preimage_iUnion_disjoint q hq S hS hdis f

/-- An exact representative identity for the ambient joint projection. -/
theorem borelPVM4_coeFn (q : α → Fin 4 → ℝ) (hq : Measurable q)
    (S : Set (Fin 4 → ℝ)) (hS : MeasurableSet S) (f : Lp ℂ 2 μ) :
    ((borelPVM4 q hq).proj S hS).toClm f =ᵐ[μ] (q ⁻¹' S).indicator f :=
  indicatorOp_coeFn (q ⁻¹' S) (hS.preimage hq) f

/-- The marginals are the actual coordinate pullback projections, with the
same normalization and multiplicities. -/
theorem borelPVM4_marginal (q : α → Fin 4 → ℝ) (hq : Measurable q) (i : Fin 4) :
    (borelPVM4 (μ := μ) q hq).marginalPVMB i =
      borelPVM (fun x => q x i) ((measurable_pi_apply i).comp hq) := rfl

/-- Almost-everywhere avoidance of a Borel set forces its joint projection to
vanish. This is the form needed for spectral-cone support. -/
theorem borelPVM4_proj_eq_zero_of_ae (q : α → Fin 4 → ℝ) (hq : Measurable q)
    (S : Set (Fin 4 → ℝ)) (hS : MeasurableSet S) (h : ∀ᵐ x ∂μ, q x ∉ S) :
    (borelPVM4 (μ := μ) q hq).proj S hS = OrthogonalProjection.zero := by
  apply projection_ext
  exact indicatorOp_eq_zero_of_ae (q ⁻¹' S) (hS.preimage hq) h

/-- Pointwise cone containment is stronger than the required almost-everywhere
condition and works even for an infinite ambient measure. -/
theorem borelPVM4_proj_eq_zero_of_preimage_empty (q : α → Fin 4 → ℝ)
    (hq : Measurable q) (S : Set (Fin 4 → ℝ)) (hS : MeasurableSet S)
    (h : q ⁻¹' S = ∅) :
    (borelPVM4 (μ := μ) q hq).proj S hS = OrthogonalProjection.zero := by
  apply borelPVM4_proj_eq_zero_of_ae
  exact ae_of_all _ fun x hx => by
    have : x ∈ q ⁻¹' S := hx
    simp [h] at this

/-- The scalar measure is the actual pushforward of the vector's squared-norm density. -/
theorem scalarMeasure_eq_map (q : α → ℝ) (hq : Measurable q) (f : Lp ℂ 2 μ) :
    (borelPVM q hq).scalarPVMMeasureB f =
      Measure.map q (μ.withDensity (fun x => ENNReal.ofReal (‖f x‖ ^ 2))) := by
  ext S hS
  rw [BorelPVM.scalarPVMMeasureB_apply _ _ _ hS, Measure.map_apply hq hS,
    withDensity_apply _ (hS.preimage hq), ← pow_two, lp2_norm_sq_integral]
  have he : (fun x => ‖((borelPVM q hq).proj S hS).toClm f x‖ ^ 2) =ᵐ[μ]
      (q ⁻¹' S).indicator (fun x => ‖f x‖ ^ 2) := by
    filter_upwards [indicatorOp_coeFn (q ⁻¹' S) (hS.preimage hq) f] with x hx
    change ‖indicatorOp (q ⁻¹' S) (hS.preimage hq) f x‖ ^ 2 = _
    rw [hx]
    by_cases hm : x ∈ q ⁻¹' S <;> simp [hm]
  rw [integral_congr_ae he, integral_indicator (hS.preimage hq)]
  apply ofReal_integral_eq_lintegral_ofReal
  · have hint : Integrable (fun x => ‖f x‖ ^ 2) μ := by
      simpa only [real_inner_self_eq_norm_sq] using L2.integrable_inner (𝕜 := ℝ) f f
    exact hint.integrableOn
  · exact ae_of_all _ fun x => sq_nonneg _

/-- A.e.-measurable representatives are sufficient for the density change of measure. -/
theorem integral_scalarMeasure (q : α → ℝ) (hq : Measurable q) (f : Lp ℂ 2 μ)
    (φ : ℝ → ℂ) (hφ : Measurable φ) :
    ∫ t, φ t ∂(borelPVM q hq).scalarPVMMeasureB f =
      ∫ x, (‖f x‖ ^ 2) • φ (q x) ∂μ := by
  rw [scalarMeasure_eq_map, integral_map hq.aemeasurable hφ.aestronglyMeasurable]
  have hm : AEMeasurable (fun x => ENNReal.ofReal (‖f x‖ ^ 2)) μ := by
    simpa only [Pi.pow_apply] using
      ((Lp.aestronglyMeasurable f).norm.pow 2).aemeasurable.ennreal_ofReal
  simpa only [ENNReal.toReal_ofReal (sq_nonneg _)] using
    (integral_withDensity_eq_integral_toReal_smul₀ hm
      (ae_of_all _ fun _ => ENNReal.ofReal_lt_top) (fun x => φ (q x)))

/-- The bounded Borel functional calculus is actual pointwise multiplication. -/
theorem offDiagOpB_eq_mulL2 (q : α → ℝ) (hq : Measurable q)
    (φ : ℝ → ℂ) (hφ : Measurable φ) (M : ℝ) (hM : ∀ x, ‖φ x‖ ≤ M) (hM0 : 0 ≤ M) :
    BorelPVM.offDiagOpB (borelPVM q hq) φ hφ hM =
      mulL2 (hφ.comp hq) (ae_of_all μ fun x => hM (q x)) hM0 := by
  symm
  apply BorelPVM.eq_offDiagOpB_of_inner
  intro x y
  apply BorelPVM.inner_eq_offDiagIntegralB_of_diag
  intro f
  rw [L2.inner_def, integral_scalarMeasure q hq f φ hφ]
  apply integral_congr_ae
  filter_upwards [mulL2_coeFn (hφ.comp hq) (ae_of_all μ fun x => hM (q x)) hM0 f] with x hx
  rw [hx, ← smul_eq_mul, inner_smul_right, inner_self_eq_norm_sq_to_K]
  simp only [Complex.real_smul, Complex.ofReal_pow, Function.comp_apply]
  ring_nf
  rfl

/-- The spectral exponential has precisely the positive-frequency phase convention. -/
theorem expOp_eq_phaseL2 (q : α → ℝ) (hq : Measurable q) (t : ℝ) :
    (borelPVM (μ := μ) q hq).expOp t = phaseL2 q hq t := by
  unfold BorelPVM.expOp
  rw [offDiagOpB_eq_mulL2 q hq (expFun t) (expFun_measurable t) 1
    (fun s => (BorelPVM.expFun_norm t s).le) zero_le_one]
  ext1 f
  apply Lp.ext
  filter_upwards [mulL2_coeFn ((expFun_measurable t).comp hq)
    (ae_of_all μ fun x => (BorelPVM.expFun_norm t (q x)).le) zero_le_one f,
    phaseL2_coeFn q hq t f] with x hx hy
  rw [hx, hy]
  simp [expFun, phaseSymbol, Complex.ofReal_mul, mul_assoc]

namespace Controls

/-- A genuinely continuous, correlated four-coordinate map. -/
def diagonalMap (x : ℝ) : Fin 4 → ℝ := fun _ => x

theorem diagonalMap_measurable : Measurable diagonalMap := by
  unfold diagonalMap
  fun_prop

/-- A normalized nonzero packet in L² of infinite Lebesgue measure. -/
def packet : Lp ℂ 2 (volume : Measure ℝ) :=
  indicatorConstLp (s := Ico (0 : ℝ) 1) 2 measurableSet_Ico (by simp) (1 : ℂ)

@[simp] theorem norm_packet : ‖packet‖ = 1 := by
  rw [packet, norm_indicatorConstLp (by norm_num) (by norm_num)]
  norm_num

private def band : Set (Fin 4 → ℝ) := (fun p => p 0) ⁻¹' Ico 0 1
private theorem band_measurable : MeasurableSet band :=
  measurableSet_Ico.preimage (measurable_pi_apply 0)

theorem interval_packet_kept :
    ((borelPVM4 diagonalMap diagonalMap_measurable).proj band band_measurable).toClm
      packet = packet := by
  apply Lp.ext
  filter_upwards [borelPVM4_coeFn diagonalMap diagonalMap_measurable band band_measurable packet,
    indicatorConstLp_coeFn (p := 2) (hs := measurableSet_Ico)
      (hμs := (by simp : (volume : Measure ℝ) (Ico (0 : ℝ) 1) ≠ ∞)) (c := (1 : ℂ))]
    with x hx hp
  change _ = packet x
  rw [hx]
  by_cases hm : x ∈ Ico (0 : ℝ) 1
  · simp [band, diagonalMap, hm]
  · change (diagonalMap ⁻¹' band).indicator packet x = packet x
    have hn : packet x = 0 := by simpa [packet, hm] using hp
    simp [band, diagonalMap, hm, hn]

theorem interval_projection_nonzero :
    (borelPVM4 (μ := volume) diagonalMap diagonalMap_measurable).proj band band_measurable ≠
      OrthogonalProjection.zero := by
  intro h
  have he := congrArg (fun P : OrthogonalProjection (Lp ℂ 2 (volume : Measure ℝ)) =>
    P.toClm packet) h
  change ((borelPVM4 diagonalMap diagonalMap_measurable).proj
    band band_measurable).toClm packet = 0 at he
  rw [interval_packet_kept] at he
  have hn := congrArg norm he
  simp at hn

/-- A nonempty spectral singleton has zero projection in this continuous model. -/
theorem singleton_zero :
    (borelPVM4 (μ := volume) diagonalMap diagonalMap_measurable).proj {0}
      (MeasurableSet.singleton 0) = OrthogonalProjection.zero := by
  apply borelPVM4_proj_eq_zero_of_ae
  filter_upwards [Measure.ae_ne (volume : Measure ℝ) 0] with x hx
  intro he
  have h0 := congrFun (Set.mem_singleton_iff.mp he) 0
  exact hx h0

/-- The actual spectral exponential moves a nonzero two-frequency state. -/
theorem spectral_exponential_moves_vector :
    (borelPVM (μ := Measure.count) (fun i : Fin 2 => (i : ℝ))
      (measurable_of_countable _)).expOp Real.pi
      (Lp.const 2 (Measure.count : Measure (Fin 2)) (1 : ℂ)) ≠
      Lp.const 2 (Measure.count : Measure (Fin 2)) (1 : ℂ) := by
  rw [expOp_eq_phaseL2]
  exact two_frequency_moves_vector

end Controls

#check @borelPVM
#check @borelPVM4
#check @borelPVM4_marginal
#check @expOp_eq_phaseL2
#check @indicatorProjection
#check @indicatorOp_eq_zero_of_ae
assert_pure_kernel indicatorProjection
assert_pure_kernel indicatorOp_union
assert_pure_kernel indicatorOp_eq_zero_of_ae
assert_pure_kernel indicatorOp_iUnion_disjoint
assert_pure_kernel borelPVM
assert_pure_kernel borelPVM4
assert_pure_kernel borelPVM4_marginal
assert_pure_kernel borelPVM4_proj_eq_zero_of_ae
assert_pure_kernel scalarMeasure_eq_map
assert_pure_kernel integral_scalarMeasure
assert_pure_kernel offDiagOpB_eq_mulL2
assert_pure_kernel expOp_eq_phaseL2
#print axioms expOp_eq_phaseL2
assert_pure_kernel Controls.spectral_exponential_moves_vector
assert_pure_kernel Controls.norm_packet
assert_pure_kernel Controls.interval_packet_kept
assert_pure_kernel Controls.interval_projection_nonzero
assert_pure_kernel Controls.singleton_zero

end PhysProof.MeasurableMapPVMOnL2
