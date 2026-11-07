import FredenhagenSharp
import FredenhagenControls

/-!
# Skeptic round 3: load-bearing controls for the abstract Fredenhagen theorem

* `commute_closed_of_open`: commutation on the open interval `|t| < τ` already gives it on the closed
  interval `|t| ≤ τ` (strong continuity). So `fredenhagen_open` is NOT a sharper theorem than
  `fredenhagen_1985`: the two premises are equivalent for `τ > 0`.
* `FredStatement H c w`: Fredenhagen's statement with rate `c m` and commutation window `|t| ≤ w τ`.
  True for every `H` when `0 < w` and `c ≤ w`; FALSE on the free Fock space when `c > w > 0`.
  Mutant "rate 2m" is `(c, w) = (2, 1)`; mutant "window τ/2, rate m" is `(1, 1/2)`; both refuted.
* Dropping nondegeneracy, commutation or the spectral support clause each gives a false statement.
-/

noncomputable section
open Set Filter
open scoped Topology

namespace PhysProof.SkepticRefute
open Fredenhagen

section General

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- Open-interval commutation extends to the closed interval. -/
theorem commute_closed_of_open {E : BorelPVM H} {τ : ℝ} (hτ : 0 < τ) {A B : H →L[ℂ] H}
    (hc : CommutesOnCollar E τ A B) (t : ℝ) (ht : |t| ≤ τ) :
    (E.expOp t).comp (A.comp (E.expOp (-t))) * B = B * (E.expOp t).comp (A.comp (E.expOp (-t))) := by
  have key : ∀ Φ Ψ : H,
      inner ℂ Φ (((E.expOp t).comp (A.comp (E.expOp (-t))) * B) Ψ) =
        inner ℂ Φ ((B * (E.expOp t).comp (A.comp (E.expOp (-t)))) Ψ) := by
    intro Φ Ψ
    let f : ℝ → ℂ := fun s => inner ℂ (E.expOp (-s) Φ) (A (E.expOp (-s) (B Ψ)))
    let g : ℝ → ℂ := fun s => inner ℂ (E.expOp (-s) (B.adjoint Φ)) (A (E.expOp (-s) Ψ))
    have hf_eq : ∀ s : ℝ,
        inner ℂ Φ (((E.expOp s).comp (A.comp (E.expOp (-s))) * B) Ψ) = f s := by
      intro s
      change inner ℂ Φ (E.expOp s (A (E.expOp (-s) (B Ψ)))) = _
      rw [← ContinuousLinearMap.adjoint_inner_left, BorelPVM.expOp_adjoint]
    have hg_eq : ∀ s : ℝ,
        inner ℂ Φ ((B * (E.expOp s).comp (A.comp (E.expOp (-s)))) Ψ) = g s := by
      intro s
      change inner ℂ Φ (B (E.expOp s (A (E.expOp (-s) Ψ)))) = _
      rw [← ContinuousLinearMap.adjoint_inner_left B,
        ← ContinuousLinearMap.adjoint_inner_left (E.expOp s), BorelPVM.expOp_adjoint]
    have hneg : ∀ v : H, Continuous fun s : ℝ => E.expOp (-s) v := fun v =>
      (BorelPVM.expOp_strong_continuity E v).comp continuous_neg
    have hfc : Continuous f :=
      Continuous.inner (𝕜 := ℂ) (hneg Φ) (A.continuous.comp (hneg (B Ψ)))
    have hgc : Continuous g :=
      Continuous.inner (𝕜 := ℂ) (hneg (B.adjoint Φ)) (A.continuous.comp (hneg Ψ))
    have hsub : Ioo (-τ) τ ⊆ {s : ℝ | f s = g s} := by
      intro s hs
      have h1 := (hc s (abs_lt.mpr hs)).eq
      change f s = g s
      rw [← hf_eq, ← hg_eq, h1]
    have hcl : Icc (-τ) τ ⊆ {s : ℝ | f s = g s} := by
      rw [← closure_Ioo (by linarith : -τ ≠ τ)]
      exact closure_minimal hsub (isClosed_eq hfc hgc)
    rw [hf_eq, hg_eq]
    exact hcl (abs_le.mp ht)
  apply ContinuousLinearMap.ext
  intro Ψ
  exact ext_inner_left ℂ (fun Φ => key Φ Ψ)

/-- Fredenhagen's statement with rate `c * m` and commutation window `|t| ≤ w * τ`.
`(c, w) = (1, 1)` is exactly `fredenhagen_1985`. -/
def FredStatement (H : Type*) [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (c w : ℝ) : Prop :=
  ∀ (E : BorelPVM H) (m τ : ℝ), 0 < m → 0 < τ →
    E.proj ({0} ∪ Ici m)ᶜ (measurableSet_offSpectrum m) = OrthogonalProjection.zero →
    ∀ Ω : H, ‖Ω‖ = 1 →
    (E.proj {0} (measurableSet_singleton 0)).toClm = InnerProductSpace.rankOne ℂ Ω Ω →
    ∀ A B : H →L[ℂ] H,
    (∀ t : ℝ, |t| ≤ w * τ →
      (E.expOp t).comp (A.comp (E.expOp (-t))) * B = B * (E.expOp t).comp (A.comp (E.expOp (-t)))) →
    ‖inner ℂ Ω (A (B Ω)) - inner ℂ Ω (A Ω) * inner ℂ Ω (B Ω)‖ ≤
      Real.exp (-(c * m) * τ) * (‖A.adjoint Ω‖ * ‖B Ω‖ * ‖A Ω‖ * ‖B.adjoint Ω‖) ^ (1 / 2 : ℝ)

/-- Sanity: `(1, 1)` is the headline itself. -/
theorem fredStatement_one_one : FredStatement H 1 1 := by
  intro E m τ hm hτ hsupp Ω hΩ hzero A B hcomm
  simpa only [one_mul] using
    fredenhagen_1985 E hm hτ hsupp Ω hΩ hzero A B (fun t ht => hcomm t (by simpa using ht))

/-- The true half: any window `w > 0` with rate `c ≤ w`. -/
theorem fredStatement_of_le {c w : ℝ} (hw : 0 < w) (hcw : c ≤ w) : FredStatement H c w := by
  intro E m τ hm hτ hsupp Ω hΩ hzero A B hcomm
  have h := fredenhagen_1985 E hm (mul_pos hw hτ) hsupp Ω hΩ hzero A B hcomm
  refine h.trans (mul_le_mul_of_nonneg_right ?_ (Real.rpow_nonneg (by positivity) _))
  apply Real.exp_le_exp.mpr
  have : c * m * τ ≤ w * m * τ :=
    mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_right hcw hm.le) hτ.le
  nlinarith

/-- The τ/2-window theorem with the matching rate `m/2` (weaker form) holds. -/
theorem half_window_half_rate : FredStatement H (1 / 2) (1 / 2) :=
  fredStatement_of_le (by norm_num) le_rfl


/-- `0 < m` is not load-bearing for truth: for `m ≤ 0` the bound holds by Cauchy-Schwarz and the
`t = 0` commutation. Fredenhagen states `m > 0`, so the headline is faithful; this records that the
hypothesis carries no content beyond fixing the regime. -/
theorem fredenhagen_1985_without_mass_pos (E : BorelPVM H) {m τ : ℝ} (hτ : 0 < τ)
    (hsupp : E.proj ({0} ∪ Ici m)ᶜ (measurableSet_offSpectrum m) = OrthogonalProjection.zero)
    (Ω : H) (hΩ : ‖Ω‖ = 1)
    (hzero : (E.proj {0} (measurableSet_singleton 0)).toClm = InnerProductSpace.rankOne ℂ Ω Ω)
    (A B : H →L[ℂ] H)
    (hcomm : ∀ t : ℝ, |t| ≤ τ →
      (E.expOp t).comp (A.comp (E.expOp (-t))) * B = B * (E.expOp t).comp (A.comp (E.expOp (-t)))) :
    ‖inner ℂ Ω (A (B Ω)) - inner ℂ Ω (A Ω) * inner ℂ Ω (B Ω)‖ ≤
      Real.exp (-m * τ) *
        (‖A.adjoint Ω‖ * ‖B Ω‖ * ‖A Ω‖ * ‖B.adjoint Ω‖) ^ (1 / 2 : ℝ) := by
  rcases lt_or_ge 0 m with hm | hm
  · exact fredenhagen_1985 E hm hτ hsupp Ω hΩ hzero A B hcomm
  have h0 := hcomm 0 (by rw [abs_zero]; exact hτ.le)
  simp only [neg_zero, BorelPVM.expOp_zero] at h0
  have hid : (1 : H →L[ℂ] H).comp (A.comp (1 : H →L[ℂ] H)) = A := by
    ext x
    rfl
  have hAB : A * B = B * A := by rwa [hid] at h0
  have hcen (u v : H) :
      inner ℂ u v - inner ℂ u Ω * inner ℂ Ω v = inner ℂ u (centered Ω v) := by
    simp only [centered, inner_sub_right, inner_smul_right]
    ring
  have hnc (v : H) : ‖centered Ω v‖ ≤ ‖v‖ := by
    have he : (E.proj ({0} : Set ℝ)ᶜ (measurableSet_singleton 0).compl).toClm v = centered Ω v := by
      rw [BorelPVM.proj_compl E (measurableSet_singleton 0) v, hzero]
      rfl
    rw [← he]
    exact (E.proj _ _).norm_apply_le v
  have e1 : inner ℂ Ω (A (B Ω)) - inner ℂ Ω (A Ω) * inner ℂ Ω (B Ω) =
      inner ℂ (A.adjoint Ω) (centered Ω (B Ω)) := by
    rw [← hcen]
    simp only [ContinuousLinearMap.adjoint_inner_left]
  have e2 : inner ℂ Ω (A (B Ω)) - inner ℂ Ω (A Ω) * inner ℂ Ω (B Ω) =
      inner ℂ (B.adjoint Ω) (centered Ω (A Ω)) := by
    rw [← hcen]
    simp only [ContinuousLinearMap.adjoint_inner_left]
    have h : inner ℂ Ω (A (B Ω)) = inner ℂ Ω (B (A Ω)) :=
      congrArg (fun T : H →L[ℂ] H => inner ℂ Ω (T Ω)) hAB
    rw [h, mul_comm]
  have b1 : ‖inner ℂ Ω (A (B Ω)) - inner ℂ Ω (A Ω) * inner ℂ Ω (B Ω)‖ ≤ ‖A.adjoint Ω‖ * ‖B Ω‖ := by
    rw [e1]
    exact (norm_inner_le_norm _ _).trans (mul_le_mul_of_nonneg_left (hnc _) (norm_nonneg _))
  have b2 : ‖inner ℂ Ω (A (B Ω)) - inner ℂ Ω (A Ω) * inner ℂ Ω (B Ω)‖ ≤ ‖B.adjoint Ω‖ * ‖A Ω‖ := by
    rw [e2]
    exact (norm_inner_le_norm _ _).trans (mul_le_mul_of_nonneg_left (hnc _) (norm_nonneg _))
  rw [← Real.sqrt_eq_rpow]
  set x := ‖inner ℂ Ω (A (B Ω)) - inner ℂ Ω (A Ω) * inner ℂ Ω (B Ω)‖ with hx
  have hsq : x ≤ Real.sqrt (‖A.adjoint Ω‖ * ‖B Ω‖ * ‖A Ω‖ * ‖B.adjoint Ω‖) := by
    have hx0 : 0 ≤ x := norm_nonneg _
    have h2 : x ^ 2 ≤ ‖A.adjoint Ω‖ * ‖B Ω‖ * ‖A Ω‖ * ‖B.adjoint Ω‖ := by
      calc x ^ 2 = x * x := sq x
        _ ≤ (‖A.adjoint Ω‖ * ‖B Ω‖) * (‖B.adjoint Ω‖ * ‖A Ω‖) :=
            mul_le_mul b1 b2 hx0 (by positivity)
        _ = _ := by ring
    have := Real.abs_le_sqrt h2
    rwa [abs_of_nonneg hx0] at this
  have hexp : 1 ≤ Real.exp (-m * τ) := Real.one_le_exp (by nlinarith)
  calc x ≤ Real.sqrt (‖A.adjoint Ω‖ * ‖B Ω‖ * ‖A Ω‖ * ‖B.adjoint Ω‖) := hsq
    _ = 1 * Real.sqrt (‖A.adjoint Ω‖ * ‖B Ω‖ * ‖A Ω‖ * ‖B.adjoint Ω‖) := (one_mul _).symm
    _ ≤ _ := mul_le_mul_of_nonneg_right hexp (Real.sqrt_nonneg _)

/-- Fredenhagen's statement with the nondegeneracy clause removed. -/
def NoNondegStatement (H : Type*) [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H] :
    Prop :=
  ∀ (E : BorelPVM H) (m τ : ℝ), 0 < m → 0 < τ →
    E.proj ({0} ∪ Ici m)ᶜ (measurableSet_offSpectrum m) = OrthogonalProjection.zero →
    ∀ Ω : H, ‖Ω‖ = 1 →
    ∀ A B : H →L[ℂ] H,
    (∀ t : ℝ, |t| ≤ τ →
      (E.expOp t).comp (A.comp (E.expOp (-t))) * B = B * (E.expOp t).comp (A.comp (E.expOp (-t)))) →
    ‖inner ℂ Ω (A (B Ω)) - inner ℂ Ω (A Ω) * inner ℂ Ω (B Ω)‖ ≤
      Real.exp (-m * τ) * (‖A.adjoint Ω‖ * ‖B Ω‖ * ‖A Ω‖ * ‖B.adjoint Ω‖) ^ (1 / 2 : ℝ)

/-- Fredenhagen's statement with the commutation premise removed. -/
def NoCommStatement (H : Type*) [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H] :
    Prop :=
  ∀ (E : BorelPVM H) (m τ : ℝ), 0 < m → 0 < τ →
    E.proj ({0} ∪ Ici m)ᶜ (measurableSet_offSpectrum m) = OrthogonalProjection.zero →
    ∀ Ω : H, ‖Ω‖ = 1 →
    (E.proj {0} (measurableSet_singleton 0)).toClm = InnerProductSpace.rankOne ℂ Ω Ω →
    ∀ A B : H →L[ℂ] H,
    ‖inner ℂ Ω (A (B Ω)) - inner ℂ Ω (A Ω) * inner ℂ Ω (B Ω)‖ ≤
      Real.exp (-m * τ) * (‖A.adjoint Ω‖ * ‖B Ω‖ * ‖A Ω‖ * ‖B.adjoint Ω‖) ^ (1 / 2 : ℝ)

/-- Fredenhagen's statement with the spectral support clause removed. -/
def NoSupportStatement (H : Type*) [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H] :
    Prop :=
  ∀ (E : BorelPVM H) (m τ : ℝ), 0 < m → 0 < τ →
    ∀ Ω : H, ‖Ω‖ = 1 →
    (E.proj {0} (measurableSet_singleton 0)).toClm = InnerProductSpace.rankOne ℂ Ω Ω →
    ∀ A B : H →L[ℂ] H,
    (∀ t : ℝ, |t| ≤ τ →
      (E.expOp t).comp (A.comp (E.expOp (-t))) * B = B * (E.expOp t).comp (A.comp (E.expOp (-t)))) →
    ‖inner ℂ Ω (A (B Ω)) - inner ℂ Ω (A Ω) * inner ℂ Ω (B Ω)‖ ≤
      Real.exp (-m * τ) * (‖A.adjoint Ω‖ * ‖B Ω‖ * ‖A Ω‖ * ‖B.adjoint Ω‖) ^ (1 / 2 : ℝ)

end General

section TwoLevel
open SpectralCorrelationDecay.TwoLevel FredenhagenControls

/-- Dropping nondegeneracy gives a false statement (`H = 0` on `ℂ²`). -/
theorem not_noNondegStatement : ¬ NoNondegStatement Space := by
  intro hS
  have hctl := nondegeneracy_load_bearing (m := 1) (τ := 1) one_pos one_pos
  obtain ⟨hsupp, hΩ, hcomm, -, hfalse⟩ := hctl
  apply hfalse
  have h := hS _ 1 1 one_pos one_pos hsupp _ hΩ flip flip (fun t _ => (hcomm t).eq)
  rw [← Real.sqrt_eq_rpow] at h
  exact h

/-- Dropping commutation gives a false statement (two-level model, flip). -/
theorem not_noCommStatement : ¬ NoCommStatement Space := by
  intro hS
  obtain ⟨hg, hfalse, -⟩ := commutation_load_bearing (τ := 1) one_pos
  apply hfalse
  have h := hS _ 1 1 one_pos one_pos hg.support _ hg.unit hg.zero_eq flip flip
  rw [← Real.sqrt_eq_rpow] at h
  exact h

end TwoLevel

section Core
open RealAxisGluing

/-- Mutant of the complex-analysis core `collar_decay_geom` with rate `2μ`: false, refuted by the
repo's attained witness `AnalyticCollarDecay.sharp` at `r = μ = 1`. -/
theorem collar_decay_geom_rate_two_false :
    ¬ ∀ (F : ℂ → ℂ) (r μ Cp Cm : ℝ), 0 < r → 0 ≤ μ → 0 ≤ Cp → 0 ≤ Cm →
      AnalyticOnNhd ℂ F (collarDomain r) →
      (∀ z ∈ collarDomain r, 0 ≤ z.im → ‖F z‖ ≤ Cp * Real.exp (-μ * z.im)) →
      (∀ z ∈ collarDomain r, z.im < 0 → ‖F z‖ ≤ Cm * Real.exp (μ * z.im)) →
      ‖F 0‖ ≤ Real.exp (-(2 * μ) * r) * Real.sqrt (Cp * Cm) := by
  intro h
  obtain ⟨h1, h2, h3, h4⟩ :=
    FredenhagenCore.collar_decay_geom_attained (r := 1) (μ := 1) one_pos zero_le_one
  have hb := h _ 1 1 1 1 one_pos zero_le_one zero_le_one zero_le_one h1 h2 h3
  rw [h4] at hb
  have hs : Real.sqrt (1 * 1) = 1 := by simp
  rw [hs] at hb
  have hb' : Real.exp (-1) ≤ Real.exp (-(2 * 1) * 1) := by simpa using hb
  have := Real.exp_le_exp.mp hb'
  norm_num at this

end Core

section FreeNet
open BoseFockSpace FredenhagenFreeNet FredenhagenSharp
open FreeScalarVacuumAlgebraNet FreeScalarLocalityBoundaryMatching

set_option allowUnsafeReducibility true in
attribute [local reducible] BoseFockSpace ScalarFockSpace

variable (m : ℝ) (hm : 0 < m)

/-- The false half: on the free Fock space, rate `c m` with window `|t| ≤ w τ` is refuted whenever
`c > w > 0`. In particular rate `2m` (`c = 2, w = 1`) and window `τ/2` with rate `m`
(`c = 1, w = 1/2`). -/
theorem not_fredStatement_of_lt {c w : ℝ} (hw : 0 < w) (hwc : w < c) :
    ¬ FredStatement (BoseFockSpace (OneParticleSpace m hm)) c w := by
  intro hS
  have h2 : 0 < 2 * Real.pi * m := by positivity
  have hcw : 1 < c / w := (one_lt_div hw).mpr hwc
  apply support_load_bearing m hm (M := (c / w) * (2 * Real.pi * m)) (by nlinarith)
  intro O V r hr hcol A B
  have hcl := commute_closed_of_open hr (commutesOnCollar m hm O V r hcol A B)
  have hwr : w * (r / w) = r := by field_simp
  have hb := hS (energyPVM m hm) (2 * Real.pi * m) (r / w) h2 (div_pos hr hw)
    (free_gappedVacuum m hm).support (vacuum (OneParticleSpace m hm)) (vacuum_norm _)
    (free_gappedVacuum m hm).zero_eq _ _ (fun t ht => hcl t (by rw [hwr] at ht; exact ht))
  simp only [embed_coe] at hb
  rw [← Real.sqrt_eq_rpow] at hb
  have he : -(c * (2 * Real.pi * m)) * (r / w) = -((c / w) * (2 * Real.pi * m)) * r := by
    field_simp
  rw [he] at hb
  exact hb

/-- Mutant 1, rate `2m`, is false. -/
theorem rate_two_m_false : ¬ FredStatement (BoseFockSpace (OneParticleSpace m hm)) 2 1 :=
  not_fredStatement_of_lt m hm one_pos (by norm_num)

/-- Mutant 5, window `|t| ≤ τ/2` with rate `m`, is false. -/
theorem half_window_full_rate_false :
    ¬ FredStatement (BoseFockSpace (OneParticleSpace m hm)) 1 (1 / 2) :=
  not_fredStatement_of_lt m hm (by norm_num) (by norm_num)

/-- Dropping the spectral support clause gives a false statement (free net at mass `4 π m`). -/
theorem not_noSupportStatement : ¬ NoSupportStatement (BoseFockSpace (OneParticleSpace m hm)) := by
  intro hS
  have h2 : 0 < 2 * Real.pi * m := by positivity
  apply support_load_bearing m hm (M := 2 * (2 * Real.pi * m)) (by linarith)
  intro O V r hr hcol A B
  have hcl := commute_closed_of_open hr (commutesOnCollar m hm O V r hcol A B)
  have hb := hS (energyPVM m hm) (2 * (2 * Real.pi * m)) r (by linarith) hr
    (vacuum (OneParticleSpace m hm)) (vacuum_norm _) (free_gappedVacuum m hm).zero_eq _ _ hcl
  simp only [embed_coe] at hb
  rw [← Real.sqrt_eq_rpow] at hb
  exact hb

end FreeNet

#print axioms commute_closed_of_open
#print axioms fredStatement_one_one
#print axioms fredStatement_of_le
#print axioms half_window_half_rate
#print axioms fredenhagen_1985_without_mass_pos
#print axioms not_noNondegStatement
#print axioms not_noCommStatement
#print axioms not_fredStatement_of_lt
#print axioms rate_two_m_false
#print axioms half_window_full_rate_false
#print axioms not_noSupportStatement
#print axioms collar_decay_geom_rate_two_false

end PhysProof.SkepticRefute
