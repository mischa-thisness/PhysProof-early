import PhysProof.Physics.QFT.FreeField.FreeScalarLorentzFrameClustering

/-! Lens 3: frames reach every future unit timelike direction. Not part of the build. -/

noncomputable section
open Set Matrix
namespace PhysProof.Lens3F
open FreeScalarLorentzFrameClustering

/-- Positive Hermitian square root of the Hermitian matrix of `u`. -/
def rootMat (a b c d : ℝ) : Matrix (Fin 2) (Fin 2) ℂ :=
  !![(a : ℂ), (c : ℂ) - (d : ℂ) * Complex.I; (c : ℂ) + (d : ℂ) * Complex.I, (b : ℂ)]

theorem rootMat_det (a b c d : ℝ) (h : a * b - c ^ 2 - d ^ 2 = 1) :
    (rootMat a b c d).det = 1 := by
  rw [rootMat, Matrix.det_fin_two_of]
  have : ((a : ℂ) * b - ((c : ℂ) - d * Complex.I) * ((c : ℂ) + d * Complex.I)) =
      ((a * b - c ^ 2 - d ^ 2 : ℝ) : ℂ) := by
    push_cast
    linear_combination ((d : ℂ) ^ 2) * Complex.I_sq
  rw [this, h]
  simp

def rootSL (a b c d : ℝ) (h : a * b - c ^ 2 - d ^ 2 = 1) : SL2C :=
  ⟨rootMat a b c d, rootMat_det a b c d h⟩

theorem frameTime_eq_fromHermitian (A : SL2C) :
    frameTime ((0 : MinkowskiSpace), A) =
      fromHermitian2 (sl2cAct A (toHermitian2 (Pi.single 0 1))) := by
  ext μ
  change (sl2cToLorentzMatrix A).mulVec (Pi.single 0 1) μ = _
  rw [Matrix.mulVec_single_one]
  simp only [Matrix.col_apply, sl2cToLorentzMatrix, Matrix.of_apply]
  congr 4
  ext j
  by_cases hj : j = 0
  · simp [hj]
  · simp [hj]

theorem toHermitian_time : toHermitian2 (Pi.single 0 1) = 1 := by
  ext i j
  fin_cases i <;> fin_cases j <;> simp [toHermitian2]

/-- **Frames reach every future unit timelike vector.** -/
theorem frameTime_surjective {u : MinkowskiSpace} (hu : lorentzInner u u = -1) (hu0 : 0 < u 0) :
    ∃ g : PoincareCover, frameTime g = u := by
  have hsq : (u 0) ^ 2 - (u 1) ^ 2 - (u 2) ^ 2 - (u 3) ^ 2 = 1 := by
    rw [lorentzInner_apply] at hu
    nlinarith
  have hs2 : 0 < 2 + 2 * u 0 := by linarith
  set s := Real.sqrt (2 + 2 * u 0) with hs
  have hspos : 0 < s := Real.sqrt_pos.mpr hs2
  have hss : s ^ 2 = 2 + 2 * u 0 := Real.sq_sqrt hs2.le
  have hne : s ≠ 0 := hspos.ne'
  set a := (u 0 + u 3 + 1) / s with ha
  set b := (u 0 - u 3 + 1) / s with hb
  set c := u 1 / s with hc
  set d := u 2 / s with hd
  have hdet : a * b - c ^ 2 - d ^ 2 = 1 := by
    have : a * b - c ^ 2 - d ^ 2 = ((u 0 + 1) ^ 2 - (u 3) ^ 2 - (u 1) ^ 2 - (u 2) ^ 2) / s ^ 2 := by
      rw [ha, hb, hc, hd]; field_simp; ring
    rw [this, hss, div_eq_one_iff_eq hs2.ne']
    nlinarith
  refine ⟨((0 : MinkowskiSpace), rootSL a b c d hdet), ?_⟩
  rw [frameTime_eq_fromHermitian, toHermitian_time]
  have hA : (rootSL a b c d hdet).val = rootMat a b c d := rfl
  have h00 : (sl2cAct (rootSL a b c d hdet) 1) 0 0 = ((a ^ 2 + c ^ 2 + d ^ 2 : ℝ) : ℂ) := by
    simp only [sl2cAct, hA, rootMat, mul_one, Matrix.mul_apply, Fin.sum_univ_two,
      Matrix.conjTranspose_apply]
    simp
    push_cast
    linear_combination (-(d : ℂ) ^ 2) * Complex.I_sq
  have h11 : (sl2cAct (rootSL a b c d hdet) 1) 1 1 = ((b ^ 2 + c ^ 2 + d ^ 2 : ℝ) : ℂ) := by
    simp only [sl2cAct, hA, rootMat, mul_one, Matrix.mul_apply, Fin.sum_univ_two,
      Matrix.conjTranspose_apply]
    simp
    push_cast
    linear_combination (-(d : ℂ) ^ 2) * Complex.I_sq
  have h01 : (sl2cAct (rootSL a b c d hdet) 1) 0 1 =
      (((a + b) * c : ℝ) : ℂ) - (((a + b) * d : ℝ) : ℂ) * Complex.I := by
    simp only [sl2cAct, hA, rootMat, mul_one, Matrix.mul_apply, Fin.sum_univ_two,
      Matrix.conjTranspose_apply]
    simp
    push_cast
    ring
  have h10 : (sl2cAct (rootSL a b c d hdet) 1) 1 0 =
      (((a + b) * c : ℝ) : ℂ) + (((a + b) * d : ℝ) : ℂ) * Complex.I := by
    simp only [sl2cAct, hA, rootMat, mul_one, Matrix.mul_apply, Fin.sum_univ_two,
      Matrix.conjTranspose_apply]
    simp
    push_cast
    ring
  have hsum : (a + b) * s = 2 + 2 * u 0 := by
    rw [ha, hb]; field_simp; ring
  have hsum' : a + b = s := by
    have : (a + b) * s = s * s := by rw [hsum]; nlinarith
    exact mul_right_cancel₀ hne this
  ext μ
  fin_cases μ
  · change ((sl2cAct (rootSL a b c d hdet) 1) 0 0).re / 2 +
      ((sl2cAct (rootSL a b c d hdet) 1) 1 1).re / 2 = u 0
    rw [h00, h11, Complex.ofReal_re, Complex.ofReal_re]
    have : a ^ 2 + b ^ 2 + 2 * c ^ 2 + 2 * d ^ 2 =
        (2 * (u 0 + 1) ^ 2 + 2 * (u 3) ^ 2 + 2 * (u 1) ^ 2 + 2 * (u 2) ^ 2) / s ^ 2 := by
      rw [ha, hb, hc, hd]; field_simp; ring
    have h2 : (2 * (u 0 + 1) ^ 2 + 2 * (u 3) ^ 2 + 2 * (u 1) ^ 2 + 2 * (u 2) ^ 2) / s ^ 2 =
        2 * u 0 := by
      rw [hss, div_eq_iff hs2.ne']
      nlinarith
    linarith
  · change ((sl2cAct (rootSL a b c d hdet) 1) 0 1).re / 2 +
      ((sl2cAct (rootSL a b c d hdet) 1) 1 0).re / 2 = u 1
    rw [h01, h10]
    simp
    rw [hsum', hc]
    field_simp
  · change ((sl2cAct (rootSL a b c d hdet) 1) 1 0).im = u 2
    rw [h10]
    simp
    rw [hsum', hd]
    field_simp
  · change ((sl2cAct (rootSL a b c d hdet) 1) 0 0).re / 2 -
      ((sl2cAct (rootSL a b c d hdet) 1) 1 1).re / 2 = u 3
    rw [h00, h11, Complex.ofReal_re, Complex.ofReal_re]
    have : a ^ 2 - b ^ 2 = (a + b) * (a - b) := by ring
    have hdiff : a - b = 2 * u 3 / s := by
      rw [ha, hb]; field_simp; ring
    have : (a ^ 2 + c ^ 2 + d ^ 2) / 2 - (b ^ 2 + c ^ 2 + d ^ 2) / 2 =
        (a + b) * (a - b) / 2 := by ring
    rw [this, hsum', hdiff]
    field_simp

/-- Sanity: the frame time of any `g` is future directed: the vector has positive time part. -/
theorem frameTime_future (g : PoincareCover) : 0 < frameTime g 0 := by
  have h := (sl2c_to_lorentz g.2).property.2.2
  have he : frameTime g 0 = (sl2c_to_lorentz g.2).val 0 0 := by
    change (sl2c_to_lorentz g.2).val.mulVec (Pi.single 0 1) 0 = _
    rw [Matrix.mulVec_single_one]
    rfl
  rw [he]
  first
    | exact h
    | exact lt_of_lt_of_le one_pos h
    | positivity

#print axioms frameTime_surjective
#print axioms frameTime_future

/-! ## The frame quantifier is exactly "all unit timelike directions" -/

def HasCollarMassGap (hk : HKTheory) (Δ : ℝ) : Prop :=
  0 < Δ ∧ ∃ C : ℝ, 0 < C ∧
    ∀ (g : PoincareCover) (O V : Set MinkowskiSpace)
      (a : hk.net.algebra (poincareActOnRegion g O))
      (b : hk.net.algebra (poincareActOnRegion g V)) (r : ℝ), 0 < r →
      (∀ t : ℝ, |t| < r →
        directionTranslate (frameTime g) t (poincareActOnRegion g V) ⊆
          causalComplement (poincareActOnRegion g O)) →
      ‖hk.vacuum (hk.net.embed _ a * hk.net.embed _ b)
        - hk.vacuum (hk.net.embed _ a) * hk.vacuum (hk.net.embed _ b)‖
        ≤ C * ‖hk.net.embed _ a‖ * ‖hk.net.embed _ b‖ * Real.exp (-Δ * r)

theorem pointAction_inv_cancel (g : PoincareCover) (x : MinkowskiSpace) :
    pointAction g (pointAction g⁻¹ x) = x := by
  obtain ⟨a, A⟩ := g
  change lorentzAction (sl2c_to_lorentz A)
      (lorentzAction (sl2c_to_lorentz A⁻¹) x + -lorentzAction (sl2c_to_lorentz A⁻¹) a) + a = x
  simp only [lorentzAction, Matrix.mulVec_add, Matrix.mulVec_neg, Matrix.mulVec_mulVec,
    ← RestrictedLorentzGroup.mul_val, ← map_mul, mul_inv_cancel, map_one,
    RestrictedLorentzGroup.one_val, Matrix.one_mulVec]
  abel

theorem region_cancel (g : PoincareCover) (O : Set MinkowskiSpace) :
    poincareActOnRegion g (poincareActOnRegion g⁻¹ O) = O := by
  rw [region_eq_image, region_eq_image, image_image]
  have : (fun x => pointAction g (pointAction g⁻¹ x)) = id := funext (pointAction_inv_cancel g)
  simp [this]

theorem collar_neg {O V : Set MinkowskiSpace} {u : MinkowskiSpace} {r : ℝ}
    (hc : ∀ t : ℝ, |t| < r → directionTranslate u t V ⊆ causalComplement O) :
    ∀ t : ℝ, |t| < r → directionTranslate (-u) t V ⊆ causalComplement O := by
  intro t ht
  have h := hc (-t) (by rwa [abs_neg])
  have he : directionTranslate (-u) t V = directionTranslate u (-t) V := by
    simp only [directionTranslate, smul_neg, neg_smul]
  rw [he]
  exact h

/-- **The clean equivalent definition.** `g` can be dropped: the predicate quantifies exactly over
every unit timelike direction and every pair of regions. -/
theorem collar_iff_unit_timelike (hk : HKTheory) (Δ : ℝ) :
    HasCollarMassGap hk Δ ↔
      0 < Δ ∧ ∃ C : ℝ, 0 < C ∧
        ∀ u : MinkowskiSpace, lorentzInner u u = -1 → ∀ (O V : Set MinkowskiSpace)
          (a : hk.net.algebra O) (b : hk.net.algebra V) (r : ℝ), 0 < r →
          (∀ t : ℝ, |t| < r → directionTranslate u t V ⊆ causalComplement O) →
          ‖hk.vacuum (hk.net.embed _ a * hk.net.embed _ b)
            - hk.vacuum (hk.net.embed _ a) * hk.vacuum (hk.net.embed _ b)‖
            ≤ C * ‖hk.net.embed _ a‖ * ‖hk.net.embed _ b‖ * Real.exp (-Δ * r) := by
  constructor
  · rintro ⟨hΔ, C, hC, hb⟩
    have direct : ∀ (g : PoincareCover) (O V : Set MinkowskiSpace)
        (a : hk.net.algebra O) (b : hk.net.algebra V) (r : ℝ), 0 < r →
        (∀ t : ℝ, |t| < r → directionTranslate (frameTime g) t V ⊆ causalComplement O) →
        ‖hk.vacuum (hk.net.embed _ a * hk.net.embed _ b)
          - hk.vacuum (hk.net.embed _ a) * hk.vacuum (hk.net.embed _ b)‖
          ≤ C * ‖hk.net.embed _ a‖ * ‖hk.net.embed _ b‖ * Real.exp (-Δ * r) := by
      intro g O V a b r hr hc
      obtain ⟨O', rfl⟩ : ∃ O', O = poincareActOnRegion g O' :=
        ⟨poincareActOnRegion g⁻¹ O, (region_cancel g O).symm⟩
      obtain ⟨V', rfl⟩ : ∃ V', V = poincareActOnRegion g V' :=
        ⟨poincareActOnRegion g⁻¹ V, (region_cancel g V).symm⟩
      exact hb g O' V' a b r hr hc
    refine ⟨hΔ, C, hC, fun u hu O V a b r hr hc => ?_⟩
    have hu0 : u 0 ≠ 0 := by
      intro h0
      rw [lorentzInner_apply, h0] at hu
      nlinarith [sq_nonneg (u 1), sq_nonneg (u 2), sq_nonneg (u 3)]
    rcases lt_or_gt_of_ne hu0 with hneg | hpos
    · have hu' : lorentzInner (-u) (-u) = -1 := by
        rw [← hu]; simp only [lorentzInner_apply, Pi.neg_apply]; ring
      obtain ⟨g, hg⟩ := frameTime_surjective hu' (by simpa using hneg)
      exact direct g O V a b r hr (by rw [hg]; exact collar_neg hc)
    · obtain ⟨g, hg⟩ := frameTime_surjective hu hpos
      exact direct g O V a b r hr (by rw [hg]; exact hc)
  · rintro ⟨hΔ, C, hC, hb⟩
    exact ⟨hΔ, C, hC, fun g O V a b r hr hc => hb _ (frameTime_unit g) _ _ a b r hr hc⟩

#print axioms collar_iff_unit_timelike
end PhysProof.Lens3F
