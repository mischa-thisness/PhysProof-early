import PhysProof.Analysis.ComplexAnalysis.UniformStripFourierExtension
import PhysProof.Physics.QFT.FreeField.FreeScalarLocalityNeighborhood

/-!
# Joint local Fourier continuation of actual free-scalar covariance

The bounded-region geometry earns the one-variable input to the Fourier construction.
The domain is a fixed smaller polystrip in a nondegenerate sine chart. Its exact bound
is the actual product of operator norms. Ambient chart inversion, matching to the original
open tubes, and global geometry-independent HK propagation remain separate obligations.
-/

noncomputable section
open Set Complex Metric
open scoped Topology

namespace PhysProof.FreeScalarLocalityFourierExtension
open BoseFockSpace FreeScalarVacuumAlgebraNet FreeScalarFutureTubeCorrelation
open FreeScalarLocalityNeighborhood FreeScalarTubeBoundaryGluing
open UniformStripFourierExtension

/-- Normalized torus sine, defined without choosing a quotient representative. -/
def torusSine (t : UnitAddCircle) : ℝ := (fourier 1 t).im

theorem continuous_torusSine : Continuous torusSine :=
  Complex.continuous_im.comp (fourier 1).continuous

theorem torusSine_real (t : ℝ) : torusSine (t : UnitAddCircle) = Real.sin (2 * Real.pi * t) := by
  rw [torusSine, fourier_coe_apply]
  simp only [Int.cast_one, mul_one, Complex.ofReal_one, div_one]
  rw [show (2 * Real.pi * I * (t : ℂ)) = ((2 * Real.pi * t : ℝ) : ℂ) * I by push_cast; ring,
    Complex.exp_mul_I]
  simp

theorem abs_torusSine_le (t : UnitAddCircle) : |torusSine t| ≤ 1 := by
  simpa [torusSine, fourier_apply] using Complex.abs_im_le_norm (fourier 1 t)

/-- Real chart in the four earned independent timelike directions. -/
def chart (a : ℝ) (θ : UnitAddTorus (Fin 4)) : MinkowskiSpace :=
  ∑ i, (a * torusSine (θ i)) • direction i

def partialChart (a : ℝ) (i : Fin 4) (θ : UnitAddTorus (Fin 3)) : MinkowskiSpace :=
  ∑ j, (a * torusSine (θ j)) • direction (i.succAbove j)

theorem continuous_chart (a : ℝ) : Continuous (chart a) := by
  apply continuous_finset_sum
  intro i _
  exact (continuous_const.mul (continuous_torusSine.comp (continuous_apply i))).smul
    continuous_const

theorem chart_insertNth (a : ℝ) (i : Fin 4) (t : UnitAddCircle)
    (θ : UnitAddTorus (Fin 3)) :
    chart a (i.insertNth t θ) = partialChart a i θ + (a * torusSine t) • direction i := by
  unfold chart partialChart
  rw [Fin.sum_univ_succAbove _ i]
  simp [add_comm]

theorem norm_partialChart_le (a : ℝ) (i : Fin 4) (θ : UnitAddTorus (Fin 3)) :
    ‖partialChart a i θ‖ ≤ 3 * |a| := by
  calc
    _ ≤ ∑ j : Fin 3, ‖(a * torusSine (θ j)) • direction (i.succAbove j)‖ := norm_sum_le _ _
    _ ≤ ∑ _j : Fin 3, |a| := by
      apply Finset.sum_le_sum
      intro j _
      rw [norm_smul, Real.norm_eq_abs, abs_mul, norm_direction, mul_one]
      exact mul_le_of_le_one_right (abs_nonneg a) (abs_torusSine_le _)
    _ = _ := by simp

/-- A fixed numerical strip, independent of the operator pair and region sizes. -/
def stripWidth : ℝ := Real.log 2 / (2 * Real.pi)

theorem stripWidth_pos : 0 < stripWidth := by
  unfold stripWidth
  exact div_pos (Real.log_pos (by norm_num)) (by positivity)

/-- A coarse sine bound with a strict margin inside the earned locality collar. -/
theorem norm_sin_le_two {w : ℂ} (hw : w ∈ closedStrip stripWidth) :
    ‖Complex.sin (2 * Real.pi * w)‖ ≤ 2 := by
  have harg : |(2 * Real.pi * w).im| ≤ Real.log 2 := by
    have h := (le_div_iff₀ (show 0 < 2 * Real.pi by positivity)).mp hw
    simpa [stripWidth, mul_im, abs_mul, abs_of_pos Real.pi_pos, mul_comm] using h
  have hplus : ‖Complex.exp ((2 * Real.pi * w) * I)‖ ≤ 2 := by
    rw [Complex.norm_exp]
    calc
      _ ≤ Real.exp (Real.log 2) := Real.exp_le_exp.mpr (by
        simpa only [Complex.mul_I_re] using (neg_le.mpr (abs_le.mp harg).1))
      _ = 2 := Real.exp_log (by norm_num)
  have hminus : ‖Complex.exp (-(2 * Real.pi * w) * I)‖ ≤ 2 := by
    rw [Complex.norm_exp]
    calc
      _ ≤ Real.exp (Real.log 2) := Real.exp_le_exp.mpr (by simpa using (abs_le.mp harg).2)
      _ = 2 := Real.exp_log (by norm_num)
  rw [Complex.sin, norm_div, norm_mul, Complex.norm_I, mul_one]
  norm_num only [Complex.norm_ofNat]
  have h := norm_sub_le (Complex.exp (-(2 * Real.pi * w) * I))
    (Complex.exp ((2 * Real.pi * w) * I))
  linarith

theorem sine_periodic (a : ℝ) : Function.Periodic
    (fun w : ℂ => (a : ℂ) * Complex.sin (2 * Real.pi * w)) 1 := by
  intro w
  change (a : ℂ) * Complex.sin (2 * Real.pi * (w + 1)) =
    (a : ℂ) * Complex.sin (2 * Real.pi * w)
  rw [show (2 * (Real.pi : ℂ) * (w + 1)) = 2 * Real.pi * w + 2 * Real.pi by ring,
    Complex.sin_add_two_pi]

/-- The real chart takes values in the already constructed closed future tube. -/
def realTubeChart (a : ℝ) : C(UnitAddTorus (Fin 4), closedFutureTube) where
  toFun θ := ⟨ofRealSpace (chart a θ), ofRealSpace_mem _⟩
  continuous_toFun := by
    apply Continuous.subtype_mk
    apply continuous_pi
    intro i
    exact Complex.continuous_ofReal.comp ((continuous_apply i).comp (continuous_chart a))

variable (m : ℝ) (hm : 0 < m)

/-- Actual real boundary data, through the public translation representation and vacuum. -/
def boundary (A B : globalAlgebra m hm) (a : ℝ) : C(UnitAddTorus (Fin 4), ℂ) :=
  (⟨fun z : closedFutureTube => observableCorrelation m hm A B z,
    continuous_observableCorrelation m hm A B⟩ : C(closedFutureTube, ℂ)).comp (realTubeChart a)

theorem boundary_real (A B : globalAlgebra m hm) (a : ℝ) (θ : UnitAddTorus (Fin 4)) :
    boundary m hm A B a θ = vacuumState m hm
      (A * action m hm (chart a θ, 1) B) - vacuumState m hm A * vacuumState m hm B :=
  observableCorrelation_real m hm A B (chart a θ)

/-- The actual bounded-region collars earn every one-variable strip hypothesis. -/
theorem hasStripSlices_boundary {O V : Set MinkowskiSpace} {d M : ℝ}
    (hd : 0 < d) (hM : 0 ≤ M)
    (hsep : ∀ x ∈ O, ∀ y ∈ V, d ^ 2 ≤ lorentzInner (x - y) (x - y))
    (hbound : ∀ x ∈ O, ∀ y ∈ V, ‖y - x‖ ≤ M)
    (A : regionAlgebra m hm O) (B : regionAlgebra m hm V) :
    HasStripSlices (boundary m hm (embed m hm O A) (embed m hm V B)
      (neighborhoodRadius d M / 16)) stripWidth
      (‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
       ‖(B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖) := by
  let ρ := neighborhoodRadius d M
  let a := ρ / 16
  have hρ : 0 < ρ := neighborhoodRadius_pos hd hM
  have ha : 0 < a := by dsimp [a]; positivity
  intro i θ
  let x := partialChart a i θ
  have hx : x ∈ closedBall (0 : MinkowskiSpace) (ρ / 4) := by
    rw [mem_closedBall_zero_iff]
    have h := norm_partialChart_le a i θ
    rw [abs_of_pos ha] at h
    dsimp [x, a] at *
    linarith
  let S : ℂ → ℂ := fun w => (a : ℂ) * Complex.sin (2 * Real.pi * w)
  have hSdiff : Differentiable ℂ S := by dsimp [S]; fun_prop
  have hSmem (w : ℂ) (hw : w ∈ closedStrip stripWidth) :
      S w ∈ RealAxisGluing.collarDomain (3 * ρ / 4) := by
    apply ball_subset_collarDomain
    rw [mem_ball_zero_iff]
    have hnorm : ‖S w‖ ≤ a * 2 := by
      change ‖(a : ℂ) * Complex.sin (2 * Real.pi * w)‖ ≤ a * 2
      rw [norm_mul, Complex.norm_real, Real.norm_eq_abs, abs_of_pos ha]
      exact mul_le_mul_of_nonneg_left (norm_sin_le_two hw) ha.le
    dsimp [a] at hnorm
    linarith
  refine ⟨fun w => gluedSlice m hm (embed m hm O A) (embed m hm V B) x (direction i) (S w),
    ?_, ?_, ?_, ?_⟩
  · intro w
    exact congrArg (gluedSlice m hm (embed m hm O A) (embed m hm V B) x (direction i))
      (sine_periodic a w)
  · intro w hw
    exact (analyticOnNhd_neighborhood_slice m hm hd hM hsep hbound hx i A B
      (S w) (hSmem w hw)).comp (hSdiff.analyticAt w)
  · intro w _
    exact norm_local_gluedSlice_le m hm O V A B x (direction_future i) (S w)
  · intro t
    have hs : S (t : ℂ) = ((a * Real.sin (2 * Real.pi * t) : ℝ) : ℂ) := by
      simp [S, ofReal_mul, ofReal_sin]
    rw [hs, gluedSlice_real, boundary_real, chart_insertNth, torusSine_real]
    rfl

assert_pure_kernel torusSine
assert_pure_kernel continuous_torusSine
assert_pure_kernel torusSine_real
assert_pure_kernel abs_torusSine_le
assert_pure_kernel chart
assert_pure_kernel partialChart
assert_pure_kernel continuous_chart
assert_pure_kernel chart_insertNth
assert_pure_kernel norm_partialChart_le
assert_pure_kernel stripWidth
assert_pure_kernel stripWidth_pos
assert_pure_kernel norm_sin_le_two
assert_pure_kernel sine_periodic
assert_pure_kernel realTubeChart
assert_pure_kernel boundary
assert_pure_kernel boundary_real
assert_pure_kernel hasStripSlices_boundary
#print axioms hasStripSlices_boundary
#print axioms norm_sin_le_two

end PhysProof.FreeScalarLocalityFourierExtension
