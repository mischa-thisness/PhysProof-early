import PhysProof.Physics.QFT.HKClustering.WightmanBoundedCyclic
/-!
# Net clustering forces the missing hypothesis

If a net is realized with bounded-region cyclicity and clusters in the weakest predicate, the collar one,
at any positive rate, then the zero spectral subspace of `P₀` is the vacuum line. So within
bounded-cyclic realizations of a gapped theory, the hypothesis of the transfer is *equivalent* to its
conclusion, and the three predicates coincide.

The proof uses spatial translates: a translation-fixed vector cannot be approximated by local vectors
whose matrix elements decay. No ergodic theorem is needed, because the vector is exactly fixed.
-/

noncomputable section
open Set Filter
open scoped Topology

namespace PhysProof.WightmanTie
open Fredenhagen FreeScalarLocalityBoundaryMatching Commutation FreeScalarLorentzFrameClustering

universe w x

variable {FI : Type*} [Fintype FI] [DecidableEq FI]
  {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- A spatial shift by `n`. -/
def shift (n : ℕ) : PoincareCover := tr (Pi.single 1 (n : ℝ))

/-- A bounded set has a sup bound on its coordinates. -/
theorem exists_coord_bound {O : Set MinkowskiSpace} (hO : Bornology.IsBounded O) :
    ∃ R : ℝ, 0 ≤ R ∧ ∀ x ∈ O, ∀ i, |x i| ≤ R := by
  obtain ⟨R, hR⟩ := hO.exists_norm_le
  refine ⟨max R 0, le_max_right _ _, fun x hx i => ?_⟩
  exact (norm_le_pi_norm x i).trans ((hR x hx).trans (le_max_left _ _))

/-- **A far spatial shift of a bounded region has a large time collar with a bounded region.** -/
theorem shift_collar {O V : Set MinkowskiSpace} {R : ℝ}
    (hO : ∀ x ∈ O, ∀ i, |x i| ≤ R) (hV : ∀ x ∈ V, ∀ i, |x i| ≤ R) (n : ℕ) (t : ℝ)
    (ht : |t| < n - 4 * R) :
    directionTranslate (frameTime (1 : PoincareCover)) t (poincareActOnRegion (shift n) V) ⊆
      causalComplement O := by
  rw [HKCollarClustering.frameTime_one]
  rintro _ ⟨_, ⟨y, hy, rfl⟩, rfl⟩ z hz
  have hy0 := abs_le.mp (hV y hy 0)
  have hy1 := abs_le.mp (hV y hy 1)
  have hz0 := abs_le.mp (hO z hz 0)
  have hz1 := abs_le.mp (hO z hz 1)
  have ht' := abs_lt.mp ht
  have hyy : lorentzAction (sl2c_to_lorentz (1 : SL2C)) y = y := by
    simp [lorentzAction, RestrictedLorentzGroup.one_val]
  change 0 < lorentzInner _ _
  simp only [hyy]
  rw [lorentzInner_apply]
  simp only [Pi.sub_apply, Pi.add_apply, Pi.smul_apply, smul_eq_mul]
  have s10 : (Pi.single 1 (n : ℝ) : MinkowskiSpace) 0 = 0 := by simp
  have s11 : (Pi.single 1 (n : ℝ) : MinkowskiSpace) 1 = n := by simp
  have s12 : (Pi.single 1 (n : ℝ) : MinkowskiSpace) 2 = 0 := by simp
  have s13 : (Pi.single 1 (n : ℝ) : MinkowskiSpace) 3 = 0 := by simp
  have s00 : (Pi.single 0 (1 : ℝ) : MinkowskiSpace) 0 = 1 := by simp
  have s01 : (Pi.single 0 (1 : ℝ) : MinkowskiSpace) 1 = 0 := by simp
  have s02 : (Pi.single 0 (1 : ℝ) : MinkowskiSpace) 2 = 0 := by simp
  have s03 : (Pi.single 0 (1 : ℝ) : MinkowskiSpace) 3 = 0 := by simp
  rw [s10, s11, s12, s13, s00, s01, s02, s03]
  have hA1 : y 0 + 0 + t * 1 - z 0 < y 1 + n + t * 0 - z 1 := by linarith [hy0.2, hz0.1, hy1.1, hz1.2, ht'.2]
  have hA2 : -(y 0 + 0 + t * 1 - z 0) < y 1 + n + t * 0 - z 1 := by linarith [hy0.1, hz0.2, hy1.1, hz1.2, ht'.1]
  nlinarith [sq_nonneg (y 2 + 0 + t * 0 - z 2), sq_nonneg (y 3 + 0 + t * 0 - z 3),
    mul_pos (sub_pos.mpr hA1) (sub_pos.mpr hA2)]

theorem rep_norm (qft : WightmanTheory FI H) (g : PoincareCover) (x : H) :
    ‖qft.poincareRep g x‖ = ‖x‖ := by
  have h := qft.poincareRep_unitary g x x
  rw [inner_self_eq_norm_sq_to_K, inner_self_eq_norm_sq_to_K] at h
  have h2 : ‖qft.poincareRep g x‖ ^ 2 = ‖x‖ ^ 2 := by exact_mod_cast h
  exact (sq_eq_sq₀ (norm_nonneg _) (norm_nonneg _)).mp h2

/-- The connected matrix element along the shifts. -/
def coeff (qft : WightmanTheory FI H) (n : ℕ) (u v : H) : ℂ :=
  inner ℂ u (qft.poincareRep (shift n) v) - inner ℂ u qft.vacuum * inner ℂ qft.vacuum v

/-- In a realization the connected matrix element is a covariance of `hk`. -/
theorem coeff_eq_cov {hk : HKTheory.{w, x}} {qft : WightmanTheory FI H}
    (R : WightmanRealization hk qft) (n : ℕ) (a b : hk.net.globalAlgebra) :
    hk.vacuum (star a * hk.poincareAction (shift n) b) -
        hk.vacuum (star a) * hk.vacuum (hk.poincareAction (shift n) b) =
      coeff qft n (R.rep a qft.vacuum) (R.rep b qft.vacuum) := by
  rw [hk.vacuum_invariant, R.state_eq, R.state_eq, R.state_eq b, map_mul, map_star,
    ContinuousLinearMap.star_eq_adjoint, mul_apply_eq_comp, ContinuousLinearMap.adjoint_inner_right,
    ContinuousLinearMap.adjoint_inner_right, R.rep_action_vacuum]
  rfl

/-- **Local matrix elements decay along far spatial shifts, by the collar predicate.** -/
theorem coeff_tendsto_local {hk : HKTheory.{w, x}} {qft : WightmanTheory FI H}
    (R : WightmanRealization hk qft) {Δ : ℝ} (hc : HKCollarClustering.HasCollarClustering hk Δ)
    {O V : Set MinkowskiSpace} (hO : Bornology.IsBounded O) (hV : Bornology.IsBounded V)
    (a : hk.net.algebra O) (b : hk.net.algebra V) :
    Tendsto (fun n : ℕ => coeff qft n (R.rep (hk.net.embed O a) qft.vacuum)
      (R.rep (hk.net.embed V b) qft.vacuum)) atTop (𝓝 0) := by
  have hΔ : 0 < Δ := hc.1
  obtain ⟨C, hC, hb⟩ := HKCollarClustering.collar_direct hc
  obtain ⟨R₁, hR₁, hR₁'⟩ := exists_coord_bound hO
  obtain ⟨R₂, hR₂, hR₂'⟩ := exists_coord_bound hV
  set R₀ := max R₁ R₂ with hR₀
  have hOb : ∀ x ∈ O, ∀ i, |x i| ≤ R₀ := fun x hx i => (hR₁' x hx i).trans (le_max_left _ _)
  have hVb : ∀ x ∈ V, ∀ i, |x i| ≤ R₀ := fun x hx i => (hR₂' x hx i).trans (le_max_right _ _)
  set K : ℝ := C * ‖star (hk.net.embed O a)‖ * ‖hk.net.embed V b‖ with hK
  have hbound : ∀ᶠ n : ℕ in atTop,
      ‖coeff qft n (R.rep (hk.net.embed O a) qft.vacuum) (R.rep (hk.net.embed V b) qft.vacuum)‖ ≤
        K * Real.exp (-Δ * ((n : ℝ) - 4 * R₀)) := by
    have hlarge : ∀ᶠ n : ℕ in atTop, 4 * R₀ < (n : ℝ) :=
      tendsto_natCast_atTop_atTop.eventually_gt_atTop _
    filter_upwards [hlarge] with n hn
    obtain ⟨b', hb'⟩ := hk.action_compatible (shift n) V b
    have hr : 0 < (n : ℝ) - 4 * R₀ := by linarith
    have h1 := hb 1 O (poincareActOnRegion (shift n) V) (star a) b' _ hr
      (fun t ht => shift_collar hOb hVb n t ht)
    rw [← hb', map_star] at h1
    rw [← coeff_eq_cov R n]
    refine h1.trans ?_
    have hnorm : ‖hk.poincareAction (shift n) (hk.net.embed V b)‖ ≤ ‖hk.net.embed V b‖ :=
      NonUnitalStarAlgHom.norm_apply_le _ _
    rw [hK]
    gcongr
  refine squeeze_zero_norm' hbound ?_
  have hexp : Tendsto (fun n : ℕ => Real.exp (-Δ * ((n : ℝ) - 4 * R₀))) atTop (𝓝 0) := by
    apply Real.tendsto_exp_atBot.comp
    apply Tendsto.const_mul_atTop_of_neg (neg_lt_zero.mpr hΔ)
    exact tendsto_atTop_add_const_right _ _ tendsto_natCast_atTop_atTop
  simpa using hexp.const_mul K

theorem coeff_add_right (qft : WightmanTheory FI H) (n : ℕ) (u v w : H) :
    coeff qft n u (v + w) = coeff qft n u v + coeff qft n u w := by
  simp only [coeff, map_add, inner_add_right]
  ring

theorem coeff_smul_right (qft : WightmanTheory FI H) (n : ℕ) (u v : H) (c : ℂ) :
    coeff qft n u (c • v) = c * coeff qft n u v := by
  simp only [coeff, map_smul, inner_smul_right]
  ring

theorem coeff_add_left (qft : WightmanTheory FI H) (n : ℕ) (u u' v : H) :
    coeff qft n (u + u') v = coeff qft n u v + coeff qft n u' v := by
  simp only [coeff, inner_add_left]
  ring

theorem coeff_smul_left (qft : WightmanTheory FI H) (n : ℕ) (u v : H) (c : ℂ) :
    coeff qft n (c • u) v = (starRingEnd ℂ) c * coeff qft n u v := by
  simp only [coeff, inner_smul_left]
  ring

theorem coeff_zero_right (qft : WightmanTheory FI H) (n : ℕ) (u : H) : coeff qft n u 0 = 0 := by
  simp [coeff]

theorem coeff_zero_left (qft : WightmanTheory FI H) (n : ℕ) (v : H) : coeff qft n 0 v = 0 := by
  simp [coeff]

/-- The decay extends to the span of the bounded vectors, on both sides. -/
theorem coeff_tendsto_span {hk : HKTheory.{w, x}} {qft : WightmanTheory FI H}
    (R : WightmanRealization hk qft) {Δ : ℝ} (hc : HKCollarClustering.HasCollarClustering hk Δ)
    {u v : H} (hu : u ∈ Submodule.span ℂ (boundedVectors R))
    (hv : v ∈ Submodule.span ℂ (boundedVectors R)) :
    Tendsto (fun n : ℕ => coeff qft n u v) atTop (𝓝 0) := by
  have hright : ∀ u₀ ∈ boundedVectors R, ∀ v₀ ∈ Submodule.span ℂ (boundedVectors R),
      Tendsto (fun n : ℕ => coeff qft n u₀ v₀) atTop (𝓝 0) := by
    rintro _ ⟨O, hO, a, rfl⟩ v₀ hv₀
    induction hv₀ using Submodule.span_induction with
    | mem x hx =>
      obtain ⟨V, hV, b, rfl⟩ := hx
      exact coeff_tendsto_local R hc hO hV a b
    | zero => simp [coeff_zero_right]
    | add x y _ _ hx hy =>
      simp only [coeff_add_right]
      simpa using hx.add hy
    | smul c x _ hx =>
      simp only [coeff_smul_right]
      simpa using hx.const_mul c
  induction hu using Submodule.span_induction with
  | mem x hx => exact hright x hx v hv
  | zero => simp [coeff_zero_left]
  | add x y _ _ hx hy =>
    simp only [coeff_add_left]
    simpa using hx.add hy
  | smul c x _ hx =>
    simp only [coeff_smul_left]
    simpa using hx.const_mul ((starRingEnd ℂ) c)

/-- **Clustering in the weakest predicate, with bounded-region cyclicity, forces nondegeneracy.** -/
theorem nondegenerate_of_hasCollarClustering {hk : HKTheory.{w, x}} {qft : WightmanTheory FI H}
    (R : WightmanRealization hk qft) (hcyc : R.IsBoundedCyclic) {Δ : ℝ}
    (hc : HKCollarClustering.HasCollarClustering hk Δ) : ZeroEnergyNondegenerate qft := by
  by_contra hnd
  obtain ⟨v₀, hv₁, hv₀, hvt⟩ := exists_witness_of_degenerate qft hnd
  -- the witness is fixed by the shifts
  have hzero := (mem_zero_iff_time_fixed qft v₀).mpr hvt
  have hfix : ∀ n : ℕ, qft.poincareRep (shift n) v₀ = v₀ := fun n =>
    (translationFixed_iff_zero_energy qft v₀).mpr hzero _
  -- approximate it by a local vector
  obtain ⟨u, hu, hdist⟩ := Metric.mem_closure_iff.mp (hcyc v₀) (1 / 4) (by norm_num)
  have hu' : u ∈ Submodule.span ℂ (boundedVectors R) := hu
  have he : ‖u - v₀‖ < 1 / 4 := by rwa [dist_comm, dist_eq_norm] at hdist
  have hun : ‖u‖ ≤ 5 / 4 := by
    have := norm_add_le (u - v₀) v₀
    rw [sub_add_cancel, hv₁] at this
    linarith
  have hlower : ∀ n : ℕ, (3 / 8 : ℝ) ≤ ‖coeff qft n u u‖ := by
    intro n
    set U := qft.poincareRep (shift n) with hU
    have hUnorm : ∀ x, ‖U x‖ = ‖x‖ := rep_norm qft _
    -- the main term is close to one
    have hmain : ‖inner ℂ u (U u) - (1 : ℂ)‖ ≤ 9 / 16 := by
      have hone : inner ℂ v₀ (U v₀) = (1 : ℂ) := by
        rw [hU, hfix n, inner_self_eq_norm_sq_to_K, hv₁]
        norm_num
      have hsplit : inner ℂ u (U u) - (1 : ℂ) =
          inner ℂ (u - v₀) (U u) + inner ℂ v₀ (U (u - v₀)) := by
        rw [map_sub, inner_sub_left, inner_sub_right, hone]
        ring
      rw [hsplit]
      have h1 : ‖inner ℂ (u - v₀) (U u)‖ ≤ ‖u - v₀‖ * ‖u‖ := by
        have := norm_inner_le_norm (𝕜 := ℂ) (u - v₀) (U u)
        rwa [hUnorm] at this
      have h2 : ‖inner ℂ v₀ (U (u - v₀))‖ ≤ ‖u - v₀‖ := by
        have := norm_inner_le_norm (𝕜 := ℂ) v₀ (U (u - v₀))
        rwa [hv₁, one_mul, hUnorm] at this
      have h3 := norm_add_le (inner ℂ (u - v₀) (U u)) (inner ℂ v₀ (U (u - v₀)))
      nlinarith [norm_nonneg (u - v₀), norm_nonneg u]
    -- the vacuum term is small
    have hleft : ‖inner ℂ u qft.vacuum‖ ≤ 1 / 4 := by
      have h0 : inner ℂ v₀ qft.vacuum = (0 : ℂ) := inner_eq_zero_symm.mp hv₀
      have : inner ℂ u qft.vacuum = inner ℂ (u - v₀) qft.vacuum := by
        rw [inner_sub_left, h0, sub_zero]
      rw [this]
      have := norm_inner_le_norm (𝕜 := ℂ) (u - v₀) qft.vacuum
      rw [qft.vacuum_norm, mul_one] at this
      linarith
    have hright : ‖inner ℂ qft.vacuum u‖ ≤ 1 / 4 := by
      have : inner ℂ qft.vacuum u = inner ℂ qft.vacuum (u - v₀) := by
        rw [inner_sub_right, hv₀, sub_zero]
      rw [this]
      have := norm_inner_le_norm (𝕜 := ℂ) qft.vacuum (u - v₀)
      rw [qft.vacuum_norm, one_mul] at this
      linarith
    have hprod : ‖inner ℂ u qft.vacuum * inner ℂ qft.vacuum u‖ ≤ 1 / 16 := by
      rw [norm_mul]
      nlinarith [norm_nonneg (inner ℂ u qft.vacuum), norm_nonneg (inner ℂ qft.vacuum u)]
    -- reverse triangle inequality
    have htri : (1 : ℝ) ≤ ‖coeff qft n u u‖ + ‖inner ℂ u (U u) - (1 : ℂ)‖ +
        ‖inner ℂ u qft.vacuum * inner ℂ qft.vacuum u‖ := by
      have hexp : (1 : ℂ) = (inner ℂ u (U u) - inner ℂ u qft.vacuum * inner ℂ qft.vacuum u) -
          (inner ℂ u (U u) - 1) + inner ℂ u qft.vacuum * inner ℂ qft.vacuum u := by ring
      have hc1 : coeff qft n u u =
          inner ℂ u (U u) - inner ℂ u qft.vacuum * inner ℂ qft.vacuum u := rfl
      calc (1 : ℝ) = ‖(1 : ℂ)‖ := norm_one.symm
        _ = ‖(coeff qft n u u - (inner ℂ u (U u) - 1)) +
              inner ℂ u qft.vacuum * inner ℂ qft.vacuum u‖ := by rw [hc1, ← hexp]
        _ ≤ ‖coeff qft n u u - (inner ℂ u (U u) - 1)‖ +
              ‖inner ℂ u qft.vacuum * inner ℂ qft.vacuum u‖ := norm_add_le _ _
        _ ≤ _ := by
              have := norm_sub_le (coeff qft n u u) (inner ℂ u (U u) - 1)
              linarith
    linarith
  -- contradiction with decay
  have hlim := coeff_tendsto_span R hc hu' hu'
  have hev := (tendsto_zero_iff_norm_tendsto_zero.mp hlim).eventually_lt_const
    (show (0 : ℝ) < 3 / 8 by norm_num)
  obtain ⟨n, hn⟩ := hev.exists
  exact absurd (hlower n) (not_le.mpr hn)

/-- **Within bounded-cyclic realizations of a gapped theory, the hypothesis and the conclusions of the
transfer are one statement.** -/
theorem boundedCyclic_tfae {hk : HKTheory.{w, x}} {qft : WightmanTheory FI H}
    (R : WightmanRealization hk qft) (hcyc : R.IsBoundedCyclic) {Δ : ℝ} (hgap : qft.hasMassGap Δ) :
    (ZeroEnergyNondegenerate qft ↔ HasCommutationClustering hk Δ) ∧
    (ZeroEnergyNondegenerate qft ↔ HKCollarClustering.HasCollarClustering hk Δ) ∧
    (ZeroEnergyNondegenerate qft ↔ HasDirectionalCommutationClustering hk Δ) :=
  ⟨⟨R.hasCommutationClustering hgap, fun h =>
      nondegenerate_of_hasCollarClustering R hcyc (hasCollarClustering_of_hasCommutationClustering hk h)⟩,
    ⟨R.hasCollarClustering hgap, nondegenerate_of_hasCollarClustering R hcyc⟩,
    ⟨R.hasDirectionalCommutationClustering hgap, fun h =>
      nondegenerate_of_hasCollarClustering R hcyc
        (hasCollarClustering_of_hasCommutationClustering hk (lab_of_directional hk h))⟩⟩

/-- The old predicates force the hypothesis as well, through the review's chain. -/
theorem nondegenerate_of_hasMassGap {hk : HKTheory.{w, x}} {qft : WightmanTheory FI H}
    (R : WightmanRealization hk qft) (hcyc : R.IsBoundedCyclic) {Δ : ℝ} (h : hk.hasMassGap Δ) :
    ZeroEnergyNondegenerate qft :=
  nondegenerate_of_hasCollarClustering R hcyc
    (HKCollarClustering.hasCollarClustering_of_hasCausallyCompleteMassGap hk
      (hk.hasCausallyCompleteMassGap_of_hasMassGap h))

#print axioms shift_collar
#print axioms rep_norm
#print axioms coeff_eq_cov
#print axioms coeff_tendsto_local
#print axioms coeff_tendsto_span
#print axioms nondegenerate_of_hasCollarClustering
#print axioms boundedCyclic_tfae
#print axioms nondegenerate_of_hasMassGap

end PhysProof.WightmanTie
