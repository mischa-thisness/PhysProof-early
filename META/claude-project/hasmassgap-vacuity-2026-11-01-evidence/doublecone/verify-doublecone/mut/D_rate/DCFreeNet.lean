import DCCollar
import L3_Rate
import L3FramesCopy

/-! # Double cones on the free net

Probe, not part of the build. Imports copies of the review's `rate/L3_Rate.lean` and
`rate/L3_Frames.lean` (the second with its namespace renamed to `Lens3F`, because both define
`HasCollarMassGap`).

The collar route gives, on `theory m hm`:

* `free_doubleCone_bound`: every proper pair, constant 1, exponent `Δ (√(ρ² + d²) - ρ)`.
* `parallel_gap_iff`: on parallel axes the distance form holds exactly for `0 < Δ ≤ 2 π m`, constant 1.
* `hullBounded_gap_iff`: at bounded hull height it holds exactly for `0 < Δ ≤ 2 π m`, constant `e^{Δρ₀}`.
* `ratio_gap`: on the class `ρ ≤ K d`, it holds at rate `(√(K²+1) - K) 2 π m`. `ratio_gap_rate_cap`:
  it is false above `2 π m`. In between is open.
* `doubleCone_gap_rate_cap`: the unrestricted double-cone predicate fails above `2 π m`.
  `doubleConeGap_of_hasMassGap`: `hasMassGap` implies it. Its truth at any positive rate is open.
-/

noncomputable section
open Set

namespace PhysProof.DCCollar
open FreeScalarLorentzFrameClustering BoseFockSpace
open FreeScalarVacuumAlgebraNet FreeScalarUniformCovarianceTransfer
open FreeScalarFiniteTubeCovarianceReduction
open FreeScalarLocalityBoundaryMatching FreeScalarInvariantDistanceClustering
open FreeScalarSubregionClustering FreeScalarTimeWidthClustering
open FreeScalarCompactLocalMode FreeScalarSeparatedCovarianceNonzero
open FreeScalarTubeBoundaryGluing FreeScalarLocalityNeighborhood
open FreeScalarLocalAlgebras FockAntiunitary
open Lens3 (spatial weightedU weightedU_norm_le exists_weights weighted_leading fock_inner_eq
  false_of_overlap_decay bumpTest lab_collar_of_frame_collar region_cancel)

/-! ## Predicates -/

/-- The truncated correlation in a Haag-Kastler theory. -/
abbrev truncated (hk : HKTheory) {O V : Set MinkowskiSpace} (a : hk.net.algebra O)
    (b : hk.net.algebra V) : ℂ :=
  hk.vacuum (hk.net.embed O a * hk.net.embed V b) -
    hk.vacuum (hk.net.embed O a) * hk.vacuum (hk.net.embed V b)

/-- A class of double-cone pairs at a distance `d`. -/
abbrev PairClass := MinkowskiSpace → MinkowskiSpace → MinkowskiSpace → MinkowskiSpace → ℝ → Prop

/-- **The region-class predicate.** The all-pairs distance form, uniform constant, restricted to proper
double cones in the class `Pc`. -/
def HasClassGap (Pc : PairClass) (hk : HKTheory) (Δ : ℝ) : Prop :=
  0 < Δ ∧ ∃ C : ℝ, 0 < C ∧ ∀ (x₁ y₁ x₂ y₂ : MinkowskiSpace) (d : ℝ),
    ProperTips x₁ y₁ → ProperTips x₂ y₂ → 0 < d → Pc x₁ y₁ x₂ y₂ d →
    (∀ x ∈ DoubleCone x₁ y₁, ∀ y ∈ DoubleCone x₂ y₂, lorentzInner (x - y) (x - y) ≥ d ^ 2) →
    ∀ (a : hk.net.algebra (DoubleCone x₁ y₁)) (b : hk.net.algebra (DoubleCone x₂ y₂)),
      ‖truncated hk a b‖ ≤ C * ‖hk.net.embed _ a‖ * ‖hk.net.embed _ b‖ * Real.exp (-Δ * d)

/-- Every proper pair: the form most texts state. Truth open on the free net. -/
def allPairs : PairClass := fun _ _ _ _ _ => True

/-- The two axes are multiples of one unit timelike vector. -/
def ParallelTips (x₁ y₁ x₂ y₂ : MinkowskiSpace) : Prop :=
  ∃ (E : MinkowskiSpace) (κ₁ κ₂ : ℝ), lorentzInner E E = -1 ∧ 0 < E 0 ∧ 0 ≤ κ₁ ∧ 0 ≤ κ₂ ∧
    0 < κ₁ + κ₂ ∧ y₁ = x₁ + κ₁ • E ∧ y₂ = x₂ + κ₂ • E

def parallelClass : PairClass := fun x₁ y₁ x₂ y₂ _ => ParallelTips x₁ y₁ x₂ y₂

/-- Hull height at most `ρ₀`. `ρ² = R₁² + R₂² + 2 R₁ R₂ cosh θ`, so this bounds radii and rapidity
together. -/
def hullClass (ρ₀ : ℝ) : PairClass := fun x₁ y₁ x₂ y₂ _ => hullHeight x₁ y₁ x₂ y₂ ≤ ρ₀

/-- Hull height at most `K` times the distance. -/
def ratioClass (K : ℝ) : PairClass := fun x₁ y₁ x₂ y₂ d => hullHeight x₁ y₁ x₂ y₂ ≤ K * d

theorem HasClassGap.mono {Pc Qc : PairClass} (hPc : ∀ x₁ y₁ x₂ y₂ d, Pc x₁ y₁ x₂ y₂ d → Qc x₁ y₁ x₂ y₂ d)
    {hk : HKTheory} {Δ : ℝ} (h : HasClassGap Qc hk Δ) : HasClassGap Pc hk Δ := by
  obtain ⟨hΔ, C, hC, hb⟩ := h
  exact ⟨hΔ, C, hC, fun x₁ y₁ x₂ y₂ d h₁ h₂ hd hp => hb x₁ y₁ x₂ y₂ d h₁ h₂ hd (hPc _ _ _ _ _ hp)⟩

/-- `hasMassGap` implies the double-cone predicate at the same `Δ` and `C`. -/
theorem doubleConeGap_of_hasMassGap {hk : HKTheory} {Δ : ℝ} (h : hk.hasMassGap Δ) :
    HasClassGap allPairs hk Δ := by
  obtain ⟨hΔ, C, hC, hb⟩ := h
  refine ⟨hΔ, C, hC, fun x₁ y₁ x₂ y₂ d _ _ hd _ hpairs a b => ?_⟩
  refine hb _ _ a b ?_ d hd hpairs
  intro y hy x hx
  have := hpairs x hx y hy
  rw [lorentzInner_sub_self_comm] at this
  have hd2 : 0 < d ^ 2 := by positivity
  linarith

/-- `hasCausallyCompleteMassGap` also implies the double-cone predicate, since closed proper double
cones are causally complete. -/
theorem doubleConeGap_of_hasCausallyCompleteMassGap {hk : HKTheory} {Δ : ℝ}
    (h : hk.hasCausallyCompleteMassGap Δ) : HasClassGap allPairs hk Δ := by
  obtain ⟨hΔ, C, hC, hb⟩ := h
  refine ⟨hΔ, C, hC, fun x₁ y₁ x₂ y₂ d h₁ h₂ hd _ hpairs a b => ?_⟩
  refine hb _ _ a b ?_ d hd ?_
  · intro y hy x hx
    have := hpairs x hx y hy
    rw [lorentzInner_sub_self_comm] at this
    have hd2 : 0 < d ^ 2 := by positivity
    linarith
  · intro x hx y hy
    exact hpairs x (causalCompletion_doubleCone_subset h₁ hx) y (causalCompletion_doubleCone_subset h₂ hy)

/-! ## Controls on the classes -/

/-- The tilted family is not in the parallel class: `ParallelTips` can fail. -/
theorem fam_not_parallel {R c s L : ℝ} (hR : 0 < R) (hc : 0 < c) (hs : s ≠ 0) :
    ¬ ParallelTips (coneX (R * c) (R * s) 0) (coneY (R * c) (R * s) 0)
      (coneX (R * c) (-(R * s)) L) (coneY (R * c) (-(R * s)) L) := by
  rintro ⟨E, κ₁, κ₂, _, hE0, _, _, _, hy₁, hy₂⟩
  have h10 := congrFun hy₁ 0
  have h11 := congrFun hy₁ 1
  have h20 := congrFun hy₂ 0
  have h21 := congrFun hy₂ 1
  simp [coneX, coneY] at h10 h11 h20 h21
  have hk : κ₁ = κ₂ := by
    have : κ₁ * E 0 = κ₂ * E 0 := by linarith
    exact mul_right_cancel₀ hE0.ne' this
  rw [hk] at h11
  have : R * s = 0 := by linarith
  rcases mul_eq_zero.mp this with h | h
  · exact hR.ne' h
  · exact hs h

/-- **What the collar predicate gives on double cones, in any theory.** If `hk` has the candidate collar
gap at `Δ`, it has the distance form on parallel axes at `Δ`, at bounded hull height at `Δ`, and on the
class `ρ ≤ K d` at `(√(K²+1) - K) Δ`. -/
theorem classGap_of_collarGap {hk : HKTheory} {Δ : ℝ} (h : Lens3.HasCollarMassGap hk Δ) :
    HasClassGap parallelClass hk Δ ∧
    (∀ ρ₀ : ℝ, HasClassGap (hullClass ρ₀) hk Δ) ∧
    (∀ K : ℝ, HasClassGap (ratioClass K) hk (ratioFactor K * Δ)) := by
  obtain ⟨hΔ, C, hC, hb⟩ := (Lens3F.collar_iff_unit_timelike hk Δ).mp h
  have hgen : ∀ (x₁ y₁ x₂ y₂ : MinkowskiSpace) (d : ℝ), ProperTips x₁ y₁ → ProperTips x₂ y₂ → 0 < d →
      (∀ x ∈ DoubleCone x₁ y₁, ∀ y ∈ DoubleCone x₂ y₂, lorentzInner (x - y) (x - y) ≥ d ^ 2) →
      ∀ (a : hk.net.algebra (DoubleCone x₁ y₁)) (b : hk.net.algebra (DoubleCone x₂ y₂)),
        ‖truncated hk a b‖ ≤ C * ‖hk.net.embed _ a‖ * ‖hk.net.embed _ b‖ *
          Real.exp (-Δ * (Real.sqrt ((hullHeight x₁ y₁ x₂ y₂) ^ 2 + d ^ 2) - hullHeight x₁ y₁ x₂ y₂)) := by
    intro x₁ y₁ x₂ y₂ d h₁ h₂ hd hpairs a b
    have hW := hullAxis_timelike (x₂ := x₂) (y₂ := y₂) h₁.precedes h₂.precedes h₁.timelike
    obtain ⟨u, hu, hc⟩ := exists_collar_of_pairs h₁.precedes h₂.precedes hW hd hpairs
    have hρ0 : 0 ≤ hullHeight x₁ y₁ x₂ y₂ := Real.sqrt_nonneg _
    have hr : 0 < Real.sqrt ((hullHeight x₁ y₁ x₂ y₂) ^ 2 + d ^ 2) - hullHeight x₁ y₁ x₂ y₂ := by
      have : hullHeight x₁ y₁ x₂ y₂ < Real.sqrt ((hullHeight x₁ y₁ x₂ y₂) ^ 2 + d ^ 2) :=
        (Real.lt_sqrt hρ0).mpr (by nlinarith [sq_pos_of_pos hd])
      linarith
    exact hb u hu _ _ a b _ hr hc
  refine ⟨⟨hΔ, C, hC, fun x₁ y₁ x₂ y₂ d _ _ hd hp hpairs a b => ?_⟩, fun ρ₀ => ?_, fun K => ?_⟩
  · obtain ⟨E, κ₁, κ₂, hE, hE0, hκ₁, hκ₂, hκ, hy₁, hy₂⟩ := hp
    obtain ⟨_, u, hu, hc⟩ := parallel_collar hE hE0 hκ₁ hκ₂ hκ hy₁ hy₂ hd hpairs
    exact hb u hu _ _ a b d hd hc
  · refine ⟨hΔ, C * Real.exp (Δ * ρ₀), by positivity,
      fun x₁ y₁ x₂ y₂ d h₁ h₂ hd hp hpairs a b => ?_⟩
    refine (hgen x₁ y₁ x₂ y₂ d h₁ h₂ hd hpairs a b).trans ?_
    have hρ0 : 0 ≤ hullHeight x₁ y₁ x₂ y₂ := Real.sqrt_nonneg _
    have hs := sub_le_sqrt_sub (hullHeight x₁ y₁ x₂ y₂) d hρ0 hd
    have hρle : hullHeight x₁ y₁ x₂ y₂ ≤ ρ₀ := hp
    have hexp : Real.exp (-Δ * (Real.sqrt ((hullHeight x₁ y₁ x₂ y₂) ^ 2 + d ^ 2) -
        hullHeight x₁ y₁ x₂ y₂)) ≤ Real.exp (Δ * ρ₀) * Real.exp (-Δ * d) := by
      rw [← Real.exp_add]
      apply Real.exp_le_exp.mpr
      nlinarith [mul_le_mul_of_nonneg_left hρle hΔ.le, mul_le_mul_of_nonneg_left hs hΔ.le]
    calc _ ≤ C * ‖hk.net.embed _ a‖ * ‖hk.net.embed _ b‖ * (Real.exp (Δ * ρ₀) * Real.exp (-Δ * d)) :=
          mul_le_mul_of_nonneg_left hexp (by positivity)
      _ = _ := by ring
  · have hf : 0 < ratioFactor K := ratioFactor_pos
    refine ⟨by positivity, C, hC, fun x₁ y₁ x₂ y₂ d h₁ h₂ hd hp hpairs a b => ?_⟩
    refine (hgen x₁ y₁ x₂ y₂ d h₁ h₂ hd hpairs a b).trans ?_
    apply mul_le_mul_of_nonneg_left _ (by positivity)
    apply Real.exp_le_exp.mpr
    have hρ0 : 0 ≤ hullHeight x₁ y₁ x₂ y₂ := Real.sqrt_nonneg _
    have hr := ratio_le_sqrt_sub hρ0 hd hp
    have := mul_le_mul_of_nonneg_left hr hΔ.le
    rw [ratioFactor] at *
    nlinarith

/-! ## The bound along any unit timelike direction, constant 1 -/

section Free
set_option allowUnsafeReducibility true in
attribute [local reducible] BoseFockSpace ScalarFockSpace

attribute [local instance] segalFockNontrivial

variable (m : ℝ) (hm : 0 < m)

theorem free_frame_bound {Δ : ℝ} (hΔ : Δ ≤ 3 * Real.pi * m) (g : PoincareCover)
    (O V : Set MinkowskiSpace)
    (a : (theory m hm).net.algebra (poincareActOnRegion g O))
    (b : (theory m hm).net.algebra (poincareActOnRegion g V)) {r : ℝ} (hr : 0 < r)
    (hc : ∀ t : ℝ, |t| < r →
      directionTranslate (frameTime g) t (poincareActOnRegion g V) ⊆
        causalComplement (poincareActOnRegion g O)) :
    ‖truncated (theory m hm) a b‖ ≤
      ‖(theory m hm).net.embed _ a‖ * ‖(theory m hm).net.embed _ b‖ * Real.exp (-Δ * r) := by
  have hlab := lab_collar_of_frame_collar g O V hc
  obtain ⟨a₀, rfl⟩ := transform_surjective m hm g O a
  obtain ⟨b₀, rfl⟩ := transform_surjective m hm g V b
  have hbase := FreeScalarLocalityDecay.vacuum_covariance_le_norms m hm O V hr hlab a₀ b₀
  have hcov := localCovariance_transform m hm g O V a₀ b₀
  have hna := norm_transform m hm g O a₀
  have hnb := norm_transform m hm g V b₀
  have hgoal : ‖localCovariance m hm (poincareActOnRegion g O) (poincareActOnRegion g V)
      (transform m hm g O a₀) (transform m hm g V b₀)‖ ≤
      ‖((transform m hm g O a₀ : regionAlgebra m hm _) : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
      ‖((transform m hm g V b₀ : regionAlgebra m hm _) : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
        Real.exp (-Δ * r) := by
    rw [hcov, hna, hnb]
    refine hbase.trans ?_
    apply mul_le_mul_of_nonneg_left _ (by positivity)
    apply Real.exp_le_exp.mpr
    nlinarith
  exact hgoal

/-- **The free-net bound for a collar along any unit timelike direction, constant 1.** -/
theorem free_direction_bound {Δ : ℝ} (hΔ : Δ ≤ 2 * Real.pi * m) {u : MinkowskiSpace}
    (hu : lorentzInner u u = -1) {O V : Set MinkowskiSpace}
    (a : (theory m hm).net.algebra O) (b : (theory m hm).net.algebra V) {r : ℝ} (hr : 0 < r)
    (hc : HasDirectionCollar O V u r) :
    ‖truncated (theory m hm) a b‖ ≤
      ‖(theory m hm).net.embed _ a‖ * ‖(theory m hm).net.embed _ b‖ * Real.exp (-Δ * r) := by
  have direct : ∀ (g : PoincareCover) (O V : Set MinkowskiSpace)
      (a : (theory m hm).net.algebra O) (b : (theory m hm).net.algebra V),
      (∀ t : ℝ, |t| < r → directionTranslate (frameTime g) t V ⊆ causalComplement O) →
      ‖truncated (theory m hm) a b‖ ≤
        ‖(theory m hm).net.embed _ a‖ * ‖(theory m hm).net.embed _ b‖ * Real.exp (-Δ * r) := by
    intro g O V a b hc
    obtain ⟨O', rfl⟩ : ∃ O', O = poincareActOnRegion g O' :=
      ⟨poincareActOnRegion g⁻¹ O, (region_cancel g O).symm⟩
    obtain ⟨V', rfl⟩ : ∃ V', V = poincareActOnRegion g V' :=
      ⟨poincareActOnRegion g⁻¹ V, (region_cancel g V).symm⟩
    exact free_frame_bound m hm hΔ g O' V' a b hr hc
  have hu0 : u 0 ≠ 0 := by
    intro h0
    rw [lorentzInner_apply, h0] at hu
    nlinarith [sq_nonneg (u 1), sq_nonneg (u 2), sq_nonneg (u 3)]
  rcases lt_or_gt_of_ne hu0 with hneg | hpos
  · have hu' : lorentzInner (-u) (-u) = -1 := by
      rw [← hu]; simp only [lorentzInner_apply, Pi.neg_apply]; ring
    obtain ⟨g, hg⟩ := Lens3F.frameTime_surjective hu' (by simpa using hneg)
    exact direct g O V a b (by rw [hg]; exact Lens3F.collar_neg hc)
  · obtain ⟨g, hg⟩ := Lens3F.frameTime_surjective hu hpos
    exact direct g O V a b (by rw [hg]; exact hc)

/-- **What remains true for every proper pair of double cones.** -/
theorem free_doubleCone_bound {Δ : ℝ} (hΔ : Δ ≤ 2 * Real.pi * m) {x₁ y₁ x₂ y₂ : MinkowskiSpace}
    (h₁ : ProperTips x₁ y₁) (h₂ : ProperTips x₂ y₂) {d : ℝ} (hd : 0 < d)
    (hpairs : ∀ x ∈ DoubleCone x₁ y₁, ∀ y ∈ DoubleCone x₂ y₂, lorentzInner (x - y) (x - y) ≥ d ^ 2)
    (a : (theory m hm).net.algebra (DoubleCone x₁ y₁))
    (b : (theory m hm).net.algebra (DoubleCone x₂ y₂)) :
    ‖truncated (theory m hm) a b‖ ≤
      ‖(theory m hm).net.embed _ a‖ * ‖(theory m hm).net.embed _ b‖ *
        Real.exp (-Δ * (Real.sqrt ((hullHeight x₁ y₁ x₂ y₂) ^ 2 + d ^ 2) - hullHeight x₁ y₁ x₂ y₂)) := by
  have hW := hullAxis_timelike (x₂ := x₂) (y₂ := y₂) h₁.precedes h₂.precedes h₁.timelike
  obtain ⟨u, hu, hc⟩ := exists_collar_of_pairs h₁.precedes h₂.precedes hW hd hpairs
  have hρ0 : 0 ≤ hullHeight x₁ y₁ x₂ y₂ := Real.sqrt_nonneg _
  have hr : 0 < Real.sqrt ((hullHeight x₁ y₁ x₂ y₂) ^ 2 + d ^ 2) - hullHeight x₁ y₁ x₂ y₂ := by
    have : hullHeight x₁ y₁ x₂ y₂ < Real.sqrt ((hullHeight x₁ y₁ x₂ y₂) ^ 2 + d ^ 2) :=
      (Real.lt_sqrt hρ0).mpr (by nlinarith [sq_pos_of_pos hd])
    linarith
  exact free_direction_bound m hm hΔ hu a b hr hc

/-- The same bound with a size-dependent prefactor at the undiminished rate. -/
theorem free_doubleCone_prefactor {Δ : ℝ} (hΔ0 : 0 < Δ) (hΔ : Δ ≤ 2 * Real.pi * m)
    {x₁ y₁ x₂ y₂ : MinkowskiSpace}
    (h₁ : ProperTips x₁ y₁) (h₂ : ProperTips x₂ y₂) {d : ℝ} (hd : 0 < d)
    (hpairs : ∀ x ∈ DoubleCone x₁ y₁, ∀ y ∈ DoubleCone x₂ y₂, lorentzInner (x - y) (x - y) ≥ d ^ 2)
    (a : (theory m hm).net.algebra (DoubleCone x₁ y₁))
    (b : (theory m hm).net.algebra (DoubleCone x₂ y₂)) :
    ‖truncated (theory m hm) a b‖ ≤
      Real.exp (Δ * hullHeight x₁ y₁ x₂ y₂) * ‖(theory m hm).net.embed _ a‖ *
        ‖(theory m hm).net.embed _ b‖ * Real.exp (-Δ * d) := by
  refine (free_doubleCone_bound m hm hΔ h₁ h₂ hd hpairs a b).trans ?_
  have hρ0 : 0 ≤ hullHeight x₁ y₁ x₂ y₂ := Real.sqrt_nonneg _
  have h := sub_le_sqrt_sub (hullHeight x₁ y₁ x₂ y₂) d hρ0 hd
  have hexp : Real.exp (-Δ * (Real.sqrt ((hullHeight x₁ y₁ x₂ y₂) ^ 2 + d ^ 2) - hullHeight x₁ y₁ x₂ y₂)) ≤
      Real.exp (Δ * hullHeight x₁ y₁ x₂ y₂) * Real.exp (-Δ * d) := by
    rw [← Real.exp_add]
    apply Real.exp_le_exp.mpr
    nlinarith
  calc _ ≤ ‖(theory m hm).net.embed _ a‖ * ‖(theory m hm).net.embed _ b‖ *
        (Real.exp (Δ * hullHeight x₁ y₁ x₂ y₂) * Real.exp (-Δ * d)) :=
        mul_le_mul_of_nonneg_left hexp (by positivity)
    _ = _ := by ring

/-! ## Lower-bound half of the predicates -/

theorem parallel_gap {Δ : ℝ} (hΔ0 : 0 < Δ) (hΔ : Δ ≤ 2 * Real.pi * m) :
    HasClassGap parallelClass (theory m hm) Δ := by
  refine ⟨hΔ0, 1, one_pos, fun x₁ y₁ x₂ y₂ d _ _ hd hp hpairs a b => ?_⟩
  obtain ⟨E, κ₁, κ₂, hE, hE0, hκ₁, hκ₂, hκ, hy₁, hy₂⟩ := hp
  obtain ⟨_, u, hu, hc⟩ := parallel_collar hE hE0 hκ₁ hκ₂ hκ hy₁ hy₂ hd hpairs
  rw [one_mul]
  exact free_direction_bound m hm hΔ hu a b hd hc

theorem hull_gap {Δ ρ₀ : ℝ} (hΔ0 : 0 < Δ) (hΔ : Δ ≤ 2 * Real.pi * m) :
    HasClassGap (hullClass ρ₀) (theory m hm) Δ := by
  refine ⟨hΔ0, Real.exp (Δ * ρ₀), Real.exp_pos _, fun x₁ y₁ x₂ y₂ d h₁ h₂ hd hp hpairs a b => ?_⟩
  refine (free_doubleCone_prefactor m hm hΔ0 hΔ h₁ h₂ hd hpairs a b).trans ?_
  have hle : Real.exp (Δ * hullHeight x₁ y₁ x₂ y₂) ≤ Real.exp (Δ * ρ₀) :=
    Real.exp_le_exp.mpr (mul_le_mul_of_nonneg_left hp hΔ0.le)
  gcongr

theorem ratio_gap {Δ K : ℝ} (hΔ0 : 0 < Δ) (hΔ : Δ ≤ ratioFactor K * (2 * Real.pi * m)) :
    HasClassGap (ratioClass K) (theory m hm) Δ := by
  have hf : 0 < ratioFactor K := ratioFactor_pos
  set Δ' := Δ / ratioFactor K with hΔ'd
  have hΔ'le : Δ' ≤ 2 * Real.pi * m := by
    rw [hΔ'd, div_le_iff₀ hf]; linarith
  have hΔ'pos : 0 < Δ' := by positivity
  refine ⟨hΔ0, 1, one_pos, fun x₁ y₁ x₂ y₂ d h₁ h₂ hd hp hpairs a b => ?_⟩
  refine (free_doubleCone_bound m hm hΔ'le h₁ h₂ hd hpairs a b).trans ?_
  rw [one_mul]
  have hρ0 : 0 ≤ hullHeight x₁ y₁ x₂ y₂ := Real.sqrt_nonneg _
  have hr := ratio_le_sqrt_sub hρ0 hd hp
  apply mul_le_mul_of_nonneg_left _ (by positivity)
  apply Real.exp_le_exp.mpr
  have hΔeq : Δ = Δ' * ratioFactor K := by
    rw [hΔ'd]; field_simp
  rw [hΔeq]
  have := mul_le_mul_of_nonneg_left hr hΔ'pos.le
  rw [ratioFactor] at *
  nlinarith

/-- For every rate below the mass rate there is a positive `K` that reaches it. -/
theorem ratio_gap_of_lt {Δ : ℝ} (hΔ0 : 0 < Δ) (hΔ : Δ < 2 * Real.pi * m) :
    ∃ K : ℝ, 0 < K ∧ HasClassGap (ratioClass K) (theory m hm) Δ := by
  have hmass : 0 < 2 * Real.pi * m := by have := Real.pi_pos; positivity
  refine ⟨1 - Δ / (2 * Real.pi * m), ?_, ratio_gap m hm hΔ0 ?_⟩
  · have : Δ / (2 * Real.pi * m) < 1 := by rwa [div_lt_one hmass]
    linarith
  · have h := one_sub_le_ratioFactor (1 - Δ / (2 * Real.pi * m))
    have h2 : 1 - (1 - Δ / (2 * Real.pi * m)) = Δ / (2 * Real.pi * m) := by ring
    rw [h2, div_le_iff₀ hmass] at h
    exact h

/-! ## The rate cap, from a single parallel family -/

def capX₁ : MinkowskiSpace := ![-3, 0, 0, 0]
def capY₁ : MinkowskiSpace := ![3, 0, 0, 0]
def capX₂ (ξ : EuclideanSpace ℝ (Fin 3)) : MinkowskiSpace := ![-3, ξ 0, ξ 1, ξ 2]
def capY₂ (ξ : EuclideanSpace ℝ (Fin 3)) : MinkowskiSpace := ![3, ξ 0, ξ 1, ξ 2]

theorem cap_proper₁ : ProperTips capX₁ capY₁ := by
  refine ⟨by norm_num [capX₁, capY₁], ?_⟩
  rw [lorentzInner_apply]
  norm_num [capX₁, capY₁]

theorem cap_proper₂ (ξ : EuclideanSpace ℝ (Fin 3)) : ProperTips (capX₂ ξ) (capY₂ ξ) := by
  refine ⟨by norm_num [capX₂, capY₂], ?_⟩
  rw [lorentzInner_apply]
  norm_num [capX₂, capY₂]

theorem box_subset : box ⊆ DoubleCone capX₁ capY₁ := by
  intro w hw
  have h0 := abs_lt.mp (hw 0)
  have h1 := abs_lt.mp (hw 1)
  have h2 := abs_lt.mp (hw 2)
  have h3 := abs_lt.mp (hw 3)
  refine ⟨by simp only [capX₁, Matrix.cons_val]; linarith, ?_, by simp only [capY₁, Matrix.cons_val]; linarith, ?_⟩
  · rw [lorentzInner_apply]
    simp only [Pi.sub_apply, capX₁, Matrix.cons_val]
    nlinarith
  · rw [lorentzInner_apply]
    simp only [Pi.sub_apply, capY₁, Matrix.cons_val]
    nlinarith

theorem translate_subset (ξ : EuclideanSpace ℝ (Fin 3)) :
    poincareActOnRegion (translationElement (spatial ξ)) box ⊆ DoubleCone (capX₂ ξ) (capY₂ ξ) := by
  rw [translationElement, translation_region]
  rintro _ ⟨w, hw, rfl⟩
  have h0 := abs_lt.mp (hw 0)
  have h1 := abs_lt.mp (hw 1)
  have h2 := abs_lt.mp (hw 2)
  have h3 := abs_lt.mp (hw 3)
  refine ⟨by simp only [Pi.add_apply, capX₂, spatial, Matrix.cons_val]; linarith, ?_,
    by simp only [Pi.add_apply, capY₂, spatial, Matrix.cons_val]; linarith, ?_⟩
  · rw [lorentzInner_apply]
    simp only [Pi.sub_apply, Pi.add_apply, capX₂, spatial, Matrix.cons_val]
    nlinarith
  · rw [lorentzInner_apply]
    simp only [Pi.sub_apply, Pi.add_apply, capY₂, spatial, Matrix.cons_val]
    nlinarith

theorem cap_norm (ξ : EuclideanSpace ℝ (Fin 3)) : ‖ξ‖ ^ 2 = (ξ 0) ^ 2 + (ξ 1) ^ 2 + (ξ 2) ^ 2 := by
  rw [EuclideanSpace.norm_sq_eq]
  simp [Fin.sum_univ_three]

theorem cap_collar {ξ : EuclideanSpace ℝ (Fin 3)} (_ : 6 < ‖ξ‖) :
    HasDirectionCollar (DoubleCone capX₁ capY₁) (DoubleCone (capX₂ ξ) (capY₂ ξ)) labTime (‖ξ‖ - 6) := by
  refine (hasDirectionCollar_iff cap_proper₁.precedes (cap_proper₂ ξ).precedes _ _).mpr fun t ht => ?_
  have hn := cap_norm ξ
  obtain ⟨ht1, ht2⟩ := abs_lt.mp ht
  have hp : capY₂ ξ - capX₁ + t • labTime = ![6 + t, ξ 0, ξ 1, ξ 2] := by
    funext i
    fin_cases i <;> simp [capY₂, capX₁, labTime] <;> ring
  have hm' : capX₂ ξ - capY₁ + t • labTime = ![-6 + t, ξ 0, ξ 1, ξ 2] := by
    funext i
    fin_cases i <;> simp [capX₂, capY₁, labTime] <;> ring
  rw [hp, hm', lorentzInner_apply, lorentzInner_apply]
  simp
  constructor
  · nlinarith [mul_pos (show 0 < ‖ξ‖ - (6 + t) by linarith) (show 0 < ‖ξ‖ + (6 + t) by linarith)]
  · nlinarith [mul_pos (show 0 < ‖ξ‖ - (6 - t) by linarith) (show 0 < ‖ξ‖ + (6 - t) by linarith)]

theorem cap_pairs {ξ : EuclideanSpace ℝ (Fin 3)} (h : 6 < ‖ξ‖) :
    ∀ x ∈ DoubleCone capX₁ capY₁, ∀ y ∈ DoubleCone (capX₂ ξ) (capY₂ ξ),
      lorentzInner (x - y) (x - y) ≥ (‖ξ‖ - 6) ^ 2 :=
  pairs_of_collar labTime_unit (by linarith) (cap_collar h)

theorem cap_parallel (ξ : EuclideanSpace ℝ (Fin 3)) :
    ParallelTips capX₁ capY₁ (capX₂ ξ) (capY₂ ξ) := by
  refine ⟨labTime, 6, 6, labTime_unit, by simp [labTime], by norm_num, by norm_num, by norm_num, ?_, ?_⟩
  · funext i
    fin_cases i <;> simp [capX₁, capY₁, labTime] <;> norm_num
  · funext i
    fin_cases i <;> simp [capX₂, capY₂, labTime] <;> norm_num

theorem cap_hull (ξ : EuclideanSpace ℝ (Fin 3)) : hullHeight capX₁ capY₁ (capX₂ ξ) (capY₂ ξ) = 6 := by
  have hW : hullAxis capX₁ capY₁ (capX₂ ξ) (capY₂ ξ) = ![6, 0, 0, 0] := by
    funext i
    fin_cases i <;> simp [hullAxis, capX₁, capY₁, capX₂, capY₂] <;> norm_num
  rw [hullHeight, hW, lorentzInner_apply]
  norm_num

theorem decay_core {Δ C T₀ : ℝ} (hΔ : 0 < Δ) (hC : 0 < C) (hT : 7 ≤ T₀)
    (hb : ∀ ξ : EuclideanSpace ℝ (Fin 3), T₀ < ‖ξ‖ →
      ∀ (a : (theory m hm).net.algebra box)
        (b : (theory m hm).net.algebra (poincareActOnRegion (translationElement (spatial ξ)) box)),
        ‖truncated (theory m hm) a b‖ ≤
          C * ‖(theory m hm).net.embed _ a‖ * ‖(theory m hm).net.embed _ b‖ *
            Real.exp (-Δ * (‖ξ‖ - 6)))
    (f : SchwartzSpace4) (hf : Function.support f ⊆ WithLp.ofLp ⁻¹' box) {N : ℕ} (hN : 1 ≤ N) :
    ∃ K : ℝ, 0 ≤ K ∧ ∀ ξ : EuclideanSpace ℝ (Fin 3),
      ‖@inner ℂ (OneParticleSpace m hm) _ (massShellRestriction m hm f)
        (poincareOneParticle m hm (spatial ξ, 1) (massShellRestriction m hm f))‖ ≤
      K * Real.exp (-((Δ * N / (N + 2)) * ‖ξ‖)) := by
  obtain ⟨w, hw⟩ := exists_weights N
  set Ψ := massShellRestriction m hm f with hΨ
  set Ω : ScalarFockSpace m hm := vacuum (OneParticleSpace m hm) with hΩ
  set v : ScalarFockSpace m hm := segalField Ψ Ω with hv
  set K' : ℝ := ‖(iteratedSegalField Ψ Ω (N + 1) : ScalarFockSpace m hm)‖ *
        ∑ j : Fin (N + 1), |w j| * (((j : ℕ) : ℝ) + 1) ^ (N + 1) with hK'
  have hK'0 : 0 ≤ K' := by
    apply mul_nonneg (norm_nonneg _)
    exact Finset.sum_nonneg fun j _ => by positivity
  set W : ℝ := ∑ j : Fin (N + 1), |w j| with hW
  have hW0 : 0 ≤ W := Finset.sum_nonneg fun j _ => abs_nonneg _
  have hv0 : 0 ≤ ‖v‖ := norm_nonneg _
  set K₀ := C * (W * W) + 4 * ‖v‖ * K' + 2 * K' ^ 2 with hK₀
  have hK₀0 : 0 ≤ K₀ := by positivity
  have hNr : (0 : ℝ) < (N : ℝ) + 2 := by positivity
  set c := Δ * N / (N + 2) with hc
  have hc0 : 0 ≤ c := by positivity
  have hT0 : 0 < T₀ := by linarith
  refine ⟨K₀ * Real.exp (6 * c) + ‖Ψ‖ ^ 2 * Real.exp (T₀ * c), by positivity, fun ξ => ?_⟩
  by_cases hξ : T₀ < ‖ξ‖
  · set r := ‖ξ‖ - 6 with hr
    have hr1 : 1 < r := by rw [hr]; linarith
    have hr0 : 0 < r := by linarith
    set s := Real.exp (-(Δ / (N + 2)) * r) with hs
    have hs0 : 0 < s := Real.exp_pos _
    have hs1 : s ≤ 1 := Real.exp_le_one_iff.mpr (by
      have : 0 < Δ / ((N : ℝ) + 2) := by positivity
      nlinarith)
    set g : PoincareCover := translationElement (spatial ξ) with hg
    have hbound := hb ξ hξ (weightedU m hm f hf w s) (transform m hm g box (weightedU m hm f hf w s))
    rw [← hr] at hbound
    have hna : ‖(theory m hm).net.embed box (weightedU m hm f hf w s)‖ ≤ W :=
      weightedU_norm_le m hm f hf w s
    have hnb : ‖(theory m hm).net.embed (poincareActOnRegion g box)
        (transform m hm g box (weightedU m hm f hf w s))‖ ≤ W :=
      (le_of_eq (norm_transform m hm g box (weightedU m hm f hf w s))).trans
        (weightedU_norm_le m hm f hf w s)
    have he : Real.exp (-Δ * r) = s ^ (N + 2) := by
      rw [hs, ← Real.exp_nat_mul]
      congr 1
      push_cast
      field_simp
    have hcov : ‖vacuumCovariance m hm (weightedU m hm f hf w s : regionAlgebra m hm box)
        (transform m hm g box (weightedU m hm f hf w s) : regionAlgebra m hm _)‖ ≤
        C * (W * W) * s ^ (N + 2) := by
      refine hbound.trans ?_
      rw [he]
      apply mul_le_mul_of_nonneg_right _ (by positivity)
      rw [mul_assoc]
      apply mul_le_mul_of_nonneg_left _ hC.le
      exact mul_le_mul hna hnb (norm_nonneg _) hW0
    have hlead := weighted_leading m hm f hf hN w hw g hs0
    simp only at hlead
    have hX : @inner ℂ (ScalarFockSpace m hm) _ v (poincare m hm g v) =
        inner ℂ Ψ (poincareOneParticle m hm g Ψ) := fock_inner_eq m hm Ψ g
    rw [hX] at hlead
    set X := @inner ℂ (OneParticleSpace m hm) _ Ψ (poincareOneParticle m hm g Ψ) with hXdef
    have hs2 : 0 < s ^ 2 := by positivity
    have hmain : s ^ 2 * ‖X‖ ≤ s ^ 2 * (K₀ * s ^ N) := by
      have hpow : s ^ (2 * N + 2) ≤ s ^ (N + 2) :=
        pow_le_pow_of_le_one hs0.le hs1 (by omega)
      have h4 : 2 * K' ^ 2 * s ^ (2 * N + 2) ≤ 2 * K' ^ 2 * s ^ (N + 2) :=
        mul_le_mul_of_nonneg_left hpow (by positivity)
      have : s ^ 2 * (K₀ * s ^ N) = C * (W * W) * s ^ (N + 2) + 4 * ‖v‖ * K' * s ^ (N + 2) +
          2 * K' ^ 2 * s ^ (N + 2) := by
        rw [hK₀, pow_add s N 2]; ring
      rw [this]
      linarith
    have hX' : ‖X‖ ≤ K₀ * s ^ N := le_of_mul_le_mul_left hmain hs2
    have hsN : s ^ N = Real.exp (6 * c) * Real.exp (-(c * ‖ξ‖)) := by
      rw [hs, ← Real.exp_nat_mul, ← Real.exp_add, hr, hc]
      congr 1
      field_simp
      ring
    calc ‖X‖ ≤ K₀ * s ^ N := hX'
      _ = K₀ * Real.exp (6 * c) * Real.exp (-(c * ‖ξ‖)) := by rw [hsN]; ring
      _ ≤ _ := by
        apply mul_le_mul_of_nonneg_right _ (Real.exp_pos _).le
        have : 0 ≤ ‖Ψ‖ ^ 2 * Real.exp (T₀ * c) := by positivity
        linarith
  · have hξ' : ‖ξ‖ ≤ T₀ := not_lt.mp hξ
    have hT : ‖poincareOneParticle m hm (spatial ξ, 1) Ψ‖ = ‖Ψ‖ :=
      (poincareOneParticle m hm (spatial ξ, 1)).norm_map Ψ
    have hin : ‖@inner ℂ (OneParticleSpace m hm) _ Ψ (poincareOneParticle m hm (spatial ξ, 1) Ψ)‖ ≤
        ‖Ψ‖ ^ 2 := by
      refine (norm_inner_le_norm _ _).trans (le_of_eq ?_)
      rw [hT]; ring
    have he : 1 ≤ Real.exp (T₀ * c) * Real.exp (-(c * ‖ξ‖)) := by
      rw [← Real.exp_add]
      apply Real.one_le_exp
      nlinarith [mul_nonneg hc0 (sub_nonneg.mpr hξ')]
    calc _ ≤ ‖Ψ‖ ^ 2 * 1 := by rw [mul_one]; exact hin
      _ ≤ ‖Ψ‖ ^ 2 * (Real.exp (T₀ * c) * Real.exp (-(c * ‖ξ‖))) :=
        mul_le_mul_of_nonneg_left he (by positivity)
      _ = ‖Ψ‖ ^ 2 * Real.exp (T₀ * c) * Real.exp (-(c * ‖ξ‖)) := by ring
      _ ≤ _ := by
        apply mul_le_mul_of_nonneg_right _ (Real.exp_pos _).le
        have : 0 ≤ K₀ * Real.exp (6 * c) := by positivity
        linarith

/-- **The rate cap.** A class containing the translated pair for all large separations forces
`Δ ≤ 2 π m`. -/
theorem class_rate_cap {Pc : PairClass} {T₀ : ℝ} (hT : 7 ≤ T₀)
    (hPc : ∀ ξ : EuclideanSpace ℝ (Fin 3), T₀ < ‖ξ‖ →
      Pc capX₁ capY₁ (capX₂ ξ) (capY₂ ξ) (‖ξ‖ - 6))
    {Δ : ℝ} (h : HasClassGap Pc (theory m hm) Δ) : Δ ≤ 2 * Real.pi * m := by
  obtain ⟨hΔ, C, hC, hb⟩ := h
  by_contra hcon
  have hgt : 2 * Real.pi * m < Δ := not_le.mp hcon
  have hbox : ∀ ξ : EuclideanSpace ℝ (Fin 3), T₀ < ‖ξ‖ →
      ∀ (a : (theory m hm).net.algebra box)
        (b : (theory m hm).net.algebra (poincareActOnRegion (translationElement (spatial ξ)) box)),
        ‖truncated (theory m hm) a b‖ ≤
          C * ‖(theory m hm).net.embed _ a‖ * ‖(theory m hm).net.embed _ b‖ *
            Real.exp (-Δ * (‖ξ‖ - 6)) := by
    intro ξ hξ a b
    have h6 : 6 < ‖ξ‖ := by linarith
    have h0 : 0 < ‖ξ‖ - 6 := by linarith
    have hkey := hb capX₁ capY₁ (capX₂ ξ) (capY₂ ξ) (‖ξ‖ - 6) cap_proper₁ (cap_proper₂ ξ) h0
      (hPc ξ hξ) (cap_pairs h6)
      ((theory m hm).net.inclusion _ _ box_subset a)
      ((theory m hm).net.inclusion _ _ (translate_subset ξ) b)
    simp only [truncated, (theory m hm).net.embed_compatible] at hkey
    exact hkey
  have hgapPos : 0 < Δ - 2 * Real.pi * m := by linarith
  obtain ⟨N₀, hN₀⟩ := exists_nat_gt (4 * Real.pi * m / (Δ - 2 * Real.pi * m))
  set N := N₀ + 1 with hNdef
  have hN : 1 ≤ N := by omega
  have hNgt : 4 * Real.pi * m / (Δ - 2 * Real.pi * m) < (N : ℝ) := by
    rw [hNdef]; push_cast; linarith
  have hNr : (0 : ℝ) < (N : ℝ) + 2 := by positivity
  have hc : 2 * Real.pi * m < Δ * N / (N + 2) := by
    rw [lt_div_iff₀ hNr]
    rw [div_lt_iff₀ hgapPos] at hNgt
    nlinarith
  have hsupp : Function.support bumpTest ⊆ WithLp.ofLp ⁻¹' box := test_support 0
  obtain ⟨K, hK, hdecay⟩ := decay_core m hm hΔ hC hT hbox bumpTest hsupp hN
  exact false_of_overlap_decay m hm hc hK hdecay

/-- **Exact gap set on parallel axes.** Negated control included: the predicate fails above `2 π m`. -/
theorem parallel_gap_iff {Δ : ℝ} :
    HasClassGap parallelClass (theory m hm) Δ ↔ 0 < Δ ∧ Δ ≤ 2 * Real.pi * m :=
  ⟨fun h => ⟨h.1, class_rate_cap m hm le_rfl (fun ξ _ => cap_parallel ξ) h⟩,
    fun h => parallel_gap m hm h.1 h.2⟩

/-- **Exact gap set at bounded hull height,** with a constant allowed to depend on the bound. -/
theorem hullBounded_gap_iff {Δ : ℝ} :
    (∀ ρ₀ : ℝ, 0 < ρ₀ → HasClassGap (hullClass ρ₀) (theory m hm) Δ) ↔
      0 < Δ ∧ Δ ≤ 2 * Real.pi * m := by
  constructor
  · intro h
    exact ⟨(h 6 (by norm_num)).1,
      class_rate_cap m hm le_rfl (fun ξ _ => le_of_eq (cap_hull ξ)) (h 6 (by norm_num))⟩
  · rintro ⟨h0, hle⟩ ρ₀ _
    exact hull_gap m hm h0 hle

/-- A fixed hull bound at least 6 already gives the cap. -/
theorem hull_gap_rate_cap {Δ ρ₀ : ℝ} (hρ₀ : 6 ≤ ρ₀) (h : HasClassGap (hullClass ρ₀) (theory m hm) Δ) :
    Δ ≤ 2 * Real.pi * m :=
  class_rate_cap m hm le_rfl (fun ξ _ => le_trans (le_of_eq (cap_hull ξ)) hρ₀) h

/-- **The class `ρ ≤ K d` fails above `2 π m`, for every positive `K`.** -/
theorem ratio_gap_rate_cap {Δ K : ℝ} (hK : 0 < K) (h : HasClassGap (ratioClass K) (theory m hm) Δ) :
    Δ ≤ 2 * Real.pi * m := by
  refine class_rate_cap m hm (T₀ := max 7 (6 + 6 / K)) (le_max_left _ _) (fun ξ hξ => ?_) h
  have h1 : 6 + 6 / K < ‖ξ‖ := lt_of_le_of_lt (le_max_right _ _) hξ
  have h2 : 6 / K < ‖ξ‖ - 6 := by linarith
  rw [div_lt_iff₀ hK] at h2
  change hullHeight _ _ _ _ ≤ K * (‖ξ‖ - 6)
  rw [cap_hull]
  linarith

/-- **The unrestricted double-cone predicate fails above `2 π m`.** Whether it holds at any positive
rate is open: `no_uniform_collar_constant` says the collar route cannot supply it. -/
theorem doubleCone_gap_rate_cap {Δ : ℝ} (h : HasClassGap allPairs (theory m hm) Δ) :
    Δ ≤ 2 * Real.pi * m :=
  class_rate_cap m hm le_rfl (fun _ _ => trivial) h

/-! ## Non-vacuity of the premise of each class -/

/-- The double-cone class fires on the near-touching tilted family. -/
theorem allPairs_premise_fires {d r : ℝ} (hd : 0 < d) (hr : 0 < r) :
    ∃ x₁ y₁ x₂ y₂ : MinkowskiSpace, ProperTips x₁ y₁ ∧ ProperTips x₂ y₂ ∧
      allPairs x₁ y₁ x₂ y₂ d ∧
      ∀ x ∈ DoubleCone x₁ y₁, ∀ y ∈ DoubleCone x₂ y₂, lorentzInner (x - y) (x - y) ≥ d ^ 2 := by
  obtain ⟨x₁, y₁, x₂, y₂, h₁, h₂, _, hp, _⟩ := doubleCone_no_collar hd hr
  exact ⟨x₁, y₁, x₂, y₂, h₁, h₂, trivial, hp⟩

/-- The parallel, hull and ratio classes all fire on the translated pair. -/
theorem classes_premise_fire {ξ : EuclideanSpace ℝ (Fin 3)} (h : 7 < ‖ξ‖) :
    ParallelTips capX₁ capY₁ (capX₂ ξ) (capY₂ ξ) ∧
    hullClass 6 capX₁ capY₁ (capX₂ ξ) (capY₂ ξ) (‖ξ‖ - 6) ∧
    ratioClass 6 capX₁ capY₁ (capX₂ ξ) (capY₂ ξ) (‖ξ‖ - 6) ∧
    ∀ x ∈ DoubleCone capX₁ capY₁, ∀ y ∈ DoubleCone (capX₂ ξ) (capY₂ ξ),
      lorentzInner (x - y) (x - y) ≥ (‖ξ‖ - 6) ^ 2 := by
  refine ⟨cap_parallel ξ, le_of_eq (cap_hull ξ), ?_, cap_pairs (by linarith)⟩
  change hullHeight _ _ _ _ ≤ 6 * (‖ξ‖ - 6)
  rw [cap_hull]
  linarith

end Free

#print axioms doubleConeGap_of_hasMassGap
#print axioms doubleConeGap_of_hasCausallyCompleteMassGap
#print axioms fam_not_parallel
#print axioms classGap_of_collarGap
#print axioms free_direction_bound
#print axioms free_doubleCone_bound
#print axioms free_doubleCone_prefactor
#print axioms parallel_gap
#print axioms hull_gap
#print axioms ratio_gap
#print axioms ratio_gap_of_lt
#print axioms class_rate_cap
#print axioms parallel_gap_iff
#print axioms hullBounded_gap_iff
#print axioms hull_gap_rate_cap
#print axioms ratio_gap_rate_cap
#print axioms doubleCone_gap_rate_cap
#print axioms allPairs_premise_fires
#print axioms classes_premise_fire

end PhysProof.DCCollar
