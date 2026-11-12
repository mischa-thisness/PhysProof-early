import PhysProof.Physics.QFT.HKClustering.Fredenhagen
import PhysProof.Physics.QFT.FreeField.FreeScalarFiniteTubeCovarianceReduction
import PhysProof.Physics.QFT.FreeField.FreeScalarTimeWidthClustering

/-!
# Fredenhagen's theorem on the actual free massive scalar net

The energy marginal of the momentum PVM generating the public translations satisfies
`GappedVacuum` with mass `2 π m` (the repo's momentum carries the factor `2 π`), and the
nondegeneracy clause is the repo's theorem `zero_energy_eq_rankOne`. A coordinate-time collar gives
`CommutesOnCollar`. There are actual local pairs with all premises and nonzero covariance, at every
radius, so the abstract theorem is not vacuous on the free net.
-/

noncomputable section
open Set Filter
open scoped Topology

namespace PhysProof.FredenhagenFreeNet
open BoseFockSpace Fredenhagen FockAntiunitary
open FreeScalarVacuumAlgebraNet FreeScalarUniformCovarianceTransfer
open FreeScalarFiniteTubeCovarianceReduction FreeScalarLorentzFrameClustering
open FreeScalarLocalityBoundaryMatching FreeScalarInvariantDistanceClustering
open FreeScalarSubregionClustering FreeScalarTimeWidthClustering
open FreeScalarCompactLocalMode FreeScalarSeparatedCovarianceNonzero
open FreeScalarTubeBoundaryGluing FreeScalarLocalityNeighborhood
open FreeScalarVacuumSpectralProjection

set_option allowUnsafeReducibility true in
attribute [local reducible] BoseFockSpace ScalarFockSpace

variable (m : ℝ) (hm : 0 < m)

/-- The energy PVM of the public time translations. -/
abbrev energyPVM : BorelPVM (BoseFockSpace (OneParticleSpace m hm)) :=
  (FreeScalarTranslationSpectrum.momentumPVM m hm).marginalPVMB 0

/-- **All of Fredenhagen's spectral hypotheses hold on the free net**, including nondegeneracy. -/
theorem free_gappedVacuum :
    GappedVacuum (energyPVM m hm) (2 * Real.pi * m) (vacuum (OneParticleSpace m hm)) := by
  have hpos : 0 < 2 * Real.pi * m := by positivity
  refine ⟨hpos, ?_, vacuum_norm _, zero_energy_eq_rankOne m hm⟩
  apply OrthogonalProjection.ext_toClm
  apply ContinuousLinearMap.ext
  intro Ψ
  have hd : Disjoint ({0} : Set ℝ) (Ici (2 * Real.pi * m)) := by
    rw [Set.disjoint_singleton_left]
    exact not_le_of_gt hpos
  rw [BorelPVM.proj_compl (energyPVM m hm)
      ((measurableSet_singleton 0).union measurableSet_Ici) Ψ,
    BorelPVM.proj_pair_add (energyPVM m hm) (measurableSet_singleton 0) measurableSet_Ici hd Ψ,
    zero_energy_eq_rankOne m hm, above_threshold_eq_id_sub_rankOne m hm]
  simp [OrthogonalProjection.zero]

theorem expOp_eq_poincare (t : ℝ) :
    (energyPVM m hm).expOp t = poincare m hm (timeElement t) :=
  FreeScalarTranslationSpectrum.coordinate_expOp_eq_poincare m hm 0 t

/-- **A coordinate-time collar gives the commutation premise on the actual operators.** -/
theorem commutesOnCollar (O V : Set MinkowskiSpace) (r : ℝ)
    (hcollar : ∀ t : ℝ, |t| < r →
      poincareActOnRegion (timeElement t) V ⊆ causalComplement O)
    (A : regionAlgebra m hm O) (B : regionAlgebra m hm V) :
    CommutesOnCollar (energyPVM m hm) r
      ((embed m hm O A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm))
      ((embed m hm V B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)) := by
  intro t ht
  have hc : Commute (embed m hm O A) (action m hm (timeElement (-t)) (embed m hm V B)) := by
    obtain ⟨B', hB'⟩ := action_compatible m hm (timeElement (-t)) V B
    rw [hB']
    exact locality m hm O _ (hcollar (-t) (by rwa [abs_neg])) A B'
  let E := energyPVM m hm
  have hUU : ∀ (s : ℝ) (x : BoseFockSpace (OneParticleSpace m hm)),
      E.expOp s (E.expOp (-s) x) = x := by
    intro s x
    change ((E.expOp s).comp (E.expOp (-s))) x = x
    rw [BorelPVM.expOp_comp, add_neg_cancel, BorelPVM.expOp_zero]
    rfl
  have hval := congrArg (fun X : globalAlgebra m hm =>
    (X : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)) hc.eq
  have hop : ∀ Φ : BoseFockSpace (OneParticleSpace m hm),
      (embed m hm O A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)
        (E.expOp (-t) ((embed m hm V B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)
          (E.expOp t Φ))) =
      E.expOp (-t) ((embed m hm V B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)
        (E.expOp t ((embed m hm O A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) Φ))) := by
    intro Φ
    have h1 := congrArg (fun T : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm => T Φ) hval
    have hinv : (timeElement (-t))⁻¹ = timeElement t := by
      rw [timeElement_neg, inv_inv]
    change (embed m hm O A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)
        (conjugation m hm (timeElement (-t))
          (embed m hm V B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) Φ) =
      conjugation m hm (timeElement (-t))
        (embed m hm V B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)
        ((embed m hm O A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) Φ) at h1
    rw [conjugation_apply, conjugation_apply, hinv] at h1
    simpa only [expOp_eq_poincare, E] using h1
  apply ContinuousLinearMap.ext
  intro Ψ
  change E.expOp t ((embed m hm O A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)
      (E.expOp (-t) ((embed m hm V B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) Ψ))) =
    (embed m hm V B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)
      (E.expOp t ((embed m hm O A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)
        (E.expOp (-t) Ψ)))
  have h2 := hop (E.expOp (-t) Ψ)
  rw [hUU t Ψ] at h2
  rw [h2, hUU t]

/-- **The theorem on the free net, exact prefactor.** Exponent `2 π m r` for a time collar of radius
`r`, with no constant and with the vacuum legs in the geometric mean. -/
theorem free_net_fredenhagen (O V : Set MinkowskiSpace) {r : ℝ} (hr : 0 < r)
    (hcollar : ∀ t : ℝ, |t| < r →
      poincareActOnRegion (timeElement t) V ⊆ causalComplement O)
    (A : regionAlgebra m hm O) (B : regionAlgebra m hm V) :
    let A₁ : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm := embed m hm O A
    let B₁ : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm := embed m hm V B
    let Ω : ScalarFockSpace m hm := vacuum (OneParticleSpace m hm)
    ‖vacuumState m hm (embed m hm O A * embed m hm V B) -
        vacuumState m hm (embed m hm O A) * vacuumState m hm (embed m hm V B)‖ ≤
      Real.exp (-(2 * Real.pi * m) * r) *
        Real.sqrt (‖A₁.adjoint Ω‖ * ‖B₁ Ω‖ * ‖A₁ Ω‖ * ‖B₁.adjoint Ω‖) :=
  fredenhagen_open (free_gappedVacuum m hm) hr (commutesOnCollar m hm O V r hcollar A B)

/-! ## Non-vacuity on the actual net -/

/-- Spatial center at distance `R`. Same geometry as the review's `L3_Controls.lean`. -/
def far (R : ℝ) : MinkowskiSpace := ![0, R, 0, 0]

theorem far_collar {R : ℝ} {x : MinkowskiSpace} (hx : x ∈ Metric.ball (far R) (1 / 4))
    (t : ℝ) (ht : |t| < R - 9 / 2) :
    poincareActOnRegion (timeElement t) (poincareActOnRegion (translationElement x) box) ⊆
      causalComplement box := by
  have hc0 : |x 0| < 1 / 4 := by
    have hnorm : ‖x - far R‖ < 1 / 4 := by simpa [dist_eq_norm] using hx
    have hi := norm_le_pi_norm (x - far R) 0
    simp only [Pi.sub_apply, Real.norm_eq_abs] at hi
    have : far R 0 = 0 := rfl
    rw [this, sub_zero] at hi
    linarith
  have hc1 : |x 1 - R| < 1 / 4 := by
    have hnorm : ‖x - far R‖ < 1 / 4 := by simpa [dist_eq_norm] using hx
    have hi := norm_le_pi_norm (x - far R) 1
    simp only [Pi.sub_apply, Real.norm_eq_abs] at hi
    have : far R 1 = R := rfl
    rw [this] at hi
    linarith
  rw [timeElement, translation_region, translationElement, translation_region]
  rintro _ ⟨_, ⟨w, hw, rfl⟩, rfl⟩ a ha
  have ha0 := abs_lt.mp (ha 0)
  have ha1 := abs_lt.mp (ha 1)
  have hw0 := abs_lt.mp (hw 0)
  have hw1 := abs_lt.mp (hw 1)
  have ht' := abs_lt.mp ht
  have hc0' := abs_lt.mp hc0
  have hc1' := abs_lt.mp hc1
  rw [gt_iff_lt, lorentz_square]
  simp only [Pi.sub_apply, Pi.add_apply, Pi.single_eq_same,
    Pi.single_eq_of_ne (by decide : (1 : Fin 4) ≠ 0),
    Pi.single_eq_of_ne (by decide : (2 : Fin 4) ≠ 0),
    Pi.single_eq_of_ne (by decide : (3 : Fin 4) ≠ 0), add_zero]
  have hs : R - 9 / 4 < w 1 + x 1 - a 1 := by linarith
  have htime : |w 0 + x 0 + t - a 0| < R - 9 / 4 := by
    rw [abs_lt]; constructor <;> linarith
  have hRpos : 0 < R - 9 / 4 := lt_of_le_of_lt (abs_nonneg _) htime
  have h1 : (w 0 + x 0 + t - a 0) ^ 2 < (R - 9 / 4) ^ 2 := by
    rw [← sq_abs]; exact pow_lt_pow_left₀ htime (abs_nonneg _) (by norm_num)
  have h2 : (R - 9 / 4) ^ 2 < (w 1 + x 1 - a 1) ^ 2 :=
    pow_lt_pow_left₀ hs hRpos.le (by norm_num)
  nlinarith [sq_nonneg (w 2 + x 2 - a 2), sq_nonneg (w 3 + x 3 - a 3)]

theorem far_interior {R : ℝ} (hR : 9 / 2 < R) :
    Metric.ball (far R) (1 / 4) ⊆ interior (localityDomain box box) := by
  apply Metric.isOpen_ball.subset_interior_iff.mpr
  intro x hx
  have h := far_collar hx 0 (by rw [abs_zero]; linarith)
  have ht0 : timeElement 0 = 1 := by
    apply Prod.ext
    · change (Pi.single 0 (0 : ℝ) : MinkowskiSpace) = 0
      simp
    · rfl
  rw [ht0] at h
  have hone : poincareActOnRegion (1 : PoincareCover)
      (poincareActOnRegion (translationElement x) box) =
      poincareActOnRegion (translationElement x) box := by
    have : (1 : PoincareCover) = ((0 : MinkowskiSpace), (1 : SL2C)) := rfl
    rw [this, translation_region]
    simp
  rw [hone] at h
  exact h

/-- **Non-vacuity at every radius.** On the actual free net, for every `r > 0` there are bounded
operators satisfying all of Fredenhagen's premises at `τ = r` with NONZERO covariance. The operators
are actual local observables. So the inequality is `0 < ‖cov‖ ≤ e^{-2π m r} √(...)`. -/
theorem free_net_nonvacuous (r : ℝ) (hr : 0 < r) :
    ∃ A B : BoseFockSpace (OneParticleSpace m hm) →L[ℂ] BoseFockSpace (OneParticleSpace m hm),
      GappedVacuum (energyPVM m hm) (2 * Real.pi * m) (vacuum (OneParticleSpace m hm)) ∧
      CommutesOnCollar (energyPVM m hm) r A B ∧
      covariance (vacuum (OneParticleSpace m hm)) A B ≠ 0 ∧
      0 < ‖covariance (vacuum (OneParticleSpace m hm)) A B‖ ∧
      ‖covariance (vacuum (OneParticleSpace m hm)) A B‖ ≤
        Real.exp (-(2 * Real.pi * m) * r) *
          Real.sqrt (‖A.adjoint (vacuum (OneParticleSpace m hm))‖ *
            ‖B (vacuum (OneParticleSpace m hm))‖ *
            ‖A (vacuum (OneParticleSpace m hm))‖ *
            ‖B.adjoint (vacuum (OneParticleSpace m hm))‖) := by
  obtain ⟨C, _, _, _, hh⟩ := local_observable_nonzero_control m hm
  obtain ⟨x, hx, hne⟩ := hh (Metric.ball (far (r + 9 / 2)) (1 / 4)) Metric.isOpen_ball
    ⟨far (r + 9 / 2), Metric.mem_ball_self (by norm_num)⟩ (far_interior (by linarith))
  have hcollar : ∀ t : ℝ, |t| < r →
      poincareActOnRegion (timeElement t) (poincareActOnRegion (translationElement x) box) ⊆
        causalComplement box := fun t ht => far_collar hx t (by linarith)
  let D := transform m hm (translationElement x) box C
  have hc := commutesOnCollar m hm box _ r hcollar (star C) D
  have hcov : covariance (vacuum (OneParticleSpace m hm))
      ((embed m hm box (star C) : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm))
      ((embed m hm _ D : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)) ≠ 0 := by
    have hi := vacuumState_invariant m hm (translationElement x) (embed m hm box C)
    have he : embed m hm _ D = action m hm (translationElement x) (embed m hm box C) :=
      embed_transform m hm _ box C
    have : vacuumState m hm (embed m hm box (star C) * embed m hm _ D) -
        vacuumState m hm (embed m hm box (star C)) * vacuumState m hm (embed m hm _ D) ≠ 0 := by
      rw [he, hi]
      exact hne
    exact this
  exact ⟨_, _, free_gappedVacuum m hm, hc, hcov, norm_pos_iff.mpr hcov,
    fredenhagen_open (free_gappedVacuum m hm) hr hc⟩

#print axioms free_gappedVacuum
#print axioms commutesOnCollar
#print axioms free_net_fredenhagen
#print axioms free_net_nonvacuous

end PhysProof.FredenhagenFreeNet
