import PhysProof.Physics.QFT.FreeField.FreeScalarTimeWidthClustering

/-!
# Actual massive joint support and future-tube symbol bounds

The massive-cone projection of the joint PVM generating the public free scalar
translations is exactly the actual vacuum-complement operator. Dual-cone geometry
then bounds its complex translation symbols in strictly future-timelike imaginary
directions. This is a spectral and symbol theorem, not full-tube holomorphy or the
original uniform arbitrary-region HK assertion.
-/

noncomputable section
open MeasureTheory Set
open scoped BigOperators

namespace PhysProof.FreeScalarMassiveJointSupport
open BoseFockSpace FreeScalarEuclideanDecay FreeScalarTranslationSpectrum
open FreeScalarLocalityBoundaryMatching ScalarJointSpectralConstruction
open SymmetricL2Realization

/-- The invariant massive band, with the same 2π normalization as public translations. -/
def massiveBand (m : ℝ) : Set MinkowskiSpace :=
  {q | 0 ≤ q 0 ∧ (2 * Real.pi * m) ^ 2 ≤ -lorentzInner q q}

theorem measurableSet_massiveBand (m : ℝ) : MeasurableSet (massiveBand m) := by
  have hc : Continuous (fun q : MinkowskiSpace => -lorentzInner q q) := by
    simp_rw [lorentz_square]
    fun_prop
  exact (measurableSet_le measurable_const (measurable_pi_apply 0)).inter
    (measurableSet_le measurable_const hc.measurable)

theorem positive_sector_mem (m : ℝ) (hm : 0 < m) (n : ℕ) (hn : 0 < n)
    (p : Fin n → MassShellLorentz.Momentum) :
    MassShellSpectrum.totalMomentum m n p ∈ massiveBand m := by
  refine ⟨(MassShellSpectrum.totalMomentum_mem_forwardLightCone m n p).1, ?_⟩
  have hn' : (1 : ℝ) ≤ n := by exact_mod_cast hn
  have hk : 0 < 2 * Real.pi * m := by positivity
  have hkn : 2 * Real.pi * m ≤ 2 * Real.pi * (n : ℝ) * m := by
    nlinarith [mul_le_mul_of_nonneg_right hn' hk.le]
  exact ((sq_le_sq₀ hk.le (hk.le.trans hkn)).mpr hkn).trans
    (MassShellSpectrum.invariantMass_sq_lower_bound m n p)

theorem zero_not_mem (m : ℝ) (hm : 0 < m) : (0 : MinkowskiSpace) ∉ massiveBand m := by
  intro h
  have hk : 0 < (2 * Real.pi * m) ^ 2 := by positivity
  have hs := h.2
  norm_num [lorentz_square] at hs
  linarith

/-- The actual vacuum sector has no massive-cone spectral mass. -/
theorem sector_zero (m : ℝ) (hm : 0 < m) :
    (sectorPVM m 0).proj (massiveBand m) (measurableSet_massiveBand m) =
      OrthogonalProjection.zero := by
  apply BorelPVMIsometricCompression.compress_proj_eq_zero
    (ambientPVM m 0) (realizationLinearIsometry (MassShellLorentz.measure m) 0)
    (ambient_preserves_realization m 0)
  apply MeasurableMapPVMOnL2.borelPVM4_proj_eq_zero_of_preimage_empty
  apply Set.eq_empty_iff_forall_notMem.mpr
  intro p hp
  apply zero_not_mem m hm
  simpa only [mem_preimage, MassShellSpectrum.totalMomentum_vacuum] using hp

/-- Every completed positive-particle sector is fixed by the massive-cone projection. -/
theorem sector_fixed (m : ℝ) (hm : 0 < m) (n : ℕ) (hn : 0 < n) (x : Sector m n) :
    ((sectorPVM m n).proj (massiveBand m) (measurableSet_massiveBand m)).toClm x = x := by
  have hpre : MassShellSpectrum.totalMomentum m n ⁻¹' massiveBand m = Set.univ := by
    ext p
    simp only [mem_preimage, mem_univ, iff_true]
    exact positive_sector_mem m hm n hn p
  apply (realizationLinearIsometry (MassShellLorentz.measure m) n).injective
  have h := BorelPVMIsometricCompression.compress_intertwine
    (ambientPVM m n) (realizationLinearIsometry (MassShellLorentz.measure m) n)
    (ambient_preserves_realization m n) (massiveBand m) (measurableSet_massiveBand m) x
  refine h.trans ?_
  change MeasurableMapPVMOnL2.indicatorOp
      (MassShellSpectrum.totalMomentum m n ⁻¹' massiveBand m)
      ((measurableSet_massiveBand m).preimage (MassShellSpectrum.measurable_totalMomentum m n))
      (realizationLinearIsometry (MassShellLorentz.measure m) n x) =
    realizationLinearIsometry (MassShellLorentz.measure m) n x
  rw [MeasurableMapPVMOnL2.indicatorOp_congr hpre _ MeasurableSet.univ,
    MeasurableMapPVMOnL2.indicatorOp_univ]
  rfl

variable (m : ℝ) (hm : 0 < m)

/-- Equality on every completed Fock coordinate identifies the full massive band
with the already constructed positive-energy projection, including the vacuum. -/
theorem projection_eq_energy_band :
    ((momentumPVM m hm).proj (massiveBand m) (measurableSet_massiveBand m)).toClm =
      (((momentumPVM m hm).marginalPVMB 0).proj (Ici (2 * Real.pi * m))
        measurableSet_Ici).toClm := by
  apply ContinuousLinearMap.ext
  intro v
  apply lp.ext
  funext n
  change ((DirectSumBorelPVM.directSum (sectorPVM m)).proj (massiveBand m) _).toClm v n =
    (((DirectSumBorelPVM.directSum (sectorPVM m)).marginalPVMB 0).proj
      (Ici (2 * Real.pi * m)) measurableSet_Ici).toClm v n
  rw [DirectSumBorelPVM.directSum_proj_apply, DirectSumBorelPVM.marginal_apply]
  by_cases hn : n = 0
  · subst n
    rw [sector_zero m hm, ScalarJointSpectralGap.vacuum_sector_above_threshold_zero m hm]
  · rw [sector_fixed m hm n (Nat.pos_of_ne_zero hn),
      ScalarJointSpectralGap.sector_above_threshold_apply m hm n (Nat.pos_of_ne_zero hn)]

/-- The actual joint massive-cone projection is exactly the actual vacuum complement. -/
theorem massive_projection_eq_centered :
    ((momentumPVM m hm).proj (massiveBand m) (measurableSet_massiveBand m)).toClm =
      centered m hm := by
  rw [projection_eq_energy_band, centered_eq_above_threshold]

theorem massive_projection_fixed (v : ScalarFockSpace m hm) :
    ((momentumPVM m hm).proj (massiveBand m) (measurableSet_massiveBand m)).toClm
      (centered m hm v) = centered m hm v := by
  rw [projection_eq_energy_band]
  exact above_threshold_centered m hm v

/-- Measurable spectral sets outside the massive band kill every actual centered vector. -/
theorem outside_massive_support (S : Set MinkowskiSpace) (hS : MeasurableSet S)
    (hdisj : Disjoint S (massiveBand m)) (v : ScalarFockSpace m hm) :
    ((momentumPVM m hm).proj S hS).toClm (centered m hm v) = 0 := by
  rw [← massive_projection_eq_centered]
  have h := congrArg (fun T : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm => T v)
    ((momentumPVM m hm).proj_inter S (massiveBand m) hS (measurableSet_massiveBand m))
  rw [(momentumPVM m hm).proj_congr (Set.disjoint_iff_inter_eq_empty.mp hdisj) _
    MeasurableSet.empty, (momentumPVM m hm).proj_empty] at h
  exact h.symm

theorem massive_projection_vacuum :
    ((momentumPVM m hm).proj (massiveBand m) (measurableSet_massiveBand m)).toClm
      (vacuum (OneParticleSpace m hm)) = 0 := by
  rw [projection_eq_energy_band]
  exact ScalarJointSpectralGap.above_threshold_vacuum m hm

/-- A real Schwartz test supplies an actual nonzero one-particle vector fixed by
the joint massive projection, retaining finite-particle and vacuum controls. -/
theorem oneParticle_control :
    ∃ f : SchwartzSpace4, massShellRestriction m hm f ≠ 0 ∧
      let Ψ := oneParticleEmbedding (OneParticleSpace m hm) (massShellRestriction m hm f)
      Ψ ≠ 0 ∧ Ψ ∈ finiteParticle (OneParticleSpace m hm) ∧
        ((momentumPVM m hm).proj (massiveBand m) (measurableSet_massiveBand m)).toClm Ψ = Ψ := by
  obtain ⟨f, hf, hΨ, hfin, hc, _⟩ := FreeScalarEuclideanDecay.oneParticle_control m hm
  refine ⟨f, hf, hΨ, hfin, ?_⟩
  rw [massive_projection_eq_centered]
  exact hc

theorem massive_projection_ne_zero :
    (momentumPVM m hm).proj (massiveBand m) (measurableSet_massiveBand m) ≠
      OrthogonalProjection.zero := by
  obtain ⟨f, _, hn, _, hp⟩ := oneParticle_control m hm
  intro hz
  rw [hz] at hp
  exact hn hp.symm

/-- Spatial Euclidean coordinates, without changing the time-first convention. -/
def spatialPart (q : MinkowskiSpace) : EuclideanSpace ℝ (Fin 3) :=
  WithLp.toLp 2 (fun i => q i.succ)

theorem lorentz_eq_time_spatial (q : MinkowskiSpace) :
    -lorentzInner q q = (q 0) ^ 2 - ‖spatialPart q‖ ^ 2 := by
  rw [lorentz_square, EuclideanSpace.real_norm_sq_eq, Fin.sum_univ_three]
  change -(-(q 0)^2 + (q 1)^2 + (q 2)^2 + (q 3)^2) =
    (q 0)^2 - ((q 1)^2 + (q 2)^2 + (q 3)^2)
  ring

/-- The actual positive phase pairs momentum and translation with all plus signs. -/
def phasePairing (q y : MinkowskiSpace) : ℝ := ∑ i, q i * y i

theorem phasePairing_eq (q y : MinkowskiSpace) :
    phasePairing q y = q 0 * y 0 + inner ℝ (spatialPart q) (spatialPart y) := by
  rw [phasePairing, Fin.sum_univ_succ, PiLp.inner_apply]
  congr 1
  apply Finset.sum_congr rfl
  intro i _
  change q i.succ * y i.succ = y i.succ * q i.succ
  ring

/-- Future-timelike imaginary directions, with a strict cone interior. -/
def FutureTimelike (y : MinkowskiSpace) : Prop := ‖spatialPart y‖ < y 0

theorem futureTimelike_mass_pos {y : MinkowskiSpace} (hy : FutureTimelike y) :
    0 < -lorentzInner y y := by
  rw [lorentz_eq_time_spatial]
  have hy' : ‖spatialPart y‖ < y 0 := hy
  nlinarith [norm_nonneg (spatialPart y)]

private theorem reverse_cauchy {a b c d k : ℝ} (ha : 0 ≤ a)
    (hd : 0 ≤ d) (hk : 0 ≤ k) (hq : k ^ 2 + b ^ 2 ≤ a ^ 2) (hy : d < c) :
    k * Real.sqrt (c ^ 2 - d ^ 2) ≤ a * c - b * d := by
  have hab : b ≤ a := by nlinarith [sq_nonneg k]
  have hc : 0 ≤ c := hd.trans hy.le
  have hdet : 0 ≤ a * c - b * d := by
    have hmul := mul_le_mul hab hy.le hd ha
    linarith
  have hmass : 0 ≤ c ^ 2 - d ^ 2 := by nlinarith
  have hs := Real.sq_sqrt hmass
  have hprod := mul_le_mul_of_nonneg_right hq hmass
  apply (sq_le_sq₀ (mul_nonneg hk (Real.sqrt_nonneg _)) hdet).mp
  nlinarith [sq_nonneg (a * d - b * c)]

include hm in
/-- Reverse Lorentz Cauchy-Schwarz, expressed in the actual positive Fourier phase. -/
theorem massive_phase_lower {q y : MinkowskiSpace} (hq : q ∈ massiveBand m)
    (hy : FutureTimelike y) :
    (2 * Real.pi * m) * Real.sqrt (-lorentzInner y y) ≤ phasePairing q y := by
  have hq' := hq.2
  rw [lorentz_eq_time_spatial] at hq'
  have hr := reverse_cauchy hq.1
    (norm_nonneg (spatialPart y)) (show 0 ≤ 2 * Real.pi * m by positivity)
    (show (2 * Real.pi * m)^2 + ‖spatialPart q‖^2 ≤ (q 0)^2 by linarith) hy
  rw [lorentz_eq_time_spatial, phasePairing_eq]
  have hc := neg_le_of_abs_le (abs_real_inner_le_norm (spatialPart q) (spatialPart y))
  linarith

/-- Complex spacetime phase, prior to any integration or holomorphy assertion. -/
def tubeSymbol (q : MinkowskiSpace) (z : Fin 4 → ℂ) : ℂ :=
  Complex.exp (Complex.I * ∑ i, (q i : ℂ) * z i)

theorem tubeSymbol_norm (q : MinkowskiSpace) (z : Fin 4 → ℂ) :
    ‖tubeSymbol q z‖ = Real.exp (-phasePairing q (fun i => (z i).im)) := by
  simp [tubeSymbol, Complex.norm_exp, Complex.mul_re, Complex.mul_im,
    phasePairing]

include hm in
/-- The actual joint spectral support earns invariant imaginary-direction decay.
This theorem does not assume integrability or claim that the symbol is an operator. -/
theorem tubeSymbol_bound {q : MinkowskiSpace} (hq : q ∈ massiveBand m)
    (z : Fin 4 → ℂ) (hy : FutureTimelike (fun i => (z i).im)) :
    ‖tubeSymbol q z‖ ≤ Real.exp (-(2 * Real.pi * m) *
      Real.sqrt (-lorentzInner (fun i => (z i).im) (fun i => (z i).im))) := by
  rw [tubeSymbol_norm]
  apply Real.exp_le_exp.mpr
  have h := massive_phase_lower m hm hq hy
  nlinarith

include hm in
theorem tubeSymbol_strict_contraction {q : MinkowskiSpace} (hq : q ∈ massiveBand m)
    (z : Fin 4 → ℂ) (hy : FutureTimelike (fun i => (z i).im)) : ‖tubeSymbol q z‖ < 1 := by
  apply (tubeSymbol_bound m hm hq z hy).trans_lt
  apply Real.exp_lt_one_iff.mpr
  have hk : 0 < 2 * Real.pi * m := by positivity
  have hs : 0 < Real.sqrt (-lorentzInner (fun i => (z i).im) (fun i => (z i).im)) :=
    Real.sqrt_pos.mpr (futureTimelike_mass_pos hy)
  nlinarith [mul_pos hk hs]

/-- The symbol uses exactly the public one-particle translation frequency. -/
theorem oneParticle_phase_eq_frequency (a : MinkowskiSpace) (p : PauliJordan.Momentum) :
    phasePairing (MassShellSpectrum.totalMomentum m 1 (fun _ => p)) a =
      FockAntiunitary.translationFrequency m hm a p := by
  simp only [phasePairing, MassShellSpectrum.totalMomentum, Fin.sum_univ_one,
    FockAntiunitary.translationFrequency, massShellEmbed_eq, PiLp.inner_apply,
    Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro i _
  change 2 * Real.pi * MassShellLorentz.shell m p i * a i =
    2 * Real.pi * (MassShellLorentz.shell m p i * a i)
  ring

include hm in
/-- The upper bound is attained by the actual rest particle in a time direction. -/
theorem rest_symbol_control (t : ℝ) (ht : 0 < t) :
    FutureTimelike (Pi.single 0 t) ∧
      ‖tubeSymbol (MassShellSpectrum.totalMomentum m 1 (fun _ => 0))
        (fun i => Complex.I * ((Pi.single 0 t : MinkowskiSpace) i : ℂ))‖ =
        Real.exp (-(2 * Real.pi * m) * t) := by
  constructor
  · have hsp : spatialPart (Pi.single 0 t) = 0 := by
      ext i
      simp [spatialPart, Fin.succ_ne_zero]
    simp only [FutureTimelike, hsp, norm_zero, Pi.single_eq_same]
    exact ht
  · rw [tubeSymbol_norm, MassShellSpectrum.totalMomentum_rest m hm.le]
    simp [phasePairing, Fin.sum_univ_succ]
    <;> ring_nf

/-- A future null direction for the positive Fourier phase convention. -/
def nullDirection : MinkowskiSpace := ![1, 1, 0, 0]

theorem null_direction_control :
    nullDirection 0 = 1 ∧ -lorentzInner nullDirection nullDirection = 0 ∧
      ¬ FutureTimelike nullDirection := by
  have hmass : -lorentzInner nullDirection nullDirection = 0 := by
    norm_num [lorentz_square, nullDirection, Matrix.vecHead, Matrix.vecTail]
  refine ⟨rfl, hmass, ?_⟩
  intro ht
  have hp := futureTimelike_mass_pos ht
  linarith

/-- A rational parametrization of actual massive one-particle momenta approaching
zero frequency along `nullDirection`. The parameter remains strictly positive. -/
def nullMomentum (m t : ℝ) : MassShellLorentz.Momentum :=
  WithLp.toLp 2 ![(t ^ 2 - m ^ 2) / (2 * t), 0, 0]

include hm in
theorem nullMomentum_energy (t : ℝ) (ht : 0 < t) :
    MassShellLorentz.energy m (nullMomentum m t) = (m ^ 2 + t ^ 2) / (2 * t) := by
  have he := MassShellLorentz.energy_sq hm (nullMomentum m t)
  rw [EuclideanSpace.real_norm_sq_eq, Fin.sum_univ_three] at he
  change MassShellLorentz.energy m (nullMomentum m t) ^ 2 =
    ((t ^ 2 - m ^ 2) / (2 * t)) ^ 2 + 0 ^ 2 + 0 ^ 2 + m ^ 2 at he
  have hid : ((t ^ 2 - m ^ 2) / (2 * t)) ^ 2 + 0 ^ 2 + 0 ^ 2 + m ^ 2 =
      ((m ^ 2 + t ^ 2) / (2 * t)) ^ 2 := by
    field_simp
    ring
  apply (sq_eq_sq₀ (MassShellLorentz.energy_pos hm _).le (by positivity)).mp
  exact he.trans hid

include hm in
theorem nullMomentum_phase (t : ℝ) (ht : 0 < t) :
    phasePairing (MassShellSpectrum.totalMomentum m 1 (fun _ => nullMomentum m t))
      nullDirection = 2 * Real.pi * t := by
  simp only [phasePairing, Fin.sum_univ_four, nullDirection, Matrix.cons_val_zero,
    Matrix.cons_val_one, Matrix.cons_val_two, Matrix.cons_val_three,
    Matrix.vecHead, Matrix.vecTail, mul_one, mul_zero,
    add_zero, MassShellSpectrum.totalMomentum_time, Fin.sum_univ_one]
  rw [show (1 : Fin 4) = (0 : Fin 3).succ from rfl,
    MassShellSpectrum.totalMomentum_spatial, Fin.sum_univ_one, nullMomentum_energy m hm t ht]
  change 2 * Real.pi * ((m ^ 2 + t ^ 2) / (2 * t)) +
    2 * Real.pi * ((t ^ 2 - m ^ 2) / (2 * t)) = 2 * Real.pi * t
  field_simp
  ring

include hm in
/-- Null directions have no uniform positive frequency gap even on actual
one-particle shell configurations. This is a pointwise symbol control, not a
claim that every neighborhood has nonzero spectral projection. -/
theorem null_no_positive_frequency_gap (ε : ℝ) (hε : 0 < ε) :
    ∃ p : MassShellLorentz.Momentum,
      let q := MassShellSpectrum.totalMomentum m 1 (fun _ => p)
      q ∈ massiveBand m ∧ 0 < phasePairing q nullDirection ∧
        phasePairing q nullDirection < ε := by
  let t := ε / (4 * Real.pi)
  have ht : 0 < t := by dsimp [t]; positivity
  refine ⟨nullMomentum m t, positive_sector_mem m hm 1 (by omega) _, ?_, ?_⟩
  · rw [nullMomentum_phase m hm t ht]
    positivity
  · rw [nullMomentum_phase m hm t ht]
    dsimp [t]
    have hp : Real.pi ≠ 0 := Real.pi_ne_zero
    field_simp
    nlinarith

#check massive_projection_eq_centered
#check tubeSymbol_bound
#check null_no_positive_frequency_gap
example : ¬ FutureTimelike nullDirection := null_direction_control.2.2

assert_pure_kernel massiveBand
assert_pure_kernel measurableSet_massiveBand
assert_pure_kernel positive_sector_mem
assert_pure_kernel zero_not_mem
assert_pure_kernel sector_zero
assert_pure_kernel sector_fixed
assert_pure_kernel projection_eq_energy_band
assert_pure_kernel massive_projection_eq_centered
assert_pure_kernel massive_projection_fixed
assert_pure_kernel outside_massive_support
assert_pure_kernel massive_projection_vacuum
assert_pure_kernel oneParticle_control
assert_pure_kernel massive_projection_ne_zero
assert_pure_kernel spatialPart
assert_pure_kernel lorentz_eq_time_spatial
assert_pure_kernel phasePairing
assert_pure_kernel phasePairing_eq
assert_pure_kernel FutureTimelike
assert_pure_kernel futureTimelike_mass_pos
assert_pure_kernel reverse_cauchy
assert_pure_kernel massive_phase_lower
assert_pure_kernel tubeSymbol
assert_pure_kernel tubeSymbol_norm
assert_pure_kernel tubeSymbol_bound
assert_pure_kernel tubeSymbol_strict_contraction
assert_pure_kernel oneParticle_phase_eq_frequency
assert_pure_kernel rest_symbol_control
assert_pure_kernel nullDirection
assert_pure_kernel null_direction_control
assert_pure_kernel nullMomentum
assert_pure_kernel nullMomentum_energy
assert_pure_kernel nullMomentum_phase
assert_pure_kernel null_no_positive_frequency_gap
#print axioms massive_projection_eq_centered
#print axioms outside_massive_support
#print axioms oneParticle_control
#print axioms tubeSymbol_bound
#print axioms tubeSymbol_strict_contraction
#print axioms rest_symbol_control
#print axioms null_no_positive_frequency_gap
end PhysProof.FreeScalarMassiveJointSupport
