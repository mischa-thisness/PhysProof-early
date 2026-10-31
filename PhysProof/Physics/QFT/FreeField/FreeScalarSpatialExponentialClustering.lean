import PhysProof.Physics.QFT.FreeField.FreeScalarLocalityDecay

/-!
# Exponential clustering for the actual spatial translates of a bounded box

The coordinate geometry earns a time collar of radius `L - 4` when `L > 4`.
The public unitary action preserves the operator norm, yielding a fixed prefactor
for the covariance of two fixed local observables as the second is translated.
This concrete bounded-box family does not replace the all-pairs Lorentz-distance
Haag--Kastler interface.
-/

noncomputable section
open Set Filter
open scoped Topology

namespace PhysProof.FreeScalarSpatialExponentialClustering
open BoseFockSpace FreeScalarVacuumAlgebraNet FreeScalarCompactLocalMode FreeScalarLocalAlgebras
open FreeScalarLocalityBoundaryMatching FreeScalarAnalyticGluing FreeScalarLocalityDecay

/-- Translation by `L` in the first spatial coordinate in the actual Poincare group. -/
def spatialElement (L : ℝ) : PoincareCover := ((Pi.single 1 L : MinkowskiSpace), (1 : SL2C))

theorem spatialElement_zero : spatialElement 0 = 1 := by
  apply Prod.ext
  · change (Pi.single 1 (0 : ℝ) : MinkowskiSpace) = 0
    simp
  · rfl

/-- The translated region is the image under the public spacetime action. -/
def translatedBox (L : ℝ) : Set MinkowskiSpace := poincareActOnRegion (spatialElement L) box

theorem translatedBox_image (L : ℝ) :
    translatedBox L = (fun x : MinkowskiSpace => x + Pi.single 1 L) '' box :=
  translation_region _ _

theorem translatedBox_open (L : ℝ) : IsOpen (translatedBox L) := by
  rw [translatedBox_image]
  exact (Homeomorph.addRight (Pi.single 1 L : MinkowskiSpace)).isOpenMap box box_open

theorem translatedBox_bounded (L : ℝ) : Bornology.IsBounded (translatedBox L) := by
  obtain ⟨C, hC⟩ := box_bounded.exists_norm_le
  apply isBounded_iff_forall_norm_le.mpr
  refine ⟨C + ‖(Pi.single 1 L : MinkowskiSpace)‖, ?_⟩
  rw [translatedBox_image]
  rintro y ⟨x, hx, rfl⟩
  exact (norm_add_le _ _).trans (add_le_add (hC x hx) le_rfl)

theorem translatedBox_nonempty (L : ℝ) : (translatedBox L).Nonempty := by
  rw [translatedBox_image]
  exact ⟨_, mem_image_of_mem _ zero_mem_box⟩

/-- The actual (-,+,+,+) coordinate inequalities earn the growing locality collar. -/
theorem translatedBox_time_collar {L : ℝ} (hL : 4 < L) (t : ℝ) (ht : |t| < L - 4) :
    poincareActOnRegion (timeElement t) (translatedBox L) ⊆ causalComplement box := by
  rw [timeElement, translation_region, translatedBox_image]
  rintro _ ⟨_, ⟨y, hy, rfl⟩, rfl⟩ x hx
  have hx0 := abs_lt.mp (hx 0)
  have hx1 := abs_lt.mp (hx 1)
  have hy0 := abs_lt.mp (hy 0)
  have hy1 := abs_lt.mp (hy 1)
  have ht' := abs_lt.mp ht
  have htime : |y 0 + t - x 0| < L - 2 := by rw [abs_lt]; constructor <;> linarith
  have hspace : L - 2 < y 1 + L - x 1 := by linarith
  have htime2 : (y 0 + t - x 0)^2 < (L - 2)^2 := by
    simpa only [sq_abs] using
      (sq_lt_sq₀ (abs_nonneg (y 0 + t - x 0)) (by linarith : 0 ≤ L - 2)).mpr htime
  have hspace2 : (L - 2)^2 < (y 1 + L - x 1)^2 :=
    (sq_lt_sq₀ (by linarith) (by linarith)).mpr hspace
  rw [lorentz_square]
  simp only [Pi.sub_apply, Pi.add_apply, Pi.single_eq_same, Pi.single_eq_of_ne (by decide :
    (0 : Fin 4) ≠ 1), Pi.single_eq_of_ne (by decide : (1 : Fin 4) ≠ 0),
    Pi.single_eq_of_ne (by decide : (2 : Fin 4) ≠ 1),
    Pi.single_eq_of_ne (by decide : (2 : Fin 4) ≠ 0),
    Pi.single_eq_of_ne (by decide : (3 : Fin 4) ≠ 1),
    Pi.single_eq_of_ne (by decide : (3 : Fin 4) ≠ 0), add_zero]
  nlinarith [sq_nonneg (y 2 - x 2), sq_nonneg (y 3 - x 3)]

variable (m : ℝ) (hm : 0 < m)

/-- The actual public unitary conjugation preserves the bounded-operator norm. -/
theorem norm_conjugation (g : PoincareCover)
    (A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) :
    ‖conjugation m hm g A‖ = ‖A‖ := by
  change ‖(poincareFockEquiv m hm g).toLinearIsometry.toContinuousLinearMap.comp
    (A.comp (poincareFockEquiv m hm g).symm.toLinearIsometry.toContinuousLinearMap)‖ = ‖A‖
  exact (LinearIsometry.norm_toContinuousLinearMap_comp
    (poincareFockEquiv m hm g).toLinearIsometry).trans
      (ContinuousLinearMap.opNorm_comp_linearIsometryEquiv A (poincareFockEquiv m hm g).symm)

theorem norm_action (g : PoincareCover) (A : globalAlgebra m hm) :
    ‖(action m hm g A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ =
      ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ := by
  exact (congrArg (fun T : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm => ‖T‖)
    (action_coe m hm g A)).trans (norm_conjugation m hm g A)

/-- An explicit local observable obtained by the actual unitary conjugation. -/
def translate (L : ℝ) (B : regionAlgebra m hm box) :
    regionAlgebra m hm (translatedBox L) :=
  ⟨conjugation m hm (spatialElement L) B,
    conjugation_mem m hm (spatialElement L) B.property⟩

theorem embed_translate (L : ℝ) (B : regionAlgebra m hm box) :
    embed m hm (translatedBox L) (translate m hm L B) =
      action m hm (spatialElement L) (embed m hm box B) := by
  apply Subtype.ext
  simp only [action_coe, embed_coe]
  rfl

theorem norm_translate (L : ℝ) (B : regionAlgebra m hm box) :
    ‖(translate m hm L B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ =
      ‖(B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ :=
  norm_conjugation m hm (spatialElement L) B

/-- Centered vacuum covariance of two fixed local observables under spatial translation. -/
def covariance (A B : regionAlgebra m hm box) (L : ℝ) : ℂ :=
  vacuumState m hm (embed m hm box A * action m hm (spatialElement L) (embed m hm box B)) -
    vacuumState m hm (embed m hm box A) * vacuumState m hm (embed m hm box B)

theorem covariance_eq_local (A B : regionAlgebra m hm box) (L : ℝ) :
    covariance m hm A B L =
      vacuumState m hm (embed m hm box A * embed m hm (translatedBox L) (translate m hm L B)) -
        vacuumState m hm (embed m hm box A) *
          vacuumState m hm (embed m hm (translatedBox L) (translate m hm L B)) := by
  rw [embed_translate, vacuumState_invariant]
  rfl

/-- The actual geometric radius gives exponential covariance decay for separated boxes. -/
theorem covariance_le_collar (A B : regionAlgebra m hm box) {L : ℝ} (hL : 4 < L) :
    ‖covariance m hm A B L‖ ≤
      ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
      ‖(B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
        Real.exp (-(2 * Real.pi * m) * (L - 4)) := by
  have h := vacuum_covariance_le_norms m hm box (translatedBox L)
    (by linarith : 0 < L - 4) (translatedBox_time_collar hL) A (translate m hm L B)
  exact ((le_of_eq (congrArg norm (covariance_eq_local m hm A B L))).trans h).trans_eq
    (congrArg (fun n : ℝ =>
      ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ * n *
        Real.exp (-(2 * Real.pi * m) * (L - 4))) (norm_translate m hm L B))

/-- A uniform zero-time bound supplies the small-separation part of the family. -/
theorem covariance_le_norms (A B : regionAlgebra m hm box) (L : ℝ) :
    ‖covariance m hm A B L‖ ≤
      ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
      ‖(B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ := by
  let a := embed m hm box A
  let b := action m hm (spatialElement L) (embed m hm box B)
  have hc : covariance m hm A B L = continuation m hm a b 0 := by
    rw [continuation_zero, vacuumState_invariant]
    rfl
  have h := (norm_continuation_le_max m hm a b 0).trans (max_legBound_le m hm a b)
  have ha : ‖(a : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ =
      ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ := norm_embed m hm box A
  have hb : ‖(b : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ =
      ‖(B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ :=
    (norm_action m hm (spatialElement L) (embed m hm box B)).trans (norm_embed m hm box B)
  exact ((le_of_eq (congrArg norm hc)).trans h).trans_eq (congrArg₂ (· * ·) ha hb)

/-- A fixed operator-norm prefactor works at every nonnegative separation.
The same bound also holds for negative parameters, where its exponential grows. -/
theorem covariance_le_exp (A B : regionAlgebra m hm box) (L : ℝ) :
    ‖covariance m hm A B L‖ ≤
      ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
      ‖(B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
        Real.exp ((2 * Real.pi * m) * 4) * Real.exp (-(2 * Real.pi * m) * L) := by
  have hμ : 0 ≤ 2 * Real.pi * m := mul_nonneg (mul_nonneg (by norm_num) Real.pi_pos.le) hm.le
  have hn : 0 ≤
      ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
      ‖(B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ :=
    mul_nonneg (norm_nonneg _) (norm_nonneg _)
  rw [mul_assoc _ (Real.exp _) _, ← Real.exp_add]
  by_cases hfar : 4 < L
  · convert covariance_le_collar m hm A B hfar using 1
    congr 2
    ring
  · apply (covariance_le_norms m hm A B L).trans
    apply le_mul_of_one_le_right hn
    exact Real.one_le_exp_iff.mpr (by
      nlinarith [mul_nonneg hμ (sub_nonneg.mpr (le_of_not_gt hfar))])

/-- The actual complex covariance tends to zero along spatial separation. -/
theorem covariance_tendsto_zero (A B : regionAlgebra m hm box) :
    Tendsto (covariance m hm A B) atTop (𝓝 0) := by
  have hμ : 0 < 2 * Real.pi * m := mul_pos (mul_pos (by norm_num) Real.pi_pos) hm
  have he : Tendsto (fun L : ℝ => Real.exp (-(2 * Real.pi * m) * L)) atTop (𝓝 0) := by
    simpa only [Function.comp_def, neg_mul, id_eq] using
      Real.tendsto_exp_neg_atTop_nhds_zero.comp (Tendsto.const_mul_atTop hμ tendsto_id)
  have hb := he.const_mul
    (‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
      ‖(B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ * Real.exp ((2 * Real.pi * m) * 4))
  exact squeeze_zero_norm (covariance_le_exp m hm A B)
    (by simpa only [mul_zero] using hb)

/-- The uncentered star correlation of one actual observable and its public translate. -/
def starCorrelation (C : regionAlgebra m hm box) (L : ℝ) : ℂ :=
  vacuumState m hm
    (star (embed m hm box C) * action m hm (spatialElement L) (embed m hm box C))

theorem starCorrelation_zero (C : regionAlgebra m hm box) :
    starCorrelation m hm C 0 =
      vacuumState m hm (star (embed m hm box C) * embed m hm box C) := by
  simp only [starCorrelation, spatialElement_zero, action_one]

theorem covariance_star_eq (C : regionAlgebra m hm box)
    (hC : vacuumState m hm (embed m hm box C) = 0) (L : ℝ) :
    covariance m hm (star C) C L = starCorrelation m hm C L := by
  simp only [covariance, map_star, hC, mul_zero, sub_zero, starCorrelation]

/-- Positivity and zero mean persist under every actual spatial translation. -/
theorem translate_control (C : regionAlgebra m hm box)
    (hC : vacuumState m hm (embed m hm box C) = 0)
    (hpos : 0 < (vacuumState m hm (star (embed m hm box C) * embed m hm box C)).re)
    (L : ℝ) :
    vacuumState m hm (embed m hm (translatedBox L) (translate m hm L C)) = 0 ∧
      0 < (vacuumState m hm
        (star (embed m hm (translatedBox L) (translate m hm L C)) *
          embed m hm (translatedBox L) (translate m hm L C))).re ∧
      ∀ c : ℂ, (translate m hm L C : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) ≠
        c • ContinuousLinearMap.id ℂ (ScalarFockSpace m hm) := by
  have hz : vacuumState m hm (embed m hm (translatedBox L) (translate m hm L C)) = 0 := by
    rw [embed_translate, vacuumState_invariant, hC]
  have hp : 0 < (vacuumState m hm
      (star (embed m hm (translatedBox L) (translate m hm L C)) *
        embed m hm (translatedBox L) (translate m hm L C))).re := by
    rw [embed_translate, ← map_star, ← map_mul, vacuumState_invariant]
    exact hpos
  exact ⟨hz, hp, nonscalar_of_positive_variance m hm _ _ hz hp⟩

/-- A centered actual local observable has a norm-square exponential star-correlation bound. -/
theorem starCorrelation_le_exp (C : regionAlgebra m hm box)
    (hC : vacuumState m hm (embed m hm box C) = 0) (L : ℝ) :
    ‖starCorrelation m hm C L‖ ≤
      ‖(C : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ ^ 2 *
        Real.exp ((2 * Real.pi * m) * 4) * Real.exp (-(2 * Real.pi * m) * L) := by
  have hs : ‖(star C : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ =
      ‖(C : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ :=
    LinearIsometryEquiv.norm_map ContinuousLinearMap.adjoint _
  have h := covariance_le_exp m hm (star C) C L
  rw [covariance_star_eq m hm C hC] at h
  exact h.trans_eq ((congrArg (fun n : ℝ => n *
    ‖(C : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
      Real.exp ((2 * Real.pi * m) * 4) * Real.exp (-(2 * Real.pi * m) * L)) hs).trans
        (by rw [pow_two]))

/-- The actual bounded-box family has a nonzero correlation at zero separation,
positive variances for every translate, and exponential decay at infinity. -/
theorem nontrivial_clustering_control :
    ∃ C : regionAlgebra m hm box,
      vacuumState m hm (embed m hm box C) = 0 ∧
      0 < (starCorrelation m hm C 0).re ∧
      starCorrelation m hm C 0 ≠ 0 ∧
      (∀ c : ℂ, (C : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) ≠
        c • ContinuousLinearMap.id ℂ (ScalarFockSpace m hm)) ∧
      (∀ L : ℝ,
        vacuumState m hm (embed m hm (translatedBox L) (translate m hm L C)) = 0 ∧
        0 < (vacuumState m hm
          (star (embed m hm (translatedBox L) (translate m hm L C)) *
            embed m hm (translatedBox L) (translate m hm L C))).re ∧
        ∀ c : ℂ, (translate m hm L C : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) ≠
          c • ContinuousLinearMap.id ℂ (ScalarFockSpace m hm)) ∧
      (∀ L : ℝ, ‖starCorrelation m hm C L‖ ≤
        ‖(C : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ ^ 2 *
          Real.exp ((2 * Real.pi * m) * 4) * Real.exp (-(2 * Real.pi * m) * L)) ∧
      Tendsto (starCorrelation m hm C) atTop (𝓝 0) := by
  obtain ⟨C, hC, hp, hn⟩ := local_observable_control m hm
  have hp0 : 0 < (starCorrelation m hm C 0).re := by rw [starCorrelation_zero]; exact hp
  have hne : starCorrelation m hm C 0 ≠ 0 := by
    intro h
    rw [h, Complex.zero_re] at hp0
    exact (lt_irrefl 0 hp0)
  refine ⟨C, hC, hp0, hne, hn, translate_control m hm C hC hp,
    starCorrelation_le_exp m hm C hC, ?_⟩
  exact (covariance_tendsto_zero m hm (star C) C).congr
    (fun L => covariance_star_eq m hm C hC L)

#check covariance_le_exp
#check covariance_tendsto_zero
#check nontrivial_clustering_control
example (t : ℝ) (ht : |t| < 4) :
    poincareActOnRegion (timeElement t) (translatedBox 8) ⊆ causalComplement box := by
  exact translatedBox_time_collar (by norm_num) t (by norm_num; exact ht)

assert_pure_kernel spatialElement
assert_pure_kernel spatialElement_zero
assert_pure_kernel translatedBox
assert_pure_kernel translatedBox_image
assert_pure_kernel translatedBox_open
assert_pure_kernel translatedBox_bounded
assert_pure_kernel translatedBox_nonempty
assert_pure_kernel translatedBox_time_collar
assert_pure_kernel norm_conjugation
assert_pure_kernel norm_action
assert_pure_kernel translate
assert_pure_kernel embed_translate
assert_pure_kernel norm_translate
assert_pure_kernel covariance
assert_pure_kernel covariance_eq_local
assert_pure_kernel covariance_le_collar
assert_pure_kernel covariance_le_norms
assert_pure_kernel covariance_le_exp
assert_pure_kernel covariance_tendsto_zero
assert_pure_kernel starCorrelation
assert_pure_kernel starCorrelation_zero
assert_pure_kernel covariance_star_eq
assert_pure_kernel translate_control
assert_pure_kernel starCorrelation_le_exp
assert_pure_kernel nontrivial_clustering_control
assert_pure_kernel lorentz_distance_does_not_supply_time_collar
#print axioms translatedBox_time_collar
#print axioms norm_action
#print axioms covariance_le_exp
#print axioms covariance_tendsto_zero
#print axioms nontrivial_clustering_control
#print axioms lorentz_distance_does_not_supply_time_collar

end PhysProof.FreeScalarSpatialExponentialClustering
