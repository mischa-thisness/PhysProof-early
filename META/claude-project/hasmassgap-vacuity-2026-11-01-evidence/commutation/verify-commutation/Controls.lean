import Headlines

/-! Skeptic controls. Mutated predicates are shown FALSE, not merely unprovable. Not part of the build. -/

noncomputable section
open Set Filter
open scoped Topology
namespace PhysProof.CommutationSkeptic
open PhysProof.Commutation FreeScalarLocalityBoundaryMatching FreeScalarVacuumAlgebraNet

variable (m : ℝ) (hm : 0 < m)

/-! ### Mutant: premise dropped. -/
def NoPremise (hk : HKTheory) (Δ : ℝ) : Prop :=
  0 < Δ ∧ ∃ C : ℝ, 0 < C ∧ ∀ (a b : hk.net.globalAlgebra) (r : ℝ), 0 < r →
    ‖hk.vacuum (a * b) - hk.vacuum a * hk.vacuum b‖ ≤ C * ‖a‖ * ‖b‖ * Real.exp (-Δ * r)

/-- If a fixed nonzero quantity is below `K e^{-Δ r}` for every `r > 0`, contradiction. -/
theorem absurd_of_decay {x K Δ : ℝ} (hx : 0 < x) (hK : 0 ≤ K) (hΔ : 0 < Δ)
    (h : ∀ r : ℝ, 0 < r → x ≤ K * Real.exp (-Δ * r)) : False := by
  set C' := K / x + 1 with hC'
  have hC'pos : 0 < C' := by positivity
  have hb := h (C' / Δ) (by positivity)
  have hexp : Real.exp (-Δ * (C' / Δ)) = Real.exp (-C') := by congr 1; field_simp
  rw [hexp] at hb
  have hlt := mul_exp_neg_lt_one (C := C')
  have hKle : K ≤ x * C' := by
    rw [hC', mul_add, mul_one, mul_div_cancel₀ _ hx.ne']; linarith
  have hep := Real.exp_pos (-C')
  have h1 : K * Real.exp (-C') ≤ x * (C' * Real.exp (-C')) := by
    calc K * Real.exp (-C') ≤ x * C' * Real.exp (-C') := mul_le_mul_of_nonneg_right hKle hep.le
      _ = _ := by ring
  nlinarith

/-- The local pair with nonzero covariance on the actual net. -/
theorem exists_cov_ne : ∃ a b : globalAlgebra m hm,
    vacuumState m hm (a * b) - vacuumState m hm a * vacuumState m hm b ≠ 0 := by
  obtain ⟨X, hX0, hXp, _⟩ := FreeScalarCompactLocalMode.local_observable_control m hm
  refine ⟨star (embed m hm FreeScalarCompactLocalMode.box X),
    embed m hm FreeScalarCompactLocalMode.box X, ?_⟩
  rw [hX0, mul_zero, sub_zero]
  intro h0
  rw [h0] at hXp
  simp at hXp

/-- **Dropping the premise makes the predicate false on the actual net, at every rate.** -/
theorem noPremise_fails (Δ : ℝ) : ¬ NoPremise (theory m hm) Δ := by
  rintro ⟨hΔ, C, hC, hb⟩
  obtain ⟨a, b, hne⟩ := exists_cov_ne m hm
  exact absurd_of_decay (norm_pos_iff.2 hne) (K := C * ‖a‖ * ‖b‖) (by positivity) hΔ
    (fun r hr => hb a b r hr)

/-- **Dropping `hc` from `covariance_le_published` gives a false statement.** Stated for the two-norm
consequence, which the published form implies through `published_le_norms`. -/
theorem published_without_premise_false :
    ¬ ∀ (a b : globalAlgebra m hm) (r : ℝ), 0 < r →
      ‖vacuumState m hm (a * b) - vacuumState m hm a * vacuumState m hm b‖ ≤
        Real.exp (-(2 * Real.pi * m) * r) * Real.sqrt
          (‖(a : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm).adjoint
              (BoseFockSpace.vacuum (OneParticleSpace m hm))‖ *
            ‖(b : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)
              (BoseFockSpace.vacuum (OneParticleSpace m hm))‖ *
            (‖(a : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)
              (BoseFockSpace.vacuum (OneParticleSpace m hm))‖ *
            ‖(b : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm).adjoint
              (BoseFockSpace.vacuum (OneParticleSpace m hm))‖)) := by
  intro hall
  obtain ⟨a, b, hne⟩ := exists_cov_ne m hm
  have hK : 0 ≤ ‖(a : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
      ‖(b : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ := by positivity
  refine absurd_of_decay (norm_pos_iff.2 hne) hK
    (Δ := 2 * Real.pi * m) (by positivity) (fun r hr => ?_)
  refine (hall a b r hr).trans ?_
  rw [mul_comm]
  exact mul_le_mul_of_nonneg_right (published_le_norms m hm a b) (Real.exp_pos _).le

/-! ### Mutant: premise on half the interval. -/
def HalfInterval (hk : HKTheory) (Δ : ℝ) : Prop :=
  0 < Δ ∧ ∃ C : ℝ, 0 < C ∧ ∀ (a b : hk.net.globalAlgebra) (r : ℝ), 0 < r →
    (∀ t : ℝ, |t| < r / 2 → Commute (hk.poincareAction (timeElement t) a) b) →
    ‖hk.vacuum (a * b) - hk.vacuum a * hk.vacuum b‖ ≤ C * ‖a‖ * ‖b‖ * Real.exp (-Δ * r)

theorem halfInterval_iff (hk : HKTheory) {Δ : ℝ} (hΔ : 0 < Δ) :
    HalfInterval hk Δ ↔ HasCommutationClustering hk (2 * Δ) := by
  constructor
  · rintro ⟨_, C, hC, hb⟩
    refine ⟨by positivity, C, hC, fun a b r hr hc => ?_⟩
    have := hb a b (2 * r) (by positivity) (fun t ht => hc t (by simpa using ht))
    convert this using 3; ring
  · rintro ⟨_, C, hC, hb⟩
    refine ⟨hΔ, C, hC, fun a b r hr hc => ?_⟩
    have := hb a b (r / 2) (by positivity) hc
    convert this using 3; ring

/-- **The half-interval mutant has the wrong gap set on the actual net.** -/
theorem halfInterval_exact {Δ : ℝ} (hΔ : 0 < Δ) :
    HalfInterval (theory m hm) Δ ↔ Δ ≤ Real.pi * m := by
  rw [halfInterval_iff _ hΔ, hasCommutationClustering_iff]
  constructor
  · rintro ⟨_, h⟩; linarith
  · intro h; exact ⟨by positivity, by linarith⟩

theorem halfInterval_false_at_old_rate : ¬ HalfInterval (theory m hm) (2 * Real.pi * m) := by
  intro h
  have := (halfInterval_exact m hm (by positivity)).1 h
  nlinarith [mul_pos Real.pi_pos hm]

/-! ### Mutant: sign flip in the exponent. -/
def SignFlip (hk : HKTheory) (Δ : ℝ) : Prop :=
  0 < Δ ∧ ∃ C : ℝ, 0 < C ∧ ∀ (a b : hk.net.globalAlgebra) (r : ℝ), 0 < r →
    (∀ t : ℝ, |t| < r → Commute (hk.poincareAction (timeElement t) a) b) →
    ‖hk.vacuum (a * b) - hk.vacuum a * hk.vacuum b‖ ≤ C * ‖a‖ * ‖b‖ * Real.exp (Δ * r)

/-- **The flipped predicate holds at every positive rate, so the rate cap is gone.** -/
theorem signFlip_all {Δ : ℝ} (hΔ : 0 < Δ) : SignFlip (theory m hm) Δ := by
  refine ⟨hΔ, 1, one_pos, fun a b r hr hc => ?_⟩
  have h := covariance_le_norms_of_premise m hm a b hr hc
  rw [one_mul]
  refine h.trans ?_
  apply mul_le_mul_of_nonneg_left _ (by positivity)
  apply Real.exp_le_exp.mpr
  have : 0 ≤ 2 * Real.pi * m * r := by positivity
  nlinarith [mul_pos hΔ hr]

theorem iff_false_for_signFlip :
    ¬ ∀ Δ : ℝ, SignFlip (theory m hm) Δ ↔ 0 < Δ ∧ Δ ≤ 2 * Real.pi * m := by
  intro h
  have hpos : 0 < 2 * Real.pi * m := by positivity
  have := ((h (2 * Real.pi * m + 1)).1 (signFlip_all m hm (by positivity))).2
  linarith

/-! ### Mutant: wrong rate in the headline iff. -/
theorem iff_false_at_four_pi :
    ¬ ∀ Δ : ℝ, HasCommutationClustering (theory m hm) Δ ↔ 0 < Δ ∧ Δ ≤ 4 * Real.pi * m := by
  intro h
  have hpos : 0 < 2 * Real.pi * m := by positivity
  have h4 := (h (4 * Real.pi * m)).2 ⟨by positivity, le_rfl⟩
  have := ((hasCommutationClustering_iff m hm).1 h4).2
  linarith

/-! ### Open versus closed interval: the difference from the paper is harmless. -/
def ClosedForm (hk : HKTheory) (Δ : ℝ) : Prop :=
  0 < Δ ∧ ∃ C : ℝ, 0 < C ∧ ∀ (a b : hk.net.globalAlgebra) (r : ℝ), 0 < r →
    (∀ t : ℝ, |t| ≤ r → Commute (hk.poincareAction (timeElement t) a) b) →
    ‖hk.vacuum (a * b) - hk.vacuum a * hk.vacuum b‖ ≤ C * ‖a‖ * ‖b‖ * Real.exp (-Δ * r)

/-- **The paper's closed interval and the predicate's open interval give the same predicate, with the
same `C`, on every theory.** No continuity of the action is needed. -/
theorem closed_iff_open (hk : HKTheory) (Δ : ℝ) :
    ClosedForm hk Δ ↔ HasCommutationClustering hk Δ := by
  constructor
  · rintro ⟨hΔ, C, hC, hb⟩
    refine ⟨hΔ, C, hC, fun a b r hr hc => ?_⟩
    have hT : Tendsto (fun s : ℝ => C * ‖a‖ * ‖b‖ * Real.exp (-Δ * s)) (𝓝[<] r)
        (𝓝 (C * ‖a‖ * ‖b‖ * Real.exp (-Δ * r))) := by
      have : Continuous (fun s : ℝ => C * ‖a‖ * ‖b‖ * Real.exp (-Δ * s)) := by fun_prop
      exact (this.tendsto r).mono_left nhdsWithin_le_nhds
    refine ge_of_tendsto hT ?_
    filter_upwards [Ioo_mem_nhdsLT hr] with s hs
    exact hb a b s hs.1 (fun t ht => hc t (lt_of_le_of_lt ht hs.2))
  · rintro ⟨hΔ, C, hC, hb⟩
    exact ⟨hΔ, C, hC, fun a b r hr hc => hb a b r hr (fun t ht => hc t ht.le)⟩

/-! ### The noise net: no continuity, so there is no generator for a spectrum condition to speak of. -/
section NoiseCont
open Noise

theorem coin_shift (g : PoincareCover) (p : MinkowskiSpace) :
    action g (coinGlobal p) = coinGlobal (FreeScalarLorentzFrameClustering.pointAction g p) := by
  apply Subtype.ext
  apply lp.ext
  funext x
  rfl

theorem coin_product_of_ne {p q : MinkowskiSpace} (h : q ≠ p) :
    vac (coinGlobal q * coinGlobal p) = 0 := by
  have hd : Disjoint ({q} : Set MinkowskiSpace) {p} := Set.disjoint_singleton.2 h
  let a : A {q} := ⟨coinFn q, coinFn_mem_A (mem_singleton q)⟩
  let b : A {p} := ⟨coinFn p, coinFn_mem_A (mem_singleton p)⟩
  have h0 := truncated_zero_of_disjoint hd a b
  have ha : StarSubalgebra.inclusion (A_mono (subset_univ {q})) a = coinGlobal q := rfl
  have hb : StarSubalgebra.inclusion (A_mono (subset_univ {p})) b = coinGlobal p := rfl
  rw [ha, hb] at h0
  have hmean : vac (coinGlobal q) = 0 := integral_coinFn q
  rw [hmean, zero_mul, sub_zero] at h0
  exact h0

theorem coin_sq (p : MinkowskiSpace) : vac (coinGlobal p * coinGlobal p) = 1 := by
  have hv := coinGlobal_variance p
  have h1 : vac (coinGlobal p) = 0 := integral_coinFn p
  rw [h1, mul_zero, sub_zero] at hv
  exact hv

theorem pointAction_time (p : MinkowskiSpace) (t : ℝ) :
    FreeScalarLorentzFrameClustering.pointAction (timeElement t) p = p + Pi.single 0 t := by
  have hmem : FreeScalarLorentzFrameClustering.pointAction (timeElement t) p ∈
      poincareActOnRegion (timeElement t) {p} := by
    rw [FreeScalarLorentzFrameClustering.region_eq_image]; exact ⟨p, rfl, rfl⟩
  have hreg : poincareActOnRegion (timeElement t) {p} = {p + Pi.single 0 t} := by
    rw [timeElement, translation_region]
    simp only [Set.image_singleton]
  rw [hreg] at hmem
  exact hmem

theorem pointAction_time_ne (p : MinkowskiSpace) {t : ℝ} (ht : t ≠ 0) :
    FreeScalarLorentzFrameClustering.pointAction (timeElement t) p ≠ p := by
  rw [pointAction_time]
  intro h
  have h0 := congrFun h 0
  simp only [Pi.add_apply, Pi.single_eq_same, add_eq_left] at h0
  exact ht h0

/-- **The time-translated vacuum correlation of a coin jumps from 1 to 0 at `t = 0`.** -/
theorem noise_time_correlation (p : MinkowskiSpace) (t : ℝ) :
    vac (action (timeElement t) (coinGlobal p) * coinGlobal p) = if t = 0 then 1 else 0 := by
  rw [coin_shift]
  split_ifs with ht
  · subst ht
    have h0 : FreeScalarLorentzFrameClustering.pointAction (timeElement 0) p = p := by
      rw [pointAction_time]; simp
    rw [h0, coin_sq]
  · exact coin_product_of_ne (pointAction_time_ne p ht)

/-- **So the time action is not strongly continuous in the GNS sense: the noise net lacks continuity,
not only a spectrum condition.** -/
theorem noise_not_continuous (p : MinkowskiSpace) :
    ¬ ContinuousAt (fun t : ℝ => vac (action (timeElement t) (coinGlobal p) * coinGlobal p)) 0 := by
  intro hc
  have hf : (fun t : ℝ => vac (action (timeElement t) (coinGlobal p) * coinGlobal p)) =
      fun t => if t = 0 then (1 : ℂ) else 0 := funext (noise_time_correlation p)
  rw [hf] at hc
  have hT := hc.tendsto
  simp only [↓reduceIte] at hT
  have hseq : Tendsto (fun n : ℕ => (1 : ℝ) / ((n : ℝ) + 1)) atTop (𝓝 0) :=
    tendsto_one_div_add_atTop_nhds_zero_nat
  have hcomp := hT.comp hseq
  have hzero : ((fun t : ℝ => if t = 0 then (1 : ℂ) else 0) ∘ fun n : ℕ => (1 : ℝ) / ((n : ℝ) + 1)) =
      fun _ => (0 : ℂ) := by
    funext n
    have : (1 : ℝ) / ((n : ℝ) + 1) ≠ 0 := by positivity
    rw [Function.comp_apply, if_neg this]
  rw [hzero] at hcomp
  have := tendsto_nhds_unique hcomp tendsto_const_nhds
  exact one_ne_zero this

end NoiseCont

/-- The docstring claim "all four predicates fail on the two-point net": the file states three; this is the fourth. -/
theorem twoConst_not_complete (Δ : ℝ) : ¬ twoConstHK.hasCausallyCompleteMassGap Δ := fun h =>
  twoConst_not_collar Δ (Lens3.hasCollarMassGap_of_hasCausallyCompleteMassGap _ h)

#print axioms twoConst_not_complete
#print axioms noPremise_fails
#print axioms published_without_premise_false
#print axioms halfInterval_iff
#print axioms halfInterval_exact
#print axioms halfInterval_false_at_old_rate
#print axioms signFlip_all
#print axioms iff_false_for_signFlip
#print axioms iff_false_at_four_pi
#print axioms closed_iff_open
#print axioms noise_time_correlation
#print axioms noise_not_continuous

end PhysProof.CommutationSkeptic
