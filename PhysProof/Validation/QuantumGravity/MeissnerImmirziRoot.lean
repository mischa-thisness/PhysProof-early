/- @dashboard
id: meissner_immirzi_root
label: Barbero–Immirzi γ_M as the unique root of the puncture-counting equation
domain: quantum_gravity
phase: 10
difficulty: medium
blocks:
blockedBy: immirzi_barbero_test, spin_network_test
desc: Defines the Domagala–Lewandowski / Meissner horizon puncture-counting function f(γ) = Σ_{k≥1} 2·exp(−πγ√(k(k+2))) as a real series and proves in the kernel that it is summable and strictly decreasing for γ > 0, continuous there, above 1 at γ = 0.2375 (and at 0.237) and below 1 at γ = 0.2376 (and at 0.238). Hence the series sums to 1 at exactly one real γ, and that γ lies in (0.2375, 0.2376). The root lies in the 1σ band of the Meissner 2004 literal 0.23753 ± 0.0001 in ImmirziBarberoTest. Keeping only the k = 1 term gives the ABCK value ln 2/(π√3) exactly, and the full root lies above it. That this equation is the black-hole state-counting condition is cited, not derived.
relevance: The Barbero–Immirzi value γ_M that SpinNetworkTest records as a root checked outside Lean, and that LoopQuantumCosmologyBounceTest notes is not built in-repo, is now a kernel object: the unique solution of the counting equation, located in a window 10⁻⁴ wide.
ref: Meissner, Class. Quantum Grav. 21, 5245 (2004); Domagala & Lewandowski, Class. Quantum Grav. 21, 5233 (2004)
-/

/- NARRATIVE
Loop quantum gravity fixes its Barbero–Immirzi parameter γ by asking that the
counted horizon microstates of a large black hole reproduce the
Bekenstein–Hawking entropy A/4. Domagala and Lewandowski, and independently
Meissner, reduced that requirement in 2004 to one equation: a sum over the spin
labels j = 1/2, 1, 3/2, … of the horizon punctures, Σ_j 2·exp(−2πγ√(j(j+1))) = 1.
Writing k = 2j gives f(γ) = Σ_{k≥1} 2·exp(−πγ√(k(k+2))) = 1. Its root, about
0.237533, appears as a decimal literal in SpinNetworkTest, which records a root
value checked outside Lean, and in ImmirziBarberoTest. This module builds f as a
real series and locates the root in the kernel. Every term falls strictly as γ
grows, so f is strictly decreasing for γ > 0. Thirteen explicit terms already
push f(0.2375) above 1. Fourteen explicit terms plus a geometric tail hold
f(0.2376) below 1. Each term is pinned by a squared-decimal bracket for
√(k(k+2)), Mathlib's six-digit bounds on π, and a Taylor bracket for the
exponential. Continuity and the intermediate value theorem then give exactly one
root, inside (0.2375, 0.2376). The first term alone is the 1998
Ashtekar–Baez–Corichi–Krasnov equation. At its root ln 2/(π√3) ≈ 0.1274 the full
sum already exceeds 1, so counting the higher-spin punctures raises γ.
-/

/- PLAIN
A black hole's entropy is set by its horizon area, and loop quantum gravity
counts that entropy by counting the ways the horizon can be pierced by threads
of quantized area. One free dial, γ, sets how much area each thread carries,
and the count only comes out right if a certain infinite sum equals exactly 1.
This file bounds that sum with exact fractions, keeping enough terms to trap
it above 1 at one dial setting and below 1 at a setting a ten-thousandth
higher. Since the sum falls steadily as the dial turns, exactly one setting in
between balances it: γ ≈ 0.2375.
confidence: 80
breaks: The picture hides that the counting equation itself is taken from the 2004 papers; the kernel checks where its root lies, not that black holes obey it.
-/

import PhysProof.Validation.QuantumGravity.ImmirziBarberoTest
import PhysProof.Validation.QuantumGravity.SpinNetworkTest
import PhysProof.Util.AssertPureKernel
import Mathlib.Analysis.Complex.ExponentialBounds
import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Analysis.Normed.Group.FunctionSeries
import Mathlib.Topology.Algebra.InfiniteSum.Real
import Mathlib.Topology.Order.IntermediateValue

/-! # The Barbero–Immirzi parameter as the root of the puncture-counting equation

One-line answer: the series `f(γ) = Σ_{k≥1} 2·exp(−π γ √(k(k+2)))` sums to `1` at exactly
one real `γ`; that `γ` lies in `(0.2375, 0.2376)`, inside the target window `(0.237, 0.238)`
and inside the `1σ` band `[0.23743, 0.23763]` of the Meissner 2004 literal.

## Main definitions

* `punctureArea n` — `√((n+1)(n+3))`, i.e. `√(k(k+2))` for `k = n + 1 = 2j`; it equals
  `2√(j(j+1))` for the spin `j = k/2` of a horizon puncture.
* `punctureTerm γ n` — `2·exp(−π γ √(k(k+2)))` with `k = n + 1`.
* `meissnerSum γ` — `Σ' n, punctureTerm γ n`, the counting function `f(γ)`.
* `meissnerGamma` — the root, defined by choice from `exists_hasSum_one`; uniqueness is
  `eq_meissnerGamma_of_hasSum`.
* `taylorBaseLow`, `taylorBaseHigh` — the rational Taylor brackets for `exp` used in the
  numerics.

## Main results

* `punctureTerm_eq_spin_form` — each term equals `2·exp(−2π γ √(j(j+1)))`, `j = k/2`.
* `summable_punctureTerm` — the series converges for `γ > 0`.
* `not_summable_punctureTerm_of_nonpos` — for `γ ≤ 0` every term is at least `2`, so the
  series has no sum.
* `meissnerSum_strictAntiOn` — `f` is strictly decreasing on `(0, ∞)` (target 1).
* `meissnerSum_continuousOn` — `f` is continuous on `(0, ∞)`.
* `one_lt_meissnerSum_0237`, `meissnerSum_0238_lt_one` — `f(0.237) > 1 > f(0.238)` (target 2).
* `hasSum_one_mem_window`, `meissnerSum_eq_one_mem_window` — every root lies in
  `(0.237, 0.238)` (target 3); no hypothesis `γ > 0` is needed.
* `one_lt_meissnerSum_02375`, `meissnerSum_02376_lt_one`, `hasSum_one_mem_sharp_window` —
  the same at `0.2375` and `0.2376`.
* `exists_hasSum_one`, `existsUnique_hasSum_one` — the root exists (intermediate value
  theorem) and is unique among all real `γ`.
* `meissnerGamma_mem_meissner2004_interval`, `meissnerGamma_mem_spinNetwork_interval` — the
  root lies inside the bands of the two cited literals.
* `punctureTerm_zero_abck`, `immirzi_val_abckGamma_lt_meissnerGamma` — the `k = 1` term
  alone is solved exactly by the ABCK value `ln 2/(π√3)`, and the full root is larger.
* `not_strictAntiOn_univ` — control: without `γ > 0` the monotonicity claim is false.

## Why this matters

`SpinNetworkTest` carries `γ_M` as the literal `0.2375 ± 0.001` and records a root value
checked outside Lean; `ImmirziBarberoTest` carries `0.23753 ± 0.0001`;
`LoopQuantumCosmologyBounceTest` notes that the counting condition is not built in-repo.
Both literals' bands now have a kernel relation to the equation they came from. Re-keying
`immirzi_meissner_2004` so that its band no longer covers `(0.2375, 0.2376)` breaks
`meissnerGamma_mem_meissner2004_interval`.

## Where it breaks

* That `f(γ) = 1` is the black-hole entropy-matching condition is cited physics
  (Domagala–Lewandowski 2004; Meissner 2004). The kernel analyses the equation; it does
  not derive it from the horizon Hilbert space or from the Bekenstein–Hawking law.
* Other counting schemes solve other equations. For example, the SU(2) treatment with
  weights `2j + 1` gives `γ ≈ 0.274`. Nothing here addresses them.
* The root is located to the window `(0.2375, 0.2376)`, width `10⁻⁴`. Digits beyond
  `0.2375` (the outside-Lean value `0.23753295…`) are not certified here.
* `meissnerSum γ` is a `tsum`, which Lean sets to `0` when the series diverges (`γ ≤ 0`).
  The root statements are phrased through `HasSum`, and `meissnerSum_eq_one_iff` shows that
  `meissnerSum γ = 1` is equivalent, so no root statement depends on that default value.
  The one statement that uses it is the control `not_strictAntiOn_univ`, which records
  where the default value would mislead.
* `ImmirziBarberoTest` and `SpinNetworkTest` are unchanged; their literals stay cited.

Provenance: session 1062, task `claude-meissner-immirzi-root-2026-11-16`.
-/

set_option autoImplicit false
set_option relaxedAutoImplicit false
-- The generated numeric certificates carry long `norm_num` simp sets on one line.
set_option linter.style.longLine false

namespace PhysProof.MeissnerImmirzi

open Real Finset

/-! ## The counting function -/

/-- `√((n+1)(n+3))`: with `k = n + 1 = 2j` this is `√(k(k+2)) = 2√(j(j+1))`, the area
eigenvalue `8π γ ℓ_P² √(j(j+1))` of a spin-`j` puncture in units of `4π γ ℓ_P²`. The shift
`k = n + 1` lets the series run over all of `ℕ`. -/
noncomputable def punctureArea (n : ℕ) : ℝ := Real.sqrt (((n : ℝ) + 1) * ((n : ℝ) + 3))

/-- The `k = n + 1` term of the Domagala–Lewandowski / Meissner counting series,
`2·exp(−π γ √(k(k+2)))`. -/
noncomputable def punctureTerm (γ : ℝ) (n : ℕ) : ℝ :=
  2 * Real.exp (-(Real.pi * γ * punctureArea n))

/-- The counting function `f(γ) = Σ_{k≥1} 2·exp(−π γ √(k(k+2)))`. For `γ ≤ 0` the series
diverges and this `tsum` is Lean's default value `0`; see `meissnerSum_eq_one_iff`. -/
noncomputable def meissnerSum (γ : ℝ) : ℝ := ∑' n : ℕ, punctureTerm γ n

/-- `√(k(k+2)) ≥ k`, in the shifted index: `√((n+1)(n+3)) ≥ n + 1`. -/
theorem punctureArea_ge (n : ℕ) : (n : ℝ) + 1 ≤ punctureArea n := by
  unfold punctureArea
  rw [Real.le_sqrt (by positivity) (by positivity)]
  nlinarith [(Nat.cast_nonneg n : (0 : ℝ) ≤ n)]

theorem punctureArea_pos (n : ℕ) : 0 < punctureArea n :=
  lt_of_lt_of_le (by positivity) (punctureArea_ge n)

theorem punctureTerm_pos (γ : ℝ) (n : ℕ) : 0 < punctureTerm γ n := by
  unfold punctureTerm; positivity

/-- **Spin form.** With `j = (n+1)/2`, the term is `2·exp(−2π γ √(j(j+1)))`, the form in
which Domagala–Lewandowski and Meissner write the counting condition. -/
theorem punctureTerm_eq_spin_form (γ : ℝ) (n : ℕ) :
    punctureTerm γ n =
      2 * Real.exp (-(2 * Real.pi * γ *
        Real.sqrt (((n : ℝ) + 1) / 2 * (((n : ℝ) + 1) / 2 + 1)))) := by
  unfold punctureTerm punctureArea
  have h : ((n : ℝ) + 1) * ((n : ℝ) + 3) =
      2 ^ 2 * (((n : ℝ) + 1) / 2 * (((n : ℝ) + 1) / 2 + 1)) := by
    ring
  rw [h, Real.sqrt_mul (by positivity), Real.sqrt_sq (by norm_num)]
  ring_nf

/-- Geometric majorant: for `γ ≥ 0`, the `k`-th term is at most `2·exp(−π γ)^k`. -/
theorem punctureTerm_le_geometric {γ : ℝ} (hγ : 0 ≤ γ) (n : ℕ) :
    punctureTerm γ n ≤ 2 * Real.exp (-(Real.pi * γ)) ^ (n + 1) := by
  unfold punctureTerm
  rw [← Real.exp_nat_mul]
  have hpg : 0 ≤ Real.pi * γ := mul_nonneg Real.pi_pos.le hγ
  have := punctureArea_ge n
  have : Real.pi * γ * ((n : ℝ) + 1) ≤ Real.pi * γ * punctureArea n :=
    mul_le_mul_of_nonneg_left this hpg
  have key : -(Real.pi * γ * punctureArea n) ≤ ((n + 1 : ℕ) : ℝ) * -(Real.pi * γ) := by
    push_cast; linarith
  have := Real.exp_le_exp.mpr key
  linarith

theorem exp_neg_pi_mul_lt_one {γ : ℝ} (hγ : 0 < γ) : Real.exp (-(Real.pi * γ)) < 1 := by
  rw [Real.exp_lt_one_iff]
  have := mul_pos Real.pi_pos hγ
  linarith

/-- The counting series converges for every `γ > 0`. -/
theorem summable_punctureTerm {γ : ℝ} (hγ : 0 < γ) : Summable (punctureTerm γ) := by
  have hr0 : 0 ≤ Real.exp (-(Real.pi * γ)) := (Real.exp_pos _).le
  have hgeo : Summable (fun n : ℕ => 2 * Real.exp (-(Real.pi * γ)) ^ (n + 1)) := by
    have := (summable_geometric_of_lt_one hr0 (exp_neg_pi_mul_lt_one hγ)).mul_left
      (2 * Real.exp (-(Real.pi * γ)))
    refine this.congr (fun n => ?_)
    ring
  exact Summable.of_nonneg_of_le (fun n => (punctureTerm_pos γ n).le)
    (punctureTerm_le_geometric hγ.le) hgeo

/-- For `γ ≤ 0` every term is at least `2`. -/
theorem two_le_punctureTerm_of_nonpos {γ : ℝ} (hγ : γ ≤ 0) (n : ℕ) : 2 ≤ punctureTerm γ n := by
  unfold punctureTerm
  have h1 : 0 ≤ -(Real.pi * γ * punctureArea n) := by
    have : Real.pi * γ ≤ 0 := mul_nonpos_of_nonneg_of_nonpos Real.pi_pos.le hγ
    have := mul_nonpos_of_nonpos_of_nonneg this (punctureArea_pos n).le
    linarith
  have := Real.one_le_exp h1
  linarith

/-- For `γ ≤ 0` the counting series has no sum: its terms do not tend to `0`. -/
theorem not_summable_punctureTerm_of_nonpos {γ : ℝ} (hγ : γ ≤ 0) :
    ¬ Summable (punctureTerm γ) := by
  intro hs
  have ht := hs.tendsto_atTop_zero
  have hev : ∀ᶠ n in Filter.atTop, punctureTerm γ n < 1 :=
    ht.eventually (gt_mem_nhds (by norm_num))
  obtain ⟨N, hN⟩ := hev.exists_forall_of_atTop
  have := hN N le_rfl
  have := two_le_punctureTerm_of_nonpos hγ N
  linarith

/-- Convergence of the counting series forces `γ > 0`. -/
theorem pos_of_summable {γ : ℝ} (hs : Summable (punctureTerm γ)) : 0 < γ := by
  by_contra h
  exact not_summable_punctureTerm_of_nonpos (not_lt.mp h) hs

/-- Each term is strictly decreasing in `γ` on all of `ℝ`, because `π √(k(k+2)) > 0`. -/
theorem punctureTerm_strictAnti (n : ℕ) : StrictAnti (fun γ => punctureTerm γ n) := by
  intro a b hab
  simp only [punctureTerm]
  have hc : 0 < Real.pi * punctureArea n := mul_pos Real.pi_pos (punctureArea_pos n)
  have : Real.pi * a * punctureArea n < Real.pi * b * punctureArea n := by
    nlinarith
  have := Real.exp_lt_exp.mpr
    (show -(Real.pi * b * punctureArea n) < -(Real.pi * a * punctureArea n) by linarith)
  linarith

/-- **Target 1.** The counting function is strictly decreasing on `(0, ∞)`. The restriction
to `γ > 0` is needed: see `not_strictAntiOn_univ`. -/
theorem meissnerSum_strictAntiOn : StrictAntiOn meissnerSum (Set.Ioi 0) := by
  intro a ha b hb hab
  exact (summable_punctureTerm hb).tsum_lt_tsum (i := 0)
    (fun n => ((punctureTerm_strictAnti n) hab).le) ((punctureTerm_strictAnti 0) hab)
    (summable_punctureTerm ha)

/-- `meissnerSum γ = 1` says exactly that the series converges to `1`. The forward direction
uses that a divergent series has `tsum = 0 ≠ 1`, so this equation never holds by default. -/
theorem meissnerSum_eq_one_iff (γ : ℝ) : meissnerSum γ = 1 ↔ HasSum (punctureTerm γ) 1 := by
  constructor
  · intro h
    have hs : Summable (punctureTerm γ) := by
      by_contra hns
      have := tsum_eq_zero_of_not_summable hns
      unfold meissnerSum at h
      rw [this] at h
      norm_num at h
    rw [← h]
    exact hs.hasSum
  · intro h
    exact h.tsum_eq

/-- Continuity on `[a, ∞)` for `a > 0`, by the Weierstrass M-test with the geometric
majorant `2·exp(−π a)^k`. -/
theorem meissnerSum_continuousOn_Ici {a : ℝ} (ha : 0 < a) :
    ContinuousOn meissnerSum (Set.Ici a) := by
  have hr0 : 0 ≤ Real.exp (-(Real.pi * a)) := (Real.exp_pos _).le
  have hgeo : Summable (fun n : ℕ => 2 * Real.exp (-(Real.pi * a)) ^ (n + 1)) := by
    have := (summable_geometric_of_lt_one hr0 (exp_neg_pi_mul_lt_one ha)).mul_left
      (2 * Real.exp (-(Real.pi * a)))
    refine this.congr (fun n => ?_)
    ring
  refine continuousOn_tsum (u := fun n : ℕ => 2 * Real.exp (-(Real.pi * a)) ^ (n + 1))
    (fun n => ?_) hgeo (fun n x hx => ?_)
  · unfold punctureTerm
    fun_prop
  · rw [Real.norm_eq_abs, abs_of_pos (punctureTerm_pos x n)]
    have hx' : a ≤ x := hx
    calc punctureTerm x n ≤ punctureTerm a n :=
          (punctureTerm_strictAnti n).antitone hx'
      _ ≤ _ := punctureTerm_le_geometric ha.le n

/-- The counting function is continuous on `(0, ∞)`. -/
theorem meissnerSum_continuousOn : ContinuousOn meissnerSum (Set.Ioi 0) := by
  intro x hx
  have hx' : (0 : ℝ) < x := hx
  have h := meissnerSum_continuousOn_Ici (half_pos hx')
  have hmem : Set.Ici (x / 2) ∈ nhds x := Ici_mem_nhds (by linarith)
  exact (h.continuousAt hmem).continuousWithinAt

/-- A partial sum is a lower bound (all terms are positive). -/
theorem sum_range_le_meissnerSum {γ : ℝ} (hγ : 0 < γ) (N : ℕ) :
    ∑ n ∈ range N, punctureTerm γ n ≤ meissnerSum γ :=
  (summable_punctureTerm hγ).sum_le_tsum _ (fun n _ => (punctureTerm_pos γ n).le)

/-- A partial sum plus a geometric tail is an upper bound: if `exp(−π γ) ≤ r < 1`, then
`f(γ) ≤ Σ_{n<N} term_n + 2 r^{N+1}/(1 − r)`. -/
theorem meissnerSum_le_sum_range_add_tail {γ r : ℝ} (hγ : 0 < γ)
    (hr : Real.exp (-(Real.pi * γ)) ≤ r) (hr1 : r < 1) (N : ℕ) :
    meissnerSum γ ≤ ∑ n ∈ range N, punctureTerm γ n + 2 * r ^ (N + 1) / (1 - r) := by
  have hs := summable_punctureTerm hγ
  have hsplit := hs.sum_add_tsum_nat_add N
  have hr0 : 0 ≤ r := le_trans (Real.exp_pos _).le hr
  have hgeo : Summable (fun n : ℕ => 2 * r ^ (N + 1) * r ^ n) :=
    (summable_geometric_of_lt_one hr0 hr1).mul_left _
  have htail : ∑' n, punctureTerm γ (n + N) ≤ ∑' n : ℕ, 2 * r ^ (N + 1) * r ^ n := by
    refine ((summable_nat_add_iff N).mpr hs).tsum_le_tsum (fun n => ?_) hgeo
    calc punctureTerm γ (n + N) ≤ 2 * Real.exp (-(Real.pi * γ)) ^ (n + N + 1) :=
          punctureTerm_le_geometric hγ.le _
      _ ≤ 2 * r ^ (n + N + 1) := by
          gcongr
      _ = 2 * r ^ (N + 1) * r ^ n := by ring
  have hval : ∑' n : ℕ, 2 * r ^ (N + 1) * r ^ n = 2 * r ^ (N + 1) / (1 - r) := by
    rw [tsum_mul_left, tsum_geometric_of_lt_one hr0 hr1, div_eq_mul_inv]
  unfold meissnerSum
  rw [← hsplit]
  linarith

/-! ## Taylor brackets for `exp` -/

/-- `S_k(x/m) − E_k(x/m)`: the `k`-term Taylor sum of `exp` at `x/m` minus Mathlib's
remainder bound `|x/m|^k (k+1)/(k!·k)` (`Real.exp_bound`, valid for `|x/m| ≤ 1`). -/
noncomputable def taylorBaseLow (x : ℝ) (m k : ℕ) : ℝ :=
  (∑ i ∈ range k, (x / m) ^ i / (i.factorial : ℝ)) -
    |x / m| ^ k * ((k.succ : ℝ) / (k.factorial * k))

/-- `S_k(x/m) + E_k(x/m)`, the matching upper value. -/
noncomputable def taylorBaseHigh (x : ℝ) (m k : ℕ) : ℝ :=
  (∑ i ∈ range k, (x / m) ^ i / (i.factorial : ℝ)) +
    |x / m| ^ k * ((k.succ : ℝ) / (k.factorial * k))

theorem exp_div_mem_taylor (x : ℝ) (m k : ℕ) (hk : 0 < k) (hx : |x / m| ≤ 1) :
    taylorBaseLow x m k ≤ Real.exp (x / m) ∧ Real.exp (x / m) ≤ taylorBaseHigh x m k := by
  have h := Real.exp_bound hx hk
  rw [abs_sub_le_iff] at h
  unfold taylorBaseLow taylorBaseHigh
  constructor <;> linarith [h.1, h.2]

theorem exp_eq_exp_div_pow (x : ℝ) {m : ℕ} (hm : 0 < m) :
    Real.exp x = Real.exp (x / m) ^ m := by
  rw [← Real.exp_nat_mul]
  congr 1
  have : (m : ℝ) ≠ 0 := by exact_mod_cast hm.ne'
  field_simp

/-- Lower bracket: `exp x ≥ (S − E)^m` whenever `|x/m| ≤ 1` and `S − E ≥ 0`. -/
theorem taylorBaseLow_pow_le_exp (x : ℝ) {m k : ℕ} (hm : 0 < m) (hk : 0 < k)
    (hx : |x / m| ≤ 1) (hpos : 0 ≤ taylorBaseLow x m k) :
    taylorBaseLow x m k ^ m ≤ Real.exp x := by
  rw [exp_eq_exp_div_pow x hm]
  exact pow_le_pow_left₀ hpos (exp_div_mem_taylor x m k hk hx).1 m

/-- Upper bracket: `exp x ≤ (S + E)^m` whenever `|x/m| ≤ 1`. -/
theorem exp_le_taylorBaseHigh_pow (x : ℝ) {m k : ℕ} (hm : 0 < m) (hk : 0 < k)
    (hx : |x / m| ≤ 1) : Real.exp x ≤ taylorBaseHigh x m k ^ m := by
  rw [exp_eq_exp_div_pow x hm]
  exact pow_le_pow_left₀ (Real.exp_pos _).le (exp_div_mem_taylor x m k hk hx).2 m

/-! ## Rational certificates for single terms -/

/-- **Lower certificate for one term.** If `h ≥ √(k(k+2))` (checked as `k(k+2) ≤ h²`),
`3.141593·γ·h ≤ y` and `d ≤ 2·(S − E)^m` for the Taylor data of `exp(−y)`, then
`d ≤ punctureTerm γ n`. Uses `π < 3.141593` (`Real.pi_lt_d6`). -/
theorem le_punctureTerm_of_bounds {γ h y d : ℝ} {n m : ℕ} (hγ : 0 ≤ γ) (hh0 : 0 ≤ h)
    (hh : ((n : ℝ) + 1) * ((n : ℝ) + 3) ≤ h ^ 2) (hy : 3.141593 * γ * h ≤ y)
    (hm : 0 < m) (hym : |(-y) / m| ≤ 1) (hpos : 0 ≤ taylorBaseLow (-y) m 10)
    (hd : d ≤ 2 * taylorBaseLow (-y) m 10 ^ m) : d ≤ punctureTerm γ n := by
  have hs : punctureArea n ≤ h := by
    unfold punctureArea
    rw [Real.sqrt_le_left hh0]
    exact hh
  have hs0 := (punctureArea_pos n).le
  have hpi : Real.pi * γ * punctureArea n ≤ 3.141593 * γ * h := by
    have h1 : Real.pi * γ ≤ 3.141593 * γ :=
      mul_le_mul_of_nonneg_right Real.pi_lt_d6.le hγ
    calc Real.pi * γ * punctureArea n ≤ 3.141593 * γ * punctureArea n :=
          mul_le_mul_of_nonneg_right h1 hs0
      _ ≤ 3.141593 * γ * h := mul_le_mul_of_nonneg_left hs (by positivity)
  have hexp : Real.exp (-y) ≤ Real.exp (-(Real.pi * γ * punctureArea n)) :=
    Real.exp_le_exp.mpr (by linarith)
  have ht := taylorBaseLow_pow_le_exp (-y) hm (by norm_num) hym hpos
  unfold punctureTerm
  linarith

/-- **Upper certificate for one term.** If `0 ≤ l ≤ √(k(k+2))` (checked as `l² ≤ k(k+2)`),
`y ≤ 3.141592·γ·l` and `2·(S + E)^m ≤ e` for the Taylor data of `exp(−y)`, then
`punctureTerm γ n ≤ e`. Uses `3.141592 < π` (`Real.pi_gt_d6`). -/
theorem punctureTerm_le_of_bounds {γ l y e : ℝ} {n m : ℕ} (hγ : 0 ≤ γ) (hl0 : 0 ≤ l)
    (hl : l ^ 2 ≤ ((n : ℝ) + 1) * ((n : ℝ) + 3)) (hy : y ≤ 3.141592 * γ * l)
    (hm : 0 < m) (hym : |(-y) / m| ≤ 1) (he : 2 * taylorBaseHigh (-y) m 10 ^ m ≤ e) :
    punctureTerm γ n ≤ e := by
  have hs : l ≤ punctureArea n := by
    unfold punctureArea
    rw [Real.le_sqrt hl0 (by positivity)]
    exact hl
  have hpi : 3.141592 * γ * l ≤ Real.pi * γ * punctureArea n := by
    have h1 : 3.141592 * γ ≤ Real.pi * γ :=
      mul_le_mul_of_nonneg_right Real.pi_gt_d6.le hγ
    calc 3.141592 * γ * l ≤ Real.pi * γ * l := mul_le_mul_of_nonneg_right h1 hl0
      _ ≤ Real.pi * γ * punctureArea n :=
          mul_le_mul_of_nonneg_left hs (mul_nonneg Real.pi_pos.le hγ)
  have hexp : Real.exp (-(Real.pi * γ * punctureArea n)) ≤ Real.exp (-y) :=
    Real.exp_le_exp.mpr (by linarith)
  have ht := exp_le_taylorBaseHigh_pow (-y) (k := 10) hm (by norm_num) hym
  unfold punctureTerm
  linarith

/-- Upper certificate for the geometric ratio `exp(−π γ)`. -/
theorem exp_neg_pi_mul_le_of {γ y r : ℝ} (hγ : 0 ≤ γ) (hy : y ≤ 3.141592 * γ)
    (hy1 : |(-y) / ((1 : ℕ) : ℝ)| ≤ 1) (hr : taylorBaseHigh (-y) 1 10 ^ 1 ≤ r) :
    Real.exp (-(Real.pi * γ)) ≤ r := by
  have hpi : 3.141592 * γ ≤ Real.pi * γ := mul_le_mul_of_nonneg_right Real.pi_gt_d6.le hγ
  have hexp : Real.exp (-(Real.pi * γ)) ≤ Real.exp (-y) := Real.exp_le_exp.mpr (by linarith)
  have ht := exp_le_taylorBaseHigh_pow (-y) (m := 1) (k := 10) (by norm_num) (by norm_num) hy1
  linarith

/-! ## The brackets at `0.237`, `0.238` (target 2) and at `0.2375`, `0.2376`

The decimals below were produced by an exact-rational script and are re-checked here by
`norm_num`; nothing about them is trusted. For each term the certificate fixes a
six-digit decimal bracket for `√(k(k+2))`, a six-digit exponent `y`, a split `m = ⌈y⌉`
and ten Taylor terms. -/

/-- **Lower bracket, `1 < f(0.237)`.** The first nine terms (`k = 1, …, 9`) alone sum to at least
    `1.00332637`; every other term is positive and is dropped. Each term is bounded below through
    `√(k(k+2)) ≤ h_k` (a six-digit decimal, checked by squaring), `π < 3.141593` (`Real.pi_lt_d6`)
    and the Taylor lower bracket of `exp(−y/m)` raised to the `m`-th power (`le_punctureTerm_of_bounds`). -/
theorem one_lt_meissnerSum_0237 : 1 < meissnerSum 0.237 := by
  have h0 : (0.5507552 : ℝ) ≤ punctureTerm 0.237 0 :=
    le_punctureTerm_of_bounds (h := 1.732051) (y := 1.289612) (m := 2)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
      (by norm_num [abs_le]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial])
  have h1 : (0.24346528 : ℝ) ≤ punctureTerm 0.237 1 :=
    le_punctureTerm_of_bounds (h := 2.828428) (y := 2.105928) (m := 3)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
      (by norm_num [abs_le]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial])
  have h2 : (0.11185904 : ℝ) ≤ punctureTerm 0.237 2 :=
    le_punctureTerm_of_bounds (h := 3.872984) (y := 2.88366) (m := 3)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
      (by norm_num [abs_le]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial])
  have h3 : (0.05210845 : ℝ) ≤ punctureTerm 0.237 3 :=
    le_punctureTerm_of_bounds (h := 4.89898) (y := 3.647573) (m := 4)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
      (by norm_num [abs_le]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial])
  have h4 : (0.02443553 : ℝ) ≤ punctureTerm 0.237 4 :=
    le_punctureTerm_of_bounds (h := 5.91608) (y := 4.404862) (m := 5)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
      (by norm_num [abs_le]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial])
  have h5 : (0.01150122 : ℝ) ≤ punctureTerm 0.237 5 :=
    le_punctureTerm_of_bounds (h := 6.928204) (y := 5.158447) (m := 6)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
      (by norm_num [abs_le]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial])
  have h6 : (0.00542572 : ℝ) ≤ punctureTerm 0.237 6 :=
    le_punctureTerm_of_bounds (h := 7.937254) (y := 5.909743) (m := 6)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
      (by norm_num [abs_le]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial])
  have h7 : (0.00256349 : ℝ) ≤ punctureTerm 0.237 7 :=
    le_punctureTerm_of_bounds (h := 8.944272) (y := 6.659526) (m := 7)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
      (by norm_num [abs_le]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial])
  have h8 : (0.00121244 : ℝ) ≤ punctureTerm 0.237 8 :=
    le_punctureTerm_of_bounds (h := 9.949875) (y := 7.408255) (m := 8)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
      (by norm_num [abs_le]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial])
  have hs := sum_range_le_meissnerSum (γ := 0.237) (by norm_num) 9
  simp only [Finset.sum_range_succ, Finset.sum_range_zero] at hs
  linarith

/-- **Upper bracket, `f(0.238) < 1`.** The first ten terms (`k = 1, …, 10`) sum to at most `0.99565341`;
    the tail `Σ_{k ≥ 11}` is at most `2 r¹¹ / (1 − r) ≤ 0.00101781` with `r = 0.4734552 ≥ exp(−π · 0.238)`,
    using `√(k(k+2)) ≥ k`; the total is at most `0.99667122`. Each explicit term is bounded above
    through `√(k(k+2)) ≥ l_k`, `3.141592 < π` (`Real.pi_gt_d6`) and the Taylor upper bracket. -/
theorem meissnerSum_0238_lt_one : meissnerSum 0.238 < 1 := by
  have h0 : punctureTerm 0.238 0 ≤ (0.5477678 : ℝ) :=
    punctureTerm_le_of_bounds (l := 1.73205) (y := 1.295051) (m := 2)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
      (by norm_num [abs_le]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial])
  have h1 : punctureTerm 0.238 1 ≤ (0.24131219 : ℝ) :=
    punctureTerm_le_of_bounds (l := 2.828427) (y := 2.114811) (m := 3)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
      (by norm_num [abs_le]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial])
  have h2 : punctureTerm 0.238 2 ≤ (0.11050688 : ℝ) :=
    punctureTerm_le_of_bounds (l := 3.872983) (y := 2.895825) (m := 3)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
      (by norm_num [abs_le]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial])
  have h3 : punctureTerm 0.238 3 ≤ (0.05131288 : ℝ) :=
    punctureTerm_le_of_bounds (l := 4.898979) (y := 3.662961) (m := 4)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
      (by norm_num [abs_le]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial])
  have h4 : punctureTerm 0.238 4 ≤ (0.0239857 : ℝ) :=
    punctureTerm_le_of_bounds (l := 5.916079) (y := 4.423445) (m := 5)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
      (by norm_num [abs_le]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial])
  have h5 : punctureTerm 0.238 5 ≤ (0.01125367 : ℝ) :=
    punctureTerm_le_of_bounds (l := 6.928203) (y := 5.180209) (m := 6)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
      (by norm_num [abs_le]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial])
  have h6 : punctureTerm 0.238 6 ≤ (0.00529217 : ℝ) :=
    punctureTerm_le_of_bounds (l := 7.937253) (y := 5.934675) (m := 6)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
      (by norm_num [abs_le]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial])
  have h7 : punctureTerm 0.238 7 ≤ (0.00249249 : ℝ) :=
    punctureTerm_le_of_bounds (l := 8.944271) (y := 6.687621) (m := 7)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
      (by norm_num [abs_le]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial])
  have h8 : punctureTerm 0.238 8 ≤ (0.00117515 : ℝ) :=
    punctureTerm_le_of_bounds (l := 9.949874) (y := 7.439509) (m := 8)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
      (by norm_num [abs_le]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial])
  have h9 : punctureTerm 0.238 9 ≤ (0.00055448 : ℝ) :=
    punctureTerm_le_of_bounds (l := 10.954451) (y := 8.19063) (m := 9)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
      (by norm_num [abs_le]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial])
  have hr : Real.exp (-(Real.pi * 0.238)) ≤ (0.4734552 : ℝ) :=
    exp_neg_pi_mul_le_of (y := 0.747698) (by norm_num) (by norm_num) (by norm_num [abs_le])
      (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial])
  have hs := meissnerSum_le_sum_range_add_tail (γ := 0.238) (by norm_num) hr (by norm_num) 10
  have ht : 2 * (0.4734552 : ℝ) ^ (10 + 1) / (1 - 0.4734552) ≤ 0.00101781 := by norm_num
  simp only [Finset.sum_range_succ, Finset.sum_range_zero] at hs
  linarith

/-- **Sharp lower bracket, `1 < f(0.2375)`.** Thirteen explicit terms (`k = 1, …, 13`) sum to at
    least `1.00021693`; the remaining terms are positive and dropped. -/
theorem one_lt_meissnerSum_02375 : 1 < meissnerSum 0.2375 := by
  have h0 : (0.54925863 : ℝ) ≤ punctureTerm 0.2375 0 :=
    le_punctureTerm_of_bounds (h := 1.732051) (y := 1.292333) (m := 2)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
      (by norm_num [abs_le]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial])
  have h1 : (0.24238596 : ℝ) ≤ punctureTerm 0.2375 1 :=
    le_punctureTerm_of_bounds (h := 2.828428) (y := 2.110371) (m := 3)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
      (by norm_num [abs_le]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial])
  have h2 : (0.11118054 : ℝ) ≤ punctureTerm 0.2375 2 :=
    le_punctureTerm_of_bounds (h := 3.872984) (y := 2.889744) (m := 3)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
      (by norm_num [abs_le]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial])
  have h3 : (0.05170901 : ℝ) ≤ punctureTerm 0.2375 3 :=
    le_punctureTerm_of_bounds (h := 4.89898) (y := 3.655268) (m := 4)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
      (by norm_num [abs_le]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial])
  have h4 : (0.0242095 : ℝ) ≤ punctureTerm 0.2375 4 :=
    le_punctureTerm_of_bounds (h := 5.91608) (y := 4.414155) (m := 5)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
      (by norm_num [abs_le]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial])
  have h5 : (0.01137673 : ℝ) ≤ punctureTerm 0.2375 5 :=
    le_punctureTerm_of_bounds (h := 6.928204) (y := 5.16933) (m := 6)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
      (by norm_num [abs_le]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial])
  have h6 : (0.00535849 : ℝ) ≤ punctureTerm 0.2375 6 :=
    le_punctureTerm_of_bounds (h := 7.937254) (y := 5.922211) (m := 6)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
      (by norm_num [abs_le]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial])
  have h7 : (0.00252772 : ℝ) ≤ punctureTerm 0.2375 7 :=
    le_punctureTerm_of_bounds (h := 8.944272) (y := 6.673575) (m := 7)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
      (by norm_num [abs_le]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial])
  have h8 : (0.00119364 : ℝ) ≤ punctureTerm 0.2375 8 :=
    le_punctureTerm_of_bounds (h := 9.949875) (y := 7.423884) (m := 8)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
      (by norm_num [abs_le]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial])
  have h9 : (0.00056409 : ℝ) ≤ punctureTerm 0.2375 9 :=
    le_punctureTerm_of_bounds (h := 10.954452) (y := 8.173428) (m := 9)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
      (by norm_num [abs_le]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial])
  have h10 : (0.00026673 : ℝ) ≤ punctureTerm 0.2375 10 :=
    le_punctureTerm_of_bounds (h := 11.958261) (y := 8.922398) (m := 9)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
      (by norm_num [abs_le]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial])
  have h11 : (0.00012618 : ℝ) ≤ punctureTerm 0.2375 11 :=
    le_punctureTerm_of_bounds (h := 12.961482) (y := 9.67093) (m := 10)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
      (by norm_num [abs_le]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial])
  have h12 : (0.00005971 : ℝ) ≤ punctureTerm 0.2375 12 :=
    le_punctureTerm_of_bounds (h := 13.964241) (y := 10.419116) (m := 11)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
      (by norm_num [abs_le]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial])
  have hs := sum_range_le_meissnerSum (γ := 0.2375) (by norm_num) 13
  simp only [Finset.sum_range_succ, Finset.sum_range_zero] at hs
  linarith

/-- **Sharp upper bracket, `f(0.2376) < 1`.** Fourteen explicit terms sum to at most `0.99942196`;
    the tail `Σ_{k ≥ 15}` is at most `2 r¹⁵ / (1 − r) ≤ 0.00005218` with `r = 0.47405023 ≥ exp(−π · 0.2376)`;
    the total is at most `0.99947414`. -/
theorem meissnerSum_02376_lt_one : meissnerSum 0.2376 < 1 := by
  have h0 : punctureTerm 0.2376 0 ≤ (0.54896104 : ℝ) :=
    punctureTerm_le_of_bounds (l := 1.73205) (y := 1.292875) (m := 2)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
      (by norm_num [abs_le]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial])
  have h1 : punctureTerm 0.2376 1 ≤ (0.24217134 : ℝ) :=
    punctureTerm_le_of_bounds (l := 2.828427) (y := 2.111257) (m := 3)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
      (by norm_num [abs_le]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial])
  have h2 : punctureTerm 0.2376 2 ≤ (0.11104603 : ℝ) :=
    punctureTerm_le_of_bounds (l := 3.872983) (y := 2.890958) (m := 3)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
      (by norm_num [abs_le]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial])
  have h3 : punctureTerm 0.2376 3 ≤ (0.05162979 : ℝ) :=
    punctureTerm_le_of_bounds (l := 4.898979) (y := 3.656804) (m := 4)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
      (by norm_num [abs_le]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial])
  have h4 : punctureTerm 0.2376 4 ≤ (0.02416467 : ℝ) :=
    punctureTerm_le_of_bounds (l := 5.916079) (y := 4.416011) (m := 5)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
      (by norm_num [abs_le]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial])
  have h5 : punctureTerm 0.2376 5 ≤ (0.01135207 : ℝ) :=
    punctureTerm_le_of_bounds (l := 6.928203) (y := 5.171503) (m := 6)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
      (by norm_num [abs_le]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial])
  have h6 : punctureTerm 0.2376 6 ≤ (0.00534522 : ℝ) :=
    punctureTerm_le_of_bounds (l := 7.937253) (y := 5.924701) (m := 6)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
      (by norm_num [abs_le]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial])
  have h7 : punctureTerm 0.2376 7 ≤ (0.00252067 : ℝ) :=
    punctureTerm_le_of_bounds (l := 8.944271) (y := 6.676381) (m := 7)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
      (by norm_num [abs_le]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial])
  have h8 : punctureTerm 0.2376 8 ≤ (0.00118994 : ℝ) :=
    punctureTerm_le_of_bounds (l := 9.949874) (y := 7.427006) (m := 8)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
      (by norm_num [abs_le]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial])
  have h9 : punctureTerm 0.2376 9 ≤ (0.00056217 : ℝ) :=
    punctureTerm_le_of_bounds (l := 10.954451) (y := 8.176865) (m := 9)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
      (by norm_num [abs_le]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial])
  have h10 : punctureTerm 0.2376 10 ≤ (0.00026574 : ℝ) :=
    punctureTerm_le_of_bounds (l := 11.95826) (y := 8.92615) (m := 9)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
      (by norm_num [abs_le]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial])
  have h11 : punctureTerm 0.2376 11 ≤ (0.00012568 : ℝ) :=
    punctureTerm_le_of_bounds (l := 12.961481) (y := 9.674997) (m := 10)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
      (by norm_num [abs_le]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial])
  have h12 : punctureTerm 0.2376 12 ≤ (0.00005946 : ℝ) :=
    punctureTerm_le_of_bounds (l := 13.96424) (y := 10.423498) (m := 11)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
      (by norm_num [abs_le]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial])
  have h13 : punctureTerm 0.2376 13 ≤ (0.00002814 : ℝ) :=
    punctureTerm_le_of_bounds (l := 14.966629) (y := 11.171724) (m := 12)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
      (by norm_num [abs_le]) (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial])
  have hr : Real.exp (-(Real.pi * 0.2376)) ≤ (0.47405023 : ℝ) :=
    exp_neg_pi_mul_le_of (y := 0.746442) (by norm_num) (by norm_num) (by norm_num [abs_le])
      (by norm_num [taylorBaseLow, taylorBaseHigh, Finset.sum_range_succ, Nat.factorial])
  have hs := meissnerSum_le_sum_range_add_tail (γ := 0.2376) (by norm_num) hr (by norm_num) 14
  have ht : 2 * (0.47405023 : ℝ) ^ (14 + 1) / (1 - 0.47405023) ≤ 0.00005218 := by norm_num
  simp only [Finset.sum_range_succ, Finset.sum_range_zero] at hs
  linarith

/-! ## The root: location, existence, uniqueness -/

/-- **Window from a bracket.** If `0 < a`, `0 < b`, `1 < f(a)` and `f(b) < 1`, then every `γ`
at which the counting series converges to `1` satisfies `a < γ < b`. Positivity of `γ` is
derived from the convergence (`pos_of_summable`), not assumed. -/
theorem mem_Ioo_of_hasSum_one {a b γ : ℝ} (ha : 0 < a) (hb : 0 < b) (hfa : 1 < meissnerSum a)
    (hfb : meissnerSum b < 1) (h : HasSum (punctureTerm γ) 1) : a < γ ∧ γ < b := by
  have hγ : 0 < γ := pos_of_summable h.summable
  have hf : meissnerSum γ = 1 := h.tsum_eq
  constructor
  · by_contra hle
    have := meissnerSum_strictAntiOn.antitoneOn (show γ ∈ Set.Ioi (0 : ℝ) from hγ)
      (show a ∈ Set.Ioi (0 : ℝ) from ha) (not_lt.mp hle)
    linarith
  · by_contra hle
    have := meissnerSum_strictAntiOn.antitoneOn (show b ∈ Set.Ioi (0 : ℝ) from hb)
      (show γ ∈ Set.Ioi (0 : ℝ) from hγ) (not_lt.mp hle)
    linarith

/-- **Target 3.** Every real `γ` at which the counting series converges to `1` lies in
`(0.237, 0.238)`. No hypothesis `γ > 0` is needed: for `γ ≤ 0` the series has no sum. -/
theorem hasSum_one_mem_window {γ : ℝ} (h : HasSum (punctureTerm γ) 1) :
    0.237 < γ ∧ γ < 0.238 :=
  mem_Ioo_of_hasSum_one (by norm_num) (by norm_num) one_lt_meissnerSum_0237
    meissnerSum_0238_lt_one h

/-- **Target 3, `tsum` form.** `f(γ) = 1 → γ ∈ (0.237, 0.238)` for every real `γ`. The
work item's hypothesis `γ > 0` is not needed, because `meissnerSum γ = 1` already forces
convergence (`meissnerSum_eq_one_iff`) and convergence forces `γ > 0`. -/
theorem meissnerSum_eq_one_mem_window {γ : ℝ} (h : meissnerSum γ = 1) :
    0.237 < γ ∧ γ < 0.238 :=
  hasSum_one_mem_window ((meissnerSum_eq_one_iff γ).mp h)

/-- Every root lies in `(0.2375, 0.2376)`. -/
theorem hasSum_one_mem_sharp_window {γ : ℝ} (h : HasSum (punctureTerm γ) 1) :
    0.2375 < γ ∧ γ < 0.2376 :=
  mem_Ioo_of_hasSum_one (by norm_num) (by norm_num) one_lt_meissnerSum_02375
    meissnerSum_02376_lt_one h

/-- **Existence.** The intermediate value theorem on `[0.2375, 0.2376]`, where `f` is
continuous and crosses `1`, gives a root; the sharp window makes it interior. -/
theorem exists_hasSum_one : ∃ γ, 0.2375 < γ ∧ γ < 0.2376 ∧ HasSum (punctureTerm γ) 1 := by
  have hcont : ContinuousOn meissnerSum (Set.Icc 0.2375 0.2376) :=
    meissnerSum_continuousOn.mono (fun x hx => lt_of_lt_of_le (by norm_num) hx.1)
  have hivt := intermediate_value_Icc' (by norm_num : (0.2375 : ℝ) ≤ 0.2376) hcont
  obtain ⟨γ, -, hγ1⟩ := hivt ⟨meissnerSum_02376_lt_one.le, one_lt_meissnerSum_02375.le⟩
  have h := (meissnerSum_eq_one_iff γ).mp hγ1
  exact ⟨γ, (hasSum_one_mem_sharp_window h).1, (hasSum_one_mem_sharp_window h).2, h⟩

/-- **Existence and uniqueness.** Exactly one real `γ` makes the counting series converge to
`1`. Uniqueness is strict monotonicity on `(0, ∞)`, where every root lies. -/
theorem existsUnique_hasSum_one : ∃! γ, HasSum (punctureTerm γ) 1 := by
  obtain ⟨γ, -, -, h⟩ := exists_hasSum_one
  refine ⟨γ, h, fun γ' h' => ?_⟩
  have h1 : γ ∈ Set.Ioi (0 : ℝ) := pos_of_summable h.summable
  have h2 : γ' ∈ Set.Ioi (0 : ℝ) := pos_of_summable h'.summable
  exact meissnerSum_strictAntiOn.injOn h2 h1 (h'.tsum_eq.trans h.tsum_eq.symm)

/-- The Barbero–Immirzi value fixed by the counting equation, chosen from
`exists_hasSum_one`. By `eq_meissnerGamma_of_hasSum` the choice is forced. -/
noncomputable def meissnerGamma : ℝ := Classical.choose exists_hasSum_one

theorem meissnerGamma_spec :
    0.2375 < meissnerGamma ∧ meissnerGamma < 0.2376 ∧
      HasSum (punctureTerm meissnerGamma) 1 :=
  Classical.choose_spec exists_hasSum_one

/-- `γ_M` solves the counting equation. -/
theorem meissnerGamma_hasSum : HasSum (punctureTerm meissnerGamma) 1 :=
  meissnerGamma_spec.2.2

theorem meissnerSum_meissnerGamma : meissnerSum meissnerGamma = 1 :=
  meissnerGamma_hasSum.tsum_eq

/-- `γ_M` is the only solution. -/
theorem eq_meissnerGamma_of_hasSum {γ : ℝ} (h : HasSum (punctureTerm γ) 1) :
    γ = meissnerGamma :=
  existsUnique_hasSum_one.unique h meissnerGamma_hasSum

/-- `γ_M ∈ (0.2375, 0.2376)`. -/
theorem meissnerGamma_mem_sharp_window : 0.2375 < meissnerGamma ∧ meissnerGamma < 0.2376 :=
  ⟨meissnerGamma_spec.1, meissnerGamma_spec.2.1⟩

/-- `γ_M ∈ (0.237, 0.238)`. -/
theorem meissnerGamma_mem_window : 0.237 < meissnerGamma ∧ meissnerGamma < 0.238 :=
  hasSum_one_mem_window meissnerGamma_hasSum

/-! ## The cited literals -/

/-- **The Meissner 2004 literal's band contains the root.** `immirzi_meissner_2004` in
`ImmirziBarberoTest` is `0.23753 ± 0.0001`; its interval `[0.23743, 0.23763]` contains
`γ_M`. The literal's digits stay cited; this checks only that its band holds the root. -/
theorem meissnerGamma_mem_meissner2004_interval :
    meissnerGamma ∈ immirzi_meissner_2004.interval := by
  obtain ⟨h1, h2⟩ := meissnerGamma_mem_sharp_window
  unfold Measurement.interval
  simp only [immirzi_meissner_2004]
  constructor <;> push_cast <;> linarith

/-- The literal `0.23753` is within `7×10⁻⁵` of the root. -/
theorem abs_meissnerGamma_sub_meissner2004_lt :
    |meissnerGamma - (immirzi_meissner_2004.value : ℝ)| < 0.00007 := by
  obtain ⟨h1, h2⟩ := meissnerGamma_mem_sharp_window
  simp only [immirzi_meissner_2004]
  rw [abs_lt]
  constructor <;> push_cast <;> linarith

/-- The published `ImmirziMeissner2004Test` bound `[0.235, 0.24]` contains the root. -/
theorem meissnerGamma_mem_meissner2004_bound :
    meissnerGamma ∈ TestablePrediction.theoreticalBound (alpha := ImmirziMeissner2004Test) := by
  obtain ⟨h1, h2⟩ := meissnerGamma_mem_sharp_window
  change meissnerGamma ∈ Set.Icc (235 / 1000 : ℝ) (24 / 100)
  constructor <;> linarith

/-- **The SpinNetworkTest literal's band contains the root.** `lqg_barbero_immirzi_parameter`
is `0.2375 ± 0.001`; its interval `[0.2365, 0.2385]` contains `γ_M`. -/
theorem meissnerGamma_mem_spinNetwork_interval :
    meissnerGamma ∈ lqg_barbero_immirzi_parameter.interval := by
  obtain ⟨h1, h2⟩ := meissnerGamma_mem_sharp_window
  unfold Measurement.interval
  simp only [lqg_barbero_immirzi_parameter]
  constructor <;> push_cast <;> linarith

/-! ## The spin-½ truncation is ABCK -/

/-- **ABCK as the first term.** Keeping only the `k = 1` (spin-½) term, the counting equation
`2·exp(−π γ √3) = 1` holds exactly at `γ_ABCK = ln 2/(π√3)` (`immirzi_val_abckGamma`, defined
in `ImmirziBarberoTest`). -/
theorem punctureTerm_zero_abck : punctureTerm immirzi_val_abckGamma 0 = 1 := by
  have hs : punctureArea 0 = Real.sqrt 3 := by
    unfold punctureArea
    norm_num
  have h3 : Real.sqrt 3 ≠ 0 := (Real.sqrt_pos.mpr (by norm_num)).ne'
  have hpi : Real.pi ≠ 0 := Real.pi_ne_zero
  have harg : Real.pi * immirzi_val_abckGamma * punctureArea 0 = Real.log 2 := by
    rw [hs]
    unfold immirzi_val_abckGamma
    field_simp
  unfold punctureTerm
  rw [harg, Real.exp_neg, Real.exp_log (by norm_num)]
  norm_num

theorem immirzi_val_abckGamma_pos : 0 < immirzi_val_abckGamma := by
  unfold immirzi_val_abckGamma
  exact div_pos (Real.log_pos (by norm_num)) (by positivity)

/-- At the ABCK value the full series exceeds `1`: the `k = 1` term is already `1` and the
higher-spin terms are positive. -/
theorem one_lt_meissnerSum_abck : 1 < meissnerSum immirzi_val_abckGamma := by
  have hs := sum_range_le_meissnerSum immirzi_val_abckGamma_pos 2
  simp only [Finset.sum_range_succ, Finset.sum_range_zero] at hs
  have h0 := punctureTerm_zero_abck
  have h1 := punctureTerm_pos immirzi_val_abckGamma 1
  linarith

/-- The ABCK value does not solve the full counting equation. -/
theorem not_hasSum_one_abck : ¬ HasSum (punctureTerm immirzi_val_abckGamma) 1 := by
  intro h
  have h1 : meissnerSum immirzi_val_abckGamma = 1 := h.tsum_eq
  linarith [one_lt_meissnerSum_abck]

/-- **Higher spins raise γ.** `γ_ABCK < γ_M`: since `f(γ_ABCK) > 1 = f(γ_M)` and `f` is strictly
decreasing, adding the punctures of spin `j ≥ 1` moves the root up from `ln 2/(π√3) ≈ 0.1274`. -/
theorem immirzi_val_abckGamma_lt_meissnerGamma : immirzi_val_abckGamma < meissnerGamma := by
  by_contra hlt
  have hle := not_lt.mp hlt
  have hM : meissnerGamma ∈ Set.Ioi (0 : ℝ) := pos_of_summable meissnerGamma_hasSum.summable
  have hA : immirzi_val_abckGamma ∈ Set.Ioi (0 : ℝ) := immirzi_val_abckGamma_pos
  have := meissnerSum_strictAntiOn.antitoneOn hM hA hle
  rw [meissnerSum_meissnerGamma] at this
  linarith [one_lt_meissnerSum_abck]

/-! ## Controls -/

/-- **Control: positivity is load-bearing for target 1.** On all of `ℝ` the counting function
is not strictly decreasing: for `γ ≤ 0` the series diverges and its `tsum` is Lean's default
`0`, so `f(−1) = 0 < f(0.237)`. -/
theorem not_strictAntiOn_univ : ¬ StrictAntiOn meissnerSum Set.univ := by
  intro h
  have h1 : meissnerSum (-1) = 0 :=
    tsum_eq_zero_of_not_summable (not_summable_punctureTerm_of_nonpos (by norm_num))
  have h2 := h (Set.mem_univ (-1)) (Set.mem_univ 0.237) (by norm_num)
  have h3 := one_lt_meissnerSum_0237
  linarith

/-- **Control: the target window is not loose on the left at four digits.** The root is not in
`(0.237, 0.2375]`: the lower half of the target window contains no solution. -/
theorem not_hasSum_one_of_le_02375 {γ : ℝ} (hγ : γ ≤ 0.2375) :
    ¬ HasSum (punctureTerm γ) 1 := fun h => by
  have := (hasSum_one_mem_sharp_window h).1
  linarith

/-! ## Inline checks -/

#check @meissnerSum_strictAntiOn
#check @meissnerSum_continuousOn
#check @one_lt_meissnerSum_0237
#check @meissnerSum_0238_lt_one
#check @hasSum_one_mem_window
#check @meissnerSum_eq_one_mem_window
#check @existsUnique_hasSum_one
#check @meissnerGamma_mem_sharp_window
#check @meissnerGamma_mem_meissner2004_interval
#check @punctureTerm_zero_abck

/-- At `γ = 1/5` the count overshoots: `f(1/5) > 1`. -/
example : 1 < meissnerSum (1 / 5) := by
  have := meissnerSum_strictAntiOn (show (1 / 5 : ℝ) ∈ Set.Ioi 0 by norm_num)
    (show (0.237 : ℝ) ∈ Set.Ioi 0 by norm_num) (by norm_num)
  linarith [one_lt_meissnerSum_0237]

/-- At `γ = 1/4` the count undershoots: `f(1/4) < 1`. -/
example : meissnerSum (1 / 4) < 1 := by
  have := meissnerSum_strictAntiOn (show (0.238 : ℝ) ∈ Set.Ioi 0 by norm_num)
    (show (1 / 4 : ℝ) ∈ Set.Ioi 0 by norm_num) (by norm_num)
  linarith [meissnerSum_0238_lt_one]

/-- The first term at `γ = 0.237` is about `0.5508`, more than half of the total. -/
example : (0.55 : ℝ) < punctureTerm 0.237 0 := by
  have : (0.5507552 : ℝ) ≤ punctureTerm 0.237 0 :=
    le_punctureTerm_of_bounds (h := 1.732051) (y := 1.289612) (m := 2)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
      (by norm_num [abs_le]) (by norm_num [taylorBaseLow, Finset.sum_range_succ, Nat.factorial])
      (by norm_num [taylorBaseLow, Finset.sum_range_succ, Nat.factorial])
  linarith

/-- The single-term certificates are tight: the `k = 1` term at `γ = 0.237` lies in
`[0.5507552, 0.55075633]`, a window `1.2×10⁻⁶` wide (true value `≈ 0.5507556`). -/
example : (0.5507552 : ℝ) ≤ punctureTerm 0.237 0 ∧ punctureTerm 0.237 0 ≤ 0.55075633 :=
  ⟨le_punctureTerm_of_bounds (h := 1.732051) (y := 1.289612) (m := 2)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
      (by norm_num [abs_le]) (by norm_num [taylorBaseLow, Finset.sum_range_succ, Nat.factorial])
      (by norm_num [taylorBaseLow, Finset.sum_range_succ, Nat.factorial]),
    punctureTerm_le_of_bounds (l := 1.73205) (y := 1.28961) (m := 2)
      (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
      (by norm_num [abs_le]) (by norm_num [taylorBaseHigh, Finset.sum_range_succ, Nat.factorial])⟩

/-- The four-digit truncation `0.2375` of the root is not itself a root. -/
example : ¬ HasSum (punctureTerm 0.2375) 1 := not_hasSum_one_of_le_02375 le_rfl

/-- The root is within `5×10⁻⁵` of the window's midpoint `0.23755`. The window does not
decide whether the root rounds to `0.2375` or `0.2376` at four digits. -/
example : |meissnerGamma - 0.23755| < 0.00005 := by
  obtain ⟨h1, h2⟩ := meissnerGamma_mem_sharp_window
  rw [abs_lt]
  constructor <;> linarith

assert_pure_kernel punctureArea_ge
assert_pure_kernel punctureArea_pos
assert_pure_kernel punctureTerm_pos
assert_pure_kernel punctureTerm_eq_spin_form
assert_pure_kernel punctureTerm_le_geometric
assert_pure_kernel exp_neg_pi_mul_lt_one
assert_pure_kernel summable_punctureTerm
assert_pure_kernel two_le_punctureTerm_of_nonpos
assert_pure_kernel not_summable_punctureTerm_of_nonpos
assert_pure_kernel pos_of_summable
assert_pure_kernel punctureTerm_strictAnti
assert_pure_kernel meissnerSum_strictAntiOn
assert_pure_kernel meissnerSum_eq_one_iff
assert_pure_kernel meissnerSum_continuousOn_Ici
assert_pure_kernel meissnerSum_continuousOn
assert_pure_kernel sum_range_le_meissnerSum
assert_pure_kernel meissnerSum_le_sum_range_add_tail
assert_pure_kernel exp_div_mem_taylor
assert_pure_kernel exp_eq_exp_div_pow
assert_pure_kernel taylorBaseLow_pow_le_exp
assert_pure_kernel exp_le_taylorBaseHigh_pow
assert_pure_kernel le_punctureTerm_of_bounds
assert_pure_kernel punctureTerm_le_of_bounds
assert_pure_kernel exp_neg_pi_mul_le_of
assert_pure_kernel one_lt_meissnerSum_0237
assert_pure_kernel meissnerSum_0238_lt_one
assert_pure_kernel one_lt_meissnerSum_02375
assert_pure_kernel meissnerSum_02376_lt_one
assert_pure_kernel mem_Ioo_of_hasSum_one
assert_pure_kernel hasSum_one_mem_window
assert_pure_kernel meissnerSum_eq_one_mem_window
assert_pure_kernel hasSum_one_mem_sharp_window
assert_pure_kernel exists_hasSum_one
assert_pure_kernel existsUnique_hasSum_one
assert_pure_kernel meissnerGamma_spec
assert_pure_kernel meissnerGamma_hasSum
assert_pure_kernel meissnerSum_meissnerGamma
assert_pure_kernel eq_meissnerGamma_of_hasSum
assert_pure_kernel meissnerGamma_mem_sharp_window
assert_pure_kernel meissnerGamma_mem_window
assert_pure_kernel meissnerGamma_mem_meissner2004_interval
assert_pure_kernel abs_meissnerGamma_sub_meissner2004_lt
assert_pure_kernel meissnerGamma_mem_meissner2004_bound
assert_pure_kernel meissnerGamma_mem_spinNetwork_interval
assert_pure_kernel punctureTerm_zero_abck
assert_pure_kernel immirzi_val_abckGamma_pos
assert_pure_kernel one_lt_meissnerSum_abck
assert_pure_kernel not_hasSum_one_abck
assert_pure_kernel immirzi_val_abckGamma_lt_meissnerGamma
assert_pure_kernel not_strictAntiOn_univ
assert_pure_kernel not_hasSum_one_of_le_02375

end PhysProof.MeissnerImmirzi
