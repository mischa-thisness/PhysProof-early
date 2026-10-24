/- @dashboard
id: torsional_energy
label: Nonlinear torsional trajectories and energy barriers
domain: condensed_matter
phase: 10
difficulty: hard
blocks: casimir_energy_bridge
blockedBy: torsional_finite_motion
desc: Constructs local positive-gap solutions and derives energy-based nonescape.
relevance: A force law now generates actual nonlinear motion with a proved conserved energy.
ref: Decca et al. (2003), geometry and equation 2
url: https://arxiv.org/html/quant-ph/0306136v2
-/

/- PLAIN
An energy barrier can keep an oscillator inside a safe range. Here the motion
is constructed from the force law, and conservation of energy is derived from
that motion. A moving nonlinear example stays inside its barrier. This does
not determine its period or the frequency returned by a laboratory fit.
confidence: 90
breaks: Ideal conservative dynamics, positive separation and specified force; no period or fit.
-/

import PhysProof.Physics.CondensedMatter.TorsionalFiniteMotion
import Mathlib.Analysis.ODE.ExistUnique
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.Topology.Order.IntermediateValue

/-!
The signed torque and linear lever geometry are inherited without alteration.
Force regularity is required only at positive separations, permitting singular
inverse-power models at contact. The full C² predecessor remains unchanged.
The quotient vector field also exists algebraically at zero inertia; its
inertial interpretation requires nonzero inertia, and barriers require positive
inertia. Local existence is separate from the energy barrier theorem for any physical
trajectory on its stated interval. Neither theorem extends the solution's
lifetime or constructs a periodic orbit. Decca's sphere-plane force, pressure
conversion, material response, damping and high-Q fitting remain separate.
-/

set_option autoImplicit false
noncomputable section
namespace PhysProof.TorsionalEnergy
open Set Filter TorsionalResonance TorsionalFiniteMotion
open scoped Topology

/-- Contact is excluded; no statement about totalized inverse powers at zero. -/
def GapDomain (b z : ℝ) : Set ℝ := {q | 0 < z-b*q}

lemma gapDomain_open (b z : ℝ) : IsOpen (GapDomain b z) :=
  isOpen_lt continuous_const (continuous_const.sub (continuous_const.mul continuous_id))

/-- Actual nonlinear phase-space vector field. -/
def field (I k b z : ℝ) (F : ℝ → ℝ) (p : ℝ × ℝ) : ℝ × ℝ :=
  (p.2, torque k b z F p.1 / I)

/-- First-order inertial dynamics; no energy equality is supplied. -/
def Dynamics (I k b z : ℝ) (F q v : ℝ → ℝ) (t : ℝ) : Prop :=
  HasDerivAt q (v t) t ∧ HasDerivAt v (torque k b z F (q t)/I) t

lemma field_regular (I k b z q₀ v₀ : ℝ) (F : ℝ → ℝ)
    (hF : ContDiffOn ℝ 1 F (Ioi 0)) (hg : 0 < z - b * q₀) :
    ContDiffAt ℝ 1 (field I k b z F) (q₀,v₀) := by
  have hlocal : ContDiffAt ℝ 1 F (z-b*q₀) := hF.contDiffAt (Ioi_mem_nhds hg)
  have hg' : ContDiffAt ℝ 1 (fun p : ℝ × ℝ => z-b*p.1) (q₀,v₀) := by fun_prop
  have hc : ContDiffAt ℝ 1 (fun p : ℝ × ℝ => F (z-b*p.1)) (q₀,v₀) :=
    hlocal.comp (q₀,v₀) hg'
  unfold field torque
  fun_prop

/-- Picard-Lindelöf constructs a nonempty local interval, then continuity keeps
its separation positive. The force need not be smooth at contact. -/
theorem exists_local_trajectory (I k b z q₀ v₀ : ℝ) (F : ℝ → ℝ)
    (hF : ContDiffOn ℝ 1 F (Ioi 0)) (hg : 0 < z - b * q₀) :
    ∃ ε > 0, ∃ q v : ℝ → ℝ, q 0 = q₀ ∧ v 0 = v₀ ∧
      ∀ t ∈ Ioo (-ε) ε, q t ∈ GapDomain b z ∧ Dynamics I k b z F q v t := by
  have hf := field_regular I k b z q₀ v₀ F hF hg
  obtain ⟨α, hα0, ε, hε, hα⟩ :=
    hf.exists_forall_mem_closedBall_exists_eq_forall_mem_Ioo_hasDerivAt₀ 0
  have hd0 := hα 0 (by simpa using And.intro hε hε)
  have hc : ContinuousAt (fun t => z-b*(α t).1) 0 := by
    exact continuousAt_const.sub (continuousAt_const.mul hd0.continuousAt.fst)
  have he : ∀ᶠ t in 𝓝 (0 : ℝ), 0 < z-b*(α t).1 :=
    hc.eventually (Ioi_mem_nhds (by simpa [hα0] using hg))
  obtain ⟨l,u,⟨hl,hu⟩,hlu⟩ := he.exists_Ioo_subset
  let δ := min ε (min (-l) u)
  have hδ : 0 < δ := lt_min hε (lt_min (by linarith) hu)
  refine ⟨δ,hδ,(fun t => (α t).1),(fun t => (α t).2),?_,?_,?_⟩
  · simpa using congrArg Prod.fst hα0
  · simpa using congrArg Prod.snd hα0
  · intro t ht
    have hdε : δ ≤ ε := min_le_left _ _
    have hdl : δ ≤ -l := (min_le_right _ _).trans (min_le_left _ _)
    have hdu : δ ≤ u := (min_le_right _ _).trans (min_le_right _ _)
    have hd := hα t (by constructor <;> linarith [ht.1,ht.2])
    refine ⟨hlu (by constructor <;> linarith [ht.1,ht.2]),?_,?_⟩
    · simpa [field, Function.comp_def] using
        (hasFDerivAt_fst (𝕜 := ℝ) (p := α t)).comp_hasDerivAt t hd
    · simpa [field, Function.comp_def] using
        (hasFDerivAt_snd (𝕜 := ℝ) (p := α t)).comp_hasDerivAt t hd

lemma gap_segment (b z x : ℝ) (hz : 0 < z) (hx : x ∈ GapDomain b z) :
    uIcc 0 x ⊆ GapDomain b z := by
  intro y hy
  change 0 < z-b*x at hx
  change 0 < z-b*y
  rcases mem_uIcc.mp hy with h | h <;> rcases h with ⟨h1,h2⟩
  · by_cases hb : 0 ≤ b
    · nlinarith [mul_nonneg hb (sub_nonneg.mpr h2)]
    · nlinarith [mul_nonpos_of_nonpos_of_nonneg (le_of_not_ge hb) h1]
  · by_cases hb : 0 ≤ b
    · nlinarith [mul_nonpos_of_nonneg_of_nonpos hb h2]
    · nlinarith [mul_nonneg (neg_nonneg.mpr (le_of_not_ge hb)) (sub_nonneg.mpr h1)]

lemma torque_continuousOn (k b z : ℝ) (F : ℝ → ℝ)
    (hF : ContinuousOn F (Ioi 0)) : ContinuousOn (torque k b z F) (GapDomain b z) := by
  have hc : ContinuousOn (fun q => F (z-b*q)) (GapDomain b z) :=
    hF.comp (by fun_prop) (fun _ h => h)
  unfold torque
  exact (continuousOn_const.mul continuousOn_id).sub
    (continuousOn_const.mul (hc.sub continuousOn_const))

/-- Potential from the actual torque, anchored at the balanced position. -/
def potential (k b z : ℝ) (F : ℝ → ℝ) (q : ℝ) : ℝ :=
  -(∫ s in 0..q, torque k b z F s)

/-- Fundamental theorem of calculus uses only the physical positive-gap domain. -/
theorem potential_derivative (k b z x : ℝ) (F : ℝ → ℝ)
    (hF : ContinuousOn F (Ioi 0)) (hz : 0 < z) (hx : x ∈ GapDomain b z) :
    HasDerivAt (potential k b z F) (-torque k b z F x) x := by
  have hc := torque_continuousOn k b z F hF
  have hi : IntervalIntegrable (torque k b z F) MeasureTheory.volume 0 x :=
    (hc.mono (gap_segment b z x hz hx)).intervalIntegrable
  have hm := ContinuousOn.stronglyMeasurableAtFilter
    (μ := MeasureTheory.volume) (gapDomain_open b z) hc x hx
  have hd := intervalIntegral.integral_hasDerivAt_right hi hm
    (hc.continuousAt ((gapDomain_open b z).mem_nhds hx))
  exact hd.neg

/-- Kinetic plus actual integral potential, not a supplied conserved scalar. -/
def energy (I k b z : ℝ) (F : ℝ → ℝ) (q v : ℝ) : ℝ :=
  I*v^2/2 + potential k b z F q

/-- The differential equations cancel the energy derivative. -/
theorem energy_derivative (I k b z : ℝ) (F q v : ℝ → ℝ) (t : ℝ)
    (hI : I ≠ 0) (hz : 0 < z) (hF : ContinuousOn F (Ioi 0))
    (hg : q t ∈ GapDomain b z) (hd : Dynamics I k b z F q v t) :
    HasDerivAt (fun s => energy I k b z F (q s) (v s)) 0 t := by
  have hk := ((hd.2.pow 2).const_mul I).div_const 2
  have hp := (potential_derivative k b z (q t) F hF hz hg).comp t hd.1
  convert hk.add hp using 1 <;> try rfl
  field_simp [hI]
  ring

/-- Nonzero inertia connects the quotient field to Newton's inertial equation. -/
theorem dynamics_inertial (I k b z : ℝ) (F q v : ℝ → ℝ) (t : ℝ)
    (hI : I ≠ 0) (hd : Dynamics I k b z F q v t) :
    I * deriv v t = torque k b z F (q t) := by
  rw [hd.2.deriv]
  field_simp

/-- Conservation on the stated open interval; no extension in time is inferred. -/
theorem energy_conserved (I k b z a c : ℝ) (F q v : ℝ → ℝ)
    (hI : I ≠ 0) (hz : 0 < z) (hF : ContinuousOn F (Ioi 0))
    (h0 : (0 : ℝ) ∈ Ioo a c)
    (hd : ∀ t ∈ Ioo a c, q t ∈ GapDomain b z ∧ Dynamics I k b z F q v t) :
    ∀ t ∈ Ioo a c, energy I k b z F (q t) (v t) = energy I k b z F (q 0) (v 0) := by
  have he (t : ℝ) (ht : t ∈ Ioo a c) :=
    energy_derivative I k b z F q v t hI hz hF (hd t ht).1 (hd t ht).2
  exact fun t ht => isOpen_Ioo.is_const_of_deriv_eq_zero isPreconnected_Ioo
    (fun s hs => (he s hs).differentiableAt.differentiableWithinAt)
    (fun s hs => (he s hs).deriv) ht h0

/-- Energy barriers forbid crossing on any existing physical solution interval.
This does not assume amplitude confinement or construct a global solution. -/
theorem barrier_confinement (I k b z a c A : ℝ) (F q v : ℝ → ℝ)
    (hI : 0 < I) (hz : 0 < z) (hF : ContinuousOn F (Ioi 0))
    (h0 : (0 : ℝ) ∈ Ioo a c)
    (hd : ∀ t ∈ Ioo a c, q t ∈ GapDomain b z ∧ Dynamics I k b z F q v t)
    (hq0 : |q 0| < A)
    (hminus : energy I k b z F (q 0) (v 0) < potential k b z F (-A))
    (hplus : energy I k b z F (q 0) (v 0) < potential k b z F A) :
    ∀ t ∈ Ioo a c, |q t| < A := by
  have he := energy_conserved I k b z a c F q v (ne_of_gt hI) hz hF h0 hd
  have hc : ContinuousOn q (Ioo a c) := fun s hs => (hd s hs).2.1.continuousAt.continuousWithinAt
  intro t ht
  have hseg : uIcc 0 t ⊆ Ioo a c := by
    intro s hs
    rcases mem_uIcc.mp hs with h | h <;> constructor <;> linarith [h0.1,h0.2,ht.1,ht.2,h.1,h.2]
  have hiv := intermediate_value_uIcc (hc.mono hseg)
  have hstart := abs_lt.mp hq0
  by_contra hn
  have hout : q t ≤ -A ∨ A ≤ q t := by
    by_cases h : q t ≤ -A
    · exact Or.inl h
    · right
      have hab := not_lt.mp hn
      rcases le_total 0 (q t) with hp | hp
      · simpa [abs_of_nonneg hp] using hab
      · rw [abs_of_nonpos hp] at hab
        linarith
  rcases hout with hout | hout
  · obtain ⟨s,hs,hqs⟩ := hiv (mem_uIcc.mpr (Or.inr ⟨hout,le_of_lt hstart.1⟩))
    have hh := he s (hseg hs)
    rw [energy,hqs] at hh
    nlinarith [mul_nonneg hI.le (sq_nonneg (v s))]
  · obtain ⟨s,hs,hqs⟩ := hiv (mem_uIcc.mpr (Or.inl ⟨le_of_lt hstart.2,hout⟩))
    have hh := he s (hseg hs)
    rw [energy,hqs] at hh
    nlinarith [mul_nonneg hI.le (sq_nonneg (v s))]

/-- Inverse-power regularity is certified on positive gaps only. -/
theorem inverse_power_regular (C : ℝ) (n : ℕ) :
    ContDiffOn ℝ 1 (fun d : ℝ => -C/d^n) (Ioi 0) := by
  apply ContDiffOn.div contDiffOn_const (contDiffOn_id.pow n)
  intro d hd
  exact pow_ne_zero _ (ne_of_gt hd)

#check exists_local_trajectory
#check energy_conserved
#check barrier_confinement
assert_pure_kernel exists_local_trajectory
assert_pure_kernel potential_derivative
assert_pure_kernel energy_derivative
assert_pure_kernel dynamics_inertial
assert_pure_kernel energy_conserved
assert_pure_kernel barrier_confinement
assert_pure_kernel inverse_power_regular

end PhysProof.TorsionalEnergy
