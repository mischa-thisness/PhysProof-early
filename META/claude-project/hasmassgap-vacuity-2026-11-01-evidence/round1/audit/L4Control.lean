import PhysProof.Physics.QFT.Axioms.HaagKastler

/-! Lens-4 read-only probes: the negated control, and the information bridge. -/

set_option autoImplicit false
open PhysProof

namespace Lens4C

abbrev Two : Type := Bool → ℂ

noncomputable def twoNet : LocalAlgebraNet.{0, 0} where
  algebra := fun _ => Two
  algebraInst := fun _ => inferInstance
  inclusion := fun _ _ _ => StarAlgHom.id ℂ Two
  globalAlgebra := Two
  globalInst := inferInstance
  embed := fun _ => StarAlgHom.id ℂ Two
  embed_compatible := fun _ _ _ _ => rfl

noncomputable def avg : Two →L[ℂ] ℂ :=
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

/-- A commutative constant net with a two-point spectrum and the averaging state. Every
stored `HKTheory` field holds; the truncated correlation of the sign function is `1` at
every separation. -/
noncomputable def twoHK : HKTheory.{0, 0} where
  net := twoNet
  locality := fun _ _ _ a₁ a₂ => @Commute.all Two _ _ _
  poincareAction := fun _ => StarAlgHom.id ℂ Two
  action_compatible := fun _ _ a => ⟨a, rfl⟩
  vacuum := avg
  vacuum_positive := fun a => avg_star_mul_nonneg a
  vacuum_normalized := by
    show avg (1 : Two) = 1
    rw [avg_apply]
    simp
    norm_num
  vacuum_invariant := fun _ _ => rfl
  spectralCondition := fun _ _ => rfl

/-- The sign observable. -/
noncomputable def sgn : Two := fun b => if b then 1 else -1

theorem sgn_norm_le : ‖sgn‖ ≤ 1 := by
  rw [pi_norm_le_iff_of_nonneg (by norm_num)]
  intro b
  cases b <;> simp [sgn]

/-- Negated control: the two-point net has no completed gap at any rate. -/
theorem two_not_complete_gap (Δ : ℝ) : ¬ twoHK.hasCausallyCompleteMassGap Δ := by
  rintro ⟨hΔ, C, hC, hb⟩
  have hd : 0 < C / Δ := div_pos hC hΔ
  have hx : 0 ≤ C / Δ / 2 := by positivity
  have hsep := rightWedge_leftWedge_neg_separated hx
  have h2 : 2 * (C / Δ / 2) = C / Δ := by ring
  have key := hb (rightWedge (C / Δ / 2)) (leftWedge (-(C / Δ / 2))) sgn sgn hsep.1 (C / Δ) hd
    (by
      intro x hx' y hy'
      have := hsep.2 x hx' y hy'
      rwa [h2] at this)
  -- the left side is exactly 1
  have hl : twoHK.vacuum (twoHK.net.embed (rightWedge (C / Δ / 2)) sgn *
        twoHK.net.embed (leftWedge (-(C / Δ / 2))) sgn)
      - twoHK.vacuum (twoHK.net.embed (rightWedge (C / Δ / 2)) sgn) *
        twoHK.vacuum (twoHK.net.embed (leftWedge (-(C / Δ / 2))) sgn) = 1 := by
    show avg (sgn * sgn) - avg sgn * avg sgn = 1
    simp only [avg_apply, Pi.mul_apply, sgn]
    norm_num
  rw [hl, norm_one] at key
  have hn : ‖twoHK.net.embed (rightWedge (C / Δ / 2)) sgn‖ ≤ 1 := sgn_norm_le
  have hn' : ‖twoHK.net.embed (leftWedge (-(C / Δ / 2))) sgn‖ ≤ 1 := sgn_norm_le
  have hexp : Real.exp (-Δ * (C / Δ)) = Real.exp (-C) := by
    congr 1
    field_simp
  rw [hexp] at key
  have hlt : C * Real.exp (-C) < 1 := by
    have h1 : C + 1 ≤ Real.exp C := Real.add_one_le_exp C
    have h3 : Real.exp (-C) = (Real.exp C)⁻¹ := Real.exp_neg C
    rw [h3, ← div_eq_mul_inv, div_lt_one (Real.exp_pos C)]
    linarith
  have hle : C * ‖twoHK.net.embed (rightWedge (C / Δ / 2)) sgn‖ *
      ‖twoHK.net.embed (leftWedge (-(C / Δ / 2))) sgn‖ * Real.exp (-C)
      ≤ C * 1 * 1 * Real.exp (-C) := by
    gcongr
  have : (1 : ℝ) ≤ C * Real.exp (-C) := by
    calc (1 : ℝ) ≤ _ := key
      _ ≤ C * 1 * 1 * Real.exp (-C) := hle
      _ = C * Real.exp (-C) := by ring
  linarith

/-- So it has no uncompleted gap either. -/
theorem two_not_gap (Δ : ℝ) : ¬ twoHK.hasMassGap Δ :=
  fun h => two_not_complete_gap Δ (HKTheory.hasCausallyCompleteMassGap_of_hasMassGap _ h)

/-! ## The information bridge -/

/-- The conclusion of `massGap_information_bridge`, as a predicate of `Δ` alone. It has no
`hk` in it. -/
def BridgeConclusion (Δ : ℝ) : Prop :=
  ∃ (C : ℝ), 0 < C ∧
    ∀ r, 0 < r → 0 < petzRecoveryBound Δ C r ∧
      ∀ r', r ≤ r' → petzRecoveryBound Δ C r' ≤ petzRecoveryBound Δ C r

/-- The conclusion is exactly `0 ≤ Δ`: pure arithmetic of `C * exp (-2 * Δ * r)`. -/
theorem bridgeConclusion_iff (Δ : ℝ) : BridgeConclusion Δ ↔ 0 ≤ Δ := by
  constructor
  · rintro ⟨C, hC, h⟩
    by_contra hΔ
    rw [not_le] at hΔ
    have := (h 1 one_pos).2 2 (by norm_num)
    unfold petzRecoveryBound at this
    have h2 := (mul_le_mul_iff_right₀ hC).1 this
    have h3 := Real.exp_le_exp.1 h2
    linarith
  · intro hΔ
    refine ⟨1, one_pos, fun r _ => ⟨petzRecoveryBound_pos one_pos, fun r' hr' => ?_⟩⟩
    unfold petzRecoveryBound
    apply mul_le_mul_of_nonneg_left _ zero_le_one
    apply Real.exp_le_exp.2
    nlinarith

/-- The in-tree theorem's own type, proved with only the first conjunct of the gap: no use
of the correlation bound and no use of the constant it supplies. -/
example : type_of% @PhysProof.massGap_information_bridge.{0, 0} :=
  fun _hk Δ hΔ => (bridgeConclusion_iff Δ).2 hΔ.1.le

/-- The full conclusion holds with `hk` the gapless control net in scope and the gap
hypothesis replaced by `0 < Δ`. -/
example (Δ : ℝ) (hΔ : 0 < Δ) : ¬ twoHK.hasMassGap Δ ∧ BridgeConclusion Δ :=
  ⟨two_not_gap Δ, (bridgeConclusion_iff Δ).2 hΔ.le⟩

end Lens4C

#print axioms Lens4C.twoHK
#print axioms Lens4C.two_not_complete_gap
#print axioms Lens4C.two_not_gap
#print axioms Lens4C.bridgeConclusion_iff
