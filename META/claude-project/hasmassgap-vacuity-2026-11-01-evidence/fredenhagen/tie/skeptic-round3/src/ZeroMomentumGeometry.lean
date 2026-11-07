import WightmanNondegeneracy
import PhysProof.Analysis.UnboundedOperator.MeasurableMapPVMOnL2
import PhysProof.Physics.QFT.FreeField.MassShellLorentz

/-!
# Geometry and representation of the zero-momentum model

Read-only review file, not part of the build.

`H = L²(ℝ⁴, Lebesgue + δ₀)`. The momentum of a point `p` is `p` when `p` lies in the Lorentz-invariant
band `V_Δ = {p₀ ≥ Δ, p² ≥ Δ²}` and `0` otherwise. `U(a, A) f (p) = e^{i a·q(p)} f(Λᵀ p)`. The atom at
the origin is the vacuum. Off the band the translations act trivially, and `SL(2,ℂ)` acts there by
moving points, so the zero-energy subspace is infinite-dimensional and the only vector in it fixed by
all of `SL(2,ℂ)` is the vacuum's multiple.
-/

noncomputable section
open MeasureTheory Set Filter Matrix
open scoped ENNReal Topology

namespace PhysProof
open private sl2cToLorentzMatrix_mulVec from PhysProof.Physics.QFT.Axioms.PoincareGroup

namespace WightmanTie.ZeroMomentumModel
open MeasurableMapPVMOnL2 UnboundedOperator MassShellLorentz

abbrev X : Type := Fin 4 → ℝ

/-- Lebesgue measure plus an atom at the origin. -/
def meas : Measure X := volume + Measure.dirac 0

instance : SigmaFinite meas := by unfold meas; infer_instance

/-- The band above the gap. -/
def band (Δ : ℝ) : Set X := {p | Δ ≤ p 0 ∧ lorentzInner p p ≤ -Δ ^ 2}

theorem continuous_square : Continuous fun p : X => lorentzInner p p := by
  simp only [lorentzInner_apply]
  fun_prop

theorem measurableSet_band (Δ : ℝ) : MeasurableSet (band Δ) := by
  have h1 : IsClosed {p : X | Δ ≤ p 0} := isClosed_le continuous_const (continuous_apply 0)
  have h2 : IsClosed {p : X | lorentzInner p p ≤ -Δ ^ 2} :=
    isClosed_le continuous_square continuous_const
  exact (h1.inter h2).measurableSet

/-- The momentum function. -/
def q (Δ : ℝ) (p : X) : X := (band Δ).indicator id p

theorem q_of_mem {Δ : ℝ} {p : X} (h : p ∈ band Δ) : q Δ p = p := by
  simp [q, h]

theorem q_of_not_mem {Δ : ℝ} {p : X} (h : p ∉ band Δ) : q Δ p = 0 := by
  simp [q, h]

theorem measurable_q (Δ : ℝ) : Measurable (q Δ) :=
  measurable_id.indicator (measurableSet_band Δ)

theorem zero_not_mem_band {Δ : ℝ} (hΔ : 0 < Δ) : (0 : X) ∉ band Δ := by
  rintro ⟨h, -⟩
  simp only [Pi.zero_apply] at h
  linarith

/-- The momentum always lies in the closed forward cone. -/
theorem q_mem_cone {Δ : ℝ} (hΔ : 0 < Δ) (p : X) : q Δ p ∈ forwardLightCone := by
  by_cases h : p ∈ band Δ
  · rw [q_of_mem h]
    refine ⟨hΔ.le.trans h.1, h.2.trans ?_⟩
    nlinarith [sq_nonneg Δ]
  · rw [q_of_not_mem h]
    constructor
    · simp
    · simp [lorentzInner_apply]

/-- `P₀` is `0` or at least `Δ`. -/
theorem q_zero_cases {Δ : ℝ} (p : X) : q Δ p 0 = 0 ∨ Δ ≤ q Δ p 0 := by
  by_cases h : p ∈ band Δ
  · right
    rw [q_of_mem h]
    exact h.1
  · left
    rw [q_of_not_mem h]
    rfl

/-! ## Lorentz invariance of the band -/

theorem lorentzInner_mulVec (Λ : RestrictedLorentzGroup) (x : X) :
    lorentzInner (Λ.val *ᵥ x) (Λ.val *ᵥ x) = lorentzInner x x := by
  change dotProduct (minkowskiMetric.mulVec (Λ.val.mulVec x)) (Λ.val.mulVec x) =
    dotProduct (minkowskiMetric.mulVec x) x
  calc
    _ = dotProduct x (Λ.val.transpose.mulVec
        (minkowskiMetric.mulVec (Λ.val.mulVec x))) := by
      symm
      rw [Matrix.dotProduct_mulVec, Matrix.vecMul_transpose, dotProduct_comm]
    _ = dotProduct x ((Λ.val.transpose * minkowskiMetric * Λ.val).mulVec x) := by
      simp only [Matrix.mulVec_mulVec, Matrix.mul_assoc]
    _ = _ := by rw [Λ.property.1, dotProduct_comm]

/-- A timelike forward vector stays forward. The repo proves this on mass shells. -/
theorem time_pos_of_timelike (Λ : RestrictedLorentzGroup) {p : X} (h0 : 0 < p 0)
    (hs : lorentzInner p p < 0) : 0 < (Λ.val *ᵥ p) 0 := by
  rw [lorentzInner_apply] at hs
  set s : ℝ := p 0 ^ 2 - (p 1 ^ 2 + p 2 ^ 2 + p 3 ^ 2) with hsdef
  have hspos : 0 < s := by rw [hsdef]; nlinarith
  set m := Real.sqrt s with hm
  have hmpos : 0 < m := Real.sqrt_pos.mpr hspos
  let k : Momentum := WithLp.toLp 2 (fun i : Fin 3 => p i.succ)
  have hnorm : ‖k‖ ^ 2 = p 1 ^ 2 + p 2 ^ 2 + p 3 ^ 2 := by
    rw [EuclideanSpace.norm_sq_eq]
    simp [Fin.sum_univ_three, Real.norm_eq_abs, sq_abs, k]
  have henergy : energy m k = p 0 := by
    unfold energy
    rw [hnorm, Real.sq_sqrt hspos.le, hsdef]
    have : p 1 ^ 2 + p 2 ^ 2 + p 3 ^ 2 + (p 0 ^ 2 - (p 1 ^ 2 + p 2 ^ 2 + p 3 ^ 2)) = p 0 ^ 2 := by ring
    rw [this, Real.sqrt_sq h0.le]
  have hshell : WithLp.ofLp (shell m k) = p := by
    funext i
    refine Fin.cases ?_ (fun j => ?_) i
    · exact henergy
    · rfl
  have := transformed_time_pos m hmpos Λ k
  rwa [hshell] at this

/-- The inverse matrix cancels. -/
theorem inv_mulVec_mulVec (Λ : RestrictedLorentzGroup) (x : X) :
    (Λ⁻¹).val *ᵥ (Λ.val *ᵥ x) = x := by
  rw [Matrix.mulVec_mulVec, ← RestrictedLorentzGroup.mul_val, inv_mul_cancel,
    RestrictedLorentzGroup.one_val, Matrix.one_mulVec]

theorem band_map {Δ : ℝ} (hΔ : 0 < Δ) (Λ : RestrictedLorentzGroup) {p : X} (hp : p ∈ band Δ) :
    Λ.val *ᵥ p ∈ band Δ := by
  obtain ⟨h0, hs⟩ := hp
  have hneg : lorentzInner p p < 0 := by nlinarith [pow_pos hΔ 2]
  have ht := time_pos_of_timelike Λ (lt_of_lt_of_le hΔ h0) hneg
  have hs' : lorentzInner (Λ.val *ᵥ p) (Λ.val *ᵥ p) ≤ -Δ ^ 2 := by
    rw [lorentzInner_mulVec]
    exact hs
  refine ⟨?_, hs'⟩
  rw [lorentzInner_apply] at hs'
  have hsq : Δ ^ 2 ≤ (Λ.val *ᵥ p) 0 ^ 2 := by
    nlinarith [sq_nonneg ((Λ.val *ᵥ p) 1), sq_nonneg ((Λ.val *ᵥ p) 2), sq_nonneg ((Λ.val *ᵥ p) 3)]
  by_contra hlt
  push Not at hlt
  nlinarith

theorem band_map_iff {Δ : ℝ} (hΔ : 0 < Δ) (Λ : RestrictedLorentzGroup) (p : X) :
    Λ.val *ᵥ p ∈ band Δ ↔ p ∈ band Δ := by
  constructor
  · intro h
    have := band_map hΔ Λ⁻¹ h
    rwa [inv_mulVec_mulVec] at this
  · exact band_map hΔ Λ

/-- **The momentum function is Lorentz equivariant.** -/
theorem q_map {Δ : ℝ} (hΔ : 0 < Δ) (Λ : RestrictedLorentzGroup) (p : X) :
    q Δ (Λ.val *ᵥ p) = Λ.val *ᵥ q Δ p := by
  by_cases h : p ∈ band Δ
  · rw [q_of_mem h, q_of_mem ((band_map_iff hΔ Λ p).mpr h)]
  · rw [q_of_not_mem h, q_of_not_mem (fun hc => h ((band_map_iff hΔ Λ p).mp hc)), Matrix.mulVec_zero]

/-! ## Lorentz maps preserve the measure -/

theorem measurePreserving_matrix (M : Matrix (Fin 4) (Fin 4) ℝ) (hdet : M.det = 1) :
    MeasurePreserving (fun p : X => M *ᵥ p) meas meas := by
  have hmeas : Measurable (fun p : X => M *ᵥ p) :=
    (Matrix.toLin' M).continuous_of_finiteDimensional.measurable
  refine ⟨hmeas, ?_⟩
  unfold meas
  rw [Measure.map_add _ _ hmeas, Measure.map_dirac' hmeas, Matrix.mulVec_zero]
  congr 1
  have h := Real.map_matrix_volume_pi_eq_smul_volume_pi (M := M) (by rw [hdet]; exact one_ne_zero)
  have he : (fun p : X => M *ᵥ p) = Matrix.toLin' M := rfl
  rw [he, h, hdet]
  simp

theorem measurePreserving_mulVec (Λ : RestrictedLorentzGroup) :
    MeasurePreserving (fun p : X => Λ.val *ᵥ p) meas meas :=
  measurePreserving_matrix Λ.val Λ.property.2.1

/-- The dual action on momenta. -/
def dual (g : PoincareCover) : RestrictedLorentzGroup := transposeLorentz (sl2c_to_lorentz g.2)

/-- The point map of a cover element. -/
def Tmap (g : PoincareCover) (p : X) : X := (dual g).val *ᵥ p

theorem measurePreserving_Tmap (g : PoincareCover) : MeasurePreserving (Tmap g) meas meas :=
  measurePreserving_mulVec (dual g)

/-- The frequency of a translation. -/
def freq (Δ : ℝ) (a p : X) : ℝ := a ⬝ᵥ q Δ p

theorem measurable_freq (Δ : ℝ) (a : X) : Measurable (freq Δ a) := by
  unfold freq
  simp only [dotProduct]
  apply Finset.measurable_sum
  intro i _
  exact measurable_const.mul ((measurable_pi_apply i).comp (measurable_q Δ))

/-- `U(a, A) f (p) = e^{i a·q(p)} f(Λᵀ p)`, an isometry of `L²`. -/
def iso (Δ : ℝ) (g : PoincareCover) : Lp ℂ 2 meas →ₗᵢ[ℂ] Lp ℂ 2 meas where
  toLinearMap :=
    (phaseL2 (freq Δ g.1) (measurable_freq Δ g.1) 1).toLinearMap.comp
      (Lp.compMeasurePreservingₗ ℂ (Tmap g) (measurePreserving_Tmap g))
  norm_map' f := by
    change ‖phaseL2 (freq Δ g.1) (measurable_freq Δ g.1) 1
        (Lp.compMeasurePreserving (Tmap g) (measurePreserving_Tmap g) f)‖ = ‖f‖
    rw [phaseL2_norm]
    exact Lp.norm_compMeasurePreserving (f : Lp ℂ 2 meas) (measurePreserving_Tmap g)

def U (Δ : ℝ) (g : PoincareCover) : Lp ℂ 2 meas →L[ℂ] Lp ℂ 2 meas := (iso Δ g).toContinuousLinearMap

/-- The defining formula on representatives. -/
theorem U_coeFn (Δ : ℝ) (g : PoincareCover) (f : Lp ℂ 2 meas) :
    U Δ g f =ᵐ[meas] fun p => phaseSymbol (freq Δ g.1) 1 p * f (Tmap g p) := by
  have h1 := phaseL2_coeFn (freq Δ g.1) (measurable_freq Δ g.1) 1
    (Lp.compMeasurePreserving (Tmap g) (measurePreserving_Tmap g) f)
  have h2 := Lp.coeFn_compMeasurePreserving f (measurePreserving_Tmap g)
  filter_upwards [h1, h2] with p hp1 hp2
  change (phaseL2 (freq Δ g.1) (measurable_freq Δ g.1) 1
    (Lp.compMeasurePreserving (Tmap g) (measurePreserving_Tmap g) f)) p = _
  rw [hp1, hp2]
  rfl

theorem Tmap_mul (g k : PoincareCover) (p : X) : Tmap (g * k) p = Tmap k (Tmap g p) := by
  obtain ⟨a, A⟩ := g
  obtain ⟨b, B⟩ := k
  change (sl2c_to_lorentz (A * B)).val.transpose *ᵥ p =
    (sl2c_to_lorentz B).val.transpose *ᵥ ((sl2c_to_lorentz A).val.transpose *ᵥ p)
  rw [map_mul, RestrictedLorentzGroup.mul_val, Matrix.transpose_mul, Matrix.mulVec_mulVec]

theorem freq_mul {Δ : ℝ} (hΔ : 0 < Δ) (g k : PoincareCover) (p : X) :
    freq Δ (g * k).1 p = freq Δ g.1 p + freq Δ k.1 (Tmap g p) := by
  obtain ⟨a, A⟩ := g
  obtain ⟨b, B⟩ := k
  change (a + (sl2c_to_lorentz A).val *ᵥ b) ⬝ᵥ q Δ p =
    a ⬝ᵥ q Δ p + b ⬝ᵥ q Δ ((transposeLorentz (sl2c_to_lorentz A)).val *ᵥ p)
  rw [q_map hΔ, add_dotProduct, transposeLorentz_val, Matrix.dotProduct_mulVec b,
    Matrix.vecMul_transpose]

theorem U_mul {Δ : ℝ} (hΔ : 0 < Δ) (g k : PoincareCover) : U Δ (g * k) = U Δ g * U Δ k := by
  apply ContinuousLinearMap.ext
  intro f
  apply Lp.ext
  have h3 := (measurePreserving_Tmap g).quasiMeasurePreserving.ae_eq_comp (U_coeFn Δ k f)
  filter_upwards [U_coeFn Δ (g * k) f, U_coeFn Δ g (U Δ k f), h3] with p hp1 hp2 hp3
  change _ = (U Δ g (U Δ k f)) p
  rw [hp1, hp2]
  have hp3' : (U Δ k f) (Tmap g p) =
      phaseSymbol (freq Δ k.1) 1 (Tmap g p) * f (Tmap k (Tmap g p)) := hp3
  rw [hp3', Tmap_mul, ← mul_assoc]
  congr 1
  unfold phaseSymbol
  rw [← Complex.exp_add, freq_mul hΔ]
  congr 1
  push_cast
  ring

theorem Tmap_one (p : X) : Tmap 1 p = p := by
  change (sl2c_to_lorentz (1 : SL2C)).val.transpose *ᵥ p = p
  rw [map_one, RestrictedLorentzGroup.one_val, Matrix.transpose_one, Matrix.one_mulVec]

theorem freq_one (Δ : ℝ) (p : X) : freq Δ (1 : PoincareCover).1 p = 0 := by
  change (0 : X) ⬝ᵥ q Δ p = 0
  exact zero_dotProduct _

theorem U_one (Δ : ℝ) : U Δ 1 = 1 := by
  apply ContinuousLinearMap.ext
  intro f
  apply Lp.ext
  filter_upwards [U_coeFn Δ 1 f] with p hp
  have hph : phaseSymbol (freq Δ (1 : PoincareCover).1) 1 p = 1 := by
    unfold phaseSymbol
    rw [freq_one]
    simp
  rw [hp, Tmap_one, hph, one_mul]
  rfl

theorem U_inner (Δ : ℝ) (g : PoincareCover) (x y : Lp ℂ 2 meas) :
    inner ℂ (U Δ g x) (U Δ g y) = inner ℂ x y :=
  (iso Δ g).inner_map_map x y

#print axioms U_mul
#print axioms U_one

end WightmanTie.ZeroMomentumModel
end PhysProof
