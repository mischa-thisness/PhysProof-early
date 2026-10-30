import PhysProof.Physics.QFT.Axioms.PoincareGroup
import Mathlib.Analysis.InnerProductSpace.Calculus
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.MeasureTheory.Function.Jacobian
import PhysProof.Util.AssertPureKernel

/-!
# Lorentz invariance of the positive massive shell

The shell map is the actual spatial part of a proper orthochronous Lorentz
transformation of `(sqrt(‖p‖² + m²), p)`. Its Jacobian compensates the density
`1 / (2 * sqrt(‖p‖² + m²))`. This construction is independent of scalar-field
representation data and of spectral or generator assumptions.
-/

noncomputable section
open Matrix MeasureTheory
open scoped BigOperators ENNReal

namespace PhysProof.MassShellLorentz

abbrev Momentum := EuclideanSpace ℝ (Fin 3)
abbrev FourMomentum := EuclideanSpace ℝ (Fin 4)

@[simp] private theorem cons_two (a : ℝ) (v : Fin 3 → ℝ) :
    (Fin.cons a v : Fin 4 → ℝ) 2 = v 1 := rfl
@[simp] private theorem cons_three (a : ℝ) (v : Fin 3 → ℝ) :
    (Fin.cons a v : Fin 4 → ℝ) 3 = v 2 := rfl

/-- Positive mass-shell energy. -/
def energy (m : ℝ) (p : Momentum) : ℝ := Real.sqrt (‖p‖ ^ 2 + m ^ 2)

theorem energy_pos {m : ℝ} (hm : 0 < m) (p : Momentum) : 0 < energy m p := by
  unfold energy
  positivity

theorem energy_sq {m : ℝ} (_hm : 0 < m) (p : Momentum) :
    energy m p ^ 2 = ‖p‖ ^ 2 + m ^ 2 := Real.sq_sqrt (by positivity)

@[simp] theorem energy_zero {m : ℝ} (hm : 0 < m) : energy m 0 = m := by
  simp [energy, Real.sqrt_sq hm.le]

theorem energy_contDiff {m : ℝ} (hm : 0 < m) : ContDiff ℝ 1 (energy m) := by
  exact ((contDiff_norm_sq ℝ).add contDiff_const).sqrt (fun p => by positivity)

/-- The positive mass-shell embedding, with time coordinate first. -/
def shell (m : ℝ) (p : Momentum) : FourMomentum :=
  WithLp.toLp 2 (Fin.cons (energy m p) (WithLp.ofLp p))

@[simp] theorem shell_zero (m : ℝ) (p : Momentum) : shell m p 0 = energy m p := rfl
@[simp] theorem shell_succ (m : ℝ) (p : Momentum) (i : Fin 3) :
    shell m p i.succ = p i := rfl

/-- Spatial part of a four-vector. -/
def spatial (x : FourMomentum) : Momentum := WithLp.toLp 2 (fun i => x i.succ)

@[simp] theorem spatial_shell (m : ℝ) (p : Momentum) : spatial (shell m p) = p := rfl

theorem shell_injective (m : ℝ) : Function.Injective (shell m) :=
  Function.LeftInverse.injective (spatial_shell m)

/-- The Lorentz matrix also preserves the metric in the transposed order. -/
theorem lorentz_transpose_metric (Λ : RestrictedLorentzGroup) :
    Λ.val * minkowskiMetric * Λ.val.transpose = minkowskiMetric := by
  have h : (Λ.val.transpose * minkowskiMetric) * (Λ.val * minkowskiMetric) = 1 := by
    rw [← mul_assoc, Λ.property.1, minkowskiMetric_sq_eq_one]
  have h' := mul_eq_one_comm.mp h
  calc
    Λ.val * minkowskiMetric * Λ.val.transpose =
        ((Λ.val * minkowskiMetric) * (Λ.val.transpose * minkowskiMetric)) *
          minkowskiMetric := by simp only [mul_assoc, minkowskiMetric_sq_eq_one, mul_one]
    _ = minkowskiMetric := by rw [h', one_mul]

/-- Transpose stays in the proper orthochronous Lorentz group. -/
def transposeLorentz (Λ : RestrictedLorentzGroup) : RestrictedLorentzGroup :=
  ⟨Λ.val.transpose, by
    simpa only [transpose_transpose, det_transpose, transpose_apply] using
      And.intro (lorentz_transpose_metric Λ) Λ.property.2⟩

@[simp] theorem transposeLorentz_val (Λ : RestrictedLorentzGroup) :
    (transposeLorentz Λ).val = Λ.val.transpose := rfl

/-- The actual induced transformation of spatial momentum. -/
def shellMap (m : ℝ) (Λ : RestrictedLorentzGroup) (p : Momentum) : Momentum :=
  spatial (Matrix.toEuclideanLin Λ.val (shell m p))

@[simp] theorem shellMap_apply (m : ℝ) (Λ : RestrictedLorentzGroup)
    (p : Momentum) (i : Fin 3) :
    shellMap m Λ p i = (Λ.val *ᵥ WithLp.ofLp (shell m p)) i.succ := rfl

private theorem norm_sq_coordinates (p : Momentum) :
    ‖p‖ ^ 2 = p 0 ^ 2 + p 1 ^ 2 + p 2 ^ 2 := by
  rw [EuclideanSpace.norm_sq_eq]
  simp [Fin.sum_univ_three, Real.norm_eq_abs, sq_abs]

private theorem metric_pair (x y : Fin 4 → ℝ) :
    dotProduct x (minkowskiMetric *ᵥ y) =
      -x 0 * y 0 + x 1 * y 1 + x 2 * y 2 + x 3 * y 3 := by
  simp [minkowskiMetric, dotProduct, Matrix.mulVec, diagonal_apply, Fin.sum_univ_four]

/-- Lorentz preservation as a bilinear identity on arbitrary vectors. -/
theorem preserves_metric_pair (Λ : RestrictedLorentzGroup) (x y : Fin 4 → ℝ) :
    dotProduct (Λ.val *ᵥ x) (minkowskiMetric *ᵥ (Λ.val *ᵥ y)) =
      dotProduct x (minkowskiMetric *ᵥ y) := by
  calc
    _ = dotProduct x ((Λ.val.transpose * minkowskiMetric * Λ.val) *ᵥ y) := by
      symm
      rw [← mulVec_mulVec, ← mulVec_mulVec, dotProduct_mulVec x Λ.val.transpose,
        vecMul_transpose]
    _ = _ := by rw [Λ.property.1]

private theorem time_sq (m : ℝ) (hm : 0 < m) (Λ : RestrictedLorentzGroup)
    (p : Momentum) :
    (Λ.val *ᵥ WithLp.ofLp (shell m p)) 0 ^ 2 =
      energy m (shellMap m Λ p) ^ 2 := by
  have h := preserves_metric_pair Λ (WithLp.ofLp (shell m p))
    (WithLp.ofLp (shell m p))
  rw [metric_pair, metric_pair] at h
  have hp := energy_sq hm p
  have hq := energy_sq hm (shellMap m Λ p)
  rw [norm_sq_coordinates] at hp hq
  simp only [shell, WithLp.ofLp_toLp, Fin.cons] at h
  change -(Λ.val *ᵥ WithLp.ofLp (shell m p)) 0 *
    (Λ.val *ᵥ WithLp.ofLp (shell m p)) 0 +
    (Λ.val *ᵥ WithLp.ofLp (shell m p)) 1 * (Λ.val *ᵥ WithLp.ofLp (shell m p)) 1 +
    (Λ.val *ᵥ WithLp.ofLp (shell m p)) 2 * (Λ.val *ᵥ WithLp.ofLp (shell m p)) 2 +
    (Λ.val *ᵥ WithLp.ofLp (shell m p)) 3 * (Λ.val *ᵥ WithLp.ofLp (shell m p)) 3 =
    -energy m p * energy m p + p 0 * p 0 + p 1 * p 1 + p 2 * p 2 at h
  simp only [shellMap_apply] at hq
  change energy m (shellMap m Λ p) ^ 2 =
    (Λ.val *ᵥ WithLp.ofLp (shell m p)) 1 ^ 2 +
    (Λ.val *ᵥ WithLp.ofLp (shell m p)) 2 ^ 2 +
    (Λ.val *ᵥ WithLp.ofLp (shell m p)) 3 ^ 2 + m ^ 2 at hq
  nlinarith

/-- The time component of every transformed positive massive vector is positive. -/
theorem transformed_time_pos (m : ℝ) (hm : 0 < m) (Λ : RestrictedLorentzGroup)
    (p : Momentum) : 0 < (Λ.val *ᵥ WithLp.ofLp (shell m p)) 0 := by
  have hrow := congr_fun (congr_fun (lorentz_transpose_metric Λ) 0) 0
  simp only [Matrix.mul_apply, transpose_apply, minkowskiMetric, diagonal_apply,
    Fin.sum_univ_four] at hrow
  simp (config := { decide := true }) only [Fin.isValue, if_true, if_false] at hrow
  have he := energy_sq hm p
  rw [norm_sq_coordinates] at he
  have hcs : (Λ.val 0 1 * p 0 + Λ.val 0 2 * p 1 + Λ.val 0 3 * p 2) ^ 2 ≤
      (Λ.val 0 1 ^ 2 + Λ.val 0 2 ^ 2 + Λ.val 0 3 ^ 2) *
        (p 0 ^ 2 + p 1 ^ 2 + p 2 ^ 2) := by
    nlinarith [sq_nonneg (Λ.val 0 1 * p 1 - Λ.val 0 2 * p 0),
      sq_nonneg (Λ.val 0 1 * p 2 - Λ.val 0 3 * p 0),
      sq_nonneg (Λ.val 0 2 * p 2 - Λ.val 0 3 * p 1)]
  have ha := Λ.property.2.2
  have hep := energy_pos hm p
  have hstrict : (Λ.val 0 1 * p 0 + Λ.val 0 2 * p 1 + Λ.val 0 3 * p 2) ^ 2 <
      (Λ.val 0 0 * energy m p) ^ 2 := by
    have hm2 : 0 < m ^ 2 := sq_pos_of_pos hm
    have hr : 0 ≤ Λ.val 0 1 ^ 2 + Λ.val 0 2 ^ 2 + Λ.val 0 3 ^ 2 := by positivity
    nlinarith [mul_nonneg hr (sq_nonneg m), sq_nonneg (p 0), sq_nonneg (p 1),
      sq_nonneg (p 2), sq_nonneg (energy m p)]
  change 0 < ∑ j : Fin 4, Λ.val 0 j * shell m p j
  simp only [Fin.sum_univ_four, shell_zero]
  change 0 < Λ.val 0 0 * energy m p + Λ.val 0 1 * p 0 +
    Λ.val 0 2 * p 1 + Λ.val 0 3 * p 2
  nlinarith [mul_pos ha hep]

/-- The transformed four-vector lies on the same positive shell. -/
theorem shell_shellMap (m : ℝ) (hm : 0 < m) (Λ : RestrictedLorentzGroup)
    (p : Momentum) :
    shell m (shellMap m Λ p) = Matrix.toEuclideanLin Λ.val (shell m p) := by
  ext i
  refine Fin.cases ?_ (fun j => rfl) i
  change energy m (shellMap m Λ p) = (Λ.val *ᵥ WithLp.ofLp (shell m p)) 0
  nlinarith [time_sq m hm Λ p, transformed_time_pos m hm Λ p,
    energy_pos hm (shellMap m Λ p)]

/-- Positive-shell transformations respect multiplication. -/
theorem shellMap_mul (m : ℝ) (hm : 0 < m) (Λ Γ : RestrictedLorentzGroup)
    (p : Momentum) : shellMap m (Λ * Γ) p = shellMap m Λ (shellMap m Γ p) := by
  apply shell_injective m
  simp only [shell_shellMap m hm, RestrictedLorentzGroup.mul_val]
  apply WithLp.ofLp_injective 2
  exact (Matrix.mulVec_mulVec (WithLp.ofLp (shell m p)) Λ.val Γ.val).symm

@[simp] theorem shellMap_one (m : ℝ) (p : Momentum) : shellMap m 1 p = p := by
  change spatial (WithLp.toLp 2 ((1 : Matrix (Fin 4) (Fin 4) ℝ) *ᵥ
    WithLp.ofLp (shell m p))) = p
  simp only [Matrix.one_mulVec, WithLp.toLp_ofLp, spatial_shell]

@[simp] theorem shellMap_inv (m : ℝ) (hm : 0 < m) (Λ : RestrictedLorentzGroup)
    (p : Momentum) : shellMap m Λ⁻¹ (shellMap m Λ p) = p := by
  rw [← shellMap_mul m hm, inv_mul_cancel, shellMap_one]

/-- The familiar metric formula for the inverse Lorentz matrix. -/
theorem lorentz_inv (Λ : RestrictedLorentzGroup) :
    Λ.val⁻¹ = minkowskiMetric * Λ.val.transpose * minkowskiMetric := by
  apply Matrix.inv_eq_left_inv
  calc
    _ = minkowskiMetric * (Λ.val.transpose * minkowskiMetric * Λ.val) := by
      simp only [mul_assoc]
    _ = 1 := by rw [Λ.property.1, minkowskiMetric_sq_eq_one]

private def shear (v : Fin 3 → ℝ) : Matrix (Fin 4) (Fin 4) ℝ :=
  Matrix.updateRow 1 0 (Fin.cons 1 v)

private theorem shear_det (v : Fin 3 → ℝ) : (shear v).det = 1 := by
  have h := Matrix.det_updateRow_sum (1 : Matrix (Fin 4) (Fin 4) ℝ) 0 (Fin.cons 1 v)
  have hs : (∑ k : Fin 4, ((Fin.cons 1 v : Fin 4 → ℝ) k) • (1 : Matrix (Fin 4) (Fin 4) ℝ) k) =
      Fin.cons 1 v := by
    ext j
    simp [Finset.sum_apply, Matrix.one_apply, Pi.smul_apply]
  rw [hs] at h
  simpa only [shear, Fin.cons_zero, det_one, smul_eq_mul, one_mul] using h

private theorem shear_inverse (v : Fin 3 → ℝ) : (shear v)⁻¹ = shear (-v) := by
  apply Matrix.inv_eq_left_inv
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [shear, Matrix.updateRow, Function.update, Matrix.mul_apply, Matrix.one_apply,
      Fin.sum_univ_four]

/-- Matrix of the spatial derivative. -/
def jacobianMatrix (m : ℝ) (Λ : RestrictedLorentzGroup) (p : Momentum) :
    Matrix (Fin 3) (Fin 3) ℝ :=
  fun i j => Λ.val i.succ j.succ + Λ.val i.succ 0 * (p j / energy m p)

private theorem jacobianMatrix_eq_minor (m : ℝ) (Λ : RestrictedLorentzGroup)
    (p : Momentum) : jacobianMatrix m Λ p =
      (Λ.val * shear (fun j => p j / energy m p)).submatrix Fin.succ Fin.succ := by
  ext i j
  simp [jacobianMatrix, shear, submatrix_apply, Matrix.mul_apply, Fin.sum_univ_succ,
    Matrix.updateRow, Function.update, Matrix.one_apply, add_comm]

private theorem det_minor_eq_inv_entry (A : Matrix (Fin 4) (Fin 4) ℝ)
    (hA : A.det = 1) : (A.submatrix Fin.succ Fin.succ).det = A⁻¹ 0 0 := by
  rw [Matrix.inv_def, hA]
  simpa using (Matrix.adjugate_fin_succ_eq_det_submatrix A 0 0).symm

/-- Exact positive Jacobian of the shell transformation. -/
theorem jacobianMatrix_det (m : ℝ) (hm : 0 < m) (Λ : RestrictedLorentzGroup)
    (p : Momentum) : (jacobianMatrix m Λ p).det =
      energy m (shellMap m Λ p) / energy m p := by
  rw [jacobianMatrix_eq_minor, det_minor_eq_inv_entry _ (by
    rw [Matrix.det_mul, shear_det, Λ.property.2.1, one_mul])]
  rw [Matrix.mul_inv_rev, shear_inverse, lorentz_inv]
  have ht := congrArg (fun x : FourMomentum => x 0) (shell_shellMap m hm Λ p)
  change energy m (shellMap m Λ p) = ∑ j : Fin 4, Λ.val 0 j * shell m p j at ht
  simp only [Fin.sum_univ_four, shell_zero] at ht
  change energy m (shellMap m Λ p) = Λ.val 0 0 * energy m p +
    Λ.val 0 1 * p 0 + Λ.val 0 2 * p 1 + Λ.val 0 3 * p 2 at ht
  rw [ht]
  simp (config := { decide := true }) [Matrix.mul_apply, shear, Matrix.updateRow,
    Function.update, minkowskiMetric, Matrix.diagonal_apply,
    Fin.sum_univ_four]
  field_simp [ne_of_gt (energy_pos hm p)]
  ring

/-- Continuous linear derivative of the shell momentum map. -/
def jacobian (m : ℝ) (Λ : RestrictedLorentzGroup) (p : Momentum) :
    Momentum →L[ℝ] Momentum := (Matrix.toEuclideanLin (jacobianMatrix m Λ p)).toContinuousLinearMap

private theorem energy_hasFDerivAt (m : ℝ) (hm : 0 < m) (p : Momentum) :
    HasFDerivAt (energy m) ((energy m p)⁻¹ • innerSL ℝ p) p := by
  have h := ((hasStrictFDerivAt_norm_sq p).hasFDerivAt.add_const (m ^ 2)).sqrt
    (by positivity : ‖p‖ ^ 2 + m ^ 2 ≠ 0)
  convert h using 1 <;> try rfl
  ext x
  simp only [energy, ContinuousLinearMap.smul_apply, smul_eq_mul]
  field_simp
  ring

private theorem shellMap_expansion (m : ℝ) (Λ : RestrictedLorentzGroup) (p : Momentum) :
    shellMap m Λ p = Matrix.toEuclideanLin (Λ.val.submatrix Fin.succ Fin.succ) p +
      energy m p • WithLp.toLp 2 (fun i : Fin 3 => Λ.val i.succ 0) := by
  ext i
  change (∑ j : Fin 4, Λ.val i.succ j * shell m p j) =
    (∑ j : Fin 3, Λ.val i.succ j.succ * p j) + energy m p * Λ.val i.succ 0
  rw [Fin.sum_univ_succ]
  simp only [shell_zero, shell_succ]
  ring

/-- The shell map has the stated derivative at every momentum. -/
theorem shellMap_hasFDerivAt (m : ℝ) (hm : 0 < m) (Λ : RestrictedLorentzGroup)
    (p : Momentum) : HasFDerivAt (shellMap m Λ) (jacobian m Λ p) p := by
  let L := (Matrix.toEuclideanLin (Λ.val.submatrix Fin.succ Fin.succ)).toContinuousLinearMap
  have h := L.hasFDerivAt.add ((energy_hasFDerivAt m hm p).smul_const
    (WithLp.toLp 2 (fun i : Fin 3 => Λ.val i.succ 0)))
  have heq : jacobian m Λ p = L + ((energy m p)⁻¹ • innerSL ℝ p).smulRight
      (WithLp.toLp 2 (fun i : Fin 3 => Λ.val i.succ 0)) := by
    ext x i
    change (∑ j : Fin 3, (Λ.val i.succ j.succ + Λ.val i.succ 0 *
        (p j / energy m p)) * x j) =
      (∑ j : Fin 3, Λ.val i.succ j.succ * x j) +
        ((energy m p)⁻¹ * inner ℝ p x) * Λ.val i.succ 0
    change (∑ j : Fin 3, (Λ.val i.succ j.succ + Λ.val i.succ 0 *
        (p j / energy m p)) * x j) =
      (∑ j : Fin 3, Λ.val i.succ j.succ * x j) +
        ((energy m p)⁻¹ * (∑ j : Fin 3, x j * p j)) * Λ.val i.succ 0
    simp only [Fin.sum_univ_three]
    ring
  rw [heq]
  have hfun : shellMap m Λ = fun x => L x +
      energy m x • WithLp.toLp 2 (fun i : Fin 3 => Λ.val i.succ 0) :=
    funext (shellMap_expansion m Λ)
  rw [hfun]
  exact h

theorem jacobian_det (m : ℝ) (hm : 0 < m) (Λ : RestrictedLorentzGroup)
    (p : Momentum) : (jacobian m Λ p).det = energy m (shellMap m Λ p) / energy m p := by
  change LinearMap.det (Matrix.toEuclideanLin (jacobianMatrix m Λ p)) = _
  rw [Matrix.toEuclideanLin_eq_toLin_orthonormal, LinearMap.det_toLin]
  exact jacobianMatrix_det m hm Λ p

/-- The induced shell transformation is a homeomorphism. -/
def shellHomeomorph (m : ℝ) (hm : 0 < m) (Λ : RestrictedLorentzGroup) :
    Momentum ≃ₜ Momentum where
  toFun := shellMap m Λ
  invFun := shellMap m Λ⁻¹
  left_inv := shellMap_inv m hm Λ
  right_inv p := by simpa only [inv_inv] using shellMap_inv m hm Λ⁻¹ p
  continuous_toFun := continuous_iff_continuousAt.mpr
    (fun p => (shellMap_hasFDerivAt m hm Λ p).continuousAt)
  continuous_invFun := continuous_iff_continuousAt.mpr
    (fun p => (shellMap_hasFDerivAt m hm Λ⁻¹ p).continuousAt)

/-- The actual Lorentz-invariant massive measure. -/
def measure (m : ℝ) : Measure Momentum :=
  volume.withDensity (fun p => ENNReal.ofReal (1 / (2 * energy m p)))

/-- Lorentz transformations preserve the massive shell measure. -/
theorem measurePreserving_shellMap (m : ℝ) (hm : 0 < m) (Λ : RestrictedLorentzGroup) :
    MeasurePreserving (shellMap m Λ) (measure m) (measure m) := by
  let e := shellHomeomorph m hm Λ
  have hmeas : Measurable (shellMap m Λ) := e.continuous.measurable
  refine ⟨hmeas, Measure.ext fun s hs => ?_⟩
  rw [Measure.map_apply hmeas hs]
  change (volume.withDensity (fun p => ENNReal.ofReal (1 / (2 * energy m p))))
      (shellMap m Λ ⁻¹' s) =
    (volume.withDensity (fun p => ENNReal.ofReal (1 / (2 * energy m p)))) s
  rw [withDensity_apply _ (hmeas hs), withDensity_apply _ hs]
  have h := lintegral_image_eq_lintegral_abs_det_fderiv_mul volume
    (hmeas hs)
    (fun p (_ : p ∈ shellMap m Λ ⁻¹' s) =>
      (shellMap_hasFDerivAt m hm Λ p).hasFDerivWithinAt)
    e.injective.injOn (fun p => ENNReal.ofReal (1 / (2 * energy m p)))
  have himage : shellMap m Λ '' (shellMap m Λ ⁻¹' s) = s :=
    Set.image_preimage_eq s e.surjective
  rw [himage] at h
  rw [h]
  apply lintegral_congr
  intro p
  rw [jacobian_det m hm, abs_of_pos (div_pos (energy_pos hm _) (energy_pos hm _)),
    ← ENNReal.ofReal_mul (div_nonneg (energy_pos hm _).le (energy_pos hm _).le)]
  congr 1
  field_simp [ne_of_gt (energy_pos hm p), ne_of_gt (energy_pos hm (shellMap m Λ p))]

/-! ### Nontrivial rational-boost controls -/

/-- A genuine boost of rapidity with cosh = 5/3 and sinh = 4/3. -/
private def rationalBoost : RestrictedLorentzGroup :=
  ⟨!![5/3, 4/3, 0, 0; 4/3, 5/3, 0, 0; 0, 0, 1, 0; 0, 0, 0, 1], by
    refine ⟨?_, ?_, by norm_num⟩
    · ext i j
      fin_cases i <;> fin_cases j <;>
        norm_num [Matrix.mul_apply, minkowskiMetric, Matrix.diagonal_apply,
          Fin.sum_univ_succ, Matrix.cons_val_succ, Matrix.cons_val_zero,
          Matrix.cons_val_fin_one]
    · rw [Matrix.det_succ_row_zero]
      norm_num [Fin.sum_univ_succ, Matrix.det_fin_three, Matrix.submatrix_apply, Fin.succAbove,
        Matrix.cons_val_succ, Matrix.cons_val_zero, Matrix.cons_val_fin_one,
          Matrix.cons_val_two, Matrix.cons_val_three,
        Matrix.head_cons, Matrix.tail_cons, Fin.ext_iff]⟩

/-- The boost moves the mass-three rest vector to momentum `(4,0,0)`. -/
private theorem rationalBoost_rest :
    shellMap 3 rationalBoost 0 = WithLp.toLp 2 ![4, 0, 0] := by
  ext i
  change (rationalBoost.val *ᵥ WithLp.ofLp (shell 3 0)) i.succ = ![4, 0, 0] i
  fin_cases i <;>
    norm_num [shellMap_apply, rationalBoost, Matrix.mulVec, dotProduct,
      Fin.sum_univ_succ, shell, energy, Matrix.cons_val_succ, Matrix.cons_val_zero,
      Matrix.cons_val_fin_one, Matrix.cons_val_two, Matrix.cons_val_three,
        Matrix.head_cons, Matrix.tail_cons, Fin.ext_iff]

/-- Its Jacobian is genuinely not the Euclidean volume-preserving value one. -/
private theorem rationalBoost_jacobian :
    (jacobian 3 rationalBoost 0).det = 5 / 3 := by
  rw [jacobian_det 3 (by norm_num), rationalBoost_rest, energy_zero (by norm_num)]
  norm_num [energy, norm_sq_coordinates, Matrix.cons_val_succ, Matrix.cons_val_zero,
    Matrix.cons_val_fin_one, Matrix.cons_val_two, Matrix.cons_val_three,
        Matrix.head_cons, Matrix.tail_cons, Fin.ext_iff]

example : shellMap 3 rationalBoost 0 ≠ 0 := by
  rw [rationalBoost_rest]
  intro h
  have := congrArg (fun p : Momentum => p 0) h
  norm_num at this

example : MeasurePreserving (shellMap 3 rationalBoost) (measure 3) (measure 3) :=
  measurePreserving_shellMap 3 (by norm_num) rationalBoost

example (m : ℝ) (p : Momentum) : shellMap m 1 p = p := shellMap_one m p

#check transposeLorentz
#check shell_shellMap
#check shellHomeomorph
#check measurePreserving_shellMap
#print axioms measurePreserving_shellMap
assert_pure_kernel transposeLorentz
assert_pure_kernel lorentz_transpose_metric
assert_pure_kernel preserves_metric_pair
assert_pure_kernel transformed_time_pos
assert_pure_kernel shell_shellMap
assert_pure_kernel shellMap_mul
assert_pure_kernel shellMap_inv
assert_pure_kernel shellHomeomorph
assert_pure_kernel jacobianMatrix_det
assert_pure_kernel shellMap_hasFDerivAt
assert_pure_kernel measurePreserving_shellMap
assert_pure_kernel rationalBoost_rest
assert_pure_kernel rationalBoost_jacobian

end PhysProof.MassShellLorentz
