import PhysProof.Physics.QFT.HKClustering.Commutation
import PhysProof.Physics.QFT.HKClustering.Frames
/-! Frames, controls, and the relation between commutation clustering and `HKTheory.hasMassGap`. -/

noncomputable section
open Set Filter
open scoped Topology
namespace PhysProof.Commutation
open FreeScalarLocalityBoundaryMatching FreeScalarLorentzFrameClustering

/-! ## A. Frames -/

/-- Translation by `t` along a direction `u`, in the cover. -/
def dirElement (u : MinkowskiSpace) (t : ℝ) : PoincareCover := (t • u, (1 : SL2C))

/-- The all-directions form of the predicate: the premise and bound for every unit timelike `u`. -/
def HasDirectionalCommutationClustering (hk : HKTheory) (Δ : ℝ) : Prop :=
  0 < Δ ∧ ∃ C : ℝ, 0 < C ∧
    ∀ u : MinkowskiSpace, lorentzInner u u = -1 →
    ∀ (a b : hk.net.globalAlgebra) (r : ℝ), 0 < r →
      (∀ t : ℝ, |t| < r → Commute (hk.poincareAction (dirElement u t) a) b) →
      ‖hk.vacuum (a * b) - hk.vacuum a * hk.vacuum b‖ ≤
        C * ‖a‖ * ‖b‖ * Real.exp (-Δ * r)

theorem dirElement_time (t : ℝ) : dirElement (Pi.single 0 1) t = timeElement t := by
  apply Prod.ext
  · change t • (Pi.single 0 1 : MinkowskiSpace) = Pi.single 0 t
    ext i; by_cases hi : i = 0 <;> simp [hi]
  · rfl

theorem unit_time : lorentzInner (Pi.single 0 1 : MinkowskiSpace) (Pi.single 0 1) = -1 := by
  norm_num [lorentzInner_apply, Pi.single_apply, Fin.ext_iff]

/-- All directions imply the lab form, for every theory: take `u = e₀`. -/
theorem lab_of_directional (hk : HKTheory) {Δ : ℝ}
    (h : HasDirectionalCommutationClustering hk Δ) : HasCommutationClustering hk Δ := by
  obtain ⟨hΔ, C, hC, hb⟩ := h
  refine ⟨hΔ, C, hC, fun a b r hr hc => hb _ unit_time a b r hr fun t ht => ?_⟩
  rw [dirElement_time]; exact hc t ht

/-- The group law. `HKTheory` does not state it; the actual free net satisfies it. -/
def HasGroupLaw (hk : HKTheory) : Prop :=
  ∀ (g k : PoincareCover) (a : hk.net.globalAlgebra),
    hk.poincareAction (g * k) a = hk.poincareAction g (hk.poincareAction k a)

theorem theory_hasGroupLaw (m : ℝ) (hm : 0 < m) :
    HasGroupLaw (FreeScalarVacuumAlgebraNet.theory m hm) :=
  FreeScalarVacuumAlgebraNet.action_mul m hm

/-- The cover identity behind conjugating a boosted translation back to the lab frame. -/
theorem time_mul_inv (g : PoincareCover) (t : ℝ) :
    timeElement t * g⁻¹ = g⁻¹ * dirElement (frameTime g) t := by
  obtain ⟨a, A⟩ := g
  apply Prod.ext
  · change (Pi.single 0 t : MinkowskiSpace) +
        lorentzAction (sl2c_to_lorentz (1 : SL2C)) (-lorentzAction (sl2c_to_lorentz A⁻¹) a) =
      -lorentzAction (sl2c_to_lorentz A⁻¹) a +
        lorentzAction (sl2c_to_lorentz A⁻¹) (t • lorentzAction (sl2c_to_lorentz A) (Pi.single 0 1))
    have he : (Pi.single 0 t : MinkowskiSpace) = t • (Pi.single 0 1 : MinkowskiSpace) := by
      ext i; by_cases hi : i = 0 <;> simp [hi]
    simp only [lorentzAction, Matrix.mulVec_smul, Matrix.mulVec_mulVec, ← RestrictedLorentzGroup.mul_val,
      ← map_mul, inv_mul_cancel, map_one, RestrictedLorentzGroup.one_val, Matrix.one_mulVec]
    rw [he]; abel
  · change (1 : SL2C) * A⁻¹ = A⁻¹ * 1
    simp

theorem dirElement_neg (u : MinkowskiSpace) (t : ℝ) :
    dirElement (-u) t = dirElement u (-t) := by
  apply Prod.ext
  · change t • (-u) = (-t) • u
    simp
  · rfl

/-- **The lab form implies all directions under the group law**, at the same `Δ` and `C`, using
`vacuum_invariant` and contractivity. The group law is the one extra hypothesis. -/
theorem directional_of_lab (hk : HKTheory) (hg : HasGroupLaw hk) {Δ : ℝ}
    (h : HasCommutationClustering hk Δ) : HasDirectionalCommutationClustering hk Δ := by
  obtain ⟨hΔ, C, hC, hb⟩ := h
  refine ⟨hΔ, C, hC, ?_⟩
  have key : ∀ g : PoincareCover, ∀ (a b : hk.net.globalAlgebra) (r : ℝ), 0 < r →
      (∀ t : ℝ, |t| < r → Commute (hk.poincareAction (dirElement (frameTime g) t) a) b) →
      ‖hk.vacuum (a * b) - hk.vacuum a * hk.vacuum b‖ ≤
        C * ‖a‖ * ‖b‖ * Real.exp (-Δ * r) := by
    intro g a b r hr hc
    have hcomm : ∀ t : ℝ, |t| < r →
        Commute (hk.poincareAction (timeElement t) (hk.poincareAction g⁻¹ a))
          (hk.poincareAction g⁻¹ b) := by
      intro t ht
      have h2 := (hc t ht).map (hk.poincareAction g⁻¹)
      rw [← hg, ← time_mul_inv, hg] at h2
      exact h2
    have hmain := hb _ _ r hr hcomm
    rw [← map_mul, hk.vacuum_invariant, hk.vacuum_invariant, hk.vacuum_invariant] at hmain
    refine hmain.trans ?_
    have hna : ‖hk.poincareAction g⁻¹ a‖ ≤ ‖a‖ := NonUnitalStarAlgHom.norm_apply_le _ _
    have hnb : ‖hk.poincareAction g⁻¹ b‖ ≤ ‖b‖ := NonUnitalStarAlgHom.norm_apply_le _ _
    gcongr
  intro u hu a b r hr hc
  have hu0 : u 0 ≠ 0 := by
    intro h0
    rw [lorentzInner_apply, h0] at hu
    nlinarith [sq_nonneg (u 1), sq_nonneg (u 2), sq_nonneg (u 3)]
  rcases lt_or_gt_of_ne hu0 with hneg | hpos
  · have hu' : lorentzInner (-u) (-u) = -1 := by
      rw [← hu]; simp only [lorentzInner_apply, Pi.neg_apply]; ring
    obtain ⟨g, hgu⟩ := CommFrames.frameTime_surjective hu' (by simpa using hneg)
    refine key g a b r hr fun t ht => ?_
    rw [hgu, dirElement_neg]
    exact hc (-t) (by rwa [abs_neg])
  · obtain ⟨g, hgu⟩ := CommFrames.frameTime_surjective hu hpos
    refine key g a b r hr fun t ht => ?_
    rw [hgu]
    exact hc t ht

/-- On the actual free net both forms have the same exact gap set. -/
theorem directional_iff (m : ℝ) (hm : 0 < m) {Δ : ℝ} :
    HasDirectionalCommutationClustering (FreeScalarVacuumAlgebraNet.theory m hm) Δ ↔
      0 < Δ ∧ Δ ≤ 2 * Real.pi * m :=
  ⟨fun h => (hasCommutationClustering_iff m hm).1 (lab_of_directional _ h),
    fun h => directional_of_lab _ (theory_hasGroupLaw m hm)
      ((hasCommutationClustering_iff m hm).2 h)⟩

/-! ## B. Controls -/

/-- The one-point net: every local algebra and the global algebra are `C(PUnit, ℂ)`. -/
abbrev Pt : Type := C(PUnit.{1}, ℂ)

def onePointNet : LocalAlgebraNet.{0, 0} where
  algebra := fun _ => Pt
  algebraInst := fun _ => inferInstance
  inclusion := fun _ _ _ => StarAlgHom.id ℂ Pt
  globalAlgebra := Pt
  globalInst := inferInstance
  embed := fun _ => StarAlgHom.id ℂ Pt
  embed_compatible := fun _ _ _ _ => rfl

def onePointHK : HKTheory.{0, 0} where
  net := onePointNet
  locality := fun _ _ _ _ _ => @Commute.all Pt _ _ _
  poincareAction := fun _ => StarAlgHom.id ℂ Pt
  action_compatible := fun _ _ a => ⟨a, rfl⟩
  vacuum := ContinuousMap.evalCLM ℂ PUnit.unit
  vacuum_positive := fun a => by
    show 0 ≤ (star ((show Pt from a) PUnit.unit) * (show Pt from a) PUnit.unit).re
    rw [Complex.star_def, ← Complex.normSq_eq_conj_mul_self, Complex.ofReal_re]
    exact Complex.normSq_nonneg _
  vacuum_normalized := rfl
  vacuum_invariant := fun _ _ => rfl
  spectralCondition := fun _ _ => rfl

/-- **Control, expected.** The one-point net satisfies the predicate at every positive rate. The
predicate carries no nontriviality of its own. -/
theorem onePoint_hasCommutationClustering {Δ : ℝ} (hΔ : 0 < Δ) :
    HasCommutationClustering onePointHK Δ := by
  refine ⟨hΔ, 1, one_pos, fun a b r _ _ => ?_⟩
  have h0 : onePointHK.vacuum (a * b) - onePointHK.vacuum a * onePointHK.vacuum b = 0 := by
    show (show Pt from a) PUnit.unit * (show Pt from b) PUnit.unit -
      (show Pt from a) PUnit.unit * (show Pt from b) PUnit.unit = 0
    exact sub_self _
  rw [h0, norm_zero]
  positivity

/-! The two-point state, used for the failing controls. -/

abbrev Two : Type := Bool → ℂ

def avg : Two →L[ℂ] ℂ :=
  (1 / 2 : ℂ) • (ContinuousLinearMap.proj (R := ℂ) (φ := fun _ : Bool => ℂ) true
    + ContinuousLinearMap.proj (R := ℂ) (φ := fun _ : Bool => ℂ) false)

theorem avg_apply (a : Two) : avg a = (1 / 2 : ℂ) * (a true + a false) := rfl

theorem avg_star_mul_nonneg (a : Two) : 0 ≤ (avg (star a * a)).re := by
  have h (b : Bool) : (star a * a) b = ((Complex.normSq (a b) : ℝ) : ℂ) := by
    rw [Complex.normSq_eq_conj_mul_self]; rfl
  rw [avg_apply, h, h]
  have hA := Complex.normSq_nonneg (a true)
  have hB := Complex.normSq_nonneg (a false)
  have : ((1 / 2 : ℂ) * (((Complex.normSq (a true) : ℝ) : ℂ)
      + ((Complex.normSq (a false) : ℝ) : ℂ))).re
      = (1 / 2 : ℝ) * (Complex.normSq (a true) + Complex.normSq (a false)) := by
    simp [Complex.mul_re, Complex.add_re, Complex.ofReal_re, Complex.add_im, Complex.ofReal_im]
  rw [this]
  positivity

theorem avg_one : avg (1 : Two) = 1 := by
  rw [avg_apply]; simp; norm_num

def sgn : Two := fun b => if b then 1 else -1

theorem sgn_norm_le : ‖sgn‖ ≤ 1 := by
  rw [pi_norm_le_iff_of_nonneg (by norm_num)]
  intro b
  cases b <;> simp [sgn]

theorem sgn_variance : avg (sgn * sgn) - avg sgn * avg sgn = 1 := by
  simp only [avg_apply, Pi.mul_apply, sgn]
  norm_num

/-- `C e^{-C} < 1`, the arithmetic behind every failing control below. -/
theorem mul_exp_neg_lt_one {C : ℝ} : C * Real.exp (-C) < 1 := by
  have h1 : C + 1 ≤ Real.exp C := Real.add_one_le_exp C
  have h3 : Real.exp (-C) = (Real.exp C)⁻¹ := Real.exp_neg C
  rw [h3, ← div_eq_mul_inv, div_lt_one (Real.exp_pos C)]
  linarith

/-- If an element has variance one, norm at most one, and its time translates commute with it at
every radius, the predicate fails at every rate. -/
theorem not_clustering_of_commuting_variance (hk : HKTheory) (a : hk.net.globalAlgebra)
    (hn : ‖a‖ ≤ 1) (hv : hk.vacuum (a * a) - hk.vacuum a * hk.vacuum a = 1)
    (hc : ∀ t : ℝ, Commute (hk.poincareAction (timeElement t) a) a) (Δ : ℝ) :
    ¬ HasCommutationClustering hk Δ := by
  rintro ⟨hΔ, C, hC, hb⟩
  have key := hb a a (C / Δ) (div_pos hC hΔ) (fun t _ => hc t)
  rw [hv, norm_one] at key
  have hexp : Real.exp (-Δ * (C / Δ)) = Real.exp (-C) := by
    congr 1; field_simp
  rw [hexp] at key
  have hle : C * ‖a‖ * ‖a‖ * Real.exp (-C) ≤ C * 1 * 1 * Real.exp (-C) := by gcongr
  have := mul_exp_neg_lt_one (C := C)
  nlinarith

/-- Two-point constant net. Every stored field holds. -/
def twoConstNet : LocalAlgebraNet.{0, 0} where
  algebra := fun _ => Two
  algebraInst := fun _ => inferInstance
  inclusion := fun _ _ _ => StarAlgHom.id ℂ Two
  globalAlgebra := Two
  globalInst := inferInstance
  embed := fun _ => StarAlgHom.id ℂ Two
  embed_compatible := fun _ _ _ _ => rfl

def twoConstHK : HKTheory.{0, 0} where
  net := twoConstNet
  locality := fun _ _ _ _ _ => @Commute.all Two _ _ _
  poincareAction := fun _ => StarAlgHom.id ℂ Two
  action_compatible := fun _ _ a => ⟨a, rfl⟩
  vacuum := avg
  vacuum_positive := avg_star_mul_nonneg
  vacuum_normalized := avg_one
  vacuum_invariant := fun _ _ => rfl
  spectralCondition := fun _ _ => rfl

/-- **Negated control.** The predicate fails at every rate on the two-point constant net. -/
theorem twoConst_not_clustering (Δ : ℝ) : ¬ HasCommutationClustering twoConstHK Δ :=
  not_clustering_of_commuting_variance twoConstHK sgn sgn_norm_le sgn_variance
    (fun _ => @Commute.all Two _ _ _) Δ

/-- **Negated control on the actual net.** It fails above `2πm`, and at nonpositive rates. -/
theorem free_not_clustering_above (m : ℝ) (hm : 0 < m) {Δ : ℝ} (h : 2 * Real.pi * m < Δ) :
    ¬ HasCommutationClustering (FreeScalarVacuumAlgebraNet.theory m hm) Δ :=
  fun hc => absurd ((hasCommutationClustering_iff m hm).1 hc).2 (not_le.2 h)

theorem not_clustering_of_nonpos (hk : HKTheory) {Δ : ℝ} (h : Δ ≤ 0) :
    ¬ HasCommutationClustering hk Δ := fun hc => absurd hc.1 (not_lt.2 h)

/-! ### The premise fires with nonzero covariance on the actual net, at every radius. -/

section Fires
open FreeScalarVacuumAlgebraNet FreeScalarCompactLocalMode FreeScalarSubregionClustering
open FreeScalarTubeBoundaryGluing FreeScalarLocalityNeighborhood FreeScalarLocalAlgebras
open FreeScalarSeparatedCovarianceNonzero

variable (m : ℝ) (hm : 0 < m)

/-- Spatial center at distance `R`, as in `evidence/rate/L3_Controls.lean`. -/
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

/-- **Non-vacuity on the actual net.** At every radius there is a pair of global elements whose
commutation premise holds and whose truncated correlation is not zero, so the bound is the genuine
inequality `0 < ‖cov‖ ≤ ‖a‖ ‖b‖ exp(-2π m r)`. -/
theorem premise_fires_every_radius {r : ℝ} (hr : 0 < r) :
    ∃ a b : globalAlgebra m hm,
      (∀ t : ℝ, |t| < r → Commute (action m hm (timeElement t) a) b) ∧
      vacuumState m hm (a * b) - vacuumState m hm a * vacuumState m hm b ≠ 0 := by
  obtain ⟨C, _, _, _, hh⟩ := local_observable_nonzero_control m hm
  obtain ⟨x, hx, hne⟩ := hh (Metric.ball (far (r + 9 / 2)) (1 / 4)) Metric.isOpen_ball
    ⟨far (r + 9 / 2), Metric.mem_ball_self (by norm_num)⟩ (far_interior (by linarith))
  let D := transform m hm (translationElement x) box C
  refine ⟨embed m hm box (star C), embed m hm _ D, ?_, ?_⟩
  · intro t ht
    exact commute_of_lab_collar (theory m hm)
      (fun t ht => far_collar hx t (by linarith)) (star C) D ht
  · have hi := vacuumState_invariant m hm (translationElement x) (embed m hm box C)
    simp only [D, embed_transform, hi]
    simpa only [map_star] using hne

end Fires

#print axioms lab_of_directional
#print axioms directional_of_lab
#print axioms directional_iff
#print axioms onePoint_hasCommutationClustering
#print axioms twoConst_not_clustering
#print axioms free_not_clustering_above
#print axioms premise_fires_every_radius

end PhysProof.Commutation
