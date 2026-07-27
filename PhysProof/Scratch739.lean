import PhysProof.Analysis.SpectralTheory.RMKSpectralConstruction

noncomputable section
namespace PhysProof
open MeasureTheory CompactlySupported CompactlySupportedContinuousMap Set
open scoped NNReal ENNReal

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

namespace RMKSpectral

section DiagMass

variable (T : BoundedSelfAdjoint H) [Nontrivial H]

/-- The diagonal mass of the state `v` on the set `S`. -/
def diagMass (v : H) (S : Set ℝ) : ℝ := (diagMeasure T v S).toReal

theorem diagMass_nonneg (v : H) (S : Set ℝ) : 0 ≤ diagMass T v S :=
  ENNReal.toReal_nonneg

theorem diagMass_le_norm_sq (v : H) (S : Set ℝ) : diagMass T v S ≤ ‖v‖ * ‖v‖ :=
  diagMeasure_le_norm T v S

theorem diagMass_parallelogram (x y : H) (S : Set ℝ) :
    diagMass T (x + y) S + diagMass T (x - y) S =
      2 * diagMass T x S + 2 * diagMass T y S := by
  have h := congrArg (fun m : Measure ℝ => m S) (diagMeasure_parallelogram T x y)
  simp only [Measure.coe_add, Pi.add_apply, Measure.smul_apply, ENNReal.smul_def,
    smul_eq_mul] at h
  have h2 := congrArg ENNReal.toReal h
  rw [ENNReal.toReal_add (by finiteness) (by finiteness),
    ENNReal.toReal_add (by finiteness) (by finiteness),
    ENNReal.toReal_mul, ENNReal.toReal_mul] at h2
  simpa [diagMass] using h2

theorem diagMass_smul (c : ℂ) (v : H) (S : Set ℝ) :
    diagMass T (c • v) S = ‖c‖ * ‖c‖ * diagMass T v S := by
  have h := congrArg (fun m : Measure ℝ => m S) (diagMeasure_smul T c v)
  simp only [Measure.smul_apply, ENNReal.smul_def, smul_eq_mul] at h
  simp only [diagMass]
  rw [h, ENNReal.toReal_mul]
  simp

theorem diagMass_real_homog (x w : H) {t : ℝ} (ht : 0 ≤ t) (S : Set ℝ) :
    diagMass T (x + t • w) S + t * diagMass T (x - w) S =
      t * diagMass T (x + w) S + diagMass T (x - t • w) S := by
  have h := congrArg (fun m : Measure ℝ => m S) (diagMeasure_real_homog T x w ht)
  simp only [Measure.coe_add, Pi.add_apply, Measure.smul_apply, ENNReal.smul_def,
    smul_eq_mul] at h
  have h2 := congrArg ENNReal.toReal h
  rw [ENNReal.toReal_add (by finiteness) (by finiteness),
    ENNReal.toReal_add (by finiteness) (by finiteness),
    ENNReal.toReal_mul, ENNReal.toReal_mul] at h2
  simpa [diagMass, Real.coe_toNNReal t ht] using h2

/-- `μ_{c•v} = μ_v` for unimodular `c`. -/
theorem diagMass_smul_unit {c : ℂ} (hc : ‖c‖ = 1) (v : H) (S : Set ℝ) :
    diagMass T (c • v) S = diagMass T v S := by
  rw [diagMass_smul, hc]; ring

theorem diagMass_neg (v : H) (S : Set ℝ) : diagMass T (-v) S = diagMass T v S := by
  have : (-v : H) = (-1 : ℂ) • v := by module
  rw [this, diagMass_smul_unit T (by simp) v S]

theorem diagMass_zero (S : Set ℝ) : diagMass T (0 : H) S = 0 := by
  have h : ((0 : ℂ) • (0 : H)) = (0 : H) := by simp
  have := diagMass_smul T (0 : ℂ) (0 : H) S
  rw [h] at this
  simpa using this

end DiagMass

/-! ## The real polarization kernel -/

section PolarRe

variable (T : BoundedSelfAdjoint H) [Nontrivial H] (S : Set ℝ)

/-- The real polarization kernel `R_S(x,y) = ¼(μ_{x+y}(S) − μ_{x−y}(S))`. -/
def polarRe (x y : H) : ℝ :=
  (diagMass T (x + y) S - diagMass T (x - y) S) / 4

theorem polarRe_symm (x y : H) : polarRe T S y x = polarRe T S x y := by
  simp only [polarRe]
  rw [add_comm y x, show y - x = -(x - y) by module, diagMass_neg]

theorem polarRe_neg_right (x y : H) : polarRe T S x (-y) = -polarRe T S x y := by
  simp only [polarRe]
  rw [show x + -y = x - y by module, show x - -y = x + y by module]
  ring

theorem polarRe_zero_right (x : H) : polarRe T S x 0 = 0 := by
  simp [polarRe]

theorem polarRe_zero_left (y : H) : polarRe T S 0 y = 0 := by
  simp only [polarRe, zero_add, zero_sub]
  rw [diagMass_neg]
  ring

/-- Nonnegative-real homogeneity in the second slot — the `diagMass`
real-homogeneity ladder, divided by 4. -/
theorem polarRe_smul_nonneg (x y : H) {t : ℝ} (ht : 0 ≤ t) :
    polarRe T S x (t • y) = t * polarRe T S x y := by
  have h := diagMass_real_homog T x y ht S
  simp only [polarRe]
  linarith

/-- **Additivity in the second slot** — the Jordan–von Neumann step: two
instances of the parallelogram law at the half-vectors `(y±z)/2`, combined
with the `t = 2` rung of the real-homogeneity ladder. -/
theorem polarRe_add_right (x y z : H) :
    polarRe T S x (y + z) = polarRe T S x y + polarRe T S x z := by
  set u : H := (1/2 : ℝ) • (y + z) with hu
  set w : H := (1/2 : ℝ) • (y - z) with hw
  have e1 : (x + u) + w = x + y := by rw [hu, hw]; module
  have e2 : (x + u) - w = x + z := by rw [hu, hw]; module
  have e3 : (x - u) + w = x - z := by rw [hu, hw]; module
  have e4 : (x - u) - w = x - y := by rw [hu, hw]; module
  have e5 : (2 : ℝ) • u = y + z := by rw [hu, smul_smul]; norm_num
  have P1 := diagMass_parallelogram T (x + u) w S
  have P2 := diagMass_parallelogram T (x - u) w S
  rw [e1, e2] at P1
  rw [e3, e4] at P2
  -- the `t = 2` rung turns `polarRe x u` into `polarRe x (y+z)`
  have hdouble : polarRe T S x (y + z) = 2 * polarRe T S x u := by
    rw [← e5, polarRe_smul_nonneg T S x u (show (0:ℝ) ≤ 2 by norm_num)]
  rw [hdouble]
  simp only [polarRe] at *
  linarith

theorem polarRe_smul_real (x y : H) (t : ℝ) :
    polarRe T S x (t • y) = t * polarRe T S x y := by
  rcases le_or_gt 0 t with ht | ht
  · exact polarRe_smul_nonneg T S x y ht
  · have hneg : (0:ℝ) ≤ -t := by linarith
    have h := polarRe_smul_nonneg T S x (-y) hneg
    rw [show (-t) • (-y) = t • y by module, polarRe_neg_right] at h
    rw [h]; ring

/-- Unimodular invariance: `R_S(c•x, c•y) = R_S(x,y)` for `‖c‖ = 1`. -/
theorem polarRe_smul_unit {c : ℂ} (hc : ‖c‖ = 1) (x y : H) :
    polarRe T S (c • x) (c • y) = polarRe T S x y := by
  simp only [polarRe]
  rw [show c • x + c • y = c • (x + y) by module,
    show c • x - c • y = c • (x - y) by module,
    diagMass_smul_unit T hc, diagMass_smul_unit T hc]

