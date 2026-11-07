import HasMassGapChain
import Density
import WhiteNoise
import FrameToy
import Separation

/-! Read-only review probe, 2026-11-04. Not part of the build.

The closing corollaries, and every headline with its axiom print. -/

noncomputable section
open Set Filter
open scoped Topology
namespace PhysProof.Commutation
open FreeScalarLocalityBoundaryMatching FreeScalarLorentzFrameClustering

/-! ## The collar predicate is literally the chain's -/

/-- `chain/HasMassGapChain.lean` and `rate/L3_Rate.lean` hold the same definition. -/
theorem collar_defs_agree (hk : HKTheory) (Δ : ℝ) :
    HasMassGapProbe.HasCollarMassGap hk Δ ↔ Lens3.HasCollarMassGap hk Δ := Iff.rfl

/-- **Target 1, stated for the predicate in `chain/HasMassGapChain.lean`.** -/
theorem target1 (hk : HKTheory) {Δ : ℝ} (h : HasCommutationClustering hk Δ) :
    HasMassGapProbe.HasCollarMassGap hk Δ :=
  hasCollarMassGap_of_hasCommutationClustering hk h

/-! ## Elementary structure -/

/-- The set of rates is downward closed in the positive reals. -/
theorem clustering_mono (hk : HKTheory) {Δ Δ' : ℝ} (hΔ' : 0 < Δ') (hle : Δ' ≤ Δ)
    (h : HasCommutationClustering hk Δ) : HasCommutationClustering hk Δ' := by
  obtain ⟨_, C, hC, hb⟩ := h
  refine ⟨hΔ', C, hC, fun a b r hr hc => (hb a b r hr hc).trans ?_⟩
  apply mul_le_mul_of_nonneg_left _ (by positivity)
  apply Real.exp_le_exp.2
  nlinarith

/-- The collar predicate does not imply commutation clustering: the noise net. -/
theorem collar_not_imp_clustering {Δ : ℝ} (hΔ : 0 < Δ) :
    Lens3.HasCollarMassGap Noise.noiseHK Δ ∧ ¬ HasCommutationClustering Noise.noiseHK Δ :=
  ⟨Lens3.hasCollarMassGap_of_hasCausallyCompleteMassGap _
      (HKTheory.hasCausallyCompleteMassGap_of_hasMassGap _ (Noise.noise_hasMassGap hΔ)),
    Noise.noise_not_clustering Δ⟩

/-- The wedge pair has the full lab collar. -/
theorem wedge_lab_collar {a t : ℝ} (ht : |t| < 2 * a) :
    directionTranslate (Pi.single 0 1) t (leftWedge (-a)) ⊆ causalComplement (rightWedge a) := by
  rintro _ ⟨y, hy, rfl⟩ x hx
  have hx' := abs_lt.1 (show |x 0| < x 1 - a from hx)
  have hy' := abs_lt.1 (show |y 0| < -a - y 1 from hy)
  have ht' := abs_lt.1 ht
  rw [gt_iff_lt, lorentzInner_self_eq]
  simp only [Pi.sub_apply, Pi.add_apply, Pi.smul_apply, smul_eq_mul, Pi.single_eq_same,
    Pi.single_eq_of_ne (by decide : (1 : Fin 4) ≠ 0),
    Pi.single_eq_of_ne (by decide : (2 : Fin 4) ≠ 0),
    Pi.single_eq_of_ne (by decide : (3 : Fin 4) ≠ 0), mul_zero, add_zero, mul_one]
  have hS : 0 < x 1 - y 1 := by linarith
  have htime : |y 0 + t - x 0| < x 1 - y 1 := by
    rw [abs_lt]; constructor <;> linarith
  have h1 : (y 0 + t - x 0) ^ 2 < (x 1 - y 1) ^ 2 := by
    rw [← sq_abs]; exact pow_lt_pow_left₀ htime (abs_nonneg _) (by norm_num)
  nlinarith [sq_nonneg (y 2 - x 2), sq_nonneg (y 3 - x 3)]

/-- **Negated control for the collar predicate**, the cell the review record left "not compiled":
the two-point constant net has no collar gap at any rate. -/
theorem twoConst_not_collar (Δ : ℝ) : ¬ Lens3.HasCollarMassGap twoConstHK Δ := by
  intro h
  have hΔ := h.1
  obtain ⟨C, hC, hb⟩ := Lens3.collar_direct h
  have hr : 0 < C / Δ := div_pos hC hΔ
  have key := hb 1 (rightWedge (C / Δ / 2)) (leftWedge (-(C / Δ / 2))) sgn sgn (C / Δ) hr (by
    intro t ht
    rw [Lens3.frameTime_one]
    exact wedge_lab_collar (by rwa [show 2 * (C / Δ / 2) = C / Δ by ring]))
  have hl : twoConstHK.vacuum (twoConstHK.net.embed (rightWedge (C / Δ / 2)) sgn *
        twoConstHK.net.embed (leftWedge (-(C / Δ / 2))) sgn)
      - twoConstHK.vacuum (twoConstHK.net.embed (rightWedge (C / Δ / 2)) sgn) *
        twoConstHK.vacuum (twoConstHK.net.embed (leftWedge (-(C / Δ / 2))) sgn) = 1 := sgn_variance
  rw [hl, norm_one] at key
  have hn : ‖twoConstHK.net.embed (rightWedge (C / Δ / 2)) sgn‖ ≤ 1 := sgn_norm_le
  have hn' : ‖twoConstHK.net.embed (leftWedge (-(C / Δ / 2))) sgn‖ ≤ 1 := sgn_norm_le
  have hexp : Real.exp (-Δ * (C / Δ)) = Real.exp (-C) := by
    congr 1; field_simp
  rw [hexp] at key
  have hle : C * ‖twoConstHK.net.embed (rightWedge (C / Δ / 2)) sgn‖ *
      ‖twoConstHK.net.embed (leftWedge (-(C / Δ / 2))) sgn‖ * Real.exp (-C)
      ≤ C * 1 * 1 * Real.exp (-C) := by
    gcongr
  have := mul_exp_neg_lt_one (C := C)
  nlinarith

/-- So all four predicates fail on the two-point constant net. -/
theorem twoConst_not_hasMassGap (Δ : ℝ) : ¬ twoConstHK.hasMassGap Δ := fun h =>
  twoConst_not_collar Δ (Lens3.hasCollarMassGap_of_hasCausallyCompleteMassGap _
    (HKTheory.hasCausallyCompleteMassGap_of_hasMassGap _ h))

section Free
open BoseFockSpace FreeScalarVacuumAlgebraNet FreeScalarComplexTimeCorrelation
open FreeScalarCompactLocalMode FreeScalarSubregionClustering

variable (m : ℝ) (hm : 0 < m)

/-- On the actual net the commutation and collar predicates coincide. -/
theorem clustering_iff_collar_free {Δ : ℝ} :
    HasCommutationClustering (theory m hm) Δ ↔ Lens3.HasCollarMassGap (theory m hm) Δ :=
  (hasCommutationClustering_iff m hm).trans (Lens3.hasCollarMassGap_iff m hm).symm

/-- On the actual net `hasMassGap` does imply commutation clustering, only because the latter is a
theorem up to the rate cap. -/
theorem hasMassGap_imp_clustering_free {Δ : ℝ} (h : (theory m hm).hasMassGap Δ) :
    HasCommutationClustering (theory m hm) Δ :=
  (hasCommutationClustering_iff m hm).2 ⟨h.1, Lens3.hasMassGap_rate_cap m hm h⟩

/-- **On the actual net itself the separation is conditional on density.** The unconditional version
is on `completion (theory m hm)`, in `Separation.lean`. -/
theorem free_separation_of_density (hd : DensityProbe.OneParticleTubeDensity m hm) {Δ : ℝ}
    (hΔ : 0 < Δ) (hle : Δ ≤ 2 * Real.pi * m) :
    HasCommutationClustering (theory m hm) Δ ∧ ¬ (theory m hm).hasMassGap Δ :=
  ⟨(hasCommutationClustering_iff m hm).2 ⟨hΔ, hle⟩,
    DensityProbe.not_hasMassGap_of_oneParticleTubeDensity m hm hd Δ⟩

/-- **Negated control on the commutation premise.** On the actual net it fails for a local pair: a
nonscalar local observable does not commute with all of its own time translates. -/
theorem premise_fails_on_actual_net :
    ∃ a b : globalAlgebra m hm, ∃ t : ℝ, ¬ Commute (action m hm (timeElement t) a) b := by
  obtain ⟨X, hX0, hXp, _⟩ := local_observable_control m hm
  refine ⟨star (embed m hm box X), embed m hm box X, ?_⟩
  by_contra hall
  push Not at hall
  set a := star (embed m hm box X)
  set b := embed m hm box X
  set cov := vacuumState m hm (a * b) - vacuumState m hm a * vacuumState m hm b with hcov
  have hcovne : cov ≠ 0 := by
    have : cov = vacuumState m hm (star (embed m hm box X) * embed m hm box X) := by
      rw [hcov]
      change vacuumState m hm (star (embed m hm box X) * embed m hm box X) -
        vacuumState m hm (star (embed m hm box X)) * vacuumState m hm (embed m hm box X) = _
      rw [hX0, mul_zero, sub_zero]
    rw [this]
    intro h0
    rw [h0] at hXp
    simp at hXp
  have hpos : 0 < ‖cov‖ := norm_pos_iff.2 hcovne
  set μ := 2 * Real.pi * m with hμ
  have hμpos : 0 < μ := by positivity
  set K := ‖(a : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
    ‖(b : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ with hK
  have hK0 : 0 ≤ K := by positivity
  set C' := K / ‖cov‖ + 1 with hC'
  have hC'pos : 0 < C' := by positivity
  have hbound := covariance_le_norms_of_premise m hm a b (r := C' / μ) (by positivity)
    (fun t _ => hall t)
  have hexp : Real.exp (-(2 * Real.pi * m) * (C' / μ)) = Real.exp (-C') := by
    congr 1
    rw [← hμ]
    field_simp
  rw [hexp] at hbound
  have hlt := mul_exp_neg_lt_one (C := C')
  have hKle : K ≤ ‖cov‖ * C' := by
    rw [hC', mul_add, mul_one, mul_div_cancel₀ _ hpos.ne']
    linarith
  have hep := Real.exp_pos (-C')
  have h1 : K * Real.exp (-C') ≤ ‖cov‖ * (C' * Real.exp (-C')) := by
    calc K * Real.exp (-C') ≤ ‖cov‖ * C' * Real.exp (-C') :=
          mul_le_mul_of_nonneg_right hKle hep.le
      _ = _ := by ring
  have h2 : ‖cov‖ * (C' * Real.exp (-C')) < ‖cov‖ := by
    nlinarith
  linarith

/-- **Negated control on the rate of the published form.** At any rate above `2πm` the published
inequality fails for some pair whose premise holds. So constant one and rate `2πm` are sharp in rate. -/
theorem published_rate_sharp {μ : ℝ} (h : 2 * Real.pi * m < μ) :
    ¬ ∀ (a b : globalAlgebra m hm) (r : ℝ), 0 < r →
      (∀ t : ℝ, |t| < r → Commute (action m hm (timeElement t) a) b) →
      ‖vacuumState m hm (a * b) - vacuumState m hm a * vacuumState m hm b‖ ≤
        Real.exp (-μ * r) * Real.sqrt
          (‖(a : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm).adjoint
              (vacuum (OneParticleSpace m hm))‖ *
            ‖(b : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)
              (vacuum (OneParticleSpace m hm))‖ *
            (‖(a : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)
              (vacuum (OneParticleSpace m hm))‖ *
            ‖(b : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm).adjoint
              (vacuum (OneParticleSpace m hm))‖)) := by
  intro hall
  have hμ : 0 < μ := lt_trans (by positivity) h
  refine free_not_clustering_above m hm h ⟨hμ, 1, one_pos, fun a b r hr hc => ?_⟩
  have h1 := hall a b r hr hc
  have h2 := published_le_norms m hm a b
  refine h1.trans ?_
  rw [one_mul, mul_comm]
  exact mul_le_mul_of_nonneg_right h2 (Real.exp_pos _).le

/-- The completed free net has exact rate set `0 < Δ ≤ 2πm` for commutation clustering, while its
`hasMassGap` fails at every rate. -/
theorem completed_free_summary {Δ : ℝ} :
    (HasCommutationClustering (completion (theory m hm)) Δ ↔ 0 < Δ ∧ Δ ≤ 2 * Real.pi * m) ∧
      ¬ (completion (theory m hm)).hasMassGap Δ :=
  ⟨completion_clustering_exact m hm, completion_not_hasMassGap m hm Δ⟩

end Free

/-! ## Axiom-level consequences -/

/-- The retargeted transfer has a model, so the retarget does not make the pair inconsistent. It has
one only because the one-point net satisfies the predicate. -/
theorem new_transfer_satisfiable :
    ∃ net : (∀ {FI : Type} [Fintype FI] [DecidableEq FI]
        {H : Type} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H],
        WightmanTheory FI H → HKTheory.{0, 0}),
      ∀ {FI : Type} [Fintype FI] [DecidableEq FI]
        {H : Type} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
        (qft : WightmanTheory FI H) (Δ : ℝ), qft.hasMassGap Δ →
          HasCommutationClustering (net qft) Δ :=
  ⟨fun _ => onePointHK, fun _ _ hgap => onePoint_hasCommutationClustering hgap.1⟩

/-- In the noise-net model of the old axiom's statement the new transfer is violated at every gapped
theory. So old transfer implies new transfer only if no gapped `WightmanTheory` exists. -/
theorem noise_model_violates_new {FI : Type} [Fintype FI] [DecidableEq FI]
    {H : Type} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (qft : WightmanTheory FI H) {Δ : ℝ} (hgap : qft.hasMassGap Δ) :
    Noise.noiseHK.hasMassGap Δ ∧ ¬ HasCommutationClustering Noise.noiseHK Δ :=
  Noise.noise_separates hgap.1

/-- The retargeted transfer implies the collar transfer, predicate by predicate. -/
theorem new_transfer_implies_collar_transfer (hk : HKTheory) {Δ : ℝ}
    (h : HasCommutationClustering hk Δ) : Lens3.HasCollarMassGap hk Δ :=
  hasCollarMassGap_of_hasCommutationClustering hk h

end PhysProof.Commutation

/-! ## Every headline, with its axioms -/

-- Target 1
#print axioms PhysProof.Commutation.commute_of_lab_collar
#print axioms PhysProof.Commutation.collar_bound_of_commutation_bound
#print axioms PhysProof.Commutation.hasCollarMassGap_of_hasCommutationClustering
#print axioms PhysProof.Commutation.collar_defs_agree
#print axioms PhysProof.Commutation.target1
-- Frames
#print axioms PhysProof.Commutation.lab_of_directional
#print axioms PhysProof.Commutation.directional_of_lab
#print axioms PhysProof.Commutation.directional_iff
#print axioms PhysProof.Commutation.Toy.toy_clustering
#print axioms PhysProof.Commutation.Toy.toy_not_directional
#print axioms PhysProof.Commutation.Toy.lab_not_imp_directional
#print axioms PhysProof.Commutation.Toy.toy_no_groupLaw
-- Target 2
#print axioms PhysProof.Commutation.commute_swap
#print axioms PhysProof.Commutation.boundary_match_of_premise
#print axioms PhysProof.Commutation.analyticOnNhd_continuation_of_premise
#print axioms PhysProof.Commutation.covariance_le_legs_of_premise
#print axioms PhysProof.Commutation.covariance_le_norms_of_premise
#print axioms PhysProof.Commutation.hasCommutationClustering_iff
#print axioms PhysProof.Commutation.clustering_iff_collar_free
#print axioms PhysProof.Commutation.hasMassGap_imp_clustering_free
-- Target 3
#print axioms PhysProof.Commutation.onePoint_hasCommutationClustering
#print axioms PhysProof.Commutation.twoConst_not_clustering
#print axioms PhysProof.Commutation.twoConst_not_collar
#print axioms PhysProof.Commutation.twoConst_not_hasMassGap
#print axioms PhysProof.Commutation.free_not_clustering_above
#print axioms PhysProof.Commutation.not_clustering_of_nonpos
#print axioms PhysProof.Commutation.premise_fires_every_radius
#print axioms PhysProof.Commutation.premise_fails_on_actual_net
#print axioms PhysProof.Commutation.clustering_mono
-- Target 4
#print axioms PhysProof.Commutation.scalar_hasMassGap
#print axioms PhysProof.Commutation.scalar_not_clustering
#print axioms PhysProof.Commutation.hasMassGap_not_imp_clustering
#print axioms PhysProof.Commutation.complete_not_imp_clustering
#print axioms PhysProof.Commutation.Noise.noiseHK
#print axioms PhysProof.Commutation.Noise.noise_hasGroupLaw
#print axioms PhysProof.Commutation.Noise.quasilocal
#print axioms PhysProof.Commutation.Noise.coin_nonscalar
#print axioms PhysProof.Commutation.Noise.truncated_zero_of_disjoint
#print axioms PhysProof.Commutation.Noise.noise_hasMassGap
#print axioms PhysProof.Commutation.Noise.noise_not_clustering
#print axioms PhysProof.Commutation.Noise.noise_local_pair_fails
#print axioms PhysProof.Commutation.Noise.noise_separates
#print axioms PhysProof.Commutation.collar_not_imp_clustering
#print axioms PhysProof.Commutation.completion
#print axioms PhysProof.Commutation.completion_clustering_iff
#print axioms PhysProof.Commutation.hasMassGap_of_completion
#print axioms PhysProof.Commutation.completion_complete_iff
#print axioms PhysProof.Commutation.completion_clustering_exact
#print axioms PhysProof.Commutation.completion_not_hasMassGap
#print axioms PhysProof.Commutation.clustering_not_imp_hasMassGap
#print axioms PhysProof.Commutation.clustering_hasMassGap_independent
#print axioms PhysProof.Commutation.completed_free_summary
#print axioms PhysProof.Commutation.free_separation_of_density
#print axioms PhysProof.Commutation.old_transfer_model_fails_new
#print axioms PhysProof.Commutation.new_transfer_satisfiable
#print axioms PhysProof.Commutation.noise_model_violates_new
#print axioms PhysProof.Commutation.new_transfer_implies_collar_transfer
-- Target 5
#print axioms PhysProof.Commutation.reflected_product_bound
#print axioms PhysProof.Commutation.covariance_le_sqrt_legs
#print axioms PhysProof.Commutation.covariance_le_published
#print axioms PhysProof.Commutation.published_le_norms
#print axioms PhysProof.Commutation.published_rate_sharp
