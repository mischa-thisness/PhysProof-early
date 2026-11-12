import PhysProof.Physics.QFT.HKClustering.Fredenhagen
import PhysProof.Physics.QFT.HKClustering.FredenhagenOperator
import PhysProof.Physics.QFT.FreeField.FreeScalarLocalityBoundaryMatching

/-!
# Fredenhagen's theorem on a `WightmanTheory`

`qft.hasMassGap Δ` is a statement about the spectral measure of `P₀`. `translations_generated` defines
`P₀` as the Stone generator of `t ↦ U(t e₀, 1)`, with the repo's generator convention
`A x = lim (U t x - x) / (i t)`. So `U(t e₀, 1) = e^{i t P₀}` with no `2π`
(`time_eq_expOp`), and the rate in the theorem is exactly `Δ`.

The nondegeneracy clause is a hypothesis. `WightmanTheory.vacuum_unique` speaks only of vectors fixed
by the whole cover. The sibling file `WightmanNondegeneracy.lean` shows what can be derived.
-/

noncomputable section
open Set Filter MeasureTheory
open scoped Topology

namespace PhysProof.WightmanTie
open Fredenhagen FredenhagenOperator FreeScalarLocalityBoundaryMatching BoundedTransformLift

variable {FI : Type*} [Fintype FI] [DecidableEq FI]
  {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- A Wightman theory has a unit vector, so its Hilbert space is nontrivial. -/
theorem nontrivial_of (qft : WightmanTheory FI H) : Nontrivial H := by
  refine ⟨⟨qft.vacuum, 0, ?_⟩⟩
  intro h
  have hn := qft.vacuum_norm
  rw [h, norm_zero] at hn
  exact zero_ne_one hn

/-- **The translation in direction `μ` is the spectral group of any PVM representing `P_μ`.** -/
theorem coordinate_eq_expOp (qft : WightmanTheory FI H) (μ : Fin 4) (E : BorelPVM H)
    (hE : RepresentsBW (qft.energyMomentumOp μ) (qft.momentum_selfAdjoint μ) E) (t : ℝ) :
    qft.poincareRep ((Pi.single μ t : MinkowskiSpace), (1 : SL2C)) = E.expOp t := by
  obtain ⟨G, hG, hGP, hPG⟩ := qft.translations_generated μ
  have hEq : G.generator = qft.energyMomentumOp μ :=
    UnboundedOperator.ext (Set.Subset.antisymm hPG hGP)
  have hS : (BorelPVM.unitaryGroup E).generator = qft.energyMomentumOp μ :=
    group_generator_eq (qft.energyMomentumOp μ) (qft.momentum_selfAdjoint μ) ⟨E, hE⟩
  have hG' : G = BorelPVM.unitaryGroup E :=
    StronglyContUnitaryGroup.eq_of_generator_eq _ _ (hEq.trans hS.symm)
  rw [← hG t, hG']
  rfl

/-- **Normalisation: `U(t e₀, 1) = e^{i t P₀}`, with no factor of `2π`.** The right side is
`∫ e^{i t λ} dE(λ)` for the spectral measure on which `qft.hasMassGap` is defined. -/
theorem time_eq_expOp (qft : WightmanTheory FI H) (t : ℝ) :
    qft.poincareRep (timeElement t) = qft.spectralMeasureH.pvm.expOp t :=
  coordinate_eq_expOp qft 0 _ qft.spectralMeasureH.represents t

/-- The group law of the representation, on inverses. -/
theorem rep_mul_inv (qft : WightmanTheory FI H) (g : PoincareCover) :
    qft.poincareRep g * qft.poincareRep g⁻¹ = 1 := by
  rw [← qft.poincareRep_mul, mul_inv_cancel, qft.poincareRep_one]

theorem rep_inv_mul (qft : WightmanTheory FI H) (g : PoincareCover) :
    qft.poincareRep g⁻¹ * qft.poincareRep g = 1 := by
  rw [← qft.poincareRep_mul, inv_mul_cancel, qft.poincareRep_one]

theorem rep_apply_inv (qft : WightmanTheory FI H) (g : PoincareCover) (x : H) :
    qft.poincareRep g (qft.poincareRep g⁻¹ x) = x := by
  have h := congrArg (fun T : H →L[ℂ] H => T x) (rep_mul_inv qft g)
  simpa using h

theorem rep_inv_apply (qft : WightmanTheory FI H) (g : PoincareCover) (x : H) :
    qft.poincareRep g⁻¹ (qft.poincareRep g x) = x := by
  have h := congrArg (fun T : H →L[ℂ] H => T x) (rep_inv_mul qft g)
  simpa using h

/-- `timeElement` negates in the cover. -/
theorem timeElement_inv' (t : ℝ) : (timeElement t)⁻¹ = timeElement (-t) := by
  apply Prod.ext
  · change -lorentzAction (sl2c_to_lorentz (1 : SL2C)⁻¹) (Pi.single 0 t : MinkowskiSpace) =
      (Pi.single 0 (-t) : MinkowskiSpace)
    simp only [inv_one, map_one, lorentzAction, RestrictedLorentzGroup.one_val, Matrix.one_mulVec]
    ext i
    by_cases hi : i = 0 <;> simp [hi]
  · change (1 : SL2C)⁻¹ = 1
    simp

/-- The energy spectrum of a Wightman theory lies below no negative number. -/
theorem neg_energy_zero (qft : WightmanTheory FI H) :
    qft.spectralMeasureH.pvm.proj (Iio 0) measurableSet_Iio = OrthogonalProjection.zero :=
  haveI := nontrivial_of qft
  WightmanTheory.spectralMeasureH_vanishes_below_zero qft

/-! ## The nondegeneracy hypothesis, in three equivalent forms -/

/-- **The zero spectral subspace of `P₀` is contained in the line of the vacuum.**
Primary form of the hypothesis that `WightmanTheory` does not state. -/
def ZeroEnergyNondegenerate (qft : WightmanTheory FI H) : Prop :=
  ∀ ψ : H, (qft.spectralMeasureH.pvm.proj {0} (measurableSet_singleton 0)).toClm ψ = ψ →
    ∃ c : ℂ, ψ = c • qft.vacuum

/-- Uniqueness under time translation alone: the form closest to `vacuum_unique`. -/
def TimeUniqueVacuum (qft : WightmanTheory FI H) : Prop :=
  ∀ ψ : H, (∀ t : ℝ, qft.poincareRep (timeElement t) ψ = ψ) → ∃ c : ℂ, ψ = c • qft.vacuum

/-- A vector fixed by the group is a zero vector of the generator, in any PVM form. -/
theorem proj_zero_of_expOp_fixed (E : BorelPVM H) (ψ : H) (h : ∀ t : ℝ, E.expOp t ψ = ψ) :
    (E.proj {0} (measurableSet_singleton 0)).toClm ψ = ψ := by
  -- `E.unitaryGroup` fixes `ψ`, so `ψ` is in the generator's domain with value `0`.
  have hsa := BorelPVM.unbOperatorB_isSelfAdjoint E idℂ idℂ_measurable
    BorelPVM.idℂ_real
  have hgen := BorelPVM.unitaryGroup_generator E
  have hrep : RepresentsBW (BorelPVM.unitaryGroup E).generator (by rw [hgen]; exact hsa) E :=
    BorelPVM.representsBW_of_eq_unbOperatorB _ _ E hgen
  have hker := (mem_ker_iff hrep ψ).mp
  apply hker
  have hdom : ψ ∈ (BorelPVM.unitaryGroup E).generator.domain := by
    refine ⟨0, ?_⟩
    have : (fun t : ℝ => ((t : ℂ) * Complex.I)⁻¹ • (((BorelPVM.unitaryGroup E).U t).toClm ψ - ψ)) =
        fun _ => 0 := by
      funext t
      change ((t : ℂ) * Complex.I)⁻¹ • (E.expOp t ψ - ψ) = 0
      rw [h t, sub_self, smul_zero]
    rw [this]
    exact tendsto_const_nhds
  refine ⟨hdom, ?_⟩
  have hspec := hdom.choose_spec
  have h0 : Tendsto (fun t : ℝ =>
      ((t : ℂ) * Complex.I)⁻¹ • (((BorelPVM.unitaryGroup E).U t).toClm ψ - ψ))
      (𝓝[{(0 : ℝ)}ᶜ] 0) (𝓝 0) := by
    have : (fun t : ℝ => ((t : ℂ) * Complex.I)⁻¹ • (((BorelPVM.unitaryGroup E).U t).toClm ψ - ψ)) =
        fun _ => 0 := by
      funext t
      change ((t : ℂ) * Complex.I)⁻¹ • (E.expOp t ψ - ψ) = 0
      rw [h t, sub_self, smul_zero]
    rw [this]
    exact tendsto_const_nhds
  exact tendsto_nhds_unique hspec h0

/-- A vector in the zero spectral subspace is fixed by the group. -/
theorem expOp_fixed_of_proj_zero (E : BorelPVM H) (ψ : H)
    (h : (E.proj {0} (measurableSet_singleton 0)).toClm ψ = ψ) (t : ℝ) : E.expOp t ψ = ψ := by
  let s : Set ℝ := {0}
  have hs : MeasurableSet s := measurableSet_singleton 0
  have hm' : Measurable (fun x => s.indicator (fun _ => (1 : ℂ)) x * expFun t x) :=
    (BorelPVM.indicatorB_one_measurable hs).mul (expFun_measurable t)
  have heq : (fun x => s.indicator (fun _ => (1 : ℂ)) x * expFun t x) =
      fun x => s.indicator (fun _ => (1 : ℂ)) x := by
    funext x
    by_cases hx : x ∈ s
    · have hx0 : x = 0 := hx
      simp [hx0, expFun]
    · simp [indicator_of_notMem hx]
  have hb : ∀ x, ‖s.indicator (fun _ => (1 : ℂ)) x * expFun t x‖ ≤ 1 := by
    intro x
    rw [congrFun heq x]
    exact BorelPVM.indicatorB_one_bdd s x
  have hc := BorelPVM.offDiagOpB_proj_right_of E (expFun t) (expFun_measurable t)
    (fun x => (BorelPVM.expFun_norm t x).le) hs hm' hb
  rw [BorelPVM.offDiagOpB_congr E heq hm' hb (BorelPVM.indicatorB_one_measurable hs)
    (BorelPVM.indicatorB_one_bdd s), BorelPVM.offDiagOpB_indicator E hs] at hc
  have ha := congrArg (fun T : H →L[ℂ] H => T ψ) hc
  simp only [ContinuousLinearMap.comp_apply] at ha
  rw [show (E.proj s hs).toClm ψ = ψ from h] at ha
  exact ha

/-- Zero spectral vector of `P₀` iff fixed by every time translation. -/
theorem mem_zero_iff_time_fixed (qft : WightmanTheory FI H) (ψ : H) :
    (qft.spectralMeasureH.pvm.proj {0} (measurableSet_singleton 0)).toClm ψ = ψ ↔
      ∀ t : ℝ, qft.poincareRep (timeElement t) ψ = ψ := by
  constructor
  · intro h t
    rw [time_eq_expOp]
    exact expOp_fixed_of_proj_zero _ ψ h t
  · intro h
    apply proj_zero_of_expOp_fixed
    intro t
    rw [← time_eq_expOp]
    exact h t

/-- The vacuum lies in the zero spectral subspace: this much *is* derivable. -/
theorem vacuum_mem_zero (qft : WightmanTheory FI H) :
    (qft.spectralMeasureH.pvm.proj {0} (measurableSet_singleton 0)).toClm qft.vacuum = qft.vacuum :=
  (mem_zero_iff_time_fixed qft _).mpr fun _ => qft.vacuum_invariant _

theorem zeroEnergyNondegenerate_iff_timeUnique (qft : WightmanTheory FI H) :
    ZeroEnergyNondegenerate qft ↔ TimeUniqueVacuum qft := by
  constructor
  · intro h ψ hψ
    exact h ψ ((mem_zero_iff_time_fixed qft ψ).mpr hψ)
  · intro h ψ hψ
    exact h ψ ((mem_zero_iff_time_fixed qft ψ).mp hψ)

theorem inner_vacuum_self (qft : WightmanTheory FI H) : inner ℂ qft.vacuum qft.vacuum = (1 : ℂ) := by
  rw [inner_self_eq_norm_sq_to_K, qft.vacuum_norm]
  simp

/-- The rank-one form, which is the shape the abstract theorem consumes. -/
theorem zeroEnergyNondegenerate_iff_rankOne (qft : WightmanTheory FI H) :
    ZeroEnergyNondegenerate qft ↔
      (qft.spectralMeasureH.pvm.proj {0} (measurableSet_singleton 0)).toClm =
        InnerProductSpace.rankOne ℂ qft.vacuum qft.vacuum := by
  constructor
  · intro h
    apply ContinuousLinearMap.ext
    intro v
    let P := qft.spectralMeasureH.pvm.proj {0} (measurableSet_singleton 0)
    have hPP : P.toClm (P.toClm v) = P.toClm v := P.apply_apply v
    obtain ⟨c, hc⟩ := h _ hPP
    have hfix : P.toClm qft.vacuum = qft.vacuum := vacuum_mem_zero qft
    have h1 : inner ℂ qft.vacuum (P.toClm v) = c := by
      rw [hc, inner_smul_right, inner_vacuum_self, mul_one]
    have h2 : inner ℂ qft.vacuum (P.toClm v) = inner ℂ (P.toClm qft.vacuum) v :=
      (P.self_adjoint qft.vacuum v).symm
    rw [hfix] at h2
    change P.toClm v = _
    rw [hc, ← h1, h2]
    rfl
  · intro h ψ hψ
    refine ⟨inner ℂ qft.vacuum ψ, ?_⟩
    rw [h] at hψ
    exact hψ.symm

/-- The kernel form: `P₀ v = 0` forces `v ∈ ℂ Ω`, Fredenhagen's wording. -/
theorem zeroEnergyNondegenerate_iff_kernel (qft : WightmanTheory FI H) :
    ZeroEnergyNondegenerate qft ↔
      ∀ v : (qft.energyMomentumOp 0).domain, (qft.energyMomentumOp 0).toFun v = 0 →
        ∃ c : ℂ, (v : H) = c • qft.vacuum := by
  have hrep := qft.spectralMeasureH.represents
  constructor
  · intro h v hv
    exact h _ ((mem_ker_iff hrep (v : H)).mp ⟨v.2, by simpa using hv⟩)
  · intro h ψ hψ
    obtain ⟨hd, h0⟩ := (mem_ker_iff hrep ψ).mpr hψ
    exact h ⟨ψ, hd⟩ h0

/-! ## `qft.hasMassGap` plus nondegeneracy is the abstract hypothesis -/

/-- **The spectral hypotheses of Fredenhagen's theorem on a Wightman theory, at `m = Δ`.** -/
theorem gappedVacuum_of_hasMassGap (qft : WightmanTheory FI H) {Δ : ℝ} (hgap : qft.hasMassGap Δ)
    (hnd : ZeroEnergyNondegenerate qft) :
    GappedVacuum qft.spectralMeasureH.pvm Δ qft.vacuum := by
  obtain ⟨hΔ, hband, -⟩ := hgap
  let E := qft.spectralMeasureH.pvm
  refine ⟨hΔ, ?_, qft.vacuum_norm, (zeroEnergyNondegenerate_iff_rankOne qft).mp hnd⟩
  have hneg := neg_energy_zero qft
  have hmid := hband (Ioo 0 Δ) measurableSet_Ioo Subset.rfl
  have hset : ({0} ∪ Ici Δ : Set ℝ)ᶜ = Iio 0 ∪ Ioo 0 Δ := by
    ext x
    simp only [mem_compl_iff, mem_union, mem_singleton_iff, mem_Ici, mem_Iio, mem_Ioo, not_or,
      not_le]
    constructor
    · rintro ⟨h0, hx⟩
      rcases lt_or_gt_of_ne h0 with h | h
      · exact Or.inl h
      · exact Or.inr ⟨h, hx⟩
    · rintro (h | ⟨h, hx⟩)
      · exact ⟨h.ne, h.trans hΔ⟩
      · exact ⟨h.ne', hx⟩
  apply OrthogonalProjection.ext_toClm
  apply ContinuousLinearMap.ext
  intro Ψ
  have hd : Disjoint (Iio 0 : Set ℝ) (Ioo 0 Δ) := by
    rw [Set.disjoint_left]
    intro x hx hy
    exact absurd hy.1 (not_lt_of_gt hx)
  have hmS : MeasurableSet ({0} ∪ Ici Δ : Set ℝ)ᶜ := measurableSet_offSpectrum Δ
  have hcong : (E.proj ({0} ∪ Ici Δ : Set ℝ)ᶜ hmS).toClm Ψ =
      (E.proj (Iio 0 ∪ Ioo 0 Δ) (measurableSet_Iio.union measurableSet_Ioo)).toClm Ψ := by
    rw [E.proj_congr hset hmS (measurableSet_Iio.union measurableSet_Ioo)]
  change (E.proj ({0} ∪ Ici Δ : Set ℝ)ᶜ hmS).toClm Ψ = _
  rw [hcong, BorelPVM.proj_pair_add E measurableSet_Iio measurableSet_Ioo hd Ψ, hneg, hmid]
  simp [OrthogonalProjection.zero]

/-- **(a) Fredenhagen's theorem on a Wightman theory, with his exact prefactor and `m = Δ`.**
`A` and `B` are bounded on `H`, with `[U(t e₀) A U(-t e₀), B] = 0` for `|t| ≤ τ`. -/
theorem wightman_fredenhagen (qft : WightmanTheory FI H) {Δ τ : ℝ} (hgap : qft.hasMassGap Δ)
    (hnd : ZeroEnergyNondegenerate qft) (hτ : 0 < τ) (A B : H →L[ℂ] H)
    (hcomm : ∀ t : ℝ, |t| ≤ τ →
      (qft.poincareRep (timeElement t)).comp (A.comp (qft.poincareRep (timeElement (-t)))) * B =
        B * (qft.poincareRep (timeElement t)).comp (A.comp (qft.poincareRep (timeElement (-t))))) :
    ‖inner ℂ qft.vacuum (A (B qft.vacuum)) -
        inner ℂ qft.vacuum (A qft.vacuum) * inner ℂ qft.vacuum (B qft.vacuum)‖ ≤
      Real.exp (-Δ * τ) *
        (‖A.adjoint qft.vacuum‖ * ‖B qft.vacuum‖ * ‖A qft.vacuum‖ *
          ‖B.adjoint qft.vacuum‖) ^ (1 / 2 : ℝ) := by
  have hg := gappedVacuum_of_hasMassGap qft hgap hnd
  refine fredenhagen_1985 _ hg.mass_pos hτ hg.support qft.vacuum qft.vacuum_norm hg.zero_eq A B ?_
  intro t ht
  rw [← time_eq_expOp, ← time_eq_expOp]
  exact hcomm t ht

/-- The open-interval form with the commutation written in the theorem's own predicate. -/
theorem commutesOnCollar_of_rep (qft : WightmanTheory FI H) {r : ℝ} {A B : H →L[ℂ] H}
    (hcomm : ∀ t : ℝ, |t| < r →
      Commute ((qft.poincareRep (timeElement t)).comp (A.comp (qft.poincareRep (timeElement (-t))))) B) :
    CommutesOnCollar qft.spectralMeasureH.pvm r A B := by
  intro t ht
  rw [← time_eq_expOp, ← time_eq_expOp]
  exact hcomm t ht

#print axioms coordinate_eq_expOp
#print axioms time_eq_expOp
#print axioms mem_zero_iff_time_fixed
#print axioms vacuum_mem_zero
#print axioms zeroEnergyNondegenerate_iff_timeUnique
#print axioms zeroEnergyNondegenerate_iff_rankOne
#print axioms zeroEnergyNondegenerate_iff_kernel
#print axioms gappedVacuum_of_hasMassGap
#print axioms wightman_fredenhagen

end PhysProof.WightmanTie
