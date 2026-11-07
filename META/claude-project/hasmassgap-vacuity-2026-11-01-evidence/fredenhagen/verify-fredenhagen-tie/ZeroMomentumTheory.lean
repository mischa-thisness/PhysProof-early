import ZeroMomentumVacuum

/-!
# A Wightman theory with a mass gap and a degenerate zero eigenvalue

Read-only review file, not part of the build.

Every field of `WightmanTheory` holds, `hasMassGap Δ` holds, and the zero spectral subspace of `P₀` is
not the line of the vacuum. So the hypothesis `ZeroEnergyNondegenerate` is not derivable from the stored
fields, and Fredenhagen's conclusion fails here. The fields of this theory are zero, because the
structure has no cyclicity clause that would forbid that.
-/

noncomputable section
open MeasureTheory Set Filter Matrix
open scoped ENNReal Topology

namespace PhysProof.WightmanTie.ZeroMomentumModel
open MeasurableMapPVMOnL2 UnboundedOperator MassShellLorentz Fredenhagen
open FreeScalarLocalityBoundaryMatching Commutation

variable (Δ : ℝ) (hΔ : 0 < Δ)

/-- The joint momentum measure: indicator multipliers pulled back through `q`. -/
def jointPVM : BorelPVM4 HH := borelPVM4 (q Δ) (measurable_q Δ)

/-- The coordinate translation groups. -/
def transGroup (μ : Fin 4) : StronglyContUnitaryGroup HH :=
  ((jointPVM Δ).marginalPVMB μ).unitaryGroup

theorem Tmap_translation (a : X) (p : X) : Tmap ((a, (1 : SL2C)) : PoincareCover) p = p := by
  change (sl2c_to_lorentz (1 : SL2C)).val.transpose *ᵥ p = p
  rw [map_one, RestrictedLorentzGroup.one_val, Matrix.transpose_one, Matrix.one_mulVec]

/-- **The coordinate translations are the spectral groups of the joint measure's marginals.** -/
theorem U_coordinate (μ : Fin 4) (t : ℝ) :
    U Δ (((Pi.single μ t : X), (1 : SL2C)) : PoincareCover) = ((jointPVM Δ).marginalPVMB μ).expOp t := by
  have he : ((jointPVM Δ).marginalPVMB μ).expOp t =
      phaseL2 (μ := meas) (fun x => q Δ x μ) ((measurable_pi_apply μ).comp (measurable_q Δ)) t :=
    expOp_eq_phaseL2 (μ := meas) (fun x => q Δ x μ) ((measurable_pi_apply μ).comp (measurable_q Δ)) t
  rw [he]
  apply ContinuousLinearMap.ext
  intro f
  apply Lp.ext
  filter_upwards [U_coeFn Δ (((Pi.single μ t : X), (1 : SL2C)) : PoincareCover) f,
    phaseL2_coeFn (fun x => q Δ x μ) ((measurable_pi_apply μ).comp (measurable_q Δ)) t f] with p h1 h2
  rw [h1, h2, Tmap_translation]
  congr 1
  unfold phaseSymbol
  congr 2
  change ((1 * ((Pi.single μ t : X) ⬝ᵥ q Δ p) : ℝ) : ℂ) = _
  rw [single_dotProduct, one_mul]

/-- **The model.** Every stored field of `WightmanTheory`, at the cost of zero smeared fields. -/
def theory : WightmanTheory Unit HH where
  separable := by
    have : Fact ((2 : ENNReal) ≠ ⊤) := ⟨ENNReal.ofNat_ne_top⟩
    have : SecondCountableTopology HH := MeasureTheory.Lp.SecondCountableTopology
    exact TopologicalSpace.SecondCountableTopology.to_separableSpace
  commonDomain := ⊤
  domain_dense := by
    simp only [Submodule.top_coe]
    exact dense_univ
  vacuum := vac
  vacuum_in_domain := trivial
  vacuum_norm := vac_norm
  poincareRep := U Δ
  poincareRep_mul := U_mul hΔ
  poincareRep_one := U_one Δ
  poincareRep_unitary := U_inner Δ
  vacuum_invariant := U_vac hΔ
  vacuum_unique := vacuum_unique_model
  energyMomentumOp := fun μ => (transGroup Δ μ).generator
  momentum_selfAdjoint := fun μ => stones_theorem_reverse _
  translations_generated := fun μ =>
    ⟨transGroup Δ μ, fun t => (U_coordinate Δ μ t).symm, Set.Subset.rfl, Set.Subset.rfl⟩
  spectralMeasureH :=
    ⟨(jointPVM Δ).marginalPVMB 0, BorelPVM.representsBW_of_eq_unbOperatorB _ _ _
      (BorelPVM.unitaryGroup_generator _)⟩
  jointSpectralMeasure :=
    ⟨jointPVM Δ, fun μ => BorelPVM.representsBW_of_eq_unbOperatorB _ _ _
      (BorelPVM.unitaryGroup_generator _)⟩
  spectralCondition := fun S hS hcone => by
    refine borelPVM4_proj_eq_zero_of_preimage_empty (μ := meas) (q Δ) (measurable_q Δ) S hS
      (Set.eq_empty_of_forall_notMem ?_)
    intro p hp
    exact hcone hp (q_mem_cone hΔ p)
  fieldMap := fun _ _ => 0
  spinRep := fun _ _ _ => 1
  poincareRep_domain := fun _ _ => trivial
  covariance := fun g α f x => by simp
  locality := fun _ _ _ _ _ _ => rfl

/-! ## Two bump vectors -/

/-- The indicator of a set of finite measure. -/
def bump (S : Set X) (hS : MeasurableSet S) (hfin : meas S ≠ ⊤) : HH :=
  indicatorConstLp 2 hS hfin (1 : ℂ)

theorem bump_coeFn (S : Set X) (hS : MeasurableSet S) (hfin : meas S ≠ ⊤) :
    (bump S hS hfin : X → ℂ) =ᵐ[meas] S.indicator fun _ => (1 : ℂ) :=
  indicatorConstLp_coeFn

theorem bump_ne_zero (S : Set X) (hS : MeasurableSet S) (hfin : meas S ≠ ⊤) (hpos : 0 < meas S) :
    bump S hS hfin ≠ 0 := by
  intro h
  have hn : ‖bump S hS hfin‖ = 0 := by rw [h, norm_zero]
  rw [bump, norm_indicatorConstLp (by norm_num) (by norm_num)] at hn
  simp only [norm_one, one_mul] at hn
  have hr : 0 < meas.real S := ENNReal.toReal_pos hpos.ne' hfin
  have : 0 < meas.real S ^ (1 / (2 : ENNReal).toReal) := Real.rpow_pos_of_pos hr _
  linarith

theorem ball_meas_ne_top (c : X) (r : ℝ) : meas (Metric.ball c r) ≠ ⊤ := by
  have h1 : (volume : Measure X) (Metric.ball c r) ≠ ⊤ := measure_ball_lt_top.ne
  have h2 : (Measure.dirac (0 : X)) (Metric.ball c r) ≠ ⊤ := by
    have : (Measure.dirac (0 : X)) (Metric.ball c r) ≤ 1 := prob_le_one
    exact ne_top_of_le_ne_top ENNReal.one_ne_top this
  simp only [meas, Measure.add_apply]
  exact ENNReal.add_ne_top.mpr ⟨h1, h2⟩

theorem ball_meas_pos (c : X) {r : ℝ} (hr : 0 < r) : 0 < meas (Metric.ball c r) := by
  have h1 : 0 < (volume : Measure X) (Metric.ball c r) := Metric.measure_ball_pos _ _ hr
  simp only [meas, Measure.add_apply]
  exact h1.trans_le le_self_add

/-! ## The gap -/

/-- The bump in the band. -/
def bandCenter : X := ![2 * Δ, 0, 0, 0]

include hΔ in
theorem ball_sub_band {p : X} (hp : p ∈ Metric.ball (bandCenter Δ) (Δ / 4)) : p ∈ band Δ := by
  have hd : ∀ i, dist (p i) (bandCenter Δ i) < Δ / 4 :=
    (dist_pi_lt_iff (by positivity)).mp hp
  have h0 := abs_lt.mp (hd 0)
  have h1 := abs_lt.mp (hd 1)
  have h2 := abs_lt.mp (hd 2)
  have h3 := abs_lt.mp (hd 3)
  simp only [bandCenter, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val,
    sub_zero] at h0 h1 h2 h3
  constructor
  · linarith [h0.1]
  · rw [lorentzInner_apply]
    nlinarith [h0.1, h1.1, h1.2, h2.1, h2.2, h3.1, h3.2, pow_pos hΔ 2]

include hΔ in
/-- **`qft.hasMassGap Δ` holds in the model.** -/
theorem theory_hasMassGap : (theory Δ hΔ).hasMassGap Δ := by
  refine ⟨hΔ, ?_, ?_⟩
  · intro S hS hsub
    refine borelPVM4_proj_eq_zero_of_preimage_empty (μ := meas) (q Δ) (measurable_q Δ)
      ((fun p => p 0) ⁻¹' S) ((measurable_pi_apply 0) hS) (Set.eq_empty_of_forall_notMem ?_)
    intro p hp
    have hmem : q Δ p 0 ∈ S := hp
    have := hsub hmem
    rcases q_zero_cases (Δ := Δ) p with h | h
    · rw [h] at this
      exact absurd this.1 (lt_irrefl _)
    · exact absurd this.2 (not_lt.mpr h)
  · intro hzero
    let B := Metric.ball (bandCenter Δ) (Δ / 4)
    have hBm : MeasurableSet B := Metric.isOpen_ball.measurableSet
    let f := bump B hBm (ball_meas_ne_top _ _)
    apply bump_ne_zero B hBm (ball_meas_ne_top _ _) (ball_meas_pos _ (by positivity))
    have hE : ((theory Δ hΔ).spectralMeasureH.pvm.proj (Ici Δ) measurableSet_Ici).toClm f = 0 := by
      rw [hzero]
      rfl
    have hco := borelPVM4_coeFn (μ := meas) (q Δ) (measurable_q Δ) ((fun p => p 0) ⁻¹' Ici Δ)
      ((measurable_pi_apply 0) measurableSet_Ici) f
    apply Lp.ext
    have hE' : ((jointPVM Δ).proj ((fun p => p 0) ⁻¹' Ici Δ)
        ((measurable_pi_apply 0) measurableSet_Ici)).toClm f = 0 := hE
    change ((borelPVM4 (μ := meas) (q Δ) (measurable_q Δ)).proj ((fun p => p 0) ⁻¹' Ici Δ)
        ((measurable_pi_apply 0) measurableSet_Ici)).toClm f = 0 at hE'
    rw [hE'] at hco
    filter_upwards [hco, bump_coeFn B hBm (ball_meas_ne_top _ _), Lp.coeFn_zero ℂ 2 meas] with p h1 h2 h3
    change f p = (0 : HH) p
    rw [h3]
    by_cases hpB : p ∈ B
    · have hband := ball_sub_band Δ hΔ hpB
      have hmem : p ∈ q Δ ⁻¹' ((fun p => p 0) ⁻¹' Ici Δ) := by
        change Δ ≤ q Δ p 0
        rw [q_of_mem hband]
        exact hband.1
      rw [Set.indicator_of_mem hmem] at h1
      rw [← h1]
      exact h3.symm ▸ rfl
    · have : f p = 0 := by
        change bump B hBm (ball_meas_ne_top _ _) p = 0
        rw [h2, Set.indicator_of_notMem hpB]
      exact this

/-! ## The degeneracy -/

def offCenter : X := ![-1, 0, 0, 0]

include hΔ in
theorem off_band {p : X} (hp : p ∈ Metric.ball offCenter (1 / 2)) : p ∉ band Δ ∧ p ≠ 0 ∧ p 0 < 0 := by
  have hd := (dist_pi_lt_iff (by norm_num)).mp hp 0
  have h0 := abs_lt.mp hd
  simp only [offCenter, Matrix.cons_val_zero] at h0
  have hneg : p 0 < 0 := by linarith [h0.2]
  refine ⟨?_, ?_, hneg⟩
  · rintro ⟨h, -⟩
    linarith
  · rintro rfl
    simp at hneg

/-- The off-band bump. -/
def offBump : HH :=
  bump (Metric.ball offCenter (1 / 2)) Metric.isOpen_ball.measurableSet (ball_meas_ne_top _ _)

theorem offBump_fixed (t : ℝ) :
    (theory Δ hΔ).poincareRep (timeElement t) offBump = offBump := by
  change U Δ (((Pi.single 0 t : X), (1 : SL2C)) : PoincareCover) offBump = offBump
  apply Lp.ext
  filter_upwards [U_coeFn Δ (((Pi.single 0 t : X), (1 : SL2C)) : PoincareCover) offBump,
    bump_coeFn (Metric.ball offCenter (1 / 2)) Metric.isOpen_ball.measurableSet
      (ball_meas_ne_top _ _)] with p h1 h2
  rw [h1, Tmap_translation]
  by_cases hp : p ∈ Metric.ball offCenter (1 / 2)
  · have hfreq : freq Δ (Pi.single 0 t : X) p = 0 := by
      unfold freq
      rw [q_of_not_mem (off_band Δ hΔ hp).1, dotProduct_zero]
    have hphase : phaseSymbol (freq Δ (Pi.single 0 t : X)) 1 p = 1 := by
      unfold phaseSymbol
      rw [hfreq]
      simp
    change phaseSymbol (freq Δ (Pi.single 0 t : X)) 1 p * _ = _
    rw [hphase, one_mul]
  · have h0 : offBump p = 0 := by
      change bump (Metric.ball offCenter (1 / 2)) Metric.isOpen_ball.measurableSet
        (ball_meas_ne_top _ _) p = 0
      rw [h2, Set.indicator_of_notMem hp]
    rw [h0, mul_zero]

/-- **The zero spectral subspace is not the vacuum line.** -/
theorem theory_not_nondegenerate : ¬ ZeroEnergyNondegenerate (theory Δ hΔ) := by
  rw [zeroEnergyNondegenerate_iff_timeUnique]
  intro h
  obtain ⟨c, hc⟩ := h offBump (offBump_fixed Δ hΔ)
  have hc' : offBump = c • vac := hc
  have hBm : MeasurableSet (Metric.ball offCenter (1 / 2)) := Metric.isOpen_ball.measurableSet
  have hpos := ball_meas_pos offCenter (r := 1 / 2) (by norm_num)
  have hae : ∀ᵐ p ∂meas, p ∉ Metric.ball offCenter (1 / 2) := by
    filter_upwards [bump_coeFn (Metric.ball offCenter (1 / 2)) hBm (ball_meas_ne_top _ _),
      vac_coeFn, Lp.coeFn_smul c vac] with p h1 h2 h3
    intro hp
    have hne0 := (off_band Δ hΔ hp).2.1
    have hb : offBump p = 1 := by
      change bump (Metric.ball offCenter (1 / 2)) hBm (ball_meas_ne_top _ _) p = 1
      rw [h1, Set.indicator_of_mem hp]
    have hv : (c • vac : HH) p = 0 := by
      rw [h3, Pi.smul_apply, h2, Set.indicator_of_notMem (by simpa using hne0), smul_zero]
    have heq : offBump p = (c • vac : HH) p := congrFun (congrArg (fun v : HH => (v : X → ℂ)) hc') p
    rw [hb, hv] at heq
    exact one_ne_zero heq
  have hnull : meas (Metric.ball offCenter (1 / 2)) = 0 := measure_eq_zero_iff_ae_notMem.mpr hae
  rw [hnull] at hpos
  exact lt_irrefl _ hpos

/-! ## Headlines -/

include hΔ in
/-- **`vacuum_unique` does not give nondegeneracy.** A theory with every stored field, a mass gap, and a
zero spectral subspace larger than the vacuum line. This confirms the reviewers' claim in the kernel. -/
theorem vacuum_unique_does_not_give_nondegeneracy :
    ∃ qft : WightmanTheory Unit HH, qft.hasMassGap Δ ∧ ¬ ZeroEnergyNondegenerate qft ∧
      ¬ LorentzTrivialOnZeroEnergy qft :=
  ⟨theory Δ hΔ, theory_hasMassGap Δ hΔ, theory_not_nondegenerate Δ hΔ, fun h =>
    theory_not_nondegenerate Δ hΔ ((zeroEnergyNondegenerate_iff_lorentzTrivial _).mpr h)⟩

/-- **Fredenhagen's conclusion is false in the model at its own gap.** -/
theorem theory_bound_false : ¬ FredenhagenBoundAt (theory Δ hΔ) Δ := fun h =>
  theory_not_nondegenerate Δ hΔ
    ((fredenhagenBoundAt_iff _ (theory_hasMassGap Δ hΔ)).mp h)

/-- **The net-level theorem needs the hypothesis, even with cyclicity.** -/
theorem cyclic_realization_without_clustering :
    (scalarLocalRealization (theory Δ hΔ)).IsCyclic ∧
      (theory Δ hΔ).hasMassGap Δ ∧
      ¬ HasCommutationClustering (scalarLocalHK (theory Δ hΔ)) Δ := by
  refine ⟨scalarLocal_isCyclic _, theory_hasMassGap Δ hΔ, fun h => ?_⟩
  exact theory_not_nondegenerate Δ hΔ
    ((scalarLocal_clustering_iff _ (theory_hasMassGap Δ hΔ)).mp h)

/-- The model's fields are zero, as stated at the top of this file. -/
theorem theory_fields_zero : ¬ (theory Δ hΔ).isNontrivial := by
  rintro ⟨α, f, h⟩
  apply h
  refine ⟨0, Subtype.ext ?_⟩
  change (0 : HH) = (0 : ℂ) • vac
  simp

#print axioms U_coordinate
#print axioms theory
#print axioms theory_hasMassGap
#print axioms offBump_fixed
#print axioms theory_not_nondegenerate
#print axioms vacuum_unique_does_not_give_nondegeneracy
#print axioms theory_bound_false
#print axioms cyclic_realization_without_clustering
#print axioms theory_fields_zero

end PhysProof.WightmanTie.ZeroMomentumModel
