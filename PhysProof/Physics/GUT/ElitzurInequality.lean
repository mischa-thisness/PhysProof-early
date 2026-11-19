/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Physics.QFT.Constructive.LatticeRectangle
import Mathlib.Analysis.Complex.Exponential
import Mathlib.Algebra.Group.Action.Basic
import Mathlib.Algebra.GroupWithZero.Units.Fintype
import Mathlib.Logic.Equiv.Fin.Basic
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

/-!
# Elitzur's inequality: a source-dependent bound on gauge-variant expectations

Short version: in a finite Gibbs system whose action is invariant under a finite family of
bijections, add a symmetry-breaking source `J · S_src`. Then the expectation of any observable
whose orbit sum vanishes is bounded by `(exp (|J| B) - 1) · sup |O|`, where `B` bounds how far
one bijection can move the source. For a `ℤ₂` lattice gauge theory and the link variable `σ_e`,
`B = 2 · deg v` for an endpoint `v` of `e`. The bound does not depend on the number of links,
the number of sites or the gauge-invariant part of the action, so it is uniform in the volume.

Everything here is a finite sum. There is no measure theory, no infinite-volume limit and no
`SU(N)` group.

## Main definitions

* `gibbsWeight Sinv Ssrc J ω = exp (-Sinv ω - J * Ssrc ω)`, `partitionFunction` (its sum over
  the finite configuration space `Ω`) and `gibbsExpect Sinv Ssrc J O` (the normalised average
  of `O`).
* `LinkGraph V E`: an oriented multigraph, where each link `e` runs from `src e` to `tgt e`.
  Self-loops and multiple links are allowed. `LinkGraph.degree v` is the number of links with
  at least one endpoint at `v`.
* `gaugeTransform G g σ`: the `ℤ₂` gauge action `σ_e ↦ g(src e) σ_e g(tgt e)` of a site gauge
  `g : V → ℤˣ` on link configurations `σ : E → ℤˣ`. In `ℤˣ = {±1}` every element is its own
  inverse, so this is the `ℤ₂` case of the `g_x U_e g_y⁻¹` action that
  `WilsonTorusGauge.siteGauge` (as used by `WilsonGaugeAveraging`) defines for `SU(N)`.
  `IsGaugeInvariant G S` means `S` is invariant under every site gauge.
* `z2GaugeAt G v u`: the gauge transformation equal to `u` at the site `v` and `1` elsewhere,
  as a permutation of configurations. `u = -1` is the gauge flip at `v`.
* `linkSpin e σ = σ_e` (as a real number) and `linkSource σ = -∑_e σ_e`, the uniform source on
  all links.
* `torusGraph d L`: the in-tree periodic hypercubic lattice of `LatticeRectangle`, with sites
  `Site d L = Fin d → ZMod L`, links `Edge d L = Site d L × Fin d`, and the link `(x, μ)` running
  from `x` to `shift x μ`.

## Main results

* `card_mul_numerator_eq` (the orbit-averaging identity): if every `act k` preserves `Sinv` and
  `∑_k O(act k ω) = 0` for every `ω`, then
  `|K| · ∑_ω O ω w ω = ∑_ω w ω ∑_k O(act k ω) (exp (-J (Ssrc(act k ω) - Ssrc ω)) - 1)`.
* `elitzur_bound_perm`: let `K` be a nonempty finite index type, `act : K → Equiv.Perm Ω` a family
  of bijections of a nonempty finite `Ω`, `Sinv` invariant under every `act k`,
  `|Ssrc (act k ω) - Ssrc ω| ≤ B`, `|O ω| ≤ M`, and `∑_k O (act k ω) = 0` for every `ω`. Then
  `|gibbsExpect Sinv Ssrc J O| ≤ (exp (|J| B) - 1) M` for every real `J`. The group axioms are
  not used: each `act k` only has to be a bijection.
* `elitzur_bound`: the same statement for a finite group `K` acting by `MulAction` on a nonempty
  finite `Ω`.
* `z2_link_expectation_bound`: let `G` be a finite link graph, `Sinv` a gauge-invariant action,
  `e` a link, and `v` an endpoint of `e` at exactly one end (`Xor (src e = v) (tgt e = v)`, so `e`
  is not a self-loop). Then `|⟨σ_e⟩_J| ≤ exp (2 |J| deg v) - 1` for every real `J`.
  `z2_link_expectation_bound_of_site` needs `Sinv` to be invariant only under the gauge
  transformations at the one site `v`. `z2_link_expectation_zero_source` gives `⟨σ_e⟩_0 = 0`
  for every link `e` that is not a self-loop.
* `z2_no_local_gauge_breaking`: for every `d : ℕ` and `ε > 0` there is `J₀ > 0`, depending only
  on `d` and `ε`, such that `|⟨σ_e⟩_J| < ε` whenever `|J| < J₀`. This holds for every finite
  link graph (vertex and link types in any universe), every gauge-invariant `Sinv`, every link `e`
  and every endpoint `v` of `e` at exactly one end with `deg v ≤ d`.
* `torus_degree_le` (`deg v ≤ 2d` on `torusGraph d L`), `z2_torus_link_bound`
  (`|⟨σ_e⟩_J| ≤ exp (4 d |J|) - 1` for every `L ≥ 2` and every gauge-invariant action) and
  `z2_torus_no_local_gauge_breaking` (one `J₀`, depending on `d` and `ε`, for every side length
  `L ≥ 2`).

## Controls (kernel-checked counterexamples to the mutants)

All controls are on `twoLinkGraph`: two sites `0, 1` and two links, both running from `0` to `1`.

* `control_noninvariant_action`: drop gauge invariance. With the non-invariant action
  `tiltedAction σ = -σ_0`, the link `0`, its endpoint `0` and `J = 0`, every other hypothesis of
  `z2_link_expectation_bound_of_site` holds, but `⟨σ_0⟩_0 > 0` while the claimed bound is `0`.
* `control_invariant_observable`: drop the cancellation `∑_k O (k • ω) = 0`. The Wilson loop
  `σ_0 σ_1` is gauge invariant, so its orbit sum is `2 σ_0 σ_1 ≠ 0`. With the gauge-invariant
  action `-σ_0 σ_1` and `J = 0`, its expectation is positive, so the conclusion of the general
  bound fails for every `B` and `M`.
* `control_noninvariant_not_enough`: non-invariance alone is not the right hypothesis. The
  observable `1 + σ_0` is not gauge invariant, its orbit sum under the gauge transformations at
  site `0` is `2` at every configuration, and its expectation at `J = 0` (with the zero action)
  is positive. The cancellation hypothesis is
  the operative one; this agrees with `WilsonGaugeAveraging`'s note that noninvariance alone
  does not force zero expectation. The opaque `ElitzurTheoremHolds` itself asserts nothing
  checkable; it is its docstring, read literally ("⟨O⟩ = 0 for O not gauge-invariant"), that
  this control refutes.
* `control_source_polarizes`: the quantity being bounded is not identically zero. With the zero
  action and any `J > 0`, `⟨σ_0⟩_J > 0`: at finite volume the source does polarise the link, and
  the theorem bounds the size of that polarisation.

## Why this matters

This is the mathematical core of Elitzur's theorem: a local gauge symmetry cannot break
spontaneously. Compare a global symmetry. Applied to the global flip of every link, the same
averaging argument has `B = 2 |E|`, which grows with the volume, so the resulting bound says
nothing about an infinite system. A *local* gauge transformation at one site moves only the
`deg v` links touching that site. The cost of the move is therefore bounded independently of
the volume, and the gauge-variant expectation goes to `0` with the source uniformly in the
volume.

## Where it breaks (what is not proved)

* **No infinite-volume limit is constructed.** The bounds are uniform over finite graphs. If
  some thermodynamic limit of `⟨σ_e⟩_J` existed, it would inherit the bound, because the bound is
  a closed condition. That inheritance step, and the existence of any limit, are not formalised
  here.
* **`ℤ₂` only, finite sums only.** The general theorem `elitzur_bound` covers any finite group
  and any finite configuration space. It does not cover compact Lie groups such as `SU(N)` with
  Haar measure. An `SU(N)` measure-theoretic version is not attempted. For `SU(N)` at zero source
  in finite volume, the Haar projection of `WilsonGaugeAveraging` is the in-tree result.
* **The bound is informative only for small source.** For `|J| B ≥ log 2` it is weaker than the
  trivial bound `|⟨O⟩| ≤ M`.
* **The source is the uniform link source `-∑_e σ_e`.** Other sources are covered by
  `elitzur_bound_perm` with their own `B`, not by the `ℤ₂` corollaries.
* **This does not discharge `ElitzurTheoremHolds`.** The opaque proposition and its placeholder
  axiom in `PhysProof.Physics.GUT.SymmetryBreaking` are untouched. This file is a candidate
  referent for them. Retiring that axiom is a separate decision.

## References

* S. Elitzur, *Impossibility of spontaneously breaking local symmetries*, Phys. Rev. D 12 (1975)
  3978. Cited, not read in this run. The averaging argument formalised here was reconstructed
  and checked by hand and by the kernel, not transcribed from the paper.
-/

set_option autoImplicit false

noncomputable section

namespace PhysProof.ElitzurInequality

open Finset

/-! ## Finite Gibbs expectations and the general bound -/

section General

variable {Ω : Type*} [Fintype Ω]

/-- The Boltzmann weight `exp (-Sinv ω - J · Ssrc ω)` of the configuration `ω`, where `Sinv` is
the symmetric part of the action and `J · Ssrc` is the symmetry-breaking source term. -/
def gibbsWeight (Sinv Ssrc : Ω → ℝ) (J : ℝ) (ω : Ω) : ℝ :=
  Real.exp (-Sinv ω - J * Ssrc ω)

/-- The partition function: the sum of the Boltzmann weights over the finite configuration
space. -/
def partitionFunction (Sinv Ssrc : Ω → ℝ) (J : ℝ) : ℝ :=
  ∑ ω, gibbsWeight Sinv Ssrc J ω

/-- The finite-volume Gibbs expectation
`⟨O⟩_J = (∑_ω O ω · exp (-Sinv ω - J Ssrc ω)) / Z`. -/
def gibbsExpect (Sinv Ssrc : Ω → ℝ) (J : ℝ) (O : Ω → ℝ) : ℝ :=
  (∑ ω, O ω * gibbsWeight Sinv Ssrc J ω) / partitionFunction Sinv Ssrc J

omit [Fintype Ω] in
/-- Boltzmann weights are strictly positive. -/
theorem gibbsWeight_pos (Sinv Ssrc : Ω → ℝ) (J : ℝ) (ω : Ω) :
    0 < gibbsWeight Sinv Ssrc J ω :=
  Real.exp_pos _

/-- On a nonempty finite configuration space the partition function is strictly positive. -/
theorem partitionFunction_pos [Nonempty Ω] (Sinv Ssrc : Ω → ℝ) (J : ℝ) :
    0 < partitionFunction Sinv Ssrc J :=
  Finset.sum_pos (fun _ _ => gibbsWeight_pos Sinv Ssrc J _) Finset.univ_nonempty

/-- `|eˣ - 1| ≤ e^{|x|} - 1` for every real `x`. For `x ≥ 0` the two sides are equal. For
`x < 0` the inequality is `eˣ + e⁻ˣ ≥ 2`, which follows from `eʸ ≥ 1 + y` at `y = x` and at
`y = -x`. -/
theorem abs_exp_sub_one_le_exp_abs_sub_one (x : ℝ) :
    |Real.exp x - 1| ≤ Real.exp |x| - 1 := by
  rcases le_total 0 x with hx | hx
  · rw [abs_of_nonneg hx, abs_of_nonneg (by linarith [Real.add_one_le_exp x])]
  · rw [abs_of_nonpos hx, abs_of_nonpos (by linarith [Real.exp_le_one_iff.mpr hx])]
    linarith [Real.add_one_le_exp x, Real.add_one_le_exp (-x)]

omit [Fintype Ω] in
/-- If two configurations have the same symmetric action, their weights differ only by the
change in the source: `w ω' = w ω · exp (-J (Ssrc ω' - Ssrc ω))`. -/
theorem gibbsWeight_shift (Sinv Ssrc : Ω → ℝ) (J : ℝ) (ω ω' : Ω)
    (h : Sinv ω' = Sinv ω) :
    gibbsWeight Sinv Ssrc J ω' =
      gibbsWeight Sinv Ssrc J ω * Real.exp (-J * (Ssrc ω' - Ssrc ω)) := by
  unfold gibbsWeight
  rw [← Real.exp_add, h]
  congr 1
  ring

/-- **The orbit-averaging identity.** Let `act : K → Equiv.Perm Ω` be a finite family of
bijections, `Sinv` invariant under every `act k`, and `∑_k O (act k ω) = 0` for every `ω`. Then
`|K| · ∑_ω O ω w ω = ∑_ω w ω ∑_k O (act k ω) (exp (-J (Ssrc (act k ω) - Ssrc ω)) - 1)`.

Proof: substitute `ω ↦ act k ω` in the numerator (`Equiv.sum_comp`), once for each `k`. The
weight of `act k ω` is `w ω` times the source factor (`gibbsWeight_shift`). Exchange the two
sums, then subtract `w ω ∑_k O (act k ω) = 0`. -/
theorem card_mul_numerator_eq {K : Type*} [Fintype K] (act : K → Equiv.Perm Ω)
    (Sinv Ssrc : Ω → ℝ) (J : ℝ) (O : Ω → ℝ)
    (hinv : ∀ k ω, Sinv (act k ω) = Sinv ω)
    (hcancel : ∀ ω, ∑ k, O (act k ω) = 0) :
    (Fintype.card K : ℝ) * ∑ ω, O ω * gibbsWeight Sinv Ssrc J ω =
      ∑ ω, gibbsWeight Sinv Ssrc J ω *
        ∑ k, O (act k ω) * (Real.exp (-J * (Ssrc (act k ω) - Ssrc ω)) - 1) := by
  set w := gibbsWeight Sinv Ssrc J with hw
  calc (Fintype.card K : ℝ) * ∑ ω, O ω * w ω
      = ∑ _k : K, ∑ ω, O ω * w ω := by
        rw [Finset.sum_const, nsmul_eq_mul, Finset.card_univ]
    _ = ∑ k : K, ∑ ω, O (act k ω) * w (act k ω) := by
        refine Finset.sum_congr rfl (fun k _ => ?_)
        exact (Equiv.sum_comp (act k) (fun ω => O ω * w ω)).symm
    _ = ∑ k : K, ∑ ω, w ω * (O (act k ω) * Real.exp (-J * (Ssrc (act k ω) - Ssrc ω))) := by
        refine Finset.sum_congr rfl (fun k _ => Finset.sum_congr rfl (fun ω _ => ?_))
        rw [hw, gibbsWeight_shift Sinv Ssrc J ω (act k ω) (hinv k ω)]
        ring
    _ = ∑ ω, w ω * ∑ k, O (act k ω) * Real.exp (-J * (Ssrc (act k ω) - Ssrc ω)) := by
        rw [Finset.sum_comm]
        refine Finset.sum_congr rfl (fun ω _ => ?_)
        rw [Finset.mul_sum]
    _ = ∑ ω, w ω *
        ∑ k, O (act k ω) * (Real.exp (-J * (Ssrc (act k ω) - Ssrc ω)) - 1) := by
        refine Finset.sum_congr rfl (fun ω _ => ?_)
        congr 1
        simp only [mul_sub, mul_one, Finset.sum_sub_distrib, hcancel ω, sub_zero]

/-- **Elitzur's inequality, for a family of bijections.** Assume:
* `K` is a nonempty finite index type and `Ω` a nonempty finite configuration space;
* `act : K → Equiv.Perm Ω` is a family of bijections and `Sinv` is invariant under every `act k`;
* the source moves by at most `B`: `|Ssrc (act k ω) - Ssrc ω| ≤ B`;
* `|O ω| ≤ M` for every `ω`;
* the orbit sum of `O` vanishes: `∑_k O (act k ω) = 0` for every `ω`.

Then `|⟨O⟩_J| ≤ (exp (|J| B) - 1) M` for every real `J`. No group structure on `K` is used.
`Nonempty K` is used to divide by `|K|`; for empty `K` the orbit-sum hypothesis would hold
vacuously. Dropping the invariance of `Sinv` or the cancellation hypothesis is refuted by
`control_noninvariant_action` and `control_invariant_observable`. -/
theorem elitzur_bound_perm {K : Type*} [Fintype K] [Nonempty K] [Nonempty Ω]
    (act : K → Equiv.Perm Ω) (Sinv Ssrc O : Ω → ℝ) (J B M : ℝ)
    (hinv : ∀ k ω, Sinv (act k ω) = Sinv ω)
    (hsrc : ∀ k ω, |Ssrc (act k ω) - Ssrc ω| ≤ B)
    (hO : ∀ ω, |O ω| ≤ M)
    (hcancel : ∀ ω, ∑ k, O (act k ω) = 0) :
    |gibbsExpect Sinv Ssrc J O| ≤ (Real.exp (|J| * B) - 1) * M := by
  set w := gibbsWeight Sinv Ssrc J with hw
  set Z := partitionFunction Sinv Ssrc J with hZ
  set c : ℝ := (Real.exp (|J| * B) - 1) * M with hc
  have hZpos : 0 < Z := partitionFunction_pos Sinv Ssrc J
  have hKpos : (0 : ℝ) < Fintype.card K := by exact_mod_cast Fintype.card_pos
  obtain ⟨ω₀⟩ := ‹Nonempty Ω›
  have hM : 0 ≤ M := (abs_nonneg _).trans (hO ω₀)
  have hterm : ∀ k ω,
      |O (act k ω) * (Real.exp (-J * (Ssrc (act k ω) - Ssrc ω)) - 1)| ≤ c := by
    intro k ω
    rw [abs_mul, hc, mul_comm (Real.exp (|J| * B) - 1) M]
    refine mul_le_mul (hO _) ?_ (abs_nonneg _) hM
    refine (abs_exp_sub_one_le_exp_abs_sub_one _).trans ?_
    have : |-J * (Ssrc (act k ω) - Ssrc ω)| ≤ |J| * B := by
      rw [abs_mul, abs_neg]
      exact mul_le_mul_of_nonneg_left (hsrc k ω) (abs_nonneg J)
    linarith [Real.exp_le_exp.mpr this]
  have hnum : (Fintype.card K : ℝ) * |∑ ω, O ω * w ω| ≤ (Fintype.card K : ℝ) * (Z * c) := by
    rw [← abs_of_pos hKpos, ← abs_mul, abs_of_pos hKpos, hw,
      card_mul_numerator_eq act Sinv Ssrc J O hinv hcancel]
    calc |∑ ω, gibbsWeight Sinv Ssrc J ω *
            ∑ k, O (act k ω) * (Real.exp (-J * (Ssrc (act k ω) - Ssrc ω)) - 1)|
        ≤ ∑ ω, |gibbsWeight Sinv Ssrc J ω *
            ∑ k, O (act k ω) * (Real.exp (-J * (Ssrc (act k ω) - Ssrc ω)) - 1)| :=
          Finset.abs_sum_le_sum_abs _ _
      _ ≤ ∑ ω, gibbsWeight Sinv Ssrc J ω * ((Fintype.card K : ℝ) * c) := by
          refine Finset.sum_le_sum (fun ω _ => ?_)
          rw [abs_mul, abs_of_pos (gibbsWeight_pos Sinv Ssrc J ω)]
          refine mul_le_mul_of_nonneg_left ?_ (gibbsWeight_pos Sinv Ssrc J ω).le
          calc |∑ k, O (act k ω) * (Real.exp (-J * (Ssrc (act k ω) - Ssrc ω)) - 1)|
              ≤ ∑ k, |O (act k ω) * (Real.exp (-J * (Ssrc (act k ω) - Ssrc ω)) - 1)| :=
                Finset.abs_sum_le_sum_abs _ _
            _ ≤ ∑ _k : K, c := Finset.sum_le_sum (fun k _ => hterm k ω)
            _ = (Fintype.card K : ℝ) * c := by
                rw [Finset.sum_const, nsmul_eq_mul, Finset.card_univ]
      _ = (Fintype.card K : ℝ) * (Z * c) := by
          rw [← Finset.sum_mul, hZ]
          unfold partitionFunction
          ring
  have hnum' : |∑ ω, O ω * w ω| ≤ Z * c := le_of_mul_le_mul_left hnum hKpos
  unfold gibbsExpect
  rw [← hw, ← hZ, abs_div, abs_of_pos hZpos, div_le_iff₀ hZpos]
  linarith

/-- **Elitzur's inequality, for a finite group action.** Let a finite group `K` act on a
nonempty finite `Ω`. Assume `Sinv` is `K`-invariant, `|Ssrc (k • ω) - Ssrc ω| ≤ B` for every
`k` and `ω`, `|O ω| ≤ M` for every `ω`, and `∑_k O (k • ω) = 0` for every `ω`. Then
`|⟨O⟩_J| ≤ (exp (|J| B) - 1) M` for every real `J`. This is `elitzur_bound_perm` applied to
`MulAction.toPerm`. -/
theorem elitzur_bound {K : Type*} [Group K] [Fintype K] [MulAction K Ω] [Nonempty Ω]
    (Sinv Ssrc O : Ω → ℝ) (J B M : ℝ)
    (hinv : ∀ (k : K) ω, Sinv (k • ω) = Sinv ω)
    (hsrc : ∀ (k : K) ω, |Ssrc (k • ω) - Ssrc ω| ≤ B)
    (hO : ∀ ω, |O ω| ≤ M)
    (hcancel : ∀ ω, ∑ k : K, O (k • ω) = 0) :
    |gibbsExpect Sinv Ssrc J O| ≤ (Real.exp (|J| * B) - 1) * M :=
  elitzur_bound_perm (fun k : K => MulAction.toPerm k) Sinv Ssrc O J B M
    hinv hsrc hO hcancel

end General

/-! ## The `ℤ₂` lattice gauge instance -/

section Z2

/-- A finite oriented link incidence: the link `e` runs from `src e` to `tgt e`. Self-loops
(`src e = tgt e`) and several links between the same two sites are allowed. Finiteness is
imposed where it is used, as `Fintype E`. -/
structure LinkGraph (V E : Type*) where
  /-- The site a link starts at. -/
  src : E → V
  /-- The site a link ends at. -/
  tgt : E → V

variable {V E : Type*}

/-- The degree of a site: the number of links with at least one endpoint at `v`. A self-loop at
`v` counts once. -/
def LinkGraph.degree [Fintype E] [DecidableEq V] (G : LinkGraph V E) (v : V) : ℕ :=
  (Finset.univ.filter (fun e => G.src e = v ∨ G.tgt e = v)).card

/-- The `ℤ₂` gauge action of a site gauge `g : V → ℤˣ` on link configurations:
`σ_e ↦ g(src e) σ_e g(tgt e)`. In `ℤˣ = {±1}` each `g x` is its own inverse. -/
def gaugeTransform (G : LinkGraph V E) (g : V → ℤˣ) (σ : E → ℤˣ) : E → ℤˣ :=
  fun e => g (G.src e) * σ e * g (G.tgt e)

/-- An action `S` is gauge invariant if it is unchanged by every site gauge. -/
def IsGaugeInvariant (G : LinkGraph V E) (S : (E → ℤˣ) → ℝ) : Prop :=
  ∀ (g : V → ℤˣ) (σ : E → ℤˣ), S (gaugeTransform G g σ) = S σ

/-- Every `ℤ₂` gauge transformation is an involution. -/
theorem gaugeTransform_involutive (G : LinkGraph V E) (g : V → ℤˣ) :
    Function.Involutive (gaugeTransform G g) := by
  intro σ
  funext e
  simp only [gaugeTransform]
  rcases Int.units_eq_one_or (g (G.src e)) with h1 | h1 <;>
    rcases Int.units_eq_one_or (g (G.tgt e)) with h2 | h2 <;> simp [h1, h2]

/-- The gauge transformation by `g`, as a permutation of link configurations. -/
def gaugePerm (G : LinkGraph V E) (g : V → ℤˣ) : Equiv.Perm (E → ℤˣ) :=
  (gaugeTransform_involutive G g).toPerm _

/-- The gauge transformation at the single site `v`: the site gauge is `u` at `v` and `1`
elsewhere (`Pi.mulSingle v u`). `u = -1` is the gauge flip at `v`, and `u = 1` is the
identity. -/
def z2GaugeAt [DecidableEq V] (G : LinkGraph V E) (v : V) (u : ℤˣ) :
    Equiv.Perm (E → ℤˣ) :=
  gaugePerm G (Pi.mulSingle v u)

theorem z2GaugeAt_apply [DecidableEq V] (G : LinkGraph V E) (v : V) (u : ℤˣ)
    (σ : E → ℤˣ) (e : E) :
    z2GaugeAt G v u σ e =
      (Pi.mulSingle v u : V → ℤˣ) (G.src e) * σ e * (Pi.mulSingle v u : V → ℤˣ) (G.tgt e) :=
  rfl

/-- The link variable `σ_e`, as a real number in `{-1, 1}`. -/
def linkSpin (e : E) (σ : E → ℤˣ) : ℝ := ((σ e : ℤ) : ℝ)

/-- The uniform link source `S_src σ = -∑_e σ_e`. With the weight `exp (-Sinv - J S_src)`, a
positive `J` favours `σ_e = +1` on every link. The source is not gauge invariant. -/
def linkSource [Fintype E] (σ : E → ℤˣ) : ℝ := -∑ e, linkSpin e σ

theorem abs_linkSpin (e : E) (σ : E → ℤˣ) : |linkSpin e σ| = 1 := by
  unfold linkSpin
  rcases Int.units_eq_one_or (σ e) with h | h <;> simp [h]

/-- A gauge transformation at `v` leaves alone every link with no endpoint at `v`. -/
theorem z2GaugeAt_apply_of_not_incident [DecidableEq V] (G : LinkGraph V E) (v : V)
    (u : ℤˣ) (σ : E → ℤˣ) (e : E) (he : ¬ (G.src e = v ∨ G.tgt e = v)) :
    z2GaugeAt G v u σ e = σ e := by
  rw [not_or] at he
  rw [z2GaugeAt_apply, Pi.mulSingle_eq_of_ne he.1, Pi.mulSingle_eq_of_ne he.2,
    one_mul, mul_one]

/-- **The source moves by at most `2 deg v`.** A gauge transformation at `v` changes only the
links with an endpoint at `v`, and each of those changes by at most `2`. -/
theorem linkSource_z2GaugeAt_sub [Fintype E] [DecidableEq V] (G : LinkGraph V E)
    (v : V) (u : ℤˣ) (σ : E → ℤˣ) :
    |linkSource (z2GaugeAt G v u σ) - linkSource σ| ≤ 2 * (G.degree v : ℝ) := by
  have hsplit : linkSource (z2GaugeAt G v u σ) - linkSource σ =
      -∑ e, (linkSpin e (z2GaugeAt G v u σ) - linkSpin e σ) := by
    unfold linkSource
    rw [Finset.sum_sub_distrib]
    ring
  have hterm : ∀ e, |linkSpin e (z2GaugeAt G v u σ) - linkSpin e σ| ≤
      if G.src e = v ∨ G.tgt e = v then (2 : ℝ) else 0 := by
    intro e
    split_ifs with he
    · calc |linkSpin e (z2GaugeAt G v u σ) - linkSpin e σ|
          ≤ |linkSpin e (z2GaugeAt G v u σ)| + |linkSpin e σ| := abs_sub _ _
        _ = 2 := by rw [abs_linkSpin, abs_linkSpin]; norm_num
    · unfold linkSpin
      rw [z2GaugeAt_apply_of_not_incident G v u σ e he, sub_self, abs_zero]
  rw [hsplit, abs_neg]
  calc |∑ e, (linkSpin e (z2GaugeAt G v u σ) - linkSpin e σ)|
      ≤ ∑ e, |linkSpin e (z2GaugeAt G v u σ) - linkSpin e σ| :=
        Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ e, (if G.src e = v ∨ G.tgt e = v then (2 : ℝ) else 0) :=
        Finset.sum_le_sum (fun e _ => hterm e)
    _ = 2 * (G.degree v : ℝ) := by
        rw [← Finset.sum_filter, Finset.sum_const, nsmul_eq_mul, LinkGraph.degree]
        ring

/-- **The link variable cancels over the gauge orbit at an endpoint.** If `v` is an endpoint of
`e` at exactly one end, then `σ_e + (flip_v σ)_e = 0`. For a self-loop at `v` the hypothesis
fails, and indeed `σ_e` is then gauge invariant. -/
theorem linkSpin_orbit_sum_eq_zero [DecidableEq V] (G : LinkGraph V E) (v : V) (e : E)
    (hv : Xor (G.src e = v) (G.tgt e = v)) (σ : E → ℤˣ) :
    ∑ u : ℤˣ, linkSpin e (z2GaugeAt G v u σ) = 0 := by
  have huniv : (Finset.univ : Finset ℤˣ) = {1, -1} := rfl
  rw [huniv, Finset.sum_pair (by decide)]
  simp only [linkSpin, z2GaugeAt_apply, Pi.mulSingle_one, Pi.one_apply, one_mul, mul_one]
  rcases hv with ⟨hs, ht⟩ | ⟨ht, hs⟩
  · rw [hs, Pi.mulSingle_eq_same, Pi.mulSingle_eq_of_ne ht]
    simp
  · rw [ht, Pi.mulSingle_eq_same, Pi.mulSingle_eq_of_ne hs]
    simp

/-- **Elitzur's bound for a `ℤ₂` link, with invariance at one site only.** Let `G` be a finite
link graph, `v` a site, and `Sinv` invariant under the gauge transformations at `v`. Let `e` be
a link with `v` as an endpoint at exactly one end. Then, with the uniform link source,
`|⟨σ_e⟩_J| ≤ exp (2 |J| deg v) - 1` for every real `J`. -/
theorem z2_link_expectation_bound_of_site [Fintype E] [DecidableEq E] [DecidableEq V]
    (G : LinkGraph V E) (Sinv : (E → ℤˣ) → ℝ) (v : V)
    (hinv : ∀ (u : ℤˣ) (σ : E → ℤˣ), Sinv (z2GaugeAt G v u σ) = Sinv σ)
    (e : E) (hv : Xor (G.src e = v) (G.tgt e = v)) (J : ℝ) :
    |gibbsExpect Sinv linkSource J (linkSpin e)| ≤
      Real.exp (2 * |J| * (G.degree v : ℝ)) - 1 := by
  have h := elitzur_bound_perm (z2GaugeAt G v) Sinv linkSource (linkSpin e) J
    (2 * (G.degree v : ℝ)) 1 hinv (linkSource_z2GaugeAt_sub G v)
    (fun σ => (abs_linkSpin e σ).le) (linkSpin_orbit_sum_eq_zero G v e hv)
  rw [mul_one] at h
  calc _ ≤ Real.exp (|J| * (2 * (G.degree v : ℝ))) - 1 := h
    _ = Real.exp (2 * |J| * (G.degree v : ℝ)) - 1 := by ring_nf

/-- **Elitzur's bound for a `ℤ₂` link.** Let `G` be a finite link graph, `Sinv` a
gauge-invariant action, `e` a link, and `v` an endpoint of `e` at exactly one end. Then, with the
uniform link source, `|⟨σ_e⟩_J| ≤ exp (2 |J| deg v) - 1` for every real `J`. The bound does not
depend on the number of links or sites or on `Sinv`. -/
theorem z2_link_expectation_bound [Fintype E] [DecidableEq E] [DecidableEq V]
    (G : LinkGraph V E) (Sinv : (E → ℤˣ) → ℝ) (hinv : IsGaugeInvariant G Sinv)
    (e : E) (v : V) (hv : Xor (G.src e = v) (G.tgt e = v)) (J : ℝ) :
    |gibbsExpect Sinv linkSource J (linkSpin e)| ≤
      Real.exp (2 * |J| * (G.degree v : ℝ)) - 1 :=
  z2_link_expectation_bound_of_site G Sinv v (fun _ σ => hinv _ σ) e hv J

/-- At zero source the gauge-variant link expectation vanishes exactly, in every finite link
graph and for every gauge-invariant action, as long as `e` is not a self-loop. -/
theorem z2_link_expectation_zero_source [Fintype E] [DecidableEq E] [DecidableEq V]
    (G : LinkGraph V E) (Sinv : (E → ℤˣ) → ℝ) (hinv : IsGaugeInvariant G Sinv)
    (e : E) (hloop : G.src e ≠ G.tgt e) :
    gibbsExpect Sinv linkSource 0 (linkSpin e) = 0 := by
  have h := z2_link_expectation_bound G Sinv hinv e (G.src e) (Or.inl ⟨rfl, hloop.symm⟩) 0
  rw [abs_zero, mul_zero, zero_mul, Real.exp_zero, sub_self] at h
  exact abs_nonpos_iff.mp h

/-- **No spontaneous breaking of the local `ℤ₂` gauge symmetry, uniformly in the volume.**
For every `d : ℕ` and `ε > 0` there is `J₀ > 0`, chosen before the graph and so depending
only on `d` and `ε` (the proof uses `J₀ = log (1 + ε) / (2 (d + 1))`), with the following
property. Take any finite link graph
`G` (vertex and link types in any universe), any gauge-invariant action `Sinv`, any link `e`
and any endpoint `v` of `e` at exactly one end with `deg v ≤ d`. Then `|J| < J₀` implies
`|⟨σ_e⟩_J| < ε`. Only the degree of the one endpoint `v` is constrained, so the statement
covers in particular every graph of maximal degree at most `d`. -/
theorem z2_no_local_gauge_breaking (d : ℕ) {ε : ℝ} (hε : 0 < ε) :
    ∃ J₀ : ℝ, 0 < J₀ ∧
      ∀ {V E : Type*} [Fintype E] [DecidableEq E] [DecidableEq V]
        (G : LinkGraph V E) (Sinv : (E → ℤˣ) → ℝ), IsGaugeInvariant G Sinv →
        ∀ (e : E) (v : V), Xor (G.src e = v) (G.tgt e = v) → G.degree v ≤ d →
        ∀ J : ℝ, |J| < J₀ → |gibbsExpect Sinv linkSource J (linkSpin e)| < ε := by
  have hlog : 0 < Real.log (1 + ε) := Real.log_pos (by linarith)
  have hpos : (0 : ℝ) < 2 * ((d : ℝ) + 1) := by positivity
  refine ⟨Real.log (1 + ε) / (2 * ((d : ℝ) + 1)), div_pos hlog hpos, ?_⟩
  intro V E _ _ _ G Sinv hinv e v hv hdeg J hJ
  refine (z2_link_expectation_bound G Sinv hinv e v hv J).trans_lt ?_
  have hd : (G.degree v : ℝ) ≤ d := by exact_mod_cast hdeg
  have hJ' : |J| * (2 * ((d : ℝ) + 1)) < Real.log (1 + ε) := (lt_div_iff₀ hpos).mp hJ
  have h1 : 2 * |J| * (G.degree v : ℝ) < Real.log (1 + ε) := by
    have : 2 * |J| * (G.degree v : ℝ) ≤ |J| * (2 * ((d : ℝ) + 1)) := by
      have := abs_nonneg J
      nlinarith
    linarith
  have h2 := Real.exp_lt_exp.mpr h1
  rw [Real.exp_log (by linarith)] at h2
  linarith

end Z2

/-! ## The periodic hypercubic lattice of `LatticeRectangle` -/

section Torus

open LatticeRectangle

/-- The `d`-dimensional periodic lattice of side `L` from `LatticeRectangle`, as a link graph:
the link `(x, μ)` runs from `x` to `shift x μ`. -/
def torusGraph (d L : ℕ) : LinkGraph (Site d L) (Edge d L) where
  src e := e.1
  tgt e := shift e.1 e.2

/-- One lattice step in a fixed direction is injective on sites. -/
theorem shift_injective {d L : ℕ} (μ : Fin d) :
    Function.Injective (fun x : Site d L => shift x μ) := by
  intro x y h
  funext ρ
  have hρ := congr_fun h ρ
  simp only [shift, shiftBy] at hρ
  by_cases hρμ : ρ = μ
  · subst hρμ
    simp only [Function.update_self] at hρ
    exact add_right_cancel hρ
  · simpa [Function.update_of_ne hρμ] using hρ

/-- For side length `L ≥ 2` no lattice link is a self-loop. (For `L = 1` every link is one;
see the example below.) -/
theorem shift_ne_self {d L : ℕ} (hL : 2 ≤ L) (x : Site d L) (μ : Fin d) :
    shift x μ ≠ x := by
  intro h
  have hμ := congr_fun h μ
  simp only [shift, shiftBy, Function.update_self, Nat.cast_one] at hμ
  have : Fact (1 < L) := ⟨hL⟩
  exact one_ne_zero (add_eq_left.mp hμ)

/-- At side length `1` every link is a self-loop, so `2 ≤ L` in `shift_ne_self` is needed. -/
example {d : ℕ} (x : Site d 1) (μ : Fin d) : shift x μ = x := Subsingleton.elim _ _

/-- On the periodic lattice every site has degree at most `2d`: at most `d` links start at `v`,
one per direction, and at most `d` links end at `v`, because `shift · μ` is injective. -/
theorem torus_degree_le {d L : ℕ} [NeZero L] (v : Site d L) :
    (torusGraph d L).degree v ≤ 2 * d := by
  unfold LinkGraph.degree
  rw [Finset.filter_or]
  refine (Finset.card_union_le _ _).trans ?_
  have h1 : (Finset.univ.filter (fun e : Edge d L => (torusGraph d L).src e = v)).card ≤ d := by
    calc _ ≤ (Finset.univ : Finset (Fin d)).card :=
          Finset.card_le_card_of_injOn Prod.snd
            (fun _ _ => Finset.mem_coe.mpr (Finset.mem_univ _)) ?_
      _ = d := by simp
    intro a ha b hb hab
    simp only [Finset.mem_coe, Finset.mem_filter, Finset.mem_univ, true_and] at ha hb
    change a.1 = v at ha
    change b.1 = v at hb
    exact Prod.ext (ha.trans hb.symm) hab
  have h2 : (Finset.univ.filter (fun e : Edge d L => (torusGraph d L).tgt e = v)).card ≤ d := by
    calc _ ≤ (Finset.univ : Finset (Fin d)).card :=
          Finset.card_le_card_of_injOn Prod.snd
            (fun _ _ => Finset.mem_coe.mpr (Finset.mem_univ _)) ?_
      _ = d := by simp
    intro a ha b hb hab
    simp only [Finset.mem_coe, Finset.mem_filter, Finset.mem_univ, true_and] at ha hb
    change shift a.1 a.2 = v at ha
    change shift b.1 b.2 = v at hb
    have hab' : a.2 = b.2 := hab
    refine Prod.ext ?_ hab'
    apply shift_injective b.2
    simp only
    rw [← hab', ha, hab', hb]
  omega

/-- **Elitzur's bound on the periodic hypercubic lattice.** For every dimension `d`, every side
length `L ≥ 2`, every gauge-invariant `ℤ₂` action and every link `e`,
`|⟨σ_e⟩_J| ≤ exp (4 d |J|) - 1` for every real `J`. The right side does not depend on `L`. -/
theorem z2_torus_link_bound {d L : ℕ} [NeZero L] (hL : 2 ≤ L)
    (Sinv : (Edge d L → ℤˣ) → ℝ) (hinv : IsGaugeInvariant (torusGraph d L) Sinv)
    (e : Edge d L) (J : ℝ) :
    |gibbsExpect Sinv linkSource J (linkSpin e)| ≤ Real.exp (4 * (d : ℝ) * |J|) - 1 := by
  have hv : Xor ((torusGraph d L).src e = e.1) ((torusGraph d L).tgt e = e.1) :=
    Or.inl ⟨rfl, shift_ne_self hL e.1 e.2⟩
  refine (z2_link_expectation_bound _ Sinv hinv e e.1 hv J).trans ?_
  have hd : ((torusGraph d L).degree e.1 : ℝ) ≤ 2 * d := by
    exact_mod_cast torus_degree_le e.1
  have : 2 * |J| * ((torusGraph d L).degree e.1 : ℝ) ≤ 4 * (d : ℝ) * |J| := by
    nlinarith [abs_nonneg J]
  linarith [Real.exp_le_exp.mpr this]

/-- **No local gauge breaking on the periodic lattice, uniformly in the side length.** For
every `d` and `ε > 0` there is one `J₀ > 0` such that, for every side length `L ≥ 2`, every
gauge-invariant `ℤ₂` action and every link `e`, `|J| < J₀` implies `|⟨σ_e⟩_J| < ε`. -/
theorem z2_torus_no_local_gauge_breaking (d : ℕ) {ε : ℝ} (hε : 0 < ε) :
    ∃ J₀ : ℝ, 0 < J₀ ∧
      ∀ (L : ℕ) [NeZero L], 2 ≤ L →
        ∀ Sinv : (Edge d L → ℤˣ) → ℝ, IsGaugeInvariant (torusGraph d L) Sinv →
        ∀ (e : Edge d L) (J : ℝ), |J| < J₀ →
          |gibbsExpect Sinv linkSource J (linkSpin e)| < ε := by
  obtain ⟨J₀, hJ₀, h⟩ := z2_no_local_gauge_breaking (2 * d) hε
  exact ⟨J₀, hJ₀, fun L _ hL Sinv hinv e J hJ =>
    h (torusGraph d L) Sinv hinv e e.1 (Or.inl ⟨rfl, shift_ne_self hL e.1 e.2⟩)
      (torus_degree_le e.1) J hJ⟩

end Torus

/-! ## Controls on a two-link graph -/

section Controls

/-- Two sites `0, 1` and two links `0, 1`, both running from site `0` to site `1`. The product
`σ_0 σ_1` is the gauge-invariant Wilson loop around the resulting two-link circuit. -/
def twoLinkGraph : LinkGraph (Fin 2) (Fin 2) where
  src _ := 0
  tgt _ := 1

theorem twoLinkGraph_degree_zero : twoLinkGraph.degree 0 = 2 := by decide

/-- The four configurations of two `ℤ₂` links, written out. -/
theorem sum_fin_two_units (f : (Fin 2 → ℤˣ) → ℝ) :
    ∑ σ, f σ = f ![1, 1] + f ![1, -1] + f ![-1, 1] + f ![-1, -1] := by
  rw [← (finTwoArrowEquiv ℤˣ).symm.sum_comp, Fintype.sum_prod_type]
  have huniv : (Finset.univ : Finset ℤˣ) = {1, -1} := rfl
  simp only [huniv, Finset.sum_pair (show (1 : ℤˣ) ≠ -1 by decide), finTwoArrowEquiv_symm_apply]
  ring

/-- A non-invariant action: a source on link `0` hidden in the symmetric part of the action. -/
def tiltedAction (σ : Fin 2 → ℤˣ) : ℝ := -linkSpin 0 σ

theorem tiltedAction_not_gaugeInvariant : ¬ IsGaugeInvariant twoLinkGraph tiltedAction := by
  intro h
  have := h (Pi.mulSingle (0 : Fin 2) (-1 : ℤˣ)) 1
  simp [tiltedAction, linkSpin, gaugeTransform, twoLinkGraph] at this
  norm_num at this

theorem tilted_expectation_pos : 0 < gibbsExpect tiltedAction linkSource 0 (linkSpin 0) := by
  unfold gibbsExpect
  refine div_pos ?_ (partitionFunction_pos _ _ _)
  rw [sum_fin_two_units]
  simp [gibbsWeight, tiltedAction, linkSpin]
  have := Real.exp_lt_exp.mpr (show (-1 : ℝ) < 1 by norm_num)
  linarith

/-- **Control: gauge invariance of the action is needed.** On `twoLinkGraph`, take the link `0`,
its endpoint `0` (an endpoint at exactly one end) and `J = 0`. The action `tiltedAction` is not
gauge invariant, and the conclusion of `z2_link_expectation_bound_of_site` fails:
`⟨σ_0⟩_0 > 0`, while the claimed bound `exp 0 - 1` is `0`. This refutes the mutant "drop the
invariance hypothesis". -/
theorem control_noninvariant_action :
    ¬ IsGaugeInvariant twoLinkGraph tiltedAction ∧
      Xor (twoLinkGraph.src 0 = 0) (twoLinkGraph.tgt 0 = 0) ∧
      ¬ (|gibbsExpect tiltedAction linkSource 0 (linkSpin 0)| ≤
          Real.exp (2 * |(0 : ℝ)| * (twoLinkGraph.degree 0 : ℝ)) - 1) := by
  refine ⟨tiltedAction_not_gaugeInvariant, Or.inl ⟨rfl, by decide⟩, ?_⟩
  rw [abs_of_pos tilted_expectation_pos]
  simp only [abs_zero, mul_zero, zero_mul, Real.exp_zero, sub_self, not_le]
  exact tilted_expectation_pos

/-- The Wilson loop `σ_0 σ_1` of the two-link circuit. -/
def wilsonLoop (σ : Fin 2 → ℤˣ) : ℝ := linkSpin 0 σ * linkSpin 1 σ

theorem wilsonLoop_gaugeInvariant : IsGaugeInvariant twoLinkGraph wilsonLoop := by
  intro g σ
  simp only [wilsonLoop, linkSpin, gaugeTransform, twoLinkGraph, Units.val_mul, Int.cast_mul]
  rcases Int.units_eq_one_or (g 0) with h0 | h0 <;>
    rcases Int.units_eq_one_or (g 1) with h1 | h1 <;> simp [h0, h1]

theorem wilsonLoop_orbit_sum (σ : Fin 2 → ℤˣ) :
    ∑ u : ℤˣ, wilsonLoop (z2GaugeAt twoLinkGraph 0 u σ) = 2 * wilsonLoop σ := by
  have h : ∀ u : ℤˣ, wilsonLoop (z2GaugeAt twoLinkGraph 0 u σ) = wilsonLoop σ :=
    fun u => wilsonLoop_gaugeInvariant (Pi.mulSingle 0 u) σ
  simp only [h, Finset.sum_const, Finset.card_univ, nsmul_eq_mul]
  norm_num [Fintype.card_units_int]

theorem wilsonLoop_ne_zero (σ : Fin 2 → ℤˣ) : wilsonLoop σ ≠ 0 := by
  intro h0
  have : |wilsonLoop σ| = 1 := by
    rw [wilsonLoop, abs_mul, abs_linkSpin, abs_linkSpin, mul_one]
  rw [h0, abs_zero] at this
  exact zero_ne_one this

theorem wilson_expectation_pos :
    0 < gibbsExpect (fun σ => -wilsonLoop σ) linkSource 0 wilsonLoop := by
  unfold gibbsExpect
  refine div_pos ?_ (partitionFunction_pos _ _ _)
  rw [sum_fin_two_units]
  simp [gibbsWeight, wilsonLoop, linkSpin]
  have := Real.exp_lt_exp.mpr (show (-1 : ℝ) < 1 by norm_num)
  linarith

/-- **Control: the cancellation hypothesis is needed, even with an invariant action.** The
action `-σ_0 σ_1` is gauge invariant, but the orbit sum of the Wilson loop `σ_0 σ_1` under the
gauge transformations at site `0` is never zero. At `J = 0` its expectation is positive, so for
every `B` and `M` the conclusion `|⟨O⟩_0| ≤ (exp (|0| B) - 1) M = 0` of `elitzur_bound_perm`
fails. This refutes the mutant "drop `∑_k O (k • ω) = 0`". -/
theorem control_invariant_observable :
    IsGaugeInvariant twoLinkGraph (fun σ => -wilsonLoop σ) ∧
      (∀ σ, ∑ u : ℤˣ, wilsonLoop (z2GaugeAt twoLinkGraph 0 u σ) ≠ 0) ∧
      ∀ B M : ℝ, ¬ (|gibbsExpect (fun σ => -wilsonLoop σ) linkSource 0 wilsonLoop| ≤
          (Real.exp (|(0 : ℝ)| * B) - 1) * M) := by
  refine ⟨fun g σ => congrArg Neg.neg (wilsonLoop_gaugeInvariant g σ), fun σ => ?_,
    fun B M => ?_⟩
  · rw [wilsonLoop_orbit_sum]
    exact mul_ne_zero two_ne_zero (wilsonLoop_ne_zero σ)
  · rw [abs_of_pos wilson_expectation_pos]
    simp only [abs_zero, zero_mul, Real.exp_zero, sub_self, not_le]
    exact wilson_expectation_pos

/-- **Control: non-invariance alone does not give zero expectation.** The observable
`1 + σ_0` is not gauge invariant, because the flip at site `0` sends its value `2` at the
all-`+1` configuration to `0`. Its orbit sum is nonzero, and with the zero action at `J = 0`
its expectation is positive. -/
theorem control_noninvariant_not_enough :
    (∃ (g : Fin 2 → ℤˣ) (σ : Fin 2 → ℤˣ),
        1 + linkSpin 0 (gaugeTransform twoLinkGraph g σ) ≠ 1 + linkSpin 0 σ) ∧
      (∀ σ, ∑ u : ℤˣ, (1 + linkSpin 0 (z2GaugeAt twoLinkGraph 0 u σ)) = 2) ∧
      0 < gibbsExpect (fun _ : Fin 2 → ℤˣ => (0 : ℝ)) linkSource 0
        (fun σ => 1 + linkSpin 0 σ) := by
  refine ⟨⟨Pi.mulSingle (0 : Fin 2) (-1 : ℤˣ), 1, ?_⟩, fun σ => ?_, ?_⟩
  · simp [linkSpin, gaugeTransform, twoLinkGraph]
    norm_num
  · rw [Finset.sum_add_distrib,
      linkSpin_orbit_sum_eq_zero twoLinkGraph 0 0 (Or.inl ⟨rfl, by decide⟩) σ]
    simp
  · unfold gibbsExpect
    refine div_pos ?_ (partitionFunction_pos _ _ _)
    rw [sum_fin_two_units]
    simp [gibbsWeight, linkSpin]

/-- **Control: the bounded quantity is not identically zero.** With the zero (gauge-invariant)
action and any `J > 0`, `⟨σ_0⟩_J > 0` on `twoLinkGraph`. At finite volume the source does
polarise the link. Elitzur's bound controls how large the polarisation is, uniformly in the
volume, and does not say it vanishes for `J ≠ 0`. -/
theorem control_source_polarizes {J : ℝ} (hJ : 0 < J) :
    0 < gibbsExpect (fun _ : Fin 2 → ℤˣ => (0 : ℝ)) linkSource J (linkSpin 0) := by
  unfold gibbsExpect
  refine div_pos ?_ (partitionFunction_pos _ _ _)
  rw [sum_fin_two_units]
  simp [gibbsWeight, linkSource, linkSpin, Fin.sum_univ_two]
  linarith

/-- The main bound instantiated on `twoLinkGraph` with the gauge-invariant Wilson action:
`|⟨σ_0⟩_J| ≤ exp (4 |J|) - 1`, using `deg 0 = 2`. -/
example (J : ℝ) :
    |gibbsExpect (fun σ => -wilsonLoop σ) linkSource J (linkSpin 0)| ≤
      Real.exp (2 * |J| * 2) - 1 := by
  have h := z2_link_expectation_bound twoLinkGraph (fun σ => -wilsonLoop σ)
    (fun g σ => congrArg Neg.neg (wilsonLoop_gaugeInvariant g σ)) 0 0
    (Or.inl ⟨rfl, by decide⟩) J
  rwa [twoLinkGraph_degree_zero, Nat.cast_ofNat] at h

/-- The torus bound on the 3-dimensional lattice of side 4, with the zero action. -/
example (e : LatticeRectangle.Edge 3 4) (J : ℝ) :
    |gibbsExpect (fun _ => (0 : ℝ)) linkSource J (linkSpin e)| ≤
      Real.exp (4 * (3 : ℕ) * |J|) - 1 :=
  z2_torus_link_bound (by norm_num) _ (fun _ _ => rfl) e J

/-- At zero source the link expectation on the two-link graph with the Wilson action is `0`. -/
example : gibbsExpect (fun σ => -wilsonLoop σ) linkSource 0 (linkSpin 0) = 0 :=
  z2_link_expectation_zero_source twoLinkGraph _
    (fun g σ => congrArg Neg.neg (wilsonLoop_gaugeInvariant g σ)) 0 (by decide)

end Controls

#check @gibbsExpect
#check @card_mul_numerator_eq
#check @elitzur_bound_perm
#check @elitzur_bound
#check @z2GaugeAt
#check @z2_link_expectation_bound
#check @z2_no_local_gauge_breaking
#check @z2_torus_link_bound
#check @z2_torus_no_local_gauge_breaking

assert_no_sorry elitzur_bound
assert_no_sorry z2_link_expectation_bound
assert_no_sorry z2_no_local_gauge_breaking
assert_no_sorry z2_torus_no_local_gauge_breaking

assert_pure_kernel gibbsWeight
assert_pure_kernel partitionFunction
assert_pure_kernel gibbsExpect
assert_pure_kernel gibbsWeight_pos
assert_pure_kernel partitionFunction_pos
assert_pure_kernel abs_exp_sub_one_le_exp_abs_sub_one
assert_pure_kernel gibbsWeight_shift
assert_pure_kernel card_mul_numerator_eq
assert_pure_kernel elitzur_bound_perm
assert_pure_kernel elitzur_bound
assert_pure_kernel LinkGraph.degree
assert_pure_kernel gaugeTransform
assert_pure_kernel IsGaugeInvariant
assert_pure_kernel gaugeTransform_involutive
assert_pure_kernel gaugePerm
assert_pure_kernel z2GaugeAt
assert_pure_kernel z2GaugeAt_apply
assert_pure_kernel linkSpin
assert_pure_kernel linkSource
assert_pure_kernel abs_linkSpin
assert_pure_kernel z2GaugeAt_apply_of_not_incident
assert_pure_kernel linkSource_z2GaugeAt_sub
assert_pure_kernel linkSpin_orbit_sum_eq_zero
assert_pure_kernel z2_link_expectation_bound_of_site
assert_pure_kernel z2_link_expectation_bound
assert_pure_kernel z2_link_expectation_zero_source
assert_pure_kernel z2_no_local_gauge_breaking
assert_pure_kernel torusGraph
assert_pure_kernel shift_injective
assert_pure_kernel shift_ne_self
assert_pure_kernel torus_degree_le
assert_pure_kernel z2_torus_link_bound
assert_pure_kernel z2_torus_no_local_gauge_breaking
assert_pure_kernel twoLinkGraph
assert_pure_kernel twoLinkGraph_degree_zero
assert_pure_kernel sum_fin_two_units
assert_pure_kernel tiltedAction
assert_pure_kernel tiltedAction_not_gaugeInvariant
assert_pure_kernel tilted_expectation_pos
assert_pure_kernel control_noninvariant_action
assert_pure_kernel wilsonLoop
assert_pure_kernel wilsonLoop_gaugeInvariant
assert_pure_kernel wilsonLoop_orbit_sum
assert_pure_kernel wilsonLoop_ne_zero
assert_pure_kernel wilson_expectation_pos
assert_pure_kernel control_invariant_observable
assert_pure_kernel control_noninvariant_not_enough
assert_pure_kernel control_source_polarizes

#print axioms elitzur_bound_perm
#print axioms elitzur_bound
#print axioms z2_link_expectation_bound
#print axioms z2_link_expectation_zero_source
#print axioms z2_no_local_gauge_breaking
#print axioms z2_torus_link_bound
#print axioms z2_torus_no_local_gauge_breaking
#print axioms control_noninvariant_action
#print axioms control_invariant_observable
#print axioms control_noninvariant_not_enough
#print axioms control_source_polarizes

end PhysProof.ElitzurInequality
