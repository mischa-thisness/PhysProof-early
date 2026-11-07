import WightmanFreeRealization

/-!
# What `vacuum_unique` gives, and exactly what is missing

Read-only review file, not part of the build.

`WightmanTheory.vacuum_unique` speaks of vectors fixed by the whole cover. Three results here:

* Zero energy forces zero momentum (`translationFixed_iff_zero_energy`), by the spectral condition. So
  the zero spectral subspace of `P₀` is exactly the translation-fixed subspace. `U` maps it to itself.
* `zeroEnergyNondegenerate_iff_lorentzTrivial`: the missing hypothesis is equivalent, given the other
  fields, to `SL(2,ℂ)` acting trivially on that subspace.
* `fredenhagenBoundAt_iff`: given a gap, Fredenhagen's conclusion for `qft` is *equivalent* to the
  hypothesis. So it cannot be dropped from `wightman_fredenhagen`.

`ZeroMomentumTheory.lean` builds a theory with a gap in which the hypothesis fails.
-/

noncomputable section
open Set Filter MeasureTheory
open scoped Topology

namespace PhysProof.WightmanTie
open Fredenhagen FredenhagenOperator FreeScalarLocalityBoundaryMatching Commutation

universe u

variable {FI : Type*} [Fintype FI] [DecidableEq FI]
  {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-! ## Zero energy forces zero momentum -/

/-- The energy measure is the 0-marginal of the joint measure, by uniqueness. -/
theorem pvm_eq_marginal (qft : WightmanTheory FI H) :
    qft.spectralMeasureH.pvm = qft.jointSpectralMeasure.pvm.marginalPVMB 0 := by
  have : Nontrivial H := nontrivial_of qft
  have h := spectralMeasureB_subsingleton qft.spectralMeasureH
    ⟨qft.jointSpectralMeasure.pvm.marginalPVMB 0, qft.jointSpectralMeasure.represents 0⟩
  exact congrArg SpectralMeasureB.pvm h

/-- The cone meets `p₀ = 0` only at the origin, coordinate by coordinate. -/
theorem coord_zero_of_cone {p : Fin 4 → ℝ} (h0 : p 0 = 0) (hc : p ∈ forwardLightCone) (μ : Fin 4) :
    p μ = 0 := by
  have hl := hc.2
  rw [lorentzInner_apply, h0] at hl
  have h1 : p 1 = 0 := by nlinarith [sq_nonneg (p 1), sq_nonneg (p 2), sq_nonneg (p 3)]
  have h2 : p 2 = 0 := by nlinarith [sq_nonneg (p 1), sq_nonneg (p 2), sq_nonneg (p 3)]
  have h3 : p 3 = 0 := by nlinarith [sq_nonneg (p 1), sq_nonneg (p 2), sq_nonneg (p 3)]
  fin_cases μ
  · exact h0
  · exact h1
  · exact h2
  · exact h3

/-- **A zero-energy vector has zero momentum in every direction.** -/
theorem zero_momentum_of_zero_energy (qft : WightmanTheory FI H) (ψ : H)
    (h : (qft.spectralMeasureH.pvm.proj {0} (measurableSet_singleton 0)).toClm ψ = ψ) (μ : Fin 4) :
    ((qft.jointSpectralMeasure.pvm.marginalPVMB μ).proj {0} (measurableSet_singleton 0)).toClm ψ = ψ := by
  rw [pvm_eq_marginal] at h
  let J := qft.jointSpectralMeasure.pvm
  let S₀ : Set (Fin 4 → ℝ) := (fun p => p 0) ⁻¹' {0}
  let Sμ : Set (Fin 4 → ℝ) := (fun p => p μ) ⁻¹' {0}
  have hS₀ : MeasurableSet S₀ := (measurable_pi_apply 0) (measurableSet_singleton 0)
  have hSμ : MeasurableSet Sμ := (measurable_pi_apply μ) (measurableSet_singleton 0)
  have h' : (J.proj S₀ hS₀).toClm ψ = ψ := h
  change (J.proj Sμ hSμ).toClm ψ = ψ
  have hbad : J.proj (S₀ ∩ Sμᶜ) (hS₀.inter hSμ.compl) = OrthogonalProjection.zero := by
    apply qft.spectralCondition
    rintro p ⟨hp0, hpμ⟩ hcone
    exact hpμ (coord_zero_of_cone hp0 hcone μ)
  have hsplit : S₀ = (S₀ ∩ Sμ) ∪ (S₀ ∩ Sμᶜ) := by
    rw [← Set.inter_union_distrib_left, Set.union_compl_self, Set.inter_univ]
  have hd : Disjoint (S₀ ∩ Sμ) (S₀ ∩ Sμᶜ) := by
    rw [Set.disjoint_left]
    rintro x ⟨_, hx⟩ ⟨_, hy⟩
    exact hy hx
  have hadd := J.proj_pair_add (hS₀.inter hSμ) (hS₀.inter hSμ.compl) hd ψ
  rw [hbad, ← J.proj_congr hsplit hS₀ _] at hadd
  simp only [OrthogonalProjection.zero, zero_apply, add_zero] at hadd
  have hinter := J.proj_inter Sμ S₀ hSμ hS₀
  have hcomm : J.proj (Sμ ∩ S₀) (hSμ.inter hS₀) = J.proj (S₀ ∩ Sμ) (hS₀.inter hSμ) :=
    J.proj_congr (Set.inter_comm _ _) _ _
  rw [hcomm] at hinter
  have hval := congrArg (fun T : H →L[ℂ] H => T ψ) hinter
  simp only [ContinuousLinearMap.comp_apply] at hval
  rw [h'] at hadd hval
  rw [← hval, ← hadd]

/-- Coordinate translations fix a zero-energy vector. -/
theorem coordinate_fixed_of_zero_energy (qft : WightmanTheory FI H) (ψ : H)
    (h : (qft.spectralMeasureH.pvm.proj {0} (measurableSet_singleton 0)).toClm ψ = ψ)
    (μ : Fin 4) (t : ℝ) :
    qft.poincareRep ((Pi.single μ t : MinkowskiSpace), (1 : SL2C)) ψ = ψ := by
  rw [coordinate_eq_expOp qft μ _ (qft.jointSpectralMeasure.represents μ)]
  exact expOp_fixed_of_proj_zero _ ψ (zero_momentum_of_zero_energy qft ψ h μ) t

/-- A pure translation in the cover. -/
def tr (a : MinkowskiSpace) : PoincareCover := (a, (1 : SL2C))

/-- A pure Lorentz element in the cover. -/
def lo (A : SL2C) : PoincareCover := ((0 : MinkowskiSpace), A)

theorem tr_mul_tr (x y : MinkowskiSpace) : tr x * tr y = tr (x + y) := by
  apply Prod.ext
  · change x + lorentzAction (sl2c_to_lorentz (1 : SL2C)) y = x + y
    simp [lorentzAction, RestrictedLorentzGroup.one_val]
  · exact mul_one (1 : SL2C)

theorem tr_mul_lo (a : MinkowskiSpace) (A : SL2C) : tr a * lo A = (a, A) := by
  apply Prod.ext
  · change a + lorentzAction (sl2c_to_lorentz (1 : SL2C)) 0 = a
    simp [lorentzAction]
  · exact one_mul A

/-- A pure translation factors through coordinates. -/
theorem translation_factor (a : MinkowskiSpace) :
    tr a = tr (Pi.single 0 (a 0)) * (tr (Pi.single 1 (a 1)) * (tr (Pi.single 2 (a 2)) *
      tr (Pi.single 3 (a 3)))) := by
  rw [tr_mul_tr, tr_mul_tr, tr_mul_tr]
  congr 1
  ext i
  fin_cases i <;> simp

theorem rep_mul_apply (qft : WightmanTheory FI H) (u v : PoincareCover) (x : H) :
    qft.poincareRep (u * v) x = qft.poincareRep u (qft.poincareRep v x) := by
  rw [qft.poincareRep_mul]; rfl

/-- Translations of a vector under the group law. -/
def TranslationFixed (qft : WightmanTheory FI H) (ψ : H) : Prop :=
  ∀ a : MinkowskiSpace, qft.poincareRep (tr a) ψ = ψ

/-- **The zero spectral subspace of `P₀` is exactly the translation-fixed subspace.** -/
theorem translationFixed_iff_zero_energy (qft : WightmanTheory FI H) (ψ : H) :
    TranslationFixed qft ψ ↔
      (qft.spectralMeasureH.pvm.proj {0} (measurableSet_singleton 0)).toClm ψ = ψ := by
  constructor
  · intro h
    exact (mem_zero_iff_time_fixed qft ψ).mpr fun t => h _
  · intro h a
    have hc : ∀ (μ : Fin 4) (t : ℝ), qft.poincareRep (tr (Pi.single μ t)) ψ = ψ :=
      fun μ t => coordinate_fixed_of_zero_energy qft ψ h μ t
    rw [translation_factor a, rep_mul_apply, rep_mul_apply, rep_mul_apply, hc, hc, hc, hc]

/-- **`U(g)` preserves the zero-energy subspace.** The fixed space of a normal subgroup. -/
theorem translationFixed_map (qft : WightmanTheory FI H) {ψ : H} (h : TranslationFixed qft ψ)
    (g : PoincareCover) : TranslationFixed qft (qft.poincareRep g ψ) := by
  intro a
  have hconj : tr a * g = g * tr (lorentzAction (sl2c_to_lorentz g.2⁻¹) a) := by
    obtain ⟨b, A⟩ := g
    apply Prod.ext
    · change a + lorentzAction (sl2c_to_lorentz (1 : SL2C)) b =
        b + lorentzAction (sl2c_to_lorentz A) (lorentzAction (sl2c_to_lorentz A⁻¹) a)
      simp only [lorentzAction, map_one, RestrictedLorentzGroup.one_val, Matrix.one_mulVec,
        Matrix.mulVec_mulVec, ← RestrictedLorentzGroup.mul_val, ← map_mul, mul_inv_cancel]
      abel
    · change (1 : SL2C) * A = A * 1
      simp
  rw [← rep_mul_apply, hconj, rep_mul_apply, h]

/-! ## The exact shape of the gap -/

/-- `SL(2,ℂ)` acts trivially on the translation-fixed vectors. -/
def LorentzTrivialOnZeroEnergy (qft : WightmanTheory FI H) : Prop :=
  ∀ ψ : H, TranslationFixed qft ψ → ∀ A : SL2C, qft.poincareRep (lo A) ψ = ψ

/-- **Given the other fields, the missing hypothesis is exactly triviality of the `SL(2,ℂ)` action on
the zero-energy subspace.** `vacuum_unique` says only that this action has no invariant vector besides
the vacuum line. -/
theorem zeroEnergyNondegenerate_iff_lorentzTrivial (qft : WightmanTheory FI H) :
    ZeroEnergyNondegenerate qft ↔ LorentzTrivialOnZeroEnergy qft := by
  constructor
  · intro h ψ hψ A
    obtain ⟨c, rfl⟩ := h ψ ((translationFixed_iff_zero_energy qft _).mp hψ)
    rw [map_smul, qft.vacuum_invariant]
  · intro h ψ hψ
    have hfix := (translationFixed_iff_zero_energy qft ψ).mpr hψ
    apply qft.vacuum_unique
    intro g
    obtain ⟨a, A⟩ := g
    rw [← tr_mul_lo, rep_mul_apply, h ψ hfix A, hfix]

/-- Uniqueness under all translations: the form a repaired `vacuum_unique` would take. -/
def TranslationUniqueVacuum (qft : WightmanTheory FI H) : Prop :=
  ∀ ψ : H, TranslationFixed qft ψ → ∃ c : ℂ, ψ = c • qft.vacuum

theorem translationUnique_iff_nondegenerate (qft : WightmanTheory FI H) :
    TranslationUniqueVacuum qft ↔ ZeroEnergyNondegenerate qft :=
  ⟨fun h ψ hψ => h ψ ((translationFixed_iff_zero_energy qft ψ).mpr hψ),
    fun h ψ hψ => h ψ ((translationFixed_iff_zero_energy qft ψ).mp hψ)⟩

/-- The actual free theory satisfies the repaired form, so that repair loses no instance in the repo. -/
theorem free_translationUnique (m : ℝ) (hm : 0 < m) : TranslationUniqueVacuum (freeWightman m hm) :=
  (translationUnique_iff_nondegenerate _).mpr (freeWightman_nondegenerate m hm)

/-- Negated control for `TranslationFixed`: in a gapped theory some vector is moved. -/
theorem exists_not_translationFixed (qft : WightmanTheory FI H) {Δ : ℝ} (hgap : qft.hasMassGap Δ) :
    ∃ ψ : H, ¬ TranslationFixed qft ψ := by
  obtain ⟨hΔ, -, hne⟩ := hgap
  let E := qft.spectralMeasureH.pvm
  by_contra hall
  push Not at hall
  apply hne
  apply OrthogonalProjection.ext_toClm
  apply ContinuousLinearMap.ext
  intro v
  let w := (E.proj (Ici Δ) measurableSet_Ici).toClm v
  have hfix : (E.proj {0} (measurableSet_singleton 0)).toClm w = w :=
    (translationFixed_iff_zero_energy qft w).mp (hall w)
  have hd : ({0} : Set ℝ) ∩ Ici Δ = ∅ := by
    ext x
    simp only [mem_inter_iff, mem_singleton_iff, mem_Ici, mem_empty_iff_false, iff_false, not_and]
    intro h0 hx
    rw [h0] at hx
    exact absurd hx (not_le.mpr hΔ)
  have hi := E.proj_inter {0} (Ici Δ) (measurableSet_singleton 0) measurableSet_Ici
  have hempty : E.proj ({0} ∩ Ici Δ) ((measurableSet_singleton 0).inter measurableSet_Ici) =
      OrthogonalProjection.zero :=
    (E.proj_congr hd _ MeasurableSet.empty).trans E.proj_empty
  rw [hempty] at hi
  have hval := congrArg (fun T : H →L[ℂ] H => T v) hi
  simp only [ContinuousLinearMap.comp_apply] at hval
  have : w = 0 := hfix.symm.trans hval.symm
  exact this

/-! ## The hypothesis is necessary: Fredenhagen's conclusion implies it -/

/-- A violation of the hypothesis gives a unit zero-energy vector orthogonal to the vacuum. -/
theorem exists_witness_of_degenerate (qft : WightmanTheory FI H)
    (h : ¬ ZeroEnergyNondegenerate qft) :
    ∃ v : H, ‖v‖ = 1 ∧ inner ℂ qft.vacuum v = (0 : ℂ) ∧
      ∀ t : ℝ, qft.poincareRep (timeElement t) v = v := by
  unfold ZeroEnergyNondegenerate at h
  push Not at h
  obtain ⟨ψ, hψ, hne⟩ := h
  have hfix := (mem_zero_iff_time_fixed qft ψ).mp hψ
  set w : H := ψ - inner ℂ qft.vacuum ψ • qft.vacuum with hw
  have hwne : w ≠ 0 := fun h0 => hne (inner ℂ qft.vacuum ψ) (sub_eq_zero.mp h0)
  have hnorm : ‖w‖ ≠ 0 := norm_ne_zero_iff.mpr hwne
  have hwfix : ∀ t : ℝ, qft.poincareRep (timeElement t) w = w := by
    intro t
    rw [hw, map_sub, map_smul, hfix t, qft.vacuum_invariant]
  have horth : inner ℂ qft.vacuum w = (0 : ℂ) := by
    rw [hw, inner_sub_right, inner_smul_right, inner_vacuum_self, mul_one, sub_self]
  refine ⟨((‖w‖ : ℂ))⁻¹ • w, ?_, ?_, ?_⟩
  · rw [norm_smul, norm_inv, Complex.norm_real, norm_norm, inv_mul_cancel₀ hnorm]
  · rw [inner_smul_right, horth, mul_zero]
  · intro t
    rw [map_smul, hwfix t]

/-- The self-adjoint swap of the vacuum with a vector. -/
def swapOp (Ω v : H) : H →L[ℂ] H := InnerProductSpace.rankOne ℂ v Ω + InnerProductSpace.rankOne ℂ Ω v

omit [CompleteSpace H] in
theorem swapOp_apply (Ω v x : H) : swapOp Ω v x = inner ℂ Ω x • v + inner ℂ v x • Ω := rfl

theorem swapOp_adjoint_apply (Ω v x : H) : (swapOp Ω v).adjoint x = swapOp Ω v x := by
  apply ext_inner_right ℂ
  intro y
  rw [ContinuousLinearMap.adjoint_inner_left, swapOp_apply, swapOp_apply, inner_add_right,
    inner_add_left, inner_smul_right, inner_smul_right, inner_smul_left, inner_smul_left,
    inner_conj_symm, inner_conj_symm]
  ring

/-- The swap is unchanged by a unitary fixing both vectors. -/
theorem swapOp_conj (qft : WightmanTheory FI H) {v : H} (t : ℝ)
    (hv : ∀ t : ℝ, qft.poincareRep (timeElement t) v = v) :
    (qft.poincareRep (timeElement t)).comp
      ((swapOp qft.vacuum v).comp (qft.poincareRep (timeElement (-t)))) = swapOp qft.vacuum v := by
  apply ContinuousLinearMap.ext
  intro x
  simp only [ContinuousLinearMap.comp_apply, swapOp_apply, map_add, map_smul]
  have h1 : ∀ w : H, qft.poincareRep (timeElement t) w = w →
      inner ℂ w (qft.poincareRep (timeElement (-t)) x) = inner ℂ w x := by
    intro w hw
    have hx : qft.poincareRep (timeElement t) (qft.poincareRep (timeElement (-t)) x) = x := by
      rw [← timeElement_inv']
      exact rep_apply_inv qft _ x
    have hu := qft.poincareRep_unitary (timeElement t) w (qft.poincareRep (timeElement (-t)) x)
    rw [hw, hx] at hu
    exact hu.symm
  rw [h1 _ (qft.vacuum_invariant _), h1 v (hv t), hv t, qft.vacuum_invariant]

/-- **Given a gap, Fredenhagen's conclusion at the gap is equivalent to nondegeneracy.** -/
theorem fredenhagenBoundAt_iff (qft : WightmanTheory FI H) {Δ : ℝ} (hgap : qft.hasMassGap Δ) :
    FredenhagenBoundAt qft Δ ↔ ZeroEnergyNondegenerate qft := by
  refine ⟨fun hb => ?_, fredenhagenBoundAt_of_hasMassGap qft hgap⟩
  by_contra hnd
  obtain ⟨v, hv1, hv0, hvt⟩ := exists_witness_of_degenerate qft hnd
  have hΩ := qft.vacuum_norm
  have hvac : swapOp qft.vacuum v qft.vacuum = v := by
    rw [swapOp_apply, inner_vacuum_self, one_smul, inner_eq_zero_symm.mp hv0, zero_smul, add_zero]
  have hb1 := hb 1 one_pos (swapOp qft.vacuum v) (swapOp qft.vacuum v) (fun t _ => by
    rw [swapOp_conj qft t hvt])
  have hcov : covariance qft.vacuum (swapOp qft.vacuum v) (swapOp qft.vacuum v) = 1 := by
    change inner ℂ qft.vacuum (swapOp qft.vacuum v (swapOp qft.vacuum v qft.vacuum)) -
      inner ℂ qft.vacuum (swapOp qft.vacuum v qft.vacuum) *
        inner ℂ qft.vacuum (swapOp qft.vacuum v qft.vacuum) = 1
    rw [hvac, hv0, mul_zero, sub_zero, swapOp_apply, inner_add_right, inner_smul_right,
      inner_smul_right, hv0, zero_mul, zero_add, inner_vacuum_self, mul_one,
      inner_self_eq_norm_sq_to_K, hv1]
    norm_num
  rw [hcov, norm_one, swapOp_adjoint_apply, hvac, hv1] at hb1
  norm_num at hb1
  linarith [hgap.1]

/-! ## The bounded-operator net with scalar local algebras -/

/-- Scalars locally, `B(H)` globally. -/
def scalarLocalNet (H : Type u) [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H] :
    LocalAlgebraNet.{0, u} where
  algebra := fun _ => ℂ
  algebraInst := fun _ => inferInstance
  inclusion := fun _ _ _ => StarAlgHom.id ℂ ℂ
  globalAlgebra := H →L[ℂ] H
  globalInst := inferInstance
  embed := fun _ => StarAlgHom.ofId ℂ (H →L[ℂ] H)
  embed_compatible := fun _ _ _ _ => rfl

variable {H' : Type u} [NormedAddCommGroup H'] [InnerProductSpace ℂ H'] [CompleteSpace H']

/-- **Every Wightman theory carries this `HKTheory`**, acting by conjugation with `U`. -/
def scalarLocalHK (qft : WightmanTheory FI H') : HKTheory.{0, u} where
  net := scalarLocalNet H'
  locality := fun _ _ _ (a₁ : ℂ) (a₂ : ℂ) =>
    Algebra.commutes (R := ℂ) (A := H' →L[ℂ] H') a₁ (StarAlgHom.ofId ℂ (H' →L[ℂ] H') a₂)
  poincareAction := fun g =>
    ((Unitary.conjStarAlgAut ℂ (H' →L[ℂ] H') (poincareRepUnitary qft g) :
      (H' →L[ℂ] H') ≃⋆ₐ[ℂ] (H' →L[ℂ] H')) : (H' →L[ℂ] H') →⋆ₐ[ℂ] (H' →L[ℂ] H'))
  action_compatible := fun g O (a : ℂ) => by
    refine ⟨a, ?_⟩
    exact AlgHomClass.commutes ((Unitary.conjStarAlgAut ℂ (H' →L[ℂ] H')
      (poincareRepUnitary qft g) : (H' →L[ℂ] H') ≃⋆ₐ[ℂ] (H' →L[ℂ] H'))) a
  vacuum := vacuumFunctional qft.vacuum
  vacuum_positive := fun (a : H' →L[ℂ] H') => by
    change 0 ≤ (inner ℂ qft.vacuum ((star a * a) qft.vacuum)).re
    rw [ContinuousLinearMap.star_eq_adjoint, mul_apply_eq_comp,
      ContinuousLinearMap.adjoint_inner_right]
    exact inner_self_nonneg (𝕜 := ℂ) (x := a qft.vacuum)
  vacuum_normalized := inner_vacuum_self qft
  vacuum_invariant := fun g a => vacuumFunctional_conj_invariant qft g a
  spectralCondition := fun t a => vacuumFunctional_conj_invariant qft _ a

/-- The identity realizes it, for every Wightman theory. -/
def scalarLocalRealization (qft : WightmanTheory FI H') :
    WightmanRealization (scalarLocalHK qft) qft where
  rep := StarAlgHom.id ℂ (H' →L[ℂ] H')
  state_eq := fun _ => rfl
  covariant := fun g (a : H' →L[ℂ] H') => by
    apply ContinuousLinearMap.ext
    intro Ψ
    change qft.poincareRep g (a (star (qft.poincareRep g) Ψ)) =
      qft.poincareRep g (a (qft.poincareRep g⁻¹ Ψ))
    rw [ContinuousLinearMap.star_eq_adjoint, poincareRep_adjoint_eq_inv]

/-- **It is cyclic, though every local algebra is scalar.** So `IsCyclic` excludes the one-point net and
does not by itself force local content. -/
theorem scalarLocal_isCyclic (qft : WightmanTheory FI H') :
    (scalarLocalRealization qft).IsCyclic := by
  have huniv : Set.range (fun a : (scalarLocalHK qft).net.globalAlgebra =>
      (scalarLocalRealization qft).rep a qft.vacuum) = Set.univ := by
    apply Set.eq_univ_of_forall
    intro ψ
    refine ⟨InnerProductSpace.rankOne ℂ ψ qft.vacuum, ?_⟩
    change inner ℂ qft.vacuum qft.vacuum • ψ = ψ
    rw [inner_vacuum_self, one_smul]
  rw [WightmanRealization.IsCyclic, huniv]
  exact dense_univ

/-- **Clustering of the bounded-operator net is exactly nondegeneracy.** So the realization theorem
cannot drop the hypothesis, even with `IsCyclic` added. -/
theorem scalarLocal_clustering_iff (qft : WightmanTheory FI H') {Δ : ℝ} (hgap : qft.hasMassGap Δ) :
    HasCommutationClustering (scalarLocalHK qft) Δ ↔ ZeroEnergyNondegenerate qft := by
  refine ⟨fun hc => ?_, (scalarLocalRealization qft).hasCommutationClustering hgap⟩
  by_contra hnd
  obtain ⟨v, hv1, hv0, hvt⟩ := exists_witness_of_degenerate qft hnd
  obtain ⟨hΔ, C, hC, hb⟩ := hc
  let A : (scalarLocalHK qft).net.globalAlgebra := swapOp qft.vacuum v
  have hcomm : ∀ t : ℝ, Commute ((scalarLocalHK qft).poincareAction (timeElement t) A) A := by
    intro t
    have he : (scalarLocalHK qft).poincareAction (timeElement t) A = A := by
      have h1 := (scalarLocalRealization qft).covariant (timeElement t) A
      rw [timeElement_inv'] at h1
      refine h1.trans ?_
      exact swapOp_conj qft t hvt
    rw [he]
  have hvac : swapOp qft.vacuum v qft.vacuum = v := by
    rw [swapOp_apply, inner_vacuum_self, one_smul, inner_eq_zero_symm.mp hv0, zero_smul, add_zero]
  have hcov : (scalarLocalHK qft).vacuum (A * A) -
      (scalarLocalHK qft).vacuum A * (scalarLocalHK qft).vacuum A = 1 := by
    change inner ℂ qft.vacuum (swapOp qft.vacuum v (swapOp qft.vacuum v qft.vacuum)) -
      inner ℂ qft.vacuum (swapOp qft.vacuum v qft.vacuum) *
        inner ℂ qft.vacuum (swapOp qft.vacuum v qft.vacuum) = 1
    rw [hvac, hv0, mul_zero, sub_zero, swapOp_apply, inner_add_right, inner_smul_right,
      inner_smul_right, hv0, zero_mul, zero_add, inner_vacuum_self, mul_one,
      inner_self_eq_norm_sq_to_K, hv1]
    norm_num
  set M : ℝ := C * ‖A‖ * ‖A‖ with hM
  have hM0 : 0 ≤ M := by positivity
  have key := hb A A ((M + 1) / Δ) (by positivity) (fun t _ => hcomm t)
  rw [hcov, norm_one] at key
  have hexp : Real.exp (-Δ * ((M + 1) / Δ)) = Real.exp (-(M + 1)) := by
    congr 1; field_simp
  rw [hexp, Real.exp_neg] at key
  have hE : M + 2 ≤ Real.exp (M + 1) := by linarith [Real.add_one_le_exp (M + 1)]
  have hEpos := Real.exp_pos (M + 1)
  have h2 : M * (Real.exp (M + 1))⁻¹ < 1 := by
    rw [← div_eq_mul_inv, div_lt_one hEpos]
    linarith
  linarith

#print axioms pvm_eq_marginal
#print axioms zero_momentum_of_zero_energy
#print axioms translationFixed_iff_zero_energy
#print axioms translationFixed_map
#print axioms zeroEnergyNondegenerate_iff_lorentzTrivial
#print axioms translationUnique_iff_nondegenerate
#print axioms free_translationUnique
#print axioms exists_not_translationFixed
#print axioms exists_witness_of_degenerate
#print axioms fredenhagenBoundAt_iff
#print axioms scalarLocalHK
#print axioms scalarLocalRealization
#print axioms scalarLocal_isCyclic
#print axioms scalarLocal_clustering_iff

end PhysProof.WightmanTie
