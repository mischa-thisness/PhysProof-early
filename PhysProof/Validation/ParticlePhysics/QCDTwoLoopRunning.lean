/- @dashboard
id: qcd_two_loop_running_tau
label: α_s(m_τ) from α_s(M_Z) by exact two-loop running
phase: 10
difficulty: medium
blocks:
blockedBy: asymptotic_freedom_test, qcd_test, quark_mass_test
desc: Runs the measured strong coupling α_s(M_Z) = 0.1180 down to the τ mass with the two-loop renormalization-group equation da/d ln μ² = −β₀a² − β₁a³ (a = α_s/4π, MS-bar coefficients β₀ = 11 − 2n_f/3, β₁ = 102 − 38n_f/3), five flavours down to m_b and four below, with the coupling continuous at μ = m_b. The equation is integrated exactly: G(a) = 1/(β₀a) + (β₁/β₀²) ln(a/(β₀ + β₁a)) has G′ = −1/(a²(β₀ + β₁a)), every positive solution satisfies G(a(μ)) = G(a(μ₀)) + ln(μ²/μ₀²), and G is strictly decreasing, so brackets come from signs of G at rational points. The kernel shows the two-loop value lies in (0.313, 0.314), inside the PDG τ value 0.314 ± 0.014, for the central input, and inside that 1σ window for every input in α_s(M_Z)'s own 1σ interval; the one-loop truncation (β₁ = 0) gives (0.279, 0.280) and stays below 0.300 on the whole input interval.
relevance: Asymptotic freedom is checked elsewhere in the tree as an ordering of measured couplings and as a one-loop slope. This module makes the running itself quantitative between two independent scales: the two-loop beta function, whose coefficients QCDTest derives from the SU(3) Casimirs, carries the Z-pole coupling to the τ-pole value within its quoted error, and the one-loop truncation does not.
ref: Caswell, Phys. Rev. Lett. 33, 244 (1974); Jones, Nucl. Phys. B 75, 531 (1974); Navas et al. (PDG), Phys. Rev. D 110, 030001 (2024), QCD review Sec. 9.4.1
-/

/- NARRATIVE
The strong coupling is measured at the Z pole as 0.1180 ± 0.0009 and, from
hadronic τ decays, at the τ mass as 0.314 ± 0.014. The renormalization group
links the two. This module integrates the two-loop equation exactly instead of
expanding its solution: with a = α_s/4π the equation separates, and the
antiderivative G(a) = 1/(β₀a) + (β₁/β₀²)·ln(a/(β₀+β₁a)) turns the flow into the
algebraic statement G(a(μ)) − G(a(μ₀)) = ln(μ²/μ₀²). Because G decreases
strictly on a > 0, deciding where α_s(m_τ) lies reduces to comparing G at a few
rational points, which needs only bounds on logarithms of rationals. Those come
from the Taylor series of log(1 − x) with Mathlib's tail estimate. Setting
β₁ = 0 in the same function gives the one-loop law 1/(β₀a), so the one-loop
truncation is the same theorem with one coefficient removed: it lands at 0.279,
below the τ window, while two loops land at 0.313, inside it.
-/

/- PLAIN
The strength of the force that holds quarks together changes with the energy
at which you look. It is measured precisely at one energy (the Z particle) and
independently at a lower one (the τ lepton). The standard equation for how the
strength changes, kept to its second term, carries the first measurement to
0.313 at the lower energy, inside the measured 0.300 to 0.328. Keeping only the
first term gives 0.279, outside. The computer checks every step, including the
logarithms, with exact fractions.
confidence: 80
breaks: The check is for the equation cut off after its second term. The third and fourth terms move the answer by about as much as the room left inside the measured range, and the world average used as input already contains τ data, so agreement is a consistency check, not an independent prediction.
-/

import PhysProof.Validation.ParticlePhysics.AsymptoticFreedomTest
import PhysProof.Validation.ParticlePhysics.QCDTest
import PhysProof.Validation.ParticlePhysics.QuarkMassTest
import PhysProof.Validation.ParticleZooTest
import PhysProof.Util.AssertPureKernel
import Mathlib.Analysis.SpecialFunctions.Log.Deriv
import Mathlib.Analysis.Complex.ExponentialBounds
import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Analysis.Calculus.MeanValue
import Mathlib.Analysis.Calculus.Deriv.MeanValue
import Mathlib.Analysis.Calculus.Deriv.Inverse
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Order.MonotoneContinuity

/-! # α_s(m_τ) from α_s(M_Z) by exact two-loop running

One-line answer: running `α_s(M_Z) = 0.1180` (PDG 2024) down to `m_τ = 1.77693 GeV`
with the two-loop MS-bar beta function, `n_f = 5` above `m_b = 4.183 GeV` and `n_f = 4`
below it, gives `α_s(m_τ) ∈ (0.313, 0.314)`, inside the PDG τ value `0.314 ± 0.014`;
the one-loop truncation gives `α_s(m_τ) ∈ (0.279, 0.280)`, outside it. Over the whole
1σ input interval `α_s(M_Z) ∈ [0.1171, 0.1189]` the two-loop value stays inside the τ
window and the one-loop value stays below `0.300`.

## Conventions

* `a = α_s / (4π)`, `t = ln(μ² / 1 GeV²)`, and the truncated MS-bar equation
  `da/dt = −β₀ a² − β₁ a³` with `β₀ = qcd_w9_beta0 3 n_f = 11 − 2n_f/3` and
  `β₁ = qcd_w23_twoLoopBeta1 3 n_f = 102 − 38n_f/3` (both from `QCDTest`).
* Flavour thresholds: `n_f = 5` on `[m_b, M_Z]`, `n_f = 4` on `[m_τ, m_b]`, with the
  coupling continuous at `μ = m_b = m̄_b(m̄_b)` (`bottom_quark_mass`). This is the
  standard matching for two-loop running; the `O(α_s²)` decoupling constant belongs to
  three-loop running and is not included.
* Inputs: `alpha_s_mz`, `alpha_s_tau` (`AsymptoticFreedomTest`), `z_boson_mass`,
  `tau_lepton_mass` (`ParticleZooTest`, the latter converted from MeV to GeV) and
  `bottom_quark_mass` (`QuarkMassTest`). No literal is changed.
* The one-loop truncation is the same construction with `β₁ = 0`
  (`twoLoopG_zero_b1`: `G(a) = 1/(β₀ a)`).

## Main definitions

* `twoLoopG b0 b1 a = 1/(b0 a) + (b1/b0²) ln(a/(b0 + b1 a))` — the exact antiderivative.
* `RunsTo b0 b1 μ₀ a₀ μ a` — `a > 0` and `G(a) = G(a₀) + ln(μ²/μ₀²)`: `a` is the coupling
  at `μ` on the exact solution through `(μ₀, a₀)`.
* `TauChain c5 c4 a₀ ab aτ` — the two-step run `M_Z → m_b` (`n_f = 5`, `β₁ = c5`) then
  `m_b → m_τ` (`n_f = 4`, `β₁ = c4`), continuous at `m_b`; `TwoLoopTauChain` uses the
  two-loop `β₁`, `OneLoopTauChain` uses `β₁ = 0`.

## Main results

* `twoLoopG_hasDerivAt` — `G′(a) = −1/(a²(b0 + b1 a))` wherever `a ≠ 0`, `b0 ≠ 0`,
  `b0 + b1 a ≠ 0`.
* `twoLoopG_strictAntiOn` — `G` is strictly decreasing on `a > 0` when `b0 > 0`, `b1 ≥ 0`.
* `twoLoopG_comp_eq_of_hasDerivAt`, `runsTo_of_ode` — every solution of the truncated
  equation that stays positive on `[t₀, t₁]` satisfies `G(a(t₁)) = G(a(t₀)) + (t₁ − t₀)`.
* `RunsTo.unique`, `chain_bracket`, `chain_exists` — uniqueness, bracket propagation
  through a two-step chain from sign checks of `G` at rationals, and existence by the
  intermediate value theorem.
* `exists_flow_solution` — the differential equation has a positive differentiable
  solution through any `a₀ > 0` on any `t`-interval the `G`-range allows (inverse of `G`).
* `twoLoop_tau_central` — central input: `α_s(m_b) ∈ (0.2235, 0.2236)`,
  `α_s(m_τ) ∈ (0.313, 0.314)`.
* `oneLoop_tau_central` — central input, one loop: `α_s(m_b) ∈ (0.2119, 0.2123)`,
  `α_s(m_τ) ∈ (0.279, 0.280)`.
* `twoLoop_tau_band`, `oneLoop_tau_band` — for every `α_s(M_Z)` in its 1σ interval, the
  two-loop `α_s(m_τ)` lies in the τ 1σ interval and the one-loop one lies below `0.300`.
* `twoLoop_ode_tau_in_window` — the same conclusion stated for functions solving the
  differential equation on the two log-scale intervals; `twoLoop_ode_solution_exists`
  shows such functions exist for every input in the band.
* `tau_two_loop_inside_one_loop_outside` — the headline conjunction, with existence of
  both chains so neither universal statement is vacuous.

## Where it breaks

* Truncation: the claim is about the two-loop equation only. Three- and four-loop
  terms shift `α_s(m_τ)` by an amount comparable to the remaining margin (about 0.013
  below and 0.015 above the central two-loop value); they are not formalized.
* Scheme: τ-decay determinations quote `α_s(m_τ)` in the three-flavour theory; this
  module compares the four-flavour coupling at `m_τ` (charm active, since
  `m̄_c(m̄_c) = 1.273 GeV < m_τ`). The three-flavour comparison is not proved here.
* Circularity: the PDG `α_s(M_Z)` world average includes the τ determination among
  its inputs, so the agreement is a consistency check, not an independent prediction.
* The differential-equation form needs the solution to stay positive on each interval;
  `twoLoop_ode_solution_exists` supplies such solutions for every input in the band, so
  `twoLoop_ode_tau_in_window` is not vacuous. Picard–Lindelöf uniqueness of ODE solutions
  is not used: uniqueness here is of the `G`-form end point (`RunsTo.unique`).
* That the two-loop coefficient of the MS-bar beta function is `102 − 38 n_f/3` is cited
  physics (Caswell 1974; Jones 1974); `QCDTest` encodes the formula, the kernel checks
  the arithmetic.

Provenance: session 1062, task `claude-qcd-two-loop-running-tau-2026-11-16`.
-/

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

namespace PhysProof.QCDTwoLoopRunning

/-! ## The exact two-loop integral -/

/-- **Exact antiderivative of the two-loop flow.** For `da/dt = −b0 a² − b1 a³` the
variables separate: `dt = −da / (a² (b0 + b1 a))`, and the right side is `dG` with this
`G` (`twoLoopG_hasDerivAt`). With `b1 = 0` it is the one-loop inverse coupling
`1/(b0 a)` (`twoLoopG_zero_b1`). -/
noncomputable def twoLoopG (b0 b1 a : ℝ) : ℝ :=
  1 / (b0 * a) + b1 / b0 ^ 2 * Real.log (a / (b0 + b1 * a))

/-- With `b1 = 0`, `G` is the one-loop inverse coupling `1/(b0 a)`. -/
theorem twoLoopG_zero_b1 (b0 a : ℝ) : twoLoopG b0 0 a = 1 / (b0 * a) := by
  simp [twoLoopG]

/-- Rewriting `G` at a point once its three rational pieces are known. -/
theorem twoLoopG_eval {b0 b1 a d c q : ℝ} (hd : 1 / (b0 * a) = d) (hc : b1 / b0 ^ 2 = c)
    (hq : a / (b0 + b1 * a) = q) : twoLoopG b0 b1 a = d + c * Real.log q := by
  rw [twoLoopG, hd, hc, hq]

/-- **`G′ = −1/(a²(b0 + b1 a))`.** The derivative of the logarithm, `b0/(a(b0 + b1 a))`,
cancels the cross term of `−1/(b0 a²)`. Holds for any real `b0, b1` and any `a` with
`b0 ≠ 0`, `a ≠ 0`, `b0 + b1 a ≠ 0`. -/
theorem twoLoopG_hasDerivAt {b0 b1 a : ℝ} (hb0 : b0 ≠ 0) (ha : a ≠ 0)
    (hd : b0 + b1 * a ≠ 0) :
    HasDerivAt (twoLoopG b0 b1) (-1 / (a ^ 2 * (b0 + b1 * a))) a := by
  have h1 : HasDerivAt (fun x : ℝ => b0 * x) b0 a := by
    simpa using (hasDerivAt_id a).const_mul b0
  have h1' := h1.inv (mul_ne_zero hb0 ha)
  have h2 : HasDerivAt (fun x : ℝ => b0 + b1 * x) b1 a := by
    simpa using ((hasDerivAt_id a).const_mul b1).const_add b0
  have h3 : HasDerivAt (fun x : ℝ => x / (b0 + b1 * x))
      ((1 * (b0 + b1 * a) - a * b1) / (b0 + b1 * a) ^ 2) a :=
    (hasDerivAt_id' a).div h2 hd
  have h4 := h3.log (div_ne_zero ha hd)
  have h5 := h1'.add (h4.const_mul (b1 / b0 ^ 2))
  convert h5 using 1
  · funext x
    simp [twoLoopG, one_div]
  · have hd' : b0 + a * b1 ≠ 0 := by rwa [mul_comm a b1]
    field_simp
    ring

/-- `G` is continuous on `a > 0` when `b0 > 0` and `b1 ≥ 0`. -/
theorem twoLoopG_continuousOn {b0 b1 : ℝ} (hb0 : 0 < b0) (hb1 : 0 ≤ b1) :
    ContinuousOn (twoLoopG b0 b1) (Set.Ioi 0) := fun _ hx =>
  (twoLoopG_hasDerivAt hb0.ne' (ne_of_gt hx)
    (add_pos_of_pos_of_nonneg hb0 (mul_nonneg hb1 (le_of_lt hx))).ne').continuousAt.continuousWithinAt

/-- **`G` is strictly decreasing on `a > 0`** when `b0 > 0` and `b1 ≥ 0` (so the
derivative `−1/(a²(b0 + b1 a))` is negative). This covers the two-loop coefficients for
`n_f ≤ 8` and the one-loop case `b1 = 0`. -/
theorem twoLoopG_strictAntiOn {b0 b1 : ℝ} (hb0 : 0 < b0) (hb1 : 0 ≤ b1) :
    StrictAntiOn (twoLoopG b0 b1) (Set.Ioi 0) := by
  apply strictAntiOn_of_deriv_neg (convex_Ioi 0) (twoLoopG_continuousOn hb0 hb1)
  intro x hx
  rw [interior_Ioi] at hx
  have hx' : (0 : ℝ) < x := hx
  have hd : 0 < b0 + b1 * x := add_pos_of_pos_of_nonneg hb0 (mul_nonneg hb1 hx'.le)
  rw [(twoLoopG_hasDerivAt hb0.ne' hx'.ne' hd.ne').deriv]
  exact div_neg_of_neg_of_pos (by norm_num) (by positivity)

/-- **Solutions of the truncated flow satisfy the `G`-relation.** If `a` solves
`da/dt = −b0 a² − b1 a³` at every point of `[s, t]` and `a ≠ 0`, `b0 + b1 a ≠ 0` there,
then `G(a(t)) = G(a(s)) + (t − s)`. The proof: `τ ↦ G(a(τ)) − τ` has derivative
`G′(a) a′ − 1 = 0` on `[s, t]`, hence is constant. -/
theorem twoLoopG_comp_eq_of_hasDerivAt {b0 b1 : ℝ} (hb0 : b0 ≠ 0) {a : ℝ → ℝ} {s t : ℝ}
    (hst : s ≤ t)
    (hode : ∀ τ ∈ Set.Icc s t, HasDerivAt a (-(b0 * a τ ^ 2 + b1 * a τ ^ 3)) τ)
    (hne : ∀ τ ∈ Set.Icc s t, a τ ≠ 0 ∧ b0 + b1 * a τ ≠ 0) :
    twoLoopG b0 b1 (a t) = twoLoopG b0 b1 (a s) + (t - s) := by
  have hf : ∀ τ ∈ Set.Icc s t,
      HasDerivAt (fun x => twoLoopG b0 b1 (a x) - x) 0 τ := by
    intro τ hτ
    obtain ⟨ha, hd⟩ := hne τ hτ
    have h1 := (twoLoopG_hasDerivAt hb0 ha hd).comp τ (hode τ hτ)
    have h2 := h1.sub (hasDerivAt_id τ)
    convert h2 using 1
    · rfl
    · have hd' : b0 + a τ * b1 ≠ 0 := by rwa [mul_comm (a τ) b1]
      field_simp
      ring
  have hcont : ContinuousOn (fun x => twoLoopG b0 b1 (a x) - x) (Set.Icc s t) :=
    fun τ hτ => (hf τ hτ).continuousAt.continuousWithinAt
  have key := constant_of_has_deriv_right_zero hcont
    (fun τ hτ => (hf τ (Set.Ico_subset_Icc_self hτ)).hasDerivWithinAt) t ⟨hst, le_rfl⟩
  linarith

/-! ## One RG step in `G`-form -/

/-- **One exact RG step.** `RunsTo b0 b1 μ₀ a₀ μ a`: `a > 0` and
`G(a) = G(a₀) + ln(μ²/μ₀²)`, i.e. `a` is the coupling at scale `μ` on the exact solution of
`da/d ln μ² = −b0 a² − b1 a³` through `a₀` at `μ₀` (`runsTo_of_ode`). -/
def RunsTo (b0 b1 μ0 a0 μ a : ℝ) : Prop :=
  0 < a ∧ twoLoopG b0 b1 a = twoLoopG b0 b1 a0 + Real.log (μ ^ 2 / μ0 ^ 2)

/-- The end point of an RG step is unique (`G` is injective on `a > 0`). -/
theorem RunsTo.unique {b0 b1 μ0 a0 μ a a' : ℝ} (hb0 : 0 < b0) (hb1 : 0 ≤ b1)
    (h : RunsTo b0 b1 μ0 a0 μ a) (h' : RunsTo b0 b1 μ0 a0 μ a') : a = a' :=
  (twoLoopG_strictAntiOn hb0 hb1).injOn (Set.mem_Ioi.mpr h.1) (Set.mem_Ioi.mpr h'.1)
    (h.2.trans h'.2.symm)

/-- **From the differential equation to `RunsTo`.** A solution of
`da/dt = −b0 a² − b1 a³` that stays positive on `t ∈ [ln μ², ln μ₀²]` (running down from
`μ₀` to `μ ≤ μ₀`) gives `RunsTo b0 b1 μ₀ a(ln μ₀²) μ a(ln μ²)`. -/
theorem runsTo_of_ode {b0 b1 μ0 μ : ℝ} {a : ℝ → ℝ} (hb0 : 0 < b0) (hb1 : 0 ≤ b1)
    (hμ : 0 < μ) (hμμ0 : μ ≤ μ0)
    (hode : ∀ t ∈ Set.Icc (Real.log (μ ^ 2)) (Real.log (μ0 ^ 2)),
      HasDerivAt a (-(b0 * a t ^ 2 + b1 * a t ^ 3)) t)
    (hpos : ∀ t ∈ Set.Icc (Real.log (μ ^ 2)) (Real.log (μ0 ^ 2)), 0 < a t) :
    RunsTo b0 b1 μ0 (a (Real.log (μ0 ^ 2))) μ (a (Real.log (μ ^ 2))) := by
  have hμ0 : 0 < μ0 := lt_of_lt_of_le hμ hμμ0
  have hsq : μ ^ 2 ≤ μ0 ^ 2 := by nlinarith
  have hle : Real.log (μ ^ 2) ≤ Real.log (μ0 ^ 2) := Real.log_le_log (by positivity) hsq
  have key := twoLoopG_comp_eq_of_hasDerivAt hb0.ne' hle hode (fun t ht =>
    ⟨(hpos t ht).ne', (add_pos_of_pos_of_nonneg hb0 (mul_nonneg hb1 (hpos t ht).le)).ne'⟩)
  refine ⟨hpos _ ⟨le_rfl, hle⟩, ?_⟩
  rw [Real.log_div (by positivity) (by positivity)]
  linarith

/-- **Existence by the intermediate value theorem.** If `G(hi) ≤ c ≤ G(lo)` with
`0 < lo ≤ hi`, some `a ∈ [lo, hi]` has `G(a) = c`. -/
theorem exists_twoLoopG_eq {b0 b1 lo hi c : ℝ} (hb0 : 0 < b0) (hb1 : 0 ≤ b1) (hlo : 0 < lo)
    (hle : lo ≤ hi) (h1 : twoLoopG b0 b1 hi ≤ c) (h2 : c ≤ twoLoopG b0 b1 lo) :
    ∃ a ∈ Set.Icc lo hi, twoLoopG b0 b1 a = c := by
  have hcont : ContinuousOn (twoLoopG b0 b1) (Set.Icc lo hi) :=
    (twoLoopG_continuousOn hb0 hb1).mono
      (fun x hx => Set.mem_Ioi.mpr (lt_of_lt_of_le hlo hx.1))
  obtain ⟨a, ha, hfa⟩ := intermediate_value_Icc' hle hcont ⟨h1, h2⟩
  exact ⟨a, ha, hfa⟩

/-- **Existence of a solution of the differential equation.** Let `0 < lo < a₀ < hi` and
`G(hi) < G(a₀) + (s − t)`. Then some `a : ℝ → ℝ` has `a t = a₀` and, at every
`τ ∈ [s, t]`, is positive and solves `da/dτ = −b0 a² − b1 a³`. The solution is
`a(τ) = G⁻¹(G(a₀) + (τ − t))`, with `G⁻¹` the inverse of `G` on `(lo, hi)`; it is
continuous because it is monotone with an interval as image, and differentiable by the
inverse-function rule since `G′ ≠ 0`. -/
theorem exists_flow_solution {b0 b1 lo hi a0 s t : ℝ} (hb0 : 0 < b0) (hb1 : 0 ≤ b1)
    (hlo : 0 < lo) (hlo0 : lo < a0) (h0hi : a0 < hi)
    (hreach : twoLoopG b0 b1 hi < twoLoopG b0 b1 a0 + (s - t)) :
    ∃ a : ℝ → ℝ, a t = a0 ∧ ∀ τ ∈ Set.Icc s t,
      0 < a τ ∧ HasDerivAt a (-(b0 * a τ ^ 2 + b1 * a τ ^ 3)) τ := by
  have S := twoLoopG_strictAntiOn hb0 hb1
  have hUsub : Set.Ioo lo hi ⊆ Set.Ioi 0 := fun x hx => lt_trans hlo hx.1
  have hinj : Set.InjOn (twoLoopG b0 b1) (Set.Ioo lo hi) := (S.mono hUsub).injOn
  have hlohi : lo < hi := lt_trans hlo0 h0hi
  have hGlohi : twoLoopG b0 b1 hi < twoLoopG b0 b1 lo :=
    S (Set.mem_Ioi.mpr hlo) (Set.mem_Ioi.mpr (lt_trans hlo hlohi)) hlohi
  -- every value strictly between `G hi` and `G lo` is attained on `(lo, hi)`
  have hsurj : ∀ y ∈ Set.Ioo (twoLoopG b0 b1 hi) (twoLoopG b0 b1 lo),
      ∃ x ∈ Set.Ioo lo hi, twoLoopG b0 b1 x = y := by
    intro y hy
    obtain ⟨x, hx, hGx⟩ := exists_twoLoopG_eq hb0 hb1 hlo hlohi.le hy.1.le hy.2.le
    refine ⟨x, ⟨lt_of_le_of_ne hx.1 ?_, lt_of_le_of_ne hx.2 ?_⟩, hGx⟩
    · rintro rfl
      exact absurd hGx (ne_of_gt hy.2)
    · rintro rfl
      exact absurd hGx (ne_of_lt hy.1)
  set g : ℝ → ℝ := Function.invFunOn (twoLoopG b0 b1) (Set.Ioo lo hi) with hg_def
  have hgy : ∀ y ∈ Set.Ioo (twoLoopG b0 b1 hi) (twoLoopG b0 b1 lo),
      g y ∈ Set.Ioo lo hi ∧ twoLoopG b0 b1 (g y) = y := fun y hy =>
    ⟨Function.invFunOn_mem (hsurj y hy), Function.invFunOn_eq (hsurj y hy)⟩
  have hgG : ∀ x ∈ Set.Ioo lo hi, g (twoLoopG b0 b1 x) = x := fun x hx =>
    hinj.leftInvOn_invFunOn hx
  -- `g` is continuous on the open value interval
  have hcont : ∀ y ∈ Set.Ioo (twoLoopG b0 b1 hi) (twoLoopG b0 b1 lo), ContinuousAt g y := by
    intro y hy
    set ψ : ℝ → ℝ := fun z => g (-z) with hψ_def
    have hmono : MonotoneOn ψ (Set.Ioo (-twoLoopG b0 b1 lo) (-twoLoopG b0 b1 hi)) := by
      intro z1 hz1 z2 hz2 hz
      have h1 := hgy (-z1) ⟨by linarith [hz1.2], by linarith [hz1.1]⟩
      have h2 := hgy (-z2) ⟨by linarith [hz2.2], by linarith [hz2.1]⟩
      by_contra h0
      have hlt := S (hUsub h2.1) (hUsub h1.1) (not_le.mp h0)
      rw [h1.2, h2.2] at hlt
      linarith
    have hs : Set.Ioo (-twoLoopG b0 b1 lo) (-twoLoopG b0 b1 hi) ∈ nhds (-y) :=
      Ioo_mem_nhds (by linarith [hy.2]) (by linarith [hy.1])
    have hψy : ψ (-y) = g y := by simp [hψ_def]
    have hfs : ψ '' Set.Ioo (-twoLoopG b0 b1 lo) (-twoLoopG b0 b1 hi) ∈ nhds (ψ (-y)) := by
      rw [hψy]
      apply Filter.mem_of_superset (Ioo_mem_nhds (hgy y hy).1.1 (hgy y hy).1.2)
      intro x hx
      have hx0 : (0 : ℝ) < x := hUsub hx
      have hGx1 : twoLoopG b0 b1 x < twoLoopG b0 b1 lo :=
        S (Set.mem_Ioi.mpr hlo) (Set.mem_Ioi.mpr hx0) hx.1
      have hGx2 : twoLoopG b0 b1 hi < twoLoopG b0 b1 x :=
        S (Set.mem_Ioi.mpr hx0) (Set.mem_Ioi.mpr (lt_trans hlo hlohi)) hx.2
      refine ⟨-twoLoopG b0 b1 x, ⟨by linarith, by linarith⟩, ?_⟩
      simp only [hψ_def, neg_neg]
      exact hgG x hx
    have hψc := continuousAt_of_monotoneOn_of_image_mem_nhds hmono hs hfs
    have hgψ : g = fun y => ψ (-y) := by
      funext y
      simp [hψ_def]
    rw [hgψ]
    exact hψc.comp continuous_neg.continuousAt
  -- `g` solves `g′ = −(b0 g² + b1 g³)` on the open value interval
  have hderiv : ∀ y ∈ Set.Ioo (twoLoopG b0 b1 hi) (twoLoopG b0 b1 lo),
      HasDerivAt g (-(b0 * g y ^ 2 + b1 * g y ^ 3)) y := by
    intro y hy
    obtain ⟨hgU, -⟩ := hgy y hy
    have hpos : 0 < g y := hUsub hgU
    have hd : 0 < b0 + b1 * g y := add_pos_of_pos_of_nonneg hb0 (mul_nonneg hb1 hpos.le)
    have hG := twoLoopG_hasDerivAt hb0.ne' hpos.ne' hd.ne'
    have hne : -1 / (g y ^ 2 * (b0 + b1 * g y)) ≠ 0 :=
      div_ne_zero (by norm_num) (by positivity)
    have hev : ∀ᶠ y' in nhds y, twoLoopG b0 b1 (g y') = y' :=
      Filter.mem_of_superset (Ioo_mem_nhds hy.1 hy.2) (fun y' hy' => (hgy y' hy').2)
    have h := HasDerivAt.of_local_left_inverse (hcont y hy) hG hne hev
    convert h using 1
    have hd' : b0 + g y * b1 ≠ 0 := by rw [mul_comm (g y) b1]; exact hd.ne'
    field_simp
  -- the solution in `τ`
  refine ⟨fun τ => g (twoLoopG b0 b1 a0 + (τ - t)), ?_, ?_⟩
  · simp only [sub_self, add_zero]
    exact hgG a0 ⟨hlo0, h0hi⟩
  · intro τ hτ
    have hG0 : twoLoopG b0 b1 a0 < twoLoopG b0 b1 lo :=
      S (Set.mem_Ioi.mpr hlo) (Set.mem_Ioi.mpr (lt_trans hlo hlo0)) hlo0
    have hy : twoLoopG b0 b1 a0 + (τ - t) ∈ Set.Ioo (twoLoopG b0 b1 hi) (twoLoopG b0 b1 lo) :=
      ⟨by linarith [hτ.1], by linarith [hτ.2]⟩
    refine ⟨hUsub (hgy _ hy).1, ?_⟩
    have hlin : HasDerivAt (fun τ : ℝ => twoLoopG b0 b1 a0 + (τ - t)) 1 τ := by
      simpa using ((hasDerivAt_id τ).sub_const t).const_add (twoLoopG b0 b1 a0)
    have := (hderiv _ hy).comp τ hlin
    rw [mul_one] at this
    exact this

/-! ## Bracket propagation through a two-step chain -/

/-- **One-step bracket.** If `G(a) = G(a₀) + L`, `a₀ ∈ [A1, A2]`, and the sign checks
`G(A1) + L < G(B1)`, `G(B2) < G(A2) + L` hold, then `a ∈ (B1, B2)`. Only monotonicity of
`G` is used. -/
theorem step_bracket {b0 c L A1 A2 B1 B2 a0 a : ℝ} (hb0 : 0 < b0) (hc : 0 ≤ c)
    (hA1 : 0 < A1) (hB1 : 0 < B1) (hB2 : 0 < B2) (hA1a : A1 ≤ a0) (haA2 : a0 ≤ A2)
    (n1 : twoLoopG b0 c A1 + L < twoLoopG b0 c B1)
    (n2 : twoLoopG b0 c B2 < twoLoopG b0 c A2 + L)
    (ha : 0 < a) (h : twoLoopG b0 c a = twoLoopG b0 c a0 + L) : B1 < a ∧ a < B2 := by
  have S := (twoLoopG_strictAntiOn hb0 hc).antitoneOn
  have ha0 : (0 : ℝ) < a0 := lt_of_lt_of_le hA1 hA1a
  have hA2 : (0 : ℝ) < A2 := lt_of_lt_of_le ha0 haA2
  have g0lo : twoLoopG b0 c A2 ≤ twoLoopG b0 c a0 :=
    S (Set.mem_Ioi.mpr ha0) (Set.mem_Ioi.mpr hA2) haA2
  have g0hi : twoLoopG b0 c a0 ≤ twoLoopG b0 c A1 :=
    S (Set.mem_Ioi.mpr hA1) (Set.mem_Ioi.mpr ha0) hA1a
  constructor
  · by_contra h0
    have := S (Set.mem_Ioi.mpr ha) (Set.mem_Ioi.mpr hB1) (not_lt.mp h0)
    linarith
  · by_contra h0
    have := S (Set.mem_Ioi.mpr hB2) (Set.mem_Ioi.mpr ha) (not_lt.mp h0)
    linarith


/-- **Bracket propagation.** For a two-step chain `a₀ → ab → aτ` with
`G₅(ab) = G₅(a₀) + L1` and `G₄(aτ) = G₄(ab) + L2`, four sign checks of `G` at the bracket
end points (`n1`–`n4`) and `a₀ ∈ [A1, A2]` give `ab ∈ (B1, B2)` and `aτ ∈ (T1, T2)`.
Only monotonicity of `G` is used. -/
theorem chain_bracket {b05 c5 b04 c4 L1 L2 A1 A2 B1 B2 T1 T2 a0 ab aτ : ℝ}
    (hb05 : 0 < b05) (hc5 : 0 ≤ c5) (hb04 : 0 < b04) (hc4 : 0 ≤ c4)
    (hA1 : 0 < A1) (hB1 : 0 < B1) (hB2 : 0 < B2) (hT1 : 0 < T1) (hT2 : 0 < T2)
    (hA1a : A1 ≤ a0) (haA2 : a0 ≤ A2)
    (n1 : twoLoopG b05 c5 A1 + L1 < twoLoopG b05 c5 B1)
    (n2 : twoLoopG b05 c5 B2 < twoLoopG b05 c5 A2 + L1)
    (n3 : twoLoopG b04 c4 B1 + L2 < twoLoopG b04 c4 T1)
    (n4 : twoLoopG b04 c4 T2 < twoLoopG b04 c4 B2 + L2)
    (hab : 0 < ab) (h1 : twoLoopG b05 c5 ab = twoLoopG b05 c5 a0 + L1)
    (haτ : 0 < aτ) (h2 : twoLoopG b04 c4 aτ = twoLoopG b04 c4 ab + L2) :
    (B1 < ab ∧ ab < B2) ∧ (T1 < aτ ∧ aτ < T2) := by
  obtain ⟨hb1, hb2⟩ := step_bracket hb05 hc5 hA1 hB1 hB2 hA1a haA2 n1 n2 hab h1
  exact ⟨⟨hb1, hb2⟩, step_bracket hb04 hc4 hB1 hT1 hT2 hb1.le hb2.le n3 n4 haτ h2⟩

/-- **Existence for a two-step chain.** Under the same four sign checks, a chain
`a₀ → ab → aτ` exists, with `ab ∈ [B1, B2]` and `aτ ∈ [T1, T2]`. -/
theorem chain_exists {b05 c5 b04 c4 L1 L2 A1 A2 B1 B2 T1 T2 a0 : ℝ}
    (hb05 : 0 < b05) (hc5 : 0 ≤ c5) (hb04 : 0 < b04) (hc4 : 0 ≤ c4)
    (hA1 : 0 < A1) (hB1 : 0 < B1) (hT1 : 0 < T1) (hB12 : B1 ≤ B2) (hT12 : T1 ≤ T2)
    (hA1a : A1 ≤ a0) (haA2 : a0 ≤ A2)
    (n1 : twoLoopG b05 c5 A1 + L1 < twoLoopG b05 c5 B1)
    (n2 : twoLoopG b05 c5 B2 < twoLoopG b05 c5 A2 + L1)
    (n3 : twoLoopG b04 c4 B1 + L2 < twoLoopG b04 c4 T1)
    (n4 : twoLoopG b04 c4 T2 < twoLoopG b04 c4 B2 + L2) :
    ∃ ab aτ : ℝ, (0 < ab ∧ twoLoopG b05 c5 ab = twoLoopG b05 c5 a0 + L1) ∧
      (0 < aτ ∧ twoLoopG b04 c4 aτ = twoLoopG b04 c4 ab + L2) := by
  have S5 := (twoLoopG_strictAntiOn hb05 hc5).antitoneOn
  have S4 := (twoLoopG_strictAntiOn hb04 hc4).antitoneOn
  have ha0 : (0 : ℝ) < a0 := lt_of_lt_of_le hA1 hA1a
  have hA2 : (0 : ℝ) < A2 := lt_of_lt_of_le ha0 haA2
  have g0lo : twoLoopG b05 c5 A2 ≤ twoLoopG b05 c5 a0 :=
    S5 (Set.mem_Ioi.mpr ha0) (Set.mem_Ioi.mpr hA2) haA2
  have g0hi : twoLoopG b05 c5 a0 ≤ twoLoopG b05 c5 A1 :=
    S5 (Set.mem_Ioi.mpr hA1) (Set.mem_Ioi.mpr ha0) hA1a
  obtain ⟨ab, hab, hGab⟩ := exists_twoLoopG_eq hb05 hc5 hB1 hB12
    (c := twoLoopG b05 c5 a0 + L1) (by linarith) (by linarith)
  have hab0 : 0 < ab := lt_of_lt_of_le hB1 hab.1
  have hB2 : 0 < B2 := lt_of_lt_of_le hB1 hB12
  have g4lo : twoLoopG b04 c4 B2 ≤ twoLoopG b04 c4 ab :=
    S4 (Set.mem_Ioi.mpr hab0) (Set.mem_Ioi.mpr hB2) hab.2
  have g4hi : twoLoopG b04 c4 ab ≤ twoLoopG b04 c4 B1 :=
    S4 (Set.mem_Ioi.mpr hB1) (Set.mem_Ioi.mpr hab0) hab.1
  obtain ⟨aτ, haτ, hGaτ⟩ := exists_twoLoopG_eq hb04 hc4 hT1 hT12
    (c := twoLoopG b04 c4 ab + L2) (by linarith) (by linarith)
  exact ⟨ab, aτ, ⟨hab0, hGab⟩, ⟨lt_of_lt_of_le hT1 haτ.1, hGaτ⟩⟩

/-! ## Logarithms of rationals -/

/-- **Two-sided `log` bracket from the Taylor series.** If `q = (1 − x)/2^k` with
`|x| = ax < 1`, then `log q` lies within `ax^(n+1)/(1 − ax)` of
`−Σ_{i<n} x^(i+1)/(i+1) − k log 2`, with `log 2` bracketed by Mathlib's 10-digit bounds.
Instances below check `hlo`, `hhi` by exact rational arithmetic. -/
theorem log_bounds_of_series {q x ax lo hi : ℝ} (k n : ℕ) (hax : |x| = ax) (hax1 : ax < 1)
    (hq : q = (1 - x) / 2 ^ k)
    (hlo : lo ≤ -(∑ i ∈ Finset.range n, x ^ (i + 1) / (i + 1)) - ax ^ (n + 1) / (1 - ax) -
      k * (6931471808 / 10 ^ 10))
    (hhi : -(∑ i ∈ Finset.range n, x ^ (i + 1) / (i + 1)) + ax ^ (n + 1) / (1 - ax) -
      k * (6931471803 / 10 ^ 10) ≤ hi) :
    lo ≤ Real.log q ∧ Real.log q ≤ hi := by
  have hx1 : |x| < 1 := hax ▸ hax1
  have h := Real.abs_log_sub_add_sum_range_le hx1 n
  rw [hax, abs_le] at h
  have hpos : 0 < 1 - x := by linarith [le_abs_self x]
  have hlog : Real.log q = Real.log (1 - x) - k * Real.log 2 := by
    rw [hq, Real.log_div hpos.ne' (by positivity), Real.log_pow]
  have l1 := Real.log_two_gt_d9
  have l2 := Real.log_two_lt_d9
  have hk : (0 : ℝ) ≤ k := Nat.cast_nonneg k
  have e1 : (k : ℝ) * Real.log 2 ≤ k * (6931471808 / 10 ^ 10) :=
    mul_le_mul_of_nonneg_left (by norm_num at l2 ⊢; linarith) hk
  have e2 : (k : ℝ) * (6931471803 / 10 ^ 10) ≤ k * Real.log 2 :=
    mul_le_mul_of_nonneg_left (by norm_num at l1 ⊢; linarith) hk
  rw [hlog]
  constructor <;> linarith [h.1, h.2]

/-! ### Brackets for the logarithms that occur

`L1 = ln(m_b²/M_Z²)` and `L2 = ln(m_τ²/m_b²) = 2 ln(m_τ/m_b)` are the scale logarithms. The
others are `ln(a/(β₀ + β₁ a))` at the bracket end points: prefixes `tlc` (two loops,
central input), `tlb` (two loops, 1σ input band); suffix `A` for `a(M_Z)`, `B…f`/`B…r`
for `a(m_b)` under `n_f = 5`/`n_f = 4` coefficients, `T` for `a(m_τ)`. Every bound is
checked by exact rational arithmetic; widths are below `10⁻⁶`. -/

/-- `log` bracket for `L1`: `q = (1 - x)/2^9` with `|x| ≈ 0.077`, 5 series terms. -/
theorem log_L1_bounds :
    (-12327579 / 2000000 : ℝ) ≤ Real.log (17497489 / 8315251344 : ℝ) ∧ Real.log (17497489 / 8315251344 : ℝ) ≤ (-61637889 / 10000000 : ℝ) :=
  log_bounds_of_series (x := (-40216439 / 519703209 : ℝ)) (ax := (40216439 / 519703209 : ℝ)) 9 5
    (by rw [abs_of_neg (by norm_num)]; norm_num) (by norm_num) (by norm_num)
    (by norm_num [Finset.sum_range_succ]) (by norm_num [Finset.sum_range_succ])

/-- `log` bracket for `L2h`: `q = (1 - x)/2^1` with `|x| ≈ 0.150`, 8 series terms. -/
theorem log_L2h_bounds :
    (-1070177 / 1250000 : ℝ) ≤ Real.log (177693 / 418300 : ℝ) ∧ Real.log (177693 / 418300 : ℝ) ≤ (-4280707 / 5000000 : ℝ) :=
  log_bounds_of_series (x := (31457 / 209150 : ℝ)) (ax := (31457 / 209150 : ℝ)) 1 8
    (abs_of_pos (by norm_num)) (by norm_num) (by norm_num)
    (by norm_num [Finset.sum_range_succ]) (by norm_num [Finset.sum_range_succ])

/-- `log` bracket for `tlc_A1`: `q = (1 - x)/2^10` with `|x| ≈ 0.197`, 9 series terms. -/
theorem log_tlc_A1_bounds :
    (-6751253 / 1000000 : ℝ) ≤ Real.log (281703 / 240892516 : ℝ) ∧ Real.log (281703 / 240892516 : ℝ) ≤ (-33756263 / 5000000 : ℝ) :=
  log_bounds_of_series (x := (-11892839 / 60223129 : ℝ)) (ax := (11892839 / 60223129 : ℝ)) 10 9
    (by rw [abs_of_neg (by norm_num)]; norm_num) (by norm_num) (by norm_num)
    (by norm_num [Finset.sum_range_succ]) (by norm_num [Finset.sum_range_succ])

/-- `log` bracket for `tlc_B1f`: `q = (1 - x)/2^9` with `|x| ≈ 0.090`, 6 series terms. -/
theorem log_tlc_B1f_bounds :
    (-61521311 / 10000000 : ℝ) ≤ Real.log (8893 / 4177196 : ℝ) ∧ Real.log (8893 / 4177196 : ℝ) ≤ (-61521309 / 10000000 : ℝ) :=
  log_bounds_of_series (x := (-94005 / 1044299 : ℝ)) (ax := (94005 / 1044299 : ℝ)) 9 6
    (by rw [abs_of_neg (by norm_num)]; norm_num) (by norm_num) (by norm_num)
    (by norm_num [Finset.sum_range_succ]) (by norm_num [Finset.sum_range_succ])

/-- `log` bracket for `tlc_A2`: `q = (1 - x)/2^10` with `|x| ≈ 0.197`, 9 series terms. -/
theorem log_tlc_A2_bounds :
    (-16878107 / 2500000 : ℝ) ≤ Real.log (46951 / 40148772 : ℝ) ∧ Real.log (46951 / 40148772 : ℝ) ≤ (-2700497 / 400000 : ℝ) :=
  log_bounds_of_series (x := (-1982263 / 10037193 : ℝ)) (ax := (1982263 / 10037193 : ℝ)) 10 9
    (by rw [abs_of_neg (by norm_num)]; norm_num) (by norm_num) (by norm_num)
    (by norm_num [Finset.sum_range_succ]) (by norm_num [Finset.sum_range_succ])

/-- `log` bracket for `tlc_B2f`: `q = (1 - x)/2^9` with `|x| ≈ 0.090`, 6 series terms. -/
theorem log_tlc_B2f_bounds :
    (-15379683 / 2500000 : ℝ) ≤ Real.log (53373 / 25063756 : ℝ) ∧ Real.log (53373 / 25063756 : ℝ) ≤ (-6151873 / 1000000 : ℝ) :=
  log_bounds_of_series (x := (-565805 / 6265939 : ℝ)) (ax := (565805 / 6265939 : ℝ)) 9 6
    (by rw [abs_of_neg (by norm_num)]; norm_num) (by norm_num) (by norm_num)
    (by norm_num [Finset.sum_range_succ]) (by norm_num [Finset.sum_range_succ])

/-- `log` bracket for `tlc_B1r`: `q = (1 - x)/2^9` with `|x| ≈ 0.015`, 3 series terms. -/
theorem log_tlc_B1r_bounds :
    (-15633931 / 2500000 : ℝ) ≤ Real.log (8893 / 4623174 : ℝ) ∧ Real.log (8893 / 4623174 : ℝ) ≤ (-31267861 / 5000000 : ℝ) :=
  log_bounds_of_series (x := (34979 / 2311587 : ℝ)) (ax := (34979 / 2311587 : ℝ)) 9 3
    (abs_of_pos (by norm_num)) (by norm_num) (by norm_num)
    (by norm_num [Finset.sum_range_succ]) (by norm_num [Finset.sum_range_succ])

/-- `log` bracket for `tlc_T1`: `q = (1 - x)/2^9` with `|x| ≈ 0.327`, 13 series terms. -/
theorem log_tlc_T1_bounds :
    (-5955573 / 1000000 : ℝ) ≤ Real.log (6227 / 2402986 : ℝ) ∧ Real.log (6227 / 2402986 : ℝ) ≤ (-14888931 / 2500000 : ℝ) :=
  log_bounds_of_series (x := (-392619 / 1201493 : ℝ)) (ax := (392619 / 1201493 : ℝ)) 9 13
    (by rw [abs_of_neg (by norm_num)]; norm_num) (by norm_num) (by norm_num)
    (by norm_num [Finset.sum_range_succ]) (by norm_num [Finset.sum_range_succ])

/-- `log` bracket for `tlc_B2r`: `q = (1 - x)/2^9` with `|x| ≈ 0.015`, 3 series terms. -/
theorem log_tlc_B2r_bounds :
    (-62533191 / 10000000 : ℝ) ≤ Real.log (53373 / 27739814 : ℝ) ∧ Real.log (53373 / 27739814 : ℝ) ≤ (-62533189 / 10000000 : ℝ) :=
  log_bounds_of_series (x := (206419 / 13869907 : ℝ)) (ax := (206419 / 13869907 : ℝ)) 9 3
    (abs_of_pos (by norm_num)) (by norm_num) (by norm_num)
    (by norm_num [Finset.sum_range_succ]) (by norm_num [Finset.sum_range_succ])

/-- `log` bracket for `tlc_T2`: `q = (1 - x)/2^9` with `|x| ≈ 0.330`, 14 series terms. -/
theorem log_tlc_T2_bounds :
    (-1488207 / 250000 : ℝ) ≤ Real.log (74961 / 28847998 : ℝ) ∧ Real.log (74961 / 28847998 : ℝ) ≤ (-29764139 / 5000000 : ℝ) :=
  log_bounds_of_series (x := (-4766017 / 14423999 : ℝ)) (ax := (4766017 / 14423999 : ℝ)) 9 14
    (by rw [abs_of_neg (by norm_num)]; norm_num) (by norm_num) (by norm_num)
    (by norm_num [Finset.sum_range_succ]) (by norm_num [Finset.sum_range_succ])

/-- `log` bracket for `tlb_A1`: `q = (1 - x)/2^10` with `|x| ≈ 0.189`, 9 series terms. -/
theorem log_tlb_A1_bounds :
    (-8448267 / 1250000 : ℝ) ≤ Real.log (13977 / 12040444 : ℝ) ∧ Real.log (13977 / 12040444 : ℝ) ≤ (-67586133 / 10000000 : ℝ) :=
  log_bounds_of_series (x := (-568001 / 3010111 : ℝ)) (ax := (568001 / 3010111 : ℝ)) 10 9
    (by rw [abs_of_neg (by norm_num)]; norm_num) (by norm_num) (by norm_num)
    (by norm_num [Finset.sum_range_succ]) (by norm_num [Finset.sum_range_succ])

/-- `log` bracket for `tlb_B1f`: `q = (1 - x)/2^9` with `|x| ≈ 0.071`, 5 series terms. -/
theorem log_tlb_B1f_bounds :
    (-61696469 / 10000000 : ℝ) ≤ Real.log (349 / 166828 : ℝ) ∧ Real.log (349 / 166828 : ℝ) ≤ (-12339293 / 2000000 : ℝ) :=
  log_bounds_of_series (x := (-2965 / 41707 : ℝ)) (ax := (2965 / 41707 : ℝ)) 9 5
    (by rw [abs_of_neg (by norm_num)]; norm_num) (by norm_num) (by norm_num)
    (by norm_num [Finset.sum_range_succ]) (by norm_num [Finset.sum_range_succ])

/-- `log` bracket for `tlb_A2`: `q = (1 - x)/2^10` with `|x| ≈ 0.206`, 9 series terms. -/
theorem log_tlb_A2_bounds :
    (-67439713 / 10000000 : ℝ) ≤ Real.log (14193 / 12048796 : ℝ) ∧ Real.log (14193 / 12048796 : ℝ) ≤ (-67439709 / 10000000 : ℝ) :=
  log_bounds_of_series (x := (-621209 / 3012199 : ℝ)) (ax := (621209 / 3012199 : ℝ)) 10 9
    (by rw [abs_of_neg (by norm_num)]; norm_num) (by norm_num) (by norm_num)
    (by norm_num [Finset.sum_range_succ]) (by norm_num [Finset.sum_range_succ])

/-- `log` bracket for `tlb_B2f`: `q = (1 - x)/2^9` with `|x| ≈ 0.110`, 6 series terms. -/
theorem log_tlb_B2f_bounds :
    (-61335557 / 10000000 : ℝ) ≤ Real.log (1089 / 502108 : ℝ) ∧ Real.log (1089 / 502108 : ℝ) ≤ (-61335551 / 10000000 : ℝ) :=
  log_bounds_of_series (x := (-13865 / 125527 : ℝ)) (ax := (13865 / 125527 : ℝ)) 9 6
    (by rw [abs_of_neg (by norm_num)]; norm_num) (by norm_num) (by norm_num)
    (by norm_num [Finset.sum_range_succ]) (by norm_num [Finset.sum_range_succ])

/-- `log` bracket for `tlb_B1r`: `q = (1 - x)/2^9` with `|x| ≈ 0.032`, 4 series terms. -/
theorem log_tlb_B1r_bounds :
    (-15676943 / 2500000 : ℝ) ≤ Real.log (349 / 184582 : ℝ) ∧ Real.log (349 / 184582 : ℝ) ≤ (-62707771 / 10000000 : ℝ) :=
  log_bounds_of_series (x := (2947 / 92291 : ℝ)) (ax := (2947 / 92291 : ℝ)) 9 4
    (abs_of_pos (by norm_num)) (by norm_num) (by norm_num)
    (by norm_num [Finset.sum_range_succ]) (by norm_num [Finset.sum_range_succ])

/-- `log` bracket for `tlb_T1`: `q = (1 - x)/2^9` with `|x| ≈ 0.279`, 12 series terms. -/
theorem log_tlb_T1_bounds :
    (-11984869 / 2000000 : ℝ) ≤ Real.log (35811 / 14338298 : ℝ) ∧ Real.log (35811 / 14338298 : ℝ) ≤ (-29962171 / 5000000 : ℝ) :=
  log_bounds_of_series (x := (-1998467 / 7169149 : ℝ)) (ax := (1998467 / 7169149 : ℝ)) 9 12
    (by rw [abs_of_neg (by norm_num)]; norm_num) (by norm_num) (by norm_num)
    (by norm_num [Finset.sum_range_succ]) (by norm_num [Finset.sum_range_succ])

/-- `log` bracket for `tlb_B2r`: `q = (1 - x)/2^9` with `|x| ≈ 0.003`, 2 series terms. -/
theorem log_tlb_B2r_bounds :
    (-62353323 / 10000000 : ℝ) ≤ Real.log (1089 / 555902 : ℝ) ∧ Real.log (1089 / 555902 : ℝ) ≤ (-62353321 / 10000000 : ℝ) :=
  log_bounds_of_series (x := (-833 / 277951 : ℝ)) (ax := (833 / 277951 : ℝ)) 9 2
    (by rw [abs_of_neg (by norm_num)]; norm_num) (by norm_num) (by norm_num)
    (by norm_num [Finset.sum_range_succ]) (by norm_num [Finset.sum_range_succ])

/-- `log` bracket for `tlb_T2`: `q = (1 - x)/2^8` with `|x| ≈ 0.309`, 13 series terms. -/
theorem log_tlb_T2_bounds :
    (-29575697 / 5000000 : ℝ) ≤ Real.log (78303 / 29019554 : ℝ) ∧ Real.log (78303 / 29019554 : ℝ) ≤ (-59151391 / 10000000 : ℝ) :=
  log_bounds_of_series (x := (4486993 / 14509777 : ℝ)) (ax := (4486993 / 14509777 : ℝ)) 8 13
    (abs_of_pos (by norm_num)) (by norm_num) (by norm_num)
    (by norm_num [Finset.sum_range_succ]) (by norm_num [Finset.sum_range_succ])

/-! ### Sign checks of `G` at the bracket end points

`n1`–`n4` are the four hypotheses of `chain_bracket` for each configuration: `tlc`
(two loops, central input `a(M_Z) ∈ [0.0093901, 0.0093902]`, brackets `a(m_b) ∈
(0.017786, 0.017791)`, `a(m_τ) ∈ (0.024908, 0.024987)`), `tlb` (two loops, input band
`a(M_Z) ∈ [0.009318, 0.009462]`, `a(m_τ) ∈ (0.023874, 0.026101)`), `olc` and `olb` (one
loop, `β₁ = 0`, central and band). -/

theorem tlc_n1 :
    twoLoopG (23 / 3) (116 / 3) (93901 / 10000000) + Real.log (17497489 / 8315251344 : ℝ) < twoLoopG (23 / 3) (116 / 3) (8893 / 500000) := by
  have eA : twoLoopG (23 / 3) (116 / 3) (93901 / 10000000) = (30000000 / 2159723 : ℝ) + (348 / 529 : ℝ) * Real.log (281703 / 240892516 : ℝ) :=
    twoLoopG_eval (by norm_num) (by norm_num) (by norm_num)
  have eB : twoLoopG (23 / 3) (116 / 3) (8893 / 500000) = (1500000 / 204539 : ℝ) + (348 / 529 : ℝ) * Real.log (8893 / 4177196 : ℝ) :=
    twoLoopG_eval (by norm_num) (by norm_num) (by norm_num)
  linarith [eA, eB, log_L1_bounds.2, log_tlc_A1_bounds.2, log_tlc_B1f_bounds.1]

theorem tlc_n2 :
    twoLoopG (23 / 3) (116 / 3) (17791 / 1000000) < twoLoopG (23 / 3) (116 / 3) (46951 / 5000000) + Real.log (17497489 / 8315251344 : ℝ) := by
  have eB : twoLoopG (23 / 3) (116 / 3) (17791 / 1000000) = (3000000 / 409193 : ℝ) + (348 / 529 : ℝ) * Real.log (53373 / 25063756 : ℝ) :=
    twoLoopG_eval (by norm_num) (by norm_num) (by norm_num)
  have eA : twoLoopG (23 / 3) (116 / 3) (46951 / 5000000) = (15000000 / 1079873 : ℝ) + (348 / 529 : ℝ) * Real.log (46951 / 40148772 : ℝ) :=
    twoLoopG_eval (by norm_num) (by norm_num) (by norm_num)
  linarith [eB, eA, log_L1_bounds.1, log_tlc_B2f_bounds.2, log_tlc_A2_bounds.1]

theorem tlc_n3 :
    twoLoopG (25 / 3) (154 / 3) (8893 / 500000) + 2 * Real.log (177693 / 418300 : ℝ) < twoLoopG (25 / 3) (154 / 3) (6227 / 250000) := by
  have eB : twoLoopG (25 / 3) (154 / 3) (8893 / 500000) = (60000 / 8893 : ℝ) + (462 / 625 : ℝ) * Real.log (8893 / 4623174 : ℝ) :=
    twoLoopG_eval (by norm_num) (by norm_num) (by norm_num)
  have eT : twoLoopG (25 / 3) (154 / 3) (6227 / 250000) = (30000 / 6227 : ℝ) + (462 / 625 : ℝ) * Real.log (6227 / 2402986 : ℝ) :=
    twoLoopG_eval (by norm_num) (by norm_num) (by norm_num)
  linarith [eB, eT, log_L2h_bounds.2, log_tlc_B1r_bounds.2, log_tlc_T1_bounds.1]

theorem tlc_n4 :
    twoLoopG (25 / 3) (154 / 3) (24987 / 1000000) < twoLoopG (25 / 3) (154 / 3) (17791 / 1000000) + 2 * Real.log (177693 / 418300 : ℝ) := by
  have eT : twoLoopG (25 / 3) (154 / 3) (24987 / 1000000) = (40000 / 8329 : ℝ) + (462 / 625 : ℝ) * Real.log (74961 / 28847998 : ℝ) :=
    twoLoopG_eval (by norm_num) (by norm_num) (by norm_num)
  have eB : twoLoopG (25 / 3) (154 / 3) (17791 / 1000000) = (120000 / 17791 : ℝ) + (462 / 625 : ℝ) * Real.log (53373 / 27739814 : ℝ) :=
    twoLoopG_eval (by norm_num) (by norm_num) (by norm_num)
  linarith [eT, eB, log_L2h_bounds.1, log_tlc_T2_bounds.2, log_tlc_B2r_bounds.1]

theorem tlb_n1 :
    twoLoopG (23 / 3) (116 / 3) (4659 / 500000) + Real.log (17497489 / 8315251344 : ℝ) < twoLoopG (23 / 3) (116 / 3) (349 / 20000) := by
  have eA : twoLoopG (23 / 3) (116 / 3) (4659 / 500000) = (500000 / 35719 : ℝ) + (348 / 529 : ℝ) * Real.log (13977 / 12040444 : ℝ) :=
    twoLoopG_eval (by norm_num) (by norm_num) (by norm_num)
  have eB : twoLoopG (23 / 3) (116 / 3) (349 / 20000) = (60000 / 8027 : ℝ) + (348 / 529 : ℝ) * Real.log (349 / 166828 : ℝ) :=
    twoLoopG_eval (by norm_num) (by norm_num) (by norm_num)
  linarith [eA, eB, log_L1_bounds.2, log_tlb_A1_bounds.2, log_tlb_B1f_bounds.1]

theorem tlb_n2 :
    twoLoopG (23 / 3) (116 / 3) (363 / 20000) < twoLoopG (23 / 3) (116 / 3) (4731 / 500000) + Real.log (17497489 / 8315251344 : ℝ) := by
  have eB : twoLoopG (23 / 3) (116 / 3) (363 / 20000) = (20000 / 2783 : ℝ) + (348 / 529 : ℝ) * Real.log (1089 / 502108 : ℝ) :=
    twoLoopG_eval (by norm_num) (by norm_num) (by norm_num)
  have eA : twoLoopG (23 / 3) (116 / 3) (4731 / 500000) = (500000 / 36271 : ℝ) + (348 / 529 : ℝ) * Real.log (14193 / 12048796 : ℝ) :=
    twoLoopG_eval (by norm_num) (by norm_num) (by norm_num)
  linarith [eB, eA, log_L1_bounds.1, log_tlb_B2f_bounds.2, log_tlb_A2_bounds.1]

theorem tlb_n3 :
    twoLoopG (25 / 3) (154 / 3) (349 / 20000) + 2 * Real.log (177693 / 418300 : ℝ) < twoLoopG (25 / 3) (154 / 3) (11937 / 500000) := by
  have eB : twoLoopG (25 / 3) (154 / 3) (349 / 20000) = (2400 / 349 : ℝ) + (462 / 625 : ℝ) * Real.log (349 / 184582 : ℝ) :=
    twoLoopG_eval (by norm_num) (by norm_num) (by norm_num)
  have eT : twoLoopG (25 / 3) (154 / 3) (11937 / 500000) = (20000 / 3979 : ℝ) + (462 / 625 : ℝ) * Real.log (35811 / 14338298 : ℝ) :=
    twoLoopG_eval (by norm_num) (by norm_num) (by norm_num)
  linarith [eB, eT, log_L2h_bounds.2, log_tlb_B1r_bounds.2, log_tlb_T1_bounds.1]

theorem tlb_n4 :
    twoLoopG (25 / 3) (154 / 3) (26101 / 1000000) < twoLoopG (25 / 3) (154 / 3) (363 / 20000) + 2 * Real.log (177693 / 418300 : ℝ) := by
  have eT : twoLoopG (25 / 3) (154 / 3) (26101 / 1000000) = (120000 / 26101 : ℝ) + (462 / 625 : ℝ) * Real.log (78303 / 29019554 : ℝ) :=
    twoLoopG_eval (by norm_num) (by norm_num) (by norm_num)
  have eB : twoLoopG (25 / 3) (154 / 3) (363 / 20000) = (800 / 121 : ℝ) + (462 / 625 : ℝ) * Real.log (1089 / 555902 : ℝ) :=
    twoLoopG_eval (by norm_num) (by norm_num) (by norm_num)
  linarith [eT, eB, log_L2h_bounds.1, log_tlb_T2_bounds.2, log_tlb_B2r_bounds.1]

theorem olc_n1 :
    twoLoopG (23 / 3) (0) (93901 / 10000000) + Real.log (17497489 / 8315251344 : ℝ) < twoLoopG (23 / 3) (0) (1687 / 100000) := by
  have eA : twoLoopG (23 / 3) (0) (93901 / 10000000) = (30000000 / 2159723 : ℝ) := by
    rw [twoLoopG_zero_b1]; norm_num
  have eB : twoLoopG (23 / 3) (0) (1687 / 100000) = (300000 / 38801 : ℝ) := by
    rw [twoLoopG_zero_b1]; norm_num
  linarith [eA, eB, log_L1_bounds.2]

theorem olc_n2 :
    twoLoopG (23 / 3) (0) (1689 / 100000) < twoLoopG (23 / 3) (0) (46951 / 5000000) + Real.log (17497489 / 8315251344 : ℝ) := by
  have eB : twoLoopG (23 / 3) (0) (1689 / 100000) = (100000 / 12949 : ℝ) := by
    rw [twoLoopG_zero_b1]; norm_num
  have eA : twoLoopG (23 / 3) (0) (46951 / 5000000) = (15000000 / 1079873 : ℝ) := by
    rw [twoLoopG_zero_b1]; norm_num
  linarith [eB, eA, log_L1_bounds.1]

theorem olc_n3 :
    twoLoopG (25 / 3) (0) (1687 / 100000) + 2 * Real.log (177693 / 418300 : ℝ) < twoLoopG (25 / 3) (0) (22203 / 1000000) := by
  have eB : twoLoopG (25 / 3) (0) (1687 / 100000) = (12000 / 1687 : ℝ) := by
    rw [twoLoopG_zero_b1]; norm_num
  have eT : twoLoopG (25 / 3) (0) (22203 / 1000000) = (40000 / 7401 : ℝ) := by
    rw [twoLoopG_zero_b1]; norm_num
  linarith [eB, eT, log_L2h_bounds.2]

theorem olc_n4 :
    twoLoopG (25 / 3) (0) (22281 / 1000000) < twoLoopG (25 / 3) (0) (1689 / 100000) + 2 * Real.log (177693 / 418300 : ℝ) := by
  have eT : twoLoopG (25 / 3) (0) (22281 / 1000000) = (40000 / 7427 : ℝ) := by
    rw [twoLoopG_zero_b1]; norm_num
  have eB : twoLoopG (25 / 3) (0) (1689 / 100000) = (4000 / 563 : ℝ) := by
    rw [twoLoopG_zero_b1]; norm_num
  linarith [eT, eB, log_L2h_bounds.1]

theorem olb_n1 :
    twoLoopG (23 / 3) (0) (4659 / 500000) + Real.log (17497489 / 8315251344 : ℝ) < twoLoopG (23 / 3) (0) (33 / 2000) := by
  have eA : twoLoopG (23 / 3) (0) (4659 / 500000) = (500000 / 35719 : ℝ) := by
    rw [twoLoopG_zero_b1]; norm_num
  have eB : twoLoopG (23 / 3) (0) (33 / 2000) = (2000 / 253 : ℝ) := by
    rw [twoLoopG_zero_b1]; norm_num
  linarith [eA, eB, log_L1_bounds.2]

theorem olb_n2 :
    twoLoopG (23 / 3) (0) (173 / 10000) < twoLoopG (23 / 3) (0) (4731 / 500000) + Real.log (17497489 / 8315251344 : ℝ) := by
  have eB : twoLoopG (23 / 3) (0) (173 / 10000) = (30000 / 3979 : ℝ) := by
    rw [twoLoopG_zero_b1]; norm_num
  have eA : twoLoopG (23 / 3) (0) (4731 / 500000) = (500000 / 36271 : ℝ) := by
    rw [twoLoopG_zero_b1]; norm_num
  linarith [eB, eA, log_L1_bounds.1]

theorem olb_n3 :
    twoLoopG (25 / 3) (0) (33 / 2000) + 2 * Real.log (177693 / 418300 : ℝ) < twoLoopG (25 / 3) (0) (21 / 1000) := by
  have eB : twoLoopG (25 / 3) (0) (33 / 2000) = (80 / 11 : ℝ) := by
    rw [twoLoopG_zero_b1]; norm_num
  have eT : twoLoopG (25 / 3) (0) (21 / 1000) = (40 / 7 : ℝ) := by
    rw [twoLoopG_zero_b1]; norm_num
  linarith [eB, eT, log_L2h_bounds.2]

theorem olb_n4 :
    twoLoopG (25 / 3) (0) (2387 / 100000) < twoLoopG (25 / 3) (0) (173 / 10000) + 2 * Real.log (177693 / 418300 : ℝ) := by
  have eT : twoLoopG (25 / 3) (0) (2387 / 100000) = (12000 / 2387 : ℝ) := by
    rw [twoLoopG_zero_b1]; norm_num
  have eB : twoLoopG (25 / 3) (0) (173 / 10000) = (1200 / 173 : ℝ) := by
    rw [twoLoopG_zero_b1]; norm_num
  linarith [eT, eB, log_L2h_bounds.1]

/-! ## Inputs: scales, coefficients, measured couplings -/

/-- `M_Z` in GeV, from `z_boson_mass` (PDG 2024: 91.1880 GeV). -/
noncomputable def mZ : ℝ := (z_boson_mass.value : ℝ)

/-- `m̄_b(m̄_b)` in GeV, from `bottom_quark_mass` (PDG 2024: 4.183 GeV). -/
noncomputable def mB : ℝ := (bottom_quark_mass.value : ℝ)

/-- `m_τ` in GeV; `tau_lepton_mass` is in MeV (PDG 2024: 1776.93 MeV). -/
noncomputable def mTau : ℝ := (tau_lepton_mass.value : ℝ) / 1000

theorem mZ_eq : mZ = 22797 / 250 := by norm_num [mZ, z_boson_mass]

theorem mB_eq : mB = 4183 / 1000 := by norm_num [mB, bottom_quark_mass]

theorem mTau_eq : mTau = 177693 / 100000 := by norm_num [mTau, tau_lepton_mass]

theorem mB_pos : 0 < mB := by rw [mB_eq]; norm_num

theorem mTau_pos : 0 < mTau := by rw [mTau_eq]; norm_num

theorem mB_le_mZ : mB ≤ mZ := by rw [mB_eq, mZ_eq]; norm_num

theorem mTau_le_mB : mTau ≤ mB := by rw [mTau_eq, mB_eq]; norm_num

/-- `β₀(n_f = 5) = 23/3` from `QCDTest`'s `qcd_w9_beta0`. -/
theorem beta0_five : qcd_w9_beta0 3 5 = 23 / 3 := by
  unfold qcd_w9_beta0 qcd_w5_casimirAdj; norm_num

/-- `β₀(n_f = 4) = 25/3`. -/
theorem beta0_four : qcd_w9_beta0 3 4 = 25 / 3 := by
  unfold qcd_w9_beta0 qcd_w5_casimirAdj; norm_num

/-- `β₁(n_f = 5) = 116/3` from `QCDTest`'s `qcd_w23_twoLoopBeta1`. -/
theorem beta1_five : qcd_w23_twoLoopBeta1 3 5 = 116 / 3 := by
  unfold qcd_w23_twoLoopBeta1 qcd_w5_casimirAdj qcd_w5_casimirFund; norm_num

/-- `β₁(n_f = 4) = 154/3`. -/
theorem beta1_four : qcd_w23_twoLoopBeta1 3 4 = 154 / 3 := by
  unfold qcd_w23_twoLoopBeta1 qcd_w5_casimirAdj qcd_w5_casimirFund; norm_num

/-- The scale logarithm of the `n_f = 5` step: `ln(m_b²/M_Z²) = ln((4183/91188)²)`. -/
theorem logL1_eq : Real.log (mB ^ 2 / mZ ^ 2) = Real.log (17497489 / 8315251344 : ℝ) := by
  rw [mB_eq, mZ_eq]; norm_num

/-- The scale logarithm of the `n_f = 4` step: `ln(m_τ²/m_b²) = 2 ln(177693/418300)`. -/
theorem logL2_eq : Real.log (mTau ^ 2 / mB ^ 2) = 2 * Real.log (177693 / 418300 : ℝ) := by
  rw [mTau_eq, mB_eq,
    show ((177693 : ℝ) / 100000) ^ 2 / (4183 / 1000) ^ 2 = (177693 / 418300) ^ 2 by norm_num,
    Real.log_pow]
  norm_num

theorem alpha_s_mz_value_eq : (alpha_s_mz.value : ℝ) = 59 / 500 := by norm_num [alpha_s_mz]

/-- The 1σ interval of `alpha_s_mz` is `[0.1171, 0.1189]`. -/
theorem alpha_s_mz_interval_eq :
    alpha_s_mz.interval = Set.Icc (1171 / 10000) (1189 / 10000) := by
  simp only [Measurement.interval, alpha_s_mz]; norm_num

/-- The 1σ interval of `alpha_s_tau` is `[0.300, 0.328]`. -/
theorem alpha_s_tau_interval_eq : alpha_s_tau.interval = Set.Icc (3 / 10) (41 / 125) := by
  simp only [Measurement.interval, alpha_s_tau]; norm_num

/-- Central input in the `a = α_s/(4π)` normalisation: `a(M_Z) ∈ [0.0093901, 0.0093902]`. -/
theorem aZ_central_bounds :
    (93901 / 10000000 : ℝ) ≤ (alpha_s_mz.value : ℝ) / (4 * Real.pi) ∧
      (alpha_s_mz.value : ℝ) / (4 * Real.pi) ≤ 46951 / 5000000 := by
  rw [alpha_s_mz_value_eq]
  have hπ1 := Real.pi_gt_d6
  have hπ2 := Real.pi_lt_d6
  have hpos : (0 : ℝ) < 4 * Real.pi := by positivity
  constructor
  · rw [le_div_iff₀ hpos]; nlinarith
  · rw [div_le_iff₀ hpos]; nlinarith

/-- Every input in the 1σ interval of `alpha_s_mz` has `a(M_Z) ∈ [0.009318, 0.009462]`. -/
theorem a0_band_bounds {α0 : ℝ} (h : α0 ∈ alpha_s_mz.interval) :
    (4659 / 500000 : ℝ) ≤ α0 / (4 * Real.pi) ∧ α0 / (4 * Real.pi) ≤ 4731 / 500000 := by
  rw [alpha_s_mz_interval_eq, Set.mem_Icc] at h
  have hπ1 := Real.pi_gt_d6
  have hπ2 := Real.pi_lt_d6
  have hpos : (0 : ℝ) < 4 * Real.pi := by positivity
  constructor
  · rw [le_div_iff₀ hpos]; nlinarith
  · rw [div_le_iff₀ hpos]; nlinarith

/-! ## The τ chain -/

/-- **The two-step run `M_Z → m_b → m_τ`.** `n_f = 5` with two-loop coefficient `c5` from
`M_Z` down to `m_b`, then `n_f = 4` with coefficient `c4` from `m_b` down to `m_τ`, the
coupling continuous at `μ = m_b` (the second step starts from the first step's end point).
`a0`, `ab`, `aτ` are `α_s/(4π)` at `M_Z`, `m_b`, `m_τ`. -/
def TauChain (c5 c4 a0 ab aτ : ℝ) : Prop :=
  RunsTo (qcd_w9_beta0 3 5) c5 mZ a0 mB ab ∧ RunsTo (qcd_w9_beta0 3 4) c4 mB ab mTau aτ

/-- The two-loop chain: `β₁ = qcd_w23_twoLoopBeta1 3 n_f` in each step. -/
def TwoLoopTauChain (a0 ab aτ : ℝ) : Prop :=
  TauChain (qcd_w23_twoLoopBeta1 3 5) (qcd_w23_twoLoopBeta1 3 4) a0 ab aτ

/-- The one-loop truncation: `β₁ = 0` in each step. -/
def OneLoopTauChain (a0 ab aτ : ℝ) : Prop :=
  TauChain 0 0 a0 ab aτ

/-- The two-loop chain with its coefficients and scale logarithms evaluated. -/
theorem twoLoopTauChain_iff {a0 ab aτ : ℝ} :
    TwoLoopTauChain a0 ab aτ ↔
      (0 < ab ∧ twoLoopG (23 / 3) (116 / 3) ab =
        twoLoopG (23 / 3) (116 / 3) a0 + Real.log (17497489 / 8315251344 : ℝ)) ∧
      (0 < aτ ∧ twoLoopG (25 / 3) (154 / 3) aτ =
        twoLoopG (25 / 3) (154 / 3) ab + 2 * Real.log (177693 / 418300 : ℝ)) := by
  unfold TwoLoopTauChain TauChain RunsTo
  rw [beta0_five, beta0_four, beta1_five, beta1_four, logL1_eq, logL2_eq]

/-- The one-loop chain with its coefficients and scale logarithms evaluated. -/
theorem oneLoopTauChain_iff {a0 ab aτ : ℝ} :
    OneLoopTauChain a0 ab aτ ↔
      (0 < ab ∧ twoLoopG (23 / 3) 0 ab =
        twoLoopG (23 / 3) 0 a0 + Real.log (17497489 / 8315251344 : ℝ)) ∧
      (0 < aτ ∧ twoLoopG (25 / 3) 0 aτ =
        twoLoopG (25 / 3) 0 ab + 2 * Real.log (177693 / 418300 : ℝ)) := by
  unfold OneLoopTauChain TauChain RunsTo
  rw [beta0_five, beta0_four, logL1_eq, logL2_eq]

/-- The two-loop chain from a given `a(M_Z)` is unique. -/
theorem twoLoopTauChain_unique {a0 ab aτ ab' aτ' : ℝ} (h : TwoLoopTauChain a0 ab aτ)
    (h' : TwoLoopTauChain a0 ab' aτ') : ab = ab' ∧ aτ = aτ' := by
  unfold TwoLoopTauChain TauChain at h h'
  obtain ⟨r5, r4⟩ := h
  obtain ⟨r5', r4'⟩ := h'
  have hab : ab = ab' := RunsTo.unique (by rw [beta0_five]; norm_num)
    (by rw [beta1_five]; norm_num) r5 r5'
  subst hab
  exact ⟨rfl, RunsTo.unique (by rw [beta0_four]; norm_num) (by rw [beta1_four]; norm_num) r4 r4'⟩

/-! ## Main results -/

/-- **Two loops, central input: `α_s(m_b) ∈ (0.2235, 0.2236)`, `α_s(m_τ) ∈ (0.313, 0.314)`.**
For every two-loop chain started at `α_s(M_Z) = 0.1180` (`alpha_s_mz`), with `α_s = 4π a`. -/
theorem twoLoop_tau_central {ab aτ : ℝ}
    (h : TwoLoopTauChain ((alpha_s_mz.value : ℝ) / (4 * Real.pi)) ab aτ) :
    (2235 / 10000 < 4 * Real.pi * ab ∧ 4 * Real.pi * ab < 2236 / 10000) ∧
      (313 / 1000 < 4 * Real.pi * aτ ∧ 4 * Real.pi * aτ < 314 / 1000) := by
  rw [twoLoopTauChain_iff] at h
  obtain ⟨⟨hab, h1⟩, ⟨haτ, h2⟩⟩ := h
  obtain ⟨hA1, hA2⟩ := aZ_central_bounds
  obtain ⟨⟨hb1, hb2⟩, ⟨ht1, ht2⟩⟩ := chain_bracket (by norm_num) (by norm_num) (by norm_num)
    (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    hA1 hA2 tlc_n1 tlc_n2 tlc_n3 tlc_n4 hab h1 haτ h2
  have hπ1 := Real.pi_gt_d6
  have hπ2 := Real.pi_lt_d6
  refine ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩⟩ <;> nlinarith

/-- **One loop, central input: `α_s(m_b) ∈ (0.2119, 0.2123)`, `α_s(m_τ) ∈ (0.279, 0.280)`.**
For every one-loop chain (`β₁ = 0`) started at `α_s(M_Z) = 0.1180`. -/
theorem oneLoop_tau_central {ab aτ : ℝ}
    (h : OneLoopTauChain ((alpha_s_mz.value : ℝ) / (4 * Real.pi)) ab aτ) :
    (2119 / 10000 < 4 * Real.pi * ab ∧ 4 * Real.pi * ab < 2123 / 10000) ∧
      (279 / 1000 < 4 * Real.pi * aτ ∧ 4 * Real.pi * aτ < 280 / 1000) := by
  rw [oneLoopTauChain_iff] at h
  obtain ⟨⟨hab, h1⟩, ⟨haτ, h2⟩⟩ := h
  obtain ⟨hA1, hA2⟩ := aZ_central_bounds
  obtain ⟨⟨hb1, hb2⟩, ⟨ht1, ht2⟩⟩ := chain_bracket (by norm_num) le_rfl (by norm_num)
    le_rfl (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    hA1 hA2 olc_n1 olc_n2 olc_n3 olc_n4 hab h1 haτ h2
  have hπ1 := Real.pi_gt_d6
  have hπ2 := Real.pi_lt_d6
  refine ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩⟩ <;> nlinarith

/-- **Two loops land inside the τ window for the whole input interval.** For every
`α_s(M_Z)` in the 1σ interval of `alpha_s_mz` (`[0.1171, 0.1189]`) and every two-loop
chain from it, `α_s(m_τ) = 4π aτ` lies in the 1σ interval of `alpha_s_tau`
(`[0.300, 0.328]`). -/
theorem twoLoop_tau_band {α0 ab aτ : ℝ} (hα0 : α0 ∈ alpha_s_mz.interval)
    (h : TwoLoopTauChain (α0 / (4 * Real.pi)) ab aτ) :
    4 * Real.pi * aτ ∈ alpha_s_tau.interval := by
  rw [twoLoopTauChain_iff] at h
  obtain ⟨⟨hab, h1⟩, ⟨haτ, h2⟩⟩ := h
  obtain ⟨hA1, hA2⟩ := a0_band_bounds hα0
  obtain ⟨-, ⟨ht1, ht2⟩⟩ := chain_bracket (by norm_num) (by norm_num) (by norm_num)
    (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    hA1 hA2 tlb_n1 tlb_n2 tlb_n3 tlb_n4 hab h1 haτ h2
  rw [alpha_s_tau_interval_eq, Set.mem_Icc]
  have hπ1 := Real.pi_gt_d6
  have hπ2 := Real.pi_lt_d6
  constructor <;> nlinarith

/-- **One loop misses the τ window for the whole input interval.** For every `α_s(M_Z)`
in the 1σ interval of `alpha_s_mz` and every one-loop chain from it, `α_s(m_τ) < 0.300`,
the lower edge of the 1σ interval of `alpha_s_tau`; in particular it is outside it. -/
theorem oneLoop_tau_band {α0 ab aτ : ℝ} (hα0 : α0 ∈ alpha_s_mz.interval)
    (h : OneLoopTauChain (α0 / (4 * Real.pi)) ab aτ) :
    4 * Real.pi * aτ < 3 / 10 ∧ 4 * Real.pi * aτ ∉ alpha_s_tau.interval := by
  rw [oneLoopTauChain_iff] at h
  obtain ⟨⟨hab, h1⟩, ⟨haτ, h2⟩⟩ := h
  obtain ⟨hA1, hA2⟩ := a0_band_bounds hα0
  obtain ⟨-, ⟨-, ht2⟩⟩ := chain_bracket (by norm_num) le_rfl (by norm_num)
    le_rfl (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    hA1 hA2 olb_n1 olb_n2 olb_n3 olb_n4 hab h1 haτ h2
  have hπ2 := Real.pi_lt_d6
  have hlt : 4 * Real.pi * aτ < 3 / 10 := by nlinarith
  refine ⟨hlt, ?_⟩
  rw [alpha_s_tau_interval_eq, Set.mem_Icc]
  intro hmem
  linarith [hmem.1]

/-- The two-loop chain from the central input exists. -/
theorem twoLoop_tau_exists :
    ∃ ab aτ : ℝ, TwoLoopTauChain ((alpha_s_mz.value : ℝ) / (4 * Real.pi)) ab aτ := by
  obtain ⟨hA1, hA2⟩ := aZ_central_bounds
  obtain ⟨ab, aτ, h1, h2⟩ := chain_exists (by norm_num) (by norm_num) (by norm_num)
    (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    hA1 hA2 tlc_n1 tlc_n2 tlc_n3 tlc_n4
  exact ⟨ab, aτ, twoLoopTauChain_iff.mpr ⟨h1, h2⟩⟩

/-- The one-loop chain from the central input exists. -/
theorem oneLoop_tau_exists :
    ∃ ab aτ : ℝ, OneLoopTauChain ((alpha_s_mz.value : ℝ) / (4 * Real.pi)) ab aτ := by
  obtain ⟨hA1, hA2⟩ := aZ_central_bounds
  obtain ⟨ab, aτ, h1, h2⟩ := chain_exists (by norm_num) le_rfl (by norm_num)
    le_rfl (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    hA1 hA2 olc_n1 olc_n2 olc_n3 olc_n4
  exact ⟨ab, aτ, oneLoopTauChain_iff.mpr ⟨h1, h2⟩⟩

/-- A two-loop chain exists from every input in the 1σ interval of `alpha_s_mz`. -/
theorem twoLoop_tau_band_exists {α0 : ℝ} (hα0 : α0 ∈ alpha_s_mz.interval) :
    ∃ ab aτ : ℝ, TwoLoopTauChain (α0 / (4 * Real.pi)) ab aτ := by
  obtain ⟨hA1, hA2⟩ := a0_band_bounds hα0
  obtain ⟨ab, aτ, h1, h2⟩ := chain_exists (by norm_num) (by norm_num) (by norm_num)
    (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    hA1 hA2 tlb_n1 tlb_n2 tlb_n3 tlb_n4
  exact ⟨ab, aτ, twoLoopTauChain_iff.mpr ⟨h1, h2⟩⟩

/-- A one-loop chain exists from every input in the 1σ interval of `alpha_s_mz`. -/
theorem oneLoop_tau_band_exists {α0 : ℝ} (hα0 : α0 ∈ alpha_s_mz.interval) :
    ∃ ab aτ : ℝ, OneLoopTauChain (α0 / (4 * Real.pi)) ab aτ := by
  obtain ⟨hA1, hA2⟩ := a0_band_bounds hα0
  obtain ⟨ab, aτ, h1, h2⟩ := chain_exists (by norm_num) le_rfl (by norm_num)
    le_rfl (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    hA1 hA2 olb_n1 olb_n2 olb_n3 olb_n4
  exact ⟨ab, aτ, oneLoopTauChain_iff.mpr ⟨h1, h2⟩⟩

/-- **Headline.** Both chains exist from the central input, and for every `α_s(M_Z)` in its
1σ interval the two-loop `α_s(m_τ)` lies in the τ 1σ interval while the one-loop
`α_s(m_τ)` does not. (The central input lies in the interval, so the two universal
statements are not vacuous.) -/
theorem tau_two_loop_inside_one_loop_outside :
    (∃ ab aτ : ℝ, TwoLoopTauChain ((alpha_s_mz.value : ℝ) / (4 * Real.pi)) ab aτ) ∧
    (∃ ab aτ : ℝ, OneLoopTauChain ((alpha_s_mz.value : ℝ) / (4 * Real.pi)) ab aτ) ∧
    (∀ α0 ∈ alpha_s_mz.interval, ∀ ab aτ : ℝ,
      TwoLoopTauChain (α0 / (4 * Real.pi)) ab aτ → 4 * Real.pi * aτ ∈ alpha_s_tau.interval) ∧
    (∀ α0 ∈ alpha_s_mz.interval, ∀ ab aτ : ℝ,
      OneLoopTauChain (α0 / (4 * Real.pi)) ab aτ → 4 * Real.pi * aτ ∉ alpha_s_tau.interval) :=
  ⟨twoLoop_tau_exists, oneLoop_tau_exists,
    fun _ hα0 _ _ h => twoLoop_tau_band hα0 h,
    fun _ hα0 _ _ h => (oneLoop_tau_band hα0 h).2⟩

/-! ## The same conclusion for solutions of the differential equation -/

/-- **ODE form.** Let `a5` solve `da/dt = −β₀(5) a² − β₁(5) a³` on `t ∈ [ln m_b², ln M_Z²]`
and `a4` solve `da/dt = −β₀(4) a² − β₁(4) a³` on `t ∈ [ln m_τ², ln m_b²]`, both positive
there, with `a5(ln M_Z²) = α₀/(4π)` for some `α₀` in the 1σ interval of `alpha_s_mz` and
`a4 = a5` at `ln m_b²`. Then `4π a4(ln m_τ²)` lies in the 1σ interval of `alpha_s_tau`.
`twoLoop_ode_solution_exists` shows such solutions exist for every such `α₀`. -/
theorem twoLoop_ode_tau_in_window {α0 : ℝ} (hα0 : α0 ∈ alpha_s_mz.interval) (a5 a4 : ℝ → ℝ)
    (h5 : ∀ t ∈ Set.Icc (Real.log (mB ^ 2)) (Real.log (mZ ^ 2)),
      HasDerivAt a5 (-(qcd_w9_beta0 3 5 * a5 t ^ 2 + qcd_w23_twoLoopBeta1 3 5 * a5 t ^ 3)) t)
    (h5pos : ∀ t ∈ Set.Icc (Real.log (mB ^ 2)) (Real.log (mZ ^ 2)), 0 < a5 t)
    (h5Z : a5 (Real.log (mZ ^ 2)) = α0 / (4 * Real.pi))
    (h4 : ∀ t ∈ Set.Icc (Real.log (mTau ^ 2)) (Real.log (mB ^ 2)),
      HasDerivAt a4 (-(qcd_w9_beta0 3 4 * a4 t ^ 2 + qcd_w23_twoLoopBeta1 3 4 * a4 t ^ 3)) t)
    (h4pos : ∀ t ∈ Set.Icc (Real.log (mTau ^ 2)) (Real.log (mB ^ 2)), 0 < a4 t)
    (hmatch : a4 (Real.log (mB ^ 2)) = a5 (Real.log (mB ^ 2))) :
    4 * Real.pi * a4 (Real.log (mTau ^ 2)) ∈ alpha_s_tau.interval := by
  have r5 := runsTo_of_ode (by rw [beta0_five]; norm_num) (by rw [beta1_five]; norm_num)
    mB_pos mB_le_mZ h5 h5pos
  have r4 := runsTo_of_ode (by rw [beta0_four]; norm_num) (by rw [beta1_four]; norm_num)
    mTau_pos mTau_le_mB h4 h4pos
  rw [h5Z] at r5
  rw [hmatch] at r4
  have hc : TwoLoopTauChain (α0 / (4 * Real.pi)) (a5 (Real.log (mB ^ 2)))
      (a4 (Real.log (mTau ^ 2))) := by
    unfold TwoLoopTauChain TauChain
    exact ⟨r5, r4⟩
  exact twoLoop_tau_band hα0 hc

/-- **ODE form, central input:** with `a5(ln M_Z²) = α_s(M_Z)/(4π)` the two-loop solution
gives `α_s(m_τ) ∈ (0.313, 0.314)`. -/
theorem twoLoop_ode_tau_central (a5 a4 : ℝ → ℝ)
    (h5 : ∀ t ∈ Set.Icc (Real.log (mB ^ 2)) (Real.log (mZ ^ 2)),
      HasDerivAt a5 (-(qcd_w9_beta0 3 5 * a5 t ^ 2 + qcd_w23_twoLoopBeta1 3 5 * a5 t ^ 3)) t)
    (h5pos : ∀ t ∈ Set.Icc (Real.log (mB ^ 2)) (Real.log (mZ ^ 2)), 0 < a5 t)
    (h5Z : a5 (Real.log (mZ ^ 2)) = (alpha_s_mz.value : ℝ) / (4 * Real.pi))
    (h4 : ∀ t ∈ Set.Icc (Real.log (mTau ^ 2)) (Real.log (mB ^ 2)),
      HasDerivAt a4 (-(qcd_w9_beta0 3 4 * a4 t ^ 2 + qcd_w23_twoLoopBeta1 3 4 * a4 t ^ 3)) t)
    (h4pos : ∀ t ∈ Set.Icc (Real.log (mTau ^ 2)) (Real.log (mB ^ 2)), 0 < a4 t)
    (hmatch : a4 (Real.log (mB ^ 2)) = a5 (Real.log (mB ^ 2))) :
    313 / 1000 < 4 * Real.pi * a4 (Real.log (mTau ^ 2)) ∧
      4 * Real.pi * a4 (Real.log (mTau ^ 2)) < 314 / 1000 := by
  have r5 := runsTo_of_ode (by rw [beta0_five]; norm_num) (by rw [beta1_five]; norm_num)
    mB_pos mB_le_mZ h5 h5pos
  have r4 := runsTo_of_ode (by rw [beta0_four]; norm_num) (by rw [beta1_four]; norm_num)
    mTau_pos mTau_le_mB h4 h4pos
  rw [h5Z] at r5
  rw [hmatch] at r4
  have hc : TwoLoopTauChain ((alpha_s_mz.value : ℝ) / (4 * Real.pi)) (a5 (Real.log (mB ^ 2)))
      (a4 (Real.log (mTau ^ 2))) := by
    unfold TwoLoopTauChain TauChain
    exact ⟨r5, r4⟩
  exact (twoLoop_tau_central hc).2

/-- **The two-loop solutions exist.** For every `α₀` in the 1σ interval of `alpha_s_mz`
there are functions `a5`, `a4` meeting every hypothesis of `twoLoop_ode_tau_in_window`:
`a5` solves the `n_f = 5` equation and stays positive on `[ln m_b², ln M_Z²]` with
`a5(ln M_Z²) = α₀/(4π)`, and `a4` solves the `n_f = 4` equation and stays positive on
`[ln m_τ², ln m_b²]` with `a4 = a5` at `ln m_b²`. Built with `exists_flow_solution`; the
reach conditions come from the band sign checks `tlb_n2`, `tlb_n4`. -/
theorem twoLoop_ode_solution_exists {α0 : ℝ} (hα0 : α0 ∈ alpha_s_mz.interval) :
    ∃ a5 a4 : ℝ → ℝ,
      (∀ t ∈ Set.Icc (Real.log (mB ^ 2)) (Real.log (mZ ^ 2)),
        HasDerivAt a5 (-(qcd_w9_beta0 3 5 * a5 t ^ 2 + qcd_w23_twoLoopBeta1 3 5 * a5 t ^ 3)) t) ∧
      (∀ t ∈ Set.Icc (Real.log (mB ^ 2)) (Real.log (mZ ^ 2)), 0 < a5 t) ∧
      a5 (Real.log (mZ ^ 2)) = α0 / (4 * Real.pi) ∧
      (∀ t ∈ Set.Icc (Real.log (mTau ^ 2)) (Real.log (mB ^ 2)),
        HasDerivAt a4 (-(qcd_w9_beta0 3 4 * a4 t ^ 2 + qcd_w23_twoLoopBeta1 3 4 * a4 t ^ 3)) t) ∧
      (∀ t ∈ Set.Icc (Real.log (mTau ^ 2)) (Real.log (mB ^ 2)), 0 < a4 t) ∧
      a4 (Real.log (mB ^ 2)) = a5 (Real.log (mB ^ 2)) := by
  rw [beta0_five, beta1_five, beta0_four, beta1_four]
  obtain ⟨hA1, hA2⟩ := a0_band_bounds hα0
  set a0 := α0 / (4 * Real.pi) with ha0_def
  have ha0 : 0 < a0 := lt_of_lt_of_le (by norm_num) hA1
  have S5 := twoLoopG_strictAntiOn (b0 := 23 / 3) (b1 := 116 / 3) (by norm_num) (by norm_num)
  have S4 := twoLoopG_strictAntiOn (b0 := 25 / 3) (b1 := 154 / 3) (by norm_num) (by norm_num)
  have hL1 : Real.log (mB ^ 2) - Real.log (mZ ^ 2) = Real.log (17497489 / 8315251344 : ℝ) := by
    rw [← logL1_eq, Real.log_div (pow_ne_zero 2 mB_pos.ne')
      (pow_ne_zero 2 (lt_of_lt_of_le mB_pos mB_le_mZ).ne')]
  have hL2 : Real.log (mTau ^ 2) - Real.log (mB ^ 2) = 2 * Real.log (177693 / 418300 : ℝ) := by
    rw [← logL2_eq, Real.log_div (pow_ne_zero 2 mTau_pos.ne') (pow_ne_zero 2 mB_pos.ne')]
  -- the `n_f = 5` solution through `a0` at `ln M_Z²`
  have hreach5 : twoLoopG (23 / 3) (116 / 3) (1 / 10) <
      twoLoopG (23 / 3) (116 / 3) a0 + (Real.log (mB ^ 2) - Real.log (mZ ^ 2)) := by
    rw [hL1]
    have e1 : twoLoopG (23 / 3) (116 / 3) (1 / 10) < twoLoopG (23 / 3) (116 / 3) (363 / 20000) :=
      S5 (Set.mem_Ioi.mpr (by norm_num)) (Set.mem_Ioi.mpr (by norm_num)) (by norm_num)
    have e2 : twoLoopG (23 / 3) (116 / 3) (4731 / 500000) ≤ twoLoopG (23 / 3) (116 / 3) a0 :=
      S5.antitoneOn (Set.mem_Ioi.mpr ha0) (Set.mem_Ioi.mpr (by norm_num)) hA2
    linarith [tlb_n2]
  obtain ⟨a5, ha5Z, ha5⟩ := exists_flow_solution (lo := a0 / 2) (hi := 1 / 10)
    (by norm_num) (by norm_num) (by positivity) (half_lt_self ha0)
    (lt_of_le_of_lt hA2 (by norm_num)) hreach5
  -- its value at `m_b` is bracketed
  obtain ⟨hab, hGab⟩ := runsTo_of_ode (b0 := 23 / 3) (b1 := 116 / 3) (by norm_num) (by norm_num)
    mB_pos mB_le_mZ (fun t ht => (ha5 t ht).2) (fun t ht => (ha5 t ht).1)
  rw [ha5Z, logL1_eq] at hGab
  obtain ⟨-, hb2⟩ := step_bracket (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    (by norm_num) hA1 hA2 tlb_n1 tlb_n2 hab hGab
  -- the `n_f = 4` solution through `a5(ln m_b²)` at `ln m_b²`
  have hreach4 : twoLoopG (25 / 3) (154 / 3) (1 / 10) <
      twoLoopG (25 / 3) (154 / 3) (a5 (Real.log (mB ^ 2))) +
        (Real.log (mTau ^ 2) - Real.log (mB ^ 2)) := by
    rw [hL2]
    have e1 : twoLoopG (25 / 3) (154 / 3) (1 / 10) <
        twoLoopG (25 / 3) (154 / 3) (26101 / 1000000) :=
      S4 (Set.mem_Ioi.mpr (by norm_num)) (Set.mem_Ioi.mpr (by norm_num)) (by norm_num)
    have e2 : twoLoopG (25 / 3) (154 / 3) (363 / 20000) ≤
        twoLoopG (25 / 3) (154 / 3) (a5 (Real.log (mB ^ 2))) :=
      S4.antitoneOn (Set.mem_Ioi.mpr hab) (Set.mem_Ioi.mpr (by norm_num)) hb2.le
    linarith [tlb_n4]
  obtain ⟨a4, ha4b, ha4⟩ := exists_flow_solution (lo := a5 (Real.log (mB ^ 2)) / 2)
    (hi := 1 / 10) (by norm_num) (by norm_num) (by positivity) (half_lt_self hab)
    (lt_trans hb2 (by norm_num)) hreach4
  exact ⟨a5, a4, fun t ht => (ha5 t ht).2, fun t ht => (ha5 t ht).1, ha5Z,
    fun t ht => (ha4 t ht).2, fun t ht => (ha4 t ht).1, ha4b⟩

/-! ## Inline checks -/

#check @twoLoopG_hasDerivAt
#check @twoLoopG_strictAntiOn
#check @twoLoopG_comp_eq_of_hasDerivAt
#check @runsTo_of_ode
#check @chain_bracket
#check @twoLoop_tau_central
#check @oneLoop_tau_central
#check @twoLoop_tau_band
#check @oneLoop_tau_band
#check tau_two_loop_inside_one_loop_outside
#check @twoLoop_ode_tau_in_window
#check @twoLoop_ode_solution_exists
#check @exists_flow_solution

/-- One loop is `G` with `β₁ = 0`: at `n_f = 5`, `G(1) = 3/23`. -/
example : twoLoopG (23 / 3) 0 1 = 3 / 23 := by
  rw [twoLoopG_zero_b1]; norm_num

/-- The derivative formula instantiated at `n_f = 3` (`β₀ = 9`, `β₁ = 64`), `a = 1/10`. -/
example : HasDerivAt (twoLoopG 9 64) (-1 / ((1 / 10) ^ 2 * (9 + 64 * (1 / 10)))) (1 / 10) :=
  twoLoopG_hasDerivAt (by norm_num) (by norm_num) (by norm_num)

/-- The `n_f = 5` two-loop `G` decreases between two concrete couplings. -/
example : twoLoopG (23 / 3) (116 / 3) (1 / 50) < twoLoopG (23 / 3) (116 / 3) (1 / 100) :=
  twoLoopG_strictAntiOn (by norm_num) (by norm_num) (Set.mem_Ioi.mpr (by norm_num))
    (Set.mem_Ioi.mpr (by norm_num)) (by norm_num)

/-- The central two-loop value lies in the τ 1σ interval (sharp bracket ⊂ window). -/
example {ab aτ : ℝ} (h : TwoLoopTauChain ((alpha_s_mz.value : ℝ) / (4 * Real.pi)) ab aτ) :
    4 * Real.pi * aτ ∈ alpha_s_tau.interval := by
  obtain ⟨-, h1, h2⟩ := twoLoop_tau_central h
  rw [alpha_s_tau_interval_eq, Set.mem_Icc]
  constructor <;> linarith

/-- Negative control: the central one-loop value is outside the τ 1σ interval. -/
example {ab aτ : ℝ} (h : OneLoopTauChain ((alpha_s_mz.value : ℝ) / (4 * Real.pi)) ab aτ) :
    4 * Real.pi * aτ ∉ alpha_s_tau.interval := by
  obtain ⟨-, -, h2⟩ := oneLoop_tau_central h
  rw [alpha_s_tau_interval_eq, Set.mem_Icc]
  intro hmem
  linarith [hmem.1]

/-- Negative control: the two-loop and one-loop central values are separated by more than
`0.03`, more than twice the τ uncertainty `0.014`. -/
example {ab aτ ab' aτ' : ℝ}
    (h : TwoLoopTauChain ((alpha_s_mz.value : ℝ) / (4 * Real.pi)) ab aτ)
    (h' : OneLoopTauChain ((alpha_s_mz.value : ℝ) / (4 * Real.pi)) ab' aτ') :
    3 / 100 < 4 * Real.pi * aτ - 4 * Real.pi * aτ' := by
  have := (twoLoop_tau_central h).2.1
  have := (oneLoop_tau_central h').2.2
  linarith

/-- The ODE statement is not vacuous at the central input: solutions exist and every one
ends at `α_s(m_τ) ∈ (0.313, 0.314)`. -/
example : ∃ a4 : ℝ → ℝ, 313 / 1000 < 4 * Real.pi * a4 (Real.log (mTau ^ 2)) ∧
    4 * Real.pi * a4 (Real.log (mTau ^ 2)) < 314 / 1000 := by
  obtain ⟨a5, a4, h5, h5pos, h5Z, h4, h4pos, hm⟩ :=
    twoLoop_ode_solution_exists (Measurement.value_mem_interval alpha_s_mz)
  exact ⟨a4, twoLoop_ode_tau_central a5 a4 h5 h5pos h5Z h4 h4pos hm⟩

assert_pure_kernel twoLoopG_zero_b1
assert_pure_kernel twoLoopG_eval
assert_pure_kernel twoLoopG_hasDerivAt
assert_pure_kernel twoLoopG_continuousOn
assert_pure_kernel twoLoopG_strictAntiOn
assert_pure_kernel twoLoopG_comp_eq_of_hasDerivAt
assert_pure_kernel RunsTo.unique
assert_pure_kernel runsTo_of_ode
assert_pure_kernel exists_twoLoopG_eq
assert_pure_kernel chain_bracket
assert_pure_kernel chain_exists
assert_pure_kernel log_bounds_of_series
assert_pure_kernel mZ_eq
assert_pure_kernel mB_eq
assert_pure_kernel mTau_eq
assert_pure_kernel beta0_five
assert_pure_kernel beta0_four
assert_pure_kernel beta1_five
assert_pure_kernel beta1_four
assert_pure_kernel logL1_eq
assert_pure_kernel logL2_eq
assert_pure_kernel alpha_s_mz_interval_eq
assert_pure_kernel alpha_s_tau_interval_eq
assert_pure_kernel aZ_central_bounds
assert_pure_kernel a0_band_bounds
assert_pure_kernel twoLoopTauChain_iff
assert_pure_kernel oneLoopTauChain_iff
assert_pure_kernel twoLoopTauChain_unique
assert_pure_kernel twoLoop_tau_central
assert_pure_kernel oneLoop_tau_central
assert_pure_kernel twoLoop_tau_band
assert_pure_kernel oneLoop_tau_band
assert_pure_kernel twoLoop_tau_exists
assert_pure_kernel oneLoop_tau_exists
assert_pure_kernel twoLoop_tau_band_exists
assert_pure_kernel oneLoop_tau_band_exists
assert_pure_kernel tau_two_loop_inside_one_loop_outside
assert_pure_kernel twoLoop_ode_tau_in_window
assert_pure_kernel twoLoop_ode_tau_central
assert_pure_kernel twoLoop_ode_solution_exists
assert_pure_kernel exists_flow_solution
assert_pure_kernel step_bracket

assert_pure_kernel log_L1_bounds
assert_pure_kernel log_L2h_bounds
assert_pure_kernel log_tlc_A1_bounds
assert_pure_kernel log_tlc_B1f_bounds
assert_pure_kernel log_tlc_A2_bounds
assert_pure_kernel log_tlc_B2f_bounds
assert_pure_kernel log_tlc_B1r_bounds
assert_pure_kernel log_tlc_T1_bounds
assert_pure_kernel log_tlc_B2r_bounds
assert_pure_kernel log_tlc_T2_bounds
assert_pure_kernel log_tlb_A1_bounds
assert_pure_kernel log_tlb_B1f_bounds
assert_pure_kernel log_tlb_A2_bounds
assert_pure_kernel log_tlb_B2f_bounds
assert_pure_kernel log_tlb_B1r_bounds
assert_pure_kernel log_tlb_T1_bounds
assert_pure_kernel log_tlb_B2r_bounds
assert_pure_kernel log_tlb_T2_bounds
assert_pure_kernel tlc_n1
assert_pure_kernel tlc_n2
assert_pure_kernel tlc_n3
assert_pure_kernel tlc_n4
assert_pure_kernel tlb_n1
assert_pure_kernel tlb_n2
assert_pure_kernel tlb_n3
assert_pure_kernel tlb_n4
assert_pure_kernel olc_n1
assert_pure_kernel olc_n2
assert_pure_kernel olc_n3
assert_pure_kernel olc_n4
assert_pure_kernel olb_n1
assert_pure_kernel olb_n2
assert_pure_kernel olb_n3
assert_pure_kernel olb_n4

end PhysProof.QCDTwoLoopRunning
