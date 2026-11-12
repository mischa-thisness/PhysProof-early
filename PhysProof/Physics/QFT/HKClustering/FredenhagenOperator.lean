import PhysProof.Physics.QFT.HKClustering.Fredenhagen
/-!
# Fredenhagen's hypotheses in operator language

`gappedVacuum_iff`: for a self-adjoint `T` with Borel spectral measure `E`, the PVM predicate
`GappedVacuum E m Ω` is equivalent to Fredenhagen's own wording: real spectrum of `T` in
`{0} ∪ [m, ∞)`, and `Ω` the unique normalized zero eigenvector of `T`. So the PVM form of the theorem
is not a reformulation that changed the hypotheses. `fredenhagen_1985_verbatim` states the theorem
that way.
-/

noncomputable section
open MeasureTheory Set Filter
open scoped Topology

namespace PhysProof.FredenhagenOperator
open Fredenhagen BorelPVM BoundedTransformLift

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- A vector with `E{0}` fixing it has its scalar spectral measure concentrated at zero, and
conversely. -/
theorem measure_compl_zero_iff (E : BorelPVM H) (v : H) :
    scalarPVMMeasureB E v ({0}ᶜ : Set ℝ) = 0 ↔
      (E.proj {0} (measurableSet_singleton 0)).toClm v = v := by
  rw [scalarPVMMeasureB_apply E v _ (measurableSet_singleton 0).compl,
    BorelPVM.proj_compl E (measurableSet_singleton 0) v]
  constructor
  · intro h
    have h0 := ENNReal.ofReal_eq_zero.mp h
    have hn : ‖v - (E.proj {0} (measurableSet_singleton 0)).toClm v‖ = 0 := by
      nlinarith [norm_nonneg (v - (E.proj {0} (measurableSet_singleton 0)).toClm v)]
    exact (sub_eq_zero.mp (norm_eq_zero.mp hn)).symm
  · intro h
    rw [h, sub_self]
    simp

/-- **The zero spectral subspace is the kernel of `T`.** -/
theorem mem_ker_iff {T : UnboundedOperator H} {hsa : T.IsSelfAdjoint} {E : BorelPVM H}
    (hE : RepresentsBW T hsa E) (v : H) :
    (∃ hv : v ∈ T.domain, T.toFun ⟨v, hv⟩ = 0) ↔
      (E.proj {0} (measurableSet_singleton 0)).toClm v = v := by
  obtain ⟨⟨hdom, hen⟩, -⟩ := hE
  rw [← measure_compl_zero_iff]
  constructor
  · rintro ⟨hv, h0⟩
    have hi := (hdom v).mp hv
    have he := hen ⟨v, hv⟩
    rw [h0, norm_zero, zero_pow two_ne_zero] at he
    have hae := (integral_eq_zero_iff_of_nonneg (fun x => sq_nonneg x) hi).mp he
    have hnull : scalarPVMMeasureB E v {x : ℝ | ¬ x ^ 2 = (0 : ℝ → ℝ) x} = 0 := ae_iff.mp hae
    refine measure_mono_null ?_ hnull
    intro x hx
    have hx' : x ≠ 0 := hx
    simpa using hx'
  · intro h
    have hae : (fun x : ℝ => x ^ 2) =ᵐ[scalarPVMMeasureB E v] 0 := by
      apply ae_iff.mpr
      refine measure_mono_null ?_ h
      intro x hx hx0
      apply hx
      have : x = 0 := hx0
      simp [this]
    have hi : Integrable (fun x : ℝ => x ^ 2) (scalarPVMMeasureB E v) :=
      (integrable_congr hae).mpr (integrable_zero _ _ _)
    have hv := (hdom v).mpr hi
    refine ⟨hv, ?_⟩
    have he := hen ⟨v, hv⟩
    rw [integral_congr_ae hae] at he
    simp only [Pi.zero_apply, integral_zero] at he
    have : ‖T.toFun ⟨v, hv⟩‖ ^ 2 = 0 := he.symm
    exact norm_eq_zero.mp (pow_eq_zero_iff two_ne_zero |>.mp this)

/-- The off-spectrum set is the union of the negative half line and the open gap. -/
theorem offSpectrum_eq {m : ℝ} (hm : 0 < m) :
    ({0} ∪ Ici m : Set ℝ)ᶜ = (⋃ n : ℕ, Ioo (-(n + 1 : ℝ)) 0) ∪ Ioo 0 m := by
  ext x
  simp only [mem_compl_iff, mem_union, mem_singleton_iff, mem_Ici, not_or, not_le, mem_iUnion,
    mem_Ioo]
  constructor
  · rintro ⟨h0, hx⟩
    rcases lt_or_gt_of_ne h0 with hneg | hpos
    · left
      obtain ⟨n, hn⟩ := exists_nat_gt (-x)
      exact ⟨n, by linarith, hneg⟩
    · exact Or.inr ⟨hpos, hx⟩
  · rintro (⟨n, _, h2⟩ | ⟨h1, h2⟩)
    · exact ⟨h2.ne, by linarith⟩
    · exact ⟨h1.ne', h2⟩

/-- Real spectrum in `{0} ∪ [m, ∞)` is exactly the `support` clause. -/
theorem support_iff {T : UnboundedOperator H} {hsa : T.IsSelfAdjoint} {E : BorelPVM H}
    (hE : RepresentsBW T hsa E) {m : ℝ} (hm : 0 < m) :
    E.proj ({0} ∪ Ici m)ᶜ (measurableSet_offSpectrum m) = OrthogonalProjection.zero ↔
      ∀ r : ℝ, (r : ℂ) ∈ T.spectrum → r = 0 ∨ m ≤ r := by
  have hT := BorelPVM.eq_unbOperatorB_of_representsBW T hsa E hE
  constructor
  · intro h r hr
    by_contra hcon
    push Not at hcon
    obtain ⟨h0, hrm⟩ := hcon
    rw [hT] at hr
    have hopen : IsOpen ({0} ∪ Ici m : Set ℝ)ᶜ :=
      (((isClosed_singleton).union isClosed_Ici)).isOpen_compl
    have hmem : r ∈ ({0} ∪ Ici m : Set ℝ)ᶜ := by
      simp only [mem_compl_iff, mem_union, mem_singleton_iff, mem_Ici, not_or, not_le]
      exact ⟨h0, hrm⟩
    obtain ⟨ε, hε, hball⟩ := Metric.isOpen_iff.mp hopen r hmem
    have hband := (BorelPVM.mem_spectrum_unbOperatorB_idℂ_iff E r).mp hr ε hε
    apply hband
    apply BorelPVM.proj_subset_zero E measurableSet_Ioo (measurableSet_offSpectrum m) _ h
    intro x hx
    apply hball
    rw [Metric.mem_ball, Real.dist_eq, abs_lt]
    constructor <;> linarith [hx.1, hx.2]
  · intro h
    have hres : ∀ r : ℝ, r ≠ 0 → r < m → (r : ℂ) ∈ (unbOperatorB E idℂ idℂ_measurable).resolventSet := by
      intro r h0 hr
      rw [← hT]
      by_contra hcon
      rcases h r hcon with h1 | h1
      · exact h0 h1
      · exact absurd hr (not_lt_of_ge h1)
    apply BorelPVM.proj_eq_zero_of_forall_measure_zero
    intro x
    rw [offSpectrum_eq hm]
    apply measure_union_null
    · apply measure_iUnion_null
      intro n
      apply BorelPVM.scalarPVMMeasureB_eq_zero_of_proj_zero E measurableSet_Ioo
      apply BorelPVM.proj_Ioo_eq_zero_of_forall_mem_resolventSet
      intro r hr
      exact hres r hr.2.ne (lt_trans hr.2 hm)
    · apply BorelPVM.scalarPVMMeasureB_eq_zero_of_proj_zero E measurableSet_Ioo
      apply BorelPVM.proj_Ioo_eq_zero_of_forall_mem_resolventSet
      intro r hr
      exact hres r hr.1.ne' hr.2

/-- Nondegeneracy in `E` is exactly "`Ω` is the unique normalized zero eigenvector of `T`". -/
theorem zero_eq_iff {T : UnboundedOperator H} {hsa : T.IsSelfAdjoint} {E : BorelPVM H}
    (hE : RepresentsBW T hsa E) {Ω : H} (hΩ : ‖Ω‖ = 1) :
    (E.proj {0} (measurableSet_singleton 0)).toClm = InnerProductSpace.rankOne ℂ Ω Ω ↔
      (∃ h : Ω ∈ T.domain, T.toFun ⟨Ω, h⟩ = 0) ∧
        ∀ v : T.domain, T.toFun v = 0 → ∃ c : ℂ, (v : H) = c • Ω := by
  have hii : inner ℂ Ω Ω = (1 : ℂ) := by
    rw [inner_self_eq_norm_sq_to_K, hΩ]
    simp
  constructor
  · intro h
    have happ (v : H) : (E.proj {0} (measurableSet_singleton 0)).toClm v = inner ℂ Ω v • Ω := by
      rw [h]; rfl
    refine ⟨(mem_ker_iff hE Ω).mpr (by rw [happ, hii, one_smul]), ?_⟩
    intro v hv
    have := (mem_ker_iff hE (v : H)).mp ⟨v.2, by simpa using hv⟩
    exact ⟨inner ℂ Ω (v : H), by rw [← happ, this]⟩
  · rintro ⟨h0, huniq⟩
    have hfix := (mem_ker_iff hE Ω).mp h0
    apply ContinuousLinearMap.ext
    intro v
    let P := (E.proj {0} (measurableSet_singleton 0))
    have hPP : P.toClm (P.toClm v) = P.toClm v := P.apply_apply v
    obtain ⟨hw, hTw⟩ := (mem_ker_iff hE (P.toClm v)).mpr hPP
    obtain ⟨c, hc⟩ := huniq ⟨P.toClm v, hw⟩ hTw
    have hc' : P.toClm v = c • Ω := hc
    have hcoef : c = inner ℂ Ω v := by
      have h1 : inner ℂ Ω (P.toClm v) = c := by
        rw [hc', inner_smul_right, hii, mul_one]
      have h2 : inner ℂ Ω (P.toClm v) = inner ℂ (P.toClm Ω) v := (P.self_adjoint Ω v).symm
      change inner ℂ Ω (P.toClm v) = _ at h1
      rw [h2, show P.toClm Ω = Ω from hfix] at h1
      exact h1.symm
    change P.toClm v = _
    rw [hc', hcoef]
    rfl

/-- **`GappedVacuum` is exactly Fredenhagen's hypotheses on `T`.** -/
theorem gappedVacuum_iff {T : UnboundedOperator H} {hsa : T.IsSelfAdjoint} {E : BorelPVM H}
    (hE : RepresentsBW T hsa E) {m : ℝ} {Ω : H} :
    GappedVacuum E m Ω ↔
      0 < m ∧ (∀ r : ℝ, (r : ℂ) ∈ T.spectrum → r = 0 ∨ m ≤ r) ∧ ‖Ω‖ = 1 ∧
        (∃ h : Ω ∈ T.domain, T.toFun ⟨Ω, h⟩ = 0) ∧
        ∀ v : T.domain, T.toFun v = 0 → ∃ c : ℂ, (v : H) = c • Ω := by
  constructor
  · intro h
    exact ⟨h.mass_pos, (support_iff hE h.mass_pos).mp h.support, h.unit,
      (zero_eq_iff hE h.unit).mp h.zero_eq⟩
  · rintro ⟨hm, hs, hΩ, hk⟩
    exact ⟨hm, (support_iff hE hm).mpr hs, hΩ, (zero_eq_iff hE hΩ).mpr hk⟩

/-- The group in the statement below is `e^{itT}`: its generator is `T` (the repo's Stone theorem at
Borel grade, with `expOp` as the group). -/
theorem group_generator_eq (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (S : SpectralMeasureB T hsa) : (BorelPVM.unitaryGroup S.pvm).generator = T := by
  rw [BorelPVM.unitaryGroup_generator]
  exact (BorelPVM.eq_unbOperatorB_of_representsBW T hsa S.pvm S.represents).symm

/-- **Fredenhagen's theorem in his own wording.** `T` self-adjoint, real spectrum in `{0} ∪ [m, ∞)`,
`m > 0`, `Ω` the unique normalized eigenvector with eigenvalue `0`, `A` and `B` bounded, and
`[e^{itT} A e^{-itT}, B] = 0` for `|t| ≤ τ`, `τ > 0`. -/
theorem fredenhagen_1985_verbatim (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (S : SpectralMeasureB T hsa) {m τ : ℝ} (hm : 0 < m) (hτ : 0 < τ)
    (hspec : ∀ r : ℝ, (r : ℂ) ∈ T.spectrum → r = 0 ∨ m ≤ r)
    (Ω : H) (hΩ : ‖Ω‖ = 1) (hker : ∃ h : Ω ∈ T.domain, T.toFun ⟨Ω, h⟩ = 0)
    (huniq : ∀ v : T.domain, T.toFun v = 0 → ∃ c : ℂ, (v : H) = c • Ω)
    (A B : H →L[ℂ] H)
    (hcomm : ∀ t : ℝ, |t| ≤ τ →
      (S.pvm.expOp t).comp (A.comp (S.pvm.expOp (-t))) * B =
        B * (S.pvm.expOp t).comp (A.comp (S.pvm.expOp (-t)))) :
    ‖inner ℂ Ω (A (B Ω)) - inner ℂ Ω (A Ω) * inner ℂ Ω (B Ω)‖ ≤
      Real.exp (-m * τ) *
        (‖A.adjoint Ω‖ * ‖B Ω‖ * ‖A Ω‖ * ‖B.adjoint Ω‖) ^ (1 / 2 : ℝ) := by
  have h : GappedVacuum S.pvm m Ω :=
    (gappedVacuum_iff S.represents).mpr ⟨hm, hspec, hΩ, hker, huniq⟩
  exact fredenhagen_1985 S.pvm hm hτ h.support Ω hΩ h.zero_eq A B hcomm

#print axioms mem_ker_iff
#print axioms support_iff
#print axioms zero_eq_iff
#print axioms gappedVacuum_iff
#print axioms group_generator_eq
#print axioms fredenhagen_1985_verbatim

end PhysProof.FredenhagenOperator
