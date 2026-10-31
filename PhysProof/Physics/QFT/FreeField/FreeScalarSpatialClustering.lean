import PhysProof.Physics.QFT.FreeField.FreeScalarEuclideanDecay

/-!
# Spatial clustering for the actual public free-scalar vacuum net

Spatial translations escaping every compact subset of three-space converge
weakly to the actual vacuum projection on the completed Fock space. The
one-particle coefficient is the Fourier transform of an earned integrable
weighted L² product. Pure-tensor contraction and density give the completed
result, then bounded-observable vacuum correlations factorize.

This is qualitative clustering for each fixed pair of vectors or observables.
It does not assert operator-norm decay or the uniform exponential spacelike
estimate in `HKTheory.hasMassGap`. The operators are the explicit public
Poincare representation; no private historical representation is identified.
-/

noncomputable section
open MeasureTheory Filter Set
open scoped Topology ComplexConjugate ENNReal

namespace PhysProof.FreeScalarSpatialClustering

open BoseFockSpace FockAntiunitary FockIsometricIntertwiner

set_option allowUnsafeReducibility true in
attribute [local reducible] BoseFockSpace ScalarFockSpace

/-- A purely spatial translation, in the existing time-first coordinates. -/
def spatialVector (a : PauliJordan.Momentum) : MinkowskiSpace :=
  Fin.cons 0 (WithLp.ofLp a)

variable (m : ℝ) (hm : 0 < m)

/-- The actual positive Fourier frequency retains the factor `2π`. -/
theorem spatial_frequency (a p : PauliJordan.Momentum) :
    translationFrequency m hm (spatialVector a) p = 2 * Real.pi * inner ℝ p a := by
  unfold translationFrequency
  congr 1
  change (∑ i : Fin 4, massShellEmbed m hm p i * spatialVector a i) =
    ∑ i : Fin 3, a i * p i
  rw [Fin.sum_univ_succ]
  change onShellEnergy m hm p * 0 + (∑ i : Fin 3, p i * a i) = ∑ i : Fin 3, a i * p i
  rw [mul_zero, zero_add]
  apply Finset.sum_congr rfl
  intro i _
  exact mul_comm _ _

private def density (p : PauliJordan.Momentum) : ℝ≥0∞ :=
  ENNReal.ofReal (1 / (2 * onShellEnergy m hm p))

private theorem density_measurable : Measurable (density m hm) :=
  Measurable.ennreal_ofReal (measurable_const.div (measurable_const.mul
    (onShellEnergy_contDiff m hm).continuous.measurable))

/-- The actual amplitude is integrable, independently of Fourier integral conventions. -/
theorem integrable_coefficient (f g : Lp ℂ 2 (massShellMeasure m hm)) :
    Integrable (fun p => (density m hm p).toReal • inner ℂ (f p) (g p)) volume :=
  UnboundedOperator.integrable_weighted_inner _ (density_measurable m hm)
    (Eventually.of_forall fun _ => ENNReal.ofReal_lt_top) f g

/-- The phase-weighted Fourier integrand is genuinely integrable at every spatial translation. -/
theorem integrable_phased_coefficient (a : PauliJordan.Momentum)
    (f g : Lp ℂ 2 (massShellMeasure m hm)) :
    Integrable (fun p => Complex.exp (Complex.I * ((2 * Real.pi * inner ℝ p a : ℝ) : ℂ)) *
      ((density m hm p).toReal • inner ℂ (f p) (g p))) volume := by
  apply (integrable_coefficient m hm f g).bdd_mul (c := 1)
    ((show Continuous (fun p : PauliJordan.Momentum =>
      Complex.exp (Complex.I * ((2 * Real.pi * inner ℝ p a : ℝ) : ℂ))) by
        fun_prop).aestronglyMeasurable)
  exact Eventually.of_forall fun p => (Complex.norm_exp_I_mul_ofReal _).le

/-- Exact convergent Fourier-integral representation of every one-particle coefficient. -/
theorem inner_oneParticle_eq_integral (a : PauliJordan.Momentum)
    (f g : Lp ℂ 2 (massShellMeasure m hm)) :
    inner ℂ f (oneParticleTranslation m hm (spatialVector a) g) =
      ∫ p, Complex.exp (Complex.I * ((2 * Real.pi * inner ℝ p a : ℝ) : ℂ)) *
        ((density m hm p).toReal • inner ℂ (f p) (g p)) := by
  have hω : Measurable (translationFrequency m hm (spatialVector a)) := by
    unfold translationFrequency
    exact (continuous_const.mul (continuous_const.inner
      (massShellEmbed_continuous m hm))).measurable
  change inner ℂ f (UnboundedOperator.phaseL2
    (translationFrequency m hm (spatialVector a)) hω 1 g) = _
  have h := UnboundedOperator.inner_phaseL2_eq_weighted_integral
    (density m hm) (density_measurable m hm)
    (Eventually.of_forall fun _ => ENNReal.ofReal_lt_top)
    (translationFrequency m hm (spatialVector a)) hω f g 1
  refine h.trans ?_
  apply integral_congr_ae
  exact Eventually.of_forall fun p => by
    simp only [UnboundedOperator.phaseSymbol, spatial_frequency, one_mul]
    rfl

/-- Actual mass-shell L² coefficients vanish in all spatial directions at infinity. -/
theorem oneParticle_weakMixing (f g : OneParticleSpace m hm) :
    Tendsto (fun a : PauliJordan.Momentum =>
      inner ℂ f (oneParticleTranslation m hm (spatialVector a) g))
      (cocompact PauliJordan.Momentum) (𝓝 0) := by
  let f₁ : Lp ℂ 2 (massShellMeasure m hm) := f
  let g₁ : Lp ℂ 2 (massShellMeasure m hm) := g
  have hRL := (tendsto_integral_exp_inner_smul_cocompact
    (fun p => (density m hm p).toReal • inner ℂ (f₁ p) (g₁ p))).comp
      (Homeomorph.neg PauliJordan.Momentum).isClosedEmbedding.tendsto_cocompact
  convert hRL using 1
  ext a
  change inner ℂ f₁ (oneParticleTranslation m hm (spatialVector a) g₁) = _
  rw [inner_oneParticle_eq_integral]
  apply integral_congr_ae
  exact Eventually.of_forall fun p => by
    simp only [show (Homeomorph.neg PauliJordan.Momentum) a = -a from rfl,
      Circle.smul_def, Real.fourierChar_apply, inner_neg_right, neg_neg,
      smul_eq_mul]
    congr 2
    push_cast
    ring

/-- The public completed-Fock translation used by the actual algebra action. -/
def spatialOperator (a : PauliJordan.Momentum) :
    BoseFockSpace (OneParticleSpace m hm) →L[ℂ] BoseFockSpace (OneParticleSpace m hm) :=
  poincare m hm (spatialVector a, 1)

theorem spatialOperator_eq_secondQuantization (a : PauliJordan.Momentum) :
    spatialOperator m hm a = secondQuantization (OneParticleSpace m hm)
      (oneParticleTranslation m hm (spatialVector a)) :=
  FreeScalarTranslationSpectrum.poincare_translation m hm _

@[simp] theorem spatialOperator_vacuum (a : PauliJordan.Momentum) :
    spatialOperator m hm a (vacuum (OneParticleSpace m hm)) =
      vacuum (OneParticleSpace m hm) := secondQuantization_vacuum _ _

theorem spatialOperator_norm (a : PauliJordan.Momentum)
    (v : BoseFockSpace (OneParticleSpace m hm)) :
    ‖spatialOperator m hm a v‖ = ‖v‖ :=
  (FreeScalarLocalAlgebras.poincareFockEquiv m hm (spatialVector a, 1)).norm_map v

private theorem dense_labels : Dense ((Submodule.span ℂ
    (Set.univ : Set (OneParticleSpace m hm))) : Set (OneParticleSpace m hm)) := by
  simpa only [Submodule.span_univ, Submodule.top_coe] using
    (dense_univ : Dense (Set.univ : Set (OneParticleSpace m hm)))

/-- Every positive-degree pure tensor has weakly vanishing actual spatial orbit. -/
theorem positive_pure_weakMixing (n : ℕ) (hn : 0 < n)
    (w : Fin n → OneParticleSpace m hm) (u : BoseFockSpace (OneParticleSpace m hm)) :
    Tendsto (fun a : PauliJordan.Momentum =>
      inner ℂ u (spatialOperator m hm a (pureFock (OneParticleSpace m hm) n w)))
      (cocompact PauliJordan.Momentum) (𝓝 0) := by
  apply FockWeakMixing.tendsto_inner_orbit_pureFock (OneParticleSpace m hm)
    (cocompact _) Set.univ (dense_labels m hm)
    (fun a => oneParticleTranslation m hm (spatialVector a)) (spatialOperator m hm)
    (spatialOperator_vacuum m hm) _ _ n hn w (fun _ => Set.mem_univ _) u
  · intro a f _ x hx
    rw [spatialOperator_eq_secondQuantization, secondQuantization_segalField _ _ _ hx]
  · intro f _ g _
    exact oneParticle_weakMixing m hm f g

private theorem pureSpan_limit (u v : BoseFockSpace (OneParticleSpace m hm))
    (hv : v ∈ pureSpan (OneParticleSpace m hm) Set.univ) :
    Tendsto (fun a : PauliJordan.Momentum => inner ℂ u (spatialOperator m hm a v))
      (cocompact PauliJordan.Momentum)
      (𝓝 (inner ℂ u (vacuum (OneParticleSpace m hm)) *
        inner ℂ (vacuum (OneParticleSpace m hm)) v)) := by
  induction hv using Submodule.span_induction with
  | mem v hv =>
    obtain ⟨n, w, _, rfl⟩ := hv
    cases n with
    | zero => simpa only [pureFock_zero, spatialOperator_vacuum,
        vacuum_inner_self, mul_one] using tendsto_const_nhds
    | succ n => simpa only [FockWeakMixing.vacuum_inner_pureFock_succ, mul_zero]
        using positive_pure_weakMixing m hm (n + 1) (by omega) w u
  | zero => simpa only [map_zero, inner_zero_right, mul_zero] using
      (tendsto_const_nhds : Tendsto (fun _ : PauliJordan.Momentum => (0 : ℂ)) (cocompact _) (𝓝 0))
  | add v w _ _ hv hw =>
    simpa only [map_add, inner_add_right, mul_add] using hv.add hw
  | smul c v _ hv =>
    simpa only [map_smul, inner_smul_right, mul_left_comm] using hv.const_mul c

/-- Weak convergence to the vacuum projection on the entire completed Fock space. -/
theorem spatial_weakMixing (u v : BoseFockSpace (OneParticleSpace m hm)) :
    Tendsto (fun a : PauliJordan.Momentum => inner ℂ u (spatialOperator m hm a v))
      (cocompact PauliJordan.Momentum)
      (𝓝 (inner ℂ u (vacuum (OneParticleSpace m hm)) *
        inner ℂ (vacuum (OneParticleSpace m hm)) v)) := by
  let Ω := vacuum (OneParticleSpace m hm)
  let e (a : PauliJordan.Momentum) :
      BoseFockSpace (OneParticleSpace m hm) ≃ₗᵢ[ℂ] BoseFockSpace (OneParticleSpace m hm) :=
    FreeScalarLocalAlgebras.poincareFockEquiv m hm (spatialVector a, 1)
  let z (a : PauliJordan.Momentum) := (e a).symm u - inner ℂ Ω u • Ω
  have hΩ : ‖Ω‖ = 1 := vacuum_norm _
  have hz (a : PauliJordan.Momentum) : ‖z a‖ ≤ 2 * ‖u‖ := by
    calc
      ‖z a‖ ≤ ‖(e a).symm u‖ + ‖inner ℂ Ω u • Ω‖ := norm_sub_le _ _
      _ = ‖u‖ + ‖inner ℂ Ω u‖ := by rw [LinearIsometryEquiv.norm_map, norm_smul, hΩ, mul_one]
      _ ≤ ‖u‖ + ‖u‖ := by
        gcongr
        simpa only [hΩ, one_mul] using norm_inner_le_norm Ω u
      _ = 2 * ‖u‖ := by ring
  have he (a : PauliJordan.Momentum) (w : BoseFockSpace (OneParticleSpace m hm)) :
      inner ℂ w (z a) = star (inner ℂ u (spatialOperator m hm a w) -
        inner ℂ u Ω * inner ℂ Ω w) := by
    change inner ℂ w ((e a).symm u - inner ℂ Ω u • Ω) = _
    rw [inner_sub_right, inner_smul_right, ← LinearIsometryEquiv.inner_map_eq_flip]
    simp only [star_sub, star_mul, Complex.star_def, inner_conj_symm]
    change inner ℂ (spatialOperator m hm a w) u - _ = _
    ring
  have hd := dense_pureSpan (OneParticleSpace m hm) Set.univ (dense_labels m hm)
  have hl := FockWeakMixing.tendsto_inner_of_dense_bounded
    (cocompact PauliJordan.Momentum) _ hd z (2 * ‖u‖) (by positivity) hz
    (fun w hw => by
      simp_rw [he]
      simpa only [Ω, sub_self, star_zero] using
        ((pureSpan_limit m hm u w hw).sub_const (inner ℂ u Ω * inner ℂ Ω w)).star) v
  simp_rw [he] at hl
  have hc : Tendsto (fun a : PauliJordan.Momentum =>
      inner ℂ u (spatialOperator m hm a v) - inner ℂ u Ω * inner ℂ Ω v)
      (cocompact PauliJordan.Momentum) (𝓝 0) := by
    simpa only [star_star, star_zero] using hl.star
  simpa only [sub_add_cancel, zero_add] using hc.add_const (inner ℂ u Ω * inner ℂ Ω v)

open FreeScalarVacuumAlgebraNet

/-- Every fixed pair of actual bounded global observables has factorizing
vacuum correlations under spatial translation. -/
theorem vacuum_factorization (A B : globalAlgebra m hm) :
    Tendsto (fun a : PauliJordan.Momentum => vacuumState m hm
      (A * action m hm (spatialVector a, 1) B)) (cocompact PauliJordan.Momentum)
      (𝓝 (vacuumState m hm A * vacuumState m hm B)) := by
  let Ω := vacuum (OneParticleSpace m hm)
  let A₁ : BoseFockSpace (OneParticleSpace m hm) →L[ℂ]
      BoseFockSpace (OneParticleSpace m hm) :=
    (A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)
  let B₁ : BoseFockSpace (OneParticleSpace m hm) →L[ℂ]
      BoseFockSpace (OneParticleSpace m hm) :=
    (B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)
  have h := spatial_weakMixing m hm (A₁.adjoint Ω) (B₁ Ω)
  have he (a : PauliJordan.Momentum) : vacuumState m hm
      (A * action m hm (spatialVector a, 1) B) =
        inner ℂ (A₁.adjoint Ω) (spatialOperator m hm a (B₁ Ω)) := by
    change inner ℂ Ω (A₁ (poincare m hm (spatialVector a, 1)
      (B₁ (poincare m hm (spatialVector a, 1)⁻¹ Ω)))) = _
    have hΩ : poincare m hm (spatialVector a, 1)⁻¹ Ω = Ω :=
      secondQuantization_vacuum _ _
    rw [hΩ, ContinuousLinearMap.adjoint_inner_left]
    rfl
  simp_rw [he]
  convert h using 1
  rw [ContinuousLinearMap.adjoint_inner_left]
  rfl

/-- Local observables inherit the same qualitative limit through their actual embeddings. -/
theorem local_vacuum_factorization (O V : Set MinkowskiSpace)
    (A : regionAlgebra m hm O) (B : regionAlgebra m hm V) :
    Tendsto (fun a : PauliJordan.Momentum => vacuumState m hm
      (embed m hm O A * action m hm (spatialVector a, 1) (embed m hm V B)))
      (cocompact PauliJordan.Momentum)
      (𝓝 (vacuumState m hm (embed m hm O A) * vacuumState m hm (embed m hm V B))) :=
  vacuum_factorization m hm _ _

@[simp] theorem spatialVector_zero : spatialVector 0 = 0 := by
  ext i
  exact Fin.cases rfl (fun _ => rfl) i

/-- The vacuum term in the weak limit is essential: its coefficient stays one. -/
theorem vacuum_coefficient_control (a : PauliJordan.Momentum) :
    inner ℂ (vacuum (OneParticleSpace m hm))
      (spatialOperator m hm a (vacuum (OneParticleSpace m hm))) = 1 := by
  rw [spatialOperator_vacuum, vacuum_inner_self]

/-- The actual orthogonal one-particle vector never decays in norm under
spatial translation, even after subtraction of the vacuum projection. -/
theorem no_norm_decay_control :
    ∃ f : SchwartzSpace4, massShellRestriction m hm f ≠ 0 ∧
      let Ψ := oneParticleEmbedding (OneParticleSpace m hm) (massShellRestriction m hm f)
      Ψ ≠ 0 ∧ Ψ ∈ finiteParticle (OneParticleSpace m hm) ∧
        (∀ a : PauliJordan.Momentum,
          ‖spatialOperator m hm a Ψ - FreeScalarEuclideanDecay.vacuumProjection m hm Ψ‖ =
            ‖Ψ‖) ∧ 0 < ‖Ψ‖ := by
  obtain ⟨f, hf, hn, hfin, hz, _⟩ :=
    FreeScalarVacuumSpectralProjection.oneParticle_control m hm
  refine ⟨f, hf, hn, hfin, ?_, norm_pos_iff.mpr hn⟩
  intro a
  have hp : FreeScalarEuclideanDecay.vacuumProjection m hm
      (oneParticleEmbedding (OneParticleSpace m hm) (massShellRestriction m hm f)) = 0 := by
    rw [FreeScalarEuclideanDecay.vacuumProjection_eq_zeroProjection]
    exact hz
  rw [hp, sub_zero]
  exact spatialOperator_norm m hm a _

/-- A concrete centered nonscalar observable has strictly positive correlation
at zero separation and correlation tending to zero at spatial infinity. -/
theorem positive_clustering_control :
    ∃ B : globalAlgebra m hm, vacuumState m hm B = 0 ∧
      0 < (vacuumState m hm (star B * action m hm (spatialVector 0, 1) B)).re ∧
      (∀ c : ℂ, (B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) ≠
        c • ContinuousLinearMap.id ℂ (ScalarFockSpace m hm)) ∧
      Tendsto (fun a : PauliJordan.Momentum => vacuumState m hm
        (star B * action m hm (spatialVector a, 1) B))
        (cocompact PauliJordan.Momentum) (𝓝 0) := by
  obtain ⟨f, _, A, _, _, _, hA, _⟩ := offDiagonal_nonscalar_control m hm
  let B : globalAlgebra m hm := A - vacuumState m hm A • 1
  let Ω := vacuum (OneParticleSpace m hm)
  let v := segalField (massShellRestriction m hm f) Ω
  let B₁ : BoseFockSpace (OneParticleSpace m hm) →L[ℂ]
      BoseFockSpace (OneParticleSpace m hm) :=
    (B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)
  have hv : inner ℂ v Ω = 0 := segalField_vacuum_inner_zero _
  let A₁ : BoseFockSpace (OneParticleSpace m hm) →L[ℂ]
      BoseFockSpace (OneParticleSpace m hm) :=
    (A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)
  have hB : inner ℂ v (B₁ Ω) ≠ 0 := by
    change inner ℂ v (A₁ Ω -
      vacuumState m hm A • Ω) ≠ 0
    rw [inner_sub_right, inner_smul_right, hv, mul_zero, sub_zero]
    exact hA
  have hn : B₁ Ω ≠ 0 := by
    intro he
    apply hB
    rw [he, inner_zero_right]
  have hω : vacuumState m hm B = 0 := by
    simp only [B, map_sub, map_smul, vacuumState_one, smul_eq_mul, mul_one, sub_self]
  refine ⟨B, hω, ?_, ?_, ?_⟩
  · rw [spatialVector_zero]
    change 0 < (vacuumState m hm (star B * action m hm 1 B)).re
    rw [action_one, vacuumState_star_mul, Complex.ofReal_re]
    exact sq_pos_of_pos (norm_pos_iff.mpr hn)
  · intro c he
    apply hB
    change inner ℂ v ((B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) Ω) = 0
    rw [he, ContinuousLinearMap.smul_apply, ContinuousLinearMap.id_apply]
    simpa only [hv, mul_zero] using (inner_smul_right v Ω c)
  · simpa only [hω, mul_zero] using vacuum_factorization m hm (star B) B

#check spatial_weakMixing
#check vacuum_factorization
#check positive_clustering_control

example (A B : globalAlgebra 1 one_pos) :
    Tendsto (fun a : PauliJordan.Momentum => vacuumState 1 one_pos
      (A * action 1 one_pos (spatialVector a, 1) B)) (cocompact PauliJordan.Momentum)
      (𝓝 (vacuumState 1 one_pos A * vacuumState 1 one_pos B)) :=
  vacuum_factorization 1 one_pos A B
assert_pure_kernel spatialVector
assert_pure_kernel spatial_frequency
assert_pure_kernel integrable_coefficient
assert_pure_kernel integrable_phased_coefficient
assert_pure_kernel inner_oneParticle_eq_integral
assert_pure_kernel oneParticle_weakMixing
assert_pure_kernel spatialOperator
assert_pure_kernel spatialOperator_eq_secondQuantization
assert_pure_kernel spatialOperator_vacuum
assert_pure_kernel spatialOperator_norm
assert_pure_kernel positive_pure_weakMixing
assert_pure_kernel spatial_weakMixing
assert_pure_kernel vacuum_factorization
assert_pure_kernel local_vacuum_factorization
assert_pure_kernel spatialVector_zero
assert_pure_kernel vacuum_coefficient_control
assert_pure_kernel no_norm_decay_control
assert_pure_kernel positive_clustering_control
#print axioms oneParticle_weakMixing
#print axioms spatial_weakMixing
#print axioms vacuum_factorization
#print axioms no_norm_decay_control
#print axioms positive_clustering_control

end PhysProof.FreeScalarSpatialClustering
