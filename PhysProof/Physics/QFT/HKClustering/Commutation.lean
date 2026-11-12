import PhysProof.Physics.QFT.HKClustering.CollarRate
import PhysProof.Physics.QFT.FreeField.FreeScalarLocalityDecay

/-! The literal hypothesis of Fredenhagen's 1985 theorem as a predicate on `HKTheory`.
-/

noncomputable section
open Set
namespace PhysProof.Commutation
open FreeScalarLocalityBoundaryMatching FreeScalarLorentzFrameClustering

/-! ## 1. The predicate -/

/-- **Commutation clustering.** The literal premise of Fredenhagen's theorem, in the fields of
`HKTheory`: a uniform `C` such that whenever the time translates of `a` commute with `b` on the
open interval `|t| < r`, the truncated vacuum correlation is at most `C ‖a‖ ‖b‖ exp(-Δ r)`.
No region appears. `a` and `b` range over the whole global algebra. -/
def HasCommutationClustering (hk : HKTheory) (Δ : ℝ) : Prop :=
  0 < Δ ∧ ∃ C : ℝ, 0 < C ∧
    ∀ (a b : hk.net.globalAlgebra) (r : ℝ), 0 < r →
      (∀ t : ℝ, |t| < r → Commute (hk.poincareAction (timeElement t) a) b) →
      ‖hk.vacuum (a * b) - hk.vacuum a * hk.vacuum b‖ ≤
        C * ‖a‖ * ‖b‖ * Real.exp (-Δ * r)

/-! ## 2. Geometry feeds the commutation premise -/

/-- A lab collar forces the commutation premise, for any theory. Only covariance and locality. -/
theorem commute_of_lab_collar (hk : HKTheory) {O V : Set MinkowskiSpace} {r : ℝ}
    (hc : ∀ t : ℝ, |t| < r → poincareActOnRegion (timeElement t) V ⊆ causalComplement O)
    (a : hk.net.algebra O) (b : hk.net.algebra V) {t : ℝ} (ht : |t| < r) :
    Commute (hk.poincareAction (timeElement t) (hk.net.embed O a)) (hk.net.embed V b) := by
  obtain ⟨a', ha'⟩ := hk.action_compatible (timeElement t) O a
  rw [ha']
  apply hk.locality
  -- the point `y ∈ V` is spacelike to `x + t e₀`, which is the collar at `-t`.
  have hneg := hc (-t) (by rwa [abs_neg])
  rw [timeElement, translation_region] at hneg ⊢
  rintro y hy _ ⟨x, hx, rfl⟩
  have hmem : y + Pi.single 0 (-t) ∈ (fun x : MinkowskiSpace => x + Pi.single 0 (-t)) '' V :=
    mem_image_of_mem _ hy
  have h := hneg hmem x hx
  have he : y + Pi.single 0 (-t) - x = y - (x + Pi.single 0 t) := by
    have : (Pi.single 0 (-t) : MinkowskiSpace) = -Pi.single 0 t := by
      ext i; by_cases hi : i = 0 <;> simp [hi]
    rw [this]; abel
  rw [he] at h
  exact h

theorem region_cancel' (g : PoincareCover) (O : Set MinkowskiSpace) :
    poincareActOnRegion g⁻¹ (poincareActOnRegion g O) = O := by
  have := HKCollarClustering.region_cancel g⁻¹ O
  rwa [inv_inv] at this

/-! ## 3. Target 1: commutation clustering implies the collar predicate, at the same `Δ` and `C`.

The collar's frame `g` is handled by pulling both observables back with `g⁻¹`, using only
`action_compatible`, `vacuum_invariant` and the contractivity of a star homomorphism. The group
law of the action is not used and is not available: `HKTheory` does not state it. -/

/-- The bound form, with `Δ` and `C` visible: the same constant and rate pass through. -/
theorem collar_bound_of_commutation_bound (hk : HKTheory) {Δ C : ℝ} (hC : 0 < C)
    (hb : ∀ (a b : hk.net.globalAlgebra) (r : ℝ), 0 < r →
      (∀ t : ℝ, |t| < r → Commute (hk.poincareAction (timeElement t) a) b) →
      ‖hk.vacuum (a * b) - hk.vacuum a * hk.vacuum b‖ ≤
        C * ‖a‖ * ‖b‖ * Real.exp (-Δ * r))
    (g : PoincareCover) (O V : Set MinkowskiSpace)
    (a : hk.net.algebra (poincareActOnRegion g O))
    (b : hk.net.algebra (poincareActOnRegion g V)) (r : ℝ) (hr : 0 < r)
    (hc : ∀ t : ℝ, |t| < r →
      directionTranslate (frameTime g) t (poincareActOnRegion g V) ⊆
        causalComplement (poincareActOnRegion g O)) :
    ‖hk.vacuum (hk.net.embed _ a * hk.net.embed _ b)
      - hk.vacuum (hk.net.embed _ a) * hk.vacuum (hk.net.embed _ b)‖
      ≤ C * ‖hk.net.embed _ a‖ * ‖hk.net.embed _ b‖ * Real.exp (-Δ * r) := by
  have hlab := HKCollarClustering.lab_collar_of_frame_collar g O V hc
  obtain ⟨a₁, ha₁⟩ := hk.action_compatible g⁻¹ _ a
  obtain ⟨b₁, hb₁⟩ := hk.action_compatible g⁻¹ _ b
  have hlab' : ∀ t : ℝ, |t| < r →
      poincareActOnRegion (timeElement t) (poincareActOnRegion g⁻¹ (poincareActOnRegion g V)) ⊆
        causalComplement (poincareActOnRegion g⁻¹ (poincareActOnRegion g O)) := by
    intro t ht
    rw [region_cancel', region_cancel']
    exact hlab t ht
  have hcomm : ∀ t : ℝ, |t| < r →
      Commute (hk.poincareAction (timeElement t) (hk.poincareAction g⁻¹ (hk.net.embed _ a)))
        (hk.poincareAction g⁻¹ (hk.net.embed _ b)) := by
    intro t ht
    rw [ha₁, hb₁]
    exact commute_of_lab_collar hk hlab' a₁ b₁ ht
  have hmain := hb _ _ r hr hcomm
  rw [← map_mul, hk.vacuum_invariant, hk.vacuum_invariant, hk.vacuum_invariant] at hmain
  refine hmain.trans ?_
  have hna : ‖hk.poincareAction g⁻¹ (hk.net.embed _ a)‖ ≤ ‖hk.net.embed _ a‖ :=
    NonUnitalStarAlgHom.norm_apply_le _ _
  have hnb : ‖hk.poincareAction g⁻¹ (hk.net.embed _ b)‖ ≤ ‖hk.net.embed _ b‖ :=
    NonUnitalStarAlgHom.norm_apply_le _ _
  gcongr

/-- **Target 1.** -/
theorem hasCollarClustering_of_hasCommutationClustering (hk : HKTheory) {Δ : ℝ}
    (h : HasCommutationClustering hk Δ) : HKCollarClustering.HasCollarClustering hk Δ := by
  obtain ⟨hΔ, C, hC, hb⟩ := h
  exact ⟨hΔ, C, hC, collar_bound_of_commutation_bound hk hC hb⟩

/-! ## 4. Target 2, the analytic link: on the actual net the commutation premise feeds the same
gluing chain. `local_boundary_match` is replaced by `boundary_match_of_commute`, nothing else. -/

section Free
open BoseFockSpace FreeScalarVacuumAlgebraNet FreeScalarComplexTimeCorrelation
open FreeScalarCompactLocalMode FreeScalarEuclideanDecay FreeScalarAnalyticGluing RealAxisGluing
open FreeScalarLocalityDecay

variable (m : ℝ) (hm : 0 < m)

/-- On the actual net the action is a group action, so shifting `a` by `-t` is shifting `b` by `t`. -/
theorem commute_swap (a b : globalAlgebra m hm) (t : ℝ)
    (h : Commute (action m hm (timeElement (-t)) a) b) :
    Commute a (action m hm (timeElement t) b) := by
  have h2 := h.map (action m hm (timeElement t))
  rw [timeElement_neg, ← action_mul, mul_inv_cancel, action_one] at h2
  exact h2

/-- The commutation premise gives the boundary match directly. -/
theorem boundary_match_of_premise (a b : globalAlgebra m hm) {r : ℝ}
    (hc : ∀ t : ℝ, |t| < r → Commute (action m hm (timeElement t) a) b)
    (t : ℝ) (ht : |t| < r) :
    observableCorrelation m hm a b (t : ℂ) = lower m hm a b (t : ℂ) :=
  boundary_match_of_commute m hm a b t
    (commute_swap m hm a b t (hc (-t) (by rwa [abs_neg])))

/-- The same analytic continuation, from the commutation premise alone. -/
theorem analyticOnNhd_continuation_of_premise (a b : globalAlgebra m hm) {r : ℝ}
    (hc : ∀ t : ℝ, |t| < r → Commute (action m hm (timeElement t) a) b) :
    AnalyticOnNhd ℂ (continuation m hm a b) (collarDomain r) :=
  analyticOnNhd_glue r (continuousOn_observableCorrelation m hm _ _)
    (continuousOn_lower m hm _ _) (analyticOnNhd_observableCorrelation m hm _ _)
    (analyticOnNhd_lower m hm _ _) (boundary_match_of_premise m hm a b hc)

/-- The repo's two-leg maximum form, under the commutation premise. -/
theorem covariance_le_legs_of_premise (a b : globalAlgebra m hm) {r : ℝ} (hr : 0 < r)
    (hc : ∀ t : ℝ, |t| < r → Commute (action m hm (timeElement t) a) b) :
    ‖vacuumState m hm (a * b) - vacuumState m hm a * vacuumState m hm b‖ ≤
      max (legBound m hm a b) (legBound m hm b a) * Real.exp (-(2 * Real.pi * m) * r) := by
  have h := AnalyticCollarDecay.collar_decay
    (F := continuation m hm a b) (r := r) (μ := 2 * Real.pi * m)
    (C := max (legBound m hm a b) (legBound m hm b a)) hr
    (mul_nonneg (mul_nonneg (by norm_num) Real.pi_pos.le) hm.le)
    (le_trans (legBound_nonneg m hm a b) (le_max_left _ _))
    (analyticOnNhd_continuation_of_premise m hm a b hc)
    (fun z _ => norm_continuation_le m hm a b z)
  exact (le_of_eq (congrArg norm (continuation_zero m hm a b)).symm).trans h

/-- The ordinary operator-norm form under the commutation premise. -/
theorem covariance_le_norms_of_premise (a b : globalAlgebra m hm) {r : ℝ} (hr : 0 < r)
    (hc : ∀ t : ℝ, |t| < r → Commute (action m hm (timeElement t) a) b) :
    ‖vacuumState m hm (a * b) - vacuumState m hm a * vacuumState m hm b‖ ≤
      ‖(a : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
      ‖(b : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
        Real.exp (-(2 * Real.pi * m) * r) :=
  (covariance_le_legs_of_premise m hm a b hr hc).trans
    (mul_le_mul_of_nonneg_right (max_legBound_le m hm a b) (Real.exp_pos _).le)

/-- **Target 2.** The exact gap set of the actual free net under commutation clustering. -/
theorem hasCommutationClustering_iff {Δ : ℝ} :
    HasCommutationClustering (theory m hm) Δ ↔ 0 < Δ ∧ Δ ≤ 2 * Real.pi * m := by
  constructor
  · intro h
    exact (HKCollarClustering.hasCollarClustering_iff m hm).1 (hasCollarClustering_of_hasCommutationClustering _ h)
  · rintro ⟨hΔ, hle⟩
    refine ⟨hΔ, 1, one_pos, ?_⟩
    intro a b r hr hc
    have h := covariance_le_norms_of_premise m hm a b hr hc
    rw [one_mul]
    refine h.trans ?_
    apply mul_le_mul_of_nonneg_left _ (by positivity)
    apply Real.exp_le_exp.mpr
    nlinarith

/-! ## 5. Stretch: the exact published prefactor, by a reflection trick.

`F z * conj (F (conj z))` has one constant on both half planes, the product of the two leg
constants, at twice the rate. `collar_decay` then gives the square of the published bound. No
Jensen formula is needed. -/

section Prefactor
open ComplexConjugate

/-- Reflection of a function across the real axis. -/
def reflect (F : ℂ → ℂ) (z : ℂ) : ℂ := conj (F (conj z))

theorem conj_mem_collarDomain {r : ℝ} {z : ℂ} (hz : z ∈ collarDomain r) :
    conj z ∈ collarDomain r := by
  rcases hz with h | h
  · left; simpa using h
  · right; simpa using h

theorem analyticOnNhd_reflect {F : ℂ → ℂ} {r : ℝ} (hF : AnalyticOnNhd ℂ F (collarDomain r)) :
    AnalyticOnNhd ℂ (reflect F) (collarDomain r) := by
  apply DifferentiableOn.analyticOnNhd _ (isOpen_collarDomain r)
  intro z hz
  have hd : DifferentiableAt ℂ F (conj z) := (hF _ (conj_mem_collarDomain hz)).differentiableAt
  have h2 : DifferentiableAt ℂ (conj ∘ F ∘ conj) z := differentiableAt_conj_conj_iff.2 hd
  exact h2.differentiableWithinAt

theorem continuation_bound_upper (a b : globalAlgebra m hm) {z : ℂ} (hz : 0 ≤ z.im) :
    ‖continuation m hm a b z‖ ≤
      legBound m hm a b * Real.exp (-(2 * Real.pi * m) * z.im) := by
  rw [continuation_upper m hm a b hz]
  have h := norm_correlation_le m hm
    ((a : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm).adjoint
      (vacuum (OneParticleSpace m hm)))
    ((b : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)
      (vacuum (OneParticleSpace m hm))) hz
  change ‖observableCorrelation m hm a b z‖ ≤ _ at h
  refine h.trans_eq ?_
  unfold legBound
  ring

theorem continuation_bound_lower (a b : globalAlgebra m hm) {z : ℂ} (hz : z.im < 0) :
    ‖continuation m hm a b z‖ ≤
      legBound m hm b a * Real.exp (-(2 * Real.pi * m) * (-z.im)) := by
  rw [continuation_lower m hm a b hz]
  refine (norm_lower_le m hm a b hz.le).trans_eq ?_
  simp only [legBound, neg_mul_neg]
  ring

/-- The reflected product has a single constant on the whole collar domain. -/
theorem reflected_product_bound (a b : globalAlgebra m hm) {r : ℝ}
    (hc : ∀ t : ℝ, |t| < r → Commute (action m hm (timeElement t) a) b)
    {z : ℂ} (hz : z ∈ collarDomain r) :
    ‖continuation m hm a b z * reflect (continuation m hm a b) z‖ ≤
      (legBound m hm a b * legBound m hm b a) *
        Real.exp (-(2 * (2 * Real.pi * m)) * |z.im|) := by
  have hplus := legBound_nonneg m hm a b
  have hminus := legBound_nonneg m hm b a
  have hmu : 0 ≤ 2 * Real.pi * m := by positivity
  rw [norm_mul, reflect, RCLike.norm_conj]
  set μ := 2 * Real.pi * m with hμ
  rcases lt_trichotomy z.im 0 with hneg | hzero | hpos
  · have h1 := continuation_bound_lower m hm a b hneg
    have h2 := continuation_bound_upper m hm a b (z := conj z) (by simp; linarith)
    simp only [Complex.conj_im] at h2
    rw [abs_of_neg hneg]
    calc _ ≤ (legBound m hm b a * Real.exp (-μ * (-z.im))) *
          (legBound m hm a b * Real.exp (-μ * (-z.im))) :=
          mul_le_mul h1 h2 (norm_nonneg _) (by positivity)
      _ = _ := by
          have : Real.exp (-(2 * μ) * -z.im) = Real.exp (-μ * -z.im) * Real.exp (-μ * -z.im) := by
            rw [← Real.exp_add]; congr 1; ring
          rw [this]; ring
  · -- on the real interval the upper and lower boundaries agree, so both constants apply.
    have hre : |z.re| < r := by
      rcases hz with h | h
      · exact absurd hzero h
      · exact h
    have hzr : z = (z.re : ℂ) := by
      apply Complex.ext <;> simp [hzero]
    have hconj : conj z = z := by rw [Complex.conj_eq_iff_im]; exact hzero
    rw [hconj, hzero, abs_zero, mul_zero, Real.exp_zero, mul_one]
    have h1 : ‖continuation m hm a b z‖ ≤ legBound m hm a b := by
      have := continuation_bound_upper m hm a b (z := z) (by rw [hzero])
      rwa [hzero, mul_zero, Real.exp_zero, mul_one] at this
    have h2 : ‖continuation m hm a b z‖ ≤ legBound m hm b a := by
      rw [continuation_upper m hm a b (by rw [hzero]), hzr,
        boundary_match_of_premise m hm a b hc z.re hre]
      have := norm_lower_le m hm a b (z := (z.re : ℂ)) (by simp)
      refine this.trans_eq ?_
      simp only [Complex.ofReal_im, mul_zero, Real.exp_zero, one_mul, legBound]
    exact mul_le_mul h1 h2 (norm_nonneg _) hplus
  · have h1 := continuation_bound_upper m hm a b hpos.le
    have h2 := continuation_bound_lower m hm a b (z := conj z) (by simp; linarith)
    simp only [Complex.conj_im, neg_neg] at h2
    rw [abs_of_pos hpos]
    calc _ ≤ (legBound m hm a b * Real.exp (-μ * z.im)) *
          (legBound m hm b a * Real.exp (-μ * z.im)) :=
          mul_le_mul h1 h2 (norm_nonneg _) (by positivity)
      _ = _ := by
          have : Real.exp (-(2 * μ) * z.im) = Real.exp (-μ * z.im) * Real.exp (-μ * z.im) := by
            rw [← Real.exp_add]; congr 1; ring
          rw [this]; ring

/-- **Exact prefactor with centered legs.** -/
theorem covariance_le_sqrt_legs (a b : globalAlgebra m hm) {r : ℝ} (hr : 0 < r)
    (hc : ∀ t : ℝ, |t| < r → Commute (action m hm (timeElement t) a) b) :
    ‖vacuumState m hm (a * b) - vacuumState m hm a * vacuumState m hm b‖ ≤
      Real.exp (-(2 * Real.pi * m) * r) *
        Real.sqrt (legBound m hm a b * legBound m hm b a) := by
  have hplus := legBound_nonneg m hm a b
  have hminus := legBound_nonneg m hm b a
  set F := continuation m hm a b with hF
  have hA := analyticOnNhd_continuation_of_premise m hm a b hc
  have hP : AnalyticOnNhd ℂ (fun z => F z * reflect F z) (collarDomain r) :=
    hA.mul (analyticOnNhd_reflect hA)
  have h := AnalyticCollarDecay.collar_decay
    (F := fun z => F z * reflect F z) (r := r) (μ := 2 * (2 * Real.pi * m))
    (C := legBound m hm a b * legBound m hm b a) hr (by positivity) (by positivity) hP
    (fun z hz => reflected_product_bound m hm a b hc hz)
  have h0 : ‖F 0 * reflect F 0‖ = ‖F 0‖ ^ 2 := by
    rw [norm_mul, reflect, RCLike.norm_conj, map_zero, sq]
  rw [h0] at h
  have hval : F 0 = vacuumState m hm (a * b) - vacuumState m hm a * vacuumState m hm b :=
    continuation_zero m hm a b
  rw [← hval]
  set μ := 2 * Real.pi * m with hμ
  set M := legBound m hm a b * legBound m hm b a with hM
  have hM0 : 0 ≤ M := by positivity
  have hsq : ‖F 0‖ ^ 2 ≤ (Real.exp (-μ * r) * Real.sqrt M) ^ 2 := by
    rw [mul_pow, Real.sq_sqrt hM0, ← Real.exp_nat_mul]
    calc ‖F 0‖ ^ 2 ≤ M * Real.exp (-(2 * μ) * r) := h
      _ = _ := by
        rw [mul_comm]; congr 2; push_cast; ring
  exact (pow_le_pow_iff_left₀ (norm_nonneg _) (by positivity) two_ne_zero).1 hsq

/-- **The published prefactor, constant one.** With `O` the vacuum, this is
`e^{-(2πm) r} {‖a* O‖ ‖b O‖ ‖a O‖ ‖b* O‖}^{1/2}`. The physical gap in the repo's Fourier convention
is `2πm`. -/
theorem covariance_le_published (a b : globalAlgebra m hm) {r : ℝ} (hr : 0 < r)
    (hc : ∀ t : ℝ, |t| < r → Commute (action m hm (timeElement t) a) b) :
    ‖vacuumState m hm (a * b) - vacuumState m hm a * vacuumState m hm b‖ ≤
      Real.exp (-(2 * Real.pi * m) * r) * Real.sqrt
        (‖(a : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm).adjoint
            (vacuum (OneParticleSpace m hm))‖ *
          ‖(b : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)
            (vacuum (OneParticleSpace m hm))‖ *
          (‖(a : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)
            (vacuum (OneParticleSpace m hm))‖ *
          ‖(b : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm).adjoint
            (vacuum (OneParticleSpace m hm))‖)) := by
  refine (covariance_le_sqrt_legs m hm a b hr hc).trans ?_
  apply mul_le_mul_of_nonneg_left _ (Real.exp_pos _).le
  apply Real.sqrt_le_sqrt
  have hc1 := norm_centered_le m hm ((a : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm).adjoint
    (vacuum (OneParticleSpace m hm)))
  have hc2 := norm_centered_le m hm ((b : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)
    (vacuum (OneParticleSpace m hm)))
  have hc3 := norm_centered_le m hm ((b : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm).adjoint
    (vacuum (OneParticleSpace m hm)))
  have hc4 := norm_centered_le m hm ((a : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)
    (vacuum (OneParticleSpace m hm)))
  unfold legBound
  calc _ = ‖centered m hm ((a : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm).adjoint
            (vacuum (OneParticleSpace m hm)))‖ *
          ‖centered m hm ((b : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)
            (vacuum (OneParticleSpace m hm)))‖ *
        (‖centered m hm ((a : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)
            (vacuum (OneParticleSpace m hm)))‖ *
          ‖centered m hm ((b : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm).adjoint
            (vacuum (OneParticleSpace m hm)))‖) := by ring
    _ ≤ _ := mul_le_mul (mul_le_mul hc1 hc2 (norm_nonneg _) (norm_nonneg _))
        (mul_le_mul hc4 hc3 (norm_nonneg _) (norm_nonneg _))
        (mul_nonneg (norm_nonneg _) (norm_nonneg _)) (mul_nonneg (norm_nonneg _) (norm_nonneg _))

/-- The published form is never weaker than the two-norm form used by the predicate. -/
theorem published_le_norms (a b : globalAlgebra m hm) :
    Real.sqrt
        (‖(a : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm).adjoint
            (vacuum (OneParticleSpace m hm))‖ *
          ‖(b : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)
            (vacuum (OneParticleSpace m hm))‖ *
          (‖(a : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)
            (vacuum (OneParticleSpace m hm))‖ *
          ‖(b : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm).adjoint
            (vacuum (OneParticleSpace m hm))‖)) ≤
      ‖(a : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
      ‖(b : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ := by
  have hΩ : ‖(vacuum (OneParticleSpace m hm) : ScalarFockSpace m hm)‖ = 1 :=
    vacuum_norm (OneParticleSpace m hm)
  have hv (T : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) :
      ‖T (vacuum (OneParticleSpace m hm))‖ ≤ ‖T‖ :=
    (T.le_opNorm _).trans (mul_le_of_le_one_right (norm_nonneg _) hΩ.le)
  have hadj (T : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) : ‖T.adjoint‖ = ‖T‖ :=
    LinearIsometryEquiv.norm_map ContinuousLinearMap.adjoint _
  set A := (a : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) with hA
  set B := (b : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) with hB
  rw [show ‖A‖ * ‖B‖ = Real.sqrt ((‖A‖ * ‖B‖) ^ 2) from
    (Real.sqrt_sq (by positivity)).symm]
  apply Real.sqrt_le_sqrt
  have h1 := hv A.adjoint
  have h2 := hv B
  have h3 := hv A
  have h4 := hv B.adjoint
  rw [hadj] at h1 h4
  calc _ ≤ ‖A‖ * ‖B‖ * (‖A‖ * ‖B‖) := by gcongr
    _ = _ := by ring

end Prefactor

end Free

#print axioms commute_of_lab_collar
#print axioms collar_bound_of_commutation_bound
#print axioms hasCollarClustering_of_hasCommutationClustering
#print axioms hasCommutationClustering_iff
#print axioms covariance_le_sqrt_legs
#print axioms covariance_le_published
#print axioms published_le_norms

end PhysProof.Commutation
