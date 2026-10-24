/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: wilson_axis_two_point
label: Axis two-point plaquette covariance: decay in lattice separation, base-site invariance
phase: 4
difficulty: medium
blocks:
blockedBy: wilson_lattice_separation
desc: claude-wilson-axis-two-point-2026-10-16. The covariance of two plaquette observables W_(x,π) and W_(x+n·μ̂,π) on the periodic lattice, the second obtained from the first by n lattice steps along the axis μ. PROVED: the two link supports are at sup distance at least n − 2 (every link of a plaquette starts within one unit of its base site), so for 2k + 4 ≤ n and 2n ≤ L the supports are disjoint and SeparatedAt k; feeding this into the submitted separation bridge gives |cov| ≤ (12/5)·exp(−(log 2)·k) on β ∈ [0, 1/160] and |cov| ≤ (48·q/(1 − 20 q))·exp(−decayRate β·k) on 0 < β < 1/80, with k = ⌊(n − 4)/2⌋: the decay per unit of lattice separation n is at rate (log 2)/2, and the finite torus caps the exponent by 4k + 8 ≤ L. Base-site translation invariance (general d, every real β): the axis two-point covariance at base site x equals the one at base site 0, through the measure-preserving lattice translation of WilsonTorusSymmetry and Mathlib's covariance_map_equiv. At n = 0 the covariance is the variance (no positivity claimed). Controls: L = 8, n = 4 is a geometry/pipeline control only (its bound 12/5 exceeds 1); the first instance with a factor below 1 is L = 16, n = 8, k = 2 (bound 3/5); wrap-around at L = 8, n = 5 shows the hypothesis 2n ≤ L is load-bearing. NOT claimed: no lower bound on |cov|, no positivity of W or of its mean or variance for general L, no dependence 'on n only' (μ, π, β, N, L are fixed), no sharpness of the offset 2 or the exponent floor, no infinite-volume, continuum, area-law, string-tension or mass-gap statement; the constants are inherited from the engine, not improved.
ref: WilsonLatticeSeparation.lean; WilsonTorusSymmetry.lean; WilsonStrongCouplingDecay.lean; docs/M2-PERCOLATION-COMPARISON.md
---
# Axis two-point covariance of plaquette observables

Let `W_p := plaqObservable (plaqTuple p)` be the normalized real trace of the
plaquette holonomy of `p : TorusPlaq d L` (base site, plane). This file studies
the **axis two-point covariance**

  `cov (W_(x,π)) (W_(axisPlaq x π μ n)) (wilsonGibbs (torusPlaquettes d L) β)`,

where `axisPlaq x π μ n = (shiftBy x μ n, π)` is the plaquette `n` lattice
steps along the axis `μ` from `x`, in the same plane `π`. No new observable,
measure or action is defined.

**What is proved.**

* `cyclicDist_add_natCast`, `siteDistSup_shiftBy_eq` — on the cycle `ZMod L`
  the distance from `a` to `a + n` is exactly `n` when `2 n ≤ L`; hence the
  sup distance from `x` to `shiftBy x μ n` is exactly `n`.
* `siteDistSup_le_half` — the torus cap `2 · siteDistSup x y ≤ L`, stated as a
  theorem (the bridge only stated it in prose); `axis_exponent_cap` — with
  `2 k + 4 ≤ n` and `2 n ≤ L` the exponent satisfies `4 k + 8 ≤ L`.
* `siteDistSup_axisSupports_ge` — every link of `(x, π)` and every link of
  `axisPlaq x π μ n` are at sup distance at least `n − 2` (stated additively:
  `n ≤ siteDistSup e.1 f.1 + 2`), from `siteDistSup_plaqEdge_le` and the
  triangle inequality. Consequently `disjoint_axisSupports` (for `3 ≤ n`) and
  `separatedAt_axisSupports` (for `2 k + 4 ≤ n`), both derived, not assumed.
* `abs_axisTwoPoint_uniform` (`d = 4`, `0 ≤ β ≤ 1/160`, `2 k + 4 ≤ n`,
  `2 n ≤ L`): `|cov| ≤ (12/5) · exp (−(log 2) · k)`;
  `abs_axisTwoPoint_exponential` (`0 < β < 1/80`): the same with the engine's
  prefactor `48 q / (1 − 20 q)`, `q = activationBound (2 β)`, and rate
  `decayRate β`. Both are `abs_covariance_four_*_of_siteDist` of the bridge
  with `K = 4`, `MF = MG = 1`.
* `abs_axisTwoPoint_uniform_floor` — the exponent the bridge yields is the
  natural-number floor `k = (n − 4) / 2` (factor `2^{−⌊(n − 4)/2⌋}`, agreeing
  with `2^{−(n − 4)/2}` only for even `n`); `abs_axisTwoPoint_uniform_real` —
  since `⌊(n − 4)/2⌋ ≥ (n − 5)/2`, this is `|cov| ≤ (12/5) · exp (−((log 2)/2)
  · (n − 5))`, i.e. a factor `2^{−(n − 5)/2}`: **the decay per unit of lattice
  separation `n` is at rate `(log 2)/2`**. The bridge's `log 2` is per
  unit of its own graph cutoff, not per unit of `n`.
* `covariance_spatialConfig`, `axisTwoPoint_translate` (general `d`, every
  real `β`): the axis two-point covariance at base site `x` equals the one at
  base site `0`. This is **base-site independence only**: `μ`, `π`, `n`, `β`,
  `N`, `L` are fixed. It uses the measure-preserving lattice translation
  `measurePreserving_spatialConfig_wilsonGibbs` and Mathlib's
  `covariance_map_equiv`; nothing is assumed about the measure.
* `axisTwoPoint_zero_eq_variance` — at `n = 0` the covariance is the variance
  of `W_(x,π)` (`covariance_self`). No positivity of that variance is claimed
  for general `L`.
* Controls. `L = 8`, `n = 4`: sup distance exactly `4`, disjoint supports and
  `SeparatedAt … 0` through the general theorems (not by a decision over
  `Edge 4 8`); the only admissible exponent is `k = 0` (`axis_cap_8`), so the
  resulting bound `12/5 · exp 0 = 12/5` exceeds `1` and asserts nothing about
  decay — this instance is a **geometry/pipeline control**, nothing more.
  `L = 8`, `n = 5`: wrap-around makes the sup distance `3`, not `5`, so the
  hypothesis `2 n ≤ L` is load-bearing. `L = 16`, `n = 8`, `k = 2`: the first
  instance whose factor is below `1`, `|cov| ≤ 3/5` at `β = 1/160`.

**What is not proved.** No lower bound on `|cov|` and no nonvanishing of any
covariance; no positivity of `W`, of its expectation or of its variance for
general `L` (only `L = 4` witnesses exist in-house); no statement that the
covariance depends on `n` only (plane and axis permutation symmetry exists
in-house, `exists_affinePlaquette_eq`, but is not used here); no sharpness of
the support offset `2` or of the exponent floor `⌊(n − 4)/2⌋`; no upper bound
on the plaquette-graph distance; no infinite-volume limit, continuum limit,
area law, string tension or mass gap; nothing new about the Wilson measure.
The constants `12/5`, `log 2`, `decayRate β` are inherited from
`WilsonStrongCouplingDecay` through the bridge, not improved. At `d ∈ {0, 1}`
there are no planes and the general-`d` statements are vacuous; the decay
statements are four-dimensional. At `N = 0` the observable is identically
`0` and every bound is trivial; no nonconstancy of `W` is asserted. At
`n ∈ {0, 1, 2, 3}` the separation hypothesis `2 k + 4 ≤ n` is unsatisfiable
and no bound is claimed. At `L = 1` the bridge hypothesis is unsatisfiable
(`siteDistSup_eq_zero_of_L_one`); no `[Fact]` hides this.
-/

import PhysProof.Physics.QFT.Constructive.WilsonLatticeSeparation
import PhysProof.Physics.QFT.Constructive.WilsonTorusSymmetry
import Mathlib.Probability.Moments.Covariance
import Mathlib.Probability.Moments.Variance
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
noncomputable section

namespace PhysProof.WilsonAxisTwoPoint

open MeasureTheory ProbabilityTheory WilsonConfiguration WilsonGibbs
open LatticeRectangle WilsonPlaquetteGraph WilsonActivatedConnectivity
open WilsonActivatedConnectionBound WilsonStrongCouplingDecay WilsonLatticeSeparation
open WilsonTorusSymmetry WilsonTorusGauge

/-! ## The axis-translated plaquette -/

/-- **The plaquette `n` lattice steps along the axis `μ` from `x`, in the same
plane `π`**: `(shiftBy x μ n, π)`. Reducible, so every lemma about
`(shiftBy x μ n, π)` applies to it directly. -/
abbrev axisPlaq {d L : ℕ} (x : Site d L) (π : DirPair d) (μ : Fin d) (n : ℕ) :
    TorusPlaq d L :=
  (shiftBy x μ n, π)

/-- Zero steps along the axis is the original plaquette. -/
theorem axisPlaq_zero {d L : ℕ} (x : Site d L) (π : DirPair d) (μ : Fin d) :
    axisPlaq x π μ 0 = (x, π) := by
  simp only [axisPlaq, shiftBy_zero]

/-! ## Axis displacement in the sup distance -/

/-- **On the cycle `ZMod L`, `n` forward steps are at cyclic distance exactly
`n`** when `2 n ≤ L`: the forward residue of `(a + n) - a` is `n < L`, and
`n ≤ L - n`. -/
theorem cyclicDist_add_natCast {L : ℕ} [NeZero L] (a : ZMod L) (n : ℕ) (h : 2 * n ≤ L) :
    cyclicDist a (a + (n : ZMod L)) = n := by
  have hL := NeZero.pos L
  have hlt : n < L := by omega
  rw [cyclicDist_eq_min_sub]
  have h1 : a + (n : ZMod L) - a = (n : ZMod L) := by ring
  rw [h1, ZMod.val_natCast, Nat.mod_eq_of_lt hlt]
  omega

/-- **`n` lattice steps along one axis are at sup distance exactly `n`** when
`2 n ≤ L`: the moved coordinate contributes `n` (`cyclicDist_add_natCast`)
and every other coordinate contributes `0`. -/
theorem siteDistSup_shiftBy_eq {d L : ℕ} [NeZero L] (x : Site d L) (μ : Fin d) (n : ℕ)
    (h : 2 * n ≤ L) : siteDistSup x (shiftBy x μ n) = n := by
  have hμ : shiftBy x μ n μ = x μ + (n : ZMod L) := by
    simp only [shiftBy, Function.update_self]
  apply le_antisymm
  · apply siteDistSup_le
    intro i
    by_cases hi : i = μ
    · subst hi
      rw [hμ]
      exact (cyclicDist_add_natCast _ _ h).le
    · simp only [shiftBy, Function.update_of_ne hi, cyclicDist_self]
      exact Nat.zero_le _
  · have := cyclicDist_le_siteDistSup x (shiftBy x μ n) μ
    rw [hμ, cyclicDist_add_natCast _ _ h] at this
    exact this

/-- **The torus cap**: `2 · siteDistSup x y ≤ L`, coordinatewise from
`cyclicDist_le_half`. The bridge stated this in prose; here it is a theorem. -/
theorem siteDistSup_le_half {d L : ℕ} [NeZero L] (x y : Site d L) :
    2 * siteDistSup x y ≤ L := by
  have h : siteDistSup x y ≤ L / 2 := siteDistSup_le fun i => by
    have := cyclicDist_le_half (x i) (y i)
    omega
  omega

/-- **The exponent is capped by the volume**: with `2 k + 4 ≤ n` and `2 n ≤ L`
the exponent `k` of the decay theorems below satisfies `4 k + 8 ≤ L`. At
`L = 8` only `k = 0` is admissible; at `L = 16`, `k ≤ 2`. -/
theorem axis_exponent_cap {n k L : ℕ} (hk : 2 * k + 4 ≤ n) (hL : 2 * n ≤ L) :
    4 * k + 8 ≤ L := by
  omega

/-! ## Support separation of the axis pair -/

/-- **The two link supports are at sup distance at least `n − 2`** (stated
additively, `n ≤ siteDistSup e.1 f.1 + 2`): the base sites are at distance
exactly `n` (`siteDistSup_shiftBy_eq`) and each link starts within `1` of
its base site (`siteDistSup_plaqEdge_le`); two triangle inequalities. The
offset `2` is one unit per side; it is not claimed to be sharp. -/
theorem siteDistSup_axisSupports_ge {d L : ℕ} [NeZero L] (x : Site d L) (π : DirPair d)
    (μ : Fin d) (n : ℕ) (hL : 2 * n ≤ L) :
    ∀ e ∈ plaqEdges (x, π), ∀ f ∈ plaqEdges (axisPlaq x π μ n),
      n ≤ siteDistSup e.1 f.1 + 2 := by
  intro e he f hf
  have he' : siteDistSup e.1 x ≤ 1 := siteDistSup_plaqEdge_le he
  have hf' : siteDistSup f.1 (shiftBy x μ n) ≤ 1 := siteDistSup_plaqEdge_le hf
  have h1 := siteDistSup_triangle x e.1 (shiftBy x μ n)
  have h2 := siteDistSup_triangle e.1 f.1 (shiftBy x μ n)
  rw [siteDistSup_comm x e.1] at h1
  have h3 := siteDistSup_shiftBy_eq x μ n hL
  omega

/-- **Disjoint supports for `3 ≤ n`**, derived from the distance bound (a
shared link would be at sup distance `0` from itself). -/
theorem disjoint_axisSupports {d L : ℕ} [NeZero L] (x : Site d L) (π : DirPair d) (μ : Fin d)
    {n : ℕ} (hn : 3 ≤ n) (hL : 2 * n ≤ L) :
    Disjoint (plaqEdges (x, π)) (plaqEdges (axisPlaq x π μ n)) :=
  Finset.disjoint_left.mpr fun e he hf => by
    have := siteDistSup_axisSupports_ge x π μ n hL e he e hf
    rw [siteDistSup_self] at this
    omega

/-- **The bridge cutoff**: for `2 k + 4 ≤ n` and `2 n ≤ L` the two supports are
`SeparatedAt … k` in the plaquette graph, through `separatedAt_of_siteDist`
(whose hypothesis `2 k + 2 ≤ siteDistSup` follows from `n ≤ siteDistSup + 2`). -/
theorem separatedAt_axisSupports {d L : ℕ} [NeZero L] (x : Site d L) (π : DirPair d)
    (μ : Fin d) {n k : ℕ} (hk : 2 * k + 4 ≤ n) (hL : 2 * n ≤ L) :
    SeparatedAt (plaqEdges (x, π)) (plaqEdges (axisPlaq x π μ n)) k :=
  separatedAt_of_siteDist _ _ k fun e he f hf => by
    have := siteDistSup_axisSupports_ge x π μ n hL e he f hf
    omega

/-! ## Decay of the axis two-point covariance (`d = 4`) -/

/-- **Axis two-point covariance, uniform constants on `0 ≤ β ≤ 1/160`**
(`d = 4`, `2 k + 4 ≤ n`, `2 n ≤ L`):
`|cov (W_(x,π)) (W_(x + n μ̂, π))| ≤ (12/5) · exp (−(log 2) · k)`.
This is `abs_covariance_four_uniform_of_siteDist` with `K = 4`
(`card_plaqEdges_le`), `MF = MG = 1` (`abs_plaqObservable_le_one_general`) and
the separation `siteDistSup_axisSupports_ge`; the prefactor `12/5 = 1·1·(3·4/5)`
and the rate are the engine's. Since `k = ⌊(n − 4)/2⌋` at best, the decay per
unit of `n` is at rate `(log 2)/2`, not `log 2`
(`abs_axisTwoPoint_uniform_real`). No lower bound is claimed, and the bound
exceeds `1` (hence says nothing) for `k = 0`. -/
theorem abs_axisTwoPoint_uniform {N L : ℕ} [NeZero L] (x : Site 4 L) (π : DirPair 4)
    (μ : Fin 4) {n k : ℕ} (hk : 2 * k + 4 ≤ n) (hL : 2 * n ≤ L)
    {β : ℝ} (hβ : 0 ≤ β) (hβsmall : β ≤ 1 / 160) :
    |covariance (plaqObservable (N := N) (plaqTuple (x, π)))
      (plaqObservable (plaqTuple (axisPlaq x π μ n)))
      (wilsonGibbs (torusPlaquettes 4 L) β)| ≤
      (12 / 5 : ℝ) * Real.exp (-Real.log 2 * (k : ℝ)) := by
  have h := abs_covariance_four_uniform_of_siteDist (N := N)
    (plaqEdges (x, π)) (plaqEdges (axisPlaq x π μ n))
    (disjoint_axisSupports x π μ (by omega) hL) k
    (fun e he f hf => by
      have := siteDistSup_axisSupports_ge x π μ n hL e he f hf
      omega)
    (K := 4) (card_plaqEdges_le _) hβ hβsmall
    (continuous_plaqObservable _).measurable (continuous_plaqObservable _).measurable
    (plaqObservable_dependsOn _) (plaqObservable_dependsOn _)
    (by norm_num : (0 : ℝ) ≤ 1) (by norm_num : (0 : ℝ) ≤ 1)
    (abs_plaqObservable_le_one_general _) (abs_plaqObservable_le_one_general _)
  refine h.trans (le_of_eq ?_)
  push_cast
  ring

/-- **Axis two-point covariance with the explicit positive rate** (`d = 4`,
`0 < β < 1/80`, `2 k + 4 ≤ n`, `2 n ≤ L`):
`|cov| ≤ (12 · 4 · q / (1 − 20 q)) · exp (−decayRate β · k)` with
`q = activationBound (2 β)`. This is `abs_covariance_four_exponential_of_siteDist`
with the same `K = 4`, `MF = MG = 1` data; prefactor and rate are the engine's. -/
theorem abs_axisTwoPoint_exponential {N L : ℕ} [NeZero L] (x : Site 4 L) (π : DirPair 4)
    (μ : Fin 4) {n k : ℕ} (hk : 2 * k + 4 ≤ n) (hL : 2 * n ≤ L)
    {β : ℝ} (hβ : 0 < β) (hβsmall : β < 1 / 80) :
    |covariance (plaqObservable (N := N) (plaqTuple (x, π)))
      (plaqObservable (plaqTuple (axisPlaq x π μ n)))
      (wilsonGibbs (torusPlaquettes 4 L) β)| ≤
      (12 * 4 * activationBound (2 * β) / (1 - 20 * activationBound (2 * β))) *
        Real.exp (-decayRate β * (k : ℝ)) := by
  have h := abs_covariance_four_exponential_of_siteDist (N := N)
    (plaqEdges (x, π)) (plaqEdges (axisPlaq x π μ n))
    (disjoint_axisSupports x π μ (by omega) hL) k
    (fun e he f hf => by
      have := siteDistSup_axisSupports_ge x π μ n hL e he f hf
      omega)
    (K := 4) (card_plaqEdges_le _) hβ hβsmall
    (continuous_plaqObservable _).measurable (continuous_plaqObservable _).measurable
    (plaqObservable_dependsOn _) (plaqObservable_dependsOn _)
    (by norm_num : (0 : ℝ) ≤ 1) (by norm_num : (0 : ℝ) ≤ 1)
    (abs_plaqObservable_le_one_general _) (abs_plaqObservable_le_one_general _)
  refine h.trans (le_of_eq ?_)
  push_cast
  ring

/-- **The exponent the bridge yields is the floor `k = (n − 4) / 2`**
(natural-number division), for `4 ≤ n` and `2 n ≤ L`. -/
theorem abs_axisTwoPoint_uniform_floor {N L : ℕ} [NeZero L] (x : Site 4 L) (π : DirPair 4)
    (μ : Fin 4) {n : ℕ} (hn : 4 ≤ n) (hL : 2 * n ≤ L)
    {β : ℝ} (hβ : 0 ≤ β) (hβsmall : β ≤ 1 / 160) :
    |covariance (plaqObservable (N := N) (plaqTuple (x, π)))
      (plaqObservable (plaqTuple (axisPlaq x π μ n)))
      (wilsonGibbs (torusPlaquettes 4 L) β)| ≤
      (12 / 5 : ℝ) * Real.exp (-Real.log 2 * (((n - 4) / 2 : ℕ) : ℝ)) :=
  abs_axisTwoPoint_uniform x π μ (k := (n - 4) / 2) (by omega) hL hβ hβsmall

/-- **Real-exponent form: decay at rate `(log 2)/2` per unit of lattice
separation.** Since `⌊(n − 4)/2⌋ ≥ (n − 5)/2` (proved here, not quoted),
`|cov| ≤ (12/5) · exp (−((log 2)/2) · (n − 5))` for `4 ≤ n`, `2 n ≤ L`,
`0 ≤ β ≤ 1/160`. The rate `(log 2)/2` per unit of `n` is what the bridge's
`log 2` per unit of graph cutoff becomes on the axis; it is not claimed sharp. -/
theorem abs_axisTwoPoint_uniform_real {N L : ℕ} [NeZero L] (x : Site 4 L) (π : DirPair 4)
    (μ : Fin 4) {n : ℕ} (hn : 4 ≤ n) (hL : 2 * n ≤ L)
    {β : ℝ} (hβ : 0 ≤ β) (hβsmall : β ≤ 1 / 160) :
    |covariance (plaqObservable (N := N) (plaqTuple (x, π)))
      (plaqObservable (plaqTuple (axisPlaq x π μ n)))
      (wilsonGibbs (torusPlaquettes 4 L) β)| ≤
      (12 / 5 : ℝ) * Real.exp (-(Real.log 2 / 2) * ((n : ℝ) - 5)) := by
  refine (abs_axisTwoPoint_uniform_floor x π μ hn hL hβ hβsmall).trans ?_
  apply mul_le_mul_of_nonneg_left _ (by norm_num)
  apply Real.exp_le_exp.mpr
  have hk : (n : ℝ) ≤ 2 * (((n - 4) / 2 : ℕ) : ℝ) + 5 := by
    have : n ≤ 2 * ((n - 4) / 2) + 5 := by omega
    exact_mod_cast this
  have h2 : Real.log 2 * ((n : ℝ) - 5) ≤ Real.log 2 * (2 * (((n - 4) / 2 : ℕ) : ℝ)) :=
    mul_le_mul_of_nonneg_left (by linarith) log_two_pos.le
  linarith

/-! ## Base-site translation invariance (general `d`) -/

/-- The identity permutation sorts every plane to itself. -/
theorem mapDirPair_refl {d : ℕ} (π : DirPair d) : mapDirPair (Equiv.refl (Fin d)) π = π := by
  apply Subtype.ext
  simp [mapDirPair, π.property]

/-- A pure translation (identity permutation) moves the base site and keeps the plane. -/
theorem affinePlaquette_refl {d L : ℕ} (t : Site d L) (p : TorusPlaq d L) :
    affinePlaquette (Equiv.refl _) t p = (affineSite (Equiv.refl _) t p.1, p.2) :=
  Prod.ext rfl (mapDirPair_refl _)

/-- A pure translation by `t` sends the origin to `t`. -/
theorem affineSite_refl_zero {d L : ℕ} (t : Site d L) :
    affineSite (Equiv.refl _) t 0 = t := by
  funext j
  simp [affineSite]

/-- A pure translation by `t` sends `n` axis steps from the origin to `n` axis
steps from `t`. -/
theorem affineSite_refl_shiftBy_zero {d L : ℕ} (t : Site d L) (μ : Fin d) (n : ℕ) :
    affineSite (Equiv.refl _) t (shiftBy 0 μ n) = shiftBy t μ n := by
  funext j
  by_cases hj : j = μ
  · subst hj
    simp [affineSite, shiftBy, add_comm]
  · simp [affineSite, shiftBy, Function.update_of_ne hj]

/-- **Covariance is invariant under the spatial symmetry of the Wilson law**
(general `d`, every real `β`): pulling both observables back through
`spatialConfig σ t` does not change their covariance. Mathlib's
`covariance_map_equiv` plus the in-house measure preservation
`measurePreserving_spatialConfig_wilsonGibbs`. -/
theorem covariance_spatialConfig {N d L : ℕ} [NeZero L] (σ : Equiv.Perm (Fin d)) (t : Site d L)
    (β : ℝ) (F G : ConfigSpace N (Edge d L) → ℝ) :
    covariance (F ∘ spatialConfig σ t) (G ∘ spatialConfig σ t)
      (wilsonGibbs (torusPlaquettes d L) β) =
    covariance F G (wilsonGibbs (torusPlaquettes d L) β) := by
  have h := covariance_map_equiv (μ := wilsonGibbs (torusPlaquettes d L) β) F G
    (spatialConfigEquiv (N := N) σ t)
  have hm : (wilsonGibbs (torusPlaquettes d L) β).map (spatialConfigEquiv (N := N) σ t) =
      wilsonGibbs (torusPlaquettes d L) β :=
    (measurePreserving_spatialConfig_wilsonGibbs σ t β).map_eq
  rw [hm] at h
  exact h.symm

/-- **Base-site translation invariance of the axis two-point covariance**
(general `d`, every real `β`, every `N`, `L`): the covariance of
`W_(x,π)` with `W_(x + n μ̂, π)` equals that of `W_(0,π)` with `W_(n μ̂, π)`.
Only the base site is moved; `μ`, `π`, `n`, `β`, `N`, `L` are fixed. The
covariance may still depend on all of these; no "depends on `n` only" is
claimed. -/
theorem axisTwoPoint_translate {N d L : ℕ} [NeZero L] (x : Site d L) (π : DirPair d)
    (μ : Fin d) (n : ℕ) (β : ℝ) :
    covariance (plaqObservable (N := N) (plaqTuple (x, π)))
      (plaqObservable (plaqTuple (axisPlaq x π μ n))) (wilsonGibbs (torusPlaquettes d L) β) =
    covariance (plaqObservable (N := N) (plaqTuple ((0 : Site d L), π)))
      (plaqObservable (plaqTuple (axisPlaq 0 π μ n))) (wilsonGibbs (torusPlaquettes d L) β) := by
  have hleft :
      (plaqObservable (N := N) (plaqTuple ((0 : Site d L), π)) ∘
        spatialConfig (Equiv.refl _) x) = plaqObservable (plaqTuple (x, π)) := by
    funext U
    simp only [Function.comp_apply, plaqObservable_spatialConfig, affinePlaquette_refl,
      affineSite_refl_zero]
  have hright :
      (plaqObservable (N := N) (plaqTuple (axisPlaq 0 π μ n)) ∘
        spatialConfig (Equiv.refl _) x) = plaqObservable (plaqTuple (axisPlaq x π μ n)) := by
    funext U
    simp only [Function.comp_apply, plaqObservable_spatialConfig, affinePlaquette_refl, axisPlaq,
      affineSite_refl_shiftBy_zero]
  have h := covariance_spatialConfig (Equiv.refl _) x β
    (plaqObservable (N := N) (plaqTuple ((0 : Site d L), π)))
    (plaqObservable (plaqTuple (axisPlaq 0 π μ n)))
  rw [hleft, hright] at h
  exact h

/-! ## The degenerate separation `n = 0` -/

/-- **At `n = 0` the axis two-point covariance is the variance of `W_(x,π)`**
(`covariance_self`). No positivity of this variance is claimed for general
`L`; the separation hypothesis of the decay theorems is unsatisfiable at
`n ≤ 3` (see the controls below). -/
theorem axisTwoPoint_zero_eq_variance {N d L : ℕ} [NeZero L] (x : Site d L) (π : DirPair d)
    (μ : Fin d) (β : ℝ) :
    covariance (plaqObservable (N := N) (plaqTuple (x, π)))
      (plaqObservable (plaqTuple (axisPlaq x π μ 0))) (wilsonGibbs (torusPlaquettes d L) β) =
    variance (plaqObservable (N := N) (plaqTuple (x, π)))
      (wilsonGibbs (torusPlaquettes d L) β) := by
  rw [axisPlaq_zero]
  exact covariance_self (continuous_plaqObservable _).measurable.aemeasurable

/-- The separation hypothesis `2 k + 4 ≤ n` has no solution at `n = 0`. -/
example : ¬ ∃ k : ℕ, 2 * k + 4 ≤ 0 := fun ⟨_, hk⟩ => by omega

/-- Nor at `n = 3`: the decay theorems claim nothing for `n ∈ {0, 1, 2, 3}`. -/
example : ¬ ∃ k : ℕ, 2 * k + 4 ≤ 3 := fun ⟨_, hk⟩ => by omega

/-- The hypotheses of the decay theorems are jointly satisfiable: `L = 8`,
`n = 4`, `k = 0` and `L = 16`, `n = 8`, `k = 2`. -/
example : (2 * 0 + 4 ≤ 4 ∧ 2 * 4 ≤ 8) ∧ (2 * 2 + 4 ≤ 8 ∧ 2 * 8 ≤ 16) := by norm_num

/-! ## Controls at `d = 4`, `L = 8` and `L = 16` -/

/-- **Sup distance exactly `4`** from the origin to `4 ê₀` on the side-eight
four-torus, through `siteDistSup_shiftBy_eq`. -/
theorem siteDistSup_origin_four_8 : siteDistSup (0 : Site 4 8) (shiftBy 0 0 4) = 4 :=
  siteDistSup_shiftBy_eq _ _ _ (by norm_num)

/-- The axis-shifted origin agrees with the bridge's explicit control site
`fourSite8 = ![4, 0, 0, 0]`. -/
example : shiftBy (0 : Site 4 8) 0 4 = fourSite8 := by decide

/-- **Pipeline control, `L = 8`, `n = 4`: disjoint supports** through the
general theorem, not by a decision over `Edge 4 8`. -/
theorem disjoint_axisSupports_8_4 (π : DirPair 4) :
    Disjoint (plaqEdges ((0 : Site 4 8), π)) (plaqEdges (axisPlaq 0 π 0 4)) :=
  disjoint_axisSupports _ _ _ (by norm_num) (by norm_num)

/-- **Pipeline control, `L = 8`, `n = 4`: `SeparatedAt … 0`** through the
general theorem. The exponent `0` is the only one the torus admits here. -/
theorem separatedAt_axisSupports_8_4_zero (π : DirPair 4) :
    SeparatedAt (plaqEdges ((0 : Site 4 8), π)) (plaqEdges (axisPlaq 0 π 0 4)) 0 :=
  separatedAt_axisSupports _ _ _ (by norm_num) (by norm_num)

/-- **At `L = 8`, `n = 4` only `k = 0` is admissible**: the resulting bound
`12/5 · exp 0 = 12/5` exceeds `1` and asserts nothing about decay. -/
theorem axis_cap_8 : ∀ k : ℕ, 2 * k + 4 ≤ 4 → k = 0 := by
  intro k hk
  omega

/-- **Pipeline control, `L = 8`, `n = 4`, `β = 1/160`**: the decay theorem
applies and yields `|cov| ≤ 12/5 · exp 0`. This is **numerically vacuous**
(the factor is `1`, and `12/5 > 1`; the a priori bound `|cov| ≤ 1` is not
proved here); it checks only that the hypotheses are met and the pipeline
composes. It is not an observation of decay. -/
theorem abs_axisTwoPoint_8_4_control (N : ℕ) (π : DirPair 4) :
    |covariance (plaqObservable (N := N) (plaqTuple ((0 : Site 4 8), π)))
      (plaqObservable (plaqTuple (axisPlaq 0 π 0 4)))
      (wilsonGibbs (torusPlaquettes 4 8) (1 / 160))| ≤
      (12 / 5 : ℝ) * Real.exp (-Real.log 2 * ((0 : ℕ) : ℝ)) :=
  abs_axisTwoPoint_uniform _ _ _ (k := 0) (by norm_num) (by norm_num) (by norm_num) le_rfl

/-- The `L = 8` control bound evaluated: `12/5`, which exceeds `1`. -/
theorem abs_axisTwoPoint_8_4_le_twelve_fifths (N : ℕ) (π : DirPair 4) :
    |covariance (plaqObservable (N := N) (plaqTuple ((0 : Site 4 8), π)))
      (plaqObservable (plaqTuple (axisPlaq 0 π 0 4)))
      (wilsonGibbs (torusPlaquettes 4 8) (1 / 160))| ≤ 12 / 5 := by
  have h := abs_axisTwoPoint_8_4_control N π
  simpa using h

/-- The `L = 8` control bound is not below `1`: `12/5 > 1`. -/
example : (1 : ℝ) < 12 / 5 := by norm_num

/-- **Wrap-around, `L = 8`, `n = 5`**: the sup distance from the origin to
`5 ê₀` is `3 = 8 − 5`, not `5`. The hypothesis `2 n ≤ L` of
`siteDistSup_shiftBy_eq` is load-bearing: at `n = 5` the decay theorems are
not applicable, and should not be. -/
theorem siteDistSup_wrap_8_5 : siteDistSup (0 : Site 4 8) (shiftBy 0 0 5) = 3 := by
  apply le_antisymm
  · apply siteDistSup_le
    intro i
    fin_cases i <;> decide
  · have h := cyclicDist_le_siteDistSup (0 : Site 4 8) (shiftBy 0 0 5) 0
    have h3 : cyclicDist ((0 : Site 4 8) 0) (shiftBy (0 : Site 4 8) 0 5 0) = 3 := by decide
    rw [h3] at h
    exact h

/-- **First non-vacuous instance: `L = 16`, `n = 8`, `k = 2`, `β = 1/160`**:
`|cov (W_(0,π)) (W_(8 ê₀, π))| ≤ 12/5 · (1/2)^2 = 3/5 < 1`. -/
theorem abs_axisTwoPoint_16_8_le_three_fifths (N : ℕ) (π : DirPair 4) :
    |covariance (plaqObservable (N := N) (plaqTuple ((0 : Site 4 16), π)))
      (plaqObservable (plaqTuple (axisPlaq 0 π 0 8)))
      (wilsonGibbs (torusPlaquettes 4 16) (1 / 160))| ≤ 3 / 5 := by
  have h := abs_axisTwoPoint_uniform (N := N) (0 : Site 4 16) π 0 (n := 8) (k := 2)
    (by norm_num) (by norm_num) (by norm_num) le_rfl
  refine h.trans (le_of_eq ?_)
  rw [← half_pow_eq_exp]
  norm_num

/-- The `L = 16` factor is below `1`: `3/5 < 1`. -/
example : (3 / 5 : ℝ) < 1 := by norm_num

/-! ## Pins -/

#check @axisPlaq
#check @cyclicDist_add_natCast
#check @siteDistSup_shiftBy_eq
#check @siteDistSup_le_half
#check @axis_exponent_cap
#check @siteDistSup_axisSupports_ge
#check @disjoint_axisSupports
#check @separatedAt_axisSupports
#check @abs_axisTwoPoint_uniform
#check @abs_axisTwoPoint_exponential
#check @abs_axisTwoPoint_uniform_floor
#check @abs_axisTwoPoint_uniform_real
#check @covariance_spatialConfig
#check @axisTwoPoint_translate
#check @axisTwoPoint_zero_eq_variance
#check @abs_axisTwoPoint_16_8_le_three_fifths

assert_no_sorry axisPlaq_zero
assert_no_sorry cyclicDist_add_natCast
assert_no_sorry siteDistSup_shiftBy_eq
assert_no_sorry siteDistSup_le_half
assert_no_sorry axis_exponent_cap
assert_no_sorry siteDistSup_axisSupports_ge
assert_no_sorry disjoint_axisSupports
assert_no_sorry separatedAt_axisSupports
assert_no_sorry abs_axisTwoPoint_uniform
assert_no_sorry abs_axisTwoPoint_exponential
assert_no_sorry abs_axisTwoPoint_uniform_floor
assert_no_sorry abs_axisTwoPoint_uniform_real
assert_no_sorry mapDirPair_refl
assert_no_sorry affinePlaquette_refl
assert_no_sorry affineSite_refl_zero
assert_no_sorry affineSite_refl_shiftBy_zero
assert_no_sorry covariance_spatialConfig
assert_no_sorry axisTwoPoint_translate
assert_no_sorry axisTwoPoint_zero_eq_variance
assert_no_sorry siteDistSup_origin_four_8
assert_no_sorry disjoint_axisSupports_8_4
assert_no_sorry separatedAt_axisSupports_8_4_zero
assert_no_sorry axis_cap_8
assert_no_sorry abs_axisTwoPoint_8_4_control
assert_no_sorry abs_axisTwoPoint_8_4_le_twelve_fifths
assert_no_sorry siteDistSup_wrap_8_5
assert_no_sorry abs_axisTwoPoint_16_8_le_three_fifths

assert_pure_kernel axisPlaq_zero
assert_pure_kernel cyclicDist_add_natCast
assert_pure_kernel siteDistSup_shiftBy_eq
assert_pure_kernel siteDistSup_le_half
assert_pure_kernel axis_exponent_cap
assert_pure_kernel siteDistSup_axisSupports_ge
assert_pure_kernel disjoint_axisSupports
assert_pure_kernel separatedAt_axisSupports
assert_pure_kernel abs_axisTwoPoint_uniform
assert_pure_kernel abs_axisTwoPoint_exponential
assert_pure_kernel abs_axisTwoPoint_uniform_floor
assert_pure_kernel abs_axisTwoPoint_uniform_real
assert_pure_kernel mapDirPair_refl
assert_pure_kernel affinePlaquette_refl
assert_pure_kernel affineSite_refl_zero
assert_pure_kernel affineSite_refl_shiftBy_zero
assert_pure_kernel covariance_spatialConfig
assert_pure_kernel axisTwoPoint_translate
assert_pure_kernel axisTwoPoint_zero_eq_variance
assert_pure_kernel siteDistSup_origin_four_8
assert_pure_kernel disjoint_axisSupports_8_4
assert_pure_kernel separatedAt_axisSupports_8_4_zero
assert_pure_kernel axis_cap_8
assert_pure_kernel abs_axisTwoPoint_8_4_control
assert_pure_kernel abs_axisTwoPoint_8_4_le_twelve_fifths
assert_pure_kernel siteDistSup_wrap_8_5
assert_pure_kernel abs_axisTwoPoint_16_8_le_three_fifths

#print axioms cyclicDist_add_natCast
#print axioms siteDistSup_shiftBy_eq
#print axioms siteDistSup_le_half
#print axioms siteDistSup_axisSupports_ge
#print axioms disjoint_axisSupports
#print axioms separatedAt_axisSupports
#print axioms abs_axisTwoPoint_uniform
#print axioms abs_axisTwoPoint_exponential
#print axioms abs_axisTwoPoint_uniform_floor
#print axioms abs_axisTwoPoint_uniform_real
#print axioms covariance_spatialConfig
#print axioms axisTwoPoint_translate
#print axioms axisTwoPoint_zero_eq_variance
#print axioms siteDistSup_wrap_8_5
#print axioms abs_axisTwoPoint_16_8_le_three_fifths

end PhysProof.WilsonAxisTwoPoint
