import PhysProof.Physics.QFT.FreeField.SegalFieldLocalSeries
import PhysProof.Physics.QFT.FreeField.FockStrongContinuity
import Mathlib.Analysis.Normed.Group.FunctionSeries

/-!
# Strong continuity of the actual Segal group in its smearing vector

The field is bounded on each fixed particle cutoff. Its actual local Stone
series then has a uniform summable majorant on bounded smearing sets. Density
and isometry extend continuity to every Fock vector; the actual group law
extends the small-time result to every real time. No operator-norm continuity
of the Stone unitaries is asserted.
-/

noncomputable section
open Set Filter
open scoped Topology

namespace PhysProof.SegalSmearingStrongContinuity

open BoseFockSpace
variable {h : Type*} [NormedAddCommGroup h] [InnerProductSpace ℂ h] [CompleteSpace h]

-- Bind the existing operator-norm instance explicitly across the cutoff subtype.
local instance cutoffOperatorNormedGroup (N : ℕ) :
    NormedAddCommGroup (particleCutoff h N →L[ℂ] BoseFockSpace h) :=
  ContinuousLinearMap.toNormedAddCommGroup

local instance cutoffOperatorRealModule (N : ℕ) :
    Module ℝ (particleCutoff h N →L[ℂ] BoseFockSpace h) :=
  ContinuousLinearMap.module

local instance cutoffOperatorRealNormedSpace (N : ℕ) :
    NormedSpace ℝ (particleCutoff h N →L[ℂ] BoseFockSpace h) :=
  ContinuousLinearMap.toNormedSpace

/-- A cutoff vector is in the original finite-particle domain. -/
theorem cutoff_finite (N : ℕ) (Ψ : particleCutoff h N) :
    (Ψ : BoseFockSpace h) ∈ finiteParticle h :=
  ⟨N + 1, fun k hk => Ψ.property k (by omega)⟩

/-- The actual Segal field, restricted to an existing closed particle cutoff. -/
def cutoffOperator (N : ℕ) (f : h) : particleCutoff h N →L[ℂ] BoseFockSpace h :=
  ({ toFun := fun Ψ => segalField f Ψ
     map_add' := fun Ψ Φ => segalField_map_add f (cutoff_finite N Ψ) (cutoff_finite N Φ)
     map_smul' := fun c Ψ => segalField_map_smul f c (cutoff_finite N Ψ) } :
    particleCutoff h N →ₗ[ℂ] BoseFockSpace h).mkContinuous
      (2 * Real.sqrt ((N + 1 : ℕ) : ℝ) * ‖f‖)
      (fun Ψ => segalField_norm_le_cutoff f (N + 1)
        (fun k hk => Ψ.property k (by omega)))

theorem cutoffOperator_apply (N : ℕ) (f : h) (Ψ : particleCutoff h N) :
    cutoffOperator N f Ψ = segalField f Ψ := rfl

theorem cutoffOperator_norm (N : ℕ) (f : h) :
    ‖cutoffOperator N f‖ ≤ 2 * Real.sqrt ((N + 1 : ℕ) : ℝ) * ‖f‖ := by
  apply ContinuousLinearMap.opNorm_le_bound _ (by positivity)
  intro Ψ
  exact segalField_norm_le_cutoff f (N + 1) (fun k hk => Ψ.property k (by omega))

/-- Smearing is real-linear, and bounded in operator norm on a fixed cutoff. -/
def cutoffFamily (N : ℕ) : h →L[ℝ] (particleCutoff h N →L[ℂ] BoseFockSpace h) :=
  ({ toFun := cutoffOperator N
     map_add' := fun f g => by
       ext Ψ
       exact segalField_add_left f g (cutoff_finite N Ψ)
     map_smul' := fun r f => by
       ext Ψ
       simpa only [RCLike.real_smul_eq_coe_smul (K := ℂ)] using!
         segalField_smul_real r f (cutoff_finite N Ψ) } :
    h →ₗ[ℝ] (particleCutoff h N →L[ℂ] BoseFockSpace h)).mkContinuous
      (2 * Real.sqrt ((N + 1 : ℕ) : ℝ)) (cutoffOperator_norm N)

theorem cutoffFamily_apply (N : ℕ) (f : h) (Ψ : particleCutoff h N) :
    cutoffFamily N f Ψ = segalField f Ψ := rfl

set_option backward.isDefEq.respectTransparency false in
/-- Each actual field iterate is continuous in the smearing vector. -/
theorem continuous_iterated {Ψ : BoseFockSpace h} (hΨ : Ψ ∈ finiteParticle h) (n : ℕ) :
    Continuous (fun f : h => iteratedSegalField f Ψ n) := by
  obtain ⟨N, hN⟩ := hΨ
  induction n with
  | zero => exact continuous_const
  | succ n ih =>
    have hc : ∀ f : h, iteratedSegalField f Ψ n ∈ particleCutoff h (N + n) :=
      fun f k hk => iteratedSegalField_cutoff f N hN n k (by omega)
    have hf : Continuous (fun f : h => cutoffOperator (N + n) f) :=
      (cutoffFamily (N + n)).continuous
    have hv : Continuous (fun f : h =>
        (⟨iteratedSegalField f Ψ n, hc f⟩ : particleCutoff h (N + n))) :=
      ih.subtype_mk hc
    have he := hf.clm_apply hv
    exact he.congr (fun _ => rfl)

/-- One time interval works for every smearing in a fixed norm ball. -/
def uniformRadius (R : ℝ) : ℝ := (4 * (R + 1))⁻¹

theorem uniformRadius_pos {R : ℝ} (hR : 0 ≤ R) : 0 < uniformRadius R := by
  unfold uniformRadius
  positivity

omit [InnerProductSpace ℂ h] [CompleteSpace h] in
theorem uniformRadius_le {R : ℝ} {f : h} (hf : ‖f‖ ≤ R) :
    uniformRadius R ≤ segalAnalyticRadius f := by
  unfold uniformRadius segalAnalyticRadius
  apply inv_anti₀ (by positivity)
  linarith

/-- A single summable binomial bound controls the actual series on the norm ball. -/
theorem series_bound {R : ℝ} (hR : 0 ≤ R) {f : h} (hf : ‖f‖ ≤ R)
    {Ψ : BoseFockSpace h} (N : ℕ) (hΨ : ∀ k, N ≤ k → Ψ.1 k = 0)
    {t : ℝ} (ht : |t| ≤ uniformRadius R) (n : ℕ) :
    ‖((Complex.I * (t : ℂ)) ^ n / (n.factorial : ℂ)) • iteratedSegalField f Ψ n‖ ≤
      ‖Ψ‖ * ((n + N).choose N : ℝ) * (1 / 2 : ℝ) ^ n := by
  have hr : 0 ≤ uniformRadius R := (uniformRadius_pos hR).le
  have hb := iteratedSegalField_norm_le f N hΨ n
  have hcr : (2 * (R + 1)) * uniformRadius R = 1 / 2 := by
    unfold uniformRadius
    have hne : R + 1 ≠ 0 := ne_of_gt (by positivity)
    field_simp
    ring
  rw [norm_smul, norm_div, norm_pow, norm_mul, Complex.norm_I, one_mul,
    Complex.norm_real, Real.norm_eq_abs, Complex.norm_natCast]
  calc
    |t| ^ n / (n.factorial : ℝ) * ‖iteratedSegalField f Ψ n‖ ≤
        (uniformRadius R) ^ n / (n.factorial : ℝ) *
          ((2 * (R + 1)) ^ n * ((N + 1).ascFactorial n : ℝ) * ‖Ψ‖) := by
      gcongr
      exact hb.trans (by gcongr)
    _ = _ := by
      rw [Nat.ascFactorial_eq_factorial_mul_choose]
      have hc : (N + n).choose n = (n + N).choose N := by
        rw [Nat.add_comm, Nat.choose_symm_add]
      rw [hc]
      push_cast
      have hn : (n.factorial : ℝ) ≠ 0 := by exact_mod_cast Nat.factorial_ne_zero n
      rw [← hcr]
      simp only [mul_pow]
      field_simp

set_option backward.isDefEq.respectTransparency false in
/-- Actual small-time orbits are continuous in smearing on every fixed norm ball. -/
theorem continuous_small_core {R : ℝ} (hR : 0 ≤ R) {t : ℝ}
    (ht : |t| < uniformRadius R / 2) {Ψ : BoseFockSpace h}
    (hΨ : Ψ ∈ finiteParticle h) :
    Continuous (fun f : Metric.closedBall (0 : h) R =>
      ((segalUnitaryGroup f.val).U t).toClm Ψ) := by
  obtain ⟨N, hN⟩ := hΨ
  have hterm : ∀ n : ℕ, Continuous (fun f : Metric.closedBall (0 : h) R =>
      ((Complex.I * (t : ℂ)) ^ n / (n.factorial : ℂ)) •
        iteratedSegalField f.val Ψ n) := fun n =>
    ((continuous_iterated ⟨N, hN⟩ n).comp continuous_subtype_val).fun_const_smul _
  have hs : Summable (fun n : ℕ => ‖Ψ‖ * ((n + N).choose N : ℝ) * (1 / 2 : ℝ) ^ n) := by
    simpa only [mul_assoc] using
      (summable_choose_mul_geometric_of_norm_lt_one N
        (by norm_num : ‖(1 / 2 : ℝ)‖ < 1)).mul_left ‖Ψ‖
  have hc := continuous_tsum hterm hs (fun n f =>
    series_bound hR (by simpa only [Metric.mem_closedBall, dist_zero_right] using f.property) N hN
      (ht.le.trans (half_le_self (uniformRadius_pos hR).le)) n)
  apply hc.congr
  intro f
  exact (segalUnitaryGroup_hasSum f.val Ψ ⟨N, hN⟩ t
    (ht.trans_le (by
      gcongr
      exact uniformRadius_le
        (by simpa only [Metric.mem_closedBall, dist_zero_right] using f.property)))).tsum_eq

/-- Density extends the small-time statement to the entire completed Fock space. -/
theorem continuous_small {R : ℝ} (hR : 0 ≤ R) {t : ℝ}
    (ht : |t| < uniformRadius R / 2) (Ψ : BoseFockSpace h) :
    Continuous (fun f : Metric.closedBall (0 : h) R =>
      ((segalUnitaryGroup f.val).U t).toClm Ψ) := by
  apply FockStrongContinuity.continuous_orbit_of_dense_isometry
    (finiteParticle h) (finiteParticle_dense h)
    (fun (f : Metric.closedBall (0 : h) R) x => ((segalUnitaryGroup f.val).U t).toClm x)
  · intro f
    apply isometry_iff_dist_eq.mpr
    intro x y
    rw [dist_eq_norm, ← map_sub, segalUnitaryGroup_norm, dist_eq_norm]
  · intro x hx
    exact continuous_small_core hR ht hx

/-- Strong continuity and a uniform isometry bound allow a varying input vector. -/
theorem continuous_varying {α : Type*} [TopologicalSpace α] (f : α → h) (t : ℝ)
    (hu : ∀ Ψ : BoseFockSpace h, Continuous (fun a => ((segalUnitaryGroup (f a)).U t).toClm Ψ))
    (v : α → BoseFockSpace h) (hv : Continuous v) :
    Continuous (fun a => ((segalUnitaryGroup (f a)).U t).toClm (v a)) := by
  rw [continuous_iff_continuousAt]
  intro a
  rw [Metric.continuousAt_iff']
  intro ε hε
  have he := Metric.continuousAt_iff'.mp (hv.continuousAt (x := a)) (ε / 2) (by positivity)
  have hf := Metric.continuousAt_iff'.mp ((hu (v a)).continuousAt (x := a)) (ε / 2) (by positivity)
  filter_upwards [he, hf] with b hb hc
  have hd := dist_triangle (((segalUnitaryGroup (f b)).U t).toClm (v b))
    (((segalUnitaryGroup (f b)).U t).toClm (v a))
    (((segalUnitaryGroup (f a)).U t).toClm (v a))
  have hi : dist (((segalUnitaryGroup (f b)).U t).toClm (v b))
      (((segalUnitaryGroup (f b)).U t).toClm (v a)) = dist (v b) (v a) := by
    rw [dist_eq_norm, ← map_sub, segalUnitaryGroup_norm, dist_eq_norm]
  rw [hi] at hd
  linarith

/-- Finite subdivision of the actual group law removes the small-time restriction. -/
theorem continuous_on_ball {R : ℝ} (hR : 0 ≤ R) (t : ℝ) (Ψ : BoseFockSpace h) :
    Continuous (fun f : Metric.closedBall (0 : h) R =>
      ((segalUnitaryGroup f.val).U t).toClm Ψ) := by
  obtain ⟨n, hn⟩ := exists_nat_gt (2 * |t| / uniformRadius R)
  have hnpos : 0 < (n + 1 : ℝ) := by positivity
  have hsmall : |t / (n + 1 : ℝ)| < uniformRadius R / 2 := by
    rw [abs_div, abs_of_pos hnpos]
    apply (div_lt_iff₀ hnpos).mpr
    have ha := (div_lt_iff₀ (uniformRadius_pos hR)).mp hn
    nlinarith [uniformRadius_pos hR]
  have hc : ∀ k : ℕ, Continuous (fun f : Metric.closedBall (0 : h) R =>
      ((segalUnitaryGroup f.val).U ((k : ℝ) * (t / (n + 1 : ℝ)))).toClm Ψ) := by
    intro k
    induction k with
    | zero => simpa only [Nat.cast_zero, zero_mul, segalUnitaryGroup_zero] using
        (continuous_const : Continuous (fun _ : Metric.closedBall (0 : h) R => Ψ))
    | succ k ih =>
      have hh := continuous_varying (fun f : Metric.closedBall (0 : h) R => f.val)
        (t / (n + 1 : ℝ)) (continuous_small hR hsmall)
        (fun f => ((segalUnitaryGroup f.val).U ((k : ℝ) * (t / (n + 1 : ℝ)))).toClm Ψ) ih
      apply hh.congr
      intro f
      rw [Nat.cast_add, Nat.cast_one, add_mul, one_mul,
        show (k : ℝ) * (t / (n + 1 : ℝ)) + t / (n + 1 : ℝ) =
          t / (n + 1 : ℝ) + (k : ℝ) * (t / (n + 1 : ℝ)) from add_comm _ _,
        segalUnitaryGroup_add]
  have he : (n + 1 : ℝ) * (t / (n + 1 : ℝ)) = t := by
    field_simp
  simpa only [Nat.cast_add, Nat.cast_one, he] using hc (n + 1)

/-- The actual Stone unitaries are strongly continuous in the smearing vector. -/
theorem continuous_smearing (t : ℝ) (Ψ : BoseFockSpace h) :
    Continuous (fun f : h => ((segalUnitaryGroup f).U t).toClm Ψ) := by
  rw [continuous_iff_continuousAt]
  intro f
  have hc : ContinuousOn (fun g : h => ((segalUnitaryGroup g).U t).toClm Ψ)
      (Metric.closedBall 0 (‖f‖ + 1)) :=
    continuousOn_iff_continuous_restrict.mpr (continuous_on_ball (by positivity) t Ψ)
  exact hc.continuousAt (Metric.closedBall_mem_nhds_of_mem
    (show f ∈ Metric.ball 0 (‖f‖ + 1) by simp))

#check @cutoffFamily
#check @continuous_smearing

assert_pure_kernel cutoff_finite
assert_pure_kernel cutoffOperatorNormedGroup
assert_pure_kernel cutoffOperatorRealModule
assert_pure_kernel cutoffOperatorRealNormedSpace
assert_pure_kernel cutoffOperator
assert_pure_kernel cutoffOperator_apply
assert_pure_kernel cutoffOperator_norm
assert_pure_kernel cutoffFamily
assert_pure_kernel cutoffFamily_apply
assert_pure_kernel continuous_iterated
assert_pure_kernel uniformRadius
assert_pure_kernel uniformRadius_pos
assert_pure_kernel uniformRadius_le
assert_pure_kernel series_bound
assert_pure_kernel continuous_small_core
assert_pure_kernel continuous_small
assert_pure_kernel continuous_varying
assert_pure_kernel continuous_on_ball
assert_pure_kernel continuous_smearing
#print axioms continuous_iterated
#print axioms continuous_small
#print axioms continuous_smearing

end PhysProof.SegalSmearingStrongContinuity
