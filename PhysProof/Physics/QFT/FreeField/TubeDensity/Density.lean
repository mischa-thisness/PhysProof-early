import PhysProof.Physics.QFT.FreeField.TubeDensity.Reduction
import PhysProof.Physics.QFT.FreeField.TubeDensity.Transmutation
import PhysProof.Physics.QFT.FreeField.TubeDensity.GaussianDecay
import PhysProof.Physics.QFT.FreeField.TubeDensity.Lerch
import PhysProof.Physics.QFT.FreeField.TubeDensity.ExpMoments
import PhysProof.Physics.QFT.FreeField.TubeDensity.Pieces
/-! Real-linear density of the tube's one-particle vectors (`oneParticleTubeDensity`), proved from the
Gaussian transmutation law (`Transmutation`), Gaussian decay (`GaussianDecay`), a Lerch-type lemma
(`Lerch`), exponential moments (`ExpMoments`) and a partition of unity (`Pieces`). -/

noncomputable section
open MeasureTheory Set Filter
open scoped Topology

namespace PhysProof.TubeDensity

open FreeScalarKleinGordonRegularization FreeScalarLocalRealKleinGordon
open FreeScalarFiniteTubeGeometry FreeScalarSeparatedCovarianceNonzero
open FreeScalarMassiveJointSupport TubeDensityReduction

/-- Gaussian times exponential tilt is integrable. -/
theorem integrable_gaussian_tilt {l : ℝ} (hl : 0 < l) (a : E3) :
    Integrable (fun y : E3 => Real.exp (-l * ‖y‖ ^ 2) * Real.exp (inner ℝ a y)) := by
  have h := GaussianFourier.integrable_cexp_neg_mul_sq_norm_add (V := E3)
    (b := (l : ℂ)) (by simpa using hl) (1 : ℂ) a
  have h2 := h.re
  refine h2.congr (Eventually.of_forall fun y => ?_)
  simp only [RCLike.re_to_complex]
  have : Complex.exp (-(l : ℂ) * (‖y‖ : ℂ) ^ 2 + 1 * (inner ℝ a y : ℝ)) =
      ((Real.exp (-l * ‖y‖ ^ 2) * Real.exp (inner ℝ a y) : ℝ) : ℂ) := by
    push_cast
    rw [← Complex.exp_add]
    ring_nf
  rw [this, Complex.ofReal_re]

/-- **Unique continuation from the time axis, abstract form.** -/
theorem unique_continuation_of_transmutation {κ : ℝ} {u : ℝ → E3 → ℝ}
    (hT : GaussianTransmutation κ u)
    (hcont : Continuous fun z : ℝ × E3 => u z.1 z.2)
    {C : ℝ} (hC : ∀ t x, |u t x| ≤ C)
    {T' ε : ℝ} (hε : 0 < ε) {c₀ : E3}
    (hvan : ∀ t x, |t| < T' → ‖x - c₀‖ < ε → u t x = 0) :
    ∀ t x, |t| + ‖x - c₀‖ < T' → u t x = 0 := by
  intro t x hx
  have hn : 0 ≤ ‖x - c₀‖ := norm_nonneg _
  have ht : |t| < T' := by linarith
  set D := T' - |t| with hD
  obtain ⟨R, hR1, hR2⟩ := exists_between (show ‖x - c₀‖ < D by rw [hD]; linarith)
  have hR0 : 0 ≤ R := hn.trans hR1.le
  have hslice : Continuous fun y : E3 => u t (c₀ + y) :=
    hcont.comp (continuous_const.prodMk (continuous_const.add continuous_id))
  have hmom : ∀ a : E3,
      ∫ y in Metric.closedBall (0 : E3) R, Real.exp (inner ℝ a y) * u t (c₀ + y) = 0 := by
    intro a
    obtain ⟨K, l₀, hl₀, hdec⟩ := gaussian_decay_of_cylinder hT hC hε hvan ht a
    refine closedBall_integral_eq_zero_of_gaussian_decay (D := D) (K := K) (l₀ := l₀) ?_ ?_ hl₀
      hdec hR0 hR2
    · exact (Real.continuous_exp.comp (continuous_const.inner continuous_id)).mul hslice
    · intro l hl
      have hi := integrable_gaussian_tilt hl a
      have hb : Integrable (fun y : E3 =>
          (Real.exp (-l * ‖y‖ ^ 2) * Real.exp (inner ℝ a y)) * u t (c₀ + y)) := by
        refine hi.mul_bdd (c := C) ?_ ?_
        · exact hslice.aestronglyMeasurable
        · exact Eventually.of_forall fun y => by simpa using hC t (c₀ + y)
      refine hb.congr (Eventually.of_forall fun y => ?_)
      simp only
      ring
  have hzero := eq_zero_of_exp_moments hslice hmom (x - c₀) (by simpa using hR1)
  simpa using hzero

/-- The regularized coefficient vanishes on the whole diamond of the tube. -/
theorem coefficient_vanishes_on_diamond (m : ℝ) (hm : 0 < m) (v : OneParticleSpace m hm)
    {T r : ℝ} (hr : r < 1 / 4)
    (hvan : ∀ g : SchwartzSpace4,
      Function.support g ⊆ WithLp.ofLp ⁻¹' tube T → realFunctional m hm v g = 0)
    (f : SchwartzSpace4) (hf : tsupport f ⊆ Metric.closedBall 0 r) :
    ∀ t (x : E3), |t| + ‖x - spatialPart (tubeCenter T)‖ < T - r →
      regularizedCoefficient m hm v f (t, x) = 0 := by
  refine unique_continuation_of_transmutation (κ := Real.pi ^ 2 * m ^ 2)
    (u := fun t x => regularizedCoefficient m hm v f (t, x))
    (ε := 1 / 4 - r) (regularizedCoefficient_transmutation m hm v f) ?_
    (C := ‖v‖ * ‖massShellRestriction m hm f‖)
    (fun t x => regularizedCoefficient_bound m hm v f (t, x)) (by linarith) ?_
  · exact (contDiff_regularizedCoefficient m hm v f).continuous
  · intro t x ht hx
    apply regularizedCoefficient_eq_zero_on_cylinder m hm v hvan f hf
    have hi (i : Fin 3) : |x i - spatialPart (tubeCenter T) i| ≤ ‖x - spatialPart (tubeCenter T)‖ :=
      PiLp.norm_apply_le (x - spatialPart (tubeCenter T)) i
    have h0 := hi 0
    have h1 := hi 1
    have h2 := hi 2
    have e0 : spatialPart (tubeCenter T) 0 = T + 16 := rfl
    have e1 : spatialPart (tubeCenter T) 1 = 0 := rfl
    have e2 : spatialPart (tubeCenter T) 2 = 0 := rfl
    rw [e0] at h0
    rw [e1, sub_zero] at h1
    rw [e2, sub_zero] at h2
    exact ⟨ht, by linarith, by linarith, by linarith⟩

/-- A test with support in a small ball about a diamond point is annihilated. -/
theorem realFunctional_eq_zero_of_local (m : ℝ) (hm : 0 < m) (v : OneParticleSpace m hm)
    {T r : ℝ} (hr : r < 1 / 4)
    (hvan : ∀ g : SchwartzSpace4,
      Function.support g ⊆ WithLp.ofLp ⁻¹' tube T → realFunctional m hm v g = 0)
    (y : EuclideanSpace ℝ (Fin 4))
    (hy : |y 0| + ‖spatialPart (WithLp.ofLp y - tubeCenter T)‖ < T - r)
    (f : SchwartzSpace4) (hf : tsupport f ⊆ Metric.closedBall y r) :
    realFunctional m hm v f = 0 := by
  let z : PauliJordan.ClassicalParameter := (y 0, spatialPart (WithLp.ofLp y))
  have hz : spacetime z = WithLp.ofLp y := by
    funext i
    refine Fin.cases rfl (fun j => rfl) i
  let f₀ : SchwartzSpace4 := poincareActTestFn (-(WithLp.ofLp y), (1 : SL2C)) f
  have hf₀ (w : EuclideanSpace ℝ (Fin 4)) : f₀ w = f (w + y) := by
    change poincareActTestFn (-(WithLp.ofLp y), (1 : SL2C)) f w = _
    rw [poincareActTestFn_translation_apply]
    congr 1
    ext i
    simp
  have hsupp : tsupport f₀ ⊆ Metric.closedBall 0 r := by
    refine closure_minimal ?_ Metric.isClosed_closedBall
    intro w hw
    have hw' : f (w + y) ≠ 0 := by rwa [← hf₀]
    have hm' : w + y ∈ tsupport f := subset_tsupport f hw'
    have := hf hm'
    simpa [dist_eq_norm] using this
  have htrans : poincareActTestFn (spacetime z, (1 : SL2C)) f₀ = f := by
    ext w
    rw [hz, poincareActTestFn_translation_apply, hf₀]
    congr 1
    ext i
    simp
  have hdiamond : |z.1| + ‖z.2 - spatialPart (tubeCenter T)‖ < T - r := by
    have he : z.2 - spatialPart (tubeCenter T) = spatialPart (WithLp.ofLp y - tubeCenter T) := by
      ext i
      rfl
    rw [he]
    exact hy
  have h0 := coefficient_vanishes_on_diamond m hm v hr hvan f₀ hsupp z.1 z.2 hdiamond
  have h1 : regularizedCoefficient m hm v f₀ (z.1, z.2) = realFunctional m hm v f := by
    change realFunctional m hm v (poincareActTestFn (spacetime z, (1 : SL2C)) f₀) = _
    rw [htrans]
  rw [← h1]
  exact h0

/-- **The tube uniqueness obligation of `finite_tube_closure_criterion`.** -/
theorem tube_annihilator_propagates (m : ℝ) (hm : 0 < m) (n : ℕ) (v : OneParticleSpace m hm)
    (hv : ∀ f : SchwartzSpace4, HasCompactSupport (f : PauliJordan.Position → ℝ) →
      Function.support f ⊆ WithLp.ofLp ⁻¹' tubeSequence n → realFunctional m hm v f = 0)
    (g : SchwartzSpace4) (hgc : HasCompactSupport (g : PauliJordan.Position → ℝ))
    (hg : Function.support g ⊆ WithLp.ofLp ⁻¹' separatedBox) :
    realFunctional m hm v g = 0 := by
  have hT : (8 : ℝ) ≤ (n : ℝ) + 8 := by
    have := Nat.cast_nonneg (α := ℝ) n
    linarith
  have hvan : ∀ f : SchwartzSpace4,
      Function.support f ⊆ WithLp.ofLp ⁻¹' tube ((n : ℝ) + 8) → realFunctional m hm v f = 0 :=
    (annihilates_iff_compact m hm (tubeSequence n) v).mpr hv
  have hr : (1 / 8 : ℝ) < 1 / 4 := by norm_num
  refine eq_zero_of_local (realFunctional m hm v)
    {y | |y 0| + ‖spatialPart (WithLp.ofLp y - tubeCenter ((n : ℝ) + 8))‖ < (n : ℝ) + 8 - 1 / 8}
    (r := 1 / 8) (by norm_num) ?_ g hgc ?_
  · intro y hy f hf
    exact realFunctional_eq_zero_of_local m hm v hr hvan y hy f hf
  · intro y hy
    exact target_tsupport_margin hT hr g hg y hy

/-- The closed real subspace of the remote box lies in that of every tube. -/
theorem closure_le (m : ℝ) (hm : 0 < m) (n : ℕ) :
    (localReal m hm separatedBox).topologicalClosure ≤
      (localReal m hm (tubeSequence n)).topologicalClosure :=
  (finite_tube_closure_criterion m hm n).mpr fun v hv g hgc hg =>
    tube_annihilator_propagates m hm n v hv g hgc hg

/-- **Headline 1.** -/
theorem oneParticleTubeDensity (m : ℝ) (hm : 0 < m) : OneParticleTubeDensity m hm := by
  intro n w hw
  obtain ⟨f, hf, rfl⟩ := hw
  have hmem : massShellRestriction m hm f ∈ localReal m hm separatedBox :=
    (mem_localReal m hm _ _).mpr ⟨f, hf, rfl⟩
  have hcl := closure_le m hm n (Submodule.le_topologicalClosure _ hmem)
  rw [← SetLike.mem_coe, Submodule.topologicalClosure_coe] at hcl
  refine closure_mono ?_ hcl
  intro u hu
  obtain ⟨h, hh, rfl⟩ := (mem_localReal m hm _ _).mp hu
  exact ⟨h, hh, rfl⟩

/-- **Headline 2: `hasMassGap` fails on the actual free scalar net, at every rate.** -/
theorem not_hasMassGap (m : ℝ) (hm : 0 < m) (Δ : ℝ) :
    ¬ (FreeScalarVacuumAlgebraNet.theory m hm).hasMassGap Δ :=
  not_hasMassGap_of_oneParticleTubeDensity m hm (oneParticleTubeDensity m hm) Δ

#print axioms unique_continuation_of_transmutation
#print axioms tube_annihilator_propagates
#print axioms oneParticleTubeDensity
#print axioms not_hasMassGap

end PhysProof.TubeDensity
