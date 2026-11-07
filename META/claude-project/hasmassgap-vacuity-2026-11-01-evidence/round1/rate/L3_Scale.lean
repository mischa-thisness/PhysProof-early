import PhysProof.Physics.QFT.FreeField.FreeScalarLorentzFrameClustering

/-! Lens 3: a scale-covariant theory with one correlated collar pair has no collar gap.
Not part of the build. -/

noncomputable section
open Set Filter
open scoped Topology
namespace PhysProof.Lens3
open FreeScalarLorentzFrameClustering

/-- Dilation of a region about the origin. -/
def dilate (lam : ℝ) (O : Set MinkowskiSpace) : Set MinkowskiSpace := (fun x => lam • x) '' O

theorem square_smul (lam : ℝ) (x : MinkowskiSpace) :
    lorentzInner (lam • x) (lam • x) = lam ^ 2 * lorentzInner x x := by
  simp only [lorentzInner_apply, Pi.smul_apply, smul_eq_mul]
  ring

/-- Dilations multiply any collar radius. -/
theorem dilate_collar {O V : Set MinkowskiSpace} {u : MinkowskiSpace} {r lam : ℝ} (hlam : 0 < lam)
    (hc : ∀ t : ℝ, |t| < r → directionTranslate u t V ⊆ causalComplement O) :
    ∀ t : ℝ, |t| < lam * r → directionTranslate u t (dilate lam V) ⊆ causalComplement (dilate lam O) := by
  intro t ht
  rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩ _ ⟨o, ho, rfl⟩
  have hlt : |t / lam| < r := by
    rw [abs_div, abs_of_pos hlam, div_lt_iff₀ hlam]
    linarith
  have h := hc (t / lam) hlt ⟨v, hv, rfl⟩ o ho
  have heq : (fun x => x + t • u) ((fun x => lam • x) v) - (fun x => lam • x) o =
      lam • ((fun x => x + (t / lam) • u) v - o) := by
    simp only [smul_sub, smul_add, smul_smul]
    rw [mul_div_cancel₀ _ hlam.ne']
  rw [gt_iff_lt, heq, square_smul]
  exact mul_pos (by positivity) h

/-- **Discrimination, abstract.** The direct form of the collar bound cannot hold at any positive
rate for a theory carrying a scale covariance of its correlations, once one collar pair is correlated.
This is the massless free field's situation: its vacuum is dilation invariant, and its covariances
are nonzero at spacelike separation. The repository has no massless net (`hm : 0 < m`), so this is
not instantiated here. -/
theorem no_positive_rate_of_scale_covariance (hk : HKTheory) {Δ C r : ℝ} (hΔ : 0 < Δ) (hr : 0 < r)
    {O V : Set MinkowskiSpace} {u : MinkowskiSpace}
    (hc : ∀ t : ℝ, |t| < r → directionTranslate u t V ⊆ causalComplement O)
    (a : hk.net.algebra O) (b : hk.net.algebra V)
    (hne : hk.vacuum (hk.net.embed _ a * hk.net.embed _ b)
      - hk.vacuum (hk.net.embed _ a) * hk.vacuum (hk.net.embed _ b) ≠ 0)
    (hbound : ∀ (O' V' : Set MinkowskiSpace) (a' : hk.net.algebra O') (b' : hk.net.algebra V')
      (r' : ℝ), 0 < r' →
      (∀ t : ℝ, |t| < r' → directionTranslate u t V' ⊆ causalComplement O') →
      ‖hk.vacuum (hk.net.embed _ a' * hk.net.embed _ b')
        - hk.vacuum (hk.net.embed _ a') * hk.vacuum (hk.net.embed _ b')‖
        ≤ C * ‖hk.net.embed _ a'‖ * ‖hk.net.embed _ b'‖ * Real.exp (-Δ * r'))
    (hdil : ∀ lam : ℝ, 0 < lam → ∃ (a' : hk.net.algebra (dilate lam O)) (b' : hk.net.algebra (dilate lam V)),
      ‖hk.net.embed _ a'‖ = ‖hk.net.embed _ a‖ ∧ ‖hk.net.embed _ b'‖ = ‖hk.net.embed _ b‖ ∧
      hk.vacuum (hk.net.embed _ a' * hk.net.embed _ b')
        - hk.vacuum (hk.net.embed _ a') * hk.vacuum (hk.net.embed _ b') =
      hk.vacuum (hk.net.embed _ a * hk.net.embed _ b)
        - hk.vacuum (hk.net.embed _ a) * hk.vacuum (hk.net.embed _ b)) : False := by
  set M := ‖hk.vacuum (hk.net.embed _ a * hk.net.embed _ b)
      - hk.vacuum (hk.net.embed _ a) * hk.vacuum (hk.net.embed _ b)‖ with hM
  have hMpos : 0 < M := norm_pos_iff.mpr hne
  have hall : ∀ lam : ℝ, 0 < lam →
      M ≤ C * ‖hk.net.embed _ a‖ * ‖hk.net.embed _ b‖ * Real.exp (-(Δ * r) * lam) := by
    intro lam hlam
    obtain ⟨a', b', hna, hnb, hcov⟩ := hdil lam hlam
    have h := hbound _ _ a' b' (lam * r) (mul_pos hlam hr) (dilate_collar hlam hc)
    rw [hcov, hna, hnb] at h
    have he : -Δ * (lam * r) = -(Δ * r) * lam := by ring
    rwa [he] at h
  have ht : Tendsto (fun lam : ℝ =>
      C * ‖hk.net.embed _ a‖ * ‖hk.net.embed _ b‖ * Real.exp (-(Δ * r) * lam)) atTop (𝓝 0) := by
    have hexp : Tendsto (fun lam : ℝ => Real.exp (-(Δ * r) * lam)) atTop (𝓝 0) := by
      have hpos : 0 < Δ * r := mul_pos hΔ hr
      have : Tendsto (fun lam : ℝ => (Δ * r) * lam) atTop atTop :=
        Tendsto.const_mul_atTop hpos tendsto_id
      have h2 := Real.tendsto_exp_neg_atTop_nhds_zero.comp this
      refine h2.congr fun lam => ?_
      simp only [Function.comp_apply]
      congr 1
      ring
    simpa using hexp.const_mul (C * ‖hk.net.embed _ a‖ * ‖hk.net.embed _ b‖)
  have hle : M ≤ 0 := by
    refine ge_of_tendsto ht ?_
    filter_upwards [eventually_gt_atTop 0] with lam hlam
    exact hall lam hlam
  linarith

#print axioms no_positive_rate_of_scale_covariance
end PhysProof.Lens3
